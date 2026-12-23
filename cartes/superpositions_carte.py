"""Superpositions de la carte exportée : unités d'un même niveau (cantons, ou
circonscriptions) qui se recouvrent, année par année. Lecture seule des fichiers.

    cd ~/Téléchargements/projet_carte
    ~/miniforge3/envs/histgis/bin/python cartes/superpositions_carte.py <sortie.csv> [dossier donnees]

Pendant de `blancs_carte.py`. Une ligne par couple d'unités et par suite
d'années consécutives. Recouvrements de moins de 5 ha écartés (lisières).
Première mesure : 22 décembre 2026 (JOURNAL.md)."""
import csv, json, math, os, sys
from multiprocessing import Pool
import numpy as np
import shapely
from shapely.geometry import shape
from shapely.ops import transform

SEUIL = 5e4  # m²
R = (sys.argv[2] if len(sys.argv) > 2 else
     os.path.join(os.path.dirname(os.path.abspath(__file__)), 'web', 'donnees'))


def metres(lat):
    k = math.cos(math.radians(lat))
    return lambda x, y, z=None: (np.asarray(x) * 111320.0 * k, np.asarray(y) * 110574.0)


def couples(chemin):
    us = [u for u in json.load(open(chemin))['unites'] if u.get('g')]
    if not us:
        return []
    g = [shape(u['g']) for u in us]
    T = metres(g[0].centroid.y)
    g = [transform(T, shapely.make_valid(x)) for x in g]
    out = []
    for i, j in shapely.STRtree(g).query(g, predicate='intersects').T:
        if i < j:
            a = g[i].intersection(g[j]).area
            if a > SEUIL:
                out.append((us[i]['id'], us[i]['nom'], us[j]['id'], us[j]['nom'], round(a / 1e6, 2)))
    return out


def un_dep(dep):
    b = f'{R}/dep/{dep}'
    idx = json.load(open(f'{b}/index.json'))
    vus, suites = {}, {}
    for an in sorted(int(a) for a in idx['annees']):
        cfg = idx['annees'][str(an)]
        for niv, k in (('canton', 'c'), ('circo', 'x')):
            if not cfg.get(k):
                continue
            f = f'{b}/{k}_{cfg[k]}.json'
            if f not in vus:
                vus[f] = couples(f)
            for c in vus[f]:
                cle = (dep, niv) + c[:4]
                s = suites.setdefault(cle, [])
                if s and s[-1][1] == an - 1:
                    s[-1][1] = an
                    s[-1][2] = max(s[-1][2], c[4])
                else:
                    s.append([an, an, c[4]])
    return [cle[:2] + tuple(p) + cle[2:] for cle, s in suites.items() for p in s]


if __name__ == '__main__':
    deps = sorted(d for d in os.listdir(f'{R}/dep') if len(d) == 2)
    with Pool(6) as p, open(sys.argv[1], 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['dep', 'niveau', 'de', 'a', 'km2_max', 'unite_1', 'nom_1', 'unite_2', 'nom_2'])
        for r in p.imap(un_dep, deps, chunksize=1):
            w.writerows(sorted(r))
