-- ============================================================================
-- histgis — outremer.sql : l'outre-mer : espace séparé om_*
--
-- 9 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=40 -f sql/outremer.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 40   les 129 communes d'outre-mer
--          (ancien 40_outremer.sql)
--   § 126  les circonscriptions des quatre
--          (ancien 126_outremer_circo_1946_1986.sql)
--   § 129  les villes d'outre-mer
--          (ancien 129_outremer_villes_partagees.sql)
--   § 135  la Polynésie française et la Nouvelle-Calédonie
--          (ancien 135_pacifique.sql)
--   § 290  Mayotte, 2011-2012
--   § 291  Mayotte, 1977-2011
--   § 299  Guadeloupe et Martinique, 1881-1946
--   § 300  La Réunion, 1881-1946
--   § 301  Fort-de-France coupée entre deux circonscriptions, 1986-2012
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'outremer.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (40, 126, 129, 135, 290, 291, 299, 300, 301).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '40' AS _e40,
       :'etape' = '126' AS _e126,
       :'etape' = '129' AS _e129,
       :'etape' = '135' AS _e135,
       :'etape' = '290' AS _e290,
       :'etape' = '291' AS _e291,
       :'etape' = '299' AS _e299,
       :'etape' = '300' AS _e300,
       :'etape' = '301' AS _e301,
       :'etape' IN ('40', '126', '129', '135', '290', '291', '299', '300', '301') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans outremer.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- `301` ajoute des fractions de commune (« 97209#86-2 ») et retire un
-- rattachement de `129`. `126` et `129` relisent toute la trame : les rejouer
-- par-dessus mêlerait les deux. `40` recrée les tables, donc ne craint rien.
SELECT :'etape' IN ('126', '129') AS _avant_fractions \gset
\if :_avant_fractions
DO $$
DECLARE n bigint := 0;
BEGIN
    IF to_regclass('histgis.om_atom') IS NOT NULL THEN
        SELECT count(*) INTO n FROM histgis.om_atom WHERE position('#' in atom_id) > 0;
    END IF;
    IF n > 0 THEN
        RAISE EXCEPTION '% fraction(s) de commune en base : retirer d''abord 301 (-1 -v defaire=1 -v etape=301).', n;
    END IF;
END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 40 — ancien 40_outremer.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e40
-- ============================================================================
-- histgis — outremer.sql § 40 : les 129 communes d'outre-mer
--
-- Pose la trame communale, les cantons et les circonscriptions de 1986 et 2012
-- pour la Guadeloupe, la Martinique, la Guyane, La Réunion et Mayotte.
--
-- Rejouable : recrée ses tables à chaque passage, ne touche à rien d'autre.
--
-- /!\ ÉCRIT LE 16 AOÛT 2026, JAMAIS EXÉCUTÉ. Il n'y avait pas de PostgreSQL
-- dans l'environnement où il a été rédigé. Les chiffres attendus en section 8
-- viennent, eux, de mesures réelles sur les shapefiles
-- (`sources/outremer/recette_outremer.py`) : ce sont les recettes qui diront
-- si le script les atteint. À lancer sur une copie avant la vraie base.
--
--
-- POURQUOI DES TABLES SÉPARÉES
-- ----------------------------
-- Deux raisons, et la seconde suffirait.
--
-- 1. Le SRID. `atom_geom.geom` est typé `geometry(MultiPolygon, 2154)`. Le
--    Lambert-93 n'est défini que pour la métropole : reprojeter l'outre-mer
--    dedans gonfle les surfaces de 1,28× en Guadeloupe à 3,54× à La Réunion,
--    qui passerait de 2 502 à 8 856 km². Mesuré le 16 août 2026, pas estimé.
--    Comme tous les contrôles du projet sont surfaciques, l'outre-mer vit en
--    **EPSG:4326** et ses surfaces se calculent en `geography`.
--
-- 2. `unit.dep` est `char(2)`. Les départements d'outre-mer tiennent sur trois
--    caractères. On pourrait leur donner les codes du ministère de l'Intérieur
--    (`ZA` à `ZD`), qui font bien deux caractères — mais Mayotte n'en a pas, et
--    surtout ce serait faire entrer dans une colonne un code que rien d'autre
--    dans la base n'emploie. `om_unit.dep` est donc `char(3)` et porte le code
--    INSEE, celui qu'on lit partout ailleurs.
--
-- Conséquence assumée : `snapshot()` ne voit pas l'outre-mer. `om_snapshot()`
-- lui répond, avec la même signature. La vue `snapshot_union_geom` plus bas
-- réunit les deux en reprojetant la métropole à la volée, pour qui veut une
-- couche unique.
--
--
-- PRÉREQUIS : LA TRAME, CHARGÉE EN 4326
-- --------------------------------------
-- Les cinq lots GEOFLA sont chacun dans leur propre projection. `-t_srs` les
-- ramène toutes en 4326 — c'est `-t_srs` qu'il faut ici, pas `-a_srs` : le
-- premier reprojette, le second se contente de réétiqueter, ce qui poserait la
-- Guadeloupe à quelques milliers de kilomètres de chez elle sans rien casser
-- de visible.
--
--   bash sql/charger_outremer.sh
--
-- C'est une boucle sur cinq lots — le premier en `-overwrite`, les suivants en
-- `-append` — donc un script, pas une ligne à recopier. Il charge à la fois les
-- communes et les cantons, vérifie les effectifs et le SRID.
--
-- Le même script charge les cantons dans `om_canton_src` — 113 entités, Mayotte
-- n'étant pas dans le fichier du ministère, ses 19 cantons ne viennent que de là.
--
-- Attention : `CODE_DEPT` vaut `97` pour les cinq départements, l'attribut ne
-- les distingue pas. Le département ne peut venir que du lot, d'où le chargement
-- lot par lot et le `CODE_CHF` comme clé communale (`'97' || CODE_CHF`).
--
-- Et la trame IRIS, pour les 28 communes multicantonales :
--   python3 cartes/recupere_iris_outremer.py --charger   -> histgis.iris_om
--
--
-- CE QUE CE FICHIER NE FAIT PAS
-- ------------------------------
-- Il ne découpe pas les 28 communes multicantonales. GEOFLA n'individualise
-- pas leurs cantons : il en fait une entité unique portant un pseudo-code
-- `90`-`99`. 69 polygones cantonaux propres pour 153 cantons réels dans les
-- quatre DOM, soit 45 %. Les 85 communes d'un seul canton sont rattachées ici
-- — leur `CODE_CANT` concorde 85 fois sur 85 avec le fichier du ministère. Les
-- 27 autres attendent le découpage sur trame IRIS, et sont listées en fin de
-- fichier plutôt qu'attribuées au jugé.
--
-- Il ne pose pas 1870-1946. Les DOM ne sont départements que depuis 1946 ;
-- avant, ce sont des colonies avec des députés mais pas de cantons au sens
-- métropolitain. C'est une enquête, pas une extension.
--
--
-- CE QUI EST DÉJÀ VÉRIFIÉ (16 août 2026)
-- ---------------------------------------
-- 129 communes, 0 géométrie invalide, 0,00 km² de recouvrement — le défaut des
-- 3 945 km² comptés deux fois en métropole n'existe pas ici. Codes INSEE
-- identiques au fichier du ministère, 112/112 dans les quatre DOM. Trame
-- communale stable de 1999 à 2012 à deux communes près, Saint-Barthélemy et
-- Saint-Martin, détachées en 2007. Voir `docs/note_outre_mer.md` et
-- `sources/outremer/recette_outremer.py`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Les DOM deviennent départements par la loi du 19 mars 1946. Mayotte le
-- 31 mars 2011. Les bornes des circonscriptions reprennent celles de `27` et
-- `28`, pour que les deux séries se comparent sans conversion.
-- Bascule au 10 juin 2012 et non au 23 février 2010 : l'ordonnance n° 2009-935
-- ne s'applique qu'à compter du prochain renouvellement général. Le
-- raisonnement complet est dans l'en-tête de `circo_1986_2012.sql § 28`. Corrigé le
-- 20 août 2026, en même temps que la métropole — les deux espaces doivent
-- basculer à la même date, sans quoi l'outre-mer contredirait la métropole.
\set debut_86  '1986-11-24'
\set fin_86    '2012-06-10'
\set debut_12  '2012-06-10'
\set fin_12    '2013-01-01'
\set debut_dep '1946-03-19'

-- Le chemin du `\copy` est relatif au répertoire d'où psql est lancé, pas au
-- fichier SQL. Par défaut on suppose la racine du dépôt, qui est d'où tournent
-- `load.sh` et `rebuild.sh`. Sinon, le passer explicitement :
--   psql -d histgis -v circo_om=/chemin/vers.csv -v etape=40 -f sql/outremer.sql
\if :{?circo_om}
\else
  \set circo_om 'circo/circo_outremer_1986_2012.csv'
\endif

DO $$
BEGIN
    IF to_regclass('histgis.om_commune_src') IS NULL THEN
        RAISE EXCEPTION
          'Table histgis.om_commune_src absente : charger les cinq lots COMMUNE '
          'avec ogr2ogr (voir l''en-tête de ce fichier) avant de le lancer.';
    END IF;
    IF to_regclass('histgis.om_canton_src') IS NULL THEN
        RAISE EXCEPTION
          'Table histgis.om_canton_src absente : charger les cinq lots CANTON. '
          'Sans elle, les 19 cantons de Mayotte n''ont aucune source.';
    END IF;
    IF to_regclass('histgis.iris_om') IS NULL THEN
        RAISE NOTICE
          'histgis.iris_om absente : les recettes sur les 28 communes à '
          'découper compteront zéro IRIS. Lancer recupere_iris_outremer.py '
          '--charger pour les voir.';
    END IF;
END $$;

-- Le contrôle qui attrape `-a_srs` mis pour `-t_srs`. Une trame mal
-- reprojetée reste une trame valide : elle ne se signale que par sa position.
DO $$
DECLARE s int; x float; y float;
BEGIN
    SELECT DISTINCT ST_SRID(geom) INTO s FROM om_commune_src;
    IF s <> 4326 THEN
        RAISE EXCEPTION 'om_commune_src en SRID %, 4326 attendu.', s;
    END IF;
    SELECT ST_X(ST_Centroid(ST_Collect(geom))), ST_Y(ST_Centroid(ST_Collect(geom)))
      INTO x, y FROM om_commune_src WHERE insee_com LIKE '971%';
    IF x NOT BETWEEN -62.0 AND -60.8 OR y NOT BETWEEN 15.8 AND 16.6 THEN
        RAISE EXCEPTION
          'La Guadeloupe est à (%, %), attendue vers (-61,5 ; 16,2). '
          'Reprojection manquée : utiliser -t_srs et non -a_srs.', x, y;
    END IF;
    RAISE NOTICE 'SRID 4326 et Guadeloupe à (%, %) — trame en place.', x, y;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace : ce que ce fichier a écrit, pour pouvoir le défaire
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS om_trace;
CREATE TABLE om_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 1. om_atom : un atome par commune, l'atom_id EST le code INSEE
--
-- Pas de code Cassini ici : la série TRF-GIS ne couvre pas l'outre-mer, et
-- inventer un identifiant intermédiaire n'apporterait rien. Le code INSEE est
-- stable sur toute la période utile — c'est précisément ce que le contrôle
-- 1999/2012 a établi.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS om_membership;
DROP TABLE IF EXISTS om_atom_geom;
DROP TABLE IF EXISTS om_unit_version;
DROP TABLE IF EXISTS om_unit;
DROP TABLE IF EXISTS om_atom;

CREATE TABLE om_atom (
    atom_id  text PRIMARY KEY,             -- code INSEE ; « INSEE#… » : fraction, posée par § 301
    dep      char(3) NOT NULL,
    nom      text    NOT NULL,
    -- vrai si la commune relève de plusieurs cantons : GEOFLA ne la découpe
    -- pas, son rattachement cantonal reste à établir sur trame IRIS
    multi    boolean NOT NULL DEFAULT false
);

INSERT INTO om_atom (atom_id, dep, nom, multi)
SELECT insee_com, left(insee_com, 3), nom_com,
       -- le pseudo-code 90-99 est la façon dont GEOFLA dit « je ne découpe pas »
       (code_cant ~ '^9[0-9]$')
FROM   om_commune_src;

INSERT INTO om_trace (quoi, cle) SELECT 'atom', atom_id FROM om_atom;

CREATE TABLE om_atom_geom (
    atom_id text PRIMARY KEY REFERENCES om_atom(atom_id) ON DELETE CASCADE,
    geom    geometry(MultiPolygon, 4326) NOT NULL,
    source  text NOT NULL CHECK (source IN ('geofla2015'))
);

INSERT INTO om_atom_geom (atom_id, geom, source)
SELECT insee_com, ST_Multi(ST_MakeValid(geom)), 'geofla2015'
FROM   om_commune_src;

CREATE INDEX om_atom_geom_gix ON om_atom_geom USING gist (geom);

-- ---------------------------------------------------------------------------
-- 2. om_unit : cantons et circonscriptions
--
-- `dep` sur trois caractères, code INSEE. Les identifiants reprennent les
-- conventions de la base : canton = dep || code sur deux chiffres,
-- circonscription = code || '@AAAA', segment de découpage daté.
-- ---------------------------------------------------------------------------
CREATE TABLE om_unit (
    unit_id        text PRIMARY KEY,
    niveau         text NOT NULL CHECK (niveau IN ('canton', 'circo')),
    dep            char(3) NOT NULL,
    code           text,
    regime         text CHECK (regime IN ('liste', 'uninominal')),
    segment_depuis smallint,
    nom            text,
    UNIQUE (unit_id, niveau)
);

CREATE TABLE om_unit_version (
    om_unit_version_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_id    text NOT NULL REFERENCES om_unit(unit_id) ON DELETE CASCADE,
    nom        text,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    periode    daterange GENERATED ALWAYS AS
                   (daterange(valid_from, valid_to, '[)')) STORED,
    CONSTRAINT om_unit_version_bornes CHECK (valid_from < valid_to),
    CONSTRAINT om_unit_version_non_chevauchant
        EXCLUDE USING gist (unit_id WITH =, periode WITH &&)
);

-- Les deux contraintes qui font la fiabilité de la base métropolitaine sont
-- reprises telles quelles : un atome n'appartient qu'à une unité par niveau à
-- un instant donné, et les périodes d'une même unité ne se chevauchent pas.
CREATE TABLE om_membership (
    om_membership_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    atom_id    text NOT NULL REFERENCES om_atom(atom_id) ON DELETE CASCADE,
    unit_id    text NOT NULL,
    niveau     text NOT NULL CHECK (niveau IN ('canton', 'circo')),
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    periode    daterange GENERATED ALWAYS AS
                   (daterange(valid_from, valid_to, '[)')) STORED,
    CONSTRAINT om_membership_bornes CHECK (valid_from < valid_to),
    CONSTRAINT om_membership_unit_fk
        FOREIGN KEY (unit_id, niveau) REFERENCES om_unit(unit_id, niveau),
    CONSTRAINT om_membership_non_chevauchant
        EXCLUDE USING gist (atom_id WITH =, niveau WITH =, periode WITH &&)
);
CREATE INDEX om_membership_unit_idx ON om_membership (unit_id, valid_from);
CREATE INDEX om_membership_per_idx  ON om_membership USING gist (periode);

-- ---------------------------------------------------------------------------
-- 3. Le fichier du ministère : cantons et circonscriptions, 1986 et 2012
--
-- 171 lignes extraites de `circo/correspondance_2012.xls`, qui contenait
-- l'outre-mer depuis le début sous les codes ZA/ZB/ZC/ZD.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS om_src;
CREATE TABLE om_src (
    canton    text, depcant text, dep text, dep_insee char(3),
    nomdep    text, nomct   text, insee char(5), nomcom text,
    c1986     text, c2012   text
);
\echo 'Lecture du fichier du ministère :' :circo_om
\set cmd '\\copy om_src FROM ' :'circo_om' ' WITH (FORMAT csv, HEADER true)'
:cmd

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM om_src;
    IF n <> 171 THEN
        RAISE EXCEPTION '% lignes lues, 171 attendues dans le fichier '
                        'du ministère.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Les cantons
--
-- Tous les cantons du fichier sont créés — y compris ceux qui n'ont pas de
-- polygone propre. Une unité sans géométrie reste une unité : c'est la même
-- décision que pour les 132 circonscriptions `provisoire` de 1870-1940, et
-- elle évite de perdre l'information en attendant la trame.
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, nom)
    SELECT DISTINCT s.canton, 'canton', s.dep_insee, s.depcant, s.nomct
    FROM   om_src s
    RETURNING unit_id
)
INSERT INTO om_trace (quoi, cle) SELECT 'unit_canton', unit_id FROM ins;

