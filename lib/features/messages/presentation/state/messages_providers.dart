import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Conversations (épinglées d'abord).
final conversationsProvider = FutureProvider<List<Conversation>>((ref) {
  return ref.watch(chatRepositoryProvider).fetchConversations();
});

/// Messages par conversation.
///
/// Envoi **optimiste** (la bulle apparaît immédiatement) puis remis au
/// repository ; les messages de l'interlocuteur arrivent par le flux
/// `incoming()` — réponse simulée en démo, **push WebSocket** en mode API.
class DmNotifier extends Notifier<Map<String, List<DmMessage>>> {
  var _nextLocalId = 1000;

  @override
  Map<String, List<DmMessage>> build() {
    final subscription = ref
        .watch(chatRepositoryProvider)
        .incoming()
        .listen((event) => _append(event.conversationId, event.message));
    ref.onDispose(subscription.cancel);
    return {};
  }

  /// Charge l'historique initial si absent.
  Future<void> ensureLoaded(String conversationId) async {
    if (state.containsKey(conversationId)) return;
    final history = await ref
        .read(chatRepositoryProvider)
        .fetchMessages(conversationId);
    state = {...state, conversationId: history};
  }

  void _append(String conversationId, DmMessage message) {
    final current = state[conversationId] ?? const <DmMessage>[];
    // Garde anti-doublon (un push peut répéter un message déjà affiché).
    if (current.any((m) => m.id == message.id)) return;
    state = {
      ...state,
      conversationId: [...current, message],
    };
  }

  /// Envoie un message (texte/vocal/image/cadeau).
  void send(
    String conversationId, {
    required DmType type,
    String text = '',
    String? giftEmoji,
    int? voiceSeconds,
    String? imageUrl,
  }) {
    final message = DmMessage(
      id: _nextLocalId++,
      fromMe: true,
      type: type,
      text: text,
      giftEmoji: giftEmoji,
      voiceSeconds: voiceSeconds,
      imageUrl: imageUrl,
    );
    _append(conversationId, message);
    unawaited(
      ref.read(chatRepositoryProvider).send(conversationId, message),
    );
  }
}

/// Messages par conversation.
final dmProvider =
    NotifierProvider<DmNotifier, Map<String, List<DmMessage>>>(
  DmNotifier.new,
);
