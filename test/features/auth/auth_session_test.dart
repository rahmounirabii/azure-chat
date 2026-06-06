import 'package:azure_chat/core/storage/secure_store.dart';
import 'package:azure_chat/features/auth/domain/auth_session.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthSessionController', () {
    late InMemorySecureStore store;
    late ProviderContainer container;

    setUp(() {
      store = InMemorySecureStore();
      container = ProviderContainer(
        overrides: [secureStoreProvider.overrideWithValue(store)],
      );
    });
    tearDown(() => container.dispose());

    test('démarre sans session', () async {
      expect(await container.read(authSessionProvider.future), isNull);
    });

    test('signIn persiste — un nouveau démarrage retrouve la session',
        () async {
      await container.read(authSessionProvider.future);
      await container
          .read(authSessionProvider.notifier)
          .signIn(const AuthSession(provider: 'guest'));

      // Simule un redémarrage : nouveau container, même store.
      final restarted = ProviderContainer(
        overrides: [secureStoreProvider.overrideWithValue(store)],
      );
      final session = await restarted.read(authSessionProvider.future);
      expect(session, isNotNull);
      expect(session!.provider, 'guest');
      restarted.dispose();
    });

    test('signOut efface la session du store', () async {
      await container.read(authSessionProvider.future);
      final notifier = container.read(authSessionProvider.notifier);
      await notifier
          .signIn(const AuthSession(provider: 'mock', idToken: 'jwt'));
      await notifier.signOut();

      expect(container.read(authSessionProvider).value, isNull);
      expect(await store.read('auth_session'), isNull);
    });

    test('session corrompue → repart proprement à null', () async {
      await store.write('auth_session', '{pas-du-json');
      expect(await container.read(authSessionProvider.future), isNull);
    });
  });
}
