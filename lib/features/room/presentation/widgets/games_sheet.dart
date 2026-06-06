import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';

/// Ouvre le sélecteur de mini-jeux (D4-16).
///
/// Maquette d'**intégration SDK** : les jeux (Ludo, Uno) viendront du SDK
/// (ZEGOCLOUD mini-games) — jamais développés sur mesure (décision du
/// cahier des charges). Ici : sélection + aperçu de l'emplacement du jeu.
Future<void> showGamesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _GamesSheet(),
  );
}

class _GamesSheet extends StatelessWidget {
  const _GamesSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final games = <(String, String, String, Gradient)>[
      (l10n.gameLudo, '🎲', 'g-ludo', AppGradients.wealth),
      (l10n.gameUno, '🃏', 'g-uno', AppGradients.cp),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.gamesTitle, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.gameSdkNote, style: AppTypography.overline),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (final (name, emoji, _, gradient) in games) ...[
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        _openGameOverlay(context, name, emoji);
                      },
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Container(
                        height: 110,
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              emoji,
                              style: const TextStyle(fontSize: 40),
                            ),
                            Text(name, style: AppTypography.title),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if ((name, emoji) != (games.last.$1, games.last.$2))
                    const SizedBox(width: AppSpacing.md),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openGameOverlay(BuildContext context, String name, String emoji) {
    unawaited(_showGameDialog(context, name, emoji));
  }

  Future<void> _showGameDialog(
    BuildContext context,
    String name,
    String emoji,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return Dialog(
          backgroundColor: AppColors.surfaceElevated,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$emoji $name', style: AppTypography.h2),
                const SizedBox(height: AppSpacing.md),
                // Emplacement de la web-view / surface du SDK.
                Container(
                  height: 260,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.bg900,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 64)),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.gameSdkNote,
                        style: AppTypography.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AzButton(
                  label: l10n.gameLaunch,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
