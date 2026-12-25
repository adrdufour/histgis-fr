-- ============================================================================
-- histgis — anr.sql : la trame ANR datée, la partition de la carte et les successeurs ANR
--
-- 7 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=82 -f sql/anr.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 82   la trame communale historique entre en base
--          (ancien 82_anr_geom.sql)
--   § 84   une carte sans trou et sans superposition
--          (ancien 84_carte_partition.sql)
--   § 99   les villes découpées entrent dans la carte
--          (ancien 99_partition_coupes.sql)
--   § 138  rattachements posés sur une
--          (ancien 138_fantomes_apres_fusion.sql)
--   § 169  la commune qui a absorbé des
--          (ancien 169_successeurs_avant_naissance.sql)
--   § 170  les polygones des variantes ANR
--          (ancien 170_anr_variantes_ecartees.sql)
--   § 265  Beauvais avant 1943 : le contour de l'ancienne commune
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'anr.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (82, 84, 99, 138, 169, 170, 265).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '82' AS _e82,
       :'etape' = '84' AS _e84,
       :'etape' = '99' AS _e99,
       :'etape' = '138' AS _e138,
       :'etape' = '169' AS _e169,
       :'etape' = '170' AS _e170,
       :'etape' = '265' AS _e265,
       :'etape' IN ('82', '84', '99', '138', '169', '170', '265') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans anr.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 82 — ancien 82_anr_geom.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e82
-- ============================================================================
-- histgis — anr.sql § 82 : la trame communale historique entre en base
--
--   ogr2ogr -f PostgreSQL PG:"dbname=histgis" \
--       sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg geometries_only_processed \
--       -nln histgis.anr_commune -nlt MULTIPOLYGON \
--       -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite \
--       -lco SPATIAL_INDEX=NONE -lco UNLOGGED=YES \
--       --config PG_USE_COPY YES -gt 65536
--   psql -d histgis -c 'ALTER TABLE histgis.anr_commune SET LOGGED'   -- sinon vidée par un arrêt brutal
--
--   550 Mo de géométrie, 34 millions de sommets : de dix minutes à une
--   demi-heure. `SPATIAL_INDEX=NONE` est le gros gain — ce fichier ne fait
--   AUCUN prédicat spatial sur `anr_commune`, il joint sur `id_com` et recopie
--   `geom`. Voir `sql/JOUER_82.md`.
--
--   psql -d histgis -1 -v variantes=build/anr_variantes.csv -v etape=82 -f sql/anr.sql
--
-- N'ÉCRIT PAS dans `membership`, ni dans `atom_geom`. Crée une table NOUVELLE,
-- `atom_geom_anr`, et une fonction de carte qui la préfère quand elle parle.
-- Tout est tracé dans `a82_trace` et le § 2 défait le passage précédent : le
-- fichier est rejouable seul, et se défait par un DROP.
--
-- CE QU'IL POSE, ET SUR QUELLE AUTORITÉ
-- =====================================
-- ANR-COMMUNES (Litvine / INED / Univ. Bourgogne, Zenodo 10.5281/zenodo.3727274)
-- reconstruit le polygone de chaque commune française année par année de 1790 à
-- 2020. Embargo levé le 1er septembre 2026.
--
-- Le pont n'a pas eu à être fabriqué : **`id_com` d'ANR EST l'identifiant
-- Cassini**, la clé que `atom.cassini` porte depuis le premier chargement.
-- 38 074 des 38 109 atomes non-fraction s'y retrouvent — 99,91 % — et 99,66 %
-- des noms concordent. C'est une jointure d'entiers, pas un appariement.
--
-- POURQUOI UNE TABLE DATÉE, ET PAS UN REMPLACEMENT D'`atom_geom`
-- ==============================================================
-- `atom_geom` donne UN polygone par atome, pour toujours : c'est la trame
-- GEOFLA 2011, qui n'a pas d'épaisseur temporelle. ANR en a une, et c'est
-- l'essentiel de ce qu'il apporte — une commune qui perd un hameau en 1875 a
-- deux polygones successifs. Écraser `atom_geom` jetterait cela.
--
-- `atom_geom_anr` porte donc une `periode`, et `snapshot_geom_anr(date)` choisit
-- à la date demandée. `atom_geom` reste intacte, et sert de repli (R5).
-- C'est le découplage annoncé dans ETAT.md : la géométrie bouge dans le temps
-- sans qu'un seul rattachement soit touché.
--
-- LES CINQ RÈGLES, ET CE QU'ELLES ONT COÛTÉ
-- =========================================
-- Aucune n'arbitre une frontière. Toutes se vérifient par un décompte.
--
-- R1  INTERVALLE SEMI-OUVERT [StartDt, EndDt).
--     ANR écrit la fin d'un polygone et le début du suivant sur la MÊME année :
--     Eaux-Bonnes est 1790-1861 puis 1861-2020. Tout test `Start <= a <= End`
--     compte donc deux fois toute commune dont l'édition tombe pile sur
--     l'année interrogée — 26 cas à 1870, 4 à 1940. Ce n'est pas un conflit de
--     territoire, c'est une convention d'intervalle, et elle épouse celle du
--     28 août : sur [signature, effet) c'est l'ancienne composition qui vaut.
--     COÛT MESURÉ : **zéro atome perdu**, à 1870 comme à 1940. C'était la seule
--     chose à vérifier — une règle d'intervalle qui gagne sur le recouvrement
--     en perdant des communes n'aurait fait que déplacer le problème.
--     Effet de bord à connaître : le dernier polygone d'une commune s'arrête au
--     31 décembre 2019, `EndDt` valant 2020. Sans conséquence sur 1870-1940.
--
-- R2  DÉDOUBLONNAGE EXACT sur (Poly_ID, empreinte de la géométrie, FENÊTRE).
--     66 lignes strictement identiques dans tout le jeu. Rien à arbitrer.
--
--     La fenêtre fait partie de la clé, et le banc a montré pourquoi. Sans
--     elle, 69 lignes tombaient au lieu de 66 : trois `Poly_ID` portent DEUX
--     FOIS la même géométrie sur deux fenêtres SUCCESSIVES — la commune a été
--     éditée à une date où sa forme n'a pas bougé. Les confondre coûtait deux
--     atomes à 1870 et deux à 1940, silencieusement. *Un dédoublonnage qui
--     oublie une dimension de la clé ne déduplique pas, il tronque.*
--
-- R3  VARIANTES d'un même (id_com, fenêtre) — 58 groupes, 126 polygones sur
--     tout 1790-2020. Arbitrées HORS SQL, par `anr_variantes_verdict.py`, et
--     le verdict entre ici par `build/anr_variantes.csv` : chaque ligne porte
--     la part de sa surface revendiquée par une commune TIERCE, et le motif.
--     Règle : **retenir la moins revendiquée ; à égalité, la plus grande.**
--
--     Le premier jet écartait les variantes au-dessus de 50 % et gardait la
--     plus grande des autres. Il donnait à PARIS, sur 1790-1859, sa variante de
--     66,3 km² — revendiquée à 48,6 %, sous le seuil d'un cheveu — c'est-à-dire
--     Paris après l'annexion de 1860, reporté jusqu'en 1790, avalant la moitié
--     de Vaugirard, Clichy et Auteuil. **Le seuil décidait à la place du
--     lecteur**, cinquième fois dans ce dépôt. La règle sans seuil retient la
--     variante 0H, 34,1 km², revendiquée par personne : le Paris d'avant 1860.
--     Le seuil ne sert plus qu'à l'ABSTENTION.
--
-- R4  (absorbée par R3.) BEAUVAIS, `id_com` 3332 : ses deux polygones d'avant
--     1943 sont revendiqués à 100 % par Notre-Dame-du-Thil, qui possède par
--     ailleurs son propre `id_com` 12335. Il n'y a pas deux versions de
--     Beauvais — ANR a rangé sous Beauvais un morceau de la commune qu'elle
--     absorbera, et le vrai Beauvais d'avant 1943 est ABSENT du jeu. Deux
--     autres cas de la même famille : Flipou et Senneville, dont ANR a croisé
--     les deux polygones. Ces trois groupes sont en abstention.
--     CORRIGÉ LE 24 DÉCEMBRE 2026 POUR BEAUVAIS : la variante 0B EST l'ancien
--     Beauvais. L'abstention de `82` reste ; le § 265 pose le contour après.
--
-- R5  REPLI. Un atome que ce fichier ne pourvoit pas garde sa géométrie
--     actuelle : `snapshot_geom_anr()` retombe sur `atom_geom`. La trame est
--     hybride, et les colonnes `n_anr` / `n_repli` le disent à chaque ligne.
--
--     COMBIEN D'ATOMES ? La réponse dépend de la base qu'on interroge, et il
--     faut le dire une fois pour toutes. Sur les seuls CSV de `build/`, 40 à
--     1870 dont 20 Paris. **Sur la base réelle, 486** — parce que `11`, `15`,
--     `41`, `44` et `46` y ont ajouté des atomes et prolongé des rattachements
--     vers l'arrière depuis l'extraction.
--
--     Et l'écart n'est pas un défaut d'ANR : ce sont, pour l'essentiel, des
--     communes que **notre base fait vivre en 1870 et qu'ANR ne fait naître que
--     plus tard**. `socle.sql § 11` les y a portées sur le pari qu'une commune
--     nouvelle reste dans le canton de sa mère — sa trace porte la colonne
--     `debut_reel` qui l'avoue. Là où ANR refuse un polygone, il refuse de
--     suivre notre report. `83_anr_ecart_couverture.sql` décompose les 486 et
--     mesure, source indépendante à l'appui, la part de notre couverture de
--     1870 qui relève de l'inférence et non de l'attestation.
--
-- CE QUE CE FICHIER NE FAIT PAS, ET IL FAUT LE LIRE
-- =================================================
-- 1. **Les atomes-fractions n'y entrent pas.** Une commune partagée entre deux
--    cantons donne deux atomes-fractions ; ANR livre le polygone de la commune
--    MÈRE entière et ne sait pas le découper. Les leur donner recréerait
--    exactement le double comptage qu'on vient de retirer. Les 333 fractions
--    gardent donc `atom_geom`, avec sa limite connue. L'espoir consigné le
--    9 août — « ANR résoudra les 333 fractions » — est déçu.
-- 2. **La Corse est un instantané.** 360 polygones justes au km² près
--    (8 754 contre 8 753 attendus au facteur Lambert-93), mais ZÉRO édition
--    historique, contre 27,1 % pour la France entière : ANR projette la trame
--    moderne jusqu'en 1790. Sans effet sur 1870-1940, où aucun mouvement corse
--    n'est attesté chez nous — mais à porter en légende. C'est le défaut que ce
--    dépôt a déjà nommé chez lui : *un instantané projeté n'est pas une
--    chronologie.*
-- 3. **101,0 km² de recouvrement subsistent**, contre 3 945 aujourd'hui, et ils
--    sont nommés : 93,6 pour Notre-Dame-de-Briançon, à qui ANR donne le
--    polygone de la future La Léchère tout en accordant le leur à Naves, Doucy,
--    Celliers, Pussy, Petit-Cœur et Les Avanchers ; 6,9 pour Tours face à
--    Joué-lès-Tours, Saint-Avertin et Saint-Pierre-des-Corps. **Deux communes
--    font 99,4 % du reste.** Corriger par soustraction du parent laisse 19 et
--    14 éclats : écarté. On déclare.
--
-- CE QUE LA CONFRONTATION A APPRIS SUR NOTRE PROPRE BASE
-- ======================================================
-- Des atomes que ce fichier ne pourvoit pas ne sont pas des trous d'ANR : ce
-- sont des DOUBLONS chez nous — deux atomes pour un même code INSEE, le poids
-- mort de la route `successeur` (limite 7 de METHODE.md) — et **ANR nomme le
-- survivant**. Le § 8 en liste **six**, ceux qu'ANR ne pourvoit à AUCUNE date :
-- Sebrazac, Venaco, L'Aubépin, Fonteny, Saint-Hubert, La Salvetat-Belmontet.
--
-- Trois autres — Sébazac-Concourès, Goutrens, Roches-Prémarie-Andillé — sont du
-- même tonneau mais n'y figurent pas : ANR leur donne un polygone sur une
-- fenêtre ANTÉRIEURE à 1870 (elle s'arrête en 1820, 1844, 1819), si bien qu'ils
-- sont pourvus quelque part et manquent seulement à la date qui nous intéresse.
-- **Le § 8 répond à « jamais pourvu », pas à « pourvu à cette date »** : deux
-- questions voisines et deux réponses différentes, 6 et 9.
--
-- Leur suppression est une décision séparée, qui n'est pas prise ici.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?variantes}
\else
    \set variantes 'build/anr_variantes.csv'
\endif

-- ---------------------------------------------------------------------------
-- § 1. Garde-fous. Rien ne commence sans eux.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.anr_commune') IS NULL THEN
        RAISE EXCEPTION
          'Table histgis.anr_commune absente : charger la couche geometries_only_processed du GeoPackage ANR avec ogr2ogr (voir l''en-tête).';
    END IF;
    IF to_regclass('histgis.atom') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : la base n''est pas chargée (table atom absente).';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'btree_gist') THEN
        RAISE EXCEPTION 'PRÉREQUIS : extension btree_gist (la contrainte EXCLUDE du § 4 en dépend).';
    END IF;
    IF to_regclass('histgis.atom_geom_source') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/socle.sql § 07 AVANT celui-ci (le § 5 déclare sa source dans atom_geom_source).';
    END IF;
    -- La couche « with_pseudo_territories » n'a rien à faire ici : sur
    -- 1870-1940 elle n'apporte que 2 à 4 atomes et en compte 267 de MOINS.
    IF EXISTS (SELECT 1 FROM anr_commune WHERE poly_id IS NULL) THEN
        RAISE EXCEPTION 'anr_commune : colonne poly_id absente ou vide — mauvaise couche chargée ?';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 2. Rejouabilité. Ce fichier ne touche à rien d'autre que ses propres
--      tables : les défaire suffit à défaire son passage.
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS snapshot_geom_anr(date, text);
DROP FUNCTION IF EXISTS check_geom_anr(date);
DROP FUNCTION IF EXISTS check_geom_anr();
DROP TABLE IF EXISTS atom_geom_anr;
DROP TABLE IF EXISTS anr_variante;
DROP TABLE IF EXISTS a82_trace;

CREATE TABLE a82_trace (
    quoi text NOT NULL,
    n    bigint,
    note text,
    pose timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- § 3. R3 : le verdict des variantes, calculé hors SQL et importé tel quel.
--
--      Le calcul demande de mesurer, pour chaque variante, la part de sa
--      surface que revendique une commune TIERCE valide sur la même fenêtre.
--      C'est une mesure de voisinage, pas une règle : elle est faite par
--      `extraction/anr/anr_variantes_verdict.py`, elle est relisible ligne à
--      ligne, et elle entre ici comme une donnée.
-- ---------------------------------------------------------------------------
CREATE TABLE anr_variante (
    id_com          integer NOT NULL,
    nom             text,
    poly_id         text PRIMARY KEY,
    an_debut        integer NOT NULL,
    an_fin          integer NOT NULL,
    km2             numeric,
    pct_revendique  numeric,
    revendique_par  text,
    verdict         text NOT NULL
);

\set cmd '\\copy anr_variante FROM ' :'variantes' ' WITH (FORMAT csv, HEADER true)'
:cmd

INSERT INTO a82_trace (quoi, n, note)
SELECT 'variantes lues', count(*),
       count(*) FILTER (WHERE verdict = 'retenu') || ' retenues, '
    || count(*) FILTER (WHERE verdict = 'ecarte : aucune variante libre') || ' en abstention'
FROM anr_variante;

-- ---------------------------------------------------------------------------
-- § 4. `atom_geom_anr` — un polygone par (atome, période), et la contrainte
--      qui interdit structurellement d'en avoir deux.
--
--      `EXCLUDE (atom_id WITH =, periode WITH &&)` n'est pas une recette : une
--      recette se lit après coup, une contrainte refuse l'écriture. C'est elle
--      qui garantit ce que la mesure du 1er septembre avait constaté à la main
--      — un polygone par id_com, 37 624 pour 37 624 (dont 37 618 rejoignent
--      un atome non-fraction : six id_com d'ANR n'en ont aucun chez nous).
-- ---------------------------------------------------------------------------
CREATE TABLE atom_geom_anr (
    atom_id  text        NOT NULL REFERENCES atom(atom_id) ON DELETE CASCADE,
    periode  daterange   NOT NULL,
    geom     geometry(MultiPolygon, 2154) NOT NULL,
    poly_id  text        NOT NULL,
    pseudo_t boolean     NOT NULL DEFAULT false,
    source   text        NOT NULL DEFAULT 'anr',
    EXCLUDE USING gist (atom_id WITH =, periode WITH &&)
);

WITH brut AS (
    SELECT an.id_com::text                          AS id_com,
           an.poly_id,
           (nullif(an.startdt::text, ''))::numeric::int AS an_debut,
           (nullif(an.enddt::text,   ''))::numeric::int AS an_fin,
           coalesce(an.pseudo_t::boolean, false)     AS pseudo_t,
           ST_Multi(an.geom)                         AS geom
    FROM   anr_commune an
    WHERE  an.geom IS NOT NULL
), bornes AS (                       -- R1 : fenêtre non vide, semi-ouverte
    SELECT * FROM brut
    WHERE  an_debut IS NOT NULL AND an_fin IS NOT NULL AND an_fin > an_debut
), arbitre AS (                      -- R3 : les variantes écartées sortent ici
    SELECT b.*
    FROM   bornes b
    LEFT   JOIN anr_variante v ON v.poly_id = b.poly_id
    WHERE  v.poly_id IS NULL OR v.verdict = 'retenu'
), unique_poly AS (                  -- R2 : doublons exacts, FENÊTRE COMPRISE
    SELECT DISTINCT ON (poly_id, md5(ST_AsBinary(geom)), an_debut, an_fin) *
    FROM   arbitre
    ORDER  BY poly_id, md5(ST_AsBinary(geom)), an_debut, an_fin
)
INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t)
SELECT a.atom_id,
       daterange(make_date(u.an_debut, 1, 1), make_date(u.an_fin, 1, 1), '[)'),
       u.geom,
       u.poly_id,
       u.pseudo_t
FROM   unique_poly u
JOIN   atom a ON a.cassini = u.id_com
WHERE  NOT a.fraction;               -- ANR ne sait pas découper une fraction

CREATE INDEX atom_geom_anr_geom_idx ON atom_geom_anr USING gist (geom);
CREATE INDEX atom_geom_anr_atom_idx ON atom_geom_anr (atom_id);
ANALYZE atom_geom_anr;

INSERT INTO a82_trace (quoi, n, note)
SELECT 'polygones posés', count(*), count(DISTINCT atom_id) || ' atomes pourvus'
FROM   atom_geom_anr;

-- ---------------------------------------------------------------------------
-- § 5. Déclarer la source, pour que `atom_geom_source` reste le registre.
-- ---------------------------------------------------------------------------
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('anr', '82_anr_geom.sql',
     'ANR-COMMUNES 22042026, couche only_processed, sous R1-R3 ; géométrie datée dans atom_geom_anr')
ON CONFLICT (source) DO NOTHING;

-- ---------------------------------------------------------------------------
-- § 6. `snapshot_geom_anr(date, niveau)` — la carte, avec la trame historique.
--
--      Même signature que `snapshot_geom()`, deux colonnes en plus :
--      `n_anr` dit combien d'atomes de l'unité tiennent leur polygone d'ANR, et
--      `n_repli` combien retombent sur `atom_geom` (R5). Une unité dont
--      `n_repli` est grand n'est pas fausse, elle est moins bien datée — et il
--      faut pouvoir le lire sans relire ce fichier.
-- ---------------------------------------------------------------------------
CREATE FUNCTION snapshot_geom_anr(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (
    unit_id     text,
    niveau      text,
    dep         char(2),
    nom         text,
    n_atomes    bigint,
    n_anr       bigint,
    n_repli     bigint,
    n_sans_geom bigint,
    geom        geometry(MultiPolygon, 2154)
)
LANGUAGE sql STABLE AS $$
    WITH pris AS (
        SELECT m.unit_id, m.niveau, m.atom_id,
               coalesce(ga.geom, ag.geom)              AS geom,
               (ga.atom_id IS NOT NULL)                AS vient_d_anr,
               (ga.atom_id IS NULL AND ag.atom_id IS NOT NULL) AS repli
        FROM   membership m
        LEFT   JOIN atom_geom_anr ga
               ON ga.atom_id = m.atom_id AND ga.periode @> p_date
        LEFT   JOIN atom_geom ag ON ag.atom_id = m.atom_id
        WHERE  m.niveau = p_niveau
          AND  m.periode @> p_date
    )
    SELECT u.unit_id, u.niveau, u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           count(*) FILTER (WHERE p.vient_d_anr),
           count(*) FILTER (WHERE p.repli),
           count(*) FILTER (WHERE p.geom IS NULL),
           ST_Multi(ST_UnaryUnion(ST_Collect(p.geom)))
    FROM   pris p
    JOIN   unit u ON u.unit_id = p.unit_id AND u.niveau = p.niveau
    LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION snapshot_geom_anr(date, text) IS
    'Carte dissoute à une date, trame ANR quand elle parle, atom_geom en repli. Ex : SELECT unit_id, nom, n_repli, geom FROM snapshot_geom_anr(''1885-06-01'');';

-- ---------------------------------------------------------------------------
-- § 7. Les recettes. Chiffres attendus au 1er septembre 2026, mesurés hors base
--      avant écriture :
--
--        recouvrement à 1870 et à 1940 ......... 101,0 km², 11 paires
--        dont deux atomes d'un même id_com .....   0,0 km²   (contrainte § 4)
--        somme des aires ....................... 548 496 km² projetés
--        emprise nette (somme − recouvrement) .. 548 395 km²
--        étalon GEOFLA 2014, même projection ... 548 489 km²  (-0,02 %)
--
--      La trame ANR entière fait 548 932 km² ; les 548 496 sont ce qui reste une
--      fois retirés les six `id_com` qu'aucun atome non-fraction ne réclame chez
--      nous (436 km²).
--
--      Un écart sur ces lignes ne veut pas dire que la base est fausse : il veut
--      dire que ce fichier ne fait plus ce que son en-tête raconte.
--
-- DEUX PIÈGES DE COÛT, PAYÉS EN DIRECT
-- ====================================
-- La première écriture de ces recettes lisait une CTE — `WITH v AS (SELECT …
-- WHERE periode @> p_date)` — puis joignait `v` à `v` par `ST_Intersects`.
-- Élégant, et **inexécutable** : une CTE référencée plusieurs fois est
-- MATÉRIALISÉE, donc dépourvue d'index. `ST_Intersects` est pourtant
-- index-conscient — il porte son `&&` en lui —, mais il n'y avait plus d'index
-- à consulter. PostgreSQL partait sur 37 618 × 37 618 paires en boucle
-- imbriquée. Le fichier ne s'est pas trompé de résultat : il ne rendait pas la
-- main.
--
-- Le second piège était dans la même requête : `ST_Intersection` calculé DEUX
-- fois par paire, au `WHERE` puis au `sum`. D'où la sous-requête ci-dessous.
--
-- Et l'emprise passait par `ST_UnaryUnion(ST_Collect(geom))` sur 37 618
-- multipolygones — l'opération qui avait déjà fait tomber le script Python par
-- épuisement mémoire le matin même. Elle est remplacée par la somme des aires,
-- dont on retranche le recouvrement : **même nombre, et il tient dans une
-- ligne.** Une union géométrique n'est pas nécessaire pour connaître une
-- surface quand on sait déjà ce qui se recouvre.
--
-- ***Une recette qu'on ne peut pas attendre ne contrôle rien.*** Le banc ne
-- pouvait pas trouver ces trois-là : sans postgis, `ST_Intersects` y renvoie
-- `false` et le coût réel est invisible.
-- ---------------------------------------------------------------------------

-- L'index qui rend la recette possible. La contrainte EXCLUDE en pose déjà un
-- sur (atom_id, periode) ; celui-ci sert le filtre par date seul.
CREATE INDEX atom_geom_anr_periode_idx ON atom_geom_anr USING gist (periode);
ANALYZE atom_geom_anr;

-- `SET search_path` porté par la fonction elle-même, ajouté le 22 septembre
-- 2026 : appelée par `psql -c "SELECT * FROM histgis.check_...()"`, elle
-- s'exécutait avec le search_path de la SESSION, et ses appels non qualifiés
-- ne résolvaient que sur `histgis`, où le chemin avait été posé à la main
-- une fois, hors de tout script. Sur `histgis_essai` : « function ... does
-- not exist ». Une recette ne doit pas dépendre du réglage de qui la lance.
CREATE FUNCTION check_geom_anr(p_date date DEFAULT '1870-01-01')
RETURNS TABLE (controle text, valeur numeric, attendu text)
LANGUAGE sql STABLE
SET search_path = histgis, public
AS $$
    SELECT 'atomes pourvus par ANR', count(*)::numeric, '37 618 à 1870, 38 006 à 1940'
    FROM   atom_geom_anr WHERE periode @> p_date
    UNION ALL
    SELECT 'atomes non-fraction sans polygone ANR', count(*)::numeric,
           '533 à 1870 et 145 à 1940 en base ; 491 et 103 sur les seuls CSV de build/'
    FROM   atom a
    WHERE  NOT a.fraction
      AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                       WHERE g.atom_id = a.atom_id AND g.periode @> p_date)
    UNION ALL
    SELECT 'dont vivants à cette date', count(*)::numeric,
           '486 à 1870 en base — presque tous du report arrière de 11 ; voir 83'
    FROM   atom a
    WHERE  NOT a.fraction
      AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                       WHERE g.atom_id = a.atom_id AND g.periode @> p_date)
      AND  EXISTS (SELECT 1 FROM membership m
                   WHERE m.atom_id = a.atom_id AND m.periode @> p_date)
    UNION ALL
    SELECT 'somme des aires, km² projetés',
           round((sum(ST_Area(geom)) / 1e6)::numeric, 0),
           '548 496 ; étalon GEOFLA 2014 = 548 489'
    FROM   atom_geom_anr WHERE periode @> p_date
    UNION ALL
    -- Le contrôle. La jointure porte sur la TABLE, pas sur une CTE : `&&`
    -- consulte l'index gist, et `ST_Intersection` n'est calculé qu'une fois.
    SELECT 'recouvrement entre polygones, km²',
           round((coalesce(sum(aire), 0) / 1e6)::numeric, 1),
           '101,0 — Notre-Dame-de-Briançon 93,6 et Tours 6,9 en font 99,4 %'
    FROM   (SELECT ST_Area(ST_Intersection(a.geom, b.geom)) AS aire
            FROM   atom_geom_anr a
            JOIN   atom_geom_anr b
                   ON  a.atom_id < b.atom_id
                   AND a.geom && b.geom
                   AND ST_Intersects(a.geom, b.geom)
            WHERE  a.periode @> p_date AND b.periode @> p_date) s
    WHERE  s.aire > 1.0
    UNION ALL
    SELECT 'géométries invalides', count(*)::numeric, '0'
    FROM   atom_geom_anr WHERE periode @> p_date AND NOT ST_IsValid(geom);
