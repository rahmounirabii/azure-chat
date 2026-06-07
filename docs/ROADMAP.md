# Feuille de route — Azure Chat

> **UI/UX d'abord.** On construit la maquette réelle et complète (données fictives)
> avant tout backend/audio. Une étape validée (build vert + ton OK visuel) avant la
> suivante. Claude Code coche les cases.

## Phase 0 — Setup  ✅ FAIT (06/06/2026)
- [x] Vérifier/installer Flutter, confirmer versions (consigné dans `STACK.md` §6)
- [x] Créer le projet Flutter (iOS + Android + web dev), structure feature-first (cf. ARCHITECTURE)
- [x] Lint strict (very_good_analysis), RTL arabe + localisation (AR principal, EN), Dark Mode par défaut
- [x] Placer les 2 captures de référence, Git + `.gitignore`
- [x] — point d'arrêt : valider la structure et la config avant de coder l'UI —

## Phase 1 — Design system (fondation visuelle)
- [x] Tokens (couleurs, typo Cairo bundlée, espacements, rayons, ombres/glow, motion)
- [x] ThemeData + support thème saisonnier (ThemeExtension `SeasonalSkin`,
      bascule à chaud royal-night ⇆ ramadan dans le catalogue)
- [x] **Page catalogue interne** (storybook) pour visualiser tous les composants
- [x] Composants de base : AzButton/AzIconButton, chips (monnaies, genre/âge,
      drapeau), badges (RankBadge, VipBadge, Wealth/Charm), OrnateFrame (4 tiers),
      AppAvatar (cadre + présence)
