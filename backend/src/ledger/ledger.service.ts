import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as sql from 'mssql';

/** Devises du grand livre. */
export type Currency = 'coins' | 'diamonds';

/** Écriture du grand livre (lecture). */
export interface LedgerEntry {
  id: number;
  userId: string;
  currency: Currency;
  type: string;
  amount: number;
  refId: string | null;
  createdAt: string;
}

/**
 * Grand livre **append-only à double entrée** (docs/DATA_MODEL.md) :
 * - la balance n'est jamais stockée : `SUM(amount)` par utilisateur/devise ;
 * - aucune écriture n'est modifiée ni supprimée (trigger de blocage) ;
 * - un débit n'est inséré que si la balance le couvre, dans une
 *   **transaction SERIALIZABLE** (pas de course possible).
 *
 * Connexion : variables d'env `SQL_SERVER`, `SQL_DATABASE`, `SQL_USER`,
 * `SQL_PASSWORD` (App Service → appsettings ; Key Vault en production).
 */
@Injectable()
export class LedgerService implements OnModuleInit {
  private readonly logger = new Logger(LedgerService.name);
  private pool: sql.ConnectionPool | null = null;

  /** Vrai si la base est configurée (sinon les endpoints renvoient 501). */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Grand livre désactivé : SQL_* non configurés.');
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
    await this.ensureSchema();
    this.logger.log('Grand livre connecté (Azure SQL).');
  }

  /** Crée la table + le trigger d'immuabilité si absents. */
  private async ensureSchema(): Promise<void> {
    await this.pool!.request().query(`
      IF OBJECT_ID('dbo.ledger_entries') IS NULL
      BEGIN
        CREATE TABLE dbo.ledger_entries (
          id BIGINT IDENTITY(1,1) PRIMARY KEY,
          user_id NVARCHAR(64) NOT NULL,
          currency NVARCHAR(16) NOT NULL,
          entry_type NVARCHAR(32) NOT NULL,
          amount INT NOT NULL,
          ref_id NVARCHAR(128) NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
          CONSTRAINT chk_amount_nonzero CHECK (amount <> 0),
          CONSTRAINT chk_currency CHECK (currency IN ('coins','diamonds'))
        );
        CREATE INDEX ix_ledger_user
          ON dbo.ledger_entries (user_id, currency) INCLUDE (amount);
      END;
      IF OBJECT_ID('dbo.trg_ledger_immutable') IS NULL
        EXEC('CREATE TRIGGER dbo.trg_ledger_immutable
          ON dbo.ledger_entries INSTEAD OF UPDATE, DELETE AS
          BEGIN
            THROW 50001, ''Le grand livre est immuable (append-only).'', 1;
          END');
    `);
  }

  /** Balance = somme des écritures. */
  async balance(userId: string, currency: Currency): Promise<number> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('c', sql.NVarChar, currency)
      .query(
        `SELECT COALESCE(SUM(amount), 0) AS balance
         FROM dbo.ledger_entries WHERE user_id=@u AND currency=@c`,
      );
    return result.recordset[0].balance as number;
  }

  /** Dernières écritures (les plus récentes d'abord). */
  async entries(userId: string, limit = 20): Promise<LedgerEntry[]> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('n', sql.Int, limit)
      .query(
        `SELECT TOP (@n) id, user_id AS userId, currency,
                entry_type AS type, amount, ref_id AS refId,
                created_at AS createdAt
         FROM dbo.ledger_entries WHERE user_id=@u
         ORDER BY id DESC`,
      );
    return result.recordset as LedgerEntry[];
  }

  /** Crédit inconditionnel (recharge validée, gain, part d'hôte). */
  async credit(
    userId: string,
    currency: Currency,
    amount: number,
    type: string,
    refId?: string,
  ): Promise<void> {
    if (amount <= 0) throw new Error('credit: montant positif requis');
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('c', sql.NVarChar, currency)
      .input('t', sql.NVarChar, type)
      .input('a', sql.Int, amount)
      .input('r', sql.NVarChar, refId ?? null)
      .query(
        `INSERT INTO dbo.ledger_entries
           (user_id, currency, entry_type, amount, ref_id)
         VALUES (@u, @c, @t, @a, @r)`,
      );
  }

  /**
   * Débit **conditionnel** : insère `-amount` seulement si la balance le
   * couvre, sous transaction SERIALIZABLE. Renvoie `false` si insuffisant.
   */
  async debitIfSufficient(
    userId: string,
    currency: Currency,
    amount: number,
    type: string,
    refId?: string,
  ): Promise<boolean> {
    if (amount <= 0) throw new Error('debit: montant positif requis');
    const txn = new sql.Transaction(this.pool!);
    await txn.begin(sql.ISOLATION_LEVEL.SERIALIZABLE);
    try {
      const result = await new sql.Request(txn)
        .input('u', sql.NVarChar, userId)
        .input('c', sql.NVarChar, currency)
        .input('t', sql.NVarChar, type)
        .input('a', sql.Int, amount)
        .input('r', sql.NVarChar, refId ?? null)
        .query(
          `INSERT INTO dbo.ledger_entries
             (user_id, currency, entry_type, amount, ref_id)
           SELECT @u, @c, @t, -@a, @r
           WHERE (SELECT COALESCE(SUM(amount),0)
                  FROM dbo.ledger_entries
                  WHERE user_id=@u AND currency=@c) >= @a`,
        );
      await txn.commit();
      return result.rowsAffected[0] === 1;
    } catch (error) {
      await txn.rollback();
      throw error;
    }
  }
}
