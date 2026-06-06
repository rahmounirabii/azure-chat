import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MyProfile', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('édition : pseudo, bio, genre, pays', () async {
      await container.read(myProfileProvider.future);
      container.read(myProfileProvider.notifier).edit(
            name: 'نجم الليل',
            bio: 'bio جديدة',
            isMale: false,
            countryFlag: '🇲🇦',
          );
      final me = container.read(myProfileProvider).value!;
      expect(me.name, 'نجم الليل');
      expect(me.bio, 'bio جديدة');
      expect(me.isMale, isFalse);
      expect(me.countryFlag, '🇲🇦');
    });

    test('invitation CP : partenaire lié au niveau 1', () async {
      await container.read(myProfileProvider.future);
      final partner = MockUsers.all.first;
      container.read(myProfileProvider.notifier).setCpPartner(partner);
      final me = container.read(myProfileProvider).value!;
      expect(me.cpPartner!.id, partner.id);
      expect(me.cpLevel, 1);
    });

    test('suivre / ne plus suivre', () {
      final notifier = container.read(followedUsersProvider.notifier)
        ..toggle('u1');
      expect(container.read(followedUsersProvider), contains('u1'));
      notifier.toggle('u1');
      expect(container.read(followedUsersProvider), isEmpty);
    });
  });
}
