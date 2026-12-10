-- AtlasCart BI | Taux d'annulation (indicateur complémentaire)
-- Dénominateur : toutes les commandes, annulées et non annulées.
-- Cet indicateur est distinct du périmètre de CA et de panier moyen.

SELECT
    COUNT(*) AS nb_commandes_total,
    COUNT(*) FILTER (WHERE statut_commande = 'Annulée') AS nb_commandes_annulees,
    COUNT(*) FILTER (WHERE statut_commande <> 'Annulée') AS nb_commandes_non_annulees,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE statut_commande = 'Annulée')
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_annulation_pct
FROM commandes;
