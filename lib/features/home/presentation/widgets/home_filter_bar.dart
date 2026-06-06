import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/features/home/presentation/state/home_providers.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pays proposés au filtre (drapeau + code), façon chips des captures.
const _countries = <(String, String)>[
  ('SA', '🇸🇦'),
  ('EG', '🇪🇬'),
  ('MA', '🇲🇦'),
  ('KW', '🇰🇼'),
  ('AE', '🇦🇪'),
  ('SY', '🇸🇾'),
  ('LB', '🇱🇧'),
  ('IQ', '🇮🇶'),
];

/// Chip pilule sélectionnable (état actif = accent du skin).
class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.gold500 : AppColors.bg800,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.gold400 : AppColors.outline,
              width: 0.8,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: selected ? const Color(0xFF231A05) : AppColors.textHigh,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

/// Barre de filtres de l'accueil : catégories + pays + bascule liste/grille.
class HomeFilterBar extends ConsumerWidget {
  /// Crée la barre de filtres.
  const HomeFilterBar({super.key});

  String _filterLabel(AppLocalizations l10n, RoomFilter f) => switch (f) {
        RoomFilter.recommended => l10n.filterRecommended,
        RoomFilter.newest => l10n.filterNew,
        RoomFilter.popular => l10n.filterPopular,
        RoomFilter.party => l10n.filterParty,
        RoomFilter.music => l10n.filterMusic,
        RoomFilter.games => l10n.filterGames,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filters = ref.watch(homeFiltersProvider);
    final notifier = ref.read(homeFiltersProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rangée 1 : catégories + bascule de vue.
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    for (final f in RoomFilter.values) ...[
                      _PillChip(
                        label: _filterLabel(l10n, f),
                        selected: filters.filter == f,
                        onTap: () => notifier.setFilter(f),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsetsDirectional.only(end: AppSpacing.lg),
              child: InkWell(
                onTap: notifier.toggleView,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Icon(
                  filters.isGridView
                      ? Icons.view_agenda_outlined
                      : Icons.grid_view,
                  size: 20,
                  color: AppColors.textMedium,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Rangée 2 : pays.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
          ),
          child: Row(
            children: [
              _PillChip(
                label: l10n.filterAll,
                selected: filters.countryCode == null,
                onTap: () => notifier.setCountry(null),
              ),
              const SizedBox(width: AppSpacing.sm),
              for (final (code, flag) in _countries) ...[
                _PillChip(
                  label: '$flag $code',
                  selected: filters.countryCode == code,
                  onTap: () => notifier.setCountry(code),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
