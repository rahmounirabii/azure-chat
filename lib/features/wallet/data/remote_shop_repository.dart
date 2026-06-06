import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:azure_chat/features/wallet/domain/shop_repository.dart';

/// Implémentation **réelle** de [ShopRepository] : boutique et packs servis
/// par l'API backend (`GET /catalog/shop`, `GET /catalog/packs`).
///
/// Activée par `--dart-define=API_BASE_URL=…` ; le mock reste le mode démo.
class RemoteShopRepository implements ShopRepository {
  /// Crée le repository réel.
  RemoteShopRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ShopItem>> fetchShopCatalog() async {
    final json = await _client.getList('/catalog/shop');
    return [
      for (final item in json)
        ShopItem.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<CoinPack>> fetchCoinPacks() async {
    final json = await _client.getList('/catalog/packs');
    return [
      for (final item in json)
        CoinPack.fromJson(item as Map<String, dynamic>),
    ];
  }
}
