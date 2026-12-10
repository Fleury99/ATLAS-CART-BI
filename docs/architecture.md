# Architecture technique — AtlasCart BI

## Décision

Docker Compose orchestre deux conteneurs : PostgreSQL et Metabase Open Source. Un seul service PostgreSQL héberge deux bases logiques distinctes :

- `atlas_cart_bi` : les cinq tables du cas e-commerce ;
- `metabase_app` : les métadonnées internes de Metabase (comptes, collections, questions et dashboards).

Cette séparation est importante : la base applicative de Metabase n'est pas la base métier analysée.

## Flux de démarrage

1. Docker Compose démarre PostgreSQL.
2. Lors du premier démarrage sur un volume vierge, l'entrypoint officiel PostgreSQL exécute les scripts de `database/init/` dans l'ordre alphabétique.
3. `00_bootstrap.sh` crée la base `metabase_app`, son utilisateur et le compte de lecture `atlas_reader`.
4. `10_schema_and_import.sql` crée les tables de `atlas_cart_bi`, importe les cinq CSV et accorde un accès SELECT à `atlas_reader`.
5. Le healthcheck PostgreSQL passe à l'état sain.
6. Metabase démarre et utilise `metabase_app` pour sa propre configuration.
7. Lors de l'assistant initial Metabase, l'utilisateur ajoute `atlas_cart_bi` comme source de données.

## Accès réseau

- Metabase → PostgreSQL : nom de service Docker `postgres`, port interne `5432`.
- Navigateur → Metabase : `localhost:3000`.
- Outil SQL sur la machine hôte → PostgreSQL : `localhost:5432` (port configurable).

Les ports publiés sont liés à `127.0.0.1` pour éviter d'exposer les services sur le réseau local par défaut.

## Volumes

- `postgres_data` conserve les deux bases PostgreSQL entre les redémarrages.
- `./data` est monté en lecture seule dans PostgreSQL pour importer les CSV.
- `./database/init` est monté en lecture seule dans le répertoire d'initialisation PostgreSQL.

Les scripts d'initialisation sont exécutés uniquement lorsque le volume de données PostgreSQL est vierge. Modifier un script après le premier démarrage ne relance pas automatiquement son contenu.

## Ressources

Les limites de mémoire sont volontairement contenues : 512 Mio pour PostgreSQL et 1 280 Mio pour Metabase, avec un heap Java plafonné à 768 Mio. Cette configuration convient au volume pédagogique de données et laisse de la mémoire au système hôte. Si une machine est particulièrement contrainte, fermer les applications inutiles avant le démarrage.

## Versions

- PostgreSQL `17.12-alpine` : branche PostgreSQL 17 maintenue.
- Metabase `v0.64.11` : branche LTS retenue pour privilégier la durée de support plutôt que de suivre une version non-LTS récente.

Toute mise à jour doit être faite explicitement, avec sauvegarde de la base applicative Metabase et vérification du dashboard après mise à niveau.
