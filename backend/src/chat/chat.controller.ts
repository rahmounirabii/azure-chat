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
  constructor(private readonly chat: ChatService) {}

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
    return this.chat.send(
      request.userId,
      (userName ?? 'أنا').slice(0, 64),
      peerId,
      { ...body, text },
    );
  }
}
