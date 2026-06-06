import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Solde de **coins** affiché (mock).
///
/// ⚠️ Principe de sécurité (docs/ARCHITECTURE.md) : le client n'a JAMAIS
/// autorité sur la valeur — ce notifier n'est qu'un affichage de maquette ;
/// la source de vérité sera le grand livre côté serveur.
class CoinsBalanceNotifier extends Notifier<int> {
  @override
  int build() => 66455;

  /// Tente de dépenser [amount]. Renvoie `false` si solde insuffisant.
  bool spend(int amount) {
    if (amount > state) return false;
    state -= amount;
    return true;
  }

  /// Crédite [amount] (recharge mock).
  void add(int amount) => state += amount;

  /// Réaligne sur la valeur **serveur** (mode API).
  // ignore: use_setters_to_change_properties — sémantique métier.
  void syncFromServer(int serverBalance) => state = serverBalance;
}

/// Solde de coins (mock).
final coinsBalanceProvider = NotifierProvider<CoinsBalanceNotifier, int>(
  CoinsBalanceNotifier.new,
);

/// Solde de **diamants** (ماس) — la monnaie que l'on gagne (mock).
class DiamondsBalanceNotifier extends Notifier<int> {
  @override
  int build() => 4200;

  /// Tente de dépenser [amount]. Renvoie `false` si solde insuffisant.
  bool spend(int amount) {
    if (amount > state) return false;
    state -= amount;
    return true;
  }

  /// Crédite [amount].
  void add(int amount) => state += amount;

  /// Réaligne sur la valeur **serveur** (mode API).
  // ignore: use_setters_to_change_properties — sémantique métier.
  void syncFromServer(int serverBalance) => state = serverBalance;
}

/// Solde de diamants (mock).
final diamondsBalanceProvider =
    NotifierProvider<DiamondsBalanceNotifier, int>(
  DiamondsBalanceNotifier.new,
);

/// Synchronise les soldes locaux sur le **grand livre serveur** (no-op en
/// mode démo). À regarder depuis le portefeuille : affiche aussi l'état.
final walletSyncProvider = FutureProvider<bool>((ref) async {
  final api = ref.watch(walletApiProvider);
  if (api == null) return false;
  final server = await api.balance('me');
  ref.read(coinsBalanceProvider.notifier).syncFromServer(server.coins);
  ref
      .read(diamondsBalanceProvider.notifier)
      .syncFromServer(server.diamonds);
  return true;
});

/// Nature d'une écriture du portefeuille.
enum WalletTxType {
  /// Recharge de coins.
  recharge,

  /// Cadeau envoyé.
  giftSent,

  /// Achat boutique.
  shopPurchase,

  /// Gain (lucky bag, événement).
  reward,

  /// Échange diamants → coins.
  exchange,
}

/// Écriture du portefeuille (affichage maquette de l'historique).
class WalletTx {
  /// Crée une écriture.
  const WalletTx({
    required this.type,
    required this.label,
    required this.amount,
    required this.isCoins,
  });

  /// Nature.
  final WalletTxType type;

  /// Libellé affiché.
  final String label;

  /// Montant signé (+ crédit / − débit).
  final int amount;

  /// Vrai = coins, faux = diamants.
  final bool isCoins;
}

/// Historique du portefeuille (mock, le plus récent en premier).
class WalletTxNotifier extends Notifier<List<WalletTx>> {
  @override
  List<WalletTx> build() => const [
        WalletTx(
          type: WalletTxType.reward,
          label: 'حقيبة حظ من ليلى',
          amount: 112,
          isCoins: true,
        ),
        WalletTx(
          type: WalletTxType.giftSent,
          label: 'هدية وردة ×99',
          amount: -990,
          isCoins: true,
        ),
        WalletTx(
          type: WalletTxType.recharge,
          label: 'شحنة 6600 + 600 بونص',
          amount: 7200,
          isCoins: true,
        ),
        WalletTx(
          type: WalletTxType.reward,
          label: 'هدايا مستلمة',
          amount: 1500,
          isCoins: false,
        ),
      ];

  /// Ajoute une écriture en tête.
  void log(WalletTx tx) => state = [tx, ...state];
}

/// Historique du portefeuille.
final walletTxProvider = NotifierProvider<WalletTxNotifier, List<WalletTx>>(
  WalletTxNotifier.new,
);

/// Article possédé (mon sac).
class OwnedItem {
  /// Crée l'article possédé.
  const OwnedItem({required this.item, required this.isEquipped});

  /// Article de la boutique.
  final ShopItem item;

  /// Actuellement équipé.
  final bool isEquipped;
}

/// Mon sac (cosmétiques possédés, mock).
class BagNotifier extends Notifier<List<OwnedItem>> {
  @override
  List<OwnedItem> build() => const [];

  /// Ajoute un article acheté.
  void add(ShopItem item) {
    if (state.any((o) => o.item.id == item.id)) return;
    state = [...state, OwnedItem(item: item, isEquipped: false)];
  }

  /// Équipe [itemId] (déséquipe les autres articles du même rayon).
  void toggleEquip(String itemId) {
    final target = state.firstWhere((o) => o.item.id == itemId);
    state = [
      for (final owned in state)
        if (owned.item.id == itemId)
          OwnedItem(item: owned.item, isEquipped: !owned.isEquipped)
        else if (owned.item.category == target.item.category)
          OwnedItem(item: owned.item, isEquipped: false)
        else
          owned,
    ];
  }

  /// Possède-t-on déjà cet article ?
  bool owns(String itemId) => state.any((o) => o.item.id == itemId);
}

/// Mon sac.
final bagProvider = NotifierProvider<BagNotifier, List<OwnedItem>>(
  BagNotifier.new,
);
