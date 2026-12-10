-- AtlasCart BI | Funnel cumulatif de conversion
-- Une session ayant acheté a également atteint les étapes précédentes.
-- Les achats sont comptés au niveau des sessions, même si la commande liée
-- a ensuite été annulée : le funnel mesure le comportement du parcours,
-- pas le CA reconnu.

WITH volumes AS (
    SELECT
        COUNT(*) AS sessions_totales,
        COUNT(*) FILTER (WHERE page_produit_vue) AS pages_produit_vues,
        COUNT(*) FILTER (WHERE ajout_panier) AS ajouts_panier,
        COUNT(*) FILTER (WHERE debut_checkout) AS debuts_checkout,
        COUNT(*) FILTER (WHERE achat_effectue) AS achats
    FROM sessions
),
etapes AS (
    SELECT 1 AS ordre, 'Page produit consultée'::text AS etape,
           pages_produit_vues::numeric AS sessions_atteintes,
           sessions_totales::numeric AS sessions_precedentes,
           NULL::numeric AS volume_precedent,
           sessions_totales::numeric AS sessions_totales
    FROM volumes

    UNION ALL

    SELECT 2, 'Ajout au panier',
           ajouts_panier::numeric, pages_produit_vues::numeric,
           pages_produit_vues::numeric, sessions_totales::numeric
    FROM volumes

    UNION ALL

    SELECT 3, 'Début du checkout',
           debuts_checkout::numeric, ajouts_panier::numeric,
           ajouts_panier::numeric, sessions_totales::numeric
    FROM volumes

    UNION ALL

    SELECT 4, 'Achat effectué',
           achats::numeric, debuts_checkout::numeric,
           debuts_checkout::numeric, sessions_totales::numeric
    FROM volumes
)
SELECT
    ordre,
    etape,
    sessions_atteintes::bigint AS sessions_atteintes,
    ROUND(100.0 * sessions_atteintes / NULLIF(sessions_totales, 0), 2)
        AS taux_sur_sessions_totales_pct,
    CASE
        WHEN ordre = 1 THEN NULL
        ELSE ROUND(100.0 * sessions_atteintes / NULLIF(sessions_precedentes, 0), 2)
    END AS conversion_depuis_etape_precedente_pct
FROM etapes
ORDER BY ordre;
