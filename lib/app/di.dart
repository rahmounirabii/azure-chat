/// Injection de dépendances (providers Riverpod racine).
///
/// C'est ici — et uniquement ici — que l'on choisit quelle implémentation de
/// chaque repository est injectée dans l'UI :
///
/// - **Phase maquette (actuelle)** : `Mock*Repository` (données fictives).
/// - **Phases de câblage** : `Remote*Repository` (API/SDK), sans toucher à
///   l'UI ni au domaine.
///
/// Exemple (à venir en Phase 2) :
/// ```dart
/// final roomRepositoryProvider = Provider<RoomRepository>(
///   (ref) => MockRoomRepository(),
/// );
/// ```
library;
