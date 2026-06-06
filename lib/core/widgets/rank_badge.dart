import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Badge de rang 👑 1/2/3 (cartes de salon, podiums de classement).
///
/// Or pour le rang 1 (avec lueur), argent pour le 2, bronze pour le 3 —
/// fidèle aux captures de référence.
class RankBadge extends StatelessWidget {
  /// Crée un badge pour [rank] ∈ {1, 2, 3}.
  const RankBadge({required this.rank, super.key})
      : assert(rank >= 1 && rank <= 3, 'rank doit être 1, 2 ou 3');

  /// Rang affiché (1, 2 ou 3).
  final int rank;

  Gradient get _gradient => switch (rank) {
        1 => AppGradients.gold,
        2 => AppGradients.silver,
        _ => AppGradients.bronze,
      };

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: _gradient,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        // Seul le n°1 rayonne : la hiérarchie doit rester lisible.
        boxShadow: rank == 1 ? AppShadows.goldGlow : null,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events,
              size: 13,
              color: Color(0xCC231A05),
            ),
            const SizedBox(width: 2),
            Text(
              '$rank',
              style: AppTypography.overline.copyWith(
                color: const Color(0xFF231A05),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
