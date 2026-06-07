import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as sql from 'mssql';

/**
 * Trust & Safety (Phase 9.1) : **signalements** et **blocages**
 * persistés — le socle exigé par les stores (docs/TRUST_SAFETY.md).
 *
 * - `reports` : journal append-only des signalements (statut `open` →
 *   traité plus tard par la file de modération du panneau admin).
 * - `blocks` : paires (bloqueur, bloqué) — consultées par la messagerie
 *   pour ne jamais livrer un message d'un utilisateur bloqué.
 */
@Injectable()
export class SafetyService implements OnModuleInit {
  private readonly logger = new Logger(SafetyService.name);
  private pool: sql.ConnectionPool | null = null;

  /** Vrai si SQL est configuré. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Safety désactivé : SQL_* non configurés.');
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
      IF OBJECT_ID('dbo.reports') IS NULL
        CREATE TABLE dbo.reports (
          id BIGINT IDENTITY PRIMARY KEY,
          from_user NVARCHAR(64) NOT NULL,
          target_type NVARCHAR(16) NOT NULL,
          target_id NVARCHAR(128) NOT NULL,
          reason NVARCHAR(64) NOT NULL,
          details NVARCHAR(500) NULL,
          room_id NVARCHAR(64) NULL,
          status NVARCHAR(16) NOT NULL DEFAULT 'open',
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
      IF OBJECT_ID('dbo.blocks') IS NULL
        CREATE TABLE dbo.blocks (
          user_id NVARCHAR(64) NOT NULL,
          blocked_id NVARCHAR(64) NOT NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
          PRIMARY KEY (user_id, blocked_id)
        );
    `);
    this.logger.log('Safety connecté (reports + blocks).');
  }

  /** Journalise un signalement (statut `open`). */
  async report(input: {
    fromUser: string;
    targetType: string;
    targetId: string;
    reason: string;
    details?: string;
    roomId?: string;
  }): Promise<void> {
    await this.pool!.request()
      .input('f', sql.NVarChar, input.fromUser)
      .input('tt', sql.NVarChar, input.targetType)
      .input('ti', sql.NVarChar, input.targetId)
      .input('r', sql.NVarChar, input.reason)
      .input('d', sql.NVarChar, input.details ?? null)
      .input('rm', sql.NVarChar, input.roomId ?? null)
      .query(`
        INSERT INTO dbo.reports
          (from_user, target_type, target_id, reason, details, room_id)
        VALUES (@f, @tt, @ti, @r, @d, @rm);
      `);
  }

  /** Bloque [blockedId] pour [userId] (idempotent). */
  async block(userId: string, blockedId: string): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('b', sql.NVarChar, blockedId)
      .query(`
        MERGE dbo.blocks AS t
        USING (SELECT @u AS user_id, @b AS blocked_id) AS s
          ON t.user_id = s.user_id AND t.blocked_id = s.blocked_id
        WHEN NOT MATCHED THEN
          INSERT (user_id, blocked_id) VALUES (s.user_id, s.blocked_id);
      `);
  }

  /** Débloque (idempotent). */
  async unblock(userId: string, blockedId: string): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('b', sql.NVarChar, blockedId)
      .query(
        'DELETE FROM dbo.blocks WHERE user_id = @u AND blocked_id = @b;',
      );
  }

  /** Liste des utilisateurs bloqués par [userId]. */
  async blocks(userId: string): Promise<string[]> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query('SELECT blocked_id FROM dbo.blocks WHERE user_id = @u;');
    return result.recordset.map(
      (row: { blocked_id: string }) => row.blocked_id,
    );
  }

  /** Vrai si [userId] a bloqué [otherId] — consulté par la messagerie. */
  async isBlocked(userId: string, otherId: string): Promise<boolean> {
    if (!this.pool) return false;
    const result = await this.pool
      .request()
      .input('u', sql.NVarChar, userId)
      .input('b', sql.NVarChar, otherId)
      .query(
        'SELECT 1 AS x FROM dbo.blocks ' +
          'WHERE user_id = @u AND blocked_id = @b;',
      );
    return result.recordset.length > 0;
  }
}
