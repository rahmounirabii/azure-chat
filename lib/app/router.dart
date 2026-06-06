import 'package:azure_chat/app/shell/main_shell.dart';
import 'package:azure_chat/app/shell/placeholder_tab_screen.dart';
import 'package:azure_chat/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:azure_chat/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chemins nommés de l'application.
///
/// Les routes des features (auth, salon, profil, …) seront ajoutées au fur et
/// à mesure des phases ; chaque feature déclare ses écrans, le routeur les
/// assemble ici.
abstract final class AppRoutes {
  /// Accueil & découverte (onglet 1).
  static const String home = '/';

  /// Activités & événements (onglet 2).
  static const String activities = '/activities';

  /// Messages (onglet 3).
  static const String messages = '/messages';

  /// Mon profil (onglet 4).
  static const String me = '/me';

  /// Catalogue interne du design system (storybook de dev).
  static const String catalog = '/dev/catalog';
}

/// Fournit le routeur global (go_router) de l'application.
///
/// La coquille [MainShell] (OrnateBottomNav + PiP) enveloppe 4 branches à
/// pile indépendante ; le catalogue reste accessible hors coquille.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.activities,
                builder: (context, state) => const PlaceholderTabScreen(
                  icon: Icons.celebration_outlined,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (context, state) => const PlaceholderTabScreen(
                  icon: Icons.chat_bubble_outline,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.me,
                builder: (context, state) =>
                    const PlaceholderTabScreen(icon: Icons.person_outline),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.catalog,
        builder: (context, state) => const CatalogScreen(),
      ),
    ],
  );
});
