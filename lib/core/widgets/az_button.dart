import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:flutter/material.dart';

/// Variantes du bouton de l'app.
enum AzButtonVariant {
  /// Gradient or + lueur — action principale (recharger, envoyer, suivre).
  primary,

  /// Contour or sur fond transparent — action secondaire.
  secondary,

  /// Texte seul — action discrète (annuler, plus tard).
  ghost,

  /// Rouge — action destructive (kick, supprimer).
  danger,
}

/// Bouton standard de l'app, avec micro-interaction d'échelle au press 🎞️.
///
/// Hauteur 48 px (tap target ≥ 44 px, exigence accessibilité). Toujours
/// utiliser ce bouton — jamais ElevatedButton/TextButton stylés à la main.
class AzButton extends StatefulWidget {
  /// Crée un bouton [variant] avec le libellé [label].
  const AzButton({
    required this.label,
    required this.onPressed,
    this.variant = AzButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.dense = false,
    super.key,
  });

  /// Variante compacte (hauteur 36, padding réduit) pour les cartes/grilles.
  final bool dense;

  /// Libellé du bouton.
  final String label;

  /// Callback au tap — `null` rend le bouton désactivé (grisé).
  final VoidCallback? onPressed;

  /// Variante visuelle.
  final AzButtonVariant variant;

  /// Icône optionnelle, affichée côté début (start, RTL-aware).
  final IconData? icon;

  /// Vrai pour occuper toute la largeur disponible.
  final bool expand;

  @override
  State<AzButton> createState() => _AzButtonState();
}

class _AzButtonState extends State<AzButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  Gradient? get _gradient {
    if (!_enabled) return null;
    return switch (widget.variant) {
      AzButtonVariant.primary => AppGradients.gold,
      _ => null,
    };
  }

  Color? get _flatColor {
    if (!_enabled) return AppColors.bg800;
    return switch (widget.variant) {
      AzButtonVariant.danger => AppColors.error,
      _ => null,
    };
  }

  Color get _foreground {
    if (!_enabled) return AppColors.textDisabled;
    return switch (widget.variant) {
      // Texte sombre sur l'or : contraste AA.
      AzButtonVariant.primary => const Color(0xFF231A05),
      AzButtonVariant.danger => AppColors.textHigh,
      AzButtonVariant.secondary || AzButtonVariant.ghost => AppColors.gold400,
    };
  }

  BoxBorder? get _border {
    if (_enabled && widget.variant == AzButtonVariant.secondary) {
      return Border.all(color: AppColors.gold500, width: 1.2);
    }
    return null;
  }

  List<BoxShadow>? get _glow {
    if (_enabled && widget.variant == AzButtonVariant.primary) {
      return AppShadows.goldGlow;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.pill);

    final textStyle = (widget.dense
            ? AppTypography.caption.copyWith(fontWeight: FontWeight.w700)
            : AppTypography.bodyStrong)
        .copyWith(color: _foreground);

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: widget.dense ? 15 : 18, color: _foreground),
          const SizedBox(width: AppSpacing.xs),
        ],
        // Flexible + ellipsis : un libellé long ne déborde jamais.
        Flexible(
          child: Text(
            widget.label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return AnimatedScale(
      // Micro-interaction : le bouton « répond » sous le doigt.
      scale: _pressed ? 0.96 : 1,
      duration: AppMotion.micro,
      curve: AppMotion.standard,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _gradient,
          color: _flatColor,
          borderRadius: radius,
          border: _border,
          boxShadow: _glow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onPressed == null
                ? null
                : () {
                    Feel.tap();
                    widget.onPressed!();
                  },
            borderRadius: radius,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: Container(
              height: widget.dense ? 36 : 48,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: widget.dense ? AppSpacing.md : AppSpacing.xl,
              ),
              alignment: Alignment.center,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton-icône circulaire (actions de barre : partager, fermer, réglages).
///
/// Tap target de 44 px minimum, fond discret, ripple.
class AzIconButton extends StatelessWidget {
  /// Crée un bouton-icône.
  const AzIconButton({
    required this.icon,
    required this.onPressed,
    this.color,
    this.size = 44,
    super.key,
  });

  /// Icône affichée.
  final IconData icon;

  /// Callback au tap.
  final VoidCallback? onPressed;

  /// Couleur de l'icône (texte haut par défaut).
  final Color? color;

  /// Diamètre du bouton (≥ 44 px pour l'accessibilité).
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bg800,
        shape: BoxShape.circle,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  Feel.tap();
                  onPressed!();
                },
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: 20, color: color ?? AppColors.textHigh),
          ),
        ),
      ),
    );
  }
}
