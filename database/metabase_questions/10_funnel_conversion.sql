-- AtlasCart BI | Graphique : funnel cumulatif des sessions
-- Les commandes ensuite annulées restent des achats dans le funnel comportemental.
-- Field Filters : periode_sessions -> sessions.date_session
-- canal_sessions -> sessions.canal_acquisition
-- appareil_sessions -> sessions.device
WITH volumes AS (
    SELECT
        COUNT(*) AS sessions_totales,
        COUNT(*) FILTER (WHERE page_produit_vue) AS pages_produit_vues,
        COUNT(*) FILTER (WHERE ajout_panier) AS ajouts_panier,
        COUNT(*) FILTER (WHERE debut_checkout) AS debuts_checkout,
        COUNT(*) FILTER (WHERE achat_effectue) AS achats
    FROM sessions
    WHERE 1=1
    [[AND {{periode_sessions}}]]
    [[AND {{canal_sessions}}]]
    [[AND {{appareil_sessions}}]]
),
etapes AS (
    SELECT 1 AS ordre, 'Page produit consultée'::text AS etape,
           pages_produit_vues::bigint AS sessions_atteintes,
           sessions_totales::numeric AS sessions_precedentes,
           sessions_totales::numeric AS sessions_totales
    FROM volumes
    UNION ALL
    SELECT 2, 'Ajout au panier', ajouts_panier::bigint,
           pages_produit_vues::numeric, sessions_totales::numeric
    FROM volumes
    UNION ALL
    SELECT 3, 'Début du checkout', debuts_checkout::bigint,
           ajouts_panier::numeric, sessions_totales::numeric
    FROM volumes
    UNION ALL
    SELECT 4, 'Achat effectué', achats::bigint,
           debuts_checkout::numeric, sessions_totales::numeric
    FROM volumes
)
SELECT
    ordre,
    etape,
    sessions_atteintes,
    ROUND(100.0 * sessions_atteintes / NULLIF(sessions_totales, 0), 2)
        AS taux_sur_sessions_totales_pct,
    CASE WHEN ordre = 1 THEN NULL
         ELSE ROUND(100.0 * sessions_atteintes / NULLIF(sessions_precedentes, 0), 2)
    END AS conversion_depuis_etape_precedente_pct
FROM etapes
ORDER BY ordre;