$$;

COMMENT ON FUNCTION check_geom_anr(date) IS
    'Recettes de anr.sql § 82. Ex : SELECT * FROM check_geom_anr(''1940-01-01'');';

-- ---------------------------------------------------------------------------
-- § 8. Ce que la confrontation dit de NOTRE base : les atomes doublons dont
--      ANR nomme le survivant. Lecture seule — supprimer un atome est une
--      décision qui ne se prend pas dans un fichier de chargement.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS a82_doublon;
CREATE TABLE a82_doublon AS
SELECT a.atom_id       AS atom_orphelin,
       a.cassini       AS cassini_orphelin,
       a.insee_geofla  AS insee,
       j.atom_id       AS atom_retenu_par_anr,
       j.cassini       AS cassini_retenu_par_anr
FROM   atom a
JOIN   atom j ON j.insee_geofla = a.insee_geofla
              AND j.atom_id <> a.atom_id
              AND NOT j.fraction
WHERE  NOT a.fraction
  AND  a.insee_geofla IS NOT NULL
  AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = a.atom_id)
  AND  EXISTS     (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = j.atom_id);

INSERT INTO a82_trace (quoi, n, note)
SELECT 'atomes doublons tranchés par ANR', count(*),
       'lecture seule ; leur suppression est une décision séparée'
FROM   a82_doublon;

-- ---------------------------------------------------------------------------
-- § 9. Rapport de passage — TOUT CE QUI EST BON MARCHÉ, ET RIEN D'AUTRE.
--
--      Les recettes ne sont PAS appelées ici, et c'est délibéré. Ce fichier se
--      joue en une transaction (`psql -1`) : y faire tourner un contrôle de
--      plusieurs minutes, c'est tenir la transaction ouverte pendant tout ce
--      temps et n'avoir, si l'on s'impatiente, qu'un `ROLLBACK` pour solde.
--
--      La recette se lit APRÈS le `COMMIT`, sur des données acquises, où
--      l'interrompre ne coûte rien :
--
--        psql -d histgis -c "SELECT * FROM histgis.check_geom_anr('1870-01-01');"
--
--      *Un contrôle long n'a rien à faire dans la transaction qu'il contrôle.*
-- ---------------------------------------------------------------------------
SELECT quoi, n, note FROM a82_trace ORDER BY pose, quoi;

\echo ''
\echo '--- atomes doublons dont ANR nomme le survivant ---'
SELECT * FROM a82_doublon ORDER BY insee;

\echo ''
\echo '=== chargé. Les recettes se lisent maintenant, hors transaction :'
\echo '    psql -d histgis -c "SELECT * FROM histgis.check_geom_anr(''1870-01-01'');"'
\echo '    psql -d histgis -c "SELECT * FROM histgis.check_geom_anr(''1940-01-01'');"'
\echo '    (la ligne « recouvrement » demande une à trois minutes ; elle doit valoir 101,0)'
-- fin du § 82
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 84 — ancien 84_carte_partition.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e84
-- ============================================================================
-- histgis — anr.sql § 84 : une carte sans trou et sans superposition
--
--     psql -d histgis -v etape=84 -f sql/anr.sql
--     SELECT unit_id, nom, geom FROM carte_partition('1885-06-01', 'canton');
--
-- CE QUE CE FICHIER CORRIGE
-- -------------------------
-- Depuis `82`, la carte se dessine sur `coalesce(atom_geom_anr @ date,
-- atom_geom)` : ANR quand il parle, GEOFLA 2011 en repli (R5). C'est une trame
-- HYBRIDE, et une trame hybride a des coutures. Là où un atome retombe sur
-- GEOFLA pendant que ses voisins viennent d'ANR, les bords ne coïncident plus.
--
-- Mesuré le 2 septembre 2026 sur l'export web, à 1870, entre communes
-- ordinaires (fractions et villes partagées mises à part) :
--
--     ANR × ANR ...........  2 353 paires ......    1,0 km²
--     ANR × repli .......... 1 618 paires .... 4 542,8 km²   ← la couture
--     repli × repli ........     2 paires ......    0,0 km²
--
-- 72 départements. 393 paires sont des superpositions franches — 4 267 km²,
-- une fille reportée en arrière posée tout entière sur sa mère intacte — et
-- 1 225 des lisières : 275 km², le double trait que l'œil repère entre
-- Villieu-Loyes-Mollon et Meximieux dans l'Ain.
--
-- CE QUE LA RECETTE DE `82` NE POUVAIT PAS VOIR. `check_geom_anr` joint
-- `atom_geom_anr` à elle-même. Ses 101,0 km² mesurent le recouvrement DE LA
-- SOURCE ; la carte, elle, dessine le COMPOSITE, et personne ne l'avait mesuré.
-- *Une recette qui mesure la source ne mesure pas le composite qu'on en tire.*
--
-- CE QUE CE FICHIER NE TOUCHE PAS
-- -------------------------------
-- `atom_geom`, `atom_geom_anr` et `membership` restent intacts : `84` est une
-- couche DÉRIVÉE, lue à la demande, jamais une réécriture. `snapshot_geom_anr()`
-- continue de répondre exactement ce qu'elle répondait — la carte brute reste
-- consultable, et c'est elle qui fait foi pour dire d'où vient un polygone.
--
-- Les **333 fractions et les villes partagées** ne sont pas résolues ici. Elles
-- entrent dans le treillis comme UN propriétaire — la commune-mère — et en
-- ressortent dupliquées par canton avec leur drapeau `partagee`, comme
-- aujourd'hui. Leur superposition est connue, nommée, hachurée en légende ;
-- la lever demanderait de tracer une ligne qu'aucune source ne porte.
--
-- L'ALGORITHME, ET POURQUOI IL N'A AUCUN SEUIL
-- --------------------------------------------
-- 1. LA REPRISE (§ 4). Un atome que la base fait vivre à la date et qu'ANR ne
--    pourvoit pas alors reçoit la DIFFÉRENCE des deux polygones du voisin qui
--    s'en sépare l'année de sa prochaine apparition chez ANR :
--
--        territoire(fille, D) = (voisin(D) − voisin(Y′)) ∩ repli(fille)
--        Y′ = première année > D où ANR pourvoit la fille
--        voisin = celui dont la chronologie ANR porte une coupure en Y′
--        et le sol qu'aucun repli ne réclame va, ENTRE SŒURS, à celle qui
--        partage avec lui le plus long bord.
--
--    L'intersection par le repli date du 5 septembre 2026 et corrige le seul
--    défaut GRAVE que ce fichier ait porté : sans elle, six filles voisines se
--    disputaient un morceau connexe indivisible, une seule était dessinée, et
--    les cinq autres disparaissaient de la carte à somme conservée. Le § 4 bis
--    porte la mesure et le § 8-7 l'histoire.
--
--    DEPUIS LE 17 NOVEMBRE 2026 (§ 4 ter, décision d'Adrien), la reprise ne
--    sert plus que les communes RÉTABLIES. Une fille que ANR fait naître après
--    la date n'est plus dessinée : son sol reste à sa mère jusqu'à sa
--    naissance. `SET histgis.sol_avant_naissance = 'fille'` rend l'ancienne
--    règle.
--
--    C'est la lecture symétrique de R1 : ANR écrit la fin du polygone de la
--    mère et le début de celui de la fille sur le même millésime. Deux
--    polygones datés, une soustraction, et une frontière d'époque au lieu
--    d'une frontière de 2011.
--
--    DEUX RÈGLES FAUSSES ONT PRÉCÉDÉ CELLE-LÀ, et `sql/bancs/banc_84.py` garde le
--    détail des deux échecs. En bref :
--
--    — *Le repli n'est pas le territoire de la fille.* Lui faire garder son
--      polygone GEOFLA puis le retrancher de la mère réduisait Loyes de 10,08
--      à 0,48 km² et Rillieux-la-Pape à 0,08. `atom_geom` porte le polygone de
--      la commune TERMINALE de la lignée Cassini : pour l'atome 40689 c'est
--      Villieu-Loyes-Mollon, la fusionnée de 1973, qui contient sa propre mère.
--      *Un polygone de repli dit où une commune est aujourd'hui, pas quel sol
--      elle tenait alors.*
--
--    — *Un trou de chronologie n'est pas une lacune.* Une première version
--      comblait les trous d'ANR en reportant le dernier polygone antérieur.
--      Sur l'Aveyron, les dix plus grosses faces disputées portaient toutes ce
--      motif — Saint-Beaulize contre Fondamente, La Serre contre
--      Saint-Sernin-sur-Rance, Les Albres contre Aspriéres. Ces communes ont
--      été RÉUNIES à leur voisine puis rétablies (chantier `41`) : le trou
--      d'ANR est un fait. Reporter le polygone d'avant la réunion par-dessus
--      la voisine qui l'avait absorbée recréait le double comptage qu'on
--      venait d'ôter. *Un trou dans une source datée peut être ce qu'elle a de
--      plus exact.* La règle unique traite naissance et rétablissement sans
--      les distinguer : vus d'ANR, ce sont le même événement.
--
-- 2. LE TREILLIS (§ 5). Nouer toutes les frontières, polygoniser. Une face est
--    indivisible : elle a un propriétaire et un seul. Le recouvrement devient
--    IMPOSSIBLE par construction, au lieu d'être corrigé après coup.
--
-- 3. L'ARBITRAGE (§ 5), dans l'ordre, chaque face gardant son motif :
--      unique        un seul candidat ;
--      source_datee  un polygone ANR contre un repli : à l'ANR, la source
--                    datée garde son bord ;
--      departage     à égalité, au plus petit polygone puis au plus petit
--                    atom_id — déterministe, et mesuré à 0,4 km² sur 23 dép. ;
--      succession    aucun candidat, mais un témoin le couvre : la variante
--                    ANR écartée valide à la date (`170`), sinon le premier
--                    polygone ANR postérieur d'un atome présent — celui qui
--                    l'a reçu (communes réunies avant 1870, sans atome ;
--                    6 déc. 2026) ;
--      comblement    aucun candidat, donc un trou interne : au voisin
--                    partageant le plus long bord, itéré jusqu'à épuisement
--                    (un muet seulement s'il n'y a pas d'autre voisin).
--
-- 4. LA DISSOLUTION (§ 6). Les limites cantonales sont faites des mêmes arêtes
--    que les limites communales : elles coïncident sans qu'on l'ait demandé.
--
-- LE CADRE DOIT ÊTRE PLUS LARGE QUE LE DÉPARTEMENT. Un territoire enclavé —
-- la Seine dans la Seine-et-Oise de 1870, l'enclave des papes dans la Drôme —
-- ressemble à un trou du dessin si on ne regarde qu'un département, et le
-- comblement le donne au premier voisin venu. Le premier jet du banc offrait
-- ainsi les 478 km² du département de la Seine à ses voisines. D'où l'anneau
-- de contexte du § 3 bis : les atomes LIMITROPHES entrent dans le treillis et
-- n'en sortent jamais. *Un trou n'est un trou que dans un cadre assez large
-- pour contenir ce qui le remplit.*
--
-- Cet anneau a d'abord été une boîte englobante élargie de 20 km, et cela a
-- coûté deux passes nationales et un backend à 12,7 Go : une boîte n'épouse
-- rien, et sur le Val-de-Marne elle prenait toute l'Île-de-France. Le § 3 bis
-- raconte la correction.
--
-- CHIFFRES ATTENDUS, mesurés hors base par `sql/bancs/banc_84.py` sur l'export web
-- (WGS84, grille 25 m — les COMPTES sont exacts, les km² approchés à ±0,3 %).
--
-- TOUS AU 1ᵉʳ DÉCEMBRE, comme `export_web.py` (`MOIS_JOUR`). Les comparer à un
-- `check_partition` lancé au 1ᵉʳ janvier, c'est comparer deux cartes distantes
-- de onze mois — voir la note du § 7.
--
--     à 1870, sur 23 départements (01-23)
--       recouvrement ................. 6 923,6 km²  →  0,000 km²
--       trou non comblé .............................  0,000 km²
--       perte de polygonisation .....................  0,000 km²
--       atome sans aucune face ......................  0
--       faces : unique 10 813 · source_datee 1 473 (367,5 km²)
--               departage 975 (0,4 km²) · comblement 1 988 (33,0 km²)
--
--     à 1870, passe nationale sur les 89 départements servis
--       atomes dessinés ............................. 38 331
--       pourvus par ANR ............................. 37 497
--       repris par différence .......................    432  (25 fratries)
--       repli GEOFLA résiduel .......................    111
--       fractions et partagées, inchangées ..........    291
--
-- Les 111 orphelins sont une limite DU BANC, pas de l'algorithme : il cherche
-- la mère dans le seul département courant. `84` la cherche dans l'anneau de
-- contexte et doit en trouver davantage. C'est le premier chiffre à comparer.
--
-- JOUÉ LE 2 SEPTEMBRE 2026. Recouvrement hors fraction **0,000 km²** et zéro
-- géométrie invalide sur l'Ain comme sur l'Aveyron. Le fichier s'était chargé
-- sans une erreur AVANT d'être corrigé six fois : *un corps PL/pgSQL n'est
-- analysé qu'au premier appel*, si bien qu'un chargement propre ne prouve rien
-- d'une fonction procédurale — pour `82`, écrit en SQL pur, il valait contrôle.
-- Reste à jouer : les autres départements et la passe nationale.
--
-- CORRIGÉ LE 5 SEPTEMBRE 2026 — LA TRAPPE DU VIDE. `partition_reprise` pouvait
-- rendre un `MULTIPOLYGON EMPTY`, que `DELETE FROM t84_src WHERE geom IS NULL`
-- ne voyait pas : deux atomes (L'Étang-Bertrand, Courbiac) entraient dans le
-- treillis comme `source = 'reprise'`, ne dessinaient rien, et n'étaient
-- comptés ni parmi les replis résiduels ni parmi les filles muettes. Un
-- `HAVING NOT ST_IsEmpty(…)` et un `OR ST_IsEmpty(geom)` les font retomber sur
-- R5, le comportement déclaré. **Ce correctif n'arbitre rien** — c'est ce qui
-- le rendait applicable seul. À rejouer avant toute nouvelle passe : le fichier
-- ne pose que des fonctions, les rejouer suffit.
--
-- CE QUE LE 5 SEPTEMBRE A AUSSI ÉTABLI, ET QUI RESTE OUVERT : la reprise n'est
-- pas découpable par département, et une fratrie contiguë n'est pas dépliée.
-- Les deux sont aux points 6 et 7 du § 8, avec leur mesure. Ne pas les lire
-- comme des détails : le second dessine treize communes trop petites et autant
-- de sœurs trop grandes, à somme conservée, donc invisible à toute recette de
-- surface.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- § 1. Garde-fous.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 82 avant celui-ci.';
    END IF;
    IF to_regclass('histgis.atom_geom') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : la base n''est pas chargée (atom_geom absente).';
    END IF;
    IF to_regclass('histgis.membership') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : la base n''est pas chargée (membership absente).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 2. Rejouabilité. Ce fichier ne pose que des fonctions et une table de
--      trace : les défaire suffit à défaire son passage.
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS carte_partition(date, text, text);
DROP FUNCTION IF EXISTS carte_partition_atome(date, text);
DROP FUNCTION IF EXISTS partition_un_dep(date, text);
DROP FUNCTION IF EXISTS partition_reprise(date, text);
DROP FUNCTION IF EXISTS partition_reprise_parmi(date, text, text[]);
DROP FUNCTION IF EXISTS partition_a_naitre(date, text);
DROP FUNCTION IF EXISTS partition_a_naitre_parmi(date, text, text[]);
DROP FUNCTION IF EXISTS partition_reprise_morceau(date, text);
DROP FUNCTION IF EXISTS partition_voisinage(date, text);
DROP FUNCTION IF EXISTS check_partition(date, text);
DROP PROCEDURE IF EXISTS partition_journalise(date, text);
DROP TABLE IF EXISTS p84_trace;

CREATE TABLE p84_trace (
    fait      timestamptz NOT NULL DEFAULT now(),
    p_date    date        NOT NULL,
    dep       text,
    quoi      text        NOT NULL,
    n         bigint,
    km2       numeric,
    note      text
);

COMMENT ON TABLE p84_trace IS
    'Ce que 84 a arbitré, date par date et département par département. Une carte propre qui ne dit pas où elle a tranché est une carte qui ment par omission.';

-- ---------------------------------------------------------------------------
-- § 3. L'anneau de contexte : les atomes à charger pour traiter `p_dep`.
--      NULL = la France entière, et alors l'anneau n'a pas lieu d'être.
--
--      Le voisinage est calculé par `partition_voisinage` (§ 3 bis) : les
--      atomes limitrophes, trouvés à l'index, et non une boîte englobante.
-- ---------------------------------------------------------------------------
-- ---------------------------------------------------------------------------
-- § 3 bis. LE VOISINAGE, ET POURQUOI CE N'EST PAS UNE BOÎTE.
--
--      La première version prenait `ST_Expand(ST_Extent(département), 20 km)`.
--      Une boîte englobante n'épouse rien : sur l'Aisne elle ratissait une
--      bonne part de la Picardie et de l'Île-de-France, et sur le Val-de-Marne
--      — soixante-et-onze communes serrées — elle prenait toute la région.
--
--      Le prix, mesuré le 3 septembre 2026 : un backend PostgreSQL à
--      **12,7 Go**, l'OOM killer du noyau qui abat le cluster, et deux passes
--      nationales perdues. Les dix départements restés en rade au bout de la
--      troisième passe — 67, 68, 69, 70, 91 à 95 — sont exactement les plus
--      denses, c'est-à-dire ceux où la boîte se trompait le plus.
--
--      Le voisinage réel se demande à l'index : les atomes dont le polygone
--      GEOFLA touche celui d'un atome du département, à cent mètres près.
--      GEOFLA sert ici de RÉFÉRENTIEL DE POSITION, jamais de géométrie
--      dessinée — c'est un pavage complet de la France, donc l'outil juste
--      pour dire qui est voisin de qui, même quand le polygone finalement
--      dessiné viendra d'ANR ou d'une reprise.
--
--      Les cent mètres ne sont pas un seuil d'arbitrage : deux communes
--      limitrophes partagent leur frontière et seraient trouvées à zéro. C'est
--      une marge contre les lisières de numérisation, et aucun résultat n'en
--      dépend.
--
--      *Une boîte englobante est une approximation du voisinage qui empire
--      avec la densité — c'est-à-dire là où l'on peut le moins se le permettre.*
--
--      CORRIGÉ LE 23 OCTOBRE 2026 : GEOFLA SEUL NE SUFFIT PAS. GEOFLA dit qui
--      est voisin EN 2011. Arconsat (63) porte Chabreloche jusqu'en 1876 et
--      touche alors Saint-Romain-d'Urfé (42) ; en 2011 elles sont à 1 634 m.
--      Saint-Romain manquait donc à l'anneau du 63, le bout de son sol qui
--      déborde dans le cadre y paraissait vide, et le comblement le donnait à
--      Arconsat : 18 667 m² dessinés deux fois, toute la « couture entre
--      départements » de 0,019 km² (JOURNAL, 23 octobre). Le voisinage se
--      cherche désormais aussi sur les polygones ANR À LA DATE, dans les deux
--      sens : le socle comme les candidats.
--
--      *Le voisinage d'aujourd'hui n'est pas celui de 1870 : un référentiel de
--      position ne vaut que là où les communes n'ont pas changé de forme.*
-- ---------------------------------------------------------------------------
CREATE FUNCTION partition_voisinage(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text)
LANGUAGE sql STABLE AS $$
    WITH dedans AS MATERIALIZED (
        SELECT DISTINCT m.atom_id
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  u.dep = p_dep AND m.periode @> p_date
    ),
    socle AS MATERIALIZED (
        SELECT ag.geom
        FROM   dedans d
        JOIN   atom_geom ag ON ag.atom_id = d.atom_id
        UNION ALL
        -- La forme d'époque : c'est elle que le treillis découpe.
        SELECT an.geom
        FROM   dedans d
        JOIN   atom_geom_anr an ON an.atom_id = d.atom_id
                               AND an.periode @> p_date
    ),
    -- L'anneau. La jointure part de `socle`, qui est petit, et sonde l'index
    -- gist par boîte : quelques centaines de recherches indexées au lieu d'un
    -- balayage des 38 000 polygones du pays.
    --
    -- 30 NOVEMBRE 2026 — LE TEST EXACT APRÈS L'EXCLUSION, ET PAS AVANT. Les
    -- candidats de la boîte sont presque tous des atomes du département, déjà
    -- rendus par `dedans`. Le planificateur évaluait pourtant `ST_DWithin` (sur
    -- les polygones ANR, très denses) AVANT l'anti-jointure : 1 500 sondes à
    -- 4,7 ms, 8,4 s pour la Seine-Maritime, et la fonction est appelée trois
    -- fois par partition. Les candidats sont donc MATÉRIALISÉS hors du
    -- département, et le test exact ne porte que sur eux : 0,8 s, même
    -- ensemble d'atomes (vérifié sur 76 en 1973).
    cand_geofla AS MATERIALIZED (
        SELECT v.atom_id, v.geom AS vg, s.geom AS sg
        FROM   socle s
        JOIN   atom_geom v ON v.geom && ST_Expand(s.geom, 100)
        WHERE  NOT EXISTS (SELECT 1 FROM dedans d WHERE d.atom_id = v.atom_id)
    ),
    -- Et les voisins d'époque, par l'index gist de `atom_geom_anr`.
    cand_anr AS MATERIALIZED (
        SELECT v.atom_id, v.geom AS vg, s.geom AS sg
        FROM   socle s
        JOIN   atom_geom_anr v ON v.geom && ST_Expand(s.geom, 100)
                              AND v.periode @> p_date
        WHERE  NOT EXISTS (SELECT 1 FROM dedans d WHERE d.atom_id = v.atom_id)
    )
    -- Le département lui-même, y compris les atomes sans polygone GEOFLA que
    -- le test de voisinage ne pourrait pas trouver.
    SELECT d.atom_id FROM dedans d
    UNION
    SELECT c.atom_id FROM cand_geofla c WHERE ST_DWithin(c.vg, c.sg, 100)
    UNION
    SELECT c.atom_id FROM cand_anr c WHERE ST_DWithin(c.vg, c.sg, 100);
$$;

COMMENT ON FUNCTION partition_voisinage(date, text) IS
    'Le département et son anneau de contexte réel — les atomes limitrophes en 2011 (GEOFLA) ou à la date (ANR), pas une boîte englobante. Rend tout quand p_dep est NULL n''a pas de sens : appeler avec un département.';


-- LA RÈGLE HISTORIQUE, CONSERVÉE COMME CODE VIVANT ET NON COMME COMMENTAIRE.
-- Elle n'est appelée par rien : `partition_un_dep` appelle `partition_reprise`,
-- définie plus bas, qui porte la règle en vigueur depuis le 5 septembre 2026.
-- On la garde pour que la comparaison des deux reste jouable à toute date —
-- c'est ce que fait `sql/diag/86_reprise_mosaique.sql`. *Une règle remplacée dont on
-- ne garde que la prose ne se compare plus à rien.*
--
-- SON DÉFAUT, EN UNE PHRASE : `ST_Dump` ne sépare que les composantes
-- DÉCONNECTÉES, donc six filles voisines ne font qu'un morceau, `DISTINCT ON`
-- le donne à une seule, et les cinq autres ne sont pas dessinées.
CREATE FUNCTION partition_reprise_morceau(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    WITH proches AS (SELECT atom_id FROM partition_voisinage(p_date, p_dep)),
    -- Les atomes vivants à la date, dans le cadre.
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction
        FROM   membership m
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL
                OR m.atom_id IN (SELECT atom_id FROM proches))
    ),
    -- Ceux qu'ANR ne pourvoit pas à cette date, et qui ont un repli pour dire
    -- où ils sont. Les fractions sont hors sujet : ANR ne les pourvoit jamais.
    manquant AS (
        SELECT v.atom_id, ag.geom AS g_repli
        FROM   vivant v
        JOIN   atom_geom ag ON ag.atom_id = v.atom_id
        WHERE  NOT v.fraction
          AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                           WHERE g.atom_id = v.atom_id AND g.periode @> p_date)
    ),
    -- Y′ : la première année > D où ANR reparle d'eux. Naissance ou
    -- rétablissement, ANR n'a qu'une manière de le dire.
    reprise AS (
        SELECT mq.atom_id, mq.g_repli,
               min(lower(g.periode)) AS d_reprise
        FROM   manquant mq
        JOIN   atom_geom_anr g ON g.atom_id = mq.atom_id
                              AND lower(g.periode) > p_date
        GROUP  BY mq.atom_id, mq.g_repli
    ),
    -- La mère : le voisin pourvu à la date, que le repli touche, et dont la
    -- chronologie ANR se coupe exactement en Y′. À plusieurs candidats, celui
    -- que le repli recouvre le plus — un départage, pas un critère.
    mere AS (
        SELECT DISTINCT ON (r.atom_id)
               r.atom_id, r.d_reprise, gb.atom_id AS mere_id,
               gb.geom AS g_avant, gm.geom AS g_apres
        FROM   reprise r
        JOIN   atom_geom_anr gb ON gb.periode @> p_date
                               AND gb.atom_id <> r.atom_id
                               AND ST_Intersects(gb.geom, r.g_repli)
        JOIN   atom_geom_anr gm ON gm.atom_id = gb.atom_id
                               AND lower(gm.periode) = r.d_reprise
        ORDER  BY r.atom_id,
                  ST_Area(ST_Intersection(gb.geom, r.g_repli)) DESC,
                  gb.atom_id
    ),
    -- La différence, et les fratries. `count(*)` est ici un agrégat ordinaire
    -- sur les filles d'un même couple (mère, Y′) — surtout pas une fonction de
    -- fenêtre posée après le GROUP BY, qui compterait les groupes et rendrait
    -- 1 partout.
    -- `(array_agg(…))[1]` et non `min(…)` : PostGIS ne fournit pas d'agrégat
    -- `min` sur une géométrie. Les deux polygones du couple (mère, Y′) sont
    -- identiques dans tout le groupe — n'importe lequel fait l'affaire, il
    -- faut juste pouvoir en désigner un sans invoquer un ordre qui n'existe pas.
    -- `ST_CollectionExtract(…, 3)` ne garde que le surfacique. Une différence
    -- entre deux polygones qui partagent un bout de frontière rend volontiers
    -- une GeometryCollection avec des lisières linéaires ; `ST_Multi` refuse
    -- une GeometryCollection, et l'erreur ne tomberait que sur le département
    -- où le cas se présente. On la retire ici plutôt que de l'apprendre là-bas.
    diff AS (
        SELECT m.mere_id, m.d_reprise, count(*)::int AS fratrie,
               ST_CollectionExtract(
                   ST_Difference((array_agg(m.g_avant))[1],
                                 (array_agg(m.g_apres))[1]), 3) AS reste
        FROM   mere m
        GROUP  BY m.mere_id, m.d_reprise
    ),
    -- Le dépliage AVANT la numérotation, en deux niveaux : `ST_Dump` est une
    -- fonction à retour multiple et `row_number()` une fonction de fenêtre, et
    -- les mettre dans la même liste de sélection fait dépendre le résultat de
    -- l'ordre d'évaluation choisi par le planificateur.
    --
    -- Chaque morceau porte ensuite un identifiant entier : `DISTINCT ON` sur
    -- une géométrie s'appuierait sur l'opérateur `=` de PostGIS, dont la
    -- sémantique a changé entre versions. Un entier ne change pas de sens.
    eclat AS (
        SELECT d.mere_id, d.d_reprise, d.fratrie,
               (ST_Dump(d.reste)).geom AS g
        FROM   diff d
    ),
    morceau AS (
        SELECT row_number() OVER () AS mid, e.*
        FROM   eclat e
    ),
    attribue AS (
        SELECT DISTINCT ON (mo.mid)
               me.atom_id, mo.mid, mo.g, mo.mere_id, mo.d_reprise, mo.fratrie
        FROM   morceau mo
        JOIN   mere me ON me.mere_id = mo.mere_id
                      AND me.d_reprise = mo.d_reprise
        JOIN   reprise r ON r.atom_id = me.atom_id
        ORDER  BY mo.mid,
                  ST_Area(ST_Intersection(r.g_repli, mo.g)) DESC,
                  me.atom_id
    )
    -- LE `HAVING` FERME UNE TRAPPE, ET N'ARBITRE RIEN. Quand tous les morceaux
    -- attribués à un atome sont vides — cas mesuré le 5 septembre 2026 sur
    -- L'Étang-Bertrand (13202) et Courbiac (10603) —, l'union rend un
    -- `MULTIPOLYGON EMPTY`, qui n'est PAS `NULL`. L'atome sortait donc d'ici
    -- comme servi, comptait `source = 'reprise'` au § (a), n'apparaissait ni
    -- dans les replis résiduels ni dans les muets, et ne dessinait rien : il
    -- était invisible aux deux comptes à la fois.
    --
    -- L'écarter ici le fait retomber sur le `coalesce` du § (a), donc sur son
    -- polygone GEOFLA — R5, le comportement DÉCLARÉ. Rien n'est inventé, une
    -- fille muette redevient comptable.
    --
    -- *Un test `IS NULL` sur une géométrie ne teste pas l'absence de géométrie :
    -- PostGIS distingue « pas de valeur » de « valeur vide », et seul le premier
    -- se voit.* Le `NOT ST_IsEmpty(NULL)` valant NULL, un `NULL` égaré serait
    -- écarté par la même ligne — c'est voulu.
    SELECT a.atom_id,
           ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(a.g)), 3)),
           max(a.mere_id),
           extract(year FROM max(a.d_reprise))::int,
           max(a.fratrie)::int
    FROM   attribue a
    GROUP  BY a.atom_id
    HAVING NOT ST_IsEmpty(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(a.g)), 3));
