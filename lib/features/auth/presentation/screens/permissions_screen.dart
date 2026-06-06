import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Priming des permissions (D1-8) : on **explique** micro et notifications
/// AVANT la demande système (meilleur taux d'acceptation, exigence stores).
///
/// Maquette : « السماح والمتابعة » mène à l'accueil ; la vraie demande
/// système se branchera ici (permission_handler) au câblage.
class PermissionsScreen extends StatelessWidget {
  /// Crée l'écran de priming.
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Text(
                  l10n.permissionsTitle,
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.permissionsSubtitle,
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                _PermissionCard(
                  icon: Icons.mic,
                  gradient: AppGradients.gold,
                  title: l10n.permissionMicTitle,
                  subtitle: l10n.permissionMicSubtitle,
                ),
                const SizedBox(height: AppSpacing.md),
                _PermissionCard(
                  icon: Icons.notifications,
                  gradient: AppGradients.vip,
                  title: l10n.permissionNotifTitle,
                  subtitle: l10n.permissionNotifSubtitle,
                ),
                const Spacer(),
                AzButton(
                  label: l10n.allowAndContinue,
                  expand: true,
                  onPressed: () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: AppSpacing.sm),
                AzButton(
                  label: l10n.later,
                  variant: AzButtonVariant.ghost,
                  expand: true,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte explicative d'une permission.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Gradient gradient;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: const Color(0xFF231A05)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.title),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
