# Dictionnaire des données — fichiers CSV réels

Les noms et colonnes ci-dessous proviennent des cinq fichiers effectivement fournis. Les CSV sont encodés en UTF-8 avec BOM, utilisent le point-virgule comme séparateur et possèdent une ligne d'en-tête.

## `clients.csv` — 500 lignes, 7 colonnes

| Colonne | Type PostgreSQL | Description |
|---|---|---|
| `client_id` | VARCHAR(10), PK | Identifiant client. |
| `prenom` | TEXT | Prénom. |
| `nom` | TEXT | Nom. |
| `ville` | TEXT | Ville. |
| `region` | TEXT | Région. |
| `date_inscription` | DATE | Date d'inscription. |
| `segment_client` | TEXT | Segment client (Nouveau, Régulier, Premium dans le fichier). |

## `produits.csv` — 12 lignes, 5 colonnes

| Colonne | Type PostgreSQL | Description |
|---|---|---|
| `produit_id` | VARCHAR(10), PK | Identifiant produit. |
| `nom_produit` | TEXT | Nom du produit. |
| `categorie` | TEXT | Catégorie produit. |
| `prix_unitaire` | NUMERIC(12,2) | Prix catalogue. |
| `cout_unitaire` | NUMERIC(12,2) | Coût unitaire. |

## `sessions.csv` — 3 600 lignes, 10 colonnes

| Colonne | Type PostgreSQL | Description |
|---|---|---|
| `session_id` | VARCHAR(10), PK | Identifiant de session/visite. |
| `client_id` | VARCHAR(10), FK nullable | Client identifié ; NULL pour les sessions anonymes/invitées. |
| `date_session` | TIMESTAMP | Date et heure de la session. |
| `canal_acquisition` | TEXT | Canal d'acquisition observé. |
| `device` | TEXT | Appareil utilisé. |
| `page_produit_vue` | BOOLEAN | Le visiteur a consulté une page produit. |
| `ajout_panier` | BOOLEAN | Le visiteur a ajouté au panier. |
| `debut_checkout` | BOOLEAN | Le visiteur a commencé le checkout. |
| `achat_effectue` | BOOLEAN | La session a atteint l'étape achat. |
| `commande_id` | VARCHAR(10), FK nullable et UNIQUE | Commande associée à la session, lorsqu'un achat a été effectué. |

## `commandes.csv` — 395 lignes, 9 colonnes

| Colonne | Type PostgreSQL | Description |
|---|---|---|
| `commande_id` | VARCHAR(10), PK | Identifiant commande. |
| `client_id` | VARCHAR(10), FK | Client associé à la commande. |
| `date_commande` | TIMESTAMP | Date et heure de commande. |
| `statut_commande` | TEXT | Statut : Livrée, Annulée, Expédiée, En préparation. |
| `canal_acquisition` | TEXT | Canal associé à la commande. |
| `device` | TEXT | Appareil associé à la commande. |
| `montant_remise` | NUMERIC(12,2) | Montant total des remises de la commande ; réconcilié avec les remises des lignes. |
| `frais_livraison` | NUMERIC(12,2) | Frais de livraison. |
| `montant_total` | NUMERIC(12,2) | Montant total de la commande après remises, frais de livraison inclus. |

## `lignes_commandes.csv` — 675 lignes, 6 colonnes

| Colonne | Type PostgreSQL | Description |
|---|---|---|
| `ligne_id` | VARCHAR(10), PK | Identifiant de ligne. |
| `commande_id` | VARCHAR(10), FK | Commande à laquelle appartient la ligne. |
| `produit_id` | VARCHAR(10), FK | Produit vendu. |
| `quantite` | INTEGER | Quantité commandée. |
| `prix_unitaire` | NUMERIC(12,2) | Prix unitaire enregistré sur la ligne. |
| `remise_pct` | NUMERIC(5,2) | Pourcentage de remise de la ligne. |

## Différences avec le dictionnaire du sujet PDF

Le dictionnaire pédagogique donne des noms génériques ou des champs qui ne sont pas présents dans les CSV livrés. Il faut se baser sur les colonnes réelles pour l'implémentation.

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
| Revenu de ligne | Colonne absente de `lignes_commandes.csv` | Calculer à partir de la quantité, du prix et de la remise. |

Ces absences doivent être mentionnées comme limites de périmètre, pas compensées par des données inventées.
