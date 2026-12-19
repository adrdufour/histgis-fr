-- diag_mere_anr.sql — 18 décembre 2026. Lecture seule. Indice de la règle `mere_anr` de `99` :
-- pour chaque mère (atome entier) sans rattachement à une date où ses fractions en ont un, et
-- pourvue par ANR, l'aire de son polygone ANR hors des géométries de ses fractions (ANR ou
-- repli `atom_geom`). Indice BRUT : `99` retranche encore ce que la partition donne aux voisins.
-- Une ligne par polygone ANR de la mère ; dates au 1er décembre, comme l'export.
\timing on
WITH ans AS (SELECT make_date(y,12,1) d FROM generate_series(1815,2012) y),
meres AS (SELECT DISTINCT f.cassini FROM atom f JOIN atom m ON m.atom_id=f.cassini WHERE f.atom_id LIKE f.cassini||'#%'),
cas AS (
  SELECT m.cassini, g.periode gp, min(a.d) d, count(*) n, min(a.d) a0, max(a.d) a1
    FROM meres m JOIN atom_geom_anr g ON g.atom_id=m.cassini JOIN ans a ON g.periode @> a.d
   WHERE NOT EXISTS (SELECT 1 FROM membership x WHERE x.atom_id=m.cassini AND x.periode @> a.d)
     AND EXISTS (SELECT 1 FROM membership x JOIN atom f ON f.atom_id=x.atom_id
                  WHERE f.cassini=m.cassini AND f.atom_id<>m.cassini AND x.periode @> a.d)
   GROUP BY 1,2),
r AS (
 SELECT c.cassini, c.a0, c.a1, c.n,
   (SELECT ST_Area(ST_Difference(g.geom, coalesce(ST_Union(coalesce(fa.geom, fg.geom)),ST_GeomFromText('POLYGON EMPTY',2154))))/1e6
      FROM atom f
      LEFT JOIN atom_geom_anr fa ON fa.atom_id=f.atom_id AND fa.periode @> c.d
      LEFT JOIN atom_geom fg ON fg.atom_id=f.atom_id
     WHERE f.cassini=c.cassini AND f.atom_id<>c.cassini
       AND EXISTS (SELECT 1 FROM membership x WHERE x.atom_id=f.atom_id AND x.periode @> c.d)) km2,
   (SELECT string_agg(DISTINCT u.dep, ',') FROM membership x JOIN atom f ON f.atom_id=x.atom_id
      JOIN unit u ON u.unit_id=x.unit_id AND u.niveau=x.niveau WHERE f.cassini=c.cassini) deps
 FROM cas c JOIN atom_geom_anr g ON g.atom_id=c.cassini AND g.periode=c.gp)
SELECT * FROM r WHERE km2 > 0.05 ORDER BY km2 DESC;
