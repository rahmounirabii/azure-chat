import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Thème global de l'application — **Dark Mode opulent** uniquement.
///
/// ⚠️ Version minimale de Phase 0 : elle prouve que la chaîne
/// (dark + police arabe Cairo + Material 3) fonctionne. Les vrais design
/// tokens (palette complète or/joaillerie, tiers de rang, espacements, glow,
/// thèmes saisonniers) arrivent en **Phase 1** dans `core/theme/`.
abstract final class AppTheme {
  /// Fond nuit profond (bleu nuit, pas noir pur) — cf. captures de référence.
  static const Color _bg900 = Color(0xFF0E1430);

  /// Surface des cartes, légèrement plus claire que le fond.
  static const Color _surface = Color(0xFF1A2142);

  /// Or/ambre — accent premium central de l'identité visuelle.
  static const Color _gold500 = Color(0xFFE6B450);

  /// Construit le thème sombre de l'app.
  static ThemeData dark() {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _gold500,
        brightness: Brightness.dark,
        surface: _surface,
      ),
      scaffoldBackgroundColor: _bg900,
    );

    // Cairo sur toute l'échelle typographique (lisibilité arabe soignée).
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    );
  }
}
