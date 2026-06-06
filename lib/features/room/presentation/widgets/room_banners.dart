import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Annonce épinglée 📌 au-dessus du chat (repliable d'un tap).
class AnnouncementBanner extends StatefulWidget {
  /// Crée la bannière pour [text].
  const AnnouncementBanner({required this.text, super.key});

  /// Texte de l'annonce.
  final String text;

  @override
  State<AnnouncementBanner> createState() => _AnnouncementBannerState();
}

class _AnnouncementBannerState extends State<AnnouncementBanner> {
  var _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.gold500.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.gold500.withValues(alpha: 0.4),
              width: 0.6,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📌', style: TextStyle(fontSize: 13)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  widget.text,
                  style: AppTypography.overline
                      .copyWith(color: AppColors.gold400),
                  maxLines: _expanded ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                _expanded ? Icons.expand_less : Icons.expand_more,
                size: 14,
                color: AppColors.gold400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastille « musique en cours » 🎵 (sous le header).
class NowPlayingChip extends StatelessWidget {
  /// Crée la pastille pour [track].
  const NowPlayingChip({required this.track, super.key});

  /// Piste en cours.
  final String track;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppGradients.vip,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.graphic_eq,
                  size: 12,
                  color: AppColors.textHigh,
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(begin: 0.8, end: 1.2, duration: 500.ms),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${l10n.nowPlaying} · $track',
                  style: AppTypography.overline
                      .copyWith(color: AppColors.textHigh),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sac de la chance flottant 🧧 — pulse pour appeler au tap.
class LuckyBagFloat extends StatelessWidget {
  /// Crée le sac flottant.
  const LuckyBagFloat({
    required this.remainingClaims,
    required this.onClaim,
    super.key,
  });

  /// Parts restantes.
  final int remainingClaims;

  /// Réclamer ma part.
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PositionedDirectional(
      end: AppSpacing.lg,
      bottom: 130,
      child: Tooltip(
        message: l10n.claimBag,
        child: InkWell(
          onTap: onClaim,
          customBorder: const CircleBorder(),
          child: Column(
            children: [
              const Text('🧧', style: TextStyle(fontSize: 40))
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 0.9, end: 1.15, duration: 600.ms)
                  .shake(hz: 2, duration: 600.ms),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.cpMagenta,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    '$remainingClaims',
                    style: AppTypography.overline
                        .copyWith(color: AppColors.textHigh),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
