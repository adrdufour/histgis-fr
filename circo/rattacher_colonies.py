#!/usr/bin/env python3
"""Divisions actuelles d'Algérie, du Cameroun et de Madagascar (trame OCHA) -> circonscriptions de 1945 à 1958.

    python3 circo/rattacher_colonies.py            # écrit circo/colonies_rattachement.csv
    python3 circo/rattacher_colonies.py --valider  # éprouve la règle de voisinage

Ne lit que `histgis.om_dza_src`, `om_cmr_src` et `om_mdg_src` (posées par
sql/charger_colonies.sh) ; n'écrit rien en base.

1. `circo/algerie_communes_1957.csv` : les communes de chaque arrondissement,
   décret 57-604 du 20 mai 1957 (JO du 21, p. 5051-5057). Texte de l'OCR,
   coquilles comprises.
2. Une commune actuelle est un REPÈRE quand elle porte le nom d'une commune de
   1957 (à moins de 45 km d'un repère du même arrondissement, 130 km si le nom
   est identique et unique), ou quand
   `circo/algerie_noms_1957.csv` donne son nom d'avant 1962. Cette seconde table
   est faite de mémoire, SANS source citée : à relire.
3. Les autres suivent le repère le plus proche de proche en proche, un
   changement de wilaya coûtant trois fois la distance (`voisinage`), et
   `voisinage_bordure` quand elles touchent un repère d'une autre
   circonscription : ce sont celles à relire en premier.
4. Steppe et Sahara, absents du décret : par wilaya (`regle_sud`).
5. 1945 : les « régions proprement sahariennes » sont hors de toute circonscription (décret du 17 août 1945,
   art. 4, JO du 19, p. 5172) : `circo_1945` est vide. Le décret du 8 janvier 1945 qui les définit n'est pas lu ;
   liste du décret 46-2199 (JO 12 oct. 1946, p. 8641). Tindouf, qu'elle ne nomme pas, est mise dehors : à vérifier.
6. Cameroun, 2e collège : `circo/cameroun_madagascar_rattachement.csv`.
"""
import collections, csv, heapq, math, re, subprocess, sys, unicodedata

PENALITE = 3
SORTIE = "circo/colonies_rattachement.csv"

C58 = {1: ["Alger-ville"], 2: ["Alger", "Maison-Blanche"], 3: ["Blida"],
 4: ["Médéa", "Boghari", "Paul-Cazelles", "Djelfa", "Aumale", "Tablat", "Bou-Saada", "Ouled-Djellal"],
 5: ["Orléansville", "Miliana", "Cherchell", "Duperré", "Ténès", "Teniet-el-Haad"],
 6: ["Tizi-Ouzou", "Fort-National", "Azazga", "Bouira", "Palestro", "Bordj-Menaiel"],
 7: ["Oran-ville"],
 8: ["Oran", "Aïn-Témouchent", "Perrégaux", "Sidi-Bel-Abbès", "Le Télagh", "Géryville", "Méchéria/Aïn-Séfra"],
 9: ["Tlemcen", "Béni-Saf", "Marnia", "Nemours", "Sebdou"], 10: ["Mostaganem", "Cassaigne"],
 11: ["Mascara", "Palikao", "Relizane", "Inkermann"], 12: ["Tiaret", "Saïda", "Frenda", "Aflou", "Vialar"],
 13: ["Constantine", "Aïn-Beïda", "Ain-M'Lila"],
 14: ["Philippeville", "Collo", "El-Milia", "Djidjelli", "Mila"],
 15: ["Batna", "Barika", "Biskra", "Corneille", "Arris", "Khenchela"],
 16: ["Bône", "La Calle", "Guelma", "Souk-Ahras", "Clairfontaine", "Tébessa"],
 17: ["Sétif", "Bordj-Bou-Arréridj", "Saint-Arnaud", "Kerrata", "M'Sila"],
 18: ["Bougie", "Akbou", "Sidi-Aich", "Lafayette"], "SAO": ["Saoura"], "OAS": ["Oasis"]}
CIRCO58 = {a: n for n, l in C58.items() for a in l}

SAOURA = {"Bashar", "Beni Abbes", "Tinduf", "Adrar", "Timimoune", "Bordj Badji Mokhtar"}
OASIS = {"Tamanrasset", "In Salah", "In Guezzam", "Illizi", "Djanet", "Ouargla", "Touggourt",
         "El Oued", "El M'Ghair", "Ghardaia", "El Menia"}
