# Cantons urbains « sans unité » (1973-1998) : ce qu'en dit Wikipédia

Recherche du 16 novembre 2026, en lecture seule. Wikitexte brut (`action=raw`) de
fr.wikipedia.org : les 15 pages « Liste des cantons de … », la « Liste des cantons de la Corse
de 1811 à 1975 » et 92 pages de cantons. Les fichiers sont dans le scratchpad de la session
(`…/scratchpad/wp_cantons/` et `…/wp_cantons/pages/`). La base n'a été lue que par SELECT.

Comment lire le tableau :

- **Texte** : le décret tel que Wikipédia le cite. Quand la référence de Wikipédia est un lien
  Légifrance, le tableau le dit (« WP→Légifrance »). Le JO entre parenthèses vient de
  `cartes/a_inscrire_en_base.md` quand Wikipédia ne le donne pas.
- **Unité candidate** : une unité qui existe déjà en base. Les surfaces en km² sont celles de
  `geofla_canton` / `geofla_commune`, qui ne comptent que les communes entières : elles viennent
  de la base, **pas** de Wikipédia.
- **Règle (a)** : « oui (déjà en base) » veut dire que le canton a déjà une unité, sous un autre
  nom ou un autre numéro. Le cas tient alors à un nom que `137` n'a pas reconnu, et rien n'est à
  créer.

## Tableau récapitulatif

