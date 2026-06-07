# Système de cadeaux — blueprint professionnel (Phase 8.4)

> Le cadeau est **le cœur économique ET identitaire** d'Azure Chat : c'est
> lui qui paie l'app, anime les salons et fabrique le statut social.
> Ce document est l'étude de référence (mécaniques des leaders du marché,
> pipeline technique, conformité) et la feuille de route de nos
> incréments. Tout ce qui touche la **valeur** obéit au CLAUDE.md §8 :
> le client n'a jamais autorité — prix, débits, gains lucky, parts hôte
> sont 100 % serveur (ledger append-only, opérations conditionnelles
> SERIALIZABLE).

## 1. Étude du marché (Bigo Live, Yalla, TikTok Live)

Constats transposables, sources en bas de page :

| Mécanique | Standard marché | Notre transposition |
|---|---|---|
| Économie double | coins (achat) → cadeau → beans/diamants hôte, part plateforme ≈ 50 % | ✅ déjà en place : `HOST_SHARE = 0.5`, diamants hôte |
| Paliers d'animation | 1-99 coins : pop 1-2 s ; 100-999 : 5-12 s ; 1000+ : 15-20 s plein écran | tiers `normal/luxury` mappés sur durée + ampleur d'animation |
| Seuil de **bannière** | > 500 diamants : annonce visible de tous | bannière salon ≥ 500, **marquee inter-salons** ≥ 5000 |
| Combo | rafales ×N avec multiplicateurs, fenêtre de combo affichée | compteur combo côté serveur (fenêtre 8 s), bannière ×N |
| Lucky gifts | gain aléatoire, probabilités affichées (conformité) | RNG **serveur**, odds publiées dans le catalogue, gains crédités au ledger |
| Top supporters | classement des donateurs du salon/hôte, statut public | déjà : classements donateurs/receveurs sur agrégats ledger |
| XP asymétrique | recevoir rapporte ~3× plus d'XP qu'envoyer (rétention hôtes) | niveaux richesse/charme : `spend_gift` vs `receive_gift` (déjà) |
| Gift wall | vitrine des cadeaux reçus sur le profil | déjà : mur de cadeaux agrégé du ledger |

## 2. Notre empreinte (différenciation MENA)

1. **Catalogue culturel arabe** : وردة، قهوة (دلة)، صقر، عود، خنجر،
   مبخرة، سيف، جمل، نجمة الخليج… + collections saisonnières
   (رمضان 🌙، العيد 🎉، اليوم الوطني 🇸🇦) activées par le serveur
   (le catalogue est déjà servi par l'API → rotation sans mise à jour
   de l'app).
2. **La scène avant tout** : un cadeau de luxe est un **spectacle de
   salon** — trajectoire de l'envoyeur vers le siège du receveur,
   secousse de l'anneau du siège, pluie de particules aux couleurs du
   cadeau, thème sonore court. Le « game feel » prime sur le réalisme.
3. **Respect culturel** : pas d'imagerie inappropriée ; les cadeaux
   « relation » (CP) restent amicaux/festifs.

## 3. Niveaux de diffusion (qui voit quoi)

| Niveau | Déclencheur | Surface |
|---|---|---|
| L0 — ligne de chat | tout cadeau | message 🎁 dans le fil du salon |
| L1 — chip de siège | tout cadeau | pop sur le siège du receveur (+1 ×qty) |
| L2 — animation plein salon | `luxury` ou total ≥ 100 | overlay plein écran du salon |
| L3 — bannière salon | total ≥ 500 | bandeau or « X a offert Y à Z » au-dessus du chat |
| L4 — marquee inter-salons | total ≥ 5000 | bandeau global (toutes rooms), tap = rejoindre le salon |

Règles d'affichage : une seule animation L2+ à la fois (file d'attente),
les combos fusionnent dans la même bannière (compteur qui s'incrémente),
le receveur et l'envoyeur voient exactement la même chose que la salle
(une seule vérité : l'événement serveur).

## 4. Protocole temps réel (8.4a — implémenté)

L'envoi passe par `POST /gifts/send` (inchangé : débit conditionnel,
part hôte). **Après** le débit réussi, le serveur publie au groupe
Web PubSub `room_<id>` (même canal que les sièges) :

```json
{
  "type": "gift",
  "roomId": "66400",
  "from": { "id": "u42", "name": "خالد" },
  "toUserId": "owner1",
  "gift": { "id": "g7", "name": "صقر", "emoji": "🦅",
             "priceCoins": 500, "tier": "luxury" },
  "qty": 3,
  "totalCoins": 1500,
  "at": "2026-06-07T01:02:03Z"
}
```

- Le **client n'émet jamais** ce frame (il vient du serveur, après le
  ledger) ; pas de valeur falsifiable.
