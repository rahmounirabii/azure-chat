import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Profil d'un autre utilisateur (D6-29) : suivre, message, cadeau,
/// inviter en CP, signaler/bloquer.
class OtherProfileScreen extends ConsumerWidget {
  /// Crée le profil pour [user].
  const OtherProfileScreen({required this.user, super.key});

  /// Carte minimale de l'utilisateur affiché.
  final MiniUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final profile = ref.watch(otherProfileProvider(user));
    final isFollowed =
        ref.watch(followedUsersProvider).contains(user.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          // ⋯ : signaler / bloquer — journalisés côté serveur en mode
          // API (Phase 9.1, fire-and-forget) ; toast inchangé en démo.
          PopupMenuButton<String>(
            color: AppColors.surfaceElevated,
            onSelected: (value) {
              final safety = ref.read(safetyApiProvider);
              if (safety != null) {
                unawaited(
                  value == 'report'
                      ? safety.report(
                          targetType: 'user',
                          targetId: user.id,
                          reason: 'profile_report',
                        )
                      : safety.block(user.id),
                );
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value == 'report'
                        ? l10n.reportedToast
                        : l10n.blockedToast,
                  ),
                ),
              );
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'report',
                child: Text(l10n.report, style: AppTypography.body),
              ),
              PopupMenuItem(
                value: 'block',
                child: Text(l10n.block, style: AppTypography.body),
              ),
            ],
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const SizedBox.shrink(),
          data: (p) => ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              Center(
                child: AppAvatar(
                  initials: p.initials,
                  imageUrl: p.avatarUrl,
                  size: 96,
                  frameTier:
                      p.vipLevel >= 8 ? FrameTier.diamond : FrameTier.silver,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(child: Text(p.name, style: AppTypography.h1)),
              Center(
                child: Text(
                  l10n.roomIdLabel(p.id),
                  style: AppTypography.overline,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    if (p.vipLevel > 0) VipBadge(level: p.vipLevel),
                    WealthLevelBadge(level: p.wealthLevel),
                    CharmLevelBadge(level: p.charmLevel),
                    GenderAgeChip(
                      gender: p.isMale ? Gender.male : Gender.female,
                      age: p.age,
                    ),
                    CountryFlagChip(flag: p.countryFlag),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Text(p.bio, style: AppTypography.caption),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Compteurs.
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          formatCompact(p.fansCount),
                          style: AppTypography.title,
                        ),
                        Text(l10n.fansLabel, style: AppTypography.overline),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          formatCompact(p.followingCount),
                          style: AppTypography.title,
                        ),
                        Text(
                          l10n.followingLabel,
                          style: AppTypography.overline,
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          formatCompact(p.visitorsCount),
                          style: AppTypography.title,
                        ),
                        Text(
                          l10n.visitorsLabel,
                          style: AppTypography.overline,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Mur de cadeaux.
              Text(l10n.giftWallTitle, style: AppTypography.title),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: p.giftWall.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) => Container(
                    width: 60,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          p.giftWall[i].emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                        Text(
                          '×${formatCompact(p.giftWall[i].count)}',
                          style: AppTypography.overline
                              .copyWith(color: AppColors.gold400),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Actions.
              Row(
                children: [
                  Expanded(
                    child: AzButton(
                      label: isFollowed ? l10n.following : l10n.follow,
                      variant: isFollowed
                          ? AzButtonVariant.ghost
                          : AzButtonVariant.primary,
                      expand: true,
                      onPressed: () => ref
                          .read(followedUsersProvider.notifier)
                          .toggle(user.id),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AzButton(
                      label: l10n.sendMessageAction,
                      icon: Icons.chat_bubble_outline,
                      variant: AzButtonVariant.secondary,
                      expand: true,
                      // Ouvre la conversation avec cet utilisateur
                      // (l'id de conversation EST l'id du pair).
                      onPressed: () => unawaited(
                        context.push(
                          AppRoutes.dm,
                          extra: Conversation(
                            id: user.id,
                            peer: user,
                            lastMessage: '',
                            timeLabel: '',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AzButton(
                      label: l10n.inviteCp,
                      icon: Icons.favorite,
                      variant: AzButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        ref
                            .read(myProfileProvider.notifier)
                            .setCpPartner(user);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.cpLinked)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AzButton(
                      label: l10n.addFriend,
                      icon: Icons.person_add,
                      variant: AzButtonVariant.ghost,
                      expand: true,
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.comingSoon)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