TIDIKELT = {"Aoulef", "Timokten", "Akabili", "Tit"}          # wilaya d'Adrar, annexe du Tidikelt
LAGHOUAT = {"Laghouat", "Ksar El Hirane", "Mekhareg", "Sidi Makhlouf", "Hassi Dhelaa", "Hassi R'Mel",
            "Ain Madhi", "Tadjrouna", "El Haouaita", "El Assafia", "Kheneg"}
# quartiers de la commune d'Alger de 1957 ; El-Biar, Kouba, Hussein-Dey, Bouzaréa,
# Saint-Eugène et Birmandreis étaient des communes à part
ALGER = {"Alger", "Sidi M'Hamed", "El Madania", "Hamma Anassers", "Bab El Oued", "Casbah",
         "Oued Koriche", "El Mouradia"}
# commune mixte de la Meskiana, à la 1re de Constantine en 1946
MESKIANA = {"Meskiana", "Behir Chergui", "Belala", "El Belala", "Rehia", "Dhalaa", "El Djazia"}
# homonymes : la commune de 1957 du même nom est ailleurs (vu aux enclaves formées)
HOMONYMES = {("Tifra", "Bejaia"), ("Taya", "Setif"), ("El Euch", "Bordj Bou Arreridj"),
             ("Souk El Khemis", "Bouira")}
# commune portant le nom du chef-lieu : premier repère de chaque arrondissement
SIEGES = {"Sétif": "Setif", "Médéa": "Medea"}


def cle(s):
    s = unicodedata.normalize("NFD", s.lower())
    s = "".join(c for c in s if c.isalnum() or c in " -'")
    s = re.sub(r"[-']", " ", s)
    s = re.sub(r"\b(el|al|les|la|le|l|es|et|ez|en|er|ed)\b", " ", s)
    for a, b in (("ii", "h"), ("ouled", "o"), ("oulad", "o"), ("oued", "w"), ("ain", "a"), ("beni", "b"),
                 ("bni", "b"), ("ou", "u"), ("dj", "j"), ("ch", "s"), ("sh", "s"), ("gh", "g"),
                 ("kh", "k"), ("ph", "f"), ("y", "i"), ("q", "k"), ("c", "k"), ("w", "u"), ("h", ""),
                 ("e", ""), ("z", "s")):
        s = s.replace(a, b)
    return re.sub(r"(.)\1", r"\1", s.replace(" ", ""))


def sql(q):
    r = subprocess.run(["psql", "-d", "histgis", "-At", "-F", "|", "-c", q],
                       capture_output=True, text=True, check=True)
    return [l.split("|") for l in r.stdout.splitlines() if l]


def km(a, b):
    return math.hypot((a[2] - b[2]) * 111.3 * math.cos(math.radians(35)), (a[3] - b[3]) * 111.2)


def charger():
    P = {r[0]: (r[1], r[2], float(r[3]), float(r[4])) for r in sql(
        "SELECT adm2_pcode, adm2_name, adm1_name, ST_X(p), ST_Y(p) FROM (SELECT *, "
        "ST_PointOnSurface(geom) p FROM histgis.om_dza_src) t ORDER BY 1")}
    V = collections.defaultdict(set)
    for a, b in sql("SELECT a.adm2_pcode, b.adm2_pcode FROM histgis.om_dza_src a JOIN histgis.om_dza_src b "
                    "ON a.adm2_pcode < b.adm2_pcode AND ST_Intersects(a.geom, b.geom) "
                    "WHERE ST_Length(ST_Intersection(a.geom, b.geom)::geography) > 50"):
        V[a].add(b); V[b].add(a)
    return P, V


