# Mission 2 — Journal d'exécution et de validation SQL

**Projet :** AtlasCart BI  
**Environnement observé :** PostgreSQL 17.12 dans Docker Compose  
**Date de validation :** 10 décembre 2026  
**Périmètre :** données fictives 2024–2025, montants en MAD.

Ce journal synthétise les sorties SQL exécutées localement et communiquées pendant le travail. Il ne remplace pas les scripts : les requêtes sources restent dans `database/queries/`.

## 1. Statut des dix requêtes

| N° | Fichier SQL exact | Analyse | Statut |
|---:|---|---|---|
| 01 | `01_kpi_executifs.sql` | KPI exécutifs | Validée |
| 02 | `02_funnel_conversion.sql` | Funnel de conversion | Validée |
| 03 | `03_ca_mensuel.sql` | CA mensuel | Validée |
| 04 | `04_ca_par_canal.sql` | CA par canal d'acquisition | Validée |
| 05 | `05_ca_par_appareil.sql` | CA par appareil | Validée |
| 06 | `06_revenu_par_categorie.sql` | Revenu net par catégorie | Validée |
| 07 | `07_cohortes_retention.sql` | Cohortes et rétention M+1 à M+3 | Validée |
| 08 | `08_comparaison_2025_vs_2024.sql` | Comparaison annuelle par mois | Validée |
| 09 | `09_taux_annulation.sql` | Taux d'annulation | Validée |
| 10 | `10_marge_brute_estimee.sql` | Marge brute estimée sur les produits | Validée |

Toutes les exécutions ont été réalisées avec `ON_ERROR_STOP=1` et ont retourné un résultat sans erreur SQL.

## 2. KPI exécutifs confirmés

| Indicateur | Résultat |
|---|---:|
| Chiffre d'affaires (commandes non annulées, livraison incluse) | 255 057,80 MAD |
| Commandes non annulées | 384 |
| Clients acheteurs identifiés | 262 |
| Panier moyen | 664,21 MAD |
| Sessions totales | 3 600 |
| Sessions avec achat enregistré | 395 |
| Conversion globale | 10,97 % |

Les 395 sessions avec achat incluent les 11 commandes qui ont été annulées ultérieurement. Le funnel mesure le comportement observé, alors que le CA et le panier moyen excluent les commandes annulées.

## 3. Funnel confirmé

| Étape | Sessions | % des sessions totales | Conversion depuis l'étape précédente |
|---|---:|---:|---:|
| Page produit consultée | 3 310 | 91,94 % | — |
| Ajout au panier | 1 896 | 52,67 % | 57,28 % |
| Début du checkout | 1 001 | 27,81 % | 52,80 % |
| Achat effectué | 395 | 10,97 % | 39,46 % |

Le passage le plus faible est celui du checkout à l'achat (39,46 %). Les causes potentielles (paiement, frais inattendus, formulaire, difficultés techniques) restent des hypothèses à investiguer ; elles ne sont pas documentées dans les CSV.

## 4. Répartition du CA par canal

| Canal | CA (MAD) | Commandes valides | Clients distincts dans le canal | Part du CA |
|---|---:|---:|---:|---:|
| SEO | 69 319,40 | 114 | 102 | 27,18 % |
| Réseaux sociaux | 57 214,95 | 84 | 73 | 22,43 % |
| Publicité | 51 314,75 | 81 | 75 | 20,12 % |
| Direct | 46 679,00 | 60 | 57 | 18,30 % |
| Email | 30 529,70 | 45 | 45 | 11,97 % |
| **Total** | **255 057,80** | **384** | **Non additionnable** | **100,00 %** |

Les clients distincts par canal ne sont pas additionnables : un client peut acheter par plusieurs canaux.

## 5. Répartition du CA par appareil

| Appareil | CA (MAD) | Commandes valides | Clients distincts dans l'appareil | Part du CA |
|---|---:|---:|---:|---:|
| Mobile | 169 407,15 | 252 | 192 | 66,42 % |
| Desktop | 75 825,05 | 112 | 105 | 29,73 % |
| Tablette | 9 825,60 | 20 | 17 | 3,85 % |
| **Total** | **255 057,80** | **384** | **Non additionnable** | **100,00 %** |

Le panier moyen calculé à partir des sorties de commandes par appareil est de 672,25 MAD sur mobile, 677,01 MAD sur desktop et 491,28 MAD sur tablette. Ces différences sont descriptives et ne prouvent pas à elles seules une différence de conversion entre appareils.

## 6. Revenu net par catégorie

Le revenu par catégorie est calculé au grain des lignes produits après remise, hors frais de livraison. Ce n'est pas le CA global défini par le sujet.

