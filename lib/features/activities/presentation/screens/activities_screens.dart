import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/level_progress_bar.dart';
import 'package:azure_chat/features/activities/presentation/state/activities_providers.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:azure_chat/features/wallet/presentation/widgets/purchase_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Événement mock affiché dans la liste / le détail.
class ActivityEvent {
  /// Crée un événement.
  const ActivityEvent({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.isLive,
  });

  /// Emoji illustratif.
  final String emoji;

  /// Titre.
  final String title;

  /// Sous-titre.
  final String subtitle;

  /// Gradient de la bannière.
  final Gradient gradient;

  /// En cours (vrai) ou à venir (faux).
  final bool isLive;
}

/// Événements mock.
const activityEvents = <ActivityEvent>[
  ActivityEvent(
    emoji: '🌙',
    title: 'حدث الموسم الكبير',
    subtitle: 'أرسل الهدايا واربح جوائز يومية',
    gradient: AppGradients.gold,
    isLive: true,
  ),
  ActivityEvent(
    emoji: '⚔️',
    title: 'بطولة PK الأسبوعية',
    subtitle: 'غرفة ضد غرفة — المجد للفائز',
    gradient: AppGradients.cp,
    isLive: true,
  ),
  ActivityEvent(
    emoji: '🎲',
    title: 'كأس اللودو الذهبي',
    subtitle: 'تصفيات تبدأ قريباً',
    gradient: AppGradients.wealth,
    isLive: false,
  ),
];

