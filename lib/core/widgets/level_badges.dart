import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Pilule générique de niveau (richesse, charme…) : icône + numéro sur
/// gradient. Base interne des badges publics ci-dessous.
class _LevelPill extends StatelessWidget {
  const _LevelPill({
    required this.icon,
    required this.level,
    required this.gradient,
  });

  final IconData icon;
  final int level;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.textHigh),
            const SizedBox(width: 2),
            Text(
              '$level',
              style: AppTypography.overline.copyWith(
                color: AppColors.textHigh,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge de **niveau de richesse** (Wealth) — cyan joaillerie.
class WealthLevelBadge extends StatelessWidget {
  /// Crée un badge pour le niveau de richesse [level].
  const WealthLevelBadge({required this.level, super.key});

  /// Niveau affiché.
  final int level;

  @override
  Widget build(BuildContext context) {
    return _LevelPill(
      icon: Icons.workspace_premium,
      level: level,
      gradient: AppGradients.wealth,
    );
  }
}

/// Badge de **niveau de charme** (cadeaux reçus) — rose doré.
class CharmLevelBadge extends StatelessWidget {
  /// Crée un badge pour le niveau de charme [level].
  const CharmLevelBadge({required this.level, super.key});

  /// Niveau affiché.
  final int level;

  @override
  Widget build(BuildContext context) {
    return _LevelPill(
      icon: Icons.favorite,
      level: level,
      gradient: AppGradients.cp,
    );
  }
}
