# Qualité des données — contrôles exécutés dans PostgreSQL

**Projet :** AtlasCart BI — Pilotage décisionnel d'une boutique e-commerce marocaine  
**Base contrôlée :** `atlas_cart_bi`  
**Date de contrôle :** 10 décembre 2026  
**Script reproductible :** `database/quality_checks.sql`

Ce document distingue les résultats effectivement observés dans PostgreSQL, les valeurs manquantes acceptées par les règles métier et les décisions de modélisation. Les contrôles présentés ci-dessous ont été exécutés après l'import des cinq CSV.

## 1. Volumétrie confirmée

| Table | Lignes observées | Résultat |
|---|---:|---|
| `clients` | 500 | Conforme au CSV fourni |
| `produits` | 12 | Conforme au CSV fourni |
| `sessions` | 3 600 | Conforme au CSV fourni |
| `commandes` | 395 | Conforme au CSV fourni |
| `lignes_commandes` | 675 | Conforme au CSV fourni |
| **Total** | **5 182** | **Import complet** |

Les cinq tables sont présentes dans le schéma `public` de la base `atlas_cart_bi`.

## 2. Résultats des contrôles SQL exécutés

| Contrôle | Résultat observé | Interprétation |
|---|---:|---|
| Sessions sans client identifié | 719 | Cas anonymes/invités attendu ; les lignes sont conservées. |
| Incohérences entre `achat_effectue` et présence de `commande_id` | 0 | Toute session avec achat est associée à une commande, et inversement. |
| Panier sans consultation produit | 0 | Le funnel respecte l'ordre des étapes. |
| Checkout sans ajout panier | 0 | Le funnel respecte l'ordre des étapes. |
| Achat sans checkout | 0 | Le funnel respecte l'ordre des étapes. |
| Commandes sans session correspondante | 0 | Les 395 commandes sont reliées à une session. |
| Commandes testées pour la réconciliation monétaire | 395 | Toutes les commandes ont été testées. |
| Écarts entre total commande et revenu net des lignes + frais de livraison | 0 | Réconciliation réussie. |
| Écarts entre `montant_remise` et remises recalculées des lignes | 0 | Réconciliation des remises réussie. |
| Commandes sans ligne de détail | 0 | Chaque commande possède au moins une ligne. |
| Écarts entre prix de ligne et prix catalogue | 0 | Les 675 prix de ligne correspondent au prix catalogue contrôlé. |

### Répartition des statuts observés

| Statut | Nombre de commandes |
|---|---:|
| Livrée | 322 |
| Annulée | 11 |
| Expédiée | 39 |
| En préparation | 23 |
| **Total** | **395** |

Les 11 commandes annulées sont exclues du chiffre d'affaires et du panier moyen, conformément aux règles de gestion du sujet. Les autres statuts restent inclus dans le périmètre « non annulé » du calcul demandé, sauf règle complémentaire explicitement validée avec l'enseignante.

## 3. Valeurs NULL et leur traitement

- `sessions.client_id` est NULL pour **719 sessions sur 3 600** (environ 19,97 %). Ces sessions correspondent à des visites sans client identifié. Elles sont conservées et restent dans le dénominateur du taux de conversion global.
- `sessions.commande_id` est nullable : une session sans achat n'a pas de commande associée. Les contraintes SQL imposent la cohérence entre `achat_effectue` et la présence de `commande_id`.
- Dans les fichiers fournis, `commandes.client_id` est obligatoire et toutes les commandes sont rattachées à un client identifié. Le cas de commande invitée évoqué de manière générale dans l'énoncé n'est donc pas représenté dans les commandes de ce jeu de données.
- Les autres colonnes sont déclarées `NOT NULL` dans le modèle PostgreSQL.

Aucune ligne n'a été supprimée pour traiter ces cas. Les valeurs NULL métier sont conservées et interprétées selon leur contexte.

## 4. Audit des types temporels

Le contrôle des composantes horaires a produit les résultats suivants :

| Colonne | Total | Valeurs avec heure différente de minuit |
|---|---:|---:|
| `sessions.date_session` | 3 600 | 3 599 |
| `commandes.date_commande` | 395 | 395 |

