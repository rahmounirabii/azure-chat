# Spécification UX/UI — Azure Chat (complète & exhaustive)

Document central de la phase maquette. Objectif : **rien d'omis**. Toute l'app doit
pouvoir être construite en maquette navigable (données fictives) à partir de ce seul
document, dans le style des grandes apps audio arabes (réf. `design/references/`).
Chaque écran liste ses **états** (chargement / vide / erreur) — aucun écran nu.

Légende : 🧩 = composant réutilisable · 🎞️ = animation/feel à soigner · 🔒 = action
sensible (contrôle hôte/admin).

---

## A. PRINCIPES DE DIRECTION ARTISTIQUE

- **Dark Mode opulent et gamifié** (pas minimaliste). Fonds nuit, accents **or/ambre**,
  **tons joaillerie**.
- **Décoration hiérarchique** : plus c'est prestigieux (rang, VIP, richesse, charme),
  plus le cadre/effet est riche (bronze → argent → or → diamant/joaillerie).
- **Micro-interactions partout** : chaque action a un retour visuel + sonore + haptique.
- **RTL arabe natif**, arabe langue principale (anglais secondaire). Chiffres arabes
  optionnels.
- **Thèmes saisonniers** (Ramadan, Aïd, etc.) : système d'habillage interchangeable.
- **Deux monnaies** (standard du genre) : **Coins (ذهب)** = on dépense (recharge) ;
  **Diamants (ماس)** = on gagne (cadeaux reçus, convertibles/retirables).

---

## B. DESIGN SYSTEM (tokens) — à construire AVANT les écrans

### Couleurs (proposition, à affiner à l'œil)
- Fonds : `bg/900` (nuit profond), `bg/800`, `surface` (cartes), `surface/elevated`.
- Or/ambre : `gold/500 #E6B450`, `gold/400 #F2C94C` (gradients premium + glow).
- Joaillerie : CP/couple `magenta #FF3D77` ; Wealth `cyan #3DA9FC` ; premium
  `violet #8A5CF6` ; charme `rose-gold`.
- Tiers de rang : bronze `#CD7F32`, argent `#C0C0C0`, or `#FFD700`, diamant (gradient).
- Sémantique : success/warning/error/info ; genre (homme/femme) ; online/offline.
- Texte : `text/high`, `text/medium`, `text/disabled` (contraste AA en dark).

### Typographie
- **Cairo** / **Tajawal** : Display, H1, H2, Title, Body, Caption, Overline (400/600/
  700/800).

### Espacement, rayons, élévation
- Grille 4 px ; rayons sm8/md12/lg16/xl24/pill ; ombres dark + **glow doré** premium.

### Iconographie & illustrations
- Set d'icônes cohérent (outline + filled actif). Placeholders d'avatars, drapeaux,
  illustrations d'états vides.

### Motion (règles globales) 🎞️
- Durées : micro 120-200 ms, transitions 250-350 ms, célébrations 600-1200 ms.
- Courbes : easeOutCubic standard ; ressort léger pour les éléments ludiques.
- Page transitions RTL cohérentes ; shimmer pour le chargement.

---

## C. BIBLIOTHÈQUE DE COMPOSANTS 🧩 (catalogue/storybook interne d'abord)

**Identité & statut** : Avatar (avec **frame** + **anneau de niveau** + point online),
AvatarStack, OrnateFrame (tiers), RankBadge (1/2/3 + médailles), VipBadge (VIP1…N),
WealthLevelBadge, CharmLevelBadge, NobilityBadge (optionnel), GenderAgeChip,
CountryFlagChip, IdTag (ID spécial), Nameplate (plaque), DecorationMount (véhicule/
entrée).

**Monnaie & niveaux** : CoinChip, DiamondChip, LevelProgressBar, VipProgress,
WealthMeter, CharmMeter.

