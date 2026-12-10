# Modèle relationnel — AtlasCart BI

## 1. Schéma logique / physique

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

Le diagramme représente les relations déclarées dans PostgreSQL. Les cardinalités observées sur les données sont précisées dans le tableau ci-dessous.

## 2. Clés et cardinalités vérifiées

| Relation | Clé et contrainte | Cardinalité / constat |
|---|---|---|
| `clients.client_id` → `commandes.client_id` | FK `commandes_client_id_fkey` | Un client peut passer plusieurs commandes ; chaque commande fournie a un client identifié. |
| `clients.client_id` → `sessions.client_id` | FK `sessions_client_id_fkey`, nullable | Un client peut avoir plusieurs sessions ; une session peut être anonyme. 719 sessions ont `client_id` à NULL. |
| `commandes.commande_id` → `lignes_commandes.commande_id` | FK `lignes_commandes_commande_id_fkey` | Une commande possède une ou plusieurs lignes ; aucune commande sans ligne n'a été trouvée. |
| `produits.produit_id` → `lignes_commandes.produit_id` | FK `lignes_commandes_produit_id_fkey` | Un produit peut apparaître dans plusieurs lignes de commande. |
| `commandes.commande_id` ← `sessions.commande_id` | FK `sessions_commande_id_fkey` et UNIQUE `sessions_commande_id_key` | Une session peut être sans commande ou liée à une commande ; une commande ne peut être associée qu'à une seule session. Les 395 commandes sont associées à une session dans le jeu fourni. |

## 3. Écart entre le PDF et les CSV fournis

Le dictionnaire du PDF présente la relation `commandes.session_id → sessions.session_id`. Or `commandes.csv` ne contient pas de colonne `session_id`. C'est `sessions.csv` qui contient `commande_id`, et le fichier `LISEZ_MOI.txt` décrit la relation réelle `sessions.commande_id → commandes.commande_id`.

Le modèle physique retient donc la clé réellement présente : `sessions.commande_id` est une clé étrangère nullable et UNIQUE vers `commandes.commande_id`. Les contrôles exécutés ont confirmé zéro commande sans session et zéro incohérence entre `achat_effectue` et `commande_id`.

## 4. Types et nullabilité

- Identifiants : `VARCHAR(10)`.
- `clients.date_inscription` : `DATE`.
- `sessions.date_session` et `commandes.date_commande` : `TIMESTAMP WITHOUT TIME ZONE`.
- Montants, prix et coûts : `NUMERIC(12,2)`.
- Quantité : `INTEGER`.
- Remise en pourcentage : `NUMERIC(5,2)`.
- Étapes du funnel : `BOOLEAN`.
- Les champs sont `NOT NULL` par défaut, à l'exception de `sessions.client_id` et `sessions.commande_id`, qui sont nullable conformément au parcours utilisateur.

### Justification des TIMESTAMP

Le contrôle horaire a confirmé que 3 599 sessions sur 3 600 et les 395 commandes possèdent une heure différente de minuit. Les valeurs sources sont donc conservées en `TIMESTAMP WITHOUT TIME ZONE` afin de ne pas perdre l'heure. Pour les agrégations journalières ou mensuelles, les requêtes analytiques dériveront une date calendaire avec `date_session::date` ou `date_commande::date`. Ce choix est documenté comme une adaptation justifiée à la donnée réelle, par rapport à la consigne générale du sujet de typer les dates en `DATE`.

## 5. Contraintes PostgreSQL vérifiées

La requête sur `pg_constraint` a retourné 24 contraintes pour les cinq tables :

| Type | Nombre | Fonction |
|---|---:|---|
| PRIMARY KEY | 5 | Une clé primaire par table. |
| FOREIGN KEY | 5 | Intégrité des références inter-tables. |
| UNIQUE | 1 | Unicité de `sessions.commande_id`. |
| CHECK | 13 | Contrôles de domaine et cohérence du funnel. |
| **Total** | **24** | |

Les contraintes CHECK couvrent notamment les valeurs non négatives des prix, coûts et montants, la positivité des quantités, la plage de remise [0,100], les statuts autorisés et le caractère cumulatif du funnel.

## 6. Mesures monétaires : périmètres distincts

Pour une ligne de commande :

```text
revenu_net_ligne = quantite × prix_unitaire × (1 - remise_pct / 100)
```

Les contrôles exécutés sur les 395 commandes confirment :

```text
montant_total_commande = somme(revenu_net_ligne) + frais_livraison
montant_remise = somme des remises calculées sur les lignes
```

Les deux réconciliations n'ont présenté aucun écart, après arrondi à deux décimales. Il ne faut donc pas soustraire une deuxième fois `montant_remise` du revenu net des lignes.

Pour le chiffre d'affaires global, appliquer la règle du sujet : somme de `commandes.montant_total` en excluant le statut `Annulée`. Pour le revenu par catégorie, agréger le revenu net des lignes produit ; ne pas attribuer les frais de livraison à une catégorie sans règle métier d'allocation.
