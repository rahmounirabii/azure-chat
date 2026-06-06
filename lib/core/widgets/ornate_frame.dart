import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Tiers de prestige des cadres ornés (du plus modeste au plus prestigieux).
///
/// C'est LA hiérarchie visuelle de l'app (cf. captures de référence) : plus
/// le tier est haut, plus le cadre est riche (gradient + lueur).
enum FrameTier {
  /// Bronze — premier palier décoré.
  bronze,

  /// Argent.
  silver,

  /// Or — palier premium (lueur dorée).
  gold,

  /// Diamant — palier maximal (gradient froid + lueur).
  diamond;

  /// Gradient de bordure du tier.
  Gradient get gradient => switch (this) {
        FrameTier.bronze => AppGradients.bronze,
        FrameTier.silver => AppGradients.silver,
        FrameTier.gold => AppGradients.gold,
        FrameTier.diamond => AppGradients.diamond,
      };

  /// Lueur du tier (nulle pour bronze/argent : la lueur est réservée au
  /// premium).
  List<BoxShadow> get glow => switch (this) {
        FrameTier.bronze || FrameTier.silver => const [],
        FrameTier.gold => AppShadows.goldGlow,
        FrameTier.diamond => AppShadows.diamondGlow,
      };
}

/// Cadre orné hiérarchique — composant central du design system.
///
/// Entoure n'importe quel contenu (couverture de salon, avatar, carte de
/// classement) d'une bordure en gradient + lueur selon le [tier]. Utilisé
/// partout où le prestige doit se voir : RoomCard, avatars, podiums…
///
/// ```dart
/// OrnateFrame(
///   tier: FrameTier.gold,
///   child: Image(...),
/// )
/// ```
class OrnateFrame extends StatelessWidget {
  /// Crée un cadre orné rectangulaire (coins arrondis [radius]).
  const OrnateFrame({
    required this.tier,
    required this.child,
    this.radius = AppRadius.lg,
    this.borderWidth = 2,
    super.key,
  }) : isCircle = false;

  /// Crée un cadre orné circulaire (avatars).
  const OrnateFrame.circle({
    required this.tier,
    required this.child,
    this.borderWidth = 2,
    super.key,
  })  : isCircle = true,
        radius = 0;

  /// Tier de prestige (détermine gradient + lueur).
  final FrameTier tier;

  /// Contenu encadré.
  final Widget child;

  /// Rayon des coins (ignoré en mode cercle).
  final double radius;

  /// Épaisseur de la bordure ornée.
  final double borderWidth;

  /// Vrai si le cadre est circulaire (avatars).
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    // Le tier diamant est légèrement plus épais : il doit dominer visuellement.
    final width = tier == FrameTier.diamond ? borderWidth + 0.5 : borderWidth;

    final decoration = BoxDecoration(
      gradient: tier.gradient,
      boxShadow: tier.glow,
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(radius),
    );

    final inner = isCircle
        ? ClipOval(child: child)
        : ClipRRect(
            // Le rayon intérieur est réduit de l'épaisseur de bordure pour
            // que les courbes intérieure/extérieure restent parallèles.
            borderRadius: BorderRadius.circular(radius - width),
            child: child,
          );

    return DecoratedBox(
      decoration: decoration,
      child: Padding(padding: EdgeInsets.all(width), child: inner),
    );
  }
}
