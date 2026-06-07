import 'dart:async';
import 'dart:convert';

import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Auth d'un joueur pour le SDK : le `code` signé par **notre** serveur
/// et l'`uid` qu'il y a inscrit. L'app passe cet uid tel quel au SDK
/// (`initSDK`/`loadGame`) — identité = vérité serveur, jamais devinée
/// côté client (sinon le jeu rejette le joueur : uid ≠ celui du JWT).
typedef SudGameAuth = ({String code, String uid});

/// Implémentation **réelle** de [MiniGameService] : jeux du SDK
/// **SUD GIP** (`sud_gip_plugin`). Activée par
/// `--dart-define=GAME_APP_ID/GAME_APP_KEY` (+ API pour le `code`).
///
/// Les `gameId` ci-dessous sont ceux du **catalogue de test officiel**
/// SUD (`hello-sud-plus`) — le compte business du client les remplacera
/// par ses jeux licenciés (docs/GAMES_SETUP.md).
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
      id: '1848188045807976450', // Jackaroo — incontournable au Golfe.
      name: 'جاكارو',
      emoji: '♠️',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: '1537330258004504578', // 多米诺 — dominos.
      name: 'دومينو',
      emoji: '🁢',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: '1716668321022017537', // 蛇梯 — échelles et serpents.
      name: 'السلم والثعبان',
      emoji: '🐍',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: '1739914495960793090', // 美式8球 — billard américain.
      name: 'بلياردو',
      emoji: '🎱',
      minPlayers: 2,
      maxPlayers: 2,
    ),
    MiniGame(
      id: '1461228379255603251', // 飞镖达人 — fléchettes.
      name: 'رماية السهام',
      emoji: '🎯',
      minPlayers: 1,
      maxPlayers: 6,
    ),
    MiniGame(
      id: '1777154372100497410', // 克朗棋 — carrom.
      name: 'كيرم',
      emoji: '🥌',
      minPlayers: 2,
      maxPlayers: 4,
    ),
    MiniGame(
      id: '1461297734886621238', // 五子棋 — Gomoku.
      name: 'خمسة في صف',
      emoji: '⚪',
      minPlayers: 2,
      maxPlayers: 2,
    ),
    MiniGame(
      id: '1461228410184400899', // 你画我猜 — dessine et devine.
      name: 'ارسم وخمّن',
      emoji: '🎨',
      minPlayers: 2,
      maxPlayers: 8,
    ),
    MiniGame(
      id: '1472142747708284929', // 狼人杀 — loup-garou.
      name: 'المستذئبون',
      emoji: '🐺',
      minPlayers: 6,
      maxPlayers: 10,
    ),
    MiniGame(
      id: '1468091457989509190', // 数字炸弹 — bombe des chiffres.
      name: 'قنبلة الأرقام',
      emoji: '💣',
      minPlayers: 2,
      maxPlayers: 8,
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
      authProvider: () async {
        final (status, json) =
            await _client.postJson('/games/code', const {});
        if (status != 200 && status != 201) {
          throw StateError('games/code → HTTP $status');
        }
        return (
          code: json['code'] as String,
          uid: json['uid'] as String? ?? 'me',
        );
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
    required this.authProvider,
  });

  @override
  final MiniGame game;

  /// Salon dans lequel la partie se joue (même `roomId` = même table).
  final String roomId;

  /// Fournit un `code` frais + l'uid signé (`/games/code`, re-signé à
  /// l'expiration).
  final Future<SudGameAuth> Function() authProvider;

  final _events = StreamController<GameSessionEvent>.broadcast();

  /// Canal APP→jeu (protocole d'états SUD), branché par le canvas quand
  /// le jeu est chargé (`notifyStateChange`). `null` avant le chargement.
  Future<void> Function(String state, String dataJson)? _notify;

  /// Branche le canal APP→jeu (appelé par le canvas après `loadGame`).
  // ignore: use_setters_to_change_properties — sémantique de branchement.
  void bindNotifier(
    Future<void> Function(String state, String dataJson) notifier,
  ) {
    _notify = notifier;
  }

  /// Remplit la table de **joueurs IA** puis lance la partie
  /// (états officiels `app_common_game_add_ai_players` →
  /// `self_ready` → `self_playing`, séquence du démo hello-sud :
  /// `isPlaying=true` émis par le capitaine = démarrage). Indispensable
  /// pour tester un jeu multijoueur sans 2ᵉ appareil ; en prod, c'est
  /// aussi le remplissage des sièges vides. Bots du vivier mock.
  Future<void> addAiPlayers({int count = 3}) async {
    final notify = _notify;
    if (notify == null) return;
    final bots = MockUsers.pick(4, count);
    await notify(
      'app_common_game_add_ai_players',
      jsonEncode({
        'aiPlayers': [
          for (final bot in bots)
            {
              'userId': 'ai_${bot.id}',
              'name': bot.name,
              'avatar': bot.avatarUrl,
              'gender': 'male',
            },
        ],
        'isReady': 1, // les bots se mettent prêts tout seuls.
      }),
    );
    await notify('app_common_self_ready', jsonEncode({'isReady': true}));
    await notify(
      'app_common_self_playing',
      jsonEncode({
        'isPlaying': true,
        'reportGameInfoExtras': '',
        'reportGameInfoKey': '',
      }),
    );
  }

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
