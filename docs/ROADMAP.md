# Feuille de route — Azure Chat

> **UI/UX d'abord.** On construit la maquette réelle et complète (données fictives)
> avant tout backend/audio. Une étape validée (build vert + ton OK visuel) avant la
> suivante. Claude Code coche les cases.

## Phase 0 — Setup  ✅ FAIT (06/06/2026)
- [x] Vérifier/installer Flutter, confirmer versions (consigné dans `STACK.md` §6)
- [x] Créer le projet Flutter (iOS + Android + web dev), structure feature-first (cf. ARCHITECTURE)
- [x] Lint strict (very_good_analysis), RTL arabe + localisation (AR principal, EN), Dark Mode par défaut
- [x] Placer les 2 captures de référence, Git + `.gitignore`
- [x] — point d'arrêt : valider la structure et la config avant de coder l'UI —

## Phase 1 — Design system (fondation visuelle)
- [ ] Tokens (couleurs, typo Cairo/Tajawal, espacements, rayons, ombres/glow)
- [ ] ThemeData + support thème saisonnier
- [ ] **Page catalogue interne** (storybook) pour visualiser tous les composants
- [ ] Composants de base : boutons, chips, badges (RankBadge, VipBadge), OrnateFrame
- [ ] Validation visuelle par toi (à l'œil)

## Phase 2 — Maquette navigable (TOUS les écrans, données fictives)
> Périmètre exhaustif = `UX_UI_SPEC.md` section D. Suivre l'ordre G. Rien d'omis.
- [ ] Données fictives réalistes (mock repositories par feature)
- [ ] D2 Coquille + OrnateBottomNav + mini-lecteur salon (PiP)
- [ ] D1 Auth complète (langue, onboarding, téléphone/Google/Apple, OTP, profil,
      priming permissions)
- [ ] D3 **Accueil/Découverte** (onglets, bannières, RankingCards CP/Club/Wealth,
      filtres, RoomCards liste + grille, Explorer/Hashtag, Recherche)
- [ ] D4 **Salon audio** (cœur) : 8 sièges + tous états, onde sonore, chat,
      UserMiniCard, contrôles hôte/admin, EntryEffectOverlay, gestion salon, annonce,
      musique, lucky bag, PK, créer/éditer salon
- [ ] D4 **GiftDrawer** (onglets, combo, destinataire, **lucky + probabilités**) +
      GiftAnimationOverlay
- [ ] D4 Mini-jeu (écran d'intégration maquette)
- [ ] D5 Économie : Portefeuille (Coins/Diamants), Recharge, **Boutique** (frames,
      effets, véhicules, bulles, thèmes, ID spéciaux, plaques), Mon sac
- [ ] D6 Profil (mien + autre), Édition, **Centre niveaux** (richesse/charme), **VIP**,
      **CP/relation**, Noblesse (option), Fans/Suivis/Visiteurs, Médailles
- [ ] D7 Moments (fil, création, détail)
- [ ] D8 Messages (conversations, chat, interactions, système, notifications)
- [ ] D9 Activités (événements, **check-in**, quêtes, **roue**)
- [ ] D10 Classements (CP/Richesse/Charme/Salons/Donateurs/Receveurs/Stars/Agences)
- [ ] D11 Agences (وكالة) + Clubs (نادي)
- [ ] D12 Paramètres complets + **tous les états globaux** (skeleton/vide/erreur/
      offline/maintenance/permission)

## Phase 3 — Polish & feel
- [ ] Micro-interactions (montée sur scène, envoi de cadeau qui « claque », level-up)
- [ ] Onde sonore réactive (mock animé)
- [ ] Transitions RTL cohérentes, haptique, sons d'interface
- [ ] Golden tests sur composants clés
- [ ] **Revue complète à l'œil sur device réel** (toi)

> 🎉 Fin de Phase 3 = **maquette réelle complète et démontrable** de toute l'app.

## Phase 4 — Câblage : Auth réelle
- [ ] Entra External ID (téléphone/Google/Apple), remplace l'auth mock

## Phase 5 — Salons audio réels
- [ ] Intégration SDK (ZEGOCLOUD/Agora), tokens RTC côté serveur, sièges/mute/kick
      pilotés par le backend, présence temps réel

## Phase 6 — Économie & conformité
- [ ] Coins, grand livre serveur, **IAP + validation reçus serveur**, catalogue de
      cadeaux, envoi/réception ; traiter la conformité stores sérieusement

## Phase 7 — Mini-jeux (intégration SDK)
- [ ] Brancher les jeux du SDK dans les salons (pas de moteur maison)

## Phase 8 — Social réel
- [ ] Moments, messages, classements, agences sur APIs backend

## Phase 9 — Trust & Safety
- [ ] Modération texte/audio/image, signalements, sanctions, sécurité mineurs

## Phase 10 — Panneau admin (web)
- [ ] Next.js : comptes, salons, signalements, recharges, prix cadeaux, agences/payouts,
      RBAC Admin/Team/Client

## Phase 11 — Payouts & agences
- [ ] KYC/AML, flux de retrait, fiscalité

## Phase 12 — Publication
- [ ] Conformité paiement + modération + confidentialité, fiches stores, revues
      App Store + Google Play

---

### Où on en est (mis à jour chaque fin de session)
- **06/06/2026 — Phase 0 terminée.** Projet Flutter créé (feature-first), lint strict
  à zéro, localisation AR (template) + EN, Dark Mode forcé, smoke test RTL/dark vert,
  **APK debug construit** (`build/app/outputs/flutter-apk/app-debug.apk`). Versions
  consignées dans `STACK.md` §6 (+ incidents SDK locaux résolus, documentés là-bas).
- iOS : non buildable sur cette machine (Linux) — prévu via Mac/CI en phase
  publication ; le code reste 100 % compatible.
- **Prochaine action : validation visuelle humaine** (installer l'APK, vérifier fond
  nuit + texte arabe RTL), puis **Phase 1 — design system** (tokens, ThemeData,
  catalogue de composants).
