import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Célébration d'achat/recharge réussie 🎞️ : médaillon qui pope + shimmer.
///
/// Consigne UX (client, 06/06/2026) : message **important** → l'utilisateur
/// doit **cliquer pour fermer** (bouton « تم ») — jamais d'auto-fermeture,
/// pour garantir que la confirmation est bien lue.
Future<void> showPurchaseCelebration(
  BuildContext context, {
  required String emoji,
  required String title,
  String? subtitle,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x99000000),
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                gradient: AppGradients.gold,
                shape: BoxShape.circle,
                boxShadow: AppShadows.goldGlow,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 52)),
              ),
            )
                .animate()
                .scale(
                  begin: const Offset(0.3, 0.3),
                  duration: 450.ms,
                  curve: Curves.elasticOut,
                )
                .shimmer(delay: 350.ms, duration: 700.ms),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypography.h2)
                .animate()
                .fadeIn(delay: 200.ms)
                .slideY(begin: 0.4, curve: Curves.easeOutCubic),
            if (subtitle != null)
              Text(
                subtitle,
                style: AppTypography.title
                    .copyWith(color: AppColors.gold400),
              ).animate().fadeIn(delay: 350.ms),
            const SizedBox(height: AppSpacing.lg),
            // Fermeture explicite uniquement (lecture garantie).
            AzButton(
              label: l10n.doneLabel,
              onPressed: () {
                Feel.tap();
                Navigator.of(context).pop();
              },
            ).animate().fadeIn(delay: 500.ms),
          ],
        ),
      );
    },
  );
}
