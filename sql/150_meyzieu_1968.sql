-- ============================================================================
-- histgis — 150_meyzieu_1968.sql : Décines-Charpieu, Genas et Jons au canton
--           (rhodanien) de Meyzieu de 1968 à 1982
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/150_meyzieu_1968.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/150_meyzieu_1968.sql
--   psql -d histgis -1 -v defaire=1 -f sql/150_meyzieu_1968.sql
--
-- LES SOURCES, lues le 29 novembre 2026 :
--   loi n° 67-1205 du 29 décembre 1967 (JO du 30, `jorf_txt/JORF_19671230_303_col.txt`
--   l. 493 sq.), art. 1er, 2° : « les communes de Décines-Charpieu, Chassieu,
--   Meyzieux, Gênas, Pusignan, Jonage et Jons (canton de Meyzieux,
--   département de l'Isère) » sont rattachées au Rhône ;
--   décret n° 68-168 du 21 février 1968 (JO du 22, `jorf_txt/JORF_19680222_44_col.txt`
--   l. 887 sq.), art. 2 : « Le canton de Meyzieux comprend en outre les
--   communes de Décines-Charpieu, Chassieu, Meyzieux, Gênas, Pusignan,
--   Jonage et Jons », avec Saint-Bonnet-de-Mure et Saint-Laurent-de-Mure.
--
-- LE TROU. La base pose bien le canton rhodanien de Meyzieu (6937) au
-- 1968-01-01 pour Chassieu, Meyzieu, Jonage, Pusignan et les deux Mure, mais
-- laisse Décines-Charpieu (11670), Genas (15242) et Jons (17891) dans le
-- canton ISÉROIS de Meyzieu (3817) jusqu'au 1982-03-14 : un canton de l'Isère
-- qui ne contient plus que trois communes du Rhône.
--
-- LE GESTE. Sur [1968-01-01, 1982-03-14), les trois atomes passent de 3817 à
-- 6937 (même date que leurs voisines). En 1982, Décines et Genas vont au
-- canton de Décines-Charpieu, Jons reste à Meyzieu : déjà en base.
-- Circonscription : 38-05@1958 jusqu'en 1973, posée par `149`.
--
-- Réversible : `p150_trace`. Rejouable. Après `149`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p150_trace (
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
DELETE FROM membership m USING p150_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p150_trace WHERE quoi = 'ancien';
TRUNCATE p150_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p150_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1968-01-01'', DATE ''1982-03-14'')'

DROP TABLE IF EXISTS t150_coupe;
CREATE TEMP TABLE t150_coupe AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, m.periode
FROM   membership m
WHERE  m.atom_id IN ('11670', '15242', '17891') AND m.niveau = 'canton'
  AND  m.unit_id = '3817' AND m.periode && :fen;

DROP TABLE IF EXISTS t150_pose;
CREATE TEMP TABLE t150_pose AS
SELECT c.atom_id, c.unit_id, r AS periode
FROM   t150_coupe c, unnest(datemultirange(c.periode) - datemultirange(:fen)) r
UNION ALL
SELECT c.atom_id, '6937', c.periode * :fen FROM t150_coupe c;

DO $$
BEGIN
    IF (SELECT count(DISTINCT atom_id) FROM t150_coupe) <> 3
       AND NOT EXISTS (SELECT 1 FROM p150_trace) THEN
        RAISE EXCEPTION 'ATTENDU : trois atomes au canton 3817 sur la fenêtre';
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT atom_id, unit_id, lower(periode) AS du, upper(periode) AS au FROM t150_pose ORDER BY 1, 3;

\if :{?appliquer}
INSERT INTO p150_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t150_coupe;
DELETE FROM membership m USING t150_coupe c WHERE m.membership_id = c.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t150_pose
    WHERE NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p150_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\endif

\echo '=== Recette : le canton de Meyzieu (6937) au 1970-01-01 (attendu : 9 communes)'
SELECT count(*) AS atomes, string_agg(a.insee_geofla, ' ' ORDER BY a.insee_geofla) AS insee
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '6937' AND m.niveau = 'canton' AND m.periode @> DATE '1970-01-01';

\endif
