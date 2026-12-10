-- AtlasCart BI | Graphique : revenu net des produits par catégorie
-- Grain : ligne de commande. Frais de livraison non ventilés.
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
-- categorie -> produits.categorie
SELECT
    produits.categorie,
    SUM(
        lignes_commandes.quantite * lignes_commandes.prix_unitaire
        * (1 - lignes_commandes.remise_pct / 100.0)
    )::numeric(14,2) AS revenu_net_produits_mad,
    SUM(lignes_commandes.quantite)::bigint AS quantites_vendues
FROM lignes_commandes
JOIN commandes
    ON commandes.commande_id = lignes_commandes.commande_id
JOIN produits
    ON produits.produit_id = lignes_commandes.produit_id
WHERE commandes.statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]]
[[AND {{categorie}}]]
GROUP BY produits.categorie
ORDER BY revenu_net_produits_mad DESC;
