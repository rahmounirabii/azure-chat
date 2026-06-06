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
} from '@nestjs/common';
import { LedgerEntry, LedgerService } from './ledger.service';

/**
 * Portefeuille adossé au grand livre.
 *
 * `POST /wallet/:id/grant` simule une recharge validée tant que l'IAP
 * réel (6.3) n'est pas branché — protégé par l'en-tête `x-admin-key`
 * (appsetting `ADMIN_KEY`). L'authentification Bearer (Entra) des
 * endpoints utilisateurs arrive avec 6.3.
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

  @Get(':userId/balance')
  async balance(
    @Param('userId') userId: string,
  ): Promise<{ coins: number; diamonds: number }> {
    this.ensureConfigured();
    return {
      coins: await this.ledger.balance(userId, 'coins'),
      diamonds: await this.ledger.balance(userId, 'diamonds'),
    };
  }

  @Get(':userId/entries')
  async entries(
    @Param('userId') userId: string,
    @Query('limit') limit?: string,
  ): Promise<LedgerEntry[]> {
    this.ensureConfigured();
    return this.ledger.entries(userId, Math.min(Number(limit ?? 20), 100));
  }

  @Post(':userId/grant')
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
