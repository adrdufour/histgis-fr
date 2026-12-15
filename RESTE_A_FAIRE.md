# Ce qui reste à faire

**Arrêté au 16 novembre 2026, mis à jour par endroits jusqu'au 7 décembre.** Réécrit en entier le 16 novembre : la version
précédente datait du 23 octobre, et un audit point par point (quatre lectures
indépendantes contre `JOURNAL.md`, `git log` et la base) a trouvé qu'environ
un tiers de ses lignes était fait, périmé ou faux. La version d'avant est dans
`git show 6a259f4:RESTE_A_FAIRE.md`.

Les tâches sont classées par valeur, pas par facilité. **Ce qui est fait n'y
figure plus** — c'est le rôle de `JOURNAL.md`, qui garde tout à sa date, et
d'`ETAT.md`, qui dit où en est chaque couche. Chaque ligne dit qui la débloque :
**seul** (faisable sans rien demander), **Adrien** (décision, photo, document,
envoi), ou **téléchargement** (un JO ou un fascicule à aller chercher, souvent
derrière la vérification anti-robot de Gallica).

**Avant et après chaque passage, `psql -d histgis -f sql/diag/diag_passages.sql`**
— lecture seule. Et `histgis` se reconstruit par la chaîne et seulement par
elle : `cd sql && ./rebuild.sh && ./rejouer_apres_rebuild.sh`, sauvegarde
`pg_dump -Fc` d'abord. Un fichier joué à la main entre dans le script le jour
même.

---

## 0. La file d'attente immédiate

| # | tâche | état au 16 novembre | qui |
|---|---|---|---|
| 1 | **Les trous de canton 1941-1998 qui restent** | `p137_reste` (26 octobre) : 357 trous ; **286 encore vides** en base au 16 novembre, 71 comblés depuis (`144`, `145`). Par motif : 239 « coexistent », 28 « identité rompue », 8 « fraction en désaccord », ~45 « canton nommé introuvable » après `145` (voir § 1 a). Mesure : la requête de `137` § 5 sur `p137_reste`, **à recalculer** — la table ne se met pas à jour seule. **Remesuré le 7 décembre** : 237 des 357 encore entièrement vides (194 « coexistent », 33 « introuvable », 5 « identité rompue », 5 « fraction en désaccord ») ; tous trous intérieurs confondus, 303 sur 293 atomes entiers (2 963 atome-années) et 33 sur des fractions. `137` ne se rejoue plus seul en essai : son § 1 veut supprimer `13-06@1958`, qu'il a créée et que des passes plus récentes utilisent (dans la chaîne complète, il passe à son rang) | seul |
| 2 | ~~**Recompter les 318 atomes absents de la partition à 1870, et dire à qui leur sol est allé**~~ | **Fait le 16 novembre** (`build/diag/sol_des_absents_2026-11-16.log`) : ils ne sont plus que **61** (52 fractions, 9 non-fractions, dont 6 communes corses) sur 38 446 vivants. **Aucun n'a laissé un trou** : 834,97 km² à eux, 835,09 km² repris par leurs voisins, aucun repris à moins de 95 %. C'est un défaut de légende, pas un trou de carte. Détail au § 9 | — |
| 3 | ~~**`diag_partition.sql` ne passe plus en un appel national**~~ | **Fait le 16 novembre** : la boucle par département (`\gexec`, un appel `carte_partition_atome(date, dep)` par département) est dans le fichier ; passe complète à 1870 sans erreur, 89 départements en 2 h 20. La couture du § 9 liste désormais 7 872 paires de départements qui se touchent, mais la plus grosse pèse moins de 50 m² (`0.0000` km² à quatre décimales) : ce sont des contacts de bord, pas du sol donné deux fois. 3 paires `reprise / reprise`, toutes nulles. La requête gagnerait un seuil d'aire | — |
| 4 | ~~**Var : Toulon-Est et Toulon-Ouest dans les circonscriptions de 1958**~~ | **Fait le 16 novembre** (décision d'Adrien, confirmée par Wikipédia : « Troisième » et « Quatrième circonscription du Var », JO des 14-15 octobre 1958). `sql/146` pose #8327 en 83-04@1958 et #8328 en 83-03@1958 de 1958 à 1986 ; alias dans `circo/composition_1958.py`, Var posable dans `composition_1958_etat.csv` (seules les lignes 83 ont été reportées : la composition régénérée en entier ferait perdre quatre départements, voir le point 6). Le trou de canton 1964-1986 des deux fractions reste | — |
| 5 | ~~**Rendre au banc de `84` une entrée qui ne soit pas sa propre sortie, ou le déclarer clos**~~ | **Clos par Adrien le 16 novembre.** `banc_84.py` lit l'export, qui est sa propre sortie ; les règles de `84` se mesurent en SQL (`86`, `diag_partition.sql`) | — |
| 6 | ~~**`circo/composition_1958_*.csv` a dérivé de la base**~~ | **Réglé le 7 décembre** dans `composition_1958.py` : alias Bastia (Terranova et Terravecchia, toutes deux en 2e) et Montereau ; `HORS_LECTURE` pour les cantons de Strasbourg, que l'atlas ne transcrit pas et que `149`/`151` rangent ; Essonnes (78221) retirée de Corbeil (plus de canton après 1951). Régénérés, aucun département ne passe plus de « posable » à « non ». Les CSV du dépôt sont **gardés** : régénérés, ils ajouteraient 32 cantons à `113`, concordants avec la base sauf Metz-Campagne (11 atomes en 57-02, répartition par rive de `155`, question ouverte) et des départements non posables (Isère 1973, Lille, Villeurbanne). Les adopter demande un rebuild d'essai. En chemin : Montceau-les-Mines était en 5e par une lecture fausse de `158`, corrigé en 4e par `172` | — |

**Fait le 16 novembre** (JOURNAL à cette date) : l'outre-mer et le Pacifique
remis dans la carte web (l'export complet du 28 octobre les avait effacés, et
`export_web.py` ne le fait plus) ; huit départements réexportés dont les lignes
de coupe dataient d'après leur export ; `145` (Bourg-en-Bresse 1985,
Han-devant-Pierrepont, 29 trous de `137`, Seine-et-Oise 1964-1968, banlieue de
Caen 1973-1998, Orgerus).

---

## 0 bis. La carte web

