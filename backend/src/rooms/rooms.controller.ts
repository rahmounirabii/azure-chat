import {
  Body,
  Controller,
  HttpException,
  HttpStatus,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { RoomsService, SeatDto } from './rooms.service';

const ROOM_ID = /^[\w-]{1,64}$/;
const HOST_ACTIONS = ['mute', 'unmute', 'lock', 'unlock', 'kick'] as const;
type HostAction = (typeof HOST_ACTIONS)[number];

/**
 * Sièges de salon (Phase 5 backend) — le serveur fait autorité : prise de
 * siège transactionnelle, actions d'hôte réservées à l'occupant du
 * siège 0, état diffusé au groupe Web PubSub du salon.
 */
@Controller('rooms')
@UseGuards(BearerGuard)
export class RoomsController {
  constructor(private readonly rooms: RoomsService) {}

  private check(roomId: string, index?: number): void {
    if (!this.rooms.configured) {
      throw new HttpException(
        'Salons non configurés (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    if (!ROOM_ID.test(roomId)) {
      throw new HttpException('roomId invalide.', HttpStatus.BAD_REQUEST);
    }
    if (index !== undefined && (index < 0 || index > 8)) {
      throw new HttpException('siège invalide.', HttpStatus.BAD_REQUEST);
    }
  }

  @Post(':id/join')
  async join(
    @Req() request: AuthedRequest,
    @Param('id') roomId: string,
  ): Promise<{ seats: SeatDto[] }> {
    this.check(roomId);
    return { seats: await this.rooms.join(roomId, request.userId) };
  }

  @Post(':id/leave')
  async leave(
    @Req() request: AuthedRequest,
    @Param('id') roomId: string,
  ): Promise<{ ok: boolean }> {
    this.check(roomId);
    await this.rooms.leave(roomId, request.userId);
    return { ok: true };
  }

  @Post(':id/seats/:index/take')
  async take(
    @Req() request: AuthedRequest,
    @Param('id') roomId: string,
    @Param('index') indexRaw: string,
    @Body() body: { userName?: string },
  ): Promise<{ ok: boolean }> {
    const index = Number(indexRaw);
    this.check(roomId, index);
    const ok = await this.rooms.takeSeat(
      roomId,
      index,
      request.userId,
      body.userName ?? 'مستخدم',
    );
    if (!ok) {
      // Occupé ou verrouillé : l'app affiche l'état poussé par le serveur.
      throw new HttpException('siège indisponible.', HttpStatus.CONFLICT);
    }
    return { ok: true };
  }

  @Post(':id/seats/release')
  async release(
    @Req() request: AuthedRequest,
    @Param('id') roomId: string,
  ): Promise<{ ok: boolean }> {
    this.check(roomId);
    await this.rooms.releaseSeat(roomId, request.userId);
    return { ok: true };
  }

  @Post(':id/seats/:index/:action')
  async hostAction(
    @Req() request: AuthedRequest,
    @Param('id') roomId: string,
    @Param('index') indexRaw: string,
    @Param('action') action: string,
  ): Promise<{ ok: boolean }> {
    const index = Number(indexRaw);
    this.check(roomId, index);
    if (!HOST_ACTIONS.includes(action as HostAction)) {
      throw new HttpException('action inconnue.', HttpStatus.BAD_REQUEST);
    }
    const ok = await this.rooms.hostAction(
      roomId,
      request.userId,
      index,
      action as HostAction,
    );
    if (!ok) {
      throw new HttpException(
        'réservé à l’hôte (siège 0).',
        HttpStatus.FORBIDDEN,
      );
    }
    return { ok: true };
  }
}
