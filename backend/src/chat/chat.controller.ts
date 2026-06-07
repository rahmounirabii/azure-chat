import {
  Body,
  Controller,
  Get,
  HttpException,
  HttpStatus,
  Param,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { ModerationService } from '../safety/moderation.service';
import { SafetyService } from '../safety/safety.service';
import {
  ChatService,
  ConversationDto,
  DmMessageDto,
  SendBody,
} from './chat.service';

const PEER_ID = /^[\w-]{1,64}$/;

/**
 * Messagerie privée temps réel (8.2). Identité = jeton Bearer ; l'id de
 * conversation **est** l'id de l'interlocuteur. La livraison instantanée
 * passe par Azure Web PubSub (URL signée via `negotiate`).
 */
@Controller('chat')
@UseGuards(BearerGuard)
export class ChatController {
  constructor(private readonly chat: ChatService,
    private readonly moderation: ModerationService,
    private readonly safety: SafetyService,
  ) {}

  private ensureConfigured(): void {
    if (!this.chat.configured) {
      throw new HttpException(
        'Chat non configuré (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  private checkPeer(peerId: string): void {
    if (!PEER_ID.test(peerId)) {
      throw new HttpException('peerId invalide.', HttpStatus.BAD_REQUEST);
    }
  }

  @Get('negotiate')
  async negotiate(@Req() request: AuthedRequest): Promise<{ url: string }> {
    this.ensureConfigured();
    return this.chat.negotiate(request.userId);
  }

  @Get('conversations')
  async conversations(
    @Req() request: AuthedRequest,
  ): Promise<ConversationDto[]> {
    this.ensureConfigured();
    return this.chat.conversations(request.userId);
  }

  @Get(':peerId/messages')
  async messages(
    @Req() request: AuthedRequest,
    @Param('peerId') peerId: string,
  ): Promise<DmMessageDto[]> {
    this.ensureConfigured();
    this.checkPeer(peerId);
    return this.chat.messages(request.userId, peerId);
  }

  @Post(':peerId/messages')
  async send(
    @Req() request: AuthedRequest,
    @Param('peerId') peerId: string,
    @Body() body: SendBody,
    @Query('userName') userName?: string,
  ): Promise<DmMessageDto> {
    this.ensureConfigured();
    this.checkPeer(peerId);
    const text = (body.text ?? '').trim();
    if (text.length > 1000) {
      throw new HttpException('text trop long.', HttpStatus.BAD_REQUEST);
    }
    if (body.type === 'text' && text.length === 0) {
      throw new HttpException('text requis.', HttpStatus.BAD_REQUEST);
    }
    // Mute (9.3) : un compte mis en sourdine n'émet plus de texte.
    if (await this.safety.hasActiveSanction(request.userId, 'mute')) {
      throw new HttpException(
        'تم كتم حسابك مؤقتاً.',
        HttpStatus.FORBIDDEN,
      );
    }
    // Modération temps réel (9.2) : refus net si sévérité ≥ 4 ; chaque
    // refus est un strike (5 en 24 h → auto-mute 30 min — 9.3).
    if (!(await this.moderation.checkText(text)).allowed) {
      void this.safety.moderationStrike(request.userId);
      throw new HttpException(
        'محتوى مخالف لإرشادات المجتمع.',
        HttpStatus.UNPROCESSABLE_ENTITY,
      );
    }
    return this.chat.send(
      request.userId,
      (userName ?? 'أنا').slice(0, 64),
      peerId,
      { ...body, text },
    );
  }
}
