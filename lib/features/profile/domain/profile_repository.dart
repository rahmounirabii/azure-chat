import 'package:azure_chat/features/profile/domain/user_profile.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Profils — **interface** dont dépend l'UI.
abstract interface class ProfileRepository {
  /// Mon profil.
  Future<UserProfile> fetchMyProfile();

  /// Profil d'un autre utilisateur (généré depuis sa carte minimale en
  /// maquette ; appel API au câblage).
  Future<UserProfile> fetchUserProfile(MiniUser user);
}
