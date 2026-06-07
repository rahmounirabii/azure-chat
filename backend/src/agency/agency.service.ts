import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as sql from 'mssql';
import { LedgerService } from '../ledger/ledger.service';

/** Statut hôte renvoyé à l'app. */
export interface HostStatus {
  isHost: boolean;
  agencyName?: string;
  agencyBadge?: string;
  kycVerified?: boolean;
  diamonds: number;
  usdCentsPer1000: number;
  minDiamonds: number;
}

/** Demande de retrait (DTO). */
export interface WithdrawalDto {
  id: number;
  diamonds: number;
  amountUsdCents: number;
  status: string;
  note: string | null;
  requestedAt: string;
}

/**
 * Agences & retraits (Phase 10 — docs/PAYOUTS_AGENCIES.md).
 *
 * Le **ledger reste la seule vérité** : la demande débite les diamants
 * (conditionnel SERIALIZABLE — pas de double dépense), le rejet les
 * rembourse, le tout lié par `ref_id = wd:<id>`. Le barème est figé
 * par le serveur au moment de la demande.
 */
@Injectable()
export class AgencyService implements OnModuleInit {
  constructor(private readonly ledger: LedgerService) {}

  private readonly logger = new Logger(AgencyService.name);
  private pool: sql.ConnectionPool | null = null;

  /** Barème : cents USD pour 1000 diamants (configurable). */
  get usdCentsPer1000(): number {
    return Number(process.env.DIAMOND_USD_CENTS_PER_1000 ?? 500);
  }

  /** Minimum de diamants par retrait. */
  static readonly MIN_DIAMONDS = 10000;

  /** Vrai si SQL est configuré. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Agences désactivées : SQL_* non configurés.');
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
      IF OBJECT_ID('dbo.agencies') IS NULL
        CREATE TABLE dbo.agencies (
          id BIGINT IDENTITY PRIMARY KEY,
          name NVARCHAR(64) NOT NULL,
          badge NVARCHAR(16) NOT NULL DEFAULT N'🏷️',
          owner_user NVARCHAR(64) NOT NULL,
          commission_pct INT NOT NULL DEFAULT 10,
          status NVARCHAR(16) NOT NULL DEFAULT 'active',
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
      IF OBJECT_ID('dbo.agency_hosts') IS NULL
        CREATE TABLE dbo.agency_hosts (
          agency_id BIGINT NOT NULL,
          user_id NVARCHAR(64) NOT NULL PRIMARY KEY,
          kyc_verified BIT NOT NULL DEFAULT 0,
          status NVARCHAR(16) NOT NULL DEFAULT 'active',
          joined_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
      IF OBJECT_ID('dbo.withdrawals') IS NULL
        CREATE TABLE dbo.withdrawals (
          id BIGINT IDENTITY PRIMARY KEY,
          host_user NVARCHAR(64) NOT NULL,
          agency_id BIGINT NOT NULL,
          diamonds INT NOT NULL,
          amount_usd_cents INT NOT NULL,
          status NVARCHAR(16) NOT NULL DEFAULT 'pending',
          note NVARCHAR(300) NULL,
          decided_by NVARCHAR(64) NULL,
          requested_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
          decided_at DATETIME2 NULL
        );
    `);
    this.logger.log('Agences connectées (payouts).');
  }

  /** Crée une agence ; renvoie son id. */
  async createAgency(input: {
    name: string;
    badge?: string;
    ownerUser: string;
    commissionPct?: number;
  }): Promise<number> {
    const result = await this.pool!.request()
      .input('n', sql.NVarChar, input.name.slice(0, 64))
      .input('b', sql.NVarChar, (input.badge ?? '🏷️').slice(0, 16))
      .input('o', sql.NVarChar, input.ownerUser)
      .input('c', sql.Int, input.commissionPct ?? 10)
      .query(`
        INSERT INTO dbo.agencies (name, badge, owner_user, commission_pct)
        OUTPUT INSERTED.id VALUES (@n, @b, @o, @c);
      `);
    return Number(result.recordset[0].id);
  }

  /** Rattache (ou met à jour) un hôte à une agence. */
  async attachHost(
    agencyId: number,
    userId: string,
    kycVerified: boolean,
  ): Promise<void> {
    await this.pool!.request()
      .input('a', sql.BigInt, agencyId)
      .input('u', sql.NVarChar, userId)
      .input('k', sql.Bit, kycVerified)
      .query(`
        MERGE dbo.agency_hosts AS t
        USING (SELECT @u AS user_id) AS s ON t.user_id = s.user_id
        WHEN MATCHED THEN
          UPDATE SET agency_id = @a, kyc_verified = @k
        WHEN NOT MATCHED THEN
          INSERT (agency_id, user_id, kyc_verified)
          VALUES (@a, @u, @k);
      `);
  }

  /** Statut hôte + solde + barème (l'app affiche, le serveur décide). */
  async hostStatus(userId: string): Promise<HostStatus> {
    const diamonds = await this.ledger.balance(userId, 'diamonds');
    const base = {
      diamonds,
      usdCentsPer1000: this.usdCentsPer1000,
      minDiamonds: AgencyService.MIN_DIAMONDS,
    };
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(`
        SELECT h.kyc_verified AS kyc, a.name, a.badge
        FROM dbo.agency_hosts h
        JOIN dbo.agencies a ON a.id = h.agency_id
        WHERE h.user_id = @u AND h.status = 'active'
          AND a.status = 'active';
      `);
    const row = result.recordset[0] as
      | { kyc: boolean; name: string; badge: string }
      | undefined;
    if (!row) return { isHost: false, ...base };
    return {
      isHost: true,
      agencyName: row.name,
      agencyBadge: row.badge,
      kycVerified: Boolean(row.kyc),
      ...base,
    };
  }

