-- AtlasCart BI - création du modèle relationnel et import initial des CSV.
-- Ce fichier est exécuté uniquement lors de la première initialisation du volume PostgreSQL.

CREATE TABLE clients (
    client_id        VARCHAR(10) PRIMARY KEY,
    prenom           TEXT NOT NULL,
    nom              TEXT NOT NULL,
    ville            TEXT NOT NULL,
    region           TEXT NOT NULL,
    date_inscription DATE NOT NULL,
    segment_client   TEXT NOT NULL
);

CREATE TABLE produits (
    produit_id    VARCHAR(10) PRIMARY KEY,
    nom_produit   TEXT NOT NULL,
    categorie     TEXT NOT NULL,
    prix_unitaire NUMERIC(12,2) NOT NULL CHECK (prix_unitaire >= 0),
    cout_unitaire NUMERIC(12,2) NOT NULL CHECK (cout_unitaire >= 0)
);

CREATE TABLE commandes (
    commande_id      VARCHAR(10) PRIMARY KEY,
    client_id        VARCHAR(10) NOT NULL REFERENCES clients(client_id),
    date_commande    TIMESTAMP NOT NULL,
    statut_commande  TEXT NOT NULL CHECK (
        statut_commande IN ('Livrée', 'Annulée', 'Expédiée', 'En préparation')
    ),
    canal_acquisition TEXT NOT NULL,
    device           TEXT NOT NULL,
    montant_remise   NUMERIC(12,2) NOT NULL CHECK (montant_remise >= 0),
    frais_livraison  NUMERIC(12,2) NOT NULL CHECK (frais_livraison >= 0),
    montant_total    NUMERIC(12,2) NOT NULL CHECK (montant_total >= 0)
);

CREATE TABLE sessions (
    session_id        VARCHAR(10) PRIMARY KEY,
    client_id         VARCHAR(10) REFERENCES clients(client_id),
    date_session      TIMESTAMP NOT NULL,
    canal_acquisition TEXT NOT NULL,
    device            TEXT NOT NULL,
    page_produit_vue  BOOLEAN NOT NULL,
    ajout_panier      BOOLEAN NOT NULL,
    debut_checkout    BOOLEAN NOT NULL,
    achat_effectue    BOOLEAN NOT NULL,
    commande_id       VARCHAR(10) UNIQUE REFERENCES commandes(commande_id),
    CHECK (NOT ajout_panier OR page_produit_vue),
    CHECK (NOT debut_checkout OR ajout_panier),
    CHECK (NOT achat_effectue OR debut_checkout),
    CHECK (achat_effectue = (commande_id IS NOT NULL))
);

CREATE TABLE lignes_commandes (
    ligne_id      VARCHAR(10) PRIMARY KEY,
    commande_id   VARCHAR(10) NOT NULL REFERENCES commandes(commande_id),
    produit_id    VARCHAR(10) NOT NULL REFERENCES produits(produit_id),
    quantite      INTEGER NOT NULL CHECK (quantite > 0),
    prix_unitaire NUMERIC(12,2) NOT NULL CHECK (prix_unitaire >= 0),
    remise_pct    NUMERIC(5,2) NOT NULL CHECK (remise_pct BETWEEN 0 AND 100)
);

-- Import des fichiers d'origine (UTF-8 avec BOM, séparateur point-virgule).
-- HEADER TRUE ignore la première ligne de chaque fichier.
COPY clients (
    client_id, prenom, nom, ville, region, date_inscription, segment_client
)
FROM '/data/clients.csv'
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8');

COPY produits (
    produit_id, nom_produit, categorie, prix_unitaire, cout_unitaire
)
FROM '/data/produits.csv'
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8');

COPY commandes (
    commande_id, client_id, date_commande, statut_commande, canal_acquisition,
    device, montant_remise, frais_livraison, montant_total
)
FROM '/data/commandes.csv'
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8');

COPY sessions (
    session_id, client_id, date_session, canal_acquisition, device,
    page_produit_vue, ajout_panier, debut_checkout, achat_effectue, commande_id
)
FROM '/data/sessions.csv'
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8');

COPY lignes_commandes (
    ligne_id, commande_id, produit_id, quantite, prix_unitaire, remise_pct
)
FROM '/data/lignes_commandes.csv'
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8');

-- Index utiles pour les jointures et analyses temporelles.
CREATE INDEX idx_commandes_client_id ON commandes(client_id);
CREATE INDEX idx_commandes_date_commande ON commandes(date_commande);
CREATE INDEX idx_sessions_client_id ON sessions(client_id);
CREATE INDEX idx_sessions_date_session ON sessions(date_session);
CREATE INDEX idx_lignes_commandes_commande_id ON lignes_commandes(commande_id);
CREATE INDEX idx_lignes_commandes_produit_id ON lignes_commandes(produit_id);

-- Metabase ne reçoit qu'un compte de lecture sur la base analytique.
GRANT USAGE ON SCHEMA public TO atlas_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO atlas_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO atlas_reader;
