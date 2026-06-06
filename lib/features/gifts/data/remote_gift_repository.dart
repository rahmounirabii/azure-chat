import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/gifts/domain/gift.dart';
import 'package:azure_chat/features/gifts/domain/gift_repository.dart';

/// Implémentation **réelle** de [GiftRepository] : catalogue servi par
/// l'API backend (`GET /catalog/gifts`, App Service Azure).
///
/// Activée quand `--dart-define=API_BASE_URL=…` est fourni ; le mock reste
/// le mode démo (consigne client : ne jamais le supprimer).
class RemoteGiftRepository implements GiftRepository {
  /// Crée le repository réel.
  RemoteGiftRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Gift>> fetchCatalog() async {
    final json = await _client.getList('/catalog/gifts');
    return [
      for (final item in json) Gift.fromJson(item as Map<String, dynamic>),
    ];
  }
}
