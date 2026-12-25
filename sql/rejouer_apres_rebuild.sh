#!/usr/bin/env bash
# ============================================================================
# rejouer_apres_rebuild.sh — la chaîne de construction après `rebuild.sh`
#
#   cd sql && ./rebuild.sh && ./rejouer_apres_rebuild.sh
#
# À quoi ça sert
# --------------
# `rebuild.sh` est destructif (`DROP SCHEMA histgis CASCADE`) et ne va que
# jusqu'à `15`. Tout ce qui suit — couche moderne, cantons, circonscriptions,
# correctifs datés — doit être rejoué derrière, DANS L'ORDRE.
#
# Cet ordre n'était écrit nulle part avant le 20 août 2026, et son ignorance a
# cassé la base deux fois dans la même journée : une clé étrangère refusée
# parce qu'un fichier tardif occupait les unités d'un fichier plus ancien, puis
# une suppression en cascade qui a emporté sans un mot le travail de deux
# autres fichiers. Voir la section « Qui dépend de qui » de `sql/README.md`.
#
# Ce que ce script ne fait PAS
# ----------------------------
# Il ne joue aucun fichier de DIAGNOSTIC — 08, 09, 10, 12, 13, 14, 23, 26,
# 29 à 36, 43, 45. Ceux-là se lancent à la demande, ne modifient rien pour la
# plupart, et allongeraient inutilement une reconstruction déjà longue.
#
# `circo_1986_2012.sql § 43` en particulier est INUTILE ici : il répare les
# circonscriptions des atomes-fractions après un rejeu isolé de `24`. Dans une
# chaîne complète, `27` et `28` passent après `24` et les posent eux-mêmes.
#
# Jusqu'où il va — complété le 6 septembre 2026
# ---------------------------------------------
# Il s'arrêtait à `40_scission_circo`, c'est-à-dire au 20 août. Les trente-deux
# étapes écrites depuis — les deux jalons (1954, 1968), le registre des actes,
# les salves, les deux reports, la trame ANR, la Seine de 1815 à 1967 et la
# partition — avaient une trace en base et ne figuraient dans aucun script :
# elles avaient été jouées à la main. **Un `rebuild.sh` les aurait toutes
# effacées sans que rien n'échoue.** Elles sont désormais ici, dans l'ordre du
# § 1 c de `sql/CHAINE.md`, qui n'a plus de raison d'être une procédure.
#
# Ce qu'il charge, en plus du SQL — ajouté le 2 septembre 2026
# ------------------------------------------------------------
# Trois jeux de données binaires, parce que `rebuild.sh` fait `DROP SCHEMA` et
# les emporte : la couche CANTON de GEOFLA avant `25`, les cinq lots
# d'outre-mer avant `40_outremer` (par `charger_outremer.sh`), et le
# GeoPackage ANR avant `82` (ajouté le 6 septembre).
#
# Aucun des trois n'était chargé par un script du dépôt. Le premier ne vivait
# qu'en commentaire dans l'en-tête de `25` ; le second dans un script que rien
# n'appelait. Les deux fichiers SQL s'arrêtaient donc sur leur garde-fou, et
# `25` — appelé tôt — bloquait tout ce qui suit : la chaîne ne pouvait pas
# aller au bout. C'est ce qui explique que les étapes tardives aient une trace
# en base alors que `25` et `40` n'en ont pas : elles ont été jouées à la main.
#
# **Un prérequis qui n'est écrit qu'en commentaire est un prérequis absent.**
# C'est le motif le plus fréquent de ce dépôt : `noms_geofla`, les tables
# parisiennes, `geofla_canton`, les lots d'outre-mer, et — trouvé le
# 6 septembre — `anr_commune`, dont dépendent `82`, `89`, `90`, `91` et `84`.
# ============================================================================
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RACINE="${1:-$(dirname "$ICI")}"

# La base est prise dans `PGDATABASE`, comme dans `rebuild.sh`, `load.sh` et
# `load_cog.sh` — et ce n'était PAS le cas avant le 6 septembre 2026.
#
# Le nom `histgis` était écrit en dur ici, à trois endroits : la variable
# `PSQL` et les deux `ogr2ogr`. Les quatre autres scripts de la chaîne
# honoraient `PGDATABASE` depuis toujours. **La conséquence est un piège, pas
# une inélégance** : `PGDATABASE=histgis_essai ./rebuild.sh` reconstruit la
# copie, puis `./rejouer_apres_rebuild.sh` écrit dans la VRAIE base — et rien
# n'échoue, les deux existent et ont le même schéma. On croit essayer, on
# écrase.
#
# C'est ce qui interdisait d'éprouver la chaîne complétée ailleurs que sur la
# base de travail, alors que c'est précisément une chaîne qui n'a jamais tourné
# au-delà de `25`.
#
#     PGDATABASE=histgis_essai ./rebuild.sh && PGDATABASE=histgis_essai ./rejouer_apres_rebuild.sh
#
# *Un jeu de scripts n'est cohérent qu'au niveau du moins cohérent d'entre eux,
# et celui-là ne se signale que quand il est trop tard.*
export PGDATABASE="${PGDATABASE:-histgis}"
PSQL="psql -v ON_ERROR_STOP=1 -q -d $PGDATABASE"
PG_DSN="dbname=$PGDATABASE"

echo "base cible : $PGDATABASE"

# Deux étapes de cette chaîne chargent un shapefile — la couche CANTON de
# GEOFLA avant `25`, les cinq lots d'outre-mer avant `40_outremer`. Le contrôle
# est ici plutôt qu'au milieu du script : rien ne sert de rejouer une heure de
# SQL pour buter sur un binaire absent.
command -v ogr2ogr >/dev/null || { echo "ogr2ogr introuvable (apt install gdal-bin)" >&2; exit 1; }

etape() {
    printf '\n\033[1m── %s\033[0m\n' "$1"
}

cd "$RACINE"

# 20 puis 21 AVANT le COG : `21` crée `commune_moderne`, et `load_cog.sh` finit
# par `recensements.sql § 23`, qui l'exige. L'ordre inverse échoue sur
# « commune_moderne absente ». Mesuré le 20 août 2026, en le faisant.
# `noms_geofla` était créée par un script de CARTES, hors de la chaîne : six
# fichiers SQL en dépendent et une reconstruction complète échouait dessus.
etape "19 — noms de communes (noms_geofla)"
$PSQL -v etape=19 -f "$ICI/communes.sql"

etape "20 — chronologie communale 1943-2012"
$PSQL -v etape=20 -f "$ICI/communes.sql"

etape "21 — atomes modernes (crée commune_moderne)"
$PSQL -v etape=21 -f "$ICI/communes.sql"

# 22 charge les millésimes du COG, 23 diagnostique. C'est tout ce que
# `load_cog.sh` fait.
#
# Ce commentaire annonçait « 22, 36, 37, 23 » et attribuait à `37` la création
# de `noms_geofla`, qui est le fait de `19`. Ni `36` ni `37` n'étaient appelés
# par quoi que ce soit — c'est l'origine de la trace absente de `37`, trouvée
# le 2 septembre 2026. `36` est un diagnostic et reste hors chaîne par la règle
# du bandeau ; `37` écrit, et il est désormais appelé plus bas, à sa place
# (après les fichiers qui posent des noms, pas avant).
#
# Un commentaire qui décrit ce que le code ne fait pas ne se signale jamais
# tout seul : la chaîne ne se plaint pas d'un fichier qu'elle n'appelle pas.
etape "COG 1999-2012 (22 puis 23)"
"$ICI/load_cog.sh" "$RACINE"

etape "24 — cantons 1999-2012"
$PSQL -v etape=24 -f "$ICI/cantons.sql"

# La couche CANTON de GEOFLA (édition 2014), exigée par `25` et par `26`.
#
# Elle n'était chargée par AUCUN script du dépôt : la commande ogr2ogr ne
# vivait qu'en commentaire, dans l'en-tête de `25` et en prérequis de `26`.
# `25` s'arrêtait donc sur son garde-fou « geofla_canton absente », et comme
# `set -euo pipefail` propage l'échec, la chaîne ne pouvait pas aller plus
# loin. C'est l'origine de la trace absente de `25` (2 septembre 2026), et le
# jumeau exact du défaut que `charger_outremer.sh` nomme dans son en-tête :
# une consigne en commentaire n'est pas exécutable.
#
# `-a_srs` et non `-t_srs` : le lot métropolitain est déjà en Lambert-93, il
# n'y a rien à reprojeter. Même choix que pour COMMUNE dans `rebuild.sh`.
# `rebuild.sh` fait DROP SCHEMA : la table part avec le reste, elle se recharge
# donc ici et pas là-bas.
etape "GEOFLA — couche CANTON 2014 (prérequis de 25 et 26)"
CANTON_SHP="$(find "$RACINE/sources/geofla" -iname 'CANTON.SHP' -print -quit 2>/dev/null || true)"
[[ -n "$CANTON_SHP" ]] || {
    echo "CANTON.SHP introuvable sous $RACINE/sources/geofla" >&2
    echo "  Sans lui, 25 ne peut pas poser les pseudo-cantons de Marseille et" >&2
    echo "  Lyon : les 25 arrondissements resteraient sans canton de 1999 à 2012." >&2
    exit 1
}
echo "  source : ${CANTON_SHP#$RACINE/}"
SHAPE_ENCODING=ISO-8859-1 ogr2ogr -f PostgreSQL "PG:$PG_DSN" "$CANTON_SHP" \
    -nln histgis.geofla_canton -nlt MULTIPOLYGON \
    -lco GEOMETRY_NAME=geom -a_srs EPSG:2154 -overwrite
echo "  chargé : histgis.geofla_canton (3 708 entités attendues)"

etape "25 — pseudo-cantons de Marseille et Lyon"
$PSQL -v etape=25 -f "$ICI/cantons.sql"

# 27 et 28 APRÈS 24 : ils rattachent les circonscriptions aux atomes-fractions
# que 24 vient de créer. Inverser l'ordre les priverait de ces atomes.
# `27` et `28` chargent leur table source par `\copy` depuis une variable psql.
# Sans `-v circo=...`, le chemin est VIDE et psql échoue sur « :: Aucun fichier
# ou dossier de ce nom » — message opaque qui ne nomme ni le fichier ni la
# variable. C'est ce qui a arrêté la chaîne le 20 août 2026.
etape "27 — circonscriptions de 2012"
$PSQL -v circo="$RACINE/circo/circo_2012.csv" -v etape=27 -f "$ICI/circo_1986_2012.sql"

etape "28 — circonscriptions de 1986"
$PSQL -v circo="$RACINE/circo/circo_1986.csv" -v etape=28 -f "$ICI/circo_1986_2012.sql"

# 49 juste après 28 : il comble les indéterminations que `28` a laissées, avec
# une source indépendante (atlas Gaudillère, § 5). Le CSV est engendré par
# `python3 circo/resoudre_1986_partage.py`.
if [ -f "$RACINE/circo/circo_1986_partage.csv" ]; then
    etape "49 — cantons partagés de 1986 (atlas Gaudillère)"
    $PSQL -v partage="$RACINE/circo/circo_1986_partage.csv" \
          -v etape=49 -f "$ICI/circo_1986_2012.sql"
else
    echo "  circo_1986_partage.csv absent — 49 sauté." >&2
    echo "  Pour l'engendrer : python3 circo/resoudre_1986_partage.py" >&2
fi

# 51 : la colonne 1986 du ministère est brouillée pour l'Ain — 30 cantons sur
# 43 mal affectés. Corrigé d'après la loi n° 86-1197 et Gaudillère p. 89.
if [ -f "$RACINE/circo/circo_1986_correctifs.csv" ]; then
    etape "51 — correctif du découpage de 1986"
    $PSQL -v appliquer=1 -v correctif="$RACINE/circo/circo_1986_correctifs.csv" \
          -v etape=51 -f "$ICI/circo_1986_2012.sql"
fi

# --- Paris ------------------------------------------------------------------
# Quatre tables du schéma `histgis` sont produites par des scripts Python de
# `circo/` : `paris_quartier`, `paris_circo`, `paris_quartier_1815` et
# `iris_paris`. Elles vivaient HORS de la chaîne, et `rebuild.sh` les emportait
# à chaque reconstruction sans un mot — la leçon de `communes.sql § 19`,
# répétée trois fois. Elles sont appelées ici.
#
# Ordre : la trame d'abord, le rattachement ensuite, le SQL en dernier.
#
# LES QUATRE SUIVENT `PGDATABASE`, et ce n'était pas le cas avant le
# 6 septembre 2026. Ils partagent la fonction `connexion()` de
# `paris_quartiers.py`, dont les trois DSN candidats portaient `dbname=histgis`
# en dur : **ils écrivaient dans la base de PRODUCTION pendant que la chaîne
# construisait la copie**, annonçaient leur succès, et `52` échouait vingt
# lignes plus bas sur « paris_quartier ou paris_circo absente » — dans la
# copie, où rien n'avait été posé. Le message était exact et désignait le
# mauvais coupable : les tables ne manquaient pas, elles étaient ailleurs.
#
# **Le premier correctif — leur passer `HISTGIS_DSN="$PG_DSN"` d'ici — était
# faux, et c'est instructif.** `psql` et `ogr2ogr` sont les binaires du
# système, dont libpq cherche la socket dans `/var/run/postgresql` ;
# `psycopg2` vient de l'environnement conda, où elle est cherchée dans `/tmp`.
# Le même `dbname=histgis_essai` a donc échoué côté Python à l'instant où il
# venait de réussir côté shell. C'est précisément ce que la liste de candidats
# de `connexion()` existe pour absorber, et lui imposer un DSN la
# court-circuitait.
#
# Le correctif juste est dans `paris_quartiers.py` : les candidats sont bâtis
# sur `PGDATABASE`, et le chemin de la socket reste CHERCHÉ. Rien à passer
# ici — `PGDATABASE` est exporté en tête de ce fichier.
#
# *Paramétrer, c'est choisir ce qui varie. Le nom de la base varie ; le chemin
# de la socket dépend du client, et le figer casse ce qui marchait.*
etape "Paris — trames et rattachements (scripts Python)"
python3 "$RACINE/circo/paris_quartiers.py"
python3 "$RACINE/circo/paris_circo.py"
if [ -d "$RACINE/sources/42-Vasserot_quartiers_v1L93" ]; then
    python3 "$RACINE/circo/paris_quartiers_1815.py"
    python3 "$RACINE/circo/paris_circo_1815.py"
else
    echo "  couche ALPAGE-Vasserot absente — 1815 sauté." >&2
fi

etape "52 — Paris dans le découpage de 1986"
$PSQL -v appliquer=1 -v etape=52 -f "$ICI/paris.sql"

etape "53 — géométrie parisienne alignée sur la trame IRIS"
$PSQL -v appliquer=1 -v etape=53 -f "$ICI/paris.sql"

if [ -f "$RACINE/circo/paris_circo_1815.csv" ]; then
    etape "54 — Paris de 1815 à 1863 (ALPAGE-Vasserot)"
    $PSQL -v appliquer=1 -v src="$RACINE/circo/paris_circo_1815.csv" \
          -v etape=54 -f "$ICI/paris.sql"
fi

# 56 AVANT 55 : `56` retire les rattachements d'arrondissement de 1876-1941 et
# pose les quartiers à la place. `55` ne comble que des périodes vides et
# refuse de tourner si elles ne le sont pas — mais les siennes ne chevauchent
# pas celles de `56`, donc l'ordre est indifférent entre eux. Il est fixé ici
# pour que la sortie se lise dans l'ordre chronologique du travail.
etape "56 — Paris au quartier, 1876-1941 (remplace TRF-GIS)"
$PSQL -v appliquer=1 -v etape=56 -f "$ICI/paris.sql"

etape "55 — Paris : 1863-1870 et 1941-1986"
$PSQL -v appliquer=1 -v etape=55 -f "$ICI/paris.sql"

# --- Marseille, SOUS CONDITION -----------------------------------------------
# `32` était appelé sans condition, et il ne pouvait PAS passer : son entrée est
# `docs/gaudillere/marseille_cantons.gpkg`, la digitalisation à la main que le § 2 de
# `RESTE_A_FAIRE.md` décrit comme « le plus gros chantier manuel restant, et
# rien n'est commencé ». **Le fichier n'existe pas**, et les deux `ogr2ogr` qui
# l'importeraient ne vivaient que dans l'en-tête de `32`.
#
# La chaîne était donc déjà cassée ici AVANT la complétion du 6 septembre —
# à une étape que personne n'avait jamais atteinte, `25` bloquant bien plus
# haut. *Un fichier appelé sans condition dans une chaîne qui ne va pas
# jusqu'à lui n'est pas un appel : c'est une intention.*
#
# Ce n'est donc pas un prérequis manquant comme les quatre autres, où la donnée
# était sur le disque et la commande en commentaire. Ici la donnée reste à
# produire, et le fichier est sauté en le disant — comme `49`, `51`, `46`
# et l'outre-mer.
MARS_GPKG="$RACINE/docs/gaudillere/marseille_cantons.gpkg"
if [ -f "$MARS_GPKG" ]; then
    etape "Marseille — les deux couches du GeoPackage (prérequis de 32)"
    ogr2ogr -f PostgreSQL "PG:$PG_DSN" "$MARS_GPKG" \
        -nln histgis.gaud_lignes     -nlt LINESTRING -overwrite lignes
    ogr2ogr -f PostgreSQL "PG:$PG_DSN" "$MARS_GPKG" \
        -nln histgis.gaud_etiquettes -nlt POINT      -overwrite etiquettes
    echo "  chargé : gaud_lignes, gaud_etiquettes (12 étiquettes attendues)"

    etape "32 — géométrie des cantons de Marseille"
    $PSQL -1 -v etape=32 -f "$ICI/marseille.sql"
else
    # Message revu le 16 novembre 2026 : le chantier de saisie n'a plus
    # d'objet. Les cantons de Marseille sont découpés au tirage par `98`,
    # sur les quinze lignes `13055-1` à `13055-15` de `cartes/coupes_ville.csv`
    # (1801-1973, tracées sur le texte de Gaudillère, recette CONFORME). `32`
    # ne reste ici que pour le jour où un GeoPackage serait saisi.
    echo "  docs/gaudillere/marseille_cantons.gpkg absent — 32 sauté, sans" >&2
    echo "  conséquence : Marseille est découpée par 98 (lignes 13055-1 à 15)." >&2
fi

# --- outre-mer --------------------------------------------------------------
# `outremer.sql § 40` était bien appelé ici, avec son `-v circo_om` et son CSV
# présent sur le disque — et il s'arrêtait pourtant sur son garde-fou
# « om_commune_src absente ». La cause n'était pas dans le SQL : les tables
# `om_*_src` viennent de `charger_outremer.sh`, que RIEN n'appelait. Origine de
# la trace absente de `40`, trouvée le 2 septembre 2026.
#
# `rejouer_circo.sh` connaissait déjà la question et la traitait par un test de
# présence ; la même prudence est reprise ici, avec le chargement en plus.
# L'outre-mer vit dans ses propres tables `om_*` et ne partage rien avec la
# métropole : son absence ne doit pas arrêter la chaîne, mais elle doit se dire.
if find "$RACINE/sources/outremer" -path "*2015-03-04*" -ipath "*/COMMUNE/*" \
        -iname 'COMMUNE.SHP' -print -quit 2>/dev/null | grep -q .; then
    etape "outre-mer — les cinq lots GEOFLA (prérequis de 40)"
    HISTGIS_DSN="$PG_DSN" bash "$ICI/charger_outremer.sh"

    etape "40 — outre-mer"
    $PSQL -v circo_om="$RACINE/circo/circo_outremer_1986_2012.csv" \
          -v etape=40 -f "$ICI/outremer.sql"
