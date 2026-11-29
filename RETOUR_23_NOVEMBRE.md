# Pour ton retour le 23 novembre

*Écrit le 16 novembre 2026. Tu as demandé : « avance sur le document reste à
faire ». Ce fichier dit ce qui a été fait, ce qui est écrit en base, et ce qui
t'attend, dans l'ordre où je le lirais. Le détail est dans `JOURNAL.md` (entrée
du 16 novembre) et dans le nouveau `RESTE_A_FAIRE.md`. Une fois lu, ce fichier
peut être supprimé : il n'a pas vocation à rester dans le dépôt.*

---

## 1. En bref

- **`RESTE_A_FAIRE.md` est réécrit.** Je l'ai fait confronter, section par
  section, au journal, à `git log` et à la base (quatre lectures en parallèle,
  en SELECT seulement). Environ un tiers des lignes était fait, périmé ou faux
  depuis le 23 octobre. Chaque ligne dit maintenant qui la débloque : **seul**,
  **Adrien**, ou **téléchargement**. L'ancienne version :
  `git show 6a259f4:RESTE_A_FAIRE.md`.
- **L'outre-mer et le Pacifique avaient disparu de la carte web** depuis
  l'export complet du 28 octobre, qui avait vidé `dep/` en entier. Je les ai
  réexportés, et j'ai corrigé `cartes/export_web.py` pour qu'un export complet
  ne touche plus qu'à la métropole.
- **`sql/145_correctifs_reste_a_faire.sql` est écrit, appliqué et ajouté à la
  chaîne** : six correctifs sourcés, 125 lignes en trace, réversibles
  (section 2).
- **Les 14 actes de 1986-1988 dont le JO était sur le disque sont lus.** Aucun
  ne fait changer de canton une commune entière : ce sont des échanges ou des
  cessions de parcelles. Je ne les ai pas versés dans le registre : c'est toi
  qui décides (section 4, point 3).
- **Les 318 atomes absents de la partition à 1870 ne sont plus que 61, et
  aucun ne laisse de trou.** Leurs 835 km² sont entièrement repris par leurs
  voisins. C'est un défaut de légende, pas de carte (`RESTE_A_FAIRE.md` § 0,
  point 2, et § 9).
- **Rien n'est commité** (section 6).

---

## 2. Ce que `145` a écrit en base — à relire

Sous `-v appliquer=1`, le fichier commence par défaire son passage précédent
(à partir de `p145_trace`), puis rejoue : relancé, il est idempotent. Pour le
défaire sans le rejouer, il suffit de jouer les quatre requêtes du bloc
`\if :{?appliquer}` en tête du fichier : trois retours arrière et un `TRUNCATE`.
Chaque cas cite sa source en tête du fichier.

