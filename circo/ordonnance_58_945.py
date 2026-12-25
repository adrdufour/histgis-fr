# -*- coding: utf-8 -*-
"""
ordonnance_58_945.py — le tableau des circonscriptions de l'ordonnance
n° 58-945 du 13 octobre 1958 (JO du 14, `jorf_txt/JORF_19581014_241_col.txt`),
découpé par département et par circonscription, puis confronté à la lecture
de l'atlas de Gaudillère (`circo/regles_1958_1986.py`, REGLES_1958).

    python3 circo/ordonnance_58_945.py            # écrit circo/ordonnance_58_945.csv
                                                  # et circo/ordonnance_58_945_ecarts.csv

Le tableau est sur deux colonnes de mise en page (désignation, composition),
que l'OCR rend dans l'ordre. Les numéros de circonscription sont souvent
abîmés (« ^ra », « 2o », « i* ») : on ne s'y fie pas. Une circonscription
commence à chaque « Canton(s) de », « Commune(s) de », « Arrondissement »,
« Quartiers » en tête de ligne ; on vérifie le compte contre l'annonce
(« Trois circonscriptions. »).
"""
import csv, re, sys, unicodedata, os, importlib.util

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
SRC = os.path.join(RACINE, 'jorf_txt', 'JORF_19581014_241_col.txt')

NOMBRES = {'un': 1, 'une': 1, 'deux': 2, 'ceux': 2, 'trois': 3, 'quatre': 4, 'cinq': 5, 'six': 6,
           'sept': 7, 'huit': 8, 'neuf': 9, 'dix': 10, 'onze': 11, 'douze': 12, 'treize': 13,
           'quatorze': 14, 'quinze': 15, 'seize': 16, 'dix-sept': 17, 'dix-huit': 18,
           'dix-neuf': 19, 'vingt': 20, 'vingt-trois': 23, 'vingt-quatre': 24,
           'vingt et une': 21, 'vingt-deux': 22, 'trente et une': 31, 'cinquante-cinq': 55}

DEPS = {
 'AIN': '01', 'AISNE': '02', 'ALLIER': '03', 'BASSES-ALPES': '04', 'HAUTES-ALPES': '05',
 'ALPES-MARITIMES': '06', 'ARDECHE': '07', 'ARDENNES': '08', 'ARIEGE': '09', 'AUBE': '10',
 'AUDE': '11', 'AVEYRON': '12', 'BOUCHES-DU-RHONE': '13', 'CALVADOS': '14', 'CANTAL': '15',
 'CHARENTE': '16', 'CHARENTE-MARITIME': '17', 'CHER': '18', 'CORREZE': '19', 'CORSE': '20',
 "COTE-D'OR": '21', 'COTES-DU-NORD': '22', 'CREUSE': '23', 'DORDOGNE': '24', 'DOUBS': '25',
 'DROME': '26', 'EURE': '27', 'EURE-ET-LOIR': '28', 'FINISTERE': '29', 'GARD': '30',
 'HAUTE-GARONNE': '31', 'GERS': '32', 'GIRONDE': '33', 'HERAULT': '34', 'ILLE-ET-VILAINE': '35',
 'INDRE': '36', 'INDRE-ET-LOIRE': '37', 'ISERE': '38', 'JURA': '39', 'LANDES': '40',
 'LOIR-ET-CHER': '41', 'LOIRE': '42', 'HAUTE-LOIRE': '43', 'LOIRE-ATLANTIQUE': '44',
 'LOIRET': '45', 'LOT': '46', 'LOT-ET-GARONNE': '47', 'LOZERE': '48', 'MAINE-ET-LOIRE': '49',
 'MANCHE': '50', 'MARNE': '51', 'HAUTE-MARNE': '52', 'MAYENNE': '53', 'MEURTHE-ET-MOSELLE': '54',
 'MEUSE': '55', 'MORBIHAN': '56', 'MOSELLE': '57', 'NIEVRE': '58', 'NORD': '59', 'OISE': '60',
 'ORNE': '61', 'PAS-DE-CALAIS': '62', 'PUY-DE-DOME': '63', 'BASSES-PYRENEES': '64',
 'HAUTES-PYRENEES': '65', 'PYRENEES-ORIENTALES': '66', 'BAS-RHIN': '67', 'HAUT-RHIN': '68',
 'RHONE': '69', 'HAUTE-SAONE': '70', 'SAONE-ET-LOIRE': '71', 'SARTHE': '72', 'SAVOIE': '73',
 'HAUTE-SAVOIE': '74', 'SEINE': '75', 'SEINE-MARITIME': '76', 'SEINE-ET-MARNE': '77',
 'SEINE-ET-OISE': '78', 'DEUX-SEVRES': '79', 'SOMME': '80', 'TARN': '81', 'TARN-ET-GARONNE': '82',
 'VAR': '83', 'VAUCLUSE': '84', 'VENDEE': '85', 'VIENNE': '86', 'HAUTE-VIENNE': '87',
 'VOSGES': '88', 'YONNE': '89', 'TERRITOIRE DE BELFORT': '90',
}
# graphies de l'OCR pour les en-têtes
ALIAS = {'SARTKE': 'SARTHE', 'LANCES': 'LANDES', 'CREUSÉ': 'CREUSE', 'BOUCHES-DU-RHONiE': 'BOUCHES-DU-RHONE',
         'COTE-D’OR': "COTE-D'OR", 'SAONE-ET-i.OïRE': 'SAONE-ET-LOIRE', 'HAUTE VIENNE': 'HAUTE-VIENNE'}
