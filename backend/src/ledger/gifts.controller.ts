import {
  Body,
  Controller,
  HttpException,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthedRequest, BearerGuard } from '../auth/bearer.guard';
import { gifts } from '../catalog/catalog.data';
import { RoomsService } from '../rooms/rooms.service';
import { LedgerService } from './ledger.service';

/** Part de la valeur d'un cadeau reversée à l'hôte (en diamants). */
const HOST_SHARE = 0.5;

/** Fenêtre de combo (docs/GIFTS_SYSTEM.md §5) : rafales < 8 s cumulent. */
const COMBO_WINDOW_MS = 8000;

/**
 * Compteurs de combo en mémoire — **cosmétique uniquement** (la valeur
 * est dans le ledger), donc la perte au redémarrage est sans enjeu.
 * Clé : envoyeur|cadeau|receveur|salon.
 */
const combos = new Map<string, { count: number; at: number }>();

/** Incrémente le combo de [qty] dans la fenêtre, sinon repart à [qty]. */
function bumpCombo(key: string, qty: number): number {
  const now = Date.now();
  const current = combos.get(key);
  const count =
    current && now - current.at <= COMBO_WINDOW_MS
      ? current.count + qty
      : qty;
  combos.set(key, { count, at: now });
  // Nettoyage paresseux : borne la mémoire sans timer dédié.
  if (combos.size > 5000) {
    for (const [k, v] of combos) {
      if (now - v.at > COMBO_WINDOW_MS) combos.delete(k);
    }
  }
  return count;
}

/**
 * Envoi de cadeau — **le serveur fait autorité sur la valeur**
 * (CLAUDE.md §8) : prix lu dans le catalogue serveur, débit conditionnel
 * du grand livre, crédit des diamants à l'hôte. Le client ne transmet
 * jamais un montant.
 */
@Controller('gifts')
export class GiftsController {
  constructor(
    private readonly ledger: LedgerService,
    private readonly rooms: RoomsService,
  ) {}

  @Post('send')
  @UseGuards(BearerGuard)
  async send(
    @Req() request: AuthedRequest,
    @Body()
    body: {
      toUserId?: string;
      giftId?: string;
      qty?: number;
      roomId?: string;
      /** Nom d'affichage de l'envoyeur — cosmétique uniquement. */
      fromName?: string;
    },
  ): Promise<{
    ok: boolean;
    coins: number;
    totalCost: number;
    /** Combo courant (×N) — pour l'affichage optimiste de l'envoyeur. */
    combo: number;
  }> {
    if (!this.ledger.configured) {
      throw new HttpException(
        'Grand livre non configuré (SQL_*).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    // L'expéditeur est TOUJOURS l'utilisateur du jeton (jamais le corps).
    const fromUserId = request.userId;
    const { toUserId, giftId } = body;
    const qty = Number(body.qty ?? 1);
    if (!toUserId || !giftId) {
      throw new HttpException(
        'toUserId et giftId requis.',
        HttpStatus.BAD_REQUEST,
      );
    }
    if (!Number.isInteger(qty) || qty <= 0 || qty > 999) {
      throw new HttpException('qty invalide.', HttpStatus.BAD_REQUEST);
    }
    const gift = gifts.find((g) => g.id === giftId);
    if (!gift) {
      throw new HttpException('Cadeau inconnu.', HttpStatus.NOT_FOUND);
    }

    const totalCost = gift.priceCoins * qty;
    const refId = `gift:${giftId}x${qty}:${body.roomId ?? '-'}`;

    // Débit conditionnel (SERIALIZABLE) : refuse si solde insuffisant.
    const ok = await this.ledger.debitIfSufficient(
      fromUserId,
      'coins',
      totalCost,
      'spend_gift',
      refId,
    );
    if (!ok) {
      throw new HttpException(
        'Solde insuffisant.',
        HttpStatus.PAYMENT_REQUIRED,
      );
    }
    // Double entrée : part de l'hôte créditée en diamants.
    const hostDiamonds = Math.floor(totalCost * HOST_SHARE);
    if (hostDiamonds > 0) {
      await this.ledger.credit(
        toUserId,
        'diamonds',
        hostDiamonds,
        'receive_gift',
        refId,
      );
    }
    // Combo (8.4b) : compteur serveur — la salle entière voit le même ×N.
    const comboCount = bumpCombo(
      `${fromUserId}|${giftId}|${toUserId}|${body.roomId ?? '-'}`,
      qty,
    );
    // Diffusion temps réel à la salle (docs/GIFTS_SYSTEM.md §4) —
    // APRÈS le débit : l'événement cosmétique ne précède jamais la
    // valeur. Fire-and-forget : un raté d'animation n'est pas une
    // erreur de paiement.
    if (body.roomId) {
      const fromName = String(body.fromName ?? '')
        .trim()
        .slice(0, 32);
      void this.rooms.publish(body.roomId, {
        type: 'gift',
        roomId: body.roomId,
        from: { id: fromUserId, name: fromName || fromUserId },
        toUserId,
        gift: {
          id: gift.id,
          name: gift.name,
          emoji: gift.emoji,
          priceCoins: gift.priceCoins,
          tier: gift.tier,
        },
        qty,
        comboCount,
        totalCoins: totalCost,
        at: new Date().toISOString(),
      });
    }
    return {
      ok: true,
      coins: await this.ledger.balance(fromUserId, 'coins'),
      totalCost,
      combo: comboCount,
    };
  }
}
