import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/features/games/data/sud_mini_game_service.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:sud_gip_plugin/sud_gip_plugin.dart';

/// Surface **native du SDK SUD GIP** : le vrai jeu (Ludo, UMO…) se charge
/// et se joue ici. Cycle de vie (cf. démo officielle hello-sud-plus) :
/// PlatformView créée → `initSDKWithEnv` → `code` depuis **notre** API
/// (`/games/code`) → `loadGame` ; à l'expiration du code, le SDK rappelle
/// et on lui pousse un code re-signé. À la destruction : `destroyGame` +
/// `dispose` (libération de la surface).
class SudGameCanvas extends StatefulWidget {
  /// Crée la surface pour [session].
  const SudGameCanvas({required this.session, super.key});

  /// Session pilotée (les callbacks du SDK y sont republiés).
  final SudGameSession session;

  @override
  State<SudGameCanvas> createState() => _SudGameCanvasState();
}

class _SudGameCanvasState extends State<SudGameCanvas> {
  final GlobalKey _viewKey = GlobalKey();
  int? _viewId;

  /// Vue native créée **une seule fois** : le plugin pose `UniqueKey()`
  /// sur son `AndroidView`, donc reconstruire ce widget détruirait la vue
  /// et rechargerait le jeu en boucle (vu sur device : chaque rebuild de
  /// la scène relançait `initSDK`/`loadGame`). Instance figée = identique
  /// d'un build à l'autre = sous-arbre jamais reconstruit.
  late final Widget _platformView = getSudGIPPlatformView((viewId) {
    // Charger seulement quand la surface existe (démo officielle).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_boot(viewId)),
    );
  });
  late final SudGIPFSMGameDelegate _fsm;
  var _loading = true;
  String? _error;

  SudGameSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _fsm = SudGIPFSMGameDelegate(
      onGameLoadingProgress: (stage, retCode, progress) {
        if (progress >= 100 && mounted) {
          setState(() => _loading = false);
        }
      },
      onGameStarted: () {
        if (mounted) setState(() => _loading = false);
        _session.emit(
          const GameSessionEvent(type: GameEventType.started),
        );
        // La scène du jeu est prête : c'est SEULEMENT maintenant
        // qu'elle accepte les états APP→jeu (envoyé plus tôt, le
        // `self_in` se perdait — vu sur device : isIn restait false).
        unawaited(_autoJoin());
      },
      onGameDestroyed: () {},
      onExpireCode: (_) => unawaited(_refreshCode()),
      onGameStateChange: (state, data) {
        // Trace de diagnostic (états MG→APP, précieux sur device).
        debugPrint('SUD mg state=$state data=$data');
        if (state == 'mg_common_game_settle') _onSettle(data);
      },
      onPlayerStateChange: (uid, state, data) =>
          debugPrint('SUD mg player=$uid state=$state data=$data'),
    );
  }

  var _joinSent = false;

  /// Fin de partie (`mg_common_game_settle`) : republie le résultat
  /// dans NOTRE flux — la scène remplace alors le canvas par **notre
  /// podium or** (l'écran de résultats du jeu est masqué, cf.
  /// [_gameConfigJson]). Les **récompenses** ne se règlent jamais ici :
  /// côté serveur via les callbacks SUD (docs/GAMES_SETUP.md — le
  /// client n'a pas autorité sur la valeur).
  void _onSettle(String dataJson) {
    try {
      final settle = jsonDecode(dataJson) as Map<String, dynamic>;
      final results = (settle['results'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      final winner = results.firstWhere(
        (r) => r['rank'] == 1,
        orElse: () => const {},
      );
      _session.emit(
        GameSessionEvent(
          type: GameEventType.ended,
          player: _resolvePlayer('${winner['uid'] ?? ''}'),
          text: '${winner['uid'] ?? ''}',
        ),
      );
    } on FormatException {
      // Règlement illisible : on n'émet rien (le jeu affiche le sien).
    }
  }

  /// Retrouve le joueur derrière un uid du jeu : `me` = moi, `ai_<id>` =
  /// bot du vivier mock ([SudGameSession.addAiPlayers]).
  MiniUser _resolvePlayer(String uid) {
    if (uid.startsWith('ai_')) {
      final id = uid.substring(3);
      return MockUsers.all.firstWhere(
        (u) => u.id == id,
        orElse: () => MiniUser(id: uid, name: uid, initials: '🤖'),
      );
    }
    return const MiniUser(id: 'me', name: 'أنا', initials: 'أ');
  }

  /// Rejoint la table d'office : l'utilisateur a déjà choisi le jeu
  /// dans NOTRE UI, le bouton « rejoindre » du jeu est redondant.
  Future<void> _autoJoin() async {
    final viewId = _viewId;
    if (viewId == null || _joinSent) return;
    _joinSent = true;
    final joined = await SudGipPlugin.notifyStateChange(
      viewId,
      'app_common_self_in',
      jsonEncode({
        'isIn': true,
        'seatIndex': -1, // siège aléatoire.
        'isSeatRandom': true,
        'teamId': 1,
      }),
    );
    debugPrint('SUD app→mg self_in → $joined');
  }

  /// Code expiré : on re-signe côté serveur et on le pousse au jeu.
  Future<void> _refreshCode() async {
    final viewId = _viewId;
    if (viewId == null) return;
    try {
      final auth = await _session.authProvider();
      await SudGipPlugin.updateCode(viewId, auth.code);
    } on Exception {
      // Le SDK redemandera ; l'erreur réseau est transitoire.
    }
  }

  /// PlatformView prête → auth serveur (code + uid) → init SDK →
  /// chargement du jeu. L'uid vient de la réponse `/games/code` : c'est
  /// celui inscrit dans le JWT — jamais déduit côté client, sinon le
  /// jeu rejette le joueur (uid ≠ celui du code).
  Future<void> _boot(int viewId) async {
    if (_viewId != null) return; // déjà démarré (garde anti-rechargement).
    _viewId = viewId;
    try {
      final auth = await _session.authProvider();
      final init = await SudGipPlugin.initSDKWithEnv(
        AppConfig.gameAppId,
        AppConfig.gameAppKey,
        auth.uid,
        AppConfig.gameTestEnv,
      );
      if (init['retCode'] != 0) {
        throw StateError('initSDK → ${init['retCode']} ${init['retMsg']}');
      }
      SudGipPlugin.setFSMGame(viewId, _fsm);
      final load = await SudGipPlugin.loadGame(
        viewId,
        auth.uid,
        _session.roomId,
        auth.code,
        _session.game.id,
        'ar', // les jeux SUD parlent arabe nativement.
        _viewInfoJson(),
        _gameConfigJson(),
      );
      if (load['retCode'] != 0) {
        throw StateError('loadGame → ${load['retCode']} ${load['retMsg']}');
      }
      // Canal APP→jeu (IA, sièges, sons… — protocole d'états SUD).
      _session.bindNotifier((state, dataJson) async {
        final res =
            await SudGipPlugin.notifyStateChange(viewId, state, dataJson);
        debugPrint('SUD app→mg $state → $res');
      });
    } on Exception catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  /// Habillage du jeu accordé à NOTRE design system (`onGetGameCfg`,
  /// cf. GameConfigModel du wrapper officiel) :
  ///
  /// - chrome technique masqué (ping, version, rang, logo SUD) ;
  /// - **fond du jeu masqué** (`game_bg`) : notre scène Dark Mode
  ///   transparaît derrière le plateau ;
  /// - **table de cartes masquée** (`game_table_image`, jeux de cartes) ;
  /// - **écran de résultats du jeu masqué** (`game_settle`) : c'est NOTRE
  ///   podium or (`_WinnerView`) qui célèbre le gagnant, via
  ///   `mg_common_game_settle` → [GameEventType.ended].
  ///
  /// L'art du jeu lui-même (pions, plateau) n'est pas re-skinnable côté
  /// client (white-label : à négocier avec SUD, docs/GAMES_SETUP.md).
  String _gameConfigJson() {
    return jsonEncode({
      'ui': {
        'ping': {'hide': true},
        'version': {'hide': true},
        'level': {'hide': true},
        'logo': {'hide': true},
        'lobby_help_btn': {'hide': true},
        'nft_avatar': {'hide': true},
        'game_bg': {'hide': true},
        'game_table_image': {'hide': true},
        'game_settle': {'hide': true},
      },
    });
  }

  /// Taille physique de la surface (le SDK travaille en pixels réels).
  String _viewInfoJson() {
    final box = _viewKey.currentContext?.findRenderObject() as RenderBox?;
    final logical = box?.size ?? const Size(360, 420);
    final ratio =
        MediaQuery.maybeOf(context)?.devicePixelRatio ??
            ui.PlatformDispatcher.instance.views.first.devicePixelRatio;
    return jsonEncode({
      'ret_code': 0,
      'ret_msg': 'success',
      'view_size': {
        'width': (logical.width * ratio).ceil(),
        'height': (logical.height * ratio).ceil(),
      },
      'view_game_rect': {
        'left': 0,
        'top': (ratio * 8).ceil(),
        'right': 0,
        'bottom': (ratio * 8).ceil(),
      },
    });
  }

  @override
  void dispose() {
    final viewId = _viewId;
    if (viewId != null) {
      unawaited(
        SudGipPlugin.destroyGame(viewId)
            .then((_) => SudGipPlugin.dispose(viewId)),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _viewKey,
      children: [
        Positioned.fill(child: _platformView),
        if (_error != null)
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Text(
                '⚠️ $_error',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )
        else if (_loading)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
