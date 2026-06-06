import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_item.freezed.dart';
part 'shop_item.g.dart';

/// Rayon de la boutique de cosmétiques (onglets, cf. D5-25).
enum ShopCategory {
  /// Cadres d'avatar.
  frame,

  /// Effets d'entrée.
  entryEffect,

  /// Véhicules / montures.
  vehicle,

  /// Bulles de chat.
  chatBubble,

  /// Thèmes de salon.
  roomTheme,

  /// Cartes de profil.
  profileCard,

  /// ID spéciaux.
  specialId,

  /// Plaques (nameplates).
  nameplate,
}

/// Article de la boutique.
///
/// En maquette l'aperçu est un **emoji** ; les vrais assets (Rive/Lottie/
/// images) le remplaceront sans changer le modèle.
@freezed
abstract class ShopItem with _$ShopItem {
  /// Crée un article.
  const factory ShopItem({
    /// Identifiant unique.
    required String id,

    /// Nom affiché (arabe).
    required String name,

    /// Emoji d'aperçu.
    required String emoji,

    /// Rayon.
    required ShopCategory category,

    /// Prix en coins.
    required int priceCoins,

    /// Durée de possession en jours (0 = permanent).
    @Default(30) int durationDays,
  }) = _ShopItem;

  /// Désérialise depuis JSON.
  factory ShopItem.fromJson(Map<String, dynamic> json) =>
      _$ShopItemFromJson(json);
}

/// Pack de recharge de coins (D5-24).
@freezed
abstract class CoinPack with _$CoinPack {
  /// Crée un pack.
  const factory CoinPack({
    /// Identifiant unique (futur `storeProductId` IAP).
    required String id,

    /// Coins crédités.
    required int coins,

    /// Prix affiché (libellé localisé, ex. `9,99 \$`).
    required String priceLabel,

    /// Bonus offert (coins supplémentaires).
    @Default(0) int bonusCoins,
  }) = _CoinPack;

  /// Désérialise depuis JSON.
  factory CoinPack.fromJson(Map<String, dynamic> json) =>
      _$CoinPackFromJson(json);
}
