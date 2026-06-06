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
exports.MomentsController = void 0;
const common_1 = require("@nestjs/common");
const bearer_guard_1 = require("../auth/bearer.guard");
const moments_service_1 = require("./moments.service");
/**
 * Fil Moments (D7 réel). Identité = jeton Bearer ; le pseudo affiché vient
 * du corps (provisoire — il viendra du profil serveur plus tard).
 */
let MomentsController = class MomentsController {
    moments;
    constructor(moments) {
        this.moments = moments;
    }
    ensureConfigured() {
        if (!this.moments.configured) {
            throw new common_1.HttpException('Moments non configurés (SQL_*).', common_1.HttpStatus.NOT_IMPLEMENTED);
        }
    }
    async feed(request) {
        this.ensureConfigured();
        return this.moments.feed(request.userId);
    }
    async publish(request, body) {
        this.ensureConfigured();
        const text = (body.text ?? '').trim();
        if (text.length === 0 || text.length > 1000) {
            throw new common_1.HttpException('text invalide.', common_1.HttpStatus.BAD_REQUEST);
        }
        return this.moments.publish(request.userId, (body.userName ?? 'أنا').slice(0, 64), text, body.withImage === true);
    }
    async like(request, id) {
        this.ensureConfigured();
        return this.moments.toggleLike(id, request.userId);
    }
    async comments(id) {
        this.ensureConfigured();
        return this.moments.comments(id);
    }
    async addComment(request, id, body) {
        this.ensureConfigured();
        const text = (body.text ?? '').trim();
        if (text.length === 0 || text.length > 500) {
            throw new common_1.HttpException('text invalide.', common_1.HttpStatus.BAD_REQUEST);
        }
        await this.moments.addComment(id, request.userId, (body.userName ?? 'أنا').slice(0, 64), text);
        return { ok: true };
    }
};
exports.MomentsController = MomentsController;
__decorate([
    (0, common_1.Get)(),
    __param(0, (0, common_1.Req)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object]),
    __metadata("design:returntype", Promise)
], MomentsController.prototype, "feed", null);
__decorate([
    (0, common_1.Post)(),
    __param(0, (0, common_1.Req)()),
    __param(1, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object, Object]),
    __metadata("design:returntype", Promise)
], MomentsController.prototype, "publish", null);
__decorate([
    (0, common_1.Post)(':id/like'),
    __param(0, (0, common_1.Req)()),
    __param(1, (0, common_1.Param)('id')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object, String]),
    __metadata("design:returntype", Promise)
], MomentsController.prototype, "like", null);
__decorate([
    (0, common_1.Get)(':id/comments'),
    __param(0, (0, common_1.Param)('id')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [String]),
    __metadata("design:returntype", Promise)
], MomentsController.prototype, "comments", null);
__decorate([
    (0, common_1.Post)(':id/comments'),
    __param(0, (0, common_1.Req)()),
    __param(1, (0, common_1.Param)('id')),
    __param(2, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [Object, String, Object]),
    __metadata("design:returntype", Promise)
], MomentsController.prototype, "addComment", null);
exports.MomentsController = MomentsController = __decorate([
    (0, common_1.Controller)('moments'),
    (0, common_1.UseGuards)(bearer_guard_1.BearerGuard),
    __metadata("design:paramtypes", [moments_service_1.MomentsService])
], MomentsController);
