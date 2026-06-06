"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __param = (this && this.__param) || function (paramIndex, decorator) {
    return function (target, key) { decorator(target, key, paramIndex); }
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.RtcController = void 0;
const common_1 = require("@nestjs/common");
const zego_token_1 = require("./zego_token");
/**
 * Jetons RTC ZEGOCLOUD générés **côté serveur** (principe : l'AppSign ne
 * doit jamais être distribué en production — docs/ARCHITECTURE.md).
 *
 * Activation : variables d'app `ZEGO_APP_ID` + `ZEGO_SERVER_SECRET`
 * (console.zegocloud.com) sur l'App Service :
 * `az webapp config appsettings set … ZEGO_SERVER_SECRET=…`
 */
let RtcController = class RtcController {
    token(body) {
        const appId = Number(process.env.ZEGO_APP_ID ?? 0);
        const secret = process.env.ZEGO_SERVER_SECRET ?? '';
        if (!appId || secret.length !== 32) {
            throw new common_1.HttpException('RTC non configuré : définir ZEGO_APP_ID et ZEGO_SERVER_SECRET ' +
                '(32 caractères) sur l’App Service.', common_1.HttpStatus.NOT_IMPLEMENTED);
        }
        const userId = body.userId ?? 'anonymous';
        const effectiveSeconds = 3600; // jetons courts, renouvelés par l'app.
        return {
            token: (0, zego_token_1.generateToken04)(appId, userId, secret, effectiveSeconds, ''),
            appId,
            expiresInSeconds: effectiveSeconds,
        };
    }
};
exports.RtcController = RtcController;
__decorate([
    (0, common_1.Post)('token'),
    __param(0, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", Object)
], RtcController.prototype, "token", null);
exports.RtcController = RtcController = __decorate([
    (0, common_1.Controller)('rtc')
], RtcController);
