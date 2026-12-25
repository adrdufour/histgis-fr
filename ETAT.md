# État de la base `histgis`

**Dernière mise à jour : 16 décembre 2026** — en-tête, § 2.1 bis et § 6
condensés : les récits de campagne de septembre sont sortis dans
`docs/journal/etat_recits_septembre_2026.md`. Les autres paragraphes gardent la
date de leur mesure (16 novembre pour le § 5, 11 octobre pour les § 1 et 2.3,
2 septembre pour le reste).

**Point au 16 décembre 2026** (relevé sur les fichiers, pas sur la base) :

| | |
|---|---|
| villes découpées | **328 codes de commune**, **1 613 lignes** dans `cartes/coupes_ville.csv` (234 sur 326 le 16 novembre) |
| coupes de circonscription | 184 lignes dans `cartes/coupes_ville_circo.csv` (Marseille 1876-1940 : `199`-`202`) |
| chaîne SQL | 180 fichiers, numéros occupés jusqu'à `202`, 43 diagnostics dans `sql/diag/` |
| en cours | Marseille (circonscriptions 1889-1940), villes de la file de `RESTE_A_FAIRE.md` § 2 |

Trois documents, trois rôles. **`ETAT.md`** (ici) dit où en est chaque couche
*aujourd'hui* — un état, pas un récit : ce qui est faux est corrigé sur place,
pas ajouté à la suite. **`METHODE.md`** est la référence stable : architecture,
sources, limites, règles de travail. **`JOURNAL.md`** raconte dans l'ordre ce
qui a été tenté, raté et compris ; c'est lui qui porte l'historique, et rien
n'a besoin d'être répété ici pour être conservé. **`RESTE_A_FAIRE.md`** porte
la file d'attente.

> Ce fichier a été condensé le 2 septembre 2026 : il accumulait vingt-cinq
> sections datées où le même chiffre figurait dans trois états successifs sans
> qu'on sache lequel valait. Rien n'a été perdu — le détail de chaque campagne
> est dans `JOURNAL.md` à sa date. Les contradictions relevées au passage sont
> signalées « **à trancher** » ci-dessous plutôt que résolues en silence.

---

## 1. Ce que contient la base

PostgreSQL + PostGIS, schéma `histgis`, EPSG:2154 partout. Elle répond à :
*quelle était la carte des cantons et des circonscriptions législatives
françaises à telle date ?* — cible **1870-2012**, Paris remontant à **1815**.

```sql
SELECT unit_id, nom, geom FROM snapshot_geom('1885-06-01', 'canton');
SELECT unit_id, nom, geom FROM snapshot_geom_anr('1885-06-01', 'canton');
```

### Effectifs, par couche et par origine

Les totaux ne sont pas donnés en bloc, parce qu'aucun ne l'est de façon fiable
sans interroger la base : douze fichiers ont ajouté des atomes et des
rattachements depuis le chargement initial. Ce qui suit est **ce que chaque
étape a posé**, avec sa date de mesure.

| couche | effectif | posé par | mesuré le |
|---|---|---|---|
| chargement 1870-1940 | 38 442 atomes (333 fractions), 4 838 unités, 293 233 rattachements | `01`-`07` | 9 août |
| couverture 1870-1940 | +414 prolongements, +60 atomes-filles | `11`, `15`, `42`, `46` | 17-20 août |
| circo 1870-1940, comblement | 1 003 périodes sur 320 atomes | `40_scission_circo` | 15 août |
| trame communale 1943-2012 | 44 atomes modernes, 39 291 intervalles de chronologie | `20`, `21` | 15 août |
| cantons 1999-2012 | 3 844 cantons, 37 319 rattachements, 998 fractions | `24`, `25` | 15 août |
| circo 2009 (2010-2013) | 539 unités, 37 257 rattachements | `27`, `43` | 20 août |
| circo 1986 (1986-2010) | 534 unités, 37 132 rattachements | `28`, `43` | 20 août |
| jalon 1954 | 30 035 atomes, 2 946 cantons | `66`-`69` | 28 août |
| jalon 1968 | 32 659 rattachements, 2 899 cantons | `58`, `59` | 28 août |
| reports par les deux bouts | 1941-1953 : 29 841 lignes ; 1941-1967 : 30 453 ; 1969-1998 : 24 041 | `93`, `97`, `95`, sur des jalons jugés par `96` | 23 sept. |
| Seine 1815-1967, compléments | sol du Perreux rendu à Nogent, annexées et lambeaux prolongés jusqu'en 1863, cantons de Paris portés par les quartiers, banlieue prolongée de 1954 à 1968 (hypothèse) | `100` à `104` | 3 oct. — non chiffré ici |
| bois de Boulogne et de Vincennes hors de Paris, 1863-1925/1929 | 18,12 km² rendus à 8 communes, 27 fenêtres datées | `118` | 18 oct. — `build/p118.log` |
| circonscriptions 1815-1870 | un département par appel, 84 journaux dans `build/p106_NN.log` ; hors 75 (`87`-`91`), 89 (`105`), 57 (`228`) ; l'Aveyron posé le 26 oct. | `64`, `105`, `106`, `228` | 4-6 oct., Moselle le 22 déc. — effectifs dans les journaux |
| villes partagées entre circonscriptions | 15 villes de `circo/partition_ville.csv` (en cours) : 1876-1940, la circonscription portée par les fractions de 9 villes au lieu de l'unité fusionnée de la mère (11 unités « Ville (1-2) » vidées) ; Nice 5e et 6e en 1973-1986 ; 1986, 1820 et 1863 déjà en base. Nice n'a pas de lignes : ses fractions se superposent, hachurées | `123` | 21 oct. — `build/p123.log` |
| circonscriptions 1958-1986 | 74 départements depuis le 21 oct. (06 posé : alias Nice-1 → Nice-Est, 277 unités, 30 683 rattachements) ; avant, 73 départements sur les cartes de l'atlas (19 oct., après `120` ; le Var sorti, Toulon-Est/Ouest à ranger) : 271 unités, 30 788 rattachements (1 082 par repli sur le premier canton connu) ; lecture de carte sur photo, 31 « DOUTE », non confrontée au JO ; 23 divisions en attente (`circo/composition_1958_etat.csv`) | `113` | 13 oct. — `build/p113.log` |
| cantons 1815-1870 | le canton de 1870 remonté à 1815, sauf les exceptions de l'atlas ; France entière. Seine et Paris d'après l'arrêté du 24 fructidor an IX (212 rattachements), Moselle française (27 cantons, 635 atomes), Villeurbanne et ses voisines en Isère. Sans canton exprès : Savoie et Nice avant 1860, arrondissement de Grasse. Montbéliard et Audincourt au Haut-Rhin en 1815. Ardennes, Bas-Rhin, Nord et Moselle 1815 : les cantons cédés en novembre, par anciennes communes des cadastres voisins, rattachées d'après les textes ou, à défaut, l'atlas | `107`, `227`, `228`, `229`, `248`, `250`, `255`, `266`, `267` | 6 oct., 22 déc. — `build/p107.log`, `build/p22[789]_2026-12-22.log` |
| villes multicantonales découpées | 412 lignes de coupe pour 124 clés (communes et quartiers de Paris) dans `cartes/coupes_ville.csv` ; la carte les lit depuis `99` | `98`, `99`, `101_paris_fractions_quartier`, `108`, `109` | 11 oct., compté dans le CSV |
| trous 1941-1998, par le JO | 691 périodes | `110` | 11 oct. |
| périodes démenties par un transfert | 20 modifiées, 20 insérées | `111` | 11 oct., `p111_trace` |
| trous traversant 1968, et chaînage par l'acte | 5 451 périodes, 178 361 atome-années (Belley, Civrieux) | `120` | 19 oct., `p120_qualite` ; reste dans `p120_reste` |
| salves 1973 / 1982 | 1 905 rattachements, 270 cantons | `75` | 28 août |
| salves restantes | 873 rattachements, 128 cantons | `76` | 28 août |
| transferts datés INSEE | 32 rattachements, 13 cantons | `77` | 28 août |
| report arrière depuis 1999 | 36 296 rattachements, 422 838 atome-années | `79` | 29 août |
| report avant depuis 1968 | 32 842 rattachements, 191 866 atome-années, jusqu'au 1985-03-10 | `81` | 6 sept. |
| report 1940 → 1954 | 29 686 rattachements, 385 885 atome-années | `93` | 6 sept. |
| trame géométrique datée | 45 113 polygones, 38 074 atomes pourvus | `82` | 1ᵉʳ sept. |

