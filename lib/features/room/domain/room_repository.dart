import 'package:azure_chat/features/room/domain/room.dart';

/// Filtre de catégorie de l'accueil (méta-filtres + catégories réelles).
enum RoomFilter {
  /// Recommandé (défaut — tout).
  recommended,

  /// Salons récents.
  newest,

  /// Salons les plus peuplés.
  popular,

  /// Catégorie fête.
  party,

  /// Catégorie musique.
  music,

  /// Catégorie jeux.
  games,
}

/// Accès aux salons — **interface** dont dépend l'UI.
///
/// Implémentations : `MockRoomRepository` (phase maquette, données fictives)
/// puis `RemoteRoomRepository` (API réelle) sans toucher à l'UI.
// ignore: one_member_abstracts — l'interface grandira en D4 (détail, sièges).
abstract interface class RoomRepository {
  /// Récupère une page de salons selon les filtres.
  ///
  /// [page] commence à 0 ; renvoie une liste vide quand il n'y a plus rien.
  Future<List<Room>> fetchRooms({
    required int page,
    RoomFilter filter = RoomFilter.recommended,
    String? countryCode,
  });
}
