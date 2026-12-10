-- AtlasCart BI | Chiffre d'affaires par canal d'acquisition
-- Dimension prise depuis commandes.canal_acquisition.
-- Le canal et l'appareil des commandes sont cohérents avec ceux des 395 sessions
-- reliées à une commande dans le jeu de données contrôlé.
-- CA calculé hors commandes annulées.

WITH ca_canal AS (
    SELECT
        canal_acquisition,
        SUM(montant_total) AS chiffre_affaires_mad,
        COUNT(*) AS nb_commandes_valides,
        COUNT(DISTINCT client_id) AS nb_clients_acheteurs
    FROM commandes
    WHERE statut_commande <> 'Annulée'
    GROUP BY canal_acquisition
)
SELECT
    canal_acquisition,
    chiffre_affaires_mad,
    nb_commandes_valides,
    nb_clients_acheteurs,
    ROUND(
        100.0 * chiffre_affaires_mad /
        NULLIF(SUM(chiffre_affaires_mad) OVER (), 0),
        2
    ) AS part_du_ca_pct
FROM ca_canal
ORDER BY chiffre_affaires_mad DESC;
