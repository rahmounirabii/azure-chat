import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Habillage saisonnier de l'application (Ramadan, Aïd, défaut…).
///
/// Sur les captures de référence, le thème saisonnier **teinte tout l'écran**
/// (header, bottom nav, fonds) — pas seulement une bannière. Ce
/// [ThemeExtension] porte donc les couleurs « habillables » ; les écrans le
/// lisent via `Theme.of(context).extension<SeasonalSkin>()`. Changer de skin =
/// fournir une autre instance au thème (à chaud, via un provider Riverpod).
@immutable
class SeasonalSkin extends ThemeExtension<SeasonalSkin> {
  /// Crée un habillage saisonnier.
  const SeasonalSkin({
    required this.name,
    required this.headerGradient,
    required this.navGradient,
    required this.accent,
    required this.pageBackground,
  });

  /// Identifiant lisible du skin (debug, réglages).
  final String name;

  /// Gradient du header (zone haute des écrans de découverte).
  final Gradient headerGradient;

  /// Gradient de la barre de navigation ornée.
  final Gradient navGradient;

  /// Couleur d'accent du skin (boutons saisonniers, soulignements).
  final Color accent;

  /// Fond de page.
  final Gradient pageBackground;

  /// Skin par défaut : « bleu nuit royal » + or (capture 2).
  static const SeasonalSkin royalNight = SeasonalSkin(
    name: 'royal_night',
    headerGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF1B2452), Color(0xFF141B3F)],
    ),
    navGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF1A2142), Color(0xFF111735)],
    ),
    accent: AppColors.gold500,
    pageBackground: AppGradients.pageBackground,
  );

  /// Skin Ramadan/Aïd : vert profond + or (capture 1). Servira à valider que
  /// le système d'habillage fonctionne (bascule dans les réglages, Phase 2).
  static const SeasonalSkin ramadan = SeasonalSkin(
    name: 'ramadan',
    headerGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0E3B2E), Color(0xFF0A2B22)],
    ),
    navGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF11332A), Color(0xFF0B241D)],
    ),
    accent: AppColors.gold400,
    pageBackground: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF103528), Color(0xFF081C15)],
      stops: [0, 0.35],
    ),
  );

  @override
  SeasonalSkin copyWith({
    String? name,
    Gradient? headerGradient,
    Gradient? navGradient,
    Color? accent,
    Gradient? pageBackground,
  }) {
    return SeasonalSkin(
      name: name ?? this.name,
      headerGradient: headerGradient ?? this.headerGradient,
      navGradient: navGradient ?? this.navGradient,
      accent: accent ?? this.accent,
      pageBackground: pageBackground ?? this.pageBackground,
    );
  }

  @override
  SeasonalSkin lerp(ThemeExtension<SeasonalSkin>? other, double t) {
    if (other is! SeasonalSkin) return this;
    return SeasonalSkin(
      name: t < 0.5 ? name : other.name,
      headerGradient: Gradient.lerp(headerGradient, other.headerGradient, t)!,
      navGradient: Gradient.lerp(navGradient, other.navGradient, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      pageBackground: Gradient.lerp(pageBackground, other.pageBackground, t)!,
    );
  }
}
