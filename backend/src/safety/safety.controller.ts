import {
  Body,
  Controller,
  Delete,
  Get,
  Headers,
  HttpException,
  HttpStatus,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { SafetyService } from './safety.service';

/** Types de cible signalables. */
const TARGET_TYPES = ['user', 'room', 'message', 'moment'];

/**
 * Trust & Safety (Phase 9.1) — signalements et blocages. L'auteur est
 * TOUJOURS l'identité du Bearer (jamais le corps).
 */
@Controller('safety')
@UseGuards(BearerGuard)
export class SafetyController {
  constructor(private readonly safety: SafetyService) {}

  private ensureConfigured(): void {
    if (!this.safety.configured) {
      throw new HttpException(
        'Safety non configuré (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  @Post('report')
  async report(
    @Req() request: AuthedRequest,
    @Body()
    body: {
      targetType?: string;
      targetId?: string;
      reason?: string;
      details?: string;
      roomId?: string;
    },
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    const { targetType, targetId, reason } = body;
    if (
      !targetType ||
      !TARGET_TYPES.includes(targetType) ||
      !targetId ||
      !reason
    ) {
      throw new HttpException(
        'targetType (user|room|message|moment), targetId et reason requis.',
        HttpStatus.BAD_REQUEST,
      );
    }
    await this.safety.report({
      fromUser: request.userId,
      targetType,
      targetId: String(targetId).slice(0, 128),
      reason: String(reason).slice(0, 64),
      details: body.details
        ? String(body.details).slice(0, 500)
        : undefined,
      roomId: body.roomId ? String(body.roomId).slice(0, 64) : undefined,
    });
    return { ok: true };
  }

  @Post('block/:userId')
  async block(
    @Req() request: AuthedRequest,
    @Param('userId') userId: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    if (!userId || userId === request.userId) {
      throw new HttpException(
        'userId invalide.',
        HttpStatus.BAD_REQUEST,
      );
    }
    await this.safety.block(request.userId, userId);
    return { ok: true };
  }

  @Delete('block/:userId')
  async unblock(
    @Req() request: AuthedRequest,
    @Param('userId') userId: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    await this.safety.unblock(request.userId, userId);
    return { ok: true };
  }

  @Get('blocks')
  async blocks(
    @Req() request: AuthedRequest,
  ): Promise<{ blockedIds: string[] }> {
    this.ensureConfigured();
    return { blockedIds: await this.safety.blocks(request.userId) };
  }

  // ─── Sanctions (9.3) — administration (futur panneau admin) ───

  private ensureAdmin(adminKey?: string): void {
    const expected = process.env.ADMIN_KEY ?? '';
    if (!expected || adminKey !== expected) {
      throw new HttpException('x-admin-key invalide.', HttpStatus.FORBIDDEN);
    }
  }

  @Post('admin/sanction')
  async sanction(
    @Body()
    body: {
      userId?: string;
      type?: string;
      reason?: string;
      minutes?: number;
    },
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    const { userId, type, reason } = body;
    if (!userId || (type !== 'mute' && type !== 'ban') || !reason) {
      throw new HttpException(
        'userId, type (mute|ban) et reason requis.',
        HttpStatus.BAD_REQUEST,
      );
    }
    const minutes =
      body.minutes == null ? undefined : Number(body.minutes);
    if (minutes !== undefined && (!Number.isInteger(minutes) || minutes <= 0)) {
      throw new HttpException('minutes invalide.', HttpStatus.BAD_REQUEST);
    }
    await this.safety.sanction({
      userId,
      type,
      reason,
      issuedBy: 'admin',
      minutes,
    });
    return { ok: true };
  }

  @Delete('admin/sanction/:userId/:type')
  async liftSanction(
    @Param('userId') userId: string,
    @Param('type') type: string,
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    await this.safety.lift(userId, type);
    return { ok: true };
  }

  @Get('admin/sanctions/:userId')
  async sanctions(
    @Param('userId') userId: string,
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ sanctions: Record<string, unknown>[] }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    return { sanctions: await this.safety.sanctions(userId) };
  }
}