Instantanés utiles : `snapshot(1968-06-01)` = 32 842 rattachements et 2 911
cantons ; `snapshot(1990)` = 23 233 ; `snapshot(1998)` = 37 267.

> **Chiffres périmés à ne pas reprendre** : le jalon 1968 a valu successivement
> 30 939 puis 32 552 puis 32 659 rattachements au fil des relectures OCR ; seule
> la dernière valeur, et le `snapshot` qui l'accompagne, valent aujourd'hui.

**Intégrité déléguée à la base.** Deux contraintes `EXCLUDE USING gist` : un
atome n'appartient qu'à une unité par niveau à un instant donné, deux versions
d'une même unité ne se chevauchent pas. Une troisième, sur `atom_geom_anr` :
un polygone par atome et par date. Toutes validées sur les vraies données.

---

## 2. Où en est chaque couche

### 2.1 Géométrie communale — deux trames, l'une datée

**Depuis le 1ᵉʳ septembre 2026, la base porte deux trames géométriques.**

| | `atom_geom` | `atom_geom_anr` |
|---|---|---|
| origine | GEOFLA 2011, un polygone par atome | ANR-COMMUNES, 1790-2020, polygones datés |
| lignes | 38 442 | **45 113**, 38 074 atomes pourvus |
| recouvrement à 1870, **dans la table** | 3 945 km² | **101,0 km²** |
| recouvrement à 1870, **tel que la carte le dessine** | 3 945 km² | **4 542,8 km²** |
| lue par | `snapshot_geom()` | `snapshot_geom_anr()`, avec repli sur `atom_geom` |

Le recouvrement de 101,0 km² a été mesuré **deux fois par deux chemins qui ne
partagent pas une ligne de code** — shapely + STRtree hors base le matin,
PostGIS + GiST en base le soir — et les deux tombent au dixième près. Résidu
nommé : Notre-Dame-de-Briançon 93,6 km², Tours 6,9. `atom_geom` et `membership`
n'ont pas été touchés.

**Mais 101,0 km² n'est pas ce que la carte montre, et la ligne de dessous est
la vraie.** `check_geom_anr` joint `atom_geom_anr` à elle-même : elle mesure le
recouvrement **de la source**. La carte, elle, dessine le **composite**
`coalesce(ANR à la date, atom_geom)`, et personne ne l'avait mesuré. Fait le
2 septembre 2026, sur l'export web, à 1870, entre communes ordinaires :

| | paires | km² |
|---|---|---|
| ANR × ANR | 2 353 | **1,0** |
| **ANR × repli** | **1 618** | **4 542,8** |
| repli × repli | 2 | 0,0 |

72 départements. La couture est ce qui se passe là où un atome retombe sur
GEOFLA 2011 pendant que ses voisins viennent d'ANR : 393 superpositions
franches (4 267 km², les filles reportées en arrière par `11` posées entières
sur leur mère intacte) et 1 225 lisières (275 km², le double trait visible
entre Villieu-Loyes-Mollon et Meximieux). À 1940 la couture est presque éteinte,
1,3 km². Détail par paire : `sorties/anr/carte_couture_repli_1870.csv`.

*Une recette qui mesure la source ne mesure pas le composite qu'on en tire.*

**`sql/anr.sql § 84` la lève** — voir § 2.1 bis. `82` n'est pas en
cause et n'a pas bougé.

**Ce qui lit `atom_geom` directement voit toujours l'ancienne valeur.** C'est
une transition, pas une migration : les deux tables coexistent, et seul ce qui
passe par `snapshot_geom_anr()` ou par l'export web bénéficie de la correction.

Le pont est une jointure d'entiers : `id_com` d'ANR **est** l'identifiant
Cassini de `atom.cassini`. 99,91 % des atomes non-fraction retrouvés, 99,66 %
d'accord sur les noms. Cinq règles de sélection, aucune n'arbitrant une
frontière, dans `extraction/anr/anr_regles.py` et `sql/anr.sql § 82`.

### 2.1 bis Trame nettoyée — jouée : c'est la trame de la carte web depuis septembre

*Titre corrigé le 16 novembre 2026 ; le texte ci-dessous est celui de la rédaction d'avant le premier passage.*

`sql/anr.sql § 84` rend une trame **sans trou et sans superposition**
hors fractions. Couche dérivée, lue à la demande : `atom_geom`, `atom_geom_anr`
et `membership` sont intacts, et `snapshot_geom_anr()` répond comme avant.

**Une seule règle, la reprise.** Un atome que la base fait vivre à la date et
qu'ANR ne pourvoit pas alors reçoit `voisin(D) − voisin(Y′)`, où Y′ est sa
prochaine apparition chez ANR et le voisin celui dont la chronologie s'y coupe.
Villieu à 1870 = Loyes(1870) − Loyes(1897) = 5,68 km², et Loyes garde les 4,40
restants. Deux polygones datés, une soustraction, aucun seuil, et une frontière
d'époque au lieu d'une frontière de 2011. Les frontières sont ensuite nouées et
polygonisées : une face, un propriétaire, donc **recouvrement impossible par
construction** plutôt que corrigé après coup.

