---
name: decoupe-ville
description: >
  Découper une ville multicantonale de histgis (projet_carte) à partir d'un texte de délimitation —
  une suite de rues, places, cours d'eau, voies ferrées, le plus souvent tirée de Gaudillère
  (Atlas des circonscriptions électorales) ou d'un décret. Trace la ligne dans la voirie BD TOPO
  depuis QGIS, l'éprouve, pose les ancres de fraction, l'écrit dans cartes/coupes_ville.csv et joue
  sql/villes.sql § 98. À utiliser dès que l'utilisateur donne le nom d'une ville suivi d'une
  énumération de voies ou d'une rivière séparatrice (« Moulins : route de Decize, rues de
  Decize, des Potiers… », « Montluçon séparation le Cher »), colle un extrait de Gaudillère ou de
  décret décrivant une limite entre cantons d'une même commune, parle de couper, découper, trancher
  une ville entre ses cantons ou circonscriptions, ou mentionne coupes_ville, trace_texte,
  pose_coupe ou une des 315 villes à découper — même sans dire « skill » ni « découpe ».
---

# Découper une ville multicantonale sur son texte

Le projet `histgis` (`~/Téléchargements/projet_carte`) a 315 villes dont le territoire est
partagé entre plusieurs cantons, pour 750 coupes internes (une de moins que de fractions, par
ville). Leurs fractions partagent en base le polygone de la commune entière : la limite qui les
sépare n'existe nulle part. Ce skill la trace, ville par ville, depuis le texte que l'utilisateur
fournit.

