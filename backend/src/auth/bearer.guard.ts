import {
  CanActivate,
  ExecutionContext,
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
} from '@nestjs/common';
import type { Request } from 'express';
import { SafetyService } from '../safety/safety.service';
import { createRemoteJWKSet, jwtVerify } from 'jose';

/** Requête enrichie par la garde. */
export interface AuthedRequest extends Request {
  /** Identifiant utilisateur extrait du jeton (claim `sub`). */
  userId: string;
}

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
@Injectable()
export class BearerGuard implements CanActivate {
  constructor(private readonly safety: SafetyService) {}

  private readonly logger = new Logger(BearerGuard.name);
  private jwks: ReturnType<typeof createRemoteJWKSet> | null = null;

  private get tenantId(): string {
    return process.env.ENTRA_TENANT_ID ?? '';
  }

  private get issuer(): string {
    return `https://${this.tenantId}.ciamlogin.com/${this.tenantId}/v2.0`;
  }

  private jwksSet(): ReturnType<typeof createRemoteJWKSet> {
    this.jwks ??= createRemoteJWKSet(
      new URL(
        `https://${this.tenantId}.ciamlogin.com/${this.tenantId}` +
          `/discovery/v2.0/keys`,
      ),
    );
    return this.jwks;
  }

  /** Ban global (9.3) : un banni n'accède à RIEN (cache 30 s). */
  private async ensureNotBanned(userId: string): Promise<void> {
    if (await this.safety.hasActiveSanction(userId, 'ban')) {
      throw new HttpException(
        'هذا الحساب محظور.',
        HttpStatus.FORBIDDEN,
      );
    }
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthedRequest>();
    const header = request.headers.authorization ?? '';

    if (!header.startsWith('Bearer ')) {
      if (process.env.DEV_ALLOW_ANON === 'true') {
        // Bascule dev explicite (OFF en production). `x-dev-user` permet
        // de simuler un second utilisateur (test duplex/présence sur un
        // seul device) — ignoré dès que DEV_ALLOW_ANON est désactivé.
        const devUser = String(request.headers['x-dev-user'] ?? '');
        request.userId = /^[\w-]{1,64}$/.test(devUser) ? devUser : 'me';
        await this.ensureNotBanned(request.userId);
        return true;
      }
      throw new HttpException(
        'Jeton Bearer requis.',
        HttpStatus.UNAUTHORIZED,
      );
    }
    if (!this.tenantId) {
      throw new HttpException(
        'ENTRA_TENANT_ID non configuré.',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    try {
      const { payload } = await jwtVerify(
        header.slice('Bearer '.length),
        this.jwksSet(),
        {
          issuer: this.issuer,
          audience: process.env.ENTRA_CLIENT_ID,
        },
      );
      if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
        throw new Error('claim sub absent');
      }
      request.userId = payload.sub;
      await this.ensureNotBanned(request.userId);
      return true;
    } catch (error) {
      // Le 403 du ban doit ressortir tel quel (pas un faux 401).
      if (error instanceof HttpException) throw error;
      this.logger.warn(`Jeton refusé : ${(error as Error).message}`);
      throw new HttpException(
        'Jeton invalide.',
        HttpStatus.UNAUTHORIZED,
      );
    }
  }
}