-- Mayotte n'est pas dans le fichier du ministère : ses 19 cantons viennent de
-- GEOFLA seul, où 16 sont individualisés et 3 sont noyés dans Mamoudzou.
--
-- ATTENTION, et c'est le piège de ce fichier : `om_canton_src` empile les cinq
-- territoires et `CODE_DEPT` y vaut `97` pour tous. Filtrer sur le département
-- est impossible par cette colonne — une première rédaction s'y est fiée et a
-- ramassé le canton `01` des cinq DOM sous le même `unit_id` 97601, arrêtée par
-- `om_unit_pkey`. La contrainte a fait son travail.
--
-- Le département se lit dans `CODE_CHF`, code de la commune chef-lieu sur trois
-- chiffres, dont le premier est celui du département : `608` = Dzaoudzi, donc
-- Mayotte. C'est la règle `'97' || code` du §1 de la note, une fois de plus.
WITH mayotte AS (
    SELECT DISTINCT ON (c.code_cant) c.code_cant, c.nom_chf
    FROM   om_canton_src c
    WHERE  left(c.code_chf, 1) = '6'      -- 976xx : Mayotte
      AND  c.code_cant !~ '^9[0-9]$'      -- hors agrégat Mamoudzou
    ORDER  BY c.code_cant, c.nom_chf
),
ins AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, nom)
    SELECT '976' || m.code_cant, 'canton', '976', 'MYT' || m.code_cant, m.nom_chf
    FROM   mayotte m
    RETURNING unit_id
)
INSERT INTO om_trace (quoi, cle) SELECT 'unit_canton', unit_id FROM ins;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM om_unit WHERE dep = '976';
    IF n <> 16 THEN
        RAISE EXCEPTION '% cantons posés pour Mayotte, 16 attendus '
                        '(19 réels moins les 3 noyés dans Mamoudzou).', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5. Le rattachement cantonal des 85 communes d'un seul canton
--
-- Ces 85 sont celles dont GEOFLA porte un `CODE_CANT` réel. La concordance
-- avec le fichier du ministère a été vérifiée : 85 sur 85, zéro écart, deux
-- sources qui ne se connaissent pas.
--
-- Les 27 multicantonales (plus Mamoudzou) ne reçoivent rien. Le silence est
-- ici la bonne réponse : `om_membership_non_chevauchant` refuserait de toute
-- façon de faire appartenir une commune à ses quatre cantons à la fois, et
-- c'est cette contrainte qui fait la valeur de la base.
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT s.insee, s.canton, 'canton',
           :'debut_dep'::date, :'fin_12'::date
    FROM   om_src s
    JOIN   om_atom a ON a.atom_id = s.insee AND NOT a.multi
    RETURNING om_membership_id
)
INSERT INTO om_trace (quoi, cle)
SELECT 'membership_canton', om_membership_id::text FROM ins;

-- ---------------------------------------------------------------------------
-- 6. Les circonscriptions de 1986 et de 2012
--
-- Une commune peut relever de plusieurs cantons et d'une seule circonscription
-- — c'est le cas général outre-mer, où les circonscriptions sont peu
-- nombreuses. Là où une commune est partagée entre deux circonscriptions, elle
-- est écartée par le `HAVING count(DISTINCT ...) = 1` et listée en recette :
-- mieux vaut un trou déclaré qu'une attribution arbitraire.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS om_circo_src;
CREATE TABLE om_circo_src AS
SELECT insee, dep_insee, '1986' AS segment, c1986 AS circo FROM om_src
 WHERE c1986 IS NOT NULL
UNION ALL
SELECT insee, dep_insee, '2012', c2012 FROM om_src
 WHERE c2012 IS NOT NULL;

DROP TABLE IF EXISTS om_circo_unique;
CREATE TABLE om_circo_unique AS
SELECT insee, dep_insee, segment, min(circo) AS circo
FROM   om_circo_src
GROUP  BY insee, dep_insee, segment
HAVING count(DISTINCT circo) = 1;

WITH nouveau AS (
    SELECT DISTINCT dep_insee, segment, circo FROM om_circo_unique
),
ins AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT n.dep_insee || '-' || lpad(n.circo, 2, '0') || '@' || n.segment,
           'circo', n.dep_insee,
           n.dep_insee || '-' || lpad(n.circo, 2, '0'),
           'uninominal',
           CASE n.segment WHEN '1986' THEN 1986 ELSE 2009 END,
           n.circo || 'e circonscription'
    FROM   nouveau n
    RETURNING unit_id
)
INSERT INTO om_trace (quoi, cle) SELECT 'unit_circo', unit_id FROM ins;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT u.insee,
           u.dep_insee || '-' || lpad(u.circo, 2, '0') || '@' || u.segment,
           'circo',
           CASE u.segment WHEN '1986' THEN :'debut_86'::date
                          ELSE :'debut_12'::date END,
           CASE u.segment WHEN '1986' THEN :'fin_86'::date
                          ELSE :'fin_12'::date END
    FROM   om_circo_unique u
    RETURNING om_membership_id
)
INSERT INTO om_trace (quoi, cle)
SELECT 'membership_circo', om_membership_id::text FROM ins;

ANALYZE om_atom; ANALYZE om_unit; ANALYZE om_membership;

