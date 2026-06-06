import 'dart:async';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/features/room/domain/room_audio_service.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

/// Implémentation **réelle** de [RoomAudioService] sur **ZEGOCLOUD**
/// (`zego_express_engine`, scénario High-Quality Chatroom).
///
/// - Mon micro publie le flux `azc_<userId>` quand il est ouvert ;
/// - les flux distants sont joués automatiquement à leur apparition ;
/// - les niveaux sonores (capturé + distants) alimentent [soundLevels],
///   qui anime l'anneau d'onde des sièges.
///
/// ⚠️ AppSign embarqué = **développement uniquement** ; les jetons RTC
/// serveur arriveront avec le backend (docs/ARCHITECTURE.md).
class ZegoRoomAudioService implements RoomAudioService {
  /// Crée le service (le moteur est créé au premier [join]).
  ZegoRoomAudioService();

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
      'ZegoRoomAudioService requiert ZEGO_APP_ID et ZEGO_APP_SIGN '
      '(voir docs/AUDIO_SETUP.md).',
    );
    await ZegoExpressEngine.createEngineWithProfile(
      ZegoEngineProfile(
        AppConfig.zegoAppId,
        ZegoScenario.HighQualityChatroom,
        appSign: AppConfig.zegoAppSign,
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
  }

  @override
  Future<void> join({
    required String roomId,
    required String userId,
    required String userName,
  }) async {
    await _ensureEngine();
    _roomId = roomId;
    _myUserId = userId;
    _myStreamId = 'azc_$userId';
    await ZegoExpressEngine.instance.loginRoom(
      roomId,
      ZegoUser(userId, userName),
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
