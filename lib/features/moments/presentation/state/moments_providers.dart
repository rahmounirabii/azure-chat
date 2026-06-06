import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fil Moments : chargement + like + publication (mock, en mémoire).
class MomentsFeedNotifier extends AsyncNotifier<List<Moment>> {
  var _nextId = 100;

  @override
  Future<List<Moment>> build() =>
      ref.watch(momentsRepositoryProvider).fetchFeed();

  /// Like / unlike un moment.
  void toggleLike(String momentId) {
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData([
      for (final m in feed)
        if (m.id == momentId)
          m.copyWith(
            likedByMe: !m.likedByMe,
            likesCount: m.likesCount + (m.likedByMe ? -1 : 1),
          )
        else
          m,
    ]);
  }

  /// Publie un nouveau moment (en tête du fil).
  void publish({required String text, bool withImage = false}) {
    final feed = state.value;
    if (feed == null || text.trim().isEmpty) return;
    final id = _nextId++;
    state = AsyncData([
      Moment(
        id: 'mine$id',
        author: const MiniUser(id: 'me', name: 'أنا', initials: 'أ'),
        text: text.trim(),
        timeLabel: 'الآن',
        imageUrl: withImage
            ? 'https://picsum.photos/seed/azmine$id/600/360'
            : null,
      ),
      ...feed,
    ]);
  }

  /// Incrémente le compteur de commentaires (après ajout).
  void bumpComments(String momentId) {
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData([
      for (final m in feed)
        if (m.id == momentId)
          m.copyWith(commentsCount: m.commentsCount + 1)
        else
          m,
    ]);
  }
}

/// Fil Moments.
final momentsFeedProvider =
    AsyncNotifierProvider<MomentsFeedNotifier, List<Moment>>(
  MomentsFeedNotifier.new,
);
