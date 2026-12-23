-- ============================================================================
-- histgis — paris.sql : Paris : circonscriptions 1815-1986, géométrie IRIS, fractions de quartier, cantons 1870-1998, bois
--
-- 11 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=52 -f sql/paris.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 52   Paris entre enfin dans la couche de 1986
--          (ancien 52_paris_circo_1986.sql)
--   § 53   mettre TOUT Paris sur la même trame
--          (ancien 53_paris_geom_iris.sql)
--   § 54   la base remonte à 1815, pour Paris
--          (ancien 54_paris_circo_1815.sql)
--   § 55   combler les deux trous parisiens qui restent
--          (ancien 55_paris_circo_serie.sql)
--   § 56   Paris au quartier de 1876 à 1941
--          (ancien 56_paris_circo_1876.sql)
--   § 57   1848-1852 : le département EST la circonscription
--          (ancien 57_paris_circo_1848.sql)
--   § 101  les quartiers de Paris coupés
--          (ancien 101_paris_fractions_quartier.sql)
--   § 103  les cantons de Paris portés par
--          (ancien 103_paris_cantons_1941_1998.sql)
--   § 118  les bois de Boulogne et de
--          (ancien 118_paris_bois_1925_1929.sql)
--   § 119  les cantons de Paris portés par
--          (ancien 119_paris_cantons_1870_1940.sql)
--   § 162  les six quartiers de Paris sans
--          (ancien 162_paris_quartiers_1958.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'paris.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (52, 53, 54, 55, 56, 57, 101, 103, 118, 119, 162).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '52' AS _e52,
       :'etape' = '53' AS _e53,
       :'etape' = '54' AS _e54,
       :'etape' = '55' AS _e55,
       :'etape' = '56' AS _e56,
       :'etape' = '57' AS _e57,
       :'etape' = '101' AS _e101,
       :'etape' = '103' AS _e103,
       :'etape' = '118' AS _e118,
       :'etape' = '119' AS _e119,
       :'etape' = '162' AS _e162,
       :'etape' IN ('52', '53', '54', '55', '56', '57', '101', '103', '118', '119', '162') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans paris.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 52 — ancien 52_paris_circo_1986.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e52
-- ============================================================================
-- paris.sql § 52 — Paris entre enfin dans la couche de 1986
--
--   python3 circo/paris_quartiers.py     # reconstruit paris_quartier
--   python3 circo/paris_circo.py         # reconstruit paris_circo
--   psql -d histgis -v etape=52 -f sql/paris.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=52 -f sql/paris.sql
--
-- Le trou
-- -------
-- `circo_1986_2012.sql § 28` le déclare en toutes lettres dans ses recettes : « Paris
-- absent du découpage de 1986 (21 circonscriptions) ». La raison n'est pas un
-- oubli mais une impossibilité : le tableau du ministère ne descend pas sous la
-- commune, et à Paris les circonscriptions **coupent les arrondissements**.
-- Aucune trame communale ne peut les porter.
--
-- Ce qui lève le blocage
-- ----------------------
-- Deux pièces, construites en amont et longtemps restées sans emploi :
--
--   `circo/note_paris.md` + `paris_decoupage.csv` — la composition PAR QUARTIER
--   de dix-neuf divisions électorales de 1815 à 1986, transcrite de l'atlas
--   Gaudillère. Douze divisions postérieures à 1860 citent exactement 80
--   quartiers, sans un oubli ni un inventé.
--
--   `circo/paris_quartiers.py` — la géométrie des 80 quartiers, reconstruite
--   par union d'IRIS (CONTOURS-IRIS, Licence Ouverte 2.0). 105,43 km² contre
--   104,90 pour GEOFLA : l'écart est celui des bois.
--
-- **Ces deux tables vivaient hors de la chaîne** et `rebuild.sh` les emportait
-- à chaque reconstruction — la leçon de `communes.sql § 19`, répétée. Elles
-- sont désormais appelées par `rejouer_apres_rebuild.sh`.
--
-- Les 80 quartiers deviennent des atomes
-- --------------------------------------
-- Un atome est « la plus petite unité au rattachement stable ». À Paris, c'est
-- le quartier, pas l'arrondissement. On crée donc 80 atomes `PQ01`…`PQ80`,
-- marqués `fraction`, portant chacun SA géométrie — et non celle de sa mère,
-- contrairement aux fractions de Marseille et de Lyon. Le recouvrement de
-- 12 822 km² ne s'aggrave donc pas d'un mètre carré ici.
--
-- Ce que ce fichier ne fait PAS, et pourquoi
-- ------------------------------------------
-- Il ne touche pas aux vingt atomes d'arrondissement, ni à leurs rattachements
-- de 1870-1940. Les poser au quartier serait plus juste — TRF-GIS attribue
-- aujourd'hui la circonscription à l'arrondissement entier, ce qui est faux dès
-- qu'elle le coupe — mais ce serait REMPLACER de la donnée existante, et cela
-- demande son propre contrôle. Ici on ne fait que combler.
--
-- Conséquence à connaître : entre 1986 et 2012, Paris est porté à la fois par
-- les atomes d'arrondissement (niveau canton) et par les atomes de quartier
-- (niveau circo). **105 km² comptés deux fois**, le temps que l'étape suivante
-- déplace les rattachements anciens. C'est déclaré, pas dissimulé.
--
-- Les huit quartiers coupés
-- -------------------------
-- Pour 1986, la transcription cite 88 lignes pour 80 quartiers : **huit
-- quartiers relèvent de deux circonscriptions**. Un atome ne peut pas
-- appartenir à deux unités du même niveau à la même date — la contrainte
-- `membership_non_chevauchant` le refuse, et elle a raison.
--
-- On suit donc le précédent de `circo_1986_2012.sql § 27` : poser ce qui est entier,
-- **nommer** ce qui est coupé. La recette 4 les liste. L'atlas donne les rues
-- de partage ; les découper est le chantier suivant, et il demande une trame
-- infra-quartier que nous n'avons pas.
--
-- Réversible : `paris_circo_trace`, section 6.
-- Prérequis : `28` joué ; `paris_quartier` et `paris_circo` reconstruites.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Mêmes bornes que `28`, pour que Paris et la province basculent ensemble.
\set debut '1986-11-24'
\set fin   '2012-06-10'

DO $$
BEGIN
    IF to_regclass('histgis.paris_quartier') IS NULL
       OR to_regclass('histgis.paris_circo') IS NULL THEN
        RAISE EXCEPTION E'paris_quartier ou paris_circo absente.\n'
            'Les reconstruire :\n'
            '  python3 circo/paris_quartiers.py\n'
            '  python3 circo/paris_circo.py\n'
            'Ces tables vivent dans le schéma histgis : rebuild.sh les efface.';
    END IF;
    IF to_regclass('histgis.circo1986_trace') IS NULL THEN
        RAISE EXCEPTION 'circo_1986_2012.sql § 28 doit être joué avant.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Ce que la source donne pour 1986, et ce qui est posable
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pc_ligne;
CREATE TEMP TABLE pc_ligne AS
SELECT unnest(q_list) AS quartier,
       '75-' || lpad(circo, 2, '0') || '@1986' AS unit_id,
       circo
  FROM paris_circo
 WHERE periode = '1986';

DROP TABLE IF EXISTS pc_coupe;
CREATE TEMP TABLE pc_coupe AS
SELECT quartier FROM pc_ligne GROUP BY quartier HAVING count(*) > 1;

DROP TABLE IF EXISTS pc_pose;
CREATE TEMP TABLE pc_pose AS
SELECT l.quartier, l.unit_id, l.circo
  FROM pc_ligne l
 WHERE l.quartier NOT IN (SELECT quartier FROM pc_coupe);

\echo ''
\echo '=== 1. La source pour 1986 ==='
SELECT (SELECT count(*) FROM paris_circo WHERE periode = '1986') AS circos,
       (SELECT count(*) FROM pc_ligne)                           AS lignes,
       (SELECT count(DISTINCT quartier) FROM pc_ligne)           AS quartiers,
       (SELECT count(*) FROM pc_coupe)                           AS coupes,
       (SELECT count(*) FROM pc_pose)                            AS posables;
-- Attendu : 21 circonscriptions, 88 lignes, 80 quartiers, 8 coupés, 72 posables.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS paris_circo_trace (
    quoi    text NOT NULL,
    cle     text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- Retrait d'un passage précédent, dans l'ordre des dépendances.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM paris_circo_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM paris_circo_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM atom a
 WHERE EXISTS (SELECT 1 FROM paris_circo_trace t
                WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
TRUNCATE paris_circo_trace;

-- ---------------------------------------------------------------------------
-- 2. Les 80 atomes de quartier
--
-- `cassini` est NOT NULL et sert de clé de regroupement dans tout le projet.
-- Aucun code Cassini n'existe pour un quartier parisien : on y met
-- l'identifiant du quartier, préfixé, pour que rien ne le confonde avec un
-- vrai numéro Cassini.
-- ---------------------------------------------------------------------------
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('paris_quartier', '52_paris_circo_1986.sql',
     'union d''IRIS (CONTOURS-IRIS, Licence Ouverte 2.0), via paris_quartiers.py')
ON CONFLICT (source) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT 'PQ' || lpad(q.quartier::text, 2, '0'),
           'PQ' || lpad(q.quartier::text, 2, '0'),
           true,
           q.arrondissement
      FROM paris_quartier q
    RETURNING atom_id
)
INSERT INTO paris_circo_trace (quoi, cle)
SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT 'PQ' || lpad(q.quartier::text, 2, '0'), q.geom, 'paris_quartier', false
  FROM paris_quartier q;

-- ---------------------------------------------------------------------------
-- 3. Les 21 circonscriptions
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT DISTINCT l.unit_id, 'circo', '75',
           '75-' || lpad(l.circo, 2, '0'),
           'uninominal', 1986,
           'Paris ' || l.circo || 'e circonscription'
      FROM pc_ligne l
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO paris_circo_trace (quoi, cle)
SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT l.unit_id, 'Paris ' || l.circo || 'e circonscription',
       :'debut'::date, :'fin'::date
  FROM pc_ligne l
 WHERE EXISTS (SELECT 1 FROM paris_circo_trace t
                WHERE t.quoi = 'unit' AND t.cle = l.unit_id);

-- ---------------------------------------------------------------------------
-- 4. Les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT 'PQ' || lpad(p.quartier::text, 2, '0'), p.unit_id, 'circo',
           :'debut'::date, :'fin'::date
      FROM pc_pose p
    RETURNING membership_id
)
INSERT INTO paris_circo_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 5. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Ce qui a ete pose ==='
SELECT quoi, count(*) FROM paris_circo_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 80 atomes, 21 unites, 72 rattachements.

\echo ''
\echo '=== 3. Couverture de Paris a 1990 ==='
SELECT count(DISTINCT m.atom_id) AS quartiers_rattaches,
       count(DISTINCT m.unit_id) AS circonscriptions,
       round((ST_Area(ST_Union(g.geom)) / 1e6)::numeric, 2) AS km2
  FROM membership m
  JOIN atom_geom g ON g.atom_id = m.atom_id
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1990-06-01'
   AND m.unit_id LIKE '75-%@1986';
-- Attendu : 72 quartiers, 21 circonscriptions, et une surface INFERIEURE aux
-- 105,43 km2 de Paris — les huit quartiers coupes manquent, et c'est exact.

\echo ''
\echo '=== 4. Les quartiers coupes, non poses ==='
SELECT c.quartier, q.nom, string_agg(l.circo, ' / ' ORDER BY l.circo) AS entre
  FROM pc_coupe c
  JOIN pc_ligne l ON l.quartier = c.quartier
  LEFT JOIN paris_quartier q ON q.quartier = c.quartier
 GROUP BY c.quartier, q.nom ORDER BY c.quartier;
-- L'atlas nomme les rues de partage : ces huit-la sont posables le jour ou
-- une trame infra-quartier existera. Les laisser vides est exact ; leur
-- attribuer une circonscription au juge ne le serait pas.

\echo ''
\echo '=== 5. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0.

\echo ''
\echo '=== 6. Pour tout defaire ==='
\echo '    DELETE membership, puis unit, puis atom, via paris_circo_trace.'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 52
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 53 — ancien 53_paris_geom_iris.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e53
-- ============================================================================
-- paris.sql § 53 — mettre TOUT Paris sur la même trame
--
--   python3 circo/paris_quartiers.py     # paris_quartier doit exister
--   psql -d histgis -v etape=53 -f sql/paris.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=53 -f sql/paris.sql
--
-- Le défaut, vu sur la carte
-- --------------------------
-- Depuis que `52` pose les circonscriptions de 1986 sur les quartiers, les
-- contours se superposent mal à partir de 1999 : des segments droits traversent
-- les circonscriptions, sans rapport avec aucune limite réelle.
--
-- Ce ne sont pas deux dessins du même territoire, ce sont **deux trames** :
--
--   les quartiers viennent de CONTOURS-IRIS ;
--   les arrondissements et les cantons parisiens viennent de GEOFLA 2011.
--
-- Les deux sont de l'IGN, mais à des niveaux de généralisation différents.
-- L'écart se mesure : **105,43 km² pour l'union des quartiers, 104,90 pour
-- GEOFLA**. Un demi-kilomètre carré, et des sommets qui ne tombent jamais au
-- même endroit.
--
-- Ce que fait ce fichier
-- ----------------------
--   « L'arrondissement de Paris est l'union de ses quatre quartiers. »
--
-- Ce n'est pas une approximation mais une identité : la trame IRIS de Paris est
-- calée sur les limites d'arrondissement, de quartier et les tronçons de rue.
-- `paris_quartiers.py` le vérifie déjà — 80 quartiers, quatre par
-- arrondissement, aucun orphelin.
--
-- Tous les atomes parisiens reçoivent donc leur géométrie de la même source,
-- et les couches coïncident au sommet près.
--
-- Deux gains, un coût
-- -------------------
-- **Gain de cohérence** : plus aucun segment parasite entre couches.
-- **Gain d'exactitude** : 105,4 km² est la surface officielle de Paris, bois
-- compris. GEOFLA 2011 en perdait un demi.
--
-- **Coût** : l'empreinte du polygone change, et c'est la clé de regroupement de
-- la carte (`md5(ST_AsEWKB(geom))`, cf. `archives/planches/cartes_cantons.py` — « un code est une
-- reconstruction, l'empreinte est un fait »). Les groupes parisiens seront
-- recalculés au prochain export. Rien à faire, mais il faut le savoir.
--
-- Ce que ce fichier ne touche pas
-- -------------------------------
-- Les atomes `PQ01`…`PQ80` posés par `52` : ils portent DÉJÀ la géométrie de
-- leur quartier. Les inclure reviendrait à leur donner l'arrondissement entier
-- — exactement le défaut qu'on corrige.
--
-- Réversible : `paris_geom_trace` garde la géométrie antérieure, en entier.
-- Prérequis : `paris_quartier` reconstruite ; `socle.sql § 05` joué.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.paris_quartier') IS NULL THEN
        RAISE EXCEPTION E'paris_quartier absente.\n'
            '  python3 circo/paris_quartiers.py';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. L'arrondissement, reconstruit depuis ses quartiers
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pg_arr;
CREATE TEMP TABLE pg_arr AS
SELECT arrondissement AS insee,
       count(*)       AS quartiers,
       ST_Multi(ST_UnaryUnion(ST_Collect(geom))) AS geom
  FROM paris_quartier
 GROUP BY arrondissement;

\echo ''
\echo '=== 1. Les vingt arrondissements, depuis la trame IRIS ==='
SELECT count(*) AS arrondissements,
       min(quartiers) AS min_quartiers, max(quartiers) AS max_quartiers,
       round((sum(ST_Area(geom)) / 1e6)::numeric, 2) AS km2
  FROM pg_arr;
-- Attendu : 20 arrondissements, 4 quartiers chacun, 105,43 km².

-- ---------------------------------------------------------------------------
-- 2. Les atomes concernés
--
-- Tout atome dont le code INSEE est parisien, SAUF ceux que `52` a posés : ils
-- portent déjà leur quartier, et leur donner l'arrondissement serait le défaut
-- même qu'on corrige.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pg_cible;
CREATE TEMP TABLE pg_cible AS
SELECT ag.atom_id, a.insee_geofla, a.fraction, ag.source,
       ST_Area(ag.geom) AS aire_avant,
       r.geom           AS geom_apres
  FROM atom_geom ag
  JOIN atom a ON a.atom_id = ag.atom_id
  JOIN pg_arr r ON r.insee = a.insee_geofla
 WHERE a.atom_id NOT LIKE 'PQ%';

\echo ''
\echo '=== 2. Atomes a realigner ==='
SELECT count(*) AS atomes,
       count(*) FILTER (WHERE fraction) AS dont_fractions,
       count(DISTINCT insee_geofla) AS arrondissements,
       count(DISTINCT source) AS sources_actuelles,
       round((sum(aire_avant) / 1e6)::numeric, 2) AS km2_avant
  FROM pg_cible;

\echo ''
\echo '=== 3. Ecart par arrondissement, avant / apres ==='
SELECT c.insee_geofla,
       round((c.aire_avant / 1e6)::numeric, 3)          AS km2_geofla,
       round((ST_Area(c.geom_apres) / 1e6)::numeric, 3) AS km2_iris,
       round(((ST_Area(c.geom_apres) - c.aire_avant) / 1e6)::numeric, 3) AS ecart
  FROM pg_cible c
 WHERE NOT c.fraction
 ORDER BY abs(ST_Area(c.geom_apres) - c.aire_avant) DESC
 LIMIT 8;
-- Les plus gros écarts doivent être les 16e et 12e — les bois de Boulogne et
-- de Vincennes. S'ils sont ailleurs, la trame IRIS ne dit pas ce qu'on croit.

\if :{?appliquer}

DROP TABLE IF EXISTS paris_geom_trace;
CREATE TABLE paris_geom_trace AS
SELECT ag.atom_id, ag.geom AS geom_avant, ag.source AS source_avant,
       now() AS pose_le
  FROM atom_geom ag
 WHERE ag.atom_id IN (SELECT atom_id FROM pg_cible);

INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('paris_iris', '53_paris_geom_iris.sql',
     'arrondissement = union de ses quartiers (CONTOURS-IRIS, Licence Ouverte 2.0)')
ON CONFLICT (source) DO NOTHING;

UPDATE atom_geom ag
   SET geom = c.geom_apres, source = 'paris_iris'
  FROM pg_cible c
 WHERE c.atom_id = ag.atom_id;

ANALYZE atom_geom;

\echo ''
\echo '=== 4. Apres alignement ==='
SELECT count(*) AS atomes_realignes,
       round((sum(ST_Area(ag.geom)) FILTER (WHERE NOT a.fraction) / 1e6)::numeric, 2)
           AS km2_paris_entiers
  FROM atom_geom ag
  JOIN atom a ON a.atom_id = ag.atom_id
 WHERE ag.source = 'paris_iris';
-- km2_paris_entiers doit valoir 105,43 : les vingt arrondissements, une fois.

\echo ''
\echo '=== 5. Les quartiers coincident-ils avec leur arrondissement ? ==='
SELECT count(*) AS quartiers_hors_de_leur_arrondissement
  FROM paris_quartier q
  JOIN pg_arr r ON r.insee = q.arrondissement
 WHERE NOT ST_CoveredBy(q.geom, ST_Buffer(r.geom, 0.01));
-- Attendu : 0. C'est vrai par construction — l'union contient ses parts — mais
-- une geometrie invalide le ferait echouer, et il vaut mieux le savoir ici.

\echo ''
\echo '=== 6. Pour tout defaire ==='
\echo '    UPDATE atom_geom ag SET geom = t.geom_avant, source = t.source_avant'
\echo '      FROM paris_geom_trace t WHERE t.atom_id = ag.atom_id;'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 53
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 54 — ancien 54_paris_circo_1815.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e54
-- ============================================================================
-- paris.sql § 54 — la base remonte à 1815, pour Paris
--
--   python3 circo/paris_quartiers_1815.py    # charge paris_quartier_1815
--   python3 circo/paris_circo_1815.py        # produit paris_circo_1815.csv
--   psql -d histgis -v src=circo/paris_circo_1815.csv \
--        -v etape=54 -f sql/paris.sql                       -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v src=circo/paris_circo_1815.csv \
--        -v etape=54 -f sql/paris.sql
--
-- Ce que ce fichier ajoute
-- ------------------------
-- Les cinq divisions électorales que `paris_circo.py` écarte — **1815,
-- 1820-1831, 1831-1848, 1852-1857, 1857-1863** — parce qu'elles emploient le
-- système des douze arrondissements et quarante-huit quartiers, et non celui
-- des 80. « Ce n'est pas un échec mais une frontière », dit le script. La
-- frontière tombe ici : ALPAGE fournit la trame des 48.
--
-- **La base commençait en 1870. Elle commencera en 1815**, pour Paris seul.
--
-- Ce qui a été vérifié avant d'arriver ici
-- ----------------------------------------
--   * la trame : 48 quartiers, 12 arrondissements, quatre chacun, numéros 1 à
--     48 sans trou ; **0,000 km² hors du Paris de 1860** — l'annexion n'a fait
--     qu'ajouter, et l'emboîtement le confirme ;
--   * le vocabulaire : 48 clés, dont 41 directes et 7 corrections nommées une
--     à une, y compris le renommage du Jardin du Roi en Jardin des Plantes ;
--   * la partition : **les cinq divisions citent 48 quartiers sur 48**, sans un
--     non résolu ni un quartier coupé. Une division électorale partitionne la
--     ville ; cette contrainte ne vient pas de nous, et 48 éléments ne
--     tombent pas juste par hasard cinq fois de suite.
--
-- Trois réserves, portées dans la donnée et pas seulement ici
-- -----------------------------------------------------------
-- **1. La trame n'est pas un instantané.** Les levés de Vasserot s'étalent de
-- 1810 à 1836. Une limite de 1815 peut être dessinée d'après un levé de 1836 :
-- anachronisme d'un quart de siècle, inhérent à la source. La colonne
-- `date_leve` de `paris_quartier_1815` le porte quartier par quartier.
--
-- **2. Le régime de scrutin est une contrainte du modèle, pas une donnée.**
-- `unit` impose `regime IN ('liste','uninominal')`. Les scrutins de la
-- Restauration et de la monarchie de Juillet — collèges d'arrondissement, cens,
-- double vote — n'entrent dans aucune des deux cases. On inscrit `uninominal`
-- parce qu'il faut inscrire quelque chose. **Cette valeur n'est pas une
-- affirmation**, et `provisoire = true` le dit dans la donnée elle-même.
--
-- **3. 1848-1852 n'est pas transcrit, et ce n'est pas une lacune.** Le
-- gouvernement provisoire de 1848 rétablit le scrutin plurinominal dans le
-- cadre du DÉPARTEMENT : il n'existe aucune circonscription à l'intérieur de
-- Paris entre 1848 et 1852, donc rien à transcrire. C'est
-- `paris.sql § 57` qui pose l'unité départementale unique.
--
-- Et le trou 1863-1870 n'est pas comblé ici : les divisions 1863-1869 et
-- 1869-1870 existent dans la transcription mais relèvent de la trame des 80.
--
-- Licence
-- -------
-- Géométrie ALPAGE, couche 42 (atlas Perrot sur plans Vasserot). Base sous
-- ODbL, **cartes produites sous CC-BY-SA 2.0 obligatoire**, crédit nominatif
-- « © ALPAGE : Anne-Laure Bethe ». Voir
-- `sources/42-Vasserot_quartiers_v1L93/LICENCE_ET_CREDIT.md`.
--
-- Réversible : `paris_1815_trace`, section 6.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?src}
\else
  \set src 'circo/paris_circo_1815.csv'
\endif

DO $$
BEGIN
    IF to_regclass('histgis.paris_quartier_1815') IS NULL THEN
        RAISE EXCEPTION E'paris_quartier_1815 absente.\n'
            '  python3 circo/paris_quartiers_1815.py';
    END IF;
END $$;

DROP TABLE IF EXISTS pv_src;
CREATE TABLE pv_src (
    periode text, du date, au date, circo text, quartier smallint, nom text
);
\set cmd '\\copy pv_src FROM ' :'src' ' WITH (FORMAT csv, HEADER true)'
:cmd

-- L'identifiant d'unité suit la convention du projet — `75-01@1986` pour la
-- métropole moderne : département, numéro, millésime du découpage. Le millésime
-- est ici l'année d'ouverture de la division.
DROP TABLE IF EXISTS pv_ligne;
CREATE TEMP TABLE pv_ligne AS
SELECT s.*,
       '75-' || lpad(s.circo, 2, '0') || '@'
              || extract(year FROM s.du)::int         AS unit_id,
       'PV'  || lpad(s.quartier::text, 2, '0')        AS atom_id,
       extract(year FROM s.du)::int                   AS segment
  FROM pv_src s;

\echo ''
\echo '=== 1. Ce que la source donne ==='
SELECT periode, min(du) AS du, max(au) AS au,
       count(DISTINCT unit_id) AS circos,
       count(DISTINCT quartier) AS quartiers
  FROM pv_ligne GROUP BY periode ORDER BY min(du);
-- Attendu : 4, 7, 12, 7 et 8 circonscriptions, 48 quartiers chacune.

\echo ''
\echo '=== 2. Un quartier dans deux circonscriptions a la meme date ? ==='
SELECT periode, quartier, count(DISTINCT unit_id) AS circos
  FROM pv_ligne GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1;
-- Attendu : aucune ligne. La contrainte EXCLUDE de `membership` refuserait.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS paris_1815_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM paris_1815_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM paris_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM atom a
 WHERE EXISTS (SELECT 1 FROM paris_1815_trace t
                WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
TRUNCATE paris_1815_trace;

-- ---------------------------------------------------------------------------
-- 1. Les 48 atomes
--
-- `insee_geofla` reçoit l'arrondissement MODERNE qui contient le quartier.
-- Ce n'est pas une identité historique — les douze de 1815 ne sont pas les
-- vingt d'aujourd'hui — mais un rattachement de localisation, qui donne à
-- l'atome un nom et un département sur la carte. L'affirmation est faible et
-- vérifiable : « ce territoire est aujourd'hui dans tel arrondissement ».
-- ---------------------------------------------------------------------------
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('vasserot', '54_paris_circo_1815.sql',
     'ALPAGE couche 42 — atlas Perrot sur plans Vasserot 1810-1836. ODbL ; '
     'cartes produites en CC-BY-SA 2.0, credit © ALPAGE : Anne-Laure Bethe')
ON CONFLICT (source) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT 'PV' || lpad(v.quartier::text, 2, '0'),
           'PV' || lpad(v.quartier::text, 2, '0'),
           true,
           (SELECT a.insee_geofla
              FROM atom a
              JOIN atom_geom g ON g.atom_id = a.atom_id
             WHERE a.insee_geofla LIKE '751%'
               AND a.atom_id NOT LIKE 'P%'
               AND ST_Intersects(g.geom, ST_PointOnSurface(v.geom))
             LIMIT 1)
      FROM paris_quartier_1815 v
    RETURNING atom_id
)
INSERT INTO paris_1815_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT 'PV' || lpad(quartier::text, 2, '0'), geom, 'vasserot', false
  FROM paris_quartier_1815;

-- ---------------------------------------------------------------------------
-- 2. Les unités — `provisoire` marque le régime non attesté
-- ---------------------------------------------------------------------------
WITH u AS (
    SELECT DISTINCT unit_id, circo, segment, periode FROM pv_ligne
), ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT u.unit_id, 'circo', '75', '75-' || lpad(u.circo, 2, '0'),
           'uninominal', u.segment,
           'Paris ' || u.circo || 'e circonscription (' || u.periode || ')',
           true
      FROM u
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO paris_1815_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT l.unit_id,
       'Paris ' || l.circo || 'e circonscription', l.du, l.au
  FROM pv_ligne l
 WHERE EXISTS (SELECT 1 FROM paris_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = l.unit_id);

-- ---------------------------------------------------------------------------
-- 3. Les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT l.atom_id, l.unit_id, 'circo', l.du, l.au FROM pv_ligne l
    RETURNING membership_id
)
INSERT INTO paris_1815_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Pose ==='
SELECT quoi, count(*) FROM paris_1815_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 48 atomes, 38 unites, 240 rattachements.