-- ---------------------------------------------------------------------------
-- 7. om_snapshot() : même signature que snapshot(), un SRID de plus
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION om_snapshot(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (unit_id text, niveau text, dep char(3), nom text,
               n_atomes bigint, atomes text[])
LANGUAGE sql STABLE AS $$
    SELECT u.unit_id, u.niveau, u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           array_agg(m.atom_id ORDER BY m.atom_id)
    FROM   om_membership m
    JOIN   om_unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    LEFT   JOIN om_unit_version uv
           ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    WHERE  m.niveau = p_niveau AND m.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION om_snapshot(date, text) IS
    'Composition des unités d''outre-mer à une date. Géométries en 4326 : '
    'les surfaces se mesurent en ST_Area(geom::geography), jamais ST_Area(geom).';

CREATE OR REPLACE FUNCTION om_snapshot_geom(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (unit_id text, dep char(3), nom text, geom geometry(MultiPolygon, 4326))
LANGUAGE sql STABLE AS $$
    SELECT u.unit_id, u.dep, coalesce(uv.nom, u.nom),
           ST_Multi(ST_UnaryUnion(ST_Collect(g.geom)))
    FROM   om_membership m
    JOIN   om_unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    JOIN   om_atom_geom g ON g.atom_id = m.atom_id
    LEFT   JOIN om_unit_version uv
           ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    WHERE  m.niveau = p_niveau AND m.periode @> p_date
    GROUP  BY u.unit_id, u.dep, coalesce(uv.nom, u.nom);
$$;

-- ---------------------------------------------------------------------------
-- 8. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 1. Ce qui a été posé ==='
SELECT quoi, count(*) FROM om_trace GROUP BY quoi ORDER BY 1;

\echo ''
\echo '=== 2. Communes par département (attendu 32/34/22/24/17 = 129) ==='
SELECT dep, count(*) AS communes,
       count(*) FILTER (WHERE multi) AS multicantonales
FROM   om_atom GROUP BY dep ORDER BY dep;

\echo ''
\echo '=== 3. Surfaces, en geography (attendu ~1631/1104/83824/2502/362 km²) ==='
SELECT a.dep, round(sum(ST_Area(g.geom::geography))/1e6) AS km2
FROM   om_atom a JOIN om_atom_geom g ON g.atom_id = a.atom_id
GROUP  BY a.dep ORDER BY a.dep;

\echo ''
\echo '--- recouvrement : somme - union, doit valoir 0 km² ---'
SELECT round((sum(ST_Area(g.geom::geography))
              - ST_Area(ST_Union(g.geom)::geography))/1e6) AS km2_recouvres
FROM   om_atom_geom g;

\echo ''
\echo '=== 4. Rattachement cantonal (attendu 85 communes, 27+1 en attente) ==='
SELECT (SELECT count(DISTINCT atom_id) FROM om_membership WHERE niveau='canton')
         AS communes_rattachees,
       (SELECT count(*) FROM om_atom WHERE multi) AS en_attente_de_decoupage;

\echo ''
\echo '--- les communes en attente, et leur trame IRIS ---'
-- Une table absente n'est pas un compte à zéro : c'est une erreur. Le NOTICE
-- en tête prévenait, il ne suffisait pas — la requête cassait quand même.
SELECT to_regclass('histgis.iris_om') IS NOT NULL AS a_iris \gset
\if :a_iris
SELECT a.dep, a.atom_id, a.nom,
       coalesce((SELECT count(*) FROM iris_om i
                 WHERE i.code_insee = a.atom_id), 0) AS iris
FROM   om_atom a WHERE a.multi ORDER BY a.dep, a.atom_id;
\else
SELECT a.dep, a.atom_id, a.nom FROM om_atom a
WHERE  a.multi ORDER BY a.dep, a.atom_id;
\echo ''
\echo '  (colonne IRIS omise : histgis.iris_om absente. Pour l''avoir :'
\echo '   python3 cartes/recupere_iris_outremer.py --charger)'
\endif

\echo ''
-- ATTENDU CORRIGÉ LE 6 SEPTEMBRE 2026, PREMIER PASSAGE RÉEL DU FICHIER :
-- `4+4+2+6` en 2012, et non `4+4+2+7`. La Réunion a bien sept circonscriptions
-- depuis 2012 ; la **1re n'est composée que de Saint-Denis** (97411), commune
-- elle-même partagée entre deux circonscriptions et donc écartée par le
-- `HAVING count(DISTINCT circo) = 1` du § 6. Sans un seul membre, l'unité n'est
-- pas créée : elle ne devient pas vide, elle n'existe pas.
--
-- Ce n'est pas un défaut de filtrage à corriger. Une circonscription
-- ENTIÈREMENT CONTENUE DANS UNE COMMUNE est inexprimable dans un modèle dont la
-- maille de rattachement est la commune — le même mur qu'à Paris, où le
-- découpage de 2009 coupe à l'intérieur des arrondissements (`ETAT.md` § 6.5).
-- Elle demande la trame IRIS, comme les 28 multicantonales du § 5.
--
-- *Une unité plus fine que la maille de rattachement ne se perd pas par erreur ;
-- elle est inexprimable, et cela se déclare au lieu de se rattraper.*
--
-- L'attendu de 7 venait du nombre réel de circonscriptions. Le laisser aurait
-- fait crier cette ligne à chaque passage pour une raison connue et sans
-- correctif — et une recette qui crie toujours cesse d'être lue.
\echo '=== 5. Circonscriptions (attendu 1986 : 4+4+2+5 ; 2012 : 4+4+2+6) ==='
\echo '    (974 : 6 et non 7 — la 1re circo est incluse dans Saint-Denis, voir'
\echo '     la note ci-dessus et RESTE_A_FAIRE.md § 0 bis)'
SELECT segment_depuis, dep, count(*) AS circos
FROM   om_unit WHERE niveau = 'circo'
GROUP  BY segment_depuis, dep ORDER BY segment_depuis, dep;

\echo ''
\echo '--- communes partagées entre deux circonscriptions, donc écartées ---'
SELECT s.segment, s.insee, a.nom, count(DISTINCT s.circo) AS n_circos
FROM   om_circo_src s JOIN om_atom a ON a.atom_id = s.insee
GROUP  BY s.segment, s.insee, a.nom HAVING count(DISTINCT s.circo) > 1
ORDER  BY s.segment, s.insee;

\echo ''
\echo '=== 6. Intégrité ==='
\echo '--- chevauchements de membership (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   om_membership a JOIN om_membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.om_membership_id < b.om_membership_id AND a.periode && b.periode;

\echo '--- géométries invalides (doit valoir 0) ---'
SELECT count(*) AS invalides FROM om_atom_geom WHERE NOT ST_IsValid(geom);

\echo '--- atomes sans géométrie (doit valoir 0) ---'
SELECT count(*) AS sans_geom FROM om_atom a
WHERE NOT EXISTS (SELECT 1 FROM om_atom_geom g WHERE g.atom_id = a.atom_id);

\echo '--- SRID (doit valoir 4326 partout) ---'
SELECT DISTINCT ST_SRID(geom) AS srid FROM om_atom_geom;

\echo ''
\echo '=== 7. Un exemple, pour voir ==='
SELECT unit_id, dep, nom, n_atomes
FROM   om_snapshot('2012-06-01', 'circo') ORDER BY unit_id;
-- fin du § 40
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 126 — ancien 126_outremer_circo_1946_1986.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e126
-- ============================================================================
-- histgis — outremer.sql § 126 : les circonscriptions des quatre
--           DOM entre la départementalisation et 1986
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=126 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=126 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=126 -f sql/outremer.sql
--
-- LE TROU
-- =======
-- `40` ne pose que 1986 et 2012 : de 1946 au 24 novembre 1986, la Guadeloupe,
-- la Martinique, la Guyane et La Réunion n'avaient aucune circonscription.
--
-- CE QUE CE FICHIER POSE
-- ======================
-- * [1946-03-19, 1958-01-01) — le scrutin de liste départemental de la
--   Quatrième République, comme `122` en métropole : une unité par DOM,
--   régime `liste`. La borne basse est la départementalisation (loi du
--   19 mars 1946), celle des cantons de `40` ; la haute est celle de `122`.
-- * [1958-01-01, 1986-11-24) — l'ordonnance de 1958 : Guadeloupe 3,
--   Martinique 3, La Réunion 3, Guyane 1. Bornes de `113`.
--
-- LA SOURCE (1958-1986)
-- =====================
-- Gaudillère, cartes « 1958-1986 » de la Guadeloupe, de la Martinique et de
-- La Réunion (photos 134, 136 et 139 de `photos/1940_1995/`), lues le
-- 24 octobre 2026. Le fond est communal et aucune commune n'est divisée. Les
-- îles hors carte viennent des notes de la planche de la Guadeloupe :
-- « Marie-Galante, Saint-Barthélemy et Saint-Martin : 3ème circonscription.
-- Les Saintes : 2ème circonscription. La Désirade : 1ère circonscription. »
-- (Saint-Barthélemy et Saint-Martin ne sont pas dans la trame GEOFLA 2015.)
-- La Guyane n'élit qu'un député jusqu'en 1986 : une unité pour le
-- département entier. Cilaos, détachée de Saint-Louis en 1965, est rangée
-- avec elle (2e) ; la trame n'ayant pas de date, elle porte cette
-- circonscription dès 1958.
--
-- Mayotte n'est pas département avant 2011 : rien n'est posé.
--
-- Réversible : `om_circo_1946_trace`. Rejouable. À jouer APRÈS `40`, qui
-- recrée les tables `om_*` et effacerait ce passage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set debut_dep '1946-03-19'
\set bascule   '1958-01-01'
\set debut_86  '1986-11-24'

CREATE TABLE IF NOT EXISTS om_circo_1946_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership m
 WHERE EXISTS (SELECT 1 FROM om_circo_1946_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text);
DELETE FROM om_unit_version v
 WHERE EXISTS (SELECT 1 FROM om_circo_1946_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM om_unit u
 WHERE EXISTS (SELECT 1 FROM om_circo_1946_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM om_circo_1946_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t126_dep;
CREATE TEMP TABLE t126_dep (dep text, nom text);
INSERT INTO t126_dep VALUES ('971','Guadeloupe'), ('972','Martinique'),
                            ('973','Guyane'), ('974','La Réunion');

-- 1958-1986 : département, circonscription, INSEE, nom lu
DROP TABLE IF EXISTS t126_lu;
CREATE TEMP TABLE t126_lu (dep text, circo int, insee text, nom text);
INSERT INTO t126_lu VALUES
-- Guadeloupe — Grande-Terre et Pointe-à-Pitre, plus La Désirade
('971',1,'97120','Pointe-à-Pitre'), ('971',1,'97113','Le Gosier'),
('971',1,'97128','Sainte-Anne'), ('971',1,'97125','Saint-François'),
('971',1,'97117','Le Moule'), ('971',1,'97119','Petit-Canal'),
('971',1,'97122','Port-Louis'), ('971',1,'97102','Anse-Bertrand'),
('971',1,'97110','La Désirade'),
-- Les Abymes, Morne-à-l'Eau, le nord et l'est de la Basse-Terre, Les Saintes
('971',2,'97101','Les Abymes'), ('971',2,'97116','Morne-à-l''Eau'),
('971',2,'97129','Sainte-Rose'), ('971',2,'97115','Lamentin'),
('971',2,'97103','Baie-Mahault'), ('971',2,'97118','Petit-Bourg'),
('971',2,'97114','Goyave'), ('971',2,'97107','Capesterre-Belle-Eau'),
('971',2,'97130','Terre-de-Bas'), ('971',2,'97131','Terre-de-Haut'),
-- La côte sous le vent, Basse-Terre, Marie-Galante
('971',3,'97111','Deshaies'), ('971',3,'97121','Pointe-Noire'),
('971',3,'97106','Bouillante'), ('971',3,'97134','Vieux-Habitants'),
('971',3,'97104','Baillif'), ('971',3,'97105','Basse-Terre'),
('971',3,'97124','Saint-Claude'), ('971',3,'97109','Gourbeyre'),
('971',3,'97133','Vieux-Fort'), ('971',3,'97132','Trois-Rivières'),
('971',3,'97112','Grand-Bourg'), ('971',3,'97108','Capesterre-de-Marie-Galante'),
('971',3,'97126','Saint-Louis'),
-- Martinique — le nord et la côte caraïbe jusqu'à Schœlcher
('972',1,'97211','Grand''Rivière'), ('972',1,'97215','Macouba'),
('972',1,'97203','Basse-Pointe'), ('972',1,'97219','Le Prêcheur'),
('972',1,'97201','L''Ajoupa-Bouillon'), ('972',1,'97214','Le Lorrain'),
('972',1,'97216','Le Marigot'), ('972',1,'97225','Saint-Pierre'),
('972',1,'97218','Le Morne-Rouge'), ('972',1,'97228','Sainte-Marie'),
('972',1,'97204','Le Carbet'), ('972',1,'97208','Fonds-Saint-Denis'),
('972',1,'97233','Le Morne-Vert'), ('972',1,'97234','Bellefontaine'),
('972',1,'97205','Case-Pilote'), ('972',1,'97229','Schœlcher'),
('972',1,'97212','Gros-Morne'), ('972',1,'97230','La Trinité'),
-- Fort-de-France, Saint-Joseph, Le Lamentin
('972',2,'97209','Fort-de-France'), ('972',2,'97224','Saint-Joseph'),
('972',2,'97213','Le Lamentin'),
-- le sud
('972',3,'97222','Le Robert'), ('972',3,'97210','Le François'),
('972',3,'97207','Ducos'), ('972',3,'97223','Saint-Esprit'),
('972',3,'97232','Le Vauclin'), ('972',3,'97220','Rivière-Pilote'),
('972',3,'97217','Le Marin'), ('972',3,'97226','Sainte-Anne'),
('972',3,'97227','Sainte-Luce'), ('972',3,'97221','Rivière-Salée'),
('972',3,'97206','Le Diamant'), ('972',3,'97231','Les Trois-Îlets'),
('972',3,'97202','Les Anses-d''Arlet'),
-- La Réunion — le nord et l'est jusqu'à Saint-Benoît
('974',1,'97411','Saint-Denis'), ('974',1,'97418','Sainte-Marie'),
('974',1,'97420','Sainte-Suzanne'), ('974',1,'97409','Saint-André'),
('974',1,'97402','Bras-Panon'), ('974',1,'97421','Salazie'),
('974',1,'97410','Saint-Benoît'),
-- l'ouest
('974',2,'97407','Le Port'), ('974',2,'97408','La Possession'),
('974',2,'97415','Saint-Paul'), ('974',2,'97423','Les Trois-Bassins'),
('974',2,'97413','Saint-Leu'), ('974',2,'97401','Les Avirons'),
('974',2,'97404','L''Étang-Salé'), ('974',2,'97414','Saint-Louis'),
('974',2,'97403','Entre-Deux'), ('974',2,'97424','Cilaos'),
-- le sud et l'est sauvage
('974',3,'97406','La Plaine-des-Palmistes'), ('974',3,'97419','Sainte-Rose'),
('974',3,'97417','Saint-Philippe'), ('974',3,'97412','Saint-Joseph'),
('974',3,'97405','Petite-Île'), ('974',3,'97416','Saint-Pierre'),
('974',3,'97422','Le Tampon');
-- Guyane : le département entier
INSERT INTO t126_lu
SELECT '973', 1, atom_id, nom FROM om_atom WHERE dep = '973';

\echo ''
\echo '=== 1. Lecture : chaque commune une fois, chaque DOM entier ==='
\echo '    (attendu 32 / 34 / 22 / 24, absentes 0, inconnues 0)'
SELECT l.dep, count(*) AS lues, count(DISTINCT l.insee) AS distinctes,
       count(DISTINCT l.circo) AS circos,
       (SELECT count(*) FROM om_atom a WHERE a.dep = l.dep) AS communes_base,
       (SELECT count(*) FROM om_atom a WHERE a.dep = l.dep
           AND a.atom_id NOT IN (SELECT insee FROM t126_lu)) AS absentes,
       count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM om_atom a
                                           WHERE a.atom_id = l.insee)) AS inconnues
  FROM t126_lu l GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 1 bis. Noms lus contre noms de la trame (pour relecture) ==='
SELECT l.insee, l.nom AS lu, a.nom AS trame
  FROM t126_lu l JOIN om_atom a ON a.atom_id = l.insee
 WHERE l.dep <> '973'
   AND upper(translate(replace(replace(l.nom, 'œ', 'oe'), '''', ' '),
                       'àâéèêîôûüçÀÂÉÈÊÎÔÛÜÇ-', 'aaeeeiouucAAEEEIOUUC '))
       <> upper(translate(replace(a.nom, '''', ' '), '-', ' '));

DROP TABLE IF EXISTS t126_pose;
CREATE TEMP TABLE t126_pose AS
SELECT a.atom_id, a.dep, a.dep || '-L@1946' AS unit_id,
       :'debut_dep'::date AS valid_from, :'bascule'::date AS valid_to
  FROM om_atom a WHERE a.dep IN (SELECT dep FROM t126_dep)
UNION ALL
SELECT l.insee, l.dep, l.dep || '-' || lpad(l.circo::text, 2, '0') || '@1958',
       :'bascule'::date, :'debut_86'::date
  FROM t126_lu l;

\echo ''
\echo '=== 2. Garde-fou : périodes déjà prises (attendu : zéro) ==='
DROP TABLE IF EXISTS t126_pris;
CREATE TEMP TABLE t126_pris AS
SELECT p.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM t126_pose p
  JOIN om_membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                      AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
SELECT * FROM t126_pris;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t126_lu l
     WHERE NOT EXISTS (SELECT 1 FROM om_atom a WHERE a.atom_id = l.insee);
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) lue(s) inconnue(s). Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t126_lu GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) lue(s) deux fois. Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM om_atom a
     WHERE a.dep IN ('971','972','973','974')
       AND NOT EXISTS (SELECT 1 FROM t126_lu l WHERE l.insee = a.atom_id);
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) de la trame non lue(s). Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM t126_pris;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) existent déjà. Recette 2.', n; END IF;
END $$;

WITH u AS (
    SELECT d.dep, d.dep || '-L@1946' AS unit_id, d.dep || '-L' AS code,
           'liste' AS regime, 1946 AS seg,
           d.nom || ' — scrutin de liste départemental' AS nom,
           :'debut_dep'::date AS du, :'bascule'::date AS au
      FROM t126_dep d
    UNION ALL
    SELECT DISTINCT l.dep, l.dep || '-' || lpad(l.circo::text, 2, '0') || '@1958',
           l.dep || '-' || lpad(l.circo::text, 2, '0'), 'uninominal', 1958,
           CASE WHEN l.dep = '973' THEN 'Guyane — circonscription unique'
                ELSE l.circo || CASE l.circo WHEN 1 THEN 're' ELSE 'e' END
                     || ' circonscription' END,
           :'bascule'::date, :'debut_86'::date
      FROM t126_lu l
), iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT unit_id, 'circo', dep, code, regime, seg, nom FROM u
    RETURNING unit_id
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM u
    RETURNING unit_id
)
INSERT INTO om_circo_1946_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t126_pose
    RETURNING om_membership_id
)
INSERT INTO om_circo_1946_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;

ANALYZE om_unit; ANALYZE om_membership;

