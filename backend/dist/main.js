"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const core_1 = require("@nestjs/core");
const app_module_1 = require("./app.module");
/**
 * Point d'entrée de l'API Azure Chat (App Service fournit PORT).
 */
async function bootstrap() {
    const app = await core_1.NestFactory.create(app_module_1.AppModule);
    const port = process.env.PORT ?? 3000;
    await app.listen(port);
    // eslint-disable-next-line no-console
    console.log(`azurechat-api à l'écoute sur :${port}`);
}
void bootstrap();
