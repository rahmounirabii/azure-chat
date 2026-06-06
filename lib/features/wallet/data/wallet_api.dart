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

  /// Soldes serveur de [userId].
  Future<({int coins, int diamonds})> balance(String userId) async {
    final json = await _client.getJson('/wallet/$userId/balance');
    return (
      coins: (json['coins'] as num).toInt(),
      diamonds: (json['diamonds'] as num).toInt(),
    );
  }

  /// Envoi de cadeau côté serveur. Renvoie le nouveau solde coins, ou
  /// `null` si le serveur a refusé (solde insuffisant — HTTP 402).
  Future<int?> sendGift({
    required String fromUserId,
    required String toUserId,
    required String giftId,
    required int qty,
    String? roomId,
  }) async {
    final (status, json) = await _client.postJson('/gifts/send', {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'giftId': giftId,
      'qty': qty,
      'roomId': ?roomId,
    });
    if (status == 402) return null;
    if (status != 200 && status != 201) {
      throw StateError('gifts/send → HTTP $status : ${json['message']}');
    }
    return (json['coins'] as num).toInt();
  }
}