**Salon** : RoomCard (liste + grille), SeatWidget (tous états), SoundWaveRing /
SpeakingIndicator, AudienceBar, MicButton, GiftButton, EmojiButton, GameButton,
RoomActionBar, UserMiniCard (popup au tap d'un siège), GiftDrawer, GiftItem,
GiftComboButton, GiftAnimationOverlay (support **SVGA** + Rive/Lottie),
EntryEffectOverlay (entrée VIP/véhicule), RoomThemeBackground, ChatBubble (text/
system/gift/join), QuickReactionBar, PkBattleBar (optionnel), LuckyBagWidget.

**Découverte** : BannerCarousel, RankingCard (CP/Club/Wealth), RankingPodium (top3),
RankingRow, FilterChipBar, SearchBar, TabBar orné.

**Système** : PrimaryButton/SecondaryButton/GhostButton/IconButton (états + ripple),
OrnateBottomNav, AppBar (variantes), TextField, OtpInput, CountryCodePicker,
ImagePicker+Cropper, Skeletons (par type d'écran), EmptyState, ErrorState (retry),
LoadingOverlay, Toast/Snackbar, AppDialog, AppBottomSheet, ConfirmSheet,
SegmentedTabs, CheckInCalendar, LuckyWheel, MedalGrid, PromoBadge, OfflineBanner.

---

## D. INVENTAIRE EXHAUSTIF DES ÉCRANS

> Tous en données fictives **réalistes** (noms arabes, drapeaux, avatars, salons
> variés, animations). On doit pouvoir tout parcourir comme une vraie app.

### D1. Démarrage & authentification
1. **Splash** — logo animé, thème saisonnier, contrôle version/maintenance.
2. **Choix de langue** (AR/EN) — premier lancement.
3. **Onboarding** — 2-3 slides illustrées (valeur de l'app), skip.
4. **Connexion** — boutons Téléphone / Google / Apple (+ invité optionnel), CGU/
   confidentialité.
5. **Saisie téléphone** — CountryCodePicker + numéro.
6. **OTP** — OtpInput 6 chiffres, minuteur + renvoi, erreurs.
7. **Création de profil** — avatar (picker+crop), pseudo, genre, date de naissance
   (contrôle d'âge), pays.
8. **Priming permissions** — micro, notifications (écrans explicatifs avant la demande
   système).
   - États : chargement (envoi OTP), erreur (numéro invalide, OTP faux, réseau).

### D2. Coquille principale (OrnateBottomNav — 5 onglets)
Accueil · Activités/Moments · **Salon (central)** · Messages · Moi.
- Mini-lecteur **salon en cours** (barre flottante quand on minimise un salon, type PiP).

### D3. Accueil & découverte
9. **Accueil** — TabBar (Explorer/Populaire · Hashtag · Suivis · À proximité) ;
   BannerCarousel ; **rangée RankingCards (CP / Club / Wealth)** ; entrées rapides
   (Événements, Lucky, Check-in) ; FilterChipBar (pays + Recommandé/Nouveau/Populaire/
   Party/Musique/Jeux) ; **RoomCards** en **liste ET grille** (bascule de vue) ;
   pull-to-refresh + scroll infini.
10. **Explorer / Hashtag** — salons par tendance/hashtag, sections thématiques.
11. **Recherche** — onglets (Utilisateurs / Salons / ID / Agences), recherches
    récentes, tendances.
    - États : skeleton de cartes, vide (« aucun salon »), erreur réseau (retry).

### D4. Salon audio — CŒUR (le plus détaillé)
12. **Salon (vue principale)** :
    - **En-tête** : nom, **ID du salon**, pays, compteur en ligne, suivre le salon,
      partager, **minimiser (PiP)**, quitter, menu ⋯.
    - **Sièges** : siège **hôte/propriétaire** + **grille de 8 sièges**.
      - États du SeatWidget : **vide** (icône +), **verrouillé** 🔒, **occupé**
        (avatar+frame, pseudo, micro on/off, **anneau d'onde quand il parle** 🎞️,
        badge de charme/valeur reçue, décoration), **VIP** (cadre spécial).
    - **Auditeurs** : AudienceBar (avatars + compteur), accès liste complète.
    - **Flux de chat** : messages texte, **messages système** (join, follow), **messages
      de cadeau**, défilement auto.
    - **RoomActionBar** : micro on/off, **Cadeaux**, **Emoji/réactions**, **Jeux**,
      message, ⋯ (effets, musique de fond, paramètres).
    - **EntryEffectOverlay** 🎞️ : entrée animée des VIP / véhicules (mounts).
    - **GiftAnimationOverlay** 🎞️ : plein écran lors d'un envoi, **proportionné à la
      valeur**, compteur de combo (« x1, x10, x99 »), prise d'écran pour gros cadeau.
    - États : connexion au salon (loader), salon plein, salon verrouillé (mot de passe),
      hôte absent, erreur de connexion.
13. **Mini-carte utilisateur (UserMiniCard)** — au tap d'un siège/avatar : avatar+frame,
    niveaux (richesse/charme), VIP, pays, boutons : **envoyer un cadeau**, suivre,
    mentionner, voir le profil, 🔒 mute, 🔒 kick, 🔒 verrouiller le siège, 🔒 nommer
    admin, **signaler**.
14. **Tiroir de cadeaux (GiftDrawer)** — onglets : **Normaux / Luxe / CP-Relation /
    Lucky (aléatoire) / Mon sac** ; grille de cadeaux (Rive/Lottie/SVGA) ; **sélecteur
    de quantité + combo** ; **destinataire** (tous les sièges / un siège précis) ;
    **solde Coins + bouton recharger** ; pour les cadeaux **Lucky** : **affichage des
    probabilités** (obligatoire). 🎞️
15. **Réactions/Emoji** — barre d'emojis, **emojis interactifs** (dé, etc.).
16. **Mini-jeu dans le salon** — overlay de lancement + vue d'un jeu intégré (maquette
    d'intégration ; logique réelle via SDK plus tard).
17. **Gestion du salon (hôte/admin)** 🔒 — panneau : gérer les sièges (verrouiller/
    libérer/inviter), **mute all**, mode micro (libre / sur invitation), **paramètres
    du salon** (nom, couverture, annonce, message de bienvenue, **mot de passe**, tags,
    **thème/fond**, musique), liste des admins, **liste noire**.
18. **Annonce / bienvenue du salon** — éditer l'annonce épinglée, le message d'accueil.
19. **Musique de fond / DJ** — sélection et contrôle (maquette).
20. **Lucky bag / enveloppe** — distribution de coins dans le salon (envoyer/réclamer).
21. **PK / Battle** (optionnel, typique) — barre de score salon-vs-salon, minuteur.
22. **Créer / éditer un salon** — nom, couverture, type/tag, pays, verrou, bienvenue.

### D5. Économie & boutique
23. **Portefeuille** — soldes **Coins** & **Diamants**, raccourcis Recharger / Gagner /
    **Échanger (diamants→coins)** / **Retrait (hôte)** ; historique des transactions.
24. **Recharge** — grille de **packs**, bonus 1ère recharge, promotions, méthode de
    paiement (UI ; conformité IAP gérée en phase backend), confirmation, reçu.
25. **Boutique** — onglets : **cadres d'avatar**, **effets d'entrée**, **véhicules/
    mounts**, **bulles de chat**, **thèmes de salon**, **cartes de profil**, **ID
    spéciaux**, **plaques (nameplates)** ; aperçu + achat en coins.
26. **Mon sac / Backpack** — cosmétiques possédés (équiper/retirer), cadeaux reçus,
    consommables, durées d'expiration.
    - États : vide (« aucun article »), achat réussi (célébration 🎞️), solde insuffisant
      (→ recharge).

### D6. Profil, niveaux & relations
27. **Mon profil** — avatar+frame, **ID**, badges (**niveau richesse**, **niveau
    charme**, **VIP**, genre/âge, pays), bio, **CP/partenaire**, compteurs (fans/
    suivis/visiteurs), **mur de cadeaux**, **album photos**, **médailles/badges**,
    décorations équipées, raccourcis (portefeuille, boutique, niveaux, VIP).
28. **Éditer le profil** — avatar, pseudo, bio, genre, pays, album.
29. **Profil d'un autre** — suivre, message, **cadeau**, **inviter en CP**, ajouter ami,
    ⋯ (**signaler / bloquer**).
30. **Centre des niveaux** — progression **richesse** & **charme**, paliers,
    « comment monter ».
31. **Centre VIP** — paliers VIP1…N, privilèges comparés, acheter/renouveler.
32. **Centre CP / Relation** — proposer, espace CP, niveau de CP, anniversaire.
33. **Noblesse / Aristocratie** (optionnel, typique) — paliers (chevalier…roi),
    privilèges.
34. **Listes** — Fans, Suivis, Amis, **Visiteurs (« qui a vu mon profil »)**.
35. **Médailles / Succès** — grille de badges débloqués/à débloquer.

### D7. Moments (لحظات)
36. **Fil Moments** — publications (image/texte/vidéo), like, commentaire, partage.
37. **Créer un moment** — média + texte, sélection visibilité.
38. **Détail d'un moment** — commentaires, likes, partage.
    - États : vide (« aucun moment »), chargement, erreur.

### D8. Messages & notifications
39. **Liste des conversations** — onglets : Discussions / **Interactions** (likes,
    commentaires, follows) / **Système-Officiel** ; non-lus, épingler.
40. **Conversation** — texte, **message vocal**, image, **cadeau**, **partage de salon/
    profil**, stickers/emoji.
41. **Demandes d'amis / Notifications** — accepter/refuser, centre de notifications.
    - États : vide, chargement, erreur.

### D9. Activités & événements (النشاطات)
42. **Liste d'événements** — bannières, événements en cours/à venir.
43. **Détail d'événement** — règles, récompenses (souvent type web-view).
44. **Check-in quotidien** — CheckInCalendar + récompenses. 🎞️
45. **Tâches / Quêtes** — quotidiennes/hebdo, progression, réclamer.
46. **Roue de la chance / Lucky** — LuckyWheel, mises en coins, lots (probabilités
    affichées). 🎞️

### D10. Classements (الترتيب)
47. **Classements** — onglets : **CP**, **Richesse**, **Charme**, **Salons/Club**,
    **Donateurs**, **Receveurs**, **Stars/Hôtes**, **Agences** ; portée : jour/semaine/
    mois/total, **pays/global** ; **RankingPodium (top3)** + liste.

### D11. Agences & clubs (وكالة / نادي)
48. **Page d'agence** — bannière, hôtes, données, rang ; **rejoindre / enregistrer un
    hôte** (maquette ; KYC/payout en phase backend).
49. **Gestion d'hôtes** (propriétaire d'agence) — liste, performances, revenus.
50. **Page de club** — membres, niveau, rang, salon de club.

### D12. Système & réglages
51. **Paramètres** — Compte & sécurité (comptes liés, téléphone, mot de passe),
    Confidentialité (qui peut me parler, **liste de blocage**, invisibilité,
    localisation), Notifications, Langue, **Mode jeune/parental**, Aide & feedback,
    **Signaler un problème**, À propos/version, **Déconnexion**, **Supprimer le compte**,
    Thème saisonnier.
52. **États globaux** — Skeletons par écran, EmptyState soignés, ErrorState (retry),
    **Offline banner**, **Mise à jour requise / Maintenance**, **Permission refusée**.

### D13. Panneau d'administration (web — phase ultérieure, pour mémoire)
- Tableau de bord ; comptes ; salons ; **signalements/modération** ; recharges ;
  **édition prix des cadeaux** ; boutique/catalogue ; agences/**payouts** ; événements ;
  RBAC **Admin / Team / Client** ; **journal d'audit**.

---

## E. ANIMATIONS & « FEEL » À SOIGNER 🎞️ (jugés à l'œil, sur device)

- **Entrée dans le salon** : effet VIP / véhicule (mount) qui traverse l'écran.
- **Onde sonore** : anneau réactif autour de l'avatar qui parle (mock : aléatoire en
  maquette).
- **Envoi de cadeau** : overlay plein écran, **combo (x1/x10/x99)**, son + haptique ;
  **un gros cadeau doit “claquer”** (taille/durée/particules proportionnées à la valeur).
- **Level-up / VIP / médaille** : célébration.
- **Check-in / roue** : feedback satisfaisant.
- **Transitions** RTL cohérentes ; **shimmer** au chargement.

> ⚠️ Ce « feel » **n'a pas d'oracle automatique**. Claude Code l'implémente ; **toi tu
> prends le téléphone et tu valides** chaque interaction clé. C'est ta part.

---

## F. QUALITÉ TRANSVERSE (à respecter sur CHAQUE écran)

- **RTL complet** + arabe principal/anglais secondaire ; formats nombre/date localisés.
- **Dark Mode** opulent, contraste AA, **tap targets ≥ 44px**, support font scaling,
  **libellés d'accessibilité (Semantics)**.
- **Aucun écran nu** : toujours chargement (skeleton) / vide / erreur (retry).
- **Cohérence** : tout passe par les composants 🧩 du design system, jamais de style
  ad hoc.
- **Golden tests** sur les composants et écrans clés pour figer le rendu.
- Données fictives **vivantes** pour que la maquette paraisse réelle.

---

## G. ORDRE DE CONSTRUCTION RECOMMANDÉ (pour « rien d'omis »)

1. Design system (B + C). 2. Coquille + nav (D2). 3. Auth (D1). 4. Accueil/découverte
(D3). 5. **Salon + cadeaux** (D4) — le cœur, à soigner. 6. Économie/boutique (D5).
7. Profil/niveaux/relations (D6). 8. Social : moments/messages (D7-D8). 9. Activités/
classements (D9-D10). 10. Agences/clubs (D11). 11. Réglages + états globaux (D12).
12. Passe finale **polish & feel** (E) sur device.

Voir `ROADMAP.md` pour le découpage en phases validables.
