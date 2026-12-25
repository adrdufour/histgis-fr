# Journal de bord — contrôle et correction de la base 1870-1940

Récit chronologique, pour se souvenir non seulement de ce qui a été fait, mais
de ce qui a été essayé, raté, et pourquoi. Les trois documents se répartissent
ainsi :

- **`JOURNAL.md`** (ici) — l'histoire, dans l'ordre où elle s'est passée.
- **`ETAT.md`** — où en est la base aujourd'hui, et quoi faire ensuite.
- **`METHODE.md`** — la référence stable : sources, chaîne, limites.

À tenir en ajoutant une section datée en fin de fichier.

**Août à novembre 2026** (9 août → 29 novembre, 123 sections) : sortis le
16 décembre 2026 dans `docs/journal/JOURNAL_2026-08_2026-11.md`, tels quels.
Ce fichier reprend au 3 décembre 2026.

---

## 3 décembre 2026 — Roubaix, le « nouveau découpage 1994 »

Envoi des Archives de Roubaix (3 décembre, `transfer-01a23b3e.zip`), rangé dans
`sources/archives_municipales/roubaix/` (hors dépôt) : trois plans qui portent
les limites de cantons, et la fiche du catalogue.
- 6Fi21/2, plan général de 1886 : Est (lavis rose) et Ouest (lavis bleu).
  Tracé, voir plus bas.
- 6Fi66, plan Pachy (sans date), encadré « Délimitation des cantons » : Nord,
  Ouest, Est, par le boulevard de la République, la rue d'Alsace, la place de la
  Patrie, la rue de la Gare (pairs au Nord), la Grande-Place et la Grande-Rue
  (impairs), la rue Neuve et la rue de Lille. Confirme `59512-1` et `-2`
  (Gaudillère, 1892-1982).
- 6Fi82/15, « Nouveau découpage 1994 » (Observatoire urbain, fond Ravet-Anceau
  au 1/18 000) : Nord, Ouest, Centre, Est. Tracé.

Roubaix 1994-2013, quatre lignes, source `main`, ancres datées 1994-03-20 →
2013-01-01 (`cartes/sorties/decoupes/59512_roubaix/`). Trait épais extrait de l'image,
recalé par ICP (polynôme de degré 3) sur le contour communal et les lignes de
1892 (écart médian 8 m), puis suivi dans les tronçons BD TOPO (méthode ajoutée au
skill decoupe-ville). Nord / Ouest et Ouest / Centre : les lignes de 1892
reprises (C-D ; la partie ouest de A-B). Nord / Centre : Grand-Place,
Grande-Rue, puis la rue d'Avelghem (450 m) jusqu'au bout de la Grande-Rue sur
Wattrelos. Centre / Est : quai de Wattrelos (le canal est à l'Est), rue
Victor-Delannoy, rues Marie-Buisine et Jules-Guesde, rue de Lannoy, boulevard
de Reims, 420 m sans rue actuelle, rues du Chemin-Neuf, Louis-Braille,
Jules-Michelet, avenue Jean-Cocteau jusqu'à Hem. Au 1er janvier 2000 : Centre
485,7 ha, Nord 369,0, Est 288,9, Ouest 174,6 ; recette conforme. 1982-1994 reste
sans coupe : le plan dit « nouveau découpage », la limite du décret 82-128 était
autre et le dépôt n'en a pas le texte (`a_inscrire_en_base.md`, 24 bis).

Roubaix 1815-1892, une ligne (`59512-1815`, source `main`, ancres datées
1815-01-01 → 1892-01-01). Le plan de 1886 ne trace pas de trait : la limite est
le bord du lavis bleu. Plan recalé par similitude sur le canal de Roubaix (écart
médian 7 m), bord du lavis extrait (bleuité lissée), suivi dans la voirie. Au
sud, rue de Lille et rue Neuve jusqu'à la Grand-Place : la partie ouest de A-B
de 1892, reprise. Au nord, rue du Curé, avenue de la Fosse-aux-Chênes, rue de
Tourcoing (le lavis s'arrête au front ouest de la rue), puis par les rues
jusqu'à Tourcoing au-delà du canal (~50 m d'incertitude). Au 1er janvier 1880 :
Est 1 032,2 ha, Ouest 285,9 ha. Limite supposée la même de 1815 à 1886.
Nord (59) réexporté après les deux écritures : `/usr/bin/python3
cartes/export_web.py 59 --partition --role histgis_carte --jobs 6`, log
`build/export_59_2026-12-03.log`, code 0, aucune erreur (le python de miniforge
n'a pas `psycopg2`).

## 3 décembre 2026 — Avignon, deux cantons jusqu'en 1973

Réponse des Archives municipales d'Avignon : cinq PDF, déposés à la racine et
rangés dans `sources/archives_municipales/avignon/` (hors dépôt). 1K213 :
affiche de l'arrêté du préfet du 15 septembre 1934 divisant Avignon en 14
bureaux pour les cantonales d'octobre 1934, **Canton Sud** (1-7) et **Canton
Nord** (8-14), rue par rue avec les numéros pairs et impairs. 198W2 : lettre du
préfet du 15 septembre 1972 (« les deux cantons de l'agglomération
d'Avignon », Nord 43 700 et Sud 50 350 habitants) ; 4PER1 : délibération du
27 octobre 1972 sur le même projet ; 37W16 : arrêté des bureaux et article de
La Marseillaise pour 1973 (déjà couvert par le décret 73-772).

Conséquence : la création d'Avignon-Est et -Ouest au 27 avril 1933 (chronologie
p. 821) n'a pas eu d'effet. La base avait raison (Nord et Sud jusqu'en 1973) ;
c'est `84007-1` qui s'arrêtait à tort en 1933. Prolongée jusqu'au 23 septembre
1973. L'affiche reprend les rues de Gaudillère (1869) et tranche deux points :
l'avenue de Marseille est bien l'avenue Pierre-Sémard (route de Marseille depuis
la porte Limbert), et le Sud a « la route de Marseille, côté droit, jusqu'au pont
de Bonpas ». La ligne suit donc la D907 jusqu'au pont au lieu de descendre par le
chemin de la Signone (lecture de « l'ancien chemin de Noves », Noves étant de
l'autre côté du pont) : 305,5 ha du Nord au Sud sur 1801-1973. Au 1er janvier
1950 : Nord 3 952,3 ha, Sud 2 552,9 ha. Entrée 47 de `a_inscrire_en_base.md`
close.
Vaucluse (84) réexporté : `/usr/bin/python3 cartes/export_web.py 84 --partition
--role histgis_carte --jobs 6`, log `build/export_84_2026-12-03.log`, code 0,
aucune erreur.

## 4-5 décembre 2026 — Lens, trois cantons de 1964 à 2013

Réponse des Archives municipales de Lens (C. Lefevre) : extrait dactylographié du
décret 62-5 du 10 janvier 1962 (44W10), JO du 28 février 1991 avec le décret
91-217 (30W230) et trois photos du plan des bureaux de vote de 1991, rangés dans
`sources/archives_municipales/lens/` (hors dépôt). Le plan des futurs cantons de
1961 (jpg de 26,8 Mo) dépasse ce que l'outil Gmail télécharge : non récupéré.

Les deux décrets décrivent les limites par la « voie ferrée des Houillères de
Lens », désaffectée et absente de la BD TOPO. Elle est relevée sur l'orthophoto
IGN 1950-1965 : à 2 m/px la première saisie suivait une allée d'arbres parallèle,
à 30 m des rails ; à 0,5 m/px (petite emprise) les rails se lisent. Elle croise
la rue Bollaert à 82 m au sud de l'avenue Reumaux : point triple des trois
cantons dans les deux régimes.

- 1964-1992 (décret 62-5) : Nord-Ouest / Est par la route d'Arras, les rues
  Fauqueur, Maës et Bollaert ; Nord-Ouest / Nord-Est par la plate-forme depuis
  la limite de Loos ; Est / Nord-Est par la plate-forme, Grand-Condé, Freycinet,
  Pressensé, le rond-point des pompiers, Briquet, Van-Pelt et la « rue du Canal
  (nouvelle) », disparue (droite de 370 m jusqu'au point triple Loison /
  Sallaumines). Nord-Est 608,5 ha, Nord-Ouest 353,9 ha, Est 207,9 ha.
- 1992-2013 (décret 91-217) : le Nord-Est passe par la route de Béthune et la
  rue Léon-Blum, puis Bollaert, Reumaux, la plate-forme, la rue de Londres, la
  bretelle de la Grande Résidence, la rocade minière (A21) et la RN 17 (D917).
  Nord-Est 491,0 ha, Nord-Ouest 355,6 ha, Est 323,7 ha.

Les IRIS s'écartent du texte à trois endroits (route de Béthune au lieu de la
plate-forme, environ 35 ha ; voie SNCF au lieu de Fauqueur au sud, environ 56 ha ;
rue de Londres jusqu'à Vendin au lieu de la rocade, environ 47 ha). Les
populations légales 2011 par fraction (Est 10 724, Nord-Est 12 896, Nord-Ouest
10 570) contre les IRIS 2012 par groupe (10 351, 10 841, 11 471) donnent raison au
texte sur la bande de la route de Béthune.

La base n'a pas la fraction Lens-Nord-Ouest de 1968 à 1992 (entrée 274 de
`a_inscrire_en_base.md`) : le morceau n'est pas tiré sur ces années.
Fichiers : `cartes/sorties/decoupes/62498_lens/` (lignes, notes, `lignes.sql`).
Pas-de-Calais (62) réexporté : `/usr/bin/python3 cartes/export_web.py 62
--partition --role histgis_carte --jobs 6`, log `build/export_62_2026-12-05.log`,
code 0, aucune erreur ; tableau des villes régénéré (326 villes, 249 faites).

## 6 décembre 2026 — villes à faire, recensement de 1962, téléchargements reçus

Les « 17 villes dont le texte est sur Gallica » de `RESTE_A_FAIRE.md` § 2
étaient les arrêtés de l'an X : ils sont déjà dans l'OCR de Rondonneau t. 8
(`cartes/sorties/decoupes/38185_grenoble/rondonneau_t8_djvu.txt`). Sur les 26 villes
« à faire » du tableau (15 hors Paris), dix se tracent sans rien télécharger :
Toul, Avesnes-sur-Helpe, Bailleul, Hazebrouck, Le Quesnoy, Riom,
Saint-Maixent, Carpentras, Dourdan (an X) et Castelsarrasin (décret 73-676 du
13 juillet 1973, `jorf_txt/JORF_19730717_164`). Abbeville 1963 et Lyon-XII /
XIII 1964 ne sont délimités que par un plan annexé non publié. Bilan et liens
reportés au § 2 de `RESTE_A_FAIRE.md`.

Recensement de 1962 : Adrien a relevé 50 arks de fascicules sur Gallica,
rangés dans `cog1962/arks_1962.txt` (département de chaque fascicule à lire
dans le PDF, comme pour 1968 ; 50 pour 90 départements).

Téléchargements déposés par Adrien dans `sources/` (hors dépôt) : JO du
21 janvier 1955 (Nice, six cantons), du 19 avril 1969 (Rillieux, Genay,
Montanay), du 30 décembre 1967 et du 22 février 1968 (loi 67-1205, décret
68-168) ; Bulletin des lois `bpt6k2147845` (Grenoble 1891), `bpt6k6534795c`
(Lunéville 1825), `bpt6k2148867` (Bayonne 1895) ; JO `bpt6k6361179m` (Nice
1919). Non lus à cette date. Manquent encore : JO du 22 août 1960 (Nord),
loi de juillet 1910 (Maubeuge), actes lyonnais de 1843 à 1914, décret du
12 août 1964 (Lyon V/VI), et les PDF de 1962.

## 6 décembre 2026 (soir) — lecture des téléchargements

Les huit PDF déposés par Adrien dans `sources/` sont lus. Textes recopiés à
côté des découpages (hors dépôt) ; constats dans `cartes/a_inscrire_en_base.md`.

- **Rillieux, décret du 12 avril 1969** (JO du 19 avril, p. 3861) : Genay et
  Montanay à Neuville-sur-Saône ; création d'un canton (Crépieux-la-Pape,
  Rillieux, Sathonay-Camp, Sathonay-Village), chef-lieu Rillieux. La base pose
  ce canton (6939) dès le 1967-12-31 pour Rillieux et les deux Sathonay : à
  reculer au 1969-04-20 (`a_inscrire` n° 275, non inscrit). Les JO du
  30 décembre 1967 et du 22 février 1968 étaient déjà dans `jorf_txt` (lus le
  29 novembre).
- **Nice, loi du 7 février 1919** (JO du 9 février, lu sur l'image) : identique
  au texte de Wikipédia ; les lignes 1919-1941 déjà tracées peuvent être écrites.
- **Nice, décret du 19 janvier 1955** (JO du 21 janvier, p. 807) : les six
  cantons par rues et numéros, canton 6 compris ; il faut six unités de 1955 à
  1973 dans la base (elle en a quatre).
- **Grenoble, loi du 14 avril 1891** (Bulletin des lois n° 1400, p. 541,
  collationnée sur l'image) : Sud / Nord par l'axe du boulevard Gambetta et du
  chemin d'Échirolles, Nord / Est par une ligne de rues jusqu'au boulevard des
  Alpes et à la route d'Eybens ; le Nord touche la limite sud de la commune.
  Les lignes du 30 novembre (liste des voies des archives) sont à confronter :
  `38185-1891-ns` fait un détour par la rue Hoche.
- **Lunéville, ordonnance du 28 décembre 1825**, art. 4 : limite Nord /
  Sud-Est par la Vezouze, le canal du château, la grande rue, les rues
  Renaudon et de l'Orangerie, le chemin des Fours et la route de Blâmont.
  L'an X (Rondonneau) décrit une autre ligne en noms révolutionnaires.
- **Bayonne, loi du 25 avril 1895** : Biarritz détachée du canton Nord-Ouest,
  sans effet dans la ville. L'an X des Basses-Pyrénées n'est pas dans
  Rondonneau t. 8 ; la source de la coupe de Bayonne reste à trouver
  (réunion de Saint-Esprit en 1857).

## 6 décembre 2026 — Onet-le-Château, Sébrazac, Salles-Curan : le sol des communes sans atome

Signalé par Adrien : Onet-le-Château et Sébrazac ne s'affichent pas, Salles-Curan
est faux en 1815. Trois défauts distincts, dont un général.

**1. Le sol des communes réunies avant 1870 (`84`, général).** La trame est celle
de 1870 : une commune réunie avant n'a pas d'atome. ANR la dessine, personne ne
la réclame, son sol est un trou du treillis, et le comblement (§ e) le donnait
d'un bloc au voisin de plus long bord. En 1815, Salles-Curan recevait ainsi
294 km² de vingt-six communes du Lévézou et du Ségala (360 km² au lieu de 66) ;
les sept communes réunies à Onet-le-Château en 1837 (Saint-Mayme, Le
Causse-d'Is, Limoux, Vabre, Cabaniols, Floirac, Puech-Baurès, 24,7 km²)
allaient au muet Sébazac, donc en blanc. Nouveau § (d bis) de
`partition_un_dep`, la **succession** : une face que personne ne réclame va à
l'atome dont un témoin la couvre — la variante ANR écartée par `82` et valide à
la date (`170`, témoin contemporain), sinon le premier polygone ANR postérieur
(celui qui a reçu le sol à la réunion) ; un atome vivant avant un atome
rattaché avant sa naissance ANR, un non-muet avant un muet. Ce qu'aucun témoin
ne couvre reste au comblement, qui ne donne plus à un muet quand un autre
voisin existe.

Deux trappes trouvées en chemin. *Les trous ouverts* : un trou qui touche le
bord du treillis n'est pas une face (`ST_Polygonize` ne ferme que ce qui est
fermé) ; La Couvertoirade (Larzac, 63 km², au bord de l'Hérault) était blanche
en 1815, invisible au comblement comme à toute recette sur les faces. Ce que
les témoins couvrent hors du treillis y entre désormais. *Les variantes* :
La Couvertoirade (1834), Castelnau-Pégayrols (1834) et Saint-Salvadou (1842)
ne sont pas des réunions mais des filles, que la variante écartée de leur mère
contient (Sauclières 0A, Montjaux 0B, Vabre-Tizac 0A) : leur sol va à la mère
(règle du 16 novembre). `170` charge les 57 variantes écartées dont l'`id_com`
est un atome (`anr_variante_geom`, par `ogr2ogr`, moins d'une seconde). Les
découpes se font sur une grille de 1 cm : sans elle, GEOS lève une
TopologyException sur l'Aveyron dès 1815.

Mesure nationale (`sql/diag/diag_succession.sql`, 96 départements, 1815 et
1850, 5 min 30 en 6 processus) : **9 129 km² rendus par succession en 1815,
1 015 en 1850**, partout ; l'Aveyron en tête (1 745 km²), puis la
Seine-Inférieure (578), le Gers (573), l'Orne (297), le Lot-et-Garonne (290).
Restent au comblement 15 km² sans successeur (liserés) et 295 km² dont le
successeur n'est pas rattaché : des fractions rendues à leur propre commune
(Arles, Avignon…) et Flipou (signalé à ANR).

**2. Les muets d'avant 1870 (`168`, Aveyron seulement).** Sébrazac a deux
atomes : 39194 (Vérières, Estaing 1870-1882, sans polygone ANR) et 35797
(dès 1882). `107` ne remonte que les atomes vivants en 1870 dont il connaît la
naissance : personne ne portait la commune de 1815 à 1869. Sébazac (10075)
n'était rattaché qu'après la réunion de 1820, Concourès seule portant la
commune avant. 35797 reçoit Estaing et la chaîne de circonscriptions de 10458
de 1815 à 1870 ; 10075, ce que porte Concourès de 1815 à 1820. Mesuré sur toute
la France : hors cas voulus (Montbéliard avant 1820, arrondissement de Briey
mosellan, est lyonnais avant 1852, Savoie et Nice) et déjà listés (L'Aubépin,
La Salvetat-Belmontet, Roches-Prémarie-Andillé), ce sont les deux seuls.

**3. Les successeurs nés tard (`169`).** Druelle « naît » chez ANR en 1837 de la
réunion d'Ampiac, d'Is-Bonnecombe et de leurs voisines, aucune avec un atome :
`107` la posait de 1837 seulement, et son sol (35,6 km²) allait à Onet. Même
chose pour Combrimont (Vosges, ex-Bonnipaire, 1848). Les deux reçoivent leur
canton de naissance et les circonscriptions d'un témoin du canton dès 1815, et
la succession les dessine sur le sol de leurs prédécesseurs.

Aveyron au 1er décembre 1815 après coup : Onet-le-Château 40,2 km² (ANR 1837 :
40,2), Druelle 35,6, Salles-Curan 100,5 (66 propres, Les Canabières et une part
de Curan réunies en 1834), Sauclières 101,5, Sébrazac 25,2, Sébazac 17,6 ;
emprise 8 748 km², aucune superposition. La partition de l'Aveyron en 1815
prend 22 s.
Aveyron (12) réexporté : `/usr/bin/python3 cartes/export_web.py 12 --partition
--role histgis_carte --jobs 6`, log `build/export_12_2026-12-06.log`, code 0,
aucune erreur, 2 547 s. Deux faux départs : la première passe a échoué sur
« permission denied for table anr_variante_geom » (le droit de `histgis_carte`
est désormais donné par `170`) ; la deuxième a attendu 30 min un verrou de
`coupe_ville_ancre` tenu par un `98` joué en `-1` pour Nice. Les 95 autres
départements restent à réexporter (`RESTE_A_FAIRE.md` § 0 bis).

## 7 décembre 2026 — Nice 1919-1941 écrit ; Grenoble 1891 confronté à la loi

- **Nice** : les cinq lignes du régime de 1919 (`06088-1919-*`, tracées en
  octobre sur la transcription de Wikipédia) sont écrites, notes citant le JO
  du 9 février 1919 lu le 6 décembre. Conforme au 1930-01-01 : Nice-1 56,7 ha,
  Nice-2 869,4, Nice-3 1 160,0, Nice-4 5 293,5. Le décret de 1955 appuie la
  lecture du chemin de grande communication n° 14 (avenue du Ray, avenue de
  Gairaut). Log : `cartes/sorties/decoupes/06088_nice/ecriture_1919.log`.
- **Grenoble** : la ligne Nord / Est du 30 novembre suit la loi du 14 avril
  1891 rue par rue (Barnave, Sainte-Claire = Pierre-Duclot, Pertusière =
  Alphand, rue du Lycée = bout de la rue Raoul-Blanchard, Général-Marchand,
  Constitution = Verdun, Haxo, boulevard des Alpes = Jean-Pain, route d'Eybens
  = avenue Jean-Perrot) : géométrie gardée, note réécrite. La ligne Nord / Sud
  passait par les rues Hoche et Henri-Ding ; elle suit maintenant l'axe du
  boulevard Gambetta jusqu'à la place Gustave-Rivet, puis la rue de Stalingrad
  (2,81 ha du Sud au Nord). Sud 971,1 ha, Nord 459,4, Est 410,4. Les deux
  lignes passent en source `texte`. Reste ouvert : la loi nomme Échirolles
  parmi les voisines de l'Est, que l'avenue Jean-Perrot n'atteint pas (plan
  annexé à voir). Anciennes notes et WKT gardés (`*_30nov.txt`, `NS_s.wkt`) ;
  image `cartes/sorties/decoupes/38185_grenoble/avant1973/ns_loi1891_gambetta.png`.
- Tableau des villes régénéré (326 villes, 249 faites, 51 partielles). Alpes-Maritimes
  (06) et Isère (38) réexportés : `/usr/bin/python3 cartes/export_web.py 06 38
  --partition --role histgis_carte --jobs 6`, log `build/export_06_38_2026-12-07.log`,
  code 0, aucune erreur.

## 7 décembre 2026 (suite) — six villes de l'an X et de 1825 écrites

Textes trouvés la veille (Rondonneau t. 8, ordonnance de Lunéville) ; tracés
dans la BD TOPO, contrôlés par la population IRIS 2012 répartie au prorata des
logements contre les fractions légales 2011. Travail dans
`cartes/sorties/decoupes/lot_an-x/` (scripts `t_*.py`, WKT, notes, `pop.sql`).

- **Hazebrouck** (`59295-1801`) : rue d'Aire, place, rue de Bailleul, route de
  Borre ; la D642 sortait de la commune. Sud 30,3 % contre 38,9 % légal : l'IRIS 4
  est à cheval sur la rue d'Aire.
- **Bailleul** (`59043-1801`) : par la rue de Cassel, de bord à bord sur la D933 ;
  Nord-Est 33,2 % contre 33,7 % (Steenvoorde : 28,6 %).
- **Carpentras** (`84031-1801`) : portes de Monteux et de Mazan ; Nord 52,3 % / 51,2 %.
  L'ancien chemin de Mazan vient avant la route : dans l'autre ordre la ligne
  n'était pas simple.
- **Lunéville** (`54329-1825`) : la Vezouze se jette dans la Meurthe au point
  triple Vitrimont / Rehainviller, la ligne part donc du bord ; grande rue =
  rue de la République, Renaudon = Banaudon, chemin des Fours = rue
  Villebois-Mareuil ; Nord 32,7 % / 32,8 %. Mêmes ancres pour 9914/9915 et
  5417/5418 : deux passes de `pose_coupe.py`, une par régime de codes (il
  compte toutes les ancres données à la date d'essai).
- **Saint-Maixent** (`79270-1801`) : le prolongement nord décide la population —
  tout droit 58,2 %, par la D611 et la D24 68,5 % contre 67,9 % ; au sud, la
  Sèvre empêche d'atteindre le point triple Azay / Saint-Martin sans longer le
  bord : rue de Piozay jusqu'au bord.
- **Riom** (`63300-1801`) : écrit avec un doute. Le texte va du faubourg de
  Clermont (au point triple Châteaugay / Ménétrol) au bout du faubourg de
  Layat ; prolongé par la route de Paris, l'Est a 45,3 % contre 39,9 % légal
  (vers Enval / Châtel-Guyon, comme le voudraient les communes rurales : 51,1 %).

`pose_coupe.py` prend `--sans-rejouer` : écrire plusieurs villes de suite et
jouer `98` une seule fois. Restent sans tracé : Toul, Avesnes, Le Quesnoy,
Dourdan (listes de rues et hameaux de l'an X, concordance des anciens noms à
faire) et Castelsarrasin (le texte de 1973 ne ferme pas de périmètre).

`98` joué une fois sous `appliquer` : 313 villes conformes, aucune erreur ;
`carte_coupe_ville` vérifiée en 1850 et en 1990 pour les six villes. Tableau
régénéré (326 villes, 254 faites, 52 partielles). Départements 54, 59, 63, 79 et
84 réexportés (`export_web.py … --partition --role histgis_carte --jobs 6`, log
`build/export_54_59_63_79_84_2026-12-07.log`, code 0, aucune erreur). Tables
`public.anx_*` supprimées.

## 7 décembre 2026 (soir) — lot 6, Montceau-les-Mines, composition de 1958, trous remesurés

Demande d'Adrien : « continue tout ce que tu peux faire seul ».
`diag_passages.sql` avant (`build/diag_passages_avant_171.log`) et après
(`build/diag_passages_apres_172.log`) : rien d'anormal, quelques circonscriptions de plus
de 1969 à 1989.

**`171_villes_lot_6.sql`** (a_inscrire 271, 273, 274, 275 ; 9 retraits, 17 poses, 5 noms) :
- Bordeaux-VIII (`4923#3353`) du 1973-09-23 au 1982-03-14, sans circonscription (fraction
  sans texte, décision du 30 novembre).
- Moissac-I et II de 1973 à 1992, en 82-02@1958 jusqu'en 1986 : la ville n'avait aucun
  canton. Lizac et Montesquieu passent de 8211 à 8226 (Moissac-II, qui n'avait aucune
  commune de 1973 à 1992 ; décret 73-676 art. 3).
- Lens-Nord-Ouest (`19196#6250`) de 1968 à 1992, en 62-13@1958 jusqu'en 1986. La fraction
  `19196#6259` de 1968-1973 est retirée : `c68` l'avait créée sur la ligne « LENS » du
  recensement de 1968, rangée au canton 59, sans autre commune, alors que les communes
  rurales du Nord-Ouest sont au 50. Lecture 59 pour 50.
- Rillieux : le canton 6939 au 1969-04-20 seulement (décret du 12 avril 1969) pour Rillieux,
  les deux Sathonay **et Crépieux-la-Pape** (`11000`, réunie en 1972, que l'entrée omettait) ;
  Montluel ou Trévoux avant.

**`172_montceau_circo_1958.sql`** : en régénérant `composition_1958.py`, l'atlas met
Montceau-les-Mines en 4e et la base en 5e. Le JO de l'ordonnance 58-945 (l. 2876-2911) pose
en colonnes les titres « 4e » et « 5* » avant les deux listes ; la 4e est « Buxy, Chagny,
Chalon-Sud, Givry, Montceau-les-Mines, Montchanin, Mont-Saint-Vincent, Sennecey ». `158`
avait lu Montceau en 5e (Montceau et Saint-Vallier), `159` l'avait recopié sur les deux
fractions de 1973. Quatre appartenances reclassées en 71-04@1958 ; Champforgeuil (Chalon-Nord)
reste en 5e. Note de lecture fausse ajoutée dans l'en-tête de `158`.

**`circo/composition_1958.py`** : alias Bastia (Terranova et Terravecchia, 2e) et
Montereau-fault-Yonne ; `HORS_LECTURE` pour les cantons de Strasbourg, que l'atlas ne
transcrit pas ; Essonnes (78221) retirée de Corbeil (ANR ne la dessine plus après 1951,
elle n'a pas de canton en 1958). Régénéré : 76 divisions posables sur 91, aucune perdue
(Corse, Bas-Rhin, Seine-et-Marne, Seine-et-Oise restent posables). Les CSV du dépôt sont
remis tels quels : les régénérés ajouteraient 32 lignes (canton → circonscription) à `113`,
qui concordent avec la base sauf Metz-Campagne (11 atomes en 57-02@1958 par la répartition
par rive de `155`, à confirmer sur Gaudillère) et des départements non posables (Isère
1973, Lille-Centre et Lille-Sud-Ouest, Villeurbanne). À adopter lors d'un rebuild d'essai.

**Trous de canton remesurés.** Des 357 trous de `p137_reste`, 237 sont encore entièrement
vides (194 « coexistent », 33 « canton nommé introuvable », 5 « identité rompue »,
5 « fraction en désaccord »). Tous trous intérieurs à [1941, 1999] confondus : 303 sur
293 atomes entiers (2 963 atome-années), 33 sur des fractions. `137` en essai échoue
désormais à son § 1 (« membership_unit_fk », `13-06@1958`) : il défait son passage
précédent, dont une unité sert depuis à des passes plus récentes. Rien n'est écrit
(transaction annulée) ; dans la chaîne complète il passe à son rang.

## 7 décembre 2026 (nuit) — séries closes, doublons de villes, banc de l'export

**Réexport national lancé** (89 départements métropolitains hors 06, 12, 38, 54, 59, 63, 79,
84, déjà refaits) : `/usr/bin/python3 cartes/export_web.py <liste> --partition --role
histgis_carte --jobs 6`, log `build/export_national_2026-12-07.log`. Les fichiers des
départements demandés sont effacés au départ : la carte locale est incomplète jusqu'à la fin.

**Séries closes avant 1999** (`sql/diag/diag_series_closes.sql`, nouveau, lecture seule ;
`build/diag/series_closes_2026-12-07.log`). Atomes entiers dont la série de cantons finit
dans ]1941, 1999[ : 1 410 avec la commune (fusion), 70 après la fin d'ANR (report), 184 relayés
par leurs fractions, **19 villes sans canton entre l'atome entier et ses fractions**, 2 sans
relais (33057 ; Thouars, dont les fractions sont sur l'atome 16608, mort en 1885). Liste au § 8
de `RESTE_A_FAIRE.md`. Une première version comparait la date de début des fractions et
prenait pour des trous des villes dont les fractions couraient depuis 1941 : Carpentras,
Lunéville, Bailleul, Vienne… étaient en fait des DOUBLONS.

**`173_doublons_atome_entier.sql`**. L'atome entier d'une ville rattaché en même temps que ses
fractions (le geste de `144` et `167`, généralisé) : retiré les jours où AU MOINS DEUX fractions
ANCRÉES (`coupe_ville_ancre`) sont posées au même niveau, gardé ailleurs. 36 villes, 45
périodes retirées (8 de canton, 37 de circonscription), 6 morceaux gardés ; recette vide.
La première version à blanc comptait toutes les fractions et aurait retiré la commune entière
de petites communes rurales (Aurimont, Bénouville, Bouligneux…) au profit de « fractions » de
1968-1973 que `c68` a créées sur des lignes du recensement mal rangées. Ces 76 communes à
fractions sans ancre (59 par `c68`) sont au § 4 du diagnostic. Départements touchés, à
réexporter après la passe nationale : 13 35 38 40 43 45 46 49 50 54 59 64 71 84 91 92 93 94 95.

**Banc de l'export** (`cartes/banc_export_web.py`) : l'échec du § 8 venait du faux curseur,
qui ne connaissait pas `SQL_OM_TRAME` (l'export lit la trame d'outre-mer au lieu de la
supposer) et rendait une géométrie. Branche ajoutée : le banc passe en entier.

**`174_fausses_fractions_c68.sql`**. Les fractions que `c68` a créées pour des communes sans
aucune ancre de coupe (59 communes, moins Bagnolet et Sélestat, vraies villes à tracer) sont
retirées là où la commune entière est rattachée au même niveau sur toute leur période :
321 appartenances (204 de canton, 117 de circonscription) sur 54 communes. Dans 96 cas sur
204, la fraction portait un autre canton que la commune entière : c'était la ligne mal rangée.
Restent trois communes que la commune entière ne couvre pas (11333, 13094, 13837). Départements
touchés : 01 02 03 08 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 32 33 35 37 38 44 45 50 52
55 56 57 59 60 62 63 64 66 79 81 83 86 88 89.

## 7 décembre 2026 (nuit, suite) — Toul, Dourdan, Avesnes, Le Quesnoy : les quatre dernières villes de l'an X

Arrêtés de l'an X lus sur l'IMAGE de Rondonneau t. 8 (archive.org `bub_gb_A25OAAAAYAAJ`,
feuillet = page + 58). Écrits par `pose_coupe.py --ecrire --sans-rejouer` ; `98` reste à jouer
une fois, après la passe d'export nationale en cours. Travail dans `cartes/sorties/decoupes/lot_an-x/`.

- **Toul** (`54528-1801`, p. 651) : une vraie ligne (rue du Temple, montée du Murot, place
  Croix-de-Fue, rue du Collège jusqu'au rempart, faubourg de la Moselle). Rue du Temple lue comme
  les rues qui longent la cathédrale (Temple de la Raison) par le sud et l'ouest ; prolongée à
  l'ouest par les limites d'IRIS. Nord 64,6 % contre 61,8 % légal (par la rue Michâtel : 66,8 %).
  Deux passes, codes 9925/9926 puis 5427/5428.
- **Dourdan** (`91200-1801`, p. 478-479), **Avesnes** (`59036-1801`, p. 401), **Le Quesnoy**
  (`59481-1801`, p. 402) : l'arrêté ÉNUMÈRE des rues et des hameaux, sans limite. Lecture à
  mi-distance comme Bastia 1973 : Voronoï des voies retrouvées (`voronoi.sql`, frontière par
  `vor_ligne.sql`, image par `vor_rendu.py`). À Avesnes et au Quesnoy, le bord communal est
  graine aussi, étiqueté par le canton de la voisine : la ligne aboutit seule aux points triples
  (à 0 et à ~30 m). À Dourdan cela laissait des bandes : sans bord, la ligne touche le bord à
  1,4 et 2,0 km des points triples. Population : Avesnes Nord 50,0 % contre 40,8 % (neuf rues du
  Sud introuvables, trois graines seulement) ; Le Quesnoy Est 53,7 % des logements contre 56,9 %
  (une seule IRIS), à condition de NE PAS prendre la rue des Écoles de la BD TOPO pour celle de
  1801 (avec elle 42,1 %) ; Dourdan sans contrôle (plus coupé après 1968). Concordances du
  Quesnoy : Lion-d'Or = George-V, Miroir = Gambetta (table de l'Inventaire, dossier IA59005682,
  vue en extrait : la page est derrière un contrôle anti-robot).
- **Base** (`cartes/a_inscrire_en_base.md` § 276-277) : les quatorze communes rurales de Le
  Quesnoy-Ouest sont à l'Est de 1815 à 1954 (sept sans canton de 1941 à 1968) ; Toul et Le
  Quesnoy entiers doublent leurs fractions en 1968-1973 et 1968-1982, à retirer en rejouant `173`
  maintenant que les ancres existent.

Incident : `public.tl_cible` (table de travail de Toulouse) supprimée par erreur en créant une
table de travail au même préfixe ; recréée par `histgis.cible_ville('31555','1990-01-01')`
(date d'origine inconnue ; aucun script ne la lit). Les tables de ce travail sont désormais
`public.anx_*`.

Suite, une fois l'export national fini (`build/export_national_2026-12-07.log`, code 0) : `98`
appliqué, les quatre villes conformes à la recette ; aucun défaut nouveau (restent les sept
connus de `RESTE_A_FAIRE.md` et les quartiers de Paris PQ46, PQ62, PQ69). `carte_coupe_ville`
vérifiée en 1850 et 1990 (Toul, Avesnes, Le Quesnoy) et en 1900 (Dourdan) : mêmes aires que
l'essai. `173` à blanc ne retire plus que les sept doublons attendus (Toul canton 5427 et
circo 54-05 de 1968 au 1973-09-23 ; Le Quesnoy canton 5950 et circo 59-23 de 1968 au
1982-03-14) : **non appliqué, en attente d'Adrien**. Tableau régénéré, puis départements 38,
54, 59, 63, 79, 84, 91 réexportés (les six premiers exportés le 7 avant `173`-`174` ou avant
les lignes du jour ; 91 avant `98`) : log `build/export_38_54_59_63_79_84_91_2026-12-07.log`,
code 0. Tableau : 326 villes, 258 faites, 52 partielles. Puis 78 : Dourdan avant 1968 est sur la
carte de Seine-et-Oise, pas sur celle de l'Essonne (`build/export_78_2026-12-07.log`, code 0).

**`173` appliqué** (accord d'Adrien) : la trace est rembobinée puis refaite, 52 appartenances
retirées (les 45 d'avant et les sept de Toul et du Quesnoy), six morceaux gardés comme avant ;
recette vide. `a_inscrire_en_base.md` § 277 close. Départements 54 et 59 réexportés
(`build/export_54_59_173_2026-12-07.log`).

**Castelsarrasin 1973 écrit** (`82033-1973`, décret 73-676 art. 2 ; travail dans
`cartes/sorties/decoupes/82033_castelsarrasin/`, scripts `trace73.py`, `ext73.py`, note `notes/82033-1973.txt`).
Les cinq voies du décret sont la traversée de l'ancienne RN 113 : avenue de Moissac (aujourd'hui
avenue du Maréchal-Leclerc puis route de Moissac), le nord et l'est du tour du centre ancien
(boulevards du 4-Septembre et de la République, D45E/D45), avenue de Toulouse. Le texte ne ferme pas
de périmètre (l'essai de novembre l'avait vu) : c'est une ligne, comme à Moissac. II est au nord-est,
du côté de ses communes rurales (Les Barthes, Labastide-du-Temple) ; I au sud-ouest avec le centre
ancien (3 249 ha, îlot de 38,5 ha compris ; II 4 423 ha). Prolongement au nord choisi par la
population : par la route de Moissac, II 51,3 % contre 52,5 % légal ; en lisant la rue de l'Usine
comme limite et en poursuivant par le canal latéral, la voie ferrée ou une droite, 46,1, 44,9 et
43,9 %. La rue de l'Usine n'est donc pas une limite dans le tracé : la ligne la touche à son bout
ouest. `pose_coupe.py --ecrire` : CONFORME, recette conforme. La base n'a les fractions qu'à partir
de 1992 et rien du tout de 1955 à 1992 : `a_inscrire_en_base.md` § 278. La liste (a) des villes
traçables sans téléchargement est vide. Tableau régénéré, Tarn-et-Garonne réexporté
(`build/export_82_2026-12-07.log`).

**Défauts de recette repris** (accord d'Adrien : « continue »). Sur les sept de `RESTE_A_FAIRE.md`,
Nice ne l'était plus. **Saint-Étienne 1857 corrigé** : la base porte les quatre fractions
31635#4219-4222 dès 1815, alors que la ville n'a que deux cantons (Est = #4219 + #4220, Ouest =
#4221 + #4222) jusqu'au 1860-05-09 ; avec la seule ligne A-B (1857) et des ancres datées de 1860,
rien n'était tiré de 1857 à 1860. La ligne C-D (`42218-2`) et les quatre ancres partent désormais
du 1857-01-01 : avant 1860, C-D sépare deux fractions du même canton et de la même circonscription
(42-02 et 42-01 de 1857 à 1863), elle ne se voit sur aucune carte. Recette : 4 morceaux pour 4
fractions, conforme. **Les cinq autres sont des inscriptions en base**, pas des lignes :
Bordeaux 1815 (622 ha de rive droite, à Cenon jusqu'en 1865, dans l'ANR de Bordeaux depuis 1790 :
`a_inscrire` n° 75), Laval 1973 (Sud-Est, unité à créer : n° 184), Brest 1973, Saint-Dizier,
Compiègne (unités de 1973).

**Sarcelles 1964-1968 écrit** (`95585-1964`, décret du 28 janvier 1964 art. 7, sans ancre :
régime absent de la base) : déviation de la R.N. 16 (D316) depuis la limite de Villiers-le-Bel,
puis route de Groslay jusqu'à la limite de Groslay ; Écouen-Lochères au sud-est (475,7 ha),
Sarcelles-Centre au nord-ouest (367,0 ha). `a_inscrire` n° 52 corrigé : il disait Sarcelles
entière de 1964 à 1976, le décret la coupe de 1964 à 1968. **Argenteuil 1964** reste non tracé
(aucun bout dit, rues de la Chaussée et Vignol absentes de la BD TOPO : `decoupes/95018_argenteuil/ETAT.md`)
et **Corbeil-Essonnes 1964** n'a qu'un « tracé vert » et un « tracé rouge » sur le plan annexé
(art. 8) : sans source traçable. `98` rejoué, tableau régénéré, 42 et 95 réexportés.

## 8 décembre 2026 — Val-de-Marne 1976-1985 : Villejuif, Fontenay-sous-Bois, Vincennes

(accord d'Adrien : « continue », sur la question « Fontenay-sous-Bois, Saint-Maur et Villejuif
(1976-1985) ? »). Décret 76-77 du 20 janvier 1976 (`jorf_txt/JORF_19760129_24_col.txt`, art. 2,
5 et 6). Six lignes, toutes écrites sans ancre (sauf Vincennes-Ouest) : la base n'a aucune
fraction de ces villes de 1976 à 1985.

- **Villejuif en quatre parts** (`94076-1976-nord`, `-kb-ivry`, `-hay`) : Villejuif 354,9 ha,
  L'Haÿ-les-Roses 71,6 ha, Le Kremlin-Bicêtre 59,3 ha, Ivry-sur-Seine-Ouest 42,4 ha. La voie des
  Postes et le sentier des Onze-Arpents ne sont plus dans la BD TOPO (Hautes-Bruyères) : la ligne de
  L'Haÿ, tracée à l'envers, finit au point triple Cachan / L'Haÿ par 554 m de rues. La rue Pasteur
  touche le bord à 200 m du point triple Ivry / Le Kremlin-Bicêtre : c'est le texte.
- **Fontenay-sous-Bois en trois parts** (`94033-1976-est` = la ligne de Fontenay-Est de 1985,
  `94033-1976-vf`) : Est 310,1 ha, Vincennes-Fontenay-Sud 128,4 ha, -Nord 117,9 ha ; « rue de la
  Mairie » = rue de l'Ancienne-Mairie, « rue Monconseil » = rue Mauconseil.
- **Vincennes en trois parts** (`94080-1976-vf`, avec la ligne Est / Ouest de 1968 qui reste) :
  Ouest 91,2 ha, Vincennes-Fontenay-Sud 56,2 ha, -Nord 43,0 ha. Premier essai faux : un départ
  `("commune", "94033")` prenait la rue Diderot au milieu, à 56 m du bord nord, et la doublait le
  long de la rue de la Jarry ; refait depuis le bout exact de la rue Diderot.
- **Saint-Maur** : les lignes de 1968 (`94068-1968-*`, jusqu'en 1994) couvrent déjà 1976-1985,
  le décret 76-77 ne touche pas la ville. Argenteuil 1976 était tracée, Cergy est entière.

Points d'ancre consignés dans `a_inscrire_en_base.md` § 248, 250, 251, 253 ; tout ce qui reste de
la ligne « sans canton de 1976 à 1985 » est de la base (Adrien). Piège noté : dans `trace_mixte`,
un `("point", x, y)` EN TÊTE n'est qu'un départ pris sur la première voie (à 15 m près), sans
parcours par les rues ; seul un point EN FIN est rejoint par les rues. Pour finir sur un point
triple éloigné, tracer à l'envers. Images : `cartes/sorties/decoupe_{villejuif,fontenay,vincennes}/
940{76,33,80}_1976.png`.

Décision d'Adrien, même jour : Vincennes-Fontenay-Nord = unité `9430` (suite de Vincennes-Est
1968-1976 ; Fontenay-sous-Bois-Ouest à partir de 1985), Vincennes-Fontenay-Sud à créer. Les deux
ancres 9430 déjà posées étaient sans date : en 1980, `40749#9430` (Vincennes-Est) et `14286#9430`
(Fontenay-Ouest) tombaient toutes deux dans le morceau Vincennes-Fontenay-SUD. Datées (la première
jusqu'au 1976-03-07, la seconde dès le 1985-03-10) et doublées d'une ancre 9430 1976-1985 au point
Nord. Piège général : une ancre sans date sur une unité qui change de territoire se pose ailleurs
dès que la base inscrit l'unité sous un autre régime.

`sql/175_val_de_marne_1976_1985.sql` écrit à la demande d'Adrien (« Oui, écris 175 ») et joué à blanc :
l'unité `C94-Vincennes-Fontenay-Sud` et cinq fractions créées (`40231#9412`, `#9414`, `#9416`,
`14286#` et `40749#C94-Vincennes-Fontenay-Sud`), neuf appartenances du 1976-03-07 au 1985-03-10,
deux noms de `9430`. Garde-fous passés. Placé dans `rejouer_apres_rebuild.sh` AVANT `98`, comme
`117` : `98` charge les ancres avec une clé étrangère vers `atom`, et une ancre sur une fraction
pas encore créée ferait échouer tout `98`. Pour la même raison, les cinq ancres des fractions
créées n'entrent dans le CSV qu'après l'application.

## 9 décembre 2026 — réponses des archives municipales des 7 et 8 décembre

Cinq nouvelles réponses (43 sur 80), détaillées dans `docs/demandes_archives_municipales_2026-11.md`
et reportées dans `docs/suivi_archives_municipales_2026-12.xlsx`. La seule qui touche la base :
**Bailleul** rappelle que la ville était partagée par la rue de Lille, le côté gauche en descendant
vers Nieppe allant au Nord-Est. C'est la ligne `59043-1801` tracée le 7 décembre sur l'an X, côté
compris ; la branche ouest (rue de Cassel) reste une lecture de population. **Douai** signale un plan
de 1896 par canton (3D113) et les plans de secteurs de 1982 et 1990, sur place seulement.
Beauvais (archives brûlées en 1940) et Niort (aucun plan) n'offrent que des listes électorales sur
place ; Auxerre renvoie aux AD 89 et à ses listes électorales en ligne (1806-1939).
Liste de cotes de Beauvais téléchargée ensuite (`sources/archives_municipales/beauvais/`) : rien
avant 1939 ; les listes électorales de 1956 sont classées par canton (282 W 1-8 Nord-Est, 282 W 20-23
Sud-Ouest) et suffiraient à reconstituer la limite de 1958 rue par rue ; le plan de 1888 (1258 W 102)
ne porte pas les cantons.
Remerciements envoyés le même jour aux cinq villes (Bailleul avec citation ; Beauvais, Douai, Niort avec recherche de bénévoles ; Auxerre simple).

## 9 décembre 2026 (suite) — circonscriptions 1986-2012, Mézidon-Canon, deux fausses fractions

(Adrien : « fait le reste », après le point sur `RESTE_A_FAIRE.md` ; cartes 39, 70, 57, 62, 76 déjà
réexportées.)

**Circonscriptions de 1986 à 2012 (`176`).** Les « 13 communes » du § 0 bis étaient 68 atomes au
remesurage. La plupart sont des communes fusionnées avant 2012 : `28` lit le tableau du ministère par
commune de 2012, elles n'y sont pas (villages détruits de la Meuse, Labuissière, Haute-Marne en 2012,
etc.). Règle : canton hors des 24 cantons partagés de `circo_1986_indetermine.csv`, et une seule
circonscription de 1986 chez les autres communes du canton (B : chez toutes les fractions de la
commune, pour Bruay, Villeneuve-d'Ascq, Seclin, Hénin, Adelans). 67 appartenances sur 53 atomes.
`diag_passages` : seule ligne changée, les fractions muettes (707/31 → 711/27). Restent 15 atomes,
tous dans un canton partagé ou à plusieurs candidats : Cappelle-la-Grande, Saint-Pol-sur-Mer,
Dunkerque (5926, 1986-1994), Roubaix-Centre, Lyon 2, 3, 8, 9 et Marseille 1, 6, 10-13, 15
(1999-2012) ; liste donnée à Adrien pour Gaudillère. Réexport des 28 départements touchés :
`build/export_176_2026-12-09.log`.

**Mézidon-Canon (`177`).** Six communes vides de 1973 à 1998. 85-144 (1985) les nomme dans
Lisieux-III ; 91-210 du 27 février 1991 (`jorf_txt/JORF_19910228_51_col.txt` l. 1455) « crée »
Lisieux-III avec les douze autres seulement. Posé : Mézidon-Canon (1424) en 1973-1985 et 1992-1998,
vrai quelle que soit la vie de 85-144. 1985-1992 laissé ouvert : le mot « créé » en 1991 fait douter
que le Lisieux-III de 1985 ait survécu (annulation ?) ; Légifrance n'en dit rien. Question à Adrien.
Les six n'ont pas non plus de circonscription de 1973 à 1986.

**Fractions c68 sans commune entière (`178`).** 11333 (55138) : une seule fraction, même canton que
la commune → reportée sur la commune. 13094 (52192) : Châteauvillain et Saint-Dizier, impossible →
commune entière à Châteauvillain en 1968-1973, fraction Saint-Dizier vidée ; le trou 1941-1968 reste.
Feytiat laissée (Limoges-Est / Limoges-Sud, plausible). Appliqué le même soir (52 et 55 réexportés
ensuite).

## 9 décembre 2026 (soir) — unités de 1973, Saint-Maur, Argenteuil, crédit Cassini

(Adrien : « Unités à créer ok, nomenclature ok, 5 ok, 6 ok fait et envoie le mail a Cassini
EHESS ».)

**Cassini / EHESS.** Aucune adresse du CRH : Gmail ne garde pas le courriel du 10 août (envoyé
d'ailleurs ?), cassini.ehess.fr ne répondait pas. Courriel prêt en brouillon Gmail, sans
destinataire : licence des données, publication de cartes dérivées en CC BY-SA, formule de crédit.
Pas envoyé. Le crédit est posé dès maintenant dans la description Commons générée par
`index.html` (`CREDIT_CASSINI`, sauf pour l'outre-mer) ; vérifié dans le panneau.

**`179` : régimes de 1973 de huit villes** (règle du 13 octobre ; textes relus au JO pour
Laval 73-666 et 82-34, Compiègne 73-668, Vandœuvre décret du 2 août 1973) : Dreux NE = 2813,
SO = 2828 (12 communes déplacées) ; Ajaccio I-V = 2A01, 2A63-66 ; Bastia I-V = 2B03, 2B04,
2B67-69, Furiani au V ; Saint-Dizier-Est créé ; Laval-Sud-Est = 5328, Entrammes et L'Huisserie
1973-1985, Courbeveille, Montigné, Nuillé remises à leur canton ; Compiègne-Sud = 6037 ;
Vandœuvre-lès-Nancy créé (avec Villers 1973-1982) ; Cergy = 9539. 20 poses, 40 changements,
15 noms ; recette 60/60.

**Ordre de la chaîne.** `98` charge les ancres avec une clé vers `atom` et passe avant `137` et
`144`, dont `179` modifie les lignes. Les créations (deux unités, trois fractions) sont donc dans
`181`, avant `98` ; `179`, `180`, `182`, `183` en fin de chaîne. Rejoués en place deux fois sans
écart (rembobinage, puis repose).

**`180` Saint-Maur 1968-1985** : `33527#9403` (Bonneuil) créée, trois fractions (326,8 / 444,7 /
354,7 ha), La Varenne prend la même aire en 1985. **`182` Argenteuil 1968-1985** : unités
décidées en mesurant les morceaux (essai annulé : fractions factices, `carte_coupe_ville`) ;
Centre 1976 → 9501 (636,8 ha sur 815,9), Est 1976 → 9502 (640/640), part de Bezons → 9504
(`1196#9504`). Ancres de 1985 de 9501, 9502, 9536 datées 1985-2013 (sans date, elles seraient
tombées dans les morceaux de 1968). 1964-1968 non tracé.

**`183`** : circonscriptions de ces fractions et communes (un seul candidat partout : commune
entière avant, sœurs pendant, fraction après). Saint-Maur : `33527#9445` porte déjà 94-05@1967 de
1976 à 1985 alors que son canton commence en 1985 — reliquat sans effet, non touché.

**`98` rejoué** (20 min ; ancres de Dreux 1973, Saint-Dizier-Est, Laval 1973-1985) : recette
inchangée, seuls Brest 1973 et Bordeaux 1815 en défaut. Les ancres de Saint-Maur et d'Argenteuil
ont été insérées directement (avec leur ligne de `p98_trace`) plutôt que par un second `98`.
Coupes vérifiées en 1980 et 1983 : aires identiques d'un régime à l'autre.
`diag_passages` : « fractions muettes » 28 → 30 = les trois fractions créées, sans circonscription
en 1990 parce qu'elles n'existent pas alors.

Non fait : Brest IV-VIII et Rennes IV, VI, VII-1 (hors de la liste validée), Montauban III-IV
(régime non tracé), Lisieux-III 1985-1992 (question posée).

Réexports du 9 décembre : les 28 départements de `176` (`build/export_176_2026-12-09.log`), puis
14, 28, 2A, 2B, 52, 53, 54, 55, 60, 94, 95 pour `177`-`183`
(`build/export_177_183_2026-12-09.log`) ; code 0 tous deux, aucune erreur.

## 12 décembre 2026 — atlas de Maine-et-Loire de 1867 (AM Saumur) et plans de Toulon de 1854

**Deux impressions de la visionneuse des archives municipales de Saumur** (cote `1Fi_190`,
`~/Téléchargements/- Visionneuse - Archives Municipales de Saumur.pdf` et `…_2.pdf`, imprimées
le 12 décembre) : deux planches d'un atlas cantonal de Maine-et-Loire, « carte dressée sous les
auspices du Conseil général et l'administration de M. O. Bascou, préfet, par les agents du
service vicinal sous la direction de M. Vallée, agent-voyer en chef », éditée à Angers en 1867,
au 1/50 000 : « Cantons d'Angers N.-O., N.-E., Sud » et « Cantons de Saumur N., N.-E., Sud ».
La planche de Saumur montre les trois cantons de la ville ensemble : elle devrait porter la
limite Nord-Est / Nord-Ouest d'avant 1963 au nord de la Loire, qui manque (`a_inscrire` n° 41).
**Illisible sur l'impression** : une seule image JPEG de 3 280 × 1 738 px pour toute la double
page ; agrandie sur Saumur, ses îles et sur Angers, aucune limite de canton ne se distingue dans
la ville. À refaire par une capture zoomée dans la visionneuse (Saumur et les îles), ou en
demandant l'image en haute définition. Titre d'Angers : « Sud », là où la base dit « Sud-Est »
(`#4903`) ; abréviation du graveur possible, rien changé.

**Deux plans de Toulon de 1854** (images collées par Adrien, source et cote à préciser). Millésime
lu « 1854 », pas « 1874 » : l'agrandissement de Toulon date des années 1850. « Plan des terrains
acquis par l'État pour l'agrandissement de la ville de Toulon », au 1/2 500, « à l'aide du plan
cadastral et du croquis fourni par M. le colonel directeur du génie, indiquant les limites
intérieure et extérieure desdits terrains » : section B 5e feuille (Sainte-Anne, Camp retranché, la
Charité ; « dressé le 2 septembre 1854 » par M. Barlatier, contrôleur hors classe) ; « Commune de
Toulon (Ouest) », sections B 2e feuille et D 2e et 3e feuilles (Saint-Roch, route de Marseille ;
« dressé le 19 août 1854 » par M. Pibou, contrôleur hors classe). Les lignes rouges et bleues sont
celles des terrains militaires, **pas des limites de canton**. Seul indice : au crayon en haut à
droite, « Toulon (Est) 13e » sur le premier, « Toulon (ouest) 11e » sur le second — sans doute un
classement des plans par canton (Toulon-Est et Toulon-Ouest, d'avant 1901) : Sainte-Anne et le Camp
retranché à l'Est, Saint-Roch et la route de Marseille à l'Ouest. De quoi contrôler des ancres, pas
tracer : la base n'a aucune ligne de Toulon avant 1901 (`83137-1` à `-3` commencent le 1901-07-08).
Reporté dans `cartes/a_inscrire_en_base.md` (n° 41 et 46). Rien en base.

## 12 décembre 2026 — Moyrazes, et les art. 3 et 4 du décret aveyronnais de 1973 (`184`)

Question d'Adrien : le canton de Moyrazes (12162) en 1825. **Rodez**, dans la base comme dans
l'arrêté de l'an X (Rondonneau t. 8) ; aucun changement aveyronnais entre l'an X et 1870 dans
`changements_communes_1815_1870.csv`. Rien à corriger.

Mais Moyrazes n'avait **aucun canton du 23 septembre 1973 au 25 septembre 1988**, ni de
circonscription du 23 septembre 1973 au 24 novembre 1986. Cinq autres communes du 12 étaient dans
le même cas : Manhac, Camboulazet, Cabanès, Gabriac, Saint-Félix-de-Sorgues. Ce sont exactement
les communes que le **décret n° 73-762 du 2 août 1973** (JO du 4 août, p. 8533) fait changer de
canton par ses art. 3 et 4 ; Moyrazes passe de Rodez au canton de Sauveterre-de-Rouergue, qui
« prend le nom de Baraqueville-Sauveterre ». `composition_jo.csv` n'avait lu que les art. 1 et 2
(Millau, Rodez) : `120` puis `137` voyaient un canton à gauche, un autre à droite, aucun acte lu
entre les deux (`desaccord_sans_acte`, puis `coexistent`).

`sql/184_aveyron_1973_articles_3_4.sql` porte la lecture des art. 3 et 4 (57 communes, sept
cantons) et pose, dans les trous seulement : le canton du décret sur 1973-1988 (6), la
circonscription de 1958 de chaque atome sur 1973-1986 (6 ; règle de la base, 37 cas sur 38 : un
changement de canton ne change pas la circonscription de 1958 — Manhac reste donc dans la 3e),
et le nom Baraqueville-Sauveterre de 1239 sur [1973-09-23, 1999-01-01). Recette : les 57 communes
sont au 1er janvier 1980 dans le canton du décret (les 51 autres l'étaient déjà). Inscrit en fin de
`rejouer_apres_rebuild.sh`. `mouvements_cantonaux.csv` (l. 180-185, date « inconnue ») se
corrigera en rejouant `33`.

Réexport du 12 décembre : 12 (`export_web.py 12 --partition --role histgis_carte`, log
`build/export_184_2026-12-12.log`) ; code 0, 1 578 s. Moyrazes y est dans Rodez jusqu'en 1972,
dans Baraqueville-Sauveterre de 1973 à 2012, 1re circonscription jusqu'en 1985, 2e ensuite.

## 12 décembre 2026 — les blancs des Bouches-du-Rhône ; Coudoux dans Berre-l'Étang (`185`)

Signalé par Adrien : « il y a plein de trous dans les Bouches-du-Rhône ». Mesuré sur l'export du
8 décembre (`cartes/web/donnees/dep/13`), configuration par configuration : union des unités
comparée à l'emprise maximale du département, avec `shapely` (environnement `histgis`).

**Presque tout est Marseille, et c'est déclaré.** Ville entièrement vide (≈ 235 km²) sur les
cantons de 1973 à 1998 et sur les circonscriptions de 1958 à 1985 ; vide en partie sur les
circonscriptions de 1986 à 2011 (1ᵉʳ, 6ᵉ, 10ᵉ à 13ᵉ, 15ᵉ arrondissements, ≈ 105 km²) et de 2012
(5ᵉ, 6ᵉ, 10ᵉ, 12ᵉ, 14ᵉ, ≈ 45 km²). Causes connues : décret 73-812 (vingt cantons décrits par voies)
jamais tracé, pseudo-canton `1399` exclu de `79` avant 1999 (tranché), ordonnance 58-945 qui
découpe Marseille par bureaux de vote (`156` ne la pose pas), arrondissements coupés en 1986 et en
2010. S'y ajoute en 2012 la fraction d'Aix du canton Nord-Est (`320#1301`, 73 km²), que la clé
du ministère partage entre 13-11 et 13-14. Rien de cela ne se comble sans tracé : ligne ajoutée
à `RESTE_A_FAIRE.md` § 0 bis.

**Le seul autre blanc de terre ferme est Coudoux** (12 km²), sans canton du 23 septembre 1973 au
22 mars 1992 ni circonscription du 23 septembre 1973 au 24 novembre 1986. `120` puis `137`
voyaient Berre-l'Étang (1306) à gauche, Pélissanne (1351) à droite et un seul acte, celui de
1991. Or le décret 73-812, seul décret de 1973 dans le département (JO du 17 août,
`jorf_txt/JORF_19730817_190_col.txt`, l. 922-1300), ne touche que Marseille, Allauch et Martigues
(création de Marignane) : Berre n'y est pas nommé, et ses voisines (Rognac, Velaux, Ventabren,
La Fare…) y restent en base. `sql/185_coudoux_berre_1973_1992.sql` pose Berre-l'Étang sur
[1973-09-23, 1992-03-22) et la 10ᵉ de 1958 sur [1973-09-23, 1986-11-24), dans les trous
seulement, chaîne fermée des deux côtés vérifiée. Appliqué, rejoué sans effet ; inscrit en fin
de `rejouer_apres_rebuild.sh`.

Restent hors sujet : les îles (Frioul, Riou) et quelques lisières de Camargue, présentes à
certaines dates et pas à d'autres (≈ 3 km², écart ANR / GEOFLA), et l'étang de Berre, blanc
jusqu'en 1991 et couvert ensuite. Aucun polygone source, ANR ou GEOFLA, ne le contient : sa
présence tardive vient de la partition (`84`), pas d'un manque.

### Les pages de Marseille de Gaudillère (`186`)

Adrien a photographié les pages de Marseille de l'atlas : plans des cantons 1801-1973, des
circonscriptions 1831-1986, arrondissements de 1946. Elles étaient déjà transcrites
(`docs/gaudillere/marseille_complet.md`, 26 octobre 2026). Elles apportent trois choses.

**1831-1870 : quatre cantons mal placés.** `106` avait posé Marseille d'après la carte
départementale, où la ville est coupée en morceaux sans nom (« lecture approchée »). Les plans de
la ville nomment les cantons, et leurs notes tranchent : en 1831-1848 la 1ʳᵉ est « le 1er et le
4ème canton » plus Roquevaire, la 3ᵉ « 3ème canton ; 6ème canton ; canton de La Ciotat » ; en
1863-1869 la 1ʳᵉ est « les trois cantons intra-muros » plus La Ciotat ; le 4ᵉ canton est seul
dans la 2ᵉ de 1852 à 1870. Règles corrigées (`regles_1815_1870.py`), dix lignes du 13 dans
`composition_1815_1870.csv` (le reste du fichier n'a pas été régénéré : `remonte_1815.py --csv`
perd 27 lignes de la Mayenne ajoutées à la main). `106` ne se rejoue plus sur le 13 : son
garde-fou « plus de 2 % d'atomes sans naissance » refuse les dix fractions d'Aix, Arles et
Marseille. `sql/186_marseille_circo_1831_1870.sql` reclasse donc les dix rattachements sur place,
avec trace ; appliqué, rejoué sans effet, inscrit dans la chaîne et dans `diag_passages`.

**1958 : le 2ᵉ arrondissement.** La transcription le laissait sans circonscription. L'ordonnance
58-945 (`jorf_txt/JORF_19581014_241_col.txt`) le range avec le 7ᵉ : la 3ᵉ circonscription est
le 2ᵉ et le 7ᵉ arrondissements. Les seize arrondissements sont couverts.

**Ce qui reste blanc ne se comble pas sans décision de modèle.** Les circonscriptions de
Marseille de 1958 à 2012 se donnent par arrondissements, entiers ou coupés. Les atomes
`A13201` à `A13216` existent, mais de 1958 à 1973 ils recouvriraient les six fractions
cantonales de `21387`, et la partition (`84`) ne donne chaque parcelle qu'à un propriétaire. Une
coupe de niveau circo sur Marseille n'est pas possible non plus : `98` ne connaît qu'un niveau
par clé, et la clé 13055 est cantonale. Question posée à Adrien.

### Une ville coupée à deux niveaux : Marseille 1958-1986 (`189`)

Adrien a choisi la découpe à deux niveaux. Chaque ligne de `coupe_ville` porte désormais son
niveau (`niveau`, canton ou circo) ; les lignes électorales d'une ville cantonale vont dans un
second fichier, `cartes/coupes_ville_circo.csv`, mêmes colonnes. `cible_ville`,
`carte_coupe_ville` et `carte_coupe_ville_sur` prennent le niveau en dernier argument (les
versions sans lui gardent le niveau de la clé) ; la recette de `98` juge chaque niveau à part ;
`99` range les fractions d'une clé par niveau avant de les découper ; l'export compte les
bornes des fractions au second niveau ; `pose_coupe.py --niveau circo`. Contrôle : la recette de
`98` avant et après, les 326 autres villes à l'identique ; `check_coupe_partition` sur l'Allier
en 1900 inchangé.

`sql/189_marseille_circo_1958_1986.sql` pose huit fractions de la commune (`21387#58-1` à `#58-8`,
même géométrie partagée que les fractions cantonales), six unités (13-01 à 13-05 et 13-07 de
1958, absentes) et huit rattachements de 1958-01-01 à 1986-11-24. Joué deux fois dans la chaîne :
avant `98` (les ancres référencent les fractions), et en fin de chaîne pour les rattachements
(13-06 et 13-08 ne naissent qu'avec `113`). Les 35 lignes : les 33 limites entre arrondissements,
tirées des IRIS (l'`atom_geom` des `A132xx` n'a que 222 sommets), et les deux partages de
Gaudillère tracés dans la BD TOPO — le IVᵉ (Saint-Barnabé, Blancarde, Libération : 202 ha au
nord à la 7ᵉ, 87 ha au sud à la 8ᵉ) et le VIᵉ (Fontange … Montée-Notre-Dame : 95 ha au nord à la
1ʳᵉ, 112 ha au sud à la 2ᵉ ; la ligne s'arrête à 127 et 131 m des limites, le raccord de `98`
les rejoint). Dix-huit ancres, une par morceau, datées sur le régime. Recette : `13055 circo`
conforme, 8 fractions, 8 morceaux, 23 844,6 ha ; en 1960, 12 cantons et 8 circonscriptions
découpés sans recouvrement.

Une autre session a écrit `187` et `188` pendant ce travail : le numéro de ce fichier est 189.

### Marseille 1986-2012 : les sept arrondissements divisés (`190`)

Même mécanique que 1958, demandée par Adrien. Les contours d'arrondissement de la base sont
trop grossiers pour être coupés eux-mêmes (`A13201` : 11 sommets ; 6 à 32 sommets selon
l'arrondissement, jusqu'à 450 m des IRIS). `sql/190_marseille_circo_1986_2012.sql` pose donc
huit fractions de la commune (`21387#86-1` à `#86-8`), leurs rattachements à `13-01@1986` …
`13-08@1986` sur 1986-11-24 – 2012-06-10, et retire les neuf rattachements d'arrondissement
entier que `28` posait sur la même période (gardés dans `p190_retire`, rendus par `defaire`).
Un seul passage, avant `98` : les unités viennent de `28`. Les 41 lignes `13055-c86-…` : les 33
limites d'arrondissement IRIS, reprises de 1958 sous de nouveaux identifiants, et huit lignes
pour les sept partages, tracées dans la BD TOPO d'après les rues de Gaudillère :

| arrondissement | partage | morceaux |
|---|---|---|
| Ier | Bourdet … Libération | est 83 ha → 1ʳᵉ, ouest 95 ha → 3ᵉ |
| VIᵉ | Baille … Notre-Dame | nord 101 ha → 5ᵉ, sud 106 ha → 2ᵉ |
| Xᵉ | Mauriac, Doize, Florian | ouest 486 ha → 5ᵉ, est 590 ha → 6ᵉ |
| XIᵉ | Booth … Haute-Granière, deux lignes | est 3 089 ha → 8ᵉ ; ouest 178 + 85 ha → 6ᵉ |
| XIIᵉ | Parette … Kaddouz | ouest 687 ha → 1ʳᵉ, est 718 ha → 8ᵉ |
| XIIIᵉ | Merlan-à-la-Rose … Merle | est 2 613 ha → 8ᵉ, ouest 188 ha → 7ᵉ |
| XVᵉ | Gavotte … autoroute | ouest 879 ha → 4ᵉ, est 786 ha → 7ᵉ |

Le côté de chaque partie vient de la loi 86-1197 telle que la transcrit Wikipédia (pages des
1ʳᵉ, 5ᵉ, 6ᵉ et 8ᵉ circonscriptions) : le JO du 25 novembre 1986 n'est pas dans `jorf_txt/`. Le
XVᵉ seul est attribué par la contiguïté. La loi a aussi fixé deux tracés : le prolongement de
la traverse de la Haute-Granière va « jusqu'à la limite du 10e » (plein sud, 777 m), et
l'avenue William-Booth part de la limite du XIIᵉ (le premier tracé la prenait par l'autre
bout). Concordances déduites des croisements : chemin de Pont-de-Vivaux à Saint-Tronc = rue
François-Mauriac, chemin de Saint-Loup à Saint-Tronc = rue Pierre-Doize. Introuvables :
avenue de la Figonne, rue de Charleroi, avenue des Aygalades. Tout est dans les notes des
lignes et dans `docs/gaudillere/marseille_complet.md`.

### Marseille 2012 : les cinq arrondissements divisés (`191`)

Demandé par Adrien à la suite. Même modèle que `190`. Le texte vient de l'ordonnance 2009-935
du 29 juillet 2009, tableau n° 1 (ratifiée par la loi 2010-165), lue dans le PDF que publie la
Banque des Territoires (`cartes/sorties/decoupes/13055_marseille/`, hors dépôt) ; Légifrance oppose
une vérification anti-robot, le JO du 30 juillet 2009 reste à collationner. Les pages Wikipédia
se contredisaient (le Vᵉ « à l'ouest » pour la 4ᵉ et pour la 5ᵉ, le Xᵉ « au nord » pour la 1ʳᵉ et
pour la 6ᵉ) ; l'ordonnance tranche : l'autre circonscription a toujours la « partie non comprise ».

`sql/191_marseille_circo_2012.sql` pose sept fractions (`21387#12-1` à `#12-7`), leurs
rattachements à `13-01@2009` … `13-07@2009` sur 2012-06-10 – 2013-01-01, et retire les onze
rattachements d'arrondissement entier de `27` (gardés dans `p191_retire`). Lignes `13055-c12-…` :
les 33 limites IRIS et cinq partages tracés dans la BD TOPO :

| arrondissement | partage | morceaux |
|---|---|---|
| Vᵉ | Progrès, Benoît-Malon, Vitalis, Saint-Pierre | ouest 27 ha → 4ᵉ, est 192 ha → 5ᵉ |
| VIᵉ | Rome, Louis-Salvator, Bergers, Lodi, Baille | est 31 ha → 4ᵉ, ouest et sud 176 ha → 5ᵉ |
| Xᵉ | Jean-Moulin … A50, Florian, Huveaune … Mangin, Valbarelle | nord 186 ha → 1ʳᵉ, sud 890 ha → 6ᵉ |
| XIIᵉ | Montolivet, Gillet, Mazaudier, Félibres, Aiguillette, Kaddouz | sud 1 197 ha → 1ʳᵉ, nord 208 ha → 3ᵉ |
| XIVᵉ | Cubbedu … Dorgelès | est 1 102 ha → 3ᵉ, ouest 535 ha → 7ᵉ |

Introuvables dans la BD TOPO : rue d'André-Bardon (bretelle de l'A50 et plus court chemin
jusqu'à l'avenue Florian) et place Guy-Duran (prise pour le carrefour traverse de la Roue /
boulevard de Saint-Loup). « Résidence Lycée Est incluse » : la ligne suit le côté sud puis est de
sa voie de desserte. Les résidences « Les Églantines » et « Les Rosiers », incluses dans la 3ᵉ,
tombent à l'est de la ligne sans détour. L'avenue Prosper-Mérimée touche la limite du XIIIᵉ : la partie est du XIVᵉ sort en deux morceaux (986 et 116 ha), une ancre chacun ; la poche sud, sans ancre au premier passage de `98`, sortait perdue.

**Un défaut de `99` trouvé en regardant l'image de 2012.** Après `191`, l'export n'avait plus de
blanc à Marseille, mais chaque circonscription de 2012 y couvrait la commune entière (235 km²,
sept fois superposée) ; même chose pour le régime de 1986 de 1999 à 2011 — l'image de 1990,
seule regardée pour `190`, était juste. Depuis 1999, le sol de Marseille est porté par les seize
atomes d'arrondissement (`A13201` …, canton 1399) : la mère 21387 n'est plus dans la sortie de
`84`, la règle « mère vivante » de `99` ne trouvait rien à donner aux fractions, et l'export les
faisait retomber sur leur géométrie partagée, la commune entière, sans découpe. Le compte des
blancs ne voit pas un recouvrement. `99` reçoit une règle de plus : une fraction vivante dont la
mère est absente reçoit l'union de ses arrondissements municipaux présents dans la sortie
(Marseille 13201-13216 ; Lyon et Paris inscrits, la règle n'y joue à aucune date essayée).
`check_coupe_partition` dit maintenant « 13055 découpée [circo] » en 2005 (8 fractions) et en
2012 (7), sans recouvrement ; 1960 et 1990 inchangés.

## 12 décembre 2026 — trous de Romegoux, Dompierre-sur-Mer et Périgny (`187`)

Signalé par Adrien : « trou ROMEGOUX, Dompierre-sur-Mer » (17). Trois des cinq lignes de
`p137_reste` du département.

**Romegoux** (`29529`) était à Saint-Porchaire (1732) jusqu'en 1955 et depuis 1985, sans canton de
1955 à 1968 et de 1973 à 1985, et à Saint-Savinien (1733) entre les deux. Elle manque à l'OCR du
COG 1954 ; en 1968, Saint-Savinien est le canton 33 lu à la majorité de deux lectures, l'autre
lisant 32 (`cog1968/communes_1968_fusion.csv` l. 6384). Aucun acte ne nomme Romegoux, ni pour la
sortir de Saint-Porchaire ni pour l'y remettre, et elle touche cinq communes de Saint-Porchaire
pour une seule de Saint-Savinien. On lit donc 32 : Saint-Porchaire de 1955 à 1985 sans
interruption, les deux lignes de 1968-1973 retirées (gardées dans la trace). Circonscription
`L1701@1945` posée sur 1955-1958 ; la 3ᵉ de 1958 était déjà là, la même pour les deux cantons.

**Dompierre-sur-Mer** (`12013`) **et Périgny** (`26484`), même trou de 1973 à 1985 entre La
Rochelle-Est (1723) et La Rochelle-VIII (1749). `137` cherchait « La Rochelle-VI II » (coquille
de l'OCR pour VIII). Les deux décrets du trou les nomment : 73-655, art. 2 (JO du 17 juillet 1973,
`JORF_19730717_164_col.txt` l. 1303-1334) met Dompierre dans La Rochelle-II et Périgny dans
La Rochelle-IV, unités 1724 et 1742 d'après les ancres des fractions (`coupes_ville.csv`,
17300-1973) ; 82-26 (JO du 16 janvier 1982, l. 1086-1094) les met toutes deux dans La Rochelle-V
(1744), avec Esnandes, Marsilly, Saint-Xandre et Puilboreau, que la base y met déjà.

`sql/187_romegoux_dompierre_perigny.sql` (numéroté 187 : `186` pris le même jour par Marseille)
pose 8 périodes et en retire 2, gardes à blanc (trous entiers, chaînes fermées, voisines de 1982
dans 1744). Appliqué, rejoué à l'identique ; inscrit dans `rejouer_apres_rebuild.sh` après `186`.
Département 17 à réexporter.

Vu en chemin, et corrigé à la demande d'Adrien (`188`) : de 1973 à 1982, la base gardait pour
les communes rurales autour de La Rochelle les cantons d'avant 1973 (Est = 1723, Ouest = 1724,
reconduits par numéro). Angoulins, Aytré, Châtelaillon-Plage, Lagord et Puilboreau étaient ainsi
dans 1723, qui est La Rochelle-I pour les fractions de la ville et n'a aucune commune. Le décret
73-655 met Lagord et Puilboreau dans II (1724), les trois autres dans IV (1742).
`sql/188_la_rochelle_1973_communes.sql` retire les cinq lignes 1723 sur [1973-09-23, 1982-03-14)
et pose les mêmes périodes dans 1724 ou 1742 ; circonscription inchangée (17-01@1958 partout).
Recette bloquante : au 1er janvier 1975, I et III ne portent que leurs fractions, II porte les huit
communes du décret, IV les quatre. Appliqué, rejoué à l'identique, défait puis réappliqué ;
inscrit après `187`.

Reste dans `p137_reste` pour le 17 : Yves (17483), sans canton de 1941 à 1968, entre
Rochefort-Sud et Rochefort-Nord.

Réexport du 12 décembre : 17 (`export_web.py 17 --partition --role histgis_carte`, log
`build/export_188_2026-12-12.log`) ; code 0, 1 805 s, 184,9 Mo. Dans les fichiers exportés,
Romegoux est à Saint-Porchaire en 1956, 1960, 1970, 1975, 1980 et 1983 (liste de 1945 en 1956,
3ᵉ circonscription ensuite) ; Dompierre et Lagord sont dans 1724, Périgny, Angoulins, Aytré et
Châtelaillon dans 1742 en 1975 et 1980 ; Dompierre et Périgny dans 1744 en 1983. Blancs mesurés
(union des unités contre l'emprise maximale, de 1950 à 2012) : seul Yves reste, 26 km² de 1950 à
1966 ; ensuite, rien au-dessus de 0,2 km² hors un îlot côtier (0,2 km²).

## 13 décembre 2026 — réponses des archives des 10-12 décembre ; Chambéry 1973-2013, Saumur et Arras depuis l'an X

Demande d'Adrien : traiter les dernières réponses des archives municipales et, si elles ne sont pas
satisfaisantes, chercher soi-même les délimitations. Six courriels du 10 au 12 décembre (relevé dans
`docs/demandes_archives_municipales_2026-11.md`, tableau de suivi mis à jour : 47 villes sur 80 ont
répondu). Aucun ne donne de tracé. Aucun courriel envoyé.

- **Aix-en-Provence** (12 décembre) : 1 F 58, plans des quartiers du recensement de 1968, sur place.
  Le texte de 1801 est l'arrêté du 17 frimaire an X (Bulletin des lois n° 158, Gallica
  `bpt6k6515730s`, celui qui a servi pour Arles) : Gallica oppose une vérification anti-robot, non
  contournée ; absent des volumes de Rondonneau d'archive.org. **Page à ouvrir par Adrien.**
- **Toulon** (11 décembre) : renvoi aux plans en ligne **6Fi121 et 6Fi122** (recherche « limites
  cantons » sur archives.toulon.fr). Ce sont les deux plans de 1854 collés le 12 décembre (terrains
  acquis par l'État, Pibou et Barlatier) : la cote est connue, rien de plus. Les régimes de 1964, 1973
  et 1985 ont leurs décrets au disque et restent à tracer.
- **Bailleul** (10 décembre, état civil) : Nord-Est = bureaux 01, 02, 03, 11 ; Sud-Ouest = 04 à 10 et
  12 ; pas d'arrêté listant les rues par bureau. Confirme sans rues `59043-1801`.
- **Chambéry, Arras, Saumur** : réponses génériques ou déjà vues ; tracées sur les textes officiels :

**Chambéry 1973-2013** (`cartes/sorties/decoupes/73065_chambery/`). Décret du 2 août 1973 (JO du 4 août,
`jorf_txt/JORF_19730804_180_col.txt` l. 3267-3310) : Nord, Sud, Sud-Ouest cités l'un par l'autre ;
décret du 23 janvier 1985 (JO du 24, `JORF_19850124_20_col.txt` l. 1389-1407) : le Nord est divisé en
Nord et Est. Lignes A (Nord ou Est / Sud : Boisse-Leclerc … Faubourg-Montmélian, la limite de
1860-1973 reprise), B (Sud / Sud-Ouest : Leclerc, Comte-Vert, Moutarde, Montjay, hôpital, Maché, avenue
de Lyon, chemin de Jacob), C (Nord / Sud-Ouest : avenue de la Boisse, avenue des Landiers, rue Fleming,
pont de La Motte), D en 1985 (Nord / Est : ligne droite depuis Bassens, Piochet, Trolles, Chantemerle,
chemin rural de la Boisse). Lectures : la « rue du Cheminet » et l'« avenue du Bourget-du-Lac » de 1973
n'existent plus ; l'avenue du Bourget-du-Lac est prise pour l'avenue des Landiers (route existante sur
l'orthophoto 1965-1980 ; le nom ne survit que sur la N201), le Cheminet pour la rue Fleming jusqu'au pont
de La Motte, par lesquels le décret de 1985 fait passer la limite ouest du Nord. L'« avenue Jean-Rostand »
de 1985 est introuvable près de là (allée Jean-Rostand à 1 km). Écrit : 1973-1985 Nord 1 053,8 ha,
Sud-Ouest 770,3 ha (non tiré : la base n'a pas le Sud-Ouest avant 1985, `a_inscrire` n° 40), Sud
292,0 ha ; 1985-2013 Nord 778,8, Sud-Ouest 770,3, Sud 292,0, Est 275,0 ha. Populations légales 2011
par fraction (`dep73.pdf`) : Est 14 293, Nord 13 918 (hors Sonnaz), Sud 13 972, Sud-Ouest 16 254.

**Saumur 1801-1963** (`cartes/sorties/decoupes/49328_saumur/`). Arrêté du 27 brumaire an X, Rondonneau t. 8,
p. 584-585, image lue (`sources/`) : Sud = « la partie de la ville située sur la rive gauche de la Loire,
jusqu'au Pont-Neuf » ; Nord-Est = « les maisons situées sur la droite, en allant du pont de la Croix-Verte
au chemin qui conduit à Vernantes » ; Nord-Ouest = « l'île Poumau », les ponts et la gauche du même
chemin. Le chemin est la rue de Rouen (route droite vers le nord-est sur la carte d'état-major). Lignes
`49328-1801-loire` (rive sud des bras, comme `49328-1`) et `49328-1801-croix-verte` (rue de Rouen, axe
du pont de la Croix-Verte, bras nord jusqu'à sa confluence) : Sud 942,2 ha, Nord-Ouest 191,9 ha,
Nord-Est 133,4 ha. Première limite Nord-Est / Nord-Ouest de Saumur en base.

**Arras 1801-1982** (`cartes/sorties/decoupes/62041_arras/`). Arrêté du 9 brumaire an X, Rondonneau t. 8,
p. 577 : « de la porte de Paris … rues de Paris, de le Pelletier, la place de la Révolution, les rues des
Jongleurs, de Pythagore, de la Julienne, de Lille jusqu'à la porte de ce nom ; nord au premier, sud au
second ». Le décret 82-35 ne divise que le Sud : la limite Nord de 1981 est celle de 1982 (voie ferrée
à l'est de la place Foch, puis Gambetta, Ernestale, place du Théâtre, Jongleurs, Albert-Ier, Méaulens),
et la rue des Jongleurs est dans les deux textes. `62041-1801-nord-sud` reprend cette ligne depuis 1801 :
Nord 114,5 ha, Sud 1 078,1 ha. Contrôle : le Sud touche aussi Dainville, Duisans, Sainte-Catherine, Anzin
(communes du Nord) — c'est ce que dit le décret 82-35. Concordances des noms révolutionnaires non
vérifiées ; voie ferrée (1846) hors des murs sans texte avant 1846.

Écriture en file (`cartes/sorties/_divers/ecrire_2026-12-13.sh` : quatre passes `--sans-rejouer`, puis un seul `98`
sous `appliquer`, log `cartes/sorties/_divers/ecriture_2026-12-13_98.log`) : recette conforme pour 49328, 62041,
73065 ; aucune ERROR. `carte_coupe_ville` contrôlée à 1980 et 1995 (Chambéry), 1900 (Saumur, Arras) :
image `cartes/sorties/_divers/controle_2026-12-13.png`. Logements BD TOPO par canton de Chambéry en 1995 contre
populations légales 2011 : Nord 18,4 % / 23,8 %, Sud 30,5 % / 23,9 %, Sud-Ouest 25,5 % / 27,8 %, Est
25,7 % / 24,5 %. L'écart du Sud (centre ancien, petits logements) et du Nord n'est pas tranché par cette
mesure : la ligne Nord-Est / Sud est celle de 1860-1973, la moins douteuse. Tables `public.chy_bat` et
`public.sm_eau` supprimées. Départements 49, 62 et 73 à réexporter. Rien de commité.

## 13 décembre 2026 — Arles avant 1870, Aix en 2012 (`99`, `193`)

Signalé par Adrien : « il y a un trou dans Arles de 1815-1870, il manque les cantons de Marseille
à partir de 1970 et Aix-en-Provence Nord-Est n'a pas de circonscription en 2012 ». Mesuré sur
l'export du 12 décembre (`dep/13`), union des unités contre l'emprise maximale, par configuration.

**Arles : une mère sans rattachement.** Le blanc fait 56 km² (59,4 dans la base), de 1815 à 1869,
aux cantons comme aux circonscriptions, au sud-est de la commune : le sol de Port-Saint-Louis,
détaché d'Arles en 1904. L'atome-mère 1256 ne vit qu'à partir de 1870 (circo L1301@1870) ; avant,
seules ses fractions `#1303` et `#1304` vivent, et la partition (`84`) les dessine sur le repli
GEOFLA de 2011, la commune d'aujourd'hui. L'ANR donne à Arles 1 030 km² jusqu'en 1904 ; ce que
le repli n'a pas, personne ne le tient. Dès 1870 la mère, vivante, apporte son polygone ANR, et la
règle « mère vivante » de `99` le donne aux fractions. `99` reçoit une règle de plus (motif
`mere_anr`) : une fraction dont la mère est absente de la sortie et pourvue par ANR à la date
reçoit ce polygone, moins tout ce que la sortie donne à d'autres que ses sœurs et moins les
polygones ANR des atomes hors du département. Le sol ajouté n'était à personne : aucun
recouvrement possible. `check_coupe_partition` : Arles découpée sur 1 028,9 km² en 1830 et en
1860 (969,5 avant), recouvrement nul ; `check_partition('1860-12-01', '13')` à 0,000. Avignon
en 1860 passe à 86,1 km² (son ANR), sans recouvrement. La règle joue partout où une mère est
sans rattachement ; indice en 1860 (ANR de la mère hors repli des fractions) : Avignon 22 km²,
Issoudun 9, Saint-Étienne 4, une trentaine de villes entre 1 et 3. Départements à réexporter :
ligne ajoutée à `RESTE_A_FAIRE.md`.

Vu en chemin : le recouvrement de 183 km² sur les cantons du 13 de 1815 à 1981 est Aix-Nord
contre Aix-Sud, que rien ne découpe avant 1982 (lignes de `82-119` seulement). Ligne ajoutée à
`RESTE_A_FAIRE.md`.

**Aix 2012 (`193`).** La fraction d'Aix du canton Nord-Est (`320#1301`) n'avait pas de
circonscription en 2012 : l'ordonnance 2009-935 (tableau n° 1, lue dans le PDF de la Banque des
Territoires) partage le canton. La 11e reçoit la « portion délimitée, au nord, par la voie ferrée
entre le passage à niveau de la Calade et la limite de Venelles, à l'est, par la limite de
Venelles, l'autoroute A51, la route de Sisteron, l'ancienne route des Alpes jusqu'à la limite du
canton Centre », la 14e le reste. Modèle de `191` : deux fractions de circonscription
(`320#12-11`, `320#12-14`), leurs rattachements sur 2012-06-10 – 2013-01-01, et le retrait des
rattachements de `320#1302` et `320#1347` posés par `27` sur la même fenêtre (`p193_retire`) :
gardés, `99` les aurait rangés au niveau circo avec les nouvelles. Lignes `13001-c12-*` dans
`coupes_ville_circo.csv` : les deux limites cantonales de 1982 reprises, et deux lignes tracées
dans la BD TOPO (`cartes/sorties/decoupes/13001_aix-en-provence/2012/`) :
- la voie ferrée Aix-Pertuis, 5 810 m, du croisement avec la D7N (893946, 6277532) — c'est aussi
  le point où la limite du Sud-Ouest croise la voie, ce qui confirme le passage à niveau — au
  contour de Venelles ;
- 3 763 m : la chaussée sud de l'A51 sur 57 m, jusqu'à son croisement avec la route de Sisteron
  juste avant Venelles, la route de Sisteron (D96) vers le sud, puis « l'ancienne route des
  Alpes » prise pour l'artère des Alpes (nom collaboratif BD TOPO), jusqu'à la limite du Centre
  (37 m de raccord). Lire l'A51 jusqu'à l'échangeur de la N296 mettrait dans la 11e une bande
  d'environ 1,2 km sur 100 m entre l'autoroute et la route ; le texte ne cite ni la N296 ni
  l'avenue de raccord.
Cinq ancres, cinq morceaux : 11e = Sud-Ouest 10 939 ha + secteur de Nord-Est 1 566 ha ; 14e =
Centre 389 ha, Nord-Est au nord de la voie ferrée 4 110 ha, à l'est de la route de Sisteron
1 752 ha. Recette de `98` : `13001 circo` conforme (2012-06-10), `13001 canton` inchangé ;
`check_coupe_partition('2012-07-01', '13')` : Aix découpée aux deux niveaux, recouvrement nul.
`193` inscrit avant `98` dans `rejouer_apres_rebuild.sh` et dans `diag_passages`.

**Marseille 1973-2012 : pas fait.** Aucun canton de Marseille en base de 1973 à 1998 ; de 1999 à
2012, le pseudo-canton `1399` porte la ville entière. Il faut les unités (vingt cantons en 1973,
décret 73-812 ; vingt-deux en 1982), leurs fractions et une quarantaine de lignes par régime,
tracées sur les décrets (`jorf_txt/`). Gaudillère s'arrête en 1973 pour les cantons.

Réexport du 13 décembre : 13 (`export_web.py 13 --partition --role histgis_carte`, log
`build/export_193_2026-12-13.log`) ; code 0, 2 772 s, 76,4 Mo. Blancs mesurés sur l'export :
Arles comblée de 1815 à 1869 (Arles-Ouest 614,6 km² en 1860, 556 avant) ; plus aucun blanc de
circonscription en 2012 (Aix : `320#12-11` dans 13-11, `320#12-14` dans 13-14), recouvrement nul.
Restent l'étang de Berre jusqu'en 1991, les îles, et Marseille sur les cantons de 1973 à 1998.

**Aix-en-Provence 1801-1982** (même jour, `cartes/sorties/decoupes/13001_aix-en-provence/1801/`). Adrien a fourni la page
de l'arrêté du 17 frimaire an X (Bulletin des lois n° 158). Nord = « toute la partie de la ville d'Aix et
son territoire située au nord » ; Sud = le territoire « au midi de la route d'Aix à Antibes, et de celle
d'Aix à Avignon », et la ville au midi « de la rue d'Orbitelle, du cours, depuis la fontaine dite de la
Miséricorde jusqu'à la grille de fer de la rue de la Miséricorde, de la rue dite Place Saint-Honoré, des
rues des Baigners, des Boucheries, de la place du Marché, de la rue et place de la Maison-commune, de la
rue du Grand-Horloge, de la place de l'Archevêché, de la rue Notre-Dame, et du boulevard jusqu'à la route
d'Avignon ». Lecture sur la carte d'état-major et la BD TOPO : route d'Antibes = avenue Henri-Malacrida et
cours Gambetta ; rue d'Orbitelle = rue d'Italie ; place Forbin, cours Mirabeau, rue Clémenceau (de la
Miséricorde), place Saint-Honoré, rue des Bagniers, rue Méjanes (Boucheries), place Richelme (Marché),
Hôtel de Ville, rue Gaston-de-Saporta (sous la tour de l'Horloge), rue Jacques-de-la-Roque (Notre-Dame),
boulevard Jean-Jaurès ; route d'Avignon = avenue de Lattre et R.N. 7, reprises de `13001-1`. Ligne
`13001-1801-nord-sud`, 16,1 km, 1801-12-08 → 1982-03-14 : Nord 7 398,8 ha, Sud 11 358,6 ha. Contrôle : le
bout est tombe au point triple Le Tholonet (Nord, 8 m) / Meyreuil (Sud, 16 m). `--ancres-datees` a retiré
les ancres non datées de `320#1301` et `#1302` : remises à la main, datées 1982-03-14 → 2013-01-01,
avant `98`. Concordances des noms de 1801 non vérifiées dans un dictionnaire des rues.

**Saujon dans le collège de Marennes, 1815-1820** (13 décembre, signalé par Adrien). La règle 1815 du 17
reprenait les circonscriptions de 1876 (Saintes-1 + Saintes-2) : Saujon suivait Saintes. Elle porte
maintenant `"deplacer": [(["Saujon"], "Marennes")]` (`circo/regles_1815_1870.py`), et
`composition_1815_1870.csv` la seule ligne changée (CSV non régénéré : `remonte_1815.py --csv` perd les
27 lignes de la Mayenne 1852-1870 ajoutées à la main). En base, `192` reclasse sur place les 14
rattachements des atomes du canton 1736 de `17-Saintes@1815` à `17-Marennes@1815` (trace `p192_trace`) ;
`106` n'est pas rejoué sur le 17, pour ne pas défaire `117`. Reste à voir 1831-1848, où Saujon est
toujours dans la 7ᵉ (Saintes).

Réexport du 13 décembre : 17 (`export_web.py 17 --partition --role histgis_carte`, log
`build/export_192_2026-12-13.log`) ; code 0, 4 735 s (machine chargée), 186,9 Mo. Dans les fichiers
exportés, les 14 atomes de Saujon sont dans `17-Marennes@1815` de 1815 à 1819 et dans `17-02@1820` en 1820.

**Toulon 1973-2013** (même jour, `cartes/sorties/decoupes/83137_toulon/1973/`). Sur le décret 73-771 du 2 août 1973
(JO du 4 août, art. 1er : Toulon-I à IV et VI à IX décrits « par l'axe des voies » ; art. 2 : le 2e canton
devient Toulon-V, sans limites redites). Douze lignes `83137-1973-A` à `-K` et `-R` (la voie ferrée, une
seule voie à travers la gare), 1973-09-23 → 2013-01-01, ancres datées sur `37812#8327` (I) à `#8335` (IX).
Lectures : le V prend par élimination tout ce que les huit autres ne prennent pas, dont l'Arsenal (« au
Sud » des I et II ; enceinte du port militaire de la BD TOPO, raccord droit de 303 m depuis le carrefour
Bon-Rencontre) ; trois voies sans nom BAN (Estienne-d'Orves, Alphonse-Juin, rond-point Bon-Rencontre) ajoutées
dans une copie de la voirie ; « boulevard de l'Eygoutier » introuvable (223 m de rues). Deux départs que le
texte ne donne pas, choisis par la population (IRIS 2012 au prorata des logements BD TOPO contre les
populations légales 2011 par fraction) : la ligne idéale III/IV, orientée à 30° à l'est du nord depuis le
carrefour Bianchi / Samaritaine (dans l'axe du boulevard Bianchi, le IV avait 14 728 habitants pour 10 597),
et le chemin de la Beaucaire prolongé en ligne droite jusqu'à la limite d'Évenos (83053, que j'avais d'abord
cherchée sous 83054 ; vers l'ouest, le III gardait 3 485 habitants du II). Écrit deux fois (la seconde avec
ces deux départs). Aires en 2000 : I 70,1 ha, II 573,9, III 990,2, IV 435,3, V 322,7, VI 297,7, VII 906,4,
VIII 523,0, IX 281,9. La base n'a les neuf fractions que depuis 1998 : 1973-1998 à inscrire (`a_inscrire`
n° 46). Département 83 à réexporter. Rien de commité.

Réexport du 13 décembre (soir) : 83, 73, 62, 49, 13 (`export_web.py <dep> --partition --role histgis_carte`,
en file par `cartes/sorties/_divers/reexport_2026-12-13.sh`, logs `build/export_<dep>_2026-12-13b.log`) ; code 0
partout : 83 en 760 s (80,0 Mo), 73 en 713 s (56,8 Mo), 62 en 2 367 s (126,3 Mo), 49 en 1 375 s
(110,6 Mo), 13 en 1 712 s (76,4 Mo). Une première passe avait échoué faute de `psycopg2` dans le python du
système : l'export se lance avec `~/miniforge3/envs/histgis/bin/python`. Vérifié sur l'export : Toulon en
2000, neuf cantons (I 69,7 ha … IX 282,0 ; commune de l'export 4 472 ha contre 4 408 pour la cible, l'écart
va au V et au VI, côtiers) ; Aix-Nord / Aix-Sud en 1900 ; Saumur trois cantons et Arras deux en 1900 ;
Chambéry quatre en 1995. En 1980, Toulon (III, IV, V) et Chambéry (Nord, Sud) portent encore chacun la
commune entière : trous de la base 1973-1998 et 1973-1985 (`a_inscrire` n° 46 et 40), pas des lignes.
Tableau régénéré : 326 villes (261 faites, 50 partielles), 1 485 lignes.

**Marseille 1973-2013 : les cantons** (13 décembre, demande d'Adrien : « il manque les cantons de
marseille a partir de 1970 », puis « 1973-2012 » ; `cartes/sorties/decoupes/13055_marseille/cantons/`).
Trois régimes, trois fichiers SQL, des lignes de niveau canton dans `coupes_ville.csv`, ancres datées :
- **1973-1982**, décret 73-812 (`jorf_txt/`) : vingt cantons Marseille-I à XX, unités provisoires
  `C13-Marseille-I` … `-XX` et fractions `21387#73-*` (`194`) ; Allauch et Plan-de-Cuques passent de
  `1324` (Marseille-12, mort en 1973) à `1335`. 22 lignes `13055-73-*` (`t73.py`).
- **1982-2004**, décret 82-119 : XIV et XX divisés, six cantons redéfinis (`195`) ; `1399` (cantons
  réunis) ne commence plus qu'en 2004. 29 lignes `13055-82-*`, beaucoup prises aux limites
  d'arrondissement IRIS, que le texte nomme (« en suivant les limites entre les 11e et 12e »).
- **2004-2013**, décret 2003-156 du 27 février 2003, texte collé par Adrien (Légifrance oppose une
  vérification anti-robot ; copie `decret_2003_156.txt`) : vingt-cinq cantons nommés, chacun fait de
  parts d'arrondissement (`196` : unités `C13-Marseille-<nom>`, fractions `21387#04-<code INSEE>`,
  `1399` retiré). 57 lignes `13055-04-*` : les 33 limites d'arrondissement IRIS et 24 partages
  (`t04.py`), 55 ancres pour 25 cantons (îles du Frioul et d'If à Saint-Lambert, Riou à la
  Pointe-Rouge).
Le routeur `route.py` du dossier remplace `trace_mixte()`, qui ne tenait pas sur une ville de cette
taille. Deux fuites entre cantons venaient de bouts de ligne à 1 et 5 mm d'une limite, sans la
toucher : `ST_Snap` ne déplace que des sommets ; les bouts sont maintenant insérés comme sommets
exacts (`colle_bouts`).

Contrôle de 2004 par les populations légales 2011 par canton (INSEE, `dep13`), contre la population
IRIS 2012 répartie au prorata des logements BD TOPO (121 004 bâtiments, téléchargés par tuiles) :
24 cantons sur 25 à ±6 %, 15 à ±2 %. Au prorata des surfaces, Notre-Dame-Limite paraissait court
de 2 400 habitants dans le 14e ; aux logements, −1,1 %. Le contrôle a fait retrouver la « traverse
Fonvert » (Fontvert dans la BD TOPO) : Saint-Just passe de −7,5 % à −3,4 %. Reste Mazargues −7,4 %
/ Sainte-Marguerite +5,8 % : l'IRIS Sévigné-Trioulet (2 887 habitants) comblerait l'écart, mais à
la lettre il est au nord de la ligne (avenue de l'Aviateur-Le-Brix depuis la limite 8|9) ; question
posée à Adrien, note de `13055-04-mz9`. Introuvables : cité Saint-Joseph, rue de la Largarde,
traverse Ratonneau, rue de Charleroi, rue Marie-de-Coulanges, avenue des Aygalades, chemin de la
Rose-à-la-Grave ; la jonction cité des Micocouliers / chemin du Petit-Fontainieu est un segment
droit de 414 m.

`98` sous `appliquer` (deux fois, la seconde après la traverse Fontvert) : `13055 canton` conforme,
aucune ERROR. `carte_coupe_ville('13055', d, 'canton')` : 20 fractions en 1980, 22 en 2000, 25 en
2010, somme des aires égale à l'aire de l'union (23 844,6 ha). `194`, `195`, `196` inscrits avant
`98` dans `rejouer_apres_rebuild.sh` et dans `diag_passages`. Rien de commité.

**Marseille 2004 dans l'export** (14 décembre). Le premier réexport du 13 montrait les vingt-cinq
cantons de 2004-2012 portant chacun la commune entière : `99` refusait la découpe (« aire perdue ou
en trop », 6,54 ha). Il découpe le polygone ANR de la mère à la date (23 953 ha), où un morceau du 16e
(Séon), sans ancre et bordé par la limite 15|16, sortait seul ; `98`, qui juge sur la cible
(23 844,6 ha), était conforme. Le morceau venait de la tête de `vd15` (Littoral, Santi), reprise du
tracé de 1973 : 514 m dans le 16e, tout entier à Verduron en 2004. Elle est retirée (`coupe_vd15()`
de `t04.py`), la ligne part de la limite 15|16 ; deux ancres de Verduron devenues doubles sont
retirées (55 morceaux). Une ancre de plus avait d'abord été essayée : `pose_coupe.py` la refusait
(deux ancres d'une fraction dans un même morceau de la cible), et la chaîne, qui ne testait pas le
code de retour de l'écriture, a rejoué `98` et réexporté sur l'état d'avant : sans dommage, mais
une heure perdue.
Bilan de `99` après correction : 25 fractions et aire rendue égale à l'aire de la commune à chaque
1er juillet de 2004 à 2012 (et 20 en 1975, 22 en 1990). Réexport du 13 : dans chaque tranche
(1973, 1982, 1992, 1999, 2004, 2005), la somme des aires des cantons de Marseille égale l'aire de
leur union. Tableau régénéré (326 villes, 262 faites, 49 partielles). Tables `public.mc_*`
supprimées, `mc_pop` et `mc_cible` gardées en `mc_pop_cible.sql` dans le dossier.

## 14 décembre 2026 — Saint-Martin-de-Crau ; l'étang de Berre sort de la carte (`84`, `197`)

Adrien : « saint martin de crau a des frontières étranges », capture à l'appui (bande étroite
entre Aureille et Eyguières, doigt entre Mouriès et Aureille), et « enlever l'étang de Berre de
1992 à 2012 ».

**Saint-Martin-de-Crau : rien à corriger.** Son polygone ANR (33313, 1925-2020, 215,05 km², un seul
tenant) est identique au contour actuel de l'IGN (ADMIN EXPRESS COG, service WFS de la
Géoplateforme, code 13097) : différence symétrique 0,0003 km². La bande nord jusqu'aux Alpilles
(9,2 km² entre x = 857 000 et 861 000) et le doigt entre Mouriès et Aureille (1,5 km²) y sont,
comme dans GEOFLA 2011. Le contour est étrange, mais c'est le vrai.

**L'étang de Berre.** Le 12 décembre on l'avait vu « blanc jusqu'en 1991 et couvert ensuite ».
Le mécanisme, sur `partition_un_dep(…, '13')` :
- en 1990, l'étang touche la mer par le chenal de Caronte : trou ouvert, pas de face, carte blanche ;
- du 22 mars 1992 au 1er janvier 2013, Martigues (21437#1325, #1350) et Istres (17661#1311,
  #1349) sont en fractions. Une fraction n'a pas d'ANR à elle et tombe sur son repli GEOFLA ;
  celui de Martigues (75,2 km², d'un tenant) enjambe le chenal. L'étang devient une face fermée de
  154,8 km², orpheline, et le comblement (§ e) la donnait d'un bloc à Berre-l'Étang, voisin de
  plus long bord : 198,6 km² dessinés pour 43,8.
En 1995 c'est la seule face comblée du 13 qu'aucun polygone ANR d'aucune date ni aucun polygone
GEOFLA ne couvre ; les suivantes font 0,45 km² et moins, et sont couvertes.

Remède : `84` crée une table `plan_eau` (vide, elle ne change rien) et le § (e) marque `eau` toute
face orpheline dont le point intérieur y tombe ; elle sort du comblement et reste blanche. Une face
qu'un polygone source réclame n'est pas touchée. `sql/197_etang_de_berre.sql` y pose l'étang : la
face même du treillis de 1995, gardée par son aire (154,8 ± 1 km²) et par l'absence de tout polygone
source. `84` et `99` rejoués, `197` appliqué (`build/p197.log`). Partition du 13 : l'étang est blanc
en 1990, 1992-06-01, 2000 et 2012-07-01, Berre-l'Étang à 43,8 km² partout. `197` inscrit dans
`rejouer_apres_rebuild.sh` (après `192`, donc après `84`) et dans `diag_passages`.

Non retenu : donner aux fractions le polygone ANR de leur commune entière, qui suit le chenal et
aurait laissé l'étang ouvert. C'est plus juste, mais cela change le contour de toutes les villes
découpées de France et `99` découpe le polygone net que le treillis rend : à instruire à part.

**Saint-Pierre-d'Oléron dans la circonscription de Marennes, 1928-1940** (14 décembre, signalé par
Adrien : les circonscriptions de 1928-1940 du 17 doivent reprendre celles de 1815). Comparaison canton
par canton entre les collèges de 1817 (`17-*@1815`, Saujon dans Marennes depuis `192`) et les
circonscriptions de 1930 (`U1701@1928` à `U1706@1928`) : les 40 cantons concordent, sauf Saint-Pierre
(1731), rangé dans La Rochelle (`U1702@1928`) alors qu'il est dans Marennes en 1815 et en 1876. `198`
reclasse sur place ses quatre rattachements 1928-1941 (Saint-Denis-d'Oléron, Saint-Georges-d'Oléron,
Saint-Pierre-d'Oléron, La Brée-les-Bains) dans `U1703@1928` (trace `p198_trace`). Ajouté à
`rejouer_apres_rebuild.sh` (après `197`) et à `diag_passages`.

Réexport du 14 décembre : 17 (`export_web.py 17 --partition --role histgis_carte`, Python de
l'environnement conda `histgis`, log `build/export_198_2026-12-14.log`) ; code 0, 2 315 s, 186,9 Mo,
48 configurations de circonscriptions. Dans les fichiers exportés, les quatre atomes du canton de
Saint-Pierre sont dans `U1703@1928` de 1928 à 1940 (`L1701@1870` en 1926-1927, aucune circonscription en
1941) ; Saujon reste dans `17-Marennes@1815` de 1815 à 1819.

Vu au passage, sans correction : La Jard et Colombiers sont dans Saintes-Sud (1735) jusqu'au 10 mars 1985,
puis dans Saintes-Est (1751), conformément au décret 85-128 ; Gaudillère diffère.

## 15 décembre 2026 — Marseille, les quatre circonscriptions de 1876-1885 (`199`)

Signalé par Adrien : « il manque le découpage des circonscriptions de Marseille de 1876 à 1885 ». La
base mettait l'atome entier (21387) dans `U1380@1876` « Marseille (1-2-3-4) ». Source : le plan
1876-1885 de Gaudillère (photo d'Adrien du 14 décembre 2026) et sa légende. Les traits épais
donnent Marseille-1 = 1er + 3e cantons, Marseille-2 = 4e + 6e (avec Allauch et Plan-de-Cuques, déjà
en base), Marseille-3 = 2e + partie urbaine du 5e, Marseille-4 = partie rurale du 5e (avec Aubagne,
La Ciotat, Roquevaire, déjà en base). La loi (JO du 19 décembre 1875, p. 10535) désigne la partie
urbaine par ses bureaux de vote (boulevard Chave, rue d'Oran) ; l'arrêté préfectoral du 12 février
1876 n'a pas été retrouvé. Gaudillère donne « approximativement » la ligne : boulevard Sakakini, rues
Saint-Pierre, A. Blanqui.

Modèle de `189` (découpe à deux niveaux). `sql/199_marseille_circo_1876_1885.sql` crée quatre
fractions de circo `21387#76-1` à `#76-4`, les unités `U1304@1876` Marseille-1 et `U1306@1876`
Marseille-3 (absentes), quatre rattachements 1876-01-01 – 1885-01-01, et retire le rattachement de
la mère à `U1380@1876` sur la fenêtre (gardé dans `p199_retire`). Lignes de niveau circo
(`cartes/coupes_ville_circo.csv`) : les huit limites cantonales de 1801-1886 reprises sous
`13055-c76-…` (même WKT) et `13055-c76-sp`, tracée dans la BD TOPO : 25 m de boulevard Sakakini
depuis le sommet où la limite 4e / 5e le quitte, 711 m de rue Saint-Pierre, 604 m de rue
Auguste-Blanqui jusqu'à la limite du 2e canton (sommets exacts aux deux bouts). La partie urbaine
fait 90,6 ha. Sept ancres datées (une par morceau cantonal, deux pour Marseille-1, -2 et -3).
Essai local de la découpe (raccord et calage de `98`) : sept morceaux ancrés, le reste des îles.
Scripts et images dans `cartes/sorties/decoupes/13055_marseille/circo76/`. `199` inscrit dans
`rejouer_apres_rebuild.sh` (avant `98`, avec `190`-`193`) et dans `diag_passages`.

## 15 décembre 2026 — réponse de Riom ; Belfort 1967-1982 et Poitiers 1982-2013 sur leurs décrets

Demande d'Adrien : « traite les dernières réponses par mail ; si pas d'infos ou de réponse, cherche par toi-même les
frontières des cantons ». Un seul courriel d'archives depuis le 13 : **Riom** (C. Broet, 14 décembre, réf. 2026-218),
négatif. Il renvoie aux listes nominatives de recensement 1872-1936 classées par canton, en ligne aux AD 63, dont le site
oppose une vérification anti-robot (non contournée). Riom reste écrite (`63300-1801`), avec le même doute sur l'extension
nord. Suivi : `docs/demandes_archives_municipales_2026-11.md` (section du 14 décembre) et le tableau xlsx (48 réponses sur
80). Aucun courriel envoyé.

Pour chercher « par soi-même », on a pris les villes partielles du tableau dont le décret dort déjà dans `jorf_txt/`.

**Belfort 1967-1982** (décret 67-672, JO du 10 août 1967). Quatre cantons, la base n'en a que deux (Centre, Est) jusqu'en
1982. Les limites Nord/Centre, Savoureuse et Nord/Ouest de 1982 sont reprises (`90010-1967-NC`, `-CE`, `-NO`). La différence
est le « quartier Hatry » : le Centre est borné « à l'Ouest par les limites du quartier Hatry et la ligne de chemin de fer »,
l'Ouest « à l'Est par la ligne de chemin de fer (jusqu'à la rue Marchal), les limites du quartier Hatry, l'axe du boulevard
du Général-Dubail ». Le quartier est le domaine du fort Hatry, à l'OUEST de la voie, entre l'allée Goldschmidt (la « rue
Marchal » de 1967, qui atteint la voie), la rue Louis-Marchal et la rue du Fort-Hatry. Il va donc à l'Ouest, et le Centre
garde le triangle de 6,2 ha entre le boulevard Dubail et la voie. La ligne `90010-1967-HATRY` (887 m) est montée à la main
sur les tronçons : `trace_mixte` faisait un détour de 181 m. La voie ferrée de 1982 est coupée à la rue Michelet (`-FERS`,
`-FERN`), sinon le triangle restait isolé (premier essai : cinq morceaux). L'autre lecture (Hatry au Centre) pèse 14,5 ha.
Les notes de 1982 disaient le quartier « à l'est de la voie » : c'est faux, et c'est en 1982 que le triangle passe à
l'Ouest-I. Écrit le 1967-09-24 → 1982-03-14, quatre morceaux dont deux sans fraction en base (`--vides-admis 2`). Les ancres
non datées de Nord et Ouest tombent déjà au bon endroit (entrée 264 de `a_inscrire_en_base.md`).

**Poitiers 1982-2013** (décret 82-94, JO du 28 janvier 1982, p. 394-395). Sept cantons, onze limites, la base a les sept
fractions. `trace_mixte` donnait des lignes fausses : le Clain suivi hors de la commune, le boulevard Chasseigne remonté, la
« porte de Paris » prise au premier pont ferroviaire au nord. On a repris le routeur de Marseille
(`cartes/sorties/decoupes/13055_marseille/cantons/route.py`, copié dans `decoupes/86194_poitiers/` avec sa voirie compactée `prep.py`),
script `t82.py`. Repères :
- la porte de Paris (enceinte médiévale, quartier de la gare) est prise au pont ferroviaire sur le Clain, au départ de
  l'avenue de Paris ;
- la passerelle des Quatre-Roues est le tronçon « PAS DES 4 ROUES » ;
- la rue de Marburg est « R DE MARBOURG », absente de la BAN ;
- le canal des Oreillères est le bras nord du Clain, et son confluent est pris à sa tête amont ;
- le prolongement de la rue du Capitaine-Bès est tracé dans l'axe, sur 466 m jusqu'au bord ;
- la gare (au VI) est traversée par un segment droit de 87 m.

Le premier essai est conforme : I 930,6 ha, II 177,7, III 544,1, IV 330,6, V 382,2, VI 337,4, VII 1 543,7. Écrit avec des
ancres datées 1982-2013 (les ancres 1862-1973 de Nord et Sud restent). Le régime de 1973-1982 (décret 73-676, cinq cantons)
reste sans fraction en base.

`98` joué une fois pour les deux villes, après l'export des Bouches-du-Rhône d'une autre session.

**Marseille, les cinq circonscriptions de 1889-1902** (`200`, même jour, à la suite). La base mettait
Marseille entière dans `U1380@1889` « Marseille (1-2-3-4-5) ». Plan 1889-1902 de Gaudillère (photo
d'Adrien) : Marseille-1 = 1er + 3e cantons, Marseille-2 = 4e + partie nord du 5e, Marseille-3 = 2e +
partie sud du 5e, Marseille-4 = 6e + 8e (trait fin entre eux ; communes de l'est déjà en base),
Marseille-5 = 7e (Aubagne, La Ciotat, Roquevaire en base). Cantons de 1886-1901, `21387#1313` à
`#1320`. Partage du 5e selon la légende (arrêté préfectoral du 2 septembre 1889) : rue Bénédit,
boulevards Camille-Flammarion, Cassini, du Jardin-Zoologique, tracé par le routeur de
`decoupes/13055_marseille/cantons/route.py` de la limite 4e / 5e à la limite sud du 5e (1 203 m ; partie sud
92,7 ha). `sql/200_marseille_circo_1889_1902.sql` sur le modèle de `199` : fractions `21387#89-1` à
`#89-5`, unités `U1304@1889` à `U1306@1889`, cinq rattachements 1889-01-01 – 1902-01-01, retrait du
rattachement de la mère (`p200_retire`). Onze lignes `13055-c89-…` (les dix limites cantonales de
1886-1901 et la ligne du 5e), neuf ancres datées. Scripts dans `cartes/sorties/decoupes/13055_marseille/circo89/`.

**Marseille, les six circonscriptions de 1902-1919** (`201`, même jour). La base mettait Marseille
entière dans `U1380@1902` « Marseille (1-2-3-4-5-6) ». Plan 1902-1919 de Gaudillère (p. 161) et sa
légende : huit des douze cantons de 1901 sont partagés (arrêté préfectoral du 9 avril 1902). Lecture :
Marseille-1 = 3e, 1er ouest (cours Belsunce), 4e ouest (rue d'Aix) ; Marseille-2 = 5e, 7e ouest ;
Marseille-3 = 1er et 4e est, 2e nord-est, 6e ouest (Cassini, Jardin-Zoologique), 8e ouest (Dormoy …
Ferrari) ; Marseille-4 = 6e, 7e, 8e est, 12e nord (Valbarelle … Millière) ; Marseille-5 = 11e, 2e
sud-ouest, 10e sud-ouest (D559, Lachamp, De-Lattre, Michelet, Prado) ; Marseille-6 = 9e, 2e sud-est,
10e nord-est, 12e sud. Le 2e est coupé par deux lignes (Berlioz / Dragon / Paradis, puis la rue de Rome
depuis leur carrefour). Deux déductions au 7e : la branche du canal vers Longchamp, absente de la BD
TOPO, est un segment droit de 2,1 km (rue Eugène-Cas → avenue du Merlan) ; le « chemin du Vallon de
la Femme Morte » passe par le point de ce nom de la BD TOPO, puis va droit au point où la limite 7e /
12e atteint le bord, comme le trait du plan. Le « ruisseau de la Gouffonne » est un conduit busé sous
De-Lattre et Michelet. `sql/201_marseille_circo_1902_1919.sql` sur le modèle de `200` ; vingt-deux
lignes `13055-c02-…` (quatorze limites cantonales, bouts des partages insérés comme sommets, et huit
lignes de partage `13055-c02-p…`), vingt et une ancres. Scripts dans
`cartes/sorties/decoupes/13055_marseille/circo02/`. `U1381@1902`, sans nom, portait Allauch et
Plan-de-Cuques de 1902 à 1919 : les deux communes passent à Marseille-4 (`U1307@1902`), comme sur le
plan (décision d'Adrien, 16 décembre 2026 ; bloc à la fin de `201`, les rattachements retirés gardés
dans `p201_retire`). `U1381@1902` est vide.

**Marseille, les huit circonscriptions de 1928-1940** (`202`, 16 décembre 2026). De 1919 à 1927, le
scrutin de liste départemental ne coupe rien. La base mettait Marseille entière dans `U1380@1928`
« Marseille (1-2-3-4-5-6-7-8) ». Plan 1928-1940 de Gaudillère (p. 162) et sa légende : onze des douze
cantons de 1901-1941 sont partagés. Lecture : Marseille-1 = 3e, 1er ouest (Belsunce), 2e nord-ouest
(Fort-Notre-Dame, Corderie), 11e nord (Corse … Vallon-des-Auffes) ; Marseille-2 = 5e nord-est, 7e ouest ;
Marseille-3 = 4e ouest (rue d'Aix), 5e sud-ouest (boulevard National, Magnan, Portail, Caravelle,
ruisseau des Aygalades) ; Marseille-4 = 1er et 4e est, 2e nord-est (Aubagne, Estelle, Grignan, Paradis,
Dragon, Berlioz), 6e et 8e ouest (lignes de 1902 reprises) ; Marseille-5 = 7e est, 12e nord ;
Marseille-6 = 6e et 8e est, 9e nord (Sète, Lauze, Capelette, Jean-Moulin), 12e sud (Dominique … route
d'Allauch) ; Marseille-7 = 2e centre, 10e ouest (Prado, Huveaune, est du parc Borély, Callelongue …
Parangon), 11e sud ; Marseille-8 = 9e sud, 10e est. Déductions dites dans les notes : au 7e, la ligne
droite part du bout nord du chemin de la Commanderie, sur la voie ferrée, et finit par le vallon des
Peyrards au bord ; au 10e, la traverse Parangon s'arrête à 2,7 km de la mer, segment plein sud jusqu'à
la côte ; au 12e, le chemin des Campanules est pris par les allées de la résidence de ce nom, et un
raccord droit de 907 m mène du canal de Marseille à la route d'Allauch ; l'« avenue des Aygalades »
introuvable est remplacée par un raccord de 80 m du ruisseau à la limite 5e / 7e ; la « traverse de la
Redenne » est la traverse de la Redonne. `sql/202_marseille_circo_1928_1940.sql` sur le modèle de
`201` ; vingt-quatre lignes `13055-c28-…` (quatorze limites cantonales, dix lignes de partage
`13055-c28-p…`), vingt-quatre ancres. Scripts dans `cartes/sorties/decoupes/13055_marseille/circo28/`.
`U1381@1928`, sans nom, portait Allauch (1928-1941) et Plan-de-Cuques (1928-1937, puis 1937-1941,
la commune étant détachée d'Allauch en 1937) : les deux communes, qui touchent le 12e nord et le 7e
est, passent à Marseille-5 (`U1308@1928`), périodes gardées (décision d'Adrien, 16 décembre 2026 ;
bloc à la fin de `202`, rattachements retirés dans `p202_retire`). `U1381@1928` est vide.

## 17 décembre 2026 — Lyon : circonscriptions 1852-1863 (`203`) et le reste du n° 279 (`204`)

**Matin (session « Découpe de Lyon »).** Les sept autres régimes cantonaux de Lyon écrits dans la nuit (1801 à
1964-1999, voir `cartes/sorties/decoupes/69123_lyon/ETAT.md`). Puis, à la demande d'Adrien, `203` : les deux
circonscriptions de 1852-1863 (Gaudillère p. 521-522 : le 2e canton coupé par les rues Chenavard, de Brest, Zola),
fractions `20464#52-1` (1re, 1 723 ha) et `#52-2` (2e, 2 713 ha), 18 rattachements de circo des fractions
cantonales retirés sur la fenêtre (`p203_retire`), six lignes `69123-c52-*`, sept ancres. Recette de `98` au niveau
circo : conforme (4 436 ha).

**Soir : `sql/204_lyon_cantons_1815_1973.sql`** (demande d'Adrien : « la suite de Lyon », n° 279 de
`a_inscrire_en_base.md`, points 1 à 4 et circonscriptions 1831-1848).

- **Les trois communes annexées en 1852 avaient disparu avant 1852.** ANR les dessine : Vaise (Cassini 38585,
  339 ha), La Croix-Rousse (11174, 297 ha), La Guillotière (16440, 2 555 ha puis 2 550 ha après 1822). Avec le
  Lyon de 1790 (1 251 ha) elles pavent exactement le Lyon de 1852 : 4 436 ha, différence symétrique nulle, aucun
  recouvrement. Jusqu'ici la carte dessinait à leur place les fractions de Lyon sur leur repli GEOFLA, huit cantons
  superposés sur 4 371 ha, et la recette de `98` disait « fraction sans ancre » (Lyon-7 et 8 dès 1815). Atomes posés
  sur le modèle de `89` (les annexées de Paris), polygones extraits du GeoPackage dans
  `circo/lyon_annexees_1790_1852.csv`. Vaise au 5e canton ; La Guillotière au 1er, puis canton de
  La Guillotière (ordonnance du 24 juillet 1843, unité provisoire `C69-La-Guillotiere`).
- **La Croix-Rousse est coupée entre 3e et 4e cantons** par la ligne A-B (Grande-Rue, place de la Croix-Rousse).
  La coupe est tirée de la découpe de 1852, qui trace déjà cette ligne sur le même sol : 59 ha à l'est (3e), 238 ha
  à l'ouest (4e), une composante chacune (`circo/lyon_croix_rousse_1801.csv`). Ce sont deux fractions `11174#6913` et
  `#6914` **sans atome-mère**, polygones dans `atom_geom_anr` (source `anr+coupe_204`). Une mère dessinée par ANR et
  sans rattachement rendrait la commune entière à chaque moitié (`99`, règle `mere_anr` du 13 décembre). Et la clé
  de découpe d'une annexée, `A` + Cassini, ne tient pas dans `coupe_ville.insee` (char(5)) pour un Cassini à cinq
  chiffres. Écart déclaré dans l'en-tête.
- **Lyon-7 et Lyon-8** ne commencent plus qu'au 22 juin 1854 et au 6 juillet 1862 ; leurs circos d'avant
  (8 rattachements) sont retirées. **`20464#6933`** (part de Lyon au canton de Villeurbanne) va du 22 juin 1854
  au 10 avril 1914, au lieu de 1852-1914 ; son rattachement à la liste de 1848 est retiré. **Le passage au
  régime de 1914 est porté au 10 avril pour les douze fractions** : il était au 1er janvier, alors que les lignes
  `69123-1867-*` valent jusqu'au 10 avril. **Fraction `20464#43-G`** : le canton de La Guillotière dans Lyon,
  1852-01-01 – 1854-06-22, ancre sur la rive gauche.
- **Lyon-1, 5 et 10 de 1941 à 1973** (la carte de 1914 vaut jusqu'en 1964), avec leurs circos : liste
  départementale en 1945-1958 ; en 1958-1973, la 1re pour le 1er et le 10e, la 2e pour le 5e (Gaudillère p. 526,
  comme leurs voisins en base). **Lyon-13** (décret du 28 janvier 1964) : unité provisoire `C69-Lyon-13`, fraction
  `20464#64-13` jusqu'au 1973-09-23. Il est mis dans la 1re circonscription, celle du 12e dont il est tiré.
  Ancres datées 1964-1999.
- **Circonscriptions 1831-1848** (Gaudillère p. 520) : `69-02@1831` et `69-03@1831` créées (la base n'avait que la
  1re, la 4e et la 5e de 1831). 1re = 1er, 2e, La Guillotière (2 877 ha) ; 2e = 3e, 4e, La Croix-Rousse (453 ha) ;
  3e = 5e, 6e, Vaise (1 073 ha).

Bilan : 6 atomes, 4 unités, 37 rattachements posés, 28 modifiés (`p204_modif`), 9 retirés (`p204_retire`). Joué à
blanc, appliqué, puis rejoué sous `appliquer` à l'identique. Trois ancres ajoutées à `coupes_ville_ancres.csv` (le
fichier est en CRLF ; une ligne en LF fait échouer le `\copy` de `98`). `98` rejoué : Lyon passe de « fraction sans
ancre » à **conforme** au niveau canton (6 fractions, 6 morceaux, 1 250,9 ha), le reste de la recette est inchangé
(326 conformes, défauts connus : 29019, 33063, 90010, PQ46, PQ62, PQ69). Partition du 69 à neuf dates (1830 à
1965) : un morceau par canton vivant, La Croix-Rousse 59 + 238 ha, Lyon-13 944 ha en 1965. Comme avant `204`,
Lyon cède une lisière à ses voisines par comblement : 33 ha en 1830 à 31388 et 37122, 96 ha en 1853. Ses
fractions sont dessinées sur leur repli. `204` est inscrit dans `rejouer_apres_rebuild.sh` (après `203`, avant `98`)
et dans `diag_passages.sql`. Sauvegarde des tables touchées avant le passage :
`build/sauvegarde_avant_204_2026-12-17.dump`.

Reste pour Lyon : rien en base de 1973 à 1999 ; les circonscriptions 1863-1870 (cartes seules de Gaudillère, à
relire sur la photo) et 1986 (cantons de 1986 à établir, n° 279 point 5) ; les cartes du 69 à réexporter.

## 17 décembre 2026 (nuit) — Lyon 1973-1999 (`205`) et circonscriptions 1986-2012 (`206`)

Demande d'Adrien : « réexporte les cartes du Rhône et fait la suite des taches ». L'export lancé
d'abord a été arrêté deux fois, la base changeant sous lui ; il est rejoué après `98`.

**Le trou de 1973-1999.** Les treize fractions cantonales de Lyon s'arrêtaient au 1973-09-23 et
rien ne prenait la suite avant les atomes d'arrondissement de 1999 : Lyon était blanche sur la carte
des cantons pendant vingt-cinq ans, et ses cinq circonscriptions de 1973 vides. Aucun texte ne touche
Lyon entre 1964 et 1999 : les trois décrets du Rhône du disque (73-671, 82-66, 85-75) ne nomment que
la banlieue, Gaudillère p. 527 titre « Découpage cantonal depuis 1964 » et sa carte de 1986 a treize
cantons, Wikipédia ne note rien avant la décision du Conseil d'État du 6 janvier 1999. Les codes du
COG de 1999 (6936, 6954, 6955) sont ceux du découpage de 2000, ce qui avait bloqué le n° 279. `205` :
les treize fractions prolongées au 1999-01-01, leurs circos de 1973 au 1986-11-24, un nom pour Lyon-13.
Recette : treize cantons en 1980 et 1990, cinq circos en 1980.

**1986.** La p. 527 redressée (`convert -rotate -90`) se lit : quatre cantons divisés, le 1er par la
voie ferrée, le 5e par Marietton - Observance, le 12e par Feuillat, Maryse-Bastié, Santy, Comtois,
Général-Frère, le 13e par Berthelot, Cazeneuve, Pressensé. La note dit le 13e « entre 1ère et 2ème » :
la carte et Wikipédia disent 1re et 3e. Les côtés viennent des pages Wikipédia des circonscriptions,
qui recopient la loi 86-1197 mais décalent d'un rang plusieurs numéros de cantons ; Légifrance a
refusé la lecture automatique (403) : collation à faire sur le JO. `206` reprend le modèle de Marseille
(`190`) : quatre fractions `20464#86-k`, les cinq arrondissements entiers retirés sur la période (ils
recouvraient les fractions). Lignes : les onze limites cantonales de 1964 reprises telles quelles, et
cinq lignes de partage tracées par le routeur de Lyon (`t1986.py`). Celle du 12e est en deux morceaux,
de part et d'autre du sommet de la limite 12e / 13e où l'avenue Santy la quitte (à 8 m du carrefour de
la rue Maryse-Bastié) ; celle du 13e part du sommet de la même limite à la place du 11-Novembre-1918.
Dix-huit morceaux, conforme en 1990 et en 2005 ; 1re 1 904 ha, 2e 1 148, 3e 748, 4e 991.

**Une règle de `99` essayée puis retirée.** Avant `206`, de 1986 à 1999 les arrondissements I, IV,
V, VI, VII prenaient leurs faces au niveau circo et les fractions cantonales sortaient avec le reste :
une règle « fraction réduite à des restes = union avec les arrondissements » a été écrite et éprouvée
(aucun écart à Marseille, Paris, Lyon 1980). `206` retirant ces rattachements, elle ne servait plus :
`99` est rendu à son état commité.

Sauvegardes : `build/sauvegarde_avant_206_2026-12-17.dump`. Journaux : `build/p205.log`,
`build/p206.log`, `build/98_2026-12-17_p206.log`.

## 18 décembre 2026 — Lyon, circonscriptions 1863-1870 (`207`)

Les deux cartes de Gaudillère (p. 522 « 1863-1869 », p. 523 « 1869-1870 ») n'ont pas de texte. Relues
redressées et agrandies (`convert -crop -rotate -90 -resize 300%`), elles ne coupent aucun canton : les
traits épais suivent les limites cantonales de 1862 et de 1867. La transcription croyait le 2e canton
partagé en 1863 ; agrandie, la carte le met tout entier à la 2e. La 1re de 1863 a deux morceaux (le 1er
canton, au sud du 2e ; le bloc 3e-4e-7e), comme les deux « 1 » de la carte.

| | 1re | 2e | 3e |
|---|---|---|---|
| 1863-1869 | 1er, 3e, 4e, 7e | 2e, 5e, 6e (+ Limonest, Vaugneray) | 8e, part de Villeurbanne |
| 1869-1870 | 1er, 2e, 6e, 8e, part de Villeurbanne (+ Vaugneray) | 3e, 4e, 5e, 7e | — |

La base mettait tout Lyon à la 1re (sauf `#6933`, à la 3e en 1863). Ses communes rurales s'accordaient
déjà avec les cartes. `207` change l'unité de huit rattachements (gardée dans `p207_modif`) et crée
`69-02@1869`. Pas de ligne, pas de `98`. Partition : 1re de 1865, 984 ha en deux morceaux ; 2e de 1869,
1 315 ha d'un tenant ; aucun recouvrement. Export du Rhône rejoué.

## 18 décembre 2026 — Caen, Est / Ouest de 1815 à 1967 (`14118-0`)

Six plans de Caen envoyés par Adrien (`~/Téléchargements/5 Fi *.jpg`, `5FI*.jpg`). Le 5 Fi 948 (début du
XIXe s.) écrit « Caen Ouest » et « Caen Est » sans trait. Les 5FI872 et 5FI873 sont des croquis des 4
cantons de 1967 et des 6 cantons de 1973, avec les populations. Le 5 Fi 854 est le plan imprimé des 6
cantons du décret du 2 août 1973, et le 5 Fi 863 le « nouveau découpage en 10 cantons » de 1982. Ces
trois régimes étaient déjà tracés sur les décrets : ces plans ne servent que de contrôle (section suivante).

Le 5 Fi 294, un cadastre au 1/10 000 d'entre 1934 et 1952 (Venoix y est encore commune), porte la
« limite de Canton » en tirets : c'est la limite Est / Ouest qui manquait. Le château, la Prairie et le
faubourg Saint-Julien sont à l'Ouest ; le Vaugueux, Saint-Gilles et Vaucelles à l'Est. Le plan a été
recalé par une affine sur six points (résidus de 17 à 67 m), le trait numérisé, puis suivi dans les
tronçons BD TOPO (méthode de Roubaix). L'ancien CD 22 correspond à l'avenue Maréchal-Montgomery et à la
rue des Roquemonts, le cours Sadi-Carnot au cours Général-de-Gaulle. Deux passages sont repris du trait
faute de voie : 470 m sous l'échangeur de la N814, et le fossé est du château (à 30 m). La découpe est
CONFORME avant et après l'annexion de Venoix. Accord IRIS : 68,7 %. Dossier :
`cartes/sorties/decoupes/14118_caen/1815/`.

## 18 décembre 2026 — Caen, lignes de 1967 à 1982 contrôlées sur les plans 5 Fi 854 et 5 Fi 863

J'ai recalé les deux plans imprimés à 10 m près. Le premier calage de 5 Fi 854, une similitude sur
le château et le stade Tocquer, était faux de 100 à 160 m au nord-ouest. `local.py` cale désormais
la voirie BD TOPO sur les routes du plan, fenêtre par fenêtre, puis une affine est ajustée sur
43 fenêtres. Le contrôle s'est fait sur les églises Saint-Julien, Saint-André, Saint-Paul et
Saint-Germain, la prison et les stades. Les croquis 5FI872 (1967) et 5FI873 (1973) ne séparent pas
les cantons des quartiers dans la ville ; ils ne donnent que les populations.

Sur 5 Fi 854, les lignes de 1973 suivent les tirets du plan (distance médiane de 2,5 à 8 m). Le
« nouveau boulevard de Venoix » est bien le boulevard Pompidou. Deux anciens chemins ont été repris :

- le chemin du Val (`14118-6`, 1,8 ha) ;
- le chemin aux Bœufs, au sud du boulevard Raymond-Poincaré (`14118-9`, et `14118-4`, qui est la
  même ligne en 1967, 3,1 ha).

Sur 5 Fi 863, le boulevard du Général-Weygand, introuvable dans la BAN, est le boulevard
Jean-Moulin : 5 Fi 854 écrit « Weygand » sur la voie en projet. `14118-13` passe désormais par
l'ancienne avenue de Courseulles, qui est le chemin du Val, puis par Jean-Moulin jusqu'au
Maréchal-Juin : 40,8 ha changent de canton. `14118-14` s'arrête au carrefour. Les trois passes
étaient CONFORMES à blanc (4, 5 et 9 morceaux) et ont été écrites
(`cartes/sorties/decoupes/14118_caen/reprise/passes.sh`).

Restent sans changement :

- `14118-11` : le plan reste environ 400 m de plus sur le boulevard du Petit-Vallerent avant de
  passer sous le cartouche (9,3 ha), et la suite est cachée ;
- `14118-15`, `-17` et `-19` : 5 Fi 863 y contredit le décret, qui est clair (Saint-Gilles avec le
  canton 4, pas de limite sur la voie ferrée à Vaucelles ni sur le boulevard Lyautey). C'est
  peut-être un projet de découpage.

Relevé complet : `cartes/sorties/decoupes/14118_caen/controle_plans/note.txt`.

## 18 décembre 2026 (soir) — réexport national (`mere_anr`, Rhône, Caen) ; l'outre-mer regardé

Demande d'Adrien : « fait les taches suivantes à faire ».

**Le Rhône avait disparu de la carte.** `cartes/web/donnees/dep/69` n'existait plus : l'export
relancé le matin après `207` (`build/export69_207.log`, vide, 9 h 35) a effacé les fichiers du
département, comme il le fait d'abord, puis s'est arrêté avec la session qui l'avait lancé. Leçon :
un export se lance détaché (`setsid nohup`) et par `export_partition.sh`, qui reprend.

**La règle `mere_anr` (13 décembre) n'était passée que dans six départements** (13, 17, 49, 62, 73,
83, exportés après elle). Indice brut, `sql/diag/diag_mere_anr.sql` (lecture seule,
`build/diag/mere_anr_2026-12-18.log`) : aire ANR d'une mère sans rattachement hors des géométries de
ses fractions, par polygone ANR, au 1er décembre de 1815 à 2012. 85 départements ont au moins une
ville au-dessus de 1 km² ; en tête Arles 1815-1869 (277 km², déjà fait), Feytiat 1968-1972 (24),
Avignon 1815-1869 (22), l'atome 4023 du 62 en 1993-1996 (21), 5135 du 50 en 1973-1976 (20). L'indice
majore (`99` retranche ce que la partition donne aux voisins), mais il suffit à dire que la règle
touche presque tout. D'où un **réexport national** : `build/export_national_2026-12-18.sh`,
91 départements (tous ceux de la métropole sauf les six), `export_partition.sh --refaire --jobs 6`
(reprenable : relancer le script reprend), puis `noms_cog.py` et `fonds_communes.py`. Lancé à
22 h 36, log `build/export_national_2026-12-18.log` et `cartes/web/part_lots.log`.

**L'outre-mer sur la carte** (tâche du § 0 bis, jamais vue pour les DOM). Mesuré sur les fichiers
exportés (shapely, dernière version de chaque commune) puis regardé dans le navigateur :
- 971, 972, 973, 974 : chaque contour de canton et de circonscription est posé sur des limites
  communales (0,00 % du bord à plus de 2 m), couverture 100 %, recouvrement nul ; le contour du
  département coïncide avec l'union des communes. Le `ST_SnapToGrid` en degrés n'a rien décollé.
  Cadrage juste partout. Guadeloupe : 32 communes, sans Saint-Martin ni Saint-Barthélemy (déjà dit
  dans `docs/note_outre_mer.md`).
- 987 : l'aire des circonscriptions est celle des communes à 10⁻⁹ près. Le cadrage tient les
  Marquises et les Australes ; à cette échelle le liseré de circonscription couvre les îles et
  cache leur couleur (rien à corriger sans changer le style). Le sélecteur garde le nom
  « Établissements français de l'Océanie » à toute date, l'en-tête dit bien « Polynésie
  française » après 1957.
- 988 : cadrage juste. Géométries invalides à la source : cinq communes (98802 « too few points »,
  98807, 98808, 98820, 98829 auto-intersections) et une en Polynésie (98757, Marquises) ; le
  navigateur les dessine sans défaut visible.
- 976 : Mayotte dessinée sans couleur, avec son bandeau. **Corrigé** : le panneau latéral lui
  servait le message de la métropole (« le trou cantonal 1941-1998 et l'absence de série avant
  1870 ») ; outre-mer il dit désormais qu'aucun fichier ne range les communes dans leurs cantons ni
  leurs circonscriptions (`cartes/web/index.html`, vérifié dans le navigateur).

**Fin du réexport (19 décembre).** 90 départements écrits dans la nuit (dernier lot, le 69, à 6 h 14).
La **Loire a échoué** : `lwgeom_difference_prec: Operation on mixed SRID geometries (2154 != 0)`
dans la règle `mere_anr` de `99`. Quand rien d'autre que les fractions ne recouvre le polygone ANR
de la mère, le `coalesce` retombait sur un `'GEOMETRYCOLLECTION EMPTY'` sans SRID. Reproduit sur le 42 de
1815 à 1854 (`carte_partition_atome`), seul département touché. Corrigé (`ST_SetSRID(…, 2154)`),
`99` rejoué seul (définitions de fonctions seulement, `build/p99_2026-12-19.log`) ; plus aucun échec
de 1815 à 1855. Le script relancé n'a refait que le 42 (1 914 s), puis `noms_cog.py` et
`fonds_communes.py` : **104 départements** dans `cartes/web/donnees/index.json` (généré le
2026-12-19 06:56), tous postérieurs à la règle hormis les six exportés après elle. Rhône vérifié
dans le navigateur (1865 : 28 cantons, 5 circonscriptions).

## 19 décembre 2026 — restes de l'outre-mer, Seine 1945-1958 (`208`), atomes `S…`, absents de 1870

**Le sélecteur de département suit l'année.** Il prenait le nom de 1900 que calcule l'export
(`nom_dep(…, 1900)`) : la Polynésie restait « Établissements français de l'Océanie » en 2012, et
la métropole avait le même défaut sans que personne l'ait noté (Seine-Inférieure, Seine-et-Oise,
Côtes-du-Nord, Loire-Inférieure à toute date). `dep.noms` portait déjà les plages datées ;
`libellesDeps()` (`cartes/web/index.html`) réécrit les libellés à chaque changement d'année.
Vérifié dans le navigateur : en 1950, « 987 — Établissements français de l'Océanie » ; en 1990,
« Polynésie française », « Seine-Maritime », « Côtes-d'Armor ».

**Les six communes « invalides à la source » ne l'étaient pas.** En base, les six (98757, 98802,
98807, 98808, 98820, 98829) sont valides. L'export les rendait invalides : `ST_MakeValid(
ST_SnapToGrid(g, pas))` donne une forme valide AVANT l'arrondi de `ST_AsGeoJSON`, et le pas du
Pacifique (1 m, `PAS_TRAME_M`) est plus fin que les cinq décimales (~1,1 m) : l'arrondi rapprochait
des sommets jusqu'à l'auto-intersection. Mesuré en base sur les 210 communes : 2 invalides en 987
et 5 en 988 avec l'ancienne écriture ; 2 et 1 avec un simple pas de 10⁻⁵ ; **0 avec
`ST_ReducePrecision(g, 10⁻⁵)`**, qui arrondit sur la grille et rend une forme valide sur elle.
`sql_om_geom` l'emploie désormais, et le pas n'est jamais plus fin que la précision du GeoJSON.
Outre-mer réexporté (7 s) : zéro commune et zéro unité invalide ; dans les DOM, couverture,
recouvrement et bord hors des limites communales restent à 0. En Polynésie, le « 10 % de bord
hors des limites » du 18 décembre disparaît : c'était l'effet des formes invalides sur la mesure.

**`208` — Seine 1945-1958.** `V1945_1958#1` à `#3` s'appelaient « Paris 1e à 3e circonscription »
(nommées par `55` comme toute la série parisienne), `#4` à `#6` « Seine 4e à 6e » (par `88`) : une
seule série départementale de six, sous deux noms. Les trois premières sont renommées « Seine »
(unités et versions, ancien nom dans `p208_trace`). Les autres séries parisiennes gardent
« Paris » : sous la IIIᵉ République et de 1958 à 1967, Paris a sa propre numérotation. `208` est
dans `rejouer_apres_rebuild.sh` (après `207`) et dans `diag_passages.sql` ; diagnostic avant et
après identique hormis sa ligne. Carte 75 réexportée.

**Les atomes `S…` de `21`.** Quinze en base, quatorze sans aucun rattachement : S14612, dix codes
corses (S20044 à S20325), S57766, S69274, S91173 (Congerville). Chacun a un polygone identique
(`ST_Equals`) à celui d'atomes rattachés (S91173 : 37478 et 10150), et ne sert qu'à la
correspondance code → atome de `commune_moderne`. Sans rattachement, ils ne sont jamais dessinés.
Déclarés dans `21` par un commentaire ; les retirer obligerait à refaire `commune_moderne` pour
rien. S29302 (Pont-de-Buis) est rattaché (2914, 29-06, de 1965 à 2012).

**Les absents de la partition de 1870, sans `LIMIT`.** `diag_partition.sql` à 1870-12-01 suivi de la
requête du § 6 de `diag_sans_geometrie.sql`, liste complète (46 min, `build/diag/absents_1870_2026-12-19.log`).
437 atomes vivants absents du résultat, contre 61 le 16 novembre ; mais 379 sont des filles rendues à
leur mère (`partition_a_naitre`, `84` § 4 ter), absentes par construction. Les 58 autres : 52 fractions et
6 entiers, les cinq corses (2A237, 2A294, 2B044, 2B076, 2B151) et **Tancua** (39524, atome 37055), sans
polygone ANR à aucune date, au polygone GEOFLA identique à celui de Morbier (23948), et dans le même
canton (3919) et la même liste (L3901) que lui en 1870. Venaco n'y figure plus. Aucun absent sans
preneur ; l'emprise de la partition hors fractions (548 576 km²) dépasse celle d'ANR de 51 km², ce que
le comblement ajoute. Rien à corriger.

## 19 décembre 2026 (suite) — les blancs de la carte ; `209`, `210` ; les notes du volume de 1954 (`211`)

**Les blancs de la carte, mesurés sur l'export.** Pour chaque département et chaque année, le contour
moins l'union des unités, en projection équirectangulaire locale (pas de `pyproj` dans l'environnement) :
`cartes/blancs_carte.py` → `build/diag/blancs_carte_2026-12-19.csv` (34 967 lignes, 8 min). Le contour est l'union des cantons :
sur la couche des cantons le blanc est donc nul par construction, et la mesure ne vaut que pour les
circonscriptions. Moyenne nationale par décennie (km²) : 52 de 1815 à 1869, 12 à 16 de 1870 à 1939,
**675 et 676 dans les années 1940 et 1950**, 67 dans les années 1960, 282 et 224 dans les années 1970
et 1980, 13 et 15 ensuite, 71 dans les années 2010. Les plages : Indre 1946-1957 (522 km²), Laval et
Mayenne 1815-1869 (fractions, 52 km²), Rhône 1968-1972 (341 km²), les fractions de Strasbourg
(1973-1985), Limoges (1946-1957, 1973-1985), Ajaccio (1978-1985), Nice (1982-1985), Vesly et
Jullouville (1973-1981), Roubaix `#5975`, Cappelle-la-Grande et 59540 (1986-2011), la Corse de
1973 à 1977 (aucun fichier de circonscriptions), Paris (89 km²) et Lyon (62 km²) en 2012.

**`209` — la liste de 1945 en fin de chaîne.** Le blanc des années 1945-1957 venait des cantons
posés après `142` (qui posait la liste départementale) : 59 atomes avaient un canton sans
circonscription. `209` reprend la règle de `142` (canton du département D dans [1945, 1958) →
`L<D>01@1945`, seulement dans les trous) : 73 rattachements, 59 atomes, 29 départements, dont
l'Indre (19, cantons 3612 et 3613). Requête des orphelins 1945-1957 : 0 ligne après. Dernière
étape métropolitaine de `rejouer_apres_rebuild.sh`.

**`210` — Saint-Lucien (76601).** L'un des deux « sans relais » du § 8 : canton d'Argueil (7601)
jusqu'au 1955-01-01, puis rien jusqu'à son absorption en 1973. Le recensement de 1954 la lit dans
le canton 01 ; l'absorbante, Sigy-en-Bray, est dans 7601 de 1941 à 1992 ; les deux bouts portent
le même canton. Posés : 7601 sur [1955, 1973-06-01), `L7601@1945` jusqu'en 1958, `76-10@1958`
ensuite (celle des quatorze communes du canton en 1965). L'autre « sans relais », **Thouars**, n'a
pas de trou : les fractions `16608#7931` et `#7932` couvrent la ville depuis 1973 ; 0,93 km² du
polygone ANR de 1885 tombe hors d'elles, en liserés tenus par des voisines, presque toutes des
mêmes cantons.

**Paris et Lyon en 2012.** Seules sont posées les circonscriptions de l'ordonnance 2009-935 qui
prennent des arrondissements entiers : treize arrondissements de Paris, les 2ᵉ, 3ᵉ, 7ᵉ, 8ᵉ et 9ᵉ
de Lyon et Saint-Priest (partagée entre 69-13 et 69-14) sont blancs en 2012. Il faut le texte de
l'ordonnance (tableau par voies) et le tracé : inscrit au RESTE.

**Les notes de bas de page du volume de 1954 (`211`).** Les 176 renvois « par décret / arrêté du … »
de `cog1954/ocr_brut` relus : la plupart sont des sections passées d'une commune à l'autre ou des
noms changés. 64 sont des transferts de canton, relevés à la main dans
`cog1954/notes_transferts_1954.csv` (page, date, commune, canton de départ et d'arrivée) ; sept
créations ou réorganisations de cantons s'y ajoutent (Tende 1951, Brive Nord / Sud 1951, chefs-lieux
Utelle → Lantosque, Gorze → Ars-sur-Moselle, Landser → Sierentz, Lens-Ouest → Liévin ; Tuchan,
La Haye-Pesnel, Crèvecœur-le-Grand changent d'arrondissement). Confrontés à la frise de la base
(`build/diag/notes_1954_confrontees.csv`) :
- **32 déjà en base**, presque toujours quelques jours après le décret (parution au JO estimée par
  `cantons/transferts_tables_jo.csv`). Écarts à regarder : Samoussy (base 1948-04-30, décret du
  6 décembre 1948), Luxé (1949-01-17 ; 7 février 1949) et Saint-Aubin-Épinay (1951-04-13 ;
  20 avril 1951), où la base bascule **avant** le décret ; Cheylard-l'Évêque (1952-01-02 ; l'OCR lit
  « 12 mai 1952 », la table du JO le met page 12, donc en janvier) ; Équilly (1949-10-08 ; 14 mai
  1949) et Missy-aux-Bois (1950-10-09 ; 4 août 1950), en retard de mois ; Senneville-sur-Fécamp, que
  `164` fait basculer au jalon du 1955-01-01 pour un décret du 24 août 1953.
- **28 tombent dans les trous de `137`** : le canton de départ s'arrête au 1941-01-01, celui
  d'arrivée reprend en 1954, 1968, 1972 ou 1985. Le décret est l'acte, le canton d'arrivée est celui
  du bord droit : **`211`** pose le canton de départ sur [1941, décret), le canton d'arrivée de là au
  bord droit (REFUS s'il n'est pas le même), la liste de 1945, et sur la part postérieure à 1958 la
  circonscription que portent tous les autres atomes du canton au début et à la fin. 51 cantons et
  60 circonscriptions sur 27 atomes ; Carpiquet (le « Caen 2e canton » de la table du JO) entre dans
  Caen-Ouest au bord gauche de la base, le 1947-11-21. Atomes qui avaient un canton en 1940 et pas
  en 1950 : 156 avant, 129 après.
- Hors de `211` : Arthenas (39), Dossenheim-sur-Zinsel et Neuwiller-lès-Saverne (67), date du
  décret illisible ; le bord gauche de Blonville-sur-Mer et Tourgéville (14), que le décret dit à
  Dozulé quand la base les met à Pont-l'Évêque jusqu'en 1941 (seul le côté Trouville est posé) ;
  Sainte-Suzanne-en-Bauptois et Zollingen, introuvables dans `noms_geofla`.

`209`, `210`, `211` sont dans `rejouer_apres_rebuild.sh` (210, 211, puis 209) et dans
`diag_passages.sql` ; diagnostic avant et après chacun identique hormis sa ligne. Réexport détaché :
les 30 départements de `209` (`build/export_209_2026-12-19.sh`), puis, à sa suite, les 16 de `211`
(`build/export_211_2026-12-19.sh`).

## 19 décembre 2026 (fin) — `sql/` réuni en quinze fichiers de chantier

189 fichiers `NNN_*.sql` à la racine de `sql/`, c'était trop. Ils sont réunis en
15 fichiers par chantier (`socle`, `communes`, `recensements`, `cantons`,
`trous_reports`, `circo_1986_2012`, `circo_1945_1986`, `avant_1945`, `paris`,
`seine_idf`, `marseille`, `lyon`, `villes`, `anr`, `outremer`). Chaque ancien
fichier est devenu une section `§ NNN`, au texte inchangé, que l'on joue seule
par `-v etape=NNN` ; sans étape, ou avec une étape inconnue, le fichier refuse
de partir. Les numéros, les traces `pNNN_trace` et ce journal restent donc
valables. La table ancien fichier → section est dans `sql/CORRESPONDANCE.md`.
Les six fichiers de lecture seule hors chaîne (`08`, `09`, `10`, `36`, `83`,
`94`) sont passés dans `sql/diag/`.

`rejouer_apres_rebuild.sh` garde son ordre, ses drapeaux et ses transactions :
seul le nom du fichier change, et `-v etape=NNN` s'ajoute. Les bancs
(`sql/bancs/`), `pose_coupe.py`, `tableau_villes.py` et le skill
`decoupe-ville` suivent. Les valeurs écrites en base qui citaient un nom de
fichier (colonnes de provenance : `'82_anr_geom.sql'`…) sont gardées telles
quelles, pour que la base ne change pas.

**Vérifié en jouant les deux chaînes**, l'ancienne et la fusionnée, dans deux
bases d'essai : mêmes 152 étapes, même arrêt, 231 tables sur 235 identiques à
l'octet ; les quatre autres ne diffèrent que par les `membership_id` générés et
par la numérotation des grappes de `p96_grappe`, qui sont les mêmes ensembles.
Les sections non atteintes ont été contrôlées sur le texte : chacune est
identique à son ancien fichier, aux commentaires et messages près.

**L'ancienne chaîne ne va plus au bout**, et c'est antérieur à la fusion :
`112_villes_date_du_decret` refuse de poser 22 rattachements (« POSE : 22
appartenance(s) occupent déjà une période à poser »). La base de travail a
donc été construite en partie à la main au-delà de `112`. Reste à trouver quel
fichier, joué après coup, occupe ces périodes avant `112` dans l'ordre du
script.

Deux visées de `histgis` en dur empêchaient de reconstruire ailleurs que dans
la base de travail : le `ogr2ogr` de `170` dans `rejouer_apres_rebuild.sh`, et
`cartes/recupere_iris.py`, qui suit désormais `PGDATABASE`.

## 19 décembre 2026 (nuit) — la chaîne va de nouveau au bout

`rebuild.sh` puis `rejouer_apres_rebuild.sh`, de zéro, dans une base d'essai :
**`FIN rc=0`**, 262 étapes, 79 minutes (dont 45 pour `98`, presque toutes dans
sa recette 5 a). Seuls `32` et `135` sont sautés, faute de leurs fichiers
externes, comme le script le prévoit.

**La cause commune.** Le 29 novembre, `cantons/acte_sans_effet.csv` a reçu trois
actes (Aube 1987, Aveyron 1987, Mayenne 1989). `79`, qui reporte en arrière
les cantons de 1999, ne s'arrête plus à eux : il remonte jusqu'au dernier acte
qui compte, souvent le 1985-03-10 ou le 1982-03-14, au lieu de 1988 ou 1992.
Les étapes écrites après coup sur la base de travail, où `79` s'arrêtait
encore en 1988, trouvaient donc déjà posé, au même canton, ce qu'elles
voulaient poser, ou ne trouvaient plus la ligne exacte qu'elles visaient.
S'y ajoutent des étapes jouées hors ordre sur la base de travail.

**Les corrections**, chacune expliquée en commentaire à son endroit :

- `socle.sql § 03` : nouvelle fonction `rogne_poses(pose, trace)`. Une pose
  que la base porte déjà en partie, au même canton et d'un seul tenant, est
  raccourcie ; si elle est entièrement portée, elle est retirée. Tout autre
  chevauchement reste refusé. Appelée par `112`, `114`, `115`, `116`, `124`
  et `144` (affichage « 0 bis »). Les comptes attendus de `124` (79) et de
  `144` (479) comptent les poses retirées.
- `144` : un reclassement trouve sa ligne même si elle finit plus tôt, pourvu
  que la base porte déjà la suite dans le canton d'arrivée (4 lignes de
  Lot-et-Garonne). Une borne déjà en place compte comme faite (12 lignes de
  Moselle).
- `175` : Vincennes-Ouest ne doit être dans aucun autre canton en 1976-1985.
  L'ancien prérequis exigeait sa ligne de 1976-1994, que `137` ne pose
  qu'après.
- `204` : **deux passages**, comme `189`. Avant `98`, il remet à plus tard
  les 11 rattachements dont l'unité n'existe pas encore (`L6901@1945` de
  `209`, `69-0x@1958` de `113`, `69-0x@1973` de `161`). En fin de chaîne,
  `-v complet=1` pose ce qui manque, sans rien rendre ni refaire.
- `205` est déplacé en fin de chaîne, après `161` et le second passage de
  `204` : c'est l'ordre de la base de travail. `206` ne lit rien de `205`.
- `106` : la boucle des départements oubliait le **12** (Aveyron). Il est
  dans `c15_composition` et dans la base de travail.
- `146`, `155`, `156`, `168`, `179`, `183`, `184`, `186`, `192` : ce que la
  base porte déjà dans la même unité, posé par `113`, `137` ou `106` (qui lit
  désormais les CSV corrigés), compte comme fait. Le garde-fou vérifie le
  résultat attendu plutôt qu'un nombre de trous mesuré un jour donné.
  `156` reclasse en 4e la ligne de Mulhouse-Sud que `137` avait mise en 5e
  contre le JO. `168` rend Sébazac et Concourès symétriques.

**Comparaison avec la base de travail** (couverture en jours par atome, niveau
et unité) : mêmes 39 716 atomes, mêmes 9 703 unités ; 128 clés sur 558 847
diffèrent, moins de 0,01 % des atome-années à chaque niveau. La reconstruction
comble des trous que la base de travail garde (Bas-Rhin 1973-1986, Mayenne
1815-1870…). Ce qu'elle porte en moins tient surtout aux coutures avancées par
`79` (1988 ou 1992 → 1985 ou 1982 : Moselle, Bas-Rhin, Lot-et-Garonne). Restent
**six écarts antérieurs, venus de retouches manuelles de la base de travail**,
à trancher :

- Allauch (447) et Plan-de-Cuques (27027) : 1335 dès 1973 en base de travail,
  1324 jusqu'en 1992 dans la chaîne (`194`) ; Allauch en 13-02@1831 contre
  13-03@1831 ;
- Var, 24478, 28253, 29606 : 8313 jusqu'en 1998 contre 8337 dès 1973 ;
- PQ61 : `Q1928_1940#1/16` de 1928 à 1941, absent de la chaîne ;
- Lyon (20464) : canton 6999 et `L6901@1945` en 1954, absents de la chaîne ;
- 40231#9448 et 40749#9439 : circonscription de 1976 à 1985, absente de la
  chaîne ;
- Manche, 22265 : canton 5013 de 1984 à 1999, absent de la chaîne.

**Pour la base de travail** : rejouer `socle.sql § 03` (`-v etape=03`, crée
`rogne_poses`) avant tout rejeu de `112`, `114`, `115`, `116`, `124` ou `144`.

## 19 décembre 2026 (soir) — les départements divisés de 1945-1958 (`212`)

Adrien : « il manque le découpage des circonscriptions de 1945 à 1958 pour les
Bouches-du-Rhône », puis « et pour les autres départements aussi ». `122`, `142`
et `209` posent une liste par département ; or ceux qui avaient plus de neuf
sièges étaient divisés en circonscriptions de trois à neuf sièges. La carte
n'avait pas de blanc : elle avait une seule liste là où il y en avait deux ou
trois.

**Sources lues.** Wikipédia seulement, faute de mieux : *Première* et
*Deuxième circonscription des Bouches-du-Rhône (1945-1958)* (« l'arrondissement
de Marseille moins le canton de Roquevaire », neuf sièges ; « l'arrondissement
d'Arles, l'arrondissement d'Aix-en-Provence et le canton de Roquevaire »,
quatre sièges ; les deux citent l'ordonnance du 17 août 1945) et la *Liste des
circonscriptions législatives du Nord* (trois circonscriptions par cantons, qui
sont exactement les arrondissements de Dunkerque, de Lille, et d'Avesnes,
Cambrai, Douai, Valenciennes ; Marcq-en-Barœul et Roubaix-Centre, cantons
postérieurs, sont sans objet en 1945). Aucune page lisible ne donne les autres
départements ; Légifrance n'a de la loi 46-2151 que le scan du JO du
8 octobre 1946 (22,9 Mo), non téléchargé.

**`212`** lit `circo/liste_1945_divisions.csv` (département, numéro, canton) :
`L<dep>01@1945` devient « 1re circonscription », `L<dep>0k@1945` est créée sur
ses versions, et chaque rattachement à la première est redistribué selon le
canton de l'atome (modifié en place, pour que les traces de `122`, `142`,
`209` gardent leurs clés ; morceaux insérés si l'atome change de circonscription
dans la fenêtre — aucun ici). Refus si un canton du département n'est pas dans
la table. Résultat : 693 rattachements changés d'unité, 3 unités créées ; en
1950, Bouches-du-Rhône 23 / 109 atomes, Nord 122 / 140 / 420. Aucune part
d'atome sans canton de la table. Rejoué deux fois : identique.

Inscrit dans `rejouer_apres_rebuild.sh` après `205` (donc après `209` et le
second passage de `204`, qui posent encore `L<dep>01@1945`) et dans
`diag_passages.sql`. Réexport : `build/export_212_2026-12-19.sh` (13, 59).

**Le JO, le même soir.** Adrien a téléchargé le scan du JO du 8 octobre 1946
(`sources/JORF/JORF_19461008_235.pdf`, couche texte, `jorf_txt/JORF_19461008_235.txt`).
L'article 3 de la loi 46-2151 : « Chaque département forme une circonscription,
à l'exception des départements des Bouches-du-Rhône, du Nord, du Pas-de-Calais,
du Rhône, de la Seine, de Seine-et-Oise et de Seine-Inférieure », divisés
suivant le tableau annexe n° 1 (p. 8497). Le tableau confirme les lignes du 13
et du 59 et ajoute :
- Pas-de-Calais : 1re Boulogne, Montreuil, Saint-Omer (231 000 inscrits) ;
  2e Arras et Béthune (421 000) ;
- Rhône : 1re la ville de Lyon et les cantons de Villeurbanne, Limonest,
  Neuville (349 000) ; 2e le reste de l'arrondissement de Lyon et
  l'arrondissement de Villefranche (168 000) ;
- Seine-et-Oise : 1re Pontoise et Mantes, plus Argenteuil, Poissy,
  Maisons-Laffitte, Montfort-l'Amaury (423 000) ; 2e Versailles, Rambouillet
  et Corbeil moins ces quatre cantons (430 000) ;
- Seine-Inférieure : 1re Rouen et l'ancien arrondissement de Neufchâtel
  (257 000) ; 2e Le Havre et Dieppe moins l'ancien arrondissement de
  Neufchâtel (228 000).

Le canton est rangé dans son arrondissement de 1954 : la majorité de ses
communes dans `cog1954/communes_1954.csv`, dont le numéro de canton est celui
des unités `DDnn` (vérifié sur le Nord et les Bouches-du-Rhône, nette partout,
le plus faible Argenteuil à 8 sur 12) ; les cantons d'une seule commune (Lyon,
Rouen, Le Havre) par leur nom. Les arrondissements supprimés en 1926 sont
absorbés : Saint-Pol dans Arras, Étampes dans Rambouillet et Corbeil, Yvetot
dans Rouen et Dieppe ; l'ancien arrondissement de Neufchâtel (huit cantons,
tous dans Dieppe en 1954) va à la 1re de Seine-Inférieure.

`212` rejoué sur la table complète : 2 310 rattachements changés d'unité,
7 unités créées, aucun morceau sans canton de la table, aucun atome à canton
sans circonscription en 1945-1957 dans les six départements. En 1950 :
Pas-de-Calais 364 / 546 atomes, Rhône 44 / 236, Seine-Inférieure 368 / 401
(« Seine-Maritime » après le 18 janvier 1955), Seine-et-Oise 369 / 326.
Réexport : `build/export_212b_2026-12-19.sh` (62, 69, 76, 78), à la suite de
celui du 13 et du 59.

**Reste** : l'ordonnance du 17 août 1945, pour les élections d'octobre 1945 et
de juin 1946, n'est pas lue. La base applique le découpage de 1946 dès 1945,
comme elle le fait pour la Seine.

## 20 décembre 2026 — Bué, et le repli « autre departement » (213)

Signalé par Adrien : « Bué disparaît à partir de 1945 ». Bué (Cher, 18039,
atome 6209) n'avait ni canton ni circonscription de 1941 à 1968 — Sancerre
avant, Sancerre après, du blanc entre les deux.

Deux fautes empilées. Sa ligne du recensement de 1954 est illisible côté
population (`p0225` : « Bué. ail 411 … ») et l'extraction l'a écartée : Bué est
un absent de 1954. `97` pose ces absents quand 1940 et 1968 s'accordent et
qu'aucun acte ne nomme la commune — et un acte la nommait : « Bue » du décret
67-672, au canton de Châtenois-les-Forges (Territoire de Belfort), c'est Buc
(90020) lu sans cédille ; le repli « autre departement » de
`cantons/composition_jo.py`, ne trouvant pas Bue dans le 90, l'a donné à Bué,
seule de ce nom en France. Verdict `accord_nomme`, trou laissé.

Les 52 lignes « autre departement » de `acte_composition` relues : 48 justes
(le décret 82-82 sans département, Arthieul 95/78, deux numéros de département
faux dans la ligne), quatre fausses, corrigées dans `composition_jo.csv`, dans la
base, et dans le script (table `RELUS`, pour qu'une régénération ne les
remette pas) : Bue → Buc (90020) ; Saint-Claude (Guadeloupe, 85-131) → 97124 et
non le Jura ; « Rubecourt et Lamecourt » (Sedan-Est, 73-715), une seule commune
des Ardennes, lue en deux : Rubecourt → 08371, Lamecourt sans code (elle allait
à Lamécourt, Oise). Seul Bué en souffrait encore : Rubécourt, Buc, Lamécourt et
Saint-Claude (39) ont leurs rattachements justes.

Les cas semblables, cherchés de trois façons : `diag_communes_muettes.sql`
relancé (194 périodes muettes), les atomes vivants sans canton au recensement
de 1954 (28), les trous dont le canton est le même des deux côtés. Deux ont le
profil de Bué :
- **Essey-les-Ponts** (52192, absorbée par Châteauvillain en 1972) :
  Châteauvillain en 1940 et en 1968 (`178`), absente de 1954 dans
  `communes_1954.csv` mais présente dans l'OCR (`p0525` : canton « 06 »,
  Châteauvillain). `178` n'avait pas comblé, faute de second bout.
- **Sébrazac** (12265) : muette de 1870 à 1882, la commune étant portée par
  l'atome 39194 (Vérières) sans polygone ; `168` n'avait traité que 1815-1870
  et le diagnostic des muets commence en 1919.

`cantons.sql § 213` les pose : canton de 1941 à 1968 (Bué, Essey) ou de 1870 à
1882 (Sébrazac), liste de 1945 et circonscription de 1958 du canton, ou les
circonscriptions de Vérières. 3 cantons, 6 circos, `p213_trace`. Il ne pose
que dans le vide : au prochain rebuild, `97` posera Bué de lui-même.
Diagnostic des muets : 192 périodes après, contre 194.

Laissés exprès, et notés dans l'en-tête de `213` : Mézidon 1985-1992 (`177`,
question ouverte), Changé, Maxéville, Mazingarbe, Chauvincourt (un acte les
place ailleurs, `p120_reste`), les 64 trous de 1955-1958 (transferts de 1954 à
1968 sans date), les villes coupées muettes de 1941 à 1958-1968 (Brest, Annecy,
Amiens, Pau).

Réexport : `build/export_213_2026-12-20.sh` (12, 18, 52).

## 20 décembre 2026 (nuit) — les trous de canton et de circonscription (214, 215, 216)

Demande d'Adrien : « résous les trous de canton/circo ». Mesure à la commune
mère (un trou = une période intérieure sans canton, ou sans circonscription,
entre deux périodes qui en ont), hors trous de structure (circonscriptions
1941-1945, Alsace-Moselle 1871-1919) :

| | trous canton | communes | années | trous circo | communes | années |
|---|---|---|---|---|---|---|
| au départ | 216 | 197 | 3 680 | 198 | 177 | 2 107 |
| après 214 et 215 | 142 | 125 | 2 318 | 84 | 76 | 888 |
| après le premier 216 | 65 | 64 | 934 | 47 | 46 | 438 |
| au matin | 35 | 35 | 591 | 28 | 28 | 288 |
| après les familles Q à V et la règle 4 | 10 | 10 | 181 | 3 | 3 | 46 |
| au soir (familles W à Y, textes de 1986) | **0** | **0** | **0** | **0** | **0** | **0** |

Cinq quartiers de Paris (PQ45, PQ46, PQ61-63) sortaient aussi de la mesure, en
1870-1876 et 1885-1889. Ce ne sont pas des trous : au scrutin de liste, Paris
est porté par ses arrondissements et aucun quartier n'a d'appartenance. Ils
ressortaient parce qu'ils ont un polygone ANR. `214` les avait mis dans leur
canton pour 1885-1889 ; c'est retiré.

**`cantons.sql § 214`** (décrets du disque), étendu : famille A, Caen 1967
(décret 67-668) pour Authie, Épron, Saint-Contest, Cormelles, Fleury-sur-Orne,
Ifs, Mondeville ; Jeumont, décret du 26 mars 1958 (Maubeuge-Sud → Nord). 95
rattachements sur 75 communes. Le rapport des segments déjà occupés comptait
deux fois les segments d'une même unité : jointure faite sur les bornes.

**`trous_reports.sql § 215`** (nouveau) : la circonscription des trous comblés.
Règle 1, avant le 24 novembre 1986 : la circonscription unanime des autres
communes du canton à la date (c'est ce que fait la base : Domarin, l'atome
17666, des communes d'Ardennes suivent leur canton) ; après, plus rien
(Cappelle-la-Grande). Règle 2 : aux fenêtres de scrutin de liste, la liste du
département. Règle 3 (département divisé, 1945-1958) : la liste unanime des
cantons d'avant et d'après le trou. 208 rattachements, 158 communes. À
rejouer après chaque passe de canton : il rend sa trace et repose.

**`cantons.sql § 216`** (nouveau) : 145 rattachements, 53 jalons de canton et
9 circonscriptions corrigés en place (`p216_corrige`, qui garde l'unité
d'avant), 7 lignes coupées (`p216_coupe`, qui garde la fin d'avant). Défait et
rejoué à l'identique. Familles :
- **G. Les renvois des recensements**, lus à l'image : de 1954 (Arthenas,
  Dossenheim, Neuwiller, La Villotte, Villers-sur-Mer, Blonville-sur-Mer,
  Tourgéville, Saint-Julien-sur-Dheune, Sabarros, Sainte-Magnance,
  Pont-d'Ouilly) et de 1968 (Andrézieux-Bouthéon, décret du 18 janvier 1965 ;
  Faux-Vésigneul, 22 mars 1967). Quatre notes de 1954 manquent à
  `notes_transferts_1954.csv`.
- **H. Les lignes de 1954 que l'appariement n'a pas prises** : la trame
  `noms_1954.csv` en a « sans nom » (Bry, Eth, Villereau, Villers-Pol,
  Wargnies-le-Grand et -le-Petit, Yves, Quitteur, Camon).
- **I. Les tables analytiques du JO** : Bischtroff, Wolfskirchen (1961),
  Julliangès, Saint-Victor-sur-Arlanc (1946), Domarin (1964), Belmont, La
  Lanterne (1966), Saint-Genest-Lerpt (1960), Maurens (1981),
  Saint-Martin-de-la-Cluze (1979), Porcieu-Amblagnieu (1984), Cazals (1982),
  Bessac (1970).
- **J. Un défaut d'analyse du recensement de 1954** : un « 1 » isolé décale la
  ligne (« 1 04 1 Sérilhac »). 36 lignes en souffrent ; deux seulement
  touchaient la base (Sérilhac, Bosc-Roger).
- **K. Les jalons mal lus d'un chiffre**, vus à l'image : en 1954, Lamargelle,
  Ceyssac, Hitte, Laboissière ; en 1968, Boisset, Lisle-en-Barrois,
  Vaubecourt, Rauzan, Saint-Christol, Maucourt, Naves, Romagné, Vergaville,
  Ittenheim (la ligne lue était celle d'Ittlenheim), Daumazan-sur-Arize,
  Vivario, Josse, La Mayrand, Monnetay, Quitteur, Yves, Brain-sur-l'Authion,
  Annappes ; et Trélazé, dont la ligne de 1968 était celle de
  Seiches-sur-le-Loir. Ces jalons touchent une période voisine, et `96`, qui
  ne corrige que les jalons isolés, ne les voyait pas. Neuf circonscriptions
  1958-1986 avaient été déduites de ces jalons faux (Vivario, Rauzan, Romagné,
  Sérilhac, Boisset, Brain, Annappes) : remises à celle des autres communes du
  canton corrigé.
- **L. La composition d'un décret que la base porte déjà pour les voisines** :
  Roncourt, Eybens, Échirolles, Laxou, Lebetain.
- **M. Hautmont.** Le décret du 26 mars 1958 (JO du 27, p. 3009) crée le
  canton avec cinq communes de Maubeuge-Nord et Neuf-Mesnil, de Bavay ; la
  base ne l'ouvrait qu'en 1968. Leurs lignes 1955-1968 sont coupées au décret.
  Boussières-sur-Sambre y entre le 15 novembre 1961. Le même décret dit
  Marpent et Jeumont « dépendant actuellement » de Maubeuge-Sud, comme le
  recensement de 1954 (« 1 45 Murpeni ») : Jeumont posée au Sud de 1941 à
  1954 ; Marpent, au Nord de 1941 à 1968 dans la base, corrigée jusqu'au
  décret.
- **N. Des actes du texte intégral ou des tables du JO**, pour des communes que
  leur canton, qui continue, garde jusqu'à l'acte : Étouvans (décret du Doubs
  de janvier 1982), Crasville et Crosville-la-Vieille (la coquille
  « Crosville » du décret 82-56, rectifiée au JO du 5 février 1982 : la base
  avait mis Crosville-la-Vieille à Louviers-Sud), Plans (ligne de 1968 prise
  pour celle des Plantiers), Brouilh-Monbert (1974), Sérignac-Péboudou
  (1974), Vy-lès-Rupt (1975), Livilliers (1951), Grandchamp,
  Saint-Seurin-de-Cadourne (1956), Vaivre (Vesoul-Ouest, 1973),
  Livry-sur-Seine (Melun-Sud, décret du 28 octobre 1975),
  Chauvincourt-Provemont.
- **O. Des communes rétablies** (tables 1979-1987) : le canton de la commune
  dont elles sortent (Luzy-sur-Marne, La Haie-Traversaine, Mouacourt,
  Desseling, Kolbsheim).
- **P. Le Quesnoy-Ouest.** L'arrêté du 9 pluviôse an X (Rondonneau t. 8, sur
  le disque) lui donne Bry, Eth, Frasnoy, Gommegnies, Jenlain, Maresches,
  Orsinval, Preux-au-Sart, Sepmeries, Villereau, Villers-Pol et les deux
  Wargnies ; le recensement de 1954 aussi. La base les met au Quesnoy-Est
  jusqu'en 1954, et Le Quesnoy-Ouest n'y a que son chef-lieu. Posées à l'Ouest
  pour 1941-1954 (six), corrigées pour les sept autres.

**La suite de `216` (après-midi et soir), familles Q à Y** : 231 rattachements
sur 148 communes, 55 jalons et 9 circonscriptions corrigés, 30 lignes coupées,
7 fractions créées (§ 0 de `216`, géométrie partagée `fraction_cog`, rendues au
rejeu).
- **Q. Rennes et Brest, 1955-1992.** Acigné et Saint-Grégoire (1968 relu à
  l'image), Chantepie et Vern (Rennes-VII → Rennes-Sud-Est, 3546), Gouesnou,
  Bohars, Guilers (Brest-VII, 2944) ; Guipavas et Le Relecq corrigés
  1973-1985. **Règle du 13 octobre appliquée hors de la liste validée** :
  Brest-VII → 2944 et Rennes-VII → 3546.
- **R. Mézidon-Canon 1985-1992** : les six communes à Lisieux-III (1449),
  comme les douze autres de 85-144 ; le doute sur 91-210 vaut pour les 18.
- **S. Des décrets relus qui ne déplacent pas la commune** : Mazingarbe
  1973-1982 (6232, Liévin-Nord : 73-818 ne touche que Nœux et Éleu),
  Duttlenheim 1973-1992 (Molsheim, aucun acte 1973-1990), Méricourt 1973-1985
  (Avion), Idron 1976-1982 (Pau-II-Est).
- **T. Chis et Camon 1941-1954** : le canton du recensement de 1954, aucun acte
  dans les tables 1941-1953.
- **U. Des villes entières pendant le trou** : Castelsarrasin, Thonon,
  Aix-les-Bains, Saint-Avold ; **Anglet** (6442) et **Vénissieux** (6941) par
  la règle du 13 octobre.
- **V. Castelsarrasin 1973-1992** : les fractions de la ligne de 1973.
- **W. Pau, Amiens, Brest (1941-1968), Annecy (1941-1973)** : les décrets de
  1973 remplacent nommément les cantons de 1940, aucun acte entre-temps ; les
  fractions de 1940 continuent.
- **X. Seine-et-Oise 1964, Villeurbanne 1964, Versailles 1964-1994,
  Sarcelles 1968-1976.** Décret du 28 janvier 1964 : Sarcelles
  (Écouen-Lochères / Sarcelles-Centre, la ligne `95585-1964` existe),
  Argenteuil (Nord 7801 / Sud), Versailles en quatre (sur plan) ; décret du
  10 janvier 1964 : Villeurbanne-Nord et -Sud (sur plan) ; décret 67-589 :
  Versailles-Nord, -Sud, -Nord-Ouest, -Ouest jusqu'à 91-222, qui supprime
  l'Ouest en 1992 ; décret 67-593 : « canton de Sarcelles comprenant la
  commune de Sarcelles », sans unité : **règle du 13 octobre**, Sarcelles-Est
  (9523).
- **Y. Le Mans 1967-1982 et Joué-lès-Tours 1982-1985.** Le décret du 8 août
  1967 remplace les trois cantons du Mans par six ; la base gardait les trois
  jusqu'en 1982, **communes rurales comprises** : les 23 communes sont coupées
  au décret et posées dans leur canton de 1967 (codes de 1982 dans l'ordre
  alphabétique : Centre 7219, Est 7220, Nord 7221, Nord-Ouest 7234, Sud 7235,
  Sud-Ouest 7236). Joué : 82-66, Joué-Ville et la part de Ballan-Miré (3731) ;
  Joué-Ville sans unité, **règle du 13 octobre** : Joué-Sud de 1985 (3735).

**`215`, la suite** : règle 4 (la circonscription que la commune garde : mêmes
bords ; ou, dans le régime de 1958, le bord gauche, à défaut le bord droit,
s'il est de 1958), qui prime la règle 1 de 1958 à 1986 (Bohars et Gouesnou
restent à 29-02) ; les fractions (§ 4 quater : la part de leur canton
qu'aucune circonscription ne couvre, coupée aux régimes ; le premier essai
coupait par un multirange, qui fusionne les tranches contiguës et ne coupait
rien) ; les textes (§ 4 quinquies) : **Cappelle-la-Grande et Saint-Pol-sur-Mer
1986, à la 12e du Nord** (loi 86-1197 : « canton de Dunkerque-Ouest, moins la
partie de la commune de Dunkerque située à l'est d'une ligne… », la 13e a « la
partie non comprise dans la douzième » ; texte lu dans la transcription de
Wikipédia, JO du 25 novembre 1986 à collationner). 216 rattachements de
commune et 25 de fraction.

**Ce qui reste** : aucun trou de canton ni de circonscription à la commune
mère (hors trous de structure). Mais :
- **les lignes de coupe** des régimes posés sans ligne (chaque fraction y porte la commune
  entière dans l'export) : tracées l'après-midi pour Joué 1982, Le Mans 1967, Versailles
  1968-2013 et les ancres de Sarcelles 1964 (ci-dessus) ; restent, faute de texte, Argenteuil
  1964, Versailles 1964-1968, Villeurbanne 1964-1985, Pau, Amiens, Brest, Annecy avant 1973 ;
- **les règles du 13 octobre appliquées hors de la liste validée**, à valider :
  Brest-VII, Rennes-VII 1973-1982, Anglet, Vénissieux, Sarcelles 1968-1976,
  Joué-Ville 1982-1985 ; les codes du Mans en 1967 (déduits de l'ordre) ;
- Mézidon et Lisieux-III : 85-144 ou 91-210 ;
- la fraction de Dunkerque du canton 5926 (1986-1994) n'a toujours pas de
  ligne ;
- le décret de 1976 des Yvelines n'est pas sur le disque.

**Après-midi : les lignes des régimes posés par `216`.** Le contrôle de l'export (Le Mans 1967 :
six cantons superposés) a conduit à tracer ce que les textes du disque permettent :
- **Joué-lès-Tours 1982-1985** (décret 82-66) : `37122-1982`, la ligne de 1985 jusqu'au giratoire
  Jean-Jaurès, puis la rue des Martyrs et la voie ferrée jusqu'à la limite de Tours ; Joué-Ville
  2 557 ha, part de Ballan-Miré 688 ha.
- **Le Mans 1967-1982** (décret 67-669, qui confirme les 23 communes rurales posées par `216`) :
  sept lignes `72181-1967-*` ; la Sarthe, la voie ferrée et le détour de la Cité de 1892 repris
  (le détour corrigé par la rue Denfert-Rochereau et la rue Wilbur-Wright), trois limites
  nouvelles (rue Poitevin … avenue Bollée ; rue Gambetta … rue de Beaugé ; Huisne … avenue du
  Docteur-Jean-Mac, D304). Sud 2 167 ha, Nord-Ouest 848, Nord 829, Est 641, Sud-Ouest 503,
  Centre 268.
- **Versailles 1968-1992** (décret 67-594) : cinq lignes `78646-1968-*` ; l'avenue Thiers est
  l'avenue du Général-de-Gaulle, la rue de Tessé du Mans n'existe plus (avenue de Paderborn et
  place des Jacobins). **1992-2013** : le décret 91-222 réunit l'Ouest au Nord-Ouest, quatre
  lignes `78646-1992-*` (aucun décret postérieur sur le disque, à vérifier).
- **Sarcelles 1964-1968** : les ancres de `95585-1964` posées. `98` ne pouvait pas les charger :
  les fractions viennent de `216`, joué après lui. Le § 0 de `216` se joue désormais seul AVANT
  `98` (`-v atomes=1`, nouvelle étape de `rejouer_apres_rebuild.sh`), et le rejeu de `216` ne
  supprime plus ces atomes (la clé étrangère des ancres est en cascade).
- **Le trou que les lignes ont ouvert.** Au Mans en 1970, la carte des circonscriptions ne
  couvrait plus que 1 813 ha sur 5 256 : les circonscriptions de 1958 étaient portées par `#7219`
  à `#7221`, devenues en 1967 les cantons Centre, Est et Nord ; les trois autres morceaux
  n'avaient pas de circonscription. Tant que la ville n'était pas coupée, chaque fraction portait
  la commune entière et le trou ne se voyait pas, ni à la mesure par commune mère. Les
  circonscriptions de 1958 gardent les cantons de 1892 jusqu'en 1986 : modèle à deux niveaux,
  comme Marseille. `216` crée trois fractions de circonscription (`20932#c58-1` à `-3`, § 0,
  donc avant `98`), coupe au 8 août 1967 les circonscriptions de `#7219` à `#7221` et pose la
  suite jusqu'au 24 novembre 1986 ; lignes `72181-c58-31` à `-33` (celles de 1892) dans
  `coupes_ville_circo.csv`. À Versailles, `99` refusait toute la ville (sept fractions pour
  quatre morceaux) : les anciennes fractions `#7838` à `#7840` portent seules les 5e et 6e
  circonscriptions de 1967-1986 (`seine_idf.sql` § 128, Gaudillère : la limite est la ligne A-D) ;
  elles ont maintenant leurs lignes de niveau circo (`78646-c67-1`, `-2`) et leurs ancres.
- **Les trous de circonscription des villes coupées (nuit, `217`).** Le contrôle qui a trouvé
  Le Mans, étendu à toutes les villes coupées : une fraction a un canton à une date, pas de
  circonscription, et la ville n'a pas de ligne de niveau circo. Vingt villes. Mesuré dans la
  partition des circonscriptions (`carte_partition(date, 'circo', dep)`) : Strasbourg 1980,
  577 ha couverts sur 7 822 ; Limoges 1980, 1 718 sur 7 966 ; Saint-Étienne 1980, 1 950 ha
  blancs ; Clermont 1982, 1 357 ; Toulouse 2012, 1 239 ; Alleyras 2012, 1 039 ; Bordeaux 1975,
  737 ; Adelans 2012, 659 ; Montpellier 1980, 538 ; Roubaix 1995, 466 ; Angers 1985, 288 ;
  Boulogne 2012, 244 ; Courbevoie 2012, 231 ; Vincennes 1976, 120 ; Forbach 2012, 104. Nice
  1980 et Toulon 1973 sont couvertes, mais superposées. Les circonscriptions de 1958 ne
  bougent pas quand une ville est redécoupée : là où la ville était déjà coupée la veille et
  que `99` l'acceptait, `217` reporte la carte de la veille jusqu'en 1986, à la ligne près
  (Bordeaux et Montpellier 1973, Clermont 1982 : quatorze fractions `c58`, lignes cantonales
  de la veille reprises au niveau circo par `lot_circo_veille/genere.py`, rattachements des
  fractions cantonales retirés sur la fenêtre et gardés). Alleyras, Forbach et Adelans 2012
  sont des oublis : toute la commune et tout le canton dans une seule circonscription de 2009.
  Le reste demande des sources (voir RESTE_A_FAIRE).
- **Vierzon en 1886 (signalé par Adrien).** L'ANR fait naître `39852` le 1er janvier 1886, détaché de
  Vierzon-Village (`39851`, 7 206 → 6 165 ha), mais ses rattachements ne commençaient qu'en 1887 :
  1 040 ha sans canton ni circonscription pendant un an. `216` famille O (canton de Vierzon, 1829) et
  `t216_circo_pose` (liste du Cher, `L1801@1870`) : `215` ne prend que les trous intérieurs, pas ceux
  du début de la vie d'un atome. Contrôle de 1870 à 1941 sur toute la base (ANR sans canton ; canton
  sans circonscription, hors fractions dont la mère la porte) : hors Alsace-Moselle allemande, quartiers
  de Paris en scrutin de liste et Marseille (circonscriptions par arrondissements), c'était le seul.
  Avant 1870, 1 545 périodes d'atome sans canton (1 468 depuis 1815) : chantier à part, non regardé.
- **Saint-Étienne 1969-1973 : les communes annexées restent dans leur canton.** Une annexion ne
  déplace pas les limites de canton (le décret 73-662 nomme encore « l'ancienne commune de
  Saint-Victor-sur-Loire ») : Terrenoire au Nord-Est, Rochetaillée au Sud-Est, Saint-Victor au canton
  de Firminy et en 4e circonscription jusqu'au 23 septembre 1973. Fraction `31635#4208` (`216`, famille
  Z, règle à valider par Adrien), trois ancres sur les lignes déjà tracées `42218-3`, `-4`, `-5`.
  `98` conforme, `99` découpe la ville en 1970 et en 1973 (5 morceaux, aire exacte) ; l'export
  superposait jusque-là cantons et circonscriptions (somme 2,7 et 1,7 fois l'union).
- **Nantes-6 1973-1985 et Angers-Trélazé 1985-1986** : deux fractions sans circonscription au milieu
  du régime de 1958, comblées par le bord (`216`, `t216_circo_pose`) : la 1re pour Nantes-6 (celle que
  la base lui donne en 1985-1986, même unité de canton), la 2e pour Trélazé (celle des deux bords).
  À valider par Adrien.
- **Les plans de Gaudillère (douze pages photographiées par Adrien) : Toulon, Limoges, Nice 1958-1986, Roubaix et
  Boulogne-Billancourt 1986-2012.** Tous à deux niveaux par `217` (fractions de circonscription de la commune, lignes de
  niveau circo, rattachements de circonscription des fractions cantonales retirés sur la fenêtre) :
  Toulon, la veille du décret de 1964 (lignes de 1901 : 1er canton en 4e, les autres en 3e) ; Limoges, la limite
  Ouest (3e) / reste (1re) tracée sur le texte des cantons de 1901, plus l'ancienne limite de Beaune-les-Mines (annexée
  en 1962, canton d'Ambazac, 3e jusqu'en 1986 : 110 ha à l'est de la RN20) ; Nice, la 2e circonscription des cantons de
  1955 (lignes de 1973 et 1919 reprises à l'ouest, Masséna-Gendarmerie tracé, Paillon repris), et la 3e qui n'avait
  aucune fraction (Nice-5 et 6 sans unité) ; Roubaix-Centre entre 8e et 7e (loi 86-1197) ; Boulogne-Sud entre 9e et
  10e de 1986 à 2013 (la base mettait tout le canton en 9e, et rien en 2012). `217` prend désormais des fractions datées
  (`#c86-`, `#c12-`) pour les fenêtres d'après 1986. Textes transcrits dans `a_inscrire_en_base.md` ; photos dans
  `cartes/sorties/decoupes/lot_circo_veille/gaudillere_2026-12-20/`. Strasbourg 1958-1986 aussi (Nord et Sud en 1re, Ouest et Est en
  2e, p. 503) : deux lignes, D-C-E-G-H-A-B du Rhin à Schiltigheim (la limite Sud / Ouest E-G, non décrite, prise sur l'Ill
  d'après le plan ; canal, Victoire-Kehl et canal de la Marne au Rhin repris des lignes de 1962) et I-J (Rhin tortu,
  Ziegelwasser, Corps-de-Garde, Guynemer, puis un segment droit jusqu'à l'entrée sud du port). Les fractions « Saverne »
  et « Truchtersheim » de Strasbourg (1968-1973) perdent leur circonscription sur la fenêtre.
- **Nantes 1968-1973 : une seule famille de fractions (`villes.sql § 219`).** Les cantons de Nantes étaient portés deux
  fois, par `24557#4420`-`#4426` et par `12140#4421`-`#4426` (fractions COG sur l'atome de Doulon) : l'export montrait la
  ville superposée. Adrien a tranché pour 24557 ; les 24 rattachements de 12140 sur la fenêtre sont retirés (trace
  `p219_trace`). Reste Angers 1964-1973 (unité du canton Est), en attente de décision.
- **Saint-Brieuc 1876-1881 : la ville coupée entre ses deux circonscriptions (`circo/partition_ville.csv`, § 123).**
  Adrien : Saint-Brieuc-Nord (`30795#2244`) va à Saint-Brieuc-1 (U2208@1876), Saint-Brieuc-Sud (`#2245`) à
  Saint-Brieuc-2 (U2209@1876), dès 1876 et non plus seulement 1881. La commune entière sort de « Saint-Brieuc (1-2) »
  (U2280@1876, désormais sans appartenance). Rejouer § 123 seul a reposé 31 rattachements que § 217 retire des
  fractions cantonales (Bordeaux, Montpellier, Clermont, Saint-Étienne, Nice, Strasbourg, Roubaix) et refermé le blanc
  laissé exprès à Dunkerque `12297#5926` en 1986-1994 : les uns et l'autre ont été défaits à la main, la base est
  revenue à son état d'avant, Saint-Brieuc mis à part. **Rejouer § 123 sans rejouer § 217 ensuite défait § 217.**
  Réexport du 20 décembre : 22 (`export_web.py 22 --partition --role histgis_carte`, log
  `build/export_22_2026-12-20.log`, code 0, 2 283 s, 209 Mo). Vérifié sur l'export : de 1876 à 1884, Nord en U2208@1876
  et Sud en U2209@1876 ; liste départementale en 1875 et 1886 ; U2207@1928 et U2208@1928 en 1930.
- **Non tracés, faute de texte** : Argenteuil 1964 (texte sans bouts, deux rues disparues, plan
  à demander), Versailles 1964-1968 et Villeurbanne 1964-1985 (« conformément au plan annexé »),
  Pau, Amiens, Brest et Annecy avant 1973 (régimes « sans texte », comme leur période 1815-1941 ;
  à Brest une ligne d'hypothèse, `29019-1801-P`, attend Adrien).

**Erreurs d'avant 1941 vues en passant, laissées** : Le Quesnoy-Ouest
(1815-1941, treize communes au Quesnoy-Est), Jeumont et Marpent (Maubeuge-Nord
jusqu'en 1941 alors que la coupe de 1910 les met au Sud), Blonville et
Tourgéville (Pont-l'Évêque 1872-1941, l'acte de 1949 les dit à Dozulé), Chis
(Pouyastruc, ou Aubarède selon l'an X ?), Camon. Yves 1973-1985 reste à
Rochefort-Nord (posé par `95`), sans fondement depuis, à relire.

`rejouer_apres_rebuild.sh` : 216 après 214, 215 après 212 (comme avant).
`diag_passages.sql` : 214, 215, 216 présents. Sauvegarde :
`build/avant_214bis_2026-12-20.dump`. Réexports :
`build/export_216_2026-12-20.sh` (52 départements) puis
`build/export_216bis_2026-12-20.sh` (23), puis
`build/export_216ter_2026-12-20.sh` (22 départements touchés par Q à Y et `215`).

## 20 décembre 2026 (soir) — la Corse de 1973 à 1976 (`218`)

Signalé par Adrien : « il y a des cantons absents en Corse à partir de 1973 ».
La base couvrait toute l'île (49 cantons de septembre 1973 à mars 1982) ; c'est
la carte qui les perdait, parce que l'export range un canton dans le
département de son code (`unit.dep`) et que la Corse avait deux codages à la
fois. Les cantons antérieurs au décret 73-825 restaient en `20NN` jusqu'au
partage du 1er janvier 1976 (`95`, règle `accord_corse_1976`) ; les douze qu'il
crée (Ajaccio-I à V, Bastia-I à V, Tallano-Scopamène, Figari) portaient
`2A`/`2B` dès 1973. De 1973 à 1975, la carte « Corse » avait 37 cantons et des
trous à Ajaccio, Bastia, dans l'Alta Rocca et à Figari ; la Corse-du-Sud et la
Haute-Corse s'affichaient trois ans avant d'exister, avec 7 et 5 cantons.
Bonifacio restait en `2007` jusqu'en 1982 (sa ligne n'était pas un trou, `95`
ne l'a pas recodée) et en `20-03@1958` jusqu'en 1986 (`161` ne coupe pas une
ligne qui traverse sa fenêtre) : seul sur la carte « Corse » de 1976 à 1985,
absent de la Corse-du-Sud. Chisa (N2B366) n'avait aucun canton de 1973 à 1982 :
`95` l'avait écartée comme fraction.

**`cantons.sql § 218`** (accord d'Adrien pour corriger en base et créer
2063-2070) : les douze cantons de 1973 en `20NN` sur [1973-09-23, 1976-01-01),
32 lignes coupées, fractions d'Ajaccio et de Bastia comprises (leur
identifiant `339#2A01`… ne change pas) ; Bonifacio `2007` > `2A07` au
1976-01-01 et `20-03@1958` > `2A-02@1978` au 1978-01-01 ; Chisa dans 2041 puis
2B41 ; les noms de 1973 sur la version 1973-1976 des seize cantons renommés
(La Porta > Fiumalto-d'Ampugnani…, la « réserve » de `95`). Défait et rejoué à
l'identique. Recette : 49 cantons sous `20` en 1974-1975, 20 et 29 sous `2A`
et `2B` en 1976-1981, aucun code hors de son temps.

**Export** (décision d'Adrien) : `FENETRE_DEP` dans `export_web.py` — la Corse
de 1815 à 1975, la Corse-du-Sud et la Haute-Corse à partir de 1976. Sans elle,
les circonscriptions de 1958 (qui vivent jusqu'en 1978) faisaient servir une
« Corse » en 1976-1977. Ces deux années n'ont donc plus de circonscriptions
nulle part : noté dans `RESTE_A_FAIRE.md`. Réexport de 20, 2A, 2B
(`--partition`, `build/export_corse_218.log`) ; vérifié dans la page : Corse
1974 à 49 cantons sans trou, curseur arrêté en 1975 ; Corse-du-Sud 1977 à 20
cantons avec Bonifacio.

`rejouer_apres_rebuild.sh` : 218 après 217, en dernier. `diag_passages.sql` :
218 présent.

## 21 décembre 2026 (nuit) — les derniers trous de circonscription des villes

- **Toulouse et Courbevoie en 2012** (`217`, deux niveaux, fenêtre 2012-06-10 → 2013-01-01) : l'ordonnance
  2009-935 (projet publié par la Banque des Territoires, déjà lu pour Marseille) donne les deux limites.
  À Toulouse, le canal du Midi coupe le canton IX : la 9e a 71,7 ha à l'ouest, la 3e le reste (axe BD TOPO
  du canal, 4 621 m). Les quinze lignes cantonales sont reprises au niveau circo. À Courbevoie, la limite
  part de Puteaux par la voie de Versailles, puis suit la rue de Bezons, la place Victor-Hugo et la rue
  de l'Abreuvoir jusqu'à Neuilly (1 682 m). La 3e a le nord, la 6e le sud avec La Défense. Pour
  Boulogne, l'ordonnance dit « sans changement » pour les 9e et 10e : la limite de 1986 vaut jusqu'en 2013.
- **Vincennes, Fontenay-sous-Bois et Villejuif de 1976 à 1985** (`villes.sql § 220`) : les six fractions
  cantonales de 1976 sans circonscription prennent celle de 1967 de leur ville, entière dans une seule
  circonscription de 1968 à 1976 (7e pour Vincennes et Fontenay, 1re pour Villejuif). C'est la règle
  « circonscriptions de 1967 faites des cantons de 1967 jusqu'à la loi 86-825 », appliquée sans ligne.
  **À valider par Adrien.**
- **Le même `220`, élargi après l'export du 94** (Villejuif 1976 superposé à 2,19) :
  - dix fractions créées en 1985 avaient leur circonscription de 1967 dès le 1976-03-07, avant leur canton.
    `99` les comptait sans leur trouver de morceau et refusait la ville entière (refus mesuré en 1980 à
    Villejuif, Vincennes et Saint-Maur ; Champigny, Villeneuve-Saint-Georges, Vitry, Alfortville et Créteil ont
    le même défaut, sans mesure avant correction). Leur circonscription commence désormais au 1985-03-10. Villeneuve-Saint-Georges et
    Alfortville, entières dans un canton jusqu'en 1985, reçoivent la circonscription de 1968-1976 sur
    l'atome entier ;
  - `40749#9430` (la part de Vincennes dans Fontenay-sous-Bois-Ouest, 1968-1985) n'avait pas de
    géométrie : elle reçoit celle de sa sœur `#9431` ;
  - la ligne `94076-1976-nord` (Villejuif) est prolongée de 300 m hors de la commune. La géométrie du
    treillis (520,6 ha) dépasse l'ANR de 213 m à son bout ; sans ce prolongement, la découpe de `99` ne
    fermait pas. La découpe de la cible ne change pas.
- **Incident** : le paragraphe 220 a été ajouté à `villes.sql` pendant que `98` le lisait. Le `98` est
  tombé (« relation coupe_OM does not exist »), puis a été rejoué. Le piège est noté dans le skill
  `decoupe-ville`.
- **`villes.sql § 221`** : le même motif dans toute la base. 85 circonscriptions de fractions commençaient
  avant le premier canton de la fraction, dans 37 villes. Dans treize villes qui ont des lignes de canton,
  la circonscription commence désormais au premier canton (23 lignes) : Carcassonne, Lisieux, Brest,
  Cherbourg, Béthune, Boulogne-sur-Mer, Albi, Castres, Hyères, Toulon, Auxerre, Colombes et Argenteuil.
  Essai avant / après dans une transaction annulée : dix passent ; Lisieux, Brest et Toulon passent à
  « aire perdue ou en trop ». Rennes est exclue, car elle perdrait deux circonscriptions (35-01, 35-05). Les
  autres cas sont décrits dans `a_inscrire_en_base.md`.
- **`villes.sql § 222`** : huit villes entières dans un canton, dont la circonscription n'était portée que par
  deux fractions encore sans canton (Thonon-les-Bains 1986-1998 ; Corbeil-Essonnes, Évry, Massy,
  Savigny-sur-Orge, Garges-lès-Gonesse, Cergy 1976-1985 ; Sarcelles 1968-1976). L'atome entier reçoit la
  circonscription (Cergy l'avait déjà), et celle des fractions commence à leur premier canton.
- **`villes.sql § 223`** : Toulon de 1973 à 1998. Les cantons I, II et VI à IX du décret 73-771 n'avaient
  leur fraction en base qu'à partir de 1998, alors que les lignes et les neuf ancres de 1973 étaient déjà
  posées. Les six fractions reçoivent leur canton du 1973-09-23 au 1998-03-15. Toulon sort en 9 morceaux en
  1980 et en 1990. `223` joue avant `221`, d'où Toulon est retirée (douze villes, 19 lignes).
- **Contrôle des recouvrements** (années servies de 1958 à 2012 : intersection
  des unités deux à deux dans les fichiers exportés, seuil 20 ha), départements 11, 14, 29, 31, 50, 62, 74, 81, 83,
  89, 91, 92, 94, 95. Rien en 11, 31, 50, 81, 89, 91, 92, 94 et 95. Restent superposés : Lisieux (cantons 1958-1959
  et 1985-1991, circonscriptions 1958-1959 et 1985 : le 3e canton de 1985, `19690#1449`, n'est en base qu'en 1992),
  Brest (cantons 1958-1967 et 1973-1991, circonscriptions 1986-1991), Caen (cantons 1973-1981), Calais (cantons
  1968-2012, circonscriptions 1986-2011), Annecy (cantons 1958-1972), Toulon (cantons 1964-1972).
- **Marguerittes (30) en 1820-1831 : 1re circonscription du Gard, et non 3e.** Adrien, d'après l'atlas (la photo de la
  planche n'est pas sur le disque, je ne l'ai pas revue). Corrigé dans `circo/regles_1815_1870.py`, dans la ligne de
  `circo/composition_1815_1870.csv`, dans `c15_composition` et sur les 8 atomes du canton (`30-03@1820` →
  `30-01@1820`, rattachements changés sur place, la trace de `106` reste valable). La 1re a 8 cantons, la 3e en a 9.
  Une reconstruction donne le même résultat par `64` puis `106`.
  **Piège : `remonte_1815.py --csv` efface les 27 lignes de la Mayenne 1852-1870**, écrites à la main dans le CSV et
  absentes des règles. Le CSV a donc été corrigé à la ligne, pas régénéré.

---

## 21 décembre 2026 (soir) — Val-de-Reuil avant Val-de-Reuil (`anr.sql § 84`)

Signalé par Adrien : mauvaise superposition vers Incarville et Saint-Étienne-du-Vauvray, années 1820.

- **Ce qu'on voyait** : le contour du canton de Pont-de-l'Arche (2728) posé sur celui de Louviers (2721), 8,9 km²
  en lignes droites, de 1815 à 1940 ; la même chose pour les circonscriptions dont les deux cantons étaient séparés
  (1820-1830). Les polygones communaux, eux, étaient justes.
- **La cause** : `N27701`, Val-de-Reuil, créée en 1981 et reportée en arrière par `socle.sql`. Sa mère a son ANR et
  gagne toutes les faces ; l'atome sortait de la partition sans que `partition_a_naitre` le déclare rendu à la mère
  (elle écarte les `fraction` et exige un ANR, or les atomes `N…` sont marqués fraction et n'en ont pas). L'export
  retombait alors sur son polygone GEOFLA de 2011 dans le contour des unités.
- **La correction** : `partition_a_naitre_parmi` rend aussi les atomes `creation_arriere` (60, plus deux fractions de
  Chamrousse) tant que les polygones ANR de la date couvrent plus de la moitié de leur sol. Pas
  `creation_fille.date_eff` : ANR ampute la mère l'année de l'acte ou l'année d'avant. Là où ANR a un trou
  (Chisa ; Curan et Binos en 1825), la fille reste dessinée. Rendus : 55 en 1825, 57 en 1900, 59 en 1935, 24 en 1950.
- **Posé en base** par `CREATE OR REPLACE` de cette seule fonction (une autre session travaillait sur `98`) ; `99` n'a
  pas à être rejoué.
- **Contrôle**, Eure, 1819, 1820, 1825, 1831, 1870, 1900, 1940, 1985 : recouvrement des unités 0,000 km².
- **Réexporté et installé** le 22 décembre : 27, puis 09 12 13 15 17 26 33 34 35 38 42 44 46 47 51 56 57 59 60 62 65
  71 78 80 81 83 85 91 95 (`build/export_communes_creees_2026-12-22.log`, code 0, 3 h 07 à sept processus) ; 30, 31 et
  32 l'ont été avec la correction par la session de Marguerittes. Superposition due à ces communes, au pire, avant →
  après : Isère 12,0 km² (Chamrousse, circonscriptions 1986-1988), Eure 9,3 (Val-de-Reuil), Ille-et-Vilaine 8,9
  (Pont-Péan), moins de 1 ailleurs → 0, sauf 0,003 dans l'Oise. Mêmes communes, mêmes années servies qu'avant.
  Anciennes versions dans `build/avant_reexport_2026-12-22/` (2,9 Go), à effacer une fois la carte relue.
- **Incident** : `export_web.py` efface le dossier du département AVANT de calculer. Un export de l'Eure coupé au bout
  de dix minutes a laissé la carte sans l'Eure (dossier restauré aussitôt). Exporter avec `--sortie` à part, puis
  remplacer.
- **Toulouse en 1852-1863 : Toulouse-Centre dans la 1re, Nord, Ouest et Sud dans la 2e** (Adrien). C'est la lecture de la
  carte ; la saisie du 25 octobre disait l'inverse et était notée « à revoir ». Corrigé dans
  `circo/regles_1815_1870.py`, `circo/composition_1815_1870.csv` (4 lignes), `circo/partition_ville.csv` (4 lignes),
  `c15_composition` et 36 rattachements des quatre cantons, communes rurales comprises (`31-01@1852` ↔ `31-02@1852`).
- **Cologne (32) en 1815-1820 : collège de Lombez, et non d'Auch** (Adrien, d'après l'atlas). Règles, CSV,
  `c15_composition` et 13 rattachements (`32-Auch@1815` → `32-Lombez@1815`). En 1820-1831 et 1831-1848, Cologne était
  dans la 1re par simple héritage de cette lecture : laissé tel quel, écrit en toutes lettres dans les règles, à relire.
- **Réexport du 22 décembre : 30, 31, 32** (`export_web.py <dep> --partition --role histgis_carte`, logs
  `build/export_30_2026-12-21.log`, `export_31_2026-12-21_1852.log`, `export_32_2026-12-21.log`, code 0). Vérifié dans les
  fichiers exportés : Marguerittes 1820-1830, Toulouse 1852-1862, Cologne 1815-1819.

---

## 22 décembre 2026 — Fin des découpes : les 42 villes qui restaient

Demande d'Adrien : « découpe les villes restantes, cherche des sources si tu n'as pas de texte ». Toutes les villes de la
liste de RESTE_A_FAIRE ont maintenant une ligne pour chaque période où elles ont vraiment plusieurs cantons.

- **Textes trouvés dans le dépôt** : décrets de 1973 à 1991 (`cantons/communes_coupees_1973_1984.csv`, `jorf_txt/`), décrets de
  1955 (Nice) et 1962 (Strasbourg), loi de 1910 (Maubeuge), an X (Rondonneau), Gaudillère.
- **Sources trouvées en ligne** :
  - Strasbourg 1836-1866 : index des rues par canton tiré des recensements, rues limites en rouge (Archives d'Alsace).
    Les limites de 1880 y sont déjà, sauf entre Nord et Ouest, au nord-ouest de la vieille ville ;
  - Annecy 1860 : le Thiou (notice des AD de Haute-Savoie sur FranceArchives) ;
  - Abbeville 1963 : limite récitée par le décret de 2014, contrôlée par la population de 2011 ;
  - Le Havre 1801-1864 : le canton d'Ingouville commence hors les murs ; remparts relevés sur la carte d'état-major.
- **Recensement de 1968** (tableau III, population par canton des villes divisées) : il a servi à choisir entre plusieurs
  limites quand le décret renvoie à un plan non publié (Villeurbanne, Calais, Boulogne, Pau, Amiens, Toulon).
- **Hypothèses**, marquées dans la note de la ligne et réunies dans `cartes/a_inscrire_en_base.md` n° 283.
- **Rien à tracer** à Wattrelos, Boulogne avant 1869, Oloron, Alès, Mulhouse avant 1861, Le Havre avant 1852 : un seul
  canton à ces dates (n° 281). Les onze arrondissements de Paris ont bien leurs lignes `PQnn`.
- **`sql/villes.sql § 224`** : 49 cantons à poser et 12 lignes au mauvais code à retirer. Préparé, essayé à blanc, **non
  joué** : décision d'Adrien.
- **Poitiers** : la ligne de 1862 va jusqu'au 23 septembre 1973 (premières cantonales) au lieu du 13 juillet (décret).
- Dossier de travail et outils : `cartes/sorties/decoupes/lot_fin-2026/` (hors dépôt). 42 remarques ajoutées ou complétées dans
  `cartes/tableau_villes.py`.
- **Contrôles après `98`** (joué à 4 h 29, sans erreur) :
  - 86 périodes nouvelles tirées en base : 76 couvrent la ville entière. Les 10 autres attendent des cantons ; 9 se
    referment avec le § 224, la dernière (Bayonne 1973-1982) demande la fraction de Bayonne-Nord, à créer.
  - Circonscriptions de 1958-1986 : **trous nouveaux** à Reims (1 272 ha) et Chalon (897 ha) en 1985-1986, et à Versailles
    (110 ha) en 1964-1968. **Le § 224 joué seul en ouvrirait dans sept villes** : n° 284.
  - Tableau de suivi régénéré : 306 villes faites (266 avant), 9 partielles sans vraie division, 11 arrondissements de Paris
    couverts par les lignes de quartier.
- **Second contrôle, dans la carte servie (`99`)** : « conforme » dans `98` ne suffisait pas. Une date par régime a été tirée pour toutes les
  villes, soit 588 régimes de plus que les 86 nouveaux. Réparé et rejoué (`build/p98_fin2_2026-12-22.log`, sans erreur) :
  - **Le Havre** n'était découpé dans la carte servie à aucune des dates vues : deux cantons se rejoignaient par le port. Cinq lignes
    `76351-*-port` ; même défaut et même remède à La Rochelle 1982-2013 (`17300-*-port`) ;
  - **six ancres effacées par mes propres écritures** à Montauban (1992-2013) et Villeurbanne (1985-2013), remises et datées ;
  - ancres ajoutées à Tours 1958, Le Mans 1801, Saint-Amand, Calais 1985, Sotteville 1982, Le Havre avant 1888.
- **Préparé, non joué** : lot 2 de `sql/trous_reports.sql § 217` (dix villes à deux niveaux). Essayé avec le § 224 dans une transaction
  annulée : tout se referme de 1958 à 1986 (n° 284). Les refus de `99` qui viennent de la base sont au n° 285.
- **Textes donnés ensuite par Adrien** :
  - **Calais 1887-1985** : loi du 19 mars 1887, qui décrit la limite. Cinq lignes refaites ; la limite des deux anciennes villes vient de l'ANR
    d'avant 1885. Écart avec l'hypothèse d'avant : 76 ha du port ;
  - **Tourcoing** : loi du 20 juillet 1895 au JO. La « rue de la Baille » de Gaudillère est la rue de la Latte (ligne `59599-1` corrigée) ;
    la limite de 1801-1895 devient une déduction appuyée par la loi ;
  - **Mulhouse 1861** : la loi renvoie à un plan non publié ; ses deux listes de communes sont celles de la base. Reste une hypothèse ;
  - **Versailles 1964-1967** : mêmes limites qu'en 1967, d'après Gaudillère.
  - `98` rejoué à 14 h 14 (`build/p98_calais_2026-12-22.log`, sans erreur) ; les quatre villes sont acceptées par `99` à chaque période tirée.
    Départements 59 et 62 réexportés ensuite dans le même dossier (`build/export_decoupes_59_62.log`). Export fini à 16 h 17, sans erreur ;
    il reste les seules superpositions dues à la base : Lille, Douai, Wattrelos, Boulogne (n° 281, 285, 286).
- **Contrôle des fichiers exportés** (1 377 fichiers, recherche des unités superposées) : deux défauts nouveaux, dus à la base, Douai 1986-1993
  et Lyon 1954 (`cartes/a_inscrire_en_base.md` n° 286).
- **Export** des 19 départements qui n'attendent rien (08 16 17 21 37 38 42 54 56 59 60 62 68 69 72 74 79 87 95) lancé vers
  `build/web_decoupes_2026-12-22`, journal `build/export_decoupes_2026-12-22.log`. Les 15 autres (06 14 29 51 57 64 66 67 71 76 78 80 82 83
  86) attendent le lot 2 et le § 224.

## 22 décembre 2026 — réponses des archives du 15 au 18 décembre ; Lunéville et Carpentras corrigées

Demande d'Adrien : traiter les dernières réponses des archives. Cinq courriels (Vienne, Limoges, Caen, Carpentras,
Lunéville), relevés dans `docs/demandes_archives_municipales_2026-11.md` ; 50 villes sur 80 ont répondu. Aucun courriel envoyé.

- **Lunéville** : le plan des bureaux de 2014 porte la limite des cantons. Recalé sur neuf carrefours (4 à 19 m), il
  confirme `54329-1825` sauf au sud-ouest, où la ligne suivait le bras ouest de la Vezouze : 17,1 ha vont au Nord.
  À blanc : Sud 869,5 ha, Nord 786,5 ha.
- **Carpentras** : l'arrêté des bureaux de 2022 suit la limite des circonscriptions, qui est ici celle des cantons
  (`circo/circo_2012.csv` : 8409 en 84-05, 8410 en 84-03). 574 lignes de rues sur 663 ont été appariées à la BAN ; les seuls
  désaccords étaient la route de Monteux et l'avenue du Mont-Ventoux. `84031-1801` y passe désormais (4,3, 0,5 et
  1,4 ha déplacés). À blanc : Nord 2 038,0 ha, Sud 1 752,9 ha.
- **Écrit dans `cartes/coupes_ville.csv` seulement.** L'étape `98` était en cours dans une autre session, avec l'ancien
  fichier : la base et la carte gardent les anciennes lignes jusqu'au prochain `98` et à l'export de 54 et de 84.
- Dossiers : `cartes/sorties/decoupes/54329_luneville/bras_vezouze_2026-12-22/` et `84031_carpentras/arrete_bureaux_2022/`.
- **Cologne (32) en 1820-1831 : 3e circonscription, avec Lombez** (Adrien, 22 décembre). Règles, CSV, `c15_composition`
  et 13 rattachements (`32-01@1820` → `32-03@1820`). Reste en doute : 1831-1848, toujours dans la 1re.

## 22 décembre 2026 — cantons et circonscriptions manquants d'avant 1968 (`sql/cantons.sql § 226` à `230`, `232`)

Demande d'Adrien : avancer sur les tâches « seul » du reste à faire, pendant que l'autre session découpe les villes. Rien n'a été
commité. Chaque section a été essayée (poser, rejouer, défaire : même empreinte de `membership`), puis appliquée sans erreur.
Journaux : `build/p226_2026-12-22.log` à `p232`. Les six sont dans la chaîne et dans `diag_passages.sql`.

- **§ 226, erreurs de canton d'avant 1955** : Le Quesnoy-Ouest rural (13 communes, 1815-1941), Jeumont, Marpent, Blonville,
  Tourgéville, Camon, Yves, et les dates de cinq communes. Circonscriptions manquantes de Laval et Mayenne (1815-1870) et des
  Yvelines (1968). La base était juste pour Saint-Aubin-Épinay et Missy-aux-Bois. Aucun acte trouvé pour Chis.
- **§ 227, Seine 1815-1870** : arrêté du 24 fructidor an IX (Rondonneau, t. 8). Banlieue, communes annexées et Paris (douze cantons
  jusqu'en 1863, vingt ensuite). 7507 s'appelle Nanterre jusqu'au 1er mars 1829. De 1860 à 1862, la carte montre encore les anciens cantons.
- **§ 228, Moselle française 1815-1870** : 27 cantons, 21 circonscriptions, 4 350 rattachements ; ni trou ni superposition.
  **La note « pas de trame de 1870 » était fausse** : les codes 57xx sont réutilisés en 1919 et `unit.nom` ne donne que le second
  nom. Neuf communes sont, faute d'acte daté, dans leur canton de 1870 et non dans celui de l'an X.
- **§ 229** : Villeurbanne, Bron, Vaulx-en-Velin et Vénissieux en Isère jusqu'en 1852 ; Montbéliard et Audincourt de 1816 à 1820 ;
  L'Aubépin, Belmontet, Les Roches-Prémarie.
- **§ 230** : Mulhouse-Nord et -Sud de 1941 à 1958, Calais-Nord-Ouest et -Sud-Est de 1941 à 1968. L'autre session a avancé à 1941 les
  lignes `62193-1968-*` ; visibles après son prochain `98`.
- **Contrôle des superpositions étendu à tous les départements** : `cartes/superpositions_carte.py`, pendant de `blancs_carte.py`.
  Hors des villes à découper, déjà suivies, il a trouvé une commune dessinée deux fois : Bithaine (70), de 1986 à 1992.
- **§ 232, communes entières en double de leurs fractions** : 32 lignes retirées, 11 raccourcies, aucun trou ouvert. `§ 174` avait gardé
  les fractions de Bagnolet et de Sélestat comme de « vraies villes à tracer » : ce sont des lignes mal lues du recensement de 1968.
- **Cantons recomposés, « place occupée » (`§ 110`)** : la base actuelle comparée aux listes du JO à la date d'effet. Deux écarts :
  sept communes d'Angers-Nord en 1964 (question 1, déjà posée) et « Maisnil-d'Houdain », pris par `§ 110` pour Maisnil (62539).
  Rien à corriger ici. Tâche retirée de la liste, comme les alias d'OCR de `§ 137`, faits le 20 décembre.
- **§ 234, communes sans canton sur la carte** (Pont-Péan en 1988, signalé par Adrien) : treize communes blanches entre 1973 et 1992,
  créées ou associées à une voisine pendant ce temps. `blancs_carte.py` ne pouvait pas les voir : son contour est l'union des
  cantons. Nouveau contrôle, `cartes/cantons_manquants.py`, sur toute la France depuis 1946 : restent Calais (§ 230, à réexporter),
  Le Havre 1964-1991, et les communes passées de l'Isère et de l'Ain au Rhône, affichées dans leur nouveau département.
  Sérézin-du-Rhône était restée dans un canton de l'Isère jusqu'en 1982. Desseling 1973-1985 est une hypothèse, sans acte lu.
- **§ 235, Saint-Hubert (57), 1815-1870** : absente de la carte, comme L'Aubépin (39, signalée par Adrien, corrigée par `§ 229`) : deux atomes
  pour une commune, celui d'avant 1870 sans rattachement. Recherche par code INSEE à quinze dates, de 1816 à 2000, hors 06, 73 et 74 : aucun autre cas.
- **Carte servie, le 22 au soir** : versés 02 16 17 25 35 38 39 48 50 52 53 70 75 89 91 2A 2B ; anciennes versions dans
  `build/web_ancien_avant_avance_2026-12-22`. Contrôles sur 92 départements : plus de canton manquant depuis 1946 hors Calais, Le Havre,
  Rhône / Isère / Ain, et trois communes corrigées en base mais pas encore exportées (57, 67, 69). Rosoy : sa circonscription de
  1973 à 1986 manquait aussi (`§ 234` complété).
- **Cantons annoncés au titre d'un décret de 1982 et « jamais lus »** (62) : relus dans `jorf_txt`. Une moitié ne nomme que l'ancien canton
  divisé (Montluçon, Reims, Mende…) : rien à lire. Les autres ont leur texte ; communes entières comparées à la base en 1983 : aucun
  écart (Besançon, Audincourt, Valentigney, Étupes, Pont-de-Roide, Montbazon, Ballan-Miré, Meyzieu, Décines, Alençon, Arras, Liévin,
  Carvin, Courrières, Mérignac, Pessac, Trappes, Plaisir, Gap, Nice, Le Cannet, Limoges, Belfort). Les limites dans les villes ne sont
  pas contrôlées par là. Chantier clos.
- **Noms de canton (`cantons.sql § 236`, 53 noms)** : sans nom daté, la carte affichait `unit.nom`, le plus ancien. Wittenheim portait
  « Belfort » de 1958 à 1998, Herserange « Gorze », Homécourt « Vic-sur-Seille », Mont-Saint-Martin « Lorquin », Oyonnax-Nord
  « Oyonnax ». Nom de 1999 posé depuis l'élection qui suit le décret. Restent environ 260 écarts, surtout des noms allongés ou un
  article en moins, sans acte lu.
- **Actes « modification de limites cantonales »** : 36 sans classement, relus dans les JO ; 24 échanges de parcelles, 4 limites déplacées
  dans une ville, 2 avec transfert de communes (Réminiac ; Diors, Luant, La Pérouille, Coings), déjà en base au 10 mars 1985, 1 déjà
  traité, 5 textes absents. Le registre range à tort dans l'Oise un acte de Seine-et-Oise (JORFTEXT000000684599). Liste dans
  `cantons/actes_limites_classes.csv`, non chargée par la chaîne.
- **Communes rattachées à un canton avant d'exister (`cantons.sql § 238`)** : signalé pour Montaïn (n° 289), cherché partout à quatorze dates.
  Six communes étaient dans un autre canton que la commune qui les contenait : Montaïn 1815-1823, Torcy-en-Valois 1822-1832, Houat et
  Hœdic jusqu'en 1891, L'Horme jusqu'en 1905, Les Quatre-Routes jusqu'en 1912. TRF-GIS confirme pour les quatre dernières. Les cas de
  1980 (communes associées gardant leur canton) sont laissés.
- **Noms ANR absents de toute la carte servie** : `anr_commune` était vide, sans message à l'export. Aucun des départements exportés depuis le
  18 décembre ne porte `ns = anr` : « Moussy-Verneuil » deux fois avant 1923, communes annexées à Paris sans nom. Contours et rattachements
  intacts. Table rechargée le 22 au soir (47 784 lignes). `cartes/repare_noms.py` (session de coordination) refait les seuls noms des fiches. Cause : table UNLOGGED, vidée
  par un arrêt brutal. Elle passe en LOGGED, dans la chaîne aussi, et `export_web.py` refuse de partir si elle est vide.
- **Des exports lancés sans `--sortie`** (33 44 54 59, autre session) vident le dossier du département pendant tout le calcul : ces
  départements ont disparu de la page pendant ce temps.
- **Avant 1870** : 1 547 périodes sans canton le matin, 823 le soir. Il reste surtout la Savoie, Nice et Grasse.
- **Carte** : `CIRCO_A_CHEVAL` (`cartes/export_web.py`) dit pourquoi la Corse n'a pas de circonscription dessinée en 1976-1977, et
  26 communes du Rhône de 1968 à 1972. C'est une explication affichée, pas un dessin.
- **Documents** : `METHODE.md` § 6.6 et `ETAT.md` ne disent plus « 113 communes indéterminées en 1986 » : 121 des 125 codes du CSV ont
  une circonscription en 1990, et la carte de Lyon n'a aucun blanc de 1986 à 2011.
  Rapport à Victor Gay complété (§§ 5.3 à 5.5), **non envoyé**.
- **Aniane (34) en 1869-1870 : 1re circonscription, et non 3e** (Adrien, d'après l'atlas, 22 décembre), comme en
  1852-1869. Règles, CSV, `c15_composition` et 7 rattachements (`34-03@1869` → `34-01@1869`).

## 22 décembre 2026 (soir) — Ille-et-Vilaine relue sur l'atlas par Adrien

- **1820-1831** : Antrain et Bécherel dans la 1re (ils étaient dans la 3e et la 4e).
- **1831-1848** : les quatre cantons de Rennes dans la 1re ; Janzé, Châteaugiron et Liffré dans la 2e avec Hédé,
  Saint-Aubin-d'Aubigné et Mordelles. Règles, CSV, `c15_composition`, base ; doute levé dans `verif_1815_1870.md`.
- **1928-1940** (`avant_1945.sql § 233`, six rattachements, dans la chaîne) : Acigné, Cesson, Chantepie et Vern
  (Rennes-Sud-Est) dans Rennes-2 ; Pacé et Parthenay (Rennes-Nord-Ouest) dans Rennes-1, non signalés mais de même cause :
  les circonscriptions avaient été posées avant que `villes.sql § 114` (n° 64) répare les cantons permutés.
- **Vérifié, rien à changer** : Chancé est du canton de Châteaugiron (an X, recensements de 1954 et 1968, COG 1999), enclave
  donc dans la 3e de 1958 ; Montreuil-le-Gast est de Rennes-Nord-Est jusqu'en 1973, enclave de la 1re dans la 2e de 1831.
- **Loir-et-Cher 1852-1870** (Adrien, d'après l'atlas) : Contres dans la 2e, Montrichard et Saint-Aignan dans la 1re, l'inverse
  de la première lecture. Règles, CSV, `c15_composition`, 45 rattachements ; doute levé dans `verif_1815_1870.md`. Les deux
  circonscriptions restent d'un seul tenant.
- **Allègre (43) en 1820-1821 : 2e circonscription, confirmé par Adrien.** La base et la carte le disaient déjà ; doute levé
  dans les règles et dans `verif_1815_1870.md`, rien d'autre à changer.
- **Réexport du 22 décembre (soir)** : 32, 34, 35, 41 (`build/export_<dep>_2026-12-22.log`, code 0), vérifiés canton par canton
  dans les fichiers exportés.
- **Nantes 1889-1910 : la ville coupée entre ses deux circonscriptions** (Adrien). Cantons 1, 5, 6 dans Nantes-1 (U4403@1889),
  cantons 2, 3, 4 dans Nantes-2 (U4404@1889), avec Bouaye qui y était déjà. La saisie était dans `circo/partition_ville.csv`,
  mais § 123 la refusait (« ville incomplète ») : le 7e canton, né en 1908, n'avait pas de ligne pour 1908-1909. Ligne ajoutée,
  dans la 1re (confirmé par Adrien : pas de redécoupage avant 1910 ; Indre et Saint-Herblain y étaient déjà en base). § 123 n'a pas été rejoué (il déferait § 217) : les sept
  rattachements et le retrait de la mère sont posés à la main dans `circo_ville_trace`, identiques à son passage à blanc.
  « Nantes (1-2) » (U4480@1889) n'a plus d'appartenance. Même blocage à Bordeaux, Lille et Nancy,
  levé plus bas.
- **Bordeaux 1889-1919 : même correction** (Adrien : « pareil pour Bordeaux »). Le 7e canton (la Bastide) sort du 5e en 1888
  (Gaudillère, `coupes_ville.csv` 33063-6) : il reste dans la 3e circonscription, comme en 1928. Cantons 1, 2 dans la 1re ; 3, 4
  dans la 2e ; 5, 6, 7 dans la 3e. Ligne ajoutée à `partition_ville.csv` ; 14 rattachements et 2 retraits (U3380@1881,
  U3380@1902) portés dans `circo_ville_trace`, identiques au passage à blanc de § 123.
- **Lille 1889-1893 : la ville coupée entre Lille-1, 2 et 3**, d'après la planche de l'atlas photographiée par Adrien. L'atlas range
  les cinq cantons d'AVANT le décret du 5 juin 1889 (Sud-Ouest en 1 ; Centre, Ouest, Nord-Est en 2 ; Sud-Est en 3) ; la base a les
  huit d'après, dès le 1er janvier 1889. Le décret divise sans déplacer de limite, la traduction est donc exacte : Lille-1 =
  Centre, Sud-Ouest, Sud ; Lille-2 = Nord (l'ancien Centre), Ouest, Nord-Est, Est ; Lille-3 = Sud-Est. **La ligne « Centre en 2 »
  de `partition_ville.csv` visait l'ancien Centre** : elle est passée en 1. Unité U59V1@1889 (Lille-1) créée ; huit rattachements et
  le retrait de U5980@1889 portés dans `circo_ville_trace`, identiques au passage à blanc de § 123.
- **Nancy 1876-1885 : même correction** (Adrien : pas de changement par rapport à Gaudillère). Nancy-Sud naît en 1879 de la
  division du seul canton Est (`coupes_ville.csv` 54395-2 et -3) : il reste dans la 2e, où ses communes rurales étaient déjà.
  Nord et Ouest dans la 1re, Est et Sud dans la 2e. Ligne ajoutée à `partition_ville.csv` ; quatre rattachements et le retrait de
  U5480@1876 dans `circo_ville_trace`. **Plus aucune « ville incomplète »** dans ce fichier : § 123 à blanc, section 4 vide.
- **Lot-et-Garonne 1820-1831 : Prayssas et Lavardac coupés commune par commune** (Adrien, note de l'atlas ; ils étaient posés entiers
  faute des noms). Madaillan (Prayssas) passe de la 3e à la 1re ; Mongaillard, Pompiey, Thouars-sur-Garonne et Xaintrailles (Lavardac)
  passent de la 1re à la 2e. Lesterne, Quissac, Rides, Saint-Médard et Limon, nommées par l'atlas, ont disparu entre 1828 et 1841 et n'ont
  pas d'atome ; Saint-Amand n'a pas été retrouvée dans ANR. Cinq lignes dans `circo/communes_partagees_1815_1870.csv` ; en base, cinq
  `unit_id` changés sur place (la trace de `106` reste juste). `106` à blanc ne montre plus aucun écart avec la base. Pas encore exporté.
- **`anr_commune` était VIDE, rechargée le 22 décembre à 22 h 06** (47 784 lignes, par la session de coordination). La table est
  `UNLOGGED` : PostgreSQL la vide après un arrêt brutal. Je l'avais datée du redémarrage du 21 décembre à 23 h 05 ; la coordination a
  constaté que la perte est plus ancienne (Moussy-sur-Aisne, 02, sans son nom dès l'export du 18). Conséquence : les exports faits table
  vide ont perdu les noms qu'elle seule donne (onze communes annexées à Paris, communes absorbées). Seuls des noms de `communes.json`
  sont touchés, d'où pas de réexport : `cartes/repare_noms.py` les remet (2 617 communes à blanc), en attente de l'accord d'Adrien.
  `106` et `107` sont rejouables : `106` à blanc sur le 47, avec la vraie table, ne montre aucun écart avec la base. La table est
  désormais `LOGGED`, mais `sql/rejouer_apres_rebuild.sh` la recrée encore `UNLOGGED`.
- **Meurthe-et-Moselle 1986-2012 : le canton de Thiaucourt divisé** (Adrien, note de l'atlas). Arnaville, Bayonville-sur-Mad et
  Vandelainville passent de la 5e à la 6e circonscription : le tableau du ministère les donnait en 5 pour 1986, en 6 pour 2012. Elles
  formaient dans la base un îlot de la 5e, bordé de tous côtés par la 6e. `circo_1986_2012.sql § 51` acceptait des cantons entiers ;
  `circo/circo_1986_correctifs.csv` a maintenant une colonne `insee` pour une commune seule. Joué : trois rattachements changés, rien
  d'autre dans les circonscriptions de 1986 de France. Pas encore exporté : le 54 du 22 décembre 20 h 57 et celui du lot 3 sont d'avant.
- **Lens 1902-1910 : canton et ville divisés entre Béthune-2 et Béthune-3** (Adrien, note de l'atlas : à l'ouest de la limite
  occidentale d'Hulluch et Loos, et à l'ouest de la route d'Arras à La Bassée dans la ville, Béthune-3 ; à l'est, Béthune-2).
  Trois défauts. (1) `circo/partition_ville.csv` avait les deux côtés de la ville INVERSÉS (Lens-Est en 3, Lens-Ouest en 2), contre
  leurs propres communes rurales : corrigé pour 1904-1918 et 1928-1940 ; la note ne porte que sur 1902-1910, la suite est déduite du
  canton. Huit rattachements échangés dans la base et dans `circo_ville_trace`, `123` à blanc : « deja ». (2) La ville entière était dans
  « Lens () » en 1902-1904, faute de deux cantons : `avant_1945.sql § 239` y met ses deux fractions, avec la ligne de niveau circo
  `62498-c02-1` (tracé de `62498-1`, 655 ha à l'est, 515 à l'ouest). Elles portent aussi le canton 6231 à la place de la
  commune : une mère qui garde un canton empêche `anr.sql § 99` de sortir ses fractions, et la ville disparaissait de 1903. (3) Loos-en-Gohelle passait en Béthune-3 dès 1904 avec le canton
  de Lens-Ouest : la note le met en Béthune-2 jusqu'en 1910 (`§ 239`). Pas encore exporté.
- **Réexport du 22 décembre au soir : 44, 33, 54, 59** (`cartes/web/donnees`, code 0 pour les quatre). Nantes 1889-1909, Bordeaux 1889-1918,
  Nancy 1876-1884 et Lille 1889-1892 vérifiées canton par canton dans les fichiers, aucune commune sans géométrie ; l'index compte de
  nouveau 104 départements. Le 59 a lu la base pendant un passage de `98` : le 59 du lot 3 le remplacera. Restent à exporter, dans
  l'export final de la coordination : 47, 54 (Thiaucourt) et 62 (Lens).
- **Yvelines 1986-2012 : cantons de Meulan et de Maurepas divisés** (Adrien, note de l'atlas). Chapet et Les Mureaux passent de la 7e à
  la 9e circonscription, Élancourt et La Verrière de la 10e à la 11e : le tableau du ministère laissait chaque canton entier en 1986, et
  donne déjà ces circonscriptions en 2012. Quatre lignes dans `circo/circo_1986_correctifs.csv`, `circo_1986_2012.sql § 51` rejoué :
  quatre rattachements changés, rien d'autre dans la couche de 1986. Pas encore exporté (le 78 des lots 1 et 2, 19 h 17, est d'avant).
  **À dater** : l'atlas met Chapet dans le canton de Meulan en 1986 ; la base le laisse à Aubergenville (décret 67-594) jusqu'au
  20 mars 1994, faute d'acte. Aucun texte trouvé dans `jorf_txt` ; cantons inchangés.
- **Var 1815-1863 : l'arrondissement de Grasse** (Adrien : « il manque les communes du Var cédées aux Alpes-Maritimes »). 59 communes
  n'avaient ni canton ni circonscription avant 1863 : leurs cantons sont au 06 dans la base, et les règles du Var et du 06 les
  laissaient de côté. Nouveau § 240 (`avant_1945.sql`) : huit cantons du Var `C83-…` de 1815 à 1860, puis ceux du 06 ;
  collège de Grasse 1815, 2e 1820-1831, 4e 1831-1848, liste 1848-1852, 1re 1852-1863 (jusqu'au scrutin de 1863, atlas).
  472 rattachements ajoutés, aucun autre changé ; pose, retrait et rejeu éprouvés ; aucune des 59 sans géométrie. Hypothèse du § 107 :
  la commune était dans son canton de 1870. Pas encore exporté : 06 et 83 (le 83 des lots est d'avant).
- **Vienne 1986-2012 : canton de Pleumartin divisé** (Adrien, note de l'atlas). La Puye reste dans la 3e ; les huit autres communes
  passent de la 3e à la 4e. Le tableau du ministère mettait tout le canton en 3e en 1986, et donne déjà ce partage en 2012. Huit lignes
  dans `circo/circo_1986_correctifs.csv`, `circo_1986_2012.sql § 51` rejoué : huit rattachements changés, rien d'autre ; 3e et 4e d'un
  seul tenant. Pas encore exporté (les 86 des lots sont d'avant).
- **Saint-Dié divisée par la Meurthe, 1881-1885 et 1889-1919** (Adrien, d'après l'atlas ; annexe VI, p. 786). La ville entière était dans
  une circonscription sans nom (`U8880@1881`). Rive droite, 2 434 ha, en Saint-Dié-1 ; rive gauche, 2 189 ha, en Saint-Dié-2 : le côté est
  déduit des communes voisines. Lignes de niveau circo `88413-c81-meurthe` et `88413-c89-meurthe`, `avant_1945.sql § 242` (modèle de Lens,
  § 239 : les deux fractions portent aussi le canton 8824). Les deux ancres de 1982 sont maintenant datées 1982-2013, sinon elles joueraient
  aussi en 1881. Pose, retrait et rejeu éprouvés. Pas encore exporté : 88.

## 22 décembre 2026 (nuit) — Rennes, Brest, Chambéry, Belfort, Chartres, Caen, Idron, Lisieux, Calais, Liévin

- **`villes.sql § 231`** (accord d'Adrien sur le n° 285 ; 36 rattachements posés, 15 retirés, 29 noms datés) : les cantons de 1967-1992 que
  les lignes attendaient. Codes selon la règle du 13 octobre, mesurés sur les découpes : Brest-IV = 2953, VI = 2947, VII = 2944, VIII = 2950 ;
  Rennes V à X = 3544, 3545, 3546, 3551, 3548, 3549, et VII-2 = 3550. **Chartres** : sept communes rurales de 1973-1982 étaient rangées au
  Nord-Est, le décret 73-719 les met au Nord-Ouest. **Caen-IV** n'a rien de la ville. **Idron** : la fraction du canton de Morlaàs doublait
  Sendets, qui garde son sol et son canton pendant la fusion.
- **`trous_reports.sql § 217`, lots 2 et 3** : douze villes à deux niveaux jusqu'en 1986, avec Rennes et Chambéry.
- **Lisieux** : les lignes du 3e canton partent de 1992 (décret 85-144 annulé, JO non relu). **Calais** : lignes de 1941 à 1973.
- **Contrôle** (`99`, une date par régime) : aucune de ces villes n'a plus ni trou ni superposition.
- **Liévin 1964-1975, tracé** (`62510-1964-nord-no`) sur le décret 62-5 de 1962 : Nord 1 001 ha, Nord-Ouest 287 ha. C'était la dernière ville
  sans ligne qui avait un texte.
- **Trouvé en vérifiant** : Feytiat 1968 est une erreur de lecture (« Canton Est, 22 157 habitants » est à Limoges, code 085 lu 065) ;
  Bordeaux 1815-1864 est servie entière faute de fraction pour la rive droite, alors à Cenon ; Angers 1964-1986 a ses circonscriptions
  sur les mauvais cantons. Préparé dans `villes.sql § 237`, à blanc (`a_inscrire` n° 287). Autres listes : n° 288 et 289.

## 22 décembre 2026 (nuit) — Vendée avant la loi du 21 juillet 1824 (§ 241)

Page de l'atlas (Vendée, 1820-1831) envoyée par Adrien. Les circonscriptions de
1820-1831 étaient déjà conformes, communes divisées comprises. Pas les cantons :
la base donnait dès 1815 ceux d'après la loi de 1824.
- Seize communes remises dans leur ancien canton de 1815 au 21 juillet 1824.
  La Mothe-Achard, Les Moutiers et Sainte-Hermine sont de nouveau divisés entre
  deux circonscriptions, comme l'écrit la note de l'atlas.
- Collèges de 1815 (les arrondissements) : Mareuil et cinq communes de Pouzauges
  reviennent à Fontenay, six communes aux Sables-d'Olonne.
- Loi et arrêté du 9 brumaire an X lus par les articles de Wikipédia qui les
  citent ; Gallica refuse la lecture automatique.
- Reste incertain : Château-Guibert, laissée en 2e avec Mareuil (dessin de
  l'atlas), alors qu'elle était du canton des Moutiers.
- Carte : 85 réexporté et versé le 23 décembre.

## 22 décembre 2026 (nuit) — Yonne 1986-2012 : le canton de Coulanges-sur-Yonne divisé

- Note de l'atlas donnée par Adrien : Andryes et Étais-la-Sauvin, enclavées dans les cantons de Courson et de Saint-Sauveur, sont dans la
  1re circonscription avec eux ; le reste du canton est dans la 2e. La base mettait les dix communes dans la 1re (le ministère, 1986).
- Huit communes passées de 89-01@1986 à 89-02@1986 : huit lignes dans `circo/circo_1986_correctifs.csv`, `circo_1986_2012.sql § 51` rejoué
  (rien d'autre ne change). Les trois circonscriptions sont d'un seul tenant. Le découpage de 2012 avait déjà cette division.
- Le 89 est à réexporter.

## 22 décembre 2026 (nuit) — Angers, Feytiat, Liévin, Bordeaux (§ 237) ; circonscriptions de 2012 des grandes villes (§ 243)

- **`villes.sql § 237`** (accord d'Adrien) : quatre cantons à Angers de 1964 à 1973 (Est = 4903, Sud = 4937), Feytiat entière à Limoges-Sud,
  Liévin-Nord-Ouest prolongé jusqu'au 8 octobre 1975, la rive droite de Bordeaux au canton de Cenon jusqu'en 1865.
- **Liévin, Pantin et Bondy restaient entières** malgré leur ligne : trois fractions n'avaient pas de contour dans `atom_geom`, donc `99` ne les
  voyait pas. Contours posés par le § 237. Six autres fractions sont dans ce cas, sans ligne : n° 290 (Arras 1968 est un fantôme).
- **`circo_1986_2012.sql § 243`** : l'ordonnance 2009-935 (tableau n° 1) appliquée aux villes dont elle coupe des cantons, du 10 juin 2012 à 2013.
  - Metz : canton 3 partagé en deux par la voie ferrée Nancy-Thionville. Strasbourg : canton 7 partagé par la route d'Oberhausbergen et la
    voie ferrée (322 ha à la 1re).
  - Lyon : les quatre circonscriptions de 1986 prolongées. Saint-Priest : 1 572 ha à la 13e, 1 395 ha à la 14e.
  - Paris : les dix-huit circonscriptions par quartiers, quinze quartiers coupés par une rue. Les arrondissements entiers ne portent plus rien en 2012.
  - Les trois blancs de 2012 (Paris 89 km², Lyon 62 km², Strasbourg 6,6 km²) disparaissent.
- **Contrôle** : 57, 67, 69 et 75 comparés avant et après, rien ne change avant juin 2012 ; ni trou, ni superposition, ni ville refusée en 2012 ;
  chaque circonscription est d'un seul tenant.
- `98` : le chargement des lignes prend une seconde, sa recette quarante minutes. On peut charger d'abord, puis lancer la recette à part.
- Ne pas rejouer `paris.sql § 101` ni `§ 103` sans défaire le § 243.

### Export final des vingt départements (23 décembre 2026, 1 h 41)

- 06 11 33 47 49 54 57 62 67 69 75 76 78 83 85 86 87 88 89 93 dans `build/web_decoupes_2026-12-22`, journal
  `build/export_decoupes_final.log`. 283 rattachements attendus, 283 retrouvés dans les fichiers.
- Surfaces comparées à la carte servie. Gains : l'arrondissement de Grasse (1 230 km²) dans le Var puis les Alpes-Maritimes jusqu'en 1862
  (06 et 83 à verser ensemble), Paris, Lyon et Strasbourg en 2012, 54 km² de cantons en Seine-Maritime (1982-1991).
- Pertes, voulues : Triel-sur-Seine (78, 1968-1972) portait à tort 452 ha du canton de Méréville, que l'Essonne sert déjà ;
  le Rhône ne porte plus Villeurbanne ni ses voisines avant 1852, l'Isère les a.
- Superpositions qui restent : Boulogne-sur-Mer (1815-1868) et Toulon (1964-1972, sans source).
- Le même dossier garde des départements plus anciens (le 38 du 22 décembre à 13 h n'a pas Villeurbanne avant 1852) : ne prendre que les vingt.

### Versement dans la carte servie (23 décembre 2026, 1 h 48)

- 45 départements versés en une fois, aucun écarté (accord d'Adrien) : 08 51 71 72 79 (`web_noms236`), 42 56 82 (`web_238`),
  14 21 28 29 35 37 59 60 64 66 68 73 74 80 84 90 95 et les vingt de l'export final (`web_decoupes`). Copies identiques aux sources.
  Anciennes versions dans `build/web_ancien_avant_avance_2026-12-22`.
- Le Havre : ses neuf cantons de 1982 à 1991 apparaissent. Reste sans canton : la ville de 1964 à 1981 (51 km²), et deux éclats de
  1 à 2 km² de 1982 à 1985.
- Sérézin-du-Rhône, 1968-1972 : canton dans le 69, circonscription dans le 38 (38-05@1958) ; voulu.

### Petite carte de France (23 décembre 2026, 2 h)

- `france.json` refait après le versement et la réparation des noms (1 785 communes, 55 départements, par la session de coordination).
- 1860 ajouté aux époques du médaillon, dans `cartes/web/fonds_communes.py` (`EPOQUES`) et `cartes/web/index.html` (`EPOQUES_DEP`, même
  liste) : sans cette date, Grasse aurait été dessinée à la fois dans le Var et dans les Alpes-Maritimes de 1860 à 1870.
- Var : 6 918 km² avant 1860, 5 736 ensuite. La Moselle et la Seine d'avant 1871, absentes du fichier précédent, y sont.
- Anciens fichiers dans `build/france_avant_2026-12-23`.

### Contrôles nationaux après le versement (23 décembre 2026, 2 h 05)

- **Cantons manquants depuis 1946** : restent l'Isère 1968-1972 (327 km²) et l'Ain 1969-1972 (21 km²), Le Havre 1964-1981 (51 km²), deux éclats
  en Seine-Maritime 1982-1985. Disparus : 57, 62, 67, 69.
- **Blancs de circonscription** : disparus à Paris, Lyon et Strasbourg en 2012, dans les Yvelines 1968-1973 et l'Yonne 1973-1985.
  Nouveau et voulu : Grasse 1860-1862 (1 227 km²). Le Nord, non mesuré la veille : Dunkerque 1986-1993 (13,8 km², connu) et 2,3 km² en 1870-1940.
- **Superpositions** : 39 paires contre 582. Restent Bayonne, Beauvais, Lille, Wattrelos-Roubaix, Boulogne, Toulon, Pau, et des restes de moins de 1 km².
- **Morceaux rattachés mais non dessinés** : 35, 59, 62, 82, 83 et 90 (fantômes du recensement de 1968), et Chamrousse (38) en 1986-1988.
- Page : le blanc de Grasse 1860-1862 est expliqué (`CIRCO_A_CHEVAL["06"]` dans `export_web.py`, reporté dans l'index servi du 06).
  La page n'affichait cette explication que sans aucune circonscription : le cas partiel, dont le Rhône 1968-1972, restait muet. Corrigé.

## 23 décembre 2026 (nuit) — Paris 1986-2012 par la loi de 1986 ; tableau des villes recompté

- **Loi 86-1197, tableau annexe** (texte définitif du Sénat, déjà dans `sources/outremer/textes_pacifique/`, p. 38-39). Elle tranche les deux quartiers
  laissés de côté le 3 octobre faute d'attribution :
  - Grandes-Carrières : nord de la rue Marcadet (101 ha) à la 17e, sud (89 ha) à la 18e ;
  - Javel : au nord de Convention, Lourmel, Javel et du quai André-Citroën (40 ha) à la 12e, le reste (223 ha avec la berge) à la 13e.
- La Muette (`PQ62-2`) refaite sur le même texte, jusqu'à la place Clément-Ader : 53 ha au sud, au lieu de 63.
- Quatre lignes dans `circo/paris_fractions_quartier.csv` (la chaîne les pose par `paris.sql §§ 101` et `103`) ; en base, posées sans rejouer ces
  sections par `cartes/sorties/decoupes/75056_paris/1986/pose_1986.sql`. Contrôle à six dates : 10 535 ha, ni trou ni superposition ; les
  21 circonscriptions de 1986 sont chacune d'un seul tenant.
- **`tableau_villes.py`** comptait mal : il ignorait les lignes de circonscription et celles des quartiers de Paris, prenait pour un partage deux
  fractions du même canton, et perdait le verdict des villes coupées à deux niveaux. Compte juste : 323 faites, 6 partielles, aucune à faire ;
  recette de `98` : 314 villes conformes, Idron et Belfort avec un défaut de base sans effet sur leur ligne.

## 23 décembre 2026 — cinq fractions fantômes du recensement de 1968 (`cantons.sql § 244`)

- Un numéro de canton mal lu mettait une part de Fougères à La Guerche (15 pour 13), de Lille à Merville (46 pour 36), d'Arras à
  Avesnes-le-Comte (08 pour 03), de Montauban à Montpezat (18 pour 16) et de Belfort à Valdoie (06 pour 08). Relu sur les pages.
- Quinze rattachements retirés ; le bon canton était déjà en base sur toute la période. Testé : même résultat au rejeu, retour exact.
- Sans contour, ces morceaux n'étaient pas dessinés : la carte ne change pas, rien à réexporter pour cela.
- Toulon a la même erreur (2e canton : 28, lu 26) : laissée au § 224, avec les autres lacunes de la ville.

## 23 décembre 2026 — Paris 1928-1940 : la loi de 1927 retrouvée

- Tableau annexé à la loi du 21 juillet 1927 (JO du 22, p. 7572-7573, Wikimedia Commons), rangé dans `sources/circo_1927/`. Il coupe Grenelle et
  Javel, comme la légende de l'atlas, et fait du 15e trois circonscriptions. Il contredit aussi la base aux 6e, 7e, 11e, 13e et 14e.
- Appliqué le même jour, avec l'accord d'Adrien : 39 circonscriptions au lieu de 37 (deux dans le 6e, trois dans le 15e). La loi est dans
  `circo/paris_loi_1927.csv`, que `paris_circo.py` pose par-dessus la transcription de l'atlas ; pose en base sans rejouer `101` ni `103`
  (`cartes/sorties/decoupes/75056_paris/1927/pose_1927.sql`). Détail : `cartes/a_inscrire_en_base.md`, Paris § 2.
- `paris_circo.py` recrée sa table : relancé seul, il fait tomber le droit de lecture de `histgis_carte`. Rendu à la main ; la chaîne le rend à la fin.
- Paris versé le 23 décembre (accord d'Adrien ; `build/web_paris_2026-12-23b`, ancienne version dans `build/web_ancien/`) : change en
  1928-1940 (deux circonscriptions de plus) et en 1986-2011, où la carte servie avait perdu Javel et Grandes-Carrières.
- Le 5e n'est pas touché : la loi y réunit des quartiers opposés, et l'erratum de mars 1928 n'est pas trouvé.
- Lens 1902-1904, Nice et Chambéry 1860 revus : les villes sont coupées à ces dates ; seule la base arrondit 1860 au 1er janvier (n° 281).

## 23 décembre 2026 — la liste « à inscrire en base » triée ; Isère et Montreuil (`cantons.sql § 245`, `villes.sql § 246`)

- Les 67 entrées « en partie » ou « non inscrites » de `cartes/a_inscrire_en_base.md` relues contre la base : 38 closes, 13 sans source,
  7 à trancher par Adrien, 7 qui demandent un contour ANR, 2 faisables. Chacune porte en tête sa ligne « Trié le 23 décembre 2026 ».
- **`§ 245`** : les cantons d'Échirolles (Bresson, Échirolles, Eybens) et de Saint-Martin-d'Hères (Gières, Herbeys, Poisat,
  Saint-Martin-d'Hères, Venon) manquaient de 1973 à 1985 ; leurs communes étaient à Grenoble-III et à Eybens. Décret 73-766.
  Codes par la règle du 13 octobre : 3854 et 3852. À relire par Adrien.
- **`§ 246`** : Montreuil était entière à Montreuil-Est de 1968 à 1976 ; décret 67-591 : Ouest, Est, et le nord-ouest au canton de
  Romainville (fraction `23806#9325`, créée au `§ 181`, ancre ajoutée).
- Les deux passages testés : même résultat au rejeu, retour exact. Dans la chaîne après `244`.
- Isère (38) et Seine-Saint-Denis (93) réexportées et versées (accord d'Adrien ; `build/web_38_93_2026-12-23`, anciennes versions dans
  `build/web_ancien/`). Au 93, Bagnolet prend 10 ha à Montreuil dès 1968 (déjà le cas de 1976 à 2013) : une ville découpée est dessinée
  sur `atom_geom`, une ville entière sur le contour ANR, et la partition donne la bande qui reste aux voisines.

## 23 décembre 2026 — le comté de Nice en 1860 (`avant_1945.sql § 247`)

- Adrien : en 1860, la carte des Alpes-Maritimes ne doit comporter que le comté de Nice, avec quatre circonscriptions. L'atlas les donne (p. 106,
  « mars 1860 », loi sarde du 20 novembre 1859) : Utelle, Sospel, Nice-1 et Nice-2. La page avait été écartée comme « territoire non français ».
- 1860 montre maintenant cet état. Grasse reste dans le Var en 1860 ; le département complet et la circonscription unique (décret du
  14 novembre 1860) partent de 1861. Les bornes du § 240 sont décalées d'un an pour les cantons de Grasse.
- Les collèges suivent les mandements sardes, lus en superposant la photo à la trame : Castellar, Gorbio, Sainte-Agnès, Falicon et
  Saint-André sont à Sospel ; Menton, Roquebrune et La Trinité à Nice-2.
- Limites : la coupe de la ville entre Nice-1 et Nice-2 est inconnue (atlas), la ville est servie entière, « Nice (1-2) » ; Tende et
  La Brigue ne sont pas dans la trame ; les cantons de 1860 sont ceux du décret français d'octobre.
- La Savoie et la Haute-Savoie de 1860 étaient dans le même cas : voir § 254.
- Médaillon : époque 1861 ajoutée. Pose, rejeu et retrait éprouvés.

## 23 décembre 2026 — les Ardennes de 1815 (`avant_1945.sql § 248`)

- Adrien : la carte des Ardennes de 1815 n'est pas celle des autres années. L'atlas (p. 120) y met huit cantons perdus au traité du
  20 novembre 1815, que la transcription avait écartés faute de communes : Walcourt, Florennes, Philippeville, Chimay, Couvin, Beauraing
  et Gédinne au collège de Rocroi, Bouillon à celui de Sedan. Givet et Fumay débordaient aussi à l'ouest de la frontière.
- Posés pour la seule année 1815 : dix atomes `C1815-…` sans code INSEE, 2 367 km². Mesuré avant et après sur 02, 08, 55 et 59 : aucune
  commune française ne change de surface.
- Formes numérisées sur la photo, calée par homographie sur les cantons français (écart médian 123 m) ; les huit chefs-lieux tombent
  dans leur canton. L'atlas dessine ces cantons à grands traits : un croquis, à remplacer si l'on obtient les communes belges.
- Page : note sur 1815 (`CIRCO_NOTES`), source affichée au clic, recadrage en entrant dans 1815 et en la quittant. `CONTOURS_A_PART`
  empêche le médaillon et la carte-liste de prendre ce contour, le plus étendu, pour celui de 1816-1860.
- Même cas dans l'atlas, non traités : Nord (Dour, Merbes-le-Château, Beaumont), Moselle (Rellingen, Sarrelouis, Sarrebrück,
  Saint-Jean), Bas-Rhin (Landau, Candel, Bergzabern).
- Exporté et versé le même jour : seule 1815 diffère de la carte précédente. Ancienne version : `build/web_avant_1815_2026-12-23`.
- Pose, rejeu et retrait éprouvés sur `histgis_essai`. `249` est pris par Lisieux (même jour).

## 23 décembre 2026 — Lisieux partagée en 1919-1924 (`avant_1945.sql § 249`)

- Adrien : de 1919 à 1924, Lisieux-1 est dans la 1re circonscription du Calvados et Lisieux-2 dans la 2e. La base mettait la ville entière
  dans une unité fictive, « Lisieux () » (`L1480@1919`), qui ne contenait qu'elle.
- Les communes rurales le confirment : celles du canton 1421 sont en Calvados-1, celles du 1422 en Calvados-2.
- Un rattachement retiré, deux posés sur les fractions `19690#1421` (58 ha) et `#1422` (220 ha). En 1920 : deux circonscriptions, 5 601,88 km²,
  ni trou ni superposition. Pose, rejeu et retrait éprouvés. Dès 1924, liste départementale : la ville est de nouveau entière.
- Limite : la ligne entre les deux cantons avant 1960 (`14366-1875-ilot`) reste une hypothèse (n° 283).

## 23 décembre 2026 — le Bas-Rhin de 1815 (`avant_1945.sql § 250`)

- Même correction que pour les Ardennes, à la demande d'Adrien. Atlas p. 498 (photo 62) : Landau, Candel et Bergzabern au collège de
  Wissembourg ; Lauterbourg et Wissembourg débordaient au nord de la Lauter. Cinq atomes `C1815-…`, 589 km², pour 1815 seulement.
- Calage : écart médian 181 m, 9 sur 10 sous 582 m ; les chefs-lieux tombent dans leur canton. Mesuré avant et après sur 57 et 67 :
  aucune commune ne change de surface.
- Nord et Moselle : faits plus tard le même jour (`§ 255`). La première série de photos de l'atlas (118 photos, départements 21 à 63)
  n'est plus dans `photos/1815_1870/`, et le dépôt la dit sans autre copie.
- Exporté et versé le même jour avec l'accord d'Adrien : seule 1815 diffère. Ancienne version :
  `build/web_ancien/2026-12-23_11h40m39`.
- Les deux passages partagent la source `atlas_1815` : le dernier retiré l'enlève. Éprouvé dans les deux ordres sur `histgis_essai`.

## 23 décembre 2026 — l'île d'Oléron à La Rochelle, 1815-1831 (`avant_1945.sql § 251`)

- Adrien : l'île d'Oléron est rattachée à la circonscription de La Rochelle, puis à la 1re, de 1815 à 1831. L'atlas le dit (p. 181-182,
  photos 14-15) : la flèche de l'île mène à La Rochelle sur les trois cartes, à Marennes seulement à partir de 1831.
- La règle du 17 reprenait l'arrondissement de Marennes de 1876, île comprise ; la flèche n'avait pas été lue. Règle et
  `composition_1815_1870.csv` corrigées (cantons du Château et de Saint-Pierre, trois périodes) ; les cinq partitions restent complètes.
- 24 rattachements reclassés sur place, huit atomes. Pose, rejeu et retrait éprouvés sur `histgis_essai`.
- Le § 198 (Saint-Pierre dans Marennes en 1928-1940) reste juste, mais son motif « comme en 1815 » ne vaut plus : la source est la loi du
  21 juillet 1927 (JO du 22, p. 7552-7553), qui met Le Château et Saint-Pierre dans Marennes.
- La même loi met **Saujon dans Saintes** ; la base l'avait dans Marennes (`U1703@1928`), d'après les données d'origine. Les 39 autres
  cantons concordent. Corrigé par le **`§ 253`** (accord d'Adrien) : 14 rattachements, dans la chaîne après `251`. Éprouvé sur `histgis_essai`.
- 17 réexporté (`build/web_17b_2026-12-23`, code 0, 2 518 s) et versé avec les deux corrections : circonscriptions de 1815-1830 (huit atomes)
  et de 1928-1940 (quatorze), rien d'autre.

## 23 décembre 2026 — Dijon 1928-1940 : les deux circonscriptions étaient inversées

- Adrien : Dijon-Est est dans Dijon-2 ; Dijon-Nord, Ouest et Sud dans Dijon-1. `circo/partition_ville.csv` disait l'inverse, contre les
  communes rurales de ces mêmes cantons, justes dans la base. Même défaut que Lens (22 décembre).
- Quatre lignes du CSV corrigées ; quatre rattachements échangés dans `histgis` et `histgis_essai`, et dans `circo_ville_trace`.
  `123` à blanc : « deja ». Pas de nouveau passage : après un rebuild, `123` lit le CSV corrigé.
- Exporté et versé le même jour : seules les circonscriptions de 1928-1940 changent, quatre fractions. Version d'avant :
  `build/web_ancien/2026-12-23_11h35m03`. Dijon-2 reste en deux morceaux : le canton de Sombernon, à l'ouest, y était déjà.

## 23 décembre 2026 — Briec dans la 4e du Finistère, 1820-1831 (`avant_1945.sql § 252`)

- Adrien : en 1820-1831, Briec est dans la 4e circonscription. La règle du 29 mettait le canton dans la 3e, avec Douarnenez et Pont-Croix.
- Règle et `composition_1815_1870.csv` corrigées ; la partition reste complète (3e : 11 cantons, 4e : 12).
- Deux rattachements reclassés sur place, Briec et Langolen, les deux seules communes du canton avant 1870. Edern, alors du canton de
  Pleyben, reste dans la 3e. Pose, rejeu et retrait éprouvés sur `histgis_essai`.
- Exporté et versé le même jour : seules les circonscriptions de 1820-1830 changent. Version d'avant :
  `build/web_ancien/2026-12-23_12h24m34`.

## 23 décembre 2026 — la Savoie et la Haute-Savoie en 1860 (`avant_1945.sql § 254`)

- Même correction que pour Nice (accord d'Adrien) : 1860 montre les dix-huit collèges sardes de mars 1860 (atlas, p. 546) ; les
  circonscriptions françaises du décret du 14 novembre partent de 1861. Les cantons ne changent pas.
- Photo calée sur la trame communale (1,6 pixel d'écart moyen), collèges lus commune par commune. Dix-neuf communes de Haute-Savoie ne
  suivent pas leur canton français (liste `t254_exc`) : Alby-sur-Chéran, Cusy et trois voisines à Aix, Veigy-Foncenex à Saint-Jeoire…
- Ugine et Aix s'étendent sur les deux départements : une unité par département, « (partie) ».
- L'atlas date la loi du 20 avril 1859 p. 545, du 20 novembre 1859 p. 105 : la page écrit « loi sarde de 1859 ».
- Pose, rejeu et retrait éprouvés.

## 23 décembre 2026 — villes partagées de 1928-1940 contrôlées sur la loi ; quatre corrigées

- `circo/partition_ville.csv` comparé, pour 1928-1940, au tableau de la loi du 21 juillet 1927 (JO du 22, p. 7548 et suivantes :
  `sources/circo_1927/JO_1927-07-22_lois_et_decrets.djvu`). Hors Dijon, 28 villes sur 30 conformes.
- **Strasbourg** était inversée : Nord et Est en Strasbourg-Ville-1, Ouest et Sud en Strasbourg-Ville-2. **Lille-Est** est entière
  dans la 4e, et non partagée « 3-4 ». Cinq rattachements reclassés, trace de `123` comprise.
- **Amiens** et **Mulhouse** : la ville entière est dans la 1re, seules les parties rurales des cantons vont dans la 2e. L'unité fictive
  « (1-2) » ne contenait que la ville : elle prend le nom d'Amiens-1, de Mulhouse-1 (`circo_1945_1986.sql § 123`, liste `t123_nom`).
- `123` rejoué en entier sur `histgis_essai` (transaction annulée) : il retrouve les quatre corrections. 67, 68 et 80 exportés et
  versés le même jour (version d'avant : `build/web_ancien/2026-12-23_12h26m24`) ; le 59 suit dans l'export de la session « Ardennes ».
- Restent en unité fictive en 1928-1940, à couper : Chalon-sur-Saône, Chambéry, Niort, Rouen, Versailles (entre cantons entiers) ;
  Le Havre (coupé le 24 décembre, § 285) et Toulon (un canton partagé par sections ou bureaux) ; Bordeaux 5e. Saint-Étienne-Sud-Ouest : 1er bureau en 3e, coupé le 23 décembre (§ 260).
  Lyon : un rattachement fictif, non examiné.

## 23 décembre 2026 — le Nord et la Moselle de 1815 (`avant_1945.sql § 255`)

- Photos des deux cartes données par Adrien : `photos/1815_1870/nord_1815_p430.jpg` et `moselle_1815.jpg`.
- Nord : Dour au collège de Douai ; Merbes-le-Château et Beaumont à Avesnes. Moselle : Rellingen et Sarrelouis (avec une enclave) à
  Thionville ; Sarrebrück et Saint-Jean à Sarreguemines. Sept atomes `C1815-…`, 1 148 km², pour 1815 seulement.
- Calage : écart médian 162 m (Nord) et 167 m (Moselle), 9 sur 10 sous 421 et 653 m. Beaumont et Walcourt (`§ 248`) ont une limite commune.
- `histgis_essai` n'a pas les cantons de la Moselle en 1815 : pose, rejeu et retrait ont été éprouvés dans `histgis`, en transaction
  annulée. Le retrait ramène l'état exact d'avant.
- Exporté et versé le même jour avec l'accord d'Adrien. Moselle : seule 1815 diffère. Nord : 1815, plus deux corrections de Lille déjà en
  base, Lille-Est en Lille-4 (1928-1940) et la fraction fantôme `19581#5946` retirée (`§ 244`, 1968-1981) ; tracé de la ville inchangé.
  Ancienne version : `build/web_ancien/2026-12-23_13h27m58`.

### Lisieux 1919-1924 : le Calvados versé (23 décembre 2026)

- 14 réexporté et versé avec `cartes/verse_carte.py` (accord d'Adrien) ; version précédente dans `build/web_ancien/2026-12-23_12h28m53`.
  Rattachements conformes à la base de 1815 à 2012 ; seules les circonscriptions de 1919-1923 changent.
- Effet de bord accepté par Adrien : en 1919-1923, 5,5 ha passent de Lisieux-2 à Saint-Désir. Une ville découpée au niveau circonscription n'est
  pas dessinée sur le même contour qu'une ville entière (même cause qu'à Montreuil). Ce sont les tracés déjà servis en 1941-1959.

## 23 décembre 2026 — recensement de 1954 : deux défauts corrigés à la source ; allers-retours de canton

Le reste à faire accusait `noms_1954.csv` de lignes « sans nom ». C'est faux :
une fois la trame de 2011 jointe, aucun code n'est sans nom. Deux vraies causes :
- `variantes()` écarte tout nom de moins de quatre lettres : Bry, Eth, Ay, Oz…
  n'étaient jamais appariés. `apparie_noms.py` essaie maintenant le nom entier,
  en exact seulement. 116 lignes de plus ont leur code.
- Le filet lu « 1 » après le canton (« 1 04 1 Sérilhac ») décalait la lecture.
  L'expression de `extrait_1954.py` l'admet ; essai sur les 958 pages d'OCR :
  44 lignes changées sur 64 066, toutes en bien.

`communes_1954_redecoupe.csv` est corrigé en place : l'OCR et les appariements
postérieurs ne sont pas rejoués. 30 255 lignes ont un code (30 128 avant). Les
155 lignes touchées qui en ont un donnent toutes le canton que la base a déjà
en 1954 : rien à changer en base. `§ 216` et `§ 96` supportent la source
corrigée à la lecture de leur code ; **pas éprouvé par un rebuild**.
Laissés : Ars (Charente), lu « 2 12 », Cognac (13) en 1940 et en 1968 ; « rai »
(Irai) ; cinq noms trop abîmés. Villereau, les deux Wargnies, Yves, Quitteur et
Camon n'ont pas été repris ici : `§ 216` les pose.

**Allers-retours A → B → A de canton, 1930-1985** : 16, aucun en 1954. Deux sont
des erreurs du report de `§ 81`, qui garde de 1969 à 1973 le canton d'avant
l'acte de 1968 : Rivière (JO 1968, p. 9757), Brouennes (p. 5807). Un est un
chiffre mal lu : Brindas, « 1 51 » pour « 1 31 », seule dans son canton.

**`cantons.sql § 256`, appliqué** (rejeu et retour exacts) : ces trois-là, et
quatre autres trouvées en relisant les décrets :
- La Vaivre (70512), 1973-1985 : le décret 73-672 écrit « La Vaivre » pour
  Vaivre-et-Montoille, voisine de Vesoul ; 70512 en est à 31 km. Reste à Saint-Loup.
- Notre-Dame-du-Pé (72232), 1982-1999 : « Chaufour, Notre-Dame » du décret 82-123
  est une seule commune, Chaufour-Notre-Dame. Reste à Sablé.
- Saint-Rémy-lès-Chevreuse et Saint-Rémy-l'Honoré, 1976-1994 : échangées. Le
  rectificatif du JO du 29 janvier 1976 met la seconde à Montfort-l'Amaury.
Les circonscriptions ne bougent pas. À exporter : 37, 55, 69, 70, 72, 78 (lot de la
coordination, accord d'Adrien attendu).

Les autres allers-retours sont vrais, ou ont un décret à l'aller : Carpiquet
(73-763), Saint-Sauveur (73-677, 82-94), Le Pecq, Fourqueux, Mareil-Marly
(67-594, 76-57). Lebetain : le décret de 1970 la met à Beaucourt ; son retour à
Delle est daté de 1985 par défaut, sans acte vu.
Autre contrôle, à six dates : 434 cas de commune sans voisine dans son canton,
presque tous stables (enclaves, îles). Une partie seulement a été relue.

## 23 décembre 2026 — neuf départements exportés à blanc ; deux entrées closes sans rien écrire

- **Export** `build/web_256_2026-12-23` : 35, 37, 55, 62, 69, 70, 72, 78, 82 (`cantons.sql § 256` et trois fractions fantômes de
  1968-1972). Les rattachements changent là où c'était prévu, et nulle part ailleurs. Huit versés à 15 h 24 par la coordination ; le 55 à 17 h 25, accord d'Adrien.
- **Meuse, écart non prévu** : Marville, Rupt-sur-Othain et Velosnes changent de tracé de 1815 à 1855, de 0,0024 km² au plus. La surface
  est la même en base, seuls des points du contour diffèrent. Cause probable, non prouvée : les rattachements de 1815-1870 de leurs voisines de Moselle,
  réécrits après l'export du 20 décembre.
- **Idron 1973-1982** : déjà juste sur la carte, aucune ligne à tracer.
- **17e arrondissement, 1958-1986** : déjà juste en base ; `paris_decoupage.csv` reste la transcription de l'atlas.

## 23 décembre 2026 — six villes de 1928-1940 préparées sur la loi de 1927 (en base le soir même, voir plus bas)

Chalon-sur-Saône (Nord 1, Sud 2), Chambéry (Nord 1, Sud 2), Niort (1er en 1, 2e en 2), Rouen (1er à 5e en 1, 6e en 2),
Versailles (Nord 4, Ouest et Sud 5) : relues sur l'image du JO du 22 juillet 1927. Limites de canton déjà tracées, rien à couper.
Rouen-1 de 1928 n'existait pas comme unité : `U76V1@1928`.

Bordeaux, 5e canton : ouest de la rue Sainte-Catherine en 2e (102 ha), est en 3e (52 ha). La loi dit « 5e canton, partie »
(16 508 et 19 275 habitants) sans la limite ; la rue vient de la note d'Adrien. Au sud de la place de la Victoire, tout le canton
va en 2e : la rue s'arrête sur la limite du 6e. Modèle d'Aix 2012 : quatre fractions de circonscription, `avant_1945.sql § 257`.

Essai dans `histgis_circo28`, en 1930 et 1937 : découpes acceptées par `99`, surfaces totales des six départements inchangées.
**Rejouer `§ 123` seul sur la base finie est faux** : il rend les rattachements retirés après lui par `217`, `239`… (une quinzaine
de villes). Pose ciblée à la place. Marche à suivre : `cartes/sorties/decoupes/33063_bordeaux/circo28/LISEZMOI.md`.

## 23 décembre 2026 — Hérault 1986-2012 : le canton de Claret divisé

- Note de l'atlas donnée par Adrien : Campagne et Garrigues, enclavées dans le canton de Castries, sont placées avec lui dans la 3e
  circonscription. Le reste du canton est dans la 4e (listes de Wikipédia d'après la loi 86-1197 ; Légifrance non lu, accès refusé).
  La base mettait les neuf communes dans la 3e (le ministère, 1986) ; le découpage de 2012 avait déjà cette division.
- Sept communes passées de 34-03@1986 à 34-04@1986 : sept lignes dans `circo/circo_1986_correctifs.csv`, `circo_1986_2012.sql § 51`
  rejoué (rien d'autre ne change). La 3e et la 4e sont chacune d'un seul tenant.
- Exporté et versé le même jour avec l'accord d'Adrien : 1986-2011 seulement, ces sept communes. Ancienne version :
  `build/web_ancien/2026-12-23_18h18m18`.

## 23 décembre 2026 — Indre-et-Loire 1852-1869 : Montbazon dans la 2e (`avant_1945.sql § 258`)

- Demande d'Adrien : Tours-Sud dans la 3e circonscription, Montbazon dans la 2e. Tours-Sud y était déjà (saisie du 25 octobre) ;
  Montbazon était dans la 3e par le « reste » de la règle. La page de l'atlas n'est plus dans `photos/` : non relue.
- Quatorze rattachements passés de 37-03@1852 à 37-02@1852 ; règle et composition corrigées. Pose, rejeu et retrait éprouvés sur
  `histgis_essai`. Les trois circonscriptions sont chacune d'un seul tenant. 1869-1870 inchangé (Montbazon dans la 3e).
- Exporté et versé le même jour avec l'accord d'Adrien : 1852-1868 seulement, ces quatorze communes. Ancienne version :
  `build/web_ancien/2026-12-23_18h41m48`.
- `c15_composition` (base) remise d'accord avec le fichier pour Montbazon et pour l'île d'Oléron, oubliée au § 251.

## 23 décembre 2026 — Saint-Priest « sans canton » en 1972 : hachures sur l'Isère et l'Ain (page seule)

Signalé par Adrien. La base et la carte du Rhône sont justes (Saint-Symphorien-d'Ozon, Meyzieu). Le blanc était sur la carte de
l'Isère : 23 communes passées au Rhône en 1968 y votent jusqu'en 1973 (5e circonscription), sans canton iséréen ; de même sur
celle de l'Ain, une fois leur canton changé (avril 1969) : Rillieux, Sathonay-Camp, Sathonay-Village, et Crépieux-la-Pape jusqu'à sa fusion. `cartes/web/index.html`, `CANTON_AILLEURS` :
hachures grises, note, légende et infobulle « canton : sur la carte du Rhône ». Ni base, ni export, ni limites touchés.

## 23 décembre 2026 — six villes de 1928-1940 (`§ 257`) et Castelmoron 1831-1848 (`§ 261`) : en base

- **Six villes** : pose ciblée de Chalon, Chambéry, Niort, Rouen, Versailles, puis `98` et `avant_1945.sql § 257` (Bordeaux). Toute la
  base comparée avant et après : seuls changent les rattachements de circonscription de ces villes, 1928-1940. La recette de `98`
  affiche « AIRE PERDUE » pour Bordeaux circo quand `257` n'est pas encore joué ; après lui, les quatre fractions couvrent la ville.
- **Castelmoron-sur-Lot** (demande d'Adrien) : ses huit communes passent de la 5e à la 3e du Lot-et-Garonne, 1831-1848, soit
  l'arrondissement de Marmande entier. `avant_1945.sql § 261`, règle et composition corrigées. Photo de l'atlas non relue.
- **Piège** : `circo/remonte_1815.py --csv` effacerait la Mayenne de 1852-1870 (27 lignes du CSV absentes des règles). Ligne du 47
  déplacée à la main, fichier non régénéré.
- Export `build/web_257_261_2026-12-23` (33 47 71 73 76 78 79), non versé. Essai à blanc du versement : aucun canton changé ;
  circonscriptions changées en 1928-1940 (33, 71, 73, 76, 78, 79) et en 1831-1847 (47) seulement.

## 23 décembre 2026 — Sainte-Mère-Église (Manche) dans la 4e, 1958-1986 : fichiers corrigés, base à écrire

- Signalé par Adrien. L'atlas la mettait bien dans la 4e ; `circo_1945_1986.sql § 149` l'avait passée à la 5e sur une erreur d'OCR du JO
  du 14 octobre 1958 : « Sainte-Mère- », fin de ligne de la 4e (« Quettehou, Sainte-Mère-Eglise, Saint-Sauveur… »), rejeté après la 5e.
- `circo/ordonnance_58_945.py` recolle le nom ; la ligne est retirée de `ordonnance_58_945_poses.csv` (16 reclassements au lieu de 17).
  Les 16 autres cantons reclassés sont à leur place alphabétique dans le texte du JO.
- Base : 26 communes à ramener de 50-05@1958 à 50-04@1958, essayé puis annulé : rien d'autre ne change. Non écrit, 50 non exporté.

## 23 décembre 2026 (soir) — réponses d'Adrien au § 0, et la loi de 1986 lue au JO

- **Validé** : n° 2 et 3 (codes ; photos à venir), 6, 9, 11 (la ligne `29019-1801-P` est gardée, non écrite), Nantes-6 du n° 5.
  N° 10 : le texte prime, le tracé Mazargues / Sainte-Marguerite reste. N° 12, laissé à Claude : la carte lit la partition ANR,
  `atom_geom` reste le secours et la trame des villes découpées.
- **`cantons.sql § 262`** (23 lignes) : Lisieux-III ne naît qu'en 1992, la loi 86-1197 ne nommant que Lisieux I, Lisieux II et
  Mézidon-Canon (six communes à Mézidon-Canon, douze à Lisieux-II, 1985-1992) ; Le Muy et Saint-Raphaël dès 1973 (décret 73-771,
  art. 5 ; Saint-Raphaël n'était pas dans la liste des écarts) ; Allauch dans la 3e de 1831, avec Marseille-6. L'étape rend aussi à
  la chaîne Allauch 1973-1992 (décret 73-812) et Le Mesnil-Ozenne 1984-1999. Des six écarts du n° 7, Lyon 1954 et les deux fractions
  du Val-de-Marne n'existent plus en base ; PQ61 vient désormais de la loi de 1927.
  Essayé sur `histgis_essai` : refus attendu, cette base est antérieure aux lignes de Mézidon du § 216. À éprouver au prochain rebuild.
- **Loi 86-1197, communes détachées de leur canton** : les 74 communes nommées par la loi (hors Paris et outre-mer) comparées à la base.
  27 rattachements étaient faux de 1986 à 2012, le ministère ayant ignoré l'exception : Lisieux I moins la ville (16, 3e -> 4e),
  Metz (Chieulles, Mey, Saint-Julien, Vantoux, Vany : 2e -> 3e), Condé-sur-l'Escaut (5, 20e -> 21e), Cugnaux (6e -> 7e).
  `circo_1986_correctifs.csv`, `§ 51` rejoué : ces 27 lignes changent, rien d'autre ; huit circonscriptions d'un seul tenant.
- **Marseille, Lyon, Dunkerque 1986** : le JO donne les mêmes rues que les textes déjà tracés. Le partage du XVe de Marseille, posé
  par contiguïté (ouest à la 4e), est confirmé par la loi. Les lignes n'ont pas été remesurées.
- **JO reçus** (rangés dans `sources/JORF/`) : Yvelines 1990 et Ain juin 1990, échanges de parcelles ; Belfort 82-135, limite interne.
  L'ordonnance de 1945 n'est pas dans le JO du 18 août, ni celle de 2009 dans le JO du 30 juillet : le projet donnait de mauvaises dates.
- **Non exporté** : 13, 14, 31, 57, 59, 83. Sauvegarde : `build/membership_avant_262_2026-12-23.dump`.

## 23 décembre 2026 (21 h 30) — six villes de 1928-1940 et Castelmoron : versés sur la carte servie

- Complète la section « six villes […] en base », qui dit encore « non versé ». Accord d'Adrien ; versement fait par la session de
  coordination : 33, 47, 71, 73, 76, 78, 79, identiques fichier par fichier à `build/web_257_261_2026-12-23`.
- Circonscriptions changées en 1928-1940 (47 : 1831-1847), aucun canton. Tracés de 1928-1940 légèrement déplacés autour des villes
  coupées, dessinées sur `atom_geom` : au plus 110 ha à Rouen, 26 à Versailles, 14 à Chambéry, 13 à Chalon, 0 à Niort.
- Ancienne version : `build/web_ancien/2026-12-23_21h30m28`.

## 23 décembre 2026 — Loire : Saint-Héand 1869, Saint-Étienne 1876-1893 (`§ 259`) et 1928-1940 (`§ 260`) : en base

- **`avant_1945.sql § 259`**, sur indication d'Adrien (atlas non relu) : canton de Saint-Héand dans la 1re en 1869-1870 (9 communes) ;
  de 1876 à 1885 et de 1889 à 1893, la ville seule en Saint-Étienne-1 (« Oui, la ville seule »), les deux autres communes
  (atomes 29398 et 37261) en Saint-Étienne-2. L'unité « Saint-Étienne (1-2) » devient « Saint-Étienne-1 ».
- **`avant_1945.sql § 260`** : loi du 21 juillet 1927, JO du 22, p. 7561. Le canton Sud-Ouest est partagé : le 1er bureau (7 265 hab.)
  en 3e, le reste en 2e. Trois fractions `31635#c28-*`, trois lignes de niveau circo, dont `42218-c28-so` (1 099 m, sept voies,
  lien droit de 8 m place Louis-Comte). 21,57 ha passent de la 2e à la 3e.
- Joué dans l'ordre 260, 259, puis `98` : si `98` passe avant 260, sa recette dit à tort « AIRE PERDUE » (le 1er bureau). La chaîne de
  reconstruction, qui ne joue que les fractions avant `98`, donnera ce message ; il disparaît une fois 260 posé.
- Toute la base comparée avant et après : seul le 42 change, plus un doublon retiré par `98` (ancre `23806#9325` de Montreuil, deux fois
  en base, une fois dans le CSV). `99` accepte Saint-Étienne à onze dates de 1869 à 2005 ; aucune surface perdue ni en double dans la Loire.
- `c15_composition` (base) remise d'accord avec le fichier pour Saint-Héand en 1869. Chaîne complète non rejouée.
- **Versé le 24 décembre à 11 h 38**, accord d'Adrien, depuis `build/web_42_2026-12-23`. Circonscriptions changées en 1869, 1876-1884,
  1889-1892 et 1928-1940 ; aucun canton, aucun tracé de commune. Version précédente : `build/web_ancien/2026-12-24_11h38m12`.

## 23 décembre 2026 (nuit) — la Marne de 1801 lue au Bulletin des lois ; Mareuil-le-Port (`263`)

- **Arrêté du 29 fructidor an IX** (Bulletin des lois, 3e série, n° 105, p. 399-407, fourni par Adrien) comparé commune par commune aux
  31 cantons de 1815. Une seule commune mal placée : Mareuil-le-Port, à Châtillon-sur-Marne et non à Dormans. L'EHESS la fait passer à
  Dormans en 1824 (acte non trouvé). Corrobert est à Montmort en 1801, mais à Montmirail dès 1814 (EHESS) : la base est juste.
- **`cantons.sql § 263`** : canton 5109 -> 5107 de 1815 à 1824 ; collège de Reims en 1815, 3e circonscription de 1820 à 1831.
  Garder la 3e après 1824 est une décision d'Adrien, exception à la règle du § 106. Essayé sur `histgis_essai`, appliqué, comparé : l'atome 21156 seul.
- **Non traité** : Nuisy (3 km², canton d'Anglure jusqu'en 1846) n'a pas d'atome ; La Neuvillette est dans Reims avant 1870, alors que l'EHESS
  la dit réunie à Courcy de 1822 à 1870.

## 23 décembre 2026 (soir) — Sainte-Mère-Église dans la 4e : écrite en base, exportée

- Complète la section « Sainte-Mère-Église (Manche) dans la 4e », qui dit encore « base à écrire ». Écrit par
  `cartes/sorties/sainte_mere_eglise_1958.sql` : 26 rattachements 50-05@1958 -> 50-04@1958 ; table `membership` comparée en entier,
  rien d'autre ne change.
- Export `build/web_50_2026-12-23`. À blanc : circonscriptions de 1958-1985 seules, ces 26 communes ; aucun canton, tracé ni nom.
  Non versé : accord d'Adrien demandé.
- **Export et versement** : 13 14 31 51 57 59 83 exportés dans `build/web_262_263_2026-12-23`, essai à blanc conforme (0 tracé, 0 nom).
  Versés le 24 décembre à 00 h 40 : 13 14 31 57 59 83 (sauvegarde `build/web_ancien/2026-12-24_00h40m05`). Le 51 versé ensuite, le 24 décembre, sur son accord (sauvegarde `build/web_ancien/2026-12-24_11h38m23`).

## 24 décembre 2026 — Manche versée sur la carte servie (Sainte-Mère-Église dans la 4e)

- Accord d'Adrien. 50 seul, identique fichier par fichier à `build/web_50_2026-12-23` ; circonscriptions de 1958-1985 seulement.
  Ancienne version : `build/web_ancien/2026-12-24_11h38m17`.

## 24 décembre 2026 — Grand-Champ (Morbihan) dans la 2e, 1831-1848 (`avant_1945.sql § 264`)

- Demande d'Adrien. La lecture de l'atlas, marquée DOUTE, mettait le canton dans la 1re avec Vannes. Quatre rattachements passent de
  56-01@1831 à 56-02@1831, rien d'autre ne change. Règle et composition corrigées, règle rejouée dans une copie : identique au fichier.
- Avec les limites de 1840, la 2e est d'un seul tenant (Plaudren touche le canton d'Elven). Photo de l'atlas non relue.
- `c15_composition` (base) alignée pour Grand-Champ et pour Castelmoron, oublié au § 261.
- Export `build/web_56_2026-12-24`. À blanc : circonscriptions de 1831-1847 seules, ces quatre communes ; aucun canton, tracé ni nom.
  Versé le même jour avec l'accord d'Adrien. Ancienne version : `build/web_ancien/2026-12-24_13h52m40`.

## 24 décembre 2026 — Beauvais avant 1943 : le contour de l'ancienne commune (`anr.sql § 265`)

- Signalé par Adrien : superposition à Beauvais vers 1830. Les deux fractions de la ville étaient dessinées sur la commune actuelle
  (repli GEOFLA simplifié), par-dessus ses voisines.
- **Le contour existait dans l'ANR.** La variante `1943_0B` (774 ha), écartée par `82` parce que Notre-Dame-du-Thil la revendiquait, contient
  la cathédrale, la mairie et la gare : c'est Beauvais. C'est le polygone de Notre-Dame-du-Thil qui contenait la ville à tort ; il passe de
  1 717 à 943 ha. Avec Marissel, Saint-Just-des-Marais et Voisinlieu, le tout couvre exactement la commune de 1943.
- Posé de 1790 à 1943 sur `3332` et ses deux fractions. Une ancre de plus pour le Sud-Ouest (îlot de 20 ha à l'est de la ligne).
  La limite Nord-Est / Sud-Ouest dans la ville reste l'hypothèse des lignes `60057-1801-*`.
- Contrôlé sur `histgis_essai` à sept dates de 1816 à 1950 : ville découpée (229 et 545 ha), aucun recouvrement entre communes, surface de
  l'Oise inchangée. Avant 1943, seuls Beauvais, Notre-Dame-du-Thil et, en 1816, Marissel changent.
- Appliqué à `histgis`. Chaîne complète non rejouée.
- Export `build/web_60_2026-12-24` fini et contrôlé, à blanc : 0 rattachement, 0 nom, rien après 1942. Superposition Nord-Est / Sud-Ouest :
  3 350 ha dans la carte servie, 0 dans l'export (1826, 1835, 1880, 1935, 1942). Tracés : Beauvais, Notre-Dame-du-Thil, Marissel de 1815 à 1825 ;
  onze voisines bougent de 1,1 ha au plus (sommets de la bordure commune).
- **Versé le 24 décembre à 14 h 05**, accord d'Adrien et contrôle de la coordination : 60 seul, identique fichier par fichier à l'export.
  Version précédente : `build/web_ancien/2026-12-24_14h05m08`. `france.json` non refait.

## 24 décembre 2026 — cantons cédés en 1815 : les anciennes communes au lieu du croquis (`avant_1945.sql § 266`)

- Demande d'Adrien : de meilleurs contours dans les bases des pays voisins. Cadastres belge (SPF Finances), palatin et sarrois : leurs
  divisions suivent en général les anciennes communes. Règle décidée par Adrien : **les textes d'abord, l'atlas à défaut**.
- Environ 430 communes regroupées en 23 contours ; 163 placées d'après une liste d'époque, les autres d'après le croquis. La liste
  de Dour (17 communes) est exactement ce que donnait l'atlas. 28 communes restent « à vérifier » (`cantons/cedes_1815/communes.csv`).
- Textes contre atlas : Barbençon, Boussu-lez-Walcourt, Erpion, Renlies et Vergnies étaient à Solre-le-Château (Nord) jusqu'en 1815.
  Neunkirchen-lès-Bouzonville, sans canton dans la base avant 1837, est rendue à Rellingen.
- 4 017 km² au lieu de 4 104 : le croquis débordait sur des communes qu'il ne couvrait qu'en partie.
- Essai annulé : pose, rejeu identique, retrait exact. Posé dans `histgis` avec l'accord d'Adrien ; 1815 seulement. Chaîne complète non rejouée.
- Données brutes dans `sources/cadastre_1815/` (hors dépôt) ; `§ 266` ne lit que `cantons/cedes_1815/contours.csv`. Licences et
  téléchargement : `cantons/cedes_1815/note.md`. **À vérifier avant Wikimedia Commons** : la licence belge (08 et 59, 1815).
- Export `build/web_266_2026-12-24` (08 57 59 67) : seul 1815 change ; 94 communes françaises de la frontière recalées de 9 ha au plus, sauf
  Vieux-Reng, qui regagne 62 ha pris par le croquis. Versé le même jour avec l'accord d'Adrien. Ancienne version :
  `build/web_ancien/2026-12-24_16h31m28`. Morceaux détachés à relire : Sosoye (Florennes, atlas à 52 %), Ingenheim (Landau, texte de 1816).

## 24 décembre 2026 — Montbéliard et Audincourt dans le Haut-Rhin en 1815 (`avant_1945.sql § 267`)

- Signalé par Adrien. Les deux cantons passent au Doubs par la loi du 9 janvier 1816 ; avant, leurs 43 communes (223 km²) n'avaient ni
  canton ni circonscription. Atlas p. 505 (photo 65), carte « 1815 » : Haut-Rhin, collège de Belfort.
- Posés du 1er janvier 1815 au 10 janvier 1816 : `C68-Montbéliard` (20 communes), `C68-Audincourt` (23), 86 rattachements. Composition
  de 1870 remontée, hypothèse de `107`. Contours : ceux des communes, déjà en base ; aucun croquis.
- Essai annulé : pose, rejeu, retrait exact. Appliqué à `histgis`. Chaîne complète non rejouée.
- `regles_1815_1870.py` disait le pays de Montbéliard haut-saônois : commentaire corrigé.
- **Écart avec l'atlas** : Abbévillers (11 km², détachée du reste du canton) n'est pas dessinée dans le Haut-Rhin de 1815. Gardée à Audincourt :
  Geneawiki la dit haut-rhinoise de 1801 à 1816 et du canton d'Audincourt de 1801 à 1901, la date de la base. Notice EHESS non lue (accès refusé).
- **Non posé** : leur circonscription de 1816 à 1820, que l'atlas ne dit pas.
- Export `build/web_68_2026-12-24` fini. À blanc : 1815 seul change, 43 communes ajoutées ; aucun rattachement, tracé ni nom existant modifié.
  **Versé le 24 décembre à 15 h 12**, accord d'Adrien : 68 seul, identique fichier par fichier à l'export. Version précédente :
  `build/web_ancien/2026-12-24_15h12m14`. `france.json` non refait.

## 24 décembre 2026 — le 1er canton de Lyon dans la 2e du Rhône, 1820-1831 (`avant_1945.sql § 268`)

- Demande d'Adrien. La règle posait tous les cantons de Lyon dans la 1re, faute de lire le partage de la ville sur l'atlas. Deux
  rattachements passent de 69-01@1820 à 69-02@1820 : la fraction de Lyon (`20464#6911`) et La Guillotière (`16440`), du 1er canton
  jusqu'en 1843. Règle, composition, `lyon.sql § 204` et `c15_composition` corrigés.
- En 1825, la 1re et la 2e sont chacune d'un seul tenant. Essai annulé : pose, rejeu identique, retrait exact. Posé dans `histgis`.
  Chaîne complète non rejouée.
- Règle rejouée dans une copie : Rhône identique au fichier. Les 27 lignes de la Mayenne (1852-1870) ne sont pas rendues par la règle :
  écart antérieur, à ne pas perdre si on régénère `composition_1815_1870.csv`.
- Export `build/web_69_2026-12-24` : circonscriptions de 1820-1830 seules, ces deux communes ; aucun canton, tracé ni nom.
  Versé le même jour avec l'accord d'Adrien. Ancienne version : `build/web_ancien/2026-12-24_15h44m58`. `france.json` non refait.

## 24 décembre 2026 — Louhans dans la 1re de Saône-et-Loire, 1820-1831 (`avant_1945.sql § 269`)

- Demande d'Adrien. La règle mettait le canton de Louhans (7123) dans la 2e avec Chalon. Ses dix rattachements passent de 71-02@1820 à
  71-01@1820 ; Beaurepaire, Montret, Pierre et Saint-Germain-du-Bois restent dans la 2e. Règle, composition et `c15_composition` corrigées.
- Règle rejouée dans une copie : Saône-et-Loire identique au fichier. Essai annulé : pose, rejeu identique, retrait exact. Posé dans
  `histgis`. Chaîne complète non rejouée.
- Export `build/web_71_2026-12-24` : circonscriptions de 1820-1830 seules, ces dix communes ; aucun canton, tracé ni nom.
  Versé le même jour avec l'accord d'Adrien. Ancienne version : `build/web_ancien/2026-12-24_15h51m01`. `france.json` non refait.

## 24 décembre 2026 — Le Mans avant 1855 : la Cité n'est plus isolée (`cartes/coupes_ville.csv`)

- Signalé par Adrien. De 1815 à 1855, Le Mans-2 se réduisait à la Cité (13,5 ha), isolée dans Le Mans-1 ; la rive ouest était à Le Mans-1.
- Cause : les quatre communes annexées en 1855 n'ont pas d'atome. La base découpait donc la commune agrandie, où la ligne de la Sarthe
  s'arrête à l'ancienne limite et ne sépare rien.
- `72181-21` à `-23` (ancienne limite du Mans) et trois ancres de Le Mans-3 partent de 1801 au lieu de 1855, selon la précision d'Adrien du
  1er octobre : Le Mans-3 ne comprend que les communes suburbaines jusqu'en 1892.
- Contrôlé en 1815, 1820, 1840 et 1854 : Le Mans-1 1 121 ha, Le Mans-2 634 ha avec la Cité, Le Mans-3 le reste ; ni trou ni recouvrement dans
  la Sarthe. 1856 et 1880 restent bien coupés. Posé dans `histgis` ; chaîne complète non rejouée.
- Exporté et versé le même jour avec l'accord d'Adrien : trois tracés changés (les fractions du Mans, 1815-1854), aucun rattachement.
  Ancienne version : `build/web_ancien/2026-12-24_15h27m17`.
- **À trancher : Arnage avant 1853.** La commune n'existe dans la base qu'à partir de 1853 ; avant, 421 ha de son sol sont comptés dans Le Mans
  et passent de Le Mans-1 à Le Mans-3. La base met Arnage à Le Mans-1 de 1853 à 1892.

## 24 décembre 2026 — Seine-et-Marne 1820-1831 : 1re au nord, 2e à l'est, 3e à l'ouest (`avant_1945.sql § 270`)

- Demande d'Adrien. La règle (`remonte_1815.py`) partait des numéros de 1863 et mettait Tournan et Brie-Comte-Robert à l'est. Maintenant :
  1re = Meaux ; 2e = Provins et Coulommiers ; 3e = Melun, Brie et Tournan compris, et Fontainebleau. 499 rattachements changent d'unité.
- Seul le contenu de 1820-1831 change dans la composition. 1852-1863, copie de 1820 dans la règle, garde l'ancienne
  disposition (1re Melun, 2e Meaux, 3e Provins avec Brie et Tournan) : décision d'Adrien, 24 décembre 2026.
- Essai annulé : pose, rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export `build/web_77_2026-12-24` : circonscriptions de 1820-1830 seules, ces 499 communes ; aucun canton, tracé ni nom.
  Versé avec l'accord d'Adrien. Ancienne version : `build/web_ancien/2026-12-24_16h26m23`. `france.json` non refait.

## 24 décembre 2026 — Versailles, 1876-1885 et 1889-1919 : Nord dans la 2e, Ouest et Sud dans la 3e (`§ 123`)

- Demande d'Adrien. La ville entière était dans l'unité fictive « Versailles (2-3) ». Six lignes ajoutées à `circo/partition_ville.csv`. En 1880,
  1890 et 1912, les communes rurales des trois cantons étaient déjà rangées ainsi.
- Pose ciblée (`§ 123` ne se rejoue pas seul sur la base finie), essayée puis annulée, puis posée dans `histgis` : 4 rattachements retirés à la
  ville, 12 posés sur ses trois fractions, rien d'autre. `§ 123` à blanc rend « deja » pour les neuf lignes de Versailles.
  Journal : `build/p123_versailles_2026-12-24.log`. Chaîne complète non rejouée.

## 24 décembre 2026 — Niort, 1876-1885 et 1889-1919 : Niort-1 dans la 1re, Niort-2 dans la 2e (`§ 123`)

- Demande d'Adrien, qui vaut aussi pour 1928-1940 : déjà en base depuis le 23 décembre, rien à changer. Avant, la ville était dans l'unité
  fictive « Niort (1-2) ». Quatre lignes ajoutées à `circo/partition_ville.csv`. Les communes rurales des deux cantons étaient déjà rangées ainsi.
- Pose ciblée comme pour Versailles, essayée puis annulée, puis posée dans `histgis` : 2 rattachements retirés à la ville, 4 posés sur ses deux
  fractions, rien d'autre. `§ 123` à blanc rend « deja » pour les six lignes. Journal : `build/p123_niort_2026-12-24.log`. Chaîne complète non rejouée.
- Export `build/web_79_2026-12-24` : circonscriptions de 1876-1884 et 1889-1918 seules ; aucun canton ni nom ; six tracés signalés, 0,00 ha
  d'écart. **Versé le 24 décembre à 16 h 37**, accord d'Adrien : 79 seul, identique fichier par fichier à l'export. Version précédente :
  `build/web_ancien/2026-12-24_16h37m59`. `france.json` non refait.
- Export `build/web_78_2026-12-24` (Versailles) : circonscriptions de 1876-1884 et 1889-1918 seules ; aucun canton ni nom.
  Neuf tracés changent ces années-là : la ville, dessinée sur `atom_geom`, cède 26,6 ha à ses voisines (Viroflay 14,3 ; Le Chesnay 5,4 ; Rocquencourt
  5,2 ; Buc 1,5 ; Bailly 0,2), comme en 1928-1940. En 1885-1888 et 1919-1927, l'ancien contour reste. Saint-Cloud : 0,4 ha, dates de version.
  **Versé le 24 décembre à 19 h 13**, accord d'Adrien : 78 seul, identique fichier par fichier à l'export. Version précédente :
  `build/web_ancien/2026-12-24_19h13m13`. `france.json` non refait.

## 24 décembre 2026 — Cantons cédés en 1815, commune par commune (`avant_1945.sql § 272`)

- Demande d'Adrien : les cantons ajoutés en 1815 étaient d'un seul bloc. 420 communes (08 : 184, 57 : 116, 67 : 70, 59 : 50) au lieu de 23 atomes ;
  contours de cantons inchangés, 1815 seulement. Fabrication : `cantons/cedes_1815/par_commune.py`, noms dans `noms_1815.csv`.
- Communes nées après 1815 rendues à leur commune mère, réunions postérieures sous les deux noms (Wikipédia fr et de). Une quinzaine de communes
  supprimées depuis (Mogimont, Botassart…) manquent : leur limite est inconnue.
- **À trancher** : la liste de fr.wikipedia, sans source pour ces cantons, contredit l'atlas pour une quinzaine de communes des Ardennes (Agimont,
  Heer, Vonêche, Silenrieux…). L'atlas est gardé.
- Essai annulé : rejeu identique, retrait exact. Posé dans `histgis` avec l'accord d'Adrien. Export `build/web_272_2026-12-24`.
- Premier passage de l'export : PostgreSQL s'est arrêté à 20 h 17 (signal 11 dans libgeos, `carte_partition_atome('1919-12-01', '57')`)
  et a redémarré seul ; données contrôlées, intactes. Second passage de 57, 59 et 67 sans incident. Cause non établie.
- Export contre carte servie : seule 1815 change (08 +184 −10 communes, 57 +116 −4, 59 +50 −4, 67 +70 −5) ; 88 communes
  françaises de la frontière bougent de 1,4 ha au plus, par la grille de 25 m. Contrôlé aussi par la session de coordination.
- **En ligne le 24 décembre à 22 h 12** avec l'accord d'Adrien ; fichiers servis identiques à l'export, vu à l'écran.
  Sauvegarde : `build/web_ancien/2026-12-24_22h12m48`.

## 24 décembre 2026 — Albert (Somme) dans la 5e, 1852-1857 (`avant_1945.sql § 271`)

- Demande d'Adrien. La règle de 1852 partait de celle de 1857, où Albert est dans la 4e, sans déplacer le canton. 26 rattachements passent
  de 80-04@1852 à 80-05@1852 ; rien ne change en 1857-1863. Photo de l'atlas non relue.
- Règle (`circo/remonte_1815.py`), ligne de `composition_1815_1870.csv` et `c15_composition` corrigées. Les deux circonscriptions restent d'un
  seul tenant. Essai annulé : rejeu identique, retrait exact. Appliqué à `histgis` avec son accord. Export `build/web_80_2026-12-24`.
- Contrôlé par la session de coordination, puis versé le même jour avec l'accord d'Adrien : seules les circonscriptions de 1852-1856 changent.
  Ancienne version : `build/web_ancien/2026-12-24_19h12m56`. `france.json` non refait.

## 24 décembre 2026 — Le Havre : limite 5e/6e canton de 1982-2013 reprise sur le plan de 1986 (`cartes/coupes_ville.csv`)

- Page « Le Havre » (1958-1986 et 1986) de Gaudillère, photographiée par Adrien. `76351-1982-v-vi` n'était qu'une hypothèse, et le plan la
  contredit : le 5e est compact, au nord du 1er et du 2e ; le 6e va d'un seul tenant de la côte au 4e. Ligne refaite, deux ancres déplacées.
- Le 5e fait 136,6 ha, le 6e 341,9 ha ; neuf fractions, aucune perte en 1985, 2000 et 2012. Circonscriptions de 1986 inchangées ; celles de
  juin 2012 suivent (5e et 6e n'y sont pas ensemble).
- Approché : plan schématique, recalé à 27-67 m ; environ 250 m en ligne droite entre la rue du 329e et la rue de Tourneville. La population ne
  départage pas les deux tracés (5e à -2,2 % contre +2,6 %) : c'est le plan qui décide.
- **Non modifiée : la limite 3e/4e de 1919-1964 au sud-est.** Le plan s'arrête aux quais et ne dit rien des 880 ha au sud. Le raccord
  `76351-1919-port-est` reste tracé à la main.
- Posé dans `histgis` par une mise à jour ciblée ; `§ 98` et chaîne complète non rejoués. Exporté, contrôlé contre la base par la session de
  coordination et versé le même jour avec l'accord d'Adrien : deux tracés, 1982-2012, aucun rattachement. Ancienne version :
  `build/web_ancien/2026-12-24_16h51m22`. `france.json` non refait.

## 24 décembre 2026 — Blanquefort (Gironde) dans la 2e, 1852-1857 (`avant_1945.sql § 273`)

- Demande d'Adrien. La règle de 1852 rangeait le canton dans la 4e, avec le Médoc et Blaye. 9 rattachements passent de 33-04@1852 à
  33-02@1852 ; rien ne change en 1857-1870 (1re). Photo de l'atlas non relue.
- Règle (`circo/regles_1815_1870.py`), ligne de `composition_1815_1870.csv` et `c15_composition` corrigées. Essai annulé : rejeu identique,
  retrait exact. Posé dans `histgis`. Chaîne complète non rejouée. Export `build/web_33_2026-12-24`, **versé** le
  24 décembre à 22 h 57, accord d'Adrien : 33 seul, identique à l'export. Ancienne version : `build/web_ancien/2026-12-24_22h57m44`. `france.json` non refait.

## 24 décembre 2026 — Bourgueil (Indre-et-Loire), découpage de 1986 : reste dans la 5e

- Demandé dans la 4e, posé (`circo_1986_2012.sql § 51`), puis annulé le même soir après vérification demandée par Adrien. Base et
  `circo/circo_1986_correctifs.csv` remis comme avant ; carte jamais touchée. Journaux : `build/p51_bourgueil.log`, `build/p51_bourgueil_annule.log`.
- Pour la 5e : loi 86-1197 (JO du 25 novembre 1986, p. 14177, relue en image), texte définitif du Sénat, tableau du ministère, Wikipédia (trois pages).
- La 4e est celle de 1958-1986 : six communes sur huit ; Continvoir et Gizeux, venues de Langeais en 1977, y sont dans la 2e.

## 24 décembre 2026 — Noailles (Oise) dans la 1re, 1863-1870 (`avant_1945.sql § 274` et `§ 275`)

- Demande d'Adrien. La première lecture de l'atlas mettait le canton dans la 2e, avec Méru. 22 rattachements passent de 60-02@1863 à
  60-01@1863, puis, Adrien ayant regardé l'atlas pour 1869-1870, 22 de 60-02@1869 à 60-01@1869. 1852-1863 : déjà la 1re.
  Méru, lu en même temps, est bien dans la 2e en 1863-1870 (confirmé par Adrien).
- Aucun texte pour recouper : photo de l'Oise (première série) absente du disque, Wikipédia muette sur 1863-1870.
- Règles (`circo/regles_1815_1870.py`), deux lignes de `composition_1815_1870.csv` et `c15_composition` corrigées. Essais annulés : rejeu
  identique, retrait exact, 1re et 2e d'un seul tenant. Posé dans `histgis`. Chaîne complète non rejouée. Export `build/web_60_noailles_2026-12-24`, **versé** le
  24 décembre à 22 h 57, accord d'Adrien : 60 seul, identique à l'export. Ancienne version : `build/web_ancien/2026-12-24_22h57m51`. `france.json` non refait.

## 24 décembre 2026 — Dannemarie (Haut-Rhin) dans la 3e, 1863-1869 (`avant_1945.sql § 276`)

- Demande d'Adrien, **vérifiée sur l'atlas** (p. 507, photo 67) : la limite passe entre Dannemarie et Fontaine, Delle, Cernay. Première lecture
  fautive. 27 rattachements passent de 68-04@1863 à 68-03@1863 ; 1852-1863 et 1869-1870 étaient déjà dans la 3e, conformes à l'atlas.
- Règle, ligne de `composition_1815_1870.csv` et `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact, quatre
  circonscriptions d'un seul tenant. Posé dans `histgis`. Chaîne complète non rejouée. Export `build/web_68_dannemarie_2026-12-24`, **versé** le
  24 décembre à 22 h 57, accord d'Adrien : 68 seul, identique à l'export. Ancienne version : `build/web_ancien/2026-12-24_22h57m55`. `france.json` non refait.
- Mulhouse-Nord et -Sud, cernés sans chiffre en 1863-1869 : gardés dans la 2e, décision d'Adrien.

## 24 décembre 2026 — Tarare (Rhône) dans la 4e, 1852-1863 (`avant_1945.sql § 277` et `§ 278`)

- Demande d'Adrien pour 1852-1857 (`§ 277`), **vérifiée sur l'atlas** (p. 512) : trait épais entre Tarare et Le Bois-d'Oingt, trait fin avec
  Thizy. La p. 513 trace la même limite en 1857-1863, dont la règle reprend celle de 1852 : corrigé aussi, à part (`§ 278`).
- 16 rattachements par période, de la 1re à la 4e. La 1re est en deux morceaux (Le Bois-d'Oingt et Anse ; Lyon), comme sur l'atlas. Dès 1863 : 3e, inchangé.
- Règle, deux lignes de `composition_1815_1870.csv` et `c15_composition` corrigées. Essais annulés : rejeu identique, retrait exact. Posé dans
  `histgis`. Chaîne complète non rejouée, export non lancé.
- Villeurbanne et ses voisines en 1852-1857 : entrée suivante.

## 24 décembre 2026 — Villeurbanne, Bron, Vaulx-en-Velin et Vénissieux dans la 4e de l'Isère, 1852-1857 (`avant_1945.sql § 279`)

- Signalé et décidé par Adrien : l'atlas ne les dessine dans le Rhône qu'en 1857. La première lecture avait pris La Guillotière (p. 512) pour le
  canton de Villeurbanne. Décret du 24 mars 1852, postérieur à la fixation des circonscriptions : elles votent avec Meyzieu et Saint-Symphorien-d'Ozon.
- 4 rattachements de 69-03@1852 à 38-04@1852 ; leur canton reste dans le Rhône. Les deux circonscriptions sont d'un seul tenant. Essai annulé :
  rejeu identique, retrait exact. Posé dans `histgis`. La composition donne toujours le canton à la 3e du Rhône : `§ 279` reste nécessaire après un rebuild.
- 38 et 69 (avec Tarare) versés ensemble le 25 décembre, accord d'Adrien. Version d'avant : `build/web_ancien/2026-12-25_00h15m37` (38) et `_00h15m43` (69).
- **À faire par Adrien** : remplacer sur Wikipédia la carte de l'Isère de 1852-1856, une fois le 38 versé.

## 24 décembre 2026 — Issy-l'Évêque (Saône-et-Loire) dans la 3e, 1863-1870 (`avant_1945.sql § 280`)

- Demande d'Adrien, **vérifiée sur l'atlas** (p. 533, photo 76) : trait épais avec Mesvres, trait fin avec Bourbon-Lancy, Gueugnon et
  Toulon-sur-Arroux. Le reste de la carte de 1863-1870, relu, correspond à la règle.
- 7 rattachements de 71-01@1863 à 71-03@1863 ; les cinq circonscriptions sont d'un seul tenant. Règle, composition et `c15_composition` corrigées.
  Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export `build/web_71_issy_2026-12-24`, versé le 25 décembre, accord d'Adrien. Version d'avant : `build/web_ancien/2026-12-25_10h07m43`.

## 24 décembre 2026 — Sarthe 1831-1848 : Marolles-les-Braults dans la 7e, Le Mans-2 dans la 2e (`avant_1945.sql § 281` et `§ 282`)

- Demandes d'Adrien : Marolles en 7e, et vérifier les cantons du Mans. **Atlas relu agrandi** (p. 538, photo 78). Marolles : traits épais vers
  Mamers, Bonnétable et Ballon, trait fin vers Beaumont. Le Mans : la 1re est la seule bande de Le Mans I ; Le Mans II et III portent un « 2 ».
- `§ 281` : 18 rattachements de 72-06@1831 à 72-07@1831. `§ 282` : 7 rattachements de 72-01@1831 à 72-02@1831, fraction `20932#7220` comprise.
  Le Mans-1 (1re) et Le Mans-3 (2e) étaient justes. Règle, composition et `c15_composition` corrigées.
- Essais annulés : rejeu identique, retrait exact ; circonscriptions d'un seul tenant, sauf la 7e (enclave de Montmirail, dessinée par l'atlas).
  Posé dans `histgis`. Chaîne complète non rejouée.
- Vu à la même relecture : La Suze, Écommoy, Ballon et Marolles en 1852-1870, entrée suivante.

## 24 décembre 2026 — Sarthe : La Suze et Écommoy dans la 3e (1831-1848), Ballon et Marolles dans la 1re (1852-1870) (`avant_1945.sql § 283` et `§ 284`)

- Trouvé en relisant l'atlas (p. 538, photo 78), corrigé sur décision d'Adrien. La Suze et Écommoy sont fermées de traits épais vers Le Mans et
  tiennent à Loué par un trait fin. Marolles tient à Ballon, et Ballon à Le Mans I et à Montfort, par des traits fins.
- `§ 283` : 21 rattachements de 72-02@1831 à 72-03@1831. `§ 284` : 31 rattachements de 72-04@1852 à 72-01@1852. Règle, composition et
  `c15_composition` corrigées. Les onze circonscriptions de 1831 et 1852 relues : conformes à l'atlas.
- Essais annulés : rejeu identique, retrait exact ; d'un seul tenant, sauf la 7e de 1831. Posé dans `histgis`. Chaîne complète non rejouée.
- Export de `§ 281` à `§ 284`, `build/web_72_2026-12-24_soir`, versé le 25 décembre, accord d'Adrien. Version d'avant : `build/web_ancien/2026-12-25_10h07m45`.

## 24 décembre 2026 — Mayotte : cantons et circonscriptions de 2011-2012 (`outremer.sql § 290`)

- Signalé par Adrien. Mayotte était dessinée sans couleur et sans année servie : le fichier du ministère que lit `§ 40` ne la contient pas.
- Cantons : un par commune (`CODE_CANT` de GEOFLA, noms concordants 16 sur 16) ; Mamoudzou réunit ses trois cantons, convention de `§ 129`.
- Circonscriptions : tableau de l'ordonnance 2009-935 lu dans le rapport de l'Assemblée n° 1949. Une seule en 2011 ; deux en 2012,
  Mamoudzou partagée entre elles (I et II dans la 1re, III dans la 2e).
- 51 rattachements, 5 unités ; rejeu identique, les autres territoires inchangés. Numéro 290 pris à l'écart, `§ 285` étant en cours ailleurs.
- Rien avant le 31 mars 2011 dans ce passage : voir `§ 291`.

## 24 décembre 2026 — Le Havre 1928-1940 coupé entre ses deux circonscriptions (`avant_1945.sql § 285`)

- Photo de l'atlas envoyée par Adrien, et sa remarque : « la superposition n'est pas jolie » (la circonscription suivait les quais, les cantons
  prenaient les bassins). La ville entière était dans l'unité fictive « Le Havre (1-2) ».
- Source : loi du 21 juillet 1927 (JO du 22, p. 7574, vue 30 du djvu de `sources/circo_1927/`). Le Havre-1 : 1er, 2e, 3e cantons, partie urbaine du 4e et
  sections 81, 82, 83, 91, 93. Le Havre-2 : le reste du 4e, 5e, 6e, sept communes de Montivilliers (déjà en base). L'atlas donne les rues ; les deux concordent.
- Posé : l'unité Le Havre-1 (`U76V3@1928`), deux fractions `16833#c28-*`, la ligne `76351-c28-1`. Quatre raccords droits (174, 186, 246 et 433 m),
  surtout dans le port, qui a changé : dits dans la note. Dossier : `cartes/sorties/decoupes/76351_le-havre/circo28/`.
- Essai annulé puis pose : `99` accepte la ville (refus vide) ; cantons et circonscriptions ont le même contour (0,000 ha d'écart, 445 ha avant) ;
  des communes voisines bougent au bord, de 5,4 ha au plus dans l'export (Gonfreville-l'Orcher). Annulation éprouvée. Ni `98` ni la chaîne entière n'ont été rejoués : la ligne et les ancres
  sont insérées à l'identique des CSV (comparés, aucun écart).
- **Reste** : de 1876 à 1928, la ville entière dans une seule unité garde les deux contours (445 ha d'écart en 1880, 1900 et 1924). Le remède est dans `99`
  (donner à la mère le contour de ses fractions) et toucherait d'autres villes : non fait. En 1889-1919, la ville est encore dans « Le Havre (1-2) », non coupée.
- Export `build/web_76_havre_2026-12-24`, versé le 25 décembre, accord d'Adrien. Version d'avant : `build/web_ancien/2026-12-25_10h07m47`.

## 25 décembre 2026 — Mayotte remontée à 1977 (`outremer.sql § 291`)

- Décision d'Adrien, sur la règle du Pacifique (`§ 135`) : la borne est le premier député, élu le 13 mars 1977 (Sycomore), pas le statut.
- Circonscription unique jusqu'en 2012. Cantons au décret 77-509 du 18 mai 1977 (JO p. 2836, table de 1977) : un par commune.
  Mamoudzou : un canton jusqu'au décret 94-41 du 13 janvier 1994, trois ensuite. Une page de Wikipédia dit 1985 ; les autres et
  statoids.com disent 1994. **Aucun des deux décrets n'a été lu** : Légifrance refuse les lectures automatiques.
- 52 rattachements, 2 unités ; rejeu identique, les autres territoires inchangés. `AN_DEBUT_DOM` et le motif de borne passent à 1977.
- Export : `build/web_976_2026-12-25`, versé le 25 décembre à 10 h 07 sur accord d'Adrien ; version précédente dans `build/web_ancien/2026-12-25_10h07m16`.

## 25 décembre 2026 — Oléron et Saujon, 1928-1940 : la loi est gardée, rien ne change

- Adrien a proposé Oléron dans La Rochelle et Saujon dans Marennes. La loi du 21 juillet 1927 (JO du 22, p. 7552-7553, relue) met Le Château et
  Saint-Pierre dans Marennes, Saujon dans Saintes. Les totaux imprimés de Marennes (55 718) et de La Rochelle (85 747) tombent juste sur cette composition.
- La proposition est la composition de 1815 ; Wikipédia écrit « Même découpage qu'en 1815 » pour 1928-1940. Page 1928-1940 de l'atlas non vue ;
  rectificatifs éventuels au JO non dépouillés. **Décision d'Adrien : garder la loi.** Les `§ 198` et `§ 253` restent ; aucune écriture en base.
- **À faire par Adrien** : corriger cette phrase dans « Liste des circonscriptions législatives de la Charente-Maritime ».

## 25 décembre 2026 — Cologne (Gers) dans la 4e, 1831-1848 (`avant_1945.sql § 286`)

- Demande d'Adrien. Lève le doute écrit le 21 décembre : le canton était dans la 1re par héritage d'une lecture de 1815 corrigée depuis. Le découpage
  de 1831 est celui de 1815 (Wikipédia, liste des circonscriptions du Gers) : Cologne suit Lombez. Page de l'atlas absente de `photos/`, non relue.
- 13 rattachements de 32-01@1831 à 32-04@1831 ; les cinq circonscriptions sont d'un seul tenant. Règle, composition et `c15_composition` corrigées.
  Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export `build/web_32_cologne_2026-12-25` (1831-1847, 13 communes, rien d'autre), versé le 25 décembre, accord d'Adrien. Version d'avant : `build/web_ancien/2026-12-25_11h06m15`.

## 25 décembre 2026 — Brie-Comte-Robert et Tournan-en-Brie (Seine-et-Marne) dans la 1re, 1852-1863 (`avant_1945.sql § 287`)

- Vérifié sur l'atlas (page qui suit la p. 598) : 1852-1863 a le découpage de 1820-1831, renuméroté : 1re de 1852 = 3e de 1820, 2e = 1re, 3e = 2e. Les deux
  cantons vont donc avec Melun et Fontainebleau, dans la 1re. Remplace la décision du 24 décembre, qui les laissait dans la 3e (`§ 270`).
- 30 rattachements de 77-03@1852 à 77-01@1852 ; les trois circonscriptions sont d'un seul tenant. Règle (`remonte_1815.py`), composition et
  `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export commun avec Lagny (entrée suivante) : `build/web_77_2026-12-25`, ces 30 et 13 communes seules. **Versé le 25 décembre à 11 h 53** par la
  session de coordination, accord d'Adrien. Version précédente : `build/web_ancien/2026-12-25_11h53m15`. `france.json` non refait.

## 25 décembre 2026 — Canton de Lagny-sur-Marne : treize communes dans la 8e, 1986-2012 (`circo_1986_2012.sql § 51`)

- Demande d'Adrien (« Lagny en 8e en 1986 »). Le tableau de 1986 partage le canton (Sénat, texte n° 6 du 24 octobre 1986, rangé dans `sources/circo_1986/` ;
  Wikipédia concorde ; le JO de la loi 86-1197 lui-même n'a pas été lu) : Gouvernes, Lagny-sur-Marne, Pomponne et Saint-Thibault-des-Vignes à la 7e ;
  Carnetin, Chalifert, Chanteloup, Chessy, Conches, Coupvray, Dampmart, Guermantes, Jablines, Jossigny, Lesches, Montévrain et Thorigny à la 8e.
- La base avait ces treize communes dans la 5e : le tableau du ministère y met en bloc le futur canton de Thorigny (7743). Bailly-Romainvilliers,
  Magny-le-Hongre et Serris, alors du canton de Crécy, restent dans la 5e. Les quatre de la 7e étaient justes.
- Treize lignes dans `circo/circo_1986_correctifs.csv`, `§ 51` rejoué : 13 rattachements de 77-05@1986 à 77-08@1986, rien d'autre. 5e, 7e et 8e d'un seul
  tenant. Essai annulé : rejeu identique, retrait exact. Chaîne complète non rejouée.

## 25 décembre 2026 — Seine-et-Oise 1815-1820 : un seul collège de Versailles (`avant_1945.sql § 288`)

- Signalé par Adrien. Le canton de Marly-le-Roi formait seul un « collège de Versailles-3 » inexistant. La règle reprend Versailles-1 de 1876, qui ne
  contient pas Marly ; le canton oublié gardait son nom de 1876. L'atlas (planche de 1815, relue) le met dans l'unique collège de Versailles.
- 16 rattachements de 78-Versailles-3@1815 à 78-Versailles@1815, d'un seul tenant. Règle (`remonte_1815.py`), composition et `c15_composition` corrigées.
  Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée. L'unité Versailles-3@1815 reste, vide.
- Même défaut en 1820-1831 et 1831-1848 : entrée suivante.

## 25 décembre 2026 — Marly-le-Roi (Seine-et-Oise) dans la 4e, 1820-1831, et la 2e, 1831-1848 (`avant_1945.sql § 289`)

- Trouvé en corrigeant 1815, posé sur décision d'Adrien. L'atlas (planches de 1820-1831 et 1831-1848, relues) : traits fins avec Poissy, Saint-Germain et
  Sèvres. La règle de 1831 met maintenant Marly dans la 2e ; 1820 et 1815 en découlent. Plus aucun rattachement à « Versailles-3 » avant 1876.
- 32 rattachements : 16 vers 78-04@1820, 16 vers 78-02@1831. La 2e de 1831 est en deux morceaux (Palaiseau à part), comme sur l'atlas. Composition et
  `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export de `§ 288` et `§ 289` : `build/web_78_2026-12-25`, versé le 25 décembre à 12 h 22, accord d'Adrien, contrôlé aussi par la coordination (servi = export ; ancienne version `build/web_ancien/2026-12-25_12h22m17`).

## 25 décembre 2026 — Somme 1857-1863 : Gamaches, Hallencourt, Moyenneville dans la 1re, Albert dans la 5e (`avant_1945.sql § 292`)

- Demande d'Adrien, conforme à l'atlas (planche de 1857-1863, relue). La règle partait de celle de 1863 et ne déplaçait que Corbie.
- 78 rattachements : 52 de 80-02@1857 à 80-01@1857, 26 de 80-04@1857 à 80-05@1857. La 1re est en deux morceaux (Amiens à part), comme sur l'atlas.
  Règle (`remonte_1815.py`), composition et `c15_composition` corrigées ; 1852-1857 inchangé. Essai annulé : rejeu identique, retrait exact. Posé dans
  `histgis`. Chaîne complète non rejouée.
- Mêmes écarts en 1863-1869 et 1869-1870 : entrée suivante.

## 25 décembre 2026 — Somme 1863-1870 : cinq cantons remis selon l'atlas (`avant_1945.sql § 293`)

- Trouvé en contrôlant la correction de 1857, posé sur décision d'Adrien ; planches de 1863-1869 et 1869-1870 relues. Gamaches, Hallencourt et
  Moyenneville dans la 1re (2e en base) aux deux périodes ; en 1863-1869, Albert dans la 5e (4e en base) et Conty dans la 4e (1re en base).
- 157 rattachements : 52, 26 et 27 en 1863, 52 en 1869. La 1re (Amiens à part) et la 4e de 1863 (Villers-Bocage à part) sont en deux morceaux, comme
  sur l'atlas. Règle corrigée à la source (1869, puis 1863) ; 1857 et 1852 en sortent inchangés. Composition et `c15_composition` corrigées. Essai
  annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée.
- Export de `§ 292` et `§ 293` : `build/web_80_2026-12-25`, versé le 25 décembre à 12 h 10.

## 25 décembre 2026 — Toulon 1914-1919 et 1928-1940 (`circo_1945_1986.sql § 123`, `avant_1945.sql § 294`)

- 1914-1919, demande d'Adrien : 2e et 3e cantons dans Toulon-1, 1er et 4e dans Toulon-2. La ville était dans l'unité fictive « Toulon (1-2) ». La base
  nomme le 1er canton « Toulon-Est » (il est à l'ouest) et le 2e « Toulon-Ouest ». Quatre lignes dans `circo/partition_ville.csv`, unité `U83V1@1914`
  créée. Pose ciblée, essayée puis annulée, puis posée : 1 rattachement retiré, 4 posés ; `§ 123` à blanc rend « deja ».
  Journal : `build/p123_toulon_2026-12-25.log`.
- 1928-1940, plan de Gaudillère photographié par Adrien (arrêté préfectoral du 2 avril 1928) : le 1er canton est coupé, l'est dans Toulon-1 avec les 2e et
  3e, l'ouest dans Toulon-2 ; le 4e dans Toulon-3. Lignes `83137-c28-1` et `-2` (`cartes/coupes_ville_circo.csv`), trois fractions `37812#c28-*`, unité
  `U83V1@1928`. Conforme : 1 681,8, 2 437,4 et 281,9 ha. Approché : raccords de 124 et 80 m (rue du Roi-René en impasse, rue Antoine réduite), 415 m par
  les rues au bout du boulevard du Faron. Tableau de la loi de 1927 non relu pour le Var (pas de lecteur DjVu sur la machine).
- `§ 98` joué le 25 décembre (0 erreur) : seules les deux lignes et les trois ancres `83137-c28` s'ajoutent. `§ 294` posé ensuite. Découpage réel en 1928
  et 1939 : 1 685,2, 2 441,0 et 281,9 ha, soit toute la ville (4 408,1). La recette de `98` dit « LIGNE QUI NE FERME PAS » pour `83137 circo` :
  elle passe avant `294` et juge 1945, où aucune ligne n'est en vigueur. Fausse alerte, qui reviendra à chaque rebuild. Export du 83 à faire.

## 25 décembre 2026 — Vaucluse 1820-1831 : la 1re au sud, la 2e au nord (`avant_1945.sql § 295`)

- Demande d'Adrien, conforme à l'atlas (p. 649, relue). La règle copiait 1869, avec un doute écrit. Maintenant : 1re = arrondissements d'Avignon
  (Bédarrides compris) et d'Apt ; 2e = Orange et Carpentras, avec Pernes, Mormoiron et Sault. 125 rattachements changent (59 et 66).
- Règle, composition et `c15_composition` corrigées. 71 et 80 communes ; la 2e est en deux morceaux (enclave de Valréas). Essai annulé : rejeu
  identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée. Export à faire.

## 25 décembre 2026 — Vendée 1815-1820 : Rocheservière et Le Poiré-sur-Vie dans Napoléon (`avant_1945.sql § 296`)

- Demande d'Adrien, conforme à l'atlas (planche de 1815, relue). La règle prenait pour Les Sables-d'Olonne la 3e de 1869, avec ces deux cantons.
  14 communes changent. Napoléon et Fontenay d'un seul tenant ; Les Sables, trois morceaux (Noirmoutier, L'Île-d'Yeu). Compatible avec `cantons.sql § 241`.
- Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée. Export à faire.

## 25 décembre 2026 — 1831-1848 : les numéros de l'atlas en 77, 79, 84, 86 et 89 (`avant_1945.sql § 297`)

- Ces cinq départements gardaient les noms de 1815 (« collège d'Apt »), les 81 autres ont des numéros. Décision d'Adrien, d'après l'atlas :
  77 Melun, Meaux, Fontainebleau, Provins, Coulommiers ; 79 Niort, Melle, Parthenay, Bressuire ; 84 Avignon, Orange, Carpentras, Apt ;
  86 Poitiers, Châtellerault, Civray, Loudun, Montmorillon (l'atlas imprime « 2ème » : coquille) ; 89 Auxerre, Avallon, Joigny, Sens, Tonnerre.
- 23 unités créées, 1 821 rattachements renommés, aucun territoire changé. Règles, composition et `c15_composition` corrigées. Essai annulé : rejeu
  identique, retrait exact. Posé dans `histgis`. Chaîne complète non rejouée. Exports à faire (le 77 est à refaire).

- **Somme (`§ 292`, `§ 293`) versée le 25 décembre 2026 à 12 h 10**, accord d'Adrien, contrôlée aussi par la coordination : circonscriptions de 1857 à 1869 seules changées, servi = export. Ancienne version : `build/web_ancien/2026-12-25_12h10m03`.

## 25 décembre 2026 — Yonne 1820-1831 : la 1re au nord, la 2e au milieu, la 3e à l'est (`avant_1945.sql § 298`)

- Demande d'Adrien, conforme à l'atlas (p. 675, relue). La règle gardait les numéros de 1852 : les cantons cités par l'atlas étaient dans la
  bonne circonscription, mais Auxerre et Sens-Joigny étaient inversés. Les limites de la 1re et de la 2e changent donc aussi. 240 rattachements changent (94 et 146). Aillant, Charny, Bléneau, Saint-Fargeau (1re), Chablis, Vermenton,
  Coulanges-sur-Yonne (2e) et toute la 3e gardent leur numéro.
- Règle, composition et `c15_composition` corrigées. Trois circonscriptions d'un seul tenant. Essai annulé : rejeu identique, retrait exact. Posé
  dans `histgis`. Chaîne complète non rejouée. Export à faire, avec les numéros de 1831-1848 (`§ 297`).

## 25 décembre 2026 — Le Bourget (Seine-Saint-Denis) dans la 3e, 1986-2012 (`circo_1986_2012.sql § 51`)

- Demande d'Adrien. Le tableau de 1986 (Sénat, texte n° 6 du 24 octobre 1986) nomme la « Commune du Bourget » à la 3e, avec Aubervilliers et La Courneuve ;
  l'atlas (relu en gros plan) et Wikipédia concordent. Le JO de la loi 86-1197 n'a pas été lu. Dugny reste dans la 4e, Drancy dans la 5e.
- La base l'avait dans la 4e : lecture fausse de la même carte de l'atlas, le 24 octobre (`resoudre_1986_partage.py`, annoté).
- Une ligne dans `circo/circo_1986_correctifs.csv`, `§ 51` rejoué : un rattachement change, rien d'autre. 3e, 4e et 5e d'un seul tenant. Essai annulé,
  puis posé. Chaîne complète non rejouée. Export du 93 à faire.

## 25 décembre 2026 — Traits de circonscription qui dépassent (Val-de-Marne) : fentes d'arrondi à l'export

- Signalé par Adrien sur la carte du 94, 1967-1986. En base les communes se touchent. L'arrondi à 25 m de l'export ouvre des fentes de quelques mètres
  sur 0,8 à 2,4 km : une ligne de coupe de ville bute sur la limite d'une voisine en un point que celle-ci n'a pas. `sans_miettes` bouche les trous de
  moins d'un hectare ; ceux-ci font de 1,03 à 1,29 ha (Ivry/Vitry, Créteil/Bonneuil/Saint-Maur, Alfortville/Vitry, Alfortville/Maisons-Alfort).
- Remède : option `--points-communs` de `cartes/export_web.py` (chaque commune reçoit les points de ses voisines, à 5 cm près, avant l'arrondi). Essai à
  cinq dates, 1970 à 2005 : plus aucune fente, moins de 0,2 m² d'écart par commune. En option : sans elle, l'export est inchangé.
- Même défaut, de 1815 à 2012 selon le cas, sur la carte servie de 12 autres départements : 03, 21, 22, 28, 29, 32, 44, 55, 56, 57, 59, 64. À réexporter
  avec l'option, si Adrien le veut. Export du 94 : `build/web_94_num_2026-12-25`.
- **Départements à toujours exporter avec `--points-communs` : 94.** Sans l'option, les fentes se rouvrent. Liste tenue aussi dans
  `cartes/web/LISEZMOI.md`. En faire le défaut est à décider après comparaison.

- **Vaucluse, Vendée, Yonne et Seine-Saint-Denis (`§ 295` à `298`, `§ 51` pour Le Bourget) versés le 25 décembre 2026 vers 13 h 28**, accord d'Adrien, contrôlés aussi par la coordination ; servi = export. Anciennes versions dans `build/web_ancien/` : 84 `2026-12-25_13h27m57`, 85 `2026-12-25_13h28m00`, 89 `2026-12-25_13h28m02`, 93 `2026-12-25_13h28m30`. Les mentions « Export à faire » de ces quatre entrées sont donc closes ; restent 77, 79, 86 pour `§ 297`.

## 25 décembre 2026 — Guadeloupe et Martinique avant 1946 (`outremer.sql § 299`)

- Demande d'Adrien. Rien n'était posé avant 1946. Maintenant : Guadeloupe de 1881, Martinique de 1885, jusqu'à 1946 (vide de 1941 à octobre 1945, comme la
  métropole). Deux circonscriptions, sauf 1885-1889 et 1919-1928 (scrutin de liste, la colonie entière). Aucun canton posé avant 1946.
- 1928-1940 et 1945 : tableau de la loi du 21 juillet 1927 (JO du 22, p. 7579, vue 35 du djvu). Le djvu se lit par `libdjvulibre` appelée en `ctypes`,
  texte compris : le « pas de lecteur DjVu » noté pour Toulon est levé, le tableau du Var peut être relu.
- Guadeloupe 1881-1919 : même composition qu'en 1927, d'après les articles de Wikipédia par élection ; textes de 1881 et 1889 non lus.
- Martinique 1889-1919 : page de l'atlas non photographiée, lue par transparence sur la photo 136. Nord (jusqu'à Case-Pilote et au Robert) dans la 2e, sud
  dans la 1re ; Wikipédia (1906) concorde. Confirmé ensuite sur photo, voir plus bas. Martinique 1881-1885 : planche à part, illisible, non posée ce jour-là à midi ; posée le soir, voir plus bas.
- 362 rattachements, 14 unités. Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`. `AN_DEBUT_DOM` : 1881 et 1885. Chaîne complète non rejouée.
- `§ 126` fait commencer le scrutin de liste au 19 mars 1946 ; l'atlas garde les deux circonscriptions jusqu'en novembre 1946. Sans effet sur la carte (planche de décembre).
- Export `build/web_971_972_2026-12-25`, vérifié dans la page, **non versé**. `france.json` non refait.
- Photo de Fort-de-France 1986 envoyée par Adrien (2e et 3e circonscriptions, avec les rues) : `photos/1940_1995/fort_de_france_1986.jpg`. Découpe non
  faite : les tables `om_*` ne savent pas couper une commune.

## 25 décembre 2026 — La Réunion avant 1946 (`outremer.sql § 300`)

- Demande d'Adrien. Même modèle que `§ 299` : deux circonscriptions de 1881 à 1946, sauf 1885-1889 et 1919-1928 (scrutin de liste, toute la colonie) ; vide de
  1941 à octobre 1945. Aucun canton posé avant 1946. 144 rattachements, 8 unités. Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`.
- **Sainte-Rose** : 2e avant 1919 (Wikipédia, d'après l'atlas ; l'article de 1906 le dit aussi), 1re par la loi de 1927 (JO, image relue). Wikipédia étend à tort
  la première composition jusqu'à 1946.
- 1928-1940 et 1945 : tableau de la loi du 21 juillet 1927, auquel renvoie le texte de 1945. 1881-1919 : Wikipédia citant l'atlas ; **page de l'atlas non vue**,
  textes de 1881 et 1889 non lus. Les communes créées depuis suivent leur commune mère.
- `AN_DEBUT_DOM` : 1881. Chaîne complète non rejouée.

- **94, contrôle de l'export `--points-communs`** (moi et la coordination, 25 décembre) : plus de fente visible ; rattachements, cantons et noms inchangés ;
  bords avec 75, 77, 91, 92 et 93 inchangés à partir de 1976. Réserve : 7,65 ha à Fontenay-sous-Bois vers (660700, 6862013), vides sur la carte du 94
  en 1968-1975, y sont maintenant dessinés comme en base ; mais le 93 dessine la même bande dans Montreuil (`23806#9316`). Le chevauchement des
  deux départements passe de 21,4 à 29,6 ha ; il existait déjà après 1976. À qui revient cette bande : non tranché. L'option n'y est pour rien.

- **Val-de-Marne sans les traits en trop versé le 25 décembre 2026**, accord d'Adrien ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_13h44m10`.

- **Toulon, export du 83** (`build/web_83_num_2026-12-25`, contrôlé aussi par la coordination) : en 1914-1918 et 1928-1940, la ville divisée prend le
  contour déjà servi à partir de 1941. 51,5 ha passent aux voisines : La Valette 24, Ollioules 12,5, Le Revest 10, Évenos 4,6, La Garde 1,2. Ni trou ni perte.

## 25 décembre 2026 — Algérie, Cameroun, Madagascar : chantier ouvert, rien de posé

- Demande d'Adrien ; 1945-1962 d'abord. Trames actuelles OCHA (CC BY-IGO) chargées en tables de travail par `sql/charger_colonies.sh` :
  `om_dza_src` 1 541, `om_cmr_src` 360, `om_mdg_src` 120, toutes valides. `om_atom` et l'export ne sont pas touchés.
- `circo/circo_colonies_1945_1962.csv` : 49 lignes sourcées ; totaux de sièges conformes (Algérie 26, 30, 67). Les limites de plusieurs
  circonscriptions restent à lire au JO : liste dans `docs/note_algerie_cameroun_madagascar.md`.
- Madagascar 1946 : 1re Centre, 2e Est, 3e Ouest (JO du 8 octobre 1946, p. 8498) ; Wikipédia inverse l'Est et l'Ouest.
- À trancher : quel collège montrer, `om_membership` n'admettant qu'une circonscription par commune et par date.

- **Var (Toulon 1914-1919 et 1928-1940) versé le 25 décembre 2026**, accord d'Adrien ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_13h46m38`.

## 25 décembre 2026 — Fort-de-France coupée, 1986-2012 (`outremer.sql § 301`)

- Première commune d'outre-mer coupée. La ligne est dans `cartes/coupes_ville_outremer.csv` (avec sa note), les ancres dans `cartes/coupes_ville_outremer_ancres.csv` ;
  `§ 301` en tire deux atomes, `97209#86-2` (2e, 2 589 ha) et `97209#86-3` (3e, 1 742 ha), rattachés au seul niveau circonscription. Une autre commune se coupe en
  ajoutant des lignes aux deux CSV. Les dix cantons de Fort-de-France restent à tracer.
- `om_atom.atom_id` et les deux tables qui le citent passent de `char(5)` à `text`. **Toute requête qui prend toute la trame `om_atom` doit écarter les `#`**.
  `§ 126` et `§ 129` refusent de passer tant que `§ 301` est posé ; la chaîne le retire d'abord.
- Tracé BD TOPO voie par voie, dans l'ordre du texte de l'atlas. Photo recalée sur le contour : 46 m d'écart médian, 106 m à 95 %. Approché : Fort Desaix (enceinte
  actuelle, puis la droite du plan ; 20 ha en jeu), l'Arsenal, absent de la BD TOPO (cours d'eau jusqu'au Carénage). Scripts et image de contrôle :
  `cartes/sorties/decoupes/97209_fort-de-france/`.
- `index.html` : `groupes()` remplace la commune coupée par ses fractions. Export : une circonscription ne compte comme « partagée » que la commune qui l'est
  à cette date ; l'avertissement « se recouvrent » s'affichait à tort.
- Essai annulé : rejeu et retrait sans écart. Banc passé. Chaîne complète non rejouée.
- Export des trois îles : `build/web_dom_2026-12-25` (remplace `web_971_972_2026-12-25`), vérifié dans la page, versement à blanc conforme, **non versé**.

- **Guadeloupe, Martinique et La Réunion versées le 25 décembre 2026**, accord d'Adrien (`§ 299`, `300`, `301`) ; servi = export. Ancienne version :
  `build/web_ancien/2026-12-25_13h57m59`.

- **Seine-et-Marne, Vienne et Deux-Sèvres (`§ 297`, numéros de 1831-1848) versés le 25 décembre 2026**, accord d'Adrien, contrôlés aussi par la coordination ; servi = export. Anciennes versions dans `build/web_ancien/` : 77 (2026-12-25_13h59m02) 86 (2026-12-25_13h59m06) 79 (2026-12-25_13h59m10). Le `§ 297` est en ligne dans les cinq départements.

- **Toulon 1928-1940, tableau de la loi du 21 juillet 1927 relu pour le Var** (vue 32 du djvu de `sources/circo_1927/`, page qui précède la 7577 ; texte
  reconnu, chiffres parfois abîmés). 1re de Toulon : 2e et 3e cantons, et du 1er les bureaux de vote de Saint-Roch et de Claret (7 000 habitants). 2e :
  Le Beausset, Ollioules, La Seyne et le reste du 1er (25 149). 3e : Collobrières, Cuers, Hyères, Solliès-Pont et le 4e. Conforme à la base, comme
  Brignoles et Draguignan. La réserve « non relu » de l'entrée du § 294 est levée ; la ligne dans le 1er canton reste celle de l'atlas.

## 25 décembre 2026 — Algérie 1945-1962 : pose prête, essayée et annulée (`colonies.sql § 302`)

- Limites lues dans les JO déposés par Adrien (décrets 46-2199, 57-604 ; ordonnances 58-964 et 58-965). Wikipédia intervertit les sièges de Tiaret (3) et de Constantine (4).
- `circo/rattacher_colonies.py` rattache les 1 541 communes actuelles ; 687 par leur nom, 631 par voisinage, 223 par règle. Repère retiré puis retrouvé : 95,3 %.
  268 noms anciens écrits de mémoire et 144 communes de bordure à relire. Essai annulé : rejeu identique, retrait exact. **Rien n'est posé** : l'export prend tout `om_atom`.
- 2e collège retenu pour 1945-1955, à confirmer. Cameroun : 1945-1946 seulement. Madagascar et la suite du Cameroun attendent le JO du 11 octobre 1946 (n° 238, p. 8622),
  et non celui du 10, demandé par erreur, puis celui de mai 1951 (p. 5451).

## 25 décembre 2026 — Algérie et Cameroun : 1er collège et sièges ajoutés à `colonies.sql § 302`, essai annulé

- Adrien veut montrer les deux collèges. Niveau `circo_1er` ajouté aux CHECK de `om_unit` et `om_membership` (2e collège et collège unique restent en `circo`),
  colonne `om_unit.sieges`. Cameroun, 1er collège : territoire entier jusqu'en 1958.
- Essai annulé : 1 836 communes, 37 circonscriptions, 8 590 rattachements ; rejeu identique, retrait exact, contraintes et colonnes comprises. **Rien n'est posé.**
- Le retrait ne vise que `DZA` et `CMR` : une trace périmée après un rejeu de `§ 40` ne peut plus toucher une autre île. Page et export non touchés ;
  maquette : `docs/maquette_deux_colleges.png`.

## 25 décembre 2026 — la Gironde en deux circonscriptions, 1951-1958 (`circo_1945_1986.sql § 303`)

- Relevé par Adrien. La base gardait la liste départementale de 1945 à 1958 ; pour 1951 et 1956 le département, porté à dix sièges, est coupé en deux.
  1re (6 sièges) : arrondissements de Bordeaux et de Lesparre, moins les cantons de Carbon-Blanc, Créon, Cadillac, Saint-André-de-Cubzac et Podensac.
  2e (4 sièges) : le reste. Table `circo/liste_1951_divisions.csv` : 19 et 31 cantons, arrondissements du COG de 1954.
- Source : Wikipédia (« Élections législatives de 1951 en Gironde »), sans référence. **Le tableau de la loi du 9 mai 1951 (JO du 10 mai) reste à lire.**
  Recoupement : 102 circonscriptions en métropole d'après la loi de 1946, 103 en 1951 : la Gironde est la seule ajoutée.
- `L3301@1945` s'arrête au 1951-01-01 ; `L3301@1951` (112 atomes) et `L3302@1951` (449) la suivent. Rejeu identique, retrait exact. Posé dans `histgis`,
  inscrit en fin de chaîne ; chaîne complète non rejouée. Export : `build/web_33_2026-12-25`.

## 25 décembre 2026 — les deux collèges dans l'export et la page

- `export_web.py` : niveau `circo_1er` écrit sous la clé d'année `x1` (fichiers `x_<sig>.json`), sièges, fin d'existence (`AN_FIN_OM`), absences propres
  au territoire (`ABSENCES_CIRCO_OM`). `index.html` : choix « collège », tirets pour l'autre collège, deux circonscriptions dans la fiche, adresse
  `#DZA/1950/1er`, Commons. Banc complété (5 contrôles).
- Essai sur une base à part (`om_*` copiées, `§ 302` posé), supprimée ensuite : les 67 fichiers de 971 à 988 sortent identiques avec l'ancien et le
  nouveau code ; 12 cartes témoins identiques entre l'ancienne et la nouvelle page. **Rien n'est posé dans `histgis`, rien n'est versé.**

## 25 décembre 2026 — Le Grand-Lemps (Isère) dans la 3e, 1869-1870 (`avant_1945.sql § 304`)

- Demande d'Adrien. La règle laissait le canton (3811) dans la 4e avec le reste de l'arrondissement de La Tour-du-Pin. 13 rattachements passent
  de 38-04@1869 à 38-03@1869 ; les périodes d'avant 1869 ne changent pas. Page de l'atlas (photos 64-67, première série) absente du disque : non relue.
- Règle, ligne de `composition_1815_1870.csv` et `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact, 3e et 4e d'un seul
  tenant. Posé dans `histgis`, inscrit dans la chaîne ; chaîne complète non rejouée. Export `build/web_38_grandlemps_2026-12-25`,
  **versé** le 25 décembre à 15 h 55, accord d'Adrien, contrôlé aussi par la coordination ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_15h55m55`.
- Remplacement différé, à la demande de la session de coordination (file d'exports `--points-communs` en cours) : `export_web.py`, `banc_export_web.py` et
  `index.html` sont revenus à leur état d'avant ; la version à deux collèges attend dans `cartes/export_web_colonies.py`,
  `cartes/banc_export_web_colonies.py` et `cartes/web/index_colonies.html`. Elle a été en place quelques minutes, jusqu'à 14 h 57 environ.
  Département 90 avec `--partition` : identique octet pour octet entre les deux versions. 971, 972, 974 : identiques à `build/web_dom_2026-12-25`.

## 25 décembre 2026 — Metz-2 (Moselle) dans la 1re, 1831-1848 (`avant_1945.sql § 305`)

- Demande d'Adrien, qui lève un « DOUTE » de lecture : Metz II n'a pas de chiffre sur la carte, la règle l'avait rangé dans la 2e. 9 rattachements
  passent de 57-02@1831 à 57-01@1831 ; les autres périodes ne changent pas. Page de l'atlas (photos 20-22, première série) absente du disque : non relue.
- La 1re est d'un seul tenant. La 2e (Vigy, Metz-3) passe de deux à trois morceaux sur les tracés de 1840 ; le second « 2 » que la carte pose sur Metz III va dans ce sens.
- Règle, composition, `c15_composition` et `verif_1815_1870.md` corrigés. Essai annulé : rejeu identique, retrait exact. Posé dans `histgis`, inscrit
  dans la chaîne (après `228`) ; chaîne complète non rejouée. **Export du 57** : compris dans celui de la file `--points-communs`, `build/web_57_points_2026-12-25`, pas encore parti.

## 25 décembre 2026 — Schiltigheim (Bas-Rhin) dans la 3e, 1820-1831 (`avant_1945.sql § 306`)

- Demande d'Adrien, **vérifiée sur l'atlas** (p. 498, photo 62) : « Oberhausbergen » n'a de trait fin qu'avec Brumath, trait épais avec Strasbourg,
  Truchtersheim, Molsheim et Geispolsheim. Première lecture fautive. 18 rattachements passent de 67-04@1820 à 67-03@1820 ; la 4e est la ville de Strasbourg seule.
- Règle, ligne de `composition_1815_1870.csv` et `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact, 3e et 4e d'un seul
  tenant. Posé dans `histgis`, inscrit dans la chaîne ; chaîne complète non rejouée. Export `build/web_67_schiltigheim_2026-12-25`,
  **versé** le 25 décembre à 16 h 19, accord d'Adrien, contrôlé aussi par la coordination ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_16h19m34`.

- **Gironde (`§ 303`, 1951-1958) versée le 25 décembre 2026**, accord d'Adrien, contrôlée aussi par la coordination ; servi = export. Ancienne version :
  `build/web_ancien/2026-12-25_15h37m23`. `france.json` non refait.

## 25 décembre 2026 — Villeurbanne et ses voisines retirées des cartes du Rhône, 1852-1856 (page seule)

- Relevé par Adrien : depuis `§ 279` elles votent dans la 4e de l'Isère, mais leur canton les laissait sur la carte du Rhône. L'atlas ne les y met qu'en 1857.
- `cartes/web/index.html` et `index_colonies.html` : table `VOTE_AILLEURS`, quatre communes ôtées de la couche cantonale à l'affichage, avec une note
  dans le panneau. Le canton de Villeurbanne disparaît en 1852-1853 et se réduit à sa part de Lyon en 1854-1856. Base et export inchangés.
- Vu à l'écran (`index.html`) : 0 commune sur 4 dessinée de 1852 à 1856, 4 en 1857, 4 en Isère en 1855 ; carte Commons 1852-1856 propre.
  `index_colonies.html` non essayée. Les cartes de cantons du Rhône s'arrêtent désormais à 1856 et reprennent en 1857.

## 25 décembre 2026 — le Mont-Blanc en 1815, la Savoie sarde de 1848 à 1860 (`avant_1945.sql § 307`)

- Demande d'Adrien, « comme dans Gaudillère ». Atlas p. 544 (1815) et p. 545 (1848-1860), photos calées sur la trame communale. Lecture commune par
  commune dans `circo/savoie_avant_1860.csv` (635 atomes), **pas encore relue par Adrien**.
- 1815 : département à part, code `MB`, cette seule année : 3 collèges, 20 cantons, 280 atomes. 73 et 74 n'ont rien en 1815.
  1848-1859 : 22 collèges et 51 mandements (posés comme cantons), en 73 et 74 ; Aix et Ugine coupés entre les deux, « (partie) », comme en 1860.
- Écart avec le traité du 30 mai 1814 : l'atlas place Ugine, Marthod, Pers-Jussy, Cornier… dans le département, le traité les laisse dehors. Atlas suivi.
  La Roche-sur-Foron est coupée par le trait (61 % dedans, ville dehors) : laissée dehors. Lectures serrées : Héry, Cohennoz, Saint-Sixt (dehors).
- Partage des mandements de Chambéry et de Saint-Jean-de-Maurienne entre deux collèges : ligne arbitraire, l'atlas le dit. Barby et Pontamafrey, à
  cheval, rangés à Chambéry et à La Chambre.
- Posé dans `histgis` (1 830 rattachements, 99 unités, ajouts seulement) ; rejeu identique, retrait exact. Dans la chaîne, **après `254`** ; chaîne non rejouée.
- Export et page : copies `cartes/export_web_mb.py` et `cartes/web/index_mb.html`, tirées des copies « colonies » ; écarts dans `build/diff_*_mb.txt`.

- **Côtes-d'Armor retirées de la liste des départements à fente** : le trou de 617 m² (60 m de long, L93 280625 6836113) vient du contour source de
  la commune (ANR, Yffiniac), non d'une ligne de coupe. `--points-communs` ne le ferme pas et n'avait pas à le faire ; l'export
  `build/web_22_points_2026-12-25` ne change qu'un canton, 1815-1822, de 0,22 ha. Rien à verser d'utile.

## 25 décembre 2026 — Amiens 1898-1902 : la ville est Amiens-1 (`circo_1945_1986.sql § 123`, liste `t123_nom`)

- Note de l'atlas donnée par Adrien : la ville forme Amiens-1 ; les autres communes d'Amiens-NO et NE vont dans Amiens-3, celles de SO et SE dans
  Amiens-2. Les rattachements de la base étaient déjà conformes (6 communes en Amiens-3, 5 en Amiens-2, la ville à part) ; seul le nom de l'unité
  de la ville était faux, « Amiens (1-2-3) ». Même défaut et même remède qu'en 1928-1940.
- `U8080@1898` renommée « Amiens-1 » dans `unit` et `unit_version` de `histgis`. `§ 123` essayé en entier sur `histgis_essai` (transaction annulée) : pose et
  retrait exacts ; pas rejoué dans `histgis`, chaîne complète non rejouée. Aucun territoire changé. Export `build/web_80_amiens1898_2026-12-25`,
  **versé** le 25 décembre à 18 h 00, accord d'Adrien, contrôlé aussi par la coordination ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_18h00m04`.

- **Vides entre circonscriptions, 29, 44 et 59 (exports `--points-communs`)**, trous de plus de 300 m² de l'union des unités :
  - 29 et 44 : aux circonscriptions, seulement des bras de mer (Trégunc 4,7 ha, Kerlouan 3,4 ha, La Turballe 1,1 ha). Aux cantons, de même, plus 0,03 ha près de Quimper avant 1973. Les trous de 1,31 ha au plus
    que la coordination mesure au 29 sont au niveau des communes seul ; origine non cherchée.
  - 59 : 306 ha à Escaufourt, normal (commune de l'Aisne enclavée dans le Nord, 02285, jusqu'en 1972).
  - **59, défaut plus ancien, déjà en ligne, non corrigé** : blancs aux circonscriptions seules, bords de Roubaix 1893-1901 et 1893-1918 (8,7 + 6,1 + 4,1 + 1,3 + 0,35 ha)
    et de Tourcoing 1902-1918 (15,3 + 0,2 ha, 61 m de large contre Wattrelos). Rien aux cantons. L'ANR met ce sol dans les deux villes : les
    morceaux de circonscription ne le couvrent pas. Cause à trouver.
- Export `build/web_savoie_2026-12-25` (MB, 73, 74) contrôlé : 73 et 74 ne changent qu'en 1848-1859, MB ne sert que 1815 ; page vue à l'écran dans un
  dossier d'essai. Planches atlas / carte : `build/savoie_1815_atlas_carte.png`, `build/savoie_1850_atlas_carte.png`. La Roche laissée dehors coupe le canton
  de Thorens en deux, ce que l'atlas ne montre pas. **Pas versé** : accord d'Adrien à demander, avec `index_mb.html` en même temps.
- Relevé par la coordination, sans correction à faire : Archamps n'a pas de dessin propre en 1815, ANR n'en faisant qu'une commune avec Collonges-sous-Salève jusqu'en 1836
  (1 681 ha, même canton et même collège). Les 2 539 ha comptés deux fois en MB sont les deux fractions d'Annecy (1 513) et de Chambéry (1 026).
  Après 1860, trois dessins de communes du 74 bougent d'un arrondi (Montriond 1,24 ha, Saint-Gingolph 0,33 ha, Perrignier).
- **Versé le 25 décembre 2026 à 17 h 10**, accord d'Adrien, La Roche-sur-Foron laissée hors du département : MB, 73, 74 ; servi = export. `index_mb.html` est devenue
  `index.html` (elle contient aussi la page « colonies »). Vus à l'écran : 1815, 1850, 1860, 2012, et l'Isère de 1855. Anciennes versions :
  `build/web_ancien/2026-12-25_17h10m26` et `build/index_avant_mb_2026-12-25.html`. `export_web.py` non remplacé : refaire MB, 73 ou 74 avec `export_web_mb.py`.

## 25 décembre 2026 — Bandes blanches de Roubaix et de Tourcoing, 1893-1918 (`anr.sql § 99`)

- Adrien : « oui cherche ». Cause : Wattrelos est entière dans sa circonscription, coupée en deux cantons. Ses fractions prennent le repli GEOFLA, qui
  déborde de 44 ha, pour l'essentiel sur Roubaix et Tourcoing, connues par leurs seules fractions. Aux cantons ce sol allait à Wattrelos ; aux
  circonscriptions, à personne.
- `partition_coupe_un_dep` : les miettes d'une fraction dont la mère vit ne prennent plus le polygone ANR d'une voisine qui ne vit que par ses fractions.
- Essai puis pose (seule la fonction est remplacée, `§ 99` non rejoué en entier) : 1905, +21 ha aux circonscriptions ; 1897, +19,4 ha ; aucun recouvrement ;
  surface totale des cantons inchangée, mais la limite cantonale bouge un peu (Wattrelos rend 21 ha en 1905).
- Autres villes touchées en France : Villeurbanne et Lyon 1964-1967 (14 ha rendus à Lyon), Saint-Maur et Maisons-Alfort 1968-1976 (0,2 ha). Le 69 et le 94
  en ligne ont encore l'ancien dessin. Retour arrière : ancienne définition dans git (`sql/anr.sql`, 521f8bf).
- Export du 59 à refaire : `build/web_59_roubaix_2026-12-25` (remplace `web_59_points_2026-12-25`).

## 25 décembre 2026 — Algérie et Cameroun posés (`colonies.sql § 302`)

- `cartes/export_web.py` remplacé vers 17 h 15, sur feu vert de la coordination, par une copie de `export_web_mb.py` (sha256 `01389ac890bf8361`), qui contient
  la version à deux collèges : y remettre `export_web_colonies.py` effacerait le Mont-Blanc. Banc à deux collèges en place, passé. La page l'était déjà (17 h 10).
- `§ 302` posé dans `histgis`, accord d'Adrien : 1 836 communes, 37 unités, 8 590 rattachements. Unités, rattachements, communes et contours de 971, 972, 973,
  974, 976, 987 et 988 identiques avant et après (empreintes). Sauvegarde des tables `om_*`, anciens fichiers et relevés : `build/avant_remplacement_302_2026-12-25/`.
- **Pas exporté, pas versé.** `§ 302` n'est pas dans `rejouer_apres_rebuild.sh` : un rebuild l'effacerait sans le reposer.

## 25 décembre 2026 — Martinique 1881-1885 (`outremer.sql § 299`)

- Page de l'atlas photographiée par Adrien : deux circonscriptions, 2e au nord, 1re au sud. Superposée à la trame communale (moins de 100 m d'écart médian) :
  même composition qu'en 1889. Superposition et mesure : `cartes/sorties/decoupes/lot_martinique_1881/` (hors dépôt).
- **Approché, à la commune entière** : l'ouest de Schœlcher (588 ha, 28 %) était dans la 2e, le sud de Fonds-Saint-Denis (203 ha, 9 %) dans la 1re.
- Posé dans `histgis` : 34 rattachements et 2 unités de plus, aucun autre changé. `AN_DEBUT_DOM` 972 : 1885 → 1881 dans `export_web.py` ;
  la copie `export_web_mb.py` garde 1885, ne pas la remettre par-dessus. Chaîne complète non rejouée.
- 1889-1919 **confirmé** le même jour sur une vraie photo de la planche : composition posée exacte, rien à changer (Case-Navire = Schœlcher, dans la 1re).
- **Versé le 25 décembre 2026 à 17 h 59**, accord d'Adrien, depuis `build/web_972_1881b_2026-12-25` (note de la fiche corrigée) ; servi = export.
  Ancienne version : `build/web_ancien/2026-12-25_17h59m50`.
- Export `build/web_colonies_2026-12-25` (DZA, CMR) fait à 17 h 24 avec `export_web.py` `ec81bec7f3bd519f`. 58 comparaisons année × collège avec la base : 0 écart,
  sièges compris. Versement à blanc : deux territoires nouveaux, rien d'écrit. Planches pour l'atlas : `docs/planche_dza_*.png`, `docs/planche_cmr.png`. **Pas versé.**

- **Strasbourg 1831-1848, atlas p. 502** (photo d'Adrien, `photos/1815_1870/strasbourg_1831-1848_p502.jpg`) comparé à la base : même composition (Nord et Est en 1re,
  Ouest et Sud en 2e), mêmes limites, sauf au nord-ouest de la vieille ville. L'atlas passe par la rue du Noyer jusqu'au fossé du Faux-Rempart ; la base (`67482-1801-tete`)
  par Thomann et Marbach, d'après l'index des rues des recensements 1836-1866. Environ 0,8 ha. Rien d'écrit. Même page, 1986 : Innenheim en 4e, le reste du canton d'Obernai en 5e, conforme.

## 25 décembre 2026 — Vaugneray (Rhône) dans la 3e, 1869-1870 (`avant_1945.sql § 308`)

- Demande d'Adrien, vérifiée sur l'atlas (p. 514, photo `PXL_20261004_132459966`) : trait fin avec L'Arbresle et Limonest, trait épais avec Lyon, Saint-Genis-Laval,
  Mornant et Saint-Laurent-de-Chamousset. Première lecture fautive. 16 rattachements passent de 69-01@1869 à 69-03@1869 ; 1863-1869 inchangé (2e, trait épais avec L'Arbresle).
- Règle, `composition_1815_1870.csv` et `c15_composition` corrigées. Essai annulé : rejeu identique, retrait exact, cinq circonscriptions d'un seul tenant.
  Posé, inscrit dans la chaîne ; chaîne complète non rejouée.
- Export à faire : `build/web_69_vaugneray_2026-12-25`. Il portera aussi les 14 ha rendus à Lyon par Villeurbanne en 1964-1967 (`anr.sql § 99`).
- **Versé le 25 décembre 2026 à 17 h 57**, accord d'Adrien : DZA et CMR ; servi = export, les autres départements inchangés (empreintes). Ancienne version :
  `build/web_ancien/2026-12-25_17h57m24`. Vus à l'écran : DZA 1945, 1950, 1956, 1958 ; CMR 1945, 1950, 1958 ; 971 en 1950. Défaut vu, non corrigé : l'adresse
  `#DZA/1956` ouvre 1955 (`plusProcheServie`) ; au curseur, 1956 s'affiche bien avec « Aucun député ».
- **JO de 1945, 1946, 1951 et 1958 lus** : limites du 2e collège du Cameroun et de Madagascar trouvées ; Maison-Blanche confirmée. **Erreur trouvée dans la
  carte versée** : en 1945, les régions proprement sahariennes ne votent pas (décret du 17 août 1945, art. 4). À corriger. Fichiers de travail seulement.
- **Correction préparée, ni posée ni versée** (demande d'Adrien) : `§ 302` modifié en place, 105 communes sahariennes retirées en 1945, 2e collège du Cameroun
  ajouté (2 circonscriptions en 1946, 3 en 1951). Essai dans `histgis` annulé : 8 970 rattachements, 42 unités, autres territoires identiques, retrait exact.
- Export d'essai contrôlé : seuls changent l'Algérie de 1945 (deux collèges) et le 2e collège du Cameroun (1946-1958). `#DZA/1956` ouvre enfin 1956.
- Atlas de Gaudillère, p. 701-710 (Algérie 1881-1940) reçues et lues : `docs/gaudillere/algerie_1881_1940.md`.
- **§ 302, nouvelle version, posé dans `histgis` puis versé sur la carte à 18 h 10** (accord d'Adrien, contrôle de la coordination). Sauvegarde :
  `build/avant_pose_302b_2026-12-25/`. Les 6 740 autres fichiers de la carte sont identiques. Restent à vérifier : Tindouf en 1945, limites du Cameroun.
- **Madagascar préparé, ni posé ni versé** (demande d'Adrien) : § 302 étendu, essai annulé, export et page d'essai contrôlés. Limites de 1945 supposées.
- Atlas p. 712 et 830-831 reçues : Territoires du Sud, arrêtés composant les cantons d'Algérie (`docs/gaudillere/algerie_1881_1940.md`).
- **Madagascar posé dans `histgis` puis versé à 18 h 21** (accord d'Adrien, contrôle de la coordination). Seul `index.json` change à côté.
- **À savoir** : § 302 n'est toujours pas dans `sql/rejouer_apres_rebuild.sh`. À une reconstruction de la base, l'Algérie, le Cameroun et Madagascar
  disparaîtraient : rejouer `sql/charger_colonies.sh`, puis `psql -d histgis -1 -v appliquer=1 -v etape=302 -f sql/colonies.sql`.

- **Nord réexporté** (`build/web_59_roubaix_2026-12-25`, `--points-communs`, fini à 19 h 33), conforme à la base, **non versé**. Bandes de Roubaix et de Tourcoing comblées : seul
  vide restant aux circonscriptions, Escaufourt (Aisne). Contre l'export d'avant la correction : cantons 5933, 5952-5954, 5963 et circonscriptions de Roubaix et Tourcoing, 1893-1918
  seulement. Aucune fente fermée ; aucun rattachement changé.

- **Rhône (Vaugneray en 3e, 1869-1870 ; 14 ha rendus à Lyon, 1964-1967) versé le 25 décembre 2026**, accord d'Adrien, contrôlé aussi par la coordination ; servi = export. Ancienne version : `build/web_ancien/2026-12-25_19h37m50`.

## 25 décembre 2026 — Savoie en 1860 : mandements sardes (`avant_1945.sql § 309`)

- Demande d'Adrien, d'après l'atlas (p. 546, mars 1860) : la carte de 1860 dessinait les cantons français sous les collèges sardes. Elle dessine maintenant les
  mandements, comme en 1848-1859 ; les cantons français partent de 1861. Note de 1860 corrigée dans `export_web.py`.
- Base : 635 communes, chacune dans un seul mandement en 1860, aucun mandement à cheval sur deux collèges. Rejeu identique, retrait exact, reposé.
  Inscrit dans la chaîne ; chaîne complète non rejouée. Pour rejouer § 254 ou § 307, défaire § 309 d'abord.
- **Versé le 25 décembre 2026 à 19 h 43** (73 et 74, `build/web_savoie1860_2026-12-25b`), contrôlé aussi par la coordination ; servi = export. Seuls les cantons
  de 1860 changent. Ancienne version : `build/web_ancien/2026-12-25_19h43m05`.

## 25 décembre 2026 — Algérie 1928-1940 : l'arrêté de 1934 est lu

- Adrien a déposé le JO de l'Algérie du 21 septembre 1934 (deux parties) et le n° 2741 du Bulletin de 1925 (inutile : arrêtés de personnel). Tableau des
  99 circonscriptions de conseiller général lu à l'image : `circo/algerie_cantons_1934.csv`, notes dans `docs/gaudillere/algerie_1881_1940.md`.
- Seule la ville d'Alger est coupée entre deux circonscriptions. Reste à rattacher les communes actuelles ; ni base ni carte touchées.

- **Série `--points-communs` finie à 20 h 00 : onze départements prêts**, 03, 21, 28, 29, 32, 44, 55, 56, 57, 64 (`build/web_NN_points_2026-12-25`) et 59 (`build/web_59_roubaix_2026-12-25`).
  Tous conformes à la base ; aucune fente fermée (sauf Pénestin au 56, contour source de l'ANR, comme Yffiniac au 22) ; seul rattachement changé, Metz-2 (`§ 305`). Non versés.
  À exporter désormais toujours avec cette option, avec le 94.

- **Versement du 25 décembre 2026, accord d'Adrien (« Oui, verser les onze »)**, 11 départements, servi = export. Anciennes versions dans `build/web_ancien/` : 03 (2026-12-25_20h15m40) 21 (2026-12-25_20h15m43) 28 (2026-12-25_20h15m46) 29 (2026-12-25_20h15m53) 32 (2026-12-25_20h15m57) 44 (2026-12-25_20h16m01) 55 (2026-12-25_20h16m04) 56 (2026-12-25_20h16m09) 57 (2026-12-25_20h16m13) 59 (2026-12-25_20h16m19) 64 (2026-12-25_20h16m23).

## 25 décembre 2026 — Saint-Symphorien-sur-Coise (Rhône) dans la 8e de Lyon, 1902-1919 (`avant_1945.sql § 310`)

- Demande d'Adrien. TRF-GIS laissait le canton dans la 9e, comme en 1889-1902 ; aucune pièce du dépôt ne couvre le Rhône de 1902, la correction
  repose donc sur cette demande. 1889-1902 (9e) et 1928-1940 (10e) inchangés.
- 20 rattachements (10 communes, 1902-1914 et 1914-1919) passent de U6910 à U6909. Essai annulé : rejeu identique, retrait exact ; les deux
  circonscriptions sont d'un seul tenant. Posé dans `histgis`, inscrit dans la chaîne après `309` ; chaîne complète non rejouée.
- Export lancé : `build/web_69_symphorien_2026-12-25`. **Pas versé.**
