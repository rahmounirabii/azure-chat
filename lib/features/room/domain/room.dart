import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'room.freezed.dart';
part 'room.g.dart';

/// Catégorie d'un salon (filtres de l'accueil, tags).
enum RoomCategory {
  /// Salon entre amis (défaut).
  friends,

  /// Salon fête / animation.
  party,

  /// Salon musique / chant.
  music,

  /// Salon mini-jeux.
  games,
}

/// Tier de prestige d'un salon — détermine la richesse du cadre orné de sa
/// carte (cf. captures : bronze → argent → or → diamant/joaillerie).
enum RoomTier {
  /// Sans cadre particulier.
  none,

  /// Cadre bronze.
  bronze,

  /// Cadre argent.
  silver,

  /// Cadre or.
  gold,

  /// Cadre diamant (joaillerie).
  diamond,
}

/// Salon audio (entité de domaine — cf. `docs/DATA_MODEL.md`).
@freezed
abstract class Room with _$Room {
  /// Crée un salon.
  const factory Room({
    /// Identifiant unique (affiché comme « ID » sur les cartes).
    required String id,

    /// Nom du salon (arabe le plus souvent).
    required String name,

    /// URL de couverture (repli gradient hors-ligne).
    required String coverUrl,

    /// Identifiant du propriétaire.
    required String ownerId,

    /// Code pays ISO (ex. `SA`).
    required String countryCode,

    /// Emoji drapeau (ex. `🇸🇦`).
    required String countryFlag,

    /// Tags affichés (agence, événement…).
    @Default(<String>[]) List<String> tags,

    /// Catégorie (filtres).
    @Default(RoomCategory.friends) RoomCategory category,

    /// Rang au classement (1/2/3) ou `null`.
    int? rankBadge,

    /// Tier de prestige (cadre orné).
    @Default(RoomTier.none) RoomTier tier,

    /// Nombre de participants présents.
    @Default(0) int participantCount,

    /// Premiers auditeurs (pile d'avatars).
    @Default(<MiniUser>[]) List<MiniUser> topListeners,

    /// Vrai si le salon est verrouillé (mot de passe).
    @Default(false) bool isLocked,
  }) = _Room;

  /// Désérialise depuis JSON (préparation au câblage réel).
  factory Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);
}
