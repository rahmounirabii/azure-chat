# Références visuelles — esthétique cible

Deux captures d'apps de référence (style Yalla/Soula). **Toute décision visuelle
s'aligne sur elles.**

## `Screenshot20260530-074401.jpeg` — Accueil, thème saisonnier (vert + or, Ramadan/Aïd)

- L'habillage saisonnier teinte **tout** l'écran : header, bottom nav, fonds.
- Bannière promo en or massif (gradients + pièces + glow).
- Rangée de cartes classement : CP (magenta), Club/نادي, Trier/الترتيب — top 3 incrusté.
- Liste de salons : couverture ornée côté droit (RTL), tags (TAG/MAX/Week Top),
  drapeaux, pile d'avatars + compteur, indicateur d'activité animé.
- Bottom nav ornée : icônes 3D dorées/colorées, pas du Material plat.

## `Screenshot20260530-074349.jpeg` — Accueil, thème bleu nuit « royal », vue grille

- Dark Mode **bleu nuit profond** (pas noir pur) — base de notre `bg/900`.
- Cartes Wealth/CP/Room : couronne 3D dorée, gemmes, podiums très travaillés.
- Filtres pays en chips (état actif bleu vif).
- Grille de salons 2 colonnes : **cadre orné différent selon le prestige**
  (joaillerie bleue, or massif + couronne rang 1, VIP violet, simple) — la
  hiérarchie bronze→argent→or→joaillerie est le produit.
- Sur les cartes : badge agence (وكالة), ID du salon, compteur, avatars, onde sonore.

## Décisions design qui en découlent

1. `OrnateFrame` paramétré par **tier** = composant central, utilisé partout.
2. Fond bleu nuit + accents **or/ambre** ; couleurs joaillerie par domaine
   (CP magenta, Wealth cyan/or, VIP violet).
3. Rien de plat : gradients, glow, reliefs sur le premium.
4. RTL strict (couvertures à droite, navigation inversée).
5. Densité vivante : avatars, badges, drapeaux, compteurs réalistes en mock.
6. Thème saisonnier = re-skin complet, prévu au niveau des design tokens.
