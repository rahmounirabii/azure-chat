# Activation de l'audio temps réel (ZEGOCLOUD)

L'app est **déjà câblée** : `RoomAudioService` (interface) avec
`ZegoRoomAudioService` (zego_express_engine, scénario High-Quality
Chatroom) en **mode jeton serveur** (`POST /rtc/token`, token04, identité
du Bearer — jamais du corps —, renouvellement à `onRoomTokenWillExpire` :
aucun secret dans l'app). Sans identifiants, le service muet laisse la
simulation de la maquette. Il manque un **compte ZEGOCLOUD** (gratuit :
10 000 minutes/mois).

## 1. Créer le projet ZEGOCLOUD (≈ 5 min — action client)

1. S'inscrire sur <https://console.zegocloud.com>.
2. Créer un projet → cas d'usage **Voice Call / Live Audio Room**.
3. Récupérer dans la page du projet : **AppID** (nombre) et
   **ServerSecret** (32 caractères — pour le backend). L'**AppSign**
   n'est utile qu'au mode dev sans backend.

## 2. Activer

**Mode normal (jeton serveur)** — 2 appsettings + 1 dart-define :

```bash
az webapp config appsettings set -g rg-azurechat -n azurechat-api-dev \
  --settings ZEGO_APP_ID=1234567890 ZEGO_SERVER_SECRET=<32 caractères>

flutter run \
  --dart-define=API_BASE_URL=https://azurechat-api-dev.azurewebsites.net \
  --dart-define=ZEGO_APP_ID=1234567890
```

**Mode dev sans backend** (AppSign embarqué — jamais en production) :

```bash
flutter run --dart-define=ZEGO_APP_ID=… --dart-define=ZEGO_APP_SIGN=…
```

## 3. Ce qui s'active alors

- Entrer dans un salon **rejoint réellement le canal** (`loginRoom`,
  avec jeton serveur ; l'uid de connexion = celui signé dans le jeton).
- **S'asseoir + ouvrir le micro** publie ton flux audio ; l'anneau d'onde
  de TON siège est piloté par **ton vrai niveau de voix** (les
  utilisateurs fictifs gardent leur simulation pour que la maquette reste
  vivante).
- Un **second appareil** rejoignant la même room s'entend en direct ; ses
  arrivées/départs apparaissent dans le chat
  (« انضم إلى الغرفة (صوت مباشر) 🎧 »).
- La permission micro est demandée au priming D1-8 (et requise par le
  manifeste).

## 4. Sécurité

- `POST /rtc/token` est **gardé par Bearer** ; l'uid signé dans le jeton
  vient de l'identité authentifiée (anti-usurpation). Jetons courts
  (1 h), renouvelés par le SDK avant expiration.
- L'AppSign ne doit **jamais** être distribué dans un build de
  production ; le mode jeton est le mode par défaut dès que l'API est
  configurée.

## 5. Vérifiable vs. à juger à l'œil

- **Auto** : `loginRoom` retCode 0 dans les logs ZEGO, publication
  `azc_<uid>`, niveaux sonores reçus.
- **À l'œil/à l'oreille** : voix réelle entre 2 appareils, latence,
  anneau d'onde du siège calé sur la voix — revue humaine sur device.
