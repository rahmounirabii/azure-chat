import { Module } from '@nestjs/common';
import { CatalogController } from './catalog/catalog.controller';
import { HealthController } from './health.controller';
import { RtcController } from './rtc/rtc.controller';

/**
 * Module racine — Phase 6.1 : santé, catalogues (cadeaux/boutique/packs),
 * jetons RTC (squelette). Le grand livre des coins (Azure SQL) arrive en
 * 6.2 (voir docs/ARCHITECTURE.md).
 */
@Module({
  controllers: [HealthController, CatalogController, RtcController],
})
export class AppModule {}
