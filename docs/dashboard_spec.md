# Spécification cible du dashboard — à réaliser lors des missions BI

Le dashboard sera organisé en trois zones, conformément au sujet pédagogique.

## 1. Synthèse exécutive

KPI minimum :
- Chiffre d'affaires (MAD), hors commandes annulées.
- Nombre de commandes valides (non annulées selon la règle du sujet).
- Panier moyen.
- Taux de conversion global.
- Nombre de clients acheteurs identifiés.

## 2. Acquisition & conversion

- Évolution mensuelle du CA.
- CA par canal d'acquisition ou catégorie de produit.
- Funnel cumulatif : page produit, ajout panier, début checkout, achat.

## 3. Clients & rétention

- Cohortes fondées sur le mois de première commande valide.
- Rétention en M+1, M+2 et M+3.
- Les périodes non encore observables doivent être présentées comme non disponibles, jamais comme 0 %.

## Filtres obligatoires

- Période.
- Canal d'acquisition.
- Catégorie de produit.
- Appareil.

Chaque filtre doit être relié uniquement aux cartes dont le périmètre de données permet un filtrage cohérent. Les filtres doivent être testés individuellement et en combinaison.

## Principes de datavisualisation

Chaque visualisation doit répondre à une question métier. Justifier le type de graphique, limiter le bruit visuel, appliquer un ratio encre/données élevé, fournir contexte et unités et ne jamais encoder une information uniquement par la couleur. Aucun effet 3D ni décoration non informative.
