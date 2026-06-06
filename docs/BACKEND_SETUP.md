# Backend Azure Chat — API NestJS sur Azure App Service

## ✅ Déployé (06/06/2026, via Azure CLI)

| Ressource | Valeur |
|---|---|
| Plan App Service | `plan-azurechat` — **F1 (gratuit)**, Linux, West Europe |
| Web App | `azurechat-api-dev` → <https://azurechat-api-dev.azurewebsites.net> |
| Runtime | Node 22 LTS, build Oryx (`SCM_DO_BUILD_DURING_DEPLOYMENT`) |
| Code | `backend/` (NestJS 11, TypeScript strict) |

> ⚠️ F1 = niveau gratuit : démarrage à froid possible (~30 s après
> inactivité), 60 min CPU/jour. Passer en B1 pour la prod.

## Endpoints (Phase 6.1)

| Méthode | Chemin | Rôle |
|---|---|---|
| GET | `/health` | Sonde de vie |
| GET | `/catalog/gifts` | Catalogue cadeaux (inclut « قمر أزور » 🛰️, absent du mock → preuve visuelle du câblage) |
| GET | `/catalog/shop` | Boutique cosmétiques |
| GET | `/catalog/packs` | Packs de recharge |
| POST | `/rtc/token` | Jeton **token04 ZEGO** généré côté serveur — 501 tant que `ZEGO_APP_ID`/`ZEGO_SERVER_SECRET` ne sont pas définis sur l'App Service |

## Brancher l'app

```bash
flutter run --dart-define=API_BASE_URL=https://azurechat-api-dev.azurewebsites.net
```
Sans la variable : l'app reste en **mode démo** (mocks — consigne client :
ne jamais les supprimer).

## Déployer une mise à jour du backend

```bash
cd backend
zip -r /tmp/api.zip package.json tsconfig.json src
az webapp deploy -g rg-azurechat -n azurechat-api-dev \
  --src-path /tmp/api.zip --type zip
```

## ✅ 6.2 — Grand livre des coins (Azure SQL, 06/06/2026)

| Ressource | Valeur |
|---|---|
| Serveur SQL | `azurechatdev-sql.database.windows.net` (admin `azadmin`) |
| Base | `db-azurechat` — **serverless GP Gen5, offre gratuite** (auto-pause) |
| Schéma | `ledger_entries` append-only (trigger anti UPDATE/DELETE), balance = `SUM(amount)`, devises coins/diamonds — créé au boot par `LedgerService` |
| Secrets | Appsettings App Service (`SQL_*`, `ADMIN_KEY`) — ⚠️ migrer vers **Key Vault** en production |

Endpoints ajoutés :

| Méthode | Chemin | Rôle |
|---|---|---|
| GET | `/wallet/:userId/balance` | Soldes coins + diamants (somme du ledger) |
| GET | `/wallet/:userId/entries` | Dernières écritures |
| POST | `/wallet/:userId/grant` | Crédit dev (header `x-admin-key`) — remplacé par la validation IAP en 6.3 |
| POST | `/gifts/send` | **Le serveur fait autorité** : prix lu au catalogue serveur, **débit conditionnel SERIALIZABLE** (402 si insuffisant), crédit 50 % en diamants à l'hôte (double entrée) |

Côté app (`API_BASE_URL`) : le portefeuille se synchronise sur le serveur
(icône ☁️✓) et l'envoi de cadeau passe par `/gifts/send` ; en mode démo,
tout reste local (mocks préservés).

Vérifié de bout en bout : grant 10000 → قصر 5000 débité → hôte +2500 💎 →
402 sur dépense trop grande → device affichant le solde serveur (55K).

## ✅ 8.2 — Messages privés temps réel (Azure Web PubSub, 06/06/2026)

| Ressource | Valeur |
|---|---|
| Web PubSub | `azurechat-pubsub.webpubsub.azure.com` — **Free_F1** (20 connexions, 20K msgs/jour), hub `chat` |
| Schéma | `dm_messages` (expéditeur/destinataire/type/contenu) — créé au boot par `ChatService` |
| Secret | Appsetting `WEBPUBSUB_CONNECTION` (App Service) — ⚠️ Key Vault en prod |

| Méthode | Chemin | Rôle |
|---|---|---|
| GET | `/chat/negotiate` | **URL WebSocket signée** pour l'utilisateur du jeton (2 h) — jamais de clé côté app |
| GET | `/chat/conversations` | Conversations (dernière activité d'abord) ; au 1er passage, **bots de bienvenue** (ساره, حسن) |
| GET | `/chat/:peerId/messages` | Historique avec un interlocuteur (`fromMe` calculé serveur) |
| POST | `/chat/:peerId/messages` | Persiste + **pousse au destinataire** via Web PubSub ; si l'interlocuteur est un bot de démo, sa réponse est persistée et poussée ~1,5 s après — le chemin exact d'un vrai message |

Convention : l'id de conversation **est** l'id de l'interlocuteur (une
conversation par paire). Côté app : `RemoteChatRepository` (REST +
WebSocket avec reconnexion 3 s) ; en démo, `MockChatRepository` répond par
le même flux `incoming()` — l'UI ne voit aucune différence.

Vérifié de bout en bout (local + prod) : negotiate → WS ouvert → POST vers
ساره → réponse du bot reçue **par le push WebSocket** ~1,5 s après.

## ✅ 8.3 — Classements & profils (agrégats du grand livre, 06/06/2026)

Aucune table nouvelle : tout est **`SUM(...)` sur `ledger_entries`** —
le client ne calcule ni n'envoie jamais un score.

| Méthode | Chemin | Rôle |
|---|---|---|
| GET | `/rankings/:board?scope=day\|week\|month\|all` | Top 10. `wealth`/`donors` = coins offerts (`spend_gift`), `charm`/`receivers` = diamants reçus (`receive_gift`) |
| GET | `/profiles/me` · `/profiles/:userId` | Agrégats : coins dépensés, diamants reçus, **niveaux** (courbe √), **mur de cadeaux** (qty parsée des `ref_id gift:<id>x<qty>:…`) |

Seed : une économie de démo (~120 écritures réelles, datées sur 30 jours,
marquées `ref_id LIKE '%:seed'`) est insérée une fois pour que les
tableaux vivent en dev. Côté app : `RemoteRankingsRepository`
(richesse/charme/donateurs/receveurs servis par l'API, les tableaux sans
système serveur — CP, salons, étoiles, agences — restent maquette) et
`RemoteProfileRepository` (niveaux + mur réels, cosmétique maquette).

## Suite (6.3+)

- **IAP + validation des reçus** côté serveur (remplace `/grant`).
- **Auth Bearer (Entra)** sur les endpoints (`userId` extrait du jeton, plus
  jamais du corps de requête).
- Sièges/mute/kick autoritaires + présence : Web PubSub.
- Activer `/rtc/token` : appsettings `ZEGO_APP_ID` + `ZEGO_SERVER_SECRET`.
