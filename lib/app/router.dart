import 'package:azure_chat/features/home/presentation/screens/setup_check_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chemins nommés de l'application.
///
/// Les routes des features (auth, salon, profil, …) seront ajoutées au fur et
/// à mesure des phases ; chaque feature déclare ses écrans, le routeur les
/// assemble ici.
abstract final class AppRoutes {
  /// Écran de vérification du setup (placeholder de la Phase 0).
  static const String home = '/';
}

/// Fournit le routeur global (go_router) de l'application.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const SetupCheckScreen(),
      ),
    ],
  );
});