else
    echo "  lots GEOFLA d'outre-mer absents — 40_outremer sauté." >&2
    echo "  Pour les récupérer : bash sources/outremer/telecharger_outremer.sh" >&2
    echo "  Sans conséquence pour la métropole : les tables om_* sont séparées." >&2
fi

# --- correctifs datés, tous additifs et tracés -------------------------------
# Ils viennent APRÈS les couches qu'ils corrigent, et plusieurs référencent des
# unités créées par 24, 27 ou 28 : c'est ce qui interdit de rejouer ceux-là
# seuls sans défaire ceux-ci d'abord.
etape "38 — décret de 1982, cantons de Bourg-en-Bresse"
$PSQL -v etape=38 -f "$ICI/cantons.sql"

# 50 : quatre noms de cantons détruits DANS la source TRF-GIS (U+FFFD). Sans
# lui, une reconstruction ramène « Orl<?><?>ans-Est » sur la carte. Il exige
# `appliquer=1` — comme `37`, il tourne à blanc par défaut.
etape "50 — noms détruits dans la source TRF-GIS"
$PSQL -v appliquer=1 -v etape=50 -f "$ICI/communes.sql"

# 37 : l'autre réparation de noms, et le pendant de `50`. Il remplace les
# caractères de contrôle C1 de `unit.nom` et `unit_version.nom` par ce que
# Windows-1252 place à ces positions — 1 975 valeurs au 11 août, tous les `œ`
# de la nomenclature. Sans lui, tout appariement par nom échoue en silence sur
# ces valeurs.
#
# ICI et pas dans l'étape COG, contrairement à ce que l'ancien commentaire
# annonçait : il répare `unit` et `unit_version`, qui n'existent pas encore
# quand `load_cog.sh` tourne. Il doit passer APRÈS les fichiers qui posent des
# noms.
#
# Il peut très bien ne rien avoir à faire, et ce sera un bon signe :
# `load_cog.sh` lit désormais le COG en WIN1252, ce qui tarit la source du
# défaut. Une trace vide voudra dire « a tourné, rien à réparer », comme celle
# de `50` — pas « n'a pas tourné ». C'est toute la différence que la trace
# absente ne permettait pas de faire.
#
# Comme `50`, il exige `appliquer=1` : sans lui il mesure, et n'écrit pas sa
# trace.
etape "37 — noms lus en Latin-1 alors qu'ils étaient en Windows-1252"
$PSQL -v appliquer=1 -v etape=37 -f "$ICI/communes.sql"

etape "39 — la Meurthe reprend son numéro"
$PSQL -v etape=39 -f "$ICI/avant_1945.sql"

# Juste derrière `39`, et pas ailleurs : les deux font le même geste sur les
# deux étages d'une même unité administrative. `39` seul laisse une unité circo
# en `99` — donc un 99e département dans tout ce qui énumère les `dep`, et une
# Meurthe de 1870 coupée en deux, ses cantons dans le 54 et sa circonscription
# à part. Les séparer dans la chaîne, c'est se préparer à rejouer l'un sans
# l'autre.
etape "92 — la circonscription de la Meurthe rejoint le 54"
$PSQL -v etape=92 -f "$ICI/avant_1945.sql"

etape "41 — communes rétablies après 1999"
$PSQL -v etape=41 -f "$ICI/communes.sql"

etape "42 — rattacher le passé d'un atome existant"
$PSQL -v etape=42 -f "$ICI/communes.sql"

etape "44 — absorptions anciennes"
$PSQL -v etape=44 -f "$ICI/communes.sql"

# 46 a besoin de extraction/hac/hac_filiation.csv, et `\copy` résout depuis le répertoire
# de lancement : le chemin est passé explicitement, comme pour 11.
if [ -f "$RACINE/extraction/hac/hac_filiation.csv" ]; then
    etape "46 — communes nées pendant la série, filiation HAC"
    $PSQL -v hac="$RACINE/extraction/hac/hac_filiation.csv" -v etape=46 -f "$ICI/communes.sql"
else
    echo "  hac_filiation.csv absent — 46 sauté." >&2
    echo "  Pour l'engendrer : python3 extraction/hac/hac_filiation.py" >&2
fi

# 47 avant 40, pour la même raison qui met 46 avant lui : la filiation est une
# réponse DIRECTE, l'unanimité des voisins une réponse par procuration. 47
# ramasse le cas où les voisins sont muets — Port-Saint-Louis-du-Rhône, dont le
# seul voisin de canton est une fraction d'Arles sans circonscription.
# `47` lit `hac_filiation`, que `46` crée — il hérite donc de sa condition, et
# ne l'avait pas : `46` sauté, `47` s'arrêtait sur son garde-fou et emportait
# la chaîne. Trouvé à l'audit du 6 septembre, pas à l'exécution : le CSV est
# présent, la branche n'a jamais été prise. *Une étape conditionnelle rend
# conditionnel tout ce qui lit sa sortie, et cela ne se voit pas tant que la
# condition est vraie.*
if [ -f "$RACINE/extraction/hac/hac_filiation.csv" ]; then
    etape "47 — circo de la mère, quand les voisins se taisent"
    $PSQL -v etape=47 -f "$ICI/circo_1986_2012.sql"
else
    echo "  46 sauté, donc 47 aussi : il lit la table hac_filiation." >&2
fi

# 40 EN DERNIER, et c'est un déplacement du 20 août 2026.
#
# Il comble les trous de la couche circo par l'unanimité des voisins de canton.
# C'est une réponse par PROCURATION : elle ne vaut que là où une réponse plus
# directe manque. `46` répond mieux quand il le peut — il tient de HAC le nom
# de la mère — donc il doit passer AVANT et `40` ramasser ce qui reste.
#
# Placé avant, `40` comblait d'abord, et le garde-fou 4 de `46` (« rien sur une
# période déjà occupée ») empêchait ensuite la meilleure source de s'exprimer.
# Il manquait en outre tout ce que `46` venait d'ouvrir.
etape "40 — trous de la couche circo (après 46 : voir le commentaire)"
$PSQL -v etape=40 -f "$ICI/circo_1986_2012.sql"

# ============================================================================
# LES ÉTAPES TARDIVES — ajoutées le 6 septembre 2026
# ============================================================================
# Tout ce qui suit a été écrit entre le 22 août et le 6 septembre 2026 et
# JOUÉ À LA MAIN, un fichier à la fois. Ce script s'arrêtait à `40_scission`,
# et `sql/CHAINE.md` § 1 c tenait la liste sous le titre « APPELÉS PAR AUCUN
# SCRIPT — à jouer à la main, dans cet ordre ». Tant que cette liste était la
# procédure, **le prochain `rebuild.sh` effaçait les deux jalons, les deux
# reports, le registre des actes, la trame ANR et toute la Seine** — et rien
# n'aurait échoué : la base se serait reconstruite, plus petite, en silence.
#
# L'ordre ci-dessous est celui de `CHAINE.md` § 1 c, complété des six fichiers
# écrits après lui (`87` à `91`, et `84`) et de leurs dépendances mesurées dans
# leurs propres garde-fous, pas déduites de leur numéro :
#
#   88 exige 68 et 87        (son § 1 le dit et lève une EXCEPTION)
#   89 exige anr_commune ET atom_geom_anr, donc 82
#   90 exige 57 (l'unité L7501@1848) et les onze annexées de 89
#   91 exige les circos parisiennes de 1863 (55), les annexées (89) et 1954 (68)
#   105 exige c15_composition (64) et atom_geom_anr (82) ; 64 n'exige rien
#   106 exige 64, 82, creation_trace (15) et la Meurthe rendue au 54 (39)
#   84 exige 82 — « PRÉREQUIS : jouer sql/anr.sql § 82 avant celui-ci »
#
# `-1` là où le fichier le demande, et nulle part ailleurs : `38`, `39`, `92`
# et `84` ouvrent leur propre transaction et échouent sous `-1`.
#
# NE SONT PAS ICI, et ce n'est pas un oubli :
#   `73`, `78`, `80`, `83`, `86` et les `diag_*` — lecture seule (§ 2 de
#   CHAINE.md) ; ils s'appellent à la demande et allongeraient la chaîne sans
#   rien y écrire.
#   `trous_reports.sql § 85` — il rend à `38` la fenêtre 1982-1999 que `79`
#   occupe, et ce conflit n'existe QUE parce que `79` a été joué après `38`
#   hors de toute chaîne. Ici `38` passe en ligne 259 et `79` bien plus bas :
#   le § 5 de `79` n'écrit que sur une fenêtre entièrement libre, donc il
#   écarte ces six atomes de lui-même. **Si un passage complet de ce script
#   laisse `85` avec quelque chose à faire, c'est l'ordre qui est faux, pas
#   `85`** — et c'est la recette de cette section.

# --- Paris, 1848 ------------------------------------------------------------
# Avant les jalons : `90` viendra plus bas lever la limite que celui-ci déclare
# (« nous ne posons que sa part parisienne »), et il exige l'unité L7501@1848.
etape "57 — Paris 1848-1852 : le département EST la circonscription"
$PSQL -1 -v appliquer=1 -v etape=57 -f "$ICI/paris.sql"

# --- le jalon de 1968 -------------------------------------------------------
# `58` dépose et résout sans écrire dans `membership` ; `59` pose. La méthode
# de `20` : mesurer, noter, écrire ensuite.
etape "58 — recensement de 1968 : dépôt et résolution"
$PSQL -v etape=58 -f "$ICI/recensements.sql"

etape "59 — JALON 1968 : 32 659 rattachements, 2 899 cantons"
$PSQL -1 -v etape=59 -f "$ICI/recensements.sql"

# Forbach-II n'est ni dans TRF-GIS ni dans le COG — les deux seules sources de
# `unit`. Il est invisible par construction, et `59` le délègue explicitement.
etape "60 — Forbach-II, le canton que 59 délègue"
$PSQL -1 -v etape=60 -f "$ICI/recensements.sql"

# --- le jalon de 1954 -------------------------------------------------------
# `65` et `69` sont en lecture seule mais ne sont PAS des diagnostics : ils
# écrivent deux CSV dont `66` et `68` se servent. Les sauter ne casse rien
# tout de suite — c'est bien le problème.
etape "65 — noms des communes vivantes en 1954 (produit noms_1954.csv)"
$PSQL -v etape=65 -f "$ICI/recensements.sql"

etape "66 — recensement de 1954 : dépôt et résolution"
$PSQL -v etape=66 -f "$ICI/recensements.sql"

etape "69 — le pont Seine / Seine-et-Oise (produit le CSV de correspondance)"
$PSQL -v etape=69 -f "$ICI/recensements.sql"

etape "67 — les trois cantons créés entre 1940 et 1954"
$PSQL -1 -v etape=67 -f "$ICI/recensements.sql"

etape "68 — JALON 1954 : 30 035 atomes, 2 946 cantons"
$PSQL -1 -v etape=68 -f "$ICI/recensements.sql"

# 87 juste après 68, et 88 juste après 87 : quatre noms que l'extraction du
# fascicule n'a pas su apparier (`Choisy-ic-Roi`, `Nolsy-ie-Sec`, `SCEAUX` en
# capitales, `Vitejuit`). `88` lève une EXCEPTION si le jalon ne les porte pas.
etape "87 — quatre communes de la Seine rendues au jalon cantonal de 1954"
$PSQL -1 -v appliquer=1 -v etape=87 -f "$ICI/seine_idf.sql"

etape "88 — la banlieue de la Seine entre dans la couche circo, 1945-1967"
$PSQL -1 -v appliquer=1 -v etape=88 -f "$ICI/seine_idf.sql"

# `96` APRÈS les deux jalons et la Seine, AVANT le registre et les reports :
# `79`, `81`, `93` et `95` lisent les jalons dans `membership`, et c'est la
# lecture corrigée qu'ils doivent reporter. Écrit le 23 septembre 2026, sur
# Lamastre (lue « 3 19 » en 1954) et les 804 lectures de 1968 que 1954 et
# 1999 contredisent ensemble.
etape "96 — les jalons de 1954 et 1968 jugés par la géométrie"
$PSQL -1 -v appliquer=1 -v etape=96 -f "$ICI/recensements.sql"

# --- le registre des actes, puis les salves ---------------------------------
# `72` charge huit CSV par \copy relatifs à la RACINE — le `cd` du haut de ce
# script y pourvoit. `74` à `77` lisent le registre qu'il pose.
etape "72 — registre des 343 décrets cantonaux"
$PSQL -v etape=72 -f "$ICI/cantons.sql"

etape "74 — Yvelines 1968 : le fascicule manque, la date d'effet est un FAIT"
$PSQL -v etape=74 -f "$ICI/seine_idf.sql"

etape "75 — compositions de 1973 et 1982 (première date conventionnelle)"
$PSQL -1 -v etape=75 -f "$ICI/cantons.sql"

etape "76 — la longue traîne des salves, même convention"
$PSQL -1 -v etape=76 -f "$ICI/cantons.sql"

etape "77 — 66 transferts de commune, dates INSEE : des faits, pas une règle"
$PSQL -1 -v etape=77 -f "$ICI/cantons.sql"

# --- les deux reports -------------------------------------------------------
# `79` APRÈS `77`, jamais avant : il ne pose que sur une fenêtre libre, et les
# faits doivent avoir pris leur place d'abord. `81` après `79`, qu'il prend
# pour témoin.
etape "79 — REPORT ARRIÈRE depuis 1999"
$PSQL -1 -v etape=79 -f "$ICI/trous_reports.sql"

etape "81 — REPORT AVANT depuis 1968 (79 pour témoin)"
$PSQL -1 -v etape=81 -f "$ICI/trous_reports.sql"

# `93` ne dépend ni de `79` ni de `81` — il vit sous 1954, où aucun des deux ne
# descend. Il est placé ici parce que c'est le troisième report et qu'on les lit
# ensemble, pas parce qu'un ordre l'impose. Ses vrais prérequis sont `67` et
# `68`, joués plus haut.
etape "93 — 1941-1953, entre deux bouts attestés"
$PSQL -1 -v etape=93 -f "$ICI/trous_reports.sql"

# `95` APRÈS `79` ET `81`, et c'est un ordre imposé, pas une commodité : il
# comble les trous ENTRE leurs deux reports, par l'accord du canton qui ferme
# le trou à gauche et de celui qui l'ouvre à droite. Joué avant eux, il ne
# trouverait aucun bout. Écrit le 23 septembre 2026.
etape "95 — 1969-1998, entre deux bouts attestés"
$PSQL -1 -v etape=95 -f "$ICI/trous_reports.sql"

# `97` APRÈS `93` — c'est `93` qui borne par la gauche le trou 1955-1967 ;
# sans lui, les deux fenêtres se confondent. Il lit `cantons/annexe_vii.csv`
# par un \copy relatif à la RACINE. Écrit le 23 septembre 2026.
etape "97 — 1941-1967, entre deux bouts attestés"
$PSQL -1 -v etape=97 -f "$ICI/trous_reports.sql"

