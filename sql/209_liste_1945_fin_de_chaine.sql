-- ============================================================================
-- histgis — 209_liste_1945_fin_de_chaine.sql : la liste départementale de
--           1945-1958 sur les cantons posés après `142`
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/209_liste_1945_fin_de_chaine.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/209_liste_1945_fin_de_chaine.sql
--   psql -d histgis -1 -v defaire=1 -f sql/209_liste_1945_fin_de_chaine.sql
--   EN FIN DE CHAÎNE : après tout ce qui pose des cantons de 1945-1958.
--
-- Relevé le 19 décembre 2026 en mesurant les blancs de circonscription sur la
-- carte exportée (`build/diag/blancs_carte_2026-12-19.csv` : contour du
-- département moins l'union des circonscriptions, année par année). De 1945 à
-- 1957, 29 départements avaient des communes à canton et sans circonscription :
-- l'Indre surtout (19 communes des cantons 3612 et 3613, Issoudun, ~520 km²),
-- puis le Pas-de-Calais (Liévin, Ruitz…), la Haute-Vienne (Limoges), l'Orne
-- (Flers, L'Aigle, Argentan, Alençon), la Saône-et-Loire (Autun, Le Creusot,
-- Montceau, 1955-1957), Colmar…, 59 atomes en tout.
--
-- LA CAUSE est celle de `142`, une passe plus loin. `122` puis `142` posent la
-- liste `L<dep>01@1945` sur les périodes de canton qu'ils VOIENT ; les passes
-- qui posent des cantons de 1945-1958 après eux (`144`, `152`, `177`, `204`
-- et d'autres) ouvrent des périodes de canton que personne ne couvre.
--
-- LA RÈGLE, celle de `122` et de `142`, mot pour mot : sous la Quatrième
-- République le département est UNE circonscription (la Seine à part, qui n'a
-- pas d'unité `L75…`). Un atome qui a un canton du département D (Corse
-- ramenée à 20) sur une période de [1945-01-01, 1958-01-01) sans aucune
-- circonscription reçoit `L<D>01@1945` sur cette période, bornée à la vie de
-- l'unité. Aucune lecture n'est à faire : la liste est unique. Le Nord, le
-- Pas-de-Calais et la Seine-et-Oise, divisés en 1946 mais d'un seul tenant en
-- base (RESTE_A_FAIRE § 3), suivent la convention de la base.
--
-- POURQUOI UN FICHIER ET NON `142` REJOUÉ EN FIN DE CHAÎNE : `142` retire ses
-- rattachements avant de reposer, et une passe postérieure peut en avoir repris
-- un. Celui-ci ne pose que dans des trous, et ne retire que ce qu'il a posé.
--
-- Réversible : `p209_trace`. Rejouable (la trace est retirée avant le calcul).
-- Le corps est celui de `142` (sans son § 4, propre à Cravanche).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p209_trace (
    quoi text NOT NULL,              -- 'membership'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text,
    ancien_from date, ancien_to date,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM p209_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM p209_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t209_udep;
CREATE TEMP TABLE t209_udep AS
SELECT unit_id, CASE WHEN dep::text IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep
  FROM unit;
CREATE INDEX ON t209_udep (unit_id);

-- les listes de 1945, et leur vie
DROP TABLE IF EXISTS t209_liste;
CREATE TEMP TABLE t209_liste AS
SELECT u.unit_id, d.dep, daterange(min(v.valid_from), max(v.valid_to)) AS vie
  FROM unit u
  JOIN t209_udep d USING (unit_id)
  JOIN unit_version v USING (unit_id)
 WHERE u.niveau = 'circo' AND u.unit_id ~ '^L.*@1945$'
 GROUP BY 1, 2;

-- 1. Les trous : canton dans la fenêtre, aucune circonscription
DROP TABLE IF EXISTS t209_trou;
CREATE TEMP TABLE t209_trou AS
WITH circ AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'circo' GROUP BY 1
), can AS (
    SELECT m.atom_id, m.unit_id AS canton, m.periode * daterange('1945-01-01', '1958-01-01') AS p
      FROM membership m
     WHERE m.niveau = 'canton' AND m.periode && daterange('1945-01-01', '1958-01-01')
)
SELECT c.atom_id, c.canton,
       unnest(datemultirange(c.p) - coalesce(ci.mr, '{}'::datemultirange)) AS p
  FROM can c LEFT JOIN circ ci USING (atom_id);
DELETE FROM t209_trou WHERE isempty(p);

DROP TABLE IF EXISTS t209_pose;
CREATE TEMP TABLE t209_pose AS
SELECT g.atom_id, g.canton, l.unit_id AS circo, g.p * l.vie AS p
  FROM t209_trou g
  JOIN t209_udep dc ON dc.unit_id = g.canton
  JOIN t209_liste l ON l.dep = dc.dep AND l.unit_id = 'L' || dc.dep || '01@1945';
DELETE FROM t209_pose WHERE isempty(p);

\echo ''
\echo '=== 1. Trous trouvés, par département du canton (attendu au 19 décembre 2026 : 59 atomes, 29 départements) ==='
SELECT d.dep, count(*) AS periodes, count(DISTINCT g.atom_id) AS atomes,
       count(*) FILTER (WHERE a.fraction) AS fractions,
       count(*) FILTER (WHERE g.p @> DATE '1957-06-01') AS en_1957,
       min(lower(g.p)) AS du, max(upper(g.p)) AS au,
       string_agg(DISTINCT g.canton, ' ' ORDER BY g.canton) AS cantons
  FROM t209_trou g JOIN t209_udep d ON d.unit_id = g.canton JOIN atom a USING (atom_id)
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 1 bis. Trous sans liste de 1945 (attendu : zéro) ==='
SELECT g.*, d.dep FROM t209_trou g JOIN t209_udep d ON d.unit_id = g.canton
 WHERE NOT EXISTS (SELECT 1 FROM t209_pose x WHERE x.atom_id = g.atom_id AND x.p && g.p);

\echo ''
\echo '=== 1 ter. Communes dont le code GEOFLA n''est pas du département du canton ==='
SELECT a.insee_geofla, x.atom_id, x.canton, x.circo, x.p
  FROM t209_pose x JOIN atom a USING (atom_id) JOIN t209_udep d ON d.unit_id = x.canton
 WHERE CASE WHEN left(a.insee_geofla, 2) IN ('2A', '2B') THEN '20' ELSE left(a.insee_geofla, 2) END <> d.dep
 ORDER BY 1;

\echo ''
\echo '=== 2. Posés, par circonscription ==='
SELECT circo, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(lower(p)) AS du, max(upper(p)) AS au
  FROM t209_pose GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(x.atom_id) INTO n, ex FROM t209_pose x
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                      AND m.periode && x.p)
        OR EXISTS (SELECT 1 FROM t209_pose y WHERE y.atom_id = x.atom_id AND y.p && x.p
                      AND (y.circo, lower(y.p)) <> (x.circo, lower(x.p)));
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s) (p. ex. %).', n, ex; END IF;
    IF (SELECT count(*) FROM t209_pose) = 0 THEN
        RAISE NOTICE 'Rien à poser : la liste de 1945 couvre déjà tous les cantons.';
    END IF;
END $$;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, circo, 'circo', lower(p), upper(p) FROM t209_pose
  RETURNING membership_id, atom_id, unit_id, valid_from, valid_to)
INSERT INTO p209_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, 'circo', valid_from, valid_to FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p209_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. En 1957, atomes dessinés par ANR à canton sans circonscription (attendu après pose : zéro) ==='
SELECT left(a.insee_geofla, 2) AS dep, count(*)
  FROM atom a
 WHERE EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = a.atom_id AND g.periode @> DATE '1957-06-01')
   AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
                  AND m.periode @> DATE '1957-06-01')
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'circo'
                      AND m.periode @> DATE '1957-06-01')
 GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\endif
