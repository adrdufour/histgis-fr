# RESTE_A_FAIRE.md — tâches soldées, retirées le 16 décembre 2026

Lignes de tableau barrées dans `RESTE_A_FAIRE.md`, reproduites telles quelles
(lignes brutes, sans leurs en-têtes : les tableaux d'origine n'avaient pas tous les mêmes colonnes). Le récit de chacune est dans le journal à sa date.

| 2 | ~~**Recompter les 318 atomes absents de la partition à 1870, et dire à qui leur sol est allé**~~ | **Fait le 16 novembre** (`build/diag/sol_des_absents_2026-11-16.log`) : ils ne sont plus que **61** (52 fractions, 9 non-fractions, dont 6 communes corses) sur 38 446 vivants. **Aucun n'a laissé un trou** : 834,97 km² à eux, 835,09 km² repris par leurs voisins, aucun repris à moins de 95 %. C'est un défaut de légende, pas un trou de carte. Détail au § 9 | — |

| 3 | ~~**`diag_partition.sql` ne passe plus en un appel national**~~ | **Fait le 16 novembre** : la boucle par département (`\gexec`, un appel `carte_partition_atome(date, dep)` par département) est dans le fichier ; passe complète à 1870 sans erreur, 89 départements en 2 h 20. La couture du § 9 liste désormais 7 872 paires de départements qui se touchent, mais la plus grosse pèse moins de 50 m² (`0.0000` km² à quatre décimales) : ce sont des contacts de bord, pas du sol donné deux fois. 3 paires `reprise / reprise`, toutes nulles. La requête gagnerait un seuil d'aire | — |

