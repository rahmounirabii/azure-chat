# Modèle de données — Azure Chat

Entités principales (servent d'abord aux **données fictives** de la maquette, puis aux
APIs réelles). À implémenter comme modèles Dart immuables (avec `copyWith`,
sérialisation JSON) côté app.

## User
- id, username, avatarUrl, bio, country, gender, birthDate (contrôle d'âge)
- level (XP), xp, vipTier (0..N), wealthLevel
- coinsBalance (affichage ; **source de vérité = grand livre côté serveur**)
- cpPartnerId (couple), followersCount, followingCount
- status (active / banned), roles (user/host/admin)

## Room
- id, name, coverUrl, ownerId, country, tags[], agencyId
- category (Friends / Game / …), rankBadge (1/2/3/null), vipTier
- participantCount, listeners[], seats: Seat[8]
- isLocked, theme (saisonnier)

## Seat
- index (0..7), userId|null, isLocked, isMuted, isSpeaking (→ onde sonore)

## Gift
- id, name, assetUrl (Rive/Lottie), costCoins, hostSharePercent, tier, isAnimated/is3D, active

## GiftTransaction
- id, senderId, receiverId, roomId, giftId, qty, timestamp

## CoinLedgerEntry  (côté serveur — double entrée immuable)
- id, userId, type (purchase/spend_gift/receive_gift/payout/admin_adjust), amount,
  refId, timestamp  → le solde = somme des entrées (jamais édité directement)

## CoinPack (recharge)
- id, coins, priceLocal, storeProductId (IAP), bonus

## Club / Agency
- id, name, logoUrl, ownerId, members[], hosts[] (وكالة), rank

## Ranking
- type (CP / Club / Wealth), scope (country/global), period (day/week), entries[] (top N)

## Moment (لحظات)
- id, authorId, media[], text, likesCount, commentsCount, createdAt

## Conversation / Message
- conversation: id, participantIds[], lastMessage, unreadCount
- message: id, conversationId, senderId, type (text/share), content, createdAt

## Activity / Event (النشاطات)
- id, title, bannerUrl, type, startsAt, endsAt, rewards

## GameSession (intégration SDK)
- id, roomId, gameType (ludo/uno), players[], state (géré par le SDK), startedAt

## ModerationReport / ModerationAction (Trust & Safety)
- report: id, reporterId, targetType (user/room/message), targetId, reason, createdAt
- action: id, moderatorId, targetId, type (mute/kick/ban), duration, createdAt

> En phase maquette : générer des jeux de données fictives réalistes (noms arabes,
> drapeaux, avatars placeholder, salons variés) pour que l'app **paraisse vivante**.
