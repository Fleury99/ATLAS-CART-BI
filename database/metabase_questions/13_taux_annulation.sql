-- AtlasCart BI | Carte KPI complémentaire : taux d'annulation
-- Dénominateur : toutes les commandes (annulées + non annulées).
-- Field Filters : periode_commandes -> commandes.date_commande
-- canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
SELECT
    COUNT(*)::bigint AS nb_commandes_total,
    COUNT(*) FILTER (WHERE statut_commande = 'Annulée')::bigint AS nb_commandes_annulees,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE statut_commande = 'Annulée')
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_annulation_pct
FROM commandes
WHERE 1=1
[[AND {{periode_commandes}}]]
[[AND {{canal_acquisition}}]]
[[AND {{appareil}}]];
