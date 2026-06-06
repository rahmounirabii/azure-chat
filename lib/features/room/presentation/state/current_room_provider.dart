import 'package:azure_chat/features/room/domain/room.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Salon « en cours d'écoute » (mini-lecteur PiP au-dessus de la nav).
///
/// Mock en phase maquette : entrer dans un salon le définit, la croix du
/// mini-lecteur le vide. En phase audio réelle, il suivra la session SDK.
class CurrentRoomNotifier extends Notifier<Room?> {
  @override
  Room? build() => null;

  /// Définit le salon en cours (affiche le mini-lecteur).
  // ignore: use_setters_to_change_properties — sémantique métier « entrer ».
  void enter(Room room) => state = room;

  /// Quitte le salon (masque le mini-lecteur).
  void leave() => state = null;
}

/// Salon en cours d'écoute, ou `null`.
final currentRoomProvider = NotifierProvider<CurrentRoomNotifier, Room?>(
  CurrentRoomNotifier.new,
);