| tâche | état | qui |
|---|---|---|
| ~~**Réexporter toute la France métropolitaine après la succession de `84` (6 décembre)**~~ | **Fait le 7 décembre** : 89 départements (`build/export_national_2026-12-07.log`, code 0, 2 h 50 de mur), puis 38, 54, 59, 63, 79, 84, 91, 78 après `98`, `173`, `174` (journal du 7 décembre). Ancien état : | le sol des communes réunies avant 1870 change de main dans les cartes 1815-1869 de presque tous les départements (9 129 km² en 1815, 1 015 en 1850 ; journal du 6 décembre). L'Aveyron est réexporté, puis 06, 38, 54, 59, 63, 79, 84 le 7 décembre ; les autres attendent (et `171`-`172` touchent 01, 33, 62, 69, 71, 82) : `bash cartes/export_partition.sh --refaire --jobs 6` (la nuit, reprenable) | seul, quelques heures de machine |
| **Regarder l'outre-mer sur la carte** : coïncidence des contours cantonaux et communaux (premier `ST_SnapToGrid` en degrés du dépôt), cadrage des archipels, Mayotte dessinée sans couleur avec son bandeau | jamais vu pour les DOM ; 987 et 988 vus le 25 octobre | seul, ~30 min dans le navigateur |
| ~~**Le banc de l'export échoue sur un point**~~ | **Réparé le 7 décembre** : l'export lit la trame d'outre-mer par `SQL_OM_TRAME`, que le faux curseur ne connaissait pas ; branche ajoutée au banc, qui passe en entier | — |
| ~~Réexporter les départements que `145` a touchés : 01, 14, 27, 42, 54, 55, 62, 77, 78, 91, 95~~ | **Fait le 16 novembre**, rc 0, 913,5 Mo. Le Var (83), la Moselle (57) et la Corse (2B, 20) réexportés pour `146` le 17 novembre (rc 0, 266,4 Mo, 1 h 22 de mur) ; l'Eure (27) réexportée pour Évreux | seul, ~1 h de machine |
| **Les 15 atomes sans circonscription de 1986 à 2012** | **Remesuré le 9 décembre** : 68 atomes, pas 13. `176` en comble 53 (communes fusionnées avant 2012, absentes de la clé du ministère : canton non partagé, une seule circonscription chez les voisines). Restent, dans des cantons partagés ou à plusieurs candidats : Cappelle-la-Grande (1986-2012), Saint-Pol-sur-Mer (1986-2010), la fraction de Dunkerque du canton 5926 (1986-1994), Roubaix-Centre (`29736#5975`), Lyon 2ᵉ, 3ᵉ, 8ᵉ, 9ᵉ et Marseille 1ᵉʳ, 6ᵉ, 10ᵉ à 13ᵉ, 15ᵉ (1999-2012). **Blancs sur la carte.** Ensuite : une table `circo_indetermine` et un figuré « indéterminé » dans `export_web.py`, pour ce que Gaudillère ne tranchera pas | **Adrien** (Gaudillère) |
| **Réexporter les départements dont une ville a une mère sans rattachement (règle `mere_anr` de `99`, 13 décembre)** | Les fractions dont l'atome-mère n'a aucun rattachement à la date reçoivent désormais le sol ANR de la mère que personne ne tient (Arles avant 1870 : 59,4 km² rendus). Seul le 13 est réexporté. Indice (ANR de la mère hors repli GEOFLA, 1860) : Avignon 22 km², Issoudun 9, Saint-Étienne 4, puis une trentaine de villes entre 1 et 3 km² (Le Havre, Nîmes, Auch, Amiens, Strasbourg, Cahors, Vienne…) ; la règle joue à toute date où la mère est sans rattachement, pas seulement avant 1870 | ~1 h de machine par lot |
| **Aix-en-Provence avant 1982** | Aix-Nord et Aix-Sud (1801-1982) ne sont pas découpés : les deux cantons portent la commune entière, superposés (183 km² de recouvrement déclaré sur l'export du 13, de 1815 à 1981). Texte à chercher (arrêté de l'an X des Bouches-du-Rhône, celui qui a donné Arles) | **Adrien** ou une session |
| **Marseille en blanc sur la carte (mesuré le 12 décembre)** | Sur l'export du 13, Marseille est entièrement vide (≈ 235 km²) sur les **cantons de 1973 à 1998** (décret 73-812 du 16 août 1973, vingt cantons décrits par voies, `composition_jo.csv` l. 2427 et suivantes, jamais tracés ; le pseudo-canton `1399` est exclu de `79` avant 1999, tranché) et l'était sur les **circonscriptions de 1958 à 1985**, posées le 12 décembre par `189` (huit fractions `21387#58-*`, lignes de niveau circo : limites d'arrondissement IRIS et partages du IVᵉ et du VIᵉ chez Gaudillère). Les circonscriptions 1986-2011 sont posées le 12 décembre par `190` (huit fractions `21387#86-*`, les sept arrondissements divisés tracés d'après Gaudillère ; côtés tirés de la loi 86-1197 via Wikipédia, **à collationner sur le JO du 25 novembre 1986**). Celles de 2012 sont posées le même jour par `191` (sept fractions `21387#12-*`, cinq arrondissements divisés, texte de l'ordonnance 2009-935 lu dans le PDF de la Banque des Territoires, **à collationner sur le JO du 30 juillet 2009**). ~~S'y ajoute la fraction d'Aix du canton Nord-Est (`320#1301`, 73 km²) sans circonscription en 2012~~ : **posée le 13 décembre** par `193` (fractions `320#12-11`, `320#12-14`, lignes `13001-c12-*` : voie ferrée de la Calade à Venelles, A51, route de Sisteron, artère des Alpes). ~~Reste : les cantons de Marseille de 1973 à 2012~~ : **posés le 13 décembre de 1973 à 2004** par `194` (décret 73-812, vingt cantons, unités provisoires `C13-Marseille-*`, Allauch et Plan-de-Cuques dans `1335` dès 1973) et `195` (décret 82-119, vingt-deux cantons ; `1399` ne commence qu'en 2004), lignes `13055-73-*` et `13055-82-*`. ~~Reste 2004-2013~~ : **posé le 13 décembre** par `196` sur le texte du décret 2003-156 transmis par Adrien (vingt-cinq cantons, unités `C13-Marseille-<nom>`, fractions `21387#04-<code INSEE>`, `1399` retiré), lignes `13055-04-*` (33 limites d'arrondissement et 24 partages). Coudoux (12 km², 1973-1992), seul autre blanc du département, est comblé par `185`. **Reste** : Mazargues / Sainte-Marguerite (≈ 2 850 habitants de trop à Sainte-Marguerite au tracé ; l'IRIS Sévigné-Trioulet, au nord-ouest de l'avenue de l'Aviateur-Le-Brix, comblerait l'écart, contre la lettre du texte) et les codes officiels des unités provisoires | **Adrien** (plan du décret 2003-156, s'il existe) |

