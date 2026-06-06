import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';
part 'chat_message.g.dart';

/// Nature d'un message du chat de salon.
enum ChatMessageType {
  /// Message texte d'un participant.
  text,

  /// Message système (rejoint le salon, a suivi l'hôte…).
  system,

  /// Message de cadeau (« فلان أرسل 🌹 ×10 »).
  gift,
}

/// Message du flux de chat d'un salon.
@freezed
abstract class ChatMessage with _$ChatMessage {
  /// Crée un message.
  const factory ChatMessage({
    /// Identifiant unique (ordre d'arrivée).
    required int id,

    /// Nature du message.
    required ChatMessageType type,

    /// Texte principal (contenu, ou phrase système).
    required String text,

    /// Pseudo de l'émetteur (`null` pour les messages système).
    String? senderName,

    /// Palier VIP de l'émetteur (badge devant le pseudo).
    int? vipLevel,

    /// Emoji du cadeau (messages de type [ChatMessageType.gift]).
    String? giftEmoji,

    /// Quantité du cadeau.
    int? giftQty,
  }) = _ChatMessage;

  /// Désérialise depuis JSON.
  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
}
