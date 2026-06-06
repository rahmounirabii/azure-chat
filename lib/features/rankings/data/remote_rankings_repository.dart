import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/rankings/data/mock_rankings_repository.dart';
import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **réelle** de [RankingsRepository] : richesse, charme,
/// donateurs et receveurs sont des **agrégats du grand livre** calculés par
/// l'API (`/rankings/:board?scope=`) — le client ne calcule jamais un
/// score. Les tableaux sans données serveur (CP, salons, étoiles,
/// agences : leurs systèmes arrivent en phases ultérieures) restent servis
/// par la maquette, honnêtement documenté.
class RemoteRankingsRepository implements RankingsRepository {
  /// Crée le repository réel.
  RemoteRankingsRepository(this._client);

  final ApiClient _client;
  final MockRankingsRepository _fallback = const MockRankingsRepository();

  static const Set<RankingBoard> _serverBoards = {
    RankingBoard.wealth,
    RankingBoard.charm,
    RankingBoard.donors,
    RankingBoard.receivers,
  };

  MiniUser _user(String id, String name) {
    // Moi (jeton « me » en dev anonyme, sinon sub Entra) : libellé local.
    if (id == 'me') {
      return const MiniUser(id: 'me', name: 'أنا', initials: 'أ');
    }
    final known = MockUsers.all.where((u) => u.id == id);
    if (known.isNotEmpty) return known.first;
    return MiniUser(
      id: id,
      name: name,
      initials: name.isEmpty ? '؟' : name.substring(0, 1),
    );
  }

  @override
  Future<List<RankingEntry>> fetchBoard(
    RankingBoard board,
    RankingScope scope,
  ) async {
    if (!_serverBoards.contains(board)) {
      return _fallback.fetchBoard(board, scope);
    }
    final json = await _client
        .getList('/rankings/${board.name}?scope=${scope.name}');
    return [
      for (final item in json.cast<Map<String, dynamic>>())
        (
          user: _user(item['userId'] as String, item['name'] as String),
          score: (item['score'] as num).toInt(),
        ),
    ];
  }
}
