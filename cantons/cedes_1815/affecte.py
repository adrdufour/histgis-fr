import json,glob,sys
from osgeo import ogr,osr
ogr.UseExceptions(); D=sys.argv[1]
def srs(n):
    s=osr.SpatialReference(); s.ImportFromEPSG(n); s.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER); return s
L=srs(2154)
def lire(p): return [json.loads(l) for l in open(p) if l.strip()]
def G(o):
    g=ogr.CreateGeometryFromJson(json.dumps(o)); return g if g.IsValid() else g.MakeValid()
U=[]
def add(pays,nom,com,g,ct=None):
    g=g.Clone(); g.FlattenTo2D()
    if ct: g.Transform(ct)
    if not g.IsValid(): g=g.MakeValid()
    U.append((pays,nom,com,g))
ct=osr.CoordinateTransformation(srs(31370),L)
for p in sorted(glob.glob(D+'/be/*.shp')):
    ds=ogr.Open(p); l=ds.GetLayer(0); ch=[l.GetLayerDefn().GetFieldDefn(i).GetName() for i in range(l.GetLayerDefn().GetFieldCount())]
    c=[x for x in ch if 'NameFRE' in x][0]
    for f in l: add('BE',f.GetField(c),p[-9:-4],f.GetGeometryRef(),ct)
for f in json.load(open(D+'/rlp/gemarkungen.geojson'))['features']:
    add('RLP',f['properties']['gemarkung'],f['properties']['gemeinde'],G(f['geometry']))
ct=osr.CoordinateTransformation(srs(4326),L)
for p in glob.glob(D+'/sl/p*.json'):
    for f in json.load(open(p))['features']:
        if f['properties']['ART']=='Gemarkung': add('SL',f['properties']['NAME'],f['properties']['GEMEINDE'],G(f['geometry']),ct)
C=[(x['id'][6:],G(x['g'])) for x in lire(D+'/travail/croquis.jsonl')]
print(len(U),'unités cadastrales')
# contrôle du calage : recouvrement avec la France d'aujourd'hui
Fr=ogr.Geometry(ogr.wkbMultiPolygon)
P={'08':'BE','02':'BE','59':'BE','67':'RLP','57':'SL','54':'BE','55':'BE'}
FR=[(x['id'],x['nom'],G(x['g'])) for x in lire(D+'/travail/france.jsonl')]
out=[]
for pays,nom,com,g in U:
    e=g.GetEnvelope(); a=g.GetArea(); r=[]
    for n,c in C:
        q=c.GetEnvelope()
        if q[0]<e[1] and q[1]>e[0] and q[2]<e[3] and q[3]>e[2]:
            s=g.Intersection(c).GetArea()/a
            if s>.02: r.append((round(s,3),n))
    if not r and any(k in nom.upper() for k in ('PEISSANT','ROUVEROY','FAUROEULX','RANSCHBACH')): r=[(0.0,'')]
    if not r: continue
    fr=0
    for i,n,c in FR:
        q=c.GetEnvelope()
        if q[0]<e[1] and q[1]>e[0] and q[2]<e[3] and q[3]>e[2]: fr+=g.Intersection(c).GetArea()/a
    r.sort(reverse=True); tot=sum(x for x,_ in r)
    out.append(dict(pays=pays,nom=nom.split('DIV/')[-1].strip('/'),com=com,km2=round(a/1e6,2),parts=r,tot=round(tot,3),fr=round(fr,3),wkt=g.ExportToWkt()))
json.dump(out,open(D+'/travail/unites.json','w'))
for n,_ in C:
    m=[x for x in out if x['parts'][0][1]==n and x['tot']>=.5]
    print(f"\n## {n} croquis {_.GetArea()/1e6:.0f} km2 ; communes {sum(x['km2'] for x in m):.0f} km2 :",', '.join(x['nom']+('' if x['parts'][0][0]>=.8 else f"[{x['parts'][0][0]:.2f}"+(f"/{x['parts'][1][1]} {x['parts'][1][0]:.2f}" if len(x['parts'])>1 else '')+']') for x in sorted(m,key=lambda x:x['nom'])))
print('\n## écartées, recouvrement 15-50 % :',', '.join(f"{x['nom']}({x['parts'][0][1]} {x['tot']:.2f})" for x in out if .15<x['tot']<.5))
print('\n## mordent la France > 3 % :',', '.join(f"{x['nom']} {x['fr']}" for x in out if x['fr']>.03))
