import 'dart:convert';

import 'package:azure_chat/core/storage/secure_store.dart';
import 'package:azure_chat/features/auth/domain/auth_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Store sécurisé injectable (mémoire dans les tests).
final secureStoreProvider = Provider<SecureStore>(
  (ref) => const PlatformSecureStore(),
);

const _sessionKey = 'auth_session';

/// Session d'auth persistée : chargée au démarrage (le splash route en
/// fonction), créée à la fin du flux d'auth, effacée à la déconnexion.
class AuthSessionController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final raw = await ref.watch(secureStoreProvider).read(_sessionKey);
    if (raw == null) return null;
    try {
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      // Session corrompue : on repart proprement.
      await ref.read(secureStoreProvider).delete(_sessionKey);
      return null;
    }
  }

  /// Enregistre [session] (fin de flux d'auth réussie).
  Future<void> signIn(AuthSession session) async {
    await ref
        .read(secureStoreProvider)
        .write(_sessionKey, jsonEncode(session.toJson()));
    state = AsyncData(session);
  }

  /// Efface la session (déconnexion / suppression de compte).
  Future<void> signOut() async {
    await ref.read(secureStoreProvider).delete(_sessionKey);
    state = const AsyncData(null);
  }
}

/// Session d'auth courante (`null` = non connecté).
final authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, AuthSession?>(
  AuthSessionController.new,
);
