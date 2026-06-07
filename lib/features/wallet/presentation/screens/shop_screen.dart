import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/safety/presentation/state/teen_mode_provider.dart';
import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:azure_chat/features/wallet/presentation/widgets/purchase_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Catalogue boutique (chargé une fois).
final _catalogProvider = FutureProvider<List<ShopItem>>(
  (ref) => ref.watch(shopRepositoryProvider).fetchShopCatalog(),
);

/// Boutique de cosmétiques (D5-25) : 8 rayons, aperçu, achat en coins.
class ShopScreen extends ConsumerStatefulWidget {
  /// Crée la boutique.
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  ShopCategory _tab = ShopCategory.frame;

  String _label(AppLocalizations l10n, ShopCategory c) => switch (c) {
        ShopCategory.frame => l10n.shopFrames,
        ShopCategory.entryEffect => l10n.shopEntry,
        ShopCategory.vehicle => l10n.shopVehicles,
        ShopCategory.chatBubble => l10n.shopBubbles,
        ShopCategory.roomTheme => l10n.shopThemes,
        ShopCategory.profileCard => l10n.shopCards,
        ShopCategory.specialId => l10n.shopIds,
        ShopCategory.nameplate => l10n.shopPlates,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final coins = ref.watch(coinsBalanceProvider);
    final catalog = ref.watch(_catalogProvider);
    final bag = ref.watch(bagProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shopTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: Center(
              child: InkWell(
                onTap: () => unawaited(context.push(AppRoutes.recharge)),
                child: Text(
                  '🪙 ${formatCompact(coins)} +',
                  style: AppTypography.bodyStrong
                      .copyWith(color: AppColors.gold400),
                ),
              ),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Column(
          children: [
            // Rayons.
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                itemCount: ShopCategory.values.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final category = ShopCategory.values[i];
                  final selected = category == _tab;
                  return ChoiceChip(
                    label: Text(_label(l10n, category)),
                    selected: selected,
                    labelStyle: AppTypography.caption.copyWith(
                      color: selected
                          ? const Color(0xFF231A05)
                          : AppColors.textHigh,
                    ),
                    onSelected: (_) => setState(() => _tab = category),
                  );
                },
              ),
            ),
            // Grille.
            Expanded(
              child: catalog.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, _) => const SizedBox.shrink(),
                data: (items) {
                  final list =
                      items.where((i) => i.category == _tab).toList();
                  return GridView.builder(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 0.92,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) => _ShopCard(
                      item: list[i],
                      owned: bag.any((o) => o.item.id == list[i].id),
                      onBuy: () => unawaited(_buy(list[i])),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(ShopItem item) async {
    // Mode mineurs (9.4) : aucune dépense possible.
    if (ref.read(teenModeProvider)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).teenModeBlocked),
        ),
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ok = ref.read(coinsBalanceProvider.notifier).spend(item.priceCoins);
    if (!ok) {
      // Solde insuffisant → invitation à recharger (état exigé par la spec).
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.insufficientCoins),
          action: SnackBarAction(
            label: l10n.recharge,
            onPressed: () => unawaited(context.push(AppRoutes.recharge)),
          ),
        ),
      );
      return;
    }
    ref.read(bagProvider.notifier).add(item);
    ref.read(walletTxProvider.notifier).log(
          WalletTx(
            type: WalletTxType.shopPurchase,
            label: item.name,
            amount: -item.priceCoins,
            isCoins: true,
          ),
        );
    await showPurchaseCelebration(
      context,
      emoji: item.emoji,
      title: l10n.purchaseSuccess,
      subtitle: item.name,
    );
  }
}

/// Carte d'article : aperçu, nom, durée, prix + bouton acheter.
class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.item,
    required this.owned,
    required this.onBuy,
  });

  final ShopItem item;
  final bool owned;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Column(
        children: [
          // Aperçu sur écrin gradient.
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppGradients.vip,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Center(
                child: Text(
                  item.emoji,
                  style: const TextStyle(fontSize: 44),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.name,
            style: AppTypography.bodyStrong,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            item.durationDays == 0
                ? l10n.permanent
                : l10n.durationDays(item.durationDays),
            style: AppTypography.overline,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (owned)
            Text(
              l10n.owned,
              style: AppTypography.bodyStrong
                  .copyWith(color: AppColors.success),
            )
          else
            AzButton(
              label:
                  '${l10n.buy} · ${formatCompact(item.priceCoins)} 🪙',
              expand: true,
              dense: true,
              onPressed: onBuy,
            ),
        ],
      ),
    );
  }
}
