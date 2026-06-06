import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Listes sociales (D6-34) : fans / suivis / amis / visiteurs.
class RelationsScreen extends StatelessWidget {
  /// Crée l'écran des listes.
  const RelationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    final tabs = <(String, int)>[
      (l10n.fansLabel, 0),
      (l10n.followingLabel, 6),
      (l10n.friendsLabel, 12),
      (l10n.visitorsLabel, 18),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.friendsLabel),
          bottom: TabBar(
            tabs: [for (final (label, _) in tabs) Tab(text: label)],
          ),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: skin.pageBackground),
          child: TabBarView(
            children: [
              for (final (_, offset) in tabs) _UserList(offset: offset),
            ],
          ),
        ),
      ),
    );
  }
}

/// Liste d'utilisateurs avec bouton suivre + accès profil.
class _UserList extends ConsumerWidget {
  const _UserList({required this.offset});

  final int offset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final followed = ref.watch(followedUsersProvider);
    final users = MockUsers.pick(offset, 8);

    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        final user = users[i];
        final isFollowed = followed.contains(user.id);
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ListTile(
            onTap: () => unawaited(
              context.push(AppRoutes.userProfile, extra: user),
            ),
            leading: AppAvatar(
              initials: user.initials,
              imageUrl: user.avatarUrl,
              size: 44,
              showOnlineDot: true,
              isOnline: i.isEven,
            ),
            title: Text(user.name, style: AppTypography.bodyStrong),
            trailing: AzButton(
              label: isFollowed ? l10n.following : l10n.follow,
              variant: isFollowed
                  ? AzButtonVariant.ghost
                  : AzButtonVariant.secondary,
              dense: true,
              onPressed: () =>
                  ref.read(followedUsersProvider.notifier).toggle(user.id),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        );
      },
    );
  }
}

/// Médailles (D6-35) : grille débloquées / verrouillées.
class MedalsScreen extends ConsumerWidget {
  /// Crée l'écran des médailles.
  const MedalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final medals = ref.watch(myProfileProvider).value?.medals ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.medalsTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: GridView.builder(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
          ),
          itemCount: medals.length,
          itemBuilder: (context, i) {
            final medal = medals[i];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: medal.unlocked
                      ? AppColors.gold500
                      : AppColors.outline,
                  width: medal.unlocked ? 1 : 0.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: medal.unlocked ? 1 : 0.25,
                    child: Text(
                      medal.emoji,
                      style: const TextStyle(fontSize: 34),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    medal.name,
                    style: AppTypography.overline.copyWith(
                      color: medal.unlocked
                          ? AppColors.textHigh
                          : AppColors.textDisabled,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
