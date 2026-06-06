import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/features/auth/domain/auth_repository.dart';
import 'package:azure_chat/features/auth/domain/auth_session.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

/// Implémentation **réelle** de [AuthRepository] — OIDC code+PKCE contre
/// **Entra External ID** (flux hébergé : la page du tenant gère téléphone/
/// e-mail/Google/Apple/Facebook selon sa configuration).
///
/// Activée par la DI quand [AppConfig.entraConfigured] est vrai
/// (`--dart-define=ENTRA_TENANT=… ENTRA_CLIENT_ID=…`, voir
/// `docs/AUTH_SETUP.md`). Les boutons sociaux passent un `domain_hint`
/// pour ouvrir directement le bon fournisseur.
///
/// Note : le flux téléphone *in-app* (écrans OTP de la maquette) nécessite
/// l'API « native authentication » d'Entra External ID — tant qu'elle n'est
/// pas branchée, [sendOtp]/[verifyOtp] délèguent au flux hébergé.
class RemoteAuthRepository implements AuthRepository {
  /// Crée le repository réel.
  RemoteAuthRepository();

  final _appAuth = const FlutterAppAuth();

  /// Dernière session OIDC obtenue (récupérée par le flux UI pour la
  /// persister via `authSessionProvider`).
  AuthSession? lastSession;

  Future<AuthSession> _authorize({String? domainHint}) async {
    assert(
      AppConfig.entraConfigured,
      'RemoteAuthRepository requiert ENTRA_TENANT et ENTRA_CLIENT_ID '
      '(voir docs/AUTH_SETUP.md).',
    );
    final result = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        AppConfig.entraClientId,
        AppConfig.authRedirectUri,
        discoveryUrl: AppConfig.entraDiscoveryUrl,
        scopes: const ['openid', 'profile', 'offline_access'],
        additionalParameters: {'domain_hint': ?domainHint},
      ),
    );
    final session = AuthSession(
      provider: 'entra',
      idToken: result.idToken ?? '',
      accessToken: result.accessToken ?? '',
      refreshToken: result.refreshToken ?? '',
    );
    lastSession = session;
    return session;
  }

  @override
  Future<void> sendOtp(String phoneNumber) async {
    // Flux hébergé : la page Entra gère la saisie/vérification du numéro.
    await _authorize();
  }

  @override
  Future<bool> verifyOtp(String code) async => lastSession != null;

  @override
  Future<void> signInWithGoogle() => _authorize(domainHint: 'google.com');

  @override
  Future<void> signInWithApple() => _authorize(domainHint: 'apple.com');

  @override
  Future<void> signInWithFacebook() =>
      _authorize(domainHint: 'facebook.com');

  @override
  Future<void> signInAsGuest() async {
    // Pas d'invité côté Entra : l'invité reste un mode maquette/local.
  }
}
