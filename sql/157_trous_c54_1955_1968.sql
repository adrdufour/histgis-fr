-- ============================================================================
-- histgis — 157_trous_c54_1955_1968.sql : les communes que la passe du
--           recensement de 1954 a laissées sans canton (1955-1968), et leur
--           circonscription de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/157_trous_c54_1955_1968.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/157_trous_c54_1955_1968.sql
--   psql -d histgis -1 -v defaire=1 -f sql/157_trous_c54_1955_1968.sql
--
-- LE CONSTAT (29 novembre 2026). Liévin, Forbach (corrigés par `152`, `155`)
-- n'étaient pas seuls : environ 75 atomes ont un canton jusqu'au 1955-01-01
-- (version du recensement de 1954) et plus rien jusqu'au premier canton
-- suivant de leur commune (1968 ou 1973) — Belfort, Dole, Trélazé, Jeumont,
-- Villeneuve-d'Ascq, la banlieue de Caen et de Chalon-sur-Saône, des
-- villages corses... La passe `c54` ne les avait pas rattachés.
--
-- DEUX GESTES.
-- 1. Le CANTON, seulement quand il est sûr : l'atome reprend le canton qu'il
--    avait au 1954-12-31 jusqu'au premier canton de sa commune, si ce canton
--    est encore celui de la commune (ou l'un des siens) à cette date : Belfort,
--    Dole, Feytiat, la commune 55138. Les autres ont changé de canton entre
--    1955 et 1973 à une date que la base ne dit pas : leur canton reste vide.
-- 2. La CIRCONSCRIPTION de 1958 (règle de `113` : celle du canton du
--    1958-12-01), posée sur l'atome sur [1958-01-01, premier canton de la
--    commune), là où il n'en a pas : celle du canton de 1954, si les atomes
--    de ce canton au 1958-12-01 n'en portent qu'une (un canton divisé par
--    l'ordonnance ne donne rien). Hypothèse : aucun de ces atomes n'a changé
--    de canton entre le 1955-01-01 et le 1958-12-01. Belfort-ville, dans un
--    canton divisé, est nommée à part (1re). (Saint-Genest-Lerpt, sorti
--    de 4204 le 1960-07-23, est dans ce cas sûr).
-- La suite (après le premier canton) est laissée à `159`.
--
-- Réversible : `p157_trace`. Rejouable. Après `156`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p157_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p157_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p157_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p157_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- les trous : fin de canton entre 1955 et 1968 sans suite sur l'atome ni
-- sur aucun atome de la commune, jusqu'au premier canton de la commune
DROP TABLE IF EXISTS t157_trou;
CREATE TEMP TABLE t157_trou AS
WITH fin AS (
    SELECT m.atom_id, a.insee_geofla AS insee, m.unit_id, m.valid_to AS e
    FROM   membership m JOIN atom a USING (atom_id)
    WHERE  m.niveau = 'canton' AND m.valid_to >= DATE '1955-01-01' AND m.valid_to < DATE '1968-01-01'
      AND  NOT EXISTS (SELECT 1 FROM membership s JOIN atom b USING (atom_id)
                        WHERE b.insee_geofla = a.insee_geofla AND s.niveau = 'canton'
                          AND s.periode @> m.valid_to)
)
SELECT f.*, s.f2,
       (SELECT array_agg(DISTINCT x.unit_id) FROM membership x JOIN atom b USING (atom_id)
         WHERE b.insee_geofla = f.insee AND x.niveau = 'canton' AND x.periode @> s.f2) AS apres
FROM   fin f
CROSS  JOIN LATERAL (SELECT min(s.valid_from) AS f2 FROM membership s JOIN atom b USING (atom_id)
                      WHERE b.insee_geofla = f.insee AND s.niveau = 'canton' AND s.valid_from > f.e) s
WHERE  s.f2 IS NOT NULL AND s.f2 <= DATE '1975-01-01';

-- 1. canton sûr
DROP TABLE IF EXISTS t157_canton;
CREATE TEMP TABLE t157_canton AS
SELECT atom_id, insee, unit_id, daterange(e, f2) AS periode FROM t157_trou
WHERE  unit_id = ANY (apres)
  AND  insee <> '69266';   -- Villeurbanne : coupée en 1964 (6933, 6934), l'atome entier ne suit pas

-- circonscription de 1958 du canton de 1954 (unique au 1958-12-01)
DROP TABLE IF EXISTS t157_circo_canton;
CREATE TEMP TABLE t157_circo_canton AS
SELECT m.unit_id AS canton, (array_agg(DISTINCT c.unit_id))[1] AS circo, count(DISTINCT c.unit_id) AS n
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
JOIN   unit u ON u.unit_id = c.unit_id AND u.segment_depuis BETWEEN 1958 AND 1985
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
  AND  m.unit_id IN (SELECT unit_id FROM t157_trou)
GROUP  BY 1;

-- canton divisé par l'ordonnance, commune nommée : Belfort-ville en 1re
-- (« Belfort, moins les communes de Bavilliers, Cravanche, Essert, Salbert »)
DROP TABLE IF EXISTS t157_force;
CREATE TEMP TABLE t157_force (insee text, circo text);
INSERT INTO t157_force VALUES ('90010', '90-01@1958');

-- 2. circonscription hors vie cantonale
DROP TABLE IF EXISTS t157_circo;
CREATE TEMP TABLE t157_circo AS
SELECT t.atom_id, t.insee, coalesce(f.circo, k.circo) AS circo, r AS periode
FROM   t157_trou t
LEFT   JOIN t157_force f ON f.insee = t.insee
JOIN   t157_circo_canton k ON k.canton = t.unit_id AND (k.n = 1 OR f.circo IS NOT NULL)
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = coalesce(f.circo, k.circo),
       unnest( datemultirange(daterange(greatest(t.e, DATE '1958-01-01'), t.f2)) * v.v
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = t.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r;

\echo '=== Trous trouvés, et ce qui en sera fait'
SELECT t.insee, n.nom, t.atom_id, t.unit_id AS canton_1954, t.e, t.f2, t.apres,
       (SELECT 'canton' FROM t157_canton c WHERE c.atom_id = t.atom_id) AS canton_pose,
       (SELECT string_agg(DISTINCT c.circo, ',') FROM t157_circo c WHERE c.atom_id = t.atom_id) AS circo_posee
FROM   t157_trou t LEFT JOIN noms_geofla n ON n.insee = t.insee ORDER BY 1;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (SELECT atom_id FROM t157_canton GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX CANTONS POUR UN ATOME : %', ex; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t157_canton
    RETURNING membership_id)
INSERT INTO p157_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t157_circo
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p157_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p157_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
