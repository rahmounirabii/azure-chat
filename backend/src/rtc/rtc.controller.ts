import {
  Body,
  Controller,
  HttpException,
  HttpStatus,
  Post,
} from '@nestjs/common';
import { generateToken04 } from './zego_token';

/**
 * Jetons RTC ZEGOCLOUD générés **côté serveur** (principe : l'AppSign ne
 * doit jamais être distribué en production — docs/ARCHITECTURE.md).
 *
 * Activation : variables d'app `ZEGO_APP_ID` + `ZEGO_SERVER_SECRET`
 * (console.zegocloud.com) sur l'App Service :
 * `az webapp config appsettings set … ZEGO_SERVER_SECRET=…`
 */
@Controller('rtc')
export class RtcController {
  @Post('token')
  token(@Body() body: { userId?: string; roomId?: string }): {
    token: string;
    appId: number;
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
    const userId = body.userId ?? 'anonymous';
    const effectiveSeconds = 3600; // jetons courts, renouvelés par l'app.
    return {
      token: generateToken04(appId, userId, secret, effectiveSeconds, ''),
      appId,
      expiresInSeconds: effectiveSeconds,
    };
  }
}
