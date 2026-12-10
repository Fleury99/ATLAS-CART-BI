# AtlasCart BI — Pilotage décisionnel d'une boutique e-commerce marocaine

**Projet de BI & Datavisualisation avancée — B3 IA & Data, Ynov Casablanca**  
**Outil BI : Metabase Open Source · Base analytique : PostgreSQL · Environnement : Docker Compose**

> AtlasCart est le nom de marque fictif retenu pour le cas pédagogique fourni. Il ne modifie ni le périmètre, ni les données, ni les objectifs du sujet officiel.

## 1. Objectif du projet

Construire un dispositif de pilotage décisionnel à partir des cinq fichiers CSV fournis : fiabiliser les données dans PostgreSQL, calculer les indicateurs en SQL, les exploiter dans Metabase et formuler des recommandations pour les responsables marketing et commerce.

Le périmètre des données couvre 2024 et 2025. Les montants sont exprimés en dirhams marocains (MAD). Les commandes annulées sont exclues du chiffre d'affaires et du panier moyen. Le funnel est cumulatif : une session ayant atteint l'achat a aussi atteint les étapes précédentes.

## 2. Architecture retenue

```text
CSV fournis
    │
    ▼
PostgreSQL 17.12 (conteneur Docker)
    ├── atlas_cart_bi  : données e-commerce et modèle relationnel
    └── metabase_app  : configuration interne de Metabase
    │
    ▼
Metabase Open Source 0.64.11 LTS (conteneur Docker)
    │
    ▼
Questions SQL → KPI → Dashboard interactif → Recommandations
```

Deux conteneurs seulement sont utilisés. Les deux bases logiques résident dans le même service PostgreSQL : cela évite d'alourdir la machine tout en séparant les données analytiques de la base applicative de Metabase.

### Versions retenues

- PostgreSQL `17.12-alpine`.
- Metabase Open Source `v0.64.11` (branche LTS).
- Docker Compose V2.

Les versions des images sont fixées pour rendre les installations reproductibles. Ne remplacez pas ces tags par `latest` sans tester et documenter une mise à jour.

## 3. Arborescence

```text
ATLAS-CART-BI/
├── compose.yaml
├── .env.example
├── .gitignore
├── README.md
├── data/                       # Les 5 CSV fournis
├── database/
│   ├── init/                   # Création des bases, tables et import initial
│   └── quality_checks.sql      # Contrôles de qualité
├── docs/                       # Architecture, dictionnaire et décisions
├── scripts/                    # Utilitaires du projet
├── presentation/               # Présentation finale (5 à 7 diapositives)
└── reports/                    # Note d'interprétation finale
```

## 4. Prérequis

### Linux

- Docker Engine installé et démarré.
- Plugin Docker Compose V2 (`docker compose`).
- Git.

Docker Compose s'installe comme plugin du moteur Docker sur Linux. Vérifiez avec `docker --version` et `docker compose version`.

### Windows

- Docker Desktop installé et démarré, avec le backend WSL 2 activé.
- Git for Windows.
- PowerShell.

Le projet est piloté par Compose : les commandes et les conteneurs restent identiques. Le système hôte n'a pas besoin d'installer PostgreSQL, Java ou Metabase séparément.

## 5. Installation

### Linux

```bash
git clone https://github.com/VOTRE-COMPTE/ATLAS-CART-BI.git
cd ATLAS-CART-BI
cp .env.example .env
```

Ouvrez `.env`, remplacez les trois mots de passe d'exemple, puis lancez :

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
```

### Windows — PowerShell

```powershell
git clone https://github.com/VOTRE-COMPTE/ATLAS-CART-BI.git
Set-Location ATLAS-CART-BI
Copy-Item .env.example .env
```

Remplacez les trois mots de passe dans `.env`, puis lancez :

```powershell
docker compose config --quiet
docker compose up -d
docker compose ps
```

> Le lien `https://github.com/VOTRE-COMPTE/ATLAS-CART-BI.git` est un modèle : remplacez `VOTRE-COMPTE` par le compte GitHub qui héberge réellement le dépôt.

