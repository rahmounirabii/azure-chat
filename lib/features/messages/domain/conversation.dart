import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation.freezed.dart';
part 'conversation.g.dart';

/// Conversation privée (liste D8-39).
@freezed
abstract class Conversation with _$Conversation {
  /// Crée une conversation.
  const factory Conversation({
    /// Identifiant unique.
    required String id,

    /// Interlocuteur.
    required MiniUser peer,

    /// Dernier message (aperçu).
    required String lastMessage,

    /// Libellé temporel mock.
    required String timeLabel,

    /// Messages non lus.
    @Default(0) int unreadCount,

    /// Épinglée en haut.
    @Default(false) bool isPinned,

    /// Interlocuteur en ligne.
    @Default(false) bool isOnline,
  }) = _Conversation;

  /// Désérialise depuis JSON.
  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);
}

/// Nature d'un message privé.
enum DmType {
  /// Texte simple.
  text,

  /// Message vocal (mock : durée affichée).
  voice,

  /// Image.
  image,

  /// Cadeau.
  gift,
}

/// Message d'une conversation privée (D8-40).
@freezed
abstract class DmMessage with _$DmMessage {
  /// Crée un message.
  const factory DmMessage({
    /// Identifiant croissant.
    required int id,

    /// Envoyé par moi (vrai) ou l'interlocuteur (faux).
    required bool fromMe,

    /// Nature.
    required DmType type,

    /// Contenu texte (ou légende).
    required String text,

    /// Emoji du cadeau (type gift).
    String? giftEmoji,

    /// Durée du vocal en secondes (type voice).
    int? voiceSeconds,

    /// URL du fichier audio (type voice) — `null` en démo mock.
    String? voiceUrl,

    /// URL d'image (type image).
    String? imageUrl,

    /// Horodatage d'envoi (UTC). `null` en mock ancien → pas de date.
    DateTime? createdAt,
  }) = _DmMessage;

  /// Désérialise depuis JSON.
  factory DmMessage.fromJson(Map<String, dynamic> json) =>
      _$DmMessageFromJson(json);
}