| 4 | ~~**Var : Toulon-Est et Toulon-Ouest dans les circonscriptions de 1958**~~ | **Fait le 16 novembre** (décision d'Adrien, confirmée par Wikipédia : « Troisième » et « Quatrième circonscription du Var », JO des 14-15 octobre 1958). `sql/146` pose #8327 en 83-04@1958 et #8328 en 83-03@1958 de 1958 à 1986 ; alias dans `circo/composition_1958.py`, Var posable dans `composition_1958_etat.csv` (seules les lignes 83 ont été reportées : la composition régénérée en entier ferait perdre quatre départements, voir le point 6). Le trou de canton 1964-1986 des deux fractions reste | — |

| 5 | ~~**Rendre au banc de `84` une entrée qui ne soit pas sa propre sortie, ou le déclarer clos**~~ | **Clos par Adrien le 16 novembre.** `banc_84.py` lit l'export, qui est sa propre sortie ; les règles de `84` se mesurent en SQL (`86`, `diag_partition.sql`) | — |

| 6 | ~~**`circo/composition_1958_*.csv` a dérivé de la base**~~ | **Réglé le 7 décembre** dans `composition_1958.py` : alias Bastia (Terranova et Terravecchia, toutes deux en 2e) et Montereau ; `HORS_LECTURE` pour les cantons de Strasbourg, que l'atlas ne transcrit pas et que `149`/`151` rangent ; Essonnes (78221) retirée de Corbeil (plus de canton après 1951). Régénérés, aucun département ne passe plus de « posable » à « non ». Les CSV du dépôt sont **gardés** : régénérés, ils ajouteraient 32 cantons à `113`, concordants avec la base sauf Metz-Campagne (11 atomes en 57-02, répartition par rive de `155`, question ouverte) et des départements non posables (Isère 1973, Lille, Villeurbanne). Les adopter demande un rebuild d'essai. En chemin : Montceau-les-Mines était en 5e par une lecture fausse de `158`, corrigé en 4e par `172` | — |

| ~~**Réexporter toute la France métropolitaine après la succession de `84` (6 décembre)**~~ | **Fait le 7 décembre** : 89 départements (`build/export_national_2026-12-07.log`, code 0, 2 h 50 de mur), puis 38, 54, 59, 63, 79, 84, 91, 78 après `98`, `173`, `174` (journal du 7 décembre). Ancien état : | le sol des communes réunies avant 1870 change de main dans les cartes 1815-1869 de presque tous les départements (9 129 km² en 1815, 1 015 en 1850 ; journal du 6 décembre). L'Aveyron est réexporté, puis 06, 38, 54, 59, 63, 79, 84 le 7 décembre ; les autres attendent (et `171`-`172` touchent 01, 33, 62, 69, 71, 82) : `bash cartes/export_partition.sh --refaire --jobs 6` (la nuit, reprenable) | seul, quelques heures de machine |

| ~~**Le banc de l'export échoue sur un point**~~ | **Réparé le 7 décembre** : l'export lit la trame d'outre-mer par `SQL_OM_TRAME`, que le faux curseur ne connaissait pas ; branche ajoutée au banc, qui passe en entier | — |

| ~~Réexporter les départements que `145` a touchés : 01, 14, 27, 42, 54, 55, 62, 77, 78, 91, 95~~ | **Fait le 16 novembre**, rc 0, 913,5 Mo. Le Var (83), la Moselle (57) et la Corse (2B, 20) réexportés pour `146` le 17 novembre (rc 0, 266,4 Mo, 1 h 22 de mur) ; l'Eure (27) réexportée pour Évreux | seul, ~1 h de machine |

| ~~**Ajaccio et Bastia sans canton de 1973 à 1982**~~ | **Fait le 9 décembre** par `179` (accord d'Adrien) : Ajaccio-I à V, Bastia-I à V, communes rurales ; lignes et ancres déjà écrites | — |

| ~~**Les 14 actes « modification de limites » de 1986-1988 dont le JO est sur le disque**~~ | **Versés le 16 novembre** dans `cantons/acte_sans_effet.csv` (46 actes), sur décision d'Adrien, et chargés dans la table `acte_sans_effet` de la base. Ils ne bloquent plus `95`, `120` et `137` au prochain rebuild | — |

| ~~**Les JO qui manquent**~~ | **Lus le 29 novembre** (11 des 12 numéros, 19 des 20 actes ; voir le JOURNAL). 15 échanges de parcelles versés dans `acte_sans_effet` (61 actes) ; 88-514 retire 86-251 et 88-891 refait la même suppression : la borne du 1988-09-25 de `134` tient ; 88-474 (Réunion) ne touche pas le modèle d'outre-mer. **Reste : le JO du 22 août 1960** (Nord, rattachement d'une commune, JORFTEXT000000305239) | **téléchargement** pour 1960 |

| ~~**Nord, décret 82-128 (cantonales du 14 mars 1982)**~~ | **Corrigé par `148` le 29 novembre** (six cantons sur 1982-1994, unité neuve `C59-Villeneuve-d-Ascq`). Restent : les coupes de Roubaix et de Dunkerque pour 1982-1994 (rues dans 82-128) ; `29736#5975` (Roubaix-Centre) et Lomme sans circonscription après 1986 ; Villeneuve-d'Ascq à Lille-Est avant 1982 alors que 82-128 la tire de Lannoy | seul (coupes : skill decoupe-ville) |

| ~~**Porter le séparateur relâché dans `extrait_1954.py`**~~ | **Abandonné par Adrien le 16 novembre** : gain de couverture faible (~100 atomes) pour un rejeu de sept fichiers. L'essai reste dans `archives/essais/essai_ligne_souple.py` | — |

| ~~**Les unités à créer**~~ | **Fait le 9 décembre** (accord d'Adrien : « unités à créer ok, nomenclature ok ») : `179` (Dreux, Ajaccio, Bastia, Saint-Dizier, Laval, Compiègne, Vandœuvre, Cergy ; unités créées par `181` : Saint-Dizier-Est, Vandœuvre-lès-Nancy), `183` (leurs circonscriptions). Restent hors de la liste validée : Brest IV, VI, VII, VIII (1973-1992), Rennes IV, VI, VII-1 (noms et communes 1973-1992), Montauban III et IV (régime de 1973 non tracé) | — |

| ~~Fontenay-sous-Bois, Saint-Maur, Villejuif, Vincennes, Argenteuil, Cergy, sans canton de 1976 à 1985~~ | **Fait** : `175` (8 décembre), puis le 9 décembre `180` (Saint-Maur 1968-1985), `182` (Argenteuil 1968-1985 ; 1964-1968 non tracé), Cergy dans `179`. Reste le canton d'Osny (1976-1985), sans unité | — |

| ~~**La licence d'ALPAGE-Vasserot**~~ | **Réglé le 16 novembre** selon les consignes d'Adrien (21 août, 25 octobre) : `LISEZMOI.md` dit maintenant qu'une carte tirée d'une source ODbL est une œuvre produite, publiable avec le crédit, et que seule la base dérivée est exclue | — |

| ~~Rendre le sol à la mère jusqu'à la naissance de la fille~~ | **Fait le 17 novembre** (décision d'Adrien du 16) : `84` § 4 ter, `partition_a_naitre`. 378 filles, 4 832,7 km² rendus à 1870, emprise identique, recouvrement nul, 32,7 km² changent de canton (`ETAT.md` § 2.1 bis, `sql/diag/diag_rendu_mere.sql`). 74 départements réexportés (rc 0, 6 648 Mo) ; contrôle national du 18 novembre : 379 filles rendues, 58 autres absents (61 avant), couture sous 50 m² par paire | — |

| ~~`circo/seine_second_empire.csv`~~ | **Supprimé le 16 novembre** à la demande d'Adrien (`git rm`) ; le contenu reste dans l'historique | — |

| ~~**Les atomes doublons de `a82_doublon`**~~ | **Retirés le 16 novembre** par `sql/146` (cas B, décision d'Adrien) : les 24 appartenances de 13413 et 20324, toutes couvertes par la même unité chez 14327 et 36152. Les atomes restent dans `atom`, sans appartenance | — |

| ~~La Mayenne 1852-1870~~ | **fait le 29 novembre** : planche photographiée, 27 cantons dans `composition_1815_1870.csv`, `106` rejoué pour le 53 (272 atomes en 3 circonscriptions) | — |


**Fait le 16 novembre** (JOURNAL à cette date) : l'outre-mer et le Pacifique
remis dans la carte web (l'export complet du 28 octobre les avait effacés, et
`export_web.py` ne le fait plus) ; huit départements réexportés dont les lignes
de coupe dataient d'après leur export ; `145` (Bourg-en-Bresse 1985,
Han-devant-Pierrepont, 29 trous de `137`, Seine-et-Oise 1964-1968, banlieue de
Caen 1973-1998, Orgerus).
