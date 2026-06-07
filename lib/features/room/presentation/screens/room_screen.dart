import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:azure_chat/features/room/presentation/widgets/games_sheet.dart';
import 'package:azure_chat/features/room/presentation/widgets/gift_drawer.dart';
import 'package:azure_chat/features/room/presentation/widgets/host_panel.dart';
import 'package:azure_chat/features/room/presentation/widgets/pk_battle_bar.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_action_bar.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_banners.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_chat.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_overlays.dart';
import 'package:azure_chat/features/room/presentation/widgets/seat_grid.dart';
import 'package:azure_chat/features/room/presentation/widgets/user_mini_card.dart';
import 'package:azure_chat/features/safety/presentation/state/teen_mode_provider.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Salon audio (D4) — le cœur de l'app.
///
/// Tout est piloté par [roomSessionProvider] (simulation vivante en
/// maquette ; SDK audio + backend au câblage). La flèche bas **minimise**
/// le salon (PiP au-dessus de la nav), la porte le quitte vraiment.
class RoomScreen extends ConsumerStatefulWidget {
  /// Crée l'écran du salon en cours.
  const RoomScreen({super.key});

  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  EntryEvent? _entry;
  GiftEvent? _gift;
  final _reactions = <(int, String)>[];
  var _reactionId = 0;

  static const _quickEmojis = ['❤️', '😂', '🔥', '👏', '😍', '🎉', '💯', '🎲'];

