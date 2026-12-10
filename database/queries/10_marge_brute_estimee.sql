-- AtlasCart BI | Estimation de marge brute sur les produits vendus
-- Revenu net ligne = quantité * prix unitaire historique * (1 - remise_pct / 100).
-- Coût des produits = quantité * cout_unitaire du catalogue.
-- Commandes annulées exclues.
-- Limite : il s'agit d'une marge brute estimée sur les produits, avant frais
-- d'exploitation, marketing, fiscalité et autres coûts non fournis.
-- Les frais de livraison ne sont pas intégrés à cette marge produit.

WITH lignes_valides AS (
    SELECT
        lc.quantite,
        lc.prix_unitaire,
        lc.remise_pct,
        p.cout_unitaire,
        lc.quantite * lc.prix_unitaire *
            (1 - lc.remise_pct / 100.0) AS revenu_net_ligne,
        lc.quantite * p.cout_unitaire AS cout_produits_ligne
    FROM lignes_commandes lc
    INNER JOIN commandes c
        ON c.commande_id = lc.commande_id
    INNER JOIN produits p
        ON p.produit_id = lc.produit_id
    WHERE c.statut_commande <> 'Annulée'
),
totaux AS (
    SELECT
        SUM(revenu_net_ligne) AS revenu_net_produits_mad,
        SUM(cout_produits_ligne) AS cout_produits_mad,
        SUM(revenu_net_ligne - cout_produits_ligne) AS marge_brute_estimee_mad
    FROM lignes_valides
)
SELECT
    revenu_net_produits_mad,
    cout_produits_mad,
    marge_brute_estimee_mad,
    ROUND(
        100.0 * marge_brute_estimee_mad /
        NULLIF(revenu_net_produits_mad, 0),
        2
    ) AS taux_marge_brute_estime_pct
FROM totaux;
