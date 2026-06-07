import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/room/domain/seat.dart';

/// Message entrant temps réel : (conversation, message).
typedef ChatEvent = ({String conversationId, DmMessage message});

/// Changement de présence d'un utilisateur (8.2b).
typedef PresenceEvent = ({String userId, bool online});

/// Snapshot des sièges d'un salon (8.2c — sièges autoritaires).
typedef RoomSeatsEvent = ({String roomId, List<RemoteSeatState> seats});

/// Cadeau diffusé à la salle (8.4 — docs/GIFTS_SYSTEM.md §4). Émis par
/// le **serveur** après le débit du grand livre — jamais par un client.
typedef RoomGiftEvent = ({
  String roomId,
  String fromUserId,
  String fromName,
  String toUserId,
  String giftId,
  String giftName,
  String emoji,
  int priceCoins,
  int qty,
  int comboCount,
});

/// Messagerie privée — **interface** dont dépend l'UI.
///
/// Symétrie mock/réel : `send` transmet mon message, `incoming` est le flux
/// des messages de l'interlocuteur — réponse simulée en démo, **push
/// WebSocket (Azure Web PubSub)** en mode API. L'UI ne voit aucune
/// différence.
abstract interface class ChatRepository {
  /// Conversations (épinglées d'abord).
  Future<List<Conversation>> fetchConversations();

  /// Historique d'une conversation.
  Future<List<DmMessage>> fetchMessages(String conversationId);

  /// Transmet mon message (persisté côté serveur en mode API).
  Future<void> send(String conversationId, DmMessage message);

  /// Flux des messages entrants (toutes conversations confondues).
  Stream<ChatEvent> incoming();

  /// Flux des changements de présence (en ligne / hors ligne) — poussés
  /// par les événements de connexion Web PubSub en mode API ; silencieux
  /// en démo (les pastilles mock restent statiques).
  Stream<PresenceEvent> presence();

  /// Flux des snapshots de sièges (groupes `room_<id>` Web PubSub) —
  /// la connexion temps réel de l'app est unique et vit ici ; silencieux
  /// en démo (la simulation locale fait foi).
  Stream<RoomSeatsEvent> roomSeats();

  /// Flux des cadeaux du salon (frame `gift` du serveur) — toute la
  /// salle rejoue le même événement ; silencieux en démo (l'animation
  /// locale de l'envoyeur fait le spectacle).
  Stream<RoomGiftEvent> roomGifts();
}
