-- ============================================================================
-- histgis — 161_circo_isere_rhone_1973_corse_1978.sql : l'Isère et le Rhône de
--           1973 à 1986 (loi n° 72-522), la Corse de 1978 à 1986 (loi de 1975)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/161_circo_isere_rhone_1973_corse_1978.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/161_circo_isere_rhone_1973_corse_1978.sql
--   psql -d histgis -1 -v defaire=1 -f sql/161_circo_isere_rhone_1973_corse_1978.sql
--
-- LES SOURCES (téléchargées et lues le 29 novembre 2026 ; scans sans texte,
-- OCR tesseract gardé dans `circo/`) :
--   loi n° 72-522 du 29 juin 1972, texte définitif adopté par le Sénat le
--     15 juin 1972 (n° 107, `circo/loi_72_522_ocr.txt`), en vigueur « lors
--     des prochaines élections législatives » (1973). Tableau rectificatif :
--     Isère 5e « Bourgoin-Jallieu, Heyrieux, La Verpillière, Vienne-Nord,
--       Vienne-Sud (moins les communes autres que Vienne) » ; 6e « Beaurepaire,
--       La Côte-Saint-André, Roussillon, Roybon, Saint-Étienne-de-Saint-Geoirs,
--       Saint-Jean-de-Bournay, Vienne-Sud (communes autres que Vienne) » ; 7e
--       « Crémieu, Le Grand-Lemps, Morestel, Pont-de-Beauvoisin, Pont-de-Chéruy,
--       Saint-Geoire-en-Valdaine, La Tour-du-Pin, Virieu ». Les 1re à 4e ne
--       sont pas modifiées : celles de 1958.
--     Rhône 6e « Commune de Villeurbanne » ; 7e « Limonest, Neuville-sur-Saône,
--       Rillieux » ; 8e « L'Arbresle, Condrieu, Givors, Mornant, Saint-
--       Symphorien-sur-Coise, Vaugneray (moins les communes de Tassin-la-Demi-
--       Lune et Francheville) » ; 11e « Canton de Saint-Symphorien-d'Ozon,
--       communes de Saint-Fons, Vénissieux » ; 12e « Canton de Saint-Genis-
--       Laval ; commune de Tassin-la-Demi-Lune, commune de Francheville » ; 13e
--       « Canton de Meyzieux, communes de Bron, Vaulx-en-Velin ». Les 1re à 5e
--       (Lyon), 9e et 10e : celles de 1958.
--   loi de 1975, texte définitif adopté par le Sénat le 30 avril 1975 (n° 104,
--     `circo/loi_1975_corse_ocr.txt`), en vigueur aux élections générales
--     suivantes (1978). Corse-du-Sud 1re « Ajaccio[-I à V], Bastelica,
--     Celavo-Mezzana, Cruzini-Cinarca, les Deux-Sevi, les Deux-Sorru, Santa-
--     Maria-Siché, Zicavo » ; 2e « Bonifacio, Figari, Levie, Olmeto, Petreto-
--     Bicchisano, Porto-Vecchio, Sartène, Tallano-Scopamène ». Haute-Corse 1re
--     « Alto-di-Casaconi, Bastia[-I à V], Borgo, Campoloro-di-Moriani,
--     Capobianco, la Conca-d'Oro, Fiumalto-d'Ampugnani, le Haut-Nebbio, Sagro-
--     di-Santa-Giulia, San-Martino-di-Lota, Vescovato » ; 2e « Belgodère,
--     Bustanico, Calenzana, Calvi, Castifao-Morosaglia, Corte, Ghisoni,
--     L'Île-Rousse, Moïta-Verde, Niolu-Omessa, Orezza-Alesani, Prunelli-di-
--     Fiumorbo, Venaco, Vezzani ».
--
-- CRÉATION D'UNITÉS : 38-02@1973, 69-01 à 69-06@1973 (version [1973-01-01,
-- 1986-11-24)), 2A-02@1978 ([1978-01-01, 1986-11-24)) ; accord d'Adrien du
-- 29 novembre 2026.
--
-- LE GESTE. Les cantons sont ceux du 1972-06-29 (Isère, Rhône) et du
-- 1978-06-01 (Corse). Par commune : la circonscription du texte ; dans
-- l'Isère, hors des cantons cités, la circonscription de 1958 de la commune
-- (1re à 4e). Grenoble et Lyon, partagées, par fraction de canton (1958 :
-- Grenoble-Est 1re, Grenoble-Sud 2e, Grenoble-Nord 4e ; Lyon-12 1re, Lyon-2
-- et 6 2e, Lyon-3 et 4 3e, Lyon-7, 8, 11 4e, Lyon-9 5e), sur tout le régime
-- comme à Metz (`155`) : après le 1973-09-23 ces fractions sont celles des
-- cantons de 1973, à défaut de la coupe de 1958. La base mettait toutes les
-- fractions de Grenoble en 38-05@1973, ce que la loi exclut (la 5e ne
-- contient pas Grenoble) ; celles des cantons créés en 1973 (#3848, #3849,
-- #3857) restent ainsi, à recouper. Les rattachements du régime (unités @1973,
-- @1978) qui contredisent le texte sont reportés ; ailleurs on pose sur la
-- vie cantonale, là où il n'y a rien. Ajaccio, Bastia (1973-1982), le
-- canton de Prunelli (N2B366) et la commune 38158 (Grenoble-Sud, sans canton
-- de 1955 à 1985, passe `c54`) sont posés aussi sur l'atome entier, hors vie
-- cantonale.
--
-- Réversible : `p161_trace`. Rejouable. Après `160`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p161_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p161_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p161_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p161_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p161_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p161_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p161_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t161_unit;
CREATE TEMP TABLE t161_unit (unit_id text, dep text, nom text, du date);
INSERT INTO t161_unit VALUES
('38-02@1973', '38', 'Isère 2e circonscription', '1973-01-01'),
('69-01@1973', '69', 'Rhône 1re circonscription', '1973-01-01'),
('69-02@1973', '69', 'Rhône 2e circonscription', '1973-01-01'),
('69-03@1973', '69', 'Rhône 3e circonscription', '1973-01-01'),
('69-04@1973', '69', 'Rhône 4e circonscription', '1973-01-01'),
('69-05@1973', '69', 'Rhône 5e circonscription', '1973-01-01'),
('69-06@1973', '69', 'Rhône 6e circonscription', '1973-01-01'),
('2A-02@1978', '2A', 'Corse-du-Sud 2e circonscription', '1978-01-01');

