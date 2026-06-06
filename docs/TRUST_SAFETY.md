# Trust & Safety / Modération

Une app de **vocal live** attire forcément des abus. Apple et Google le vérifient :
sans modération crédible, l'app est **refusée ou retirée**. Obligatoire, pas optionnel.

## Modération de contenu
- **Texte** (chat, pseudos, bios, noms de salons) : filtrage temps réel
  (**Azure AI Content Safety**).
- **Audio** : échantillonnage/transcription (**Azure AI Speech**) → analyse texte ;
  signalement humain pour le reste.
- **Images** (avatars, couvertures, moments) : Content Safety (vision).

## Outils utilisateurs (visibles et rapides)
- **Signaler**, **bloquer**, quitter un salon.

## Sanctions (journalisées)
- Mute, kick, ban temporaire/définitif (`ModerationAction`).
- Auto-mute possible sur score de toxicité élevé, puis revue humaine.

## Sécurité des mineurs (tolérance zéro)
- Règles stores **durcies 2025–2026** sur les mineurs et le contenu restreint.
- **Vérification d'âge**, blocage des mineurs sur les fonctionnalités sensibles,
  signalement prioritaire, conformité protection de l'enfance.

## Côté maquette (phase actuelle)
- Prévoir dès l'UI : bouton **Signaler**, **Bloquer**, écran de confirmation, et la
  **file de modération** côté admin (maquette). L'intégration des services de
  modération vient en phase backend, mais l'UX doit déjà exister.

## Panneau admin
- File de signalements, historique des sanctions, recherche d'utilisateur/salon,
  application de sanctions, audit log.
