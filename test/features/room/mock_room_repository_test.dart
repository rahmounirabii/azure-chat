import 'package:azure_chat/features/room/data/mock_room_repository.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repo = MockRoomRepository();

  group('MockRoomRepository', () {
    test('pagine et finit par s’épuiser', () async {
      final p0 = await repo.fetchRooms(page: 0);
      final p1 = await repo.fetchRooms(page: 1);
      final p3 = await repo.fetchRooms(page: 3);
      expect(p0, isNotEmpty);
      expect(p1, isNotEmpty);
      expect(p0.first.id, isNot(p1.first.id));
      expect(p3, isEmpty, reason: 'fin de pagination');
    });

    test('filtre par pays', () async {
      final rooms = await repo.fetchRooms(page: 0, countryCode: 'SA');
      expect(rooms, isNotEmpty);
      expect(rooms.every((r) => r.countryCode == 'SA'), isTrue);
    });

    test('filtre « populaire » ne garde que les salons peuplés', () async {
      final rooms =
          await repo.fetchRooms(page: 0, filter: RoomFilter.popular);
      expect(rooms.every((r) => r.participantCount >= 300), isTrue);
    });
  });
}
