import { Injectable, Logger } from '@nestjs/common';

/** Verdict de modération d'un texte. */
export interface ModerationVerdict {
  /** Vrai si le texte peut être publié. */
  allowed: boolean;
  /** Catégorie la plus grave (Hate/SelfHarm/Sexual/Violence). */
  category?: string;
  /** Sévérité 0-7 (Azure AI Content Safety). */
  severity?: number;
}

/**
 * Modération de texte temps réel (Phase 9.2) — **Azure AI Content
 * Safety** (multilingue, arabe inclus — vérifié). Analyse Hate /
 * SelfHarm / Sexual / Violence, sévérité 0-7.
 *
 * - **Seuil de blocage : sévérité ≥ 4** (médium-haut) — en dessous, on
 *   laisse passer (le signalement utilisateur + la revue humaine
 *   couvrent la zone grise).
 * - **Fail-open** : si le service est indisponible (timeout 2,5 s,
 *   quota F0), le message passe et l'incident est journalisé — la
 *   messagerie ne doit jamais tomber à cause de la modération.
 */
@Injectable()
export class ModerationService {
  private readonly logger = new Logger(ModerationService.name);

  /** Sévérité (0-7) à partir de laquelle un texte est refusé. */
  static readonly BLOCK_SEVERITY = 4;

  /** Vrai si Content Safety est configuré. */
  get configured(): boolean {
    return Boolean(
      process.env.CONTENT_SAFETY_ENDPOINT && process.env.CONTENT_SAFETY_KEY,
    );
  }

  /** Analyse [text] ; toujours `allowed: true` si non configuré. */
  async checkText(text: string): Promise<ModerationVerdict> {
    if (!this.configured || !text.trim()) return { allowed: true };
    try {
      const endpoint = process.env.CONTENT_SAFETY_ENDPOINT!.replace(
        /\/$/,
        '',
      );
      const response = await fetch(
        `${endpoint}/contentsafety/text:analyze?api-version=2024-09-01`,
        {
          method: 'POST',
          headers: {
            'Ocp-Apim-Subscription-Key': process.env.CONTENT_SAFETY_KEY!,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({ text: text.slice(0, 1000) }),
          signal: AbortSignal.timeout(2500),
        },
      );
      if (!response.ok) {
        this.logger.warn(`Content Safety HTTP ${response.status}`);
        return { allowed: true }; // fail-open.
      }
      const json = (await response.json()) as {
        categoriesAnalysis?: { category: string; severity: number }[];
      };
      const worst = (json.categoriesAnalysis ?? []).reduce(
        (max, c) => (c.severity > max.severity ? c : max),
        { category: '', severity: 0 },
      );
      if (worst.severity >= ModerationService.BLOCK_SEVERITY) {
        this.logger.log(
          `Texte refusé : ${worst.category} sévérité ${worst.severity}`,
        );
        return {
          allowed: false,
          category: worst.category,
          severity: worst.severity,
        };
      }
      return { allowed: true, ...worst };
    } catch (error) {
      this.logger.warn(`Content Safety indisponible : ${String(error)}`);
      return { allowed: true }; // fail-open.
    }
  }
}
