-- ============================================================================
-- histgis — 151_circo_1958_unites_absentes.sql : les treize circonscriptions de
--           l'ordonnance n° 58-945 absentes de la base
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/151_circo_1958_unites_absentes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/151_circo_1958_unites_absentes.sql
--   psql -d histgis -1 -v defaire=1 -f sql/151_circo_1958_unites_absentes.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 ; voir
-- `149` et `circo/ordonnance_58_945.csv`. CRÉATION D'UNITÉS : accord d'Adrien
-- du 29 novembre 2026.
--
-- LES UNITÉS ET LEUR COMPOSITION (texte du JO) :
--   33-01  « Bordeaux-I (moins la commune de Bruges), Bordeaux-II »
--   33-02  « Bordeaux-III, Bordeaux-IV (moins la commune de Talence) »
--   33-03  « Bordeaux-V, Bordeaux-VI (moins la commune de Bègles) ; commune de
--          Talence »
--   37-01  « Communes de : Saint-Avertin, Saint-Pierre-des-Corps, Tours »
--   59-02  « Lille-Sud, Lille-Sud-Ouest »
--   67-01  « Strasbourg-Nord, Strasbourg-Sud » ; 67-02 « Strasbourg-Est,
--          Strasbourg-Ouest » (la base n'a, en 1958, que les fractions de
--          Strasbourg-Sud et -Ouest)
--   69-01  « Lyon-I, Lyon-XII » ; 69-02 « Lyon-II, Lyon-V, Lyon-VI » ;
--   69-03  « Lyon-III, Lyon-IV » ; 69-04 « Lyon-VII, Lyon-VIII, Lyon-XI » ;
--   69-05  « Lyon-IX, Lyon-X » (la base n'a pas, en 1958, les fractions de
--          Lyon-1, 5 et 10)
--   85-04  « Les Essarts, les Herbiers, Montaigu, Mortagne-sur-Sèvre, Palluau,
--          le Poiré-sur-Vie, Rocheservière, Saint-Fulgent »
-- Et, sur des unités existantes : Bruges en 33-05 et Bègles en 33-06
-- (« commune de Bruges », « commune de Bègles »), sans circonscription en base.
--
-- LE GESTE. Unités `NN-0K@1958`, uninominales, version [1958-01-01,
-- 1986-11-24) — [1958-01-01, 1973-01-01) dans le Rhône, comme ses autres
-- circonscriptions de 1958. Les huit cantons vendéens étaient en 85-01 (lecture
-- de l'atlas) : leurs rattachements à 85-01@1958 passent à 85-04@1958, bornes
-- inchangées. Ailleurs, les atomes n'avaient rien : on pose la circonscription
-- sur leur vie cantonale dans la fenêtre de l'unité, là où il n'y a rien.
--
-- Réversible : `p151_trace`. Rejouable. Après `150`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p151_trace (
    quoi   text NOT NULL,   -- unit | version | membership | reclasse
    cle    text NOT NULL,
    ancien text,
    pose   timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p151_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p151_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p151_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p151_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p151_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p151_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t151_unit;
CREATE TEMP TABLE t151_unit (unit_id text, dep text, nom text, fin date);
INSERT INTO t151_unit VALUES
('33-01@1958', '33', 'Gironde 1re circonscription', '1986-11-24'),
('33-02@1958', '33', 'Gironde 2e circonscription',  '1986-11-24'),
('33-03@1958', '33', 'Gironde 3e circonscription',  '1986-11-24'),
('37-01@1958', '37', 'Indre-et-Loire 1re circonscription', '1986-11-24'),
('59-02@1958', '59', 'Nord 2e circonscription',     '1986-11-24'),
('67-01@1958', '67', 'Bas-Rhin 1re circonscription', '1986-11-24'),
('67-02@1958', '67', 'Bas-Rhin 2e circonscription',  '1986-11-24'),
('69-01@1958', '69', 'Rhône 1re circonscription',   '1973-01-01'),
('69-02@1958', '69', 'Rhône 2e circonscription',    '1973-01-01'),
('69-03@1958', '69', 'Rhône 3e circonscription',    '1973-01-01'),
('69-04@1958', '69', 'Rhône 4e circonscription',    '1973-01-01'),
('69-05@1958', '69', 'Rhône 5e circonscription',    '1973-01-01'),
('85-04@1958', '85', 'Vendée 4e circonscription',   '1986-11-24');

-- Cantons entiers (atomes au 1958-12-01), sauf les communes retirées par le JO
DROP TABLE IF EXISTS t151_canton;
CREATE TEMP TABLE t151_canton (canton_id text, circo text, geste text, sauf text[]);
INSERT INTO t151_canton VALUES
('3308', '33-01@1958', 'comble', '{33075}'),    -- Bordeaux-1 moins Bruges
('3309', '33-01@1958', 'comble', '{}'),
('3310', '33-02@1958', 'comble', '{}'),
('3311', '33-02@1958', 'comble', '{33522}'),    -- Bordeaux-4 moins Talence
('3312', '33-03@1958', 'comble', '{}'),
('3313', '33-03@1958', 'comble', '{33039}'),    -- Bordeaux-6 moins Bègles
('5939', '59-02@1958', 'comble', '{}'),
('5941', '59-02@1958', 'comble', '{}'),
('6730', '67-01@1958', 'comble', '{}'),         -- Strasbourg-Sud
('6729', '67-02@1958', 'comble', '{}'),         -- Strasbourg-Ouest
('6922', '69-01@1958', 'comble', '{}'),         -- Lyon-12
('6912', '69-02@1958', 'comble', '{}'),
('6916', '69-02@1958', 'comble', '{}'),
('6913', '69-03@1958', 'comble', '{}'),
('6914', '69-03@1958', 'comble', '{}'),
('6917', '69-04@1958', 'comble', '{}'),
('6918', '69-04@1958', 'comble', '{}'),
('6921', '69-04@1958', 'comble', '{}'),
('6919', '69-05@1958', 'comble', '{}'),
('8506', '85-04@1958', 'reclasse', '{}'),       -- Les Essarts
('8508', '85-04@1958', 'reclasse', '{}'),       -- Les Herbiers
('8514', '85-04@1958', 'reclasse', '{}'),       -- Montaigu
('8515', '85-04@1958', 'reclasse', '{}'),       -- Mortagne
('8519', '85-04@1958', 'reclasse', '{}'),       -- Palluau
('8520', '85-04@1958', 'reclasse', '{}'),       -- Le Poiré-sur-Vie
('8522', '85-04@1958', 'reclasse', '{}'),       -- Rocheservière
('8525', '85-04@1958', 'reclasse', '{}');       -- Saint-Fulgent

-- Communes nommées par le JO (tous leurs atomes dans un canton du département
-- au 1958-12-01 : Tours y est coupée en cinq fractions)
DROP TABLE IF EXISTS t151_commune;
CREATE TEMP TABLE t151_commune (insee text, circo text);
INSERT INTO t151_commune VALUES
('33522', '33-03@1958'),   -- Talence
('33075', '33-05@1958'),   -- Bruges
('33039', '33-06@1958'),   -- Bègles
('37261', '37-01@1958'),   -- Tours
('37208', '37-01@1958'),   -- Saint-Avertin
('37233', '37-01@1958');   -- Saint-Pierre-des-Corps

DROP TABLE IF EXISTS t151_atome;
CREATE TEMP TABLE t151_atome AS
SELECT DISTINCT m.atom_id, c.circo, c.geste
FROM   t151_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT (coalesce(a.insee_geofla, '') = ANY (c.sauf))
UNION
SELECT DISTINCT a.atom_id, k.circo, 'comble'
FROM   t151_commune k
JOIN   atom a ON a.insee_geofla = k.insee
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01';

DROP TABLE IF EXISTS t151_reclasse;
CREATE TEMP TABLE t151_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo AS neuf
FROM   t151_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.unit_id = '85-01@1958'
WHERE  x.geste = 'reclasse';

DROP TABLE IF EXISTS t151_pose;
CREATE TEMP TABLE t151_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t151_atome x
JOIN   (SELECT unit_id, fin FROM t151_unit
        UNION ALL SELECT '33-05@1958', DATE '1986-11-24'
        UNION ALL SELECT '33-06@1958', DATE '1986-11-24') f ON f.unit_id = x.circo,
       unnest( (SELECT range_agg(c.periode) FROM membership c
                 WHERE c.atom_id = x.atom_id AND c.niveau = 'canton')
             * datemultirange(daterange(DATE '1958-01-01', f.fin))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'),
                        '{}'::datemultirange) ) r
WHERE  x.geste = 'comble';

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t151_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p151_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t151_canton c
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = c.canton_id
                        AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01');
    IF n > 0 THEN RAISE EXCEPTION 'CANTON SANS ATOME au 1958-12-01 : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(k.insee) INTO n, ex FROM t151_commune k
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = k.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE INTROUVABLE : %', ex; END IF;
    -- un atome, une seule circonscription
    SELECT count(*), min(atom_id) INTO n, ex
      FROM (SELECT atom_id FROM t151_atome GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'ATOME DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT x.circo, x.geste, count(DISTINCT x.atom_id) AS atomes,
       string_agg(DISTINCT x.atom_id, ' ') AS liste
FROM   t151_atome x GROUP BY 1, 2 ORDER BY 1;
SELECT 'reclasse' AS geste, count(*) FROM t151_reclasse
UNION ALL SELECT 'pose', count(*) FROM t151_pose WHERE NOT isempty(periode);

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t151_unit;
INSERT INTO p151_trace (quoi, cle) SELECT 'unit', unit_id FROM t151_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', fin FROM t151_unit
    RETURNING unit_version_id)
INSERT INTO p151_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

INSERT INTO p151_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t151_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t151_reclasse r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t151_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p151_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p151_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la liste qui ne sont pas, en 1960, dans la circonscription du JO (attendu : 0)'
SELECT x.atom_id, x.circo, string_agg(coalesce(c.unit_id, 'AUCUNE'), ', ') AS en_base
FROM   t151_atome x
LEFT   JOIN membership c ON c.atom_id = x.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
WHERE  EXISTS (SELECT 1 FROM membership k WHERE k.atom_id = x.atom_id AND k.niveau = 'canton'
                AND k.periode @> DATE '1960-01-01')
GROUP  BY 1, 2
HAVING bool_or(c.unit_id IS DISTINCT FROM x.circo)
ORDER  BY 2, 1;

\endif
