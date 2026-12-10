-- AtlasCart BI | Comparaison mensuelle 2025 vs 2024
-- CA = somme de montant_total hors commandes annulées.
-- Une base 2024 absente ou égale à zéro produit une variation en pourcentage NULL,
-- et un statut explicite au lieu d'une division trompeuse.

WITH ca_mensuel AS (
    SELECT
        EXTRACT(YEAR FROM date_commande)::integer AS annee,
        EXTRACT(MONTH FROM date_commande)::integer AS numero_mois,
        SUM(montant_total) AS ca_mad
    FROM commandes
    WHERE statut_commande <> 'Annulée'
      AND date_commande >= TIMESTAMP '2024-01-01 00:00:00'
      AND date_commande <  TIMESTAMP '2026-01-01 00:00:00'
    GROUP BY
        EXTRACT(YEAR FROM date_commande)::integer,
        EXTRACT(MONTH FROM date_commande)::integer
),
mois AS (
    SELECT generate_series(1, 12) AS numero_mois
),
comparaison AS (
    SELECT
        m.numero_mois,
        MAX(c.ca_mad) FILTER (WHERE c.annee = 2024) AS ca_2024_mad,
        MAX(c.ca_mad) FILTER (WHERE c.annee = 2025) AS ca_2025_mad
    FROM mois m
    LEFT JOIN ca_mensuel c
        ON c.numero_mois = m.numero_mois
    GROUP BY m.numero_mois
)
SELECT
    numero_mois,
    CASE numero_mois
        WHEN 1 THEN 'Janvier'
        WHEN 2 THEN 'Février'
        WHEN 3 THEN 'Mars'
        WHEN 4 THEN 'Avril'
        WHEN 5 THEN 'Mai'
        WHEN 6 THEN 'Juin'
        WHEN 7 THEN 'Juillet'
        WHEN 8 THEN 'Août'
        WHEN 9 THEN 'Septembre'
        WHEN 10 THEN 'Octobre'
        WHEN 11 THEN 'Novembre'
        WHEN 12 THEN 'Décembre'
    END AS mois,
    ca_2024_mad,
    ca_2025_mad,
    CASE
        WHEN ca_2024_mad IS NOT NULL AND ca_2025_mad IS NOT NULL
        THEN ca_2025_mad - ca_2024_mad
        ELSE NULL
    END AS variation_absolue_mad,
    CASE
        WHEN ca_2024_mad IS NOT NULL
         AND ca_2024_mad <> 0
         AND ca_2025_mad IS NOT NULL
        THEN ROUND(100.0 * (ca_2025_mad - ca_2024_mad) / ca_2024_mad, 2)
        ELSE NULL
    END AS variation_pourcentage,
    CASE
        WHEN ca_2024_mad IS NULL OR ca_2024_mad = 0
            THEN 'Base 2024 absente ou nulle'
        WHEN ca_2025_mad IS NULL
            THEN 'CA 2025 absent'
        ELSE 'Comparaison disponible'
    END AS statut_comparaison
FROM comparaison
ORDER BY numero_mois;
