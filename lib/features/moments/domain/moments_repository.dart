import 'package:azure_chat/features/moments/domain/moment.dart';

/// Fil Moments — **interface** dont dépend l'UI.
abstract interface class MomentsRepository {
  /// Fil de publications.
  Future<List<Moment>> fetchFeed();

  /// Commentaires d'un moment.
  Future<List<MomentComment>> fetchComments(String momentId);

  /// Publie un moment et renvoie sa version canonique (id serveur…).
  Future<Moment> publish({required String text, bool withImage = false});

  /// Like/unlike (idempotent côté serveur ; no-op en mock).
  Future<void> toggleLike(String momentId);

  /// Ajoute un commentaire (persisté côté serveur ; no-op en mock).
  Future<void> addComment(String momentId, String text);
}
