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
import 'package:azure_chat/features/agency/presentation/widgets/withdraw_sheet.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Portefeuille (D5-23) : soldes Coins & Diamants, raccourcis (recharge /
/// échange / retrait), historique des écritures.
class WalletScreen extends ConsumerWidget {
  /// Crée le portefeuille.
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final coins = ref.watch(coinsBalanceProvider);
    final diamonds = ref.watch(diamondsBalanceProvider);
    final txs = ref.watch(walletTxProvider);
    // Mode API : réaligne les soldes sur le grand livre serveur.
    final synced = ref.watch(walletSyncProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.walletTitle),
        actions: [
          if (synced)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: AppSpacing.lg),
              child: Icon(
                Icons.cloud_done,
                size: 18,
                color: AppColors.success,
              ),
            ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // ─── Cartes de solde ───
            Row(
              children: [
                Expanded(
                  child: _BalanceCard(
                    label: l10n.coinsLabel,
                    amount: coins,
                    icon: Icons.monetization_on,
                    gradient: AppGradients.gold,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _BalanceCard(
                    label: l10n.diamondsLabel,
                    amount: diamonds,
                    icon: Icons.diamond,
                    gradient: AppGradients.wealth,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // ─── Raccourcis ───
            Row(
              children: [
                Expanded(
                  child: AzButton(
                    label: l10n.recharge,
                    icon: Icons.bolt,
                    expand: true,
                    onPressed: () =>
                        unawaited(context.push(AppRoutes.recharge)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AzButton(
                    label: l10n.exchange,
                    icon: Icons.swap_horiz,
                    variant: AzButtonVariant.secondary,
                    expand: true,
                    onPressed: () => unawaited(_showExchangeSheet(context)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AzButton(
                    label: l10n.withdraw,
                    variant: AzButtonVariant.ghost,
                    expand: true,
                    // Phase 10 : panneau de retrait réel en mode API
                    // (statut hôte/KYC/barème serveur) ; note en démo.
                    onPressed: () {
                      final agency = ref.read(agencyApiProvider);
                      if (agency == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.withdrawNote)),
                        );
                        return;
                      }
                      unawaited(
                        showWithdrawSheet(context, api: agency),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // ─── Historique ───
            Text(l10n.transactionsTitle, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            for (final tx in txs) _TxRow(tx: tx),
          ],
        ),
      ),
    );
  }

  Future<void> _showExchangeSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      builder: (context) => const _ExchangeSheet(),
    );
  }
}

/// Carte de solde (or pour les coins, cyan pour les diamants).
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final int amount;
  final IconData icon;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textHigh),
          const SizedBox(height: AppSpacing.sm),
          Text(
            formatCompact(amount),
            style: AppTypography.h1.copyWith(color: AppColors.textHigh),
          ),
          Text(
            label,
            style: AppTypography.overline
                .copyWith(color: AppColors.textHigh),
          ),
        ],
      ),
    );
  }
}

/// Ligne d'écriture de l'historique.
class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx});

  final WalletTx tx;

  IconData get _icon => switch (tx.type) {
        WalletTxType.recharge => Icons.bolt,
        WalletTxType.giftSent => Icons.card_giftcard,
        WalletTxType.shopPurchase => Icons.shopping_bag,
        WalletTxType.reward => Icons.celebration,
        WalletTxType.exchange => Icons.swap_horiz,
      };

  @override
  Widget build(BuildContext context) {
    final positive = tx.amount >= 0;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSpacing.xs,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(_icon, size: 20, color: AppColors.textMedium),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(tx.label, style: AppTypography.body),
            ),
            Text(
              '${positive ? '+' : '−'}${formatCompact(tx.amount.abs())}',
              textDirection: TextDirection.ltr,
              style: AppTypography.bodyStrong.copyWith(
                color: positive ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              tx.isCoins ? Icons.monetization_on : Icons.diamond,
              size: 14,
              color:
                  tx.isCoins ? AppColors.gold400 : AppColors.wealthCyan,
            ),
          ],
        ),
      ),
    );
  }
}

/// Feuille d'échange diamants → coins (taux fixe affiché).
class _ExchangeSheet extends ConsumerStatefulWidget {
  const _ExchangeSheet();

  @override
  ConsumerState<_ExchangeSheet> createState() => _ExchangeSheetState();
}

class _ExchangeSheetState extends ConsumerState<_ExchangeSheet> {
  var _diamonds = 100;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final balance = ref.watch(diamondsBalanceProvider);
    final coinsOut = (_diamonds * 0.8).round();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.exchangeTitle, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.exchangeRate, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final amount in const [100, 500, 1000])
                  ChoiceChip(
                    label: Text('$amount 💎'),
                    selected: _diamonds == amount,
                    labelStyle: AppTypography.overline.copyWith(
                      color: _diamonds == amount
                          ? const Color(0xFF231A05)
                          : AppColors.textHigh,
                    ),
                    onSelected: (_) => setState(() => _diamonds = amount),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '$_diamonds 💎 ← $coinsOut 🪙',
              textDirection: TextDirection.ltr,
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.lg),
            AzButton(
              label: l10n.exchangeNow,
              expand: true,
              onPressed: () {
                final ok = ref
                    .read(diamondsBalanceProvider.notifier)
                    .spend(_diamonds);
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.insufficientDiamonds)),
                  );
                  return;
                }
                ref.read(coinsBalanceProvider.notifier).add(coinsOut);
                ref.read(walletTxProvider.notifier).log(
                      WalletTx(
                        type: WalletTxType.exchange,
                        label: 'تبادل $_diamonds ماسة',
                        amount: coinsOut,
                        isCoins: true,
                      ),
                    );
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${l10n.diamondsLabel}: ${formatCompact(balance)}',
              style: AppTypography.overline,
            ),
          ],
        ),
      ),
    );
  }
}
