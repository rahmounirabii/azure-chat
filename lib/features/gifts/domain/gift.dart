import 'package:freezed_annotation/freezed_annotation.dart';

part 'gift.freezed.dart';
part 'gift.g.dart';

/// Rayon du catalogue de cadeaux (onglets du tiroir).
enum GiftTier {
  /// Cadeaux courants (petits prix).
  normal,

  /// Cadeaux de luxe (gros effets).
  luxury,

  /// Cadeaux CP / relation.
  cp,

  /// Cadeaux chance (gain aléatoire — probabilités affichées,
  /// exigence conformité).
  lucky,
}

/// Cadeau du catalogue.
///
/// En maquette l'asset est un **emoji** ; les vraies animations
/// (Rive/Lottie/SVGA) le remplaceront sans changer le modèle.
@freezed
abstract class Gift with _$Gift {
  /// Crée un cadeau.
  const factory Gift({
    /// Identifiant unique.
    required String id,

    /// Nom affiché (arabe).
    required String name,

    /// Emoji représentant le cadeau (placeholder d'asset).
    required String emoji,

    /// Prix en coins.
    required int priceCoins,

    /// Rayon du catalogue.
    required GiftTier tier,

    /// Probabilités affichées (cadeaux lucky uniquement).
    String? odds,
  }) = _Gift;

  /// Désérialise depuis JSON.
  factory Gift.fromJson(Map<String, dynamic> json) => _$GiftFromJson(json);
}
