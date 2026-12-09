-- ============================================================================
-- histgis — 180_saint_maur_1968_1985.sql : Saint-Maur-des-Fossés en trois
--           fractions de 1968 à 1985
--
--   psql -d histgis -f sql/180_saint_maur_1968_1985.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/180_saint_maur_1968_1985.sql
--
-- ACCORD D'ADRIEN, 9 décembre 2026 (point 5 : Saint-Maur, Argenteuil, Cergy).
-- Entrée 250 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCE : décret 67-592 (n° 19-21) : Saint-Maur-Ouest (9424), Saint-Maur-
-- Centre (9423) et la partie sud-est de la ville au canton de Bonneuil-sur-
-- Marne (9403) ; le décret 76-77 ne touche pas Saint-Maur ; 84-1242 (art. 8)
-- fait de la partie sud-est le canton de Saint-Maur-La Varenne (9445) en 1985,
-- déjà en base.
--
-- AVANT : l'atome 33527 entier à Bonneuil (9403) du 1968-01-01 au 1976-03-07,
-- puis rien jusqu'au 1985-03-10.
-- APRÈS : `#9403` (créée par `181`), `#9423`, `#9424` du
-- 1968-01-01 au 1985-03-10 ; l'appartenance de canton de l'atome entier
-- (1968-1976) retirée. Lignes `94068-1968-*` (1968-1994), déjà écrites ;
-- ancre de `#9403` ajoutée à `coupes_ville_ancres.csv` (1968-1985), au point
-- de La Varenne.
--
-- La fraction `33527#9403` est créée par `181`, AVANT `98` (son ancre la
-- référence). RÉVERSIBLE ET REJOUABLE : `p180_trace`. En fin de chaîne.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p180_trace (
    quoi text NOT NULL,                 -- atom | membership_pose | ancien
    cle  text NOT NULL,
    atom_id text, unit_id text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p180_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p180_trace WHERE quoi = 'ancien';
TRUNCATE p180_trace;
\endif

DROP TABLE IF EXISTS t180_retire, t180_pose;
CREATE TEMP TABLE t180_retire AS
SELECT membership_id, atom_id, unit_id, valid_from, valid_to FROM membership
WHERE  atom_id = '33527' AND niveau = 'canton' AND unit_id = '9403'
  AND  valid_from >= '1968-01-01' AND valid_to <= '1976-03-07';

CREATE TEMP TABLE t180_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t180_pose VALUES
  ('33527#9403', '9403', '1968-01-01', '1985-03-10'),
  ('33527#9423', '9423', '1968-01-01', '1985-03-10'),
  ('33527#9424', '9424', '1968-01-01', '1985-03-10');

\echo '=== Retiré (attendu : 2, l''atome entier à Bonneuil 1968-1976)'
SELECT * FROM t180_retire ORDER BY valid_from;
\echo '=== Garde-fou : fractions déjà rattachées sur 1968-1985 (attendu : rien)'
SELECT m.* FROM membership m
WHERE  m.atom_id IN ('33527#9403', '33527#9423', '33527#9424') AND m.niveau = 'canton'
  AND  m.periode && daterange('1968-01-01', '1985-03-10')
  AND  NOT EXISTS (SELECT 1 FROM p180_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);

\if :{?appliquer}
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = '33527#9403')
  THEN RAISE EXCEPTION '33527#9403 absente : jouer 181 d''abord.'; END IF;
END $$;

INSERT INTO p180_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, valid_from, valid_to FROM t180_retire;
DELETE FROM membership m USING t180_retire r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t180_pose RETURNING membership_id)
INSERT INTO p180_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
\echo '=== Écrit'
SELECT quoi, count(*) FROM p180_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Recette : Saint-Maur au 1970 et au 1980 (attendu : 3 et 3)'
SELECT d::date, count(*) FROM unnest(ARRAY['1970-01-01','1980-01-01']::date[]) d
JOIN membership m ON m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) = '33527' AND m.periode @> d
GROUP BY 1 ORDER BY 1;
