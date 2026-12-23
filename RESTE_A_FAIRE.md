# Ce qui reste à faire

**État au 23 décembre 2026**, vérifié sur la base et sur l'export. Ce qui est
fait n'y figure pas : voir `JOURNAL.md` (le récit) et `ETAT.md` (l'état des
couches). La version détaillée d'avant : `git show 37a210e:RESTE_A_FAIRE.md`.

Qui débloque : **seul** (rien à demander), **Adrien** (décision, document,
envoi), **téléchargement** (JO ou fascicule, souvent sur Gallica).

Avant et après chaque passage : `psql -d histgis -f sql/diag/diag_passages.sql`.
Un fichier joué à la main entre dans `rejouer_apres_rebuild.sh` le jour même.
Rejouer `§ 123` oblige à rejouer `§ 217` ensuite.

**Où on en est.** Hors trous de structure, il ne reste qu'une ville sans
canton pendant une période, Le Havre (§ 1), quelques blancs de circonscription (§ 3), des
villes superposées ou non découpées (§ 2), et des choix à valider (§ 0).

---

## 0. À trancher par Adrien

| # | question |
|---|---|
| 2 | **Règle du 13 octobre appliquée hors de la liste validée** : Brest-VII → 2944, Rennes-VII 1973-1982 → 3546, Anglet → 6442, Vénissieux → 6941, Sarcelles 1968-1976 → 9523, Joué-Ville 1982-1985 → 3735, Échirolles 1973-1985 → 3854, Saint-Martin-d'Hères 1973-1985 → 3852 |
| 3 | **Codes de cantons** : Le Mans 1967 (déduits de l'ordre alphabétique) ; Rennes V à X et Brest IV, VI, VII, VIII de 1973 à 1992, posés par `villes.sql § 231` selon la règle du 13 octobre : à relire |
| 4 | **Mézidon-Canon et Lisieux-III, 1985-1992** : décret 85-144 (appliqué) ou 91-210, qui « crée » Lisieux-III comme si celui de 1985 n'existait pas |
| 5 | **Circonscriptions posées par déduction** : Vincennes, Fontenay-sous-Bois, Villejuif 1976-1985 (celle de 1967) ; Nantes-6 1973-1985 (1re) ; Trélazé 1985-1986 (2e) ; Grenoble-IV et V (4e), VI (2e) |
| 6 | **Saint-Étienne 1969-1973** : les communes annexées restent dans leur ancien canton |
| 7 | **Six écarts entre la base et la chaîne de reconstruction**, venus de retouches à la main : Allauch et Plan-de-Cuques, trois communes du Var, PQ61, Lyon 1954, `40231#9448` et `40749#9439`, Manche 22265 (JOURNAL, 19 décembre, nuit) |
| 8 | **Quartiers de Paris coupés par une rue** : Grandes-Carrières et Javel 1986, Grenelle et Javel 1928-1940, Plaine-Monceau / Épinettes 1958-1986, numéros du 7ᵉ et du 11ᵉ |
| 9 | **Points de `144` à relire** : Issoudun 1815-1985, Montluçon 1858-1863, Saint-Herblain 1973 (code 4452), Seclin 1992, gestes « en sus » |
| 10 | **Marseille 2004-2013** : limite Mazargues / Sainte-Marguerite (≈ 2 850 habitants d'écart) ; codes officiels des unités provisoires |
| 11 | **Brest, an X** : garder ou non la ligne d'hypothèse `29019-1801-P` |
| 12 | **Double trame** : acter que la carte lit la partition ANR (`84`) et que `atom_geom` est seulement gardée |

---

## 1. Cantons

| tâche | qui |
|---|---|
| **Le Havre 1964-1981** (1982-1992 est posé et servi) : cantons de 1964 délimités par un plan non publié au JO ; au moins la liste des cantons. (Calais et Mulhouse sont posés, `cantons.sql § 230`, lignes de Calais comprises.) Une ville qui change d'atome échappe à la mesure des blancs : sondé à douze dates seulement, un trou plus court peut rester | seul, sauf la limite du Havre |
| **Chis** (65) : à Aubarède puis Pouyastruc jusqu'à une date inconnue, à Tarbes-Nord au recensement de 1954. Aucun acte trouvé | acte à trouver |
| **Desseling 1973-1985** : canton de Belles-Forêts supposé (Fénétrange, `§ 234`) | acte à trouver |
| **Neuf communes de Moselle** ont dès 1815 leur canton de 1870, qui n'est pas celui de l'an X : Lubey, Giraumont, Brettnach, Remelfang, Condé-Northen, Manom, Algrange, Haute-Kontz, Malling (`cantons.sql § 228`) | acte à trouver |
| **Défauts d'extraction** à corriger à la source avant le prochain rebuild. Faits le 23 décembre 2026 : le « 1 » isolé (44 lignes de 1954) et les noms de moins de quatre lettres (116 lignes ; `noms_1954.csv` n'était pas en cause). Restent : les jalons mal lus corrigés seulement en base (`§ 216`, 1954 et 1968 ; plus d'aller-retour inexpliqué en 1954) ; pages du JO fausses dans `cantons/transferts_tables_jo.csv`, `_trous.csv` et `dates_par_tables_jo.csv` pour cinq communes, corrigées seulement par `§ 226` (à corriger avec `§ 226`, dont les garde-fous attendent les dates fausses) | seul |
| **Lebetain** (90) : date de son retour de Beaucourt à Delle, posée en 1985 sans acte | acte à trouver |
| **Actes de limites cantonales** : 36 restaient à classer, 31 le sont (`cantons/actes_limites_classes.csv`). Aucune appartenance à corriger. Cinq textes manquent : Belfort n° 82-135, Yvelines 23 et 24 avril 1990, Ain 12 juin 1990 et 7 octobre 1996. Verser les actes sans effet dans `acte_sans_effet.csv` lève des verrous de report (`72`, `trous_reports.sql`) : à faire avec un rebuild d'essai | seul, avec un rebuild |
| **Attester les absences d'acte** par les tables du JO, département par année | seul, ~½ journée |
| Faible valeur : 177 transferts isolés à remesurer ; `pct_jamais_nommes` dans `p79_qualite` ; trois substitutions d'OCR de 1954 | seul |
| Recensement de 1962 (contrôle de `97`), puis de 1975 | téléchargement |

*Un décret nomme les cantons qu'il crée ou modifie, jamais ceux qu'il vide.*
Et on ne referme jamais un trou d'office : il faut l'acte et l'absorbante.

---

## 2. Les villes à découper

329 villes : **323 faites, 6 partielles, aucune à faire** (recalculé le
23 décembre ; `cartes/tableau_villes.py` refait le tableau Excel). Méthode :
skill `decoupe-ville`.

Les 6 partielles n'attendent pas de ligne :
- Wattrelos (avant 1892), Boulogne (avant 1869), Oloron (avant 1858) : la base a deux
  cantons au lieu d'un (n° 281) ;
- Nice et Chambéry : la base commence au 1er janvier 1860, les cantons en cours d'année ;
- Chamrousse : circonscriptions de 1986 à 1989, avant la création de la commune (n° 147).

Paris 1928-1940 est corrigé d'après la loi du 21 juillet 1927, sauf le 5e : il manque l'erratum du JO du 12 mars 1928,
p. 2710 (téléchargement ; `cartes/a_inscrire_en_base.md`, Paris § 2).

### Superposées sur la carte

| ville | période | ce qui manque |
|---|---|---|
| Toulon | 1964-1972 | un texte ou le plan de 1964 |
| Pau | 1968-1973 | un texte |
| Lille | 1815-1857 | quatre anciennes communes absentes de la base |
| Wattrelos, Roubaix | 1815-1891 | la base a deux cantons au lieu d'un (n° 281) |
| Boulogne | 1815-1868 | la base a deux cantons au lieu d'un (n° 281) |
| Beauvais | avant 1943 | le contour de l'ancienne commune |

Contrôle du 23 décembre sur toute la France
(`build/diag/superpositions_2026-12-23.csv`) : 39 paires, les villes ci-dessus, Bayonne
et des restes de moins de 1 km². À refaire après chaque réexport.

### Partielles : fait le 22 décembre 2026

Les 42 villes de la liste ont leurs lignes et leurs ancres (JOURNAL du 22 décembre). Restent :

- **Joués le 22 décembre** (accord d'Adrien) : `villes.sql § 224`, `§ 225`, `§ 231`, `§ 237`, les lots 2 et 3 de `trous_reports.sql § 217`, `98`
  (Lunéville, Carpentras, Calais 1941-1968, Lisieux 1992, Brest, Liévin 1964). Toutes ces villes sont contrôlées sans trou ni superposition.
- **Villes sans source, laissées de côté** : Toulon 1964-1973, Pau 1968-1973, Le Havre 1964-1982, et les dix limites tracées par
  hypothèse (n° 283) (archives).
- **Circonscriptions qui changent de forme entre 1959 et 1985** (Charleville-Mézières, Tours, Metz, Dijon, Toulouse…) : n° 288 (seul).

### À faire, et défauts connus

| tâche | qui |
|---|---|
| **Bayonne** : l'acte de 1857 qui réunit Saint-Esprit | téléchargement |
| **`cartes/a_inscrire_en_base.md`** trié le 23 décembre : 40 entrées closes sur 67 ; plus rien à y faire seul. Le reste attend une décision ou une source (lignes suivantes) | — |
| **Bordure des villes découpées** : leurs fractions sont dessinées sur `atom_geom`, pas sur le contour ANR ; les voisines prennent ou perdent une bande (Montreuil / Bagnolet : 10 ha). Remède : découper le contour ANR, puis réexporter les départements touchés | seul, chantier à part |
| Même liste, à trancher : Lisieux 1985-1992, bascule de Marseille en 1886, sortie de Port-Saint-Louis en 1932, Chamrousse, Mauvezin-sur-Gupie, Saint-Pair et Carolles, Beuvry | Adrien |
| Même liste, faute de source (13 entrées) ou de contour ANR (7) : voir les lignes « Trié le 23 décembre 2026 » | selon la source |

---

## 3. Circonscriptions

### Les blancs de la carte

Mesurés le 23 décembre 2026, après le versement final, sur toute la métropole
(`build/diag/blancs_carte_2026-12-23.csv`, seuil 0,5 km²). À refaire après
chaque réexport, avec `cartes/cantons_manquants.py` pour les cantons :
`cartes/blancs_carte.py` ne voit que les circonscriptions.

| blanc | cause | qui |
|---|---|---|
| **Corse 1976-1977** (toute l'île) et **Rhône 1968-1972** (320 km²) | expliqués dans la page (`CIRCO_A_CHEVAL`), pas dessinés : les circonscriptions débordent du département. Pour les dessiner, l'export devrait lire celles des départements voisins | seul, facultatif |
| **Doubs 1816-1819** (223 km²) | Montbéliard et Audincourt, dont l'atlas ne dit pas la circonscription (§ 6) | selon la source |
| **Alpes-Maritimes 1861-1862** (1 227 km²) | l'arrondissement de Grasse vote encore dans le Var ; expliqué dans la page | — |
| Petits restes (0,5 à 4,4 km²) | Ajaccio 1978-1981, Corse 1973-1975 ; 06, 13, 17, 29, 56, 59, 76, 83 en 1870-1940 | seul |
| **Noms de canton d'avant 1999** | sans nom daté, la carte affiche le plus ancien nom du code : environ 260 écarts, surtout des noms allongés ; Sierentz s'affiche « Landser », Lantosque « Utelle », Mauléon « Châtillon-sur-Sèvre ». Les 53 attestés par un décret sont posés (`cantons.sql § 236`) | selon l'acte |

S'y ajoute la fraction de Dunkerque `12297#5926` (13,8 km²), sans circonscription de 1986
à 1994 : laissée exprès, faute de ligne.

### Vérifications

| tâche | qui |
|---|---|
| **Collationner sur le JO** : loi 86-1197 (JO du 25 novembre 1986 : Marseille, Lyon, Dunkerque) et ordonnance 2009-935 (JO du 30 juillet 2009), lues sur Wikipédia ou la Banque des Territoires | téléchargement |
| **Ordonnance du 17 août 1945** (JO du 18) : la base applique le découpage de 1946 dès 1945 | téléchargement |
| **Contrôler par l'annexe VI**, §§ 1, 3, 4, et § 6 pour 1958 et 1986. Le nombre de villes partagées s'écarte surtout en 1890 (14 contre 22) | seul, ~1 jour |
| **Contrôle indépendant** par les contours publiés sur data.gouv.fr | téléchargement |
| Metz-Campagne en 1958 : répartition entre les deux rives, à confirmer dans Gaudillère | Adrien |

---

## 4. Paris et la Seine

| tâche | qui |
|---|---|
| **Les onze communes annexées**, 1815-1820 et 1831-1848 (Bercy surtout) : règle « Seine / rue de Lagny » à confirmer | Adrien (photo des planches 1815 et 1831) |
| **Dater la période `?-?`**, posée sur 1898-1902 par inférence | seul, 1-2 h |
| Confronter la transcription de 1946 et 1958 au JO | téléchargement |
| Belleville 1857-1863, ligne par défaut | Archives nationales C 1344 / C 1751 |

---

## 5. ANR-COMMUNES

**Signaler à l'équipe ANR** (brouillon : `docs/brouillon_signalement_anr.md`,
envoi Adrien) : Beauvais, Flipou / Senneville, la Corse sans édition historique,
3 `Poly_ID` à double fenêtre, 532 trous de chronologie, Le Perreux, le sens de
`1923_0/1_<IGN>`.

---

## 6. Avant 1870

| tâche | qui |
|---|---|
| **Avant 1870, reste sans canton** : la Savoie et Nice avant 1860 (hors de France) et 43 communes de Montbéliard et Audincourt avant 1816 (Haut-Rhin). Tout le reste est posé (`cantons.sql § 227` à `229`) | rien à faire |
| Strasbourg à reprendre à l'atome (`circo/verif_1815_1870.md`) | selon la source |
| Montbéliard et Audincourt 1816-1820 : circonscription non dite par l'atlas | selon la source |
| Paris de 1860 à 1862 : la carte montre encore les douze arrondissements et les communes annexées, dont les atomes durent jusqu'au scrutin de 1863 | choix à garder ou non (Adrien) |
| Houat et Hœdic, 1870-1891 : posées à Quiberon, alors que Le Palais est à Belle-Île | pièces d'archives |

---

## 7. Démarches

| tâche | qui |
|---|---|
| **Licence Cassini (EHESS)** : crédit posé, courriel en brouillon, il manque l'adresse du CRH | Adrien |
| **Rapport à Victor Gay** : `cantons/rapport_pour_victor_gay.md`, complété le 22 décembre (§§ 5.3 à 5.5) | relecture et envoi Adrien |
| **CRH-EHESS et INSEE** : courriels du 10 août, sans réponse connue | Adrien |
| **Archives municipales** : 50 réponses sur 80 au 22 décembre. **Limoges attend de savoir si la consultation est maintenue** ; à Caen, demander CACLM 240W225 (dossier 952, 1978-1982) et 5 Fi 1051, et reprendre les plans avant le 1er janvier (lien de transfert). Restent à exploiter les plans de Dijon (1860, 1900), le plan de Lens (1961), Villeurbanne 1Fi397 ; à demander, les photos de Sens (1Fi817, 1Fi562). Suivi : `docs/demandes_archives_municipales_2026-11.md` | seul et Adrien |

---

## 8. Voies fermées — à ne pas rouvrir sans raison neuve

| voie | verdict |
|---|---|
| HAC comme source de filiation pour `11` | 11 paris perdus sur 425, contre 4 sur 414 : une seule mère nommée quand il y en a plusieurs |
| Le volume de 1954 comme source de transferts par comparaison | 311 candidats, 227 réfutés par la géométrie, le reste indiscernable du bruit (ses notes de bas de page, elles, ont servi : `211`) |
| `ID_GEOFLA.tab`, `insee_former.do` | table attributaire et harmonisation de noms, rien de plus |
| Appariement par nom contre le COG 2005 | remplacé par les mouvements INSEE |
| Pseudo-découpage appliqué à Paris 2009 | relierait 17 circonscriptions sur 18 |
| ADMIN EXPRESS comme trame de découpe | 26 % des coupes ; la BD TOPO fait mieux |
| Cassini-Geopeuple | CC BY-NC-SA, incompatible |
| Villes sans texte : rattacher par voisinage | refusé (Adrien, 30 novembre) : elles restent en trou |
| Atomes absents de la partition de 1870 | expliqués le 19 décembre : aucun trou, rien à corriger |