def reperes(P):
    R = [(r["arrondissement_1957"], r["commune_ocr"])
         for r in csv.DictReader(open("circo/algerie_communes_1957.csv"))]
    arr = collections.defaultdict(set)
    for a, n in R:
        arr[n].add(a)
    par_nom = collections.defaultdict(list)
    for c, v in P.items():
        par_nom[(v[0], v[1])].append(c)
    S = {}
    for d in csv.DictReader(open("circo/algerie_noms_1957.csv")):
        c, a = par_nom.get((d["nom_actuel"], d["wilaya"])), arr.get(d["nom_1957"])
        if not c or not a:
            sys.exit(f"nom inconnu : {d}")
        if len(c) == 1 and len(a) == 1:
            S[c[0]] = (min(a), d["nom_1957"], "nom_ancien")
    idx = collections.defaultdict(list)
    for c, v in P.items():
        idx[cle(v[0])].append(c)
    ref = collections.defaultdict(list)
    for c, (a, _, _) in S.items():
        ref[a].append(P[c])
    for a in dict.fromkeys(a for a, _ in R):
        cs = idx.get(cle(SIEGES.get(a, a)), [])
        if len(cs) > 1:                                 # homonymes de clé : le nom même
            plat = lambda t: re.sub(r"\W", "", unicodedata.normalize("NFD", t).lower())
            cs = [c for c in cs if plat(P[c][0]) == plat(a)]
        if len(cs) == 1:
            ref[a].append(P[cs[0]])
        if not ref[a]:
            sys.exit(f"arrondissement sans repère : {a}")
    # nom écrit pareil et unique des deux côtés : portée de 130 km (le Sud est vide)
    plat = lambda t: re.sub(r"\W", "", unicodedata.normalize("NFD", t).lower())
    actuel, ancien = collections.Counter(plat(v[0]) for v in P.values()), collections.Counter(plat(n) for _, n in R)
    portee = lambda c, n: 130 if plat(P[c][0]) == plat(n) and actuel[plat(n)] == ancien[plat(n)] == 1 else 45
    while True:                                         # chaque repère trouvé étend la portée
        cand = collections.defaultdict(list)
        for a, n in R:
            for c in idx.get(cle(n), []):
                if c not in S and P[c][:2] not in HOMONYMES:
                    d = min(km(P[c], r) for r in ref[a])
                    if d < portee(c, n):
                        cand[c].append((d, a, n))
        neuf = False
        for c, l in cand.items():
            l.sort()
            if len({x[1] for x in l}) > 1 and l[1][0] < l[0][0] + 15:
                continue
            S[c] = (l[0][1], l[0][2], "meme_nom")
            ref[l[0][1]].append(P[c])
            neuf = True
        if not neuf:
            break
    return S


def sud(P, S):
    F = {}
    for c, (n, w, _, _) in P.items():
        if w in SAOURA:
            F[c] = "Oasis" if n in TIDIKELT else "Saoura"
        elif w in OASIS or (w == "Laghouat" and n in LAGHOUAT):
            F[c] = "Oasis"
        elif w == "Ouled Djellal":
            F[c] = "Ouled-Djellal"
        elif w == "Naâma":
            F[c] = "Méchéria/Aïn-Séfra"
        elif w == "El Bayadh" and c not in S:
            F[c] = "Géryville"
        elif w == "Djelfa" and c not in S:
            F[c] = "Djelfa"
        elif w == "Algiers" and n in ALGER:
            F[c] = "Alger-ville"
        elif w == "Oran" and n == "Oran":
            F[c] = "Oran-ville"
    return F


def etendre(base, P, V, F, cible=None):
    D, Q = {}, [(0, c, a) for c, a in base.items()]
    heapq.heapify(Q)
    while Q:
        d, c, a = heapq.heappop(Q)
        if c in D:
            continue
        D[c] = a
        if c == cible:
            return a
        for o in V[c]:
            if o not in D and o not in F:
                heapq.heappush(Q, (d + km(P[c], P[o]) * (1 if P[c][1] == P[o][1] else PENALITE), o, a))
    return D


def circo46(a, n, w):
    """2e collège, décret 46-2199 (JO 12 oct. 1946, p. 8641), traduit en arrondissements de 1957."""
    k = CIRCO58[a]
    if k == "SAO":
        return "Oran"
    if k == "OAS":
        return "Alger" if w in ("Ghardaia", "El Menia", "Laghouat") else "Constantine-1"
    if a == "Ouled-Djellal":                              # territoire de Touggourt
        return "Constantine-1"
    if k in (1, 2, 3, 4, 5, 6) or a == "Vialar":          # Sersou : Alger jusqu'en 1956
        return "Alger"
    if k in (7, 8, 9, 10, 11, 12):
        return "Oran"
    if k == 15 or a in ("Tébessa", "M'Sila") or n in MESKIANA and a == "Aïn-Beïda":
        return "Constantine-1"
    if a == "Clairfontaine":                              # Morsott ; le reste était à Sedrata
        return "Constantine-2" if w == "Souk Ahras" else "Constantine-1"
    if k in (17, 18) or a == "Djidjelli":                 # Djidjelli : arrondissement de Bougie
        return "Constantine-3"
    return "Constantine-2"