ORDRE = list(DEPS)   # l'ordre du tableau : alphabétique de 1958


def sans_accent(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s) if unicodedata.category(c) != 'Mn')


def cle(nom):
    """Clé de comparaison d'un nom de canton : sans accent, sans article ni ponctuation."""
    s = sans_accent(nom).lower()
    s = s.replace('œ', 'oe').replace('’', "'")
    # numéro de canton de ville : romain au JO (« Troyes-II », « Lyon-lX »),
    # arabe dans l'atlas (« Troyes-2 ») ; l'OCR lit souvent I comme l
    m = re.match(r"^(.*?)[- ]+([ivxl'1]+)\s*$", s)
    if m and re.search(r"[a-z]{3}", m.group(1)):
        r = m.group(2).replace('l', 'i').replace('1', 'i').replace("'", 'i')
        val = {'i': 1, 'ii': 2, 'iii': 3, 'iv': 4, 'v': 5, 'vi': 6, 'vii': 7, 'viii': 8, 'ix': 9,
               'x': 10, 'xi': 11, 'xii': 12}.get(r)
        if val:
            s = m.group(1) + '-' + str(val)
    s = re.sub(r"\b(le|la|les|l'|de|du|des|d'|sur|en|et|lez|les|lès)\b", ' ', s)
    s = s.replace('st-', 'saint-').replace('ste-', 'sainte-')
    s = re.sub(r'[^a-z0-9]', '', s)
    s = re.sub(r'(?<=[a-z])1|1(?=[a-z])', 'l', s).replace('0', 'o')
    return s


BRUIT = re.compile(r"^(DÉSIGNATION|DESIGNATION|des|DES|COMPOSITION|C O MPOSITION|CIRCONSCRIPTIONS|"
                   r"circonscriptions\.|ELECTORALES|TABLEAU|JOURNAL.*|OFFICIEL.*|REPUBLIQUE.*|"
                   r"FRANÇAISE.*|DE LA|DE|LA|\d{4,5}|\d{1,2} Octobre 1958.*|-{5,}.*)$")
DEBUT = re.compile(r"^\s*(?:\S{1,4}\s+)?((?:Cantons?|Communes?|Arrondissements?|Quartiers?|"
                   r"La partie|Partie)\b.*)$")


def lire():
    lignes = open(SRC, encoding='utf-8').read().split('\n')[480:3990]
    # Manche : la fin de ligne « Sainte-Mère- » de la 4e, coupée avant « Eglise »,
    # est sortie de l'OCR après la 5e (23 décembre 2026).
    i, j = lignes.index('Sainte-Mère-'), lignes.index('Eglise, Saint-Sauveur-le-Vicomle, Valognes.')
    lignes[j] = 'Sainte-Mère-' + lignes[j]
    lignes[i] = ''
    deps, cur = [], None
    for brut in lignes:
        l = brut.strip()
        if l == 'GUADELOUPE':
            break                                 # l'outre-mer : hors du modèle métropolitain
        if not l:
            continue
        nom = ALIAS.get(l, l)
        if sans_accent(nom).upper() in {sans_accent(k) for k in DEPS} and nom.upper() == nom:
            code = DEPS[[k for k in DEPS if sans_accent(k) == sans_accent(nom).upper()][0]]
            if cur and cur['dep'] == code and 'restitué' in cur['nom']:
                cur['nom'] = nom + ' (en-tête après l\'annonce)'
                continue
            cur = {'dep': DEPS[[k for k in DEPS if sans_accent(k) == sans_accent(nom).upper()][0]],
                   'nom': nom, 'annonce': None, 'circos': []}
            deps.append(cur)
            continue
        if cur is None or BRUIT.match(l):
            continue
        if re.fullmatch(r"\S{1,4}", l) and not re.fullmatch(r"[A-Za-zéè]{3,4}", l):
            continue                              # numéro de circonscription isolé
        m = re.match(r"^(.*?)\s*circonscriptions?\.\s*(.*)$", l)
        if m and cur['annonce'] is not None and len(m.group(1).split()) <= 3 and m.group(1):
            # en-tête perdu à l'OCR (Tarn-et-Garonne, Var) : le département suivant
            suiv = ORDRE[ORDRE.index([k for k in DEPS if DEPS[k] == cur['dep']][0]) + 1]
            cur = {'dep': DEPS[suiv], 'nom': suiv + ' (en-tête restitué)', 'annonce': None, 'circos': []}
            deps.append(cur)
        if m and cur['annonce'] is None and len(m.group(1).split()) <= 3:
            mot = sans_accent(m.group(1)).lower().strip()
            cur['annonce'] = NOMBRES.get(mot, mot)
            l = m.group(2).strip()
            if not l:
                continue
        m = DEBUT.match(l)
        if m:
            cur['circos'].append(m.group(1))
        elif cur['circos']:
            cur['circos'][-1] += ' ' + l
        # sinon : numéro isolé ou débris avant la première circonscription
    return deps


