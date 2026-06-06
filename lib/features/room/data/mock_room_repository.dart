import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:azure_chat/mock/mock_rooms.dart';

/// Implémentation **mock** de [RoomRepository] (phase maquette).
///
/// Sert les salons fictifs avec un léger délai artificiel pour rendre les
/// skeletons/états de chargement visibles et juger le « feel » réel.
class MockRoomRepository implements RoomRepository {
  /// Crée le repository mock.
  const MockRoomRepository();

  static const _pageSize = 8;
  static const _maxPages = 3;

  @override
  Future<List<Room>> fetchRooms({
    required int page,
    RoomFilter filter = RoomFilter.recommended,
    String? countryCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));

    var rooms = MockRooms.all.where(
      (r) => countryCode == null || r.countryCode == countryCode,
    );

    rooms = switch (filter) {
      RoomFilter.recommended => rooms,
      RoomFilter.newest => rooms.toList().reversed,
      RoomFilter.popular =>
        rooms.where((r) => r.participantCount >= 300),
      RoomFilter.party => rooms.where((r) => r.category == RoomCategory.party),
      RoomFilter.music => rooms.where((r) => r.category == RoomCategory.music),
      RoomFilter.games => rooms.where((r) => r.category == RoomCategory.games),
    };

    final list = rooms.toList();
    // Pagination mock : on recycle le catalogue sur _maxPages pages pour
    // que le scroll infini soit démontrable.
    if (page >= _maxPages) return const [];
    final start = page * _pageSize;
    if (start >= list.length) {
      // Page « recyclée » : mêmes salons, ids suffixés pour rester uniques.
      final cycled = list.take(_pageSize).toList();
      return [
        for (final r in cycled) r.copyWith(id: '${r.id}-p$page'),
      ];
    }
    return list.skip(start).take(_pageSize).toList();
  }
}
