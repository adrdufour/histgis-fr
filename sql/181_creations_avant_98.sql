-- ============================================================================
-- histgis — 181_creations_avant_98.sql : les unités et fractions de `179` et
--           `180`, créées AVANT `98`
--
--   psql -d histgis -1 -v appliquer=1 -f sql/181_creations_avant_98.sql
--
-- `98` charge `cartes/coupes_ville_ancres.csv` avec une clé étrangère vers
-- `atom` : une ancre sur une fraction pas encore créée fait échouer tout `98`.
-- Or `179`, `180` et `182` modifient des appartenances que posent `137`, `144` et
-- d'autres passes jouées APRÈS `98`. Ils passent donc en fin de chaîne, et ce
-- qu'ils référencent naît ici, à la place de `175` :
--   * unités `C52-Saint-Dizier-Est` et `C54-Vandoeuvre-les-Nancy` (179) ;
--   * fractions `31223#C52-Saint-Dizier-Est` (sœur `31223#5225`, 179) et
--     `33527#9403` (sœur `33527#9423`, 180) ; `1196#9504` (sœur `1196#9501`,
--     182 : la part d'Argenteuil au canton de Bezons, 1968-1985).
-- Sans appartenance : une fraction sans canton n'est pas dessinée à part.
--
-- RÉVERSIBLE ET REJOUABLE : `p181_trace` ; ne recrée pas ce qui existe.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p181_trace (
    quoi text NOT NULL,      -- unit | atom
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t181_unit, t181_atom;
CREATE TEMP TABLE t181_unit (unit_id text, dep text, nom text);
INSERT INTO t181_unit VALUES
  ('C52-Saint-Dizier-Est',     '52', 'Saint-Dizier-Est'),
  ('C54-Vandoeuvre-les-Nancy', '54', 'Vandœuvre-lès-Nancy');
CREATE TEMP TABLE t181_atom (atom_id text, soeur text);
INSERT INTO t181_atom VALUES
  ('31223#C52-Saint-Dizier-Est', '31223#5225'),
  ('33527#9403',                 '33527#9423'),
  ('1196#9504',                  '1196#9501');

\echo '=== À créer (ce qui existe déjà est sauté)'
SELECT 'unit' quoi, unit_id cle, EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id) existe FROM t181_unit t
UNION ALL
SELECT 'atom', atom_id, EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id) FROM t181_atom t;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
  SELECT unit_id, 'canton', dep, unit_id, NULL, NULL, nom, true FROM t181_unit t
  WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
  RETURNING unit_id)
INSERT INTO p181_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
  INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
  SELECT t.atom_id, s.cassini, true, s.insee_geofla FROM t181_atom t JOIN atom s ON s.atom_id = t.soeur
  WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
  RETURNING atom_id)
INSERT INTO p181_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true FROM t181_atom t JOIN atom_geom g ON g.atom_id = t.soeur
WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = t.atom_id);

\echo '=== Trace'
SELECT quoi, count(*) FROM p181_trace GROUP BY 1 ORDER BY 1;
\endif