-- canton cité -> circonscription
DROP TABLE IF EXISTS t161_canton;
CREATE TEMP TABLE t161_canton (canton text, circo text, jour date);
INSERT INTO t161_canton
SELECT c, k, DATE '1972-06-29' FROM (VALUES
 ('3804','38-05@1973'), ('3815','38-05@1973'), ('3837','38-05@1973'), ('3838','38-05@1973'),
 ('3802','38-06@1973'), ('3807','38-06@1973'), ('3824','38-06@1973'), ('3825','38-06@1973'),
 ('3826','38-06@1973'), ('3828','38-06@1973'), ('3839','38-06@1973'),
 ('3808','38-07@1973'), ('3811','38-07@1973'), ('3819','38-07@1973'), ('3821','38-07@1973'),
 ('3846','38-07@1973'), ('3827','38-07@1973'), ('3833','38-07@1973'), ('3843','38-07@1973'),
 ('6933','69-06@1973'), ('6934','69-06@1973'),
 ('6910','69-07@1973'), ('6925','69-07@1973'), ('6939','69-07@1973'),
 ('6903','69-08@1973'), ('6907','69-08@1973'), ('6908','69-08@1973'), ('6924','69-08@1973'),
 ('6928','69-08@1973'), ('6931','69-08@1973'), ('6951','69-08@1973'),
 ('6901','69-09@1973'), ('6906','69-09@1973'), ('6909','69-09@1973'), ('6927','69-09@1973'),
 ('6929','69-09@1973'), ('6930','69-09@1973'),
 ('6902','69-10@1973'), ('6904','69-10@1973'), ('6905','69-10@1973'), ('6923','69-10@1973'),
 ('6932','69-10@1973'),
 ('6938','69-11@1973'), ('6926','69-12@1973'), ('6937','69-13@1973')) v(c, k)
UNION ALL
SELECT c, k, DATE '1978-06-01' FROM (VALUES
 ('2001','2A-01@1978'), ('2A02','2A-01@1978'), ('2A06','2A-01@1978'), ('2A51','2A-01@1978'),
 ('2A35','2A-01@1978'), ('2A61','2A-01@1978'), ('2A48','2A-01@1978'), ('2A62','2A-01@1978'),
 ('2007','2A-02@1978'), ('2A70','2A-02@1978'), ('2A22','2A-02@1978'), ('2A30','2A-02@1978'),
 ('2A34','2A-02@1978'), ('2A40','2A-02@1978'), ('2A53','2A-02@1978'), ('2A55','2A-02@1978'),
 ('2B14','2B-01@1978'), ('2003','2B-01@1978'), ('2B08','2B-01@1978'), ('2B16','2B-01@1978'),
 ('2B42','2B-01@1978'), ('2B29','2B-01@1978'), ('2B39','2B-01@1978'), ('2B26','2B-01@1978'),
 ('2B09','2B-01@1978'), ('2B45','2B-01@1978'), ('2B59','2B-01@1978'),
 ('2B05','2B-02@1978'), ('2B54','2B-02@1978'), ('2B11','2B-02@1978'), ('2B12','2B-02@1978'),
 ('2B25','2B-02@1978'), ('2B17','2B-02@1978'), ('2B19','2B-02@1978'), ('2B20','2B-02@1978'),
 ('2B24','2B-02@1978'), ('2B10','2B-02@1978'), ('2B37','2B-02@1978'), ('2B41','2B-02@1978'),
 ('2B58','2B-02@1978'), ('2B60','2B-02@1978')) v(c, k);

