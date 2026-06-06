import 'package:azure_chat/features/home/domain/home_models.dart';

/// Accès au contenu éditorial de l'accueil (bannières, résumés de
/// classements) — **interface** dont dépend l'UI.
abstract interface class HomeRepository {
  /// Bannières du carrousel promotionnel.
  Future<List<HomeBanner>> fetchBanners();

  /// Résumés des 3 classements (CP / Club / Wealth).
  Future<List<RankingSummary>> fetchRankingSummaries();
}