/// Contenu de l'onglet « النشاطات » (D9-42) : raccourcis + événements.
class ActivitiesTab extends StatelessWidget {
  /// Crée le contenu Activités.
  const ActivitiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      children: [
        // Raccourcis : check-in / quêtes / roue.
        Row(
          children: [
            _QuickTile(
              emoji: '📅',
              label: l10n.checkInTitle,
              gradient: AppGradients.gold,
              route: AppRoutes.checkIn,
            ),
            const SizedBox(width: AppSpacing.sm),
            _QuickTile(
              emoji: '🎯',
              label: l10n.questsTitle,
              gradient: AppGradients.vip,
              route: AppRoutes.quests,
            ),
            const SizedBox(width: AppSpacing.sm),
            _QuickTile(
              emoji: '🎡',
              label: l10n.wheelTitle,
              gradient: AppGradients.cp,
              route: AppRoutes.wheel,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Événements.
        for (final event in activityEvents)
          Padding(
            padding:
                const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => unawaited(
                  context.push(AppRoutes.eventDetail, extra: event),
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: event.gradient,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.card,
                  ),
                  child: Row(
                    children: [
                      Text(
                        event.emoji,
                        style: const TextStyle(fontSize: 40),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.title, style: AppTypography.title),
                            Text(
                              event.subtitle,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textHigh
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0x59000000),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          child: Text(
                            event.isLive
                                ? l10n.eventOngoing
                                : l10n.eventUpcoming,
                            style: AppTypography.overline
                                .copyWith(color: AppColors.textHigh),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tuile raccourci (check-in / quêtes / roue).
class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.emoji,
    required this.label,
    required this.gradient,
    required this.route,
  });

  final String emoji;
  final String label;
  final Gradient gradient;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () => unawaited(context.push(route)),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              Text(
                label,
                style: AppTypography.overline
                    .copyWith(color: AppColors.textHigh),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Détail d'un événement (D9-43) : règles + récompenses.
class EventDetailScreen extends StatelessWidget {
  /// Crée le détail pour [event].
  const EventDetailScreen({required this.event, super.key});

  /// Événement affiché.
  final ActivityEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      appBar: AppBar(title: Text(event.title)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: event.gradient,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Center(
                child: Text(
                  event.emoji,
                  style: const TextStyle(fontSize: 64),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.eventRules, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            for (final rule in const [
              '١. شارك من داخل أي غرفة صوتية.',
              '٢. كل هدية ترسلها تمنحك نقاطاً.',
              '٣. النقاط تتجدد يومياً عند منتصف الليل.',
            ])
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xs,
                ),
                child: Text(rule, style: AppTypography.body),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.eventRewards, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final reward in const ['🥇 50K', '🥈 20K', '🥉 10K'])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Center(
                        child:
                            Text(reward, style: AppTypography.title),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AzButton(
              label: l10n.participate,
              expand: true,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.comingSoon)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Check-in quotidien (D9-44) : calendrier 7 jours + réclamation 🎞️.
class CheckInScreen extends ConsumerWidget {
  /// Crée l'écran de check-in.
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final claimed = ref.watch(checkInProvider);
    final todayClaimed = claimed.contains(checkInTodayIndex);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkInTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                ),
                itemCount: 7,
                itemBuilder: (context, i) {
                  final isClaimed = claimed.contains(i);
                  final isToday = i == checkInTodayIndex;
                  final isJackpot = i == 6;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: isClaimed
                          ? AppGradients.gold
                          : (isJackpot ? AppGradients.cp : null),
                      color: isClaimed || isJackpot
                          ? null
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: isToday && !isClaimed
                          ? Border.all(color: AppColors.gold400, width: 2)
                          : null,
                      boxShadow: isToday && !isClaimed
                          ? AppShadows.goldGlow
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isClaimed ? '✔' : (isJackpot ? '🎁' : '🪙'),
                          style: const TextStyle(fontSize: 22),
                        ),
                        Text(
                          l10n.dayN(i + 1),
                          style: AppTypography.overline.copyWith(
                            color: isClaimed
                                ? const Color(0xFF231A05)
                                : AppColors.textHigh,
                          ),
                        ),
                        Text(
                          '${checkInRewards[i]}',
                          style: AppTypography.overline.copyWith(
                            color: isClaimed
                                ? const Color(0xFF231A05)
                                : AppColors.gold400,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Spacer(),
              AzButton(
                label: todayClaimed
                    ? l10n.checkInDone
                    : l10n.checkInClaim,
                expand: true,
                onPressed: todayClaimed
                    ? null
                    : () => unawaited(_claim(context, ref)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final reward = ref.read(checkInProvider.notifier).claimToday();
    if (reward <= 0) return;
    ref.read(coinsBalanceProvider.notifier).add(reward);
    ref.read(walletTxProvider.notifier).log(
          WalletTx(
            type: WalletTxType.reward,
            label: 'مكافأة الحضور اليومي',
            amount: reward,
            isCoins: true,
          ),
        );
    await showPurchaseCelebration(
      context,
      emoji: '📅',
      title: l10n.purchaseSuccess,
      subtitle: '+$reward 🪙',
    );
  }
}

/// Quêtes (D9-45) : quotidiennes / hebdomadaires, progression, réclamer.
class QuestsScreen extends ConsumerWidget {
  /// Crée l'écran des quêtes.
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final quests = ref.watch(questsProvider);

    Widget section(String title, {required bool daily}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.sm,
              ),
              child: Text(title, style: AppTypography.h2),
            ),
            for (final quest in quests.where((q) => q.isDaily == daily))
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      Text(
                        quest.emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              quest.title,
                              style: AppTypography.bodyStrong,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            LevelProgressBar(
                              progress: quest.progress / quest.goal,
                              height: 6,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${quest.progress}/${quest.goal} · '
                              '+${quest.rewardCoins} 🪙',
                              style: AppTypography.overline,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AzButton(
                        label: quest.claimed
                            ? l10n.claimedLabel
                            : l10n.claim,
                        dense: true,
                        variant: quest.claimed
                            ? AzButtonVariant.ghost
                            : AzButtonVariant.primary,
                        onPressed: quest.claimable
                            ? () => unawaited(
                                  _claim(context, ref, quest.id),
                                )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.questsTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            section(l10n.questDaily, daily: true),
            section(l10n.questWeekly, daily: false),
          ],
        ),
      ),
    );
  }

  Future<void> _claim(
    BuildContext context,
    WidgetRef ref,
    String questId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final reward = ref.read(questsProvider.notifier).claim(questId);
    if (reward <= 0) return;
    ref.read(coinsBalanceProvider.notifier).add(reward);
    ref.read(walletTxProvider.notifier).log(
          WalletTx(
            type: WalletTxType.reward,
            label: 'مكافأة مهمة',
            amount: reward,
            isCoins: true,
          ),
        );
    await showPurchaseCelebration(
      context,
      emoji: '🎯',
      title: l10n.purchaseSuccess,
      subtitle: '+$reward 🪙',
    );
  }
}