$$;

COMMENT ON FUNCTION partition_reprise_morceau(date, text) IS
    'RÈGLE HISTORIQUE, plus appelée : le morceau connexe entier va à la fille dont le repli le recouvre le plus. Conservée pour comparaison (sql/diag/86_reprise_mosaique.sql).';


-- ---------------------------------------------------------------------------
-- § 4 bis. LA RÈGLE EN VIGUEUR DEPUIS LE 5 SEPTEMBRE 2026 — la mosaïque.
--
--      Tout est identique à la précédente jusqu'à `diff` compris. Seule
--      l'attribution change, et elle se raccourcit : plus de dépliage, plus de
--      numérotation de morceaux, plus de `DISTINCT ON` sur un morceau.
--
--          AVANT   le morceau connexe entier à la fille dont le repli le
--                  recouvre le plus ;
--          APRÈS   chaque fille reçoit `reste ∩ son repli`, puis ce qu'aucun
--                  repli ne réclame va, ENTRE SŒURS, à celle qui partage le
--                  plus long bord avec lui.
--
--      CE QUI L'A AUTORISÉE, mesuré avant d'être écrit : la somme des replis
--      des sœurs reproduit le morceau à moins d'un pour cent (73,793 contre
--      73,518 pour Tournon-d'Agenais ; 18,942 contre 19,080 pour Bricquebec).
--      La mosaïque des replis PAVE le territoire à partager, elle ne le devine
--      pas. Le repli reste un indice de POSITION et jamais une mesure de
--      surface — ce que la règle précédente affirmait déjà de lui. Ni seuil, ni
--      proportion, ni ligne tracée à la main.
--
--      ET LE SECOND TEMPS N'EST PAS UNE RÈGLE DE PLUS. La mosaïque nue laisse
--      **559,28 km², 10,22 %** du sol sans propriétaire ; le treillis les
--      comblerait au § (e), mais au profit de voisins ÉTRANGERS à la fratrie,
--      et le comblement national vaut 33 km² sur 23 départements — le
--      quintupler pour réparer autre chose serait déplacer le problème. Le
--      comblement est donc joué d'abord entre sœurs, avec la règle du § (e)
--      mot pour mot. *Une règle existante rendue à la portée où elle a un sens
--      n'est pas une règle nouvelle.*
--
--      MESURÉ EN BASE LE 5 SEPTEMBRE 2026 (`sql/diag/86_reprise_mosaique.sql`) :
--
--        servies ................. 435  →  447   (+12, les muettes connues)
--        sol repris, en union .... 5 469,9  →  5 469,9 km²   INCHANGÉ
--        reliquat sans maître .... 559,280  →  0,000 km²
--        Tournon-d'Agenais ....... 1 fille dessinée  →  6, somme 73,518 exacte
--        Bricquebec .............. 1  →  2, somme 19,080 exacte
--
--      ET SUR LA CARTE, passe nationale de `check_partition` le même jour —
--      c'est la seule mesure qui fasse foi, la reprise n'étant que l'entrée du
--      treillis :
--
--        atomes dessinés ............. 38 129  →  38 142   (+13)
--        dont repris ..................   433  →     447
--        dont repli résiduel ..........    84  →      83
--        recouvrement hors fraction .. 0,000  →  0,000 km²   LE CONTRÔLE TIENT
--        couture entre départements .. 0,019  →  0,019 km²
--        emprise hors fraction ....... 548 576 → 548 576 km²
--        géométries invalides .........     0  →       0
--
--      **Les treize filles muettes sont sur la carte**, et les 5,3 km² de
--      prétentions concurrentes ont bien été absorbés par le `departage` : le
--      recouvrement reste nul, l'emprise ne bouge pas d'un km². Aucun sol n'a
--      été créé — treize communes ont cessé d'être dessinées sous le nom d'une
--      sœur.
--
--      LE SEUL PRIX, ET IL EST DÉCLARÉ : la somme des aires ligne à ligne vaut
--      5 475,2 contre 5 469,9 en union, soit **5,3 km² (0,097 %) où deux sœurs
--      réclament le même sol**. C'est le défaut connu des replis qui se
--      recouvrent, et il n'est pas tranché ici : le treillis du § (d) donne
--      chaque face à un seul propriétaire, par `departage`, qui est
--      déterministe et déjà déclaré. *Une règle qui produit des prétentions n'a
--      pas à les départager quand l'étape suivante est faite pour ça.*
-- ---------------------------------------------------------------------------
-- LE VOISINAGE EN ARGUMENT — 30 novembre 2026. `partition_voisinage` coûtait
-- autant que tout le reste, et la partition d'une date la calculait trois
-- fois (reprise, filles à naître, sources). Les variantes `…_parmi` reçoivent
-- la liste déjà calculée ; `partition_un_dep` la calcule une fois. Les
-- signatures `(date, text)` restent, enveloppes des variantes : l'export et
-- les diagnostics les testent par `to_regprocedure`.
CREATE FUNCTION partition_reprise_parmi(p_date date, p_dep text, p_proches text[])
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    WITH proches AS (SELECT unnest(p_proches) AS atom_id),
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction
        FROM   membership m
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL OR m.atom_id IN (SELECT atom_id FROM proches))
    ),
    manquant AS (
        SELECT v.atom_id, ag.geom AS g_repli
        FROM   vivant v
        JOIN   atom_geom ag ON ag.atom_id = v.atom_id
        WHERE  NOT v.fraction
          AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                           WHERE g.atom_id = v.atom_id AND g.periode @> p_date)
    ),
    reprise AS (
        SELECT mq.atom_id, mq.g_repli, min(lower(g.periode)) AS d_reprise
        FROM   manquant mq
        JOIN   atom_geom_anr g ON g.atom_id = mq.atom_id
                              AND lower(g.periode) > p_date
        GROUP  BY mq.atom_id, mq.g_repli
    ),
    mere AS (
        SELECT DISTINCT ON (r.atom_id)
               r.atom_id, r.d_reprise, gb.atom_id AS mere_id,
               gb.geom AS g_avant, gm.geom AS g_apres
        FROM   reprise r
        JOIN   atom_geom_anr gb ON gb.periode @> p_date
                               AND gb.atom_id <> r.atom_id
                               AND ST_Intersects(gb.geom, r.g_repli)
        JOIN   atom_geom_anr gm ON gm.atom_id = gb.atom_id
                               AND lower(gm.periode) = r.d_reprise
        ORDER  BY r.atom_id,
                  ST_Area(ST_Intersection(gb.geom, r.g_repli)) DESC,
                  gb.atom_id
    ),
    diff AS (
        SELECT m.mere_id, m.d_reprise, count(*)::int AS fratrie,
               ST_CollectionExtract(
                   ST_Difference((array_agg(m.g_avant))[1],
                                 (array_agg(m.g_apres))[1]), 3) AS reste
        FROM   mere m
        GROUP  BY m.mere_id, m.d_reprise
    ),
    -- Premier temps : chaque fille prend ce que SON repli couvre dans le reste.
    -- Une fratrie contiguë cesse d'être un cas particulier — on ne partage plus
    -- des morceaux, on partage du sol.
    part AS (
        SELECT me.atom_id, d.mere_id, d.d_reprise, d.fratrie, d.reste,
               ST_CollectionExtract(
                   ST_Intersection(d.reste, r.g_repli), 3) AS g
        FROM   diff d
        JOIN   mere me ON me.mere_id = d.mere_id AND me.d_reprise = d.d_reprise
        JOIN   reprise r ON r.atom_id = me.atom_id
    ),
    -- Second temps : le sol qu'aucun repli ne réclame, à la sœur qui partage
    -- avec lui le plus long bord. `ST_Distance` départage quand une composante
    -- ne touche aucune sœur ; `atom_id` en dernier pour que le résultat ne
    -- dépende pas de l'ordre du planificateur. Le `row_number` est là parce
    -- qu'un `DISTINCT ON` sur une géométrie s'appuierait sur l'opérateur `=` de
    -- PostGIS, dont la sémantique a changé entre versions — même précaution
    -- qu'au `mid` de la règle précédente.
    reliquat AS (
        SELECT p.mere_id, p.d_reprise,
               (ST_Dump(ST_CollectionExtract(
                   ST_Difference((array_agg(p.reste))[1],
                                 ST_UnaryUnion(ST_Collect(p.g))), 3))).geom AS g
        FROM   part p
        GROUP  BY p.mere_id, p.d_reprise
    ),
    rid AS (SELECT row_number() OVER () AS rid, r.* FROM reliquat r),
    comble AS (
        SELECT DISTINCT ON (x.rid) x.rid, x.g, p.atom_id
        FROM   rid x
        JOIN   part p ON p.mere_id = x.mere_id AND p.d_reprise = x.d_reprise
        WHERE  NOT ST_IsEmpty(p.g)
        ORDER  BY x.rid,
                  ST_Length(ST_Intersection(ST_Boundary(x.g),
                                            ST_Boundary(p.g))) DESC,
                  ST_Distance(x.g, p.g) ASC,
                  p.atom_id
    ),
    tout AS (
        SELECT p.atom_id, p.mere_id, p.d_reprise, p.fratrie, p.g
        FROM   part p WHERE NOT ST_IsEmpty(p.g)
        UNION ALL
        SELECT c.atom_id, p.mere_id, p.d_reprise, p.fratrie, c.g
        FROM   comble c JOIN part p ON p.atom_id = c.atom_id
    )
    -- Le `HAVING` reste, et il garde son rôle : une fille dont le repli ne
    -- touche pas le reste — le piège de Villieu-Loyes-Mollon — ne reçoit rien
    -- et retombe sur R5, le comportement déclaré, au lieu d'entrer dans le
    -- treillis avec un polygone qui ne borde rien.
    SELECT t.atom_id,
           ST_Multi(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(t.g)), 3)),
           max(t.mere_id),
           extract(year FROM max(t.d_reprise))::int,
           max(t.fratrie)::int
    FROM   tout t
    GROUP  BY t.atom_id
    HAVING NOT ST_IsEmpty(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(t.g)), 3));
$$;

CREATE FUNCTION partition_reprise(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    SELECT * FROM partition_reprise_parmi(p_date, p_dep,
        CASE WHEN p_dep IS NOT NULL
             THEN ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x) END);
$$;

COMMENT ON FUNCTION partition_reprise(date, text) IS
    'La reprise : territoire(fille, D) = (voisin(D) − voisin(Y′)) ∩ repli(fille), le reliquat allant à la sœur au plus long bord. Depuis le 17 novembre 2026, ne sert plus que les communes RÉTABLIES : les filles pas encore nées sont rendues à leur mère (partition_a_naitre).';

-- ---------------------------------------------------------------------------
-- § 4 ter. LE SOL RENDU À LA MÈRE — décision d'Adrien du 16 novembre 2026
--          (RETOUR_23_NOVEMBRE.md § 4, point 9 : « 9 oui »).
--
--      La reprise donnait à une fille reportée en arrière par `11_scission` le
--      sol qu'elle aurait plus tard, dès avant sa naissance : bonne
--      ATTRIBUTION (le pari de `11`, contrôlé par ANR, 357 dates sur 359),
--      mauvaise IDENTITÉ — le sol était dessiné sous le nom d'une commune qui
--      n'existait pas encore (JOURNAL, 6 septembre : 367 atomes, 4 572 km²).
--
--      DÉSORMAIS : un atome non-fraction que la base fait vivre à la date et
--      dont le PREMIER polygone ANR commence après elle n'est pas dessiné. Son
--      sol reste à celui que ANR dessine à la date — la mère — et suit le
--      canton de la mère. La fille garde ses appartenances : `membership`
--      n'est pas touchée, seul le dessin change.
--
--      CE QUI N'EST PAS RENDU : la commune RÉTABLIE (un polygone ANR avant la
--      date, un trou, un polygone après). Elle existait avant ; la reprise la
--      sert comme avant, et l'arbitrage d'Adrien du 13 octobre (les fusionnées
--      gardent leur appartenance et leur dessin) reste intact. Ni l'atome
--      qu'ANR ne pourvoit à aucune date : rien ne dit quand il naît, il reste
--      en repli.
--
--      LES COMMUNES CRÉÉES APRÈS 1943 — 21 décembre 2026, signalé par Adrien
--      (Incarville et Saint-Étienne-du-Vauvray, années 1820). Les 60 atomes
--      `N…` de `socle.sql` (`atom_geom.source = 'creation_arriere'`) échappaient
--      à la règle deux fois : `fraction = true` par convention, et aucun
--      polygone ANR. Leur mère, elle, a le sien : elle gagnait toutes les
--      faces, l'atome sortait du treillis sans être déclaré rendu, et l'export
--      le faisait retomber sur GEOFLA 2011 dans le contour des unités.
--      Val-de-Reuil (née en 1981) posait ainsi 8,9 km² du canton de
--      Pont-de-l'Arche sur celui de Louviers, de 1815 à 1940.
--      Ce qui dit qu'ils ne sont pas nés n'est pas `creation_fille.date_eff` :
--      ANR ampute la mère l'année de l'acte ou celle d'avant (Magenta,
--      Sainte-Suzanne). C'est ANR même : tant que ses polygones en vigueur à la
--      date couvrent la moitié du sol de la fille, ce sol est à la mère. Là où
--      ANR a un trou (Chisa ; Curan et Binos en 1825), la fille reste dessinée.
--
--      RÉVERSIBLE SANS REJOUER : `SET histgis.sol_avant_naissance = 'fille'`
--      rend l'ensemble vide, donc la règle du 5 septembre mot pour mot. C'est
--      aussi ce qui permet de mesurer l'écart sur la même base.
--
--      Mesuré le 17 novembre 2026 : 381 atomes concernés à une date au moins,
--      379 vivants au 1870-12-01, 140 au 1900-12-01, 23 au 1930-12-01, aucun
--      après 1960 ; 74 départements.
-- ---------------------------------------------------------------------------
CREATE FUNCTION partition_a_naitre_parmi(p_date date, p_dep text, p_proches text[])
RETURNS TABLE (atom_id text, naissance date)
LANGUAGE sql STABLE AS $$
    SELECT v.atom_id, min(lower(g.periode))
    FROM  (SELECT DISTINCT m.atom_id
             FROM membership m
             JOIN atom a ON a.atom_id = m.atom_id
            WHERE m.periode @> p_date AND NOT a.fraction
              AND (p_dep IS NULL OR m.atom_id = ANY (p_proches))) v
    JOIN   atom_geom_anr g ON g.atom_id = v.atom_id
    WHERE  coalesce(current_setting('histgis.sol_avant_naissance', true), '') <> 'fille'
    GROUP  BY v.atom_id
    HAVING min(lower(g.periode)) > p_date
    UNION ALL
    -- Les communes créées après 1943 (`N…`), et leurs fractions `N…#…`.
    -- `naissance` : la fin du polygone ANR qui les couvre le plus à la date.
    SELECT n.atom_id,
           (array_agg(upper(g.periode)
                      ORDER BY ST_Area(ST_Intersection(g.geom, n.geom)) DESC))[1]
    FROM  (SELECT a.atom_id, ag.geom
             FROM atom a
             JOIN atom_geom ag  ON ag.atom_id = a.atom_id
             JOIN atom_geom ag0 ON ag0.atom_id = a.cassini
                               AND ag0.source = 'creation_arriere'
            WHERE (p_dep IS NULL OR a.atom_id = ANY (p_proches))
              AND EXISTS (SELECT 1 FROM membership m
                           WHERE m.atom_id = a.atom_id AND m.periode @> p_date)) n
    JOIN   atom_geom_anr g ON g.periode @> p_date AND g.geom && n.geom
                          AND ST_Intersects(g.geom, n.geom)
    WHERE  coalesce(current_setting('histgis.sol_avant_naissance', true), '') <> 'fille'
    GROUP  BY n.atom_id, n.geom
    HAVING sum(ST_Area(ST_Intersection(g.geom, n.geom))) > ST_Area(n.geom) / 2;