| Canton | Période | Texte (décret, JO) | Devenir au régime suivant | Unité de base candidate | Règle (a) ? | Source Wikipédia |
|---|---|---|---|---|---|---|
| Angers-II | 1973-1985 | 73-727 du 23/07/1973 (WP→Légifrance) ; 85-84 du 23/01/1985 | renommé Angers-Est | **4902** (nommée Angers-II 1973-1985 depuis `144`) | oui (déjà en base) | Liste des cantons de Maine-et-Loire ; Canton d'Angers-2 ; Canton d'Angers-Est |
| Angers-III | 1973-1985 | idem | redécoupé (III, IV, V → Sud, Centre, Trélazé) ; reprend l'Est de 1964 | **4903** (Centre) | oui (déjà en base) | Canton d'Angers-3 ; Liste… Maine-et-Loire |
| Angers-IV | 1973-1985 | idem | même redécoupage ; Andard, Brain, Sarrigné, Trélazé | **4936** (Trélazé) | oui (déjà en base) | Canton d'Angers-4 |
| Angers-V | 1973-1985 | idem | même redécoupage ; sud de la Maine (la Baumette) | **4937** (Sud) | oui (déjà en base) | Canton d'Angers-5 |
| Angers-VI | 1973-1985 | idem | renommé Angers-Ouest | **4938** | oui (déjà en base) | Canton d'Angers-6 ; Canton d'Angers-Ouest |
| Angers-VII | 1973-1985 | idem ; 82-61 du 20/01/1982 (détache VIII) | renommé Angers-Nord | **4939** | oui (déjà en base) | Canton d'Angers-7 ; Canton d'Angers-Nord |
| Angers-VIII | 1982-1985 | 82-61 du 20/01/1982 (WP→Légifrance) | renommé Angers-Nord-Ouest | **4941** | oui (déjà en base) | Canton d'Angers-Nord-Ouest |
| Cholet-Ouest | 1961-1973 | décret du 10/08/1961 (JO 15/08/1961 p. 7659, WP→Légifrance) ; 73-727 | redécoupé en Cholet-I à III | **4935** (nommée Cholet-Ouest 1961-1973) | oui (déjà en base) | Canton de Cholet-Ouest ; Canton de Cholet-1 |
| Brest-I | 1973-1992 | 73-720 du 23/07/1973 ; 85-74 du 22/01/1985 ; 91-211 du 27/02/1991 (WP→Légifrance) | 1991 : partagé entre Brest-Saint-Pierre et Brest-Plouzané | **2903** (nommée Brest-I 1973-1992) | oui (déjà en base) | Canton de Brest-1 ; Liste des cantons du Finistère |
| Brest-VII | 1973-1985 | 73-720 | 1985 : divisé en Brest-VII (nouveau) et Guipavas | 2951 Guipavas (49,9 km² ruraux) ou une unité « Brest-VII » 1973-1992 | incertain | Canton de Guipavas ; Liste… Finistère |
| Brest-VII | 1985-1992 | 85-74 ; 91-211 | 1991 : IV, VI, VII, VIII → cinq cantons | 2944 Cavale-Blanche-Bohars-Guilers (26,5 km²) ; 2946 (Gouesnou, 12,3) ; WP dit 2950 Kerichen | incertain | Canton de Brest-Kerichen ; Canton de Brest-Cavale-Blanche-Bohars-Guilers |
| Rennes-IV | 1973-1985 | 73-723 du 23/07/1973 ; décret du 16/01/1985 (JO 18/01/1985 p. 686) | renommé Rennes-Nord ; Betton détaché en 1991 (91-214) | **3532** (Rennes-Nord en 1999) | oui (renommage, unité existante) | Canton de Rennes-4 ; Canton de Rennes-Nord ; Liste des cantons d'Ille-et-Vilaine |
| Rennes-VI | 1973-1985 | 73-723 ; décret du 16/01/1985 | renommé Rennes-Est ; Cesson-Sévigné détaché en 1991 | **3545** | oui (renommage, unité existante) | Canton de Rennes-6 ; Canton de Rennes-Est |
| Rennes-VII | 1973-1982 | 73-723 ; 82-80 du 25/01/1982 | divisé en VII-1 et VII-2 | **3546** (VII-1 garde Chantepie et Vern, 31,8 km²) | oui (probable) | Canton de Rennes-Sud-Est ; Canton de Rennes-le-Blosne |
| Rennes-VII-1 | 1982-1985 | 82-80 ; décret du 16/01/1985 | renommé Rennes-Sud-Est | **3546** | oui (renommage, unité existante) | Canton de Rennes-Sud-Est |
| La Rochelle-VIII | 1985-1999 | 85-128 du 29/01/1985 (WP : sans lien) | nommé « 8e canton » | **1749** (Dompierre, Périgny) | oui (déjà en base) | Canton de la Rochelle-8 |
| La Rochelle-I à VI (le vrai trou de Dompierre et Périgny) | 1973-1985 | « 73-665 » selon WP, 73-655 selon la base ; 82-26 du 15/01/1982 | redécoupés en 1982, puis en 1985 | 1723/1724/1741/1742/1744/1745 (convention de `117`) | WP ne dit rien | Liste des cantons de la Charente-Maritime |
| Laval-Sud-Est | 1973-1982 | 73-666 du 13/07/1973 ; 82-34 du 15/01/1982 (WP→Légifrance) | divisé en Laval-Est (avec Entrammes) et Laval-Saint-Nicolas (ville seule) | **5328** Laval-Est | oui | Canton de Laval-Est ; Canton de Laval-Saint-Nicolas ; Liste des cantons de la Mayenne |
| Laval-Est (de 1982) | 1982-2015 | 82-34 ; 84-1233 du 24/12/1984 | perd des communes au profit de Saint-Berthevin (1985) | **5328** (existe dès 1982) | oui (déjà en base) | Canton de Laval-Est ; Canton de Saint-Berthevin |
| Saint-Dizier-Est | 1973-1982 | 73-816 du 16/08/1973 ; 82-33 du 15/01/1982 (WP→Légifrance) | divisé en Nord-Est (Bettancourt, Chancenay) et Sud-Est (Chamouilley, Roches) | 5230 ou 5232 (15,0 contre 15,6 km² ruraux) | incertain | Canton de Saint-Dizier-Nord-Est ; …-Sud-Est ; Liste des cantons de la Haute-Marne |
| Limoges-XII-Panazol | 1973-2015 | 73-821 du 16/08/1973 (WP→Légifrance) | inchangé (Limoges-Panazol) | **8737** | oui (déjà en base) | Liste des cantons de la Haute-Vienne |
| Albi-Nord | 1973-1985 | 73-675 du 13/07/1973 ; 84-1238 du 24/12/1984 (WP→Légifrance) | divisé ; Nord-Ouest le prolonge | **8137** (nommée Albi-Nord 1973-1985 depuis `144`) | oui (déjà en base) | Canton d'Albi-Centre ; Canton d'Albi-Nord-Est ; Liste des cantons du Tarn |
| Vandœuvre-lès-Nancy | 1973-1998 | 73-768 du 02/08/1973 ; 82-82 du 25/01/1982 ; décret du 21/02/1997 (WP→Légifrance) | 1997 : coupé en Est et Ouest (deux moitiés de la commune) | aucune (5436 / 5444 sont des fractions) | non → unité nouvelle | Canton de Vandœuvre-lès-Nancy ; Liste des cantons de Meurthe-et-Moselle |
| Compiègne-Sud | 1973-1982 | 73-668 du 13/07/1973 ; 82-63 du 20/01/1982 (WP→Légifrance) | divisé en Sud-Est et Sud-Ouest | 6041 (selon WP, sans source) ou 6037 (80,6 contre 34,9 km² ruraux) | incertain | Canton de Compiègne-Sud-Ouest ; Liste des cantons de l'Oise |
| Dreux-Nord-Est | 1973-1982 | 73-719 du 23/07/1973 ; 82-27 du 15/01/1982 (WP→Légifrance) | → Dreux-Est (8 de ses 10 communes) | **2813** | oui | Canton de Dreux-Est (Dreux-Nord-Est y redirige) ; Liste des cantons d'Eure-et-Loir |
| Dreux-Sud-Ouest | 1973-1982 | idem | partagé entre Ouest (6 communes, 38,8 km²), Sud (5, 67,1 km²), Est (Luray) | **2828** Dreux-Sud | oui (probable) | Canton de Dreux-Ouest ; Canton de Dreux-Sud |
| Cergy | 1976-1985 | 76-78 du 22/01/1976 ; 85-153 du 31/01/1985 (WP→Légifrance) | avec Osny → Cergy-Nord, Cergy-Sud, l'Hautil | **9539** l'Hautil en surface (26,5 km² ruraux, contre 11,7 pour Cergy) ; 9529 si l'on suit la ville | incertain | Canton de Cergy-Nord ; Canton de l'Hautil ; Liste des cantons du Val-d'Oise |
| Villeneuve-d'Ascq | 1982-1992/1994 | 82-128 du 04/02/1982 ; 91-216 du 27/02/1991 (WP→Légifrance) | coupé en Nord (1992) et Sud (1994), deux moitiés de la commune | aucune (5976 / 5979 sont des fractions) | non → unité nouvelle | Canton de Villeneuve-d'Ascq ; …-Nord ; …-Sud |
| Montauban-III | 1973-1992 | 73-676 du 13/07/1973 ; 91-220 du 27/02/1991 (WP→Légifrance) | même canton, modifié en 1991 | **8227** (WP : carte « code 82 27 ») | oui (même canton) | Canton de Montauban-3 ; Liste des cantons de Tarn-et-Garonne |
| Montauban-IV | 1973-1992 | idem | même canton, élus continus de 1973 à 2015 | **8228** (WP : insee 82 28) | oui (même canton) | Canton de Montauban-4 |
| Ajaccio-I à III | 1973-1982 | 73-825 du 18/08/1973 (WP→Légifrance) | inchangés en 1982 | **2A01, 2A63, 2A64** (WP : n° « 1, 63-66 ») | oui (même canton) | Canton d'Ajaccio-1 à -3 ; Liste des cantons de la Corse de 1811 à 1975 |
| Ajaccio-IV et V | 1973-1982 | 73-825 ; 82-121 du 02/02/1982 | même canton, réduit : ses communes rurales passent à VII | **2A65, 2A66** (2A73 si la surface décide) | oui (même canton) ; incertain en surface | Canton d'Ajaccio-4 ; Canton d'Ajaccio-5 ; Canton d'Ajaccio-7 |