\echo ''
\echo '=== 3. Posé ==='
SELECT quoi, count(*) FROM om_circo_1946_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 4. Communes sans circonscription, par DOM et par date (attendu : 0 hors Mayotte) ==='
SELECT a.dep, d,
       count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM om_membership m WHERE m.atom_id = a.atom_id
              AND m.niveau = 'circo' AND m.periode @> d)) AS sans_circo,
       count(*) AS communes
  FROM om_atom a,
       unnest(ARRAY['1950-06-01','1962-06-01','1975-06-01','1986-06-01',
                    '1990-06-01']::date[]) d
 GROUP BY 1, 2 ORDER BY 1, 2;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 126
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 129 — ancien 129_outremer_villes_partagees.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e129
-- ============================================================================
-- histgis — outremer.sql § 129 : les villes d'outre-mer
--           partagées entre plusieurs cantons ou circonscriptions
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=129 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=129 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=129 -f sql/outremer.sql
--
-- LE TROU
-- =======
-- `40` ne rattache une commune qu'à un canton ou une circonscription unique.
-- Les 27 communes multicantonales des quatre DOM (Saint-Denis, Fort-de-France,
-- Cayenne, Pointe-à-Pitre, Les Abymes…) n'avaient donc AUCUN canton, de 1946 à
-- 2013, et sortaient blanches ; de même Fort-de-France pour la circonscription
-- de 1986 (2e et 3e) et Saint-Denis de La Réunion pour celle de 2012 (1re et
-- 6e). Un atome par commune : la coupe intracommunale est inexprimable dans
-- `om_*` (RESTE_A_FAIRE § 0 bis b).
--
-- CE QUE CE FICHIER POSE
-- ======================
-- La convention de la métropole pour une ville non découpée — « Moulins
-- (1-2) », « Nice (1-2-3) » : une unité qui réunit les cantons (ou les
-- circonscriptions) que la ville partage, nommée pour le dire, sur la même
-- fenêtre que les autres rattachements du niveau. La ville est dessinée, sa
-- couleur ne prétend pas à un canton unique, et l'export la compte déjà parmi
-- les `n_partagees` (`om_atom.multi`).
--
-- Le nom ne donne pas le NOMBRE de cantons : c'est celui de 2015 (Saint-Denis
-- en a neuf), que la fenêtre fait remonter à 1946 ; le nombre de 1946 n'est
-- pas connu ici.
--
-- Réversible : `om_partage_trace`. Rejouable. Après `40` et `126`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS om_partage_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership m
 WHERE EXISTS (SELECT 1 FROM om_partage_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text);
DELETE FROM om_unit_version v
 WHERE EXISTS (SELECT 1 FROM om_partage_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM om_unit u
 WHERE EXISTS (SELECT 1 FROM om_partage_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM om_partage_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- Les noms, écrits comme le reste du dépôt (la trame est en capitales)
DROP TABLE IF EXISTS t129_nom;
CREATE TEMP TABLE t129_nom (insee text, nom text);
INSERT INTO t129_nom VALUES
('97101','Les Abymes'), ('97105','Basse-Terre'), ('97107','Capesterre-Belle-Eau'),
('97113','Le Gosier'), ('97116','Morne-à-l''Eau'), ('97117','Le Moule'),
('97118','Petit-Bourg'), ('97120','Pointe-à-Pitre'), ('97128','Sainte-Anne'),
('97129','Sainte-Rose'),
('97209','Fort-de-France'), ('97210','Le François'), ('97213','Le Lamentin'),
('97222','Le Robert'), ('97228','Sainte-Marie'), ('97229','Schœlcher'),
('97302','Cayenne'),
('97407','Le Port'), ('97409','Saint-André'), ('97410','Saint-Benoît'),
('97411','Saint-Denis'), ('97412','Saint-Joseph'), ('97413','Saint-Leu'),
('97414','Saint-Louis'), ('97415','Saint-Paul'), ('97416','Saint-Pierre'),
('97422','Le Tampon');

-- 1. Cantons : les communes `multi` des quatre DOM sans aucun canton, sur la
--    fenêtre des cantons de `40`
DROP TABLE IF EXISTS t129_pose;
CREATE TEMP TABLE t129_pose AS
SELECT a.atom_id, a.dep, 'canton'::text AS niveau,
       a.dep || '-V' || a.atom_id AS unit_id, 'V' || a.atom_id AS code,
       NULL::text AS regime, NULL::int AS seg,
       n.nom || ' (ville à plusieurs cantons, non découpée)' AS nom,
       (SELECT min(valid_from) FROM om_membership WHERE niveau = 'canton') AS du,
       (SELECT max(valid_to)   FROM om_membership WHERE niveau = 'canton') AS au
  FROM om_atom a JOIN t129_nom n ON n.insee = a.atom_id
 WHERE a.multi AND a.dep IN ('971','972','973','974')
   AND NOT EXISTS (SELECT 1 FROM om_membership m
                    WHERE m.atom_id = a.atom_id AND m.niveau = 'canton');

-- 2. Circonscriptions : un segment de `40` (1986 ou 2012) sans rattachement,
--    alors que le fichier du ministère donne plusieurs circonscriptions
INSERT INTO t129_pose
SELECT a.atom_id, a.dep, 'circo', a.dep || '-V' || a.atom_id || '@' || s.segment,
       a.dep || '-V' || a.atom_id, 'uninominal',
       CASE s.segment WHEN '1986' THEN 1986 ELSE 2009 END,
       n.nom || ' (partagée entre les circonscriptions '
         || string_agg(DISTINCT s.circo, ', ' ORDER BY s.circo) || ')',
       CASE s.segment WHEN '1986' THEN '1986-11-24'::date ELSE '2012-06-10'::date END,
       CASE s.segment WHEN '1986' THEN '2012-06-10'::date ELSE '2013-01-01'::date END
  FROM om_atom a
  JOIN t129_nom n ON n.insee = a.atom_id
  JOIN om_circo_src s ON s.insee = a.atom_id
 WHERE a.dep IN ('971','972','973','974')
   AND NOT EXISTS (SELECT 1 FROM om_membership m
                    WHERE m.atom_id = a.atom_id AND m.niveau = 'circo'
                      AND m.valid_from = CASE s.segment WHEN '1986' THEN '1986-11-24'::date
                                                         ELSE '2012-06-10'::date END)
 GROUP BY a.atom_id, a.dep, s.segment, n.nom
HAVING count(DISTINCT s.circo) > 1;

\echo ''
\echo '=== 1. Ce qui sera posé ==='
SELECT niveau, dep, count(*) AS communes, string_agg(nom, ' ; ' ORDER BY atom_id) AS unites
  FROM t129_pose GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 2. Garde-fou : périodes déjà prises (attendu : zéro) ==='
DROP TABLE IF EXISTS t129_pris;
CREATE TEMP TABLE t129_pris AS
SELECT p.atom_id, m.unit_id FROM t129_pose p
  JOIN om_membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                      AND m.periode && daterange(p.du, p.au, '[)');
SELECT * FROM t129_pris;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t129_pris;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) existent déjà. Recette 2.', n; END IF;
END $$;

WITH iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT unit_id, niveau, dep, code, regime, seg, nom FROM t129_pose
    RETURNING unit_id
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t129_pose
    RETURNING unit_id
)
INSERT INTO om_partage_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t129_pose
    RETURNING om_membership_id
)
INSERT INTO om_partage_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;

ANALYZE om_unit; ANALYZE om_membership;

\echo ''
\echo '=== 3. Communes des quatre DOM sans canton ou sans circonscription (attendu : 0) ==='
SELECT a.dep, d,
       count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM om_membership m WHERE m.atom_id = a.atom_id
                        AND m.niveau = 'canton' AND m.periode @> d)) AS sans_canton,
       count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM om_membership m WHERE m.atom_id = a.atom_id
                        AND m.niveau = 'circo' AND m.periode @> d)) AS sans_circo
  FROM om_atom a, unnest(ARRAY['1950-06-01','1975-06-01','1990-06-01','2012-07-01']::date[]) d
 WHERE a.dep IN ('971','972','973','974')
 GROUP BY 1, 2 ORDER BY 1, 2;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 129
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 135 — ancien 135_pacifique.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e135
-- ============================================================================
-- histgis — outremer.sql § 135 : la Polynésie française et la Nouvelle-Calédonie
--
--   cd ~/Téléchargements/projet_carte
--   bash sql/charger_pacifique.sh                                   -- trames
--   psql -d histgis -v etape=135 -f sql/outremer.sql                        -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=135 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=135 -f sql/outremer.sql
--
-- CE QUE CE FICHIER POSE
-- ======================
-- Dans l'espace `om_*` de `40` — 4326, `dep` sur trois caractères — deux
-- territoires de plus : 48 communes polynésiennes (987) et 33 calédoniennes
-- (988), avec leurs circonscriptions législatives de 1945 à 2012. Pas de
-- cantons : ni l'un ni l'autre territoire n'en a jamais eu.
--
-- LES TRAMES, ET LEURS LICENCES
-- =============================
-- Voir l'en-tête de `charger_pacifique.sh`. En bref : ISPF (ODbL) pour la
-- Polynésie, data.gouv.nc (Licence Ouverte 2.0) pour la Nouvelle-Calédonie ;
-- le `.gdb` du DITTT, sous CGU non commerciales, n'est pas lu. La source de
-- chaque forme est écrite dans `om_atom_geom.source` (`ispf2021`, `gnc2024`),
-- et c'est elle que l'export et la page lisent pour citer la bonne trame.
--
-- La forme posée est `geom_carte`, pas `geom` : `sql/trame_pacifique.py`
-- recoud la trame calédonienne, dont les communes voisines ne partagent plus
-- leurs limites (simplifiées une à une par le portail), et allège les deux à
-- 20 m sans défaire le partage des limites. Ni l'une ni l'autre ne déplace une
-- limite au-delà de cette tolérance ; le pourquoi est en tête du script.
--
-- Les codes INSEE sont `987` || IDCom de l'ISPF (Anaa 98711 … Uturoa 98758,
-- Papeete 98735) et le `code_com` du portail calédonien tel quel (Belep 98801
-- … Kouaoua 98833). Les noms sont ceux du Code officiel géographique, qui
-- sont aussi ceux des textes électoraux : l'ISPF écrit « Faa'a » et
-- « Bora Bora », la loi « Faaa » et « Bora-Bora ».
--
-- LES CIRCONSCRIPTIONS, ET LEURS SOURCES
-- ======================================
-- * [1945-10-21, 1978-03-12) — un député par territoire, circonscription
--   unique. La borne basse est l'élection de la première Constituante, où la
--   Nouvelle-Calédonie et les Établissements français de l'Océanie élisent
--   leur premier député (Charles Vernier pour l'Océanie). Avant, aucun siège :
--   ce n'est pas une lacune, il n'y a rien à poser.
-- * [1978-03-12, 1986-11-24) — loi n° 77-1340 du 8 décembre 1977 (JO
--   p. 5727), deux députés par territoire. Tableau annexé lu dans le texte
--   adopté par l'Assemblée le 6 octobre 1977 (Sénat, n° 7, 1977-1978), dont
--   l'article qui le porte a été voté conforme par le Sénat le 27 octobre
--   (Sénat, T.A. n° 6). La loi prend effet au renouvellement suivant : premier
--   tour du 12 mars 1978, comme `40` fait basculer 2012 au 10 juin.
--     Nouvelle-Calédonie : 1re « Est-Loyauté » (et les ressortissants français
--     des Nouvelles-Hébrides, sans territoire à dessiner), 2e « Ouest ».
--     Polynésie : 1re « Ouest et Sud », 2e « Est », définies en partie par
--     subdivisions administratives (Îles Sous-le-Vent, Australes ; Tuamotu-
--     Gambier, Marquises) — que la trame de l'ISPF porte commune par commune.
-- * [1986-11-24, 2013-01-01) pour la Nouvelle-Calédonie, [1986-11-24,
--   2012-06-10) pour la Polynésie — loi n° 86-1197 du 24 novembre 1986, tableau
--   n° 2, lu dans le texte définitif (Sénat, T.A. n° 6, 1986-1987). Borne basse
--   de `113` et `126`. Les législatives du 16 mars 1986, à la proportionnelle
--   sur le territoire entier (loi n° 85-691), ne sont pas posées : `113` et
--   `126` ne les posent pas non plus, et les deux espaces doivent dire la
--   même chose à la même date.
-- * [2012-06-10, 2013-01-01) pour la Polynésie — ordonnance n° 2009-935 du
--   29 juillet 2009, tableau n° 1 bis : trois circonscriptions. La
--   Nouvelle-Calédonie y est « sans changement » : ses unités de 1986 courent
--   donc jusqu'au bout de la période, sans segment 2012.
--
-- Kouaoua (98833) n'existe que depuis le 28 avril 1995, détachée de Canala.
-- Son atome suit donc Canala avant cette date : unique, puis Est-Loyauté, puis
-- 2e — c'est la circonscription de son territoire, non de la commune, et la
-- base n'a pas d'autre maille. Son nom, lui, est anachronique avant 1995.
--
-- CE QUE CE FICHIER NE FAIT PAS
-- =============================
-- Pas de géométrie datée : la trame est un instantané récent, comme GEOFLA
-- 2015 pour les DOM. Les communes polynésiennes datent de 1972 (Papeete est
-- plus ancienne), les calédoniennes de 1961-1969 : avant, l'atome est un
-- morceau de territoire nommé d'après la commune qui l'occupera.
--
-- Pas de Wallis-et-Futuna : pas de commune de droit, pas de trame ouverte.
--
-- Réversible : `om_pacifique_trace`. Rejouable. À jouer APRÈS `40`, qui
-- recrée les tables `om_*` et effacerait ce passage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set debut_45  '1945-10-21'
\set debut_78  '1978-03-12'
\set debut_86  '1986-11-24'
\set debut_12  '2012-06-10'
\set fin_12    '2013-01-01'

DO $$
BEGIN
    IF to_regclass('histgis.om_atom') IS NULL THEN
        RAISE EXCEPTION 'om_atom absente : jouer outremer.sql § 40 d''abord.';
    END IF;
    IF to_regclass('histgis.om_pf_src') IS NULL
       OR to_regclass('histgis.om_nc_src') IS NULL THEN
        RAISE EXCEPTION 'om_pf_src ou om_nc_src absente : lancer '
                        'bash sql/charger_pacifique.sh.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                    WHERE table_schema = 'histgis' AND column_name = 'geom_carte'
                      AND table_name IN ('om_pf_src', 'om_nc_src')
                   HAVING count(*) = 2) THEN
        RAISE EXCEPTION 'geom_carte absente : charger_pacifique.sh n''est pas '
                        'allé jusqu''à trame_pacifique.py.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS om_pacifique_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership m
 WHERE EXISTS (SELECT 1 FROM om_pacifique_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text);
