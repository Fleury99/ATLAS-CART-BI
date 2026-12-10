# Questions SQL préparées pour Metabase — AtlasCart

Ces requêtes sont des **questions SQL natives Metabase** et non des scripts `psql` directement exécutables tels quels : les expressions `{{variable}}` et `[[ ... ]]` sont des paramètres de template interprétés par Metabase.

Les dix requêtes validées dans `database/queries/` restent les références analytiques sans paramètres. Le présent dossier ajoute les variantes interactives destinées au dashboard.

## Avant de créer les questions

1. Ouvrir Metabase et sélectionner la base `AtlasCart BI` (`atlas_cart_bi`).
2. Créer la collection `Projet – Pilotage e-commerce – Équipe X` (remplacer X par le numéro réel de l'équipe si nécessaire).
3. Depuis **Nouvelle question → Requête SQL**, coller le contenu d'un fichier de ce dossier.
4. Pour chaque variable, sélectionner **Type de variable : Filtre de champ (Field Filter)**, puis mapper au champ indiqué ci-dessous.
5. Les filtres restent facultatifs : ne pas activer `Obligatoire`.
6. Tester la question sans filtre, puis avec un seul filtre, avant de l'enregistrer.

Les variables de Field Filter utilisent la syntaxe `[[AND {{nom_variable}}]]`. Ne pas ajouter `=`, `IN` ou un nom de colonne autour de `{{...}}` : Metabase construit lui-même la condition, y compris pour les plages de dates et sélections multiples.

## Variables et correspondances

| Variable SQL | Type | Champ Metabase à sélectionner | Widget conseillé |
|---|---|---|---|
| `periode_commandes` | Field Filter | `commandes.date_commande` | Filtre de date / plage |
| `periode_sessions` | Field Filter | `sessions.date_session` | Filtre de date / plage |
| `canal_acquisition` | Field Filter | `commandes.canal_acquisition` | Liste déroulante |
| `canal_sessions` | Field Filter | `sessions.canal_acquisition` | Liste déroulante |
| `appareil` | Field Filter | `commandes.device` | Liste déroulante |
| `appareil_sessions` | Field Filter | `sessions.device` | Liste déroulante |
| `categorie` | Field Filter | `produits.categorie` | Liste déroulante |

Les tables ne sont pas aliasées dans les requêtes filtrées pour simplifier le mapping des champs.

## Questions à enregistrer et visualisations

| Fichier | Nom conseillé dans Metabase | Visualisation |
|---|---|---|
| `01_kpi_chiffre_affaires.sql` | KPI — Chiffre d'affaires (MAD) | Nombre |
| `02_kpi_commandes_valides.sql` | KPI — Commandes valides | Nombre |
| `03_kpi_panier_moyen.sql` | KPI — Panier moyen (MAD) | Nombre |
| `04_kpi_conversion_globale.sql` | KPI — Conversion globale (%) | Nombre |
| `05_kpi_clients_acheteurs.sql` | KPI — Clients acheteurs identifiés | Nombre |
| `06_ca_mensuel.sql` | Ventes — Évolution mensuelle du CA | Courbe |
| `07_ca_par_canal.sql` | Acquisition — CA par canal | Barres horizontales |
| `08_ca_par_appareil.sql` | Acquisition — CA par appareil | Barres horizontales |
| `09_revenu_par_categorie.sql` | Produits — Revenu net par catégorie | Barres horizontales |
| `10_funnel_conversion.sql` | Conversion — Funnel des sessions | Funnel si disponible, sinon barres ordonnées |
| `11_cohortes_retention.sql` | Clients — Cohortes et rétention M+1 à M+3 | Tableau / tableau croisé si pratique |
| `12_comparaison_2025_vs_2024.sql` | Ventes — Comparaison mensuelle 2025 vs 2024 | Barres groupées ou courbes à deux séries |
| `13_taux_annulation.sql` | KPI complémentaire — Taux d'annulation | Nombre (sur `taux_annulation_pct`) |
| `14_marge_brute_estimee.sql` | KPI complémentaire — Marge brute estimée | Nombre (sur `marge_brute_estimee_mad`) |

## Connexions recommandées des filtres du dashboard

Les filtres du dashboard ne doivent être reliés qu'aux cartes dont le périmètre est cohérent.

| Filtre du dashboard | Cartes à connecter | Interprétation |
|---|---|---|
| Période | KPI CA, commandes, panier, acheteurs, CA mensuel, CA par canal, CA par appareil, revenu par catégorie, annulation, marge | Date de commande ; pour conversion/funnel, relier à `periode_sessions` (date de session) |
| Canal d'acquisition | KPI financiers, CA mensuel, CA par canal, CA par appareil, revenu catégorie, annulation, marge ; conversion/funnel avec le champ session correspondant | Canal enregistré sur la commande ou la session selon le KPI |
| Appareil | KPI financiers, CA mensuel, CA par canal, CA par appareil, revenu catégorie, annulation, marge ; conversion/funnel avec le champ session correspondant | Appareil enregistré sur la commande ou la session |
| Catégorie | Revenu net par catégorie et marge brute estimée | Filtre produit ; ne pas le connecter aux KPI de CA total de commande, car une commande mult catégorie inclut des produits hors catégorie et des frais de livraison |

### Cartes volontairement non reliées à certains filtres

- **Cohortes** : ne pas relier le filtre de période général. La cohorte doit rester fondée sur la première commande valide historique. Filtrer les commandes avant de calculer la première commande changerait artificiellement l'appartenance à la cohorte.
- **Comparaison 2025 vs 2024** : la fenêtre 2024–2025 est fixée dans la requête pour garantir une comparaison annuelle cohérente ; canal et appareil restent filtrables.
- **Funnel** : pas de filtre catégorie. Les sessions sans commande n'ont pas de catégorie de produit fiable à attribuer ; les filtrer par catégorie biaiserait le funnel.

Un filtre Canal connecté à la carte « CA par canal », ou Appareil connecté à « CA par appareil », réduit naturellement le graphique aux valeurs sélectionnées. C'est utile pour le focus, mais laisser le filtre vide conserve la comparaison complète.

## Paramétrage d'un Field Filter dans Metabase

Pour chaque variable :

- `Variable type` : **Field Filter**.
- `Field to map to` : choisir exactement le champ du tableau ci-dessus.
- `Required` : désactivé.
- Type de widget : Date pour les dates ; liste déroulante pour canal, appareil et catégorie.

Les requêtes utilisent les noms de tables sans alias. Si une modification future introduit un alias SQL, il faudra renseigner le champ `Table and field alias` de Metabase conformément à la documentation des Field Filters.

## Test obligatoire avant enregistrement

Pour chaque question, tester :

1. Aucun filtre : retrouver les valeurs de référence connues (pour les KPI, les valeurs sans filtre de Mission 2).
2. Un filtre isolé : vérifier que le résultat change conformément au périmètre.
3. Plusieurs filtres combinés : vérifier que les résultats sont cohérents.
4. Valeur sans résultat : vérifier que Metabase affiche proprement l'absence de données.

Ne pas comparer directement le CA par catégorie au CA global : le premier est au grain ligne produit et exclut les frais de livraison ; le second est au grain commande et inclut les frais de livraison.
