import { Module } from '@nestjs/common';
import { AgencyController } from './agency/agency.controller';
import { AgencyService } from './agency/agency.service';
import { BearerGuard } from './auth/bearer.guard';
import { CatalogController } from './catalog/catalog.controller';
import { ChatController } from './chat/chat.controller';
import { ChatService } from './chat/chat.service';
import { ChatEventsController } from './chat/chat_events.controller';
import { GamesController } from './games/games.controller';
import { HealthController } from './health.controller';
import { MediaController } from './media/media.controller';
import { MediaService } from './media/media.service';
import { IapController } from './iap/iap.controller';
import { IapService } from './iap/iap.service';
import { GiftsController } from './ledger/gifts.controller';
import { LedgerService } from './ledger/ledger.service';
import { WalletController } from './ledger/wallet.controller';
import { MomentsController } from './moments/moments.controller';
import { MomentsService } from './moments/moments.service';
import { RoomsController } from './rooms/rooms.controller';
import { RoomsService } from './rooms/rooms.service';
import { RtcController } from './rtc/rtc.controller';
import { ModerationService } from './safety/moderation.service';
import { SafetyController } from './safety/safety.controller';
import { SafetyService } from './safety/safety.service';
import { StatsController } from './stats/stats.controller';
import { StatsService } from './stats/stats.service';

/**
 * Module racine — 6.1 : santé, catalogues, jetons RTC ; 6.2 : grand livre
 * des coins (Azure SQL, append-only double entrée) + portefeuille + envoi
 * de cadeaux où le serveur fait autorité sur la valeur ; 8.x : Moments
 * persistés + messagerie privée temps réel (Web PubSub).
 */
@Module({
  controllers: [
    HealthController,
    CatalogController,
    RtcController,
    WalletController,
    GiftsController,
    MomentsController,
    ChatController,
    ChatEventsController,
    StatsController,
    IapController,
    RoomsController,
    GamesController,
    SafetyController,
    AgencyController,
    MediaController,
  ],
  providers: [
    LedgerService,
    MomentsService,
    ChatService,
    StatsService,
    IapService,
    RoomsService,
    AgencyService,
    MediaService,
    SafetyService,
    ModerationService,
    BearerGuard,
  ],
})
export class AppModule {}
