-- AtlasCart BI | Évolution mensuelle du chiffre d'affaires
-- CA = somme de commandes.montant_total, hors commandes annulées.
-- date_commande est conservée en TIMESTAMP dans les données sources ;
-- DATE_TRUNC permet une agrégation mensuelle sans altérer la colonne d'origine.

SELECT
    DATE_TRUNC('month', date_commande)::date AS mois,
    SUM(montant_total) AS chiffre_affaires_mad,
    COUNT(*) AS nb_commandes_valides,
    ROUND(SUM(montant_total) / NULLIF(COUNT(*), 0), 2) AS panier_moyen_mad
FROM commandes
WHERE statut_commande <> 'Annulée'
GROUP BY DATE_TRUNC('month', date_commande)::date
ORDER BY mois;
