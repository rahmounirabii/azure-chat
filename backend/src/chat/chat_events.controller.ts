import { createHmac, timingSafeEqual } from 'node:crypto';
import {
  Controller,
  HttpCode,
  HttpException,
  HttpStatus,
  Options,
  Post,
  Req,
  Res,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import { RoomsService } from '../rooms/rooms.service';
import { ChatService } from './chat.service';

/**
 * Webhook des **événements système Web PubSub** (8.2b — présence) :
 * `connected` / `disconnected` arrivent en CloudEvents. Pas de Bearer ici
 * (c'est le service Azure qui appelle) — l'authenticité est vérifiée par
 * la **signature HMAC-SHA256 du connectionId** avec l'AccessKey
 * (en-tête `ce-signature`), plus la réponse d'abuse-protection (OPTIONS).
 */
@Controller('chat/events')
export class ChatEventsController {
  constructor(
    private readonly chat: ChatService,
    private readonly rooms: RoomsService,
  ) {}

  /** Clé d'accès extraite de la chaîne de connexion. */
  private get accessKey(): string {
    const conn = process.env.WEBPUBSUB_CONNECTION ?? '';
    return /AccessKey=([^;]+)/.exec(conn)?.[1] ?? '';
  }

  /** Abuse protection : Azure vérifie que ce webhook accepte l'origine. */
  @Options()
  validation(@Res({ passthrough: true }) response: Response): void {
    response.setHeader('WebHook-Allowed-Origin', '*');
  }

  @Post()
  @HttpCode(HttpStatus.OK)
  async event(@Req() request: Request): Promise<{ ok: boolean }> {
    const type = String(request.headers['ce-type'] ?? '');
    const userId = String(request.headers['ce-userid'] ?? '');
    const connectionId = String(request.headers['ce-connectionid'] ?? '');
    this.verifySignature(
      connectionId,
      String(request.headers['ce-signature'] ?? ''),
    );
    if (!userId) return { ok: true }; // connexion anonyme : ignorée.
    if (type === 'azure.webpubsub.sys.connected') {
      await this.chat.handleConnection(userId, true);
    } else if (type === 'azure.webpubsub.sys.disconnected') {
      await this.chat.handleConnection(userId, false);
      // Déconnecté = on libère ses sièges partout (état autoritaire).
      await this.rooms.releaseAllSeats(userId);
    }
    return { ok: true };
  }

  /** `ce-signature` = liste `sha256=HEX(HMAC(AccessKey, connectionId))`. */
  private verifySignature(connectionId: string, header: string): void {
    const key = this.accessKey;
    if (!key || !connectionId) {
      throw new HttpException('signature requise.', HttpStatus.UNAUTHORIZED);
    }
    const expected = createHmac('sha256', key)
      .update(connectionId)
      .digest('hex')
      .toUpperCase();
    const ok = header
      .split(',')
      .map((part) => part.trim().replace(/^sha256=/i, '').toUpperCase())
      .some(
        (candidate) =>
          candidate.length === expected.length &&
          timingSafeEqual(Buffer.from(candidate), Buffer.from(expected)),
      );
    if (!ok) {
      throw new HttpException('signature invalide.', HttpStatus.UNAUTHORIZED);
    }
  }
}