\echo ''
\echo '=== 4. Paris a cinq dates, avant 1870 ==='
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) AS quartiers,
       count(DISTINCT m.unit_id) AS circonscriptions,
       round((ST_Area(ST_Union(g.geom)) / 1e6)::numeric, 2) AS km2
  FROM (VALUES ('1816-06-01'::date), ('1825-06-01'), ('1840-06-01'),
               ('1850-06-01'), ('1855-06-01'), ('1860-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN atom_geom g ON g.atom_id = m.atom_id
 GROUP BY d ORDER BY d;
-- 1850 doit etre VIDE : c'est le trou 1848-1852, et il doit se voir.
-- Les autres : 48 quartiers, 32,70 km².

\echo ''
\echo '=== 5. La base commence desormais en... ==='
SELECT min(valid_from) AS premiere_date, max(valid_to) AS derniere
  FROM membership;

\echo ''
\echo '=== 6. Pour tout defaire ==='
\echo '    DELETE membership, puis unit, puis atom, via paris_1815_trace.'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 54
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 55 — ancien 55_paris_circo_serie.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e55
-- ============================================================================
-- paris.sql § 55 — combler les deux trous parisiens qui restent
--
--   python3 circo/paris_quartiers.py     # trame des 80
--   python3 circo/paris_circo.py         # table paris_circo
--   psql -d histgis -v etape=55 -f sql/paris.sql          -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=55 -f sql/paris.sql
--
-- Les deux trous, et pourquoi ce sont bien des trous
-- --------------------------------------------------
-- **1863-1870.** `54` fait remonter Paris à 1815 sur la trame de Vasserot, mais
-- s'arrête en 1863 ; TRF-GIS ne commence qu'en 1870. Sept ans entre les deux,
-- que la transcription couvre par les divisions `1863-1869` et `1869-1870` —
-- neuf circonscriptions chacune, sur la trame des 80.
--
-- **1941-1986.** La couche circo est vide dans TOUTE la France entre 1941 et le
-- découpage de 1986 : le découpage de 1958 se définit par cantons, et la
-- nomenclature cantonale de ces années manque (`histgis-trou-cantonal`).
-- **Mais à Paris il se définit par QUARTIERS.** C'est ce que `note_paris.md`
-- annonce : « le premier morceau de 1958 posable, sans rien attendre ».
--
-- Ce fichier ne remplace rien
-- ---------------------------
-- Les divisions de 1876 à 1940 ne sont PAS traitées ici. TRF-GIS y pose déjà
-- des circonscriptions, au niveau de l'arrondissement entier — ce qui est faux
-- dès qu'une circonscription le coupe, et la transcription permettrait de les
-- affiner au quartier. Mais ce serait REMPLACER de la donnée existante, et cela
-- demande son propre contrôle. Ici on ne fait que combler.
--
-- Le garde-fou 3 le vérifie plutôt que de le promettre : aucune période posée
-- ne doit rencontrer un rattachement parisien déjà en base.
--
-- Ce qui reste ouvert après ce fichier
-- ------------------------------------
--   * **1848-1852** — aucune division transcrite. Quatre ans, et rien pour les
--     combler.
--   * **1941-1945** — l'Occupation. La transcription saute de 1928-1940 à
--     1945-1958.
--   * les quartiers coupés entre deux circonscriptions, ici comme en `52` :
--     nommés, pas attribués.
--
-- Réversible : `paris_serie_trace`, section 5.
-- Prérequis : `paris.sql § 52` joué — il crée les atomes `PQ01`…`PQ80`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.paris_circo') IS NULL THEN
        RAISE EXCEPTION E'paris_circo absente.\n'
            '  python3 circo/paris_quartiers.py && python3 circo/paris_circo.py';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = 'PQ01') THEN
        RAISE EXCEPTION E'Les atomes de quartier PQ01…PQ80 n''existent pas.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=52 -f sql/paris.sql';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les quatre divisions, et leurs bornes
--
-- Chaque division court jusqu'au début de la suivante. `1958-1986` se ferme au
-- 24 novembre 1986, date de la loi — exactement là où `52` ouvre, pour que
-- Paris n'ait pas un jour de vide entre les deux.
-- ---------------------------------------------------------------------------
-- Le régime est celui de la LOI ÉLECTORALE, pas une déduction du nombre de
-- circonscriptions. Corrigé le 21 août 2026 : les quatre divisions portaient
-- `uninominal`, et 1945-1958 sortait donc à tort sur la carte. **Les
-- législatives de 1945, 1946, 1951 et 1956 se sont tenues à la représentation
-- proportionnelle** — trois secteurs pour la Seine, ce que la transcription
-- confirme d'elle-même en ne donnant que trois circonscriptions.
--
-- Le compte aurait dû me mettre en garde : trois circonscriptions pour Paris
-- ne peut pas être un scrutin uninominal.
DROP TABLE IF EXISTS ps_periode;
CREATE TEMP TABLE ps_periode (
    periode text PRIMARY KEY, du date, au date, regime text
);
INSERT INTO ps_periode VALUES
    ('1863-1869', DATE '1863-01-01', DATE '1869-01-01', 'uninominal'),
    ('1869-1870', DATE '1869-01-01', DATE '1870-01-01', 'uninominal'),
    -- 1870-1940 : voir `56`. 1941-1945 : rien de transcrit.
    ('1945-1958', DATE '1945-01-01', DATE '1958-01-01', 'liste'),
    ('1958-1986', DATE '1958-01-01', DATE '1986-11-24', 'uninominal');

DROP TABLE IF EXISTS ps_ligne;
CREATE TEMP TABLE ps_ligne AS
SELECT p.periode, p.du, p.au, p.regime, c.circo,
       unnest(c.q_list)                                  AS quartier,
       'PQ' || lpad(unnest(c.q_list)::text, 2, '0')      AS atom_id,
       'V' || replace(p.periode, '-', '_') || '#' || c.circo AS unit_id,
       extract(year FROM p.du)::int                      AS segment,
       c.source
  FROM paris_circo c
  JOIN ps_periode p ON p.periode = c.periode;

-- Garde-fou 1 : un quartier cité par deux circonscriptions ne peut pas devenir
-- un atome unique. On pose ce qui est entier, on nomme ce qui est coupé.
DROP TABLE IF EXISTS ps_coupe;
CREATE TEMP TABLE ps_coupe AS
SELECT periode, quartier FROM ps_ligne
 GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1;

DROP TABLE IF EXISTS ps_pose;
CREATE TEMP TABLE ps_pose AS
SELECT l.* FROM ps_ligne l
 WHERE NOT EXISTS (SELECT 1 FROM ps_coupe c
                    WHERE c.periode = l.periode AND c.quartier = l.quartier);

\echo ''
\echo '=== 1. Ce que la source donne ==='
SELECT l.periode, min(l.du) AS du, max(l.au) AS au,
       count(DISTINCT l.unit_id) AS circos,
       count(DISTINCT l.quartier) AS quartiers,
       count(DISTINCT c.quartier) AS coupes,
       min(l.source) AS source
  FROM ps_ligne l
  LEFT JOIN ps_coupe c ON c.periode = l.periode
 GROUP BY l.periode ORDER BY min(l.du);

\echo ''
\echo '=== 2. Garde-fou : ces periodes sont-elles bien VIDES pour Paris ? ==='
-- Si une ligne sort, ce fichier remplacerait de la donnee existante au lieu de
-- combler — et il faut s'arreter pour comprendre laquelle.
SELECT p.periode, count(*) AS rattachements_deja_presents
  FROM ps_periode p
  JOIN membership m ON m.niveau = 'circo'
                   AND m.periode && daterange(p.du, p.au, '[)')
  JOIN atom a ON a.atom_id = m.atom_id
 WHERE a.insee_geofla LIKE '751%'
 GROUP BY p.periode ORDER BY p.periode;
-- Attendu : aucune ligne.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS paris_serie_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- RETIRER SON PROPRE PASSAGE AVANT DE VÉRIFIER, et non l'inverse.
--
-- Le garde-fou se trouvait au-dessus de ce retrait : au second passage il
-- voyait les rattachements que le fichier avait lui-même posés, les prenait
-- pour de la donnée à ne pas écraser, et refusait de tourner. Un fichier
-- rejouable doit d'abord effacer sa trace, ensuite juger de ce qui reste.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM paris_serie_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM paris_serie_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE paris_serie_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n
      FROM ps_periode p
      JOIN membership m ON m.niveau = 'circo'
                       AND m.periode && daterange(p.du, p.au, '[)')
      JOIN atom a ON a.atom_id = m.atom_id
     WHERE a.insee_geofla LIKE '751%';
    IF n > 0 THEN
        RAISE EXCEPTION 'Ces periodes ne sont pas vides pour Paris : % '
            'rattachement(s) deja presents. Ce fichier COMBLE, il ne remplace '
            'pas. Voir la recette 2.', n;
    END IF;
END $$;

-- `provisoire = true` : marqueur de prudence, par cohérence avec `54`.
-- Le régime, lui, vient désormais de `ps_periode` et non d'une constante :
-- 1863-1870 et 1958-1986 sont uninominaux, **1945-1958 est un scrutin de
-- liste** — représentation proportionnelle, trois secteurs pour la Seine.
WITH u AS (
    SELECT DISTINCT unit_id, circo, segment, periode, regime FROM ps_ligne
), ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT u.unit_id, 'circo', '75', '75-' || u.circo,
           u.regime, u.segment,
           'Paris ' || u.circo || 'e circonscription (' || u.periode || ')',
           true
      FROM u
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO paris_serie_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT l.unit_id, 'Paris ' || l.circo || 'e circonscription',
       l.du, l.au
  FROM ps_ligne l
 WHERE EXISTS (SELECT 1 FROM paris_serie_trace t
                WHERE t.quoi = 'unit' AND t.cle = l.unit_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT atom_id, unit_id, 'circo', du, au FROM ps_pose
    RETURNING membership_id
)
INSERT INTO paris_serie_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Pose ==='
SELECT quoi, count(*) FROM paris_serie_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 4. Paris, de 1815 a 2012 : la chaine est-elle continue ? ==='
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) AS quartiers,
       count(DISTINCT m.unit_id) AS circos
  FROM (VALUES ('1816-06-01'::date), ('1850-06-01'), ('1860-06-01'),
               ('1865-06-01'), ('1875-06-01'), ('1900-06-01'),
               ('1935-06-01'), ('1943-06-01'), ('1950-06-01'),
               ('1970-06-01'), ('1990-06-01'), ('2005-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN atom a ON a.atom_id = m.atom_id AND a.insee_geofla LIKE '751%'
 WHERE a.atom_id IS NOT NULL OR m.atom_id IS NULL
 GROUP BY d ORDER BY d;
-- Doivent rester VIDES : 1850 (trou 1848-1852) et 1943 (Occupation).
-- Tout le reste doit porter des circonscriptions.

\echo ''
\echo '=== 5. Quartiers coupes, non poses ==='
SELECT c.periode, c.quartier, q.nom
  FROM ps_coupe c LEFT JOIN paris_quartier q ON q.quartier = c.quartier
 ORDER BY 1, 2;

\echo ''
\echo '=== 6. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 55
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 56 — ancien 56_paris_circo_1876.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e56
-- ============================================================================
-- paris.sql § 56 — Paris au quartier de 1876 à 1941
--
--   python3 circo/paris_quartiers.py && python3 circo/paris_circo.py
--   psql -d histgis -v etape=56 -f sql/paris.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=56 -f sql/paris.sql
--
-- CE FICHIER REMPLACE DE LA DONNÉE. C'est le seul de la série parisienne dans
-- ce cas, et il faut le lire avant de l'appliquer.
--
-- Ce que TRF-GIS pose, et pourquoi ce n'est pas ce qu'on croit
-- ------------------------------------------------------------
-- Mesuré le 21 août 2026, aux périodes uninominales : **vingt unités nommées
-- `Paris-1` à `Paris-20`, un arrondissement chacune**. Ce ne sont pas des
-- circonscriptions approximatives — ce sont les arrondissements, étiquetés
-- circonscriptions. Paris en comptait trente-sept en 1893 et quarante en 1902.
--
-- **Ses périodes de LISTE sont justes**, en revanche : une unité « Seine » en
-- 1872 et 1887, **trois** en 1922. Et la transcription donne elle aussi trois
-- pour 1919-1928. Les deux sources concordent exactement là où TRF-GIS décrit
-- un objet réel — ce qui est la meilleure raison de croire qu'ailleurs il
-- décrit autre chose.
--
-- Il n'y a donc pas de conflit à arbitrer : l'une des deux sources répond à
-- côté de la question. Ce qui tient lieu de contrôle est ailleurs :
--
--   * la transcription **partitionne les 80 quartiers** sur chacune des douze
--     divisions postérieures à 1860, sans un orphelin ni un inventé ;
--   * l'alternance liste/uninominal qu'elle produit **retrouve celle de
--     TRF-GIS**, sans qu'on la lui ait donnée : 3 circonscriptions en
--     1919-1928 des deux côtés.
--
-- Ce qui n'est PAS touché
-- -----------------------
-- **1870-1876 et 1885-1889**, scrutins de liste : la transcription n'a rien, et
-- l'unité « Seine » de TRF-GIS est correcte. On la laisse.
--
-- La division sans date, posée en 1898-1902
-- ------------------------------------------
-- `note_paris.md` sort une division sous le libellé `?-?` : sa période est
-- inconnue, elle fusionne le 4e et dédouble le 16e par rapport à 1893-1898.
--
-- Les intervalles non couverts entre 1863 et 1945 sont **1870-1876**,
-- **1885-1889**, **1898-1902** et **1940-1945**. Les trois autres s'expliquent
-- — deux scrutins de liste et la guerre. Il reste un intervalle uninominal sans
-- division, et une division sans date. La correspondance est forte, et le sens
-- du mouvement démographique la confirme : le 4e se dépeuple, le 16e se
-- remplit.
--
-- **C'est une inférence, et elle est marquée comme telle** : `provisoire = true`
-- sur ces unités, et `circo_serie = '?-?'` dans la trace. Une relecture de
-- l'atlas peut la confirmer ou la déplacer sans rien défaire.
--
-- Une borne étendue, déclarée
-- ---------------------------
-- La dernière division transcrite est `1928-1940`. La série TRF-GIS s'arrête au
-- 1er janvier 1941. On étend donc jusqu'à 1941, faute de quoi l'année 1940
-- retomberait sur les arrondissements qu'on vient de retirer. Aucun
-- redécoupage n'est intervenu entre 1940 et 1941 — il n'y a pas eu d'élection.
--
-- Ce que ce fichier ne règle pas
-- ------------------------------
-- Les vingt atomes d'arrondissement gardent leurs rattachements CANTONAUX.
-- Paris reste donc porté par deux jeux d'atomes, et **105 km² sont comptés deux
-- fois** de 1876 à 1941, comme ils le sont déjà de 1986 à 2012. Le résoudre
-- demanderait la composition cantonale de Paris au quartier, que nous n'avons
-- pas.
--
-- Réversible : `paris_1876_trace` garde les rattachements retirés en entier.
-- Prérequis : `52` joué (atomes PQ01…PQ80), `paris_circo` reconstruite.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.paris_circo') IS NULL THEN
        RAISE EXCEPTION E'paris_circo absente.\n'
            '  python3 circo/paris_quartiers.py && python3 circo/paris_circo.py';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = 'PQ01') THEN
        RAISE EXCEPTION E'Atomes PQ01…PQ80 absents.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=52 -f sql/paris.sql';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les dix divisions, leurs bornes et leur régime
--
-- Le régime n'est pas déduit du nombre de circonscriptions : il est celui de la
-- loi électorale en vigueur. 1919 et 1924 se sont tenues au scrutin de liste,
-- le reste de la période à l'uninominal d'arrondissement.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pq_periode;
CREATE TEMP TABLE pq_periode (
    periode text PRIMARY KEY, du date, au date, regime text, infere boolean
);
INSERT INTO pq_periode VALUES
    ('1876-1881', DATE '1876-01-01', DATE '1881-01-01', 'uninominal', false),
    ('1881-1885', DATE '1881-01-01', DATE '1885-01-01', 'uninominal', false),
    -- 1885-1889 : scrutin de liste. TRF-GIS a raison, on ne touche pas.
    ('1889-1893', DATE '1889-01-01', DATE '1893-01-01', 'uninominal', false),
    ('1893-1898', DATE '1893-01-01', DATE '1898-01-01', 'uninominal', false),
    ('?-?',       DATE '1898-01-01', DATE '1902-01-01', 'uninominal', true),
    ('1902-1910', DATE '1902-01-01', DATE '1910-01-01', 'uninominal', false),
    ('1910-1914', DATE '1910-01-01', DATE '1914-01-01', 'uninominal', false),
    ('1914-1919', DATE '1914-01-01', DATE '1919-01-01', 'uninominal', false),
    ('1919-1928', DATE '1919-01-01', DATE '1928-01-01', 'liste',      false),
    ('1928-1940', DATE '1928-01-01', DATE '1941-01-01', 'uninominal', false);

DROP TABLE IF EXISTS pq_ligne;
CREATE TEMP TABLE pq_ligne AS
SELECT p.periode, p.du, p.au, p.regime, p.infere, c.circo, c.source,
       unnest(c.q_list)                             AS quartier,
       'PQ' || lpad(unnest(c.q_list)::text, 2, '0') AS atom_id,
       'Q' || replace(replace(p.periode, '-', '_'), '?', 'X')
           || '#' || c.circo                        AS unit_id,
       extract(year FROM p.du)::int                 AS segment
  FROM paris_circo c
  JOIN pq_periode p ON p.periode = c.periode;

DROP TABLE IF EXISTS pq_coupe;
CREATE TEMP TABLE pq_coupe AS
SELECT periode, quartier FROM pq_ligne
 GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1;

DROP TABLE IF EXISTS pq_pose;
CREATE TEMP TABLE pq_pose AS
SELECT l.* FROM pq_ligne l
 WHERE NOT EXISTS (SELECT 1 FROM pq_coupe c
                    WHERE c.periode = l.periode AND c.quartier = l.quartier);

-- Ce qui va être RETIRÉ : les rattachements des vingt atomes d'arrondissement
-- qui chevauchent une période posée. Les périodes de liste non traitées
-- (1870-1876, 1885-1889) ne chevauchent aucune d'elles, et survivent donc.
DROP TABLE IF EXISTS pq_retrait;
CREATE TEMP TABLE pq_retrait AS
SELECT DISTINCT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m
  JOIN atom a ON a.atom_id = m.atom_id
             AND a.insee_geofla LIKE '751%' AND a.atom_id NOT LIKE 'P%'
  JOIN pq_periode p ON m.periode && daterange(p.du, p.au, '[)')
 WHERE m.niveau = 'circo';

\echo ''
\echo '=== 1. Ce que la transcription donne ==='
SELECT l.periode, min(l.du) AS du, max(l.au) AS au, min(l.regime) AS regime,
       bool_or(l.infere) AS infere,
       count(DISTINCT l.unit_id) AS circos,
       count(DISTINCT l.quartier) AS quartiers,
       (SELECT count(*) FROM pq_coupe c WHERE c.periode = l.periode) AS coupes
  FROM pq_ligne l GROUP BY l.periode ORDER BY min(l.du);

\echo ''
\echo '=== 2. Ce que TRF-GIS posait, et qui sera retire ==='
SELECT extract(year FROM valid_from)::int AS depuis,
       extract(year FROM valid_to)::int   AS jusqu_a,
       count(*) AS rattachements, count(DISTINCT unit_id) AS unites
  FROM pq_retrait GROUP BY 1, 2 ORDER BY 1;

\echo ''
\echo '=== 3. Le compte, avant et apres ==='
SELECT p.periode, p.du,
       (SELECT count(DISTINCT r.unit_id) FROM pq_retrait r
         WHERE daterange(r.valid_from, r.valid_to, '[)')
               && daterange(p.du, p.au, '[)'))          AS trfgis,
       (SELECT count(DISTINCT l.unit_id) FROM pq_ligne l
         WHERE l.periode = p.periode)                   AS transcription
  FROM pq_periode p ORDER BY p.du;
-- TRF-GIS doit donner 20 partout sauf 1919-1928, ou il donne 3 comme la
-- transcription. C'est la concordance qui autorise le remplacement ailleurs.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS paris_1876_trace (
    quoi         text NOT NULL,
    cle          text NOT NULL,
    atom_id      text,
    unit_id      text,
    valid_from   date,
    valid_to     date,
    circo_serie  text,
    pose_le      timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- Rejeu : on remet d'abord ce qu'on avait retiré, puis on retire ce qu'on
-- avait posé. Sans quoi un second passage supprimerait les rattachements de
-- TRF-GIS une deuxième fois sans pouvoir les rendre.
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT t.atom_id, t.unit_id, 'circo', t.valid_from, t.valid_to
  FROM paris_1876_trace t WHERE t.quoi = 'retire'
ON CONFLICT DO NOTHING;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM paris_1876_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM paris_1876_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE paris_1876_trace;

-- --- retrait, integralement trace ------------------------------------------
INSERT INTO paris_1876_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, valid_from, valid_to
  FROM pq_retrait;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM pq_retrait r WHERE r.membership_id = m.membership_id);