- L'envoyeur joue son animation locale immédiatement (optimiste) et
  ignore son propre frame (`from.id == moi`) ; les autres clients
  rejouent l'événement à réception.
- Fiabilité : la livraison Web PubSub est « at-most-once » par client
  connecté — acceptable pour un événement **cosmétique** (la valeur,
  elle, est dans le ledger ; un client qui rate un frame rate une
  animation, pas de l'argent).

## 5. Mécaniques serveur (incréments suivants)

- **8.4b Combo** : fenêtre 8 s par (envoyeur, cadeau, receveur) tenue
  par le serveur → le frame porte `comboCount` ; la bannière affiche
  « ×N » qui grossit. Multiplicateur de score PK sur paliers (×10 → +5 %).
- **8.4c Lucky engine** : `tier: lucky` → le serveur tire le gain
  (RNG serveur, table de retour publiée, TRJ cible ~30-90 % par palier),
  crédite `coins` au ledger (`lucky_win`), et le frame porte `luckyWin`
  pour l'animation de jackpot. Plafonds/jour et par utilisateur.
- **8.4d Marquee global** : groupe Web PubSub `lobby` ; frame `marquee`
  émis quand total ≥ 5000.
- **Anti-abus** : rate limit par utilisateur (N envois/s), qty ≤ 999,
  vérif d'appartenance au salon, journal complet (ref_id
  `gift:<id>x<qty>:<roomId>`), pas de remboursement client.

## 6bis. Signature visuelle implémentée — « الانفجار السماوي »

Le spectacle de cadeau (`gift_spectacle.dart`, 100 % code : CustomPainter
+ flutter_animate) est notre langage artistique de référence :

- **Palette de marque** : or dominant (gold400/500), **accent azur**
  (wealthCyan — Azure Chat), pointe magenta CP.
- **Palier 0** (< 100) : pop scintillant, gerbe courte de 10 étincelles
  (disques + éclats 4 branches), 1,3 s.
- **Palier 1** (100-999) : l'emoji **monte vers la scène** (trajectoire
  easeOutCubic + impact easeOutBack), 2 ondes de choc d'or, 22
  étincelles, haptique success, 2 s.
- **Palier 2** (≥ 1000) : rideau sombre (la salle s'efface), **soleil
  d'or à 12 rayons en rotation** + halo radial, 3 ondes de choc, double
  gerbe (36 étincelles), **pluie d'emojis** (densité liée à la
  quantité), sortie au zoom-fondu, haptique heavy, 3,4 s.
- **Pilule combo qui chauffe** : magenta→violet, **or à ×5** (+ glow),
  **braise magenta-or à ×10** ; pop élastique à chaque incrément.
- Déterministe par événement (Random(id)) : toute la salle voit
  exactement le même spectacle.

Ce langage est le **fallback définitif** : les assets Rive/Lottie (8.4e)
viendront s'y superposer sans changer le modèle ni les paliers.

### Étude UX — durées et courbe de vie (07/06/2026)

**Référence marché (Bigo Live)** : 1-99 coins → 1-2 s ; 100-999 →
5-12 s ; 1000+ → **15-20 s**. Nos premières durées (1,3/2/3,4 s)
étaient très en dessous — retour client confirmé : « ça disparaît
trop vite ».

**Principes retenus** (animation classique + motion design) :
1. **Entrée en croissance + fondu** (~0,6 s) : le cadeau naît petit et
   translucide, grandit en s'opacifiant (slow-in) — pas de pop sec.