- [ ] Validation visuelle par toi (à l'œil) ⬅️ EN ATTENTE

## Phase 2 — Maquette navigable (TOUS les écrans, données fictives)
> Périmètre exhaustif = `UX_UI_SPEC.md` section D. Suivre l'ordre G. Rien d'omis.
> Avancement par étapes validées : 2.1 = mock + coquille + accueil ✅ (en revue).
- [x] Données fictives réalistes (modèles freezed + interfaces de repository +
      `Mock*Repository` ; salons/utilisateurs arabes, bannières, podiums)
- [x] D2 Coquille + OrnateBottomNav (5 onglets, bouton central or) +
      mini-lecteur salon (PiP) avec onde animée
- [x] D1 Auth complète : splash animé, langue (bascule AR/EN à chaud),
      onboarding 3 slides, connexion (téléphone/Google/Apple/invité), saisie
      téléphone + indicatifs pays, OTP 6 cases (minuteur, renvoi, erreur —
      code démo 123456), création profil (pseudo/genre/naissance/pays),
      priming permissions micro+notifs
- [x] D3 **Accueil** (onglets, bannières auto-défilantes, RankingCards
      CP/Club/Wealth, filtres pays+catégorie, RoomCards liste + grille,
      pull-to-refresh, scroll infini, skeleton/vide/erreur)
- [ ] D3 Explorer/Hashtag dédiés + **Recherche**
- [x] D4 **Salon audio** (cœur) : hôte + 8 sièges tous états (vide/verrouillé/
      occupé/muet/VIP/diamant), **onde sonore animée** sur les sièges qui parlent,
      chat vivant (texte/système/cadeau, badges VIP, défilement auto),
      UserMiniCard avec **contrôles hôte fonctionnels** (mute/kick/verrouillage),
      EntryEffectOverlay (entrées VIP), réactions emoji flottantes, micro on/off,
      suivre l'hôte, **minimiser → PiP → rouvrir/quitter**, session simulée
      vivante (Timers : parleurs, messages, entrées)
- [x] D4 **GiftDrawer** (5 onglets, grille, combo ×1/×10/×99, destinataire par
      siège, **lucky + probabilités affichées**, solde + recharge mock, solde
      insuffisant) + **GiftAnimationOverlay proportionné à la valeur** (pop /
      moyen / spectaculaire avec halo + secousse)
- [x] D4 (2.4) : **panneau hôte** ⋯ (réglages, annonce, musique, lucky bag,
      mute all, mode micro libre/invitation, PK), **annonce épinglée** 📌
      repliable, **musique de fond** (pistes mock + pastille « يُشغَّل الآن »),
      **lucky bag** 🧧 (largage paramétré + sac flottant pulsant + réclamation
      → coins), **PK battle** ⚔️ (barre or/cyan animée + minuteur + les cadeaux
      marquent + fin avec verdict), **créer un salon** (bouton central nav →
      formulaire → tu es hôte), **mini-jeu** (sélecteur Ludo/Uno + overlay
      d'intégration SDK)
- [x] D5 Économie (2.5) : **Portefeuille** (cartes Coins or / Diamants cyan,
      historique signé, échange 💎→🪙 taux affiché, retrait « hôtes via
      agence »), **Recharge** (6 packs + bonus, bannière 1ʳᵉ recharge,
      célébration, mention paiement store), **Boutique** 8 rayons (20 articles,
      achat → célébration 🎞️, solde insuffisant → action recharger,
      durées 30 j / permanent), **Mon sac** (équiper/retirer exclusif par
      rayon, état vide) ; onglet « أنا » lite (identité + accès) ; le شحن du
      GiftDrawer ouvre la vraie recharge
- [x] D6 Profil (2.6) : **mon profil** (cadre or, badges VIP/richesse/charme/
      genre/pays, bio, compteurs → listes, carte CP, mur de cadeaux, médailles
      aperçu, raccourcis), **édition** (pseudo/bio/genre/pays), **profil d'un
      autre** (suivre, message, cadeau via salon, inviter CP, ⋯ signaler/
      bloquer) branché sur la mini-carte du salon, **centre niveaux**
      (richesse/charme + progression + « comment monter »), **centre VIP**
      (12 paliers, privilèges débloqués par bande, activation en coins +
      célébration), **centre CP** (invitation → espace couple + niveau +
      anniversaire), **listes** (fans/suivis/amis/visiteurs, onglets),
      **médailles** (grille 12, verrouillées grisées) — Noblesse : reportée
      (optionnelle)
- [x] D7 Moments (2.7) : fil (cartes auteur/texte/image, **like animé** ❤,
      compteurs, partage), création (FAB → feuille texte + photo + publication
      en tête), détail (commentaires + composer, compteur synchronisé),
      pull-to-refresh, skeleton/erreur
- [x] D8 Messages (2.7) : conversations (épinglées 📌, non-lus en or,
      présence), **chat privé vivant** (l'interlocuteur répond ~1,6 s — texte/
      vocal avec onde/image/cadeau 🌹, bulles or pour moi), onglets
      Interactions (likes/commentaires/follows) et Système (annonces
      officielles)
- [x] D9 Activités (2.8) : sous-onglet النشاطات (raccourcis + 3 bannières
      d'événements جارٍ/قادم), détail événement (règles/jackpots/CTA),
      **check-in** 7 jours (réclamés or, aujourd'hui en surbrillance, jackpot
      J7, réclamation → coins + célébration 🎞️), **quêtes** quotidiennes/
      hebdo (progression + réclamation), **roue de la chance** 🎞️
      (CustomPainter 8 quartiers, rotation 5 tours easeOut, mise 100 🪙,
      gains crédités, **probabilités affichées**)
- [x] D10 Classements (2.8) : 8 onglets (CP/الثروة/الجاذبية/الغرف/الداعمون/
      المستقبلون/النجوم/الوكالات) × 4 portées (jour/semaine/mois/total),
      **podium orné** (n°1 couronné cadre or au centre, argent/bronze) +
      rangs 4-10 ; cartes CP/Club/Wealth de l'accueil → onglet correspondant
- [x] D11 Agences + Clubs (2.9) : page d'agence (bannière, stats, grille
      d'hôtes, rejoindre comme hôte, **gestion d'hôtes** — heures/💎/
      tendance + revenus du mois), page de club (niveau + progression,
      membres, **salon du club → on y entre vraiment**) ; accès depuis
      Mon profil ; KYC/payouts = phase backend
- [x] D12 Paramètres (2.9) : compte & sécurité, confidentialité (qui peut
      m'écrire, **liste de blocage** avec déblocage, invisible),
      notifications, **langue (bascule réelle AR⇆EN)**, **thème saisonnier
      (bascule réelle)**, mode jeune, aide/signalement, à propos,
      déconnexion + suppression (double confirmation) ; états globaux :
      OfflineBanner + MaintenanceView (exposés au catalogue) — skeleton/
      vide/erreur déjà sur chaque écran

## Phase 3 — Polish & feel
- [x] Micro-interactions : **montée sur scène** 🎤 (siège vide → feuille
      « اجلس هنا » → assise avec pop élastique + message système), gros cadeau
      qui « claque » aussi **dans la main** (haptique lourde ≥1000 🪙),
      press-scale sur les cartes de salon, icône de nav active qui pope,
      level-up/VIP/check-in/roue déjà célébrés (Phase 2)
- [x] Onde sonore réactive (mock animé — depuis 2.3)
- [x] Haptique + son généralisés : utilitaire `Feel` (tap/select/success/
      heavy) branché sur AzButton/AzIconButton, nav, sièges, likes, cadeaux —
      le sound design dédié (assets) viendra avec les assets finaux ;
      transitions RTL : M3 FadeForwards nativement direction-aware ✓
- [x] Golden test « planche des composants » (badges, cadres 4 tiers,
      avatars, boutons) avec la vraie police Cairo chargée — toute dérive
      visuelle involontaire casse le build
- [ ] **Revue complète à l'œil sur device réel** (toi) ⬅️ EN ATTENTE

> 🎉 Fin de Phase 3 = **maquette réelle complète et démontrable** de toute l'app.

## Phase 4 — Câblage : Auth réelle
- [x] Côté app (06/06/2026) : `RemoteAuthRepository` (OIDC code+PKCE via
      flutter_appauth vers Entra External ID, domain_hint Google/Apple/
      Facebook), **session persistée chiffrée** (Keystore/Keychain) — splash
      route selon la session (vérifié sur device : force-stop → relance →
      accueil direct), déconnexion/suppression effacent la session, config
      par `--dart-define` (zéro secret), bascule DI Mock⇄Réel automatique,
      schéma de redirection Android déclaré
- [x] Côté Azure (06/06/2026, via Azure CLI) : tenant External ID
      `azurechatdev` + app registration + user flow e-mail + consentement
      admin — **flux réel vérifié sur device** (page « Sign in to access
      Azure Chat » ouverte depuis l'app). Valeurs dans `docs/AUTH_SETUP.md`.
- [ ] Restent (consoles externes) : fédérations Google (console GCP),
      Facebook (Meta dev), Apple (compte développeur payant) ; API Native
      Authentication pour l'OTP téléphone in-app ; test complet
      inscription e-mail → retour app → session (à faire à la main sur le
      device)

## Phase 5 — Salons audio réels
- [x] Côté app (06/06/2026) : `RoomAudioService` (interface) +
      `ZegoRoomAudioService` (zego_express_engine 3.24, High-Quality
      Chatroom) — join/leave réels du canal, micro publié au toggle,
      **onde de MON siège pilotée par mon vrai niveau de voix**, présence
      réelle d'autres devices dans le chat ; permissions micro/notifs
      réellement demandées au priming ; manifeste Android complété ;
      compileSdk des plugins aligné (fix build ZEGO) ; activation par
      `--dart-define=ZEGO_APP_ID/ZEGO_APP_SIGN` (docs/AUDIO_SETUP.md)
- [ ] **Prérequis externe** : compte console.zegocloud.com → AppID/AppSign
      (gratuit, 10 000 min/mois) puis test voix réel sur device
- [ ] Phase backend : tokens RTC côté serveur (AppSign = dev uniquement),
      sièges/mute/kick autoritaires (Web PubSub), présence serveur

## Phase 6 — Économie & conformité
- [x] 6.1 Backend déployé (06/06/2026) : **NestJS sur Azure App Service**
      (`azurechat-api-dev`, F1 gratuit, Node 22, déploiement zip+Oryx) —
      `/health`, **catalogues cadeaux/boutique/packs servis par l'API**
      (consommés par l'app via Remote*Repository quand `API_BASE_URL` est
      fourni ; mocks préservés = mode démo), **POST /rtc/token** (token04
      ZEGO côté serveur, activable par appsettings) ; client HTTP app
      (`ApiClient`) ; voir docs/BACKEND_SETUP.md
- [x] 6.2 (06/06/2026) **Grand livre sur Azure SQL** (serverless gratuit) :
      table append-only + trigger d'immuabilité, balance = somme, débit
      conditionnel SERIALIZABLE ; endpoints wallet/balance/entries/grant +
      **POST /gifts/send** (le serveur fait autorité sur la valeur, part
      hôte 50 % en diamants) ; app : sync du solde (☁️✓) + envoi de cadeau
      via l'API en mode `API_BASE_URL` — **vérifié de bout en bout sur
      device (solde serveur 55K affiché)** ; mocks intacts (mode démo)
- [x] 6.2b (06/06/2026) **Auth Bearer Entra sur l'API** : BearerGuard
      (jose/JWKS — signature, issuer, audience) → `userId = sub` du jeton,
      plus jamais du client ; `/gifts/send` sans fromUserId ; grant isolé
      sous /wallet/admin (x-admin-key) ; bascule dev DEV_ALLOW_ANON
      (OFF en prod) ; app : ApiClient attache le Bearer de la session —
      vérifié en prod (anon-dev ✓, jeton bidon → 401 ✓)
- [x] 6.3 (06/06/2026) **IAP + validation des reçus** : `/iap/validate`
      (pack au catalogue serveur, reçu vérifié par plateforme, anti-rejeu
      UNIQUE sur le jeton, crédit `iap_credit` au ledger) ; Google Play
      Developer API implémentée (s'active avec `GOOGLE_PLAY_SA`), Apple
      501 jusqu'aux identifiants, bac à sable `dev` (`DEV_FAKE_IAP`, OFF
      en prod) ; app : plugin `in_app_purchase` (achat consommable, reçu
      validé avant complétion) avec repli bac à sable — **jamais de crédit
      local en mode API**. Bloquant externe : comptes stores + produits
      `coins_p1…p6` + compte de service

## Phase 7 — Mini-jeux (intégration SDK)
- [x] 7.1 (06/06/2026) **Architecture + scène de jeu** : interface
      `MiniGameService` (catalogue, session, flux d'événements typés —
      rejoint/tour/action/fin), session **simulée** vivante (aucun moteur
      maison — bande-annonce du flux SDK), **scène de jeu** dans le salon
      (zone = emplacement exact du canvas SDK, joueurs = occupants des
      sièges, anneau or au tour, fil d'actions, podium du gagnant,
      annonce dans le chat) ; backend `/games/token` (jeton signé
      serveur, 501 tant que `GAME_APP_ID/SECRET` absents)
- [x] 7.2 (06/06/2026) **Adaptateur réel SUD GIP** : plugin
      `sud_gip_plugin`, `SudMiniGameService` (catalogue 4 jeux de test :
      لودو/أونو/سهام/خمسة متتالية), `SudGameCanvas` (PlatformView native,
      initSDK → code serveur → loadGame, re-signature à l'expiration),
      backend `POST /games/code` (JWT HS256 signé serveur ; proxy démo
      SUD en dev) ; **preuve sur device : vrai Ludo chargé et rejoint**
      (voir journal) — voir docs/GAMES_SETUP.md
- [x] 7.2b (07/06/2026) **Identité serveur + catalogue 12 jeux** :
      `/games/code` renvoie aussi l'`uid` signé dans le JWT et le canvas
      le passe tel quel à `initSDK`/`loadGame` (plus de `'me'` en dur
      côté client) ; catalogue étendu à 12 jeux de test officiels
      orientés MENA (لودو، أونو، جاكارو، دومينو، السلم والثعبان،
      بلياردو، رماية السهام، كيرم، خمسة في صف، ارسم وخمّن، المستذئبون،
      قنبلة الأرقام), grille scrollable (78 % de l'écran)
- [x] 7.2c (07/06/2026) **Protocole APP↔jeu + partie complète** :
      auto-join à `onGameStarted` (`app_common_self_in`), bouton
      « العب ضد الروبوتات 🤖 » (IA officielles + `self_ready` +
      `self_playing` capitaine = démarrage), `gameConfig` épuré (ping/
      version/rang/logo masqués), règlement `mg_common_game_settle` →
      flux d'événements — **match Ludo entier joué sur device contre
      3 bots (هدى gagnante, classement final structuré)**
- [x] 7.2d (07/06/2026) **Theming avancé** : fond du jeu masqué (notre
      Dark Mode derrière le plateau — vérifié au pixel : bg900), table
      de cartes masquée, écran de résultats du jeu remplacé par **notre
      podium or** (`mg_common_game_settle` → MiniUser résolu → couronne
      + avatar + « الفائز : … 🏆 » — vu sur device avec هدى gagnante)
- [ ] 7.3 Compte SUD de production — **bloquant externe client** :
      formulaire <https://www.sud.tech>, obtenir AppID/Key/Secret +
      gameIds licenciés + enregistrement du package
      `com.azurechat.azure_chat` (les credentials de test sont liés au
      package de démo SUD — erreur 10005 sinon)

- [x] 8.4a (07/06/2026) **Cadeaux temps réel** (étude complète :
      docs/GIFTS_SYSTEM.md — empreinte pro, mécaniques marché, pipeline
      d'assets, conformité) : après le débit ledger, le serveur publie
      le frame `gift` au groupe `room_<id>` (jamais émis par un client) ;
      app : flux `roomGifts()` sur la connexion WS unique, affichage
      unifié `_displayGift` (chat 🎁 + animation + PK) pour l'envoyeur
      (optimiste) et toute la salle (événement serveur) — **vérifié sur
      device : نور envoie 3 ورود depuis un 2ᵉ client, la ligne apparaît
      en direct dans le salon**
- [x] 8.4b (07/06/2026) **Combo serveur** : compteur en mémoire serveur
      (fenêtre 8 s par envoyeur|cadeau|receveur|salon — cosmétique, la
      valeur reste au ledger), `combo` dans la réponse (affichage
      optimiste de l'envoyeur) + `comboCount` dans le frame (même ×N
      pour toute la salle), pilule ×N rebranchée sur le compteur
      serveur (pop à chaque incrément) — **vérifié sur device : rafale
      de 5 ورود de نور comptée 1→5 par le serveur, lignes en direct et
      pilule combo rendue sur le S21**
- [x] 8.4-ui (07/06/2026) **Signature visuelle « الانفجار السماوي »** :
      spectacle proportionné à la valeur (pop scintillant < 100 ;
      trajectoire vers la scène + ondes de choc 100-999 ; rideau sombre
      + soleil d'or tournant + double gerbe + pluie d'emojis ≥ 1000),
      palette or/azur/magenta (marque), pilule combo qui chauffe
      (or ×5, braise ×10), haptique par palier — 100 % code (CustomPainter),
      fallback définitif sous les futurs assets Rive/Lottie ;
      **vérifié sur device** (gerbe or+azur détectée au pixel, spectacle
      plein écran) — beauté/fluidité à juger à l'œil
- [ ] 8.4c lucky engine serveur (RNG, TRJ, plafonds) ; 8.4d marquee
      inter-salons ; 8.4e assets Rive/Lottie — voir GIFTS_SYSTEM.md §9

## Phase 8b — Audio réel (ZEGOCLOUD)
- [x] 8b.1 (07/06/2026) **Mode jeton serveur** : `POST /rtc/token`
      gardé Bearer (identité du jeton = Bearer, jamais le corps ; rend
      aussi l'`uid`), `ZegoRoomAudioService` avec `tokenProvider`
      (loginRoom + token, renouvellement `onRoomTokenWillExpire`),
      AppSign relégué au dev sans backend ;
      `zegoConfigured = AppID + (API ou AppSign)`
- [x] 8b.2 (07/06/2026) **Compte ZEGOCLOUD actif** : projet « azurechat »
      (AppID 1599505193, Custom SDKs), `ZEGO_APP_ID` +
      `ZEGO_SERVER_SECRET` posés sur l'App Service ; `/rtc/token` frappe
      des token04 (`uid: me`) ; **vérifié sur device :
      `loginRoom(66400, token serveur) → 0`** (connexion au canal réussie)
- [x] 8b.3 (07/06/2026) **Duplex audio à 2 vrais téléphones** :
      S21 (me/أنا) et A40 (u2/نور) dans le salon 66400 — A publie
      `azc_me` et joue `azc_u2`, B publie `azc_u2` et joue `azc_me`
      (croisement exact dans les 2 logcats, jetons serveur distincts) ;
      écho croisé audible — qualité/latence à juger à l'oreille

## Phase 8 — Social réel
- [x] 8.1 (06/06/2026) **Moments réels** : tables moments/likes/comments
      (Azure SQL, seed arabe au 1er boot), endpoints Bearer GET/POST
      /moments, like idempotent (toggle), commentaires ; app :
      RemoteMomentsRepository (publication/like/commentaire persistés,
      horodatage relatif arabe, avatars cohérents avec le vivier) —
      **vérifié sur device : publication serveur visible dans le fil avec
      « منذ ٩ د »** ; mock intact (mode démo)
- [x] 8.2 (06/06/2026) **Messages privés temps réel** : Azure Web PubSub
      (`azurechat-pubsub`, Free_F1, hub `chat`) ; table `dm_messages`,
      endpoints Bearer `/chat/*` (negotiate = URL WebSocket signée — jamais
      de clé côté app), envoi persisté + **poussé au destinataire**, bots de
      bienvenue qui répondent par le vrai pipeline push ; app :
      `RemoteChatRepository` (REST + WS, reconnexion), envoi optimiste,
      flux `incoming()` commun mock/réel — mock intact (mode démo)
- [x] 8.2b (06/06/2026) **Présence en ligne** : événements système Web
      PubSub → webhook `/chat/events` (signature HMAC du connectionId),
      table `presence` (compteur multi-appareils), diffusion
      `{type:'presence'}` à tous ; app : connexion WS unique partagée
      messages+présence, `presenceProvider` superpose le temps réel aux
      pastilles (liste + en-tête DM) ; `x-dev-user` (dev-only) pour
      simuler un 2ᵉ utilisateur — duplex humain↔humain vérifié
- [x] 8.2c (06/06/2026) **Sièges de salon autoritaires** (Phase 5 backend) :
      table `room_seats`, prise de siège **transactionnelle** (409 si
      occupé/verrouillé, un siège par personne, déplacement atomique),
      actions hôte (mute/lock/kick) réservées à l'occupant du siège 0
      (403 sinon), snapshot diffusé au **groupe Web PubSub** `room_<id>`,
      **libération automatique à la déconnexion** (webhook) ; app :
      en mode API la vérité serveur remplace les figurants mock
      (RoomsApi + flux `roomSeats()` sur la connexion WS unique,
      re-join périodique anti-course/reconnexion) ; liste des salons et
      mode démo inchangés
- [x] 8.3 (06/06/2026) **Classements & profils sur API** : agrégats du
      grand livre (`/rankings/:board?scope=` — richesse/donateurs = coins
      offerts, charme/receveurs = diamants reçus ; `/profiles/me|:id` —
      niveaux courbe √ + mur de cadeaux parsé des écritures) ; économie de
      démo seedée (~120 écritures réelles datées sur 30 jours) ; app :
      RankingsRepository (interface + mock + remote, l'écran ne calcule
      plus rien) et RemoteProfileRepository (niveaux/mur réels, cosmétique
      maquette — hybride documenté) ; CP/salons/étoiles/agences restent
      maquette jusqu'à leurs systèmes

## Phase 9 — Trust & Safety
- [x] 9.1 (07/06/2026) **Signalements + blocages serveur** : tables
      `reports` (journal append-only, statut open → file de modération
      du futur panneau admin) et `blocks` ; endpoints Bearer
      `/safety/report|block/:id|blocks` (auteur = identité du jeton,
      jamais le corps) ; **la messagerie n'achemine plus les DM d'un
      utilisateur bloqué** (persisté chez l'envoyeur, jamais livré —
      silence total, standard du marché) ; app : signaler depuis le
      profil et la mini-carte du salon, bloquer depuis le profil,
      liste des bloqués branchée serveur (déblocage réel) — mock
      intact en mode démo
- [x] 9.2 (07/06/2026) **Modération de texte temps réel** : ressource
      Azure AI Content Safety `azurechat-safety` (westeurope, **F0
      gratuit** — 5 req/s, passer S0 en prod), `ModerationService`
      (Hate/SelfHarm/Sexual/Violence, **seuil sévérité ≥ 4**,
      fail-open 2,5 s : la messagerie ne tombe jamais à cause de la
      modération) branché sur **DM + publications + commentaires
      Moments** (422 « محتوى مخالف ») ; app : message refusé retiré du
      fil + toast « المحتوى يخالف إرشادات المجتمع 🛡️ » — **vérifié en
      prod sur 4 cas arabes : violent→422, normal→201 (DM et moment)**
- [x] 9.3 (07/06/2026) **Sanctions journalisées et appliquées** : table
      `sanctions` (type/raison/émetteur/expiration/levée) ; **ban
      global** appliqué dans la garde Bearer (un banni n'accède à rien
      — cache 30 s) ; **mute** sur les 3 chemins de texte (DM,
      publication, commentaire) ; **auto-mute 30 min au 5ᵉ refus de
      modération en 24 h** (strikes journalisés dans reports, revue
      humaine ensuite) ; endpoints admin infliger/lever/consulter
      (x-admin-key, prêts pour le panneau) — **vérifié en prod 6/6 :
      mute→403 مكتوم, levée→201, ban→403 محظور partout, journal exact**
- [x] 9.4 (07/06/2026) **Sécurité des mineurs** : app **18+** — le
      sélecteur de date d'inscription ne peut plus désigner un mineur
      (borne année-18) + mention « متاح لمن هم بعمر 18 عاماً فما فوق »
      affichée ; **وضع المراهقين réel** (teenModeProvider) : recharge,
      boutique et envoi de cadeaux **bloqués** avec toast 🛡️ (3 portes :
      recharge_screen, shop_screen, gift drawer) — persistance et
      verrouillage par l'âge serveur viendront avec le backend de
      profils ; **à vérifier à l'œil** : réglages → وضع المراهقين →
      tenter un cadeau → toast
- [ ] 9.2b images (avatars/moments) quand l'upload réel existera —
      voir docs/TRUST_SAFETY.md

## Phase 10 — Payouts & agences
- [x] 10.1 (07/06/2026) **Agences + flux de retrait complet**
      (blueprint : docs/PAYOUTS_AGENCIES.md) : tables agencies/
      agency_hosts/withdrawals ; barème serveur (`DIAMOND_USD_CENTS_
      PER_1000`, déf. 5 $/1000), minimum 10 000 💎, **KYC requis** ;
      demande = **débit conditionnel du ledger** (pas de double
      dépense), rejet = **remboursement** lié `wd:<id>`, transitions
      pending→approved→paid / rejected gardées (409 sinon) ; endpoints
      Bearer (statut hôte, demander, historique) + admin (créer agence,
      rattacher hôte+KYC, file, décision) — contrat du futur panneau ;
      app : panneau « سحب » réel (agence, barème, saisie, confirmation
      à clic, historique à statuts colorés) — **vérifié en prod 10/10 :
      cadeaux→20k 💎, demande 15k figée à 75 $, double dépense 402,
      approve→paid avec notes d'audit, rejet remboursé (1000→15000),
      transition invalide 409**
- [ ] 10.2 Bloquants externes client : entité légale + processeur de
      virement + prestataire KYC + fiscalité (PAYOUTS_AGENCIES.md §6) ;
      10.3 espace agence dans l'app (liste d'hôtes, perfs)

## Phase 11 — Publication
- [ ] Conformité paiement + modération + confidentialité, fiches stores, revues
      App Store + Google Play

## Phase finale — Panneau admin (web)
> Décision client (06/06/2026) : le panneau admin est **LA toute dernière
> phase**, après tout le reste (publication comprise).
- [ ] Next.js : comptes, salons, signalements, recharges, prix cadeaux,
      agences/payouts, RBAC Admin/Team/Client

---

### Où on en est (mis à jour chaque fin de session)
- **07/06/2026 — GRAND TOUR À 2 VRAIS TÉLÉPHONES** (S21 = me/أنا,
  A40 = u2/نور via `DEV_USER_ID`) — tout vérifié en direct :
  **duplex audio réel** (flux croisés exacts), **sièges live** (B voit
  أنا s'asseoir à l'instant), **cadeau UI→UI** (نور envoie وردة depuis
  son tiroir → spectacle chez A), **Ludo à 2 humains + 2 IA** (même
  table SUD, partie jouée à la main sur les 2 écrans, règlement
  identique : ريم 🥇), **présence on/off** (force-stop → webhook →
  hors-ligne en 12 s), libération automatique des sièges à la
  déconnexion re-confirmée. Phases 9 (T&S complète) et 10.1 (payouts)
  livrées le même jour — voir entrées ci-dessus.
- **06/06/2026 — Phase 0 terminée et validée.**
- **06/06/2026 — Phase 1 validée** (revue visuelle sur Galaxy S21 ✅).
- **06/06/2026 — Phase 2.1 validée** (coquille + accueil, revue device ✅).
- **06/06/2026 — Phase 2.2 codée (Auth D1), en attente de validation.** Flux complet
  splash→langue→onboarding→connexion→téléphone→OTP→profil→permissions, en mock
  (OTP démo : 123456 ; invité court-circuite vers l'accueil). La maquette rejoue
  l'auth à chaque lancement (pas de persistance en phase maquette — voulu).
  12 tests verts (dont flux complet + OTP erreur/succès), lint zéro, déployé.
- **06/06/2026 — Phase 2.2 + onboarding immersif validés.**
- **06/06/2026 — Phase 2.3 codée (Salon audio D4 cœur), en attente de validation.**
  Salon vivant simulé (RoomSessionNotifier — sera remplacé par SDK+backend sans
  toucher l'UI), GiftDrawer complet, animations cadeau/entrée VIP/réactions,
  PiP fonctionnel. 16 tests verts, lint zéro, parcours complet vérifié sur device
  (overflow clavier détecté et corrigé). En maquette tu as le **rôle hôte**.
- **06/06/2026 — Phase 2.3 + composer flottant validés.**
- **06/06/2026 — Phase 2.4 codée (D4 complet), en attente de validation.**
  Panneau hôte, annonce, musique, lucky bag, PK, création de salon, mini-jeu
  SDK. 20 tests verts, lint zéro, vérifié sur device (panneau, sac 🧧 largué
  et réclamé +112 🪙, PK lancé avec barre + minuteur).
- **06/06/2026 — Phase 2.4 validée.**
- **06/06/2026 — Phase 2.5 codée (Économie D5), en attente de validation.**
  24 tests verts, lint zéro ; vérifié sur device (3 débordements attrapés et
  corrigés : boutons portefeuille, cartes boutique, signe − historique ;
  AzButton a gagné un mode `dense` + libellés anti-débordement). Achat réel
  testé : إطار الملاك acheté (66K→65K), visible « مملوك », équipable au sac.
- **06/06/2026 — Phase 2.5 validée.**
- **06/06/2026 — Phase 2.6 codée (Profil D6), en attente de validation.**
  8 écrans, 27 tests verts, lint zéro, vérifié sur device. L'onglet « أنا »
  est désormais le vrai profil ; la mini-carte du salon ouvre le profil
  complet d'autrui.
- **06/06/2026 — Phase 2.6 validée.**
- **06/06/2026 — Phase 2.7 codée (Social D7-D8), en attente de validation.**
  Les onglets النشاطات (Moments pour l'instant — les Activités D9 le
  rejoindront) et المحادثة sont vivants. 30 tests verts, lint zéro, vérifié
  sur device. Plus aucun écran placeholder dans la coquille.
- **06/06/2026 — Phases 2.7 et 2.8 validées.**
- **06/06/2026 — Phase 2.9 codée (D11 + D12) → 🎉 PHASE 2 COMPLÈTE, en
  attente de validation finale.** Tout le périmètre D1→D12 de UX_UI_SPEC
  est navigable en données fictives : ~45 écrans, 30 tests verts, lint zéro.
- **06/06/2026 — Phases 2 et 3 validées : maquette complète et démontrable.**
- **06/06/2026 — Phase 4 codée côté app.** Auth réelle prête à activer avec
  2 dart-defines (guide : `docs/AUTH_SETUP.md`) ; en attendant les
  identifiants Azure du client, l'app tourne en mock avec **session
  persistée** (plus de re-auth à chaque lancement — vérifié sur device).
  35 tests verts, lint zéro.
- **Bloquant externe :** création du tenant Entra + app registration +
  fédérations sociales (accès Azure/Google/Apple du client requis).
- **06/06/2026 — Phase 4 complétée** (tenant Entra provisionné par CLI,
  page de connexion réelle vérifiée sur device).
- **06/06/2026 — Phase 5 codée côté app.** SDK ZEGO embarqué (APK vert),
  35 tests verts, mock inchangé. **Bloquant externe :** créer le compte
  console.zegocloud.com → AppID/AppSign, puis test voix réel.
- Prochaines options : tester l'audio réel dès identifiants ZEGO fournis ;
  finaliser l'inscription e-mail Entra de bout en bout ; ou démarrer la
  **Phase 6 (backend NestJS sur Azure : économie + tokens RTC)**.
- iOS : non buildable sur cette machine (Linux) — prévu via Mac/CI en phase
  publication ; le code reste 100 % compatible.
- **Prochaine action :** revue visuelle du catalogue sur device (APK), retouches
  éventuelles, puis **Phase 2 — maquette navigable** (coquille + OrnateBottomNav,
  données fictives, écrans).
- **06/06/2026 — Composer flottant unifié (perfection UX chat).** Le pattern
  du salon est devenu un composant du design system
  (`core/widgets/floating_composer.dart` : ouverture animée slide+fade,
  plein écran mobile / 560 dp centré ≥ 600 dp, bouton or+glow RTL,
  haptique) — appliqué au **chat privé** (pilule + boutons ronds 🎁🖼️🎤),
  aux **commentaires Moments** et au salon. Vérifié sur device ; la
  contrainte tablette se vérifie au code (pas de tablette sous la main).
- **06/06/2026 — Phase 8.2 codée et vérifiée sur device.** Azure Web PubSub
  provisionné par CLI (Free_F1) ; messages privés persistés (Azure SQL) et
  **poussés en temps réel** ; bots de bienvenue serveur. **Vu sur le S21 :
  envoi depuis le composer flottant → réponse de ساره arrivée par le
  WebSocket ~2 s après.** 35 tests verts, lint zéro, mocks intacts.
  Reste 8.2b : présence en ligne + 2e device pour un duplex humain-humain.
- **06/06/2026 — Phase 8.3 codée et vérifiée sur device.** Classements &
  profils = **agrégats du grand livre** servis par l'API (le client ne
  calcule jamais un score) ; économie de démo seedée (écritures réelles
  datées sur 30 jours). **Vu sur le S21 :** الثروة/اليوم = mes vrais
  envois (« أنا » 5K sur le podium 🥈), الكل = top 10 seedé (راشد 296K 👑),
  profil avec niveaux réels (3/0) et mur de cadeaux honnêtement vide.
  37 tests verts, lint zéro, mocks intacts (CP/salons/étoiles/agences
  restent maquette jusqu'à leurs systèmes).
- **06/06/2026 — Phase 6.3 codée et vérifiée sur device.** IAP : reçu
  validé côté serveur, anti-rejeu (UNIQUE), crédit `iap_credit` au
  ledger ; Google Play Developer API implémentée (dormante jusqu'aux
  identifiants), Apple 501, bac à sable dev. **Vu sur le S21 :** achat
  600 depuis l'écran de recharge → `iap_credit 600 iap:dev:p1` au grand
  livre, solde serveur synchronisé. **Quota F1 épuisé en cours de route →
  plan scalé en B1 (validé client, ~13 $/mois) + Always On** : plus de
  démarrages à froid. **Consigne UX mémorisée :** les confirmations
  importantes (célébration d'achat) ne s'auto-ferment plus — bouton
  « تم » obligatoire (appliqué aux 6 points d'appel).
- **Bloquant externe (activation IAP réelle) :** Play Console (produits
  `coins_p1…p6` + compte de service → `GOOGLE_PLAY_SA`,
  `ANDROID_PACKAGE`) ; App Store Connect (produits + clé API).
- **06/06/2026 — Phase 8.2b codée et vérifiée sur device.** Présence en
  ligne temps réel : webhook d'événements Web PubSub (HMAC), table
  `presence`, diffusion à tous ; app : WS unique partagée
  messages+présence. **Vu sur le S21 : la pastille de نور s'allume en
  direct quand un client u2 se connecte, s'éteint à sa déconnexion** ;
  duplex humain↔humain prouvé (vrai message de نور reçu en push).
  Bots de démo toujours en ligne. 37 tests verts, lint zéro.
- **06/06/2026 — Sièges de salon autoritaires (8.2c / Phase 5 backend)
  codés et vérifiés sur device.** Le serveur tranche tout : 409 sur siège
  occupé, 403 pour non-hôte, déplacement atomique, libération à la
  déconnexion. **Vu sur le S21 : salon 66400 avec sièges serveur (vides
  → vérité), je m'assois via le serveur, نور s'assoit EN DIRECT depuis un
  2ᵉ client à côté de moi, son siège se libère seul à sa déconnexion.**
  Un bug de course WS/join trouvé sur device et corrigé (re-join
  périodique). 37 tests verts, lint zéro, mode démo inchangé.
- **06/06/2026 — Phase 7.1 codée et vérifiée sur device.** Scène de jeu
  dans le salon : session simulée du flux SDK (joueurs qui rejoignent,
  anneau or au tour, fil d'actions, podium 👑 « الفائز : أنا 🏆 »),
  annonce dans le chat du salon ; `/games/token` en prod (501 propre sans
  identifiants). **Vu sur le S21 : partie de لودو complète.** 40 tests
  verts, lint zéro. **Bloquant externe :** compte SUD MGP / ZEGO MiniGame
  (AppID + Secret + SDK) pour l'adaptateur réel 7.2.
- **06/06/2026 — Phase 7.2 : VRAI Ludo SUD chargé sur device.** SDK SUD
  GIP intégré (`sud_gip_plugin`) : canvas natif dans la scène de jeu,
  `code` joueur signé par **notre** serveur (`/games/code`), credentials
  publics de test SUD. Preuve de bout en bout sur le S21 (build temporaire
  sous le package de démo SUD, car les credentials de test y sont liés —
  erreur 10005 sinon) : `initSDK` → `loadGame` → `progress:100` →
  `onGameStarted` dans logcat, **interface Ludo réelle en arabe à
  l'écran (« سريع · 2 قطع · إعادة رمي النرد »), partie rejointe par tap
  (« انضم إلى اللعبة »)**. Bug trouvé et corrigé : le plugin pose
  `UniqueKey()` sur sa vue native → tout rebuild rechargeait le jeu en
  boucle ; vue créée une seule fois dans le State. `applicationId`
  reverté, app normale réinstallée (jeux en mode démo en attendant le
  compte SUD de production — action client, voir docs/GAMES_SETUP.md).