---

## 1. Cantons 1941-1999 — la couverture est faite, la justesse reste

Ce qui a changé depuis septembre : `95`, `96`, `97`, `110`/`111`, `120`, `134`
et `137` ont comblé presque tout. Atomes ayant un canton : 38 366 (1940),
38 209 (1950), 38 109 (1960), 37 013 (1980), 37 206 (1987), 37 374 (1999) ; ceux
qui ont un canton en 1970 et en 1999 mais pas entre les deux : **84 en 1980, 65
en 1987** (25 080 en septembre). Les tâches de cette section ne servent plus à
remplir : elles servent à vérifier ou à rendre plus juste ce qui est posé.

### a. Ce qui reste des trous

| tâche | état | qui |
|---|---|---|
| **Les « canton nommé introuvable » de `p137_reste`** | `145` (cas C) a comblé Bernay, Lisieux-II, Hénin-Liétard, Bruay-en-Artois, Champs-sur-Marne, Villars. Restent : (i) des cantons urbains de 1973-1985 qui n'ont pas d'unité — Angers-II à VIII, Brest-I et VII, Rennes-IV, VI, VII-1, La Rochelle-VIII, Laval-Est et Sud-Est, Saint-Dizier-Est, Limoges-XII, Cholet-Ouest, Albi-Nord, Chalon-sur-Saône-périphérie ; (ii) des appariements douteux — Liévin-Nord-Ouest (sept communes qui vont à Bully-les-Mines en 1968 : même canton renommé ?), Échirolles pour Eybens, Villers-lès-Nancy pour Maxéville, Caluire (Neuville en 1973 ?), Châtenois-les-Forges pour Bué (Cher, appariement faux) ; (iii) huit noms d'OCR isolés (Nunlron, Cliinon, Puy-UEvéque, Sainl-Scine-l'Abbaye, Haumont, Pont-Château, Trouville, Yvelot) que seul `137` reconstruit — **une table d'alias lue par `137` lui-même** les réglerait au prochain rebuild **Wikipédia lue le 16 novembre** (`docs/cantons_sans_unite_wikipedia.md`) : Angers-II à VIII, Cholet-Ouest, Brest-I, La Rochelle-VIII, Limoges-XII et Albi-Nord ont DÉJÀ une unité (noms que `137` ne reconnaissait pas) ; Rennes-IV, VI, VII-1, Laval-Sud-Est, Dreux, Montauban III-IV et Ajaccio 1973 se rangent sous une unité existante (renommage ou règle du 13 octobre) ; Vandœuvre et Villeneuve-d'Ascq demandent une unité neuve ; Brest-VII, Saint-Dizier-Est, Compiègne-Sud et Cergy restent incertains. | (i) **Adrien** : règle de nomenclature du 13 octobre (l'unité du régime suivant qui hérite de la plus grande part) à appliquer ou non ; (ii) seul, à lire ; (iii) seul, ~1 h |
| **Les 239 « coexistent »** | les deux bords sont des cantons vivants à la date ; il faut relire les jalons 1954 et 1968. Gros paquets : Caen (14, de 1955 à 1968 : Authie, Cormelles, Épron, Fleury, Ifs, Mondeville, Saint-Contest, Carpiquet), la Corse (23), Metz-Campagne/Rombas (57), Mézidon-Canon 1973-1998 (six communes : le décret 85-144 les nomme à Lisieux-III, à lire) | seul, 1 à 2 jours |
| ~~**Ajaccio et Bastia sans canton de 1973 à 1982**~~ | **Fait le 9 décembre** par `179` (accord d'Adrien) : Ajaccio-I à V, Bastia-I à V, communes rurales ; lignes et ancres déjà écrites | — |
| **Mézidon-Canon et Lisieux-III, 1985-1992** | `177` (9 décembre) pose les six communes à Mézidon-Canon de 1973 à 1985 et de 1992 à 1998, certain dans les deux cas. Reste 1985-1992 : 85-144 les met dans Lisieux-III, mais le décret 91-210 « crée » Lisieux-III sans elles, comme si le canton de 1985 n'existait plus (annulation par le Conseil d'État ?). Légifrance ne signale aucune annulation pour 85-144 | **Adrien** |

### b. Le registre des actes

| tâche | état | qui |
|---|---|---|
| ~~**Les 14 actes « modification de limites » de 1986-1988 dont le JO est sur le disque**~~ | **Versés le 16 novembre** dans `cantons/acte_sans_effet.csv` (46 actes), sur décision d'Adrien, et chargés dans la table `acte_sans_effet` de la base. Ils ne bloquent plus `95`, `120` et `137` au prochain rebuild | — |
| **Les 62 cantons annoncés au titre d'un décret et jamais lus** | inchangé : 45 décrets, 184 cantons annoncés, 122 lus. Reprendre la coupure dans `composition_jo.py`, décret par décret ; les JO sont sur le disque | seul, ~1 jour |
| **Second tour sur « modification de limites cantonales »** | 102 actes de cette classe, 32 classés sans effet, 4 transferts. Les ~66 autres pèsent sur `137`, qui franchit 1 271 lignes d'actes non lus | seul |
| ~~**Les JO qui manquent**~~ | **Lus le 29 novembre** (11 des 12 numéros, 19 des 20 actes ; voir le JOURNAL). 15 échanges de parcelles versés dans `acte_sans_effet` (61 actes) ; 88-514 retire 86-251 et 88-891 refait la même suppression : la borne du 1988-09-25 de `134` tient ; 88-474 (Réunion) ne touche pas le modèle d'outre-mer. **Reste : le JO du 22 août 1960** (Nord, rattachement d'une commune, JORFTEXT000000305239) | **téléchargement** pour 1960 |
| ~~**Nord, décret 82-128 (cantonales du 14 mars 1982)**~~ | **Corrigé par `148` le 29 novembre** (six cantons sur 1982-1994, unité neuve `C59-Villeneuve-d-Ascq`). Restent : les coupes de Roubaix et de Dunkerque pour 1982-1994 (rues dans 82-128) ; `29736#5975` (Roubaix-Centre) et Lomme sans circonscription après 1986 ; Villeneuve-d'Ascq à Lille-Est avant 1982 alors que 82-128 la tire de Lannoy | seul (coupes : skill decoupe-ville) |
| **La table des changements de nom de 1985** (68-168 : **lu le 29 novembre**, il ne dit rien des circonscriptions ; Décines, Genas, Jons corrigés par `150`. Le décret du 12 avril 1969 est **lu le 6 décembre** : il crée le canton de Rillieux à cette date, la base le pose dès le 1967-12-31 ; correction décrite en `a_inscrire` n° 275, **inscrite par `171` le 7 décembre**, Crépieux-la-Pape comprise) | `cantons/wikipedia/lecture_jo.md` | seul (un SQL numéroté pour le n° 275) |
| **Prouver l'absence d'acte par les tables** | les tables du JO retrouvent 228 des 233 décrets connus ; leur silence pour un (département, année) vaut présomption. Liste à tirer et à donner aux reports comme « rien n'a bougé » attesté | seul, ~½ journée |
| **Les 50 communes de cantons recomposés, « place occupée »** | `111` ne traite que les transferts ; même instruction pour les recompositions : la base contredit-elle le JO, ou l'a-t-elle devancé ? | seul, ~½ journée |
| Les 177 transferts isolés introuvables dans les tables | en partie repris le 27 octobre (`transferts_tables_trous.py`), non remesuré | seul, 1 jour |
| Rétroporter `pct_jamais_nommes` dans `p79_qualite` | `p81_qualite` l'a ; valeur faible depuis `95`/`120`/`137` | seul, 1-2 h |

