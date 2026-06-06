import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/profile/domain/user_profile.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mon profil — chargé une fois puis modifiable localement (édition,
/// invitation CP). Le câblage réel synchronisera avec le backend.
class MyProfileNotifier extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() =>
      ref.watch(profileRepositoryProvider).fetchMyProfile();

  /// Applique l'édition du profil.
  void edit({
    String? name,
    String? bio,
    bool? isMale,
    String? countryFlag,
  }) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        name: name ?? current.name,
        bio: bio ?? current.bio,
        isMale: isMale ?? current.isMale,
        countryFlag: countryFlag ?? current.countryFlag,
      ),
    );
  }

  /// Noue la relation CP avec [partner] 💞.
  void setCpPartner(MiniUser partner) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(cpPartner: partner, cpLevel: 1));
  }
}

/// Mon profil.
final myProfileProvider =
    AsyncNotifierProvider<MyProfileNotifier, UserProfile>(
  MyProfileNotifier.new,
);

/// Profil d'un autre utilisateur (généré en mock).
// ignore: specify_nonobvious_property_types — type interne de Riverpod.
final otherProfileProvider =
    FutureProvider.family<UserProfile, MiniUser>((ref, user) {
  return ref.watch(profileRepositoryProvider).fetchUserProfile(user);
});

/// Ids des utilisateurs que je suis (bouton suivre des profils).
class FollowedUsersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  /// Suit / ne suit plus [userId].
  void toggle(String userId) {
    state = state.contains(userId)
        ? ({...state}..remove(userId))
        : {...state, userId};
  }
}

/// Utilisateurs suivis.
final followedUsersProvider =
    NotifierProvider<FollowedUsersNotifier, Set<String>>(
  FollowedUsersNotifier.new,
);
