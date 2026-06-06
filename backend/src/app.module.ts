import { Module } from '@nestjs/common';
import { BearerGuard } from './auth/bearer.guard';
import { CatalogController } from './catalog/catalog.controller';
import { HealthController } from './health.controller';
import { GiftsController } from './ledger/gifts.controller';
import { LedgerService } from './ledger/ledger.service';
import { WalletController } from './ledger/wallet.controller';
import { RtcController } from './rtc/rtc.controller';

/**
 * Module racine — 6.1 : santé, catalogues, jetons RTC ; 6.2 : grand livre
 * des coins (Azure SQL, append-only double entrée) + portefeuille + envoi
 * de cadeaux où le serveur fait autorité sur la valeur.
 */
@Module({
  controllers: [
    HealthController,
    CatalogController,
    RtcController,
    WalletController,
    GiftsController,
  ],
  providers: [LedgerService, BearerGuard],
})
export class AppModule {}
