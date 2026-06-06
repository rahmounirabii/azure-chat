import { Controller, Get } from '@nestjs/common';
import { coinPacks, gifts, shopItems } from './catalog.data';

/**
 * Catalogues consommés par l'app (RemoteGiftRepository /
 * RemoteShopRepository). Source de vérité côté serveur : les prix seront
 * édités par le panneau admin (Phase 10).
 */
@Controller('catalog')
export class CatalogController {
  @Get('gifts')
  gifts(): object[] {
    return gifts;
  }

  @Get('shop')
  shop(): object[] {
    return shopItems;
  }

  @Get('packs')
  packs(): object[] {
    return coinPacks;
  }
}
