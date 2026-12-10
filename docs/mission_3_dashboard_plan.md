# Mission 3 — Plan de construction du dashboard Metabase

## Objectif officiel

Créer une collection « Projet – Pilotage e-commerce – Équipe SpaceData », enregistrer des questions explicites, puis construire un dashboard organisé en trois zones : Synthèse exécutive, Acquisition & conversion, Clients & rétention. Le dashboard doit comporter au minimum cinq KPI, quatre visualisations et des filtres dynamiques période, canal, catégorie et appareil.

## Ordre conseillé de construction

### Étape 1 — Collection

Créer dans Metabase la collection `Projet – Pilotage e-commerce – Équipe SpaceData` (utiliser le nom de l'équipe SpaceData). Toutes les questions et le dashboard AtlasCart doivent y être sauvegardés.

### Étape 2 — Questions KPI

Créer et enregistrer les cinq cartes : CA, commandes valides, panier moyen, conversion globale et clients acheteurs identifiés. Utiliser une visualisation « Nombre » et préciser MAD ou % dans les noms/formats.

### Étape 3 — Questions analytiques

Créer les cartes : évolution mensuelle du CA, CA par canal, CA par appareil, revenu net par catégorie, funnel, cohortes, comparaison annuelle, taux d'annulation et marge brute estimée.

### Étape 4 — Dashboard

Nom conseillé : `AtlasCart — Pilotage e-commerce`.

- Zone 1 — Synthèse exécutive : cinq KPI en tête, sans jauges décoratives.
- Zone 2 — Acquisition & conversion : CA mensuel, CA par canal, CA par appareil, revenu par catégorie, funnel et comparaison annuelle.
- Zone 3 — Clients & rétention : matrice de cohortes et indicateur de rétention.

### Étape 5 — Filtres

Ajouter les quatre filtres globaux : période, canal d'acquisition, catégorie et appareil. Connecter chaque filtre uniquement aux cartes indiquées dans `database/metabase_questions/README.md`. Certains filtres se relient à des champs de commandes, d'autres à des champs de sessions : leurs correspondances sont volontairement séparées.

### Étape 6 — Tests fonctionnels

Tester chaque filtre seul puis en combinaison. Vérifier aussi qu'effacer un filtre restaure les valeurs sans filtre. Les cohortes restent non reliées au filtre de période général afin de préserver le calcul historique de la première commande valide.

## Direction visuelle — principes de Tufte

- Afficher le périmètre de dates et les unités.
- Limiter les couleurs ; ne pas coder une information uniquement par couleur.
- Préférer les courbes pour les séries temporelles et les barres ordonnées pour comparer les catégories.
- Présenter la rétention en tableau lisible ; distinguer les `NULL` (non observables) des vrais 0 %.
- Supprimer 3D, fonds décoratifs, quadrillages superflus et légendes répétitives.
- Chaque carte doit répondre à une question métier clairement formulée.
