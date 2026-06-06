import {
  Body,
  Controller,
  HttpException,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import {
  IapResultDto,
  IapService,
  Platform,
  PLATFORMS,
} from './iap.service';

/** Erreurs métier → statut HTTP parlant. */
const ERROR_STATUS: Record<string, HttpStatus> = {
  PACK_INCONNU: HttpStatus.NOT_FOUND,
  RECU_INVALIDE: HttpStatus.BAD_REQUEST,
  RECU_REFUSE_PAR_GOOGLE: HttpStatus.PAYMENT_REQUIRED,
  RECU_NON_ACHETE: HttpStatus.PAYMENT_REQUIRED,
  GOOGLE_OAUTH_REFUSE: HttpStatus.BAD_GATEWAY,
  GOOGLE_NON_CONFIGURE: HttpStatus.NOT_IMPLEMENTED,
  APPLE_NON_CONFIGURE: HttpStatus.NOT_IMPLEMENTED,
  DEV_IAP_DESACTIVE: HttpStatus.FORBIDDEN,
};

/**
 * Validation des reçus d'achat (6.3). L'utilisateur crédité est TOUJOURS
 * celui du jeton Bearer ; le montant vient TOUJOURS du catalogue serveur.
 */
@Controller('iap')
@UseGuards(BearerGuard)
export class IapController {
  constructor(private readonly iap: IapService) {}

  @Post('validate')
  async validate(
    @Req() request: AuthedRequest,
    @Body()
    body: { platform?: string; productId?: string; token?: string },
  ): Promise<IapResultDto> {
    if (!this.iap.configured) {
      throw new HttpException(
        'IAP non configurés (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    const { platform, productId, token } = body;
    if (!PLATFORMS.includes(platform as Platform)) {
      throw new HttpException(
        `platform requise (${PLATFORMS.join('|')}).`,
        HttpStatus.BAD_REQUEST,
      );
    }
    if (!productId || !token || token.length > 4000) {
      throw new HttpException(
        'productId et token requis.',
        HttpStatus.BAD_REQUEST,
      );
    }
    try {
      return await this.iap.validate(
        request.userId,
        platform as Platform,
        productId,
        token,
      );
    } catch (error) {
      const code = error instanceof Error ? error.message : '';
      const status = ERROR_STATUS[code];
      if (status) throw new HttpException(code, status);
      throw error;
    }
  }
}