**315, pas 119.** L'ancien compte « 119 villes, 214 coupes » ne gardait que les villes dont les
fractions ont une géométrie GEOFLA ; il écartait les 196 villes dont les fractions viennent du COG
(`atom_geom.source = 'fraction_cog'` — Bourg, Laon, Vichy, Soissons…), qui se découpent pareil.
Corrigé le 26 septembre 2026. Deux conséquences : la trame IRIS (`iris_ville`) ne couvre que les
119 — une ville COG a 0 IRIS, on trace sur la seule BD TOPO ; et le tableau de suivi
`cartes/sorties/villes_decoupage_cantonal.xlsx` (état par ville : faite, partielle, à faire)
compte les 315. Il se régénère par `python3 cartes/tableau_villes.py` (un quart d'heure en
novembre 2026 : il joue la recette de `98` à blanc ; le lancer en arrière-plan, sans délai — un
`timeout` qui tue le script laisse sa requête tourner dans PostgreSQL, à arrêter par
`pg_cancel_backend`, et le relancer derrière l'attend) ; la colonne « Remarques » est recopiée de l'ancien fichier, et une ville
nouvellement tracée prend la remarque du dictionnaire `REMARQUES` du script, à compléter à
chaque ville.

## La règle du jeu — décidée par Adrien le 24 septembre 2026

**Au plus près du texte, même imparfait.** La précision des textes (numéros de voirie, « la place
au-devant de la maison Doyon ») dépasse toujours les données ; attendre la perfection bloquerait
les 750 coupes. On trace ce qu'on peut, et on écrit dans la note de la coupe, point par point, ce
qui est approché et pourquoi. Une approximation dite est un résultat ; une approximation tue est
une erreur qui attend son lecteur.

**Le texte fait foi** (`METHODE.md`). Quand le texte et une autre source divergent — une note
entre crochets, une limite IRIS, un arbitrage antérieur —, on suit le texte et on chiffre la
divergence. Si l'utilisateur arbitre contre le texte, on applique, mais on dit au même tour ce que
ça coûte (quelles communes, quelles surfaces, quel contrôle le signalera).

**Voirie : BD TOPO de l'IGN, jamais OpenStreetMap.** OSM est sous ODbL ; le `LISEZMOI.md` l'exclut
parce que le projet alimente Wikipédia. La BD TOPO est sous Licence Ouverte et vient du même WFS
que les IRIS.

## Les outils — tous dans le dépôt

| outil | où il tourne | rôle |
|---|---|---|
| `cartes/recupere_voirie.py <insee>` | shell | BD TOPO : voies nommées, tronçons, eau, voie ferrée → `cartes/sorties/voirie/` |
| `cartes/trace_texte.py` : `trace()`, `trace_eau()`, `trace_mixte()` | **hors du QGIS ouvert** (ci-dessous) | construit la ligne dans le réseau |
| `cartes/qgis_sans_ihm.py <script.py>` | shell | exécute un script de tracé dans un QGIS à lui, sans interface |
| `cartes/rendu_sans_ihm.py` : `rendu()` | via `qgis_sans_ihm.py` | une image PNG de la carte, sans le QGIS ouvert |
| `cartes/pose_coupe.py` | shell | découpe d'essai (une ou plusieurs lignes), ancres, écriture, recette |
| `cartes/desboucle.py in.wkt out.wkt` | shell | retire les recoupements d'une ligne (`ST_IsSimple` faux) |
| `cartes/pont_qgis.py` | shell | `villes` (les 315), `ping`, captures d'écran |
| `sql/villes.sql § 98` | psql | charge les CSV, dérive les polygones au tirage |

**Dossier de travail d'une ville : `cartes/sorties/decoupes/<insee>_<nom>/`** (hors dépôt), par
exemple `13001_aix-en-provence/`. Code INSEE de la commune (2A/2B pour la Corse), nom COG en
minuscules sans accents, mots liés par des tirets (`saint-martin-d-heres`, `le-puy-en-velay`). Un
seul dossier par commune : un second régime ou une seconde campagne va dans un sous-dossier daté
(`1801/`, `1973/`, `2012/`) ou nommé (`cantons/`, `circo28/`), jamais dans un dossier voisin. Pas
d'abréviation : `aix` a désigné Aix-les-Bains à côté d'Aix-en-Provence, `vitry` Vitry-le-François à
côté de Vitry-sur-Seine. Un lot de plusieurs villes : `decoupes/lot_<thème>/`. Les anciens noms
`decoupe_<ville>/` ont été convertis le 17 décembre 2026 (table dans
`docs/journal/renommage_decoupes_2026-12-17.csv`). Le bâti BD TOPO (`batiments.geojson`) se
supprime une fois la ville écrite : il se retélécharge.

**Les calculs de tracé tournent hors du QGIS de l'utilisateur**, par `qgis_sans_ihm.py`, qui
fournit `trace*()` déjà chargés. Le 25 septembre 2026, une intersection de deux réseaux entiers
lancée par `execute_code` a fait tomber GEOS et avec lui le QGIS ouvert d'Adrien. Son QGIS sert à
MONTRER ; s'il est fermé, `rendu_sans_ihm.py` produit l'image. Le connecteur MCP `qgis`
(`mcp__qgis__*`) ou `cartes/pont_qgis.py` y donnent accès. Interpréteur système :
`/usr/bin/python3` — le python de miniforge n'a pas PyQGIS. Le core dump à la fermeture d'un
script autonome est bénin : les fichiers sont écrits avant.

## Déroulé

### 1. Situer la ville dans la base

Trouver l'INSEE (`python3 cartes/pont_qgis.py villes`), puis lister ses fractions, leurs cantons et
leurs périodes — requête dans `references/requetes.md` § 1.

Ce que cette liste décide :
- **combien de lignes** : il en faut une de moins que de fractions *à la même date* ;
- **quel régime le texte décrit.** Montluçon a deux cantons de 1870 à 1985 (Est, Ouest) et cinq
  ensuite ; « séparation le Cher » ne décrit que le premier. Une ligne ne vaut que pour le régime
  dont elle a le nombre de morceaux ;
- **les directions** que portent les noms (Nord, Sud, Est, Ouest), qui serviront aux ancres.

**Dater la ligne.** Gaudillère décrit les limites anciennes avec les noms de rues de son époque
(1995) : un nom récent date la *rédaction*, pas la limite. À Moulins, l'avenue Edmond-Michelet
(nom postérieur à 1970) décrit une limite inchangée de 1815 à 1985 — Adrien l'a confirmé. Par
défaut, pose la ligne sur toute la période où les mêmes fractions coexistent, et demande si le
texte ne dit rien de la date.

### 2. Récupérer la voirie

```bash
/usr/bin/python3 cartes/recupere_voirie.py <insee>
```

Marseille, Lyon et Paris sont codées par arrondissement dans la BAN comme dans les IRIS ; le script
s'en charge. Un zéro pour ces trois villes n'est jamais la bonne réponse.

### 3. Retrouver chaque élément du texte

Chercher chaque nom dans `<insee>_voies.geojson` (`nom_voie_ban`), accents neutralisés. `trace()` se
rabat sur les tronçons pour les voies que `voie_nommee` ignore (« Route de Decize »).

- **Les notes entre crochets du texte** (« rue des Épiés [aujourd'hui rue Schneider] ») donnent la
  concordance moderne : les utiliser.
- **Un nom ambigu se tranche par la géométrie** : prendre le candidat qui touche ses voisins du
  texte. « Michelet » à Moulins : l'avenue Edmond-Michelet est à 38 m de l'avenue de la Libération,
  la rue Michelet à 1 079 m.
- **Un élément à plusieurs centaines de mètres de la chaîne est mal identifié**, même si une note
  le propose. La place Saint-Pierre de Vienne, 552 m hors chaîne, a été écartée contre la note du
  texte.
- **Un nom introuvable** (renommé, disparu : place Modène, rue du Pont-Guinguet) est sauté : la
  ligne passe par le plus court chemin entre ses voisins. Le dire dans la note, avec la longueur
  du trou qu'il comblait sans doute.

### 4. Tracer

Dans QGIS (`execute_code` ; chaque appel a un espace de noms neuf, donc ré-exécuter le module) :

```python
exec(open("/home/adrien/Téléchargements/projet_carte/cartes/trace_texte.py").read())
ligne, rapport = trace("<insee>", ["Route de Decize", "Rue de Decize", ...])   # voies, dans l'ordre du texte
# ou, pour « séparation <rivière> » :
ligne, rapport = trace_eau("<insee>", "le Cher", "1900-01-01")
print("\n".join(rapport))
open("/tmp/.../<insee>.wkt", "w").write(ligne.asWkt(2))
```

Lire le rapport avant toute chose : écarts entre éléments consécutifs, noms sautés, boucles
retirées, `simple = True`. Une ligne non simple ne se découpe pas proprement.

`trace_eau` prend l'axe *fictif* du cours d'eau (au milieu de la surface en eau), le plus court
chemin à travers les bras, et ne garde que la **traversée** de la commune : là où la rivière est
la limite communale, elle sépare la ville de sa voisine, pas deux cantons.

**`trace_mixte` pour un texte qui enchaîne rues, rivière, voie ferrée et limites** (« cours de la
Meuse jusqu'à la limite de Warcq, rue Voltaire, voie ferrée jusqu'au pont du faubourg du Theux ») :

```python
L, r = trace_mixte("08105", [("commune", "08497"),          # « la limite de Warcq »
                             ("eau", "meuse"), ("voie", "Rue Charles Gilbert"),
                             ("voie", "Rue Voltaire"), ("fer",), ("eau", "meuse")])
```

Étapes : `("voie", nom)`, `("route", "D7N")` — une route par son numéro actuel (`cpx_numero`) : les
routes nationales déclassées en 2006 ont changé de numéro, la RN7 d'Aix-en-Provence est la D7N, la
RN96 la D96 et, en ville, la « route de Sisteron » —, `("eau", mot du toponyme)`, `("fer",)`, `("bord",)`, `("commune",
insee)` — la limite d'une voisine NOMMÉE —, `("commune", insee, "1960-01-01")` — une commune
DISPARUE à une date où elle existait (« l'ancienne commune de Montcy-Saint-Pierre »), `("point", x,
y)` — un repère que rien ne localise, ou la jonction avec une autre ligne. En premier ou en dernier,
un élément non-voie est un départ ou une arrivée, pas un parcours ; au milieu, il est longé.

Préférer `("commune", insee)` à `("bord",)` quand le texte nomme la voisine : à Charleville-Mézières,
« le bord » faisait partir la ligne de l'autre bout de la ville, par 6,5 km de Meuse. Et **regarder
chaque ligne** (`rendu_sans_ihm`) avant de passer à la suivante : trois départs faux sur cinq lignes
ne se voyaient que sur l'image.

**Des cantons numérotés (Troyes-1, -2, -3) ne disent pas de direction.** Les attribuer par leurs
communes de banlieue à la date : le secteur de la ville qui touche Lavau et Pont-Sainte-Marie est
la part urbaine du canton de Lavau (requête dans `references/requetes.md` § 7). Et c'est aussi le
contrôle final : chaque morceau doit toucher surtout des communes de son propre canton.

**Où une limite interne touche le bord : au point triple.** Hors de la ville, deux cantons sont
séparés par la limite entre deux communes voisines ; la limite interne doit l'atteindre là où ces
deux voisines se rencontrent sur le bord. Quand le texte s'arrête avant (Troyes, rue Jeanne-d'Arc,
340 m), finir par `("point", x, y)` = ce point triple : `trace_mixte` le rejoint par les rues.
Finir sur une voie sans repère est risqué : le traceur prend alors son bout le plus éloigné de
l'élément précédent, qui peut être le mauvais bout ; à Troyes le chemin est revenu sur ses pas et
la règle anti-boucle a effacé 790 m de limite.

**Un `("point", x, y)` EN TÊTE n'est qu'un départ** : `trace_mixte` prend sur la première voie le
sommet le plus proche du point (à 15 m près), sans aucun parcours par les rues. Seul un point EN
FIN est rejoint par les rues. Pour qu'une ligne aboutisse à un point triple éloigné de sa première
voie, la tracer à l'envers (Villejuif 1976, part de L'Haÿ : le point triple Cachan / L'Haÿ était
ignoré en tête, la ligne partait à 435 m du bord). Et un départ `("commune", insee)` choisit le
sommet de la première voie le plus proche de l'élément suivant parmi ceux à moins de 60 m de la
voisine : sur une rue qui longe un AUTRE bord (Vincennes, rue Diderot, à 56 m de Montreuil), il
part du milieu de la rue et double la suivante ; partir alors du bout exact par un `("point")`.

**Des axes en étoile** (« les trois axes » de Troyes) partent d'un même centre : tracer le premier,
puis faire partir les autres de son bout exact (`("point", x, y)`), sinon il reste un triangle.

**Une ville à N cantons, c'est N-1 lignes au moins, qui se rejoignent.** Faire démarrer une ligne là
où une autre s'arrête (`("point", x, y)` = le bout exact de l'autre) ; `98` et `pose_coupe.py`
raccordent chaque bout au plus proche du bord *ou des autres lignes*, puis calent le tout à 1 m.

### 5. Les bouts de la ligne

Mesurer la distance de chaque bout au bord communal (`references/requetes.md` § 2). Trois cas :

- **Le texte va d'un bord à l'autre** (Moulins) : rien à faire.
- **Une voie du texte longe le bord communal** (la route de Decize, 167 m) : elle y est limite de
  commune, pas de canton. `pose_coupe.py --rogner 10` retire ce qui court à moins de 10 m du bord.
  Indispensable quand la bande laissée a une vraie surface ; sous 1 m², c'est de la poussière de
  calcul que la recette ignore.
- **Le texte s'arrête avant le bord** (Vienne : il ne décrit que « la ville », jusqu'aux portes) :
  mesurer d'abord si la ligne du texte suit une limite d'IRIS (§ 3 des requêtes). À Vienne, 72 %
  de la ligne est à moins de 15 m de la limite entre grands quartiers INSEE : cette limite a servi
  à prolonger, et la composition texte + IRIS est au § 4. À Moulins, 14 % seulement : **les IRIS ne
  suivent pas partout les cantons**, et sans accord mesuré il faut demander à l'utilisateur plutôt
  que prolonger en ligne droite. Le raccord automatique de `98` ne vaut que pour quelques dizaines
  de mètres ; au-delà, c'est du dessin, pas un raccord.

### 6. Éprouver, puis écrire

```bash
/usr/bin/python3 cartes/pose_coupe.py <insee> --wkt <fichier.wkt> --de 1870-01-01 --a 2013-01-01 \
    --ancre '<atome>=nord' --ancre '<atome>=sud'            # à blanc
```

Il découpe la commune exactement comme `carte_coupe_ville()` le fera, avec les autres lignes déjà
posées pour la ville, et dit : morceaux, aires, fractions attendues à la date, CONFORME ou non.
**Une ville à plusieurs lignes se passe en une fois** : `--wkt l1.wkt --wkt l2.wkt …` (et une
`--note-fichier` par ligne, dans le même ordre) ; aucune ligne seule ne rend le bon nombre de
morceaux.

**Si deux cantons sortent soudés**, éprouver chaque ligne SEULE (chacune doit couper en deux), puis
tester dans quel morceau tombe un point de chaque canton attendu (`references/requetes.md` § 6) :
la paire soudée désigne la jonction qui fuit.

**Ancres** : `ATOME=direction` (nord, sud-est…) prend le morceau le plus loin dans cette direction
depuis le centre de la commune ; c'est la lecture du nom du canton. Quand le nom ne dit rien
(« 1er canton », « Nord-Centre ») : `ATOME=POINT(x y)`, un point choisi en regardant la carte.

**Écrire systématiquement — règle d'Adrien, 13 octobre 2026.** Dès que la découpe est CONFORME à
blanc et que l'image a été regardée, on écrit, sans demander l'accord : rédiger la note
(§ ci-dessous) dans un fichier, relancer avec `--note-fichier <note.txt> --ecrire`, puis faire
toute la suite d'un trait (contrôle `carte_coupe_ville` à une date de chaque régime,
`a_inscrire_en_base.md`, `REMARQUES` de `tableau_villes.py` et régénération du xlsx, pièges du
jour dans ce skill, sources rangées hors du scratchpad, tables `public.<ville>_*` supprimées).
Les lectures douteuses ne retardent pas l'écriture : elles sont dans la note, chiffrées, et dans
le compte rendu comme questions ; une ligne se réécrit. Si la session refuse une écriture
(permissions), le dire et donner la commande prête, sans la contourner. Le script refuse d'écrire une découpe non conforme, et
imprime la ligne de recette de la ville : **lire la recette, pas le code de retour** — une ligne
qui ne ferme pas rend zéro comme une ligne juste.

**Plusieurs villes d'affilée** (7 décembre 2026) : `--ecrire --sans-rejouer` écrit les CSV
sans jouer `98` ; jouer `98` une fois à la fin (`psql -d histgis -1 -v appliquer=1 -v etape=98 -f
sql/villes.sql`, en arrière-plan) et lire la recette de chaque ville. **Une fraction qui
change de code** (Lunéville : 9914/9915 jusqu'en 1871, puis 5417/5418) : `pose_coupe.py` compte
toutes les ancres données à la date d'essai ; passer deux fois, une par régime de codes, avec
la même ligne et la même `--coupe-id`. **Un prolongement que le texte ne dit pas** se choisit
par la population (IRIS au prorata des logements contre la fraction légale) quand les variantes
s'écartent : Saint-Maixent, 58 % tout droit contre 68,5 % par la D24, 67,9 % légal.

### 7. Montrer

Exporter la découpe et la ligne en GeoJSON (`references/requetes.md` § 5 — jamais une sous-requête
d'URI PostGIS dans QGIS 3.22, qui part en core dump), les charger dans QGIS avec les voies du texte
en rouge, puis capturer. **Attendre le rendu** : une capture prise juste après un `set_canvas_extent`
montre l'ancien cadrage. Envoyer la capture à l'utilisateur.

## La note de la coupe

C'est la seule trace de ce qui a été décidé ; elle sera relue dans six mois par quelqu'un qui n'a
pas suivi la conversation. En ASCII, comme les notes existantes. Dans l'ordre :

1. `TEXTE.` (ou `TEXTE dans la ville, IRIS au-dela.`) et la source :
   `Gaudillere, Atlas des circonscriptions electorales (1995)`, page si connue ;
2. le texte cité, avec les concordances entre parenthèses ;
3. `Trace :` la méthode (plus court chemin BD TOPO, axe fictif du cours d'eau…) ;
4. `APPROCHE :` chaque approximation numérotée, chiffrée (mètres, hectares) ;
5. `DATE :` sur quoi repose la période de validité ;
6. l'accord avec les IRIS, en pourcentage — il renseigne les villes suivantes.

## Ce que la base ne sait pas : `cartes/a_inscrire_en_base.md` — règle d'Adrien, 25 septembre 2026

Découper une ville révèle souvent ce qui manque à la base :
- une unité absente (Bourg-en-Bresse-I, II, III ; Bourg-Couronne) ;
- une appartenance qui commence au COG et pas au décret (Oyonnax 1998 contre JO 1982 ; Aix
  1992 contre 1982) ;
- un décret peut-être annulé (Lisieux 1985) ;
- une géométrie de cible fausse avant une fusion (Lisieux avant 1960).

**Le skill n'écrit jamais ces corrections en base.** Il n'écrit que des lignes et des ancres.
Chaque constat va dans `cartes/a_inscrire_en_base.md`, sous la ville, avec :
- la source (décret, JO, page ; fichier local) ;
- ce que la base contient aujourd'hui (fractions, dates, noms) ;
- ce qu'il faudrait inscrire (unités, fractions, périodes, communes rurales) ;
- les lignes et ancres déjà prêtes qui en dépendent (points des ancres à poser).

C'est Adrien qui décide et inscrit, par un SQL numéroté ; l'entrée passe alors dans « Fait ».
Quand il demande explicitement l'inscription (10 octobre 2026, `sql/108`, Aurillac, Falaise,
Saint-Flour) : un fichier numéroté sur le modèle de `104` (à blanc par défaut, `-v appliquer=1`,
table de trace qui garde l'ancienne unité et le contenu de ce qui est retiré, garde-fous sur l'état
fautif, recette lue depuis le modèle), déclaré dans `sql/rejouer_apres_rebuild.sh` (avant `98`) et
dans l'inventaire de `sql/diag/diag_passages.sql` ; puis `98` sous `appliquer`, le tableau, et l'export
des départements touchés. Relire les décrets avant d'écrire : les codes (1502 = Aurillac-I) se
vérifient sur les communes rurales que la base leur donne à une date sûre. Une fraction garde son
code quand ses communes changent d'unité : ce sont les ancres de la ligne qu'on réécrit.
Relire le fichier avant chaque ville : une entrée peut déjà concerner la ville suivante. Le
signaler dans le compte rendu (« ajouté à `a_inscrire_en_base.md` : … »).

## Rendre compte à l'utilisateur

Court, en français : un tableau des fractions avec leurs hectares, la méthode en deux phrases, les
approximations en liste, et **les questions qui restent** (une page, une date, un morceau à
attribuer). Envoyer la capture. Le compte rendu vient APRÈS l'écriture (règle du 13 octobre 2026),
pas pour la demander. Ne pas commiter sans qu'il le demande.

## Un plan sans texte : extraire le trait, le recaler, le suivre dans la voirie

Roubaix 1994 (3 décembre 2026, AM Roubaix 6Fi82/15) : un plan colorié, aucun texte. Lire les rues
à l'œil sur une photocopie au 1/18 000 laissait des doutes de 30 à 50 m à chaque pâté de maisons.
Ce qui a marché, scripts dans `cartes/sorties/decoupes/59512_roubaix/` (hors dépôt, à reprendre tels
quels en changeant les chemins) :

1. **Extraire le trait** (`extrait.py`) : l'image native du PDF (`pdfimages -j`, pas
   `pdftoppm`), pixels sombres (max RVB < 110), ouverture morphologique 7×7 (`scipy.ndimage`) —
   les rues fines et les lettres disparaissent, le trait épais des limites reste ; garder les
   composantes de plus de 500 px de diagonale dans une fenêtre qui exclut le cadre.
2. **Recaler** (`icp.py`) : affine de départ sur trois points sûrs (bouts des lignes déjà posées),
   puis ICP — polynôme de degré 1, 2, 3 — sur le contour `cible_ville` et les lignes déjà
   posées qui coïncident. Médiane 8 m, 90 % sous 20 m, mais 30-40 m localement : une photocopie
   se déforme.
3. **Mesurer avant de choisir** : pour chaque voie, la longueur à moins de 20 m du trait ; par
   tranche de 100 m, la distance médiane du trait à chaque candidate. C'est ce qui a montré la
   rue d'Avelghem (6-14 m) contre la Grande-Rue (30-50 m), qu'on aurait gardée par habitude.
4. **Suivre** (`suivi.py`) : plus court chemin dans les tronçons BD TOPO, coût = longueur ×
   (1 + écart/12 m)² ; ou, quand il zigzague d'un pâté à l'autre (trait à mi-chemin de deux
   rues), restreint aux voies lues (`["noms", départ, arrivée, [NOMS]]`, les noms de tronçons
   en majuscules abrégées : `R JULES GUESDE`). Là où aucune voie actuelle n'est à moins de
   25 m (quartier rénové), reprendre le trait point par point et le dire. `desboucle.py` après.
5. Les étiquettes de rue du plan disent de quel côté est la rue : à Roubaix « quai de
   Wattrelos » et « quai du Sartel » écrits dans l'Est mettaient le canal dans l'Est.

Source `main`, `--ancres-datees` (les mêmes fractions ont une autre limite avant).

**Un cadastre où la limite de canton double les limites de section** (Caen 1815-1967, 18 décembre
2026, cote 5 Fi 294) : le trait ne s'extrait pas à l'automatique, les tirets du canton se confondent
avec les tiret-point des sections. Lire la légende, suivre le trait à l'œil sur des recadrages en
pleine résolution, le numériser point par point (`trait_plan.py`), recaler par une affine sur les
points triples communaux (`atom_geom` des voisines, pas `cible_ville` : l'atome successeur de la
ville a la géométrie moderne) et deux carrefours sûrs, puis `suivi.py` (scipy : `/usr/bin/python3`).
Là où le suivi libre s'écarte de plus de 100 m (échangeur routier), reprendre le trait en segments
droits et le dire. Un nom ancien se retrouve par la voie qui longe le trait (cours Sadi-Carnot =
cours Général-de-Gaulle, absent de la BAN : le chercher dans `nom_collaboratif_gauche`).

**Contrôler des lignes tracées sur texte avec un plan imprimé de la ville** (Caen, plans Blay 5 Fi 854
de 1973 et 5 Fi 863 de 1982, 18 décembre 2026 ; `cartes/sorties/decoupes/14118_caen/controle_plans/`) :
- **ne pas recaler sur deux points** : une similitude sur le château et un stade donnait de bonnes
  superpositions au centre et 100 à 160 m d'erreur au nord-ouest, d'où de faux écarts de 38 ha.
  `local.py` cale la voirie BD TOPO (rues nommées, importance ≤ 5) sur les routes du plan, fenêtre
  de 600 px par fenêtre, par une translation : il prend le maximum du flou large moins le flou serré
  de l'obscurité, qui fait ressortir l'intérieur clair entre les deux bords d'une rue. On garde les
  fenêtres au pic net, on ajuste une affine (`affine_local.py`), puis on recommence avec ±60 px.
  Le résultat est à 10 m, et il se contrôle sur des églises et des stades (`vignettes.py`).
- **`ecarts.py`** mesure la distance de la ligne au trait épais du plan, ouverture morphologique de
  9 px pour les tirets, 15 px pour les gros points. Dans un centre dense, les bâtiments noirs
  flattent la mesure : regarder les extraits en pleine résolution (`zoomhd.py`).
- Le plan Blay dessine les **voies en projet** en double tireté, avec leur nom : « Weygand »
  désignait le boulevard Jean-Moulin d'aujourd'hui. C'était le boulevard du Général-Weygand du décret
  de 1982, introuvable dans la BAN : 41 ha y étaient en jeu.
- Les **anciens chemins** que le texte nomme (chemin du Val, chemin aux Bœufs) survivent en sentiers
  sans nom dans la BD TOPO, à côté d'un boulevard récent qui les a remplacés : le plan les montre.
- **Un plan du « nouveau découpage » peut être un projet** : 5 Fi 863 contredit le décret de 1982
  là où le texte est clair (Saint-Gilles, Vaucelles, boulevard Lyautey). On le suit seulement là
  où le texte seul ne suffit pas.

**Un plan à lavis, sans trait** (Roubaix 1886, AM 6Fi21/2 ; `icp86.py`, `bleu86.py`) : la
limite est le bord d'une couleur. Lisser une « bleuité » ((V+B)/2 − R, filtre 9 px sur
l'image réduite au quart), seuiller dans le cadre de la carte, garder la plus grande
composante, en prendre le bord. Recaler par SIMILITUDE (pas d'affine libre : l'ICP affine
sur le seul canal s'est effondré sur un point) sur une ligne d'eau longue et courbe, le canal.
Le lavis s'arrête aux fronts bâtis, pas à l'axe de la rue : 30-40 m d'écart régulier d'un
seul côté, c'est la rue.

## Pièges déjà rencontrés

- **Une ancre sur une fraction qui n'existe pas** (`33527#9403`, Saint-Maur 1968, 14 novembre 2026) : `pose_coupe.py` l'accepte à blanc et l'écrit dans `coupes_ville_ancres.csv`, mais `98` échoue ensuite sur la clé étrangère `coupe_ville_ancre_atom_id_fkey`, et TOUTES les écritures suivantes échouent avec elle (huit villes en une journée) — le journal dit CONFORME plus haut, l'ERROR est plus bas. Un régime absent de la base se pose en `--morceaux N` SANS ancre ; n'ancrer que des `atom_id` présents dans `atom`. Après une file d'écriture, `grep -l ERROR cartes/sorties/decoupe_*/ecriture*.log`.
- **Une fraction créée par une passe jouée APRÈS `98`** (Sarcelles 1964, 20 décembre 2026) : `sql/cantons.sql § 216` crée ses fractions dans son § 0, et la chaîne le joue loin après `98` ; leurs ancres auraient fait échouer `98` (clé étrangère). Le § 0 se joue seul avant `98` (`-v atomes=1 -v etape=216`, étape de `rejouer_apres_rebuild.sh`), et le rejeu de `216` ne supprime plus ces atomes (seul `defaire` le fait : la clé étrangère des ancres est EN CASCADE, un `DELETE FROM atom` les emporterait sans bruit). Même règle pour toute passe future qui crée des fractions à ancrer.
- **Couper un régime de cantons peut ouvrir un trou de CIRCONSCRIPTION** (Le Mans 1967, 20 décembre 2026). Les circonscriptions de 1958 restent faites des cantons de 1958 jusqu'en 1986 ; si elles sont portées par des fractions qui changent de forme avec le nouveau régime, la carte des circos ne couvre plus que leurs morceaux (1 813 ha sur 5 256). Sans ligne, chaque fraction portait la commune entière et rien ne se voyait, ni à la mesure par commune mère. Après toute ligne nouvelle entre 1958 et 1986 : couverture circo de la ville (`carte_partition(date, 'circo', dep)`) et `t99_bilan` (`99` refuse une ville dont des fractions circo-seules tombent au niveau canton : « fractions et morceaux ne se répondent pas »). Remède : deux niveaux, comme Marseille.
- **Un nom de 1967 disparu se retrouve dans le prolongement** : l'avenue Thiers de Versailles est l'avenue du Général-de-Gaulle (dans l'axe de l'avenue de l'Europe) ; la rue de Tessé du Mans est absorbée par l'avenue de Paderborn et la place des Jacobins. Le texte suivant (décret 91-222, Versailles) dit souvent ce qui change, et donc ce qui reste.
- **Deux écritures en même temps** (Albi et Strasbourg, 15 novembre 2026) : `pose_coupe.py --ecrire` réécrit `coupes_ville.csv` en quelques secondes puis joue `98` (un quart d'heure). Deux écritures lancées à des moments différents ont survécu, mais deux réécritures simultanées du CSV perdraient des lignes : mettre les passes en file (une boucle `for`), jamais deux `--ecrire` en parallèle ; après coup, compter les lignes de la ville dans le CSV et dans `coupe_ville`.
- **Un cours d'eau seul** : `trace_mixte(insee, [("eau", "Tarn")])` plante (IndexError) ; une traversée de rivière se trace par `trace_eau(insee, "le Tarn", date)`.
- **Les canaux portent un seul nom sur tout leur réseau** : à Strasbourg, « Canal du Rhône au Rhin » couvre aussi les bassins et quais de la ville (bassin des Remparts, Dusuzeau, port de la Porte-de-l'Hôpital). Une limite décrite par les quais d'une rive se trace mieux sur l'axe du canal (une ligne au lieu de deux lamelles parallèles) ; le dire dans la note. Et dessiner les lignes en tirets d'une autre palette que les cours d'eau, sinon l'image trompe.
- **Les limites internes qu'un texte ne donne pas** (un texte de circonscription ne donne que les
  limites entre circos) : chercher d'abord dans `cantons/communes_coupees_1973_1984.csv` — le JO
  intégral des décrets 1973-1984 pour chaque commune coupée —, et dans `jorf_txt/*_col.txt` quand la
  colonne `texte` est tronquée (2 000 caractères). Une source primaire locale vaut mieux qu'une
  recherche en ligne ; c'est ce qui a donné les cinq limites de Charleville-Mézières.
- **Un canton en plusieurs morceaux** (Lisieux, 1er canton : « partie nord », « partie sud ») :
  une ancre par morceau, même `atom_id` répété (`--ancre '19690#1421=POINT(…)'` deux fois).
  `carte_coupe_ville()` réunit les morceaux d'une fraction. Une partie qui est un ÎLOT au milieu
  de la ville se trace comme une ligne FERMÉE (premier point = dernier) : `98` ne raccorde pas
  une ligne fermée. Le texte d'un îlot revient à son point de départ, souvent en citant deux fois
  la même rue (« rue P.-Banaston … Sainte-Marie, P.-Banaston, F.-Daulne »).
- **Des lignes de dates différentes** (le 1er canton depuis 1960, la limite II/III depuis 1985) :
  écrire en plusieurs passes de `pose_coupe.py`, une par date de départ, chacune éprouvée à une
  date de son régime. Les ancres déjà posées pour les autres fractions entrent dans le contrôle ;
  celles d'une fraction sans canton à la date sont ignorées au tirage (le 3e canton en 1970).
- **Une commune qui a absorbé une voisine** : `insee_mvt` (Lisieux + Saint-Jacques, 31 janvier
  1960 : 278 ha → 1 308 ha dans l'ANR). Un texte dont les rues vont jusqu'à la limite actuelle
  décrit la ville d'après la fusion : la ligne ne peut pas valoir avant.
- **« Je n'ai pas de source »** : Oyonnax et Bourg-en-Bresse l'étaient, et leur décret (82-77,
  JO du 26 janvier 1982) était dans `cantons/communes_coupees_1973_1984.csv` et
  `jorf_txt/JORF_19820126_21_col.txt`. Toujours chercher avant de conclure.
- **Pas de décret dans le dépôt : la page Wikipédia « Liste des cantons de <département> »** —
  règle d'Adrien, 7 octobre 2026, pour toute ville dont on n'a pas encore le texte. Sa section
  d'histoire donne, changement par changement, la référence du texte (arrêté de l'an X, loi,
  décret) avec le lien Gallica ou Légifrance, et parfois la page du plan de Gaudillère. La lire
  AVANT toute autre recherche en ligne et avant toute déduction (IRIS, rivière, bureaux de vote) :
  `curl "https://fr.wikipedia.org/w/index.php?title=Liste_des_cantons_des_Bouches-du-Rhône&action=raw"`.
  Wikipédia indique la source, elle ne la remplace pas : le texte se cite depuis le JO ou le
  Bulletin des lois. Pour Arles elle a donné l'arrêté du 17 frimaire an X (Bulletin des lois,
  an X, p. 209), que ni le dépôt ni la recherche libre n'avaient trouvé. Gallica demande de cocher
  « Je ne suis pas un robot » : ne pas contourner, demander à Adrien d'ouvrir la page.
- **Une voie ferrée à plusieurs voies** : le plus court chemin dans le réseau ferré peut descendre
  jusqu'à la gare et remonter par la voie parallèle — une boucle de 10 m de large que la règle
  anti-boucle (1 m) ne voit pas (Bourg, 2 km). Prendre une seule voie : sous-chaîne
  (`ST_LineSubstring`) de la composante principale qui passe par le point de départ.
- **« Au Nord de la voie ferrée » quand la voie court du sud au nord** (Oyonnax) : le nom ne
  tranche pas. Mesurer les contacts de chaque morceau avec les communes des deux cantons, et
  DEMANDER : Adrien a donné le Nord à la partie est, contre la lecture par le centre de gravité.
- **« Son prolongement »** (impasse des Granges-Bardes jusqu'à la voie ferrée) : prolonger dans
  l'AXE de la voie, pas vers le point le plus proche ; même chose pour une route qui s'arrête
  avant le bord dans la BD TOPO (D1083 à Bourg, 131 m).
- **Un régime que la base ne connaît pas** (Bourg-en-Bresse-I, II, III, 1973-1982 : aucune
  fraction, faute d'unité en nomenclature) : tracer quand même, éprouver avec
  `pose_coupe.py --morceaux N` (sans ancre), écrire la ligne SANS ancre, et mettre dans la note un
  point par canton pour le jour où les fractions existeront. `carte_coupe_ville()` ne tire rien
  pour ces dates : les ancres d'un autre régime ne jouent que si leur fraction a un canton PENDANT
  la période des lignes. Aligner les dates de bascule sur celles de `membership` (Bourg :
  1982-01-26, date du JO), sinon les deux régimes se chevauchent.
- **Un texte qui ne décrit que la ville d'une grande commune** (Laon, 45 km² : la ville haute
  seule) : la limite doit rejoindre le bord aux points triples entre communes des deux cantons,
  à plusieurs kilomètres. DEMANDER avant de tracer. Adrien a choisi pour Laon le plus court chemin
  routier jusqu'aux deux points triples (4,5 et 2 km), dit dans la note comme une déduction.
  Contrôle décisif : les contacts de chaque morceau avec les communes des deux cantons.
- **Des voies citées qui montent et descendent un versant** (rampe, escalier, grimpette) ne
  s'enchaînent pas en une ligne : le plus court chemin n'en garde que les bouts voisins. Le dire
  dans la note, voie par voie, avec les mètres réellement suivis.
- **Où trouver le décret d'une ville divisée après 1973** : `cantons/chronologie_cantonale.csv` donne
  la date (« Cr. Aix-N.E., Aix-S.O. et Aix-Centre », 1982-02-02), puis
  `grep -n -i "<ville>" jorf_txt/JORF_<date du JO>_*_col.txt`. Le texte d'un canton donne ses
  limites avec TOUS ses voisins : un texte de circonscription (Gaudillère) n'en donne qu'une
  partie, et parfois en abrégé (il omet « route de Galice, rue de Valcros » à Aix).
- **Un repère qui n'est pas une voie** (« les limites Nord et Est de l'emplacement du lycée
  Paul-Cézanne ») : la couche BD TOPO `zone_d_activite_ou_d_interet` (même WFS, `get_feature()` de
  `recupere_voirie.py` avec une `bbox`) donne l'emprise des lycées, stades, hôpitaux. Suivre les
  côtés nommés du contour, puis recoller les morceaux de ligne en SQL (`ST_LineSubstring` de
  l'anneau, `ST_MakeLine`). Le plus court chemin par les rues ferait le tour du pâté de maisons.
- **Une voie dont le nom ne survit qu'en partie** : la « petite route des Milles » ne porte plus ce
  nom qu'à 2,5 km au sud-ouest ; sa continuation exacte vers Aix s'appelle avenue du Camp-de-Menthe.
  Chercher la voie qui prolonge le bout nommé, sans détour, avant de relier par le plus court
  chemin — et changer de voie au PREMIER croisement avec l'élément précédent.
- **La base peut ne pas avoir de canton à la date du texte** : pour Aix, `membership` n'a rien
  entre 1973 et 1992. La ligne garde la date du texte ; la recette de `98` juge alors la ville au
  premier jour de la période où la base a des cantons (et `pose_coupe.py --date-test` aussi). Le
  signaler à l'utilisateur : c'est un trou de la base, pas de la ligne.
- **Un nom de 1973 n'est pas celui d'aujourd'hui** : la « rue de Damouzy » du décret est l'actuelle
  rue Émile-Nivelet ; la rue de Damouzy actuelle est à 1,3 km. La géométrie tranche (§ 3).
- **Une rivière qui longe une limite ne la croise pas** : l'axe BD TOPO et le contour ANR s'écartent
  de plusieurs dizaines de mètres. Une ligne peut s'arrêter à 100 m d'un angle du contour où elle
  devrait aboutir : ajouter le sommet exact du contour (Charleville-Mézières, L4).

- **Une commune littorale avec des îlots** (Antibes : 13 îlots du cap, 0,58 ha) : la cible est un
  multipolygone, et chaque îlot sort comme un morceau sans ancre. Depuis le 26 septembre 2026,
  `98` et `pose_coupe.py` rattachent au morceau ancré le plus proche tout morceau sans ancre
  qu'AUCUNE LIGNE NE TOUCHE (une partie entière de la cible). Un morceau sans ancre bordé par une
  ligne reste signalé : c'est une ligne qui ne ferme pas.
- **Deux textes d'un même décret qui décrivent la même limite différemment** (Antibes 1985 : Biot
  cite « Orangers, Rostagne, Sables, boulevard du Cap, Salis », Centre saute « Orangers, Salis ») :
  regarder si le raccourci existe sur le terrain. S'il n'existe pas, c'est une abréviation ; la
  prendre au pied de la lettre créerait une poche n'appartenant à aucun canton. Le dire dans la note.
- **Un cours d'eau renommé** (le « vallon des Terriers » de 1973 est le Vallon des Eucalyptus
  actuel) : le reconnaître à ce que le texte en dit (il coupe la limite de Vallauris, il rejoint le
  chemin de Roubion), pas à son nom.

- **La cible suit l'ANR de l'atome-mère** (depuis le 27 septembre 2026, Lille). Les fractions
  n'ont pas d'ANR à elles. Elles retombaient sur le contour GEOFLA d'aujourd'hui, si bien que la
  cible mêlait deux époques : Lille en 1880 comprenait Lomme et Hellemmes (3 633 ha au lieu de
  2 184), et Lisieux avant 1960 comprenait Saint-Jacques. `cible_ville()` prend désormais l'ANR de
  `cassini`. Les lignes déjà posées ont été rééprouvées : seules Bourg (une ancre déplacée) et
  Saint-Quentin (une ancre ajoutée sur la pointe Est de l'ANR) ont demandé une retouche.
- **Les miettes de raccord** : un morceau sans ancre de moins d'un hectare va au morceau ancré
  voisin, dans `98` comme dans `pose_coupe.py` (bouts de lignes contre un contour ANR qui s'écarte
  de la BD TOPO). Au-delà d'un hectare, c'est un vrai morceau, qu'il faut ancrer ou expliquer.
- **Une date sans ligne active n'est pas découpée** : `carte_coupe_ville()` ne rend rien. Avant,
  elle donnait la commune entière à la plus ancienne des fractions ancrées (Troyes en 2000).
- **Des ancres datées** (27 septembre 2026, Lille) : une fraction qui revient dans un autre
  régime avec d'autres limites (les cinq cantons de Lille de 1870 gardent leur numéro en 1889)
  ne peut pas garder une seule ancre. `coupes_ville_ancres.csv` a deux colonnes de plus,
  `valid_from` et `valid_to` : vides, l'ancre vaut toujours (toutes les villes d'avant) ; remplies,
  elle ne joue que sur `[valid_from, valid_to)`. `pose_coupe.py --ancres-datees` écrit les
  ancres de la passe avec `--de`/`--a`, et ne remplace que celles de la même période.
- **Relire le texte suivant pour relire le précédent** : à Lille, le texte de 1889 (« dénomme
  canton Nord l'ancien canton Centre », une limite du Nord-Est à Fives) a montré que le Centre et
  le Nord-Est de 1858 avaient été intervertis, et que le Nord-Est sortait des murs. Quand un
  régime en divise un autre, vérifier que ses lignes tombent bien dans le canton qu'il dit
  diviser.
- **Un texte qui ne décrit qu'un canton** (Lille 1858 : seule la limite du Sud-Ouest est donnée
  hors de la vieille ville) : DEMANDER comment le reste se partage. Pour Lille, Adrien a d'abord
  choisi « tout le hors-les-murs au Sud-Est », puis, au vu du texte de 1889, le prolongement de C-D
  au plus court par les rues ; enfin, il a rattaché le morceau sud hors les murs au Nord-Est (puis à
  l'Est en 1889). Une réponse donnée sur un texte peut changer au texte suivant : garder la ligne,
  réattribuer par les ancres.
- **Une rue du texte hors de la commune** (Roubaix : la « rue Langevin » est la rue du
  Professeur-Langevin, à Croix, qui prolonge la rue de Lille) : elle ne donne que le point de
  départ sur la limite. Chercher un nom introuvable dans les communes voisines
  (`get_feature('BDTOPO_V3:voie_nommee', bbox=…)`) avant de le déclarer disparu.
- **Une limite qui continue d'une ville à l'autre** (Roubaix → Wattrelos : la Grande-Rue de
  Roubaix se prolonge en rue Carnot, la limite Nord / Est aussi) : faire partir la ligne de la
  seconde ville du bout EXACT de la ligne déjà posée (`("point", x, y)`).
- **Une fraction en base que le texte ne connaît pas** (Wattrelos : Roubaix-Ouest de 1892 à 1941,
  alors que le texte n'a que Nord et Est) : le texte fait foi. Ancrer les seules fractions du
  texte, écrire avec un `--date-test` où la base est juste, et consigner la fraction de trop dans
  `a_inscrire_en_base.md`. La recette dit alors « FRACTION SANS ANCRE (base) », pas « LIGNE QUI
  NE FERME PAS ».
- **Des fractions qui existent, mais pas aux dates du texte** (Beauvais 1958-1986 : fractions en
  1870-1941 et 1998-2013, rien entre) : `--morceaux N` accepte des ancres, une par morceau, datées
  avec `--ancres-datees`. Elles joueront quand les appartenances seront inscrites. La recette dit
  « RÉGIME ABSENT DE LA BASE ». Chercher aussi le décret qui suit (82-63 pour Beauvais) : il
  redonne souvent la même limite, plus précisément.
- **Une ancre datée vaut pour sa période, même dans un trou de la base** (27 septembre 2026,
  Boulogne) : quand aucune fraction n'a de canton à la date, `98` fait jouer les ancres datées
  valables à la date, en plus de celles dont la fraction a un canton pendant la portée des lignes.
  La recette distingue « FRACTION ABSENTE (base) » : une ancre valable, sans appartenance à la date,
  et de l'aire perdue. Une fraction de la base sous un code de canton qui n'est pas le sien
  (Boulogne-Nord 1968-1973 sous « Calais-Nord-Ouest ») va dans `a_inscrire_en_base.md`.
- **Une commune annexée restée dans un autre canton** (Chambéry 1961-1973 : Bissy et
  Chambéry-le-Vieux, du canton de La Motte-Servolex) : tracer l'ancienne limite communale (ANR
  d'avant la fusion, partie intérieure à la commune agrandie) comme ligne de la période, et
  écrire avec `--morceaux N --vides-admis K`. Les K morceaux sans fraction en base restent sans
  ancre et ne sont pas tirés ; la fraction manquante va dans `a_inscrire_en_base.md`.
- **Les circonscriptions de 1958 à 1986 suivent les cantons de 1958, pas ceux de 1964, 1973 ou 1982** (20 décembre
  2026). Après un redécoupage cantonal, une ville coupée perd ses circonscriptions (fractions nouvelles sans
  rattachement) : `sql/trous_reports.sql § 217` la met à deux niveaux. Si la carte cantonale de la veille est découpée,
  `lot_circo_veille/genere.py` en reprend lignes et ancres (Bordeaux, Toulon) ; sinon on trace la limite de
  circonscription sur le plan de Gaudillère (Limoges, Nice). Une commune annexée après 1958 garde la circonscription de
  son ancien canton jusqu'en 1986 (Beaune-les-Mines à Limoges) : son ancienne limite devient une ligne de circo.
- **Ne jamais réécrire un fichier SQL pendant que psql le joue** (21 décembre 2026) : psql lit le script au fil de
  l'exécution ; un paragraphe ajouté à `villes.sql` pendant que `98` tournait a décalé la lecture (« relation coupe_OM does
  not exist ») et toute la transaction de `98` est tombée. Attendre la fin de `98`, ou écrire dans un autre fichier.
- **Une boucle fermée pour une enclave** (Perpignan : la partie urbaine de l'Ouest, entourée par
  l'Est) : fermer la ligne (premier point = dernier) ; nettoyer les recoupements par
  `ST_ExteriorRing` du plus grand polygone de `ST_MakeValid(ST_MakePolygon(ligne))`, pas par
  `desboucle.py`, qui casse l'anneau.
- **Des cantons numérotés sans voisins pour les situer** (Le Havre 1888, Rouen : six cantons tout
  urbains) : demander le PLAN. La page de Gaudillère porte souvent un plan avec les numéros ;
  Adrien l'a photographiée pour Le Havre. Elle a aussi tranché un nom douteux (« rue du 129e » :
  le texte imprimé porte bien 329e).
- **Une commune voisine encore à part, mais déjà dans `insee_geofla` de la ville** (Graville,
  annexée au Havre en 1919) : depuis le 2 octobre 2026, `cible_ville` l'écarte tant qu'elle a son
  propre canton. Il écarte aussi un atome absorbé dont toutes les ANR sont closes. Avant, Graville
  après 1919, comme Gap (atome 8884) après 1895, retombaient sur le contour GEOFLA moderne. Tracer
  quand même l'ancienne limite comme ligne : après l'annexion, elle sépare les terres annexées.
- **`--ancres-datees` remplace toutes les ancres de la même fraction dont la période chevauche**
  celle de la passe. Ajouter une ancre de plus à une fraction déjà ancrée (Bléville 1953 et Sanvic
  1955 au 6e, déjà ancré 1888-1964) efface les autres : les remettre à la main dans le CSV, puis
  contrôler `carte_coupe_ville` à une date de chaque période.
- **Une passe dans un trou de la base** (aucune fraction n'a de canton à la date d'essai) :
  `pose_coupe.py` ne voit que les ancres de la passe. Les morceaux déjà ancrés par les passes
  précédentes s'admettent avec `--vides-admis`, puis le tirage réel se vérifie avec
  `carte_coupe_ville` : les ancres datées y jouent.
- **Le scratchpad peut être vidé d'un jour à l'autre** : garder les lignes en cours dans des tables
  `public.<ville>_*`, pas seulement dans des fichiers.
- **Après une retouche à la main d'un CSV** (ancres redatées, ligne retirée), rejouer
  `psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql` : sans `appliquer`, `98` tourne à
  blanc et la recette juge l'ancien contenu de la base (Nancy, 3 octobre 2026).
- **Des fractions sous un autre code la première année** (Nancy 1870-1871 : `24537#9916` à `#9918`,
  département de la Meurthe, puis `#5419` à `#5421`) : une ancre datée par code, sinon la recette
  dit « FRACTION ABSENTE » au premier jour.
- **Des numéros de cantons inconnus** (Nantes, six puis sept cantons) : écrire les lignes avec
  `--morceaux N` sans ancre, donner les points dans les notes, et demander le plan. Les ancres
  s'ajoutent ensuite à la main dans `coupes_ville_ancres.csv`, puis `98` sous `appliquer`. Les
  communes rurales ne donnent que les cantons qui en ont (Nantes-4 par Saint-Sébastien), et une
  déduction sur le reste peut être fausse : le morceau pris pour Nantes-6 était le 5e.
- **Comparer la carte au plan, forme par forme** : à Nantes le plan a montré que la pointe ouest
  (rives et îles de l'ancien Chantenay) était au 7e canton, alors que la ligne de la Loire,
  suivie jusqu'au bord, la donnait au 4e.
- **Plusieurs villes en parallèle** (3 octobre 2026) : un agent par ville, qui trace et éprouve À
  BLANC sans toucher au dépôt (ni `--ecrire`, ni CSV, ni `98`), et rend la commande conforme, les
  `.wkt`, les notes et une image. L'écriture se fait ensuite ville après ville, par une seule main
(la session principale, dès le retour de chaque agent, sans attendre d'accord) :
  deux `--ecrire` ou deux `98` en même temps se marchent dessus. Si `98` rend une erreur de
  syntaxe inattendue, regarder sa date de modification : il peut être en cours d'édition dans une
  autre session ; attendre et rejouer.
- **Des arrondissements en base trop grossiers pour être coupés** (Marseille 1986-2012, 12 décembre
  2026 ; `sql/190`). Les atomes `A132xx` ont 6 à 32 sommets, jusqu'à 450 m des IRIS : on ne coupe
  pas l'arrondissement, on coupe la COMMUNE au niveau circo (fractions `21387#86-k`, les 33 limites
  d'arrondissement IRIS reprises sous un identifiant du régime, plus les lignes des partages), et on
  retire les rattachements d'arrondissement entier sur la période, gardés pour `defaire`.
  Un texte de circonscription qui ne donne que les rues (Gaudillère) ne dit pas de quel côté va
  chaque partie : la loi le dit (« partie située à l'est d'une ligne … »), et Wikipédia la
  transcrit dans les pages de chaque circonscription (API `action=parse`, quelques secondes entre
  deux pages, sinon « too many requests »). Elle a aussi corrigé deux tracés : le BOUT par lequel
  la première voie part (« à partir de la limite du 12e ») et la direction d'un prolongement
  (« jusqu'à la limite du 10e »).
  Pour 2012 (`sql/191`), Wikipédia se contredisait d'une page à l'autre (« au nord » pour les deux
  circonscriptions qui se partagent le Xe) : l'ordonnance 2009-935 elle-même, tableau n° 1, se lit
  dans le PDF que publie la Banque des Territoires (Légifrance oppose une vérification anti-robot,
  ne pas la contourner). Le texte officiel dit « partie non comprise dans la Ne circonscription »
  pour l'autre côté : il ne se contredit pas.
  REGARDER L'IMAGE À UNE DATE DE CHAQUE TRANCHE de l'export, pas seulement le compte des blancs : de
  1999 à 2012 les atomes d'arrondissement `A132xx` portent le sol de Marseille, et sans la règle
  « mère tenue par ses arrondissements » de `99` les fractions retombaient sur la commune entière,
  superposées — aucun blanc, mais aucune découpe. Contrôle : la somme des aires des circonscriptions
  de la ville égale l'aire de leur union, dans chaque fichier `x_*.json` de l'export.
- **Une ville coupée à DEUX niveaux** (Marseille 1958-1986, 12 décembre 2026 ; décision d'Adrien,
  « découpe à deux niveaux »). Quand les circonscriptions d'une ville suivent d'autres limites que
  ses cantons, à la même date : des fractions de circonscription de la commune (même `cassini`,
  géométrie partagée copiée d'une fraction cantonale, rattachement `circo` seul ; `sql/189`), et des
  lignes de niveau circo dans `cartes/coupes_ville_circo.csv` (mêmes colonnes que
  `coupes_ville.csv`). `98` et `99` découpent chaque niveau avec ses lignes et ses fractions ;
  `cible_ville`, `carte_coupe_ville` et `carte_coupe_ville_sur` prennent le niveau en dernier
  argument (sans lui : celui de la clé). `pose_coupe.py --niveau circo` éprouve et écrit dans le
  bon fichier. Les ancres restent dans `coupes_ville_ancres.csv`, DATÉES sur le régime électoral.
  Créer les fractions AVANT `98` dans la chaîne (clé étrangère des ancres), quitte à poser leurs
  rattachements plus tard (`189` joué deux fois). Pour des circonscriptions par arrondissements,
  les limites viennent de `iris_ville` (union des IRIS par `code_insee` 132xx : 56 ha d'écart à
  l'ANR) et non de `atom_geom` des `A132xx`, généralisé (222 sommets pour 16 arrondissements).
- **Un canton partagé entre deux circonscriptions dans une ville à UN SEUL canton** (Lens 1902-1904,
  22 décembre 2026 ; `avant_1945.sql § 239`). Les fractions doivent porter les DEUX niveaux, circo et
  canton (le même canton pour toutes), et la commune-mère n'en porter aucun sur la fenêtre. Si la mère
  garde le canton, `99` ne sort pas les fractions : la ville manque aux circonscriptions, sans message.
- **Un canton partagé entre deux circonscriptions dans une ville à plusieurs cantons** (Aix 2012,
  13 décembre 2026 ; `sql/193`). Même modèle que Marseille : des fractions de circonscription de
  la commune (`320#12-11`, `320#12-14`), et le retrait des rattachements de circo des fractions
  CANTONALES sur la fenêtre (sinon `99` § a les range au niveau circo avec les nouvelles, et la
  ville sort laissée entière). Les lignes de circo reprennent les lignes cantonales utiles sous
  des `coupe_id` du régime (`13001-c12-so`…) ; une ligne qui sépare deux morceaux d'une même
  circonscription ne gêne pas : une ancre par morceau, même atome, `98` les réunit.
- **Une fraction dont la mère n'a aucun rattachement à la date** (Arles avant 1870, 13 décembre
  2026) : la partition donnait aux fractions le repli GEOFLA de 2011 ; le sol que la commune avait
  encore (Port-Saint-Louis, détaché en 1904) ne revenait à personne, 59 km² blancs. `99` donne
  désormais aux fractions le polygone ANR de leur mère moins ce que tiennent les autres (motif
  `mere_anr`). Si une ville d'avant 1870 sort trop petite, regarder d'abord `atom_geom_anr` de la mère.
- **Une grande ville à vingt cantons** (Marseille 1973 et 1982, 13 décembre 2026 ; `sql/194`, `195`,
  scripts dans `cartes/sorties/decoupes/13055_marseille/cantons/`). `trace_mixte()` ne tient pas : le routeur
  `route.py` de ce dossier (voies dans l'ordre, hors voie ×6, `("pt", x, y)`, `("rues", x, y)` = par
  les rues jusqu'au point, `("eau", mot)`, `("fer",)`, `("wkt", fichier)`, `("bord",)`) trace une
  chaîne par limite, `t73.py` / `t82.py` les rejouent. Ce qui a servi :
  - **les rues d'un texte de 1982 portent souvent les DEUX codes d'arrondissement** (Faïenciers
    13211/13212, Jules-Isaac 13208/13209) : le texte suit une limite d'arrondissement, et il le dit
    parfois (« en suivant les limites entre les 11e et 12e »). Prendre alors la limite IRIS entière
    (`arr/NN-MM.wkt`) et chiffrer la part de chaque voie citée qui y est. Le décret suivant relit
    le précédent : celui de 1982 a donné la Ménière de 1973, introuvable, par la limite 11|12 ;
  - **un cours d'eau couvert n'a plus de nom** (le Jarret sous Jean-Moulin et Rabatau) : la BD TOPO
    garde un tracé d'eau sans toponyme, à prendre par `("eau", "")` entre deux points ;
  - **un vallon** est un thalweg BD TOPO (`detail_orographique` donne le nom et un point) ; le
    chaîner à la main, segment par segment, quand le réseau d'eau n'est pas noué ;
  - **`98` cale chaque ligne à 1 m sur les autres** : un départ à 45 cm d'un sommet d'une autre ligne
    a été déplacé et a ouvert un passage entre XI et XIX. Faire partir une ligne du SOMMET exact de
    l'autre, et éprouver aussi par une découpe locale qui rejoue `raccorde_ligne` + `ST_Snap`
    (`essai98.sh`, quelques secondes, contre un quart d'heure pour `pose_coupe.py` sur Marseille) ;
  - **deux lignes sur une même voie ferrée** (les emprises de la gare et la voie de Paris) laissent
    une poche entre deux voies parallèles : couper la chaîne au croisement d'une rue et repartir
    du même point ;
  - une unité qui garde son nom d'un décret à l'autre garde sa fraction ; les lignes de l'ancien
    régime que le nouveau ne touche pas sont reposées sous un identifiant du nouveau.
  - **un décret qui définit chaque canton par arrondissement** (Marseille 2003-156 : « une partie du
    8e arrondissement municipal située au sud d'une ligne… », « la partie non comprise dans… ») :
    reprendre les 33 limites d'arrondissement IRIS sous l'identifiant du régime (`13055-04-a_NN-MM`)
    et ne tracer que les partages ; plusieurs morceaux d'un canton reçoivent chacun une ancre de la
    même fraction (56 ancres pour 25 cantons). Le code INSEE du canton (13 = Belsunce) va dans le
    nom de la fraction (`21387#04-13`) quand il est déjà pris comme `unit_id` (`1313`, Marseille-1) ;
  - **un bout à 1 mm d'une ligne ne se noue pas** : `ST_Snap` ne déplace que les sommets, et un bout
    à 0,001 m d'un segment, sans sommet en face, n'est ni coupé ni raccordé (deux cantons soudés,
    Montolivet et La Rose). Insérer le bout comme SOMMET EXACT de la ligne qu'il rejoint
    (`colle_bouts` de `t04.py`, qui réécrit aussi la copie de la limite d'arrondissement) ;
  - **les populations légales par canton se recalculent par arrondissement** : un canton fait de
    deux parts d'arrondissement (Notre-Dame-Limite : 14e nord-ouest et 15e) se partage par
    différence avec les cantons entiers (16e = Verduron moins sa part du 15e…). Cela localise
    l'écart à une seule ligne. Répartir les IRIS au prorata des LOGEMENTS, pas des surfaces : dans
    les grands IRIS de colline (Fontainieu), les surfaces donnaient à Notre-Dame-Limite 3 700
    habitants du 14e pour 6 071 ; les logements en donnent 5 401, et le canton tombe à −1,1 %.
    Les bâtiments d'une grande ville se téléchargent par tuiles de 3 km avec reprise (une requête
    WFS d'un seul tenant a expiré au bout de vingt minutes) ;
  - **le contrôle fait retrouver des voies** : un canton à −7 % a désigné la « traverse Fonvert »
    du texte, que la BD TOPO écrit Fontvert ; sans elle, la ligne descendait la mauvaise branche
    d'une allée en réseau (Marcel-Soulat, 2 km de branches). Chercher par fragment (`fontvert`,
    `crinas` pour « Crimas ») avant de déclarer une voie introuvable ;
  - **`98` conforme ne veut pas dire `99` accepte** (Marseille 2004, 14 décembre 2026). `99` découpe
    le polygone ANR de la mère à la date (23 953 ha), pas la cible de `pose_coupe.py` (23 844,6 ha) ;
    un morceau de 6,5 ha du 16e, sans ancre et bordé par une ligne, y sortait seul, et `99` refusait
    toute la ville (« aire perdue ou en trop ») : les vingt-cinq cantons portaient chacun la commune
    entière dans l'export. Contrôle : la somme des aires des cantons de la ville égale l'aire de leur
    union dans chaque `c_*.json` exporté, ou `t99_bilan` après `partition_coupe_un_dep(date, dep)`
    dans une transaction. Cause : la tête de `vd15`, reprise du tracé de 1973, courait 514 m dans le
    16e, tout entier à Verduron en 2004 ; son bout libre, sur le rivage de la cible mais pas sur
    celui de l'ANR, découpait un triangle. Remède : retirer d'une ligne ce qui court à l'intérieur
    d'une seule fraction, la faire partir de la limite d'arrondissement. Une ancre de plus ne
    marche pas : sur la cible, elle tombe dans un morceau déjà ancré, et `pose_coupe.py` refuse deux
    ancres d'une même fraction dans un morceau (« une ligne ne ferme pas ») ;
  - **une voie qui ne figure plus dans la BD TOPO entre deux voies citées** (cité Les Micocouliers
    → chemin du Petit-Fontainieu) : le plus court chemin par les rues revient sur ses pas et la
    règle anti-boucle efface la voie citée. Joindre par un segment droit au bout de la voie
    suivante qui permet de la suivre en entier, et le dire.
- **Paris : un quartier coupé entre deux circonscriptions** (3 octobre 2026). La clé de la coupe
  est l'atome du quartier (`PQ62`, dans la colonne `insee` de `coupes_ville.csv`), le niveau est
  `circo`, et les fractions (`PQ62#58N`, une par côté de la ligne, pas par régime) se déclarent
  d'abord dans `circo/paris_fractions_quartier.csv`, posées par `sql/101` AVANT `98`.
  `pose_coupe.py` et `trace_mixte()` ne connaissent pas cette clé : extraire la voirie du quartier
  (`ogr2ogr -clipsrc`, tampon de 40 m) sous un faux code, tracer par `trace()`, éprouver en SQL sur
  `paris_quartier`, puis écrire lignes et ancres à la main dans les deux CSV et jouer `101` puis
  `98` sous `appliquer`. Le texte est la légende du plan de Gaudillère ; **demander le plan** : il a
  inversé une attribution déduite des contacts (Picpus) et donné une ligne que la transcription
  n'avait pas (Plaine-Monceau).
- **La première et la dernière voie ne sont pas « entières » par défaut dans une grande ville** :
  `trace()` les prend depuis leur bout le plus éloigné, ce qui fait une épingle quand la voie
  traverse tout le quartier (avenue Gambetta, rue de Saussure, avenue Daumesnil). Regarder l'image,
  et fixer le bout par sa direction.
- **zsh ne découpe pas une variable en mots** : `P="python3 x.py"; $P args` échoue en silence
  derrière un `grep`. Écrire la commande en entier.
- **Un GeoJSON exporté par `ogr2ogr -sql` sans `-a_srs EPSG:2154`** n'a pas de projection :
  QGIS le lit en WGS84, et la couche ne s'affiche pas sur le rendu.
- **zsh lit `echo ======` comme une commande** (`=mot` est une expansion) : un séparateur nu entre
  deux `pose_coupe.py --ecrire` a arrêté la suite après la première passe (Caen, 9 octobre 2026).
  Mettre les séparateurs entre guillemets, et relire ce qui a réellement été écrit.
- **Le tramway est dans `<insee>_fer.geojson`** (Caen : 75 tronçons) : `("fer",)` le prend pour
  une voie ferrée. Tracer sur une copie filtrée de la couche, et le dire dans la note.
- **Une route dénivelée ne croise pas** (Caen, N814 sous l'avenue de Courseulles) : `("route", …)`
  part alors par les bretelles de l'échangeur. Couper la ligne au croisement géométrique des deux
  axes.
- **La commune d'avant une annexion peut ne pas contenir l'ancre** (Troyes : 1 034 ha avant 1856,
  1 329 ensuite, et l'ancre de Troyes-2 tombait dans les 295 ha annexés). Avant d'avancer une
  ligne dans le temps, éprouver à chaque état de l'ANR et choisir un point intérieur à tous.
- **Des fractions qui changent de secteur d'un régime à l'autre** (Troyes : `#1023` est l'ouest
  avant 1973 et le nord-est après ; Caen : `#1408` est l'Est en 1967 et Caen-I, à l'ouest, en
  1973) : toujours `--ancres-datees`, et remplacer les ancres non datées de la ville par la
  première passe.
- **Un décret qui récite d'anciennes limites** (Troyes 1973 : les trois axes) : les reprendre sous
  de nouveaux identifiants pour la nouvelle période, avec une note qui cite le décret, plutôt que
  d'allonger les anciennes. Même règle à Nice, où les lignes communes à 1973, 1982 et 1985 sont
  répétées par régime (`06088-1985-spine`) : chaque passe est conforme seule.
- **Deux quais d'un même canal bornent deux cantons** (Troyes : quai La Fontaine pour le I, quai du
  Comte-Henri pour le V, 54 m d'eau entre les deux) : à la lettre le bassin n'est à aucun des deux.
  Une seule ligne, et le dire dans la note.
- **Le Bulletin des lois peut n'imprimer que l'intitulé** (Caen, ordonnance n° 492 du 30 décembre
  1815 : Est / Ouest remplacent Nord / Sud de l'an X, sans un mot de la limite). La référence
  trouvée par Wikipédia ne garantit pas un texte de limite : il faut alors Gaudillère.
- **Wikipédia transcrit parfois le texte** (Nice, loi du 7 février 1919) : on peut tracer et
  éprouver dessus, mais on n'écrit pas avant d'avoir lu le JO. Garder lignes, notes et commande
  hors du scratchpad (`cartes/sorties/decoupes/06088_nice/`) et consigner dans `a_inscrire_en_base.md`.
- **`trace_mixte()` rend des lignes non simples dans une grande ville à relief** (Nice : l'épine
  centrale, Gairaut avec 13 boucles retirées). Un plus court chemin écrit pour Nice sur PostGIS,
  `cartes/sorties/decoupes/06088_nice/route.py` (voies dans l'ordre, tronçon hors voie compté six fois,
  réseaux eau et fer, segments et contours à la main), a tracé les 29 lignes ; il lit les tables
  `public.nice_bd_*`. À reprendre pour Nice 1860 et 1955, et à généraliser avant une autre ville.
- **Un texte qui nomme un quartier ou un parc sans le borner** (Nice : « parc Liserb », « quartier
  Liserb supérieur », « quartier de l'Ariane ») : aucune donnée ne le délimite. Tracer la lecture
  la plus simple, chiffrer l'enjeu, et demander le plan annexé au décret.
- **Les agents en parallèle ne peuvent pas écrire ; la session principale écrit sans demander**
  (règle du 13 octobre 2026, qui remplace l'accord explicite exigé le 9 octobre). Tout faire :
  CSV, `98`, `a_inscrire_en_base.md`,
  `tableau_villes.py` (dictionnaire `REMARQUES`, et `REVISEES` si la ville est reprise), ce skill,
  et le nettoyage des tables `public.<ville>_*`.
- **Un arrêté de l'an X qui nomme des parties sans les borner** (10 octobre 2026 — Saint-Flour :
  « le Faubourg » au Nord, « la Ville » au Sud ; Falaise : trois sections) : il donne l'ATTRIBUTION,
  pas la ligne. Chercher alors (a) les monographies locales et annuaires sur archive.org
  (`advancedsearch.php`, puis `<id>_djvu.txt` ; passer `tr -s ' '` avant tout grep, l'OCR a des
  espaces doubles) : les chapitres « division par paroisses » et « par justices de paix » d'une
  statistique d'arrondissement disent quelle paroisse est de quel canton, exceptions comprises
  (Galeron pour Falaise) ; (b) les populations légales de l'INSEE par fraction cantonale
  (`insee.fr/fr/statistiques/fichier/<n>/dep<NN>.pdf`, jusqu'au 1er janvier 2014), à comparer aux
  populations des IRIS : à Saint-Flour, deux IRIS nommés « Nord » et « Sud », 38,4 % au Nord des
  deux côtés. La ligne s'écrit alors sous la source `iris` (Saint-Flour) ou `main` (Falaise), la
  note commence par ce qui est du texte et ce qui ne l'est pas. À essayer sur Le Quesnoy, Avesnes
  — mais LIRE D'ABORD l'arrêté : celui de Confolens (9 pluviôse an X, arrêté rectificatif) bornait
  les deux parts par la Vienne, celui de Tartas (27 vendémiaire an X) par la « rivière de Douze »,
  c'est-à-dire la Midouze.
- **Nord et Sud ne sont pas toujours des directions** : le « Nord » de Saint-Flour est le faubourg,
  l'est et le sud de la commune ; le « Nord » de Falaise est un coin nord-est de 320 ha. Ancres par
  points, et ne pas déduire l'orientation du partage des seules communes voisines (l'entrée n° 97
  concluait « est / ouest » pour Falaise, à tort).
- **Les points triples ne bornent pas toujours la limite interne** : à Saint-Flour le bord communal
  sépare les cantons sur 7,6 et 7,4 km ; à Falaise la part Sud touche quatre communes du canton
  Nord, et Galeron le dit. Ils ne sont une contrainte que si rien d'autre ne parle.
- **Lire tous les textes d'une ville avant de tracer le premier** (Aurillac) : un canton que les
  décrets suivants ne redécrivent pas (le IV de 1973) garde sa limite, et le texte le plus récent
  identifie les noms perdus (« route de Murat » de 1973 = « chemin départemental n° 117 » de 1985 ;
  « promenade du Gravier » = cours Monthyon ; rue de Marmiesse prolongée par le chemin du Bousquet).
  Dans l'autre sens, l'arrêté de l'an X a montré que la limite Nord / Sud d'avant 1973 était celle du
  IV : mêmes communes rurales, mêmes rues dans la vieille ville (Salut, Forgerons, Rieu).
- **Une avenue rectiligne qui s'arrête avant le bord, sans « jusqu'à la limite »** (Aurillac 1982,
  avenue de Tronquières : 289 m du bord au plus court, 1,3 km dans l'axe) : le raccord automatique
  part à angle droit et donne tout un quartier à un canton. Tracer les deux fermetures, chiffrer
  l'écart (38 ha), le dire dans la note.
- **La dernière voie du texte peut devenir limite communale avant de finir** (Aurillac, D117 le long
  de Giou-de-Mamou, 208 m ; Falaise, route de Caen le long d'Aubigny, 230 m) : couper au point où
  elle touche ou quitte le bord.
- **Les communes rurales d'un ancien canton peuvent être en base sous le code de son successeur**
  (Jussac, créé en 1985, porte quatre communes dès 1973) : la requête des contacts ne les trouve
  pas sous le code de la fraction urbaine.
- **Un agent peut laisser une requête tourner après son rapport** (Falaise : un `SELECT` d'une heure
  dans PostgreSQL) : regarder `pg_stat_activity` au retour de chaque agent, et `pg_cancel_backend`.
- **`--ecrire` bloque un export en cours** : `98` sous `appliquer` rejoue la recette de toutes les
  villes dans une transaction (sept minutes le 10 octobre 2026), et `export_web.py --partition`
  attend le verrou pendant ce temps. Enchaîner les passes dans un seul script, et savoir que les
  départements déjà exportés sont à refaire.
- **Le décret de 2014 relit celui de 1982** (Angoulême, 10 octobre 2026) : les cantons de 2015 reprennent
  souvent les limites de 1982 en les précisant. « Le prolongement de la rue Pierre-Grenet jusqu'à la
  limite » (1982) devient « ligne droite […] jusqu'à l'intersection du boulevard de Bigorre et de la
  rue du Petit-Montbron » (décret 2014-195). La page Wikipédia « Liste des cantons de <département> »
  transcrit ces décrets dans son tableau des cantons de 2015 : la lire AUSSI pour un régime de 1973
  ou de 1982, puis collationner sur Légifrance. `curl` y reçoit un 403 ; le navigateur intégré lit
  la page (`navigate`, puis `document.body.innerText`). C'est une lecture d'un texte par un autre
  régime : le dire dans la note, et dire ce qui diffère entre les deux.
- **Trancher entre deux lectures par la population** (Angoulême) : répartir la population de chaque
  IRIS (base infracommunale de l'INSEE) au prorata des logements BD TOPO (`BDTOPO_V3:batiment`,
  `nombre_de_logements` ; dix minutes de WFS pour une ville de 40 000 habitants) de chaque côté des
  lignes, et comparer aux fractions cantonales des populations légales. Le Nord d'Angoulême tombait
  à 17 habitants près ; la lecture écartée s'éloignait de 700 à 1 000. Cela départage des lectures
  qui déplacent des habitants, pas celles qui déplacent des hectares vides.
- **Une rivière nommée là où la BD TOPO en voit une autre** (Angoulême : « l'Anguienne depuis son
  embouchure jusqu'au pont de Saint-Cybard » est le bras sud de la Charente ; la BD TOPO fait
  déboucher l'Anguienne, en conduite, 300 m en amont du pont) : suivre ce que le texte en dit, par
  morceaux bornés de `("point", x, y)`, et le dire.
- **Une voie longue citée comme simple raccord** (« rue de Bordeaux » entre le pont et l'avenue de
  Cognac) : `trace_mixte` la suit sur 485 m puis revient, une épingle sans surface. Regarder l'image.

- **Gallica bloqué : archive.org a souvent le même texte** (13 octobre 2026). La *Collection générale
  des lois* de Rondonneau reproduit les arrêtés de l'an X avec leur référence au Bulletin
  (Confolens, t. 8, p. 696) ; les exemplaires Google du Bulletin des lois ont un OCR `_djvu.txt`
  (Rochefort, loi du 29 juin 1852). La recherche plein texte d'archive.org les trouve par une suite
  de noms de communes ; l'image d'une page se lit par
  `https://archive.org/download/<id>/page/n<feuillet>_w1400.jpg` (le feuillet vient de
  `fulltext/inside.php`, pas du numéro de page de l'OCR). Lire l'IMAGE, pas l'OCR, et demander
  quand même à Adrien la page Gallica pour collationner.
- **Une loi de 1852 peut donner la limite** (Rochefort) : « section urbaine » et « section foraine »
  décrites en circuits d'îlots. La limite est la voie commune aux deux circuits ; ce qu'aucun
  circuit ne contient (l'arsenal) reste sans texte, et une formule comme « en deçà de la route de
  Saint-Malo » laisse sans attribution ce qui est au-delà (environ 365 ha) : tracer les deux
  lectures et les chiffrer.
- **Un nom de rue ancien peut exister aujourd'hui ailleurs** : la « rue de la République » de
  Rochefort en 1852 est l'ancienne rue Royale (avenue Charles-de-Gaulle), pas la rue actuelle du
  même nom, perpendiculaire. Les listes de rues des monographies (dans l'ordre, par sens) font la
  concordance.
- **« Ligne imaginaire dans l'axe de la rue jusqu'au pont »** (Cognac) : deux `("point", x, y)`
  consécutifs dans `trace_mixte` font un segment droit ; comparer son azimut à celui de la rue
  identifie le pont quand la BD TOPO ne le nomme pas. Les culées (« rive droite ») sont dans
  `BDTOPO_V3:construction_lineaire` (nature « Pont ») ; un pont peut aussi n'être qu'un tronçon
  sans nom, à trouver en croisant l'axe de l'eau avec les tronçons.
- **Canal et rivière parallèles** (Cognac : canal Jean-Simon et Charente) : `("eau", "charente")`
  ne prend pas le canal. Dire dans la note de quel côté tombe l'île, et ce qu'elle pèse.
- **Une place réduite à un anneau de rond-point** : « côté Sud-est » se force en donnant les sommets
  de l'anneau en `("point", …)`. Et le premier tronçon d'un boulevard peut porter le nom de l'avenue
  voisine (boulevard de Javrezac / avenue de Saintes) : regarder l'alignement.
- **`("commune", insee)` en départ peut prendre un sommet intérieur** (tolérance de 60 m, départ à
  44 m du bord) : quand la voie touche le bord, donner son bout exact en `("point", x, y)`.
- **`trace_eau` laisse un bout le long du bord** quand l'axe et le contour ANR coïncident (Confolens,
  214 m) : mesurer la part de la ligne à moins de 2 m du bord, puis `--rogner 10`.
- **Deux voies du texte qui ne se touchent plus** après un réaménagement (Rochefort, port de
  plaisance) : tracer les deux raccords, les chiffrer en logements. Un canal sans toponyme se
  reconnaît à la rue qui porte son nom (canal des Sœurs).
- **`cible_ville()` dans un `WHERE` ou une jointure est réévaluée à chaque ligne** (plus de deux
  minutes, vu trois fois le même jour) : la matérialiser d'abord dans `public.<ville>_cible`. Et
  les contacts avec les voisines se mesurent sur `atom_geom_anr`, pas sur `atom_geom` (contour
  GEOFLA généralisé : Vergeroux 482 m contre 1 881 m).
- **Populations légales par fraction cantonale** : `insee.fr/fr/statistiques/fichier/2119747/dep<NN>.pdf`
  (en vigueur au 1er janvier 2014, population 2011) et `2119780` (2013, population 2010) ; `2387611`
  est déjà en cantons de 2015.
- **`get_feature(bbox=…)` veut un tuple de quatre nombres** ; une chaîne finissant par `,EPSG:2154`
  rend un HTTP 400, comme les couches `toponymie_*`.
- **zsh : `rm -f g_*.geojson` sans correspondance arrête toute la chaîne `&&`** (« no matches
  found ») : les fichiers écrits plus loin dans la même commande ne le sont pas.
- **Des tables `public.<ville>_*` d'un essai antérieur peuvent traîner** : préfixer les siennes et
  ne pas écraser celles qu'on n'a pas créées.
- **Un arrêté de l'an X peut borner la ville par des rues** (Saintes, 27 brumaire an X, comme La
  Rochelle dans le même arrêté ; Rondonneau, t. 8, p. 575-578) : le lire avant de supposer que la
  rivière sépare. À Saintes la Charente traverse la ville et n'est pas la limite du texte ;
  Wikipédia (« Canton de Saintes-Nord ») affirme le contraire sans source.
- **Les noms révolutionnaires (« rue de la Commune », « rue de la Préfecture »)** se retrouvent dans
  les dictionnaires de rues des sociétés savantes (Saintes : Dangibeaud, Bulletin de la Société des
  archives historiques de Saintonge et d'Aunis, t. 25-26, sur archive.org). Un même nom a pu
  désigner deux rues : la géométrie tranche (§ 3).
- **Un texte qui s'arrête « à la rivière » ne dit rien de l'autre rive** (Saintes an X : 1 029 ha) :
  regarder si le texte suivant reprend un tronçon de la rivière (1985 : « de la hauteur de la place
  Blair à la limite des Gonds ») et ce que la chronologie dit de la filiation (« division de
  Saintes-Nord »). L'écrire comme une déduction, chiffrée.
- **Une rivière qui est d'abord limite communale** : `("commune", insee)` en départ prend un sommet
  sur le tronçon où l'axe et le bord coïncident (834 m le long du bord à Saintes). Calculer le point
  où l'axe quitte le bord (`ST_Difference(axe, ST_Buffer(bord, 10))`, début de la plus longue partie
  intérieure) et le donner en `("point", x, y)`.
- **Deux `("point", …)` en tête de `trace_mixte` : le premier est perdu** (Saintes, deux fois).
  Vérifier « bouts au bord » dans le rapport et rajouter le point en SQL (`ST_AddPoint(l, p, 0)`).
- **Un nom BD TOPO peut couvrir deux voies disjointes** (« Passage Gambetta » : une ruelle et le
  passage sous la voie ferrée) : vérifier sur l'image lequel a été pris.
- **« Chemin vicinal n° N » n'a pas de numéro dans la BD TOPO** : chercher la départementale qui
  naît à la limite de la commune nommée et la voie qui y mène depuis l'élément précédent ; chiffrer
  l'autre candidat.
- **archive.org rend parfois une erreur 500 à la place d'un `_djvu.txt`** (sept lignes de HTML) :
  contrôler `wc -l` avant de conclure qu'un mot est absent.
- **`ST_Union(…, 'LINESTRING EMPTY')` sans SRID échoue** (« mixed SRID ») dans la requête § 6 quand
  un régime n'a qu'une ligne : `ST_SetSRID(…, 2154)`.
- **Une voie ferrée déposée** (Bourges, ligne de Gien) : `("fer",)` ne la connaît pas. Chercher le
  tronçon « Non exploité » resté dans `<insee>_fer.geojson` (parfois hors de la commune), puis les
  chemins sans nom dans son alignement (comparer les azimuts). Ce que rien ne porte se trace en
  droite et se chiffre.
- **Le texte suivant dit où chaque voie s'arrête** (Bourges) : 1973 énumère « avenue de la
  Libération, rue Gustave-Eiffel, rue Jean-Moulin », 1982 ajoute « jusqu'à la rue… » à chacune.
  L'avenue de la Libération, 1 100 m, n'est limite que sur 227 m. Et la jonction d'une ligne de 1982
  avec une ligne de 1973 n'est pas toujours au carrefour qu'on croit (86 m plus au sud) : mesurer.
- **Un boulevard courbe** (Lamarck) : le plus court chemin entre ses bouts coupe par les rues
  intérieures. Donner un ou deux points de passage sur son tracé.
- **Une route nommée a parfois une contre-allée du même nom** (route de la Charité, 85 m au nord) :
  vérifier `importance` des tronçons au bord, finir par un `("point", …)` sur la chaussée.
- **Un cours d'eau sans toponyme** (Yévrette, ancien canal de Berry) : `("eau", nom)` ne le trouve
  pas ; le repérer par ce que le texte en dit, puis `_plus_court` sur un réseau d'eau filtré par
  emprise. Deux chenaux parallèles : tracer l'un, chiffrer l'autre.
- **Un nom de voie seulement « collaboratif »** (RPE MARCEAU) : `elements()` ne lit que
  `nom_voie_ban` ; chercher aussi `nom_collaboratif_gauche` dans les tronçons.
- **Des cantons tous urbains mais bornés par le texte** (« et les limites des communes de … ») :
  l'attribution n'a pas besoin du plan ; le contrôle est la liste des voisines de chaque morceau,
  à comparer mot pour mot au texte.
- **Sans IRIS** : la part des logements BD TOPO par morceau contre la part de population INSEE par
  fraction (2,5 points d'écart au plus à Bourges) attrape une inversion de cantons, pas une limite
  déplacée de quelques rues.
- **Un nom de voie peut n'exister que dans `nom_collaboratif_gauche/droite` des tronçons** (La
  Rochelle : avenue du Président-Wilson, avenue de Lisbonne, quai du Carénage, viaduc
  Christian-Morch). Chercher là avant de déclarer un nom disparu, puis tracer sur une copie
  augmentée de la voirie en redéfinissant `VOIRIE` dans le script. Et une voie « non dénommée »
  d'un décret peut l'être encore : `voie_nommee` porte des objets au nom vide
  (`coalesce(nom_voie_ban,'') = ''`, pas `IS NULL`).
- **Le décret de 1982 peut réciter l'an X** (La Rochelle : Abreuvoir, Fromentin, Dupaty, Grille,
  Ferté, quai Maubec) : il donne alors la concordance des noms de 1801.
- **Chercher la loi d'annexion** (La Rochelle, loi du 21-29 mai 1858 : « la situation cantonale
  […] reste la même ») : la limite hors les murs est alors l'ancien contour communal (ANR d'avant
  la fusion), composé avec la ligne de la ville par `ST_LineSubstring` de l'anneau. Duvergier,
  *Collection complète des lois*, est sur archive.org par année. Des communes supprimées peuvent
  n'avoir aucun atome (Cognehors, Saint-Maurice) : la différence des unions d'ANR montre le trou,
  pas la limite entre elles ; une ligne sans texte s'écrit sous la source `main`, et sa note
  commence par « HYPOTHESE ».
- **Ouest peut vouloir dire nord** (La Rochelle an X : « à la gauche de la ligne » en partant de la
  porte de l'Ouest). Lire le sens de parcours, ancrer par points.
- **Le polygone ANR d'une voisine peut ne pas être jointif** (Puilboreau à 133 m du contour de La
  Rochelle sur 2,5 km) : mesurer les contacts avec une tolérance de 150 m, et ne pas finir une
  ligne par `("commune", insee)` sur une telle voisine.
- **Le plus court chemin dans tout le réseau ferré fait un détour par les voies de service** :
  router sur `nature = 'Voie ferrée principale'` et joindre la voie désaffectée par un segment.
- **Divers** : `ST_Union(bord, NULL)` rend NULL dans la requête § 6 pour un essai à une ligne
  (`coalesce`) ; `grep 17300 coupes_ville.csv` trouve des coordonnées, chercher `^17300` ;
  `pgrep -f` dans une boucle d'attente se trouve lui-même (motif `[q]gis_sans_ihm`) ; huit lignes
  par `trace_mixte` prennent quatre minutes, à lancer en arrière-plan avec un journal.

- **Un nom de rue disparu n'a pas forcément été donné à la voie qu'on croit** (Vierzon, 16 octobre
  2026) : la « rue Romain-Rolland » de 1973 semblait être la rue François-Mitterrand (axe de
  l'ancienne RN 20) ; c'était la rue des Ponts, revenue à son nom ancien (histoire locale, puis le
  décret 2014-206 : « rue Voltaire, rue des Ponts, cours du Cher »). Lire le texte de 2014 AVANT de
  deviner une concordance ; la population départage (2,4 points contre 5,2 ; 21 ha en jeu).
- **Légifrance se lit par WebFetch** (`curl` : 403) ; le résumé ne cite que quelques mots :
  demander « la liste ordonnée des voies, noms seuls », puis comparer à la transcription Wikipédia.
- **« Jusqu'au deuxième bras … bordé par le quai »** : compter les bras que la rue franchit ; l'île
  entre les deux reste du côté d'où vient la rue (Vierzon, 3,6 ha, 34 logements).
- **« La limite emprunterait la place dont l'axe coïncide avec celui du tunnel »** : le tunnel est
  dans `<insee>_fer.geojson` (`position_par_rapport_au_sol = -1`) ; suivre la place, raccorder aux
  portails.
- **`trace_mixte` perd aussi un `("point", …)` de tête suivi d'une `("route", …)`** : vérifier le
  premier sommet du WKT, `ST_AddPoint(l, p, 0)`.
- **Un faisceau ferré en gare** : assembler en SQL une chaîne de « Voie ferrée principale »
  (`ST_LineMerge`, `ST_LineSubstring`) et dire la largeur du faisceau laissée d'un côté (Vierzon,
  78 m, 3,7 ha).

- **Une fraction fantôme peut venir d'une coquille du COG 1968** (Dinan, 16 octobre 2026 :
  `11851#2219` « Lannion », sans géométrie, parce que la ligne de Caouënnec porte le code 050 de
  Dinan dans `cog1968/communes_1968_fusion.csv`). Avant de croire à un canton de plus, chercher la
  ligne dans le COG 1968 ; tester à une date hors de la période fautive, et consigner.
- **Populations légales et IRIS d'accord ne prouvent pas la limite du texte** (Dinan : l'INSEE
  compte tout l'intra-muros à l'Est, l'arrêté de l'an X en met le nord à l'Ouest, environ
  600 habitants) : ils disent ce que l'INSEE compte. Le texte fait foi ; chiffrer l'écart.
- **Une porte de ville disparue** se localise par le récit de sa démolition (« on a fait une
  place ») et par un bâtiment « près de la vieille porte » encore debout.
- **Gallica renvoie un 403 Cloudflare à `curl`** (16 octobre 2026), pas seulement un captcha :
  lire sur archive.org (Rondonneau) et demander à Adrien de collationner.

- **Un `("point", …)` final après une voie, à plus de 30 m, se rejoint « par les rues »**
  (Brive, 16 octobre 2026) : « rue Bouyssonie (et son prolongement jusqu'à la Corrèze) » a fait
  1 468 m de détour. Finir sur la voie (son bout le plus éloigné de la précédente) et ajouter le
  point du prolongement à la main.
- **`P(J)` en tête de `trace_mixte` ne garantit pas que la ligne parte de J** : elle part du
  sommet de la première voie (Jouvenel : 120 m du pont de la Bouvie). Lister les bouts de chaque
  ligne contre les points de jonction avant `pose_coupe.py`, et `ST_AddPoint(l, J, 0)`.
- **Un pont n'est pas dans `voie_nommee`** : le boulevard Mirabeau s'arrête aux culées ; le pont
  de la Bouvie n'est qu'un tronçon au `nom_collaboratif` « PONT DE LA BOUVIE ». Point de jonction
  = croisement de ce tronçon avec l'axe de l'eau.
- **Des lotissements et une usine nommés par le décret** (Brive 1985 : « limite séparative
  entre les lotissements Yemaux et Ma Maison ») : le cadastre (WFS
  `CADASTRALPARCELS.PARCELLAIRE_EXPRESS:parcelle`, `get_feature(bbox=…)`) donne les limites ; les
  enchaîner par `ST_Intersection` des unions de parcelles de part et d'autre. Les noms ne sont
  pas dans les données : le dire.
- **Les codes d'un régime ancien peuvent être ceux de son successeur** (Brive : 1906 = Brive-Nord
  et 1930 = Brive-Sud de 1951 à 1982 pour les communes rurales, alors que la ville reste entière
  dans 1906) : lire les appartenances des communes rurales pour ancrer une ligne de régime absent
  (`--morceaux N --ancres-datees`, ancres sur ces codes).
- **Un chemin rural nommé par ses deux hameaux, qui ne touche plus la commune voisine que le texte
  lui fait couper** : la carte IGN type 1950 (WMTS Géoplateforme
  `GEOGRAPHICALGRIDSYSTEMS.MAPS.SCAN50.1950`, zoom 15 au plus ; superposer les couches après
  passage en Web Mercator) montre les routes d'alors ; tracer la lecture la plus simple et
  chiffrer les autres.

- **Le canton « mère » d'une division de 1973 peut garder son ancien nom** (18 octobre 2026 :
  Guéret-Nord 2319, Périgueux-Centre 2427, Montbéliard-Est 2514) : pas de `unit_version` entre 1941
  et 1999, le repli affiche « Guéret ». Le nom n'affecte pas le tirage ; le consigner.
- **Un canal latéral qui porte le nom de la rivière** (Périgueux : « l'Isle » est aussi le canal,
  2 285 m) : `trace_eau` et `("eau", …)` prennent le raccourci par le canal (traversée fausse de
  6,3 km). Lister les tronçons du toponyme, repérer le lit que borde le contour ou que longe un
  « chemin de halage », et l'extraire en SQL entre les points où il quitte et rejoint le bord.
- **« Rue X, prolongée » peut être une rue nommée après le décret** (Périgueux, rue Jean-Secret au
  bout exact de la rue Trarieux) : regarder quelle voie part du bout de la rue citée avant de
  prolonger dans l'axe, et chiffrer la droite (7,5 ha).
- **« RN n appelée en ce lieu route d'X » : la voie homonyme actuelle peut être ailleurs**
  (Montbéliard : la « Route d'Hericourt » de la BAN est à 519 m du texte ; la RN 438 de 1973 est la
  rue de la Seigneurie-d'Héricourt, la D438 actuelle est une déviation postérieure). Prendre la voie
  qui touche la limite nommée et la rue suivante.
- **Dater une voie par l'orthophoto historique** : WMS `data.geopf.fr/wms-r/wms`, couches
  `ORTHOIMAGERY.ORTHOPHOTOS.1950-1965`, `.1965-1980`, `.1980-1995`, en `FORMAT=image/png` (le jpeg
  est refusé), un `.pgw` à côté, la BD TOPO par-dessus dans un `QgsMapSettings`. A montré à
  Montbéliard quelles rues existaient en 1973.
- **Un décret qui décrit le périmètre du canton, pas celui de la fraction** (Montbéliard : « suit
  la limite de Bethoncourt jusqu'à la RN ») : si la commune rurale est du même canton, cette limite
  n'est pas interne. La ligne commence où le texte quitte la limite communale.
- **`("commune", insee)` en arrivée coupe aussi** (Montbéliard, 44 m de la rue des Vignes en
  droite) : quand la dernière voie finit sur le bord, finir par `("point", x, y)` sur son bout.
- **Un `("point", …)` intermédiaire (centre d'un rond-point) fait un aller-retour** quand l'élément
  suivant passe à côté (Guéret, place Arfeuillère, 25 m) : ne pas donner la place en point si la
  rue ou le cours d'eau la traverse déjà, ou retirer le sommet (`ST_RemovePoint`).
- **Une ancre au centroïde apparent peut tomber hors de la commune** (contour découpé, Guéret) :
  `pose_coupe.py` dit « morceau None ». Prendre un point près du centroïde qu'il imprime.
- **Les GeoJSON de `get_feature` se déclarent en WGS84 avec des coordonnées en Lambert 93**
  (bâtiments, zones d'activité) : `ogr2ogr -a_srs EPSG:2154`, pas `-t_srs` (« Invalid latitude »).
- **Numéroter un fichier SQL** : vérifier le numéro libre dans `sql/` *et* dans l'inventaire de
  `sql/diag/diag_passages.sql`. `villes.sql § 98` avait d'abord été écrit sous `97`, réservé : son
  `DELETE` a vidé la trace d'un autre fichier.
- **`histgis.iris_ville` disparaît au `rebuild.sh`** ; `rejouer_apres_rebuild.sh` la recharge
  depuis `cartes/sorties/iris_villes.geojson`. Si elle manque, la recharger avant tout.
- **Ne jamais stocker un polygone de fraction** : la ligne est la donnée, le polygone se dérive au
  tirage sur la trame du jour (ANR, ou `atom_geom` en repli). Une ligne survit à un changement de
  trame ; un polygone en meurt.
- **Les CSV sont la vérité, pas la base** : `98` les recharge à chaque passage. Une correction faite
  dans la base seule sera perdue.

- **Une rivière qui se jette dans un canal de dérivation** (Montélimar, 18 octobre 2026) : dans la
  BD TOPO, « le Roubion » s'arrête sur l'axe du canal du Rhône (CNR, 1957), et `trace_eau` dit « ne
  traverse pas ». Prolonger par l'« Ancien Lit <rivière> » sur une copie filtrée de
  `<insee>_eau.geojson` où les deux toponymes sont renommés pareil (`VOIRIE` redéfini dans le
  script), et chiffrer ce qui est au-delà du canal (547 et 221 ha).
- **Trois toponymes pour une rivière** (« le Roubion », « Ancien Lit Roubion », « Canal du
  Roubion ») : `("eau", "roubion")` de `trace_mixte` les prendrait tous, `trace_eau` filtre le
  toponyme exact. Lister `cpx_toponyme_de_cours_d_eau ~* '<mot>'` avant de tracer.
- **Populations par IRIS pour une ville COG** (Romans, 18 octobre 2026) : les contours se lisent au
  WFS (`get_feature('STATISTICALUNITS.IRIS:contours_iris', cql="code_insee='<insee>'")`,
  `ogr2ogr -a_srs EPSG:2154`) ; la population 2012 est dans
  `insee.fr/fr/statistiques/fichier/2028582/infra-population-2012.zip` (un .xls de 70 Mo : passer
  par `soffice --headless --convert-to csv`, extraire la commune, effacer le reste). Les logements
  seuls s'écartaient de 6,6 points (centre ancien contre pavillons) ; pondérés par IRIS, 0,1 point.
- **« Route de <commune voisine> » absente de la BAN** (Romans : « route de Génissieux ») : c'est la
  départementale qui prolonge la voie précédente vers cette commune, où elle porte souvent le nom
  inverse (« route de Romans »). Si elle longe ensuite le bord, la ligne s'arrête où elle le touche.
- **Une avenue à giratoires** (Émile-Zola, chaussée double) : `trace_mixte` y laisse des boucles et
  rend une ligne non simple. Assembler en SQL les parties de `ST_Dump(voie)` dans l'ordre, un seul
  côté de chaque giratoire (`cartes/sorties/decoupes/26281_romans-sur-isere/assemble.sql`), et chiffrer les îlots.
- **Rondonneau t. 8 : feuillet = page + 58** (Saintes p. 577 = n635, Confolens p. 696 = n754, Crest
  p. 616 = n674) : `page/n<p+58>_w1400.jpg` directement. L'OCR peut se tromper de numéro d'acte
  (Crest : « 1106 » dans l'OCR, 1206 sur l'image) : citer l'image.
- **`trace_eau` laisse le lit hors traversée au morceau voisin, même à contre-rive** (Crest : 3,9 ha
  de lit sans bâtiment). Pour le chiffrer, polygoniser le contour avec TOUT l'axe dans la commune
  et regarder de quel côté de l'axe tombe chaque miette ; le dire dans la note.
- **Une voisine mal placée en 1968 peut venir d'un doublon OCR qui prend son code** (Saou : la ligne
  « Saurzet » 26336, doublon de Sauzet, l'envoie à Marsanne ; Saou est sous 26536). Chercher la
  voisine par son NOM dans `cog1968/communes_1968_fusion.csv`, pas par son code.

- **Un régime qui reprend les voies du précédent** (Dijon 1973, 18 octobre 2026 : Bossuet, Godrans,
  Liberté, Jeannin, Strasbourg, Pasteur, cours du Parc déjà dans A-B et C-D de 1907) : reprendre la
  GÉOMÉTRIE de l'ancienne ligne (`ST_LineSubstring` entre les points de jonction, lus sur la ligne
  elle-même : bouts de la partie commune `ST_Intersection(ST_Snap(ab, cd, 0.5), cd)`, croisement
  avec la voie ferrée, `ST_ClosestPoint` sur la voie suivante), pas la retracer. Mêmes voies, même
  ligne d'un régime à l'autre, et les jonctions tombent à 0,00 m. Huit cantons : sept lignes
  enchaînées par leurs nœuds (point de rencontre de trois cantons) suffisent.
- **Les routes de Dijon Métropole sont numérotées M** depuis 2015 (M974 = ex-RN 74, M107 = ex-RD 107) :
  lister `cpx_numero` avant de chercher une « route départementale ». Et une RD de 1973 a pu changer
  de tracé : la carte IGN de 1950 (`SCAN50.1950`, WMS `wms-r`, superposée à la BD TOPO avec un
  `.pgw`) a montré que la D 107 allait par le hameau de Mirande vers Chevigny, pas par la rue Sully.
- **Un nom introuvable du décret de 1973 peut être dans le décret de 2014** (« rue de Courtrai » =
  rue de Bruges, décret 2014-175, même limite de Fontaine-lès-Dijon) : la page Wikipédia des cantons
  transcrit les délimitations de 2015 ; la lire avant de deviner.
- **Le SCAN 50 de 1950 est généralisé** (cimetière dessiné à 100 m de sa place) : il dit l'ordre et
  l'allure des chemins ; l'orthophoto `1950-1965` donne leur position. Relever les chemins disparus
  sur l'orthophoto.
- **Un traceur lancé par `( … ) &` dans une commande en arrière-plan ne prévient pas à la fin**, et
  son `print` reste en tampon : écrire `FIN` dans le journal en dernier et attendre ce mot
  (`timeout 500 sh -c 'until grep -q "^FIN" trace.log; do sleep 5; done'`).
- **Polygoniser à la main des lignes qui finissent « sur » le bord** ne coupe pas (pas de nœud
  exact) : pour contrôler les morceaux hors de `98`, `ST_Difference(cible, ST_Buffer(lignes, 0.05))`
  avec un `ST_ShortestLine` au bord pour chaque bout à moins de 10 m.

- **Une rivière à îles et à canal** (Besançon, 18 octobre 2026) : la BD TOPO porte « le Doubs »,
  « le Doubs/Canal du Rhône au Rhin » et « Canal du Rhône au Rhin » ; `trace_eau` filtre le toponyme
  exact et `("eau", …)` prend le plus court bras. Choisir les bras à la main sur une image étiquetée
  par `ogc_fid`, les fusionner en SQL (`ST_LineMerge(ST_Union(ST_SnapToGrid(g, 0.01)))` sur la
  liste), couper la traversée par `ST_LineSubstring` entre les points où l'axe quitte le tampon de
  15 m du bord. Les îles se chiffrent par `ST_Polygonize(ST_Node(…))` de tous les bras.
- **« L'île X exclue » d'un côté sans rien de l'autre** : le décret de 2014 peut dire
  « incluse » dans le canton d'en face (île Saint-Pierre, décret 2014-240). Le lire avant de
  donner l'île au troisième canton ; dire l'aire en jeu dans la note.
- **Le traceur peut préférer une rue parallèle à la rue nommée** et l'écrire quand même dans son
  rapport (« rue Henri-et-Maurice-Baigue 851 m » sur la rue Narcisse-Lanchy) : seule l'image le
  montre. Poser la rue en SQL depuis `ST_Dump(ST_LineMerge(voie))` entre ses deux carrefours.
- **zsh n'exécute rien d'une commande mal citée** : une apostrophe (« jusqu'a ») dans un `sed`
  entre apostrophes fait échouer TOUTE la commande, y compris les `cat <<EOF` qui la précèdent.
  Écrire les notes par l'outil d'écriture ou par Python.
- **Une ligne de Gaudillère posée sans date peut être celle de l'an X** (Saint-Brieuc, 18 octobre
  2026 : posée 1870-1982 faute de date). L'arrêté de réduction des justices de paix du département
  (Rondonneau t. 8, `grep -n "<Ville> sera divisée"` dans l'OCR) la décrit souvent avec les noms de
  1801 : « fontaine à Loup » (passage de la Fontaine-à-Loups), « grande route de Brest » (une suite
  de rues actuelles, pas la rue de Brest d'aujourd'hui). Mesurer la distance de chaque repère à la
  ligne posée ; à 0 m, prolonger la ligne au jour de l'arrêté plutôt que d'en tracer une autre.
- **Un escalier nommé par un décret** (« escalier du boulevard de la Chalotais ») est un tronçon
  BD TOPO de nature `Escalier`, sous le nom d'un passage (`nom_collaboratif_gauche`) : chercher par
  `nature ~* 'escalier'` autour de la voie citée.
- **Retirer une boucle d'une ligne** : `ST_Dump(ST_UnaryUnion(ligne))` la coupe à ses recoupements ;
  jeter le morceau dont le début est la fin, `ST_LineMerge` du reste.
- **Un rebuild en cours** (Louviers, 20 octobre 2026) : `cible_ville`, `coupe_ville` et
  `atom_geom_anr` peuvent manquer pendant des dizaines de minutes. On peut tracer quand même :
  lire le polygone ANR dans `sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg`
  (`-where "id_com='<atome cassini>'"`) vers `public.<ville>_cible`, et remplacer
  `histgis.cible_ville(...)` par cette table dans le script de tracé. `pose_coupe.py` et
  `--ecrire` attendent la fin de `rejouer_apres_rebuild.sh` (`pgrep -f "[r]ejouer_apres"`), qui
  rejoue `98` lui-même.
- **« La rivière X » sans bornes en tête d'une liste de rues** (Louviers : « la rivière Eure et
  rue des Bigards… ») : deux tronçons possibles, l'amont ou l'aval de la première rue. La
  population tranche (48,4 % au Nord contre 48,8 % légal ; l'amont donnait 70,8 %).
- **Un `("point", …)` intermédiaire est rejoint en droite**, pas par les rues (320 m à Louviers) :
  pour suivre un chemin réel, substituer sa géométrie en SQL. Et `("voie", nom)` d'un nom présent
  seulement dans les tronçons peut faire un détour (1 059 m).
- **Un bord tenu tout entier par une commune d'un troisième canton** (Louviers, Tostes) : pas de
  point triple, l'arrivée d'un prolongement sans texte reste libre ; chiffrer la variante.
- **L'OCR du JO de 1985 écrit « Bemay »** (rn lu m, Bernay) : `grep -i <ville>` ne trouve rien.
  Chercher par un canton voisin du même décret, ou par le numéro du décret dans
  `TABLE_ANALYTIQUE_JORF_<année>.txt`.
- **Une rue « jusqu'à la voie ferrée » au-dessus d'un tunnel** (Bernay, rue Lemoing) : le
  croisement est son passage sur le tunnel (`position_par_rapport_au_sol = -1`) ; chiffrer la
  poche entre le tunnel et les rues (1,68 ha).
- **Une route nationale déclassée dont le numéro a disparu de la BD TOPO** (CD 834 de Bernay,
  ex-RN 834) : la page Wikipédia « Route nationale <n> » donne l'itinéraire.
- **Une avenue renommée sur son dernier tronçon après le décret** (Valence : l'avenue de la Marne
  de 1984 continue en avenue du Colonel-Arnaud-Beltrame, nom postérieur à 2018) : lire les noms
  des tronçons qui la prolongent avant de raccorder au bord.
- **Un décret qui place un repère « sur la limite » alors qu'il est en pleine ville** (Valence
  1973 : le centre hospitalier, à 1,9 km du bord) ou qui nomme la mauvaise voisine (« limite de
  Saint-Marcel » pour Chabeuil ou Montélier) : le décret suivant donne la lecture, les contacts
  le montrent ; chiffrer l'autre lecture.
- **Un canal sans toponyme cité par un décret** (canal des Moulins, Valence) : le prendre en SQL
  par `ST_LineSubstring` du tronçon d'eau entre les deux rues qu'il coupe ; `("eau", "")`
  prendrait toute l'eau sans nom.
- **Peu d'IRIS (20 à Saint-Brieuc)** : le prorata des surfaces écartait de 3,5 points ; répartir
  la population des seuls IRIS coupés au prorata des logements BD TOPO (bbox de ces IRIS, deux
  minutes) a ramené l'écart à 0,9.
- **Une rue limite communale avant de devenir limite de canton** (Chartres 1973, rue du
  Faubourg-Saint-Jean, 353 m sur la limite de Mainvilliers) : les tronçons dont
  `nom_collaboratif_gauche` et `_droite` diffèrent le montrent ; la ligne commence où les deux
  noms redeviennent égaux.
- **Un nom disparu de `voie_nommee` survit sur un tronçon résiduel** (Chartres, « boulevard de la
  Résistance » : 47 m collés au bd Maurice-Viollette) : chercher `nom_collaboratif_gauche` dans une
  boîte autour de la suite du texte. Une « rue X » qui ne touche plus le carrefour cité a pu être
  renommée sur sa partie utile (rue du Repos = rue du Souvenir-Français) : prendre la voie qui part
  du carrefour exact.
- **Pendant une reconstruction, `iris_ville` et `cible_ville` manquent** : recharger les IRIS dans
  `public.<ville>_iris` (`ogr2ogr -where "code_insee='…'"` sur `cartes/sorties/iris_villes.geojson`)
  pour éprouver, et attendre la fin (`pg_stat_activity`, processus `rebuild.sh` /
  `rejouer_apres_rebuild.sh`) avant tout `--ecrire` ou `98`.
- **Les WMS d'ortho anciennes** (`ORTHOPHOTOS.1965-1980` vide sur une ville, `1950-1965` en 502 au
  premier essai) : réessayer avant de conclure.
- **Un nom disparu de la BAN survit en alias** (Vernon, « AV THIERS » = avenue
  Pierre-Mendès-France) : chercher dans tous les champs texte de `<insee>_troncons.geojson`
  (`alias_gauche`, `alias_droit`), pas seulement `nom_voie_ban` et `nom_collaboratif`.
- **« Rue Latérale » est un nom commun** (Vernon 1982 : une voie le long d'une voie ferrée). Entre
  deux voies ferrées (la ligne principale et une ligne déposée, visible sur l'ortho 1950-1965),
  tracer les deux lectures et trancher par la population (34,5 % contre 46,1 %, légale 33,9 %).
- **« Au Nord d'une ligne » qui quitte une rue avant son bout** (Vernon : 240 m de la rue de
  Montigny non suivis) peut faire passer tout un quartier de l'autre côté (le vieux centre au Sud) :
  regarder de quel côté tombe chaque quartier avant de croire le nom du canton.
- **Pendant une reconstruction, `atom_geom_anr` disparaît aussi** : exporter la cible en WKT au
  départ, et compter les populations en Python / OGR plutôt que dans une table `public.*`.
  `pgrep -f "[r]ejouer_apres"` dans une boucle d'attente écrite dans un fichier (pas un `sh -c` avec
  des `\x27` entre guillemets doubles, qui a échoué en silence).
- **OGR sous `/usr/bin/python3`** : `GetGeometryRef().Clone()` avant d'utiliser une géométrie hors de
  la boucle, sinon segfault (139). PIL est dans le python système, ni shapely ni PIL dans miniforge.
- **Un chemin rural sans trait BD TOPO** (Dreux 1982 : chemin rural 66, sente rurale 74) reste
  souvent visible au cadastre comme une bande non parcellisée de 3 à 6 m : parcelles de la bbox
  (PCI Express WFS), `ST_Difference(bbox, ST_Union(ST_Buffer(parcelles, 0.2)))`, axe du polygone
  allongé. Des numéros de parcelles cités en 1982 peuvent exister encore (AK 132 / AK 25 / AI 11).
- **Le décret de 2014 traduit les anciens noms** (Dreux-1 : sente 74 → Pershing / Voisin, La Fayette
  → Grande-Falaise, « limite de Montreuil » pour « Chérisy ») : le lire, chiffrer l'écart.
- **Un JO de 1973 porte plusieurs décrets du même jour** : relever le numéro sur l'en-tête du
  département (`JORF_19730725_171` : Eure-et-Loir 73-719 l. 1294, Ille-et-Vilaine 73-723 l. 2041) ;
  Chartres a été écrit d'abord sous le mauvais numéro.

- **Un « jusqu'au numéro N » se localise par la BAN** (Alès, 21 octobre 2026) :
  `api-adresse.data.gouv.fr/search/?q=311A avenue Youri Gagarine&citycode=30007`. Des numéros
  restés à une voie (le 311 B, 80 m plus loin) désignent l'ancien tracé d'un chemin disparu
  (chemin rural n° 27). Le sens de la numérotation se lit sur deux numéros.
- **`_plus_court` fait des détours énormes où la BD TOPO manque un lien** (Alès : 1 415 m pour
  520 m à vol d'oiseau) : lister la longueur de chaque tronçon avant d'assembler, mettre en ligne
  droite le lien qui manque, et le dire.
- **Une ligne reprise d'un régime à l'autre suit le texte du nouveau régime** : le décret de 1973
  nomme le Grabieux là où Gaudillère dit « quai du 8-Mai » (Alès, 0,97 ha qui changent de canton
  en 1973) ; la note chiffre l'écart.
- **Grande ville : `trace_mixte` est trop lent** (Toulouse, 21 octobre 2026, 121 Mo de tronçons).
  Charger la BD TOPO dans `public.<ville>_*` et router en PostGIS + Python : le Dijkstra « en
  couches » (nœud, voie k, voie entamée) de `cartes/sorties/decoupes/31555_toulouse/route.py` impose
  chaque voie dans l'ordre. Sans l'état « voie entamée », il sautait des voies entières (route de
  Saint-Simon sur 3,4 km à la place de cinq voies).
- **Une autoroute à échangeur ne se route pas par son numéro seul** (rocade de Toulouse) : les
  chaussées ne sont pas reliées aux bretelles ; donner des points de passage sur l'axe.
- **« La voie ferrée » au croisement d'une rue peut être la mauvaise ligne** (faubourg Bonnefoy :
  ligne principale de Matabiau au lieu de la ligne de Lexos) : prendre le point de la voie ferrée
  le plus proche du bout de la voie suivante.
- **Une route qui touche une voisine puis revient** (Nîmes, route de Saint-Gilles : limite de
  Caissargues, puis de nouveau dans Nîmes 2,4 km plus loin) : `("voie", …)` a tracé 13 km. Finir au
  point où la voie touche la limite.
- **Les numéros de départementales changent entre deux décrets** (Nîmes : CD 40 en 1973, CD 540
  en 1982 pour la même route ; « CD 133 » introuvable) : la topologie identifie la route, pas le
  numéro.
- **Un régime dont la loi n'est pas lue peut se déduire du suivant** (Nîmes 1880 : les communes
  rurales du 1er passent à I et V en 1973, celles du 3e à III et IV ; la limite 1/3 est donc
  I/IV + IV/V) : l'écrire sous la source `main`, note commençant par « HYPOTHESE ».

- **Un décret qui ÉNUMÈRE des voies par canton au lieu de décrire une limite** (Ajaccio 1973,
  23 octobre 2026) : la ligne passe entre les voies des deux listes ; numéros et côtés de rue se
  réduisent à l'axe, chaque rue coupée se chiffre. Le décret suivant (1982) et celui de 2014
  donnent de vraies limites, qui reprennent souvent l'ancienne : les lire d'abord.
- **« Passant au Sud des lieux-dits A, B, C » dans le maquis** : seuls des points à une centaine
  de mètres des toponymes BD TOPO (`zone_d_habitation`, `detail_orographique` : Punta, Bocca, Col)
  sont possibles ; chiffrer l'écart avec un tracé par les lieux-dits eux-mêmes (70 ha à Ajaccio).
- **Un nom de résidence peut couvrir des immeubles aux noms trompeurs** : les immeubles
  « Napoléon, Lucien, Laetitia » de la BD TOPO sont aux Jardins de l'Empereur, pas dans la
  « résidence Napoléon » du décret. Le contour `zone_d_habitation` de la résidence sert de limite.
- **Le routeur PostGIS par voie imposée** (`cartes/sorties/decoupes/2A004_ajaccio/route.py`) fait des
  épingles quand un point de passage n'est pas un nœud : le remplacer par le nœud le plus proche
  (sauf aux bouts et aux droites), puis `desboucle.py`.
- **Une voie ferrée déposée peut survivre comme route sans nom** (Quimper, ligne de Pont-l'Abbé) :
  absente de `<insee>_fer`, son emprise porte des tronçons routiers sans nom ; les repérer sur
  l'ortho 1950-1965, les ajouter comme pseudo-voie dans une copie de `<insee>_voies.geojson`
  (`VOIRIE` redéfini) et tracer par `("voie", …)`.
- **Une route qui franchit une anse où le contour ANR se pince** (Quimper, D34) détache un morceau :
  une deuxième ancre pour la même fraction.
- **`--morceaux N` avec des ancres partielles** (Brest 1973 et 1985 : quatre cantons sur huit ont
  une unité) : `--vides-admis` = nombre de morceaux sans ancre, sinon NON CONFORME.
- **Légifrance par le navigateur intégré** : WebFetch n'en rend qu'un résumé ; `navigate` puis
  `get_page_text` rend le décret entier (Brest, décret 91-211).
- **Un décret qui borne par renvoi** (« limites des cantons de Brest-II et Brest-V ») : les limites
  non redécrites restent en vigueur ; les reprendre sous l'identifiant de chaque régime.
- **Agents en parallèle : un sous-dossier du scratchpad par ville** ; le scratchpad est partagé.
- **WFS `batiment` filtré en CQL** : `BBOX(geometrie, …, 'EPSG:2154')`, cinquième argument compris.
- **Le décret de 2014 donne des coordonnées Lambert 93** (Bastia, 2014-255 : lignes et segments
  chiffrés) que la transcription Wikipédia saute : lire Légifrance avant de router un
  « prolongement » ou une « ligne de N mètres ».
- **Un décret-liste (1973) se trace par un Voronoi des voies listées** (Bastia : densifier à 8 m,
  contours des lieux-dits, `cartes/sorties/decoupes/2B033_bastia/construit_1973.sh`), puis contrôle de
  population ; les contraintes d'un autre texte (2014, 1982) s'appliquent après.
- **Les arrêtés de l'an X qui ÉNUMÈRENT rues et hameaux** (Dourdan, Avesnes, Le Quesnoy, 7 décembre
  2026) se tracent pareil : `cartes/sorties/decoupes/lot_an-x/voronoi.sql` (graines N/S : voies BAN,
  tronçons, lieux-dits, bord communal étiqueté par le canton de la voisine), `vor_ligne.sql` (la
  frontière, plus longue composante), `vor_rendu.py` (image avec les logements). **Le bord comme
  graine** fait aboutir la ligne aux points triples (Avesnes, Le Quesnoy : 0 à 34 m) ; il laisse des
  miettes le long du bord, que la découpe rattache, mais là où les voisines alternent sur peu de
  distance (Dourdan, Roinville) il découpe des bandes : s'en passer et dire la distance aux points
  triples. Les noms révolutionnaires (Égalité, Liberté, Fraternité, République) ne se retrouvent
  pas ; un nom actuel identique n'est pas forcément l'ancien : à Le Quesnoy, la « rue des Écoles »
  de la BD TOPO faisait passer l'Est de 53,7 à 42,1 % des logements (légal 56,9 %) — trancher
  par la population. Lire l'image (feuillet = page + 58 dans `bub_gb_A25OAAAAYAAJ`), pas l'OCR.
- **Les noms des cantons de l'an X ne disent pas toujours la direction** : Le Quesnoy « Ouest »
  est le nord de la commune, « Est » le sud. Lire les communes rurales et leurs voisines.
- **Préfixe de table de travail** : une table `public.<ville>_*` peut appartenir à un autre
  travail (`tl_cible` de Toulouse, supprimée par erreur le 7 décembre 2026 en croyant créer une
  table de Toul). Préfixe unique au lot (`anx_`), et `\dt public.<préfixe>*` avant tout `DROP`.
- **Un décret qui divise un canton borne l'ancien** : le périmètre du VI de 1982 donne la limite
  nord du V de 1973 (Bastia).
- **Les parcelles citées en 1982 ne survivent pas au cadastre renuméroté** : des numéros
  identiques dans une section moderne trompent (Bastia, BC 172 / 173, 27 m²).
- **archive.org plein texte trouve des cantons urbains dans des revues médicales et des thèses
  d'hygiène** (Bastia 1873, 1921) quand aucun texte de limite n'existe.
- **`$(echo $VAR)` coupe les `POINT(x y)`** dans les arguments : écrire les ancres en toutes lettres.

- **Le routeur en couches dépasse le départ d'une ligne fermée** (Béziers-I, 24 octobre 2026) :
  il s'accroche à un autre tronçon et revient. Couper l'anneau au premier retour à moins de 0,5 m ;
  ne pas passer `route.nettoie()` sur une ligne fermée, il la réduit à un point. Une étape
  facultative (place citée en 2014 seulement) crée un aller-retour : la retirer de la liste.
- **Une voie communale coupée par une autoroute postérieure** (VC 12 et A75 à Béziers) : le plus
  court chemin fait 2,3 km de détour ; mettre une droite entre les deux bouts et chiffrer.
- **« Ligne droite dans le prolongement » (2014) qui ne rencontre pas le bord** : l'axe du dernier
  tronçon peut partir à l'opposé ; droite au plus court, dite dans la note.
- **Un ancien nom de 1973 survit dans `alias_gauche`** (Rennes, « AV DE L ILE DE FRANCE » =
  avenue Tillon) alors qu'aucune voie BAN ne le porte.
- **« Limites des terrains de X et Y »** quand deux emprises se touchent (CHR et facultés à
  Rennes) : prendre les morceaux du contour de l'une à moins de 8 m de l'autre
  (`zone_d_activite_ou_d_interet`), bout à bout.
- **Une rocade à deux chaussées** (N136) : router par le numéro fait des détours et rend une ligne
  non simple ; prendre une seule chaussée (`ST_LineMerge(ST_Union(ST_SnapToGrid(...)))`).
- **Un décret de renommage (Rennes 1985) n'est qu'un tableau de noms, et un décret « portant
  création de cantons » (91-213, 91-214) peut ne détacher que des communes rurales** : le lire
  avant de supposer un nouveau découpage urbain ; les lignes de 1982 ou 1985 tiennent alors
  jusqu'en 2015 en une seule passe.
- **Une voie rapide en tranchée** (Montpellier, avenue de la Liberté sous la Tour-Buffel) : la règle
  anti-boucle de `nettoie()` efface une épingle sans le dire dans le rapport ; seule l'image le
  montre. Prendre l'axe BAN à la main entre les deux carrefours.
- **Quand les IRIS suivent un régime presque partout** (Montpellier 1985 : 92 à 100 %), un accord
  très bas sur une ligne (1,4 % pour I/VI) désigne une divergence texte / INSEE à chiffrer.
- **`from outils import *` n'importe pas les noms en `_`** (`_pt`) : les importer à part.

- **Une liste qui commence par des voies de limite communale** (Mérignac, 25 octobre 2026 : avenues
  d'Arès et de Mérignac le long de Bordeaux) : les tronçons dont `insee_commune_gauche` et
  `_droite` diffèrent le montrent ; la ligne commence à la première voie intérieure.
- **Une voie suivie en partie seulement** (« avenue de la Marne, rue Alfred-de-Vigny… », la Marne
  jusqu'à Vigny) laisse une poche (47 ha à Mérignac) : la laisser du côté que la lettre lui donne,
  chiffrer la lecture « d'un trait ».
- **Un texte qui finit en pleine ville devant un aéroport** (Mérignac, avenue Kennedy à 2 km du
  bord) : prolongement au plus court par les routes vers le point triple, écrit comme hypothèse,
  avec les lectures IRIS et axe chiffrées ; la population ne tranche pas des hectares vides.
- **La dernière voie coupée par une rocade postérieure** (Pessac, chemin du Pontet) : l'orthophoto
  1950-1965 montre l'ancien chemin ; suivre ses restes (allée Newton, antenne « Voie Romaine »),
  franchir la rocade en droite, remplacer la queue en SQL. Le plus court chemin prenait l'avenue
  parallèle (2,56 ha).
- **WMS `ORTHOPHOTOS.1980-1995` peut rendre une image toute blanche sans erreur** (Pessac) :
  regarder l'image avant de conclure qu'une voie n'existait pas.
- **Un canton créé en 1973 dont les communes restent sous le code du canton mère** (Villenave-
  d'Ornon sous Pessac, 1973-1982, et Pessac sans canton) : lire l'article « l'ancien canton… est
  composé de… » du décret, et consigner.
- **Une enclave bornée par une route que le texte donne à l'autre canton** (Auch 1973, route du
  Garros) : réduite à l'axe, l'enclave touche le reste de son canton ; pas de boucle fermée, la
  limite en fait le tour. La population la confirme (943 logements).
- **Bulletin des lois de 1817** (7e série, t. 5) sur archive.org, `bub_gb_9CUUAAAAYAAJ` (p. 408 =
  n449) ; l'OCR se trompe de numéro d'acte (3509 pour 3309) et de nom : citer l'image.
- **Une commune qui en entoure une autre** (Auch autour de Duran) : le contrôle « chaque morceau
  touche surtout son canton » ne vaut plus ; le dire dans la note.
- **Les IRIS d'une ville COG se lisent au WFS** et peuvent être presque emboîtés dans les cantons
  (Mérignac 23 sur 27, Pessac 18 sur 22) : contrôle utile même sans `iris_ville`.

- **Une fusion qui renomme les cantons sans toucher aux limites** (Saint-Malo, 26 octobre 2026 :
  décret du 26 octobre 1967, « les cantons de Saint-Malo et de Saint-Servan prennent
  respectivement les noms de Saint-Malo-Nord et Saint-Malo-Sud ») : la limite est l'ancienne
  limite communale, partie commune des ANR d'avant la fusion, sans BD TOPO. Elle vaut jusqu'au
  texte suivant, à travers les trous de la base. Les codes d'IRIS suivent les anciennes
  communes, pas les cantons : répartir au prorata des logements, ne pas regrouper par code.
- **Une commune à part d'étang** (Sète, 4 068 ha avec l'étang de Thau) : le « point des limites
  de X et Y » est un sommet du bord en pleine eau. Le point triple du § 7 (centroïde des tampons)
  tombait à 1,8 km ; prendre le morceau du bord à moins de 2 m de la voisine qui touche le moins.
- **Un « quai X prolongé » réduit à un moignon BD TOPO** (Sète, 98 m) : le prolongement réel
  porte un autre nom (quai de la Daurade) ; regarder l'orthophoto.
- **Une ligne qui descend une voie et revient par une parallèle** (Sète, Carrières puis
  Joliot-Curie) laisse à la lettre une poche à l'autre canton (11 ha) : la dire, pas la corriger.
- **Un segment du routeur qui part d'un point à 30 m du réseau** (centroïde d'une chapelle) fait
  une boucle : arriver par une droite à un sommet du tronçon voisin.
- **Sans texte de limite, les résultats par bureau de vote** (Fougères, 26 octobre 2026) :
  les cantonales se renouvelant par moitié, chaque fichier data.gouv (CN08, CN11) ne porte que
  les bureaux d'un des deux cantons d'une ville coupée, DP15 donne le partage de 2015. Si les
  rues du décret de 2014 suivent une limite de bureaux, l'ancienne ligne = celle de 2014 aux
  bureaux qui ont changé de côté près. Les contours de bureaux « méthode INSEE »
  (`contours-bureaux-vote.json`, TopoJSON de 105 Mo,
  `ogr2ogr -s_srs EPSG:4326 -t_srs EPSG:2154 -where "codeCommune='…'"`) sont des Voronoi
  d'adresses : ils coupent les îlots et font des crochets. Écrire sous `main`, note « HYPOTHESE ».
- **La recherche plein texte d'archive.org** passe aussi par
  `https://be-api.us.archive.org/fts/v1/search?q=…` quand `advancedsearch` refuse `sin=TXT`.
- **L'extrait IRIS en CSV a une première colonne entre guillemets** : `grep "^35115"` ne rend
  rien ; filtrer en Python, virgules décimales comprises (`cut -d,` les tronque).

- **Des cantons Est / Ouest dont la part urbaine est nord / sud** (Vitré, 27 octobre 2026 : la loi
  du 19 juillet 1845 renomme Sud en Est et Nord en Ouest, mais donne « Vitré partie sud » à l'Est).
  Ancrer par points, jamais par la direction du nom.
- **Un arrêté rectificatif de l'an X peut remplacer le texte de la ville** (Issoudun : le 26 floréal
  « au lieu de … lisez » substitue une ligne de rues aux « quatre sections » du 9 fructidor an IX).
  La note de bas de page de l'arrêté de réduction annonce les rectifications.
- **Les communes rurales de la base peuvent contredire l'arrêté** (Issoudun 1815-1941 : 3612 / 3613
  intervertis) : ancrer par le texte, pas par les contacts, et consigner.
- **La base peut placer dès 1973 des communes que le décret de 1985 transfère** (Châteauroux :
  Coings, Diors, Luant, La Pérouille) pendant que la ville est sans canton : à vérifier pour toute
  ville dont le régime 1973-1985 manque.
- **Deux passes non datées à ancres par direction** (`=nord`) : la seconde remplace les points
  résolus par la première. Vérifier que les points de la dernière passe tombent dans le bon morceau
  à chaque état de l'ANR (Issoudun : avant et après Les Bordes, 1912), puis `carte_coupe_ville` à
  une date de chaque régime.
- **Une impasse citée comme jonction** qui ne touche pas la rue précédente (Châteauroux, impasse
  Alapetite) : le plus court chemin fait 400 m de détour ; droite dans l'axe de l'impasse, chiffrée.
- **`("commune", insee)` en tête quand la première rue longe la limite** (rue de la
  Fontaine-Saint-Germain, le long de l'Indre) : le départ tombe au milieu de la rue, 700 m perdus.
  Partir de `("point", x, y)` au bout de la rue.

- **Un boulevard à deux tracés sous le même nom** (Joué-lès-Tours, 28 octobre 2026 : bd Jean-Jaurès
  par le pont sur la voie ferrée ou par l'ancien passage à niveau) : `trace_mixte` prend le pont,
  les IRIS l'ancienne route. L'ortho 1965-1980 dit lequel existait ; chiffrer la poche (3,3 ha).
  Un « C.D. 751 » de 1984 peut être la D751C actuelle, pas la voie rapide M751 postérieure :
  lister `cpx_numero ~ '<n>'` et dater par l'ortho.
- **Un nom de projet routier** (« voie expresse U-2 », Échirolles 1985) n'est dans aucune donnée :
  la seule voie rapide qui joint les voies voisines du texte (N87). Une voie rapide à deux
  chaussées entre échangeurs : `("route", …)` fait des centaines de mètres de raccords et des
  boucles ; prendre une chaussée en SQL et la couper entre la voie d'avant et celle d'après.
- **`("point", P)` suivi d'une voie qui continue des deux côtés de P** : le traceur part du mauvais
  côté (Échirolles, 1 265 m au lieu de 320). Commencer au carrefour suivant, poser le tronçon en SQL.
  Et `ST_EndPoint(ST_GeometryN(geom, n))` n'est pas le bout d'une voie : `ST_Dump(ST_LineMerge(voie))`.
- **Un décret qui sectionne « par quartiers » avec renvoi au plan des lieux** (Tours, 4 août 1956,
  dans `jorf_txt`) ne donne aucune ligne : ne pas tracer, demander le plan.
- **Un canton « seul inchangé » après une annexion** (Tours, Centre-I de 1973 après Saint-Symphorien
  1964) : prolonger son ancienne ligne par l'ancienne limite communale pour lui garder sa surface.
  Un rattachement (84-1227) rend intérieure une partie d'une ligne reprise : la couper par
  `ST_LineSubstring` aux points triples, ne pas reposer le tronçon intérieur.
- **Une ancienne voie ferrée reprise par un tramway** (Tours, ligne des Sables) : `nature = 'Tramway'`
  de `<insee>_fer` donne l'axe, l'ortho 1950-1965 le confirme.
- **Un rempart de fort cité par un décret** (Grenoble 1973, « la ligne intérieure des remparts du fort
  de la Bastille ») : la couche BD TOPO `construction_lineaire` (natures `Mur`, `Mur de soutènement`)
  donne les murs ; les enchaîner par `ogc_fid`, vérifier le sens de chacun (un mur à l'envers fait une
  épingle), `desboucle.py` ensuite.
- **Les bâtiments de grands ensembles n'ont souvent aucun logement dans la BD TOPO** (l'Arlequin de la
  Villeneuve : « Indifférencié », 0 logement). Un IRIS sans logement doit retomber sur le prorata des
  surfaces, pas disparaître du calcul : la première version de la requête l'avait omis, et VI
  perdait 1 700 habitants.
- **Une ancienne voie ferrée devenue voie urbaine** (Grenoble, ligne de Chambéry = « Voie Est-Ouest »,
  piste cyclable en 1985) : chercher le nom dans `voie_nommee` avant l'orthophoto.
- **Une voie de 1985 renommée dans un grand ensemble** (« avenue du Général-de-Gaulle » de la
  Villeneuve) : le décret de 2014, qui passe devant les mêmes équipements (bourse du travail,
  école d'architecture), donne le nom actuel (avenue de l'Europe). Les équipements se trouvent dans
  `zone_d_activite_ou_d_interet` ; un équipement disparu (école d'architecture partie) peut y rester
  sous le nom de son successeur (« Cned »).
- **`voies()` d'un routeur entre deux voies parallèles** (rue Léo-Lagrange le long de la Voie Est-Ouest) :
  la jonction calculée par `ST_ClosestPoint` tombe n'importe où sur le parallélisme. Partir du
  carrefour nommé par le texte (Stalingrad), pas d'une jonction calculée.
- **Une avenue que le décret contourne par une rue** (Saint-Martin-d'Hères 1985 : « avenue Potié, rue
  Edmond-Rostand et avenue Potié ») : l'avenue d'aujourd'hui est continue, celle de 1985 ne l'était
  pas. `voies()` rend alors 0 m sur la rue du milieu (ses deux jonctions avec l'avenue sont le même
  point le plus proche) : poser les deux carrefours et un point de passage sur la rue.
- **Les codes INSEE de la base pour les voisines** : chercher par le nom dans
  `cog1968/communes_1968_fusion.csv` avant de mesurer un contact (Poisat est 38309, pas 38317) ;
  un contact nul avec une voisine que le texte nomme est presque toujours un mauvais code.
- **Une commune créée avec des parties de communes de cantons différents** (Chamrousse, 1989 :
  Saint-Martin-d'Uriage au canton de Domène, Séchilienne et Vaulnaveys-le-Haut à celui de Vizille) :
  pas de texte de rues ; la limite est la traversée de la nouvelle commune par l'ancien contour ANR
  de la partie seule de son canton (`ST_Difference(ST_Intersection(ST_Boundary(ancien), cible),
  ST_Buffer(ST_Boundary(cible), 2))`). Source `main`. Le contour ANR de la nouvelle commune peut être
  grossier (arêtes droites) : ne garder que la traversée.
- **`rendu_sans_ihm` plante sur une couche vide** (`'NoneType' object has no attribute 'setSymbol'`,
  ici le `<insee>_fer.geojson` d'une commune sans voie ferrée) : filtrer les couches invalides ou
  vides avant `rendu()`.
- **Les numéros d'un décret se localisent par la BAN** (Limoges 1982, « numéro 87 de la rue Albert-Thomas
  au numéro 120 de la rue Meissonnier ») : `api-adresse.data.gouv.fr/search/?q=120 rue Ernest
  Meissonier&citycode=87085&type=housenumber`. Un numéro absent de la BAN (87 Albert-Thomas) se place
  au-delà du dernier numéro connu dans le sens de la numérotation.
- **Une grande ville décrite canton par canton** (Limoges, seize cantons) : ne pas tracer les
  périmètres, tracer chaque limite commune une seule fois entre ses deux nœuds, les nœuds pris aux
  carrefours que les deux textes voisins nomment. Trente lignes ont donné seize morceaux au premier
  essai ; la population par canton a ensuite désigné la seule ligne fausse.
- **Une rue à deux branches de même nom** (Limoges, rue Rhin-et-Danube) : `voies()` peut prendre la
  boucle ; l'écart de population (+2 200) l'a montré. Fixer le départ au carrefour de la branche directe.
- **Un sentier BD TOPO isolé** (passerelle Montjovis) n'est pas relié au réseau : partir du point de la
  rue voisine le plus proche et poser le point de la passerelle à la main.

- **Une commune annexée à Paris en 1860, coupée entre deux circonscriptions** (Belleville 1857-1863,
  29 octobre 2026) : pas d'`insee_geofla`, donc pas de clé de coupe. `coupe_cle()` rend `A` + l'atome
  (`A3564`) et `coupe_niveau()` le niveau `circo`. `coupe_ville.insee` est en `char(5)` : `AN3564`
  y échoue, et un atome à cinq chiffres (Grenelle, 16141) n'y tiendrait pas. Les fractions
  (`3564#5`, `3564#9`) se déclarent dans `circo/seine_annexees_circo.csv`. `91` les crée, avec la
  géométrie partagée prise à l'ANR de la commune (la commune n'a pas d'`atom_geom`). Il ne les retire
  pas au rejeu, sinon leurs ancres partiraient en cascade. Ni `pose_coupe.py` ni `trace_mixte()` ne
  connaissent la clé : charger la voirie de Paris (`75056_*`, `ogr2ogr -spat` sur l'emprise ANR)
  dans `public.<ville>_*`, éprouver par `ST_Split` en SQL, écrire les CSV à la main.
- **Une ligne posée « depuis 1870 » peut valoir avant** (Moulins, Montluçon, 31 octobre 2026) :
  la colonne « Partage en base non couvert » du tableau désigne ces trous. L'ANR d'une ville sans
  annexion n'a souvent qu'un état (1790-2020) : éprouver la même ligne à une date d'avant
  (`--date-test 1850-06-01`), réécrire avec le nouveau `--de` sous le même `--coupe-id`. La date
  de division se lit dans l'historique de la page Wikipédia du département ; elle peut contredire
  la base (Montluçon : loi du 17 mars 1858, base 1863).
- **Des parcelles de 1973 dans une section qui n'existe plus** (Blois, section AD : cadastre
  renuméroté) : le décret de 2014 peut redécrire la même limite avec un repère du terrain
  (« lisière de la forêt, allée de Bégon »). Prendre le contour BD TOPO `zone_de_vegetation`
  entre ses deux points d'accroche (`ST_LineSubstring` de l'anneau), et vérifier sur l'orthophoto
  1950-1965 que la lisière était déjà là. Un étang disparu se cherche sur la même orthophoto.
- **Une ligne de l'an X qu'un décret de 1973 récite** (Blois : la « grande rue », limite I / III
  de 73-661) : écrire la ligne de 1973 comme une sous-chaîne exacte de celle de l'an X
  (`ST_LineSubstring` jusqu'à la Loire), pour que les deux régimes tombent au même endroit.
- **Arrêter un export avant `--ecrire` sur le même département** : l'export sera à refaire de
  toute façon. `kill` du processus, puis `pg_cancel_backend` de sa requête restée dans
  `pg_stat_activity` ; le dossier `dep/NN` est effacé au départ de l'export et manque jusqu'au
  suivant.
- **Les CSV du dépôt sont souvent en CRLF** (`coupes_ville.csv`, `coupes_ville_ancres.csv`,
  `circo/seine_annexees_circo.csv`). Python `open(…, 'w')` et `csv.writer(lineterminator='\n')`
  écrivent du LF. Le premier a réécrit les 45 lignes du fichier. Vérifier `grep -c $'\r$'` contre
  `wc -l` après chaque écriture.

- **Un décret qui ne divise qu'un canton** (Blois, 82-60 : IV en IV et V) laisse les autres
  limites en place. Reprendre les lignes de l'ancien régime sous des `coupe_id` du nouveau
  (`41018-1982-loire`…), du même WKT, en une passe datée du nouveau régime. Ne pas prolonger les
  anciennes : leurs ancres datées (celle de l'ancien IV tombe dans le nouveau V) seraient fausses
  après la division. Éprouver à une date où la base a toutes les fractions (Blois : 2000), même
  si le régime commence plus tôt.
- **Lire ensemble les descriptions des deux cantons qui se partagent la ville.** À Blois, V finit
  sur la « rue Nouvelle » puis sur Saint-Sulpice, et IV a pour limite ouest la rue Paul-Mahoudeau,
  qui finit sur l'Arrou. Seule une limite IV / V qui quitte la D201 vers la rue Mahoudeau
  respecte les deux textes. Suivre la rue de la Picardière vers l'ouest aurait mis la rue
  Mahoudeau à l'intérieur de IV.
- **Attendre la fin d'un processus avec `pgrep -f "[e]xport_web.py"`** échoue quand la même
  commande lance ensuite `export_web.py` : le shell qui attend porte ce nom dans sa ligne de
  commande et se trouve lui-même, indéfiniment (1er novembre 2026). Attendre un PID précis
  (`while kill -0 $PID`), ou lancer l'étape suivante après la notification de fin.

- **« Le bras principal (Nord) » d'une rivière à plusieurs bras** (Romorantin, 1er novembre 2026) :
  la BD TOPO classe chaque tronçon (`type_de_bras` : Principal, Secondaire, Inconnu), et nomme les
  bras secondaires « Bras de la <rivière> ». `trace_eau` filtre le toponyme exact mais prend le plus
  court chemin, y compris par un bras « Inconnu ». Assembler l'axe « Principal » en SQL
  (`ST_LineMerge(ST_Intersection(ST_Union(ST_SnapToGrid(ST_Force2D(geom), 0.01)), cible))` sur la
  liste des `ogc_fid`). Pour peser les îles, polygoniser la commune par TOUS les bras : les axes
  coupés à la cible donnent des GeometryCollection, et `ST_Node` les refuse. Passer par
  `ST_CollectionExtract(…, 2)`, `ST_Dump`, puis `ST_UnaryUnion` avec le contour, et `ST_Polygonize`.
  Population par île (IRIS au prorata des logements) : le bras sud donnait 64,4 % au Nord contre
  60,9 % légal ; les bras plus au nord que l'axe principal ne bordaient que des îlots sans logement.
- **Une rivière qui vient d'une commune du canton Sud et repart vers une autre** (Villeherviers puis
  Pruniers) : le morceau Nord touche surtout des communes du Sud. Le contrôle par les contacts ne
  vaut rien ici ; le dire dans la note plutôt que chercher un point triple.
- **Pour éprouver hors de `98` une ligne qui finit à 1 m du bord**, `ST_Split` ne coupe pas :
  ajouter un `ST_ShortestLine` au bord pour chaque bout, puis `ST_Difference(cible, ST_Buffer(…, 0.05))`.
- **« Au Nord de la ligne de chemin de fer X—Y »** (Vendôme, 2 novembre 2026) : lister les
  tronçons « Voie ferrée principale » à moins de 300 m de la cible avec leurs bouts, les enchaîner
  à la main (une seule voie en gare), `ST_Intersection` avec la cible. Écarter la LGV (`nature =
  'LGV'`) quand elle est postérieure au décret. La ligne finit exactement sur le contour, si bien
  que `ST_Split` ne coupe pas pour les contrôles maison : `ST_Difference(cible,
  ST_Buffer(chaine_entiere, 0.05))` avec la chaîne non coupée, qui déborde.
- **« Les quartiers sur la rive droite » sans que la rivière soit nommée comme limite** (Roanne,
  2 novembre 2026) : toute la rive droite va au canton, donc l'axe de la rivière est la limite en
  amont du confluent où le texte la quitte. Le contour peut couper la rivière (Roanne : l'axe sort
  de la commune sur 150 m) et isoler une bande de rive droite : une seconde ancre pour le même
  canton. Garder dans la ligne le tronçon hors commune ; `98` le tolère.
- **Polygoniser soi-même pour compter des logements est trompeur** : `ST_Difference(cible,
  ST_Buffer(ligne, 0.05))` a soudé à Roanne une bande que `pose_coupe.py` sépare (calage à 1 m).
  Un tampon de 1,5 m rend les mêmes morceaux. Et un `sum(ST_Area)` sur une jointure avec les
  bâtiments compte l'aire autant de fois qu'il y a de bâtiments.
- **Une « route de X » du décret qui n'est plus la voie BAN de ce nom** (Saint-Chamond 1984) : la
  « route de Saint-Étienne » de la BAN est à 300 m du texte, et le tronçon qui relie la voie
  précédente à la suivante porte encore « RTE DE SAINT-ETIENNE » en `alias_gauche`, sous un autre
  nom BAN (esplanade François-Mitterrand). Lister les alias des tronçons entre les deux voies
  voisines du texte avant de prendre la voie homonyme.
- **Un texte qui revient sur ses pas** (Saint-Chamond : rue Loubet vers le sud, puis rue Sibert
  vers le nord) laisse un triangle d'un côté. Le suivre à la lettre et chiffrer le triangle en
  fermant la sous-chaîne de la ligne par une corde (`ST_MakePolygon(ST_AddPoint(s,
  ST_StartPoint(s)))`).
- **Réseau ferré réduit aux voies principales pour `trace_mixte`** : copier les `42207_*` dans
  un dossier de la découpe, réécrire `<insee>_fer.geojson` avec `-where "nature='Voie ferrée
  principale'"`, et poser `VOIRIE = "<ce dossier>/"` en tête du script : `trace_mixte` le lit.
- **`--ecrire` pendant l'export d'une autre session sur d'autres départements** (1er novembre 2026) :
  l'écriture et la recette ont fini sans erreur, et l'export a continué. Ne pas arrêter un export
  qui n'est pas le sien.

- **Un boulevard au nom disparu se reconnaît au texte du canton voisin** (Saint-Étienne, 3 novembre
  2026 : « boulevard du Général-Weygand ») : le Nord-Est-II passe du boulevard directement à la
  limite de La Talaudière, sans longer Saint-Jean-Bonnefonds ; des deux rues candidates, seule la
  rue Jean-Rostand aboutit près du point triple (71 m, contre 897 m pour la rue Jean-Huss). Lire
  les deux descriptions qui bordent la voie avant de choisir.
- **Un nom écrit en un mot dans la BD TOPO** (« rue de la Harpe » = « Rue de Laharpe ») échappe à
  une recherche mot à mot : chercher aussi la sous-chaîne sans espace.
- **Un décret de 1973 qui divise les cantons de 1860** reprend leurs lignes (A-B, C-D) et borne les
  communes annexées par leurs anciennes limites (« limite de l'ancienne commune de Terrenoire ») :
  reprendre les WKT anciens sous des `coupe_id` du régime, et les sous-chaînes des lignes de contour
  déjà posées pour la période d'annexion (`42218-3`, `-5`). Une ligne ancienne prolongée hors de la
  commune (A-B jusqu'au contour de 1855) se coupe là où elle touche la limite.
- **Le routeur à voies imposées laisse des épingles aux points de passage** (Saint-Étienne, cinq
  lignes) : `cartes/sorties/decoupes/42218_saint-etienne/nettoie.py` retire les sommets où la ligne fait
  demi-tour (angle > 150°), puis `desboucle.py`. Une avenue en lacet (Benoît-Charvet, 312 m) se
  coupe par sa corde et se chiffre (0,58 ha).
- **La base de population IRIS 2012 convertie en CSV** a deux lignes d'en-tête : la sixième
  (index 5) porte les codes (`IRIS`, `COM`, `P12_POP`). Et effacer le CSV dans la même commande
  que l'extraction, après un `;`, le perd quand l'extraction échoue : plusieurs minutes de conversion
  à refaire. Enchaîner par `&&`, ou effacer à part.
- **Une commune rurale coupée par une fusion** (Alleyras, 3 novembre 2026 : Vabres réunie par
  arrêté du 28 décembre 1965, « les limites cantonales anciennes n'ayant pas été modifiées ») :
  l'article Wikipédia de la COMMUNE, pas la liste des cantons, donne l'arrêté et la règle. La ligne
  est l'ancien contour ANR de la commune absorbée, partie intérieure ; contrôler qu'il suit ce que
  le texte en dit (rive gauche de l'Allier : 31 m d'écart moyen à l'axe) et que les deux morceaux
  ont les surfaces ANR des deux anciennes communes.
- **Les logements trompent quand le centre ancien est vide** (Brioude, 3 novembre 2026 : 37,3 % des
  logements BD TOPO au Nord contre 45,8 % de population légale). Les logements comptent les vacants,
  nombreux dans un vieux centre. Avant de chercher une autre lecture, regarder les IRIS : deux IRIS
  « Nord » et « Sud » (WFS, même pour une ville COG) donnaient 45,7 %, et leur limite suivait la
  ligne à 91 %.

- **L'ancienne route nationale garde son nom sur la départementale** (Le Puy, 3 novembre 2026 : la
  RN 88 de 1973 est l'avenue Foch, l'avenue Baptiste-Marcet et la D188, dont les tronçons portent
  `nom_collaboratif` « RTE NATIONALE 88 » ; la N88 actuelle est une déviation). `("route", "N88")`
  prend la déviation et fait 1,7 km de raccords : router sur le nom, pas sur le numéro.
- **Une ligne du texte qui longe la limite communale** sur quelques centaines de mètres (boulevard
  Bertrand et Dolaizon contre Vals) pince un canton en deux parts : deux ancres pour la même
  fraction, pas de `--rogner` (il couperait la ligne en deux).
- **Un régime posé sur cinq fractions dont deux seulement existent en base** (Le Puy 1973-1985) :
  avant, la date n'était pas découpée ; après, le tirage rend deux morceaux et perd le reste (519 ha).
  Le dire dans `a_inscrire_en_base.md` avec l'aire perdue.
- **Une grande ville décrite canton par canton, en 1973 puis en 1985** (Nantes, 4 novembre 2026) :
  tracer chaque limite commune une seule fois (18 lignes pour dix cantons), puis réutiliser les
  mêmes WKT sous les `coupe_id` du régime suivant, sans les lignes devenues intérieures (le boulevard
  Schuman au Sud du Cens, la limite V / VI dans Nantes-XI). Le routeur en couches de Toulouse
  (`decoupes/31555_toulouse/route.py`) se copie tel quel en changeant le préfixe des tables. Les lignes déjà
  posées pour le régime d'avant (Erdre, canal Saint-Félix, bras de la Madeleine) se reprennent en
  sous-lignes plutôt que de les retracer.
- **Des tables `public.<ville>_*` d'un essai antérieur** : `ogr2ogr -nln` sur une table existante
  AJOUTE les lignes (Nantes : `nantes_voies` doublée). Lister `pg_tables` avant de charger, et
  prendre un préfixe à soi (`nt_`). Pour réparer : supprimer les `ogc_fid` au-delà du compte d'origine.
- **Le WFS des bâtiments coupe les grosses réponses** (Nantes, `IncompleteRead` à 2,9 Mo) :
  télécharger par tuiles (5 × 5) et dédoublonner par `cleabs` (`decoupes/44109_nantes/batiments_tuiles.py`).
- **La population IRIS 2012 dépasse la légale 2011** (Nantes : +1,3 %) : corriger de ce rapport avant
  de lire un écart par canton.
- **Un numéro de route nationale qu'aucune donnée ne porte** (Rezé, 4 novembre 2026 : la « RN 23 bis »
  du décret 73-725 ; la RN 23bis de Wikipédia va de Pré-en-Pail à Ancenis, la RN 23 de Rezé est la
  D723). Le SCAN 50 de 1950 montre les routes d'alors en rouge, sans numéro : y lister celles qui
  joignent les deux repères du texte (la Loire, la limite de Bouguenais), puis trancher par la
  population. Pour superposer la BD TOPO, extraire les pixels rouges du PNG en points Lambert 93
  (`r>200, g<80, b<80`) et mesurer quelle part de chaque voie est à moins de 12 m. La route de
  Pont-Rousseau à Bouguenais donnait 34,0 % contre 33,9 % légal ; le boulevard du Général-de-Gaulle
  (D723), au plus 14 %.
- **Des voies communales numérotées** (Saint-Herblain 1982 : « VC 5, VC 204, CD 101, VC 2, CD 17, VC 118,
  VC 126, CD 107 ») n'ont pas de numéro dans la BD TOPO. Le décret de 2014 reprend souvent la même
  limite avec les noms d'aujourd'hui, et la carte de 1950 montre les anciens chemins : les apparier
  dans l'ordre, puis contrôler par la population (54,5 % contre 54,2 %). Les CD sont les M de
  Nantes Métropole (CD 17 = M17, CD 107 = M107) ; l'ex-RN 165 est la « Route de Vannes » BAN, pas
  la M965. Les rues seulement collaboratives (« R VASCO DE GAMA ») s'ajoutent comme voies dans une
  copie de `<insee>_voies.geojson`, sinon le plus court chemin prend la bretelle d'à côté.
- **« Située à l'Ouest » pour le canton Est** (Saint-Herblain, JO du 22 janvier 1982) : une coquille
  que la population tranche. Ancrer par points.
- **Un décret qui « détache » des secteurs à l'ouest de lignes de rues** (Saint-Nazaire, 85-130 art. 3)
  ne donne pas la limite entière : la nouvelle limite est l'ancienne (1982) déviée par ces lignes.
  Les tracer à part, vérifier où elles s'accrochent (la rue Schubert de la première et l'allée des
  Lilas de la seconde partent du même carrefour), puis assembler en SQL : ancienne ligne jusqu'au
  départ de la première, les deux lignes, ancienne ligne depuis l'arrivée de la seconde. Le
  « boulevard Laënnec » en fin de première ligne n'était que ce carrefour : `trace_mixte` a remonté
  tout le boulevard (1,3 km) avant que la règle anti-boucle n'en retire 972 m.
- **« Une ligne parallèle à la rue X passant à l'Est des immeubles qui la bordent »** : courbe
  parallèle (`ST_OffsetCurve` de l'axe simplifié, 45 m à Saint-Nazaire, d'après les bâtiments BD
  TOPO), raccordée en droite à ses deux voisines. Le traceur, lui, prend la rue elle-même et fait un
  aller-retour sur la voie précédente.
- **Une forme-écluse ou un bassin de radoub** (forme Joubert) n'est ni dans les voies ni dans l'eau
  BD TOPO : l'orthophoto actuelle (`ORTHOIMAGERY.ORTHOPHOTOS`, WMS) en donne l'axe. Quand l'axe
  prolongé ne rencontre pas le contour (presque parallèle à la limite dans l'estuaire), finir au
  point du contour le plus proche de la porte.
- **Le boulevard de l'Hôpital de 1973 est l'alias d'une voie renommée** (`alias_gauche` « BD DE
  L'HOPITAL » sur le boulevard Jean-de-Neyman) : chercher `alias_gauche/droit` avant d'ajouter une
  pseudo-voie.
- **Un régime absent de la base avec des ancres** (Saint-Nazaire 1973-1985) : `--morceaux N
  --ancres-datees` et les mêmes points d'un régime à l'autre ; les trois passes s'éprouvent à blanc
  d'abord, puis s'écrivent dans un seul script (une recette de `98` par passe).

- **Un transfert de territoire entre communes n'est pas dans `insee_mvt`** (Orléans, 4 novembre
  2026 : La Source prise à Olivet et Saint-Cyr-en-Val en 1959) : le COG ne note que créations et
  fusions, et l'ANR peut n'avoir qu'un état (1790-2020) qui contient déjà le territoire transféré.
  Les lignes n'en souffrent pas, mais le canton qui reçoit ce territoire est trop grand avant la
  date : le consigner. Une rivière qui est presque partout limite communale peut ne séparer deux
  cantons que dans l'étranglement qui relie deux parties de la commune (la Dhuy, 107 m) ;
  `trace_eau` le trouve seul.
- **Une place citée comme bout d'une rue qui ne la touche plus** (« rue Émile-Zola (jusqu'à la
  place Albert-Ier) », Orléans 1982 : la rue BD TOPO commence 230 m plus au nord, derrière la gare) :
  droite dans l'alignement de la rue jusqu'à la place, chiffrée. Le routeur faisait 273 m de
  raccord par les rues voisines et une épingle sur le boulevard.
- **Un décret qui renomme deux cantons sans les redécrire** (Orléans 1973 : Est → Bourgogne, Ouest
  → Carmes) laisse leur limite sans texte : la prendre au décret suivant qui les recrée (82-81) et
  passer cette seule ligne en source `main` dans le CSV après `--ecrire`, puis `98` sous `appliquer`.

- **Un nom de l'an X déformé par l'imprimeur** (Cahors, 4 novembre 2026 : « pont de Nolandre » =
  pont Valentré, par la « rue de Valandrès » ; « Portal-Guarel » = le Portail Garrel, porte sur les
  fossés devenus boulevard Gambetta) : la recherche plein texte d'archive.org sur le nom de la porte
  ou du faubourg trouve les monographies locales qui le situent. Le décret de 2014, qui suit souvent
  la même ligne dans la ville, confirme la lecture.
- **Un texte de l'an X qui va « du Lot au Lot »** dans une ville prise dans un méandre ne dit rien des
  deux rives : prendre les prolongements du décret de 2014, puis les éprouver par les points triples
  (Cahors : 61 m à l'est, 2 km à l'ouest) et la population ; source `main`, note « HYPOTHESE ».
- **Avec peu d'IRIS (9), le prorata des surfaces trompe de 4 points** (Cahors, Sud 37,6 % contre
  33,2) ; au prorata des logements, il faut télécharger les bâtiments de TOUS les IRIS coupés : un
  IRIS hors de l'emprise téléchargée garde ses 93 logements de bord et donne toute sa population au
  mauvais morceau (Cabazat, 3 000 habitants).
- **La recette de `98` peut prendre 25 minutes par passe** (4 novembre 2026, 326 villes) : ce n'est
  pas un verrou si `pg_stat_activity` montre la requête `villes0` active sans `wait_event`.

- **Des IRIS nommés d'après les cantons** (Figeac, 4 novembre 2026 : « Zone urbaine Est », « Zone
  urbaine Ouest ») trahissent le découpage dont l'INSEE s'est servi pour les populations légales par
  fraction : sommer les IRIS candidats (Centre ancien + Zone urbaine Est = 3 906 contre 4 097 légal)
  avant de chercher des raccords aux points triples, qui ajoutaient des hameaux et 300 à 800
  habitants. Une part qui ne touche aucune commune de son canton s'écrit en ligne fermée.

- **L'OCR de Rondonneau t. 8 est déjà dans le dépôt** (Agen, 8 novembre 2026) :
  `cartes/sorties/decoupes/38185_grenoble/rondonneau_t8_djvu.txt`. `tr -s ' ' < … | grep -n "sera divisée"`
  donne les villes partagées par les arrêtés de l'an X sans rien télécharger. Celui de Lot-et-Garonne
  (7 brumaire an X) borne Agen par des rues que le décret de 1973 recite (Pont-Long, Garonne,
  Cornières) : lire l'an X avec le texte de 1973 sous les yeux.
- **Une voie qui mène au point triple n'est pas suivie jusqu'au bout si le texte cite d'autres voies
  après elle** (Agen 1973 : « avenue de Stalingrad, chemin départemental n° 4, avenue de Gaillard ») :
  elle s'arrête au carrefour de la suivante. Suivre Stalingrad jusqu'au point triple déplaçait 86,5 ha ;
  les IRIS suivaient Gaillard (97,6 %).
- **Des chemins ruraux de 1973 sans nom ni numéro dans la BD TOPO** (Marmande : « voie communale
  n° 505, chemin rural de Marmande à Juvelin, chemin rural de Belloc à Charrie ») : regarder d'abord
  les IRIS du WFS, même pour une ville COG. La limite Beyssac-Mauvezin / Magdeleine et Bouilhats
  passait par les trois lieux-dits du texte, à moins de 5 m d'un chemin BD TOPO sur 87 % de sa
  longueur ; le traceur par les noms faisait 2,8 km de détours. Prendre la limite IRIS
  (`ST_LineSubstring` de l'intersection des deux IRIS, attention au sens) et chiffrer ce qui s'écarte
  des chemins.
- **Une commune associée pendant la période** (Mauvezin-sur-Gupie dans Marmande, 1972-2003) : la cible
  change de contour (6 077 ha, puis 4 486). Une voie du texte qui devient limite communale au
  rétablissement (route Lalimant) s'écrit comme ligne à part, bornée à la date du rétablissement, et
  la ligne principale se reprend sous un autre `coupe_id` pour la période suivante.

- **`trace_eau` peut échouer sur une rivière d'un seul tenant** (Mende, 8 novembre 2026 : « There is
  no route from start point to end point » pour le Lot, une seule composante de 16,7 km). Prendre
  alors la traversée en SQL : `ST_LineMerge(ST_Union(ST_Force2D(geom)))` des tronçons du toponyme
  exact, `ST_Intersection` avec la cible, puis composer rivière, rues, rivière par
  `ST_LineLocatePoint` / `ST_LineSubstring` aux deux ponts. Un pont que la BD TOPO ne nomme pas
  (« pont Paulin-Daudé ») est le croisement de l'axe avec le tronçon de la voie qui porte son nom.
- **« La partie de la ville comprise entre la rivière et une ligne de boulevards »** : les « jusqu'à
  la place X » disent quels arcs de la ceinture suivre. À Mende, les arcs nord et ouest laissent la
  vieille ville au Sud ; la population le confirme (57,4 % au Nord contre 59,6 % légal, environ
  70 % avec l'autre lecture).
- **`CREATE TABLE md_x` sous `SET search_path TO histgis, public`** crée la table dans `histgis`,
  pas dans `public` : toujours préfixer `public.` pour les tables de travail.
- **`pose_coupe.py` sans `--coupe-id` numérote les lignes `<insee>-1`, `-2`…** (Angers, 8 novembre
  2026) : sur une ville déjà découpée, il écraserait les lignes d'un autre régime de même numéro.
  Toujours un `--coupe-id` par ligne (`49007-1985-riv`), et un script de passes
  (`decoupes/49007_angers/passes.sh`) qui sert à blanc puis avec `--ecrire`.
- **Un décret « sur plan » (1964) se lit par le décret suivant qui renomme sans redécrire** (Angers :
  « le canton d'Angers-Est prend le nom d'Angers-III ») : les limites de III, décrites par ses voisins
  en 1973, sont celles de l'Est de 1964.
- **Un décret rectificatif peut remplacer le texte deux ans après** (Angers, 75-955 du 16 octobre 1975,
  qui « remplace les articles 1 à 3 » de 73-727) : une passe pour chaque texte, bascule au JO du
  rectificatif ; chiffrer ce qui change (20 ha à Angers).
- **Une avenue « jusqu'aux limites de la ville » qui change de nom en route** (avenue Pasteur →
  avenue Victor-Châtenay) : vérifier que le prolongement tombe au point triple des voisines des deux
  cantons (7 m à Angers) ; ça confirme la lecture.
- **Le routeur à voies imposées accepte une voie deux fois** (« avenue Pasteur … boulevard
  Henri-Dunant et avenue Pasteur ») : chaque mention est une couche. Une étape vide (`[]`) entre deux
  points remplace un repère disparu (ancien carrefour Dumesnil / Henri-Arnault) sans épingle.
- **Une voie BD TOPO coupée en troncons qui ne se touchent pas** (Cholet, rue Charles-Lindbergh, 17 m) :
  le routeur passe par une voie voisine et la règle anti-boucle efface l'aller-retour vers le repère ;
  rien ne se voit dans le rapport sauf les mètres « hors voies du texte ». Lister les composantes de la
  voie (`ST_Dump(ST_LineMerge(...))`), et combler le trou par un segment droit (`("d", A, B)`).
- **Une ancienne nationale déclassée se reconnaît à son nom collaboratif** (Cholet : la D160 porte
  « RTE NAT 160 VERS MORTAGNE ») : chercher `nom_collaboratif_gauche` avant de douter du numéro.
- **« Rue X non comprise », « rue Y comprise »** (Cholet 1973) : la limite est le bord de la rue, pas son
  axe ; tracer l'axe et chiffrer la demi-largeur dans la note (souvent remplacé par les axes au texte
  suivant).
- **Contrôles hors de `pose_coupe`** : une ligne qui finit sur le croisement calculé d'une route et du
  bord n'est pas nodée avec lui à 1e-9 près, et `ST_Polygonize` rend un morceau de moins. Découper par
  `ST_Difference(cible, ST_Buffer(lignes, 0.05))`. `cible_ville()` d'une vingtaine de voisines prend
  plus de cinq minutes : prendre `atom_geom` des voisines et le KNN (`<->`) pour les contacts.
- **IRIS d'une ville COG** : le GeoJSON du WFS (`recupere_iris.interroge`) est déjà en Lambert 93 sans le
  dire ; `ogr2ogr -a_srs EPSG:2154`, jamais `-t_srs`.
- **Ne pas mettre de `timeout` sur une passe `--ecrire`** (Cholet : `timeout 1200` a tué la seconde
  passe pendant `98`) : les CSV sont écrits avant `98`, qui tourne en une transaction (`-1`) et revient
  en arrière. Lancer les passes en arrière-plan sans limite ; si une passe a été coupée, relire les
  CSV puis rejouer `psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql` et lire la recette.
- **Une fusion-association de communes de deux cantons, défaite en partie** (Jullouville, 9 novembre 2026 :
  Bouillon et Saint-Pair à Granville, Saint-Michel-des-Loups et Carolles à Sartilly, 1973 ; Saint-Pair
  repart en 1978, Carolles en 2000). Une ligne par état ANR de la cible (ici 1977 et 1999, un an avant le
  COG) : la limite entre le groupe de chaque canton, prise sur les ANR 1790 des anciennes communes. Une
  commune qui ne touche que son propre canton (Saint-Pair) ne change pas la ligne. `ST_Intersection` de
  deux contours ANR peut ne rendre que des points là où les sommets diffèrent de quelques décimètres
  (Bouillon / Carolles, 2 230 m) : prendre la partie du contour à moins de 0,5 m de l'autre, et retirer le
  premier sommet du morceau ajouté s'il revient sur le bout du précédent (ligne non simple sinon).
- **Une rue coupée par un boulevard posé sur un ancien faisceau ferré** (Cherbourg, 9 novembre 2026 :
  rue du Président-Loubet de part et d'autre du bd Pierre-Mendès-France) : le routeur en couches ne
  trouve pas de passage et fait un aller-retour par une chaussée jusqu'au carrefour suivant (ici le bout de
  la rue Émile-Zola, que le décret cite justement avec une « rue Hélain » disparue). Couper la voie en deux
  segments et franchir en droite (18 m) ; chiffrer la lecture par les rues voisines (1,44 ha).
- **Une commune fusionnée dont le décret de fusion redéfinit un canton par « l'ancienne commune »**
  (Cherbourg-Octeville 2000, art. 5) : la ligne est l'ancienne limite ANR, et la ligne de 1973 de l'autre
  commune garde sa période entière, son bout sur l'ancien contour suffisant au raccord.
- **Des limites de sections cadastrales de 1982 qui n'existent plus** (Saint-Lô, 9 novembre 2026 : AR, BM,
  A1, A2, H1 ; sections actuelles 0D à DE, couche WFS `CADASTRALPARCELS.PARCELLAIRE_EXPRESS:feuille`) : le décret
  de 2014 décrit la même portion par des rues ; les suivre et dire qu'aucun écart n'est mesurable. Une route
  départementale que les deux textes nomment différemment (CD 88 en 1982, D86 en 2014), les deux atteignant la
  commune voisine citée : suivre 1982 et chiffrer l'autre.
- **Pour contrôler une découpe hors de `pose_coupe.py`** : `ST_Difference(cible, ST_Buffer(ligne, 0.05))` ne
  coupe pas si les bouts ne sont pas exactement sur le bord ; ajouter `ST_ShortestLine` de chaque bout au bord
  dans le `ST_Collect` (sinon la « part Ouest » est la commune entière).

- **Une commune voisine en coin dans la ville** (Châlons-sur-Marne, 11 novembre 2026 : Saint-Memmie,
  du canton II en 1973) : les premières voies des deux textes (avenue de Metz, rue des Vieilles-Postes,
  avenue Roosevelt…) suivent la limite de cette commune ; elles bornent le canton, pas la ville. La
  ligne interne commence où le texte QUITTE la limite communale (ici au milieu de la rue des
  Quatre-Vents). Tracer d'abord le contour de la voisine sur la carte des voies citées.
- **`cantons/chronologie_cantonale.csv` peut se tromper de décret** : il date Châlons-4 du 1982-01-15
  (82-32, qui ne crée que Reims-IX) ; c'est 85-147 du 31 janvier 1985. Lire le décret avant de
  dater, et chercher le numéro dans `TABLE_ANALYTIQUE_JORF_<année>` quand la date ne donne rien.
- **Les étiquettes de `rendu_sans_ihm` ne s'affichent pas sur des voies multi-parties** : pour
  reconstituer l'ordre d'un texte, `cartes/sorties/decoupes/51108_chalons-en-champagne/carte_num.py` (matplotlib du python
  système) dessine les voies citées numérotées, la voirie en gris et des couches SQL en vert
  (`carte_num.py sortie.png liste.txt extra.sql xmin,xmax,ymin,ymax`, liste `n|nom BAN`).
- **Deux limites de 1985 qui partagent une voie** (Châlons : le boulevard Léon-Blum, limite II / III
  puis I / II sur 91 m) : faire partir la nouvelle ligne du point où elle QUITTE l'ancienne
  (`ST_LineLocatePoint` du dernier point à moins de 1,5 m), sinon une lanière sans surface.
- **Logements contre population, encore** : à Châlons les logements BD TOPO donnaient 34,5 % au canton
  du centre contre 27,4 % légal ; la population IRIS 2012 répartie au prorata des logements, 28,4 %.
  Pour une ville COG, `infra-population-2012.zip` est dans `cartes/sorties/decoupes/26281_romans-sur-isere/insee/`.
- **Un texte « côté par côté »** (Épernay, décret 73-665 : « rue Comte-de-Lambertye côté Nord, rue de
  l'Hôpital côté Ouest, rue Comte-de-Lambertye côté Sud… ») décrit un périmètre de maisons, avec des
  allers-retours d'une largeur de rue. Ramené aux axes, l'aller-retour disparaît ; ne pas chercher
  l'orientation du canton dans les « côtés », ils se contredisent d'une rue à l'autre.
- **Un périmètre qui finit sur une limite communale loin de son point de départ** (Épernay : « … puis
  limite de Mardeuil », l'allée de la Forêt à 1 224 m de Mardeuil et à 391 m de Pierry) : le raccord
  automatique de `98` irait à la voisine la plus proche, pas à celle que le texte nomme. Ajouter le
  point de la limite nommée en tête de ligne, comparer les deux fermetures par la population, et
  chiffrer l'écart en hectares.
- **Population IRIS 2012 des départements 51 à 56** déjà extraite : `cartes/sorties/iris_pop2012_extrait.csv`
  (`code_iris,com,pop2012`, point décimal) ; plus besoin de reconvertir le xls pour ces villes.

- **Un périmètre qui se croise en un nœud** (Vitry-le-François, décret 73-665 : « avenue du Colonel-Moll,
  …, voie ferrée vers l'Est jusqu'à la rue du Passage-Supérieur, rue de la Pépinière, …, voie ferrée vers
  l'Ouest jusqu'à l'avenue du Colonel-Moll ») : le canton est en DEUX morceaux qui se touchent au nœud.
  Une ligne fermée pour l'îlot (première = dernière coordonnée) et une ligne de bord à bord qui passe par
  le même nœud ; une ancre par morceau, même atome.
- **Un élément qui commence au milieu de la commune** (Chaumont : « ligne S.N.C.F. depuis le viaduc ») :
  vérifier sur l'ANR que le point cité n'est pas une ancienne limite communale ; sinon prolonger le même
  élément jusqu'au bord et chiffrer l'autre fermeture (droite au point triple des voisines).
- **Les routes nationales de 1973 traversaient les villes** : la RN d'un décret n'est presque jamais la
  déviation actuelle (`cpx_numero` N4 de Saint-Dizier). La reconstituer par les ponts (`position_par_rapport_au_sol`
  = 1) et les noms (« Route nationale 4 », avenues renommées après 1973 : Benoît-Frachon, Edgard-Pisani).
  Un « pont enjambant la ligne » peut être devenu passage à niveau sur une voie déclassée en voie de service :
  remettre ce tronçon dans le `fer` local.
- **`trace_mixte` ne cherche que `nom_voie_ban`** : pour un nom qui n'existe qu'en `nom_collaboratif_gauche`
  (« FRM BELLE MAISON »), copier `<insee>_voies.geojson` dans un `voirie/` local et y ajouter ces tronçons
  sous un nom. De même, `("eau", "marne")` prend aussi le « Canal de la Marne à la Saône » : filtrer l'eau
  locale sur le toponyme exact.
- **Quartier rénové (ZUP), rues disparues** (Vert-Bois de Saint-Dizier : rues des Marc, des Hervé, des
  Camille) : chercher si une limite d'IRIS suit le reste du texte (ici le boulevard Henri-Dunant et le
  contour du groupe scolaire, 669 m sur 1 073) et la prendre ; la population le confirme (Nord-Est 4 559
  par la rue voisine, 3 460 par l'IRIS, 3 066 légaux).
- **Population par morceau avant d'écrire** : `cartes/sorties/decoupes/52448_saint-dizier/pop_morceaux.sql`
  (`-v lignes="l1#l2#…"`) découpe comme `pose_coupe` (`raccorde_ligne`, calage, `ST_Polygonize`) et rend
  hectares, logements et population IRIS 2012 de chaque morceau ; tables `public.<ville>_bat`, `_iris`, `_pop`.
- **« À l'est de la rivière et au sud du ruisseau »** (Château-Gontier, 84-1233) : situer chaque élément
  avant de lire « et » ; le ruisseau le Guéret coule sur l'autre rive, la portion est donc une RÉUNION.
  Un ruisseau absent des toponymes hydrographiques se retrouve par le lieu-dit (`BDTOPO_V3:zone_d_habitation`,
  `toponyme ILIKE`).
- **Commune fusionnée après le décret** (Bazouges dans Château-Gontier, 1990) : le texte parle de
  l'ancienne commune ; après la fusion la portion devient une enclave fermée par l'ancienne limite ANR
  (`atom_geom_anr` de la période d'avant) ; deux passes, la coupure à la date de bascule de l'ANR.
- **Deux IRIS qui font exactement la population légale d'une fraction** (Château-Gontier-Est = Faubourg
  + Route d'Angers = 3 944) : l'INSEE a compté la fraction par IRIS ; l'écart entre l'IRIS et le texte
  (ici 574 habitants de l'ancienne Bazouges) est à chiffrer, pas à suivre.
- **Deux lignes qui se rejoignent à moins d'un mètre sans se toucher** (Laval, 11 novembre 2026 : la
  ligne de la rue Hydouze partait à 0,86 m du début de la Mayenne sud) : `raccorde_ligne` ne les a pas
  soudées et deux cantons sont sortis d'un seul morceau. Mettre le premier point de l'une EXACTEMENT
  sur l'autre (`ST_SetPoint(l, 0, ST_StartPoint(m))`).
- **Une rivière qui touche la limite communale puis rentre** (la Mayenne contre L'Huisserie) : finir la
  ligne à la SORTIE définitive de la rivière, pas au premier contact, sinon une poche de l'autre rive
  soude deux cantons.
- **Enchaîner des écritures : un seul script séquentiel**, jamais des boucles `while pgrep -f "<motif>"`
  lancées en parallèle (11 novembre 2026) : la ligne de commande de chaque boucle contient son propre
  motif, `pgrep -f` la trouve, et toutes attendent sans fin. Écrire la file dans un `.sh` du scratchpad
  et le lancer une fois en arrière-plan.
- **Ne jamais écrire dans un fichier de `decoupe_X/voirie/` qui est un lien** (Bayonne, 12 novembre 2026) : la copie
  filtrée d'eau, écrite par-dessus le lien symbolique, a écrasé `cartes/sorties/voirie/64102_eau.geojson` (1 264 tronçons
  réduits à 86). Faire `rm` du lien AVANT d'écrire la copie filtrée ; en cas d'accident, relancer `recupere_voirie.py`.
- **Une voie ferrée déposée** (Bruay-la-Buissière, ligne Bully - Brias) : chercher l'emprise réutilisée dans la BD TOPO —
  voie de bus (`reserve_aux_bus`), voie verte (`cpx_toponyme_voie_verte`) — et la page Wikipédia de la ligne, qui dit ce que
  l'emprise est devenue. Les bouts tombés aux points triples (Houdain/Divion, Houdain/Haillicourt) confirment la lecture.
- **Un sens que le texte ne donne pas** (« la voie ferrée jusqu'à la limite », « par la rivière de la Risle », la « rocade
  Ouest » de Calais) : tracer les deux lectures et garder celle dont les morceaux font les populations légales 2011 par
  fraction ; l'autre reste dans le dossier (`variante_*.wkt`) et dans la note, chiffrée.
- **Un numéro de route impossible** (« route nationale 813 » à L'Aigle : la RN 813 est Caen-Honfleur) : coquille du JO ou de
  l'OCR ; la page Wikipédia « Route nationale NNN » dit où elle passait et en quoi elle a été déclassée (RN 818 → D918).
- **Les noms qui ne sont que collaboratifs dans la BD TOPO** (boulevard du BAB, avenue Pierre-Mendès-France, pont George-V) :
  les ajouter à une copie locale de `voies.geojson` (MultiLineString des tronçons qui portent le nom), `trace_mixte` ne lit que
  `nom_voie_ban`.
- **Une commune associée pendant la période** (Béthune : Verquigneul 1990-2008, Beuvry 1994-1997) : éprouver la découpe à une
  date de chaque contour de la cible ANR ; si les bouts restent sur le contour extérieur, une seule passe suffit, et l'associée
  tombe dans le morceau voisin (à dire dans `a_inscrire_en_base.md` si la base la met ailleurs).
- **Une fraction que l'INSEE compte par IRIS** (Liévin-Nord = Calonne + Marichelles + Saint-Albert, 14 623 contre 14 348) :
  sert à placer un élément introuvable (le fossé Sigier) quand le texte le laisse ouvert ; ne pas en conclure que toute la
  limite suit les IRIS (68 % au sud, 3 % sur la rue Lampin).
- **Un canton renommé à la réunion de deux communes** (Oloron-Sainte-Marie 1858, Nay 1863 : « le canton de Clarac devient
  Nay-Est … parce que Clarac est réunie à Nay ») : la ville est coupée sur l'ancienne limite communale, que l'ANR garde
  (`atom_geom_anr` d'avant la réunion). Lire l'historique de la « Liste des cantons » du département avant de prendre une
  association des années 1970 (Bourdettes) pour la limite : à Nay, c'était la mauvaise. La différence des deux ANR laisse des
  lanières le long du contour : ne garder que la partie intérieure principale. Les populations légales 2011 par fraction
  (Oloron 4 104 / 4 097) confirment.
- **`sed '/…/a\ …'` et l'apostrophe** (12 novembre 2026) : écrire `d’\''après` dans le texte d'un `a\` donne `d’\après`, que
  sed lit comme `\a` = caractère BEL ; le xlsx régénéré devient illisible (`ParseError: not well-formed`) et toutes les
  régénérations suivantes échouent. Ajouter les `REMARQUES` par un petit script Python, ou vérifier après coup qu'aucun
  caractère de contrôle n'est entré dans `tableau_villes.py`.
- **Un plan ancien annoté qui confirme une ligne déjà posée** (Évreux, 16 novembre 2026 : plan Quettier de
  1889, limite Nord / Sud en vert, nord à GAUCHE) : dessiner la ligne posée sur la voirie BD TOPO tournée comme
  le plan (`(x, y) -> (-y, x)` pour un nord à gauche, matplotlib du python système, noms BAN en petit) et
  comparer rue par rue avec les noms de l'époque (rue Saint-Léger = Maréchal-Joffre, rue de la Préfecture =
  Verdun, avenue de Cambolle = Foch). Sans écart visible, ne pas retoucher la géométrie : citer le plan dans la
  note et étendre la PÉRIODE si le plan la dit plus longue que le texte (ici 1815 au lieu de 1870,
  `--date-test 1850-06-01`). Copier le plan dans le dossier de la ville (`cartes/sorties/decoupes/<insee>_<nom>/`).
- **Des limites de sections cadastrales dans un décret de 1982** (Clermont-Ferrand, 30 novembre 2026 : « limites des
  sections cadastrales MW-MY, MT-MS… ») : le Parcellaire Express garde souvent les lettres de 1982 (WFS
  `CADASTRALPARCELS.PARCELLAIRE_EXPRESS:feuille`, `cql="code_insee='…'"`, union par `section`). La limite d'une paire =
  `ST_Intersection(ST_Boundary(a), ST_Buffer(b, 0.5))`. Pour enchaîner plusieurs paires, les mettre bout à bout dans
  l'ordre en orientant chacune (`decoupes/63113_clermont-ferrand/trace_clermont.py`, `sec()`) : un `ST_LineMerge` de leur union se casse
  en plusieurs composantes et une sous-chaîne n'en garde qu'une (416 m au lieu de 1 145).
- **Un plan des archives « découpage cantonal » tranche les incohérences du décret** (Clermont, plan AM 1930 W 7) :
  « la limite MR-MO » du texte séparait deux sections du même canton (la limite réelle passe au nord de MR) ; la
  « rue de la Charme » actuelle est entièrement dans Montferrand (la limite suit le boulevard Quinet jusqu'à la voie
  ferrée) ; le « chemin de Fontbeloux » de 1982 longeait la section MY, la BD TOPO n'en nomme plus que le bout est.
  Le plan montre aussi des limites de sections non citées (MP-MS, MR-MY, AC-MR, AD-MR) qui ferment le canton. Demander
  aux archives municipales le plan du recensement qui suit le décret : Clermont l'a envoyé en photos.
- **Un tronçon au nom seulement collaboratif et non relié au réseau** (allée de la Cité-Grand-Saigne) : le routeur
  en couches le contourne par la rue voisine sans le dire (même longueur de ligne d'un essai à l'autre). Prendre ses
  sommets (`("pts", …)`) et une droite jusqu'au carrefour suivant.
- **Une source d'archives (témoignage, liste de rues, plan colorié d'après un recensement)** : `pose_coupe.py` n'accepte
  que `texte`, `iris`, `main`, `banc`. Écrire en `main`, note commençant par « ARCHIVES » avec l'auteur et la date de la
  réponse (Mâcon, Grenoble, 30 novembre 2026).
- **Un canal de 1984 n'est pas forcément celui que la BD TOPO nomme ainsi** (Saint-Omer, 1er décembre 2026 : le « canal
  de Neuffossé » de la BD TOPO est la dérivation à grand gabarit, à l'est ; le décret 84-1236 parlait de l'ancien bief,
  « l'Aa » dans la BD TOPO). Les populations légales 2011 par fraction tranchent d'un coup : 0,9 % des logements contre
  19,6 % de la population d'un côté, 16,8 % de l'autre.
- **Les noms révolutionnaires d'un arrêté de l'an X** (rue de la Vertu, de la Constitution) : chercher le dictionnaire des
  rues de la ville dans les mémoires de la société savante locale, par la recherche plein texte d'archive.org
  (`be-api.us.archive.org/fts/v1/search?q="rue du Cabillau"`) ; ces dictionnaires ont une table des noms de rues
  révolutionnaires. Le feuillet d'une page de Rondonneau se trouve par `fulltext/inside.php` sur le serveur de l'item
  (`archive.org/metadata/<id>` donne `server` et `dir`) ; la règle « page + 58 » ne vaut pas partout dans le tome 8
  (Saint-Omer : p. 516 = n574).
- **Un décret de 1973 qui ne coupe qu'un des anciens cantons** (Sens-Nord en Nord-Est / Sud-Est, Auxerre-Ouest en Nord-Ouest /
  Sud-Ouest, 1er décembre 2026) : la ligne de 1973 commence sur l'ancienne limite, qu'aucun texte de 1973 ne décrit. Chercher
  l'arrêté qui a créé les deux cantons (Wikipédia « Liste des cantons de … » le date : 29 thermidor an XI pour l'Yonne) avant
  de tracer ; sans lui, tracer la ligne de 1973 et ne pas l'écrire.
- **Les populations légales par fraction peuvent contredire le texte de plusieurs milliers d'habitants** (Nancy 1973 : Est
  16 065 par la lettre contre 27 787 à l'INSEE ; l'écart tient en cinq IRIS entiers du même bord). Quand deux cantons collent
  et deux s'écartent ainsi, relire le texte des deux côtés ; s'il est clair, écrire la lettre et noter les IRIS en jeu.
- **Gallica bloque aussi le navigateur intégré** (« Vérification de sécurité en cours », HTTP 403) : ne pas insister, donner
  le lien à Adrien.
- **Une commune associée de 1973 à 2008 qui sort d'un côté de l'ancienne ligne** (Sens : Rosoy, au Nord, n'est touchée que
  par la pointe Sud de l'ancienne commune) : la tracer à part sur l'ancienne limite communale de la base (atome de la commune
  avant l'association), datée de l'association à la séparation, et lui poser sa propre ancre (plusieurs ancres par fraction
  sont permises ; ancres datées si la fraction change en 1973). Quand plusieurs régimes demandent des `--de/--a` et des ancres
  différents, ne pas enchaîner les `--ecrire` (chaque écriture datée remplace les ancres non datées de la même fraction) :
  éprouver chaque régime à blanc, écrire les lignes et ancres dans les deux CSV par `csv.writer`, et jouer la recette une fois.
- **« Les divisions » d'une ville en l'an XI renvoient aux justices de paix de 1790** (Auxerre : divisions de la Rivière et
  des Fontaines) : leur ressort, rue par rue, est dans les délibérations municipales publiées par la société savante locale
  (Bulletin de la Société des sciences de l'Yonne, t. 45, p. 531, plein texte archive.org). Les anciens noms de rues se
  retrouvent dans Wikipédia (articles d'églises, de couvents : « rue des Jacobins, actuelle rue Paul-Bert »).
- **Quand un décret postérieur « modifie les limites » sans texte connu**, éprouver chaque lecture par les décrets suivants
  (une rue citée doit séparer deux parties d'un même canton) et par les populations de TOUTES les fractions (IRIS 2012
  répartis sur les logements BD TOPO, `ST_Polygonize` des lignes accrochées au bord par `ST_Snap`). Auxerre : la lettre de
  l'an XI donnait Auxerre-Nord à 3 783 habitants pour 1 762 ; l'inverse, cinq fractions à 4 % près. Écrire la lecture qui
  tient, note « TEXTE, COTE DEDUIT », et le dire.
- **Une avenue du décret qui s'arrête avant le bord** (Auxerre 1991 : l'avenue de Lattre-de-Tassigny finit à 1,3 km de la
  limite) : la prolonger par la même route (même numéro, D965, route de Toucy) ; la population du Sud et du Sud-Ouest le
  confirme, et sans prolongement la ligne ne ferme pas.
- **Une rivière à île dont le texte ne dit rien** (Melun an X, 4 décembre 2026 : « la Seine sert de délimitation ») :
  la BD TOPO classe les deux bras (`type_de_bras` Principal / Secondaire) ; demander à Adrien à quel canton va l'île,
  puis fusionner les tronçons du bras choisi en SQL. Un plan d'archives intitulé « limites des cantons » du service de
  la voirie (Numel, Melun) découpe en secteurs de cantonniers, pas en cantons électoraux. Et une ancre posée pour un
  régime plus récent peut tomber de l'autre côté de l'ancienne ligne (le point Sud de 1976 est au nord de la Seine) :
  reposer des points pour chaque régime avec `--ancres-datees`.
- **« La grande route » d'un arrêté de l'an X est l'ancienne route royale, devenue RN puis départementale**
  (Orange, 4 décembre 2026 : la RN 7 déclassée est la D907, `cpx_numero`) : elle porte la ligne jusqu'au
  bord, même quand elle entre par une commune de l'autre canton (Piolenc, 2,4 km de contact) ou d'un
  troisième (Courthézon). Le texte fait foi ; chiffrer les contacts. Deux noms de rues disparus de suite
  (Poulasserie, Pillerie) se comblent par le plus court chemin entre les voies retrouvées autour (moins de
  100 m chacun) ; un nom que d'autres villes portent (rue de la Poulasserie d'Avignon) fausse la recherche
  plein texte d'archive.org.
- **Un fleuve large devant les quais** (Bordeaux 1973, 4 décembre 2026 : la Garonne, 200 à 570 m du bout
  des rues à l'axe) : prolonger explicitement chaque ligne du bout de la rue au point le plus proche de
  l'axe déjà posé (`ST_AddPoint(l, ST_ClosestPoint(axe, ST_StartPoint(l)), 0)`) plutôt que de laisser
  `98` raccorder, et le chiffrer dans la note. Une ville décrite canton par canton dont un régime ancien
  a les mêmes rues (V / VI de 1973 = I-J de Gaudillère, la Garonne) : reprendre la géométrie sous un
  `coupe_id` du nouveau régime. Une rue du décret disparue entre deux voies retrouvées, dans leur
  alignement exact (« rue d'Ornano » = cours Maréchal-Juin) : le plus court chemin la reprend seul ;
  le dire.
- **Un décret de 1973 qui ne décrit qu'une ligne en ville dans une commune de 86 km²** (Moissac,
  4 décembre 2026 : trois boulevards de la voie ferrée au Tarn, le point triple I / II à 9 km) :
  tracer la ligne urbaine, puis chiffrer chaque prolongement possible (nord, sud du Tarn) en
  population (IRIS 2012 répartis sur les logements BD TOPO) contre les populations légales par
  fraction, et DEMANDER. Les IRIS de Moissac ne suivent pas les boulevards. Adrien a choisi la
  variante la plus proche de la population légale (D : 47 % contre 46,3 %), même si I touche alors
  une commune de II sur 5 km (un choix pour Moissac, pas une règle : redemander ailleurs).
  Une rivière qui devient limite communale en aval ou en amont : couper la ligne là où elle touche
  le bord (2,5 km de Tarn longeaient la limite à Moissac), sinon elle double le bord.
  **Castelsarrasin** (même décret, 7 décembre 2026) : les cinq voies sont la traversée de l'ancienne
  RN 113 (« avenue de Moissac » = avenue du Maréchal-Leclerc puis route de Moissac ; boulevards du
  4-Septembre et de la République = le NORD et l'EST du tour du centre ancien, pas la D813 actuelle
  qui en prend le sud et l'ouest). Le côté du canton sans commune rurale se déduit de l'autre : II
  doit toucher ses communes rurales (Les Barthes). Écrit sans attendre, variante la plus proche de
  la population (II 51,3 % contre 52,5 %), la question posée dans le compte rendu. Une rue du texte
  qui finit en cul-de-sac (rue de l'Usine, arrêtée au canal) laisse un bout pendant que `98`
  raccorde : un troisième morceau de 10 ha ; la sortir de la ligne et le dire.
- **`carte_num.py` (decoupes/51108_chalons-en-champagne) rétrécit la carte quand une étiquette tombe hors du cadre**
  (`tight_layout`) : la version de `decoupes/82112_moissac/` passe `clip_on=True` aux textes, fixe l'aspect
  avant les limites et dessine en noir les couches SQL étiquetées `LIGNE`.
- **Une requête sur `coupe_ville_ancre` pendant que `98` tourne sous `appliquer`** attend le verrou
  (onze minutes, 4 décembre 2026) : regarder `pg_stat_activity` avant, et `pg_cancel_backend` sa propre
  requête bloquée.
- **Une voie ferrée désaffectée du texte** (Lens, 4 décembre 2026 : « la voie ferrée des Houillères »,
  absente de la BD TOPO) : la relever point par point sur l'orthophoto IGN historique
  (WMS `https://data.geopf.fr/wms-r/wms`, couche `ORTHOIMAGERY.ORTHOPHOTOS.1950-1965`). Demander une
  PETITE emprise (1 km) en 2 000 px pour avoir 0,5 m/px : à 2 m/px, une première saisie était
  30 m à côté des rails, sur une allée d'arbres parallèle. Prendre le milieu du faisceau et dire
  l'incertitude (10 à 25 m). Script de grille : `cartes/sorties/decoupes/62498_lens/gridz.py`.
- **Les populations légales par fraction tranchent une bande que le texte et les IRIS se
  disputent** : le PDF INSEE `dep<NN>.pdf` (2011, lien `insee.fr/fr/statistiques/fichier/2119747/`)
  donne la population de chaque fraction ; les IRIS 2012 (`decoupes/26281_romans-sur-isere/insee/infra-population-2012.zip`,
  converti par `soffice --convert-to csv`) se somment par groupe de noms. Comparer à proportion
  (les totaux diffèrent d'un an) : à Lens, 1 400 habitants de trop dans le groupe Nord-Ouest = la
  bande entre la plate-forme et la route de Béthune, que le texte met au Nord-Est.
- **`ST_LineMerge(ST_Collect(geom))` sur un tronçon `MultiLineString` rend une
  `GeometryCollection`** et `ST_LineLocatePoint` refuse : `ST_LineMerge(ST_Multi(ST_Union(...)))`.
- **Une fraction absente sur une partie du régime** (Lens-Nord-Ouest, 1968-1992) : poser les lignes
  sur tout le régime avec les ancres datées ; `pose_coupe.py` reste CONFORME (3 morceaux pour 2
  fractions), le morceau sans fraction n'est pas tiré ; le dire dans la note et dans
  `a_inscrire_en_base.md`.
- **Une liste de voies par canton (archives) et la loi peuvent diverger d'une rue** (Grenoble 1891, 7 décembre
  2026) : la liste des Archives municipales (état vers 1896-1900) mettait la rue Hoche au Sud et faisait passer la
  limite par la rue d'Échirolles ; la loi du 14 avril 1891 dit « l'axe du boulevard Gambetta et du chemin
  d'Échirolles ». La loi fait foi (2,81 ha). Une ligne tracée sur une liste se réécrit dès que la loi est lue :
  mesurer d'abord, voie par voie, la longueur de la ligne à moins de 5 m de chaque rue du texte
  (`ST_Intersection(ligne, ST_Buffer(voie, 5))`) ; ce qui colle se garde tel quel, seule la note change.
- **Un décret qui ne divise qu'un canton donne la limite d'avant pour l'autre** (Arras, 13 décembre
  2026) : « le canton d'Arras-Sud est divisé en deux » (82-35) laisse le Nord intact, donc la limite
  Nord de 1981 est la réunion de ses limites de 1982 avec les deux nouveaux cantons. L'arrêté de
  l'an X, qui cite la même rue des Jongleurs, a permis de la faire remonter à 1801 (concordances
  dites dans la note). Contrôle par les contacts : un morceau peut toucher des communes rurales de
  l'autre canton quand le texte le veut ainsi (le Sud urbain d'Arras touche Dainville, du Nord).
- **Une voie de 1973 disparue sous une voie rapide** (Chambéry : « avenue du Bourget-du-Lac », nom qui
  ne survit que sur la N201) : regarder l'orthophoto 1965-1980 du WMS de la Géoplateforme
  (`https://data.geopf.fr/wms-r/wms`, couche `ORTHOIMAGERY.ORTHOPHOTOS.1965-1980`, PNG en EPSG:2154 ;
  aussi `.1950-1965`, `GEOGRAPHICALGRIDSYSTEMS.ETATMAJOR40`, `…SCAN50.1950`) pour trouver la route
  d'alors, et lire le décret suivant (1985), qui redit souvent la même limite avec les noms nouveaux.
- **Attendre la fin du `98` d'une autre session** : `pgrep -f 98_coupe_ville` dans une boucle se trouve
  lui-même (la chaîne est dans sa propre ligne de commande) et ne finit jamais. Regarder plutôt
  `pg_stat_activity` (`wait_event_type = 'Lock'` sur ses propres requêtes) ou `pgrep -f "psql.*98_coupe"`
  hors de la boucle. Un essai à blanc lancé pendant ce `98` attend son verrou (un quart d'heure).
- **Une passe datée retire les ancres NON datées des mêmes fractions** (Aix, 13 décembre 2026) : une ancre
  sans date vaut toujours, donc elle « chevauche » toute passe `--ancres-datees`. Poser 1801-1982 a retiré
  les ancres de 1982-2013 de `320#1301` et `#1302`. Écrire avec `--sans-rejouer`, remettre ces ancres
  datées (régime suivant) dans `coupes_ville_ancres.csv` (CRLF), puis jouer `98`.
- **Un tronçon sans nom BAN** (Toulon : avenue d'Estienne-d'Orves, avenue Alphonse-Juin, rond-point Bon-Rencontre,
  nommés seulement dans `nom_collaboratif_gauche`) : `trace_mixte` ne les trouve pas (il ne lit que
  `nom_voie_ban*`). Copier la voirie dans le dossier de la ville, y ajouter ces tronçons comme voies nommées,
  et mettre `VOIRIE = "<dossier>/voirie/"` en tête du script de tracé (13 décembre 2026).
- **Un canton que le décret ne décrit pas** (Toulon 1973 : « le deuxième canton prend le nom de Toulon-V ») :
  ses limites sont celles des autres, et ce qu'aucun texte ne prend lui revient (l'Arsenal, « au Sud » des I
  et II, va au V). L'enceinte d'un repère comme l'Arsenal est dans `zone_d_activite_ou_d_interet` ; le dire
  dans la note : c'est l'enceinte d'aujourd'hui.
- **Vérifier le code INSEE d'une voisine par son nom** (`noms_geofla`) avant de conclure qu'elle ne touche pas
  la ville : Toulon, Évenos cherchée sous 83054 (La Farlède) au lieu de 83053 ; la ligne II/III est d'abord
  partie vers Ollioules. Et une « ligne idéale » sans direction se choisit par la population (Toulon :
  rotation de 0 à 40°, 30° rend au IV sa population légale à 80 habitants près).
- **`--ecrire` sans `--ancres-datees` remplace TOUTES les ancres des mêmes atomes**, datées comprises (Poitiers,
  15 décembre 2026 : `27358#8621` et `#8622` avaient des ancres 1862-1973 ; une passe 1982-2013 non datée les aurait
  effacées). Avant d'écrire, `grep '<atome>#' cartes/coupes_ville_ancres.csv` : s'il y a des ancres datées, passer
  `--ancres-datees`. Inversement, quand les ancres non datées d'un autre régime tombent déjà dans le bon morceau
  (Belfort 1967 : les points de 1982 conviennent), ne PAS dater la passe, qui les retirerait.
- **Le routeur de Marseille vaut pour toute ville** (Poitiers, 15 décembre 2026) : copier
  `decoupes/13055_marseille/cantons/route.py` et `prep.py` dans le dossier de la ville, remplacer `13055` par l'INSEE et
  le chemin `ICI`, lancer `prep.py` (voirie compactée en `voirie.pkl`). Python : `~/miniforge3/envs/histgis/bin/python`
  (shapely 2.1, psycopg2). `trace_mixte` s'était égaré sur six des onze limites de Poitiers. Le routeur a tout tracé
  en un passage, conforme au premier essai. Les tronçons
  sans nom BAN se prennent par `("tron", "PAS DES 4 ROUES")` : chercher les noms des tronçons quand `cherche()` ne
  trouve rien (« rue de Marburg » = `R DE MARBOURG`).
- **Une ligne de l'ancien régime coupée par un repère du nouveau** (Belfort 1967 : la voie ferrée de 1982 n'est
  pas limite entre la rue Michelet et la rue Marchal en 1967) : la couper en deux lignes au sommet exact où l'autre
  ligne la rejoint, sinon un morceau sans ancre reste isolé (premier essai à cinq morceaux).
- **L'an X de Rondonneau redonne souvent le texte de Gaudillère** (Vienne, 16 décembre 2026 : l'arrêté du
  9 brumaire an X récite la limite de la ligne `38544-1`, posée seulement depuis 1815). Avant de tracer une ville
  partielle dont le trou commence en 1801, `grep -n "<Ville>" cartes/sorties/decoupes/38185_grenoble/rondonneau_t8_djvu.txt`
  et comparer au texte déjà posé : si c'est le même, étendre la ligne à la date de l'arrêté plutôt que d'en tracer une
  autre. Le partage de Laval (la Mayenne) et le cœur de Poitiers se sont trouvés de la même façon.
- **Les noms des parties de l'an X peuvent contredire les points cardinaux** (Montauban, arrêté du 13 brumaire an X :
  la section « Est » est le côté droit de la grande route de Paris, c'est-à-dire l'OUEST de la ville, avec
  Lamothe-Capdeville et Villemade). Attribuer par les communes rurales que l'arrêté nomme, jamais par le nom.
- **Un repère de l'an X disparu** (Montauban : « le coin de la maison Fraineau », la « rue des Cordeliers ») bloque
  le tracé : chercher la topographie historique de la ville sur archive.org (Prarond pour Abbeville a donné « rue des
  Wets = rue des Saintes-Maries » et « Marché au blé = place Saint-Georges »), sinon le laisser en question.
- **Un texte de l'an X qui ne décrit que la ville** (Abbeville : de la chaussée Saint-Gilles à la Somme) : prolonger
  aux points triples comme à Laon, mais l'écrire HYPOTHÈSE dans la note et poser la question. Contrôle décisif : les
  contacts de chaque morceau avec les communes rurales de son canton.
- **Le routeur de Poitiers ne connaît pas `geom(("tron", …))`** : prendre la voie (`("voie", "Faubourg du Pont
  Neuf")`) ou un point.
- **Les communes réunies avant 1870 ont leur contour dans ANR-COMMUNES, même sans atome en base** (Laval,
  16 décembre 2026 : Notre-Dame-d'Avesnières et Grenoux, réunies en 1863). `ogrinfo -sql "select … from
  geometries_only_processed where Poly_ID like '%<suffixe du Poly_ID de la ville>'"` sur
  `sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg` donne les anciennes communes avec `StartDt`/`EndDt`.
  Une loi qui « redéfinit » la limite après une réunion (Laval 1872) laisse supposer qu'entre les deux, les
  communes réunies gardaient le canton que l'arrêté de l'an X leur donnait : tracer cette période sur leurs anciens
  contours, en DÉDUCTION dans la note. `ST_Split` d'un polygone ANR par une ligne qui s'arrête à quelques mètres du
  bord ne coupe rien : prendre plutôt le morceau rendu par `carte_coupe_ville` à une date de l'ancien régime.
- **Lyon : les limites d'arrondissement IRIS valent limites de cantons** (16 décembre 2026, régime 1914-1964).
  Gaudillère le dit (p. 524 : « à partir de 1867, la même limite entre Ier et IIe arrondissements qu'entre 2e et
  3e cantons ») et la mesure le confirme voie par voie : la limite IIIe / VIIIe est le cours Albert-Thomas et
  l'avenue Rockefeller (1 772 et 2 046 m à moins de 15 m), la limite Ve / IXe suit la Chana, Montauban, la Sarra,
  le Bas-de-Loyasse. Construire les paires (`ST_Intersection(ST_Boundary(a), ST_Buffer(b, 0.5))` sur l'union des
  IRIS par `code_insee`), fusionner les rivières par `ST_LineMerge(ST_Union(ST_SnapToGrid(…, 1)))` après avoir jeté
  les bouts de moins de 5 m (des pointes d'1 m aux nœuds empêchent la fusion), et ne tracer que le reste. Dix lignes,
  conformes au premier essai. Tables `public.ly_*`, outils dans `cartes/sorties/decoupes/69123_lyon/`.
- **Le plan fixe le bout d'une « voie ferrée » sans repère** (Lyon 1914, E-F) : le plus court chemin depuis le
  cours Lafayette partait vers Villeurbanne, puis vers Saint-Fons ; le plan de Gaudillère met F sur le Rhône, en face
  du 1er canton : c'est la ligne de Perrache. Regarder le plan avant de choisir l'arrivée.
- **`pkill -f "<motif>"` tue aussi le shell qui le lance** quand le motif est dans sa propre ligne de commande
  (code 144) : arrêter un processus par son PID (`pgrep -f`, puis `kill`), et annuler sa requête restée dans
  `pg_stat_activity` (`pg_cancel_backend`).
- **Un « bord » en dernière étape du routeur de Marseille peut faire un aller-retour** (Lyon, rue Joliot-Curie :
  260 m dans une rue parallèle, puis retour à l'angle du contour). Couper la ligne au premier sommet à moins de 20 m
  de son bout, et relier au bout.
- **Lire la liste des fractions que `pose_coupe.py` imprime avant de déclarer une lacune** (Lyon 1854-1914, 17 décembre
  2026) : la part lyonnaise du canton de Villeurbanne existait en base (`20464#6933`, code de l'unité voisine), et
  avait été consignée comme absente ; trois passes ont dû être réécrites avec son ancre. Une fraction de la ville peut
  porter le code d'un canton dont le chef-lieu est une autre commune.
- **Des circonscriptions définies par les cantons d'une date valent à travers les redécoupages
  cantonaux suivants** (Lyon 1986-2012, 17 décembre 2026 ; `sql/206`) : la loi de 1986 nomme les cantons
  de 1964, que Lyon a gardés jusqu'en 1999-2000 ; les codes du COG de 1999 (6936, 6954, 6955) et la clé
  du ministère sont ceux du découpage de 2000 et ne disent rien de 1986. Reprendre TOUTES les lignes
  cantonales du régime sous des `coupe_id` de circo (une ancre par morceau, même fraction pour les
  cantons d'une même circonscription) et n'ajouter que les partages. Un partage qui touche une ligne
  cantonale en un point (rue Maryse-Bastié sur l'avenue Santy, à 8 m du coin de la limite 12e / 13e) se
  coupe en deux lignes qui partent du MÊME sommet de la ligne cantonale ; sinon un tronçon double.
  Une photo de page tournée de 90° se redresse par `convert <photo> -crop … -rotate -90 -resize 250%`
  avant de lire la note : la première lecture avait « M.-Basilé ».
- **Un même WKT, un `coupe_id` par régime** (Lyon, huit régimes) : un script de passes avec une fonction
  `passe <régime> <de> <a> <date-test> <morceaux> <vides> "<fichier:id …>" <ancres…>`, et deux variables (`SEUL`,
  une passe ; `DTX`, une autre date d'essai) permet d'éprouver tout à blanc d'un trait, puis d'écrire tout, puis de
  réécrire un régime seul. Éprouver aussi une date après un changement de contour (Lyon 1973 : 4 551 → 4 790 ha).
  Des notes générées (un corps par ligne, une tête et une DATE par régime) restent cohérentes d'une passe à l'autre.

### Lot de décembre 2026 (42 villes, 22 décembre)

- **`pose_coupe.py` lit les lignes déjà posées dans la TABLE, pas dans le CSV.** Une ligne redatée dans le CSV n'est vue
  qu'après un `98` : pour un régime qui garde d'anciennes lignes, les reposer toutes sous un identifiant du nouveau.
- **Dater les ancres non datées AVANT une passe `--ancres-datees`** sur la même fraction : elle les efface sinon.
- **Un même code de fraction peut désigner deux quartiers selon l'époque** (Metz-1 et Metz-2) : vérifier l'ancre par la
  géométrie et les communes rurales, pas par le numéro.
- **Le décret renvoie à un plan non publié** : la population par canton du recensement de 1968 (tableau III, une ligne
  par partie de ville) départage les limites possibles ; les populations légales de 2011 font de même après 1985.
- **Les décrets de 2014 récitent parfois une vieille limite jamais publiée** (Abbeville 1963) : lire la page Wikipédia du
  canton de 2015, puis contrôler par la population de 2011.
- **Les archives départementales indexent les recensements par rue et par canton** (Strasbourg 1836-1866, rues limites en
  rouge) : chercher « index des rues », « listes nominatives », « canton Nord intra-muros » avant toute hypothèse. Les
  notices de FranceArchives décrivent aussi des limites de canton (Annecy 1860).
- **L'arrêté préfectoral des bureaux de vote donne la limite rue par rue** quand la ville est partagée entre deux
  circonscriptions selon ses cantons (Carpentras 2022, art. 3) : apparier la liste des rues à la BAN et compter les
  longueurs du mauvais côté. Le plan des bureaux d'avant 2015 porte souvent la limite (Lunéville 2014).
- **Une rivière à deux bras** : vérifier lequel la ligne suit (Lunéville, 17 ha).
- **Avant une annexion, la limite entre cantons est souvent celle des anciennes communes** (Le Havre / Ingouville). Si l'ANR
  ne l'a pas, la relever sur la carte d'état-major (WMS IGN `GEOGRAPHICALGRIDSYSTEMS.ETATMAJOR40`).
- **Un canton en îlot au milieu de la ville** (Lisieux) : c'est la ville d'avant une annexion, dont la couronne est restée au
  canton voisin.
- **Deux fractions en base ne prouvent pas deux cantons** (Wattrelos, Boulogne avant 1869, Oloron) : lire le texte d'abord.
- **Avant de rejouer `98`, regarder `pg_stat_activity` et `pgrep -af export_web`** : un export en cours mélangerait les
  anciennes et les nouvelles lignes dans ses fichiers.
- **Poser un canton manquant peut aussi ouvrir un trou de circonscription** (Reims, Metz, Perpignan, Rouen…) : la ville, laissée
  entière faute de fractions, se découpe alors, et les cantons sans circonscription de 1958 restent blancs. Essayer le SQL
  dans une transaction annulée (`BEGIN; \i …; carte_partition(…,'circo',…); ROLLBACK;`) avant de le proposer.
- **Éprouver chaque régime dans `99`, pas seulement dans `98`** (22 décembre 2026 : « conforme » dans `98`, Le Havre n'a jamais
  été découpé dans la carte servie). `BEGIN; CREATE TEMP TABLE z AS SELECT count(*) FROM partition_coupe_un_dep('<date>','<dep>');
  SELECT * FROM t99_bilan WHERE insee='<insee>'; ROLLBACK;` : `refus` doit être vide.
- **Un port fait se rejoindre deux cantons** (Le Havre, La Rochelle) : le contour servi compte les bassins et la passe, le contour ANR
  non. La limite doit traverser le bassin jusqu'à la mer (`76351-*-port`), avec une ancre pour chaque rive isolée sur l'ANR.
- **`--ancres-datees` efface les ancres NON DATÉES de la fraction, donc aussi pour les régimes suivants** (Montauban 1992,
  Villeurbanne 1985) : relire `git diff cartes/coupes_ville_ancres.csv | grep '^-'` et remettre, datées, celles des autres régimes.

