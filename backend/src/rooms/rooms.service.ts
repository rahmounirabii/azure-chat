import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { WebPubSubServiceClient } from '@azure/web-pubsub';
import * as sql from 'mssql';

/** Siège tel que diffusé aux clients. */
export interface SeatDto {
  index: number;
  userId: string | null;
  userName: string | null;
  isLocked: boolean;
  isMuted: boolean;
}

/** Nombre de sièges d'un salon (0 = hôte, 1..8 invités). */
const SEAT_COUNT = 9;

/**
 * Sièges de salon **autoritaires** (Phase 5 backend / 8.2c) : le client
 * demande, le serveur tranche — un siège par personne, pas de double
 * occupation, verrous et actions d'hôte contrôlés ici. Chaque changement
 * est diffusé au **groupe Web PubSub** `room_<id>` (snapshot complet :
 * simple et sans dérive d'état).
 *
 * Autorité hôte : l'occupant du **siège 0**. À la déconnexion WebSocket,
 * tous les sièges de l'utilisateur sont libérés (webhook `disconnected`).
 */
@Injectable()
export class RoomsService implements OnModuleInit {
  private readonly logger = new Logger(RoomsService.name);
  private pool: sql.ConnectionPool | null = null;
  private pubsub: WebPubSubServiceClient | null = null;

  /** Vrai si SQL est configuré. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Salons désactivés : SQL_* non configurés.');
      return;
    }
    this.pool = await new sql.ConnectionPool({
      server: process.env.SQL_SERVER!,
      database: process.env.SQL_DATABASE ?? 'db-azurechat',
      user: process.env.SQL_USER ?? 'azadmin',
      password: process.env.SQL_PASSWORD!,
      options: { encrypt: true },
      pool: { max: 5, min: 0 },
    }).connect();
    await this.pool.request().query(`
      IF OBJECT_ID('dbo.room_seats') IS NULL
        CREATE TABLE dbo.room_seats (
          room_id NVARCHAR(64) NOT NULL,
          seat_index INT NOT NULL,
          user_id NVARCHAR(64) NULL,
          user_name NVARCHAR(64) NULL,
          is_locked BIT NOT NULL DEFAULT 0,
          is_muted BIT NOT NULL DEFAULT 0,
          updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
          PRIMARY KEY (room_id, seat_index)
        );
    `);
    const conn = process.env.WEBPUBSUB_CONNECTION;
    if (conn) this.pubsub = new WebPubSubServiceClient(conn, 'chat');
    this.logger.log('Salons connectés (sièges autoritaires).');
  }

  /** Rejoint le salon : abonne l'utilisateur au groupe + snapshot. */
  async join(roomId: string, userId: string): Promise<SeatDto[]> {
    try {
      await this.pubsub?.group(this.group(roomId)).addUser(userId);
    } catch (error) {
      // L'utilisateur n'a pas (encore) de connexion WS : snapshot quand
      // même, l'abonnement se rejouera à la prochaine entrée.
      this.logger.warn(`join group : ${String(error)}`);
    }
    return this.snapshot(roomId);
  }

  /** Quitte le salon : désabonne + libère mes sièges. */
  async leave(roomId: string, userId: string): Promise<void> {
    try {
      await this.pubsub?.group(this.group(roomId)).removeUser(userId);
    } catch {
      /* déjà déconnecté : sans gravité */
    }
    const released = await this.pool!.request()
      .input('r', sql.NVarChar, roomId)
      .input('u', sql.NVarChar, userId).query(`
        UPDATE dbo.room_seats
        SET user_id = NULL, user_name = NULL, is_muted = 0,
            updated_at = SYSUTCDATETIME()
        WHERE room_id = @r AND user_id = @u`);
    if (released.rowsAffected[0] > 0) await this.broadcast(roomId);
  }

  /**
   * Prend le siège [index] — transaction : refuse si occupé/verrouillé,
   * libère d'abord mon éventuel siège actuel (déplacement atomique).
   */
  async takeSeat(
    roomId: string,
    index: number,
    userId: string,
    userName: string,
  ): Promise<boolean> {
    const txn = new sql.Transaction(this.pool!);
    await txn.begin(sql.ISOLATION_LEVEL.SERIALIZABLE);
    try {
      // Mon siège actuel est libéré dans la même transaction.
      await new sql.Request(txn)
        .input('r', sql.NVarChar, roomId)
        .input('u', sql.NVarChar, userId).query(`
          UPDATE dbo.room_seats
          SET user_id = NULL, user_name = NULL, is_muted = 0
          WHERE room_id = @r AND user_id = @u`);
      const result = await new sql.Request(txn)
        .input('r', sql.NVarChar, roomId)
        .input('i', sql.Int, index)
        .input('u', sql.NVarChar, userId)
        .input('n', sql.NVarChar, userName.slice(0, 64)).query(`
          MERGE dbo.room_seats AS t
          USING (SELECT @r AS room_id, @i AS seat_index) AS s
            ON t.room_id = s.room_id AND t.seat_index = s.seat_index
          WHEN MATCHED AND t.user_id IS NULL AND t.is_locked = 0 THEN
            UPDATE SET user_id = @u, user_name = @n, is_muted = 0,
                       updated_at = SYSUTCDATETIME()
          WHEN NOT MATCHED THEN
            INSERT (room_id, seat_index, user_id, user_name)
            VALUES (@r, @i, @u, @n);`);
      await txn.commit();
      const taken = result.rowsAffected[0] === 1;
      if (taken) await this.broadcast(roomId);
      return taken;
    } catch (error) {
      await txn.rollback();
      throw error;
    }
  }

