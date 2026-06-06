import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as sql from 'mssql';
import { gifts } from '../catalog/catalog.data';

/** Ligne d'un classement. */
export interface RankingEntryDto {
  userId: string;
  name: string;
  score: number;
}

/** Agrégats serveur d'un profil (calculés du grand livre). */
export interface ProfileStatsDto {
  userId: string;
  coinsSpent: number;
  diamondsReceived: number;
  wealthLevel: number;
  charmLevel: number;
  giftWall: Array<{ giftId: string; emoji: string; count: number }>;
}

/** Tableaux servis par le serveur (les autres restent maquette). */
export const BOARDS = ['wealth', 'charm', 'donors', 'receivers'] as const;
export type Board = (typeof BOARDS)[number];

/** Portées temporelles. */
export const SCOPES = ['day', 'week', 'month', 'all'] as const;
export type Scope = (typeof SCOPES)[number];

/** Noms du vivier seedé (alignés sur `lib/mock/mock_users.dart`). */
const SEED_NAMES = [
  'ساره', 'نور', 'خالد', 'محمد', 'ريم', 'هدى', 'عبدالله', 'فاطمة',
  'يوسف', 'ليلى', 'عمر', 'مريم', 'حسن', 'جنى', 'طارق', 'دانة',
  'سلمان', 'لمى', 'راشد', 'شهد', 'ماجد', 'رهف', 'سيف', 'غلا',
];

/**
 * Classements & profils (8.3) — **agrégats du grand livre** : richesse =
 * coins dépensés en cadeaux (`spend_gift`), charme = diamants reçus
 * (`receive_gift`). Aucun score n'est stocké ni envoyé par le client :
 * tout est `SUM(...)` sur des écritures immuables (CLAUDE.md §8).
 *
 * Seed : une économie réaliste (u1…u24 qui s'offrent des cadeaux, datée
 * sur 30 jours) est insérée une seule fois pour que les tableaux vivent
 * en dev — ce sont de vraies écritures, marquées `ref_id LIKE '%:seed'`.
 */
@Injectable()
export class StatsService implements OnModuleInit {
  private readonly logger = new Logger(StatsService.name);
  private pool: sql.ConnectionPool | null = null;

  /** Vrai si la base est configurée. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Stats désactivées : SQL_* non configurés.');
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
    try {
      // LedgerService crée la table avant nous (ordre des providers) ;
      // garde au cas où l'ordre changerait sur une base vierge.
      await this.seedIfEmpty();
    } catch (error) {
      this.logger.warn(`Seed démo impossible : ${String(error)}`);
    }
    this.logger.log('Stats connectées (agrégats du grand livre).');
  }

  /** Économie de démo : ~120 envois de cadeaux datés sur 30 jours. */
  private async seedIfEmpty(): Promise<void> {
    const seeded = await this.pool!.request().query(
      `SELECT TOP 1 id FROM dbo.ledger_entries WHERE ref_id LIKE '%:seed'`,
    );
    if (seeded.recordset.length > 0) return;
    const sendable = gifts.filter((g) => g.tier !== 'lucky');
    const now = Date.now();
    let rows = 0;
    for (let i = 0; i < SEED_NAMES.length; i++) {
      const userId = `u${i + 1}`;
      // Budget de départ (écriture de crédit normale, marquée seed).
      const budget = 20000 + Math.floor(Math.random() * 600000);
      await this.insertEntry(
        userId, 'coins', 'seed_grant', budget, 'grant:seed', new Date(now),
      );
      // 2 à 7 envois de cadeaux vers d'autres membres du vivier.
      const sends = 2 + Math.floor(Math.random() * 6);
      let spent = 0;
      for (let s = 0; s < sends; s++) {
        const gift = sendable[Math.floor(Math.random() * sendable.length)];
        const qty = 1 + Math.floor(Math.random() * 30);
        const cost = gift.priceCoins * qty;
        if (spent + cost > budget) continue;
        spent += cost;
        let host = Math.floor(Math.random() * SEED_NAMES.length);
        if (host === i) host = (host + 1) % SEED_NAMES.length;
        // Daté aléatoirement sur 30 jours (jour/semaine/mois diffèrent).
        const at = new Date(
          now - Math.floor(Math.random() * 30 * 24 * 3600 * 1000),
        );
        const ref = `gift:${gift.id}x${qty}:seed`;
        await this.insertEntry(
          userId, 'coins', 'spend_gift', -cost, ref, at,
        );
        await this.insertEntry(
          `u${host + 1}`, 'diamonds', 'receive_gift',
          Math.floor(cost / 2), ref, at,
        );
        rows += 2;
      }
    }
    this.logger.log(`Économie de démo seedée (${rows} écritures).`);
  }

