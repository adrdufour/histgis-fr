"""Blancs de la carte exportée : contour du département moins l'union des unités
(cantons, circonscriptions), année par année. Lecture seule des fichiers.

    cd ~/Téléchargements/projet_carte
    ~/miniforge3/envs/histgis/bin/python cartes/blancs_carte.py build/diag/blancs_carte_AAAA-MM-JJ.csv

Lit `cartes/web/donnees` (métropole), 6 processus, environ 8 minutes. Le contour
étant l'union des cantons, le blanc des cantons est nul par construction : la
mesure vaut pour les circonscriptions. Morceaux de moins d'un hectare écartés.
Première mesure : 19 décembre 2026 (JOURNAL.md)."""
import json, sys, os, glob, csv
from multiprocessing import Pool
import shapely
from shapely.geometry import shape
from shapely.ops import unary_union, transform
import math
# Pas de pyproj dans l'environnement : projection équirectangulaire locale,
# recentrée par département (erreur d'aire < 1 % à l'échelle d'un département).
LAT0 = [46.5]
def T(x, y, z=None):
    import numpy as np
    k = math.cos(math.radians(LAT0[0]))
    return (np.asarray(x) * 111320.0 * k, np.asarray(y) * 110574.0)
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'web', 'donnees')
racine = json.load(open(f'{R}/index.json'))
abs_circo = racine.get('absences_circo', [])

def l93(g):
    return transform(T, g)

def un_dep(dep):
    b = f'{R}/dep/{dep}'
    try:
        idx = json.load(open(f'{b}/index.json'))
        cont = json.load(open(f'{b}/contours.json'))
    except Exception as e:
        return [(dep, None, None, None, None, f'lecture: {e}')]
    cyears = sorted(int(k) for k in cont)
    LAT0[0] = shape(cont[str(cyears[0])]).centroid.y
    cache_c = {}; cache_u = {}; out = []
    for an, cfg in sorted(idx['annees'].items(), key=lambda t: int(t[0])):
        an = int(an)
        cy = max([y for y in cyears if y <= an] or [cyears[0]])
        if cy not in cache_c:
            cache_c[cy] = l93(shapely.make_valid(shape(cont[str(cy)])))
        C = cache_c[cy]
        for niv, k in (('canton', cfg.get('c')), ('circo', cfg.get('x'))):
            if niv == 'circo' and any(a <= an <= z for a, z, *_ in abs_circo):
                continue
            # Corse 1976-1977 : unités à cheval sur deux départements, déclarées.
            if niv == 'circo' and any(e[0] <= an <= e[1] and e[3] for e in idx.get('circo_a_cheval', [])):
                continue
            if not k:
                out.append((dep, an, niv, round(C.area/1e6, 2), None, 'aucun fichier')); continue
            cle = (niv, k, cy)
            if cle not in cache_u:
                f = f'{b}/{"c" if niv=="canton" else "x"}_{k}.json'
                d = json.load(open(f))
                us = [l93(shapely.make_valid(shape(u['g']))) for u in d['unites'] if u.get('g')]
                U = unary_union(us)
                vide = C.difference(U)
                # morceaux de plus d'1 ha seulement (lisières d'accrochage écartées)
                parts = [p for p in getattr(vide, 'geoms', [vide]) if p.area > 1e4]
                cache_u[cle] = (round(sum(p.area for p in parts)/1e6, 2), len(parts))
            km2, n = cache_u[cle]
            out.append((dep, an, niv, km2, n, k))
    return out

if __name__ == '__main__':
    deps = [d['code'] for d in racine['departements'] if len(d['code']) == 2]
    with Pool(6) as p:
        res = p.map(un_dep, deps, chunksize=1)
    with open(sys.argv[1], 'w', newline='') as f:
        w = csv.writer(f); w.writerow(['dep', 'annee', 'niveau', 'km2_blanc', 'morceaux', 'fichier'])
        for r in res:
            w.writerows(r)