---

## Angers (Maine-et-Loire)

- Les pages numérotées « Canton d'Angers-1 » à « -7 » reprennent la composition du décret 73-727.
  « Angers-4 » : Andard, Brain-sur-l'Authion, Sarrigné et Trélazé. « Angers-5 » : la ville au sud
  de la Maine, jusqu'à la Baumette. Les unités de `144` sont donc les bonnes : IV = 4936
  (Trélazé), V = 4937 (Sud).
- Les pages nommées se contredisent. « Canton d'Angers-Trélazé » le donne pour
  « Angers V ». « Canton d'Angers-Sud » dit « Angers III », et « Canton d'Angers-Centre »
  « Angers IV ». Elles datent aussi ces cantons de 1982. Ce sont des erreurs.
- Angers-2 : « Son territoire est repris par le canton d'Angers-Est ». Angers-6 renvoie de même
  à l'Ouest, et Angers-7 au Nord.
- Pour la question ouverte de 1964-1973 (entrée 171) : « Angers-3 » dit que III
  « a repris la délimitation de l'ancien canton d'Angers-Est ». C'est la lecture de l'art. 2,
  qui irait vers 4903. La liste départementale dit l'inverse : « Angers-Est (Angers-2 en 1973) ».
- Sur 1964, la liste note que la limite n'est définie que « par référence à un plan annexé
  non publié ».