  private async insertEntry(
    userId: string,
    currency: string,
    type: string,
    amount: number,
    refId: string,
    createdAt: Date,
  ): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('c', sql.NVarChar, currency)
      .input('t', sql.NVarChar, type)
      .input('a', sql.Int, amount)
      .input('r', sql.NVarChar, refId)
      .input('d', sql.DateTime2, createdAt)
      .query(
        `INSERT INTO dbo.ledger_entries
           (user_id, currency, entry_type, amount, ref_id, created_at)
         VALUES (@u, @c, @t, @a, @r, @d)`,
      );
  }

  private cutoff(scope: Scope): Date | null {
    const day = 24 * 3600 * 1000;
    switch (scope) {
      case 'day':
        return new Date(Date.now() - day);
      case 'week':
        return new Date(Date.now() - 7 * day);
      case 'month':
        return new Date(Date.now() - 30 * day);
      default:
        return null;
    }
  }

  /** Top 10 d'un tableau : SUM des écritures concernées sur la portée. */
  async ranking(board: Board, scope: Scope): Promise<RankingEntryDto[]> {
    // donors = richesse (coins offerts), receivers = charme (diamants).
    const givers = board === 'wealth' || board === 'donors';
    const since = this.cutoff(scope);
    const request = this.pool!.request();
    if (since) request.input('s', sql.DateTime2, since);
    const result = await request.query(`
      SELECT TOP 10 user_id AS userId,
             ${givers ? 'SUM(-amount)' : 'SUM(amount)'} AS score
      FROM dbo.ledger_entries
      WHERE entry_type = '${givers ? 'spend_gift' : 'receive_gift'}'
        ${since ? 'AND created_at >= @s' : ''}
      GROUP BY user_id
      ORDER BY score DESC`);
    return result.recordset.map((row) => ({
      userId: row.userId as string,
      name: this.displayName(row.userId as string),
      score: Number(row.score),
    }));
  }

  /** Agrégats d'un profil + mur de cadeaux reçus (parsé des `ref_id`). */
  async profile(userId: string): Promise<ProfileStatsDto> {
    const totals = await this.pool!.request()
      .input('u', sql.NVarChar, userId).query(`
        SELECT
          (SELECT COALESCE(SUM(-amount), 0) FROM dbo.ledger_entries
            WHERE user_id = @u AND entry_type = 'spend_gift')
            AS coinsSpent,
          (SELECT COALESCE(SUM(amount), 0) FROM dbo.ledger_entries
            WHERE user_id = @u AND entry_type = 'receive_gift')
            AS diamondsReceived`);
    const { coinsSpent, diamondsReceived } = totals.recordset[0] as {
      coinsSpent: number;
      diamondsReceived: number;
    };

    // Mur : qty par cadeau, extraite des ref_id `gift:<id>x<qty>:…`.
    const received = await this.pool!.request()
      .input('u', sql.NVarChar, userId).query(`
        SELECT ref_id AS refId FROM dbo.ledger_entries
        WHERE user_id = @u AND entry_type = 'receive_gift'`);
    const counts = new Map<string, number>();
    for (const row of received.recordset) {
      const match = /^gift:(\w+)x(\d+):/.exec((row.refId as string) ?? '');
      if (!match) continue;
      counts.set(
        match[1],
        (counts.get(match[1]) ?? 0) + Number(match[2]),
      );
    }
    const giftWall = [...counts.entries()]
      .map(([giftId, count]) => ({
        giftId,
        emoji: gifts.find((g) => g.id === giftId)?.emoji ?? '🎁',
        count,
      }))
      .sort((a, b) => b.count - a.count)
      .slice(0, 8);

    return {
      userId,
      coinsSpent,
      diamondsReceived,
      // Courbe douce : niveau ≈ racine carrée de la valeur échangée.
      wealthLevel: Math.floor(Math.sqrt(coinsSpent / 500)),
      charmLevel: Math.floor(Math.sqrt(diamondsReceived / 250)),
      giftWall,
    };
  }

  private displayName(userId: string): string {
    const match = /^u(\d+)$/.exec(userId);
    if (match) {
      const index = Number(match[1]) - 1;
      if (index >= 0 && index < SEED_NAMES.length) {
        return SEED_NAMES[index];
      }
    }
    return 'مستخدم';
  }
}
