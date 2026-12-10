# Mission 0 — Cadrage et décisions validées

Date du cadrage : 10 décembre 2026.

## Périmètre métier

Cas d'étude : pilotage d'une boutique e-commerce marocaine. La marque fictive de présentation retenue est **AtlasCart**. Les données, règles du sujet et objectifs pédagogiques restent inchangés.

## Choix techniques

| Sujet | Décision | Justification |
|---|---|---|
| Système hôte | Linux pour le développement ; Windows supporté | Le dépôt utilise Docker Compose et des chemins relatifs. |
| Orchestration | Docker Compose V2 | Reproduire la même pile de services pour le binôme et l'enseignante. |
| Base analytique | PostgreSQL 17.12 | SGBD relationnel demandé par le sujet. |
| Outil BI | Metabase Open Source 0.64.11 LTS | Version LTS épinglée dans Compose. |
| Organisation | Dépôt GitHub | Historique, collaboration, code et documentation. |
| Bases logiques | `atlas_cart_bi` et `metabase_app` | Séparation entre données métiers et métadonnées internes Metabase. |
| Compte BI Metabase | `atlas_reader` | Accès en lecture seule à la base analytique. |

## Périmètre des tables

Les cinq CSV sont conservés sans renommage des colonnes. Le schéma PostgreSQL utilise les noms réels et les types adaptés. Les relations sont décrites dans `data_model.md`.

## Règles de gestion à préserver

1. Les commandes au statut `Annulée` sont exclues du CA et du panier moyen.
2. Les commandes des statuts `Livrée`, `Expédiée` et `En préparation` ne sont pas annulées ; elles restent donc dans le périmètre défini par le sujet.
3. Une session représente une visite ; les étapes du funnel sont cumulatives.
4. Les sessions sans client identifié sont conservées.
5. La relation entre sessions et commandes est `sessions.commande_id → commandes.commande_id`.
6. Le CA global utilise `commandes.montant_total` ; l'analyse par catégorie utilise le revenu net des lignes. Les frais de livraison ne sont pas affectés à une catégorie sans justification.
7. `montant_remise` est un champ de contrôle du montant de remise des lignes ; ne pas déduire deux fois la remise.

## Frontière de la Mission 0

Mission 0 se termine avec le cadrage, la décision d'architecture, le dictionnaire réel, le modèle relationnel et les règles de qualité. Les KPI, requêtes analytiques, cohortes, funnel final, visuels et dashboard appartiennent aux missions suivantes.

## Répartition binôme recommandée

- Responsable données / SQL : modèle relationnel, imports, contraintes et contrôles qualité.
- Responsable BI / restitution : préparation des questions Metabase, maquette des zones du dashboard et préparation de la présentation.
- Validation croisée : chaque requête de KPI et chaque filtre du dashboard sont relus et testés par l'autre membre avant intégration.

Les deux membres doivent comprendre l'ensemble du pipeline et être capables de présenter les choix techniques et métier.
