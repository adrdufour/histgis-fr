# HistGIS — carte du dossier

Base PostGIS des divisions administratives et électorales françaises,
interrogeable à n'importe quelle date : **quelle était la carte des cantons et
des circonscriptions législatives le 1ᵉʳ juin 1885 ?** Cible **1870-2012**,
Paris remontant à **1815**, cantons remontés à 1815 dans toute la métropole.

Schéma `histgis`, EPSG:2154 partout, sans exception.

> Ce fichier est la carte du dossier de travail, écrite par l'auteur pour
> lui-même. Pour un lecteur qui découvre le dépôt : `README.md` et `docs/`
> (glossaire, modèle de données, reconstruction).
>
> **Relevé et condensé le 16 décembre 2026.**

---

## Par où commencer

| | |
|---|---|
| **`METHODE.md`** | la référence stable. Partie I : architecture, sources, chaîne, limites, contrôles. Partie II : les règles de travail, indexées au § 10. **À lire en premier.** |
| **`ETAT.md`** | où en est chaque couche *aujourd'hui*. Un état, pas un récit. |
| **`RESTE_A_FAIRE.md`** | la file d'attente, par valeur et non par facilité. |
| **`JOURNAL.md`** | le récit chronologique, tenu **par ajouts**, depuis le 3 décembre 2026. Août-novembre : `docs/journal/JOURNAL_2026-08_2026-11.md`. |

Notes de chantier, auprès de leur dossier :

- chaîne SQL : `sql/CHAINE.md` (inventaire), `sql/README.md` (dépendances, ordre de rejeu) ;
- découpe des villes : `.claude/skills/decoupe-ville/SKILL.md` (le déroulé),
  `cartes/a_inscrire_en_base.md` (ce que la découpe a montré de faux dans la base) ;
- carte web : `cartes/web/LISEZMOI.md` (export, page, dépôt sur Commons) ;
- périodes : `cog1954/note_1954.md`, `cog1968/note_1968.md`, `docs/note_1943_2012.md`,
  `cantons/note_decrets.md`, `cantons/note_registre.md`, `cantons/wikipedia/note_wikipedia.md` ;
- circonscriptions : `docs/note_circonscriptions.md`, `circo/note_paris.md`,
  `circo/note_seine.md`, `circo/verif_1815_1870.md` ;
- outre-mer : `docs/note_outre_mer.md` ;
- Gaudillère et Marseille : `docs/gaudillere/` ;
- archives municipales : `docs/demandes_archives_municipales_2026-11.md`,
  `docs/orientation_archives_2026-12.md` ;
- passation QGIS : `docs/BASE_POUR_QGIS.md`.

---

## L'organisation, en une phrase

**On ne modifie jamais `sources/`, on ne sauvegarde jamais `sorties/` ni
`build/`, et tout le reste est du travail à conserver.**

