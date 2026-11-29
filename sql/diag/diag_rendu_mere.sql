-- ============================================================================
-- histgis — diag_rendu_mere.sql : ce que change le sol rendu à la mère (§ 4 ter
-- de `84`, décision d'Adrien du 16 novembre 2026), département par département.
--
--   psql -d histgis -v d=1870-12-01 -v deps="'01','12'" -f sql/diag/diag_rendu_mere.sql
--
-- Lecture seule. Calcule la partition deux fois sur la même base — règle du
-- 5 septembre (`histgis.sol_avant_naissance = 'fille'`) puis règle en vigueur —
-- et mesure, pour le sol que chaque fille tenait avant sa naissance :
--   * à qui il va maintenant (la mère, ou un autre voisin) ;
--   * si le CANTON de son nouveau propriétaire est celui de la fille : c'est
--     le seul cas où la carte cantonale change. Ailleurs seule l'identité
--     communale change (le nom sous lequel le sol est dessiné).
-- Et les deux contrôles d'invariance : emprise identique, recouvrement nul.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;
SET max_parallel_workers_per_gather = 0;
SELECT set_config('tr.d', :'d', false) \gset

DROP TABLE IF EXISTS tr_avant, tr_apres, tr_deps;
CREATE TEMP TABLE tr_deps AS
SELECT unnest(ARRAY[:deps]::text[]) AS dep;

CREATE TEMP TABLE tr_avant (dep text, atom_id text, geom geometry);
CREATE TEMP TABLE tr_apres (dep text, atom_id text, geom geometry);

SET histgis.sol_avant_naissance = 'fille';
DO $$
DECLARE d text;
BEGIN
    FOR d IN SELECT dep FROM tr_deps ORDER BY 1 LOOP
        INSERT INTO tr_avant SELECT d, c.atom_id, c.geom
          FROM carte_partition_atome(current_setting('tr.d')::date, d) c;
    END LOOP;
END $$;

RESET histgis.sol_avant_naissance;
DO $$
DECLARE d text;
BEGIN
    FOR d IN SELECT dep FROM tr_deps ORDER BY 1 LOOP
        INSERT INTO tr_apres SELECT d, c.atom_id, c.geom
          FROM carte_partition_atome(current_setting('tr.d')::date, d) c;
    END LOOP;
END $$;
CREATE INDEX ON tr_apres USING gist (geom);
ANALYZE tr_apres;

DROP TABLE IF EXISTS tr_fille;
CREATE TEMP TABLE tr_fille AS
SELECT a.dep, a.atom_id, a.geom
FROM   tr_avant a
JOIN   partition_a_naitre(current_setting('tr.d')::date) n ON n.atom_id = a.atom_id;

-- Le canton à la date (le premier, un atome peut en avoir deux s'il est
-- partagé ; les filles ne sont pas des fractions, elles n'en ont qu'un).
CREATE TEMP VIEW tr_canton AS
SELECT m.atom_id, min(m.unit_id) AS canton
FROM   membership m
WHERE  m.niveau = 'canton' AND m.periode @> current_setting('tr.d')::date
GROUP  BY m.atom_id;

DROP TABLE IF EXISTS tr_part;
CREATE TEMP TABLE tr_part AS
SELECT f.dep, f.atom_id AS fille, p.atom_id AS preneur,
       cf.canton AS canton_fille, cp.canton AS canton_preneur,
       ST_Area(ST_Intersection(f.geom, p.geom)) / 1e6 AS km2
FROM   tr_fille f
JOIN   tr_apres p ON p.dep = f.dep AND p.geom && f.geom AND ST_Intersects(p.geom, f.geom)
LEFT   JOIN tr_canton cf ON cf.atom_id = f.atom_id
LEFT   JOIN tr_canton cp ON cp.atom_id = p.atom_id
WHERE  ST_Area(ST_Intersection(f.geom, p.geom)) > 1;

\echo ''
\echo '=== Par département : filles rendues, sol rendu, sol qui change de canton'
SELECT f.dep,
       count(DISTINCT f.atom_id)                                       AS filles,
       round(sum(ST_Area(f.geom))::numeric / 1e6, 1)                   AS km2_rendus,
       (SELECT round(coalesce(sum(km2), 0)::numeric, 1) FROM tr_part p
         WHERE p.dep = f.dep AND p.canton_preneur IS DISTINCT FROM p.canton_fille)
                                                                      AS km2_change_canton,
       (SELECT round((sum(ST_Area(geom)) / 1e6)::numeric, 1) FROM tr_avant a WHERE a.dep = f.dep) AS emprise_avant,
       (SELECT round((sum(ST_Area(geom)) / 1e6)::numeric, 1) FROM tr_apres a WHERE a.dep = f.dep) AS emprise_apres
FROM   tr_fille f
GROUP  BY f.dep ORDER BY f.dep;

\echo ''
\echo '=== Total'
SELECT count(DISTINCT fille) AS filles,
       round(sum(km2)::numeric, 1) AS km2_reattribues,
       round((sum(km2) FILTER (WHERE canton_preneur IS DISTINCT FROM canton_fille))::numeric, 1)
                                   AS km2_change_canton,
       count(DISTINCT fille) FILTER (WHERE canton_preneur IS DISTINCT FROM canton_fille)
                                   AS filles_touchees
FROM   tr_part;

\echo ''
\echo '=== Le sol qui change de canton, fille par fille (plus de 0,1 km²)'
SELECT dep, fille, canton_fille, preneur, canton_preneur, round(km2::numeric, 2) AS km2
FROM   tr_part
WHERE  canton_preneur IS DISTINCT FROM canton_fille AND km2 > 0.1
ORDER  BY km2 DESC;

\echo ''
\echo '=== Invariance : recouvrement hors fraction après (attendu 0)'
SELECT round(coalesce(sum(ST_Area(ST_Intersection(a.geom, b.geom))), 0)::numeric / 1e6, 3) AS km2
FROM   tr_apres a
JOIN   tr_apres b ON a.dep = b.dep AND a.atom_id < b.atom_id AND a.geom && b.geom
                 AND ST_Intersects(a.geom, b.geom)
JOIN   atom x ON x.atom_id = a.atom_id AND NOT x.fraction
JOIN   atom y ON y.atom_id = b.atom_id AND NOT y.fraction;
