-- AtlasCart BI | Carte KPI : clients acheteurs identifiés
-- Clients distincts ayant au moins une commande non annulée.
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    COUNT(DISTINCT client_id)::bigint AS nb_clients_acheteurs_identifies
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]];
