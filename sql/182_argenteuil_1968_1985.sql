-- ============================================================================
-- histgis — 182_argenteuil_1968_1985.sql : Argenteuil en trois fractions de
--           1968 à 1985
--
--   psql -d histgis -f sql/182_argenteuil_1968_1985.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/182_argenteuil_1968_1985.sql
--
-- ACCORD D'ADRIEN, 9 décembre 2026 (point 5) et règle du 13 octobre.
-- Entrée 255 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCES : décret 67-593 (n° 14-16) : Argenteuil-Nord, Argenteuil-Centre et
-- une part de la ville au canton de Bezons ; décret 76-78 (art. 9) :
-- Argenteuil-Est (ex-Nord), Argenteuil-Centre, Argenteuil-Bezons ; 85-153 :
-- Nord (9501), Est (9502), Ouest (9536), Bezons seule (9504).
--
-- LES UNITÉS, par la règle du 13 octobre, mesurées le 9 décembre en découpant
-- la commune par les lignes `95018-1967-*`, `-1976-*` et `-1985-*` (essai
-- annulé) : Centre 1976 → 9501 Nord de 1985 (636,8 ha sur 815,9) ; Est 1976
-- → 9502 Est (640,0 sur 640,0) ; Nord 1968 = Est 1976 par le décret → 9502 ;
-- Centre 1968 → Centre 1976 → 9501 ; la part au canton de Bezons → 9504.
--
-- AVANT : l'atome 1196 sans canton du 1964-03-08 au 1985-03-10.
-- APRÈS : `1196#9502`, `#9501`, `#9504` (créée par `181`) du 1968-01-01 au
-- 1985-03-10, et leurs noms. 1964-1968 reste vide : le régime n'est pas tracé
-- (`cartes/sorties/decoupes/95018_argenteuil/ETAT.md`).
-- Ancres datées dans `coupes_ville_ancres.csv` ; celles de 1985 (9501, 9502,
-- 9536), sans date jusqu'ici, sont datées 1985-2013 pour ne pas tomber dans
-- les morceaux de 1968-1985.
--
-- RÉVERSIBLE ET REJOUABLE : `p182_trace`. En fin de chaîne.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p182_trace (
    quoi text NOT NULL,                 -- membership_pose | unit_version_pose
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM unit_version v USING p182_trace t WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p182_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
TRUNCATE p182_trace;
\endif

DROP TABLE IF EXISTS t182_pose, t182_nom;
CREATE TEMP TABLE t182_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t182_pose VALUES
  ('1196#9502', '9502', '1968-01-01', '1985-03-10'),
  ('1196#9501', '9501', '1968-01-01', '1985-03-10'),
  ('1196#9504', '9504', '1968-01-01', '1985-03-10');
CREATE TEMP TABLE t182_nom (unit_id text, nom text, du date, au date);
INSERT INTO t182_nom VALUES
  ('9502', 'Argenteuil-Nord',   '1968-01-01', '1976-03-07'),
  ('9502', 'Argenteuil-Est',    '1976-03-07', '1985-03-10'),
  ('9501', 'Argenteuil-Centre', '1968-01-01', '1985-03-10'),
  ('9504', 'Bezons',            '1968-01-01', '1976-03-07'),
  ('9504', 'Argenteuil-Bezons', '1976-03-07', '1985-03-10');

\echo '=== Garde-fous (attendu : rien)'
SELECT 'atome absent' defaut, p.* FROM t182_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
SELECT 'déjà rattaché' defaut, m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
WHERE  split_part(m.atom_id, '#', 1) = '1196' AND m.niveau = 'canton'
  AND  m.periode && daterange('1968-01-01', '1985-03-10')
  AND  NOT EXISTS (SELECT 1 FROM p182_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);
SELECT 'nom déjà là' defaut, n.*, v.nom FROM t182_nom n JOIN unit_version v ON v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au)
WHERE  NOT EXISTS (SELECT 1 FROM p182_trace t WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text);

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t182_pose RETURNING membership_id)
INSERT INTO p182_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t182_nom RETURNING unit_version_id)
INSERT INTO p182_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
\echo '=== Écrit'
SELECT quoi, count(*) FROM p182_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Recette : Argenteuil en 1970 et 1980 (attendu : 3 et 3)'
SELECT d::date, count(*) FROM unnest(ARRAY['1970-01-01','1980-01-01']::date[]) d
JOIN membership m ON m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) = '1196' AND m.periode @> d
GROUP BY 1 ORDER BY 1;
