import { Controller, Get } from '@nestjs/common';

/** Sonde de vie (App Service + supervision). */
@Controller('health')
export class HealthController {
  @Get()
  health(): { status: string; service: string; time: string } {
    return {
      status: 'ok',
      service: 'azurechat-api',
      time: new Date().toISOString(),
    };
  }
}
