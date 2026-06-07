# Payouts & Agences — blueprint (Phase 10)

> Le chemin **diamants → argent réel** : c'est le salaire des hôtes et
> le moteur de l'écosystème (sans hôtes pros, salons vides). Modèle
> calqué sur le standard MENA (Yalla/Bigo) : les hôtes appartiennent à
> des **agences (وكالات)** qui recrutent, encadrent et encaissent.

## 1. Le modèle

```
Utilisateur ──achète──▶ coins ──cadeau──▶ hôte reçoit des DIAMANTS (50 %)
                                              │
                              demande de retrait (app)
                                              │
            agence/admin valide ──▶ virement à l'AGENCE ──▶ paie l'hôte
                                    (commission agence ~5-20 %)
```

- **Barème** : configurable serveur (`DIAMOND_USD_CENTS_PER_1000`,
  défaut **500** = 5 USD / 1000 diamants — ordre de grandeur Bigo).
  Le client ne calcule jamais : le montant est figé par le serveur au
  moment de la demande.
- **Minimum de retrait** : 10 000 diamants (≈ 50 USD) — évite les
  micro-virements coûteux.
- **KYC obligatoire** (légal, AML) : un hôte ne peut demander un
  retrait que si son identité est vérifiée (`kyc_verified`, posé par
  l'admin après contrôle des documents — process humain).

## 2. Cycle de vie d'une demande de retrait

```
pending ──approve──▶ approved ──paid──▶ paid   (terminal)
   │
   └──reject──▶ rejected (terminal, DIAMANTS REMBOURSÉS au ledger)
```

- À la **demande** : débit conditionnel des diamants au ledger
  (`withdraw_request`, SERIALIZABLE — refuse si solde insuffisant).
  Les diamants sortent du solde immédiatement : pas de double demande
  sur le même solde.
- Au **rejet** : crédit de remboursement (`withdraw_refund`, lié par
  ref_id). Le ledger reste la seule vérité, append-only.
- Au **paiement** : statut seulement — le virement réel est **hors
  système** (processeur de paiement : bloquant externe, voir §6).
- Tout changement d'état est journalisé (qui, quand, note).

## 3. Données

- `agencies` : id, nom, badge (emoji/asset), propriétaire,
  `commission_pct`, statut (active/suspended).
- `agency_hosts` : (agency_id, user_id), `kyc_verified`, statut, date.
- `withdrawals` : id, hôte, agence, diamants, `amount_usd_cents`
  (figé serveur), statut, note, horodatages, décideur.

## 4. API

| Endpoint | Garde | Rôle |
|---|---|---|
| `GET /agency/me` | Bearer | mon statut hôte (agence, KYC, diamants, barème, minimum) |
| `POST /agency/withdrawals` | Bearer | demander un retrait `{diamonds}` |
| `GET /agency/withdrawals` | Bearer | mes demandes + statuts |
| `POST /agency/admin/agencies` | admin | créer une agence |
| `POST /agency/admin/agencies/:id/hosts` | admin | rattacher un hôte (+ KYC) |
| `GET /agency/admin/withdrawals?status=` | admin | file des demandes |
| `POST /agency/admin/withdrawals/:id/decision` | admin | approve / reject / paid |

Les endpoints admin sont le **contrat du futur panneau** (dernière
phase) — mêmes règles que sanctions/reports.

## 5. Anti-fraude (règles serveur)

- Valeur 100 % serveur (barème, montants) — jamais du client.
- KYC requis avant toute demande ; un hôte = une agence.
- Diamants débités à la demande (pas de double dépense).
- Piste d'audit complète : ledger (`withdraw_request/refund`) croisé
  avec `withdrawals` par ref_id `wd:<id>`.
- À venir avec l'analytics : détection de circuits de cadeaux
  auto-alimentés (A recharge → cadeau à B → retrait B → resplit).

## 6. Bloquants externes (décisions business client)

1. **Entité légale** qui verse l'argent + pays d'opération.
2. **Processeur de virement** (Wise/Payoneer/virement bancaire local…).
3. Procédure **KYC** opérée (prestataire type Onfido/Sumsub, ou manuel
   au début).
4. Fiscalité par pays (retenues éventuelles).

Tant que 1-2 ne sont pas tranchés, le statut `paid` est posé
manuellement par l'admin après virement hors-système — le produit est
complet, le dernier kilomètre est administratif.

## 7. UI (app)

- Portefeuille → **سحب** : panneau de retrait (solde diamants, barème
  affiché, minimum, saisie, confirmation **avec clic obligatoire** —
  règle UX client), liste de mes demandes avec statuts
  (قيد المراجعة / مقبول / مدفوع / مرفوض + remboursement).
- Non-hôte : le panneau explique comment rejoindre une agence
  (`withdrawNote` actuel).
- Espace agence complet (liste d'hôtes, perfs) : panneau admin
  (dernière phase) + écran agence app en phase ultérieure.
