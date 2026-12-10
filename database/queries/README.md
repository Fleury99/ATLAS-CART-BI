# Requêtes analytiques — Mission 2

Ces fichiers sont des requêtes `SELECT` destinées à être exécutées dans PostgreSQL,
puis enregistrées comme questions SQL dans Metabase.

## Ordre de travail

| Fichier | Indicateur / analyse |
|---|---|
| `01_kpi_executifs.sql` | CA, commandes valides, acheteurs identifiés, panier moyen et conversion globale |
| `02_funnel_conversion.sql` | Volumes et taux entre les quatre étapes du parcours |
| `03_ca_mensuel.sql` | Évolution mensuelle du CA |
| `04_ca_par_canal.sql` | CA par canal d'acquisition |
| `05_ca_par_appareil.sql` | CA par type d'appareil |
| `06_revenu_par_categorie.sql` | Revenu net des lignes par catégorie |
| `07_cohortes_retention.sql` | Cohortes et activité M+1, M+2, M+3 |
| `08_comparaison_2025_vs_2024.sql` | Comparaison mensuelle et variations absolues / relatives |
| `09_taux_annulation.sql` | Indicateur complémentaire : taux d'annulation |
| `10_marge_brute_estimee.sql` | Indicateur complémentaire : marge brute estimée sur les produits |

## Exécuter une requête depuis la racine du dépôt

Exemple :

```bash
docker compose exec -T postgres \
  psql -U atlas_admin -d atlas_cart_bi \
  -v ON_ERROR_STOP=1 \
  -f /workspace/database/queries/01_kpi_executifs.sql
```

Remplacez le nom du fichier pour exécuter une autre requête.

Ces scripts ne créent ni ne modifient de tables : ils lisent les données existantes.
Ils peuvent donc être exécutés plusieurs fois sans altérer la base.

## Règles communes

- Toute mesure financière de commande exclut `statut_commande = 'Annulée'`.
- Le funnel utilise `sessions.achat_effectue`, indépendamment de l'état final de la commande.
- Le revenu par catégorie est calculé au grain ligne et exclut les frais de livraison.
- La rétention compte les clients ayant au moins une commande valide au mois exact M+n.
- Une période M+n qui dépasse la dernière période observée est `NULL`, et non `0`.
