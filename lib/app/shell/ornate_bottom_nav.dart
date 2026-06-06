import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:flutter/material.dart';

/// Élément de la barre de navigation ornée.
class OrnateNavItem {
  /// Crée un élément de navigation.
  const OrnateNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  /// Icône inactive (outline).
  final IconData icon;

  /// Icône active (filled).
  final IconData activeIcon;

  /// Libellé court.
  final String label;
}

/// Barre de navigation ornée (5 onglets, bouton central « salon » surélevé
/// en or) — fidèle aux captures : fond habillé par le skin saisonnier,
/// icônes colorées, pas du Material plat.
class OrnateBottomNav extends StatelessWidget {
  /// Crée la barre avec [items] (l'élément du milieu est le bouton central).
  const OrnateBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  }) : assert(items.length == 5, 'la barre attend exactement 5 éléments');

  /// Les 5 éléments (le 3ᵉ est le bouton central or).
  final List<OrnateNavItem> items;

  /// Index actif.
  final int currentIndex;

  /// Callback de sélection.
  final ValueChanged<int> onTap;

  static const _centerIndex = 2;

  @override
  Widget build(BuildContext context) {
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: skin.navGradient,
        border: const Border(
          top: BorderSide(color: AppColors.outline, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: i == _centerIndex
                      ? _CenterButton(
                          item: items[i],
                          onTap: () => onTap(i),
                        )
                      : _NavTab(
                          item: items[i],
                          isActive: i == currentIndex,
                          accent: skin.accent,
                          onTap: () => onTap(i),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Onglet standard.
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.isActive,
    required this.accent,
    required this.onTap,
  });

  final OrnateNavItem item;
  final bool isActive;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? accent : AppColors.textMedium;

    return InkWell(
      onTap: () {
        Feel.select();
        onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // L'icône active « pope » légèrement 🎞️.
          AnimatedScale(
            scale: isActive ? 1.12 : 1,
            duration: AppMotion.micro,
            curve: AppMotion.playful,
            child: Icon(
              isActive ? item.activeIcon : item.icon,
              size: 24,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: AppTypography.overline.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton central « salon » : pastille or surélevée avec lueur 🎞️.
class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.item, required this.onTap});

  final OrnateNavItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Stack non clippé : la pastille déborde volontairement au-dessus de la
    // barre (effet « surélevé » des captures) sans casser le layout.
    return Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.bottomCenter,
      children: [
        PositionedDirectional(
          bottom: 2,
          child: Text(item.label, style: AppTypography.overline),
        ),
        PositionedDirectional(
          bottom: 18,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppGradients.gold,
              shape: BoxShape.circle,
              boxShadow: AppShadows.goldGlow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    item.activeIcon,
                    size: 26,
                    color: const Color(0xFF231A05),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
