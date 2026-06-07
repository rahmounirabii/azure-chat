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
      IF OBJECT_ID('dbo.sanctions') IS NULL
        CREATE TABLE dbo.sanctions (
          id BIGINT IDENTITY PRIMARY KEY,
          user_id NVARCHAR(64) NOT NULL,
          type NVARCHAR(16) NOT NULL,
          reason NVARCHAR(200) NOT NULL,
          issued_by NVARCHAR(64) NOT NULL,
          expires_at DATETIME2 NULL,
          lifted_at DATETIME2 NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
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

  // ─── Sanctions (9.3) : journalisées, datées, applicables ───

  /**
   * Inflige une sanction (`mute` ou `ban`), journalisée.
   * [minutes] absent = permanente (levable par `lift`).
   */
  async sanction(input: {
    userId: string;
    type: 'mute' | 'ban';
    reason: string;
    issuedBy: string;
    minutes?: number;
  }): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, input.userId)
      .input('t', sql.NVarChar, input.type)
      .input('r', sql.NVarChar, input.reason.slice(0, 200))
      .input('b', sql.NVarChar, input.issuedBy)
      .input('m', sql.Int, input.minutes ?? null)
      .query(`
        INSERT INTO dbo.sanctions
          (user_id, type, reason, issued_by, expires_at)
        VALUES (@u, @t, @r, @b,
          CASE WHEN @m IS NULL THEN NULL
               ELSE DATEADD(minute, @m, SYSUTCDATETIME()) END);
      `);
    this.sanctionCache.delete(input.userId);
  }

  /** Lève toutes les sanctions actives de [type] pour [userId]. */
  async lift(userId: string, type: string): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('t', sql.NVarChar, type)
      .query(`
        UPDATE dbo.sanctions SET lifted_at = SYSUTCDATETIME()
        WHERE user_id = @u AND type = @t AND lifted_at IS NULL
          AND (expires_at IS NULL OR expires_at > SYSUTCDATETIME());
      `);
    this.sanctionCache.delete(userId);
  }

  /** Sanctions d'un utilisateur (journal complet, récentes d'abord). */
  async sanctions(userId: string): Promise<Record<string, unknown>[]> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(`
        SELECT TOP 50 id, type, reason, issued_by AS issuedBy,
               expires_at AS expiresAt, lifted_at AS liftedAt,
               created_at AS createdAt
        FROM dbo.sanctions WHERE user_id = @u ORDER BY id DESC;
      `);
    return result.recordset as Record<string, unknown>[];
  }

  /** Cache 30 s des sanctions actives (le ban est vérifié par requête). */
  private readonly sanctionCache = new Map<
    string,
    { types: Set<string>; at: number }
  >();

  /** Vrai si [userId] subit une sanction active de [type]. */
  async hasActiveSanction(userId: string, type: string): Promise<boolean> {
    if (!this.pool) return false;
    const cached = this.sanctionCache.get(userId);
    if (cached && Date.now() - cached.at < 30000) {
      return cached.types.has(type);
    }
    const result = await this.pool
      .request()
      .input('u', sql.NVarChar, userId)
      .query(`
        SELECT DISTINCT type FROM dbo.sanctions
        WHERE user_id = @u AND lifted_at IS NULL
          AND (expires_at IS NULL OR expires_at > SYSUTCDATETIME());
      `);
    const types = new Set<string>(
      result.recordset.map((row: { type: string }) => row.type),
    );
    this.sanctionCache.set(userId, { types, at: Date.now() });
    return types.has(type);
  }

  /**
   * Strike de modération (9.2 → 9.3) : journalise le refus, et au
   * **5ᵉ refus en 24 h** inflige un **auto-mute 30 min** (revue humaine
   * ensuite via la file des reports — TRUST_SAFETY.md).
   */
  async moderationStrike(userId: string): Promise<void> {
    try {
      await this.report({
        fromUser: 'system',
        targetType: 'user',
        targetId: userId,
        reason: 'auto_moderation',
      });
      const result = await this.pool!.request()
        .input('u', sql.NVarChar, userId)
        .query(`
          SELECT COUNT(*) AS n FROM dbo.reports
          WHERE from_user = 'system' AND target_id = @u
            AND reason = 'auto_moderation'
            AND created_at > DATEADD(hour, -24, SYSUTCDATETIME());
        `);
      const strikes = Number(result.recordset[0]?.n ?? 0);
      if (strikes === 5) {
        await this.sanction({
          userId,
          type: 'mute',
          reason: 'auto: 5 refus de modération en 24 h',
          issuedBy: 'system',
          minutes: 30,
        });
        this.logger.warn(`Auto-mute 30 min : ${userId}`);
      }
    } catch (error) {
      this.logger.warn(`strike ${userId} : ${String(error)}`);
    }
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
