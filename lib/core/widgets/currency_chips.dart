import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:flutter/material.dart';

/// Pilule de solde générique (or/diamant). Base interne des chips publics.
class _CurrencyPill extends StatelessWidget {
  const _CurrencyPill({
    required this.icon,
    required this.iconColor,
    required this.amount,
  });

  final IconData icon;
  final Color iconColor;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bg800,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: AppSpacing.xs),
            Text(
              formatCompact(amount),
              style:
                  AppTypography.bodyStrong.copyWith(color: AppColors.textHigh),
            ),
          ],
        ),
      ),
    );
  }
}

/// Solde de **Coins (ذهب)** — la monnaie que l'on dépense (recharge).
class CoinChip extends StatelessWidget {
  /// Crée un chip affichant [amount] coins.
  const CoinChip({required this.amount, super.key});

  /// Montant affiché (formaté en compact : 12.5K, 1.2M).
  final int amount;

  @override
  Widget build(BuildContext context) {
    return _CurrencyPill(
      icon: Icons.monetization_on,
      iconColor: AppColors.gold400,
      amount: amount,
    );
  }
}

/// Solde de **Diamants (ماس)** — la monnaie que l'on gagne (cadeaux reçus).
class DiamondChip extends StatelessWidget {
  /// Crée un chip affichant [amount] diamants.
  const DiamondChip({required this.amount, super.key});

  /// Montant affiché (formaté en compact : 12.5K, 1.2M).
  final int amount;

  @override
  Widget build(BuildContext context) {
    return _CurrencyPill(
      icon: Icons.diamond,
      iconColor: AppColors.wealthCyan,
      amount: amount,
    );
  }
}