**Depuis le 17 novembre 2026 : le sol est rendu à la mère jusqu'à la naissance
de la fille** (décision d'Adrien du 16 novembre, `84` § 4 ter). Une commune que
`11` fait vivre avant qu'ANR ne la fasse naître n'est plus dessinée : son sol
reste à la commune que ANR dessine à la date, et suit le canton de celle-ci. La
reprise ne sert plus que les communes **rétablies** (un polygone ANR avant la
date, un trou, un polygone après). `membership` n'est pas touchée : la fille
garde ses rattachements, seul le dessin change. `SET
histgis.sol_avant_naissance = 'fille'` rend l'ancienne règle, sans rejouer.

Mesuré à 1870-12-01 sur les 74 départements concernés
(`sql/diag/diag_rendu_mere.sql`, les deux règles sur la même base) :

| | |
|---|---|
| filles rendues à leur mère | **378** (379 en France ; 140 en 1900, 23 en 1930, 0 après 1960) |
| sol réattribué | **4 832,7 km²** — l'identité change, le canton presque jamais |
| emprise | **identique** dans les 74 départements |
| recouvrement hors fraction | **0,000 km²** |
| sol qui change de canton | **32,7 km², 8 filles** : Aboën (8,4, vers Saint-Rambert), Charantonnay (5,9, Saint-Jean-de-Bournay), Saint-Joseph (5,1, Bricquebec), La Talaudière (4,8, Saint-Héand), Enval (3,7, Riom-Est), Jungholtz (2,9, Soultz), Les Quatre-Routes (1,4, Martel), une fille de Briey (0,5, Thionville) |
| sol qui gagne un canton | **272,4 km²** : Saint-Martin-de-Crau (215,1) et Port-Saint-Louis-du-Rhône (57,4), que `11` avait reportées sans canton, sont maintenant dessinées dans Arles et ses deux cantons |

Les huit changements de canton sont le cœur de la décision : une fille née de
plusieurs mères de cantons différents était reportée en bloc dans un seul ; son
sol suit maintenant chaque mère. Avignon/Le Pontet (10,7 km²) et Issoudun/Les
Bordes (8,4 km²) sortent aussi de la mesure, mais à tort : l'atome de la ville
entière n'a que la circonscription, ses fractions portent les cantons.

Mesuré par `sql/bancs/banc_84.py` sur la vraie géométrie de l'export :

| à 1870 | avant | après |
|---|---|---|
| recouvrement, 23 départements | 6 923,6 km² | **0,000** |
| trou non comblé | — | **0,000** |
| atome sans aucune face | — | **0** |

Passe nationale à 1870 : 38 331 atomes dessinés, 37 497 par ANR, **432 repris**,
111 replis résiduels (souvent une mère hors département, limite du banc), 291
fractions et partagées inchangées.

**Jouée sur la France entière depuis septembre 2026**, contrôlée par
`check_partition` (recouvrement hors fraction 0,000 km², aucune géométrie
invalide) et par `sql/diag/diag_partition.sql` (replis résiduels nommés). Le
récit des passes du 2 au 5 septembre — défaut de la recette trouvé par
l'Aveyron, sœurs enflées, polygones vides, emprise refermée à 548 576 km² —
est dans `docs/journal/etat_recits_septembre_2026.md`.

**LE PLAFOND DE `84`, ET IL FAUT LE CONNAÎTRE AVANT DE JUGER.** Les fractions
restent en repli par construction. Sur l'ancien export, France entière :

| | atomes |
|---|---|
| en repli au moins une année | 4 291 (10,3 %) |
| dont **fractions**, hors portée de `84` | **1 256 (29 %)** |
| **corrigeables au mieux** | **3 035** |

La correction n'est donc pas uniforme, et l'écart entre départements est
énorme : l'Ain n'a que 5 fractions sur 62 replis et tombe à 1,1 % ; **Paris en a
128 sur 159**, plus 20 arrondissements qu'ANR ne pourvoit jamais, et son
plancher est vers 148. Les départements où `84` se juge vraiment sont ceux dont
le repli n'est presque pas fractionnaire — Haute-Marne (163 replis, 6 fractions)
et Basses-Alpes (58, 5).

### 2.2 Cantons 1870-1940 — close, contrôlée

Complète, contrôlée contre les cantons dissous de Victor Gay (§ 3.1), et rien
n'y a bougé depuis le 20 août. Effectifs conformes à l'histoire à chaque date
testée : 89 départements en 1870, 87 après la perte de l'Alsace-Moselle,
90 après 1919 ; 2 862 à 3 028 cantons ; bascules liste/uninominal aux bonnes
années. Les 1 690 atomes dont la chronologie est trouée exactement de 1871 à
1919 sont l'Alsace-Moselle — une validation, pas une anomalie.

**Un fait à connaître avant de cartographier** : le département **54 change de
territoire au 1ᵉʳ janvier 1871 sans changer de numéro.** Les deux périodes ne se
recouvrent pas, donc une requête à date donnée reste sans ambiguïté ; mais une
planche qui empile « le 54 » sur toute la série montrera **deux emprises**. Et
les deux mouvements de 1871 ne sont pas symétriques : la Meurthe perd sa partie
est — **242 de ses 708 communes portent aujourd'hui un INSEE 57** — et gagne
l'arrondissement de Briey, venu de la Moselle. Meurthe-et-Moselle n'est donc pas
la Meurthe amputée, c'est la Meurthe amputée **plus** Briey. (Voir § 6 : cela
suppose que `avant_1945.sql § 39` soit appliqué.)

### 2.3 Cantons 1943-1999 — comblés en jalons, plus en trou

**Plus aucune date entre 1954 et 1999 ne renvoie le vide.** Ce n'est pas une
carte complète — de l'ordre de 1 200 cantons sur 4 000 à certaines dates — mais
le blocage structurel du projet a cessé d'en être un.

> **Et cette phrase ne disait rien de ce qui est SOUS 1954.** Deux fenêtres y
> renvoyaient le vide franc. **1941-1953 est comblé depuis le 6 septembre
> 2026** — `93`, 29 686 rattachements sur 38 304 atomes vivants en 1940. Reste
> **1955-1967**, qui attend un troisième jalon : le recensement de 1962, en
> ligne (§ 1 bis de `RESTE_A_FAIRE.md`). *Une borne d'affirmation se lit aussi
> par ce qu'elle laisse dehors.*

**Ce que 1941-1953 porte, et à quel titre.** `93` ne pose que là où les deux
relevés — TRF-GIS et le recensement, sans source commune — donnent le même
canton ; ailleurs il laisse un trou déclaré plutôt qu'un arbitrage.

| | atomes | atome-années | |
|---|---|---|---|
| posé, contrôlé aux deux bouts par un appariement indépendant | 26 221 | 340 873 | `controle_independant` |
| posé, accord vrai par construction (`ferme_canton`, `hors_c54`) | 3 454 | 44 902 | vaut un report à la `79` |
| posé sous décret, jusqu'à la signature | 11 | 110 | Sousceyrac, Brive-Sud |
| **refusé** — absent du relevé de 1954 | 7 970 | 103 610 | voir `94` |
| **refusé** — fraction, aucun contrôle possible | 325 | 4 225 | |
| **refusé** — désaccord entre les deux bouts | 323 | 4 199 | arbitrage de `71` |

