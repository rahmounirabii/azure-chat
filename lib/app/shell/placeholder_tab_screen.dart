import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:flutter/material.dart';

/// Écran provisoire des onglets pas encore construits (Activités, Messages,
/// Moi) — un état « قريباً » soigné, jamais d'écran nu.
class PlaceholderTabScreen extends StatelessWidget {
  /// Crée le placeholder avec l'icône de l'onglet.
  const PlaceholderTabScreen({required this.icon, super.key});

  /// Icône illustrative de l'onglet.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: EmptyStateView(
            icon: icon,
            title: l10n.comingSoon,
            subtitle: l10n.comingSoonSubtitle,
          ),
        ),
      ),
    );
  }
}