-- communes nommées
DROP TABLE IF EXISTS t161_force;
CREATE TEMP TABLE t161_force (insee text, circo text);
INSERT INTO t161_force VALUES
('38544', '38-05@1973'),                            -- Vienne
('69244', '69-12@1973'), ('69089', '69-12@1973'),   -- Tassin, Francheville
('69029', '69-13@1973'), ('69256', '69-13@1973'),   -- Bron, Vaulx-en-Velin
('69199', '69-11@1973'), ('69259', '69-11@1973'),   -- Saint-Fons, Vénissieux
('69266', '69-06@1973'),                            -- Villeurbanne
-- sans canton en base au jour de référence (trous de 1955-1985 ou 1973-1982)
('2A004', '2A-01@1978'),                            -- Ajaccio
('2B033', '2B-01@1978'),                            -- Bastia
('2B366', '2B-02@1978'),                            -- canton de Prunelli-di-Fiumorbo
('38158', '38-02@1973');                            -- canton de Grenoble-Sud (2e, inchangée)

-- par commune : circonscription(s) des cantons du jour
DROP TABLE IF EXISTS t161_commune;
CREATE TEMP TABLE t161_commune AS
WITH par_canton AS (
    SELECT a.insee_geofla AS insee, array_agg(DISTINCT k.circo) AS c
    FROM   t161_canton k
    JOIN   membership m ON m.unit_id = k.canton AND m.niveau = 'canton' AND m.periode @> k.jour
    JOIN   atom a ON a.atom_id = m.atom_id
    WHERE  a.insee_geofla NOT IN ('38185', '69123')   -- Grenoble, Lyon : par fraction
      AND  a.insee_geofla <> '69299'   -- Colombier-Saugnieu : passée au Rhône, canton isérois en base jusqu'en 1982 ; laissée
    GROUP  BY 1
),
isere_1958 AS (   -- Isère hors cantons cités : 1re à 4e de 1958
    SELECT a.insee_geofla AS insee, array_agg(DISTINCT replace(c.unit_id, '@1958', '@1973')) AS c
    FROM   membership c JOIN atom a USING (atom_id)
    WHERE  c.niveau = 'circo' AND c.unit_id IN ('38-01@1958', '38-02@1958', '38-03@1958', '38-04@1958')
      AND  a.insee_geofla LIKE '38%' AND a.insee_geofla <> '38185'
    GROUP  BY 1
)
SELECT coalesce(f.insee, p.insee, i.insee) AS insee,
       coalesce(f.circo, CASE WHEN cardinality(p.c) = 1 THEN p.c[1] END,
                CASE WHEN p.insee IS NULL AND cardinality(i.c) = 1 THEN i.c[1] END) AS circo,
       p.c AS par_canton, i.c AS de_1958
FROM   par_canton p
FULL   JOIN isere_1958 i USING (insee)
FULL   JOIN t161_force f ON f.insee = coalesce(p.insee, i.insee);

-- régime de chaque unité
DROP TABLE IF EXISTS t161_regime;
CREATE TEMP TABLE t161_regime AS
SELECT unit_id, daterange(DATE '1973-01-01', DATE '1986-11-24') AS r FROM unit
 WHERE niveau = 'circo' AND unit_id ~ '^(38|69)-..@1973$'
UNION SELECT unit_id, daterange(DATE '1973-01-01', DATE '1986-11-24') FROM t161_unit WHERE du = DATE '1973-01-01'
UNION SELECT unit_id, daterange(DATE '1978-01-01', DATE '1986-11-24') FROM unit
 WHERE niveau = 'circo' AND unit_id ~ '^2[AB]-..@1978$'
UNION SELECT unit_id, daterange(DATE '1978-01-01', DATE '1986-11-24') FROM t161_unit WHERE du = DATE '1978-01-01';

