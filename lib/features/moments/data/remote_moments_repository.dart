import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/core/utils/relative_time.dart';
import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:azure_chat/features/moments/domain/moments_repository.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **réelle** de [MomentsRepository] : fil persisté sur
/// l'API backend (Azure SQL). Activée par `--dart-define=API_BASE_URL=…` ;
/// le mock reste le mode démo.
class RemoteMomentsRepository implements MomentsRepository {
  /// Crée le repository réel.
  RemoteMomentsRepository(this._client);

  final ApiClient _client;

  MiniUser _author(String id, String name) {
    // Cohérence visuelle : les auteurs seedés (u1…) gardent leur avatar
    // du vivier mock ; les autres ont des initiales colorées.
    final known = MockUsers.all.where((u) => u.id == id);
    return MiniUser(
      id: id,
      name: name,
      initials: name.isEmpty ? '؟' : name.substring(0, 1),
      avatarUrl: known.isEmpty ? null : known.first.avatarUrl,
    );
  }

  Moment _moment(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] as String,
      author: _author(
        json['authorId'] as String,
        json['authorName'] as String,
      ),
      text: json['text'] as String,
      timeLabel:
          relativeTimeLabel(DateTime.parse(json['createdAt'] as String)),
      imageUrl: json['imageUrl'] as String?,
      likesCount: (json['likesCount'] as num).toInt(),
      commentsCount: (json['commentsCount'] as num).toInt(),
      likedByMe: json['likedByMe'] as bool,
    );
  }

  @override
  Future<List<Moment>> fetchFeed() async {
    final json = await _client.getList('/moments');
    return [
      for (final item in json) _moment(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<MomentComment>> fetchComments(String momentId) async {
    final json = await _client.getList('/moments/$momentId/comments');
    return [
      for (final item in json.cast<Map<String, dynamic>>())
        MomentComment(
          author: _author(
            item['authorId'] as String,
            item['authorName'] as String,
          ),
          text: item['text'] as String,
          timeLabel: relativeTimeLabel(
            DateTime.parse(item['createdAt'] as String),
          ),
        ),
    ];
  }

  @override
  Future<Moment> publish({
    required String text,
    bool withImage = false,
  }) async {
    final (status, json) = await _client.postJson('/moments', {
      'text': text,
      'userName': 'أنا',
      'withImage': withImage,
    });
    if (status != 200 && status != 201) {
      throw StateError('moments → HTTP $status : ${json['message']}');
    }
    return _moment(json);
  }

  @override
  Future<void> toggleLike(String momentId) async {
    await _client.postJson('/moments/$momentId/like', const {});
  }

  @override
  Future<void> addComment(String momentId, String text) async {
    await _client.postJson('/moments/$momentId/comments', {
      'text': text,
      'userName': 'أنا',
    });
  }
}