$$;

CREATE FUNCTION partition_a_naitre(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, naissance date)
LANGUAGE sql STABLE AS $$
    SELECT * FROM partition_a_naitre_parmi(p_date, p_dep,
        CASE WHEN p_dep IS NOT NULL
             THEN ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x) END);
$$;

COMMENT ON FUNCTION partition_a_naitre(date, text) IS
    'Les filles pas encore nées chez ANR à la date : non dessinées, leur sol reste à la mère (décision d''Adrien du 16 novembre 2026). Vide si histgis.sol_avant_naissance = ''fille''.';

-- ---------------------------------------------------------------------------
-- § 4-5. Le treillis, l'arbitrage, le comblement.
--
--      Écrit en PL/pgSQL et pas en SQL pur pour une seule raison : le
--      comblement est ITÉRATIF. Un trou peut ne toucher que d'autres trous, et
--      il faut recommencer jusqu'à ce qu'un tour n'attribue plus rien — après
--      quoi ce qui reste est DÉCLARÉ, jamais comblé au jugé.
-- ---------------------------------------------------------------------------
-- VOLATILE, et non STABLE : la fonction crée des tables temporaires. Le
-- déclarer STABLE serait un mensonge au planificateur, et interdirait l'appel
-- dans une transaction en lecture seule sans que l'erreur dise pourquoi.
--
-- UN DÉPARTEMENT À LA FOIS, TOUJOURS, ET C'EST STRUCTUREL.
-- Cette fonction-ci ne traite qu'un département ; `carte_partition_atome` la
-- boucle. La première version acceptait `NULL` et bâtissait UN SEUL treillis
-- national : `ST_Union` sur les frontières des 38 000 communes de France, puis
-- `ST_Polygonize` dessus. Lancée le 2 septembre, elle n'a jamais rendu la main.
--
-- Ce n'est pas une lenteur, c'est un changement de régime : nouer un graphe
-- planaire coûte en n log n dans le meilleur cas et bien davantage quand les
-- arêtes se croisent, et rien dans le résultat ne le justifie — un atome ne
-- dispute jamais une face à un autre situé à cent kilomètres. Le découpage par
-- département avec anneau de contexte rend EXACTEMENT le même TREILLIS, puisque
-- l'anneau contient tout ce qui peut toucher le département.
--
-- *Une opération globale qui n'a que des effets locaux doit être découpée ;
-- le seul travail est de choisir un cadre plus large que la portée des effets.*
--
-- ET CE PARAGRAPHE A DIT « LE MÊME DESSIN » JUSQU'AU 5 SEPTEMBRE 2026, CE QUI
-- EST FAUX. Le treillis est découpable ; LA REPRISE NE L'EST PAS. Dans
-- `partition_reprise`, le bloc `vivant` est filtré par le département et le
-- bloc `mere` interroge `atom_geom_anr` sans restriction : à l'échelle d'un
-- département, moins de filles concourent pour le même morceau, et une fille
-- qui perd au national gagne en local. Mesuré le 5 septembre : 13 filles
-- muettes au national, 1 seule vue par la carte, qui boucle par département.
--
-- *Une opération n'est découpable que si ses effets sont locaux. Le treillis
-- l'est, un arbitrage entre prétendants ne l'est pas, et les deux vivaient dans
-- ce fichier sous la même justification.*
--
-- Corollaire non résolu, et plus gênant que l'écart de comptage : une fratrie à
-- cheval sur deux départements peut se voir attribuer le même morceau deux
-- fois, une fois dans chaque passe. La ligne « couture entre départements » du
-- § 7 est exactement l'endroit où cela se lirait — elle a été écrite pour
-- surveiller le treillis, elle surveille aussi ceci.
-- Lue par le § (d bis) ; remplie par `170`. Vide, elle ne change rien.
CREATE TABLE IF NOT EXISTS anr_variante_geom (
    poly_id  text PRIMARY KEY,
    atom_id  text NOT NULL,
    periode  daterange NOT NULL,
    verdict  text,
    geom     geometry(MultiPolygon, 2154) NOT NULL
);
CREATE INDEX IF NOT EXISTS anr_variante_geom_geom_idx ON anr_variante_geom USING gist (geom);

-- Lue par le § (e) ; remplie par `197` (l'étang de Berre). Vide, elle ne
-- change rien. Un plan d'eau déclaré ici n'est le sol de personne : une face
-- orpheline dont le point intérieur y tombe reste BLANCHE au lieu d'être
-- comblée. Elle ne retire rien à une face qu'un polygone source réclame.
CREATE TABLE IF NOT EXISTS plan_eau (
    nom   text PRIMARY KEY,
    geom  geometry(MultiPolygon, 2154) NOT NULL,
    note  text
);
CREATE INDEX IF NOT EXISTS plan_eau_geom_idx ON plan_eau USING gist (geom);
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'histgis_carte') THEN
        GRANT SELECT ON plan_eau TO histgis_carte;
    END IF;
END $$;

CREATE FUNCTION partition_un_dep(p_date date, p_dep text)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE
-- 30 NOVEMBRE 2026 — LES PLANS GÉNÉRIQUES. PL/pgSQL garde le plan de chaque
-- requête de la fonction ; au sixième appel dans une même session, il peut
-- passer à un plan GÉNÉRIQUE, établi sans connaître la date ni le
-- département. Mesuré sur 76 en 1973 : 4,6 s aux cinq premiers appels, 38 s à
-- partir du sixième. Or l'export appelle la partition des centaines de fois
-- par session : il tournait presque tout entier sur les plans lents. Le
-- réglage vaut pour la durée de l'appel, fonctions appelées comprises.
SET plan_cache_mode = force_custom_plan
AS $$
-- `RETURNS TABLE` déclare `atom_id`, `geom`, `source`, `motif` et `dedans`
-- comme des VARIABLES PL/pgSQL, et les tables temporaires ci-dessous portent
-- des colonnes des mêmes noms. Sans cette directive, la moindre référence non
-- qualifiée — `DELETE FROM t84_src WHERE geom IS NULL OR …` — échoue à l'exécution
-- sur « column reference is ambiguous », et pas au chargement du fichier : le
-- corps d'une fonction PL/pgSQL n'est analysé qu'au premier appel.
--
-- `use_column` est sans danger ici : les seules vraies variables sont `n_pose`
-- et `tour`, qui ne portent le nom d'aucune colonne. *Une fonction qui rend une
-- table se donne un jeu de noms réservés, et il vaut mieux le déclarer une fois
-- que le contourner à chaque ligne.*
#variable_conflict use_column
DECLARE
    n_pose  bigint;
    tour    int := 0;
    fid_max int;
    proches_dep text[];
BEGIN
    -- Le garde-fou qui manquait. Sans lui, un `NULL` égaré ici rebâtit le
    -- treillis national et la session semble bloquée sans un mot.
    IF p_dep IS NULL THEN
        RAISE EXCEPTION 'partition_un_dep : un département est obligatoire. '
                        'Pour la France entière, appeler '
                        'carte_partition_atome(date), qui boucle.';
    END IF;

    -- `partition_reprise` est appelée une fois et matérialisée : elle est
    -- coûteuse, et le § 4 en a besoin deux fois — pour donner à la fille, puis
    -- pour retrancher de la mère.
    DROP TABLE IF EXISTS t84_rep;
    -- Le voisinage, UNE fois (voir `partition_reprise_parmi`).
    proches_dep := ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x);

    CREATE TEMP TABLE t84_rep ON COMMIT DROP AS
    SELECT * FROM partition_reprise_parmi(p_date, p_dep, proches_dep);
    CREATE INDEX ON t84_rep (atom_id);
    CREATE INDEX ON t84_rep (mere_id);

    -- § 4 ter : les filles pas encore nées ne sont pas dessinées, et leur
    -- reprise est retirée AVANT que la mère soit réduite : la mère garde
    -- alors tout son polygone ANR de la date. Les rétablies restent servies.
    DROP TABLE IF EXISTS t84_nait;
    CREATE TEMP TABLE t84_nait ON COMMIT DROP AS
    SELECT * FROM partition_a_naitre_parmi(p_date, p_dep, proches_dep);
    DELETE FROM t84_rep r USING t84_nait n WHERE r.atom_id = n.atom_id;

    -- (a) La source : ANR, la reprise, le repli — un polygone par atome.
    DROP TABLE IF EXISTS t84_src;
    CREATE TEMP TABLE t84_src ON COMMIT DROP AS
    WITH proches AS (SELECT unnest(proches_dep) AS atom_id),
    -- `dedans` sépare le département demandé de son anneau de contexte : le
    -- contexte tient la topologie et ne sort jamais du résultat.
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction,
               bool_or(p_dep IS NULL OR u.dep = p_dep) AS dedans
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL
                OR m.atom_id IN (SELECT atom_id FROM proches))
        GROUP  BY m.atom_id, a.fraction
    ),
    rep AS (SELECT * FROM t84_rep)
    SELECT v.atom_id,
           v.fraction,
           v.dedans,
           coalesce(r.geom, ga.geom, gc.geom, ag.geom)     AS geom,
           CASE WHEN r.atom_id IS NOT NULL THEN 'reprise'
                WHEN ga.atom_id IS NOT NULL THEN 'anr'
                WHEN gc.geom IS NOT NULL THEN 'anr'
                WHEN ag.atom_id IS NOT NULL THEN 'repli'
                ELSE 'sans_geom' END                       AS source
    FROM   vivant v
    LEFT   JOIN rep r ON r.atom_id = v.atom_id
    LEFT   JOIN atom_geom_anr ga
           ON ga.atom_id = v.atom_id AND ga.periode @> p_date
    -- LA COMMUNE FUSIONNÉE QUI GARDE SON APPARTENANCE — 13 octobre 2026, arbitrage
    -- d'Adrien : « les communes fusionnées on garde leur appartenance pour tracer
    -- leur chemin mais il faut modifier la carte en conséquence ». Goux, réunie à
    -- Dole en 1973, garde son canton jusqu'en 1999 ; son ANR est close, et son
    -- repli est le polygone du SUCCESSEUR — Dole entière. En 1980 la carte lui
    -- donnait 3 719 ha, superposés aux deux fractions de Dole. Un atome vivant
    -- dont l'ANR s'est tue avant la date, et qu'aucune reprise ne sert, est donc
    -- dessiné sur son DERNIER polygone ANR : source datée, plus petite que celle
    -- de la commune qui l'a absorbée, elle gagne ses faces au § (d) et la ville
    -- sort diminuée d'autant — le sol n'est compté qu'une fois.
    LEFT   JOIN LATERAL (
        SELECT x.geom FROM atom_geom_anr x
        WHERE  x.atom_id = v.atom_id AND NOT v.fraction
          AND  upper(x.periode) <= p_date
        ORDER  BY upper(x.periode) DESC LIMIT 1) gc ON ga.atom_id IS NULL AND r.atom_id IS NULL
    LEFT   JOIN atom_geom ag ON ag.atom_id = v.atom_id
    WHERE  NOT EXISTS (SELECT 1 FROM t84_nait n WHERE n.atom_id = v.atom_id);

    -- Le second verrou de la même trappe, et il ne fait pas double emploi : le
    -- `HAVING` de `partition_reprise` écarte les vides QU'ELLE produit, celui-ci
    -- écarte tous les autres, d'où qu'ils viennent. Un polygone vide entre dans
    -- le treillis, ne borde rien, ne gagne aucune face et disparaît sans un mot
    -- — il n'est même pas compté comme atome sans face.
    --
    -- CE QU'IL FAUT SAVOIR AVANT DE S'EN FÉLICITER : cette ligne SUPPRIME, elle
    -- ne fait pas retomber sur le repli. Le `coalesce` ci-dessus a déjà choisi
    -- sa source, et un `atom_geom_anr` vide serait pris par lui avant que le
    -- repli ait sa chance. Écarté ici, un tel atome deviendrait absent plutôt
    -- que fantôme — mieux, mais pas encore juste. Aucun cas n'est connu à ce
    -- jour ; s'il en paraît un, le remède est dans le `coalesce`, pas ici.
    DELETE FROM t84_src WHERE geom IS NULL OR ST_IsEmpty(geom);

    -- LES MUETS — 27 octobre 2026, signalé par Adrien (Missy-aux-Bois, 02).
    -- Une commune qu'ANR dessine à la date mais qui n'a AUCUN rattachement
    -- n'entrait pas dans `vivant` : son sol devenait un trou interne, et le
    -- comblement (§ e) le donnait au voisin. Missy, sans canton de 1941 à
    -- 1968, était dessinée par Saconin-et-Breuil (11,7 km² au lieu de 8,7) :
    -- l'erreur de la base devenait invisible sur la carte, de 177 à 655
    -- communes par année entre 1945 et 1985. *Le comblement est fait pour les
    -- interstices du dessin, pas pour les trous de la base.*
    -- Le muet entre dans le treillis pour y tenir son sol, et n'en sort pas
    -- (`dedans` faux) : sa place reste BLANCHE, et `check_partition` la compte.
    -- Garde : un polygone qu'un atome vivant recouvre à plus de 5 % n'est pas
    -- un muet mais un ancien contour (fusion, rétablissement) — il reste dehors.
    INSERT INTO t84_src (atom_id, fraction, dedans, geom, source)
    SELECT g.atom_id, false, false, g.geom, 'muet'
    FROM   atom_geom_anr g
    JOIN   atom a ON a.atom_id = g.atom_id
    WHERE  g.periode @> p_date
      AND  NOT a.fraction AND g.atom_id NOT LIKE '%#%'
      AND  NOT ST_IsEmpty(g.geom)
      AND  g.geom && (SELECT ST_Extent(s.geom) FROM t84_src s WHERE s.dedans)
      AND  NOT EXISTS (SELECT 1 FROM t84_src s WHERE s.atom_id = g.atom_id)
      -- Ni l'atome ni aucune de ses fractions n'a de rattachement. Par
      -- `atom.cassini` (l'entier et ses fractions `X#…` partagent la même
      -- valeur, X) et non par `m.atom_id LIKE g.atom_id || '#%'` : un motif qui
      -- change à chaque ligne ne se sert d'aucun index, et `membership` était
      -- relue pour chaque polygone candidat — 43 s sur 68 pour la
      -- Seine-Maritime en 1973, 0,3 s ainsi (30 novembre 2026 ; sortie
      -- identique sur 76, 02, 38, et les 74 muets de Belfort en 1900).
      AND  NOT EXISTS (SELECT 1 FROM atom f
                        JOIN   membership m ON m.atom_id = f.atom_id
                        WHERE  f.cassini = g.atom_id AND m.periode @> p_date)
      AND  NOT EXISTS (SELECT 1 FROM t84_src s
                        WHERE s.geom && g.geom AND ST_Intersects(s.geom, g.geom)
                          AND ST_Area(ST_Intersection(s.geom, g.geom)) > 0.05 * ST_Area(g.geom));

    -- La mère se réduit à ce qu'elle garde. Sans cela, le treillis verrait la
    -- fille ET sa mère revendiquer le même sol, et `source_datee` donnerait le
    -- sol à la mère — le contraire de ce que la reprise vient d'établir.
    UPDATE t84_src s
       SET geom = ST_Multi(ST_CollectionExtract(
                      ST_Difference(s.geom, x.pris), 3))
      FROM (SELECT r.mere_id, ST_UnaryUnion(ST_Collect(r.geom)) AS pris
              FROM t84_rep r
             GROUP BY r.mere_id) x
     WHERE s.atom_id = x.mere_id
       AND NOT ST_IsEmpty(ST_CollectionExtract(
                              ST_Difference(s.geom, x.pris), 3));

    -- (b) Un propriétaire par polygone DISTINCT. Les fractions d'une même
    --     commune partagent le leur : elles ne doivent pas se disputer le
    --     treillis, elles ressortiront dupliquées au § 6, drapeau compris.
    --
    --     Le regroupement porte sur l'EMPREINTE seule. Ajouter `geom` au
    --     GROUP BY reviendrait à grouper aussi par l'opérateur d'égalité de
    --     PostGIS, dont la sémantique a changé entre versions : deux polygones
    --     identiques pourraient former deux groupes, et le treillis les verrait
    --     se disputer leur propre sol.
    DROP TABLE IF EXISTS t84_prop;
    CREATE TEMP TABLE t84_prop ON COMMIT DROP AS
    --     `(array_agg(...))[1]` plutôt que `min(geom)` : l'agrégat `min` sur
    --     une géométrie dépend d'un opclass btree que toutes les versions de
    --     PostGIS n'exposent pas de la même façon. Un tableau, si.
    SELECT (row_number() OVER (ORDER BY min(atom_id)))::int   AS pid,
           md5(ST_AsBinary(geom))                             AS empreinte,
           (array_agg(geom ORDER BY atom_id))[1]              AS geom,
           ST_Area((array_agg(geom ORDER BY atom_id))[1])     AS aire,
           bool_and(source = 'repli')                         AS est_repli,
           bool_or(dedans)                                    AS dedans,
           min(source)                                        AS source
    FROM   t84_src
    GROUP  BY md5(ST_AsBinary(geom));

    CREATE INDEX ON t84_prop USING gist (geom);
    ANALYZE t84_prop;

    -- (c) Le treillis. L'AGRÉGAT `ST_Union` sur les frontières, et surtout pas
    --     `ST_Node(ST_Collect(...))` : `ST_Collect` empile sans nouer et rend
    --     une GeometryCollection que `ST_Node` refuse. `ST_Union` noue en
    --     rendant une MultiLineString — sans quoi deux frontières qui se
    --     croisent hors sommet ne polygonisent pas, et la face manquante
    --     devient un trou que le § (e) comblerait sans savoir pourquoi.
    DROP TABLE IF EXISTS t84_face;
    CREATE TEMP TABLE t84_face ON COMMIT DROP AS
    SELECT (row_number() OVER ())::int AS fid,
           g                           AS geom,
           ST_PointOnSurface(g)        AS pt,
           NULL::int                   AS pid,
           NULL::text                  AS motif
    --     Trois niveaux et pas deux : `ST_Polygonize` n'a pas de variante
    --     scalaire, c'est un AGRÉGAT. L'appeler dans la même liste de sélection
    --     que le `ST_Dump` qui le consomme mêle un agrégat et une fonction à
    --     retour multiple, ce que le planificateur traite mal selon la version.
    --     On agrège d'abord, on déplie ensuite.
    FROM  (SELECT (ST_Dump(p)).geom AS g
             FROM (SELECT ST_Polygonize(l) AS p
                     FROM (SELECT ST_Union(ST_Boundary(geom)) AS l
                             FROM t84_prop) n) q) d
    WHERE NOT ST_IsEmpty(g);

    CREATE INDEX ON t84_face USING gist (pt);
    CREATE INDEX ON t84_face USING gist (geom);
    CREATE INDEX ON t84_face (fid);
    ANALYZE t84_face;

    -- (d) L'arbitrage. Une face, un propriétaire.
    WITH cand AS (
        SELECT f.fid, p.pid, p.est_repli, p.aire
        FROM   t84_face f
        JOIN   t84_prop p ON ST_Contains(p.geom, f.pt)
    ),
    enr AS (
        SELECT c.*,
               count(*)      OVER (PARTITION BY fid) AS n_cand,
               count(*) FILTER (WHERE NOT est_repli)
                             OVER (PARTITION BY fid) AS n_date
        FROM   cand c
    ),
    pris AS (
        SELECT DISTINCT ON (fid) fid, pid,
               CASE WHEN n_cand = 1 THEN 'unique'
                    WHEN n_date = 1 THEN 'source_datee'
                    ELSE 'departage' END AS motif
        FROM   enr
        ORDER  BY fid, est_repli, aire, pid
    )
    UPDATE t84_face f SET pid = pris.pid, motif = pris.motif
      FROM pris WHERE pris.fid = f.fid;

    -- (d bis) LA SUCCESSION — 6 décembre 2026, signalé par Adrien (Onet-le-
    -- Château et Salles-Curan, 12). Une commune RÉUNIE AVANT 1870 n'a pas
    -- d'atome : ANR la dessine, personne ne la réclame, et son sol est un trou
    -- du treillis. Le comblement (§ e) le donnait d'un bloc au voisin de plus
    -- long bord : en 1815, 294 km² de vingt-six communes du Lévézou et du
    -- Ségala à Salles-Curan (66 km² chez ANR), et les sept communes réunies
    -- à Onet-le-Château en 1837 (24,7 km²) au muet Sébazac, donc en blanc.
    -- Mesuré sur toute la France : 8 711 km² en 1815, 980 en 1850
    -- (`sql/diag/diag_succession.sql`).
    --
    -- Le sol orphelin va à l'atome dont un TÉMOIN le couvre, dans cet ordre :
    --   1. un atome vivant avant un atome que la base rattache avant sa
    --      naissance ANR (Druelle, posée dès 1815 par `169`) ;
    --   2. la variante ANR écartée par `82` et valide à la date (`170`) —
    --      témoin contemporain : Montjaux 0B jusqu'en 1834 contient
    --      Castelnau-Pégayrols, Sauclières 0A La Couvertoirade ;
    --   3. le premier polygone ANR POSTÉRIEUR à la date — celui qui l'a reçu
    --      à la réunion ;
    --   4. un non-muet avant un muet, puis le plus petit témoin.
    -- Ce qu'aucun témoin ne couvre reste au comblement.
    --
    -- LES TROUS OUVERTS. Un trou qui touche le bord du treillis n'est pas une
    -- face : `ST_Polygonize` ne ferme que ce qui est fermé. La Couvertoirade
    -- (Larzac, 63 km² en bordure de l'Hérault) restait ainsi BLANCHE en 1815,
    -- invisible au comblement comme à toute recette sur les faces. Ce que les
    -- témoins couvrent hors du treillis y entre donc comme faces orphelines.
    --
    -- Les découpes se font sur une grille de 1 cm (`gridSize`, GEOS ≥ 3.9) :
    -- sans elle, GEOS lève une TopologyException sur les polygones ANR de
    -- l'Aveyron dès 1815.
    DROP TABLE IF EXISTS t84_porteur;
    CREATE TEMP TABLE t84_porteur ON COMMIT DROP AS
    SELECT DISTINCT ON (s.atom_id) s.atom_id, p.pid, p.source = 'muet' AS muet,
           s.dedans, false AS nait
    FROM   t84_src s
    JOIN   t84_prop p ON p.empreinte = md5(ST_AsBinary(s.geom))
    ORDER  BY s.atom_id, p.pid;

    INSERT INTO t84_porteur (atom_id, pid, muet, dedans, nait)
    SELECT n.atom_id,
           (SELECT max(p.pid) FROM t84_prop p) + row_number() OVER (ORDER BY n.atom_id),
           false,
           EXISTS (SELECT 1 FROM membership m
                   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                   WHERE m.atom_id = n.atom_id AND m.periode @> p_date AND u.dep = p_dep),
           true
    FROM   t84_nait n
    WHERE  NOT EXISTS (SELECT 1 FROM t84_porteur x WHERE x.atom_id = n.atom_id);

    DROP TABLE IF EXISTS t84_temoin;
    CREATE TEMP TABLE t84_temoin ON COMMIT DROP AS
    SELECT pt.atom_id, pt.pid, pt.muet, pt.nait, t.des, ST_Area(t.geom) AS aire, t.geom
    FROM   t84_porteur pt
    JOIN  (SELECT v.atom_id, DATE '-infinity' AS des, v.geom
           FROM   anr_variante_geom v WHERE v.periode @> p_date
           UNION  ALL
           SELECT g.atom_id, lower(g.periode), g.geom
           FROM   atom_geom_anr g WHERE lower(g.periode) > p_date) t
           ON t.atom_id = pt.atom_id
    WHERE  t.geom && (SELECT ST_Extent(s.geom) FROM t84_src s WHERE s.dedans);
    CREATE INDEX ON t84_temoin USING gist (geom);
    ANALYZE t84_temoin;

    -- les trous ouverts : ce que les témoins couvrent hors du treillis
    SELECT max(fid) INTO fid_max FROM t84_face;
    INSERT INTO t84_face (fid, geom, pt, pid, motif)
    SELECT fid_max + row_number() OVER (), d.geom, ST_PointOnSurface(d.geom), NULL, NULL
    FROM  (SELECT ST_Difference(
                      ST_UnaryUnion(ST_Collect(t.geom), 0.01),
                      (SELECT ST_UnaryUnion(ST_Collect(f.geom), 0.01) FROM t84_face f),
                      0.01) AS g
           FROM   t84_temoin t) x,
           LATERAL ST_Dump(ST_CollectionExtract(x.g, 3)) d
    WHERE  ST_Area(d.geom) > 100;

    SELECT max(fid) INTO fid_max FROM t84_face;
    DROP TABLE IF EXISTS t84_succ;
    CREATE TEMP TABLE t84_succ ON COMMIT DROP AS
    WITH orph AS (SELECT fid, geom FROM t84_face WHERE pid IS NULL),
    inter AS (
        SELECT o.fid, t.pid, t.atom_id, t.nait, t.des, t.muet, t.aire,
               ST_CollectionExtract(ST_Intersection(o.geom, t.geom, 0.01), 3) AS geom
        FROM   orph o
        JOIN   t84_temoin t ON t.geom && o.geom AND ST_Intersects(t.geom, o.geom)
    ),
    cand AS MATERIALIZED (
        SELECT i.fid, i.pid, i.geom,
               row_number() OVER (PARTITION BY i.fid
                                  ORDER BY i.nait, i.des, i.muet, i.aire, i.atom_id) AS rang
        FROM   inter i
        WHERE  ST_Area(i.geom) > 0
    )
    SELECT c.fid, c.pid,
           ST_CollectionExtract(
               CASE WHEN prev.g IS NULL THEN c.geom
                    ELSE ST_Difference(c.geom, prev.g, 0.01) END, 3) AS geom
    FROM   cand c
    LEFT   JOIN LATERAL (
           SELECT ST_UnaryUnion(ST_Collect(c2.geom), 0.01) AS g
           FROM   cand c2 WHERE c2.fid = c.fid AND c2.rang < c.rang) prev ON true;
    DELETE FROM t84_succ s WHERE ST_IsEmpty(s.geom);

    -- un atome rattaché avant sa naissance ANR n'a pas de polygone : il
    -- entre au treillis par ce qu'il reçoit, et nulle part ailleurs.
    INSERT INTO t84_src (atom_id, fraction, dedans, geom, source)
    SELECT pt.atom_id, false, pt.dedans, x.g, 'succession'
    FROM   t84_porteur pt
    JOIN  (SELECT s.pid, ST_Multi(ST_UnaryUnion(ST_Collect(s.geom), 0.01)) AS g
           FROM t84_succ s GROUP BY s.pid) x ON x.pid = pt.pid
    WHERE  pt.nait;
    INSERT INTO t84_prop (pid, empreinte, geom, aire, est_repli, dedans, source)
    SELECT pt.pid, md5(ST_AsBinary(s.geom)), s.geom, ST_Area(s.geom), false,
           s.dedans, 'succession'
    FROM   t84_porteur pt
    JOIN   t84_src s ON s.atom_id = pt.atom_id AND s.source = 'succession'
    WHERE  pt.nait;

    INSERT INTO t84_face (fid, geom, pt, pid, motif)
    SELECT fid_max + row_number() OVER (), d.geom, ST_PointOnSurface(d.geom),
           x.pid, x.motif
    FROM  (SELECT s.pid, 'succession' AS motif, s.geom
           FROM   t84_succ s
           UNION  ALL
           -- le reste de la face, que le comblement traitera
           SELECT NULL, NULL,
                  ST_CollectionExtract(ST_Difference(o.geom, u.g, 0.01), 3)
           FROM   t84_face o
           JOIN  (SELECT s.fid, ST_UnaryUnion(ST_Collect(s.geom), 0.01) AS g
                  FROM t84_succ s GROUP BY s.fid) u ON u.fid = o.fid
           WHERE  o.pid IS NULL) x,
           LATERAL ST_Dump(x.geom) d
    WHERE  ST_Area(d.geom) > 0;

    DELETE FROM t84_face f
     WHERE f.fid <= fid_max AND f.pid IS NULL
       AND f.fid IN (SELECT s.fid FROM t84_succ s);

    -- (e) Le comblement, itératif. Au voisin partageant le plus long bord —
    -- qui n'est pas un muet quand un autre voisin existe (6 décembre 2026) :
    -- le muet garde sa place blanche, il n'a pas à l'étendre au sol d'autrui.
    --
    -- L'EAU — 14 décembre 2026, signalé par Adrien (« enlever l'étang de Berre
    -- de 1992 à 2012 »). Aucun polygone source, ANR ou GEOFLA, d'aucune date,
    -- ne contient l'étang. Jusqu'en 1992 il touche la mer par le chenal de
    -- Caronte : trou ouvert, pas une face, il reste blanc. Du 22 mars 1992 à
    -- 2012, Martigues et Istres sont en fractions, dessinées sur leur repli
    -- GEOFLA, et le polygone GEOFLA de Martigues enjambe le chenal : l'étang
    -- devient une face fermée de 154,8 km², que ce comblement donnait d'un
    -- bloc à Berre-l'Étang (plus long bord). Une face orpheline couverte par
    -- `plan_eau` n'est pas un interstice : elle sort du comblement et reste
    -- blanche. *Un trou que rien n'a jamais couvert n'est pas un oubli du
    -- dessin.*
    UPDATE t84_face f SET motif = 'eau'
     WHERE f.pid IS NULL
       AND EXISTS (SELECT 1 FROM plan_eau e
                    WHERE e.geom && f.pt AND ST_Covers(e.geom, f.pt));

    LOOP
        tour := tour + 1;
        WITH orphelin AS (SELECT fid, geom FROM t84_face
                          WHERE pid IS NULL AND motif IS DISTINCT FROM 'eau'),
        voisin AS (
            SELECT DISTINCT ON (o.fid) o.fid, v.pid
            FROM   orphelin o
            JOIN   t84_face v ON v.pid IS NOT NULL
                             AND v.fid <> o.fid
                             AND ST_Intersects(o.geom, v.geom)
            JOIN   t84_prop vp ON vp.pid = v.pid
            ORDER  BY o.fid,
                      vp.source = 'muet',
                      ST_Length(ST_Intersection(ST_Boundary(o.geom),
                                                ST_Boundary(v.geom))) DESC,
                      v.pid
        )
        UPDATE t84_face f SET pid = voisin.pid, motif = 'comblement'
          FROM voisin WHERE voisin.fid = f.fid;
        GET DIAGNOSTICS n_pose = ROW_COUNT;
        EXIT WHEN n_pose = 0 OR tour > 20;
    END LOOP;

    -- (f) Recomposer, puis rendre à chaque atome ce que porte son polygone.
    --     Le motif rendu est le plus NOTABLE des faces qui composent l'atome,
    --     pas le premier venu : un polygone dont une seule face a été comblée
    --     doit le dire. L'ordre va du plus arbitraire au plus sûr.
    RETURN QUERY
    WITH net AS (
        SELECT f.pid,
               ST_Multi(ST_CollectionExtract(
                   ST_UnaryUnion(ST_Collect(f.geom)), 3)) AS g,
               CASE WHEN bool_or(f.motif = 'comblement')   THEN 'comblement'
                    WHEN bool_or(f.motif = 'succession')   THEN 'succession'
                    WHEN bool_or(f.motif = 'departage')    THEN 'departage'
                    WHEN bool_or(f.motif = 'source_datee') THEN 'source_datee'
                    ELSE 'unique' END AS motif
        FROM   t84_face f
        WHERE  f.pid IS NOT NULL
        GROUP  BY f.pid
    )
    SELECT s.atom_id, n.g, s.source, n.motif, s.dedans
    FROM   t84_src s
    JOIN   t84_prop p ON p.empreinte = md5(ST_AsBinary(s.geom))
    JOIN   net n ON n.pid = p.pid
    WHERE  s.dedans;