  /**
   * Demande de retrait : valide (hôte actif, KYC, minimum), **débite
   * les diamants** (conditionnel — refuse si solde insuffisant), fige
   * le montant USD, journalise. Renvoie un code d'erreur métier ou la
   * demande créée.
   */
  async requestWithdrawal(
    userId: string,
    diamonds: number,
  ): Promise<
    | { ok: true; withdrawal: WithdrawalDto }
    | { ok: false; code: 'not_host' | 'kyc' | 'min' | 'balance' }
  > {
    const status = await this.hostStatus(userId);
    if (!status.isHost) return { ok: false, code: 'not_host' };
    if (!status.kycVerified) return { ok: false, code: 'kyc' };
    if (diamonds < AgencyService.MIN_DIAMONDS) {
      return { ok: false, code: 'min' };
    }
    const agency = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(
        'SELECT agency_id FROM dbo.agency_hosts WHERE user_id = @u;',
      );
    const agencyId = Number(agency.recordset[0].agency_id);
    // Montant figé serveur (jamais calculé par le client).
    const amountUsdCents = Math.floor(
      (diamonds / 1000) * this.usdCentsPer1000,
    );
    const inserted = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('a', sql.BigInt, agencyId)
      .input('d', sql.Int, diamonds)
      .input('m', sql.Int, amountUsdCents)
      .query(`
        INSERT INTO dbo.withdrawals
          (host_user, agency_id, diamonds, amount_usd_cents)
        OUTPUT INSERTED.id, INSERTED.requested_at
        VALUES (@u, @a, @d, @m);
      `);
    const id = Number(inserted.recordset[0].id);
    // Débit conditionnel APRÈS création (ref_id = wd:<id>) ; si le
    // solde ne suffit pas, la demande est annulée.
    const debited = await this.ledger.debitIfSufficient(
      userId,
      'diamonds',
      diamonds,
      'withdraw_request',
      `wd:${id}`,
    );
    if (!debited) {
      await this.pool!.request()
        .input('i', sql.BigInt, id)
        .query("DELETE FROM dbo.withdrawals WHERE id = @i;");
      return { ok: false, code: 'balance' };
    }
    return {
      ok: true,
      withdrawal: {
        id,
        diamonds,
        amountUsdCents,
        status: 'pending',
        note: null,
        requestedAt: String(inserted.recordset[0].requested_at),
      },
    };
  }

  /** Mes demandes (récentes d'abord). */
  async myWithdrawals(userId: string): Promise<WithdrawalDto[]> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(`
        SELECT TOP 20 id, diamonds, amount_usd_cents AS amountUsdCents,
               status, note, requested_at AS requestedAt
        FROM dbo.withdrawals WHERE host_user = @u ORDER BY id DESC;
      `);
    return result.recordset.map((row: Record<string, unknown>) => ({
      id: Number(row.id),
      diamonds: Number(row.diamonds),
      amountUsdCents: Number(row.amountUsdCents),
      status: String(row.status),
      note: (row.note as string | null) ?? null,
      requestedAt: String(row.requestedAt),
    }));
  }

  /** File admin (par statut). */
  async listWithdrawals(status: string): Promise<Record<string, unknown>[]> {
    const result = await this.pool!.request()
      .input('s', sql.NVarChar, status)
      .query(`
        SELECT TOP 100 w.id, w.host_user AS hostUser, w.diamonds,
               w.amount_usd_cents AS amountUsdCents, w.status,
               w.requested_at AS requestedAt, a.name AS agencyName
        FROM dbo.withdrawals w
        JOIN dbo.agencies a ON a.id = w.agency_id
        WHERE w.status = @s ORDER BY w.id;
      `);
    return result.recordset as Record<string, unknown>[];
  }

  /**
   * Décision admin : `approve` / `paid` (jalons) ou `reject`
   * (**rembourse les diamants** au ledger, lié par wd:<id>).
   * Transitions valides : pending→approved|rejected, approved→paid.
   */
  async decide(
    id: number,
    decision: 'approve' | 'reject' | 'paid',
    note: string | undefined,
    decidedBy: string,
  ): Promise<{ ok: boolean; error?: string }> {
    const current = await this.pool!.request()
      .input('i', sql.BigInt, id)
      .query(
        'SELECT host_user, diamonds, status FROM dbo.withdrawals ' +
          'WHERE id = @i;',
      );
    const row = current.recordset[0] as
      | { host_user: string; diamonds: number; status: string }
      | undefined;
    if (!row) return { ok: false, error: 'introuvable' };
    const allowed: Record<string, string[]> = {
      approve: ['pending'],
      reject: ['pending'],
      paid: ['approved'],
    };
    if (!allowed[decision].includes(row.status)) {
      return { ok: false, error: `transition ${row.status}→${decision}` };
    }
    const next =
      decision === 'approve'
        ? 'approved'
        : decision === 'paid'
          ? 'paid'
          : 'rejected';
    await this.pool!.request()
      .input('i', sql.BigInt, id)
      .input('s', sql.NVarChar, next)
      .input('n', sql.NVarChar, note?.slice(0, 300) ?? null)
      .input('b', sql.NVarChar, decidedBy)
      .query(`
        UPDATE dbo.withdrawals
        SET status = @s, note = @n, decided_by = @b,
            decided_at = SYSUTCDATETIME()
        WHERE id = @i;
      `);
    if (next === 'rejected') {
      // Remboursement — le ledger garde la double trace wd:<id>.
      await this.ledger.credit(
        row.host_user,
        'diamonds',
        row.diamonds,
        'withdraw_refund',
        `wd:${id}`,
      );
    }
    return { ok: true };
  }
}
