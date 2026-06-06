import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/home/domain/home_models.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filtres actifs de la liste de salons de l'accueil.
class HomeFilters {
  /// Crée un jeu de filtres.
  const HomeFilters({
    this.filter = RoomFilter.recommended,
    this.countryCode,
    this.isGridView = false,
  });

  /// Filtre de catégorie actif.
  final RoomFilter filter;

  /// Pays sélectionné (`null` = tous).
  final String? countryCode;

  /// Vue grille (vrai) ou liste (faux).
  final bool isGridView;

  /// Copie modifiée. [clearCountry] force `countryCode` à `null`.
  HomeFilters copyWith({
    RoomFilter? filter,
    String? countryCode,
    bool clearCountry = false,
    bool? isGridView,
  }) {
    return HomeFilters(
      filter: filter ?? this.filter,
      countryCode: clearCountry ? null : (countryCode ?? this.countryCode),
      isGridView: isGridView ?? this.isGridView,
    );
  }
}

/// Gère les filtres de l'accueil.
class HomeFiltersNotifier extends Notifier<HomeFilters> {
  @override
  HomeFilters build() => const HomeFilters();

  /// Change le filtre de catégorie.
  void setFilter(RoomFilter filter) => state = state.copyWith(filter: filter);

  /// Change le pays (`null` = tous).
  void setCountry(String? code) => state = state.copyWith(
        countryCode: code,
        clearCountry: code == null,
      );

  /// Bascule liste ⇆ grille.
  void toggleView() => state = state.copyWith(isGridView: !state.isGridView);
}

/// Filtres actifs de l'accueil.
final homeFiltersProvider = NotifierProvider<HomeFiltersNotifier, HomeFilters>(
  HomeFiltersNotifier.new,
);

/// Liste paginée des salons selon les filtres actifs.
///
/// `build` charge la première page ; [loadMore] ajoute les suivantes
/// (scroll infini) ; invalider le provider = pull-to-refresh.
class HomeRoomsNotifier extends AsyncNotifier<List<Room>> {
  var _page = 0;
  var _hasMore = true;
  var _loadingMore = false;

  @override
  Future<List<Room>> build() async {
    final filters = ref.watch(homeFiltersProvider);
    _page = 0;
    _hasMore = true;
    return ref.read(roomRepositoryProvider).fetchRooms(
          page: 0,
          filter: filters.filter,
          countryCode: filters.countryCode,
        );
  }

  /// Charge la page suivante et l'ajoute à la liste (no-op si tout est vu).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !_hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final filters = ref.read(homeFiltersProvider);
      final next = await ref.read(roomRepositoryProvider).fetchRooms(
            page: _page + 1,
            filter: filters.filter,
            countryCode: filters.countryCode,
          );
      if (next.isEmpty) {
        _hasMore = false;
      } else {
        _page += 1;
        state = AsyncData([...current, ...next]);
      }
    } finally {
      _loadingMore = false;
    }
  }
}

/// Salons affichés sur l'accueil.
final homeRoomsProvider =
    AsyncNotifierProvider<HomeRoomsNotifier, List<Room>>(
  HomeRoomsNotifier.new,
);

/// Bannières du carrousel.
final homeBannersProvider = FutureProvider<List<HomeBanner>>(
  (ref) => ref.watch(homeRepositoryProvider).fetchBanners(),
);

/// Résumés des classements (CP / Club / Wealth).
final homeRankingsProvider = FutureProvider<List<RankingSummary>>(
  (ref) => ref.watch(homeRepositoryProvider).fetchRankingSummaries(),
);
