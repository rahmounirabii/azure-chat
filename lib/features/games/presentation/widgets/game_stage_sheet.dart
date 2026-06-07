import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/games/data/sud_mini_game_service.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/games/presentation/widgets/sud_game_canvas.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Ouvre la **scène de jeu** du salon 🎮 (D4-16, Phase 7).
///
/// La grande zone sombre est l'**emplacement exact du canvas SDK**
/// (SUD MGP / ZEGO MiniGame — jamais de moteur maison) : en démo, elle
/// est animée par la session simulée ; au câblage, la surface du SDK la
/// remplacera sans toucher au reste de la scène. Adaptatif : plein écran
/// mobile, 560 dp centré sur tablette.
Future<void> showGameStage(
  BuildContext context, {
  required MiniGameSession session,
}) {
  final isTablet = MediaQuery.sizeOf(context).width >= 600;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceElevated,
    constraints: isTablet ? const BoxConstraints(maxWidth: 560) : null,
    builder: (context) => _GameStage(session: session),
  );
}

class _GameStage extends StatefulWidget {
  const _GameStage({required this.session});

  final MiniGameSession session;

  @override
  State<_GameStage> createState() => _GameStageState();
}

class _GameStageState extends State<_GameStage> {
  StreamSubscription<GameSessionEvent>? _sub;
  final _feed = <String>[];
  MiniUser? _currentTurn;
  MiniUser? _winner;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.session.events.listen((event) {
      if (!mounted) return;
      setState(() {
        switch (event.type) {
          case GameEventType.playerJoined:
            Feel.select();
            _feed.add(event.text);
          case GameEventType.started:
            Feel.success();
            _started = true;
          case GameEventType.turn:
            _currentTurn = event.player;
          case GameEventType.action:
            _feed.add('${event.player?.name} : ${event.text}');
          case GameEventType.ended:
            Feel.heavy();
            _winner = event.player;
        }
        while (_feed.length > 4) {
          _feed.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(widget.session.quit());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final game = widget.session.game;
    final players = widget.session.players;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── En-tête : jeu + joueurs à table ───
            Row(
              children: [
                Text(game.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: AppSpacing.sm),
                Text(game.name, style: AppTypography.h2),
                const Spacer(),
                if (players.isEmpty)
                  Text(l10n.gameTableWaiting, style: AppTypography.overline)
                else
                  Row(
                    children: [
                      for (final player in players)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.xs,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: _currentTurn?.id == player.id
                                  ? AppShadows.goldGlow
                                  : null,
                              border: Border.all(
                                color: _currentTurn?.id == player.id
                                    ? AppColors.gold400
                                    : Colors.transparent,
                                width: 1.4,
                              ),
                            ),
                            child: AppAvatar(
                              initials: player.initials,
                              imageUrl: player.avatarUrl,
                              size: 32,
                            ),
                          ).animate().scale(
                                begin: const Offset(0.3, 0.3),
                                curve: Curves.elasticOut,
                                duration: 500.ms,
                              ),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ─── Surface du SDK (canvas du jeu) ───
            Container(
              height: widget.session is SudGameSession ? 440 : 320,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.bg900,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.outline, width: 0.5),
              ),
              // Session SUD : le VRAI jeu se charge dans la surface
              // native — remplacé par NOTRE podium or au règlement
              // (l'écran de résultats du jeu est masqué via gameConfig).
              // Sinon, la simulation de démo anime la zone.
              child: widget.session is SudGameSession
                  ? (_winner != null
                      ? _WinnerView(
                          winner: _winner!,
                          label: l10n.gameWinnerLabel,
                        )
                      : SudGameCanvas(
                          session: widget.session as SudGameSession,
                        ))
                  : _winner != null
                  ? _WinnerView(
                      winner: _winner!,
                      label: l10n.gameWinnerLabel,
                    )
                  : Stack(
                      children: [
                        // Démo : le dé vit en attendant la surface SDK.
                        Center(
                          child: Text(
                            game.emoji,
                            style: const TextStyle(fontSize: 84),
                          )
                              .animate(
                                onPlay: (c) => c.repeat(reverse: true),
                              )
                              .scale(
                                begin: const Offset(0.92, 0.92),
                                end: const Offset(1.06, 1.06),
                                duration: 900.ms,
                                curve: Curves.easeInOut,
                              )
                              .shimmer(
                                delay: 600.ms,
                                duration: 1200.ms,
                                color: AppColors.gold400,
                              ),
                        ),
                        if (!_started)
                          PositionedDirectional(
                            top: AppSpacing.md,
                            start: 0,
                            end: 0,
                            child: Center(
                              child: Text(
                                l10n.gameSdkNote,
                                style: AppTypography.overline,
                              ),
                            ),
                          ),
                        // Fil des actions (flux SDK).
                        PositionedDirectional(
                          bottom: AppSpacing.md,
                          start: AppSpacing.md,
                          end: AppSpacing.md,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in _feed)
                                Text(
                                  line,
                                  style: AppTypography.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ).animate().fadeIn(duration: 250.ms),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Session SUD : remplir la table avec des joueurs IA (état
            // officiel du SDK) — test solo et sièges vides en prod.
            // Plus de sens une fois la partie réglée (podium affiché).
            if (widget.session case final SudGameSession sud
                when _winner == null) ...[
              AzButton(
                label: l10n.gameAddAi,
                variant: AzButtonVariant.ghost,
                expand: true,
                onPressed: () {
                  Feel.select();
                  unawaited(sud.addAiPlayers());
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AzButton(
              label: l10n.gameQuit,
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Podium de fin : le gagnant couronné, shimmer or 🎞️.
class _WinnerView extends StatelessWidget {
  const _WinnerView({required this.winner, required this.label});

  final MiniUser winner;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('👑', style: TextStyle(fontSize: 40))
              .animate()
              .slideY(begin: -1, curve: Curves.bounceOut, duration: 700.ms),
          const SizedBox(height: AppSpacing.xs),
          AppAvatar(
            initials: winner.initials,
            imageUrl: winner.avatarUrl,
            size: 84,
          )
              .animate()
              .scale(
                begin: const Offset(0.4, 0.4),
                curve: Curves.elasticOut,
                duration: 600.ms,
              )
              .shimmer(delay: 400.ms, duration: 900.ms),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$label : ${winner.name} 🏆',
            style: AppTypography.h2.copyWith(color: AppColors.gold400),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }
}
