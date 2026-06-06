# Activation de l'authentification réelle (Entra External ID)

L'app est **déjà câblée** côté Flutter (Phase 4) : OIDC code + PKCE via
`flutter_appauth`, session persistée en Keystore/Keychain, bascule
automatique Mock ⇄ Réel par la DI. Il ne manque que les **ressources Azure**
(à créer avec le compte du client) et **2 identifiants** à passer au build.

## 1. Côté Azure (≈ 30 min, portail Azure)

1. **Créer un tenant Entra External ID** (customers/CIAM) :
   Portail Azure → *Microsoft Entra External ID* → créer un tenant
   « External » (ex. sous-domaine `azurechat` → `azurechat.ciamlogin.com`).
2. **App registration** :
   - Type : *Public client/native*.
   - Redirect URI (plateforme *Mobile and desktop*) :
     `com.azurechat.azurechat://oauth/redirect`
   - Noter l'**Application (client) ID** (GUID — public, pas un secret).
3. **User flow d'inscription/connexion** : activer e-mail (+ OTP e-mail) et
   y associer l'application.
4. **Fédérations sociales** (chacune demande la console du fournisseur) :
   - **Google** : OAuth client (console Google Cloud) → ID/secret dans
     Entra → *Identity providers* → Google.
   - **Facebook** : app Meta for Developers → idem.
   - **Apple** : compte Apple Developer payant ; *Sign in with Apple*
     exigé par l'App Store dès qu'un social login existe — config dans
     Entra → Apple.
5. **Téléphone (OTP SMS in-app)** : nos écrans OTP existent déjà ; le flux
   *in-app* requiert l'API **Native Authentication** d'Entra External ID
   (activer « native authentication » sur l'app registration). Tant que ce
   n'est pas branché, le bouton téléphone passe par la page hébergée du
   tenant (qui peut aussi gérer le SMS selon la config).

## 2. Côté app — rien à coder, juste 2 variables

```bash
flutter run \
  --dart-define=ENTRA_TENANT=azurechat \
  --dart-define=ENTRA_CLIENT_ID=<GUID de l'app registration>
```

- Sans ces variables : l'app reste en **mode maquette** (mock, OTP 123456).
- Avec : `RemoteAuthRepository` prend la main — les boutons Google/Apple/
  Facebook ouvrent le flux hébergé du tenant avec `domain_hint`, et la
  session OIDC (id/access/refresh tokens) est persistée chiffrée.
- Le schéma de redirection Android est déjà déclaré
  (`appAuthRedirectScheme` dans `android/app/build.gradle.kts`). Pour iOS,
  ajouter le scheme dans `Info.plist` au moment du build Mac
  (`CFBundleURLSchemes` → `com.azurechat.azurechat`).

## 3. Sécurité (rappels CLAUDE.md §8)

- **Aucun secret côté client** : seul le client ID (public) est embarqué.
- Jetons stockés via Keystore/Keychain (`flutter_secure_storage`).
- Le refresh/expiration des jetons et la validation côté API viendront avec
  le backend (Phase 6+) — le champ `refreshToken` est déjà persisté.
