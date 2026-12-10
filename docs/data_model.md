# Modèle relationnel — AtlasCart BI

## Schéma logique

```mermaid
erDiagram
    CLIENTS ||--o{ COMMANDES : passe
    CLIENTS o|--o{ SESSIONS : visite
    COMMANDES ||--|{ LIGNES_COMMANDES : contient
    PRODUITS ||--o{ LIGNES_COMMANDES : reference
    COMMANDES o|--o| SESSIONS : est_associee_a

    CLIENTS {
        varchar client_id PK
        text prenom
        text nom
        text ville
        text region
        date date_inscription
        text segment_client
    }
    PRODUITS {
        varchar produit_id PK
        text nom_produit
        text categorie
        numeric prix_unitaire
        numeric cout_unitaire
    }
    SESSIONS {
        varchar session_id PK
        varchar client_id FK "nullable"
        timestamp date_session
        text canal_acquisition
        text device
        boolean page_produit_vue
        boolean ajout_panier
        boolean debut_checkout
        boolean achat_effectue
        varchar commande_id FK "nullable unique"
    }
    COMMANDES {
        varchar commande_id PK
        varchar client_id FK
        timestamp date_commande
        text statut_commande
        text canal_acquisition
        text device
        numeric montant_remise
        numeric frais_livraison
        numeric montant_total
    }
    LIGNES_COMMANDES {
        varchar ligne_id PK
        varchar commande_id FK
        varchar produit_id FK
        integer quantite
        numeric prix_unitaire
        numeric remise_pct
    }
```

## Clés et cardinalités

| Relation | Cardinalité observée / contrainte | Interprétation |
|---|---|---|
| `clients.client_id` → `commandes.client_id` | 1:N | Un client peut passer plusieurs commandes. Chaque commande fournie a un client identifié. |
| `clients.client_id` → `sessions.client_id` | 1:N, côté session nullable | Un client peut avoir plusieurs sessions ; une session peut être anonyme. |
| `commandes.commande_id` → `lignes_commandes.commande_id` | 1:N | Une commande contient une ou plusieurs lignes produit. |
| `produits.produit_id` → `lignes_commandes.produit_id` | 1:N | Un produit peut apparaître dans plusieurs lignes. |
| `sessions.commande_id` → `commandes.commande_id` | 0:1 par session, unique côté session | Une session associe au plus une commande ; les données fournies relient les 395 commandes à exactement une session chacune. |

## Écart important entre l'énoncé et les fichiers

Le dictionnaire du PDF présente `commandes.session_id → sessions.session_id`. Or `commandes.csv` ne contient pas `session_id`. Le fichier `sessions.csv` contient `commande_id`, et `LISEZ_MOI.txt` recommande explicitement la relation inverse : `sessions.commande_id → commandes.commande_id`.

Le modèle physique retient donc la clé réellement présente : `sessions.commande_id` est une clé étrangère nullable et UNIQUE vers `commandes.commande_id`. Les données vérifiées montrent 395 références non nulles, 395 commandes distinctes associées et aucune commande non rattachée.

## Choix de types

- Identifiants : `VARCHAR(10)`.
- `date_inscription` : `DATE`.
- `date_session`, `date_commande` : `TIMESTAMP`, car le CSV comprend une heure.
- Montants et prix : `NUMERIC(12,2)`.
- Quantité : `INTEGER`.
- Remise en pourcentage : `NUMERIC(5,2)`.
- Étapes du funnel : `BOOLEAN` (le CSV source encode les valeurs en 0/1).

## Mesures monétaires : ne pas mélanger les périmètres

Pour une ligne de commande :

`revenu_net_ligne = quantite × prix_unitaire × (1 - remise_pct / 100)`

Le contrôle effectué sur les 395 commandes confirme :

`montant_total_commande = somme(revenu_net_ligne) + frais_livraison`

`montant_remise` correspond à la somme des remises calculées sur les lignes. Il ne faut donc pas la soustraire une deuxième fois du revenu net des lignes.

Pour le CA global, appliquer la règle du sujet : somme de `commandes.montant_total` en excluant le statut `Annulée`. Pour le revenu par catégorie, agréger le revenu net des lignes produit ; ne pas attribuer les frais de livraison à une catégorie sans règle métier d'allocation.
