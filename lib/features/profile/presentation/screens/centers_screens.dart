import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/level_progress_bar.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:azure_chat/features/wallet/presentation/widgets/purchase_celebration.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centre des niveaux (D6-30) : progression richesse & charme + « comment
/// monter ».
class LevelsScreen extends ConsumerWidget {
  /// Crée le centre des niveaux.
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final me = ref.watch(myProfileProvider).value;
    if (me == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.levelsCenter)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            _LevelSection(
              emoji: '💰',
              title: l10n.wealthTitle,
              level: me.wealthLevel,
              progress: 0.62,
              pointsLeft: 1880,
              gradient: AppGradients.gold,
              howTo: l10n.howToWealth,
            ),
            const SizedBox(height: AppSpacing.lg),
            _LevelSection(
              emoji: '💖',
              title: l10n.charmTitle,
              level: me.charmLevel,
              progress: 0.34,
              pointsLeft: 5400,
              gradient: AppGradients.cp,
              howTo: l10n.howToCharm,
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelSection extends StatelessWidget {
  const _LevelSection({
    required this.emoji,
    required this.title,
    required this.level,
    required this.progress,
    required this.pointsLeft,
    required this.gradient,
    required this.howTo,
  });

  final String emoji;
  final String title;
  final int level;
  final double progress;
  final int pointsLeft;
  final Gradient gradient;
  final String howTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: AppTypography.h2),
              const Spacer(),
              Text(
                l10n.levelN(level),
                style:
                    AppTypography.title.copyWith(color: AppColors.gold400),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LevelProgressBar(progress: progress, gradient: gradient),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.toNextLevel(pointsLeft),
            style: AppTypography.overline,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(howTo, style: AppTypography.caption),
        ],
      ),
    );
  }
}

/// Centre VIP (D6-31) : paliers + privilèges + activation (mock).
class VipCenterScreen extends ConsumerStatefulWidget {
  /// Crée le centre VIP.
  const VipCenterScreen({super.key});

  @override
  ConsumerState<VipCenterScreen> createState() => _VipCenterScreenState();
}

class _VipCenterScreenState extends ConsumerState<VipCenterScreen> {
  var _tier = 8;

  /// Prix mock par palier.
  int get _price => _tier * 1000;

  /// Nombre de privilèges débloqués au palier sélectionné.
  int _perksFor(int tier) => switch (tier) {
        <= 2 => 2,
        <= 5 => 3,
        <= 8 => 5,
        _ => 6,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    final perks = <(IconData, String)>[
      (Icons.login, l10n.vipPerkEntry),
      (Icons.filter_frames, l10n.vipPerkFrame),
      (Icons.military_tech, l10n.vipPerkBadge),
      (Icons.card_giftcard, l10n.vipPerkGifts),
      (Icons.event_seat, l10n.vipPerkSeat),
      (Icons.shield, l10n.vipPerkShield),
    ];
    final unlocked = _perksFor(_tier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vipCenter)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // Sélecteur de palier.
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 12,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final tier = i + 1;
                  final selected = tier == _tier;
                  return InkWell(
                    onTap: () => setState(() => _tier = tier),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected ? AppGradients.vip : null,
                        color: selected ? null : AppColors.bg800,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: selected
                              ? AppColors.premiumViolet
                              : AppColors.outline,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'VIP$tier',
                          style: AppTypography.bodyStrong,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(child: VipBadge(level: _tier)),
            const SizedBox(height: AppSpacing.lg),

            // Privilèges comparés.
            Text(l10n.vipPrivileges, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < perks.length; i++)
              Padding(
                padding:
                    const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        perks[i].$1,
                        size: 20,
                        color: i < unlocked
                            ? AppColors.premiumViolet
                            : AppColors.textDisabled,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          perks[i].$2,
                          style: AppTypography.body.copyWith(
                            color: i < unlocked
                                ? AppColors.textHigh
                                : AppColors.textDisabled,
                          ),
                        ),
                      ),
                      Icon(
                        i < unlocked ? Icons.check_circle : Icons.lock,
                        size: 18,
                        color: i < unlocked
                            ? AppColors.success
                            : AppColors.textDisabled,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            AzButton(
              label: '${l10n.vipActivate} · $_price 🪙',
              expand: true,
              onPressed: () => unawaited(_activate(context)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _activate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ok = ref.read(coinsBalanceProvider.notifier).spend(_price);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.insufficientCoins)),
      );
      return;
    }
    ref.read(walletTxProvider.notifier).log(
          WalletTx(
            type: WalletTxType.shopPurchase,
            label: 'VIP$_tier',
            amount: -_price,
            isCoins: true,
          ),
        );
    await showPurchaseCelebration(
      context,
      emoji: '👑',
      title: l10n.purchaseSuccess,
      subtitle: 'VIP$_tier',
    );
  }
}

/// Centre CP (D6-32) : espace couple, niveau, anniversaire — ou invitation.
class CpCenterScreen extends ConsumerWidget {
  /// Crée le centre CP.
  const CpCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final me = ref.watch(myProfileProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cpCenter)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: me == null
            ? const Center(child: CircularProgressIndicator())
            : me.cpPartner == null
                ? _CpInvite(l10n: l10n)
                : ListView(
                    padding:
                        const EdgeInsetsDirectional.all(AppSpacing.lg),
                    children: [
                      // Espace couple.
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.xl,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppGradients.cp,
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg),
                          boxShadow: AppShadows.card,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                AppAvatar(
                                  initials: me.initials,
                                  size: 64,
                                ),
                                const Padding(
                                  padding:
                                      EdgeInsetsDirectional.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  child: Text(
                                    '💞',
                                    style: TextStyle(fontSize: 34),
                                  ),
                                ),
                                AppAvatar(
                                  initials: me.cpPartner!.initials,
                                  imageUrl: me.cpPartner!.avatarUrl,
                                  size: 64,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              '${me.name} 💕 ${me.cpPartner!.name}',
                              style: AppTypography.h2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CP ${l10n.levelN(me.cpLevel)}',
                              style: AppTypography.title,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            LevelProgressBar(
                              progress: 0.2 + 0.1 * me.cpLevel,
                              gradient: AppGradients.cp,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                const Icon(
                                  Icons.cake,
                                  size: 18,
                                  color: AppColors.cpMagenta,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  '${l10n.cpAnniversary} · '
                                  '${l10n.cpDaysTogether(1)}',
                                  style: AppTypography.body,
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
  }
}

/// Invitation CP : choisir un partenaire dans le vivier mock.
class _CpInvite extends ConsumerWidget {
  const _CpInvite({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      children: [
        const Center(
          child: Text('💞', style: TextStyle(fontSize: 56)),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: Text(
            l10n.cpNoPartner,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.cpInvitePartner, style: AppTypography.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        for (final user in MockUsers.pick(2, 6))
          Padding(
            padding:
                const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: ListTile(
                leading: AppAvatar(
                  initials: user.initials,
                  imageUrl: user.avatarUrl,
                  size: 42,
                ),
                title: Text(user.name, style: AppTypography.bodyStrong),
                trailing: AzButton(
                  label: l10n.inviteCp,
                  dense: true,
                  onPressed: () {
                    ref
                        .read(myProfileProvider.notifier)
                        .setCpPartner(user);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.cpLinked)),
                    );
                  },
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
