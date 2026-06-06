import 'dart:async';

import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Implémentation **réelle** de [MiniGameService] : jeux du SDK
/// **SUD GIP** (`sud_gip_plugin`). Activée par
/// `--dart-define=GAME_APP_ID/GAME_APP_KEY` (+ API pour le `code`).
///
/// Les `gameId` ci-dessous sont ceux du **catalogue de test officiel**
/// SUD (démo publique) — le compte business du client les remplacera par
/// ses jeux licenciés (docs/GAMES_SETUP.md).
class SudMiniGameService implements MiniGameService {
  /// Crée le service réel.
  SudMiniGameService(this._client);

  final ApiClient _client;

  static const _games = <MiniGame>[
    MiniGame(
      id: '1468180338417074177', // 飞行棋 — Ludo.
      name: 'لودو',
      emoji: '🎲',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: '1472142559912517633', // UMO.
      name: 'أونو',
      emoji: '🃏',
      minPlayers: 2,
      maxPlayers: 6,
    ),
    MiniGame(
      id: '1461228379255603251', // 飞镖达人 — fléchettes.
      name: 'رماية السهام',
      emoji: '🎯',
      minPlayers: 1,
      maxPlayers: 6,
    ),
    MiniGame(
      id: '1461297734886621238', // 五子棋 — Gomoku.
      name: 'خمسة في صف',
      emoji: '⚪',
      minPlayers: 2,
      maxPlayers: 2,
    ),
  ];

  @override
  Future<List<MiniGame>> listGames() async => _games;

  @override
  Future<MiniGameSession> start({
    required String roomId,
    required String gameId,
    required List<MiniUser> candidates,
  }) async {
    final game = _games.firstWhere((g) => g.id == gameId);
    return SudGameSession(
      game: game,
      roomId: roomId,
      codeProvider: () async {
        final (status, json) =
            await _client.postJson('/games/code', const {});
        if (status != 200 && status != 201) {
          throw StateError('games/code → HTTP $status');
        }
        return json['code'] as String;
      },
    );
  }
}

/// Session SUD : portée par le **canvas natif** (`SudGameCanvas`) qui
/// pilote le SDK et republie ses callbacks sur [events].
class SudGameSession implements MiniGameSession {
  /// Crée la session.
  SudGameSession({
    required this.game,
    required this.roomId,
    required this.codeProvider,
  });

  @override
  final MiniGame game;

  /// Salon dans lequel la partie se joue (même `roomId` = même table).
  final String roomId;

  /// Fournit un `code` d'auth frais (`/games/code`, re-signé à expiration).
  final Future<String> Function() codeProvider;

  final _events = StreamController<GameSessionEvent>.broadcast();

  @override
  final List<MiniUser> players = [];

  @override
  Stream<GameSessionEvent> get events => _events.stream;

  /// Republie un événement du SDK (appelé par le canvas).
  void emit(GameSessionEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  Future<void> quit() async {
    // La surface native est libérée par le canvas (destroyGame/dispose).
    if (!_events.isClosed) await _events.close();
  }
}
