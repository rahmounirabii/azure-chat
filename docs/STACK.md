# Stack technique — choix justifiés

Le projet impose Flutter et un SDK audio (ZEGOCLOUD/Agora). Le reste est choisi pour
maximiser la **qualité UI/UX**, la **vélocité** et la **maintenabilité**. Comme la
priorité est la maquette UI, le détail est surtout côté frontend.

---

## 1. Frontend — Flutter (priorité)

| Domaine | Choix | Pourquoi |
|---|---|---|
| Framework | **Flutter (stable)** (package: `azure_chat`) | Imposé ; parfait pour une UI ornée, animée, identique iOS/Android. |
| Langage | **Dart 3** (null-safety) | — |
| State management | **Riverpod** (v2) | Moderne, testable, sans BuildContext, idéal pour une grosse app modulaire. Alternative : Bloc. |
| Navigation | **go_router** | Officiel, déclaratif, deep-linking, gère bien les flux complexes (salon, profil, modales). |
| Localisation / RTL | **flutter_localizations + intl** | **Arabe en langue principale, RTL natif** — critère central de cette app. Prévoir l'anglais en secondaire. |
| Thème / Design system | **ThemeData centralisé + design tokens** | Dark Mode imposé ; tokens de couleur/typo/espacement réutilisables. |
| Animations / micro-interactions | **flutter_animate** | Micro-interactions fluides exigées ; déclaratif et puissant. |
| Cadeaux animés / éléments riches | **Rive** (interactif) + **Lottie** (animations légères) | Cadeaux 3D/animés, décors, ondes — Rive pour l'interactif, Lottie pour les assets After Effects. |
| Visualiseur d'onde sonore | widget custom (CustomPainter) | Barres réactives au volume (exigence explicite). |
| Images / cache | **cached_network_image** | Couvertures de salons, avatars. |
| Polices arabes | **Cairo** / **Tajawal** (ou similaire) | Esthétique arabe soignée, lisible en Dark Mode. |
| Données fictives (phase mock) | **repository pattern + sources mock** | Construire toute l'UI avec des données factices, brancher le réel ensuite sans réécrire l'UI. |
| Tests | **flutter_test** + golden tests | Tests de widgets + tests visuels (golden) pour verrouiller le design. |
| Qualité | **very_good_analysis** (lint strict) | Code propre exigé. |

### Pourquoi le « repository pattern + mock » est central ici
La priorité est la maquette. On définit des **interfaces de repository**
(`RoomRepository`, `GiftRepository`, …) avec une **implémentation mock** (données en
dur). Toute l'UI se construit dessus. Plus tard, on ajoute l'implémentation réelle
(API/SDK) **sans toucher à l'UI**. C'est ce qui permet de livrer une maquette complète
et navigable très vite, puis de la « câbler ».

---

## 2. Audio temps réel (phase ultérieure)

- **ZEGOCLOUD** recommandé en primaire : **Live Audio Room SDK** + offre de
  **mini-jeux intégrés** (colle au besoin Ludo/Uno sans dev maison).
- **Agora** en alternative équivalente (Live Audio Room). Agora tourne sur
  infrastructure Azure — cohérent avec le cloud choisi.
- **Tokens RTC générés côté serveur**, jamais l'App Certificate sur le client.

---

## 3. Backend (phases ultérieures) — Azure

- **Langage/Framework : Node.js + NestJS (TypeScript)** — structuré, typé, excellent
  pour le temps réel (WebSocket), gros écosystème. (Python/FastAPI possible.)
- **Hébergement : Azure** — Container Apps ou AKS, Azure SQL (grand livre des coins),
  Cosmos DB (messages/feed), Azure Cache for Redis (présence/sièges), Web PubSub
  (état temps réel), Blob Storage + Front Door (assets/CDN), Functions (validation
  reçus), Entra External ID (auth), Key Vault, App Insights, AI Content Safety/Speech
  (modération). Détail complet : voir `ARCHITECTURE.md`.

---

## 4. Panneau d'administration (phase ultérieure)

- **Next.js (React) + TypeScript**, hébergé sur Azure (Static Web Apps / App Service),
  consommant les mêmes APIs. RBAC Admin/Team/Client.

---

## 5. Outils transverses

- **CI/CD** : GitHub Actions (build Flutter iOS/Android, lint, tests).
- **Gestion d'état des secrets** : jamais de clé en dur ; `.env` ignoré + Key Vault côté
  backend.
- **Suivi** : Application Insights / Crashlytics (à décider) pour le crash reporting.

---

## 6. Versions

> Confirmées en Phase 0 (06/06/2026). Source de vérité au quotidien : `pubspec.lock`.

### Environnement

| Outil | Version |
|---|---|
| Flutter | **3.44.1** (stable) — `~/flutter` |
| Dart | 3.12.1 |
| Android SDK | platform **36** + build-tools **36.0.0** — `~/android-sdk` |
| Java | OpenJDK 17 |
| Gradle / AGP / Kotlin | 9.1.0 / 9.0.1 / 2.3.20 (template Flutter) |
| iOS | ❌ non buildable sur cette machine (Linux) — code 100 % compatible, build via Mac/CI plus tard |

### Packages (résolus dans `pubspec.lock`)

| Package | Version | Rôle |
|---|---|---|
| flutter_riverpod | 3.3.1 | State management (v3 actuelle, et non v2 initialement pressentie) |
| riverpod_annotation / riverpod_generator | 4.0.2 / 4.0.4-dev.1 | Providers générés |
| go_router | 17.3.0 | Navigation |
| intl (+ flutter_localizations) | 0.20.2 | AR principal / EN, RTL |
| flutter_animate | 4.5.2 | Micro-interactions |
| rive (+ rive_native) | 0.14.8 (0.1.8) | Animations interactives (cadeaux) |
| lottie | 3.3.3 | Animations AE |
| shimmer | 3.0.0 | Skeletons |
| cached_network_image | 3.4.1 | Avatars/couvertures |
| flutter_svg | 2.3.0 | SVG (drapeaux, ornements) |
| google_fonts | 8.1.0 | Cairo/Tajawal |
| freezed / freezed_annotation | 3.2.6-dev.1 / 3.1.0 | Modèles immuables |
| json_serializable / json_annotation | 6.14.0 / 4.12.0 | Sérialisation JSON |
| build_runner | 2.15.0 | Codegen |
| very_good_analysis | 10.2.0 | Lint strict |

> Note : freezed et riverpod_generator sont en pré-version « -dev » — seules
> combinaisons compatibles entre elles et avec json_serializable 6.14 (même
> version majeure d'`analyzer`). Outils de codegen uniquement, rien d'embarqué
> dans l'app. À repasser en stable dès publication.

### Particularités machine consignées (Phase 0)

- Le SDK Flutter local contenait des **fichiers fantômes** d'une ancienne version
  (mise à jour en place) qui cassaient `flutter create` et le build Gradle.
  Corrigé par `git clean -fd packages/flutter_tools/gradle/` + rebuild de l'outillage.
- `~/flutter/bin` ajouté au PATH via `~/.zshrc` et `~/.zshenv` (requis aussi par le
  setup Gradle de `rive_native`, qui invoque `dart` via `sh`).
