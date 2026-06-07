# Mini-jeux — SDK SUD GIP (Phase 7)

> Comment l'app charge de **vrais mini-jeux** (Ludo, UMO, fléchettes, Gomoku…)
> via le SDK [SUD GIP](https://www.sud.tech) (plugin Flutter `sud_gip_plugin`),
> et ce qu'il faut faire pour passer du mode test au compte de production.

## Architecture (résumé)

```
games_sheet (UI) ─► miniGameServiceProvider (di.dart)
                       ├─ MockMiniGameService     (démo : session simulée)
                       └─ SudMiniGameService      (réel : SDK SUD)
                             └─ POST /games/code  (backend signe le `code`)
game_stage_sheet ─► SudGameCanvas (PlatformView native)
                       initSDKWithEnv → setFSMGame → loadGame
                       onExpireCode  → re-signature serveur → updateCode
```

- **Le client ne détient jamais de secret** : le `code` d'authentification du
  joueur est un JWT **HS256 `{uid, app_id, exp}` signé côté serveur** par
  `GAME_APP_SECRET` (cf. `backend/src/games/games.controller.ts`). Le SDK
  rappelle `onExpireCode` quand il expire ; l'app redemande au serveur.
- **L'identité aussi vient du serveur** : la réponse de `/games/code` inclut
  l'`uid` inscrit dans le JWT, et le canvas passe **cet** uid à
  `initSDK`/`loadGame`. L'app ne devine jamais son identité (uid ≠ celui du
  code → le jeu rejette le joueur).
- L'UI ne dépend que de `MiniGameService` (interface) : sans configuration,
  la **session simulée** (mode démo permanent) anime la scène de jeu.

## Configuration

### Côté app (dart-defines, au build)

| Define          | Rôle                                            |
| --------------- | ----------------------------------------------- |
| `GAME_APP_ID`   | App ID SUD                                      |
| `GAME_APP_KEY`  | App Key SUD (publique, requise par `initSDK`)   |
| `GAME_TEST_ENV` | `true` (défaut) = serveurs de test SUD          |
| `API_BASE_URL`  | requis aussi (le `code` vient de `/games/code`) |

```bash
flutter build apk --dart-define=API_BASE_URL=https://… \
  --dart-define=GAME_APP_ID=… --dart-define=GAME_APP_KEY=… \
  --dart-define=GAME_TEST_ENV=false   # prod uniquement
```

### Côté backend (App Service → appsettings)

| Variable          | Rôle                                          |
| ----------------- | --------------------------------------------- |
| `GAME_APP_ID`     | même App ID (claim `app_id` du JWT)           |
| `GAME_APP_SECRET` | **App Secret SUD — serveur uniquement, jamais dans l'app** |

En dev (`DEV_ALLOW_ANON=true`) sans secret, le backend **proxifie le login de
démo SUD** (`prod-hellosud-base.s00.tech/login/v3`) — voir « Mode test ».

## Protocole APP↔jeu (états)

Le canvas pilote le jeu via `notifyStateChange` (états officiels, cf.
`SudMGPAPPState` du wrapper hello-sud) et écoute les états remontés :

- **Auto-join** : `app_common_self_in` envoyé à `onGameStarted` —
  ⚠️ pas avant : envoyé juste après `loadGame`, l'état se perd (vérifié
  sur device, `isIn` restait `false`).
- **Jouer contre les robots** : `app_common_game_add_ai_players` (bots du
  vivier mock, `isReady:1`) puis `self_ready` + `self_playing`
  (`isPlaying:true` émis par le capitaine = démarrage de la partie).
  Match Ludo complet vérifié sur device : `gameState 0→1→2`, rotation
  des tours, `mg_common_game_settle` avec classement final structuré
  (rank/score/isAI/extras par joueur).
- **Fin de partie** : `mg_common_game_settle` → republie
  `GameEventType.ended` dans notre flux. Les **récompenses** ne se règlent
  JAMAIS depuis cet événement client : en prod, callbacks serveur SUD →
  notre backend (le client n'a pas autorité sur la valeur).
- **Habillage** (vérifié sur device) : `gameConfig` de `loadGame` masque
  le chrome du jeu (ping, version, rang, logo, aide), **le fond du jeu**
  (`game_bg` → notre Dark Mode transparaît derrière le plateau), **la
  table de cartes** (`game_table_image`, jeux de cartes) et **l'écran de
  résultats** (`game_settle` → c'est notre podium or animé qui célèbre
  le gagnant). Le re-skin de l'art du jeu (pions, plateau) est un sujet
  business avec SUD (white-label). Langue : paramètre `language` (`ar` —
  les jeux de prod annoncent leurs langues ; certains jeux de TEST n'ont
  que l'anglais).

## Mode test actuel (credentials publics SUD)

- APP_ID `1461564080052506636` / APP_KEY `03pNxK2lEXsKiiwrBQ9GbH541Fk2Sfnc`
  (publiés dans les démos officielles hello-sud).
- ⚠️ **Liés au package `tech.sud.mgp.hello`** : avec notre
  `applicationId` (`com.azurechat.azure_chat`), `initSDK` répond
  `retCode 10005 — invalid app platform`. La preuve de bout en bout a été
  faite le 06/06/2026 avec un build temporaire sous le package de démo
  (Ludo réel chargé sur device) ; **ne pas re-changer l'applicationId**.
- Le `code` renvoyé par le login de démo porte un préfixe `1!@#$!` avant le
  JWT : c'est normal, le SDK le consomme tel quel (et il conserve bien
  l'`uid` envoyé — vérifié : pas de remappage côté démo SUD).
- **Catalogue de test embarqué** (12 jeux, choisis pour le public MENA dans
  la liste officielle `hello-sud-plus`) : لودو Ludo `1468180338417074177`,
  أونو UMO `1472142559912517633`, جاكارو Jackaroo `1848188045807976450`,
  دومينو `1537330258004504578`, السلم والثعبان `1716668321022017537`,
  بلياردو (8-ball) `1739914495960793090`, رماية السهام `1461228379255603251`,
  كيرم (carrom) `1777154372100497410`, خمسة في صف (Gomoku)
  `1461297734886621238`, ارسم وخمّن `1461228410184400899`, المستذئبون
  (loup-garou) `1472142747708284929`, قنبلة الأرقام `1468091457989509190`.
  Liste complète :
  <https://github.com/SudTechnology/hello-sud-plus-h5> (`home.json`).

## Obtenir le compte de production (action client)

1. Formulaire de contact sur <https://www.sud.tech/en-US> (vente assistée,
   pas d'inscription self-service). Mentionner : app **Azure Chat**, Flutter
   Android/iOS, salons vocaux + Ludo/UNO, marché **MENA**.
2. Demander : `APP_ID`, `APP_KEY`, `APP_SECRET`, la liste des **gameIds
   licenciés**, et l'**enregistrement du package** `com.azurechat.azure_chat`
   (sinon erreur 10005 — voir ci-dessus).
3. Câblage : `APP_SECRET` → appsettings App Service uniquement ;
   `APP_ID`/`APP_KEY` → dart-defines + appsettings ; remplacer les gameIds
   de test dans `lib/features/games/data/sud_mini_game_service.dart`.

## Vérifiable vs. à juger à l'œil

- **Auto** : logcat `SudGIP` — `initSDK` puis `onGameLoadingProgress
  retCode:0 … progress:100` puis `onGameStarted` = le jeu réel tourne.
- **À l'œil** : rendu du canvas dans la scène (cadre 440 dp), arabe natif du
  jeu, fluidité — revue humaine sur device réel.