### c. Le recensement de 1954, et les jalons qu'on n'a pas

| tâche | état | qui |
|---|---|---|
| ~~**Porter le séparateur relâché dans `extrait_1954.py`**~~ | **Abandonné par Adrien le 16 novembre** : gain de couverture faible (~100 atomes) pour un rejeu de sept fichiers. L'essai reste dans `archives/essais/essai_ligne_souple.py` | — |
| **Les notes de bas de page du volume de 1954** | `cog1954/ocr_brut` (958 pages) contient 129 « par décret/arrêté/loi du … » (44 des années 1940, 82 des années 1950) : des rattachements datés, à croiser avec `transferts_tables_jo.csv` | seul, 3-4 h |
| Les trois substitutions restantes (`:`, `t→1`, nom amputé) | à mesurer une par une après le séparateur | seul, faible valeur |
| **Le recensement de 1962** (arks des fascicules) | trouvé le 6 septembre, jamais téléchargé ; il servirait de contrôle indépendant de `97` et arbitrerait les 389 cantons de l'annexe VII (57,8 % d'accord) | **téléchargement** (Gallica, anti-robot) |
| Le recensement de 1975 | n'a plus qu'une valeur de contrôle (84 atomes vides en 1975-1980) | **téléchargement** |

**Réserve permanente** : *un décret nomme les cantons qu'il crée ou modifie,
jamais ceux qu'il vide.* Tout chaînage acte par acte hérite de ce biais.

---

## 2. Les villes à découper

326 villes (`cartes/sorties/villes_decoupage_cantonal.xlsx`) : **259 faites, 52
partielles, 15 à faire** au soir du 7 décembre (Toul, Dourdan, Avesnes, Le Quesnoy, Castelsarrasin écrites le soir ; au matin : 254, 20) (Hazebrouck, Bailleul, Carpentras, Saint-Maixent, Riom, Lunéville écrites ce jour-là) ; 1 378 lignes dans `cartes/coupes_ville.csv`, dont
1 347 tirées d'un texte. Recette de `98` § 5 a : 287 villes conformes, 7 en
défaut. Le skill `decoupe-ville` porte la méthode ; `cartes/a_inscrire_en_base.md`
porte ce que les découpages ont révélé et qui attend un SQL numéroté (lots
`112`, `114`, `115`, `124`, `144`, `145`).

