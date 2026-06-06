# Azure Chat — Application de salons audio sociaux + mini-jeux

App mobile **Flutter** (Android + iOS) de **salons vocaux sociaux** avec mini-jeux,
cadeaux animés, classements, profils à niveaux et économie de coins — dans l'esprit
visuel des grandes apps audio arabes (style Yalla / Soula), très orné, **Dark Mode**,
**RTL arabe**.

> 🎯 **Priorité absolue de ce projet : l'UX/UI.** La première mission est de produire
> une **maquette réelle, complète et navigable** de toute l'app (tous les écrans, le
> design system, les composants ornés, les animations) avec des **données fictives** —
> AVANT tout backend ou audio temps réel. On construit la coquille visuelle parfaite,
> puis on branche les services.

> ⚙️ Cette session Claude Code **n'utilise pas de MCP**. C'est du développement
> d'application classique : Claude Code écrit le code Flutter, compile, teste, itère.

## Références visuelles fournies

Le client a joint **2 captures d'écran** d'apps de référence (à placer dans
`design/references/` — voir le README de ce dossier). Elles définissent l'esthétique
cible : cartes de salon ornées avec cadres dorés/argentés/joaillerie, badges de rang
(👑 1/2/3), classements CP (couples) / Club / Wealth, filtres par pays, barres d'onde
sonore, thème saisonnier (Ramadan), badges VIP. **Claude Code doit s'en inspirer
fidèlement** pour le style.

## Démarrage

1. Place les 2 captures dans `design/references/` (voir le README là-bas).
2. Installe Flutter (voir `docs/STACK.md`).
3. Ouvre Claude Code **dans ce dossier** : `claude`
4. Colle le contenu de `INITIAL_PROMPT.md` comme **premier message**, et joins les 2
   captures à ce message.
5. Laisse Claude Code faire la **Phase 0 puis la Phase 1 (design system)**, une étape
   à la fois, validée par toi.

## Carte des fichiers

```
.
├── README.md                       ← tu es ici
├── INITIAL_PROMPT.md               ← 1er message à coller dans Claude Code (+ captures)
├── CLAUDE.md                       ← instructions permanentes (UI-first, sans MCP)
├── design/
│   └── references/README.md        ← où placer les 2 captures + description
└── docs/
    ├── CAHIER_DES_CHARGES.md       ← spécification complète (énoncé client + raffinements)
    ├── STACK.md                    ← choix technique justifié (Flutter + Azure)
    ├── UX_UI_SPEC.md               ← design system + inventaire écran par écran
    ├── ARCHITECTURE.md             ← architecture de l'app Flutter + backend (résumé)
    ├── DATA_MODEL.md               ← modèles de données (pour mock + plus tard)
    ├── MONETIZATION_COMPLIANCE.md  ← coins, cadeaux, conformité stores 2026
    ├── TRUST_SAFETY.md             ← modération (obligatoire pour les stores)
    ├── ROADMAP.md                  ← feuille de route par phases (UI d'abord)
    ├── SESSION_RESUME.md           ← prompt court de reprise
    └── SOURCES.md                  ← sources de recherche
```

## Règle d'or

**UI/UX d'abord, données fictives, une étape validée avant la suivante.** Le
différenciateur de cette app, c'est la sensation et la beauté de l'interface — c'est
exactement ce qu'un humain doit juger à l'œil, écran par écran.