END $$;

COMMENT ON FUNCTION partition_un_dep(date, text) IS
    'Le treillis d''UN département, anneau de contexte compris. Passer par carte_partition_atome() plutôt que l''appeler directement.';


-- Le dispatcheur. Un département, ou la France département par département —
-- jamais la France d'un seul tenant, pour la raison exposée plus haut.
--
-- `RAISE NOTICE` à chaque département : une passe nationale dure des minutes,
-- et une fonction muette qui dure des minutes est indiscernable d'une fonction
-- bloquée. C'est précisément ce qui s'est passé au premier essai.
CREATE FUNCTION carte_partition_atome(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE
-- 30 NOVEMBRE 2026 — LES PLANS GÉNÉRIQUES. PL/pgSQL garde le plan de chaque
-- requête de la fonction ; au sixième appel dans une même session, il peut
-- passer à un plan GÉNÉRIQUE, établi sans connaître la date ni le
-- département. Mesuré sur 76 en 1973 : 4,6 s aux cinq premiers appels, 38 s à
-- partir du sixième. Or l'export appelle la partition des centaines de fois
-- par session : il tournait presque tout entier sur les plans lents. Le
-- réglage vaut pour la durée de l'appel, fonctions appelées comprises.
SET plan_cache_mode = force_custom_plan
AS $$
#variable_conflict use_column
DECLARE
    d      text;
    n_dep  int := 0;
    i      int := 0;
BEGIN
    IF p_dep IS NOT NULL THEN
        RETURN QUERY SELECT * FROM partition_un_dep(p_date, p_dep);
        RETURN;
    END IF;

    SELECT count(DISTINCT u.dep) INTO n_dep
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    WHERE  m.periode @> p_date;

    FOR d IN
        SELECT DISTINCT u.dep
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  m.periode @> p_date
        ORDER  BY 1
    LOOP
        i := i + 1;
        RAISE NOTICE 'carte_partition_atome %/% : département %', i, n_dep, d;
        RETURN QUERY SELECT * FROM partition_un_dep(p_date, d);
    END LOOP;
END $$;

COMMENT ON FUNCTION carte_partition_atome(date, text) IS
    'La trame communale nettoyée à une date : une face, un propriétaire. Un département, ou la France département par département. Ex : SELECT * FROM carte_partition_atome(''1870-12-01'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 6. La carte dissoute. Les limites cantonales sortent des mêmes arêtes que
--      les limites communales : elles coïncident sans qu'on l'ait demandé.
--
--      `n_repris`, `n_repli` et `n_partagees` restent exportés : une unité qui
--      doit sa forme à une reprise, ou qui contient une ville partagée, doit
--      pouvoir le dire à la légende. *Une carte propre qui ne dit pas où elle
--      a tranché est une carte qui ment par omission.*
-- ---------------------------------------------------------------------------
CREATE FUNCTION carte_partition(p_date date, p_niveau text DEFAULT 'canton',
                                p_dep text DEFAULT NULL)
RETURNS TABLE (unit_id text, niveau text, dep text, nom text,
               n_atomes bigint, n_anr bigint, n_repris bigint, n_repli bigint,
               n_partagees bigint,
               geom geometry(MultiPolygon, 2154))
-- VOLATILE par contagion : elle appelle `carte_partition_atome`, qui crée des
-- tables temporaires. Une fonction n'est pas plus stable que ce qu'elle appelle.
LANGUAGE sql VOLATILE AS $$
    WITH pris AS (
        SELECT m.unit_id, m.niveau, c.atom_id, c.geom, c.source, a.fraction
        FROM   carte_partition_atome(p_date, p_dep) c
        JOIN   membership m ON m.atom_id = c.atom_id AND m.periode @> p_date
        JOIN   atom a ON a.atom_id = c.atom_id
        WHERE  m.niveau = p_niveau
    )
    SELECT u.unit_id, u.niveau, u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           count(*) FILTER (WHERE p.source = 'anr'),
           count(*) FILTER (WHERE p.source = 'reprise'),
           count(*) FILTER (WHERE p.source = 'repli'),
           count(*) FILTER (WHERE p.fraction),
           ST_Multi(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(p.geom)), 3))
    FROM   pris p
    JOIN   unit u ON u.unit_id = p.unit_id AND u.niveau = p.niveau
    LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION carte_partition(date, text, text) IS
    'La carte dissoute, sans trou ni superposition hors fractions. Ex : SELECT unit_id, nom, geom FROM carte_partition(''1885-06-01'', ''canton'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 7. La recette. Elle mesure LE COMPOSITE — c'est tout l'objet du fichier.
--
--      Le recouvrement se mesure entre atomes NON-FRACTION : les fractions
--      partagent le polygone de leur mère par construction et se recouvrent
--      exactement, ce qui est déclaré, pas subi.
-- ---------------------------------------------------------------------------
-- LA DATE PAR DÉFAUT EST LE 1ᵉʳ DÉCEMBRE, ET CE N'EST PAS UN DÉTAIL.
-- `cartes/export_web.py` observe l'année au 1ᵉʳ décembre (`MOIS_JOUR`), et
-- `sql/bancs/banc_84.py` en hérite. Cette recette a d'abord porté `1870-01-01` : ses
-- chiffres attendus, tirés du banc, décrivaient donc une carte observée onze
-- mois plus tard que celle qu'elle mesurait. Sur l'Aveyron l'écart s'est vu —
-- 19 reprises contre 18, 3 replis résiduels contre 1 — et rien dans la sortie
-- ne disait que les deux colonnes ne parlaient pas de la même date.
-- *Une colonne « attendu » qui ne partage pas la convention de ce qu'elle
-- compare est pire qu'une colonne vide : elle a l'air de valider.*
-- ET LA RECETTE PASSE PAR UNE TABLE, PAS PAR UNE CTE. Le premier jet lisait
-- `WITH c AS MATERIALIZED (SELECT * FROM carte_partition_atome(…))` puis
-- joignait `c` à `c` par `ST_Intersects`. Sur un département, imperceptible ;
-- sur la France, la fonction a fini ses 90 départements — les NOTICE le
-- disaient — puis n'a plus rendu la main.
--
-- **C'est exactement le piège que `anr.sql § 82` documente en toutes lettres
-- au § 7**, sous le titre « deux pièges de coût, payés en direct » : une CTE
-- matérialisée n'a pas d'index, et `ST_Intersects` a beau porter son `&&` en
-- lui, il n'a plus rien à consulter — PostgreSQL part sur 38 000 × 38 000
-- paires en boucle imbriquée. Je l'ai réécrit six mois après l'avoir lu.
--
-- *Un piège consigné dans le dépôt n'est pas un piège évité : il faut encore
-- que la relecture se fasse à l'endroit où il reparaît.*
--
-- D'où la table temporaire indexée ci-dessous, et le `ST_Intersection` calculé
-- une seule fois par paire — l'autre moitié du même § 7 de `82`.
-- `SET search_path` porté par la fonction elle-même, ajouté le 22 septembre
-- 2026 : appelée par `psql -c "SELECT * FROM histgis.check_...()"`, elle
-- s'exécutait avec le search_path de la SESSION, et ses appels non qualifiés
-- ne résolvaient que sur `histgis`, où le chemin avait été posé à la main
-- une fois, hors de tout script. Sur `histgis_essai` : « function ... does
-- not exist ». Une recette ne doit pas dépendre du réglage de qui la lance.
CREATE FUNCTION check_partition(p_date date DEFAULT '1870-12-01',
                                p_dep text DEFAULT NULL)
RETURNS TABLE (controle text, valeur numeric, attendu text)
LANGUAGE plpgsql VOLATILE
SET search_path = histgis, public
AS $$
#variable_conflict use_column
BEGIN
    -- `DISTINCT ON` : un atome rattaché à des unités de deux départements
    -- (voir `35_atomes_hors_departement.sql`) serait rendu par les deux passes
    -- de la boucle, et se recouvrirait lui-même de toute sa surface. Le
    -- recouvrement afficherait alors un chiffre énorme et parfaitement faux.
    DROP TABLE IF EXISTS t84_chk;
    CREATE TEMP TABLE t84_chk ON COMMIT DROP AS
    SELECT DISTINCT ON (c.atom_id)
           c.atom_id, c.geom, c.source, a.fraction,
           (SELECT min(u.dep)
              FROM membership m
              JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
             WHERE m.atom_id = c.atom_id AND m.periode @> p_date) AS dep
    FROM   carte_partition_atome(p_date, p_dep) c
    JOIN   atom a ON a.atom_id = c.atom_id
    ORDER  BY c.atom_id, c.source;

    CREATE INDEX ON t84_chk USING gist (geom);
    CREATE INDEX ON t84_chk (atom_id);
    ANALYZE t84_chk;

    RETURN QUERY
    -- ATTENDUS REMESURÉS LE 5 SEPTEMBRE 2026, passe nationale, règle mosaïque.
    -- Les valeurs par département datent d'avant et sont signalées comme
    -- telles : elles n'ont pas été rejouées une à une.
    SELECT 'atomes dessinés', count(*)::numeric,
           'France 38 142 au 5 sept. 2026 (38 129 avant la mosaïque) ; av. mosaïque 01 : 458 · 12 : 306 · 78 : 692. Depuis le 17 nov. 2026 (§ 4 ter), moins les filles rendues : 01 : 451 au 1870-12-01'
    FROM   t84_chk
    UNION ALL
    SELECT 'dont repris par différence', count(*)::numeric,
           'France 447 au 5 sept. 2026, contre 433 avant la mosaïque ; av. mosaïque 01 : 7 · 12 : 19 · 78 : 7. Depuis le 17 nov. 2026, les rétablies seules : 01 : 0'
    FROM   t84_chk WHERE source = 'reprise'
    UNION ALL
    SELECT 'dont repli GEOFLA résiduel', count(*)::numeric,
           'France 83 au 5 sept. 2026, contre 84 avant la mosaïque. Les nommer : § 8'
    FROM   t84_chk WHERE source = 'repli'
    UNION ALL
    -- § 4 ter. Vivants en base, non dessinés : leur sol est à la mère.
    SELECT 'filles rendues à la mère (non dessinées)', count(*)::numeric,
           'France 379 au 1870-12-01, 140 au 1900-12-01, 23 au 1930-12-01 (17 nov. 2026) ; 0 si histgis.sol_avant_naissance = ''fille'''
    FROM   partition_a_naitre(p_date, p_dep) n
    WHERE  p_dep IS NULL
       OR  EXISTS (SELECT 1 FROM membership m
                   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                   WHERE m.atom_id = n.atom_id AND m.periode @> p_date AND u.dep = p_dep)
    UNION ALL
    SELECT 'filles rendues mais dessinées (attendu 0)', count(*)::numeric, '0'
    FROM   t84_chk c JOIN partition_a_naitre(p_date, p_dep) n ON n.atom_id = c.atom_id
    UNION ALL
    SELECT 'recouvrement hors fraction, km²',
           round((coalesce(sum(s.aire) FILTER (WHERE s.meme_dep), 0)
                  / 1e6)::numeric, 3),
           '0,000 — c''est le contrôle du fichier'
    FROM  (SELECT ST_Area(ST_Intersection(a.geom, b.geom)) AS aire,
                  (a.dep IS NOT DISTINCT FROM b.dep) AS meme_dep
             FROM t84_chk a
             JOIN t84_chk b ON a.atom_id < b.atom_id
                           AND a.geom && b.geom
                           AND ST_Intersects(a.geom, b.geom)
            WHERE NOT a.fraction AND NOT b.fraction) s
    UNION ALL
    -- LA COUTURE ENTRE DÉPARTEMENTS EST UNE LIGNE À PART, ET IL FAUT LA LIRE.
    -- Le treillis est construit département par département : deux communes
    -- séparées par une limite départementale sont donc arbitrées DEUX FOIS,
    -- une fois dans chaque cadre. Les frontières nouées sont les mêmes, mais
    -- rien ne garantit qu'une lisière disputée tombe du même côté dans les
    -- deux passes, parce que les tiers présents dans le cadre diffèrent.
    -- Attendu : nul ou négligeable. Un chiffre qui monte dirait que
    -- l'assemblage national demande une passe de raccord, et il vaut mieux le
    -- voir sur sa propre ligne que noyé dans le total.
    SELECT 'dont couture entre départements, km²',
           round((coalesce(sum(s.aire) FILTER (WHERE NOT s.meme_dep), 0)
                  / 1e6)::numeric, 3),
           '0,000 depuis le 23 oct. 2026 (anneau GEOFLA + ANR à la date) ; 0,019 du 3 sept. au 23 oct., Arconsat / Saint-Romain-d''Urfé. Sans objet sur un seul département'
    FROM  (SELECT ST_Area(ST_Intersection(a.geom, b.geom)) AS aire,
                  (a.dep IS NOT DISTINCT FROM b.dep) AS meme_dep
             FROM t84_chk a
             JOIN t84_chk b ON a.atom_id < b.atom_id
                           AND a.geom && b.geom
                           AND ST_Intersects(a.geom, b.geom)
            WHERE NOT a.fraction AND NOT b.fraction) s
    UNION ALL
    SELECT 'somme des aires hors fraction, km²',
           round((sum(ST_Area(geom)) / 1e6)::numeric, 0),
           'à comparer à l''emprise de snapshot_geom_anr à la même date'
    FROM   t84_chk WHERE NOT fraction
    UNION ALL
    SELECT 'géométries invalides', count(*)::numeric, '0'
    FROM   t84_chk WHERE NOT ST_IsValid(geom);
