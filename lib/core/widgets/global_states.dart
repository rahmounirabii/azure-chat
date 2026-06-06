import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Bannière « hors-ligne » (D12-52) — à poser en haut d'un écran quand la
/// connectivité tombe (branchement réel au câblage).
class OfflineBanner extends StatelessWidget {
  /// Crée la bannière.
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      color: AppColors.warning,
      child: Text(
        l10n.offlineBanner,
        style: AppTypography.caption.copyWith(
          color: const Color(0xFF231A05),
          fontWeight: FontWeight.w700,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Vue « maintenance / mise à jour requise » (D12-52) plein écran.
class MaintenanceView extends StatelessWidget {
  /// Crée la vue maintenance.
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🛠️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.maintenanceTitle, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.maintenanceBody,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
