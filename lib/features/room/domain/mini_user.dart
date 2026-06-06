import 'package:freezed_annotation/freezed_annotation.dart';

part 'mini_user.freezed.dart';
part 'mini_user.g.dart';

/// Représentation minimale d'un utilisateur (piles d'avatars, podiums,
/// listes d'auditeurs) — le profil complet viendra avec la feature profile.
@freezed
abstract class MiniUser with _$MiniUser {
  /// Crée un mini-utilisateur.
  const factory MiniUser({
    /// Identifiant unique.
    required String id,

    /// Pseudo affiché.
    required String name,

    /// Initiales de repli pour l'avatar (1-2 caractères).
    required String initials,

    /// URL d'avatar optionnelle (repli sur [initials] hors-ligne).
    String? avatarUrl,
  }) = _MiniUser;

  /// Désérialise depuis JSON (préparation au câblage réel).
  factory MiniUser.fromJson(Map<String, dynamic> json) =>
      _$MiniUserFromJson(json);
}
