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

/**
 * Jetons de session mini-jeux générés **côté serveur** (Phase 7) : le
 * secret du fournisseur (SUD MGP « SSToken » / ZEGO MiniGame) ne doit
 * jamais être distribué dans l'app — même principe que `/rtc/token`.
 *
 * Activation : `GAME_APP_ID` + `GAME_APP_SECRET` (console du fournisseur)
 * sur l'App Service. Le format émis ici est un JWT HS256 `{uid, app_id,
 * exp}` — à ajuster au format exact du fournisseur retenu à la signature
 * du compte (SUD documente son SSToken dans son SDK serveur).
 */
@Controller('games')
@UseGuards(BearerGuard)
export class GamesController {
  @Post('token')
  token(@Req() request: AuthedRequest): {
    token: string;
    appId: string;
    expiresInSeconds: number;
  } {
    const appId = process.env.GAME_APP_ID ?? '';
    const secret = process.env.GAME_APP_SECRET ?? '';
    if (!appId || !secret) {
      throw new HttpException(
        'Mini-jeux non configurés : définir GAME_APP_ID et ' +
          'GAME_APP_SECRET sur l’App Service (compte SUD/ZEGO requis).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    const expiresInSeconds = 3600;
    const header = Buffer.from(
      JSON.stringify({ alg: 'HS256', typ: 'JWT' }),
    ).toString('base64url');
    const payload = Buffer.from(
      JSON.stringify({
        uid: request.userId, // identité du jeton Bearer, jamais du corps.
        app_id: appId,
        exp: Math.floor(Date.now() / 1000) + expiresInSeconds,
      }),
    ).toString('base64url');
    const signature = createHmac('sha256', secret)
      .update(`${header}.${payload}`)
      .digest('base64url');
    return {
      token: `${header}.${payload}.${signature}`,
      appId,
      expiresInSeconds,
    };
  }
}
