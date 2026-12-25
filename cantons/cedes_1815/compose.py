import json,sys,unicodedata,re,csv
from osgeo import ogr,gdal
ogr.UseExceptions(); gdal.PushErrorHandler('CPLQuietErrorHandler')
T=sys.argv[1]
N=lambda s:re.sub(r'[^A-Z]+',' ',unicodedata.normalize('NFKD',s.replace('ß','ss')).encode('ascii','ignore').decode().upper()).strip()
U=json.load(open(T+'/unites.json'))
ANN='Archives de l’État, ressorts depuis 1801'
TX={ # canton : (pays, source, communes) — listes d'époque seulement
'Dour':('BE',ANN,"Angre,Angreau,Athis,Audregnies,Autreppe,Baisieux,Blaugies,Dour,Elouges,Erquennes,Fayt-le-Franc,Marchipont,Montignies-sur-Roc,Onnezies,Quievrain,Roisin,Wiheries"),
'Merbes-le-Château':('BE',ANN,"Bersillies-l'Abbaye,Bienne-lez-Happart,Croix-lez-Rouveroy,Erquelinnes,Fauroeulx,Fontaine-Valmont,Grand-Reng,Hantes-Wiheries,Labuissiere,Leers-et-Fosteau,Merbes-le-Chateau,Merbes-Sainte-Marie,Montignies-Saint-Christophe,Peissant,Rouveroy,Sars-la-Buissiere,Solre-sur-Sambre"),
'Beaumont':('BE',ANN,"Beaumont,Froidchapelle,Fourbechies,Grandrieu,Leugnies,Leval-Chaudeville,Montbliart,Rance,Sautin,Sivry,Solre-Saint-Gery,Thirimont"),
'Solre-le-Château':('BE',ANN,"Barbencon,Boussu-lez-Walcourt,Erpion,Renlies,Vergnies"),
'Chimay':('BE',ANN,"Baileux,Bailievre,Beauwelz,Bourlers,Chimay,Forges,Forge-Philippe,L'Escaillere,Lompret,Macon,Macquenoise,Momignies,Monceau-Imbrechies,Riezes,Robechies,Saint-Remy,Salles,Seloignes,Vaulx-lez-Chimay,Villers-la-Tour,Virelles"),
'Landau':('RLP','Fargès-Méricourt 1816 (de.wikipedia)',"Arzheim,Dammheim,Herxheim,Herxheimweyher,Ingenheim,Landau,Nussdorf,Queichheim,Ranschbach,Bellheim,Knittelsheim,Impflingen,Insheim,Mörlheim"),
'Candel':('RLP','Fargès-Méricourt 1816 (de.wikipedia)',"Erlenbach bei Kandel,Freckenfeld,Hatzenbühl,Hayna,Jockgrim,Kandel,Minfeld,Rheinzabern,Rülzheim,Schaidt,Steinweiler,Vollmersweiler,Winden,Wörth,Hördt,Kuhardt,Leimersheim,Neupotz"),
'Lauterbourg':('RLP','de.wikipedia, Kanton Kandel',"Berg,Büchelberg,Hagenbach,Neuburg,Maximiliansau,Scheibenhardt"),
'Rellingen':('SL','Chastellux 1860 (fr.wikipedia), 1802',"Beaumarais,Picard,Beckingen,Bedersdorf,Büren,Dillingen,Düren,Eimersdorf,Erbringen,Saarfels,Felsberg,Fremersdorf,Fürweiler,Großhemmersdorf,Gerlfangen,Gisingen,Hargarten,Haustadt,Honzrath,Itzbach,Kerlingen,Kerprichhemmersdorf,Niederlimberg,Oberlimberg,Mechern,Merchingen,Niedaltdorf,Oberesch,Pachten,Rammelfangen,Rehlingen,Reimsbach,St. Barbara,Siersdorf,Wallerfangen"),
'Sarrelouis':('SL','Chastellux 1860 (fr.wikipedia), 1802',"Berus,Bisten,Differten,Ensdorf,Neuforweiler,Altforweiler,Griesborn,Hostenbach,Hülzweiler,Lisdorf,Fraulautern,Püttlingen,Roden,Saarlouis,Schaffhausen,Werbeln,Wadgassen,Überherrn"),
}
HORS={('BE',N(x)):ANN+' (canton de Thuin)' for x in 'Cour-sur-Heure,Nalinnes,Stree,Donstiennes,Biercee,Ragnies,Thuillies'.split(',')}
D={}
for c,(p,s,l) in TX.items():
    for x in l.split(','): D[(p,N(x))]=(c,s)
