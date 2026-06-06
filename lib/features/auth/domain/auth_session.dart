import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_session.freezed.dart';
part 'auth_session.g.dart';

/// Session d'authentification persistée (Keystore/Keychain).
///
/// En mode maquette, `provider` vaut `mock`/`guest` et les jetons sont
/// vides ; en réel, ce sont les jetons OIDC d'Entra External ID.
@freezed
abstract class AuthSession with _$AuthSession {
  /// Crée une session.
  const factory AuthSession({
    /// Fournisseur (`mock`, `guest`, `entra`).
    required String provider,

    /// Jeton d'identité OIDC (vide en mock).
    @Default('') String idToken,

    /// Jeton d'accès (vide en mock).
    @Default('') String accessToken,

    /// Jeton de rafraîchissement (vide en mock).
    @Default('') String refreshToken,
  }) = _AuthSession;

  /// Désérialise depuis JSON.
  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);
}
