-- AtlasCart BI | KPI exécutifs
-- Périmètre : commandes non annulées ; tous les enregistrements de sessions pour la conversion.
-- Règle du sujet : les commandes annulées sont exclues du CA et du panier moyen.
-- La conversion reste basée sur les sessions ayant atteint l'étape achat_effectue.

WITH commandes_valides AS (
    SELECT
        commande_id,
        client_id,
        montant_total
    FROM commandes
    WHERE statut_commande <> 'Annulée'
),
kpi_commandes AS (
    SELECT
        SUM(montant_total) AS chiffre_affaires_mad,
        COUNT(*) AS nb_commandes_valides,
        COUNT(DISTINCT client_id) AS nb_clients_acheteurs_identifies,
        SUM(montant_total) / NULLIF(COUNT(*), 0) AS panier_moyen_mad
    FROM commandes_valides
),
kpi_sessions AS (
    SELECT
        COUNT(*) AS nb_sessions,
        COUNT(*) FILTER (WHERE achat_effectue) AS nb_sessions_avec_achat
    FROM sessions
)
SELECT
    k.chiffre_affaires_mad,
    k.nb_commandes_valides,
    k.nb_clients_acheteurs_identifies,
    ROUND(k.panier_moyen_mad, 2) AS panier_moyen_mad,
    s.nb_sessions,
    s.nb_sessions_avec_achat,
    ROUND(100.0 * s.nb_sessions_avec_achat / NULLIF(s.nb_sessions, 0), 2)
        AS taux_conversion_global_pct
FROM kpi_commandes k
CROSS JOIN kpi_sessions s;
