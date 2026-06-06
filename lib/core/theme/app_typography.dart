import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Échelle typographique (design tokens de texte).
///
/// Police : **Cairo** (bundlée en assets, poids 400/600/700/800), lisible et
/// élégante en arabe comme en latin. Les hauteurs de ligne sont légèrement
/// augmentées : l'arabe a besoin d'air vertical (hampes hautes/basses).
abstract final class AppTypography {
  /// Famille de police principale (doit correspondre à `pubspec.yaml`).
  static const String fontFamily = 'Cairo';

  /// Display — gros chiffres, célébrations, splash.
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: AppColors.textHigh,
  );

  /// H1 — titres d'écrans.
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.35,
    color: AppColors.textHigh,
  );

  /// H2 — titres de sections.
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 21,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.textHigh,
  );

  /// Title — titres de cartes, noms de salons.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.textHigh,
  );

  /// Body — texte courant.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textHigh,
  );

  /// Body emphase — texte courant accentué (semi-bold).
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: AppColors.textHigh,
  );

  /// Caption — métadonnées, compteurs, sous-titres de cartes.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textMedium,
  );

  /// Overline — étiquettes, tags, libellés de badges.
  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.4,
    color: AppColors.textMedium,
  );
}
