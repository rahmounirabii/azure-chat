import {
  Body,
  Controller,
  Get,
  Headers,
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
  AgencyService,
  HostStatus,
  WithdrawalDto,
} from './agency.service';

/**
 * Agences & retraits (Phase 10 — docs/PAYOUTS_AGENCIES.md). Les
 * endpoints admin (x-admin-key) sont le contrat du futur panneau.
 */
@Controller('agency')
export class AgencyController {
  constructor(private readonly agency: AgencyService) {}

  private ensureConfigured(): void {
    if (!this.agency.configured) {
      throw new HttpException(
        'Agences non configurées (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  private ensureAdmin(adminKey?: string): void {
    const expected = process.env.ADMIN_KEY ?? '';
    if (!expected || adminKey !== expected) {
      throw new HttpException('x-admin-key invalide.', HttpStatus.FORBIDDEN);
    }
  }

  @Get('me')
  @UseGuards(BearerGuard)
  async me(@Req() request: AuthedRequest): Promise<HostStatus> {
    this.ensureConfigured();
    return this.agency.hostStatus(request.userId);
  }

  @Post('withdrawals')
  @UseGuards(BearerGuard)
  async requestWithdrawal(
    @Req() request: AuthedRequest,
    @Body() body: { diamonds?: number },
  ): Promise<{ withdrawal: WithdrawalDto }> {
    this.ensureConfigured();
    const diamonds = Number(body.diamonds ?? 0);
    if (!Number.isInteger(diamonds) || diamonds <= 0) {
      throw new HttpException('diamonds invalide.', HttpStatus.BAD_REQUEST);
    }
    const result = await this.agency.requestWithdrawal(
      request.userId,
      diamonds,
    );
    if (!result.ok) {
      // Codes métier : l'app affiche le bon message localisé.
      const statuses: Record<string, HttpStatus> = {
        not_host: HttpStatus.FORBIDDEN,
        kyc: HttpStatus.FORBIDDEN,
        min: HttpStatus.BAD_REQUEST,
        balance: HttpStatus.PAYMENT_REQUIRED,
      };
      throw new HttpException(result.code, statuses[result.code]);
    }
    return { withdrawal: result.withdrawal };
  }

  @Get('withdrawals')
  @UseGuards(BearerGuard)
  async myWithdrawals(
    @Req() request: AuthedRequest,
  ): Promise<{ withdrawals: WithdrawalDto[] }> {
    this.ensureConfigured();
    return { withdrawals: await this.agency.myWithdrawals(request.userId) };
  }

  // ─── Administration (futur panneau) ───

  @Post('admin/agencies')
  async createAgency(
    @Body()
    body: {
      name?: string;
      badge?: string;
      ownerUser?: string;
      commissionPct?: number;
    },
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ id: number }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    if (!body.name || !body.ownerUser) {
      throw new HttpException(
        'name et ownerUser requis.',
        HttpStatus.BAD_REQUEST,
      );
    }
    return {
      id: await this.agency.createAgency({
        name: body.name,
        badge: body.badge,
        ownerUser: body.ownerUser,
        commissionPct: body.commissionPct,
      }),
    };
  }

  @Post('admin/agencies/:id/hosts')
  async attachHost(
    @Param('id') id: string,
    @Body() body: { userId?: string; kycVerified?: boolean },
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    if (!body.userId) {
      throw new HttpException('userId requis.', HttpStatus.BAD_REQUEST);
    }
    await this.agency.attachHost(
      Number(id),
      body.userId,
      body.kycVerified === true,
    );
    return { ok: true };
  }

  @Get('admin/withdrawals')
  async listWithdrawals(
    @Query('status') status?: string,
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ withdrawals: Record<string, unknown>[] }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    return {
      withdrawals: await this.agency.listWithdrawals(status ?? 'pending'),
    };
  }

  @Post('admin/withdrawals/:id/decision')
  async decide(
    @Param('id') id: string,
    @Body() body: { decision?: string; note?: string },
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ ok: boolean }> {
    this.ensureConfigured();
    this.ensureAdmin(adminKey);
    const decision = body.decision;
    if (
      decision !== 'approve' &&
      decision !== 'reject' &&
      decision !== 'paid'
    ) {
      throw new HttpException(
        'decision (approve|reject|paid) requise.',
        HttpStatus.BAD_REQUEST,
      );
    }
    const result = await this.agency.decide(
      Number(id),
      decision,
      body.note,
      'admin',
    );
    if (!result.ok) {
      throw new HttpException(
        result.error ?? 'refusé',
        HttpStatus.CONFLICT,
      );
    }
    return { ok: true };
  }
}
