-- AtlasCart BI | Chiffre d'affaires par type d'appareil
-- Dimension prise depuis commandes.device.
-- CA calculé hors commandes annulées.

WITH ca_appareil AS (
    SELECT
        device,
        SUM(montant_total) AS chiffre_affaires_mad,
        COUNT(*) AS nb_commandes_valides,
        COUNT(DISTINCT client_id) AS nb_clients_acheteurs
    FROM commandes
    WHERE statut_commande <> 'Annulée'
    GROUP BY device
)
SELECT
    device,
    chiffre_affaires_mad,
    nb_commandes_valides,
    nb_clients_acheteurs,
    ROUND(
        100.0 * chiffre_affaires_mad /
        NULLIF(SUM(chiffre_affaires_mad) OVER (), 0),
        2
    ) AS part_du_ca_pct
FROM ca_appareil
ORDER BY chiffre_affaires_mad DESC;
