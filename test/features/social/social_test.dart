import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/messages/presentation/state/messages_providers.dart';
import 'package:azure_chat/features/moments/presentation/state/moments_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Moments', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('like / unlike met à jour le compteur', () async {
      await container.read(momentsFeedProvider.future);
      final notifier = container.read(momentsFeedProvider.notifier);
      final first = container.read(momentsFeedProvider).value!.first;

      notifier.toggleLike(first.id);
      var updated = container.read(momentsFeedProvider).value!.first;
      expect(updated.likedByMe, isTrue);
      expect(updated.likesCount, first.likesCount + 1);

      notifier.toggleLike(first.id);
      updated = container.read(momentsFeedProvider).value!.first;
      expect(updated.likedByMe, isFalse);
      expect(updated.likesCount, first.likesCount);
    });

    test('publish ajoute mon moment en tête', () async {
      await container.read(momentsFeedProvider.future);
      await container
          .read(momentsFeedProvider.notifier)
          .publish(text: 'لحظة تجريبية');
      final feed = container.read(momentsFeedProvider).value!;
      expect(feed.first.text, 'لحظة تجريبية');
      expect(feed.first.author.id, 'me');
      expect(feed.first.timeLabel, 'الآن');
    });
  });

  group('Messages privés', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('historique chargé puis envoi + réponse automatique', () async {
      final notifier = container.read(dmProvider.notifier);
      await notifier.ensureLoaded('c0');
      final before = container.read(dmProvider)['c0']!.length;

      notifier.send('c0', type: DmType.text, text: 'سلام!');
      final afterSend = container.read(dmProvider)['c0']!;
      expect(afterSend.length, before + 1);
      expect(afterSend.last.fromMe, isTrue);

      // La réponse simulée arrive ~1,6 s plus tard.
      await Future<void>.delayed(const Duration(milliseconds: 1900));
      final afterReply = container.read(dmProvider)['c0']!;
      expect(afterReply.length, before + 2);
      expect(afterReply.last.fromMe, isFalse);
    });
  });
}
