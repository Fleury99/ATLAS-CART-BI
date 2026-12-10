# Dictionnaire des données — fichiers CSV réels

Les noms et colonnes ci-dessous proviennent des cinq CSV effectivement fournis et du schéma PostgreSQL créé dans `database/init/10_schema_and_import.sql`. Les fichiers sont encodés en UTF-8 avec BOM, utilisent le point-virgule comme séparateur et possèdent une ligne d'en-tête.

**Convention :** PK = clé primaire ; FK = clé étrangère ; NULL autorisé = champ facultatif dans le schéma.

## `clients.csv` — 500 lignes, 7 colonnes

| Colonne | Type PostgreSQL | Nullabilité | Rôle et description |
|---|---|---|---|
| `client_id` | VARCHAR(10) | NOT NULL | PK, identifiant client. |
| `prenom` | TEXT | NOT NULL | Prénom. |
| `nom` | TEXT | NOT NULL | Nom. |
| `ville` | TEXT | NOT NULL | Ville du client. |
| `region` | TEXT | NOT NULL | Région du client. |
| `date_inscription` | DATE | NOT NULL | Date d'inscription, sans composante horaire. |
| `segment_client` | TEXT | NOT NULL | Segment client. |

## `produits.csv` — 12 lignes, 5 colonnes

| Colonne | Type PostgreSQL | Nullabilité | Rôle et description |
|---|---|---|---|
| `produit_id` | VARCHAR(10) | NOT NULL | PK, identifiant produit. |
| `nom_produit` | TEXT | NOT NULL | Nom du produit. |
| `categorie` | TEXT | NOT NULL | Catégorie du produit. |
| `prix_unitaire` | NUMERIC(12,2) | NOT NULL | Prix catalogue ; contrainte CHECK >= 0. |
| `cout_unitaire` | NUMERIC(12,2) | NOT NULL | Coût unitaire ; contrainte CHECK >= 0. |

## `sessions.csv` — 3 600 lignes, 10 colonnes

| Colonne | Type PostgreSQL | Nullabilité | Rôle et description |
|---|---|---|---|
| `session_id` | VARCHAR(10) | NOT NULL | PK, identifiant de session/visite. |
| `client_id` | VARCHAR(10) | NULL autorisé | FK vers `clients.client_id` ; NULL pour une session sans client identifié. |
| `date_session` | TIMESTAMP WITHOUT TIME ZONE | NOT NULL | Horodatage de la session. 3 599 lignes sur 3 600 contiennent une heure différente de minuit. |
| `canal_acquisition` | TEXT | NOT NULL | Canal d'acquisition observé pour la session. |
| `device` | TEXT | NOT NULL | Appareil utilisé. |
| `page_produit_vue` | BOOLEAN | NOT NULL | Le visiteur a consulté une page produit. |
| `ajout_panier` | BOOLEAN | NOT NULL | Le visiteur a ajouté au panier. |
| `debut_checkout` | BOOLEAN | NOT NULL | Le visiteur a commencé le checkout. |
| `achat_effectue` | BOOLEAN | NOT NULL | La session a atteint l'étape achat. |
| `commande_id` | VARCHAR(10) | NULL autorisé | FK vers `commandes.commande_id`, avec contrainte UNIQUE ; commande associée à la session si achat. |

## `commandes.csv` — 395 lignes, 9 colonnes

| Colonne | Type PostgreSQL | Nullabilité | Rôle et description |
|---|---|---|---|
| `commande_id` | VARCHAR(10) | NOT NULL | PK, identifiant de commande. |
| `client_id` | VARCHAR(10) | NOT NULL | FK vers `clients.client_id` ; toutes les commandes fournies ont un client identifié. |
| `date_commande` | TIMESTAMP WITHOUT TIME ZONE | NOT NULL | Horodatage de commande ; les 395 lignes contiennent une heure différente de minuit. |
| `statut_commande` | TEXT | NOT NULL | Statut parmi `Livrée`, `Annulée`, `Expédiée`, `En préparation`. |
| `canal_acquisition` | TEXT | NOT NULL | Canal associé à la commande. |
| `device` | TEXT | NOT NULL | Appareil associé à la commande. |
| `montant_remise` | NUMERIC(12,2) | NOT NULL | Montant total des remises de la commande ; réconcilié avec les remises des lignes. |
| `frais_livraison` | NUMERIC(12,2) | NOT NULL | Frais de livraison. |
| `montant_total` | NUMERIC(12,2) | NOT NULL | Montant total après remises, frais de livraison inclus. |

## `lignes_commandes.csv` — 675 lignes, 6 colonnes

| Colonne | Type PostgreSQL | Nullabilité | Rôle et description |
|---|---|---|---|
| `ligne_id` | VARCHAR(10) | NOT NULL | PK, identifiant de ligne. |
| `commande_id` | VARCHAR(10) | NOT NULL | FK vers `commandes.commande_id`. |
| `produit_id` | VARCHAR(10) | NOT NULL | FK vers `produits.produit_id`. |
| `quantite` | INTEGER | NOT NULL | Quantité commandée ; contrainte CHECK > 0. |
| `prix_unitaire` | NUMERIC(12,2) | NOT NULL | Prix unitaire enregistré sur la ligne ; contrainte CHECK >= 0. |
| `remise_pct` | NUMERIC(5,2) | NOT NULL | Pourcentage de remise ; contrainte CHECK entre 0 et 100. |

## Décision concernant les champs temporels

Le sujet indique de typer les dates en `DATE`. Dans les CSV, `date_session` et `date_commande` contiennent cependant une composante horaire : 3 599 sessions sur 3 600 et les 395 commandes ont une heure différente de minuit. Ces colonnes sont donc conservées en `TIMESTAMP WITHOUT TIME ZONE` pour ne pas perdre l'information source. Les analyses journalières et mensuelles utiliseront une conversion dérivée (`date_session::date` ou `date_commande::date`) dans les vues ou requêtes analytiques. `date_inscription` reste au type `DATE`.

## Différences avec le dictionnaire du sujet PDF

Le dictionnaire pédagogique emploie des noms génériques ou indique des champs qui ne sont pas présents dans les CSV livrés. L'implémentation s'appuie sur les colonnes réellement fournies.

| Mention du PDF | Constat dans les CSV | Traitement retenu |
|---|---|---|
| `customer_id` | `client_id` | Utiliser `client_id`. |
| `product_id` | `produit_id` | Utiliser `produit_id`. |
| `order_id` | `commande_id` | Utiliser `commande_id`. |
| `order_item_id` | `ligne_id` | Utiliser `ligne_id`. |
| `commandes.session_id` | Colonne absente de `commandes.csv` | Utiliser `sessions.commande_id`. |
| Canal d'acquisition dans `clients.csv` | Colonne absente ; présent dans sessions et commandes | Analyser le canal depuis sessions ou commandes selon la mesure. |
| Moyen de paiement | Absent de `commandes.csv` | Ne pas inventer cet indicateur. |
| Sous-catégorie produit | Absente de `produits.csv` | Analyser au niveau `categorie`. |
| Revenu de ligne | Colonne absente de `lignes_commandes.csv` | Calculer à partir de quantité, prix et remise. |

Ces absences sont des limites du jeu de données fourni ; elles ne doivent pas être compensées par des valeurs inventées.
