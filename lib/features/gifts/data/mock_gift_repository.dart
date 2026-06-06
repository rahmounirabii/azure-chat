import 'package:azure_chat/features/gifts/domain/gift.dart';
import 'package:azure_chat/features/gifts/domain/gift_repository.dart';

/// Implémentation **mock** de [GiftRepository] (phase maquette).
class MockGiftRepository implements GiftRepository {
  /// Crée le repository mock.
  const MockGiftRepository();

  static const _catalog = <Gift>[
    // ── Courants ──
    Gift(
      id: 'g1',
      name: 'وردة',
      emoji: '🌹',
      priceCoins: 10,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g2',
      name: 'قهوة',
      emoji: '☕',
      priceCoins: 5,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g3',
      name: 'شوكولا',
      emoji: '🍫',
      priceCoins: 20,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g4',
      name: 'بالون',
      emoji: '🎈',
      priceCoins: 15,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g5',
      name: 'كيك',
      emoji: '🍰',
      priceCoins: 30,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g6',
      name: 'نجمة',
      emoji: '🌟',
      priceCoins: 40,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g7',
      name: 'دبدوب',
      emoji: '🧸',
      priceCoins: 50,
      tier: GiftTier.normal,
    ),
    Gift(
      id: 'g8',
      name: 'نغمة',
      emoji: '🎵',
      priceCoins: 25,
      tier: GiftTier.normal,
    ),
    // ── Luxe ──
    Gift(
      id: 'g9',
      name: 'تاج',
      emoji: '👑',
      priceCoins: 1000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g10',
      name: 'أسد ذهبي',
      emoji: '🦁',
      priceCoins: 1500,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g11',
      name: 'خاتم ماسي',
      emoji: '💍',
      priceCoins: 2000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g12',
      name: 'سيارة فاخرة',
      emoji: '🏎️',
      priceCoins: 3000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g13',
      name: 'قصر',
      emoji: '🏰',
      priceCoins: 5000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g14',
      name: 'يخت',
      emoji: '🛥️',
      priceCoins: 8000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g15',
      name: 'طائرة خاصة',
      emoji: '✈️',
      priceCoins: 10000,
      tier: GiftTier.luxury,
    ),
    Gift(
      id: 'g16',
      name: 'مجرة',
      emoji: '🌌',
      priceCoins: 20000,
      tier: GiftTier.luxury,
    ),
    // ── CP / relation ──
    Gift(
      id: 'g17',
      name: 'رسالة حب',
      emoji: '💌',
      priceCoins: 99,
      tier: GiftTier.cp,
    ),
    Gift(
      id: 'g18',
      name: 'قلبان',
      emoji: '💞',
      priceCoins: 200,
      tier: GiftTier.cp,
    ),
    Gift(
      id: 'g19',
      name: 'حمامتا سلام',
      emoji: '🕊️',
      priceCoins: 500,
      tier: GiftTier.cp,
    ),
    Gift(
      id: 'g20',
      name: 'نبض',
      emoji: '💖',
      priceCoins: 520,
      tier: GiftTier.cp,
    ),
    Gift(
      id: 'g21',
      name: 'توأم روح',
      emoji: '👫',
      priceCoins: 1314,
      tier: GiftTier.cp,
    ),
    // ── Chance (probabilités affichées — conformité) ──
    Gift(
      id: 'g22',
      name: 'برسيم الحظ',
      emoji: '🍀',
      priceCoins: 50,
      tier: GiftTier.lucky,
      odds: '×2 — 40٪ · ×5 — 9٪ · ×50 — 1٪',
    ),
    Gift(
      id: 'g23',
      name: 'صندوق الحظ',
      emoji: '🎁',
      priceCoins: 100,
      tier: GiftTier.lucky,
      odds: '×2 — 35٪ · ×10 — 4٪ · ×100 — 0.5٪',
    ),
    Gift(
      id: 'g24',
      name: 'جاكبوت',
      emoji: '🎰',
      priceCoins: 500,
      tier: GiftTier.lucky,
      odds: '×3 — 25٪ · ×20 — 2٪ · ×500 — 0.1٪',
    ),
  ];

  @override
  Future<List<Gift>> fetchCatalog() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _catalog;
  }
}
