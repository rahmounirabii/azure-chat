/// Configuration d'environnement — injectée par `--dart-define`,
/// **jamais de secret en dur dans le code** (principe CLAUDE.md §8).
///
/// Exemple :
/// ```bash
/// flutter run \
///   --dart-define=ENTRA_TENANT=azurechat \
///   --dart-define=ENTRA_CLIENT_ID=00000000-0000-0000-0000-000000000000
/// ```
/// Sans ces variables, l'app tourne en **mode maquette** (Mock*Repository).
/// Voir `docs/AUTH_SETUP.md` pour la création des ressources Azure.
abstract final class AppConfig {
  /// Sous-domaine du tenant Entra External ID (ex. `azurechat` pour
  /// `azurechat.ciamlogin.com`).
  static const String entraTenant = String.fromEnvironment('ENTRA_TENANT');

  /// Client ID de l'app registration (GUID public — pas un secret).
  static const String entraClientId =
      String.fromEnvironment('ENTRA_CLIENT_ID');

  /// URI de redirection OAuth (doit correspondre à l'app registration et
  /// au `appAuthRedirectScheme` Android).
  static const String authRedirectUri = String.fromEnvironment(
    'AUTH_REDIRECT_URI',
    defaultValue: 'com.azurechat.azurechat://oauth/redirect',
  );

  /// Vrai quand l'auth réelle est configurée → la DI injecte
  /// `RemoteAuthRepository` au lieu du mock.
  static bool get entraConfigured =>
      entraTenant.isNotEmpty && entraClientId.isNotEmpty;

  /// URL de découverte OIDC du tenant (préférée à `issuer` : l'issuer
  /// renvoyé par Entra est au format tenant-ID, pas sous-domaine).
  static String get entraDiscoveryUrl =>
      'https://$entraTenant.ciamlogin.com/$entraTenant.onmicrosoft.com/'
      'v2.0/.well-known/openid-configuration';

  /// AppID ZEGOCLOUD (console.zegocloud.com — projet Live Audio Room).
  static const int zegoAppId = int.fromEnvironment('ZEGO_APP_ID');

  /// AppSign ZEGOCLOUD — repli **développement uniquement** (sans
  /// backend). En production : **jeton serveur** via `POST /rtc/token`
  /// (aucun secret dans l'app — docs/ARCHITECTURE.md §sécurité) ; ne pas
  /// fournir ce define suffit à activer le mode jeton.
  static const String zegoAppSign = String.fromEnvironment('ZEGO_APP_SIGN');

  /// Vrai quand l'audio réel est configuré → la DI injecte le service
  /// ZEGO. Deux modes : **jeton serveur** (AppID + API) — le mode normal —
  /// ou AppSign embarqué (dev sans backend).
  static bool get zegoConfigured =>
      zegoAppId != 0 && (apiConfigured || zegoAppSign.isNotEmpty);

  /// Base URL de l'API backend (App Service Azure), sans slash final.
  /// Ex. `https://azurechat-api-dev.azurewebsites.net`.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Identité de **développement multi-appareils** : envoyée en
  /// `x-dev-user` (honorée par l'API uniquement quand
  /// `DEV_ALLOW_ANON=true`). Permet de tester à 2 vrais téléphones
  /// avec 2 identités. Sans effet en production (Bearer fait foi).
  static const String devUserId =
      String.fromEnvironment('DEV_USER_ID', defaultValue: 'me');

  /// Nom d'affichage associé (cosmétique : sièges, cadeaux, DM).
  static const String devUserName =
      String.fromEnvironment('DEV_USER_NAME', defaultValue: 'أنا');

  /// Vrai quand le backend est configuré → catalogues servis par l'API
  /// (les mocks restent le mode démo, jamais supprimés).
  static bool get apiConfigured => apiBaseUrl.isNotEmpty;

  /// AppID SUD GIP (mini-jeux). En attendant le compte business du
  /// client, les identifiants de **test publics** de la démo officielle
  /// SUD fonctionnent (docs/GAMES_SETUP.md).
  static const String gameAppId = String.fromEnvironment('GAME_APP_ID');

  /// AppKey SUD GIP (côté app — l'`appSecret`, lui, ne vit qu'au serveur).
  static const String gameAppKey = String.fromEnvironment('GAME_APP_KEY');

  /// Environnement de test SUD (`false` une fois le compte prod actif).
  static const bool gameTestEnv =
      bool.fromEnvironment('GAME_TEST_ENV', defaultValue: true);

  /// Vrai quand les mini-jeux réels sont activés (SDK + backend requis).
  static bool get gamesConfigured =>
      gameAppId.isNotEmpty && gameAppKey.isNotEmpty && apiConfigured;
}
