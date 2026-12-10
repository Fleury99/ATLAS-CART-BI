# Mission 2 — Méthodologie de construction des indicateurs

## 1. Périmètre et principes de calcul

Le projet couvre les années 2024 et 2025. Les montants sont en MAD.

La règle officielle du sujet est appliquée :
- une commande dont `statut_commande = 'Annulée'` est exclue du chiffre d'affaires et du panier moyen ;
- les sessions sont l'unité de mesure du funnel ;
- les étapes du funnel sont cumulatives ;
- les cohortes sont définies par le mois de première commande valide.

Les colonnes `date_commande` et `date_session` restent des `TIMESTAMP WITHOUT TIME ZONE` dans les tables sources. Les requêtes utilisent `DATE_TRUNC` pour regrouper par mois, sans modifier les données.

## 2. Définitions des indicateurs

| Indicateur | Définition SQL / formule | Source |
|---|---|---|
| Chiffre d'affaires | Somme de `commandes.montant_total` pour les commandes non annulées | `commandes` |
| Commandes valides | Nombre de commandes dont le statut est différent de `Annulée` | `commandes` |
| Clients acheteurs identifiés | Nombre de `client_id` distincts parmi les commandes non annulées | `commandes` |
| Panier moyen | CA / nombre de commandes non annulées | `commandes` |
| Conversion globale | Sessions avec `achat_effectue = TRUE` / total des sessions | `sessions` |
| Conversion entre étapes | Sessions ayant atteint l'étape suivante / sessions ayant atteint l'étape précédente | `sessions` |
| CA mensuel | Somme du montant total des commandes non annulées, groupée par mois de commande | `commandes` |
| CA par canal | Somme du montant total des commandes non annulées, groupée par `canal_acquisition` | `commandes` |
| CA par appareil | Somme du montant total des commandes non annulées, groupée par `device` | `commandes` |
| Revenu net par catégorie | Somme de quantité × prix unitaire de ligne × (1 − remise % / 100) | `lignes_commandes`, `commandes`, `produits` |
| Rétention M+n | Clients d'une cohorte ayant au moins une commande valide au mois exact M+n / taille initiale de la cohorte | `commandes` |
| Variation absolue | CA 2025 du mois − CA 2024 du même mois | `commandes` |
| Variation en % | (CA 2025 − CA 2024) / CA 2024 × 100 | `commandes` |
| Taux d'annulation | Commandes annulées / toutes les commandes × 100 | `commandes` |
| Marge brute estimée produits | Revenu net produits − coût des produits vendus | Lignes, commandes, produits |

## 3. Point de vigilance : grain des tables et doubles comptages

`commandes` est au grain une ligne par commande. `lignes_commandes` est au grain une ligne par produit dans une commande.

Une jointure entre ces deux tables répète une commande autant de fois qu'elle contient de lignes. Par conséquent :
- pour le CA global, mensuel, par canal ou par appareil, agréger `commandes.montant_total` avant toute jointure avec les lignes ;
- pour le revenu par catégorie ou la marge brute produit, calculer au grain des lignes de commande ;
- ne jamais sommer `commandes.montant_total` après une jointure directe avec `lignes_commandes` sans déduplication explicite.

## 4. Périmètres distincts : CA global et revenu par catégorie

Le sujet définit le CA comme la somme du `montant_total` des commandes non annulées. Ce montant inclut les frais de livraison.

Le revenu par catégorie est calculé au niveau des lignes de produits, après remise, et n'inclut pas les frais de livraison. Aucune règle ne permet d'affecter les frais de livraison aux catégories : ils ne sont donc pas répartis arbitrairement.

Le revenu net des lignes validées se réconcilie avec le CA global moins les frais de livraison des commandes valides.

## 5. Funnel : pourquoi les commandes annulées ne sont pas retirées

Le funnel est un indicateur du comportement de navigation. Une session ayant atteint `achat_effectue = TRUE` a atteint l'étape achat dans le parcours, même si la commande correspondante a été annulée ensuite.

Par conséquent :
- le funnel compte les sessions dont `achat_effectue = TRUE` ;
- le CA et le panier moyen excluent les commandes annulées.

Il s'agit de deux questions métier différentes et de deux périmètres assumés.

## 6. Cohortes : définition et censure à droite

La cohorte d'un client correspond au mois de sa première commande valide.

Un client est considéré actif en M+1, M+2 ou M+3 s'il effectue au moins une commande valide pendant le mois exact correspondant.

Le jeu de données s'arrête en décembre 2025. Pour une cohorte récente, certains mois futurs ne sont pas observables. Ces cellules doivent être `NULL` / « non disponible » et non `0 %`. Un zéro signifie qu'une période a été observée sans retour ; NULL signifie que la période n'est pas couverte par les données.

## 7. Indicateur complémentaire : marge brute estimée

Le coût unitaire du produit permet une estimation de marge brute au niveau des lignes :

- revenu net ligne = quantité × prix unitaire de ligne × (1 − remise_pct / 100) ;
- coût des produits = quantité × coût unitaire catalogue ;
- marge brute estimée = revenu net ligne − coût des produits.

Cette mesure exclut les commandes annulées. Elle n'est pas un bénéfice net : les données ne décrivent pas les frais d'exploitation, marketing, fiscalité, retours ou autres charges. Les frais de livraison ne sont pas incorporés dans cette marge produit.

## 8. Validation des dimensions d'acquisition

Les 395 sessions qui portent un `commande_id` ont été rapprochées de leurs commandes. Pour ces 395 paires, les valeurs de `client_id`, `canal_acquisition` et `device` concordent entre `sessions` et `commandes`.

Pour les analyses du CA par canal et appareil, la table `commandes` constitue donc la source au grain commande. Pour le funnel, la table `sessions` reste la source de référence.
