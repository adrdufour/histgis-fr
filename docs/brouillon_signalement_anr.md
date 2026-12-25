# Brouillon — signalement à l'équipe ANR-COMMUNES

*Rédigé le 16 novembre 2026, pendant l'absence d'Adrien, à partir de
`JOURNAL.md` (sources entre crochets, à retirer avant envoi). Rien n'est
envoyé. Destinataire, formule d'appel et signature à compléter par Adrien.
Chaque point se vérifie sur le jeu publié avant envoi : les identifiants
cités sont ceux de la version chargée le 1er septembre 2026 (`atom_geom_anr`,
45 113 polygones).*

---

Objet : ANR-COMMUNES — quelques anomalies relevées en réutilisant le jeu

Bonjour,

Nous réutilisons ANR-COMMUNES comme trame communale datée d'une base des
cantons et circonscriptions législatives françaises de 1815 à 2012 (projet
`histgis`). Le jeu nous a beaucoup servi, et en le confrontant à d'autres
sources nous avons relevé quelques points qui pourraient vous intéresser.

1. **Beauvais (Oise) avant 1943.** Le polygone de Notre-Dame-du-Thil
   valable jusqu'en 1943 (17,2 km²) contient la ville de Beauvais. Les deux
   variantes `1943_0A` et `1943_0B` rangées sous Beauvais y sont incluses et ne
   se recouvrent pas : `0B` (7,7 km²) contient le centre-ville et correspond à
   Beauvais avant 1943 ; `0A` (8,1 km²) est la part de Notre-Dame-du-Thil
   réunie en 1943. Il suffirait de retirer `0A` de Beauvais et `0B` de
   Notre-Dame-du-Thil. [JOURNAL, 24 décembre 2026]

2. **Flipou et Senneville (Eure).** Les deux polygones paraissent croisés
   entre les deux communes. [JOURNAL, l. 5273-5274 — à préciser avant envoi :
   dates et `poly_id`]

3. **Trois `poly_id` portent la même géométrie sur deux fenêtres
   successives** (par exemple `COMMUNE_…9759041`, 1790-1832 puis 1832-2020) :
   une édition à une date où la forme n'a pas changé. Ce n'est pas une erreur,
   mais un réutilisateur qui dédoublonne sur `(poly_id, géométrie)` perd une
   période sans s'en apercevoir ; une note dans la documentation l'éviterait.
   [JOURNAL, l. 5288-5296]

4. **532 intervalles sans géométrie entre deux éditions d'une même commune.**
   Nous les traitons comme des vides explicites. Sont-ils voulus (commune non
   documentée sur la période) ou des lacunes de saisie ? [JOURNAL, l. 5752]

5. **Le territoire du Perreux (Val-de-Marne), 1815-1887.** Nogent-sur-Marne
   vaut 4,19 km² sur [1790, 1860) puis 6,76 sur [1860, 1887), et Le Perreux
   naît en 1887 avec 3,96 km². Interrogé en 1848, le jeu ne rend aucune
   commune sur le sol du futur Perreux : environ 3,9 km² sans propriétaire
   pendant soixante-dix ans. [JOURNAL, l. 7746-7750 ; corrigé de notre côté par
   `sql/100`]

6. **La Corse** n'a pas d'édition historique : les communes y sont dessinées
   sous leur forme actuelle à toutes les dates. [RESTE_A_FAIRE d'octobre ;
   à confirmer sur le jeu avant envoi]

7. **La sémantique des `poly_id` de fusion** (`1923_0_<IGN>`, `1923_1_<IGN>`,
   morceaux d'avant 1923 du polygone `COMMUNE_<IGN>`) nous a été très utile
   pour retrouver le successeur d'une commune absorbée ; elle mériterait une
   ligne dans la documentation. [JOURNAL, l. 11265]

Nous pouvons vous transmettre les requêtes qui ont fait ressortir ces cas.

Bien cordialement,

[signature]
