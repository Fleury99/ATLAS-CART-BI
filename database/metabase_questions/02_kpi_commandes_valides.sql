-- AtlasCart BI | Carte KPI : nombre de commandes valides
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    COUNT(*)::bigint AS nb_commandes_valides
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]];