DELETE FROM om_unit_version v
 WHERE EXISTS (SELECT 1 FROM om_pacifique_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM om_unit u
 WHERE EXISTS (SELECT 1 FROM om_pacifique_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
-- `om_atom_geom` suit par ON DELETE CASCADE
DELETE FROM om_atom a
 WHERE EXISTS (SELECT 1 FROM om_pacifique_trace t
                WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
DELETE FROM om_pacifique_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- ---------------------------------------------------------------------------
-- 1. Les communes : code, nom du COG, source
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t135_com;
CREATE TEMP TABLE t135_com (insee text PRIMARY KEY, nom text NOT NULL);
INSERT INTO t135_com VALUES
('98711','Anaa'), ('98712','Arue'), ('98713','Arutua'), ('98714','Bora-Bora'),
('98715','Faaa'), ('98716','Fakarava'), ('98717','Fangatau'),
('98718','Fatu-Hiva'), ('98719','Gambier'), ('98720','Hao'),
('98721','Hikueru'), ('98722','Hitiaa O Te Ra'), ('98723','Hiva-Oa'),
('98724','Huahine'), ('98725','Mahina'), ('98726','Makemo'),
('98727','Manihi'), ('98728','Maupiti'), ('98729','Moorea-Maiao'),
('98730','Napuka'), ('98731','Nuku-Hiva'), ('98732','Nukutavake'),
('98733','Paea'), ('98734','Papara'), ('98735','Papeete'), ('98736','Pirae'),
('98737','Pukapuka'), ('98738','Punaauia'), ('98739','Raivavae'),
('98740','Rangiroa'), ('98741','Rapa'), ('98742','Reao'),
('98743','Rimatara'), ('98744','Rurutu'), ('98745','Tahaa'),
('98746','Tahuata'), ('98747','Taiarapu-Est'), ('98748','Taiarapu-Ouest'),
('98749','Takaroa'), ('98750','Taputapuatea'), ('98751','Tatakoto'),
('98752','Teva I Uta'), ('98753','Tubuai'), ('98754','Tumaraa'),
('98755','Tureia'), ('98756','Ua-Huka'), ('98757','Ua-Pou'),
('98758','Uturoa'),
('98801','Belep'), ('98802','Boulouparis'), ('98803','Bourail'),
('98804','Canala'), ('98805','Dumbéa'), ('98806','Farino'),
('98807','Hienghène'), ('98808','Houaïlou'), ('98809','L''Île-des-Pins'),
('98810','Kaala-Gomen'), ('98811','Koné'), ('98812','Koumac'),
('98813','La Foa'), ('98814','Lifou'), ('98815','Maré'),
('98816','Moindou'), ('98817','Le Mont-Dore'), ('98818','Nouméa'),
('98819','Ouégoa'), ('98820','Ouvéa'), ('98821','Païta'),
('98822','Poindimié'), ('98823','Ponérihouen'), ('98824','Pouébo'),
('98825','Pouembout'), ('98826','Poum'), ('98827','Poya'),
('98828','Sarraméa'), ('98829','Thio'), ('98830','Touho'), ('98831','Voh'),
('98832','Yaté'), ('98833','Kouaoua');

DROP TABLE IF EXISTS t135_src;
CREATE TEMP TABLE t135_src AS
SELECT '987' || p.idcom::text AS insee, p.commune AS nom_src, p.sub,
       p.geom_carte AS geom, 'ispf2021' AS source
  FROM om_pf_src p
UNION ALL
SELECT n.code_com, n.nom_minus, NULL, n.geom_carte, 'gnc2024'
  FROM om_nc_src n;

\echo ''
\echo '=== 1. Trames : 48 + 33, chaque code une fois, chaque nom reconnu ==='
SELECT left(s.insee, 3) AS dep, count(*) AS communes,
       count(DISTINCT s.insee) AS codes,
       count(*) FILTER (WHERE c.insee IS NULL) AS hors_liste,
       round(sum(ST_Area(s.geom::geography))/1e6) AS km2
  FROM t135_src s LEFT JOIN t135_com c ON c.insee = s.insee
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '--- noms de la trame contre noms retenus (pour relecture) ---'
SELECT s.insee, s.nom_src AS trame, c.nom AS retenu
  FROM t135_src s JOIN t135_com c ON c.insee = s.insee
 WHERE upper(translate(regexp_replace(s.nom_src, '[^[:alpha:]]', '', 'g'),
                       'éèêëïîôöüàâç', 'eeeeiioouaac'))
    <> upper(translate(regexp_replace(c.nom, '[^[:alpha:]]', '', 'g'),
                       'éèêëïîôöüàâçÉÎ', 'eeeeiioouaacEI'))
 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 2. Les circonscriptions, commune par commune
-- ---------------------------------------------------------------------------
-- (dep, segment, numéro, insee). Les deux territoires sont entiers jusqu'en
-- 1978 : la circonscription unique se déduit de la trame, plus bas.
DROP TABLE IF EXISTS t135_lu;
CREATE TEMP TABLE t135_lu (dep text, seg int, circo int, insee text);

-- Polynésie 1978 : par communes et par subdivisions, comme le tableau.
-- Le nom de subdivision vient de la trame de l'ISPF.
INSERT INTO t135_lu
SELECT '987', 1978,
       CASE WHEN s.insee IN ('98735','98715','98738','98733','98734','98752',
                             '98748','98729')            -- Papeete … Moorea-Maiao
              OR s.sub IN ('Iles Sous-Le-Vent','Australes') THEN 1
            WHEN s.insee IN ('98736','98712','98725','98722','98747')
              OR s.sub IN ('Tuamotu-Gambier','Marquises') THEN 2 END,
       s.insee
  FROM t135_src s WHERE s.insee LIKE '987%';

INSERT INTO t135_lu
SELECT '988', 1978,
       CASE WHEN c.insee IN ('98824','98807','98830','98822','98823','98808',
                             '98804','98829','98832','98809','98815','98814',
                             '98820',
                             '98833')            -- Kouaoua, alors dans Canala
            THEN 1 ELSE 2 END,
       c.insee
  FROM t135_com c WHERE c.insee LIKE '988%';

-- 1986 : la Nouvelle-Calédonie par sa 1re (L'Île-des-Pins, Lifou, Maré,
-- Nouméa, Ouvéa), la 2e étant « le reste » — 27 communes nommées, plus
-- Kouaoua, détachée de Canala en 1995.
INSERT INTO t135_lu
SELECT '988', 1986,
       CASE WHEN c.insee IN ('98809','98814','98815','98818','98820')
            THEN 1 ELSE 2 END, c.insee
  FROM t135_com c WHERE c.insee LIKE '988%';

INSERT INTO t135_lu
SELECT '987', 1986,
       CASE WHEN c.nom IN ('Bora-Bora','Faaa','Huahine','Maupiti',
                           'Moorea-Maiao','Paea','Papeete','Punaauia',
                           'Raivavae','Rapa','Rimatara','Rurutu','Tahaa',
                           'Taputapuatea','Tubuai','Tumaraa','Uturoa')
            THEN 1 ELSE 2 END, c.insee
  FROM t135_com c WHERE c.insee LIKE '987%';

INSERT INTO t135_lu
SELECT '987', 2012,
       CASE WHEN c.nom IN ('Anaa','Arue','Arutua','Fakarava','Fangatau',
                           'Fatu-Hiva','Gambier','Hao','Hikueru','Hiva-Oa',
                           'Makemo','Manihi','Moorea-Maiao','Napuka',
                           'Nuku-Hiva','Nukutavake','Papeete','Pirae',
                           'Pukapuka','Rangiroa','Reao','Tahuata','Takaroa',
                           'Tatakoto','Tureia','Ua-Huka','Ua-Pou') THEN 1
            WHEN c.nom IN ('Hitiaa O Te Ra','Mahina','Paea','Papara',
                           'Raivavae','Rapa','Rimatara','Rurutu',
                           'Taiarapu-Est','Taiarapu-Ouest','Teva I Uta',
                           'Tubuai') THEN 2
            WHEN c.nom IN ('Bora-Bora','Faaa','Huahine','Maupiti','Punaauia',
                           'Tahaa','Taputapuatea','Tumaraa','Uturoa') THEN 3
       END, c.insee
  FROM t135_com c WHERE c.insee LIKE '987%';

\echo ''
\echo '=== 2. Lecture : chaque commune une fois par segment, aucune sans circo ==='
\echo '    (attendu 987 : 1978 20+28, 1986 17+31, 2012 27+12+9 ;'
\echo '             988 : 1978 14+19, 1986 5+28)'
SELECT dep, seg, circo, count(*) AS communes
  FROM t135_lu GROUP BY 1, 2, 3 ORDER BY 1, 2, 3;

DROP TABLE IF EXISTS t135_unites;
CREATE TEMP TABLE t135_unites AS
SELECT * FROM (VALUES
  ('987-U@1945', '987', '987-U', 1945, 'Circonscription unique',
   :'debut_45'::date, :'debut_78'::date),
  ('988-U@1945', '988', '988-U', 1945, 'Circonscription unique',
   :'debut_45'::date, :'debut_78'::date),
  ('987-01@1978','987', '987-01', 1978, '1re circonscription (Ouest et Sud)',
   :'debut_78'::date, :'debut_86'::date),
  ('987-02@1978','987', '987-02', 1978, '2e circonscription (Est)',
   :'debut_78'::date, :'debut_86'::date),
  ('988-01@1978','988', '988-01', 1978,
   '1re circonscription (Est-Loyauté)', :'debut_78'::date, :'debut_86'::date),
  ('988-02@1978','988', '988-02', 1978, '2e circonscription (Ouest)',
   :'debut_78'::date, :'debut_86'::date),
  ('987-01@1986','987', '987-01', 1986, '1re circonscription',
   :'debut_86'::date, :'debut_12'::date),
  ('987-02@1986','987', '987-02', 1986, '2e circonscription',
   :'debut_86'::date, :'debut_12'::date),
  ('988-01@1986','988', '988-01', 1986, '1re circonscription',
   :'debut_86'::date, :'fin_12'::date),
  ('988-02@1986','988', '988-02', 1986, '2e circonscription',
   :'debut_86'::date, :'fin_12'::date),
  ('987-01@2012','987', '987-01', 2009, '1re circonscription',
   :'debut_12'::date, :'fin_12'::date),
  ('987-02@2012','987', '987-02', 2009, '2e circonscription',
   :'debut_12'::date, :'fin_12'::date),
  ('987-03@2012','987', '987-03', 2009, '3e circonscription',
   :'debut_12'::date, :'fin_12'::date)
) v (unit_id, dep, code, seg, nom, du, au);

DROP TABLE IF EXISTS t135_pose;
CREATE TEMP TABLE t135_pose AS
SELECT c.insee AS atom_id, left(c.insee, 3) || '-U@1945' AS unit_id
  FROM t135_com c
UNION ALL
SELECT l.insee, l.dep || '-' || lpad(l.circo::text, 2, '0') || '@'
                || CASE l.seg WHEN 1978 THEN '1978' WHEN 1986 THEN '1986'
                              ELSE '2012' END
  FROM t135_lu l;

\echo ''
\echo '=== 3. Garde-fous (attendu : zéro partout) ==='
SELECT (SELECT count(*) FROM t135_lu WHERE circo IS NULL)          AS sans_circo,
       (SELECT count(*) FROM (SELECT dep, seg, insee FROM t135_lu
                               GROUP BY 1, 2, 3 HAVING count(*) > 1) d)
                                                                    AS doublons,
       (SELECT count(*) FROM t135_pose p
         WHERE NOT EXISTS (SELECT 1 FROM t135_unites u
                            WHERE u.unit_id = p.unit_id))           AS unite_inconnue,
       (SELECT count(*) FROM t135_com c
         WHERE NOT EXISTS (SELECT 1 FROM t135_src s WHERE s.insee = c.insee))
                                                                    AS sans_forme,
       (SELECT count(*) FROM om_atom a
         WHERE a.atom_id IN (SELECT insee FROM t135_com))           AS deja_en_base;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t135_lu WHERE circo IS NULL;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) sans circonscription. Recette 2.', n; END IF;
    SELECT count(*) INTO n FROM t135_src s
     WHERE NOT EXISTS (SELECT 1 FROM t135_com c WHERE c.insee = s.insee);
    IF n > 0 THEN RAISE EXCEPTION '% forme(s) hors liste. Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM t135_com c
     WHERE NOT EXISTS (SELECT 1 FROM t135_src s WHERE s.insee = c.insee);
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) sans forme. Recette 3.', n; END IF;
    SELECT count(*) INTO n FROM om_atom a
     WHERE a.atom_id IN (SELECT insee FROM t135_com);
    IF n > 0 THEN RAISE EXCEPTION '% atome(s) déjà en base hors trace. Recette 3.', n; END IF;
END $$;

-- `40` ne connaît qu'une source de forme. On élargit la contrainte plutôt
-- que de la retirer : une valeur imprévue doit continuer d'échouer.
ALTER TABLE om_atom_geom DROP CONSTRAINT IF EXISTS om_atom_geom_source_check;
ALTER TABLE om_atom_geom ADD CONSTRAINT om_atom_geom_source_check
    CHECK (source IN ('geofla2015', 'ispf2021', 'gnc2024'));

WITH ins AS (
    INSERT INTO om_atom (atom_id, dep, nom, multi)
    SELECT c.insee, left(c.insee, 3), c.nom, false FROM t135_com c
    RETURNING atom_id
)
INSERT INTO om_pacifique_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO om_atom_geom (atom_id, geom, source)
SELECT s.insee, s.geom, s.source FROM t135_src s;

WITH iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT unit_id, 'circo', dep, code, 'uninominal', seg, nom FROM t135_unites
    RETURNING unit_id
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t135_unites
    RETURNING unit_id
)
INSERT INTO om_pacifique_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atom_id, p.unit_id, 'circo', u.du, u.au
      FROM t135_pose p JOIN t135_unites u ON u.unit_id = p.unit_id
    RETURNING om_membership_id
)
INSERT INTO om_pacifique_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;

