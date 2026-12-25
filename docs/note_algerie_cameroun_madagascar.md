# Algérie, Cameroun, Madagascar — état du chantier

Ouvert le 25 décembre 2026, à la demande d'Adrien. Période traitée d'abord : 1945-1962 ;
Adrien revérifiera sur l'atlas. **Rien n'est encore posé dans `om_atom` ni sur la carte.**

## Fait

- **Trames** : `sql/charger_colonies.sh` charge `om_dza_src` (1 541 communes), `om_cmr_src`
  (360 arrondissements, dont 65 sous mandat britannique, marqués) et `om_mdg_src` (120 districts).
  Source OCHA, CC BY-IGO. L'Algérie dérive d'OpenStreetMap (ODbL) : même traitement que la
  Polynésie. Ce sont des **limites actuelles**, non celles de l'époque.
- **Circonscriptions** : `circo/circo_colonies_1945_1962.csv`, 51 lignes, chacune avec sa source.
  Sièges d'Algérie : 26 (1945), 30 (1946), 67 (1958), plus 3 aux Oasis et 1 à la Saoura.
- **Algérie, limites lues au JO** pour 1946-1955 et 1958-1962. L'image de 1958 donne 3 sièges à
  Tiaret et 4 à Constantine ; Wikipédia les intervertit.
- **Communes rattachées** : `circo/rattacher_colonies.py` écrit `circo/colonies_rattachement.csv`.
- **Posé dans `histgis` le 25 décembre 2026**, accord d'Adrien : `sql/colonies.sql` § 302. Essai annulé auparavant : 1 836 communes, 37 circonscriptions
  (dont 8 du 1er collège), 8 590 rattachements, sièges compris ; rejeu identique, retrait exact.
  Dessin de l'essai : `docs/algerie_essai_1946_1958.png`.

**Exporté le 25 décembre 2026 (`build/web_colonies_2026-12-25`) et versé le même jour.** L'export prend tout territoire présent dans `om_atom` ; `§ 302` n'est pas dans la chaîne de rejeu.

## Fiabilité des 1 541 communes d'Algérie

Les limites d'aujourd'hui ne sont pas celles de 1957. Colonne `mode` du CSV :

| Mode | Communes | Origine |
|---|---|---|
| `meme_nom` | 419 | nom présent dans le décret 57-604 |
| `nom_ancien` | 268 | nom d'avant 1962, `circo/algerie_noms_1957.csv`, **écrit de mémoire, sans source** |
| `voisinage` | 487 | déduite du repère le plus proche |
| `voisinage_bordure` | 144 | déduite, au contact d'une autre circonscription : **à relire en premier** |
| `regle_sud`, `regle_ville` | 214 + 9 | steppe, Sahara, Alger et Oran, par règle |

En retirant un par un les 687 repères, la règle en retrouve 95,3 % dans la bonne circonscription.

Pour 1946, les arrondissements d'alors sont traduits en arrondissements de 1957, **sans texte qui
donne la correspondance**. À vérifier : Djidjelli (mis à l'arrondissement de Bougie), Vialar (mis à
Alger), Khenchela (mis à Batna), communes mixtes de la Meskiana, de Morsott et de M'Sila. Tindouf
n'est pas nommée au décret ; elle est mise à Oran.

## Textes à lire

Légifrance demande de résoudre une opération avant de livrer ces PDF : à télécharger à la main,
puis à déposer dans `sources/JORF/`.