END $$;

COMMENT ON FUNCTION check_partition(date, text) IS
    'Recettes de anr.sql § 84. Ex : SELECT * FROM check_partition(''1870-01-01'', ''01'');';

-- Une procédure, et pas une fonction : `check_partition` est en lecture seule
-- par construction, donc c'est ici — et seulement ici — que la mesure se pose
-- dans `p84_trace`. Un même couple (date, département) peut être journalisé
-- plusieurs fois : la table garde l'historique, elle ne le remplace pas.
CREATE PROCEDURE partition_journalise(p_date date DEFAULT '1870-01-01',
                                      p_dep text DEFAULT NULL)
LANGUAGE sql
SET search_path = histgis, public      -- même motif que check_partition
AS $$
    INSERT INTO p84_trace (p_date, dep, quoi, n, km2, note)
    SELECT p_date, p_dep, c.controle,
           CASE WHEN c.controle LIKE '%km²' THEN NULL ELSE c.valeur::bigint END,
           CASE WHEN c.controle LIKE '%km²' THEN c.valeur END,
           c.attendu
    FROM   check_partition(p_date, p_dep) c;
$$;

COMMENT ON PROCEDURE partition_journalise(date, text) IS
    'Pose les recettes de 84 dans p84_trace. Ex : CALL partition_journalise(''1870-01-01'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 8. Ce qui reste ouvert, et qu'il ne faut pas croire réglé.
--
--   1. LES FRACTIONS. 333 atomes-fraction et les villes partagées gardent le
--      polygone de la commune entière. Le § 6 les compte dans `n_partagees` ;
--      la page les hachure. Rien ici ne prétend les découper.
--      DEPUIS LE 3 OCTOBRE 2026, `anr.sql § 99` les découpe par
--      les lignes de `98`, en REMPLAÇANT `carte_partition_atome` et
--      `carte_partition` de ce fichier. Rejouer `84` seul défait ce
--      branchement sans erreur : rejouer `99` juste après.
--
--   2. LE REPLI RÉSIDUEL. Les atomes qu'ANR ne pourvoit à AUCUNE date — les
--      six doublons nommés au § 8 de `82` en tête — n'ont pas de reprise
--      possible et gardent leur polygone de 2011. Ils sont peu nombreux et
--      identifiés : `check_partition` les compte, et ils méritent d'être
--      nommés un par un plutôt que corrigés en bloc. Pour les nommer :
--
--        SELECT c.atom_id, a.insee_geofla, coalesce(n.nom, g.nom_comm) AS nom
--        FROM   carte_partition_atome('1870-12-01', '12') c
--        JOIN   atom a ON a.atom_id = c.atom_id
--        LEFT   JOIN noms_geofla n ON n.insee = a.insee_geofla
--        LEFT   JOIN geofla_commune g ON g.insee_com = a.insee_geofla
--        WHERE  c.source = 'repli';
--
--   2 bis. LE COÛT. Le treillis se paie par département, jamais en bloc : voir
--      l'en-tête de `partition_un_dep`. Un appel national boucle sur les
--      départements et annonce chacun par un NOTICE ; c'est long, mais ça
--      finit. Pour suivre un chantier, préférer département par département —
--      `check_partition` accepte un `dep` en second argument.
--
--   3. LE COMBLEMENT EST UN ARBITRAGE, pas une mesure. 33 km² sur 23
--      départements à 1870, en 1 988 faces — 1,7 ha en moyenne, donc des
--      lisières et non du territoire. Mais si une exécution future voit ce
--      chiffre grossir, c'est le signe que le cadre est trop étroit (§ 3) ou
--      qu'une source manque, pas que la carte s'améliore.
--
--   4. CE FICHIER NE VALIDE PAS LE REPORT ARRIÈRE DE `11`. Il rend dessinable
--      ce que la base affirme ; il ne dit pas si elle a raison de faire vivre
--      Villieu en 1870. Cette question-là est celle de
--      `83_anr_ecart_couverture.sql`, et elle reste à jouer.
--
--   5. `export_web.py` NE LIT PAS ENCORE `84`. Tant qu'il tire
--      `coalesce(ga.geom, ag.geom)`, la carte web garde ses coutures. Le
--      branchement est une étape à part, pour que la trame nettoyée puisse
--      être comparée à l'ancienne avant de la remplacer.
--
--   6. LA REPRISE N'EST PAS DÉCOUPABLE PAR DÉPARTEMENT, et le fichier l'a
--      affirmé pendant trois jours — voir l'en-tête de `partition_un_dep`.
--      Le treillis l'est, l'arbitrage entre prétendants ne l'est pas. Tant que
--      le bloc `mere` de `partition_reprise` ignore `p_dep`, la carte voit
--      moins de filles muettes que la France entière (1 contre 13 à 1870), et
--      une fratrie à cheval sur deux départements peut recevoir deux fois le
--      même morceau. À mesurer sur la ligne « couture entre départements »
--      AVANT de toucher à quoi que ce soit : c'est peut-être nul.
--
--   7. UNE FRATRIE CONTIGUË N'ÉTAIT PAS DÉPLIÉE — **CORRIGÉ LE 5 SEPTEMBRE
--      2026**, la règle en vigueur étant désormais celle du § 4 bis. Ce qui
--      suit décrit le défaut tel qu'il a été trouvé, et reste la seule raison
--      pour laquelle `partition_reprise_morceau` existe encore.
--      L'angle mort de la règle d'alors : `ST_Dump` ne sépare que les composantes DÉCONNECTÉES : deux
--      filles voisines nées du même millésime — La Guérinière et L'Épine sur
--      Noirmoutier, les six de Tournon-d'Agenais — se disputent un seul
--      morceau, `DISTINCT ON (mid)` le donne à une seule, et **la sœur servie
--      est dessinée trop grande** (L'Épine reçoit 16,4 km² pour un repli de
--      8,7 ; Bourlens 73,5 pour 15,6). Mesuré le 5 septembre : 13 muettes,
--      ~158 km². Aucune recette ne l'attrapait, LA SOMME ÉTANT CONSERVÉE.
--      Partager un morceau connexe au prorata serait un SEUIL dans un
--      algorithme qui revendique de n'en avoir aucun : à décider en le disant,
--      jamais en silence. Le § 7 g de `sql/diag/diag_sans_geometrie.sql` porte la
--      mesure et la liste nominative.
--
--      MESURÉ DE BOUT EN BOUT LE MÊME JOUR, SUR LA CARTE ET NON SUR LA RÈGLE
--      (`sql/diag/diag_fratrie_carte2.sql`) : des six filles de Tournon-d'Agenais,
--      **une seule est dessinée**. Bourlens garde 73,518 km² pour un repli de
--      15,578 ; Anthé, Cazideroque, Thézac, Masquières et Courbiac ne gagnent
--      aucune face et SORTENT DU RÉSULTAT — elles rejoignent les 318 du § 8 de
--      `diag_partition.sql`. Idem pour L'Étang-Bertrand face à Rocheville.
--      66,74 km², six communes, et 94,956 − 73,518 = 21,438 chez la mère : la
--      somme est conservée au km² près. *Un défaut qui conserve la somme ne se
--      trouve pas en pesant ; il faut compter les objets, pas mesurer le tas.*
--
--      ET LE CORRECTIF EST DÉCIDABLE, ce qui n'était pas acquis. La somme des
--      replis des sœurs reproduit le morceau à moins d'un pour cent — 73,793
--      contre 73,518, 18,942 contre 19,080. **La mosaïque des replis pave le
--      territoire à partager.** Donner chaque face à la sœur dont le repli la
--      recouvre n'invente donc aucune ligne : c'est la règle déjà écrite plus
--      haut — « le repli redevient ce qu'il sait faire, un indice de position,
--      jamais une mesure de surface » — appliquée à la FACE au lieu du MORCEAU.
--      Ce n'en est pas moins un changement de règle : il se décide en le
--      disant, et s'éprouve à `sql/bancs/banc_84.py` avant la base.
--
--      Les mesures : `diag_reprise_nulle.sql` donne la distribution — 4
--      reprises sous 1 m², 540 au-dessus de 1 km², RIEN entre les deux, six
--      ordres de grandeur vides ; `diag_fratrie_carte.sql` et son second
--      volet donnent la sortie, fratrie par fratrie.
-- ---------------------------------------------------------------------------

\echo ''
\echo 'anr.sql § 84 posé. Rien n''a été modifié : atom_geom,'
\echo 'atom_geom_anr et membership sont intacts. Éprouver dans cet ordre —'
\echo ''
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'', ''01'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'', ''78'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'');"'
\echo ''
\echo 'La ligne « recouvrement hors fraction » doit valoir 0,000.'
\echo ''
\echo 'La passe nationale boucle sur les départements et annonce chacun par un'
\echo 'NOTICE. Elle dure des minutes ; si elle se taisait, ce serait un blocage.'
\echo ''
\echo 'Comparer ensuite à ce que la carte dessine aujourd''hui :'
\echo '  SELECT unit_id, nom, n_repli FROM histgis.snapshot_geom_anr(''1870-01-01'');'
\echo '  SELECT unit_id, nom, n_repris, n_repli FROM histgis.carte_partition(''1870-01-01'', ''canton'', ''01'');'
\echo ''
-- fin du § 84
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 99 — ancien 99_partition_coupes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e99
-- ============================================================================
-- histgis — anr.sql § 99 : les villes découpées entrent dans la carte
--
--     psql -d histgis -1 -v etape=99 -f sql/anr.sql
--     SELECT * FROM check_coupe_partition('1900-12-01', '03');
--
-- À JOUER APRÈS `84` ET APRÈS `98`, ET À REJOUER APRÈS TOUT REJEU DE `84`.
-- `84` commence par `DROP FUNCTION carte_partition_atome` : le rejouer seul
-- rend la carte d'avant, où chaque fraction porte la commune entière. Rien
-- n'échoue, la carte redevient simplement hachurée. `check_coupe_partition`
-- le dit en tête (WARNING), et `rejouer_apres_rebuild.sh` enchaîne 84 puis 99.
--
-- CE QUE CE FICHIER CORRIGE
-- -------------------------
-- Au 3 octobre 2026, 59 villes ont des lignes (`cartes/coupes_ville.csv`), 57
-- passent la recette de `98`. Mais `carte_coupe_ville()` n'était appelée que
-- par `pose_coupe.py` et `tableau_villes.py`. La partition de `84`, que lit
-- `export_web.py --partition`, faisait toujours entrer les fractions dans le
-- treillis comme UN propriétaire — la commune-mère — et les rendait dupliquées
-- par canton, polygone entier (§ 8-1 de `84`). Le travail de découpe
-- n'atteignait pas la carte.
--
-- LA RÈGLE
-- --------
-- `partition_un_dep()` (84) est jouée telle quelle. On reprend sa sortie :
--
--   0. une fraction vivante que le treillis a perdue au profit de sa propre
--      mère — vivante au niveau circo, avec un polygone ANR qui gagne toutes
--      les faces — reçoit le polygone net de la mère (§ 2 a0). C'est un défaut
--      de `84` antérieur à ce fichier : avant 1941, les cantons des villes
--      dont la circo tient sur la mère n'avaient pas de ville ;
--   1. pour chaque commune dont des fractions sortent du treillis ET qui a une
--      ligne valable à la date, on réunit le polygone NET que le treillis leur
--      a donné — la commune telle qu'arbitrée contre ses voisines ce jour-là ;
--   2. on le découpe par `carte_coupe_ville_sur()` (98) : mêmes lignes, mêmes
--      ancres, même raccord au bord, mêmes miettes et îlots rattachés. Le
--      contour change, la découpe non — c'est la raison d'être des lignes ;
--   3. TOUT OU RIEN, ville par ville et date par date. La découpe n'est prise
--      que si chaque fraction sortie du treillis reçoit exactement un morceau,
--      aucun morceau ne va à une fraction absente, et la somme des morceaux
--      égale le polygone net à 1 m² près (la tolérance de la recette de 98).
--      Sinon la ville sort comme avant, polygone entier, hachurée : une
--      superposition DÉCLARÉE vaut mieux qu'un morceau perdu sans un mot ;
--   4. une fraction découpée garde sa `source` ; son `motif` devient
--      `coupe_ville`. C'est ce motif que `carte_partition()` lit pour ne plus
--      la compter dans `n_partagees`.
--
-- POURQUOI LE POLYGONE NET, ET PAS `cible_ville()`
-- -------------------------------------------------
-- `cible_ville()` donne l'ANR de l'atome-mère ; le treillis donne GEOFLA
-- arbitré contre des voisines ANR (les fractions n'ont pas d'ANR à elles). Les
-- deux diffèrent d'une lisière. Découper la cible puis l'intersecter avec le
-- net laisserait des éclats sans propriétaire de part et d'autre ; découper le
-- net garantit que les morceaux pavent EXACTEMENT ce que le treillis a donné à
-- la commune — donc aucun recouvrement avec les voisines, par construction.
--
-- CE QUE CE FICHIER NE TOUCHE PAS
-- -------------------------------
-- Aucune donnée : `atom_geom`, `atom_geom_anr`, `membership`, `coupe_ville`
-- restent intacts. Il remplace deux fonctions de `84` (`carte_partition_atome`,
-- `carte_partition`) par des versions de même signature, et en pose deux
-- (`partition_coupe_un_dep`, `check_coupe_partition`). `snapshot_geom_anr()`
-- (82), la carte brute, n'est PAS découpée : elle reste la lecture qui dit d'où
-- vient chaque polygone.
--
-- CE QUI RESTE À FAIRE HORS DE CE FICHIER
-- ---------------------------------------
--   * `export_web.py` : les bornes des lignes et des ancres sont ajoutées aux
--     années géométriques (`SQL_BORNES_COUPE`), sans quoi une ligne qui
--     commence en 1982 ne serait tirée qu'à la prochaine borne de forme.
--   * le drapeau `p` (hachure) de la page vient d'`atom_geom.partagee`, qui ne
--     connaît pas la date : une fraction découpée reste hachurée dans la page.
--     À rendre par version (année) dans l'export — étape à part, côté page.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' 99 — les villes découpées entrent dans la partition de 84'
\echo '============================================================'

DO $$
BEGIN
    IF to_regprocedure('histgis.partition_un_dep(date, text)') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 84.';
    END IF;
    IF to_regclass('histgis.coupe_ville') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : coupe_ville absente — '
            'psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql';
    END IF;
    IF to_regprocedure('histgis.carte_coupe_ville_sur(text, date, geometry)') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : carte_coupe_ville_sur() absente — rejouer '
            'sql/villes.sql § 98 (version du 3 octobre 2026 ou après).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 1. La trace. Ce fichier n'écrit aucune donnée ; il trace les fonctions
--      qu'il pose, pour que `diag_passages.sql` sache s'il est passé.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p99_trace (
    quoi text        NOT NULL,          -- 'fonction'
    cle  text        NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM p99_trace WHERE quoi = 'fonction';

-- ---------------------------------------------------------------------------
-- § 2. Le treillis d'un département, villes découpées.
-- ---------------------------------------------------------------------------
-- Le bilan est une table TEMPORAIRE : `export_web.py --role histgis_carte`
-- n'a que SELECT et TEMPORARY. Rien ici n'écrit dans `histgis`.
CREATE OR REPLACE FUNCTION partition_coupe_un_dep(p_date date, p_dep text)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE AS $$
#variable_conflict use_column
BEGIN
    DROP TABLE IF EXISTS t99_part;
    CREATE TEMP TABLE t99_part ON COMMIT DROP AS
    SELECT * FROM partition_un_dep(p_date, p_dep);

    -- (a0) LES FRACTIONS QUE LE TREILLIS PERD — 3 octobre 2026, `diag_99.sql`.
    --      Moulins en 1900 : la ville est coupée entre deux CANTONS (24214#0323,
    --      #0324), mais entière dans une CIRCO, et c'est l'atome-mère 24214 qui
    --      porte l'appartenance de circo (U0381@1876, 1889-1919). `84` fait
    --      vivre les trois ; la mère arrive avec son polygone ANR (870 ha), les
    --      fractions avec le repli GEOFLA (852 ha), et `source_datee` donne
    --      TOUTES les faces à la mère. Les fractions ne gagnent rien et sortent
    --      du résultat : dans l'Allier au 1900-12-01, 4 fractions vivantes, 0
    --      rendue. Le canton de Moulins-Est n'a alors plus de ville du tout —
    --      un trou dans la carte des cantons, antérieur à `99`.
    --      Mère et fractions sont le même sol vu à deux niveaux. Une fraction
    --      vivante, absente de la sortie, dont la mère y est (et n'a PAS de
    --      canton à la date — sinon c'est le cas Graville, et le double compte
    --      serait réel), reçoit le polygone net de la mère. Elle ressort
    --      entière (motif `mere_vivante`), puis découpée au § (b) si sa ville a
    --      des lignes. La mère garde le sien pour la circo : les deux ne se
    --      recouvrent pas DANS un même niveau.
    --
    --      ET LES FRACTIONS QUI N'EN GARDENT QUE DES MIETTES — même jour, recette
    --      du 1900-12-01. Là où le repli GEOFLA déborde l'ANR de la mère, les
    --      fractions gagnent quelques faces et restent dans la sortie : Tourcoing
    --      2,24 ha au lieu de 1 521, Wattrelos 23 au lieu de 1 373, Le Havre 445
    --      au lieu de 2 012. Elles n'étaient pas « absentes », la première règle
    --      ne les voyait pas. Même cas, même remède : mère ∪ miettes.
    --
    --      LES MIETTES NE SE PRENNENT PAS AU VOISIN — 25 décembre 2026. Wattrelos
    --      1893-1918 est entière dans sa circo, coupée en deux cantons : ses
    --      fractions débordent (repli GEOFLA) sur Roubaix et Tourcoing, qui ne
    --      vivent, elles, que par leurs fractions. Ce sol manquait alors à la
    --      carte des circonscriptions (21 ha blancs en 1905), et `mere_anr`,
    --      plus bas, ne le rendait pas : il paraissait pris. On retire donc des
    --      miettes le polygone ANR des mères absentes de la sortie qui ont des
    --      fractions. Même cas : Villeurbanne et Lyon 1964-1967, Tourcoing et
    --      Roubaix 1893-1901, Saint-Maur et Maisons-Alfort 1968-1976.
    UPDATE t99_part t
       SET geom  = ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(
                       ST_Difference(t.geom, coalesce(
                           (SELECT ST_UnaryUnion(ST_Collect(gv.geom))
                              FROM atom_geom_anr gv
                             WHERE gv.periode @> p_date AND gv.geom && t.geom
                               AND gv.atom_id <> f.cassini
                               AND NOT EXISTS (SELECT 1 FROM t99_part o WHERE o.atom_id = gv.atom_id)
                               AND EXISTS (SELECT 1 FROM t99_part o
                                            WHERE o.atom_id LIKE gv.atom_id || '#%')),
                           ST_SetSRID('GEOMETRYCOLLECTION EMPTY'::geometry, 2154))),
                       mo.geom)), 3)),
           motif = 'mere_vivante'
      FROM atom f, t99_part mo
     WHERE f.atom_id = t.atom_id
       AND f.atom_id LIKE '%#%'
       AND mo.atom_id = f.cassini
       AND NOT EXISTS (SELECT 1 FROM membership mm
                        WHERE mm.atom_id = f.cassini AND mm.niveau = 'canton'
                          AND mm.periode @> p_date);

    INSERT INTO t99_part (atom_id, geom, source, motif, dedans)
    SELECT f.atom_id, mo.geom, mo.source, 'mere_vivante', true
    FROM  (SELECT DISTINCT m.atom_id
             FROM membership m
             JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
            WHERE m.periode @> p_date AND u.dep = p_dep) v
    JOIN   atom f ON f.atom_id = v.atom_id AND f.atom_id LIKE '%#%'
    JOIN   t99_part mo ON mo.atom_id = f.cassini
    WHERE  NOT EXISTS (SELECT 1 FROM t99_part t WHERE t.atom_id = f.atom_id)
      AND  NOT EXISTS (SELECT 1 FROM membership mm
                        WHERE mm.atom_id = f.cassini AND mm.niveau = 'canton'
                          AND mm.periode @> p_date);

    --      ET LA MÈRE TENUE PAR SES ARRONDISSEMENTS — 12 décembre 2026,
    --      Marseille 1999-2012 (`190`, `191`). Depuis 1999, le sol de Marseille
    --      est porté par les seize atomes d'arrondissement `A13201` … `A13216`
    --      (canton 1399) ; la mère 21387 n'est plus dans la sortie, et les
    --      fractions de circonscription `21387#86-*`, `#12-*` retombaient sur
    --      la commune entière, toutes superposées, sans découpe. Même remède
    --      que la mère vivante : la fraction reçoit l'union des polygones de
    --      ses arrondissements municipaux présents dans la sortie.
    INSERT INTO t99_part (atom_id, geom, source, motif, dedans)
    SELECT f.atom_id,
           ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(ar.geom)), 3)),
           'arrondissements', 'mere_vivante', true
    FROM  (SELECT DISTINCT m.atom_id
             FROM membership m
             JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
            WHERE m.periode @> p_date AND u.dep = p_dep) v
    JOIN   atom f ON f.atom_id = v.atom_id AND f.atom_id LIKE '%#%'
    JOIN  (VALUES ('13055', '13201', '13216'), ('69123', '69381', '69389'),
                  ('75056', '75101', '75120')) c(insee, de, a)
           ON c.insee = f.insee_geofla::text
    JOIN   atom ar_a ON ar_a.insee_geofla::text BETWEEN c.de AND c.a
                    AND ar_a.atom_id NOT LIKE '%#%'
    JOIN   t99_part ar ON ar.atom_id = ar_a.atom_id
    WHERE  NOT EXISTS (SELECT 1 FROM t99_part t WHERE t.atom_id = f.atom_id)
      AND  NOT EXISTS (SELECT 1 FROM t99_part mo WHERE mo.atom_id = f.cassini)
    GROUP  BY f.atom_id;

    --      ET LA MÈRE SANS RATTACHEMENT, MAIS DESSINÉE PAR ANR — 13 décembre
    --      2026, Arles avant 1870, signalé par Adrien (« un trou dans Arles de
    --      1815-1870 »). L'atome-mère 1256 ne vit qu'à partir de 1870 (circo
    --      L1301@1870) : avant, seules ses fractions #1303 et #1304 vivent, sur
    --      le repli GEOFLA de 2011 (759 km²). Or Arles a 1 030 km² chez ANR
    --      jusqu'en 1904 : Port-Saint-Louis n'en est pas encore détaché. Ce sol
    --      n'a aucun propriétaire — 59,4 km² blancs en 1815-1869, couverts dès
    --      1870 parce que la mère, vivante, apporte son polygone. Même remède,
    --      sans la mère : une fraction dont la mère est absente de la sortie et
    --      a un polygone ANR à la date reçoit ce polygone MOINS tout ce que la
    --      sortie donne à d'autres que ses sœurs, et moins les polygones ANR à
    --      la date des atomes hors du département (la sortie ne voit pas
    --      au-delà). Le sol ajouté n'était à personne : aucun recouvrement
    --      possible. La découpe (§ b) se fait ensuite sur le tout.
    WITH mere AS (
        SELECT DISTINCT a.cassini, ga.geom AS anr
        FROM   t99_part t
        JOIN   atom a ON a.atom_id = t.atom_id AND a.atom_id LIKE '%#%'
        JOIN   atom_geom_anr ga ON ga.atom_id = a.cassini AND ga.periode @> p_date
        WHERE  NOT EXISTS (SELECT 1 FROM t99_part mo WHERE mo.atom_id = a.cassini)
          AND  NOT ST_IsEmpty(ga.geom)
    ),
    libre AS (
        SELECT m.cassini,
               ST_CollectionExtract(ST_Difference(m.anr, coalesce(
                   (SELECT ST_UnaryUnion(ST_Collect(x.g)) FROM (
                        SELECT o.geom AS g FROM t99_part o
                         WHERE o.geom && m.anr
                           AND o.atom_id NOT LIKE m.cassini || '#%'
                        UNION ALL
                        SELECT ox.geom FROM atom_geom_anr ox
                         WHERE ox.periode @> p_date AND ox.geom && m.anr
                           AND ox.atom_id <> m.cassini
                           AND ox.atom_id NOT LIKE m.cassini || '#%'
                           AND NOT EXISTS (SELECT 1 FROM t99_part o2
                                            WHERE o2.atom_id = ox.atom_id)
                           AND NOT EXISTS (SELECT 1 FROM membership mx
                                            JOIN unit ux ON ux.unit_id = mx.unit_id
                                                        AND ux.niveau = mx.niveau
                                           WHERE mx.atom_id = ox.atom_id
                                             AND mx.periode @> p_date
                                             AND ux.dep = p_dep)) x),
                   -- SRID 2154 : sans lui, une mère que rien d'autre ne
                   -- recouvre faisait échouer ST_Difference (« mixed SRID
                   -- geometries (2154 != 0) ») ; la Loire est tombée dessus
                   -- au réexport du 18 décembre 2026.
                   ST_SetSRID('GEOMETRYCOLLECTION EMPTY'::geometry, 2154))), 3) AS l
        FROM   mere m
    )
    UPDATE t99_part t
       SET geom  = ST_Multi(ST_CollectionExtract(
                       ST_UnaryUnion(ST_Collect(t.geom, ST_SetSRID(l.l, 2154))), 3)),
           motif = 'mere_anr'
      FROM atom f, libre l
     WHERE f.atom_id = t.atom_id
       AND f.cassini = l.cassini
       AND t.atom_id LIKE l.cassini || '#%'
       AND NOT ST_IsEmpty(l.l)
       AND ST_Area(ST_Difference(l.l, t.geom)) > 1.0;

    -- (a) Les communes à découper : fractions sorties du treillis, et une
    --     ligne valable à la date. Le polygone net est réuni sur la commune ;
    --     d'ordinaire toutes ses fractions portent le même.
    DROP TABLE IF EXISTS t99_ville;
    CREATE TEMP TABLE t99_ville ON COMMIT DROP AS
    -- LA CLÉ PEUT ÊTRE UN QUARTIER — 3 octobre 2026, Paris : `coupe_cle()` (98)
    -- rend `PQnn` pour les fractions de quartier (101), la commune sinon.
    -- ET UNE CLÉ PEUT AVOIR DEUX NIVEAUX — 12 décembre 2026, Marseille 1958-1973 :
    -- six fractions cantonales et huit fractions de circonscription, chacune
    -- découpée par ses propres lignes (`coupe_ville.niveau`, 98). Une fraction
    -- va au niveau AUTRE que celui de la clé quand elle y a une appartenance à
    -- la date et que la clé y a des lignes ; toutes les autres restent au niveau
    -- de la clé, comme avant.
    WITH f AS (
        SELECT t.atom_id, t.geom, t.motif,
               coupe_cle(a.cassini, a.insee_geofla::text) AS insee,
               coalesce((SELECT min(c.niveau) FROM coupe_ville c
                          WHERE c.insee = coupe_cle(a.cassini, a.insee_geofla::text)
                            AND c.niveau <> coupe_niveau(coupe_cle(a.cassini, a.insee_geofla::text))
                            AND c.periode @> p_date
                            AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id
                                          AND m.niveau = c.niveau AND m.periode @> p_date)),
                        coupe_niveau(coupe_cle(a.cassini, a.insee_geofla::text))) AS niveau
        FROM   t99_part t
        JOIN   atom a ON a.atom_id = t.atom_id
        WHERE  a.fraction
          AND  a.atom_id LIKE '%#%'
    )
    SELECT f.insee, f.niveau,
           array_agg(f.atom_id ORDER BY f.atom_id)      AS fractions,
           bool_or(f.motif = 'mere_vivante')            AS par_la_mere,
           ST_UnaryUnion(ST_Collect(f.geom))            AS g
    FROM   f
    WHERE  EXISTS (SELECT 1 FROM coupe_ville c
                    WHERE c.insee = f.insee AND c.niveau = f.niveau
                      AND c.periode @> p_date)
    GROUP  BY f.insee, f.niveau;

    -- (b) La découpe, sur le polygone net.
    DROP TABLE IF EXISTS t99_morceau;
    CREATE TEMP TABLE t99_morceau ON COMMIT DROP AS
    SELECT v.insee, v.niveau, m.atom_id, m.geom
    FROM   t99_ville v
    CROSS  JOIN LATERAL carte_coupe_ville_sur(v.insee, p_date, v.g, v.niveau) m;

    -- (c) Tout ou rien, ville par ville.
    DROP TABLE IF EXISTS t99_ok;
    CREATE TEMP TABLE t99_ok ON COMMIT DROP AS
    WITH b AS (
        SELECT v.insee, v.niveau, v.fractions, v.par_la_mere,
               ST_Area(v.g) AS m2_commune,
               coalesce((SELECT sum(ST_Area(m.geom)) FROM t99_morceau m
                          WHERE m.insee = v.insee AND m.niveau = v.niveau), 0) AS m2_rendu,
               coalesce((SELECT array_agg(m.atom_id ORDER BY m.atom_id)
                           FROM t99_morceau m WHERE m.insee = v.insee AND m.niveau = v.niveau),
                        '{}'::text[])                                   AS servies
        FROM   t99_ville v
    )
    SELECT b.*,
           CASE WHEN cardinality(b.servies) = 0
                     THEN 'aucun morceau ancré à la date'
                WHEN b.servies <> b.fractions
                     THEN 'fractions et morceaux ne se répondent pas'
                WHEN abs(b.m2_rendu - b.m2_commune) > 1.0
                     THEN 'aire perdue ou en trop'
           END AS refus
    FROM   b;

    CREATE TEMP TABLE IF NOT EXISTS t99_bilan (
        p_date date, dep text, insee text, fractions int, morceaux int,
        ha_commune numeric, ha_rendu numeric, refus text,
        par_la_mere boolean, niveau text) ON COMMIT DROP;
    INSERT INTO t99_bilan
    SELECT p_date, p_dep, o.insee, cardinality(o.fractions), cardinality(o.servies),
           round((o.m2_commune / 1e4)::numeric, 2),
           round((o.m2_rendu / 1e4)::numeric, 2), o.refus, o.par_la_mere, o.niveau
    FROM   t99_ok o;

    -- (d) La sortie : celle de 84, morceau à la place du polygone entier pour
    --     les seules villes acceptées.
    RETURN QUERY
    SELECT t.atom_id,
           CASE WHEN m.atom_id IS NOT NULL
                THEN ST_Multi(ST_CollectionExtract(m.geom, 3))::geometry(MultiPolygon, 2154)
                ELSE t.geom END,
           t.source,
           CASE WHEN m.atom_id IS NOT NULL THEN 'coupe_ville' ELSE t.motif END,
           t.dedans
    FROM   t99_part t
    LEFT   JOIN (SELECT mo.atom_id, mo.geom
                   FROM t99_morceau mo
                   JOIN t99_ok o ON o.insee = mo.insee AND o.niveau = mo.niveau
                                AND o.refus IS NULL) m
           ON m.atom_id = t.atom_id;
