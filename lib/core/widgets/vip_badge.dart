import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Badge VIP à paliers (VIP1…N) — cf. « VIP8 » sur les captures.
///
/// La décoration s'enrichit avec le palier (décoration hiérarchique,
/// principe §A de la spec) :
/// - 1-3 : pilule violette simple ;
/// - 4-7 : + liseré doré ;
/// - 8+  : + lueur dorée.
class VipBadge extends StatelessWidget {
  /// Crée un badge pour le palier [level] (≥ 1).
  const VipBadge({required this.level, super.key})
      : assert(level >= 1, 'level doit être ≥ 1');

  /// Palier VIP affiché.
  final int level;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.vip,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: level >= 4
            ? Border.all(color: AppColors.gold400, width: 1.2)
            : null,
        boxShadow: level >= 8 ? AppShadows.vipGlow : null,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.diamond, size: 12, color: AppColors.gold400),
            const SizedBox(width: 2),
            Text(
              'VIP$level',
              style: AppTypography.overline.copyWith(
                color: AppColors.textHigh,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
