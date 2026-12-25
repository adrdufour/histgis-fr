#!/usr/bin/env bash
# Charge les trames de l'Algérie, du Cameroun et de Madagascar, en EPSG:4326.
#
#   bash sql/charger_colonies.sh
#   HISTGIS_DSN="dbname=histgis" bash sql/charger_colonies.sh
#
# Tables de travail seulement (`om_dza_src`, `om_cmr_src`, `om_mdg_src`) : rien
# n'entre dans `om_atom`, l'export ne les voit pas.
#
# Source : OCHA, « Subnational Administrative Boundaries » (COD-AB),
# data.humdata.org, CC BY-IGO, téléchargé le 25 décembre 2026 dans
# `sources/outremer/cod_ab_{dza,cmr,mdg}/`.
#   * Algérie, 1 541 communes (2023) : données OpenStreetMap publiées par le HCR,
#     donc ODbL à l'origine. Même traitement que la Polynésie
#     (voir charger_pacifique.sh) : cartes rendues, base non redistribuée.
#   * Cameroun, 360 arrondissements : Institut national de cartographie.
#   * Madagascar, 120 districts : BNGRC.
#
# CE SONT DES LIMITES ACTUELLES, pas celles de 1945-1962.
# Le Cameroun est chargé entier ; `sous_mandat_britannique` marque le Nord-Ouest
# et le Sud-Ouest, qui n'ont jamais élu de député français.
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$RACINE/sources/outremer"
DSN="${HISTGIS_DSN:-dbname=histgis}"
command -v ogr2ogr >/dev/null || { echo "ogr2ogr absent — installer gdal-bin." >&2; exit 1; }

charge() { # pays, couche, table, champs
  local zip="$SRC/cod_ab_$1/$1_admin_boundaries.shp.zip"
  [[ -f "$zip" ]] || { echo "!! $zip absent (data.humdata.org, cod-ab-$1)." >&2; exit 1; }
  echo "=== $2 -> histgis.$3 ==="
  ogr2ogr -f PostgreSQL "PG:$DSN" "/vsizip/$zip/$2.shp" \
    -nln "histgis.$3" -nlt MULTIPOLYGON -overwrite \
    -lco GEOMETRY_NAME=geom -t_srs EPSG:4326 -select "$4" \
    --config PG_USE_COPY YES
}
charge dza dza_admin2 om_dza_src adm2_pcode,adm2_name,adm1_pcode,adm1_name
charge cmr cmr_admin3 om_cmr_src adm3_pcode,adm3_name,adm2_pcode,adm2_name,adm1_pcode,adm1_name
charge mdg mdg_admin2 om_mdg_src adm2_pcode,adm2_name,adm1_pcode,adm1_name

psql "$DSN" -v ON_ERROR_STOP=1 -P pager=off <<'SQL'
SET search_path TO histgis, public;
ALTER TABLE om_cmr_src ADD COLUMN sous_mandat_britannique boolean
    GENERATED ALWAYS AS (adm1_name IN ('Nord-Ouest', 'Sud-Ouest')) STORED;
\echo '=== Vérification (attendu : 1541, 360, 120 ; SRID 4326 ; aucun code en double) ==='
SELECT 'om_dza_src' AS trame, count(*) AS n, count(DISTINCT adm2_pcode) AS codes,
       min(ST_SRID(geom)) AS srid, count(*) FILTER (WHERE NOT ST_IsValid(geom)) AS invalides,
       round(sum(ST_Area(geom::geography)) / 1e6) AS km2 FROM om_dza_src
UNION ALL
SELECT 'om_cmr_src', count(*), count(DISTINCT adm3_pcode), min(ST_SRID(geom)),
       count(*) FILTER (WHERE NOT ST_IsValid(geom)),
       round(sum(ST_Area(geom::geography)) / 1e6) FROM om_cmr_src
UNION ALL
SELECT 'om_mdg_src', count(*), count(DISTINCT adm2_pcode), min(ST_SRID(geom)),
       count(*) FILTER (WHERE NOT ST_IsValid(geom)),
       round(sum(ST_Area(geom::geography)) / 1e6) FROM om_mdg_src;
SQL
