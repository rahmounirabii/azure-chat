"use strict";
/**
 * Catalogues servis par l'API (édités plus tard via le panneau admin).
 *
 * Les schémas JSON correspondent exactement aux modèles freezed de l'app
 * (`Gift`, `ShopItem`, `CoinPack`) — `fromJson` les consomme tels quels.
 *
 * « قمر أزور » 🛰️ n'existe QUE côté serveur : sa présence dans le tiroir
 * de cadeaux prouve visuellement que l'app consomme bien l'API.
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.coinPacks = exports.shopItems = exports.gifts = void 0;
exports.gifts = [
    // ── Courants ──
    { id: 'g1', name: 'وردة', emoji: '🌹', priceCoins: 10, tier: 'normal' },
    { id: 'g2', name: 'قهوة', emoji: '☕', priceCoins: 5, tier: 'normal' },
    { id: 'g3', name: 'شوكولا', emoji: '🍫', priceCoins: 20, tier: 'normal' },
    { id: 'g4', name: 'بالون', emoji: '🎈', priceCoins: 15, tier: 'normal' },
    { id: 'g5', name: 'كيك', emoji: '🍰', priceCoins: 30, tier: 'normal' },
    { id: 'g6', name: 'نجمة', emoji: '🌟', priceCoins: 40, tier: 'normal' },
    { id: 'g7', name: 'دبدوب', emoji: '🧸', priceCoins: 50, tier: 'normal' },
    { id: 'g8', name: 'نغمة', emoji: '🎵', priceCoins: 25, tier: 'normal' },
    // ── Luxe ──
    { id: 'g9', name: 'تاج', emoji: '👑', priceCoins: 1000, tier: 'luxury' },
    { id: 'g10', name: 'أسد ذهبي', emoji: '🦁', priceCoins: 1500, tier: 'luxury' },
    { id: 'g11', name: 'خاتم ماسي', emoji: '💍', priceCoins: 2000, tier: 'luxury' },
    { id: 'g12', name: 'سيارة فاخرة', emoji: '🏎️', priceCoins: 3000, tier: 'luxury' },
    { id: 'g13', name: 'قصر', emoji: '🏰', priceCoins: 5000, tier: 'luxury' },
    { id: 'g14', name: 'يخت', emoji: '🛥️', priceCoins: 8000, tier: 'luxury' },
    { id: 'g15', name: 'طائرة خاصة', emoji: '✈️', priceCoins: 10000, tier: 'luxury' },
    { id: 'g16', name: 'مجرة', emoji: '🌌', priceCoins: 20000, tier: 'luxury' },
    // Preuve « servi par Azure » 🛰️ — absent du mock embarqué.
    { id: 'g25', name: 'قمر أزور', emoji: '🛰️', priceCoins: 7777, tier: 'luxury' },
    // ── CP ──
    { id: 'g17', name: 'رسالة حب', emoji: '💌', priceCoins: 99, tier: 'cp' },
    { id: 'g18', name: 'قلبان', emoji: '💞', priceCoins: 200, tier: 'cp' },
    { id: 'g19', name: 'حمامتا سلام', emoji: '🕊️', priceCoins: 500, tier: 'cp' },
    { id: 'g20', name: 'نبض', emoji: '💖', priceCoins: 520, tier: 'cp' },
    { id: 'g21', name: 'توأم روح', emoji: '👫', priceCoins: 1314, tier: 'cp' },
    // ── Chance (probabilités affichées — conformité) ──
    { id: 'g22', name: 'برسيم الحظ', emoji: '🍀', priceCoins: 50, tier: 'lucky', odds: '×2 — 40٪ · ×5 — 9٪ · ×50 — 1٪' },
    { id: 'g23', name: 'صندوق الحظ', emoji: '🎁', priceCoins: 100, tier: 'lucky', odds: '×2 — 35٪ · ×10 — 4٪ · ×100 — 0.5٪' },
    { id: 'g24', name: 'جاكبوت', emoji: '🎰', priceCoins: 500, tier: 'lucky', odds: '×3 — 25٪ · ×20 — 2٪ · ×500 — 0.1٪' },
];
exports.shopItems = [
    { id: 's1', name: 'إطار اللهب', emoji: '🔥', category: 'frame', priceCoins: 800, durationDays: 30 },
    { id: 's2', name: 'إطار الملاك', emoji: '👼', category: 'frame', priceCoins: 1200, durationDays: 30 },
    { id: 's3', name: 'إطار التنين', emoji: '🐉', category: 'frame', priceCoins: 2500, durationDays: 30 },
    { id: 's4', name: 'إطار الورد', emoji: '🌹', category: 'frame', priceCoins: 500, durationDays: 30 },
    { id: 's5', name: 'دخول البرق', emoji: '⚡', category: 'entryEffect', priceCoins: 1000, durationDays: 30 },
    { id: 's6', name: 'دخول النجوم', emoji: '✨', category: 'entryEffect', priceCoins: 1500, durationDays: 30 },
    { id: 's7', name: 'دخول الفراشات', emoji: '🦋', category: 'entryEffect', priceCoins: 2000, durationDays: 30 },
    { id: 's8', name: 'سيارة رياضية', emoji: '🏎️', category: 'vehicle', priceCoins: 5000, durationDays: 30 },
    { id: 's9', name: 'يخت ملكي', emoji: '🛥️', category: 'vehicle', priceCoins: 8000, durationDays: 30 },
    { id: 's10', name: 'حصان أصيل', emoji: '🏇', category: 'vehicle', priceCoins: 3000, durationDays: 30 },
    { id: 's11', name: 'صقر ذهبي', emoji: '🦅', category: 'vehicle', priceCoins: 6000, durationDays: 30 },
    { id: 's12', name: 'فقاعة ذهبية', emoji: '💬', category: 'chatBubble', priceCoins: 600, durationDays: 30 },
    { id: 's13', name: 'فقاعة القلوب', emoji: '💖', category: 'chatBubble', priceCoins: 700, durationDays: 30 },
    { id: 's14', name: 'ليالي رمضان', emoji: '🌙', category: 'roomTheme', priceCoins: 1800, durationDays: 30 },
    { id: 's15', name: 'الليل الملكي', emoji: '👑', category: 'roomTheme', priceCoins: 2200, durationDays: 30 },
    { id: 's16', name: 'بطاقة الماس', emoji: '💎', category: 'profileCard', priceCoins: 1600, durationDays: 30 },
    { id: 's17', name: 'ID مميز 77777', emoji: '🆔', category: 'specialId', priceCoins: 9999, durationDays: 0 },
    { id: 's18', name: 'ID ذهبي 888', emoji: '🆔', category: 'specialId', priceCoins: 20000, durationDays: 0 },
    { id: 's19', name: 'لوحة الأسطورة', emoji: '🏅', category: 'nameplate', priceCoins: 1100, durationDays: 30 },
    { id: 's20', name: 'لوحة الصدارة', emoji: '🎖️', category: 'nameplate', priceCoins: 1300, durationDays: 30 },
];
exports.coinPacks = [
    { id: 'p1', coins: 600, priceLabel: '0,99 $', bonusCoins: 0 },
    { id: 'p2', coins: 3200, priceLabel: '4,99 $', bonusCoins: 200 },
    { id: 'p3', coins: 6600, priceLabel: '9,99 $', bonusCoins: 600 },
    { id: 'p4', coins: 14000, priceLabel: '19,99 $', bonusCoins: 1800 },
    { id: 'p5', coins: 36000, priceLabel: '49,99 $', bonusCoins: 6000 },
    { id: 'p6', coins: 75000, priceLabel: '99,99 $', bonusCoins: 15000 },
];