  /** Libère mon siège. */
  async releaseSeat(roomId: string, userId: string): Promise<void> {
    await this.leaveSeatsOnly(roomId, userId);
  }

  /**
   * Action d'hôte (mute/unmute/lock/unlock/kick) — autorisée seulement si
   * [actorId] occupe le siège 0 du salon. Renvoie `false` si refusé.
   */
  async hostAction(
    roomId: string,
    actorId: string,
    index: number,
    action: 'mute' | 'unmute' | 'lock' | 'unlock' | 'kick',
  ): Promise<boolean> {
    const host = await this.pool!.request()
      .input('r', sql.NVarChar, roomId)
      .input('u', sql.NVarChar, actorId).query(`
        SELECT 1 AS ok FROM dbo.room_seats
        WHERE room_id = @r AND seat_index = 0 AND user_id = @u`);
    if (host.recordset.length === 0) return false;

    const set = {
      mute: 'is_muted = 1',
      unmute: 'is_muted = 0',
      lock: 'is_locked = IIF(user_id IS NULL, 1, is_locked)',
      unlock: 'is_locked = 0',
      kick: 'user_id = NULL, user_name = NULL, is_muted = 0',
    }[action];
    await this.pool!.request()
      .input('r', sql.NVarChar, roomId)
      .input('i', sql.Int, index).query(`
        MERGE dbo.room_seats AS t
        USING (SELECT @r AS room_id, @i AS seat_index) AS s
          ON t.room_id = s.room_id AND t.seat_index = s.seat_index
        WHEN MATCHED THEN
          UPDATE SET ${set}, updated_at = SYSUTCDATETIME()
        WHEN NOT MATCHED AND '${action}' = 'lock' THEN
          INSERT (room_id, seat_index, is_locked) VALUES (@r, @i, 1);`);
    await this.broadcast(roomId);
    return true;
  }

  /** Libère les sièges de [userId] partout (déconnexion WebSocket). */
  async releaseAllSeats(userId: string): Promise<void> {
    const rooms = await this.pool!.request()
      .input('u', sql.NVarChar, userId).query(`
        SELECT DISTINCT room_id FROM dbo.room_seats WHERE user_id = @u`);
    for (const row of rooms.recordset) {
      await this.leaveSeatsOnly(row.room_id as string, userId);
    }
  }

  private async leaveSeatsOnly(
    roomId: string,
    userId: string,
  ): Promise<void> {
    const released = await this.pool!.request()
      .input('r', sql.NVarChar, roomId)
      .input('u', sql.NVarChar, userId).query(`
        UPDATE dbo.room_seats
        SET user_id = NULL, user_name = NULL, is_muted = 0,
            updated_at = SYSUTCDATETIME()
        WHERE room_id = @r AND user_id = @u`);
    if (released.rowsAffected[0] > 0) await this.broadcast(roomId);
  }

  /** Snapshot complet des 9 sièges (les lignes absentes = sièges vides). */
  async snapshot(roomId: string): Promise<SeatDto[]> {
    const result = await this.pool!.request()
      .input('r', sql.NVarChar, roomId).query(`
        SELECT seat_index, user_id, user_name, is_locked, is_muted
        FROM dbo.room_seats WHERE room_id = @r`);
    const byIndex = new Map<number, Record<string, unknown>>(
      result.recordset.map((row) => [row.seat_index as number, row]),
    );
    return Array.from({ length: SEAT_COUNT }, (_, index) => {
      const row = byIndex.get(index);
      return {
        index,
        userId: (row?.user_id as string | null) ?? null,
        userName: (row?.user_name as string | null) ?? null,
        isLocked: Boolean(row?.is_locked),
        isMuted: Boolean(row?.is_muted),
      };
    });
  }

  private group(roomId: string): string {
    return `room_${roomId}`;
  }

  /**
   * Publie un événement applicatif au groupe du salon (ex. cadeau —
   * docs/GIFTS_SYSTEM.md §4). Émis UNIQUEMENT par le serveur, après
   * l'opération de valeur : le client ne fabrique jamais ce frame.
   */
  async publish(
    roomId: string,
    message: Record<string, unknown>,
  ): Promise<void> {
    if (!this.pubsub) return;
    try {
      await this.pubsub.group(this.group(roomId)).sendToAll(message);
    } catch (error) {
      this.logger.warn(`publish ${roomId} : ${String(error)}`);
    }
  }

  private async broadcast(roomId: string): Promise<void> {
    if (!this.pubsub) return;
    try {
      await this.pubsub.group(this.group(roomId)).sendToAll({
        type: 'seats',
        roomId,
        seats: await this.snapshot(roomId),
      });
    } catch (error) {
      this.logger.warn(`broadcast ${roomId} : ${String(error)}`);
    }
  }
}
