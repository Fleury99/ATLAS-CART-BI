-- AtlasCart BI | Graphique : CA par canal d'acquisition
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    canal_acquisition,
    SUM(montant_total)::numeric(14,2) AS chiffre_affaires_mad,
    COUNT(*)::bigint AS nb_commandes_valides,
    ROUND(
        100.0 * SUM(montant_total) /
        NULLIF(SUM(SUM(montant_total)) OVER (), 0),
        2
    ) AS part_du_ca_pct
FROM commandes
WHERE statut_commande <> 'Annulée'
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]]
GROUP BY canal_acquisition
ORDER BY chiffre_affaires_mad DESC;