| Catégorie | Revenu net (MAD) | Quantités | Lignes | Commandes distinctes | Part du revenu produits |
|---|---:|---:|---:|---:|---:|
| Électronique | 78 027,35 | 137 | 114 | 109 | 31,11 % |
| Mode | 70 250,50 | 222 | 164 | 154 | 28,01 % |
| Informatique | 43 032,40 | 133 | 110 | 109 | 17,16 % |
| Beauté | 26 415,55 | 144 | 109 | 104 | 10,53 % |
| Maison | 19 472,85 | 144 | 120 | 114 | 7,76 % |
| Accessoires | 13 629,15 | 51 | 43 | 43 | 5,43 % |
| **Total** | **250 827,80** | **831** | **660** | **Non additionnable** | **100,00 %** |

Les 15 lignes restantes appartiennent à des commandes annulées et sont exclues de cette analyse.

## 7. Cohortes et rétention

La cohorte correspond au mois de première commande valide d'un client. M+1, M+2 et M+3 mesurent une activité pendant le mois exact correspondant, et non une rétention cumulative.

### Agrégats pondérés sur les seules périodes observables

| Période | Cohortes éligibles | Taille cumulée des cohortes éligibles | Clients actifs au mois exact | Taux agrégé |
|---|---:|---:|---:|---:|
| M+1 | Jan. 2024 à nov. 2025 | 256 | 7 | 2,73 % |
| M+2 | Jan. 2024 à oct. 2025 | 252 | 11 | 4,37 % |
| M+3 | Jan. 2024 à sept. 2025 | 245 | 7 | 2,86 % |

Formule utilisée : somme des clients actifs au mois exact / somme des tailles des cohortes dont le mois exact est observable. Les cellules `NULL` des cohortes récentes ne sont pas considérées comme des zéros.

**Correction de synthèse :** les taux agrégés à retenir sont bien 2,73 % en M+1 (7/256), 4,37 % en M+2 (11/252) et 2,86 % en M+3 (7/245). Toute synthèse antérieure indiquant d'autres numérateurs ou dénominateurs doit être remplacée par ces valeurs recalculées à partir des 24 lignes de sortie.

## 8. Comparaison annuelle

| Indicateur | 2024 | 2025 |
|---|---:|---:|
| CA | 122 688,40 MAD | 132 369,40 MAD |
| Commandes non annulées | 188 | 196 |
| Panier moyen | 652,60 MAD | 675,35 MAD |

Variation annuelle du CA : **+9 681,00 MAD**, soit **+7,89 %**.

Les variations mensuelles obtenues sont :

| Mois | Variation absolue (MAD) | Variation |
|---|---:|---:|
| Janvier | +2 391,00 | +24,75 % |
| Février | -1 228,15 | -14,64 % |
| Mars | +6 092,55 | +67,51 % |
| Avril | -611,10 | -5,04 % |
| Mai | +3 831,20 | +38,97 % |
| Juin | -1 818,35 | -15,59 % |
| Juillet | -988,65 | -9,05 % |
| Août | -3 148,70 | -32,73 % |
| Septembre | +6 204,95 | +75,21 % |
| Octobre | -3 701,40 | -33,62 % |
| Novembre | -1 110,80 | -10,09 % |
| Décembre | +3 768,45 | +33,74 % |

Cinq mois progressent et sept reculent. Les douze mois disposent d'une base 2024 et d'un CA 2025 ; aucun mois sans comparaison n'est observé dans ce jeu de données.

## 9. Indicateurs complémentaires

### Taux d'annulation

| Commandes totales | Annulées | Non annulées | Taux d'annulation |
|---:|---:|---:|---:|
| 395 | 11 | 384 | 2,78 % |

Les CSV ne renseignent pas les motifs d'annulation ; aucune cause ne doit être affirmée sans données complémentaires.

### Marge brute estimée produits

| Indicateur | Résultat |
|---|---:|
| Revenu net des produits vendus | 250 827,80 MAD |
| Coût estimé des produits vendus | 133 212,00 MAD |
| Marge brute estimée | 117 615,80 MAD |
| Taux de marge brute estimé | 46,89 % |

Cette estimation porte sur les produits vendus après remise, hors frais de livraison. Elle n'est pas un bénéfice net et ne couvre pas les charges d'exploitation, marketing, fiscales ou autres coûts non fournis.

## 10. Bilan de validation

Les dix requêtes SQL ont été exécutées dans PostgreSQL sans erreur et leurs sorties ont été communiquées et examinées. Les agrégats se réconcilient avec les KPI globaux :

- CA par canal et CA par appareil = 255 057,80 MAD ;
- commandes par canal et par appareil = 384 ;
- revenu net par catégorie = 250 827,80 MAD ;
- revenu net produits + frais de livraison des commandes valides = CA global ;
- le nombre de sessions avec achat reste distinct du nombre de commandes non annulées.

La validation SQL de la Mission 2 est terminée. L'étape suivante consiste à enregistrer les questions analytiques dans Metabase, puis à construire les trois zones du dashboard et ses filtres dynamiques.
