import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fil Moments : chargement + like + publication (mock, en mémoire).
class MomentsFeedNotifier extends AsyncNotifier<List<Moment>> {
  @override
  Future<List<Moment>> build() =>
      ref.watch(momentsRepositoryProvider).fetchFeed();

  /// Like / unlike : optimiste localement, persisté côté serveur.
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
    unawaited(ref.read(momentsRepositoryProvider).toggleLike(momentId));
  }

  /// Publie un moment (serveur en mode API, local en démo) puis l'insère
  /// en tête du fil.
  Future<void> publish({required String text, bool withImage = false}) async {
    final feed = state.value;
    if (feed == null || text.trim().isEmpty) return;
    final moment = await ref
        .read(momentsRepositoryProvider)
        .publish(text: text, withImage: withImage);
    state = AsyncData([moment, ...?state.value]);
  }

  /// Ajoute un commentaire (persisté en mode API) et bump le compteur.
  void comment(String momentId, String text) {
    unawaited(
      ref.read(momentsRepositoryProvider).addComment(momentId, text),
    );
    bumpComments(momentId);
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
