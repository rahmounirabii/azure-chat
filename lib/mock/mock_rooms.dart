import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Salons fictifs réalistes — assez variés (pays, tiers, tags, tailles) pour
/// que l'accueil paraisse vivant, fidèle aux captures de référence.
abstract final class MockRooms {
  static const _countries = <(String, String)>[
    ('SA', '🇸🇦'),
    ('EG', '🇪🇬'),
    ('MA', '🇲🇦'),
    ('KW', '🇰🇼'),
    ('AE', '🇦🇪'),
    ('SY', '🇸🇾'),
    ('LB', '🇱🇧'),
    ('IQ', '🇮🇶'),
    ('DZ', '🇩🇿'),
    ('JO', '🇯🇴'),
  ];

  static const _names = <String>[
    'وكالة الاصدقاء F₁₆',
    'قصر الملوك 👑',
    'نجوم الخليج 💎',
    'ليالي الشام',
    'همس الليل',
    'صالون السهرة ⭐',
    'عصافير الحب TAG',
    'فوق مستواك الاستثنائي',
    '☆CATS كات☆',
    'الورد الجوري 🌹',
    'سهرة الطرب',
    'ديوانية أهل الكويت',
    'صوت المغرب',
    'بنت النيل',
    'مجلس الرياض',
    'أمواج البحر',
    'ليالي بغداد',
    'الياسمين الأبيض',
    'شباب الحارة',
    'قمر الزمان 🌙',
    'الصقور الذهبية',
    'روح الأردن',
    'مملكة الفرح',
    'نسيم الجزائر',
  ];

  static const _tagSets = <List<String>>[
    ['TAG'],
    ['MAX'],
    ['Week Top ⭐'],
    ['وكالة'],
    ['VIP'],
    [],
  ];

  /// Catalogue complet des salons fictifs (stable d'un lancement à l'autre).
  static final List<Room> all = [
    for (var i = 0; i < _names.length; i++) _buildRoom(i),
  ];

  static Room _buildRoom(int i) {
    final country = _countries[i % _countries.length];
    // Répartition des tiers : la rareté augmente avec le prestige.
    final tier = switch (i % 8) {
      0 => RoomTier.diamond,
      1 || 2 => RoomTier.gold,
      3 || 4 => RoomTier.silver,
      5 => RoomTier.bronze,
      _ => RoomTier.none,
    };
    final category = RoomCategory.values[i % RoomCategory.values.length];
    final participants = switch (tier) {
      RoomTier.diamond => 800 + i * 37,
      RoomTier.gold => 300 + i * 21,
      RoomTier.silver => 80 + i * 9,
      _ => 5 + i * 3,
    };

    return Room(
      id: '${66400 + i * 7}',
      name: _names[i],
      coverUrl: 'https://picsum.photos/seed/azroom$i/400/400',
      ownerId: MockUsers.all[i % MockUsers.all.length].id,
      countryCode: country.$1,
      countryFlag: country.$2,
      tags: _tagSets[i % _tagSets.length],
      category: category,
      rankBadge: i < 3 ? i + 1 : null,
      tier: tier,
      participantCount: participants,
      topListeners: MockUsers.pick(i, 3 + (i % 3)),
      isLocked: i % 11 == 5,
    );
  }
}
