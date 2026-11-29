-- ============================================================================
-- histgis — 149_ordonnance_58_945.sql : les circonscriptions de 1958 confrontées
--           au tableau de l'ordonnance n° 58-945 du 13 octobre 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/149_ordonnance_58_945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/149_ordonnance_58_945.sql
--   psql -d histgis -1 -v defaire=1 -f sql/149_ordonnance_58_945.sql
--
-- LA SOURCE. Ordonnance n° 58-945 du 13 octobre 1958 relative à l'élection des
-- députés à l'Assemblée nationale, tableau annexé (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 490-3990), lue le 29 novembre 2026.
-- La couche 1958-1986 venait jusqu'ici de la lecture des cartes de l'atlas de
-- Gaudillère (`circo/regles_1958_1986.py`, « le tableau annexé […] n'est pas
-- dans le dépôt : c'est lui qui départagerait »). Il départage.
--
-- LA LECTURE. `circo/ordonnance_58_945.py` découpe le tableau par département
-- et par circonscription (`circo/ordonnance_58_945.csv`) ; le compte annoncé
-- (« Trois circonscriptions. ») est retrouvé dans 82 départements sur 90. Les
-- huit autres (13, 44, 56, 62, 71, 75, 76, 78), où des circonscriptions sont
-- faites de communes, de quartiers ou de fractions de canton, sont laissés
-- hors de ce fichier, comme 06 (Nice), 67 (Strasbourg), 68 (Colmar, Mulhouse),
-- 83 (Toulon, vu par `146`) et 90 (Belfort). Chaque canton du JO a été
-- rapproché du canton de la base vivant au 1958-12-01, et sa circonscription
-- en base comparée au rang que lui donne le JO. La numérotation de la base est
-- celle du JO partout où elle a été vérifiée.
--
-- LES POSES, une ligne par canton, dans `circo/ordonnance_58_945_poses.csv`
-- (relue à la main ; trois appariements faux retirés : Bastelica pris pour
-- Bastia-II, Limonest et Neuville déplacés par une circonscription mal coupée) :
--   reclasse (17 cantons) : la base, d'après l'atlas, met le canton dans une
--     autre circonscription que le JO. Les rattachements à l'ancienne
--     circonscription de 1958 des atomes du canton sont reportés sur celle du
--     JO, bornes inchangées. Briec (29-07), Branne (33-08), Agde (34-04),
--     Bourg-Argental et Saint-Genest-Malifaux (42-04), Angers-Sud-Est
--     (49-02), Sainte-Mère-Église (50-05), Lille-Est (59-04), Mouy (60-05),
--     Saint-Dier (63-01), Saint-Genis-Laval (69-07), Chambéry-Sud (73-03),
--     Villers-Bocage (80-02), La Châtaigneraie et Pouzauges (85-01),
--     Bains-les-Bains et Xertigny (88-04).
--   comble (46 cantons) : des atomes du canton n'ont aucune circonscription ;
--     on pose celle du JO sur leur vie cantonale, de 1958 jusqu'au régime
--     suivant (le premier rattachement à une circonscription d'un autre
--     découpage, pour l'atome ou pour son département : 1973 dans l'Isère et
--     le Rhône, 1978 en Corse, sinon le 1986-11-24), et seulement là où il n'y
--     a rien. Cantons entiers comblés, entre autres : Meyzieu et
--     Saint-Symphorien-d'Ozon (38-05), Monestier-de-Clermont (38-03),
--     Grenoble-Nord (38-04), Vienne-Sud (38-06), Douai-Nord (59-14),
--     Alençon-Ouest (61-01), Flers (61-03), Montfort-le-Rotrou (72-02),
--     Aix-les-Bains (73-01), Thorens et Thonon (74-01, 74-02), Crécy-en-Brie
--     (77-03), Donnemarie et Montereau (77-04), les communes rurales de
--     Tours-Nord, -Est et -Ouest (37-02, -03, -04 ; Tours, Saint-Avertin et
--     Saint-Pierre-des-Corps, que le JO met dans la 1re, restent sans : 37-01
--     n'existe pas en base).
--   Meyzieu et Saint-Symphorien-d'Ozon passent au Rhône en 1968 (loi
--   n° 67-1205, décret n° 68-168, qui ne disent rien des circonscriptions) :
--   le tableau de 1958 les nomme dans l'Isère 5e et n'est modifié qu'en 1973,
--   d'où 38-05@1958 jusqu'au 1973-01-01.
--
-- HORS DE CE FICHIER, parce qu'il faudrait CRÉER des unités (accord
-- d'Adrien) : 85-04@1958 (Les Essarts, Les Herbiers, Montaigu, Mortagne,
-- Palluau, Le Poiré, Rocheservière, Saint-Fulgent, que la base met en 85-01) ;
-- 59-02@1958 (Lille-Sud, Lille-Sud-Ouest) ; 69-01 à 05@1958 (Lyon) ;
-- 67-01, 67-02@1958 (Strasbourg) ; 37-01@1958 (Tours) ; 33-01 à 03@1958
-- (Bordeaux).
--
-- Réversible : `p149_trace`. Rejouable. Après `148`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p149_trace (
    quoi       text NOT NULL,   -- membership (posé) | reclasse (unit_id d'avant)
    cle        text NOT NULL,
    ancien     text,
    pose       timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p149_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien
  FROM p149_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p149_trace;
\echo '=== Trace rembobinée.'
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p149_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t149_csv;
CREATE TEMP TABLE t149_csv (dep text, canton_id text, canton_base text, canton_jo text,
                            circo_jo text, base text, geste text, appariement text);
\copy t149_csv FROM 'circo/ordonnance_58_945_poses.csv' WITH (FORMAT csv, HEADER true)

-- Les atomes de chaque canton au 1958-12-01 (hors Tours, Saint-Avertin,
-- Saint-Pierre-des-Corps : 1re d'Indre-et-Loire, absente de la base)
DROP TABLE IF EXISTS t149_atome;
CREATE TEMP TABLE t149_atome AS
SELECT DISTINCT m.atom_id, c.canton_id, c.circo_jo, c.geste
FROM   t149_csv c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton'
                   AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT (c.dep = '37' AND coalesce(a.insee_geofla, '') IN ('37261', '37208', '37233'));

-- Fin du régime de 1958 : pour le département de la circonscription
DROP TABLE IF EXISTS t149_regime;
CREATE TEMP TABLE t149_regime AS
SELECT left(u.dep, 2) AS dep, min(m.valid_from) AS fin
FROM   membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
WHERE  m.niveau = 'circo' AND m.unit_id NOT LIKE '%@1958'
  AND  m.valid_from > DATE '1958-12-01' AND m.valid_from < DATE '1986-11-24'
GROUP  BY 1;

-- reclasse : les rattachements à une circonscription de 1958 autre que celle du JO
DROP TABLE IF EXISTS t149_reclasse;
CREATE TEMP TABLE t149_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo_jo AS neuf, m.valid_from, m.valid_to
FROM   t149_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
                   AND m.unit_id LIKE '%@1958' AND m.unit_id <> x.circo_jo
WHERE  x.geste = 'reclasse';

-- comble : vie cantonale ∩ [1958-01-01, fin) moins toute circonscription déjà posée
DROP TABLE IF EXISTS t149_pose;
CREATE TEMP TABLE t149_pose AS
WITH f AS (
    SELECT x.atom_id, x.circo_jo,
           least(coalesce((SELECT min(m.valid_from) FROM membership m
                            WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                              AND m.unit_id NOT LIKE '%@1958' AND m.valid_from > DATE '1958-12-01'),
                          DATE '1986-11-24'),
                 coalesce((SELECT r.fin FROM t149_regime r WHERE r.dep = left(x.circo_jo, 2)),
                          DATE '1986-11-24')) AS fin
    FROM   t149_atome x
    WHERE  x.geste = 'comble'
)
SELECT f.atom_id, f.circo_jo, r AS periode
FROM   f,
       unnest( (SELECT range_agg(c.periode) FROM membership c
                 WHERE c.atom_id = f.atom_id AND c.niveau = 'canton')
             * datemultirange(daterange(DATE '1958-01-01', f.fin))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = f.atom_id AND c.niveau = 'circo'),
                        '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t149_csv c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.circo_jo AND u.niveau = 'circo');
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION ABSENTE : % (p. ex. canton %)', n, ex; END IF;
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t149_csv c
     WHERE NOT EXISTS (SELECT 1 FROM t149_atome a WHERE a.canton_id = c.canton_id);
    IF n > 0 THEN RAISE EXCEPTION 'CANTON SANS ATOME au 1958-12-01 : % (p. ex. %)', n, ex; END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS geste, count(*) AS lignes, count(DISTINCT atom_id) AS atomes FROM t149_reclasse
UNION ALL
SELECT 'comble', count(*), count(DISTINCT atom_id) FROM t149_pose;
SELECT ancien, neuf, count(DISTINCT atom_id) AS atomes FROM t149_reclasse GROUP BY 1, 2 ORDER BY 2;

\if :{?appliquer}
INSERT INTO p149_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t149_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t149_reclasse r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo_jo, 'circo', lower(periode), upper(periode) FROM t149_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p149_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p149_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : pour chaque canton de la liste, circonscription(s) de ses atomes
-- au 1960-01-01 (attendu : la seule circonscription du JO)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : cantons de la liste dont un atome n''est pas, en 1960, dans la circonscription du JO'
SELECT c.dep, c.canton_base, c.circo_jo,
       string_agg(DISTINCT coalesce(ci.unit_id, 'AUCUNE'), ', ') AS en_base
FROM   t149_csv c
JOIN   t149_atome a ON a.canton_id = c.canton_id
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1960-01-01'
LEFT   JOIN membership ci ON ci.atom_id = a.atom_id AND ci.niveau = 'circo' AND ci.periode @> DATE '1960-01-01'
GROUP  BY 1, 2, 3
HAVING bool_or(ci.unit_id IS DISTINCT FROM c.circo_jo)
ORDER  BY 1, 2;

\endif
