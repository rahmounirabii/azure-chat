import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Conversations (épinglées d'abord, mock).
final conversationsProvider = FutureProvider<List<Conversation>>((ref) {
  return ref.watch(chatRepositoryProvider).fetchConversations();
});

/// Messages d'une conversation, avec **réponse automatique simulée** : après
/// mon message, l'interlocuteur répond ~1,6 s plus tard (la maquette vit).
class DmNotifier extends Notifier<Map<String, List<DmMessage>>> {
  var _nextId = 1000;
  final _timers = <Timer>[];

  static const _replies = <String>[
    'تمام 👌',
    'هههه 😂',
    'أكيد، متى ما تبغى',
    'تعال الغرفة الحين 🔥',
    'و الله فكرة حلوة ✨',
    '🌹🌹',
  ];

  @override
  Map<String, List<DmMessage>> build() {
    ref.onDispose(() {
      for (final t in _timers) {
        t.cancel();
      }
    });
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
    state = {
      ...state,
      conversationId: [...current, message],
    };
  }

  /// Envoie un message (texte/vocal/image/cadeau) et programme la réponse.
  void send(
    String conversationId, {
    required DmType type,
    String text = '',
    String? giftEmoji,
    int? voiceSeconds,
    String? imageUrl,
  }) {
    _append(
      conversationId,
      DmMessage(
        id: _nextId++,
        fromMe: true,
        type: type,
        text: text,
        giftEmoji: giftEmoji,
        voiceSeconds: voiceSeconds,
        imageUrl: imageUrl,
      ),
    );
    // Réponse simulée de l'interlocuteur.
    final timer = Timer(const Duration(milliseconds: 1600), () {
      _append(
        conversationId,
        DmMessage(
          id: _nextId++,
          fromMe: false,
          type: DmType.text,
          text: _replies[_nextId % _replies.length],
        ),
      );
    });
    _timers.add(timer);
  }
}

/// Messages par conversation.
final dmProvider =
    NotifierProvider<DmNotifier, Map<String, List<DmMessage>>>(
  DmNotifier.new,
);