## 6. Accès aux services

- Metabase : <http://localhost:3000> (ou le port défini par `METABASE_PORT`).
- PostgreSQL depuis un outil sur l'hôte : `localhost`, port `POSTGRES_PORT`, base `atlas_cart_bi`, utilisateur `atlas_reader` et mot de passe `BI_DB_PASSWORD`.
- PostgreSQL depuis Metabase : hôte `postgres`, port `5432`, base `atlas_cart_bi`, utilisateur `atlas_reader` et mot de passe `BI_DB_PASSWORD`.

Au premier accès à Metabase, suivez l'assistant de création du compte administrateur, puis ajoutez la base `atlas_cart_bi` avec les paramètres ci-dessus.

La base `metabase_app` est réservée au fonctionnement interne de Metabase. Elle ne doit pas être utilisée comme source des analyses e-commerce.

## 7. Commandes utiles

```bash
# État des services
docker compose ps

# Journaux
docker compose logs -f postgres
docker compose logs -f metabase

# Arrêter les conteneurs sans supprimer les données
docker compose down

# Redémarrer
docker compose up -d

# Exécuter les contrôles qualité depuis la racine du dépôt
docker compose exec postgres psql -U atlas_admin -d atlas_cart_bi -f /workspace/database/quality_checks.sql
```

Si les ports `5432` ou `3000` sont déjà utilisés sur votre ordinateur, modifiez `POSTGRES_PORT` ou `METABASE_PORT` dans `.env`, puis relancez Compose.

### Réinitialisation complète — attention, destructive

```bash
docker compose down -v
```

Cette commande supprime le volume PostgreSQL, donc la base e-commerce **et** la configuration interne de Metabase (compte, questions et dashboards). Au prochain `docker compose up -d`, les scripts d'initialisation réimporteront les CSV dans une base vierge. N'exécutez cette commande que si vous souhaitez réellement repartir de zéro.

## 8. Données et règles de gestion

- Les identifiants clients peuvent être absents dans les sessions anonymes : ces lignes sont conservées.
- La relation session/commande est portée par `sessions.commande_id` dans les CSV fournis. Le fichier `commandes.csv` ne contient pas de colonne `session_id`.
- Le CA global suit le sujet : somme de `commandes.montant_total` en excluant le statut `Annulée`.
- Le revenu net d'une ligne produit est calculé à partir de `quantite`, `prix_unitaire` et `remise_pct`.
- Le total de commande se réconcilie avec le revenu net des lignes augmenté des frais de livraison. `montant_remise` sert de contrôle et ne doit pas être déduit une seconde fois.
- Pour une analyse par catégorie, utiliser le revenu net des lignes produit ; ne pas répartir les frais de livraison sans règle d'allocation justifiée.

Voir `docs/data_dictionary.md`, `docs/data_model.md`, `docs/data_quality.md` et `docs/architecture.md`.

## État de validation technique — 10 décembre 2026

L'environnement local a été démarré sur Ubuntu avec Docker Compose. PostgreSQL est `healthy`, Metabase répond `HTTP 200` sur `/api/health`, et les cinq tables contiennent 5 182 lignes au total (500 clients, 12 produits, 3 600 sessions, 395 commandes et 675 lignes de commande). Les contrôles de cohérence et les contraintes sont détaillés dans `docs/data_quality.md`.

Les horodatages de session et de commande sont conservés en `TIMESTAMP WITHOUT TIME ZONE`, car les CSV contiennent une heure effective. Les vues analytiques dériveront une date (`::date`) pour les agrégations calendaires. Cette décision et les écarts constatés entre le dictionnaire du sujet et les CSV sont documentés.

## 9. Mission 2 — Indicateurs analytiques SQL

Les requêtes de construction des indicateurs sont conservées séparément dans `database/queries/`.
Elles sont conçues pour être exécutées dans PostgreSQL puis enregistrées comme questions SQL dans Metabase.

