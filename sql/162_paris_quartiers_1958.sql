-- ============================================================================
-- histgis — 162_paris_quartiers_1958.sql : les six quartiers de Paris sans
--           circonscription de 1958 à 1986
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/162_paris_quartiers_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/162_paris_quartiers_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/162_paris_quartiers_1958.sql
--
-- LE CONSTAT (29 novembre 2026). Six atomes de quartier entiers ont un canton
-- de 1958 à 1986 et pas de circonscription : PQ46 (Picpus), PQ59 (Grenelle),
-- PQ66 (Plaine-Monceau), PQ68 (Épinettes), PQ70 (Clignancourt), PQ73 (la
-- Villette). Cinq d'entre eux sont COUPÉS par une rue dans l'ordonnance
-- n° 58-945 (JO du 14 octobre 1958, tableau de la Seine) et ont déjà leurs
-- fractions de 1958 (`101`, `circo/paris_fractions_quartier.csv` :
-- PQ46#58N et #58S, PQ59#58NE et #58SO, PQ66#58O et #58E, PQ70#58O et #58E,
-- PQ73#58SO et #58NE), chacune avec son canton et sa circonscription
-- V1958_1986#n. L'atome entier, qui porte AUSSI le canton sur la même
-- période, double ses fractions : c'est le cas que Batignolles (PQ67) ne
-- présente pas. Son canton de 1958-1986 est retiré (gardé dans la trace).
--
-- ÉPINETTES. Le JO : « 17e arrondissement (partie) : Épinettes, Batignolles
-- (partie située côté pair des rues Nollet et Darcet) » — le quartier entier
-- dans la même circonscription que Batignolles côté pair, V1958_1986#24
-- (PQ67#58E). La ligne de `circo/paris_decoupage.csv` qui met aussi les
-- Épinettes dans la 23e recopie la note sur Batignolles. PQ68 reçoit #24.
--
-- Réversible : `p162_trace`. Rejouable. Après `161`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p162_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p162_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p162_trace WHERE quoi = 'ancien';
TRUNCATE p162_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p162_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t162_retire;
CREATE TEMP TABLE t162_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id IN ('PQ46', 'PQ59', 'PQ66', 'PQ70', 'PQ73') AND m.niveau = 'canton'
  AND  m.valid_from = DATE '1958-01-01' AND m.valid_to = DATE '1986-11-24'
  AND  EXISTS (SELECT 1 FROM membership f WHERE f.atom_id LIKE m.atom_id || '#58%'
                AND f.niveau = 'canton' AND f.periode = m.periode AND f.unit_id = m.unit_id);

DROP TABLE IF EXISTS t162_pose;
CREATE TEMP TABLE t162_pose AS
SELECT 'PQ68'::text AS atom_id, 'V1958_1986#24'::text AS unit_id, r AS periode
FROM   unnest( coalesce((SELECT range_agg(periode) FROM membership WHERE atom_id = 'PQ68' AND niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
             - coalesce((SELECT range_agg(periode) FROM membership WHERE atom_id = 'PQ68' AND niveau = 'circo'), '{}'::datemultirange) ) r;

DO $$
BEGIN
    IF (SELECT count(*) FROM t162_retire) <> 5 AND NOT EXISTS (SELECT 1 FROM p162_trace) THEN
        RAISE EXCEPTION 'ATTENDU : 5 cantons de quartier entier doublant leurs fractions';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'V1958_1986#24') THEN
        RAISE EXCEPTION 'UNITÉ V1958_1986#24 INTROUVABLE';
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire canton' AS geste, atom_id, unit_id, valid_from, valid_to FROM t162_retire
UNION ALL
SELECT 'pose circo', atom_id, unit_id, lower(periode), upper(periode) FROM t162_pose WHERE NOT isempty(periode);

\if :{?appliquer}
INSERT INTO p162_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t162_retire;
DELETE FROM membership m USING t162_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', lower(periode), upper(periode) FROM t162_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p162_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p162_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de Paris à canton sans circonscription, 1958-1986 (attendu : rien)'
SELECT DISTINCT m.atom_id FROM membership m JOIN unit u USING (unit_id)
WHERE  u.dep = '75' AND m.niveau = 'canton' AND m.periode && daterange('1958-01-01', '1986-11-24')
  AND  EXISTS (SELECT 1 FROM unnest(ARRAY[DATE '1960-01-01', DATE '1970-01-01', DATE '1980-01-01']) d
                WHERE m.periode @> d AND NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                                                      AND c.niveau = 'circo' AND c.periode @> d));

\endif
