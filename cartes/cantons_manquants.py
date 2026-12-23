"""Communes sans canton sur la carte exportée, depuis 1946 : territoire des
circonscriptions que les cantons ne couvrent pas. `blancs_carte.py` ne peut pas
les voir, son contour étant l'union des cantons. Un processus par département
(GEOS plante parfois) :

    mkdir -p /tmp/mq
    ls cartes/web/donnees/dep | grep -E '^..$' | xargs -P 7 -I{} \\
        ~/miniforge3/envs/histgis/bin/python cartes/cantons_manquants.py cartes/web/donnees {} /tmp/mq
    cat /tmp/mq/*.csv > build/diag/cantons_manquants_AAAA-MM-JJ.csv

Colonnes : département, de, à, km2, longitude, latitude. 22 décembre 2026."""
import json,sys,math,csv,shapely
from shapely.geometry import shape
from shapely.ops import unary_union
R=sys.argv[1]
def f(d):
    b=f'{R}/dep/{d}'
    try: i=json.load(open(b+'/index.json'))
    except Exception as e: return [(d,0,0,0,0,'illisible')]
    U={};V={};S=[]
    def u(k,h):
        if (k,h) not in U: U[k,h]=unary_union([shapely.make_valid(shape(x['g'])) for x in json.load(open(f'{b}/{k}_{h}.json'))['unites'] if x.get('g')])
        return U[k,h]
    for y in sorted(map(int,i['annees'])):
        c=i['annees'][str(y)]
        if y<1946 or not c['c'] or not c['x']: continue
        k=(c['c'],c['x'])
        if k not in V:
            C,X=u('c',k[0]),u('x',k[1]); g=X.difference(C); q=111.32*110.57*math.cos(math.radians(X.centroid.y))
            V[k]=sorted([(round(p.area*q,2),round(p.representative_point().x,4),round(p.representative_point().y,4)) for p in getattr(g,'geoms',[g]) if p.area*q>0.3],reverse=True)
        for a,x,z in V[k]:
            for s in S:
                if s[2]==y-1 and abs(s[4]-x)<.02 and abs(s[5]-z)<.02: s[2]=y; s[4]=x;s[5]=z; break
            else: S.append([d,y,y,a,x,z])
    return S
if __name__=='__main__':
    r=f(sys.argv[2]); open(sys.argv[3]+'/'+sys.argv[2]+'.csv','w').writelines(','.join(map(str,s))+'\n' for s in r)
