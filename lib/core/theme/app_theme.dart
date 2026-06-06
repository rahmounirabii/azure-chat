import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:flutter/material.dart';

/// Assemble le [ThemeData] global — **Dark Mode opulent** uniquement.
///
/// Tout composant Material utilisé tel quel (dialogs, snackbars, inputs…)
/// doit déjà « tomber juste » grâce à ce thème ; les composants ornés
/// spécifiques (cadres, badges) vivent dans `core/widgets/`.
abstract final class AppTheme {
  /// Construit le thème sombre avec l'habillage saisonnier [skin].
  static ThemeData dark({SeasonalSkin skin = SeasonalSkin.royalNight}) {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold500,
      onPrimary: Color(0xFF231A05),
      secondary: AppColors.premiumViolet,
      onSecondary: AppColors.textHigh,
      surface: AppColors.surface,
      onSurface: AppColors.textHigh,
      surfaceContainerHighest: AppColors.surfaceElevated,
      onSurfaceVariant: AppColors.textMedium,
      error: AppColors.error,
      onError: AppColors.textHigh,
      outline: AppColors.outline,
    );

    const textTheme = TextTheme(
      displayLarge: AppTypography.display,
      headlineLarge: AppTypography.h1,
      headlineMedium: AppTypography.h2,
      titleLarge: AppTypography.title,
      titleMedium: AppTypography.bodyStrong,
      bodyLarge: AppTypography.body,
      bodyMedium: AppTypography.body,
      bodySmall: AppTypography.caption,
      labelLarge: AppTypography.bodyStrong,
      labelMedium: AppTypography.caption,
      labelSmall: AppTypography.overline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.bg900,
      splashFactory: InkRipple.splashFactory,
      extensions: [skin],

      // AppBar : fond transparent par défaut — chaque écran pose son fond
      // (gradient saisonnier) derrière.
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.h2,
        iconTheme: IconThemeData(color: AppColors.textHigh),
      ),

      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: AppTypography.h2,
        contentTextStyle: AppTypography.body,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceElevated,
        modalBackgroundColor: AppColors.surfaceElevated,
        showDragHandle: true,
        dragHandleColor: AppColors.outline,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: AppTypography.body,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg800,
        hintStyle: AppTypography.body.copyWith(color: AppColors.textDisabled),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.gold500, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bg800,
        selectedColor: AppColors.gold500,
        labelStyle: AppTypography.caption.copyWith(color: AppColors.textHigh),
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),

      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.gold400,
        unselectedLabelColor: AppColors.textMedium,
        labelStyle: AppTypography.bodyStrong,
        unselectedLabelStyle: AppTypography.body,
        indicatorColor: AppColors.gold500,
        dividerColor: Colors.transparent,
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.outline,
        thickness: 0.5,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.gold500,
        linearTrackColor: AppColors.bg800,
      ),

      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textMedium,
        textColor: AppColors.textHigh,
      ),
    );
  }
}
