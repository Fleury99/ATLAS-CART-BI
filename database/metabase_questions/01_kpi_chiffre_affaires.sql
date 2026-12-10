-- AtlasCart BI | Carte KPI : chiffre d'affaires (MAD)
-- À enregistrer comme question SQL native dans Metabase.
-- Variables à configurer en Field Filter :
-- periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    COALESCE(SUM(montant_total), 0)::numeric(14,2) AS chiffre_affaires_mad
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]];