| tâche | état | qui |
|---|---|---|
| **Les 5 défauts de recette** (7 décembre au soir) | Nice et Saint-Étienne 1857 corrigés (journal du 7 décembre). Restent, tous des inscriptions en base : aire perdue Bordeaux 1815 (rive droite à Cenon avant 1865, ANR : `a_inscrire` n° 75), Laval 1973 (Sud-Est à créer : n° 184), Brest 1973 (4 unités sur 8) ; fraction absente : Saint-Dizier, Compiègne (unités de 1973 à créer) | **Adrien** |
| **Les villes à faire** (bilan du 6 décembre ; onze écrites le 7, voir le JOURNAL : le (a) est vide, Castelsarrasin écrite le soir, sa base 1955-1992 au § 278 de `a_inscrire`) | 15 villes hors Paris et 11 arrondissements parisiens. **Les « 17 villes sur Gallica » étaient les arrêtés de l'an X, qui sont déjà sur le disque** dans l'OCR de Rondonneau t. 8 (`cartes/sorties/decoupe_grenoble/rondonneau_t8_djvu.txt`). (a) **Traçables sans rien télécharger** : Toul, Avesnes-sur-Helpe, Bailleul, Hazebrouck, Le Quesnoy, Riom, Saint-Maixent, Carpentras, Dourdan (an X, texte de rues ou de route ; aucun changement de limite trouvé ensuite, ni dans Wikipédia ni dans les 489 JO du disque) ; Castelsarrasin (décret 73-676 du 13 juillet 1973, `jorf_txt/JORF_19730717_164`, axe des voies). L'OCR est abîmé par endroits : collation possible sur le Bulletin des lois an X, 1er semestre (https://gallica.bnf.fr/ark:/12148/bpt6k6566479p/f542). (b) **Lus le 6 décembre** : Lunéville, ordonnance du 28 décembre 1825, art. 4 (Vezouze, canal du château, grande rue, rue Renaudon, rue de l'Orangerie, chemin des Fours, Champ de Mars, route de Blâmont ; `cartes/sorties/decoupe_luneville/ordonnance_1825_12_28.txt`), et l'an X est dans Rondonneau (noms révolutionnaires : rues Franklin, de l'Égalité, de la Constitution, un plan ancien est nécessaire) ; Bayonne, la loi du 25 avril 1895 ne fait que détacher Biarritz du canton Nord-Ouest, sans toucher la ville, et l'an X des Basses-Pyrénées n'est pas dans Rondonneau t. 8 (Saint-Esprit, rive droite de l'Adour, n'est réuni à Bayonne qu'en 1857 : chercher l'acte de 1857) ; **à télécharger** : Maubeuge, loi de juillet 1910 (JO du 8 juillet 1910 ; le décret du 26 mars 1958 sur le disque ne touche pas la ville) ; Lyon, actes de 1843, 1852, 1854, 1862, 1867, 1914 (liens Gallica dans `cantons/wikipedia/changements_wikipedia.csv`, dép. 69) et décret du 12 août 1964, limite V/VI (JORFTEXT000000852865). (c) **Archives** : Abbeville, décret du 21 octobre 1963 (`jorf_txt/JORF_19631025_251`), limite donnée par la seule teinte du plan annexé (an X à 1963 traçable seul) ; Lyon-XII et XIII de 1964, plan seulement (voir d'abord le plan « vers 1960 » envoyé par les archives de Lyon). Les 11 arrondissements de Paris (75106-75120) sont probablement les coupes `PQnn` de `101`, indexées par quartier : **à vérifier** avant d'y toucher | (a) seul ; (b) **téléchargement** ; (c) archives ; Paris : le plan de Gaudillère |
| **Les 60 partielles** | Strasbourg, Belfort, Villeurbanne-Nord 1968-1985 (pas de texte)… | selon la ville |
| ~~**Les unités à créer**~~ | **Fait le 9 décembre** (accord d'Adrien : « unités à créer ok, nomenclature ok ») : `179` (Dreux, Ajaccio, Bastia, Saint-Dizier, Laval, Compiègne, Vandœuvre, Cergy ; unités créées par `181` : Saint-Dizier-Est, Vandœuvre-lès-Nancy), `183` (leurs circonscriptions). Restent hors de la liste validée : Brest IV, VI, VII, VIII (1973-1992), Rennes IV, VI, VII-1 (noms et communes 1973-1992), Montauban III et IV (régime de 1973 non tracé) | — |
| **Les points de `144` à relire** | Issoudun 1815-1985 (images Rondonneau non collationnées sur Gallica) ; Montluçon 1858-1863 (Commentry, Hyds, Malicorne, Colombier laissées à Montluçon) ; Saint-Herblain 1973 (code 4452 déduit) ; Seclin coupée en 1992 et non 1994 ; les gestes « en sus » (communes rurales et noms tirés du décret) | **Adrien** |
| **Argenteuil, Sarcelles, Corbeil-Essonnes 1964-1968 ; Versailles 1964-1994** | **Sarcelles 1964 écrite le 7 décembre** (`95585-1964`, sans ancre ; `a_inscrire` n° 52 corrigé) ; Corbeil-Essonnes (art. 8) n'est délimitée que par les tracés vert et rouge du plan annexé : sans source traçable ; Argenteuil (art. 14) : aucun bout dit, deux rues absentes de la BD TOPO, plan annexé à trouver. Sans canton (fractions à tracer sur les décrets du 28 janvier 1964, `jorf_txt/JORF_19640130_25.txt` art. 14). Leur circonscription est posée par `145`. **Versailles, 29 novembre** : la planche p. 618 est photographiée. Les circonscriptions sont justes de 1958 à 1986 (`145` D, et l'ancien Ouest passé de la 6e à la 5e pour 1968-1986). Les quatre cantons de 1964 n'ont pas de texte, seulement les plans du décret : la planche n'en donne que l'allure (Nord-Ouest et Nord au nord d'A-D, Ouest et Sud au sud) | les trois : seul (skill) ; cantons de Versailles 1964 : sans source traçable |
| ~~Fontenay-sous-Bois, Saint-Maur, Villejuif, Vincennes, Argenteuil, Cergy, sans canton de 1976 à 1985~~ | **Fait** : `175` (8 décembre), puis le 9 décembre `180` (Saint-Maur 1968-1985), `182` (Argenteuil 1968-1985 ; 1964-1968 non tracé), Cergy dans `179`. Reste le canton d'Osny (1976-1985), sans unité | — |
| Vienne avant 1870 | `38544-1` couvre 1870-2013 sur le texte de Gaudillère | source d'avant 1870 |
| Les fractions posées n'ont pas de circonscription | toutes les fractions de `144` | seul, à mesurer |

---

## 3. Circonscriptions

