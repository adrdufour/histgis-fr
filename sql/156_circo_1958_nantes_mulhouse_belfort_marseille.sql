-- ============================================================================
-- histgis — 156_circo_1958_nantes_mulhouse_belfort_marseille.sql : Loire-
--           Atlantique, Haut-Rhin, Territoire de Belfort, Bouches-du-Rhône
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/156_circo_1958_nantes_mulhouse_belfort_marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/156_circo_1958_nantes_mulhouse_belfort_marseille.sql
--   psql -d histgis -1 -v defaire=1 -f sql/156_circo_1958_nantes_mulhouse_belfort_marseille.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 :
--   Loire-Atlantique (l. 1833) : 1re Nantes-I, II, III ; 2e Nantes-V, VI, VII ;
--     3e Bouaye, Nantes-IV, Vertou.
--   Haut-Rhin (l. 2719) : 1re Andolsheim, Colmar, [...] ; 4e « Mulhouse-Sud,
--     Mulhouse-Nord (moins communes rurales) » ; 5e « Habsheim, Huningue,
--     Sierentz, Mulhouse-Nord » (les communes rurales ; l'OCR répète « moins »).
--   Territoire de Belfort (l. 3880) : 1re « Belfort, moins les communes de
--     Bavilliers, Cravanche, Essert, Salbert » ; 2e Delle, Fontaine,
--     Giromagny, Rougemont-le-Château et ces quatre communes.
--   Bouches-du-Rhône (l. 822) : Marseille découpée par arrondissements
--     municipaux et bureaux de vote ; « commune d'Allauch » avec Aubagne et La
--     Ciotat (6e en base), « commune de Plan-de-Cuques » avec Roquevaire
--     (8e), Saintes-Maries-de-la-Mer avec Arles (11e).
--
-- CRÉATION D'UNITÉS : 44-01, 44-02, 68-04, 90-01@1958 ; accord d'Adrien du
-- 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- HAUT-RHIN. La base applique dès le 1958-04-20 la réforme des cantons de
-- Colmar et de Mulhouse (Colmar-Sud 6828, Mulhouse-Est 6829, -Ouest 6830,
-- Wittenheim 6827, sous des identifiants qui furent ceux des cantons du
-- Territoire avant 1871) ; l'ordonnance d'octobre parle encore des anciens
-- cantons. On pose donc par commune : Colmar et Sainte-Croix-en-Plaine
-- (ancien canton de Colmar) en 1re ; Mulhouse entière en 4e (Mulhouse-Sud
-- et la ville de Mulhouse-Nord) ; Kingersheim, Lutterbach, Pfastatt,
-- Reiningue, Richwiller, Wittenheim (communes rurales de Mulhouse-Nord) en
-- 5e. Les huit communes rurales de Mulhouse-Sud (Brunstatt, Bruebach,
-- Didenheim, Flaxlanden, Galfingue, Heimsbrunn, Morschwiller-le-Bas,
-- Zillisheim), que la lecture de l'atlas mettait en 5e, passent en 4e.
--
-- LE GESTE. Règle de `113` sur la vie cantonale de chaque atome, là où il n'a
-- aucune circonscription ; Nantes par fraction de canton (24557#4420 à
-- #4426). Marseille (fractions de canton, sans arrondissements en base)
-- n'est pas posée : il faut d'abord les arrondissements et les bureaux.
--
-- Réversible : `p156_trace`. Rejouable. Après `155`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p156_trace (
    quoi   text NOT NULL,   -- unit | version | membership | reclasse
    cle    text NOT NULL,
    ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p156_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p156_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p156_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p156_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p156_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p156_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t156_unit;
CREATE TEMP TABLE t156_unit (unit_id text, dep text, nom text);
INSERT INTO t156_unit VALUES
('44-01@1958', '44', 'Loire-Atlantique 1re circonscription'),
('44-02@1958', '44', 'Loire-Atlantique 2e circonscription'),
('68-04@1958', '68', 'Haut-Rhin 4e circonscription'),
('90-01@1958', '90', 'Territoire de Belfort 1re circonscription');

DROP TABLE IF EXISTS t156_commune;
CREATE TEMP TABLE t156_commune (insee text, circo text);
INSERT INTO t156_commune VALUES
('44190','44-03@1958'), ('44143','44-03@1958'),                       -- Saint-Sébastien (Nantes-IV), Rezé (Bouaye)
('44074','44-02@1958'), ('44162','44-02@1958'),                       -- Indre, Saint-Herblain (Nantes-VII)
('68066','68-01@1958'), ('68295','68-01@1958'),                       -- Colmar, Sainte-Croix-en-Plaine
('68224','68-04@1958'),                                               -- Mulhouse
('68055','68-04@1958'), ('68056','68-04@1958'), ('68070','68-04@1958'), ('68093','68-04@1958'),
('68101','68-04@1958'), ('68129','68-04@1958'), ('68218','68-04@1958'), ('68384','68-04@1958'),  -- rurales de Mulhouse-Sud
('68166','68-05@1958'), ('68195','68-05@1958'), ('68256','68-05@1958'), ('68267','68-05@1958'),
('68270','68-05@1958'), ('68376','68-05@1958'),                       -- rurales de Mulhouse-Nord
('90008','90-02@1958'), ('90029','90-02@1958'), ('90039','90-02@1958'), ('90092','90-02@1958'),  -- Bavilliers, Cravanche, Essert, Salbert
('13002','13-06@1958'), ('13075','13-08@1958'), ('13096','13-11@1958');  -- Allauch, Plan-de-Cuques, Saintes-Maries

-- le reste du canton de Belfort (au 1958-12-01) en 1re
INSERT INTO t156_commune
SELECT DISTINCT a.insee_geofla, '90-01@1958' FROM membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '9001' AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
  AND  a.insee_geofla NOT IN ('90008', '90029', '90039', '90092');

DROP TABLE IF EXISTS t156_atome;
CREATE TEMP TABLE t156_atome AS
SELECT a.atom_id, k.circo FROM t156_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES
  ('24557#4420','44-01@1958'), ('24557#4421','44-01@1958'), ('24557#4422','44-01@1958'),
  ('24557#4423','44-03@1958'),
  ('24557#4424','44-02@1958'), ('24557#4425','44-02@1958'), ('24557#4426','44-02@1958')) v(a, c);

-- Mulhouse-Sud rural : 5e en base, 4e au JO
DROP TABLE IF EXISTS t156_reclasse;
CREATE TEMP TABLE t156_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, '68-04@1958'::text AS neuf
FROM   membership m JOIN atom a USING (atom_id)
WHERE  a.insee_geofla IN ('68055','68056','68070','68093','68101','68129','68218','68384')
  AND  m.niveau = 'circo' AND m.unit_id = '68-05@1958';

DROP TABLE IF EXISTS t156_hors;
CREATE TEMP TABLE t156_hors (atom_id text, circo text, du date, au date);

DROP TABLE IF EXISTS t156_canton_pose;
CREATE TEMP TABLE t156_canton_pose (atom_id text, unit_id text, periode daterange);

DROP TABLE IF EXISTS t156_pose;
CREATE TEMP TABLE t156_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t156_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t156_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t156_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t156_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p156_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(k.insee) INTO n, ex FROM t156_commune k
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = k.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE INTROUVABLE : %', ex; END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t156_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo
       AND m.membership_id NOT IN (SELECT membership_id FROM t156_reclasse);
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p156_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t156_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t156_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS circo, '' AS base, count(*) AS atomes, 0 AS periodes FROM t156_reclasse
UNION ALL
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t156_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t156_unit;
INSERT INTO p156_trace (quoi, cle) SELECT 'unit', unit_id FROM t156_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t156_unit
    RETURNING unit_version_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
INSERT INTO p156_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t156_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t156_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t156_canton_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t156_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p156_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de 44, 68, 90 dans un canton mais sans circonscription (attendu : rien avant 1973)'
SELECT d.jour, u.dep, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep IN ('44', '68', '90')
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 2, 3;
\echo '=== Recette : communes par circonscription au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id ~ '^(44|68|90)-' AND c.unit_id LIKE '%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