ANALYZE om_atom; ANALYZE om_atom_geom; ANALYZE om_unit; ANALYZE om_membership;

\echo ''
\echo '=== 4. Posé ==='
SELECT quoi, count(*) FROM om_pacifique_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 5. Communes sans circonscription, par date (attendu : 0 partout) ==='
SELECT a.dep, d,
       count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM om_membership m WHERE m.atom_id = a.atom_id
              AND m.niveau = 'circo' AND m.periode @> d)) AS sans_circo,
       count(*) AS communes
  FROM om_atom a,
       unnest(ARRAY['1946-06-01','1977-06-01','1980-06-01','1990-06-01',
                    '2012-12-01']::date[]) d
 WHERE a.dep IN ('987', '988')
 GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 6. Recouvrement : somme - union, doit valoir 0 km² ==='
SELECT a.dep,
       round((sum(ST_Area(g.geom::geography))
              - ST_Area(ST_Union(g.geom)::geography))::numeric/1e6, 1) AS km2_recouvres,
       count(*) FILTER (WHERE NOT ST_IsValid(g.geom)) AS invalides
  FROM om_atom a JOIN om_atom_geom g ON g.atom_id = a.atom_id
 WHERE a.dep IN ('987', '988')
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 7. Pour voir ==='
SELECT unit_id, nom, n_atomes
  FROM om_snapshot('1980-06-01', 'circo') WHERE dep IN ('987','988')
UNION ALL
SELECT unit_id, nom, n_atomes
  FROM om_snapshot('2012-12-01', 'circo') WHERE dep IN ('987','988')
ORDER BY 1;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 135
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 290 — Mayotte, 2011-2012
-- ════════════════════════════════════════════════════════════════════════════
\if :_e290
-- ============================================================================
-- histgis — outremer.sql § 290 : les cantons et circonscriptions de Mayotte
--
--   psql -d histgis -v etape=290 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=290 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=290 -f sql/outremer.sql
--
-- LE TROU : le fichier du ministère que lit `40` ne contient pas Mayotte. Ses
-- 17 communes étaient dessinées sans couleur, sans aucune année servie.
--
-- CANTONS. Un canton par commune, sauf Mamoudzou, partagée en trois (décrets
-- 77-509 du 18 mai 1977 et 94-41 du 13 janvier 1994, cités par Wikipédia,
-- « Liste des cantons de Mayotte »). GEOFLA dit la même chose : le CODE_CANT de
-- chaque commune est celui d'un canton posé par `40`. Mamoudzou suit la
-- convention de `129` : une unité qui réunit ses cantons, nommée pour le dire.
--
-- CIRCONSCRIPTIONS. Ordonnance n° 2009-935 du 29 juillet 2009, tableau lu dans
-- le rapport de l'Assemblée nationale n° 1949 (6 octobre 2009), qui donne
-- « Circonscription unique » pour l'état antérieur, puis :
--   1re : Acoua, Bandraboua, Dzaoudzi, Koungou, Mamoudzou I et II, Mtsamboro,
--         Pamandzi ;
--   2e  : Bandrele, Bouéni, Chiconi, Chirongui, Dembeni, Kani-Kéli,
--         Mamoudzou III, M'Tsangamouji, Ouangani, Sada, Tsingoni.
-- Bascule au 10 juin 2012, comme `40`. Mamoudzou est donc partagée entre les deux.
--
-- FENÊTRE : du 31 mars 2011 (département) au 1er janvier 2013. `291` prolonge
-- jusqu'en 1977, année des premiers cantons et du premier député.
--
-- Réversible, rejouable. Après `40`, qui recrée les tables. Le retrait se fait
-- par département et non par la trace : `40` ne pose aucun rattachement au 976,
-- et ses identifiants repartent de 1 à chaque passage.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set debut_976 '2011-03-31'
\set bascule   '2012-06-10'
\set fin_12    '2013-01-01'

CREATE TABLE IF NOT EXISTS om_mayotte_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership WHERE atom_id LIKE '976%';
DELETE FROM om_unit WHERE dep = '976' AND (niveau = 'circo' OR unit_id LIKE '976-V%');
DELETE FROM om_mayotte_trace;
\endif

\if :{?defaire}
\echo '=== Mayotte retirée. ==='
\else
DROP TABLE IF EXISTS t290_unit;
CREATE TEMP TABLE t290_unit (unit_id text, niveau text, code text, regime text,
                             seg int, nom text, du date, au date);
INSERT INTO t290_unit VALUES
('976-V97611', 'canton', 'V97611', NULL, NULL,
 'Mamoudzou (ville à plusieurs cantons, non découpée)', :'debut_976', :'fin_12'),
('976-01@1986', 'circo', '976-01', 'uninominal', 1986,
 'Mayotte — circonscription unique', :'debut_976', :'bascule'),
('976-01@2012', 'circo', '976-01', 'uninominal', 2009, '1re circonscription', :'bascule', :'fin_12'),
('976-02@2012', 'circo', '976-02', 'uninominal', 2009, '2e circonscription', :'bascule', :'fin_12'),
('976-V97611@2012', 'circo', '976-V97611', 'uninominal', 2009,
 'Mamoudzou (partagée entre les circonscriptions 1, 2)', :'bascule', :'fin_12');

DROP TABLE IF EXISTS t290_pose;
CREATE TEMP TABLE t290_pose AS
SELECT a.atom_id, 'canton'::text AS niveau,
       CASE WHEN a.multi THEN '976-V' || a.atom_id ELSE '976' || s.code_cant END AS unit_id,
       :'debut_976'::date AS du, :'fin_12'::date AS au
  FROM om_atom a JOIN om_commune_src s ON s.insee_com = a.atom_id
 WHERE a.dep = '976'
UNION ALL
SELECT atom_id, 'circo', '976-01@1986', :'debut_976'::date, :'bascule'::date
  FROM om_atom WHERE dep = '976'
UNION ALL
SELECT atom_id, 'circo',
       CASE WHEN atom_id = '97611' THEN '976-V97611@2012'
            -- Acoua, Bandraboua, Dzaoudzi, Koungou, Mtsamboro, Pamandzi
            WHEN atom_id IN ('97601','97602','97608','97610','97612','97615') THEN '976-01@2012'
            -- Bandrele, Bouéni, Chiconi, Chirongui, Dembeni, Kani-Kéli,
            -- M'Tsangamouji, Ouangani, Sada, Tsingoni
            WHEN atom_id IN ('97603','97604','97605','97606','97607','97609',
                             '97613','97614','97616','97617') THEN '976-02@2012' END,
       :'bascule'::date, :'fin_12'::date
  FROM om_atom WHERE dep = '976';

\echo '=== 1. Ce qui sera posé ==='
SELECT p.niveau, p.unit_id, coalesce(t.nom, u.nom) AS unite, p.du, p.au,
       string_agg(a.nom, ', ' ORDER BY a.atom_id) AS communes
  FROM t290_pose p JOIN om_atom a USING (atom_id)
  LEFT JOIN t290_unit t ON t.unit_id = p.unit_id
  LEFT JOIN om_unit u ON u.unit_id = p.unit_id
 GROUP BY 1, 2, 3, 4, 5 ORDER BY 1, 4, 2;

DO $$
DECLARE n int; k int;
BEGIN
    SELECT count(*), count(*) FILTER (WHERE unit_id IS NULL) INTO n, k FROM t290_pose;
    IF n <> 51 OR k > 0 THEN
        RAISE EXCEPTION '% rattachements dont % sans unité ; 51 et 0 attendus '
                        '(17 communes, 3 fois).', n, k;
    END IF;
    -- le canton d'une commune porte son nom : contrôle du code par le nom
    SELECT count(*) INTO n FROM t290_pose p JOIN om_atom a USING (atom_id)
      JOIN om_unit u ON u.unit_id = p.unit_id
     WHERE p.niveau = 'canton' AND u.unit_id NOT LIKE '976-V%' AND u.nom = a.nom;
    IF n <> 16 THEN
        RAISE EXCEPTION '% cantons au nom de leur commune, 16 attendus.', n;
    END IF;
END $$;

\if :{?appliquer}
INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
SELECT unit_id, niveau, '976', code, regime, seg, nom FROM t290_unit;
INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
SELECT unit_id, nom, du, au FROM t290_unit;
INSERT INTO om_mayotte_trace (quoi, cle) SELECT 'unit', unit_id FROM t290_unit;
WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t290_pose
    RETURNING om_membership_id
)
INSERT INTO om_mayotte_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;
\echo '=== 2. Posé ==='
SELECT quoi, count(*) FROM om_mayotte_trace GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 290
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 291 — Mayotte, 1977-2011
-- ════════════════════════════════════════════════════════════════════════════
\if :_e291
-- ============================================================================
-- histgis — outremer.sql § 291 : Mayotte depuis son premier député
--
--   psql -d histgis -v etape=291 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=291 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=291 -f sql/outremer.sql
--
-- Prolonge `290` vers l'arrière, à la demande d'Adrien (25 décembre 2026), sur
-- la règle de `135` : la borne est le premier député, pas le statut.
--
-- * Circonscription unique dès le 13 mars 1977, élection partielle de Younoussa
--   Bamana (Assemblée nationale, base Sycomore ; collège convoqué par le décret
--   77-124, table analytique du JO 1977). Avant, Mayotte relève du territoire
--   des Comores : non posé. Segment 1986 au 24 novembre 1986, comme ailleurs.
-- * Cantons dès le 18 mai 1977 : décret n° 77-509 (JO p. 2836, d'après la table
--   de 1977), élection convoquée le même jour (décret 77-510). Un canton par
--   commune, 17 en tout (Wikipédia ; statoids.com). TEXTE DU DÉCRET NON LU.
-- * Mamoudzou : un canton jusqu'au décret n° 94-41 du 13 janvier 1994, trois
--   ensuite (Wikipédia, cantons de Mamoudzou-1, -2, -3 ; statoids.com). Un
--   article de Wikipédia donne 1985, contre tous les autres : écarté.
--
-- Réversible, rejouable. Après `290`, dont le rejeu efface ce passage.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS om_mayotte_1977_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
DO $$
BEGIN
    IF (SELECT count(*) FROM om_membership
         WHERE atom_id LIKE '976%' AND valid_from >= '2011-03-31') <> 51 THEN
        RAISE EXCEPTION 'Mayotte 2011-2012 absente : jouer § 290 d''abord.';
    END IF;
END $$;

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif
\if :{?retirer}
DELETE FROM om_membership WHERE atom_id LIKE '976%' AND valid_to <= '2011-03-31';
DELETE FROM om_unit_version WHERE unit_id LIKE '976%' AND valid_to <= '2011-03-31';
DELETE FROM om_unit WHERE unit_id IN ('976-M1977', '976-01@1977');
DELETE FROM om_mayotte_1977_trace;
\endif

\if :{?defaire}
\echo '=== Mayotte 1977-2011 retirée. ==='
\else
DROP TABLE IF EXISTS t291_pose;
CREATE TEMP TABLE t291_pose AS
-- seize communes : le canton de 290, prolongé
SELECT m.atom_id, m.niveau, m.unit_id, '1977-05-18'::date AS du, '2011-03-31'::date AS au
  FROM om_membership m
 WHERE m.atom_id LIKE '976%' AND m.atom_id <> '97611' AND m.niveau = 'canton'
   AND m.valid_from = '2011-03-31'
UNION ALL VALUES
('97611', 'canton', '976-M1977',  '1977-05-18'::date, '1994-01-13'::date),
('97611', 'canton', '976-V97611', '1994-01-13'::date, '2011-03-31'::date);
INSERT INTO t291_pose
SELECT a.atom_id, 'circo', s.u, s.du, s.au
  FROM om_atom a, (VALUES ('976-01@1977', '1977-03-13'::date, '1986-11-24'::date),
                          ('976-01@1986', '1986-11-24'::date, '2011-03-31'::date)) s(u, du, au)
 WHERE a.dep = '976';

\echo '=== 1. Ce qui sera posé ==='
SELECT niveau, du, au, count(DISTINCT unit_id) AS unites, count(*) AS communes
  FROM t291_pose GROUP BY 1, 2, 3 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom) VALUES
('976-M1977', 'canton', '976', 'MYT-M', NULL, NULL, 'MAMOUDZOU'),
('976-01@1977', 'circo', '976', '976-01', 'uninominal', 1977, 'Mayotte — circonscription unique');
INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT p.unit_id, u.nom, p.du, p.au
  FROM t291_pose p JOIN om_unit u USING (unit_id)
 WHERE p.niveau = 'circo' OR p.atom_id = '97611';
INSERT INTO om_mayotte_1977_trace VALUES ('unit', '976-M1977'), ('unit', '976-01@1977');
WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t291_pose
    RETURNING om_membership_id
)
INSERT INTO om_mayotte_1977_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;

