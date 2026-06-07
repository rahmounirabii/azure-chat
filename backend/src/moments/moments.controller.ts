import {
  Body,
  Controller,
  Get,
  HttpException,
  HttpStatus,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { ModerationService } from '../safety/moderation.service';
import { SafetyService } from '../safety/safety.service';
import {
  CommentDto,
  MomentDto,
  MomentsService,
} from './moments.service';

/**
 * Fil Moments (D7 réel). Identité = jeton Bearer ; le pseudo affiché vient
 * du corps (provisoire — il viendra du profil serveur plus tard).
 */
@Controller('moments')
@UseGuards(BearerGuard)
export class MomentsController {
  constructor(private readonly moments: MomentsService,
    private readonly moderation: ModerationService,
    private readonly safety: SafetyService,
  ) {}

  private ensureConfigured(): void {
    if (!this.moments.configured) {
      throw new HttpException(
        'Moments non configurés (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  @Get()
  async feed(@Req() request: AuthedRequest): Promise<MomentDto[]> {
    this.ensureConfigured();
    return this.moments.feed(request.userId);
  }

  @Post()
  async publish(
    @Req() request: AuthedRequest,
    @Body() body: { text?: string; userName?: string; withImage?: boolean },
  ): Promise<MomentDto> {
    this.ensureConfigured();
    const text = (body.text ?? '').trim();
    if (text.length === 0 || text.length > 1000) {
      throw new HttpException('text invalide.', HttpStatus.BAD_REQUEST);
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
    return this.moments.publish(
      request.userId,
      (body.userName ?? 'أنا').slice(0, 64),
      text,
      body.withImage === true,
    );
  }

  @Post(':id/like')
  async like(
    @Req() request: AuthedRequest,
    @Param('id') id: string,
  ): Promise<{ liked: boolean; likesCount: number }> {
    this.ensureConfigured();
    return this.moments.toggleLike(id, request.userId);
  }

  @Get(':id/comments')
  async comments(@Param('id') id: string): Promise<CommentDto[]> {
    this.ensureConfigured();
    return this.moments.comments(id);
  }

  @Post(':id/comments')
  async addComment(
    @Req() request: AuthedRequest,
    @Param('id') id: string,
    @Body() body: { text?: string; userName?: string },
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    const text = (body.text ?? '').trim();
    if (text.length === 0 || text.length > 500) {
      throw new HttpException('text invalide.', HttpStatus.BAD_REQUEST);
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
    await this.moments.addComment(
      id,
      request.userId,
      (body.userName ?? 'أنا').slice(0, 64),
      text,
    );
    return { ok: true };
  }
}
