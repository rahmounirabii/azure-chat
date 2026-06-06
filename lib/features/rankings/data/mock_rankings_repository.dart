import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **mock** de [RankingsRepository] (mode démo permanent) :
/// entrées déterministes (onglet + portée) pour des tableaux pleins.
class MockRankingsRepository implements RankingsRepository {
  /// Crée le repository mock.
  const MockRankingsRepository();

  @override
  Future<List<RankingEntry>> fetchBoard(
    RankingBoard board,
    RankingScope scope,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final seed = board.index * 7 + scope.index * 3;
    final base = 900000 ~/ (scope.index + 1);
    return [
      for (var i = 0; i < 10; i++)
        (
          user: MockUsers.all[(seed + i * 2) % MockUsers.all.length],
          score: base ~/ (i + 1) + ((seed + i) * 137) % 5000,
        ),
    ];
  }
}