```
projet_carte/                              28 Go au 16 décembre 2026
├─ METHODE.md  ETAT.md  RESTE_A_FAIRE.md  JOURNAL.md   les documents qui font foi
├─ README.md  LISEZMOI.md  environment.yml  LICENSE
├─ geom_correspondance.csv     lu par sql/socle.sql § 02, doit rester ici
├─ communes_sans_rattachement.csv
│
├─ sources/                  12 Go   DONNÉES REÇUES — jamais modifiées, hors git
│  ├─ JORF/                  8,0 Go   PDF des JO, dont tables/ (4,4 Go, 50 tables annuelles)
│  ├─ ANR_COMMUNES_22042026/ 1,2 Go   trame communale 1790-2020 — exigée par un rebuild
│  ├─ trfgis/                905 Mo   TRF-GIS (Gay) — exigé par un rebuild
│  ├─ rp1968/                680 Mo   fascicules du recensement de 1968
│  ├─ archives_municipales/  355 Mo   plans reçus des AM (Roubaix, Lyon, Nice…)
│  ├─ polynesie/ nouvelle_caledonie/ outremer/   BD ADMIN et trames d'outre-mer
│  ├─ Bulletin_des_lois_*.pdf, JORF_*.pdf, Journal_officiel_*.pdf   volumes Gallica isolés
│  └─ geofla/ cog/ rp1954/ modif_canton/ arrondissement/ 42-Vasserot_quartiers_v1L93/
├─ photos/                   741 Mo   photos de l'atlas — NI REÇUES NI RÉGÉNÉRABLES, hors git
├─ jorf_txt/                 313 Mo   texte des JO ; *_raw, *_col et tables annuelles hors git
├─ build/                     24 Mo   CSV de extraction/trfgis_extract.py et journaux — hors git
├─ sorties/                   22 Mo   rapports, diagnostics — régénérables, hors git
│
├─ extraction/           tête de chaîne : TRF-GIS → build/ ; anr/ (variantes ANR) ; hac/ (filiation)
├─ sql/                  la chaîne : 180 fichiers .sql numérotés jusqu'à 202
│  ├─ diag/              43 diagnostics qu'aucun script ne joue
│  └─ bancs/             bancs d'essai sur base jetable
├─ cantons/              registre des mouvements cantonaux, décrets, annexe VII, wikipedia/
├─ circo/                circonscriptions législatives, Paris et la Seine, 1815-1870
├─ cog1954/ cog1962/ cog1968/   recensements, extraction et contrôle
├─ cartes/               découpe des villes, export et page web
│  ├─ coupes_ville*.csv  les lignes de coupe (cantons, circonscriptions, ancres)
│  ├─ web/               la carte interactive ; donnees/ (7,4 Go) régénérable, hors git
│  └─ sorties/           6,2 Go hors git : voirie/ (4,6 Go), decoupes/<insee>_<nom>/ (241 villes, 1,6 Go),
│                        _divers/ (journaux et files d'écriture ponctuels)
├─ docs/                 glossaire, modèle de données, reconstruction, notes thématiques
│  ├─ journal/           journal août-novembre 2026, récits sortis d'ETAT.md
│  ├─ gaudillere/        Marseille : protocole de géoréférencement, cantons
│  └─ images/            l'illustration du README
├─ outils/               le code partagé : connexion à la base, clé des noms
└─ .claude/skills/       decoupe-ville : le déroulé d'une découpe de ville
```

Le dossier `archives/` cité par d'anciennes entrées du journal (planches
imprimables, essais) n'est plus sur le disque.

---

## `sources/` — ce qu'on a reçu

**Rien ici ne se modifie.** Une correction se fait dans un script, pas dans la
donnée : c'est ce qui permet de retélécharger et de recommencer. **`sources/`
n'est pas dans git** ; les DOI sont dans `METHODE.md` § 3.

| | poids | quoi | licence |
|---|---|---|---|
| `JORF/` | 8,0 Go | Journaux officiels en PDF, tables annuelles 1941-1990 dans `tables/` | domaine public |
| `ANR_COMMUNES_22042026/` | 1,2 Go | trame communale datée, Zenodo `10.5281/zenodo.3727274` | CC BY 4.0 |
| `trfgis/` | 905 Mo | TRF-GIS de Victor Gay — communes et cantons 1870-1940 | CC BY 4.0 |
| `rp1968/` | 680 Mo | fascicules départementaux du recensement de 1968 | domaine public |
| `archives_municipales/` | 355 Mo | plans et réponses des archives municipales, par ville | selon le service |
| `geofla/` | 71 Mo | GEOFLA (trame 2011, cantons 2014), HAC, cantons 2025 | Licence Ouverte |
| `rp1954/` | 59 Mo | le volume du recensement de 1954 | domaine public |
| `cog/` | 55 Mo | Codes officiels géographiques 1999-2012 | Licence Ouverte |
| `outremer/`, `polynesie/`, `nouvelle_caledonie/` | 186 Mo | circonscriptions et trames d'outre-mer | Licence Ouverte / CGU DITTT |
| `modif_canton/` | 18 Mo | clichés de l'annexe VII de Gaudillère | — |
| `arrondissement/` | 13 Mo | GEOFLA arrondissements | Licence Ouverte |
| `42-Vasserot_quartiers_v1L93/` | 0,5 Mo | ALPAGE, lu par `circo/paris_quartiers_1815.py` | ODbL |

**Corollaire à retenir : une donnée reçue qui n'arrive pas dans `sources/` doit
être ignorée nommément dans `.gitignore`, le jour même.**

**Contrainte de licence, qui commande tout le reste** : le projet alimente
Wikipédia et Wikidata. Toute source doit être **CC BY-SA ou Licence Ouverte /
Etalab, et vérifiable par une URL publique**. Le CC BY-NC-SA (Cassini-Geopeuple)
est exclu comme source ; il ne sert qu'au crédit d'une vérification.