Le taux d'accord se lit sur les seuls **comparables** : **98,78 % sur 26 544**
dans la classe indépendante — les deux nombres exacts de `70`, retrouvés par un
autre fichier. La classe `ferme_canton` rend 100,00 %, et c'est ce qu'elle doit
rendre : elle a été appariée parce que son canton concordait.

| ce qui répond | fondement de la date | fichier |
|---|---|---|
| 1941-1953 | accord de deux relevés indépendants — **posé le 6 sept. 2026** | `93` |
| 1954 | un recensement — un fait | `66`-`69` |
| 1968 | un recensement — un fait | `58`, `59` |
| Yvelines 1968 | la naissance d'un département — un fait | `74` |
| 1973 et 1982 | convention, 37,0 % de dates incertaines | `75` |
| les autres salves | convention, **93,7 % incertaines** | `76` |
| 66 transferts de commune | 30 datés au jour près par l'INSEE | `77` |
| 1987-1999 par report arrière depuis 1999 | inférence validée (§ 3.4) | `79` |
| 1969 → premier acte du département | inférence validée, **posée le 6 sept. 2026** | `81` |
| 1941-1998, dans les trous | JO lus à la main (13 transferts, plus 2 lus dans les tables le 24 oct. 2026, 73 cantons recomposés 1949-1968, Corse 1975) et **tables annuelles du JO** (93 transferts isolés). Convention de date (règle C), **posé le 11 oct. 2026** : 691 périodes | `110` |
| périodes démenties par ces transferts | raccourcies, l'avant ou l'après rendu au bon canton : 20 périodes de `79`, `81` et de la base d'origine. Posé, défait le 11 oct. 2026 pour éprouver le retour arrière, **puis rejoué : la base le porte** — `p111_trace` compte 40 lignes (20 `modifie`, 20 `insere`), mesuré le 11 oct. au soir. La carte servie, exportée avant, ne le montre pas encore | `111` |

**Asymétrie à connaître avant toute lecture.** L'incertitude de date ne pèse que
sur les cantons *modifiés*. La part des actes de création pure s'effondre avec
le temps — 100 % en 1967, 63,8 % en 1973/1982, **9,1 %** ensuite. Donc :
**toute lecture des cantons entre 1985 et 1998 doit joindre `p76_qualite`**,
sans quoi elle prendra une convention pour un fait. 1973-1984 est sensiblement
plus sûr, 1968 et 1954 le sont tout à fait.

Les deux jalons de recensement s'accordent à **94,5 %** sur 25 258 communes —
deux fascicules, deux chaînes OCR, deux méthodes d'appariement, et c'est le seul
contrôle dont la période dispose. Dispersion à surveiller : Belfort 67,9 %,
Corse 85,9 %, Moselle 86,5 %, Isère 89,4 %. Le désaccord ne dit pas laquelle des
deux lectures a tort. La Seine (10,0 %) et la Seine-et-Oise (46,4 %) ne sont pas
au bas de la distribution mais **hors** d'elle : l'éclatement de 1968 a
redécoupé la région parisienne en même temps qu'il la renumérotait — deux
cartes, pas deux lectures contradictoires.

Qualité de lecture : 1954, `ferme` 88,5 %, `nom_flou_confirme` 11,4 %,
`atome_ambigu` 0,1 % (`c54_qualite`) ; 1968, `ferme` 79,9 %,
`canton_conteste` 3,1 % (`c68_qualite`).

> **Le « 95,9 % » de 1954 ne mesure pas ce qu'on lui faisait dire — corrigé le
> 6 septembre 2026.** C'est 30 128 lignes sur 31 400 : la part des lignes
> **transcrites** qui ont reçu un code, donc la qualité de l'appariement. Les
> pages muettes ne sont pas au dénominateur, n'ayant produit aucune ligne.
>
> **La couverture du jalon sur les communes qui existaient est de 79,0 %**
> — 30 009 atomes comparables sur 37 979 vivants en 1940 (`94` § 5). Les
> **7 870 manquantes vivaient en 1954** : `94` le mesure par la chronologie de
> l'INSEE, qui ne trouve que 55 mortes dans la fenêtre. Et la perte **n'est pas
> concentrée** sur les quatre départements que `note_1954.md` donne pour
> absents — ils portent 6,2 % du total, et le 52 ne perd que 30 % de ses
> communes. C'est un défaut général du dépouillement, réparti entre 19 et 42 %
> par département.
>
> ***Un taux sans son dénominateur est une opinion présentée comme une
> mesure*** — celui-ci était rassurant depuis le 14 août 2026.

**Le registre des actes** (`72`) porte 343 décrets moissonnés par titre et
1 212 cantons dépouillés des JO ; `acte_departement` et `acte_sans_effet` en
portent les exceptions, bâties en creux avec leur fondement cité. Le registre
consolidé compte **723 démembrements réels, dont 559 datés au décret (77 %)**,
90 % de ces dates tombant dans les décennies 1970 et 1980.

**Les 274 transferts isolés de communes** entre cantons — ceux que l'annexe VII
de Gaudillère ne consigne pas, et que le registre Légifrance ignore faute de
texte indexé avant 1990 — **sont datés pour 97 d'entre eux** depuis le
11 octobre 2026, par les **tables analytiques annuelles du JO** (1941-1990,
`sources/JORF/tables/`) : chaque commune n'y paraît qu'une année, avec la page et le
plus souvent la date du décret (`cantons/dates_par_tables_jo.csv`). La date de
parution est estimée par la page : écart médian d'un jour sur 236 actes connus.
93 sont entrés par `110` (73 posés dans un trou) et `111` (18 corrigés sur une
période qui les démentait ; 2 laissés : Orgerus, Ferreux). **177 restent introuvables** dans les tables —
artefacts de la base ou noms que l'OCR a trop abîmés. Les tables retrouvent
228 des 233 décrets de création et de recomposition connus par ailleurs : leur
silence, pour un département et une année, vaut désormais présomption
d'absence d'acte (moins sûrement pour les rattachements avant 1958, dont la
mise en colonnes est encore mêlée). Détail : `cantons/note_decrets.md` (partie « Les tables analytiques du JO »).
S'y ajoutent les **48 cantons créés entre 1986 et 1999**, nommés un par un mais
non datés faute de source couvrant la fenêtre.

### 2.4 Cantons 1999-2012 — posés, contrôlés

3 843 cantons en 1999, 3 846 en 2012, 37 319 rattachements, zéro chevauchement,
zéro rattachement entre 1941 et 1998 hors de ce que la période 2.3 a posé
depuis. Contrôlés contre la couche CANTON de GEOFLA (§ 3.2).

Trois décisions fondées, non conventionnelles :

