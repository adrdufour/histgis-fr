# À inscrire en base — ce que les découpages de villes ont révélé

Ce fichier recense ce que la base `histgis` devrait savoir et ne sait pas, constaté en
découpant les villes multicantonales (`cartes/coupes_ville.csv`, `sql/villes.sql § 98`,
skill `decoupe-ville`). **Rien de ce qui suit n'a été écrit en base** : un découpage range des
lignes et des ancres, il ne crée ni unité, ni fraction, ni appartenance. C'est à Adrien de
décider, et de l'inscrire par un fichier SQL numéroté.

Tenu à jour à chaque ville. Une entrée faite passe dans « Fait », avec le fichier SQL qui l'a
inscrite.

Le trou général des appartenances cantonales 1941-1998 est suivi ailleurs
(`RESTE_A_FAIRE.md`, point 1 ; `93`, `95`, `97`). Il touche toutes les fractions : 1941-1968
partout, puis de 1973 à la date COG de la fraction (1982 à 1998 selon la ville). Ici, seulement
ce qui est propre à une ville découpée, avec sa source.

**Couverture de 1941 — `sql/villes.sql § 116`, 13 octobre 2026.** Arbitrage
d'Adrien : « la base doit couvrir le maximum entre 1815 et 2025 ». Les fractions de 61 villes sont
posées de 1941 à la reprise de leur régime : jusqu'en 1968 quand la ville a les mêmes fractions des
deux côtés (119 fractions), jusqu'à la fin connue du régime pour Tours (1956), Angers, Le Havre,
Toulon, Versailles (1964), Le Mans (1967), Caen, Metz (1968), Marseille, Nantes, Montpellier,
Chalon, Montluçon, La Rochelle (1973), Rouen (1982), et pour Moulins (1973, puis 1985). Dans les
entrées ci-dessous, « les fractions de 1941 à 1968 » est donc fait ; restent les régimes
intermédiaires (Le Mans 1967-1982, Le Havre 1964-1992, Tours 1956-1968, Angers 1964-1973…), qui
demandent leurs lignes, les communes rurales, et les villes dont les fractions diffèrent en 1940
et à la reprise sans date connue (Lille, Lyon, Strasbourg, Limoges, Orléans, Brest, Amiens…).

**Cinquième lot — `sql/villes.sql § 144`, 15 novembre 2026.** Demande d'Adrien : « fait les
inscriptions en base ». Les 173 entrées alors en attente ont été relues contre la base : 122
inscrites en tout ou partie (479 appartenances posées, 174 changées d'unité, 51 bornées, 48
retirées, 188 noms), 7 déjà faites, 22 non (unité ou fraction à créer, ligne, arbitrage). Chaque
entrée porte en tête ce qui a été fait et ce qui reste. Sans rien créer : les unités de 1973 à
créer (Saint-Dizier-Est, Laval-Sud-Est, Vandœuvre, Compiègne-Sud, Dreux, Cergy…) restent ici. Dans
la foulée, 34 lignes de `coupes_ville.csv` dont le texte est le décret du régime désormais inscrit
ont été avancées à ce décret (Colmar et Mulhouse 1958 ; Vesoul, Le Creusot, Montceau, Albertville,
Lacq, Royan, Strasbourg 1973 ; Chelles 1976 ; Poissy 1968 ; Belfort et quatre villes de
Seine-Maritime 1982 ; Seclin 1992 ; Nay 1941), et 20 ancres datées ajoutées.

---

## Bourg-en-Bresse (01053)

### 1. Les cantons Bourg-en-Bresse-I, II et III (1973-1982) n'existent pas

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : I sous 0137 (Nord-Centre), II sous 0105 (Est), III sous 0138 (Sud), du 1973-09-23 au 1982-01-26, avec Polliat, Saint-Denis-lès-Bourg, Viriat, Buellas, Lent, Montagnat, Montcet, Montracol, Péronnas, Saint-André-sur-Vieux-Jonc et Saint-Rémy ; les ancres non datées de 1982 servent aux deux régimes. Reste : Servas et Saint-Just (déjà rangés, non revus) ; Bourg-Couronne (point 2).
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Source** : décret n° 73-810 du 16 août 1973 (JO du 17 août 1973),
  `cantons/communes_coupees_1973_1984.csv`.
- **Manque** : aucune unité (`unit`), aucune fraction de 5260, aucune appartenance. L'atome
  entier 5260 est dans 0105 « Bourg » jusqu'au 1973-09-23, puis dans rien jusqu'au 1982-01-26.
  Décision de nomenclature laissée en suspens par Adrien.
- **À inscrire** : trois unités, trois fractions `5260#<unité>`, appartenances
  **1973-09-23 → 1982-01-26**. Communes rurales d'après le décret :
  - I : Polliat, Saint-Denis-lès-Bourg ;
  - II : Viriat, Saint-Just ;
  - III : Buellas, Lent, Montagnat, Montcet, Montracol, Péronnas, Servas, Saint-André,
    Saint-Rémy.
- **Déjà prêt** : lignes `01053-4` et `01053-5` (valables 1973-09-23 → 1982-01-26), rangées
  sans ancre. Ancres à poser dans `cartes/coupes_ville_ancres.csv` une fois les fractions
  créées :
  - I : `POINT(871632 6570763)` (ouest) ;
  - II : `POINT(874000 6570000)` (nord-est) ;
  - III : `POINT(871300 6568700)` (sud).

  Puis `pose_coupe.py 01053 --coupe-id 01053-4 --coupe-id 01053-5 … --ancre …` à
  `--date-test 1978-01-01`, sans `--morceaux`.

### 2. Bourg-Couronne (1982) n'a pas d'unité

- **Inscrit par `sql/villes.sql § 117` (13 octobre 2026, accord d'Adrien)** : unité `C01-Bourg-Couronne` créée, ses onze communes du 1982-01-26 au 1985-03-10 (le canton est supprimé le 24 décembre 1984) ; Viriat dans 0143 de 1985 à 1998. Entrée close.

- **Source** : décret n° 82-77 du 25 janvier 1982 (JO du 26 janvier 1982, art. 1er) :
  Péronnas, Buellas, Lent, Montcet, Montracol, Polliat, Saint-André-sur-Vieux-Jonc,
  Saint-Rémy, Servas, Vandeins, Viriat ; chef-lieu Péronnas.
- **Manque** : l'unité ; ses communes n'ont pas d'appartenance pour 1982-1998 (Viriat n'a pas de
  canton en 1990 dans la base). Même décision de nomenclature que le point 1.
- Ne touche pas la ville elle-même : aucune ligne n'en dépend.

---

## Aix-en-Provence (13001)

### 4. Les trois cantons de 1982 commencent en 1992 dans la base

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les fractions Nord / Sud sur 1941-1968 et 1973-1982, les trois fractions de 1982-03-14 à 1992 ; Éguilles et Meyreuil dans 1302 de 1973 à 1992 ; les noms Nord-Est, Sud-Ouest, Centre dès 1982. Reste : la ligne Nord / Sud, faute de texte ; les communes rurales de 1301 et 1347 après 1982.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 82-119 du 2 février 1982 (JO du 4 février 1982, p. 454-455) : Centre,
  Nord-Est et Sud-Ouest remplacent Aix-Nord et Aix-Sud.
- **Base** :
  - `320#1301`, `320#1302` et `320#1347` n'ont d'appartenance qu'à partir du **1992-03-22** ;
  - 1301 et 1302 portent les noms « Aix-en-Provence-Nord / -Sud » jusqu'en 1999, alors que le
    décret dit Nord-Est / Sud-Ouest dès 1982 ;
  - de 1973-09-23 à 1992, aucune fraction d'Aix n'a de canton ;
  - `mouvements_cantonaux.csv` range le partage en « 1941-1986, borne_sup ».
- **À inscrire** :
  - appartenances des trois fractions à partir de **1982-02-04** (JO) ;
  - noms Nord-Est / Sud-Ouest à partir de cette date ;
  - le régime Aix-Nord / Aix-Sud n'a pas de texte de 1973 (cherché le 6 octobre 2026) :
    `chronologie_cantonale.csv` ne connaît aucun acte touchant Aix entre le découpage d'origine
    (1801) et le décret 82-119, et le décret 73-812 ne concerne que Marseille, Allauch et
    Marignane. Le partage Nord / Sud est donc continu de 1801 à 1982 ; les bornes 1941-1968 et
    1973-09-23 sont des trous de `membership`. À inscrire : appartenances de `320#1301` (Nord)
    et `320#1302` (Sud) sur 1941-1968 et du 1973-09-23 à la date retenue pour 1982 (communes
    rurales inchangées : Le Tholonet, Saint-Marc-Jaumegarde, Vauvenargues, Venelles / Éguilles,
    Meyreuil).
- **Ligne Nord / Sud : non tracée, faute de texte.** Rien dans `cantons/`, `jorf_txt/` (37
  fichiers citent Aix), `circo/`, `docs/gaudillere/`, `cog1954/`, `cog1968/`, `sources/trfgis`, ni
  sur les photos 24-26 de `photos/1815_1870/`. Le décret 82-119 remplace les deux cantons sans les
  décrire ; Gaudillère ne divise Aix entre circonscriptions qu'en 1986. Source à fournir : arrêté
  du 17 frimaire an X, ou plan annexé au décret 82-119 (préfecture).
- Le décret 82-119 est absent de `cantons/communes_coupees_1973_1984.csv`.
- **13 décembre 2026** : les AM d'Aix (J.-C. Vaugoyeau, réf. 26_1012, 12 décembre) n'ont que 1 F 58
  (plans des quartiers du recensement de 1968, sur place). Le texte de 1801 est l'arrêté du
  17 frimaire an X, dans le même numéro du Bulletin des lois que celui d'Arles (n° 158, p. 209-213 ;
  Gallica `ark:/12148/bpt6k6515730s`, vues 232-233 pour Arles, Aix juste avant ou après). Gallica
  oppose une vérification anti-robot : **page à ouvrir par Adrien**. Absent des volumes de Rondonneau
  sur archive.org (t. 8, `bub_gb_A25OAAAAYAAJ`, et deux autres cherchés).
- **13 décembre 2026 (soir) : ligne Nord / Sud tracée de 1801 à 1982** (`13001-1801-nord-sud`) sur la
  page de l'arrêté fournie par Adrien (`cartes/sorties/decoupes/13001_aix-en-provence/1801/sources/`) : route d'Antibes,
  rues de la ville d'Orbitelle au boulevard, route d'Avignon. Nord 7 398,8 ha, Sud 11 358,6 ha ; bout
  est au point triple Le Tholonet / Meyreuil. Les ancres non datées de `320#1301` et `#1302` (celles de
  1982-2013) sont désormais datées 1982-03-14 → 2013-01-01. Rien à inscrire.
- **Ligne** : `13001-1` et `13001-2` valent depuis le 1982-03-14 ; à aligner sur la date retenue.

---

## Lisieux (14366)

### 5. Le 3e canton : 1985, 1991 ou 1998 ?

- **Trié le 23 décembre 2026 — clos** : la loi 86-1197 (JO du 25 novembre 1986) ne connaît pas de Lisieux III ; `1449` ne commence qu'au 1992-03-22 (`cantons.sql § 262`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : `19690#1449` posé du 1992-03-22 au 1998-03-15 (décret 91-210, sûr dans les deux hypothèses) ; 1985-1992 attend la réponse sur l'annulation de 85-144 (Conseil d'État, à vérifier sur ArianeWeb). La base range déjà les communes rurales de 1449 dès le 1985-03-10.

- **Sources** :
  - décret n° 85-144 du 31 janvier 1985 (JO du 1er février 1985), qui crée Lisieux-II et
    Lisieux-III ;
  - décret du 27 février 1991 (JO du 28 février 1991), qui « crée » de nouveau Lisieux-III avec
    la même limite. Cela laisse penser que le décret de 1985 a été annulé : **à vérifier**,
    Conseil d'État 1985-1990.
- **Base** : `19690#1449` (3e canton) à partir du **1998-03-15**. `19690#1421` et `#1422` n'ont
  aucune appartenance de 1973-09-23 à 1998-03-15.
- **À inscrire** : selon la réponse sur l'annulation, le 3e canton à partir du 1985-03-10
  (cantonales) ou du 1991-02-28 (JO), et le 1er et le 2e sur 1973-1998.
- **Ligne** : `14366-3` et `14366-4` valent depuis le 1985-03-10 ; à aligner.

### 6. La cible de Lisieux avant 1960 est fausse

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : réglé dans `98` le 27 septembre 2026 (géométrie, pas d'inscription).

- Lisieux absorbe Saint-Jacques le 31 janvier 1960 (`insee_mvt`). L'ANR donne 278 ha de 1875 à
  1960, puis 1 308 ha.
- Mais `cible_ville()` réunit l'ANR de l'atome 19690 et le polygone GEOFLA 2011 des fractions
  (`atom_geom`), soit **1 346 ha dès 1900**. Les fractions de Lisieux dessinées avant 1960
  couvrent donc Saint-Jacques.
- Ce n'est pas une inscription, c'est un défaut de géométrie : soit une ANR datée pour les
  fractions, soit une `cible_ville()` qui s'en tient à l'ANR de l'atome entier quand elle existe.
- **Réglé le 27 septembre 2026 (Lille)** : `cible_ville()` donne désormais à chaque fraction l'ANR
  de son atome-mère (`cassini`). Lisieux fait 278 ha avant 1960. Les lignes `14366-1` et `-2`
  gardent leur date du 1960-01-31, celle de la fusion.

---

## Charleville-Mézières (08105)

### 7. Le régime 1973-1982 n'est ni en base ni tracé

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : quatre fractions 0805/0815/0832/0833 de 1973 à 1982 (décret 73-715) ; communes rurales remises au décret (Damouzy, Houldizy à 0832 ; La Francheville et les sept communes rangées sous 0837 Villers-Semeuse, qui ne naît qu'en 1982, à 0833) ; La Grandville, sans canton, posée à 0833. AUCUNE LIGNE 1973-1982 (voir alertes).
- **Lignes 1973-1982 écrites (16 novembre 2026)** : `08105-1973-co-est` (Mézières-Centre-Ouest / Mézières-Est, décret 73-715 : voie ferrée du pont du Theux, rues Anatole-France, Jean-Moulin, Marceau, avenue Carnot, rues des Haybions et Pierre-Brossolette, droite vers Prix), 1973-09-23 → 1982-03-14 ; `08105-1`, `-2`, `-5` (limites de Charleville-Centre et de La Houillère, même décret, inchangées en 1982) avancées au 1973-09-23. Ancres non datées du régime 1982, chacune dans son morceau. Fichiers : `cartes/sorties/decoupes/08105_charleville-mezieres/`.

- **Source** : décret n° 73-715 du 23 juillet 1973 (JO du 25 juillet 1973) : Charleville-La
  Houillère, Mézières-Centre-Ouest… (`cantons/communes_coupees_1973_1984.csv`).
- **Base** : l'atome 8443 est dans 0815 jusqu'au 1973-09-23 ; les cinq fractions commencent au
  1982-03-14.
- **À inscrire** : le régime 1973-1982. Les lignes pourront être tracées sur le texte de 73-715,
  comme Bourg 1973.

---

## Laon (02408)

### 10. L'échange de territoire de 1997 avec Athies-sous-Laon n'est pas dans l'ANR

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : échange de 1997, l'ANR n'a qu'un état.
- **Non inscrit par `144` (15 novembre 2026)** : état ANR à créer (échange de 1997), hors des gestes ; la source ANR n'a qu'un état.

- **Source** : décret du 13 février 1997 (JO du 16 février 1997). 21 ha 75 a 75 ca de Laon
  (partie Laon-Nord) passent à Athies-sous-Laon (Laon-Sud), et 13 ha 06 a 19 ca d'Athies
  passent à Laon. « Les limites territoriales des cantons de Laon-Nord et de Laon-Sud sont
  modifiées par voie de conséquence. »
- **Base** : `atom_geom_anr` n'a qu'un état pour Laon (18722, 1790-2020, 4 457 ha) et pour
  Athies (1566, 1790-2020).
- **À inscrire** : deux états ANR (avant et après le 1997-02-16), si la source ANR les donne ;
  sinon, signaler l'échange comme non représenté. Le canton de la part reçue par Laon n'est pas
  dit : sans doute Laon-Sud, qui borde Athies.

---

## Moulins (03190)

### 14. Moulins-Ouest et Moulins-Sud de 1973 à 1985, et un texte qui diverge de la ligne posée

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : fractions 0323/0324 de 1941 à 1985 en base (`116`) ; reste une ligne (limite d'après 1985).

- **13 octobre 2026** : réponse d'Adrien : « Moulins une ligne distincte ». Ligne `03190-2` écrite (1973-09-23 → 1985-03-10, décret 73-713) ; `03190-1` s'arrête au 1973-09-23 et sa géométrie est reprise sous `03190-3` de 1985 à 2013. Le décret donne toute la rive gauche à Moulins-Ouest : Sud 404,2 ha, Ouest 465,8 ha, contre 475,4 et 394,6 par Gaudillère (71 ha). Fractions inscrites par `sql/116` : Est / Ouest de 1941 à 1973, Sud / Ouest de 1973 à 1985. Reste : la limite d'après 1985 (aucun texte lu ; Gaudillère reprise faute de mieux) ; la berge de la rive gauche, tracée en trois segments.

- **Source** : décret n° 73-713 du 23 juillet 1973 (JO du 25 juillet 1973). Moulins-Sud (Bressolles,
  Toulon-sur-Allier et une partie de la ville) est délimité « du Nord au Sud » par la rue de
  Decize, la rue des Potiers, le cours Jean-Jaurès, la rue d'Allier, la place d'Allier, **la rue
  Blaise-Pascal, la place Garibaldi, la rue Jean-Bart, le pont Régemortes et la rive gauche de
  l'Allier** ; Moulins-Ouest a le reste.
- **Base** : les fractions `24214#0323` et `#0324` n'ont pas de canton de 1941 à 1985.
- **Ligne** : `03190-1` suit le texte de Gaudillère donné par Adrien (« … place d'Allier, rues
  du Pont-Guinguet, Laussedat, Règemortes, avenues de la Libération, Michelet »), sur 1870-2013,
  car Gaudillère ne montre aucun changement de 1815 à 1985. **Le décret de 1973 diverge après la
  place d'Allier.**
- **Question pour Adrien** : faut-il une ligne 1973-1985 sur le texte du décret, distincte de
  celle de Gaudillère ? Les deux textes décrivent-ils la même limite avec des noms différents ?

### 151. Toulon-sur-Allier et Yzeure, communes rurales de Moulins-Est, sans canton ou à Neuilly-le-Réal

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `139` appliqué ; restent les noms : 0323 « Moulins-Sud » et 0333 « Yzeure » du 1973-09-23 au 1999-01-01 (décret 73-713). Le nom « Moulins-Est » de 1941 à 1973 vient déjà de `unit.nom`.

- **31 octobre 2026** : `sql/villes.sql § 139` écrit à la demande d'Adrien,
  conforme à blanc (4 lignes retirées, 6 posées, aucune collision), déclaré dans
  `rejouer_apres_rebuild.sh` et `diag_passages.sql`. **Appliqué le 31 octobre 2026**
  (`p139_trace` : 4 retirées, 6 posées) ; plus aucun trou de canton de 1815 à 2013 ni de
  circonscription de 1945 à 2012 pour les deux atomes. Export web de l'Allier à refaire.
- **Sources** : recensement de 1954, canton 23 (`cog1954/ocr_brut/p0114.txt` l. 56,
  `p0115.txt` l. 38) ; fascicule de 1968 (https://www.bnsp.insee.fr/ark:/12148/bd6t5358311n,
  f. 15 et 16), « 2 23 286 Toulon-sur-Allier », « 2 23 321 Yzeure », relu sur l'image ; annexe VII
  (« division Moulins-E., qui disparaît ») ; décret 73-713, art. 2 (Moulins-Sud comprend
  « Bressoles et Toulon-sur-Allier »).
- **Base** : Toulon (37813) et Yzeure (17696) sans canton de 1941 à 1968, à Neuilly-le-Réal (0325)
  de 1968 à 1973 (le « 25 » de `communes_1968_fusion.csv` est un 23 mal lu), Toulon sans canton de
  1973 à 1985. Pas de circonscription de 1945 à 1968.
- **139 pose** : les deux à 0323 depuis 1941 (Yzeure jusqu'en 1973, Toulon jusqu'en 1985) ; L0301@1945
  puis 03-01@1958 jusqu'en 1968. Il retire les quatre lignes 0325.
- **Reste** : 0323 n'a pas de nom de 1941 à 1999 (« Moulins-Sud » dès 1973), 0333 pas avant 1999.

---

## Gap (05061)

### 15. Gap-Centre, Gap-Est, Gap-Ouest et Gap-Campagne de 1973 à 1982 : absents de la ville

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Campagne 0509, Centre 0526, Est sous 0529 (Sud-Est), Ouest sous 0530 (Sud-Ouest), du 1973-09-23 au 1982-03-14 ; ancres datées par régime. Reste : rien pour la ville.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret n° 73-651 du 13 juillet 1973 (JO du 17 juillet 1973), art. 2 : le canton de Gap est
    divisé en Gap-Centre, Gap-Ouest, Gap-Est (parties de la ville seules) et Gap-Campagne (La
    Freissinouse, Manteyer, Pelleautier, La Roche-des-Arnauds-Rabou, Romette et la partie de Gap
    au Nord et au Nord-Ouest du canal du Drac) ;
  - décret n° 82-78 du 25 janvier 1982 (JO du 26 janvier 1982, p. 372) : Gap-Est devient
    Gap-Nord-Est et Gap-Sud-Est, Gap-Ouest devient Gap-Nord-Ouest et Gap-Sud-Ouest.
- **Base** :
  - l'atome entier 15035 est dans 0509 jusqu'au 1973-09-23 ; les six fractions
    (`15035#0509`, `#0526` à `#0530`) ne commencent qu'au **1982-03-14**. De 1973-09-23 à
    1982-03-14, **la ville de Gap n'a aucun canton** ;
  - aucune unité pour Gap-Est et Gap-Ouest (1973-1982) ; 0526 Gap-Centre existe, mais n'a
    d'appartenance qu'à partir de 1982 ;
  - les communes rurales de Gap-Campagne sont bien dans 0509 dès 1973. Mais 0509 s'appelle
    « Gap » jusqu'en 1999, et « Gap-Campagne » seulement ensuite : même cas que les points 9, 11
    et 12, cette fois hors de l'Aisne. La règle générale probable du point 12 se confirme ;
  - Romette, réunie à Gap le 1er janvier 1975 (INSEE ; 1974-01-01 dans l'ANR), est déjà comprise
    dans la cible de Gap avant la fusion.
- **À inscrire** :
  - deux unités, Gap-Est et Gap-Ouest (1973-09-23 → 1982-03-14) ;
  - quatre fractions de Gap sur cette période (Campagne 0509, Centre 0526, Est, Ouest).
- **Déjà prêt** : lignes `05061-6`, `-7`, `-8` (1973-09-23 → 1982-03-14), rangées sans ancre,
  4 morceaux conformes. Ancres à poser : Campagne `POINT(943000 6396000)`, Centre
  `POINT(943500 6389500)`, Ouest `POINT(941500 6386500)`, Est `POINT(945500 6390000)`. Les
  lignes `05061-1` à `-5` (1982-2013) sont posées, ancrées et conformes.

---

## Manosque (04112)

### 17. Manosque de 1973 à 1988 : un trou de quinze ans, pour la ville et pour ses communes rurales

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Nord 0413 et Sud sous 0432 (Sud-Est) de 1973 à 1985, les trois fractions de 1985 à 1988 ; Corbières, Sainte-Tulle, Montfuron et Pierrevert (0432, puis 0433 pour les deux dernières en 1985) ; ancres datées, une ancre Nord dans Saint-Martin-les-Eaux pour 1974-1980. Reste : l'appartenance de Saint-Martin-les-Eaux (double compte à trancher) ; la chronologie.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret n° 73-714 du 23 juillet 1973 (JO du 25 juillet 1973), art. 3 : Manosque-Nord
    (Saint-Martin-les-Eaux, Volx et le nord de la ville) et Manosque-Sud (Corbières, Montfuron,
    Pierrevert, Sainte-Tulle et le reste de la ville) ;
  - décret n° 85-127 du 29 janvier 1985 (JO du 30 janvier 1985), art. 3 : Manosque-Nord (mêmes
    communes rurales), Manosque-Sud-Est (Corbières, Sainte-Tulle) et Manosque-Sud-Ouest
    (Montfuron, Pierrevert).
- **Chronologie fausse** : `cantons/chronologie_cantonale.csv` (Gaudillère, annexe VII) date la
  division en trois du « D. 20.2.1986 ». Le décret 86-251 de ce jour-là (JO du 26 février 1986)
  ne touche que Saint-Paul et Senez. Le texte de Manosque est bien celui du 29 janvier 1985.
- **Base** :
  - l'atome 20929 est dans 0413 jusqu'au 1973-09-23. Les trois fractions ne commencent qu'au
    **1988-09-25** : de 1973 à 1988, **la ville n'a aucun canton** ;
  - **Corbières, Montfuron, Pierrevert et Sainte-Tulle n'ont aucun canton de 1973-09-23 à
    1988-09-25**. Saint-Martin-les-Eaux non plus : elle est dans Reillanne jusqu'en 1973, puis
    n'a plus rien jusqu'en 1988. Seule Volx est suivie sans trou, dans 0413 ;
  - aucune unité Manosque-Sud (1973-1985) ;
  - 0413 s'appelle « Manosque » jusqu'en 1999, et non « Manosque-Nord » : sixième cas de la
    règle du point 12 ;
  - Saint-Martin-les-Eaux a été réunie à Manosque du 1er janvier 1975 au 12 juin 1980 (ANR :
    1974-01-01 → 1980-01-01). Même question de double compte qu'à Briançon (point 16) si
    l'atome de Saint-Martin reçoit un canton sur cette période.
- **À inscrire** :
  - l'unité Manosque-Sud (1973-09-23 → 1985-03-10) ;
  - les fractions de Manosque : Nord et Sud de 1973-09-23 à 1985-03-10, puis Nord, Sud-Est et
    Sud-Ouest de 1985-03-10 à 1988-09-25 ;
  - les communes rurales : Corbières, Montfuron, Pierrevert et Sainte-Tulle dans Manosque-Sud
    (1973-1985), puis dans 0432 et 0433 (1985-1988) ; Saint-Martin-les-Eaux dans 0413 dès 1973.
- **Déjà prêt** :
  - `04112-1` et `-2` (1985-03-10 → 2013), ancrées. Elles couvrent déjà 1985-1988 par
    chevauchement.
  - `04112-3` (1973-09-23 → 1985-03-10) et `04112-4` (Saint-Martin, 1974 → 1980), rangées sans
    ancre. Ancres à poser : Nord `POINT(922500 6311000)`, Sud `POINT(924250 6305700)`.
  - La fin de `04112-3` après l'avenue du Moulin-Neuf est une déduction arbitrée par Adrien
    (lieu-dit le Moulin Neuf, puis au plus près de la limite de Valensole).

---

## Antibes (06004)

### 20. Antibes, Biot et Vallauris de 1973 à 1998 : vingt-cinq ans sans canton

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Nord sous 0601 (Antibes-Biot), Sud sous 0647 (Antibes-Centre) de 1973 à 1985, les trois fractions de 1985 à 1998 ; Biot dans 0601, Vallauris dans 0647 puis 0635 ; ancres datées. Reste : le texte qui renomme Antibes-Sud en Antibes-Centre ; Vallauris en double en 1969-1973.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret n° 73-811 du 16 août 1973 (JO du 17 août 1973), art. 2 : Antibes-Nord (Biot et le
    nord-est de la ville) et Antibes-Sud (Vallauris et le reste) ;
  - décret n° 85-143 du 31 janvier 1985 (JO du 1er février 1985, p. 1378), art. 3 : « en
    remplacement des cantons d'Antibes-Nord et Antibes-Centre » (donc Antibes-Sud a été renommé
    Antibes-Centre entre 1973 et 1985 : texte à trouver). Il crée Antibes-Biot,
    Antibes-Centre et Vallauris-Antibes-Ouest. La chronologie cantonale écrit
    « Vallauris-Antibes-E. » ; le JO dit Ouest.
- **Base** :
  - l'atome 951 est dans 0601 jusqu'au 1973-09-23. Les trois fractions ne commencent qu'au
    **1998-03-15** : de 1973 à 1998, **la ville n'a aucun canton** ;
  - **Biot et Vallauris n'ont aucun canton de 1973-09-23 à 1998-03-15** ;
  - Vallauris a deux appartenances en 1969-1973 (0601 et 0620) : à vérifier ;
  - aucune unité pour Antibes-Nord, Antibes-Sud (1973-1985). Aucun nom avant 1999 pour 0635 et
    0647. 0601 s'appelle « Antibes » jusqu'en 1999, et « Antibes-Biot » ensuite : neuvième
    cas de la règle du point 12.
- **À inscrire** :
  - les unités Antibes-Nord et Antibes-Sud (Antibes-Centre ?), de 1973-09-23 à 1985-03-10 ;
  - les fractions d'Antibes de 1973 à 1998 ;
  - Biot et Vallauris dans leurs cantons de 1973 à 1998.
- **Déjà prêt** :
  - `06004-1` et `-2` (1985-03-10 → 2013), ancrées. Elles couvrent déjà 1985-1998.
  - `06004-3` (1973-09-23 → 1985-03-10), rangée sans ancre. Ancres à poser : Nord
    `POINT(1031335 6286328)`, Sud `POINT(1031942 6283235)`.
- **Îlots** : la cible d'Antibes est un multipolygone (13 îlots, 0,58 ha). `98` les rattache
  désormais au morceau ancré le plus proche (règle du 26 septembre 2026).

---

## Cagnes-sur-Mer (06027)

### 21. Le canton de Cagnes de 1973 à 1998 : un trou en trois temps

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les cinq communes dans 0605 de 1973 à 1982 ; Est et Ouest de 1982 à 1985, Centre, Ouest, Est de 1985 à 1998 ; Saint-Laurent-du-Var dans 0605 jusqu'en 1998 ; les noms. Reste : l'ancre de `06027-3`.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - décret n° 82-79 du 25 janvier 1982 (JO du 26 janvier 1982), art. 1er : Cagnes-Est
    (Saint-Laurent-du-Var et l'est de la ville) et Cagnes-Ouest (Villeneuve-Loubet,
    La Colle-sur-Loup, Saint-Paul et l'ouest de la ville) ;
  - décret n° 85-143 du 31 janvier 1985 (JO du 1er février 1985), art. 4 : Cagnes-sur-Mer-Centre
    (la ville seule), Cagnes-sur-Mer-Ouest et Saint-Laurent-du-Var-Cagnes-sur-Mer-Est.
- **Base** :
  - de 1973 à 1982, le canton de Cagnes-sur-Mer (0605) est entier. Aucune de ses cinq
    communes (Cagnes, Saint-Laurent-du-Var, Villeneuve-Loubet, La Colle-sur-Loup, Saint-Paul)
    n'y a d'appartenance de 1973-09-23 à 1982-03-14 ;
  - Villeneuve-Loubet, La Colle-sur-Loup et Saint-Paul sont bien dans 0645 dès le 1982-03-14 ;
  - **Cagnes (atome 6536) et Saint-Laurent-du-Var n'ont aucun canton de 1973-09-23 à
    1998-03-15**. Les fractions de Cagnes ne commencent qu'en 1998 ;
  - 0605 n'a pas de nom de 1941 à 1999 dans `unit_version`, puis « Saint-Laurent-du-Var-Cagnes-
    sur-Mer-Est ». Il faudrait « Cagnes-Est » (1982-1985) puis ce nom (dixième cas de la
    règle du point 12). 0648 Centre n'a pas de nom avant 1999.
- **À inscrire** :
  - les cinq communes dans 0605 de 1973 à 1982 ;
  - les fractions de Cagnes : Est et Ouest de 1982 à 1985, puis Centre, Ouest et Est de 1985
    à 1998 ;
  - Saint-Laurent-du-Var dans 0605 de 1982 à 1998.
- **Déjà prêt** :
  - `06027-1` et `-2` (1985-03-10 → 2013), ancrées. Elles couvrent déjà 1985-1998.
  - `06027-3` (1982-03-14 → 1985-03-10), rangée sans ancre. Ancres à poser : Est
    `POINT(1035544 6295424)`, Ouest `POINT(1034032 6293813)`.

---

## Cannes (06029)

### 22. Cannes, Mandelieu et Théoule de 1973 à 1998 : vingt-cinq ans sans canton

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Ouest sous 0649 (Cannes-Centre), Est et Lérins sous 0606 de 1973 à 1985, les trois fractions de 1985 à 1998 ; Mandelieu et Théoule dans 0649 puis 0636 ; ancres datées. Reste : rien.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret n° 73-811 du 16 août 1973 (JO du 17 août 1973), art. 3 : Cannes-Ouest
    (Mandelieu-la-Napoule, Théoule et l'ouest de la ville) et Cannes-Est (le reste de la ville,
    îles de Lérins comprises) ;
  - décret n° 85-143 du 31 janvier 1985 (JO du 1er février 1985), art. 5 : Cannes-Centre
    (avec les îles de Lérins), Cannes-Est et Mandelieu-Cannes-Ouest. La chronologie cantonale
    n'a pas d'entrée pour 1985.
- **Base** :
  - l'atome 6806 est dans 0606 jusqu'au 1973-09-23. Les trois fractions ne commencent qu'au
    **1998-03-15** : de 1973 à 1998, **la ville n'a aucun canton** ;
  - **Mandelieu-la-Napoule et Théoule-sur-Mer n'ont aucun canton de 1973-09-23 à 1998-03-15** ;
  - aucune unité Cannes-Ouest (1973-1985). 0606 s'appelle « Cannes » jusqu'en 1999 : onzième cas
    de la règle du point 12. 0636 et 0649 n'ont pas de nom avant 1999.
- **À inscrire** :
  - l'unité Cannes-Ouest (1973-1985) ;
  - les fractions de Cannes de 1973 à 1998 ;
  - Mandelieu et Théoule dans Cannes-Ouest (1973-1985), puis dans 0636 (1985-1998).
- **Déjà prêt** :
  - `06029-1` et `-2` (1985-03-10 → 2013), ancrées. Les îles de Lérins ont leurs propres
    ancres de Cannes-Centre.
  - `06029-3` (1973-09-23 → 1985-03-10), rangée sans ancre. Ancres à poser : Ouest
    `POINT(1021400 6281188)` ; Est `POINT(1025837 6281146)`, plus `POINT(1027416 6277313)` et
    `POINT(1027148 6275956)` pour Lérins.

---

## Lille (59350)

### 23. Lille de 1858 à 1941 : ce que la base a, ce qui reste à tracer

- **Trié le 23 décembre 2026 — clos** : la base a les cantons de 1858 à 1941 ; la limite avant 1857 est au n° 285.
- **Non inscrit par `144` (15 novembre 2026)** : question ouverte (fin du découpage de 1889 ; 1994 identique ou non) ; rien à inscrire pour 1858-1941.

- **Sources** : Gaudillère, extraits donnés par Adrien le 27 septembre 2026. Ils couvrent
  1801-1858 (A-B, C-D, E-F), 1858 (annexion de Fives, Moulins-Lille, Esquermes et Wazemmes ;
  limite du Sud-Ouest) et 1889 (Centre renommé Nord ; Sud-Ouest divisé en Centre, Sud-Ouest et
  Sud ; Nord-Est divisé en Nord-Est et Est).
- **Lecture** : le texte de 1889 fixe les secteurs de 1858. Le Centre est le secteur nord de la
  vieille ville. Le Nord-Est est le secteur est, et il s'étend hors les murs jusqu'à Fives.
  **Arbitrage d'Adrien** : hors les murs, la limite Nord-Est / Sud-Est prolonge C-D au plus
  court par les rues.
  **Correction d'Adrien (27 septembre 2026)** : le morceau sud du Sud-Est hors les murs (67,7 ha)
  va au Nord-Est de 1858 à 1889, puis à l'Est. Le Sud-Est se réduit à son morceau intra-muros
  (47,6 ha). Le prolongement de C-D ne le borne plus que sur 346 m.
- **Tracé** :
  - 1858-1889 : `59350-1` à `-4`, `-6`, `-9` ; ancres datées.
  - 1889-1941 : `59350-11` à `-19`, avec les trois nouvelles lignes de 1889 ; ancres datées.
  - Les deux régimes sont conformes.
- **Base** : cinq fractions de 1870 à 1889, puis huit de 1889 à 1941, avec les bons numéros. Rien
  à inscrire pour ces périodes.
- **À vérifier** : la date de fin du découpage de 1889. La base s'arrête en 1941 (trou général),
  reprend en 1968-1982 avec deux fractions (5940, 5946), puis en 1994-2013 avec les huit numéros
  de 1889. Le découpage de 1889 a-t-il duré jusqu'en 1973 ? Et celui de 1994 est-il le même
  (il faudrait alors prolonger les lignes) ou un autre ?
- **Géométrie** : avant le 27 septembre 2026, la cible de Lille en 1880 comprenait Lomme et
  Hellemmes (3 633 ha au lieu de 2 184). Voir le point 6 : réglé dans `98`.

---

## Roubaix (59512)

### 24. Roubaix-Ouest manque dans Roubaix de 1968 à 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `29736#5954` dans 5954 de 1968 au 1982-03-14. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : une seule limite
  pour 1892-1982, en deux lignes (A-B : rues Langevin, de Lille, Foch, Grand-Place, Grande-Rue ;
  C-D : boulevard de la République, rue d'Alsace, chemin de fer, place de la Gare, avenue
  J.-B.-Lebas). Trois cantons : Est, Nord, Ouest.
- **Base** :
  - 1892-1941 : trois fractions (`29736#5952` Est, `#5953` Nord, `#5954` Ouest) ;
  - 1968-1982 : seulement Est et Nord. Le canton Roubaix-Ouest existe bien à ces dates (avec
    Croix et Wasquehal), mais sans sa fraction de Roubaix.
- **Conséquence** : entre 1968 et 1982, le morceau ouest (174,6 ha, entre la limite de Croix et
  de Tourcoing, le boulevard de la République, la voie ferrée et la rue de Lille) n'est pas tiré.
- **À inscrire** : l'appartenance de `29736#5954` à Roubaix-Ouest (5954) du 1er janvier 1968 au
  14 mars 1982. L'ancre est déjà posée (POINT(711467 7066075), datée 1892-01-01 → 1982-03-14).
- **Tracé** : `59512-1` (A-B) et `59512-2` (C-D), du 1er janvier 1892 au 14 mars 1982.
  Conforme en 1892 et en 1900, et en 1950 grâce à la règle des ancres qui chevauchent (la base
  n'a aucun canton de 1941 à 1968).

### 24 bis. Roubaix de 1982 à 1994 : quatre fractions, aucune limite connue

- **Source** : AM Roubaix 6Fi82/15, « Nouveau découpage 1994 » (reçu le 3 décembre 2026,
  `sources/archives_municipales/roubaix/`). Le plan donne la partition de 1994 ; il dit
  « nouveau » : celle du décret 82-128 (cantonales du 14 mars 1982) était donc autre.
- **Base** : 1982-03-14 → 1994-03-20, les quatre fractions `29736#5952` Est, `#5953` Nord,
  `#5954` Ouest, `#5975` Centre, comme après 1994. Rien à corriger dans les appartenances ;
  c'est la limite qui manque.
- **Tracé** : `59512-1994-no`, `-oc`, `-nc`, `-ce`, du 20 mars 1994 au 1er janvier 2013
  (ancres datées). Avant 1994, la ville reste non coupée de 1982 à 1994.
- **À trouver** : le texte du décret 82-128 pour Roubaix, absent de
  `jorf_txt/` et de `cantons/communes_coupees_1973_1984.csv` ; ou un plan des Archives de
  Roubaix entre 1982 et 1994. Et, pour 1994, le décret qui a fait le « nouveau découpage »
  (non trouvé dans le dépôt) : il confirmerait la rue d'Avelghem et le tronçon sans rue au
  sud (voir la note de `59512-1994-ce`).
- **Circonscriptions de 1986 (relevé le 20 décembre 2026, nuit)** : `29736#5975` (Centre) n'a pas de
  circonscription de 1986 à 2012 (`circo/circo_1986_indetermine.csv` : « 7 et 8 ») ; une fois la ville
  coupée (1994), c'est un blanc de 466 ha dans la carte des circonscriptions. La loi 86-1197, selon
  Wikipédia (« Septième circonscription du Nord », composition 1988-2010), donne à la 7e la partie
  de Roubaix-Centre « située au sud d'une ligne définie par l'axe des voies ci-après : rue de
  Barbieux, rue H. Bossut et rue Jean-Moulin », jusqu'à la limite de Roubaix-Ouest, puis par les
  limites de Roubaix-Ouest et de Roubaix-Nord jusqu'à la place de la Liberté, puis place de la
  Liberté, rue de Lannoy, boulevard de Belfort et rue Monge jusqu'à la limite de Roubaix-Est ; le
  reste à la 8e (avec Nord et Ouest ; Est en 7e). Les limites de canton citées sont celles de 1982,
  que la base n'a pas : à tracer avec le décret 82-128, puis deux niveaux de 1994 à 2012 (texte de
  la loi à collationner au JO du 25 novembre 1986).
- **Avant 1892** : tracé le 3 décembre 2026 sur le plan général de 1886 (AM Roubaix 6Fi21/2),
  `59512-1815`, de 1815 à 1892 ; limite supposée inchangée depuis 1815, à confirmer.

---

## Tourcoing (59599)

### 25. Tourcoing-Nord-Est manque dans Tourcoing de 1968 à 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `38378#5962` dans 5962 de 1968 au 1982-03-14. Reste : 1941-1968 et 1982-1994.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : limites de 1895, en
  deux lignes (A-B : rues de Paris … Racine ; B-C : rues de Dunkerque … de Mouscron). Trois
  cantons : Nord, Nord-Est, Sud. La chronologie ne donne aucun redécoupage de la ville après 1895.
- **Base** :
  - 1895-1941 et 1994-2013 : trois fractions (`38378#5961` Nord, `#5962` Nord-Est, `#5963` Sud) ;
  - 1968-1982 : seulement le Nord et le Sud ;
  - 1941-1968 et 1982-1994 : aucun canton.
- **Conséquence** : entre 1968 et 1982, le morceau nord (612,2 ha, entre A-B, B-C, la limite de
  Neuville-en-Ferrain et la frontière belge) n'est pas tiré.
- **À inscrire** : l'appartenance de `38378#5962` à Tourcoing-Nord-Est (5962) de 1968 à 1982. Et
  peut-être aussi de 1982 à 1994 pour les trois fractions, si la base doit couvrir ces années.
  L'ancre est déjà posée (POINT(711626 7070814), datée 1895-01-01 → 2013-01-01).
- **Tracé** : `59599-1` (A-B) et `59599-2` (B-C), du 1er janvier 1895 au 1er janvier 2013.
  Conforme en 1900, 1950, 1990 et 2005.

---

## Chalon-sur-Saône (71076)

### 26. Chalon-Ville et Chalon-Périphérie (1973-1985) n'existent pas

- **Trié le 23 décembre 2026 — clos** : 7153 posé de 1973 à 1985 (`§ 224`).
- **Non inscrit par `144` (15 novembre 2026)** : Ville et Périphérie (1973-1985) : unités à créer, ou application de la règle de nomenclature, que seul Adrien peut étendre ; limite rive droite non tracée. Nord/Sud jusqu'en 1973 déjà en base.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 27 septembre 2026 : « 1876-1986 : la Saône » ;
  - décret n° 73-769 du 2 août 1973 (JO du 4 août 1973), `cantons/communes_coupees_1973_1984.csv` :
    Chalon-sur-Saône-Nord est divisé en Chalon-sur-Saône-Ville et Chalon-sur-Saône-Périphérie.
    La portion de ville de Périphérie est décrite par des limites et des voies ; Ville a le reste
    de la rive droite ;
  - décret n° 84-1237 du 24 décembre 1984 : Centre, Nord, Ouest, Sud (en base à partir de 1985).
- **Base** :
  - 1870-1941 : `7729#7106` Nord, `7729#7107` Sud ;
  - 1941-1985 : aucun canton ;
  - à partir du 10 mars 1985 : quatre fractions.
- **À inscrire** :
  - Nord et Sud jusqu'en 1973 ;
  - puis Ville, Périphérie et Sud de 1973 à 1985. Ville et Périphérie sont deux unités à créer,
    chacune avec sa fraction de Chalon.
- **Tracé** : `71076-1` (la Saône), du 1er janvier 1876 au 10 mars 1985, avec des ancres datées.
  La limite entre Ville et Périphérie, sur la rive droite, est à tracer sur le texte de 73-769
  quand les unités existeront.
- **À vérifier** : le texte donne 1876 pour début, la base 1870. Quelle limite valait de 1870 à
  1876 ?

---

## Valenciennes (59606)

### 27. Valenciennes-Est manque dans Valenciennes de 1968 à 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `38657#5965` dans 5965 de 1968 au 1982-03-14 ; la fraction existait, rangée sous Hautmont (`38657#5969`, retirée). Reste : 1941-1968 et 1982-1994.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : découpage de 1801,
  « n'a subi que d'imperceptibles modifications à la fin du XIXe siècle », sans texte de loi.
  Deux lignes : A-B (avenue Dampierre … rue de Paris) et C-D (avenue de Reims … le
  Vieil-Escaut). La création d'Anzin en 1982 prend sur les communes rurales de Valenciennes-Nord
  et ne recoupe pas la ville.
- **Base** :
  - 1870-1941 et 1994-2013 : `38657#5965` Est, `#5966` Nord, `#5967` Sud ;
  - 1968-1982 : seulement le Nord et le Sud ;
  - 1941-1968 et 1982-1994 : aucun canton.
- **Conséquence** : entre 1968 et 1982, le morceau est (247,5 ha, entre C-D, la limite de Marly
  et celle de Saint-Saulve) n'est pas tiré.
- **À inscrire** : l'appartenance de `38657#5965` à Valenciennes-Est (5965) de 1968 à 1982.
  L'ancre est déjà posée (POINT(737930 7028863), datée 1801-01-01 → 2013-01-01).
- **Tracé** : `59606-1` (A-B) et `59606-2` (C-D), de 1801 à 2013.

---

## Wattrelos (59650)

### 28. Une fraction de Roubaix-Ouest à Wattrelos après 1892, que le texte ne connaît pas

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : l'appartenance de `41221#5954` à Roubaix-Ouest close au 1892-01-01 ; `98` rend la ville conforme. Reste : 1968-1982 et les deux points à vérifier.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : limite de 1892, une
  seule ligne (rues Carnot, Jean-Jaurès, Lebas, cours Saint-Liévin, rue Jules-Guesde) entre
  Roubaix-Nord et Roubaix-Est. Elle prolonge la ligne A-B de Roubaix.
- **Base** :
  - 1870-1892 : `41221#5952` Est et `41221#5954` Ouest ;
  - 1892-1941 : Est, Nord (`#5953`) **et Ouest** ;
  - 1994-2013 : Est et Nord.
- **Lecture** : Roubaix-Nord est créé en 1892 par division de l'Est et de l'Ouest. La part de
  Wattrelos qui était à l'Ouest est passée au Nord ; il n'y a plus d'Ouest à Wattrelos.
- **À inscrire** : clore l'appartenance de `41221#5954` à Roubaix-Ouest au 1er janvier 1892.
  Et, si la base doit couvrir 1968-1982, Est et Nord à Wattrelos (la base n'y a aucun canton).
- **Recette** : en attendant, `98` classe la ville « FRACTION SANS ANCRE (base) » en 1892. La
  ligne ferme et la ville est couverte.
- **Tracé** : `59650-1`, du 1er janvier 1892 au 1er janvier 2013, avec des ancres datées.
- **À vérifier** :
  - avant 1892 (Est / Ouest), la limite était-elle la même ligne ?
  - la limite de 1892 vaut-elle jusqu'en 2013 ?

---

## Beauvais (60057)

### 29. Beauvais n'a aucune fraction de 1941 à 1998

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Nord-Est et Sud-Ouest de 1941 au 1982-03-14 (l'atome entier retiré du Sud-Ouest), les trois fractions de 1982 à 1998. Reste : les quatre communes rurales de 1973 à 1982.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 27 septembre 2026 : limite Nord-Est / Sud-Ouest
    1958-1986 (rue de Saint-Just-des-Marais … rue Louis-Coatalen, chemin de fer) ;
  - décret n° 82-63 du 20 janvier 1982 (JO du 22 janvier 1982,
    `jorf_txt/JORF_19820122_18_col.txt`) : le Nord-Est est divisé en Nord-Est et Nord-Ouest.
    La limite sud du Nord-Est y est la même que chez Gaudillère.
- **Base** :
  - 1870-1941 : `3332#6003` Nord-Est, `3332#6004` Sud-Ouest. La cible de 1870-1943 est celle
    d'avant l'annexion de Marissel, Notre-Dame-du-Thil, Saint-Just-des-Marais et Voisinlieu
    (19 février 1943) ;
  - 1968-1973 : l'atome entier `3332` dans le Sud-Ouest. **Faux** : la ville était partagée ;
  - 1973-1998 : rien ;
  - à partir du 15 mars 1998 : Nord-Est, Sud-Ouest et Nord-Ouest (`3332#6040`).
- **À inscrire** :
  - `3332#6003` (Nord-Est) et `3332#6004` (Sud-Ouest) de 1958 à 1982, à la place de l'atome
    entier dans le Sud-Ouest ;
  - puis Nord-Est, Nord-Ouest et Sud-Ouest à partir du 22 janvier 1982 (JO).
- **Tracé** (tout est dessiné dès maintenant, par la règle du chevauchement) :
  - `60057-1` : limite du Sud-Ouest, partie commune à Gaudillère et au décret, de 1958 à 2013 ;
  - `60057-2` : ouest selon Gaudillère (rue de Saint-Just-des-Marais, puis l'Avelon), de 1958 à
    1982 ;
  - `60057-3` : ouest selon le décret de 1982 (rivières de Saint-Quentin et de Saint-Just, puis
    l'Avelon), de 1982 à 2013 ;
  - `60057-4` : limite Nord-Ouest / Nord-Est (ancienne RN 1, rue de Calais, rue Gambetta), de 1982
    à 2013.

  Les ancres sont datées : Nord-Est et Sud-Ouest pour 1958-1982, les trois cantons pour 1982-2013.
  **Arbitrages d'Adrien (27 septembre 2026)** : 1986 n'est que l'horizon de Gaudillère, qui ne
  connaît pas l'après-1995 ; la limite est prolongée jusqu'en 2013. À l'ouest, après 1982, on suit
  le décret. Environ 50 ha passent du Sud-Ouest au Nord-Ouest en 1982.
---

## Boulogne-sur-Mer (62160)

### 31. Boulogne-Nord de 1968 à 1973 rangé sous « Calais-Nord-Ouest »

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `5200#6213` de 1968 à 1973 à la place de `5200#6215` (Calais-Nord-Ouest, retirée) ; Nord et Sud de 1973 à 1985 ; Nord-Est, Sud, Nord-Ouest de 1985 à 1992 ; le nom Nord-Est dès 1985. `98` rend la ville conforme. Reste : les communes rurales.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : limite Nord / Sud
  1958-1986 (rues de Saint-Omer, de Porte-Neuve, boulevard Mariette, Grande-Rue, rue de la
  Lampe, pont de l'Entente-Cordiale, la Liane). Le décret n° 84-1236 du 24 décembre 1984 crée
  ensuite Boulogne-Nord-Ouest et Le Portel, et renomme le Nord en Nord-Est.
- **Base** :
  - 1870-1941 : `5200#6213` Nord, `5200#6214` Sud ;
  - 1968-1973 : `5200#6214` Sud et **`5200#6215` dans l'unité 6215 « Calais-Nord-Ouest »**, sans
    géométrie. C'est très probablement le Nord de Boulogne, pris sous un code de canton réutilisé
    plus tard par Calais-Nord-Ouest ;
  - 1973-1992 : rien ;
  - à partir du 22 mars 1992 : Nord(-Est), Sud, Nord-Ouest et Le Portel (le décret dit 1985).
- **À inscrire** :
  - l'appartenance de 1968-1973 : `5200#6213` (Boulogne-Nord) à la place de `5200#6215` ;
  - Nord et Sud de 1973 à 1985, puis le régime de 1985 à partir du 10 mars 1985.
- **Tracé** :
  - `62160-1` : la limite de 1958 (Saint-Omer, Grande-Rue, Liane), de 1958 à 2013. Les décrets de
    1984 et 1991 la gardent ;
  - `62160-2` : la limite Nord-Ouest / Nord-Est du décret 84-1236, de 1985 à 2013 ;
  - `62160-3` : la limite Le Portel / Sud du décret 91-217, de 1992 à 2013.

  Les ancres sont datées : Nord et Sud pour 1958-1985 ; Nord-Est, Nord-Ouest et Sud pour 1985-2013 ;
  Le Portel pour 1992-2013. Tout est dessiné, sauf le Nord en 1968-1973, et la recette dit
  « FRACTION ABSENTE + FRACTION SANS ANCRE (base) » pour cette seule période.
- **À inscrire aussi** : Nord-Est, Nord-Ouest et Sud du 10 mars 1985 au 22 mars 1992. La base les
  fait commencer en 1992, avec Le Portel, qui ne date bien que de 1992.

---

## Méricourt (62570)

### 32. Avion et Rouvroy à Méricourt de 1985 à 1992 : absents

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions du 1985-03-10 au 1992-03-22. Reste : 1973-1985 (Avion, à vérifier).
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 84-1236 du 24 décembre 1984 (JO du 30 décembre 1984), art. 1er. Il crée
  le canton de Rouvroy (Drocourt, Rouvroy et la partie de Méricourt à l'est d'une ligne : voie
  ferrée Hénin-Beaumont - Lens, rues Pierre-Simon … Raoul-Briquet, déviation du C.D. 40, C.D. 50 E).
  Le reste de Méricourt demeure dans Avion.
- **Base** :
  - jusqu'au 23 septembre 1973 : l'atome entier `22076` dans Vimy (6245) ;
  - de 1973 à 1992 : rien ;
  - à partir du 22 mars 1992 : `22076#6252` Avion et `22076#6267` Rouvroy.
- **À inscrire** :
  - les deux fractions à partir du 10 mars 1985 ;
  - et, de 1973 à 1985, Méricourt entière dans son canton de 1973. Avion, d'après la
    chronologie, qui fait naître Rouvroy « par division d'Avion » ; à vérifier.
- **Tracé** : `62570-1`, du 10 mars 1985 au 1er janvier 2013, avec des ancres datées. Elles jouent
  déjà sur 1985-1992 par la règle des ancres datées.

---

## Meaux (77284)

### 33. Meaux-Nord et Meaux-Sud de 1976 à 1994 : absents

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la ville entière dans 7717 de 1955 au 1976-03-07, les deux fractions jusqu'en 1994, le nom Meaux-Nord dès 1976. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret du 28 octobre 1975 (JO du 9 novembre 1975, p. 11516-11517,
  `jorf_txt/JORF_19751109_261_col.txt`), art. 4. Le canton de Meaux est divisé en Meaux-Nord et
  Meaux-Sud, séparés par l'avenue Galliéni … l'avenue du Président-Roosevelt, le canal de l'Ourcq
  et le déversoir du canal vers la Marne. Le décret n'est pas dans
  `cantons/communes_coupees_1973_1984.csv`.
- **Base** :
  - l'atome entier `21801` dans « Meaux » (7717) jusqu'en 1955 ;
  - puis rien ;
  - à partir du 20 mars 1994 : `21801#7717` (« Meaux » jusqu'en 1999, puis « Meaux-Nord ») et
    `21801#7731` Meaux-Sud.
- **À inscrire** :
  - les deux fractions à partir du 7 mars 1976 (cantonales), avec les communes rurales du décret ;
  - le nom Meaux-Nord dès 1976 ;
  - la ville entière dans Meaux de 1955 à 1976.
- **Tracé** : `77284-1`, du 7 mars 1976 au 1er janvier 2013, avec des ancres datées. Elles jouent
  déjà sur 1976-1994.

---

## Melun (77288)

### 34. Melun-Nord et Melun-Sud de 1941 à 1994 : absents de la ville

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions du 1976-03-07 à 1994. Reste : 1941-1976, dont la limite n'a pas de texte.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret du 28 octobre 1975 (JO du 9 novembre 1975), art. 1er. Il recrée Melun-Nord
  et Melun-Sud avec une nouvelle limite dans la ville (rue de la Chasse … rue de Vaux), et crée
  Perthes et Savigny-le-Temple sur leurs communes rurales.
- **Base** : `21914#7718` Nord et `21914#7719` Sud de 1870 à 1941, puis de 1994 à 2013 seulement.
- **À inscrire** : les deux fractions de 1976 (7 mars) à 1994 ; celles de 1941-1976 si la base doit
  couvrir ces années.
- **Tracé** : `77288-1`, du 7 mars 1976 au 1er janvier 2013, avec des ancres datées. La limite
  d'avant 1976 n'est pas tracée : il faut son texte.

---

## Niort (79191)

### 35. Niort de 1941 à 1973 : l'atome entier dans Niort-1

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Niort-1 et Niort-2 en fractions de 1941 à 1973 (l'atome entier retiré), les noms Niort-Nord et Niort-Ouest dès 1973. Reste : la limite de 1964-1973.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 27 septembre 2026, sans date : la limite Niort-1 /
    Niort-2 dans la commune d'avant 1964 (avenue du Maréchal-de-Lattre … avenue de Paris) ;
  - décret n° 73-673 du 13 juillet 1973 (JO du 17 juillet 1973,
    `cantons/communes_coupees_1973_1984.csv`) : Niort-Nord, Niort-Ouest et Niort-Est remplacent
    Niort-1 et Niort-2, avec des limites dans la ville décrites voie par voie.
- **Base** :
  - 1870-1941 : `25044#7920` Niort-1, `25044#7921` Niort-2 ;
  - 1968-1973 : **l'atome entier `25044` dans Niort-1**, alors que la ville était partagée ;
  - à partir du 23 septembre 1973 : `#7920` (Niort-1, puis Niort-Nord en 1999), `#7921` (Niort-2,
    puis Niort-Ouest), `#7933` Niort-Est. Les noms Nord et Ouest datent de 1973 dans le décret.
- **À inscrire** :
  - Niort-1 / Niort-2 en fractions de 1941 à 1973, à la place de l'atome entier ;
  - les noms Niort-Nord et Niort-Ouest dès 1973.
- **Tracé** :
  - `79191-1` : la limite Niort-1 / Niort-2 (Gaudillère), du 1er janvier 1870 au 21 juin 1964, dans
    la commune d'avant les annexions ;
  - `79191-2` : la limite du Nord (décret 73-673), du 23 septembre 1973 au 1er janvier 2013 ;
  - `79191-3` : la limite Est / Ouest (décret 73-673), aux mêmes dates.

  Les ancres sont datées (1870-1964 et 1973-2013). Rien n'est tracé de 1964 à 1973 : la limite
  dans la commune agrandie n'a pas de texte.

---

## Tulle (19272)

### 37. Tulle de 1941 à 1985 : l'atome entier dans Tulle-Sud, puis les cantons urbains en retard

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions de 1941 à 1982 (l'atome entier retiré), puis les cantons urbains de 1982 à 1985 sous leurs noms. Reste : la fraction `15794#1925` et `15506#1926` de 1968-1982, accrochées à d'autres atomes (Gimel ?), à examiner.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 27 septembre 2026 : « la Corrèze » sépare Tulle-Nord
    et Tulle-Sud ;
  - décret n° 82-120 du 2 février 1982 (JO du 4 février 1982, p. 456-457,
    `jorf_txt/JORF_19820204_29_col.txt`), art. 2 : Tulle-Urbain-Nord, Tulle-Urbain-Sud,
    Tulle-Campagne-Nord (Naves) et Tulle-Campagne-Sud (Laguenne) remplacent Tulle-Nord et
    Tulle-Sud. La limite dans la ville change : chemin rural près de Feix, rues Léger-Rabes,
    René-et-Émile-Fage, Félix-Vidalin, la Corrèze entre le pont de l'Escurol et la passerelle
    Mermoz, avenue Malaquin, rues de l'Estabournie et Pauphile, chemin du Monteil.
- **Base** :
  - 1870-1941 : `38367#1925` Tulle-Nord, `38367#1926` Tulle-Sud ;
  - 1968-1982 : **l'atome entier dans Tulle-Sud** ;
  - à partir du 10 mars 1985 : `#1925` et `#1926`, nommés Tulle-Nord et Tulle-Sud jusqu'en 1999,
    puis Tulle-Urbain-Nord et Tulle-Urbain-Sud.
- **À inscrire** :
  - les deux fractions de 1941 à 1982, à la place de l'atome entier ;
  - les cantons urbains dès le 14 mars 1982 (et non 1985), sous leurs noms du décret.
- **Tracé** :
  - `19272-1` : la Corrèze, du 1er janvier 1808 au 14 mars 1982 ;
  - `19272-2` : la limite des cantons urbains (décret 82-120), du 14 mars 1982 au 1er janvier 2013.

  Les ancres sont datées pour les deux périodes.

---

## Tarbes (65440)

### 38. Tarbes avant 1870, et le régime de 1973-1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#6528` à `#6532` du 1973-09-23 au 1982-03-14 (décret 73-729) ; lignes et ancres datées dès 1973. Avant 1870 déjà en base (1815).

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 28 septembre 2026 : limite Tarbes-Nord /
    Tarbes-Sud de 1801 à 1853 ;
  - chronologie : limites refixées le 7 juin 1853 ; Tarbes-1 à 5, Aureilhan et Séméac le
    23 juillet 1973.
- **Base** :
  - `37084#6521` Nord et `#6522` Sud de 1870 à 1941 et de 1968 à 1973 ;
  - rien de 1973 à 1982 ;
  - cinq fractions (1er à 5e canton) à partir du 14 mars 1982, alors que la chronologie donne 1973.
- **À inscrire** :
  - les appartenances d'avant 1870 si la base doit remonter à 1801 ;
  - les cinq cantons de 1973 à 1982.
- **Tracé** :
  - `65440-1` : la limite de 1801-1853 ;
  - `65440-2` : la limite de 1853, du 7 juin 1853 au 1er janvier 2013 : le décret 73-729 la garde
    comme axe de ses cinq cantons ;
  - `65440-3` (I / II), `-4` (III / IV-V, voie ferrée de Bayonne et gare) et `-5` (IV / V) : le
    décret 73-729, du 23 septembre 1973 au 1er janvier 2013.

  Nord à l'ouest, Sud à l'est (arbitrage d'Adrien). Les ancres sont datées pour les trois
  régimes. On suppose que les numéros 1er à 5e de la base correspondent à Tarbes-I à V du décret.

---

## Perpignan (66136)

### 39. Perpignan de 1973 à 1998 : sept puis neuf cantons absents

- **Trié le 23 décembre 2026 — clos** : sept cantons dès 1973, huit en 1982, neuf en 1985 (`§ 224`).
- **Non inscrit par `144` (15 novembre 2026)** : la correspondance numéros/décrets reste « à vérifier » ; `#6620`-`#6623` posés en 1973-1982 ne toucheraient rien (rien avant 1998), le régime de 1982 n'est pas tracé ; 6608/6609 portent déjà la ville de 1973 à 1998.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 28 septembre 2026 : la partie urbaine de
    Perpignan-Ouest est une enclave de 83 ha dans le canton Est, bordée par l'avenue
    Maréchal-Leclerc … la place de la Résistance ;
  - décret n° 73-819 du 16 août 1973 : Perpignan-I à VII (VI a exactement les limites de
    l'ancienne enclave de l'Ouest) ;
  - décret n° 82-84 du 25 janvier 1982 : Perpignan-VIII et IX, avec des limites redécrites pour
    I, III, IV et V (`cantons/communes_coupees_1973_1984.csv`).
- **Base** :
  - `26522#6608` Est et `#6609` Ouest en 1870-1941 et 1968-1973 ;
  - rien de 1973 à 1998 ;
  - à partir du 15 mars 1998 : 6608 et 6609, nommés Est et Ouest jusqu'en 1999 (puis « 1er » et
    « 2e canton »), et `#6620` à `#6626` (3e à 9e canton).
- **À inscrire** : les sept cantons de 1973 à 1982, puis les neuf de 1982 à 1998. Il faut aussi
  vérifier la correspondance entre les numéros 1er à 9e de la base et les cantons I à IX des
  décrets.
- **Tracé** :
  - `66136-1` : l'anneau de l'enclave (Ouest de 1870 à 1973, puis VI de 1973 à 1982) ;
  - `66136-2` et `-3` : la Têt, en deux traversées (I / rive droite) ;
  - `66136-4` : II / III (D617A, avenue Rosette-Blanc … rue Saint-Exupéry) ;
  - `66136-5` : III et II / IV (D914, route d'Elne, avenue d'Argelès, avenue Guynemer, rue
    Waldeck-Rousseau) ;
  - `66136-6` : IV / V (D900, avenue d'Espagne, avenue du Général-Guillaut) ;
  - `66136-7` : II / V (avenue de Grande-Bretagne, puis la Têt ; la rue de la Rivière est
    introuvable).

  Tout vaut du 23 septembre 1973 au 14 mars 1982, avec des ancres datées ; on suppose que les numéros
  1er à 6e de la base correspondent aux cantons I à VI. Le régime de 1982 (décret 82-84, neuf
  cantons) reste à tracer.

---

## Chambéry (73065)

### 40. Chambéry de 1941 à 1985, et les terres annexées en 1961

- **Complété le 22 décembre 2026** : le régime de 1973-1985 est inscrit par `villes.sql § 231`, et les circonscriptions par `trous_reports.sql § 217`. Rien ne reste.
- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Nord et Sud de 1941 au 1973-09-23 ; les terres annexées en 1961 ancrées à Chambéry-Nord (arbitrage d'Adrien), plus de morceau vide. Reste : le régime de 1973-1985.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 28 septembre 2026 : limite Nord / Sud de 1860 à
    1973, décrite dans la commune d'avant l'annexion de Bissy et de Chambéry-le-Vieux (6 mai
    1961) ;
  - chronologie : Chambéry-Sud-Ouest, La Ravoire et Saint-Alban-Leysse le 2 août 1973 ;
    Chambéry-Est le 23 janvier 1985.
- **Base** :
  - `7760#7309` Nord et `#7310` Sud de 1870 à 1941 ;
  - rien de 1941 à 1985 ;
  - quatre fractions à partir du 10 mars 1985, alors que le Sud-Ouest date de 1973.
  - Bissy (`4350`) et Chambéry-le-Vieux (`7761`) sont dans La Motte-Servolex jusqu'en 1955, puis
    sans canton.
- **À inscrire** :
  - Nord et Sud de 1941 à 1973 ;
  - **une fraction de Chambéry dans La Motte-Servolex (7319) de 1961 à 1973**, pour les terres
    annexées (1 076,7 ha à l'ouest de l'ancienne limite ; ancre possible POINT(925840 6503285)) ;
  - le régime de 1973 (Nord, Sud, Sud-Ouest, et les parts de La Ravoire et de Saint-Alban-Leysse
    s'il y en a).
- **Tracé** :
  - `73065-1` : la limite du texte, du 24 novembre 1860 au 23 septembre 1973 ;
  - `73065-2` : l'ancienne limite de Chambéry, de 1961 à 1973.

  En 1961-1973, le morceau des terres annexées n'a pas d'ancre et n'est pas dessiné
  (`pose_coupe.py --vides-admis`).
- **13 décembre 2026 : régimes de 1973 et de 1985 tracés** (décret du 2 août 1973, JO du 4 août,
  `jorf_txt/JORF_19730804_180_col.txt` l. 3267-3310 ; décret du 23 janvier 1985, JO du 24 janvier,
  `jorf_txt/JORF_19850124_20_col.txt` l. 1389-1407). Lignes `73065-1973-nord-sud`, `-sud-so`,
  `-nord-so` (1973-09-23 → 1985-03-10) et `73065-1985-est-sud`, `-sud-so`, `-so-nord-est`,
  `-nord-est` (1985-03-10 → 2013-01-01), fichiers dans `cartes/sorties/decoupes/73065_chambery/`.
  **Reste à inscrire** : Chambéry-Sud-Ouest (`7760#7331`) du **1973-09-23 au 1985-03-10** (la base
  ne l'a qu'à partir de 1985), avec les communes que le décret de 1973 lui donne s'il y en a. Son
  ancre est déjà posée, datée 1973-1985 : `7760#7331=POINT(925800 6501600)`. D'ici là, le morceau
  Sud-Ouest (770 ha) n'est pas tiré de 1973 à 1985 (`--vides-admis 1`).

---

## Saumur (49328)

### 41. Saumur de 1941 à 1985, et la limite Nord-Est / Nord-Ouest d'avant 1963

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Nord-Ouest et Sud de 1941 à 1985, Nord-Est de 1941 au 1963-05-30 (l'atome entier retiré). Reste : la limite Nord-Est / Nord-Ouest d'avant 1963.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 29 septembre 2026 : « la Loire (les îles appartenant
    au canton Nord) » ;
  - chronologie : transfert du chef-lieu de Saumur-Nord-Est à Allonnes le 30 mai 1963, avec
    fixation des limites.
- **Base** :
  - 1870-1941 : trois fractions (`35529#4927` Nord-Est, `#4928` Nord-Ouest, `#4929` Sud) ;
  - 1968-1973 : **l'atome entier dans le Sud** ;
  - rien de 1973 à 1985 ;
  - à partir du 10 mars 1985 : `#4928` (Nord-Ouest, puis Nord en 1999) et `#4929` Sud.
- **À inscrire** : Nord-Ouest et Sud de 1963 à 1985 (et Nord-Est de 1941 à 1963), à la place de
  l'atome entier dans le Sud en 1968-1973.
- **Tracé** :
  - `49328-1` (1963-1973, commune d'avant la fusion) ;
  - `49328-2` et `-3` (1973-2013, commune agrandie) : rive sud de l'ensemble des bras de la Loire,
    les îles allant au Nord, sauf l'île de l'est (16 ha), au Sud (correction d'Adrien, 1er octobre
    2026).
- **Non tracé** : avant 1963, la limite Nord-Est / Nord-Ouest au nord de la Loire. Le texte ne la
  donne pas.
- **12 décembre 2026** : source possible aux archives municipales de Saumur, cote `1Fi_190`, atlas
  cantonal de Maine-et-Loire de 1867 (service vicinal, préfet Bascou, 1/50 000), planche « Cantons
  de Saumur N., N.-E., Sud » : les trois cantons y figurent ensemble, la limite devrait y être.
  L'impression de la visionneuse (3 280 × 1 738 px pour la double page) ne la laisse pas voir. À
  refaire par une capture zoomée sur Saumur et les îles, ou en demandant l'image en haute
  définition. Journal du 12 décembre.
- **13 décembre 2026 : tracé de 1801 à 1963** sur l'arrêté du 27 brumaire an X (Rondonneau,
  t. 8, p. 584-585, image lue ; `cartes/sorties/decoupes/49328_saumur/sources/`) : Nord-Est = « les maisons
  situées sur la droite, en allant du pont de la Croix-Verte au chemin qui conduit à Vernantes »,
  Nord-Ouest = l'île Poumau, les ponts et la gauche du même chemin. Lignes `49328-1801-loire` (rive
  sud des bras, comme `49328-1`) et `49328-1801-croix-verte` (rue de Rouen, axe du pont, bras nord),
  1801-11-18 → 1963-05-30 : Sud 942,2 ha, Nord-Ouest 191,9 ha, Nord-Est 133,4 ha. Rien à inscrire ;
  l'atlas de 1867 (1Fi190) servirait de contrôle.
---

## Le Mans (72181)

### 42. Le Mans : les trois cantons avant 1870 et de 1941 à 1967

- **Trié le 23 décembre 2026 — clos** : six cantons dès 1967 ; codes à relire (RESTE_A_FAIRE § 0, n° 3).
- **Non inscrit par `144` (15 novembre 2026)** : 1815-1870 et 1941-1967 déjà en base ; reste les six cantons de 1967-1982 : ni lignes ni correspondance d'unités.

- **Inscrit par `sql/cantons.sql § 216` et tracé le 20 décembre 2026** : les six fractions de 1967-1982 (`20932#7219` Centre, `#7220` Est, `#7221` Nord, `#7234` Nord-Ouest, `#7235` Sud, `#7236` Sud-Ouest ; codes déduits de l'ordre alphabétique, à valider), les 23 communes rurales du décret 67-669 (JO du 9 août 1967) ; lignes `72181-1967-*` (7) et ancres datées 1967-1982.

- **Sources** :
  - Gaudillère, extraits donnés par Adrien le 1er octobre 2026 : 1801-1892 (la Sarthe et la
    Cité) et 1892-1967 (A-B : détour de la Cité par la rue Barbier et le pont du Greffier ; C-D :
    voie ferrée) ;
  - chronologie cantonale p. 815 : fixation des limites entre les 3 cantons le 13 juillet 1892 ;
    création des six cantons Le Mans-Centre, -Est, -Nord, -Nord-Ouest, -Sud et -Sud-Ouest le
    8 août 1967.
- **Base** : `20932#7219` Le Mans-1, `#7220` Le Mans-2, `#7221` Le Mans-3 de 1870 à 1941 ; rien
  de 1941 à 1982 (ni les trois cantons jusqu'en 1967, ni les six de 1967-1982).
- **À inscrire** : les trois fractions de 1801 à 1870 et de 1941 au 8 août 1967 ; les six cantons
  de 1967 à 1982.
- **Tracé** :
  - `72181-1` à `-23` (1801 → 13 juillet 1892, fin calée ce jour sur la chronologie au lieu du
    1er janvier 1892) ;
  - depuis le 24 décembre 2026, l'ancienne limite `72181-21` à `-23` vaut dès 1801 (et non 1855) ;
  - `72181-31` à `-33` (13 juillet 1892 → 8 août 1967), ancres datées : Le Mans-1 POINT(492000
    6772500), Le Mans-2 POINT(489000 6771500) et POINT(490892 6771343), Le Mans-3 POINT(491500
    6767000). Elles joueront de 1941 à 1967 dès que les appartenances seront inscrites.
---

## Le Havre (76351)

### 43. Le Havre : les six cantons de 1888, leurs noms, et 1941-1964

- **Trié le 23 décembre 2026 — reste, faute de source** : cantons de 1964 à 1981, plan non publié ; 1982-1992 posé (`§ 224`).
- **Non inscrit par `144` (15 novembre 2026)** : 1941-1964 déjà en base ; renommage 7627-7629 en Le Havre-1 à 3 « à confirmer » ; Graville : rien à poser (ANR close en 1919, son sol est dans la fraction `16833#7630`).

- **Sources** :
  - Gaudillère, page « Le Havre (1888-1964) » photographiée par Adrien le 2 octobre 2026 :
    plan annexé à la loi du 7 juillet 1888, limites A-B, C-D, E-F, et « la commune de
    Graville-Sainte-Honorine fut annexée au Havre (4ème canton) par la loi du 18/10/1919 » ;
  - chronologie cantonale p. 817 : Le Havre-1 à 6 le 7 juillet 1888 ; Le Havre-7 le 28 janvier
    1964.
- **Base** :
  - 1888-1941 : `16833#7627` à `#7632`, nommées Le Havre-Nord, -Sud, -Est, -4, -5, -6. Les trois
    premières gardent les noms des cantons d'avant 1888, que la loi de 1888 a supprimés ;
  - Graville (atome 16104) : Le Havre-Est 1870-1888, Le Havre-6 1888-1919, puis plus rien ;
  - rien de 1941 à 1992.
- **À inscrire** :
  - renommer 7627, 7628, 7629 en Le Havre-1, -2, -3 pour 1888-1964. La découpe les a prises dans
    cet ordre ; à confirmer ;
  - les six fractions de 1941 au 28 janvier 1964 ;
  - Graville au 4e canton de 1919 à 1964 : elle est dans l'ANR du Havre et ancrée au 4e.
- **Tracé** : `76351-1` à `-7` (1888-1964 : A-B, C-D en deux parties, E-F en deux parties,
  ancienne limite de Graville en deux tronçons) ; `76351-8` (limite de Bléville, 1953-1964) et
  `-9` (limite de Sanvic, 1955-1964). Bléville et Sanvic vont au 6e, dont elles étaient
  communes.
- **24 décembre 2026, page « Le Havre » 1958-1986 et 1986 photographiée par Adrien** : limite 5e/6e de 1982-2013 (4e/5e après 1991) reprise
  sur le plan de 1986 ; posée. Limite 3e/4e de 1919-1964 au sud-est : NON modifiée. Le plan s'arrête aux quais et ne montre pas les terres au
  sud (880 ha, au Havre avant 1919 d'après l'ANR, laissées au 3e) ; il ne contredit donc pas `76351-7`. `76351-1919-port-est` reste tracée
  à la main, faute de source.
- **À vérifier** : 1er et 2e cantons réunis en base dès 1982, alors que la réunion date du décret 91-218 ; Rouelles passe de la 6e à la 7e
  circonscription en 1973.
- **Corrigé dans `98`** (pas en base) : `cible_ville` écarte un atome absorbé dont toutes les ANR
  sont closes. Graville après 1919 reprenait jusque-là le contour moderne du Havre, et Gap
  l'atome 8884 après 1895. Il écarte aussi une commune encore à part qui a son propre canton
  (Graville avant 1919).
---

## Rouen (76540)

### 44. Rouen : les six cantons avant 1870 et de 1941 à 1982

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : 1815-1870 et 1941-1982 en base.

- **Sources** :
  - Gaudillère, page « Découpage cantonal (1801-1982) » photographiée par Adrien le 2 octobre
    2026 : plan annexé à la loi du 27 novembre 1887, limites de 1801 à 1982 ;
  - chronologie cantonale p. 817 : limites de Rouen-3 et Rouen-4 fixées le 27 novembre 1887 ;
    Rouen-7 créé le 27 janvier 1982.
- **Base** : `29752#7642` à `#7647` (Rouen-1 à 6) de 1870 à 1941 seulement.
- **À inscrire** : les six fractions de 1801 à 1870 et de 1941 au 27 janvier 1982.
- **Tracé** : `76540-1` à `-6`, de 1801 à 1982, sauf `-2` (F-H, 1887-1982) et `-7` (F-H,
  1801-1887, reprise approchée du tracé de 1887). Les ancres sont datées de 1801 à 1982.
---

## Versailles (78646)

### 45. Versailles : Nord, Ouest, Sud avant 1870 et de 1941 à 1964

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : 1815-1870 et 1941-1964 en base ; noms 7826/7827/7829 réglés par `132`.

- **Sources** : Gaudillère, extrait donné par Adrien le 2 octobre 2026, 1801-1964 ; chronologie
  p. 818 : Versailles-Nord-Ouest créé le 28 janvier 1964.
- **Base** : `39569#7838` Nord, `#7839` Ouest, `#7840` Sud, de 1870 à 1941 seulement ; ensuite
  rien jusqu'en 1994. De 1994 à 1999, les fractions `#7826`, `#7827`, `#7829` portent les noms
  de Meulan, Milly, Montmorency, puis Versailles-Nord, -Nord-Ouest, -Sud. Les unités semblent
  réemployées : à vérifier.
- **À inscrire** : les trois fractions de 1801 à 1870 et de 1941 au 28 janvier 1964.
- **Tracé** : `78646-1` (A-D) et `-2` (B-C), de 1801 à 1964, ancres datées.
---

## Toulon (83137)

### 46. Toulon : les quatre cantons de 1901, leurs noms, et 1941-1964

- **Trié le 23 décembre 2026 — reste, faute de source** : cantons de 1964 à 1973.
- **Non inscrit par `144` (15 novembre 2026)** : 1941-1964 déjà en base ; renommage 8327/8328 « à confirmer » ; Le Revest « à vérifier ».

- **Sources** :
  - Gaudillère p. 647, photographiée par Adrien le 2 octobre 2026 : plan annexé à la loi du
    8 juillet 1901, limites A-B, C-D, E-F ;
  - chronologie p. 820 : Toulon-3 et Toulon-4 le 8 juillet 1901 ; Toulon-5 le 28 janvier 1964.
- **Base** :
  - `37812#8327` « Toulon-Est », `#8328` « Toulon-Ouest », `#8329` Toulon-3, `#8330` Toulon-4,
    de 1901 à 1941. Les deux premières gardent les noms d'avant 1901 ;
  - de 1968 à 1973, seulement `#8329`, `#8330`, `#8331`.
- **À inscrire** :
  - renommer 8327 et 8328 en Toulon-1 et Toulon-2 pour 1901-1964. La découpe les a prises dans
    cet ordre : le 1er canton est à l'ouest, le 2e au centre-ouest. À confirmer ;
  - les quatre fractions de 1941 au 28 janvier 1964.
- **Contrôle** : en 1930, la base met Le Revest (83103) au canton Toulon-4. Or, selon le plan, le
  bord nord de la ville face au Revest est au 1er et au 3e canton (2,8 km de contact avec le
  1er). Le 4e canton ne touche que La Valette et La Garde. À vérifier.
- **Tracé** : `83137-1` (A-B), `-2` (C-D), `-3` (E-F), de 1901 à 1964, ancres datées.
- **1973-1998, fait le 21 décembre 2026** (`villes.sql § 223`) : Toulon-I, II et VI à IX (`#8327`, `#8328`,
  `#8332` à `#8335`) n'avaient de canton qu'à partir du 1998-03-15 ; ils l'ont désormais depuis le 1973-09-23
  (décret 73-771, lignes `83137-1973-*` et ancres déjà posées). Restent 1964-1973 : seuls `#8329`, `#8330`
  (et `#8331` dès 1968) ont un canton. Il manque Toulon-1 et -2 de 1964 à 1973, et Toulon-5 de 1964 à 1968,
  et aucune ligne de canton n'est tracée pour ce régime. Le décret du 28 janvier 1964 est dans
  `jorf_txt/JORF_19640130_25_col.txt` (l. 2266-2310) : « en remplacement des 1er et 3e cantons », il crée
  Toulon-I, III et V, chacun « délimité par un tracé rouge [violet, jaune] sur le plan annexé ». Le texte ne
  décrit aucune limite. Il faut le plan annexé (Archives nationales ou AD du Var), ou Gaudillère si son atlas
  le reproduit. II et IV ne changent pas : leurs limites de 1901 (`83137-1` à `-3`) restent valables là où
  elles bordent II et IV.
- **Avant 1901 (12 décembre 2026)** : aucune ligne Toulon-Est / Toulon-Ouest en base. Indice
  seulement : deux plans des terrains acquis par l'État pour l'agrandissement de Toulon (août et
  septembre 1854, 1/2 500, source et cote à préciser), annotés au crayon « Toulon (Est) 13e »
  (section B 5e feuille : Sainte-Anne, Camp retranché, la Charité) et « Toulon (ouest) 11e »
  (sections B 2e, D 2e et 3e feuilles : Saint-Roch, route de Marseille). Leurs lignes sont celles
  des terrains militaires, pas des cantons. Bon pour contrôler des ancres d'avant 1901, pas pour
  tracer. Journal du 12 décembre.
- **13 décembre 2026** : cote trouvée, AM Toulon **6Fi121** (Pibou, 19 août 1854, « Canton ouest,
  sections B2, D2, D3 ») et **6Fi122** (Barlatier, « Canton est, section B5 »), indiqués par les AM le
  11 décembre en réponse à la demande du 29 novembre (recherche « limites cantons » dans
  archives.toulon.fr). Le catalogue confirme qu'il s'agit des planches parcellaires des terrains acquis
  par l'État, classées par canton : rien de plus que le 12 décembre.
- **1973-2013 tracé le 13 décembre 2026** (`cartes/sorties/decoupes/83137_toulon/1973/`) : décret 73-771 du 2 août
  1973 (JO du 4 août, `jorf_txt/JORF_19730804_180_col.txt` l. 3395-3480), Toulon-I à IX ; douze lignes
  `83137-1973-A` à `-K` et `-R` (voie ferrée), ancres datées 1973-09-23 → 2013-01-01 sur `37812#8327` (I) à
  `#8335` (IX). **À inscrire** : la base n'a les neuf fractions qu'à partir du 15 mars 1998 ; de 1973 à 1998
  elle n'a que `#8329`, `#8330` et `#8331` (sous les noms « Toulon-3 », « -4 », « 5e Canton ») : poser
  `#8327`, `#8328`, `#8332` à `#8335` du 23 septembre 1973 au 15 mars 1998, et les noms Toulon-I à -IX
  (La Valette, La Garde, Le Pradet et Le Revest forment le canton de La Valette, art. 1er). Les ancres
  sont prêtes. Le 2e canton de 1964-1973 « prend le nom de Toulon-V » (art. 2) : vérifier que `#8331`
  (5e) est bien sa suite, et non `#8328`.
- **Bord ouest** : le décret fait toucher le II à La Seyne ; en base, Toulon ne touche pas La Seyne (136 m,
  par la rade). Évenos (83053) borde bien Toulon au nord-ouest (3 km). Rien à inscrire.
---

## Alès (30007)

### 70. Alès : 1941-1968, et Nord-Est / Sud-Est dès 1973

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `347#3041` et Les Plans à 3041 de 1973 à 1992 (décret 73-721, relu) ; nom « Alès-Nord-Est » pour 3002 de 1973 à 1999. 3002, 3003 et les autres communes rurales y étaient déjà.

- **Sources** : Gaudillère, Alès 1958-1986 (extrait donné par Adrien le 4 octobre 2026) ;
  chronologie : Alès dédoublé en Est et Ouest le 18 mai 1858, l'Est en Nord-Est et Sud-Est le
  23 juillet 1973 ; décret 73-721 (`jorf_txt/JORF_19730725_171_col.txt`, lignes 1703-1731, et
  `cantons/communes_coupees_1973_1984.csv`).
- **Base** : `347#3003` (Ouest) et `#3002` (Est) de 1870 à 1941 et de 1968 au 23 septembre 1973 ;
  rien de 1941 à 1968 ni de 1973 à 1992 ; `#3002` s'appelle encore « Alès-Est » de 1992 à 1999 ;
  `#3041` (Sud-Est) ne commence qu'en 1992.
- **À inscrire** : les deux fractions de 1941 à 1968 ; Nord-Est et Sud-Est dès 1973.
- **Tracé** : `30007-1` (Est / Ouest), 1858-05-18 → 1973-09-23 ; ancres datées Ouest
  POINT(785000 6336500) et Est POINT(787000 6339000). La même ligne vaut après 1973 (le décret
  ne divise que l'Est) : à prolonger jusqu'en 2013 quand la limite Nord-Est / Sud-Est sera
  tracée (décret 73-721 ; ancre prête pour le Sud-Est : POINT(788500 6336000), non éprouvée).
- **Tracé après 1973 (écrit le 21 octobre 2026)** : `30007-2` (Ouest / reste, reprise de `30007-1`
  avec l'axe du Grabieux que nomme le décret 73-721 au lieu du quai du 8-Mai, 0,97 ha) et `30007-3`
  (Nord-Est / Sud-Est, décret 73-721), 1973-09-23 → 2013-01-01, ancres datées Ouest
  POINT(785000 6336500), Nord-Est `347#3002` POINT(787500 6338700), Sud-Est `347#3041`
  POINT(788500 6336000) ; CONFORME au 2000-01-01 et au 1980-01-01 (`--morceaux 3`). Aucun texte ne
  change ces limites avant le décret 2014-226. Reste à inscrire : les trois fractions de
  1973-09-23 à 1992-03-22 (communes rurales du décret : Nord-Est = Rousson,
  Saint-Julien-les-Rosiers, Saint-Martin-de-Valgalgues ; Sud-Est = Les Plans, Méjannes-lès-Alès,
  Mons, Saint-Hilaire-de-Brethmas, Saint-Privat-des-Vieux, Salindres, Servas), et le nom
  « Alès-Nord-Est » de `#3002` dès 1973 (la base dit « Alès-Est » jusqu'en 1999).
---

## Évreux (27229)

### 71. Évreux : décret 82-56, à inscrire dès 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Nord et Sud de 1941 à 1968, les quatre fractions de 1982 à 1992. Reste : rien.
- **16 novembre 2026 : plan de 1889 fourni par Adrien** (Quettier, annoté d'après les almanachs des AD de l'Eure,
  `cartes/sorties/decoupes/27229_evreux/plan_quettier_1889_annote.jpg`) : il suit les mêmes rues que `27229-1`. La ligne
  vaut désormais de 1815 (début des fractions en base) à 2013. Rien à inscrire en base.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Évreux 1863-1870 ; décret n° 82-56 du 20 janvier 1982 (JO du
  22 janvier ; `jorf_txt/JORF_19820122_18_col.txt`, lignes 599-630), qui divise le canton Sud en
  Est, Sud et Ouest et reprend mot pour mot la limite du Nord.
- **Base** : `13353#2716` (Nord) et `#2717` (Sud) de 1870 à 1941, de 1968 au 14 mars 1982 et de
  1992 à 2013 ; `#2737` (Est) et `#2738` (Ouest) seulement à partir du 22 mars 1992 ; rien de
  1941 à 1968 ni de 1982 à 1992.
- **À inscrire** : Nord et Sud de 1941 à 1968 ; les quatre fractions et leurs communes rurales
  dès le 14 mars 1982.
- **Tracé** : `27229-1` (Nord / reste), 1870 → 2013 ; `-2` (Ouest / Est), `-3` (Sud / Est), `-4`
  (Sud / Ouest), 1982-03-14 → 2013 ; ancres Nord POINT(563431 6883277), Sud
  POINT(565375 6880291), Est POINT(566113 6882399), Ouest POINT(563499 6880383).
---

## Angers (49007)

### 57. Angers : Nord-Est absent de 1968 à 1973, et 1941-1968

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : 1941-1964 et 1964-1973 (4901-4903) en base, avec lignes et ancres.

- **Sources** : Gaudillère, Angers 1801-1964 (extrait donné par Adrien le 3 octobre 2026).
- **Base** : `804#4901` à `#4903` (Nord-Est, Nord-Ouest, Sud-Est) de 1870 à 1941 ; de 1968 à
  1973, Nord-Ouest et Sud-Est seulement ; rien de 1941 à 1968.
- **À inscrire** : les trois fractions de 1941 à 1964 (mêmes limites selon le texte), et le
  régime de 1964-1973.
- **Tracé** : `49007-1` (la Maine, prolongée par la Mayenne) et `49007-2` (C-D), 1801-1964 ;
  ancres datées sur la même période. Attribution Nord-Est / Sud-Est et île Saint-Aubin à
  confirmer.
---

## Toulouse (31555)

### 67. Toulouse : Centre et Ouest absents de 1968 à 1973, et 1941-1968

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Centre et Ouest de 1968 à 1973. Reste : 1941-1968.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Toulouse 1801-1973 (extrait donné par Adrien le 3 octobre 2026) ;
  chronologie : Toulouse-1 à 15 créés le 16 août 1973.
- **Base** : `37818#3133` Centre, `#3134` Nord, `#3135` Ouest, `#3136` Sud de 1870 à 1941 ; de 1968
  au 23 septembre 1973, Nord et Sud seulement ; rien de 1941 à 1968 ni avant 1870.
- **À inscrire** : les quatre fractions de 1941 à 1968 ; Centre et Ouest de 1968 à 1973.
- **Tracé** : `31555-1` (E-F, la Garonne par le bras ouest, îles au Sud), `-2` (A-B), `-3` (C-D),
  1801 → 1973-09-23 ; ancres datées Ouest POINT(571000 6278000), Nord POINT(572500 6283000),
  Centre POINT(576500 6282000), Sud POINT(575000 6275000). Avant 1806 la cible est autre
  (11 125 ha), non éprouvée.

### 128. Toulouse : quinze cantons de 1973 à 1998, sans fraction en base

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : les quinze fractions du 1973-09-23 au 1998-03-15 ; Ramonville (IX), Portet (XI), Cugnaux, Tournefeuille (XII), Saint-Loup (XV) ; Beauzelle, Blagnac, Colomiers, Cornebarrieu, Mondonville passent de 3151 (Blagnac, canton de 1997) à 3148 (Toulouse-XIII) ; Mondonville dans Toulouse-Ouest de 1955 à 1973 ; noms Toulouse-I à XV de 1973 à 1999. Reste : Portet, Cugnaux et Tournefeuille sans canton du 1998-03-15 au 1998-04-01 (leur canton de 1998 commence au COG) ; les onze fractions nées en 1973 n'ont pas de circonscription avant 1986 (le découpage de 1958 suit les quatre cantons de 1958, comme pour Nice).
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret n° 73-815 du 16 août 1973, JO du 17 août 1973
  (`jorf_txt/JORF_19730817_190_col.txt`, l. 1620-1800), qui décrit chacun des quinze cantons avec
  tous ses voisins ; décret du 26 février 1997 (`JORF_19970227_49`), communes rurales seules.
- **Base** : aucune fraction de 31555 entre le 23 septembre 1973 et le 15 mars 1998 ; du
  15 mars 1998 au 1er janvier 1999, `#3133` à `#3136` portent encore les noms Centre, Nord, Ouest,
  Sud au lieu de Toulouse-I à IV.
- **À inscrire** : les quinze fractions (`#3133`-`#3136`, `#3140`-`#3150` = Toulouse-I à XV) du
  23 septembre 1973 au 15 mars 1998, et les communes rurales de 1973 (VIII : Balma, Beaupuy,
  Drémil-Lafage, Flourens, Mondouzil, Mons, Montrabé, Pin-Balma, Quint ; IX : Ramonville ; XI :
  Portet ; XII : Cugnaux, Tournefeuille ; XIII : Beauzelle, Blagnac, Colomiers, Cornebarrieu,
  Mondonville ; XIV : Aucamville, Castelginest, Fenouillet, Fonbeauzard, Gagnac, Launaguet,
  Saint-Alban ; XV : Castelmaurou, Montberon, Pechbonnieu, Rouffiac, Saint-Geniès-Bellevue,
  Saint-Jean, Saint-Loup, L'Union) ; les noms Toulouse-I à IV dès 1973.
- **Tracé (écrit le 21 octobre 2026)** : `31555-1973-G`, `-AB`, `-CD` (lignes de Gaudillère
  reprises) et `-L1` à `-L12`, 1973-09-23 → 2013-01-01 ; ancres datées (points dans
  `cartes/sorties/decoupes/31555_toulouse/commande.sh`), qui joueront quand les appartenances 1973-1998
  seront inscrites. CONFORME au 2000-01-01 (15 morceaux) et au 1980-01-01 (`--morceaux 15`).
---

## Tours (37261)

### 63. Tours : 1941-1968, et l'ANR de 1964-1970

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : contour de 1964-1970 ; limite Est / Ouest de 1956 sans plan.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Est et Ouest (`#3725`, `#3726`) posés du 1958-04-20 (premier tour qui suit le décret du 4 août 1956, date de leurs communes rurales en base) au 1968-01-01 ; l'ANR de 1964-1970 (948 ha) n'est pas un geste ; aucune ligne 1956-1968 (plan absent).

- **Sources** : Gaudillère, Tours 1801-1956 (extrait donné par Adrien le 3 octobre 2026) ;
  chronologie : « Cr. Tours-E. et Tours-O. (division Tours-S.) », 4 août 1956.
- **Base** :
  - `37911#3721` Centre, `#3722` Nord, `#3723` Sud de 1870 à 1941 ; rien de 1941 à 1968 ; Ouest
    (`#3725`) et Est (`#3726`) n'apparaissent qu'en 1968 au lieu de 1956 ;
  - ANR de `37911` : 1 695 ha (1855-1964), puis 948 ha (1964-1970), moins qu'avant l'annexion de
    Saint-Symphorien et Sainte-Radegonde : anomalie probable ;
  - Saint-Symphorien (`34798`) n'a d'appartenance que de 1870 à 1941, Sainte-Radegonde (`31567`)
    jusqu'en 1955 ; La Ville-aux-Dames figure au canton Nord en 1900 alors qu'elle est rive
    gauche : à vérifier.
- **À inscrire** : les trois fractions de 1941 à 1956 ; Est et Ouest dès 1956 ; l'ANR de 1964-1970.
- **Tracé** : `37261-1` (C-D, bras nord de la Loire) et `37261-2` (A-B), 1801 → 1956-08-04 ; ancres
  datées Nord POINT(525600 6702750), Centre POINT(525800 6701900), Sud POINT(525500 6700000).
  Le régime de 1956-1968 (Est et Ouest issus du Sud) demande un autre texte.

### 144. Tours : régimes 1973, 1982 et 1985 ; Val-du-Cher et Nord-Ouest manquants ; 1956 sans limite

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#3727` Val-du-Cher-VI 1973-1985, `#3733` Nord-Ouest 1982-1985 ; noms numérotés du décret 73-724 (Centre-I, Est-II, Ouest-IV, Sud-V, Val-du-Cher-VI jusqu'en 1999 : 84-1227 dit encore « Tours-Centre-I » et « Tours-Sud-V ») ; 3722 « Tours-Nord-III » 1973-1982 puis « Tours-Nord-Est » 1982-1999 (82-58 nomme « Tours-Nord » sans numéro).

- **Sources** : D. 73-724 du 23 juillet 1973 (JO du 25 juillet, p. 8085,
  `jorf_txt/JORF_19730725_171_col.txt`), rectifié par D. 74-595 du 17 juin 1974 (JO du 22 juin,
  p. 6636 : noms des voisines de Nord-III seulement) ; D. 82-58 du 20 janvier 1982 (JO du
  22 janvier, p. 338) ; D. 84-1227 du 24 décembre 1984, art. 5 (JO du 30 décembre) ; décret du
  4 août 1956 (JO du 5 août 1956, p. 7380, `jorf_txt/JORF_19560805_181_col.txt`).
- **Base** :
  - 1973-09-23 → 1985-03-10 : cinq fractions (Centre `37911#3721`, Nord `#3722`, Sud `#3723`,
    Ouest `#3725`, Est `#3726`) ; Tours-Val-du-Cher-VI (`#3727`), créé par 73-724, n'apparaît
    qu'en 1985 ;
  - 1982-03-14 → 1985-03-10 : ni Tours-Nord-Ouest (`#3733`) ni Tours-Nord-Est (`#3722` reste
    « Tours-Nord », nom « Tours-Nord-Est » seulement depuis 1999) ;
  - pas de noms numérotés (Centre-I, Est-II, Nord-III, Ouest-IV, Sud-V, Val-du-Cher-VI) de 1973
    à 2015 ;
  - chronologie p. 799 (1973-07-23) : « Tours-S.O. » est une coquille, le décret dit Tours-Sud.
- **À inscrire** : `#3727` Tours-Val-du-Cher-VI de 1973-09-23 à 1985-03-10 ; `#3733`
  Tours-Nord-Ouest et le nom Tours-Nord-Est pour `#3722` de 1982-03-14 à 1985-03-10 ; les noms
  numérotés de 1973.
- **1956-1973** : le décret du 4 août 1956 sectionne Tours-Sud par QUARTIERS (Sud : Prébendes,
  Liberté, Blaise-Pascal, Beaujardin ; Ouest : La Riche-Lamartine, Rabelais + Berthenay, Joué,
  La Riche, Saint-Genouph, Savonnières, Villandry ; Est : la Fuye + Larçay, Montlouis,
  Saint-Avertin, Saint-Pierre-des-Corps, Véretz, La Ville-aux-Dames), sans limite, « vu le plan
  des lieux » : pas traçable sans le plan. Est et Ouest manquent toujours de 1956 à 1968 (n° 63).
- **Lignes** : `37261-1973-*` (6), `37261-1982-*` (7), `37261-1985-*` (10), ancres datées par
  régime, écrites le 28 octobre 2026 : Centre POINT(525800 6701900), Nord / Nord-Est
  POINT(527500 6704500), Nord-Ouest POINT(525300 6705500), Ouest POINT(524000 6700500), Sud
  POINT(525500 6700300), Est POINT(526800 6700900), Val-du-Cher POINT(526500 6698500).
  Fichiers : `cartes/sorties/decoupes/37261_tours/`.
---

## Avignon (84007)

### 47. Avignon : Est et Ouest de 1933 à 1941, et le régime de 1933

- **Trié le 23 décembre 2026 — reste, faute de source** : limite de 1933 ; les deux cantons sont en base.
- **Non inscrit par `144` (15 novembre 2026)** : limites de 1933 inconnues ; de plus l'entrée 228 dit Est/Ouest créés en 1973, ce qui contredit la chronologie (27 avril 1933).
- **Réglé le 3 décembre 2026 : rien à inscrire pour 1933.** Archives municipales d'Avignon
  (`sources/archives_municipales/avignon/`) : l'affiche des cantonales d'octobre 1934 (1K213)
  ne connaît que deux cantons, Sud (bureaux 1-7) et Nord (8-14) ; la lettre du préfet du
  15 septembre 1972 (198W2) et la délibération du 27 octobre 1972 (4PER1) parlent des « deux
  cantons de l'agglomération d'Avignon ». La création de 1933 de la chronologie n'a pas eu
  d'effet ; la base (Nord et Sud jusqu'en 1973) a raison. `84007-1` prolongée jusqu'au
  23 septembre 1973. Reste éventuellement : Nord et Sud de 1801 à 1870 (ci-dessous), à vérifier.

- **Sources** :
  - chronologie p. 821 : « Cr. Avignon-E. et Avignon-O. (division Avignon-N. et Avignon-S.) »,
    27 avril 1933 ;
  - Gaudillère : plan de 1869-1870, qui ne donne que la limite Nord / Sud.
- **Base** :
  - `2184#8402` Nord et `#8403` Sud de 1870 à 1941, sans Est ni Ouest après 1933 ;
  - Est et Ouest (`#8423`, `#8424`) n'apparaissent qu'en 1985.
- **À inscrire** :
  - de 1933 à 1941, les quatre cantons (Nord, Sud, Est, Ouest), à la place de Nord et Sud ;
  - Nord et Sud de 1801 à 1870.
- **Tracé** : `84007-1`, de 1801 au 27 avril 1933. Les limites de 1933 restent à trouver : texte
  de Gaudillère pour 1933, ou décret.
---

## Meudon (92048)

### 50. Meudon : Issy-les-Moulineaux-Ouest et Meudon de 1967 à 1998

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions de 1968 à 1998. Reste : avant 1967.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret 67-590 du 20 juillet 1967 (Hauts-de-Seine, JO du 22 juillet 1967,
  `jorf_txt/JORF_19670722_169_col.txt`, articles 29 et 30). Le décret 84-1241 du 24 décembre
  1984 ne touche pas ces cantons.
- **Base** :
  - l'atome entier `22356` au canton de Sèvres jusqu'en 1955 ;
  - rien de 1955 à 1998 ;
  - `22356#9222` Issy-les-Moulineaux-Ouest et `#9226` Meudon à partir du 15 mars 1998 (COG).
- **À inscrire** :
  - les deux fractions de 1967 (ou 1968, entrée en vigueur des départements) à 1998 ;
  - ce qui précède 1967, Seine-et-Oise : Meudon et Saint-Cloud depuis le 28 janvier 1964 ;
    Sèvres avant.
- **Tracé** : `92048-1`, de 1967 à 2013.
---

## Bourgoin-Jallieu (38053)

### 60. Bourgoin-Jallieu : décret 85-92, à inscrire dès 1985

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la ville dans 3804 de 1973 à 1985, les deux fractions de 1985 à 1998, le nom Bourgoin-Jallieu-Sud. Reste : le canton de L'Isle-d'Abeau et Saint-Alban-de-Roche.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret n° 85-92 du 24 janvier 1985, art. 4 et 5 (JO du 25 janvier 1985 ;
  `jorf_txt/JORF_19850125_21_col.txt`, lignes 1871-1889) ; Gaudillère l'abrège.
- **Base** :
  - `5316` entier au canton de Bourgoin (3804) jusqu'au 23 septembre 1973, puis rien jusqu'au
    15 mars 1998 ;
  - `5316#3804` (Bourgoin, puis Bourgoin-Jallieu-Sud en 1999) et `#3853` (Bourgoin-Jallieu-Nord)
    de 1998 à 2013 ;
  - le canton de L'Isle-d'Abeau (3858), créé par l'art. 5, ne commence qu'en 1998 ;
    L'Isle-d'Abeau (`17485`) et Saint-Alban-de-Roche (`30272`) sans canton de 1973 à 1998.
- **À inscrire** : le canton de Bourgoin maintenu de 1973 à 1985 ; les deux fractions et le
  canton de L'Isle-d'Abeau dès 1985 ; l'unité 3804 renommée Bourgoin-Jallieu-Sud dès 1985 ; le
  transfert de Saint-Alban-de-Roche (`cantons/transferts_legifrance.csv`, 26 février 1997).
- **Tracé** : `38053-1`, 1985-03-10 → 2013 ; ancres Nord POINT(877806 6503945) et Sud
  POINT(876138 6501408).
---

## Fontaine (38169)

### 59. Fontaine : décret 85-92, à inscrire dès 1985

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la ville, Seyssinet-Pariset, Seyssins, Engins et Saint-Nizier dans 3832 de 1973 à 1985 ; les deux fractions, Seyssinet et Seyssins (3856) de 1985 à 1998 ; les noms. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret n° 85-92 du 24 janvier 1985 (JO du 25 janvier 1985, p. 1045 ;
  `jorf_txt/JORF_19850125_21_col.txt`, lignes 1663-1665 et 1727-1740) ; Gaudillère l'abrège.
- **Base** :
  - `14156` au canton de Sassenage (3832) jusqu'au 23 septembre 1973, puis aucun canton
    jusqu'au 15 mars 1998 ; même trou pour Seyssinet-Pariset, Seyssins, Engins et
    Saint-Nizier-du-Moucherotte, qu'aucun texte de 1973 ne concerne ;
  - fractions `14156#3832` (Fontaine-Sassenage) et `#3856` (Fontaine-Seyssinet) de 1998 à 2013 ;
  - l'unité 3832 n'a pas de version entre 1941 et 1999.
- **À inscrire** :
  - le canton de Sassenage maintenu de 1973 à 1985 pour ces communes ;
  - à partir de 1985 : les deux fractions de Fontaine ; Seyssinet-Pariset et Seyssins dans
    Fontaine-Seyssinet ; Noyarey, Sassenage et Veurey-Voroize dans Fontaine-Sassenage ; Engins et
    Saint-Nizier dans Villard-de-Lans.
- **Tracé** : `38169-1`, 1985-03-10 → 2013 ; ancres Nord POINT(911200 6459000) et Sud
  POINT(911200 6457800). La recette juge la ville au 15 mars 1998 tant que le trou reste.
---

## Gentilly (94037)

### 51. Gentilly : entière à Arcueil de 1976 à 1985, coupée de 1985 à 1994

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Gentilly et Arcueil dans 9434 de 1976 à 1985 (Arcueil jusqu'en 1994), les deux fractions de 1985 à 1994. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - décret de janvier 1976 (JO du 29 janvier 1976, `jorf_txt/JORF_19760129_24_col.txt`,
    art. 3) : « Les communes d'Arcueil et de Gentilly forment un nouveau canton » ;
  - décret 84-1242 du 24 décembre 1984 (JO du 30 décembre 1984) : Gentilly coupée entre Arcueil
    (ouest) et Le Kremlin-Bicêtre (est).
- **Base** :
  - l'atome entier `15323` au Kremlin-Bicêtre jusqu'au 7 mars 1976, puis rien ;
  - `15323#9434` Arcueil et `#9416` Kremlin-Bicêtre à partir du 20 mars 1994 (COG).
- **À inscrire** :
  - l'atome entier à Arcueil de 1976 au 24 décembre 1984 ;
  - les deux fractions de 1984-1985 à 1994.
- **Tracé** : `94037-1`, de 1984 à 2013.
---

## Chartres (28085)

### 69. Chartres : 1941-1968, et le régime de 1973-1998

- **Trié le 23 décembre 2026 — clos** : complet depuis `§ 231`.
- **Complété le 22 décembre 2026** : Chartres-Nord-Ouest 1973-1982 (vers 2830) et ses sept communes, `villes.sql § 231`.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : `#2825`, `#2826` 1973-1998, `#2830` Mainvilliers 1982-1998, nom « Chartres-Nord-Est » pour 2807 de 1973 à 1999 ; Chartres-Nord-Ouest 1973-1982 (unité, sept communes rurales, fraction) non fait : unité à créer ou règle de nomenclature (vers 2830) à faire trancher par Adrien.

- **Sources** : Gaudillère, Chartres 1928-1940 (extrait donné par Adrien le 4 octobre 2026) ;
  décret 73-719 du 23 juillet 1973 (`jorf_txt/JORF_19730725_171_col.txt`, lignes 1314-1381), qui
  reprend la même suite des Épars à « rue Jean-Mermoz et route de Paris » et crée Chartres-
  Nord-Ouest, Nord-Est, Sud-Ouest et Sud-Est ; décret 82-27 du 15 janvier 1982
  (`jorf_txt/JORF_19820116_13_col.txt`, lignes 1131-1143), qui dédouble le Nord-Ouest en Lucé et
  Mainvilliers : la part de Chartres passe à Mainvilliers avec les mêmes limites (Fbg-St-Jean,
  impasse St-Jean, Rechèvres, voie ferrée Paris-Brest). Rien d'autre avant le décret de 2014.
- **Base** : `8537#2807` (Nord) et `#2808` (Sud) de 1870 à 1941 et de 1968 au 23 septembre 1973 ;
  rien de 1941 à 1968. Puis `#2807` (Nord-Est, sans `unit_version` entre 1941 et 1999 : affiché
  « Chartres-Nord »), `#2825` (Sud-Est), `#2826` (Sud-Ouest) et `#2830` (Mainvilliers) du
  1998-03-15 au 2013 seulement : rien pour la ville du 1973-09-23 au 1998-03-15, alors que les
  communes rurales sont dans 2807, 2825, 2826 dès 1973 et dans 2829 / 2830 dès 1982. L'unité
  Chartres-Nord-Ouest n'existe pas : Lucé, Mainvilliers, Amilly, Cintray, Lèves, Bailleau et
  Saint-Aubin n'ont aucun canton de 1973 à 1982. Bascule de 1982 au 03-14, le décret est au JO du
  01-16. Le décret 73-719 manque dans `cantons/communes_coupees_1973_1984.csv`.
- **À inscrire** : les deux fractions de 1941 à 1968 ; les quatre fractions du 1973-09-23 au
  1998-03-15, avec Chartres-Nord-Ouest (unité, communes rurales, fraction) jusqu'en 1982 ; le nom
  Chartres-Nord-Est pour 2807 de 1973 à 1999.
- **Tracé** : `28085-1`, 1870 → 1973-09-23 ; ancres datées Nord POINT(590688 6818227) et Sud
  POINT(589846 6816676). `28085-2` (NO/SO, NE/SO, NE/SE), `28085-3` (NO/NE) et `28085-4` (SO/SE),
  1973-09-23 → 2013-01-01 (21 octobre 2026) ; ancres datées `#2807` Nord-Est, `#2825` Sud-Est,
  `#2826` Sud-Ouest, `#2830` Mainvilliers, posée dès 1973 sur la part du Nord-Ouest (à redater
  au 1982 si une unité Chartres-Nord-Ouest est inscrite sous un autre code). Question ouverte :
  l'« impasse Saint-Jean », introuvable — couloir le long de la voie ferrée retenu, autres lectures
  de 0,7 à 10,9 ha ; le plan annexé au décret trancherait.
---

## Douai (59178)

### 53. Douai : Douai-Ouest absent de la ville de 1968 à 1982, et 1941-1968

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `12105#5923` dans 5923 de 1968 au 1982-03-14 ; la fraction existait, rangée sous Dunkerque-Est (`12105#5925`, retirée). Reste : 1941-1968.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - Gaudillère, découpage de 1922 (extrait donné par Adrien le 3 octobre 2026) : la Scarpe, et
    C-D de la place de Polincove à la rue de Sin-le-Noble ;
  - chronologie p. 809 : « Fix. limites Douai-E. et Douai-S. », 27 décembre 1922. La base n'a pas
    de Douai-Est : il s'agit sans doute de Douai-Ouest.
- **Base** :
  - `12105#5922` Nord, `#5923` Ouest, `#5924` Sud de 1870 à 1941 ;
  - Nord et Sud seulement de 1968 à 1982 ;
  - rien de 1941 à 1968.
- **À inscrire** :
  - Douai-Ouest de 1968 à 1982, sauf si la ville a quitté ce canton. La découpe de 1922 lui donne
    826 ha au nord-ouest de la Scarpe, qui sont perdus au tirage de 1968-1982 ;
  - les trois fractions de 1941 à 1968.
- **Tracé** : `59178-1` (la Scarpe) et `-2` (C-D), du 27 décembre 1922 au 14 mars 1982, ancres
  datées.
---

## Marseille (13055)

### 68. Marseille : avant 1870, et la bascule de 1886

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : date de la bascule de 1886 (loi du 13 juillet ou scrutin d'août).
- **Non inscrit par `144` (15 novembre 2026)** : avant 1870 et 1886-1973 déjà en base ; la date du 13 juillet 1886 est un arbitrage (loi, ou premier tour d'août 1886) et entraînerait le redatage des lignes `13055-6`, `-9` à `-11` et des ancres, toutes au 1886-01-01.

- **Sources** : Gaudillère, Marseille 1801-1886 (extrait donné par Adrien le 3 octobre 2026) ;
  chronologie : création des 7e et 8e cantons le 13 juillet 1886.
- **Base** : `21387#1313` à `#1318` (Marseille-1 à 6) du 1er janvier 1870 au 1er janvier 1886, puis
  huit cantons, puis douze en 1901 ; rien avant 1870 ; la bascule est au 1er janvier 1886 et non
  au 13 juillet.
- **À inscrire** : les six cantons avant 1870 ; la date du 13 juillet 1886.
- **Tracé** :
  - 1801 → 1886 : `13055-1` à `-8`, autour de trois nœuds (boulevard d'Athènes, rue
    Saint-Savournin, chemin de Saint-Jean-du-Désert) ; ancres datées, une par canton ;
  - 1886 → 1901 (huit cantons) : `13055-1` à `-5`, `-7` et `-8` prolongées jusqu'en 1901 ; `-6`
    s'arrête en 1886 ; `-9` (traverse Santi … voie ferrée jusqu'à Saint-Charles, 4e / 5e), `-10`
    (Libération, Blancarde … avenue d'Haïti, 5e / 6e), `-11` (avenue de Toulon, Jarret, Huveaune
    vers l'AMONT, 6e / 7e) ; ancres datées 1886-1901, renumérotées (`#1313` sur l'ancien 3e,
    `#1315` sur l'ancien 1er, `#1320` sur l'ancien 6e). Variante prête si l'Huveaune se suit vers
    l'aval : `scratchpad/ma86/N3m.wkt`, table `public.ma86_l` (id N3m), ancre du 7e
    POINT(893000 6245000).
  - 1901 → 1973 (douze cantons) : les dix lignes précédentes prolongées jusqu'au 23 septembre
    1973 ; `-12` (place de la Joliette, rue de la République, 3e / 4e), `-13` (rue Bénédit …
    rue de l'Aiguillette, 6e / 7e), `-14` (Sakakini, Saint-Pierre, Auguste-Blanqui, 8e / 9e),
    `-15` (rue Paradis, boulevard Périer, rue du Commandant-Rolland, 10e / 11e) ; ancres datées
    1901-1973. Numéros 6/7, 8/9 et 10/11 déduits de l'ordre des cantons du décret 73-812, à
    confirmer sur le plan.
  - Les îles (397 ha) vont au canton de la côte la plus proche (Frioul et If au 11e en 1901 ;
    le décret de 1973 les donne à son canton III).
- **Base, 1901-1973** : les douze fractions `21387#1313` à `#1324` n'ont de canton que de 1901
  à 1941 ; rien de 1941 à 1973. À inscrire.
- **Source pour la suite** : décret 73-812 du 16 août 1973, vingt cantons, dans
  `cantons/communes_coupees_1973_1984.csv`.

### 68 bis. Marseille 1973-2013 : les cantons des décrets 73-812, 82-119 et 2003-156

- **Inscrit par `sql/194` et `sql/195` (13 décembre 2026)**, sur la demande d'Adrien (« 1973-2012 ») :
  - `194` : vingt unités provisoires `C13-Marseille-I` à `-XX` et leurs fractions `21387#73-*`,
    1973-09-23 – 1982-03-14 ; Allauch (27027) et Plan-de-Cuques (447) passent de `1324`
    (Marseille-12, mort en 1973) à `1335` sur 1973-1992, et `1335` est nommé Allauch dès 1973
    (décret 73-812, art. 1er : « canton d'Allauch comprenant les communes d'Allauch et de
    Plan-de-Cuques ») ;
  - `195` : 1982-03-14 – 2004-03-21, les dix-huit unités qui passent 1982 gardent leur fraction ;
    `C13-Marseille-XIV-A`, `-XIV-B`, `-XX-A`, `-XX-B` et `21387#82-*` créées ; `1399` (cantons
    réunis, seize arrondissements) ne commence plus qu'au 2004-03-21.
- **Inscrit par `sql/196` (13 décembre 2026)**, sur le texte du décret n° 2003-156 du 27 février
  2003 (JO du 28 février, JORFTEXT000000418871) transmis par Adrien (copie :
  `cartes/sorties/decoupes/13055_marseille/cantons/decret_2003_156.txt`) : vingt-cinq unités provisoires
  `C13-Marseille-<nom>` (Belsunce, Notre-Dame-du-Mont, …, Vauban) et leurs fractions
  `21387#04-<code>`, où `<code>` est le numéro INSEE du canton dans le département (13 =
  Belsunce, 57 = Notre-Dame-Limite : populations légales 2011, `dep13`), 2004-03-21 – 2013-01-01 ;
  `1399` et ses seize rattachements d'arrondissement sont retirés (gardés dans `p196_trace`).
- **Lignes** : `13055-73-*` (22), `13055-82-*` (29) et `13055-04-*` (57 : les 33 limites
  d'arrondissement IRIS, que le décret de 2003 prend pour limites puisqu'il définit chaque canton
  par arrondissement, et 24 lignes de partage) dans `coupes_ville.csv`, ancres datées. Sources et
  scripts : `cartes/sorties/decoupes/13055_marseille/cantons/` (`t73.py`, `t82.py`, `t04.py`, notes).
- **Contrôle de 2004 par la population** (populations légales 2011 par canton, INSEE, contre la
  population IRIS 2012 répartie au prorata des logements BD TOPO) : vingt-quatre cantons sur vingt-cinq à ±6 %,
  dont quinze à ±2 %. Il a fait retrouver la « traverse Fonvert » (traverse Fontvert de la BD
  TOPO), qui rendait 1 450 habitants à Saint-Just. Reste **Mazargues / Sainte-Marguerite** :
  35 679 et 38 344 habitants au tracé pour 38 526 et 36 250. L'IRIS Sévigné-Trioulet (2 887
  habitants, au nord-ouest de l'avenue de l'Aviateur-Le-Brix) comblerait l'écart à lui seul, mais
  à la lettre il est au nord de la ligne, qui part de la limite 8|9 par l'avenue Le-Brix : **à
  trancher par Adrien** (plan du décret, ou la rue Marie-de-Coulanges, introuvable).
- **Reste à inscrire** :
  - les codes officiels des cantons dans `unit.code` (les unités `C13-Marseille-*` sont
    provisoires ; `1313` est déjà Marseille-1 de 1815, d'où le code dans le nom de la fraction) ;
  - le plan annexé au décret de 2003, s'il existe, trancherait la jonction des Micocouliers au
    Petit-Fontainieu (14e), la traverse Fonvert, la rue de la Largarde, la traverse Ratonneau, la
    rue de Charleroi, la rue Marie-de-Coulanges et le chemin de la Rose-à-la-Grave, introuvables ;
  - le plan des lieux du décret de 1973 (préfecture) trancherait la Ménière, l'avenue du Rove,
    l'avenue Auguste-Godon, la traverse de Chaudelle et le vallon de la Michèle, introuvables.
---

## Metz (57463)

### 54. Metz : 1941-1973, et les fractions de 1968-1973 sous l'atome de Plantières-Queuleu

- **Trié le 23 décembre 2026 — clos** : cantons sans trou de 1941 à 2013 ; le changement d'atome en 1968 est sans effet sur la carte.
- **Non inscrit par `144` (15 novembre 2026)** : 1941-1968 déjà en base sur 22347 ; les fractions de 1968 à 2013 sont sur l'atome 11767 (Plantières-Queuleu) : question de structure, pas un geste.

- **Sources** : Gaudillère (extrait donné par Adrien le 3 octobre 2026, sans date) ; chronologie
  p. 807-808 (Metz-Campagne divisé en 1967, Metz-4 en 1982).
- **Base** :
  - `22347#5717` à `#5719` (Metz-1, -2, -3) en 1870-1871 et 1919-1941 ;
  - de 1968 à 1973, des fractions `11767#5717` à `#5719` (fraction_cog) rattachées à l'atome
    11767 (Plantières-Queuleu, commune absorbée en 1907) et non à 22347 ;
  - rien de 1941 à 1968.
- **À inscrire** :
  - les fractions de Metz-1 à 3 de 1941 à 1973, sur l'atome 22347 ;
  - vérifier pourquoi les fractions de 1968-1973 sont posées sur 11767.
- **Tracé** : `57463-1` (bras mort, 1801-1941), `-2` (C-D jusqu'à la limite de 1870, 1801-1910),
  `-3` (C-D prolongé par la Seille, 1910-1941). Après 1961, la commune s'agrandit de Borny,
  Magny, Vallières… : lignes à reprendre.
---

## Nancy (54395)

### 55. Nancy : Nancy-Est absent de 1968 à 1973, et 1941-1968

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `24537#5419` de 1968 à 1973. Reste : 1941-1968.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Nancy 1801-1879 (extrait donné par Adrien le 3 octobre 2026).
- **Base** :
  - `24537#9916` à `#9918` (Est, Nord, Ouest, département de la Meurthe) en 1870-1871, puis
    `24537#5419` à `#5421` de 1871 à 1879 ; le Sud (`#5422`) à partir de 1879 ;
  - rien de 1941 à 1968 ;
  - de 1968 à 1973, Nord, Ouest et Sud seulement : Nancy-Est (`#5419`) manque.
- **À inscrire** : les fractions de 1941 à 1968, et Nancy-Est de 1968 à 1973.
- **Tracé** : `54395-1` (A-B) et `54395-2` (C-D), 1801-1973 ; `54395-3` et `-4` (limites est des
  deux tronçons du canton Sud), 1879-1973. Ancres datées : celles de `#99xx` jusqu'au 1er janvier
  1871, celles de `#54xx` ensuite ; le Sud a deux ancres. De 1968 à 1973, le morceau de l'Est
  (367 ha) n'est pas tiré, faute de fraction.
---

## Reims (51454)

### 56. Reims : 1941-1968 et 1973-1985

- **Trié le 23 décembre 2026 — clos** : huit cantons dès 1973, neuf en 1982, dix en 1985 (`§ 224`).
- **Non inscrit par `144` (15 novembre 2026)** : 1941-1968 déjà en base ; 1973-1985 : régime du décret 73-665 (huit cantons au moins) sans lignes ni correspondance ; la base y prolonge les quatre fractions de 1889.

- **Sources** : Gaudillère, Reims 1889-1973 (extrait donné par Adrien le 3 octobre 2026).
- **Base** : `28831#5119` à `#5122` (Reims-1 à 4) de 1889 à 1941 et de 1968 au 23 septembre 1973 ;
  rien de 1941 à 1968 ni de 1973 à 1985 ; trois fractions seulement de 1870 à 1889.
- **À inscrire** : les fractions de 1941 à 1968 (mêmes limites selon le texte), et le régime de
  1973-1985.
- **Tracé** : `51454-1` (A-B), `-2` (C-D), `-3` (E-F), 1889-1973 ; ancres datées sur la même
  période. Numéros attribués par les communes rurales (1 sud-ouest, 2 nord-est, 3 sud-est,
  4 nord-ouest), **confirmés** le 2 décembre 2026 par les plans des AM de Reims (1Fi111, 1Fi170, 1Fi249). À partir de 1970, La Neuvillette entre dans le morceau de Reims-4.
- **C-D retracée le 2 décembre 2026** : par la ligne de Rethel et non celle de Laon (1Fi170, 1888 ; 1Fi249, avant 1970) ; 31,6 ha de Reims-2 à Reims-4.
  Les limites de 1815-1889 (trois cantons) **tracées le 2 décembre 2026** sur l'atlas cantonal de 1877 (AM Reims 1Fi161, 1/50 000) :
  `51454-1815-ns` (rue Pierre-Maître, rue Ernest-Renan, place de la République, centre de la ligne A-B de 1889, avenue Henri-Farman, route nationale 44)
  et `51454-1815-ef` (la ligne E-F de 1889 reprise) ; source `main`, la carte ne vaut que pour 1877.
---

## Nantes (44109)

### 58. Nantes : 1941-1973, et les fractions de 1968-1973 sous l'atome de Doulon

- **Trié le 23 décembre 2026 — clos** : tranché pour 24557 (`§ 219`), sans trou.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Nantes-I, VIII, IX, X (`12140#4420`, `#4448`, `#4449`, `#4450`) de 1973 à 1985, sur l'atome 12140 comme leurs sœurs et leurs ancres ; le choix 12140 / 24557 reste à trancher (voir surprises : double compte 1968-1973). **Tranché pour 24557 par Adrien le 20 décembre 2026** : `sql/villes.sql § 219` retire les rattachements de `12140#4421` à `#4426` sur [1968-01-01, 1973-09-23) ; après 1973, rien ne change (fractions et ancres sur 12140).

- **Sources** : Gaudillère, Nantes 1801-1908 (extrait donné par Adrien le 3 octobre 2026) ;
  chronologie p. 802 (Nantes-7 créé le 3 avril 1908 par division de Nantes-6).
- **Base** :
  - `24557#4420` à `#4425` (Nantes-1 à 6) de 1870 à 1908, plus `#4426` (Nantes-7) de 1908 à 1941 ;
  - Chantenay (`8104`, canton Nantes-6) et Doulon (`12140`, canton de Carquefou) à part
    jusqu'en 1908 ;
  - de 1968 à 1973, des fractions `12140#4421` à `#4426` (fraction_cog) rattachées à l'atome de
    Doulon et non à 24557 ; Nantes-1 absent ; rien de 1941 à 1968.
- **À inscrire** : les fractions de 1941 à 1973 sur l'atome 24557 ; vérifier pourquoi celles de
  1968-1973 sont posées sur 12140.
- **Tracé** : `44109-1` à `-3` (A-B, B-C ouest, B-C est), 1801-1973 ; `-4` (E-F) et `-5` (G-H),
  1801-1908 ; `-6` (E-F depuis le nouveau bord ouest), `-7` (G-H, de la limite du 7e canton au nouveau bord
  est : la pointe ouest de la commune est au 7e d'après le plan) et
  `-8` (limite du 7e canton, presque l'ancienne limite de Chantenay), 1908-1973. Ancres datées
  d'après le plan de Gaudillère (1908-1973) : 1er nord-ouest, 2e nord-est (avec Doulon), 3e
  vieille ville, 4e sud, 5e entre B-C et E-F, 6e entre E-F et la Loire, 7e ancien Chantenay.
  Avant 1870 la base n'a pas d'appartenance pour Chantenay et Doulon : la cible les englobe
  (6 564 ha) et le tirage de 1850 est faux ; à corriger avec les appartenances d'avant 1870.
- **Régimes de 1973 et 1985** (posés le 4 novembre 2026) : décret 73-725 du 23 juillet 1973 (JO du
  25 juillet, `jorf_txt/JORF_19730725_171_col.txt` l. 2283-2440), dix cantons I à X ; décret 85-130
  du 29 janvier 1985 (JO du 30 janvier, `JORF_19850130_25_col.txt` l. 2595-2615), Nantes-XI et le
  Cens entre VI et VII. Lignes `44109-1973-L01` à `-L18` (1973-09-23 → 1985-03-10) et
  `44109-1985-L01` … `-L21` (19 lignes, 1985-03-10 → 2013-01-01).
  - **Base de 1973 à 1985** : seulement `12140#4421` à `#4426` (Nantes-2 à 7). Nantes-I
    (`#4420`), VIII (`#4448`), IX (`#4449`), X (`#4450`) absents : 2 908 ha non tirés au
    1980-01-01. Ancres datées déjà posées pour eux : I POINT(354931 6690693), VIII
    POINT(358117 6694814), IX POINT(359250 6691599), X POINT(357158 6686652).
  - **Atome** : les ancres de 1973 et 1985 sont posées sur `12140#…`, l'atome de Doulon, faute de
    fractions sur 24557 ; à reprendre si les fractions passent sur 24557 (voir ci-dessus).
  - **« Nouvelles limites de la commune de Nantes avec celles de Saint-Herblain »** (V et VI,
    1973) : l'ANR de 24557 n'a qu'un état de 1908 à 2020 ; un échange de territoire vers 1970
    reste à vérifier.
---

## Le Puy-en-Velay (43157)

### 61. Le Puy : les cinq cantons de 1973, et 1941-1968

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#4331`, `#4332`, `#4333` de 1973 à 1985 ; Espaly et Ceyssac de 4319 à 4332, Vals de 4320 à 4333 (décret du 2 août 1973, relu) ; nom « Le Puy-Nord » pour 4319 de 1973 à 1999.

- **Sources** : décret du 2 août 1973 (JO du 4 août 1973 ; `jorf_txt/JORF_19730804_180_col.txt`,
  lignes 2710-2835), qui remplace les deux cantons par cinq et redonne la suite de voies de
  Gaudillère ; chronologie : « Fix. limites Le Puy-N.O. et Le Puy-S.E. », 16 mars 1802.
- **Base** :
  - `28294#4319` (Nord-Ouest) et `#4320` (Sud-Est) de 1870 à 1941 et de 1968 au 23 septembre
    1973 ; rien de 1941 à 1968 ;
  - du 23 septembre 1973 au 10 mars 1985, `#4319` et `#4320` seuls (sous leurs noms de 1802) ;
    `#4331` Est, `#4332` Ouest, `#4333` Sud-Ouest ne commencent qu'en 1985 ; `#4319` s'appelle
    encore « Le Puy-Nord-Ouest » de 1985 à 1999 alors que c'est Le Puy-Nord depuis 1973.
    Au 1980-01-01 le tirage ne donne que Nord (27,7 ha) et Sud-Est (1 134,9 ha) : 519,4 ha
    (Est, Ouest, Sud-Ouest) sans fraction.
- **À inscrire** : les deux fractions de 1941 à 1968 ; les cinq cantons dès 1973.
- **Tracé** : `43157-1`, 1802-03-16 → 1973-09-23 ; ancres datées Nord-Ouest POINT(769890 6438900)
  et Sud-Est POINT(769545 6438450). Régime de 1973 posé le 3 novembre 2026, 1973-09-23 →
  2013-01-01 : `43157-1973-spine` (même WKT que `-1`), `-nord-ouest`, `-est-sudest`,
  `-sudest-sudouest` ; ancres datées Nord `#4319` POINT(770060 6439016), Ouest `#4332`
  POINT(769174 6439220), Est `#4331` POINT(770656 6439290), Sud-Est `#4320` POINT(771411 6436558),
  Sud-Ouest `#4333` POINT(769155 6435712) et POINT(769255 6438271). Elles joueront dès 1973 quand
  les trois fractions y seront inscrites.
---

## Saint-Étienne (42218)

### 62. Saint-Étienne : avant 1870, 1941-1968, et le double compte de 1969-1973

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : contour de 1969-1973 ; avant 1860, fractions sans ancre.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : les quatre cantons ramenés au 9 mai 1860 (au lieu du 1863-01-01) pour les six atomes de `C42-…-Est/-Ouest` (borne + pose + noms + nomborne) ; non : l'ANR de 1969-1973 (géométrie), et la recette avant 1860 (quatre fractions dans deux cantons, aucune ancre : demande l'atome entier ou deux fractions).

- **Sources** : Gaudillère (extraits donnés par Adrien le 3 octobre 2026) ; chronologie : limite
  Est / Ouest fixée le 19 août 1831, quatre cantons créés le 9 mai 1860 par division des deux
  anciens, décret du 13 juillet 1973.
- **Base** :
  - `31635#4219` Nord-Est, `#4220` Sud-Est, `#4221` Nord-Ouest, `#4222` Sud-Ouest de 1870 à 1941
    et de 1968 au 23 septembre 1973 ; rien avant 1870 ni de 1941 à 1968 ;
  - de 1969 à 1973, l'ANR de `31635` contient déjà Saint-Victor-sur-Loire, Terrenoire puis
    Rochetaillée, dont les atomes (34944, 37261, 29398) gardent géométrie et canton jusqu'au
    23 septembre 1973 : double compte. L'ANR les fait entrer au 1er janvier 1969, `insee_mvt`
    donne le 18 octobre 1969 (Saint-Victor) et le 1er janvier 1970 (Terrenoire).
- **À inscrire** : les unités Est / Ouest d'avant 1860 et les quatre cantons de 1860 à 1870 ; les
  fractions de 1941 à 1968 ; corriger l'ANR de 1969-1973.
- **Tracé** : `42218-1` (A-B, 1857 → 1973), `-2` (C-D, 1860-05-09 → 1973), `-3` (ancienne limite
  de Terrenoire) et `-4` (contour de Saint-Victor), 1969 → 1973, `-5` (ancienne limite de
  Rochetaillée), 1973. Les trois morceaux annexés restent sans ancre et ne sont pas tirés.
  Points pour Est / Ouest avant 1860 : POINT(810107 6482682) et POINT(808013 6481980).

### 158. Saint-Étienne de 1973 à 1985 : encore quatre fractions, et des noms de 1860 jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#4235` à `#4239` de 1973 à 1985 ; Saint-Jean-Bonnefonds (4219→4220), Saint-Priest (4228→4220), Saint-Genest-Lerpt (4221→4222), Roche-la-Molière (4204→4222) ; Villars posé à 4221 ; noms Nord-Est-I/II, Nord-Ouest-I/II de 1973 à 1999 (décret 73-662, relu).

- **Sources** : décret n° 73-662 du 13 juillet 1973, art. 1er (JO du 17 juillet 1973, p. 7708-7709,
  `jorf_txt/JORF_19730717_164_col.txt` ; `cantons/communes_coupees_1973_1984.csv`, lignes 48-56) :
  les quatre cantons sont divisés en neuf, Nord-Est-I et II, Nord-Ouest-I et II, Sud-Est-I à III,
  Sud-Ouest-I et II. Composition rurale : Nord-Est-II = Saint-Jean-Bonnefonds et
  Saint-Priest-en-Jarez ; Nord-Ouest-I = Villars ; Nord-Ouest-II = Saint-Genest-Lerpt,
  Roche-la-Molière et l'ancienne commune de Saint-Victor-sur-Loire ; Sud-Est-I = l'ancienne commune
  de Rochetaillée ; Nord-Est-I = l'ancienne Terrenoire. Aucun texte ne retouche la ville avant 2015.
  Populations légales 2011 par fraction : INSEE 2119747, `cartes/sorties/decoupes/42187_roanne/dep42.pdf`.
- **Base** :
  - du 1973-09-23 au 1985-03-10, seulement `31635#4219` à `#4222`, sous leurs noms de 1860
    (Nord-Est, Sud-Est, Nord-Ouest, Sud-Ouest) ; 4219 porte Saint-Jean-Bonnefonds (Nord-Est-II
    d'après le décret) et 4221 Saint-Genest-Lerpt (Nord-Ouest-II). Les cinq autres fractions
    (`#4235` à `#4239`) ne commencent qu'au 1985-03-10 ;
  - du 1985-03-10 au 1999-01-01, les noms ne suivent pas les unités : 4220 s'appelle « Sud-Est »
    mais porte Saint-Jean-Bonnefonds et Saint-Priest (Nord-Est-II) ; 4222 « Sud-Ouest » porte
    Roche-la-Molière et Saint-Genest-Lerpt (Nord-Ouest-II) ; 4219 « Nord-Est » (Nord-Est-I) et 4221
    « Nord-Ouest » (Villars, Nord-Ouest-I). De 1999 à 2013, 4220 s'appelle « Nord-Est-2 », 4221 et
    4222 « Nord-Ouest » et « Sud-Ouest » ;
  - les codes INSEE de 2011 confirment la correspondance (19 = NE-1, 20 = NE-2, 21 = NO-1,
    22 = NO-2, 35 à 37 = SE-1 à 3, 38 et 39 = SO-1 et 2).
- **À inscrire** : les neuf fractions dès le 1973-09-23, avec les communes rurales du décret ; les
  noms Nord-Est-I (4219), Nord-Est-II (4220), Nord-Ouest-I (4221), Nord-Ouest-II (4222) dès 1973.
- **Déjà écrit** (3 novembre 2026) : neuf lignes `42218-1973-*` du 1973-09-23 au 2013-01-01, ancres
  datées : 4219 `POINT(812761 6482342)`, 4220 `POINT(809800 6485000)`, 4221 `POINT(807600 6485500)`,
  4222 `POINT(807000 6483500)` et `POINT(799941 6483003)` (Saint-Victor), 4235 `POINT(814269 6479050)`,
  4236 `POINT(810000 6481500)`, 4237 `POINT(809800 6482600)`, 4238 `POINT(807000 6482000)`,
  4239 `POINT(808000 6480500)`. De 1973 à 1985, `carte_coupe_ville` tire les quatre fractions de la
  base sur les morceaux de NE-I, NE-II, NO-I et NO-II (4222 avec Saint-Victor), et les cinq morceaux
  du sud restent vides. Fichiers : `cartes/sorties/decoupes/42218_saint-etienne/`.
- **Constaté en passant** : la recette de `98` juge la ville au 1857-01-01, où la base a quatre
  fractions sous `C42-Saint-Étienne-Est` et `-Ouest` (1815-1863) mais aucune ancre (les ancres de
  42218-1 et -2 commencent en 1860) : « LIGNE QUI NE FERME PAS », 0 morceau. Antérieur au 3 novembre.
---

## Rennes (35238)

### 64. Rennes : communes rurales de 1870-1941 rangées sous le mauvais code

- **Complété le 22 décembre 2026** : Rennes V à X de 1973 à 1992, `villes.sql § 231`.
- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les communes rurales de 1815-1941 remises sous le bon canton (30 lignes : 3530 → 3531 → 3532 → 3530) ; `28930#3529` de 1968 à 1973. Reste : 1941-1968.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Rennes 1801-1973 (extrait donné par Adrien le 3 octobre 2026, titré
  « Reims » par erreur) ; chronologie : Rennes-I à X créés le 23 juillet 1973.
- **Base** :
  - `28930#3529` (Nord-Est), `#3530` (Nord-Ouest), `#3531` (Sud-Est), `#3532` (Sud-Ouest) de 1870
    à 1941 ; `#3530` à `#3532` seulement de 1968 à 1973 ; `#3529` sans appartenance de 1941 à 1992 ;
  - de 1870 à 1941 les communes rurales sont décalées par rapport aux noms : Cesson, Chantepie,
    Acigné, Vern sous 3530 (Nord-Ouest) ; Saint-Jacques, Vezin, Bruz, Noyal sous 3531 (Sud-Est) ;
    Pacé, Parthenay sous 3532 (Sud-Ouest). De 1954 à 1973 elles suivent bien les noms.
- **À inscrire** : pour 1870-1941, Cesson, Chantepie, Acigné, Vern → 3531 ; Saint-Jacques, Vezin,
  Bruz, Noyal → 3532 ; Pacé, Parthenay → 3530 ; les fractions de 1941 à 1968 et `#3529` jusqu'en
  1973.
- **Tracé** : `35238-1` (A-B) et `-2` (C-D, la Vilaine), 1801 → 1973-09-23 ; ancres datées posées
  par les noms des cantons, que le plan de Gaudillère confirme. Le lobe sud, que la rue de Nantes
  retraverse, est tout au Sud-Est sur le plan : pas de ligne dessus.
- **Constats du 24 octobre 2026 (tracé de 1973 et 1982)** :
  - sources : décret 73-723 (`jorf_txt/JORF_19730725_171_col.txt` l. 2041-2163), décret 82-80
    (`JORF_19820126_21` l. 727-791 : VIII-1 rural, VIII-2 urbain, VII coupé par bd Oscar-Leroux,
    bd Léon-Grimault, rue de Vern), décret du 16 janvier 1985 (`JORF_19850118_15_col.txt`
    l. 1792-1804 : noms seuls), décret 91-214 (Cesson-Sévigné et Betton, communes rurales seules) ;
  - aucune fraction de Rennes entre 1973-09-23 et 1992-03-22. À inscrire : Rennes-I à X de 1973 à
    1982 (`28930#3529` I, `#3530` II, `#3531` III, `#3532` IV, `#3544` V, `#3545` VI, `#3546` VII,
    `#3551` VIII, `#3548` IX, `#3549` X — codes à valider : la base met Noyal et Châtillon sous
    3547 (Bruz) de 1973 à 1982 et il n'y a pas d'atome `28930#3547`), puis les onze fractions de
    1982 (`#3550` VII-2) à 1992 ;
  - communes rurales sous le code de leur successeur de 1991, de 1973 à 1992 : Betton, Montgermont,
    Saint-Grégoire sous 3552 (Betton) au lieu de 3532 (Rennes-IV) ; Cesson-Sévigné sous 3553 au lieu
    de 3545 (Rennes-VI). Chantepie, Saint-Jacques et Vezin sans appartenance de 1973 à 1992 ;
  - de 1992 à 1999, pas d'`unit_version` : 3529 à 3532 s'affichent sous les noms de 1815
    (Nord-Est…), en double avec 3544, 3546 et 3549 ;
  - un atome 22672 (insee 35182, sans nom) a une ANR en 1980 qui touche Rennes sur 1,5 km, sans
    appartenance : à vérifier.
- **Tracé (24 octobre 2026)** : `35238-1973-*` (17 lignes, 1973-09-23 → 1982-03-14,
  `--morceaux 10`) et `35238-1982-*` (18 lignes, 1982-03-14 → 2013-01-01) ; ancres datées dans
  `cartes/sorties/decoupes/35238_rennes/COMMANDES.sh`.
---

## Béziers (34032)

### 65. Béziers : 1941-1968 et les quatre cantons de 1973

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#3438`, `#3439` de 1973 à 1992 ; Lespignan à 3438 de 1985 à 1992. Bassan, Boujan, Lieuran et Portiragnes déjà réglés en base.

- **Sources** : Gaudillère, Béziers 1801-1973 ; décret 73-722 du 23 juillet 1973, dont le texte
  est dans `cantons/communes_coupees_1973_1984.csv`, lignes 177 à 180 (Béziers-I à IV).
- **Base** : `4149#3404` (Béziers-1) et `#3405` (Béziers-2) de 1870 à 1941, de 1968 à 1973 et de
  1992 à 2013 ; `#3438` et `#3439` n'apparaissent qu'en 1992 ; Bassan sans canton de 1941 à 1973,
  Boujan et Lieuran de 1955 à 1973 ; Portiragnes à la fois dans Béziers-1 et Lodève de 1968 à 1973.
- **À inscrire** : les fractions de 1941 à 1968 ; le régime à quatre cantons dès 1973.
- **Tracé** : `34032-1`, 1801 → 1973-09-23 ; ancres datées Béziers-1 (nord) POINT(718275 6250736)
  et Béziers-2 (sud) POINT(718497 6247627). Béziers-1 au nord : confirmé par Adrien le 3 octobre
  2026 (Villeneuve et Cers, de Béziers-1, ne touchent pourtant que le morceau sud).
- **Constats du 24 octobre 2026 (tracé de 1973 et 1985)** :
  - décret 73-722 (JO du 25 juillet 1973, `jorf_txt/JORF_19730725_171_col.txt` l. 1895-2006) et
    décret 85-146 du 31 janvier 1985 (JO du 1er février, `jorf_txt/JORF_19850201_27_col.txt`
    l. 1450-1488 : art. 1, la poche de IV à l'ouest de la ligne Wilson … Castelbon passe à I ;
    art. 2, Lespignan passe de IV à III) ;
  - aucune fraction de Béziers du 1973-09-23 au 1992-03-22, alors que les communes rurales passent
    à 3405, 3438, 3439 dès le 1973-09-23. À inscrire : `4149#3404` (I, îlot central, sans commune
    rurale), `#3405` (II), `#3438` (III), `#3439` (IV), de 1973-09-23 à 1992-03-22 ;
  - Lespignan sans canton du 1985-03-10 au 1992-03-22 : à mettre dans 3438 (Béziers-III) ;
  - le code 3404, Béziers-1 au nord jusqu'en 1973, devient l'îlot central Béziers-I : ancres datées.
- **Tracé (24 octobre 2026)** : `34032-1973-I`, `-II-III`, `-III-IV`, `-II-IV` (1973-09-23 →
  1985-03-10, `--morceaux 4`) et `34032-1985-*` (1985-03-10 → 2013-01-01) ; ancres datées
  3404 POINT(718091 6249702), 3405 POINT(722094 6251772), 3438 POINT(714500 6250500),
  3439 POINT(717500 6246500). Sources et scripts : `cartes/sorties/decoupes/34032_beziers/`.
---

## Montpellier (34172)

### 66. Montpellier : 1941-1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#3440` à `#3445` 1973-1992, `#3446` 1985-1992 ; communes rurales remises selon l'entrée (24 octobre) : Castelnau et Le Crès à III (1973-1985), Lattes/Palavas/Pérols à V (1973-1992, 6 lignes), Grabels et Juvignac à IX (1973-1985), neuf communes à VIII (1973-1992).

- **Sources** : Gaudillère, Montpellier 1801-1973 ; chronologie : Montpellier-4 à 9 créés le
  23 juillet 1973, Montpellier-10 le 31 janvier 1985.
- **Base** : `23741#3422` à `#3424` (Montpellier-1 à 3) de 1870 à 1941, puis dix cantons à partir
  du 22 mars 1992 ; rien entre, alors que les communes rurales des 2e et 3e cantons sont suivies
  jusqu'en 1973.
- **À inscrire** : les trois fractions de 1941 à 1973 ; les cantons de 1973 et de 1985 à leur date.
- **Tracé** : `34172-1` (contour fermé du 1er canton), `-2` (A-B), `-3` (C-D, par l'ancienne voie ferrée de Paulhan
  d'après le plan), 1801 → 1973-09-23 ;
  ancres datées 1er POINT(770750 6279500), 2e POINT(773000 6280000), 3e POINT(768000 6278500).
- **Constats du 24 octobre 2026 (tracé de 1973 et 1985)** :
  - correction : la base a désormais `#3422` à `#3424` de 1941 au 1973-09-23 ;
  - sources : décret 73-722 (JO du 25 juillet 1973), décret 85-146 (JO du 1er février 1985,
    art. 4), décret 91-213 du 27 février 1991 (JO du 28 février, p. 2903 : Castelnau-le-Lez,
    Lattes, Pignan, communes rurales seules ; la ville garde les limites de 1985 jusqu'en 2015) ;
  - aucune fraction de Montpellier du 1973-09-23 au 1992-03-22. À inscrire : du 1973-09-23 au
    1985-03-10, `23741#3422` (I), `#3423` (II), `#3424` (III), `#3440` à `#3445` (IV à IX) ; du
    1985-03-10 au 1992-03-22, `#3422` à `#3446` (X) ;
  - communes rurales de 1973 à 1992 : Castelnau-le-Lez et Le Crès sans canton (à mettre au III,
    3424) ; Lattes, Palavas, Pérols sous 3448 « Lattes » dès 1973 alors qu'elles sont au V (3441)
    jusqu'au 1992-03-22 ; Grabels et Juvignac sans canton (IX, 3445, de 1973 à 1985, puis X, 3446) ;
    Cournonsec, Cournonterral, Fabrègues, Lavérune, Murviel, Pignan, Saint-Georges-d'Orques,
    Saint-Jean-de-Védas, Saussan sans canton (VIII, 3444, de 1973 à 1992). Clapiers et Montferrier
    bien sous 3423 ;
  - `unit_version` des unités 3440 à 3449 ne commence qu'en 1999.
- **Tracé (24 octobre 2026)** : `34172-1973-*` (12 lignes, 1973-09-23 → 1985-03-10,
  `--morceaux 10`) et `34172-1985-*` (18 lignes, 1985-03-10 → 2013-01-01) ; ancres datées dans
  `cartes/sorties/decoupes/34172_montpellier/cmd_1973.sh` et `cmd_1985.sh`.
---

## Sarcelles (95585)

### 52. Sarcelles : 1964-1985

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Est sous 9523 (Nord-Est) et Saint-Brice sous 9533 (Sud-Ouest) du 1976-03-07 au 1985-03-10, ancres datées. Reste : 1964-1976 ; la commune de Saint-Brice.

- **Inscrit par `sql/cantons.sql § 216` (20 décembre 2026)** : 1964-1968, fractions `35344#7810` (Écouen-Lochères) et `35344#C78-Sarcelles-Centre`, créées par le § 0 de `216`, joué AVANT `98` dans la chaîne (`-v atomes=1`) ; ancres de la ligne `95585-1964` posées (points de sa note) ; 1968-1976 : Sarcelles entière à 9523 (règle du 13 octobre, à valider).
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret 67-593 du 20 juillet 1967 (JO du 22 juillet 1967) : canton de Sarcelles, la commune
    entière ;
  - décret de janvier 1976 (JO du 29 janvier 1976, art. 7 et 8) : Sarcelles-Saint-Brice (ouest de
    Sarcelles, avec Saint-Brice) et Sarcelles-Est. La limite est donnée voie par voie ;
  - décret 85-153 du 31 janvier 1985 (JO du 1er février) : Nord-Est et Sud-Ouest.
- **Base** :
  - l'atome entier `35344` au canton d'Écouen jusqu'en 1955 ;
  - rien de 1955 à 1985 ;
  - `#9523` Nord-Est et `#9533` Sud-Ouest à partir du 10 mars 1985.
- **À inscrire** :
  - ~~Sarcelles entière au canton de Sarcelles (Sarcelles-Centre) de 1964 à 1976~~ **corrigé le 7
    décembre 2026** : de 1964-03-08 à 1968-01-01, DEUX fractions (décret du 28 janvier 1964, JO du
    30 janvier 1964, `jorf_txt/JORF_19640130_25_col.txt` l. 1950-1964, art. 7) : `35344#7810`
    (part d'Écouen-Lochères, à l'est et au sud de la déviation de la R.N. 16 et de la route de
    Groslay ; 7810 porte Écouen-Lochères en base, avec Écouen et Villiers-le-Bel) et
    `35344#C78-Sarcelles-Centre` (nord-ouest, avec Saint-Brice) ; puis Sarcelles entière au canton
    de Sarcelles de 1968 à 1976 (décret 67-593) ;
  - deux fractions, Sarcelles-Est et Sarcelles-Saint-Brice, de 1976 à 1985.
- **Tracé** :
  - `95585-1`, de 1985 à 2013 ;
  - `95585-1964`, du 1964-03-08 au 1968-01-01, écrit sans ancre le 7 décembre 2026. Points à poser :
    `35344#7810` POINT(655044 6876179), 475,7 ha ; `35344#C78-Sarcelles-Centre` POINT(654272 6877785),
    367,0 ha ;
  - `95585-2`, du 22 janvier 1976 au 10 mars 1985, écrit sans ancre. Points à poser : Sarcelles-Saint-Brice POINT(654109 6877489), 365,2 ha ; Sarcelles-Est POINT(655165 6876410), 477,5 ha.
---

## Dijon (21231)

### 72. Dijon : 1941-1968, et Nord et Sud absents de 1968 à 1973

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : Nord et Sud de 1968 à 1973. Reste : 1941-1968.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Dijon 1907-1973 (extrait donné par Adrien le 4 octobre 2026).
- **Base** : `11845#2109` (Est), `#2110` (Nord), `#2111` (Ouest), `#2112` (Sud) de 1907 à 1941 ;
  rien de 1941 à 1968 ; de 1968 à 1973, Est et Ouest seulement.
- **À inscrire** : les quatre fractions de 1941 à 1968, Nord et Sud de 1968 à 1973.
- **Tracé** : `21231-1` (A-B) et `21231-2` (C-D), 1907-1973, ancres datées sur la même période.
  De 1968 à 1973, les morceaux du Nord (1 457 ha) et du Sud (979 ha) ne sont pas tirés, faute de
  fraction. Sud (sud-est) et Ouest (sud-ouest) sont attribués par les noms : à confirmer sur le plan.
- Constat du 18 octobre 2026 : la base porte désormais les quatre fractions de 1941 à 1968
  (`sql/villes.sql § 116`, vraisemblablement) ; le « Reste » ci-dessus est à vérifier.

### 120. Dijon : les noms de 2109, 2110, 2111 de 1973 à 1999 (Dijon-I, II, III)

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : noms Dijon-I, II, III et V (2109, 2110, 2111, 2139) de 1973 à 1999. Reste : VI à VIII (2140-2142), que rien dans la base ne confirme.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-813 du 16 août 1973 (JO du 17 août 1973,
  `jorf_txt/JORF_19730817_190_col.txt`, l. 1336-1457).
- **Base** : de 1973-09-23 à 1999-01-01, `unit_version` nomme 2109, 2110, 2111 « Dijon-Est »,
  « Dijon-Nord », « Dijon-Ouest » ; 2112 est déjà « Dijon-IV » (entrée 98).
- **Vérifié par les communes rurales en 1980** : 2109 porte Saint-Apollinaire (21540), Ruffey (21535) et
  six autres communes (= Dijon-I du décret) ; 2110 porte Quetigny (21515),
  Chevigny-Saint-Sauveur (21171), Sennecey (21605) et cinq autres (= Dijon-II) ; 2111 n'a que Dijon (= Dijon-III,
  sans commune rurale au décret). 2139 porte Corcelles-les-Monts (21192) et six autres (= Dijon-V).
- **À inscrire** : les noms « Dijon-I », « Dijon-II », « Dijon-III » pour 2109, 2110, 2111 du
  1973-09-23 au 1999-01-01 (et, si on veut, « Dijon-V » à « Dijon-VIII » pour 2139-2142 sur la même
  période, au lieu de « Dijon 5e … 8e Canton »).
- **Tracé** : `21231-1973-L1` à `L7`, 1973-09-23 → 2013-01-01, écrits le 18 octobre 2026, ancres
  datées sur la même période. Le nom n'affecte pas le tirage. 2140, 2141, 2142 sont rattachés aux
  morceaux VI, VII, VIII par leurs seuls noms de 1999 (6e, 7e, 8e Canton) : rien dans la base ne
  le confirme (aucune commune rurale), et le contrôle par les logements ne départage pas ces trois
  morceaux de tailles voisines.

## Saint-Brieuc (22278)

### 73. Saint-Brieuc : 1941-1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions de 1941 à 1982. Reste : `30713#2244`, fraction de 1968-1982 accrochée à un autre atome (commune 22276). Les limites de 1982 sont tracées le 18 octobre 2026 (`22278-1982-ouest-nord`, `-nord-sud`, `-ouest-sud`, 1982-03-14 → 2013, ancres datées `#2244` POINT(275800 6839800), `#2245` POINT(276000 6838500), `#2252` POINT(273000 6839500)) ; `22278-1` est prolongée au 1801-10-27 (arrêté du 5 brumaire an X, même ligne). Nom : 2244 et 2245 s'appellent « Saint-Brieuc-1 » et « -2 » de 1982 à 1999 (repli), alors que le décret 82-54 les nomme Saint-Brieuc-Nord et Saint-Brieuc-Sud.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Saint-Brieuc (extrait donné par Adrien le 4 octobre 2026).
- **Base** : `30795#2244` (canton 1, Nord) et `#2245` (canton 2, Midi) de 1870 à 1941 ; rien de
  1941 au 14 mars 1982, où commencent les trois cantons (Nord, Sud, Ouest).
- **À inscrire** : les deux fractions de 1941 à 1982.
- **Tracé** : `22278-1`, 1870-1982, ancres datées sur la même période. Les deux limites de 1982
  restent à tracer.

## Royan (17306)

### 74. Royan : 1973-1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la division date du décret du 13 juillet 1973 (JO 17 juillet, `jorf_txt/JORF_19730717_164_col.txt` l. 1285-1301, même suite de voies que la ligne) : `#1725` et `#1743` de 1973 à 1985, nom « Royan-Est » de 1973 à 1999. Ligne `17306-1` à avancer au 1973-09-23.

- **Sources** : Gaudillère, Royan (extrait donné par Adrien le 4 octobre 2026).
- **Base** : la commune entière (`29927`) au canton de Royan jusqu'au 23 septembre 1973 ; rien
  ensuite jusqu'au 10 mars 1985, où commencent `29927#1725` (Royan, puis Royan-Est) et `#1743`
  (Royan-Ouest).
- **À inscrire** : l'appartenance de 1973 à 1985 — commune entière si la division date bien de
  1985, à vérifier au décret.
- **Tracé** : `17306-1`, 1985-2013, ancres non datées.

## Bordeaux (33063)

### 75. Bordeaux : La Bastide avant 1865, Caudéran après 1965, 1941-1968, et les 2ᵉ et 6ᵉ de 1968 à 1973

- **Complété le 22 décembre 2026** : la rive droite est au canton de Cenon de 1815 à 1865, fraction `4923#3319`, `villes.sql § 237`.
- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les 2ᵉ et 6ᵉ de 1968 à 1973. Reste : la rive droite avant 1865, 1941-1968, Caudéran 1955-1965, les huit cantons de 1982.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : Gaudillère, Bordeaux, organisation cantonale 1801-1973 (extrait donné par Adrien
  le 4 octobre 2026) : « les terrains […] sur la rive droite de la Garonne ont été détachés de la
  commune de Cenon et rattachés au 5ᵉ canton de Bordeaux en 1864-1865 seulement. Ils ont été
  érigés en 7ᵉ canton de Bordeaux en 1888 ».
- **Base** :
  - ANR de `4923` : 4 131 ha de 1790 à 1965, rive droite (622 ha) comprise dès 1790 ;
  - `4923#3308` à `#3313` (cantons 1 à 6) de 1870 à 1941, `#3314` (7ᵉ) de 1888 à 1941 ; aucune
    fraction ne porte la rive droite au 5ᵉ canton de 1870 à 1888 — une fraction n'a qu'un canton,
    c'est l'ancre datée du 5ᵉ qui la lui donne ;
  - rien de 1941 à 1968 ; de 1968 à 1973, les 1ᵉʳ, 3ᵉ, 4ᵉ, 5ᵉ et 7ᵉ seulement ;
  - Caudéran (`7232`) au 2ᵉ canton (3309) jusqu'en 1955, rien de 1955 à 1965 ; annexée en 1965
    dans l'ANR.
- **À inscrire** : l'ANR de Bordeaux sans la rive droite avant 1865 (alors à Cenon) ; les sept
  fractions de 1941 à 1968 ; les 2ᵉ et 6ᵉ de 1968 à 1973 ; Caudéran de 1955 à 1965.
- **Tracé** : `33063-1` à `-5` (A-B à I-J) et `33063-6` (la Garonne), 1801-1973 ; `33063-7` et
  `-8` (ancienne limite de Caudéran, au nord de A-B et au sud de C-D), 1965-1973, déduction :
  Caudéran laissée au 2ᵉ canton. Ancres datées ; la rive droite a celle du 5ᵉ de 1865 à 1888 et
  celle du 7ᵉ ensuite. De 1968 à 1973, les morceaux du 2ᵉ (997 ha, Caudéran comprise) et du 6ᵉ
  (465 ha) ne sont pas tirés, faute de fraction. Numéros attribués du nord au sud : à confirmer
  sur le plan. Les huit cantons de 1982 restent à tracer.

### 271. Bordeaux 1973-1982 : Bordeaux-VIII absent

- **Inscrit par `sql/villes.sql § 171` (7 décembre 2026)** : `4923#3353` en 3353 du 1973-09-23 au 1982-03-14 ; nom Bordeaux-VIII de 1973 à 1999. Sans circonscription (comme de 1982 à 1986 : fraction sans texte, décision d'Adrien du 30 novembre). Entrée close pour le canton.

- **Source** : décret n° 73-657 du 13 juillet 1973 (JO du 17 juillet 1973, p. 7705 ;
  `jorf_txt/JORF_19730717_164_col.txt`, l. 1436-1500), art. 1er : huit cantons dans la ville, dont
  Bordeaux-VIII (« boulevard du Président-Wilson, avenue d'Arès et les limites des communes de
  Mérignac, Eysines et Le Bouscat », Caudéran).
- **Base** : `4923#3308` à `#3314` (I à VII) du 1973-09-23 à 2013 ; `4923#3353` (VIII) seulement à
  partir du 1982-03-14 (`fraction_cog`). De 1973 à 1982, le morceau de VIII (771 ha, environ
  40 000 habitants) n'est pas tiré.
- **À inscrire** : `4923#3353` (Bordeaux-VIII) du 1973-09-23 au 1982-03-14.
- **Tracé** : `33063-1973-garonne`, `-i_ii`, `-ii_iii`, `-iii_viii`, `-iv_viii`, `-iii_iv`, `-iv_v`,
  `-v_vi`, 1973-09-23 → 2013, ancres datées sur les huit fractions (VIII :
  `POINT(414000 6423500)`). Conforme au 1990-06-01.

## Nîmes (30189)

### 76. Nîmes après 1880 : limites à tracer, et un trou de 1973 à 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#3042`, `#3043` 1973-1992, `#3044`, `#3045` 1982-1992 ; Milhaud (3017→3043), Garons et Caissargues (3019→3042), Rodilhan posé à 3019 de 1973 à 1982. La loi de 1880 reste à lire (ligne, pas base).

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 4 octobre 2026 : limites de 1801-1880, deux lignes
    (A-B : R.N. 106 … le Petit Vistre ; C-D : rue de la Madeleine … route d'Avignon) ;
  - `cantons/chronologie_cantonale.csv` : 1880-03-13 « Fix. limites Nîmes-1 et Nîmes-3 » ;
    1973-07-23 « Cr. Nîmes-4 et Nîmes-5 » ; 1982-01-20 « Cr. Nîmes-6 et La Vistrenque ».
- **Base** :
  - 1870-1941 et 1968-1973 : `25041#3017`, `#3018`, `#3019` (Nîmes-1, 2, 3) ;
  - 1973-09-23 → 1992-03-22 : aucun canton ;
  - à partir du 1992-03-22 : sept fractions (`#3042` à `#3045` en plus), alors que les textes
    datent Nîmes-4 et 5 de 1973, Nîmes-6 et La Vistrenque de 1982.
- **À inscrire** : les fractions de Nîmes de 1973 à 1992 (cinq cantons en 1973, sept en 1982).
  Rien à inscrire pour 1801-1880 : les trois fractions existent, à partir de 1870.
- **Tracé** : `30189-1` (A-B) et `30189-2` (C-D), du 1er janvier 1801 au 13 mars 1880, ancres
  datées. Conforme au 1er janvier 1875 (9 050 / 5 251 / 1 817 ha).
- **À vérifier** :
  - le texte des limites de 1880 : sans lui, 1880-1941 et 1968-1973 ne sont pas découpés ;
  - A-B donne à Nîmes-1 tout le sud de la commune au-delà du Vistre (2 274 ha, qui touche
    Bouillargues et Caissargues, du 3e canton) : position du point B sur le plan ;
  - C-D donne à Nîmes-3 un lobe de 67 ha au nord (Mont Duplan), relié par un goulot de 185 m.

- **Textes lus et tracé écrit (21 octobre 2026)** : décret 73-721 du 23 juillet 1973 (JO du
  25 juillet 1973, `jorf_txt/JORF_19730725_171_col.txt` l. 1620) : Nîmes-I, III, IV, V « en
  remplacement des premier et troisième cantons » ; IV avec Caissargues et Garons, III avec
  Bouillargues et Rodilhan, V avec Milhaud ; le 2e inchangé. Décret 82-57 du 20 janvier 1982 (JO du
  22 janvier 1982, `JORF_19820122_18_col.txt` l. 680) : III, IV, V, VI et La Vistrenque (Milhaud,
  Caissargues, Garons, Bouillargues, Rodilhan, et la part de Nîmes au sud du CD 135), en
  remplacement de III, IV et V ; I et 2 inchangés.
- **À inscrire** : 1973-09-23 → 1982-03-14 : Nîmes-I = `#3017`, 2 = `#3018`, III = `#3019`
  (+ Bouillargues, Rodilhan), IV = `#3042` (+ Caissargues, Garons), V = `#3043` (+ Milhaud) ;
  1982-03-14 → 1992-03-22 : les sept fractions de 1992 (`#3045` = La Vistrenque, chef-lieu
  Bouillargues). Base : Caissargues reste à 3019 et Milhaud à 3017 jusqu'au 1973-09-23 seulement ;
  Bouillargues et Rodilhan n'ont rien de 1973 à 1992.
- **Tracé** : `30189-3`/`-4` (1880-1973, HYPOTHESE, source `main` : la loi du 13 mars 1880 n'a pas
  été lue ; limite 1/3 prise sur I/IV + IV/V de 1973), `-5` à `-8` (1973-1982, `--morceaux 5`),
  `-9` à `-14` (1982-2013). Lignes, notes, commandes : `cartes/sorties/decoupes/30189_nimes/`.
- **Les deux « à vérifier » de 1801** : le sud au-delà du Vistre est à Nîmes-V en 1973 (ancien
  1er) et à La Vistrenque en 1982 ; le lobe du Mont Duplan (Rangueil, Crucimèle, Bonfa, Rostand,
  Vincent-Faïta) est récité tel quel par IV en 1973 et en 1982.
- **Reste à lire** : loi du 13 mars 1880, JO du 14 mars 1880 (Gallica et HathiTrust : 403).
## Dole (39198)

### 78. Goux, fusionnée en 1973, garde une appartenance propre à Dole-Nord-Est jusqu'en 1999

- **13 octobre 2026** : réponse d'Adrien : « les communes fusionnées on garde leur appartenance pour tracer leur chemin mais il faut modifier la carte en conséquence ». L'appartenance de Goux reste ; `sql/84` dessine désormais une commune fusionnée encore vivante sur son dernier polygone ANR et la retranche de la ville. En 1980 : Goux 581 ha (3 719 avant), `11908#3913` 2 463 ha, `11908#3933` 702 ha. Vaut pour Puy-Saint-Pierre (déjà servie par la reprise), Saint-Martin-les-Eaux, Saint-Dézery, La Tourette, Saint-Étienne 1969-1973. Entrée close.

- **Source** : décret n° 73-659 du 13 juillet 1973 (JO du 17 juillet 1973,
  `cantons/communes_coupees_1973_1984.csv`), qui range Goux dans Dole-Nord-Est.
- **Base** : l'atome `15872` (Goux, 581 ha, ANR close au 1973-01-01, géométrie `successeur`) est
  dans 3913 du 1973-09-23 au 1999-01-01, alors que son territoire est déjà dans la cible de Dole
  (3 235 ha en 1972, 3 815 ha ensuite) et tombe dans la fraction `11908#3913`.
- **Conséquence** : même canton des deux côtés, rien de faux sur la carte ; Goux est comptée deux
  fois dans Dole-Nord-Est de 1973 à 1999 (comme Puy-Saint-Pierre à Briançon).
- **À inscrire** : à décider par Adrien — clore l'appartenance de `15872` en 1973, ou la laisser.
- **Tracé** : `39198-1` ne dépend pas de la décision.

---

## Le Cannet (06030)

### 79. Le canton du Cannet de 1955 à 1998 : deux trous, et les fractions de 1982 qui commencent en 1998

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les quatre communes dans 0634 de 1973 à 1982, les deux fractions de 1982 à 1998. Reste : 1955-1968 (décret de 1957 non vu).
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - chronologie cantonale : « Cr. Le Cannet (division Cannes) », 21 octobre 1957 ;
  - décret n° 82-79 du 25 janvier 1982 (JO du 26 janvier 1982, `jorf_txt/JORF_19820126_21_col.txt`
    et `cantons/communes_coupees_1973_1984.csv`), art. 2 : le canton du Cannet est divisé en
    Le Cannet (l'est de la ville seul) et Mougins (Mougins, Mouans-Sartoux, La Roquette-sur-Siagne
    et l'ouest de la ville).
- **Base** :
  - l'atome `6809` est dans 0606 (Cannes) jusqu'au 1955-01-01, puis dans 0634 du 1968-01-01 au
    1973-09-23 seulement : **aucun canton de 1955 à 1968, ni de 1973-09-23 à 1998-03-15** ;
  - Mougins, Mouans-Sartoux et La Roquette-sur-Siagne : rien de 1955 à 1968 ni de 1973-09-23 au
    1982-03-14 ; elles sont bien dans 0646 dès le 1982-03-14 ;
  - les fractions `6809#0634` et `6809#0646` ne commencent qu'au **1998-03-15** ;
  - 0634 et 0646 n'ont pas de nom avant 1999 dans `unit_version`.
- **À inscrire** :
  - les quatre communes dans 0606 de 1955 au 21 octobre 1957, puis dans 0634 jusqu'en 1968 (à
    vérifier sur le décret de 1957, non vu) ;
  - les quatre communes dans 0634 de 1973-09-23 au 1982-03-14 ;
  - les deux fractions du Cannet dès le 1982-03-14.
- **Déjà prêt** : `06030-1` (1982-03-14 → 2013), ancrée ; elle couvre déjà 1982-1998
  (`carte_coupe_ville('06030', '1990-01-01')` rend 512 et 258 ha).

---

## Montluçon (03185)

### 82. Montluçon de 1973 à 1985 : quatre puis cinq cantons que la base ne connaît qu'à partir de 1985

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Nord de 1973 sous 0331 (Nord-Est) avec Domérat, Saint-Victor et Vaux ; `#0320`, `#0321`, `#0332` de 1973 à 1985 ; `#0331` et `#0334` de 1982 à 1985 (Domérat dans 0334). Reste : rien.
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret n° 73-713 du 23 juillet 1973 (JO du 25 juillet 1973), art. 1er : Montluçon-Nord-I
    (Saint-Victor, Domérat, Vaux), Ouest-II (Lamaids, Prémilhat, Quinssaines), Sud-III
    (Lavault-Sainte-Anne, Néris-les-Bains, Lignerolles, Teillet-Argenty), Est-IV (Chamblet,
    Deneuille-les-Mines, Désertines, Saint-Angel, Verneix), chacun avec une partie de la ville ;
  - décret n° 82-22 du 15 janvier 1982 (JO du 16 janvier 1982) : Montluçon-Nord divisé en
    Montluçon-Nord-Est (Saint-Victor, Vaux) et Domérat-Montluçon-Nord-Ouest (Domérat).
- **Base** :
  - fractions `23649#0320` (Est) et `#0321` (Ouest) : 1870-1941 puis 1985-03-10 ; `#0331`, `#0332`,
    `#0334` seulement à partir du **1985-03-10** ; aucune fraction avec canton de 1941 à 1985 ;
  - aucune unité « Montluçon-Nord » pour 1973-1982 : Domérat (03101) et Saint-Victor (03262) n'ont
    aucun canton du 1973-09-23 au 1985-03-10 ; Néris, Prémilhat et Désertines sont bien rangés dès 1973.
- **À inscrire** :
  - une unité Montluçon-Nord, 1973-09-23 → 1982-03-14, avec Domérat, Saint-Victor, Vaux et une
    fraction de la ville ;
  - `#0320`, `#0321`, `#0332` du 1973-09-23 au 1985-03-10 ; `#0331` et `#0334` (et leurs communes)
    du 1982-03-14 au 1985-03-10.
- **Déjà prêt** : lignes `03185-2` à `03185-5` (1973-09-23 → 2013) et `03185-6` (1982-03-14 → 2013),
  ancres datées posées pour les cinq fractions. Ancre à poser pour le Nord de 1973-1982 :
  `POINT(669000 6584300)` (554,8 ha). La ligne `03185-1` (le Cher) s'arrête désormais au 1973-09-23.

### 152. Montluçon-Est et Montluçon-Ouest datent du 17 mars 1858, pas du 1er janvier 1863

- **Trié le 23 décembre 2026 — reste, faute de source** : ville entière avant 1858 ; 1858-1863 à relire (RESTE_A_FAIRE § 0, n° 9).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : les 17 atomes de la loi du 17 mars 1858 (2 fractions, 15 communes) bornés au 1858-03-17 dans `C03-Montluçon` et posés à 0320/0321 jusqu'au 1863-01-01 ; noms 0320/0321 sur 1858-1863. Non : l'atome entier avant 1858 (règle des fractions) ; pas de `nomborne` de C03 (voir surprises : Commentry).
- **Inscrit par `sql/avant_1945.sql § 165` (1er décembre 2026)** : avant le 1858-03-17, l'atome entier `23649` remplace les deux fractions, au canton (`C03-Montluçon`) et aux six circonscriptions de 1815 à 1858 ; `03-03@1857` coupé au 1858-03-17 (entier avant, fractions après). 14 périodes retirées, 9 posées. Reste : le `nomborne` de C03.

- **Source** : loi du 17 mars 1858 (Bulletin des lois, XIe série, B. n° 586, p. 394-395 ;
  https://gallica.bnf.fr/ark:/12148/bpt6k97366809/f434.item, page lue par Adrien le 31 octobre
  2026, référence donnée par « Liste des cantons de l'Allier » sur Wikipédia). Le canton de
  Montluçon est divisé en deux. Est : Deneuille, Désertines, Chamblet, Saint-Angel, Saint-Victor,
  Lavault-Sainte-Anne, Verneix, Néris et la ville « sur la rive droite du Cher ». Ouest :
  Lamaids, Lignerolles, Prémilhat, Quinssaines, Teillet, Vaux, Domérat et la ville sur la rive
  gauche. Deux ouvrages de 1860 sur archive.org disent déjà « canton de Montluçon Est / Ouest ».
- **Base** : `C03-Montluçon` (Montluçon) jusqu'au **1863-01-01**, puis 0320 et 0321, pour les
  quinze communes rurales et les fractions `23649#0320` et `#0321`. La composition de 1863 est
  exactement celle de la loi : seule la date est fausse. Les deux fractions existent aussi dès
  1815, toutes deux dans `C03-Montluçon`, alors que la ville n'est pas partagée avant 1858.
- **À inscrire** : borne du 1863-01-01 ramenée au 1858-03-17 (fin de `C03-Montluçon`, début de
  0320 et 0321 avec leurs noms) ; avant 1858, l'atome 23649 entier plutôt que deux fractions, si
  la règle des fractions le permet.
- **Déjà prêt** : `03185-1` (le Cher) vaut du 1858-03-17 au 1973-09-23 (31 octobre 2026), ancres
  datées sur la même période. De 1858 à 1863, les deux morceaux se tirent sous le même canton.

## Carcassonne (11069)

### 87. Carcassonne : l'Ouest de 1968-1973 sous « Castelnaudary-Nord », rien de 1973 à 1998, et le décret de 1997 absent de la chronologie

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : `6912#1108` de 1968 à 1973 à la place de `6912#1109` (retirée) ; les trois fractions et Pennautier de 1973 à 1998 ; les noms Carcassonne-I, II, III, II-Nord, II-Sud. Reste : le décret de 1997 dans la chronologie.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - arrêté du 11 messidor an X (30 juin 1802), *Bulletin des lois* an XI, n° 228 bis, p. 137 :
    Carcassonne (Est) avec Berriac, Cavanac, Cazilhac, Couffoulens, Leuc, Palaja ; Carcassonne
    (Ouest) avec Pennautier. Il ne décrit pas la limite dans la ville ;
  - décret n° 73-653 du 13 juillet 1973 (JO du 17 juillet 1973, p. 7703 ;
    `jorf_txt/JORF_19730717_164_col.txt`) : Carcassonne-II et III remplacent Carcassonne-Ouest,
    Carcassonne-Est devient Carcassonne-I ;
  - décret n° 85-72 du 22 janvier 1985 (JO du 23 janvier 1985, p. 931-932 ;
    `jorf_txt/JORF_19850123_19_col.txt`), art. 2 : une portion de II passe à III ;
  - décret du 26 février 1997 (NOR INTA9700059D, JO du 27 février 1997 ;
    `jorf_txt/JORF_19970227_49_col.txt`, où l'OCR écrit « H-Sud » pour II-Sud ; numéro du décret
    absent de l'OCR) : création de Carcassonne II-Sud, II devient II-Nord, effet au renouvellement
    de mars 1998.
- **Base** :
  - 1815-1941 : `6912#1107` Est, `6912#1108` Ouest ;
  - 1968-1973 : `6912#1107` Est et **`6912#1109` dans l'unité 1109 « Castelnaudary-Nord »**, sans
    géométrie ; `6912#1108` n'a aucune appartenance. Cause : dans
    `cog1968/communes_1968_fusion.csv`, deux lignes ont leurs codes intervertis — « cARCASSONNE
    Canton Ouest » (canton 08) porte le code 11089, celui de Cenne-Monestiés, et
    « Cenne-Monestiés » (canton 09, Castelnaudary-Nord) porte le code 11069 ;
  - 1973-1998 : aucune fraction de la ville ; Pennautier (canton II) sans canton non plus ;
  - à partir du 1998-03-15 : `#1107` (1er canton), `#1108` (2e Canton-Nord), `#1135` (2e
    Canton-Sud), `#1132` (3e canton) : juste ;
  - `cantons/chronologie_cantonale.csv` ne connaît pas le décret de 1997.
- **À inscrire** :
  - 1968-1973 : `6912#1108` dans 1108 à la place de `6912#1109` ; Cenne-Monestiés (11089) dans
    1109 si elle y manque ;
  - 1973-09-23 → 1998-03-15 : `6912#1107` (Carcassonne-I), `6912#1108` (Carcassonne-II, avec
    Pennautier), `6912#1132` (Carcassonne-III) ; noms Carcassonne-I, II, III dès 1973 ;
  - le décret du 26 février 1997 dans la chronologie.
- **Déjà prêt** (écrit le 6 octobre 2026, ancres datées) :
  - `11069-1` : l'Aude, 1815 → 1973-09-23, Est / Ouest. DÉDUCTION du décret de 1973, confirmée
    par Adrien le 6 octobre 2026 ;
  - `11069-2`, `11069-3` : l'Aude et le contour de III, 1973-09-23 → 1985-03-10 ;
  - `11069-4`, `11069-5` : l'Aude et le contour de III après le décret 85-72, 1985-03-10 →
    1998-03-15 ;
  - `11069-6`, `11069-7`, `11069-8` : l'Aude, la voie ferrée de Toulouse, la limite II-Sud / III
    du décret de 1997, 1998-03-15 → 2013-01-01.

  Ancres : I `6912#1107` `POINT(649078 6234112)` ; II puis II-Nord `6912#1108`
  `POINT(647000 6236500)` ; III `6912#1132` `POINT(647300 6235000)` ; II-Sud `6912#1135`
  `POINT(643175 6234771)`. Le canton II de 1973-1998 est porté par `6912#1108`. De 1968 à 1973
  la découpe attend la correction du faux `6912#1109`.
- **À confirmer** (dit dans les notes) : l'île de 38,7 ha entre les deux bras de l'Aude, donnée
  à la rive droite ; la fermeture nord de la portion de 1985 par la voie ferrée (275 m) ; la
  bande de 0,9 ha entre le canal du Midi et l'avenue Pierre-Charles-Lespinasse, donnée à III en
  1998.

---

## Aubagne (13005)

### 92. Aubagne-Est et Aubagne-Ouest commencent en 2005 dans la base, en mars 2004 d'après le décret

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la bascule au 2004-03-21 pour la ville et les cinq communes d'Aubagne-Est (13 bornes). Reste : La Ciotat, la décision du Conseil d'État.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 2003-156 du 27 février 2003 (NOR INTA0300039D, JORF n° 50 du
  28 février 2003, texte n° 3, art. 2 et 4) ;
  https://www.legifrance.gouv.fr/jorf/id/JORFTEXT000000418871/. Il « prendra effet pour le
  prochain renouvellement des conseils généraux » : cantonales du 21 mars 2004. Texte absent du
  dépôt (`jorf_txt/`, `cantons/`).
- **Base** : fractions `1600#1305` (Aubagne-Ouest) et `1600#1354` (Aubagne-Est) à partir du
  **2005-01-01** (date COG) ; l'atome entier 1600 reste dans 1305 jusqu'au 2005-01-01. Même
  date 2005-01-01 pour l'entrée dans 1354 de Carnoux-en-Provence (N13119), Cassis (7049),
  Roquefort-la-Bédoule (29622), Cuges-les-Pins (11295) et Gémenos (15233).
- **À inscrire** : les deux fractions et les cinq communes d'Aubagne-Est à partir du
  **2004-03-21** (ou du 2003-02-28, date du JO, selon la convention retenue). Communes
  rurales d'après le décret : Est = Carnoux-en-Provence, Cassis, Cuges-les-Pins, Gémenos,
  Roquefort-la-Bédoule ; Ouest = La Penne-sur-Huveaune. Le même article réduit le canton de
  La Ciotat à La Ciotat et Ceyreste : vérifier sa date en base. Fin réelle des deux cantons :
  mars 2015 (base : 2013-01-01).
- **À vérifier** : une censure partielle du décret 2003-156 par le Conseil d'État est signalée
  (maire-info) ; la partie Aubagne / La Ciotat aurait été validée. Décision non lue.
- **Ligne** : `13005-1` écrite le 7 octobre 2026 (2004-03-21 → 2013-01-01, éprouvée au
  2005-01-01, conforme) ; ancres `1600#1305=ouest`, `1600#1354=est`. Bout sud hors texte,
  raccord au plus court sur Carnoux (arbitrage d'Adrien, 7 octobre 2026) : le plateau de
  Carpiagne est à l'Ouest. À réaligner si la date retenue est celle du JO.

---

## Arles (13004)

### 93. Port-Saint-Louis-du-Rhône et Saint-Martin-de-Crau ont un canton avant d'exister

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : sortie de Port-Saint-Louis au 1er janvier ou au 15 novembre 1932.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : retrait des appartenances d'avant la création : Port-Saint-Louis (1304, 1870-1904, 1 ligne) et Saint-Martin-de-Crau (1303, 1870-1925, 1 ligne) ; la date de sortie de Port-Saint-Louis (1932-01-01 ou 1932-11-15) reste à décider.

- **Source** : ANR (`atom_geom_anr`) : 27686 Port-Saint-Louis à partir du 1904-01-01, 33313
  Saint-Martin-de-Crau à partir du 1925-01-01 ; loi du 15 novembre 1932 (canton de
  Port-Saint-Louis, `cantons/chronologie_cantonale.csv`).
- **Base** : `membership` met 27686 dans 1304 Arles-Ouest dès 1870-01-01 et 33313 dans 1303
  Arles-Est dès 1870-01-01, alors que leur sol est dans la cible d'Arles (102 985 ha avant 1904,
  97 247 ha de 1904 à 1925). Port-Saint-Louis sort d'Arles-Ouest au 1932-01-01 ; la loi est du
  15 novembre 1932.
- **À décider** : clore ces appartenances d'avant la création ; dater la sortie de
  Port-Saint-Louis du 1932-11-15.
- **Accord avec le texte** : les 5 704 ha d'Arles passés à Port-Saint-Louis sont tous à l'ouest
  du Vigueirat (canton Ouest de l'arrêté de l'an X), Saint-Martin tout à l'est.

### 94. Arles-Est et Arles-Ouest : trous 1941-1968 et 1973-1992

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions sur 1941-1968 et 1973-1992. Reste : rien pour le n° 94.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : arrêté du 17 frimaire an X (Bulletin des lois, 3e série, t. 5, n° 158,
  p. 209-213 ; Gallica, ark:/12148/bpt6k6515730s, vues 232-233) ; aucun texte postérieur trouvé
  (décrets 91-209 et 2003-156 sans Arles).
- **Base** : fractions `1256#1303` et `1256#1304` sur 1815-1941, 1968-1973-09-23 et
  1992-03-22-2013 (trou général). Après 1932, 1304 n'a que la fraction : de 1941 à 1968 et de
  1973 à 1992 le canton n'a aucun membre.
- **Ligne** : `13004-1` écrite le 7 octobre 2026 (1815-01-01 → 2013-01-01, source `texte`,
  conforme) ; elle vaut aussi dans les trous. Rue du Marché-Neuf prise pour la rue Gambetta
  (7,1 ha en jeu avec la rue du Président-Wilson) et canal de Craponne suivi hors texte de la
  rue au Vigueirat (56,7 ha en jeu) : « telle quelle », arbitrage d'Adrien du 7 octobre 2026.

## Hérouville-Saint-Clair (14327)

### 96. Les deux fractions de 1982 commencent en 1998 dans la base ; 1973-1982 est vide

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la ville entière dans 1440 (Caen-IV) de 1973 à 1982, les deux fractions de 1982 à 1998, les noms. Reste : le décret 82-132 dans `communes_coupees`.
- **Communes rurales de la banlieue de Caen inscrites par `sql/cantons.sql § 145` (16 novembre 2026)**, cas E : Bretteville-sur-Odon, Louvigny, Carpiquet, Authie, Saint-Contest, Épron, Mondeville, Ifs, Fleury-sur-Orne et Cormelles-le-Royal, de 1973 à 1998, sur les décrets 73-763 et 82-132 (lu dans `sources/JORF/JORF_19820206_31.pdf`). Le décret 82-132 n'est toujours pas dans `cantons/communes_coupees_1973_1984.csv`.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 82-132 du 5 février 1982 (JO du 6 février 1982, p. 489-490,
  `sources/JORF/JORF_19820206_31.pdf`, déposé le 7 octobre 2026 ; pas encore dans `jorf_txt/`).
  Décret n° 73-763 du 2 août 1973 (`jorf_txt/JORF_19730804_180_col.txt`) : « Canton de Caen IV
  comprenant les communes d'Hérouville-Saint-Clair et de Mondeville ».
- **Base** :
  - `17048#1441` (Hérouville-Saint-Clair, Caen 5e canton) et `17048#1442` (Caen-Hérouville,
    Caen 6e canton) n'ont d'appartenance qu'à partir du **1998-03-15** ;
  - l'atome entier `17048` est dans 1408 Caen-Est jusqu'au 1973-09-23, puis dans rien ;
  - `cantons/mouvements_cantonaux.csv` (l. 219-220) date du 1973-08-02 le démembrement de 14327
    vers 1441 et 1442 : en 1973 la commune passe entière à Caen-IV, le partage est de 1982.
- **À inscrire** :
  - atome entier `17048` dans Caen-IV du 1973-09-23 à la date retenue pour 1982 ;
  - appartenances des deux fractions à partir de 1982 (JO 1982-02-06, ou 1982-03-14) ;
  - noms « Hérouville-Saint-Clair (Caen-V) » et « Caen-Hérouville (Caen-VI) » dès 1982.
- Le décret 82-132 est absent de `cantons/communes_coupees_1973_1984.csv` ; il porte aussi les
  limites des dix cantons de Caen (p. 489-490).
- **Ligne** : `14327-1` écrite le 7 octobre 2026 (1982-03-14 → 2013-01-01, source `texte`,
  conforme au 1998-03-15) ; ancres `17048#1441` = nord, `17048#1442` = sud. Texte collationné
  sur le JO. La bande entre le boulevard des Belles-Portes et la D515 (10,8 ha) va à Caen-VI.

## Chenôve (21166)

### 98. Le nom de Dijon-IV de 1973 à 1999

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : le nom « Dijon-IV » pour 2112 de 1973 à 1999. Reste : I, II, III après vérification.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-813 du 16 août 1973 (JO du 17 août 1973,
  `jorf_txt/JORF_19730817_190_col.txt`, l. 1398-1405 et 1459-1468) : Dijon-I à Dijon-VIII,
  Chenôve et Fontaine-lès-Dijon remplacent Dijon-Est, -Nord, -Ouest et -Sud.
- **Base** : les appartenances sont justes (`9176#2112` et `9176#2138` depuis le 1973-09-23 ;
  Longvic, Marsannay-la-Côte, Neuilly-lès-Dijon, Ouges et Perrigny-lès-Dijon dans 2138 dès
  1973). Mais `unit_version` nomme 2112 « Dijon-Sud » de 1973 à 1999 (et 2109, 2110, 2111
  « Dijon-Est, -Nord, -Ouest ») au lieu de Dijon-IV (I, II, III) : nouveau cas de la règle du
  point 12. La correspondance 2109-2112 = Dijon-I à IV repose sur les noms de 1999 (« Dijon
  1er … 4e Canton ») ; elle n'a pas été vérifiée par les communes.
- **À inscrire** : le nom « Dijon-IV » pour 2112 à partir du 1973-09-23 (et I, II, III pour
  2109 à 2111, après vérification).
- **Ligne** : `21166-1` écrite le 7 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`,
  conforme) ; ancres `9176#2112` = nord (65,4 ha), `9176#2138` = sud (680,3 ha). Le
  « boulevard du Nord » du décret est introuvable : pris pour le nord du boulevard Henri-Bazin.
- Les lignes de Dijon du régime 1973 (huit cantons, même décret, l. 1336-1457 du même fichier)
  sont tracées depuis le 18 octobre 2026 (`21231-1973-L1` à `L7`) ; la correspondance 2109-2111 =
  Dijon-I à III est vérifiée par les communes rurales (entrée 120).

## Beaune (21054)

### 100. Beaune-Nord est à l'ouest, Beaune-Sud à l'est ; ligne écrite sur une hypothèse

- **Trié le 23 décembre 2026 — clos** : rien à inscrire ; la ligne reste une hypothèse.
- **Non inscrit par `144` (15 novembre 2026)** : rien à inscrire en base ; reste à confirmer le texte de l'an X et la ligne.

- **Source** : arrêté du 17 vendémiaire an X (Bulletin des lois, 3e série, n° 113, acte n° 919,
  p. 115 ; Gallica, ark:/12148/bpt6k6566479p, vue 135, non lue : captcha), lu par OCR dans
  Rondonneau, Collection générale des lois, p. 412-413 (archive.org `bub_gb_A25OAAAAYAAJ`). Il
  partage la ville par sections (Unité et Liberté au Nord, Fraternité et Égalité au Sud), sans
  nommer de voie.
- **Base** : fractions `3277#2105` (Beaune-Nord) et `3277#2106` (Beaune-Sud) sur 1815-1941 et
  1968-2013 ; rien entre 1941 et 1968 (trou général). Aloxe-Corton est bien au Nord en 1900 ;
  Bouilland et Échevronne (Nord d'après Wikipédia, absents de l'arrêté) n'ont pas été vérifiés.
- **À inscrire** : rien de propre à Beaune. Les ancres sont `ouest` / `est`, pas `nord` / `sud`.
- **Ligne** : `21054-1` écrite le 7 octobre 2026 (1815-01-01 → 2013-01-01, conforme), sur une
  HYPOTHÈSE : plan des sections de 1796 (Archives municipales de Beaune, trois sections
  seulement) dans les murs, déduction au-delà (2 170 m au nord, 2 786 m au sud) jusqu'aux
  points triples Savigny / Chorey et Pommard / Bligny.
- **À confirmer** : le texte sur l'original ; « Unité + Liberté (1801) = Liberté (1796) » ; le
  faubourg Saint-Nicolas (rangée ouest, environ 2 ha du mauvais côté ; variante IRIS : 83 ha) ;
  le tracé au sud de la Bouzaise (il coupe la rue du Faubourg Saint-Jacques). Pistes non
  consultées : Archives municipales ; Rossignol, « Histoire de Beaune » (1854).

---

## Caen (14118)

### 101. Caen de 1967 à 2013 : trois régimes tracés, un seul en base à ses dates

- **Complété le 22 décembre 2026** : Caen-IV relu par `villes.sql § 231` : rien de la ville n'y entre.
- **Inscrit par `sql/villes.sql § 117` (13 octobre 2026, accord d'Adrien)** : fraction `6530#1441` créée pour Caen-V de 1973 (unité 1441, nommée « Caen-V » de 1973 à 1982), ancre datée POINT(456000 6902400) ; `#1408`, `#1409`, `#1439`, `#1442` de 1973 à 1982 ; les neuf fractions de 1982 à 1998. Par `sql/116` : Est / Ouest de 1941 au 1967-09-24, puis les quatre cantons de 1967. Reste : les onze communes de banlieue de 1973 à 1998, Saint-Germain et Ifs avant 1973, le décret de 1998 dans la chronologie, Est / Ouest de 1815 à 1967 à tracer (texte).

- **Inscrit par `sql/villes.sql § 115` (13 octobre 2026)** : Caen-Nord de 1967 : `6530#1439` de 1968 à 1973, ancre datée. Reste : tout le reste de l'entrée (1973-1998, Caen-V, communes de banlieue).
  Règle de nomenclature du 13 octobre 2026 (Adrien) : pas d'unité nouvelle, le canton disparu est porté par l'unité du régime suivant qui hérite de la plus grande part de son territoire dans la ville.

- **Sources** :
  - décret du 8 août 1967 (n° 67-668 d'après Wikipédia ; JO du 9 août 1967,
    `jorf_txt/JORF_19670809_184_col.txt`, l. 505-580) : Caen-Ouest, Nord, Est, Sud ;
  - décret n° 73-763 du 2 août 1973 (JO du 4 août 1973, p. 8533-8534,
    `jorf_txt/JORF_19730804_180_col.txt`, l. 2239-2298) : Caen-I à VI ;
  - décret n° 82-132 du 5 février 1982 (JO du 6 février 1982, p. 489-490,
    `sources/JORF/JORF_19820206_31.pdf` ; pas dans `jorf_txt/` ni dans
    `cantons/communes_coupees_1973_1984.csv`) : dix cantons ;
  - décret du 26 août 1998 (JO du 28 août 1998, `jorf_txt/JORF_19980828_198_col.txt`,
    l. 1600-1680) : l'axe du boulevard Georges-Pompidou devient la limite Caen-I / Caen-III
    (165 habitants de 1990 passent de III à I). **Absent de
    `cantons/chronologie_cantonale.csv`.**
- **Base** :
  - 1968-01-01 → 1973-09-23 : `6530#1408` (Est), `6530#1409` (Ouest), `6530#1440` (le Sud,
    sous le code du futur 4e canton). **Pas de fraction de Caen pour Caen-Nord** (unité 1439 :
    Authie, Épron, Saint-Contest), alors que c'est le plus grand morceau (1 071 ha).
    Saint-Germain-la-Blanche-Herbe (Nord) et Ifs (Sud) n'ont aucun canton de 1941/1955 à 1998 ;
    Rocquancourt est dans 1409 en 1970 (à vérifier).
  - 1973-09-23 → 1998-03-15 : **aucune fraction de Caen n'a de canton**, ni aucune des onze
    communes de banlieue (Bretteville-sur-Odon, Carpiquet, Louvigny, Authie, Saint-Germain,
    Saint-Contest, Épron, Mondeville, Fleury-sur-Orne, Ifs, Cormelles-le-Royal).
  - 1998-03-15 → 2013 : les neuf fractions, justes (attribution vérifiée par les communes
    rurales : 1408 = I, 1409 = II, 1439 = III, 1440 = IV, 1442 = VI, 1443 = VII, 1444 = VIII,
    1445 = IX, 1446 = X). `unit_version` nomme encore 1408 « Caen-Est » et 1409 « Caen-Ouest »
    du 1998-03-15 au 1999-01-01.
  - `cantons/mouvements_cantonaux.csv` l. 216-224 date du 1973-08-02 des partages de Caen vers
    1439, 1440, 1442 qui mêlent 1973 et 1982 ; l. 208-209 et 215 : trois « transferts isolés
    1940-1999 » (Saint-Contest, Bretteville-sur-Odon, Carpiquet) qui sont les décrets de 1967,
    1973 et 1982.
- **À inscrire** :
  - 1967-1973 : fraction `6530#1439` (Caen-Nord) ; Saint-Germain-la-Blanche-Herbe dans le Nord,
    Ifs dans le Sud ; noms Caen-Ouest, Caen-Nord, Caen-Est, Caen-Sud ;
  - 1973-09-23 → 1982-03-14 : Caen-I (`6530#1408` + Carpiquet, Bretteville-sur-Odon, Louvigny),
    Caen-II (`6530#1409` + Authie, Saint-Germain-la-Blanche-Herbe), Caen-III (`6530#1439` +
    Saint-Contest, Épron), Caen-IV (Hérouville-Saint-Clair entière, Mondeville ; rien de Caen),
    Caen-V (**fraction `6530#1441` à créer**, rien que de la ville, 404 ha), Caen-VI
    (`6530#1442` + Fleury-sur-Orne, Ifs, Cormelles-le-Royal) ;
  - 1982-03-14 → 1998-03-15 : les neuf fractions et les communes du décret 82-132 (I :
    Bretteville-sur-Odon ; II : Carpiquet, Saint-Germain, Authie, Saint-Contest ; IV : Épron ;
    VII : Mondeville ; VIII : Louvigny, Fleury-sur-Orne ; X : Cormelles-le-Royal, Ifs) ;
  - le décret du 26 août 1998 dans la chronologie.
- **Lignes** (écrites le 9 octobre 2026, CONFORME) :
  - `14118-1` à `-4` (1967-09-24 → 1973-09-23), `--morceaux 4 --vides-admis 1` ; ancres datées
    `6530#1409` = POINT(452500 6902300), `6530#1408` = POINT(455800 6903000), `6530#1440` =
    POINT(455000 6901300) ; Caen-Nord sans ancre : POINT(453800 6905000) ;
  - `14118-5` à `-9` (1973-09-23 → 1982-03-14), `--morceaux 5 --vides-admis 1` ; ancres datées
    `6530#1408` = POINT(452500 6902300), `6530#1409` = POINT(453000 6904500), `6530#1439` =
    POINT(455300 6905500), `6530#1442` = POINT(455000 6901300) ; Caen-V sans ancre :
    POINT(456000 6902400) ;
  - `14118-10` à `-19` (1982-03-14 → 2013-01-01), conforme au 1998-03-15, neuf ancres datées.
- **Tracé le 18 décembre 2026** : ligne `14118-0` (1815-01-01 → 1967-09-24, source `main`, ancres
  datées `6530#1408` = est, `6530#1409` = ouest), d'après le cadastre au 1/10 000 cote 5 Fi 294,
  qui porte la « limite de Canton » (copie et scripts : `cartes/sorties/decoupes/14118_caen/1815/`).
  Est 1 394 ha, Ouest 866 ha (1 181 ha avec Venoix après 1952). Ce que la base ne sait pas :
  - la ligne est posée dès 1815 sur la foi du plan 5 Fi 948 (début du XIXe s., « Caen Ouest » /
    « Caen Est » sans trait) ; le cadastre lui-même date d'entre 1934 et 1952 ;
  - la cible ANR d'avant 1952 descend au sud jusqu'au point Ifs / Cormelles (456187 6899974), bien
    au-delà de la limite sud du cadastre (boulevard Poincaré) : une bande cédée à Caen par Ifs ou
    Cormelles après le plan ? À vérifier dans `insee_mvt` et l'ANR ; sans effet sur la ligne (la
    bande est à l'Est).
- **Ancien « Reste à tracer »** (pour mémoire) : Caen-Est / Caen-Ouest de 1815 à 1967 (base : 1815 → 1941, puis rien
  jusqu'en 1968). Ordonnance n° 492 du 30 décembre 1815, Bulletin des lois 1816, 1er semestre,
  p. 295 (Gallica, ark:/12148/bpt6k4861182/f331 ; page donnée par Adrien le 9 octobre 2026) : le
  Bulletin n'imprime que l'intitulé — elle « supprime la division de la ville de Caen […] en
  deux arrondissemens de justice de paix sous les dénominations de Nord et de Sud, prononcée par
  l'arrêté du 6 brumaire an X », et la divise « en deux arrondissemens dits de l'Est et de
  l'Ouest ». Aucune limite décrite : il faut Gaudillère ou le dispositif. La base fait commencer
  Caen-Est et Caen-Ouest au 1815-01-01 : jusqu'au 30 décembre 1815 le régime était Nord / Sud. Avant le 5 juin 1952 la cible est sans Venoix (2 260 ha ; atome `39306`, dans 1409).

### Lisieux — complément à l'entrée 5

- La page Wikipédia « Liste des cantons du Calvados » donne la réponse : décret n° 85-144 du
  31 janvier 1985 **annulé par le Conseil d'État, arrêt du 23 octobre 1985, n° 66.608** ; le
  3e canton date donc du décret n° 91-210 du 27 février 1991. À vérifier sur ArianeWeb.

---

## Nice (06088)

### 102. Nice de 1973 à 1998 : vingt-cinq ans sans canton, et les cantons 5 et 6 de 1955 absents

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les onze fractions de 1973 à 1982, les quatorze de 1982 à 1998 ; Falicon, Saint-André, La Trinité dans 0637 de 1973 à 1982. `98` dit « ligne qui ne ferme pas » en 1973 : les cantons I à III n'ont pas de limite tracée, les huit autres se tirent (6 315 ha). Reste : 1955-1973, 1919-1941 à confronter au JO.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** :
  - décret n° 73-811 du 16 août 1973 (JO du 17 août 1973, p. 8916-8917 ;
    `jorf_txt/JORF_19730817_190_col.txt`), art. 1er : « en remplacement des 4e, 5e et 6e cantons
    de Nice », Nice-IV à Nice-XI ; Nice-VII comprend Falicon, Saint-André et La Trinité ;
  - décret n° 82-79 du 25 janvier 1982 (JO du 26 janvier 1982, p. 373-374 ;
    `jorf_txt/JORF_19820126_21_col.txt`), art. 3 : Nice-I, II, III, VII, IX, X redéfinis, création
    de Nice-XII, XIII (Falicon, Saint-André, La Trinité, l'Ariane) et XIV ;
  - décret n° 85-143 du 31 janvier 1985 (JO du 1er février 1985, p. 1378 ;
    `jorf_txt/JORF_19850201_27_col.txt`), art. 1er et 2 : nouvelles limites de Nice-I, II, III ;
    l'est de l'avenue Sainte-Marguerite passe de Nice-XIV à Nice-X ;
  - décret du 19 janvier 1955 (JO du 21 janvier 1955, p. 807) : six cantons — **LU le 6 décembre
    2026** (PDF déposé par Adrien), texte dans `cartes/sorties/decoupes/06088_nice/decret_1955_01_19_jo_p807.txt` ;
    loi du 7 février 1919 (JO du 9 février 1919, Gallica `bpt6k6361179m`, vue 4) — **LUE le 6 décembre
    2026** sur l'image, `cartes/sorties/decoupes/06088_nice/loi_1919_02_07_jo.txt` ; décret impérial
    n° 8364 du 24 octobre 1860 (Bulletin des lois, 11e série, t. XVI, p. 960) — non lu.
- **Base** :
  - aucune fraction de Nice n'a de canton du 1973-09-23 au 1998-03-15 ; rien non plus de 1941 à
    1968 ;
  - Nice-5 et Nice-6 (1955) : aucune fraction de Nice de 1955 à 1973. L'unité 0632 existe de 1968
    à 1973, avec La Trinité, Saint-André-de-la-Roche et **Gourdon** (canton du Bar : à vérifier),
    sans fraction de la ville ; Falicon n'a aucun canton de 1955 à 1973 ;
  - Falicon, La Trinité et Saint-André sont sous 0643 (Nice-13) dès le 1973-09-23 : de 1973 à
    1982 le décret les met dans Nice-VII (0637) ; Nice-XIII n'est créé qu'en 1982 ;
  - `24984#0614` s'appelle « Nice-Est » de 1919 à 1941, de 1968 à 1973 et en 1998 : c'est Nice-1 ;
  - La Trinité est sous 0615 (« Nice-Ouest ») de 1860 à 1919 : à vérifier sur le décret de 1860.
- **À inscrire** :
  - de 1973-09-23 à 1982-03-14 : fractions #0617, #0632, #0633, #0637 à #0641 (Nice-IV à XI),
    et #0614 à #0616 (limites de 1955, non tracées) ; Falicon, Saint-André, La Trinité dans 0637 ;
  - de 1982-03-14 à 1998-03-15 : les quatorze fractions ; les trois communes dans 0643 ;
  - de 1955 à 1973 : Nice-5 et Nice-6 dans la ville, quand le décret de 1955 sera lu.
- **Tracé** (écrit le 9 octobre 2026 ; lignes communes répétées sous un identifiant par régime) :
  - `06088-1985-*` (22 lignes, 1985-03-10 → 2013) : CONFORME au 2000-01-01, 14 fractions ancrées ;
  - `06088-1982-*` (21 lignes, 1982-03-14 → 1985-03-10) : `--morceaux 14`, 14 ancres datées ;
  - `06088-1973-*` (14 lignes, 1973-09-23 → 1982-03-14) : `--morceaux 9 --vides-admis 1`, 8
    ancres ; les cantons 1, 2, 3 de 1955 restent soudés (1 064,5 ha), sans ancre ;
  - attribution fraction / canton d'après les noms de la base (« Nice 5e Canton » = 0632…) ;
    les communes de banlieue ne confirment que le XIII (0643) ;
  - lignes tracées par un plus court chemin PostGIS écrit pour Nice (hors dépôt), `trace_mixte()`
    rendant des lignes non simples ; rapport de chaque ligne dans sa note.
- **Écrit le 6 décembre 2026** : 1919-1941, cinq lignes `06088-1919-*` (paillon_bas, paillon,
  spine19, gairaut, vieuxnice), ancres datées, conforme au 1930-01-01 (Nice-1 56,7 ha, Nice-2 869,4,
  Nice-3 1 160,0, Nice-4 5 293,5). La loi du 7 février 1919, lue au JO ce jour, dit mot pour mot ce
  que disaient les pages Wikipédia. Restent à voir sur le plan : la place Bellevue prise pour la
  place Guynemer, et le chemin de grande communication n° 14 pris par l'avenue du Ray puis
  l'avenue de Gairaut et le chemin de la Serena (le décret de 1955 suit la même suite de voies).
- **À vérifier sur les plans des décrets** : le partage parc Liserb (VI) / Liserb supérieur (VII)
  à Cimiez, une trentaine d'hectares ; la part de Nice dans Nice-XIII, dont le texte ne donne
  aucune limite (257,7 ha : l'Ariane, l'hôpital Sainte-Marie, la bande route de Levens – Paillon) ;
  la limite sud de Nice-VI (voie ferrée selon 1973, retenu ; boulevard Raimbaldi et bas de
  l'avenue des Arènes à Nice-III selon le texte de 1982 recopié de 1955) ; l'avenue du
  Petit-Piol, introuvable (248 m en ligne droite, environ 3 ha).
- **Reste à tracer** : 1860-1919 (Est / Ouest) et 1955-1973 (six cantons), faute de texte.
- **6 décembre 2026, textes lus** :
  - **1919** : le JO dit mot pour mot ce que disaient les pages Wikipédia (Nice-1 : rive gauche du
    Paillon, rue en face du pont Garibaldi, place Garibaldi, rue Ségurane, place Bellevue, quai du Midi ;
    Nice-2 : le reste de la rive gauche et La Trinité-Victor ; Nice-3 : nord-est de la rive droite,
    place Masséna, avenues de la Gare, Malausséna, Borriglione, GC 14, Falicon et Saint-André ;
    Nice-4 : le reste de la rive droite). Rien n'empêche plus d'écrire les 5 lignes 1919-1941 déjà
    tracées (`cmd_1919.sh`). Art. 2 : La Trinité-Victor rattachée à la justice de paix Est.
  - **1955** : texte complet, six cantons, chacun par rues et numéros (pairs / impairs), canton 6
    compris (la mer, boulevard Gambetta impairs, boulevard de Cessole impairs, avenue de
    Saint-Sylvestre 2-26 et 21 à la fin, avenue du Ray 64-50, place Fontaine-du-Temple impairs, avenue
    et chemin de Gairaut impairs, côté gauche jusqu'à la limite de la commune, à l'ouest le Var). Le
    canton 5 prend La Trinité-Victor, Falicon et Saint-André. Plan annexé en teintes (2 rose, 3 jaune,
    4 vert, 5 bleu, 6 mauve). **Traçable** ; il faut pour l'écrire que la base ait six unités de 1955
    à 1973 (elle garde les quatre de 1919) : création d'unités, décision d'Adrien.

---


### 272. Nice 1860-1919 : le Paillon tracé, décret non lu

- **Source** : décret impérial n° 8364 du 24 octobre 1860 (Bulletin des lois, 11e série,
  t. XVI, p. 960), connu seulement par les pages Wikipédia « Canton de Nice-Est / Nice-Ouest » :
  Nice-Est rive gauche du Paillon, Nice-Ouest rive droite avec Saint-André, Falicon, La Trinité.
- **Base** : `24984#0614` (Est) et `#0615` (Ouest) de 1860 à 1919 ; La Trinité sous 0615.
- **À vérifier** : le texte du décret (Gallica ou Bulletin des lois), avant d'écrire. La loi de 1919
  (lue le 6 décembre 2026) dit « les deux cantons actuels de Nice Est et de Nice Ouest » et donne
  La Trinité-Victor à la justice de paix Est en 1919 : ce qui ne dit rien de 1860, mais rend
  vraisemblable une Trinité à l'Ouest avant 1919, comme la base.
- **Tracé, non écrit** : `cartes/sorties/decoupes/06088_nice/wkt/paillon_1860.wkt` (paillon_bas +
  paillon de 1919, 5 989 m), commande `cmd_1860.sh`, note `notes/1860_paillon.txt` ;
  conforme à blanc au 1900-06-01 (Est 926 ha, Ouest 6 454 ha).

## Rillieux-la-Pape (69286) et Sathonay (69292, 69293)

### 275. Le canton de Rillieux naît le 12 avril 1969, pas le 31 décembre 1967

- **Inscrit par `sql/villes.sql § 171` (7 décembre 2026)** : 6939 au 1969-04-20 pour Rillieux (`29181`), Crépieux-la-Pape (`11000`, que l'entrée omettait), Sathonay-Camp et Sathonay-Village ; du 1967-12-31 au 1969-04-20 à Montluel (0120) ou Trévoux (0134). Circonscriptions inchangées. Entrée close.

- **Source** : décret du 12 avril 1969 portant modification de limites cantonales et création d'un canton dans le
  département du Rhône (JO du 19 avril 1969, p. 3861 ; PDF déposé par Adrien le 6 décembre 2026, lu ce jour) :
  « les communes de Genay et Montanay sont rattachées au canton de Neuville-sur-Saône (arrondissement de Lyon). Il est
  créé un canton groupant les communes de Crépieux-la-Pape, Rillieux, Sathonay-Camp, Sathonay-Village (arrondissement de
  Lyon). Le chef-lieu de ce canton est fixé à Rillieux. » Rien sur les circonscriptions. La loi 67-1205 et le décret
  68-168 (déjà lus le 29 novembre) ne créent aucun canton.
- **Base** (lecture du 6 décembre) : Genay (`15247`) et Montanay (`23116`) à Trévoux (0134) jusqu'au 1969-04-20 puis à
  Neuville-sur-Saône (6925) : juste. Mais Rillieux (`29181`, Crépieux compris), Sathonay-Camp (`35434`) et
  Sathonay-Village (`35431`) sont à Rillieux-la-Pape (6939) **dès le 1967-12-31**, venant de Montluel (0120) et de
  Trévoux (0134).
- **À inscrire** : 6939 pour ces trois atomes à partir du 1969-04-20 seulement ; du 1967-12-31 au 1969-04-20, les
  laisser dans leur canton de l'Ain (Montluel pour `29181`, Trévoux pour les deux Sathonay), comme la base le fait
  déjà pour Genay et Montanay. Circonscriptions : Genay et Montanay passent en 69-07@1958 au 1969-04-20, les trois
  autres restent en 01-03@1958 jusqu'en 1973 ; l'incohérence n'est tranchée par aucun des trois textes.

## Fait

## Falaise (14258)

### 97. FAIT (10 octobre 2026, `sql/108`) — Falaise-Nord et Falaise-Sud étaient intervertis de 1815 à 1941 ; ligne écrite sur des indications de paroisses

- **Inscrit par `sql/villes.sql § 108`** : les 33 communes rurales échangent 1417 et 1418 sur 1815-1941 (66 lignes) ; les deux fractions gardent leur code (`13442#1417` dans 1417, le vrai Nord) et reçoivent 1941 → 1968 et 1973-09-23 → 1998-03-15. La ligne est désormais unique, `14258-1`, de 1815 à 2013, ancres non datées : `#1417` POINT(465870 6871680) (Saint-Laurent, coin nord-est), `#1418` POINT(466200 6870560) (Guibray).
- **Reste** : les deux faux transferts de `cantons/mouvements_cantonaux.csv` (l. 211-212) disparaîtront en rejouant `33` puis `72` ; 1941-1954 pour les 33 communes rurales viendra de `93` et `97` rejoués, qui s'arrêtaient sur le désaccord des deux bouts ; les questions de tracé ci-dessous (variante A, Frenaye, Ante, collation de Galeron et Langevin) restent ouvertes.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : arrêté du 6 brumaire an X (Bulletin des lois, 3e série, t. 4, n° 129, acte
  n° 986 ; Gallica, ark:/12148/bpt6k6566479p, vues 348-349 ; lu en OCR, à relire sur l'image) :
  1re partie = « sections de la Révolution et de Guibray » + Damblainville, Eraines,
  Fresné-la-Mère, La Hoguette, Ners, Perteville, Versainville, Villy ; 2e partie = « section de
  la Liberté » + Aubigny, Potigny, Soulangy… Conseil général, 28 août 1856 (Gallica,
  ark:/12148/bpt6k5715263q, vue 274) et décret du 27 novembre 1859 : 1re = Sud, 2e = Nord.
- **Base** : de 1815 à 1941, l'unité 1417 « Falaise-Nord » a les 8 communes de la 1re partie (le
  Sud) et 1418 « Falaise-Sud » les 27 de la 2e (le Nord) ; à partir de 1968 la base est juste
  (1417 = 27 communes). `cantons/mouvements_cantonaux.csv` l. 211-212 en fait deux transferts
  1940-1999 qui n'ont pas eu lieu. Fractions `13442#1417` et `13442#1418` sur 1815-1941,
  1968-1973-09-23 et 1998-03-15-2013.
- **À inscrire** : échanger 1417 et 1418 dans `membership` sur 1815-1941, pour les communes et
  pour les deux fractions ; retirer les deux faux transferts ; appartenances des deux fractions
  sur 1941-1968 et 1973-09-23 → 1998-03-15 (régime continu de 1801 à 2015, aucun acte connu).
- **Ligne Nord / Sud : écrite le 10 octobre 2026, à confirmer** (`14258-1`, 1815 → 2013, source `main` ; d'abord en deux lignes
  à ancres datées, réunies après `sql/108`). L'arrêté ne décrit pas les sections,
  mais Langevin (Recherches historiques sur Falaise, 1814, p. 191-192) et Galeron (Statistique
  de l'arrondissement de Falaise, t. 1, 1826, p. 309-312 ; archive.org
  `statistiquedela00desngoog`, Gallica ark:/12148/bpt6k57889311 ; **lus en OCR, à collationner
  sur l'image, pages comprises**) donnent les paroisses : 1re division (Sud) = la Trinité « à
  l'exception de tout le côté droit de la route de Caen » et Guibray « moins le quartier de la
  Frenaye », plus « une vingtaine de maisons » de Saint-Gervais (Grand'rue, rue du Campferme) ;
  2e division (Nord) = Saint-Gervais et Saint-Laurent. **Le partage n'est donc pas est / ouest**,
  comme cette entrée le disait : le Nord est le coin nord-est de la commune (324,8 ha), le Sud
  le reste (855,3 ha), et le Sud touche Noron, Saint-Martin-de-Mieux, Saint-Pierre-du-Bû et
  Aubigny, disposition que Galeron critique (p. 311-312). Les points triples
  Versainville / Aubigny et La Hoguette / Saint-Pierre-du-Bû ne sont pas des bouts de la ligne.
- **Tracé** : D658 (route de Caen depuis le point où elle quitte la limite d'Aubigny, avenue
  d'Hastings, rue de Caen) ; dans les murs, limite de paroisse prise à la lettre, Poissonnerie
  supposée aux Halles (rue du Camp-Ferme, rue de Nyon, rue des Halles, pied du rempart sud) ;
  rue Georges-Clemenceau jusqu'au square Louis-Liard ; côté est du parc de la Fresnaye ; l'Ante
  jusqu'à la limite Versainville / Eraines.
- **Variante A non retenue** : dans les murs, l'axe de la route royale (rue de Caen, place du
  Docteur-Paul-German, rue Georges-Clemenceau) : Nord 320,4 ha, Sud 859,7 ha, soit 4,4 ha et
  220 logements de moins au Nord. Elle colle mieux à la population de 2012 (INSEE : fraction
  Nord 987 habitants, Sud 7 426, soit 11,7 % ; logements BD TOPO au Nord : 17,1 % pour A, 22,2 %
  pour la ligne écrite), mais donne au Sud dix fois la « vingtaine de maisons » de Galeron. La
  ville close a été rebâtie après 1944 : aucun des deux contrôles n'est décisif. Géométrie de A
  gardée dans `cartes/sorties/decoupes/14258_falaise/hypA.wkt`.
- **Déductions à confirmer** : la borne est de la Frenaye (le texte dit « près de quatorze
  hectares », le parc BD TOPO en fait 21,6 : 7 ha d'incertitude ; la Ferme de la Vallée reste au
  Sud) ; l'Ante sur 760 m jusqu'au bord ; la validité de la limite de 1826 jusqu'en 2013 (aucun
  acte connu). À voir : cadastre napoléonien de Falaise (AD Calvados, 3 P, sections de la
  ville), délibération municipale de 1790 (AD 14, série L), plan de Gaudillère s'il existe.
- **Ancres datées, à reprendre quand l'inversion sera corrigée** : Sud POINT(466200 6870560)
  (Notre-Dame de Guibray) = `13442#1417` avant 1941, `13442#1418` ensuite ; Nord
  POINT(465870 6871680) (Saint-Laurent) = `#1418` avant 1941, `#1417` ensuite. Après correction :
  une seule ligne 1815-2013, `#1417` au nord-est, `#1418` au sud, ancres non datées.
- Aucun acte en 1973 ni en 1998 (contrôlé dans `cantons/`) : les trous 1941-1968 et
  1973-09-23 → 1998-03-15 des fractions sont des trous de la base.

## Aurillac (15014)

### 103. FAIT (10 octobre 2026, `sql/108`) — Aurillac de 1973 à 1985 : quatre cantons sans fraction, et des communes rurales sous le code du canton suivant

- **Inscrit par `sql/108`** : points 1 à 6 ci-dessous. Fractions Nord / Sud sur 1941 → 1973-09-23 (l'atome entier quitte Aurillac-Nord en 1968-1973), quatre fractions sur 1973-09-23 → 1985-03-10 ; Crandelles, Jussac, Naucelles, Teissières-de-Cornet passent de 1527 à 1502 jusqu'en 1985 ; Arpajon, Labrousse, Prunet, Vézac, Vezels-Roussy de 1526 à 1524 jusqu'en 1982 ; Reilhac (atome 28822, fondue dans Naucelles-Reilhac) posée dans 1502 de 1973 à 1985 ; noms de 1973, 1982 et 1985 dans `unit_version`. Les lignes `15014-1` à `-6` se tirent maintenant sur des fractions qui ont un canton.
- **Reste** : les trois points « À confirmer » en fin d'entrée (avenue de Tronquières, rue de Marmiesse, place Malhard).

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : décret n° 73-716 du 23 juillet 1973 (JO du 25 juillet 1973, p. 8078-8079,
  `jorf_txt/JORF_19730725_171_col.txt`, l. 1062-1105) : Aurillac-I à IV ; décret n° 82-51 du
  20 janvier 1982 (`jorf_txt/JORF_19820122_18_col.txt`, l. 189-226) : I-Nord, II-Ouest, III-Sud,
  Arpajon-sur-Cère ; décret n° 85-73 du 22 janvier 1985 (`jorf_txt/JORF_19850123_19_col.txt`,
  l. 3363-3424) : Jussac, Aurillac-I à IV. Le canton IV n'est redécrit ni en 1982 ni en 1985.
- **Base** : fractions `1915#1502` (Nord) et `1915#1503` (Sud) de 1815 à 1941 ; rien de 1941 à
  1968 ; atome entier 1915 dans Aurillac-Nord (1502) de 1968 au 1973-09-23 ; **aucune
  appartenance cantonale d'Aurillac du 1973-09-23 au 1985-03-10** ; quatre fractions `#1502`,
  `#1503`, `#1524`, `#1525` du 1985-03-10 à 2013. `unit_version` nomme encore 1502
  « Aurillac-Nord » et 1503 « Aurillac-Sud » de 1985 à 1999 ; 1524 et 1525 n'ont pas de version
  avant 1999.
- **À inscrire** :
  1. les fractions `1915#1502` (I), `#1503` (II), `#1524` (III), `#1525` (IV) du 1973-09-23 au
     1985-03-10 (les limites changent au 1982-03-14, pas les fractions) ;
  2. Crandelles, Jussac, Naucelles, Teissières-de-Cornet : sous 1527 (Jussac) dès le 1973-09-23,
     alors que Jussac n'est créé qu'en 1985 ; elles sont d'Aurillac-I (1502) de 1973 à 1985 ;
  3. Arpajon-sur-Cère, Labrousse, Prunet, Vézac, Vezels-Roussy : sous 1526 (Arpajon-sur-Cère)
     dès 1973, alors que ce canton date de 1982 ; elles sont d'Aurillac-III (1524) du 1973-09-23
     au 1982-03-14 ;
  4. Reilhac : dans aucun des cantons 1502, 1503, 1524 à 1527 entre 1973 et 1985 (le décret dit
     « Naucelles-Reilhac ») : à vérifier ;
  5. les noms : Aurillac-I à IV en 1973 ; I-Nord, II-Ouest, III-Sud en 1982 ; I à IV en 1985 ;
  6. 1941-1973 : fractions Nord / Sud en continu (régime de l'an X jusqu'au décret de 1973),
     à la place de l'atome entier au Nord en 1968-1973.
- **Lignes** (écrites le 10 octobre 2026, ancres datées, les mêmes points pour 1973, 1982 et
  1985 : `#1502` POINT(655300 6426200), `#1503` POINT(654300 6422900), `#1524`
  POINT(655950 6424500), `#1525` POINT(657400 6426700)) :
  - `15014-0`, 1815 → 1973-09-23 : limite Nord / Sud. Arrêté du 27 vendémiaire an X (Bulletin
    des lois, an X, n° 935 ; lu sur l'image par Adrien) : « partira du Palais-de-Justice,
    passera par la rue des Droits-de-l'Homme, la place, les rues des Pâtissiers, Forgerons, du
    Salut, du Rieux et la place Malhard ». Géométrie du canton IV de 1973 : mêmes communes
    rurales, et trois rues retrouvées (Salut, Forgerons, Rieu) sur la ligne ou à son contact ;
    cinq repères introuvables ; hors de la vieille ville, déduction. Ancres `#1502`
    POINT(657400 6426700), `#1503` POINT(654300 6422900). Nord 1 172,1 ha, Sud 1 747,3 ha ;
  - `15014-1` à `-3`, 1973-09-23 → 1982-03-14 (`--morceaux 4`) : I 250,5 ha, II 1 062,5,
    III 434,3, IV 1 172,1 ; **ne tirent rien tant que le point 1 n'est pas inscrit** ;
  - `15014-4` à `-6`, 1982-03-14 → 1985-03-10 (`--morceaux 4`) : I 245,3 ha, II 863,9, III 638,2,
    IV 1 172,1 ; même réserve ;
  - `15014-7` à `-9`, 1985-03-10 → 2013 : I 928,4 ha, II 333,7, III 485,1, IV 1 172,1 ; conforme
    à la base, et les contacts sont ceux que le décret nomme.
- **À confirmer** : la fin de la limite II / III de 1982. Le texte s'arrête à « avenue de
  Tronquières » sans « jusqu'à la limite de la commune » ; la ligne est prolongée dans l'axe sur
  1 306 m. L'autre lecture (arrêt au bout de l'avenue, raccord de 289 m vers l'est) donnerait
  37,9 ha de plus au II, sans habitation ; sa géométrie est dans
  `cartes/sorties/decoupes/15014_aurillac/15014-6_variante_texte.wkt`. Seul le plan annexé au décret
  82-51 trancherait. À confirmer aussi : la rue de Marmiesse de 1973 prolongée par le chemin du
  Bousquet (993 m) ; le « chemin du cimetière » pris sur la D453 ; la place Malhard et le
  Palais-de-Justice de 1801, si quelqu'un sait où ils étaient.

## Saint-Flour (15187)

### 104. FAIT (10 octobre 2026, `sql/108`) — Saint-Flour-Nord et Saint-Flour-Sud : deux fractions en continu de l'an X à 2015

- **Inscrit par `sql/108`** : les deux fractions sur 1941 → 1985-03-10 ; l'atome entier 31781 quitte Saint-Flour-Nord sur 1968 → 1973-09-23.
- **Reste** : la divergence Légifrance / Wikipédia sur le décret de 2014, et un texte ancien qui bornerait le Faubourg et la Ville.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : arrêté du 27 vendémiaire an X (Bulletin des lois, an X, 1er semestre, n° 935,
  p. 209 et suiv., Gallica ark:/12148/bpt6k6566479p/f229 ; lu sur l'image par Adrien) : « Le
  premier, dit du Nord, comprendra le territoire proprement appelé Faubourg de Saint-Flour. […]
  Le deuxième, dit du Sud, comprendra le territoire proprement appelé la Ville de Saint-Flour. »
  `cantons/chronologie_cantonale.csv` : aucun acte sur Saint-Flour entre 1801 et 2014. INSEE,
  populations légales du Cantal : fractions Saint-Flour-Nord et -Sud publiées jusqu'au
  1er janvier 2014.
- **Base** : `31781#1519` (Nord) et `31781#1520` (Sud) de 1815 à 1941 et du 1985-03-10 à 2013 ;
  atome entier 31781 dans Saint-Flour-Nord de 1968 au 1973-09-23 ; aucun canton pour la ville de
  1941 à 1968 ni du 1973-09-23 au 1985-03-10.
- **À inscrire** : les deux fractions en continu de 1815 à 2013. La date du 1985-03-10 n'a
  aucun décret derrière elle pour Saint-Flour, et l'atome entier au Nord en 1968-1973 est un
  artefact du COG (une commune, un code canton).
- **Ligne** : `15187-1`, 1815 → 2013, source `iris`, écrite le 10 octobre 2026 ; ancres non
  datées `31781#1519` POINT(707634 6436193), `31781#1520` POINT(704182 6436639). L'attribution
  vient du texte (faubourg au Nord, ville haute au Sud) ; le tracé est la limite des deux IRIS
  INSEE « Nord » et « Sud » (38,4 % de la population au Nord pour les IRIS de 2012-2013 comme
  pour les fractions cantonales de 2011, sans millésime commun). Nord 1 663,7 ha, Sud
  1 041,1 ha. Le partage du territoire rural ne vient que des IRIS : hypothèse avant 1999.
- **À part** : pour le décret n° 2014-149 (Saint-Flour-1 et -2, 2015), Légifrance met
  Saint-Flour-1 « à l'ouest » de la ligne et Wikipédia « à l'est » : à corriger d'un côté ou de
  l'autre. Sa ligne, tracée pour comparaison, diffère de la limite IRIS de 81 ha
  (`cartes/sorties/decoupes/15187_saint-flour/h2014.wkt`).

## Angoulême (16015)

### 77. FAIT (10 octobre 2026, `sql/109`) — Angoulême de 1941 à 1982 : les deux fractions absentes, l'atome entier dans Angoulême-2 en 1968-1973

- **Inscrit par `sql/villes.sql § 109`** : `853#1602` et `853#1603` sur 1941 → 1982-03-14 (l'atome entier quitte 1603 en 1968-1973) ; noms Angoulême-Ville-I et -Ville-II de 1973 à 1982, Angoulême-Est (1602), -Nord (1603) et -Ouest (1634) dès le 1982-03-14. La ligne `16015-1` (1876-1982) se tire maintenant jusqu'en 1982.
- **Régime de 1982 tracé le même jour** (décret n° 82-25, `jorf_txt/JORF_19820116_13_col.txt`, l. 938-990), ancres datées 1982-03-14 → 2013 : `16015-2` Nord / Ouest (la Charente, son bras sud jusqu'au pont de Saint-Cybard, avenue de Cognac, rues Léonard-Jarraud et de la Corderie), `16015-3` Ouest / Est (rues de Montmoreau, de la Quintinie, de Clérac à Sillac, Pierre-Grenet, voie de l'Europe, puis une droite de 916 m jusqu'au carrefour du boulevard de Bigorre et de la rue du Petit-Montbron, et 133 m jusqu'au bord), `16015-4` Nord / Est (avenue Gambetta, boulevards de la République, René-Chabasse, Liédot, Chanzy). Ouest 1 038,8 ha, `#1634` POINT(476911 6509218) ; Est 648,4 ha, `#1602` POINT(479300 6508700) ; Nord 483,8 ha, `#1603` POINT(479658 6510400). Populations estimées 15 371, 12 666 et 13 973 pour 14 917, 12 869 et 13 990 à l'INSEE (fractions cantonales, 2011).
- **Reste** : (a) « le prolongement de la rue Pierre-Grenet jusqu'à la limite » est lu par le décret n° 2014-195 du 20 février 2014 (Légifrance, JORFTEXT000028638343, art. 2 : « ligne droite dans le prolongement de la rue Pierre-Grenet jusqu'à l'intersection du boulevard de Bigorre et de la rue du Petit-Montbron, chemin des Eaux-Claires au pont Valto ») : un texte d'un autre régime, qui diffère en amont ; les deux autres lectures (droite dans l'axe de la rue, 34 ha vides de moins à l'Ouest ; voie de l'Europe vers le sud, `cartes/sorties/decoupes/16015_angouleme/B_sud.wkt`, 58 ha de plus et 700 habitants d'écart avec l'INSEE) sont dans la note ; le plan annexé au décret de 1982 trancherait ; (b) « l'Anguienne depuis son embouchure jusqu'au pont de Saint-Cybard » prise pour le bras sud de la Charente ; (c) **1815-1876 reste sans coupe** : il faut le texte d'avant 1876 (arrêté de l'an X, décret du 16 mai 1863 « Fix. limites Angoulême-1 et 2 », ou Gaudillère) ; (d) le sens de la Charente et l'attribution 1er / 2e de la ligne `16015-1`, toujours déduits.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** :
  - Gaudillère, extrait donné par Adrien le 4 octobre 2026 (1876-1919) : « charente, pont
    saint-cybard, avenue de cognac, rues L.Jarraud, de la corderie, montmoreau, avenue de navarre » ;
  - `cantons/chronologie_cantonale.csv` : 16 mai 1863, « Fix. limites Angoulême-1 et 2 » ;
  - décret n° 73-654 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164.txt`) :
    Angoulême-Ville-I et Angoulême-Ville-II = « la portion de territoire de la ville d'Angoulême
    comprise dans l'ancien premier (deuxième) canton » ; les communes rurales vont à La Couronne,
    Ruelle et Soyaux ;
  - décret n° 82-25 du 15 janvier 1982 (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`) :
    Angoulême-Nord, Est et Ouest.
- **Base** :
  - 1870-1941 : `853#1602` Angoulême-1, `853#1603` Angoulême-2 ;
  - 1941-1968 : rien ;
  - 1968-1973 : **l'atome entier `853` dans 1603 (Angoulême-2)** ;
  - 1973-1982 : rien (Angoulême-Ville-I et Ville-II absents) ;
  - à partir du 14 mars 1982 : `#1602`, `#1603`, `#1634`, nommés Angoulême-1 et 2 jusqu'en 1999
    (`unit_version` n'a « Angoulême-Est », « Nord » et « Ouest » qu'à partir de 1999).
- **À inscrire** :
  - les deux fractions `853#1602` et `853#1603` de 1941 à 1973, à la place de l'atome entier ;
  - de 1973 à 1982, les deux mêmes parts de ville sous Angoulême-Ville-I et Ville-II (même limite) ;
  - les noms Angoulême-Est, Nord et Ouest dès le 14 mars 1982.
- **Tracé** :
  - `16015-1` : la Charente en aval du pont Saint-Cybard, puis avenue de Cognac, rues
    Léonard-Jarraud, de la Corderie, de Montmoreau, avenue de Navarre ; du 1er janvier 1876 au
    14 mars 1982 ; ancres datées `853#1602` POINT(476911 6509218), 1 287,6 ha, et `853#1603`
    POINT(479658 6509101), 883,4 ha. Elles joueront en 1941-1982 quand les appartenances seront
    inscrites.
  - Sens de la Charente (aval) et prolongement au-delà de 1919 : déductions, à confirmer par
    Adrien ; 1870-1876 reste sans coupe.
  - Reste à tracer : les limites du décret 82-25 (1982-2013).

## Oyonnax (01283)

### 3. FAIT (11 octobre 2026, `sql/112`) — Oyonnax-Nord et Oyonnax-Sud commencent en 1998 dans la base, en 1982 dans le JO

- **Inscrit par `sql/villes.sql § 112`** : la ville entière dans 0123 du 1973-09-23 au 1982-03-14, puis `25988#0123` et `25988#0141` jusqu'au 1998-03-15 ; Bellignat, Groissiat, Martignat et Géovreisset dans 0123 puis 0141 aux mêmes dates. Date retenue : 1982-03-14, celle des communes rurales du canton et de la ligne `01283-1` (tirée au 1990-01-01 : Nord 1 761 ha, Sud 1 845 ha).
- **Reste** : le JO écrit « Géovreissiat » (01170, canton de Nantua) ; c'est Géovreisset (01171, limitrophe d'Oyonnax) que le COG met dans Oyonnax-Sud, et c'est elle qui est inscrite — à confirmer sur un rectificatif ; la date 1984-12-24 de la chronologie cantonale reste sans texte.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 82-77 du 25 janvier 1982 (JO du 26 janvier 1982, art. 2).
- **Base** : fractions `25988#0123` (Nord) et `25988#0141` (Sud) à partir du **1998-03-15**.
  L'atome entier 25988 est dans 0123 jusqu'au 1973-09-23, puis dans rien. La chronologie
  cantonale (`cantons/chronologie_cantonale.csv`) donne une troisième date : 1984-12-24.
- **À inscrire** :
  - 25988 dans 0123 (Oyonnax, non divisé) de 1973-09-23 à 1982-01-26 ;
  - les deux fractions de **1982-01-26** à 1998-03-15 ;
  - communes rurales : Nord = Dortan, Arbent, Belleydoux, Échallon ; Sud = Martignat,
    Groissiat, Bellignat, Géovreissiat.
- **Ligne** : `01283-1` vaut depuis le 1982-03-14. Si l'inscription retient le 1982-01-26, avancer
  la ligne à la même date (comme Bourg), pour que les deux régimes s'enchaînent.
- **Noté, sans suite** : le décret du 17 décembre 1996 (JO du 24 décembre 1996) échange
  2 a 7 ca et 1 a 60 ca entre Oyonnax et Arbent.

## Troyes (10387)

### 8. FAIT (11 octobre 2026, `sql/112`) — Les sept cantons de 1973 n'ont pas de fraction de Troyes avant 1988

- **Inscrit par `sql/villes.sql § 112`** : les sept fractions du 1973-09-23 au 1988-09-25 ; communes lues au décret 73-652 : Saint-Parres-aux-Tertres (1022), Villeloup (1029), Laines-aux-Bois, Saint-André-les-Vergers, Saint-Germain (1031), Bréviandes, Saint-Julien-les-Villas, Rosières (1032). Tirée au 1980-01-01 : sept morceaux, 1 329,1 ha.
- **Reste** : les trois fractions de 1941 à 1968 ; la chronologie (1985 pour 1973) ; la cible d'avant 1856 ; l'échange de 1986 dans l'ANR ; les deux points à vérifier sur le plan.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-652 du 13 juillet 1973 (JO du 17 juillet 1973, p. 7702-7703), art. 1er à 3 ;
  `jorf_txt/JORF_19730717_164_col.txt` ; `cantons/communes_coupees_1973_1984.csv`. Sept cantons
  Troyes-I à VII par division des trois anciens. Le décret n° 85-71 du 22 janvier 1985 (JO du
  23 janvier 1985) ne change rien dans Troyes (canton de La Chapelle-Saint-Luc seul, point 85).
- **Base** : les fractions `38334#1022`, `#1023`, `#1024` s'arrêtent au 1973-09-23 ; les sept
  fractions `#1022`, `#1023`, `#1024`, `#1029`, `#1030`, `#1031`, `#1032` ne commencent qu'au
  1988-09-25 (date COG). Entre les deux, la ville n'a aucun canton, alors que les communes
  rurales sont bien dans 1022, 1023 et 1029 dès le 1973-09-23. Aucune appartenance non plus de
  1941 à 1968.
- **À inscrire** : les sept fractions du 1973-09-23 au 1988-09-25, sous les mêmes unités :
  1022 = Troyes-I, 1023 = Troyes-II, 1024 = Troyes-III, 1029 = Troyes-IV, 1030 = Troyes-V,
  1031 = Troyes-VI, 1032 = Troyes-VII (correspondance établie par les communes de banlieue de
  1990). Attention : `#1022`, `#1023`, `#1024` ne désignent pas le même secteur avant et après
  1973 (Troyes-2 d'avant 1973 est l'ouest, Troyes-II d'après 1973 le nord-est).
- **Chronologie fausse** : `cantons/chronologie_cantonale.csv` date du 1985-01-22 la création de
  Troyes-3 à 7 ; c'est 1973 (déjà dit au point 85).
- **Cible avant 1856** : l'ANR de 38334 passe de 1 033,6 ha à 1 329,1 ha au 1856-01-01 (l'ouest,
  295 ha). Aucun atome ne couvre ce territoire avant 1856 : commune annexée à retrouver, avec
  son canton.
- **Échange de 1986 absent de l'ANR** : décret du 24 juin 1986 (JO du 28 juin 1986,
  `jorf_txt/JORF_19860628_149_col.txt`), 1 ha 20 a 16 ca de Saint-Julien-les-Villas (Troyes-VII)
  rattachés à Troyes (Troyes-V). Un seul état ANR 1856-2020.
- **Tracé** (écrit le 9 octobre 2026) : lignes `10387-1` à `-3` avancées à 1815 (1815-01-01 →
  1973-09-23), ancres datées `#1022` (780693.65 6800566.03), `#1023` (779547 6802204), `#1024`
  (780110.6 6798429.39) ; lignes `10387-4` à `-10` (1973-09-23 → 2013-01-01), ancres datées
  `#1022` (781471 6799542), `#1023` (780812 6801151), `#1024` (778310 6800755), `#1029`
  (779163 6801593), `#1030` (780528 6798937), `#1031` (779733 6798179), `#1032`
  (780119 6797503). Conforme en 1815, 1856, 1972, 1988 et 2005 ; les ancres de 1973 joueront
  dès 1973 le jour où les appartenances seront inscrites.
- **À vérifier sur le plan du décret** : le bout de la rue du Grand-Véon (nord retenu : Troyes-II
  borde alors Saint-Parres, canton I, sur 1 159 m) ; le bassin du canal entre les quais La
  Fontaine et du Comte-Henri (2,1 ha, donné à Troyes-V sur une seule ligne).

## Soissons (02722)

### 9. FAIT (11 octobre 2026, `sql/112`) — Le nom de Soissons-Nord de 1973 à 1999

- **Inscrit par `sql/villes.sql § 112`** : le nom « Soissons-Nord » pour 0231 du 1973-09-23 au 1999-01-01.
- **Reste** : rien.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-712 du 23 juillet 1973 (JO du 25 juillet 1973), article 5 remplacé
  par le décret n° 73-826 du 18 août 1973 (JO du 19 août 1973) : « Soissons-Nord » et
  « Soissons-Sud ».
- **Base** : les appartenances sont justes (`36448#0231` et `#0241` depuis le 1973-09-23). Mais
  `unit_version` nomme 0231 « Soissons » de 1973 à 1999, et « Soissons-Nord » seulement à partir
  de 1999.
- **À inscrire** : le nom « Soissons-Nord » pour 0231 à partir du 1973-09-23.
- Aucune ligne n'en dépend : `02722-1` est posée et conforme.

## Laon (02408)

### 11. FAIT (11 octobre 2026, `sql/112`) — Le nom de Laon-Nord de 1973 à 1999

- **Inscrit par `sql/villes.sql § 112`** : le nom « Laon-Nord » pour 0218 du 1973-09-23 au 1999-01-01.
- **Reste** : rien (l'entrée 10, l'échange de 1997, n'est pas faite).

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-712 du 23 juillet 1973 (JO du 25 juillet 1973, art. 3) :
  « Laon-Nord » et « Laon-Sud ».
- **Base** : `unit_version` nomme 0218 « Laon » de 1973 à 1999 (même cas que Soissons, point 9).
- **À inscrire** : le nom « Laon-Nord » pour 0218 à partir du 1973-09-23.

## Saint-Quentin (02691)

### 12. FAIT (11 octobre 2026, `sql/112`) — Le nom de Saint-Quentin-Centre de 1973 à 1999 — et une règle générale probable

- **Inscrit par `sql/villes.sql § 112`** : le nom « Saint-Quentin-Centre » pour 0228 du 1973-09-23 au 1999-01-01.
- **Reste** : la règle générale : `unit_version` n'a rien entre 1941 et 1999 pour ces unités, et c'est `unit.nom` (le nom de 1940) qui s'affiche. À vérifier sur toute la France.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-826 du 18 août 1973 (JO du 19 août 1973), article 4 :
  Saint-Quentin-Centre, -Nord, -Sud.
- **Base** : 0228 s'appelle « Saint-Quentin » de 1973 à 1999, et « Saint-Quentin-Centre »
  seulement ensuite. Les appartenances des trois fractions sont justes depuis le 1973-09-23.
- **Constat général** : troisième cas dans l'Aisne après Soissons (point 9) et Laon (point 11).
  Pour chaque canton dédoublé en 1973, l'unité qui garde le numéro de l'ancien canton garde aussi
  son ancien nom jusqu'en 1999. C'est probablement systématique (`unit_version` alimenté par le
  COG 1999). À vérifier sur toute la France avant de corriger au cas par cas.

## Vichy (03310)

### 13. FAIT (11 octobre 2026, `sql/112`) — Vichy-Nord et Vichy-Sud de 1973 à 1985 : absents, et leurs communes mal rangées

- **Inscrit par `sql/villes.sql § 112`** : `39750#0329` et `39750#0330` du 1973-09-23 au 1985-03-10 ; Abrest, Saint-Yorre et Le Vernet passent de 0335 à 0330 sur la même période (6 lignes). La ligne `03310-2` se tire avec les ancres non datées déjà posées (1980-01-01 : Nord 357 ha, Sud 233 ha) : aucune ancre à ajouter.
- **Reste** : le nom « Vichy-Nord » pour 0329 dès 1973 ; la date 1982-01-15 de la chronologie.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** :
  - décret n° 73-713 du 23 juillet 1973 (JO du 25 juillet 1973) : Vichy-Nord (partie de la ville
    seule) et Vichy-Sud (Abrest, Saint-Yorre, Le Vernet et le reste de la ville) ;
  - décret n° 85-82 du 23 janvier 1985 (JO du 24 janvier 1985), qui les remplace : Vichy-Nord et
    Vichy-Sud ne gardent que la ville, et Abrest, Saint-Yorre et Le Vernet passent à Cusset-Sud.
- **Base** :
  - fractions `39750#0329` et `#0330` seulement à partir du **1985-03-10** ; l'atome entier
    39750 n'a aucun canton de 1973-09-23 à 1985 ;
  - Abrest et Le Vernet sont dans **0335 Cusset-Sud dès 1973-09-23**, alors que ce canton est créé
    en 1985 : ils devraient être dans 0330 Vichy-Sud de 1973 à 1985 (Saint-Yorre à vérifier) ;
  - la chronologie cantonale date le dédoublement du 1982-01-15, sans texte à l'appui : c'est le
    décret de Montluçon (82-22) du même jour.
- **À inscrire** :
  - les deux fractions de Vichy de 1973-09-23 à 1985-03-10 ;
  - Abrest, Le Vernet (et Saint-Yorre) dans 0330 sur la même période.
- **Déjà prêt** : ligne `03310-2` (1973-09-23 → 1985-03-10), rangée sans ancre. Ancres à poser :
  Nord `POINT(732378 6559673)`, Sud `POINT(733365 6557954)`. La ligne `03310-1` (1985-2013) est
  posée et conforme.

## Briançon (05023)

### 16. FAIT (11 octobre 2026, `sql/112`) — Briançon-Nord et Briançon-Sud de 1973 à 1982, et Puy-Saint-Pierre compté deux fois de 1974 à 1988

- **Inscrit par `sql/villes.sql § 112`** : `5879#0506` et `5879#0525` du 1973-09-23 au 1982-03-14 (tirée au 1975-01-01 : Nord 1 475 ha, Sud 2 136 ha, Puy-Saint-Pierre comprise).
- **Reste** : le double compte de Puy-Saint-Pierre de 1974 à 1988, à trancher ; le nom « Briançon-Nord » pour 0506 dès 1973.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-651 du 13 juillet 1973 (JO du 17 juillet 1973), art. 1er :
  Briançon-Nord (Névache, Val-des-Prés, Montgenèvre et le nord de la ville), Briançon-Sud
  (Puy-Saint-André, Puy-Saint-Pierre, Villar-Saint-Pancrace, Cervières et le reste de la ville).
  Aucun texte ne change la limite ensuite.
- **Base** :
  - l'atome entier 5879 est dans 0506 jusqu'au 1973-09-23. Les fractions `5879#0506` et
    `#0525` ne commencent qu'au **1982-03-14** : **de 1973 à 1982, la ville n'a aucun canton**,
    alors que les communes rurales (Puy-Saint-Pierre dans 0525, par exemple) en ont un dès 1973 ;
  - 0506 s'appelle « Briançon » jusqu'en 1999, et « Briançon-Nord » seulement ensuite : même
    cas que les points 9, 11, 12 et 15 ;
  - Puy-Saint-Pierre a été réunie à Briançon du 1er juin 1974 au 1er janvier 1989 (INSEE). La
    cible de Briançon l'inclut de 1974-01-01 à 1988-01-01 (ANR), et l'atome de Puy-Saint-Pierre
    garde son appartenance à 0525 sur la même période. **L'ancienne commune est donc tirée deux
    fois** : comme atome propre et dans la fraction Sud de Briançon. Les deux sont dans 0525, si
    bien que la carte des cantons n'est pas fausse. Mais l'aire de 0525 compte deux fois environ
    740 ha. À trancher : retirer l'atome pendant la fusion, ou borner la cible de Briançon.
- **À inscrire** : les deux fractions de Briançon de 1973-09-23 à 1982-03-14.
- **Déjà prêt** : la ligne `05023-1` (1973-09-23 → 2013) et ses ancres (Nord
  `POINT(987500 6431000)`, Sud `POINT(988400 6427500)`) couvrent déjà le trou. Les ancres de
  1982 jouent, parce que leur appartenance chevauche la période de la ligne. La ligne `05023-2`
  (1974-01-01 → 1988-01-01) suit l'ancienne limite de Puy-Saint-Pierre pendant la fusion.

## Digne-les-Bains (04070)

### 18. FAIT (11 octobre 2026, `sql/112`) — Digne de 1973 à 1988 : la ville et Digne-Est absentes, Digne-Ouest présent

- **Inscrit par `sql/villes.sql § 112`** : `11835#0408` et `11835#0431` du 1973-09-23 au 1988-09-25 ; Entrages, La Robine-sur-Galabre et Marcoux dans 0408 sur la même période. Tirée au 1980-01-01 (Est 3 587 ha, Ouest 7 383 ha) et au 1986-06-01 (5 442 et 5 528 ha).
- **Reste** : le nom « Digne-Est » pour 0408 dès 1973 ; Marcoux de 1955 à 1973 (trou général) ; la date de la chronologie.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** :
  - décret n° 73-714 du 23 juillet 1973 (JO du 25 juillet 1973), art. 1er : Digne-Est (Entrages,
    Les Dourbes, Marcoux, La Robine-sur-Galabre et l'est de la ville) et Digne-Ouest (onze
    communes et l'ouest de la ville) ;
  - décret n° 85-127 du 29 janvier 1985 (JO du 30 janvier 1985), art. 2 : une portion de la ville
    passe de Digne-Ouest à Digne-Est. La chronologie cantonale date ce changement du « 20.2.1986
    (fix. limites) » ; comme pour Manosque (point 17), le décret de ce jour-là ne concerne pas
    Digne.
- **Base** :
  - l'atome 11835 est dans 0408 jusqu'au 1973-09-23. Les fractions `#0408` et `#0431` ne
    commencent qu'au **1988-09-25** : de 1973 à 1988, **la ville n'a aucun canton** ;
  - **Digne-Ouest est complet** : Aiglun, Champtercier, Le Chaffaut-Saint-Jurson et Thoard sont
    dans 0431 dès le 1973-09-23 ;
  - **Digne-Est ne l'est pas** : Entrages, La Robine-sur-Galabre et Marcoux n'ont aucun canton de
    1973-09-23 à 1988-09-25 ;
  - 0408 s'appelle « Digne » jusqu'en 1999, et non « Digne-Est » : septième cas de la règle du
    point 12 ;
  - Les Dourbes, réunie à Digne le 1er mars 1974, est déjà dans la cible de Digne en 1973
    (même cas que Romette à Gap, point 15).
- **À inscrire** :
  - les fractions de Digne-Est (0408) et Digne-Ouest (0431) de 1973-09-23 à 1988-09-25 ;
  - Entrages, La Robine-sur-Galabre et Marcoux dans 0408 sur la même période.
- **Déjà prêt** :
  - `04070-1` (1985-03-10 → 2013), ancrée. Elle couvre déjà 1985-1988.
  - `04070-2` (1973-09-23 → 1985-03-10), rangée sans ancre. Ancres à poser : Est
    `POINT(962000 6338000)`, Ouest `POINT(956300 6339400)`.

## Cusset (03095)

### 19. FAIT (11 octobre 2026, `sql/112`) — Le canton de Cusset de 1973 à 1985 : la ville et quatre communes sans canton

- **Inscrit par `sql/villes.sql § 112`** : l'atome 11413, Busset, Mariol, Molles et La Chapelle dans 0306 du 1973-09-23 au 1985-03-10 (La Chapelle était bien dans 0306 jusqu'en 1955).
- **Reste** : La Chapelle de 1955 à 1973 (trou général) ; le nom « Cusset-Nord » pour 0306 dès 1985.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 85-82 du 23 janvier 1985 (JO du 24 janvier 1985), art. 1er : Cusset,
  Vichy-Nord et Vichy-Sud sont remplacés par Cusset-Nord, Cusset-Sud, Vichy-Nord et Vichy-Sud.
  Avant 1985, Cusset est une commune entière du canton de Cusset (0306), non coupée.
- **Base** :
  - l'atome entier 11413 (Cusset) n'a **aucun canton de 1973-09-23 à 1985-03-10**. Il est
    pourtant dans 0306 avant et, par ses fractions, après ;
  - Busset, Mariol et Molles n'ont aucun canton sur la même période, alors que Bost et les deux
    Creuzier sont bien dans 0306. La Chapelle n'en a aucun avant 1985 ;
  - Abrest, Le Vernet et Saint-Yorre sont dans 0335 dès 1973 : voir le point 13 ;
  - 0306 s'appelle « Cusset » jusqu'en 1999, et « Cusset-Nord » seulement ensuite : huitième cas
    de la règle du point 12.
- **À inscrire** : l'atome 11413, Busset, Mariol, Molles et La Chapelle dans 0306, de 1973-09-23
  à 1985-03-10 (La Chapelle : vérifier son canton d'avant 1973).
- **Déjà prêt** : la ligne `03095-1` (1985-03-10 → 2013), ancrée et conforme. Elle part
  exactement du bout de la ligne de Vichy `03310-1` sur la limite des deux communes.

## Creil (60175)

### 30. FAIT (11 octobre 2026, `sql/112`) — Creil-Nogent-sur-Oise et Creil-Sud de 1973 à 1998 : absents

- **Inscrit par `sql/villes.sql § 112`** : `10978#6011` et `10978#6038` du 1973-09-23 au 1998-03-15 ; Nogent-sur-Oise et Villers-Saint-Paul dans 6011 sur la même période ; le nom « Creil-Nogent-sur-Oise » pour 6011 du 1973-09-23 au 1999-01-01.
- **Reste** : Villers-Saint-Paul de 1955 à 1973 (trou général).

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-668 du 13 juillet 1973 (JO du 17 juillet 1973), art. 2. Le canton de
  Creil est divisé en quatre : Creil-Nogent-sur-Oise (Nogent-sur-Oise, Villers-Saint-Paul et la
  ville au nord de l'Oise), Creil-Sud (la ville au sud de l'Oise), Montataire, Chantilly.
- **Base** :
  - jusqu'au 23 septembre 1973 : l'atome entier `10978` dans 6011 « Creil » ;
  - de 1973 à 1998 : rien, ni pour la ville, ni pour Nogent-sur-Oise et Villers-Saint-Paul ;
  - à partir du 15 mars 1998 : `10978#6011` (nommé « Creil » jusqu'en 1999, puis
    « Creil-Nogent-sur-Oise ») et `10978#6038` Creil-Sud.
- **À inscrire** : les deux fractions, ainsi que Nogent-sur-Oise et Villers-Saint-Paul, à partir du
  23 septembre 1973 ; le nom Creil-Nogent-sur-Oise pour 6011 dès 1973.
- **Tracé** : `60175-1` (l'Oise, bras principal ; l'île Saint-Maurice au Sud, précision
  d'Adrien), du 23 septembre 1973 au 1er janvier 2013, avec des ancres datées. Elles jouent déjà
  sur 1973-1998 par la règle du chevauchement.

## Mayenne (53147)

### 36. FAIT (11 octobre 2026, `sql/112`) — Mayenne de 1941 à 1992 : l'atome entier dans l'Ouest, puis rien

- **Inscrit par `sql/villes.sql § 112`** : `21721#5320` et `21721#5321` du 1941-01-01 au 1992-03-22 ; l'atome entier 21721 quitte Mayenne-Ouest sur 1968 → 1973-09-23.
- **Reste** : rien.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : Gaudillère, extrait donné par Adrien le 27 septembre 2026 : « la Mayenne » sépare
  Mayenne-Est et Mayenne-Ouest. La chronologie donne ces deux cantons depuis le 16 mars 1802, sans
  changement ensuite.
- **Base** :
  - 1870-1941 et 1992-2013 : `21721#5320` Est, `21721#5321` Ouest ;
  - 1968-1973 : **l'atome entier `21721` dans Mayenne-Ouest** ;
  - 1973-1992 : rien.
- **À inscrire** : les deux fractions de 1941 à 1992, à la place de l'atome entier en 1968-1973.
- **Tracé** : `53147-1` (la Mayenne), du 16 mars 1802 au 1er janvier 2013, avec des ancres datées.
  Elles jouent aussi sur 1973-1992.

## La Roche-sur-Yon (85191)

### 48. FAIT (11 octobre 2026, `sql/112`) — La Roche-sur-Yon : le nom du canton Nord de 1973 à 1999

- **Inscrit par `sql/villes.sql § 112`** : le nom « La Roche-sur-Yon-Nord » pour 8523 du 1973-09-23 au 1999-01-01.
- **Reste** : rien.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret 73-773 du 2 août 1973 (JO du 4 août), qui crée La Roche-sur-Yon-Nord et
  La Roche-sur-Yon-Sud.
- **Base** : `29394#8523` porte le nom « La Roche-sur-Yon » de 1973 à 1999, puis
  « Roche-sur-Yon-Nord » ; `#8531` porte « Roche-sur-Yon-Sud » dès 1973.
- **À inscrire** : nommer l'unité 8523 « La Roche-sur-Yon-Nord » dès le 23 septembre 1973.
- **Tracé** : `85191-1`, de 1973 à 2013, conforme.

## Poitiers (86194)

### 49. FAIT (11 octobre 2026, `sql/112`) — Poitiers : Nord et Sud de 1941 à 1973

- **Inscrit par `sql/villes.sql § 112`** : `27358#8621` et `27358#8622` du 1941-01-01 au 1973-09-23 ; l'atome entier 27358 quitte Poitiers-Sud sur 1968 → 1973-09-23.
- **Reste** : le régime de 1973-1982 (Poitiers-1 à 5) : la base ne reprend qu'au 1982-03-14, avec sept cantons.
- **15 décembre 2026** : les sept cantons de 1982-2013 sont tracés et écrits sur le décret 82-94 (JO du 28 janvier 1982,
  `jorf_txt/JORF_19820128_23_col.txt`) : `86194-1982-A` à `-K`, ancres datées 1982-2013. Les fractions `27358#8621` et
  `#8622` (I et II de 1982, d'après Migné-Auxances et Buxerolles) n'ont pas de nom dans `unit_version` de 1941 à 1999 ; les
  ancres les étiquettent « Poitiers-Nord » et « Poitiers-Sud » : nommer Poitiers-I et Poitiers-II sur [1982-03-14, 1999-01-01)
  (et III à VII pour 8633-8637, sans nom avant 1999). Le régime de 1973 (décret 73-676, `jorf_txt/JORF_19730717_164_col.txt`,
  cinq cantons) reste à inscrire et à tracer.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : chronologie p. 821 : limites de Poitiers-Nord et Poitiers-Sud fixées le 16 avril
  1862 ; Poitiers-1 à 5 créés le 13 juillet 1973.
- **Base** :
  - `27358#8621` Nord et `#8622` Sud de 1870 à 1941 ;
  - de 1968 à 1973, l'atome entier `27358` dans le Sud ;
  - rien de 1941 à 1968.
- **À inscrire** : Nord et Sud de 1862 (ou 1870) au 13 juillet 1973, à la place de l'atome entier
  dans le Sud en 1968-1973.
- **Tracé** : `86194-1`, de 1862 à 1973, ancres datées.

## Grasse (06069)

### 80. FAIT (11 octobre 2026, `sql/112`) — Grasse de 1973 à 1998 : la ville sans canton, Grasse-Nord qui commence en 1998

- **Inscrit par `sql/villes.sql § 112`** : la ville entière dans 0610 du 1973-09-23 au 1985-03-10 ; `16069#0610` et `16069#0651` du 1985-03-10 au 1998-03-15 ; le nom « Grasse-Sud » pour 0610 du 1985-03-10 au 1999-01-01.
- **Reste** : le point d'arrivée de la « ligne droite », à trancher par Adrien.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : décret n° 85-143 du 31 janvier 1985 (JO du 1er février 1985,
  `jorf_txt/JORF_19850201_27_col.txt`), art. 6 : création de Grasse-Nord (le nord de la ville
  seul) ; le canton de Grasse devient Grasse-Sud.
- **Base** :
  - l'atome `16069` est dans 0610 jusqu'au 1973-09-23 ; les fractions `16069#0610` et
    `16069#0651` ne commencent qu'au **1998-03-15** : de 1973 à 1998, **la ville n'a aucun
    canton**, alors qu'Auribeau-sur-Siagne et Pégomas restent dans 0610 sans interruption ;
  - 0610 s'appelle « Grasse » jusqu'en 1941, n'a pas de nom ensuite, puis « Grasse-Sud » en 1999 ;
    0651 n'a pas de nom avant 1999 (règle du point 12).
- **À inscrire** :
  - la ville entière dans 0610 de 1973-09-23 au 1985-03-10 ;
  - les deux fractions dès le 1985-03-10, et les noms Grasse-Sud / Grasse-Nord à cette date.
- **Déjà prêt** : `06069-1` (1985-03-10 → 2013), ancrée ; elle couvre déjà 1985-1998.
- **À trancher par Adrien** : le point d'arrivée de la « ligne droite » finale. Retenu : la cote
  290,4 du texte (sommet du chemin du Piéchal sur la limite de Châteauneuf, 1019834 6292356).
  Le toponyme BD TOPO « la fontaine de l'ormeau » est 740 m plus au sud-est, à 252 m
  d'altitude ; le prendre déplacerait 32,5 ha de Grasse-Sud vers Grasse-Nord.

## Menton (06083)

### 81. FAIT (11 octobre 2026, `sql/112`) — Le canton de Menton de 1973 à 1998 : la ville et trois communes sans canton

- **Inscrit par `sql/villes.sql § 112`** : Menton, Gorbio, Roquebrune-Cap-Martin et Sainte-Agnès dans 0613 du 1973-09-23 au 1998-03-15.
- **Reste** : la lecture de la « route de Sainte-Agnès ».

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : décret du 21 février 1997 (NOR INTA9700038D, JO du 23 février 1997,
  `jorf_txt/JORF_19970223_46_col.txt`), art. 1er : création de Menton-Ouest (Gorbio,
  Roquebrune-Cap-Martin, Sainte-Agnès et l'ouest de la ville) ; Menton devient Menton-Est. Effet
  au renouvellement de mars 1998 : la date de la base est la bonne.
- **Base** :
  - **Menton (atome `22015`), Gorbio, Roquebrune-Cap-Martin et Sainte-Agnès n'ont aucun canton
    de 1973-09-23 à 1998-03-15** ; seule Castellar reste dans 0613 sans interruption ;
  - 0613 s'appelle « Menton » jusqu'en 1941, n'a pas de nom ensuite, puis « Menton-Est » en 1999
    (règle du point 12).
- **À inscrire** : les quatre communes dans 0613 de 1973-09-23 au 1998-03-15 (canton entier,
  aucune coupe à ces dates).
- **Déjà prêt** : `06083-1` (1998-03-15 → 2013), ancrée.
- **À confirmer par Adrien** : la « route de Sainte-Agnès » est lue comme la D22 ; l'autre
  lecture (quitter l'avenue de Prades dès qu'elle croise la ligne à 63 kV) déplace 5,3 ha de
  l'Ouest vers l'Est. La part de Menton-Ouest fait 128 ha, 9 % de la commune.

## Sedan (08409)

### 83. FAIT (11 octobre 2026, `sql/112`) — Sedan de 1973 à 1982 : la ville sans canton, et « Sedan-Sud » qui est Sedan-Est

- **Inscrit par `sql/villes.sql § 112`** : `35814#0826`, `#0827` et `#0836` du 1973-09-23 au 1982-03-14 ; le nom « Sedan-Est » pour 0827 du 1973-09-23 au 1999-01-01.
- **Reste** : la limite Nord / Sud de 1870 à 1973 ; et, vu en passant, **Lamécourt (60345, Oise) est dans 0827 du 1973-09-23 au 1982-03-14** — sans doute prise pour Rubécourt-et-Lamécourt (08371) : **retirée par `sql/114`** (13 octobre 2026).

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-715 du 23 juillet 1973 (JO du 25 juillet 1973), art. 3 : « en remplacement
  des cantons de Sedan-Nord et Sedan-Sud, il est créé trois cantons » : Sedan-Nord, Sedan-Ouest,
  Sedan-Est.
- **Base** :
  - fractions `35814#0826` et `#0827` sans canton du 1973-09-23 au 1982-03-14 ; `#0836` (Ouest)
    seulement à partir du 1982-03-14, alors que Donchery et Wadelincourt sont dans 0836 dès 1973-09-23 ;
  - l'unité 0827 s'appelle « Sedan-Sud » jusqu'en 1999, puis « Sedan-Est » : le décret la nomme
    Sedan-Est dès 1973.
- **À inscrire** : les trois fractions du 1973-09-23 au 1982-03-14 ; le nom Sedan-Est pour 0827 à
  partir de 1973.
- **Déjà prêt** : lignes `08409-1` à `08409-3` (1973-09-23 → 2013), ancres datées posées.
- **Manque** : la limite Nord / Sud de 1870 à 1973 (aucun texte dans le dépôt ; Frénois réunie en 1965).

## Romilly-sur-Seine (10323)

### 84. FAIT (11 octobre 2026, `sql/112`) — Romilly-I et Romilly-II commencent en 1988 dans la base, en 1973 dans le JO

- **Inscrit par `sql/villes.sql § 112`** : `29547#1020` et `29547#1027` du 1973-09-23 au 1988-09-25 ; les noms « Romilly-sur-Seine-I » et « -II » du 1973-09-23 au 1999-01-01.
- **Reste** : les deux points à confirmer de la note.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-652 du 13 juillet 1973 (JO du 17 juillet 1973), art. 4 ;
  `cantons/communes_coupees_1973_1984.csv`, `jorf_txt/JORF_19730717_164_col.txt`. Romilly-II n'a
  aucune commune rurale.
- **Base** :
  - l'atome entier 29547 est dans 1020 jusqu'au 1973-09-23, puis dans rien ;
  - les fractions `29547#1020` (I) et `29547#1027` (II) ne commencent qu'au **1988-09-25** (COG) ;
  - `unit_version` n'a rien pour 1020 entre 1941 et 1999 (« Romilly-sur-Seine », puis « 1er
    Canton »), et rien pour 1027 avant 1999.
- **À inscrire** : `29547#1020` dans 1020 et `29547#1027` dans 1027 du 1973-09-23 au 1988-09-25 ;
  les noms Romilly-sur-Seine-I et -II dès 1973.
- **Déjà prêt** : ligne `10323-1` (1973-09-23 → 2013-01-01), ancres non datées
  `POINT(755000 6824800)` pour I et `POINT(752000 6824000)` pour II. Rien à retoucher une fois
  les appartenances inscrites.
- **À confirmer** (dit dans la note de la coupe) : « la limite Ouest de la Petite-Béchère », lue
  comme le côté ouest du parc de la Béchère ; le tracé de 1973 de la rue du Général-de-Gaulle
  (triangle de 3,5 ha au canton I).

## La Chapelle-Saint-Luc (10081)

### 85. FAIT (11 octobre 2026, `sql/112`) — Le canton de La Chapelle-Saint-Luc commence en 1988 dans la base, en 1985 dans le JO

- **Inscrit par `sql/villes.sql § 112`** : `8317#1029` et `8317#1033` du 1985-03-10 au 1988-09-25 ; Les Noës-près-Troyes dans 1028 du 1973-09-23 au 1985-03-10 puis dans 1033 ; Macey, Montgueux, La Rivière-de-Corps, Sainte-Savine et Torvilliers dans 1028 du 1973-09-23 au 1988-09-25.
- **Reste** : Torvilliers de 1955 à 1973 (trou général) ; la chronologie ; les noms de 1028 et 1033 avant 1999 (« Chapelle-Saint-Luc », sans « La »).

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 85-71 du 22 janvier 1985 (JO du 23 janvier 1985), art. 1er ;
  `jorf_txt/JORF_19850123_19_col.txt` : canton de La Chapelle-Saint-Luc = Les Noës-près-Troyes
  et la partie de La Chapelle à l'ouest de l'axe des avenues René-Coty et Roger-Salengro ;
  Troyes-IV et Sainte-Savine modifiés par voie de conséquence.
- **Base** :
  - l'atome entier 8317 est dans 1029 (Troyes-IV) du 1973-09-23 au 1985-03-10 ;
  - les fractions `8317#1029` et `8317#1033` ne commencent qu'au **1988-09-25** : de 1985-03-10
    à 1988-09-25, la commune n'a aucun canton ;
  - Les Noës-près-Troyes (atome 25092) : dans 1023 jusqu'au 1973-09-23, puis rien jusqu'au
    1988-09-25 (1033 ensuite) ;
  - le canton 1028 (Sainte-Savine) n'a aucun membre du 1973-09-23 au 1988-09-25 ;
  - `unit_version` ne connaît 1033 (« Chapelle-Saint-Luc », sans « La ») et 1028 qu'à partir de 1999.
- **À inscrire** :
  - `8317#1033` dans 1033 et `8317#1029` dans 1029, du 1985-03-10 au 1988-09-25 ;
  - Les Noës-près-Troyes dans 1028 du 1973-09-23 au 1985-03-10 (décret 73-652, art. 2 : « Canton
    de Sainte-Savine, comprenant les communes de Macey, Montgueux, Noes-près-Troyes, la
    Rivière-de-Corps, Sainte-Savine, et de Torvilliers »), puis dans 1033 ;
  - les autres communes du canton de Sainte-Savine dans 1028 dès 1973.
- **Chronologie fausse** : `cantons/chronologie_cantonale.csv` date du 1985-01-22 la création de
  Troyes-3, Troyes-4 et Sainte-Savine, et celle de Troyes-5 à 7 ; c'est le décret 73-652 du
  13 juillet 1973 (art. 2 et 3). Seule la création de La Chapelle-Saint-Luc est de 1985.
- **Déjà prêt** : ligne `10081-1` (1985-03-10 → 2013-01-01), ancres ouest (`8317#1033`) et est
  (`8317#1029`), non datées.

## Pamiers (09225)

### 86. FAIT (11 octobre 2026, `sql/112`) — Pamiers : la ville sans canton de 1955 à 1985, et « Pamiers-Ouest » nommé en 1999

- **Inscrit par `sql/villes.sql § 112`** : l'atome 26103 dans 0912 du 1955-01-01 au 1985-03-10 ; le nom « Pamiers-Ouest » pour 0912 du 1985-03-10 au 1999-01-01.
- **Reste** : les deux points à confirmer de la note.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 84-1223 du 24 décembre 1984 (JO du 30 décembre 1984, p. 4146-4147),
  art. 1er ; `jorf_txt/JORF_19841230_305_col.txt` : création de Pamiers-Est ; le canton de
  Pamiers « prend la dénomination de Pamiers-Ouest ».
- **Base** :
  - fractions `26103#0912` et `26103#0922` à partir du 1985-03-10 : juste ;
  - l'atome entier 26103 est dans 0912 jusqu'au 1955-01-01, puis dans rien jusqu'au 1985-03-10 ;
  - `unit_version` n'a rien pour 0912 entre 1941 et 1999, puis « Pamiers-Ouest ».
- **À inscrire** : l'atome 26103 dans 0912 de 1955 à 1985 (canton non divisé) ; le nom
  Pamiers-Ouest pour 0912 dès le 1985-03-10.
- **Noté, sans suite pour la ville** : décret n° 98-722 du 18 août 1998 (JO du 21 août 1998),
  27 ha 32 a 89 ca de Saint-Victor-Rouzaud (Pamiers-Ouest) rattachés à Artix (Varilhes) ; il ne
  touche pas la limite interne.
- **Déjà prêt** : ligne `09225-1` (1985-03-10 → 2013-01-01), ancres est (`26103#0922`) et ouest
  (`26103#0912`).
- **À confirmer** (dit dans la note de la coupe) : le « canal des usines », reconnu à sa seule
  géométrie ; la « rue de l'Hospice-de-Loumet », prise pour la rue de Loumet.

## Narbonne (11262)

### 88. FAIT (11 octobre 2026, `sql/112`) — Narbonne de 1973 à 1998 : la ville et Bages sans canton, les noms Est / Ouest / Sud en 1999

- **Inscrit par `sql/villes.sql § 112`** : `24587#1124`, `#1133`, `#1134` et Bages (dans 1134) du 1973-09-23 au 1998-03-15 ; les noms Narbonne-Est, -Ouest et -Sud du 1973-09-23 au 1999-01-01.
- **Reste** : Bizanet de 1955 à 1973 (trou général, constaté : 1124 jusqu'en 1955, 1133 depuis 1973) ; le boulevard de 1848.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Sources** : décret n° 73-653 du 13 juillet 1973, art. 3 (JO du 17 juillet 1973,
  p. 7703-7704, `jorf_txt/JORF_19730717_164_col.txt`) : le canton de Narbonne est remplacé par
  Narbonne-Est (partie de la ville), Narbonne-Sud (Bages et partie de la ville) et
  Narbonne-Ouest (Bizanet, Canet, Marcorignan, Montredon, Moussan, Névian, Raissac-d'Aude,
  Villedaigne et le reste de la ville). Décret n° 85-72 du 22 janvier 1985, art. 1er (JO du
  23 janvier 1985, `jorf_txt/JORF_19850123_19_col.txt`) : une portion de Narbonne-Ouest passe à
  Narbonne-Sud.
- **Base** :
  - jusqu'au 23 septembre 1973 : l'atome entier `24587` dans 1124 « Narbonne » ;
  - de 1973 à 1998 : rien pour la ville ; rien non plus pour Bages (`2358`), qui ne reparaît
    dans 1134 qu'au 15 mars 1998. Les huit communes de Narbonne-Ouest sont bien dans 1133 dès le
    23 septembre 1973 ;
  - à partir du 15 mars 1998 : `24587#1124`, `24587#1133`, `24587#1134` ; 1124 s'appelle
    « Narbonne » jusqu'en 1999 ;
  - Bizanet (`4369`) n'a aucun canton de 1955 à 1973 (constat de l'agent, à revérifier).
- **À inscrire** : les trois fractions de la ville et Bages (dans 1134) à partir du
  23 septembre 1973 ; les noms Narbonne-Est (1124), Narbonne-Ouest (1133) et Narbonne-Sud
  (1134) dès 1973 ; Bizanet dans 1124 de 1955 à 1973.
- **Déjà prêt** (écrit le 6 octobre 2026, ancres datées) : `11262-1` (limite de l'Est) et
  `11262-2` (Sud / Ouest de 1973), du 23 septembre 1973 au 10 mars 1985 ; `11262-3` (limite de
  l'Est, même géométrie) et `11262-4` (Sud / Ouest de 1985), du 10 mars 1985 au 1er janvier
  2013. Ancres : Est `POINT(708674 6229804)`, Sud `POINT(701347 6225374)`, Ouest
  `POINT(697340 6229713)`. Est 7 263,0 ha ; Sud 3 210,1 puis 3 301,7 ha ; Ouest 7 025,6 puis
  6 934,0 ha.
- **À confirmer** : en 1985, « l'axe du boulevard de 1848 (jusqu'à la voie de chemin de fer
  Béziers-Narbonne) » — le boulevard actuel est à l'est de la voie ferrée et la Robine à 337 m
  à l'ouest ; tracé par le prolongement de son axe sur 300 m (variante : 0,7 ha). Plan à la
  préfecture de l'Aude.

## Millau (12145)

### 89. FAIT (11 octobre 2026, `sql/112`) — Millau-Est et Millau-Ouest commencent au COG (1988), pas au décret (1973)

- **Inscrit par `sql/villes.sql § 112`** : `22497#1217` et `22497#1244` du 1973-09-23 au 1988-09-25 ; le nom « Millau-Est » pour 1217 du 1973-09-23 au 1999-01-01.
- **Reste** : la lecture de la RN 9.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-762 du 2 août 1973, art. 1er (JO du 4 août 1973),
  `jorf_txt/JORF_19730804_180_col.txt` l. 2137-2150, `cantons/communes_coupees_1973_1984.csv`.
- **Base** : l'atome entier 22497 est dans 1217 « Millau » jusqu'au 1973-09-23, puis dans rien
  jusqu'au 1988-09-25 ; les fractions `22497#1217` et `22497#1244` n'ont d'appartenance qu'à
  partir du 1988-09-25 (date COG). Les communes rurales, elles, basculent bien au 1973-09-23.
- **À inscrire** : appartenances `22497#1217` → 1217 et `22497#1244` → 1244 du
  **1973-09-23 au 1988-09-25**.
- **Nom** : l'unité 1217 s'appelle « Millau » de 1988 à 1999 et n'a pas de version de nom entre
  1941 et 1999 ; le décret la nomme « Millau-Est » dès 1973 (1244 n'a de version qu'à partir de
  1999 aussi).
- **Déjà prêt** : ligne `12145-1` (1973-09-23 → 2013-01-01) et ancres non datées
  `22497#1244` = POINT(703500.25 6333414.25), `22497#1217` = POINT(713633.97 6332042.15) :
  elles joueront dès que les appartenances existeront. Ouest 6 968,7 ha, Est 10 048,4 ha.
- **À confirmer** : au sud du pont Lerouge le décret ne cite plus de voie ; la ligne suit la
  RN 9 (D809 actuelle) sur 16 km jusqu'à La Cavalerie, lecture de « située à l'Ouest de la route
  nationale n° 9 ». 1 948,9 ha en jeu. Plan à la préfecture de l'Aveyron.

## Rodez (12202)

### 90. FAIT (11 octobre 2026, `sql/112`) — Les cantons de Rodez n'ont pas de fraction de la ville de 1973 à 1988

- **Inscrit par `sql/villes.sql § 112`** : `29437#1228` et `#1245` du 1973-09-23 au 1988-09-25 (une ligne par régime), `#1246` du 1982-03-14 au 1988-09-25 ; Le Monastère et Sainte-Radegonde dans 1228 ; Onet-le-Château et Sébazac-Concourès dans 1228 puis 1246 ; Olemps dans 1245 de 1982 à 1988 ; le nom « Rodez-Est » pour 1228 dès 1973.
- **Reste** : Moyrazès (1228 jusqu'en 1973, 1239 depuis 1988), que ni le décret de 1973 ni celui de 1982 ne nomme dans les cantons de Rodez ; la lecture de la RN 140.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 73-762 du 2 août 1973 (JO du 4 août 1973, p. 8532-8533,
  `jorf_txt/JORF_19730804_180_col.txt` l. 2151-2169) ; décret n° 82-24 du 15 janvier 1982
  (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt` l. 874-901).
- **Base** : atome entier 29437 dans 1228 « Rodez » jusqu'au 1973-09-23, puis rien ; fractions
  `29437#1228`, `#1245`, `#1246` à partir du 1988-09-25 seulement (date COG). L'unité 1228
  s'appelle « Rodez » jusqu'en 1999 (aucune version « Rodez-Est » avant), et 1245 / 1246
  n'ont de version nommée qu'à partir de 1999. Le Monastère, Sainte-Radegonde et
  Onet-le-Château n'ont aucun canton de 1973-09-23 à 1988-09-25 ; Olemps aucun de 1982-03-14
  à 1988-09-25.
- **À inscrire** :
  - 1973-09-23 → 1982-03-14 : `29437#1245` dans Rodez-Ouest (avec Druelle, Luc, Olemps) ;
    `29437#1228` dans Rodez-Est (avec Sébazac-Concourès, Sainte-Radegonde, Onet-le-Château,
    Le Monastère) ;
  - 1982-03-14 → 1988-09-25 : `29437#1245` Rodez-Ouest (Olemps, Luc, Druelle) ; `29437#1228`
    Rodez-Est (Le Monastère, Sainte-Radegonde) ; `29437#1246` Rodez-Nord (Onet-le-Château,
    Sébazac-Concourès) ;
  - versions de nom « Rodez-Est » pour 1228 dès 1973-09-23, « Rodez-Nord » pour 1246 dès 1982.
- **Déjà prêt** : lignes `12202-1` (1973-09-23 → 1982-03-14), `12202-2` et `12202-3`
  (1982-03-14 → 2013-01-01) ; ancres datées Est `POINT(667195.38 6361448.45)`, Ouest
  `POINT(665231.04 6361971.85)`, Nord `POINT(664334.01 6363466.55)` (Nord depuis 1982
  seulement). 1973 : Ouest 766,6 ha, Est 359,0 ha ; 1982 : Ouest 446,1, Est 359,0, Nord 320,5 ha.
- **À confirmer** : le décret de 1982 ne nomme que « RN 88 », « route 140 » et « CD 994 ». La
  RN 140 est lue depuis le carrefour de la gare (avenues du Maréchal-Joffre et de la Gineste) ;
  lue depuis la limite nord-ouest (avenue de Decazeville), Rodez-Nord n'aurait que 104,4 ha
  (variante gardée dans `public.rodez_alt_coin_nord_ouest`). Plan à la préfecture de l'Aveyron.

## Istres (13047)

### 91. FAIT (11 octobre 2026, `sql/112`) — Le canton d'Istres de 1973 à 1992 : quatre communes sans canton, et Miramas à dater

- **Inscrit par `sql/villes.sql § 112`** : Istres, Fos-sur-Mer et Saint-Mitre-les-Remparts dans 1311 du 1973-09-23 au 1992-03-22 ; le nom « Istres-Nord » pour 1311 du 1992-03-22 au 1999-01-01.
- **Reste** : Miramas (texte à trouver) ; Saint-Chamas, dans 1311 jusqu'en 1973 et dans 1306 depuis 1992, sans canton entre les deux.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 91-209 du 27 février 1991 (JO du 28 février 1991, p. 2900-2901,
  `jorf_txt/JORF_19910228_51_col.txt`), art. 1er : « En remplacement des cantons d'Istres et de
  Berre-l'Étang », création d'Istres-Nord (Miramas et le nord d'Istres), d'Istres-Sud
  (Fos-sur-Mer, Saint-Mitre-les-Remparts et le reste d'Istres), de Berre-l'Étang et de Vitrolles.
  Effet « pour le prochain renouvellement des conseils généraux » (22 mars 1992).
- **Base** :
  - l'atome entier `17661` (Istres), Fos-sur-Mer (`14545`) et Saint-Mitre-les-Remparts (`33741`)
    sont dans 1311 jusqu'au 1973-09-23, puis **n'ont aucun canton jusqu'au 1992-03-22** ;
  - Miramas (`22570`) est dans 1332 Salon-de-Provence jusqu'au 1973-09-23, n'a rien ensuite, et
    reparaît dans 1311 au 1992-03-22. Le décret de 1991 la compte pourtant dans l'ancien canton
    d'Istres : son passage de Salon à Istres, entre 1973 et 1991, reste à dater (texte non
    cherché) ;
  - les fractions `17661#1311` et `17661#1349` commencent au 1992-03-22 : la date est juste ;
  - `unit_version` n'a aucun nom pour 1311 de 1941 à 1999, puis « Istres-Nord » ; aucun nom pour
    1349 avant 1999. Il faudrait « Istres » jusqu'au 1992-03-22, puis « Istres-Nord » et
    « Istres-Sud » dès cette date.
- **À inscrire** : Istres (atome entier), Fos-sur-Mer et Saint-Mitre-les-Remparts dans 1311 de
  1973-09-23 à 1992-03-22 ; Miramas dans 1332 puis 1311 selon le texte à trouver ; les noms
  ci-dessus.
- **Ligne** : `13047-1` écrite le 7 octobre 2026 (1992-03-22 → 2013-01-01, conforme). Aucune
  ligne ne dépend du trou 1973-1992 : la ville n'était pas divisée.

## Martigues (13056)

### 95. FAIT (11 octobre 2026, `sql/112`) — Le canton de Martigues de 1973 à 1992 : Martigues et Port-de-Bouc sans canton ; noms de 1992

- **Inscrit par `sql/villes.sql § 112`** : Martigues et Port-de-Bouc dans 1325 du 1973-09-23 au 1992-03-22 ; le nom « Martigues-Est » pour 1325 du 1992-03-22 au 1999-01-01.
- **Reste** : les huit autres communes de l'ancien canton (Marignane, Saint-Victoret, Carry-le-Rouet, Châteauneuf-les-Martigues, Ensuès-la-Redonne, Gignac-la-Nerthe, Le Rove, Sausset-les-Pins), sans canton de 1973 à 1992 : décret 73-812 à relire.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 91-209 du 27 février 1991 (JO du 28 février 1991, p. 2900-2901,
  `jorf_txt/JORF_19910228_51_col.txt`), art. 5 : création de Martigues-Ouest (Port-de-Bouc et
  l'ouest de Martigues) ; « le canton de Martigues est modifié par voie de conséquence et prend
  la dénomination de Martigues-Est ». Effet au renouvellement de mars 1992. Pour 1973 : décret
  n° 73-812 du 16 août 1973 (JO du 17 août 1973, `jorf_txt/JORF_19730817_190_col.txt`, art. 2
  et 3) : création de Marignane par division de Martigues, « les limites du canton de Martigues
  sont modifiées par voie de conséquence ».
- **Base** :
  - l'atome entier `21437` (Martigues) et Port-de-Bouc (`27653`) sont dans 1325 jusqu'au
    1973-09-23, puis **n'ont aucun canton jusqu'au 1992-03-22** ;
  - les fractions `21437#1325` et `21437#1350` commencent au 1992-03-22 : la date est juste ;
  - `unit_version` n'a aucun nom pour 1325 de 1941 à 1999 (puis « Martigues-Est ») ; aucun nom
    pour 1350 avant 1999.
- **À inscrire** : Martigues (atome entier) et Port-de-Bouc dans 1325 de 1973-09-23 à
  1992-03-22 ; noms « Martigues » jusqu'au 1992-03-22, puis « Martigues-Est » (1325) et
  « Martigues-Ouest » (1350) dès cette date.
- **Ligne** : `13056-1` écrite le 7 octobre 2026 (1992-03-22 → 2013-01-01, source `texte`,
  conforme) ; ancres `21437#1350` = POINT(863500 6259500), `21437#1325` = POINT(866500 6260500)
  et POINT(866792 6253859). Aucune ligne ne dépend du trou 1973-1992 : la ville n'était pas
  divisée. À confirmer sur plan : la « bretelle d'accès direct » (4,99 ha en jeu avec l'avenue
  du Moulin-de-France) et le chemin du Maroc (1,8 ha).

## Ussel (19275)

### 99. FAIT (11 octobre 2026, `sql/112`) — Ussel de 1955 à 1985 : la ville sans canton, et le nom d'Ussel-Est

- **Inscrit par `sql/villes.sql § 112`** : l'atome 38492 dans 1927 du 1955-01-01 au 1985-03-10 ; Chaveroche, Lignareix, Saint-Angel et Saint-Pardoux-le-Vieux dans 1927 du 1982-03-14 au 1985-03-10 ; le nom « Ussel-Est » du 1985-03-10 au 1999-01-01. Bascule au 1985-03-10, règle des recompositions.
- **Reste** : Saint-Dézery et La Tourette, fusionnées, qui gardent une appartenance propre ; la lecture non tranchée de la limite de Saint-Dézery.

Ce qui suit est l'entrée telle qu'elle était avant l'inscription.

- **Source** : décret n° 85-129 du 29 janvier 1985 (JO du 30 janvier 1985, p. 1275 déduite des
  en-têtes voisins, `jorf_txt/JORF_19850130_25_col.txt`, l. 2510-2528), art. 2 ;
  `cantons/mouvements_cantonaux.csv` l. 315-316.
- **Base** :
  - l'atome entier 38492 est dans 1927 « Ussel » jusqu'au 1955-01-01, puis dans rien jusqu'au
    1985-03-10 ;
  - Chaveroche (9026), Lignareix (19527), Saint-Angel (30432) et Saint-Pardoux-le-Vieux (33945)
    sont dans 1927 jusqu'au 1982-03-14, puis dans rien jusqu'au 1985-03-10 (1937 Ussel-Ouest
    ensuite) ;
  - Saint-Dézery (31183) et La Tourette (37851), fusionnées en 1972 et 1976 d'après l'ANR,
    gardent une appartenance propre à 1927 jusqu'au 1982-03-14 ;
  - `38492#1927` s'appelle « Ussel » de 1985 à 1999 et « Ussel-Est » seulement depuis 1999,
    alors que le décret dit « prend la dénomination d'Ussel-Est » dès 1985.
- **À inscrire** : l'atome 38492 dans 1927 de 1955 à 1985 ; les quatre communes rurales dans
  1927 de 1982-03-14 à 1985-03-10 ; le nom Ussel-Est dès 1985 ; décider si la bascule est au
  décret (1985-01-29) ou au 1985-03-10.
- **Lignes** : `19275-1` (limite de Saint-Dézery) et `19275-2` (C.D. 159 … Sarsonne … R.N. 89)
  écrites le 7 octobre 2026 (1985-03-10 → 2013-01-01, source `texte`, conformes) ; ancres
  `38492#1937` = `POINT(644500 6495000)`, `38492#1927` = `POINT(647500 6493000)` et
  `POINT(648700 6498200)` (Saint-Dézery).
- **Lecture non tranchée** : Saint-Dézery (367,9 ha) est à Ussel-Est si « la limite de la
  commune associée » est sa limite intérieure (lecture écrite). Si c'est son bord extérieur,
  retirer `19275-1` et la seconde ancre de `#1927` : Ussel-Ouest passe de 3 067,8 à 3 435,7 ha.

## Cognac (16102)

### 105. Cognac de 1955 à 1982 : la ville sans canton, puis sous Confolens-Sud, puis sans fraction jusqu'en 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : la ville dans 1613 de 1955 à 1973 (retirée de Confolens-Sud), les deux fractions dès 1973, les noms. Reste : Reignac.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-654 du 13 juillet 1973 (JO du 17 juillet 1973, art. 2 ;
  `jorf_txt/JORF_19730717_164_col.txt`, l. 1232-1250 ; `cantons/communes_coupees_1973_1984.csv`,
  l. 20-21) : « Le canton de Cognac est divisé en deux cantons », Cognac-Nord (Cherves-de-Cognac,
  Boutiers, Saint-Sulpice, Saint-Brice, Bréville, Mesnac, Richemont et une portion de Cognac) et
  Cognac-Sud (Châteaubernard, Merpins, Javrezac, Saint-Laurent, Ars, Louzac, Gimeux, Saint-André
  et le reste de Cognac). `cantons/chronologie_cantonale.csv` : 1973-07-13.
- **Base** (atome `9804`) :
  - 1815-1955 : dans 1613 (Cognac) ;
  - 1955-1968 : **aucun canton** ;
  - 1968 → 1973-09-23 : **dans 1615 (Confolens-Sud)** ;
  - 1973-09-23 → 1982-03-14 : **rien** (ni l'atome, ni les fractions), alors que les communes
    rurales sont réparties entre 1613 et 1633 dès le 1973-09-23 ;
  - à partir du 1982-03-14 : `9804#1613` et `9804#1633` ; 1613 s'appelle « Cognac » jusqu'en 1999
    (`unit_version` n'a « Cognac-Nord » et « Cognac-Sud » qu'à partir de 1999).
  - Aussi : Javrezac (atome 17815) absente de 1613 de 1955 à 1973, et dans 1615 de 1968 à 1973 ;
    Reignac (canton de Baignes) dans 1613 de 1968 à 1973.
- **À inscrire** :
  - `9804` dans 1613 de 1955 au 1973-09-23, à la place de 1615 en 1968-1973 ;
  - `9804#1613` et `9804#1633` dès le 1973-09-23 (aujourd'hui 1982-03-14) ;
  - les noms Cognac-Nord (1613) et Cognac-Sud (1633) dès le 1973-09-23 ;
  - à vérifier : Javrezac 1955-1973, Reignac 1968-1973.
- **Ligne** : `16102-1` écrite le 13 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`,
  conforme au 1982-03-14) ; ancres datées `9804#1613` POINT(440985.47 6517020.4), 836,5 ha, et
  `9804#1633` POINT(440324.55 6515296.2), 652,4 ha. `carte_coupe_ville` la tire déjà en 1975 par
  les ancres datées. Logements BD TOPO au Nord 48,7 %, population INSEE 2011 de la fraction Nord
  47,0 % (8 746 / 9 865). Travail : `cartes/sorties/decoupes/16102_cognac/`.
- **Lectures non tranchées** : (a) « pont de Crouin » pris pour le pont de la D941 sur la
  Charente, « rivière la Charente » pour le bras est : l'île entre canal et rivière (21,3 ha,
  90 logements) est au Nord, elle irait au Sud si la rivière du texte était le canal ; (b) « rue
  des Allées » prise pour l'allée Bernard-Guionnet d'après le décret n° 2014-195, lu sur
  Wikipédia et non collationné sur Légifrance (2,3 ha et 26 logements en jeu avec les allées de
  la Corderie) ; (c) le régime de 2015 a une autre limite à Crouin (îlots de 2,6 et 1,7 ha).

## Confolens (16106)

### 106. Confolens-Nord et Confolens-Sud : deux fractions en continu de 1802 à 2015 ; Abzac sans canton de 1955 à 1982

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions sur 1941-1968 et 1973-1982 ; Abzac dans 1615 de 1955 à 1982 ; Javrezac dans 1613 de 1955 à 1973. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : arrêté du 9 pluviôse an X (29 janvier 1802), Bulletin des lois (Gallica
  ark:/12148/bpt6k6566855n/f192 ; page fournie en image par Adrien le 13 octobre 2026, collationnée),
  lu d'abord dans Rondonneau, Collection générale des lois, t. 8, p. 696 (archive.org
  bub_gb_A25OAAAAYAAJ, feuillet n754 ; `cartes/sorties/decoupes/16106_confolens/ocr/`) : Confolens (Nord)
  = « la partie de cette commune située sur la rive gauche de la Vienne » + Ansac, Lessac,
  Ambernac, Hiesse, Epenède, Pleuville, Manot ; Confolens (Sud) = « la partie de Confolens située
  sur la rive droite de la Vienne » + Saint-Germain, Abzac, Oradour-Fanais, Brillac, Esse,
  Lesterps, Saint-Christophe, Montrollet, Saint-Maurice, Brigueil. Aucun acte ensuite avant le
  décret de 2014 (`cantons/chronologie_cantonale.csv`). INSEE, populations légales de la
  Charente : 1 360 (Nord) et 1 351 (Sud) habitants en 2010.
- **Base** : `10142#1614` et `10142#1615` sur 1815-1941, 1968 → 1973-09-23 et 1982-03-14 → 2013 ;
  rien de 1941 à 1968 ni du 1973-09-23 au 1982-03-14. Abzac (atome 55) n'a aucun canton du
  1955-01-01 au 1982-03-14. Cognac (9804) et Javrezac (17815) sont dans l'unité 1615
  « Confolens-Sud » du 1968-01-01 au 1973-09-23 (voir n° 105).
- **À inscrire** : les deux fractions sur 1941 → 1968 et 1973-09-23 → 1982-03-14 ; Abzac dans 1615
  sur 1955 → 1982-03-14 ; Cognac et Javrezac hors de 1615 en 1968-1973.
- **Ligne** : `16106-1` écrite le 13 octobre 2026 (1815-01-01 → 2013-01-01, source `texte`, axe de
  la Vienne, 2 879 m, conforme) ; ancres non datées `10142#1614` POINT(519685 6549141) (rive
  gauche, Saint-Barthélemy, 1 192,0 ha), `10142#1615` POINT(520010 6548734) (rive droite,
  Saint-Maxime, 708,0 ha). Elle se tirera dans les trous dès que les appartenances y seront.

## Rochefort (17299)

### 107. Rochefort : fractions trop tôt (1815-1852), absentes de 1941 à 1985, atome entier au Nord en 1968-1973, Sud vidé de ses communes en 1973

- **(d) inscrit par `sql/cantons.sql § 226` (22 décembre 2026)** : Yves à 1722 de 1973 à 1985. Reste : (e) les noms.
- **Inscrit par `sql/villes.sql § 117` (13 octobre 2026, accord d'Adrien)** : point (a) : unité `C17-Rochefort` créée, la ville entière et ses sept communes y sont de 1815 au 1852-06-29 ; les fractions et les communes ne commencent dans Rochefort-Nord et -Sud qu'à cette date. Reste : (d) Yves, (e) les noms.

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : points (b) et (c) : les deux fractions de 1941 à 1985 (l'atome entier retiré), Fouras, Saint-Laurent-de-la-Prée, Vergeroux et l'Île-d'Aix dans 1722 jusqu'en 1985. Reste : (a) avant 1852, (d) Yves, (e) les noms.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : loi du 29 juin 1852 (Bulletin des lois, Xe série, t. 9, bull. 546, n° 4177, p. 1529 ;
  Gallica ark:/12148/bpt6k486128d/f1578, collationnée le 13 octobre 2026 sur l'image fournie par
  Adrien ; lue d'abord sur l'OCR archive.org bub_gb_KEmBvs4jnukC, extrait dans `cartes/sorties/decoupes/17299_rochefort/ocr/`) : Nord = section
  urbaine nord + Breuil-Magné, Loire ; Sud = section urbaine sud + Saint-Laurent-de-la-Prée,
  Fouras, Île-d'Aix, Yves, Vergeroux. Décret n° 85-128 du 29 janvier 1985, art. 2
  (`jorf_txt/JORF_19850130_25_col.txt`, l. 2362-2421) : « en remplacement des cantons de
  Rochefort-Nord et Sud », Centre (fraction seule), Nord (Breuil-Magné, Fouras, Île-d'Aix,
  Loire-les-Marais, Saint-Laurent-de-la-Prée, Vergeroux, Yves + fraction), Sud (fraction seule).
  `cantons/chronologie_cantonale.csv` : rien entre 1852 et 1985.
- **Base** : `29352#1721` et `29352#1722` de 1815 à 1941 puis du 1985-03-10 à 2013 ; atome entier
  `29352` dans 1721 de 1968 au 1973-09-23 ; rien de 1941 à 1968 ni de 1973-09-23 à 1985-03-10.
  Fouras, Saint-Laurent-de-la-Prée, Vergeroux : dans 1722 jusqu'au 1973-09-23, puis sans canton
  jusqu'au 1985-03-10. Île-d'Aix : sans canton de 1941 à 1985. Yves : dans 1722 jusqu'en 1941,
  dans 1721 dès 1968. Noms de 1721 et 1722 absents de `unit_version` de 1941 à 1999, celui de
  1747 avant 1999.
- **À inscrire** : (a) avant le 29 juin 1852, un seul canton de Rochefort (la ville entière et les
  sept communes) : les deux fractions ne commencent qu'en 1852 ; (b) les deux fractions en continu
  de 1852-06-29 à 1985-03-10, sans l'atome entier en 1968-1973 (artefact du COG) ; (c) Fouras,
  Île-d'Aix, Saint-Laurent-de-la-Prée, Vergeroux dans Rochefort-Sud jusqu'au 1985-03-10 (aucun
  acte en 1973) ; (d) Yves : Sud d'après la loi de 1852, Nord dans la base dès 1968 — à
  vérifier ; (e) les noms.
- **Lignes écrites** le 13 octobre 2026 : `17299-1985-nord` et `17299-1985-sud` (1985-03-10 →
  2013-01-01, source `texte`, conformes), ancres datées `29352#1721` POINT(393738 6547733),
  525,1 ha ; `29352#1747` POINT(393100 6545400), 574,7 ha ; `29352#1722` POINT(391671 6544819),
  1 098,7 ha. INSEE 2011 : 11,7 / 46,8 / 41,5 % ; logements BD TOPO : 10,4 / 48,3 / 41,3 %.
  Lecture non tranchée : raccord avenue William-Ponty / rue des Broussailles par le quai de la
  Louisiane (écrit) ou la rue d'Orléans (`var_p2_orleans.wkt`, 3,0 ha et 23 logements de plus
  au Centre).
- **Ligne écrite** le 13 octobre 2026 : `17299-1852` (1852-06-29 → 1985-03-10, source `texte`,
  conforme), ancres datées `29352#1721` POINT(393150 6545350), 917,1 ha, et `29352#1722`
  POINT(393150 6544750), 1 281,5 ha. Texte collationné sur la page du Bulletin fournie par Adrien.
  `carte_coupe_ville` la tire en 1852, 1900, 1940 et, par les ancres datées, en 1970.
  Lectures non tranchées : (1) « le côté nord de la grande rue du faubourg, en deçà de la route
  de Saint-Malo » — ce qui est au-delà de la route et au nord du faubourg est donné au Sud ;
  l'autre lecture, non tracée, déplace de l'ordre de 365 ha ; (2) « rue de la République » de
  1852 = avenue Charles-de-Gaulle (ancienne rue Royale, d'après Thomas 1828 et Viaud 1845),
  l'avenue La Fayette déplaçant 2,7 ha et 230 logements (`var_a_lafayette_texte.wkt`).

## Saintes (17415)

### 108. Saintes : fractions absentes de 1941 à 1968 et de 1973 à 1985, communes rurales sans canton, nom de 1735 de 1985 à 1999

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les deux fractions sur 1941-1968 et 1973-1985, les neuf communes rurales, le nom Saintes-Ouest dès 1985. Reste : rien en base.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : arrêté du 27 brumaire an X (18 novembre 1801), Bulletin des lois, 3e série, n° 146,
  n° 1126 (lu sur l'image de Rondonneau, Collection générale des lois, t. 8, p. 577-578, archive.org
  bub_gb_A25OAAAAYAAJ, feuillets n635-n636, copies dans `cartes/sorties/decoupes/17415_saintes/ocr/` ;
  Gallica ark:/12148/bpt6k6515730s/f37 À COLLATIONNER) : la ville divisée « par la route de
  Rochefort […] en suivant la rue de la Commune, celle de la Préfecture, jusqu'à la rivière, au
  port appelé le Petit-Saint-Jean », gauche = Nord (Bussac, Chaniers, La Chapelle-des-Pots, Le
  Douhet, Fontcouverte, Saint-Vaize, Vénérand), droite = Sud (Chermignac, Colombiers, Courcoury,
  Écurat, Saint-Georges, Les Gonds, La Jard, Nieul, Pessines, Préguillac, Thénac, Varzay).
  Décret n° 85-128 du 29 janvier 1985, art. 3 (`jorf_txt/JORF_19850130_25_col.txt`, l. 2423-2457) :
  « en remplacement des cantons de Saintes-Nord et Sud », Est, Nord, Ouest.
  `cantons/chronologie_cantonale.csv` : rien entre l'an X et 1985.
- **Base** : `31580#1734` (Nord) et `31580#1735` (Sud) de 1815 à 1941, de 1968 au 1973-09-23, puis
  du 1985-03-10 à 2013 ; `31580#1751` (Est) du 1985-03-10 à 2013 ; rien de 1941 à 1968 ni du
  1973-09-23 au 1985-03-10 (aucun acte en 1973 pour Saintes). Communes rurales (`membership`,
  relevé du 13 octobre 2026) : sans canton du 1973-09-23 au 1985-03-10, Chaniers, La
  Chapelle-des-Pots (1734), Colombiers, Courcoury (1735) ; sans canton de 1955 au 1985-03-10,
  Saint-Vaize (1734), Écurat, Thénac, La Jard, Les Gonds (1735). `unit_version` nomme 1735
  « Saintes-Sud » de 1985 à 1999 et « Saintes-Ouest » ensuite.
- **À inscrire** : (a) les deux fractions en continu de l'an X (ou 1815) au 1985-03-10 ; (b) les
  neuf communes rurales ci-dessus dans leur canton de l'an X jusqu'au 1985-03-10 ; (c) le nom
  « Saintes-Ouest » pour 1735 dès le 1985-03-10.
- **Lignes écrites** le 13 octobre 2026 : `17415-1801` (1801-11-18 → 1985-03-10, source `texte`,
  conforme), ancres datées `31580#1734` POINT(417750 6523870), 2 223,1 ha, et `31580#1735`
  POINT(415350 6521270), 2 360,9 ha ; `17415-1985-est` et `17415-1985-ouest` (1985-03-10 →
  2013-01-01, source `texte`, conformes), ancres datées `31580#1751` POINT(419100 6521750),
  798,5 ha ; `31580#1734` POINT(417000 6524950), 1 659,9 ha ; `31580#1735` POINT(414750 6520870),
  2 125,7 ha. INSEE 2011 : 27,5 / 41,3 / 31,1 % ; logements BD TOPO : 27,9 / 43,7 / 28,4 %.
  Lectures non tranchées : (1) la rive droite en 1801, que le texte ne nomme pas, donnée au Nord
  par la Charente vers l'amont (1 029 ha, 5 425 logements actuels ; appui : le décret de 1985
  borne Saintes-Ouest par le même tronçon de Charente et tire Saintes-Est de Saintes-Nord) ;
  (2) « chemin vicinal 17 » de 1985 = rue de la Côte-de-Beauté (environ 19 ha et 8 logements en
  jeu par la rue du Champ-de-Tir et la rue de Bellegarde, variante non tracée) ; (3) de la rue de
  la Préfecture au Petit-Saint-Jean par la rue Saint-Maur et la place Blair (1,7 ha, 42 logements
  par la rue Monconseil, `var_1801_monconseil.wkt`).

## Bourges (18033)

### 109. Bourges de 1973 à 1982 : quatre cantons sans fraction, et quatre communes voisines sans canton

- **Inscrit par `sql/villes.sql § 114` (13 octobre 2026)** : les quatre fractions de 1973 à 1982, les noms Bourges-I à V, Saint-Doulchard, La Chapelle-Saint-Ursin et Marmagne dans 1820, Fussy dans 1823. Reste : les lectures à confirmer.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret n° 73-764 du 2 août 1973 (JO du 4 août 1973, p. 8534 ;
  `jorf_txt/JORF_19730804_180_col.txt`, l. 2313-2420) : Bourges-I à IV, la ville seule ;
  décret n° 82-52 du 20 janvier 1982 (JO du 22 janvier 1982, p. 335 ;
  `jorf_txt/JORF_19820122_18_col.txt`, l. 245-300) : Bourges-V détaché de Bourges-I (art. 1er),
  canton de Saint-Doulchard (Saint-Doulchard, La Chapelle-Saint-Ursin, Marmagne) détaché de
  Mehun-sur-Yèvre (art. 2). Copie : `cartes/sorties/decoupes/18033_bourges/sources.txt`. Textes lus sur
  l'OCR du JO, non collationnés sur Légifrance.
- **Base** : atome entier `5289` dans 1805 de 1815 au 1973-09-23 ; **aucune appartenance
  cantonale de Bourges du 1973-09-23 au 1982-03-14** ; cinq fractions `5289#1805`, `#1831`,
  `#1832`, `#1833`, `#1834` du 1982-03-14 à 2013, justes (attribution par le texte, contacts
  vérifiés). `unit_version` : 1805 n'a pas de nom entre 1941 et 1999 (le repli donne « Bourges »
  de 1982 à 1999, alors que c'est Bourges-I depuis 1973) ; 1831 à 1834 n'ont de version qu'à
  partir de 1999. Saint-Doulchard (31231), La Chapelle-Saint-Ursin (8331) et Marmagne (21269)
  n'ont aucun canton du 1973-09-23 au 1982-03-14 (Mehun-sur-Yèvre, 1820, jusqu'en 1982) ;
  Fussy (14943) n'en a aucun de 1955 à 1982 (Saint-Martin-d'Auxigny, 1823).
- **À inscrire** : `5289#1805` (I), `#1831` (II), `#1832` (III), `#1833` (IV) sur
  1973-09-23 → 1982-03-14 ; noms Bourges-I à IV dès 1973, Bourges-V dès le 1982-03-14 ; les trois
  communes dans 1820 de 1973 à 1982 ; Fussy dans 1823 de 1955 à 1982.
- **Lignes écrites** le 13 octobre 2026 : `18033-1` à `-3` (1973-09-23 → 1982-03-14,
  `--morceaux 4`, régime absent de la base), ancres datées `5289#1805` = POINT(654500 6668500),
  1 470,6 ha ; `#1831` = POINT(656500 6664000), 1 894,4 ha ; `#1832` = POINT(654500 6661500),
  2 603,2 ha ; `#1833` = POINT(652000 6665000), 888,2 ha ; `18033-4` à `-7` (1982-03-14 →
  2013-01-01, conformes), mêmes ancres plus `#1834` = POINT(656000 6666000), 472,7 ha, le I
  réduit à 997,9 ha. Les ancres de 1973 joueront dès que les fractions existeront. INSEE 2011 :
  13,5 / 18,4 / 29,8 / 22,4 / 16,0 % ; logements BD TOPO : 11,2 / 19,8 / 28,1 / 24,9 / 16,1 %.
- **Reste** : la « jonction en aval » de l'Auron et du canal de Berry, le choix du chenal (4,5 ha,
  2 logements), le carrefour du Beugnon, les 392 m de l'ancienne voie Bourges-Gien et la sortie
  est de la RN 151 (chaussée ou contre-allée, 3 à 4 ha) sont des lectures ; le plan annexé aux
  décrets (préfecture du Cher) les trancherait.

## La Rochelle (17300)

### 110. La Rochelle : fractions de 1985 accrochées à Laleu, régimes de 1973 et 1982 absents, Est / Ouest absents de 1941 à 1973, Cognehors et Saint-Maurice sans atome

- **Inscrit par `sql/villes.sql § 117` (13 octobre 2026, accord d'Adrien)** : points (a) et (c) : les neuf fractions de 1985 passent de l'atome de Laleu (`18407`) à celui de La Rochelle (`29365`), ancres comprises ; cantons I à IV de 1973 et I à VI de 1982 posés par numéro (I = 1723 … VI = 1745). Par `sql/116` : Est / Ouest de 1941 à 1973, l'atome entier de Laleu retiré. Reste : les communes rurales de 1973 et 1982, (d) Cognehors et Saint-Maurice, (e) les noms, le plan de 1858.

- **Sources** : arrêté du 27 brumaire an X (Bulletin des lois, 3e série, bull. 146, n° 1126 ; lu sur
  l'image de Rondonneau, Collection générale des lois, t. 8, p. 575-576, archive.org
  bub_gb_A25OAAAAYAAJ, `cartes/sorties/decoupes/17300_la-rochelle/ocr/` ; Gallica
  ark:/12148/bpt6k6515730s/f37 À COLLATIONNER) : Est = Angoulins, Aytré, Cognehors, Dompierre,
  Lagord, Périgny, La Rochelle (part sud) ; Ouest = Esnandes, L'Houmeau, Laleu, Marsilly,
  Saint-Maurice, Nieul, La Rochelle (part nord), Saint-Xandre. Loi du 21-29 mai 1858 (Bulletin des
  lois, XIe série, bull. 605, n° 5607 ; lue sur l'OCR SEUL de Duvergier, archive.org
  bub_gb_BtUxAAAAIAAJ, NON COLLATIONNÉE) : Saint-Maurice et Cognehors supprimées, partagées entre
  La Rochelle, Laleu, Lagord, Périgny, Dompierre ; Puilboreau créée ; art. 3, la situation
  cantonale reste la même, sauf la section 6 de Saint-Maurice passée à Lagord (canton Est).
  Décrets 73-655 (JO du 17 juillet 1973), 82-26 (JO du 16 janvier 1982), 85-128 (JO du 30 janvier
  1985), tous dans `jorf_txt/`.
- **Base** : `29365` (La Rochelle) porte `29365#1723` et `#1724` de 1815 à 1941, rien ensuite.
  `18407` (Laleu, ANR close en 1880) porte l'atome entier dans 1723 de 1968 au 1973-09-23, puis
  les neuf fractions `18407#1723` … `#1750` du 1985-03-10 à 2013. Aucune fraction de 1941 à 1968
  ni du 1973-09-23 au 1985-03-10. Lagord, L'Houmeau, Nieul : dans 1750 dès le 1982-03-14 (ils
  étaient du canton I de 1982) ; L'Houmeau, Saint-Xandre sans canton de 1955 à 1982 ; aucune
  commune rurale du 1973-09-23 à 1982. Cognehors et Saint-Maurice n'ont pas d'atome : 1 219 ha
  sans commune avant 1858. Noms de 1723 et 1724 de 1985 à 1999 : « La Rochelle-Est » et
  « La Rochelle-Ouest » (ce sont La Rochelle-I et II).
- **À inscrire** : (a) les neuf fractions de 1985 sur l'atome de La Rochelle (`29365`) et non de
  Laleu, ou dire pourquoi ; (b) Est / Ouest en continu de 1801 au 1973-09-23, sans l'atome entier
  de 1968-1973 ; (c) les cantons I à IV de 1973 et I à VI de 1982, avec leurs communes (1973 : II
  = Dompierre, Esnandes, Lagord, L'Houmeau, Marsilly, Nieul, Puilboreau, Saint-Xandre ; IV =
  Angoulins, Aytré, Châtelaillon, Périgny ; 1982 : I = L'Houmeau, Lagord, Nieul ; V = Esnandes,
  Marsilly, Saint-Xandre, Puilboreau, Dompierre, Périgny ; VI = Aytré, Angoulins, Châtelaillon) ;
  décider sous quels codes (les ancres de 1973 et 1982 sont posées par numéro de canton, I = 1723,
  II = 1724, III = 1741, IV = 1742, V = 1744, VI = 1745 : à réécrire si la base choisit les codes
  des successeurs) ; (d) les communes de Cognehors (Est) et de Saint-Maurice (Ouest) jusqu'en
  1858, Puilboreau créée en 1858 ; (e) les noms.
- **Lignes écrites** le 13 octobre 2026 (commandes dans
  `cartes/sorties/decoupes/17300_la-rochelle/commandes.sh`) : `17300-1985-A` à `-H` (1985-03-10 → 2013,
  source `texte`, conformes), ancres datées `18407#1723` POINT(376500 6570600), 712,6 ha ; `#1724`
  POINT(377000 6571800), 118,5 ha ; `#1741` POINT(378700 6571600), 155,4 ha ; `#1742`
  POINT(378800 6570700), 279,9 ha ; `#1744` POINT(380500 6572200), 135,3 ha ; `#1745`
  POINT(380000 6569000), 543,9 ha ; `#1748` POINT(381200 6571200), 336,8 ha ; `#1749`
  POINT(382300 6569800), 89,2 ha ; `#1750` POINT(375500 6572500), 640,0 ha ; `17300-1982-A` à `-F`
  (1982-03-14 → 1985-03-10, `--morceaux 6`, régime absent) ; `17300-1973-A` à `-C` (1973-09-23 →
  1982-03-14, `--morceaux 4`, régime absent) ; `17300-1858-ville` et `17300-1858-nord` (1858-01-01
  → 1973-09-23, source `main`) ; `17300-an10` (1801-11-18 → 1858-01-01, source `texte`), ancres
  `29365#1723` POINT(379650 6570560) et `29365#1724` POINT(379700 6570950).
- **`17300-1858-nord` est une HYPOTHÈSE, pas un texte** : la limite Saint-Maurice / Cognehors, de
  l'enceinte à Lagord, est sur le plan annexé à la loi de 1858, qui n'a pas été vu ; le tracé
  retenu est celui du décret de 1973 (avenue du 11-Novembre-1918, Champ-de-Mars, Porte-Dauphine,
  1 037 m). Si c'était le ruisseau de Lafond, plusieurs dizaines d'hectares de Fétilly
  changeraient de côté (non chiffré). À réécrire au vu du plan ou du cadastre (AD 17).
  `17300-1858-ville` est la ligne de l'an X prolongée par l'ancien contour communal (ANR
  1790-1858), lecture de l'art. 3 ; ce contour passe jusqu'à 320 m à l'ouest du chemin des
  Remparts (au plus 43,7 ha et 244 logements en jeu).
- **Lectures non tranchées** : rocade Nord / avenue Raymond-Poincaré en 1982, reliées par la voie
  non dénommée du décret de 1985 (l'autre lecture : 29 ha, 500 logements de Laleu vers le III) ;
  chemin rural 7 et chemin vicinal 16 en 1982 (non identifiés, ligne finie par la rue de la
  Tour-Carrée) ; La Faucherie (12,4 ha, sans logement) ; jonction de la gare des marchandises et
  quai du bassin à flot extérieur (1973, 1982) ; viaduc et môle d'escale au canton I en 1985
  (18,6 ha) ; Laleu réunie en 1880, supposée restée à l'Ouest (texte de la réunion non lu).

---

## Vierzon (18279)

### 111. Vierzon de 1973 à 1982 : la ville sans canton, ses communes rurales déjà dans Vierzon-II

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `39847#1829` et `#1830` du 1973-09-23 au 1982-03-14 ; noms Vierzon-I et Vierzon-II de 1973 à 1999. Reste : la place de la République et la concordance rue Romain-Rolland = rue des Ponts.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret n° 73-764 du 2 août 1973, art. 2 et 3 (JO du 4 août 1973, p. 8534-8535 ;
  `jorf_txt/JORF_19730804_180_col.txt`, l. 2421-2453 ; `cantons/communes_coupees_1973_1984.csv`) :
  le canton de Vierzon est divisé en Vierzon-I (la ville seule, au nord de la ligne) et Vierzon-II
  (Nançay, Neuvy-sur-Barangeon, Vouzeron, Saint-Laurent, Vignoux-sur-Barangeon, Massay,
  Saint-Hilaire-de-Court, Méry-sur-Cher, Thénioux et le reste de la ville) ; Saint-Laurent passe
  de Mehun-sur-Yèvre à Vierzon-II (art. 3). Aucun autre texte jusqu'au décret n° 2014-206.
  Copie : `cartes/sorties/decoupes/18279_vierzon/sources.txt`. Texte lu sur l'OCR du JO.
- **Base** : atome entier `39847` dans 1829 de 1815 au 1973-09-23 ; **aucune appartenance
  cantonale de Vierzon du 1973-09-23 au 1982-03-14** ; fractions `39847#1829` et `#1830` du
  1982-03-14 à 2013, justes (1830 porte les neuf communes rurales du texte dès le 1973-09-23 ;
  1829 n'en porte aucune, comme le texte). `unit_version` : 1829 n'a pas de nom de 1941 à 1999
  (le repli donne « Vierzon » de 1982 à 1999, alors que c'est Vierzon-I depuis 1973) ; 1830 n'a
  de version qu'à partir de 1999.
- **À inscrire** : `39847#1829` (Vierzon-I) et `39847#1830` (Vierzon-II) sur 1973-09-23 →
  1982-03-14 ; noms Vierzon-I et Vierzon-II dès le 1973-09-23 (« 1er Canton », « 2e Canton » du
  COG de 1999 = les mêmes unités).
- **Ligne écrite** le 16 octobre 2026 : `18279-1` (1973-09-23 → 2013-01-01, conforme au 1990-01-01), ancres non
  datées `39847#1829` = POINT(630000 6685000), 5 702,5 ha ; `39847#1830` = POINT(629500 6678500),
  1 761,9 ha. Les mêmes ancres joueront de 1973 à 1982 quand les fractions y seront.
- **Reste** : la « place de la République » (prolongement de l'ancien canal) n'est pas localisée,
  l'axe du canal est suivi jusqu'à la rue des Ponts ; la concordance rue Romain-Rolland = rue des
  Ponts vient d'un site d'histoire locale (vierzonitude.fr), à confirmer (plan annexé au décret,
  préfecture du Cher, ou délibération municipale).

## Dinan (22050)

### 112. Dinan : fraction fantôme `11851#2219` (« Lannion ») en 1968-1982, Caouënnec absente de Lannion ; trou 1941-1968

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `11851#2219` retiré (1968-1982) ; `#2211` et `#2212` de 1941 à 1968. Caouënnec était déjà dans 2219 (`120`). `17035#2219` (L'Hermitage-Lorge dans Lannion) retiré aussi, avec `17035#2234`, qui doublait l'atome entier dans 2234 : même défaut du COG de 1968. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : arrêté des consuls du 5 brumaire an X (27 octobre 1801), Bulletin des lois, 3e série,
  B. 125, n° 967 (selon Rondonneau ; Wikipédia donne « n° 225 ») ; lu sur l'image dans Rondonneau,
  Collection générale des lois, t. 8 (1818), p. 482-484 (archive.org bub_gb_A25OAAAAYAAJ, feuillets
  n540-n542 ; `cartes/sorties/decoupes/22050_dinan/sources/`). Deux justices de paix, Dinan (Est) = le midi
  de la ville + Saint-Hélen, Lanvallay, Léhon, Pleudihen, Saint-Solain, Tressaint ; Dinan (Ouest) =
  le nord + Aucaleuc, Bobital, Brusvily, Calorguen, Saint-Carné, le Hinglé, Plouër, Quévert,
  Saint-Samson, Taden, Trélivan, Trévron. Aucun acte ensuite pour la ville avant le décret 2014-150
  (`cantons/chronologie_cantonale.csv` : seulement le découpage d'origine). Gallica (Duvergier,
  t. XIII, p. 108, bpt6k54934475/f119) : bloqué (Cloudflare, 16 octobre 2026), non collationné.
  Source du fantôme : `archives/passes_1968/communes_1968.600.csv` (et `communes_1968_fusion.csv`, l. 8255) :
  la ligne `22,22050,,050,8,19,Caouënnec,327` porte le code 050 de Dinan au lieu de celui de
  Caouënnec (22030 en GEOFLA) — lecture OCR.
- **Base** : `11851#2211` (Dinan-Est) et `11851#2212` (Dinan-Ouest) sur 1815-1941 et 1968-2013,
  rien de 1941 à 1968. En 1968-01-01 → 1982-03-14, une troisième fraction `11851#2219`, unité 2219
  « Lannion », sans `atom_geom` ; Caouënnec-Lanvézéac (22030) n'a PAS l'unité 2219 sur cette
  période (Lannion : Dinan, Lannion, L'Hermitage-Lorge, Ploubezre, Ploulec'h, Rospez). Le même
  défaut touche peut-être L'Hermitage-Lorge (`17035#2219`, Lannion, 1968-1982, à vérifier). La
  fraction en trop empêche sans doute la règle A de `116` (mêmes fractions au 31 décembre 1940 et
  au 1er janvier 1968) de couvrir Dinan en 1941-1968.
- **À inscrire** : retirer `11851#2219` (1968-01-01 → 1982-03-14) ; mettre Caouënnec (22030) dans
  2219 sur la même période (vérifier dans le COG 1968 imprimé : Caouënnec et Lanvézéac séparées
  avant leur fusion) ; poser `11851#2211` et `#2212` de 1941 à 1968 (même régime de 1801 à 2015).
- **Ligne** : `22050-1801` écrite le 16 octobre 2026 (1801-10-27 → 2013-01-01, source `texte`, 2 337 m, conforme à
  blanc à 1830, 1900, 1990, 2005) ; ancres non datées `11851#2211` POINT(327350 6828300) (midi,
  157,3 ha), `11851#2212` POINT(327400 6829800) (nord, 236,9 ha). En 1968-1982 la recette dira
  « FRACTION SANS ANCRE (base) » pour `#2219` tant qu'elle n'est pas retirée.
- **Écart de population à signaler** (pas une correction de base) : les populations légales 2011
  (Est 4 727, Ouest 6 124) suivent les IRIS (nord 101-104 : 6 146 en 2012), donc toute la ville
  intra-muros à l'Est ; la ligne de l'an X donne à l'Ouest le nord de l'intra-muros (14,1 ha,
  494 logements, environ 600 habitants).

## Brive-la-Gaillarde (19031)

### 113. Brive : la ville entière jusqu'en 1982 malgré Brive-Nord / Brive-Sud (1951), communes rurales trouées, régime 1982-1985 absent, Cosnac et Malemort sans canton en 1982-1985

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `6008` entier dans 1906 arrêté au 1951-09-13 (lignes de 1968-1982 retirées) ; `#1906` et `#1930` de 1951 à 1982, les cinq fractions de 1982 à 1985 ; les sept communes de Brive-Sud dans 1930 du 1951-09-13 au 1954 (le trou 1955-1968 et Cosnac 1982-1985 étaient comblés par `120`) ; Malemort dans 1934 de 1982 à 1985 ; noms Brive-Nord, Brive-Sud (1951-1982), Brive-la-Gaillarde-Nord-Est (1982-1999). Alias de `circo/composition_1958.py` corrigé (Brive-Sud → 1930 seul). Reste : le chemin de Bassaler au Tilleul, le « n° 680 ».
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret du 13 septembre 1951 (JO du 14 septembre 1951, p. 9548 ;
  `sources/JORF/JORF_19510914_217.pdf` p. 4 ; `jorf_txt/JORF_19510914_217_col.txt`, l. 553-572) : Brive-Nord
  = la ville au nord de la ligne avenue de Bordeaux … avenue Thiers, « n° 680 », + Dampniat, Ussac,
  Varetz, Venarsal ; Brive-Sud = le reste + Cosnac, La Chapelle-aux-Brocs, Estivals,
  Jugeals-Nazareth, Malemort, Noailles, Nespouls. Décret n° 82-120 du 2 février 1982 (JO du
  4 février 1982, p. 456-457 ; `jorf_txt/JORF_19820204_29_col.txt`, l. 596-668) : Brive-Centre,
  -Nord-Est, -Nord-Ouest, -Sud-Est (+ Cosnac), -Sud-Ouest (+ Noailles, Nespouls, Estivals,
  Jugeals-Nazareth), Malemort (Varetz, Ussac, Malemort, Venarsal, La Chapelle-aux-Brocs,
  Dampniat). Décret n° 85-129 du 29 janvier 1985 (JO du 30 janvier 1985, p. 1275 ;
  `jorf_txt/JORF_19850130_25_col.txt`, l. 2472-2508) : limite Nord-Ouest / Sud-Ouest déplacée.
  Copie : `cartes/sorties/decoupes/19031_brive-la-gaillarde/sources.txt`, images `sources/jo_*.png`.
- **Base** : atome `6008` entier dans 1906 (« Brives ») de 1815 au 1982-03-14 ; **rien du
  1982-03-14 au 1985-03-10** ; fractions `6008#1906` (NE), `#1930` (SE), `#1931` (Centre),
  `#1932` (NO), `#1933` (SO) du 1985-03-10 à 2013 (`fraction_cog`). Communes rurales :
  Ussac, Dampniat, Varetz, Venarsal dans 1906 jusqu'en 1982 (= Brive-Nord, juste) ; Cosnac,
  Jugeals, Malemort, Noailles, Estivals, Nespouls quittent 1906 le 1951-09-13 mais ne sont dans
  1930 (= Brive-Sud) que sur [1954-01-01, 1955-01-01) et [1968-01-01, 1982-03-14) : **trous
  1951-09-13 → 1954 et 1955 → 1968** ; La Chapelle-aux-Brocs dans 1930 seulement en 1954-1955
  (trou 1955 → 1982). 1982-1985 : Jugeals, Noailles, Estivals, Nespouls → 1933, Ussac, Dampniat,
  Varetz, Venarsal, La Chapelle → 1934 (justes) ; **Cosnac (1930) et Malemort (1934) sans canton
  du 1982-03-14 au 1985-03-10**. `unit_version` : 1906 s'appelle « Brives » jusqu'en 1999
  (Brive-Nord de 1951 à 1982, Brive-Nord-Est ensuite) ; 1930 à 1934 n'ont de nom qu'à partir de
  1999 (1930 = Brive-Sud de 1951 à 1982).
- **À inscrire** : `6008#1906` (Brive-Nord) et `6008#1930` (Brive-Sud) sur 1951-09-13 →
  1982-03-14, à la place de `6008` entier dans 1906 ; combler les trous de 1930 pour les sept
  communes de Brive-Sud (1951-09-13 → 1982-03-14) ; les cinq fractions `6008#1906`, `#1930`,
  `#1931`, `#1932`, `#1933` sur 1982-03-14 → 1985-03-10 ; Cosnac dans 1930 et Malemort dans 1934
  sur 1982-03-14 → 1985-03-10 ; noms Brive-Nord / Brive-Sud (1951-1982), Brive-Nord-Est,
  -Sud-Est, -Centre, -Nord-Ouest, -Sud-Ouest, Malemort (1982-1999).
- **Lignes écrites** le 16 octobre 2026 : `19031-51`
  (1951-09-13 → 1982-03-14, `--morceaux 2`), ancres datées `6008#1906` = POINT(583500 6453500)
  1 498,3 ha, `6008#1930` = POINT(583500 6449500) 3 360,1 ha ; `19031-82-A` à `-H`
  (1982-03-14 → 1985-03-10, `--morceaux 5`) et `19031-85-A` à `-H` (1985-03-10 → 2013-01-01),
  ancres datées NE POINT(585800 6453200), SE POINT(585800 6450500), Centre POINT(584700 6452050),
  NO POINT(583000 6453500), SO POINT(581500 6449000). Surfaces 1982 : NE 558,7, SE 2 110,7,
  Centre 139,8, NO 447,9, SO 1 601,3 ha ; 1985 : NO 766,0, SO 1 283,2 ha (les autres inchangées).
- **Reste** : le « chemin rural de Bassaler au Tilleul (depuis son intersection avec la limite
  communale de Noailles) » ne touche plus Noailles ; prolongé par déduction (Siorat, le Mas) :
  +211,9 ha au Sud-Ouest par la D920, −228,7 ha par Lagorse. « n° 680 » du texte de 1951 non
  identifié. Lotissements Yemaux, Ma Maison et usine Vendôme (1985) identifiés par le cadastre
  actuel. Le plan annexé aux décrets (« plans des lieux », préfecture de la Corrèze) trancherait.

## Guéret (23096)

### 114. Guéret-Nord de 1973 à 1999 : l'unité 2319 garde le nom « Guéret »

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : noms « Guéret » (1941-1973) et « Guéret-Nord » (1973-1999) pour 2319. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-717 du 23 juillet 1973 (JO du 25 juillet 1973, p. 8079 ;
  `jorf_txt/JORF_19730725_171_col.txt` ; `cantons/communes_coupees_1973_1984.csv`), art. 1er : « le
  canton de Guéret est divisé en trois cantons ». Guéret-Nord = Saint-Fiel, Glénic, Ajain, Jouillat,
  Ladapeyre + la ville au nord de la voie ferrée Bordeaux-Genève ; Guéret-Sud-Ouest = Saint-Victor,
  La Chapelle-Taillefert, Saint-Christophe, Savennes + la ville à l'ouest de l'axe route de Limoges,
  avenues du Limousin, de la Sénatorerie, de Laure, place Arfeuillère, ruisseau des Chers ;
  Guéret-Sud-Est = Sainte-Feyre, Saint-Laurent, La Saunière + le reste. Le décret vise un « plan des
  lieux » déposé à la préfecture de la Creuse (non vu).
- **Base** : fractions `16355#2319`, `#2326`, `#2327` de 1973-09-23 à 2013-01-01, communes rurales
  conformes au décret. Mais l'unité 2319 n'a pas de `unit_version` de 1941 à 1999 (versions :
  « Guéret » 1815-1941, « Guéret-Nord » 1999-2013) : elle s'affiche sous le nom de `unit`,
  « Guéret », de 1973 à 1999.
- **À inscrire** : `unit_version` 2319 « Guéret-Nord » sur [1973-09-23, 1999-01-01) ; « Guéret » sur
  [1941-01-01, 1973-09-23), où le canton est entier.
- **Lignes** : `23096-1` (voie ferrée) et `23096-2` (D940, Limousin, Sénatorerie, Laure, Arfeuillère,
  Chers) écrites le 18 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`) ; ancres non datées
  `16355#2319` POINT(612800 6565500), `#2327` POINT(611800 6562500), `#2326` POINT(613400 6562300).
  Le nom n'affecte pas le tirage.

## Périgueux (24322)

### 115. Périgueux-Centre de 1973 à 1999 : l'unité 2427 garde le nom « Périgueux »

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : noms « Périgueux » (1941-1973) et « Périgueux-Centre » (1973-1999) pour 2427. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-656 du 13 juillet 1973 (JO du 17 juillet 1973 ;
  `jorf_txt/JORF_19730717_164_col.txt` ; `cantons/communes_coupees_1973_1984.csv`), art. 2 :
  Périgueux-Nord-Est = Trélissac, Château-l'Évêque, Champcevinel + le quartier Saint-Georges (rive
  gauche de l'Isle) ; Périgueux-Centre = la ville délimitée du pont de Coutras à Champcevinel (voie
  ferrée, cimetière, rues Louis-Blanc … Trarieux prolongée) ; Périgueux-Ouest = Chancelade, Marsac,
  Coulounieix-Chamiers + le reste de la ville.
- **Base** : fractions `26489#2427`, `#2449`, `#2450` de 1973-09-23 à 2013-01-01, communes rurales
  conformes au décret (Boulazac et Notre-Dame-de-Sanilhac restent à Saint-Pierre-de-Chignac, 2434).
  L'unité 2427 n'a pas de `unit_version` de 1941 à 1999 (« Périgueux » jusqu'en 1941,
  « Périgueux-Centre » de 1999 à 2013) : elle s'affiche « Périgueux » de 1973 à 1999. Même cas que
  Guéret-Nord (n° 114) et Bergerac (2403). Les unités 2449 et 2450 n'ont de version qu'à partir de
  1999, mais le repli sur le nom de `unit` est juste.
- **À inscrire** : `unit_version` 2427 « Périgueux-Centre » sur [1973-09-23, 1999-01-01) ;
  « Périgueux » sur [1941-01-01, 1973-09-23).
- **Lignes** : `24322-1` (l'Isle, lit de la rivière et non le canal) et `24322-2` (pont de Coutras,
  voie ferrée, cimetière, rues jusqu'à Champcevinel) écrites le 18 octobre 2026 (1973-09-23 →
  2013-01-01, source `texte`) ; ancres non datées `26489#2449` POINT(521900 6456300), `#2427`
  POINT(520900 6456900), `#2450` POINT(519300 6458500). Le nom n'affecte pas le tirage.

## Montbéliard (25388)

### 116. Montbéliard de 1955 à 1982 : la ville sans canton, Bethoncourt sans canton de 1973 à 1982, noms de 1973

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `23194` dans 2514 de 1955 à 1973 ; `#2514` et `#2530` de 1973 à 1982 ; nom Montbéliard-Est dès 1973. Bethoncourt était déjà comblé par `120`. Reste : les concordances de rues.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-814 du 16 août 1973, art. 2 (JO du 17 août 1973, p. 8921-8922 ;
  `jorf_txt/JORF_19730817_190_col.txt`, l. 1558-1594 ; `cantons/communes_coupees_1973_1984.csv`) :
  le canton de Montbéliard est divisé en Montbéliard-Est (Bethoncourt et la partie est de la
  ville) et Montbéliard-Ouest (Aibre, Allondans, Bart, Bavans, Beutal, Bretigney, Désandans, Dung,
  Échenans, Issans, Laire, Lougres, Présentevillers, Raynans, Saint-Julien-lès-Montbéliard,
  Sainte-Marie, Sainte-Suzanne, Semondans, Le Vernoy et le reste de la ville). Aucun autre texte
  jusqu'au décret de 2014 (82-55 ne touche pas la ville ; en 2015 la ville est entière dans le
  canton de Montbéliard). Le décret renvoie aux « plans des lieux » déposés à la préfecture du Doubs
  (non vus). Copie : `cartes/sorties/decoupes/25388_montbeliard/sources.txt`.
- **Base** : atome entier `23194` dans 2514 jusqu'au 1955-01-01, puis **aucune appartenance
  cantonale de la ville du 1955-01-01 au 1982-03-14** (ses communes rurales sont dans 2514 sans
  trou de 1955 à 1973) ; fractions `23194#2514` et `#2530` (source `fraction_cog`) du 1982-03-14 à
  2013. Bethoncourt (atome 4019) dans 2514 jusqu'au 1973-09-23, **sans canton du 1973-09-23 au
  1982-03-14**, puis dans 2514. Les dix-neuf communes rurales de l'Ouest sont dans 2530 dès le
  1973-09-23 (juste). `unit_version` : 2514 n'a pas de version de 1941 à 1999 (le repli donne
  « Montbéliard » de 1982 à 1999, alors que c'est Montbéliard-Est depuis 1973) ; 2530 n'a de
  version qu'à partir de 1999 (repli juste).
- **À inscrire** : atome `23194` dans 2514 du 1955-01-01 au 1973-09-23 ; `23194#2514`
  (Montbéliard-Est) et `23194#2530` (Montbéliard-Ouest) du 1973-09-23 au 1982-03-14 ; Bethoncourt
  dans 2514 du 1973-09-23 au 1982-03-14 ; nom Montbéliard-Est (2514) dès le 1973-09-23.
- **Ligne** : `25388-1` écrite le 18 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`, 3 962 m,
  conforme au 1982-03-14, 1990 et 2005) ; ancres non datées `23194#2514` POINT(986400 6718800),
  910,5 ha ; `23194#2530` POINT(983800 6721000), 588,8 ha. Elles joueront de 1973 à 1982 quand les
  fractions y seront.
- **Reste** : concordances déduites, à confirmer sur le plan du décret : route d'Héricourt = rue de
  la Seigneurie-d'Héricourt ; rue du Bois-d'Allondans = rue Louis-Pardonnet entre les rues
  Joseph-Rossel et de Horbourg ; rue de Cheneau-Prolongée entre Horbourg et Vignes (la route
  d'Allondans donnerait 1,65 ha et 25 logements à l'Ouest).

## Montélimar (26198)

### 117. Montélimar de 1973 à 1985 : la ville, Ancône et La Touche sans canton ; Montélimar-I sans nom jusqu'en 1999

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `23337#2616` et `#2633` de 1973 à 1985 ; noms Montélimar-I et Montélimar-II. Ancône et La Touche étaient déjà comblées par `120`. Reste : l'ancien lit du Roubion.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-718 du 23 juillet 1973, art. 3 (JO du 25 juillet 1973, p. 8080 ;
  `jorf_txt/JORF_19730725_171_col.txt` ; `cantons/communes_coupees_1973_1984.csv`) : le canton de
  Montélimar est divisé en Montélimar-I (Ancône et la ville « au Nord de la rivière le Roubion ») et
  Montélimar-II (Allan, Châteauneuf-du-Rhône, Espeluche, Malataverne, Montboucher-sur-Jabron,
  Portes-en-Valdaine, Puygiron, Rochefort-en-Valdaine, La Touche et la ville au Sud du Roubion).
  Aucun autre texte jusqu'au décret 2014-191, qui reprend « au nord / au sud du Roubion ».
- **Base** : atome `23337` entier dans 2616 jusqu'au 1973-09-23, puis **aucune appartenance de la
  ville du 1973-09-23 au 1985-03-10** ; fractions `23337#2616` et `#2633` (`fraction_cog`) du
  1985-03-10 au 2013-01-01. Ancône (atome 722) et La Touche (atome 18869) **sans canton du
  1973-09-23 au 1985-03-10** ; les huit autres communes du II sont dans 2633 dès le 1973-09-23
  (juste). `unit_version` : 2616 n'a pas de version avant 1999 (le repli affiche « Montélimar » de
  1985 à 1999, alors que c'est Montélimar-I depuis 1973).
- **À inscrire** : `23337#2616` (Montélimar-I) et `23337#2633` (Montélimar-II) du 1973-09-23 au
  1985-03-10 ; Ancône dans 2616 et La Touche dans 2633 sur la même période ; nom Montélimar-I
  (2616) dès le 1973-09-23.
- **Ligne** : `26198-1` écrite le 18 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`,
  9 292 m, conforme au 1985-03-10 et en 2005) ; ancres non datées `23337#2616` nord, 2 297,2 ha ;
  `23337#2633` sud, 2 340,1 ha. Elles joueront de 1973 à 1985 quand les fractions y seront.
- **Reste** : à l'ouest du canal de dérivation (1957), la ligne suit l'« Ancien Lit Roubion » ;
  547 ha au I et 221 ha au II en dépendent (plan du décret non vu).

## Romans-sur-Isère (26281)

### 118. Romans de 1973 à 1985 : la ville sans fraction, Montmiral sans canton

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `29521#2621` et `#2635` de 1973 à 1985 ; noms Romans-sur-Isère (1941-1973), Romans-sur-Isère-I et -II (1973-1999). Montmiral était déjà dans 2635 (`120`). Reste : le passage à niveau.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-718 du 23 juillet 1973, art. 2 (JO du 25 juillet 1973, p. 8079-8080 ;
  `jorf_txt/JORF_19730725_171_col.txt`, l. 1250-1265 ; `cantons/communes_coupees_1973_1984.csv`) :
  Romans-sur-Isère-I = Clérieux, Saint-Bardoux, Peyrins, Mours-Saint-Eusèbe, Geyssans + la ville à
  l'ouest de l'axe rue des Remparts-Saint-Nicolas, rue Nugues, rue François-Pouzin, avenue
  Émile-Zola, route de Génissieux ; Romans-sur-Isère-II = Saint-Paul-lès-Romans, Génissieux,
  Triors, Châtillon-Saint-Jean, Saint-Bonnet-de-Valclérieux, Le Chalon, Saint-Laurent-d'Onay,
  Saint-Michel, Parnans, Crépol, Miribel, Montmiral + le reste de la ville. Aucun autre texte
  avant le décret de 2014. Copie : `cartes/sorties/decoupes/26281_romans-sur-isere/sources.txt`.
- **Base** : atome entier `29521` dans 2621 jusqu'au 1973-09-23 ; **aucune appartenance
  cantonale de la ville du 1973-09-23 au 1985-03-10** ; fractions `29521#2621` (I) et `#2635`
  (II) du 1985-03-10 au 2013-01-01, justes (communes rurales conformes au décret dès le
  1973-09-23, populations INSEE 2011 à 0,1 point de la ligne). **Montmiral (atome 23686) n'a
  pas de canton du 1973-09-23 au 1985-03-10** (2635 seulement à partir de 1985). `unit_version` :
  2621 s'appelle « Romans-sur-Isère » de 1985 à 1999 (repli), « 1er Canton » ensuite.
- **À inscrire** : `29521#2621` (Romans-sur-Isère-I) et `29521#2635` (Romans-sur-Isère-II) sur
  1973-09-23 → 1985-03-10 ; Montmiral dans 2635 sur la même période ; nom
  « Romans-sur-Isère-I » pour 2621 dès le 1973-09-23 (« Romans-sur-Isère » sur [1941, 1973-09-23)).
- **Ligne** : `26281-1` écrite le 18 octobre 2026 (1973-09-23 → 2013-01-01, source `texte`,
  2 241 m, conforme au 1990-01-01 et au 2005-01-01) ; ancres non datées `29521#2621` =
  POINT(860000 6442000), 2 419,7 ha ; `29521#2635` = POINT(864000 6441000), 930,1 ha. Elles
  joueront de 1973 à 1985 quand les fractions y seront.
- **Reste** : le passage de la voie ferrée entre la rue François-Pouzin et l'avenue Émile-Zola
  (29 m en droite) suppose un passage à niveau en 1973, non vérifié.

## Crest (26108)

### 119. Crest : fractions absentes de 1973 à 1985 ; Aouste, Gigors et Saou sans canton de 1955 à 1985 ; Saou à Marsanne en 1968-1973

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `11045#2607` et `#2608` de 1973 à 1985. Aouste, Gigors et Saou étaient déjà comblées par `120`, Saou dans 2608 (plus dans Marsanne). Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : arrêté des consuls du 9 frimaire an X (30 novembre 1801), Bulletin des lois B. 156,
  n° 1206 ; lu sur l'image de Rondonneau, *Collection générale des lois*, t. 8, p. 615-616
  (archive.org `bub_gb_A25OAAAAYAAJ`, feuillets n673-n674 ; copie dans
  `cartes/sorties/decoupes/26108_crest/src/`) : « La rivière de Drôme servira de ligne de démarcation » ;
  Nord sur la rive droite, Sud sur la rive gauche. Aucun acte ensuite jusqu'au décret 2014-191 (la
  commune entière dans le canton de Crest). Gallica (`bpt6k6515730s/f202`) non collationné.
- **Base** : fractions `11045#2607` (Nord) et `#2608` (Sud) de 1815 au 1973-09-23 et du 1985-03-10
  à 2013, **aucune appartenance du 1973-09-23 au 1985-03-10**, alors que les unités 2607 et 2608 y
  ont leurs communes rurales. Aouste-sur-Sye (atome 991) et Gigors-et-Lozeron (15483) **sans canton
  du 1955-01-01 au 1985-03-10** (absentes de `cog1968/communes_1968_fusion.csv` pour la Drôme).
  Saou (35321) **sans canton en 1955-1968 et 1973-1985, et dans 2615 (Marsanne) en 1968-1973** :
  coquille du COG 1968, où Saou porte le code 26536 et où la ligne 26336 « Saurzet » (1 110 hab.,
  canton 15) est un doublon OCR de Sauzet.
- **À inscrire** : `11045#2607` → 2607 et `11045#2608` → 2608 sur [1973-09-23, 1985-03-10) ;
  Aouste-sur-Sye et Gigors-et-Lozeron dans 2607 sur [1955-01-01, 1985-03-10) ; Saou dans 2608 sur
  [1955-01-01, 1985-03-10) (au lieu de 2615 en 1968-1973).
- **Ligne** : `26108-1` écrite le 18 octobre 2026 (1801-11-30 → 2013-01-01, source `texte`,
  3 725 m, conforme en 1820, 1900, 1990 et 2010) ; ancres non datées `11045#2607` =
  POINT(860136 6406754), 1 557,5 ha ; `11045#2608` = POINT(859906 6404002), 809,8 ha. Elles
  joueront de 1973 à 1985 quand les fractions y seront.

## Besançon (25056)

### 121. Besançon de 1973 à 1982 : la ville sans canton, Chalezeule et Chalèze sans canton ; Nord-Est sous le nom « Besançon-Nord » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `3928#2505`, `#2506`, `#2528`, `#2529` de 1973 à 1982 ; Chalezeule et Chalèze dans 2528 ; nom Besançon-Nord-Est de 1982 à 1999. Arcier n'est plus une commune en base (Vaire-Arcier, canton 2513) : rien posé. Reste : l'île Saint-Pierre.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 73-814 du 16 août 1973, art. 1er (JO du 17 août 1973, p. 8921 ;
  `jorf_txt/JORF_19730817_190_col.txt`, l. 1520-1556) : Besançon-Nord est divisé en trois
  cantons, Besançon-Est (Chalezeule, Chalèze, Arcier et la partie est de la ville),
  Besançon-Ouest (la partie ouest de la ville, sans commune rurale) et Besançon-Nord (le reste de
  l'ancien Nord dans la ville). Décret n° 82-55 du 20 janvier 1982 (JO du 22 janvier 1982,
  p. 336-337 ; `jorf_txt/JORF_19820122_18_col.txt`, l. 495-536) : Nord → Nord-Est et Nord-Ouest,
  Ouest → Ouest et Planoise, tous sans commune rurale. Le Sud n'est touché par aucun des deux.
- **Base** : fractions `3928#2505` (Nord) et `#2506` (Sud) de 1815 au 1973-09-23 ; **aucune
  appartenance cantonale de la ville du 1973-09-23 au 1982-03-14** ; six fractions du 1982-03-14
  à 2013 (`#2505`, `#2506` en `geofla`, `#2528` Est, `#2529` Ouest, `#2532` Nord-Ouest, `#2533`
  Planoise en `fraction_cog`), justes (populations INSEE 2011 à 0,7 point au plus des morceaux).
  **Chalezeule (25112) et Chalèze (25111) n'ont pas de canton du 1973-09-23 au 1982-03-14**
  (2505 avant, 2528 après). Beure (Sud) est continu. `unit_version` : 2505 s'appelle
  « Besançon-Nord » de 1982 à 1999 (version de 1870), alors que c'est Besançon-Nord-Est depuis le
  décret 82-55 ; 2528, 2529, 2532, 2533 n'ont de version qu'à partir de 1999 (repli juste).
- **À inscrire** : `3928#2505` (Nord), `#2506` (Sud), `#2528` (Est), `#2529` (Ouest) sur
  1973-09-23 → 1982-03-14 ; Chalezeule et Chalèze dans 2528 sur la même période (et Arcier si la
  base l'a encore comme commune) ; nom « Besançon-Nord-Est » pour 2505 dès le 1982-03-14.
- **Lignes** : écrites le 18 octobre 2026, source `texte`. `25056-1801-doubs` (1801-10-19 →
  1973-09-23) ; `25056-1973-doubs`, `-est-ouest`, `-est-nord`, `-ouest-nord` (1973-09-23 →
  1982-03-14, quatre morceaux) ; `25056-1982-doubs`, `-est-ouest`, `-est-nordest`, `-ouest-nord`,
  `-vesoul`, `-kennedy` (1982-03-14 → 2013-01-01). Ancres datées 1973-1982, prêtes pour quand les
  fractions y seront : `#2505` POINT(928500 6689500), 3 397,8 ha ; `#2506` POINT(928700 6686000),
  475,5 ha ; `#2528` POINT(929700 6687300), 698,5 ha ; `#2529` POINT(927200 6685000), 1 936,4 ha.
- **Reste** : l'île Saint-Pierre est mise à l'Ouest à partir de 1973 sur la foi du décret
  2014-240 (« île Saint-Pierre incluse » dans Besançon-6), le décret de 1973 ne l'excluant que de
  l'Est ; le plan des lieux de 1973 (préfecture du Doubs) trancherait. Arrêté de l'an X lu dans
  Rondonneau, à collationner sur Gallica (ark:/12148/bpt6k6566479p/f206).

## Louviers (27375)

### 122. Louviers de 1982 à 1992 : la ville sans fraction, alors que ses communes rurales sont déjà partagées ; Louviers-Nord sous le nom « Louviers » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `20191#2721` et `#2739` de 1982 à 1992 ; nom Louviers-Nord dès 1982. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 82-56 du 20 janvier 1982, art. 3 (JO du 22 janvier 1982, p. 337 ;
  `jorf_txt/JORF_19820122_18_col.txt`, l. 648-666) — le même décret que pour Évreux (n° 71) :
  Louviers est divisé en Louviers-Nord et Louviers-Sud. Wikipédia (« Liste des cantons de
  l'Eure ») : un seul canton de 1801 à 1982 ; le décret 2014-241 remet la ville entière dans le
  canton de Louviers.
- **Base (rebuild du 20 octobre 2026)** : atome 20191 entier dans 2721 jusqu'au 1982-03-14 ;
  fractions `20191#2721` (Louviers-Nord) et `20191#2739` (Louviers-Sud) du 1992-03-22 au
  2013-01-01 seulement ; **rien pour la ville du 1982-03-14 au 1992-03-22**, alors que les
  communes rurales y sont déjà partagées (6 dans 2721, 12 dans 2739 au 1985-01-01). Même trou
  qu'à Évreux. `unit_version` de 2721 : « Louviers » jusqu'en 1941, rien ensuite, « Louviers-Nord »
  à partir de 1999 seulement ; le repli affichera « Louviers » de 1982 à 1999 (comme Guéret-Nord,
  n° 114).
- **À inscrire** : `20191#2721` → 2721 et `20191#2739` → 2739 du 1982-03-14 au 1992-03-22.
  Communes du décret — Nord : Andé, Heudebouville, Incarville, Saint-Étienne-du-Vauvray,
  Saint-Pierre-du-Vauvray, Vironvay ; Sud : Acquigny, Amfreville-sur-Iton (« Anfreville »),
  Crasville (« Crosville » au JO), La Haye-le-Comte, La Haye-Malherbe, Hondouville,
  Le Mesnil-Jourdain, Pinterville, Quatremare, Surtauville, Surville, La Vacherie.
  Nom « Louviers-Nord » pour 2721 dès le 1982-03-14.
- **Lignes** : `27375-1` écrite le 20 octobre 2026, source `texte`, 1982-03-14 → 2013-01-01,
  ancres non datées `#2721` POINT(565000 6905500), 1 527,2 ha, `#2739` POINT(566500 6901800),
  1 181,2 ha ; elles joueront dès l'inscription.

## Bernay (27056)

### 123. Bernay-Est / Bernay-Ouest commencent en 1992 au lieu de 1985 ; la ville sans canton de 1982 à 1985

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `3797` dans 2705 de 1982 à 1985 ; `#2705` et `#2741` de 1985 à 1992 ; noms Bernay-Ouest et Bernay-Est dès 1985. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 85-145 du 31 janvier 1985, art. 2 (JO du 1er février 1985, p. 1380 ;
  `jorf_txt/JORF_19850201_27_col.txt`, l. 1382-1424 — l'OCR écrit « Bemay »). Wikipédia
  (« Liste des cantons de l'Eure ») : un seul canton de l'an X à 1985 ; le décret 2014-241 remet
  la ville entière dans le canton de Bernay.
- **Base (rebuild du 20 octobre 2026)** : atome 3797 entier dans 2705 jusqu'au 1982-03-14, puis
  **sans canton jusqu'au 1985-03-10** ; fractions `3797#2705` (Ouest) et `3797#2741` (Est)
  seulement à partir du 1992-03-22. Les communes rurales de Bernay-Est (Carsix,
  Corneville-la-Fouquetière, Fontaine-l'Abbé, Menneval, Saint-Aubin-le-Vertueux,
  Saint-Clair-d'Arcey, Saint-Léger-de-Rôtes, Serquigny) sont dans 2741 dès le 1985-03-10.
  `unit_version` ne nomme 2741 « Bernay-Est » et 2705 « Bernay-Ouest » qu'à partir de 1999.
- **À inscrire** : 3797 dans 2705 du 1982-03-14 au 1985-03-10 ; `3797#2705` et `3797#2741` du
  1985-03-10 au 1992-03-22 ; les noms Bernay-Ouest / Bernay-Est dès le 1985-03-10.
- **Ligne** : `27056-1` écrite le 20 octobre 2026, source `texte`, 1985-03-10 → 2013-01-01,
  ancres non datées `#2705` POINT(522100 6892000), 1 234,5 ha, `#2741` POINT(527100 6889500),
  1 176,8 ha ; elles joueront dès l'inscription.

### 124. Fraction fantôme de Bézu-la-Forêt dans le canton de Bernay (1968-1982)

- **Fait en amont (constaté le 23 octobre 2026)** : `4164#2705` n'est plus en base ; Bézu-la-Forêt est entière dans 2722 de 1941 à 1999 (`96`, lecture de 1968 corrigée). Entrée close.

- **Base** : `4164#2705` (Bézu-la-Forêt, canton 2705 Bernay) du 1968-01-01 au 1982-03-14, à côté
  de `4164#2722` (Lyons).
- **Cause** : `cog1968/communes_1968_fusion.csv` l. 10492, « Bosc-Renoull-en-Ouche », doublon
  OCR de Bosc-Renoult-en-Ouche (27088, l. 10512), porte le code 066 de Bézu-la-Forêt et le
  canton 05 de Bernay (même cas que Saou / « Saurzet », n° 119).
- **À inscrire** : supprimer `4164#2705` ; Bézu-la-Forêt entière dans 2722 de 1968 à 1982.

## Valence (26362)

### 125. Valence : régimes 1964 (Nord / Sud) et 1973 (I à III) absents ; Bourg-lès-Valence et Saint-Marcel sans canton de 1973 à 1985

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : a) `38655` entier arrêté au 1964-03-08 (lignes 1968-1973 retirées), `#2629` et `#2630` de 1964 à 1973 ; Étoile (dès 1941), Beaumont, Beauvallon, Portes (dès 1955) dans 2629 jusqu'en 1964, puis 2630 jusqu'en 1968 ; Montéléger 2629 puis 2630 jusqu'en 1973. b) `#2629`, `#2630`, `#2631` de 1973 à 1985 ; la correspondance I / II / III = 2629 / 2630 / 2631 est retenue (le décret 84-1224 garde la même géographie, et les codes de 1985 suivent ses numéros) ; Bourg-lès-Valence et Saint-Marcel dans 2632. Noms Valence-Nord / -Sud (1964-1973), Valence-I à IV. Reste : rien.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Sources** : décret du 28 janvier 1964 (JO du 30 janvier 1964, p. 1092 ;
  `jorf_txt/JORF_19640130_25_col.txt`, l. 2124-2161) ; décret n° 73-718 du 23 juillet 1973,
  art. 1er (JO du 25 juillet 1973, p. 8079-8080 ; `JORF_19730725_171_col.txt`, l. 1192-1240) ;
  décret n° 84-1224 du 24 décembre 1984 (JO du 30 décembre 1984, p. 4147 ;
  `JORF_19841230_305_col.txt`, l. 14493-14568).
- **Base (rebuild du 20 octobre 2026)** : la ville entière dans 2629 de 1955 au 1973-09-23 ;
  aucune fraction du 1973-09-23 au 1985-03-10 ; fractions `38655#2629`, `#2630`, `#2631`,
  `#2636` (I à IV) du 1985-03-10 au 2013-01-01, justes (populations 2011 à 0,5 point des
  morceaux).
- **À inscrire** :
  a) 1964-03-08 → 1973-09-23 : `38655#2629` (Valence-Nord) et `#2630` (Valence-Sud) au lieu de
     38655 entier. Codes lus sur les communes rurales : Bourg et Saint-Marcel en 2629 ; Beaumont,
     Beauvallon, Étoile, Portes en 2630 (« Valence 2e canton ») en 1968-1973. Pour 1964-1968,
     mettre les communes du Sud en 2630 : Beaumont, Beauvallon et Portes n'ont aucun canton de
     1955 à 1968, Étoile aucun de 1941 à 1968, Montéléger aucun de 1955 à 1973. Noms
     Valence-Nord / Valence-Sud de 2629 / 2630 pour 1964-1973 absents de `unit_version`.
  b) 1973-09-23 → 1985-03-10 : `38655#2629` (Valence-I), `#2630` (II), `#2631` (III), sans
     commune rurale. Bourg-lès-Valence et Saint-Marcel-lès-Valence n'ont aucun canton de 1973 à
     1985 : canton 2632 Bourg-lès-Valence au décret 73-718. Correspondance I/II/III =
     2629/2630/2631 SUPPOSÉE, à vérifier avant inscription.
- **Lignes** : écrites le 20 octobre 2026, source `texte`. `26362-1964-ns` (1964-03-08 →
  1973-09-23) ; `26362-1973-i`, `-1973-ii-iii` (→ 1985-03-10) ; `26362-1985-i`, `-1985-iii-iv`,
  `-1985-ii-iv` (→ 2013-01-01). Ancres datées prêtes : 1964 `#2629` POINT(850500 6428800),
  2 024,5 ha, `#2630` POINT(849000 6424500), 1 644,9 ha ; 1973 `#2629` POINT(849000 6427800),
  341,5 ha, `#2630` POINT(848500 6424800), 1 400,9 ha, `#2631` POINT(852000 6427000), 1 927,0 ha.

## Vernon (27681)

### 126. Vernon de 1982 à 1992 : la ville sans fraction, alors que ses communes rurales sont déjà partagées ; Vernon-Nord sous le nom « Vernon » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 124` (23 octobre 2026)** : `39507#2736` et `#2740` de 1982 à 1992 ; noms Vernon-Nord et Vernon-Sud dès 1982. Reste : la rue Latérale, le prolongement vers Port-Villez.
  Ce qui suit est l'entrée d'avant l'inscription.

- **Source** : décret n° 82-56 du 20 janvier 1982, art. 2 (JO du 22 janvier 1982, p. 337 ;
  `jorf_txt/JORF_19820122_18_col.txt`, l. 631-647, relu sur `sources/JORF/JORF_19820122_18.pdf` p. 5) —
  même décret que Louviers (n° 122) et Évreux (n° 71) : Vernon est divisé en Vernon-Nord et
  Vernon-Sud. Le décret 2014-241 remet la ville entière dans le canton de Vernon. Rien dans
  `docs/gaudillere/`.
- **Base** : atome 39507 entier dans 2736 jusqu'au 1982-03-14 ; fractions `39507#2736` (Nord) et
  `39507#2740` (Sud) du 1992-03-22 au 2013-01-01 seulement ; **rien pour la ville du 1982-03-14 au
  1992-03-22**, alors que les communes rurales y sont déjà partagées au 1985-01-01 (7 dans 2736 :
  Chambray, La Chapelle-Réanville, Sainte-Colombe-près-Vernon, Saint-Just, Saint-Marcel,
  Saint-Pierre-d'Autils, Villez-sous-Bailleul ; 6 dans 2740 : Douains, Houlbec-Cocherel,
  La Heunière, Mercey, Rouvray, Saint-Vincent-des-Bois — conformes au décret). `unit_version` de
  2736 : « Vernon » jusqu'en 1941, rien ensuite, « Vernon-Nord » à partir de 1999. À côté :
  Blaru et Port-Villez (unité 7802, Yvelines) portent le nom « Arpajon » en 1995.
- **À inscrire** : `39507#2736` → 2736 et `39507#2740` → 2740 du 1982-03-14 au 1992-03-22 ; noms
  « Vernon-Nord » pour 2736 et « Vernon-Sud » pour 2740 dès le 1982-03-14.
- **Lignes** : `27681-1` écrite le 21 octobre 2026, source `texte`, 1982-03-14 → 2013-01-01,
  ancres non datées `#2736` POINT(590000 6890000), 1 561,0 ha, `#2740` POINT(588500 6888000),
  1 864,7 ha ; elles joueront dès l'inscription. Questions ouvertes : la « rue Latérale » (lue :
  cité des Champsbourgs et rue du Colonel-Léo-Levasseur, le long de la voie Paris-Le Havre ;
  population au Nord 34,5 % contre 33,9 % légale ; l'autre lecture, rue Claude-Monet, 46,1 %) ;
  le prolongement sans texte jusqu'à Port-Villez par la voie ferrée (variante par la rue du
  Croquet : 9,1 ha, 64 logements). Fichiers de travail : `cartes/sorties/decoupes/27681_vernon/`.

---

## Dreux (28134)

### 127. Dreux : régime de 1973 (Nord-Est / Sud-Ouest) absent ; fractions de 1982 seulement depuis 1998

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)**, règle du 13 octobre : Nord-Est = 2813, Sud-Ouest = 2828, fractions et douze communes du Sud-Ouest de 1973 à 1982 ; ancres datées posées ; circonscription 28-02@1958 (`183`).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : les trois fractions de 1982 (#2813, #2827, #2828) du 1982-03-14 au 1998-03-15, et le nom Dreux-Est (2813) de 1982 à 1999. Reste : le régime de 1973 (Nord-Est / Sud-Ouest), dont il faut créer les deux unités, ainsi que leurs ancres.

- **Sources** : décret 73-719 du 23 juillet 1973 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt`, l. 1294-1401, art. 2 l. 1382-1400 ; absent de
  `cantons/communes_coupees_1973_1984.csv`) ; décret 82-27 du 15 janvier 1982 (JO du 16 janvier
  1982, `jorf_txt/JORF_19820116_13_col.txt`, l. 1145-1179 ; `communes_coupees_1973_1984.csv`
  l. 412-414) ; décret de 2014 (Dreux-1), lu sur la seule transcription de Wikipédia, qui reprend
  la ligne Ouest / Est de 1982 en traduisant les anciens noms. Rien dans `docs/gaudillere/`.
- **Base** : 12219 entière dans 2813 jusqu'au 1973-09-23 ; rien pour la ville ni pour ses communes
  rurales du 1973-09-23 au 1982-03-14 ; communes rurales dans 2813 / 2827 / 2828 dès le
  1982-03-14, mais fractions `12219#2813`, `#2827`, `#2828` seulement à partir du 1998-03-15 ;
  pas de nom « Dreux-Est » pour 2813 avant 1999.
- **À inscrire** : les unités Dreux-Nord-Est et Dreux-Sud-Ouest (1973-09-23 → 1982-03-14), leurs
  communes (SO : Allainville, Aunay-sous-Crécy, Boissy-en-Drouais, Crécy-Couvé, Garancières,
  Garnay, Louvilliers, Luray, Marville-Moutiers-Brûlé, Saulnières, Tréon, Vernouillet ; NE :
  La Chapelle-Forainvilliers, Charpont, Chérisy, Écluzelles, Germainville, Mézières-en-Drouais,
  Montreuil, Ouerre, Sainte-Gemme-Moronval, Vert-en-Drouais) et les deux fractions de Dreux ; les
  trois fractions de 1982 dès le 1982-03-14 ; le nom Dreux-Est de 2813 dès 1982.
- **Lignes** : écrites le 21 octobre 2026, source `texte`. `28134-1` (1973-09-23 → 1982-03-14,
  sans ancre ; points proposés SO POINT(580900 6848300), NE POINT(578500 6851500)) ; `28134-2`
  (Ouest / Est) et `28134-3` (Sud), 1982-03-14 → 2013-01-01, ancres datées `#2827` Ouest
  POINT(577500 6851500), `#2813` Est POINT(581200 6849700), `#2828` Sud POINT(580900 6848300).
  Logements BD TOPO à 1,8 point au plus des populations légales 2011. Questions ouvertes : le
  départ sur la limite de Montreuil (lecture de 2014) alors que 1982 dit Chérisy ; la sente 74 et
  la « rue La Fayette » (1,44 ha, 10 logements), que les plans du décret, à la préfecture,
  trancheraient. Fichiers de travail : `cartes/sorties/decoupes/28134_dreux/`.

---

## Ajaccio (2A004)

### 129. Ajaccio : régime de 1973 (Ajaccio-I à V) absent ; Alata, Villanova, Appietto, Afa, Bastelicaccia sans canton de 1973 à 1982

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)** : I à V = 2A01, 2A63-2A66 dès 1973 (décision d'Adrien) ; Alata et Villanova au IV, Appietto, Afa, Bastelicaccia au V.

- **Non inscrit par `144` (15 novembre 2026)** : les unités de 1973-1976 (codes 20xx) n'existent pas. Les codes 2A01 et 2A63-2A66 sont seulement « sans doute » ceux de 1973. C'est à Adrien de trancher : réutiliser les 2Axx dès 1973, comme 2A55 et 2A70 le font déjà, ou créer les unités 20xx. Le constat de la base a aussi changé (voir les surprises).

- **Sources** : décret 73-825 du 18 août 1973 (JO du 19 août 1973, p. 9014-9015,
  `jorf_txt/JORF_19730819_192_col.txt`, l. 940-1080) : le canton d'Ajaccio est remplacé par
  Ajaccio-I (Ouest-Ville), II (Vieille-Ville-Sud), III (Centre-Ville-Nord), IV (Nord, avec Alata et
  Villanova) et V (Est, avec Appietto, Afa et Bastelicaccia). Décret 82-121 du 2 février 1982 (JO
  du 4 février 1982, p. 457-458, `jorf_txt/JORF_19820204_29_col.txt`, l. 728-822) : crée VI et VII,
  redélimite IV et V. C'est le point « Corse 1975 : 7 communes sans unité » de `sql/110` § 6 bis.
- **Base** : Ajaccio entière dans 2001 jusqu'au 1973-09-23 ; fractions `339#2A01`, `#2A63`,
  `#2A64`, `#2A65`, `#2A66`, `#2A72`, `#2A73` seulement à partir du 1982-03-14 (date du scrutin,
  cohérente avec le décret 82-121) ; Alata, Villanova, Appietto, Afa et Bastelicaccia sans canton
  du 1973-09-23 au 1982-03-14.
- **À inscrire** : les unités Ajaccio-I à V du 1973-09-23 au 1982-03-14 (codes 20xx jusqu'au
  1976-01-01, puis 2Axx — sans doute 2A01, 2A63 à 2A66 comme ensuite), les appartenances des cinq
  fractions sur cette période, et les communes rurales : Alata et Villanova au IV, Appietto, Afa et
  Bastelicaccia au V.
- **Lignes** : écrites le 23 octobre 2026, source `texte`. Passe 1973 (`2A004-1973-*`, cinq
  lignes, `--morceaux 5`) avec ancres datées prêtes : I POINT(1172000 6107500), II POINT(1176650
  6108100), III POINT(1176450 6108900), IV POINT(1173000 6110500), V POINT(1178500 6109800). Passe
  1982 (`2A004-1982-*`, sept lignes). La limite IV / V de 1973 est une DÉDUCTION des listes de voies
  du décret (27,2 ha d'écart avec 1982). Fichiers de travail : `cartes/sorties/decoupes/2A004_ajaccio/`.

---

## Quimper (29232)

### 130. Quimper : aucune appartenance de 1955 à 1992 ; régimes de 1973 (I / II) et 1985 (I / II / III) absents

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la ville entière en 2935 de 1955 à 1973 ; #2935 et #2948 de 1973 à 1985, codes confirmés par l'annexe VII (`mouvements_cantonaux.csv`) ; les trois fractions de 1985 à 1992 ; Ergué-Gabéric de 2935 à 2948 de 1973 à 1985 ; en complément, les noms Quimper-I, II et III.

- **Sources** : décret 73-720 du 23 juillet 1973 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt`, l. 1433-1458) ; décret 85-74 du 22 janvier 1985 (JO du
  23 janvier 1985, p. 932-933, `jorf_txt/JORF_19850123_19_col.txt`, l. 3526-3553) ; décret
  2014-151 (transcription Wikipédia, non collationnée), qui confirme le centre de 1985.
- **Base** : l'atome `28471` n'a aucune appartenance cantonale du 1955-01-01 au 1992-03-22. Les
  atomes absorbés le 13 février 1960 (`12839` Ergué-Armel, `18125` Kerfeunteun, `26405` Penhars)
  s'arrêtent en 1955. Ergué-Gabéric (`12840`), Plomelin (`27177`) et Pluguffan (`27265`) n'ont rien
  du 1973-09-23 au 1992-03-22. Le nom de 2935 reste « Quimper » de 1992 à 1999.
- **À inscrire** : 1955-1973, Quimper entière (et les trois communes jusqu'en 1960) dans 2935 ;
  1973-09-23 → 1985-03-10, fractions `28471#2935` (Quimper-I, avec Plomelin et Pluguffan) et
  `28471#2948` (Quimper-II, avec Ergué-Gabéric), codes déduits de `cantons/mouvements_cantonaux.csv`
  et non lus dans le COG ; 1985-03-10 → 1992-03-22, les trois fractions telles qu'en 1992
  (Ergué-Gabéric en 2948, Plomelin et Pluguffan en 2952).
- **Lignes** : écrites le 23 octobre 2026, source `texte`. `29232-1` (1973-09-23 → 1985-03-10,
  `--morceaux 2`, ancres datées I POINT(171000 6792000) au nord, II POINT(172500 6787500) au sud :
  lecture de « à gauche » d'une ligne parcourue d'ouest en est, à confirmer) ; `29232-2` et
  `29232-3` (1985-03-10 → 2013-01-01 ; III ancré deux fois, lobe sud de 193 ha). Logements BD TOPO
  à 1,2 point au plus des populations légales 2011. Fichiers : `cartes/sorties/decoupes/29232_quimper/`.

---

## Brest (29019)

### 131. Brest : rien de 1973 à 1992 ; cantons IV, VI, VII, VIII sans unité ; noms de 1991 ; atome entier sous Brest-3 de 1968 à 1973

- **Trié le 23 décembre 2026 — reste, faute de source** : limites de 1945 à 1973 ; Bohars, Gouesnou et Guilers sont en base de 1955 à 2013.
- **Complété le 22 décembre 2026** : Brest IV, VI, VII et VIII = 2953, 2947, 2944, 2950 de 1973 à 1992, `villes.sql § 231`.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : I, II, III et V (2903, 2904, 2905, 2945) de 1973 à 1992, Plouzané et Guilers à I, les noms de 91-211 au 1992-03-22 et, en complément, les noms I, II, III et V de 1973 à 1992. Reste : IV, VI, VII et VIII, unités à créer (avec leurs ancres) ; Guilers de 1985 à 1992 ; Bohars et Gouesnou ; le régime de 1945-1973, sans texte.

- **Sources** : arrêté du 7 brumaire an X (Rondonneau t. 8 p. 512, feuillet n570) ; décret 73-720
  (JO du 25 juillet 1973) ; décret 85-74 (JO du 23 janvier 1985) ; décret 91-211 du 27 février 1991
  (texte intégral lu sur Légifrance, `cartes/sorties/decoupes/29019_brest/decret_91-211.txt`).
- **Base** : trois fractions de 1815 à 1941 sur 573 ha ; aucune fraction entre 1941 et 1973, et
  l'atome 5761 entier sous Brest-3 de 1968-01-01 à 1973-09-23 (artefact : trois cantons après la
  fusion du 29 avril 1945) ; aucune appartenance pour Brest, Bohars, Guilers, Gouesnou, Guipavas,
  Le Relecq-Kerhuon et Plouzané du 1973-09-23 au 1992-03-22 ; 2903 nommé « Brest-Ville », 2904 et
  2905 « Brest-2 », « Brest-3 » de 1992 à 1999.
- **À inscrire** : les unités Brest-IV, VI, VII et VIII (I, II, III, V = 2903, 2904, 2905, 2945,
  déjà ancrés) ; 1973 : Plouzané et Guilers dans I, Bohars, Gouesnou, Guipavas, Le Relecq-Kerhuon
  dans VII ; 1985 : Guilers passe à VII, canton de Guipavas créé (Guipavas, Le Relecq-Kerhuon) ;
  une `unit_version` au 1992-03-22 pour les noms de l'art. 3 du décret 91-211 (Brest-Plouzané,
  Brest-Recouvrance, Brest-Centre, Brest-Bellevue). Ancres à poser le jour de l'inscription :
  1985 IV POINT(149034 6836462), VI POINT(146060 6838588), VII nord POINT(146810 6840987), VII sud
  POINT(143686 6837183), VIII POINT(147883 6838123) ; 1973 IV POINT(149034 6836462), VI
  POINT(146663 6838642), VII POINT(146829 6840978).
- **Sans texte** : la 4e section de l'an X (limite Brest-1 / Brest-2) et le régime 1945-1973.
  Hypothèse pour ce dernier : Brest-3 = ouest de la Penfeld (Recouvrance et ancienne
  Saint-Pierre-Quilbignon, 1 879 ha, ligne 1991-L4) ; ligne `29019-1801-P` prête, non écrite.
- **Lignes** : écrites le 23 octobre 2026, source `texte` : dix lignes 1991 (1992-03-22 →
  2013-01-01), dix 1985 (`--morceaux 9 --vides-admis 5`), six 1973 (`--morceaux 7 --vides-admis 3`).
  Population des IRIS au prorata des surfaces à 0,7 point au plus des fractions 2011. Fichiers :
  `cartes/sorties/decoupes/29019_brest/`.

---

## Bastia (2B033)

### 132. Bastia : rien de 1941 à 1982 ; régime de 1973 (Bastia-I à V) absent ; Furiani sous Terravecchia de 1954 à 1973

- **Trié le 23 décembre 2026 — reste, faute de source** : Furiani de 1941 à 1973.
- **Inscrit par `sql/179` (9 décembre 2026)** : I à V = 2B03, 2B04, 2B67-2B69 de 1973 à 1982, Furiani au V. Reste Furiani 1941-1973 (« à vérifier »).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : #2003 et #2004 de 1941 à 1973, sur le régime de 1815 (ligne HYPOTHESE déjà acceptée pour 1815-1941). Reste : Furiani (« à vérifier ») ; Bastia-I à V de 1973 à 1982 : unités 20xx à créer, même arbitrage qu'Ajaccio.

- **Sources** : décret 73-825 du 18 août 1973, art. 2 (JO du 19 août 1973,
  `jorf_txt/JORF_19730819_192_col.txt`, l. 1079-1139) : Bastia-I (Centre), II (Fango), III
  (Turette), IV (Cimbalo), V (Montesoro, avec Furiani), par listes de voies et de quartiers. Décret
  82-53 du 20 janvier 1982 (JO du 22 janvier 1982, `jorf_txt/JORF_19820122_18_col.txt`,
  l. 346-364) : divise le V en V-Lupino et VI-Furiani-Montesoro. Loi 75-356 : son tableau imprime
  « Bastia (cantons I à IV) » alors que sa liste des circonscriptions en compte cinq. C'est le
  point « Corse 1975 » de `sql/110` § 6 bis. Avant 1973 : aucun texte de limite (le décret de 1811
  ne borne pas) ; un recueil médical de 1873 et une thèse de 1921 (archive.org) placent la limite
  aux ponts du Guadello.
- **Base** : `2849#2003` (Terravecchia) et `#2004` (Terranova) seulement du 1815-01-01 au
  1941-01-01 ; aucune fraction du 1941-01-01 au 1982-03-14. Furiani en 2004 jusqu'en 1941, sans
  canton de 1941 à 1954, en 2003 (Terravecchia) de 1954 au 1973-09-23 (le recueil de 1873 la met à
  Terranova), puis sans canton jusqu'en 1982.
- **À inscrire** : la ville en deux fractions (2003, 2004) de 1941 au 1973-09-23, et Furiani en
  2004 sur cette période, à vérifier ; les unités Bastia-I à V du 1973-09-23 au 1982-03-14 (codes
  20xx jusqu'en 1976, puis 2B03, 2B04, 2B67, 2B68, 2B69), leurs cinq fractions, et Furiani au V.
- **Lignes** : écrites le 23 octobre 2026. `2B033-1815-TV-TN` (1815 → 1973-09-23, source `main`,
  HYPOTHESE : limite de 1973 entre {I, II} et {III, IV, V}, sur le Guadello en ville ; ancres
  datées 2003 POINT(1228300 6199500), 2004 POINT(1227500 6196500)). Passe 1973 (`--morceaux 5`,
  ancres datées I POINT(1228480 6199200), II POINT(1227800 6199850), III POINT(1227367 6198266),
  IV POINT(1228760 6198640), V POINT(1227500 6196500)). Passe 1982, six lignes. Lignes de 1973
  tracées à mi-distance des voies listées (Voronoi), bornées par la limite Bastia-1 / 2 de 2014 et
  le V de 1982 ; population à 1,4 point au plus des fractions 2011. Questions : le Macchione
  (33,6 ha, environ 907 habitants) donné au III / IV contre la liste de 1973 ; les parcelles de
  1982 (droite de 434 m). Fichiers : `cartes/sorties/decoupes/2B033_bastia/`.

---

## Pessac (33318)

### 133. Pessac de 1973 à 1982 : la ville sans canton, et les communes du canton de Villenave-d'Ornon sous le code de Pessac

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : quatre communes de 3335 à 3357 de 1973 à 1982, et Pessac entière à 3335.

- **Source** : décret 73-657 du 13 juillet 1973 (JO du 17 juillet 1973, p. 7705-7706,
  `jorf_txt/JORF_19730717_164_col.txt`, l. 1509-1521) : art. 4, création du canton de
  Villenave-d'Ornon (Villenave-d'Ornon, Gradignan, Canéjan, Cestas) ; art. 5, l'ancien canton de
  Pessac « est composé de la seule commune de Pessac ».
- **Base**, du 1973-09-23 au 1982-03-14 : Villenave-d'Ornon (40291), Gradignan (15901), Canéjan
  (6784) et Cestas (7577) sous le code 3335 (Pessac) ; Pessac (26588) sans appartenance cantonale.
  Mineur : `unit_version` ne nomme pas 3335 / 3362 entre 1941 et 1999 (3335 s'affiche « Pessac »
  en 1982 au lieu de Pessac-I).
- **À inscrire** : 40291, 15901, 6784, 7577 en 3357 (Villenave-d'Ornon) du 1973-09-23 au
  1982-03-14 ; 26588 entier en 3335 sur la même période.
- **Lignes** : aucune n'en dépend. `33318-1` (décret 82-29, 1982-03-14 → 2013-01-01) écrite le
  25 octobre 2026, ancres 26588#3335 POINT(413500 6418500), 26588#3362 POINT(406000 6417000).
  Fichiers : `cartes/sorties/decoupes/33318_pessac/`.

---

## Mérignac (33281)

### 134. Mérignac sans canton de 1955 à 1968 et de 1973 à 1982 (à vérifier)

- **Trié le 23 décembre 2026 — reste, faute de source** : Mérignac de 1955 à 1968, décret de 1957 non lu.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : la commune entière à 3351 de 1973 à 1982. Le décret 73-657 ne cite Mérignac que comme limite de Bordeaux-IV et VIII. Reste : 1955-1968, où la base met désormais Mérignac à 3335 (Pessac), et le décret de 1957, non lu.

- **Source** : canton de Mérignac détaché de celui de Pessac par le décret du 24 septembre 1957
  (référence relevée par l'agent de découpe, non collationnée) ; décret 82-29 du 15 janvier 1982,
  art. 4 (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`, l. 1285-1297) pour la
  division en Mérignac-I / II.
- **Base** : `22085` (Mérignac) en 3351, atome entier, de 1968 au 1973-09-23 ; aucune
  appartenance de 1955 à 1968 ni du 1973-09-23 au 1982-03-14. Fractions `22085#3351` (I) et
  `#3361` (II) du 1982-03-14 au 2013-01-01.
- **À inscrire** (après lecture du décret de 1957 et de celui de 1973 pour la Gironde) : la
  commune entière en 3351 sur les périodes manquantes, si les textes le confirment.
- **Lignes** : aucune n'en dépend. `33281-1` (1982-03-14 → 2013-01-01) écrite le 25 octobre 2026,
  ancres 22085#3351 = nord, 22085#3361 = sud. Fichiers : `cartes/sorties/decoupes/33281_merignac/`.

---

## Auch (32013)

### 135. Auch de 1973 à 1985 : quatre fractions sans canton, alors que les communes rurales sont déjà partagées ; noms de 1941 jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #3202 et #3203 sont DÉJÀ en base de 1973 à 1985. Posé : #3230 et #3231, et les noms de 1973 et de 1985.

- **Source** : décret 73-765 du 2 août 1973 (JO du 4 août 1973,
  `jorf_txt/JORF_19730804_180_col.txt`, l. 2464-2560) : Auch-Nord-Est, Nord-Ouest, Sud-Est,
  Sud-Ouest (avec une enclave du Sud-Ouest dans le Sud-Est). Décret du 16 janvier 1985 (JO du
  18 janvier 1985, p. 686) : Auch-Sud-Est devient Auch-Sud-Est-Seissan.
- **Base** : `1709#3202`, `#3203`, `#3230`, `#3231` sans appartenance du 1973-09-23 au
  1985-03-10 ; les communes rurales sont pourtant en 3202, 3203, 3230, 3231 dès 1973. Pas
  d'`unit_version` entre 1941 et 1999 : 3202 s'affiche « Auch-Nord » (Nord-Est depuis 1973),
  3203 « Auch-Sud » (Sud-Est en 1973, Sud-Est-Seissan en 1985).
- **À inscrire** : les quatre fractions en 3202, 3203, 3230, 3231 du 1973-09-23 au 1985-03-10 ;
  les noms de 1973 et de 1985.
- **Lignes** : écrites le 25 octobre 2026, ancres datées. `32013-1801-nord-sud` (1801-10-31 →
  1817-11-19) et `32013-1817-nord-sud` (→ 1973-09-23), même géométrie, ancres 3202
  POINT(506400 6289300), 3203 POINT(504000 6284000). Passe 1973 (→ 2013-01-01), quatre lignes,
  ancres 3202 POINT(508000 6288500), 3203 POINT(507500 6284500), 3230 POINT(500000 6286000),
  3231 POINT(504000 6284000) : elles joueront dès l'inscription. Fichiers :
  `cartes/sorties/decoupes/32013_auch/`.

---

## Sète (34301)

### 136. Sète de 1973 à 1992 : la ville sans fraction ; 3436 nommé « Cette » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : les deux fractions de 1973 à 1992, et le nom Sète-I.

- **Source** : décret 73-722 du 23 juillet 1973, art. 3 (JO du 25 juillet 1973, p. 8084,
  `jorf_txt/JORF_19730725_171_col.txt`, l. 2008-2027) : Sète-I et Sète-II ; décret 85-146 du
  31 janvier 1985, art. 3 (JO du 1er février 1985, p. 1380, `jorf_txt/JORF_19850201_27_col.txt`,
  l. 1489-1505) : la limite I / II déplacée au sud du mont Saint-Clair.
- **Base** : `7580` entier en 3436 « Cette » jusqu'au 1973-09-23 ; aucune appartenance jusqu'au
  1992-03-22 ; `7580#3436` et `#3437` (fraction_cog) de 1992 à 2013. `unit_version` nomme 3436
  « Cette » de 1992 à 1999 (Sète-I).
- **À inscrire** : `7580#3436` (Sète-I) et `7580#3437` (Sète-II) du 1973-09-23 au 1992-03-22 ;
  le nom Sète-I pour 3436 dès 1973.
- **Lignes** : `34301-1973` (1973-09-23 → 1985-03-10, `--morceaux 2`) et `34301-1985`
  (→ 2013-01-01), écrites le 26 octobre 2026, ancres datées 3436 POINT(756700 6256300), 3437
  POINT(754500 6257000) : celles de 1973 joueront dès l'inscription. Fichiers :
  `cartes/sorties/decoupes/34301_sete/`.

---

## Saint-Malo (35288)

### 137. Saint-Malo de 1967 à 1992 : atome entier au Nord, puis rien ; noms Nord / Sud absents ; Paramé et Saint-Servan sans canton de 1955 à 1967

- **Trié le 23 décembre 2026 — clos** : ville, Paramé et Saint-Servan sans trou dès 1941.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : borne de l'atome entier au 1967-10-26 et retrait de 1968-1973 ; les fractions de 1967-10-26 à 1992 ; les noms Nord et Sud.

- **Source** : décret du 26 octobre 1967 (JO du 29 octobre 1967, p. 10644,
  `jorf_txt/JORF_19671029_253_col.txt`, l. 671-696) : fusion de Saint-Malo, Paramé et
  Saint-Servan-sur-Mer ; « Les cantons de Saint-Malo et de Saint-Servan prennent respectivement
  les noms de Saint-Malo-Nord et Saint-Malo-Sud », limites inchangées. Décret 2014-177 pour 2015.
- **Base** : `33086` entier en 3537 jusqu'au 1973-09-23 (l'ancien Saint-Servan compris) ; rien
  jusqu'au 1992-03-22 (les communes rurales de 3539, La Gouesnière et Saint-Jouan, n'ont pas ce
  trou) ; fractions `#3537` et `#3539` de 1992 à 2013. Pas d'`unit_version` pour 3537 de 1941 à
  1999 (« Saint-Malo » au lieu de Saint-Malo-Nord) ; 3539 « Saint-Servan-sur-Mer » de 1992 à
  1999. Paramé (32365) et Saint-Servan (34632) sans appartenance de 1955 à 1967. L'ANR de la
  commune fusionnée commence au 1967-01-01, dix mois avant le décret (Paramé et Saint-Servan
  finissent ce jour-là).
- **À inscrire** : `33086#3537` (Nord) et `#3539` (Sud) du 1967-10-26 au 1992-03-22, à la place
  de l'atome entier et du trou ; 32365 en 3537 et 34632 en 3539 de 1955 à 1967 ; les noms
  Saint-Malo-Nord / Sud dès 1967 ; les dates de l'ANR de 1967.
- **Lignes** : `35288-1` (ancienne limite communale de Saint-Servan, 1967-10-26 → 2013-01-01),
  écrite le 26 octobre 2026, ancres 3537 POINT(333672 6850905), 3539 POINT(333032 6847484).
  Fichiers : `cartes/sorties/decoupes/35288_saint-malo/`.

---

## Fougères (35115)

### 138. Fougères : transfert de 1,46 ha à Lécousse en 2000 absent des ANR

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : transfert de 1,46 ha en 2000.
- **Non inscrit par `144` (15 novembre 2026)** : c'est la trame ANR (transfert de 2000), pas une appartenance.

- **Source** : décret du 28 février 2000 (JO n° 51 du 1er mars 2000, JORFTEXT000000763643) :
  1 ha 46 a 30 ca de Fougères (canton Nord) rattachés à Lécousse (canton Sud).
- **Base** : une seule ANR pour l'atome 14453, 1790-2020, 1 043 ha ; le transfert n'y figure pas.
- **À inscrire** : à voir avec la trame ANR (mineur).
- **Lignes** : aucune n'en dépend. `35115-1` (HYPOTHÈSE, bureaux de vote, 1815 → 2013) écrite le
  26 octobre 2026. Fichiers : `cartes/sorties/decoupes/35115_fougeres/`.

---

## Vitré (35360)

### 139. Vitré : atome entier dans Vitré-Ouest de 1968 à 1973 ; noms Nord / Sud absents avant 1845

- **Trié le 23 décembre 2026 — reste, faute de source** : compositions avant la loi de 1845.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : retiré : l'atome entier de 1968 à 1973. Reste : les compositions Nord / Sud d'avant 1845 et leurs noms. Sources : Rondonneau en OCR seul, loi de 1845 non collationnée. Il faudrait aussi une date de régime nouvelle. Le changement toucherait 7 communes : Balazé et Saint-M'Hervé iraient à 3543 ; Cornillé, Montreuil-des-Landes, Pocé, Saint-Aubin-des-Landes et Saint-Christophe-des-Bois iraient à 3542.

- **Sources** : arrêté du 27 brumaire an X (Rondonneau, t. 8, p. 580 ; archive.org
  `bub_gb_A25OAAAAYAAJ`, OCR seul) ; loi du 19 juillet 1845 (Bulletin des lois 1845, 2e sem.,
  p. 309-310 ; archive.org `bub_gb_6iQtAAAAYAAJ` ; Gallica `bpt6k486432d/f340` à collationner).
- **Base** : l'atome 40875 (Vitré entier) est dans 3543 Vitré-Ouest du 1968-01-01 au 1973-09-23, en
  plus des fractions 40875#3542 et #3543 (probablement le COG 1968, à vérifier). Dès 1815, la base
  donne les compositions de 1845 sous les noms Est / Ouest (Balazé à l'Est en 1830).
- **À inscrire** : retirer l'appartenance de 40875 entier en 1968-1973. Avant le 1845-07-19 :
  Vitré-Nord (Balazé, Champeaux, Izé, Landavran, Marpiré, Mecé, Saint-M'Hervé,
  Montreuil-sous-Pérouse, Taillis, partie de Vitré) et Vitré-Sud (Saint-Aubin-des-Landes, Bréal,
  la Chapelle-Erbrée, Châtillon-en-Vendelais, Saint-Christophe, Cornillé, Erbrée, Mondevert,
  Montautour, Montreuil-des-Landes, Pocé, Princé, partie de Vitré). Nord devient Ouest et Sud
  devient Est : la ligne et les ancres valent pour les deux régimes.
- **Lignes** : `35360-1` (HYPOTHÈSE, bureaux de vote, 1815 → 2013), écrite le 27 octobre 2026,
  ancres 3543 POINT(386856 6790239), 3542 POINT(387500 6787500). Fichiers :
  `cartes/sorties/decoupes/35360_vitre/`.

---

## Issoudun (36088)

### 140. Issoudun : communes rurales de Nord et Sud interverties de 1815 à 1941, trous de 1941 à 1985 ; Les Bordes

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : Les Bordes, comptées deux fois de 1870 à 1912.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : 38 `unite` de 1815 à 1941 : 11 communes de 3612 à 3613 et 8 de 3613 à 3612. Avec elles, la base de 1815-1941 rejoint celle d'après 1954 et la géographie : Ambrault, Bommiers et Saint-Aubin sont au sud-ouest, Reuilly et Sainte-Lizaigne au nord. Elles comblent aussi 19 trous de 1941 à 1985, par l'unité qui suit chaque trou. Reste : Les Bordes, comptées deux fois de 1870 à 1912 (ANR).

- **Sources** : arrêté rectificatif du 26 floréal an X (III, B. 228 bis, n° 11 ; Rondonneau, t. 8,
  p. 908-909, images n966-n967 dans `cartes/sorties/decoupes/36088_issoudun/` ; Gallica
  `bpt6k6566855n/f175` à collationner) ; décret 85-133 (JO du 30 janvier 1985).
- **Base, 1850-1930** : 3612 Issoudun-Nord = Ambrault, Bommiers, Brives, Chouday, Condé,
  Meunet-Planches, Migny, Pruniers, Saint-Aubin, Saint-Georges, Ségry, Thizay, Vouillon (et Les
  Bordes dès 1870) ; 3613 Issoudun-Sud = Diou, la Champenoise, Lizeray, Neuvy-Pailloux, Paudy,
  Reuilly, Saint-Aoustrille, Sainte-Fauste, Sainte-Lizaigne, Saint-Valentin.
- **Arrêté de l'an X** : Nord-est (= Nord) = Saint-Aoustrille, la Champenoise, Diou,
  Sainte-Lizaigne, Lizeray, Paudy, Reuilly, Saint-Valentin, Saint-Georges, Migny ; Sud-ouest
  (= Sud) = Ambrault, Saint-Aubin, Bommiers, Brives, Chouday, Condé, Meunet-Planches, Pruniers,
  Ségry, Vouillon, Sainte-Fauste, Neuvy-Pailloux, Thizay. La base ressemble à la liste du
  9 fructidor an IX, codes intervertis : réinscrire 1815-1941 selon l'arrêté de 1802.
- **1941-1985** : appartenances incomplètes (1950 : seules Les Bordes, Migny, Saint-Georges en
  3612, Neuvy-Pailloux et Sainte-Fauste en 3613 ; 1960 : manquent Diou, Reuilly, Brives, Chouday,
  Condé, Meunet, Ségry, Thizay, Vouillon ; 1980 : manquent Brives et Thizay).
- **Les Bordes (atome 4939)** : contour ANR à partir de 1912 seulement (844 ha détachés
  d'Issoudun), mais canton 3612 dès 1870 : territoire compté deux fois de 1870 à 1912.
- **Lignes** : `36088-an10` (1815 → 1985) et `36088-1985` (1985 → 2013), écrites le 27 octobre
  2026, ancres non datées 3612 = nord, 3613 = sud ; elles ne dépendent pas de ces corrections.

---

## Châteauroux (36044)

### 141. Châteauroux de 1973 à 1985 : quatre fractions sans canton ; communes rurales transférées en 1985 déjà placées dès 1973

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : les quatre fractions de 1973 à 1985, et 9 communes rurales ramenées à Est ou Ouest selon le décret 73-658, vérifié dans le texte : Coings depuis Levroux, Diors, Luant et La Pérouille depuis Ardentes, les autres depuis 3607. Plus le nom Châteauroux-Centre.

- **Sources** : décret 73-658 du 13 juillet 1973 (`jorf_txt/JORF_19730717_164_col.txt`) ; décret
  85-133 du 29 janvier 1985 (`jorf_txt/JORF_19850130_25_col.txt`, l. 2957).
- **Base** : 8710 entier dans 3607 jusqu'au 1973-09-23, puis rien jusqu'au 1985-03-10. Pendant ce
  trou, Déols, Montierchaume (Est en 1973), Saint-Maur, Villers-les-Ormes, Niherne (Ouest) restent
  dans 3607 « Châteauroux ». Coings est déjà dans Levroux (3614), Diors, Luant et La Pérouille dans
  Ardentes (3602) dès 1973-09-23, alors que c'est le décret de 1985 (art. 4 et 5) qui les y
  transfère. 3607 garde le nom « Châteauroux » jusqu'en 1999.
- **À inscrire, 1973-09-23 → 1985-03-10** : fractions 8710#3607 (Centre), #3624 (Est), #3625
  (Ouest), #3626 (Sud) ; Est 3624 = Coings, Déols, Diors, Montierchaume + fraction ; Ouest 3625 =
  Saint-Maur, Villers-les-Ormes, Niherne, Luant, La Pérouille + fraction ; Centre et Sud = une
  fraction chacun ; nom « Châteauroux-Centre » pour 3607 dès 1973.
- **Lignes** : `36044-1973-CE/-CS/-CO/-ES/-SO` (`--morceaux 4`, ancres datées 1973-09-23 →
  1985-03-10 : Centre POINT(600500 6635400), Est POINT(602500 6635500), Ouest POINT(598000
  6635000), Sud POINT(600000 6633000)) et `36044-1985-*` (mêmes points), écrites le 27 octobre
  2026. Fichiers : `cartes/sorties/decoupes/36044_chateauroux/`.

---

## Joué-lès-Tours (37122)

### 142. Joué-lès-Tours de 1976 à 1985 : la commune sans canton ; le canton de 1973-1982 sous le nom de Ballan-Miré

- **Trié le 23 décembre 2026 — clos** : Joué-Ville 1982-1985 sous 3735 ; code à relire (RESTE_A_FAIRE § 0, n° 2).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : la ville à 3731 de 1976 à 1982 (même composition qu'en 1973-1976 : la coupure du 1976-03-07 n'est qu'un artefact) et le nom « Joué-lès-Tours » de 3731 de 1973 à 1982. Reste : 1982-1985, Joué seule. La base garde 3731 pour Ballan-Miré, et aucune unité ne porte le canton de Joué de 1982 ; c'est à Adrien de trancher (3728 ?).

- **Sources** : décret 84-1227 du 24 décembre 1984 (JO du 30 décembre 1984,
  `jorf_txt/JORF_19841230_305_col.txt`, l. 14686) ; décret 73-724 du 23 juillet 1973 modifié par
  74-595 ; décret 82-58 modifié par 82-133 (d'après Wikipédia, « Liste des cantons
  d'Indre-et-Loire », non relus au JO).
- **Base** : l'atome 17916 n'a aucun canton du 1976-03-07 au 1985-03-10. Le canton de 1973-1982
  est en base sous l'unité 3731, affichée « Ballan-Miré », alors que ce canton n'est créé qu'en
  1982, détaché de celui de Joué.
- **À inscrire** : la commune entière au canton de Joué-lès-Tours sur 1976-1985 (de 1973 à 1982
  avec Berthenay, La Riche, Saint-Genouph, Savonnières et Villandry ; de 1982 à 1985, Joué seule) ;
  le nom « Joué-lès-Tours » pour 3731 de 1973 à 1982 ; vérifier ce que vaut la coupure du
  1976-03-07.
- **Lignes** : `37122-1`, 1985-03-10 → 2013-01-01, ancres Nord `17916#3728=nord`, Sud
  `17916#3735=sud`, écrite le 28 octobre 2026 ; aucune ligne ne dépend de l'inscription (la ville
  est entière avant 1985). Fichiers : `cartes/sorties/decoupes/37122_joue-les-tours/`.

---

## Échirolles (38151)

### 143. Échirolles de 1973 à 1998 : la ville sans canton, puis sans fractions ; Bresson, Eybens et Poisat mal placés

- **Trié le 23 décembre 2026 — clos** : canton d'Échirolles de 1973 à 1985 sous 3854, avec Bresson et Eybens (`cantons.sql § 245`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : #3847 et #3854 de 1985 à 1998, et les noms Est / Ouest. Reste : 1973-1985 (Échirolles, Bresson, Eybens ; Poisat). L'annexe VII dit que les cantons d'Échirolles et de Saint-Martin-d'Hères de 1973 « disparaissent » en 1985 : 3847 n'est pas leur code, et l'unité est à créer ou à choisir.

- **Sources** : décret n° 73-766 du 2 août 1973 (JO du 4 août 1973,
  `jorf_txt/JORF_19730804_180_col.txt`, l. 2667-2672 : canton d'Échirolles = Bresson, Échirolles,
  Eybens ; canton de Saint-Martin-d'Hères = Gières, Herbeys, Poisat, Saint-Martin-d'Hères, Venon) ;
  décret n° 85-92 du 24 janvier 1985, art. 2 (JO du 25 janvier 1985, p. 1045-1046,
  `jorf_txt/JORF_19850125_21_col.txt`, l. 1743-1771).
- **Base** :
  - `12421` entier à Grenoble-Sud (3814) jusqu'au 23 septembre 1973, puis aucun canton jusqu'au
    15 mars 1998 ;
  - fractions `12421#3847` (Échirolles-Est) et `#3854` (Échirolles-Ouest) de 1998 à 2013 seulement ;
  - Bresson (`5758`) en 3814 de 1973 à 1985 (au lieu du canton d'Échirolles), puis 3847 dès 1985 ;
  - Eybens (`13370`) sans canton de 1973 à 1985, 3855 dès 1985 ;
  - Poisat (`27341`) en 3855 (Eybens, créé en 1985) dès 1973, au lieu de Saint-Martin-d'Hères ;
  - unités 3847 et 3854 : versions seulement depuis 1999 (nom « Échirolles » de 1973-1985 absent).
- **À inscrire** : Échirolles, Bresson et Eybens au canton d'Échirolles (3847 probable, nommé
  « Échirolles ») de 1973 à 1985 ; Poisat à Saint-Martin-d'Hères de 1973 à 1985 ; les deux
  fractions d'Échirolles de 1985 à 1998 ; noms Échirolles-Est / -Ouest dès 1985.
- **Lignes** : `38151-1`, 1985-03-10 → 2013-01-01, ancres Ouest `12421#3854` POINT(912300 6453000),
  Est `12421#3847` POINT(914700 6453400), écrite le 28 octobre 2026. La recette juge la ville au
  15 mars 1998 tant que le trou reste. Fichiers : `cartes/sorties/decoupes/38151_echirolles/`.

---

## Grenoble (38185)

### 145. Grenoble : Nord absent de 1941 à 1973 ; cinq puis six cantons réduits à deux de 1973 à 1998 ; 1801-1973 non tracé

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #3813 (Nord) de 1941 à 1973 ; #3813, #3848 et #3849 de 1973 à 1998, et #3857 de 1985 à 1998 (codes confirmés par l'annexe VII) ; les noms I à VI ; plus le retrait de `16147#3815`, une fraction fantôme dans Heyrieux de 1968 à 1973.

- **Sources** : arrêté du 9 brumaire an X (Bulletin des lois, an X, p. 433 ; Rondonneau, *Collection
  générale des lois*, t. 8, p. 527-528, archive.org `bub_gb_A25OAAAAYAAJ`, OCR dans
  `cartes/sorties/decoupes/38185_grenoble/rondonneau_t8_djvu.txt`) ; loi du 14 avril 1891 (JO du 16 avril
  1891 ; Bulletin des lois 1891, 1er semestre, p. 541), « fixation des limites » des trois cantons,
  non lue ; décret 73-766 du 2 août 1973 (JO du 4 août, p. 8535-8536) ; décret 85-92 du
  24 janvier 1985, art. 3 (JO du 25 janvier, p. 1045-1046).
- **Base** :
  - `16147#3812` Est, `#3813` Nord, `#3814` Sud de 1815 à 1941 ; de 1941 à 1973, Est et Sud
    seulement (Nord manque) ;
  - de 1973-09-23 à 1998-03-15, seulement `#3812` et `#3814`, sous les noms Grenoble-Est et
    Grenoble-Sud, alors que le décret 73-766 crée Grenoble-I à V (1973-1985) et le décret 85-92
    Grenoble-VI (1985) ;
  - les six fractions (`#3812` 1er … `#3857` 6e) n'existent qu'à partir de 1998-03-15, et 1998
    garde encore Est, Nord, Sud comme noms.
- **À inscrire** :
  - Nord (`#3813`) de 1941 à 1973 ;
  - de 1973-09-23 à 1985-03-10, cinq fractions : I `#3812`, II `#3813`, III `#3814`, IV `#3848`,
    V `#3849` (codes de 1999, à vérifier sur les décrets) ;
  - de 1985-03-10 à 1998-03-15, les six, avec VI `#3857` ;
  - les noms Grenoble-I à VI de 1973 à 1999.
- **Lignes** : `38185-1973-a` à `-e` (1973-09-23 → 1985-03-10, `--morceaux 5`) et `38185-1985-a`
  à `-g` (1985-03-10 → 2013-01-01), ancres datées, écrites le 28 octobre 2026 : I POINT(915000
  6457500), II POINT(914300 6457800), III POINT(914300 6455800) en 1973 et POINT(914300 6456200)
  en 1985, IV POINT(913750 6457600), V POINT(912406 6457905), VI POINT(913300 6455300). Fichiers :
  `cartes/sorties/decoupes/38185_grenoble/`.
- **1801-1973** : l'arrêté de l'an X décrit le Nord et l'Est par une ligne de rues de la ville
  close (chemin de la Bastille, montée de Chalemont, pont de bois, rue Marchande, Poissonnerie,
  Pérollerie, Sainte-Claire, Perrière ?, rue Neuve, jusqu'au Gouvernement) et donne au troisième
  arrondissement les faubourgs et tout le territoire entre le Drac et l'Isère hors les murs. Il
  faut l'enceinte de 1801 pour tracer 1815-1891 ; non fait.
- **1891-1973 (30 novembre 2026)** : lignes `38185-1891-ne` et `38185-1891-ns`, 1891-04-16 → 1973-09-23, source `main`,
  d'après la liste des voies par canton envoyée par les Archives municipales (« Population et octroi à Grenoble », 1972,
  1 BIB 588 ; état des noms vers 1896-1900). Ancres datées Est POINT(915000 6458700), Nord POINT(914230 6458370), Sud
  POINT(912800 6457900). Le sud de la commune (aérodrome, Villeneuve) n'a aucune voie listée : le Nord y va jusqu'au bord,
  environ 194 ha qu'un Voronoi des voies partagerait entre Est et Sud. La loi du 14 avril 1891 (Bulletin des lois 1891,
  1er semestre, p. 541, Gallica `bpt6k2147845/f575`) trancherait : non lue. Fichiers : `cartes/sorties/decoupes/38185_grenoble/avant1973/`.
- **Loi du 14 avril 1891 lue le 6 décembre 2026** (PDF déposé par Adrien, collationné sur l'image ;
  `cartes/sorties/decoupes/38185_grenoble/loi_1891_04_14.txt`). Elle décrit les trois cantons :
  - **Sud / Nord** : « l'axe du boulevard Gambetta et du chemin d'Echirolles », de l'Isère à la limite
    de la commune. Le Sud est à l'ouest (Drac, Isère, limite de la commune).
  - **Nord / Est** : ligne intérieure des remparts du fort, montée de Chalemont, pont suspendu, rues de
    Lionne et Renauldon, partie est de la place aux Herbes, rue Barnave (côté est) jusqu'à la rue
    Sainte-Claire, rue et place Sainte-Claire, rue Pertusière, rue du Lycée (entre Pertusière et
    Général-Marchand), rue Général-Marchand, place de la Constitution (côté division militaire et côté
    est), rue Haxo, boulevard des Alpes jusqu'à la porte, route d'Eybens.
  - Le Nord est « au sud [limité] par limite de la commune », l'Est par les limites de Saint-Martin-d'Hères,
    d'Eybens et d'Échirolles : **le Nord descend bien jusqu'à la limite sud**, entre le chemin
    d'Échirolles et la route d'Eybens. Les 194 ha du sud sont tranchés : à l'ouest du chemin
    d'Échirolles au Sud, entre les deux au Nord, à l'est de la route d'Eybens à l'Est.
  - **Confronté le 7 décembre 2026** : `38185-1891-ne` suit la loi rue par rue (rues Barnave, Pierre-Duclot
    = Sainte-Claire, Alphand = Pertusière, bout de la rue Raoul-Blanchard = rue du Lycée, Général-Marchand,
    place de Verdun, Haxo, boulevard Jean-Pain = des Alpes, avenue Jean-Perrot = route d'Eybens) : gardée,
    note réécrite, source `texte`. `38185-1891-ns` quittait le boulevard Gambetta à la rue Hoche pour la
    rue Henri-Ding (ex rue d'Échirolles) : **réécrite** sur l'axe du boulevard jusqu'à son bout (place
    Gustave-Rivet), puis la rue de Stalingrad ; 2,81 ha passent du Sud au Nord (Sud 971,1 ha, Nord
    459,4, Est 410,4). La liste des archives, qui met la rue Hoche au Sud, contredit la loi ici.
  - **Reste ouvert** : la loi nomme Échirolles parmi les voisines de l'Est, mais l'avenue Jean-Perrot
    atteint la limite d'Eybens à 1 258 m du point triple Eybens / Échirolles ; le plan annexé à la loi
    trancherait. Et 1815-1891 (l'an X, avec l'enceinte) reste à tracer.
- **Constat** : Eybens (13370) n'a aucun canton du 1955-01-01 au 1985-03-10 (Grenoble-Sud jusqu'en 1955).

---

## Saint-Martin-d'Hères (38421)

### 146. Saint-Martin-d'Hères de 1973 à 1998 : au canton d'Eybens au lieu du sien, puis sans fractions

- **Trié le 23 décembre 2026 — clos** : canton de Saint-Martin-d'Hères de 1973 à 1985 sous 3852, avec Gières, Herbeys, Poisat et Venon (`cantons.sql § 245`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : #3852 et #3859 de 1985 à 1998. Reste : le canton de 1973-1985, même arbitrage que n° 143 (la base y met 3855, Eybens).

- **Sources** : décret 73-766 du 2 août 1973 (JO du 4 août 1973, `jorf_txt/JORF_19730804_180_col.txt`
  l. 2667-2672 : canton de Saint-Martin-d'Hères = Gières, Herbeys, Poisat, Saint-Martin-d'Hères,
  Venon) ; décret 85-92 du 24 janvier 1985, art. 2 (JO du 25 janvier 1985, p. 1046,
  `jorf_txt/JORF_19850125_21_col.txt` l. 1778-1797 : Nord et Sud ; canton d'Eybens = Eybens,
  Gières, Herbeys, Poisat, Venon).
- **Base** : `21449` entier à Grenoble-Sud (3814) jusqu'au 1973-09-23, puis à Eybens (3855) de
  1973 à 1985, alors que le canton d'Eybens n'est créé qu'en 1985 ; aucun canton de 1985-03-10 à
  1998-03-15 ; fractions `21449#3852` (Nord) et `#3859` (Sud) seulement de 1998 à 2013.
- **À inscrire** : de 1973 à 1985, un canton de Saint-Martin-d'Hères (Gières, Herbeys, Poisat,
  Saint-Martin-d'Hères, Venon ; voir aussi n° 143 pour Poisat) au lieu de 3855 ; de 1985 à 1998,
  les fractions Nord et Sud.
- **Lignes** : `38421-1`, 1985-03-10 → 2013-01-01, ancres Nord `21449#3852=nord`, Sud
  `21449#3859=sud`, écrite le 28 octobre 2026 ; elle jouera de 1985 à 1998 quand les fractions
  seront inscrites. Fichiers : `cartes/sorties/decoupes/38421_saint-martin-d-heres/`.

---

## Chamrousse (38567)

### 147. Chamrousse : un canton avant d'exister, et sans fractions de 1989 à 1998

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : double compte avec les communes mères avant 1989.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : posé : les deux fractions de 1989-02-15 à 1998. L'appartenance de 1815-1941 n'est pas retirée : c'est le pari de `socle.sql § 15` (le territoire suit le canton de la mère). Son double compte avec les ANR des mères (1790-1989) reste une question pour Adrien.

- **Sources** : `insee_mvt` (mod 20, 1989-02-15 : création avec des parties de Saint-Martin-d'Uriage,
  Séchilienne et Vaulnaveys-le-Haut) ; populations légales 2011 par fraction cantonale (Domène 160,
  Vizille 300).
- **Base** : l'atome `N38567` (source `creation_arriere`) est à Vizille (3844) de 1815 à 1941, alors
  que la commune n'existe qu'en 1989 ; rien de 1941 à 1998 ; fractions `N38567#3809` (Domène) et
  `#3844` (Vizille) de 1998-03-15 à 2013.
- **À inscrire** : retirer l'appartenance de 1815-1941 (ou la justifier) ; les deux fractions de
  1989-02-15 à 1998-03-15.
- **Lignes** : `38567-1` (source `main` : ancienne limite ANR de Saint-Martin-d'Uriage), 1989-02-15 →
  2013-01-01, ancres Domène POINT(927015 6452072), Vizille POINT(927413 6450538), écrite le
  28 octobre 2026. Fichiers : `cartes/sorties/decoupes/38567_chamrousse/`.

---

## Dax (40088)

### 148. Dax : le canton Nord sous le nom « Dax » de 1973 à 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : le nom Dax-Nord de 1973 à 1999.

- **Sources** : décret n° 73-660 du 13 juillet 1973, art. 2 (JO du 17 juillet 1973,
  `jorf_txt/JORF_19730717_164_col.txt`) : Dax-Nord et Dax-Sud, séparés par l'Adour.
- **Base** : `11662#4004` porte le nom « Dax » de 1973-09-23 à 1999, « Dax-Nord » ensuite ;
  `#4029` est Dax-Sud dès 1973.
- **À inscrire** : le nom Dax-Nord pour 4004 dès 1973-09-23.
- **Lignes** : `40088-1` (Adour), 1973-09-23 → 2013-01-01, ancres Nord `=nord`, Sud `=sud`, écrite
  le 28 octobre 2026 ; ne dépend pas de l'inscription. Fichiers : `cartes/sorties/decoupes/40088_dax/`.

---

## Tartas (40313)

### 149. Tartas de 1968 à 1973 : la commune entière à Tartas-Est en plus des deux fractions

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : retrait de l'atome entier de 1968 à 1973.

- **Sources** : arrêté du 27 vendémiaire an X (Rondonneau, t. 8, p. 454-455) : Est et Ouest de la
  Midouze (« rivière de Douze »).
- **Base** : `37107#4026` (Est) et `#4027` (Ouest) de 1815 à 2013 sans interruption ; en plus,
  l'atome entier `37107` est à Tartas-Est (4026) de 1968-01-01 à 1973-09-23 : la commune y compte
  deux fois.
- **À inscrire** : retirer l'appartenance de `37107` entier de 1968 à 1973.
- **Lignes** : `40313-1` (Midouze), 1801-10-19 → 2013-01-01, ancres Est `=est`, Ouest
  POINT(392805 6312000), écrite le 28 octobre 2026. Fichiers : `cartes/sorties/decoupes/40313_tartas/`.

---

## Limoges (87085)

### 150. Limoges de 1941 à 1988 sans canton, et les noms de 1988-1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : les quatre cantons de 1901 de 1941 à 1973 ; 12, puis 14, puis 16 fractions jusqu'au 1988-09-25 ; les noms de 8711 à 8714 (les autres unités portent déjà le bon nom) ; en plus, 3 `unite` qui ne sont PAS dans le texte de l'entrée : Isle de 8713 à 8731, Couzeix de 8713 à 8733, Le Palais-sur-Vienne de 8711 à 8735, selon le décret 73-821 (l. 2601, 2645, 2683).

- **Sources** : décret 73-821 du 16 août 1973 (JO du 17 août 1973, p. 8926-8928 : douze cantons) ;
  décret 82-86 du 25 janvier 1982 (JO du 26 janvier, p. 377-378 : Isle → Isle + Puy-las-Rodas,
  Landouge → Landouge + Corgnac) ; décret 84-1239 du 24 décembre 1984 (JO du 30 décembre : Couzeix →
  Couzeix + Vigenal, La Bastide → La Bastide + Grand-Treuil) ; décret 87-94 du 9 février 1987 (JO du
  13 février, p. 1649-1650 : limite Vigenal / La Bastide) ; chronologie : Est et Ouest en 1901.
- **Base** : Nord et Sud (`19609#8712`, `#8714`) de 1815 à 1901, les quatre cantons de 1901 à 1941 ;
  aucune appartenance de 1941 au 1988-09-25 ; de 1988 à 1999, `#8711` à `#8714` portent encore les
  noms Est, Nord, Ouest, Sud alors qu'ils sont Beaupuy, Carnot, Centre, La Bastide depuis 1973.
- **À inscrire** : les quatre cantons de 1941 à 1973 ; douze fractions de 1973 à 1982 (`#8711`
  Beaupuy … `#8737` Panazol), quatorze de 1982 à 1985 (+ `#8739` Corgnac, `#8740` Puy-las-Rodas),
  seize de 1985 à 1988 (+ `#8741` Grand-Treuil, `#8742` Vigenal) ; les noms de 1973 dès 1973.
- **Lignes** : 30 lignes `87085-1987-*` (1987-02-13 → 2013-01-01, écrites le 28 octobre 2026),
  puis le 1er novembre 2026 : 25 lignes `87085-1973-*` (1973-09-23 → 1982-03-14, `--morceaux 12`),
  27 lignes `87085-1982-*` (→ 1985-03-10, `--morceaux 14`), 29 lignes `87085-1985-*` (→ 1987-02-13,
  `--morceaux 16`), toutes à ancres datées sur les codes de 1988 (points dans
  `cartes/sorties/decoupes/87085_limoges/reg.py` et `commande87.sh`). Elles joueront de 1973 à 1988 quand
  les appartenances seront inscrites. Reste avant 1973 (Nord / Sud, quatre cantons de 1901), sans
  texte. Fichiers : `cartes/sorties/decoupes/87085_limoges/`.

---

## Blois (41018)

### 153. FAIT (1er novembre 2026, `sql/140`) — Blois de 1973 à 1992 : encore Est et Ouest en base, alors que la ville a quatre puis cinq cantons

- **Sources** : décret n° 73-661 du 13 juillet 1973 (JO du 17 juillet 1973,
  `jorf_txt/JORF_19730717_164_col.txt`). Blois-Est et Blois-Ouest sont remplacés par Blois-I à IV.
  I a Villerbon, Villebarou, Saint-Denis-sur-Loire et La Chaussée-Saint-Victor ; II les communes
  au sud de la Loire et la ville au sud du fleuve ; III la ville seule ; IV Marolles, Fossé,
  Saint-Bohaire, Saint-Lubin et Saint-Sulpice. Puis le décret n° 82-60 du 20 janvier 1982 (JO du
  22 janvier 1982) crée Blois-V à partir de Blois-IV. Enfin le décret n° 84-1228 (JO du 30 décembre
  1984) crée Vineuil avec trois communes de Blois-II, sans toucher à la ville.
- **Base** : `4549#4101` et `#4102` sont nommés Blois-Est et Blois-Ouest de 1815 à 1999, sans
  coupure en 1973. `#4125`, `#4126` et `#4127` (3e, 4e et 5e cantons) ne commencent qu'au
  **1992-03-22** (date du COG). De 1973 à 1992, la ville n'a donc que deux fractions au lieu de
  quatre puis cinq. Les cinq communes rurales de IV sont en revanche déjà à **4127** dès 1973 :
  l'ancien IV y est l'unité 4127, que `cantons/controle_composition_jo.csv` apparie à 41-27, et
  qui devient V en 1982 avec les mêmes communes. Le IV de 1982, réduit à la ville, est 4126.
  Correspondance : I = 4101, II = 4102, III = 4125, IV de 1973 = 4127, IV de 1982 = 4126,
  V = 4127. Saint-Claude-de-Diray et Vineuil sont à Blois-I (4101) de 1973 à 1985 ; le décret
  les met à Blois-II (`cantons/composition_jo.csv`).
- **Appliqué le 1er novembre 2026** à la demande d'Adrien (`build/p140.log`), puis `98` rejoué
  (recette 41018 conforme) : `sql/villes.sql § 140`, déclaré
  dans `rejouer_apres_rebuild.sh` et `diag_passages.sql`. Il pose `#4125` et `#4127` du
  1973-09-23 au 1992-03-22, `#4126` du 1982-03-14 au 1992-03-22, avec la 1re circonscription
  (41-01@1958) jusqu'au 1986-11-24. Il déplace Saint-Claude-de-Diray et Vineuil de 4101 à 4102
  de 1973 à 1985, et pose les noms Blois-I à V de 1973 à 1999. À blanc, il ne rencontre aucune
  collision. Essayé dans une transaction annulée : le tirage rend I à IV en 1980 et I à V en
  1985 et 1990, avec les surfaces ci-dessous. Contrôlé en base après application : compositions de
  1980, 1984 et 1990 conformes aux décrets, tirage I 436,2 / II 647,1 / III 1 878,5 / IV 796,2 ha
  en 1980, puis IV 150,3 / V 645,9 ha de 1982 à 2013, sous les noms Blois-I à V.
- **Déjà écrit** : `41018-1`, la grande rue de l'an X, du 1815-01-01 au 1973-09-23, ancres
  datées. `41018-1973-grande-rue`, `-loire` et `-III-IV`, du 1973-09-23 au 1982-03-14
  (`--morceaux 4`), avec des ancres datées pour I à IV : I `POINT(575206.69 6723417.3)`,
  II `POINT(575300 6721500)`, III `POINT(572197.46 6721350.55)`, IV (`#4127`)
  `POINT(571500 6723000)` (corrigée le 1er novembre 2026 : l'ancre était d'abord sur `#4126`).
  Elles joueront quand `#4125` et `#4127` auront un canton. **En attendant**, le tirage de 1973 à
  1982 ne rend que I (436,2 ha) et II (647,1 ha), sous les noms Blois-Est et Blois-Ouest ; III et
  IV (2 674,7 ha) n'ont pas de fraction et manquent sur la carte (vérifié le 1er novembre 2026).
  Régime de 1982 écrit le 1er novembre 2026 : les trois lignes de 1973 reprises sous
  `41018-1982-grande-rue`, `-loire` et `-III-IV`, plus `41018-1982-IV-V`, du 1982-03-14 au
  2013-01-01 (`--morceaux 5`). Ancres datées : I, II et III aux mêmes points qu'en 1973,
  IV `POINT(573300 6722350)`, V `#4127` `POINT(571500 6723000)`. Éprouvé au 2000-06-01, où la
  base a les cinq fractions : I 436,2 ha, II 647,1, III 1 878,5, IV 150,3, V 645,9. De 1982 à
  1992, la carte ne montrait que I et II avant `140`.
  Fichiers : `cartes/sorties/decoupes/41018_blois/`.

---

## Romorantin-Lanthenay (41194)

### 154. Romorantin-Lanthenay de 1973 à 1992 sans canton, et le Nord sous le nom « Romorantin »

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la ville entière de 1973 à 1985, les fractions de 1985 à 1992, et les noms. Le nom « Romorantin-Lanthenay » est daté du 1961-05-29 (fusion), et non de 1941 comme l'écrit l'entrée.

- **Source** : décret n° 84-1228 du 24 décembre 1984, art. 2 (JO du 30 décembre 1984,
  p. 4148-4149, `jorf_txt/JORF_19841230_305_col.txt` l. 14776-14792) : le canton de
  Romorantin-Lanthenay est divisé en Nord (Courmemin, Millançay, Veilleins, Vernou-en-Sologne et la
  ville au nord du bras principal de la Sauldre) et Sud (Loreux, Pruniers, Villeherviers et le reste
  de la ville).
- **Base** : la ville (`29551`) est à 4117 jusqu'au 1973-09-23, puis n'a **aucune appartenance**
  jusqu'au 1992-03-22, date où commencent `29551#4117` et `29551#4129`. Les sept communes rurales
  sont justes : à 4117 jusqu'au 1985-03-10, puis Loreux, Pruniers et Villeherviers à 4129. 4117
  n'a pas de `unit_version` entre 1941 et 1999 : de 1985 à 1999, le Nord s'affiche « Romorantin »
  (comme Guéret-Nord ou Dax).
- **À inscrire** : la ville entière à 4117 du 1973-09-23 au 1985-03-10 ; `29551#4117` et
  `29551#4129` du 1985-03-10 au 1992-03-22 ; le nom Romorantin-Lanthenay-Nord pour 4117 dès le
  1985-03-10 (et Romorantin-Lanthenay pour 1941-1985, la commune ayant absorbé Lanthenay le
  29 mai 1961).
- **Déjà écrit** (1er novembre 2026) : `41194-1985-sauldre`, du 1985-03-10 au 2013-01-01, ancres
  datées Nord `POINT(604629 6699003)`, Sud `POINT(606229 6694175)`. Elles jouent déjà dans le trou
  de 1985 à 1992 (règle de Boulogne) : `carte_coupe_ville` rend au 1988-06-01 Nord 3 498,0 ha et
  Sud 1 006,1 ha, comme en 2000. De 1973 à 1985, la ville manque sur la carte. Fichiers :
  `cartes/sorties/decoupes/41194_romorantin-lanthenay/`.

## Vendôme (41269)

### 155. Vendôme de 1973 à 1992 sans canton, et le 1er canton sous le nom « Vendôme » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la ville entière de 1973 à 1982, les fractions de 1982 à 1992, et les noms I et II.

- **Source** : décret n° 82-60 du 20 janvier 1982, art. 2 (JO du 22 janvier 1982,
  `jorf_txt/JORF_19820122_18_col.txt` l. 997-1052) : le canton de Vendôme est divisé en Vendôme-I
  (Azé, Mazangé, Naveil, Thoré-la-Rochette, Villiers-sur-Loir et la ville au nord de la ligne
  Tours–Brétigny) et Vendôme-II (Areines, Marcilly-en-Beauce, Meslay, Sainte-Anne, Saint-Ouen,
  Villerable, Villiersfaux et la ville au sud).
- **Base** : la ville (`39274`) est à 4124 jusqu'au 1973-09-23, puis n'a **aucune appartenance**
  jusqu'au 1992-03-22, date où commencent `39274#4124` et `39274#4128`. Les communes rurales sont
  justes : à 4124 jusqu'au 1982-03-14, puis Areines, Sainte-Anne, Saint-Ouen, Villerable… à 4128
  (I = 4124, II = 4128). 4124 s'appelle « Vendôme » jusqu'au 1999-01-01, et ne prend le nom
  « Vendôme 1er Canton » qu'ensuite.
- **À inscrire** : la ville entière à 4124 du 1973-09-23 au 1982-03-14 ; `39274#4124` et
  `39274#4128` du 1982-03-14 au 1992-03-22 ; le nom Vendôme-I pour 4124 et Vendôme-II pour 4128
  dès le 1982-03-14.
- **Déjà écrit** (2 novembre 2026) : `41269-1982-fer`, du 1982-03-14 au 2013-01-01, ancres non
  datées I `POINT(553800 6748500)`, II `POINT(556500 6743800)`. `carte_coupe_ville` rend déjà au
  1985-01-01 I 1 271,7 ha et II 1 113,0 ha, comme en 1995 et 2012. De 1973 à 1982, la ville manque
  sur la carte. Fichiers : `cartes/sorties/decoupes/41269_vendome/`.

## Roanne (42187)

### 156. Roanne-Sud absent de 1973 à 1985 : Riorges et Villerest restent à Roanne-Nord, la ville sans canton

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : les fractions de 1973 à 1985 ; 7 communes passées de 4216 à 4234 (Saint-Maurice-sur-Loire jusqu'à sa fusion du 1974-01-01) ; Lentigny et Riorges : borne au 1973-09-23 (leur ligne court de 1955 à 1985), puis pose à 4234 ; le nom Roanne-Nord.

- **Source** : décret n° 73-662 du 13 juillet 1973, art. 4 (JO du 17 juillet 1973,
  `jorf_txt/JORF_19730717_164_col.txt` l. 2117-2140) : le canton de Roanne est divisé en
  Roanne-Nord (Briennon, Mably, La Bénisson-Dieu et la ville au nord de la rue Pierre-Semard, de la
  voie ferrée et du Renaison, plus la rive droite de la Loire) et Roanne-Sud (Pouilly-les-Nonains,
  Saint-Léger-sur-Roanne, Riorges, Villerest, Saint-Maurice-sur-Loire, Saint-Jean-le-Puy,
  Villemontais, Lentigny, Ouches et le reste de la ville).
- **Base** : la ville (`29290`) est à 4216 jusqu'au 1973-09-23, puis n'a **aucune appartenance**
  jusqu'au 1985-03-10, date où commencent `29290#4216` (Roanne-Nord) et `29290#4234`
  (Roanne-Sud). Riorges (42184) et Villerest (42332) sont à **4216** (Nord) de 1973 au 1985-03-10,
  puis à 4234 : Roanne-Sud ne commence qu'en 1985 dans la base. Les autres communes du Sud sont à
  vérifier de la même façon (Pouilly-les-Nonains, Saint-Léger, Saint-Maurice-sur-Loire,
  Saint-Jean-le-Puy, Villemontais, Lentigny, Ouches). Le nom « Roanne-Nord » de 4216 ne commence
  qu'en 1999.
- **À inscrire** : l'unité 4234 (Roanne-Sud) et ses neuf communes dès le 1973-09-23 ;
  `29290#4216` et `29290#4234` du 1973-09-23 au 1985-03-10 ; le nom Roanne-Nord pour 4216 dès le
  1973-09-23.
- **Déjà écrit** (2 novembre 2026) : `42187-1973-nord-sud`, du 1973-09-23 au 2013-01-01, ancres
  non datées Nord `POINT(783500 6551500)` et `POINT(782258 6547171)` (bande de rive droite au
  sud-ouest, 10,8 ha), Sud `POINT(782000 6547900)`. `carte_coupe_ville` rend déjà au 1975-01-01
  Nord 1 230,6 ha et Sud 379,4 ha, comme en 1990 et 2012. Fichiers : `cartes/sorties/decoupes/42187_roanne/`.

## Saint-Chamond (42207)

### 157. Saint-Chamond sans canton de 1973 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la ville entière de 1973 à 1985, et le nom Saint-Chamond-Sud.

- **Sources** : décret n° 73-662 du 13 juillet 1973, art. 2 (JO du 17 juillet 1973,
  `jorf_txt/JORF_19730717_164_col.txt` l. 2080-2086) : canton de Saint-Chamond = Saint-Chamond
  et La Valla-en-Gier. Puis décret n° 84-1229 du 24 décembre 1984 (JO du 30 décembre 1984,
  `jorf_txt/JORF_19841230_305_col.txt` l. 14808-14840) : Saint-Chamond-Nord (la ville au nord d'une
  ligne de voies, sans commune rurale), le reste devenant Saint-Chamond-Sud.
- **Base** : la ville (`30852`) est à 4218 jusqu'au 1973-09-23, puis n'a **aucune appartenance**
  jusqu'au 1985-03-10, date où commencent `30852#4218` et `30852#4240`. La Valla-en-Gier (42322)
  est bien à 4218 sans interruption. 4218 s'appelle « Saint-Chamond » jusqu'en 1999, et
  « Saint-Chamond-Sud » ensuite.
- **À inscrire** : la ville entière à 4218 du 1973-09-23 au 1985-03-10 ; le nom Saint-Chamond-Sud
  pour 4218 dès le 1985-03-10.
- **Déjà écrit** (2 novembre 2026) : `42207-1985-nord-sud`, du 1985-03-10 au 2013-01-01, rognée à
  10 m, ancres non datées Nord `POINT(816500 6490000)`, Sud `POINT(817000 6483500)`. Recette
  conforme (Nord 2 444,4 ha, Sud 3 067,4 ha). De 1973 à 1985, la ville manque sur la carte.
  Fichiers : `cartes/sorties/decoupes/42207_saint-chamond/`.

---

## Alleyras (43005)

### 159. Alleyras de 1965 à 1985 : la commune entière à Saugues (1968-1973) ou sans canton

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 481 à Cayres de 1941 à 1965 ; retrait de 481 à Saugues de 1968 à 1973 ; les deux fractions de 1965-01-01 (fin de l'ANR de Vabres et début de la ligne) à 1985.

- **Sources** : arrêté préfectoral du 28 décembre 1965 (effet au 1er janvier 1966, `insee_mvt`) :
  Vabres (43248, rive gauche de l'Allier, canton de Saugues, arrondissement de Brioude) est réunie à
  Alleyras (rive droite, canton de Cayres, arrondissement du Puy) ; les limites cantonales ne sont
  pas modifiées (Wikipédia, article Alleyras ; R. Nicolas, *Communes dissoutes de l'arrondissement
  du Puy*, Cahiers de la Haute-Loire 1996, Gallica bpt6k32056080 f360, avec deux cartes).
- **Base** : Alleyras (`481`) à Cayres (4306) jusqu'en 1941, puis rien de 1941 à 1968 ; la commune
  entière à **Saugues** (4325) de 1968 au 1973-09-23 (le COG 1968 la range sous Saugues, ligne
  marquée « ! » dans `cog1968/communes_1968_fusion.csv`) ; rien de 1973 à 1985 ; les fractions
  `481#4306` (Cayres) et `481#4325` (Saugues) seulement depuis le 1985-03-10. Vabres (`38531`) à
  Saugues jusqu'au 1965-01-01.
- **À inscrire** : `481` à Cayres de 1941 à 1965 ; les deux fractions de 1965 à 1985 (Cayres pour
  l'ancienne Alleyras, Saugues pour l'ancienne Vabres), en retirant l'appartenance de la commune
  entière à Saugues de 1968 à 1973.
- **Déjà écrit** (3 novembre 2026) : `43005-1965-vabres`, l'ancien contour de Vabres (ANR de 38531),
  du 1965-01-01 au 2013-01-01, source `main`, ancres non datées Cayres `POINT(754320 6423810)`,
  Saugues `POINT(752381 6423878)`. `carte_coupe_ville` tire déjà les deux fractions en 1970 et en
  1980 ; en 1968-1973 la commune entière y est aussi, sous Saugues. Fichiers :
  `cartes/sorties/decoupes/43005_alleyras/`.

---

## Brioude (43040)

### 160. Brioude sans canton de 1973 à 1985, et Brioude-Nord sous le nom « Brioude » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : la ville entière de 1973 à 1985, et le nom Brioude-Nord.

- **Sources** : décret n° 84-1230 du 24 décembre 1984, art. 2 (JO du 30 décembre 1984,
  `jorf_txt/JORF_19841230_305_col.txt` l. 14891-14906) : Brioude-Nord (Saint-Géron,
  Bournoncle-Saint-Pierre, Cohade, Beaumont, Paulhac, Lamothe, Saint-Beauzire,
  Saint-Laurent-Chabreuges et la ville au nord d'une ligne de voies), Brioude-Sud (Chaniat,
  Javaugues, Lavaudieu, Fontannes, Vieille-Brioude, Saint-Just-près-Brioude et le reste de la ville).
- **Base** : la ville (`5984`) au canton de Brioude (4305) jusqu'au 1973-09-23, puis **aucune
  appartenance** jusqu'au 1985-03-10, où commencent `5984#4305` et `5984#4334`. 4305 s'appelle
  « Brioude » jusqu'en 1999 et « Brioude-Nord » ensuite.
- **À inscrire** : la ville entière à 4305 du 1973-09-23 au 1985-03-10 ; le nom Brioude-Nord pour
  4305 dès le 1985-03-10.
- **Déjà écrit** (3 novembre 2026) : `43040-1985-nord-sud`, du 1985-03-10 au 2013-01-01, ancres non
  datées Nord `POINT(730300 6467500)`, Sud `POINT(730300 6465500)`. Recette conforme (Nord 707,3 ha,
  Sud 642,4 ha). Fichiers : `cartes/sorties/decoupes/43040_brioude/`.

---

## Paris (75056) — les quartiers partagés entre deux circonscriptions

Tracé le 3 octobre 2026. Lignes, morceaux, points d'ancre et remarques :
`cartes/sorties/decoupes/75056_paris/paris_coupes_quartiers.csv` (18 lignes, 17 coupes dont une en deux variantes) ;
image `cartes/sorties/decoupes/75056_paris/paris_coupes_quartiers.png` ; en base, tables de travail
`public.paris_coupe_essai` et `public.paris_coupe_morceaux`. Voirie : `75056_*.geojson` et un
extrait par quartier `75PQnn_*.geojson`.

### 1. FAIT (3 octobre 2026) — les fractions de quartier, par `101` et `98`

- **Décision d'Adrien** : des fractions de quartier, découpées par `98`.
- **Inscrit** : `sql/paris.sql § 101` lit `circo/paris_fractions_quartier.csv`
  (32 fractions `PQnn#<côté>`, 74 rattachements de niveau `circo`, 14 quartiers) ; `98` prend la
  clé `PQnn` (`coupe_cle()`, `coupe_niveau()`) ; `99` et `export_web.py` suivent la même clé.
  21 lignes et 32 ancres dans `cartes/coupes_ville.csv` et `coupes_ville_ancres.csv`.
- **Recette** : 14 quartiers conformes dans `98` ; `check_coupe_partition('1970-06-01', '75')`
  rend 7 quartiers découpés, recouvrement nul.
- **Grandes-Carrières et Javel, 1986-2012 : tranchés le 23 décembre 2026** par la loi 86-1197, tableau annexe (texte définitif du
  Sénat, `sources/outremer/textes_pacifique/senat_1986-1987_TA6_loi_86-1197_definitif.pdf`, p. 38-39). Nord de la rue Marcadet
  (101 ha) à la 17e, sud (89 ha) à la 18e ; Javel au nord de Convention, Lourmel, Javel et du quai André-Citroën (40 ha) à la 12e, le reste
  (221 ha) à la 13e. La ligne de la Muette (`PQ62-2`) est refaite sur le même texte, qui va jusqu'à la place Clément-Ader.
- **Reste hors base**, faute d'attribution ou de texte : Épinettes 1958-1986 (§ 3). Tant qu'ils n'ont pas de rattachement, le treillis de `84` donne leur sol
  aux quartiers voisins (motif `comblement`).

### 2. Paris 1928-1940 : la loi du 21 juillet 1927 contredit la base (trouvée le 23 décembre 2026)

- **FAIT le 23 décembre 2026** (accord d'Adrien) : posé en base par `cartes/sorties/decoupes/75056_paris/1927/pose_1927.sql`, état d'avant dans
  `1927/avant/`. La chaîne le refait par `circo/paris_loi_1927.csv` (lu par `paris_circo.py`, par-dessus la transcription de l'atlas, qui
  reste telle quelle) et `circo/paris_fractions_quartier.csv`.
- **Source** : tableau annexé à la loi, JO du 22 juillet 1927, p. 7572-7573 (`sources/circo_1927/`). Un erratum (JO du 12 mars 1928,
  p. 2710) n'a pas été trouvé en ligne : on n'en connaît que la référence.
- **La base** suivait la transcription de l'atlas de Gaudillère. **La loi** dit autre chose dans six arrondissements :
  - **15ᵉ, trois circonscriptions et non deux** : 1re = Saint-Lambert + Javel, côté impair des rues de la Rosière, de Lourmel et de la
    fin de l'avenue Félix-Faure ; 2e = Necker + Grenelle, côté impair des rues Dupleix, Violet et des Entrepreneurs ; 3e = les côtés pairs ;
  - **6ᵉ, deux et non une** : 1re = Monnaie, Odéon ; 2e = Notre-Dame-des-Champs, Saint-Germain-des-Prés ;
  - **13ᵉ** : 1re = Croulebarbe, Maison-Blanche ; 2e = Gare, Salpêtrière ;
  - **14ᵉ** : 1re = Montparnasse, Petit-Montrouge, Santé ; 2e = Plaisance ;
  - **7ᵉ et 11ᵉ** : mêmes limites, autres numéros, ceux du plan (§ 4).
- La liste des députés de la Seine (Wikipédia) a bien trois élus dans le 15ᵉ et deux dans le 6ᵉ en 1928, 1932 et 1936.
- **5ᵉ, laissé tel quel** : la loi réunit Sorbonne et Jardin-des-Plantes, Saint-Victor et Val-de-Grâce, des quartiers opposés qui ne se
  touchent que par un angle ; l'atlas donne Saint-Victor + Sorbonne et Jardin-des-Plantes + Val-de-Grâce. Coquille possible, que l'erratum
  corrigerait. Les totaux imprimés sont justes et ne tranchent pas.
  Cherché sans succès le 23 décembre 2026 : Wikimedia Commons et Wikisource (aucun JO de 1928), Archive.org (Lachapelle 1914 et 1919 seulement),
  « Tableau des élections à la Chambre » de 1936 (Assemblée nationale : résultats sans les quartiers), biographies de Brandon et de Rollin.
  Restent Gallica (JO du 12 mars 1928, p. 2710 ; Lachapelle 1936, bpt6k320440p) : à ouvrir à la main.
- **Lignes** : `PQ59-1927` (Grenelle, 46,6 ha à la 2e et 100,5 à la 3e), `PQ60-1927` (Javel, 45,2 ha à la 1re et 214,9 à la 3e).
  APPROCHE : le côté impair est pris du côté du quartier auquel la loi le joint, pas lu sur les numéros des immeubles ; la ligne de Javel
  s'arrête place Balard, raccord droit de 218 m jusqu'au bord du quartier.
- **Contrôle** : à neuf dates de 1905 à 1990, ni trou ni superposition ; les 39 circonscriptions de Paris (37 avant) d'un seul tenant ; la
  chaîne et la base donnent les mêmes 86 rattachements.
- **Unités** : 1/6, 2/6 et 3/15 créées, `Q1928_1940#6` retirée.
- **Pas touché** : les numéros du 7ᵉ et du 11ᵉ de 1889 à 1919, que la loi de 1927 ne dit pas (§ 4).

### 3. 1958-1986, 17ᵉ : ce que le plan corrige dans la transcription

- **Vérifié le 23 décembre 2026 — clos** : la base est juste (Plaine-Monceau et Batignolles coupés entre la 22e, la 23e et la 24e, Épinettes entier à la 24e, `paris.sql § 101` et `§ 162`). `circo/paris_decoupage.csv` n'est pas corrigé, exprès : c'est la transcription de l'atlas, et `extrait_paris.py` la réécrit depuis le tableur.
- **Non inscrit par `144` (15 novembre 2026)** : corrections de `circo/paris_decoupage.csv` (un fichier, pas la base).

- **Plaine-Monceau** : la transcription lui donnait la remarque des Batignolles. La légende du
  plan dit « divisé suivant les rues de Prony et de Courcelles ». Ligne tracée : ouest 40,5 ha à
  la 22ᵉ, est 100,3 ha à la 23ᵉ. À corriger dans `circo/paris_decoupage.csv` (remarque).
- **Épinettes** : entier dans la 24ᵉ sur le plan. La ligne `1958-1986, 23, epinettes` de la
  transcription est de trop ; le quartier n'est pas coupé.
- **Batignolles** : bande à l'est de Nollet-Darcet (13,9 ha) à la 24ᵉ, le reste à la 23ᵉ.

### 4. Numéros de circonscription que le plan 1928-1940 contredit

- **Trié le 23 décembre 2026 — reste, faute de source** : numéros de 1889 à 1919 ; 1928-1940 corrigé le 23 décembre.
- **Non inscrit par `144` (15 novembre 2026)** : numeros de circonscription contredits par le plan : arbitrage d'Adrien.

- **11ᵉ** : XI1 = Folie-Méricourt, XI2 = sud-ouest du boulevard Voltaire, XI3 = nord-est. La
  transcription nomme `3/11` la Folie-Méricourt et `1/11`, `2/11` les deux moitiés, à l'identique.
  Sans doute vrai aussi de 1889 à 1919 (la remarque dit « la 2eme et la 3eme »), sans plan vu.
- **Confirmé pour 1928-1940** par la loi du 21 juillet 1927, au 7ᵉ comme au 11ᵉ (§ 2) ; corrigé en base le 23 décembre 2026. Reste 1889-1919, sans texte.
- **7ᵉ** : VII1 = Invalides, Saint-Thomas-d'Aquin et l'est de l'École-Militaire ; VII2 =
  Gros-Caillou et l'ouest. La transcription de 1928-1940 porte l'inverse (`1/7` = Gros-Caillou).
- **12ᵉ, 1958-1986** : le nord de Picpus (127,4 ha) est à la 11ᵉ avec Bel-Air, le sud et le bois
  à la 12ᵉ — l'inverse de ce que les contacts laissaient déduire.

### 5. `ecole-militaire` deux fois dans la même circonscription (1958-1986 circo 5, 1986 circo 3)

- **Trié le 23 décembre 2026 — clos** : doublon de saisie sans effet.
- **Non inscrit par `144` (15 novembre 2026)** : doublon de saisie, rien a inscrire.

- Doublon de saisie déjà noté dans `circo/note_paris.md` : pas une coupe, rien de tracé.

---

## Rezé (44143)

### 161. Rezé sans canton de 1955 à 1985, et Bouguenais à Bouaye au lieu de Rezé de 1973 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Rezé entière à Bouaye de 1955 à 1973 (la chronologie ne montre rien entre 1955 et 1973), fractions 4404/4451 de 1973 à 1985, Bouguenais passe en 4451 (unite).

- **Source** : décret n° 73-725 du 23 juillet 1973, art. 3 et 4 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt` l. 2446-2460) : création du canton de Rezé (Bouguenais et la
  part de Rezé au nord-ouest de la « RN 23 bis »), le reste de Rezé à Bouaye avec Brains, Bouaye,
  Saint-Léger-les-Vignes, Pont-Saint-Martin et Saint-Aignan-de-Grand-Lieu. L'art. 4 écrit « non
  incluse dans le canton de Bouaye » pour « de Rezé » (coquille du JO).
- **Base** : Rezé (`28966`) à Bouaye (4404) jusqu'au 1955-01-01, puis **aucune appartenance**
  jusqu'au 1985-03-10, où commencent `28966#4404` (Bouaye) et `28966#4451` (Rezé). Bouguenais
  (`5214`) reste à Bouaye jusqu'au 1985-03-10 et ne passe à Rezé (4451) qu'à cette date.
- **À inscrire** : Rezé entière à Bouaye du 1955-01-01 au 1973-09-23 (à vérifier : rien dans la
  chronologie entre 1955 et 1973) ; `28966#4404` et `28966#4451` dès le 1973-09-23 ; Bouguenais à
  4451 dès le 1973-09-23.
- **Déjà écrit** (4 novembre 2026) : `44143-1973-rn23bis`, du 1973-09-23 au 2013-01-01, ancres non
  datées Rezé `POINT(354661 6686274)`, Bouaye `POINT(356081 6684532)`. `carte_coupe_ville` tire
  déjà les deux morceaux en 1980, 1990 et 2010 (1 078,0 et 485,7 ha) ; il manque en 1973-1985 les
  appartenances. Fichiers : `cartes/sorties/decoupes/44143_reze/`.

---

## Saint-Herblain (44162)

### 162. Saint-Herblain sans canton de 1973 à 1985, Indre dans Nantes-7 de 1973 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : atome entier en 4452 de 1973 à 1982 (code déduit, voir surprises), Indre en 4452 (unite), fractions 4452/4455 de 1982 à 1985, plus le nom « Saint-Herblain » de 1973 à 1982.

- **Sources** : décret n° 73-725 du 23 juillet 1973, art. 2 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt` l. 2442-2445) : « un canton comprenant les communes de
  Saint-Herblain et d'Indre », chef-lieu Saint-Herblain. Décret n° 82-59 du 20 janvier 1982, art. 1
  (JO du 22 janvier 1982, `jorf_txt/JORF_19820122_18_col.txt` l. 882-904) : division en
  Saint-Herblain-Est et Saint-Herblain-Ouest-Indre.
- **Base** : Saint-Herblain (`32239`) à Nantes-7 (4426) jusqu'au 1973-09-23, puis **aucune
  appartenance** jusqu'au 1985-03-10, où commencent `32239#4452` (Est) et `32239#4455`
  (Ouest-Indre). Indre (`17552`) reste à Nantes-7 du 1973-09-23 au 1982-03-14, puis passe à 4455.
- **À inscrire** : un canton de Saint-Herblain (Saint-Herblain entière et Indre) du 1973-09-23 au
  1982-03-14 ; `32239#4452` et `32239#4455` dès le 1982-03-14.
- **Déjà écrit** (4 novembre 2026) : `44162-1982-est-ouest`, du 1982-03-14 au 2013-01-01, ancres non
  datées Est `POINT(351026 6690069)`, Ouest-Indre `POINT(348726 6690978)`. Fichiers :
  `cartes/sorties/decoupes/44162_saint-herblain/`.

---

## Saint-Nazaire (44184)

### 163. Saint-Nazaire sans canton de 1973 à 1985 ; Pornichet dans 4439 de 1973 à 1982 ; 4439 nommé « Saint-Nazaire » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 4439/4453 de 1973 à 1985 et 4456 de 1982 à 1985, Pornichet en 4453 de 1973 à 1982, nom Saint-Nazaire-Est de 1973 à 1999.

- **Sources** : décret n° 73-725 du 23 juillet 1973, art. 5 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt`) : Saint-Nazaire-Est (partie de la ville), Saint-Nazaire-Ouest
  (Pornichet et le reste de la ville), Montoir-de-Bretagne (sans part de Saint-Nazaire). Décret
  n° 82-59 du 20 janvier 1982, art. 3 (JO du 22 janvier 1982) : l'Ouest divisé en Saint-Nazaire-Centre
  et Saint-Nazaire-Ouest-Pornichet. Décret n° 85-130 du 29 janvier 1985, art. 2 et 3 (JO du 30 janvier
  1985) : Pornichet au canton de La Baule-Escoublac, deux secteurs du Centre à l'Ouest.
- **Base** : Saint-Nazaire (`33769`) au canton 4439 jusqu'au 1973-09-23, puis **aucune appartenance**
  jusqu'au 1985-03-10, où commencent `33769#4439` (Est), `33769#4453` (Ouest), `33769#4456` (Centre).
  4439 s'appelle « Saint-Nazaire » jusqu'en 1999 et « Saint-Nazaire-Est » ensuite (code 39 de
  l'INSEE = Saint-Nazaire-Est). Pornichet (44132) reste à 4439 du 1973-09-23 au 1982-03-14, au
  lieu de 4453.
- **À inscrire** : `33769#4439` et `33769#4453` du 1973-09-23 au 1985-03-10 ; `33769#4456` du
  1982-03-14 ; Pornichet à 4453 du 1973-09-23 au 1982-03-14 ; le nom Saint-Nazaire-Est pour 4439
  dès le 1973-09-23.
- **Déjà écrit** (4 novembre 2026) : `44184-1973-A` (1973-09-23 → 1982-03-14), `44184-1982-A` et
  `44184-1982-B` (1982-03-14 → 1985-03-10), `44184-1985-A` et `44184-1985-D` (1985-03-10 → 2013-01-01),
  ancres datées par régime : Est `POINT(307182 6700352)`, Centre `POINT(302350 6700986)`, Ouest
  `POINT(301266 6696761)`. Fichiers : `cartes/sorties/decoupes/44184_saint-nazaire/`.

---

## Orléans (45234)

### 164. Orléans : La Source dans le contour d'avant 1959 ; Nord-Est, Nord-Ouest et Sud absents de 1941 à 1973 ; Orléans-III, IV et V absents de 1973 à 1982

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : contour d'avant 1959 (La Source).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 4523/4524/4525 de 1941 à 1982, retrait de l'atome entier du 4524 (1968-1973), noms Bourgogne et Carmes. Reste à faire : le contour d'Orléans avant 1959 (La Source), qui demande une géométrie ANR.

- **Sources** : décret n° 73-726 du 23 juillet 1973, art. 2 à 5 (JO du 25 juillet 1973,
  `jorf_txt/JORF_19730725_171_col.txt`) : Nord-Ouest divisé (Orléans-Bannier ou III, Fleury-les-Aubrais,
  Saint-Jean-de-la-Ruelle), Nord-Est dédoublé (Orléans-Saint-Marc ou IV, Saint-Jean-de-Braye), Sud
  dédoublé (Orléans-Saint-Marceau-La Source ou V, Olivet) ; Est renommé Bourgogne (I), Ouest Carmes (II).
  Décret n° 82-81 du 25 janvier 1982 (JO du 26 janvier 1982) : six cantons. Chronologie :
  `cantons/chronologie_cantonale.csv` (1806-08-21, 1973-07-23, 1982-01-25).
- **Base** : `25733#4521` (Est) et `#4522` (Ouest) de 1815 à 2013 sans interruption ; `#4523`
  (Nord-Est), `#4524` (Nord-Ouest), `#4525` (Sud) de 1815 à 1941, puis rien jusqu'au 1982-03-14 ;
  l'atome entier `25733` au canton 4524 Nord-Ouest du 1968-01-01 au 1973-09-23, en même temps que les
  fractions Est et Ouest. Les noms de 1973 (Bourgogne, Carmes) ne sont pas portés : 4521 et 4522
  restent « Est » et « Ouest » jusqu'en 2013.
- **Contour** : l'ANR de l'atome 25733 n'a qu'un état (1790-2020, 2 762 ha), qui comprend La Source,
  prise à Olivet et Saint-Cyr-en-Val en 1959 ; `insee_mvt` n'a pas ce transfert. Avant 1959 la cible
  est trop grande et le Sud (`#4525`) reçoit La Source.
- **À inscrire** : `#4523`, `#4524`, `#4525` du 1941-01-01 au 1973-09-23 (et retirer l'atome entier du
  4524 en 1968-1973) ; Orléans-III sous 4524, IV sous 4523, V sous 4525 du 1973-09-23 au 1982-03-14
  (règle du 13 octobre 2026 : l'unité du régime suivant qui hérite le plus) ; les noms Bourgogne et
  Carmes pour 4521 et 4522 dès le 1973-09-23 ; le contour d'Orléans avant 1959.
- **Déjà écrit** (4 novembre 2026) : `45234-1806-*` (1815-01-01 → 1973-09-23 ; décret du
  21 août 1806 lu le 22 décembre 2026, voir ci-dessous),
  `45234-1973-*` (→ 1982-03-14 ; la limite I / II, que le décret ne redécrit pas, en `main`),
  `45234-1982-*` (→ 2013-01-01), ancres datées par régime : Est / Bourgogne `POINT(618600 6756300)`,
  Ouest / Carmes `POINT(617700 6756300)`, Nord-Ouest / III `POINT(617200 6757500)`, Nord-Est / IV
  `POINT(619500 6757500)`, Sud / V / Saint-Marceau `POINT(618000 6754500)`, Bannier 1982
  `POINT(617500 6757600)`, La Source `POINT(620000 6748500)`. Fichiers : `cartes/sorties/decoupes/45234_orleans/`.
- **Décret du 21 août 1806, lu le 22 décembre 2026** (*Bulletin des lois*, IV, B. 115, n° 1878 ;
  Rondonneau, t. 10, p. 485-486). Aucun tracé n'est modifié, seules les notes le sont :
  - `C` (Est / Ouest) passe en `texte` : « une ligne tirée de la porte Bannier, passant par la rue
    Bannier et la rue Impériale, et aboutissant à la culée du pont » (rue Impériale tenue pour la rue Royale) ;
  - `W1`, `E1` et le boulevard de Verdun dans `D` (ville / faubourgs) restent en `main` : Est et Ouest
    sont la ville « située entre les faubourgs », sans voie nommée ; les boulevards suivent les remparts ;
  - `loire` reste en `main` : le Sud reçoit le faubourg Saint-Marceau, le fleuve n'est pas nommé ;
  - `F` et la rue Émile-Zola dans `D` (Nord-Ouest / Nord-Est) restent une hypothèse entière : le décret
    sépare le faubourg Bannier du faubourg Saint-Vincent sans décrire la limite.
  - Communes : Nord-Ouest et Nord-Est de la base au 1er janvier 1816 sont conformes au décret.
    **Boulay-les-Barres est nommée au Nord-Ouest**, distraite du canton d'Ingré supprimé : son enclave
    dans le canton de Patay (1806-1973) est réelle.

---

## Cahors (46042)

### 165. Cahors : l'atome entier au canton Nord de 1968 à 1985, en même temps que les fractions

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : retrait de l'atome entier 6548 du 4602 (2 lignes).

- **Sources** : arrêté du 13 brumaire an X (Rondonneau, t. 8, p. 538) ; décret n° 84-1231 du
  24 décembre 1984 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`).
- **Base** : `6548#4602` (Nord) et `#4603` (Sud) de 1815 à 2013, `#4631` (Nord-Ouest) dès le
  1985-03-10 ; mais l'atome entier `6548` est aussi au canton 4602 du 1968-01-01 au 1985-03-10.
- **À inscrire** : retirer l'appartenance de l'atome entier `6548` à 4602 sur 1968-1985 (doublon
  des fractions).
- **Déjà écrit** (4 novembre 2026) : `46042-1801-T/W/E` (1815-01-01 → 1985-03-10) et
  `46042-1985-T/W/E/N` (1985-03-10 → 2013-01-01) ; T du texte de l'an X, W et E en `main`
  (prolongements hors de la ville pris au décret de 2014), N du décret 84-1231. Ancres datées :
  Nord / Nord-Est `POINT(575700 6374500)` puis `POINT(576421 6374685)`, Nord-Ouest
  `POINT(575300 6374500)`, Sud `POINT(576500 6371500)`. Fichiers : `cartes/sorties/decoupes/46042_cahors/`.

---

## Figeac (46102)

### 166. Figeac : limite Est / Ouest sans texte, posée sur les IRIS

- **Constaté fait en base (15 novembre 2026, relu pour `144`)** : la base est conforme (`13863#4608`/`#4609` de 1941 à 2013). Il reste seulement une source à chercher (Gaudillère, plan des sections), sans rien à inscrire.

- **Sources** : arrêté du 13 brumaire an X (Rondonneau, t. 8, p. 537) : l'Est « comprendra la section
  de la Liberté », l'Ouest « la section de l'Égalité », sans limite. Rien dans Wikipédia ni dans le
  dépôt.
- **Base** : `13863#4608` (Est) et `#4609` (Ouest) de 1815 à 2013 ; rien à corriger.
- **À chercher** : la page de Gaudillère ou un plan des sections de 1790 ; la ligne actuelle
  (`46102-iris`, source `iris`) suit le contour du Centre ancien et de la Zone urbaine Est, en îlot.
- **Déjà écrit** (4 novembre 2026) : `46102-iris` (1815-01-01 → 2013-01-01), ancres non datées Est
  `POINT(623592 6390632)`, Ouest `POINT(621000 6389000)`. Fichiers : `cartes/sorties/decoupes/46102_figeac/`.

---

## Agen (47001)

### 167. Agen : quatre cantons de 1973 à 1985 et cinq de 1985 à 1988 absents ; Le Passage dans Agen-1 jusqu'en 1988

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 4736/4737 de 1973 à 1988 et 4740 de 1985 à 1988, Le Passage en 4737 (unite), noms Agen-Centre, Agen-Est puis Agen-Nord-Est.

- **Sources** : décret 73-663 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`) :
  Agen-Centre (sans commune rurale), Agen-Est (Bajamont, Boé, Bon-Encontre, Pont-du-Casse), Agen-Nord
  (Colayrac-Saint-Cirq, Foulayronnes, Saint-Hilaire-de-Lusignan), Agen-Ouest (Le Passage) ; décret
  84-1232 du 24 décembre 1984 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305`) : Agen-Sud-Est
  (Boé, Bon-Encontre) détaché de l'Est, qui devient Agen-Nord-Est. Textes dans
  `cantons/communes_coupees_1973_1984.csv`.
- **Base** : la ville reste en deux fractions `148#4701` (Agen-1) et `148#4702` (Agen-2) du 1973-09-23
  au 1988-09-25 ; `148#4736` (Nord), `#4737` (Ouest) et `#4740` (Sud-Est) n'ont d'appartenance qu'à
  partir du 1988-09-25 (date COG). Le Passage est sous 4701 du 1973-09-23 au 1988-09-25, alors que 4701
  est ensuite Agen-Centre (sans commune rurale) ; Boé et Bon-Encontre passent bien à 4740 le 1985-03-10.
- **À inscrire** : `148#4736` en 4736 et `148#4737` en 4737 du 1973-09-23 au 1988-09-25 ; `148#4740` en
  4740 du 1985-03-10 au 1988-09-25 ; Le Passage en 4737 du 1973-09-23 au 1988-09-25 (au lieu de 4701).
  Noms : 4701 = Agen-Centre et 4702 = Agen-Est (puis Nord-Est en 1985) dès 1973 (pas d'`unit_version`
  entre 1941 et 1999). D'ici là, le tirage de 1973-1988 ne rend que le Centre et l'Est (Nord-Est après 1985) ;
  il perd le Nord (307 ha) et l'Ouest (175 ha), et de 1985 à 1988 le Sud-Est (54 ha) aussi.
- **Déjà écrit** (8 novembre 2026) : `47001-1801-A/B/C` (1815-01-01 → 1973-09-23 ; C en source `main`),
  `47001-1973-A` à `E` (→ 1985-03-10, `--morceaux 4`), `47001-1985-A` à `F` (→ 2013-01-01). Ancres
  datées : Agen-1 / Nord `148#4701=POINT(509800 6349000)` et Agen-2 `148#4702=POINT(509900 6347300)`
  avant 1973 ; ensuite Centre `148#4701=POINT(509900 6347300)`, Est / Nord-Est
  `148#4702=POINT(511300 6349200)`, Nord `148#4736=POINT(509800 6349000)`, Ouest
  `148#4737=POINT(509400 6346300)`, Sud-Est `148#4740=POINT(511300 6347400)`. Fichiers :
  `cartes/sorties/decoupes/47001_agen/`.

---

## Marmande (47157)

### 168. Marmande sans fractions de 1973 à 1988 ; Mauvezin-sur-Gupie, associée de 1972 à 2003, dans le canton de Seyches jusqu'en 1988

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : Mauvezin-sur-Gupie, associée : Seyches ou Marmande de 1973 à 1988.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 4719/4738 de 1973 à 1988. Beaupuy, Sainte-Bazeille et Saint-Martin-Petit passent en 4738 : Saint-Martin-Petit est bien nommée au décret 73-663 (`communes_coupees` l. 62). Non fait : Mauvezin-sur-Gupie, commune associée laissée en 4731 de 1973 à 1988. C'est l'arbitrage demandé par l'entrée.

- **Sources** : décret 73-663 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`,
  l. 2228-2257) : Marmande-Est (Agmé, Birac-sur-Trec, Fauguerolles, Gontaud-de-Nogaret, Hautesvignes,
  Longueville, Saint-Pardoux-du-Breuil, Taillebourg, Virazeil) et Marmande-Ouest (Beaupuy,
  Sainte-Bazeille, Saint-Martin-Petit), chacun avec une portion de Marmande. Mauvezin-sur-Gupie est
  associée à Marmande du 1972-11-01 au 2003-02-03 (`insee_mvt`) ; le décret de 1973 ne la nomme pas.
- **Base** : l'atome entier `21271` en 4719 jusqu'au 1973-09-23, puis plus rien jusqu'au 1988-09-25 ;
  fractions `21271#4719` (Est) et `#4738` (Ouest) du 1988-09-25 au 2013-01-01. Mauvezin (`21684`) en
  4731 (Seyches) jusqu'au 1988-09-25, puis en 4738. Les communes rurales de l'Ouest (Beaupuy,
  Sainte-Bazeille) restent en 4719 de 1973 à 1988.
- **À inscrire** : `21271#4719` en 4719 et `#4738` en 4738 du 1973-09-23 au 1988-09-25 ; Beaupuy et
  Sainte-Bazeille (et Saint-Martin-Petit, à vérifier) en 4738 dès le 1973-09-23. Mauvezin : à trancher
  (texte de rattachement cantonal de la commune associée non trouvé) ; la ligne la laisse du côté Ouest.
  Les ancres non datées font déjà tirer les deux morceaux de 1973 à 1988, sans appartenance en base.
- **Déjà écrit** (8 novembre 2026) : `47157-1973-M` et `47157-1973-L` (1973-09-23 → 2003-02-03),
  `47157-2003-M` (2003-02-03 → 2013-01-01). Ancres non datées : Est `21271#4719=POINT(477500 6383500)`,
  Ouest `21271#4738=POINT(472000 6383000)`. Fichiers : `cartes/sorties/decoupes/47157_marmande/`.

---

## Villeneuve-sur-Lot (47323)

### 169. Villeneuve-sur-Lot sans fractions de 1973 à 1988

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 4734/4739 de 1973 à 1988 (les communes rurales sont déjà conformes).

- **Source** : décret 73-663 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`) :
  Villeneuve-sur-Lot-Nord (Le Lédat et la rive droite du Lot), Villeneuve-sur-Lot-Sud (Bias, Pujols,
  Saint-Antoine-de-Ficalba, Sainte-Colombe-de-Villeneuve, Sembas et la rive gauche).
- **Base** : l'atome entier `40317` en 4734 jusqu'au 1973-09-23, rien ensuite jusqu'au 1988-09-25 ;
  fractions `40317#4734` (Nord) et `#4739` (Sud) du 1988-09-25 au 2013-01-01.
- **À inscrire** : `40317#4734` en 4734 et `#4739` en 4739 du 1973-09-23 au 1988-09-25 ; les
  communes rurales de 4739 y sont déjà depuis le 1973-09-23.
- **Déjà écrit** (8 novembre 2026) : `47323-1973-lot` (1973-09-23 → 2013-01-01), ancres non datées
  Nord `40317#4734=POINT(519873.9 6373385.15)`, Sud `40317#4739=POINT(519791.6 6368656.75)`.
  Fichiers : `cartes/sorties/decoupes/47323_villeneuve-sur-lot/`.

---

## Mende (48095)

### 170. Mende-Nord de 1982 à 1999 : l'unité 4814 garde le nom « Mende »

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : noms seuls : « Mende » (1941-1982) et « Mende-Nord » (1982-1999) pour 4814, « Mende-Sud » (1982-1999) pour 4825.

- **Source** : décret n° 82-30 du 15 janvier 1982 (JO du 16 janvier 1982 ;
  `jorf_txt/JORF_19820116_13_col.txt` l. 1354-1373) : « le canton de Mende est divisé en deux
  cantons », Mende-Nord (Badaroux, imprimé « Baradoux », Le Born, Le Chastel-Nouvel, Pelouse + la
  ville au nord du Lot et entre le Lot et les boulevards) et Mende-Sud (Balsièges, Brenoux,
  Lanuéjols, Saint-Bauzile, Saint-Étienne-du-Valdonnez + le reste de la ville).
- **Base** : fractions `21932#4814` et `#4825` du 1982-03-14 au 2013-01-01, communes rurales
  conformes au décret. L'unité 4814 n'a pas de `unit_version` de 1941 à 1999 (versions : « Mende »
  1815-1941, « Mende-Nord » 1999-2013) ; 4825 n'en a qu'à partir de 1999. Le repli affiche
  « Mende » pour 4814 de 1982 à 1999. Même cas que Guéret (n° 114).
- **À inscrire** : « Mende » (1941-1982) et « Mende-Nord » (1982-1999) pour 4814 ; « Mende-Sud »
  (1982-1999) pour 4825. Le nom n'affecte pas le tirage.
- **Déjà écrit** (8 novembre 2026) : `48095-1982-nord-sud` (1982-03-14 → 2013-01-01), ancres non
  datées Nord `21932#4814=POINT(739600 6380700)`, Sud `21932#4825=POINT(739680 6379950)`.
  Fichiers : `cartes/sorties/decoupes/48095_mende/`.

---

## Angers (49007), suite

### 171. Angers de 1964 à 1985 : trois fractions pour quatre, sept puis huit cantons

- **Trié le 23 décembre 2026 — clos** : complet depuis `§ 237` et `§ 217`.
- **Complété le 22 décembre 2026** : les quatre cantons de 1964 à 1973 (Est = 4903, Sud = 4937), `villes.sql § 237` ; circonscriptions à deux niveaux jusqu'en 1986, `trous_reports.sql § 217`. Rien ne reste.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fait pour 1973-1985 : fractions IV à VII (4936-4939) et VIII (4941, dès 1982) ; communes de II (Le Plessis-Grammoire, Saint-Barthélemy) et de VI (Beaucouzé, Bouchemaine) ; trous de VII et VIII comblés (voir surprises) ; noms Angers-I à VIII. Non fait pour 1964-1973 : l'Est n'a pas d'unité, et le choix entre créer une unité ou reprendre 4903 reste une question ouverte dans l'entrée. Les noms Nord/Ouest/Sud de 1964 ne sont donc pas posés non plus.

- **Sources** : décret du 28 janvier 1964 (JO du 30 janvier 1964, `jorf_txt/JORF_19640130_25_col.txt`
  l. 2234-2248 : Nord-Est remplacé par Nord et Est, sur plan ; Nord-Ouest et Sud-Est renommés Ouest et
  Sud) ; décret 73-727 (JO du 25 juillet 1973, l. 2691-2790 : I, II, IV à VII ; art. 2 : Est → III) ;
  décret 75-955 du 16 octobre 1975 (JO du 19 octobre 1975, `JORF_19751019_244`, l. 376-470) ; décret
  82-61 (JO du 22 janvier 1982, l. 1089-1120 : VII → VII et VIII) ; décret 85-84 (JO du 24 janvier
  1985, l. 1233-1290 : Sud, Centre, Trélazé ; I, II, VI, VII, VIII → Nord-Est, Est, Ouest, Nord,
  Nord-Ouest).
- **Base** : de 1964 à 1985, seulement `804#4901` (« Nord-Est », 1964-1985), `#4902` et `#4903`
  (« Nord-Ouest », « Sud-Est ») ; en 1966, 4901 porte les communes du Nord de 1964 (Saint-Barthélemy,
  Le Plessis-Grammoire, Sarrigné…), 4903 n'a qu'Andard. De 1973 à 1985, 4901 a les communes de I, 4936
  celles de IV (Andard, Brain, Sarrigné, Trélazé), 4939 celles de VII ; Le Plessis-Grammoire et
  Saint-Barthélemy (II), Beaucouzé et Bouchemaine (VI) n'ont pas de canton ; Avrillé reste en 4939
  jusqu'en 1985 au lieu de VIII (4941) dès 1982. Les noms de 4901-4903 restent ceux de 1801 jusqu'en
  1999.
- **À inscrire** : 1964-1973 : Nord = 4901, Ouest = 4902, Sud = 4903, Est sans unité (créer, ou
  reprendre 4903 « Centre » qui descend de III ?) ; 1973-1985 : fractions `804#4936` (IV), `#4937`
  (V), `#4938` (VI), `#4939` (VII), et `#4941` (VIII) dès 1982-03-14 ; II = 4902, III = 4903 ; les
  communes de II et VI ; noms I à VIII de 1973 à 1985.
- **Déjà écrit** (8 novembre 2026) : cinq passes `49007-1964-*`, `-1973-*`, `-1975-*`, `-1982-*`,
  `-1985-*`, ancres datées : Nord-Est / I / Nord (1964) `POINT(433928 6715479)`, Est / II
  `POINT(434460 6714270)`, Centre / III `POINT(432950 6713350)`, IV `POINT(432950 6711800)`, Trélazé
  `POINT(434434 6712004)`, Sud / V `POINT(431692 6711609)`, Ouest / VI `POINT(429559 6713878)`, Nord /
  VII `POINT(432922 6717326)`, Nord-Ouest / VIII `POINT(431190 6716140)`. Fichiers :
  `cartes/sorties/decoupes/49007_angers/` (`passes.sh`, `notes.py`, `trace_angers.py`).
- **Décision d'Adrien (8 novembre 2026)** : garder l'île Saint-Aubin au Nord-Est de 1801 à 1964 (ligne
  `49007-1` inchangée). Conséquence : l'île (638 ha) passe du Nord-Est à l'Ouest en 1964 sans texte qui le
  dise ; à revoir si le plan de 1964 ou Gaudillère montre autre chose. Contexte : Le texte de 1973 met la limite I / VII sur la Sarthe (île
  à l'Ouest) ; la ligne `49007-1` de 1801-1964 la donnait au Nord-Est par la Mayenne (déduction de
  l'entrée n° 57). Les lignes de 1964-1973 suivent la Sarthe. Le texte de 1973 confirme en revanche
  l'attribution de l'entrée n° 57 pour C-D : l'Est (III) est à l'est de la ligne, et touche Trélazé.

---

## Cholet (49099)

### 172. Cholet de 1961 à 1985 : la ville entière dans un seul canton, puis dans aucun

- **Trié le 23 décembre 2026 — reste, contour ANR à refaire** : Le Puy-Saint-Bonnet dans le contour.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : gestes faits : l'atome entier est borné au 1961-08-10 et retiré du 4935 (1968-1973). Fractions Ouest/Est de 1961 à 1973, puis I/II/III de 1973 à 1985. La Séguinière et Saint-Christophe passent à l'Ouest dès 1961. Saint-Christophe et La Tessoualle passent en III dès 1973. Noms de 1961-1973, de 1973-1985 et de 1985-1999. Non fait : Le Puy-Saint-Bonnet dans la cible, qui demande une géométrie.

- **Sources** : décret du 10 août 1961 portant création d'un nouveau canton à Cholet (JO du 15 août 1961,
  p. 7659-7660, `jorf_txt/JORF_19610815_191_col.txt` l. 500-520 : Cholet-Ouest avec La Séguinière et
  Saint-Christophe-du-Bois, Cholet-Est avec les dix autres communes, la ville coupée par la D20, les rues de
  Lorraine, Sadi-Carnot, Nationale, le boulevard Gustave-Richard, la place de la République, le boulevard
  Hérault et la V.O. n° 5) ; décret 73-727 du 23 juillet 1973 (`cantons/communes_coupees_1973_1984.csv`
  l. 225-227 : Cholet-I, II, III) ; décret 75-955 du 16 octobre 1975 (JO du 19 octobre 1975,
  `JORF_19751019_244`, l. 500-537 : mêmes cantons redécrits) ; décret du 26 juillet 1973 (JO p. 8428 :
  Le Puy-Saint-Bonnet rattaché au canton de Cholet ; associé à Cholet le 1er septembre 1973).
- **Base** : l'atome entier `9424` est dans 4912 (« Cholet ») jusqu'au 1er janvier 1968, puis dans 4935
  (« Cholet 1er Canton ») jusqu'au 23 septembre 1973 ; de 1973 au 10 mars 1985, Cholet n'a **aucun** canton.
  Les fractions `9424#4935` (I), `#4912` (II, nommée « Cholet » jusqu'en 1999) et `#4940` (III) n'existent
  qu'à partir du 10 mars 1985. Les communes : le partage Ouest / Est (La Séguinière et Saint-Christophe en
  4935) ne commence qu'en 1968 au lieu du 10 août 1961 ; La Tessoualle (49343) reste en 4912 jusqu'en 1985
  au lieu de III dès 1973 ; Saint-Christophe (49269) reste en 4935 jusqu'au 7 mars 1976 (cantonales qui suivent le décret 75-955), puis
  passe en 4940 ; III n'existe donc en base qu'à partir de 1976.
- **À inscrire** : 1961-1973 : fractions `9424#4935` (Ouest) et `9424#4912` (Est) ; 1973-1985 : fractions
  `9424#4935` (I), `#4912` (II), `#4940` (III), avec le Puy-Saint-Bonnet dans la cible ; Saint-Christophe et La Tessoualle à
  4940 dès 1973 ; noms Cholet-Ouest / Cholet-Est (1961-1973) et Cholet-I / II / III (1973-1985, puis
  « 1er », « 2e », « 3e Canton »).
- **Déjà écrit** (8 novembre 2026) : lignes `49099-1961-OE` (1961-08-10 → 1973-09-23) et
  `49099-1973-A`, `-B`, `-C` (1973-09-23 → 2013-01-01), ancres datées : Ouest / I (`9424#4935`)
  `POINT(404500 6670500)`, Est / II (`9424#4912`) `POINT(407000 6670500)`, III (`9424#4940`)
  `POINT(405500 6667500)`. Fichiers : `cartes/sorties/decoupes/49099_cholet/` (`passes.sh`, `notes.py`,
  `trace_cholet.py`).

## Jullouville (50066)

### 173. Jullouville de 1973 à 1982 : aucune fraction, et les communes associées comptées deux fois

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : Saint-Pair et Carolles, associées : comptées à part ou avec Jullouville.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fait : l'atome entier est borné au 1973-01-01 ; fractions 5015/5042 de 1973 à 1982 ; Saint-Michel-des-Loups borné au 1973-01-01. Non fait : les appartenances propres de Saint-Pair (1973-1978) et de Carolles (1973-2000). L'entrée laisse le choix (« ou cible de Jullouville réduite d'autant »), c'est donc un arbitrage. Si l'on suit le traitement des n° 176 et 177, l'ANR tranche presque : 33892 n'a pas de géométrie de 1972 à 1977, ni 6971 de 1972 à 1999. Les gestes seraient alors : borne 33892/5015 au 1973-01-01 ; retire de 33892/5015 de 1973-09-23 à 1999-01-01 (2 lignes) ; pose 33892→5015 de 1977-01-01 à 1999-01-01 ; même schéma pour 6971/5042 (borne au 1973-01-01, retire de 1973-09-23 à 2000-01-01 en 3 lignes, pose de 1999-01-01 à 2000-01-01).

- **Sources** : `insee_mvt` : fusion-association du 1er janvier 1973 (mod 33) de Bouillon (50066, canton
  de Granville), Saint-Michel-des-Loups (50526) et Carolles (50102), du canton de Sartilly, et
  Saint-Pair-sur-Mer (50532), du canton de Granville, sous le nom de Jullouville ; rétablissement de
  Saint-Pair le 1er janvier 1978 et de Carolles le 1er janvier 2000 (mod 21). Les cantons ne changent pas
  (Wikipédia, article Jullouville : la commune à Granville, la commune associée de Saint-Michel-des-Loups
  à Sartilly).
- **Base** : l'atome entier `5135` est à Granville (5015) jusqu'au 23 septembre 1973, alors que sa cible ANR
  contient déjà les quatre communes depuis 1972 (4 075 ha) ; rien du 1973-09-23 au 1982-03-14 ; les fractions
  `5135#5015` (Granville) et `5135#5042` (Sartilly) seulement depuis le 1982-03-14. Saint-Pair (`33892`,
  Granville) garde une appartenance de 1973 à 1977 et Carolles (`6971`, Sartilly) de 1973 à 1999 alors que
  leur territoire est dans la cible de Jullouville : comptés deux fois. Les états ANR de `5135` basculent
  au 1977-01-01 et au 1999-01-01, un an avant le COG (1978-01-01, 2000-01-01).
- **À inscrire** : 1973-01-01 → 1982-03-14 : fractions `5135#5015` (Granville : Bouillon, plus Saint-Pair
  jusqu'en 1978) et `5135#5042` (Sartilly : Saint-Michel-des-Loups, plus Carolles jusqu'en 2000) ; fin des
  appartenances propres de Saint-Pair (1973-1978) et de Carolles (1973-2000) pendant l'association, ou
  cible de Jullouville réduite d'autant ; dates de bascule ANR à aligner sur le COG.
- **Déjà écrit** (9 novembre 2026) : lignes `50066-1973-anciennes` (1973-01-01 → 1999-01-01, Bouillon contre
  Saint-Michel-des-Loups et Carolles, 6 810 m) et `50066-1999-anciennes` (1999-01-01 → 2013-01-01, Bouillon
  contre Saint-Michel-des-Loups, 4 580 m), source `main`, ancres non datées : Granville (`5135#5015`)
  `POINT(366150 6862235)`, Sartilly (`5135#5042`) `POINT(368105 6860386)`. Fichiers :
  `cartes/sorties/decoupes/50066_jullouville/` (`passes.sh`, notes, WKT).

## Cherbourg-Octeville (50129)

### 174. Cherbourg de 1973 à 1982 sans canton, et la part d'Octeville sans canton en 2000

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5011/5049 de 1973 à 1982, `9198#5025` de 2000 à 2001, noms Nord-Ouest et Sud-Est de 1973 à 1999. Date différente de l'entrée, voir surprises.

- **Sources** : décret 73-664 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`,
  `cantons/communes_coupees_1973_1984.csv` l. 65-66) : Cherbourg-Nord-Ouest et Cherbourg-Sud-Est ; décret
  du 23 février 2000 portant fusion de Cherbourg et d'Octeville (JO du 27 février 2000, art. 5) : le canton
  d'Octeville devient Cherbourg-Octeville-Sud-Ouest, avec la partie de la commune correspondant à
  l'ancienne Octeville ; effet de la fusion au 28 février 2000 (`insee_mvt`).
- **Base** : l'atome `9198` est entier à 5011 (« Cherbourg ») jusqu'au 23 septembre 1973, puis sans canton
  jusqu'au 14 mars 1982 ; les fractions `9198#5011` (Nord-Ouest) et `9198#5049` (Sud-Est) seulement depuis
  le 1982-03-14. Octeville (`25437`) est à 5025 jusqu'au 2000-01-01 ; `9198#5025` (Sud-Ouest) seulement
  depuis le 2001-01-01 : la part d'Octeville n'a aucun canton en 2000. Noms : 5011 et 5049 n'ont pas
  d'`unit_version` avant 1999 (5011 s'affiche « Cherbourg », 5049 sans nom de 1982 à 1999). La cible ANR
  bascule au 2000-01-01, la fusion est du 28 février.
- **À inscrire** : `9198#5011` (Cherbourg-Nord-Ouest) et `9198#5049` (Cherbourg-Sud-Est) du 1973-09-23 au
  1982-03-14 ; `9198#5025` au canton 5025 dès le 2000-02-28 ; noms Cherbourg-Nord-Ouest / Cherbourg-Sud-Est
  pour 1973-1999.
- **Déjà écrit** (9 novembre 2026) : lignes `50129-1973-nose` (1973-09-23 → 2013-01-01) et
  `50129-2000-octeville` (2000-01-01 → 2013-01-01), ancres non datées : Nord-Ouest (`9198#5011`)
  `POINT(365300 6958700)`, Sud-Est (`9198#5049`) `POINT(366700 6958000)`, Sud-Ouest (`9198#5025`)
  `POINT(364240 6957173)`. Fichiers : `cartes/sorties/decoupes/50129_cherbourg-octeville/` (`passes.sh`, `trace_nose.py`,
  `route.py`, notes).

## Saint-Lô (50502)

### 175. Saint-Lô de 1973 à 1982 sans canton, et Saint-Lô-Est nommé « Saint-Lô » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : atome entier en 5035 de 1973 à 1982, nom Saint-Lô-Est de 1982 à 1999. Le nom Saint-Lô-Ouest pour 5052 n'est pas demandé et n'est pas posé.

- **Sources** : décret 82-31 du 15 janvier 1982 (JO du 16 janvier 1982, p. 285-286, `jorf_txt/JORF_19820116_13`) :
  Saint-Lô-Est et Saint-Lô-Ouest.
- **Base** : l'atome `32990` est entier à 5035 (« Saint-Lô ») jusqu'au 23 septembre 1973, puis sans canton
  jusqu'au 14 mars 1982, alors que le canton de Saint-Lô existe jusqu'au décret de 1982 ; les fractions
  `32990#5035` (Est) et `32990#5052` (Ouest) depuis le 1982-03-14. L'unité 5035 s'affiche « Saint-Lô » de 1982
  à 1999 au lieu de Saint-Lô-Est.
- **À inscrire** : `32990` entier à 5035 du 1973-09-23 au 1982-03-14 ; nom Saint-Lô-Est pour 5035 dès 1982.
- **Déjà écrit** (9 novembre 2026) : ligne `50502-1982-eo` (1982-03-14 → 2013-01-01), ancres non datées :
  Ouest (`32990#5052`) `POINT(399800 6897500)`, Est (`32990#5035`) `POINT(404000 6898000)`. Fichiers :
  `cartes/sorties/decoupes/50502_saint-lo/` (`passes.sh`, `trace_sl.py`, `route.py`, note).

## Saint-Ovin (50531)

### 176. Saint-Ovin : Saint-Osvin sans canton de 1941 à 1972, entier à Ducey en 1972-1973, aucune fraction avant 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : retrait de l'atome entier du 5013 (1972-1973) ; 33887 en 5001 de 1941 au 1973-01-01 ; fractions de 1973 à 1982. Le Mesnil-Ozenne : borné au 1973-01-01, retiré de 1973 à 1999 (2 lignes), reposé de 1984 à 1999, date alignée sur sa géométrie ANR et sur la ligne `50531-1984-anciennes`.

- **Sources** : `insee_mvt` : fusion-association du 1er janvier 1973 (mod 33) de Saint-Osvin (50531, canton
  d'Avranches), La Boulouze (50067) et Le Mesnil-Ozenne (50317), du canton de Ducey ; Le Mesnil-Ozenne rétabli
  le 1er janvier 1985 (mod 21). Cantons inchangés (Wikipédia, articles La Boulouze et Canton de Ducey).
- **Base** : l'atome `33887` est à Avranches (5001) jusqu'en 1941, puis **sans canton de 1941 à 1972** ; il est
  **entier à Ducey (5013)** du 1972-01-01 au 1973-09-23, alors que Saint-Osvin était à Avranches ; rien de 1973
  à 1982 ; les fractions `33887#5001` (Avranches) et `33887#5013` (Ducey) depuis le 1982-03-14. La Boulouze
  (`18220`) à Ducey jusqu'en 1972. Le Mesnil-Ozenne (`22265`) garde son appartenance à Ducey de 1973 à 1985
  alors que son territoire est dans la cible ANR de Saint-Ovin jusqu'en 1984 : compté deux fois. Les états
  ANR de `33887` basculent au 1972-01-01 et au 1984-01-01, un an avant le COG.
- **À inscrire** : `33887` à Avranches de 1941 à 1973 ; les fractions `33887#5001` (Saint-Osvin) et
  `33887#5013` (La Boulouze, plus Le Mesnil-Ozenne jusqu'en 1985) du 1973-01-01 au 1982-03-14 ; fin de
  l'appartenance propre du Mesnil-Ozenne pendant l'association.
- **Déjà écrit** (10 novembre 2026) : lignes `50531-1973-anciennes` (1973-01-01 → 1984-01-01, 4 887 m) et
  `50531-1984-anciennes` (1984-01-01 → 2013-01-01, 2 088 m), source `main`, ancres non datées : Avranches
  (`33887#5001`) `POINT(386980 6850243)`, Ducey (`33887#5013`) `POINT(389746 6850073)`. Fichiers :
  `cartes/sorties/decoupes/50531_saint-ovin/`.

## Vesly (50629)

### 177. Vesly de 1973 à 1982 sans canton, et aucune fraction avant 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Vesly et Gerville sont bornées au 1973-01-01, puis fractions 5020/5016 de 1973 à 1982.

- **Sources** : `insee_mvt` : fusion-association du 1er janvier 1973 (mod 33) de Gerville-la-Forêt (50201, canton
  de La Haye-du-Puits) à Vesly (50629, canton de Lessay) ; fusion simple au 1er janvier 2022 (mod 34). Cantons
  inchangés (Wikipédia, articles Vesly (Manche), Canton de La Haye-du-Puits, Canton de Lessay).
- **Base** : l'atome `39643` est à Lessay (5020) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1982-03-14** ;
  les fractions `39643#5016` (La Haye-du-Puits) et `39643#5020` (Lessay) depuis le 1982-03-14. Gerville-la-Forêt
  (`15405`) à La Haye-du-Puits (5016) jusqu'au 1973-09-23, alors que son territoire est dans la cible ANR de Vesly
  depuis le 1972-01-01 : compté deux fois en 1972-1973. L'état ANR de `39643` bascule au 1972-01-01, un an avant
  le COG.
- **À inscrire** : les fractions `39643#5020` (ancienne Vesly) et `39643#5016` (Gerville-la-Forêt) du 1973-01-01
  au 1982-03-14 ; fin de l'appartenance propre de `15405` au 1973-01-01.
- **Déjà écrit** (11 novembre 2026) : ligne `50629-1973-anciennes` (1973-01-01 → 2013-01-01, 2 354 m), source
  `main`, ancres non datées : Lessay (`39643#5020`) `POINT(372551 6913890)`, La Haye-du-Puits (`39643#5016`)
  `POINT(373370 6917257)`. Fichiers : `cartes/sorties/decoupes/50629_vesly/`.

## Châlons-en-Champagne (51108)

### 178. Châlons sans canton de 1973 à 1985, Saint-Memmie sans canton de 1982 à 1985, et Châlons-IV daté de 1982 dans la chronologie

- **Trié le 23 décembre 2026 — clos** : rien en base ; `cantons/chronologie_cantonale.csv` date encore Châlons-4 de 1982, au lieu du 31 janvier 1985.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5106/5135/5136 de 1973 à 1985, Saint-Memmie en 5135 de 1982 à 1985. Non fait : la date de Châlons-4 dans `cantons/chronologie_cantonale.csv`, qui est une correction de fichier et non de la base.

- **Sources** : décret 73-665 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`,
  `cantons/communes_coupees_1973_1984.csv`) : cantons Châlons-sur-Marne-I, II, III ; décret 85-147 du
  31 janvier 1985 (JO du 1er février 1985, p. 1381, `jorf_txt/JORF_19850201_27_col.txt`) : I et II remplacés
  par I, II et IV, III inchangé.
- **Base** : l'atome `7728` est à Châlons (5106) jusqu'au 1973-09-23, puis **sans canton jusqu'au
  1985-03-10** ; les fractions `7728#5106`, `#5135`, `#5136`, `#5143` n'existent qu'à partir du 1985-03-10.
  Saint-Memmie (`51506`) est à Châlons-II (5135) jusqu'au 1982-03-14, puis **sans canton jusqu'au
  1985-03-10**, puis à Châlons-IV (5143). La fraction `7728#5106` s'appelle « Châlons » jusqu'en 1999 (pas
  d'`unit_version` pour Châlons-I avant 1999).
- **Chronologie** : `cantons/chronologie_cantonale.csv` date du 1982-01-15 la création de Châlons-4
  (« division Châlons-1 et Châlons-2 ») ; le décret 82-32 de ce jour ne crée que Reims-IX. Châlons-IV vient
  du décret 85-147 (Wikipédia, Liste des cantons de la Marne, le dit aussi).
- **À inscrire** : les fractions `7728#5106` (I), `7728#5135` (II), `7728#5136` (III) du 1973-09-23 au
  1985-03-10 ; Saint-Memmie à Châlons-II du 1982-03-14 au 1985-03-10 ; la date de Châlons-4 dans la
  chronologie.
- **Déjà écrit** (11 novembre 2026) : lignes `51108-1973-I-II` et `51108-1973-III` (1973-09-23 → 1985-03-10,
  ancres datées), `51108-1985-III`, `51108-1985-I-II`, `51108-1985-I-IV` (1985-03-10 → 2013-01-01, ancres
  datées). Ancres, aux deux régimes : I `POINT(800000 6873500)`, II `POINT(800300 6875500)`, III
  `POINT(798700 6873500)` ; IV (1985) `POINT(800300 6872300)`. Fichiers : `cartes/sorties/decoupes/51108_chalons-en-champagne/`.

## Épernay (51230)

### 179. Épernay sans canton de 1973 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5111/5137 de 1973 à 1985.

- **Sources** : décret 73-665 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164`,
  `cantons/communes_coupees_1973_1984.csv`) : cantons Épernay-I (partie de la ville) et Épernay-II (reste
  de la ville, Chouilly, Damery, Fleury-la-Rivière, Mardeuil, Moussy, Pierry, Saint-Martin-d'Ablois,
  Vauciennes, Venteuil, Vinay). Aucun texte ne les modifie avant 2015.
- **Base** : l'atome `12717` est à Épernay (5111) jusqu'au 1973-09-23, puis **sans canton jusqu'au
  1985-03-10** ; les fractions `12717#5111` (I) et `12717#5137` (II) n'existent qu'à partir du 1985-03-10.
  La fraction `12717#5111` s'appelle « Épernay » jusqu'en 1999.
- **À inscrire** : les fractions `12717#5111` et `12717#5137` du 1973-09-23 au 1985-03-10.
- **Déjà écrit** (11 novembre 2026) : lignes `51230-1973-I-II` et `51230-1973-nord` (1973-09-23 →
  2013-01-01), ancres non datées : I `POINT(769600 6882500)`, II `POINT(770923 6881787)` et
  `POINT(771566 6883545)` (bande nord entre voie ferrée et Marne, et rive droite). Fichiers :
  `cartes/sorties/decoupes/51230_epernay/`.

## Vitry-le-François (51649)

### 180. Vitry-le-François sans canton de 1973 à 1985, et Vitry-Est nommé « Vitry-le-François » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5133 et 5134 posées du 1973-09-23 au 1985-03-10, plus les noms Est et Ouest de 1973 à 1999. Les communes rurales (15 et 9) sont déjà conformes au décret 73-665.

- **Sources** : décret 73-665 du 13 juillet 1973, art. 4 (JO du 17 juillet 1973, p. 7711-7712,
  `jorf_txt/JORF_19730717_164`, `cantons/communes_coupees_1973_1984.csv`) : cantons Vitry-le-François-Est
  (partie de la ville ; Ablancourt, Aulnay-l'Aître, Bignicourt-sur-Marne, Couvrot, Frignicourt,
  La Chaussée-sur-Marne, Lisse, Luxémont-et-Villotte, Marolles, Merlaut, Saint-Amand-sur-Fion,
  Saint-Lumier-en-Champagne, Saint-Quentin-les-Marais, Soulanges, Vitry-en-Perthois) et
  Vitry-le-François-Ouest (reste de la ville ; Blacy, Courdemanges, Drouilly, Glannes, Huiron,
  Loisy-sur-Marne, Maisons-en-Champagne, Pringy, Songy). Aucun texte ne les modifie avant 2015
  (le décret 85-147 ne touche que Châlons et Reims).
- **Base** : l'atome `40895` est à Vitry-le-François (5133) jusqu'au 1973-09-23, puis **sans canton
  jusqu'au 1985-03-10** ; les fractions `40895#5133` (Est) et `40895#5134` (Ouest) n'existent qu'à partir
  du 1985-03-10. L'unité 5133 porte le nom « Vitry-le-François » jusqu'au 1999-01-01, « Vitry-le-François-Est »
  ensuite : le nom de 1973 est Vitry-le-François-Est.
- **À inscrire** : les fractions `40895#5133` et `40895#5134` du 1973-09-23 au 1985-03-10 ; le nom
  « Vitry-le-François-Est » de l'unité 5133 dès le 1973-09-23.
- **Déjà écrit** (11 novembre 2026) : lignes `51649-1973-ilot` (fermée) et `51649-1973-sud`
  (1973-09-23 → 2013-01-01), ancres non datées : Est `POINT(816400 6847850)` (îlot nord-ouest) et
  `POINT(817300 6847400)` (bande sud), Ouest `POINT(816900 6848800)`. Fichiers :
  `cartes/sorties/decoupes/51649_vitry-le-francois/`.

## Chaumont (52121)

### 181. Chaumont sans canton de 1973 à 1982, et Chaumont-Nord nommé « Chaumont » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5207 et 5229 du 1973-09-23 au 1982-03-14, plus les noms Nord et Sud. Biesles et Foulain sont signalées plus bas.

- **Sources** : décret 73-816 du 16 août 1973, art. 2 (JO du 17 août 1973, `jorf_txt/JORF_19730817_190_col.txt`
  l. 1919-1943) : cantons Chaumont-Nord (partie nord de la ville ; Euffigneix, Jonchery, Brethenay, Condes,
  Riaucourt, Treix, Chamarandes-Choignes, Laville-aux-Bois, et les communes associées du Puits-des-Mèzes
  (Biesles) et de Luzy-sur-Marne (Foulain)) et Chaumont-Sud (reste de la ville ; Buxières-lès-Villiers,
  Villiers-le-Sec, Semoutiers-Montsaon, Verbiesles, Neuilly-sur-Suize, et les communes associées de Brottes
  (Chaumont) et de Crenay (Foulain)). Aucun texte ne les modifie avant 2015.
- **Base** : l'atome `8922` est à Chaumont (5207) jusqu'au 1973-09-23, puis **sans canton jusqu'au
  1982-03-14** ; les fractions `8922#5207` (Nord) et `8922#5229` (Sud) n'existent qu'à partir du 1982-03-14.
  L'unité 5207 s'appelle « Chaumont » jusqu'au 1999-01-01, « Chaumont-Nord » ensuite.
- **À inscrire** : les fractions `8922#5207` et `8922#5229` du 1973-09-23 au 1982-03-14 ; le nom
  « Chaumont-Nord » de l'unité 5207 dès le 1973-09-23. À vérifier en passant : Biesles (Le Puits-des-Mèzes
  à Chaumont-Nord) et Foulain (Luzy-sur-Marne à Chaumont-Nord, Crenay à Chaumont-Sud), communes coupées
  par leurs communes associées.
- **Déjà écrit** (11 novembre 2026) : ligne `52121-1973-nord-sud` (1973-09-23 → 2013-01-01), ancres non
  datées : Nord `POINT(859000 6782500)`, Sud `POINT(859000 6777000)`. Fichiers : `cartes/sorties/decoupes/52121_chaumont/`.

## Saint-Dizier (52448)

### 182. Saint-Dizier sans canton de 1973 à 1982 ; Est (1973-1982) absent ; Centre nommé « Saint-Dizier » jusqu'en 1999

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)** : unité `C52-Saint-Dizier-Est` créée (`181`), fraction et quatre communes de 1973 à 1982 ; ancre datée.

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Centre (5225) et Ouest (5231) posés de 1973 à 1982, plus les noms. **Non** pour Saint-Dizier-Est (1973-1982) : l'unité est à créer, et sa fraction de ville avec elle.

- **Sources** : décret 73-816 du 16 août 1973, art. 1er (JO du 17 août 1973, `jorf_txt/JORF_19730817_190_col.txt`,
  `cantons/communes_coupees_1973_1984.csv`) : Saint-Dizier-Centre (reste de la ville), Saint-Dizier-Est (partie de
  la ville ; Bettancourt-la-Ferrée, Chamouilley, Chancenay, Roches-sur-Marne), Saint-Dizier-Ouest (deux portions de
  la ville ; Éclaron, Hallignicourt, Humbécourt, Laneville-au-Pont, Moeslains, Perthes, Valcourt, Villiers-en-Lieu,
  chef-lieu Éclaron). Décret 82-33 du 15 janvier 1982 (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`
  l. 1541-1571) : Est divisé en Nord-Est (Bettancourt, Chancenay) et Sud-Est (Chamouilley, Roches-sur-Marne) ;
  Centre et Ouest inchangés.
- **Base** : l'atome `31223` est à Saint-Dizier (5225) jusqu'au 1973-09-23, puis **sans canton jusqu'au
  1982-03-14** ; les fractions `31223#5225` (Centre, nommée « Saint-Dizier » jusqu'en 1999), `#5230` (Nord-Est),
  `#5231` (Ouest), `#5232` (Sud-Est) n'existent qu'à partir du 1982-03-14. Le canton d'Est (1973-1982) n'existe pas
  en base, ni ses communes rurales sous ce nom.
- **À inscrire** : une unité Saint-Dizier-Est (1973-09-23 → 1982-03-14) avec Bettancourt-la-Ferrée, Chamouilley,
  Chancenay, Roches-sur-Marne et une fraction de la ville ; les fractions Centre (5225, nom « Saint-Dizier-Centre »)
  et Ouest (5231) dès le 1973-09-23 ; à vérifier : l'appartenance des communes rurales d'Ouest et d'Est avant 1982.
- **Déjà écrit** (11 novembre 2026) : régime 1982-2013, lignes `52448-1982-ouest-nord`, `-ouest-sud`, `-ne`, `-se`,
  `-ne-se`, ancres non datées Ouest `POINT(840500 6839500)` et `POINT(843500 6835500)`, Centre
  `POINT(843000 6839300)`, Nord-Est `POINT(845000 6840300)`, Sud-Est `POINT(846300 6836500)` ; régime 1973-1982,
  lignes `52448-1973-ouest-nord`, `-ouest-sud`, `-est`, écrites avec `--morceaux 4` sans ancre (à poser quand le
  régime sera inscrit : Ouest aux deux mêmes points, Centre `POINT(843000 6839300)`, Est `POINT(846300 6836500)`).
  Fichiers : `cartes/sorties/decoupes/52448_saint-dizier/` (`ETAT.md` résume les concordances).

## Château-Gontier (53062)

### 183. Château-Gontier sans canton de 1973 à 1992 ; Est et Ouest absents de 1985 à 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : ville entière à 5306 de 1973 à 1985, puis fractions 5306 et 5331 de 1985 à 1992. Ancre Ouest datée 1985-1989. Azé, Fromentières, Ménil et Saint-Fort sont déjà à 5331 dès 1985. Bazouges est à 5306 de 1973 à 1989 : rien à faire.

- **Sources** : décret 84-1233 du 24 décembre 1984, art. 2 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`
  l. 15070-15077) : Château-Gontier-Est (Azé, Fromentières, Ménil, Saint-Fort et « la portion de territoire de la
  commune de Château-Gontier située à l'est de la rivière la Mayenne et au sud du ruisseau le Guéret ») ; le canton de
  Château-Gontier devient Château-Gontier-Ouest. Bazouges, rattachée à Château-Gontier le 1er janvier 1990, n'est
  pas nommée : elle reste à l'Ouest.
- **Base** : l'atome `8652` est à Château-Gontier (5306) jusqu'au 1973-09-23, puis **sans canton jusqu'au
  1992-03-22** (19 ans, deux régimes : canton unique 1973-1985, Est / Ouest 1985-1992) ; les fractions `8652#5306`
  (Ouest, nommée « Château-Gontier » jusqu'en 1999) et `8652#5331` (Est) n'existent qu'à partir du 1992-03-22.
  Vérifier aussi Bazouges (53024) de 1973 à 1990.
- **À inscrire** : la ville entière à Château-Gontier (5306) du 1973-09-23 au 1985-03-10 ; les fractions 5306 et
  5331 du 1985-03-10 au 1992-03-22 ; Azé, Fromentières, Ménil, Saint-Fort à 5331 dès le 1985-03-10 (à vérifier).
- **Déjà écrit** (11 novembre 2026) : `53062-1985-est-ouest` (1985-03-10 → 1989-01-01, ancienne commune, `--morceaux 2`
  sans ancre ; ancres à poser : Est `POINT(423500 6754200)`, Ouest `POINT(422300 6754300)`) ; `53062-1989-est`
  (ligne fermée, 1989-01-01 → 2013-01-01), ancres non datées Est `POINT(423500 6754200)`, Ouest `POINT(420000 6755000)`.
  Écart à l'INSEE : 9,6 ha et 574 habitants de l'ancienne Bazouges comptés à Est par l'IRIS. Fichiers :
  `cartes/sorties/decoupes/53062_chateau-gontier/`.

## Laval (53130)

### 184. Laval : régimes de 1973, 1982 et 1985 absents de la base ; limite de 1872 lue et tracée (16 décembre 2026)

- **Trié le 23 décembre 2026 — clos** : complet depuis `179` ; limite de 1872 tracée le 16 décembre.
- **Écrit le 16 décembre 2026 (rien à inscrire)** : ligne `53130-1801-mayenne` (arrêté du 13 brumaire an X, la Mayenne,
  Est rive gauche) de 1801-11-04 à 1863-01-01, ancres datées 5317 `POINT(420555.19 6781564.2)`, 5318
  `POINT(418716.73 6781514.39)`. L'ANR passe de 1 056 à 3 416 ha en 1863 : de 1863 au 31 mai 1872 la ville n'est
  pas découpée (la Mayenne seule ne dit pas où vont les terres réunies). La loi de 1872 reste à lire.
  **Complété le même jour** : loi du 31 mai 1872 lue (Adrien, Gallica) = la Mayenne, Est rive gauche ; lignes
  `53130-1863-anciennes` (1863-01-01 → 1872-06-06 : Avesnières à l'Est, Grenoux à l'Ouest, d'après l'arrêté de l'an X
  et les contours ANR-COMMUNES 1863_1 / 1863_1B) et `53130-1872-mayenne` (1872-06-06 → 1973-09-23), ancres datées aux
  mêmes points. Rien à inscrire ; Avesnières et Grenoux n'ont pas d'atome avant 1863 (la base ne connaît Laval qu'à
  1 056 ha) : à voir si l'on veut ces deux communes rurales dans les cantons de Laval de 1801 à 1863.

- **Inscrit par `sql/179` (9 décembre 2026)** : Sud-Est = 5328 (règle du 13 octobre) ; Entrammes et L'Huisserie à 5328 de 1973 à 1985 ; Courbeveille, Montigné, Nuillé remises à leur canton de 73-666 ; ancres 1973-1985 et 1985 (5329, 5330) posées. Reste la limite de 1872.

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Sud-Ouest (5329) posé de 1973 à 1992, Est (5328) et Saint-Nicolas (5330) de 1982 à 1992, plus les noms et 4 ancres datées. **Non** pour le Sud-Est de 1973 (unité à créer). **Non** aussi pour les communes rurales des cantons de Laval (voir plus bas) : il faut relire les trois décrets.

- **Sources** : loi du 31 mai 1872 (Bulletin des lois 1872, 1er semestre, p. 561, Gallica `bpt6k2100612/f581`,
  bloqué à `curl`) : limite Laval-Est / Laval-Ouest redéfinie — **texte à lire** ; décret 73-666 du 13 juillet 1973
  (JO du 17 juillet 1973) : Laval-Nord-Est, Nord-Ouest, Sud-Est, Sud-Ouest ; décret 82-34 du 15 janvier 1982
  (JO du 16 janvier 1982) : Sud-Est divisé en Laval-Est et Laval-Saint-Nicolas ; décret 84-1233 du 24 décembre 1984
  (JO du 30 décembre 1984) : création de Saint-Berthevin, nouvelles limites de Laval-Est, Nord-Ouest, Sud-Ouest.
- **Base** : `18964#5317` « Laval-Est » et `18964#5318` « Laval-Ouest » de 1815 au 1992-03-22 ; les fractions
  5317 Nord-Est, 5318 Nord-Ouest, 5328 Est, 5329 Sud-Ouest, 5330 Saint-Nicolas seulement à partir du 1992-03-22.
- **À inscrire** : 1973-09-23 → 1982-03-14 : quatre fractions (5317 Nord-Est, 5318 Nord-Ouest, Sud-Est, 5329 Sud-Ouest) ;
  1982-03-14 → 1985-03-10 : cinq (5317, 5318, 5328 Est, 5329, 5330 Saint-Nicolas) ; 1985-03-10 → 1992-03-22 : les cinq
  de 1992 ; le Sud-Est de 1973 n'a pas de code. Communes rurales des cantons à vérifier sur les trois décrets.
- **Déjà écrit** (11 novembre 2026) : passes `53130-1973-*` (3 lignes, `--morceaux 4`, ancres datées NE `POINT(420600 6782300)`,
  NO `POINT(417500 6782000)`), `53130-1982-*` (4 lignes, `--morceaux 5`), `53130-1985-*` (6 lignes, ancres datées
  1985-2013 : 5317 `POINT(420600 6782300)`, 5318 `POINT(417500 6782000)`, 5328 `POINT(420000 6780500)`,
  5329 `POINT(417500 6779000)`, 5330 `POINT(421800 6779200)`). Points pour les régimes absents : Sud-Est 1973
  `POINT(420000 6780500)`, Sud-Ouest `POINT(417500 6779000)`, Saint-Nicolas 1982 `POINT(421800 6779200)`.
  Fichiers : `cartes/sorties/decoupes/53130_laval/`.

## Vandœuvre-lès-Nancy (54547)

### 185. Vandœuvre-lès-Nancy sans canton de 1941 à 1998

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)** : unité `C54-Vandoeuvre-les-Nancy` créée, commune entière 1973-1998, Villers-lès-Nancy 1973-1982 (décret du 2 août 1973, JO du 4 août, l. 3000).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à Nancy-Ouest (5421) du 1941-01-01 au 1973-09-23, faute de texte contraire. **Non** pour 1973-1998 : il n'existe aucune unité « canton de Vandœuvre-lès-Nancy » en base (unité à créer).

- **Sources** : décret du 2 août 1973 (création du canton de Vandœuvre-lès-Nancy, `cantons/chronologie_cantonale.csv`) ;
  décret du 21 février 1997 (JO du 23 février 1997, `jorf_txt/JORF_19970223_46_col.txt` l. 1389-1413) : canton divisé en
  Vandœuvre-lès-Nancy-Est et -Ouest.
- **Base** : l'atome `38822` est à Nancy-Ouest jusqu'au **1941-01-01**, puis sans canton jusqu'au 1998-03-15 ; fractions
  `38822#5436` (Est) et `#5444` (Ouest) à partir du 1998-03-15.
- **À inscrire** : la commune à Nancy-Ouest de 1941 à 1973 (à vérifier), au canton de Vandœuvre-lès-Nancy du 1973 au
  1998-03-15 (unité à créer ou à retrouver ; la commune entière, sans fraction).
- **Déjà écrit** (11 novembre 2026) : ligne `54547-1998-est-ouest` (1998-03-15 → 2013-01-01), ancres non datées Est
  `POINT(934800 6844800)`, Ouest `POINT(931500 6843800)`. Fichiers : `cartes/sorties/decoupes/54547_vandoeuvre-les-nancy/`.

## Bar-le-Duc (55029)

### 186. Bar-le-Duc sans canton de 1973 à 1998, Nord nommé « Bar-le-Duc » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 5502 et 5529 du 1973-09-23 au 1998-03-15, plus les noms Nord et Sud.

- **Sources** : décret 73-728 du 23 juillet 1973 (JO du 25 juillet 1973, `jorf_txt/JORF_19730725_171`) : Bar-le-Duc-Nord
  (Longeville-en-Barrois, Fains-Véel, ville au nord de l'axe de l'Ornain) et Bar-le-Duc-Sud (Savonnières-devant-Bar,
  Combles-en-Barrois, Trémont-sur-Saulx, Robert-Espagne, reste de la ville).
- **Base** : l'atome `2763` est à Bar-le-Duc (5502) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1998-03-15** ;
  fractions `2763#5502` (Nord, « Bar-le-Duc » jusqu'en 1999) et `#5529` (Sud) à partir du 1998-03-15.
- **À inscrire** : les deux fractions du 1973-09-23 au 1998-03-15 ; le nom « Bar-le-Duc-Nord » de 5502 dès 1973.
- **Déjà écrit** (11 novembre 2026) : ligne `55029-1973-ornain` (1973-09-23 → 2013-01-01), ancres non datées 5502 = nord,
  5529 = sud. Fichiers : `cartes/sorties/decoupes/55029_bar-le-duc/`.

## Verdun (55545)

### 187. Verdun sans canton de 1973 à 1998 ; Est nommé « Verdun-sur-Meuse » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions Est et Ouest posées de 1973 à 1998, Centre de 1982 à 1998, plus les noms. Belleray, Dugny-sur-Meuse et Sivry-la-Perche passent de 5526 à Verdun-Ouest (5530) pour 1973-1982, comme le veut le décret 73-728 art. 2.

- **Sources** : décret 73-728 du 23 juillet 1973 (JO du 25 juillet 1973) : Verdun-Est / Verdun-Ouest par l'axe de la Meuse ;
  décret du 26 janvier 1982 (JO du 28 janvier 1982, `jorf_txt/JORF_19820128_23_col.txt` l. 219-262) : Verdun-Ouest,
  Verdun-Centre (Dugny, Belleray), Verdun-Est.
- **Base** : l'atome `39383` est à Verdun-sur-Meuse (5526) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1998-03-15** ;
  fractions `39383#5526` (Est, « Verdun-sur-Meuse » jusqu'en 1999), `#5530` (Ouest), `#5531` (Centre) à partir du 1998-03-15.
- **À inscrire** : 1973-09-23 → 1982-03-14 : Est (5526) et Ouest (5530) ; 1982-03-14 → 1998-03-15 : les trois fractions.
- **Déjà écrit** (11 novembre 2026) : `55545-1973-meuse` (`--morceaux 2`, sans ancre ; à poser : Est `POINT(876500 6897000)`,
  Ouest `POINT(871433 6896325)`) ; `55545-1982-ouest-centre`, `-ouest-est`, `-centre-est` (1982-03-14 → 2013-01-01), ancres non
  datées Ouest `POINT(871433 6896325)`, Centre `POINT(873500 6896500)`, Est `POINT(876500 6897000)`.
  Fichiers : `cartes/sorties/decoupes/55545_verdun/`.

## Lorient (56121)

### 188. Lorient : régime de 1982 inscrit seulement en 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Lorient-Sud (5641) posé de 1982 à 1985, avec son ancre, plus les noms Centre, Nord, Sud et Ploemeur. Ploemeur et Larmor-Plage passent de 5618 au canton de Ploemeur (5642) pour 1982-1985 (décret 82-62 art. 1er).

- **Sources** : décret 82-62 du 20 janvier 1982 (JO du 22 janvier 1982, `jorf_txt/JORF_19820122_18`) : Lorient-1 et Lorient-2
  remplacés par Lorient-Centre, Lorient-Nord, Lorient-Sud et Ploemeur.
- **Base** : `20024#5617` « Lorient-1 » et `#5618` « Lorient-2 » jusqu'en 1999 (noms Centre et Nord ensuite) ; `#5641` Lorient-Sud
  à partir du **1985-03-10** seulement.
- **À inscrire** : Lorient-Sud (5641) dès le 1982-03-14 ; les noms Lorient-Centre (5617) et Lorient-Nord (5618) dès le 1982-03-14 ;
  la commune de Ploemeur au canton de Ploemeur dès 1982 (à vérifier).
- **Déjà écrit** (11 novembre 2026) : `56121-1982-*` (1982-03-14 → 1985-03-10, `--morceaux 3`, Sud sans ancre) et `56121-1985-*`
  (1985-03-10 → 2013-01-01), mêmes lignes, ancres datées 5617 `POINT(223600 6757300)`, 5618 `POINT(222500 6759600)`,
  5641 `POINT(222059 6757265)`. Régime 1815-1982 non tracé (texte de l'an X non lu). Fichiers : `cartes/sorties/decoupes/56121_lorient/`.

## Vannes (56260)

### 189. Vannes : Vannes-Centre inscrit en 1985 au lieu de 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Vannes-Centre (5639) posé de 1982 à 1985, avec son nom et son ancre (point vérifié dans le bon morceau de 1983).

- **Sources** : décret 82-62 du 20 janvier 1982, art. 3 (JO du 22 janvier 1982, p. 341) : Vannes-Est et Vannes-Ouest remplacés par
  Vannes-Centre, Vannes-Est, Vannes-Ouest.
- **Base** : `38837#5637` (Est) et `#5638` (Ouest) continues ; `#5639` (Centre) à partir du **1985-03-10** seulement.
- **À inscrire** : Vannes-Centre (5639) dès le 1982-03-14.
- **Déjà écrit** (11 novembre 2026) : `56260-1982-ouest`, `-est` (1982-03-14 → 1985-03-10, `--morceaux 3`, Centre sans ancre) et
  `56260-1985-ouest`, `-est` (1985-03-10 → 2013-01-01), ancres datées Est `POINT(270841 6744853)`, Ouest `POINT(266155 6743750)`,
  Centre `POINT(267300 6744600)`. Régime 1815-1982 non tracé. Fichiers : `cartes/sorties/decoupes/56260_vannes/`.

## Thionville (57672)

### 190. Thionville sans canton de 1973 à 1992 ; Ouest nommé « Thionville » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : ville entière à 5732 de 1973 à 1985, puis fractions de 1985 à 1992, plus les noms Ouest et Est. Le canton se réduit à la ville depuis 1973.

- **Sources** : décret 84-1235 du 24 décembre 1984, art. 4 (JO du 30 décembre 1984) : Thionville-Est (portion à l'est de la ligne
  rue des Horticulteurs … route de Manom) ; le canton de Thionville devient Thionville-Ouest.
- **Base** : l'atome `37479` est à Thionville (5732) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1992-03-22** ; fractions
  `37479#5732` (Ouest, « Thionville » jusqu'en 1999) et `#5752` (Est) à partir du 1992-03-22.
- **À inscrire** : la commune au canton de Thionville de 1973 à 1985 ; les deux fractions du 1985-03-10 au 1992-03-22.
- **Déjà écrit** (11 novembre 2026) : ligne `57672-1985-est-ouest` (1985-03-10 → 2013-01-01), ancres non datées Est
  `POINT(929409 6921068)`, Ouest `POINT(925167 6924516)` et `POINT(931971 6927002)` (exclave nord-est, mise à l'Ouest d'après
  les populations légales). Fichiers : `cartes/sorties/decoupes/57672_thionville/`.

## Cosne-Cours-sur-Loire (58086)

### 191. Cosne sans canton de 1973 à 1985 ; Sud nommé « Cosne » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 5807 de 1973 à 1985, plus les noms Sud et Nord de 1985 à 1999. **Une pose hors entrée** : Cosne à 5807 du 1941-01-01 au 1972-01-01 (même trou, Cosne seule d'après l'ANR). Fusion Cosne + Cours au 1973-01-01 d'après `insee_mvt`.

- **Sources** : décret du 23 janvier 1985 (JO du 24 janvier 1985, p. 979-980, `jorf_txt/JORF_19850124_20_col.txt`) :
  Cosne-Cours-sur-Loire-Nord (Annay, La Celle-sur-Loire, Myennes, Neuvy-sur-Loire et la ville au nord de la ligne) ; le canton de
  Cosne devient Cosne-Cours-sur-Loire-Sud.
- **Base** : l'atome `10418` est à Cosne (5807) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1985-03-10** ; fractions `#5807`
  (Sud, « Cosne » jusqu'en 1999) et `#5831` (Nord) à partir du 1985-03-10.
- **À inscrire** : la commune entière au canton de Cosne (5807) du 1973-09-23 au 1985-03-10 (à vérifier : fusion Cosne + Cours ?).
- **Déjà écrit** (11 novembre 2026) : ligne `58086-1985-nord-sud` (1985-03-10 → 2013-01-01), ancres non datées 5831 = nord,
  5807 = sud. Fichiers : `cartes/sorties/decoupes/58086_cosne-cours-sur-loire/`.

## Nevers (58194)

### 192. Nevers sans canton de 1973 à 1985 ; Centre nommé « Nevers » jusqu'en 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : quatre fractions posées de 1973 à 1985, plus les noms (dont « Nevers-Rural » de 1973 à 1985). Huit changements d'unité : Coulanges passe de 5816 à Nevers-Nord (5828), et les 7 communes de Nevers-Rural passent de 5832 (Imphy, qui ne naît qu'en 1985) à 5829.

- **Sources** : décret 73-817 du 16 août 1973 (JO du 17 août 1973) : Nevers-Centre, Nevers-Nord, Nevers-Rural, Nevers-Sud ; décret
  du 23 janvier 1985 (JO du 24 janvier 1985) : création d'Imphy, Nevers-Rural renommé Nevers-Est.
- **Base** : l'atome `24962` est à Nevers (5816) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1985-03-10** ; fractions `#5816`
  (Centre, « Nevers » jusqu'en 1999), `#5828` (Nord), `#5829` (Est), `#5830` (Sud) à partir du 1985-03-10.
- **À inscrire** : les quatre fractions dès le 1973-09-23 (5829 sous le nom « Nevers-Rural » jusqu'en 1985) et leurs communes
  rurales.
- **Déjà écrit** (11 novembre 2026) : lignes `58194-1973-centre-nord`, `-centre-sud`, `-centre-est`, `-nord-sud` (1973-09-23 →
  2013-01-01), ancres non datées. Fichiers : `cartes/sorties/decoupes/58194_nevers/`.

## Villeneuve-d'Ascq (59009)

### 193. Villeneuve-d'Ascq sans canton de 1982 à 1994

- **Trié le 23 décembre 2026 — clos** : unité `C59-Villeneuve-d-Ascq` de 1982 à 1994.
- **Non inscrit par `144` (15 novembre 2026)** : aucune unité « canton de Villeneuve-d'Ascq » (1982-1992/1994) en base : unité à créer.

- **Sources** : création du canton de Villeneuve-d'Ascq (division de Lannoy, 4 février 1982, `cantons/chronologie_cantonale.csv`) ;
  décret de février 1991 (JO du 28 février 1991, `jorf_txt/JORF_19910228_51_col.txt`) : Villeneuve-d'Ascq-Nord et -Sud ; limites
  retouchées avec Lille-Est en 1997 (JO du 28 février 1997).
- **Base** : l'atome `696` est à Lille-Est jusqu'au 1982-03-14, puis **sans canton jusqu'au 1994-03-20** ; fractions `#5976` (Nord) et
  `#5979` (Sud) à partir du 1994-03-20.
- **À inscrire** : la commune entière au canton de Villeneuve-d'Ascq du 1982-03-14 jusqu'à la mise en œuvre du décret de 1991
  (1992 ou 1994, à vérifier), puis les deux fractions.
- **Déjà écrit** (11 novembre 2026) : ligne `59009-1994-nord-sud` (1994-03-20 → 2013-01-01), ancres non datées nord / sud.
  Fichiers : `cartes/sorties/decoupes/59009_villeneuve-d-ascq/`.

## Cambrai (59122)

### 194. Cambrai : l'atome entier aussi à Cambrai-Ouest de 1968 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : retrait de l'atome entier `6666` à 5914 (2 lignes, 1968-1982), qui double les fractions. Morenchies (atome 23965) est à 5914 jusqu'au 1971-01-01, date de sa réunion. La question de la source de la limite (Wikipédia seulement) reste ouverte, mais elle ne bloque pas.

- **Base** : en plus des fractions `6666#5913` (Est) et `#5914` (Ouest), continues de 1815 à 2013, l'atome `6666` (commune entière) a
  une appartenance à Cambrai-Ouest (5914) de 1968 à 1982 ; à vérifier (Morenchies, rattachée le 1er février 1971 ?).
- **Source de la limite** : Wikipédia seulement (articles des cantons, sans référence) ; texte primaire à trouver.
- **Déjà écrit** (11 novembre 2026) : ligne `59122-1815-est-ouest` (1815-01-01 → 2013-01-01), ancres non datées Est `POINT(717033 7006743)`,
  Ouest `POINT(717419 7008876)`. Fichiers : `cartes/sorties/decoupes/59122_cambrai/`.

## Seclin (59560)

### 195. Seclin sans canton de 1982 à 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière de 1982 à 1992, puis fractions du 1992-03-22 au 1994-03-20, plus les noms. Le décret 91-216 « prendra effet pour le prochain renouvellement » (1992), et les communes de Seclin-Nord sont déjà à 5978 dès le 1992-03-22.

- **Sources** : décret 91-216 du 27 février 1991, art. 2 (JO du 28 février 1991) : Seclin-Nord ; Seclin devient Seclin-Sud.
- **Base** : l'atome `35807` est à Seclin (5957) jusqu'au 1982-03-14, puis **sans canton jusqu'au 1994-03-20** ; fractions `#5957` (Sud,
  « Seclin » jusqu'en 1999) et `#5978` (Nord) à partir du 1994-03-20.
- **À inscrire** : la commune entière à Seclin de 1982 à la mise en œuvre du décret de 1991.
- **Déjà écrit** (11 novembre 2026) : ligne `59560-1994-nord-sud`, ancres nord / sud. Fichiers : `cartes/sorties/decoupes/59560_seclin/`.

## Compiègne (60159)

### 196. Compiègne sans canton de 1973 à 1998

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)** : Sud = 6037 (règle du 13 octobre) ; ses neuf communes (73-668) de 1973 à 1982.

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Nord (6009) posé de 1973 à 1998, Sud-Est et Sud-Ouest de 1982 à 1998, plus les noms. **Non** pour Compiègne-Sud de 1973 à 1982 (unité à créer). Ses communes rurales sont restées à 6009 de 1973 à 1982.

- **Sources** : décret 73-668 du 13 juillet 1973 (Nord / Sud) ; décret 82-63 du 20 janvier 1982 (Sud divisé en Sud-Est et Sud-Ouest).
- **Base** : l'atome `10039` est à Compiègne (6009) jusqu'au 1973-09-23, puis **sans canton jusqu'au 1998-03-15** ; fractions `#6009`
  (Nord, « Compiègne » jusqu'en 1999), `#6037` (Sud-Est), `#6041` (Sud-Ouest) à partir du 1998-03-15.
- **À inscrire** : 1973-1982 Nord (6009) et Sud (code à créer) ; 1982-1998 les trois fractions.
- **Déjà écrit** (11 novembre 2026) : `60159-1973-nord-sud` (`--morceaux 2`), `60159-1982-nord` et `60159-1982-se-so` (1982-2013), ancres
  non datées. Fichiers : `cartes/sorties/decoupes/60159_compiegne/`.

## Alençon (61001)

### 197. Alençon-Est absent de 1941 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fraction `397#6101` du 1941-01-01 au 1982-03-14. Les ancres datées 1815-1982 existent déjà.

- **Sources** : décret 82-64 du 20 janvier 1982 (JO du 22 janvier 1982, p. 341-342) : Alençon-Ouest renommé Alençon-I ; Alençon-Est divisé
  en Alençon-II et Alençon-III.
- **Base** : `397#6102` (Ouest) continue ; `397#6101` (Est) a une appartenance de 1870 à 1941 puis seulement à partir du 1982-03-14 :
  **rien de 1941 à 1982**.
- **À inscrire** : la fraction Est (6101) du 1941-01-01 au 1982-03-14.
- **Déjà écrit** (11 novembre 2026) : `61001-1815-est-ouest` (1815-1982), `61001-1982-i-ii` et `-ii-iii` (1982-2013), ancres datées.
  Fichiers : `cartes/sorties/decoupes/61001_alencon/`.

## Argentan (61006)

### 198. Argentan sans canton de 1941 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 6103 du 1941-01-01 au 1982-03-14.

- **Sources** : décret 82-64 du 20 janvier 1982, art. 3 (JO du 22 janvier 1982) : Argentan-Est et Argentan-Ouest.
- **Base** : l'atome `1192` est à Argentan (6103) jusqu'au 1941-01-01, puis **sans canton jusqu'au 1982-03-14** ; fractions `#6103` (Est,
  « Argentan » jusqu'en 1999) et `#6139` (Ouest) à partir du 1982-03-14.
- **À inscrire** : la commune entière au canton d'Argentan du 1941 au 1982.
- **Déjà écrit** (11 novembre 2026) : ligne `61006-1982-est-ouest`, ancres non datées. Fichiers : `cartes/sorties/decoupes/61006_argentan/`.

## Flers (61169)

### 199. Flers sans canton de 1941 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 6115 du 1941-01-01 au 1982-03-14.

- **Sources** : décret 82-64 du 20 janvier 1982, art. 5 (JO du 22 janvier 1982) : Flers-Nord et Flers-Sud.
- **Base** : l'atome `13986` est à Flers (6115) jusqu'au 1941-01-01, puis **sans canton jusqu'au 1982-03-14** ; fractions `#6115`
  (Nord, « Flers » jusqu'en 1999) et `#6140` (Sud) à partir du 1982-03-14.
- **À inscrire** : la commune entière au canton de Flers du 1941 au 1982.
- **Déjà écrit** (11 novembre 2026) : ligne `61169-1982-nord-sud`, ancres non datées. Fichiers : `cartes/sorties/decoupes/61169_flers/`.

## L'Aigle (61214)

### 200. L'Aigle sans canton de 1941 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 6118 du 1941-01-01 au 1982-03-14.

- **Sources** : décret 82-64 du 20 janvier 1982, art. 4 (JO du 22 janvier 1982) : L'Aigle-Est et L'Aigle-Ouest.
- **Base** : l'atome `18354` est à Laigle (6118) jusqu'au 1941-01-01, puis **sans canton jusqu'au 1982-03-14** ; fractions `#6118`
  (Est, « Laigle » jusqu'en 1999) et `#6137` (Ouest) à partir du 1982-03-14.
- **À inscrire** : la commune entière au canton de L'Aigle du 1941 au 1982.
- **Déjà écrit** (11 novembre 2026) : ligne `61214-1982-est-ouest`, ancres non datées. Fichiers : `cartes/sorties/decoupes/61214_l-aigle/`.

## Arras (62041)

### 201. Arras-Ouest dès 1982, pas 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Arras-Ouest (6258) posé de 1982 à 1992, avec son nom et son ancre (ce qui règle l'AIRE PERDUE de 1982). La question de la limite Nord / Sud avant 1982 reste ouverte, mais elle est hors de ce qu'il faut inscrire.

- **Sources** : décret 82-35 du 15 janvier 1982, art. 1er (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`) : Arras-Sud
  divisé en Arras-Ouest et Arras-Sud ; Wikipédia (Canton d'Arras-Ouest) : créé en 1982, Léon Fatous élu en 1982.
- **Base** : fraction `1348#6258` (Arras-Ouest) seulement à partir du **1992-03-22** ; de 1982 à 1992, Arras n'a que Nord (`#6203`) et
  Sud (`#6204`).
- **À inscrire** : Arras-Ouest (6258) à partir du 1982-03-14, avec l'ancre déjà prête.
- **Déjà écrit** (11 novembre 2026) : lignes `62041-1982-voie-ferree`, `62041-1982-ouest-nord` (1982-1992, morceau ouest sans ancre,
  AIRE PERDUE à la recette) et `62041-1992-*` (1992-2013). Ancre Ouest à reposer pour 1982 : `1348#6258=POINT(682182 7021844)`.
- **Question** : avant 1982, aucun texte pour la limite Nord / Sud. Arras-Nord n'étant pas modifié en 1982, la limite de 1981 est
  celle du Nord avec Ouest + Sud (voie ferrée à l'est de la place Foch, puis rue Gambetta … rue Méaulens) ; reste à dater depuis quand.
  Fichiers : `cartes/sorties/decoupes/62041_arras/`.
- **13 décembre 2026 : tracé de 1801 à 1982** (`62041-1801-nord-sud`) : l'arrêté du 9 brumaire an X
  (Rondonneau, t. 8, p. 577) fait passer la limite « par les rues de Paris, de le Pelletier, la place de
  la Révolution, les rues des Jongleurs, de Pythagore, de la Julienne, de Lille » ; la rue des Jongleurs
  est aussi dans le décret de 1982. Ligne de 1981 reprise depuis 1801 : Nord 114,5 ha, Sud 1 078,1 ha.
  Concordances des noms révolutionnaires non vérifiées (dictionnaire des rues d'Arras à trouver) ;
  la voie ferrée (1846) prolonge la limite hors des murs sans texte avant 1846. Rien à inscrire.

## Béthune (62119)

### 202. Béthune sans canton de 1973 à 1992 ; Verquigneul et Beuvry associées

- **Trié le 23 décembre 2026 — reste, à trancher par Adrien** : Beuvry, associée de 1993 à 1997.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : fractions Nord et Sud posées de 1973 à 1992, plus les noms. 8 communes passent de 6212 à Béthune-Sud (6253) pour 1973-1992, conformément au décret 73-818 art. 1er, Verquigneul comprise. Verquigneul passe aussi à Béthune-Est (6270) de 1992 à 2009 (3 lignes), comme l'entrée le demande « d'après les textes » ; la base l'y met déjà dès 2009. **Non** pour Beuvry et la cible 1993-1997 : arbitrage d'Adrien.

- **Sources** : décret 73-818 du 16 août 1973, art. 1er (JO du 17 août 1973, `jorf_txt/JORF_19730817_190_col.txt`) : Béthune-Nord
  et Béthune-Sud (Verquigneul au Sud) ; décret 91-216 du 25 février 1991, art. 10 (JO du 28 février 1991,
  `jorf_txt/JORF_19910228_51_col.txt`) : Béthune-Est, -Nord, -Sud.
- **Base** :
  - l'atome `4023` n'a **aucun canton du 1973-09-23 au 1992-03-22** ; fractions `#6212` (Nord, « Béthune » jusqu'en 1999),
    `#6253` (Sud) et `#6270` (Est) à partir du 1992-03-22 ;
  - Verquigneul (atome `39532`, associée à Béthune de 1990 à 2008) est au canton 6212 de 1973 à 1992 alors que le décret 73-818
    la met à Béthune-Sud, puis à Béthune-Nord de 1992 à 2008 alors qu'elle est à l'est de la ligne de 1991 (morceau Est) ;
  - Beuvry (atome `4099`, associée de 1994 à 1997) reste à Nœux-les-Mines, mais la cible ANR de Béthune l'englobe
    (`atom_geom_anr` 1993-1997 : 2 999 ha) : le morceau Est la couvre.
- **À inscrire** : Béthune-Nord (`#6212`) et Béthune-Sud (`#6253`) de 1973-09-23 à 1992-03-22 ; Verquigneul à vérifier (Sud
  1973-1992, Est 1992-2008 d'après les textes) ; décider si la cible 1993-1997 doit englober Beuvry.
- **Déjà écrit** (12 novembre 2026) : `62119-1973-nord-sud` (sans ancre ; Nord = morceau nord, ancre à poser
  `4023#6212=POINT(674141 7048627)`, Sud `4023#6253=POINT(673784 7046952)`), `62119-1992-voie-ferree-verquin`,
  `62119-1992-est-nord` (ancres non datées). Fichiers : `cartes/sorties/decoupes/62119_bethune/`.

## Bruay-la-Buissière (62178)

### 203. Bruay sans canton de 1973 à 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 6247 de 1973 à 1992. Labuissière (atome 6250) est aussi à 6247 de 1973 à 1987, donc pas de coupe entre 1987 et 1992.

- **Sources** : décret 91-216 du 25 février 1991, art. 4 (JO du 28 février 1991, `jorf_txt/JORF_19910228_51_col.txt`) : les cantons
  de Bruay-la-Buissière et de Houdain sont remplacés par Divion, Bruay-la-Buissière (nord de la ville) et Houdain (sud de la ville).
- **Base** : l'atome `6106` est au canton 6247 jusqu'au 1973-09-23, puis **sans canton jusqu'au 1992-03-22** ; fractions `#6247`
  (Bruay-la-Buissière) et `#6228` (Houdain) à partir du 1992-03-22. Labuissière, fusionnée en 1987, n'est pas distinguée.
- **À inscrire** : la commune au canton de Bruay(-en-Artois, puis -la-Buissière) de 1973 à 1992 ; vérifier le canton de Labuissière
  avant 1987 (si elle était à Houdain, la ville est coupée de 1987 à 1992 par l'ancienne limite communale).
- **Déjà écrit** (12 novembre 2026) : ligne `62178-1992-bruay-houdain`, ancres non datées. Fichiers : `cartes/sorties/decoupes/62178_bruay-la-buissiere/`.

## Calais (62193)

### 204. Calais : cantons de 1973 et de 1985 absents de la base

- **Trié le 23 décembre 2026 — clos** : cantons et lignes sans trou dès 1941.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Calais-Est (6254) posé de 1973 à 1992, Sud-Est (6266) de 1985 à 1992, avec 2 ancres datées 1985-1992, plus les noms (6216 = Calais-Centre dès 1973). Marck passe de 6216 à 6254 pour 1973-1985 (décret 73-818 art. 2). **Non** pour les lignes du régime 1973-1985 et la limite d'avant 1973 : la question de l'entrée reste ouverte.

- **Sources** : décret 73-818 du 16 août 1973, art. 2 (JO du 17 août 1973) : Calais-Sud-Est divisé en Calais-Est et
  Calais-Centre ; décret 84-1236 du 24 décembre 1984, art. 7 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`) :
  Calais-Est, Calais-Sud-Est, Calais-Centre, Calais-Nord-Ouest « en remplacement » des trois cantons de 1973.
- **Base** : de 1973 à 1992, seulement `34088#6215` (Nord-Ouest) et `34088#6216` (« Calais-Sud-Est ») ; `#6254` (Est) et `#6266`
  (Sud-Est) seulement à partir du 1992-03-22 ; `#6216` nommé Calais-Centre en 1999.
- **À inscrire** : 1973-1985 : Nord-Ouest, Est, Centre (l'unité 6216 vaut Centre) ; 1985-1992 : les quatre cantons du décret
  84-1236, avec les ancres déjà prêtes : Est `34088#6254=POINT(621696 7096954)`, Sud-Est `34088#6266=POINT(622416 7094226)`.
- **Déjà écrit** (12 novembre 2026) : lignes `62193-1985-*` (1985-1992, morceaux Est et Sud-Est sans ancre, AIRE PERDUE à la
  recette) et `62193-1992-*` (1992-2013). La limite Nord-Ouest / Sud-Est de 1887, puis
  Nord-Ouest / Centre de 1973, est tracée depuis le 22 décembre 2026 sur la loi du 19 mars 1887. Fichiers : `cartes/sorties/decoupes/62193_calais/`.

## Hénin-Beaumont (62427)

### 205. Hénin-Beaumont sans canton de 1973 à 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : commune entière à 6248 de 1973 à 1992, et Montigny-en-Gohelle (atome 23546, sans canton de 1955 à 1992) au même canton de 1973 à 1992 (décret 73-818 art. 4). La ville n'était pas coupée avant 1991.

- **Sources** : décret 91-216 du 25 février 1991, art. 2 (JO du 28 février 1991, `jorf_txt/JORF_19910228_51_col.txt`) : les
  cantons d'Hénin-Beaumont et de Leforest remplacés par Hénin-Beaumont, Leforest et Montigny-en-Gohelle.
- **Base** : l'atome `16935` est au canton 6248 jusqu'au 1973-09-23, puis **sans canton jusqu'au 1992-03-22** ; fractions `#6248`
  (Hénin-Beaumont) et `#6274` (Montigny-en-Gohelle) à partir du 1992-03-22.
- **À inscrire** : la commune au canton d'Hénin-Beaumont de 1973 à 1992 (vérifier qu'elle n'y était pas déjà coupée).
- **Déjà écrit** (12 novembre 2026) : ligne `62427-1992-henin-montigny`, ancres non datées. Fichiers : `cartes/sorties/decoupes/62427_henin-beaumont/`.

## Lens (62498)

### 274. Lens-Nord-Ouest absent de Lens de 1968 à 1992 ; Lens entre 1949 et 1964

- **Inscrit par `sql/villes.sql § 171` (7 décembre 2026)** : `19196#6250` en 6250 du 1968-01-01 au 1992-03-22 et en 62-13@1958 jusqu'au 1986-11-24 ; la fraction `19196#6259` de 1968-1973 retirée (le recensement de 1968 range la ligne « LENS » au canton 59, qui n'a aucune autre commune, au lieu du 50 : c'est le Nord-Ouest) ; nom Lens-Nord-Ouest de 1964 à 1999. Reste : la ville de 1949 à 1964.

- **Sources** : décret 62-5 du 10 janvier 1962 (JO du 11 janvier 1962), art. 1er : les cantons de Carvin, Houdain, Lens et
  Liévin répartis en neuf cantons, dont Lens-Est, Lens-Nord-Est et Lens-Nord-Ouest, chacun avec une partie de la ville
  (extrait des Archives municipales de Lens, 44W10, `sources/archives_municipales/lens/44W10_JO.pdf`) ; décret 91-217 du
  27 février 1991 (JO du 28 février 1991, p. 2905), art. 7 : Lens-Est et Lens-Nord-Est redéfinis, Lens-Nord-Ouest inchangé
  (30W230, `sources/archives_municipales/lens/30W230_JO.pdf`).
- **Base** : `19196#6231` (Est) en continu de 1904 à 2013 ; `#6249` (Nord-Est) de 1964-03-08 à 2013 ; `#6250` (Nord-Ouest)
  du 1964-03-08 au **1968-01-01**, puis **rien jusqu'au 1992-03-22**, alors que le canton 6250 garde ses communes rurales
  (Vendin-le-Vieil `20002`, Loos-en-Gohelle `22366`, Hulluch, Meurchin, Bénifontaine, Wingles) sur ces années. De 1949
  (Lens-Ouest transféré à Liévin) à 1964, seule `#6231` existe : la ville entière en Lens-Est ?
- **À inscrire** : `19196#6250` au canton 6250 du 1968-01-01 au 1992-03-22 (rien dans les textes ne retire la ville au
  Nord-Ouest entre les deux décrets). À vérifier : la ville de 1949 à 1964 (un seul canton de Lens, avant le décret de 1962).
- **Déjà écrit** (4 décembre 2026) : `62498-1964-no-e`, `-no-ne`, `-e-ne` (1964-03-08 → 1992-03-22) et `62498-1992-no-e`,
  `-no-ne`, `-e-ne` (1992-03-22 → 2013-01-01), ancres datées sur les deux périodes : Est POINT(687700 7036600), Nord-Est
  POINT(687500 7038500), Nord-Ouest POINT(686000 7037500). De 1968 à 1992, le morceau Nord-Ouest (354 ha) n'est pas tiré,
  faute de fraction. Fichiers : `cartes/sorties/decoupes/62498_lens/`.

## Liévin (62510)

### 206. Liévin-Sud dès 1982 ; « Lens-Ouest » de 1973 à 1992

- **Trié le 23 décembre 2026 — clos** : complet depuis `§ 237`.
- **Complété le 22 décembre 2026** : le régime de 1964-1975 (décret 62-5 : Nord 6232, Nord-Ouest 6251), `cantons.sql § 211` et `villes.sql § 237`.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Liévin-Sud (6260) posé de 1982 à 1992, avec son ancre, plus les noms Nord et Sud. Mazingarbe (sans canton de 1973 à 1992) posée à Liévin-Nord (6232) de 1982 à 1992 (décret 82-35 art. 2). **Non** pour « le canton de Liévin avant 1982, depuis quand » : texte à trouver.

- **Sources** : décret 82-35 du 15 janvier 1982, art. 2 (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`) : le canton de
  Liévin est divisé en Liévin-Nord et Liévin-Sud.
- **Base** : une seule fraction de 1968 à 1992, `19510#6232`, au canton « Lens-Ouest » ; `#6260` (Liévin-Sud) seulement à partir du
  1992-03-22 ; `#6232` nommée Liévin-Nord en 1999.
- **À inscrire** : le canton de Liévin avant 1982 (vérifier depuis quand, et si Lens-Ouest avait encore une part de Liévin) ;
  Liévin-Nord et Liévin-Sud à partir du 1982-03-14 (ancre Sud prête : `19510#6260=POINT(684679 7035883)`).
- **Question** : le fossé Sigier n'est pas dans la BD TOPO ; il est pris sur la limite IRIS sud du quartier Saint-Albert, d'après
  la population (Nord 13 515 contre 14 348 légal ; 11 907 avec un fossé tiré droit au nord).
- **Déjà écrit** (12 novembre 2026) : `62510-1982-nord-sud` (AIRE PERDUE à la recette) et `62510-1992-nord-sud`.
  Fichiers : `cartes/sorties/decoupes/62510_lievin/`.

## Idron (64269)

### 207. Idron-(Lée-)Ousse-Sendets : fractions jusqu'en 2002, cible jusqu'en 2000

- **Vérifié le 23 décembre 2026 — clos** : aucune ligne à ajouter. De 1973 à 1982, la carte dessine déjà Idron, Lée, Ousse et Sendets séparément, sans recouvrement, Sendets à Morlaàs (6423) et les trois autres à Pau-Est (6431) : la partition rend son territoire à chaque commune fusionnée. Idron y a 794 ha au lieu de 776 (Sendets 767 au lieu de 784), à cause du contour ANR de la commune fusionnée.
- **Complété le 22 décembre 2026** : la fraction du canton de Morlaàs, qui doublait Sendets, est retirée par `villes.sql § 231`.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : les deux fractions sont bornées au 2001-03-11, et Idron entière est posée à Pau-Est (6431) du 2001-03-11 au 2002-01-01, comme les atomes Ousse et Sendets, déjà coupés à cette date. **Non** pour la commune fusionnée de 1973 à 1982 : il faut des lignes (étendre `64269-1982-sendets` au 1973), et l'atome entier y est encore à 6431 de 1973 à 1976.

- **Sources** : `insee_mvt` : fusion-association du 1er janvier 1973 (Idron, Lée, Ousse, Sendets), Lée rétablie le 1er janvier
  1989, Ousse et Sendets le 11 mars 2001.
- **Base** : fractions `17449#6423` (Morlaàs) et `#6431` (Pau-Ouest, Pau-Est en 1999) du 1982-03-14 au **2002-01-01** ; la cible
  ANR de l'atome `17449` est de 2 314 ha (1972-1988), 2 013 ha (1988-2000) puis **776 ha à partir du 2000-01-01** (Idron seule) ;
  l'atome `17449` lui-même n'a de canton que de 1973 à 1976 (Pau-Ouest) et à partir de 2002.
- **À inscrire** : fin des fractions au 2001-03-11 (défusion) et Idron entière à Pau-Est ensuite ; la commune fusionnée de 1973
  à 1982 (sans fraction en base, alors que Sendets est à Morlaàs et les trois autres à Pau).
- **Déjà écrit** (12 novembre 2026) : `64269-1982-sendets` (1982-1988) et `64269-1988-sendets` (1988-2000), ancres datées.
  Fichiers : `cartes/sorties/decoupes/64269_idron/`.

## Lacq (64300)

### 208. Lacq et Audéjos sans canton de 1973 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 6403 et 6415 du 1973-09-23 au 1982-03-14, alignées sur la fin des atomes en base et non sur l'association de 1972-09-01.

- **Sources** : `insee_mvt` : Audéjos (canton d'Arthez) associée à Lacq (canton de Lagor) du 1er septembre 1972 au 21 mars 2014.
- **Base** : atomes `1721` (Audéjos) et `18261` (Lacq) aux cantons d'Arthez et de Lagor jusqu'au 1973-09-23, puis **sans canton
  jusqu'au 1982-03-14** ; fractions `18261#6403` (Arthez) et `#6415` (Lagor) à partir du 1982-03-14.
- **À inscrire** : les deux fractions dès le 1973-09-23 (ou dès l'association, 1972-09-01).
- **Déjà écrit** (12 novembre 2026) : `64300-1982-audejos`, ancres non datées. Fichiers : `cartes/sorties/decoupes/64300_lacq/`.

## Nay (64417)

### 209. Nay coupée depuis 1863 (ancienne Clarac), pas seulement de 1982 à 2013

- **Trié le 23 décembre 2026 — reste, faute de source** : coupure de 1863 à 1941, connue par Wikipédia seulement.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : retrait de Nay entière à Nay-Est (2 lignes, 1968-1973) et pose des fractions 6425 et 6426 du 1941-01-01 au 1982-03-14. **Non** pour 1863-1941 : il faudrait remplacer les lignes existantes (Nay entière à Nay-Ouest de 1815 à 1941, ANR 356 ha avant 1863, sans atome Clarac), et la seule source est Wikipédia.

- **Sources** : décret du 11 février 1863 (Bulletin des lois, 1863, 1er semestre, p. 248, d'après Wikipédia) : Clarac réunie à
  Nay ; canton de Clarac → Nay-Est, canton de Nay → Nay-Ouest. `insee_mvt` : Bourdettes (Nay-Ouest) associée à Nay de 1973 à 1997.
  Populations légales 2011 : Nay-Est 1 349, Nay-Ouest 1 819 dans la seule ville de Nay.
- **Base** : l'atome `24637` est entier à Nay-Est de 1968 à 1973, sans canton de 1973 à 1982 ; fractions `#6425` (Est) et `#6426`
  (Ouest) du 1982-03-14 au 2013-01-01 (juste).
- **À inscrire** : les deux fractions dès 1863 (au moins dès 1968 à la place de Nay entière à Nay-Est) et de 1973 à 1982.
- **Déjà écrit** (12 novembre 2026) : `64417-1982-clarac` (1982-2013), ancres non datées. Fichiers : `cartes/sorties/decoupes/64417_nay/`.

## Oloron-Sainte-Marie (64422)

### 210. Oloron-Sainte-Marie : fractions avant la réunion de 1858

- **Trié le 23 décembre 2026 — reste, faute de source** : deux cantons au lieu d'un avant 1858 (n° 281).
- **Non inscrit par `144` (15 novembre 2026)** : il n'existe pas d'atome Sainte-Marie avant 1858, il faudrait le créer. De plus, Oloron entière de 1815 à 1858 serait une pose isolée (l'atome `25530` n'a aucune appartenance propre).

- **Sources** : loi du 18 mai 1858 (Bulletin des lois, 1858, 1er semestre, p. 1032, d'après Wikipédia) : Oloron et Sainte-Marie
  réunies ; cantons d'Oloron et de Sainte-Marie renommés Oloron-Sainte-Marie-Est et -Ouest.
- **Base** : fractions `25530#6427` (Est) et `#6428` (Ouest) dès le **1815-01-01**, alors que l'ANR de `25530` n'est que l'ancienne
  Oloron (4 681 ha) jusqu'au 1858-01-01.
- **À inscrire** : avant 1858, Oloron entière au canton d'Oloron (6427) et Sainte-Marie, commune distincte, au canton de
  Sainte-Marie (6428) ; les fractions seulement à partir de 1858.
- **Déjà écrit** (12 novembre 2026) : `64422-1858-est-ouest` (1858-2013), ancres non datées. Fichiers :
  `cartes/sorties/decoupes/64422_oloron-sainte-marie/`.

## Lourdes (65286)

### 211. Lourdes sans fractions de 1973 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 2 fractions 1973-09-23→1982-03-14 ; nom Lourdes-Est 1973-1999 en sus. Pas de ligne avant 1982 (alerte).
- **Lignes écrites (16 novembre 2026)** : `65286-1973-est-ouest` sur le texte de 73-729 (1973-09-23 → 1976-03-07 ; Lourdes-Est 911,8 ha, 83,2 ha de plus qu'en 1974) ; `65286-1982-est-ouest` (texte de 74-769) avancée au 1976-03-07. Fichiers : `cartes/sorties/decoupes/65286_lourdes/` (`trace73.py`, `note73.txt`).

- **Sources** : décret 73-729 du 23 juillet 1973 (JO du 25 juillet 1973) : Lourdes-Est et Lourdes-Ouest ; limite réécrite par le
  décret 74-769 du 2 septembre 1974 (JO du 11 septembre 1974, `jorf_txt/JORF_19740911_213_col.txt`).
- **Base** : fractions `20141#6512` (« Lourdes », Lourdes-Est en 1999) et `#6527` (Lourdes-Ouest) seulement à partir du 1982-03-14.
- **À inscrire** : les deux fractions dès 1973 ; la ligne de 1974 est déjà écrite pour 1982-2013 (le décret de 1973 en différait
  un peu, à relire si l'on veut 1973-1976).
- **Déjà écrit** (12 novembre 2026) : `65286-1982-est-ouest`, ancres non datées (deux pour l'Ouest, dont l'enclave nord-ouest).
  Fichiers : `cartes/sorties/decoupes/65286_lourdes/`.

## Colmar (68066)

### 212. Colmar-Sud nommé « Delle » ; fractions dès 1958

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1958-04-20→1968 (date de la base pour ce décret : 6804/6828/6816) ; noms Colmar-Sud (et Colmar-Nord en sus) 1958-1999 ; ville entière 1955→1958-04-20 en sus.

- **Sources** : décret du 26 février 1958 (JO du 27 février 1958, p. 2117, `jorf_txt/JORF_19580227_49_col.txt`) : canton de Colmar
  divisé en Colmar-Nord et Colmar-Sud.
- **Base** : fractions `9899#6804` (« Colmar », Colmar-Nord en 1999) et `#6828` du 1968-01-01 au 2013-01-01 ; l'unité 6828 porte
  le nom **« Delle »** jusqu'en 1999 (Delle est un canton du Territoire de Belfort) ; rien de 1958 à 1968.
- **À inscrire** : le nom Colmar-Sud pour 6828 ; les fractions dès 1958.
- **Déjà écrit** (12 novembre 2026) : `68066-1958-nord-sud` (1968-2013), ancres non datées. Fichiers : `cartes/sorties/decoupes/68066_colmar/`.

## Mulhouse (68224)

### 213. Mulhouse : quatre cantons dès 1958, noms « Fontaine » et « Giromagny »

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 4 fractions dès 1958-04-20 ; Sud et Ouest comblés aussi en 1968-1988 ; noms Mulhouse-Est/-Ouest 1958-1999 ; 4 ancres datées (Sud/Ouest 1958-1988, Nord/Est 1958-1968 aux points existants). L'AIRE PERDUE 1968-1988 est réglée.

- **Sources** : décret du 26 février 1958 (JO du 27 février 1958, p. 2118, `jorf_txt/JORF_19580227_49_col.txt`) : Mulhouse-Nord,
  -Est, -Ouest, -Sud (et Wittenheim).
- **Base** : de 1968 à 1988, seulement `12088#6816` (Nord) et `#6829` ; `#6817` (Sud) et `#6830` à partir du 1988-09-25 ; 6829 et
  6830 nommées **« Fontaine »** et **« Giromagny »** (cantons du Territoire de Belfort) jusqu'en 1999 ; rien de 1958 à 1968.
- **À inscrire** : les noms Mulhouse-Est (6829) et Mulhouse-Ouest (6830) ; les quatre fractions dès 1958, avec les ancres prêtes :
  Sud `12088#6817=POINT(1023350 6745949)`, Ouest `12088#6830=POINT(1022604 6747268)`.
- **Déjà écrit** (12 novembre 2026) : `68224-1968-*` (morceaux Ouest et Sud sans ancre, AIRE PERDUE) et `68224-1988-*`.
  Fichiers : `cartes/sorties/decoupes/68224_mulhouse/`.

## Villeurbanne (69266)

### 214. Villeurbanne-Nord absent avant 1985

- **Trié le 23 décembre 2026 — reste, faute de source** : limite de 1964 à 1982 ; les deux cantons sont en base.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : `40608#6953` retiré : c'est une fraction fantôme de 1968-1973 dans 6953 (Gleizé, unité de 2002), seul membre de l'unité. `40608#6933` est posé 1968→1985. Restent sans réponse : la ligne Nord/Sud d'avant 1982 (sans texte) et la question de population. En sus : ville entière à 6933 de 1941 à 1964-03-08.

- **Sources** : décret 82-66 du 20 janvier 1982, art. 6 (JO du 22 janvier 1982) : Villeurbanne-Nord, -Centre, -Sud « en
  remplacement des cantons de Villeurbanne-Nord et de Villeurbanne-Sud ».
- **Base** : de 1968 à 1985, une seule fraction, `40608#6934` (Sud) ; `#6933` (Nord, « Villeurbanne » jusqu'en 1999) et `#6947`
  (Centre) à partir du 1985-03-10.
- **À inscrire** : la fraction Nord de 1968 à 1985 (texte de la limite Nord / Sud d'avant 1982 à trouver).
- **Question** : écart de population Nord / Centre d'environ 3 000 habitants (grande-rue des Charpennes introuvable).
- **Déjà écrit** (12 novembre 2026) : `69266-1985-nord`, `69266-1985-centre-sud`. Fichiers : `cartes/sorties/decoupes/69266_villeurbanne/`.

## Adelans-et-le-Val-de-Bithaine (70004)

### 215. Fractions avant la fusion de 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 3 bornes. La ville entière à Lure-Nord est ramenée à 1985→1993-01-01, les deux fractions partent du 1993-01-01. J'ai pris **1993-01-01**, pas 1994 : c'est la fin de Bithaine (4357) en base et le début de `70004-1993-bithaine`. Avec 1994, Bithaine aurait un trou en 1993. Auparavant, l'entier et les fractions se doublaient de 1985 à 1999.

- **Sources** : `insee_mvt` : fusion d'Adelans (Lure-Nord) et de Bithaine-et-le-Val (Saulx) le 1er janvier 1994.
- **Base** : fractions `125#7023` (Saulx) et `#7031` (Lure-Nord) dès le **1985-03-10**, et l'atome `125` entier à Lure-Nord de 1985 à
  1999 en même temps ; Bithaine (`4357`) à Saulx jusqu'au 1993-01-01.
- **À inscrire** : les fractions à partir de 1994 seulement ; Adelans entière à Lure-Nord avant.
- **Déjà écrit** (12 novembre 2026) : `70004-1993-bithaine` (1993-2013). Fichiers : `cartes/sorties/decoupes/70004_adelans-et-le-val-de-bithaine/`.

## Haute-Saône : Héricourt (70285), Lure (70310), Vesoul (70550)

### 216. Fractions de 1973 à 1985 et dès le décret de 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Vesoul : fractions 1973→1985. Héricourt : `16993#7016` est un fantôme dans Mélisey (COG 1968), retiré (2 lignes). La fraction seule `#7011` 1968-1985 est retirée (3 lignes) et remplacée par l'entier `16993→7011` 1955→1985 : le canton n'est coupé qu'en 85-150. Lure : la ville entière manquait de 1973 à 1985 (l'entrée la disait « juste ») ; posée en sus. Noms en sus : Vesoul-Est, Héricourt-Ouest, Lure-Sud.

- **Sources** : décret 73-672 du 13 juillet 1973 (Vesoul-Est / -Ouest) ; décret 85-150 du 31 janvier 1985 (JO du 1er février 1985,
  `jorf_txt/JORF_19850201_27_col.txt`) : Héricourt-Est et Lure-Nord.
- **Base** : Vesoul, fractions `39644#7026` / `#7029` seulement à partir du 1985-03-10 (rien de 1973 à 1985) ; Héricourt, une seule
  fraction `16993#7011` de 1968 à 1985, et une fraction `16993#7016` à vérifier ; Lure, fractions à partir du 1985-03-10 (juste).
- **À inscrire** : Vesoul coupée dès 1973 ; vérifier ce que vaut `16993#7016` et la fraction unique d'Héricourt avant 1985.
- **Déjà écrit** (12 novembre 2026) : `70285-1985-est-ouest`, `70310-1985-nord-sud`, `70550-1985-est-ouest`.

## Saône-et-Loire : Autun (71014), Le Creusot (71153), Montceau-les-Mines (71306)

### 217. Villes coupées dès 1973, fractions en base seulement en 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1985 ; Autun entière 1973-1985 retirée (1 ligne) ; trous 1955 des trois villes entières comblés en sus ; noms -Nord / Creusot-Est en sus. Les ancres non datées d'Autun tombent juste en 1973 : les deux points de l'entrée sont inutiles.

- **Sources** : décret 73-769 du 2 août 1973 (JO du 4 août 1973, `jorf_txt/JORF_19730804_180_col.txt`) : Autun-Nord / -Sud,
  Le Creusot-Ouest / -Est, Montceau-les-Mines-Sud / -Nord.
- **Base** : fractions de ces trois villes seulement à partir du 1985-03-10.
- **À inscrire** : les fractions dès 1973 (septembre 1973, renouvellement suivant le décret).
- **Déjà écrit** (12 novembre 2026) : `71306-1985-nord-sud`, `71153-1985-voie-ferree`, `71153-1985-rues`. Autun (14 novembre 2026) : `71014-1973-nord-sud` (2 morceaux sans ancre ; points Nord POINT(798626 6653869), Sud POINT(800287 6648276)) et `71014-1985-nord-sud` (2 ancres).

## Mâcon (71270)

### 218. Mâcon-Centre dès 1973

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : `#7155` 1973→1985 et son ancre datée 1973-1985.

- **Sources** : décret 73-769 du 2 août 1973, art. 5 (JO du 4 août 1973) : Mâcon-Centre, -Nord, -Sud « en remplacement » de Nord et Sud.
- **Base** : `20502#7126` (Nord) et `#7127` (Sud) de 1815 à 2013 ; `#7155` (Centre) seulement à partir du 1985-03-10.
- **À inscrire** : Mâcon-Centre dès le 1973-09-23 (ancre prête : `20502#7155=POINT(840784 6580463)`).
- **Avant 1973 (30 novembre 2026)** : ligne `71270-1815-nord-sud`, 1815-01-01 → 1973-09-23, source `main`, d'après le
  témoignage de F. Metrot (Archives municipales, 30 novembre 2026) : pont Saint-Laurent, rues du Pont, Philibert-Laguiche,
  de la Barre, Rambuteau ; l'arrêté du 17 frimaire an X ne dit que « la partie du nord de la ville ». Ancres datées Nord
  POINT(841145 6580484) et POINT(841060 6586272) (enclave Sennecé / Saint-Jean après 1971), Sud POINT(840731 6579383).
  Fichiers : `cartes/sorties/decoupes/71270_macon/avant1973/`.
- **Constat** : Saint-Clément-lès-Mâcon (au Sud en l'an X, annexée en 1856, 689 ha) n'a ni atome ni appartenance : de
  1815 à 1856 ce territoire n'a pas de canton en base. La page Wikipédia « Canton de Mâcon-Nord » met Charnay au Nord
  jusqu'en 1973, sans source ; l'an X et la base la mettent au Sud.
- **Déjà écrit** (12 novembre 2026) : `71270-1973-*` (Centre sans ancre, AIRE PERDUE) et `71270-1985-*`. Fichiers :
  `cartes/sorties/decoupes/71270_macon/`.

## Albertville (73011)

### 219. Albertville coupée dès 1973

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1985 ; la ville entière était sans canton de 1941 à 1973 (posée en sus) ; nom en sus.

- **Sources** : décret 73-770 du 2 août 1973, art. 4 (JO du 4 août 1973) : Albertville-Nord et -Sud.
- **Base** : fractions `10140#7305` (« Albertville », Nord en 1999) et `#7330` (Sud) seulement à partir du 1985-03-10.
- **À inscrire** : les fractions dès le 1973-09-23.
- **Déjà écrit** (12 novembre 2026) : `73011-1985-nord-sud`. Fichiers : `cartes/sorties/decoupes/73011_albertville/`.

## Annecy (74010)

### 220. Annecy sans fractions de 1973 à 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 3 fractions 1973→1998 ; noms Annecy-Centre (7403) et Annecy-Nord-Est (7404) de 1973 à 1999 ; ancre datée `891#7429` 1973-1998.

- **Sources** : décret 73-820 du 16 août 1973, art. 4 (JO du 17 août 1973) : Annecy-Nord-Est, -Nord-Ouest, -Centre (et Annecy-le-Vieux,
  Seynod) « en remplacement » d'Annecy-Nord et Annecy-Sud.
- **Base** : aucune fraction avec canton au 1985-01-01 ; `891#7403` et `#7404` nommées « Annecy-Nord » et « Annecy-Sud » jusqu'en
  1999 (puis Centre et Nord-Est) ; `#7429` (Nord-Ouest) à partir du 1998-03-15.
- **À inscrire** : Centre (7403), Nord-Est (7404), Nord-Ouest (7429) dès le 1973-09-23, avec les ancres prêtes.
- **Déjà écrit** (12 novembre 2026) : `74010-1973-*` (régime absent) et `74010-1998-*`. Fichiers : `cartes/sorties/decoupes/74010_annecy/`.

## Annemasse (74012)

### 221. Annemasse sans fractions de 1973 à 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1998 (les ancres « prêtes » sont déjà dans le CSV, non datées) ; trou 1955-1973 et nom en sus.

- **Sources** : décret 73-820 du 16 août 1973, art. 1er (JO du 17 août 1973) : Annemasse-Nord et -Sud.
- **Base** : fractions `894#7405` (« Annemasse », Nord en 1999) et `#7431` (Sud) seulement à partir du 1998-03-15.
- **À inscrire** : les fractions dès le 1973-09-23 (ancres prêtes : Nord `894#7405=POINT(949117 6570975)`, Sud
  `894#7431=POINT(949962 6570557)`).
- **Déjà écrit** (12 novembre 2026) : `74012-1973-nord-sud` (régime absent) et `74012-1998-nord-sud`.

## Seine-Maritime : Dieppe (76217), Grand-Quevilly (76322), Saint-Étienne-du-Rouvray (76575), Sotteville-lès-Rouen (76681)

### 222. Cantons du décret 82-97 absents de la base avant 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions **1982-03-14**→1992. Selon l'art. 12, le décret vaut au prochain renouvellement, et la base applique déjà 82-97 au 1982-03-14 (Oissel dans 7669, Dieppe-Est réduit à 7 communes, Grand-Couronne à 8). Trous 1955-1982 des 4 villes entières et 2 noms en sus.

- **Sources** : décret 82-97 du 27 janvier 1982 (JO du 28 janvier 1982, `jorf_txt/JORF_19820128_23_col.txt`), art. 1er, 2 et 11 ;
  art. 12 : entrée en vigueur au prochain renouvellement des conseillers généraux.
- **Base** : fractions de ces quatre villes seulement à partir du 1992-03-22.
- **À inscrire** : les fractions dès le renouvellement suivant le décret (1982 ou 1985 selon la série de chaque canton).
- **Déjà écrit** (12 novembre 2026) : `76217-1992-est-ouest`, `76322-1992-grand-couronne`, `76575-1992-sotteville-est`, `76681-1992-est-ouest`.

## Chelles (77108)

### 223. Chelles coupée dès 1976

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1976-03-07→1994. En sus : ville entière à Lagny (7714) de 1955 à 1967-09-24, puis à Chelles (7730) de 1967-09-24 à 1976.

- **Sources** : décret 75-1033 du 28 octobre 1975, art. 2 (JO du 9 novembre 1975, `jorf_txt/JORF_19751109_261_col.txt`) : cantons
  de Chelles et de Vaires-sur-Marne (premier conseiller de Vaires élu en 1976, Wikipédia).
- **Base** : fractions `9090#7730` (Chelles) et `#7736` (Vaires-sur-Marne) seulement à partir du 1994-03-20.
- **À inscrire** : les fractions dès mars 1976.
- **Déjà écrit** (12 novembre 2026) : `77108-1994-chelles-vaires`. Fichiers : `cartes/sorties/decoupes/77108_chelles/`.

## Yvelines : Poissy (78498), Saint-Germain-en-Laye (78551)

### 224. Villes coupées dès 1967, fractions en base seulement en 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1968-01-01→1994 (l'entier s'arrête au 1968-01-01) ; ancres datées 1968-1976 pour Saint-Germain.

- **Sources** : décret 67-594 du 20 juillet 1967 (JO du 22 juillet 1967, `jorf_txt/JORF_19670722_169_col.txt`) : Poissy-Nord /
  -Sud et Saint-Germain-en-Laye-Nord / -Sud.
- **Base** : fractions de ces deux villes seulement à partir du 1994-03-20.
- **À inscrire** : les fractions dès les élections de 1967.
- **Déjà écrit** (12 novembre 2026) : `78498-1994-nord-sud`. (14 novembre 2026) Saint-Germain : `78551-1967-nord-sud` et `78551-1976-nord-sud` (2 morceaux sans ancre), `78551-1994-nord-sud` ; la limite change au décret 76-57 du 15 janvier 1976 (JO du 22 janvier 1976 p. 596, art. 2) : fractions à inscrire 1968-1976 (ancres Nord POINT(634115 6871917), Sud POINT(632315 6866272)) et 1976-1994 (Nord POINT(633397 6871400), Sud POINT(631409 6867510)).

## Tarn : Carmaux (81060), Castres, Mazamet, Albi

### 225. Villes coupées dès 1973, fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Carmaux, Castres, Mazamet : fractions 1973→1998. Albi : ville entière 1955→1973 ; fractions Centre / Nord / Sud de 1973 à 1998, Nord-Est de 1985 à 1998 ; rural : la base mettait les 14 communes rurales dans 8102 (Albi-Centre) de 1973 à 1998. Elles passent à 8137 et 8138 par 13 changements d'unité. Arthès est retirée puis reposée : 8137 de 1973 à 1985, 8143 de 1985 à 1998 ; trous comblés : Sainte-Croix, Cagnac et Terssac de 1973 à 1998 ; noms : Albi-Nord pour 8137 de 1973 à 1985, Albi-Centre pour 8102. En sus : Cagnac 1941-1973, Terssac 1998-03-15→04-01, noms Castres-Est et Mazamet-Nord-Est. Les ancres non datées tombent juste en 1973 et en 1985 : rien à ajouter.

- **Sources** : décret 73-675 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164_col.txt`) : Albi, Carmaux,
  Castres, Mazamet divisées ; décret 84-1238 (JO du 30 décembre 1984) : Albi-Nord-Est.
- **Base** : Carmaux, Castres, Mazamet : fractions seulement à partir du 1998-03-15.
- **À inscrire** : les fractions dès le 1973-09-23 (et 1985 pour Albi-Nord-Est).
- **Déjà écrit** (12 novembre 2026) : `81060-*` et `81163-*` (1973 régime absent, 1998). Castres (14 novembre 2026) : `81065-1973-*` (3 morceaux sans ancre ; points Nord POINT(636541 6281641), Est POINT(642442 6278835), Sud POINT(639231 6275991)) et `81065-1998-*` (4 ancres).
- **Albi (15 novembre 2026)** : la base met Albi entière au canton d'Albi (8102) jusqu'au 1955-01-01, puis **aucune appartenance de 1955 au 1998-03-15**, puis six fractions 390#8102 (Albi-Centre), #8137 (Nord-Ouest), #8138 (Sud), #8143 (Nord-Est), #8144 (Est), #8145 (Ouest). À inscrire : 1) Albi au canton d'Albi de 1955 au 1973-09-23 (vérifier pourquoi l'appartenance s'arrête en 1955) ; 2) régime 1973-1985 (décret 73-675) : Albi-Nord (+ Arthès, Lescure, Le Garric, Cagnac-les-Mines, Castelnau-de-Lévis, Sainte-Croix, Mailhoc, Villeneuve-sur-Vère, Milhavet), Albi-Centre (Albi seule), Albi-Sud (+ Fréjairolles, Puygouzon, Saliès, Carlus, Le Séquestre, Rouffiac, Terssac, Marssac-sur-Tarn) ; 3) régime 1985-1998 (décret 84-1238 du 24 décembre 1984, JO du 30 décembre 1984 p. 4152, `jorf_txt/JORF_19841230_305_col.txt`) : Albi-Nord-Est (+ Arthès, Le Garric, Lescure-d'Albigeois) détaché d'Albi-Nord, renommé Albi-Nord-Ouest ; 4) le décret du 21 février 1997 (JO du 23 février 1997, `jorf_txt/JORF_19970223_46_col.txt`) qui crée Est et Ouest à partir des cantonales de mars 1998 : la base est juste à cette date. Déjà écrit : `81004-1973-*` (Tarn, Centre/Sud ; 3 morceaux sans ancre : Nord POINT(631062 6316972) 900,8 ha, Centre POINT(631874 6314969) 1 883,1 ha, Sud POINT(631406 6312587) 1 710,8 ha), `81004-1985-*` (4 morceaux sans ancre : Nord-Ouest POINT(630824 6317086) 749,3 ha, Nord-Est POINT(632243 6316408) 151,5 ha, Centre et Sud comme en 1973) et `81004-1998-*` (6 ancres).

## Tarn-et-Garonne : Montauban (82121)

### 226. Montauban : régime 1973-1992 absent, noms 1992-1999 faux, Ouest perdu en 1941

- **Trié le 23 décembre 2026 — clos** : quatre cantons dès 1973 (`§ 224`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : Fait : `23155#8218` retiré. C'est un fantôme dans Montpezat de 1968 à 1973 (2 lignes) ; l'entrée ne l'a pas vu. Fait : `23155#8216` posé 1941→1992. Léojac est dans 8216 sur toute la période, donc 8216 est bien le II de 73-676. Fait : noms Montauban-I et -II de 1973 à 1999. **Non fait** : III et IV de 1973 à 1992. Rien ne fixe leurs unités (8227/8228 supposés, comme Valence au lot 3), et le régime de 1973 n'est pas tracé.

- **Sources** : décret 73-676 du 13 juillet 1973 (JO du 17 juillet 1973 p. 7717, `jorf_txt/JORF_19730717_164_col.txt`) :
  Montauban-Est et -Ouest remplacés par Montauban-I (+ Lamothe-Capdeville, Villemade), -II (+ Léojac-Bellegarde), -III et
  -IV ; décret 91-220 du 27 février 1991 (JO du 28 février 1991 p. 2906, `jorf_txt/JORF_19910228_51_col.txt`) : six cantons
  Montauban-I à -VI à partir de mars 1992.
- **Base** : 23155#8215 « Montauban-Est » de 1815 au 1999-01-01 (puis « 1er canton ») ; 23155#8216 « Montauban-Ouest » de 1815
  au 1941-01-01, puis rien jusqu'au 1992-03-22, puis « Montauban-Ouest » jusqu'en 1999 (= 2e canton) ; 8227 à 8230 (3e à 6e)
  à partir du 1992-03-22. De 1941 à 1973, une seule fraction (Est) ; de 1973 à 1992, toujours Est seule, au lieu des quatre
  cantons I à IV.
- **À inscrire** : 1) Montauban-Ouest de 1941 à 1973 (vérifier pourquoi l'appartenance s'arrête en 1941) ; 2) les unités
  Montauban-I à -IV et leurs fractions du 1973-09-23 au 1992-03-22 ; 3) les noms Montauban-I (8215) et -II (8216) de 1992
  à 1999 à la place de Est / Ouest.
- **Déjà écrit** (12 novembre 2026) : le régime 1992-2013 (six lignes `82121-1`… ; ancres I 8215, II 8216, III 8227,
  IV 8228, V 8229, VI 8230). Le régime 1973 n'est pas tracé : `decoupes/82121_montauban/ETAT.md`.

## Tarn-et-Garonne : Moissac (82112)

### 273. Moissac 1973-1992 : la commune sans canton

- **Inscrit par `sql/villes.sql § 171` (7 décembre 2026)** : `22691#8211` et `#8226` du 1973-09-23 au 1992-03-22, en 82-02@1958 jusqu'au 1986-11-24 ; Lizac (19750) et Montesquieu (23377) passés de 8211 à 8226 sur la même période (la base les laissait au canton unique) ; noms Moissac (1941-1973), Moissac-I et Moissac-II (1973-1999). Entrée close.

- **Source** : décret 73-676 du 13 juillet 1973 (JO du 17 juillet 1973 p. 7717-7718,
  `jorf_txt/JORF_19730717_164_col.txt`, l. 3602-3614), art. 3 : Moissac-I (Saint-Paul-d'Espis,
  Saint-Vincent-Lespinasse, Malause, Boudou et la part de la ville délimitée par le boulevard
  Camille-Delthil, le boulevard Delbrel et l'avenue Cayrou) ; Moissac-II (Montesquieu, Lizac et le reste
  de la ville). Aucun décret ensuite pour Moissac jusqu'en 2014 (le 91-220 ne touche que Montauban).
- **Base** : `22691` (Moissac entière) au canton 8211 « Moissac » jusqu'au 1973-09-23, puis **rien** ;
  `22691#8211` et `22691#8226` seulement à partir du 1992-03-22 (`fraction_cog`). De 1973 à 1992, les
  8 591 ha de Moissac ne sont dans aucun canton. Nom de 8211 de 1992 à 1999 : « Moissac » (Moissac-I
  ailleurs).
- **À inscrire** : `22691#8211` (Moissac-I) et `22691#8226` (Moissac-II) du 1973-09-23 au 1992-03-22 ;
  vérifier les unités 8211 / 8226 sur les communes rurales à cette période (Saint-Paul-d'Espis 82170 en
  I, Montesquieu 82127 en II) ; nom Moissac-I pour 8211 de 1973 à 1999.
- **Déjà écrit** (4 décembre 2026) : `82112-1973`, 1973-09-23 → 2013, ancres non datées I
  POINT(543500 6337500), II POINT(549000 6337500). Prolongement hors de la ville choisi par Adrien
  (variante D) : la ligne vaudra dès l'inscription des fractions 1973-1992.

## Tarn-et-Garonne : Castelsarrasin (82033)

### 278. Castelsarrasin 1955-1992 : la commune sans canton ni circonscription

- **Source** : décret 73-676 du 13 juillet 1973 (JO du 17 juillet 1973 p. 7717,
  `jorf_txt/JORF_19730717_164_col.txt`, l. 3589-3601), art. 2 : Castelsarrasin-I (la part de la
  ville délimitée par la rue de l'Usine, l'avenue de Moissac, les boulevards du 4-Septembre et de la
  République et l'avenue de Toulouse) ; Castelsarrasin-II (Les Barthes, Labastide-du-Temple, Meauzac,
  Barry-d'Islemade, Albefeuille-Lagarde et le reste de la ville). Populations légales 2011 : I 6 201,
  II 6 853 (`cartes/sorties/decoupes/82033_castelsarrasin/sources/dep82.txt`).
- **Base** (7 décembre 2026) : `7140` (Castelsarrasin entière) au canton 8204 jusqu'au **1955-01-01**,
  en circonscription L8201@1945 jusqu'au 1955-01-01, puis **rien** ; `7140#8204` et `7140#8225`
  seulement à partir du 1992-03-22 (canton) et du 1986-11-24 (circonscription 82-02@1986). Les cinq
  communes rurales sont justes : 8204 jusqu'au 1973-09-23, 8225 ensuite, 82-02@1958 de 1958 à 1986.
  De 1955 à 1992, les 7 672 ha de Castelsarrasin ne sont dans aucun canton (déjà relevé dans
  `RESTE_A_FAIRE.md`, séries closes, « Castelsarrasin 1955-1992 »).
- **À inscrire** : `7140` au canton 8204 du 1955-01-01 au 1973-09-23 ; `7140#8204` (I) et
  `7140#8225` (II) du 1973-09-23 au 1992-03-22 ; circonscription : `7140` en L8201@1945 de 1955 à
  1958 puis 82-02@1958 jusqu'au 1973-09-23, les deux fractions en 82-02@1958 du 1973-09-23 au
  1986-11-24 (comme Moissac par `171`, et Les Barthes, Meauzac). Nom Castelsarrasin-I pour 8204 de
  1973 à 1999 (la base dit « Castelsarrasin »). Vérifier d'abord l'origine du trou de 1955 (la passe
  `c54` ?).
- **Déjà écrit** (7 décembre 2026) : `82033-1973`, 1973-09-23 → 2013, ancres non datées I
  POINT(547766 6328291), II POINT(551000 6331230) : la ligne vaudra dès l'inscription des fractions
  1973-1992.

## Var : Hyères (83069)

### 227. Hyères coupée dès 1973, fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions Hyères / La Crau 1973→1998 ; nom Hyères-Est 1998-1999.

- **Sources** : décret 73-771 du 2 août 1973 (JO du 4 août 1973, `jorf_txt/JORF_19730804_180_col.txt`) : canton de La Crau
  créé avec la partie nord d'Hyères ; décret 97-21 du 13 janvier 1997 (JO du 15 janvier 1997,
  `jorf_txt/JORF_19970115_12_col.txt`) : Hyères-Ouest et Hyères-Est.
- **Base** : 17134 au canton d'Hyères jusqu'au 1973-09-23, puis aucune appartenance jusqu'au 1998-03-15 ; fractions
  Crau (8336), Hyères (8315, « Hyères-Est » à partir de 1999) et Hyères-Ouest (8343) à partir du 1998-03-15.
- **À inscrire** : les fractions Crau et Hyères du 1973-09-23 au 1998-03-15 ; le nom Hyères-Est de 1998 à 1999.
- **Déjà écrit** (12 novembre 2026) : `83069-1973-crau` (2 morceaux sans ancre), `83069-1998-crau`, `83069-1998-ouest-est`.

## Vaucluse : Avignon (84007)

### 228. Avignon : quatre cantons dès 1973, pas en 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Est et Ouest 1973→1985. Morières passe de 8402 à 8423 de 1973 à 1985. Les ancres Est et Ouest sont déjà dans le CSV (non datées).

- **Sources** : décret 73-772 du 2 août 1973 (JO du 4 août 1973 p. 8541, `jorf_txt/JORF_19730804_180_col.txt`) :
  Avignon-Nord et -Sud remplacés par Avignon-Nord (+ Le Pontet), -Est (+ Morières-lès-Avignon), -Sud et -Ouest ; décret
  85-152 du 31 janvier 1985 (JO du 1er février 1985, `jorf_txt/JORF_19850201_27_col.txt`) : deux retouches de limites.
- **Base** : Nord (8402) et Sud (8403) seulement de 1973 à 1985 ; Est (8423) et Ouest (8424) à partir du 1985-03-10.
- **À inscrire** : Est et Ouest (et leurs communes rurales : Morières à Est, Le Pontet à Nord) dès le 1973-09-23.
- **Déjà écrit** (12 novembre 2026) : `84007-1973-*` (4 morceaux ; ancres Nord 847822 6318573 et Sud 846450 6316275 ;
  Est et Ouest sans ancre, points à poser : Est 850270 6315256, Ouest 845214 6319088) et `84007-1985-*`.

## Vienne : Châtellerault (86066)

### 229. Châtellerault coupée dès 1973, fractions en base seulement en 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1982. Colombiers, Naintré, Saint-Sauveur et Senillé passent de 8603 à 8632. Nom Châtellerault-Nord dès 1973 : le décret le donne ; l'entrée disait 1982.

- **Sources** : décret 73-677 du 13 juillet 1973 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164_col.txt`) :
  Châtellerault-Nord (+ Thuré) et -Sud (+ Targé associée, Colombiers, Naintré, Saint-Sauveur, Senillé) ; décret du
  26 janvier 1982 (JO du 28 janvier 1982, `jorf_txt/JORF_19820128_23_col.txt`) : Nord, Ouest, Sud.
- **Base** : 8760 au canton de Châtellerault jusqu'au 1973-09-23, rien jusqu'au 1982-03-14, puis 8603 (« Châtellerault »
  jusqu'en 1999, Nord ensuite), 8638 (Ouest), 8632 (Sud).
- **À inscrire** : les fractions Nord et Sud du 1973-09-23 au 1982-03-14 ; le nom Châtellerault-Nord de 1982 à 1999.
- **Déjà écrit** (12 novembre 2026) : `86066-1973-nord-sud` (2 morceaux sans ancre ; points : Nord 513024 6639762, Sud
  513784 6636394) et `86066-1982-*`.

## Haute-Vienne : Saint-Junien (87154)

### 230. Saint-Junien coupée dès 1973, fractions en base seulement en 1988

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1988. Chaillac et Saillat passent de 8724 à 8738. Nom Saint-Junien-Est dès 1973.

- **Sources** : décret 73-821 du 16 août 1973 (JO du 17 août 1973, `jorf_txt/JORF_19730817_190_col.txt`, art. 2) :
  Saint-Junien-Ouest (+ Chaillac, Saillat) et -Est (+ Javerdat, Oradour-sur-Glane, Saint-Martin-de-Jussac, Saint-Brice,
  Saint-Victurnien).
- **Base** : 32730 au canton de Saint-Junien jusqu'au 1973-09-23, rien jusqu'au 1988-09-25, puis 8724 (« Saint-Junien »,
  Est à partir de 1999) et 8738 (Ouest).
- **À inscrire** : les deux fractions dès le 1973-09-23 ; le nom Saint-Junien-Est de 1988 à 1999.
- **Déjà écrit** (12 novembre 2026) : `87154-1973-ouest-est` (2 morceaux sans ancre ; points : Ouest 534274 6535515, Est
  539386 6534776) et `87154-1988-ouest-est`.

## Vosges : Épinal (88160)

### 231. Épinal coupée dès 1973, fractions en base seulement en 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : fractions 1973→1982 ; les 12 communes d'Épinal-Ouest (art. 1er) passent de 8812 à 8830 ; nom Épinal-Est dès 1973.

- **Sources** : décret du 13 juillet 1973 (JO du 17 juillet 1973 p. 7718, `jorf_txt/JORF_19730717_164_col.txt`) :
  Épinal-Ouest créé (rive gauche de la Moselle), l'ancien canton devient Épinal-Est.
- **Base** : 12739 au canton d'Épinal jusqu'au 1973-09-23, rien jusqu'au 1982-03-14, puis 8812 (« Épinal », Est à partir
  de 1999) et 8830 (Ouest).
- **À inscrire** : les deux fractions dès le 1973-09-23 ; le nom Épinal-Est de 1982 à 1999.
- **Déjà écrit** (12 novembre 2026) : `88160-1973-moselle` (2 morceaux sans ancre) et `88160-1982-moselle`.

## Vosges : Saint-Dié-des-Vosges (88413)

### 232. Saint-Dié-Ouest nommé « Saales » de 1982 à 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : noms Saint-Dié-Ouest (8831, « Saales ») et Saint-Dié-Est de 1982 à 1999 ; trou 1973-1982 de la ville entière comblé en sus.

- **Source** : décret 82-37 du 15 janvier 1982 (JO du 16 janvier 1982, `jorf_txt/JORF_19820116_13_col.txt`) : Saint-Dié-Ouest
  et Saint-Dié-Est.
- **Base** : 31211#8831 porte le nom « Saales » du 1982-03-14 au 1999-01-01 (Saint-Dié-Ouest ensuite) ; 31211#8824 porte
  « Saint-Dié » (Est ensuite).
- **À inscrire** : les noms Saint-Dié-Ouest (8831) et Saint-Dié-Est (8824) dès 1982.
- **Déjà écrit** (12 novembre 2026) : `88413-1982-ouest-est`.

## Essonne : Corbeil-Essonnes (91174), Évry (91228), Massy (91377), Savigny-sur-Orge (91589)

### 233. Villes coupées dès 1985, fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : villes entières 1976→1985, fractions 1985→1998 ; noms Corbeil-Essonnes, Évry, Massy de 1976 à 1985 en sus.

- **Source** : décret du 23 janvier 1985 (JO du 24 janvier 1985, `jorf_txt/JORF_19850124_20_col.txt`, art. 2 et 3) :
  Corbeil-Essonnes-Est créé (le reste devient Corbeil-Essonnes-Ouest) ; Évry-Nord créé (avec Courcouronnes) ; Massy-Est (art. 4) ; Juvisy-sur-Orge (avec une partie de Savigny, art. 7).
- **Base** : Corbeil-Essonnes, Évry et Massy sans appartenance de 1976 au 1998-03-15, puis fractions 9106 / 9137, 9110 / 9139
  9115 / 9142 et 9126 / 9141 (Savigny / Juvisy).
- **À inscrire** : les fractions dès le 1985-03-10 (et l'appartenance des quatre communes entières de 1976 à 1985).
- **Déjà écrit** (12 novembre 2026) : `91174-1985-est-ouest`, `91174-1998-est-ouest`, `91228-1985-nord-sud`,
  `91228-1998-nord-sud`, `91377-1985-est-ouest`, `91377-1998-est-ouest`, `91589-1985-savigny-juvisy`,
  `91589-1998-savigny-juvisy`.

## Hauts-de-Seine : Châtenay-Malabry (92019), Clamart (92023)

### 234. Fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Clamart entière au Plessis retirée (2 lignes), 2 fractions 1968→1998 ; Châtenay 2 fractions 1985→1998.

- **Sources** : décret du 20 juillet 1967 (JO du 22 juillet 1967, `jorf_txt/JORF_19670722_169_col.txt`, n° 38-40) : Clamart
  coupée entre les cantons de Clamart et du Plessis-Robinson ; décret 84-1241 du 24 décembre 1984 (JO du 30 décembre 1984,
  `jorf_txt/JORF_19841230_305_col.txt`, art. 3) : canton de Châtenay-Malabry (partie sud de la commune), le nord reste
  au canton de Sceaux.
- **Base** : Clamart (9588) entière au Plessis-Robinson (9232) de 1968 à 1985, sans canton de 1985 à 1998, puis 9212 /
  9232 ; Châtenay-Malabry (8777) sans fractions avant 1998, puis 9241 / 9236.
- **À inscrire** : la fraction Clamart (9212) dès 1968 et les deux fractions de 1985 à 1998 ; Châtenay-Malabry coupée dès
  le 1985-03-10.
- **Déjà écrit** (12 novembre 2026) : `92023-1968-clamart-plessis` (ancre Plessis seule, point Clamart 645475 6856105),
  `92023-1998-clamart-plessis`, `92019-1985-chatenay-sceaux`, `92019-1998-chatenay-sceaux`.

## Hauts-de-Seine : Colombes (92025)

### 235. Colombes sans appartenance avant 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : Nord(-Ouest) et Sud 1968→1998, Nord-Est 1985→1998 ; nom Colombes-Nord 1968-1985.

- **Sources** : décret du 20 juillet 1967 (JO du 22 juillet 1967, n° 9-10) : Colombes-Nord / -Sud ; décret 84-1241 (JO du
  30 décembre 1984, art. 5) : Colombes-Nord-Est détaché de Colombes-Nord (qui devient Nord-Ouest).
- **Base** : aucune appartenance cantonale de Colombes (9911) avant le 1998-03-15 ; ensuite 9214 (Nord-Ouest), 9215 (Sud),
  9242 (Nord-Est), sans nom de 1998 à 1999.
- **À inscrire** : Nord et Sud de 1968 à 1985, les trois fractions de 1985 à 1998.
- **Déjà écrit** (12 novembre 2026) : `92025-1968-nord-sud` (2 morceaux sans ancre), `92025-1985-*` (3 morceaux sans
  ancre), `92025-1998-*` (ancres Nord-Ouest 643861 6868922, Sud 645339 6869060, Nord-Est 645347 6870287).

## Hauts-de-Seine : Courbevoie (92026)

### 236. Courbevoie entière à Courbevoie-Nord de 1968 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : entière retirée (2 lignes), 2 fractions 1968→1998.

- **Source** : décret du 20 juillet 1967 (JO du 22 juillet 1967, n° 11-12) : Courbevoie-Nord / -Sud.
- **Base** : 10602 entière à 9216 (Nord) de 1968 à 1985, sans canton de 1985 à 1998, fractions 9216 / 9217 ensuite.
- **À inscrire** : la fraction Sud (9217) dès 1968 et les deux fractions de 1985 à 1998.
- **Déjà écrit** (12 novembre 2026) : `92026-1968-nord-sud` (ancre Nord seule ; point Sud 645162 6866359),
  `92026-1998-nord-sud`.

### 237. Gennevilliers coupée dès 1985, fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 2 fractions 1985→1998.

- **Source** : décret 84-1241 (JO du 30 décembre 1984, art. 1er) : Gennevilliers-Sud créé.
- **Base** : 15302 entière à 9220 jusqu'en 1985, sans canton de 1985 à 1998, puis 9220 (Nord) / 9244 (Sud).
- **À inscrire** : les deux fractions de 1985 à 1998.
- **Déjà écrit** (12 novembre 2026) : `92036-1985-nord-sud`, `92036-1998-nord-sud`.

### 238. Levallois-Perret sans appartenance avant 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 2 fractions 1968→1998.

- **Source** : décret du 20 juillet 1967 (JO du 22 juillet 1967, n° 14-15) : Levallois-Perret-Nord (avec le sud-ouest de Clichy) / -Sud.
- **Base** : aucune appartenance cantonale de Levallois-Perret (19362) avant le 1998-03-15 ; ensuite 9223 (Nord) / 9224 (Sud).
- **À inscrire** : les deux fractions dès 1968.
- **Déjà écrit** (12 novembre 2026) : `92044-1968-nord-sud` (2 morceaux sans ancre), `92044-1998-nord-sud`.

### 239. Nanterre entière à Nanterre-Sud de 1968 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : entière retirée (2 lignes), Nord et Sud(-Est) 1968→1998, Sud-Ouest 1985→1998 ; nom Nanterre-Sud 1968-1985 en sus.

- **Sources** : décret du 20 juillet 1967 (n° 1-2) : Nanterre-Nord / -Sud ; décret 84-1241 (art. 2) : Nanterre-Sud-Ouest détaché de Nanterre-Sud (qui devient Sud-Est).
- **Base** : 24555 entière à 9229 de 1968 à 1985, sans canton de 1985 à 1998, puis 9228 (Nord), 9229 (Sud-Est), 9245 (Sud-Ouest).
- **À inscrire** : la fraction Nord (9228) dès 1968 ; les trois fractions de 1985 à 1998.
- **Déjà écrit** (12 novembre 2026) : `92050-1968-nord-sud` (ancre Sud seule ; point Nord 641237 6867402), `92050-1985-*`, `92050-1998-*`.

### 240. Rueil-Malmaison entière au canton de Garches de 1968 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : entière retirée (2 lignes), 2 fractions 1968→1998.

- **Source** : décret du 20 juillet 1967 (n° 20-21) : Rueil-Malmaison coupée entre les cantons de Rueil-Malmaison et de Garches.
- **Base** : 30003 entière à 9218 (Garches) de 1968 à 1985, sans canton de 1985 à 1998, puis 9218 / 9234 (Rueil-Malmaison).
- **À inscrire** : la fraction Rueil-Malmaison (9234) dès 1968 ; les deux fractions de 1985 à 1998.
- **Déjà écrit** (12 novembre 2026) : `92063-1968-rueil-garches` (ancre Garches seule ; point Rueil 640096 6864768), `92063-1998-rueil-garches`.

## Seine-Saint-Denis

### 241. Villes coupées dès 1967, fractions en base seulement en 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 1642#9301/#9302 de 1968 au 1998-03-15. Pour Aulnay, l'atome entier 1823/9303 est retiré (2 lignes), puis 1823#9303/#9304 de 1968 au 1998.

- **Source** : décret du 20 juillet 1967 fixant les cantons de la Seine-Saint-Denis (JO du 22 juillet 1967, `jorf_txt/JORF_19670722_169_col.txt`).
- **Base** : Aubervilliers (1642) sans appartenance avant le 1998-03-15, puis 9301 (Est) / 9302 (Ouest) ; Aulnay-sous-Bois
  (1823) entière à 9303 (Nord) de 1968 à 1976, sans canton de 1976 à 1998, puis 9303 / 9304.
- **À inscrire** : les fractions dès 1968.
- **Déjà écrit** (12 novembre 2026) : `93001-1968-est-ouest` (2 morceaux sans ancre), `93001-1998-est-ouest`,
  `93005-1968-nord-sud` (ancre Nord seule ; point Sud 663180 6869960), `93005-1998-nord-sud`.

### 242. Bondy : Nord-Ouest absent de 1976 à 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 4798#9335 du 1976-03-07 au 1998-03-15. Les deux ancres Nord-Ouest sont déjà dans le CSV.

- **Sources** : décret 67-591 (n° 20-21) : Bondy coupée entre Bondy et Les Pavillons-sous-Bois ; décret 76-76 du 20 janvier 1976 (JO du 29 janvier 1976, `jorf_txt/JORF_19760129_24_col.txt`, art. 6-7) : Bondy Nord-Ouest / Bondy Sud-Est.
- **Base** : 1968-1976 juste (9308 / 9322) ; 1976-1998 : 9308 seule ; 1998 : 9308 (Sud-Est) / 9335 (Nord-Ouest).
- **À inscrire** : la fraction Nord-Ouest (9335) de 1976 à 1998.
- **Déjà écrit** (12 novembre 2026) : `93010-1968-bondy-pavillons`, `93010-1976-no-se` (ancre Sud-Est seule ; points Nord-Ouest 661967 6867609 et 661505 6865846), `93010-1998-no-se`.

### 243. Drancy entière au canton de Drancy de 1968 à 1976

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : atome entier 15963/9311 retiré (2 lignes), puis 15963#9309/#9311 de 1968 au 1998.

- **Source** : décret 67-591 (n° 22-23) : Drancy coupée entre les cantons de Drancy et du Bourget.
- **Base** : 15963 entière à 9311 de 1968 à 1976, sans canton de 1976 à 1998, puis 9311 / 9309 (Le Bourget).
- **À inscrire** : la fraction du Bourget (9309) dès 1968 ; les deux fractions de 1976 à 1998.
- **Déjà écrit** (12 novembre 2026) : `93029-1968-drancy-bourget` (ancre Drancy seule ; point Bourget 659772 6869695), `93029-1998-drancy-bourget`.

### 244. Montreuil : trois cantons dès 1968, rien en base de 1976 à 1998

- **Trié le 23 décembre 2026 — clos** : Ouest, Est et la part de Romainville de 1968 à 1976 (`villes.sql § 246`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : les trois fractions 9316/9317/9336 de 1976 à 1998. Pour 1968-1976, non : la part du canton de Romainville (unité 9325) demande la fraction 23806#9325, qui n'existe pas.

- **Sources** : décret 67-591 (n° 14-16) : Montreuil-Ouest, Montreuil-Est et une partie au canton de Romainville ; décret 76-76 (art. 4-5) : Montreuil-Nord, -Ouest, -Est (Romainville réduit à sa commune).
- **Base** : 23806 entière à 9316 (Est) de 1968 à 1976, sans canton de 1976 à 1998, puis 9316 (Est), 9317 (Ouest), 9336 (Nord).
- **À inscrire** : Ouest et la partie de Romainville de 1968 à 1976 ; les trois fractions de 1976 à 1998.
- **Déjà écrit** (12 novembre 2026) : `93048-1968-*` (ancre Est seule ; points Ouest 658308 6862073, Romainville 659026 6863595), `93048-1976-*` (3 morceaux sans ancre), `93048-1998-*`.

### 245. Pantin : Pantin-Ouest absent de 1976 à 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 26134#9338 de 1976 à 1998.

- **Sources** : décret 67-591 (n° 11-12) ; décret 76-76 (art. 2-3) : Pantin Ouest / Pantin Est.
- **Base** : 1968-1976 juste (9321 / 9323) ; 1976-1998 : 9321 seule ; 1998 : 9321 (Est) / 9338 (Ouest).
- **À inscrire** : la fraction Pantin-Ouest (9338) de 1976 à 1998.
- **Déjà écrit** (12 novembre 2026) : `93055-1968-pantin-pre`, `93055-1976-ouest-est` (ancre Est seule ; point Ouest 656442 6866041), `93055-1998-ouest-est`.

## Val-de-Marne

### 246. Alfortville coupée dès 1985, fractions en base seulement en 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 408 entière à 9401 de 1976 à 1985, puis 408#9401/#9440 de 1985 à 1994.

- **Source** : décret 84-1242 du 24 décembre 1984 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`, art. 4) : Alfortville-Sud créé, Alfortville devient Alfortville-Nord.
- **Base** : 408 entière à 9401 de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9401 (Nord) / 9440 (Sud).
- **À inscrire** : la commune entière à 9401 de 1976 à 1985, les deux fractions de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94002-1985-nord-sud` (2 morceaux sans ancre), `94002-1994-nord-sud`.

### 247. Créteil coupée dès 1976, fractions en base seulement en 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #9410 et #9436 de 1976 à 1994, #9443 de 1985 à 1994.

- **Sources** : décret 76-77 (art. 1er) : Créteil-Nord / -Sud ; décret 84-1242 (art. 5) : Créteil-Nord, -Ouest, -Sud.
- **Base** : 11051 entière à 9410 de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9410 (Nord), 9436 (Sud), 9443 (Ouest).
- **À inscrire** : Nord et Sud de 1976 à 1985, les trois fractions de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94028-1976-nord-sud`, `94028-1985-*` (morceaux sans ancre), `94028-1994-*`.

### 248. Fontenay-sous-Bois sans appartenance de 1976 à 1994

- **Trié le 23 décembre 2026 — clos** : trois parts de 1976 à 1985.
- **Écrit par `sql/villes.sql § 175` (8 décembre 2026, appliqué le même jour)** : `14286#9411`, `#9430`, `#C94-Vincennes-Fontenay-Sud` (fraction et unité créées) de 1976 à 1985. Ancres ajoutées au CSV après l'application : `14286#C94-Vincennes-Fontenay-Sud` POINT(660800 6860670).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #9411/#9430 de 1985 à 1994. Pour 1976-1985, non : il faudrait les fractions Vincennes-Fontenay-Nord et -Sud (unités non identifiées), et le régime n'est pas tracé.

- **Sources** : décret 76-77 (art. 5-6) : Fontenay-sous-Bois-Est, le reste partagé entre Vincennes-Fontenay-Nord et -Sud ; décret 84-1242 (art. 10) : Fontenay-sous-Bois-Ouest.
- **Base** : 14286 entière à 9411 de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9411 (Est) / 9430 (Ouest).
- **À inscrire** : les trois parts de 1976 à 1985, Est et Ouest de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94033-1985-est-ouest` (2 morceaux sans ancre), `94033-1994-est-ouest`. **Le 8 décembre 2026** : `94033-1976-est` (la même ligne de Fontenay-Est) et `94033-1976-vf` (rues du Berceau, de l'Ancienne-Mairie, Mauconseil, Dalayrac), 1976-03-07 → 1985-03-10, 3 morceaux sans ancre. Points pour les ancres : Fontenay-Est (`14286#9411`) POINT(662014 6861622), 310,1 ha ; Vincennes-Fontenay-Nord POINT(660457 6861478), 117,9 ha ; Vincennes-Fontenay-Sud POINT(660800 6860670), 128,4 ha. Les deux unités Vincennes-Fontenay restent à identifier ou créer (la base emploie `9430`, nommée « Fontenay-sous-Bois-Ouest », pour Vincennes-Est de 1968 à 1976 : Vincennes-Fontenay-Nord en est la suite par le décret).
- **Décidé par Adrien (8 décembre 2026)** : Vincennes-Fontenay-Nord = `9430` (suite de Vincennes-Est de 1968-1976 ; la même unité porte Fontenay-sous-Bois-Ouest à partir de 1985). Vincennes-Fontenay-Sud : unité à créer. Ancre `14286#9430` 1976-1985 POINT(660457 6861478) déjà écrite, et l'ancre Fontenay-Ouest datée dès le 1985-03-10 (sans date, elle tombait en 1980 dans le morceau Sud). Reste à poser, une fois l'unité créée : `14286#<V-F-Sud>` POINT(660800 6860670) ; `14286#9411` (Est) est déjà juste.

### 249. Ivry-sur-Seine sans appartenance avant 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #9413/#9414 de 1968 à 1994.

- **Source** : décret 67-592 (n° 10-11) : Ivry-sur-Seine-Est / -Ouest.
- **Base** : aucune appartenance d'Ivry (17684) avant le 1994-03-20, puis 9413 (Est) / 9414 (Ouest).
- **À inscrire** : les deux fractions dès 1968.
- **Déjà écrit** (12 novembre 2026) : `94041-1968-est-ouest` (2 morceaux sans ancre), `94041-1994-est-ouest`.

### 250. Saint-Maur-des-Fossés entière au canton de Bonneuil de 1968 à 1976

- **Trié le 23 décembre 2026 — clos** : complet depuis `180`.
- **Inscrit par `sql/180` (9 décembre 2026)** : fraction `33527#9403` créée (`181`), trois fractions de 1968 à 1985, ancre datée.

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #9423/#9424/#9445 de 1985 à 1994. Pour 1968-1985, non : la fraction 33527#9403 (Bonneuil) n'existe pas. Ouest et Centre ne sont pas posés seuls, sinon ils doubleraient l'atome entier à 9403.

- **Sources** : décret 67-592 (n° 19-21) : Saint-Maur-Ouest, -Centre et partie sud-est au canton de Bonneuil-sur-Marne ; décret 84-1242 (art. 8) : cette partie forme le canton de Saint-Maur-La Varenne.
- **Base** : 33527 entière à 9403 (Bonneuil) de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9423 (Centre), 9424 (Ouest), 9445 (La Varenne).
- **À inscrire** : Ouest et Centre dès 1968 ; les trois parts de 1976 à 1994 (Bonneuil jusqu'en 1985, La Varenne ensuite).
- **Déjà écrit** (12 novembre 2026) : `94068-1968-*` (3 morceaux sans ancre : la fraction 33527#9403 n'existe pas, l'ancre posée le 12 novembre a été retirée le 14 ; points Bonneuil 663799 6854857, Centre 662528 6855367, Ouest 662075 6856290), `94068-1994-*`. Ces lignes couvrent déjà 1976-1985 (le décret 76-77 ne touche pas Saint-Maur) : seules manquent les fractions.

### 251. Villejuif sans appartenance de 1976 à 1994

- **Trié le 23 décembre 2026 — clos** : quatre parts de 1976 à 1985.
- **Écrit par `sql/villes.sql § 175` (8 décembre 2026, appliqué le même jour)** : `40231#9427`, `#9412`, `#9416`, `#9414` (trois fractions créées) de 1976 à 1985 ; l'ancre `40231#9427` sans date tombe déjà dans la bonne part en 1980. Ancres ajoutées au CSV après l'application : `40231#9412` POINT(652311 6854172), `40231#9416` POINT(653197 6855937), `40231#9414` POINT(653607 6855970).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #9427/#9448 de 1985 à 1994. Pour 1976-1985, non : quatre parts, dont trois fractions absentes (#9416, #9412, #9414), et le régime n'est pas tracé.

- **Sources** : décret 76-77 (art. 2) : Villejuif partagée entre les cantons de Villejuif, du Kremlin-Bicêtre, de L'Haÿ-les-Roses et d'Ivry-sur-Seine-Ouest ; décret 84-1242 (art. 3) : Villejuif-Est / -Ouest.
- **Base** : 40231 entière à 9427 de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9427 (Est) / 9448 (Ouest).
- **À inscrire** : les quatre parts de 1976 à 1985, Est et Ouest de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94076-1985-est-ouest` (2 morceaux sans ancre), `94076-1994-est-ouest`. **Le 8 décembre 2026** : `94076-1976-nord`, `94076-1976-kb-ivry`, `94076-1976-hay`, 1976-03-07 → 1985-03-10, 4 morceaux sans ancre. Points pour les ancres : Villejuif (`40231#9427`) POINT(652996 6854734), 354,9 ha ; L'Haÿ-les-Roses (`40231#9412`) POINT(652311 6854172), 71,6 ha ; Le Kremlin-Bicêtre (`40231#9416`) POINT(653197 6855937), 59,3 ha ; Ivry-sur-Seine-Ouest (`40231#9414`) POINT(653607 6855970), 42,4 ha.

### 252. Villeneuve-Saint-Georges sans appartenance de 1976 à 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 40371 entière à 9429 de 1976 à 1985, puis #9429/#9447 de 1985 à 1994.

- **Source** : décret 84-1242 (art. 6) : une partie de Villeneuve-Saint-Georges au canton de Valenton.
- **Base** : 40371 entière à 9429 de 1968 à 1976, sans canton de 1976 au 1994-03-20, puis 9429 / 9447 (Valenton).
- **À inscrire** : la commune entière à 9429 de 1976 à 1985, les deux fractions de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94078-1985-vsg-valenton` (2 morceaux sans ancre), `94078-1994-vsg-valenton`.

### 253. Vincennes-Est absent de 1976 à 1994

- **Trié le 23 décembre 2026 — clos** : trois parts de 1976 à 1985.
- **Écrit par `sql/villes.sql § 175` (8 décembre 2026, appliqué le même jour)** : `40749#9430`, `#C94-Vincennes-Fontenay-Sud` (fraction créée) de 1976 à 1985 ; noms de `9430` : Vincennes-Est 1968-1976, Vincennes-Fontenay-Nord 1976-1985. Ancres ajoutées au CSV après l'application : `40749#C94-Vincennes-Fontenay-Sud` POINT(659421 6860966).

- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #9439 de 1985 à 1994. Pour 1976-1985, non : les fractions Vincennes-Fontenay-Nord et -Sud n'existent pas.

- **Sources** : décret 67-592 (n° 26-27) ; décret 76-77 (art. 5-6) : partie est partagée entre Vincennes-Fontenay-Nord et -Sud ; décret 84-1242 (art. 10) : Vincennes-Est rétabli.
- **Base** : 9430 (Est) / 9431 (Ouest) de 1968 à 1976 ; 9431 seule de 1976 à 1994 ; 9431 / 9439 (Est) ensuite.
- **À inscrire** : les parts Vincennes-Fontenay-Nord et -Sud de 1976 à 1985, Vincennes-Est de 1985 à 1994.
- **Déjà écrit** (12 novembre 2026) : `94080-1968-est-ouest`, `94080-1976-est-ouest` (ancre Ouest seule), `94080-1994-est-ouest`. **Le 8 décembre 2026** : `94080-1976-vf` (rues Diderot, de la Jarry, de la Liberté, avenue de Vorges, rue de Fontenay), 1976-03-07 → 1985-03-10, 3 morceaux, ancre Ouest seule. Points pour les ancres : Vincennes-Fontenay-Nord POINT(658998 6861325), 43,0 ha ; Vincennes-Fontenay-Sud POINT(659421 6860966), 56,2 ha (mêmes unités qu'au § 248).
- **Décidé par Adrien (8 décembre 2026)** : Vincennes-Fontenay-Nord = `9430`, Vincennes-Fontenay-Sud à créer (§ 248). Ancre `40749#9430` 1976-1985 POINT(658998 6861325) déjà écrite, et l'ancre Vincennes-Est 1968-1976 datée jusqu'au 1976-03-07 (sans date, elle tombait en 1980 dans le morceau Sud). Reste à poser : `40749#<V-F-Sud>` POINT(659421 6860966).

### 254. Vitry-sur-Seine-Nord absent de 1985 à 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #9449 de 1985 à 1994. L'ancre `40890#9449` est déjà dans le CSV (non datée), donc rien à ajouter.

- **Sources** : décret 67-592 (n° 12-13) : Est / Ouest ; décret 76-77 (art. 4) : nouvelle limite Est / Ouest ; décret 84-1242 du 24 décembre 1984 (art. 3, JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt` l. 15789-15821) : Est, Ouest et Nord.
- **Base** : 40890#9432 (Est) et #9433 (Ouest) du 1968-01-01 au 2013-01-01 ; #9449 (Nord) seulement à partir du 1994-03-20.
- **À inscrire** : la fraction Vitry-sur-Seine-Nord (9449) de 1985-03-10 à 1994-03-20, ancre prête : `40890#9449=POINT(655136 6855606)`.
- **Déjà écrit** (12 novembre 2026, file d'écriture 97) : `94081-1967-est-ouest`, `94081-1976-est-ouest`, `94081-1985-est` et `94081-1985-ouest-nord` (3 morceaux, Nord sans ancre, `--vides-admis 1`), `94081-1994-est` et `94081-1994-ouest-nord`.

### 255. Argenteuil sans appartenance de 1964 à 1985

- **Trié le 23 décembre 2026 — clos** : deux cantons de 1964 à 1968, trois ensuite.
- **Inscrit par `sql/182` (9 décembre 2026)** pour 1968-1985 : Nord 1968 / Est 1976 = 9502, Centre = 9501, part de Bezons = 9504 (`1196#9504` créée par `181`), par mesure des morceaux ; ancres de 1985 datées. Reste 1964-1968 (non tracé).

- **Non inscrit par `144` (15 novembre 2026)** : 1964-1968 demande des fractions vers C78-Argenteuil-Nord/-Sud, qui n'existent pas. 1968-1985 demande 1196#9504 (part du canton de Bezons / Argenteuil-Bezons), qui n'existe pas non plus. Voir la correspondance probable des codes plus bas.

- **Sources** : décret du 28 janvier 1964 (Seine-et-Oise, JO du 30 janvier 1964, `jorf_txt/JORF_19640130_25_col.txt` l. 2042-2058, art. 14) : Argenteuil-Nord / Argenteuil-Sud (avec Bezons) ; décret 67-593 du 20 juillet 1967 (n° 14-16) : Argenteuil-Nord, Argenteuil-Centre et une part d'Argenteuil au canton de Bezons ; décret 76-78 du 22 janvier 1976 (art. 9) : Argenteuil-Est (ex-Nord), Argenteuil-Centre, Argenteuil-Bezons ; décret 85-153 du 31 janvier 1985 (art. 1er) : Nord, Est, Ouest (Bezons redevient la seule commune de Bezons).
- **Base** : atome 1196 entier à 7801 (Argenteuil) jusqu'au 1964-03-08, puis aucun canton jusqu'au 1985-03-10 ; ensuite 1196#9501 (Nord), #9502 (Est), #9536 (Ouest).
- **À inscrire** : 1964-1968 deux fractions (Nord, Sud) ; 1968-1976 trois fractions (Nord, Centre, part du canton de Bezons) ; 1976-1985 trois fractions (Est, Centre, part d'Argenteuil-Bezons). Points pour les ancres : 1968-1976 Nord POINT(644537 6873312), Centre POINT(645161 6872115), Bezons POINT(643458 6871389) ; 1976-1985 Est POINT(646151 6872621), Centre POINT(643434 6873064), Bezons POINT(643284 6871153).
- **Déjà écrit** (12 novembre 2026, file d'écriture 98) : `95018-1967-nord` et `95018-1967-bezons`, `95018-1976-est` et `95018-1976-bezons` (3 morceaux sans ancre), `95018-1985-est` et `95018-1985-nord` (3 ancres). Le régime 1964-1968 n'est pas tracé (voir `cartes/sorties/decoupes/95018_argenteuil/ETAT.md`).

### 256. Cergy sans appartenance de 1976 à 1985

- **Trié le 23 décembre 2026 — clos** : complet depuis `179`.
- **Inscrit par `sql/179` (9 décembre 2026)** : canton de Cergy = 9539 (l'Hautil), Cergy et six communes de 1976 à 1985.

- **Non inscrit par `144` (15 novembre 2026)** : arbitrage, voir les surprises : l'unité « à créer » existe probablement déjà (9529).

- **Sources** : décret 76-78 du 22 janvier 1976 (Val-d'Oise, JO du 29 janvier 1976 p. 724, `jorf_txt/JORF_19760129_24_col.txt` l. 604-606, art. 1er) : Cergy, Neuville-sur-Oise, Boisemont, Menucourt, Jouy-le-Moutier, Courdimanche et Vauréal forment le nouveau canton de Cergy ; décret 85-153 (art. 5) : Cergy-Nord / Cergy-Sud.
- **Base** : atome 7488 entier à 9519 (Pontoise) jusqu'au 1976-03-07, sans canton du 1976-03-07 au 1985-03-10, puis 7488#9529 (Nord) / #9537 (Sud).
- **À inscrire** : la commune entière au canton de Cergy (unité à créer) de 1976-03-07 à 1985-03-10 ; pas de ligne à tracer.
- **Déjà écrit** (12 novembre 2026, file d'écriture 99) : `95127-1985-nord-sud`.

### 257. Garges-lès-Gonesse sans appartenance de 1976 à 1985

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : 15089 entière à 9512 de 1976 à 1985 ; nom « Garges-lès-Gonesse » pour 9512 sur [1968-01-01, 1985-03-10).

- **Sources** : décret 76-78 du 22 janvier 1976 (Val-d'Oise, art. 6, `jorf_txt/JORF_19760129_24_col.txt` l. 651-656) : le canton de Garges-lès-Gonesse comprend les communes de Garges-lès-Gonesse et Bonneuil-en-France ; décret 85-153 (art. 3) : Garges-lès-Gonesse-Est (avec Bonneuil) / -Ouest.
- **Base** : atome 15089 entier à 9512 (nommée « Garges-lès-Gonesse-Ouest ») de 1968 à 1976, sans canton du 1976-03-07 au 1985-03-10, puis 15089#9512 (Ouest) / #9538 (Est).
- **À inscrire** : la commune entière à 9512 de 1976-03-07 à 1985-03-10 (pas de ligne à tracer) ; le nom de 9512 avant 1985 est « Garges-lès-Gonesse ».
- **Déjà écrit** (14 novembre 2026) : `95268-1985-est-ouest`.

### 258. Pau sans fraction de 1973 à 1982 ; noms des fractions avant 1999

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #6430 (I-Centre), #6431 (II-Est), #6447 (III-Sud), #6448 (IV-Ouest) et #6446 (Jurançon) de 1973 à 1982. Les codes sont tirés des communes rurales de 1973 déjà en base, toutes cohérentes. Six noms 1982-1999 posés. Les noms 1973-1982 (Pau-I-Centre…) ne sont pas demandés.

- **Sources** : décret 73-669 du 13 juillet 1973, art. 1er (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164_col.txt` l. 2800-2860) : Pau-I-Centre, -II-Est, -III-Sud, -IV-Ouest et part au canton de Jurançon ; décret 82-95 du 27 janvier 1982, art. 1er (JO du 28 janvier 1982, `jorf_txt/JORF_19820128_23_col.txt` l. 495-526) : Pau-Centre, -Est, -Nord.
- **Base** : 26299 entier à Pau-Ouest de 1968 à 1973, aucune fraction de 1973 au 1982-03-14 ; de 1982 à 2013 : #6430, #6431, #6446, #6447, #6448, #6449, nommées Pau-Centre, Pau-Est, Jurançon, Pau-Sud, Pau-Ouest, Pau-Nord seulement à partir de 1999 (avant : nom de circonscription).
- **À inscrire** : les cinq fractions de 1973 à 1982 ; les noms des six fractions de 1982 à 1999.
- **Déjà écrit** (14 novembre 2026) : `64445-1982-*` (9 lignes, limites d'IRIS nommés d'après les cantons, ancres de 1999) ; `64445-1973-*` (7 lignes, 5 morceaux sans ancre ; points Est POINT(428010 6253742), Centre POINT(426845 6250793), Sud POINT(428300 6250402), Ouest POINT(425746 6250323), Jurançon POINT(425530 6249575)).

### 259. Champigny-sur-Marne sans fraction de 1968 à 1994

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #9404/#9406/#9435 de 1976 à 1994, #9441 de 1985 à 1994. Les ancres non datées découpent juste en 1976 : les trois points de 1976 tombent dans le bon morceau.

- **Sources** : décret 67-592 (n° 30-32) : centre au canton de Champigny, parts aux cantons de Joinville et de Bry ; décret 76-77 (art. 7-8) : part de Bry, Ouest, Est ; décret 84-1242 (art. 9) : Centre, Est, Ouest, part de Bry.
- **Base** : fractions 7959#9404 (Bry), #9406 (Ouest), #9435 (Est), #9441 (Centre) seulement à partir du 1994-03-20.
- **À inscrire** : 1976-1985 trois fractions (Bry, Ouest, Est) ; 1985-1994 les quatre fractions de 1994. Points pour les ancres : 1976-1985 Bry POINT(662859 6858621), Ouest POINT(663620 6857357), Est POINT(666057 6857281).
- **Déjà écrit** (14 novembre 2026) : `94017-1976-*` (3 morceaux sans ancre), `94017-1985-*` (4 morceaux sans ancre), `94017-1994-*` (4 ancres) ; `94017-1967-*` (3 morceaux sans ancre ; points Champigny POINT(665765 6857203), Bry POINT(662744 6858344), Joinville POINT(662705 6857366)).

### 260. La Seyne-sur-Mer sans fraction de 1973 à 1998

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #8324/#8338 de 1973 à 1998, plus deux compléments : Saint-Mandrier (N83153) posé à 8338, et Six-Fours (36420) passé de 8324 à 8340, de 1973 à 1998 (73-771 art. 3).

- **Source** : décret 73-771 du 2 août 1973 (JO du 4 août 1973, `jorf_txt/JORF_19730804_180_col.txt` l. 3509-3541) : canton de La Seyne (partie nord) et canton de Saint-Mandrier (le reste).
- **Base** : 36275 au canton de La Seyne jusqu'au 1973-09-23, rien de 1973 à 1998, puis 36275#8324 (La Seyne) et #8338 (Saint-Mandrier).
- **À inscrire** : les deux fractions de 1973-09-23 à 1998-03-15 (points : La Seyne POINT(933811 6227311), Saint-Mandrier POINT(933941 6224093)).
- **Déjà écrit** (14 novembre 2026) : `83126-1973-nord-sud` (2 morceaux sans ancre), `83126-1998-nord-sud`.

### 261. Biarritz sans fraction de 1973 à 1982

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #6408/#6444 de 1973 à 1982.

- **Source** : décret 73-669 du 13 juillet 1973, art. 3 (JO du 17 juillet 1973) : Biarritz-Ouest / Biarritz-Est ; inchangés en 1982.
- **Base** : atome 4174 au canton de Biarritz (6408) jusqu'au 1973-09-23, sans canton jusqu'au 1982-03-14, puis #6408 (Est, nommée « Biarritz » avant 1999) et #6444 (Ouest).
- **À inscrire** : les deux fractions de 1973-09-23 à 1982-03-14 (points : Ouest POINT(331146 6274913), Est POINT(331849 6273705)).
- **Déjà écrit** (14 novembre 2026) : `64122-1973-ouest-est` (2 morceaux sans ancre), `64122-1982-ouest-est`.

## Bas-Rhin : Strasbourg (67482)

### 262. Strasbourg : huit cantons dès 1962, dix dès 1973, la base ne les a qu'en 1992

- **Trié le 23 décembre 2026 — clos** : quatre cantons dès 1941, huit en 1962, dix en 1973 (`§ 224`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : 1973-1992 posé : 6727, 6728, 6736, 6737, 6738, 6740, 6741. Les fractions 6729, 6730 et 6739 y sont déjà. Noms « Strasbourg 1er…4e Canton » pour 6727-6730 sur [1973-09-23, 1999-01-01). Non pour 1962-1973 : date de départ incertaine (1964 ?), les lignes 6721, 6731 et 6736 de 1968-1973 sont à expliquer, et l'absence d'Est et de Nord de 1941 à 1962 reste à vérifier. L'« écart à expliquer » (un décret modificatif possible) reste ouvert.

- **Sources** : décret du 22 janvier 1962 (JO du 27 janvier 1962 p. 918, `jorf_txt/JORF_19620127_22_col.txt` l. 898-990) : les
  quatre cantons de Strasbourg (Est, Nord, Ouest, Sud) remplacés par les cantons 1 à 8 ; décret 73-670 du 13 juillet 1973,
  art. 5 et 6 (JO du 17 juillet 1973, `jorf_txt/JORF_19730717_164_col.txt` l. 2971-2998) : cantons 9 (pris au 6) et 10 (pris au
  7 et au 8). Aucun texte ultérieur trouvé jusqu'en 2015.
- **Base** : fractions Est, Nord, Ouest, Sud (6727 à 6730) de 1815 à 1941 ; Ouest et Sud seuls de 1941 à 1968 ; Ouest, Sud et
  « 8e canton » (6739) de 1968 au 1992-03-22 ; les dix fractions (6727 à 6730 nommées Est / Nord / Ouest / Sud jusqu'en 1999,
  puis 1er à 4e ; 6736 à 6741 = 5e à 10e) seulement à partir du 1992-03-22.
- **À inscrire** : 1) les huit cantons 1 à 8 du 1962 (cantonales de 1964 ?) au 1973-09-23 ; 2) les dix cantons du 1973-09-23 au
  1992-03-22 ; 3) les noms 1er à 4e canton (6727 à 6730) de 1962 à 1999 à la place de Est / Nord / Ouest / Sud ; 4) vérifier
  l'absence d'Est et de Nord de 1941 à 1962.
- **Déjà écrit** (15 novembre 2026) : `67482-1992-*` (dix lignes A, W, H, K, V, C, M, S78, S69, S810 ; ancres 6727 POINT(1050055
  6842701), 6728 POINT(1049291 6841641), 6729 POINT(1051361 6841560), 6730 POINT(1051957 6842584), 6736 POINT(1054071 6846061),
  6737 POINT(1047510 6842937), 6738 POINT(1050259 6839134), 6739 POINT(1051666 6840433), 6740 POINT(1047326 6840570), 6741
  POINT(1052781 6837677)). Les mêmes lignes valent depuis 1973 ; pour 1962-1973, ôter S69 et S810 (8 morceaux).
- **Écart à expliquer** : les populations 2011 du 7e (25 534), du 8e (27 758) et du 10e (26 173) ne s'accordent pas avec le texte
  de 1973 (IRIS 2012 : 32 077, 17 191, 29 745) ; un décret modificatif non trouvé pourrait avoir rendu au 8e Neudorf Est Sud et
  Centre-Est (pris au 10e) et Neudorf Sud Sud et Sud Sud-Ouest (pris au 7e).

## Somme : Amiens (80021)

### 263. Amiens : rien de 1941 à 1985

- **Trié le 23 décembre 2026 — clos** : quatre cantons de 1941 à 1973, sept ensuite, huit en 1985 (`§ 224`).
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : de 1973 à 1985 : les sept fractions I-VII sont posées : 8007, 8008, 8009, 8010, 8042, 8043, 8044 ; Dreuil-lès-Amiens et Saveuse sont posées à 8007 ; 6 unite selon le décret : Allonville et Poulainville vers 8008, Cagny vers 8042, Camon et Longueau vers 8010, Pont-de-Metz vers 8044 ; une ancre datée pour #8044 ; 1941-1973 : non, texte non cherché.

- **Sources** : décret 73-674 du 13 juillet 1973, art. 1er (JO du 17 juillet 1973 p. 7715-7716,
  `jorf_txt/JORF_19730717_164_col.txt` l. 3225-3340) : Amiens-I-Ouest à VII-Sud-Ouest ; décret de janvier 1985 (JO du
  23 janvier 1985 p. 933-934, `jorf_txt/JORF_19850123_19_col.txt` l. 3686-3711) : Fossé-Mancel (I → VII), CD 7 / rue
  Saint-Fuscien / rue Paul-Sautai (V → VI), création d'Amiens-VIII-Nord.
- **Base** : aucune appartenance cantonale d'Amiens de 1941 au 1985-03-10 ; huit fractions 659#8007 à #8010 et #8042 à #8045
  à partir du 1985-03-10 (noms Amiens-1 à -4 sans direction jusqu'en 1999).
- **À inscrire** : les sept cantons I à VII du 1973-09-23 au 1985-03-10 (avec leurs communes rurales : Dreuil-lès-Amiens et
  Saveuse au I ; Allonville, Argœuves, Poulainville, Saint-Sauveur au II ; Rivery au III ; Camon et Longueau au IV ; Cagny au V ;
  Pont-de-Metz au VII) ; avant 1973, les cantons d'Amiens de 1941 à 1973 (texte non cherché).
- **Déjà écrit** (15 novembre 2026) : `80021-1973-*` (onze lignes, 7 morceaux sans ancre : II POINT(648870 6980884), I
  POINT(646656 6978121), V POINT(650769 6974991), III POINT(650423 6978598), VI POINT(648808 6975733), VII POINT(648141 6976341), IV
  POINT(651810 6976032)) et `80021-1985-*` (douze lignes, 8 ancres). Le Fossé-Mancel est lu comme la Basse Selle (à confirmer).

## Territoire de Belfort : Belfort (90010)

### 264. Belfort : quatre cantons dès 1967, cinq dès 1982, la base ne les a qu'en 1985

- **Trié le 23 décembre 2026 — clos** : complet depuis `§ 231`.
- **Complété le 22 décembre 2026** : Nord et Ouest de 1967 à 1982, `villes.sql § 231`.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #9008/#9009/#9014 du 1982-03-14 au 1985-03-10 ; nom « Belfort-Centre » pour 9001 sur [1967-09-24, 1999-01-01). Non pour Nord et Ouest de 1967 à 1982 : la ligne n'est pas tracée, et la base contredit l'entrée (voir les surprises).

- **Sources** : décret du 10 août 1967 (JO du 10 août 1967, `jorf_txt/JORF_19670810_185_col.txt`) : Centre, Est, Ouest, Nord ;
  décret 82-85 du 25 janvier 1982 (JO du 26 janvier 1982, `jorf_txt/JORF_19820126_21_col.txt`) : Centre redéfini, Ouest divisé
  en Ouest-I et Ouest-II.
- **Base** : 3469#9001 (« Belfort », Centre) et #9007 (Est) de 1970 à 1985 ; Centre, Est, Nord (#9008), Ouest (#9009), Sud
  (#9014) à partir du 1985-03-10.
- **À inscrire** : Nord et Ouest de 1967 (cantonales) au 1982-03-14 ; les cinq cantons dès le 1982-03-14 (Ouest-I = #9009,
  Ouest-II = #9014) ; nom Belfort-Centre pour #9001 avant 1999.
- **Déjà écrit** (15 novembre 2026) : `90010-1985-*` (lignes NC, CE, NO, OO, FER ; ancres #9001 POINT(989311 6734050), #9007
  POINT(990739 6733983), #9008 POINT(987046 6735859), #9009 POINT(988143 6733777), #9014 POINT(988986 6732402)).
- **Écrit le 15 décembre 2026** : `90010-1967-*` (NC, CE, NO reprises de 1982 ; FERS et FERN, la voie ferrée coupée à la rue
  Michelet ; HATRY, rue du Fort-Hatry, boulevard Dubail, avenue Leclerc, rue Michelet), du 1967-09-24 au 1982-03-14, quatre
  morceaux dont deux sans fraction en base (`--vides-admis 2`). Le « quartier Hatry » est le domaine du fort, à l'OUEST de la
  voie ferrée (et non à l'est, comme le disaient l'entrée et les notes de 1982) : il va à l'Ouest, et le Centre garde le
  triangle de 6,2 ha entre le boulevard Dubail et la voie. Les ancres non datées #9008 et #9009 tombent déjà dans le Nord
  (582,1 ha) et l'Ouest (425,9 ha) de 1967 : il suffira d'inscrire les appartenances de #9008 et #9009 du 1967-09-24 au
  1982-03-14 (et de rejouer `98`) pour que la ville soit coupée en quatre.

## Moselle : Saint-Avold (57606)

### 265. Saint-Avold : sans canton de 1973 à 1992, deux fractions dès 1985

- **Trié le 23 décembre 2026 — clos** : ville entière à 5727 de 1973 à 1985, puis deux fractions.
- **Inscrit en partie par `sql/villes.sql § 144` (15 novembre 2026)** : #5727/#5749 de 1985 à 1992, plus en complément les 5 communes de Saint-Avold-II. Non pour 1973-1985 : texte de 1973 à chercher. Le décret 84-1235 art. 3 remplace « les cantons de Freyming-Merlebach et de Saint-Avold », ce qui suggère la ville entière à 5727, sans le prouver.

- **Source** : décret 84-1235 du 24 décembre 1984, art. 3 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`
  l. 15189-15209) : Saint-Avold-I (+ Altviller, Diesen, Folschviller, Porcelette, Valmont) au sud-ouest de l'ancienne voie
  romaine en forêt de Zang ; Saint-Avold-II (+ Carling, Hombourg-Haut, L'Hôpital, Lachambre, Macheren).
- **Base** : 30616 au canton de Saint-Avold jusqu'au 1973-09-23, sans canton jusqu'au 1992-03-22, puis #5727 (I) et #5749 (II).
- **À inscrire** : Saint-Avold de 1973 à 1985 (canton de Saint-Avold, texte de 1973 à chercher) ; les deux fractions du
  1985-03-10 au 1992-03-22.
- **Déjà écrit** (15 novembre 2026) : `57606-1985-zang` (2 morceaux sans ancre : I POINT(971684 6897675), II POINT(974126 6901466))
  et `57606-1992-zang` (2 ancres). La voie romaine est approchée par la limite IRIS Cité Arcadia / ZAC Nord (à confirmer).

## Moselle : Forbach (57227)

### 266. Forbach : deux fractions dès 1985, la base ne les a qu'en 1992

- **Inscrit par `sql/villes.sql § 144` (15 novembre 2026)** : #5712/#5751 de 1985 à 1992, plus en complément les 7 communes du canton de Stiring-Wendel.

- **Source** : décret 84-1235 du 24 décembre 1984, art. 2 (JO du 30 décembre 1984, `jorf_txt/JORF_19841230_305_col.txt`
  l. 15168-15180) : la portion nord de Forbach (CD 32 B, voie ferrée du puits Simon, chemin du château d'eau) au canton de
  Stiring-Wendel.
- **Base** : 14339#5712 (Forbach) et #5751 (Stiring-Wendel) à partir du 1992-03-22 seulement.
- **À inscrire** : les deux fractions du 1985-03-10 au 1992-03-22.
- **Déjà écrit** (15 novembre 2026) : `57227-1985-nord` (2 morceaux sans ancre : Forbach POINT(983726 6905813), Stiring-Wendel
  POINT(983697 6907801)) et `57227-1992-nord` (2 ancres). Ligne schématique (aucun logement au nord, population légale nulle).

## Dunkerque (59183)

### 267. Dunkerque : l'atome entier en double de 1968 à 1982 ; Petite-Synthe ; 1982-2013 non tracé

- **Trié le 23 décembre 2026 — clos** : quatre cantons dès 1982 ; `12297#5926` sans circonscription de 1986 à 1994, laissé exprès.
- **Inscrit en partie par `sql/villes.sql § 167` (1er décembre 2026)** : l'atome entier `12297` retiré de 5925 et de 59-11@1958 de 1968 au 1982-03-14 (doublon des fractions). Petite-Synthe garde son appartenance (règle de l'entrée 78). Reste : 1982-2013 non tracé.

- **Sources** : arrêté du 15 vendémiaire an X (Bulletin des lois III, B. 111, n° 898 ; Rondonneau t. 8, p. 398, image
  `cartes/sorties/decoupes/59183_dunkerque/rondonneau_t8_p398.jpg`) ; plans Est / Ouest coloriés par le Service commun des
  archives de Dunkerque d'après les recensements de 1851 et 1936 (envoi du 30 novembre 2026,
  `sources/archives_municipales/dunkerque/`) ; décret 82-128 (JO du 5 février 1982, `jorf_txt/JORF_19820205_30_col.txt`
  l. 439-519 ; `ETAT.md` le dit absent à tort).
- **Écrit le 30 novembre 2026** : `59183-1801` (1801-10-07 → 1875-02-03, texte), `59183-1875` (→ 1971-01-01, plan de 1936,
  source `main`), `59183-1971` (→ 1982-03-14, prolongée par l'ancienne limite Dunkerque / Rosendaël, hypothèse) ; ancres
  datées Est `12297#5925=POINT(656500 7104700)`, Ouest `#5926=POINT(656100 7103650)`. Fichiers : `cartes/sorties/decoupes/59183_dunkerque/`.
- **Base** :
  - l'atome entier `12297` est à Dunkerque-Est (5925) de 1968 au 1982-03-14, en même temps que les fractions `#5925` et
    `#5926` : il semble compté deux fois ;
  - Petite-Synthe (`36956`, fusion au 1er janvier 1972, ANR close en 1971) reste à Dunkerque-Ouest jusqu'au 1982-03-14,
    alors que la cible de Dunkerque la contient dès 1971.
- **Non tracé** : 1982-2013, quatre fractions (`#5925`, `#5926`, `#5972` Coudekerque-Branche, `#5973` Grande-Synthe) sur
  le décret 82-128 ; la « fixation des limites de Dunkerque-Ouest » du 20 avril 1854 (`chronologie_cantonale.csv`) et la
  loi du 3 février 1875 (plan annexé non publié) ne sont pas lues : la ligne de 1936 est posée dès 1875 par déduction.

## Saint-Omer (62765)

### 268. Saint-Omer : la fraction d'Arques dès 1985

- **Inscrit par `sql/villes.sql § 167` (1er décembre 2026)** : `33826#6262` en 6262 du 1985-03-10 au 1992-03-22 et en 62-08@1958 jusqu'au 1986-11-24 ; nom Arques de 1985 à 1999. Entrée close.

- **Sources** : arrêté du 9 brumaire an X (Bulletin des lois III, B. 131, n° 1013 ; Rondonneau t. 8, p. 516) ;
  décret 84-1236 du 24 décembre 1984, art. 5 (JO du 30 décembre 1984) : canton d'Arques avec « la portion de
  territoire de la commune de Saint-Omer située à l'est du canal de Neuffossé et du canal de l'Aa », prise au Sud.
- **Base** : `33826#6241` (Nord) et `#6242` (Sud) de 1815 à 2013 ; `#6262` (Arques) seulement à partir du 1992-03-22.
- **À inscrire** : `#6262` (Arques) du 1985-03-10 au 1992-03-22 ; Sud réduit d'autant.
- **Déjà écrit** (1er décembre 2026) : `62765-1801-ns` (an X, 1801-10-31 → 2013-01-01, ancres datées Nord POINT(646800 7075500),
  Sud POINT(647400 7072600)) et `62765-1985-arques` (l'Aa, 1985-03-10 → 2013-01-01, ancre datée Arques POINT(649000 7074500)).
  De 1985 à 1992, le morceau d'Arques (environ 900 ha) n'a pas de fraction en base : AIRE PERDUE au tirage.
  Fichiers : `cartes/sorties/decoupes/62765_saint-omer/`.

## Nancy 1973 (54395)

### 269. Nancy 1973-2013 : écrit ; populations INSEE contraires au texte au Sud et à l'Est

- **Écrit le 1er décembre 2026** : `54395-1973-NO`, `-NE`, `-EO`, `-OS`, `-SE` (décret 73-768, art. 3, JO du 4 août 1973),
  1973-09-23 → 2013-01-01, ancres datées Nord POINT(933300 6849300), Ouest POINT(933000 6848000), Est POINT(935000 6848000),
  Sud POINT(934500 6846700). Géométrie reprise des lignes 1801-1973 (Gaudillère), corrigée au nord-est (pont de Malzéville)
  et au sud-est (n° 108 du boulevard Lobau). Fichiers : `cartes/sorties/decoupes/54395_nancy/1973/`.
- **À vérifier** : l'INSEE compte 27 787 habitants à l'Est et 23 109 au Sud (2011) ; la lettre du texte donne, par les IRIS
  2012, 16 065 et 33 495. L'écart (environ 11 000) correspond aux IRIS René-II Bonsecours, Pichon Place des Vosges, Lionnois
  Hôpital, moitié d'Olry Lobau et Prouvé République. Le plan des lieux du décret (préfecture) trancherait.

## Sens (89387) et Auxerre (89024)

### 270. Sens et Auxerre : la base n'a pas les cantons de 1973 avant 1992

- **Inscrit par `sql/villes.sql § 167` (1er décembre 2026)** : `36018#8940` (Sens-Sud-Est) et `2069#8938` (Auxerre-Sud-Ouest) du 1973-09-23 au 1992-03-22, avec 89-03@1958 et 89-01@1958 jusqu'au 1986-11-24 ; l'atome entier `36018` retiré de Sens-Nord et de 89-03@1958 (1968-1973) ; noms Sens-Nord-Est, Sens-Ouest, Sens-Sud-Est, Auxerre-Nord-Ouest, Auxerre-Sud-Ouest de 1973 à 1999, et Sens-Nord, Sens-Sud, Auxerre-Ouest de 1941 à 1973. Reste : le décret de l'an XII (côté de la Rivière et des Fontaines à Auxerre).

- **Sources** : arrêté du 29 thermidor an XI (17 août 1803, Bulletin des lois an XI n° 314 bis, Gallica
  `bpt6k6543685m/f1011`, texte transmis par Adrien le 1er décembre 2026) qui scinde Sens en Nord / Sud (la route de Paris à
  Lyon) et Auxerre en Est / Ouest (l'Yonne, et en ville les divisions de la Rivière et des Fontaines de 1790) ; délibération
  municipale d'Auxerre du 30 novembre 1790 (Bulletin de la Société des sciences de l'Yonne, t. 45, p. 531) ; décret du
  11 thermidor an XII (limites Auxerre-Est / Ouest, titre seul au Bulletin, non lu) ; décret 73-774 du 2 août 1973 (Sens-Nord
  en Nord-Est / Sud-Est, Sens-Sud renommé Ouest ; Auxerre-Ouest en Nord-Ouest / Sud-Ouest) ; décret 91-221 du 27 février 1991
  (JO du 28 février 1991 : Auxerre-Nord, à l'est de l'avenue Charles-de-Gaulle dans le Nord-Ouest ; Auxerre-Sud, au sud de
  l'avenue de Lattre-de-Tassigny, des rues du 24-Août et du Temple dans le Sud-Ouest).
- **Base** : Sens : `36018#8929` (Nord) et `#8930` (Sud) jusqu'en 1992 sous ces noms, `#8940` (Sud-Est) seulement à partir
  du 1992-03-22 ; l'atome entier `36018` est aussi à Sens-Nord de 1968 à 1973. Auxerre : `2069#8903` (Est) et `#8904` (Ouest)
  jusqu'en 1992, puis cinq fractions dès le 1992-03-22 (Nord-Ouest sous le nom « Ouest » jusqu'en 1999) ; rien pour le
  Sud-Ouest de 1973 à 1992.
- **À inscrire** : Sens-Sud-Est (`#8940`) dès le 1973-09-23 ; les noms Nord-Est et Ouest dès 1973 ; Auxerre-Sud-Ouest
  (`#8938`) dès le 1973-09-23 et le nom Nord-Ouest dès 1973. Les lignes et les ancres sont déjà posées pour ces dates : de
  1973 à 1992, les morceaux du Sud-Est de Sens (avec Rosoy, associée de 1973 à 2008) et du Sud-Ouest d'Auxerre ne sont pas
  tirés, faute de fraction.
- **Écrit le 1er décembre 2026** : Sens `89387-1803-ns`, `89387-1972-rosoy`, `89387-1973-ne-se` ; Auxerre `89024-1804-eo`,
  `89024-1973-no-so`, `89024-1992-nord`, `89024-1992-sud`. À Auxerre, le côté de la ville est **déduit** : le quartier de la
  Rivière va à l'Est et les Fontaines à l'Ouest, l'inverse de la lettre de l'an XI, ce que l'on attribue au décret de
  l'an XII. Les décrets de 1973 (boulevard Vauban) et de 1991 (rue du Temple) n'ont de sens que si les Fontaines sont à l'Ouest,
  et la population des cinq fractions de 2012 colle à 4 % près (à la lettre de l'an XI, le Nord aurait 3 783 habitants pour
  1 762). Le texte de l'an XII, s'il est retrouvé (Archives de l'Yonne, série L ou M), tranchera.

---

## Le Quesnoy (59481)

### 276. Les communes rurales de Le Quesnoy-Ouest rangées à l'Est avant 1954, et sept d'entre elles sans canton de 1941 à 1968

- **Inscrit par `sql/cantons.sql § 226` (22 décembre 2026)** pour 1815-1941, après `§ 216` pour la suite : les treize communes rurales sont à 5950 dès 1815.
- **Source** : arrêté du 15 vendémiaire an X (7 octobre 1801), Bulletin des lois, 3e série,
  B. 111, n° 898 ; Rondonneau, *Collection générale des lois*, t. 8, p. 402, relu sur l'image
  (archive.org `bub_gb_A25OAAAAYAAJ`, feuillet n460). Quesnoy (Ouest) = « Bry, Eth, Frasnoy,
  Gommegnies, Jeulain [Jenlain], Maresches, Orzinval [Orsinval], Preux-au-Sart, le Quesnoy (partie
  de l'ouest), Sepmeries, Villereau, Villers-Pol, le Grand-Wargnies, le Petit-Wargnies ».
  Rectificatif du 9 pluviôse an X : seul Preux-au-Bois passe de l'Est à Landrecies.
- **Base (7 décembre 2026)** : Le Quesnoy-Ouest (5950) ne contient que la fraction 28414#5950 de
  1815 à 1954. Ses quatorze communes rurales sont à Le Quesnoy-Est (5949) : Frasnoy, Gommegnies,
  Jenlain, Maresches, Orsinval, Preux-au-Sart, Sepmeries de 1815 à 1954, puis à l'Ouest ; Bry,
  Eth, Villereau, Villers-Pol, Wargnies-le-Grand et -le-Petit de 1815 à 1941, **sans canton de
  1941 à 1968**, puis à l'Ouest. En 1900, la base donne 28 communes à l'Est et 1 à l'Ouest.
- **À inscrire** : les quatorze communes à 5950 de 1815 (ou 1801) à leur entrée actuelle à
  l'Ouest ; les sept de la deuxième liste aussi de 1941 à 1968.
- **Ligne qui en dépend** : `59481-1801` (écrite le 7 décembre 2026), ancres 28414#5949 =
  POINT(745600 7016600), 28414#5950 = POINT(744966 7017958). Elle a été tracée avec les voisines
  de 1801 (Orsinval, Villereau, Frasnoy, Villers-Pol à l'Ouest) : tant que la base les met à
  l'Est, le contrôle « chaque morceau touche des communes de son canton » échoue pour l'Ouest.

### 277. Toul et Le Quesnoy : l'atome entier rattaché en même temps que ses fractions

- **Base** : 37808 (Toul entier) à Toul-Nord, canton, du 1968-01-01 au 1973-09-23, et à la 5e
  circonscription de Meurthe-et-Moselle sur la même période ; 28414 (Le Quesnoy entier) à Le
  Quesnoy-Ouest, canton, et à la 23e circonscription du Nord, du 1968-01-01 au 1982-03-14. Les
  fractions 37808#5427/#5428 et 28414#5949/#5950 sont posées sur ces périodes.
- **Pourquoi maintenant** : `173` ne retire l'atome entier que là où deux fractions AYANT UNE
  ANCRE sont posées. Ces villes n'avaient pas d'ancre au 7 décembre (jalon `c68`) ; elles en ont
  depuis `54528-1801` et `59481-1801`. Rejouer `173` (à blanc d'abord) après `98` : il devrait
  retirer ces quatre périodes.
- **Fait le 7 décembre 2026** (accord d'Adrien) : `173` rejoué sous `appliquer` après `98` ;
  sept appartenances retirées (Toul : canton 5427 en deux périodes, circo 54-05 ; Le Quesnoy :
  canton 5950 et circo 59-23, deux périodes chacun), 52 en tout dans `p173_trace` ; recette vide.
  Départements 54 et 59 réexportés. Entrée close.

## Lyon (69123)

### 279. Lyon 1801-1986 : les régimes que Gaudillère décrit et que la base n'a pas

- **Source** : Gaudillère, *Atlas des circonscriptions électorales* (1995), p. 520-527, photographiées par Adrien
  le 16 décembre 2026 ; transcription dans `cartes/sorties/decoupes/69123_lyon/gaudillere/TRANSCRIPTION.md`.
- **Base (16 décembre 2026)** :
  - huit fractions `20464#6911` à `#6918` (Lyon-1 à Lyon-8) de 1815 à 1914, sur toute la ville ;
  - Vaise, La Croix-Rousse et La Guillotière n'ont **aucun atome avant 1852** : l'ANR de Lyon passe de 1 251 ha
    (1790-1852) à 4 436 ha (1852), et aucun atome ne couvre les 3 185 ha annexés avant cette date ;
  - pas d'unité « canton de La Guillotière » (1843-1854) ; la fraction de Lyon au canton de Villeurbanne,
    `20464#6933`, existe de 1852-01-01 à 1914-01-01 (Gaudillère : du 22 juin 1854 au 10 avril 1914) ;
  - 1914-1941 : douze fractions `#6911` à `#6922` ; 1941-1973 : neuf seulement (manquent Lyon-1, 5 et 10) ;
    rien entre 1973-09-23 et 1999 ; Lyon-13 (1964) absent ;
  - circonscriptions 1831-1870 : les huit fractions toutes à la 1re circonscription (déjà noté dans
    `circo/verif_1815_1870.md`, l. 189) ; 1986-2012 : seuls les arrondissements 1, 4, 5, 6, 7 rattachés.
- **Ce que dit Gaudillère** :
  - 1801-1843 : six cantons. Vaise au 5e, La Guillotière au 1er, La Croix-Rousse partagée entre 3e et 4e.
  - 1843 (ordonnance du 24 juillet) : La Guillotière forme un canton à elle seule.
  - 1852 (décret du 24 mars) : annexion des trois communes, limites cantonales inchangées.
  - 1854 (décret du 22 juin) : le canton de La Guillotière est divisé ; l'ouest devient le 7e canton de Lyon,
    l'est (« les fortifications ») est rattaché au canton de Villeurbanne jusqu'en 1914.
  - 1862 (décret du 6 juillet) : 8e canton, par scission du 7e.
  - 1867 (décret du 17 juillet) : trois limites rectifiées (2/3, 3/4, 7/8).
  - 1914 (loi du 10 avril) : la part « Villeurbanne » revient à Lyon ; rive gauche redécoupée en 7e à 12e.
  - 1963 : annexion de Saint-Rambert-l'Île-Barbe ; 1964 (28 janvier) : 13e canton ; 1964 (12 août) : limite 5/6
    alignée sur la limite des Ve et IXe arrondissements.
  - Circonscriptions : 1831-1848 (1 = 1er, 2e, Guillotière ; 2 = 3e, 4e, Croix-Rousse ; 3 = 5e, 6e, Vaise) ;
    1852-1857 et 1857-1863 (le 2e canton coupé par les rues Chenavard, de Brest, Zola) ; 1863-1869, 1869-1870
    (cartes) ; 1876-1919 par arrondissements (le IIIe coupé par Gambetta et A.-Thomas de 1889 à 1919) ;
    1928-1940 par arrondissements et cantons ; 1958-1986 par cantons ; 1986 (quatre cantons coupés).
- **À inscrire** (décision d'Adrien) :
  1. des atomes (ou un rattachement) pour Vaise, La Croix-Rousse et La Guillotière de 1790 à 1852, ou à défaut
     des fractions de Lyon sur l'ANR de 1852 rattachées aux cantons de 1801-1852 ;
  2. Lyon-7 et Lyon-8 à partir de 1854 et 1862 seulement (aujourd'hui dès 1815) ;
  3. l'unité « La Guillotière » 1843-1854 (une fraction de Lyon en 1852-1854) ; `20464#6933` (canton de Villeurbanne)
     ramenée au 22 juin 1854 - 10 avril 1914 ;
  4. Lyon-1, 5, 10 de 1941 à 1973, Lyon-13 depuis 1964 ;
  5. les circonscriptions 1831-1848 par canton (1er-2e / 3e-4e / 5e-6e), et les fractions de circonscription
     des régimes où un canton est coupé (1852-1863 : 2e canton ; 1986 : 1er, 5e, 12e, 13e), sur le modèle de
     Marseille (`sql/189`).
  - **Points 1 à 4 et circonscriptions 1831-1848 : FAIT le 17 décembre 2026 au soir** (demande d'Adrien :
    « la suite de Lyon »), `sql/lyon.sql § 204` sous appliquer (rejouable, `defaire` ;
    déclaré dans `rejouer_apres_rebuild.sh` après `203` et dans `diag_passages.sql`), puis `98` rejoué.
    1. Vaise (`38585`), La Guillotière (`16440`) : atomes sur leurs polygones ANR (`circo/lyon_annexees_1790_1852.csv`,
       tiré du GeoPackage ; union avec le Lyon de 1790 = Lyon de 1852 à 0 ha près). La Croix-Rousse : deux
       fractions SANS atome-mère, `11174#6913` (59 ha) et `11174#6914` (238 ha), coupées par la ligne A-B de
       la découpe de 1852 (`circo/lyon_croix_rousse_1801.csv`), polygones dans `atom_geom_anr` (source
       `anr+coupe_204`) — une mère dessinée par ANR rendrait la commune entière à chaque moitié (`99`,
       `mere_anr`), et la clé `A11174` ne tient pas dans `coupe_ville.insee`.
    2. `#6917` à partir du 22 juin 1854, `#6918` du 6 juillet 1862 ; leurs circos d'avant retirées.
    3. Unité provisoire `C69-La-Guillotiere` : La Guillotière du 24 juillet 1843 à 1852, puis la fraction
       `20464#43-G` jusqu'au 22 juin 1854 (ancre POINT(844500 6519000)). `#6933` du 22 juin 1854 au 10 avril
       1914 ; le passage au régime de 1914 est au 10 avril pour toutes les fractions (il était au 1er janvier).
    4. `#6911`, `#6915`, `#6920` de 1941 au 1973-09-23 (circos : liste 1945-1958 ; 1958-1973, 1re pour le 1er
       et le 10e, 2e pour le 5e). Lyon-13 : unité provisoire `C69-Lyon-13`, fraction `20464#64-13`
       (1964-01-28 – 1973-09-23, 1re circonscription, prise au 12e), ancres datées 1964-1999.
    5. 1831-1848 : `69-02@1831` et `69-03@1831` créées ; 1re = 1er, 2e, La Guillotière ; 2e = 3e, 4e,
       La Croix-Rousse ; 3e = 5e, 6e, Vaise.
    Circonscriptions 1863-1870 : faites le 18 décembre (`207`, ci-dessous).
     - **1852-1863 : FAIT le 17 décembre 2026** (inscrit à la demande d'Adrien : `203` sous appliquer, lignes
       `69123-c52-*` écrites, `98` rejoué), `sql/lyon.sql § 203` (à blanc par défaut ;
       déclaré dans `rejouer_apres_rebuild.sh` et `diag_passages.sql`). Deux fractions `20464#52-1` (1re) et
       `#52-2` (2e), rattachées à 69-0k@1852 puis 69-0k@1857 ; retrait des 18 rattachements de circo des
       fractions cantonales sur la fenêtre (la base mettait tout Lyon à la 1re, et `#6933` à la 3e en 1852-1857).
       Lignes de niveau circo prêtes, éprouvées à blanc (sept morceaux, 1re 1 723 ha, 2e 2 713 ha) :
       `cartes/sorties/decoupes/69123_lyon/passe_c52.sh --ecrire` (joué après `203`).
       Nouvelle ligne : Chenavard – Brest – Zola (`l1852/chen.wkt`, 724 m).
     - **1973-1999 (cantons) : FAIT le 17 décembre 2026 au soir**, `sql/lyon.sql § 205` (à blanc
       par défaut, `defaire` ; `rejouer_apres_rebuild.sh` après `204`, `diag_passages.sql`). La carte de 1964
       vaut jusqu'à la décision du Conseil d'État du 6 janvier 1999 : aucun des trois décrets du Rhône de la
       période (73-671, 82-66, 85-75, lus dans `jorf_txt`) ne touche Lyon, Gaudillère p. 527 (« Découpage
       cantonal depuis 1964 », treize cantons en 1986), Wikipédia (rien entre 1964 et 1999). Les treize fractions
       cantonales (`#6911` à `#6922`, `#64-13`) prolongées du 1973-09-23 au 1999-01-01, leurs circos de 1973
       jusqu'au 1986-11-24 ; nom « Lyon-13 » pour `C69-Lyon-13`. Les codes 6936, 6954, 6955 et la clé du
       ministère sont ceux du découpage de 2000 : ils ne disent rien de 1986.
     - **1986-2012 (circonscriptions) : FAIT le 17 décembre 2026 au soir**, `sql/lyon.sql § 206`
       (modèle de Marseille `190` ; à blanc par défaut, `defaire` ; `rejouer_apres_rebuild.sh` après `205`,
       `diag_passages.sql`), lignes `69123-c86-*` écrites (`cartes/sorties/decoupes/69123_lyon/passe_c86.sh`),
       `98` rejoué. Quatre fractions `20464#86-1` à `#86-4` rattachées à 69-0k@1986 du 1986-11-24 au 2012-06-10 ;
       les cinq rattachements d'arrondissement entier retirés sur la période (gardés dans `p206_retire`).
       Lecture de la p. 527 redressée (`photo_8.jpg`) : la note dit bien « Feuillat, M. Bastié » ; elle dit le 13e
       « entre 1ère et 2ème », mais la carte le met entre 1re et 3e, comme Wikipédia. Côtés pris dans les pages
       Wikipédia des circonscriptions (loi 86-1197) : 1re = 6e, 5e sud-ouest, 1er au sud de la voie ferrée, 13e
       ouest ; 2e = 2e, 3e, 4e, 1er nord, 5e nord-est ; 3e = 9e, 10e, 12e ouest, 13e est ; 4e = 7e, 8e, 11e,
       12e est. Seize lignes (onze cantonales de 1964 reprises, cinq de partage tracées par `t1986.py`), dix-huit
       morceaux, conforme au 1990-06-01 et au 2005-06-01 : 1re 1 904 ha, 2e 1 148, 3e 748, 4e 991.
       **Reste** : collationner le tableau du Rhône sur le JO du 25 novembre 1986 (Légifrance refuse la lecture
       automatique ; Wikipédia décale d'un rang plusieurs numéros de cantons).
     - **1863-1870 (circonscriptions) : FAIT le 18 décembre 2026**, `sql/lyon.sql § 207` (à blanc
       par défaut, `defaire` ; `rejouer_apres_rebuild.sh` après `206`, `diag_passages.sql`). Cartes p. 522 et
       523 relues redressées (`photo_3.jpg`, `photo_4.jpg`) : aucun canton n'est coupé, les traits épais
       suivent des limites cantonales, donc aucune ligne. 1863-1869 : 1re = 1er, 3e, 4e, 7e (deux morceaux,
       comme les deux « 1 » de la carte) ; 2e = 2e, 5e, 6e (avec Limonest et Vaugneray, déjà en base) ; 3e = 8e
       et la part de Villeurbanne. 1869-1870 : 1re = 1er, 2e, 6e, 8e et la part de Villeurbanne (avec
       Vaugneray) ; 2e = 3e, 4e, 5e, 7e. La base mettait tout Lyon à la 1re (sauf `#6933`) : huit
       rattachements changent d'unité (`p207_modif`), `69-02@1869` créée (provisoire). La transcription
       disait le 2e canton « coupé entre 1 et 2 » en 1863 : la carte agrandie le met tout entier à la 2e.
       Partition au 1865-06-01 : 1re 984 ha en deux morceaux ; au 1869-06-01 : 2e 1 315 ha d'un tenant.
- **Lignes qui en dépendent** (toutes écrites, ancres datées sur le régime) :
  - `69123-1801-*` (1801-11-06 / 1852-03-24, cinq lignes sur Lyon 1790 : Saône, K-L, A-B, C-D, E-F) : six ancres
    `#6911` à `#6916`. Lyon-7 et Lyon-8 n'ont plus de canton à ces dates depuis `204` ; Vaise,
    La Croix-Rousse et La Guillotière, hors de la cible, sont des atomes à part depuis `204`.
  - `69123-1852-*` (1852-03-24 / 1854-06-22, six lignes, + Rhône) : six ancres ; la rive gauche (2 554 ha, canton de
    La Guillotière) : ancre `20464#43-G` posée le 17 décembre (`204`).
  - `69123-1854-*` (1854-06-22 / 1862-07-06, + fortifications) : `#6911` à `#6917` et `#6933` (POINT(847000 6518500)).
  - `69123-1862-*` (1862-07-06 / 1867-07-17, + C-D de 1862) : `#6911` à `#6918` et `#6933`.
  - `69123-1867-*` (1867-07-17 / 1914-04-10, 2/3 et 3/4 par les limites d'arrondissement, cours Lafayette) : idem.
  - `69123-1914-*` (1914-04-10 / 1964-01-28, dix lignes) : `#6911` à `#6922`. Lyon-1, 5 et 10 ont
    leur canton de 1941 à 1973 depuis `204` (morceaux de 282, 631 et 252 ha).
  - `69123-1964a-*` (1964-01-28 / 1964-08-12) et `69123-1964b-*` (1964-08-12 / 1999-01-01, limite 5/6 alignée sur
    V/IX) : onze lignes, + 12/13 (Berliet, Santy, Beauvisage) ; douze ancres `#6911` à `#6922` (12e déplacé à
    POINT(846500 6517000)) ; le 13e (959 ha, Gerland) : ancres `20464#64-13` à POINT(843500 6515800) posées le 17 décembre
    (`204`). 1973-1999 : aucune appartenance en base, les ancres datées jouent seules.

## Circonscriptions de 2012 : trois cantons partagés sans fractions de circonscription (20 décembre 2026, nuit)

- **Constat** (`sql/diag/circo_villes_coupees.sql`) : de 2012-06-10 à 2013-01-01, `37818#3144` (Toulouse),
  `5199#9208` (Boulogne-Billancourt) et `10602#9217` (Courbevoie) ont un canton et aucune
  circonscription de 2009 ; `circo/circo_2012.csv` partage chacun entre deux circonscriptions (31-03 et
  31-09 ; 92-09 et 92-10 ; 92-03 et 92-06). Blancs mesurés : 1 239, 244 et 231 ha.
- **Textes relevés dans Wikipédia** (à collationner sur l'ordonnance 2009-935 et la loi 86-1197) :
  - Toulouse-9 : la 3e a le canton « moins la commune de Ramonville-Saint-Agne et la partie de la
    commune de Toulouse située à l'ouest du canal du Midi » ; la 9e le reste. Limite : le canal du Midi.
  - Boulogne-Billancourt-Sud : la 9e a la « partie située au nord d'une ligne définie par l'axe des
    voies » rue Yves-Kermen, avenue Pierre-Grenier, boulevard de la République jusqu'au pont d'Issy ;
    la 10e le reste. Les pages le datent de 1988 : la base met tout `9208` en 92-09 de 1986 à 2012,
    à revoir aussi.
  - Courbevoie : la 6e a « une partie » de Courbevoie, sans limite dite.
- **À faire** : deux niveaux comme Aix 2012 (`193`) : fractions de circonscription, lignes de niveau
  circo, retrait des circonscriptions des fractions cantonales sur la fenêtre.
- **Fait le 21 décembre 2026** (`sql/trous_reports.sql § 217`, deux niveaux), texte de l'ordonnance 2009-935 lu
  dans le projet publié par la Banque des Territoires
  (`cartes/sorties/decoupes/13055_marseille/ordonnance_2009-935_projet_banque_territoires.txt`) :
  - Toulouse, l. 730-752 : le canal du Midi coupe le canton IX, 71,7 ha à l'ouest en 9e, 1 182 ha à l'est en 3e.
    Quinze lignes cantonales reprises sous `31555-c12-*`, plus `31555-c12-canal` ; cinq fractions
    `37818#c12-3133/3134/3136/3141/3145` (4e, 3e, 1re, 2e, 9e).
  - Courbevoie, l. 1681-1694 : la voie de Versailles depuis Puteaux, puis la rue de Bezons, la place
    Victor-Hugo et la rue de l'Abreuvoir (`92026-c12-sud`, 1 682 m) ; fractions `10602#c12-9216` (3e) et
    `#c12-9217` (6e).
  - Boulogne-Billancourt : l'ordonnance dit « sans changement » pour les 9e et 10e des Hauts-de-Seine ;
    la limite de 1986 (`92012-c86-sud`) vaut donc jusqu'en 2013, comme posé le 20 décembre. Les pages
    Wikipédia qui la datent de 1988 restent à collationner sur la loi 86-1197.

---

## Gaudillère, pages photographiées le 20 décembre 2026 (soir)

Photos : `cartes/sorties/decoupes/lot_circo_veille/gaudillere_2026-12-20/` (12 vues). Transcription, Claude, à vérifier sur les
originaux.

### Strasbourg (p. 502-504)

- **Découpage cantonal (1880 environ-1962)**, limites : *du canton Sud* — E-A-H-G : Grande-Rue, rues des Hallebardes, des
  Frères, des Écrivains, quai des Bateliers, place du Corbeau, rue d'Austerlitz, place d'Austerlitz, rue de la Brigade
  Alsace-Lorraine, quais Fustel de Coulanges, Pasteur, l'Ill ; I-J : le Rhin tortu, le Ziegelwasser, rues des Corps-de-Garde,
  Guynemer, lignes diverses de son extrémité à Linsenkopf et à l'avant-port Sud. *A-B* : rues des Juifs, du Parchemin, quai
  Lezay-Marnesia, passerelle des Juifs, avenue de la Marseillaise, pont Royal, boulevard de la Victoire, rue Vauban, avenue de
  la Forêt-Noire, place de Kehl, rues Tarade, de Kehl, bassin des Remparts, canal de la Marne au Rhin. *C-D* : rues du
  Fossé-des-Tanneurs, du Noyer, fossé du Faux-Rempart, rue du Fossé-des-Treize, place du Faubourg-de-Pierre, rue de Haguenau,
  place de Haguenau, route de Brumath. *G-F* : canal du Rhône au Rhin. Le canton Sud est en deux parties (le sud de la Grande
  Île, et le Neudorf jusqu'au Rhin). « Ces limites cantonales datent de l'augmentation de superficie de la ville, durant
  l'occupation allemande… aux environs de 1880. Elles ne sont en fait que la prolongation des anciennes limites. »
- **1958-1986** : Nord et Sud (les deux parties) en 1re, Ouest et Est en 2e (ordonnance 58-945).
- **1986** (p. 504) : limites de la 1re circonscription : rue Marc-Aurèle, Vieux-Chemin, rues du Chemin-de-Fer, P. Verlaine,
  du Gazon, chemin des Bornes, cimetière militaire, rues de la Gare-aux-Marchandises, G. Wodli, voie ferrée, limite communale,
  quai M. Barrès, pont de Schiltigheim, avenue Herrenschmidt, place de Bordeaux, Ill, bassin de l'Ill, canal de la Marne au
  Rhin, bassin des Remparts, rues de Kehl, Tarade, place de Kehl, avenue de la Forêt-Noire, rue Vauban, boulevard de la
  Victoire, l'Ill, rue Saint-Nicolas, place de l'Hôpital, rue de la Porte-de-l'Hôpital, quai Pasteur, canal du Rhône au Rhin,
  limite communale ; entre 2e et 3e : canal de la Marne au Rhin (écluse Nord).
- **Fait (circonscriptions)** : 1958-1986, ville à deux niveaux (`trous_reports.sql § 217`, lignes `67482-c58-1` et `-2`) : la
  limite {Nord, Sud} / {Ouest, Est} = C-D, C-E (Grand'Rue), E-G (l'Ill, non décrite, lue sur le plan), G-H-A, A-B, et I-J.
  **Reste pour les cantons** : la base n'a de fraction ni pour Nord ni pour Est
  avant 1973, et porte de 1968 à 1973 des fractions « Saverne » (6721) et « Truchtersheim » (6731) sur l'atome de Strasbourg.

### Toulon (p. 502-503)

- **1958-1986** : 1er canton en 4e, 2e, 3e et 4e en 3e (cantons de 1901, lignes `83137-1` à `-3`). **Fait** par
  `trous_reports.sql § 217` (veille du décret du 28 janvier 1964).
- 1928-1940 : le 1er canton divisé : avenue Mal Lyautey, rue du Roi René, avenue de l'Élysée, rue Thiers, boulevard L. Picon, rue
  Janvier, route de Plaisance, voie ferrée, rues A. Mabily, Tourville, Antoine, boulevard du Faron ; l'Ouest en 2e, l'Est en 1re
  (arrêté préfectoral du 2 avril 1928).
- 1986 : limite : voie ferrée, avenues des Dardanelles, Mal Lyautey, Gal Noguès, rue du Roi René, rues Saint-Laurent, Thiers,
  Bossuet, boulevard Flamenq, voie ferrée, ligne droite de l'intersection de la voie ferrée et du chemin du Temple à
  l'extrémité Est de l'impasse Taradel, quai Cdt Rivière, boulevard Gal Brosset, avenue d'Estienne d'Orves, ligne à travers
  l'arsenal.

### Nice (p. 113 et page précédente)

- **1958-1986** (cantons du décret du 19 janvier 1955) : 6e en 3e, 4e et 5e en 2e, 1er à 3e en 1re ; limites de la 2e :
  avenues de Gairaut, du Ray, de Saint-Sylvestre, boulevards de Cessole, Gambetta, promenade des Anglais, place Masséna, avenue
  J-Médecin, boulevard Raimbaldi, de Cimiez, avenues Dr Moriez, des Arènes, Ratti, de Savoie, P. Loti, de l'Arbre inférieur, rue
  de la Gendarmerie, le Paillon. **Fait** (`06088-c58-ouest`, `-est`, § 217).
- 1986 : entre 1re et 3e : le Paillon ; 2e : boulevards Gambetta, de Cessole, avenues de Saint-Sylvestre, de Gairaut, limite
  communale, viaduc de la Banquière, autoroute, limite Ouest de l'hôpital Sainte-Marie, le Paillon, rue de la Gendarmerie,
  avenues Ratti, des Arènes, Docteur Moriez, voie ferrée, avenue Jacques Médecin, place Masséna, avenue des Phocéens ; entre 3e
  et 5e : avenues Docteur Roux, Saint-Augustin, Sainte-Marguerite, chemin de la Ginestière, ligne entre le carrefour
  Ginestière-Corniche fleurie et le carrefour Fabron-Terron, avenue de Fabron, raccourci de Fabron, boulevard Napoléon III,
  impasse des Deux-Cyprès, Sud du Parc Carol, avenue de Fabron, boulevards de Cambrai, E. Herriot, Magnan, avenues J. Revelli,
  R. Schuman, d'Estienne d'Orves, Beau-Site, route de Saint-Pierre-de-Féric, avenue du Petit-Piol, chemin des Sablières, route
  de Saint-Pierre-de-Féric, corniche des Oliviers, chemin de la Costière, chemin du Vallon-de-Magnan.
- 1928-1940 (loi du 7 février 1919) : A-B : avenues de Gairaut, du Ray, Borriglione, Malaussena, J. Médecin, place Masséna ;
  C-D : le Paillon ; D-E : place Garibaldi, rues Ségurane, de Foresta, place Guynemer. 1910-1919 : Ouest / Est par le Paillon
  (décret du 25 octobre 1860).

### Limoges (p. 669)

- **1958-1986** (cantons de 1901, plan annexé à la loi du 3 juillet 1901) : Ouest en 3e, Nord, Est, Sud en 1re. A-B : ligne du
  lieu-dit La Mazelle à la R.N.20, R.N.20, avenue Mal Leclerc, boulevards des Arcades, du Vigenal, rues de Bellac, Macé,
  Bourgeois, avenue des Ruchoux, rues de la Mauvendière, R. Couraud, O. Peconnet, place de la Motte, rue des Halles, place des
  Bancs, rue Vigne de Fer, avenues Gambetta, G. Dumas, Mal de Lattre ; C-D : C.D. 142, allée de Faugeras, rue A. Briand, avenue
  Gal de Gaulle, place Jourdan, rues Porte Tourny, St-Pierre, place St-Pierre, rues Fourie, du Consulat, place des Bancs, rues
  Vigne de Fer, A. Mandonnaud, F. Buisson, Labiche, C. Legendre, avenue D. Larrey. **Fait** (`87085-c58-ouest`, et l'ancienne
  limite de Beaune-les-Mines `87085-c58-beaune`, § 217).
- 1986 : entre 1re et 3e : l'Aurence, rues de Saint-Gence, Michaud, des Palmiers, avenue des Ruchoux, voie ferrée, ligne droite
  de la voie ferrée à l'extrémité Nord de la rue J. Claretie, rues Meissonier, L. Cladel, A. Dutreix, Fustel de Coulanges, P. de
  Champaigne, Clouet, Van Dyck, Clouet, boulevard de Vanteaux, avenue A. Carrel ; entre 1re et 4e : rue des Tulipes, boulevards
  des Lilas, du Vigenal, des Arcades, avenue Mal Leclerc, rues Saint-Léonard, du Chinchauvaud, voie ferrée, rue A. Briand,
  avenues Gal de Gaulle, des Bénédictins, rues Donzelot, de Masgoulet, boulevard des Petites-Carmes, rue du Port-de-Naveix
  prolongée, pont St-Étienne, la Vienne, limite communale, avenue Mal de Lattre, rue de Toulouse, R.N.20.

### Roubaix (p. 449)

- Découpage cantonal 1892-1982 (plan annexé à la loi du 20 juillet 1892) : A-B : rues Langevin, de Lille, Mal Foch,
  Grande-Place, Grande-Rue ; C-D : boulevard de la République, rue d'Alsace, chemin de fer, place de la Gare, avenue J.-B. Lebas.
- **1986** : « Le canton Centre est divisé. » Limite : rues de Barbieux, H. Bossut, J. Moulin, Mal Foch, Grande-Place,
  Grande-Rue, place de la Liberté, rue de Lannoy, boulevard de Belfort, rues Monge, J. Guesde, ligne de la rue Marceau au quai de
  Wattrelos, quai de Wattrelos. Nord et Ouest en 8e, Est en 7e.

### Boulogne-Billancourt (1986)

- « Le canton Sud est divisé entre les deux circonscriptions. La limite entre celles-ci emprunte l'avenue Gal. Leclerc, la rue
  Y. Kermen, les avenues P. Grenier et de la République. » Nord-Ouest et Nord-Est en 9e.

### Toulouse (p. 273 et suivantes)

- Découpage cantonal 1801-1973 (A. N., F. 14. 10. 270) : A-B : route de Launaguet, avenues F. Estèbe, des Minimes, canal du
  Midi, rue de la Colombette, boulevard L. Carnot, rues des Trois-Journées, Lafayette, place du Capitole, rues Romiguières,
  Pargaminières, place Saint-Pierre ; C-D : place du Pont-Neuf, rue de Metz, place d'Assézat, rues des Marchands de la Trinité,
  place Rouaix, rues Croix-Baragnon, Riguepels, B. de l'Isle, allées F. Verdier, des Soupirs, rue B. Mulé, avenue J. Rieux, rue
  L. Cassagne, avenues C. Pujol, J. Chaubet ; E-F : la Garonne (les îles dans le canton Sud). 1958-1986 : Nord 1re, Centre 2e,
  Sud 3e, Ouest 4e.
- 1986 : 1re : lignes du pont de Blagnac à l'extrémité Nord du chemin des Sept-Deniers, puis de ce point à l'usine d'épuration,
  chemin du Prat-Long, boulevards S. Trentin, P. Curie, avenues F. Estèbe, des Minimes, canal du Midi, rue Marengo, avenue G.
  Pompidou, ligne droite de son extrémité à l'extrémité Est de la rue Cl. Toussaint, chemin Maurice, rue de Giroussens, avenue de
  Lavaur, chemin de Michoun, avenue Bellevue, rue du Faubourg-Bonnefoy, voie ferrée, l'Hers, limite communale, ligne D-C de la
  carte cantonale précédente, la Garonne ; 4e : route de Seysses, chemin de Lestang, route de Seysses, rue de Rimont, route de
  Seysses, rues Lalanne, Guenot, avenue de Reynerie, ligne à l'Est de la rue E. Baudot, avenue de Reynerie, ligne à l'Est de la
  rue E. Baudot, avenue du Franc, route de Saint-Simon, contour Est de l'Hippodrome, voie ferrée, avenue du Groupe-Morange, rue
  Chardonnet, la Garonne, rue de Metz, place d'Assézat, rues des Marchands, de la Trinité, place Rouaix, rues Croix-Baragnon,
  Riguepels, B. de l'Isle, allées F. Verdier, des Soupirs, canal du Midi, avenue Crampel, boulevards Delacourtie, des Récollets,
  la Garonne (à l'Ouest des îles) ; entre 2e et 5e : route de Launaguet ; entre 5e et 6e : chemins Teynier, des Capelles, voie
  ferrée ; entre 2e et 3e : rues P. Brossolette, Noulet, avenue J. Rieux, rue Lartat, chemin de Firmis. Ne règle pas le trou de
  2012 (Toulouse-9, ordonnance 2009-935).

---

## Circonscriptions de fractions qui commencent avant leur canton (21 décembre 2026)

- **Constat** : une fraction peut avoir une circonscription avant son premier canton, le plus souvent au
  1986-11-24 pour une fraction cantonale de 1992 ou 1998. Il y avait 85 lignes dans 37 villes. Dans une ville
  qui a des lignes de canton, `99` compte cette fraction sans lui trouver de morceau et refuse toute la
  découpe : les cantons sortent superposés.
- **Fait** : le Val-de-Marne 1976-1985 (`villes.sql § 220`, dix lignes) et douze villes coupées
  (`villes.sql § 221`, 19 lignes) : la circonscription commence au premier canton de la fraction. Toulon est
  réglée par `§ 223` (ses cantons de 1973 manquaient). Lisieux et Brest restent refusées en 1990 (« aire perdue
  ou en trop ») et superposées à l'export : il leur manque aussi des cantons en base (Lisieux-3, `19690#1449`,
  de 1985 à 1992, si le décret de 1985 n'a pas été annulé ; Brest-IV, VI, VII et VIII de 1973 à 1992).
- **Laissé, à trancher** (requête dans l'en-tête de `§ 221`, sans le filtre des villes) :
  - **Rennes 1986-1992** : les circonscriptions 35-01 et 35-05 de la ville ne tiennent que par ces
    fractions de 1992 (`28930#3544` à `#3551`). La base n'a que quatre morceaux cantonaux en 1990. Les
    lignes et les ancres de 1973 et 1982 sont posées : il manque les cantons V à X de 1973 à 1992, dont les
    codes sont à valider (entrée n° 64) ;
  - **villes partagées entre deux circonscriptions par des fractions sans canton**, découpe à deux niveaux
    manquante : Perpignan 1986-1998 (66-01 / 66-03, sept fractions), Le Havre 1986-1992 (76-06, -07, -08,
    neuf fractions), Chamrousse 1986-1989 (`N38567`, 38-02 / 38-05) ;
  - **sans effet sur la carte** (une seule circonscription, aucune ligne de canton dans la fenêtre) :
    Vandœuvre-lès-Nancy, Metz, Villeneuve-d'Ascq, Douai, Lille, Seclin, Bruay-la-Buissière, Calais (1958-1968),
    Hénin-Beaumont, Adelans-et-le-Val-de-Bithaine, Rouen, Montauban. **Plus vrai à Douai et à Lille** depuis les lignes de
    décembre 2026 : voir n° 286 ;
  - **fait par `villes.sql § 222` le 21 décembre** — l'atome entier perdait sa circonscription (posée sur lui, comme Villeneuve-Saint-Georges et
    Alfortville par `220`) : Thonon-les-Bains (1986-1998), Corbeil-Essonnes, Évry, Massy, Savigny-sur-Orge,
    Garges-lès-Gonesse (1976-1985), Sarcelles (1968-1976) ; Cergy (1976-1985) sans perte.

---

## Fin des découpes de villes (22 décembre 2026) : 42 villes, un seul lot

### 280. Les cantons qui manquent aux fractions découpées — INSCRIT (`sql/villes.sql § 224`, 22 décembre 2026)

**Fait le 22 décembre 2026** (accord d'Adrien) : 44 cantons et 7 circonscriptions posés, 9 lignes retirées. **Laissés de côté, faute de
source** : Toulon 1964-1973 et Pau 1968-1973 (`-v sans_source=1` les poserait) ; Bayonne-Nord 1973-1982. Ce qui suit est l'état d'avant.

Les lignes et les ancres datées sont posées ; la ville restera entière ou partielle sur la carte tant que ces
appartenances n'y sont pas. Sources ligne à ligne dans l'en-tête du § 224. Essai à blanc :
`psql -d histgis -v etape=224 -f sql/villes.sql`.

| ville | période | fractions à rattacher à leur canton |
|---|---|---|
| Poitiers (86194) | 1973-09-23 → 1982-03-14 | `27358#8633`, `27358#8634`, `27358#8635` |
| Montauban (82121) | 1973-09-23 → 1992-03-22 | `23155#8227`, `23155#8228` |
| Perpignan (66136) | 1973-09-23 → 1998-03-15 | `26522#6620`, `26522#6621`, `26522#6622`, `26522#6623` |
| Perpignan (66136) | 1982-03-14 → 1998-03-15 | `26522#6625`, `26522#6626` |
| Perpignan (66136) | 1985-03-10 → 1998-03-15 | `26522#6624` |
| Rouen (76540) | 1982-03-14 → 1992-03-22 | `29752#7668` |
| Le Havre (76351) | 1982-03-14 → 1992-03-22 | `16104#7627`, `16104#7629`, `16104#7630`, `16104#7631`, `16104#7632`, `16104#7656`, `16104#7657`, `16104#7658`, `16104#7659` |
| Bayonne (64102) | 1973-09-23 → 1982-03-14 | `(à créer) 2448#6452` |
| Reims (51454) | 1973-09-23 → 1985-03-10 | `28831#5138`, `28831#5139`, `28831#5140`, `28831#5141` |
| Reims (51454) | 1982-03-14 → 1985-03-10 | `28831#5142` |
| Metz (57463) | 1982-03-14 → 1992-03-22 | `11767#5746` |
| Chalon-sur-Saône (71076) | 1973-09-23 → 1985-03-10 | `7729#7153` |
| Strasbourg (67482) | 1941-01-01 → 1973-09-23 | `36842#6727`, `36842#6728` |
| Strasbourg (67482) | 1962-01-27 → 1973-09-23 | `36842#6736`, `36842#6737`, `36842#6738` |
| Strasbourg (67482) | 1962-01-27 → 1968-01-01 | `36842#6739` |
| Nice (06088) | 1955-01-21 → 1973-09-23 | `24984#0632`, `24984#0633` |
| Brest (29019) | 1968-01-01 → 1973-09-23 | `5761#2903`, `5761#2904`, `5761#2905` |
| Amiens (80021) | 1968-01-01 → 1973-09-23 | `659#8007`, `659#8008`, `659#8009`, `659#8010` |
| Toulon (83137) | 1964-01-28 → 1973-09-23 | `37812#8327`, `37812#8328` |
| Toulon (83137) | 1964-01-28 → 1968-01-01 | `37812#8331` |
| Pau (64445) | 1968-01-01 → 1973-09-23 | `26299#6430`, `26299#6431` |

**À retirer de 1968 à 1973** (codes erronés, douze lignes, comprises dans le § 224) : la commune entière sous un seul de
ses cantons à Brest (`5761` → 2905), Amiens (`659` → 8007) et Pau (`26299` → 6431) ; Toulon `37812#8326` sous Tavernes ;
Strasbourg `36842#6721` sous Saverne et `36842#6731` sous Truchtersheim.

**Hors du § 224** : Bayonne-Nord (6452, 1973-1982), dont la fraction n'existe pas (point 340086 6277176) ; les communes de
Falicon, La Trinité et Saint-André au canton Nice 5e de 1955 à 1973 ; Merville `19581#5946` 1968-1982, sous un code de Lille.

### 281. Des fractions en base là où il n'y avait qu'un canton

Rien à tracer ; la base est à corriger ou à laisser telle quelle :

- **Wattrelos** 1815-1892 (`41221#5952`, `#5954`) : l'arrêté de l'an X n'a qu'un canton de Roubaix.
- **Boulogne-sur-Mer** 1815-1869 (`5200#6213`, `#6214`) : la division date de la loi du 15 avril 1869.
- **Oloron-Sainte-Marie** 1815-1858 : Oloron et Sainte-Marie étaient deux communes.
- **Mulhouse** 1815-1861 et **Alès** 1815-1858 : les deux fractions portent le même canton.
- **Le Havre** 1815-1852 : le canton du Havre est la commune, celui d'Ingouville commence hors les murs ; Le Havre-Est
  (`16833#7629`) n'existe que depuis la loi du 21 mai 1864, la base l'avait dès 1815 : corrigé par `villes.sql § 225`.
- **Idron** (réglé par `villes.sql § 231` : `17449#6423` retirée, Sendets garde son atome) 2000-2001 (`17449#6423`, Morlaàs) : d'après l'ANR, Idron n'a plus Sendets depuis le 1er
  janvier 2000 (2 013 ha, puis 776).
- **Dates arrondies au 1er janvier** : Nice (annexion du 14 juin 1860), Chambéry (24 novembre 1860), Angers (décret du
  28 janvier 1964).
- **Beauvais** : réglé le 24 décembre 2026 par `anr.sql § 265`. Le contour d'avant 1943 est la variante ANR `1943_0B` (774 ha).

### 282. Lisieux : le décret 85-144 est annulé

Complète l'entrée 5. D'après Wikipédia (« Canton de Lisieux-2 »), le Conseil d'État l'a annulé le 23 octobre 1985
(n° 66608, JO du 6 décembre 1985, p. 14175) ; le JO n'a pas été relu. Lisieux-3 ne vaudrait donc que depuis le décret 91-210,
et les lignes `14366-3` et `-4`, datées du 1985-03-10, seraient à dater de 1992.
**Fait le 22 décembre 2026** : les deux lignes partent du 1992-03-22 ; la base n'a que deux cantons avant cette date.

### 283. Hypothèses à remplacer quand un plan sera trouvé

| ville | période | ce qui est tracé | où chercher |
|---|---|---|---|
| Toulon | 1801-1901 | rue d'Alger, puis entre Saint-Roch et Sainte-Anne | sections de l'an X, AD du Var |
| Toulon | 1964-1973 | trois limites supposées | plan annexé au décret du 28 janvier 1964 |
| Tourcoing | 1801-1895 | ligne B-C de 1895, appuyée par la loi du 20 juillet 1895 (le Nord et le Nord-Est viennent du « canton nord actuel » et gardent une seule justice de paix) | listes nominatives par section, pour l'an X |
| Mulhouse | 1861-1958 | lignes de 1958 | plan annexé à la loi du 3 juillet 1861 (le texte, lu le 22 décembre 2026, ne donne que « la partie nord de la ville » et les communes, conformes à la base) ; le recensement de 1866 (6 M 202, en ligne) reste à dépouiller : 4 vues sur 944 seulement ont été ouvertes |
| Le Havre | 1864-1888 | lignes de 1888 | plan de la loi du 21 mai 1864 |
| Lisieux | 1801-1960 | îlot du 1er canton de Gaudillère | sections de l'an X, AD du Calvados |
| Boulogne-sur-Mer | 1869-1958 | ligne de Gaudillère | plan de la loi du 15 avril 1869 |
| Bayonne | 1801-1973 | la Nive et l'Adour | acte de 1857 |
| Pau | 1801-1973 | cantons de 1973 | plans de 1847 et 1874 |
| Villeurbanne | 1964-1985 | cours Émile-Zola | plan du décret de 1964 |

Sorties de cette liste le 22 décembre 2026 :
- **Versailles 1964-1967** : d'après Gaudillère, les limites de 1967 sont celles du 28 janvier 1964 (indiqué par Adrien ; page à compléter).
- **Calais 1887-1985** : la loi du 19 mars 1887 (Bulletin des lois, p. 506-507) décrit la limite : celle des deux anciennes villes, puis la
  Grande-Rue et la rue des Fontinettes. L'ancienne hypothèse suivait les bassins du port ; 76 ha du port passent au Nord-Ouest de 1887 à 1973.

### 284. Circonscriptions de 1958 dans les villes redécoupées — INSCRIT (`sql/trous_reports.sql § 217`, 22 décembre 2026)

**Fait le 22 décembre 2026** pour les dix villes du lot 2, plus Rennes et Chambéry : contrôlées sans trou ni superposition. Le lot 2 fait
maintenant partie du § 217 (plus d'option `lot2`). Reste Angers (n° 287). Ce qui suit est l'état d'avant.


Les circonscriptions de 1958 gardent les cantons de 1958 jusqu'au 24 novembre 1986. Les cantons nés après et à cheval sur
deux circonscriptions n'ont pas de rattachement `circo` en base. Une fois la ville découpée, leur sol n'est à personne.
Contrôle du 22 décembre 2026 (`carte_partition(date, 'circo', dep)`, surface sans circonscription, en hectares) :

| ville | période | avant les lignes | aujourd'hui | avec le § 224 seul | veille à reprendre |
|---|---|---|---|---|---|
| Reims (51454) | 1973-1985 | superposées | superposées | 2 787 | 1973-09-22 |
| Reims (51454) | 1985-1986 | superposées | **1 272** | 1 272 | 1973-09-22 |
| Chalon-sur-Saône (71076) | 1973-1985 | superposées | superposées | 704 | 1973-09-22 |
| Chalon-sur-Saône (71076) | 1985-1986 | superposées | **897** | 897 | 1973-09-22 |
| Versailles (78646) | 1964-1968 (vu en 1966) | superposées | **110** | 110 | 1964-01-27 |
| Metz (57463) | vu en 1983 et 1986 | superposées | superposées | 1 436 | à dater |
| Perpignan (66136) | 1973-1986 | superposées | superposées | 3 891 à 5 211 | 1973-09-22 |
| Rouen (76540) | vu en 1983 et 1986 | superposées | superposées | 337 | 1982 |
| Montauban (82121) | 1973-1986 | entière | entière | 6 449 | 1973-09-22 |
| Poitiers (86194) | vu en 1975 | entière | entière | 2 914 | 1973-09-22 |

« Superposées » : chaque circonscription porte la commune entière, sans trou mais sans découpe. C'est aussi le cas, avec ou
sans le § 224, du Havre (vu en 1960, 1983 et 1986) et de Lisieux (vu en 1986).

**Préparé le 22 décembre 2026, non joué** : `sql/trous_reports.sql § 217`, lot 2 (`-v lot2=1`), pour ces huit villes, plus Lisieux
et Le Havre. Lignes et ancres dans `cartes/sorties/decoupes/lot_circo_veille/lot2_lignes.csv` et `lot2_ancres.csv`. Essai dans une
transaction annulée, avec le § 224 : les dix villes se referment aux deux niveaux, sans trou ni superposition de 1958 à 1986.
Ordre pour jouer : § 217 `atomes=1` avec `lot2=1` ; verser les deux CSV dans `cartes/coupes_ville_circo.csv` et
`coupes_ville_ancres.csv` ; `98` ; § 217 `appliquer=1` avec `lot2=1` ; § 224. **Ne pas jouer le § 224 sans le lot 2.**

### 285. Villes que la carte servie (`99`) laisse entières — INSCRIT EN PARTIE (`villes.sql § 225` et `§ 231`, 22 décembre 2026)

- **Trié le 23 décembre 2026 — reste, faute de source** : Lille avant 1857, Bayonne-Nord de 1973 à 1982. (Beauvais avant 1943 : fait, `anr.sql § 265`.)

**Fait** : Le Havre 1815-1864, Lille 1986-2000 (Lomme entre en 2000), Brest, Rennes, Chambéry, Belfort, Chartres, Caen, Idron ; Montauban.
Codes de Rennes V à X et de Brest IV, VI, VII, VIII : règle du 13 octobre, noms datés dans `unit_version` (sources dans l'en-tête du § 231).
**Reste** : Lille 1815-1857 (quatre anciennes communes absentes de la base), Angers (n° 287), Bayonne 1973-1982.
Bobigny et Bondy 1972 sont justes : un seul canton, la ville entière. Ce qui suit est l'état d'avant.


`98` dit « conforme » sur le contour ANR ; `99` découpe un autre contour (ports compris) et refuse toute la ville si une fraction
n'a pas de morceau. Contrôle du 22 décembre 2026 : une date par régime de lignes, sur toutes les villes. Refus qui viennent de la base :

| ville | période vue | ce qui manque ou gêne |
|---|---|---|
| Le Havre | 1815-1864 | `16833#7629` (Le Havre-Est) existe dès 1815 : le faire commencer le 21 mai 1864 |
| Lille | 1986-2001 | `19581#5974` (Lomme) a une circonscription (`59-11@1986`) avant d'être dans Lille : la faire commencer le 1er janvier 2001 |
| Lille | 1815-1858 | Esquermes (12803), Fives (13895), Moulins-Lille (24216) et Wazemmes (41234) absents de la base : leurs 1 697 ha sont donnés à Lille |
| Beauvais | avant 1943 | le sol de la ville est porté par l'atome 12335, sans fractions ; `3332` n'a d'ANR que depuis 1943 |
| Brest | vu en 1979 et 1988 | des cantons nouveaux n'ont d'appartenance qu'à partir de 1992 (2 210 à 2 634 ha) |
| Rennes | vu en 1977 | 3 033 ha sans canton ; en 1990, sept fractions sans ancre |
| Angers | 1967-1968 | 507 ha sans canton |
| Chambéry | vu en 1979 | 750 ha sans canton |
| Belfort | vu en 1974 | 940 ha sans canton |
| Chartres | vu en 1977 | 195 ha sans canton |
| Bayonne | 1973-1982 | Bayonne-Nord (n° 280) |
| Caen | vu en 1977 | `6530#1440` sans morceau : fraction ou ligne à revoir |
| Idron | 1985-1999 | `17449#6423` sans morceau |
| Bobigny, Bondy | vu en 1972 | une seule fraction en base pour deux morceaux |

Les deux premières corrections ont été essayées dans la même transaction annulée : Le Havre 1830 et Lille 1988 se referment.

### 286. Superpositions vues dans l'export du 22 décembre 2026 : Douai et Lyon — INSCRIT (`villes.sql § 225`)

Contrôle des 1 377 fichiers de cantons et de circonscriptions des 19 départements exportés (paires d'unités qui se recouvrent sur
plus de 60 ha). Restent, outre les villes déjà notées (Lille et Beauvais n° 285, Wattrelos et Boulogne avant 1869 n° 281) :

- **Douai 1986-1993** : les trois cantons portent chacun la ville entière. `12105#5977` (Douai-Nord-Est) a sa circonscription
  (`59-17@1986`) dès le 1986-11-24, mais son canton seulement depuis le 1994-03-20 : `99` compte quatre fractions pour trois morceaux et
  laisse la ville entière. **À inscrire** : faire commencer cette circonscription au 1994-03-20. Même défaut et même remède que
  `19581#5974` à Lille ;
- **Lyon 1954** : la commune-mère `20464` est rattachée à `6999` « Lyon (cantons réunis) » du 1954-01-01 au 1955-01-01, en plus de ses
  douze fractions. **À inscrire** : retirer ce rattachement.

C'est le défaut décrit plus haut (« Circonscriptions de fractions qui commencent avant leur canton »), réglé dans douze villes par
`villes.sql § 221`. Douai et Lille y étaient classées « sans effet » parce qu'elles n'avaient pas de ligne dans la fenêtre ; elles en ont
maintenant. Metz, Rouen et Montauban, classées de même, sont à revoir après le § 224.

### 287. Angers 1964-1973, Feytiat 1968-1973, Liévin 1973-1975, Bordeaux 1815-1864 — INSCRIT (`sql/villes.sql § 237`, 22 décembre 2026, accord d'Adrien)

Ce qui suit est l'entrée d'avant l'inscription.

- **Angers (49007)** : le décret du 28 janvier 1964 fait quatre cantons (Nord, Est, Ouest, Sud), la base en a trois. L'Est n'a pas d'unité :
  517 ha sans canton, et `99` laisse la ville entière. Avec la règle du 13 octobre : Est = 4903 (le décret 73-727, art. 2, en fait Angers-III,
  même limite) ; Sud = 4937 (Angers-V a 616 ha de ses 881, Angers-IV 265), avec Andard, Brain-sur-l'Authion et Trélazé. Ancres à poser de
  1964-01-28 à 1973-09-23 : `804#4903` au POINT(432950 6713350), `804#4937` au POINT(431692 6711609).
  **Circonscriptions** : de 1964 à 1986 elles suivent les cantons nouveaux, alors qu'elles sont restées faites des trois cantons de 1958
  (1re Nord-Est, 6e Nord-Ouest, 2e Sud-Est). À mettre à deux niveaux par `trous_reports.sql § 217` (1964-01-28 → 1986-11-24), avec les
  lignes `49007-1` et `-2`, à prolonger du 1er au 28 janvier 1964.
- **Feytiat (87065)** : deux fractions en 1968-1973, Limoges-Est et Limoges-Sud. La ligne « Canton Est, 22 157 habitants » du recensement de
  1968 est la part de Limoges (code 085 lu 065) ; Feytiat a 1 590 habitants, à Limoges-Sud. Rien à tracer.
- **Liévin (62510)** : la limite de 1964 est tracée (`62510-1964-nord-no`, décret 62-5). `19510#6251` s'arrête au 1973-09-23, alors que la
  part de Liévin dans Liévin-Nord-Ouest dure jusqu'au décret du 29 septembre 1975 (JO du 8 octobre 1975).
- **Bordeaux (33063)**, 1815-1864 : la rive droite (La Bastide) est à Cenon jusqu'en 1865 (n° 75), et la base n'a pas de fraction pour elle : `99`
  laisse la ville entière, ses six cantons superposés. Fraction `4923#3319` au canton et aux circonscriptions de Cenon, de 1815 à 1865 ;
  ancre POINT(419333 6422541), même période. La fraction se crée avant `98` (`-v atomes=1`).

### 288. Circonscriptions qui changent de forme entre 1959 et 1985

Les circonscriptions de 1958 gardent leurs cantons jusqu'en 1986 : leur contour ne devrait bouger qu'aux changements de limites de communes.
Contrôle du 22 décembre 2026 sur les fichiers exportés (une année contre la suivante, plus de 40 ha). À examiner, dans les villes découpées
(ha déplacés) : **Charleville-Mézières 1966 et 1973** (1 890, la fusion), **Tours 1964** (1 616) et 1970 (314), **Metz 1961** (1 425), **Dijon 1973** (950),
**Toulouse 1973** (550), **Saint-Étienne 1985** (587), **Orléans 1982** (440), **Le Havre 1973** (522, sans doute Rouelles), Hyères 1973 (397),
Grenoble 1985 (156), Nantes 1973 et 1985 (170), Quimper 1973 (100). Angers : n° 287. Hors villes découpées, des communes entières changent
de circonscription avec leur canton en 1973 (01, 14, 23, 24, 25, 29, 32, 34, 42, 57, 89…).

### 289. Montaïn (82118) avant 1835 — INSCRIT (`sql/cantons.sql § 238`)

- **Inscrit par `sql/cantons.sql § 238` (22 décembre 2026)** : Montaïn suit Bourret (canton de Verdun) de 1815 à 1823 ; de 1823 à 1835 elle est
  réunie à Labourgade, du même canton qu'elle : rien à changer. Même défaut, trouvé par un contrôle à quatorze dates, corrigé pour
  Torcy-en-Valois, Houat, Hœdic, L'Horme et Les Quatre-Routes.

L'ANR n'a pas de contour pour l'atome `24301` de 1813 à 1835 : la commune est alors réunie à Bourret (`5375`), puis à `5265` de 1823 à 1835. La
base lui donne un canton (8221) et des circonscriptions dès 1815 : son sol est servi deux fois, 390 ha en double entre Saint-Nicolas et
Verdun de 1815 à 1822. À inscrire : faire commencer ses rattachements au 1835-01-01.

### 290. Fractions sans contour : ce qui reste (Arras 1968-1973, et quatre villes)

Une fraction absente de `atom_geom` n'est pas vue par la découpe servie (`99`). Neuf étaient dans ce cas le 22 décembre 2026.
- **Réglées par `sql/villes.sql § 237`** : Liévin-Nord-Ouest (`19510#6251`), Pantin au Pré-Saint-Gervais (`26134#9323`), Bondy aux
  Pavillons-sous-Bois (`4798#9322`), qui avaient leur ligne et leur ancre.
- **Arras, `1348#6208`, 1968-1973** : la fraction met une part d'Arras dans le canton rural d'Avesnes-le-Comte. Les textes ne donnent qu'Arras-Nord et
  Arras-Sud jusqu'au décret 82-35, et la ville est couverte par ces deux cantons : sans doute une erreur de lecture du recensement de 1968,
  comme Feytiat (n° 287). Rien n'est dessiné ; ses rattachements de canton et de circonscription sont à retirer.
- **Sans effet visible, sans ligne** : Fougères `14453#3515`, Lille `19581#5946`, Belfort `3469#9006`, Montauban `23155#8218`. À vérifier de même.
- **Toulon `37812#8326`, 1968-1973** : laissée de côté avec Toulon 1964-1973 (le plan manque).
- **Inscrit le 23 décembre 2026 (`sql/cantons.sql § 244`)** : les cinq fractions fantômes (Arras, Fougères, Lille, Belfort, Montauban) sont
  retirées. Relu sur les pages du recensement : le numéro de canton imprimé est le bon (03, 13, 36, 08, 16), la lecture automatique l'avait
  changé (08, 15, 46, 06, 18). À Toulon, de même, le 2e canton porte 28 et non 26 : reste au § 224.
