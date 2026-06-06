import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Traduit le tier domaine en tier de cadre UI.
FrameTier? _frameTierOf(RoomTier tier) => switch (tier) {
      RoomTier.none => null,
      RoomTier.bronze => FrameTier.bronze,
      RoomTier.silver => FrameTier.silver,
      RoomTier.gold => FrameTier.gold,
      RoomTier.diamond => FrameTier.diamond,
    };

/// Grille des sièges : hôte au centre-haut (plus grand) + 2 rangées de 4.
class SeatGrid extends StatelessWidget {
  /// Crée la grille pour [seats] (index 0 = hôte).
  const SeatGrid({required this.seats, required this.onSeatTap, super.key});

  /// Les 9 sièges.
  final List<Seat> seats;

  /// Tap sur un siège (ouvre la mini-carte ou propose de s'asseoir).
  final ValueChanged<Seat> onSeatTap;

  @override
  Widget build(BuildContext context) {
    final host = seats.firstWhere((s) => s.index == 0);
    final guests = seats.where((s) => s.index > 0).toList();

    return Column(
      children: [
        SeatWidget(seat: host, size: 72, isHost: true, onTap: onSeatTap),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final seat in guests.take(4))
              SeatWidget(seat: seat, onTap: onSeatTap),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final seat in guests.skip(4))
              SeatWidget(seat: seat, onTap: onSeatTap),
          ],
        ),
      ],
    );
  }
}

/// Un siège, dans tous ses états : vide (+), verrouillé 🔒, occupé
/// (avatar + cadre, pseudo, micro coupé, **anneau d'onde quand il
/// parle** 🎞️, badge de charme), hôte (plus grand + badge).
class SeatWidget extends StatelessWidget {
  /// Crée le widget d'un siège.
  const SeatWidget({
    required this.seat,
    required this.onTap,
    this.size = 56,
    this.isHost = false,
    super.key,
  });

  /// Données du siège.
  final Seat seat;

  /// Diamètre de l'avatar.
  final double size;

  /// Vrai pour le siège de l'hôte.
  final bool isHost;

  /// Tap sur le siège.
  final ValueChanged<Seat> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget core;
    if (seat.user == null) {
      // Vide ou verrouillé.
      core = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.bg800,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.outline),
        ),
        child: Icon(
          seat.isLocked ? Icons.lock : Icons.add,
          size: size * 0.4,
          color: AppColors.textDisabled,
        ),
      );
    } else {
      // Pop élastique quand quelqu'un s'assoit 🎞️ (la clé change avec
      // l'occupant, l'animation rejoue à chaque nouvelle assise).
      core = AppAvatar(
        initials: seat.user!.initials,
        imageUrl: seat.user!.avatarUrl,
        size: size,
        frameTier: _frameTierOf(seat.frameTier),
      )
          .animate(key: ValueKey('seat-${seat.index}-${seat.user!.id}'))
          .scale(
            begin: const Offset(0.5, 0.5),
            duration: 450.ms,
            curve: Curves.elasticOut,
          );
      // Anneau d'onde animé quand le siège parle 🎞️.
      if (seat.isSpeaking && !seat.isMuted) {
        core = Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold400, width: 2),
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .scaleXY(begin: 1, end: 1.45, duration: 1000.ms)
                .fadeOut(duration: 1000.ms),
            core,
          ],
        );
      }
      // Pastille micro coupé.
      if (seat.isMuted) {
        core = Stack(
          clipBehavior: Clip.none,
          children: [
            core,
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: Container(
                padding: const EdgeInsetsDirectional.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mic_off,
                  size: size * 0.22,
                  color: AppColors.textHigh,
                ),
              ),
            ),
          ],
        );
      }
    }

    return InkWell(
      onTap: () => onTap(seat),
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: size + 22,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: size, height: size, child: core),
            const SizedBox(height: AppSpacing.xs),
            Text(
              seat.user?.name ?? '${seat.index}',
              style: AppTypography.overline.copyWith(
                color: seat.user != null
                    ? AppColors.textHigh
                    : AppColors.textDisabled,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (isHost)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppGradients.gold,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.hostBadge,
                    style: AppTypography.overline
                        .copyWith(color: const Color(0xFF231A05)),
                  ),
                ),
              )
            else if (seat.user != null && seat.charmLevel > 0)
              CharmLevelBadge(level: seat.charmLevel),
          ],
        ),
      ),
    );
  }
}