| Fichier | Contenu |
|---|---|
| `01_kpi_executifs.sql` | CA, commandes valides, acheteurs, panier moyen et conversion |
| `02_funnel_conversion.sql` | Volumes et conversions entre étapes |
| `03_ca_mensuel.sql` | CA mensuel |
| `04_ca_par_canal.sql` | CA par canal |
| `05_ca_par_appareil.sql` | CA par appareil |
| `06_revenu_par_categorie.sql` | Revenu net produit par catégorie |
| `07_cohortes_retention.sql` | Cohortes et rétention M+1 à M+3 |
| `08_comparaison_2025_vs_2024.sql` | Écarts absolus et relatifs mois par mois |
| `09_taux_annulation.sql` | Taux d'annulation |
| `10_marge_brute_estimee.sql` | Marge brute estimée sur les produits |

Exemple d'exécution :

```bash
docker compose exec -T postgres \
  psql -U atlas_admin -d atlas_cart_bi \
  -v ON_ERROR_STOP=1 \
  -f /workspace/database/queries/01_kpi_executifs.sql
```

Les définitions, périmètres et précautions de calcul sont détaillés dans `docs/mission_2_methodology.md`.
Les valeurs de référence recalculées à partir des CSV d'origine sont dans `docs/mission_2_reference_results.md`.
Les dix requêtes ont été exécutées dans PostgreSQL et leurs résultats ont été validés ; le journal d'exécution est dans `docs/mission_2_execution_validation.md`.

## 10. Publier le dépôt sur GitHub

Créez un dépôt vide sur GitHub, puis depuis la racine du projet :

```bash
git init
git add .
git status  # vérifier que .env n'est pas listé
git commit -m "chore: initialisation du socle AtlasCart BI"
git branch -M main
git remote add origin https://github.com/VOTRE-COMPTE/ATLAS-CART-BI.git
git push -u origin main
```

Remplacez `VOTRE-COMPTE` par le compte ou l'organisation qui héberge le dépôt. Un dépôt privé est préférable pendant le travail en binôme ; vous pourrez décider de le rendre public après vérification des droits de diffusion.

## 11. Collaboration et sécurité

- Ne jamais ajouter `.env` au dépôt Git : il est ignoré par `.gitignore`.
- Ne jamais publier les mots de passe, exports de la base applicative ou fichiers de sauvegarde contenant les comptes Metabase.
- Les CSV fournis sont conservés dans `data/` pour permettre une installation autonome.
- Les supports de cours et le sujet PDF de l'enseignante ne sont pas copiés dans ce dépôt ; ajoutez-les uniquement si leur diffusion a été explicitement autorisée.
- Faites des commits ciblés et documentez les modifications SQL.

## 12. Livrables académiques visés

1. Schéma du modèle de données et description des contrôles qualité.
2. Questions analytiques sauvegardées dans Metabase et dashboard final.
3. Présentation de synthèse de 5 à 7 diapositives maximum.
4. Note d'interprétation avec constats chiffrés, recommandations et limites.

Le dépôt GitHub facilite la collaboration et la reproduction technique ; il ne remplace aucun des quatre livrables ci-dessus.

## Questions SQL interactives et dashboard Metabase

- Les requêtes analytiques de référence exécutables avec `psql` sont dans `database/queries/`.
- Les variantes paramétrées destinées aux questions SQL natives Metabase sont dans `database/metabase_questions/`.
- Les paramètres `{{...}}` doivent être configurés dans Metabase en **Field Filter** et mappés aux colonnes indiquées dans le README de ce dossier. Ces fichiers à paramètres ne s'exécutent pas directement avec `psql`.
- Le plan détaillé de construction du dashboard est dans `docs/mission_3_dashboard_plan.md`.


## Collection Metabase

Nom retenu : `Projet – Pilotage e-commerce – Équipe SpaceData`. Voir `docs/mission_3_collection.md` pour la justification et la procédure de renommage.
