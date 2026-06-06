import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:azure_chat/features/wallet/domain/shop_repository.dart';

/// Implémentation **mock** de [ShopRepository] (phase maquette).
class MockShopRepository implements ShopRepository {
  /// Crée le repository mock.
  const MockShopRepository();

  static const _shop = <ShopItem>[
    // Cadres d'avatar.
    ShopItem(
      id: 's1',
      name: 'إطار اللهب',
      emoji: '🔥',
      category: ShopCategory.frame,
      priceCoins: 800,
    ),
    ShopItem(
      id: 's2',
      name: 'إطار الملاك',
      emoji: '👼',
      category: ShopCategory.frame,
      priceCoins: 1200,
    ),
    ShopItem(
      id: 's3',
      name: 'إطار التنين',
      emoji: '🐉',
      category: ShopCategory.frame,
      priceCoins: 2500,
    ),
    ShopItem(
      id: 's4',
      name: 'إطار الورد',
      emoji: '🌹',
      category: ShopCategory.frame,
      priceCoins: 500,
    ),
    // Effets d'entrée.
    ShopItem(
      id: 's5',
      name: 'دخول البرق',
      emoji: '⚡',
      category: ShopCategory.entryEffect,
      priceCoins: 1000,
    ),
    ShopItem(
      id: 's6',
      name: 'دخول النجوم',
      emoji: '✨',
      category: ShopCategory.entryEffect,
      priceCoins: 1500,
    ),
    ShopItem(
      id: 's7',
      name: 'دخول الفراشات',
      emoji: '🦋',
      category: ShopCategory.entryEffect,
      priceCoins: 2000,
    ),
    // Véhicules.
    ShopItem(
      id: 's8',
      name: 'سيارة رياضية',
      emoji: '🏎️',
      category: ShopCategory.vehicle,
      priceCoins: 5000,
    ),
    ShopItem(
      id: 's9',
      name: 'يخت ملكي',
      emoji: '🛥️',
      category: ShopCategory.vehicle,
      priceCoins: 8000,
    ),
    ShopItem(
      id: 's10',
      name: 'حصان أصيل',
      emoji: '🏇',
      category: ShopCategory.vehicle,
      priceCoins: 3000,
    ),
    ShopItem(
      id: 's11',
      name: 'صقر ذهبي',
      emoji: '🦅',
      category: ShopCategory.vehicle,
      priceCoins: 6000,
    ),
    // Bulles de chat.
    ShopItem(
      id: 's12',
      name: 'فقاعة ذهبية',
      emoji: '💬',
      category: ShopCategory.chatBubble,
      priceCoins: 600,
    ),
    ShopItem(
      id: 's13',
      name: 'فقاعة القلوب',
      emoji: '💖',
      category: ShopCategory.chatBubble,
      priceCoins: 700,
    ),
    // Thèmes de salon.
    ShopItem(
      id: 's14',
      name: 'ليالي رمضان',
      emoji: '🌙',
      category: ShopCategory.roomTheme,
      priceCoins: 1800,
    ),
    ShopItem(
      id: 's15',
      name: 'الليل الملكي',
      emoji: '👑',
      category: ShopCategory.roomTheme,
      priceCoins: 2200,
    ),
    // Cartes de profil.
    ShopItem(
      id: 's16',
      name: 'بطاقة الماس',
      emoji: '💎',
      category: ShopCategory.profileCard,
      priceCoins: 1600,
    ),
    // ID spéciaux.
    ShopItem(
      id: 's17',
      name: 'ID مميز 77777',
      emoji: '🆔',
      category: ShopCategory.specialId,
      priceCoins: 9999,
      durationDays: 0,
    ),
    ShopItem(
      id: 's18',
      name: 'ID ذهبي 888',
      emoji: '🆔',
      category: ShopCategory.specialId,
      priceCoins: 20000,
      durationDays: 0,
    ),
    // Plaques.
    ShopItem(
      id: 's19',
      name: 'لوحة الأسطورة',
      emoji: '🏅',
      category: ShopCategory.nameplate,
      priceCoins: 1100,
    ),
    ShopItem(
      id: 's20',
      name: 'لوحة الصدارة',
      emoji: '🎖️',
      category: ShopCategory.nameplate,
      priceCoins: 1300,
    ),
  ];

  static const _packs = <CoinPack>[
    CoinPack(id: 'p1', coins: 600, priceLabel: r'0,99 $'),
    CoinPack(id: 'p2', coins: 3200, bonusCoins: 200, priceLabel: r'4,99 $'),
    CoinPack(id: 'p3', coins: 6600, bonusCoins: 600, priceLabel: r'9,99 $'),
    CoinPack(id: 'p4', coins: 14000, bonusCoins: 1800, priceLabel: r'19,99 $'),
    CoinPack(id: 'p5', coins: 36000, bonusCoins: 6000, priceLabel: r'49,99 $'),
    CoinPack(id: 'p6', coins: 75000, bonusCoins: 15000, priceLabel: r'99,99 $'),
  ];

  @override
  Future<List<ShopItem>> fetchShopCatalog() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _shop;
  }

  @override
  Future<List<CoinPack>> fetchCoinPacks() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _packs;
  }
}
