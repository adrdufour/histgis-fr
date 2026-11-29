-- ============================================================================
-- histgis — 155_moselle_circo_1958.sql : les circonscriptions de 1958 de la
--           Moselle (ordonnance n° 58-945), Metz et Metz-Campagne compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/155_moselle_circo_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/155_moselle_circo_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/155_moselle_circo_1958.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 2186-2225), lu le 29 novembre
-- 2026. « Huit circonscriptions » :
--   1re  Ars, Metz-I, Metz-II, Metz-Campagne (partie située sur la rive
--        gauche de la Moselle)
--   2e   Metz-III, Metz-Campagne (partie située sur la rive droite de la
--        Moselle), Pange, Verny, Vigy
--   3e   Fontoy, Hayange, Moyeuvre-Grande ;  4e Cattenom, Metzervisse,
--        Sierck-les-Bains, Thionville ;  5e Boulay, Bouzonville, Faulquemont,
--        Saint-Avold ;  6e Forbach, Grostenquin, Sarralbe ;  7e Bitche,
--        Rohrbach, Sarreguemines, Volmunster ;  8e Albestroff, Château-Salins,
--        Delme, Dieuze, Fénétrange, Lorquin, Phalsbourg, Réchicourt, Sarrebourg,
--        Vic-sur-Seille
-- « Ars » est l'unité 5713 (Gorze en base), déjà en 1re. Toutes les
-- circonscriptions en base sont conformes au JO SAUF Metz-III, que la lecture
-- de l'atlas (« Metz-Ville », 1re) mettait en 1re : ses rattachements
-- (fractions #5719 de Metz, 1958-1973) passent en 2e.
--
-- METZ-CAMPAGNE, LES DEUX RIVES. Le JO ne nomme pas les communes. Aucune
-- source du disque ne les range ; la couche BD TOPO de Metz (`mz_eau`) ne
-- couvre pas le nord du canton et la Moselle y a plusieurs bras. Répartition
-- GÉOGRAPHIQUE (à confirmer par Gaudillère) :
--   rive droite (2e) : Montigny-lès-Metz et Augny (entre Moselle et Seille),
--     La Maxe, Hauconcourt, Saint-Julien-lès-Metz, Chieulles, Vantoux, Vany,
--     Mey, Borny, Vallières ;
--   rive gauche (1re) : les 26 autres (Woippy, Maizières, Hagondange,
--     Talange, Amnéville, Rombas, le Ban-Saint-Martin, Longeville, Moulins,
--     Scy-Chazelles, Plappeville, Lorry, Saulny, Amanvillers, Saint-Privat...).
--
-- LE GESTE. Règle de `113` : la circonscription du canton du 1958-12-01
-- jusqu'au 1986-11-24, posée sur la vie cantonale de chaque atome là où il
-- n'en a aucune ; Metz par fraction de canton (#5717, #5718 en 1re, #5719 en
-- 2e : après 1973 ces fractions sont celles des cantons de 1973, à défaut de
-- la coupe de 1958). Communes fusionnées de 1970-1973 et fractions de
-- Thionville, Forbach, Saint-Avold : la circonscription de leur canton. La
-- fraction de Racrange rattachée à Château-Salins de 1968 à 1973 (#5706, 8e
-- en base, comme son canton) n'est pas touchée.
-- Hors vie cantonale, sur l'atome (cantons de 1973 absents en base) :
-- Saint-Avold 1973-1985, Desseling, Roncourt, Vergaville après 1973,
-- Vergaville 1958-1968. Forbach, chef-lieu de canton, n'avait aucun canton
-- en base de 1955 à 1985 (passe `c54`) : il est remis dans le sien (5712) et
-- reçoit la 6e. Aucune unité créée.
--
-- Réversible : `p155_trace`. Rejouable. Après `154`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p155_trace (
    quoi   text NOT NULL,   -- membership | reclasse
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
DELETE FROM membership m USING p155_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p155_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p155_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p155_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t155_canton;
CREATE TEMP TABLE t155_canton (canton_id text, circo text);
INSERT INTO t155_canton VALUES
('5713','57-01@1958'), ('5720','57-01@1958'),
('5723','57-02@1958'), ('5733','57-02@1958'), ('5735','57-02@1958'),
('5711','57-03@1958'), ('5715','57-03@1958'), ('5722','57-03@1958'),
('5705','57-04@1958'), ('5721','57-04@1958'), ('5731','57-04@1958'), ('5732','57-04@1958'),
('5703','57-05@1958'), ('5704','57-05@1958'), ('5709','57-05@1958'), ('5727','57-05@1958'),
('5712','57-06@1958'), ('5714','57-06@1958'), ('5728','57-06@1958'),
('5702','57-07@1958'), ('5726','57-07@1958'), ('5730','57-07@1958'), ('5736','57-07@1958'),
('5701','57-08@1958'), ('5706','57-08@1958'), ('5707','57-08@1958'), ('5708','57-08@1958'),
('5710','57-08@1958'), ('5716','57-08@1958'), ('5724','57-08@1958'), ('5725','57-08@1958'),
('5729','57-08@1958'), ('5734','57-08@1958');

-- Metz-Campagne, rive droite
DROP TABLE IF EXISTS t155_exception;
CREATE TEMP TABLE t155_exception (insee text, circo text);
INSERT INTO t155_exception VALUES
('57480','57-02@1958'), ('57039','57-02@1958'), ('57452','57-02@1958'), ('57303','57-02@1958'),
('57616','57-02@1958'), ('57142','57-02@1958'), ('57693','57-02@1958'), ('57694','57-02@1958'),
('57467','57-02@1958'), ('57094','57-02@1958'), ('57688','57-02@1958');

DROP TABLE IF EXISTS t155_commune;
CREATE TEMP TABLE t155_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t155_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t155_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla <> '57463';

DROP TABLE IF EXISTS t155_atome;
CREATE TEMP TABLE t155_atome AS
SELECT a.atom_id, k.circo FROM t155_commune k JOIN atom a ON a.insee_geofla = k.insee
WHERE  a.atom_id <> '28536#5706'   -- Racrange, fraction à Château-Salins 1968-1973, 8e en base
UNION ALL
SELECT * FROM (VALUES
  ('22347#5717','57-01@1958'), ('22347#5718','57-01@1958'), ('22347#5719','57-02@1958'),
  ('11767#5717','57-01@1958'), ('11767#5718','57-01@1958'), ('11767#5719','57-02@1958'),
  ('14339#5712','57-06@1958'), ('14339#5751','57-06@1958')) v(a, c);   -- Forbach, fractions de 1985

-- Metz-III : reclassement
DROP TABLE IF EXISTS t155_reclasse;
CREATE TEMP TABLE t155_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, '57-02@1958'::text AS neuf
FROM   membership m
WHERE  m.atom_id IN ('22347#5719', '11767#5719') AND m.niveau = 'circo' AND m.unit_id = '57-01@1958';

DROP TABLE IF EXISTS t155_hors;
CREATE TEMP TABLE t155_hors (atom_id text, circo text, du date, au date);
INSERT INTO t155_hors VALUES
('14339', '57-06@1958', '1958-01-01', '1985-03-10'),   -- Forbach (canton posé ci-dessous)
('30616', '57-05@1958', '1973-09-23', '1985-03-10'),   -- Saint-Avold
('11743', '57-08@1958', '1973-09-23', '1986-11-24'),   -- Desseling (Réchicourt)
('29566', '57-01@1958', '1973-09-23', '1986-11-24'),   -- Roncourt (Metz-Campagne, rive gauche)
('39392', '57-08@1958', '1958-01-01', '1968-01-01'),   -- Vergaville (Dieuze)
('39392', '57-08@1958', '1973-09-23', '1986-11-24');

-- Forbach, chef-lieu de son canton, sans canton en base de 1955 à 1985
DROP TABLE IF EXISTS t155_canton_pose;
CREATE TEMP TABLE t155_canton_pose AS
SELECT '14339'::text AS atom_id, '5712'::text AS unit_id, r AS periode
FROM   unnest(datemultirange(daterange(DATE '1955-01-01', DATE '1985-03-10'))
              - coalesce((SELECT range_agg(periode) FROM membership
                           WHERE atom_id = '14339' AND niveau = 'canton'), '{}'::datemultirange)) r;

DROP TABLE IF EXISTS t155_pose;
CREATE TEMP TABLE t155_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t155_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t155_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t155_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t155_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t155_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t155_reclasse;
    IF n <> 2 AND NOT EXISTS (SELECT 1 FROM p155_trace) THEN
        RAISE EXCEPTION 'ATTENDU 2 rattachements de Metz-III en 1re, trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t155_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo
       AND m.membership_id NOT IN (SELECT membership_id FROM t155_reclasse);
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p155_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t155_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t155_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS circo, '' AS base, count(*) AS atomes, 0 AS periodes FROM t155_reclasse
UNION ALL
SELECT 'canton 5712', 'Forbach', 1, count(*) FROM t155_canton_pose WHERE NOT isempty(periode)
UNION ALL
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t155_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO p155_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t155_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t155_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t155_canton_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p155_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t155_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p155_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p155_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la Moselle dans un canton mais sans circonscription (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '57'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '57-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
