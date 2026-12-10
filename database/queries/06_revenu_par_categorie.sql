-- AtlasCart BI | Revenu net des lignes par catégorie de produit
-- Mesure calculée au grain ligne de commande :
-- quantité * prix unitaire de ligne * (1 - remise_pct / 100).
-- Les commandes annulées sont exclues.
-- Les frais de livraison ne sont pas ventilés par catégorie faute de règle d'allocation.
-- Ne pas sommer commandes.montant_total après cette jointure : cela dupliquerait
-- le total d'une commande ayant plusieurs lignes.

WITH lignes_valides AS (
    SELECT
        p.categorie,
        lc.commande_id,
        lc.quantite,
        lc.prix_unitaire,
        lc.remise_pct,
        (lc.quantite * lc.prix_unitaire *
         (1 - lc.remise_pct / 100.0)) AS revenu_net_ligne
    FROM lignes_commandes lc
    INNER JOIN commandes c
        ON c.commande_id = lc.commande_id
    INNER JOIN produits p
        ON p.produit_id = lc.produit_id
    WHERE c.statut_commande <> 'Annulée'
),
revenu_categorie AS (
    SELECT
        categorie,
        SUM(revenu_net_ligne) AS revenu_net_produits_mad,
        SUM(quantite) AS quantites_vendues,
        COUNT(*) AS nb_lignes,
        COUNT(DISTINCT commande_id) AS nb_commandes_valides
    FROM lignes_valides
    GROUP BY categorie
)
SELECT
    categorie,
    revenu_net_produits_mad,
    quantites_vendues,
    nb_lignes,
    nb_commandes_valides,
    ROUND(
        100.0 * revenu_net_produits_mad /
        NULLIF(SUM(revenu_net_produits_mad) OVER (), 0),
        2
    ) AS part_du_revenu_produits_pct
FROM revenu_categorie
ORDER BY revenu_net_produits_mad DESC;
