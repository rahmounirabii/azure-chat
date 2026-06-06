import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as jose from 'jose';
import * as sql from 'mssql';
import { coinPacks } from '../catalog/catalog.data';
import { LedgerService } from '../ledger/ledger.service';

/** Plateformes de reçu acceptées. */
export const PLATFORMS = ['google', 'apple', 'dev'] as const;
export type Platform = (typeof PLATFORMS)[number];

/** Résultat d'une validation. */
export interface IapResultDto {
  ok: boolean;
  alreadyProcessed: boolean;
  credited: number;
  coins: number;
}

/**
 * Achats intégrés (6.3) — **le serveur ne crédite jamais sur parole du
 * client** (docs/MONETIZATION_COMPLIANCE.md) :
 *
 * 1. le pack (coins + bonus) est lu au **catalogue serveur** ;
 * 2. le reçu est **validé auprès du store** (Google Play Developer API —
 *    implémentée, s'active avec `GOOGLE_PLAY_SA` ; Apple App Store Server
 *    API — 501 tant que les identifiants n'existent pas) ;
 * 3. **anti-rejeu** : le jeton de reçu est UNIQUE en base — un même reçu
 *    ne crédite qu'une fois, même en course ;
 * 4. le crédit est une écriture `iap_credit` du grand livre append-only.
 *
 * `dev` : bac à sable explicite (`DEV_FAKE_IAP=true`, OFF en production)
 * pour exercer tout le pipeline sans compte store.
 */
@Injectable()
export class IapService implements OnModuleInit {
  private readonly logger = new Logger(IapService.name);
  private pool: sql.ConnectionPool | null = null;

  constructor(private readonly ledger: LedgerService) {}

  /** Vrai si la base est configurée. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('IAP désactivés : SQL_* non configurés.');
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
    this.logger.log('IAP connectés (reçus + grand livre).');
  }

  private async ensureSchema(): Promise<void> {
    await this.pool!.request().query(`
      IF OBJECT_ID('dbo.iap_receipts') IS NULL
      BEGIN
        CREATE TABLE dbo.iap_receipts (
          id BIGINT IDENTITY(1,1) PRIMARY KEY,
          user_id NVARCHAR(64) NOT NULL,
          platform NVARCHAR(8) NOT NULL,
          product_id NVARCHAR(32) NOT NULL,
          store_token NVARCHAR(450) NOT NULL,
          coins INT NOT NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
          CONSTRAINT uq_iap_token UNIQUE (store_token)
        );
      END
    `);
  }

  /** Valide [token] et crédite une seule fois. */
  async validate(
    userId: string,
    platform: Platform,
    productId: string,
    token: string,
  ): Promise<IapResultDto> {
    const pack = coinPacks.find((p) => p.id === productId);
    if (!pack) throw new Error('PACK_INCONNU');
    const total = pack.coins + pack.bonusCoins;

    // 1) Vérification auprès de la plateforme (avant toute écriture).
    switch (platform) {
      case 'google':
        await this.verifyGoogle(productId, token);
        break;
      case 'apple':
        // Identifiants App Store Connect requis (bloquant externe) ; on
        // implémentera la App Store Server API (JWS x5c) à réception.
        throw new Error('APPLE_NON_CONFIGURE');
      case 'dev':
        if (process.env.DEV_FAKE_IAP !== 'true') {
          throw new Error('DEV_IAP_DESACTIVE');
        }
        if (!token.startsWith('dev:')) throw new Error('RECU_INVALIDE');
        break;
    }

    // 2) Anti-rejeu : INSERT d'abord — la contrainte UNIQUE est le verrou.
    try {
      await this.pool!.request()
        .input('u', sql.NVarChar, userId)
        .input('p', sql.NVarChar, platform)
        .input('i', sql.NVarChar, productId)
        .input('t', sql.NVarChar, token.slice(0, 450))
        .input('c', sql.Int, total)
        .query(
          `INSERT INTO dbo.iap_receipts
             (user_id, platform, product_id, store_token, coins)
           VALUES (@u, @p, @i, @t, @c)`,
        );
    } catch (error) {
      if (String(error).includes('uq_iap_token')) {
        // Reçu déjà traité : idempotent, AUCUN nouveau crédit.
        return {
          ok: true,
          alreadyProcessed: true,
          credited: 0,
          coins: await this.ledger.balance(userId, 'coins'),
        };
      }
      throw error;
    }

    // 3) Crédit du grand livre (append-only).
    await this.ledger.credit(
      userId,
      'coins',
      total,
      'iap_credit',
      `iap:${platform}:${productId}`,
    );
    this.logger.log(`IAP ${platform}/${productId} → +${total} (${userId})`);
    return {
      ok: true,
      alreadyProcessed: false,
      credited: total,
      coins: await this.ledger.balance(userId, 'coins'),
    };
  }

  /**
   * Google Play Developer API : `purchases.products.get` authentifié par
   * le compte de service (`GOOGLE_PLAY_SA` = JSON, `ANDROID_PACKAGE`).
   * Le reçu n'est accepté que si `purchaseState === 0` (acheté).
   */
  private async verifyGoogle(
    productId: string,
    purchaseToken: string,
  ): Promise<void> {
    const raw = process.env.GOOGLE_PLAY_SA;
    const pkg = process.env.ANDROID_PACKAGE;
    if (!raw || !pkg) throw new Error('GOOGLE_NON_CONFIGURE');
    const sa = JSON.parse(raw) as {
      client_email: string;
      private_key: string;
    };
    // JWT compte de service → jeton d'accès OAuth2.
    const key = await jose.importPKCS8(sa.private_key, 'RS256');
    const assertion = await new jose.SignJWT({
      scope: 'https://www.googleapis.com/auth/androidpublisher',
    })
      .setProtectedHeader({ alg: 'RS256' })
      .setIssuer(sa.client_email)
      .setAudience('https://oauth2.googleapis.com/token')
      .setIssuedAt()
      .setExpirationTime('5m')
      .sign(key);
    const tokenResponse = await fetch(
      'https://oauth2.googleapis.com/token',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
          assertion,
        }),
      },
    );
    if (!tokenResponse.ok) throw new Error('GOOGLE_OAUTH_REFUSE');
    const { access_token: accessToken } = (await tokenResponse.json()) as {
      access_token: string;
    };
    // Produit consommable : androidpublisher.purchases.products.get.
    const verifyResponse = await fetch(
      'https://androidpublisher.googleapis.com/androidpublisher/v3/' +
        `applications/${pkg}/purchases/products/` +
        `${encodeURIComponent(`coins_${productId}`)}/tokens/` +
        `${encodeURIComponent(purchaseToken)}`,
      { headers: { Authorization: `Bearer ${accessToken}` } },
    );
    if (!verifyResponse.ok) throw new Error('RECU_REFUSE_PAR_GOOGLE');
    const purchase = (await verifyResponse.json()) as {
      purchaseState?: number;
    };
    if (purchase.purchaseState !== 0) throw new Error('RECU_NON_ACHETE');
  }
}
