-- ============================================================================
-- histgis — 170_anr_variantes_ecartees.sql : les polygones des variantes ANR
--           que `82` a écartées, comme témoins de qui tenait le sol
--
--   cd ~/Téléchargements/projet_carte
--   L=$(psql -d histgis -Atc "SELECT string_agg(quote_literal(poly_id), ',')
--         FROM histgis.anr_variante WHERE verdict LIKE 'ecarte%'")
--   ogr2ogr -f PostgreSQL PG:"dbname=histgis" \
--       sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg geometries_only_processed \
--       -nln histgis.anr_variante_brut -nlt MULTIPOLYGON \
--       -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite \
--       -where "Poly_ID IN ($L)"                       -- moins d'une seconde
--   psql -d histgis -1 -f sql/170_anr_variantes_ecartees.sql
--
-- POURQUOI. Quand ANR donne deux polygones pour une même commune et une même
-- période (`Poly_ID` en `0A` / `0B`), `82` en retient un (`anr_variante`).
-- Le plus grand est écarté quand d'autres communes en revendiquent une part :
-- c'est la mère AVANT qu'une fille n'en soit détachée. Montjaux 0B (108 km²
-- jusqu'en 1834) contient Castelnau-Pégayrols, créée en 1834 ; Sauclières 0A
-- contient La Couvertoirade (1834) ; Vabre-Tizac 0A, Saint-Salvadou (1842).
-- Avec la variante retenue, ce sol n'est à personne avant la création, et la
-- carte le donnait au voisin de plus long bord.
--
-- `84` (§ d bis, 6 décembre 2026) lit cette table : une face que personne ne
-- réclame va d'abord à l'atome vivant dont une variante écartée VALIDE À LA
-- DATE la couvre — témoin contemporain —, puis au successeur. La table n'est
-- jamais lue ailleurs : elle ne change ni `atom_geom_anr` ni le choix de `82`.
--
-- Rejouable (vide et remplit). La table est créée vide par `84` si besoin.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS anr_variante_geom (
    poly_id  text PRIMARY KEY,
    atom_id  text NOT NULL,
    periode  daterange NOT NULL,
    verdict  text,
    geom     geometry(MultiPolygon, 2154) NOT NULL
);
CREATE INDEX IF NOT EXISTS anr_variante_geom_geom_idx ON anr_variante_geom USING gist (geom);

TRUNCATE anr_variante_geom;
INSERT INTO anr_variante_geom (poly_id, atom_id, periode, verdict, geom)
SELECT DISTINCT ON (v.poly_id)
       v.poly_id, v.id_com::text,
       daterange(make_date(v.an_debut, 1, 1), make_date(v.an_fin, 1, 1)),
       v.verdict, ST_Multi(ST_MakeValid(b.geom))
FROM   anr_variante v
JOIN   anr_variante_brut b ON b.poly_id = v.poly_id AND b.id_com = v.id_com::text
JOIN   atom a ON a.atom_id = v.id_com::text
WHERE  v.verdict LIKE 'ecarte%'
ORDER  BY v.poly_id;

ANALYZE anr_variante_geom;

-- L'export lit sous `histgis_carte` (lecture seule) ; `rejouer_apres_rebuild.sh`
-- donne ce droit sur tout le schéma à la fin, mais un `170` joué seul doit le
-- donner lui-même — sans lui, `export_web.py` échoue sur « permission denied ».
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'histgis_carte') THEN
        GRANT SELECT ON anr_variante_geom TO histgis_carte;
    END IF;
END $$;

\echo '=== Variantes écartées chargées (attendu : autant que de lignes « ecarte » dont l''id_com est un atome)'
SELECT (SELECT count(*) FROM anr_variante v JOIN atom a ON a.atom_id = v.id_com::text
         WHERE v.verdict LIKE 'ecarte%') AS attendu,
       (SELECT count(*) FROM anr_variante_geom) AS charge;
SELECT verdict, count(*), round((sum(ST_Area(geom)) / 1e6)::numeric, 1) AS km2
FROM   anr_variante_geom GROUP BY 1 ORDER BY 1;
