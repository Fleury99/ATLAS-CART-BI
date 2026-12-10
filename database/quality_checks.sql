-- AtlasCart BI - contrôles de qualité documentés.
-- Exécuter depuis la racine du dépôt :
-- docker compose exec postgres psql -U atlas_admin -d atlas_cart_bi -f /workspace/database/quality_checks.sql

-- 1. Volumétrie de référence.
SELECT 'clients' AS table_name, COUNT(*) AS row_count FROM clients
UNION ALL SELECT 'produits', COUNT(*) FROM produits
UNION ALL SELECT 'sessions', COUNT(*) FROM sessions
UNION ALL SELECT 'commandes', COUNT(*) FROM commandes
UNION ALL SELECT 'lignes_commandes', COUNT(*) FROM lignes_commandes;

-- 2. Sessions sans client identifié : cas invité/anonyme attendu, à conserver.
SELECT COUNT(*) AS sessions_sans_client_identifie
FROM sessions
WHERE client_id IS NULL;

-- 3. Cohérence entre l'étape achat et la présence d'une commande.
SELECT COUNT(*) AS incoherences_achat_commande
FROM sessions
WHERE achat_effectue <> (commande_id IS NOT NULL);

-- 4. Respect du caractère cumulatif du funnel.
SELECT
    COUNT(*) FILTER (WHERE ajout_panier AND NOT page_produit_vue) AS panier_sans_vue_produit,
    COUNT(*) FILTER (WHERE debut_checkout AND NOT ajout_panier) AS checkout_sans_panier,
    COUNT(*) FILTER (WHERE achat_effectue AND NOT debut_checkout) AS achat_sans_checkout
FROM sessions;

-- 5. Commandes sans session correspondante.
SELECT COUNT(*) AS commandes_sans_session
FROM commandes c
LEFT JOIN sessions s ON s.commande_id = c.commande_id
WHERE s.session_id IS NULL;

-- 6. Vérification monétaire : revenu net des lignes + frais de livraison = total commande.
WITH totaux_lignes AS (
    SELECT
        commande_id,
        SUM(quantite * prix_unitaire * (1 - remise_pct / 100.0)) AS revenu_net_lignes,
        SUM(quantite * prix_unitaire * remise_pct / 100.0) AS remise_calculee
    FROM lignes_commandes
    GROUP BY commande_id
)
SELECT
    COUNT(*) AS commandes_testees,
    COUNT(*) FILTER (
        WHERE ROUND(t.revenu_net_lignes + c.frais_livraison, 2)
              <> ROUND(c.montant_total, 2)
    ) AS ecarts_total_commande,
    COUNT(*) FILTER (
        WHERE ROUND(t.remise_calculee, 2) <> ROUND(c.montant_remise, 2)
    ) AS ecarts_montant_remise
FROM commandes c
JOIN totaux_lignes t ON t.commande_id = c.commande_id;

-- 7. Commandes sans ligne de détail (toutes les commandes doivent avoir au moins une ligne).
SELECT COUNT(*) AS commandes_sans_ligne
FROM commandes c
LEFT JOIN lignes_commandes lc ON lc.commande_id = c.commande_id
WHERE lc.ligne_id IS NULL;

-- 8. Cohérence du prix unitaire de ligne avec le prix catalogue actuel.
SELECT COUNT(*) AS ecarts_prix_catalogue
FROM lignes_commandes lc
JOIN produits p ON p.produit_id = lc.produit_id
WHERE lc.prix_unitaire <> p.prix_unitaire;

-- 9. Statuts rencontrés dans le fichier source.
SELECT statut_commande, COUNT(*) AS nombre_commandes
FROM commandes
GROUP BY statut_commande
ORDER BY statut_commande;

-- 10. Audit des heures conservées dans les colonnes temporelles.
SELECT
    'sessions.date_session' AS colonne,
    COUNT(*) AS total,
    COUNT(*) FILTER (
        WHERE date_session::time <> TIME '00:00:00'
    ) AS avec_heure
FROM sessions
UNION ALL
SELECT
    'commandes.date_commande',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE date_commande::time <> TIME '00:00:00'
    )
FROM commandes;

-- 11. Inventaire des contraintes sur les cinq tables.
SELECT
    CASE contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'c' THEN 'CHECK'
        ELSE contype::text
    END AS type_contrainte,
    COUNT(*) AS nombre
FROM pg_constraint
WHERE conrelid IN (
    'public.clients'::regclass,
    'public.produits'::regclass,
    'public.sessions'::regclass,
    'public.commandes'::regclass,
    'public.lignes_commandes'::regclass
)
GROUP BY contype
ORDER BY type_contrainte;

-- 12. Inventaire des types et de la nullabilité déclarés dans le schéma public.
SELECT
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'clients', 'produits', 'sessions', 'commandes', 'lignes_commandes'
  )
ORDER BY table_name, ordinal_position;