\echo '=== 2. Cantons et circonscriptions par date (attendu : 0 commune sans l''un ou l''autre) ==='
SELECT d, count(*) FILTER (WHERE m.niveau = 'canton') AS avec_canton,
       count(*) FILTER (WHERE m.niveau = 'circo') AS avec_circo,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'canton') AS cantons,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'circo') AS circos
  FROM unnest(ARRAY['1976-12-01','1977-04-01','1977-12-01','1985-12-01','1994-12-01',
                    '2010-12-01','2011-12-01','2012-12-01']::date[]) d
  LEFT JOIN om_membership m ON m.atom_id LIKE '976%' AND m.periode @> d
 GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 291
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 299 — Guadeloupe et Martinique, 1881-1946
-- ════════════════════════════════════════════════════════════════════════════
\if :_e299
-- ============================================================================
-- histgis — outremer.sql § 299 : la Guadeloupe et la Martinique, colonies,
--           de leurs premières circonscriptions à la départementalisation
--
--   psql -d histgis -v etape=299 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=299 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=299 -f sql/outremer.sql
--
-- Demande d'Adrien (25 décembre 2026). Deux députés par colonie depuis 1881.
-- Circonscriptions seules : aucun canton n'est posé avant 1946.
--
-- SOURCES
-- * 1928-1940 et 1945 : tableau annexé à la loi du 21 juillet 1927, JO du 22,
--   p. 7579 (`sources/circo_1927/`, vue 35), commune par commune ; repris en
--   1945 (ordonnance citée par la Digithèque MJP, « 1945outremer »).
-- * Guadeloupe, 1881-1885 et 1889-1919 : même composition qu'en 1927, d'après
--   Wikipédia (un article par élection, de 1881 à 1914). Texte de 1881 et
--   tableau de 1889 NON LUS.
-- * Martinique, 1889-1919 : atlas de Gaudillère, planche photographiée par
--   Adrien (même dossier que la suivante), lue commune par commune : 16 dans la
--   1re, 16 dans la 2e (plus Le Morne-Vert et Bellefontaine, nées ensuite).
--   « Case-Navire », dans la 1re, est Schœlcher. Wikipédia (1906) concorde.
-- * Martinique, 1881-1885 : atlas de Gaudillère, planche photographiée par
--   Adrien (`cartes/sorties/decoupes/lot_martinique_1881/`, hors dépôt),
--   superposée à la trame : même composition qu'en 1889. Les communes nées
--   ensuite suivent leur sol. Deux ne suivent pas le trait en entier et vont à
--   leur plus grande part : Schœlcher (1re ; 588 ha de l'ouest, 28 %, étaient
--   dans la 2e) et Fonds-Saint-Denis (2e ; 203 ha du sud, 9 %, dans la 1re).
-- * 1885-1889 et 1919-1928 : scrutin de liste, la colonie entière.
--
-- FENÊTRES : 28 juillet 1881 (loi), puis les bornes de la métropole (1885,
-- 1889, 1919, 1928, 1941) ; vide de 1941 au 21 octobre 1945, comme elle.
-- La borne haute est celle de `126`, le 19 mars 1946 ; en fait les deux
-- circonscriptions ont encore servi le 2 juin 1946 (l'atlas écrit
-- « 1945-Nov. 1946 »). La planche de décembre 1946 est juste.
--
-- Le Morne-Vert (1949) et Bellefontaine (1950) suivent leurs communes mères,
-- Le Carbet et Case-Pilote. Saint-Martin et Saint-Barthélemy (1re de la
-- Guadeloupe) ne sont pas dans la trame.
--
-- Réversible, rejouable. Après `40`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS om_antilles_1881_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership m USING om_antilles_1881_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text;
DELETE FROM om_unit_version v USING om_antilles_1881_trace t
 WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM om_unit u USING om_antilles_1881_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM om_antilles_1881_trace;
\endif

\if :{?defaire}
\echo '=== Guadeloupe et Martinique, 1881-1946 : retirées. ==='
\else
-- Les communes de la 1re circonscription ; toutes les autres sont dans la 2e.
DROP TABLE IF EXISTS t299_une;
CREATE TEMP TABLE t299_une (dep text, decoupage int, insee text);
INSERT INTO t299_une
SELECT '971', 1927, unnest(ARRAY[
    '97105','97124','97109','97133','97104','97134','97107','97132','97114',
    '97131','97130','97121','97111','97106','97112','97108','97126'])
UNION ALL
SELECT '972', 1927, unnest(ARRAY[
    '97209','97229','97204','97205','97219','97225','97218','97208','97213',
    '97224','97206','97202','97231','97227','97223','97207','97221',
    '97233','97234'])
UNION ALL
SELECT '972', 1889, unnest(ARRAY[
    '97209','97229','97224','97213','97210','97207','97223','97232','97220',
    '97217','97226','97227','97221','97206','97231','97202']);

-- La 2e, telle que les sources la nomment : contrôle de « toutes les autres »
DROP TABLE IF EXISTS t299_deux;
CREATE TEMP TABLE t299_deux (dep text, decoupage int, insee text);
INSERT INTO t299_deux
SELECT '971', 1927, unnest(ARRAY[
    '97120','97101','97113','97116','97115','97103','97118','97129','97122',
    '97119','97102','97117','97128','97125','97110'])
UNION ALL
SELECT '972', 1927, unnest(ARRAY[
    '97203','97211','97215','97214','97216','97201','97230','97228','97212',
    '97222','97210','97217','97232','97220','97226'])
UNION ALL
SELECT '972', 1889, unnest(ARRAY[
    '97225','97219','97218','97208','97204','97233','97234','97205','97211',
    '97215','97203','97201','97214','97216','97228','97230','97212','97222']);

DROP TABLE IF EXISTS t299_periode;
CREATE TEMP TABLE t299_periode (dep text, seg int, decoupage int, du date, au date);
INSERT INTO t299_periode VALUES
('971', 1881, 1927, '1881-07-28', '1885-01-01'),
('971', 1885, NULL, '1885-01-01', '1889-01-01'),
('971', 1889, 1927, '1889-01-01', '1919-01-01'),
('971', 1919, NULL, '1919-01-01', '1928-01-01'),
('971', 1928, 1927, '1928-01-01', '1941-01-01'),
('971', 1928, 1927, '1945-10-21', '1946-03-19'),
('972', 1881, 1889, '1881-07-28', '1885-01-01'),
('972', 1885, NULL, '1885-01-01', '1889-01-01'),
('972', 1889, 1889, '1889-01-01', '1919-01-01'),
('972', 1919, NULL, '1919-01-01', '1928-01-01'),
('972', 1928, 1927, '1928-01-01', '1941-01-01'),
('972', 1928, 1927, '1945-10-21', '1946-03-19');

DROP TABLE IF EXISTS t299_pose;
CREATE TEMP TABLE t299_pose AS
SELECT a.atom_id, p.dep, p.seg, l.circo, p.du, p.au,
       p.dep || CASE WHEN p.decoupage IS NULL THEN '-L' ELSE '-0' || l.circo END
             || '@' || p.seg AS unit_id
  FROM t299_periode p
  JOIN om_atom a ON a.dep = p.dep AND position('#' in a.atom_id) = 0
  LEFT JOIN (SELECT *, 1 AS circo FROM t299_une
             UNION ALL SELECT *, 2 FROM t299_deux) l
    ON l.dep = p.dep AND l.decoupage = p.decoupage AND l.insee = a.atom_id;

\echo '=== 1. Ce qui sera posé (attendu : 32 communes en 971, 34 en 972, à chaque période) ==='
SELECT dep, seg, du, au, count(DISTINCT unit_id) AS unites, count(*) AS communes,
       count(*) FILTER (WHERE circo = 1) AS une, count(*) FILTER (WHERE circo = 2) AS deux
  FROM t299_pose GROUP BY 1, 2, 3, 4 ORDER BY 1, 3;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM (
        SELECT dep, decoupage, insee FROM (SELECT * FROM t299_une
               UNION ALL SELECT * FROM t299_deux) x
         GROUP BY 1, 2, 3 HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) dans les deux circonscriptions.', n; END IF;
    SELECT count(*) INTO n FROM t299_pose WHERE unit_id IS NULL;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) sans circonscription.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t299_une UNION SELECT insee FROM t299_deux) x
     WHERE NOT EXISTS (SELECT 1 FROM om_atom a WHERE a.atom_id = x.insee);
    IF n > 0 THEN RAISE EXCEPTION '% code(s) inconnu(s) de la trame.', n; END IF;
    SELECT count(*) INTO n FROM t299_pose p JOIN om_membership m
        ON m.atom_id = p.atom_id AND m.niveau = 'circo'
       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM om_antilles_1881_trace t
                        WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text);
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) existent déjà.', n; END IF;
END $$;

\if :{?appliquer}
WITH u AS (
    SELECT DISTINCT p.unit_id, p.dep, p.seg, p.circo, d.nom AS colonie
      FROM t299_pose p JOIN (VALUES ('971', 'Guadeloupe'), ('972', 'Martinique')) d(dep, nom)
        USING (dep)
), iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1),
           CASE WHEN circo IS NULL THEN 'liste' ELSE 'uninominal' END, seg,
           CASE circo WHEN 1 THEN '1re circonscription' WHEN 2 THEN '2e circonscription'
                      ELSE colonie || ' — scrutin de liste' END
      FROM u
    RETURNING unit_id, nom
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT DISTINCT iu.unit_id, iu.nom, p.du, p.au FROM iu JOIN t299_pose p USING (unit_id)
    RETURNING unit_id
)
INSERT INTO om_antilles_1881_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', du, au FROM t299_pose
    RETURNING om_membership_id
)
INSERT INTO om_antilles_1881_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;
ANALYZE om_unit; ANALYZE om_membership;

\echo '=== 2. Posé (attendu : 396 rattachements, 16 unités) ==='
SELECT quoi, count(*) FROM om_antilles_1881_trace GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 299
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 300 — La Réunion, 1881-1946
-- ════════════════════════════════════════════════════════════════════════════
\if :_e300
-- ============================================================================
-- histgis — outremer.sql § 300 : La Réunion, colonie, de ses premières
--           circonscriptions à la départementalisation
--
--   psql -d histgis -v etape=300 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=300 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=300 -f sql/outremer.sql
--
-- Demande d'Adrien (25 décembre 2026). Même modèle que `299` : deux députés
-- depuis 1881, circonscriptions seules, aucun canton avant 1946.
--
-- SOURCES
-- * 1928-1940 et 1945 : tableau annexé à la loi du 21 juillet 1927, JO du 22,
--   p. 7579 (`sources/circo_1927/`, vue 35, image relue). En 1945, le texte
--   sur la première Constituante renvoie à ce tableau pour les trois colonies.
-- * 1881-1885 et 1889-1919 : Wikipédia (« Première » et « Deuxième
--   circonscription de La Réunion »), qui cite l'atlas de Gaudillère. PAGE DE
--   L'ATLAS NON VUE, textes de 1881 et 1889 NON LUS.
-- * 1885-1889 et 1919-1928 : scrutin de liste, la colonie entière.
--
-- SAINTE-ROSE CHANGE DE CÔTÉ. Dans la 2e avant 1919 (Wikipédia le dit aussi
-- dans l'article sur l'élection de 1906), dans la 1re par la loi de 1927.
-- Wikipédia étend à tort la première composition jusqu'à 1946 : le JO tranche.
--
-- Les communes que les sources ne nomment pas suivent leur commune mère :
-- Bras-Panon (Saint-Benoît), La Possession et Le Port (Saint-Paul),
-- Les Trois-Bassins (Saint-Leu), Les Avirons, L'Étang-Salé et Cilaos
-- (Saint-Louis), Entre-Deux, Le Tampon et Petite-Île (Saint-Pierre). En 1927
-- seules Cilaos et Petite-Île manquent au tableau.
--
-- FENÊTRES : celles de `299`. Réversible, rejouable. Après `40`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS om_reunion_1881_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
DELETE FROM om_membership m USING om_reunion_1881_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text;
DELETE FROM om_unit_version v USING om_reunion_1881_trace t
 WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM om_unit u USING om_reunion_1881_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM om_reunion_1881_trace;
\endif

\if :{?defaire}
\echo '=== La Réunion, 1881-1946 : retirée. ==='
\else
-- La 1re et la 2e sont écrites toutes les deux : le contrôle vérifie qu'elles
-- couvrent l'île sans se recouvrir. Sainte-Rose est 97419.
DROP TABLE IF EXISTS t300_circo;
CREATE TEMP TABLE t300_circo (decoupage int, circo int, insee text);
INSERT INTO t300_circo
SELECT d, 1, unnest(ARRAY['97411','97418','97420','97409','97421','97402','97410','97406'])
  FROM (VALUES (1881), (1927)) v(d)
UNION ALL
SELECT d, 2, unnest(ARRAY['97408','97407','97415','97423','97413','97404','97414','97401',
                          '97403','97416','97422','97412','97417','97405','97424'])
  FROM (VALUES (1881), (1927)) v(d)
UNION ALL VALUES (1881, 2, '97419'), (1927, 1, '97419');

DROP TABLE IF EXISTS t300_periode;
CREATE TEMP TABLE t300_periode (seg int, decoupage int, du date, au date);
INSERT INTO t300_periode VALUES
(1881, 1881, '1881-07-28', '1885-01-01'),
(1885, NULL, '1885-01-01', '1889-01-01'),
(1889, 1881, '1889-01-01', '1919-01-01'),
(1919, NULL, '1919-01-01', '1928-01-01'),
(1928, 1927, '1928-01-01', '1941-01-01'),
(1928, 1927, '1945-10-21', '1946-03-19');

DROP TABLE IF EXISTS t300_pose;
CREATE TEMP TABLE t300_pose AS
SELECT a.atom_id, p.seg, l.circo, p.du, p.au,
       CASE WHEN p.decoupage IS NULL THEN '974-L' ELSE '974-0' || l.circo END
             || '@' || p.seg AS unit_id
  FROM t300_periode p
  JOIN om_atom a ON a.dep = '974' AND position('#' in a.atom_id) = 0
  LEFT JOIN t300_circo l ON l.decoupage = p.decoupage AND l.insee = a.atom_id;

