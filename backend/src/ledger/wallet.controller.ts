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
import { LedgerEntry, LedgerService } from './ledger.service';

/**
 * Portefeuille adossé au grand livre. **L'identité vient du jeton Bearer**
 * (garde Entra) — jamais d'un paramètre client.
 *
 * `POST /wallet/admin/:userId/grant` reste une opération d'administration
 * (en-tête `x-admin-key`) qui simule une recharge validée tant que l'IAP
 * réel (6.3) n'est pas branché.
 */
@Controller('wallet')
export class WalletController {
  constructor(private readonly ledger: LedgerService) {}

  private ensureConfigured(): void {
    if (!this.ledger.configured) {
      throw new HttpException(
        'Grand livre non configuré (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
  }

  @Get('balance')
  @UseGuards(BearerGuard)
  async balance(
    @Req() request: AuthedRequest,
  ): Promise<{ coins: number; diamonds: number }> {
    this.ensureConfigured();
    return {
      coins: await this.ledger.balance(request.userId, 'coins'),
      diamonds: await this.ledger.balance(request.userId, 'diamonds'),
    };
  }

  @Get('entries')
  @UseGuards(BearerGuard)
  async entries(
    @Req() request: AuthedRequest,
    @Query('limit') limit?: string,
  ): Promise<LedgerEntry[]> {
    this.ensureConfigured();
    return this.ledger.entries(
      request.userId,
      Math.min(Number(limit ?? 20), 100),
    );
  }

  @Post('admin/:userId/grant')
  async grant(
    @Param('userId') userId: string,
    @Body() body: { amount?: number; refId?: string },
    @Headers('x-admin-key') adminKey?: string,
  ): Promise<{ coins: number }> {
    this.ensureConfigured();
    const expected = process.env.ADMIN_KEY ?? '';
    if (!expected || adminKey !== expected) {
      throw new HttpException('x-admin-key invalide.', HttpStatus.FORBIDDEN);
    }
    const amount = Number(body.amount ?? 0);
    if (!Number.isInteger(amount) || amount <= 0 || amount > 1000000) {
      throw new HttpException('amount invalide.', HttpStatus.BAD_REQUEST);
    }
    await this.ledger.credit(
      userId,
      'coins',
      amount,
      'grant_dev',
      body.refId,
    );
    return { coins: await this.ledger.balance(userId, 'coins') };
  }
}
