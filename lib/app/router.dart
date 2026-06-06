import 'package:azure_chat/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chemins nommés de l'application.
///
/// Les routes des features (auth, salon, profil, …) seront ajoutées au fur et
/// à mesure des phases ; chaque feature déclare ses écrans, le routeur les
/// assemble ici.
abstract final class AppRoutes {
  /// Accueil. En Phase 1 il pointe sur le catalogue du design system ;
  /// la coquille réelle (OrnateBottomNav) le remplacera en Phase 2 et le
  /// catalogue deviendra une route de dev dédiée.
  static const String home = '/';

  /// Catalogue interne du design system (storybook de dev).
  static const String catalog = '/dev/catalog';
}

/// Fournit le routeur global (go_router) de l'application.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        builder: (context, state) => const CatalogScreen(),
      ),
    ],
  );
});