| tâche | état | qui |
|---|---|---|
| **Le Jura et la Haute-Saône, 1958-1986** | 576 et 577 atomes sans circonscription. **Préparé le 17 novembre d'après Wikipédia, confirmé le 29 novembre par l'atlas** (Haute-Saône p. 530 : planche 1958-1986 identique ; Jura p. 324 : « même découpage et même numérotation qu'en 1820-1831 et 1852-1869 », identique à `composition_1815_1870.csv`) (JO des 14-15 octobre 1958, cité par trois pages sur quatre) : `sql/147` à blanc, 4 unités à créer, 1 176 appartenances, recette à 0 en 1960 et 1980 (essai annulé). Note : `docs/circo_1958_jura_haute_saone.md` | **appliqué le 29 novembre** (accord d'Adrien) ; cartes 39 et 70 à réexporter |
| **Le reste de 1958** | **Ordonnance 58-945 lue le 29 novembre** (`circo/ordonnance_58_945.py`) : `149` reclasse 17 cantons et en comble 46. Les treize unités absentes sont créées et peuplées par `151` (accord d'Adrien) ; manquent les fractions de 1958 de Lyon-1, 5, 10 et Strasbourg-Nord, -Est. **Pas-de-Calais fait le 29 novembre** (`152` cantons de Lens, Liévin, Houdain 1941-1968 ; `153` circonscriptions, 62-10, 12, 13@1958 créées avec l'accord d'Adrien) ; y restent Boulogne #6265 en 1985-1986, les cantons de 1973 absents à Avion, Méricourt, Mazingarbe, Cucq, Le Touquet (décret 73-818), Calais sans canton de 1958 à 1968, les coupes de Lens en trois et de Liévin en deux de 1964 (rues dans 62-5), et la carte 62 à réexporter. **Seine-Maritime faite le 29 novembre** (`154`, 76-03, 06, 07@1958 créées) ; y restent Le Havre sans aucun canton en base après le 1964-01-28 (Le Havre-7 et suivants à poser), les noms « Nord, Sud, Est » des cantons du Havre de 1888-1964, la carte 76 à réexporter. **Moselle faite le 29 novembre** (`155`) ; à confirmer : la répartition de Metz-Campagne entre les deux rives (géographique, Gaudillère à lire) ; y restent les cantons de 1973 absents à Saint-Avold, Desseling, Roncourt, Vergaville, et la carte 57 à réexporter. **Tous les départements traités le 29 novembre** (`156`-`160` : 44-01, 44-02, 68-04, 90-01@1958 créées ; trous de la passe `c54` ; comblement national par commune puis par canton de 1958). Puis `161` (Isère, Rhône 1973 par la loi 72-522 ; Corse 1978 par la loi de 1975 ; 8 unités créées), `162` (Paris complet), `163` (fractions de ville par recoupement avec la coupe de 1958). Restent : **Marseille** (les cantons ne tiennent pas dans les arrondissements : fractions par arrondissement et plans des bureaux de vote des 4e et 6e à trouver) ; les fractions des villes **sans coupe tracée** à la date de la fraction ou en 1965 (Nice, Strasbourg, Limoges, Le Mans, Clermont-Ferrand, Reims, Charleville, Toulon, Chalon, Sélestat, Bordeaux 1982, Jullouville, Vesly : skill `decoupe-ville`) ; Grenoble-IV, V, VI retirés de la 5e par `164` (30 novembre) et rattachés par voisinage, **à confirmer** sur Gaudillère (IV, V en 4e ; VI en 2e) ; Senneville-sur-Fécamp posée par `164` (décret du 24 août 1953) ; **décision d'Adrien du 30 novembre : ces fractions (70, sur 18 villes) restent en trou tant qu'il n'y a pas de texte, pas de rattachement par voisinage** ; Le Havre-III à VII de 1964 délimités par le seul plan annexé au décret du 28 janvier 1964, non publié au JO ; les « DOUTE » de `circo/regles_1958_1986.py` que le JO tranche se lisent dans `circo/ordonnance_58_945_ecarts.csv` | seul |
| **La IVᵉ République dans le Nord, le Pas-de-Calais et la Seine-et-Oise** | `122` pose une liste par département ; ces trois départements étaient divisés en plusieurs circonscriptions (JOURNAL, l. 10241-10244). Jamais inscrit ici jusqu'au 16 novembre | seul, à sourcer |
| **Contrôler la couche circo par l'annexe VI, §§ 1, 3, 4, et § 6 pour 1958 et 1986** | § 5 fait (`36`), § 6 fait pour 1870-1940 (`diag/62`). Mesure rapide du 16 novembre, villes partagées entre plusieurs circonscriptions, base contre atlas : 14/22 (1890), 35/41 (1930), 36/43 (1962), 84/81 (1988) | seul, 1 jour |
| **Contrôle indépendant de la couche moderne** | les contours publiés sur data.gouv.fr (Licence Ouverte) joueraient le rôle de GEOFLA pour les cantons ; rien dans `sources/` | **téléchargement**, puis seul |
| Les 8 atomes coupés entre circos sans l'être entre cantons | voir § 0 bis, même figuré | seul |

---

## 4. Paris et la Seine

| tâche | état | qui |
|---|---|---|
| **Les quartiers coupés par une rue** | `101` : 32 fractions `PQ`, 14 quartiers conformes. Restent Grandes-Carrières 1986, Javel 1986 (variante A ou B), Grenelle et Javel 1928-1940 (la légende contredit le plan), Plaine-Monceau / Épinettes 1958-1986, numéros du 7ᵉ et du 11ᵉ contredits par le plan | **Adrien** (arbitrages sur planche) |
| **Les onze annexées en 1815-1820 et 1831-1848** | posées par la règle « Seine / rue de Lagny » (`seine_annexees_circo.csv`), chaque ligne notée « à confirmer sur la planche » ; Bercy surtout | **Adrien** (photo des planches 1815 et 1831) |
| **Dater la période `?-?`** | `56` la pose sur 1898-1902, `provisoire`, par inférence | seul (législatives de 1898), 1-2 h |
| ~~**La licence d'ALPAGE-Vasserot**~~ | **Réglé le 16 novembre** selon les consignes d'Adrien (21 août, 25 octobre) : `LISEZMOI.md` dit maintenant qu'une carte tirée d'une source ODbL est une œuvre produite, publiable avec le crédit, et que seule la base dérivée est exclue | — |
| **Confronter la transcription de 1946 et 1958 au JO** | Légifrance ne reproduit pas les tableaux annexes | **téléchargement** |
| Stabilité cantonale de la Seine 1945-1968 | aucun acte pour la Seine entre 1945 et 1967 hors 67-590 et 67-591 ; unités `provisoire` | seul, partiellement |
| ~~Rendre le sol à la mère jusqu'à la naissance de la fille~~ | **Fait le 17 novembre** (décision d'Adrien du 16) : `84` § 4 ter, `partition_a_naitre`. 378 filles, 4 832,7 km² rendus à 1870, emprise identique, recouvrement nul, 32,7 km² changent de canton (`ETAT.md` § 2.1 bis, `sql/diag/diag_rendu_mere.sql`). 74 départements réexportés (rc 0, 6 648 Mo) ; contrôle national du 18 novembre : 379 filles rendues, 58 autres absents (61 avant), couture sous 50 m² par paire | — |
| Belleville 1857-1863 | ligne par défaut posée le 29 octobre | Archives nationales C 1344 / C 1751 |
| Renommer « Paris 1e à 3e » de 1945-1958 en « Seine » | `V1945_1958#1..3` | seul, 15 min (modifie de la donnée : passage à part) |
| ~~`circo/seine_second_empire.csv`~~ | **Supprimé le 16 novembre** à la demande d'Adrien (`git rm`) ; le contenu reste dans l'historique | — |
| Les 14 atomes `S…` orphelins de `21` | Congerville (`S91173`) en est un : pas de polygone ANR, même géométrie que l'atome 37478, à Méréville de 1815 à 1968. Ce n'est pas un trou | seul (déclarer ou retirer) |

---

## 5. ANR-COMMUNES

