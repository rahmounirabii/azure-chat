import 'package:azure_chat/core/network/api_client.dart';

/// Accès au **grand livre serveur** (Azure SQL via l'API).
///
/// Principe (CLAUDE.md §8) : l'app affiche de façon optimiste, mais la
/// **vérité de la valeur est côté serveur** — au lancement du portefeuille
/// en mode API, le solde local est réaligné sur le serveur ; chaque envoi
/// de cadeau passe par `/gifts/send` (débit conditionnel SERIALIZABLE).
class WalletApi {
  /// Crée l'accès.
  WalletApi(this._client);

  final ApiClient _client;

  /// Soldes serveur de l'utilisateur du jeton.
  Future<({int coins, int diamonds})> balance() async {
    final json = await _client.getJson('/wallet/balance');
    return (
      coins: (json['coins'] as num).toInt(),
      diamonds: (json['diamonds'] as num).toInt(),
    );
  }

  /// Validation d'un reçu d'achat (6.3) : le serveur vérifie le reçu
  /// auprès du store, crédite **une seule fois** (anti-rejeu) le montant
  /// du **catalogue serveur**, et renvoie (crédité, nouveau solde).
  Future<({int credited, int coins})> validateIap({
    required String platform,
    required String productId,
    required String token,
  }) async {
    final (status, json) = await _client.postJson('/iap/validate', {
      'platform': platform,
      'productId': productId,
      'token': token,
    });
    if (status != 200 && status != 201) {
      throw StateError('iap/validate → HTTP $status : ${json['message']}');
    }
    return (
      credited: (json['credited'] as num).toInt(),
      coins: (json['coins'] as num).toInt(),
    );
  }

  /// Envoi de cadeau côté serveur. Renvoie le nouveau solde coins et le
  /// **combo serveur** (×N, fenêtre 8 s — la salle voit le même), ou
  /// `null` si le serveur a refusé (solde insuffisant — HTTP 402).
  Future<({int coins, int combo})?> sendGift({
    required String toUserId,
    required String giftId,
    required int qty,
    String? roomId,
    String? fromName,
  }) async {
    final (status, json) = await _client.postJson('/gifts/send', {
      'toUserId': toUserId,
      'giftId': giftId,
      'qty': qty,
      'roomId': ?roomId,
      // Nom d'affichage pour le frame diffusé à la salle (cosmétique —
      // la valeur, elle, est 100 % serveur).
      'fromName': ?fromName,
    });
    if (status == 402) return null;
    if (status != 200 && status != 201) {
      throw StateError('gifts/send → HTTP $status : ${json['message']}');
    }
    return (
      coins: (json['coins'] as num).toInt(),
      combo: (json['combo'] as num?)?.toInt() ?? qty,
    );
  }
}
