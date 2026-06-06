"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var BearerGuard_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.BearerGuard = void 0;
const common_1 = require("@nestjs/common");
const jose_1 = require("jose");
/**
 * Garde Bearer **Entra External ID** : valide signature (JWKS du tenant),
 * émetteur et audience (client ID), puis injecte `req.userId = sub`.
 *
 * Le `userId` ne vient **jamais** du corps de la requête (CLAUDE.md §8).
 *
 * Configuration (appsettings) : `ENTRA_TENANT_ID`, `ENTRA_CLIENT_ID`.
 * `DEV_ALLOW_ANON=true` : bascule **développement** — les requêtes sans
 * jeton passent avec `userId='me'` (OFF en production).
 */
let BearerGuard = BearerGuard_1 = class BearerGuard {
    logger = new common_1.Logger(BearerGuard_1.name);
    jwks = null;
    get tenantId() {
        return process.env.ENTRA_TENANT_ID ?? '';
    }
    get issuer() {
        return `https://${this.tenantId}.ciamlogin.com/${this.tenantId}/v2.0`;
    }
    jwksSet() {
        this.jwks ??= (0, jose_1.createRemoteJWKSet)(new URL(`https://${this.tenantId}.ciamlogin.com/${this.tenantId}` +
            `/discovery/v2.0/keys`));
        return this.jwks;
    }
    async canActivate(context) {
        const request = context.switchToHttp().getRequest();
        const header = request.headers.authorization ?? '';
        if (!header.startsWith('Bearer ')) {
            if (process.env.DEV_ALLOW_ANON === 'true') {
                request.userId = 'me'; // bascule dev explicite.
                return true;
            }
            throw new common_1.HttpException('Jeton Bearer requis.', common_1.HttpStatus.UNAUTHORIZED);
        }
        if (!this.tenantId) {
            throw new common_1.HttpException('ENTRA_TENANT_ID non configuré.', common_1.HttpStatus.NOT_IMPLEMENTED);
        }
        try {
            const { payload } = await (0, jose_1.jwtVerify)(header.slice('Bearer '.length), this.jwksSet(), {
                issuer: this.issuer,
                audience: process.env.ENTRA_CLIENT_ID,
            });
            if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
                throw new Error('claim sub absent');
            }
            request.userId = payload.sub;
            return true;
        }
        catch (error) {
            this.logger.warn(`Jeton refusé : ${error.message}`);
            throw new common_1.HttpException('Jeton invalide.', common_1.HttpStatus.UNAUTHORIZED);
        }
    }
};
exports.BearerGuard = BearerGuard;
exports.BearerGuard = BearerGuard = BearerGuard_1 = __decorate([
    (0, common_1.Injectable)()
], BearerGuard);
