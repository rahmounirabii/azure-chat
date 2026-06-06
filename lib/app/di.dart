/// Injection de dépendances (providers Riverpod racine).
///
/// C'est ici — et uniquement ici — que l'on choisit quelle implémentation de
/// chaque repository est injectée dans l'UI :
///
/// - **Phase maquette (actuelle)** : `Mock*Repository` (données fictives).
/// - **Phases de câblage** : `Remote*Repository` (API/SDK), sans toucher à
///   l'UI ni au domaine.
library;

import 'package:azure_chat/features/home/data/mock_home_repository.dart';
import 'package:azure_chat/features/home/domain/home_repository.dart';
import 'package:azure_chat/features/room/data/mock_room_repository.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Accès aux salons (mock en phase maquette).
final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => const MockRoomRepository(),
);

/// Accès au contenu de l'accueil (mock en phase maquette).
final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => const MockHomeRepository(),
);
