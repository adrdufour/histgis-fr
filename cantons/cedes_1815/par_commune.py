"""Partage chaque canton cédé (forme en base, § 266) entre ses anciennes communes.

    /usr/bin/python3 cantons/cedes_1815/par_commune.py UNITES.json SORTIE.csv

UNITES.json : sortie d'`affecte.py`. Lit `communes.csv` et `noms_1815.csv` ; ne modifie pas la base
(formes lues dans `histgis`, calcul en tables temporaires dans `histgis_essai`).
Le contour des cantons ne bouge pas : les écarts de lisière vont à la commune voisine."""
import csv, json, os, subprocess, sys, collections
from osgeo import ogr, gdal
ogr.UseExceptions(); gdal.PushErrorHandler('CPLQuietErrorHandler'); csv.field_size_limit(10**9)
ICI = os.path.dirname(os.path.abspath(__file__)); UNITES, SORTIE = sys.argv[1:3]
def psql(base, q):
    o = subprocess.run(['psql', '-X', base, '-AtqX', '-v', 'ON_ERROR_STOP=1'], input=q, text=True, capture_output=True)
    assert o.returncode == 0, o.stderr
    return o.stdout.splitlines()
K = [l.split('|') for l in psql('histgis', "select substr(atom_id,7), st_astext(geom) from histgis.atom_geom where atom_id like 'C1815-%' and atom_id not like '%/%' order by 1")]
assert len(K) == 23
W = {(u['pays'], u['nom']): u['wkt'] for u in json.load(open(UNITES))}
# nom d'époque, et commune mère des communes nées après 1815
X = {(r['pays'], r['commune']): r for r in csv.DictReader(open(ICI + '/noms_1815.csv'))}
L = []
for r in csv.DictReader(open(ICI + '/communes.csv')):
    k = (r['pays'], r['commune'])
    if r['canton'] and k in W:
        for c in r['canton'].split(' + '): L.append((c, X[k]['nom_1815'], k))
q = "CREATE TEMP TABLE u(id int, g geometry);\nCOPY u FROM STDIN;\n"
ids = {}
for c, n, k in L: ids.setdefault(k, len(ids))
for k, i in ids.items(): q += f"{i}\tSRID=2154;{W[k]}\n"
q += "\\.\nCREATE TEMP TABLE a(c text, n text, id int);\nCOPY a FROM STDIN;\n" + ''.join(f"{c}\t{n}\t{ids[k]}\n" for c, n, k in L)
q += "\\.\nCREATE TEMP TABLE k(c text, g geometry);\nCOPY k FROM STDIN;\n" + ''.join(f"{c}\tSRID=2154;{g}\n" for c, g in K) + "\\.\n"
q += """
UPDATE u SET g = ST_CollectionExtract(ST_MakeValid(ST_SnapToGrid(ST_MakeValid(g), 0.1)), 3);
CREATE TEMP TABLE l AS SELECT ST_SimplifyPreserveTopology((ST_Dump(ST_LineMerge(ST_UnaryUnion(ST_Collect(ST_Boundary(g)))))).geom, 8) g FROM u;
CREATE TEMP TABLE p AS SELECT (ST_Dump(ST_Polygonize(x.u))).geom g FROM (SELECT ST_UnaryUnion(ST_Collect(g)) u FROM l) x;
CREATE INDEX ON u USING gist(g);
CREATE TEMP TABLE v AS SELECT id, ST_Union(g) g FROM (
  SELECT DISTINCT ON (p.g) u.id, p.g FROM p JOIN u ON ST_Contains(u.g, ST_PointOnSurface(p.g)) ORDER BY p.g, u.id) z GROUP BY id;
CREATE TEMP TABLE t AS
  SELECT a.c, a.n, ST_CollectionExtract(ST_Intersection(ST_Union(v.g), k.g), 3) g FROM a JOIN v USING (id) JOIN k USING (c) GROUP BY a.c, a.n, k.g;
CREATE TEMP TABLE reste AS SELECT row_number() OVER () i, c, g FROM (
  SELECT k.c, (ST_Dump(ST_Difference(k.g, (SELECT ST_Union(t.g) FROM t WHERE t.c = k.c)))).geom g FROM k) z WHERE ST_Area(g) > 0;
-- Neunkirchen-lès-Bouzonville, française aujourd'hui : ajoutée à Rellingen par `neunkirchen.py`, sans unité cadastrale allemande.
INSERT INTO t SELECT c, 'Neunkirchen-lès-Bouzonville', g FROM reste WHERE c = 'Rellingen' AND ST_Area(g) > 1e6;
DELETE FROM reste WHERE c = 'Rellingen' AND ST_Area(g) > 1e6;
CREATE TEMP TABLE don AS SELECT DISTINCT ON (r.i) r.i, t.c, t.n, r.g, ST_Area(r.g) s FROM reste r JOIN t ON t.c = r.c AND ST_DWithin(t.g, r.g, 200)
  ORDER BY r.i, ST_Area(ST_Intersection(ST_Buffer(r.g, 5), t.g)) DESC, ST_Distance(t.g, r.g);
SELECT 'R|' || c || '|' || n || '|' || round((s/1e4)::numeric, 1) FROM don WHERE s > 20000 ORDER BY s DESC;
SELECT 'P|' || r.c || '|' || round((ST_Area(r.g)/1e4)::numeric, 2) FROM reste r WHERE NOT EXISTS (SELECT 1 FROM don d WHERE d.i = r.i);
SELECT 'G|' || t.c || '|' || t.n || '|' || ST_AsText(ST_Multi(ST_CollectionExtract(ST_MakeValid(
  ST_Union(t.g, coalesce((SELECT ST_Union(d.g) FROM don d WHERE d.c = t.c AND d.n = t.n), 'SRID=2154;POLYGON EMPTY'::geometry))), 3)), 3) FROM t ORDER BY 1;
"""
G = []
for l in psql('histgis_essai', q):
    if l[0] == 'G': G.append(l.split('|')[1:])
    else: print({'R': 'lisière donnée (ha)', 'P': 'PERDU (ha)'}[l[0]], l[2:])
attendus = {(c, n) for c, n, _ in L} | {('Rellingen', 'Neunkirchen-lès-Bouzonville')}
print('communes', len(G), 'attendues', len(attendus), 'manquent', attendus - {(c, n) for c, n, _ in G})
with open(SORTIE, 'w') as f:
    w = csv.writer(f); w.writerow(['atom_id', 'canton_atom', 'nom', 'wkt'])
    for c, n, g in G: w.writerow([f'C1815-{c}/{n}', 'C1815-' + c, n, g])
