# Circonscriptions de 1958-1986 : Jura et Haute-Saône, d'après Wikipédia

*Relevé du 17 novembre 2026. Sert `sql/147_circo_1958_jura_haute_saone.sql`,
appliqué le 29 novembre 2026 ; il crée quatre unités, avec l'accord
d'Adrien.*

## Le trou

Aucune circonscription de 1958 à 1986 dans les deux départements : 577 et 580
atomes à canton sans circonscription au 1960-01-01, 547 et 545 au 1980-01-01.
L'atlas de Gaudillère n'a pas été photographié pour eux (`RESTE_A_FAIRE.md`,
« Le Jura et la Haute-Saône, 1958-1986 »).

## La source

Pages de Wikipédia, section « De 1958 à 1986 » (texte brut lu par
`action=raw`, 17 novembre 2026) :

| page | source citée par la page |
|---|---|
| Première circonscription du Jura | « Journal officiel du 14-15 octobre 1958 » |
| Deuxième circonscription du Jura | « Journal officiel du 14-15 octobre 1958 » |
| Première circonscription de la Haute-Saône | « Journal Officiel du 14-15 Octobre 1958 » |
| Deuxième circonscription de la Haute-Saône | aucune |

C'est le même texte que celui qui a servi pour Toulon (`sql/146`) :
l'ordonnance n° 58-945 du 13 octobre 1958, publiée au JO du 14. Elle n'est
pas dans `jorf_txt/`.

## La composition, rapprochée des cantons de la base au 1958-12-01

**Jura, 1re** (16) : Arinthod, Beaufort, Bletterans, Les Bouchoux,
Clairvaux-les-Lacs, Conliège, Lons-le-Saunier, Moirans-en-Montagne, Morez,
Orgelet, Saint-Amour, Saint-Claude, Saint-Julien, Saint-Laurent
(Wikipédia : « Saint-Laurent-en-Grandvaux »), Sellières, Voiteur.

**Jura, 2e** (16) : Arbois, Champagnole, Chaumergy, Chaussin, Chemin,
Dampierre, Dole, Gendrey, Montbarrey, Montmirey-le-Château, Nozeroy, Les
Planches-en-Montagne, Poligny, Rochefort-sur-Nenon, Salins-les-Bains,
Villers-Farlay.

32 cantons en base au 1958-12-01, 32 rangés, chacun une fois.

**Haute-Saône, 1re** (16) : Amance, Autrey-lès-Gray, Champlitte-et-le-Prélot,
Combeaufontaine, Dampierre-sur-Salon, Fresne-Saint-Mamès, Gray, Gy, Jussey,
Marnay, Pesmes, Port-sur-Saône, Rioz, Scey-sur-Saône-et-Saint-Albin, Vesoul,
Vitrey (Wikipédia : « Vitrey-sur-Mance »).

**Haute-Saône, 2e** (12 cantons de 1958) : Champagney, Faucogney-et-la-Mer,
Héricourt, Lure, Luxeuil-les-Bains, Mélisey, Montbozon, Noroy-le-Bourg,
Saint-Loup-sur-Semouse, Saulx, Vauvillers, Villersexel.

28 cantons en base au 1958-12-01, 28 rangés, chacun une fois.

**Une réserve, chiffrée.** La page de la 2e de Haute-Saône donne les cantons
d'après 1973 : Héricourt-Est et -Ouest, Lure-Nord et -Sud, et Saint-Sauveur
(détaché de Luxeuil en 1985). Ramenés à 1958, ces cantons sont exactement le
complément de la 1re : aucun canton de 1958 n'est dans les deux listes, ni
dans aucune. La lecture est sans ambiguïté, mais cette page n'a pas de
référence et elle est anachronique. Une photo de l'atlas ou le JO la
confirmerait.

## Confirmé par l'atlas (29 novembre 2026)

Adrien a photographié les planches de Gaudillère :

- **Haute-Saône, p. 530, planche « 1958-1986 »** : le trait gras laisse à
  l'est Vauvillers, Saint-Loup, Faucogney, Luxeuil, Melisey, Saulx, Lure,
  Champagney, Noroy-le-Bourg, Héricourt, Villersexel et Montbozon (2e), et
  tout le reste à l'ouest (1re). Ce sont les douze cantons de la 2e ci-dessus.
  Marnay n'a pas d'étiquette sur la planche, mais il est au sud-ouest, loin du
  trait. La réserve sur la page de la 2e est levée.
- **Jura, p. 324** : pas de planche pour 1958, mais le texte de la page dit
  « 1958-1986 : même découpage et même numérotation qu'en 1820-1831 et
  1852-1869 ». Dans `circo/composition_1815_1870.csv`, ces deux divisions
  rangent les 32 cantons exactement comme ci-dessus : seize dans la 1re et
  seize dans la 2e, un à un.

`147` est appliqué le 29 novembre 2026, avec l'accord d'Adrien, et déclaré
dans `rejouer_apres_rebuild.sh` et `diag_passages.sql`.

## Ce que fait `147` (à blanc, puis essayé dans une transaction annulée)

- Il crée 39-01@1958, 39-02@1958, 70-01@1958 et 70-02@1958, valables du
  1958-01-01 au 1986-11-24, comme les unités de `113`.
- Il pose 1 176 appartenances, sur la vie cantonale de chaque atome et
  seulement là où l'atome n'a pas encore de circonscription. Trois règles,
  chacune nommée dans la sortie :
  - `canton_1958`, la règle de `113` : 1 158 atomes ;
  - `premier_canton_1958` : 11 atomes sans canton au 1958-12-01 (trou de la
    base), dont Arthenas, Monnetay, Belmont, La Lanterne-et-les-Armonts et
    Dole entière (sans canton de 1955 à 1973) ;
  - `ville_entiere` : 4 fractions nées dans un canton neuf. Ce sont
    Dole-Sud-Ouest et Lons-le-Saunier-Sud en 1973, puis Vesoul-Ouest, et
    elles prennent la circonscription de la ville.
- Recette : 0 atome à canton sans circonscription au 1960 comme au 1980,
  dans les deux départements, et aucun chevauchement (la contrainte EXCLUDE
  a tenu).

## Pour l'appliquer

```bash
psql -d histgis -1 -v appliquer=1 -f sql/147_circo_1958_jura_haute_saone.sql
```

Puis déclarer `147` dans `sql/rejouer_apres_rebuild.sh` (après `146`) et dans
`sql/diag/diag_passages.sql`, et réexporter 39 et 70. Rien de cela n'est
fait : la déclaration dans la chaîne de rebuild vaudrait application.
