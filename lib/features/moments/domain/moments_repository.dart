import 'package:azure_chat/features/moments/domain/moment.dart';

/// Fil Moments — **interface** dont dépend l'UI.
abstract interface class MomentsRepository {
  /// Fil de publications.
  Future<List<Moment>> fetchFeed();

  /// Commentaires d'un moment.
  Future<List<MomentComment>> fetchComments(String momentId);
}
