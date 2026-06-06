import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo « G » officiel de Google (SVG canonique 4 couleurs).
///
/// Embarqué en chaîne : pas d'asset réseau, rendu net à toute taille.
const _googleLogoSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
<path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
<path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
<path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
<path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
</svg>
''';

/// Fournisseurs sociaux supportés.
enum SocialProvider {
  /// Google — pastille blanche, « G » multicolore officiel.
  google,

  /// Facebook — pastille bleu #1877F2 officiel, « f » blanc.
  facebook,

  /// Apple — pastille blanche, pomme noire (guidelines Apple).
  apple,
}

/// Pastille de connexion sociale aux **couleurs officielles de la marque**
/// (exigence UX : reconnaissance immédiate du fournisseur).
///
/// Tap target 56 px, ripple, ombre discrète sur fond nuit.
class SocialCircleButton extends StatelessWidget {
  /// Crée la pastille pour [provider].
  const SocialCircleButton({
    required this.provider,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  /// Fournisseur (détermine couleurs + logo).
  final SocialProvider provider;

  /// Callback au tap.
  final VoidCallback? onPressed;

  /// Libellé d'accessibilité (lecteur d'écran).
  final String? semanticLabel;

  static const _facebookBlue = Color(0xFF1877F2);

  Color get _background => switch (provider) {
        SocialProvider.google || SocialProvider.apple => Colors.white,
        SocialProvider.facebook => _facebookBlue,
      };

  Widget get _logo => switch (provider) {
        SocialProvider.google => SvgPicture.string(
            _googleLogoSvg,
            width: 24,
            height: 24,
          ),
        SocialProvider.facebook =>
          const Icon(Icons.facebook, size: 30, color: Colors.white),
        SocialProvider.apple =>
          const Icon(Icons.apple, size: 28, color: Colors.black),
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _background,
          shape: BoxShape.circle,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Center(child: _logo),
            ),
          ),
        ),
      ),
    );
  }
}

/// Séparateur « ─── أو ─── » entre la connexion principale et les pastilles.
class OrDivider extends StatelessWidget {
  /// Crée le séparateur avec son [label].
  const OrDivider({required this.label, super.key});

  /// Texte central (ex. « أو المتابعة عبر »).
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.outline)),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textDisabled),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.outline)),
      ],
    );
  }
}
