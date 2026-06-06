import 'dart:async';
import 'dart:io';

import 'package:azure_chat/features/wallet/data/wallet_api.dart';
import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Achat d'un pack de coins (6.3) — **jamais de crédit local** : quel que
/// soit le chemin, les coins n'existent que si le serveur a validé un reçu
/// et écrit le grand livre.
///
/// 1. **Store réel** (Google Play / App Store) : produit `coins_<pack>`,
///    achat consommable, puis le reçu (`serverVerificationData`) part en
///    validation `/iap/validate` avant `completePurchase`.
/// 2. **Bac à sable dev** : si le store est indisponible (APK debug, app
///    non publiée — bloquant externe), un reçu `dev:` exerce exactement le
///    même pipeline serveur (catalogue, anti-rejeu, ledger). Refusé par
///    l'API si `DEV_FAKE_IAP` n'est pas activé côté serveur.
class IapPurchaseService {
  /// Crée le service.
  IapPurchaseService(this._api);

  final WalletApi _api;

  /// Achète [pack]. Renvoie (crédité, nouveau solde serveur), ou `null`
  /// si l'achat a été annulé/refusé.
  Future<({int credited, int coins})?> buy(CoinPack pack) async {
    if (await _storeReady(pack)) return _buyFromStore(pack);
    return _buyDevSandbox(pack);
  }

  Future<bool> _storeReady(CoinPack pack) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return false;
    try {
      if (!await InAppPurchase.instance.isAvailable()) return false;
      final response = await InAppPurchase.instance
          .queryProductDetails({'coins_${pack.id}'});
      return response.productDetails.isNotEmpty;
    } on Exception {
      // Store absent (émulateur, APK hors store…) → bac à sable.
      return false;
    }
  }

  /// Achat réel : la complétion n'arrive que par le `purchaseStream`.
  Future<({int credited, int coins})?> _buyFromStore(CoinPack pack) async {
    final iap = InAppPurchase.instance;
    final response =
        await iap.queryProductDetails({'coins_${pack.id}'});
    final product = response.productDetails.first;
    final completer = Completer<({int credited, int coins})?>();

    late final StreamSubscription<List<PurchaseDetails>> subscription;
    subscription = iap.purchaseStream.listen((purchases) async {
      for (final purchase in purchases) {
        switch (purchase.status) {
          case PurchaseStatus.purchased || PurchaseStatus.restored:
            // Le reçu du store part en validation serveur AVANT toute
            // complétion — le serveur seul décide du crédit.
            final result = await _api.validateIap(
              platform: Platform.isIOS ? 'apple' : 'google',
              productId: pack.id,
              token: purchase.verificationData.serverVerificationData,
            );
            if (purchase.pendingCompletePurchase) {
              await iap.completePurchase(purchase);
            }
            if (!completer.isCompleted) completer.complete(result);
          case PurchaseStatus.error || PurchaseStatus.canceled:
            if (!completer.isCompleted) completer.complete(null);
          case PurchaseStatus.pending:
            break; // On attend la résolution du store.
        }
      }
    });

    try {
      final launched = await iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!launched && !completer.isCompleted) completer.complete(null);
      return await completer.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () => null,
      );
    } finally {
      await subscription.cancel();
    }
  }

  /// Bac à sable : reçu unique `dev:` → pipeline serveur complet.
  Future<({int credited, int coins})?> _buyDevSandbox(
    CoinPack pack,
  ) async {
    final token =
        'dev:${pack.id}:${DateTime.now().microsecondsSinceEpoch}';
    return _api.validateIap(
      platform: 'dev',
      productId: pack.id,
      token: token,
    );
  }
}
