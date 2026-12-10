-- AtlasCart BI | Matrice des cohortes et rétention en M+1, M+2 et M+3
-- Cohorte = mois de première commande valide (statut différent de 'Annulée').
-- Client actif en M+n = au moins une commande valide pendant le mois exact M+n.
-- Une période située après le dernier mois couvert par les commandes est NULL
-- (non observable), et non 0 %.
-- La sortie est au format large : une ligne par cohorte et trois colonnes de rétention.

WITH commandes_valides AS (
    SELECT
        client_id,
        DATE_TRUNC('month', date_commande)::date AS mois_commande
    FROM commandes
    WHERE statut_commande <> 'Annulée'
),
premiere_commande AS (
    SELECT
        client_id,
        MIN(mois_commande) AS mois_cohorte
    FROM commandes_valides
    GROUP BY client_id
),
tailles_cohortes AS (
    SELECT
        mois_cohorte,
        COUNT(*) AS taille_cohorte
    FROM premiere_commande
    GROUP BY mois_cohorte
),
activite_mensuelle AS (
    SELECT DISTINCT
        client_id,
        mois_commande
    FROM commandes_valides
),
retours AS (
    SELECT
        pc.mois_cohorte,
        COUNT(DISTINCT m1.client_id) AS clients_actifs_m1,
        COUNT(DISTINCT m2.client_id) AS clients_actifs_m2,
        COUNT(DISTINCT m3.client_id) AS clients_actifs_m3
    FROM premiere_commande pc
    LEFT JOIN activite_mensuelle m1
        ON m1.client_id = pc.client_id
       AND m1.mois_commande = (pc.mois_cohorte + INTERVAL '1 month')::date
    LEFT JOIN activite_mensuelle m2
        ON m2.client_id = pc.client_id
       AND m2.mois_commande = (pc.mois_cohorte + INTERVAL '2 months')::date
    LEFT JOIN activite_mensuelle m3
        ON m3.client_id = pc.client_id
       AND m3.mois_commande = (pc.mois_cohorte + INTERVAL '3 months')::date
    GROUP BY pc.mois_cohorte
),
dernier_mois AS (
    SELECT MAX(mois_commande) AS dernier_mois_observe
    FROM commandes_valides
)
SELECT
    tc.mois_cohorte,
    tc.taille_cohorte,

    CASE
        WHEN (tc.mois_cohorte + INTERVAL '1 month')::date <= dm.dernier_mois_observe
        THEN COALESCE(r.clients_actifs_m1, 0)
        ELSE NULL
    END AS clients_actifs_m1,
    CASE
        WHEN (tc.mois_cohorte + INTERVAL '1 month')::date <= dm.dernier_mois_observe
        THEN ROUND(100.0 * COALESCE(r.clients_actifs_m1, 0) / NULLIF(tc.taille_cohorte, 0), 2)
        ELSE NULL
    END AS retention_m1_pct,

    CASE
        WHEN (tc.mois_cohorte + INTERVAL '2 months')::date <= dm.dernier_mois_observe
        THEN COALESCE(r.clients_actifs_m2, 0)
        ELSE NULL
    END AS clients_actifs_m2,
    CASE
        WHEN (tc.mois_cohorte + INTERVAL '2 months')::date <= dm.dernier_mois_observe
        THEN ROUND(100.0 * COALESCE(r.clients_actifs_m2, 0) / NULLIF(tc.taille_cohorte, 0), 2)
        ELSE NULL
    END AS retention_m2_pct,

    CASE
        WHEN (tc.mois_cohorte + INTERVAL '3 months')::date <= dm.dernier_mois_observe
        THEN COALESCE(r.clients_actifs_m3, 0)
        ELSE NULL
    END AS clients_actifs_m3,
    CASE
        WHEN (tc.mois_cohorte + INTERVAL '3 months')::date <= dm.dernier_mois_observe
        THEN ROUND(100.0 * COALESCE(r.clients_actifs_m3, 0) / NULLIF(tc.taille_cohorte, 0), 2)
        ELSE NULL
    END AS retention_m3_pct

FROM tailles_cohortes tc
LEFT JOIN retours r
    ON r.mois_cohorte = tc.mois_cohorte
CROSS JOIN dernier_mois dm
ORDER BY tc.mois_cohorte;
