-- ============================================================================
-- histgis — 205_lyon_cantons_1973_1999.sql : les treize cantons de Lyon de 1973
--           à 1999, et leurs circonscriptions de 1973 à 1986
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/205_lyon_cantons_1973_1999.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/205_lyon_cantons_1973_1999.sql
--   psql -d histgis -1 -v defaire=1 -f sql/205_lyon_cantons_1973_1999.sql
--   APRÈS `204` (Lyon-13 et Lyon-1, 5, 10 y sont posés jusqu'au 1973-09-23).
--
-- LE TROU. Les fractions cantonales de Lyon (`20464#6911` à `#6922`, `#64-13`)
-- s'arrêtaient toutes au 1973-09-23, première date conventionnelle des
-- compositions de 1973 (`75`), et rien ne prenait la suite avant 1999, où les
-- atomes d'arrondissement `A69381` à `A69389` entrent dans le pseudo-canton
-- 6999. Lyon était blanche sur la carte des cantons de 1973 à 1998, et ses cinq
-- circonscriptions (69-01 à 69-05@1973) vides de 1973 à 1986.
--
-- LA CARTE DE 1964 VAUT JUSQU'EN 1999. Aucun acte ne touche Lyon entre le
-- décret du 12 août 1964 et la décision du Conseil d'État du 6 janvier 1999
-- (n° 178.608, suppression du 2e canton) suivie du décret du 28 février 2000
-- (renumérotation et redécoupage) :
--   * les trois décrets du Rhône de la période, lus dans les JO du dépôt, ne
--     nomment que des communes de banlieue : 73-671 (Vénissieux, Oullins ;
--     `jorf_txt/JORF_19730717_164`), 82-66 (Saint-Priest, Décines, Caluire,
--     Bron, Vaulx, Vénissieux-Nord et -Sud, Villeurbanne ;
--     `JORF_19820122_18`), 85-75 (Sainte-Foy, Irigny, Saint-Fons, Tassin ;
--     `JORF_19850123_19`) ;
--   * Gaudillère (1995), p. 527 : « Découpage cantonal depuis 1964 », trois
--     modifications seulement depuis 1958, toutes de 1963-1964 ; et sa note de
--     1986 coupe les 1er, 5e, 12e et 13e cantons : il y en a TREIZE en 1986 ;
--   * Wikipédia, « Liste des cantons du Rhône » (historique, lu dans
--     `cantons/wikipedia/changements_wikipedia.csv`, lignes 87 à 93) : rien
--     pour Lyon entre 1964 et 1999.
-- Les quatorze codes du COG de 1999 (Lyon-I à Lyon-XIV, 6936, 6954, 6955) sont
-- ceux du découpage de 2000 : ils ne disent rien de 1973-1999. Les lignes
-- `69123-1964b-*` valent déjà jusqu'au 1999-01-01, avec leurs treize ancres.
--
-- CE QUI EST POSÉ. Pour chaque fraction, un rattachement de canton du
-- 1973-09-23 au 1999-01-01 (même unité qu'avant), et un rattachement de circo
-- du 1973-09-23 au 1986-11-24 dans la circonscription de 1973 qu'elle avait au
-- 1er janvier 1973 (le régime de 1973 court jusqu'au 1986-11-24, voir
-- `unit_version`). Un nom pour l'unité provisoire `C69-Lyon-13` sur la période.
-- Les circonscriptions de 1986-1999 ne sont PAS posées (n° 279, point 5).
--
-- Réversible, rejouable : `p205_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p205_trace (
    quoi text NOT NULL,           -- unit_version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\set du '1973-09-23'
\set au_canton '1999-01-01'
\set au_circo '1986-11-24'

DROP TABLE IF EXISTS t205_frac;
CREATE TEMP TABLE t205_frac AS
SELECT m.atom_id, m.unit_id
  FROM membership m
 WHERE m.atom_id ~ '^20464#(69(1[1-9]|2[0-2])|64-13)$'
   AND m.niveau = 'canton' AND m.valid_to = DATE :'du';

DROP TABLE IF EXISTS t205_circo;
CREATE TEMP TABLE t205_circo AS
SELECT m.atom_id, m.unit_id
  FROM membership m
 WHERE m.atom_id ~ '^20464#(69(1[1-9]|2[0-2])|64-13)$'
   AND m.niveau = 'circo' AND m.unit_id ~ '^69-0[1-5]@1973$' AND m.valid_to = DATE :'du';

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p205_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p205_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM p205_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t205_frac;
    IF n <> 13 THEN RAISE EXCEPTION 'PRÉREQUIS : % fraction(s) de Lyon finissant au 1973-09-23, 13 attendues (204 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM t205_circo;
    IF n <> 13 THEN RAISE EXCEPTION 'PRÉREQUIS : % rattachement(s) de circo 69-0k@1973 finissant au 1973-09-23, 13 attendus', n; END IF;
    -- rien sur la période, hors ce fichier
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.atom_id LIKE '20464#%'
       AND ((m.niveau = 'canton' AND m.periode && daterange('1973-09-23', '1999-01-01'))
         OR (m.niveau = 'circo'  AND m.periode && daterange('1973-09-23', '1986-11-24')))
       AND m.membership_id::text NOT IN (SELECT cle FROM p205_trace WHERE quoi = 'membership');
    IF n > 0 AND NOT EXISTS (SELECT 1 FROM p205_trace) THEN
        RAISE EXCEPTION 'LES FRACTIONS DE LYON ONT DÉJÀ % RATTACHEMENT(S) SUR 1973-1999', n;
    END IF;
END $$;

\echo '=== À poser : 13 cantons 1973-1999, 13 circos 1973-1986'
SELECT f.atom_id, f.unit_id AS canton, c.unit_id AS circo
  FROM t205_frac f JOIN t205_circo c USING (atom_id) ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', DATE :'du', DATE :'au_canton' FROM t205_frac
    UNION ALL
    SELECT atom_id, unit_id, 'circo', DATE :'du', DATE :'au_circo' FROM t205_circo
    RETURNING membership_id)
INSERT INTO p205_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    VALUES ('C69-Lyon-13', 'Lyon-13', DATE :'du', DATE :'au_canton')
    RETURNING unit_version_id)
INSERT INTO p205_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p205_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Lyon en 1980 et 1990 (attendu : 13 cantons ; 5 circos en 1980, aucune en 1990)'
SELECT d.d, m.niveau, count(*), string_agg(DISTINCT m.unit_id, ' ' ORDER BY m.unit_id)
  FROM (VALUES (DATE '1980-06-01'), (DATE '1990-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d
 WHERE m.atom_id LIKE '20464#%'
 GROUP BY 1, 2 ORDER BY 1, 2;

\endif
