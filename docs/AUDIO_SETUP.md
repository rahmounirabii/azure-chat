# Activation de l'audio temps réel (ZEGOCLOUD)

L'app est **déjà câblée** (Phase 5) : `RoomAudioService` (interface) avec
`ZegoRoomAudioService` (zego_express_engine, scénario High-Quality
Chatroom). Sans identifiants, le service muet laisse la simulation de la
maquette. Il manque un **compte ZEGOCLOUD** (gratuit : 10 000 minutes/mois).

## 1. Créer le projet ZEGOCLOUD (≈ 5 min)

1. S'inscrire sur <https://console.zegocloud.com>.
2. Créer un projet → cas d'usage **Voice Call / Live Audio Room**.
3. Récupérer **AppID** (nombre) et **AppSign** (chaîne hexadécimale) dans
   la page du projet.

## 2. Lancer en mode audio réel

```bash
flutter run \
  --dart-define=ZEGO_APP_ID=1234567890 \
  --dart-define=ZEGO_APP_SIGN=abcdef0123... \
  # (cumulable avec les dart-define Entra de docs/AUTH_SETUP.md)
```

## 3. Ce qui s'active alors

- Entrer dans un salon **rejoint réellement le canal** (`loginRoom`).
- **S'asseoir + ouvrir le micro** publie ton flux audio ; l'anneau d'onde
  de TON siège est piloté par **ton vrai niveau de voix** (les
  utilisateurs fictifs gardent leur simulation pour que la maquette reste
  vivante).
- Un **second appareil** (ou le même AppID dans une autre app de test)
  rejoignant la même room s'entend en direct ; ses arrivées/départs
  apparaissent dans le chat (« انضم إلى الغرفة (صوت مباشر) 🎧 »).
- La permission micro est demandée au priming D1-8 (et requise par le
  manifeste).

## 4. Sécurité — à faire en phase backend

⚠️ L'**AppSign embarqué est un mode développement**. En production
(docs/ARCHITECTURE.md) : jetons RTC générés côté serveur (courte durée,
par salon et rôle), AppSign jamais distribué. Le backend NestJS exposera
`POST /rtc-token` et `ZegoRoomAudioService` basculera sur
`loginRoom(..., config: token)` — sans toucher l'UI.

## 5. Périmètre restant côté salon réel

- Sièges/mute/kick **autoritaires côté backend** (Web PubSub) — aujourd'hui
  l'état des sièges reste local/maquette.
- Mini-jeux du SDK (Phase 7).
