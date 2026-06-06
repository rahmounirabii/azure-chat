# Cahier des charges — Azure Chat

Spécification complète, basée fidèlement sur l'**énoncé du client**, enrichie des
**raffinements** validés en amont (Azure au lieu d'AWS ; réalité de la conformité des
paiements ; jeux intégrés via SDK et non développés ; modération obligatoire) et des
**2 captures de référence**.

---

## 1. Objet du projet

Développer **Azure Chat**, une application mobile **Flutter** pour **Android et iOS**, de
**discussion vocale en direct (salons audio) et de jeux interactifs**, accompagnée
d'un **panneau d'administration cloud** complet.

**Objectif métier :** une plateforme sociale audio gamifiée (salons, cadeaux,
classements, niveaux, agences d'hôtes) générant des revenus via la **recharge de
coins** et l'**envoi de cadeaux virtuels**.

---

## 2. Périmètre fonctionnel

### 2.1 Onboarding & authentification
- Connexion sécurisée par **numéro de téléphone (OTP)**, **Google**, **Apple**.
- Création/édition de profil (pseudo, avatar, bio, pays, genre, date de naissance pour
  contrôle d'âge).

### 2.2 Accueil & découverte (cf. captures)
- Onglets : **Explorer / Populaire**, **Hashtag**, **Suivis / Le mien**.
- **Bannières** promotionnelles en carrousel.
- **Cartes de classement** : **CP (couples)**, **Club / Room**, **Wealth / Classement**
  (top 1/2/3 avec avatars).
- **Filtres** par pays et par catégorie (Recommandé, Nouveau, Populaire).
- **Listes/grilles de salons** : couverture, nom, drapeau, badge d'agence/tag, rang
  (couronne 1/2/3), VIP, compteur de participants + pile d'avatars, **onde sonore**.

### 2.3 Salon audio (cœur de l'app)
- **8 sièges (مقاعد)** pour les intervenants + auditeurs.
- **Contrôles modérateur/hôte** : verrouiller/déverrouiller un siège, **couper le
  micro (mute)**, **expulser (kick)** un compte, inviter à monter sur scène.
- **Chat texte instantané** dans le salon.
- **Réactions emoji** pour les auditeurs.
- **Onde sonore réactive** quand une personne parle (indicateur visuel).
- **Envoi/réception de cadeaux** animés/3D (voir 2.5).
- **Lancement de mini-jeux** dans le salon (voir 2.4).
- Rôles : propriétaire/hôte, admins du salon, intervenants, auditeurs.

### 2.4 Mini-jeux interactifs
- **Intégration** de mini-jeux (ex. **Ludo, Uno**) **directement dans les salons**.
- ⚠️ **Décision (du déclaratif) :** les jeux sont **intégrés via le SDK** (« دمج » +
  usage SDK obligatoire), **non développés sur mesure**. Pas de moteur de jeu maison
  au lancement.
- ⚠️ **Modèle économique des jeux :** le déclaratif décrit les jeux comme
  **divertissement** ; il **ne mentionne pas** de mise/pari en coins. **Hors périmètre
  par défaut** : tout système de gambling (mise/gain en argent). À ne PAS ajouter sans
  accord écrit du client et analyse juridique (réglementation jeux d'argent).

### 2.5 Économie & monétisation
- **Recharge de coins** via les **systèmes de paiement officiels des stores**.
  - ⚠️ **Correction technique importante** (voir `MONETIZATION_COMPLIANCE.md`) : les
    coins sont des **biens numériques** → l'**achat in-app (IAP)** d'Apple/Google est
    **obligatoire** par défaut. « Apple Pay / Google Pay » au sens biens physiques ne
    s'applique pas. Prévoir une abstraction de paiement (IAP natif + options externes
    là où la réglementation 2026 l'autorise).
- **Cadeaux virtuels animés / 3D** envoyés dans les salons (catalogue, prix en coins,
  part reversée à l'hôte/agence).
- **Grand livre des coins** en double entrée immuable ; validation des reçus **côté
  serveur**.

### 2.6 Profils, niveaux & statuts
- **Niveau de profil (XP)** augmentant automatiquement selon le **volume de recharge**
  et la **durée d'interaction** dans les salons.
- **Comptes VIP** (paliers, ex. VIP8 vu sur les captures) avec privilèges/cosmétiques.
- **CP / Couples** : système de relation mise en avant dans les classements.
- **Wealth / Richesse** : niveau de richesse, classement dédié.

### 2.7 Social
- **Moments (لحظات)** : fil de publications courtes.
- **Messagerie / Discussions (المحادثة / رسائل)** : messages privés.
- **Activités (النشاطات)** : événements, quêtes, animations.
- **Suivre / Bloquer**, amis, agences (**وكالة** : enregistrement et gestion d'hôtes).

### 2.8 Classements (Rankings)
- Classements **CP, Club/Room, Wealth**, par pays et global, périodiques (jour/semaine).

### 2.9 Trust & Safety / Modération (obligatoire)
- Signalement, blocage, modération texte/audio/image, sanctions, **sécurité des
  mineurs**. Condition de mise en ligne sur les stores (voir `TRUST_SAFETY.md`).

### 2.10 Panneau d'administration (web, cloud)
- Gestion comptes, salons, signalements.
- Suivi des recharges, **édition des prix des cadeaux virtuels**, configuration
  dynamique (catalogue, événements, taux).
- **Rôles : Admin / Team / Client** (RBAC), journal d'audit.
- Gestion des **agences/hôtes** et des **payouts** (avec KYC/AML — voir compliance).

---

## 3. Contraintes techniques (du déclaratif + décisions)

- **Frontend obligatoire : Flutter** (Android + iOS).
- **UI/UX : design très moderne, Dark Mode**, couleurs cohérentes, expérience fluide,
  **micro-interactions** et **ondes sonores réactives** (exigences explicites).
- **Audio temps réel : SDK obligatoire** — **ZEGOCLOUD** ou **Agora** (Live Audio Room
  SDK). Recommandation : ZEGOCLOUD (Live Audio Room + mini-jeux intégrés). Voir `STACK.md`.
- **Backend : Node.js ou Python**. Recommandation : **Node.js (NestJS/TypeScript)**.
- **Hébergement : Azure** (choix du porteur ; le déclaratif disait AWS — remplacé).
- **Code propre, organisé et entièrement documenté** (exigence explicite).
- Publication réussie et passage des **revues App Store + Google Play** (exigence).

---

## 4. Hors-périmètre (sauf accord écrit ultérieur)

- Développement de moteurs de jeu maison (les jeux viennent du SDK).
- Tout mécanisme de **mise/pari en argent** sur les jeux (gambling).
- Création automatisée de comptes ou automatisation d'interactions (non pertinent ici).

---

## 5. Critères d'acceptation (du déclaratif)

- App publiée et acceptée sur **Google Play** et **App Store**.
- **Code propre, structuré, documenté.**
- Période de garantie de **14 jours** après livraison finale et publication réussie,
  pour la correction de bugs (selon politique de la plateforme de freelance).

---

## 6. Livrables attendus

1. Application Flutter (iOS + Android), code source documenté.
2. Backend Azure (services + API documentée).
3. Panneau d'administration web.
4. Documentation technique et guide de déploiement.
5. (Cette mission démarre par la **maquette UI/UX complète et navigable** — voir
   `ROADMAP.md`.)

---

## 7. Priorité de cette phase de travail

> **La priorité immédiate est l'UX/UI : produire la maquette réelle et complète de
> l'app** (tous les écrans, le design system, les composants ornés, les animations),
> avec des **données fictives**, fidèle aux 2 captures de référence. Le backend, l'audio
> temps réel et les paiements viennent **après**, par phases.