| tâche | état | qui |
|---|---|---|
| **Acter le sort de la double trame** | de fait : la carte lit la partition `84` (ANR, GEOFLA en repli), `atom_geom` est gardée. Une phrase d'Adrien, puis `ETAT.md` § 2.1 | **Adrien** |
| ~~**Les atomes doublons de `a82_doublon`**~~ | **Retirés le 16 novembre** par `sql/146` (cas B, décision d'Adrien) : les 24 appartenances de 13413 et 20324, toutes couvertes par la même unité chez 14327 et 36152. Les atomes restent dans `atom`, sans appartenance | — |
| **Signaler à l'équipe ANR** | Beauvais, Flipou/Senneville, la Corse sans édition historique, 3 `Poly_ID` à double fenêtre, 532 trous de chronologie, le territoire du Perreux (corrigé chez nous par `100`), la sémantique `1923_0/1_<IGN>` des `poly_id` | brouillon seul, **envoi Adrien** |

---

## 6. Avant 1870

L'essentiel est posé (`105`-`107`, `91` ; 35 942 atomes à canton en 1816,
37 193 en 1869 ; `membership` fait la frontière : rien dans les 73, 74 et 06
avant 1860).

| tâche | état | qui |
|---|---|---|
| **L'arrondissement de Grasse avant 1860-1863** | 59 atomes du 06 sans rien (voulu dans `t106_absent`) ; les cantons existent | seul, 1-2 h, mais **Adrien** pour le département de l'unité |
| ~~La Mayenne 1852-1870~~ | **fait le 29 novembre** : planche photographiée, 27 cantons dans `composition_1815_1870.csv`, `106` rejoué pour le 53 (272 atomes en 3 circonscriptions) | — |
| Villeurbanne avant 1852 ; Lyon, Marseille, Strasbourg à reprendre à l'atome | `circo/verif_1815_1870.md` l. 180-190 | selon la source |

---

## 7. Dettes et démarches