| Texte | Sert à |
|---|---|
| Décret 46-2191 du 10 octobre 1946, **JO du 11 octobre 1946, n° 238, p. 8622** (rectif. p. 8658) ([Légifrance](https://www.legifrance.gouv.fr/jorf/id/JORFTEXT000000498362)) | Cameroun (1946-1951) et Madagascar (1946-1958) |
| Décret 51-597 du 24 mai 1951, JO p. 5451 (page Légifrance non trouvée) | Cameroun, 1951-1958 |

Manque aussi, sans référence trouvée : le décret qui délimite les deux circonscriptions de
Madagascar en 1945-1946.

## Points à trancher ou à savoir

1. **Deux collèges : Adrien veut montrer les deux** (25 décembre 2026). `§ 302`
   pose les deux, l'export et la page les montrent (voir plus bas). Posé dans `histgis` le 25 décembre 2026.
2. **Madagascar, 1946** : le JO du 8 octobre 1946 (p. 8498, relu sur l'image) numérote Centre 1,
   Est 2, Ouest 3. Wikipédia inverse l'Est et l'Ouest dans son article de 1946.
3. **1945 en Algérie** : sièges et rattachement des Territoires du Sud d'après Wikipédia, texte non lu.
4. **1881-1936** : le tableau de 1927 (JO du 22 juillet, vues 34 et 35 du djvu sur disque) compose
   les circonscriptions d'Alger, d'Oran et de Constantine en circonscriptions de conseil général,
   dont la composition en communes reste à trouver.

## Affichage des deux collèges — en place et versé le 25 décembre 2026

Maquette sur les limites réelles : `docs/maquette_deux_colleges.png`.

Le code a été préparé dans `cartes/export_web_colonies.py`, `cartes/banc_export_web_colonies.py` et
`cartes/web/index_colonies.html`, puis mis en place le 25 décembre 2026 par la version « Mont-Blanc », qui contient tout ceci.

- **Page** : un choix « collège : 1er / 2e » à côté du département, visible seulement les années où
  deux collèges votent. Le collège choisi est colorié ; les limites propres à l'autre passent en tirets.
  La fiche d'une commune donne ses deux circonscriptions. Le 2e collège s'ouvre par défaut.
  L'adresse garde le choix (`#DZA/1950/1er`), l'image pour Commons le dit dans son titre.
- **Base** : une valeur de plus à `niveau`, `circo_1er`, dans `om_unit` et `om_membership`.
  L'exclusion porte sur (commune, niveau, période) : les deux collèges coexistent sans la changer.
  `circo` garde le 2e collège, puis le collège unique de 1958 ; les autres territoires ne bougent pas.
- **Export** : une clé de plus par année, `x1`, à côté de `x`. Un territoire sans second collège
  ne l'écrit pas, et ses fichiers restent identiques.
- **Sièges** : `§ 302` ajoute la colonne `om_unit.sieges` ; l'export écrit `sieges` quand elle est remplie.
- **Cameroun, 1946-1958** : seul le 1er collège est posé, le 2e attendant les JO. L'année a
  `x1` sans `x` : la page montre le 1er collège, choix grisé, et une note dit ce qui manque.
- **1956-1957 en Algérie** : communes en gris et bandeau « Aucun député ».
- **Commons** : le collège entre dans le nom du fichier, le titre et le texte, avec les sièges et la
  mention « limites approchées ». Catégories en anglais, à vérifier sur Commons.
- **Reste** : ni l'Algérie ni le Cameroun n'ont de case dans `france.json` (le médaillon).

Écartés : deux cartes côte à côte (trop petites, et toute la page à dédoubler) ; les deux collèges
coloriés l'un sur l'autre (illisible dès que les limites se croisent).

## À relire sur l'atlas (25 décembre 2026)

Planches : `docs/planche_dza_1945.png`, `planche_dza_1946.png`, `planche_dza_1958.png`, `planche_cmr.png`. Hachures : commune
en limite dont le rattachement est déduit de ses voisines (48 en 1945, 110 en 1946, 237 en 1958).

- **Supposé** : tout 1945 (Wikipédia) ; arrondissements de 1946 traduits en ceux de 1957 ; noms anciens écrits de mémoire (268 communes) ;
  Maison-Blanche mise à Alger-Banlieue en 1958 (rectificatif non lu).
- **Manquait, ajouté depuis (voir plus bas)** : le 2e collège du Cameroun de 1946 à 1958. Il élit 2 députés, puis 3 à partir de 1951, dans des circonscriptions dont les
  limites sont aux deux JO non lus. La page montre alors le 1er collège seul, choix grisé, avec une note.

## Les JO déposés le 25 décembre 2026, lus sur l'image

- **Algérie 1945, la première carte versée était fausse dans le Sud** (corrigée depuis, voir plus bas) : l'art. 4 du décret du 17 août 1945 laisse les « régions proprement
  sahariennes » hors des circonscriptions ; elles n'y entrent qu'en 1946 (décret 46-2199, « y compris »). La première carte les y mettait.
  Sièges et reste du découpage confirmés. Le décret du 8 janvier 1945 qui les définit n'est pas lu : liste reprise de celui de 1946.
- **Maison-Blanche** : bien dans Alger-Banlieue (rectificatif lu, JO du 19 octobre 1958, p. 9567).
- **Cameroun 2e collège** : Nord et Sud en 1946, trois circonscriptions en 1951. **Madagascar** : limites de 1946, valables jusqu'en 1958.
- Traduction en divisions d'aujourd'hui : `circo/rattacher_cameroun_madagascar.py` -> `circo/cameroun_madagascar_rattachement.csv`,
  régions d'alors **de mémoire, sans source**. Rien n'est posé en base. Dessin : `docs/planche_cmr_mdg_2e_college.png`.
- Restent non lus : rectificatif de 1946 (p. 8658), décret du 8 janvier 1945, limites de Madagascar en 1945-1946.

### Correction du 25 décembre 2026, posée et versée à 18 h 10

- `sql/colonies.sql` § 302, nouvelle version : 105 communes hors circonscription en 1945, 2e collège du Cameroun en 1946 et 1951 ;
  8 970 rattachements, 42 unités. Pose et retrait essayés dans `histgis`, annulés ; puis posés pour de bon, sur l'accord d'Adrien.
- 1945, dehors : El Oued, M'Zab, El Goléa, Taghit-Abadla, Tabelbala, Saoura, Touat-Gourara, Oasis, et Tindouf que le décret ne nomme pas
  (**à vérifier**). Dedans : Laghouat, Colomb-Béchar, Touggourt, l'Oued Rhir.
- Export et page : `cartes/export_web.py` et `cartes/web/index.html` (les copies `_302b` y sont passées). Anciennes versions :
  `build/avant_correction_1945_cameroun_2026-12-25/`.
- Export d'essai depuis une base à part (supprimée depuis), regardé à l'écran. Écarts avec la carte servie : Algérie 1945, 105 communes
  de moins dans **les deux collèges** ; Cameroun 1946-1958, 2e collège en plus ; contours et autres années identiques.
- La page ouvre aussi `#DZA/1956` sur 1956, au lieu de 1955.
- Sauvegarde d'avant la pose : `build/avant_pose_302b_2026-12-25/`. Carte d'avant le versement : `build/web_ancien/2026-12-25_18h10m53`.

### Algérie 1881-1940

Pages 701-710 de l'atlas photographiées le 25 décembre 2026, lues dans `docs/gaudillere/algerie_1881_1940.md`. Rien n'est encore rattaché.

### Madagascar, posé et versé le 25 décembre 2026 à 18 h 21

- `sql/colonies.sql` § 302 l'ajoute : 120 districts, 480 rattachements, 9 unités (total 1 956 communes, 9 450 rattachements, 51 unités).
  Pose et retrait essayés dans `histgis`, annulés, puis posés, accord d'Adrien (limites de 1945 comprises).
- 1946-1958 : décret 46-2191. 1er collège : 2 circonscriptions ; 2e collège : Centre 1, Est 2, Ouest 3.
- **1945, limites supposées** : décret non trouvé. Ce sont celles du 1er collège de 1946, pour les deux collèges : Wikipédia (élections de
  1946) dit que celui-ci garde les deux circonscriptions des Constituantes, « Centre et Est » et « Ouest et Sud ». La carte le dit.
- Districts douteux : Farafangana, Vangaindrano, Vondrozo, Midongy, Befotaka, Iakora, Ikongo, Andilamena, Fenoarivobe. À vérifier sur l'atlas, ou
  sur sa source (*Encyclopédie de l'Empire français*, « Madagascar », 1947, p. 199).
- Export et page : `cartes/export_web.py`, `cartes/web/index.html` (les copies `_mdg` y sont passées). Avant : `build/avant_pose_mdg_2026-12-25/`
  et, pour la carte, `build/web_ancien/2026-12-25_18h21m55`. Images : `docs/planche_mdg_*.jpg`.
- Export d'essai depuis une base à part (supprimée) : aucun écart avec la base ; Algérie et Cameroun identiques à la carte en ligne.
- Piste pour 1945 : décret n° 45-1962 du 30 août 1945 (modalités des élections outre-mer), visé par le décret 46-2191. Il ne délimite peut-être pas
  Madagascar ; à lire, avec les JO voisins. Rectificatif de 1946 (p. 8658) : pas dans les JO des 11 et 12 octobre 1946 déposés, voir celui du 13.