-- atome -> circonscription, sur une fenêtre
DROP TABLE IF EXISTS t161_atome;
CREATE TEMP TABLE t161_atome AS
SELECT a.atom_id, k.circo, g.r AS fenetre
FROM   t161_commune k JOIN atom a ON a.insee_geofla = k.insee JOIN t161_regime g ON g.unit_id = k.circo
WHERE  k.circo IS NOT NULL
UNION ALL
SELECT m.atom_id, f.circo, daterange(DATE '1973-01-01', DATE '1986-11-24')
FROM   (VALUES ('3812','38-01@1973'), ('3813','38-04@1973'), ('3814','38-02@1973'),
               ('6922','69-01@1973'), ('6912','69-02@1973'), ('6916','69-02@1973'),
               ('6913','69-03@1973'), ('6914','69-03@1973'), ('6917','69-04@1973'),
               ('6918','69-04@1973'), ('6921','69-04@1973'), ('6919','69-05@1973')) f(canton, circo)
JOIN   membership m ON m.unit_id = f.canton AND m.niveau = 'canton' AND m.periode @> DATE '1972-06-29'
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla IN ('38185', '69123');

-- hors vie cantonale, sur l'atome entier, là où la commune n'a aucun canton
DROP TABLE IF EXISTS t161_hors;
CREATE TEMP TABLE t161_hors (atom_id text, circo text, du date, au date);
INSERT INTO t161_hors VALUES
('339',    '20-01@1958', '1973-09-23', '1978-01-01'), ('339',    '2A-01@1978', '1978-01-01', '1982-03-14'),
('2849',   '20-02@1958', '1973-09-23', '1978-01-01'), ('2849',   '2B-01@1978', '1978-01-01', '1982-03-14'),
('N2B366', '2B-02@1978', '1978-01-01', '1982-03-14'),
('13370',  '38-02@1958', '1958-01-01', '1973-01-01'), ('13370',  '38-02@1973', '1973-01-01', '1985-03-10');

-- reports : rattachements du régime contraires au texte, dans la fenêtre
DROP TABLE IF EXISTS t161_reclasse;
CREATE TEMP TABLE t161_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo AS neuf
FROM   t161_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode <@ x.fenetre
JOIN   t161_regime g ON g.unit_id = m.unit_id
WHERE  m.unit_id <> x.circo;

DROP TABLE IF EXISTS t161_pose;
CREATE TEMP TABLE t161_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t161_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(x.fenetre)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, r
FROM   t161_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t161_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p161_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(atom_id) INTO n, ex FROM (SELECT atom_id FROM t161_atome GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'ATOME DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    -- un rattachement à cheval sur la fenêtre qu'on voudrait reporter
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t161_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
      JOIN t161_regime g ON g.unit_id = m.unit_id
     WHERE m.unit_id <> x.circo AND m.periode && x.fenetre AND NOT m.periode <@ x.fenetre;
    IF n > 0 THEN RAISE EXCEPTION 'RATTACHEMENT À CHEVAL : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Communes sans circonscription déterminée (texte ambigu pour elles)'
SELECT insee, par_canton, de_1958 FROM t161_commune WHERE circo IS NULL ORDER BY 1;

\echo '=== Ce qui sera fait'
SELECT 'report ' || ancien || ' -> ' || neuf AS geste, count(*) FROM t161_reclasse GROUP BY 1
UNION ALL
SELECT 'pose ' || circo, count(*) FROM t161_pose WHERE NOT isempty(periode) GROUP BY 1
ORDER BY 1;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal',
       extract(year FROM du)::int, nom, false FROM t161_unit;
INSERT INTO p161_trace (quoi, cle) SELECT 'unit', unit_id FROM t161_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, DATE '1986-11-24' FROM t161_unit
    RETURNING unit_version_id)
INSERT INTO p161_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
INSERT INTO p161_trace (quoi, cle, ancien) SELECT 'reclasse', membership_id::text, ancien FROM t161_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t161_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t161_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p161_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p161_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription (38, 69, 2A, 2B, 20)'
SELECT d.jour, u.dep, count(*) AS atomes, string_agg(DISTINCT a.insee_geofla, ' ') AS insee
FROM   (VALUES (DATE '1973-06-01'), (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep IN ('38', '69', '2A', '2B', '20')
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : communes par circonscription au 1975-01-01 et au 1980-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.niveau = 'circo' AND (c.unit_id ~ '^(38|69)-..@1973$' AND c.periode @> DATE '1975-01-01'
                            OR c.unit_id ~ '^2[AB]-..@1978$' AND c.periode @> DATE '1980-01-01')
GROUP  BY 1 ORDER BY 1;

\endif
