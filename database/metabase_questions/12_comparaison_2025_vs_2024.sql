-- AtlasCart BI | Graphique : comparaison mensuelle 2025 vs 2024
-- Période volontairement fixe (janvier 2024 - décembre 2025) pour préserver la comparaison.
-- Field Filters : canal_acquisition -> commandes.canal_acquisition
-- appareil -> commandes.device
WITH ca_mensuel AS (
    SELECT
        EXTRACT(YEAR FROM date_commande)::integer AS annee,
        EXTRACT(MONTH FROM date_commande)::integer AS numero_mois,
        SUM(montant_total) AS ca_mad
    FROM commandes
    WHERE statut_commande <> 'Annulée'
      AND date_commande >= TIMESTAMP '2024-01-01 00:00:00'
      AND date_commande < TIMESTAMP '2026-01-01 00:00:00'
      [[AND {{canal_acquisition}}]]
      [[AND {{appareil}}]]
    GROUP BY 1, 2
),
mois AS (
    SELECT generate_series(1, 12) AS numero_mois
),
comparaison AS (
    SELECT
        mois.numero_mois,
        MAX(ca_mensuel.ca_mad) FILTER (WHERE ca_mensuel.annee = 2024) AS ca_2024_mad,
        MAX(ca_mensuel.ca_mad) FILTER (WHERE ca_mensuel.annee = 2025) AS ca_2025_mad
    FROM mois
    LEFT JOIN ca_mensuel USING (numero_mois)
    GROUP BY mois.numero_mois
)
SELECT
    numero_mois,
    CASE numero_mois
        WHEN 1 THEN 'Janvier' WHEN 2 THEN 'Février' WHEN 3 THEN 'Mars'
        WHEN 4 THEN 'Avril' WHEN 5 THEN 'Mai' WHEN 6 THEN 'Juin'
        WHEN 7 THEN 'Juillet' WHEN 8 THEN 'Août' WHEN 9 THEN 'Septembre'
        WHEN 10 THEN 'Octobre' WHEN 11 THEN 'Novembre' WHEN 12 THEN 'Décembre'
    END AS mois,
    ca_2024_mad,
    ca_2025_mad,
    CASE WHEN ca_2024_mad IS NOT NULL AND ca_2025_mad IS NOT NULL
         THEN ca_2025_mad - ca_2024_mad END AS variation_absolue_mad,
    CASE WHEN ca_2024_mad IS NOT NULL AND ca_2024_mad <> 0 AND ca_2025_mad IS NOT NULL
         THEN ROUND(100.0 * (ca_2025_mad - ca_2024_mad) / ca_2024_mad, 2) END
         AS variation_pourcentage
FROM comparaison
ORDER BY numero_mois;