Les deux colonnes sont donc stockées en `TIMESTAMP WITHOUT TIME ZONE`. Les convertir directement en `DATE` ferait perdre une information horaire présente dans les fichiers, presque systématiquement.

**Décision de modélisation :** conserver les horodatages sources en `TIMESTAMP WITHOUT TIME ZONE` et extraire la composante calendaire (`::date`) dans les vues ou requêtes analytiques utilisées pour les regroupements journaliers et mensuels. Cette exception à la formulation générale « dates en DATE » du sujet est intentionnelle, justifiée par la présence d'une heure dans les données sources et documentée pour validation pédagogique.

`clients.date_inscription` est en revanche stockée au type `DATE`, car elle représente une date d'inscription sans information horaire.

## 5. Contraintes PostgreSQL réellement présentes

L'interrogation de `pg_constraint` a retourné **24 contraintes** sur les cinq tables :

| Type de contrainte | Nombre | Rôle |
|---|---:|---|
| Clés primaires (`PRIMARY KEY`) | 5 | Unicité et identification des lignes. |
| Clés étrangères (`FOREIGN KEY`) | 5 | Intégrité des références entre tables. |
| Unicité (`UNIQUE`) | 1 | Une commande ne peut être associée qu'à une seule session dans `sessions.commande_id`. |
| Vérifications (`CHECK`) | 13 | Bornes de prix, coûts, montants, quantités, remises, statuts et cumul du funnel. |
| **Total** | **24** | |

Les contrôles exécutés et les contraintes de base se complètent : les requêtes rendent les résultats observables et documentables ; les contraintes empêchent l'insertion de certaines incohérences futures.

## 6. Contrôles et contraintes détaillés

- Les cinq identifiants principaux sont définis comme clés primaires.
- Les références clients, commandes et produits sont protégées par des clés étrangères.
- Les prix, coûts, montants et frais ne peuvent pas être négatifs.
- Les quantités doivent être strictement positives.
- `remise_pct` doit être comprise entre 0 et 100.
- Le statut de commande est limité aux quatre valeurs du fichier : `Livrée`, `Annulée`, `Expédiée`, `En préparation`.
- Le funnel est cumulatif : panier implique consultation produit ; checkout implique ajout panier ; achat implique checkout.
- `achat_effectue` doit être équivalent à la présence d'un `commande_id`.
- `sessions.commande_id` est une clé étrangère nullable et UNIQUE vers `commandes.commande_id`.

## 7. Réconciliation financière

Pour chaque ligne de commande :

```text
revenu_net_ligne = quantite * prix_unitaire * (1 - remise_pct / 100)
```

Les 395 commandes contrôlées vérifient :

```text
montant_total = somme(revenu_net_ligne) + frais_livraison
montant_remise = somme des remises calculées sur les lignes
```

Les deux contrôles ne présentent aucun écart, après arrondi à deux décimales. `montant_remise` ne doit donc pas être déduit une seconde fois du revenu net des lignes.

Pour le CA global, appliquer la définition du sujet : somme de `commandes.montant_total` en excluant le statut `Annulée`. Pour le revenu par catégorie, agréger le revenu net des lignes produit ; ne pas répartir les frais de livraison sans règle métier d'allocation.

## 8. Limites et écarts entre le sujet et les CSV

Les colonnes suivantes sont annoncées ou suggérées dans le dictionnaire du sujet, mais absentes des fichiers fournis : moyen de paiement, sous-catégorie produit, canal d'acquisition dans la table `clients`, colonne `commandes.session_id` et champ de revenu de ligne pré-calculé.

Traitements retenus :

- utiliser les colonnes réellement fournies ;
- relier commandes et sessions par `sessions.commande_id` ;
- calculer le revenu net d'une ligne à partir de la quantité, du prix unitaire et de la remise ;
- analyser les catégories au niveau disponible (`categorie`) ;
- ne pas inventer les moyens de paiement ni un canal d'acquisition au niveau client.

## 9. Rejouer les contrôles

Depuis la racine du dépôt :

```bash
docker compose exec -T postgres \
  psql -U atlas_admin -d atlas_cart_bi \
  -v ON_ERROR_STOP=1 \
  -f /workspace/database/quality_checks.sql
```

Le script est en lecture seule : il utilise des requêtes `SELECT` et ne modifie ni les données ni le schéma.
