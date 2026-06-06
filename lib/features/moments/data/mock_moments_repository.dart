import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:azure_chat/features/moments/domain/moments_repository.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Implémentation **mock** de [MomentsRepository] (phase maquette).
class MockMomentsRepository implements MomentsRepository {
  /// Crée le repository mock.
  const MockMomentsRepository();

  static const _texts = <String>[
    'سهرة البارحة كانت أسطورية 🔥 شكراً لكل من حضر 🌹',
    'من قال إن الليل طويل؟ تعالوا غرفتي ونسهر سوا 🌙✨',
    'وصلت المستوى ٣٠ في الثروة 💰 الحمد لله',
    'أجمل هدية وصلتني اليوم 🏎️ شكراً يا غالي 😍',
    'مين جاهز للودو الليلة؟ 🎲 التحدي مفتوح',
    'صباح الخير من الرياض ☕ يومكم سعيد',
    'CP الأسبوع 💞 أنا وتوأم روحي في الصدارة',
    'جربوا الغرفة الجديدة — ثيم رمضان خرافي 🌙',
  ];

  @override
  Future<List<Moment>> fetchFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return [
      for (var i = 0; i < _texts.length; i++)
        Moment(
          id: 'm$i',
          author: MockUsers.all[(i * 3) % MockUsers.all.length],
          text: _texts[i],
          timeLabel: const ['الآن', 'منذ ٥ د', 'منذ ساعة', 'أمس'][i % 4],
          imageUrl: i.isEven
              ? 'https://picsum.photos/seed/azmoment$i/600/360'
              : null,
          likesCount: 12 + i * 37,
          commentsCount: 2 + i * 3,
        ),
    ];
  }

  @override
  Future<Moment> publish({
    required String text,
    bool withImage = false,
  }) async {
    // Mode démo : le moment est construit localement.
    final id = 'mine${text.hashCode.abs()}';
    return Moment(
      id: id,
      author: const MiniUser(id: 'me', name: 'أنا', initials: 'أ'),
      text: text.trim(),
      timeLabel: 'الآن',
      imageUrl:
          withImage ? 'https://picsum.photos/seed/az$id/600/360' : null,
    );
  }

  @override
  Future<void> toggleLike(String momentId) async {}

  @override
  Future<void> addComment(String momentId, String text) async {}

  @override
  Future<List<MomentComment>> fetchComments(String momentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    const comments = <String>[
      'ما شاء الله 😍',
      'أسطورة بمعنى الكلمة 🔥',
      'تستاهل كل خير 🌹',
      'متى الجولة الجاية؟ 😄',
    ];
    return [
      for (var i = 0; i < comments.length; i++)
        MomentComment(
          author: MockUsers.all[(momentId.hashCode + i * 5).abs() %
              MockUsers.all.length],
          text: comments[i],
          timeLabel: 'منذ ${i + 1} د',
        ),
    ];
  }
}
