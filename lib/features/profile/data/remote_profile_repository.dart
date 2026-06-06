import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/profile/data/mock_profile_repository.dart';
import 'package:azure_chat/features/profile/domain/profile_repository.dart';
import 'package:azure_chat/features/profile/domain/user_profile.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Implémentation **réelle** de [ProfileRepository] : les valeurs qui se
/// gagnent — **niveau de richesse, niveau de charme, mur de cadeaux** —
/// viennent des agrégats du grand livre (`/profiles/...`), jamais du
/// client. Le cosmétique (bio, médailles, fans…) reste servi par la
/// maquette tant que ses systèmes (suivi, événements) ne sont pas câblés —
/// hybride honnête, documenté.
class RemoteProfileRepository implements ProfileRepository {
  /// Crée le repository réel.
  RemoteProfileRepository(this._client);

  final ApiClient _client;
  final _base = const MockProfileRepository();

  Future<UserProfile> _merge(UserProfile base, String path) async {
    final json = await _client.getJson(path);
    return base.copyWith(
      wealthLevel: (json['wealthLevel'] as num).toInt(),
      charmLevel: (json['charmLevel'] as num).toInt(),
      giftWall: [
        for (final item
            in (json['giftWall'] as List<dynamic>)
                .cast<Map<String, dynamic>>())
          GiftWallEntry(
            emoji: item['emoji'] as String,
            count: (item['count'] as num).toInt(),
          ),
      ],
    );
  }

  @override
  Future<UserProfile> fetchMyProfile() async {
    return _merge(await _base.fetchMyProfile(), '/profiles/me');
  }

  @override
  Future<UserProfile> fetchUserProfile(MiniUser user) async {
    return _merge(
      await _base.fetchUserProfile(user),
      '/profiles/${user.id}',
    );
  }
}