END $$;

COMMENT ON FUNCTION partition_coupe_un_dep(date, text) IS
    'partition_un_dep (84), puis les villes à lignes découpées sur leur polygone net (98). Tout ou rien par ville. Passer par carte_partition_atome().';

-- ---------------------------------------------------------------------------
-- § 3. `carte_partition_atome` — même signature, même boucle que dans `84`,
--      mais par `partition_coupe_un_dep`. `export_web.py`, `carte_partition`
--      et `check_partition` passent tous par elle : un seul branchement.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION carte_partition_atome(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE AS $$
#variable_conflict use_column
DECLARE
    d      text;
    n_dep  int := 0;
    i      int := 0;
BEGIN
    IF p_dep IS NOT NULL THEN
        RETURN QUERY SELECT * FROM partition_coupe_un_dep(p_date, p_dep);
        RETURN;
    END IF;

    SELECT count(DISTINCT u.dep) INTO n_dep
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    WHERE  m.periode @> p_date;

    FOR d IN
        SELECT DISTINCT u.dep
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  m.periode @> p_date
        ORDER  BY 1
    LOOP
        i := i + 1;
        RAISE NOTICE 'carte_partition_atome %/% : département %', i, n_dep, d;
        RETURN QUERY SELECT * FROM partition_coupe_un_dep(p_date, d);
    END LOOP;
END $$;

COMMENT ON FUNCTION carte_partition_atome(date, text) IS
    'La trame communale nettoyée à une date, villes multicantonales découpées quand leurs lignes ferment (99). Ex : SELECT * FROM carte_partition_atome(''1870-12-01'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 4. `carte_partition` — identique à `84`, sauf `n_partagees`, qui ne compte
--      plus que les fractions restées entières. Une fraction découpée n'est
--      plus une superposition : la déclarer encore serait faux dans l'autre
--      sens.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION carte_partition(p_date date, p_niveau text DEFAULT 'canton',
                                           p_dep text DEFAULT NULL)
RETURNS TABLE (unit_id text, niveau text, dep text, nom text,
               n_atomes bigint, n_anr bigint, n_repris bigint, n_repli bigint,
               n_partagees bigint,
               geom geometry(MultiPolygon, 2154))
LANGUAGE sql VOLATILE AS $$
    WITH pris AS (
        SELECT m.unit_id, m.niveau, c.atom_id, c.geom, c.source, c.motif, a.fraction
        FROM   carte_partition_atome(p_date, p_dep) c
        JOIN   membership m ON m.atom_id = c.atom_id AND m.periode @> p_date
        JOIN   atom a ON a.atom_id = c.atom_id
        WHERE  m.niveau = p_niveau
    )
    SELECT u.unit_id, u.niveau, u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           count(*) FILTER (WHERE p.source = 'anr'),
           count(*) FILTER (WHERE p.source = 'reprise'),
           count(*) FILTER (WHERE p.source = 'repli'),
           count(*) FILTER (WHERE p.fraction AND p.motif IS DISTINCT FROM 'coupe_ville'),
           ST_Multi(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(p.geom)), 3))
    FROM   pris p
    JOIN   unit u ON u.unit_id = p.unit_id AND u.niveau = p.niveau
    LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION carte_partition(date, text, text) IS
    'La carte dissoute, sans trou ni superposition hors fractions restées entières (99). Ex : SELECT unit_id, nom, geom FROM carte_partition(''1885-06-01'', ''canton'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 5. La recette. Ville par ville, à une date : découpée ou laissée entière,
--      et pourquoi ; aire nette contre aire rendue ; recouvrement entre les
--      fractions de la ville tel que la carte le dessine. Attendu : 0,0 m²
--      pour une ville découpée, la commune entière × (n-1) pour une ville
--      laissée entière.
--
--      Ne boucle que sur les départements qui ont une ville à ligne valable à
--      la date : les autres ne changent pas, `check_partition` (84) suffit.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_coupe_partition(p_date date DEFAULT '1900-12-01',
                                                 p_dep text DEFAULT NULL)
RETURNS TABLE (dep text, insee text, commune text, fractions int, morceaux int,
               ha_commune numeric, ha_rendu numeric, recouvrement_m2 numeric,
               verdict text)
LANGUAGE plpgsql VOLATILE
SET search_path = histgis, public
AS $$
#variable_conflict use_column
DECLARE
    d text;
BEGIN
    -- `84` rejoué après `99` remet sa propre `carte_partition_atome` : la
    -- carte ne découpe plus rien, et rien d'autre ne le signalerait.
    IF position('partition_coupe_un_dep' IN
                pg_get_functiondef('histgis.carte_partition_atome(date, text)'::regprocedure)) = 0 THEN
        RAISE WARNING '84 a été rejoué après 99 : carte_partition_atome ne découpe plus '
                      'les villes. Rejouer sql/anr.sql § 99.';
    END IF;

    DROP TABLE IF EXISTS t99_bilan;
    CREATE TEMP TABLE t99_bilan (
        p_date date, dep text, insee text, fractions int, morceaux int,
        ha_commune numeric, ha_rendu numeric, refus text,
        par_la_mere boolean, niveau text) ON COMMIT DROP;
    DROP TABLE IF EXISTS t99_sortie;
    CREATE TEMP TABLE t99_sortie (
        insee text, atom_id text, geom geometry) ON COMMIT DROP;

    FOR d IN
        SELECT DISTINCT u.dep
        FROM   coupe_ville c
        JOIN   atom a ON coupe_cle(a.cassini, a.insee_geofla::text) = c.insee::text
                     AND a.atom_id LIKE '%#%'
        JOIN   membership m ON m.atom_id = a.atom_id AND m.periode @> p_date
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  c.periode @> p_date
          AND  (p_dep IS NULL OR u.dep = p_dep)
        ORDER  BY 1
    LOOP
        RAISE NOTICE 'check_coupe_partition : département %', d;
        INSERT INTO t99_sortie
        SELECT coupe_cle(a.cassini, a.insee_geofla::text), s.atom_id, s.geom
        FROM   partition_coupe_un_dep(p_date, d) s
        JOIN   atom a ON a.atom_id = s.atom_id
        WHERE  a.atom_id LIKE '%#%';
        -- PAS de filtre sur `t99_bilan` ici : la sous-requête lirait l'instantané
        -- du début de l'INSERT, d'avant que la fonction ne remplisse le bilan.
        -- Elle rendait un `t99_sortie` vide, donc un recouvrement de 0,0 pour
        -- toutes les villes — y compris celles laissées entières. Éprouvé sur
        -- base jouet le 3 octobre 2026 : 0,0 au lieu de 1 000 000 m².
    END LOOP;

    CREATE INDEX ON t99_sortie USING gist (geom);
    ANALYZE t99_sortie;

    RETURN QUERY
    SELECT b.dep, b.insee, coalesce(n.nom::text, b.insee),
           b.fractions, b.morceaux, b.ha_commune, b.ha_rendu,
           (SELECT round(coalesce(sum(ST_Area(ST_Intersection(x.geom, y.geom))), 0)::numeric, 1)
              FROM t99_sortie x
              JOIN t99_sortie y ON y.insee = x.insee AND x.atom_id < y.atom_id
                               AND x.geom && y.geom AND ST_Intersects(x.geom, y.geom)
             WHERE x.insee = b.insee
               -- deux niveaux (Marseille 1958-1973) : on ne compare que les
               -- fractions d'un même niveau, celui de la ligne du bilan
               AND (NOT EXISTS (SELECT 1 FROM coupe_ville c WHERE c.insee = b.insee
                                   AND c.niveau <> b.niveau)
                    OR (EXISTS (SELECT 1 FROM membership mx WHERE mx.atom_id = x.atom_id
                                  AND mx.niveau = b.niveau AND mx.periode @> p_date)
                        AND EXISTS (SELECT 1 FROM membership my WHERE my.atom_id = y.atom_id
                                  AND my.niveau = b.niveau AND my.periode @> p_date)))),
           coalesce('LAISSÉE ENTIÈRE : ' || b.refus, 'découpée')
           || CASE WHEN b.niveau <> coupe_niveau(b.insee) THEN ' [' || b.niveau || ']' ELSE '' END
           || CASE WHEN b.par_la_mere THEN ' (sol repris à la mère, vivante en circo)'
                   ELSE '' END
    FROM   t99_bilan b
    LEFT   JOIN noms_geofla n ON n.insee = b.insee
    ORDER  BY b.dep, b.insee;
END $$;

COMMENT ON FUNCTION check_coupe_partition(date, text) IS
    'Recette de 99 : villes découpées ou laissées entières dans la partition, à une date. Ex : SELECT * FROM check_coupe_partition(''1900-12-01'', ''03'');';

INSERT INTO p99_trace (quoi, cle) VALUES
    ('fonction', 'partition_coupe_un_dep(date, text)'),
    ('fonction', 'carte_partition_atome(date, text) — remplace celle de 84'),
    ('fonction', 'carte_partition(date, text, text) — remplace celle de 84'),
    ('fonction', 'check_coupe_partition(date, text)');

\echo ''
\echo '99 posé. Aucune donnée modifiée. Éprouver dans cet ordre —'
\echo ''
\echo '  -- l Allier : Montluçon et Moulins (1870), Vichy et Cusset (1990)'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_coupe_partition(''1900-12-01'', ''03'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_coupe_partition(''1990-12-01'', ''03'');"'
\echo ''
\echo '  -- toutes les villes, à trois dates (des minutes chacune : un treillis par département)'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_coupe_partition(''1880-12-01'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_coupe_partition(''1960-12-01'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_coupe_partition(''2000-12-01'');"'
\echo ''
\echo '  -- et 84 ne doit pas avoir bougé hors fractions : 0,000'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1900-12-01'', ''03'');"'
\echo ''
\echo 'Attendu : « découpée » et recouvrement 0,0 pour chaque ville conforme à la'
\echo 'recette de 98 ; ha_rendu = ha_commune. Une « LAISSÉE ENTIÈRE » dit pourquoi.'
-- fin du § 99
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 138 — ancien 138_fantomes_apres_fusion.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e138
-- ============================================================================
-- histgis — anr.sql § 138 : rattachements posés sur une
--           commune après sa fusion, ramenés sur la commune qu'ANR dessine
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=138 -f sql/anr.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=138 -f sql/anr.sql
--   psql -d histgis -1 -v defaire=1 -v etape=138 -f sql/anr.sql
--
-- Signalé par Adrien le 28 octobre 2026 : deux Moussy-Verneuil (02) en 1996.
-- ANR dit la fusion dans le `poly_id` : `1923_1_0000000009731658` (Moussy-sur-
-- Aisne, atome 24286) et `1923_0_0000000009731658` (Verneuil-Courtonne,
-- 39485) sont les morceaux d'avant 1923 du polygone IGN
-- `COMMUNE_0000000009731658`, Moussy-Verneuil, qu'ANR donne à 39485 dès 1923.
-- Or les jalons, qui lisent par code INSEE, avaient posé le canton de Craonne
-- de 1968 à 2013 sur 24286 : sans polygone ANR, l'export lui prêtait le
-- contour GEOFLA de la commune actuelle, par-dessus 39485 (que la règle
-- `muet_meme_commune` de `137` venait de rattacher aussi).
--
-- Ici : tout rattachement d'un atome APRÈS LA FIN DE SA VIE DANS ANR, quand un
-- successeur est désigné par ANR — un atome dont le polygone, au lendemain de
-- cette fin, couvre plus de la moitié du dernier polygone de l'atome ET porte
-- le même numéro IGN. La partie d'après la fin est retirée du fantôme
-- (ligne coupée ou retirée) et donnée au successeur là où il n'a rien à ce
-- niveau. Elle n'est PAS touchée quand le successeur a, sur cette partie, une
-- AUTRE unité au même niveau : commune associée restée dans un autre canton
-- (fusions-associations des années 1970). Ces lignes-là sont listées dans
-- `build/fantomes_divergents.csv`, à relire ; de même les atomes sans
-- successeur ANR, dans le même fichier.
--
-- Exception à l'exception, signalée par Adrien le 1er novembre 2026 : Aurent
-- (04, atome 1891), absorbée par Braux en 1932, était au canton d'Entrevaux
-- de 1954 à 2013, sans circonscription. Ce n'était pas une commune associée :
-- elle porte le code GEOFLA 04042 de Castellet-lès-Sausses (7097), à qui
-- Braux a cédé le hameau en 1961, et les jalons lisant par INSEE avaient posé
-- sur les deux atomes la ligne de Castellet. D'où le cas `jumeau` : une ligne
-- ouverte APRÈS la fin de vie, que porte aussi, sur toute sa durée, un atome
-- vivant de même code GEOFLA, est celle du jumeau. Elle est retirée, même
-- divergente, et rien n'est donné au successeur. Les lignes ouvertes avant la
-- fin (quartiers de Paris rognés par les bois en 1925) n'en sont pas.
--
-- Réversible : `p138_trace`. Rejouable. Après `137`, dont il corrige la règle
-- `muet_meme_commune` sans la défaire (le successeur garde ce qu'elle lui a
-- donné : c'était juste ; c'est le fantôme qui était de trop).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p138_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text,
    ancien_from date, ancien_to date,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM p138_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
UPDATE membership m SET valid_to = t.ancien_to
  FROM p138_trace t WHERE t.quoi = 'coupe' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p138_trace WHERE quoi = 'retire';
DELETE FROM p138_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- La vie de chaque atome dans ANR, et son successeur à la fin
DROP TABLE IF EXISTS t138_vie;
CREATE TEMP TABLE t138_vie AS
SELECT atom_id, max(upper(periode)) AS fin FROM atom_geom_anr
 WHERE atom_id NOT LIKE '%#%' GROUP BY 1 HAVING max(upper(periode)) < DATE '2020-01-01';

DROP TABLE IF EXISTS t138_succ;
CREATE TEMP TABLE t138_succ AS
SELECT DISTINCT ON (v.atom_id) v.atom_id, v.fin, y.atom_id AS succ,
       substring(cx.poly_id from '([0-9]{10,})$') = substring(cy.poly_id from '([0-9]{10,})$') AS meme_ign
FROM   t138_vie v
JOIN   atom_geom_anr x ON x.atom_id = v.atom_id AND upper(x.periode) = v.fin
JOIN   anr_commune cx ON cx.poly_id = x.poly_id
JOIN   atom_geom_anr y ON y.periode @> v.fin AND y.atom_id <> v.atom_id AND y.atom_id NOT LIKE '%#%'
                      AND y.geom && x.geom
JOIN   anr_commune cy ON cy.poly_id = y.poly_id
WHERE  ST_Area(ST_Intersection(y.geom, x.geom)) > 0.5 * ST_Area(x.geom)
ORDER  BY v.atom_id, ST_Area(ST_Intersection(y.geom, x.geom)) DESC;

-- Les lignes qui débordent la fin de vie
DROP TABLE IF EXISTS t138_ligne;
CREATE TEMP TABLE t138_ligne AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, v.fin,
       daterange(greatest(m.valid_from, v.fin), m.valid_to) AS apres,
       s.succ, coalesce(s.meme_ign, false) AS meme_ign,
       EXISTS (SELECT 1 FROM membership o
                WHERE o.atom_id = s.succ AND o.niveau = m.niveau AND o.unit_id <> m.unit_id
                  AND o.periode && daterange(greatest(m.valid_from, v.fin), m.valid_to)) AS divergent,
       m.valid_from >= v.fin AND EXISTS (
           SELECT 1 FROM atom j JOIN membership o ON o.atom_id = j.atom_id
            WHERE j.insee_geofla = a.insee_geofla AND j.atom_id <> m.atom_id
              AND o.niveau = m.niveau AND o.unit_id = m.unit_id
              AND o.periode @> daterange(m.valid_from, m.valid_to)
              AND EXISTS (SELECT 1 FROM atom_geom_anr g
                           WHERE g.atom_id = j.atom_id AND g.periode @> m.valid_from)) AS jumeau
FROM   membership m
JOIN   t138_vie v ON v.atom_id = m.atom_id
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t138_succ s ON s.atom_id = m.atom_id
WHERE  m.valid_to > v.fin;

DROP TABLE IF EXISTS t138_agir;
CREATE TEMP TABLE t138_agir AS
SELECT * FROM t138_ligne WHERE (meme_ign AND NOT divergent) OR jumeau;

\echo ''
\echo '-- lignes au-delà de la fin de vie ANR'
SELECT CASE WHEN jumeau THEN 'jumeau'
            WHEN succ IS NULL THEN 'sans_successeur'
            WHEN NOT meme_ign THEN 'successeur_autre_ign'
            WHEN divergent THEN 'divergent'
            ELSE 'ramene' END AS cas,
       niveau, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       round(sum((upper(apres) - lower(apres)) / 365.25)) AS atome_annees
FROM   t138_ligne GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '-- témoin : Aurent (1891), jumeau GEOFLA de Castellet-lès-Sausses (7097)'
SELECT atom_id, niveau, unit_id, valid_from, valid_to, fin FROM t138_agir
 WHERE atom_id = '1891' ORDER BY niveau, valid_from;

\echo ''
\echo '-- témoin : Moussy-sur-Aisne (24286) → Moussy-Verneuil (39485)'
SELECT atom_id, succ, niveau, unit_id, valid_from, valid_to, fin FROM t138_agir
 WHERE atom_id = '24286' ORDER BY niveau, valid_from;

\copy (SELECT (SELECT trim(u.dep::text) FROM unit u WHERE u.unit_id = l.unit_id) AS departement, (SELECT c.namecom FROM atom_geom_anr g JOIN anr_commune c USING (poly_id) WHERE g.atom_id = l.atom_id ORDER BY upper(g.periode) DESC LIMIT 1) AS commune, l.atom_id AS atome, l.fin AS fin_anr, (SELECT c.namecom FROM atom_geom_anr g JOIN anr_commune c USING (poly_id) WHERE g.atom_id = l.succ AND g.periode @> l.fin) AS successeur, l.succ AS atome_successeur, l.niveau, l.unit_id || ' ' || coalesce((SELECT u.nom FROM unit u WHERE u.unit_id = l.unit_id), '') AS unite_fantome, (SELECT string_agg(DISTINCT o.unit_id || ' ' || coalesce(u.nom, ''), ' ; ') FROM membership o JOIN unit u USING (unit_id) WHERE o.atom_id = l.succ AND o.niveau = l.niveau AND o.periode && l.apres) AS unite_successeur, lower(l.apres) AS du, upper(l.apres) AS au, CASE WHEN l.succ IS NULL THEN 'sans_successeur' WHEN NOT l.meme_ign THEN 'successeur_autre_ign' ELSE 'divergent' END AS cas, '' AS decision, '' AS note FROM t138_ligne l WHERE NOT (l.meme_ign AND NOT l.divergent) AND NOT l.jumeau ORDER BY 1, 2, 7, 10) TO 'build/fantomes_divergents.csv' WITH (FORMAT csv, HEADER true)

\if :{?appliquer}
-- Coupe ou retrait côté fantôme
INSERT INTO p138_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to
  FROM t138_agir WHERE valid_from >= fin;
INSERT INTO p138_trace (quoi, cle, atom_id, unit_id, niveau, ancien_to)
SELECT 'coupe', membership_id::text, atom_id, unit_id, niveau, valid_to
  FROM t138_agir WHERE valid_from < fin;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t138_agir WHERE valid_from >= fin);
