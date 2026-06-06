import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Avatar de l'app : image (ou initiales en repli), cadre orné optionnel par
/// tier, point de présence en ligne.
///
/// En phase maquette les avatars sont surtout des initiales colorées (aucune
/// dépendance réseau) ; `imageUrl` est déjà supporté pour le câblage réel.
class AppAvatar extends StatelessWidget {
  /// Crée un avatar.
  const AppAvatar({
    required this.initials,
    this.imageUrl,
    this.size = 48,
    this.frameTier,
    this.showOnlineDot = false,
    this.isOnline = false,
    super.key,
  });

  /// Initiales de repli (1-2 caractères, arabe ou latin).
  final String initials;

  /// URL d'image optionnelle (chargée avec cache).
  final String? imageUrl;

  /// Diamètre de l'avatar (hors cadre).
  final double size;

  /// Cadre orné optionnel (prestige du propriétaire).
  final FrameTier? frameTier;

  /// Vrai pour afficher le point de présence.
  final bool showOnlineDot;

  /// État de présence (vert en ligne / gris hors ligne).
  final bool isOnline;

  /// Couleur de fond stable dérivée des initiales (les mêmes initiales
  /// donnent toujours la même couleur — la maquette paraît cohérente).
  Color get _fallbackColor {
    const palette = [
      AppColors.premiumViolet,
      AppColors.wealthCyan,
      AppColors.cpMagenta,
      AppColors.charmRoseGold,
      AppColors.success,
      AppColors.warning,
    ];
    return palette[initials.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    Widget core = SizedBox(
      width: size,
      height: size,
      child: imageUrl != null
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => _initialsCircle(),
              placeholder: (_, _) => _initialsCircle(),
            )
          : _initialsCircle(),
    );

    core = frameTier != null
        ? OrnateFrame.circle(tier: frameTier!, child: core)
        : ClipOval(child: core);

    if (!showOnlineDot) return core;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        core,
        // Point de présence côté bas-début (RTL-aware).
        PositionedDirectional(
          bottom: 0,
          start: 0,
          child: Container(
            width: size * 0.26,
            height: size * 0.26,
            decoration: BoxDecoration(
              color: isOnline ? AppColors.online : AppColors.offline,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.bg900, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _initialsCircle() {
    return ColoredBox(
      color: _fallbackColor,
      child: Center(
        child: Text(
          initials,
          style: AppTypography.bodyStrong.copyWith(
            color: AppColors.textHigh,
            fontSize: size * 0.36,
          ),
        ),
      ),
    );
  }
}
