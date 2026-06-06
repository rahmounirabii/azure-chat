import 'package:azure_chat/features/home/domain/home_models.dart';
import 'package:azure_chat/features/home/domain/home_repository.dart';
import 'package:azure_chat/mock/mock_home_content.dart';

/// Implémentation **mock** de [HomeRepository] (phase maquette).
class MockHomeRepository implements HomeRepository {
  /// Crée le repository mock.
  const MockHomeRepository();

  @override
  Future<List<HomeBanner>> fetchBanners() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return MockHomeContent.banners;
  }

  @override
  Future<List<RankingSummary>> fetchRankingSummaries() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return MockHomeContent.rankingSummaries;
  }
}
