import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:azure_chat/features/rankings/presentation/state/rankings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Classements', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('chaque tableau × portée renvoie un top 10 exploitable', () async {
      for (final board in RankingBoard.values) {
        for (final scope in RankingScope.values) {
          final entries = await container
              .read(rankingBoardProvider((board, scope)).future);
          expect(entries, hasLength(10), reason: '$board/$scope');
          expect(
            entries.every((e) => e.score > 0 && e.user.name.isNotEmpty),
            isTrue,
            reason: '$board/$scope',
          );
        }
      }
    });

    test('le podium est décroissant (top 3)', () async {
      final entries = await container.read(
        rankingBoardProvider(
          (RankingBoard.wealth, RankingScope.week),
        ).future,
      );
      expect(entries[0].score, greaterThanOrEqualTo(entries[1].score));
      expect(entries[1].score, greaterThanOrEqualTo(entries[2].score));
    });
  });
}
