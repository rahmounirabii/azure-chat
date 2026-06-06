import 'package:flutter/material.dart';

/// Espacements — grille de 4 px (design tokens).
///
/// Toujours utiliser ces constantes (jamais de valeurs magiques) pour que
/// les rythmes verticaux/horizontaux restent cohérents entre écrans.
abstract final class AppSpacing {
  /// 4 px — espacement minimal (entre icône et libellé d'un badge).
  static const double xs = 4;

  /// 8 px — espacement serré (entre chips, dans une rangée de badges).
  static const double sm = 8;

  /// 12 px — espacement intermédiaire (padding interne des cartes).
  static const double md = 12;

  /// 16 px — espacement standard (marges d'écran, entre cartes).
  static const double lg = 16;

  /// 24 px — espacement large (entre sections).
  static const double xl = 24;

  /// 32 px — espacement très large (haut de page, blocs majeurs).
  static const double xxl = 32;
}

/// Rayons de coins (design tokens).
abstract final class AppRadius {
  /// 8 px — petits éléments (chips, badges).
  static const double sm = 8;

  /// 12 px — cartes standard.
  static const double md = 12;

  /// 16 px — grandes cartes (salons, bannières).
  static const double lg = 16;

  /// 24 px — bottom sheets, panneaux.
  static const double xl = 24;

  /// Pilule (boutons, tags arrondis).
  static const double pill = 999;
}

/// Ombres et lueurs (design tokens d'élévation).
///
/// En Dark Mode, l'élévation se lit moins par l'ombre que par la **lueur**
/// (glow). Le glow doré est réservé aux éléments premium.
abstract final class AppShadows {
  /// Ombre discrète des cartes sur fond nuit.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x66000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Ombre des éléments surélevés (sheets, dialogs).
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x99000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Lueur dorée — boutons premium, cadres or.
  static const List<BoxShadow> goldGlow = [
    BoxShadow(
      color: Color(0x59E6B450),
      blurRadius: 16,
      spreadRadius: 1,
    ),
  ];

  /// Lueur diamant — tier le plus prestigieux.
  static const List<BoxShadow> diamondGlow = [
    BoxShadow(
      color: Color(0x4D7FE3F0),
      blurRadius: 18,
      spreadRadius: 1,
    ),
  ];

  /// Lueur VIP (violet).
  static const List<BoxShadow> vipGlow = [
    BoxShadow(
      color: Color(0x4D8A5CF6),
      blurRadius: 14,
      spreadRadius: 1,
    ),
  ];
}

/// Durées et courbes d'animation (design tokens de motion).
///
/// Cf. `docs/UX_UI_SPEC.md` §B « Motion » : micro 120-200 ms, transitions
/// 250-350 ms, célébrations 600-1200 ms.
abstract final class AppMotion {
  /// Micro-interaction (pressed, toggle) : 150 ms.
  static const Duration micro = Duration(milliseconds: 150);

  /// Transition standard (navigation, apparition) : 300 ms.
  static const Duration transition = Duration(milliseconds: 300);

  /// Célébration (cadeau, level-up) : 900 ms.
  static const Duration celebration = Duration(milliseconds: 900);

  /// Courbe standard.
  static const Curve standard = Curves.easeOutCubic;

  /// Ressort léger pour les éléments ludiques.
  static const Curve playful = Curves.easeOutBack;
}
