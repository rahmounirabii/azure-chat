import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/profile/domain/user_profile.dart';
import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Mon profil (D6-27) : identité ornée, badges, compteurs, mur de cadeaux,
/// médailles, CP, raccourcis (portefeuille/boutique/sac/niveaux/VIP/CP).
class MyProfileScreen extends ConsumerWidget {
  /// Crée mon profil.
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final profile = ref.watch(myProfileProvider);
    final coins = ref.watch(coinsBalanceProvider);
    final diamonds = ref.watch(diamondsBalanceProvider);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: profile.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (_, _) => ErrorStateView(
              title: l10n.errorTitle,
              retryLabel: l10n.retry,
              onRetry: () => ref.invalidate(myProfileProvider),
            ),
            data: (me) => ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              children: [
                // ─── En-tête identité ───
                Row(
                  children: [
                    AppAvatar(
                      initials: me.initials,
                      imageUrl: me.avatarUrl,
                      size: 76,
                      frameTier: FrameTier.gold,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(me.name, style: AppTypography.h2),
                          Text(
                            l10n.roomIdLabel(me.id),
                            style: AppTypography.overline,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              if (me.vipLevel > 0)
                                VipBadge(level: me.vipLevel),
                              WealthLevelBadge(level: me.wealthLevel),
                              CharmLevelBadge(level: me.charmLevel),
                              GenderAgeChip(
                                gender: me.isMale
                                    ? Gender.male
                                    : Gender.female,
                                age: me.age,
                              ),
                              CountryFlagChip(flag: me.countryFlag),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          unawaited(context.push(AppRoutes.editProfile)),
                      icon: const Icon(
                        Icons.edit,
                        color: AppColors.textMedium,
                      ),
                      tooltip: l10n.editProfile,
                    ),
                    IconButton(
                      onPressed: () =>
                          unawaited(context.push(AppRoutes.settings)),
                      icon: const Icon(
                        Icons.settings,
                        color: AppColors.textMedium,
                      ),
                      tooltip: l10n.settingsTitle,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(me.bio, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.lg),

                // ─── Compteurs sociaux → listes ───
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      _Counter(
                        label: l10n.fansLabel,
                        value: me.fansCount,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.relations)),
                      ),
                      _Counter(
                        label: l10n.followingLabel,
                        value: me.followingCount,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.relations)),
                      ),
                      _Counter(
                        label: l10n.friendsLabel,
                        value: me.friendsCount,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.relations)),
                      ),
                      _Counter(
                        label: l10n.visitorsLabel,
                        value: me.visitorsCount,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.relations)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ─── CP ───
                _CpCard(me: me),
                const SizedBox(height: AppSpacing.lg),

                // ─── Mur de cadeaux ───
                _SectionHeader(
                  title: l10n.giftWallTitle,
                  onSeeAll: null,
                ),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: me.giftWall.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final entry = me.giftWall[i];
                      return Container(
                        width: 64,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              entry.emoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                            Text(
                              '×${formatCompact(entry.count)}',
                              style: AppTypography.overline
                                  .copyWith(color: AppColors.gold400),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ─── Médailles (aperçu) ───
                _SectionHeader(
                  title: l10n.medalsTitle,
                  onSeeAll: () =>
                      unawaited(context.push(AppRoutes.medals)),
                ),
                Row(
                  children: [
                    for (final medal in me.medals.take(6))
                      Expanded(
                        child: Opacity(
                          opacity: medal.unlocked ? 1 : 0.25,
                          child: Text(
                            medal.emoji,
                            style: const TextStyle(fontSize: 28),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // ─── Raccourcis ───
                _LinkTile(
                  icon: Icons.account_balance_wallet,
                  color: AppColors.gold400,
                  label: l10n.walletTitle,
                  trailing: '🪙 ${formatCompact(coins)} · '
                      '💎 ${formatCompact(diamonds)}',
                  route: AppRoutes.wallet,
                ),
                _LinkTile(
                  icon: Icons.storefront,
                  color: AppColors.premiumViolet,
                  label: l10n.shopTitle,
                  route: AppRoutes.shop,
                ),
                _LinkTile(
                  icon: Icons.backpack,
                  color: AppColors.wealthCyan,
                  label: l10n.bagTitle,
                  route: AppRoutes.bag,
                ),
                _LinkTile(
                  icon: Icons.trending_up,
                  color: AppColors.success,
                  label: l10n.levelsCenter,
                  route: AppRoutes.levels,
                ),
                _LinkTile(
                  icon: Icons.diamond,
                  color: AppColors.premiumViolet,
                  label: l10n.vipCenter,
                  route: AppRoutes.vip,
                ),
                _LinkTile(
                  icon: Icons.favorite,
                  color: AppColors.cpMagenta,
                  label: l10n.cpCenter,
                  route: AppRoutes.cp,
                ),
                _LinkTile(
                  icon: Icons.shield,
                  color: AppColors.info,
                  label: l10n.agencyTitle,
                  route: AppRoutes.agency,
                ),
                _LinkTile(
                  icon: Icons.emoji_events,
                  color: AppColors.warning,
                  label: l10n.clubTitle,
                  route: AppRoutes.club,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compteur social cliquable.
class _Counter extends StatelessWidget {
  const _Counter({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Text(formatCompact(value), style: AppTypography.title),
            Text(label, style: AppTypography.overline),
          ],
        ),
      ),
    );
  }
}

/// Carte CP : partenaire ou invitation.
class _CpCard extends ConsumerWidget {
  const _CpCard({required this.me});

  final UserProfile me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => unawaited(context.push(AppRoutes.cp)),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: AppGradients.cp,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              if (me.cpPartner != null) ...[
                AppAvatar(initials: me.initials, size: 40),
                const Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Text('💞', style: TextStyle(fontSize: 20)),
                ),
                AppAvatar(
                  initials: me.cpPartner!.initials,
                  imageUrl: me.cpPartner!.avatarUrl,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'CP · ${me.cpPartner!.name}',
                    style: AppTypography.bodyStrong,
                  ),
                ),
              ] else ...[
                const Text('💞', style: TextStyle(fontSize: 26)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.cpNoPartner,
                    style: AppTypography.bodyStrong,
                  ),
                ),
              ],
              const Icon(Icons.chevron_left, color: AppColors.textHigh),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titre de section avec « عرض الكل » optionnel.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.title)),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: Text(
                l10n.seeAll,
                style: AppTypography.overline
                    .copyWith(color: AppColors.gold400),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tuile de raccourci.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.route,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String route;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ListTile(
          onTap: () => unawaited(context.push(route)),
          leading: Icon(icon, color: color),
          title: Text(label, style: AppTypography.bodyStrong),
          trailing: trailing != null
              ? Text(
                  trailing!,
                  style: AppTypography.overline
                      .copyWith(color: AppColors.textMedium),
                )
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ),
    );
  }
}
