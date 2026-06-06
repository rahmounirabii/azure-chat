import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mon sac (D5-26) : cosmétiques possédés, équiper/retirer, durées.
class BagScreen extends ConsumerWidget {
  /// Crée l'écran du sac.
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final bag = ref.watch(bagProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bagTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: bag.isEmpty
            ? EmptyStateView(
                icon: Icons.backpack,
                title: l10n.bagEmpty,
              )
            : GridView.builder(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.92,
                ),
                itemCount: bag.length,
                itemBuilder: (context, i) {
                  final owned = bag[i];
                  return Container(
                    padding:
                        const EdgeInsetsDirectional.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: owned.isEquipped
                            ? AppColors.gold500
                            : AppColors.outline,
                        width: owned.isEquipped ? 1.4 : 0.5,
                      ),
                      boxShadow:
                          owned.isEquipped ? AppShadows.goldGlow : null,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: AppGradients.vip,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: Center(
                              child: Text(
                                owned.item.emoji,
                                style: const TextStyle(fontSize: 44),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          owned.item.name,
                          style: AppTypography.bodyStrong,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          owned.item.durationDays == 0
                              ? l10n.permanent
                              : l10n.durationDays(
                                  owned.item.durationDays,
                                ),
                          style: AppTypography.overline,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AzButton(
                          label: owned.isEquipped
                              ? l10n.unequip
                              : l10n.equip,
                          variant: owned.isEquipped
                              ? AzButtonVariant.ghost
                              : AzButtonVariant.secondary,
                          expand: true,
                          dense: true,
                          onPressed: () => ref
                              .read(bagProvider.notifier)
                              .toggleEquip(owned.item.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
