# Cantons cédés en novembre 1815 : contours par anciennes communes

Utilisé par `sql/avant_1945.sql § 266`. Année 1815 seulement ; départements 08, 57, 59, 67.

| fichier | contenu |
|---|---|
| `contours.csv` | 23 contours (Lambert-93), débordant exprès sur la France : le SQL les recoupe |
| `communes.csv` | chaque ancienne commune, son canton, la source du rattachement, l'avis de l'atlas |
| `affecte.py`, `compose.py`, `raccord.py`, `neunkirchen.py` | la fabrication, dans cet ordre, sur les données brutes |

Depuis le `§ 272`, la carte montre les communes une à une :

| fichier | contenu |
|---|---|
| `par_commune.py` | partage chaque canton (forme en base) entre ses communes ; après les quatre autres |
| `noms_1815.csv` | nom de chaque commune en 1815 ; communes nées après 1815 rendues à leur commune mère, réunions postérieures (Wikipédia fr et de) |
| `contours_communes.csv` | 420 communes, lu par `sql/avant_1945.sql § 272` |

Manquent, faute de limite connue, les communes supprimées depuis (Botassart, Briahan, Curfoz, Frahan, Laviot, Mogimont, Gozin, Havenne,
Mahoux, Sevry, Six-Planes…). Rattachements au canton non revus : la « Liste des anciennes communes du département des Ardennes »
(fr.wikipedia, sans source pour ces cantons) contredit l'atlas pour une quinzaine de communes (Agimont, Heer, Vonêche, Silenrieux…).

Règle, décidée par Adrien le 24 décembre 2026 : les textes d'abord, l'atlas de Gaudillère à défaut.
Les limites sont celles des cadastres d'aujourd'hui, pas un relevé de 1815.

## Sources (données brutes dans `sources/cadastre_1815/`, hors dépôt), téléchargées le 24 décembre 2026

| pays | donnée | licence |
|---|---|---|
| Belgique | SPF Finances, plan cadastral au 1er janvier 2026, couche `Apn_CaDi` : https://opendata.fin.belgium.be/download/datasets/ | licence du SPF Finances (PDF joint aux données) : réutilisation et partage gratuits ; citer le SPF Finances, la licence, et dire que la donnée est modifiée. **Compatibilité avec Wikimedia Commons (CC BY-SA) non vérifiée** |
| Rhénanie-Palatinat | Gemarkungen, état 2018 : https://services2.arcgis.com/jUpNdisbWqRpMo35/ArcGIS/rest/services/Verwaltungsgrenzen_RLP/FeatureServer | dl-de/by-2-0, © GeoBasis-DE / LVermGeoRP (2018), données modifiées |
| Sarre | ALKIS, `Katasterbezirk` : https://geoportal.saarland.de/spatial-objects/414 | dl-de/by-2-0, © GeoBasis DE/LVGL-SL (2026), données modifiées |

Texte de la licence dl-de/by-2-0 : https://www.govdata.de/dl-de/by-2-0

`sources/` est ignoré par git, mais la reconstruction de la base n'en a pas besoin : `§ 266` lit seulement `contours.csv`.
Les données brutes ne servent qu'à refaire les contours ; les retélécharger aux adresses ci-dessus (Belgique : arrondissements
52, 53, 55, 56, 58, 84, 91 et 93 ; Palatinat : Landau, Germersheim, Südliche Weinstraße, Südwestpfalz ; Sarre : tout).

## Écart avec les croquis

Environ 90 km² de moins, bien que Solre-le-Château s'ajoute. Une commune que le croquis recouvre à moins de la moitié reste dehors
(St. Ingbert, Ensheim, Carlsbourg, Offenbach…), de même que celles du canton de Thuin (Nalinnes, Cour-sur-Heure…). Neunkirchen-lès-Bouzonville,
française, est rendue à Rellingen d'après la liste de 1802.
