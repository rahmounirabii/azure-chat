import 'package:azure_chat/features/wallet/domain/shop_item.dart';

/// Boutique & packs de recharge — **interface** dont dépend l'UI.
///
/// Mock aujourd'hui ; demain le backend (catalogue dynamique, prix édités
/// par l'admin, produits IAP des stores) sans toucher l'UI.
abstract interface class ShopRepository {
  /// Catalogue des cosmétiques.
  Future<List<ShopItem>> fetchShopCatalog();

  /// Packs de recharge.
  Future<List<CoinPack>> fetchCoinPacks();
}
