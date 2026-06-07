import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/features/safety/presentation/state/teen_mode_provider.dart';
import 'package:azure_chat/features/wallet/domain/shop_item.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:azure_chat/features/wallet/presentation/widgets/purchase_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Packs de recharge (chargés une fois).
final _packsProvider = FutureProvider<List<CoinPack>>(
  (ref) => ref.watch(shopRepositoryProvider).fetchCoinPacks(),
);

/// Recharge (D5-24) : grille de packs, bonus 1ʳᵉ recharge, paiement store
/// (UI seulement — la conformité IAP réelle arrive en phase backend, voir
/// docs/MONETIZATION_COMPLIANCE.md).
class RechargeScreen extends ConsumerWidget {
  /// Crée l'écran de recharge.
  const RechargeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final coins = ref.watch(coinsBalanceProvider);
    final packs = ref.watch(_packsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rechargeTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: Center(
              child: Text(
                '🪙 ${formatCompact(coins)}',
                style: AppTypography.bodyStrong
                    .copyWith(color: AppColors.gold400),
              ),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: packs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const SizedBox.shrink(),
          data: (list) => ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              // Bannière bonus 1ʳᵉ recharge.
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: AppGradients.cp,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    const Text('🎁', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.firstRechargeBonus,
                      style: AppTypography.bodyStrong,
                    ),
                  ],
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .shimmer(duration: 1800.ms, color: AppColors.gold400),
              const SizedBox(height: AppSpacing.lg),

              // Grille de packs.
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.5,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) =>
                    _PackCard(pack: list[i]),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user,
                    size: 14,
                    color: AppColors.textDisabled,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(l10n.payWithStore, style: AppTypography.overline),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte d'un pack : montant + bonus + prix.
class _PackCard extends ConsumerWidget {
  const _PackCard({required this.pack});

  final CoinPack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: () async {
          // Mode mineurs (9.4) : aucune dépense possible.
          if (ref.read(teenModeProvider)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(AppLocalizations.of(context).teenModeBlocked),
              ),
            );
            return;
          }
          final iap = ref.read(iapServiceProvider);
          var total = pack.coins + pack.bonusCoins;
          if (iap == null) {
            // Mode démo : crédit local d'affichage (aucune autorité).
            ref.read(coinsBalanceProvider.notifier).add(total);
          } else {
            // Mode API : achat (store ou bac à sable) validé serveur —
            // le solde affiché est celui renvoyé par le grand livre.
            final result = await iap.buy(pack);
            if (result == null || !context.mounted) return;
            total = result.credited;
            ref
                .read(coinsBalanceProvider.notifier)
                .syncFromServer(result.coins);
          }
          ref.read(walletTxProvider.notifier).log(
                WalletTx(
                  type: WalletTxType.recharge,
                  label: pack.bonusCoins > 0
                      ? 'شحنة ${pack.coins} + ${pack.bonusCoins} بونص'
                      : 'شحنة ${pack.coins}',
                  amount: total,
                  isCoins: true,
                ),
              );
          await showPurchaseCelebration(
            context,
            emoji: '🪙',
            title: l10n.purchaseSuccess,
            subtitle: '+${formatCompact(total)}',
          );
        },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.monetization_on,
                    size: 18,
                    color: AppColors.gold400,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    formatCompact(pack.coins),
                    style: AppTypography.h2,
                  ),
                ],
              ),
              if (pack.bonusCoins > 0)
                Text(
                  '+${formatCompact(pack.bonusCoins)} 🎁',
                  style: AppTypography.overline
                      .copyWith(color: AppColors.cpMagenta),
                ),
              const SizedBox(height: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppGradients.gold,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 2,
                  ),
                  child: Text(
                    pack.priceLabel,
                    textDirection: TextDirection.ltr,
                    style: AppTypography.bodyStrong
                        .copyWith(color: const Color(0xFF231A05)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