- **En base** : les sept unités ont leur nom de 1973-1985, et toutes les communes de `p137_reste`
  sont posées. Il reste un trou hors sujet : Trélazé de 1955 à 1973.

## Cholet (Maine-et-Loire)

- « Cholet-Ouest » : il est créé par le décret du 10 août 1961, qui scinde en deux le canton de
  Cholet. Sa composition : une part de la ville, La Séguinière et Saint-Christophe-du-Bois.
- « Cholet-1 » (1973) : La Séguinière, Saint-Léger-sous-Cholet et une part de la ville.
- L'unité existe : 4935, nommée Cholet-Ouest de 1961 à 1973. Mais le motif de `137` porte sur
  **Saint-Léger-sous-Cholet**, que Wikipédia ne met pas dans Cholet-Ouest en 1961. La base l'y
  met de 1968 à 1973. Selon Wikipédia, elle n'entre au 4935 qu'en 1973 (Cholet-I), et elle
  devait être avant à Beaupréau ; la page de Beaupréau ne le dit pas.

## Brest (Finistère)

- La liste départementale cite les décrets 73-720, 85-74 et 91-211, avec leurs liens Légifrance.
  En 1985, « Brest-I, -V, -VI et -VII » sont redécoupés en six cantons, dont Guipavas. En 1991,
  « Brest-IV, -VI, -VII et -VIII » deviennent cinq cantons.
- « Canton de Brest-1 » : en 1973, Plouzané, Guilers et une part de la ville ; en 1985, Plouzané
  seule et une part de la ville. En 1991, il est réparti entre Brest-Saint-Pierre et
  Brest-Plouzané. L'unité est 2903, déjà nommée Brest-I de 1973 à 1992, et Plouzané y est.
- « Canton de Guipavas » : il est créé « à partir du canton de Brest-VII » en 1985.
- « Canton de Brest-Kerichen » : « Ancien canton de Brest-VII, créé en 1985 ». La page est sans
  source, et c'est un canton tout urbain, alors que VII avait Bohars, Gouesnou et Guilers. La page
  Cavale-Blanche-Bohars-Guilers dit seulement « créé par un décret de 1985 ».
- Les pages « Canton de Brest-6 », « -7 » et « -8 » n'existent pas.
- **Règle (a), en surface et selon la base** : pour 1973-1985, Guipavas et Le Relecq (49,9 km²)
  pèsent plus que Bohars et Gouesnou. Pour 1985-1992, Bohars et Guilers (2944, 26,5 km²) pèsent
  plus que Gouesnou (2946, 12,3 km²). Ces deux passes donnent deux unités différentes, et le
  numéro VII court de 1973 à 1992 : une unité Brest-VII unique est plus simple.

## Rennes (Ille-et-Vilaine)

- La liste départementale cite les décrets 73-723, 82-80, le décret du 16 janvier 1985 et 91-214,
  avec leurs liens Légifrance. Elle donne la table des noms de 1985 : « Rennes-IV = Rennes-Nord »,
  « Rennes-VI = Rennes-Est », « Rennes-VII-1 = Rennes-Sud-Est ».
- « Canton de Rennes-4 » : Montgermont, La Chapelle-des-Fougeretz, Saint-Grégoire, Betton et une
  part de la ville. Le canton est « supprimé par le décret du 16 janvier 1985 le renommant ».
- « Canton de Rennes-6 » : Thorigné, Cesson-Sévigné, Acigné et une part de la ville.
- « Canton de Rennes-Sud-Est » : il est « recréé » en 1982 en scindant Rennes-VII, et d'abord
  dénommé « Rennes-VII-1 ». Il regroupe Chantepie, Vern-sur-Seiche et une part de Rennes. Le
  Blosne (VII-2) n'a que la ville.
- **En base** : les trois unités existent déjà, sous d'autres noms : 3532 (Rennes-Nord), 3545
  (Rennes-Est) et 3546 (Rennes-Sud-Est). Mais 3545 et 3546 n'ont d'appartenances qu'à partir de
  1992, et aucune n'a de nom avant 1999.
- Communes mal posées de 1973 à 1992 : Saint-Grégoire est en 3552 (Betton, canton créé en 1991)
  au lieu de 3532. Acigné, Chantepie et Vern n'ont rien.
- Rien n'est à créer : il faut poser des noms et des appartenances.

## La Rochelle (Charente-Maritime)