2. **Tenue vivante** (la majorité de la durée) : le cadeau **continue
   de grandir lentement** (+14 %) et **respire** (flottement sinusoïdal
   doux) — une présence, pas une image figée. C'est la phase qui donne
   la sensation de valeur (peak-end rule : ce qu'on retient, c'est le
   sommet et la fin).
3. **Sortie lente** (~0,9 s) : fondu + léger zoom — le cadeau « monte
   au ciel », jamais de coupe.

**Durées retenues** (fallback emoji ; les assets 8.4e pourront allonger
le palier 2 vers les 15-20 s du marché avec une vraie chorégraphie) :

| Palier | Avant | Maintenant | Marché |
|---|---|---|---|
| 0 (< 100) | 1,3 s | **2,8 s** | 1-2 s |
| 1 (100-999) | 2 s | **5 s** | 5-12 s |
| 2 (≥ 1000) | 3,4 s | **8 s** | 15-20 s |

Les phases d'entrée/sortie sont calées en **millisecondes absolues**
(0,6 s / 0,9 s) : allonger une durée allonge la tenue, jamais les
transitions.

## 6. Pipeline d'animation (assets)

- **Standard industrie** : SVGA (séquences PNG alpha < 500 Ko) ou
  VAP/MP4 double-couche pour les gros effets ; Lottie pour les légers.
  Notre stack (STACK.md) prévoit **Rive/Lottie** — on garde :
  - L1/L2 légers : flutter_animate + Lottie (vectoriel, petit) ;
  - L2+ spectaculaires : Rive (state machines : trajectoire → impact
    → pluie de particules) ; SVGA si le studio d'assets l'exige.
- Assets servis par CDN (Azure Blob + cache `cached_network_image`-like
  pour binaires), **préchargés à l'entrée du salon** (top 10 du
  catalogue), fallback **emoji** si asset manquant — la maquette emoji
  actuelle EST le fallback définitif.
- Budget : < 500 Ko par asset L2, < 2 Mo L4 ; 60 fps sur device milieu
  de gamme (à juger à l'œil sur S21).

## 7. Conformité (docs/MONETIZATION_COMPLIANCE.md)

- **Lucky** : probabilités affichées dans le tiroir (champ `odds` déjà
  dans le modèle), gains uniquement en monnaie virtuelle, jamais
  convertibles directement en argent par l'acheteur (les diamants hôte
  relèvent du programme de paiement des créateurs, séparé), plafonds.
- Stores : achats via IAP uniquement (déjà), pas de roue de la fortune
  payante sans divulgation, pas de pression au dépense ciblant mineurs.
- MENA : revue culturelle du catalogue à chaque saison.

## 8. KPIs à instrumenter (phase analytics)

ARPPU, taux de conversion premier cadeau, profondeur de combo moyenne,
part des revenus par tier, déclenchements L3/L4 par jour (effet viral),
TRJ lucky réel vs cible.

## 9. Feuille de route

- [x] 8.4a Transport temps réel (frame `gift` serveur → salle) +
      affichage unifié (chat + animation + chip siège)
- [ ] 8.4b Combo serveur + bannière ×N
- [ ] 8.4c Lucky engine serveur (RNG, TRJ, plafonds)
- [ ] 8.4d Marquee inter-salons (≥ 5000)
- [ ] 8.4e Assets Rive/Lottie des 10 cadeaux phares (studio/asset pack)

---
Sources marché : [guide gifting Bigo](https://lootbar.gg/blog/en/complete-bigo-live-gifts-guide-how-to-earn-send-and-maximize-rewards.html),
[répartition diamants/beans](https://news.bittopup.com/news/bigo-live-gifts-value-2025-diamonds-to-47.61-beans-breakdown),
[monétisation salons audio Bigo](https://news.bittopup.com/news/bigo-live-audio-live-monetization-complete-guide-to-room-formats-retention-gifting),
[gifting TikTok Live](https://www.jivochat.com/blog/tools/tiktok-live-gifts.html),
[implémentation cadeaux virtuels (ZEGOCLOUD)](https://www.zegocloud.com/blog/virtual-gifts),
[formats d'animation SVGA/MP4](https://svga.live/),
[étude académique gift-giving](https://pmc.ncbi.nlm.nih.gov/articles/PMC10793923/).
