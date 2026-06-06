import 'package:azure_chat/features/profile/domain/profile_repository.dart';
import 'package:azure_chat/features/profile/domain/user_profile.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Implémentation **mock** de [ProfileRepository] (phase maquette).
class MockProfileRepository implements ProfileRepository {
  /// Crée le repository mock.
  const MockProfileRepository();

  /// Médailles types du genre (palier de richesse, fidélité, événements…).
  static const medals = <Medal>[
    Medal(emoji: '🏆', name: 'نجم الأسبوع', unlocked: true),
    Medal(emoji: '💎', name: 'ثري معتمد', unlocked: true),
    Medal(emoji: '🎙️', name: 'صوت ذهبي', unlocked: true),
    Medal(emoji: '🔥', name: 'مشهور الموسم', unlocked: true),
    Medal(emoji: '👑', name: 'ملك الهدايا', unlocked: false),
    Medal(emoji: '🦅', name: 'صقر القمة', unlocked: false),
    Medal(emoji: '🌙', name: 'ساهر الليالي', unlocked: true),
    Medal(emoji: '⚔️', name: 'بطل الـ PK', unlocked: false),
    Medal(emoji: '💞', name: 'توأم القلب', unlocked: true),
    Medal(emoji: '🎲', name: 'محترف لودو', unlocked: false),
    Medal(emoji: '🧧', name: 'يد الكرم', unlocked: true),
    Medal(emoji: '🌟', name: 'أسطورة أزور', unlocked: false),
  ];

  static const _giftWall = <GiftWallEntry>[
    GiftWallEntry(emoji: '🌹', count: 1240),
    GiftWallEntry(emoji: '👑', count: 18),
    GiftWallEntry(emoji: '🏎️', count: 5),
    GiftWallEntry(emoji: '💖', count: 320),
    GiftWallEntry(emoji: '🧸', count: 96),
    GiftWallEntry(emoji: '🛥️', count: 2),
  ];

  @override
  Future<UserProfile> fetchMyProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const UserProfile(
      id: '66888',
      name: 'أنا',
      initials: 'أ',
      bio: 'أهلاً بكم في عالمي ✨ أحب السهر والأصدقاء 🌙',
      countryFlag: '🇸🇦',
      isMale: true,
      age: 27,
      vipLevel: 8,
      wealthLevel: 32,
      charmLevel: 24,
      fansCount: 12500,
      followingCount: 320,
      friendsCount: 86,
      visitorsCount: 45200,
      giftWall: _giftWall,
      medals: medals,
    );
  }

  @override
  Future<UserProfile> fetchUserProfile(MiniUser user) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final seed = user.name.hashCode.abs();
    return UserProfile(
      id: '${50000 + seed % 49999}',
      name: user.name,
      initials: user.initials,
      avatarUrl: user.avatarUrl,
      bio: 'مرحباً! تشرفت بزيارتك 🌹',
      countryFlag: const ['🇸🇦', '🇪🇬', '🇲🇦', '🇰🇼', '🇦🇪'][seed % 5],
      isMale: seed.isEven,
      age: 19 + seed % 15,
      vipLevel: seed % 13,
      wealthLevel: 5 + seed % 40,
      charmLevel: 3 + seed % 35,
      fansCount: 100 + seed % 90000,
      followingCount: 50 + seed % 800,
      friendsCount: 10 + seed % 200,
      visitorsCount: 500 + seed % 120000,
      giftWall: _giftWall.take(3 + seed % 4).toList(),
      medals: [
        for (var i = 0; i < medals.length; i++)
          medals[i].copyWith(unlocked: (seed + i) % 3 != 0),
      ],
    );
  }
}
