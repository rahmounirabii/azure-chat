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
Object.defineProperty(exports, "__esModule", { value: true });
exports.CatalogController = void 0;
const common_1 = require("@nestjs/common");
const catalog_data_1 = require("./catalog.data");
/**
 * Catalogues consommés par l'app (RemoteGiftRepository /
 * RemoteShopRepository). Source de vérité côté serveur : les prix seront
 * édités par le panneau admin (Phase 10).
 */
let CatalogController = class CatalogController {
    gifts() {
        return catalog_data_1.gifts;
    }
    shop() {
        return catalog_data_1.shopItems;
    }
    packs() {
        return catalog_data_1.coinPacks;
    }
};
exports.CatalogController = CatalogController;
__decorate([
    (0, common_1.Get)('gifts'),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Array)
], CatalogController.prototype, "gifts", null);
__decorate([
    (0, common_1.Get)('shop'),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Array)
], CatalogController.prototype, "shop", null);
__decorate([
    (0, common_1.Get)('packs'),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Array)
], CatalogController.prototype, "packs", null);
exports.CatalogController = CatalogController = __decorate([
    (0, common_1.Controller)('catalog')
], CatalogController);
