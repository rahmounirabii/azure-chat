import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/avatar_stack.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/core/widgets/sound_wave_bars.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Traduit le tier domaine en tier de cadre UI (`null` = pas de cadre).
FrameTier? frameTierOf(RoomTier tier) => switch (tier) {
      RoomTier.none => null,
      RoomTier.bronze => FrameTier.bronze,
      RoomTier.silver => FrameTier.silver,
      RoomTier.gold => FrameTier.gold,
      RoomTier.diamond => FrameTier.diamond,
    };

/// Couverture du salon : image (cache) avec repli gradient + initiale.
class _RoomCover extends StatelessWidget {
  const _RoomCover({required this.room, required this.size});

  final Room room;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImage(
        imageUrl: room.coverUrl,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: AppColors.surface),
        errorWidget: (_, _, _) => DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.vip),
          child: Center(
            child: Text(
              room.name.substring(0, 1),
              style: AppTypography.h1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rangée de tags + drapeau du salon.
class _RoomTags extends StatelessWidget {
  const _RoomTags({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(room.countryFlag, style: const TextStyle(fontSize: 12)),
        for (final tag in room.tags)
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bg800,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.outline, width: 0.5),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 1,
              ),
              child: Text(
                tag,
                style: AppTypography.overline
                    .copyWith(color: AppColors.gold400),
              ),
            ),
          ),
        if (room.isLocked)
          const Icon(Icons.lock, size: 12, color: AppColors.textMedium),
      ],
    );
  }
}

/// Carte de salon — variante **liste** (couverture ornée côté début,
/// infos + pile d'avatars, onde sonore), fidèle à la capture 1.
class RoomListCard extends StatelessWidget {
  /// Crée la carte pour [room].
  const RoomListCard({required this.room, required this.onTap, super.key});

  /// Salon affiché.
  final Room room;

  /// Ouvre le salon.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tier = frameTierOf(room.tier);

    final cover = tier != null
        ? OrnateFrame(
            tier: tier,
            radius: AppRadius.md,
            child: _RoomCover(room: room, size: 72),
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: _RoomCover(room: room, size: 72),
          );

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Row(
            children: [
              cover,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (room.rankBadge != null) ...[
                          RankBadge(rank: room.rankBadge!),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Expanded(
                          child: Text(
                            room.name,
                            style: AppTypography.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _RoomTags(room: room),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        AvatarStack(users: room.topListeners),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.onlineCount(room.participantCount),
                            style: AppTypography.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SoundWaveBars(size: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte de salon — variante **grille** (couverture pleine, infos en
/// surimpression bas), fidèle à la capture 2.
class RoomGridCard extends StatelessWidget {
  /// Crée la carte pour [room].
  const RoomGridCard({required this.room, required this.onTap, super.key});

  /// Salon affiché.
  final Room room;

  /// Ouvre le salon.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tier = frameTierOf(room.tier);

    final card = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _RoomCover(room: room, size: double.infinity),
            // Voile bas pour la lisibilité du texte sur l'image.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE60B1026)],
                  stops: [0.45, 1],
                ),
              ),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              start: AppSpacing.sm,
              child: room.rankBadge != null
                  ? RankBadge(rank: room.rankBadge!)
                  : const SizedBox.shrink(),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: Text(
                room.countryFlag,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            PositionedDirectional(
              start: AppSpacing.sm,
              end: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    room.name,
                    style: AppTypography.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const SoundWaveBars(size: 10),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.onlineCount(room.participantCount),
                          style: AppTypography.overline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (room.isLocked)
                        const Icon(
                          Icons.lock,
                          size: 12,
                          color: AppColors.textMedium,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (tier != null) return OrnateFrame(tier: tier, child: card);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: card,
    );
  }
}