**L'ODbL, tranchée par Adrien** (21 août et 25 octobre 2026) : une carte rendue
est une œuvre produite, publiable en CC BY-SA sur Commons avec le crédit de la
source (« © ALPAGE : Anne-Laure Bethe ») ; la **base dérivée** reste exclue,
car elle serait ODbL, incompatible avec Wikidata. OpenStreetMap reste hors du
projet : la voirie vient de la BD TOPO (Licence Ouverte).

---

## Ce qu'on peut déplacer sur un autre disque

Relevé du 16 décembre 2026. « Déplacer » veut dire sortir du dossier en gardant
la copie ; rien de ce tableau n'est lu par l'export de la carte ni par la
découpe en cours.

| | poids | ce que c'est | ce qui casse si on l'ôte |
|---|---|---|---|
| `sources/JORF/tables/` | 4,4 Go | les 50 tables annuelles du JO en PDF | rien : leur texte est dans `jorf_txt/` ; seul `cantons/tables_jo.py` (refaire le texte) les lit |
| `cartes/sorties/decoupes/` | 1,6 Go | dossiers de travail des villes (PNG de contrôle, WKT, scripts), un par commune, nommés `<insee>_<nom>` depuis le 17 décembre 2026 | rien : les lignes sont dans `cartes/coupes_ville*.csv` ; quelques scripts y sont cités en exemple par `SKILL.md` ; garder les villes en cours |
| `sources/rp1968/` | 680 Mo | fascicules de 1968, dépouillés | rejouer l'extraction de `cog1968/` |
| `sources/archives_municipales/`, `rp1954/`, volumes Gallica isolés | ~0,7 Go | pièces lues, aucun script ne les ouvre | rien |
| `sources/JORF/*.pdf` (hors tables) | 3,6 Go | numéros du JO lus | refaire les `_col.txt` (`cantons/jorf_colonnes.py`) ou relire un décret |
| `cartes/web/donnees/` | 7,4 Go | la carte servie | la carte locale ; se refait par `export_web.py --jobs N`, en plusieurs heures |

**À garder sur place** : `sources/trfgis/`, `sources/ANR_COMMUNES_22042026/`,
`sources/geofla/`, `sources/cog/` (exigés par `sql/rebuild.sh`), `jorf_txt/`,
`build/`, `cartes/sorties/voirie/` (lue par `trace_texte.py` à chaque
découpe ; se retélécharge par `recupere_voirie.py`).

**`photos/` n'a aucune autre copie.** Les 259 photos de l'atlas sont la source
de `circo/regles_1815_1870.py` et `circo/regles_1958_1986.py` ; elles ne sont ni
téléchargeables ni régénérables. **À copier ailleurs, pas à déplacer seulement.**

Hors du dossier : le schéma `public` de la base porte les tables de travail des
découpes de villes (`nice_*`, `nimes_*`, `istres_*`…).

---

## Ce qui se régénère, et par quelle commande

| fichier | commande |
|---|---|
| `build/*.csv` | `python3 extraction/trfgis_extract.py build sources/trfgis/communes/Nomenclatures --out build --mapping sources/trfgis/cantons/Nomenclatures --geom-col insee` |
| toute la base | `sql/rebuild.sh` puis `sql/rejouer_apres_rebuild.sh` — **destructif**, repart de zéro |
| `sorties/rapport_chargement.txt` | `sql/load.sh` |
| `sorties/rapport_controle_gay.txt`, `controle_gay.gpkg` | `sql/controle_gay.sh` |
| `cartes/web/donnees/` | `python3 cartes/export_web.py --jobs N` |
| `cartes/sorties/voirie/<insee>_*` | `python3 cartes/recupere_voirie.py <insee>` |
| `cartes/sorties/iris_villes.geojson` | `python3 cartes/recupere_iris.py --charger` |
| `jorf_txt/*_col.txt` | `python3 cantons/jorf_colonnes.py` (depuis `sources/JORF/`) |
| `cog1954/ocr_brut/`, `cog1968/ocr_brut/` | `python3 cog1954/extrait_1954.py --pdf …` — **des heures**, conservé exprès |

