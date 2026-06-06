import 'package:azure_chat/features/messages/domain/conversation.dart';

/// Message entrant temps réel : (conversation, message).
typedef ChatEvent = ({String conversationId, DmMessage message});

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
}
