// Les actions hôte sont volontairement séparées (lecture d'état entre
// chaque étape) : les cascades sont impossibles ici.
// ignore_for_file: cascade_invocations

import 'package:azure_chat/features/room/domain/chat_message.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:azure_chat/mock/mock_rooms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RoomSessionNotifier', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() {
      container.read(roomSessionProvider.notifier).leave();
      container.dispose();
    });

    test('enter construit 9 sièges (hôte + 8) et un message de bienvenue',
        () {
      container
          .read(roomSessionProvider.notifier)
          .enter(MockRooms.all.first);
      final state = container.read(roomSessionProvider)!;

      expect(state.seats, hasLength(9));
      expect(state.seats.first.index, 0);
      expect(state.seats.first.user, isNotNull, reason: 'hôte assis');
      expect(state.messages.single.type, ChatMessageType.system);
    });

    test('contrôles hôte : mute, kick, verrouillage', () {
      final notifier = container.read(roomSessionProvider.notifier)
        ..enter(MockRooms.all.first);

      // Mute du siège 1 (occupé).
      notifier.hostToggleMute(1);
      var state = container.read(roomSessionProvider)!;
      expect(state.seats[1].isMuted, isTrue);

      // Kick du siège 1 : devient vide + message système.
      notifier.hostKick(1);
      state = container.read(roomSessionProvider)!;
      expect(state.seats[1].user, isNull);
      expect(state.messages.last.text, contains('طرد'));

      // Verrouillage d'un siège vide.
      notifier.hostToggleLock(3);
      state = container.read(roomSessionProvider)!;
      expect(state.seats[3].isLocked, isTrue);
    });

    test('sendGift ajoute un message cadeau et un événement calibré', () {
      container.read(roomSessionProvider.notifier)
        ..enter(MockRooms.all.first)
        ..sendGift(
          emoji: '👑',
          giftName: 'تاج',
          qty: 10,
          priceCoins: 1000,
          recipientName: 'المضيف',
        );

      final state = container.read(roomSessionProvider)!;
      expect(state.messages.last.type, ChatMessageType.gift);
      expect(state.messages.last.giftQty, 10);
      expect(state.giftEvent, isNotNull);
      expect(state.giftEvent!.priceCoins, 1000);
    });

    test('leave remet la session à null (PiP masqué)', () {
      final notifier = container.read(roomSessionProvider.notifier)
        ..enter(MockRooms.all.first)
        ..leave();
      expect(container.read(roomSessionProvider), isNull);
      // tearDown rappelle leave() : doit être sans effet.
      notifier.leave();
    });
  });
}
