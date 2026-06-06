# Architecture — Azure Chat

## 1. Architecture de l'app Flutter

**Approche : feature-first + clean architecture légère + repository pattern.**
La règle d'or de la phase actuelle : **l'UI dépend d'interfaces de repository, pas de
sources de données concrètes.** En maquette, on branche des sources **mock** ; plus
tard, des sources **réelles** (API/SDK), sans réécrire l'UI.

```
lib/
├── main.dart
├── app/
│   ├── app.dart                 # MaterialApp.router, thème, localisation, RTL
│   ├── router.dart              # go_router (toutes les routes)
│   └── di.dart                  # providers Riverpod (injection)
├── core/
│   ├── theme/                   # design tokens, ThemeData, thèmes saisonniers
│   ├── widgets/                 # composants partagés (OrnateFrame, RankBadge, ...)
│   ├── localization/            # intl / arb (AR principal, EN secondaire)
│   ├── utils/ , constants/ , errors/
├── features/
│   ├── auth/        { presentation/ , domain/ , data/ }
│   ├── home/        { presentation/ , domain/ , data/ }
│   ├── room/        { presentation/ , domain/ , data/ }
│   ├── gifts/       { presentation/ , domain/ , data/ }
│   ├── wallet/      { presentation/ , domain/ , data/ }
│   ├── games/       { presentation/ , domain/ , data/ }
│   ├── profile/     { presentation/ , domain/ , data/ }
│   ├── moments/     { presentation/ , domain/ , data/ }
│   ├── messages/    { presentation/ , domain/ , data/ }
│   ├── activities/  { presentation/ , domain/ , data/ }
│   ├── rankings/    { presentation/ , domain/ , data/ }
│   └── agency/      { presentation/ , domain/ , data/ }
└── mock/
    └── (jeux de données fictives + sources mock par feature)
```

Dans chaque feature :
- **domain/** : entités + interfaces de repository (`abstract class RoomRepository`).
- **data/** : modèles + sources. Deux implémentations à terme : `MockRoomRepository`
  (maintenant) et `RemoteRoomRepository` (plus tard). Un provider Riverpod choisit
  laquelle injecter.
- **presentation/** : écrans + widgets + state (Riverpod notifiers).

Bénéfice : la maquette complète se construit avec `Mock*Repository`, puis le câblage
réel ne touche que `data/`, pas l'UI.

---

## 2. Où se branchent les services réels (phases ultérieures)

- **Auth** → Entra External ID (téléphone/Google/Apple).
- **Salon audio** → SDK ZEGOCLOUD/Agora (audio) + **état métier via le backend**
  (sièges, mute, kick) poussé en temps réel (Web PubSub).
- **Gifts/Wallet** → backend (catalogue, grand livre des coins, IAP, validation reçus).
- **Games** → mini-jeux du SDK ; l'argent autour des jeux (le cas échéant) passe par
  le backend.
- **Moments/Messages/Rankings/Agency** → APIs backend (Cosmos DB / SQL).

---

## 3. Backend Azure (résumé — détail dans le projet à la phase backend)

- **Calcul** : Azure Container Apps / AKS (microservices NestJS).
- **Temps réel d'état** : Azure Web PubSub + Azure Cache for Redis (présence, sièges,
  leaderboards).
- **Données** : Azure SQL (**grand livre des coins en double entrée, ACID**),
  Cosmos DB (messages, feed, événements), Blob Storage + Front Door (assets/CDN).
- **Événements** : Service Bus / Event Hubs (découplage, pics de cadeaux).
- **Identité** : Microsoft Entra External ID. **Secrets** : Key Vault (Managed Identity).
- **Paiements** : Functions pour **validation des reçus côté serveur** ; abstraction
  IAP + options externes (voir `MONETIZATION_COMPLIANCE.md`).
- **Modération** : Azure AI Content Safety (texte/image) + AI Speech (audio).
- **Edge/sécu** : Front Door (WAF, DDoS), APIM (passerelle, quotas).
- **Observabilité** : Application Insights + Azure Monitor.
- **Tokens RTC** : générés et signés côté serveur, courte durée, par salon + rôle.

---

## 4. Sécurité (transverse)

- Jamais de secret/clé/App Certificate côté client.
- JWT courts + refresh ; MFA pour l'admin ; RBAC Admin/Team/Client.
- Chiffrement en transit/au repos ; validation serveur de tout ce qui a de la valeur
  (coins, achats, résultats).
- Conformité données (RGPD/loi locale), suppression de compte, rétention.

---

## 5. Principe directeur (rappel)

Le client ne fait jamais autorité sur la valeur (coins, sièges, résultats). **Le
serveur dispose, le client affiche.** Voir aussi `MONETIZATION_COMPLIANCE.md` et
`TRUST_SAFETY.md`.