\echo '=== 1. Ce qui sera posé (attendu : 24 communes par période ; 8 et 16, puis 9 et 15) ==='
SELECT seg, du, au, count(DISTINCT unit_id) AS unites, count(*) AS communes,
       count(*) FILTER (WHERE circo = 1) AS une, count(*) FILTER (WHERE circo = 2) AS deux
  FROM t300_pose GROUP BY 1, 2, 3 ORDER BY 2;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM (SELECT 1 FROM t300_circo
         GROUP BY decoupage, insee HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) dans les deux circonscriptions.', n; END IF;
    SELECT count(*) INTO n FROM t300_pose WHERE unit_id IS NULL;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) sans circonscription.', n; END IF;
    SELECT count(*) INTO n FROM t300_circo x
     WHERE NOT EXISTS (SELECT 1 FROM om_atom a WHERE a.atom_id = x.insee AND a.dep = '974');
    IF n > 0 THEN RAISE EXCEPTION '% code(s) inconnu(s) de la trame.', n; END IF;
    SELECT count(*) INTO n FROM t300_pose p JOIN om_membership m
        ON m.atom_id = p.atom_id AND m.niveau = 'circo'
       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM om_reunion_1881_trace t
                        WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text);
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) existent déjà.', n; END IF;
END $$;

\if :{?appliquer}
WITH iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    SELECT DISTINCT unit_id, 'circo', '974', split_part(unit_id, '@', 1),
           CASE WHEN circo IS NULL THEN 'liste' ELSE 'uninominal' END, seg,
           CASE circo WHEN 1 THEN '1re circonscription' WHEN 2 THEN '2e circonscription'
                      ELSE 'La Réunion — scrutin de liste' END
      FROM t300_pose
    RETURNING unit_id, nom
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT DISTINCT iu.unit_id, iu.nom, p.du, p.au FROM iu JOIN t300_pose p USING (unit_id)
    RETURNING unit_id
)
INSERT INTO om_reunion_1881_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;

WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', du, au FROM t300_pose
    RETURNING om_membership_id
)
INSERT INTO om_reunion_1881_trace (quoi, cle)
SELECT 'membership', om_membership_id::text FROM ins;
ANALYZE om_unit; ANALYZE om_membership;

\echo '=== 2. Posé (attendu : 144 rattachements, 8 unités) ==='
SELECT quoi, count(*) FROM om_reunion_1881_trace GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 300
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 301 — Fort-de-France coupée entre deux circonscriptions, 1986-2012
-- ════════════════════════════════════════════════════════════════════════════
\if :_e301
-- ============================================================================
-- histgis — outremer.sql § 301 : les communes d'outre-mer coupées
--
--   psql -d histgis -v etape=301 -f sql/outremer.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=301 -f sql/outremer.sql
--   psql -d histgis -1 -v defaire=1 -v etape=301 -f sql/outremer.sql
--   (depuis la racine du dépôt : les deux CSV sont lus par \copy)
--
-- `98` ne sait couper que la métropole (`atom`, Lambert-93). Ici le même
-- principe, réduit : LA LIGNE EST LA DONNÉE, le polygone en est tiré.
-- * `cartes/coupes_ville_outremer.csv` : la ligne, en 4326, avec sa note ;
-- * `cartes/coupes_ville_outremer_ancres.csv` : une ancre par fraction, qui dit
--   aussi l'unité et la période.
-- Chaque fraction devient un atome « INSEE#régime-n » (`97209#86-2`), rattaché
-- au SEUL niveau de la ligne : les cantons restent sur la commune entière.
-- La page déplie d'elle-même une commune en ses fractions (`deplieMeres`).
-- Une autre commune se coupe en ajoutant des lignes aux deux CSV.
--
-- Le rattachement de la commune entière à l'unité « partagée » de `129` est
-- retiré sur la même période, gardé ici pour `defaire`, sous son numéro.
-- `atom_id` passe de char(5) à text. Rejouable. Après `40` et `129`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS om_coupe_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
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
-- Les fractions emportent forme et rattachement (ON DELETE CASCADE).
DELETE FROM om_atom a USING om_coupe_trace t
 WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
-- Sauf si `40` ou `129` a été rejoué entre-temps et l'a déjà reposé.
INSERT INTO om_membership (om_membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT t.cle::bigint, t.atom_id, t.unit_id, t.niveau, t.valid_from, t.valid_to
  FROM om_coupe_trace t
 WHERE t.quoi = 'retire'
   AND EXISTS (SELECT 1 FROM om_unit u WHERE u.unit_id = t.unit_id)
   AND EXISTS (SELECT 1 FROM om_atom a WHERE a.atom_id = t.atom_id)
   AND NOT EXISTS (SELECT 1 FROM om_membership m
                    WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                      AND m.periode && daterange(t.valid_from, t.valid_to, '[)'));
DELETE FROM om_coupe_trace;
\endif

\if :{?defaire}
\echo '=== Communes d''outre-mer coupées : retirées. ==='
\else
DROP TABLE IF EXISTS t301_ligne, t301_ancre, t301_morceau, t301_pose;
CREATE TEMP TABLE t301_ligne (insee text, coupe_id text, niveau text, valid_from date,
                              valid_to date, source text, note text, wkt text);
CREATE TEMP TABLE t301_ancre (fraction_id text, insee text, niveau text, unit_id text,
                              valid_from date, valid_to date, note text, wkt text);
\copy t301_ligne FROM 'cartes/coupes_ville_outremer.csv' WITH (FORMAT csv, HEADER true)
\copy t301_ancre FROM 'cartes/coupes_ville_outremer_ancres.csv' WITH (FORMAT csv, HEADER true)

-- Chaque bout est prolongé jusqu'au bord de la commune, au plus court (300 m au
-- plus, contrôlé), puis dépassé d'un dix-millième de degré : une ligne qui
-- s'arrête sur le bord à l'arrondi près ne coupe pas.
CREATE TEMP TABLE t301_morceau AS
WITH l AS (
    SELECT x.insee, x.niveau, x.valid_from, x.valid_to, g.geom AS commune,
           ST_Boundary(g.geom) AS bord, ST_GeomFromText(x.wkt, 4326) AS ligne
      FROM t301_ligne x JOIN om_atom_geom g ON g.atom_id = x.insee
), b AS (
    SELECT l.*, ST_StartPoint(ligne) AS p0, ST_EndPoint(ligne) AS p1,
           ST_ClosestPoint(bord, ST_StartPoint(ligne)) AS q0,
           ST_ClosestPoint(bord, ST_EndPoint(ligne)) AS q1 FROM l
), m AS (
    SELECT insee, niveau, valid_from, valid_to, commune,
           GREATEST(ST_Distance(p0::geography, q0::geography),
                    ST_Distance(p1::geography, q1::geography)) AS raccord_m,
           ST_Collect(ARRAY[
             ligne,
             ST_MakeLine(p0, ST_Translate(q0,
               CASE WHEN ST_Equals(p0, q0) THEN 0 ELSE 1e-4 * sin(ST_Azimuth(p0, q0)) END,
               CASE WHEN ST_Equals(p0, q0) THEN 0 ELSE 1e-4 * cos(ST_Azimuth(p0, q0)) END)),
             ST_MakeLine(p1, ST_Translate(q1,
               CASE WHEN ST_Equals(p1, q1) THEN 0 ELSE 1e-4 * sin(ST_Azimuth(p1, q1)) END,
               CASE WHEN ST_Equals(p1, q1) THEN 0 ELSE 1e-4 * cos(ST_Azimuth(p1, q1)) END))]) AS traits
      FROM b
), r AS (
    SELECT insee, niveau, valid_from, valid_to, commune, max(raccord_m) AS raccord_m,
           ST_UnaryUnion(ST_Collect(traits)) AS traits
      FROM m GROUP BY 1, 2, 3, 4, 5
)
SELECT r.insee, r.niveau, r.valid_from, r.valid_to, r.raccord_m, r.commune, d.geom
  FROM r, LATERAL ST_Dump(ST_CollectionExtract(ST_Split(r.commune, r.traits), 3)) d;

-- Un morceau sans ancre rejoint la fraction la plus proche ; seules des miettes
-- (moins d'un hectare) ont ce droit, le contrôle le vérifie.
CREATE TEMP TABLE t301_pose AS
SELECT a.fraction_id, a.insee, a.niveau, a.unit_id, a.valid_from, a.valid_to,
       m.commune, max(m.raccord_m) AS raccord_m,
       ST_Multi(ST_UnaryUnion(ST_Collect(m.geom))) AS geom,
       sum(ST_Area(m.geom::geography)) FILTER (
           WHERE NOT ST_Contains(m.geom, ST_GeomFromText(a.wkt, 4326))) / 1e4 AS miettes_ha,
       count(*) FILTER (WHERE ST_Contains(m.geom, ST_GeomFromText(a.wkt, 4326))) AS ancres
  FROM t301_morceau m
  JOIN LATERAL (
        SELECT * FROM t301_ancre x
         WHERE x.insee = m.insee AND x.niveau = m.niveau AND x.valid_from = m.valid_from
         ORDER BY ST_Contains(m.geom, ST_GeomFromText(x.wkt, 4326)) DESC,
                  ST_Distance(m.geom, ST_GeomFromText(x.wkt, 4326)) LIMIT 1) a ON true
 GROUP BY 1, 2, 3, 4, 5, 6, 7;

\echo '=== 1. Les fractions (attendu pour Fort-de-France : environ 2 590 et 1 740 ha) ==='
SELECT fraction_id, unit_id, valid_from, valid_to,
       round((ST_Area(geom::geography) / 1e4)::numeric, 1) AS ha,
       round(coalesce(miettes_ha, 0)::numeric, 2) AS miettes_ha,
       round(raccord_m::numeric) AS raccord_m, ST_NumGeometries(geom) AS morceaux
  FROM t301_pose ORDER BY 1;

DO $$
DECLARE n bigint; v text;
BEGIN
    SELECT count(*) INTO n FROM t301_ancre x
     WHERE NOT EXISTS (SELECT 1 FROM t301_pose p WHERE p.fraction_id = x.fraction_id AND p.ancres = 1);
    IF n > 0 THEN RAISE EXCEPTION '% ancre(s) sans morceau à elle : la ligne ne ferme pas.', n; END IF;
    SELECT count(*) INTO n FROM t301_pose WHERE coalesce(miettes_ha, 0) > 1;
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) ramassent plus d''un hectare sans ancre.', n; END IF;
    SELECT count(*) INTO n FROM t301_pose WHERE raccord_m > 300;
    IF n > 0 THEN RAISE EXCEPTION '% ligne(s) s''arrêtent à plus de 300 m du bord.', n; END IF;
    SELECT string_agg(insee, ', ') INTO v FROM (
        SELECT insee, niveau, valid_from FROM t301_pose GROUP BY 1, 2, 3, commune
        HAVING abs(sum(ST_Area(geom::geography)) - ST_Area(commune::geography)) > 100
            OR sum(ST_Area(geom::geography)) - ST_Area(ST_Union(geom)::geography) > 100) d;
    IF v IS NOT NULL THEN RAISE EXCEPTION 'Aire perdue ou en double : %.', v; END IF;
    SELECT count(*) INTO n FROM t301_pose p
     WHERE NOT EXISTS (SELECT 1 FROM om_unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau);
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) absentes de om_unit.', n; END IF;
    -- Seule une unité « partagée » de `129` peut céder la place, et sur la
    -- période exacte : autre chose serait un rattachement établi.
    SELECT count(*) INTO n FROM t301_pose p JOIN om_membership m
        ON m.atom_id = p.insee AND m.niveau = p.niveau
       AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
     WHERE m.unit_id NOT LIKE left(p.insee, 3) || '-V' || p.insee || '%'
        OR m.valid_from <> p.valid_from OR m.valid_to <> p.valid_to;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) de commune entière ne sont pas ceux de 129.', n; END IF;
END $$;

\if :{?appliquer}
-- Une base bâtie avant le 25 décembre 2026 a encore `atom_id` en char(5).
SELECT EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'histgis' AND table_name = 'om_atom'
                  AND column_name = 'atom_id' AND data_type = 'character') AS _etroit \gset
\if :_etroit
ALTER TABLE om_atom_geom  DROP CONSTRAINT om_atom_geom_atom_id_fkey;
ALTER TABLE om_membership DROP CONSTRAINT om_membership_atom_id_fkey;
ALTER TABLE om_atom       ALTER COLUMN atom_id TYPE text;
ALTER TABLE om_atom_geom  ALTER COLUMN atom_id TYPE text;
ALTER TABLE om_membership ALTER COLUMN atom_id TYPE text;
ALTER TABLE om_atom_geom  ADD CONSTRAINT om_atom_geom_atom_id_fkey
    FOREIGN KEY (atom_id) REFERENCES om_atom(atom_id) ON DELETE CASCADE;
ALTER TABLE om_membership ADD CONSTRAINT om_membership_atom_id_fkey
    FOREIGN KEY (atom_id) REFERENCES om_atom(atom_id) ON DELETE CASCADE;
\endif

WITH r AS (
    DELETE FROM om_membership m
     USING (SELECT DISTINCT insee, niveau, valid_from, valid_to FROM t301_pose) p
     WHERE m.atom_id = p.insee AND m.niveau = p.niveau
       AND m.valid_from = p.valid_from AND m.valid_to = p.valid_to
    RETURNING m.*
)
INSERT INTO om_coupe_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', om_membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM r;

WITH ia AS (
    INSERT INTO om_atom (atom_id, dep, nom, multi)
    SELECT p.fraction_id, a.dep, a.nom, false
      FROM t301_pose p JOIN om_atom a ON a.atom_id = p.insee
    RETURNING atom_id
)
INSERT INTO om_coupe_trace (quoi, cle) SELECT 'atom', atom_id FROM ia;
INSERT INTO om_atom_geom (atom_id, geom, source)
SELECT p.fraction_id, p.geom, g.source
  FROM t301_pose p JOIN om_atom_geom g ON g.atom_id = p.insee;
INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT fraction_id, unit_id, niveau, valid_from, valid_to FROM t301_pose;
ANALYZE om_atom; ANALYZE om_atom_geom; ANALYZE om_membership;

\echo '=== 2. Posé (attendu : 2 atomes, 1 rattachement retiré) ==='
SELECT quoi, count(*) FROM om_coupe_trace GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 301
\endif
