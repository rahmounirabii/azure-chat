import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/features/games/presentation/widgets/game_stage_sheet.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ouvre le sélecteur de mini-jeux (D4-16, Phase 7).
///
/// Les jeux viennent du **catalogue du SDK** via [miniGameServiceProvider]
/// (jamais développés sur mesure — cahier des charges) ; le lancement
/// démarre une session et ouvre la **scène de jeu** où le canvas SDK
/// prendra place.
Future<void> showGamesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.78,
    ),
    builder: (context) => const _GamesSheet(),
  );
}

class _GamesSheet extends ConsumerWidget {
  const _GamesSheet();

  static const _gradients = <Gradient>[
    AppGradients.wealth,
    AppGradients.cp,
    AppGradients.gold,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final games = ref.watch(_gamesProvider);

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
            games.when(
              loading: () => const Padding(
                padding: EdgeInsetsDirectional.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (list) => Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.6,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) => InkWell(
                    onTap: () => unawaited(_launch(context, ref, i)),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _gradients[i % _gradients.length],
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            list[i].emoji,
                            style: const TextStyle(fontSize: 40),
                          ),
                          Text(list[i].name, style: AppTypography.title),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Démarre la session avec les occupants des sièges comme joueurs,
  /// annonce la partie dans le chat du salon, et ouvre la scène.
  Future<void> _launch(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    Feel.success();
    final games = ref.read(_gamesProvider).value;
    final session = ref.read(roomSessionProvider);
    if (games == null || session == null) return;
    final game = games[index];
    final candidates = [
      for (final seat in session.seats)
        if (seat.user != null) seat.user!,
    ];
    final gameSession = await ref.read(miniGameServiceProvider).start(
          roomId: session.room.id,
          gameId: game.id,
          candidates: candidates,
        );
    ref
        .read(roomSessionProvider.notifier)
        .announce('بدأت لعبة ${game.name} ${game.emoji} — انضموا!');
    if (!context.mounted) return;
    Navigator.of(context).pop();
    await showGameStage(context, session: gameSession);
  }
}

/// Catalogue des jeux du SDK.
// ignore: specify_nonobvious_property_types — type interne de Riverpod.
final _gamesProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(miniGameServiceProvider).listGames(),
);