-- --- pose ------------------------------------------------------------------
WITH u AS (
    SELECT DISTINCT unit_id, circo, segment, periode, regime, infere
      FROM pq_ligne
), ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT u.unit_id, 'circo', '75', '75-' || u.circo, u.regime, u.segment,
           'Paris ' || u.circo || 'e circonscription (' || u.periode || ')',
           u.infere
      FROM u
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO paris_1876_trace (quoi, cle, unit_id)
SELECT 'unit', unit_id, unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT l.unit_id, 'Paris ' || l.circo || 'e circonscription',
       l.du, l.au
  FROM pq_ligne l
 WHERE EXISTS (SELECT 1 FROM paris_1876_trace t
                WHERE t.quoi = 'unit' AND t.cle = l.unit_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT atom_id, unit_id, 'circo', du, au FROM pq_pose
    RETURNING membership_id, atom_id, unit_id
)
INSERT INTO paris_1876_trace (quoi, cle, atom_id, unit_id, circo_serie)
SELECT 'membership', i.membership_id::text, i.atom_id, i.unit_id,
       (SELECT min(p.periode) FROM pq_pose p WHERE p.unit_id = i.unit_id)
  FROM ins i;

ANALYZE membership;

\echo ''
\echo '=== 4. Bilan ==='
SELECT quoi, count(*) FROM paris_1876_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 5. Paris, de 1815 a 2012 ==='
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) AS atomes,
       count(DISTINCT m.unit_id) AS circos,
       string_agg(DISTINCT u.regime, ', ') AS regime
  FROM (VALUES ('1816-06-01'::date),('1850-06-01'),('1865-06-01'),
               ('1872-06-01'),('1878-06-01'),('1887-06-01'),('1895-06-01'),
               ('1900-06-01'),('1905-06-01'),('1922-06-01'),('1935-06-01'),
               ('1943-06-01'),('1950-06-01'),('1970-06-01'),('1990-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN atom a ON a.atom_id = m.atom_id AND a.insee_geofla LIKE '751%'
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
 WHERE a.atom_id IS NOT NULL OR m.atom_id IS NULL
 GROUP BY d ORDER BY d;
-- 1872 et 1887 doivent rester a 1 circonscription, en LISTE, sur 20 atomes :
-- ce sont les periodes ou TRF-GIS a raison et qu'on n'a pas touchees.
-- 1850 et 1943 doivent rester vides.

\echo ''
\echo '=== 6. Quartiers coupes, non poses ==='
SELECT c.periode, count(*) AS quartiers,
       string_agg(q.nom, ', ' ORDER BY q.nom) AS lesquels
  FROM pq_coupe c LEFT JOIN paris_quartier q ON q.quartier = c.quartier
 GROUP BY c.periode ORDER BY c.periode;

\echo ''
\echo '=== 7. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\echo ''
\echo '=== 8. Pour tout defaire ==='
\echo '    INSERT les lignes quoi=''retire'' de paris_1876_trace dans membership,'
\echo '    puis DELETE les quoi=''membership'' et les quoi=''unit''.'
\echo '    Le fichier le fait lui-meme au debut de chaque rejeu.'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 56
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 57 — ancien 57_paris_circo_1848.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e57
-- ============================================================================
-- paris.sql § 57 — 1848-1852 : le département EST la circonscription
--
--   psql -d histgis -v etape=57 -f sql/paris.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=57 -f sql/paris.sql
--
-- Ce que ce fichier corrige
-- -------------------------
-- `54` laissait 1848-1852 vide, et son en-tête parlait d'un trou : « aucune
-- division n'est transcrite ». **C'était mal dit.** L'atlas ne transcrit rien
-- parce qu'il n'y avait rien à transcrire.
--
-- Le gouvernement provisoire de 1848 rétablit le **scrutin majoritaire
-- plurinominal dans le cadre du département**. Les élections du 23 avril 1848
-- (Assemblée constituante) et des 13-14 mai 1849 (Assemblée législative) se
-- tiennent ainsi : le département forme une seule circonscription, avec autant
-- de sièges que de représentants à élire. **Il n'existe aucune circonscription
-- territoriale à l'intérieur de Paris entre 1848 et 1852.**
--
-- Sources : Wikipédia, « Élections législatives françaises de 1848 »,
-- « … de 1849 » et « Élections en France sous la Deuxième République ».
-- Vérifiables par URL publique, comme l'exige le projet.
--
-- Ce n'est donc pas une interpolation
-- -----------------------------------
-- Poser une unité unique sur les 48 quartiers n'invente rien : c'est énoncer
-- que le découpage était départemental. TRF-GIS fait exactement cela pour
-- 1870-1876 et 1885-1889, deux autres périodes de scrutin de liste, avec son
-- unité « Seine » — et la base l'accepte sans broncher depuis le début.
--
-- **La distinction vaut d'être retenue** : un trou de source et une absence
-- d'objet se ressemblent sur une carte, et ne se traitent pas pareil. Celui-ci
-- se comble, celui de 1941-1945 ne se comble pas — il n'y a pas eu d'élection.
--
-- Une limite déclarée
-- -------------------
-- La circonscription est le département de la SEINE, qui déborde largement
-- Paris : elle comprend les communes de la banlieue. Nous ne posons que sa
-- part parisienne, faute d'atomes pour le reste avant 1870. L'unité porte donc
-- un nom qui le dit, et sa géométrie n'est pas celle de la circonscription
-- réelle mais de ce que nous en connaissons.
--
-- Réversible : `paris_1848_trace`.
-- Prérequis : `paris.sql § 54` joué — il crée les atomes `PV01`…`PV48`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set debut '1848-01-01'
\set fin   '1852-01-01'
\set unite 'L7501@1848'

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = 'PV01') THEN
        RAISE EXCEPTION E'Atomes PV01…PV48 absents.\n'
            '  psql -d histgis -1 -v appliquer=1 -v src=circo/paris_circo_1815.csv'
            ' -v etape=54 -f sql/paris.sql';
    END IF;
END $$;

\echo ''
\echo '=== 1. La periode est-elle bien vide ? ==='
SELECT count(*) AS rattachements_parisiens
  FROM membership m
  JOIN atom a ON a.atom_id = m.atom_id AND a.atom_id LIKE 'PV%'
 WHERE m.niveau = 'circo'
   AND m.periode && daterange(:'debut', :'fin', '[)');
-- Attendu : 0. Sinon `54` a deja pose quelque chose et il faut comprendre quoi.

\echo ''
\echo '=== 2. Combien d''atomes vont etre rattaches ==='
SELECT count(*) AS quartiers FROM atom WHERE atom_id LIKE 'PV%';
-- Attendu : 48.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS paris_1848_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- Effacer sa trace AVANT de juger : la leçon de `55`, dont le garde-fou se
-- prenait lui-même pour la donnée qu'il devait protéger.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM paris_1848_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM paris_1848_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE paris_1848_trace;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    VALUES (:'unite', 'circo', '75', '75-00', 'liste', 1848,
            'Seine — scrutin de liste départemental (part parisienne)', false)
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO paris_1848_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT :'unite', 'Seine — scrutin de liste départemental',
       :'debut'::date, :'fin'::date
 WHERE EXISTS (SELECT 1 FROM paris_1848_trace t
                WHERE t.quoi = 'unit' AND t.cle = :'unite');

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT a.atom_id, :'unite', 'circo', :'debut'::date, :'fin'::date
      FROM atom a WHERE a.atom_id LIKE 'PV%'
    RETURNING membership_id
)
INSERT INTO paris_1848_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Pose ==='
SELECT quoi, count(*) FROM paris_1848_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 1 unite, 48 rattachements.

