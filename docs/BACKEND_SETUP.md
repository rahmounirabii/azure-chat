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

## Suite (6.3+)

- **IAP + validation des reçus** côté serveur (remplace `/grant`).
- **Auth Bearer (Entra)** sur les endpoints (`userId` extrait du jeton, plus
  jamais du corps de requête).
- Sièges/mute/kick autoritaires + présence : Web PubSub.
- Activer `/rtc/token` : appsettings `ZEGO_APP_ID` + `ZEGO_SERVER_SECRET`.