def cantons(texte):
    """Les noms de cantons d'une composition simple (« Cantons de : A, B, C. »)."""
    m = re.match(r"^Cantons?\s*-?\s*de\s*:?\s*(.*)$", texte)
    if not m:
        return None
    corps = m.group(1)
    if re.search(r"\b(partie|commune|quartier|ville|section|arrondissement)\b", corps, re.I):
        return None
    corps = re.sub(r"\s+-\s+", '-', corps)       # « Neuilly - Saint - Front »
    corps = re.sub(r"(\w)-\s+(\w)", r"\1-\2", corps)
    morceaux = [x.strip(' .*;:') for x in re.split(r"[,;]|\s+et\s+|\.\s", corps)]
    return [x for x in morceaux if len(x) > 1]


def gaudillere():
    spec = importlib.util.spec_from_file_location('regles', os.path.join(ICI, 'regles_1958_1986.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.REGLES_1958


def main():
    deps = lire()
    with open(os.path.join(ICI, 'ordonnance_58_945.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['dep', 'departement', 'annonce', 'rang', 'simple', 'canton', 'texte'])
        for d in deps:
            for i, t in enumerate(d['circos'], 1):
                cs = cantons(t)
                if cs:
                    for c in cs:
                        w.writerow([d['dep'], d['nom'], d['annonce'], i, 'oui', c, ''])
                else:
                    w.writerow([d['dep'], d['nom'], d['annonce'], i, 'non', '', t])
    G = gaudillere()
    ecarts = []
    for d in deps:
        n = len(d['circos'])
        if d['annonce'] != n:
            ecarts.append([d['dep'], '', 'compte', f"annoncé {d['annonce']}, lu {n}", ''])
        g = G.get(d['dep'])
        if not g:
            ecarts.append([d['dep'], '', 'absent_gaudillere', '', ''])
            continue
        # canton -> circo, des deux côtés
        jo = {}
        for i, t in enumerate(d['circos'], 1):
            for c in (cantons(t) or []):
                jo[cle(c)] = (str(i), c)
        ga = {}
        for k, liste in g['circos'].items():
            for c in liste:
                ga[cle(c)] = (str(k), c)
        complexes = [str(i) for i, t in enumerate(d['circos'], 1) if cantons(t) is None]
        # appariement tolérant : clé identique, préfixe (« Ambérieu » /
        # « Ambérieu-en-Bugey »), ou ressemblance (fautes d'OCR)
        import difflib
        def apparie(k, autres):
            if k in autres:
                return k
            pre = [a for a in autres if len(min(a, k, key=len)) >= 4 and (a.startswith(k) or k.startswith(a))]
            if len(pre) == 1:
                return pre[0]
            m = difflib.get_close_matches(k, list(autres), n=1, cutoff=0.8)
            return m[0] if m else None
        jo = {apparie(k, ga) or k: v for k, v in jo.items()}
        for k, (circ, nom) in sorted(jo.items()):
            if k in ga:
                if ga[k][0] != circ:
                    ecarts.append([d['dep'], nom, 'circo_differente', f"JO {circ}, atlas {ga[k][0]}", ''])
            else:
                ecarts.append([d['dep'], nom, 'jo_seul', f"JO {circ}", ''])
        for k, (circ, nom) in sorted(ga.items()):
            if k not in jo:
                ecarts.append([d['dep'], nom, 'atlas_seul', f"atlas {circ}",
                               'circo(s) non simple(s) au JO : ' + ','.join(complexes) if complexes else ''])
    with open(os.path.join(ICI, 'ordonnance_58_945_ecarts.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['dep', 'canton', 'ecart', 'detail', 'note'])
        w.writerows(ecarts)
    print(len(deps), 'départements,', sum(len(d['circos']) for d in deps), 'circonscriptions,',
          len(ecarts), 'écarts')


if __name__ == '__main__':
    main()