\echo ''
\echo '=== 4. Paris de 1815 a 1863 : la chaine est-elle continue ? ==='
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) AS quartiers,
       count(DISTINCT m.unit_id) AS circos,
       string_agg(DISTINCT u.regime, ', ') AS regime
  FROM (VALUES ('1816-06-01'::date),('1825-06-01'),('1840-06-01'),
               ('1849-06-01'),('1850-06-01'),('1855-06-01'),
               ('1860-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN atom a ON a.atom_id = m.atom_id AND a.atom_id LIKE 'PV%'
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
 WHERE a.atom_id IS NOT NULL OR m.atom_id IS NULL
 GROUP BY d ORDER BY d;
-- 1849 et 1850 doivent desormais donner 48 quartiers, 1 circonscription,
-- regime LISTE. Plus aucun trou entre 1815 et 1863.

\echo ''
\echo '=== 5. Pour tout defaire ==='
\echo '    DELETE membership puis unit, via paris_1848_trace.'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 57
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 101 — ancien 101_paris_fractions_quartier.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e101
-- ============================================================================
-- histgis — paris.sql § 101 : les quartiers de Paris coupés
--                                              entre deux circonscriptions
--
--   psql -d histgis -v etape=101 -f sql/paris.sql          (à blanc)
--   psql -d histgis -1 -v appliquer=1 -v etape=101 -f sql/paris.sql
--
-- À JOUER APRÈS `52`-`57` (atomes `PQ01`…`PQ80`, unités de circonscription) ET
-- AVANT `98` : les ancres de `98` référencent les fractions posées ici.
--
-- CE QUE CE FICHIER COMBLE
-- ========================
-- `52`, `55` et `56` posent les quartiers ENTIERS et se contentent de nommer
-- ceux qu'une circonscription coupe (« Quartiers coupés, non posés ») : un
-- quartier cité dans deux circonscriptions n'a aucun rattachement pendant ce
-- régime, et manque à la carte. L'atlas donne pourtant les rues de partage.
--
-- Décision d'Adrien, 3 octobre 2026 : des FRACTIONS DE QUARTIER, découpées par
-- `98` comme les villes multicantonales. Ce fichier pose donc, pour chaque
-- côté d'une ligne de partage :
--
--   * un atome-fraction `PQnn#<côté>` — `cassini` = `PQnn`, le quartier-mère ;
--     `insee_geofla` = l'arrondissement, comme la mère ;
--   * sa géométrie : celle du quartier ENTIER, `partagee = true`. Comme pour
--     les villes, aucun polygone de fraction n'est stocké : la ligne est dans
--     `cartes/coupes_ville.csv` (clé `PQnn`), et `carte_coupe_ville()` découpe
--     au tirage ;
--   * ses rattachements de niveau `circo`, un par division électorale.
--
-- UNE FRACTION EST UN SOL, PAS UN RÉGIME. Le boulevard Voltaire coupe le 11e
-- de 1889 à 1919 puis de 1928 à 1940 : les deux côtés gardent le même atome
-- sur sept divisions, seul le rattachement change. Deux lignes différentes
-- dans le même quartier (la Muette en 1958 et en 1986) font quatre fractions.
--
-- LA VÉRITÉ EST DANS `circo/paris_fractions_quartier.csv`
-- =======================================================
--   atom_id, quartier, unit_id, valid_from, valid_to
-- Les unités existent déjà (`52`, `55`, `56`) ; ce fichier n'en crée aucune et
-- refuse une unité inconnue.
--
-- CE QUE CE FICHIER NE FAIT PAS
-- =============================
--   * il ne corrige pas les numéros de circonscription que le plan de l'atlas
--     contredit (11e de 1889 à 1919 : XI2 et XI3 y sont nommées 1/11 et 2/11 ;
--     1928-1940 est réglé par la loi de 1927, `circo/paris_loi_1927.csv`) :
--     les fractions vont aux unités de la transcription, voir
--     `cartes/a_inscrire_en_base.md`, section Paris ;
--   * il ne pose pas les quartiers dont le partage n'est pas établi : Épinettes en
--     1958-1986 (entier dans la 24e selon le plan, cité deux fois par la
--     transcription). Javel et Grandes-Carrières en 1986 : tranchés par la loi
--     86-1197 le 23 décembre 2026 (PQ60#86N/S, PQ69#86N/S).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' 101 — Paris : les fractions de quartier'
\echo '============================================================'

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = 'PQ01') THEN
        RAISE EXCEPTION 'PRÉREQUIS : atomes PQ01…PQ80 absents — jouer sql/paris.sql § 52.';
    END IF;
END $$;

CREATE TEMP TABLE csv_fq (atom_id text, quartier int, unit_id text,
                          valid_from date, valid_to date);
\copy csv_fq FROM 'circo/paris_fractions_quartier.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 1. Ce que le CSV demande'
SELECT count(DISTINCT atom_id) fractions, count(DISTINCT quartier) quartiers,
       count(*) appartenances, min(valid_from) du, max(valid_to) au
  FROM csv_fq;

\echo ''
\echo '-- 2. Refus : unité inconnue, fraction mal nommée (attendu : 0 ligne)'
SELECT f.atom_id, f.unit_id,
       CASE WHEN u.unit_id IS NULL THEN 'unité de circonscription inconnue'
            ELSE 'atom_id ne commence pas par le quartier' END motif
  FROM csv_fq f
  LEFT JOIN unit u ON u.unit_id = f.unit_id AND u.niveau = 'circo'
 WHERE u.unit_id IS NULL
    OR split_part(f.atom_id, '#', 1) <> 'PQ' || lpad(f.quartier::text, 2, '0');

\echo ''
\echo '-- 3. Le quartier-mère a-t-il déjà une circonscription pendant la période ?'
\echo '--    (attendu : 0 ligne — sinon la mère et ses fractions se superposent)'
SELECT DISTINCT f.atom_id, m.atom_id mere, m.unit_id, m.valid_from, m.valid_to
  FROM csv_fq f
  JOIN membership m ON m.atom_id = 'PQ' || lpad(f.quartier::text, 2, '0')
                   AND m.niveau = 'circo'
                   AND m.periode && daterange(f.valid_from, f.valid_to, '[)')
 ORDER BY 1, 4;

\if :{?appliquer}

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM csv_fq f
                 LEFT JOIN unit u ON u.unit_id = f.unit_id AND u.niveau = 'circo'
                WHERE u.unit_id IS NULL
                   OR split_part(f.atom_id, '#', 1) <> 'PQ' || lpad(f.quartier::text, 2, '0')) THEN
        RAISE EXCEPTION 'REFUS : voir la recette 2.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Défaire le passage précédent. Retirer l'atome emporte sa géométrie, ses
--    rattachements et ses ancres (ON DELETE CASCADE) : rejouer `98` ensuite.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p101_trace (
    quoi text NOT NULL,           -- 'atom'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM atom a USING p101_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p101_trace WHERE quoi = 'atom';

-- ---------------------------------------------------------------------------
-- 5. Poser : atomes, géométrie partagée, rattachements
-- ---------------------------------------------------------------------------
INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT DISTINCT f.atom_id, m.atom_id, true, m.insee_geofla
  FROM csv_fq f JOIN atom m ON m.atom_id = 'PQ' || lpad(f.quartier::text, 2, '0');
INSERT INTO p101_trace (quoi, cle) SELECT DISTINCT 'atom', atom_id FROM csv_fq;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT DISTINCT ON (f.atom_id) f.atom_id, g.geom, g.source, true
  FROM csv_fq f JOIN atom_geom g ON g.atom_id = 'PQ' || lpad(f.quartier::text, 2, '0');

INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM csv_fq;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;

\echo ''
\echo '-- 6. Posé'
SELECT count(*) FILTER (WHERE true) atomes,
       (SELECT count(*) FROM membership m JOIN p101_trace t ON t.cle = m.atom_id) appartenances
  FROM p101_trace WHERE quoi = 'atom';

\echo ''
\echo '=== 101 appliqué. Rejouer 98 (les ancres des fractions sont tombées avec elles). ==='
\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 101
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 103 — ancien 103_paris_cantons_1941_1998.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e103
-- ============================================================================
-- histgis — paris.sql § 103 : les cantons de Paris portés par
--                                              ses QUARTIERS, 1941-2012
--
--   psql -d histgis -v etape=103 -f sql/paris.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=103 -f sql/paris.sql
--
-- À blanc, tout se joue dans une transaction annulée à la fin : les recettes
-- montrent l'état d'après, la base n'est pas touchée.
--
-- DEUX TRAMES SUR LE MÊME SOL
-- ===========================
-- Paris a deux jeux d'atomes : les 20 arrondissements (762xx), qui portent les
-- cantons, et les quartiers (PQ…), qui portent les circonscriptions. Quand les
-- deux sont vivants à la même date, `carte_partition_atome` — qui ne connaît
-- pas les niveaux — partage le sol entre eux face par face. Mesuré sur
-- l'export du 3 octobre 2026 à 18 h 30 : le 17e arrondissement tombe à
-- 1,36 km² dès 1958, le 15e à 2,48 et le 18e à 1,91 dès 1986, et la carte
-- montre deux dessins de Paris qui ne coïncident pas. C'était déjà le cas de
-- 1999 à 2011 (cantons de 1999 par arrondissement, circos de 1986 par
-- quartier), et la première version de ce fichier, qui donnait les cantons de
-- 1941-1998 aux arrondissements, l'avait étendu à 1941-1998.
--
-- LA RÈGLE : UNE SEULE TRAME À LA FOIS
-- ====================================
-- De 1941 jusqu'à la fin des circonscriptions par quartier (2012), le canton
-- est porté par les QUARTIERS : chaque quartier reçoit le canton de son
-- arrondissement (même code INSEE), sur les périodes où il est rattaché à une
-- circonscription — et de 1941 à 1945, où il n'y a pas de circonscription,
-- les quartiers de 1945 le reçoivent depuis le 1er janvier 1941. Les
-- rattachements cantonaux des arrondissements sur cette fenêtre (ceux de 1999)
-- sont reportés à la fin de la fenêtre. Rien n'est perdu : le canton d'un
-- arrondissement est l'union de ses quartiers.
--
-- Le canton lui-même est l'accord des deux bouts : l'unité de 1940 et celle de
-- 1999 sont la même (7515 « Paris-01 » / « Paris 1er canton »…). Un
-- arrondissement dont les deux bouts diffèrent n'est pas traité (recette 1).
--
-- 1876-1940 n'est pas touché : les quartiers y sont entiers, et le partage
-- n'y a rien coupé.
--
-- Réversible et rejouable : `paris_cantons_trace` (rattachements posés, y
-- compris ceux de la première version) et `paris_cantons_modif` (rattachements
-- d'arrondissement raccourcis ou retirés, avec leurs bornes d'origine).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\else
BEGIN;
\endif

CREATE TABLE IF NOT EXISTS paris_cantons_trace (
    membership_id bigint PRIMARY KEY,
    pose_le timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS paris_cantons_modif (
    membership_id bigint PRIMARY KEY,
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    retire     boolean NOT NULL,
    pose_le    timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent (première ou seconde version)
-- ---------------------------------------------------------------------------
DELETE FROM membership m USING paris_cantons_trace t WHERE t.membership_id = m.membership_id;
UPDATE membership m SET valid_from = t.valid_from, valid_to = t.valid_to
  FROM paris_cantons_modif t
 WHERE t.membership_id = m.membership_id AND NOT t.retire;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM paris_cantons_modif WHERE retire;
TRUNCATE paris_cantons_trace, paris_cantons_modif;

-- ---------------------------------------------------------------------------
-- 1. Les arrondissements, leur canton aux deux bouts
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t103_arr, t103_pq, t103_per, t103_fin;

CREATE TEMP TABLE t103_arr AS
SELECT a.atom_id, a.insee_geofla AS insee,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = a.atom_id
          AND m.niveau = 'canton' AND m.periode @> DATE '1940-06-01')       AS u_1940,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = a.atom_id
          AND m.niveau = 'canton' AND m.valid_from >= DATE '1941-01-01'
        ORDER BY m.valid_from LIMIT 1)                                       AS u_apres
FROM   atom a
WHERE  a.insee_geofla ~ '^751(0[1-9]|1[0-9]|20)$'
  AND  a.atom_id NOT LIKE 'P%' AND NOT a.fraction;

\echo ''
\echo '=== 1. Les arrondissements : canton en 1940 et après 1941 ==='
SELECT insee, atom_id, u_1940, u_apres,
       CASE WHEN u_1940 = u_apres THEN 'accord' ELSE 'NON TRAITÉ' END AS verdict
FROM   t103_arr ORDER BY insee;
-- Attendu : 20 lignes « accord ».

-- ---------------------------------------------------------------------------
-- 2. Les quartiers et leurs périodes de canton
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t103_pq AS
SELECT q.atom_id, r.insee, r.u_1940 AS unit_id
FROM   atom q
JOIN   t103_arr r ON r.insee = q.insee_geofla AND r.u_1940 = r.u_apres
WHERE  q.atom_id LIKE 'PQ%';

CREATE TEMP TABLE t103_per AS
-- les périodes de circonscription, à partir de 1941
SELECT p.atom_id, p.insee, p.unit_id,
       greatest(m.valid_from, DATE '1941-01-01') AS du, m.valid_to AS au
FROM   t103_pq p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
WHERE  m.valid_to > DATE '1941-01-01'
UNION ALL
-- 1941-1945 : les quartiers de 1945, depuis le 1er janvier 1941
SELECT p.atom_id, p.insee, p.unit_id, DATE '1941-01-01', min(m.valid_from)
FROM   t103_pq p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
WHERE  m.valid_from >= DATE '1941-01-01'
GROUP  BY p.atom_id, p.insee, p.unit_id
HAVING min(m.valid_from) < DATE '1946-06-01' AND min(m.valid_from) > DATE '1941-01-01';

-- La fin de la fenêtre, arrondissement par arrondissement.
CREATE TEMP TABLE t103_fin AS
SELECT insee, max(au) AS fin FROM t103_per GROUP BY insee;

\echo ''
\echo '=== 2. Couverture par les quartiers, arrondissement par arrondissement ==='
WITH j AS (
    SELECT d::date AS d FROM generate_series(DATE '1941-06-01', DATE '2011-06-01', interval '1 year') d
)
SELECT f.insee, min(p.du) AS du, f.fin AS au, count(DISTINCT p.atom_id) AS quartiers,
       (SELECT string_agg(extract(year FROM j.d)::text, ' ')
          FROM j WHERE j.d < f.fin
           AND NOT EXISTS (SELECT 1 FROM t103_per x WHERE x.insee = f.insee
                            AND j.d >= x.du AND j.d < x.au)) AS annees_sans_quartier
FROM   t103_fin f JOIN t103_per p USING (insee)
GROUP  BY f.insee, f.fin ORDER BY f.insee;
-- Attendu : 20 lignes, de 1941 à 2012, `annees_sans_quartier` vide. Une année
-- listée serait une année où l'arrondissement n'aurait plus de canton du tout.

-- ---------------------------------------------------------------------------
-- 3. Poser
-- ---------------------------------------------------------------------------
-- Les rattachements cantonaux des arrondissements dans la fenêtre : raccourcis
-- s'ils la dépassent, retirés s'ils y tiennent.
INSERT INTO paris_cantons_modif (membership_id, atom_id, unit_id, valid_from, valid_to, retire)
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to, m.valid_to <= f.fin
FROM   membership m
JOIN   t103_arr r ON r.atom_id = m.atom_id AND r.u_1940 = r.u_apres
JOIN   t103_fin f ON f.insee = r.insee
WHERE  m.niveau = 'canton'
  AND  m.valid_from >= DATE '1941-01-01' AND m.valid_from < f.fin;

DELETE FROM membership m USING paris_cantons_modif t
 WHERE t.membership_id = m.membership_id AND t.retire;
UPDATE membership m SET valid_from = f.fin
  FROM paris_cantons_modif t
  JOIN t103_arr r ON r.atom_id = t.atom_id
  JOIN t103_fin f ON f.insee = r.insee
 WHERE t.membership_id = m.membership_id AND NOT t.retire;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t103_per WHERE du < au
    RETURNING membership_id
)
INSERT INTO paris_cantons_trace (membership_id) SELECT membership_id FROM ins;

\echo ''
\echo '=== 3. Posé ==='
SELECT (SELECT count(*) FROM paris_cantons_trace)                       AS cantons_de_quartier,
       (SELECT count(*) FROM paris_cantons_modif WHERE retire)          AS arrondissements_retires,
       (SELECT count(*) FROM paris_cantons_modif WHERE NOT retire)      AS arrondissements_raccourcis;

\echo ''
\echo '=== 4. Recette : à ces dates, une seule trame vivante à Paris ? ==='
SELECT d::date AS date,
       count(DISTINCT m.atom_id) FILTER (WHERE m.atom_id LIKE 'PQ%')     AS quartiers_vivants,
       count(DISTINCT m.atom_id) FILTER (WHERE m.atom_id NOT LIKE 'P%')  AS arrondissements_vivants
FROM   unnest(ARRAY['1942-06-01','1950-06-01','1960-06-01','1990-06-01',
                    '2005-06-01','2013-06-01']::date[]) d
JOIN   membership m ON m.periode @> d::date
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla ~ '^751'
GROUP  BY d ORDER BY d;
-- Attendu : arrondissements_vivants = 0 de 1942 à 2005, quartiers = 0 en 2013.

\if :{?appliquer}
ANALYZE membership;
\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte'
\else
ROLLBACK;
\echo ''
\echo '=== Tourné à blanc (transaction annulée) — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 103
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 118 — ancien 118_paris_bois_1925_1929.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e118
-- ============================================================================
-- histgis — paris.sql § 118 : les bois de Boulogne et de
--                                          Vincennes hors de Paris jusqu'aux
--                                          décrets de 1925 et 1929
--
--   psql -d histgis -v etape=118 -f sql/paris.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=118 -f sql/paris.sql
--   psql -d histgis -1 -v defaire=1   -v etape=118 -f sql/paris.sql
--
-- LE DÉFAUT
-- =========
-- De 1863 à 1929, la carte dessine Paris sur les 80 quartiers d'IRIS, qui
-- sont ceux d'AUJOURD'HUI : bois compris. Mesuré au 1900-06-01 sur
-- `carte_partition_atome` : PQ45, PQ46 (Bel-Air, Picpus) portent 10,06 km² du
-- bois de Vincennes, PQ61, PQ62, PQ63 (Auteuil, Muette, Porte-Dauphine)
-- 8,80 km² du bois de Boulogne. La 2/12e circonscription de 1900 fait
-- 13,23 km², la 1/16e 11,88.
--
-- Or la loi de 1859 arrête Paris au pied du glacis de l'enceinte. Les deux
-- bois sont propriété de la Ville (1852 et 1860), pas son territoire : ils
-- restent aux communes riveraines jusqu'aux décrets d'annexion —
--
--     bois de Boulogne, part de Boulogne    décret du 3 avril 1925 (JO du 5)
--     bois de Boulogne, part de Neuilly     décret du 18 avril 1929 (JO du 19)
--     bois de Vincennes, sept communes      décrets du 18 avril 1929, un par
--                                           commune (JO du 19)
--
-- Sources : notices « Bois de Boulogne » et « Bois de Vincennes » de
-- Wikipédia, recoupées pour 1925 par les notices de voies des Archives
-- nationales (« territoire de Boulogne-Billancourt annexé à Paris par décret
-- du 3 avril 1925 »). Les JO de 1925 et 1929 ne sont pas dans `sources/JORF/` : les
-- deux dates sont à confronter au texte.
--
-- ANR ne le voit pas non plus : il retire le bois aux communes dès 1860 et
-- le donne au Paris agrandi (atome 26207, sans polygone). `102` le leur rend
-- sur [1860,1863) ; ce fichier prolonge jusqu'au décret.
--
-- CE QUE CE FICHIER FAIT
-- ======================
--   bois       = ∪ des cinq IRIS « Bois de Boulogne 1-3 », « Bois de
--                Vincennes 1-2 » (`iris_paris`)
--   part(A)    = polygone ANR de A au 1859-06-01 ∩ bois, morceaux ≥ 1 ha
--
-- Le 1859-06-01 et non une date antérieure : ANR y porte déjà la
-- redistribution de 1860 — la part de Passy et d'Auteuil hors de l'enceinte
-- passe à Boulogne, celle de Bercy à Charenton (l'écart d'un an d'ANR,
-- `JOURNAL` du 2 octobre). Ce qu'ANR laisse alors aux annexées dans l'IRIS
-- du bois (~0,74 km² : Passy, Auteuil, Bercy) est intra-muros — la zone des
-- fortifications que l'IRIS range avec le bois — et RESTE à Paris.
--
--   commune A, [1863, décret(A))  : polygone ANR ∪ part(A)
--   quartier Q, [1863, 1925-04-03) : Q − ∪ toutes les parts
--   quartier Q, [1925-04-03, 1929-04-18) : Q − ∪ parts de 1929
--
-- Les quartiers `PQnn` n'ont pas de fenêtre ANR : ils tombent sur leur repli
-- (`atom_geom`, le quartier d'IRIS). Ils reçoivent ici des fenêtres datées,
-- source `iris-bois_118`. Ce sont des fractions : `84` ne leur applique pas la
-- règle du dernier polygone ANR (`gc`), et après 1929 ils retombent sur le
-- quartier entier. Les arrondissements-cantons 76219 et 76223 ne sont pas
-- touchés : ils ne gagnent déjà aucune face contre les quartiers, et le sol
-- du bois, réclamé par une commune datée, ne leur reviendra pas.
--
-- CE QUI N'EST PAS FAIT
-- =====================
-- La zone non aedificandi, annexée commune par commune de 1925 à 1930, reste
-- à Paris dès 1863 : la trame IRIS ne la sépare pas. Seuls les deux bois ont
-- un IRIS à eux.
--
-- ORDRE ET RÉVERSIBILITÉ
-- ======================
-- Après `102`, dont il recoupe les fenêtres [1863,…). `p118_trace` garde les
-- fenêtres d'origine et les fenêtres posées. Rejouer `102` demande de défaire
-- `118` d'abord (`-v defaire=1`), puis de le rejouer : `102` réinsérerait
-- sinon des fenêtres qui chevauchent celles-ci, et la contrainte d'exclusion
-- le refuserait.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p118_trace (
    quoi     text      NOT NULL CHECK (quoi IN ('origine', 'pose')),
    atom_id  text      NOT NULL,
    periode  daterange NOT NULL,
    geom     geometry(MultiPolygon, 2154),
    poly_id  text,
    pseudo_t boolean,
    source   text,
    pose_le  timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, atom_id, periode)
);

\if :{?defaire}

DELETE FROM atom_geom_anr g
 USING p118_trace t
 WHERE t.quoi = 'pose' AND t.atom_id = g.atom_id AND t.periode = g.periode;
INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT atom_id, periode, geom, poly_id, pseudo_t, source
FROM   p118_trace WHERE quoi = 'origine';
TRUNCATE p118_trace;
\echo '=== 118 défait ==='

\else

DO $$
BEGIN
    IF to_regclass('histgis.iris_paris') IS NULL
       OR (SELECT count(*) FROM histgis.iris_paris WHERE nom_iris LIKE 'Bois de %') <> 5 THEN
        RAISE EXCEPTION 'iris_paris doit porter les cinq IRIS des bois (circo/paris_quartiers.py)';
    END IF;
    IF to_regclass('histgis.lambeaux_1860_trace') IS NULL
       OR NOT EXISTS (SELECT 1 FROM histgis.lambeaux_1860_trace) THEN
        RAISE EXCEPTION 'Jouer 102 d''abord : 118 recoupe ses fenêtres [1863,…).';
    END IF;
END $$;

-- L'état de départ : celui d'avant `118`.
DROP TABLE IF EXISTS t118_anr, t118_decret, t118_bois, t118_part, t118_coupe, t118_quartier;
CREATE TEMP TABLE t118_anr AS
SELECT g.atom_id, g.periode, g.geom, g.poly_id, g.pseudo_t, g.source
FROM   atom_geom_anr g
WHERE  NOT EXISTS (SELECT 1 FROM p118_trace t
                   WHERE t.quoi = 'pose' AND t.atom_id = g.atom_id AND t.periode = g.periode)
UNION ALL
SELECT atom_id, periode, geom, poly_id, pseudo_t, source
FROM   p118_trace WHERE quoi = 'origine';
CREATE INDEX ON t118_anr USING gist (geom);
CREATE INDEX ON t118_anr (atom_id);

CREATE TEMP TABLE t118_decret (insee text PRIMARY KEY, decret date, texte text);
INSERT INTO t118_decret VALUES
    ('92012', '1925-04-03', 'bois de Boulogne, décret du 3 avril 1925'),
    ('92051', '1929-04-18', 'bois de Boulogne, décret du 18 avril 1929'),
    ('94018', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94033', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94042', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94052', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94067', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94069', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929'),
    ('94080', '1929-04-18', 'bois de Vincennes, décret du 18 avril 1929');

CREATE TEMP TABLE t118_bois AS
SELECT ST_UnaryUnion(ST_Collect(geom)) AS geom
FROM   iris_paris WHERE nom_iris LIKE 'Bois de %';

CREATE TEMP TABLE t118_part AS
WITH brut AS (
    SELECT a.atom_id, a.insee_geofla::text AS insee, d.decret,
           ST_CollectionExtract(ST_MakeValid(ST_Intersection(g.geom, b.geom)), 3) AS g
    FROM   atom a
    JOIN   t118_decret d ON d.insee = a.insee_geofla::text
    JOIN   t118_anr g ON g.atom_id = a.atom_id AND g.periode @> DATE '1859-06-01'
    CROSS  JOIN t118_bois b
    WHERE  NOT a.fraction
)
SELECT b.atom_id, b.insee, b.decret,
       (SELECT ST_Multi(ST_Union(x.geom)) FROM ST_Dump(b.g) x
         WHERE ST_Area(x.geom) >= 10000) AS geom
FROM   brut b;
DELETE FROM t118_part WHERE geom IS NULL OR ST_IsEmpty(geom);

DO $$
DECLARE r record;
BEGIN
    -- Deux communes ne se disputent pas le même sol.
    FOR r IN SELECT p.atom_id a, q.atom_id b,
                    ST_Area(ST_Intersection(p.geom, q.geom)) m2
             FROM t118_part p JOIN t118_part q ON p.atom_id < q.atom_id
             WHERE ST_Area(ST_Intersection(p.geom, q.geom)) > 10000
    LOOP
        RAISE EXCEPTION 'parts de % et % se recouvrent (% m²)', r.a, r.b, round(r.m2);
    END LOOP;
    -- Aucune autre commune survivante n'a de sol dans les bois en 1859.
    FOR r IN SELECT a.atom_id, a.insee_geofla,
                    ST_Area(ST_Intersection(g.geom, b.geom)) m2
             FROM t118_anr g JOIN atom a USING (atom_id) CROSS JOIN t118_bois b
             WHERE g.periode @> DATE '1859-06-01'
               AND NOT a.fraction
               AND a.insee_geofla::text NOT IN (SELECT insee FROM t118_decret)
               AND EXISTS (SELECT 1 FROM t118_anr s WHERE s.atom_id = a.atom_id
                                                     AND s.periode @> DATE '1900-06-01')
               AND ST_Intersects(g.geom, b.geom)
               AND ST_Area(ST_Intersection(g.geom, b.geom)) > 10000
    LOOP
        RAISE EXCEPTION 'commune survivante hors liste dans les bois : % (%), % m²',
                        r.atom_id, r.insee_geofla, round(r.m2);
    END LOOP;
END $$;

-- Les fenêtres des communes, coupées en 1863 et au décret.
CREATE TEMP TABLE t118_coupe AS
WITH r AS (
    SELECT g.*, p.geom AS g_part, p.decret
    FROM   t118_anr g JOIN t118_part p USING (atom_id)
    WHERE  g.periode && daterange('1863-01-01', p.decret, '[)')
)
SELECT atom_id, periode * daterange(NULL, '1863-01-01', '[)') AS periode,
       geom, poly_id, pseudo_t, source
FROM r WHERE lower(periode) < DATE '1863-01-01'
UNION ALL
SELECT atom_id, periode * daterange('1863-01-01', decret, '[)'),
       ST_Multi(ST_CollectionExtract(ST_MakeValid(ST_Union(geom, g_part)), 3)),
       poly_id, pseudo_t, source || '+bois_118'
FROM r
UNION ALL
SELECT atom_id, periode * daterange(decret, NULL, '[)'),
       geom, poly_id, pseudo_t, source
FROM r WHERE upper(periode) IS NULL OR upper(periode) > decret;

-- Les quartiers de Paris, privés des parts tant qu'elles ne sont pas annexées.
CREATE TEMP TABLE t118_quartier AS
WITH q AS (
    SELECT a.atom_id, ag.geom
    FROM   atom a JOIN atom_geom ag USING (atom_id)
    WHERE  a.atom_id ~ '^PQ[0-9]{2}$'
      AND  EXISTS (SELECT 1 FROM t118_part p
                    WHERE ST_Intersects(p.geom, ag.geom)
                      AND ST_Area(ST_Intersection(p.geom, ag.geom)) > 10000)
), t AS (
    SELECT DATE '1863-01-01' AS debut, DATE '1925-04-03' AS fin
    UNION ALL SELECT DATE '1925-04-03', DATE '1929-04-18'
), d AS (
    SELECT q.atom_id, daterange(t.debut, t.fin, '[)') AS periode, q.geom,
           ST_CollectionExtract(ST_MakeValid(ST_Difference(q.geom,
               (SELECT ST_UnaryUnion(ST_Collect(p.geom)) FROM t118_part p
                 WHERE p.decret > t.debut))), 3) AS g
    FROM q CROSS JOIN t
)
SELECT atom_id, periode, ST_Multi(g) AS geom, atom_id AS poly_id,
       false AS pseudo_t, 'iris-bois_118' AS source
FROM   d
WHERE  ST_Area(geom) - ST_Area(g) > 10000;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t118_anr g JOIN t118_quartier q USING (atom_id)
                WHERE g.periode && q.periode) THEN
        RAISE EXCEPTION 'un quartier a déjà une fenêtre ANR sur 1863-1929 : à instruire';
    END IF;
