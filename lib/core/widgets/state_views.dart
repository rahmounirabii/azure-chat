import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// État vide soigné (« aucun salon », « aucun message »…).
///
/// Règle transverse : **aucun écran nu** — toujours un état vide dessiné.
class EmptyStateView extends StatelessWidget {
  /// Crée un état vide.
  const EmptyStateView({
    required this.icon,
    required this.title,
    this.subtitle,
    super.key,
  });

  /// Icône illustrative.
  final IconData icon;

  /// Titre court.
  final String title;

  /// Précision optionnelle.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.bg800,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Icon(icon, size: 40, color: AppColors.textDisabled),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.title),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppTypography.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// État d'erreur avec bouton « réessayer ».
class ErrorStateView extends StatelessWidget {
  /// Crée un état d'erreur.
  const ErrorStateView({
    required this.title,
    required this.retryLabel,
    required this.onRetry,
    this.subtitle,
    super.key,
  });

  /// Titre court (« حدث خطأ ما »).
  final String title;

  /// Libellé du bouton de relance.
  final String retryLabel;

  /// Action de relance.
  final VoidCallback onRetry;

  /// Précision optionnelle.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 48,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.title),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppTypography.caption,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AzButton(
              label: retryLabel,
              variant: AzButtonVariant.secondary,
              icon: Icons.refresh,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Boîte « squelette » à utiliser dans les écrans de chargement, animée par
/// un shimmer discret accordé au Dark Mode.
class SkeletonBox extends StatelessWidget {
  /// Crée une boîte squelette de [width] × [height].
  const SkeletonBox({
    required this.width,
    required this.height,
    this.radius = 8,
    this.isCircle = false,
    super.key,
  });

  /// Largeur (utiliser `double.infinity` pour remplir).
  final double width;

  /// Hauteur.
  final double height;

  /// Rayon des coins.
  final double radius;

  /// Vrai pour un squelette circulaire (avatar).
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceElevated,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
