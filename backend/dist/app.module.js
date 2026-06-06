"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.AppModule = void 0;
const common_1 = require("@nestjs/common");
const bearer_guard_1 = require("./auth/bearer.guard");
const catalog_controller_1 = require("./catalog/catalog.controller");
const health_controller_1 = require("./health.controller");
const gifts_controller_1 = require("./ledger/gifts.controller");
const ledger_service_1 = require("./ledger/ledger.service");
const wallet_controller_1 = require("./ledger/wallet.controller");
const moments_controller_1 = require("./moments/moments.controller");
const moments_service_1 = require("./moments/moments.service");
const rtc_controller_1 = require("./rtc/rtc.controller");
/**
 * Module racine — 6.1 : santé, catalogues, jetons RTC ; 6.2 : grand livre
 * des coins (Azure SQL, append-only double entrée) + portefeuille + envoi
 * de cadeaux où le serveur fait autorité sur la valeur.
 */
let AppModule = class AppModule {
};
exports.AppModule = AppModule;
exports.AppModule = AppModule = __decorate([
    (0, common_1.Module)({
        controllers: [
            health_controller_1.HealthController,
            catalog_controller_1.CatalogController,
            rtc_controller_1.RtcController,
            wallet_controller_1.WalletController,
            gifts_controller_1.GiftsController,
            moments_controller_1.MomentsController,
        ],
        providers: [ledger_service_1.LedgerService, moments_service_1.MomentsService, bearer_guard_1.BearerGuard],
    })
], AppModule);
