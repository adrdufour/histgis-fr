# Villes « orientation » : solutions trouvées (4 décembre 2026)

Huit services d'archives municipales ont répondu à la demande du 29 novembre 2026 en renvoyant ailleurs (AD, préfecture, formulaire).
Cette note dit, ville par ville, ce que la base a déjà, ce qui manque, et la source qui permet de le combler.
Le suivi des 80 demandes est dans `docs/suivi_archives_municipales_2026-12.xlsx`.

| Ville | Déjà dans la base | Trou | Source trouvée | Traçable ? |
|---|---|---|---|---|
| Melun | 1801-2013 | aucun | Rondonneau an X : la Seine | **Tracée le 4 décembre** (île au Nord) |
| Amiens | 1973-2013 | 1801-1973 | Rondonneau an X : listes de rues des 4 cantons | Oui, long (plan ancien nécessaire) |
| Chartres | 1870-2013 | 1801-1870 | aucun texte | **Écrite le 4 décembre** en hypothèse (ligne de 1870 prolongée) |
| Nice | 1973-2013 | 1860-1973 | Paillon (1860) ; loi 7 février 1919 ; décret 19 janvier 1955 | 1860 et 1919 tracés, non écrits (textes à lire) |
| Orange | rien | 1801-2015 | Rondonneau an X : ligne de rues | **Écrite le 4 décembre** (1801-2013) |
| Bordeaux | 1801-1973 | 1973-2015 | décret 73-657 du 13 juillet 1973 (au dépôt) | **Écrite le 4 décembre** (8 cantons, 1973-2013) |
| Moissac | rien | 1973-2015 | décret du 13 juillet 1973 (au dépôt) | **Écrite le 4 décembre** (variante D) |
| Oloron-Sainte-Marie | 1858-2013 | aucun | deux communes distinctes avant 1858 | Rien à faire |

## Melun (77288)

Rondonneau, t. 8, note de l'arrêté de l'an X (`cartes/sorties/decoupes/38185_grenoble/rondonneau_t8_djvu.txt`, l. 33057) :
« La Seine sert de délimitation pour le territoire de la ville de Melun : la partie qui se trouve sur la rive droite forme la division du nord ; et celle située sur la rive gauche forme la division du sud. »

Le décret du 28 octobre 1975 (déjà tracé, `77288-1`) est le premier changement trouvé.

La ligne 1801-1976 est donc l'axe de la Seine, de la limite du Mée à celle de Vaux-le-Pénil.

**Fait le 4 décembre 2026** : ligne `77288-1801-seine` (1801-1976), axe du bras sud de la Seine. Le texte ne dit rien de l'île Saint-Étienne ; Adrien l'a donnée au Nord. Nord 627 ha, Sud 173 ha.

