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
exports.WalletController = void 0;
const common_1 = require("@nestjs/common");
const bearer_guard_1 = require("../auth/bearer.guard");
const ledger_service_1 = require("./ledger.service");
/**
 * Portefeuille adossé au grand livre. **L'identité vient du jeton Bearer**
 * (garde Entra) — jamais d'un paramètre client.
 *
 * `POST /wallet/admin/:userId/grant` reste une opération d'administration
 * (en-tête `x-admin-key`) qui simule une recharge validée tant que l'IAP
 * réel (6.3) n'est pas branché.
 */
let WalletController = class WalletController {
    ledger;
    constructor(ledger) {
        this.ledger = ledger;
    }
    ensureConfigured() {
        if (!this.ledger.configured) {
            throw new common_1.HttpException('Grand livre non configuré (SQL_*).', common_1.HttpStatus.NOT_IMPLEMENTED);
        }
    }
    async balance(request) {
        this.ensureConfigured();
        return {
            coins: await this.ledger.balance(request.userId, 'coins'),
            diamonds: await this.ledger.balance(request.userId, 'diamonds'),
        };
    }
    async entries(request, limit) {
        this.ensureConfigured();
        return this.ledger.entries(request.userId, Math.min(Number(limit ?? 20), 100));
    }
    async grant(userId, body, adminKey) {
        this.ensureConfigured();
        const expected = process.env.ADMIN_KEY ?? '';
        if (!expected || adminKey !== expected) {
            throw new common_1.HttpException('x-admin-key invalide.', common_1.HttpStatus.FORBIDDEN);
        }
        const amount = Number(body.amount ?? 0);
        if (!Number.isInteger(amount) || amount <= 0 || amount > 1000000) {
            throw new common_1.HttpException('amount invalide.', common_1.HttpStatus.BAD_REQUEST);
        }
        await this.ledger.credit(userId, 'coins', amount, 'grant_dev', body.refId);
        return { coins: await this.ledger.balance(userId, 'coins') };
    }
};
exports.WalletController = WalletController;
__decorate([
    (0, common_1.Get)('balance'),
    (0, common_1.UseGuards)(bearer_guard_1.BearerGuard),
    __param(0, (0, common_1.Req)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", Promise)
], WalletController.prototype, "balance", null);
__decorate([
    (0, common_1.Get)('entries'),
    (0, common_1.UseGuards)(bearer_guard_1.BearerGuard),
    __param(0, (0, common_1.Req)()),
    __param(1, (0, common_1.Query)('limit')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object, String]),
    __metadata("design:returntype", Promise)
], WalletController.prototype, "entries", null);
__decorate([
    (0, common_1.Post)('admin/:userId/grant'),
    __param(0, (0, common_1.Param)('userId')),
    __param(1, (0, common_1.Body)()),
    __param(2, (0, common_1.Headers)('x-admin-key')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [String, Object, String]),
    __metadata("design:returntype", Promise)
], WalletController.prototype, "grant", null);
exports.WalletController = WalletController = __decorate([
    (0, common_1.Controller)('wallet'),
    __metadata("design:paramtypes", [ledger_service_1.LedgerService])
], WalletController);