UPDATE membership m SET valid_to = a.fin
  FROM t138_agir a WHERE a.membership_id = m.membership_id AND a.valid_from < a.fin;

-- Le successeur reçoit ce qui lui manque à ce niveau
-- Deux fantômes peuvent avoir le même successeur (Thionville : Garche,
-- Koeking, Oeutrange) : à recouvrement, le premier par date de début l'emporte.
-- Une période que portent les FRACTIONS du successeur ne lui manque pas —
-- signalé par Adrien le 1er novembre 2026 : deux frontières à Gap en 1977.
-- Romette, absorbée en 1974, rendait l'atome entier 15035 à Gap-Campagne de
-- 1974 à 1982, par-dessus les quatre fractions de 1973 (`115`) ; `99` prend
-- alors la mère pour le cas Graville et la ville se dessine deux fois. Même
-- défaut dans onze autres villes (24 lignes, cantons et circos). Ces 24 lignes,
-- toutes entièrement couvertes par les fractions, ont été retirées le même jour
-- de `membership` et de `p138_trace`, sans rejouer le script : un rejeu
-- complet retirerait aussi, par la règle `jumeau`, la circo 1928-1940 de PQ61
-- (Auteuil, fin ANR 1925-04-03, même circo que PQ62), question restée ouverte.
WITH manque AS (
    SELECT a.succ, a.unit_id, a.niveau, a.membership_id,
           unnest(datemultirange(a.apres)
                  - coalesce((SELECT range_agg(o.periode) FROM membership o
                               WHERE (o.atom_id = a.succ OR o.atom_id IN
                                      (SELECT f.atom_id FROM atom f
                                        WHERE f.cassini = a.succ AND f.atom_id LIKE '%#%'))
                                 AND o.niveau = a.niveau),
                             '{}'::datemultirange)) AS p
      FROM t138_agir a WHERE a.meme_ign AND NOT a.divergent),
num AS (SELECT *, row_number() OVER (PARTITION BY succ, niveau ORDER BY lower(p), membership_id) AS rang
          FROM manque WHERE NOT isempty(p)),
seul AS (
    SELECT n.succ, n.unit_id, n.niveau,
           unnest(datemultirange(n.p)
                  - coalesce((SELECT range_agg(q.p) FROM num q
                               WHERE q.succ = n.succ AND q.niveau = n.niveau AND q.rang < n.rang),
                             '{}'::datemultirange)) AS p
      FROM num n),
ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT succ, unit_id, niveau, lower(p), upper(p) FROM seul WHERE NOT isempty(p)
    RETURNING membership_id)
INSERT INTO p138_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p138_trace GROUP BY 1 ORDER BY 1;
\else
\echo ''
\echo '== À BLANC : rien n''est écrit. Pour poser : -1 -v appliquer=1'
\endif

\echo ''
\echo '-- témoin après : Moussy-Verneuil après 1960'
SELECT atom_id, niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id IN ('24286', '39485') AND valid_to > '1960-01-01' ORDER BY 1, 2, 4;
\endif
-- fin du § 138
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 169 — ancien 169_successeurs_avant_naissance.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e169
-- ============================================================================
-- histgis — anr.sql § 169 : la commune qui a absorbé des
--           communes sans atome les représente avant sa « naissance » ANR
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=169 -f sql/anr.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=169 -f sql/anr.sql
--   psql -d histgis -1 -v defaire=1 -v etape=169 -f sql/anr.sql
--
-- Signalé par Adrien le 6 décembre 2026 (Onet-le-Château, Salles-Curan, 12).
--
-- `107` pose chaque atome de max(début, naissance) à 1870, la naissance étant
-- le premier polygone ANR de son `id_com`. Quand ANR change d'`id_com` à une
-- réunion — Druelle naît en 1837 de la réunion d'Ampiac, d'Is-Bonnecombe et de
-- leurs voisines —, la « naissance » est une réunion, et les communes réunies
-- n'ont pas d'atome chez nous (la trame est celle de 1870). Leur sol n'était
-- réclamé par personne avant la réunion : le comblement de `84` le donnait au
-- voisin de plus long bord (Druelle à Onet-le-Château, 35,6 km²), et depuis la
-- succession de `84` (§ d bis, même jour) il n'a de successeur que si celui-ci
-- est vivant.
--
-- La règle : un atome de la liste ci-dessous reçoit, de 1815 à sa naissance,
-- son canton de naissance, et les circonscriptions d'un autre atome de ce
-- canton qui couvre la période d'un tenant (le plus petit atom_id). C'est
-- l'hypothèse de `107` (le canton de 1870, ici celui de la naissance) appliquée
-- au territoire des communes qu'il a absorbées, et que la carte dessine sous
-- son nom (succession).
--
-- LA LISTE est celle que mesure `sql/diag/diag_succession.sql` (classe
-- `successeur_pas_ne`, plus de 1 km², 1815 et 1850, toute la France le
-- 6 décembre 2026), moins les cas connus et voulus : Savoie, Haute-Savoie et
-- comté de Nice avant 1860, Montbéliard avant 1820, est lyonnais avant 1852
-- (isérois), Flipou (signalé à ANR). Chaque ligne a été regardée dans ANR
-- (`id_com` et `Poly_ID` des polygones d'avant la naissance). Les fractions
-- dont le successeur est la commune entière (Arles, Avignon…) en sont aussi
-- exclues : le comblement les rend déjà à leur commune.
--
-- NE SONT PAS DES RÉUNIONS, et restent hors de la liste : La Couvertoirade
-- (1834), Castelnau-Pégayrols (1834), Saint-Salvadou (1842). La variante ANR
-- écartée de leur mère (Sauclières 0A, Montjaux 0B, Vabre-Tizac 0A) les
-- contient : ce sont des filles, leur sol reste à la mère avant leur création
-- (règle du 16 novembre), ce que `84` fait désormais par `170`.
--
-- Réversible : `p169_trace`. Rejouable. Après `168`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p169_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p169_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p169_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p169_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t169_liste;
CREATE TEMP TABLE t169_liste (atom_id text PRIMARY KEY, nom text, absorbees text);
INSERT INTO t169_liste VALUES
('679',   'Druelle',    'Ampiac, Is-Bonnecombe et leurs voisines, réunies en 1837 (aucune n''a d''atome)'),
('10001', 'Combrimont', 'Bonnipaire, qui prend le nom de Combrimont en 1848')
;

-- la naissance : premier rattachement cantonal ; le canton de naissance
DROP TABLE IF EXISTS t169_ne;
CREATE TEMP TABLE t169_ne AS
SELECT l.atom_id, l.nom, m.valid_from AS ne_le, m.unit_id AS canton
FROM   t169_liste l
JOIN   LATERAL (SELECT * FROM membership m
                WHERE m.atom_id = l.atom_id AND m.niveau = 'canton'
                ORDER BY m.valid_from LIMIT 1) m ON true;

-- le témoin : un autre atome du canton, rattaché d'un tenant de 1815 à la
-- naissance, au canton comme à la circonscription
DROP TABLE IF EXISTS t169_temoin;
CREATE TEMP TABLE t169_temoin AS
SELECT n.*, (SELECT k.atom_id FROM membership k
             WHERE  k.niveau = 'canton' AND k.unit_id = n.canton
               AND  k.periode @> daterange('1815-01-01', n.ne_le) AND k.atom_id <> n.atom_id
               AND  (SELECT range_agg(c.periode) * datemultirange(daterange('1815-01-01', n.ne_le))
                     FROM membership c WHERE c.atom_id = k.atom_id AND c.niveau = 'circo')
                    = datemultirange(daterange('1815-01-01', n.ne_le))
             ORDER  BY k.atom_id LIMIT 1) AS temoin
FROM   t169_ne n;

DROP TABLE IF EXISTS t169_voulu;
CREATE TEMP TABLE t169_voulu AS
SELECT t.atom_id, t.canton AS unit_id, 'canton'::text AS niveau,
       DATE '1815-01-01' AS du, t.ne_le AS au,
       t.nom || ', canton de naissance avant ' || extract(year FROM t.ne_le) AS motif
FROM   t169_temoin t
UNION ALL
SELECT t.atom_id, c.unit_id, 'circo', greatest(c.valid_from, DATE '1815-01-01'),
       least(c.valid_to, t.ne_le),
       t.nom || ', circonscription comme ' || t.temoin
FROM   t169_temoin t
JOIN   membership c ON c.atom_id = t.temoin AND c.niveau = 'circo'
                   AND c.periode && daterange('1815-01-01', t.ne_le);

DROP TABLE IF EXISTS t169_pose;
CREATE TEMP TABLE t169_pose AS
SELECT v.atom_id, v.unit_id, v.niveau, v.motif, r AS periode
FROM   t169_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = v.niveau),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM t169_temoin WHERE temoin IS NULL;
    IF n > 0 THEN RAISE EXCEPTION 'SANS TÉMOIN DANS SON CANTON : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(atom_id) INTO n, ex FROM t169_liste l
     WHERE NOT EXISTS (SELECT 1 FROM t169_ne n WHERE n.atom_id = l.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'SANS CANTON : % (p. ex. %)', n, ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p169_trace) THEN
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t169_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t169_pose p WHERE p.atom_id = v.atom_id AND p.unit_id = v.unit_id
                            AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au, motif
FROM   t169_pose WHERE NOT isempty(periode) ORDER BY 1, 2, 4;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t169_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p169_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p169_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : canton et circonscription en 1816 (attendu : lignes pleines)'
SELECT l.atom_id, l.nom,
       (SELECT unit_id FROM membership WHERE atom_id = l.atom_id AND niveau = 'canton' AND periode @> DATE '1816-01-01') AS canton,
       (SELECT unit_id FROM membership WHERE atom_id = l.atom_id AND niveau = 'circo'  AND periode @> DATE '1816-01-01') AS circo
FROM   t169_liste l ORDER BY 1;

\endif
-- fin du § 169
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 170 — ancien 170_anr_variantes_ecartees.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e170
-- ============================================================================
-- histgis — anr.sql § 170 : les polygones des variantes ANR
--           que `82` a écartées, comme témoins de qui tenait le sol
--
--   cd ~/Téléchargements/projet_carte
--   L=$(psql -d histgis -Atc "SELECT string_agg(quote_literal(poly_id), ',')
--         FROM histgis.anr_variante WHERE verdict LIKE 'ecarte%'")
--   ogr2ogr -f PostgreSQL PG:"dbname=histgis" \
--       sources/ANR_COMMUNES_22042026/COMMUNES_22042026.gpkg geometries_only_processed \
--       -nln histgis.anr_variante_brut -nlt MULTIPOLYGON \
--       -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite \
--       -where "Poly_ID IN ($L)"                       -- moins d'une seconde
--   psql -d histgis -1 -v etape=170 -f sql/anr.sql
--
-- POURQUOI. Quand ANR donne deux polygones pour une même commune et une même
-- période (`Poly_ID` en `0A` / `0B`), `82` en retient un (`anr_variante`).
-- Le plus grand est écarté quand d'autres communes en revendiquent une part :
-- c'est la mère AVANT qu'une fille n'en soit détachée. Montjaux 0B (108 km²
-- jusqu'en 1834) contient Castelnau-Pégayrols, créée en 1834 ; Sauclières 0A
-- contient La Couvertoirade (1834) ; Vabre-Tizac 0A, Saint-Salvadou (1842).
-- Avec la variante retenue, ce sol n'est à personne avant la création, et la
-- carte le donnait au voisin de plus long bord.
--
-- `84` (§ d bis, 6 décembre 2026) lit cette table : une face que personne ne
-- réclame va d'abord à l'atome vivant dont une variante écartée VALIDE À LA
-- DATE la couvre — témoin contemporain —, puis au successeur. La table n'est
-- jamais lue ailleurs : elle ne change ni `atom_geom_anr` ni le choix de `82`.
--
-- Rejouable (vide et remplit). La table est créée vide par `84` si besoin.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS anr_variante_geom (
    poly_id  text PRIMARY KEY,
    atom_id  text NOT NULL,
    periode  daterange NOT NULL,
    verdict  text,
    geom     geometry(MultiPolygon, 2154) NOT NULL
);
CREATE INDEX IF NOT EXISTS anr_variante_geom_geom_idx ON anr_variante_geom USING gist (geom);

TRUNCATE anr_variante_geom;
INSERT INTO anr_variante_geom (poly_id, atom_id, periode, verdict, geom)
SELECT DISTINCT ON (v.poly_id)
       v.poly_id, v.id_com::text,
       daterange(make_date(v.an_debut, 1, 1), make_date(v.an_fin, 1, 1)),
       v.verdict, ST_Multi(ST_MakeValid(b.geom))
FROM   anr_variante v
JOIN   anr_variante_brut b ON b.poly_id = v.poly_id AND b.id_com = v.id_com::text
JOIN   atom a ON a.atom_id = v.id_com::text
WHERE  v.verdict LIKE 'ecarte%'
ORDER  BY v.poly_id;

ANALYZE anr_variante_geom;

-- L'export lit sous `histgis_carte` (lecture seule) ; `rejouer_apres_rebuild.sh`
-- donne ce droit sur tout le schéma à la fin, mais un `170` joué seul doit le
-- donner lui-même — sans lui, `export_web.py` échoue sur « permission denied ».
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'histgis_carte') THEN
        GRANT SELECT ON anr_variante_geom TO histgis_carte;
    END IF;
END $$;

\echo '=== Variantes écartées chargées (attendu : autant que de lignes « ecarte » dont l''id_com est un atome)'
SELECT (SELECT count(*) FROM anr_variante v JOIN atom a ON a.atom_id = v.id_com::text
         WHERE v.verdict LIKE 'ecarte%') AS attendu,
       (SELECT count(*) FROM anr_variante_geom) AS charge;
SELECT verdict, count(*), round((sum(ST_Area(geom)) / 1e6)::numeric, 1) AS km2
FROM   anr_variante_geom GROUP BY 1 ORDER BY 1;
-- fin du § 170
\endif

-- ═══════════════════════════════════════════════════════════
-- § 265 — Beauvais avant 1943 : le contour de l'ancienne commune
-- ═══════════════════════════════════════════════════════════
\if :_e265
-- ============================================================================
-- histgis — anr.sql § 265 (24 décembre 2026)
--
--   psql -d histgis -v etape=265 -f sql/anr.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=265 -f sql/anr.sql
--   psql -d histgis -1 -v defaire=1 -v etape=265 -f sql/anr.sql
--
-- Signalé par Adrien (24 décembre 2026) : superposition à Beauvais vers 1830.
--
-- LE DÉFAUT. Faute de contour avant 1943, les deux fractions de Beauvais
-- étaient dessinées sur le repli GEOFLA : la commune d'aujourd'hui, simplifiée,
-- par-dessus ses voisines. `82` (R4) avait écarté les deux variantes ANR
-- 1943_0A et 1943_0B, revendiquées à 100 % par Notre-Dame-du-Thil.
--
-- LA LECTURE. C'est le polygone de Notre-Dame-du-Thil (1 717 ha) qui est trop
-- grand : il contient la ville. 0A (811 ha) et 0B (774 ha) sont disjointes et
-- leur réunion est la part de ce polygone située dans la commune de 1943. 0B
-- contient la cathédrale, la mairie et la gare : c'est Beauvais. 0A contient
-- l'église de Notre-Dame-du-Thil. Beauvais (0B), Notre-Dame-du-Thil (0A),
-- Marissel, Saint-Just-des-Marais et Voisinlieu couvrent exactement la
-- commune de 1943.
--
-- CE QUI EST POSÉ, de 1790 à 1943 :
--   * 0B à l'atome 3332 et à ses deux fractions. Les trois portent le MÊME
--     polygone : `84` les réunit en un propriétaire, `99` le découpe ;
--   * Notre-Dame-du-Thil (12335) moins 0B : 943 ha.
-- L'ancre du Sud-Ouest à l'est de la ligne (20 ha) est dans le CSV de `98`.
--
-- Réversible : `p265_trace`. Rejouable. Après `82` et `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p265_trace (
    quoi text NOT NULL, atom_id text NOT NULL,
    geom_avant geometry(MultiPolygon, 2154), source_avant text,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, atom_id)
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM atom_geom_anr g USING p265_trace t
 WHERE t.quoi = 'pose' AND g.atom_id = t.atom_id
   AND g.periode = daterange('1790-01-01', '1943-01-01') AND g.source = 'anr+beauvais_265';
UPDATE atom_geom_anr g SET geom = t.geom_avant, source = t.source_avant
  FROM p265_trace t
 WHERE t.quoi = 'reduit' AND g.atom_id = t.atom_id AND g.source = 'anr+beauvais_265';
TRUNCATE p265_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p265_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t265;
CREATE TEMP TABLE t265 AS
SELECT ST_Multi(geom)::geometry(MultiPolygon, 2154) AS geom, poly_id
  FROM anr_commune WHERE poly_id = '1943_0B_0000000009731751';

DO $$
BEGIN
    IF (SELECT count(*) FROM t265) <> 1 THEN
        RAISE EXCEPTION '265 : la variante 1943_0B de Beauvais est attendue une fois dans anr_commune';
    END IF;
    IF NOT (SELECT ST_Contains(geom, ST_Transform(ST_SetSRID(ST_Point(2.0815, 49.4326), 4326), 2154)) FROM t265) THEN
        RAISE EXCEPTION '265 : la variante 0B ne contient pas la cathédrale de Beauvais';
    END IF;
    IF (SELECT count(*) FROM atom WHERE atom_id IN ('3332', '3332#6003', '3332#6004')) <> 3
       OR (SELECT count(*) FROM atom_geom_anr
            WHERE atom_id = '12335' AND periode = daterange('1790-01-01', '1943-01-01')) <> 1 THEN
        RAISE EXCEPTION '265 : atomes de Beauvais ou polygone de Notre-Dame-du-Thil absents';
    END IF;
END $$;

\if :{?appliquer}
INSERT INTO p265_trace (quoi, atom_id, geom_avant, source_avant)
SELECT 'reduit', atom_id, geom, source FROM atom_geom_anr
 WHERE atom_id = '12335' AND periode = daterange('1790-01-01', '1943-01-01');
UPDATE atom_geom_anr g
   SET geom = ST_Multi(ST_CollectionExtract(ST_Difference(g.geom, b.geom), 3)),
       source = 'anr+beauvais_265'
  FROM t265 b
 WHERE g.atom_id = '12335' AND g.periode = daterange('1790-01-01', '1943-01-01');

WITH ins AS (
    INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
    SELECT a.atom_id, daterange('1790-01-01', '1943-01-01'), b.geom, b.poly_id, false, 'anr+beauvais_265'
      FROM t265 b CROSS JOIN (VALUES ('3332'), ('3332#6003'), ('3332#6004')) a(atom_id)
    RETURNING atom_id)
INSERT INTO p265_trace (quoi, atom_id) SELECT 'pose', atom_id FROM ins;

DO $$
DECLARE trou numeric; dble numeric;
BEGIN
    SELECT ST_Area(ST_Difference(v.geom, u.geom)) INTO trou
      FROM atom_geom_anr v,
           (SELECT ST_Union(geom) AS geom FROM atom_geom_anr
             WHERE atom_id IN ('3332', '12335', '21243', '32740', '40965') AND periode @> DATE '1935-01-01') u
     WHERE v.atom_id = '3332' AND v.periode @> DATE '1950-01-01';
    SELECT coalesce(sum(ST_Area(ST_Intersection(a.geom, x.geom))), 0) INTO dble
      FROM atom_geom_anr a JOIN atom_geom_anr x
        ON x.atom_id NOT LIKE '3332%' AND x.atom_id <> a.atom_id AND x.periode && a.periode AND x.geom && a.geom
     WHERE a.atom_id = '3332' AND a.periode @> DATE '1935-01-01';
    IF trou IS NULL OR trou > 100 OR dble > 100 THEN
        RAISE EXCEPTION '265 : raccord inexact (% m² de trou, % m² en double)', trou, dble;
    END IF;
END $$;
\endif

\echo '=== Recette : hectares en 1835 (774,1 pour les trois 3332, 943,0 pour 12335 une fois posé)'
SELECT atom_id, round((ST_Area(geom) / 1e4)::numeric, 1) AS ha, source
  FROM atom_geom_anr
 WHERE atom_id IN ('3332', '3332#6003', '3332#6004', '12335') AND periode @> DATE '1835-12-01' ORDER BY 1;

\endif
-- fin du § 265
\endif
