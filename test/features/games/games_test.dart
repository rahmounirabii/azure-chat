import 'package:azure_chat/features/games/data/mock_mini_game_service.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Mini-jeux (SDK simulé)', () {
    test('catalogue : Ludo et Uno', () async {
      final games = await MockMiniGameService().listGames();
      expect(games.map((g) => g.id), containsAll(['g-ludo', 'g-uno']));
    });

    test('la session émet les joueurs qui rejoignent puis démarre',
        () async {
      final session = await MockMiniGameService().start(
        roomId: 'r-test',
        gameId: 'g-ludo',
        candidates: MockUsers.pick(0, 3),
      );
      final events = await session.events
          .take(4)
          .toList()
          .timeout(const Duration(seconds: 8));
      expect(
        events.where((e) => e.type == GameEventType.playerJoined).length,
        3,
      );
      expect(events.last.type, GameEventType.started);
      expect(session.players, hasLength(3));
      await session.quit();
    });

    test('quit ferme le flux (plus aucun événement)', () async {
      final session = await MockMiniGameService().start(
        roomId: 'r-test',
        gameId: 'g-uno',
        candidates: MockUsers.pick(2, 2),
      );
      await session.quit();
      expect(await session.events.isEmpty, isTrue);
    });
  });
}
