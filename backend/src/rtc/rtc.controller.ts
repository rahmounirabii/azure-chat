import {
  Controller,
  HttpException,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { generateToken04 } from './zego_token';

/**
 * Jetons RTC ZEGOCLOUD générés **côté serveur** (principe : l'AppSign ne
 * doit jamais être distribué en production — docs/ARCHITECTURE.md).
 *
 * L'identité signée dans le jeton vient du **Bearer** (jamais du corps),
 * et la réponse inclut cet `uid` : l'app se connecte au canal avec —
 * même schéma que `/games/code`.
 *
 * Activation : variables d'app `ZEGO_APP_ID` + `ZEGO_SERVER_SECRET`
 * (console.zegocloud.com) sur l'App Service :
 * `az webapp config appsettings set … ZEGO_SERVER_SECRET=…`
 */
@Controller('rtc')
@UseGuards(BearerGuard)
export class RtcController {
  @Post('token')
  token(@Req() request: AuthedRequest): {
    token: string;
    appId: number;
    uid: string;
    expiresInSeconds: number;
  } {
    const appId = Number(process.env.ZEGO_APP_ID ?? 0);
    const secret = process.env.ZEGO_SERVER_SECRET ?? '';
    if (!appId || secret.length !== 32) {
      throw new HttpException(
        'RTC non configuré : définir ZEGO_APP_ID et ZEGO_SERVER_SECRET ' +
          '(32 caractères) sur l’App Service.',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    const userId = request.userId; // identité du Bearer, jamais du corps.
    const effectiveSeconds = 3600; // jetons courts, renouvelés par l'app.
    return {
      token: generateToken04(appId, userId, secret, effectiveSeconds, ''),
      appId,
      uid: userId,
      expiresInSeconds: effectiveSeconds,
    };
  }
}