# --- la trame communale historique ANR --------------------------------------
# Quatrième prérequis qui ne vivait qu'en commentaire, après `noms_geofla`, les
# tables parisiennes, `geofla_canton` et les lots d'outre-mer : `anr_commune`
# est chargée par un `ogr2ogr` écrit dans l'en-tête de `82` et dans
# `sql/JOUER_82.md`, et par aucun script. `rebuild.sh` fait DROP SCHEMA : elle
# part avec le reste.
#
# 550 Mo, 34 millions de sommets, de dix minutes à une demi-heure. C'est
# l'étape la plus longue de la chaîne — `SPATIAL_INDEX=NONE` est le gros gain,
# `82` ne faisant AUCUN prédicat spatial sur cette table.
ANR_GPKG="$RACINE/sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg"
if [ -f "$ANR_GPKG" ] && [ -f "$RACINE/build/anr_variantes.csv" ]; then
    etape "ANR — la couche geometries_only_processed (prérequis de 82)"
    echo "  550 Mo : compter dix minutes à une demi-heure."
    ogr2ogr -f PostgreSQL "PG:$PG_DSN" "$ANR_GPKG" geometries_only_processed \
        -nln histgis.anr_commune -nlt MULTIPOLYGON \
        -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite \
        -lco SPATIAL_INDEX=NONE -lco UNLOGGED=YES \
        --config PG_USE_COPY YES -gt 65536
    # Chargée UNLOGGED pour la vitesse, puis passée en LOGGED : sinon un arrêt
    # brutal de PostgreSQL la vide, et `export_web.py` y lit les noms d'époque.
    $PSQL -c "ALTER TABLE histgis.anr_commune SET LOGGED"
    echo "  chargé : histgis.anr_commune"

    etape "82 — trame ANR datée, à CÔTÉ de atom_geom et non à sa place"
    $PSQL -1 -v variantes="$RACINE/build/anr_variantes.csv" -v etape=82 -f "$ICI/anr.sql"

    # --- la Seine avant 1870 ------------------------------------------------
    # Les trois exigent `atom_geom_anr` : les onze communes annexées à Paris en
    # 1860 n'ont AUCUNE géométrie ailleurs, et le critère de pose de `90` est
    # « l'atome a un polygone ANR couvrant la date ». Sans ANR, `carte_partition`
    # les dessinerait quand même par le repli GEOFLA — avec leur forme de 2011.
    # Une commune de 1929 dessinée en 1848 n'est pas une approximation.
    etape "89 — les onze communes que Paris a mangées en 1860"
    $PSQL -1 -v appliquer=1 -v etape=89 -f "$ICI/seine_idf.sql"

    # Ajoutés le 3 octobre 2026. `100` comble le sol du Perreux, sans
    # propriétaire dans ANR avant 1860, en le rendant à Nogent ; `101` prolonge
    # le sol des annexées jusqu'à la fin de la division 1857-1863. Tous deux
    # écrivent dans `atom_geom_anr`, donc après `82`/`89` ; `101` AVANT `91`,
    # qui borne les rattachements par la vie ANR de l'atome.
    etape "100 — le sol du Perreux rendu à Nogent avant 1860"
    $PSQL -1 -v appliquer=1 -v etape=100 -f "$ICI/seine_idf.sql"

    etape "101 — les annexées jusqu'à la fin de la division 1857-1863"
    $PSQL -1 -v appliquer=1 -v etape=101 -f "$ICI/seine_idf.sql"

    # `90` et `91` ICI, et non après `104` : `102` calcule le lambeau contre
    # les atomes de la Seine VIVANTS sur [1860,1863), et ce sont les
    # rattachements de `91` qui les font vivre. Joués après lui, `102` ne
    # trouvait aucun lambeau et `118` refusait — rebuild du 19 octobre 2026.
    # `102` avait été joué à la main le 3 octobre, `91` déjà en place.
    # Ni `90` ni `91` ne lisent ce que posent `102`, `118`, `103`, `119`, `104`.
    etape "90 — la Seine de 1848 : la limite déclarée par 57 est levée"
    $PSQL -1 -v appliquer=1 -v etape=90 -f "$ICI/seine_idf.sql"

    etape "91 — la banlieue de la Seine, 1815-1870 (planches Gaudillère)"
    $PSQL -1 -v appliquer=1 -v etape=91 -f "$ICI/seine_idf.sql"

    etape "102 — les lambeaux pris par Paris en 1860 (bois de Boulogne, Ternes)"
    $PSQL -1 -v appliquer=1 -v etape=102 -f "$ICI/seine_idf.sql"

    etape "104 — les cantons de banlieue de la Seine prolongés de 1955 à 1967 (hypothèse)"
    $PSQL -1 -v appliquer=1 -v etape=104 -f "$ICI/seine_idf.sql"

    # --- l'Yonne avant 1870 -------------------------------------------------
    # Ajoutés le 4 octobre 2026. `64` dépose la composition cantonale des
    # découpages 1815-1870 lue dans Gaudillère (`c15_composition`) et n'écrit
    # rien d'autre ; il n'était appelé par aucun script, et un rebuild l'avait
    # emporté sans que rien ne le signale. `105` pose
    # l'Yonne de 1815 à 1870 sur cette table, bornée par la vie ANR de chaque
    # atome — d'où sa place après `82`. Son § 8 lit `84`, qui passe plus bas :
    # sur une base reconstruite il s'abstient, et le dit.
    etape "64 — les découpages 1815-1870 de Gaudillère (c15_composition)"
    $PSQL -v etape=64 -f "$ICI/avant_1945.sql"

    etape "105 — l'Yonne, 1815-1870 : cantons et circonscriptions"
    $PSQL -1 -v appliquer=1 -v etape=105 -f "$ICI/avant_1945.sql"

    # Ajouté le 4 octobre 2026. `106` est `105` généralisé : les
    # circonscriptions 1815-1870 de `c15_composition`, un département par
    # appel, sur les atomes de 1870. Il exige `64`, `82` et `creation_trace`
    # (`15`), et lit la Meurthe dans le 54, donc après `39`. Refuse 75 (`87` à
    # `91`), 89 (`105`) et 57 (pas de trame française de 1870 en base).
    # Le 84 est dans la liste : sans lui, la carte de la Drôme d'avant 1870
    # absorbe l'Enclave des Papes (+127 km² à Vinsobres, par comblement).
    # Journal par département dans build/p106_NN.log.
    # Seconde série de photos (4 octobre 2026) : 01-11, 13-20, 64-73, 83.
    # Le 12 (Aveyron), dans `c15_composition` et en base de travail, manquait
    # à la liste : `168` (Sébrazac) ne trouvait pas ses circonscriptions et la
    # chaîne s'arrêtait là. Ajouté le 19 décembre 2026.
    for d in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 \
             21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 \
             41 42 43 44 45 46 47 48 49 50 51 52 53 55 56 58 59 60 61 62 63 \
             64 65 66 67 68 69 70 71 72 73 83 \
             99 74 76 77 78 79 80 81 82 84 85 86 87 88; do
        etape "106 — circonscriptions 1815-1870, département $d"
        $PSQL -P pager=off -1 -v appliquer=1 -v dep="$d" \
              -v etape=106 -f "$ICI/avant_1945.sql" > "$RACINE/build/p106_$d.log" 2>&1 \
            || { echo "  106 refusé sur $d — voir build/p106_$d.log" >&2; exit 1; }
    done

    # Ajouté le 6 octobre 2026. `107` pose les CANTONS 1815-1870 que `106` ne
    # pose pas : le canton de 1870 remonté à 1815, sauf les exceptions de
    # l'atlas (cantons pas encore créés ou pas encore scindés). France
    # entière en un appel ; mêmes prérequis que `106`. Exclut 75, 89, 57.
    etape "107 — cantons 1815-1870, France entière"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=107 -f "$ICI/avant_1945.sql" > "$RACINE/build/p107.log" 2>&1 \
        || { echo "  107 refusé — voir build/p107.log" >&2; exit 1; }

    # Ajouté le 10 octobre 2026. `108` inscrit ce que la découpe d'Aurillac, de
    # Falaise et de Saint-Flour a montré (cartes/a_inscrire_en_base.md, n° 97,
    # 103, 104) : Falaise-Nord et -Sud rétablis de 1815 à 1941, les quatre
    # cantons d'Aurillac de 1973 à 1985, les fractions en continu. APRÈS `107`
    # (il corrige des appartenances que `107` pose) et AVANT `98` (qui juge les
    # villes sur les appartenances de leurs fractions).
    etape "108 — Aurillac, Falaise, Saint-Flour : cantons corrigés par la découpe"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=108 -f "$ICI/villes.sql" > "$RACINE/build/p108.log" 2>&1 \
        || { echo "  108 refusé — voir build/p108.log" >&2; exit 1; }

    # Ajouté le 10 octobre 2026. `109` inscrit l'entrée n° 77 de
    # cartes/a_inscrire_en_base.md : Angoulême en deux fractions de 1941 à
    # 1982 (l'atome entier quitte Angoulême-2 en 1968-1973), noms de 1973 et
    # de 1982. Même place que `108` : après `107`, avant `98`.
    etape "109 — Angoulême : deux fractions de 1941 à 1982"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=109 -f "$ICI/villes.sql" > "$RACINE/build/p109.log" 2>&1 \
        || { echo "  109 refusé — voir build/p109.log" >&2; exit 1; }

    # Ajouté le 11 octobre 2026. `112` inscrit un premier lot de 25 entrées de
    # cartes/a_inscrire_en_base.md : les villes dont les fractions existent
    # mais commencent à la date du COG (1982 à 1998) au lieu de celle du
    # décret. Ne crée ni unité ni atome. Même place que `108` et `109`.
    etape "112 — villes : la date du décret à la place de celle du COG"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=112 -f "$ICI/villes.sql" > "$RACINE/build/p112.log" 2>&1 \
        || { echo "  112 refusé — voir build/p112.log" >&2; exit 1; }

    # Ajouté le 13 octobre 2026. `114` inscrit le deuxième lot (38 entrées) :
    # fractions oubliées ou rangées sous un autre canton, trous comblés,
    # Rennes 1815-1941, Aubagne au 2004-03-21. Ne crée ni unité ni atome.
    # Après `112` (Lamécourt, Sedan-Est), avant `98`.
    etape "114 — villes : deuxième lot de a_inscrire_en_base.md"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=114 -f "$ICI/villes.sql" > "$RACINE/build/p114.log" 2>&1 \
        || { echo "  114 refusé — voir build/p114.log" >&2; exit 1; }

    # Ajouté le 13 octobre 2026. `115` inscrit les régimes de 1973 que l'on
    # croyait sans unité (Antibes, Cannes, Manosque, Chambéry, Bourg, Gap,
    # Sarcelles, Montluçon-Nord, Caen-Nord) sous l'unité du régime suivant.
    etape "115 — villes : les régimes portés par l'unité suivante"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=115 -f "$ICI/villes.sql" > "$RACINE/build/p115.log" 2>&1 \
        || { echo "  115 refusé — voir build/p115.log" >&2; exit 1; }

    # Ajouté le 13 octobre 2026. `116` couvre le trou de 1941 pour les
    # fractions de 61 villes (même régime en 1940 et à la reprise, ou fin de
    # régime connue), et Moulins de 1941 à 1985.
    etape "116 — villes : les fractions de 1941 à la reprise de leur régime"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=116 -f "$ICI/villes.sql" > "$RACINE/build/p116.log" 2>&1 \
        || { echo "  116 refusé — voir build/p116.log" >&2; exit 1; }

    # Ajouté le 13 octobre 2026. `117` crée ce que 114 à 116 ne pouvaient pas :
    # la fraction de Caen-V (1973), les unités C17-Rochefort (avant 1852) et
    # C01-Bourg-Couronne (1982-1985), et passe les fractions de La Rochelle de
    # l'atome de Laleu à celui de La Rochelle.
    etape "117 — créations : Caen-V, Rochefort, Bourg-Couronne ; La Rochelle"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=117 -f "$ICI/villes.sql" > "$RACINE/build/p117.log" 2>&1 \
        || { echo "  117 refusé — voir build/p117.log" >&2; exit 1; }

    # Ajouté le 23 octobre 2026. `124` inscrit le quatrième lot (entrées 111 à
    # 128) : fractions de ville sur le régime du décret (Vierzon, Brive,
    # Montbéliard, Valence, Toulouse…), fantômes du COG de 1968 dans Lannion,
    # Toulouse-XIII de 1973 à 1998, 46 noms. Ne crée ni unité ni atome. Après
    # `117`, avant `98`.
    etape "124 — villes : quatrième lot de a_inscrire_en_base.md"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=124 -f "$ICI/villes.sql" > "$RACINE/build/p124.log" 2>&1 \
        || { echo "  124 refusé — voir build/p124.log" >&2; exit 1; }

    # Ajouté le 8 décembre 2026. `175` : Villejuif, Fontenay-sous-Bois et
    # Vincennes sous le décret 76-77 (1976-1985) ; crée l'unité
    # C94-Vincennes-Fontenay-Sud et cinq fractions. AVANT `98`, comme `117` :
    # les ancres de `98` référencent ces fractions (clé étrangère vers `atom`).
    # Ne dépend pas de `144` (1985-1994).
    etape "175 — Val-de-Marne 1976-1985 : Villejuif, Fontenay, Vincennes"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=175 -f "$ICI/villes.sql" > "$RACINE/build/p175.log" 2>&1 \
        || { echo "  175 refusé — voir build/p175.log" >&2; exit 1; }

    # Ajouté le 9 décembre 2026. `181` : les unités et fractions dont `179` et
    # `180` ont besoin (C52-Saint-Dizier-Est, C54-Vandoeuvre-les-Nancy,
    # 31223#C52-Saint-Dizier-Est, 33527#9403). AVANT `98` : ses ancres les
    # référencent. `179` et `180` eux-mêmes passent en fin de chaîne.
    etape "181 — unités et fractions de 179-180"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=181 -f "$ICI/villes.sql" > "$RACINE/build/p181.log" 2>&1 \
        || { echo "  181 refusé — voir build/p181.log" >&2; exit 1; }

    # Ajouté le 12 décembre 2026. `189`, premier passage : les huit fractions
    # de circonscription de Marseille 1958-1986 (`21387#58-1` à `#58-8`) et les
    # six unités marseillaises de 1958. AVANT `98` : ses ancres les référencent.
    # Les rattachements attendent `113` (second passage, en fin de chaîne).
    etape "189 — Marseille 1958-1986 : fractions et unités (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=189 -f "$ICI/marseille.sql" > "$RACINE/build/p189a.log" 2>&1 \
        || { echo "  189 refusé — voir build/p189a.log" >&2; exit 1; }

    # Ajouté le 12 décembre 2026. `190` : les huit fractions de circonscription
    # de Marseille 1986-2012 (`21387#86-1` à `#86-8`), leurs rattachements, et
    # le retrait des neuf rattachements d'arrondissement entier posés par `28`.
    # AVANT `98` : ses ancres les référencent. Un seul passage : les unités
    # `13-0k@1986` viennent de `28`.
    etape "190 — Marseille 1986-2012 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=190 -f "$ICI/marseille.sql" > "$RACINE/build/p190.log" 2>&1 \
        || { echo "  190 refusé — voir build/p190.log" >&2; exit 1; }

    # Ajouté le 12 décembre 2026. `191` : les sept fractions de circonscription
    # de Marseille en 2012 (`21387#12-1` à `#12-7`), leurs rattachements, et le
    # retrait des onze rattachements d'arrondissement entier posés par `27`.
    # AVANT `98` : ses ancres les référencent. Un seul passage : les unités
    # `13-0k@2009` viennent de `27`.
    etape "191 — Marseille 2012 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=191 -f "$ICI/marseille.sql" > "$RACINE/build/p191.log" 2>&1 \
        || { echo "  191 refusé — voir build/p191.log" >&2; exit 1; }

    # Ajouté le 13 décembre 2026. `193` : les deux fractions de circonscription
    # d'Aix-en-Provence en 2012 (`320#12-11`, `320#12-14`), qui partagent le
    # canton Nord-Est entre 11e et 14e (ordonnance 2009-935), leurs
    # rattachements, et le retrait des rattachements de `320#1302` et
    # `320#1347` posés par `27` sur la même fenêtre. AVANT `98` : ses ancres les
    # référencent. Un seul passage : les unités `13-1k@2009` viennent de `27`.
    etape "193 — Aix-en-Provence 2012 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=193 -f "$ICI/marseille.sql" > "$RACINE/build/p193.log" 2>&1 \
        || { echo "  193 refusé — voir build/p193.log" >&2; exit 1; }

    # Ajouté le 15 décembre 2026. `199` : les quatre circonscriptions de
    # Marseille de 1876 à 1885 (`21387#76-1` à `#76-4`, Gaudillère : le 5e canton
    # partagé entre Marseille-3 et -4), les unités U1304@1876 et U1306@1876, et
    # le retrait du rattachement de Marseille entière à U1380@1876. AVANT `98` :
    # ses ancres les référencent. Un seul passage : U1305@1876 et U1307@1876
    # viennent de la construction de base.
    etape "199 — Marseille 1876-1885 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=199 -f "$ICI/marseille.sql" > "$RACINE/build/p199.log" 2>&1 \
        || { echo "  199 refusé — voir build/p199.log" >&2; exit 1; }

    # Ajouté le 15 décembre 2026. `200` : les cinq circonscriptions de
    # Marseille de 1889 à 1902 (`21387#89-1` à `#89-5`, Gaudillère : le 5e canton
    # partagé entre Marseille-2 et -3), les unités U1304@1889 à U1306@1889, et le
    # retrait du rattachement de Marseille entière à U1380@1889. AVANT `98`.
    etape "200 — Marseille 1889-1902 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=200 -f "$ICI/marseille.sql" > "$RACINE/build/p200.log" 2>&1 \
        || { echo "  200 refusé — voir build/p200.log" >&2; exit 1; }

    # Ajouté le 15 décembre 2026. `201` : les six circonscriptions de
    # Marseille de 1902 à 1919 (`21387#02-1` à `#02-6`, Gaudillère : huit cantons
    # partagés), les unités U1304, U1305, U1306 et U1308@1902, et le retrait du
    # rattachement de Marseille entière à U1380@1902. AVANT `98`.
    etape "201 — Marseille 1902-1919 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=201 -f "$ICI/marseille.sql" > "$RACINE/build/p201.log" 2>&1 \
        || { echo "  201 refusé — voir build/p201.log" >&2; exit 1; }

    # Ajouté le 16 décembre 2026. `202` : les huit circonscriptions de
    # Marseille de 1928 à 1940 (`21387#28-1` à `#28-8`, Gaudillère : onze cantons
    # partagés), les unités U1304 à U1307 et U1310@1928, et le retrait du
    # rattachement de Marseille entière à U1380@1928. AVANT `98`.
    etape "202 — Marseille 1928-1940 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=202 -f "$ICI/marseille.sql" > "$RACINE/build/p202.log" 2>&1 \
        || { echo "  202 refusé — voir build/p202.log" >&2; exit 1; }

    # Ajouté le 17 décembre 2026. `203` : les deux circonscriptions de Lyon de
    # 1852 à 1863 (`20464#52-1`, `#52-2`, Gaudillère p. 521-522 : le 2e canton
    # partagé par les rues Chenavard, de Brest, Zola), leurs rattachements, et le
    # retrait des rattachements de circo des fractions cantonales `20464#69..`
    # sur la fenêtre. AVANT `98` : les ancres des lignes `69123-c52-*` les
    # référencent.
    etape "203 — Lyon 1852-1863 : fractions et rattachements (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=203 -f "$ICI/lyon.sql" > "$RACINE/build/p203.log" 2>&1 \
        || { echo "  203 refusé — voir build/p203.log" >&2; exit 1; }

    # Ajouté le 17 décembre 2026. `204` : Lyon de 1815 à 1973 (a_inscrire
    # n° 279, points 1 à 5) — Vaise, La Croix-Rousse (deux fractions, 3e et 4e
    # cantons) et La Guillotière avant 1852 sur leurs polygones ANR ; Lyon-7 et
    # Lyon-8 à partir de 1854 et 1862 ; canton de La Guillotière 1843-1854
    # (`20464#43-G` après l'annexion) ; `20464#6933` du 22 juin 1854 au 10 avril
    # 1914, date portée à toutes les fractions ; Lyon-1, 5, 10 de 1941 à 1973 et
    # Lyon-13 (`20464#64-13`) ; circonscriptions 1831-1848 (69-02 et 69-03@1831
    # créées). APRÈS `203` (il modifie des lignes que `203` a laissées), AVANT
    # `98` (ancres de `#43-G` et `#64-13`). Lit deux CSV de
    # `circo/` (lyon_annexees_1790_1852.csv, lyon_croix_rousse_1801.csv).
    etape "204 — Lyon 1815-1973 : annexées, cantons, circos 1831 (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=204 -f "$ICI/lyon.sql" > "$RACINE/build/p204.log" 2>&1 \
        || { echo "  204 refusé — voir build/p204.log" >&2; exit 1; }

    # `205` (Lyon 1973-1999) : déplacé en fin de chaîne le 19 décembre 2026,
    # après `161` et le second passage de `204`. Voir plus bas.

    # Ajouté le 17 décembre 2026. `206` : Lyon, circonscriptions 1986-2012 par
    # quatre fractions de la commune (`20464#86-1` à `#86-4`, modèle de `190`),
    # les rattachements des arrondissements entiers retirés sur la période.
    # AVANT `98` (les ancres des fractions sont dans le CSV).
    etape "206 — Lyon : circonscriptions 1986-2012 (fractions 20464#86-k)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=206 -f "$ICI/lyon.sql" > "$RACINE/build/p206.log" 2>&1 \
        || { echo "  206 refusé — voir build/p206.log" >&2; exit 1; }

    # Ajouté le 18 décembre 2026. `207` : Lyon, circonscriptions 1863-1869 et
    # 1869-1870 canton par canton (Gaudillère p. 522-523) ; 8 rattachements
    # changent d'unité, `69-02@1869` est créée. APRÈS `204`.
    etape "207 — Lyon : circonscriptions 1863-1870"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=207 -f "$ICI/lyon.sql" > "$RACINE/build/p207.log" 2>&1 \
        || { echo "  207 refusé — voir build/p207.log" >&2; exit 1; }

    # Ajouté le 19 décembre 2026. `208` : « Paris 1e à 3e circonscription
    # (1945-1958) » renommées « Seine », comme les 4e à 6e de `88` : une seule
    # série départementale. Noms seulement. APRÈS `55` et `88`.
    etape "208 — Seine 1945-1958 : circonscriptions 1 à 3 renommées"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=208 -f "$ICI/seine_idf.sql" > "$RACINE/build/p208.log" 2>&1 \
        || { echo "  208 refusé — voir build/p208.log" >&2; exit 1; }

    # Ajouté le 13 décembre 2026. `194` : les vingt cantons de Marseille de
    # 1973 (décret 73-812) — unités provisoires `C13-Marseille-I` à `-XX`,
    # fractions `21387#73-*`, rattachements 1973-09-23 – 1982-03-14 — et
    # Allauch / Plan-de-Cuques de `1324` à `1335` (1973-1992). AVANT `98` : ses
    # ancres référencent les fractions.
    etape "194 — Marseille 1973-1982 : vingt cantons et Allauch (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=194 -f "$ICI/marseille.sql" > "$RACINE/build/p194.log" 2>&1 \
        || { echo "  194 refusé — voir build/p194.log" >&2; exit 1; }

    # Ajouté le 13 décembre 2026. `195` : les vingt-deux cantons de Marseille
    # de 1982 (décret 82-119) — les unités de `194` qui passent 1982, quatre
    # unités XIV-A, XIV-B, XX-A, XX-B et leurs fractions `21387#82-*`,
    # rattachements 1982-03-14 – 2004-03-21 — et `1399` qui ne commence plus
    # qu'en 2004. APRÈS `194`, AVANT `98`.
    etape "195 — Marseille 1982-2004 : vingt-deux cantons (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=195 -f "$ICI/marseille.sql" > "$RACINE/build/p195.log" 2>&1 \
        || { echo "  195 refusé — voir build/p195.log" >&2; exit 1; }

    # Ajouté le 13 décembre 2026. `196` : les vingt-cinq cantons de Marseille
    # de 2004 (décret 2003-156) — unités `C13-Marseille-<nom>`, fractions
    # `21387#04-<code INSEE>`, rattachements 2004-03-21 – 2013-01-01 — et
    # `1399` retiré de la période (gardé dans la trace). APRÈS `195`, AVANT `98`.
    etape "196 — Marseille 2004-2013 : vingt-cinq cantons (avant 98)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=196 -f "$ICI/marseille.sql" > "$RACINE/build/p196.log" 2>&1 \
        || { echo "  196 refusé — voir build/p196.log" >&2; exit 1; }

    # --- les villes multicantonales -----------------------------------------
    # Cinquième prérequis hors chaîne, découvert le 23 septembre 2026 :
    # `iris_ville` — 4 219 IRIS, la trame d'accrochage des 119 villes à
    # découper — était chargée par `cartes/recupere_iris.py` et par rien
    # d'autre. `rebuild.sh` l'avait emportée, `RESTE_A_FAIRE.md` § 2 la
    # déclarait toujours « acquise et en base », et elle n'a pas de table de
    # trace : RIEN ne pouvait signaler son absence. Rechargée depuis le
    # GeoJSON du 14 août, sans retoucher au WFS de l'IGN.
    IRIS_JSON="$RACINE/cartes/sorties/iris_villes.geojson"
    if [ -f "$IRIS_JSON" ]; then
        etape "iris_ville — trame d'accrochage des 119 villes (prérequis de 98)"
        python3 - "$IRIS_JSON" <<'PY'