* **Un seul espace de noms.** Un canton garde son `unit_id` de 1870 à 2012.
  Ce n'est pas une commodité : `ct_codes.do` de TRF-GIS aligne explicitement les
  codes de Gay sur le COG de 1954, et la filiation 1954 → 1999 est celle de
  l'Insee. 92,4 % des 2 943 codes partagés portent d'ailleurs le même nom. Ce
  qui est affirmé, c'est l'identité du canton ; pas sa composition dans
  l'intervalle.
* **Paris est résolu par la donnée**, pas supposé : le fichier cantons donne
  `cheflieu` = 75101 pour le canton 15 jusqu'à 75120 pour le 34. 280
  rattachements posés sans hypothèse.
* **Marseille et Lyon sont des pseudo-cantons**, et c'est la convention du
  domaine, pas un pis-aller : GEOFLA fait de même (`CODE_CANT = '99'`, d'où
  3 708 cantons chez l'IGN contre 3 876 au COG), comme Gay pour 1870-1940.
  Chaque arrondissement a été affecté au canton GEOFLA contenant son point
  intérieur — les 16 marseillais dans `1399`, les 9 lyonnais dans `6999`.

### 2.5 Circonscriptions législatives

| | 1870-1940 | 1986 | 2009 |
|---|---|---|---|
| période | série TRF-GIS | 24 nov. 1986 → 22 fév. 2010 | 23 fév. 2010 → fin |
| unités | 1 772 (dont 132 provisoires) | 534 | 539 |
| avec territoire | — | **533** | **524** |
| rattachements | — | 37 132 | 37 257 |
| Paris | par quartier depuis `52`-`57` | absent du tableau source | 4 circos sur 18 |

Recettes à zéro des deux côtés modernes : aucun chevauchement, aucun atome
relevant des deux découpages, bascule nette au 23 février 2010, 1870-1940
intact. La somme des maxima départementaux de 2009 retrouve **539 sièges
métropolitains**, le compte officiel, sans correction.

**Le résidu de 1986, tel qu'il était en août** : 113 communes n'ont aucune
circonscription de 1986 à 2013 parce que **le tableau officiel écrit
« circonscriptions 13 et 16 » sans répartir les communes**. Toutes recensées
dans `circo/circo_1986_indetermine.csv` (135 lignes), concentrées sur 18 cantons
du Nord (67 communes), du Rhône, des Bouches-du-Rhône, du Bas-Rhin, de
Charente-Maritime et de la Drôme, dont sept entièrement.

**Levé depuis** (contrôlé le 22 décembre 2026) : 121 des 125 codes ont une
circonscription en 1990, et la carte n'a plus de blanc de 1986 à 2011. Voir
`METHODE.md` § 6.6.

### 2.6 Paris — la couche la plus fine, et la seule qui remonte à 1815

Trame des **80 quartiers administratifs** reconstruite par union d'IRIS
(CONTOURS-IRIS, INSEE-IGN, Licence Ouverte 2.0 — le jeu de la Ville de Paris
étant en ODbL, inutilisable ici). 992 IRIS, 4 quartiers par arrondissement.

**Contrôle : 80 noms sur 80 retrouvés** dans le vocabulaire de la transcription
de l'atlas Gaudillère, deux sources jamais mises en contact. Douze écarts, tous
de nom, aucun de trame. Surface 105,43 km² contre 104,90 à GEOFLA — c'est l'IRIS
qui a raison (105,4 km² officiels, bois compris), GEOFLA qui généralise.

**386 circonscriptions sur 15 divisions de 1863 à 1986**, chacune rendant
105,43 km² — Paris entier à chaque date. Quatorze divisions se résolvent sans un
nom hors trame. Deux acquis non cherchés : **1958-1986 est posé** alors qu'il
était bloqué nationalement (il ne l'est plus depuis `113`, 13 octobre) (à Paris il se définit par quartiers, pas par cantons),
et le régime de scrutin se lit dans les données — 1919-1928 et 1945-1958 ne
comptent que 3 circonscriptions pour 80 quartiers, scrutin de liste par secteur.

**Limites** : la trame est celle d'aujourd'hui. Les deux bois en sont
retirés de 1863 à leur annexion par `118` — Boulogne le 3 avril 1925,
Neuilly et le bois de Vincennes le 18 avril 1929 ; la zone des
fortifications, annexée de 1925 à 1930, ne l'est pas, faute d'IRIS à elle :
Paris fait 87,3 km² en 1900 au lieu d'environ 78 ; sa fidélité aux limites de 1876 est réputée, non vérifiée ; 16 noms
d'avant 1860 se résolvent contre la trame moderne en désignant d'autres
territoires, et ne sont écartés que par une barrière de date.

### 2.7 Outre-mer

Rouvert le 16 août 2026, dans un espace séparé (`om_*`, `outremer.sql § 40`), sans
mélange avec la métropole. Circonscriptions DOM déjà sur disque, GEOFLA
2015-03-04 pour les trames, CONTOURS-IRIS couvrant 61 coupes sur 61. L'Algérie
reste bloquée par la licence. **Le Pacifique ne l'est plus depuis le
25 octobre 2026** (`outremer.sql § 135`) : Polynésie française sur la trame de
l'ISPF (ODbL, cartes rendues en « œuvre produite »), Nouvelle-Calédonie sur
celle de data.gouv.nc (Licence Ouverte 2.0), circonscriptions 1945-2012 tirées
des lois de 1977, 1986 et de l'ordonnance de 2009. Récit dans `JOURNAL.md`.

**`outremer.sql § 40` n'est toujours pas joué** — son prérequis `om_commune_src`
vient de `charger_outremer.sh`, que rien n'appelait jusqu'au 2 septembre (§ 6).
Tout ce qui suit décrit donc ce que la chaîne fera, pas ce que la base porte.

**La carte web sait lire cet espace depuis le 6 septembre 2026**, par
`cartes/export_web.py --outremer`. Trois différences de modèle interdisaient de
réutiliser le chemin métropolitain, et elles valent d'être connues avant de lire
une planche d'outre-mer :

| | métropole | outre-mer |
|---|---|---|
| clé de département | `unit.dep`, `char(2)` | `om_unit.dep`, `char(3)` |
| projection | Lambert-93 (2154) | WGS84 (4326), surfaces en `geography` |
| épaisseur temporelle de la forme | ANR datée, `84` nettoyée | **aucune** — instantané GEOFLA 2015 |
| accrochage | 25 m | 25 m convertis en degrés (25,0 à 26,8 m selon la latitude) |

Toutes les communes d'outre-mer portent donc `r: 1` : leur forme est juste, sa
*date* n'est pas attestée. C'est la convention que `--sans-anr` emploie déjà en
métropole, pas une convention neuve.

**Mayotte est comblée depuis le 24 décembre 2026** (`outremer.sql § 290`) :
cantons et circonscriptions, de 1977 (`§ 291`) à 2012. Ce qui suit la concernant décrit
l'état d'avant.

**Deux trous connus, et l'export les montre au lieu de les combler.** Les 27
communes multicantonales n'ont aucun rattachement cantonal — GEOFLA ne les
découpe pas — et sortent hachurées, tracé à faire sur `iris_om`. **Mayotte n'a
aucun rattachement du tout** : le fichier du ministère qui les pose ne la
contient pas, ses 16 cantons ne venant que de GEOFLA. Son département s'affiche
donc avec ses communes dessinées, sans couleur, et zéro année servie.

Cela a demandé de corriger la page, qui ne dessinait que les communes présentes
dans un `rattachement` — le défaut que le § 2.5 nomme depuis août à propos des
113 communes de 1986. **Il n'est levé que pour l'outre-mer**, et la raison n'est
pas la prudence : en métropole, le rattachement est ce qui borne la *vie* d'un
atome, et s'en passer dessinerait des communes avant leur naissance. Outre-mer,
la trame étant un instantané, chaque version porte l'année de
départementalisation comme borne basse (1946, et 2011 pour Mayotte).

---

## 3. Les contrôles indépendants

Quatre étalons extérieurs, dont **aucun ne passe par une ligne de notre code**.
C'est le dispositif central du projet : les recettes internes valident la
cohérence, jamais l'exactitude.

| # | étalon | ce qu'il juge | verdict |
|---|---|---|---|
| 3.1 | cantons dissous de Gay | 1870-1940, géométrie et attributions | 3 désaccords hors artefact sur 38 235 atomes |
| 3.2 | couche CANTON de GEOFLA | 1999-2012 | 11 atomes sur 37 297, soit 0,03 % |
| 3.3 | HAC (filiation communale) | les paris de `11` | 98,2 % au canton, **100 %** aux circos |
| 3.4 | registre des actes vs COG 1999 | le report `79`/`81` | 94,9 % contre 33,5 %, 49 dép. sur 49 |
| 3.5 | ANR-COMMUNES (dates de naissance) | le report arrière de `11` | 84,1 % contre 33,9 %, 357 dates sur 359 |

### 3.1 Gay — 1870-1940

`sql/controle_gay.sh` (exige `gdal-bin`), sorties dans
`sorties/rapport_controle_gay.txt` et `controle_gay.gpkg`.

| | 1870 au départ | 1870 aujourd'hui | 1940 |
|---|---|---|---|
| pseudo-cantons comparés | 2 775 | 2 775 | 2 824 |
| tracés identiques | 82,7 % | **94,49 %** | **95,33 %** |
| IoU moyen | 0,9826 | **0,99281** | **0,99325** |
| territoire non couvert | 5 926 km² | **238 km²** | **32 km²** |
| communes non réclamées | 494 | 39 | 2 |

**Le résultat qui compte n'est pas le taux, c'est sa décomposition.** Le
désaccord ne suit pas la source de la géométrie, il suit le **partage de
polygone** :

| situation | atomes | en désaccord | |
|---|---|---|---|
| seul sur son polygone | 35 309 | 8 | 0,02 % |
| partage un polygone, même canton | 2 273 | 0 | 0,00 % |
| partage un polygone, cantons différents | 653 | 140 | **21,44 %** |

Et les 8 « hors conflit » se réduisent à **3** une fois vu que cinq d'entre eux
(3 `hac_partage`, 2 `hac`) partagent eux aussi leur polygone — vérifié atome par
atome. **Ces trois-là sont les paris perdus du correctif de scission, conservés
délibérément.** La base n'a aucun désaccord avec Gay qui ne soit ni un artefact
de trame, ni un choix assumé et tracé.

Corollaire à ne pas manquer : le « 3 sur 6 » qui semblait condamner
`hac_partage` mesure la trame, pas l'échec du choix arbitraire. Le contrôle Gay
ne peut plus servir à le condamner — sur ces six-là, il ne tranche pas. Ce qui
ne l'innocente pas : le rattachement par nom reste arbitraire et révocable.

**Les quatre paris perdus**, laissés en l'état parce que les corriger en
recopiant Gay ferait perdre au contrôle son indépendance :

| atome | INSEE | apparu | chez nous | chez Gay | km² |
|---|---|---|---|---|---|
| 37390 | 08447 | 1872 | Mézières | Charleville | 32,69 |
| 36437 | 77454 | 1874 | Donnemarie-en-Montois | Nangis | 10,60 |
| 17501 | 56086 | 1891 | Quiberon | Belle-Île | 3,25 |
| 17191 | 56085 | 1891 | Quiberon | Belle-Île | 2,25 |

HAC contredit Gay sur les deux premiers et donne raison à `11` (§ 3.3). Deux
sources indépendantes se contredisent : le dossier n'est pas clos, il n'est
plus vide.

### 3.2 GEOFLA — 1999-2012

`26_controle_ign.sql`. 3 162 pseudo-cantons comparés, appariement parfait dans
les deux sens, 548 463 km² contre 548 488 — **écart de 26 km², 0,005 %**, IoU
moyen 0,9646. Onze atomes rangés ailleurs sur 37 297, dont **zéro** pour
`fraction_cog`, `arrondissement`, `successeur` et `creation_arriere`.

Réserve d'emblée : contrôle plus faible que celui de Gay, nos communes étant de
l'édition GEOFLA 2011 et ces cantons de l'édition 2014. Les pires cas sont des
cantons urbains de moins de 3 km² en petite couronne. Seuls les écarts
d'attribution, qui portent sur des communes entières, concluent.

### 3.3 HAC — la filiation que `11` ne connaissait pas

`extraction/hac/hac_filiation.py`, `sql/diag/45_controle_hac.sql`, **qui ne contient aucun
`INSERT`, `DELETE` ni `UPDATE`** : corriger la base d'après HAC lui ferait
perdre son indépendance.

La clé est donnée par la source : **l'`id` de HAC EST la colonne `cassini` de
TRF-GIS**. Aucun appariement par nom pour la fille — la clé la plus sûre du
projet. La mère, elle, n'est nommée qu'en clair et sous son nom d'*aujourd'hui*
(« La Baule-Escoublac » contre « Escoublac ») : indexer les deux formes fait
passer la résolution de 92,8 % à **99,3 %**, 444 filiations sur 447.

Verdict : **392 accords contre 7 désaccords au canton (98,2 %), 366 contre 0
aux circonscriptions (100 %)**. Les 7 désaccords ont tous la même forme — une
commune née d'une mère relevant d'un *autre* canton, l'acte de création changeant
le canton en même temps qu'il crée la commune. Le pari de `11` échoue exactement
là où il devait échouer, et nulle part ailleurs.

Bâtir `11` sur la filiation HAC a été essayé, mesuré, **et abandonné** :
11 paris perdus sur 425 contre 4 sur 414. Cause : HAC ne nomme qu'une mère quand
il y en a plusieurs. Détail dans `METHODE.md`.

### 3.4 Le registre des actes — le report de `79` et `81`

`80_report_1968_avant_diag.sql` § 6 quinquies. L'affirmation testée n'est pas la
tautologie « les communes que les décrets nomment ont changé de canton », mais
l'affirmation forte et réfutable du registre : **en dehors de ces 2 536 atomes,
rien n'a bougé en trente et un ans.**

| population | atomes | accord 1968/1999 |
|---|---|---|
| jamais nommé par un décret | 30 306 | **94,90 %** |
| nommé par un décret | 2 536 | **33,49 %** |

Écart de 61,4 points, et le test apparié ne laisse aucune place au doute :
**49 départements sur 49 dans le même sens**, écart médian +62,1, soit 2⁻⁴⁹ sous
l'hypothèse nulle. Le § 6 octies, écrit pour lister les anomalies, n'en trouve
aucune.

La borne, et elle n'est pas 100 % : les 5,1 % de désaccord résiduel mêlent l'OCR
de 1968, les cantons vidés sans être nommés (biais connu, de sens connu, qui
joue *contre* l'hypothèse) et d'éventuels vrais trous du registre. Le repère :
94,9 % se situe entre les 89,8 % de 1954 → 1968 et les 99,5 % de 1940 → 1954,
sur 31 ans contre 14.

Un département à regarder : **95**, dont les jamais-nommés ne font que 78,1 % —
le plus bas, et de loin. Val-d'Oise est né en 1968 de l'éclatement de la
Seine-et-Oise ; c'est probablement le redécoupage de la région parisienne, pas
un trou du registre.

### 3.5 ANR-COMMUNES — les dates de naissance

`83_anr_ecart_couverture.sql`, lecture seule. Ce qui devait n'être qu'une
explication d'écart de recette est devenu **la validation la plus nette
qu'ait reçue `socle.sql § 11`**.

486 atomes vivants en 1870 sans polygone ANR. Décomposition :

| motif | n | dont posés par `11` |
|---|---|---|
| ANR ne fait naître la commune qu'après cette date | 379 | 359 |
| trou interne dans la chronologie ANR | 69 | 68 |
| Paris — trame des quartiers | 20 | 0 |
| ANR ignore cet `id_com` | 15 | 0 |
| ANR arrête la commune avant cette date | 3 | 0 |

| origine | n | qu'ANR fait naître après 1870 | |
|---|---|---|---|
| posé par `11` | 427 | 359 | **84,1 %** |
| non posé par `11` | 59 | 20 | **33,9 %** |

Et sur les 359 vraies naissances, `debut_reel` (mouvements INSEE) et `anr_debut`
(éditions ANR) tombent **sur la même année 357 fois — 99,4 %**, sans une ligne
de code commune. Le report arrière de `11` cesse d'être un pari raisonnable pour
devenir une inférence corroborée par une source qui ne l'a jamais vu.

---

## 4. Limites connues — à citer en légende de toute carte

Renvois vers `METHODE.md` § 6, où chacune est détaillée et mesurée.

* **§ 6.1 — Recouvrement de la trame 2011.** 3 945 km² comptés deux fois en 1870
  au niveau du contrôle, 12 930 entre cantons réels. **Ramené à 101,0 km² dans
  `atom_geom_anr` depuis le 1ᵉʳ septembre**, mais `atom_geom` reste intacte avec
  ses 3 945 : c'est la valeur que voit tout ce qui ne passe pas par
  `snapshot_geom_anr()`.
* **§ 6.2 — Trame incomplète.** Communes créées après la date interrogée.
  Ramenée de 5 926 km² à **238 km² en 1870** et 32 en 1940 par `11`, `15`, `42`
  et `46`.
* **§ 6.2 quinquies — Marseille et Lyon n'ont qu'un canton de 1999 à 2012.**
  Leur nombre réel a évolué (Marseille 22 → 25 en 2005, Lyon 13 → 14 en 2002)
  sans que le pseudo-canton bouge : la simplification masque une évolution réelle
  sans fausser le territoire.
* **§ 6.3 — Six atomes `hac_partage`** au rattachement arbitraire, tracé et
  révocable.
* **§ 6.4 — 132 circonscriptions sans nom**, provisoires, citées par le
  membership et absentes des nomenclatures TRF-GIS.
* **§ 6.5 — Paris n'est couvert qu'à 4 circonscriptions sur 18 en 2009**, le
  découpage coupant à l'intérieur des arrondissements ; 45 atomes n'ont aucune
  circonscription en 2012, 8 atomes relèvent de deux circonscriptions en 1986.
* **§ 6.6 — 113 communes indéterminées de 1986** : levé, voir `METHODE.md`.
* **§ 6.7 — Poids mort géométrique** : sept communes rétablies après 2011 dont
  l'atome porte le polygone de leur absorbante, sans trou de couverture mais
  sans territoire propre.
* **§ 6.8 — Cinq limites propres à ANR** : les 333 fractions qu'il ne sait pas
  découper ; la Corse livrée en instantané (360 polygones justes, zéro édition
  historique contre 27,1 % nationalement) ; l'absence de frontière nationale
  (§ 5) ; les 101 km² résiduels ; et **532 `id_com` sur 40 572 (1,31 %) ayant un
  trou de chronologie non déclaré** — 11 113 années-communes, médiane 12 ans,
  75 trous couvrant 1870 et 6 couvrant 1940.

---

## 5. Ce qui bloque encore

*Réécrit le 16 novembre 2026. Les quatre points d'avant étaient tous levés ou
périmés : la frontière d'avant 1870 est faite par `membership` (`105`-`107` :
rien dans les 73, 74 et 06 avant 1860) ; le « mur » 1986-1989 n'est plus le
cœur du trou (65 atomes sans canton en 1987) ; les villes sont tracées
(234 faites sur 326 au 16 novembre, 328 communes au 16 décembre) ; les six départements que le report ne rattrapait pas
ont été comblés par `95`, `120` et `137`. La file détaillée est dans
`RESTE_A_FAIRE.md`.*

1. **Des sources qu'on n'a pas.** Les planches du Jura et de la Haute-Saône
   (1958-1986, ~1 150 atomes sans circonscription), de la Mayenne 1852-1870, de
   Versailles (Gaudillère p. 618) ; douze numéros du JO de 1960-1989 (vingt
   actes) ; les fascicules du recensement de 1962, derrière la vérification
   anti-robot de Gallica.
2. **Des unités qui n'existent pas.** Les cantons urbains de 1973-1985 que la
   base ne connaît pas (Angers-II à VIII, Brest-I et VII, Rennes, Laval,
   Saint-Dizier-Est, Compiègne-Sud, Ajaccio 1973…) : les créer est une
   décision d'Adrien, comme pour `117`.
3. **Ce qui est blanc sur la carte** : Paris et Lyon en 2012 (arrondissements
   partagés par l'ordonnance 2009-935, à tracer). Les treize communes de
   1986-2012 qui figuraient ici ont leur circonscription.

---

## 6. À vérifier en base — points ouverts, non tranchés

Ces points sont ouverts parce qu'ils demandent d'interroger la base ou une
pièce, pas parce qu'ils sont difficiles. Ils sont listés ici pour ne pas être
crus résolus.

**Ils se tranchent en une commande** :

```bash
psql -d histgis -f sql/diag/diag_passages.sql     # lecture seule
```

Elle confronte l'inventaire des tables de trace **attendues** à ce que la base
porte (§ 1), relit `38` et `39` par leur effet (§ 2), et lit par leur effet ceux
dont la trace manque ou est vide (§ 4). Écrite le 2 septembre 2026, précisément
parce que la question « ce fichier est-il passé ? » n'avait pas de réponse.

Le compte rendu du premier passage (2 septembre 2026 : 35 traces peuplées sur
44) et des points clos depuis (`38`, `39`, `81`, désormais rejoués par
`rejouer_apres_rebuild.sh`) est dans `docs/journal/etat_recits_septembre_2026.md`.
**Pour l'état du jour, rejouer la commande ci-dessus** : elle seule fait foi.

Restent ouverts :

* **Chisa et Butry-sur-Oise — à trancher.** `ETAT.md` les rangeait parmi les
  « territoires neufs » aux côtés de Tende et La Brigue, et `METHODE.md` parmi
  les créations d'avant 1943 hors de portée du fichier INSEE. **Les deux étaient
  faux** : `insee_mvt` documente Chisa (`mod 20`, 12 avril 1947, détachée de
  Ventiseri) et Butry (1ᵉʳ août 1948, d'Auvers-sur-Oise). Le traitement a été
  fait par `communes.sql § 42` ; c'est la **rédaction** qui restait
  fausse — corrigée ici et dans `METHODE.md` le 2 septembre.
* **Deux rattachements dans le trou 1941-1998** que la recette de `24` comptait
  sans les attendre. L'un est la ligne de `38` (décret de 1982, donnée réelle,
  exception légitime) ; l'autre n'a jamais été identifié. La recette a depuis été
  réécrite pour contrôler une filiation plutôt qu'une absence.
* **Le canton `1930`** de 1951 et celui de 1999 ne partagent qu'une commune sur
  sept : identité douteuse, à trancher par le registre cantonal.
* **Le doublon 99/57 sur neuf noms de cantons** — Albestroff, Château-Salins,
  Delme, Dieuze, Fénétrange, Lorquin, Phalsbourg, Sarrebourg, Vic-sur-Seille,
  exactement les cantons annexés. Communes distinctes de part et d'autre, aucun
  double rattachement. **Expliqué le 22 décembre 2026** : les codes 57xx sont
  réutilisés. En 1870 ils désignent les 27 cantons de la Moselle française
  (5701 = Audun-le-Roman), à partir de 1919 ceux de la Moselle recouvrée (5701 =
  Albestroff). `unit.nom` donne le second nom, `unit_version` les deux. Lire
  toujours un nom de canton daté dans `unit_version`.
* **Oyonnax** : l'annexe VII dit « dédoublement », donc canton source disparu ;
  l'Insee garde le code `0123` renommé Oyonnax-Nord.
* **Le fond cantonal de Gaudillère est-il datable ?** Si une nomenclature
  d'époque permettait d'en identifier le millésime, tout l'atlas deviendrait
  exploitable d'un coup. Question à poser à Victor Gay.
* **Numérotation `sql/`** : deux fichiers portent le numéro `40`
  (`outremer.sql § 40`, `circo_1986_2012.sql § 40`), et le « `82`, le chaînage acte
  par acte » évoqué dans les notes d'août entre en collision avec
  `anr.sql § 82`. Le chaînage devra prendre un numéro libre.
  **Le piège a resservi le 6 septembre 2026** : `avant_1945.sql § 92` avait
  d'abord été écrit en `86`, où `86_reprise_mosaique.sql` l'attendait. Attrapé
  avant le premier appel, en comptant les préfixes plutôt qu'en regardant la fin
  de `ls`, qui trie `diag_*` après les chiffres et ne montre donc jamais le
  dernier numéro. *Un doublon de numéro ne se voit pas au moment où on le crée ;
  il se voit quand on compte, et il faut compter exprès.* Le plus haut numéro
  occupé était alors `91` ; il est `202` au 16 décembre 2026.

---

## 7. Ce que la carte web sait faire, depuis le 1ᵉʳ septembre

`cartes/export_web.py` a été réécrit pour la trame datée. L'affirmation qui
tenait toute son architecture — *la géométrie d'un atome ne change jamais* — est
devenue fausse avec `atom_geom_anr`, et la brancher sans toucher au reste aurait
produit une carte qui se trompe **en silence**.

Ce qui est posé : `communes.json` porte par atome une **liste de versions**
`v: [{a, k, c, g, r}]` ; la signature couvre la composition **et** les `poly_id`
en vigueur ; `annees_candidates()` lit la troisième famille de bornes ; le nom
de fichier est le md5 du **contenu sérialisé**, la signature d'entrée ne servant
plus qu'à décider ce qu'il faut recalculer. Un intervalle sans géométrie s'écrit
**comme vide** (`g: null`) et la commune n'est pas dessinée — ne rien écrire
n'est pas neutre quand le lecteur en aval prolonge la version précédente.

Le repli est écrit, pas subi : chaque version porte `r`, chaque unité porte
`n_anr` et `n_repli`, et la page affiche séparément l'export sans épaisseur,
les communes en repli à cette année, et celles qu'aucune source ne sait
dessiner.

**Deux choses ne se vérifieront qu'après un export réel complet** : le poids
(attendu 92 Mo → deux à trois fois plus) et la **coïncidence visuelle** des
limites cantonales et communales sur une année où ANR édite un polygone — c'est
là, et seulement là, que se verrait une erreur d'ordre d'opérations.

---

## 8. Comment tout se rejoue

```bash
cd ~/Téléchargements/projet_carte/sql
./rebuild.sh                 # load.sh → GEOFLA → 05 → 06 → 07 → 11 → 15
./rejouer_apres_rebuild.sh   # le reste de la chaîne, dans l'ordre
./controle_gay.sh            # contrôle indépendant, facultatif, exige gdal-bin
```

`rebuild.sh` est **destructif** — `load.sh` fait `DROP SCHEMA histgis CASCADE` —
et c'est voulu : `geom_correspondance.csv` et les CSV de `build/` sont lus par
`socle.sql § 02`, rejouer `05` seul ne servirait à rien.

**Lire « Qui dépend de qui » dans `sql/README.md` avant de rejouer un fichier
isolé**, et `sql/CHAINE.md` pour l'inventaire complet. Deux mécanismes cassent la
chaîne sans le dire : un fichier qui crée des unités ne peut pas être rejoué tant
qu'un autre les référence (clé étrangère), et la suppression de ses atomes emporte
par cascade ce que d'autres ont posé dessus. **Un résultat obtenu sur une base à
demi reconstruite est indiscernable d'un résultat juste.**

**Piège de propagation** : si seuls les `.sql` circulent entre les deux dossiers,
`build/`, `geom_correspondance.csv` et les notes peuvent être périmés d'un côté
sans que rien ne le signale. Le correctif Marseille est resté sans effet une
journée entière pour cette raison.
