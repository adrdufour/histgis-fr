-- ============================================================================
-- histgis — 154_seine_maritime_circo_1958.sql : les circonscriptions de 1958 de
--           la Seine-Maritime (ordonnance n° 58-945), Rouen et Le Havre compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/154_seine_maritime_circo_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/154_seine_maritime_circo_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/154_seine_maritime_circo_1958.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 3300-3350), lu le 29 novembre
-- 2026. « Dix circonscriptions » :
--   1re  Darnétal, Rouen-II, Rouen-IV, Rouen-V
--   2e   Boos, Elbeuf, Grand-Couronne
--   3e   Rouen-I, Rouen-III, Rouen-VI, Sotteville-lès-Rouen
--   4e   Clères, Duclair, Maromme, Pavilly ;  5e Bolbec, Caudebec, [...]
--   6e   Le Havre-I, II, V, VI, Montivilliers (moins Gainneville,
--        Gonfreville-l'Orcher)
--   7e   Le Havre-III, IV ; communes de Gainneville, Gonfreville-l'Orcher
--   8e   [...] ;  9e Dieppe, Envermeu, Eu, Longueville, Offranville ;  10e [...]
-- Les cantons du Havre sont, depuis 1888, Le Havre-1 à 6 (chronologie,
-- 7 juillet 1888) ; la base nomme encore 7627-7629 « Nord, Sud, Est », mais
-- les ancres de la coupe 76351 (`cartes/coupes_ville.csv`) donnent : 1er =
-- 16833#7627, 2e #7628, 3e #7629, 4e #7630, 5e #7631, 6e #7632. Rouen :
-- 29752#7642 à #7647 = Rouen-1 à 6.
--
-- CRÉATION D'UNITÉS : 76-03@1958, 76-06@1958, 76-07@1958, absentes ; accord
-- d'Adrien du 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- LE GESTE. Règle de `113` : la circonscription du canton du 1958-12-01
-- jusqu'au 1986-11-24, posée sur la vie cantonale de chaque atome là où il
-- n'en a aucune. Communes entières des cantons de Dieppe (9e),
-- Grand-Couronne (Grand-Quevilly, 2e), Montivilliers, Sotteville et de
-- Sainte-Adresse (Le Havre-6) ; fractions de Rouen et du Havre une à une.
-- Le Havre n'a plus aucun canton en base après le 1964-01-28 (Le Havre-7,
-- décret du 28 janvier 1964) : ses six fractions de 1888 portent la
-- circonscription jusqu'en 1986, hors vie cantonale (la circonscription suit
-- les limites des cantons de 1958, que ces fractions décrivent).
-- Les seules circonscriptions de 1958 déjà en base pour ces communes
-- (Grand-Couronne, 2e) sont conformes au JO.
--
-- Réversible : `p154_trace`. Rejouable. Après `153`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p154_trace (
    quoi text NOT NULL,   -- unit | version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p154_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p154_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p154_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p154_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p154_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t154_unit;
CREATE TEMP TABLE t154_unit (unit_id text, nom text);
INSERT INTO t154_unit VALUES
('76-03@1958', 'Seine-Maritime 3e circonscription'),
('76-06@1958', 'Seine-Maritime 6e circonscription'),
('76-07@1958', 'Seine-Maritime 7e circonscription');

-- circonscription par défaut des cantons de 1958 traités ici
DROP TABLE IF EXISTS t154_canton;
CREATE TEMP TABLE t154_canton (canton_id text, circo text);
INSERT INTO t154_canton VALUES
('7614', '76-09@1958'),   -- Dieppe
('7626', '76-02@1958'),   -- Grand-Couronne
('7637', '76-06@1958'),   -- Montivilliers (reste)
('7651', '76-03@1958'),   -- Sotteville
('7632', '76-06@1958');   -- Le Havre-6 (Sainte-Adresse ; la ville par fraction)

-- communes nommées par le JO
DROP TABLE IF EXISTS t154_exception;
CREATE TEMP TABLE t154_exception (insee text, circo text);
INSERT INTO t154_exception VALUES
('76296', '76-07@1958'),   -- Gainneville
('76305', '76-07@1958');   -- Gonfreville-l'Orcher

DROP TABLE IF EXISTS t154_commune;
CREATE TEMP TABLE t154_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t154_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t154_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla NOT IN ('76351', '76540');

DROP TABLE IF EXISTS t154_atome;
CREATE TEMP TABLE t154_atome AS
SELECT a.atom_id, k.circo FROM t154_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES
  ('29752#7642', '76-03@1958'), ('29752#7643', '76-01@1958'), ('29752#7644', '76-03@1958'),
  ('29752#7645', '76-01@1958'), ('29752#7646', '76-01@1958'), ('29752#7647', '76-03@1958'),
  ('16833#7627', '76-06@1958'), ('16833#7628', '76-06@1958'), ('16833#7629', '76-07@1958'),
  ('16833#7630', '76-07@1958'), ('16833#7631', '76-06@1958'), ('16833#7632', '76-06@1958')) v(a, c);

-- hors vie cantonale : Le Havre après 1964
DROP TABLE IF EXISTS t154_hors;
CREATE TEMP TABLE t154_hors (atom_id text, circo text, du date, au date);
INSERT INTO t154_hors
SELECT a, c, DATE '1964-01-28', DATE '1986-11-24' FROM (VALUES
  ('16833#7627', '76-06@1958'), ('16833#7628', '76-06@1958'), ('16833#7629', '76-07@1958'),
  ('16833#7630', '76-07@1958'), ('16833#7631', '76-06@1958'), ('16833#7632', '76-06@1958')) v(a, c);

DROP TABLE IF EXISTS t154_pose;
CREATE TEMP TABLE t154_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t154_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t154_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t154_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p154_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t154_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t154_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t154_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t154_commune;
    IF n <> 38 AND NOT EXISTS (SELECT 1 FROM p154_trace) THEN
        RAISE EXCEPTION 'ATTENDU 38 communes (Rouen et Le Havre à part), trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t154_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo;
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p154_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t154_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t154_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t154_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', '76', split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t154_unit;
INSERT INTO p154_trace (quoi, cle) SELECT 'unit', unit_id FROM t154_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t154_unit
    RETURNING unit_version_id)
INSERT INTO p154_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t154_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p154_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p154_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la Seine-Maritime dans un canton mais sans circonscription (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '76'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '76-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
