import 'dart:async';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/features/room/domain/room_audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

/// Auth RTC frappée par **notre** serveur (`POST /rtc/token`) : jeton
/// court + uid signé dedans (l'app se connecte avec — identité = vérité
/// serveur, même schéma que les mini-jeux).
typedef RtcAuth = ({String token, String uid});

/// Implémentation **réelle** de [RoomAudioService] sur **ZEGOCLOUD**
/// (`zego_express_engine`, scénario High-Quality Chatroom).
///
/// - Mon micro publie le flux `azc_<userId>` quand il est ouvert ;
/// - les flux distants sont joués automatiquement à leur apparition ;
/// - les niveaux sonores (capturé + distants) alimentent [soundLevels],
///   qui anime l'anneau d'onde des sièges.
///
/// **Deux modes d'authentification** :
/// - [tokenProvider] fourni (API configurée) : **jeton serveur** —
///   le mode production, aucun secret dans l'app, renouvelé via
///   `onRoomTokenWillExpire` ;
/// - sinon repli **AppSign embarqué** (`ZEGO_APP_SIGN`) : développement
///   uniquement (docs/AUDIO_SETUP.md).
class ZegoRoomAudioService implements RoomAudioService {
  /// Crée le service (le moteur est créé au premier [join]).
  ZegoRoomAudioService({this.tokenProvider});

  /// Frappe un jeton RTC frais auprès de notre API (`null` = mode dev
  /// AppSign).
  final Future<RtcAuth> Function()? tokenProvider;

  final _levels = StreamController<Map<String, double>>.broadcast();
  final _users = StreamController<RoomAudioUserEvent>.broadcast();
  var _engineReady = false;
  String? _roomId;
  String? _myStreamId;
  String _myUserId = 'me';

  @override
  Stream<Map<String, double>> get soundLevels => _levels.stream;

  @override
  Stream<RoomAudioUserEvent> get userEvents => _users.stream;

  Future<void> _ensureEngine() async {
    if (_engineReady) return;
    assert(
      AppConfig.zegoConfigured,
      'ZegoRoomAudioService requiert ZEGO_APP_ID + (API ou ZEGO_APP_SIGN) '
      '(voir docs/AUDIO_SETUP.md).',
    );
    await ZegoExpressEngine.createEngineWithProfile(
      ZegoEngineProfile(
        AppConfig.zegoAppId,
        ZegoScenario.HighQualityChatroom,
        // Mode jeton serveur : aucun secret embarqué (prod). Le repli
        // AppSign ne sert qu'en développement sans backend.
        appSign:
            AppConfig.zegoAppSign.isEmpty ? null : AppConfig.zegoAppSign,
      ),
    );
    _wireCallbacks();
    _engineReady = true;
  }

  void _wireCallbacks() {
    // Mon niveau de voix (micro capturé).
    ZegoExpressEngine.onCapturedSoundLevelUpdate = (level) {
      _levels.add({_myUserId: level});
    };
    // Niveaux des flux distants : streamId `azc_<userId>` → userId.
    ZegoExpressEngine.onRemoteSoundLevelUpdate = (levels) {
      _levels.add({
        for (final entry in levels.entries)
          entry.key.replaceFirst('azc_', ''): entry.value,
      });
    };
    // Lecture automatique des flux distants.
    ZegoExpressEngine.onRoomStreamUpdate =
        (roomId, updateType, streams, _) {
      for (final stream in streams) {
        // Trace de diagnostic : flux distant (preuve duplex device).
        debugPrint(
          'ZEGO stream ${updateType.name}: ${stream.streamID}',
        );
        if (updateType == ZegoUpdateType.Add) {
          unawaited(
            ZegoExpressEngine.instance.startPlayingStream(stream.streamID),
          );
        } else {
          unawaited(
            ZegoExpressEngine.instance.stopPlayingStream(stream.streamID),
          );
        }
      }
    };
    // Présence réelle.
    ZegoExpressEngine.onRoomUserUpdate = (roomId, updateType, users) {
      for (final user in users) {
        _users.add(
          RoomAudioUserEvent(
            userId: user.userID,
            userName: user.userName,
            joined: updateType == ZegoUpdateType.Add,
          ),
        );
      }
    };
    // Jeton serveur sur le point d'expirer : on en re-frappe un.
    ZegoExpressEngine.onRoomTokenWillExpire = (roomId, _) async {
      final provider = tokenProvider;
      if (provider == null) return;
      try {
        final auth = await provider();
        await ZegoExpressEngine.instance.renewToken(roomId, auth.token);
      } on Exception {
        // Transitoire : ZEGO relancera le callback avant l'expiration.
      }
    };
  }

  @override
  Future<void> join({
    required String roomId,
    required String userId,
    required String userName,
  }) async {
    await _ensureEngine();
    // Mode jeton serveur : identité et jeton frappés par notre API.
    ZegoRoomConfig? config;
    var effectiveUserId = userId;
    final provider = tokenProvider;
    if (provider != null && AppConfig.zegoAppSign.isEmpty) {
      final auth = await provider();
      effectiveUserId = auth.uid; // l'uid signé dans le jeton fait foi.
      config = ZegoRoomConfig.defaultConfig()..token = auth.token;
    }
    _roomId = roomId;
    _myUserId = effectiveUserId;
    _myStreamId = 'azc_$effectiveUserId';
    final result = await ZegoExpressEngine.instance.loginRoom(
      roomId,
      ZegoUser(effectiveUserId, userName),
      config: config,
    );
    // Trace de diagnostic (0 = succès — docs ZEGO).
    debugPrint(
      'ZEGO loginRoom($roomId, uid=$effectiveUserId, '
      'token=${config != null}) → ${result.errorCode}',
    );
    // Monitor des niveaux (300 ms : assez fluide pour l'onde, économe).
    await ZegoExpressEngine.instance.startSoundLevelMonitor(
      config: ZegoSoundLevelConfig(300, false),
    );
  }

  @override
  Future<void> setMicOn({required bool on}) async {
    if (!_engineReady || _myStreamId == null) return;
    if (on) {
      await ZegoExpressEngine.instance.muteMicrophone(false);
      await ZegoExpressEngine.instance.startPublishingStream(_myStreamId!);
      debugPrint('ZEGO publish: $_myStreamId');
    } else {
      await ZegoExpressEngine.instance.muteMicrophone(true);
      await ZegoExpressEngine.instance.stopPublishingStream();
    }
  }

  @override
  Future<void> leave() async {
    final roomId = _roomId;
    if (!_engineReady || roomId == null) return;
    await ZegoExpressEngine.instance.stopPublishingStream();
    await ZegoExpressEngine.instance.stopSoundLevelMonitor();
    await ZegoExpressEngine.instance.logoutRoom(roomId);
    _roomId = null;
  }

  @override
  Future<void> dispose() async {
    await leave();
    if (_engineReady) {
      await ZegoExpressEngine.destroyEngine();
      _engineReady = false;
    }
    await _levels.close();
    await _users.close();
  }
}
