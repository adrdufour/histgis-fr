-- ============================================================================
-- histgis — 152_lens_lievin_houdain_1941_1968.sql : les communes du bassin de
--           Lens restées sans canton de 1941 ou 1955 à 1968
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/152_lens_lievin_houdain_1941_1968.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/152_lens_lievin_houdain_1941_1968.sql
--   psql -d histgis -1 -v defaire=1 -f sql/152_lens_lievin_houdain_1941_1968.sql
--
-- LES SOURCES, lues le 29 novembre 2026 :
--   décret du 28 juin 1949 (`cog1954/tableau_a_1954.csv`, `cantons/
--     chronologie_cantonale.csv` l. 531) : « TCL Lens-Ouest -> Liévin » —
--     l'unité 6232, nommée Lens-Ouest en base, est le canton de LIÉVIN ;
--   recensement de 1954 (`c54_src`, nomenclature `cog1954/
--     nomenclature_brute_1954.csv` : « Liévin (1) ... 2 32 ») : canton 32 =
--     Liévin, Aix-Noulette, Angres, Bully, Grenay, Loos, Mazingarbe ; canton 28
--     (Houdain) avec Gouy-Servins et Servins ;
--   ordonnance n° 58-945 (JO du 14 octobre 1958) : les cantons de « Lens » et
--     de « Liévin », et Bouvigny-Boyeffles, Hersin-Coupigny, Sains-en-Gohelle,
--     Servins, Gouy-Servins parmi les communes du canton de Houdain (10e) ;
--   décret n° 62-5 du 10 janvier 1962 (JO du 11, `jorf_txt/
--     JORF_19620111_8_col.txt` l. 598 sq.) : « Les communes qui forment
--     actuellement les cantons de Carvin, Houdain, Lens et Liévin [...] sont
--     réparties en neuf cantons » ; Liévin-Nord-Ouest = « la partie de la
--     commune de Liévin située au Nord-Ouest [...] Et les communes de
--     Bully-les-Mines, Aix-Noulette, Bouvigny-Boyeffles, Hersin-Coupigny,
--     Sains-en-Gohelle, Servins et Gouy-en-Gohelle » ; Liévin-Nord, la partie
--     Nord-Est de Liévin avec Angres, Mazingarbe, Grenay, Nœux ; Lens divisée
--     entre Lens-Est, Lens-Nord-Est et Lens-Nord-Ouest. Effet au renouvellement
--     de 1964-03-08 (convention de `145`) ;
--   chronologie, 29 septembre 1975 : « Liévin-N.O. devient Bully-les-Mines »
--     — l'unité 6251 (Bully-les-Mines, en base dès 1968) EST Liévin-Nord-Ouest.
--
-- LES TROUS (base du 29 novembre 2026) :
--   Liévin (19510) : aucun canton de 1941 à 1968 ;
--   Aix-Noulette, Bully-les-Mines : aucun de 1955 à 1968 (le recensement de
--     1954 les a, mais la passe `c54` ne les a pas rattachés) ;
--   Bouvigny-Boyeffles, Gouy-Servins, Hersin-Coupigny, Sains-en-Gohelle,
--     Servins : aucun de 1955 à 1968 ;
--   Lens, fraction ouest (19196#6232) : coupée de 1904 au 1949-06-28
--     (`cartes/coupes_ville.csv`, 62498-1), sans canton de 1941 à 1949 ;
--   Lens #6249 et #6250, Liévin #6232 et #6251 : sans canton de 1964 à 1968.
--
-- LE GESTE (on ne pose que là où l'atome n'a aucun canton) :
--   Liévin entier        6232 [1941-01-01, 1964-03-08)
--   Lens #6232           6232 [1941-01-01, 1949-06-28)
--   Aix, Bully           6232 [1955-01-01, 1964-03-08), puis 6251 jusqu'en 1968
--   Bouvigny, Gouy, Hersin, Sains, Servins
--                        6228 [1955-01-01, 1964-03-08), puis 6251 jusqu'en 1968
--   Liévin #6232 → 6232, #6251 → 6251, Lens #6249 → 6249, #6250 → 6250
--                        [1964-03-08, 1968-01-01)
-- Lens entre 1949 et 1964 reste porté par la fraction #6231 (les fractions
-- ont la géométrie de la commune entière ; la coupe de 1964 en trois, et
-- celle de Liévin en deux, restent à tracer : les rues sont dans 62-5).
-- Les circonscriptions de ces communes sont posées par `153`.
--
-- Réversible : `p152_trace`. Rejouable. Après `151`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p152_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p152_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p152_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p152_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t152_voulu;
CREATE TEMP TABLE t152_voulu (atom_id text, unit_id text, du date, au date, motif text);
INSERT INTO t152_voulu VALUES
('19510',      '6232', '1941-01-01', '1964-03-08', 'Liévin, chef-lieu (1949) du canton 6232'),
('19196#6232', '6232', '1941-01-01', '1949-06-28', 'Lens, partie ouest (coupe 62498-1)'),
('326',        '6232', '1955-01-01', '1964-03-08', 'Aix-Noulette, canton 32 en 1954'),
('6276',       '6232', '1955-01-01', '1964-03-08', 'Bully-les-Mines, canton 32 en 1954'),
('5521',       '6228', '1955-01-01', '1964-03-08', 'Bouvigny-Boyeffles, Houdain (58-945, 62-5)'),
('15876',      '6228', '1955-01-01', '1964-03-08', 'Gouy-Servins, Houdain (1954, 58-945)'),
('17062',      '6228', '1955-01-01', '1964-03-08', 'Hersin-Coupigny, Houdain (58-945, 62-5)'),
('30208',      '6228', '1955-01-01', '1964-03-08', 'Sains-en-Gohelle, Houdain (58-945, 62-5)'),
('36215',      '6228', '1955-01-01', '1964-03-08', 'Servins, Houdain (1954, 58-945)'),
('326',        '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('6276',       '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('5521',       '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('15876',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('17062',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('30208',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('36215',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('19510#6251', '6251', '1964-03-08', '1968-01-01', 'Liévin, partie nord-ouest (62-5)'),
('19510#6232', '6232', '1964-03-08', '1968-01-01', 'Liévin, partie nord-est = Liévin-Nord (62-5)'),
('19196#6249', '6249', '1964-03-08', '1968-01-01', 'Lens, partie nord-est (62-5)'),
('19196#6250', '6250', '1964-03-08', '1968-01-01', 'Lens, partie nord-ouest (62-5)');

DROP TABLE IF EXISTS t152_pose;
CREATE TEMP TABLE t152_pose AS
SELECT v.atom_id, v.unit_id, v.motif, daterange(v.du, v.au) AS voulu, r AS periode
FROM   t152_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(v.atom_id) INTO n, ex FROM t152_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = v.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(v.unit_id) INTO n, ex FROM t152_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = v.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'CANTON INTROUVABLE : %', ex; END IF;
    -- avant correction, chaque intervalle voulu doit être un trou ENTIER
    IF NOT EXISTS (SELECT 1 FROM p152_trace) THEN
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t152_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t152_pose p WHERE p.atom_id = v.atom_id
                            AND p.unit_id = v.unit_id AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT atom_id, unit_id, lower(periode) AS du, upper(periode) AS au, motif
FROM   t152_pose WHERE NOT isempty(periode) ORDER BY unit_id, atom_id, du;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t152_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p152_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p152_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : communes des quatre cantons de 62-5 sans canton (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla
FROM   (VALUES (DATE '1950-01-01'), (DATE '1960-01-01'), (DATE '1965-01-01')) d(jour)
CROSS  JOIN atom a
WHERE  a.atom_id IN ('19510', '326', '6276', '5521', '15876', '17062', '30208', '36215')
  AND  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'canton' AND m.periode @> d.jour)
  AND  NOT (a.atom_id = '19510' AND d.jour = DATE '1965-01-01')
ORDER  BY 1, 2;
\echo '=== Recette : Liévin-Nord-Ouest (6251) au 1965-01-01 (attendu : 8 atomes)'
SELECT count(*) AS atomes, string_agg(a.insee_geofla, ' ' ORDER BY a.insee_geofla) AS insee
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '6251' AND m.niveau = 'canton' AND m.periode @> DATE '1965-01-01';

\endif
