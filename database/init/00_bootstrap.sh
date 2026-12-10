#!/bin/sh
set -eu

# Ce script est exécuté une seule fois par l'image officielle PostgreSQL,
# lors de l'initialisation d'un volume de données vierge.
: "${MB_DB_PASSWORD:?La variable MB_DB_PASSWORD est obligatoire}"
: "${BI_DB_PASSWORD:?La variable BI_DB_PASSWORD est obligatoire}"

psql \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 \
  --set=mb_password="$MB_DB_PASSWORD" \
  --set=bi_password="$BI_DB_PASSWORD" <<'SQL'
-- Base interne de Metabase : utilisateurs, questions, collections et dashboards.
CREATE ROLE metabase_app LOGIN PASSWORD :'mb_password';
CREATE DATABASE metabase_app OWNER metabase_app;

-- Compte en lecture seule utilisé par Metabase pour interroger les données BI.
CREATE ROLE atlas_reader LOGIN PASSWORD :'bi_password';
GRANT CONNECT ON DATABASE atlas_cart_bi TO atlas_reader;
SQL