import importlib.util, json, sys
s = importlib.util.spec_from_file_location("ri", "cartes/recupere_iris.py")
ri = importlib.util.module_from_spec(s); s.loader.exec_module(ri)
ri.charger(json.loads(open(sys.argv[1]).read())["features"])
PY

        # `101` AVANT `98` : il pose les fractions de quartier de Paris, que
        # les ancres de `98` référencent (3 octobre 2026).
        if [ -f "$ICI/paris.sql" ]; then
            etape "101 — Paris : les fractions de quartier (prérequis de 98)"
            $PSQL -1 -v appliquer=1 -v etape=101 -f "$ICI/paris.sql"
        fi

        # `216` § 0 AVANT `98` (20 décembre 2026) : les fractions que `216`
        # crée (Sarcelles, Argenteuil, Versailles 1964, Joué 1982) portent
        # des ancres de `98`. Le reste de `216` joue à sa place, plus loin.
        etape "216 § 0 — fractions de 1964-1985 créées par 216 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=216 -f "$ICI/cantons.sql" > "$RACINE/build/p216_atomes.log" 2>&1 \
            || { echo "  216 § 0 refusé — voir build/p216_atomes.log" >&2; exit 1; }

        # `217` § 0 AVANT `98` (20 décembre 2026, nuit) : les fractions de
        # circonscription de Bordeaux, Montpellier et Clermont-Ferrand portent
        # des ancres de `98`. Le reste de `217` joue après `215`.
        etape "217 § 0 — fractions de circonscription des villes coupées (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=217 -f "$ICI/trous_reports.sql" > "$RACINE/build/p217_atomes.log" 2>&1 \
            || { echo "  217 § 0 refusé — voir build/p217_atomes.log" >&2; exit 1; }

        # `237` § 0 AVANT `98` : la rive droite de Bordeaux (4923#3319) porte une ancre.
        etape "237 § 0 — fraction de la rive droite de Bordeaux (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=237 -f "$ICI/villes.sql" > "$RACINE/build/p237_atomes.log" 2>&1 \
            || { echo "  237 § 0 refusé — voir build/p237_atomes.log" >&2; exit 1; }

        # `243` § 0 AVANT `98` : Metz, Strasbourg, Saint-Priest et quinze quartiers de
        # Paris partagés en 2012 ; leurs fractions portent des ancres.
        etape "243 § 0 — fractions de circonscription de 2012 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=243 -f "$ICI/circo_1986_2012.sql" > "$RACINE/build/p243_atomes.log" 2>&1 \
            || { echo "  243 § 0 refusé — voir build/p243_atomes.log" >&2; exit 1; }

        # `257` § 0 AVANT `98` : les quatre fractions de circonscription de Bordeaux
        # en 1928-1940 portent des ancres.
        etape "257 § 0 — fractions de circonscription de Bordeaux 1928 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=257 -f "$ICI/avant_1945.sql" > "$RACINE/build/p257_atomes.log" 2>&1 \
            || { echo "  257 § 0 refusé — voir build/p257_atomes.log" >&2; exit 1; }

        # `260` § 0 AVANT `98` : les trois fractions de circonscription de Saint-Étienne
        # en 1928-1940 portent des ancres.
        etape "260 § 0 — fractions de circonscription de Saint-Étienne 1928 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=260 -f "$ICI/avant_1945.sql" > "$RACINE/build/p260_atomes.log" 2>&1 \
            || { echo "  260 § 0 refusé — voir build/p260_atomes.log" >&2; exit 1; }

        # `285` § 0 AVANT `98` : les deux fractions de circonscription du Havre
        # en 1928-1940 portent des ancres.
        etape "285 § 0 — fractions de circonscription du Havre 1928 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=285 -f "$ICI/avant_1945.sql" > "$RACINE/build/p285_atomes.log" 2>&1 \
            || { echo "  285 § 0 refusé — voir build/p285_atomes.log" >&2; exit 1; }
        # `294` § 0 AVANT `98` : les trois fractions de circonscription de Toulon
        # (1928-1940), dont les ancres ont une clé étrangère.
        etape "294 § 0 — fractions de circonscription de Toulon 1928 (prérequis de 98)"
        $PSQL -P pager=off -1 -v atomes=1 \
              -v etape=294 -f "$ICI/avant_1945.sql" > "$RACINE/build/p294_atomes.log" 2>&1 \
            || { echo "  294 § 0 refusé — voir build/p294_atomes.log" >&2; exit 1; }

        etape "98 — les villes multicantonales, découpées par leurs lignes"
        $PSQL -1 -v appliquer=1 -v etape=98 -f "$ICI/villes.sql"
    else
        echo "  iris_ville NON rechargée : $IRIS_JSON absent."
        echo "  python3 cartes/recupere_iris.py --charger  (retélécharge)"
    fi

    # --- la carte -----------------------------------------------------------
    # `84` NE MODIFIE RIEN : que des fonctions, une trace et une procédure.
    # Il est ici parce que `cartes/export_web.py --partition` les appelle, et
    # qu'un DROP SCHEMA les emporte comme le reste.
    etape "84 — la trame de partition (fonctions ; ne modifie aucune donnée)"
    $PSQL -v etape=84 -f "$ICI/anr.sql"

    # `99` REMPLACE `carte_partition_atome` et `carte_partition` de `84` par des
    # versions qui découpent les villes à lignes (98). Il doit suivre `84` :
    # `84` rejoué seul remet ses fonctions et la carte redevient hachurée.
    if [ -f "$ICI/anr.sql" ]; then
        etape "99 — les villes découpées entrent dans la partition (fonctions)"
        $PSQL -1 -v etape=99 -f "$ICI/anr.sql"
    fi

    # Ajouté le 6 décembre 2026. `170` : les polygones des variantes ANR que
    # `82` a écartées, que le § (d bis) de `84` lit comme témoins de qui tenait
    # un sol orphelin (Montjaux 0B avant 1834…). `84` crée la table vide.
    etape "170 — variantes ANR écartées (témoins de la succession de 84)"
    L=$($PSQL -Atc "SELECT string_agg(quote_literal(poly_id), ',')
                      FROM histgis.anr_variante WHERE verdict LIKE 'ecarte%'")
    ogr2ogr -f PostgreSQL "PG:$PG_DSN" "$ANR_GPKG" geometries_only_processed \
        -nln histgis.anr_variante_brut -nlt MULTIPOLYGON \
        -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite \
        -where "Poly_ID IN ($L)"
    $PSQL -1 -v etape=170 -f "$ICI/anr.sql" > "$RACINE/build/p170.log" 2>&1 \
        || { echo "  170 refusé — voir build/p170.log" >&2; exit 1; }

    # `118` et `119` ICI, après `84` et `99`, et non dans le bloc de la Seine :
    # leur recette (§ 5) appelle `carte_partition_atome` / `carte_partition`,
    # que `84` définit. Ajoutés le 18 octobre et joués à la main après tout le
    # reste, ils n'avaient jamais tourné dans la chaîne ; au rebuild du
    # 19 octobre 2026, `118` y tombait sur « function carte_partition_atome
    # does not exist ». `119` reste après `103`, qu'il suppose joué.
    # `103` ICI aussi, après `101_paris_fractions_quartier` : il pose le
    # canton des fractions de quartier de 1986 (`PQ22#86N`…), que ce `101`-là
    # crée. Joué plus haut, il en posait 305 au lieu de 329 (rebuild du
    # 19 octobre 2026) ; le 3 octobre il avait été joué à la main après lui.
    etape "103 — les cantons de Paris 1941-1998, par les deux bouts"
    $PSQL -1 -v appliquer=1 -v etape=103 -f "$ICI/paris.sql"

    # Ajouté le 18 octobre 2026. `118` prolonge `102` jusqu'aux décrets
    # d'annexion des bois : Boulogne le 3 avril 1925, Neuilly et les sept
    # communes du bois de Vincennes le 18 avril 1929. Il recoupe les fenêtres
    # [1863,…) que `102` pose : à jouer APRÈS lui, et à défaire
    # (`-v defaire=1`) avant tout rejeu isolé de `102`.
    etape "118 — les bois de Boulogne et de Vincennes hors de Paris jusqu'en 1925-1929"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=118 -f "$ICI/paris.sql" > "$RACINE/build/p118.log" 2>&1 \
        || { echo "  118 refusé — voir build/p118.log" >&2; exit 1; }

    # Ajouté le 18 octobre 2026. `119` étend la règle de `103` à 1876-1940 :
    # quand les quartiers portent la circonscription, ils portent aussi le
    # canton de leur arrondissement, et l'arrondissement ne le garde qu'au
    # scrutin de liste (1870-1876, 1885-1889). Sans lui, le treillis de `84`
    # donne toutes les faces aux quartiers et les vingt cantons parisiens
    # disparaissent de la carte. APRÈS `103`, qui lit le canton des
    # arrondissements au 1940-06-01 ; défaire `119` (`-v defaire=1`) avant
    # tout rejeu isolé de `103`.
    etape "119 — les cantons de Paris 1876-1940 portés par les quartiers"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=119 -f "$ICI/paris.sql" > "$RACINE/build/p119.log" 2>&1 \
        || { echo "  119 refusé — voir build/p119.log" >&2; exit 1; }

else
    echo "  GeoPackage ANR ou build/anr_variantes.csv absent — 82 sauté," >&2
    echo "  et avec lui 89, 90, 91 et 84, qui exigent tous atom_geom_anr." >&2
    echo "  Conséquences, à connaître avant de continuer sans :" >&2
    echo "    — la carte retombe sur la trame hybride et ses 4 542,8 km² de" >&2
    echo "      couture ; \`export_web.py --partition\` refusera de partir ;" >&2
    echo "    — la Seine n'a plus de banlieue avant 1870." >&2
    echo "  Le GeoPackage se demande à l'équipe ANR-COMMUNES ; le CSV de" >&2
    echo "  variantes s'engendre par extraction/anr/anr_variantes_verdict.py." >&2
fi

# ============================================================================
# LES JO LUS, ET LEURS TABLES ANNUELLES — ajouté le 11 octobre 2026
# ============================================================================
# `110` pose dans les TROUS ce que disent les JO lus à la main
# (`cantons/transferts_complement.csv` : 15 transferts, dont 2 lus dans les tables ;
# `composition_complement.csv` : 73 cantons recomposés, 1949-1968 ;
# `corse_1975.csv` : la Corse de la loi 75-356) et les tables analytiques
# annuelles du JO (`transferts_tables_jo.csv` : 93 transferts isolés datés).
# `111` corrige les périodes que ces transferts DÉMENTENT : une commune gardée
# dans son canton de départ après l'acte, ou mise dans son canton d'arrivée
# avant lui.
#
# Ils viennent APRÈS TOUT LE RESTE, et c'est un ordre imposé :
#   * `110` ne remplit que les trous laissés par les reports (`79`, `81`, `93`,
#     `95`, `97`) et par `103` à `109`. Joué avant eux, il prendrait des places
#     qui leur reviennent, et ce n'est pas l'état dans lequel il a été jugé ;
#   * `111` MODIFIE des périodes que d'autres ont posées — `79`, `81`, la base
#     d'origine. Il doit passer après eux, sans quoi ils les reposeraient par
#     dessus ses corrections ou buteraient sur elles.
# Hors du bloc ANR : ni l'un ni l'autre ne lit `atom_geom_anr`.
#
# PAS DE `-1` : chacun ouvre et ferme sa propre transaction (BEGIN, puis
# COMMIT avec `-v poser=on`, ROLLBACK sans). Une transaction englobante n'y
# ajouterait rien qu'un avertissement.
#
# Rejouer `110` SEUL, hors de cette chaîne : défaire `111` d'abord
# (`-v defaire=on`), puis `110`, puis `111` — voir `sql/README.md`, « Qui
# dépend de qui », § 3.
etape "110 — les JO lus et leurs tables, posés dans les trous (règle C)"
$PSQL -P pager=off -v poser=on \
      -v etape=110 -f "$ICI/trous_reports.sql" > "$RACINE/build/p110.log" 2>&1 \
    || { echo "  110 refusé — voir build/p110.log" >&2; exit 1; }

etape "111 — les périodes que ces transferts démentent, corrigées"
$PSQL -P pager=off -v poser=on \
      -v etape=111 -f "$ICI/trous_reports.sql" > "$RACINE/build/p111.log" 2>&1 \
    || { echo "  111 refusé — voir build/p111.log" >&2; exit 1; }

# Ajouté le 19 octobre 2026. `120` comble les trous que `93`, `95` et `97` ne
# voyaient pas : ceux qui TRAVERSENT 1968, faute de bout au jalon (Belley), par
# l'accord des deux bouts ; et les désaccords qu'un seul acte lu explique en
# ouvrant le bout droit (Civrieux, décret n° 84-1222), par le chaînage —
# `chainage_large` décidé par Adrien le 19 octobre 2026. Il lit les trous que
# laissent `110` et `111` : il passe après eux, et avant `113`, qui lit les
# cantons de 1958. Depuis la racine : ses \copy lisent `cantons/`.
etape "120 — trous par-delà 1968, et chaînage par l'acte"
( cd "$RACINE" && $PSQL -P pager=off -v poser=on -v chainage_large=on \
      -v etape=120 -f "$ICI/trous_reports.sql" > "$RACINE/build/p120.log" 2>&1 ) \
    || { echo "  120 refusé — voir build/p120.log" >&2; exit 1; }

# Ajouté le 24 octobre 2026. `127` rend à la Seine-et-Oise ses cantons de 1955
# à 1967 : le jalon de 1954 (ou le canton de 1940 pour les communes absentes du
# jalon), les rattachements de 1951 à 1964, puis les décrets du 28 janvier
# 1964. Il retire les 59 périodes que `110` avait posées en 1964 sous des
# unités des 91 à 95 (et les rend s'il est défait) : il passe après `110` et
# `120`, et AVANT `113`, qui lit les cantons de 1958 et borne la vie des atomes
# par leurs cantons du département. Depuis la racine : son \copy lit `cantons/`.
etape "127 — Seine-et-Oise : cantons 1955-1967"
( cd "$RACINE" && $PSQL -P pager=off -v poser=on \
      -v etape=127 -f "$ICI/seine_idf.sql" > "$RACINE/build/p127.log" 2>&1 ) \
    || { echo "  127 refusé — voir build/p127.log" >&2; exit 1; }

# Ajouté le 13 octobre 2026. `113` pose les circonscriptions de 1958-1986 des
# 68 départements « posables » de `circo/composition_1958_etat.csv`, par le
# canton que chaque atome a au 1er décembre 1958. Il LIT les cantons : il passe
# donc après tout ce qui en pose ou en corrige (`93`, `97`, `110`, `111`), et
# `circo/composition_1958.py` doit être rejoué AVANT lui si la trame cantonale
# de 1958 a changé (il écrit les identifiants d'unité dans le CSV ; `113`
# refuse, recette 1 bis, si l'un d'eux a disparu ou changé de nom).
etape "113 — circonscriptions 1958-1986 (cartes de Gaudillère)"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=113 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p113.log" 2>&1 ) \
    || { echo "  113 refusé — voir build/p113.log" >&2; exit 1; }

# Ajouté le 21 octobre 2026. `121` corrige à la main l'Ain : la cession au
# Rhône de 1967, le jalon de 1968 mal apparié, les communes absorbées, le trou
# 1973-1998. Il retire des périodes de `59` et de `113` : il passe après tout.
etape "121 — Ain : cessions au Rhône et trous 1955-1998"
( cd "$RACINE" && $PSQL -P pager=off -v poser=on \
      -v etape=121 -f "$ICI/trous_reports.sql" > "$RACINE/build/p121.log" 2>&1 ) \
    || { echo "  121 refusé — voir build/p121.log" >&2; exit 1; }

# Ajouté le 21 octobre 2026. `122` pose le scrutin de liste départemental de
# 1945-1958 (une unité `L<dep>01@1945` par département hors de la Seine) sur
# tout atome qui a un canton du département dans la fenêtre. Il LIT les
# cantons, y compris ceux que `121` pose dès 1955 dans l'Ain : il passe après
# lui. Rejouer `121` seul (défaire, poser) demande de rejouer `122` ensuite.
etape "122 — circonscriptions 1945-1958 : scrutin de liste départemental"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=122 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p122.log" 2>&1 \
    || { echo "  122 refusé — voir build/p122.log" >&2; exit 1; }

# Ajouté le 21 octobre 2026. `123` lit `circo/partition_ville.csv` : la
# circonscription de chaque canton d'une ville partagée. 1876-1940 : il la pose
# sur les fractions et retire l'atome-mère des unités fusionnées (« Moulins
# (1-2) ») ; après 1958 il comble les fractions nées sous un canton neuf. Il
# passe APRÈS `113`, dont il lit les unités de 1958. Depuis la racine : \copy.
etape "123 — villes partagées entre plusieurs circonscriptions"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=123 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p123.log" 2>&1 ) \
    || { echo "  123 refusé — voir build/p123.log" >&2; exit 1; }

# Ajouté le 24 octobre 2026 (nuit). `130` pose les cantons des communes ENTIÈRES
# des 92, 93, 94 que les décrets de 1976 et 1984 placent et que la lecture
# avait manquées (Pierrefitte, Villepinte, Chevilly-Larue…). Il pose des
# CANTONS : avant `125` et `128`, qui en lisent.
etape "130 — cantons des communes entières des 92, 93, 94 (1968-1998)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=130 -f "$ICI/seine_idf.sql" > "$RACINE/build/p130.log" 2>&1 \
    || { echo "  130 refusé — voir build/p130.log" >&2; exit 1; }

# Ajouté le 25 octobre 2026. `131` (91, 95), `132` (noms des codes 7801-7839,
# Seine-et-Oise puis Yvelines) et `133` (78) : la suite de `130` pour la
# grande couronne, décrets de 1967, 1975-1976, 1982, 1985 et 1991. Des
# cantons : avant `125` et `128`.
etape "131 — cantons des communes entières de l'Essonne et du Val-d'Oise (1968-1998)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=131 -f "$ICI/seine_idf.sql" > "$RACINE/build/p131.log" 2>&1 \
    || { echo "  131 refusé — voir build/p131.log" >&2; exit 1; }
etape "132 — noms des cantons des Yvelines (codes repris de la Seine-et-Oise)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=132 -f "$ICI/seine_idf.sql" > "$RACINE/build/p132.log" 2>&1 \
    || { echo "  132 refusé — voir build/p132.log" >&2; exit 1; }
etape "133 — cantons des communes entières des Yvelines (1968-1994)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=133 -f "$ICI/seine_idf.sql" > "$RACINE/build/p133.log" 2>&1 \
    || { echo "  133 refusé — voir build/p133.log" >&2; exit 1; }

# Ajouté le 24 octobre 2026. `125` pose les circonscriptions de la loi du
# 12 juillet 1966 dans les 92, 93 et 94, de 1968 au 24 novembre 1986, commune
# par commune (Gaudillère). Il LIT les cantons pour choisir les atomes qui
# dessinent chaque commune, et les circonscriptions de 1986 en repli : il passe
# après tout ce qui en pose, `49` compris.
etape "125 — circonscriptions 1967-1986 des Hauts-de-Seine, Seine-Saint-Denis, Val-de-Marne"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=125 -f "$ICI/seine_idf.sql" > "$RACINE/build/p125.log" 2>&1 \
    || { echo "  125 refusé — voir build/p125.log" >&2; exit 1; }

# Ajouté le 24 octobre 2026 (nuit). `128` : la loi du 12 juillet 1966 dans les
# 78, 91, 95, par le canton de chaque commune au 31 décembre 1967 — ceux que
# `127` pose. Après `127` et `125`.
etape "128 — circonscriptions 1967-1986 des Yvelines, Essonne, Val-d'Oise"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=128 -f "$ICI/seine_idf.sql" > "$RACINE/build/p128.log" 2>&1 \
    || { echo "  128 refusé — voir build/p128.log" >&2; exit 1; }

# Ajouté le 25 octobre 2026. `134` : les cantons d'Allos, Saint-Paul et Senez
# (04) de 1973 à 1988, Vesseaux (07) de 1955 à 1986, et six communes de
# l'ancienne Seine-et-Oise ramenées du 1967-09-24 au 1968-01-01. Il allonge
# des périodes de `113` et `127` : après `128`, tant que `128` lit les cantons
# du 31 décembre 1967 tels que `110` les avait laissés.
etape "134 — correctifs 04 (1973-1988), Vesseaux, bascule de 1967"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=134 -f "$ICI/cantons.sql" > "$RACINE/build/p134.log" 2>&1 \
    || { echo "  134 refusé — voir build/p134.log" >&2; exit 1; }

# Ajouté le 26 octobre 2026. `136` : Harly (02), Lettret (05), Torvilliers,
# Fontaine-les-Grès et les cantons de Troyes de 1973 (10), Castelnaudary,
# Portel-des-Corbières, Laprade, Mas-des-Cours (11). Il retire deux lignes du
# jalon de 1968 et coupe deux lignes de `113` : après `134`, même nature.
etape "136 — trous 02, 05, 10, 11 relus dans les JO"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=136 -f "$ICI/trous_reports.sql" > "$RACINE/build/p136.log" 2>&1 \
    || { echo "  136 refusé — voir build/p136.log" >&2; exit 1; }

# Ajouté le 26 octobre 2026. `137` : les trous cantonaux que `120` laissait,
# suivis acte par acte ; puis toute circonscription manquante 1945-1986 (atlas
# des départements que `113` refusait en bloc, canton de 1958, canton voisin).
# Il crée des unités `<dep>-NN@1958` : si un jour `113` pose l'un de ces
# départements, défaire `137` d'abord (son § 1 retire tout ce qu'il a posé).
etape "137 — trous suivis acte par acte, circonscriptions 1945-1986"
$PSQL -P pager=off -v poser=on \
      -v etape=137 -f "$ICI/trous_reports.sql" > "$RACINE/build/p137.log" 2>&1 \
    || { echo "  137 refusé — voir build/p137.log" >&2; exit 1; }

# Ajouté le 28 octobre 2026. `138` : les rattachements posés sur une commune
# après sa fin dans ANR (fusion) sont ramenés sur le successeur qu'ANR désigne
# (même numéro IGN dans `poly_id`) ; le reste dans build/fantomes_divergents.csv.
etape "138 — rattachements après fusion ramenés sur le successeur ANR"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=138 -f "$ICI/anr.sql" > "$RACINE/build/p138.log" 2>&1 \
    || { echo "  138 refusé — voir build/p138.log" >&2; exit 1; }

# Ajouté le 31 octobre 2026. `139` : Toulon-sur-Allier et Yzeure à Moulins-Est
# de 1941 à 1973 (le « 25 » du jalon de 1968 était un 23 mal lu), Toulon à
# Moulins-Sud de 1973 à 1985 (décret 73-713). Il retire quatre lignes du jalon
# de 1968 : après `136`-`138`, même nature.
etape "139 — Toulon-sur-Allier et Yzeure, Moulins-Est 1941-1973"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=139 -f "$ICI/villes.sql" > "$RACINE/build/p139.log" 2>&1 \
    || { echo "  139 refusé — voir build/p139.log" >&2; exit 1; }

# Ajouté le 1er novembre 2026. `140` : Blois de 1973 à 1992, quatre puis cinq
# cantons (décrets 73-661 et 82-60) au lieu d'Est et Ouest : fractions #4125,
# #4126 et #4127, noms Blois-I à V, Saint-Claude-de-Diray et Vineuil rendus à
# Blois-II. Les ancres datées de `98` qui l'attendent ne jouent qu'au tirage
# (`carte_coupe_ville`) : qu'il passe après `98` ne change rien.
etape "140 — Blois 1973-1992, cantons I à V"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=140 -f "$ICI/villes.sql" > "$RACINE/build/p140.log" 2>&1 \
    || { echo "  140 refusé — voir build/p140.log" >&2; exit 1; }

# Ajouté le 1er novembre 2026. `141` : les circonscriptions que `137` § 8
# donnait d'après le canton de 1958 à des communes passées depuis dans un autre
# département (Rillieux, Sathonay, Genay, Montanay dans l'Ain ; Meyzieu et
# Saint-Symphorien-d'Ozon dans l'Isère ; Ytres dans la Somme), remplacées par
# celle de l'atlas du nouveau département. `137` est corrigé : sur une chaîne
# rejouée, `141` ne trouve rien et ne fait rien. Rejouer `137` seul : défaire
# `141` d'abord.
etape "141 — circonscriptions hors du département du canton"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=141 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p141.log" 2>&1 \
    || { echo "  141 refusé — voir build/p141.log" >&2; exit 1; }

# Ajouté le 1er novembre 2026. `142` : la liste départementale de 1945-1958
# (`L<dep>01@1945`) sur les périodes de canton que `137` a comblées après
# `122` — 198 atomes en 1957 (Seine-et-Marne, Moselle, Belfort, Orne…), dont
# la liste s'arrêtait au 1er janvier 1955. Ne pose que dans des trous : il
# passe après tout ce qui pose des cantons de 1945-1958. Rejouer `122` ou
# `137` seul : défaire `142` d'abord.
etape "142 — liste de 1945 sur les cantons comblés après 122"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=142 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p142.log" 2>&1 \
    || { echo "  142 refusé — voir build/p142.log" >&2; exit 1; }

# Ajouté le 1er novembre 2026. `143` : la mère qui tient une couche quand ses
# fractions tiennent l'autre (Menton, Aubagne, Istres, Martigues, Monéteau
# 1986-1998, Rochefort 1815-1852) reçoit la couche de ses fractions ; et
# Tende, La Brigue (1947) et Pont-de-Buis (1965), sans rattachement avant la
# couche moderne, reçoivent canton et circonscription. Après `142`, dont il
# ne touche pas les lignes.
etape "143 — Menton, Tende : une commune sans l'une de ses deux couches"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=143 -f "$ICI/communes.sql" > "$RACINE/build/p143.log" 2>&1 \
    || { echo "  143 refusé — voir build/p143.log" >&2; exit 1; }

# Ajouté le 15 novembre 2026. `144` inscrit le cinquième lot de
# `cartes/a_inscrire_en_base.md` (122 entrées en tout ou partie) : fractions
# des villes sur le régime de leur décret, communes rurales rangées contre le
# décret, fractions fantômes du COG de 1968, 188 noms. Ne crée ni unité ni
# atome. Ses garde-fous ont été écrits sur la base d'après `143` : il passe
# après lui. Comme pour `140`, les ancres datées de `98` ne jouent qu'au
# tirage ; la recette de `98`, jouée plus haut, dit « RÉGIME ABSENT DE LA
# BASE » pour les lignes qui attendent `144` (Strasbourg 1973-1992…).
etape "144 — villes : cinquième lot de a_inscrire_en_base.md"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=144 -f "$ICI/villes.sql" > "$RACINE/build/p144.log" 2>&1 \
    || { echo "  144 refusé — voir build/p144.log" >&2; exit 1; }

# Ajouté le 16 novembre 2026. `145` porte les petits correctifs sourcés tirés
# de `RESTE_A_FAIRE.md` : Montagnat, Saint-Just et Saint-Denis-lès-Bourg à
# Péronnas et Viriat dès 1985 (décret 84-1222, que `38` § 6 ignorait),
# Han-devant-Pierrepont dans la Meuse jusqu'au 1er janvier 1997 (décret
# 96-709), et 29 communes des trous de `137` dont le canton était mal lu
# (« Bemay-Est », « Hénin-Liétard », « Bruay-en-Artois »…), Argenteuil,
# Sarcelles et Corbeil dans leur circonscription de 1958 jusqu’en 1968, la
# banlieue de Caen de 1973 à 1998 (décrets 73-763 et 82-132). Il borne des
# lignes de `38` et comble des trous laissés par `137` et `144` : il passe
# après eux.
etape "145 — correctifs sourcés de RESTE_A_FAIRE.md"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=145 -f "$ICI/cantons.sql" > "$RACINE/build/p145.log" 2>&1 \
    || { echo "  145 refusé — voir build/p145.log" >&2; exit 1; }

# Ajouté le 16 novembre 2026. `146` pose Toulon-Est et Toulon-Ouest dans leur
# circonscription de 1958 (décision d'Adrien ; l'alias est aussi dans
# `circo/composition_1958.py`, et `113` les posera lui-même au rebuild : `146`
# ne pose alors rien) et retire les appartenances des deux atomes doublons de
# `82` (13413, 20324). Après `137` et `145`.
etape "146 — Toulon 1958 et doublons de 82"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=146 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p146.log" 2>&1 \
    || { echo "  146 refusé — voir build/p146.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `147` crée 39-01, 39-02, 70-01 et 70-02@1958 et
# pose les circonscriptions 1958-1986 du Jura et de la Haute-Saône par le
# canton de 1958 (Wikipédia, confirmé par les planches de Gaudillère p. 324
# et 530 ; accord d'Adrien du 29 novembre). Après `146`.
etape "147 — Jura et Haute-Saône, circonscriptions 1958-1986"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=147 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p147.log" 2>&1 \
    || { echo "  147 refusé — voir build/p147.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `148` fait jouer le décret n° 82-128 (Nord) du
# 1982-03-14 au 1994-03-20 : Anzin, Lomme, Grande-Synthe, Coudekerque-Branche,
# Roubaix-Centre, et Villeneuve-d'Ascq d'un seul tenant (unité neuve
# C59-Villeneuve-d-Ascq, accord d'Adrien du 29 novembre). Après `147`.
etape "148 — Nord, décret 82-128, 1982-1994"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=148 -f "$ICI/cantons.sql" > "$RACINE/build/p148.log" 2>&1 \
    || { echo "  148 refusé — voir build/p148.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `149` confronte la couche 1958-1986 au tableau de
# l'ordonnance n° 58-945 (JO du 14 octobre 1958) : 16 cantons reclassés,
# 46 cantons comblés, d'après circo/ordonnance_58_945_poses.csv. Après `148`.
etape "149 — ordonnance 58-945, circonscriptions de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=149 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p149.log" 2>&1 \
    || { echo "  149 refusé — voir build/p149.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `150` : Décines-Charpieu, Genas et Jons au canton
# rhodanien de Meyzieu de 1968 à 1982 (loi 67-1205, décret 68-168). Après `149`.
etape "150 — Meyzieu 1968-1982"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=150 -f "$ICI/cantons.sql" > "$RACINE/build/p150.log" 2>&1 \
    || { echo "  150 refusé — voir build/p150.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `151` crée les treize circonscriptions de
# l'ordonnance 58-945 absentes de la base (33-01 à 03, 37-01, 59-02, 67-01 et
# 02, 69-01 à 05, 85-04 ; accord d'Adrien du 29 novembre) et les peuple. Après `150`.
etape "151 — circonscriptions de 1958 absentes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=151 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p151.log" 2>&1 \
    || { echo "  151 refusé — voir build/p151.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `152` : Liévin, Aix-Noulette, Bully, Bouvigny,
# Gouy-Servins, Hersin, Sains, Servins et les fractions de Lens et Liévin sans
# canton de 1941/1955 à 1968 (décret du 28 juin 1949, recensement de 1954,
# décret 62-5). Après `151`.
etape "152 — Lens, Liévin, Houdain 1941-1968"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=152 -f "$ICI/villes.sql" > "$RACINE/build/p152.log" 2>&1 \
    || { echo "  152 refusé — voir build/p152.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `153` : les circonscriptions de 1958 du
# Pas-de-Calais (ordonnance 58-945), cantons divisés de Vimy, Houdain,
# Norrent-Fontes, Lens ; crée 62-10, 62-12, 62-13@1958 (accord d'Adrien du
# 29 novembre). Après `152`.
etape "153 — Pas-de-Calais, circonscriptions de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=153 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p153.log" 2>&1 \
    || { echo "  153 refusé — voir build/p153.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `154` : les circonscriptions de 1958 de la
# Seine-Maritime (ordonnance 58-945) ; Rouen et Le Havre par fractions,
# Montivilliers divisé ; crée 76-03, 76-06, 76-07@1958 (accord d'Adrien du
# 29 novembre). Après `153`.
etape "154 — Seine-Maritime, circonscriptions de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=154 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p154.log" 2>&1 \
    || { echo "  154 refusé — voir build/p154.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `155` : les circonscriptions de 1958 de la
# Moselle (ordonnance 58-945) ; Metz-III reclassée en 2e, Metz-Campagne
# partagée entre les deux rives, Forbach remis dans son canton 1955-1985.
# Après `154`.
etape "155 — Moselle, circonscriptions de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=155 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p155.log" 2>&1 \
    || { echo "  155 refusé — voir build/p155.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `156` : Loire-Atlantique, Haut-Rhin, Territoire de Belfort, Bouches-du-Rhône
# (ordonnance 58-945) ; crée 44-01, 44-02, 68-04, 90-01@1958 (accord d'Adrien du
# 29 novembre) ; Mulhouse-Sud rural reclassé en 4e. Après `155`.
etape "156 — Nantes, Mulhouse, Belfort, Marseille 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=156 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p156.log" 2>&1 \
    || { echo "  156 refusé — voir build/p156.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `157` : communes laissées sans canton par la passe c54 (1955-1968) : canton sûr
# (Belfort, Dole, Feytiat...) et circonscription de 1958 du canton de 1954. Après `156`.
etape "157 — trous c54 1955-1968"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=157 -f "$ICI/trous_reports.sql" > "$RACINE/build/p157.log" 2>&1 \
    || { echo "  157 refusé — voir build/p157.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `158` : Le Creusot, Montceau, Albi, Bastia, Vaugneray/Tassin, Saint-Vérand,
# Brest, Aix-les-Bains, Annecy, Champforgeuil. Après `157`.
etape "158 — derniers restes de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=158 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p158.log" 2>&1 \
    || { echo "  158 refusé — voir build/p158.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `159` : atomes à canton sans circonscription 1958-1986 : la circonscription
# unique de leur commune dans le régime. Après `158`.
etape "159 — comblement par commune"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=159 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p159.log" 2>&1 \
    || { echo "  159 refusé — voir build/p159.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `160` : fractions de ville d'avant 1973 : la circonscription unique de leur
# canton de 1958. Après `159`.
etape "160 — comblement par canton de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=160 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p160.log" 2>&1 \
    || { echo "  160 refusé — voir build/p160.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `161` : l'Isère et le Rhône 1973-1986 (loi n° 72-522) et la Corse
# 1978-1986 (loi de 1975), lus par OCR des textes du Sénat ; crée 38-02,
# 69-01 à 06@1973 et 2A-02@1978 (accord d'Adrien du 29 novembre). Après `160`.
etape "161 — Isère, Rhône 1973 et Corse 1978"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=161 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p161.log" 2>&1 \
    || { echo "  161 refusé — voir build/p161.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `162` : six quartiers de Paris : canton du quartier entier retiré là
# où ses fractions de 1958 le portent, Épinettes en V1958_1986#24. Après `161`.
etape "162 — Paris, quartiers coupés de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=162 -f "$ICI/paris.sql" > "$RACINE/build/p162.log" 2>&1 \
    || { echo "  162 refusé — voir build/p162.log" >&2; exit 1; }

# Ajouté le 29 novembre 2026. `163` : fractions de ville postérieures à 1958
# rattachées par recoupement avec la coupe de 1958 (carte_coupe_ville, seuil
# 90 %). Lent (~4 min). Après `162`.
etape "163 — fractions par recoupement avec 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=163 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p163.log" 2>&1 \
    || { echo "  163 refusé — voir build/p163.log" >&2; exit 1; }

# Ajouté le 30 novembre 2026. `164` : Grenoble-IV, V, VI retirés de la 5e de
# l'Isère (posée par `159` d'après la fraction fantôme #3815) et rattachés par
# voisinage (à confirmer) ; Senneville-sur-Fécamp, Valmont puis Fécamp
# (décret du 24 août 1953). Après `163`.
etape "164 — Grenoble 1973, Senneville-sur-Fécamp"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=164 -f "$ICI/villes.sql" > "$RACINE/build/p164.log" 2>&1 \
    || { echo "  164 refusé — voir build/p164.log" >&2; exit 1; }

# Ajouté le 1er décembre 2026. `165` : Montluçon entière avant la loi du
# 17 mars 1858 (l'atome 23649 remplace ses deux fractions, canton et
# circonscriptions). Après `164`.
etape "165 — Montluçon avant 1858"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=165 -f "$ICI/avant_1945.sql" > "$RACINE/build/p165.log" 2>&1 \
    || { echo "  165 refusé — voir build/p165.log" >&2; exit 1; }

# Ajouté le 1er décembre 2026. `166` : Charleville (1941-1968), Saint-Aignan
# (1941-1964) et Bosseval (1973-1982), absents du COG 1954 lu ou du décret
# 73-715 ; circonscriptions 1973-1982 des fractions de Charleville-Mézières.
# Après `165`.
etape "166 — trous des Ardennes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=166 -f "$ICI/trous_reports.sql" > "$RACINE/build/p166.log" 2>&1 \
    || { echo "  166 refusé — voir build/p166.log" >&2; exit 1; }

# Ajouté le 1er décembre 2026. `167` : Dunkerque et Sens sans leur atome
# entier en double, Arques (Saint-Omer) dès 1985, Sens-Sud-Est et
# Auxerre-Sud-Ouest dès 1973 (a_inscrire 267, 268, 270). Après `166`.
etape "167 — villes, lot 5"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=167 -f "$ICI/villes.sql" > "$RACINE/build/p167.log" 2>&1 \
    || { echo "  167 refusé — voir build/p167.log" >&2; exit 1; }

# Ajouté le 6 décembre 2026. `168` : Sébrazac (1815-1870) et Sébazac
# (1815-1820), muets avant 1870 ; `169` : Druelle et Combrimont rattachés
# avant leur naissance ANR, comme successeurs de communes sans atome.
# Après `167`.
etape "168 — Sébrazac et Sébazac avant 1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=168 -f "$ICI/avant_1945.sql" > "$RACINE/build/p168.log" 2>&1 \
    || { echo "  168 refusé — voir build/p168.log" >&2; exit 1; }
etape "169 — successeurs avant leur naissance ANR"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=169 -f "$ICI/anr.sql" > "$RACINE/build/p169.log" 2>&1 \
    || { echo "  169 refusé — voir build/p169.log" >&2; exit 1; }

# Ajouté le 7 décembre 2026. `171` : Bordeaux-VIII dès 1973, Moissac-I et II
# de 1973 à 1992 (Lizac et Montesquieu à Moissac-II), Lens-Nord-Ouest de 1968
# à 1992 à la place de la fraction #6259 mal lue en 1968, canton de Rillieux
# au 12 avril 1969 seulement (a_inscrire 271, 273, 274, 275). Après `169`.
etape "171 — villes, lot 6"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=171 -f "$ICI/villes.sql" > "$RACINE/build/p171.log" 2>&1 \
    || { echo "  171 refusé — voir build/p171.log" >&2; exit 1; }

# Ajouté le 7 décembre 2026. `172` : le canton de Montceau-les-Mines dans la
# 4e de Saône-et-Loire (1958-1986), que `158` lisait dans la 5e et que `159` a
# recopié sur les fractions de 1973. Après `171`.
etape "172 — Montceau-les-Mines dans la 4e de 1958"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=172 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p172.log" 2>&1 \
    || { echo "  172 refusé — voir build/p172.log" >&2; exit 1; }

# Ajouté le 7 décembre 2026. `173` : l'atome entier d'une ville découpée retiré
# là où deux de ses fractions ancrées sont déjà rattachées au même niveau
# (le geste de `144` et `167`, généralisé). Après `172`, et après toute passe
# qui pose des fractions ou des ancres : il mesure ce qui est en base.
etape "173 — doublons atome entier / fractions"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=173 -f "$ICI/communes.sql" > "$RACINE/build/p173.log" 2>&1 \
    || { echo "  173 refusé — voir build/p173.log" >&2; exit 1; }

# Ajouté le 7 décembre 2026. `174` : les fractions de communes rurales que `c68`
# a créées sur des lignes du recensement de 1968 mal rangées, retirées là où la
# commune entière est déjà rattachée. Après `173`.
etape "174 — fausses fractions de c68"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=174 -f "$ICI/recensements.sql" > "$RACINE/build/p174.log" 2>&1 \
    || { echo "  174 refusé — voir build/p174.log" >&2; exit 1; }

# Ajouté le 9 décembre 2026. `176` : les communes sans circonscription de 1986 à
# 2012 dont le canton n'est pas partagé (communes fusionnées avant 2012, absentes
# de la clé du ministère). Il mesure ce qui est en base : en fin de chaîne.
etape "176 — circonscriptions 1986-2012 des cantons non partagés"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=176 -f "$ICI/circo_1986_2012.sql" > "$RACINE/build/p176.log" 2>&1 \
    || { echo "  176 refusé — voir build/p176.log" >&2; exit 1; }

# Ajouté le 9 décembre 2026. `177` : six communes de Mézidon-Canon (14) sur
# 1973-1985 et 1992-1998 (décrets 85-144 et 91-210) ; 1985-1992 laissé ouvert.
etape "177 — Mézidon-Canon 1973-1998"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=177 -f "$ICI/cantons.sql" > "$RACINE/build/p177.log" 2>&1 \
    || { echo "  177 refusé — voir build/p177.log" >&2; exit 1; }

# Ajouté le 9 décembre 2026. `178` : 11333 (55) et 13094 (52), fractions de `c68`
# sans commune entière en 1968-1973, reportées sur la commune. Après `174`.
etape "178 — deux fractions c68 sans commune entière"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=178 -f "$ICI/recensements.sql" > "$RACINE/build/p178.log" 2>&1 \
    || { echo "  178 refusé — voir build/p178.log" >&2; exit 1; }

# Ajouté le 9 décembre 2026. `179` : régimes de 1973 (1976 à Cergy) de Dreux,
# Ajaccio, Bastia, Saint-Dizier, Laval, Compiègne, Vandœuvre et Cergy (règle du
# 13 octobre, accord d'Adrien). `180` : Saint-Maur en trois fractions 1968-1985.
# En fin de chaîne : ils modifient des appartenances posées par `137` et `144`.
# Leurs créations sont dans `181`, avant `98`.
etape "179 — régimes de 1973 de huit villes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=179 -f "$ICI/villes.sql" > "$RACINE/build/p179.log" 2>&1 \
    || { echo "  179 refusé — voir build/p179.log" >&2; exit 1; }
etape "180 — Saint-Maur 1968-1985"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=180 -f "$ICI/villes.sql" > "$RACINE/build/p180.log" 2>&1 \
    || { echo "  180 refusé — voir build/p180.log" >&2; exit 1; }
etape "182 — Argenteuil 1968-1985"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=182 -f "$ICI/villes.sql" > "$RACINE/build/p182.log" 2>&1 \
    || { echo "  182 refusé — voir build/p182.log" >&2; exit 1; }
# `183` : la circonscription (1958, 1967, 1986) des fractions et communes que
# `179`, `180` et `182` rangent dans un canton. Après `182`.
etape "183 — circonscriptions des fractions de 179-182"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=183 -f "$ICI/villes.sql" > "$RACINE/build/p183.log" 2>&1 \
    || { echo "  183 refusé — voir build/p183.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `184` : décret 73-762 (Aveyron), art. 3 et 4, que
# `composition_jo.csv` n'a pas lus — Moyrazes, Manhac, Camboulazet, Cabanès,
# Gabriac, Saint-Félix-de-Sorgues sans canton ni circonscription de 1973 à
# 1988/1986 ; nom Baraqueville-Sauveterre dès 1973. Pose dans les trous laissés
# par `120` et `137`.
etape "184 — Aveyron, décret du 2 août 1973, art. 3 et 4"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=184 -f "$ICI/cantons.sql" > "$RACINE/build/p184.log" 2>&1 \
    || { echo "  184 refusé — voir build/p184.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `185` : Coudoux (13118) reste dans Berre-l'Étang
# de 1973 à 1992 (le décret 73-812 ne touche pas Berre) et dans la 10e de 1958
# jusqu'en 1986 ; pose dans les trous laissés par `120` et `137`.
etape "185 — Coudoux dans Berre-l'Étang, 1973-1992"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=185 -f "$ICI/cantons.sql" > "$RACINE/build/p185.log" 2>&1 \
    || { echo "  185 refusé — voir build/p185.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `186` : circonscription des six cantons de
# Marseille de 1831 à 1870, reprise sur les plans de la ville (Gaudillère) ;
# reclasse dix rattachements posés par `106`, que le 13 ne rejoue plus.
etape "186 — Marseille, circonscriptions 1831-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=186 -f "$ICI/marseille.sql" > "$RACINE/build/p186.log" 2>&1 \
    || { echo "  186 refusé — voir build/p186.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `187` : Romegoux (17302) à Saint-Porchaire de
# 1955 à 1985 (absente du COG 1954, lecture 33 du COG 1968 retirée) ;
# Dompierre-sur-Mer et Périgny dans La Rochelle-II / IV (décret 73-655) puis V
# (décret 82-26) de 1973 à 1985. Pose dans les trous laissés par `137`.
etape "187 — Romegoux, Dompierre-sur-Mer, Périgny"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=187 -f "$ICI/cantons.sql" > "$RACINE/build/p187.log" 2>&1 \
    || { echo "  187 refusé — voir build/p187.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `188` : Lagord et Puilboreau dans La Rochelle-II
# (1724), Angoulins, Aytré et Châtelaillon-Plage dans La Rochelle-IV (1742) de
# 1973 à 1982 (décret 73-655), au lieu de 1723, reconduit d'avant 1973.
etape "188 — La Rochelle 1973-1982, cinq communes replacées"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=188 -f "$ICI/villes.sql" > "$RACINE/build/p188.log" 2>&1 \
    || { echo "  188 refusé — voir build/p188.log" >&2; exit 1; }

# Ajouté le 12 décembre 2026. `189`, second passage : les huit rattachements
# de circonscription des fractions de Marseille 1958-1986, maintenant que
# `113` a créé 13-06@1958 et 13-08@1958. Les lignes sont de niveau circo
# (`cartes/coupes_ville_circo.csv`, chargé par `98`).
etape "189 — Marseille 1958-1986 : rattachements"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=189 -f "$ICI/marseille.sql" > "$RACINE/build/p189.log" 2>&1 \
    || { echo "  189 refusé — voir build/p189.log" >&2; exit 1; }

# Ajouté le 13 décembre 2026. `192` : le canton de Saujon dans le collège de
# Marennes de 1815 à 1820, et non dans celui de Saintes (règle de 1876) ;
# reclasse quatorze rattachements posés par `106`, sans rejouer le 17.
etape "192 — Saujon dans le collège de Marennes, 1815-1820"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=192 -f "$ICI/avant_1945.sql" > "$RACINE/build/p192.log" 2>&1 \
    || { echo "  192 refusé — voir build/p192.log" >&2; exit 1; }

# Ajouté le 14 décembre 2026. `197` : l'étang de Berre dans `plan_eau`, que
# le comblement de `84` (§ e) ne remplit plus. Après `84` (qui crée la table) :
# sans lui, de 1992 à 2012, l'étang fermé par le repli GEOFLA de Martigues
# était donné d'un bloc à Berre-l'Étang.
etape "197 — l'étang de Berre n'est le sol de personne"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=197 -f "$ICI/cantons.sql" > "$RACINE/build/p197.log" 2>&1 \
    || { echo "  197 refusé — voir build/p197.log" >&2; exit 1; }

# Ajouté le 14 décembre 2026. `198` : le canton de Saint-Pierre (d'Oléron)
# dans la circonscription de Marennes de 1928 à 1940, comme en 1815, et non
# dans celle de La Rochelle ; reclasse quatre rattachements sur place.
etape "198 — Saint-Pierre-d'Oléron dans la circonscription de Marennes, 1928-1940"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=198 -f "$ICI/avant_1945.sql" > "$RACINE/build/p198.log" 2>&1 \
    || { echo "  198 refusé — voir build/p198.log" >&2; exit 1; }

# Ajouté le 19 décembre 2026. `210` : Saint-Lucien (76601) dans le canton
# d'Argueil de 1955 à son absorption par Sigy-en-Bray en 1973, et ses
# circonscriptions (L7601@1945, 76-10@1958). AVANT `209`.
etape "210 — Saint-Lucien dans Argueil, 1955-1973"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=210 -f "$ICI/cantons.sql" > "$RACINE/build/p210.log" 2>&1 \
    || { echo "  210 refusé — voir build/p210.log" >&2; exit 1; }

# Ajouté le 19 décembre 2026. `211` : 27 trous de canton 1941-1968 comblés
# par les transferts que datent les notes du recensement de 1954
# (`cog1954/notes_transferts_1954.csv`) : canton de départ jusqu'au décret,
# canton d'arrivée ensuite, liste de 1945 et circonscription de 1958 du canton.
etape "211 — transferts datés par les notes de 1954"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=211 -f "$ICI/cantons.sql" > "$RACINE/build/p211.log" 2>&1 \
    || { echo "  211 refusé — voir build/p211.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026. `213` : Bué (18039) et Essey-les-Ponts (52192)
# dans leur canton de 1941 à 1968 (1940, 1954 et 1968 d'accord), Sébrazac
# (12265) dans Estaing de 1870 à 1882 ; liste de 1945 et circonscription de
# 1958 du canton. Après la correction de `composition_jo.csv`, `97` pose Bué
# lui-même : `213` ne pose que là où rien n'est posé. AVANT `209`.
etape "213 — Bué, Essey-les-Ponts, Sébrazac"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=213 -f "$ICI/cantons.sql" > "$RACINE/build/p213.log" 2>&1 \
    || { echo "  213 refusé — voir build/p213.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026. `214` : soixante-douze communes sans canton dans
# un intervalle de 1941 à 1998, que ferment les décrets du disque (division ou
# remplacement du canton, détachement d'un canton nommé, fusions corses de
# 1973, transferts datés des tables du JO). Ne pose que dans le vide. AVANT
# `209`, qui pose la liste de 1945 sur ces cantons.
etape "214 — trous de canton fermés par les décrets du disque"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=214 -f "$ICI/cantons.sql" > "$RACINE/build/p214.log" 2>&1 \
    || { echo "  214 refusé — voir build/p214.log" >&2; exit 1; }

etape "216 — trous de canton : recensement de 1954 relu, tables du JO"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=216 -f "$ICI/cantons.sql" > "$RACINE/build/p216.log" 2>&1 \
    || { echo "  216 refusé — voir build/p216.log" >&2; exit 1; }

# Ajouté le 19 décembre 2026. `209` : la liste départementale de 1945-1958
# (`L<dep>01@1945`) sur les périodes de canton que les passes postérieures à
# `142` ont ouvertes (Indre, Pas-de-Calais, Haute-Vienne, Orne… 59 atomes).
# Ne pose que dans des trous. DERNIÈRE ÉTAPE MÉTROPOLITAINE : toute passe qui
# pose des cantons de 1945-1958 s'insère AVANT elle.
etape "209 — liste de 1945 sur les cantons posés après 142"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=209 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p209.log" 2>&1 \
    || { echo "  209 refusé — voir build/p209.log" >&2; exit 1; }

# Ajouté le 19 décembre 2026. `204`, second passage : les rattachements de
# circonscription de Lyon que le premier (avant `98`) a remis à plus tard,
# leurs unités n'existant pas encore (`L6901@1945` de `209`, `69-0x@1958` de
# `113`, `69-0x@1973` de `161`). Ne rend ni ne refait rien d'autre.
etape "204 — Lyon : rattachements de circonscription remis (second passage)"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 -v complet=1 \
      -v etape=204 -f "$ICI/lyon.sql" > "$RACINE/build/p204b.log" 2>&1 ) \
    || { echo "  204 (second passage) refusé — voir build/p204b.log" >&2; exit 1; }

# Ajouté le 17 décembre 2026, déplacé ici le 19 décembre 2026. `205` : les
# treize fractions cantonales de Lyon prolongées du 1973-09-23 au 1999-01-01 (la
# carte de 1964 vaut jusqu'à la décision du Conseil d'État du 6 janvier 1999),
# leurs circos de 1973 jusqu'au 1986-11-24. Il prolonge les treize rattachements
# de circo 69-0k@1973 qui finissent au 1973-09-23 : neuf posés par `161`, quatre
# par `161` ou par le second passage de `204`. Il passe donc APRÈS eux, comme
# sur la base de travail ; avant `161`, celui-ci aurait trouvé les cantons de
# 1973-1999 et posé ses circos jusqu'en 1986 de lui-même. Ne crée aucun atome :
# rien ne le retient avant `98`.
etape "205 — Lyon 1973-1999 : treize cantons, circos 1973-1986"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=205 -f "$ICI/lyon.sql" > "$RACINE/build/p205.log" 2>&1 ) \
    || { echo "  205 refusé — voir build/p205.log" >&2; exit 1; }

# Ajouté le 19 décembre 2026. `212` : les départements divisés en plusieurs
# circonscriptions de 1945 à 1958 (loi 46-2151, tableau n° 1 : Bouches-du-Rhône,
# Pas-de-Calais, Rhône, Seine-et-Oise, Seine-Inférieure en deux, Nord en trois ;
# table `circo/liste_1945_divisions.csv`). Il redistribue les rattachements de
# `L<dep>01@1945` selon le canton : APRÈS tout ce qui pose cette liste
# (`122`, `142`, `209`, second passage de `204`).
etape "212 — départements divisés de 1945-1958"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=212 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p212.log" 2>&1 ) \
    || { echo "  212 refusé — voir build/p212.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026. `215` : les circonscriptions des trous — liste du
# département pendant les scrutins de liste, sinon la circonscription que
# portent unanimement les autres communes du canton. Elle lit tout ce que les
# étapes précédentes ont posé : DERNIÈRE ÉTAPE MÉTROPOLITAINE, après `212`.
etape "215 — circonscriptions des trous"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=215 -f "$ICI/trous_reports.sql" > "$RACINE/build/p215.log" 2>&1 \
    || { echo "  215 refusé — voir build/p215.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026 (nuit). Les villes redécoupées en 1973 ou 1982
# gardent jusqu'en 1986 les circonscriptions de la veille, à la ligne près :
# fractions de circonscription, rattachements des fractions cantonales retirés
# sur la fenêtre. Après `215`, qui pose les circonscriptions des trous.
etape "217 — circonscriptions des villes coupées, reportées de la veille"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=217 -f "$ICI/trous_reports.sql" > "$RACINE/build/p217.log" 2>&1 \
    || { echo "  217 refusé — voir build/p217.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026. `218` : la Corse de 1973 à 1976 sous le code 20.
# Les douze cantons créés par le décret 73-825 (2A01… 2B69) prennent leur code
# d'avant le partage (2001… 2069, dont 2063-2070 créés) jusqu'au 1er janvier
# 1976 ; Bonifacio passe en 2A07 en 1976 et en 2A-02@1978 en 1978 ; Chisa
# entre dans Prunelli-di-Fiumorbo de 1973 à 1982. Il COUPE des lignes posées
# par `75`, `95`, `161`, `179`, `214` : APRÈS TOUT, et à défaire avant de
# rejouer l'une d'elles seule.
etape "218 — la Corse de 1973 à 1976 sous le code 20"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=218 -f "$ICI/cantons.sql" > "$RACINE/build/p218.log" 2>&1 \
    || { echo "  218 refusé — voir build/p218.log" >&2; exit 1; }

# Ajouté le 20 décembre 2026. `219` : Nantes de 1968 à 1973, double compte
# 12140 / 24557 tranché pour 24557 (Adrien) ; retire les rattachements de
# 12140#4421 à #4426 sur la fenêtre. En fin de chaîne, après tout ce qui pose
# des fractions COG.
etape "219 — Nantes 1968-1973 : fractions 24557 seules"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=219 -f "$ICI/villes.sql" > "$RACINE/build/p219.log" 2>&1 \
    || { echo "  219 refusé — voir build/p219.log" >&2; exit 1; }

# Ajouté le 21 décembre 2026. `220` : Vincennes, Fontenay-sous-Bois et
# Villejuif 1976-1985, la circonscription de 1967 de la ville entière posée
# sur ses fractions cantonales de 1976 qui n'en avaient pas.
etape "220 — Val-de-Marne 1976-1985 : circonscriptions de 1967 des fractions"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=220 -f "$ICI/villes.sql" > "$RACINE/build/p220.log" 2>&1 \
    || { echo "  220 refusé — voir build/p220.log" >&2; exit 1; }

# Ajouté le 21 décembre 2026. `223` : Toulon 1973-1998, les cantons I, II et
# VI à IX du décret 73-771 (joué AVANT `221`, qui sinon prendrait ces fractions
# pour des fractions sans canton).
etape "223 — Toulon 1973-1998 : cantons I, II, VI à IX"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=223 -f "$ICI/villes.sql" > "$RACINE/build/p223.log" 2>&1 \
    || { echo "  223 refusé — voir build/p223.log" >&2; exit 1; }

# Ajouté le 21 décembre 2026. `221` : dans douze villes coupées, la
# circonscription d'une fraction commence avec son premier canton (sans quoi
# `99` refuse la découpe de la ville).
etape "221 — Circonscriptions des fractions ramenées à leur premier canton"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=221 -f "$ICI/villes.sql" > "$RACINE/build/p221.log" 2>&1 \
    || { echo "  221 refusé — voir build/p221.log" >&2; exit 1; }

# Ajouté le 21 décembre 2026. `222` : huit villes entières dans un canton,
# dont la circonscription n'était portée que par des fractions sans canton.
etape "222 — Circonscription de l'atome entier, huit villes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=222 -f "$ICI/villes.sql" > "$RACINE/build/p222.log" 2>&1 \
    || { echo "  222 refusé — voir build/p222.log" >&2; exit 1; }

# Ajouté le 22 décembre 2026. `224` : les cantons qui manquaient aux fractions
# découpées en décembre 2026 (Poitiers, Perpignan, Reims, Strasbourg…). Va avec
# le lot 2 de `217`, sans quoi il ouvre des trous de circonscription. Toulon
# 1964 et Pau 1968 sont de côté, faute de source (`-v sans_source=1`).
etape "224 — cantons manquants des villes découpées"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=224 -f "$ICI/villes.sql" > "$RACINE/build/p224.log" 2>&1 \
    || { echo "  224 refusé — voir build/p224.log" >&2; exit 1; }

# Ajouté le 22 décembre 2026. `225` : Le Havre-Est en 1864, Lomme dans Lille en
# 2001, Douai-Nord-Est en 1994, Lyon 1954 sans la commune entière.
etape "225 — Le Havre, Lille, Douai, Lyon : rattachements qui empêchent la découpe"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=225 -f "$ICI/villes.sql" > "$RACINE/build/p225.log" 2>&1 \
    || { echo "  225 refusé — voir build/p225.log" >&2; exit 1; }

# Ajouté le 22 décembre 2026. `231` : Rennes, Brest, Chambéry, Belfort,
# Chartres, Caen, Idron, les cantons de 1967-1992 que les lignes attendaient
# (ancres de `98`, fractions de circonscription de `217`).
etape "231 — cantons de 1967-1992 de sept villes découpées"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=231 -f "$ICI/villes.sql" > "$RACINE/build/p231.log" 2>&1 \
    || { echo "  231 refusé — voir build/p231.log" >&2; exit 1; }

# Ajouté le 22 décembre 2026. `237` : Angers 1964-1973, Feytiat, Liévin 1975, la
# rive droite de Bordeaux avant 1865 (sa fraction est créée avant `98`).
etape "237 — Angers, Feytiat, Liévin, rive droite de Bordeaux"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=237 -f "$ICI/villes.sql" > "$RACINE/build/p237.log" 2>&1 \
    || { echo "  237 refusé — voir build/p237.log" >&2; exit 1; }

# Ajouté le 22 décembre 2026. `226` : erreurs de canton d'avant 1955, trois
# restes de circonscription. Repeint des lignes de `211`, `216` et `218` : après
# elles. `227` : les cantons de la Seine et de Paris, `228` : ceux de la Moselle
# française et ses circonscriptions, 1815-1870. `227` lit la vie des atomes sur
# leurs circonscriptions, fractions de Belleville comprises : après `91` et `98`.
# `229` : Villeurbanne et ses voisines en Isère, Montbéliard, L'Aubépin, Andillé.
# `230` : Mulhouse 1941-1958, Calais 1941-1968.
# `232` : communes entières rattachées en double de leurs fractions.
# `234` : communes blanches sur la carte des cantons (Pont-Péan, Les Ulis…).
# `236` : noms de canton d'un décret de 1958-1991, posés avant 1999.
# `238` : six communes avant leur création ou pendant leur réunion à une voisine.
# `241` : la Vendée avant la loi du 21 juillet 1824.
for n in 226 227 228 229 230 232 234 235 236 238 241; do
    etape "$n — cantons d'avant 1955 et d'avant 1870 (cantons.sql)"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=$n -f "$ICI/cantons.sql" > "$RACINE/build/p$n.log" 2>&1 \
        || { echo "  $n refusé — voir build/p$n.log" >&2; exit 1; }
done

# Ajouté le 22 décembre 2026. `233` : six communes rurales de Rennes-Sud-Est et
# de Rennes-Nord-Ouest dans la circonscription de leur canton, 1928-1940. Lit
# les cantons corrigés par `114` et suit `123`.
etape "233 — Rennes 1928-1940 : circonscription des communes rurales"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=233 -f "$ICI/avant_1945.sql" > "$RACINE/build/p233.log" 2>&1 \
    || { echo "  233 refusé — voir build/p233.log" >&2; exit 1; }

etape "239 — Lens 1902-1910 : le canton et la ville divisés"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=239 -f "$ICI/avant_1945.sql" > "$RACINE/build/p239.log" 2>&1 \
    || { echo "  239 refusé — voir build/p239.log" >&2; exit 1; }

etape "240 — l'arrondissement de Grasse dans le Var, 1815-1863"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=240 -f "$ICI/avant_1945.sql" > "$RACINE/build/p240.log" 2>&1 \
    || { echo "  240 refusé — voir build/p240.log" >&2; exit 1; }

etape "242 — Saint-Dié divisée par la Meurthe, 1881-1885 et 1889-1919"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=242 -f "$ICI/avant_1945.sql" > "$RACINE/build/p242.log" 2>&1 \
    || { echo "  242 refusé — voir build/p242.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `247` : 1860 montre le comté de Nice seul, ses quatre
# collèges sardes de mars ; Grasse et la circonscription unique partent de 1861. Après `240`.
etape "247 — le comté de Nice en 1860"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=247 -f "$ICI/avant_1945.sql" > "$RACINE/build/p247.log" 2>&1 \
    || { echo "  247 refusé — voir build/p247.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `248` : 1815 montre les Ardennes avec leurs huit cantons
# cédés en novembre (Philippeville, Couvin, Bouillon…). Après `106` et `107`.
etape "248 — les Ardennes de 1815"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=248 -f "$ICI/avant_1945.sql" > "$RACINE/build/p248.log" 2>&1 \
    || { echo "  248 refusé — voir build/p248.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `249` : Lisieux-1 en Calvados-1, Lisieux-2 en Calvados-2.
etape "249 — Lisieux partagée, 1919-1924"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=249 -f "$ICI/avant_1945.sql" > "$RACINE/build/p249.log" 2>&1 \
    || { echo "  249 refusé — voir build/p249.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `250` : 1815 montre le Bas-Rhin avec Landau, Candel et Bergzabern.
etape "250 — le Bas-Rhin de 1815"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=250 -f "$ICI/avant_1945.sql" > "$RACINE/build/p250.log" 2>&1 \
    || { echo "  250 refusé — voir build/p250.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `251` : l'île d'Oléron à La Rochelle, et non à Marennes. Après `106`.
etape "251 — l'île d'Oléron à La Rochelle, 1815-1831"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=251 -f "$ICI/avant_1945.sql" > "$RACINE/build/p251.log" 2>&1 \
    || { echo "  251 refusé — voir build/p251.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `258` : Montbazon dans la 2e d'Indre-et-Loire, et non la 3e. Après `106`.
etape "258 — Montbazon dans la 2e d'Indre-et-Loire, 1852-1869"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=258 -f "$ICI/avant_1945.sql" > "$RACINE/build/p258.log" 2>&1 \
    || { echo "  258 refusé — voir build/p258.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `261` : Castelmoron-sur-Lot dans la 3e du Lot-et-Garonne, et non la 5e. Après `106`.
etape "261 — Castelmoron-sur-Lot dans la 3e du Lot-et-Garonne, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=261 -f "$ICI/avant_1945.sql" > "$RACINE/build/p261.log" 2>&1 \
    || { echo "  261 refusé — voir build/p261.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `264` : le canton de Grand-Champ, 1831-1848. Après `106`.
etape "264 — Grand-Champ dans la 2e du Morbihan, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=264 -f "$ICI/avant_1945.sql" > "$RACINE/build/p264.log" 2>&1 \
    || { echo "  264 refusé — voir build/p264.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `271` : le canton d'Albert, 1852-1857. Après `106`.
etape "271 — Albert dans la 5e de la Somme, 1852-1857"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=271 -f "$ICI/avant_1945.sql" > "$RACINE/build/p271.log" 2>&1 \
    || { echo "  271 refusé — voir build/p271.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `273` : le canton de Blanquefort, 1852-1857. Après `106`.
etape "273 — Blanquefort dans la 2e de la Gironde, 1852-1857"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=273 -f "$ICI/avant_1945.sql" > "$RACINE/build/p273.log" 2>&1 \
    || { echo "  273 refusé — voir build/p273.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `274` : le canton de Noailles, 1863-1869. Après `106`.
etape "274 — Noailles dans la 1re de l'Oise, 1863-1869"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=274 -f "$ICI/avant_1945.sql" > "$RACINE/build/p274.log" 2>&1 \
    || { echo "  274 refusé — voir build/p274.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `275` : le canton de Noailles, 1869-1870. Après `106`.
etape "275 — Noailles dans la 1re de l'Oise, 1869-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=275 -f "$ICI/avant_1945.sql" > "$RACINE/build/p275.log" 2>&1 \
    || { echo "  275 refusé — voir build/p275.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `276` : le canton de Dannemarie, 1863-1869. Après `106`.
etape "276 — Dannemarie dans la 3e du Haut-Rhin, 1863-1869"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=276 -f "$ICI/avant_1945.sql" > "$RACINE/build/p276.log" 2>&1 \
    || { echo "  276 refusé — voir build/p276.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `277` : le canton de Tarare, 1852-1857. Après `106`.
etape "277 — Tarare dans la 4e du Rhône, 1852-1857"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=277 -f "$ICI/avant_1945.sql" > "$RACINE/build/p277.log" 2>&1 \
    || { echo "  277 refusé — voir build/p277.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `278` : le canton de Tarare, 1857-1863. Après `106`.
etape "278 — Tarare dans la 4e du Rhône, 1857-1863"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=278 -f "$ICI/avant_1945.sql" > "$RACINE/build/p278.log" 2>&1 \
    || { echo "  278 refusé — voir build/p278.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `279` : Villeurbanne, Bron, Vaulx-en-Velin et Vénissieux, 1852-1857. Après `106` (38 et 69).
etape "279 — Villeurbanne et ses voisines dans la 4e de l'Isère, 1852-1857"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=279 -f "$ICI/avant_1945.sql" > "$RACINE/build/p279.log" 2>&1 \
    || { echo "  279 refusé — voir build/p279.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `280` : le canton d'Issy-l'Évêque, 1863-1870. Après `106`.
etape "280 — Issy-l'Évêque dans la 3e de Saône-et-Loire, 1863-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=280 -f "$ICI/avant_1945.sql" > "$RACINE/build/p280.log" 2>&1 \
    || { echo "  280 refusé — voir build/p280.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `281` : le canton de Marolles-les-Braults, 1831-1848. Après `106`.
etape "281 — Marolles-les-Braults dans la 7e de la Sarthe, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=281 -f "$ICI/avant_1945.sql" > "$RACINE/build/p281.log" 2>&1 \
    || { echo "  281 refusé — voir build/p281.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `282` : le canton de Le Mans-2, 1831-1848. Après `106`.
etape "282 — Le Mans-2 dans la 2e de la Sarthe, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=282 -f "$ICI/avant_1945.sql" > "$RACINE/build/p282.log" 2>&1 \
    || { echo "  282 refusé — voir build/p282.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `283` : La Suze-sur-Sarthe et Écommoy, 1831-1848. Après `106`.
etape "283 — La Suze-sur-Sarthe et Écommoy dans la 3e de la Sarthe, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=283 -f "$ICI/avant_1945.sql" > "$RACINE/build/p283.log" 2>&1 \
    || { echo "  283 refusé — voir build/p283.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `284` : Ballon et Marolles-les-Braults, 1852-1870. Après `106`.
etape "284 — Ballon et Marolles-les-Braults dans la 1re de la Sarthe, 1852-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=284 -f "$ICI/avant_1945.sql" > "$RACINE/build/p284.log" 2>&1 \
    || { echo "  284 refusé — voir build/p284.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `286` : le canton de Cologne, 1831-1848. Après `106`.
etape "286 — Cologne dans la 4e du Gers, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=286 -f "$ICI/avant_1945.sql" > "$RACINE/build/p286.log" 2>&1 \
    || { echo "  286 refusé — voir build/p286.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `287` : Brie-Comte-Robert et Tournan-en-Brie, 1852-1863. Après `106`.
etape "287 — Brie-Comte-Robert et Tournan-en-Brie dans la 1re de Seine-et-Marne, 1852-1863"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=287 -f "$ICI/avant_1945.sql" > "$RACINE/build/p287.log" 2>&1 \
    || { echo "  287 refusé — voir build/p287.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `288` : le canton de Marly-le-Roi, 1815-1820. Après `106`.
etape "288 — Marly-le-Roi dans le collège unique de Versailles, 1815-1820"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=288 -f "$ICI/avant_1945.sql" > "$RACINE/build/p288.log" 2>&1 \
    || { echo "  288 refusé — voir build/p288.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `289` : Marly-le-Roi, 1820-1831 et 1831-1848. Après `106`.
etape "289 — Marly-le-Roi dans la 4e de Seine-et-Oise (1820-1831), puis la 2e (1831-1848)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=289 -f "$ICI/avant_1945.sql" > "$RACINE/build/p289.log" 2>&1 \
    || { echo "  289 refusé — voir build/p289.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `292` : quatre cantons de la Somme, 1857-1863. Après `106`.
etape "292 — Somme 1857-1863 : Gamaches, Hallencourt, Moyenneville (1re), Albert (5e)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=292 -f "$ICI/avant_1945.sql" > "$RACINE/build/p292.log" 2>&1 \
    || { echo "  292 refusé — voir build/p292.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `293` : cinq cantons de la Somme, 1863-1870. Après `106`.
etape "293 — Somme 1863-1870 : Gamaches, Hallencourt, Moyenneville (1re), Albert (5e), Conty (4e)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=293 -f "$ICI/avant_1945.sql" > "$RACINE/build/p293.log" 2>&1 \
    || { echo "  293 refusé — voir build/p293.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `294` : Toulon 1928-1940, coupé en trois circonscriptions
# (ses fractions sont créées avant `98`).
etape "294 — Toulon 1928-1940 : le 1er canton partagé entre la 1re et la 2e"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=294 -f "$ICI/avant_1945.sql" > "$RACINE/build/p294.log" 2>&1 \
    || { echo "  294 refusé — voir build/p294.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `295` : le Vaucluse de 1820-1831. Après `106`.
etape "295 — Vaucluse 1820-1831 : la 1re au sud, la 2e au nord"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=295 -f "$ICI/avant_1945.sql" > "$RACINE/build/p295.log" 2>&1 \
    || { echo "  295 refusé — voir build/p295.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `296` : deux cantons de la Vendée, 1815-1820. Après `106`.
etape "296 — Vendée 1815 : Rocheservière et Le Poiré-sur-Vie dans Napoléon"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=296 -f "$ICI/avant_1945.sql" > "$RACINE/build/p296.log" 2>&1 \
    || { echo "  296 refusé — voir build/p296.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `297` : cinq départements numérotés en 1831-1848. Après `106`.
etape "297 — 1831-1848 : les numéros de l'atlas (77, 79, 84, 86, 89)"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=297 -f "$ICI/avant_1945.sql" > "$RACINE/build/p297.log" 2>&1 \
    || { echo "  297 refusé — voir build/p297.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `298` : l'Yonne de 1820-1831. Après `106`.
etape "298 — Yonne 1820-1831 : la 1re au nord, la 2e au milieu"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=298 -f "$ICI/avant_1945.sql" > "$RACINE/build/p298.log" 2>&1 \
    || { echo "  298 refusé — voir build/p298.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `304` : Le Grand-Lemps dans la 3e de l'Isère, 1869-1870. Après `106`.
etape "304 — Le Grand-Lemps dans la 3e de l'Isère, 1869-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=304 -f "$ICI/avant_1945.sql" > "$RACINE/build/p304.log" 2>&1 \
    || { echo "  304 refusé — voir build/p304.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `308` : Vaugneray dans la 3e du Rhône, 1869-1870. Après `106`.
etape "308 — Vaugneray dans la 3e du Rhône, 1869-1870"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=308 -f "$ICI/avant_1945.sql" > "$RACINE/build/p308.log" 2>&1 \
    || { echo "  308 refusé — voir build/p308.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `259` : la Loire, Saint-Héand en 1869 et Saint-Étienne-1 réduite à la ville, 1876-1893. Après `106`.
etape "259 — la Loire : Saint-Héand en 1869, Saint-Étienne de 1876 à 1893"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=259 -f "$ICI/avant_1945.sql" > "$RACINE/build/p259.log" 2>&1 \
    || { echo "  259 refusé — voir build/p259.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `252` : le canton de Briec dans la 4e du Finistère, et non la 3e. Après `106`.
etape "252 — Briec dans la 4e du Finistère, 1820-1831"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=252 -f "$ICI/avant_1945.sql" > "$RACINE/build/p252.log" 2>&1 \
    || { echo "  252 refusé — voir build/p252.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `254` : la Savoie de 1860 dans ses dix-huit collèges sardes. Après `106`.
etape "254 — la Savoie et la Haute-Savoie en 1860"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=254 -f "$ICI/avant_1945.sql" > "$RACINE/build/p254.log" 2>&1 \
    || { echo "  254 refusé — voir build/p254.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `307` : le Mont-Blanc en 1815 (code MB) et la Savoie sarde de 1848 à 1860. Après `254`.
etape "307 — le Mont-Blanc en 1815, la Savoie sarde 1848-1860"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=307 -f "$ICI/avant_1945.sql" > "$RACINE/build/p307.log" 2>&1 ) \
    || { echo "  307 refusé — voir build/p307.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `255` : 1815 montre le Nord et la Moselle avec leurs sept cantons cédés. Après `248`.
etape "255 — le Nord et la Moselle de 1815"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=255 -f "$ICI/avant_1945.sql" > "$RACINE/build/p255.log" 2>&1 \
    || { echo "  255 refusé — voir build/p255.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `305` : Metz-2 dans la 1re de la Moselle, 1831-1848. Après `228`.
etape "305 — Metz-2 dans la 1re de la Moselle, 1831-1848"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=305 -f "$ICI/avant_1945.sql" > "$RACINE/build/p305.log" 2>&1 \
    || { echo "  305 refusé — voir build/p305.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `306` : Schiltigheim dans la 3e du Bas-Rhin, 1820-1831. Après `106`.
etape "306 — Schiltigheim dans la 3e du Bas-Rhin, 1820-1831"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=306 -f "$ICI/avant_1945.sql" > "$RACINE/build/p306.log" 2>&1 \
    || { echo "  306 refusé — voir build/p306.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `266` : les cantons cédés en 1815 par anciennes communes, au lieu du croquis. Après `248`, `250` et `255`.
etape "266 — les cantons cédés en 1815, par anciennes communes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=266 -f "$ICI/avant_1945.sql" > "$RACINE/build/p266.log" 2>&1 \
    || { echo "  266 refusé — voir build/p266.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `272` : les cantons cédés en 1815, commune par commune. Après `266`.
etape "272 — les cantons cédés en 1815, commune par commune"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=272 -f "$ICI/avant_1945.sql" > "$RACINE/build/p272.log" 2>&1 \
    || { echo "  272 refusé — voir build/p272.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `267` : Montbéliard et Audincourt dans le Haut-Rhin en 1815. Après `106`, `107` et `229`.
etape "267 — Montbéliard et Audincourt dans le Haut-Rhin en 1815"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=267 -f "$ICI/avant_1945.sql" > "$RACINE/build/p267.log" 2>&1 \
    || { echo "  267 refusé — voir build/p267.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `268` : le 1er canton de Lyon, 1820-1831. Après `106` et `204`.
etape "268 — le 1er canton de Lyon dans la 2e du Rhône, 1820-1831"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=268 -f "$ICI/avant_1945.sql" > "$RACINE/build/p268.log" 2>&1 \
    || { echo "  268 refusé — voir build/p268.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `269` : le canton de Louhans, 1820-1831. Après `106`.
etape "269 — Louhans dans la 1re de Saône-et-Loire, 1820-1831"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=269 -f "$ICI/avant_1945.sql" > "$RACINE/build/p269.log" 2>&1 \
    || { echo "  269 refusé — voir build/p269.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `270` : la Seine-et-Marne renumérotée, 1820-1831. Après `106`.
etape "270 — Seine-et-Marne 1820-1831 : 1re au nord, 2e à l'est, 3e à l'ouest"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=270 -f "$ICI/avant_1945.sql" > "$RACINE/build/p270.log" 2>&1 \
    || { echo "  270 refusé — voir build/p270.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `253` : Saujon à Saintes, et non à Marennes (loi du 21 juillet 1927).
etape "253 — Saujon dans la circonscription de Saintes, 1928-1940"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=253 -f "$ICI/avant_1945.sql" > "$RACINE/build/p253.log" 2>&1 \
    || { echo "  253 refusé — voir build/p253.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `257` : Bordeaux 1928-1940, le 5e canton partagé par la
# rue Sainte-Catherine. APRÈS `123`, dont il retire les sept rattachements de Bordeaux.
etape "257 — Bordeaux 1928-1940 : le 5e canton partagé entre la 2e et la 3e"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=257 -f "$ICI/avant_1945.sql" > "$RACINE/build/p257.log" 2>&1 \
    || { echo "  257 refusé — voir build/p257.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `260` : Saint-Étienne 1928-1940, le 1er bureau du canton
# Sud-Ouest en 3e. APRÈS `123`, dont il retire les quatre rattachements de la ville.
etape "260 — Saint-Étienne 1928-1940 : le canton Sud-Ouest partagé entre la 2e et la 3e"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=260 -f "$ICI/avant_1945.sql" > "$RACINE/build/p260.log" 2>&1 \
    || { echo "  260 refusé — voir build/p260.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `285` : Le Havre 1928-1940, coupé entre la 1re et la 2e
# (le 4e canton partagé). Retire à la commune l'unité fictive « Le Havre (1-2) ».
etape "285 — Le Havre 1928-1940 : le 4e canton partagé entre la 1re et la 2e"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=285 -f "$ICI/avant_1945.sql" > "$RACINE/build/p285.log" 2>&1 \
    || { echo "  285 refusé — voir build/p285.log" >&2; exit 1; }

# Ajouté le 24 octobre 2026. `126` pose les circonscriptions des quatre DOM de
# 1946 à 1986 (liste départementale, puis 1958 commune par commune). Il écrit
# dans les tables `om_*` que `40` recrée : il passe après lui, et seulement
# s'il est passé.
if $PSQL -Atc "SELECT to_regclass('histgis.om_atom') IS NOT NULL" | grep -q t; then
    # `126` et `129` relisent toute la trame : les communes coupées par `301`
    # sont d'abord recousues (sans effet si `40` vient de recréer les tables).
    $PSQL -P pager=off -1 -v defaire=1 \
          -v etape=301 -f "$ICI/outremer.sql" > "$RACINE/build/p301_defaire.log" 2>&1 \
        || { echo "  301 (retrait) refusé — voir build/p301_defaire.log" >&2; exit 1; }
    etape "126 — circonscriptions d'outre-mer 1946-1986"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=126 -f "$ICI/outremer.sql" > "$RACINE/build/p126.log" 2>&1 \
        || { echo "  126 refusé — voir build/p126.log" >&2; exit 1; }
    # `129` : les villes d'outre-mer partagées entre cantons ou circonscriptions,
    # en unités réunies (« Saint-Denis (ville à plusieurs cantons…) »).
    etape "129 — villes partagées d'outre-mer"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=129 -f "$ICI/outremer.sql" > "$RACINE/build/p129.log" 2>&1 \
        || { echo "  129 refusé — voir build/p129.log" >&2; exit 1; }
    # `290` : Mayotte, 2011-2012, absente du fichier du ministère que lit `40`.
    etape "290 — cantons et circonscriptions de Mayotte"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=290 -f "$ICI/outremer.sql" > "$RACINE/build/p290.log" 2>&1 \
        || { echo "  290 refusé — voir build/p290.log" >&2; exit 1; }
    # `291` : la même, de 1977 (premier député, premiers cantons) à 2011.
    etape "291 — Mayotte depuis 1977"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=291 -f "$ICI/outremer.sql" > "$RACINE/build/p291.log" 2>&1 \
        || { echo "  291 refusé — voir build/p291.log" >&2; exit 1; }
    # `299` : la Guadeloupe et la Martinique avant 1946, deux circonscriptions.
    etape "299 — Guadeloupe et Martinique, 1881-1946"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=299 -f "$ICI/outremer.sql" > "$RACINE/build/p299.log" 2>&1 \
        || { echo "  299 refusé — voir build/p299.log" >&2; exit 1; }
    # `300` : La Réunion avant 1946, même modèle.
    etape "300 — La Réunion, 1881-1946"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=300 -f "$ICI/outremer.sql" > "$RACINE/build/p300.log" 2>&1 \
        || { echo "  300 refusé — voir build/p300.log" >&2; exit 1; }
    # `301` : Fort-de-France coupée en deux (1986-2012). Après `129`, dont elle
    # retire un rattachement ; `126` et `129` refusent de passer par-dessus.
    etape "301 — communes d'outre-mer coupées"
    $PSQL -P pager=off -1 -v appliquer=1 \
          -v etape=301 -f "$ICI/outremer.sql" > "$RACINE/build/p301.log" 2>&1 \
        || { echo "  301 refusé — voir build/p301.log" >&2; exit 1; }
    # Ajouté le 25 octobre 2026. `135` : la Polynésie française et la
    # Nouvelle-Calédonie, atomes et circonscriptions 1945-2012. Il lit deux
    # trames que `charger_pacifique.sh` charge ; sans elles, il est sauté.
    if $PSQL -Atc "SELECT to_regclass('histgis.om_pf_src') IS NOT NULL
                      AND to_regclass('histgis.om_nc_src') IS NOT NULL" | grep -q t; then
        etape "135 — Polynésie française et Nouvelle-Calédonie"
        $PSQL -P pager=off -1 -v appliquer=1 \
              -v etape=135 -f "$ICI/outremer.sql" > "$RACINE/build/p135.log" 2>&1 \
            || { echo "  135 refusé — voir build/p135.log" >&2; exit 1; }
    else
        echo "  trames du Pacifique absentes — 135 sauté" \
             "(bash sql/charger_pacifique.sh)." >&2
    fi
else
    echo "  om_atom absente — 126, 129, 135, 290, 291, 299, 300 et 301 sautés." >&2
fi

# Ajouté le 22 décembre 2026. `243` : les circonscriptions de 2012 qui partagent un
# canton (Metz, Strasbourg, Lyon, Saint-Priest) ou un arrondissement (Paris, dont la
# trame des quartiers est prolongée jusqu'à la fin de 2012). Après `103`, `217`.
etape "243 — circonscriptions partagées de 2012"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=243 -f "$ICI/circo_1986_2012.sql" > "$RACINE/build/p243.log" 2>&1 \
    || { echo "  243 refusé — voir build/p243.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `244` : cinq fractions nées d'un numéro de canton mal lu
# dans le recensement de 1968. En fin de chaîne : le bon canton doit être posé partout.
etape "244 — fractions fantômes du recensement de 1968"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=244 -f "$ICI/cantons.sql" > "$RACINE/build/p244.log" 2>&1 \
    || { echo "  244 refusé — voir build/p244.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `245` : cantons d'Échirolles et de Saint-Martin-d'Hères,
# 1973-1985. Après `villes.sql § 144` (noms de 3847 et 3854) et `cantons.sql § 211`.
etape "245 — Échirolles et Saint-Martin-d'Hères, 1973-1985"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=245 -f "$ICI/cantons.sql" > "$RACINE/build/p245.log" 2>&1 \
    || { echo "  245 refusé — voir build/p245.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `246` : Montreuil en trois cantons, 1968-1976. Sa fraction
# `23806#9325` naît au § 181, avant `98`.
etape "246 — Montreuil, 1968-1976"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=246 -f "$ICI/villes.sql" > "$RACINE/build/p246.log" 2>&1 \
    || { echo "  246 refusé — voir build/p246.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `256` : canton faux sur une période (sept
# communes, 1968-1999). Après `81`, `133` et `214`.
etape "256 — canton d'une période faux : sept communes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=256 -f "$ICI/cantons.sql" > "$RACINE/build/p256.log" 2>&1 \
    || { echo "  256 refusé — voir build/p256.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `262` : Lisieux-III né en 1992, Le Muy et Saint-Raphaël dès
# 1973, Allauch, Le Mesnil-Ozenne. Après `216`, `194` et `144`, qu'il corrige.
etape "262 — Lisieux-III, Le Muy, Saint-Raphaël, Allauch, Le Mesnil-Ozenne"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=262 -f "$ICI/cantons.sql" > "$RACINE/build/p262.log" 2>&1 \
    || { echo "  262 refusé — voir build/p262.log" >&2; exit 1; }

# Ajouté le 23 décembre 2026. `263` : Mareuil-le-Port (51) à Châtillon jusqu'en 1824,
# circonscription de Châtillon jusqu'en 1831. Après `106` et `107`, qu'il corrige.
etape "263 — Mareuil-le-Port à Châtillon-sur-Marne jusqu'en 1824"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=263 -f "$ICI/cantons.sql" > "$RACINE/build/p263.log" 2>&1 \
    || { echo "  263 refusé — voir build/p263.log" >&2; exit 1; }

# Ajouté le 24 décembre 2026. `265` : le contour de Beauvais avant 1943 (variante ANR 0B),
# et Notre-Dame-du-Thil réduite d'autant. Après `82`, `98` et `107`.
etape "265 — Beauvais avant 1943 : le contour de l'ancienne commune"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=265 -f "$ICI/anr.sql" > "$RACINE/build/p265.log" 2>&1 \
    || { echo "  265 refusé — voir build/p265.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `303` : la Gironde en deux circonscriptions de 1951
# à 1958 (table `circo/liste_1951_divisions.csv`). Après tout ce qui pose ou lit
# la liste départementale `L3301@1945` (`212`, `215`, `256`, `262`).
etape "303 — la Gironde en deux circonscriptions, 1951-1958"
( cd "$RACINE" && $PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=303 -f "$ICI/circo_1945_1986.sql" > "$RACINE/build/p303.log" 2>&1 ) \
    || { echo "  303 refusé — voir build/p303.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `309` : la Savoie de 1860 garde ses mandements sardes, les cantons français partent de 1861. Après `254`, `307` et tout ce qui lit les cantons de 1860.
etape "309 — la Savoie de 1860 dans ses mandements sardes"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=309 -f "$ICI/avant_1945.sql" > "$RACINE/build/p309.log" 2>&1 \
    || { echo "  309 refusé — voir build/p309.log" >&2; exit 1; }

# Ajouté le 25 décembre 2026. `310` : le canton de Saint-Symphorien-sur-Coise dans la 8e de Lyon, 1902-1919.
etape "310 — Saint-Symphorien-sur-Coise dans la 8e de Lyon, 1902-1919"
$PSQL -P pager=off -1 -v appliquer=1 \
      -v etape=310 -f "$ICI/avant_1945.sql" > "$RACINE/build/p310.log" 2>&1 \
    || { echo "  310 refusé — voir build/p310.log" >&2; exit 1; }

# ============================================================================
# LES DROITS DU RÔLE DE LA CARTE — ajouté le 22 septembre 2026
# ============================================================================
# `export_web.py --role histgis_carte` et `cartes/export_partition.sh`
# descendent dans ce rôle, qui n'a que SELECT : c'est ce qui rend au moteur la
# garantie qu'un export n'écrit rien (voir `connecte()` dans export_web.py).
#
# Ces droits portent sur le SCHÉMA, et `rebuild.sh` fait `DROP SCHEMA histgis
# CASCADE` : ils partent avec lui, en silence. Les droits sur la BASE
# (CONNECT, TEMPORARY) et l'appartenance au rôle survivent, eux. Sans ce
# bloc, le premier export après une reconstruction s'arrêtait sur
# « permission denied for schema histgis » à chaque lot. Septième prérequis
# qui ne vivait qu'en commentaire, dans la docstring d'un script Python.
#
# Le rôle est créé une fois, à la main, parce qu'il appartient au cluster et
# non à la base (voir la docstring) ; ce script ne le crée pas, il le sert.
etape "droits du rôle histgis_carte (le DROP SCHEMA les a emportés)"
$PSQL <<'SQL'
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'histgis_carte') THEN
        RAISE NOTICE 'Rôle histgis_carte absent : rien à rendre. Le créer une fois '
                     '(docstring de connecte() dans cartes/export_web.py) avant '
                     'd''exporter avec --role.';
        RETURN;
    END IF;
    GRANT USAGE ON SCHEMA histgis TO histgis_carte;
    GRANT SELECT ON ALL TABLES IN SCHEMA histgis TO histgis_carte;
    RAISE NOTICE 'histgis_carte : USAGE et SELECT rendus sur le schéma histgis.';
END $$;
SQL

cat <<'FIN'

──────────────────────────────────────────────────────────────────────
Chaîne rejouée.

La mesure qui fait foi est EXTÉRIEURE :

    cd sql && ./controle_gay.sh

Repères de la chaîne sans `46`, mesurés le 20 août 2026 :

    paris perdus        4 / 414   (99,03 %)
    atomes mal placés   149  (1870)   150  (1940)
    IoU moyen           0,99302      0,99346
    non couvert 1870    205 km²  sur 39 communes

`46` doit faire BAISSER le non-couvert sans faire monter les atomes
mal placés. S'ils montent, HAC nomme une mère dont le territoire ne
vient pas — c'est ce qui a fait rejeter l'essai sur `11` — et il faut
défaire plutôt qu'expliquer. La commande est en fin de `46`.

La recette PROPRE à la complétion du 6 septembre 2026 :

    psql -f sql/diag/diag_passages.sql
    psql -v etape=85 -f sql/trous_reports.sql      # instruit, n'écrit pas

`diag_passages` doit désormais trouver une trace pour TOUTES les étapes, y
compris `25`, `37` et `40` — les trois qui n'en avaient jamais eu, faute d'un
prérequis qui ne vivait qu'en commentaire.

`85` doit trouver ZÉRO fraction à libérer. Il n'existe que parce que `79` a été
joué après `38` hors de toute chaîne ; joué dans cet ordre, `79` écarte ces six
atomes de lui-même. **S'il trouve quelque chose, c'est l'ordre de ce script qui
est faux, pas `85`.**

Puis, pour la carte :

    python3 cartes/export_web.py                     # trame ordinaire
    bash cartes/export_partition.sh                  # trame de partition
    python3 cartes/export_web.py --outremer          # si 40 est passé
FIN
