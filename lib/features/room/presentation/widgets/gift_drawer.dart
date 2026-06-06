import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/currency_chips.dart';
import 'package:azure_chat/features/gifts/domain/gift.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Résultat d'un envoi depuis le tiroir.
class GiftSendRequest {
  /// Crée la demande d'envoi.
  const GiftSendRequest({
    required this.gift,
    required this.qty,
    required this.recipientName,
  });

  /// Cadeau choisi.
  final Gift gift;

  /// Quantité (×1/×10/×99).
  final int qty;

  /// Destinataire affiché.
  final String recipientName;
}

/// Ouvre le tiroir de cadeaux ; renvoie la demande d'envoi ou `null`.
Future<GiftSendRequest?> showGiftDrawer(
  BuildContext context, {
  required List<Seat> seats,
}) {
  return showModalBottomSheet<GiftSendRequest>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => _GiftDrawer(seats: seats),
  );
}

/// Tiroir de cadeaux : onglets par rayon, grille, destinataire,
/// quantité/combo, solde + recharge, probabilités lucky (conformité).
class _GiftDrawer extends ConsumerStatefulWidget {
  const _GiftDrawer({required this.seats});

  final List<Seat> seats;

  @override
  ConsumerState<_GiftDrawer> createState() => _GiftDrawerState();
}

class _GiftDrawerState extends ConsumerState<_GiftDrawer> {
  GiftTier _tab = GiftTier.normal;
  var _bagTab = false;
  Gift? _selected;
  var _qty = 1;
  String? _recipient;

  static const _quantities = [1, 10, 99];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final balance = ref.watch(coinsBalanceProvider);
    final catalog = ref.watch(_catalogProvider);

    final recipients = <String>[
      l10n.recipientHost,
      l10n.recipientAll,
      ...widget.seats
          .where((s) => s.index > 0 && s.user != null)
          .map((s) => s.user!.name),
    ];
    _recipient ??= recipients.first;

    final tabs = <(String, GiftTier?, bool)>[
      (l10n.giftTabNormal, GiftTier.normal, false),
      (l10n.giftTabLuxury, GiftTier.luxury, false),
      (l10n.giftTabCp, GiftTier.cp, false),
      (l10n.giftTabLucky, GiftTier.lucky, false),
      (l10n.giftTabBag, null, true),
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.62,
      child: Column(
        children: [
          // ─── Destinataire ───
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
            ),
            child: Row(
              children: [
                Text(
                  '${l10n.recipientLabel}:',
                  style: AppTypography.caption,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recipients.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, i) {
                        final name = recipients[i];
                        final selected = name == _recipient;
                        return ChoiceChip(
                          label: Text(name),
                          selected: selected,
                          labelStyle: AppTypography.overline.copyWith(
                            color: selected
                                ? const Color(0xFF231A05)
                                : AppColors.textHigh,
                          ),
                          onSelected: (_) =>
                              setState(() => _recipient = name),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // ─── Onglets rayons ───
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              itemCount: tabs.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppSpacing.lg),
              itemBuilder: (context, i) {
                final (label, tier, isBag) = tabs[i];
                final selected =
                    isBag ? _bagTab : (!_bagTab && tier == _tab);
                return InkWell(
                  onTap: () => setState(() {
                    _bagTab = isBag;
                    if (tier != null) _tab = tier;
                    _selected = null;
                  }),
                  child: Column(
                    children: [
                      Text(
                        label,
                        style: selected
                            ? AppTypography.bodyStrong
                                .copyWith(color: AppColors.gold400)
                            : AppTypography.body
                                .copyWith(color: AppColors.textMedium),
                      ),
                      const SizedBox(height: 2),
                      if (selected)
                        Container(
                          width: 16,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: AppGradients.gold,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),

          // ─── Grille ───
          Expanded(
            child: _bagTab
                ? Center(
                    child: Text(
                      l10n.bagEmpty,
                      style: AppTypography.caption,
                    ),
                  )
                : catalog.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (gifts) {
                      final items = gifts
                          .where((g) => g.tier == _tab)
                          .toList();
                      return GridView.builder(
                        padding:
                            const EdgeInsetsDirectional.all(AppSpacing.md),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 0.74,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, i) => _GiftCell(
                          gift: items[i],
                          selected: _selected?.id == items[i].id,
                          onTap: () =>
                              setState(() => _selected = items[i]),
                        ),
                      );
                    },
                  ),
          ),

          // ─── Probabilités lucky (obligatoire) ───
          if (!_bagTab && _tab == GiftTier.lucky && _selected?.odds != null)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                l10n.luckyOddsLabel(_selected!.odds!),
                style: AppTypography.overline
                    .copyWith(color: AppColors.warning),
              ),
            ),

          // ─── Pied : solde, quantité, envoyer ───
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: Row(
                children: [
                  CoinChip(amount: balance),
                  const SizedBox(width: AppSpacing.xs),
                  InkWell(
                    onTap: () =>
                        unawaited(context.push(AppRoutes.recharge)),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: Text(
                      l10n.recharge,
                      style: AppTypography.overline
                          .copyWith(color: AppColors.gold400),
                    ),
                  ),
                  const Spacer(),
                  // Sélecteur ×1 / ×10 / ×99.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.bg800,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final q in _quantities)
                          InkWell(
                            onTap: () => setState(() => _qty = q),
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                            child: Container(
                              padding:
                                  const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                gradient:
                                    _qty == q ? AppGradients.gold : null,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                '×$q',
                                style: AppTypography.overline.copyWith(
                                  color: _qty == q
                                      ? const Color(0xFF231A05)
                                      : AppColors.textMedium,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AzButton(
                    label: l10n.sendGift,
                    onPressed: _selected == null
                        ? null
                        : () => Navigator.of(context).pop(
                              GiftSendRequest(
                                gift: _selected!,
                                qty: _qty,
                                recipientName: _recipient!,
                              ),
                            ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cellule de cadeau dans la grille.
class _GiftCell extends StatelessWidget {
  const _GiftCell({
    required this.gift,
    required this.selected,
    required this.onTap,
  });

  final Gift gift;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.bg800 : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.gold500 : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: selected ? AppShadows.goldGlow : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(gift.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              gift.name,
              style: AppTypography.overline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on,
                  size: 11,
                  color: AppColors.gold400,
                ),
                const SizedBox(width: 2),
                Text(
                  formatCompact(gift.priceCoins),
                  style: AppTypography.overline
                      .copyWith(color: AppColors.gold400),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Catalogue (chargé une fois par ouverture d'app).
final _catalogProvider = FutureProvider<List<Gift>>(
  (ref) => ref.watch(giftRepositoryProvider).fetchCatalog(),
);
