import 'dart:async';
import 'dart:math';

import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Implémentation **mock** de [MiniGameService] (mode démo permanent).
///
/// Simule le **flux d'événements** qu'enverra le SDK (joueurs qui
/// rejoignent, tours, dés, fin de partie) — aucun moteur de jeu maison
/// (décision du cahier des charges) : c'est une bande-annonce vivante de
/// l'emplacement que le canvas SDK remplacera.
class MockMiniGameService implements MiniGameService {
  /// Crée le service mock.
  MockMiniGameService();

  static const _games = <MiniGame>[
    MiniGame(
      id: 'g-ludo',
      name: 'لودو',
      emoji: '🎲',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: 'g-uno',
      name: 'أونو',
      emoji: '🃏',
      minPlayers: 2,
      maxPlayers: 6,
    ),
  ];

  @override
  Future<List<MiniGame>> listGames() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _games;
  }

  @override
  Future<MiniGameSession> start({
    required String roomId,
    required String gameId,
    required List<MiniUser> candidates,
  }) async {
    final game = _games.firstWhere((g) => g.id == gameId);
    return _MockSession(game: game, candidates: candidates);
  }
}

class _MockSession implements MiniGameSession {
  _MockSession({required this.game, required List<MiniUser> candidates}) {
    _candidates = candidates.isEmpty
        ? const [MiniUser(id: 'me', name: 'أنا', initials: 'أ')]
        : candidates;
    _run();
  }

  @override
  final MiniGame game;

  late final List<MiniUser> _candidates;
  final _controller = StreamController<GameSessionEvent>.broadcast();
  final _random = Random(11); // déterministe : démos reproductibles.
  final _timers = <Timer>[];
  var _closed = false;

  @override
  final List<MiniUser> players = [];

  @override
  Stream<GameSessionEvent> get events => _controller.stream;

  static const _actions = <String>[
    'رمى النرد 🎲 — ستة!',
    'تقدّم ٤ خانات',
    'أكل حجر الخصم 😈',
    'رمى النرد 🎲 — ثلاثة',
    'وصل إلى المنطقة الآمنة 🛡️',
    'حجر جديد خرج من البيت 🏠',
  ];

  void _emit(GameSessionEvent event) {
    if (!_closed) _controller.add(event);
  }

  void _at(int ms, void Function() action) {
    _timers.add(Timer(Duration(milliseconds: ms), action));
  }

  /// Scénario : joueurs qui rejoignent → départ → tours/actions → podium.
  void _run() {
    final count = min(game.maxPlayers, _candidates.length);
    var t = 600;
    for (var i = 0; i < count; i++) {
      final player = _candidates[i];
      _at(t, () {
        players.add(player);
        _emit(
          GameSessionEvent(
            type: GameEventType.playerJoined,
            player: player,
            text: '${player.name} جلس إلى الطاولة',
          ),
        );
      });
      t += 900;
    }
    _at(t += 600, () {
      _emit(const GameSessionEvent(type: GameEventType.started));
    });
    // 10 tours de jeu simulés.
    for (var turn = 0; turn < 10; turn++) {
      _at(t += 1500, () {
        if (players.isEmpty) return;
        final player = players[_random.nextInt(players.length)];
        _emit(GameSessionEvent(type: GameEventType.turn, player: player));
        _emit(
          GameSessionEvent(
            type: GameEventType.action,
            player: player,
            text: _actions[_random.nextInt(_actions.length)],
          ),
        );
      });
    }
    _at(t += 1800, () {
      if (players.isEmpty) return;
      _emit(
        GameSessionEvent(
          type: GameEventType.ended,
          player: players[_random.nextInt(players.length)],
        ),
      );
    });
  }

  @override
  Future<void> quit() async {
    _closed = true;
    for (final timer in _timers) {
      timer.cancel();
    }
    await _controller.close();
  }
}
