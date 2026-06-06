import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **mock** de [ChatRepository] (phase maquette).
class MockChatRepository implements ChatRepository {
  /// Crée le repository mock.
  const MockChatRepository();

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
    return const [
      DmMessage(
        id: 0,
        fromMe: false,
        type: DmType.text,
        text: 'أهلاً! كيف حالك؟ 😊',
      ),
      DmMessage(
        id: 1,
        fromMe: true,
        type: DmType.text,
        text: 'الحمد لله، كل شيء تمام 🙌',
      ),
      DmMessage(
        id: 2,
        fromMe: false,
        type: DmType.voice,
        text: '',
        voiceSeconds: 12,
      ),
      DmMessage(
        id: 3,
        fromMe: true,
        type: DmType.gift,
        text: 'هدية لك',
        giftEmoji: '🌹',
      ),
      DmMessage(
        id: 4,
        fromMe: false,
        type: DmType.text,
        text: 'تسلم يا غالي 🌹 تعال الغرفة الليلة',
      ),
    ];
  }
}
