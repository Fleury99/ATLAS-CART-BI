-- AtlasCart BI | Carte KPI complémentaire : marge brute estimée sur les produits
-- Hors commandes annulées et frais de livraison. Ce n'est pas le bénéfice net.
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
-- categorie -> produits.categorie
SELECT
    COALESCE(SUM(
        lignes_commandes.quantite * lignes_commandes.prix_unitaire
        * (1 - lignes_commandes.remise_pct / 100.0)
    ), 0)::numeric(14,2) AS revenu_net_produits_mad,
    COALESCE(SUM(lignes_commandes.quantite * produits.cout_unitaire), 0)::numeric(14,2)
        AS cout_produits_mad,
    COALESCE(SUM(
        lignes_commandes.quantite * lignes_commandes.prix_unitaire
        * (1 - lignes_commandes.remise_pct / 100.0)
        - lignes_commandes.quantite * produits.cout_unitaire
    ), 0)::numeric(14,2) AS marge_brute_estimee_mad,
    ROUND(
        100.0 * SUM(
            lignes_commandes.quantite * lignes_commandes.prix_unitaire
            * (1 - lignes_commandes.remise_pct / 100.0)
            - lignes_commandes.quantite * produits.cout_unitaire
        ) / NULLIF(SUM(
            lignes_commandes.quantite * lignes_commandes.prix_unitaire
            * (1 - lignes_commandes.remise_pct / 100.0)
        ), 0),
        2
    ) AS taux_marge_brute_estime_pct
FROM lignes_commandes
JOIN commandes
    ON commandes.commande_id = lignes_commandes.commande_id
JOIN produits
    ON produits.produit_id = lignes_commandes.produit_id
WHERE commandes.statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]]
[[AND {{categorie}}]];
