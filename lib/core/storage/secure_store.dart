import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Petit contrat clé/valeur sécurisé — permet de tester la logique de
/// session sans plateforme (implémentation mémoire) et de brancher
/// Keystore/Keychain en réel.
abstract interface class SecureStore {
  /// Lit la valeur de [key] (`null` si absente).
  Future<String?> read(String key);

  /// Écrit [value] sous [key].
  Future<void> write(String key, String value);

  /// Supprime [key].
  Future<void> delete(String key);
}

/// Implémentation réelle : Keystore (Android) / Keychain (iOS).
class PlatformSecureStore implements SecureStore {
  /// Crée le store plateforme.
  const PlatformSecureStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Implémentation mémoire (tests, et web en phase maquette).
class InMemorySecureStore implements SecureStore {
  /// Crée le store mémoire.
  InMemorySecureStore();

  final _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}
