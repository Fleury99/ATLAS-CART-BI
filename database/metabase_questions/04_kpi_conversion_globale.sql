-- AtlasCart BI | Carte KPI : taux de conversion global (%)
-- Le funnel est mesuré sur les sessions, pas sur les commandes valides.
-- Field Filters : periode_sessions -> sessions.date_session
-- canal_sessions -> sessions.canal_acquisition
-- appareil_sessions -> sessions.device
SELECT
    COALESCE(
        ROUND(
            100.0 * COUNT(*) FILTER (WHERE achat_effectue)
            / NULLIF(COUNT(*), 0),
            2
        ),
        0
    ) AS taux_conversion_global_pct
FROM sessions
WHERE 1=1
[[AND {{periode_sessions}}]]
[[AND {{canal_sessions}}]]
[[AND {{appareil_sessions}}]];
