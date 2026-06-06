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

## Suite (Phase 6.2+)

- **Grand livre des coins** : Azure SQL (double entrée immuable, ACID) +
  endpoints portefeuille ; validation des reçus IAP (Functions).
- **Auth des endpoints** : Bearer (jetons Entra) — `ApiClient` est prêt.
- Sièges/mute/kick autoritaires + présence : Web PubSub.
- Activer `/rtc/token` : `az webapp config appsettings set -g rg-azurechat
  -n azurechat-api-dev --settings ZEGO_APP_ID=… ZEGO_SERVER_SECRET=…`
