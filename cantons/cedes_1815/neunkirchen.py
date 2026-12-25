"""Ajoute à Rellingen Neunkirchen-lès-Bouzonville (57502, atome 25379) : liste de 1802
(« Nunkirchen »), française aujourd'hui, sans canton dans la base avant 1837. Après raccord.py."""
import csv, re, subprocess, sys
from osgeo import ogr
ogr.UseExceptions(); csv.field_size_limit(10**9)
p = sys.argv[1]; R = list(csv.DictReader(open(p)))
w = subprocess.run(['psql', '-X', 'histgis', '-Atc', "select st_astext(st_makevalid(geom)) from histgis.atom_geom where atom_id='25379'"],
                   text=True, capture_output=True, check=True).stdout
n = ogr.CreateGeometryFromWkt(w).Buffer(30)
for r in R:
    if r['nom'] != 'Rellingen':
        n = n.Difference(ogr.CreateGeometryFromWkt(r['wkt']).Buffer(0))
for r in R:
    if r['nom'] == 'Rellingen' and r['communes'] == '43':
        g = ogr.ForceToMultiPolygon(ogr.CreateGeometryFromWkt(r['wkt']).Buffer(0).Union(n))
        r['wkt'] = re.sub(r'(\d+)\.(\d)\d*', r'\1.\2', g.ExportToWkt()); r['communes'] = '44'
with open(p, 'w') as f:
    o = csv.DictWriter(f, R[0].keys()); o.writeheader(); o.writerows(R)
