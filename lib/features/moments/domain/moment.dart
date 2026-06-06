import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'moment.freezed.dart';
part 'moment.g.dart';

/// Publication du fil Moments (لحظات) — cf. `docs/DATA_MODEL.md`.
@freezed
abstract class Moment with _$Moment {
  /// Crée un moment.
  const factory Moment({
    /// Identifiant unique.
    required String id,

    /// Auteur.
    required MiniUser author,

    /// Texte de la publication.
    required String text,

    /// Libellé temporel mock (« منذ ساعة »).
    required String timeLabel,

    /// Image optionnelle.
    String? imageUrl,

    /// Nombre de likes.
    @Default(0) int likesCount,

    /// Nombre de commentaires.
    @Default(0) int commentsCount,

    /// Vrai si j'ai liké.
    @Default(false) bool likedByMe,
  }) = _Moment;

  /// Désérialise depuis JSON.
  factory Moment.fromJson(Map<String, dynamic> json) =>
      _$MomentFromJson(json);
}

/// Commentaire d'un moment.
@freezed
abstract class MomentComment with _$MomentComment {
  /// Crée un commentaire.
  const factory MomentComment({
    /// Auteur.
    required MiniUser author,

    /// Texte.
    required String text,

    /// Libellé temporel mock.
    required String timeLabel,
  }) = _MomentComment;

  /// Désérialise depuis JSON.
  factory MomentComment.fromJson(Map<String, dynamic> json) =>
      _$MomentCommentFromJson(json);
}
