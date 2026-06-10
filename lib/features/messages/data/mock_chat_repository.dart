import 'dart:async';

import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **mock** de [ChatRepository] (mode démo permanent).
///
/// La « vie » de la maquette : après chaque envoi, l'interlocuteur répond
/// ~1,6 s plus tard via le flux [incoming] — exactement le canal qu'emprunte
/// le vrai push WebSocket en mode API.
class MockChatRepository implements ChatRepository {
  /// Crée le repository mock.
  MockChatRepository();

  final _events = StreamController<ChatEvent>.broadcast();
  var _nextId = 5000;

  static const _replies = <String>[
    'تمام 👌',
    'هههه 😂',
    'أكيد، متى ما تبغى',
    'تعال الغرفة الحين 🔥',
    'و الله فكرة حلوة ✨',
    '🌹🌹',
  ];

  @override
  Future<List<Conversation>> fetchConversations() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    const previews = <String>[
      'تعال الغرفة بسرعة 🔥',
      'شكراً على الهدية 🌹',
      'صوتك كان رائعاً اليوم',
      'جاهز للودو؟ 🎲',
      'تم! أشوفك الليلة',
      'هههههه 😂😂',
      'وين الغيبة يا رجل؟',
    ];
    return [
      for (var i = 0; i < previews.length; i++)
        Conversation(
          id: 'c$i',
          peer: MockUsers.all[(i * 2 + 1) % MockUsers.all.length],
          lastMessage: previews[i],
          timeLabel: const ['الآن', 'منذ ٣ د', 'منذ ساعة', 'أمس'][i % 4],
          unreadCount: i < 2 ? 2 + i : 0,
          isPinned: i == 0,
          isOnline: i.isEven,
        ),
    ];
  }

  @override
  Future<List<DmMessage>> fetchMessages(String conversationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final now = DateTime.now();
    // Horodatages réalistes : hier (séparateur de jour) puis aujourd'hui.
    final yesterday = now.subtract(const Duration(days: 1));
    return [
      DmMessage(
        id: 0,
        fromMe: false,
        type: DmType.text,
        text: 'أهلاً! كيف حالك؟ 😊',
        createdAt: yesterday.subtract(const Duration(minutes: 6)),
      ),
      DmMessage(
        id: 1,
        fromMe: true,
        type: DmType.text,
        text: 'الحمد لله، كل شيء تمام 🙌',
        createdAt: yesterday.subtract(const Duration(minutes: 5)),
      ),
      DmMessage(
        id: 2,
        fromMe: false,
        type: DmType.voice,
        text: '',
        voiceSeconds: 12,
        createdAt: now.subtract(const Duration(minutes: 14)),
      ),
      DmMessage(
        id: 3,
        fromMe: true,
        type: DmType.gift,
        text: 'هدية لك',
        giftEmoji: '🌹',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      DmMessage(
        id: 4,
        fromMe: false,
        type: DmType.text,
        text: 'تسلم يا غالي 🌹 تعال الغرفة الليلة',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
    ];
  }

  @override
  Future<void> send(String conversationId, DmMessage message) async {
    // Réponse simulée de l'interlocuteur, livrée par le flux entrant.
    Timer(const Duration(milliseconds: 1600), () {
      if (_events.isClosed) return;
      _events.add(
        (
          conversationId: conversationId,
          message: DmMessage(
            id: _nextId++,
            fromMe: false,
            type: DmType.text,
            text: _replies[_nextId % _replies.length],
            createdAt: DateTime.now(),
          ),
        ),
      );
    });
  }

  @override
  Stream<ChatEvent> incoming() => _events.stream;

  @override
  Stream<PresenceEvent> presence() => const Stream.empty();

  @override
  Stream<RoomSeatsEvent> roomSeats() => const Stream.empty();

  @override
  Stream<RoomGiftEvent> roomGifts() => const Stream.empty();
}
