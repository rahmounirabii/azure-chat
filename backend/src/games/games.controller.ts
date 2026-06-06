import { createHmac } from 'node:crypto';
import {
  Controller,
  HttpException,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';

/** AppID de TEST public de la démo officielle SUD (dev uniquement). */
const SUD_TEST_APP_ID = '1461564080052506636';

/** Backend d'auth public de la démo SUD (fournit le `code` de test). */
const SUD_DEMO_LOGIN = 'https://prod-hellosud-base.s00.tech/login/v3';

/**
 * `code` d'authentification mini-jeux **SUD GIP** généré côté serveur
 * (Phase 7) : format vérifié dans `sud-gip-auth-nodejs` = **JWT HS256
 * `{uid, app_id, exp}`** signé par l'`appSecret` — qui ne doit jamais
 * être distribué dans l'app (même principe que `/rtc/token`).
 *
 * - **Production** : `GAME_APP_ID` + `GAME_APP_SECRET` (compte SUD du
 *   client) sur l'App Service → signature locale.
 * - **Dev** (`DEV_ALLOW_ANON=true`, pas de secret) : proxy du backend de
 *   démo SUD avec l'AppID de test public — permet de jouer aux vrais
 *   jeux (Ludo, UMO) en environnement de test sans compte.
 */
@Controller('games')
@UseGuards(BearerGuard)
export class GamesController {
  @Post('code')
  async code(@Req() request: AuthedRequest): Promise<{
    code: string;
    appId: string;
    /** Identité signée dans le `code` — l'app DOIT la passer au SDK. */
    uid: string;
    expiresInSeconds: number;
  }> {
    const secret = process.env.GAME_APP_SECRET ?? '';
    const appId = process.env.GAME_APP_ID ?? '';
    const expiresInSeconds = 3600;

    // Production : signature locale (compte SUD du client).
    if (appId && secret) {
      const header = Buffer.from(
        JSON.stringify({ alg: 'HS256', typ: 'JWT' }),
      ).toString('base64url');
      const payload = Buffer.from(
        JSON.stringify({
          uid: request.userId, // identité du Bearer, jamais du corps.
          app_id: appId,
          exp: Math.floor(Date.now() / 1000) + expiresInSeconds,
        }),
      ).toString('base64url');
      const signature = createHmac('sha256', secret)
        .update(`${header}.${payload}`)
        .digest('base64url');
      return {
        code: `${header}.${payload}.${signature}`,
        appId,
        uid: request.userId,
        expiresInSeconds,
      };
    }

    // Dev : proxy du backend de démo SUD (AppID de test public).
    if (process.env.DEV_ALLOW_ANON === 'true') {
      const testAppId = appId || SUD_TEST_APP_ID;
      const response = await fetch(SUD_DEMO_LOGIN, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          user_id: request.userId,
          app_id: testAppId,
        }),
      });
      const json = (await response.json()) as {
        ret_code: number;
        data?: { code?: string };
      };
      if (json.ret_code !== 0 || !json.data?.code) {
        throw new HttpException(
          'Backend de démo SUD indisponible.',
          HttpStatus.BAD_GATEWAY,
        );
      }
      return {
        code: json.data.code,
        appId: testAppId,
        uid: request.userId,
        expiresInSeconds,
      };
    }

    throw new HttpException(
      'Mini-jeux non configurés : définir GAME_APP_ID et GAME_APP_SECRET ' +
        'sur l’App Service (compte SUD requis — docs/GAMES_SETUP.md).',
      HttpStatus.NOT_IMPLEMENTED,
    );
  }
}
