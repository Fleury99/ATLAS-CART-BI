# Qualité des données — diagnostic initial

Diagnostic exécuté sur les cinq CSV originaux avant création des contraintes PostgreSQL.

## Volumétrie

| Fichier | Lignes |
|---|---:|
| `clients.csv` | 500 |
| `produits.csv` | 12 |
| `sessions.csv` | 3 600 |
| `commandes.csv` | 395 |
| `lignes_commandes.csv` | 675 |

## Contrôles effectués

| Contrôle | Résultat observé | Conclusion |
|---|---:|---|
| Unicité des cinq identifiants primaires | 0 doublon | Conforme. |
| Identifiants clients inconnus dans les sessions | 0 | Conforme pour les valeurs renseignées. |
| Identifiants clients inconnus dans les commandes | 0 | Conforme. |
| Commandes inconnues dans les lignes | 0 | Conforme. |
| Produits inconnus dans les lignes | 0 | Conforme. |
| Commandes sans session correspondante | 0 | Conforme : les 395 commandes sont reliées à une session. |
| Références de commande dupliquées dans les sessions | 0 | La correspondance commande/session est unique dans les données. |
| Incohérences entre `achat_effectue` et `commande_id` | 0 | Conforme. |
| Violation du funnel cumulatif | 0 | Conforme sur les trois transitions. |
| Commandes sans ligne de détail | 0 | Les 395 commandes ont au moins une ligne (1 à 2 lignes par commande). |
| Prix de ligne différent du prix catalogue | 0 | Conforme sur les 675 lignes.
| Quantité non positive ou remise hors [0,100] | 0 | Conforme. |
| Écart de total commande | 0 sur 395 | Le total correspond au revenu net des lignes + frais de livraison. |
| Écart sur le montant des remises | 0 sur 395 | `montant_remise` correspond aux remises calculées des lignes. |

## Valeurs manquantes à conserver

- `sessions.client_id` est NULL pour 719 sessions sur 3 600. Cela représente des sessions sans client identifié. Ce n'est pas une anomalie bloquante ; il ne faut ni supprimer ni remplacer arbitrairement ces identifiants.
- `sessions.commande_id` est NULL pour les sessions qui n'ont pas atteint l'achat. 3 205 sessions ne sont pas reliées à une commande ; c'est cohérent avec le funnel.
- Aucune valeur manquante n'a été observée dans les autres colonnes des CSV.

## Contrôles automatisés dans PostgreSQL

Le fichier `database/quality_checks.sql` permet de rejouer les contrôles après import. Les clés primaires, clés étrangères, contraintes de non-nullité, contraintes sur les montants/remises et contrôles de cumul du funnel sont également inscrits dans le schéma SQL.

## Limites et écarts du dictionnaire

Le CSV ne fournit ni moyen de paiement, ni sous-catégorie produit, ni canal d'acquisition propre au référentiel client. Les analyses correspondantes ne doivent pas être simulées. La relation commande/session doit suivre la clé réelle `sessions.commande_id`.
