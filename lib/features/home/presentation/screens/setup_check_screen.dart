import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Écran placeholder de la **Phase 0** — sera remplacé par le vrai Accueil.
///
/// Son seul rôle : vérifier visuellement que la fondation fonctionne :
/// - Dark Mode (fond nuit) ;
/// - texte **arabe** rendu en police Cairo ;
/// - mise en page **RTL** (l'icône doit apparaître à droite du texte).
class SetupCheckScreen extends StatelessWidget {
  /// Crée l'écran de vérification du setup.
  const SetupCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // En RTL, cette icône (premier enfant) doit s'afficher À DROITE.
              const Icon(
                Icons.check_circle,
                color: Color(0xFFE6B450),
                size: 32,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  l10n.phase0Placeholder,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
