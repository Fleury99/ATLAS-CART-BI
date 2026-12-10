# Mission 2 — Résultats de référence calculés depuis les CSV fournis

Ces valeurs sont des repères de validation recalculés indépendamment à partir des cinq CSV d'origine.
Les requêtes PostgreSQL du dossier `database/queries/` doivent produire les mêmes résultats, à l'arrondi près.

## 1. KPI exécutifs

| Indicateur | Résultat de référence |
|---|---:|
| CA (commandes non annulées, frais de livraison inclus) | 255 057,80 MAD |
| Commandes non annulées | 384 |
| Clients acheteurs identifiés | 262 |
| Panier moyen | 664,21 MAD |
| Sessions totales | 3 600 |
| Sessions avec achat | 395 |
| Conversion globale | 10,97 % |

Les 395 sessions avec achat comprennent les sessions associées aux 11 commandes ensuite annulées. Cela respecte le périmètre comportemental du funnel.

## 2. Funnel

| Étape | Sessions atteintes | Part des sessions totales | Conversion depuis l'étape précédente |
|---|---:|---:|---:|
| Page produit consultée | 3 310 | 91,94 % | — |
| Ajout au panier | 1 896 | 52,67 % | 57,28 % |
| Début checkout | 1 001 | 27,81 % | 52,80 % |
| Achat effectué | 395 | 10,97 % | 39,46 % |

## 3. Chiffre d'affaires par canal d'acquisition

| Canal | CA (MAD) | Commandes valides | Part du CA |
|---|---:|---:|---:|
| SEO | 69 319,40 | 114 | 27,18 % |
| Réseaux sociaux | 57 214,95 | 84 | 22,43 % |
| Publicité | 51 314,75 | 81 | 20,12 % |
| Direct | 46 679,00 | 60 | 18,30 % |
| Email | 30 529,70 | 45 | 11,97 % |

## 4. Chiffre d'affaires par appareil

| Appareil | CA (MAD) | Commandes valides | Part du CA |
|---|---:|---:|---:|
| Mobile | 169 407,15 | 252 | 66,42 % |
| Desktop | 75 825,05 | 112 | 29,73 % |
| Tablette | 9 825,60 | 20 | 3,85 % |

## 5. Revenu net des lignes par catégorie

Ce tableau porte sur le revenu net des produits après remise, hors frais de livraison ; ce n'est pas le CA global défini par l'énoncé.

| Catégorie | Revenu net des lignes (MAD) |
|---|---:|
| Électronique | 78 027,35 |
| Mode | 70 250,50 |
| Informatique | 43 032,40 |
| Beauté | 26 415,55 |
| Maison | 19 472,85 |
| Accessoires | 13 629,15 |
| **Total** | **250 827,80** |

Frais de livraison des commandes non annulées : 4 230,00 MAD.
250 827,80 + 4 230,00 = 255 057,80 MAD de CA global.

## 6. Comparaison annuelle

| Indicateur | 2024 | 2025 |
|---|---:|---:|
| CA | 122 688,40 MAD | 132 369,40 MAD |
| Commandes non annulées | 188 | 196 |

Variation annuelle du CA : +9 681,00 MAD, soit +7,89 %.

Les 12 mois de 2024 et les 12 mois de 2025 contiennent des commandes non annulées. Aucune base mensuelle 2024 n'est donc absente dans ce jeu de données.


## 6 bis. Comparaison mois par mois — valeurs de référence

| Mois | CA 2024 (MAD) | CA 2025 (MAD) | Variation absolue (MAD) | Variation (%) |
|---|---:|---:|---:|---:|
| Janvier | 9 659,35 | 12 050,35 | 2 391,00 | 24,75 % |
| Février | 8 391,80 | 7 163,65 | -1 228,15 | -14,64 % |
| Mars | 9 025,25 | 15 117,80 | 6 092,55 | 67,51 % |
| Avril | 12 133,20 | 11 522,10 | -611,10 | -5,04 % |
| Mai | 9 830,95 | 13 662,15 | 3 831,20 | 38,97 % |
| Juin | 11 662,95 | 9 844,60 | -1 818,35 | -15,59 % |
| Juillet | 10 923,05 | 9 934,40 | -988,65 | -9,05 % |
| Août | 9 620,25 | 6 471,55 | -3 148,70 | -32,73 % |
| Septembre | 8 250,15 | 14 455,10 | 6 204,95 | 75,21 % |
| Octobre | 11 011,15 | 7 309,75 | -3 701,40 | -33,62 % |
| Novembre | 11 010,85 | 9 900,05 | -1 110,80 | -10,09 % |
| Décembre | 11 169,45 | 14 937,90 | 3 768,45 | 33,74 % |

Les douze mois ont une base de comparaison en 2024 et un CA observé en 2025,

## 7. Indicateur complémentaire : annulations

| Indicateur | Résultat |
|---|---:|
| Commandes au total | 395 |
| Commandes annulées | 11 |
| Taux d'annulation | 2,78 % |

## 8. Indicateur complémentaire : marge brute estimée produits

| Indicateur | Résultat |
|---|---:|
| Revenu net des produits, commandes non annulées | 250 827,80 MAD |
| Coût estimé des produits vendus | 133 212,00 MAD |
| Marge brute estimée produits | 117 615,80 MAD |
| Taux de marge brute estimé sur revenu net produits | 46,89 % |

Cette marge est une estimation produit, et non un résultat net comptable. Elle exclut notamment les charges d'exploitation, marketing et fiscales, ainsi que les coûts non fournis.


### Repères agrégés de rétention (mois observables uniquement)

| Période | Taille cumulée des cohortes éligibles | Clients actifs au mois exact | Taux agrégé |
|---|---:|---:|---:|
| M+1 | 256 | 7 | 2,73 % |
| M+2 | 252 | 11 | 4,37 % |
| M+3 | 245 | 7 | 2,86 % |

Le jeu contient 24 mois de cohorte et 262 clients dans les cohortes. Les dénominateurs ci-dessus excluent les cohortes dont le mois de retour n'est pas encore couvert par les données.

## 9. Rétention : lecture de validation

La cohorte est le mois de première commande valide. Les périodes M+1 à M+3 sont des mois exacts, non des cumuls de clients revenus depuis M.

Le dernier mois couvert par les commandes valides est décembre 2025. La requête retourne donc les cohortes récentes avec les périodes futures non observables en `NULL`.

Un client peut revenir après M+3 sans être compté dans les trois premiers mois de rétention. La rétention M+1/M+2/M+3 mesure une activité aux mois précis concernés, et non le fait d'avoir effectué un deuxième achat à n'importe quel moment.
