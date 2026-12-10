-- AtlasCart BI | Carte KPI : panier moyen (MAD)
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    COALESCE(ROUND(AVG(montant_total), 2), 0)::numeric(14,2) AS panier_moyen_mad
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]];
