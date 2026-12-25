#!/usr/bin/env python3
"""Cameroun (2e collège, 1946 et 1951) et Madagascar (1946). À jouer avant `rattacher_colonies.py`, qui le lit.

    python3 circo/rattacher_cameroun_madagascar.py

Écrit circo/cameroun_madagascar_rattachement.csv ; ne lit que les trames `om_*_src`, n'écrit rien en base.
Textes lus sur l'image : décret 46-2191 (JO 11 oct. 1946, p. 8622), décret 51-597 (JO 25 mai 1951, p. 5451).

Les décrets nomment des RÉGIONS et des DISTRICTS d'alors. Leur traduction en divisions d'aujourd'hui est faite de
mémoire, SANS source : colonne `mode`, `nomme` (nom du décret), `region_supposee`, ou `a_verifier` (douteux).
"""
import csv, subprocess, sys, collections

def sql(q):
    r = subprocess.run(["psql", "-d", "histgis", "-X", "--csv", "-t", "-c", q], capture_output=True, text=True, check=True)
    return list(csv.reader(r.stdout.splitlines()))

# département actuel : région d'alors, circonscription de 1946, de 1951
CMR = {}
def cm(region, c46, c51, *deps):
    for d in deps: CMR[d] = (region, c46, c51)
cm("M'Bam", "Nord", "3", "Mbam-et-Inoubou", "Mbam-et-Kim")
cm("Bamiléké", "Nord", "2", "Bamboutos", "Haut-Nkam", "Hauts-Plateaux", "Koung-Khi", "Menoua", "Mifi", "Ndé")
cm("Bamoun", "Nord", "1", "Noun")
cm("Nord-Cameroun", "Nord", "1", "Diamaré", "Mayo-Danay", "Mayo-Kani", "Mayo-Sava", "Mayo-Tsanaga", "Logone-et-Chari")
cm("Bénoué", "Nord", "1", "Bénoué", "Faro", "Mayo-Louti", "Mayo-Rey")
cm("Adamaoua", "Nord", "1", "Djérem", "Faro-et-Déo", "Mayo-Banyo", "Mbéré", "Vina")
cm("Wouri", "Sud", "2", "Wouri")
cm("Mongo", "Sud", "2", "Moungo")
cm("N'Kam", "Sud", "2", "Nkam")
cm("Sanaga-Maritime", "Sud", "2", "Sanaga-Maritime", "Nyong-et-Kellé")
cm("Kribi", "Sud", "2", "Océan")
cm("N'Tem", "Sud", "3", "Mvila", "Vallée-du-Ntem", "Dja-et-Lobo")
cm("Haut-Nyong", "Sud", "3", "Haut-Nyong")
cm("Boumba-Ngoko", "Sud", "3", "Boumba-et-Ngoko")
cm("Lom et Kadei", "Sud", "3", "Lom-et-Djérem", "Kadey")
cm("Nyong et Sanaga", "Sud", "3", "Haute-Sanaga", "Lekié", "Mefou-et-Afamba", "Mefou-et-Akono", "Mfoundi",
   "Nyong-et-Mfoumou", "Nyong-et-So'o")
# N'Kam n'est pas nommée en 1946 ; Nyong-et-Kellé (Éséka) et Ntui : région d'alors à confirmer
CMR_DOUTE = {"Nkam", "Nyong-et-Kellé"}
CMR_DOUTE_ARR = {"Ntui", "Mbangassina"}

# région actuelle : (région d'alors, 1er collège, 2e collège)
T, F, D = ("Tananarive", "1", "Centre"), ("Fianarantsoa", "1", "Centre"), ("Fort-Dauphin", "2", "Est")
MDG = {**dict.fromkeys(["Analamanga", "Itasy", "Vakinankaratra", "Bongolava"], T),
       "Alaotra Mangoro": ("Tananarive", "1", "Est"),
       **dict.fromkeys(["Analanjirofo", "Atsinanana", "Ambatosoa"], ("Tamatave", "1", "Est")),
       **dict.fromkeys(["Amoron I Mania", "Haute Matsiatra"], F),
       **dict.fromkeys(["Vatovavy", "Fitovinany"], ("Fianarantsoa", "1", "Est")),
       **dict.fromkeys(["Atsimo Atsinanana", "Androy", "Anosy"], D), "Ihorombe": ("Fort-Dauphin", "2", "Centre"),
       **dict.fromkeys(["Diana", "Sava"], ("Diego-Suarez", "2", "Ouest")),
       **dict.fromkeys(["Boeny", "Betsiboka", "Sofia"], ("Majunga", "2", "Ouest")),
       "Melaky": ("Majunga ou Morondava", "2", "Ouest"),
       "Menabe": ("Morondava", "2", "Ouest"), "Atsimo Andrefana": ("Tuléar", "2", "Ouest")}
MDG_DISTRICT = {"Antalaha": ("Diego-Suarez", "2", "Est"), "Andapa": ("Diego-Suarez", "2", "Est"),
                "Betroka": ("Fort-Dauphin", "2", "Centre")}
MDG_NOMME = {"Ambositra", "Ambatofinandrahana", "Ambohimahasoa", "Ambalavao", "Mananjary", "Nosy-Varika", "Ifanadiana",
             "Manakara Atsimo", "Vohipeno", "Ambatondrazaka", "Moramanga", "Ihosy", "Ivohibe", "Betroka", "Antalaha",
             "Andapa", "Fianarantsoa I"}
MDG_DOUTE = {"Ikongo", "Andilamena", "Fenoarivobe", "Farafangana", "Vangaindrano", "Vondrozo", "Midongy-Atsimo",
             "Befotaka", "Iakora"}

L = []
for c, n, d in sql("SELECT adm3_pcode, adm3_name, adm2_name FROM histgis.om_cmr_src WHERE NOT sous_mandat_britannique ORDER BY 1"):
    reg, a, b = CMR.get(d) or sys.exit(f"département inconnu : {d}")
    mode = "a_verifier" if d in CMR_DOUTE or n in CMR_DOUTE_ARR else "region_supposee"
    L += [["CMR", c, n, d, reg, "1946-11-10", "1951-06-17", "2e", a, mode], ["CMR", c, n, d, reg, "1951-06-17", "1958-12-08", "2e", b, mode]]
for c, n, d in sql("SELECT adm2_pcode, adm2_name, adm1_name FROM histgis.om_mdg_src ORDER BY 1"):
    reg, a, b = MDG_DISTRICT.get(n) or MDG.get(d) or sys.exit(f"région inconnue : {d}")
    mode = "nomme" if n in MDG_NOMME else "a_verifier" if n in MDG_DOUTE else "region_supposee"
    L += [["MDG", c, n, d, reg, "1946-11-10", "1958-12-08", "1er", a, mode], ["MDG", c, n, d, reg, "1946-11-10", "1958-12-08", "2e", b, mode]]

with open("circo/cameroun_madagascar_rattachement.csv", "w", newline="", encoding="utf-8") as f:
    o = csv.writer(f, lineterminator="\n")
    o.writerow("dep,pcode,nom,division_actuelle,region_epoque,du,au,college,circo,mode".split(","))
    o.writerows(L)
for k, v in sorted(collections.Counter((r[0], r[5][:4], r[7], r[8], r[9]) for r in L).items()): print(*k, v)