Plans vus sur Numel.fr (archives de Melun) :
- *Seine-et-Marne, arrondissement de Melun, cantons de Melun (Nord et Sud), 1884*, 1/10 000 ([visionneuse](https://melun.prod-osiros.decalog.net//viewer.php?docId=25681)).
  - Sa légende ne porte que des limites de commune, pas de limite de canton.
  - Il ne tranche pas l'île.
- *Service de la voirie, limites des cantons* (1 Fi, non daté, [visionneuse](https://melun.prod-osiros.decalog.net//viewer.php?docId=28360)).
  - Il découpe la ville en 9 secteurs numérotés : ce sont les cantons de cantonniers (voirie), pas les cantons électoraux.
  - Il ne sert pas.
- *Plan des cantons, 1884* (1 Fi 2179) : notice sans image en ligne.

## Amiens (80021)

Rondonneau, l. 49235-49300 : l'arrêté de l'an X divise la ville en 4 justices de paix, chacune décrite par une liste de rues.
- 1er : Nord-Est, avec Allonville et Poulainville.
- 2e : Sud-Est, avec Cagny, Camon, Longueau et Rivery.
- 3e : Sud-Ouest, avec Pont-de-Metz.
- 4e : Nord-Ouest, avec Argœuves, Dreuil, Saint-Sauveur et Saveuse.

Méthode : placer les rues de 1801 sur un plan ancien (noms disparus : rue des Rinchevaux, cloître de la Barge…) puis tracer les trois ou quatre limites.

Une liste de rues ne donne pas de ligne : il faut un plan d'Amiens vers 1800-1850. Pistes :
- AD 80, plans en ligne ;
- Gallica, quand il sera accessible.

Période : 1801-1973. Aucun changement intermédiaire n'a été repéré, mais aucune vérification n'a été faite pour 1941.

## Chartres (28085)

La ligne `28085-1` (Gaudillère, circonscriptions 1928-1940) sert depuis 1870.

L'an X (Rondonneau l. 33936-33945) ne donne que les communes rurales, sans limite dans la ville :
- Nord : Champhol, Lèves, Mainvilliers, Saint-Prest…
- Sud : Luisant, Lucé non cité, Morancez…

Wikipédia confirme que Chartres-Nord et Chartres-Sud existent de 1800 à 1973 sans changement signalé.

**Proposition :** prolonger `28085-1` jusqu'en 1801, marquée « hypothèse ».
- Pour : la répartition des communes rurales concorde avec une ligne qui traverse la ville d'ouest en est.
- Contrôle possible : la presse d'Eure-et-Loir numérisée par les AD 28 (listes électorales par canton) et les annuaires départementaux.
- Gallica est bloqué depuis ce poste (Cloudflare, 403).

**Fait le 4 décembre 2026** : ligne `28085-1801-hyp` (1801-1870), même géométrie que `28085-1`, source `main`, note « HYPOTHESE ». Nord 688 ha, Sud 1 005 ha.

## Nice (06088)

Les textes viennent de Wikipédia (articles « Canton de Nice-1 » à « Nice-6 », « Nice-Est », « Nice-Ouest »), qui cite les textes officiels.

Avant de tracer, les confronter au JO :
- JO du 9 février 1919 environ ;
- JO de janvier 1955.

### 1860-1919 : décret impérial du 24 octobre 1860

- Nice-Est : rive gauche du Paillon.
- Nice-Ouest : rive droite du Paillon, avec Saint-André, Falicon et La Trinité.

La limite est donc l'axe du Paillon, de la limite communale à la mer.

### 1919-1955 : loi du 7 février 1919

- **Nice-1** : « partie de la ville de Nice, limitée par la rive gauche du Paillon, la rue en face du pont Garibaldi, la place de ce nom, la rue Ségurane, la place Bellevue, et le quai du Midi jusqu'à l'embouchure du Paillon » (Vieux-Nice).
- **Nice-2** : « partie de la ville de Nice, située sur la rive gauche du Paillon en dehors du canton de Nice-1 », avec La Trinité-Victor.
- **Nice-3** : « partie nord-est de la ville de Nice sur la rive droite du Paillon limitée par la place Masséna, les avenues de la Gare, Malausséna et Borriglione et le chemin de grande communication n° 14 », avec Falicon et Saint-André.
- **Nice-4** : le reste, à l'ouest de la même ligne.

Il y a trois lignes :
- le Paillon ;
- l'axe Masséna, avenue de la Gare (Jean-Médecin), Malausséna, Borriglione, GC 14 ;
- le contour de Nice-1.

### 1955-1973 : décret du 19 janvier 1955 (6 cantons)

Les textes complets sont dans les articles Wikipédia :
- Nice-1 : quai des États-Unis, Rauba-Capeu, place Guynemer, quai Papacino, rue Cassini, place Garibaldi, quai Saint-Sébastien, bd Jean-Jaurès, place Masséna, av. des Phocéens.
- Nice-2 : place Masséna, av. de la Victoire, pont Barla, bd Risso, bd Vérany, voie ferrée Nice-Vintimille jusqu'à Riquier, bd du Mont-Boron, Mont-Alban…
- Nice-3 : av. de la Victoire (24 à la fin), bd Raimbaldi, rue d'Urfé, bd de Cimiez, av. des Arènes, av. de Savoie, av. Pierre-Loti…
- Nice-4 : place Masséna, av. de la Victoire, Malausséna, Borriglione, av. du Ray, av. Saint-Sylvestre (1-19), bd de Cessole, bd Gambetta jusqu'à la mer.
- Nice-5 : Malausséna, place de la Libération, Borriglione, av. du Ray, av. et chemin de Gairaut, l'Ariane et le Paillon.
- Nice-6 : le reste ; pas de texte sur Wikipédia.

**4 décembre 2026** : 1860 tracé et éprouvé à blanc (Paillon, de l'embouchure à la limite de La Trinité, 5 989 m ; Est 926 ha, Ouest 6 454 ha), non écrit : le décret de 1860 n'est connu que par Wikipédia. Commande prête : `cartes/sorties/decoupes/06088_nice/cmd_1860.sh`. 1919 était déjà tracé (`cmd_1919.sh`). 1955 n'est pas en base (la base garde les quatre cantons de 1919 jusqu'en 1973).

## Orange (84087)

Rondonneau, l. 52246-52262, arrêté de l'an X : « ligne qui, partant du nord au sud, passera par la grande route, les rues de l'Ange, de la Poulasserie, la grande place, les rues de la Pillerie, Fusterie, la place du Cirque et la rue de Pourtoules, et prenant ensuite la grande route qui conduit à Avignon ». Le 1er (Est) est à l'est de cette ligne, le 2e (Ouest) à l'ouest.

Sur Légifrance, les seuls décrets de cantons du Vaucluse avant 2014 sont ceux de 1973 (73-772), de 1985 (85-152) et de 2007 (limites de communes).
- Les décrets de 1973 et 1985, lus dans `jorf_txt/JORF_19730804_180_col.txt` et `JORF_19850201_27_col.txt`, ne touchent qu'Avignon.
- La ligne de l'an X vaut donc de 1801 à 2015, sauf texte du XIXe siècle non repéré.

Méthode :
- grande route = ancienne N7 ;
- noms anciens à retrouver (rue de la Poulasserie, rue de la Pillerie, rue de la Fusterie) ;
- la place du Cirque est devant le théâtre antique ; la rue de Pourtoules existe encore.

**Fait le 4 décembre 2026** : ligne `84087-1801-n7` (1801-2013), 8 775 m. Rue de l'Ange = rue Victor-Hugo (place de Langes) ; grande place = place de la République ; Fusterie = rue Petite-Fusterie ; place du Cirque = place des Frères-Mounet ; grande route = ancienne RN 7 (D907) des deux côtés. Poulasserie et Pillerie non retrouvées (moins de 100 m chacune). Est 3 004 ha, Ouest 4 434 ha ; population IRIS 51,7 % à l'Est contre 49,8 % légal.

## Bordeaux (33063)

Le décret 73-657 du 13 juillet 1973 crée huit cantons dans la ville. Texte au dépôt : `jorf_txt/JORF_19730717_164_col.txt`, l. 1436-1500, rue par rue.

Sur Légifrance, après 1973, il n'y a que :
- le décret 82-29 du 15 janvier 1982, qui ne touche que Blanquefort, Carbon-Blanc, Cenon, Mérignac, Pessac et Villenave-d'Ornon ;
- les décrets de 1993 et 2007, qui portent sur les limites de communes.

Il n'y a pas de décret en 1985. Le texte de 1973 vaut donc pour 1973-2015.

La base n'a rien pour Bordeaux après 1973. C'est la plus grosse lacune des huit villes, et elle se comble sans les archives : le formulaire « Mes démarches » devient inutile.

**Fait le 4 décembre 2026** : huit lignes `33063-1973-*` (1973-2013), dont la Garonne et V / VI reprises des lignes de 1801-1973 (mêmes voies). Rues prolongées en droite des quais à l'axe de la Garonne (200 à 570 m). « Rue d'Ornano » prise sur 853 m par le cours Maréchal-Juin, dans son alignement. Population IRIS à ±4 % des populations légales de chaque canton. Bordeaux-VIII manque en base avant 1982 (`a_inscrire_en_base.md`, n° 271).

## Moissac (82112)

Le décret 73-676 du 13 juillet 1973 crée Moissac-I et Moissac-II. Texte au dépôt : `jorf_txt/JORF_19730717_164_col.txt`, l. 3602-3614. La limite suit l'axe du boulevard Camille-Delthil, du boulevard Delbrel et de l'avenue Cayrou.

Sur Légifrance, le seul décret suivant pour le Tarn-et-Garonne est le 91-220 du 27 février 1991, qui ne touche que Montauban. Montauban 1992 est déjà tracé.

La limite de 1973 vaut donc jusqu'en 2015. Trois voies seulement : c'est la ville la plus rapide à faire.

**4 décembre 2026** : la ligne urbaine est tracée (voie ferrée, boulevards Camille-Delthil et Pierre-Delbrel, avenue Henri-Cayrou, Tarn ; 896 m, `cartes/sorties/decoupes/82112_moissac/ville.wkt`). Mais la commune fait 86 km² et le texte ne dit rien hors de la ville : le point triple Saint-Paul-d'Espis (I) / Montesquieu (II) est à 9 km au nord-ouest, et le sud du Tarn ne touche que des communes d'autres cantons. Prolongement à décider (populations dans le compte rendu). La base n'a les fractions qu'à partir de 1992.

**Écrite le 4 décembre** (`82112-1973`), variante D choisie par Adrien : au nord, une droite plein nord du bout de la ligne urbaine jusqu'à la limite communale (6,8 km) ; au sud, toute la rive gauche du Tarn à Moissac-I, la ligne suivant le Tarn jusqu'au point où il devient limite communale. I : 3 976 ha, II : 4 615 ha ; I a 47 % de la population (46,3 % en population légale). Coût : I touche Montesquieu (canton II) sur 5,2 km. Le trou 1973-1992 de la base est l'entrée n° 273 de `a_inscrire_en_base.md`.

## Oloron-Sainte-Marie (64422)

Avant la loi du 18 mai 1858, Oloron et Sainte-Marie sont deux communes, chefs-lieux de deux cantons (Oloron et Sainte-Marie).

Aucune des deux n'est partagée entre cantons, donc il n'y a rien à tracer avant 1858. La ligne `64422-1858-est-ouest` (ancienne limite communale) prend le relais en 1858.

Il faut seulement vérifier que la base n'attend pas une coupe d'Oloron-Sainte-Marie avant 1858, c'est-à-dire que l'unité 1801-1858 correspond bien aux deux communes séparées.
