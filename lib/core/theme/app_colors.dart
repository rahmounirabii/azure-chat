import 'package:flutter/material.dart';

/// Palette brute de l'application (design tokens de couleur).
///
/// Source : `docs/UX_UI_SPEC.md` §B + les 2 captures de `design/references/`.
/// Règle : **aucun écran n'utilise de couleur en dur** — tout passe par ces
/// tokens (directement ou via le thème), sinon la cohérence visuelle et les
/// thèmes saisonniers sont impossibles.
abstract final class AppColors {
  // ─── Fonds (Dark Mode bleu nuit, jamais noir pur — cf. capture 2) ───

  /// Fond le plus profond de l'app (arrière-plan des écrans).
  static const Color bg900 = Color(0xFF0B1026);

  /// Fond secondaire (zones légèrement surélevées, bandeaux).
  static const Color bg800 = Color(0xFF111735);

  /// Surface des cartes et tuiles.
  static const Color surface = Color(0xFF1A2142);

  /// Surface surélevée (bottom sheets, dialogs, menus).
  static const Color surfaceElevated = Color(0xFF232B52);

  // ─── Or / ambre — accent premium central ───

  /// Or principal (boutons premium, bordures, icônes actives).
  static const Color gold500 = Color(0xFFE6B450);

  /// Or clair (hauts de gradients, reflets).
  static const Color gold400 = Color(0xFFF2C94C);

  /// Or profond (bas de gradients, ombres dorées).
  static const Color gold600 = Color(0xFFC8923A);

  // ─── Joaillerie par domaine (cf. UX_UI_SPEC §B) ───

  /// CP / couples — magenta joaillerie.
  static const Color cpMagenta = Color(0xFFFF3D77);

  /// Wealth / richesse — cyan joaillerie.
  static const Color wealthCyan = Color(0xFF3DA9FC);

  /// Premium / VIP — violet.
  static const Color premiumViolet = Color(0xFF8A5CF6);

  /// Charme — rose doré.
  static const Color charmRoseGold = Color(0xFFE8909C);

  // ─── Tiers de rang (bronze → argent → or → diamant) ───

  /// Tier bronze.
  static const Color tierBronze = Color(0xFFCD7F32);

  /// Tier argent.
  static const Color tierSilver = Color(0xFFC0C0C0);

  /// Tier or.
  static const Color tierGold = Color(0xFFFFD700);

  /// Teinte de base du tier diamant (s'utilise en gradient, voir
  /// [AppGradients.diamond]).
  static const Color tierDiamond = Color(0xFF7FE3F0);

  // ─── Sémantique ───

  /// Succès (validation, gain).
  static const Color success = Color(0xFF4CC38A);

  /// Avertissement.
  static const Color warning = Color(0xFFF5A524);

  /// Erreur / danger (kick, suppression).
  static const Color error = Color(0xFFE5484D);

  /// Information.
  static const Color info = Color(0xFF52A9FF);

  // ─── Genre & présence ───

  /// Badge homme.
  static const Color male = Color(0xFF4D9DE0);

  /// Badge femme.
  static const Color female = Color(0xFFFF7BA9);

  /// Point « en ligne ».
  static const Color online = Color(0xFF4CC38A);

  /// Point « hors ligne ».
  static const Color offline = Color(0xFF6B7194);

  // ─── Texte (contraste AA sur fond nuit) ───

  /// Texte principal.
  static const Color textHigh = Color(0xFFF4F6FF);

  /// Texte secondaire.
  static const Color textMedium = Color(0xFFA9B0D6);

  /// Texte désactivé / placeholders.
  static const Color textDisabled = Color(0xFF5C6285);

  // ─── Divers ───

  /// Traits de séparation discrets sur surfaces.
  static const Color outline = Color(0xFF2E3663);
}

/// Gradients récurrents (premium, tiers, fonds) — toujours réutiliser ceux-ci
/// plutôt que d'en recréer dans les écrans.
abstract final class AppGradients {
  /// Gradient or premium (boutons, bannières, cadres or).
  static const LinearGradient gold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.gold400, AppColors.gold500, AppColors.gold600],
  );

  /// Gradient diamant (tier le plus prestigieux — reflets froids).
  static const LinearGradient diamond = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB3F4FF), Color(0xFF7FE3F0), Color(0xFFB89BFF)],
  );

  /// Gradient bronze (tier).
  static const LinearGradient bronze = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE0A368), AppColors.tierBronze, Color(0xFF9C5F22)],
  );

  /// Gradient argent (tier).
  static const LinearGradient silver = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE8E8E8), AppColors.tierSilver, Color(0xFF8E8E8E)],
  );

  /// Gradient CP (cartes classement couples).
  static const LinearGradient cp = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B9A), AppColors.cpMagenta, Color(0xFFC2185B)],
  );

  /// Gradient Wealth (cartes classement richesse).
  static const LinearGradient wealth = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6FC3FF), AppColors.wealthCyan, Color(0xFF1B6FC9)],
  );

  /// Gradient VIP / premium (violet).
  static const LinearGradient vip = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFAD8BFF), AppColors.premiumViolet, Color(0xFF5C35C9)],
  );

  /// Fond de page : nuit profonde avec une légère montée de bleu en haut
  /// (donne de la profondeur sans éclaircir l'écran).
  static const LinearGradient pageBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF141B3F), AppColors.bg900],
    stops: [0, 0.35],
  );
}
