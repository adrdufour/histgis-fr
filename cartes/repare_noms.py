#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
repare_noms.py — remet les noms ANR dans des `communes.json` déjà exportés.

    python3 cartes/repare_noms.py cartes/web/donnees              # à blanc
    python3 cartes/repare_noms.py cartes/web/donnees 02 75        # une sélection
    python3 cartes/repare_noms.py cartes/web/donnees --ecrire

`anr_commune` était UNLOGGED : PostgreSQL l'a vidée après un arrêt brutal, et
`export_web.py` y lit les noms d'époque sans avertir quand elle est vide
(22 décembre 2026). Les tracés et les unités n'en dépendent pas : seuls `n`,
`nm` et `ns` de `communes.json` sont à refaire, sans recalcul de la partition.

Mêmes requêtes et même règle que `exporte_departement()`. Rien d'autre n'est
modifié, et chaque fichier est remplacé d'un seul coup.
"""
import argparse
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_web as E  # noqa: E402


def noms(cur, dep):
    """atom_id -> {n, nm?, ns?}, comme dans `exporte_departement()`."""
    sql = E.sql_communes(E.existe(cur, "noms_geofla"),
                         E.existe(cur, "geofla_commune"),
                         E.existe(cur, "insee_mvt"), True)
    cur.execute(sql, {"dep": dep})
    lignes = cur.fetchall()
    chrono = E.chronologies(cur, dep)
    chrono_anr = E.chronologies_anr(cur, [l[0] for l in lignes if not l[3]])
    out = {}
    for atom_id, insee, _cassini, _fraction, _partagee, nom, _disparue in lignes:
        c = out[atom_id] = {"n": nom}
        if insee and insee.strip() in chrono:
            c["nm"] = chrono[insee.strip()]
        suite, vivant = chrono_anr.get(atom_id, ([], True))
        if suite and not vivant:
            c["n"] = suite[-1][1]
            if len(suite) > 1 or suite[-1][1] != nom:
                c["nm"], c["ns"] = suite, "anr"
        elif len(suite) > 1:
            suite[-1][1] = nom
            propre = [suite[0]]
            for seg in suite[1:]:
                if seg[1] != propre[-1][1]:
                    propre.append(seg)
            if len(propre) > 1:
                c["nm"], c["ns"] = propre, "anr"
    return out


def un(args):
    dossier, dep, ecrire = args
    f = Path(dossier) / "dep" / dep / "communes.json"
    try:
        doc = json.loads(f.read_text(encoding="utf-8"))
        cx = E.connecte(readonly=True)
        N = noms(cx.cursor(), dep)
        cx.close()
    except Exception as e:  # noqa: BLE001 — rendu au parent, qui le compte
        return dep, None, f"{type(e).__name__}: {e}"
    change, absents = [], 0
    for atom_id, c in doc["communes"].items():
        if atom_id not in N:
            absents += 1        # plus rattaché en base : on n'y touche pas
            continue
        avant = {k: c[k] for k in ("n", "nm", "ns") if k in c}
        if avant == N[atom_id]:
            continue
        change.append((atom_id, avant, N[atom_id]))
        v = c.pop("v")
        for k in ("nm", "ns"):
            c.pop(k, None)
        c.update(n=N[atom_id]["n"])
        c["v"] = v
        c.update({k: x for k, x in N[atom_id].items() if k != "n"})
    if change and ecrire:
        tmp = f.with_name(".communes.json.neuf")
        tmp.write_text(E.serialise(doc), encoding="utf-8")
        os.replace(tmp, f)
    return dep, change, absents


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier", type=Path)
    ap.add_argument("deps", nargs="*")
    ap.add_argument("--ecrire", action="store_true")
    ap.add_argument("--jobs", type=int, default=3)
    a = ap.parse_args()
    cx = E.connecte(readonly=True)
    with cx.cursor() as cur:
        cur.execute("SELECT count(*) FROM anr_commune")
        n = cur.fetchone()[0]
    cx.close()
    if n < 40000:
        sys.exit(f"ARRÊT : anr_commune ne porte que {n} lignes (47 784 attendues).")
    # L'outre-mer (97x, 98x) n'a pas de noms ANR.
    deps = a.deps or sorted(p.name for p in (a.dossier / "dep").iterdir()
                            if len(p.name) == 2 and (p / "communes.json").exists())
    total, echecs = 0, 0
    with ProcessPoolExecutor(a.jobs) as ex:
        for dep, change, info in ex.map(un, [(a.dossier, d, a.ecrire) for d in deps]):
            if change is None:
                echecs += 1
                print(f"{dep} ÉCHEC {info}", file=sys.stderr)
                continue
            total += len(change)
            ex_ = f"  ex. {change[0][1]} -> {change[0][2]}" if change else ""
            print(f"{dep} {len(change):4d} noms, {info} atomes hors base{ex_}"[:260], flush=True)
    print(f"{total} communes {'réécrites' if a.ecrire else 'à réécrire (à blanc)'}, "
          f"{len(deps)} départements, {echecs} échec(s).")
    sys.exit(1 if echecs else 0)


if __name__ == "__main__":
    main()