| cas | quoi | source | ce qui pourrait te faire tiquer |
|---|---|---|---|
| A | Montagnat et Saint-Just à Péronnas, Saint-Denis-lès-Bourg à Viriat, dès le 1985-03-10 (la base les laissait à Bourg jusqu'en 1999) | décret 84-1222 ; la base y met déjà les autres communes du décret | — |
| B | Han-devant-Pierrepont : Spincourt de 1973 au 1er janvier 1997, puis Longuyon ; circonscription meusienne jusqu'en 1997 (elle était en Meurthe-et-Moselle dès 1986) | décret 96-709 | la circonscription entre janvier et mai 1997 : aucun texte, j'ai suivi le département |
| C | 29 communes des trous de `137` dont le nom de canton était mal lu (Bernay-Est, Lisieux-II, Hénin-Liétard, Bruay-en-Artois, Champs-sur-Marne, Villars) ; et leurs circonscriptions | les actes que `137` avait lus ; appariement fait à la main | Bruay et Hénin naissent en 1964 (décret 62-5) au lieu de 1968 : j'ai vérifié que **toutes** leurs communes étaient vides de 1955 à 1968. Le canton de Houdain n'a aucune circonscription de 1958 à 1986 : ses dix communes n'ont reçu que 1955-1958 |
| D | Argenteuil, Sarcelles, Corbeil : leur circonscription de 1958 prolongée de 1964 à 1968 | les décrets de 1964 redécoupent les cantons, pas les circonscriptions | Argenteuil et Sarcelles sont posées sur l'atome **entier**, qui n'a pas de canton en 1964-1968. Versailles n'est pas touchée (trois circonscriptions) |
| E | Banlieue de Caen, 1973-1998 : dix communes rurales dans leurs cantons ; **Carpiquet corrigée** (la base la mettait à Caen-II dès 1973, le décret à Caen-I jusqu'en 1982) | décrets 73-763 et **82-132** — ce dernier dormait dans `sources/JORF/JORF_19820206_31.pdf` depuis le 7 octobre, avec sa couche texte | les unités sont lues par le rang (I = 1408 … X = 1446). Le rang se vérifie sur les dix communes : chacune porte en 1998 l'unité que 82-132 lui donne |
| F | Orgerus à Houdan dès le 1970-12-17 (la base l'y mettait en 1994) | table analytique du JO de 1970, p. 11591 | la date : la règle C de `110` (le lendemain de la publication), avec un JO daté par la page |

Départements touchés, donc réexportés : 01, 14, 27, 42, 54, 55, 62, 77, 78,
91, 95 (section 5).

---

## 3. Le code modifié

- **`cartes/export_web.py`** : un export complet n'efface plus que les dossiers
  à deux caractères, et ne supprime plus l'index racine. La fusion de l'index se
  fait aussi en export complet : l'outre-mer resté sur le disque reste dans le
  sélecteur. Je l'ai éprouvé sur un faux dossier. **Le banc
  (`cartes/banc_export_web.py`) échoue sur un point, au § 8 (« et de la trame
  GEOFLA 2015 »). L'échec existait déjà avant ma modification** : je l'ai
  vérifié avec `git stash`. Je ne l'ai pas instruit.
- **`sql/diag/diag_partition.sql`** : il ne fait plus un appel national à
  `carte_partition_atome`, qui échouait depuis le 23 octobre. Il appelle la
  fonction département par département (`\gexec`). La passe complète à 1870
  tourne sans erreur, en 2 h 20 environ pour 89 départements
  (`build/diag/sol_des_absents_2026-11-16.log`). Sa section 9 (la couture)
  liste maintenant 7 872 paires qui ne font que se toucher : la plus grosse fait
  moins de 50 m². Un seuil d'aire dans la requête la rendrait lisible ; je ne
  l'ai pas ajouté.
- **`sql/diag/45_controle_hac.sql`** : Houat et Hœdic étaient cherchés sous leur
  identifiant d'atome. Ils le sont désormais sous 56085 et 56086.
- **`sql/rejouer_apres_rebuild.sh`** : l'étape `145` est ajoutée après `144`. Le
  message de `32` (Marseille) ne dit plus qu'il manque 1 176 km² : Marseille est
  découpée par `98`.
- Doc :
  - `ETAT.md` § 5 est réécrit : ses quatre points étaient levés ;
  - `cog1954/note_1954.md` reçoit un encadré de correction ;
  - `circo/note_seine.md` dit que `seine_second_empire.csv` est un doublon ;
  - `cartes/a_inscrire_en_base.md` mentionne la banlieue de Caen sous
    Hérouville.

---

## 4. Ce qui t'attend — les décisions, dans l'ordre

> **Réponses du 16 novembre au soir** (« 3 oui 4 retire les doublons 5 oui 6 ?
> 7 on suit mes consignes 8 non 9 oui 10 supprime », puis « pour les premiers
> regarde d'abord ce que tu peux trouver sur wikipédia ») :
> - **1, Toulon** : Wikipédia (« Troisième » et « Quatrième circonscription du
>   Var », JO des 14-15 octobre 1958) confirme Toulon-I en 4ᵉ, Toulon-II à IV en
>   3ᵉ. Posé par `sql/146` (cas A), alias dans `composition_1958.py`.
> - **2, cantons urbains sans unité** : Wikipédia lue (15 listes, 92 pages de
>   cantons), tableau dans `docs/cantons_sans_unite_wikipedia.md`. Dix cas ont
>   déjà une unité en base, sept se rangent sous une unité existante, deux
>   demandent une unité neuve (Vandœuvre, Villeneuve-d'Ascq), quatre restent
>   incertains. **Rien n'est inscrit : la décision reste à toi.**
> - **3** : les 14 actes sont versés dans `cantons/acte_sans_effet.csv` et
>   chargés en base.
> - **4** : doublons retirés par `sql/146` (cas B, 24 appartenances).
> - **5** : banc de `84` clos. **7** : `LISEZMOI.md` corrigé selon tes
>   consignes du 21 août et du 25 octobre. **8** : séparateur de 1954
>   abandonné. **10** : `circo/seine_second_empire.csv` supprimé (`git rm`).
> - **6** : expliqué dans le compte rendu de la session ; une phrase de toi
>   suffit.
> - **9** (« fait tout les tests et toutes les actions nécessaires », 17 novembre) :
>   **fait.** `84` § 4 ter : une fille pas encore née chez ANR n'est plus
>   dessinée, son sol reste à sa mère et suit son canton ; la reprise ne sert
>   plus que les communes rétablies. `membership` intacte ; l'ancienne règle
>   revient par `SET histgis.sol_avant_naissance = 'fille'`. Mesuré à 1870 sur
>   les 74 départements (`sql/diag/diag_rendu_mere.sql`) : 378 filles,
>   4 832,7 km² rendus, emprise identique, recouvrement nul ; 32,7 km² changent
>   de canton (8 filles nées de mères de cantons différents, liste dans
>   `ETAT.md` § 2.1 bis), et 272,4 km² que `11` laissait sans canton
>   (Saint-Martin-de-Crau, Port-Saint-Louis) rejoignent Arles. L'export sait ne
>   pas retomber sur le repli GEOFLA d'une fille rendue (banc § 7 bis). Les 74
>   départements sont réexportés (`build/export_rendu_mere_2026-11-17.log`) :
>   rc 0, 6 648 Mo, 16 h 27 de mur ; l'index garde ses 97 départements en
>   partition, et Aboën est blanche de 1815 à 1871, dessinée dès 1872.
>   Contrôle national à 1870 (`build/diag_partition_1870_2026-11-18.log`) :
>   379 filles rendues, 58 autres absents du résultat (61 le 16 novembre),
>   aucune fille rendue dans la liste du § 8, couture sous 50 m² par paire.

1. **Toulon-Est et Toulon-Ouest en 1958.** Une réponse de cinq minutes. Ces
   deux unités deviennent « Toulon 1er » et « 2e canton » en 1999. Cela donne :
   - Est = Toulon-1, rangé dans la 4ᵉ circonscription ;
   - Ouest = Toulon-2, rangé dans la 3ᵉ.

   Si tu confirmes, je pose l'alias dans `circo/composition_1958.py` et je
   rejoue `113`.
2. **Les cantons urbains de 1973-1985 qui n'ont pas d'unité.** La liste :
   Angers-II à VIII, Brest-I et VII, Rennes-IV, VI et VII-1, La Rochelle-VIII,
   Laval-Est et Laval-Sud-Est, Saint-Dizier-Est, Limoges-XII, Cholet-Ouest et
   Albi-Nord. S'y ajoutent les unités à créer du lot `144` : Vandœuvre,
   Compiègne-Sud, Dreux, Cergy, Villeneuve-d'Ascq 1982, Montauban III/IV et
   Ajaccio 1973.

   Ta règle du 13 octobre résout une partie de ces cas : le canton disparu est
   porté par l'unité du régime suivant qui hérite de la plus grande part de son
   territoire. Pour le reste, il faut créer des unités, comme pour `117`.
   Faut-il l'appliquer partout ?
3. **Verser `cantons/acte_sans_effet_1986_1988_a_verser.csv` dans
   `cantons/acte_sans_effet.csv` ?** Les 14 fondements sont rédigés dans le
   style du fichier. J'ai vérifié deux citations sur le JO. Les verser retire
   14 actes bloquants à `95`, `120` et `137` : le prochain rebuild posera
   peut-être un peu plus.
4. **Les atomes doublons 13413 (57225) et 20324 (2B341).** Chacun est rattaché
   en double avec l'atome que retient ANR, dans la même unité, de 1870 à 2013,
   aux deux niveaux : la commune compte deux fois. Faut-il retirer le doublon ?
5. **Le banc de `84`** : faut-il le clore ? Il lit l'export, qui est sa propre
   sortie.
6. **Le sort de la double trame** (`atom_geom` / ANR). Une phrase suffit pour
   acter ce qui est déjà fait : la carte lit la partition, `atom_geom` est
   gardée.
7. **ALPAGE-Vasserot.** `54` l'utilise (ton accord du 21 août), mais
   `LISEZMOI.md` l. 138-141 l'exclut encore. Lequel corriger ?
8. **Le séparateur de 1954.** Il donnerait un jalon attesté, pour un gain de
   couverture désormais faible (environ 100 atomes). Mais son rejeu touche
   maintenant `96`, `97`, `113`, `120`, `137`, `110` et `111`. Faut-il le faire ?
9. **Rendre le sol à la mère jusqu'à la naissance de la fille** (367 atomes,
   4 572 km²). Il faut choisir entre identité et attribution : aujourd'hui,
   `84` donne le sol à la fille.
10. **`circo/seine_second_empire.csv`** : faut-il l'archiver ? C'est un doublon.

11. **Le Jura et la Haute-Saône, 1958-1986** (ajouté le 17 novembre).
    Wikipédia donne leurs deux circonscriptions chacun, d'après le JO des
    14-15 octobre 1958 ; les 60 cantons de la base au 1958-12-01 s'y rangent
    tous, une fois. `sql/147` est prêt à blanc et essayé dans une
    transaction annulée : 1 176 appartenances, plus aucun atome sans
    circonscription en 1960 ni en 1980. Il crée quatre unités : faut-il
    l'appliquer ? Note : `docs/circo_1958_jura_haute_saone.md`.

### Les points de `144` que je t'avais signalés, toujours à relire

- **Issoudun 1815-1985** : les images Rondonneau ne sont pas collationnées sur
  Gallica.
- **Montluçon 1858-1863** : Commentry, Hyds, Malicorne et Colombier sont
  laissées à Montluçon.
- **Saint-Herblain 1973** : le code 4452 est déduit, pas lu.
- **Seclin** : coupée en 1992, et non en 1994.
- Les gestes « en sus », c'est-à-dire les communes rurales et les noms tirés du
  décret.
- Les circonscriptions des fractions posées ne sont pas traitées.

### Les sources que toi seul peux me donner

- **Photos** :
  - planches de l'atlas pour le Jura et la Haute-Saône (1958-1986), et pour la
    Mayenne (1852-1870) ;
  - Versailles, Gaudillère p. 618 ;
  - planches de 1815 et de 1831 pour les onze annexées de la Seine, Bercy
    surtout ;
  - arbitrages sur les planches parisiennes : Grandes-Carrières, Javel,
    Grenelle, Plaine-Monceau / Épinettes, numéros du 7ᵉ et du 11ᵉ.
- **Téléchargements** :
  - douze numéros du JO : 1960-08-22, 1982-02-05, 1984-12-22, 1988-03-04,
    04-30, 05-06, 08-25, 09-30, 12-20, 1989-08-10, 10-07, 10-24. Parmi eux,
    88-514 et 88-891 (Alpes-de-Haute-Provence), dont la table de 1988 dit que
    88-514 **rapporte** 86-251 ;
  - le décret 68-168 (Rillieux) ;
  - le JO du 14 octobre 1958 (ordonnance 58-945) ;
  - les fascicules du recensement de 1962 (arks à énumérer derrière la
    vérification anti-robot de Gallica).
- **Envois** :
  - le brouillon de signalement à l'équipe ANR,
    [docs/brouillon_signalement_anr.md](docs/brouillon_signalement_anr.md) :
    destinataire à compléter, et deux points à préciser avant l'envoi ;
  - le rapport à Victor Gay, à mettre à jour d'abord ;
  - la licence Cassini auprès du CRH, devenue plus urgente : le dépôt sur
    Commons tourne et `index.html` ne crédite pas Cassini ;
  - la relance du CRH-EHESS et de l'INSEE.

---

## 5. La machine

- **PostgreSQL a un backend bloqué depuis le 15 novembre** (pid 2719214, en
  `BgWorkerShutdown`). Il ne cède ni à `pg_cancel_backend` ni à
  `pg_terminate_backend`. Il faut redémarrer le serveur, ce que je ne fais pas :
  ```bash
  sudo systemctl restart postgresql
  ```
  En attendant, les exports tournent avec le parallélisme de requête coupé
  (`PGOPTIONS='-c max_parallel_workers_per_gather=0'`) : c'est ce qui avait
  bloqué l'export de la Gironde.
- **Exports du 16 novembre** :
  - outre-mer et Pacifique : faits (`build/export_om_2026-11-16.log`) ;
  - 08, 40, 46, 48, 65, 79, 85, 89 (lignes de coupe plus récentes que leur
    carte) : faits, rc 0, 637,7 Mo, 86 min de mur
    (`build/export_8deps_2026-11-16.log`). L'index racine a gardé ses 104
    départements : la correction de `nettoie()` tient sur un export partiel ;
  - 01, 14, 27, 42, 54, 55, 62, 77, 78, 91, 95 (touchés par `145`) : faits,
    rc 0, 913,5 Mo, 2 h 39 de mur (`build/export_145_2026-11-16.log`). L'index
    a toujours 104 départements ;
  - 20, 2B, 57, 83 (touchés par `146`) : faits le 17 novembre, rc 0,
    266,4 Mo, 1 h 22 de mur (`build/export_146_2026-11-16.log`) ;
  - 27 (Évreux prolongée à 1815) : fait, rc 0, 77,1 Mo, 26 min
    (`build/export_27_2026-11-16.log`).

  La carte web est donc à jour de `144`, `145` et `146` partout où ils ont écrit.
- Après le redémarrage, à faire un jour : regarder l'outre-mer dans la page
  (`python3 cartes/web/servir.py`). Il faut vérifier la coïncidence des
  contours, le cadrage des archipels et Mayotte sans couleur. Je ne l'ai pas
  fait.

---

## 6. Ce qui n'est pas commité

Le commit `e1e54c1` (lot `144`, Charleville, Lourdes) est le dernier. Depuis :

```
 M ETAT.md
 M JOURNAL.md
 M RESTE_A_FAIRE.md
 M cartes/a_inscrire_en_base.md
 M cartes/export_web.py
 M circo/note_seine.md
 M cog1954/note_1954.md
 M sql/diag/45_controle_hac.sql
 M sql/diag/diag_partition.sql
 M sql/diag/diag_passages.sql
 M sql/rejouer_apres_rebuild.sh
?? cantons/acte_sans_effet_1986_1988_a_verser.csv
?? docs/brouillon_signalement_anr.md
?? sql/145_correctifs_reste_a_faire.sql
?? RETOUR_23_NOVEMBRE.md      (ce fichier — à ne pas commiter)
```

Message proposé : « 145 : six correctifs sourcés (Bourg 1985, Han-devant-
Pierrepont, trous de 137, Seine-et-Oise 1964, banlieue de Caen, Orgerus) ;
RESTE_A_FAIRE réécrit ; export complet sans effacer l'outre-mer ;
diag_partition par département, 61 absents à 1870 au lieu de 318 ».
