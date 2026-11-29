-- ============================================================================
-- histgis — 159_circo_comble_par_commune.sql : les atomes à canton sans
--           circonscription de 1958 à 1986, comblés par la circonscription
--           UNIQUE que leur commune porte déjà dans le même régime
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/159_circo_comble_par_commune.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/159_circo_comble_par_commune.sql
--   psql -d histgis -1 -v defaire=1 -f sql/159_circo_comble_par_commune.sql
--
-- LE CONSTAT (29 novembre 2026, après `149`-`158`). Dans presque tous les
-- départements, quelques atomes ont un canton mais pas de circonscription
-- entre 1958 et 1986 : fractions de ville créées par les cantons de 1968,
-- 1973, 1982 ou 1985 (Nantes, Saint-Nazaire, Belfort, Cholet, Montauban,
-- Albi...), communes fusionnées dont l'atome garde un canton, communes
-- passées dans un canton créé après 1958. Les poses de `113`, `137`, `149`
-- suivaient le canton ; ces cantons-là n'avaient pas de circonscription.
--
-- LA RÈGLE (celle de `113` : une commune garde la circonscription de 1958
-- jusqu'au régime suivant, quel que soit son canton). Un RÉGIME est la
-- période de version d'une unité circo des segments 1958 à 1985
-- ([1958-01-01, 1986-11-24) le plus souvent ; [1958, 1973) puis [1973, 1986)
-- dans l'Isère et le Rhône ; la Corse...). Pour chaque commune et chaque
-- régime, on rassemble les unités de ce régime que portent ses atomes. S'il
-- y en a UNE seule, chaque atome de la commune la reçoit sur sa vie
-- cantonale dans le régime, là où il n'a aucune circonscription. S'il y en a
-- plusieurs (ville partagée : Paris, Marseille, Nantes, Toulouse...), rien
-- n'est posé : la coupe de 1958 n'est pas dans l'atome. S'il n'y en a aucune,
-- rien non plus (Senneville-sur-Fécamp, quartiers coupés de Paris).
-- Rien n'est reclassé ; aucune unité créée.
--
-- Réversible : `p159_trace`. Rejouable. Après `158`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p159_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p159_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p159_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p159_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- unités circo des régimes 1958-1985 et leur période de version
DROP TABLE IF EXISTS t159_regime;
CREATE TEMP TABLE t159_regime AS
SELECT u.unit_id, range_agg(v.periode) AS regime
FROM   unit u JOIN unit_version v USING (unit_id)
WHERE  u.niveau = 'circo' AND u.segment_depuis BETWEEN 1958 AND 1985
GROUP  BY 1;
ALTER TABLE t159_regime ADD COLUMN r daterange;
UPDATE t159_regime SET r = daterange(lower(regime), upper(regime));

-- par commune et par régime, les unités portées
DROP TABLE IF EXISTS t159_cand;
CREATE TEMP TABLE t159_cand AS
SELECT a.insee_geofla AS insee, g.r, array_agg(DISTINCT g.unit_id) AS unites
FROM   membership m JOIN atom a USING (atom_id) JOIN t159_regime g ON g.unit_id = m.unit_id
WHERE  m.niveau = 'circo' AND a.insee_geofla IS NOT NULL
GROUP  BY 1, 2;

DROP TABLE IF EXISTS t159_pose;
CREATE TEMP TABLE t159_pose AS
SELECT a.atom_id, k.insee, k.unites[1] AS circo, x AS periode
FROM   t159_cand k
JOIN   atom a ON a.insee_geofla = k.insee,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = a.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(k.r)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = a.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) x
WHERE  cardinality(k.unites) = 1;

DO $$
DECLARE n int; ex text;
BEGIN
    -- un atome, une période : une seule pose (les régimes ne se chevauchent pas)
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t159_pose p JOIN t159_pose q
        ON q.atom_id = p.atom_id AND q.periode && p.periode AND q.circo <> p.circo;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX POSES CONCURRENTES : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait, par département'
SELECT left(insee, 2) AS dep, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t159_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t159_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p159_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p159_trace GROUP BY 1 ORDER BY 1;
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