# les noms belges portent parfois un numéro de division
nu=lambda n:re.sub(r'\b\d+( DIV)?\b','',n).strip()
C={}
for l in open(T+'/croquis.jsonl'):
    if l.strip():
        x=json.loads(l); C[x['id'][6:]]=ogr.CreateGeometryFromJson(json.dumps(x['g'])).Buffer(0)
R=[];vu=set();G={}
extra=[]
for x in U:
    k=(x['pays'],N(nu(x['nom']))); g=ogr.CreateGeometryFromWkt(x['wkt']); at=x['parts'][0]
    atl=at[1] if x['tot']>=.5 else ''
    if k in D and not (k[1]=='BEAUMONT' and x['pays']!='BE'): c,s=D[k]; vu.add(k)
    elif k in HORS: c,s='',HORS[k]
    elif x['nom']=='Schweigen': c,s=at[1],'atlas (0,50 : au nord de la Lauter)'
    elif x['nom']=='Malstatt-Burbach': c,s='Saint-Jean','atlas (0,45 contre 0,46 : garde Saint-Jean d’un seul tenant)'
    elif x['nom']=='Bienwald':
        for c in('Candel','Lauterbourg'): pass
        a=g.Intersection(C['Candel'].Buffer(400)); G.setdefault('Candel',[]).append(a); G.setdefault('Lauterbourg',[]).append(g.Difference(a))
        R.append([x['pays'],'Bienwald',x['km2'],'Candel + Lauterbourg','','forêt coupée selon l’atlas',at[0],'à vérifier']); continue
    else: c,s=atl,'atlas'
    if not c and not atl: continue
    dou='' if s!='atlas' else ('à vérifier' if at[0]<.7 else '')
    if s!='atlas' and c!=atl: dou='texte ≠ atlas'
    R.append([x['pays'],x['nom'],x['km2'],c,atl,s,at[0],dou])
    if c: G.setdefault(c,[]).append(g)
man=[k for k in D if k not in vu]
print('nommées par les textes mais sous 2 % du croquis :',man)
json.dump([list(k)+list(D[k]) for k in man],open(T+'/manquantes.json','w'))
csv.writer(open(T+'/communes.csv','w')).writerows([['pays','commune','km2','canton','canton_atlas','source','part_atlas','remarque']]+sorted(R,key=lambda r:(r[3],r[1])))
out={}
for c,l in G.items():
    m=ogr.Geometry(ogr.wkbMultiPolygon)
    for g in l:
        for i in range(max(1,g.GetGeometryCount())) if g.GetGeometryName()!='POLYGON' else [None]:
            q=g if i is None else g.GetGeometryRef(i)
            if q.GetGeometryName()=='POLYGON': m.AddGeometry(q)
    out[c]=m.UnionCascaded().Buffer(15).Buffer(-15)
json.dump({c:json.loads(g.ExportToJson()) for c,g in out.items()},open(T+'/nouveaux.json','w'))
print(f"{'canton':20}{'atlas':>6}{'neuf':>6}{'commun':>7}  morceaux trous")
for c,g in sorted(out.items()):
    a=C.get(c); n=g.GetGeometryCount() if g.GetGeometryName()=='MULTIPOLYGON' else 1
    P=[g.GetGeometryRef(i) for i in range(n)] if g.GetGeometryName()=='MULTIPOLYGON' else [g]
    print(f"{c:20}{(a.GetArea()/1e6 if a else 0):6.0f}{g.GetArea()/1e6:6.0f}{(g.Intersection(a).GetArea()/a.GetArea() if a else 0):7.2f}  {[round(p.GetArea()/1e6,1) for p in P]} {[round(ogr.CreateGeometryFromWkt('POLYGON'+p.GetGeometryRef(i).ExportToWkt()[10:].join(['(',')'])).GetArea()/1e6,2) for p in P for i in range(1,p.GetGeometryCount())]}")
for r in ('texte ≠ atlas','à vérifier'):
    print('\n'+r,':',', '.join(f"{x[1]} [{x[4] or 'hors'}→{x[3] or 'hors'} {x[6]}]" for x in R if x[7]==r))
