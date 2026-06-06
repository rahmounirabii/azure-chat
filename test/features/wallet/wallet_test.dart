import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Wallet', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('spend refuse au-delà du solde', () {
      final coins = container.read(coinsBalanceProvider.notifier);
      expect(coins.spend(999999999), isFalse);
      expect(coins.spend(455), isTrue);
      expect(container.read(coinsBalanceProvider), 66000);
    });

    test('le journal ajoute en tête', () {
      final before = container.read(walletTxProvider).length;
      container.read(walletTxProvider.notifier).log(
            const WalletTx(
              type: WalletTxType.recharge,
              label: 'test',
              amount: 100,
              isCoins: true,
            ),
          );
      final txs = container.read(walletTxProvider);
      expect(txs.length, before + 1);
      expect(txs.first.label, 'test');
    });
  });

  group('Bag', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    const frame1 = ShopItem(
      id: 'f1',
      name: 'إطار ١',
      emoji: '🔥',
      category: ShopCategory.frame,
      priceCoins: 100,
    );
    const frame2 = ShopItem(
      id: 'f2',
      name: 'إطار ٢',
      emoji: '🐉',
      category: ShopCategory.frame,
      priceCoins: 200,
    );

    test('équiper un cadre déséquipe l’autre (même rayon)', () {
      final bag = container.read(bagProvider.notifier)
        ..add(frame1)
        ..add(frame2)
        ..toggleEquip('f1');

      var state = container.read(bagProvider);
      expect(state.firstWhere((o) => o.item.id == 'f1').isEquipped, isTrue);

      bag.toggleEquip('f2');
      state = container.read(bagProvider);
      expect(state.firstWhere((o) => o.item.id == 'f1').isEquipped, isFalse);
      expect(state.firstWhere((o) => o.item.id == 'f2').isEquipped, isTrue);
    });

    test('pas de doublon à l’achat répété', () {
      container.read(bagProvider.notifier)
        ..add(frame1)
        ..add(frame1);
      expect(container.read(bagProvider), hasLength(1));
    });
  });
}
