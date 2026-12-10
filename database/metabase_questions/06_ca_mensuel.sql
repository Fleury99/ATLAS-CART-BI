-- AtlasCart BI | Graphique : évolution mensuelle du CA (MAD)
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    DATE_TRUNC('month', date_commande)::date AS mois,
    SUM(montant_total)::numeric(14,2) AS chiffre_affaires_mad
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]]
GROUP BY DATE_TRUNC('month', date_commande)::date
ORDER BY mois;
