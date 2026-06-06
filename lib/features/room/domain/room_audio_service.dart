/// Événement utilisateur du canal audio temps réel.
class RoomAudioUserEvent {
  /// Crée l'événement.
  const RoomAudioUserEvent({
    required this.userId,
    required this.userName,
    required this.joined,
  });

  /// Identifiant SDK de l'utilisateur.
  final String userId;

  /// Pseudo.
  final String userName;

  /// Vrai = arrivée, faux = départ.
  final bool joined;
}

/// Audio temps réel d'un salon — **interface** dont dépend la session.
///
/// `MockRoomAudioService` (silencieux) en maquette ; `ZegoRoomAudioService`
/// (zego_express_engine) quand `ZEGO_APP_ID/ZEGO_APP_SIGN` sont fournis.
/// En production, les jetons RTC seront générés côté serveur (Phase 6+).
abstract interface class RoomAudioService {
  /// Rejoint le canal audio de [roomId].
  Future<void> join({
    required String roomId,
    required String userId,
    required String userName,
  });

  /// Quitte le canal.
  Future<void> leave();

  /// Ouvre/coupe mon micro (publie/arrête mon flux).
  Future<void> setMicOn({required bool on});

  /// Niveaux sonores (userId → 0..100), y compris le mien (`me`).
  /// Alimente l'anneau d'onde des sièges.
  Stream<Map<String, double>> get soundLevels;

  /// Arrivées/départs réels dans le canal.
  Stream<RoomAudioUserEvent> get userEvents;

  /// Libère les ressources moteur.
  Future<void> dispose();
}

/// Implémentation silencieuse (phase maquette) : la simulation de la
/// session (timers) reste seule maîtresse de l'animation.
class MockRoomAudioService implements RoomAudioService {
  /// Crée le service muet.
  const MockRoomAudioService();

  @override
  Future<void> join({
    required String roomId,
    required String userId,
    required String userName,
  }) async {}

  @override
  Future<void> leave() async {}

  @override
  Future<void> setMicOn({required bool on}) async {}

  @override
  Stream<Map<String, double>> get soundLevels => const Stream.empty();

  @override
  Stream<RoomAudioUserEvent> get userEvents => const Stream.empty();

  @override
  Future<void> dispose() async {}
}
