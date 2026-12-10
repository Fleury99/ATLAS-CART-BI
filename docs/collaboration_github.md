# Collaboration GitHub — règles d'équipe

## Flux conseillé

1. Le binôme clone le même dépôt.
2. Chaque membre travaille sur une branche courte dédiée à une mission ou à un lot de fichiers.
3. Les modifications sont relues avant fusion dans `main`.
4. Ne pas modifier simultanément le même fichier SQL sans coordination.
5. Les changements de schéma et d'indicateurs doivent être accompagnés d'une mise à jour de la documentation.

## Exemple de branches

- `main` : version stable présentable.
- `feature/data-model` : schéma et clés.
- `feature/quality-checks` : contrôles qualité.
- `feature/sql-kpis` : indicateurs analytiques.
- `feature/metabase-dashboard` : questions et guide dashboard.
- `docs/presentation` : note et support de restitution.

## Sécurité

Le `.env` local ne doit jamais être commité. Ne pas ajouter de mot de passe, jeton, sauvegarde de la base applicative Metabase ou export contenant des comptes. Les données CSV synthétiques du sujet sont conservées dans `data/` afin de rendre le dépôt reproductible.
