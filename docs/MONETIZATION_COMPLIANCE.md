# Monétisation & conformité des stores

> ⚠️ Point le plus risqué du projet : c'est ici que les apps de ce type se font
> **refuser/suspendre**. Règles 2024–2026 mouvantes — **reconfirmer à la date du build**.

## La règle de base
- **Coins et cadeaux virtuels = biens numériques** → **achat in-app (IAP)** d'Apple et
  Google **obligatoire par défaut**, avec commission (15–30 % selon cas).
- ⚠️ « Apple Pay / Google Pay » du déclaratif est un malentendu : Apple Pay sert aux
  **biens physiques** ; pour les coins, c'est l'**In-App Purchase**. Google : Google
  Play Billing requis (**Billing Library v7+**).

## Ce qui a changé (opportunités, à manier avec prudence, régional)
- **App Store US** : liens de paiement **externes** désormais autorisés même pour les
  biens numériques (suite à Epic v. Apple) ; commission Apple sur l'externe **suspendue
  par décision de justice** (situation susceptible d'évoluer).
- **UE (DMA)** : facturation alternative / liens externes ; IAP à taux réduit (~17 %).
- **Google « Own Billing »** (annoncé 2026) : propre facturation ou redirection web ;
  frais ~20 % (nouvelles installs) / ~10 % (récurrent), +5 % avec Play Billing ;
  déploiement régional progressif.

## Stratégie recommandée
- **Abstraction de paiement** côté backend : (a) **IAP natif** partout (chemin sûr),
  (b) **checkout externe** là où autorisé pour réduire les commissions. Ne pas tout
  miser sur l'externe (régional + mouvant). Couches type RevenueCat possibles.
- **Validation des reçus côté serveur** avant tout crédit de coins (anti-fraude).
- **Grand livre des coins en double entrée immuable** ; solde = somme des entrées.

## Cadeaux/récompenses aléatoires
- Si « lucky box » / aléatoire : **divulgation obligatoire des probabilités**, au moment
  de l'achat (exigée par les deux stores).

## Payouts des hôtes / agences = zone réglementée
- Reconversion de cadeaux en argent réel → **KYC** (identité), **AML** (anti-
  blanchiment), fiscalité, possible statut de transfert de fonds selon pays.
- À cadrer **juridiquement avant lancement** ; prévoir partenaire de paiement + flux KYC.

## Sources
- Apple/Google policy 2026 (appsonair) ; external payments (solidgate, RevenueCat) ;
  Apple alternative fees / Epic ruling (neonpay) ; IAP virtual currency (funnelfox).
  (Détails dans `SOURCES.md`.)