| tâche | état | qui |
|---|---|---|
| **Licence Cassini EHESS** — plus urgente qu'avant | 9 décembre : crédit ajouté à la description Commons de chaque carte (`CREDIT_CASSINI` dans `index.html`) ; courriel prêt en brouillon Gmail (« Réutilisation des données … : licence et crédit »), **sans destinataire** : aucune adresse du CRH trouvée (Gmail ne garde pas le courriel du 10 août, cassini.ehess.fr ne répondait pas) | **Adrien** (adresse, puis envoi) |
| **Le rapport à Victor Gay** | `cantons/rapport_pour_victor_gay.md` n'a pas bougé depuis le 14 août ; la base a beaucoup changé. Y joindre Le Theux (08447) et Sognolles-en-Montois (77454) | mise à jour seul, **envoi Adrien** |
| CRH-EHESS et INSEE | courriels du 10 août sans réponse | **Adrien** |
| **Archives municipales, 80 demandes du 29 novembre** | 47 réponses au 13 décembre ; réponses des 10-12 décembre traitées le 13 (aucun tracé fourni ; tracés sur les textes : Chambéry 1973-2013, Saumur 1801-1963, Arras 1801-1982 ; Toulon : 6Fi121-122 = plans de 1854 déjà vus ; 1973-2013 tracé le 13 sur le décret 73-771 (1964-1973 sans texte ; fractions 1973-1998 à inscrire, `a_inscrire` n° 46) ; Aix 1801-1982 tracée sur l'arrêté du 17 frimaire an X (page fournie par Adrien) ; Bailleul : bureaux de vote, confirme) ; au 9 décembre (Bailleul confirme `59043-1801` ; Douai : plans 1896 et 1982-1990 sur place ; Beauvais, Niort : listes électorales sur place ; Auxerre : orientation, listes électorales 1806-1939 en ligne ; remerciements envoyés à ces cinq le 9 décembre), suivi dans `docs/demandes_archives_municipales_2026-11.md`. Découpés le 30 novembre : Clermont-Ferrand 1982-2013, Mâcon 1815-1973, Grenoble 1891-1973, Dunkerque 1801-1982 (cartes réexportées le 1er décembre). Remerciements envoyés le 4 décembre, suivi Excel `docs/suivi_archives_municipales_2026-12.xlsx`. Les 8 « orientation » ont une solution sans archives (`docs/orientation_archives_2026-12.md`) : Bordeaux 1973-2015 et Moissac 1973-2015 sur les décrets du 13 juillet 1973 au dépôt (formulaire bordelais inutile), Orange 1801-2015 et Melun 1801-1976 (la Seine ; île à trancher) sur l'an X, Nice 1860-1973 (Paillon, loi 1919, décret 1955, textes via Wikipédia à confronter au JO), Amiens 1801-1973 (rues de l'an X), Chartres 1801-1870 (prolonger 1870 en hypothèse), Oloron rien à faire ; Grenoble, la loi du 14 avril 1891 (Gallica) pour le sud de la commune ; Dunkerque 1982-2013 sur le décret 82-128 ; Saint-Omer tracé le 1er décembre (carte 62 réexportée ; Arques à inscrire de 1985 à 1992, `a_inscrire` n° 268) ; Lyon : plans de 1848, 1867 et vers 1960 reçus (aucune coupe, à tracer) ; Nancy 1973-2013 écrite le 1er décembre (populations Est / Sud à vérifier, `a_inscrire` n° 269) ; Sens et Auxerre écrites le 1er décembre (carte 89 réexportée ; Auxerre : côté de la ville déduit, le décret du 11 thermidor an XII est à demander aux Archives de l'Yonne ; `a_inscrire` n° 270) ; Villeurbanne 1Fi397 en ligne à regarder ; Sens : photos de 1Fi817 et 1Fi562 à demander ; réponses du 4 décembre après les remerciements (aucun mail encore) : **Lens** (décrets de 1962 et 1991 : 1964-2013 écrit le 5 décembre, carte 62 réexportée ; plan de 1961 à ouvrir dans Gmail ; Nord-Ouest 1968-1992 à inscrire, `a_inscrire` n° 274), **Dijon** (plans de 1860 et 1900 en ligne, tracer 1815-1907), Limoges (PDF de cotes lu : 1K527 « plans des cantons » 1936-1956 sur place, recensements par canton en ligne 1881-1901), Vannes (orientation) ; 33 villes sans réponse | seul : tracés listés dans la note ; **Adrien** : île de Melun, Gallica |
| Houat et Hœdic | `45` § 5 cherche désormais 56085 et 56086 (corrigé le 16 novembre) ; HAC n'a aucune ligne pour eux, `11` les pose à Quiberon (5630) de 1870 à 1891 alors que Le Palais est à Belle-Île (5622) | pièces d'archives |

---

## 8. À mesurer avant d'écrire

| tâche | état | qui |
|---|---|---|
| **Les séries closes avant 1999** | **Triées le 7 décembre** (`sql/diag/diag_series_closes.sql`, `build/diag/series_closes_2026-12-07.log`) : 205 atomes entiers dont ANR continue le dessin ; 184 sont des villes dont les fractions couvrent la suite (voulu). **19 villes sont sans canton entre la fin de l'atome entier et le début de leurs fractions** : Aix-les-Bains 1955-1985, Castelsarrasin 1955-1992, Thonon 1955-1998, Argenteuil 1964-1985, Sarcelles 1964-1976, Villeurbanne 1964-1968, Ajaccio, Anglet, Dreux 1973-1982, Échirolles, Méricourt, Saint-Avold, Vénissieux 1973-1985, Vandœuvre 1973-1998, Cergy, Fontenay-sous-Bois, Saint-Maur, Villejuif 1976-1985, Joué-lès-Tours 1982-1985 (beaucoup déjà au § 2 ; les autres demandent les fractions de la période, unités existantes : un lot `a_inscrire`). **2 sans relais** : l'atome 33057 (76601, canton 7601 jusqu'en 1955, ANR jusqu'en 1973) et Thouars (37559), dont les fractions de 1973-2013 sont posées sur l'atome 16608, commune qu'ANR ne dessine plus depuis 1885 : à vérifier sur la carte. **Doublons atome entier / fractions** (§ 3) retirés par `173` pour les 36 villes découpées. **76 communes ont des fractions sans aucune ancre** (§ 4), dont 59 créées par `c68` sur des lignes du recensement de 1968 mal rangées (Aurimont : « Canton Nord » sous son code). `174` en a retiré 321 appartenances sur 54 communes, là où la commune entière les couvrait déjà. Restent : Bagnolet et Sélestat (vraies villes, lignes à tracer), Feytiat (13837, Limoges-Est et -Sud en 1968-1973 : plausible, laissée ; 11333 et 13094 réglés par `178` le 9 décembre), et les 17 fractions sans ancre d'autres origines | seul |
| Les absorptions anciennes | `absorption_ancienne` n'a qu'une ligne (Cherré) ; plus aucun autre trou intérieur 1870-1940 hors Alsace-Moselle. HAC pourrait la peupler | seul |
| **Ne jamais refermer un trou intérieur d'office** | il faut l'acte et l'absorbante | — |

---

## 9. Voies explorées et fermées — à ne pas rouvrir sans raison neuve

| voie | verdict | date |
|---|---|---|
| **HAC comme source de filiation pour `11`** | essayé, mesuré, **abandonné** : 11 paris perdus sur 425 contre 4 sur 414. HAC ne nomme qu'une mère quand il y en a plusieurs | 20 août |
| **Les transferts de communes lus dans le volume de 1954** | 311 candidats, 227 réfutés par la géométrie, les survivants indiscernables du bruit | 14 août |
| **`ID_GEOFLA.tab`, `insee_former.do`** | l'un est la table attributaire du shapefile, l'autre de l'harmonisation de noms | — |
| **L'appariement par nom contre le COG 2005** | abandonné au profit des mouvements INSEE, traçables ligne à ligne | — |
| **Le pseudo-découpage appliqué à Paris 2009** | mesuré puis écarté : il relierait 17 des 18 circonscriptions parisiennes en une seule composante | — |
| **ADMIN EXPRESS comme trame de découpe** | 26 % des coupes ; la BD TOPO et les textes ont fait le reste | 11 août |
| **Cassini-Geopeuple** | CC BY-NC-SA, incompatible. (ALPAGE-Vasserot et l'ISPF ont été rouverts par Adrien le 21 août et le 25 octobre : une carte tirée d'une source ODbL est publiable avec le crédit — voir § 4 pour la contradiction qui reste dans `LISEZMOI.md`) | — |
| **Le volume de 1954 comme source de transferts** | voir plus haut | — |
| **Le recensement de 1954 comme cause du trou 1941-1953** | réfuté par `94` : la perte de lecture est générale (19 à 42 % des communes de presque tous les départements), pas quelques fascicules | 6 septembre |
| **Le mur 1986-1989 comme cœur du trou** | réfuté le 23 septembre : le trou s'ouvrait en 1974 ; 65 atomes vides en 1987 aujourd'hui | 23 septembre |

### Les 318 atomes de 1870 — deux problèmes sous un seul nombre

Les 318 ne sont **pas** des atomes sans géométrie : `diag_sans_geometrie.sql`
(5 septembre) n'en trouve aucun qui n'ait ni `atom_geom` ni polygone ANR à la
date. Ce sont des atomes **absents du résultat de `carte_partition_atome`** : un
atome ne ressort que si son propriétaire a gagné au moins une face, et
l'arbitrage (`est_repli`, `aire`, `pid`) donne tout à un polygone mieux classé
qui le recouvre — le cas d'une fille reportée en arrière par `11`, dont le
repli GEOFLA se superpose au polygone ANR de sa mère. Les fractions perdues au
profit de leur mère sont traitées par `99` § 2 a0 (3 octobre) ; la règle
mosaïque de `86` en rend 13. Les non-fractions (Goutrens) sont une limite de la
source. **La question utile est « à qui leur sol a-t-il été donné ? »** (§ 0
point 2) : repris à presque 100 %, la carte n'a pas de trou, elle a un défaut de
légende.

**Recompté le 16 novembre** (passe complète de `diag_partition.sql` à
1870-12-01, puis la requête du § 6 de `diag_sans_geometrie.sql`) : **61**
absents, dont 52 fractions, contre 318 au 5 septembre. La règle mosaïque de
`86`, le bloc « muets » de `84` et les reprises ont rendu les autres. Leur sol
est **entièrement** repris : 834,97 km² à eux, 835,09 km² sous leurs voisins
dans la partition. Le léger excédent vient des lisières. Aucun n'est à
personne, aucun n'est repris à moins de 95 %. Sur les 9 non-fractions, le
§ 8 du journal (vingt premiers seulement, par département) en nomme 6, toutes
corses : 2A237, 2A294, 2B044, 2B076, 2B151, Venaco. Les 3 autres ne sont pas
nommées ; il faut relancer avec `LIMIT` levé pour les connaître. Rien n'est à
corriger dans la carte. Le reste est une question de légende :
dire que ces atomes existent à la date sans y avoir de face propre.

*Une population définie par « absente du résultat d'une fonction » n'est pas
celle définie par « absente des tables qu'elle lit ».*
