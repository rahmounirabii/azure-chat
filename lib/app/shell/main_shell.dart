import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/app/shell/ornate_bottom_nav.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:azure_chat/features/room/presentation/widgets/create_room_sheet.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_pip_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Coquille principale (D2) : 5 onglets sous OrnateBottomNav + mini-lecteur
/// PiP du salon en cours.
///
/// Le bouton central « غرفة » ouvrira « mon salon / créer un salon » (D4) ;
/// en attendant il informe que c'est en construction.
class MainShell extends ConsumerWidget {
  /// Crée la coquille autour de la branche active du routeur.
  const MainShell({required this.navigationShell, super.key});

  /// Conteneur des branches de la navigation (go_router).
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(roomSessionProvider);
    // 4 branches (accueil, activités, messages, moi) pour 5 emplacements de
    // nav : l'emplacement 2 est le bouton central « salon », hors branches.
    final branch = navigationShell.currentIndex;
    final navIndex = branch < 2 ? branch : branch + 1;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session != null)
            RoomPipBar(
              room: session.room,
              // Rouvre le salon en plein écran.
              onTap: () => context.push(AppRoutes.room),
              onClose: () =>
                  ref.read(roomSessionProvider.notifier).leave(),
            ),
          OrnateBottomNav(
            currentIndex: navIndex,
            items: [
              OrnateNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: l10n.navHome,
              ),
              OrnateNavItem(
                icon: Icons.celebration_outlined,
                activeIcon: Icons.celebration,
                label: l10n.navActivities,
              ),
              OrnateNavItem(
                icon: Icons.mic,
                activeIcon: Icons.mic,
                label: l10n.navRoom,
              ),
              OrnateNavItem(
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
                label: l10n.navMessages,
              ),
              OrnateNavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: l10n.navMe,
              ),
            ],
            onTap: (index) {
              if (index == 2) {
                // Créer mon salon (je deviens hôte).
                unawaited(showCreateRoomSheet(context));
                return;
              }
              // Les branches du shell ignorent l'emplacement central.
              final target = index > 2 ? index - 1 : index;
              navigationShell.goBranch(
                target,
                initialLocation: target == navigationShell.currentIndex,
              );
            },
          ),
        ],
      ),
    );
  }
}
