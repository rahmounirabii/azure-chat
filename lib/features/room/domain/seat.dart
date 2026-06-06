import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'seat.freezed.dart';
part 'seat.g.dart';

/// Siège d'un salon audio (cf. `docs/DATA_MODEL.md`).
///
/// L'index 0 est le **siège de l'hôte**, 1..8 les sièges invités.
/// États visuels couverts : vide / verrouillé / occupé (muet, qui parle,
/// cadre VIP, niveau de charme).
@freezed
abstract class Seat with _$Seat {
  /// Crée un siège.
  const factory Seat({
    /// Position (0 = hôte, 1..8 = invités).
    required int index,

    /// Occupant, ou `null` si vide.
    MiniUser? user,

    /// Verrouillé par l'hôte (inaccessible).
    @Default(false) bool isLocked,

    /// Micro coupé (par l'utilisateur ou l'hôte).
    @Default(false) bool isMuted,

    /// En train de parler (anneau d'onde animé).
    @Default(false) bool isSpeaking,

    /// Niveau de charme de l'occupant (badge sous l'avatar).
    @Default(0) int charmLevel,

    /// Tier du cadre d'avatar de l'occupant.
    @Default(RoomTier.none) RoomTier frameTier,
  }) = _Seat;

  /// Désérialise depuis JSON.
  factory Seat.fromJson(Map<String, dynamic> json) => _$SeatFromJson(json);
}

/// État d'un siège tel que **décidé par le serveur** (sièges autoritaires,
/// Phase 5 backend) — poussé au groupe Web PubSub du salon.
class RemoteSeatState {
  /// Crée l'état.
  const RemoteSeatState({
    required this.index,
    required this.userId,
    required this.userName,
    required this.isLocked,
    required this.isMuted,
  });

  /// Désérialise une trame serveur.
  factory RemoteSeatState.fromJson(Map<String, dynamic> json) {
    return RemoteSeatState(
      index: (json['index'] as num).toInt(),
      userId: json['userId'] as String?,
      userName: json['userName'] as String?,
      isLocked: json['isLocked'] as bool? ?? false,
      isMuted: json['isMuted'] as bool? ?? false,
    );
  }

  /// Position (0 = hôte).
  final int index;

  /// Occupant (`null` = vide).
  final String? userId;

  /// Pseudo de l'occupant.
  final String? userName;

  /// Verrouillé par l'hôte.
  final bool isLocked;

  /// Micro coupé.
  final bool isMuted;
}
