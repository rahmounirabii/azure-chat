import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:azure_chat/features/rankings/presentation/state/rankings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Classements (D10-47) : 8 onglets × 4 portées, podium orné + liste.
class RankingsScreen extends StatefulWidget {
  /// Crée l'écran, ouvert sur [initialTab].
  const RankingsScreen({this.initialTab = 0, super.key});

  /// Onglet initial (0 = CP, 1 = richesse, …).
  final int initialTab;

  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  var _scope = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    final tabs = <String>[
      l10n.rankingCp,
      l10n.wealthTitle,
      l10n.charmTitle,
      l10n.rankRooms,
      l10n.rankDonors,
      l10n.rankReceivers,
      l10n.rankStars,
      l10n.rankAgencies,
    ];
    final scopes = <String>[
      l10n.scopeDay,
      l10n.scopeWeek,
      l10n.scopeMonth,
      l10n.scopeAll,
    ];

    return DefaultTabController(
      length: tabs.length,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.rankingsTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final tab in tabs) Tab(text: tab)],
          ),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: skin.pageBackground),
          child: Column(
            children: [
              // Portée : jour / semaine / mois / total.
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < scopes.length; i++) ...[
                      ChoiceChip(
                        label: Text(scopes[i]),
                        selected: _scope == i,
                        labelStyle: AppTypography.overline.copyWith(
                          color: _scope == i
                              ? const Color(0xFF231A05)
                              : AppColors.textHigh,
                        ),
                        onSelected: (_) => setState(() => _scope = i),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (var tab = 0; tab < tabs.length; tab++)
                      _RankingList(tabIndex: tab, scope: _scope),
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

/// Liste d'un classement : podium top 3 + rangs 4..10. Les entrées
/// viennent du repository (mock en démo, agrégats du ledger en mode API).
class _RankingList extends ConsumerWidget {
  const _RankingList({required this.tabIndex, required this.scope});

  final int tabIndex;
  final int scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = RankingBoard.values[tabIndex];
    final asyncEntries =
        ref.watch(rankingBoardProvider((board, RankingScope.values[scope])));

    return asyncEntries.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ErrorStateView(
        title: l10n.errorTitle,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(
          rankingBoardProvider((board, RankingScope.values[scope])),
        ),
      ),
      data: (entries) => entries.length < 3
          ? EmptyStateView(
              icon: Icons.emoji_events_outlined,
              title: l10n.rankingEmpty,
            )
          : _RankingListBody(entries: entries),
    );
  }
}

/// Corps de la liste (les données sont prêtes et complètes).
class _RankingListBody extends StatelessWidget {
  const _RankingListBody({required this.entries});

  final List<RankingEntry> entries;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      children: [
        // ─── Podium top 3 (le n°1 au centre, surélevé) ───
        SizedBox(
          height: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _PodiumSpot(
                  entry: entries[1],
                  rank: 2,
                  avatarSize: 60,
                  tier: FrameTier.silver,
                ),
              ),
              Expanded(
                child: _PodiumSpot(
                  entry: entries[0],
                  rank: 1,
                  avatarSize: 78,
                  tier: FrameTier.gold,
                  crowned: true,
                ),
              ),
              Expanded(
                child: _PodiumSpot(
                  entry: entries[2],
                  rank: 3,
                  avatarSize: 60,
                  tier: FrameTier.bronze,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ─── Rangs 4..10 ───
        for (var i = 3; i < entries.length; i++)
          Padding(
            padding:
                const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: AppTypography.title
                          .copyWith(color: AppColors.textMedium),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppAvatar(
                    initials: entries[i].user.initials,
                    imageUrl: entries[i].user.avatarUrl,
                    size: 40,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      entries[i].user.name,
                      style: AppTypography.bodyStrong,
                    ),
                  ),
                  Text(
                    '💎 ${formatCompact(entries[i].score)}',
                    style: AppTypography.bodyStrong
                        .copyWith(color: AppColors.gold400),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Place du podium (avatar orné + rang + score).
class _PodiumSpot extends StatelessWidget {
  const _PodiumSpot({
    required this.entry,
    required this.rank,
    required this.avatarSize,
    required this.tier,
    this.crowned = false,
  });

  final RankingEntry entry;
  final int rank;
  final double avatarSize;
  final FrameTier tier;
  final bool crowned;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (crowned) const Text('👑', style: TextStyle(fontSize: 26)),
        AppAvatar(
          initials: entry.user.initials,
          imageUrl: entry.user.avatarUrl,
          size: avatarSize,
          frameTier: tier,
        ),
        const SizedBox(height: AppSpacing.xs),
        RankBadge(rank: rank),
        const SizedBox(height: AppSpacing.xs),
        Text(
          entry.user.name,
          style: AppTypography.bodyStrong,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '💎 ${formatCompact(entry.score)}',
          style: AppTypography.overline.copyWith(color: AppColors.gold400),
        ),
      ],
    );
  }
}
