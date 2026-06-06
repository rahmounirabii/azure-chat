import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/pressable_scale.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/home/domain/home_models.dart';
import 'package:azure_chat/features/home/presentation/state/home_providers.dart';
import 'package:azure_chat/features/home/presentation/widgets/banner_carousel.dart';
import 'package:azure_chat/features/home/presentation/widgets/home_filter_bar.dart';
import 'package:azure_chat/features/home/presentation/widgets/ranking_cards_row.dart';
import 'package:azure_chat/features/home/presentation/widgets/room_cards.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Accueil & découverte (D3) : onglets, bannières, classements, filtres,
/// salons en liste/grille, pull-to-refresh et scroll infini.
class HomeScreen extends ConsumerStatefulWidget {
  /// Crée l'accueil.
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final filters = ref.watch(homeFiltersProvider);
    final rooms = ref.watch(homeRoomsProvider);

    final tabs = [
      l10n.tabPopular,
      l10n.tabExplore,
      l10n.tabFollowing,
      l10n.tabHashtag,
    ];

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.gold500,
            onRefresh: () async {
              ref
                ..invalidate(homeBannersProvider)
                ..invalidate(homeRankingsProvider)
                ..invalidate(homeRoomsProvider);
              await ref.read(homeRoomsProvider.future);
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                // Scroll infini : on précharge à 300 px de la fin.
                if (n.metrics.pixels >= n.metrics.maxScrollExtent - 300) {
                  unawaited(ref.read(homeRoomsProvider.notifier).loadMore());
                }
                return false;
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // ─── Header : onglets + accès catalogue (dev) ───
                  SliverToBoxAdapter(
                    child: DecoratedBox(
                      decoration:
                          BoxDecoration(gradient: skin.headerGradient),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (var i = 0; i < tabs.length; i++) ...[
                                      _HeaderTab(
                                        label: tabs[i],
                                        selected: i == _tabIndex,
                                        accent: skin.accent,
                                        onTap: () {
                                          setState(() => _tabIndex = i);
                                          // Maquette : chaque onglet
                                          // recharge le même flux mock.
                                          ref.invalidate(homeRoomsProvider);
                                        },
                                      ),
                                      const SizedBox(width: AppSpacing.lg),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            // Accès dev au catalogue du design system.
                            InkWell(
                              onTap: () => context.push(AppRoutes.catalog),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                              child: const Icon(
                                Icons.palette_outlined,
                                size: 20,
                                color: AppColors.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // ─── Bannières ───
                  SliverToBoxAdapter(
                    child: ref.watch(homeBannersProvider).when(
                          data: (banners) =>
                              BannerCarousel(banners: banners),
                          error: (_, _) => const SizedBox.shrink(),
                          loading: () => const Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: SkeletonBox(
                              width: double.infinity,
                              height: 110,
                              radius: AppRadius.lg,
                            ),
                          ),
                        ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg),
                  ),

                  // ─── Cartes classement CP / Club / Wealth ───
                  SliverToBoxAdapter(
                    child: ref.watch(homeRankingsProvider).when(
                          data: (summaries) => RankingCardsRow(
                            summaries: summaries,
                            // Ouvre l'écran Classements sur l'onglet
                            // correspondant (CP=0, Wealth=1, Rooms=3).
                            onTap: (type) => unawaited(
                              context.push(
                                AppRoutes.rankings,
                                extra: switch (type) {
                                  RankingType.cp => 0,
                                  RankingType.wealth => 1,
                                  RankingType.club => 3,
                                },
                              ),
                            ),
                          ),
                          error: (_, _) => const SizedBox.shrink(),
                          loading: () => const Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SkeletonBox(
                                    width: double.infinity,
                                    height: 86,
                                    radius: AppRadius.md,
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: SkeletonBox(
                                    width: double.infinity,
                                    height: 86,
                                    radius: AppRadius.md,
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: SkeletonBox(
                                    width: double.infinity,
                                    height: 86,
                                    radius: AppRadius.md,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg),
                  ),

                  // ─── Filtres ───
                  const SliverToBoxAdapter(child: HomeFilterBar()),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // ─── Salons ───
                  ..._roomSlivers(context, l10n, rooms, filters),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _roomSlivers(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<Room>> rooms,
    HomeFilters filters,
  ) {
    const sidePadding = EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.lg,
    );

    return switch (rooms) {
      AsyncData(:final value) when value.isEmpty => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateView(
              icon: Icons.mic_off,
              title: l10n.emptyRoomsTitle,
              subtitle: l10n.emptyRoomsSubtitle,
            ),
          ),
        ],
      AsyncData(:final value) => [
          if (filters.isGridView)
            SliverPadding(
              padding: sidePadding,
              sliver: SliverGrid.builder(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                ),
                itemCount: value.length,
                itemBuilder: (context, i) => PressableScale(
                  child: RoomGridCard(
                    room: value[i],
                    onTap: () => _enterRoom(context, l10n, value[i]),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: sidePadding,
              sliver: SliverList.separated(
                itemCount: value.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) => PressableScale(
                  child: RoomListCard(
                    room: value[i],
                    onTap: () => _enterRoom(context, l10n, value[i]),
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxl),
          ),
        ],
      AsyncError() => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorStateView(
              title: l10n.errorTitle,
              subtitle: l10n.errorSubtitle,
              retryLabel: l10n.retry,
              onRetry: () => ref.invalidate(homeRoomsProvider),
            ),
          ),
        ],
      _ => [
          SliverPadding(
            padding: sidePadding,
            sliver: SliverList.separated(
              itemCount: 4,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, _) => const SkeletonBox(
                width: double.infinity,
                height: 96,
                radius: AppRadius.lg,
              ),
            ),
          ),
        ],
    };
  }

  void _enterRoom(BuildContext context, AppLocalizations l10n, Room room) {
    // Démarre la session (simulation vivante) et ouvre le salon plein écran.
    ref.read(roomSessionProvider.notifier).enter(room);
    unawaited(context.push(AppRoutes.room));
  }
}

/// Onglet du header (texte + soulignement accent quand actif).
class _HeaderTab extends StatelessWidget {
  const _HeaderTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: selected
                ? AppTypography.title.copyWith(color: AppColors.textHigh)
                : AppTypography.body.copyWith(color: AppColors.textMedium),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: selected ? 18 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        ],
      ),
    );
  }
}