- « Canton de la Rochelle-8 » : créé en 1985, avec Dompierre-sur-Mer et Périgny. L'unité 1749
  existe, et « La Rochelle-VI II » est une erreur de lecture pour VIII.
- Le vrai trou de ces deux communes est de 1973 à 1985. Pour 1973 et 1982, Wikipédia dit seulement
  que les cantons sont « redécoupés ». Elle ne donne aucune composition, et ses références n'ont
  pas de lien.
- Wikipédia cite le décret de 1973 sous le numéro 73-665, la base sous le numéro 73-655 : à
  vérifier au JO.

## Laval (Mayenne)

- La liste départementale cite 73-666, 82-34 et 84-1233, avec leurs liens Légifrance. Pour 1982,
  elle dit que Laval-Sud-Est est scindé en Laval-Saint-Nicolas et Laval-Est.
- « Canton de Laval-Est » : il est créé « à partir de l'ancien canton de Laval-Sud-Est ». La page
  range les élus de Laval-Sud-Est (1973-1982) sous Laval-Est. Elle compose Laval-Est d'Entrammes et
  d'une part de la ville.
- « Canton de Laval-Saint-Nicolas » : il n'a qu'une fraction de Laval.
- **Règle (a)** : 5328 (Laval-Est) reçoit les communes rurales, donc la plus grande part du
  territoire. Cela tranche Laval-Sud-Est et le trou d'Entrammes de 1973 à 1982.
- « Laval-Est » est un nom ambigu : il a été porté par 5317 jusqu'en 1973, puis par 5328 à
  partir de 1982. Pour L'Huisserie, Wikipédia ne dit pas dans quel canton elle était de 1973 à
  1985. « Canton de Saint-Berthevin » dit seulement que celui-ci est formé en 1984 sur Laval-Est,
  Laval-Nord-Ouest et Laval-Sud-Ouest.

## Saint-Dizier (Haute-Marne)

- La liste départementale cite 73-816 et 82-33, avec leurs liens Légifrance. En 1982,
  Saint-Dizier-Est est « scindé en deux nouveaux cantons ».
- Les pages Nord-Est et Sud-Est disent : « en dédoublant le canton de Saint-Dizier-Est ». La page
  « Canton de Saint-Dizier-Est » n'existe pas.
- Les parts rurales sont presque égales : Bettancourt et Chancenay font 15,0 km², Chamouilley et
  Roches 15,6 km². C'est la part de la ville qui tranche, et Wikipédia ne la donne pas.
- En base, de 1973 à 1982, Bettancourt, Chancenay et Roches sont au 5225 (Centre), et Chamouilley
  n'a rien.

## Limoges (Haute-Vienne)

- Le décret 73-821 crée « Limoges-XII-Panazol ». L'unité est 8737, et Feytiat y est posée dès
  1973. Le reste de `p137_reste`, Feytiat de 1955 à 1973, est antérieur à 1973.

## Albi (Tarn)

