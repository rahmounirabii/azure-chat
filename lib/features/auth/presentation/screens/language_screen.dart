import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/localization/locale_provider.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Choix de langue (D1-2), premier lancement. AR par défaut.
class LanguageScreen extends ConsumerWidget {
  /// Crée l'écran de choix de langue.
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final locale = ref.watch(localeProvider);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Text(
                  l10n.languageTitle,
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.languageSubtitle,
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                _LanguageCard(
                  label: l10n.languageArabic,
                  flag: '🇸🇦',
                  selected: locale.languageCode == 'ar',
                  onTap: () => ref.read(localeProvider.notifier).setArabic(),
                ),
                const SizedBox(height: AppSpacing.md),
                _LanguageCard(
                  label: l10n.languageEnglish,
                  flag: '🇬🇧',
                  selected: locale.languageCode == 'en',
                  onTap: () => ref.read(localeProvider.notifier).setEnglish(),
                ),
                const Spacer(),
                AzButton(
                  label: l10n.continueLabel,
                  expand: true,
                  onPressed: () => context.go(AppRoutes.authOnboarding),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte de langue sélectionnable.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.label,
    required this.flag,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String flag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? AppColors.gold500 : AppColors.outline,
              width: selected ? 1.5 : 0.5,
            ),
            boxShadow: selected ? AppShadows.goldGlow : null,
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: AppTypography.title)),
              if (selected)
                const Icon(Icons.check_circle, color: AppColors.gold500),
            ],
          ),
        ),
      ),
    );
  }
}
