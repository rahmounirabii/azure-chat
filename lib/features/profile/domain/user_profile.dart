import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Entrée du mur de cadeaux (cadeau reçu × quantité).
@freezed
abstract class GiftWallEntry with _$GiftWallEntry {
  /// Crée une entrée.
  const factory GiftWallEntry({
    /// Emoji du cadeau.
    required String emoji,

    /// Quantité reçue.
    required int count,
  }) = _GiftWallEntry;

  /// Désérialise depuis JSON.
  factory GiftWallEntry.fromJson(Map<String, dynamic> json) =>
      _$GiftWallEntryFromJson(json);
}

/// Médaille / succès (débloquée ou non).
@freezed
abstract class Medal with _$Medal {
  /// Crée une médaille.
  const factory Medal({
    /// Emoji de la médaille.
    required String emoji,

    /// Nom (arabe).
    required String name,

    /// Vrai si débloquée.
    required bool unlocked,
  }) = _Medal;

  /// Désérialise depuis JSON.
  factory Medal.fromJson(Map<String, dynamic> json) => _$MedalFromJson(json);
}

/// Profil utilisateur complet (cf. `docs/DATA_MODEL.md` § User).
@freezed
abstract class UserProfile with _$UserProfile {
  /// Crée un profil.
  const factory UserProfile({
    /// Identifiant affiché (« ID »).
    required String id,

    /// Pseudo.
    required String name,

    /// Initiales de repli.
    required String initials,

    /// Bio courte.
    required String bio,

    /// Drapeau emoji.
    required String countryFlag,

    /// Homme (vrai) / femme (faux).
    required bool isMale,

    /// Âge affiché.
    required int age,

    /// Palier VIP (0 = aucun).
    required int vipLevel,

    /// Niveau de richesse.
    required int wealthLevel,

    /// Niveau de charme.
    required int charmLevel,

    /// Compteurs sociaux.
    required int fansCount,

    /// Suivis.
    required int followingCount,

    /// Amis.
    required int friendsCount,

    /// Visiteurs du profil.
    required int visitorsCount,

    /// URL d'avatar optionnelle.
    String? avatarUrl,

    /// Partenaire CP (`null` = célibataire).
    MiniUser? cpPartner,

    /// Niveau du couple CP.
    @Default(0) int cpLevel,

    /// Mur de cadeaux reçus.
    @Default(<GiftWallEntry>[]) List<GiftWallEntry> giftWall,

    /// Médailles (débloquées ou non).
    @Default(<Medal>[]) List<Medal> medals,
  }) = _UserProfile;

  /// Désérialise depuis JSON.
  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