- « Canton d'Albi-Centre » écrit `[[Canton d'Albi-Nord-Ouest|Albi-Nord]]` : pour Wikipédia,
  Albi-Nord se prolonge dans Albi-Nord-Ouest, comme 8137 le fait en base.
- « Canton d'Albi-Nord-Est » : il est créé en 1984 par division d'Albi-Nord, avec Arthès,
  Le Garric et Lescure. Cagnac est en 8137 de 1973 à 1998 : le cas est réglé.

## Vandœuvre-lès-Nancy (Meurthe-et-Moselle)

- « Canton de Vandœuvre-lès-Nancy » : créé par le décret 73-768 du 2 août 1973, modifié en 1982
  par la création de Laxou, disparu en 1997.
- Sa composition de 1973 à 1982 : Vandœuvre-lès-Nancy et **Villers-lès-Nancy**. La base met
  Villers au 5420 (Nancy-Nord) sur cette période. De 1982 à 1997, la commune est seule.
- En 1997, la commune est coupée en Est et Ouest, deux fractions : la règle (a) ne désigne
  aucune unité.

## Compiègne (Oise)

- La liste départementale cite 73-668 et 82-63, avec leurs liens Légifrance. Compiègne-Sud n'a
  pas de page.
- « Canton de Compiègne-Sud-Ouest » : « Ancien canton de Compiègne-Sud (de 1973 à 1982) », sans
  référence. Les compositions de 1982 sont : Sud-Ouest = Armancourt, Jaux, Jonquières, Le Meux,
  Venette ; Sud-Est = Lacroix-Saint-Ouen, Saint-Jean-aux-Bois, Saint-Sauveur, Vieux-Moulin.
- Wikipédia ne dit pas lesquelles de ces communes étaient à Compiègne-Sud en 1973. En surface,
  c'est le Sud-Est qui l'emporte.

## Dreux (Eure-et-Loir)

- La liste départementale cite 73-719 et 82-27, avec leurs liens Légifrance. Les pages
  « Dreux-Nord-Est » et « Dreux-Sud-Ouest » redirigent toutes deux vers « Canton de Dreux-Est ».
  Celle-ci donne le conseiller de chaque canton de 1973 à 1982, et titre « De 1973 à 2015 :
  canton de Dreux-Est ».
- En 1982, Dreux-Est reçoit 8 des 10 communes de Nord-Est. Montreuil et Vert-en-Drouais passent à
  l'Ouest. Les communes de Sud-Ouest vont surtout au Sud (Aunay, Garnay, Marville, Tréon,
  Vernouillet).

## Cergy (Val-d'Oise)

- « Canton de Cergy-Nord » : les cantons de Cergy et d'Osny ont été créés en 1976 en divisant
  Pontoise, et « ont disparu en 1985 ».
- « Canton de l'Hautil » : il est créé en 1985 lors de la division des cantons d'Osny et de Cergy.
  Il prend Boisemont, Courdimanche, Menucourt, Neuville, Vauréal et Jouy-le-Moutier, soit six des
  sept communes du canton de Cergy de 1976.
- En surface, la règle (a) désigne donc 9539, et non 9529 comme le supposait `144`. Le canton
  d'Osny (1976-1985) n'a pas d'unité non plus.

## Villeneuve-d'Ascq (Nord)

- « Canton de Villeneuve-d'Ascq » : créé le 4 février 1982 (décret 82-128), avec la seule
  commune de Villeneuve-d'Ascq. Il est « séparé en 1994 » en Nord et Sud.
- Mais la page du Nord dit « créé en 1992 », et range les élus de 1982-1992 sous le Nord. La page
  du Sud dit « créé en 1994 », et son élu de 1994 était celui de l'ancien canton depuis 1989.
- Le décret est le 91-216, celui de Seclin, que `144` fait jouer en 1992. La date du 1994-03-20
  en base est à revoir.

## Montauban (Tarn-et-Garonne)

- La liste départementale cite 73-676 et 91-220, avec leurs liens Légifrance.
- « Canton de Montauban-3 » : créé en 1973, modifié en 1991. Il donne une composition pour 1973-1991
  (une part de la ville), et sa carte de 1991 a pour titre « code 82 27 ».
- « Canton de Montauban-4 » : insee « 82 28 », et des élus continus de 1973 à 2015.
- Wikipédia confirme donc 8227 et 8228 dès 1973.

## Ajaccio (Corse-du-Sud)

- « Liste des cantons de la Corse de 1811 à 1975 » cite 73-825 (lien Légifrance). Elle donne
  Ajaccio-I à V et leurs numéros INSEE : « 1,63-66 ».
- Les pages Ajaccio-1 à 5 vont de 1973 à 2015 : ce sont les mêmes cantons, et IV et V sont
  « réduits » en 1982.
- En 1982, Alata et Villanova (IV), puis Appietto, Afa et Bastelicaccia (V) passent à Ajaccio-VII
  (2A73).
- Il n'y a rien à créer : 2A01, 2A63 à 2A66 dès 1973 (20xx jusqu'en 1976).
- En base, Afa, Alata, Appietto et Bastelicaccia sont au 2001 (Ajaccio) de 1973 à 1982, et
  Villanova au 2006 puis au 2A06. Pour Wikipédia, Alata et Villanova sont à IV, les trois autres
  à V.

---

## Ce que Wikipédia ne dit pas

- Les compositions de La Rochelle en 1973 et 1982.
- Celles de Rennes-VII (1973), Brest-VII (1973 et 1985) et Laval-Sud-Est (1973).
- Celle de Compiègne-Sud (1973).
- Les surfaces : partout, la part de chaque successeur dans la ville.
- Les pages absentes : Brest-6, -7 et -8, Laval-Sud-Est, Saint-Dizier-Est, Compiègne-Sud, Cergy,
  Osny, Albi-Nord, Limoges-12 et Rennes-7.
- Plusieurs affirmations n'ont pas de source : Kerichen, Compiègne-Sud-Ouest, les pages nommées
  d'Angers.
