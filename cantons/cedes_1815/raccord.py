import json,sys,csv,collections
from osgeo import ogr,gdal
ogr.UseExceptions(); gdal.PushErrorHandler('CPLQuietErrorHandler'); csv.field_size_limit(10**9)
T,OUT,ZONE=sys.argv[1:4]
ZN={'67':['Landau','Candel','Bergzabern','Lauterbourg','Wissembourg'],'57':['Rellingen','Sarrelouis','Sarrebrück','Saint-Jean']}
J=lambda o:ogr.CreateGeometryFromJson(json.dumps(o)).Buffer(0)
def U(l):
    m=ogr.Geometry(ogr.wkbMultiPolygon)
    for g in l:
        for p in polys(g): m.AddGeometry(p)
    return m.UnionCascaded()
def polys(g):
    if g is None or g.IsEmpty(): return []
    if g.GetGeometryName()=='POLYGON': return [g.Clone()]
    return [q for i in range(g.GetGeometryCount()) for q in polys(g.GetGeometryRef(i).Clone())] if g.GetGeometryCount() and g.GetGeometryName()!='LINESTRING' else []
N={}; vus=None
for c,o in json.load(open(T+'/nouveaux.json')).items():
    if (ZONE in ZN and c not in ZN[ZONE]) or (ZONE=='BE' and c in ZN['67']+ZN['57']): continue
    g=J(o).SimplifyPreserveTopology(2).Buffer(0)
    if vus is not None: g=g.Difference(vus)
    N[c]=g; vus=g if vus is None else vus.Union(g)
crq=U([J(json.loads(l)['g']) for l in open(T+'/croquis.jsonl') if l.strip()])
zone=vus.Simplify(100).Buffer(1500); F=[]
for l in open(T+'/france.jsonl'):
    if not l.strip(): continue
    g=J(json.loads(l)['g']).SimplifyPreserveTopology(1).Buffer(0)
    if g.Intersects(zone): F+= [p for p in polys(g.Intersection(zone).Difference(crq)) if p.GetArea()>2000]
F=U(F); W=vus.Union(F)
trous=W.Buffer(100).Buffer(-100).Difference(W); nb=0;a=0
for p in polys(trous):
    if p.GetArea()<1: continue
    b=p.Buffer(3); s={c:b.Intersection(g).GetArea() for c,g in N.items() if g.Intersects(b)}
    if s and max(s.values())>0: c=max(s,key=s.get); N[c]=N[c].Union(p); nb+=1; a+=p.GetArea()
print('jours comblés',nb,round(a/1e6,2),'km2')
import subprocess
q="CREATE TEMP TABLE n(c text, g geometry);\nCOPY n FROM STDIN;\n"+"".join(c+"\tSRID=2154;"+g.ExportToWkt()+"\n" for c,g in N.items())+"\\.\n"+"""
UPDATE n SET g=ST_CollectionExtract(ST_MakeValid(ST_SnapToGrid(g,0.1)),3);
CREATE TEMP TABLE l AS SELECT ST_SimplifyPreserveTopology((ST_Dump(ST_LineMerge(ST_UnaryUnion(ST_Collect(ST_Boundary(g)))))).geom,8) g FROM n;
CREATE TEMP TABLE p AS SELECT (ST_Dump(ST_Polygonize(u))).geom g FROM (SELECT ST_UnaryUnion(ST_Collect(g)) u FROM l) x;
SELECT c||'|'||ST_AsText(ST_Multi(ST_Union(pg)),2) FROM (SELECT DISTINCT ON (p.g) n.c, p.g pg FROM p JOIN n ON ST_Contains(n.g,ST_PointOnSurface(p.g)) ORDER BY p.g) z GROUP BY c;
"""
o=subprocess.run(['psql','histgis_essai','-AtqX','-v','ON_ERROR_STOP=1'],input=q,text=True,capture_output=True); assert o.returncode==0,o.stderr
R={l.split('|')[0]:ogr.CreateGeometryFromWkt(l.split('|')[1]) for l in o.stdout.splitlines() if '|' in l}
R={c:(g if g.IsValid() else U(polys(g.MakeValid()))) for c,g in R.items()}
assert set(R)==set(N)
COL={'Dour':'59-Douai','Merbes-le-Château':'59-Avesnes','Beaumont':'59-Avesnes','Solre-le-Château':'59-Avesnes','Bouillon':'08-Sedan','Rellingen':'57-Thionville','Sarrelouis':'57-Thionville','Sarrebrück':'57-Sarreguemines','Saint-Jean':'57-Sarreguemines'}
for c in('Landau','Candel','Bergzabern','Lauterbourg','Wissembourg'): COL[c]='67-Wissembourg'
com=collections.defaultdict(list)
for r in csv.DictReader(open(T+'/communes.csv')):
    for c in r['canton'].split(' + '): com[c].append(r['commune'])
with open(OUT,'w') as f:
    w=csv.writer(f); w.writerow(['atom_id','nom','dep','college','communes','wkt'])
    for c in sorted(R):
        k=COL.get(c,'08-Rocroi')
        g=R[c].Union(R[c].Buffer(40).Intersection(F)) # déborde sur la France : la base recoupe
        for o in R:
            if o!=c: g=g.Difference(R[o])
        m=ogr.Geometry(ogr.wkbMultiPolygon)
        for p in polys(g):
            if p.GetArea()>1e4: m.AddGeometry(p)
        g=ogr.CreateGeometryFromWkt(m.ExportToWkt())
        import re
        wkt=re.sub(r'(\d+)\.(\d)\d*',r'\1.\2',m.ExportToWkt())
        w.writerow(['C1815-'+c,c,k[:2],k+'@1815',len(com[c]),wkt])
        d=R[c].Difference(F); print(f"{c:20}{N[c].GetArea()/1e6:7.1f}{R[c].GetArea()/1e6:7.1f}  hors France {d.GetArea()/1e6:6.1f}")
