import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Conversations (épinglées d'abord).
final conversationsProvider = FutureProvider<List<Conversation>>((ref) {
  return ref.watch(chatRepositoryProvider).fetchConversations();
});

/// Présence vivante (8.2b) : surcouche temps réel des pastilles « en
/// ligne » — alimentée par les événements de connexion Web PubSub en mode
/// API, vide en démo (les valeurs des conversations font foi).
class PresenceNotifier extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() {
    final subscription = ref
        .watch(chatRepositoryProvider)
        .presence()
        .listen((event) {
      state = {...state, event.userId: event.online};
    });
    ref.onDispose(subscription.cancel);
    return {};
  }
}

/// Présence par utilisateur (`null` = pas d'info temps réel → valeur de
/// la conversation).
final presenceProvider = NotifierProvider<PresenceNotifier, Map<String, bool>>(
  PresenceNotifier.new,
);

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
    String? voiceUrl,
    String? imageUrl,
  }) {
    final message = DmMessage(
      id: _nextLocalId++,
      fromMe: true,
      type: type,
      text: text,
      giftEmoji: giftEmoji,
      voiceSeconds: voiceSeconds,
      voiceUrl: voiceUrl,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    _append(conversationId, message);
    unawaited(
      ref
          .read(chatRepositoryProvider)
          .send(conversationId, message)
          .catchError((Object error) {
        // Modération serveur (9.2) : message refusé → on le retire et
        // l'écran affiche l'avertissement (l10n.contentBlocked).
        if ('$error'.contains('422')) {
          final s = state;
          state = {
            ...s,
            conversationId: [
              for (final m in s[conversationId] ?? <DmMessage>[])
                if (m.id != message.id) m,
            ],
          };
          ref.read(dmModerationTickProvider.notifier).bump();
        }
      }),
    );
  }
}

/// Compteur d'envois refusés par la modération.
class DmModerationTick extends Notifier<int> {
  @override
  int build() => 0;

  /// Incrémente (un refus de plus).
  void bump() => state++;
}

/// Compteur d'envois refusés par la modération — les écrans l'écoutent
/// pour afficher l'avertissement (le message a déjà été retiré du fil).
final dmModerationTickProvider =
    NotifierProvider<DmModerationTick, int>(DmModerationTick.new);

/// Messages par conversation.
final dmProvider =
    NotifierProvider<DmNotifier, Map<String, List<DmMessage>>>(
  DmNotifier.new,
);