  void _spawnReaction(String emoji) {
    final id = _reactionId++;
    setState(() => _reactions.add((id, emoji)));
    unawaited(HapticFeedback.lightImpact());
    Future<void>.delayed(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _reactions.removeWhere((r) => r.$1 == id));
    });
  }

  void _clearEntryLater(int id) {
    Future<void>.delayed(const Duration(milliseconds: 3400), () {
      if (mounted && _entry?.id == id) setState(() => _entry = null);
    });
  }

  void _clearGiftLater(GiftEvent event) {
    final ms = event.priceCoins >= 1000 ? 2100 : 1500;
    Future<void>.delayed(Duration(milliseconds: ms), () {
      if (mounted && _gift?.id == event.id) setState(() => _gift = null);
    });
  }

  Future<void> _openGiftDrawer({String? preselectedRecipient}) async {
    final session = ref.read(roomSessionProvider);
    if (session == null) return;
    final l10n = AppLocalizations.of(context);
    // Mode mineurs (9.4) : l'envoi de cadeaux est désactivé.
    if (ref.read(teenModeProvider)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teenModeBlocked)),
      );
      return;
    }

    final request = await showGiftDrawer(context, seats: session.seats);
    if (request == null || !mounted) return;

    final total = request.gift.priceCoins * request.qty;
    final api = ref.read(walletApiProvider);
    int? serverCombo;
    if (api != null) {
      // Mode API : le serveur fait autorité (débit conditionnel sur le
      // grand livre Azure SQL) ; le solde local est réaligné.
      final result = await api.sendGift(
        toUserId: session.room.ownerId,
        giftId: request.gift.id,
        qty: request.qty,
        roomId: session.room.id,
        fromName: AppConfig.devUserName,
      );
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.insufficientCoins)),
        );
        return;
      }
      serverCombo = result.combo;
      ref
          .read(coinsBalanceProvider.notifier)
          .syncFromServer(result.coins);
    } else {
      // Mode démo : portefeuille local.
      final ok = ref.read(coinsBalanceProvider.notifier).spend(total);
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.insufficientCoins)),
        );
        return;
      }
    }
    ref.read(roomSessionProvider.notifier).sendGift(
          emoji: request.gift.emoji,
          giftName: request.gift.name,
          qty: request.qty,
          priceCoins: request.gift.priceCoins,
          recipientName: preselectedRecipient ?? request.recipientName,
          comboCount: serverCombo,
        );
  }

  Future<void> _onSeatTap(Seat seat) async {
    final notifier = ref.read(roomSessionProvider.notifier);
    final l10n = AppLocalizations.of(context);
    if (seat.user == null) {
      // Siège vide : monter sur scène 🎤 ou (hôte) verrouiller.
      Feel.select();
      final action = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: AppColors.surfaceElevated,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!seat.isLocked)
                ListTile(
                  leading: const Icon(Icons.mic, color: AppColors.gold400),
                  title: Text(l10n.sitHere, style: AppTypography.body),
                  onTap: () => Navigator.of(context).pop('sit'),
                ),
              ListTile(
                leading: Icon(
                  seat.isLocked ? Icons.lock_open : Icons.lock,
                  color: AppColors.warning,
                ),
                title: Text(
                  seat.isLocked ? l10n.hostUnlock : l10n.hostLock,
                  style: AppTypography.body,
                ),
                onTap: () => Navigator.of(context).pop('lock'),
              ),
            ],
          ),
        ),
      );
      if (action == 'sit') {
        Feel.success();
        notifier.takeSeat(seat.index);
      } else if (action == 'lock') {
        notifier.hostToggleLock(seat.index);
      }
      return;
    }
    final action = await showUserMiniCard(context, seat: seat);
    if (!mounted) return;
    switch (action) {
      case MiniCardAction.gift:
        await _openGiftDrawer(preselectedRecipient: seat.user!.name);
      case MiniCardAction.profile:
        await context.push(AppRoutes.userProfile, extra: seat.user);
      case MiniCardAction.toggleMute:
        notifier.hostToggleMute(seat.index);
      case MiniCardAction.kick:
        notifier.hostKick(seat.index);
      case MiniCardAction.report:
        // Journalisé côté serveur (Phase 9.1) ; toast en mode démo.
        final safety = ref.read(safetyApiProvider);
        if (safety != null) {
          unawaited(
            safety.report(
              targetType: 'user',
              targetId: seat.user!.id,
              reason: 'room_report',
              roomId: ref.read(roomSessionProvider)?.room.id,
            ),
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportedToast)),
        );
      case null:
        break;
    }
  }

  void _showEmojiBar() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surfaceElevated,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.center,
              children: [
                for (final emoji in _quickEmojis)
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      _spawnReaction(emoji);
                    },
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final session = ref.watch(roomSessionProvider);
    final notifier = ref.read(roomSessionProvider.notifier);

    // Rejoue les événements de session (entrée VIP, cadeau) une seule fois.
    ref
      ..listen(roomSessionProvider.select((s) => s?.entryEvent), (_, event) {
        if (event != null && event.id != _entry?.id) {
          setState(() => _entry = event);
          _clearEntryLater(event.id);
        }
      })
      ..listen(roomSessionProvider.select((s) => s?.giftEvent), (_, event) {
        if (event != null && event.id != _gift?.id) {
          // Le gros cadeau « claque » aussi dans la main 🎞️.
          if (event.priceCoins >= 1000) {
            Feel.heavy();
          } else {
            Feel.success();
          }
          setState(() => _gift = event);
          _clearGiftLater(event);
        }
      });

    if (session == null) {
      // Session fermée (PiP quitté) : retour à l'accueil.
      return const Scaffold(body: SizedBox.shrink());
    }

    final room = session.room;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // ─── En-tête ───
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        // Minimiser (PiP).
                        AzIconButton(
                          icon: Icons.keyboard_arrow_down,
                          onPressed: () => context.pop(),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${room.countryFlag} ${room.name}',
                                style: AppTypography.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${l10n.roomIdLabel(room.id)} · '
                                '${l10n.onlineCount(session.onlineCount)}',
                                style: AppTypography.overline,
                              ),
                            ],
                          ),
                        ),
                        // Suivre l'hôte.
                        AzButton(
                          label: session.isFollowingHost
                              ? l10n.following
                              : l10n.follow,
                          variant: session.isFollowingHost
                              ? AzButtonVariant.ghost
                              : AzButtonVariant.secondary,
                          onPressed: notifier.toggleFollowHost,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        // Panneau hôte 🔒 (menu ⋯).
                        AzIconButton(
                          icon: Icons.more_horiz,
                          onPressed: () =>
                              unawaited(showHostPanel(context)),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        // Quitter pour de bon.
                        AzIconButton(
                          icon: Icons.logout,
                          color: AppColors.error,
                          onPressed: () {
                            notifier.leave();
                            context.pop();
                          },
                        ),
                      ],
                    ),
                  ),

                  // ─── Sièges ───
                  // Flexible + scroll : quand le clavier s'ouvre, la zone
                  // se compresse sans déborder (le chat garde la priorité).
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: SeatGrid(
                        seats: session.seats,
                        onSeatTap: (seat) => unawaited(_onSeatTap(seat)),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // ─── PK / musique / annonce ───
                  if (session.pk != null) PkBattleBar(pk: session.pk!),
                  if (session.currentTrack != null)
                    NowPlayingChip(track: session.currentTrack!),
                  const Divider(height: AppSpacing.sm),
                  AnnouncementBanner(text: session.announcement),

                  // ─── Chat ───
                  Expanded(child: RoomChatList(messages: session.messages)),

                  // ─── Barre d'action ───
                  RoomActionBar(
                    isMicOn: session.isMicOn,
                    onMicToggle: notifier.toggleMic,
                    onSendMessage: notifier.sendMessage,
                    onGift: () => unawaited(_openGiftDrawer()),
                    onEmoji: _showEmojiBar,
                    onGames: () => unawaited(showGamesSheet(context)),
                  ),
                ],
              ),

              // ─── Sac de la chance flottant 🧧 ───
              if (session.luckyBag != null)
                LuckyBagFloat(
                  remainingClaims: session.luckyBag!.remainingClaims,
                  onClaim: () {
                    final gain = notifier.claimLuckyBag();
                    if (gain > 0) {
                      ref
                          .read(coinsBalanceProvider.notifier)
                          .add(gain);
                    }
                  },
                ),

              // ─── Overlays 🎞️ ───
              for (final (id, emoji) in _reactions)
                FloatingReaction(emoji: emoji, id: id),
              if (_entry != null) EntryEffectOverlay(event: _entry!),
              if (_gift != null) GiftAnimationOverlay(event: _gift!),
            ],
          ),
        ),
      ),
    );
  }
}