Les **CSV de travail restent auprès de leur script** et sont versionnés ; seuls
les binaires et les gros fichiers sont isolés.

---

## Les chantiers

| dossier | ce qu'on y trouve | état |
|---|---|---|
| `sql/` | la chaîne (180 `.sql`, jusqu'à `202`), `load.sh`, `rebuild.sh`, `rejouer_apres_rebuild.sh`, `rejouer_circo.sh`, `load_cog.sh`, `charger_outremer.sh`, `charger_pacifique.sh`, `controle_gay.sh`. **Lire `sql/CHAINE.md` puis `sql/README.md`.** | chaîne complète 1815-2012 |
| `cartes/` | découpe des villes (328 communes, 1 613 lignes au 16 décembre), coupes de circonscription, export de la carte web | **actif** |
| `cantons/` | registre consolidé des mouvements cantonaux, actes moissonnés au JO | actif |
| `circo/` | circonscriptions 1815-2012, Paris par quartiers, la Seine | actif |
| `cog1954/`, `cog1962/`, `cog1968/` | extraction des recensements | acquis, perfectible |
| `extraction/` | TRF-GIS, ANR, HAC | acquis |
| `docs/gaudillere/` | Marseille : géoréférencement et cantons | actif |
| `jorf_txt/` | texte OCR des JO | dépouillé |
| `outils/` | `base.connexion()` (`PGDATABASE` respecté) et `noms.cle()` | actif |

---

## Trois pièges qui ont coûté cher, et qui reviendront

**Le référentiel bouge et se déguise en événement.** La Corse recodée 20 →
2A/2B en 1976, la Seine et la Seine-et-Oise démembrées en 1964 : rien de cela
n'est un mouvement cantonal, et rien n'échoue à un contrôle de cohérence.
**Avant de déclarer un événement, vérifier que le référentiel n'a pas bougé.**

**Marseille, Lyon et Paris sont codées par arrondissement municipal** dans
GEOFLA comme dans CONTOURS-IRIS. Interroger « 13055 » rend **zéro**, et un zéro
n'a pas l'air d'une erreur. **Un résultat nul se confronte à l'ordre de grandeur
attendu.**

**Grouper par la géométrie, jamais par un code.** Plusieurs communes de 1870
fondues depuis partagent un polygone de 2011 ; regrouper sur
`md5(ST_AsEWKB(geom))`.

La liste complète est dans `METHODE.md`, partie II, indexée au § 10.

---

## Git

Le dépôt versionne le code, le SQL, les documents et les CSV de travail ; il
exclut `sources/`, `build/`, `sorties/`, `photos/`, `cartes/web/donnees/` et
les binaires régénérables — `.gitignore` dit pourquoi ligne par ligne. Branche
`main`, distant `origin` (`adrdufour/histgis-fr`). `.git` pèse 193 Mo, dont
l'essentiel est le texte de `jorf_txt/`.

Deux règles apprises à la dure (2 septembre 2026, récit au journal) :
**git n'applique pas ses motifs d'exclusion à un fichier déjà suivi** — il faut
`git rm --cached` ; et **les `.txt` nus de `jorf_txt/` restent suivis** : leur
OCR dépend de la version de tesseract et ne se reproduirait pas à l'identique,
contrairement aux `_col.txt` et aux tables annuelles (`pdftotext`), ignorés.

---

## Environnement

```
conda env create -f environment.yml   # ou mamba
conda activate histgis
```

Python : `psycopg2`, `shapely` ≥ 2, `pyshp`, `matplotlib-base`, `openpyxl`,
`xlrd`, `pandas`, et `pgserver` (pip, pour les bancs). Outils appelés en
sous-processus : GDAL (`ogr2ogr`), `poppler` (`pdftoppm`, `pdftotext`,
`pdfinfo`), `tesseract` + `tesseract-data-fra`, `unzip`. QGIS pour la découpe
des villes (`cartes/pont_qgis.py`).

Le serveur reste **hors** de l'environnement : PostgreSQL ≥ 13 avec `postgis`
et `btree_gist`, installés par le système.

**Piège de connexion** : la libpq de conda cherche la socket dans `/tmp`, Debian
et Ubuntu la posent dans `/var/run/postgresql`. Les scripts essaient les trois
emplacements ; `HISTGIS_DSN` force le choix.
