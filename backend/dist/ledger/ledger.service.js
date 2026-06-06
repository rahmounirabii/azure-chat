"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
var LedgerService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.LedgerService = void 0;
const common_1 = require("@nestjs/common");
const sql = __importStar(require("mssql"));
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
let LedgerService = LedgerService_1 = class LedgerService {
    logger = new common_1.Logger(LedgerService_1.name);
    pool = null;
    /** Vrai si la base est configurée (sinon les endpoints renvoient 501). */
    get configured() {
        return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
    }
    async onModuleInit() {
        if (!this.configured) {
            this.logger.warn('Grand livre désactivé : SQL_* non configurés.');
            return;
        }
        this.pool = await new sql.ConnectionPool({
            server: process.env.SQL_SERVER,
            database: process.env.SQL_DATABASE ?? 'db-azurechat',
            user: process.env.SQL_USER ?? 'azadmin',
            password: process.env.SQL_PASSWORD,
            options: { encrypt: true },
            pool: { max: 5, min: 0 },
        }).connect();
        await this.ensureSchema();
        this.logger.log('Grand livre connecté (Azure SQL).');
    }
    /** Crée la table + le trigger d'immuabilité si absents. */
    async ensureSchema() {
        await this.pool.request().query(`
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
    async balance(userId, currency) {
        const result = await this.pool.request()
            .input('u', sql.NVarChar, userId)
            .input('c', sql.NVarChar, currency)
            .query(`SELECT COALESCE(SUM(amount), 0) AS balance
         FROM dbo.ledger_entries WHERE user_id=@u AND currency=@c`);
        return result.recordset[0].balance;
    }
    /** Dernières écritures (les plus récentes d'abord). */
    async entries(userId, limit = 20) {
        const result = await this.pool.request()
            .input('u', sql.NVarChar, userId)
            .input('n', sql.Int, limit)
            .query(`SELECT TOP (@n) id, user_id AS userId, currency,
                entry_type AS type, amount, ref_id AS refId,
                created_at AS createdAt
         FROM dbo.ledger_entries WHERE user_id=@u
         ORDER BY id DESC`);
        return result.recordset;
    }
    /** Crédit inconditionnel (recharge validée, gain, part d'hôte). */
    async credit(userId, currency, amount, type, refId) {
        if (amount <= 0)
            throw new Error('credit: montant positif requis');
        await this.pool.request()
            .input('u', sql.NVarChar, userId)
            .input('c', sql.NVarChar, currency)
            .input('t', sql.NVarChar, type)
            .input('a', sql.Int, amount)
            .input('r', sql.NVarChar, refId ?? null)
            .query(`INSERT INTO dbo.ledger_entries
           (user_id, currency, entry_type, amount, ref_id)
         VALUES (@u, @c, @t, @a, @r)`);
    }
    /**
     * Débit **conditionnel** : insère `-amount` seulement si la balance le
     * couvre, sous transaction SERIALIZABLE. Renvoie `false` si insuffisant.
     */
    async debitIfSufficient(userId, currency, amount, type, refId) {
        if (amount <= 0)
            throw new Error('debit: montant positif requis');
        const txn = new sql.Transaction(this.pool);
        await txn.begin(sql.ISOLATION_LEVEL.SERIALIZABLE);
        try {
            const result = await new sql.Request(txn)
                .input('u', sql.NVarChar, userId)
                .input('c', sql.NVarChar, currency)
                .input('t', sql.NVarChar, type)
                .input('a', sql.Int, amount)
                .input('r', sql.NVarChar, refId ?? null)
                .query(`INSERT INTO dbo.ledger_entries
             (user_id, currency, entry_type, amount, ref_id)
           SELECT @u, @c, @t, -@a, @r
           WHERE (SELECT COALESCE(SUM(amount),0)
                  FROM dbo.ledger_entries
                  WHERE user_id=@u AND currency=@c) >= @a`);
            await txn.commit();
            return result.rowsAffected[0] === 1;
        }
        catch (error) {
            await txn.rollback();
            throw error;
        }
    }
};
exports.LedgerService = LedgerService;
exports.LedgerService = LedgerService = LedgerService_1 = __decorate([
    (0, common_1.Injectable)()
], LedgerService);
