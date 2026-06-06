import {
  Controller,
  Get,
  HttpException,
  HttpStatus,
  Param,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import {
  Board,
  BOARDS,
  ProfileStatsDto,
  RankingEntryDto,
  Scope,
  SCOPES,
  StatsService,
} from './stats.service';

const USER_ID = /^[\w-]{1,64}$/;

/**
 * Classements & profils (8.3) — lecture seule, agrégats du grand livre.
 * Le client ne transmet jamais un score : il demande, le serveur calcule.
 */
@Controller()
@UseGuards(BearerGuard)
export class StatsController {
  constructor(private readonly stats: StatsService) {}

  private ensureConfigured(): void {
    if (!this.stats.configured) {
      throw new HttpException(
        'Stats non configurées (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  @Get('rankings/:board')
  async ranking(
    @Param('board') board: string,
    @Query('scope') scope?: string,
  ): Promise<RankingEntryDto[]> {
    this.ensureConfigured();
    if (!BOARDS.includes(board as Board)) {
      throw new HttpException(
        `board inconnu (${BOARDS.join('|')}).`,
        HttpStatus.BAD_REQUEST,
      );
    }
    const safeScope: Scope = SCOPES.includes(scope as Scope)
      ? (scope as Scope)
      : 'all';
    return this.stats.ranking(board as Board, safeScope);
  }

  @Get('profiles/me')
  async myProfile(@Req() request: AuthedRequest): Promise<ProfileStatsDto> {
    this.ensureConfigured();
    return this.stats.profile(request.userId);
  }

  @Get('profiles/:userId')
  async profile(@Param('userId') userId: string): Promise<ProfileStatsDto> {
    this.ensureConfigured();
    if (!USER_ID.test(userId)) {
      throw new HttpException('userId invalide.', HttpStatus.BAD_REQUEST);
    }
    return this.stats.profile(userId);
  }
}
