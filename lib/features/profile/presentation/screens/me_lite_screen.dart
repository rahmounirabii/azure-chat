import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Onglet « أنا » provisoire : identité minimale + accès portefeuille /
/// boutique / sac. Le profil complet (D6 : niveaux, CP, médailles, fans…)
/// remplacera cet écran à l'étape suivante.
class MeLiteScreen extends ConsumerWidget {
  /// Crée l'écran.
  const MeLiteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final coins = ref.watch(coinsBalanceProvider);
    final diamonds = ref.watch(diamondsBalanceProvider);

    final links = <(IconData, String, String, Color)>[
      (
        Icons.account_balance_wallet,
        l10n.walletTitle,
        AppRoutes.wallet,
        AppColors.gold400,
      ),
      (
        Icons.storefront,
        l10n.shopTitle,
        AppRoutes.shop,
        AppColors.premiumViolet,
      ),
      (Icons.backpack, l10n.bagTitle, AppRoutes.bag, AppColors.wealthCyan),
    ];

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              // Identité (mock).
              Row(
                children: [
                  const AppAvatar(initials: 'أ', size: 64),
                  const SizedBox(width: AppSpacing.md),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('أنا', style: AppTypography.h2),
                      SizedBox(height: 2),
                      VipBadge(level: 8),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '🪙 ${formatCompact(coins)}',
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppColors.gold400,
                        ),
                      ),
                      Text(
                        '💎 ${formatCompact(diamonds)}',
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppColors.wealthCyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              for (final (icon, label, route, color) in links)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.sm,
                  ),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: ListTile(
                      onTap: () => unawaited(context.push(route)),
                      leading: Icon(icon, color: color),
                      title: Text(label, style: AppTypography.bodyStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(
                  l10n.comingSoonSubtitle,
                  style: AppTypography.overline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