# parties « proprement sahariennes » : M'Zab et El-Goléa ; Touat-Gourara, Saoura, Taghit-Abadla, Tabelbala et
# Beni-Abbès ; El-Oued ; territoire des Oasis. Restent Laghouat, Colomb-Béchar, Touggourt et l'Oued Rhir.
SAHARIEN = {"Ghardaia", "El Menia", "Adrar", "Timimoune", "Bordj Badji Mokhtar", "Tinduf", "Beni Abbes", "El Oued",
            "Ouargla", "Tamanrasset", "In Guezzam", "In Salah", "Illizi", "Djanet"}
TAGHIT_ABADLA = {"Taghit", "Abadla", "Erg Ferradj", "Mechraa Houari Boumediene"}


def circo45(a, n, w):
    if w in SAHARIEN or w == "Bashar" and n in TAGHIT_ABADLA:
        return ""
    return circo46(a, n, w).split("-")[0]


def main():
    P, V = charger()
    S = reperes(P)
    F = sud(P, S)
    base = {c: v[0] for c, v in S.items() if c not in F}
    if "--valider" in sys.argv:
        ok = sum(CIRCO58.get(etendre({k: v for k, v in base.items() if k != c}, P, V, F, c))
                 == CIRCO58[base[c]] for c in base)
        print(f"repère retiré puis retrouvé (circonscription de 1958) : {ok}/{len(base)} = {ok/len(base):.1%}")
        return
    D = etendre(base, P, V, F)
    L = []
    for i, c in enumerate(sorted(P), 1):
        n, w = P[c][:2]
        if c in F:
            a, mode, anc = F[c], "regle_ville" if F[c].endswith("-ville") else "regle_sud", ""
        else:
            a = D.get(c) or sys.exit(f"commune sans arrondissement : {n}")
            if c in base:
                _, anc, mode = S[c]
            else:
                autres = {CIRCO58[base[o]] for o in V[c] if o in base} - {CIRCO58[a]}
                mode, anc = "voisinage_bordure" if autres else "voisinage", ""
        L.append([f"A{i:04d}", "DZA", c, n, w, anc, a, mode, circo46(a, n, w).split("-")[0],
                  circo45(a, n, w), circo46(a, n, w), "", CIRCO58[a]])
    K = {(r["pcode"], r["du"][:4]): r["circo"] for r in csv.DictReader(open("circo/cameroun_madagascar_rattachement.csv", encoding="utf-8"))
         if r["dep"] == "CMR"}
    for i, (c, n, d) in enumerate(sql("SELECT adm3_pcode, adm3_name, adm2_name FROM histgis.om_cmr_src "
                                      "WHERE NOT sous_mandat_britannique ORDER BY 1"), 1):
        L.append([f"C{i:04d}", "CMR", c, n, d, "", "", "region_epoque", "Cameroun", "Cameroun",
                  K[c, "1946"], K[c, "1951"], ""])
    # Madagascar : districts. Limites de 1945 non lues : celles du 1er collège de 1946, pour les deux collèges.
    M = collections.defaultdict(dict)
    for r in csv.DictReader(open("circo/cameroun_madagascar_rattachement.csv", encoding="utf-8")):
        if r["dep"] == "MDG":
            M[r["pcode"]][r["college"]] = r["circo"]
            M[r["pcode"]]["mode"] = r["mode"]
    for i, (c, n, d) in enumerate(sql("SELECT adm2_pcode, adm2_name, adm1_name FROM histgis.om_mdg_src ORDER BY 1"), 1):
        un = {"1": "Centre et Est", "2": "Ouest et Sud"}[M[c]["1er"]]
        L.append([f"M{i:04d}", "MDG", c, n, d, "", "", M[c]["mode"], un, un, M[c]["2e"], "", ""])
    with open(SORTIE, "w", newline="") as f:
        o = csv.writer(f, lineterminator="\n")
        o.writerow("atom_id,dep,pcode,nom,division_actuelle,nom_1957,arrondissement_1957,mode,departement,circo_1945,circo_1946,circo_1951,circo_1958".split(","))
        o.writerows(L)
    print(len(L), "lignes ;", dict(collections.Counter(r[7] for r in L)))
    for j in (8, 9, 10, 12):
        print(dict(collections.Counter(str(r[j]) for r in L if r[1] == "DZA")))


main()
