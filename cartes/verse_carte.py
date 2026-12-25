#!/usr/bin/python3
"""Verse des départements exportés dans la carte servie, une session à la fois.

    /usr/bin/python3 cartes/verse_carte.py SOURCE DEP [DEP…]            # à blanc
    /usr/bin/python3 cartes/verse_carte.py SOURCE DEP [DEP…] --ecrire

SOURCE est le dossier `--sortie` d'un export FINI de `export_web.py`. À blanc, le
script dit ce qui changerait : années dont les rattachements diffèrent, communes
ajoutées ou retirées, tracés modifiés. À lire avant d'écrire.

- Un verrou (`build/.verse_carte.lock`) empêche deux versements simultanés, qui
  se voleraient l'index racine.
- La version remplacée va dans un dossier daté, `build/web_ancien/<date-heure>` :
  jamais écrasée, jamais effacée.
- Refus si l'export n'est pas fini, si un fichier manque ou si une année
  aujourd'hui servie disparaîtrait.

Ne refait pas `france.json` (`cartes/web/fonds_communes.py`).
"""
import argparse, fcntl, json, os, shutil, sys, time

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lire(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def controle(src, carte, dep):
    n, o = f"{src}/dep/{dep}", f"{carte}/dep/{dep}"
    ni, oi = lire(n + "/index.json"), lire(o + "/index.json")
    nc, oc = lire(n + "/communes.json")["communes"], lire(o + "/communes.json")["communes"]
    vus = {}

    def rat(base, k, sig):
        cle = (base, k, sig)
        if cle not in vus:
            # `x1` (1er collège, Algérie et Cameroun) : fichiers au préfixe `x`.
            vus[cle] = lire(f"{base}/{k[0]}_{sig}.json")["rattachement"] if sig else None
        return vus[cle]

    perdues, change = [], {"c": [], "x": [], "x1": []}
    for an in sorted(set(ni["annees"]) | set(oi["annees"])):
        a, b = oi["annees"].get(an, {}), ni["annees"].get(an, {})
        for k in ("c", "x", "x1"):
            avant, apres = rat(o, k, a.get(k)), rat(n, k, b.get(k))
            if avant is not None and apres is None:
                perdues.append(an + k)
            if avant != apres:
                change[k].append(int(an))
    if perdues:
        sys.exit(f"{dep} : années servies aujourd'hui et absentes de l'export : {perdues[:8]}")

    def plages(l):
        r = []
        for x in l:
            if r and r[-1][1] == x - 1:
                r[-1][1] = x
            else:
                r.append([x, x])
        return " ".join(f"{a}-{b}" if a != b else str(a) for a, b in r) or "aucune"

    traces = sum(1 for k in nc if k in oc and nc[k].get("v") != oc[k].get("v"))
    noms = sum(1 for k in nc if k in oc
               and any(nc[k].get(z) != oc[k].get(z) for z in ("n", "nm", "ns")))
    print(f"{dep} : cantons changés {plages(change['c'])} ; circonscriptions changées "
          f"{plages(change['x'])}"
          + (f" ; 1er collège {plages(change['x1'])}" if change["x1"] else "")
          + f"\n     communes +{len(set(nc) - set(oc))} "
          f"-{len(set(oc) - set(nc))} ; tracés modifiés {traces} ; noms modifiés {noms}")


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("source")
    p.add_argument("deps", nargs="+")
    p.add_argument("--ecrire", action="store_true")
    p.add_argument("--nouveau", action="append", default=[], metavar="DEP",
                   help="territoire que la carte n'a pas encore (répétable)")
    p.add_argument("--carte", default=RACINE + "/cartes/web/donnees")
    p.add_argument("--anciens", default=RACINE + "/build/web_ancien")
    a = p.parse_args()
    src, carte = os.path.abspath(a.source), os.path.abspath(a.carte)

    verrou = open(RACINE + "/build/.verse_carte.lock", "w")
    try:
        fcntl.flock(verrou, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        print("Un autre versement est en cours : j'attends qu'il finisse.", flush=True)
        fcntl.flock(verrou, fcntl.LOCK_EX)

    if not os.path.exists(src + "/index.json"):
        sys.exit("Pas d'index racine dans la source : export pas fini, ou interrompu.")
    neufs = {d["code"]: d for d in lire(src + "/index.json")["departements"]}
    servis = {d["code"] for d in lire(carte + "/index.json")["departements"]}
    for d in a.deps:
        if d not in neufs:
            sys.exit(f"{d} : absent de l'index de l'export.")
        if d in servis:
            controle(src, carte, d)
        elif d not in a.nouveau:
            sys.exit(f"{d} : absent de la carte. Territoire nouveau : ajouter --nouveau {d}.")
        elif os.path.exists(f"{carte}/dep/{d}"):
            sys.exit(f"{carte}/dep/{d} existe sans être dans l'index : à regarder.")
        else:
            ni = lire(f"{src}/dep/{d}/index.json")
            print(f"{d} : NOUVEAU sur la carte, années {ni.get('bornes')}, "
                  f"{len(lire(f'{src}/dep/{d}/communes.json')['communes'])} communes")
    if not a.ecrire:
        print("À blanc : rien n'est écrit. Ajouter --ecrire pour verser.")
        return

    # Copier d'abord tout, à côté : une copie qui échoue ne touche pas la carte.
    for d in a.deps:
        t = f"{carte}/dep/.{d}.neuf"
        if os.path.exists(t):
            sys.exit(f"{t} existe : reste d'un versement interrompu, à regarder.")
    for d in a.deps:
        shutil.copytree(f"{src}/dep/{d}", f"{carte}/dep/.{d}.neuf")
    garde = f"{a.anciens}/{time.strftime('%Y-%m-%d_%Hh%Mm%S')}"
    os.makedirs(garde + "/dep")
    shutil.copy2(carte + "/index.json", garde)
    for d in a.deps:
        if d in servis:
            shutil.move(f"{carte}/dep/{d}", f"{garde}/dep/{d}")
        os.rename(f"{carte}/dep/.{d}.neuf", f"{carte}/dep/{d}")
    idx = lire(carte + "/index.json")
    idx["departements"] = [neufs[x["code"]] if x["code"] in a.deps else x
                           for x in idx["departements"]]
    idx["departements"] += [neufs[d] for d in a.deps if d not in servis]
    with open(carte + "/.index.tmp", "w", encoding="utf-8") as f:
        json.dump(idx, f, ensure_ascii=False, separators=(",", ":"))
    os.replace(carte + "/.index.tmp", carte + "/index.json")
    print(f"Versés : {' '.join(a.deps)}. Version précédente : {garde}")


if __name__ == "__main__":
    main()