END $$;

\echo ''
\echo '=== 1. Les parts rendues aux communes ==='
SELECT p.atom_id, p.insee, coalesce(n.nom, '?') AS nom, p.decret,
       round((ST_Area(p.geom) / 1e4)::numeric, 1) AS ha,
       ST_NumGeometries(p.geom) AS morceaux
FROM   t118_part p LEFT JOIN noms_geofla n ON n.insee = p.insee
ORDER  BY p.decret, ST_Area(p.geom) DESC;
SELECT round((sum(ST_Area(geom)) / 1e6)::numeric, 2) AS km2_rendus,
       round((ST_Area((SELECT geom FROM t118_bois)) / 1e6)::numeric, 2) AS km2_iris_bois
FROM   t118_part;
-- Attendu : Boulogne ~555 ha, Neuilly ~280 ; Vincennes, Saint-Maurice,
-- Fontenay ~200 chacune, Nogent ~140, Saint-Mandé ~110, Charenton ~85 ;
-- Joinville absente. ~18,1 km² sur 18,86 : le reste est intra-muros.

\echo ''
\echo '=== 2. Les fenêtres des communes ==='
SELECT atom_id, periode, source, round((ST_Area(geom) / 1e4)::numeric, 1) AS ha
FROM   t118_coupe ORDER BY atom_id, lower(periode);

