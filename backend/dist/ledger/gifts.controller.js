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
exports.GiftsController = void 0;
const common_1 = require("@nestjs/common");
const bearer_guard_1 = require("../auth/bearer.guard");
const catalog_data_1 = require("../catalog/catalog.data");
const ledger_service_1 = require("./ledger.service");
/** Part de la valeur d'un cadeau reversée à l'hôte (en diamants). */
const HOST_SHARE = 0.5;
/**
 * Envoi de cadeau — **le serveur fait autorité sur la valeur**
 * (CLAUDE.md §8) : prix lu dans le catalogue serveur, débit conditionnel
 * du grand livre, crédit des diamants à l'hôte. Le client ne transmet
 * jamais un montant.
 */
let GiftsController = class GiftsController {
    ledger;
    constructor(ledger) {
        this.ledger = ledger;
    }
    async send(request, body) {
        if (!this.ledger.configured) {
            throw new common_1.HttpException('Grand livre non configuré (SQL_*).', common_1.HttpStatus.NOT_IMPLEMENTED);
        }
        // L'expéditeur est TOUJOURS l'utilisateur du jeton (jamais le corps).
        const fromUserId = request.userId;
        const { toUserId, giftId } = body;
        const qty = Number(body.qty ?? 1);
        if (!toUserId || !giftId) {
            throw new common_1.HttpException('toUserId et giftId requis.', common_1.HttpStatus.BAD_REQUEST);
        }
        if (!Number.isInteger(qty) || qty <= 0 || qty > 999) {
            throw new common_1.HttpException('qty invalide.', common_1.HttpStatus.BAD_REQUEST);
        }
        const gift = catalog_data_1.gifts.find((g) => g.id === giftId);
        if (!gift) {
            throw new common_1.HttpException('Cadeau inconnu.', common_1.HttpStatus.NOT_FOUND);
        }
        const totalCost = gift.priceCoins * qty;
        const refId = `gift:${giftId}x${qty}:${body.roomId ?? '-'}`;
        // Débit conditionnel (SERIALIZABLE) : refuse si solde insuffisant.
        const ok = await this.ledger.debitIfSufficient(fromUserId, 'coins', totalCost, 'spend_gift', refId);
        if (!ok) {
            throw new common_1.HttpException('Solde insuffisant.', common_1.HttpStatus.PAYMENT_REQUIRED);
        }
        // Double entrée : part de l'hôte créditée en diamants.
        const hostDiamonds = Math.floor(totalCost * HOST_SHARE);
        if (hostDiamonds > 0) {
            await this.ledger.credit(toUserId, 'diamonds', hostDiamonds, 'receive_gift', refId);
        }
        return {
            ok: true,
            coins: await this.ledger.balance(fromUserId, 'coins'),
            totalCost,
        };
    }
};
exports.GiftsController = GiftsController;
__decorate([
    (0, common_1.Post)('send'),
    (0, common_1.UseGuards)(bearer_guard_1.BearerGuard),
    __param(0, (0, common_1.Req)()),
    __param(1, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object, Object]),
    __metadata("design:returntype", Promise)
], GiftsController.prototype, "send", null);
exports.GiftsController = GiftsController = __decorate([
    (0, common_1.Controller)('gifts'),
    __metadata("design:paramtypes", [ledger_service_1.LedgerService])
], GiftsController);
