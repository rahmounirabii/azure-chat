import 'package:azure_chat/features/messages/domain/conversation.dart';

/// Messagerie privée — **interface** dont dépend l'UI.
abstract interface class ChatRepository {
  /// Conversations (épinglées d'abord).
  Future<List<Conversation>> fetchConversations();

  /// Historique d'une conversation.
  Future<List<DmMessage>> fetchMessages(String conversationId);
}