\echo ''
\echo '=== 3. Les quartiers de Paris ==='
SELECT q.atom_id, q.periode, round((ST_Area(ag.geom) / 1e4)::numeric, 1) AS ha_iris,
       round((ST_Area(q.geom) / 1e4)::numeric, 1) AS ha_pose
FROM   t118_quartier q JOIN atom_geom ag USING (atom_id)
ORDER  BY q.atom_id, lower(q.periode);

\if :{?appliquer}

DELETE FROM atom_geom_anr g
 USING p118_trace t
 WHERE t.quoi = 'pose' AND t.atom_id = g.atom_id AND t.periode = g.periode;
INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT atom_id, periode, geom, poly_id, pseudo_t, source
FROM   p118_trace WHERE quoi = 'origine';
TRUNCATE p118_trace;

INSERT INTO p118_trace (quoi, atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT DISTINCT 'origine', g.atom_id, g.periode, g.geom, g.poly_id, g.pseudo_t, g.source
FROM   atom_geom_anr g
JOIN   t118_part p USING (atom_id)
WHERE  g.periode && daterange('1863-01-01', p.decret, '[)');

DELETE FROM atom_geom_anr g
 USING p118_trace t
 WHERE t.quoi = 'origine' AND t.atom_id = g.atom_id AND t.periode = g.periode;

INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT atom_id, periode, geom::geometry(MultiPolygon, 2154), poly_id, pseudo_t, source
FROM   t118_coupe
UNION ALL
SELECT atom_id, periode, geom::geometry(MultiPolygon, 2154), poly_id, pseudo_t, source
FROM   t118_quartier;

INSERT INTO p118_trace (quoi, atom_id, periode)
SELECT 'pose', atom_id, periode FROM t118_coupe
UNION ALL
SELECT 'pose', atom_id, periode FROM t118_quartier;

ANALYZE atom_geom_anr;

\echo ''
\echo '=== 4. Posé ==='
SELECT quoi, count(*) FROM p118_trace GROUP BY quoi;

\echo ''
\echo '=== 5. Recette : la carte de la Seine avant, entre et après les décrets ==='
CREATE TEMP TABLE t118_recette AS
SELECT d, c.atom_id, c.geom
FROM   unnest(ARRAY[DATE '1900-06-01', DATE '1927-06-01', DATE '1930-06-01']) d
CROSS  JOIN LATERAL carte_partition_atome(d, '75') c
WHERE  c.dedans;
SELECT d,
       round((sum(ST_Area(geom)) FILTER (WHERE atom_id LIKE 'PQ%') / 1e6)::numeric, 2)      AS km2_paris,
       round((sum(ST_Area(geom)) / 1e6)::numeric, 2)                                         AS km2_seine,
       round((sum(ST_Area(ST_Intersection(geom, (SELECT geom FROM t118_bois))))
              FILTER (WHERE atom_id NOT LIKE 'PQ%') / 1e6)::numeric, 2)                       AS km2_bois_hors_paris
FROM   t118_recette GROUP BY d ORDER BY d;
-- `PQ%` et non `^PQnn$` : les fractions de quartier (PQ42#V-NE…) vivent à
-- certaines dates et pas à d'autres, et les oublier fait varier Paris de
-- plusieurs km² sans rapport avec les bois.
-- Attendu : Paris ~87,3 / ~92,9 / ~105,4 km² ; la Seine inchangée (479,64) ;
-- bois hors de Paris ~18,1 / ~12,6 / 0.

SELECT r.atom_id,
       round((max(ST_Area(r.geom)) FILTER (WHERE r.d = '1900-06-01') / 1e4)::numeric, 1) AS ha_1900,
       round((max(ST_Area(r.geom)) FILTER (WHERE r.d = '1927-06-01') / 1e4)::numeric, 1) AS ha_1927,
       round((max(ST_Area(r.geom)) FILTER (WHERE r.d = '1930-06-01') / 1e4)::numeric, 1) AS ha_1930
FROM   t118_recette r
WHERE  r.atom_id IN (SELECT atom_id FROM t118_part UNION SELECT atom_id FROM t118_quartier)
GROUP  BY r.atom_id ORDER BY r.atom_id;

\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte'

\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif

\endif
-- fin du § 118
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 119 — ancien 119_paris_cantons_1870_1940.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e119
-- ============================================================================
-- histgis — paris.sql § 119 : les cantons de Paris portés par
--                                              ses QUARTIERS, 1876-1940
--
--   psql -d histgis -v etape=119 -f sql/paris.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=119 -f sql/paris.sql
--   psql -d histgis -1 -v defaire=1   -v etape=119 -f sql/paris.sql
--
-- À blanc, tout se joue dans une transaction annulée à la fin : les recettes
-- montrent l'état d'après, la base n'est pas touchée.
--
-- LE DÉFAUT
-- =========
-- Les vingt cantons de Paris de 1870 à 1940 (7515 à 7534, un par
-- arrondissement) sont portés par les atomes-arrondissements 762xx, de
-- [1870-01-01, 1941-01-01). Les circonscriptions le sont par les quartiers
-- `PQ…` sur [1876, 1885) et [1889, 1941) — au scrutin de liste (1870-1876,
-- 1885-1889) ce sont les arrondissements qui portent la circo départementale.
--
-- Quand les deux trames vivent, le treillis de `84` (`partition_un_dep`, appelé
-- par `carte_partition_atome` de `99`), qui ne connaît pas les niveaux, voit
-- deux propriétaires sur chaque face de Paris : l'arrondissement (repli
-- `atom_geom`, ~16 km² pour le 12e) et le quartier qui la contient (repli ou
-- fenêtre `iris-bois_118`, quelques km²). Tous deux sont des replis — ou le
-- quartier seul est daté — et l'arbitrage (d) départage par l'AIRE : le plus
-- petit gagne. Le quartier prend toutes les faces, l'arrondissement n'en garde
-- aucune et sort du résultat sans un mot.
--
-- Mesuré à blanc le 18 octobre 2026, au 1900-06-01 : `carte_partition_atome`
-- rend 83 quartiers (65 en `departage`) et AUCUN des 20 arrondissements ;
-- `carte_partition(…, 'canton', '75')` rend les 21 cantons de banlieue et pas
-- un canton parisien. L'en-tête de `103` disait « 1876-1940 n'est pas touché :
-- les quartiers y sont entiers, et le partage n'y a rien coupé » — c'est vrai
-- des quartiers, pas des arrondissements, qui y perdaient tout.
--
-- LA RÈGLE : CELLE DE `103`, UNE SEULE TRAME À LA FOIS
-- ====================================================
-- Sur chaque période où les quartiers d'un arrondissement sont rattachés à une
-- circonscription, ce sont EUX qui portent son canton : chaque quartier
-- (`PQnn` et fractions `PQnn#…`, même code INSEE) reçoit le canton de son
-- arrondissement, sur ses propres périodes de circo bornées à la période du
-- canton. Le rattachement cantonal de l'arrondissement est réduit à ce qui
-- reste — [1870, 1876) et [1885, 1889), où il porte aussi la circo et où les
-- quartiers ne vivent pas. Rien n'est perdu : le canton d'un arrondissement
-- est l'union de ses quartiers.
--
-- Un arrondissement dont le canton n'est pas EXACTEMENT [1870, 1941), ou dont
-- un quartier vit en circo hors de cette période sans être couvert, n'est pas
-- traité (recette 1).
--
-- Le bois de Boulogne et celui de Vincennes suivent `118` sans rien demander :
-- de 1876 à 1925-1929, les quartiers PQ45, 46, 61, 62, 63 sont déjà amputés
-- des parts non annexées. Aux deux fenêtres de scrutin de liste, les
-- arrondissements 76219 et 76223 retombent sur leur repli bois compris ; les
-- communes riveraines, datées, gardent le bois au § (d) de `84`.
--
-- ORDRE ET RÉVERSIBILITÉ
-- ======================
-- Après `103`, qui lit le canton des arrondissements au 1940-06-01 pour savoir
-- quel canton donner aux quartiers après 1941 : joué après `119`, `103` n'y
-- trouverait plus rien, déclarerait les vingt arrondissements « NON TRAITÉ » et
-- rendrait 1941-1998 aux arrondissements. Rejouer `103` seul demande donc de
-- défaire `119` d'abord (`-v defaire=1`), puis de le rejouer.
--
-- `p119_trace` : rattachements posés (quartiers et morceaux d'arrondissement
-- restants). `p119_modif` : rattachements d'arrondissement retirés, avec leurs
-- bornes d'origine. Le fichier défait toujours son passage précédent avant de
-- poser : il est rejouable.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\elif :{?defaire}
\else
BEGIN;
\endif

CREATE TABLE IF NOT EXISTS p119_trace (
    membership_id bigint PRIMARY KEY,
    pose_le timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p119_modif (
    membership_id bigint PRIMARY KEY,
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    pose_le    timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent
-- ---------------------------------------------------------------------------
DELETE FROM membership m USING p119_trace t WHERE t.membership_id = m.membership_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p119_modif;
TRUNCATE p119_trace, p119_modif;

\if :{?defaire}
\echo ''
\echo '=== 119 défait : les arrondissements portent de nouveau le canton de 1870 à 1940 ==='
SELECT count(*) AS arrondissements_canton_1870_1941
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.niveau = 'canton' AND a.insee_geofla ~ '^751(0[1-9]|1[0-9]|20)$'
  AND  a.atom_id NOT LIKE 'P%' AND NOT a.fraction
  AND  m.valid_from = DATE '1870-01-01' AND m.valid_to = DATE '1941-01-01';
-- Attendu : 20.
\else

-- ---------------------------------------------------------------------------
-- 1. Les arrondissements et leur canton de 1870-1940
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t119_arr, t119_pq, t119_couv, t119_carte;

CREATE TEMP TABLE t119_arr AS
SELECT a.atom_id, a.insee_geofla AS insee,
       m.membership_id, m.unit_id, m.valid_from, m.valid_to, m.periode,
       (m.valid_from = DATE '1870-01-01' AND m.valid_to = DATE '1941-01-01') AS bornes_ok
FROM   atom a
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> DATE '1900-06-01'
WHERE  a.insee_geofla ~ '^751(0[1-9]|1[0-9]|20)$'
  AND  a.atom_id NOT LIKE 'P%' AND NOT a.fraction;

-- Les périodes de circo de chaque quartier, bornées à celle du canton de son
-- arrondissement, fusionnées quand elles se touchent.
CREATE TEMP TABLE t119_pq AS
SELECT g.atom_id, g.insee, g.unit_id, lower(p) AS du, upper(p) AS au
FROM  (SELECT q.atom_id, r.insee, r.unit_id,
              range_agg(m.periode * r.periode) AS mr
       FROM   atom q
       JOIN   t119_arr r ON r.insee = q.insee_geofla AND r.bornes_ok
       JOIN   membership m ON m.atom_id = q.atom_id AND m.niveau = 'circo'
                          AND m.periode && r.periode
       WHERE  q.atom_id LIKE 'PQ%'
       GROUP  BY q.atom_id, r.insee, r.unit_id) g
CROSS  JOIN LATERAL unnest(g.mr) p;

-- Par arrondissement : l'union des périodes de ses quartiers, et ce qu'il
-- garde — la période du canton moins cette union.
CREATE TEMP TABLE t119_couv AS
SELECT r.atom_id, r.insee, r.unit_id, r.membership_id, r.valid_from, r.valid_to,
       coalesce((SELECT range_agg(daterange(p.du, p.au)) FROM t119_pq p
                  WHERE p.insee = r.insee), '{}'::datemultirange) AS par_quartiers
FROM   t119_arr r WHERE r.bornes_ok;
ALTER TABLE t119_couv ADD COLUMN reste datemultirange;
UPDATE t119_couv SET reste = datemultirange(daterange(valid_from, valid_to)) - par_quartiers;

\echo ''
\echo '=== 1. Les arrondissements : canton, périodes par les quartiers, reste ==='
SELECT r.insee, r.atom_id, r.unit_id, r.valid_from, r.valid_to,
       c.par_quartiers, c.reste,
       (SELECT count(DISTINCT p.atom_id) FROM t119_pq p WHERE p.insee = r.insee) AS quartiers,
       CASE WHEN NOT r.bornes_ok THEN 'NON TRAITÉ (bornes)'
            WHEN c.par_quartiers = '{}' THEN 'NON TRAITÉ (aucun quartier)'
            ELSE 'traité' END AS verdict
FROM   t119_arr r LEFT JOIN t119_couv c USING (atom_id)
ORDER  BY r.insee;
-- Attendu : 20 lignes « traité », par_quartiers {[1876-01-01,1885-01-01),
-- [1889-01-01,1941-01-01)}, reste {[1870-01-01,1876-01-01),[1885-01-01,1889-01-01)}.

\echo ''
\echo '=== 1 bis. Une date où un arrondissement aurait des quartiers vivants en circo, mais pas tous ses sols ? ==='
-- Pour chaque arrondissement et chaque borne de période, l'aire des quartiers
-- vivants (repli `atom_geom`, bois compris) contre celle de l'arrondissement.
-- L'UNION et non la somme : les fractions `PQnn#…` partagent le polygone de
-- leur quartier.
WITH bornes AS (
    SELECT DISTINCT p.insee, p.du AS d FROM t119_pq p
)
SELECT b.insee, b.d,
       round((ST_Area(ga.geom) / 1e6)::numeric, 3) AS km2_arr,
       round((ST_Area(ST_Union(gq.geom)) / 1e6)::numeric, 3) AS km2_quartiers
FROM   bornes b
JOIN   t119_couv c ON c.insee = b.insee
JOIN   atom_geom ga ON ga.atom_id = c.atom_id
JOIN   t119_pq p ON p.insee = b.insee AND b.d >= p.du AND b.d < p.au
JOIN   atom_geom gq ON gq.atom_id = p.atom_id
GROUP  BY b.insee, b.d, ga.geom
HAVING abs(ST_Area(ga.geom) - ST_Area(ST_Union(gq.geom))) > 1e4
ORDER  BY 1, 2;
-- Attendu : aucune ligne (écart > 1 ha).

-- ---------------------------------------------------------------------------
-- 2. Poser
-- ---------------------------------------------------------------------------
INSERT INTO p119_modif (membership_id, atom_id, unit_id, valid_from, valid_to)
SELECT membership_id, atom_id, unit_id, valid_from, valid_to
FROM   t119_couv WHERE par_quartiers <> '{}';

DELETE FROM membership m USING p119_modif t WHERE t.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atom_id, p.unit_id, 'canton', p.du, p.au
    FROM   t119_pq p
    JOIN   t119_couv c ON c.insee = p.insee
    JOIN   p119_modif t ON t.membership_id = c.membership_id
    UNION ALL
    SELECT c.atom_id, c.unit_id, 'canton', lower(r), upper(r)
    FROM   t119_couv c JOIN p119_modif t USING (membership_id)
    CROSS  JOIN LATERAL unnest(c.reste) r
    RETURNING membership_id
)
INSERT INTO p119_trace (membership_id) SELECT membership_id FROM ins;

\echo ''
\echo '=== 2. Posé ==='
SELECT (SELECT count(*) FROM p119_modif)                                   AS arrondissements_retires,
       (SELECT count(*) FROM p119_trace t JOIN membership m USING (membership_id)
         WHERE m.atom_id LIKE 'PQ%')                                       AS cantons_de_quartier,
       (SELECT count(*) FROM p119_trace t JOIN membership m USING (membership_id)
         WHERE m.atom_id NOT LIKE 'PQ%')                                   AS restes_d_arrondissement;

-- ---------------------------------------------------------------------------
-- 3. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. À ces dates, une seule trame vivante à Paris ? ==='
SELECT d::date AS date,
       count(DISTINCT m.atom_id) FILTER (WHERE m.atom_id LIKE 'PQ%')     AS quartiers_vivants,
       count(DISTINCT m.atom_id) FILTER (WHERE m.atom_id NOT LIKE 'P%')  AS arrondissements_vivants
FROM   unnest(ARRAY['1872-06-01','1880-06-01','1887-06-01','1900-06-01',
                    '1927-06-01','1935-06-01']::date[]) d
JOIN   membership m ON m.periode @> d::date
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla ~ '^751'
GROUP  BY d ORDER BY d;
-- Attendu : arrondissements 20 et quartiers 0 en 1872 et 1887 ; l'inverse
-- aux autres dates.

\echo ''
\echo '=== 4. La carte des cantons de la Seine : 20 cantons parisiens, 479,64 km², sans recouvrement ==='
CREATE TEMP TABLE t119_carte AS
SELECT d::date AS date, c.unit_id, c.geom
FROM   unnest(ARRAY['1872-06-01','1880-06-01','1887-06-01','1900-06-01',
                    '1927-06-01','1935-06-01']::date[]) d
CROSS  JOIN LATERAL carte_partition(d::date, 'canton', '75') c;

SELECT date,
       count(*) FILTER (WHERE unit_id BETWEEN '7515' AND '7534')          AS cantons_paris,
       count(*) FILTER (WHERE NOT unit_id BETWEEN '7515' AND '7534')      AS cantons_banlieue,
       round((sum(ST_Area(geom)) FILTER (WHERE unit_id BETWEEN '7515' AND '7534') / 1e6)::numeric, 2) AS km2_paris,
       round((sum(ST_Area(geom)) / 1e6)::numeric, 2)                      AS km2_seine,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 4) AS km2_recouvrement
FROM   t119_carte GROUP BY date ORDER BY date;
-- Attendu : 20 cantons parisiens à chaque date, km2_seine = 479,64,
-- km2_recouvrement = 0.

\endif

\if :{?appliquer}
ANALYZE membership;
\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte'
\elif :{?defaire}
ANALYZE membership;
\else
ROLLBACK;
\echo ''
\echo '=== Tourné à blanc (transaction annulée) — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 119
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 162 — ancien 162_paris_quartiers_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e162
-- ============================================================================
-- histgis — paris.sql § 162 : les six quartiers de Paris sans
--           circonscription de 1958 à 1986
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=162 -f sql/paris.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=162 -f sql/paris.sql
--   psql -d histgis -1 -v defaire=1 -v etape=162 -f sql/paris.sql
--
-- LE CONSTAT (29 novembre 2026). Six atomes de quartier entiers ont un canton
-- de 1958 à 1986 et pas de circonscription : PQ46 (Picpus), PQ59 (Grenelle),
-- PQ66 (Plaine-Monceau), PQ68 (Épinettes), PQ70 (Clignancourt), PQ73 (la
-- Villette). Cinq d'entre eux sont COUPÉS par une rue dans l'ordonnance
-- n° 58-945 (JO du 14 octobre 1958, tableau de la Seine) et ont déjà leurs
-- fractions de 1958 (`101`, `circo/paris_fractions_quartier.csv` :
-- PQ46#58N et #58S, PQ59#58NE et #58SO, PQ66#58O et #58E, PQ70#58O et #58E,
-- PQ73#58SO et #58NE), chacune avec son canton et sa circonscription
-- V1958_1986#n. L'atome entier, qui porte AUSSI le canton sur la même
-- période, double ses fractions : c'est le cas que Batignolles (PQ67) ne
-- présente pas. Son canton de 1958-1986 est retiré (gardé dans la trace).
--
-- ÉPINETTES. Le JO : « 17e arrondissement (partie) : Épinettes, Batignolles
-- (partie située côté pair des rues Nollet et Darcet) » — le quartier entier
-- dans la même circonscription que Batignolles côté pair, V1958_1986#24
-- (PQ67#58E). La ligne de `circo/paris_decoupage.csv` qui met aussi les
-- Épinettes dans la 23e recopie la note sur Batignolles. PQ68 reçoit #24.
--
-- Réversible : `p162_trace`. Rejouable. Après `161`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p162_trace (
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
DELETE FROM membership m USING p162_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p162_trace WHERE quoi = 'ancien';
TRUNCATE p162_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p162_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t162_retire;
CREATE TEMP TABLE t162_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id IN ('PQ46', 'PQ59', 'PQ66', 'PQ70', 'PQ73') AND m.niveau = 'canton'
  AND  m.valid_from = DATE '1958-01-01' AND m.valid_to = DATE '1986-11-24'
  AND  EXISTS (SELECT 1 FROM membership f WHERE f.atom_id LIKE m.atom_id || '#58%'
                AND f.niveau = 'canton' AND f.periode = m.periode AND f.unit_id = m.unit_id);

DROP TABLE IF EXISTS t162_pose;
CREATE TEMP TABLE t162_pose AS
SELECT 'PQ68'::text AS atom_id, 'V1958_1986#24'::text AS unit_id, r AS periode
FROM   unnest( coalesce((SELECT range_agg(periode) FROM membership WHERE atom_id = 'PQ68' AND niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
             - coalesce((SELECT range_agg(periode) FROM membership WHERE atom_id = 'PQ68' AND niveau = 'circo'), '{}'::datemultirange) ) r;

DO $$
BEGIN
    IF (SELECT count(*) FROM t162_retire) <> 5 AND NOT EXISTS (SELECT 1 FROM p162_trace) THEN
        RAISE EXCEPTION 'ATTENDU : 5 cantons de quartier entier doublant leurs fractions';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'V1958_1986#24') THEN
        RAISE EXCEPTION 'UNITÉ V1958_1986#24 INTROUVABLE';
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire canton' AS geste, atom_id, unit_id, valid_from, valid_to FROM t162_retire
UNION ALL
SELECT 'pose circo', atom_id, unit_id, lower(periode), upper(periode) FROM t162_pose WHERE NOT isempty(periode);

\if :{?appliquer}
INSERT INTO p162_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t162_retire;
DELETE FROM membership m USING t162_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', lower(periode), upper(periode) FROM t162_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p162_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p162_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de Paris à canton sans circonscription, 1958-1986 (attendu : rien)'
SELECT DISTINCT m.atom_id FROM membership m JOIN unit u USING (unit_id)
WHERE  u.dep = '75' AND m.niveau = 'canton' AND m.periode && daterange('1958-01-01', '1986-11-24')
  AND  EXISTS (SELECT 1 FROM unnest(ARRAY[DATE '1960-01-01', DATE '1970-01-01', DATE '1980-01-01']) d
                WHERE m.periode @> d AND NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                                                      AND c.niveau = 'circo' AND c.periode @> d));

\endif
-- fin du § 162
\endif
