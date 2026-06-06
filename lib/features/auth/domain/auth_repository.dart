/// Authentification — **interface** dont dépend l'UI.
///
/// Implémentations : `MockAuthRepository` (maquette) puis l'implémentation
/// réelle (Entra External ID : téléphone OTP, Google, Apple) en Phase 4.
abstract interface class AuthRepository {
  /// Envoie un code OTP au [phoneNumber] (E.164). Lève en cas d'échec réseau.
  Future<void> sendOtp(String phoneNumber);

  /// Vérifie le [code] saisi. Renvoie `true` si la connexion réussit.
  Future<bool> verifyOtp(String code);

  /// Connexion Google (mock : réussit toujours).
  Future<void> signInWithGoogle();

  /// Connexion Apple (mock : réussit toujours).
  Future<void> signInWithApple();

  /// Connexion Facebook (mock : réussit toujours) — ajout demandé par le
  /// client en complément du cahier des charges initial.
  Future<void> signInWithFacebook();

  /// Connexion invité (sans compte).
  Future<void> signInAsGuest();
}
