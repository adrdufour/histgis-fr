-- ============================================================================
-- histgis — 160_circo_comble_par_canton_1958.sql : fractions de ville d'avant
--           1973 sans circonscription, comblées par la circonscription unique
--           de leur canton de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/160_circo_comble_par_canton_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/160_circo_comble_par_canton_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/160_circo_comble_par_canton_1958.sql
--
-- LE CONSTAT. Après `159`, des fractions de ville créées en 1968 (nouvel
-- identifiant cassini, Nantes 12140#4421...) restent sans circonscription
-- jusqu'en 1973 : leur commune est partagée entre plusieurs circonscriptions,
-- `159` ne pose rien. Mais de 1968 à 1973 ces villes gardent leurs cantons de
-- 1958 : la fraction rattachée au canton C est dans la circonscription de C.
--
-- LA RÈGLE. Pour un atome à canton C sans circonscription avant le
-- 1973-09-23 (cantons de 1973), si C existait au 1958-12-01 et que ses atomes
-- d'alors ne portent qu'UNE circonscription des régimes 1958-1985, l'atome la
-- reçoit sur ces périodes, dans la version de l'unité. Rien après 1973.
--
-- Réversible : `p160_trace`. Rejouable. Après `159`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p160_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p160_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p160_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p160_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t160_canton;
CREATE TEMP TABLE t160_canton AS
SELECT m.unit_id AS canton, (array_agg(DISTINCT c.unit_id))[1] AS circo
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
JOIN   unit u ON u.unit_id = c.unit_id AND u.segment_depuis BETWEEN 1958 AND 1985
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
GROUP  BY 1 HAVING count(DISTINCT c.unit_id) = 1;

DROP TABLE IF EXISTS t160_pose;
CREATE TEMP TABLE t160_pose AS
SELECT m.atom_id, a.insee_geofla AS insee, k.circo, r AS periode
FROM   membership m
JOIN   atom a USING (atom_id)
JOIN   t160_canton k ON k.canton = m.unit_id
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = k.circo,
       unnest( datemultirange(m.periode) * v.v
             * datemultirange(daterange(DATE '1958-01-01', DATE '1973-09-23'))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = m.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
WHERE  m.niveau = 'canton' AND m.periode && daterange(DATE '1958-01-01', DATE '1973-09-23');

DO $$
DECLARE n int; ex text;
BEGIN
    -- un atome, une période : une seule pose (les régimes ne se chevauchent pas)
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t160_pose p JOIN t160_pose q
        ON q.atom_id = p.atom_id AND q.periode && p.periode AND q.circo <> p.circo;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX POSES CONCURRENTES : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait, par département'
SELECT left(insee, 2) AS dep, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t160_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t160_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p160_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p160_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription, par date et département (le reste)'
SELECT d.jour, u.dep, count(*) AS atomes
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2 ORDER BY 2, 1;

\endif
