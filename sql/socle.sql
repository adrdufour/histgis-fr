-- ============================================================================
-- histgis — socle.sql : le socle 1870-1940 : schéma, chargement, géométries, communes disparues et nées pendant la série (rebuild.sh, load.sh)
--
-- 9 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=01 -f sql/socle.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 01  structures, contraintes, index
--         (ancien 01_schema.sql)
--   § 02  chargement des CSV produits par extraction/trfgis_extract.py
--         (ancien 02_load.sql)
--   § 03  requêtes ponctuelles et contrôles d'intégrité
--         (ancien 03_functions.sql)
--   § 04  rapport de recette après chargement
--         (ancien 04_checks.sql)
--   § 05  géométries
--         (ancien 05_geom.sql)
--   § 06  rattraper les communes disparues avant 2011
--         (ancien 06_insee_mvt.sql)
--   § 07  les 17 communes que l'INSEE ne rattrape pas
--         (ancien 07_reliquat.sql)
--   § 11  combler les trous de couverture
--         (ancien 11_scission.sql)
--   § 15  les communes nées après la série
--         (ancien 15_creation_arriere.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'socle.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (01, 02, 03, 04, 05, 06, 07, 11, 15).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '01' AS _e01,
       :'etape' = '02' AS _e02,
       :'etape' = '03' AS _e03,
       :'etape' = '04' AS _e04,
       :'etape' = '05' AS _e05,
       :'etape' = '06' AS _e06,
       :'etape' = '07' AS _e07,
       :'etape' = '11' AS _e11,
       :'etape' = '15' AS _e15,
       :'etape' IN ('01', '02', '03', '04', '05', '06', '07', '11', '15') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans socle.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 01 — ancien 01_schema.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e01
-- ============================================================================
-- histgis : schéma espace-temps cantons / circonscriptions (1870-1940, TRF-GIS)
-- socle.sql § 01 — structures, contraintes, index
--
-- Prérequis : PostgreSQL >= 13, extensions postgis et btree_gist.
-- Idempotent : DROP SCHEMA ... CASCADE en tête. Ne pas lancer sur une base
-- déjà peuplée sans l'avoir voulu.
-- ============================================================================

\set ON_ERROR_STOP on

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS btree_gist;   -- indispensable aux EXCLUDE mixtes

DROP SCHEMA IF EXISTS histgis CASCADE;
CREATE SCHEMA histgis;
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- atom : plus petite unité géographique dont le rattachement est stable.
--   - une commune entière  -> atom_id = code Cassini
--   - une fraction de commune (pseudo-canton recouvrant plusieurs cantons
--     réels) -> atom_id = 'cassini#canton', fraction = true
-- La géométrie n'est PAS ici : elle vivra dans atom_geom (passe ultérieure),
-- rattachée à la trame communale GEOFLA 2011 via insee_geofla.
-- ---------------------------------------------------------------------------
CREATE TABLE atom (
    atom_id      text     PRIMARY KEY,
    cassini      text     NOT NULL,
    fraction     boolean  NOT NULL DEFAULT false,
    -- statut TRF-GIS de la commune (colonne com_act de COG_COMMUNES_YYYY) :
    -- 1 = commune actuelle, 2 = ancienne (post-1943), 3 = ancienne (pré-1943)
    com_act      smallint CHECK (com_act BETWEEN 1 AND 3),
    -- rattachement à la trame GEOFLA 2011 ; NULL tant que la passe
    -- géométrique n'a pas été faite (cf. README, section « limite connue »)
    insee_geofla char(5)
);
CREATE INDEX atom_cassini_idx ON atom (cassini);

-- ---------------------------------------------------------------------------
-- unit : canton ou circonscription, identité pérenne (le nom vit dans
-- unit_version). unit_id est unique tous niveaux confondus :
--   canton -> 'DDNN' (dep + pseudo-canton) ; circo -> 'L…@AAAA' / 'U…@AAAA'
-- ---------------------------------------------------------------------------
CREATE TABLE unit (
    unit_id        text PRIMARY KEY,
    niveau         text NOT NULL CHECK (niveau IN ('canton', 'circo')),
    dep            char(2) NOT NULL,
    code           text,      -- circo : code brut département+circo
    regime         text CHECK (regime IN ('liste', 'uninominal')),
    segment_depuis smallint,  -- circo : année d'ouverture du segment de découpage
    nom            text,      -- dernier nom connu (dénormalisé, confort)
    provisoire     boolean NOT NULL DEFAULT false,  -- unité déduite du membership
    -- cohérence par niveau
    CONSTRAINT unit_circo_attrs CHECK (
        niveau <> 'circo' OR (regime IS NOT NULL AND segment_depuis IS NOT NULL)
    ),
    CONSTRAINT unit_canton_attrs CHECK (
        niveau <> 'canton' OR (regime IS NULL AND segment_depuis IS NULL)
    ),
    UNIQUE (unit_id, niveau)   -- support de la FK composite de membership
);
CREATE INDEX unit_niveau_dep_idx ON unit (niveau, dep);

-- ---------------------------------------------------------------------------
-- unit_version : nom d'une unité sur un intervalle. Reconstruit à partir des
-- renommages détectés année par année. Bornes [valid_from, valid_to).
-- ---------------------------------------------------------------------------
CREATE TABLE unit_version (
    unit_version_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_id    text NOT NULL REFERENCES unit(unit_id) ON DELETE CASCADE,
    nom        text,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    periode    daterange GENERATED ALWAYS AS
                   (daterange(valid_from, valid_to, '[)')) STORED,
    CONSTRAINT unit_version_bornes CHECK (valid_from < valid_to),
    -- deux versions d'une même unité ne peuvent se chevaucher
    CONSTRAINT unit_version_non_chevauchant
        EXCLUDE USING gist (unit_id WITH =, periode WITH &&)
);
CREATE INDEX unit_version_periode_idx ON unit_version USING gist (periode);

-- ---------------------------------------------------------------------------
-- membership : rattachement d'un atome à une unité sur un intervalle.
-- C'est le cœur du modèle : la géométrie d'un canton à une date donnée est
-- l'union des atomes qui lui sont rattachés à cette date.
-- Bornes [valid_from, valid_to), valid_to exclusif (1941-01-01 = fin de série).
-- ---------------------------------------------------------------------------
CREATE TABLE membership (
    membership_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    atom_id    text NOT NULL REFERENCES atom(atom_id) ON DELETE CASCADE,
    unit_id    text NOT NULL,
    niveau     text NOT NULL CHECK (niveau IN ('canton', 'circo')),
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    periode    daterange GENERATED ALWAYS AS
                   (daterange(valid_from, valid_to, '[)')) STORED,
    CONSTRAINT membership_bornes CHECK (valid_from < valid_to),
    CONSTRAINT membership_unit_fk
        FOREIGN KEY (unit_id, niveau) REFERENCES unit(unit_id, niveau),
    -- un atome n'appartient qu'à UNE unité par niveau à un instant donné
    CONSTRAINT membership_non_chevauchant
        EXCLUDE USING gist (atom_id WITH =, niveau WITH =, periode WITH &&)
);
CREATE INDEX membership_unit_idx    ON membership (unit_id, valid_from);
CREATE INDEX membership_periode_idx ON membership USING gist (periode);
CREATE INDEX membership_niveau_idx  ON membership (niveau);

-- ---------------------------------------------------------------------------
-- regime_electoral : régime de scrutin déduit année par année (ratio
-- circonscriptions / départements). Sert à interpréter les unités 'circo'.
-- ---------------------------------------------------------------------------
CREATE TABLE regime_electoral (
    annee    smallint PRIMARY KEY,
    n_dep    smallint NOT NULL,
    n_circo  smallint NOT NULL,
    ratio    numeric(6,3) NOT NULL,
    regime   text NOT NULL CHECK (regime IN ('liste', 'uninominal'))
);

-- ---------------------------------------------------------------------------
-- Tables de diagnostic : elles ne portent pas le modèle, elles tracent les
-- cas douteux rencontrés à l'extraction. À consulter, pas à joindre.
-- ---------------------------------------------------------------------------
CREATE TABLE diag_attribution_ambigue (
    niveau  text NOT NULL,
    insee   text NOT NULL,
    annee   smallint NOT NULL,
    unit_id text NOT NULL,
    libelle text
);

CREATE TABLE diag_commune_fractionnee (
    insee    text NOT NULL,
    annee    smallint NOT NULL,
    pct_type smallint NOT NULL,   -- 2 à 5 : la commune est éclatée
    deppct   text,
    pct_name text
);
CREATE INDEX diag_commune_fractionnee_idx ON diag_commune_fractionnee (insee, annee);

CREATE TABLE diag_pseudo_multi_commune (
    annee    smallint NOT NULL,
    deppct   text NOT NULL,
    communes text NOT NULL        -- codes séparés par ';'
);

CREATE TABLE diag_geom_correspondance (
    insee       text NOT NULL,
    methode     text,
    cible       text,
    nom_cible   text,
    commentaire text
);

COMMENT ON SCHEMA histgis IS
    'Base espace-temps des cantons et circonscriptions françaises. '
    'Source 1870-1940 : TRF-GIS (Victor Gay, Harvard Dataverse). '
    'Géométrie et attribution administrative sont découplées : la géométrie '
    'vit au niveau de l''atome, l''attribution dans membership.';
-- fin du § 01
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 02 — ancien 02_load.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e02
-- ============================================================================
-- histgis — socle.sql § 02 : chargement des CSV produits par extraction/trfgis_extract.py
--
-- Usage :
--   psql -v racine=/chemin/projet_carte -v etape=02 -f socle.sql
-- (le wrapper load.sh s'en charge). Les CSV attendus sont sous <racine>/build/,
-- sauf geom_correspondance.csv qui est à la racine.
--
-- Les tables stg_* sont temporaires à la session : rien à nettoyer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set build :racine '/build'

-- ---------------------------------------------------------------------------
-- 1. Tables de transit
-- ---------------------------------------------------------------------------
-- La 3e colonne des CSV atom/membership dépend du --geom-col passé à
-- extraction/trfgis_extract.py : code INSEE à 5 caractères avec --geom-col insee,
-- statut 1/2/3 avec --geom-col com_act. On la lit en texte et on la range
-- dans la bonne colonne au moment de l'insertion.
CREATE TEMP TABLE stg_atom (
    atom_id text, cassini text, col3 text, fraction boolean
);
CREATE TEMP TABLE stg_unit_canton (
    unit_id text, dep text, nom text
);
CREATE TEMP TABLE stg_unit_circo (
    unit_id text, regime text, dep text, code text,
    segment_depuis smallint, nom text
);
CREATE TEMP TABLE stg_membership (
    atom_id text, cassini text, col3 text, unit_id text,
    valid_from date, valid_to date, niveau text
);
CREATE TEMP TABLE stg_renames (
    niveau text, unit_id text, annee smallint, nom_avant text, nom_apres text
);
CREATE TEMP TABLE stg_regime (
    annee smallint, n_dep smallint, n_circo smallint, ratio numeric, regime text
);

-- ---------------------------------------------------------------------------
-- 2. COPY. Attention : la 3e colonne des CSV atom/membership est intitulée
--    « insee » : son contenu dépend du --geom-col du build (cf. README).
--    \copy n'interpole pas les variables : on fabrique la méta-commande dans
--    :cmd puis on l'exécute. C'est laid, c'est le seul moyen portable.
-- ---------------------------------------------------------------------------
\set f :build '/atom.csv'
\set cmd '\\copy stg_atom (atom_id, cassini, col3, fraction) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/unit_canton.csv'
\set cmd '\\copy stg_unit_canton (unit_id, dep, nom) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/unit_circo.csv'
\set cmd '\\copy stg_unit_circo (unit_id, regime, dep, code, segment_depuis, nom) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/membership_canton.csv'
\set cmd '\\copy stg_membership (atom_id, cassini, col3, unit_id, valid_from, valid_to) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd
UPDATE stg_membership SET niveau = 'canton' WHERE niveau IS NULL;

\set f :build '/membership_circo.csv'
\set cmd '\\copy stg_membership (atom_id, cassini, col3, unit_id, valid_from, valid_to) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd
UPDATE stg_membership SET niveau = 'circo' WHERE niveau IS NULL;

\set f :build '/unit_renames.csv'
\set cmd '\\copy stg_renames (niveau, unit_id, annee, nom_avant, nom_apres) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/circo_regime.csv'
\set cmd '\\copy stg_regime (annee, n_dep, n_circo, ratio, regime) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/attribution_ambigue.csv'
\set cmd '\\copy diag_attribution_ambigue (niveau, insee, annee, unit_id, libelle) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/communes_fractionnees.csv'
\set cmd '\\copy diag_commune_fractionnee (insee, annee, pct_type, deppct, pct_name) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :build '/pseudo_multi_communes.csv'
\set cmd '\\copy diag_pseudo_multi_commune (annee, deppct, communes) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

\set f :racine '/geom_correspondance.csv'
\set cmd '\\copy diag_geom_correspondance (insee, methode, cible, nom_cible, commentaire) FROM ' :'f' ' WITH (FORMAT csv, HEADER true)'
:cmd

-- ---------------------------------------------------------------------------
-- 3. atom
-- ---------------------------------------------------------------------------
INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
SELECT atom_id,
       cassini,
       coalesce(fraction, false),
       CASE WHEN col3 ~ '^[123]$'                THEN col3::smallint END,
       -- codes communes, Corse comprise (2A/2B, postérieurs à 1976 mais
       -- présents dans la trame GEOFLA 2011 qui sert de référence)
       CASE WHEN col3 ~ '^(2[AB]|[0-9]{2})[0-9]{3}$' THEN col3 END
FROM   stg_atom;

-- ---------------------------------------------------------------------------
-- 4. unit — cantons puis circonscriptions
-- ---------------------------------------------------------------------------
INSERT INTO unit (unit_id, niveau, dep, nom)
SELECT unit_id, 'canton', dep, nullif(nom, '')
FROM   stg_unit_canton;

INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
SELECT unit_id, 'circo', dep, code, regime, segment_depuis, nullif(nom, '')
FROM   stg_unit_circo;

-- Unités citées par le membership mais absentes des nomenclatures (pseudo-
-- circonscriptions de Paris et Marseille, essentiellement). On les crée
-- marquées provisoire = true plutôt que de perdre les rattachements.
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT DISTINCT
       m.unit_id,
       'circo',
       substring(m.unit_id from 2 for 2),
       split_part(substring(m.unit_id from 2), '@', 1),
       CASE left(m.unit_id, 1) WHEN 'L' THEN 'liste' ELSE 'uninominal' END,
       split_part(m.unit_id, '@', 2)::smallint,
       NULL,
       true
FROM   stg_membership m
WHERE  m.niveau = 'circo'
  AND  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = m.unit_id);

-- Même filet pour les cantons (attendu : 0 ligne).
INSERT INTO unit (unit_id, niveau, dep, nom, provisoire)
SELECT DISTINCT m.unit_id, 'canton', left(m.unit_id, 2), NULL, true
FROM   stg_membership m
WHERE  m.niveau = 'canton'
  AND  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = m.unit_id);

-- ---------------------------------------------------------------------------
-- 5. membership
-- ---------------------------------------------------------------------------
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to
FROM   stg_membership
WHERE  valid_from < valid_to;

-- ---------------------------------------------------------------------------
-- 6. unit_version — reconstruction des noms dans le temps
--    unit.nom porte le DERNIER nom connu ; unit_renames donne les bascules.
--    Chaque unité démarre à sa première apparition dans membership et
--    s'achève à sa dernière.
-- ---------------------------------------------------------------------------
WITH bornes AS (
    SELECT unit_id, min(valid_from) AS d0, max(valid_to) AS d1
    FROM   membership
    GROUP  BY unit_id
),
-- nom initial : le nom_avant du premier renommage, sinon le nom courant
premier_nom AS (
    SELECT DISTINCT ON (unit_id) unit_id, nom_avant
    FROM   stg_renames
    ORDER  BY unit_id, annee
),
points AS (
    -- amorce : nom porté à la première apparition de l'unité
    SELECT b.unit_id, b.d0 AS valid_from,
           coalesce(p.nom_avant, u.nom) AS nom, 0 AS prio
    FROM   bornes b
    JOIN   unit u USING (unit_id)
    LEFT   JOIN premier_nom p USING (unit_id)
    UNION ALL
    -- bascules ; un renommage daté avant la première apparition est ramené
    -- à celle-ci et l'emporte alors sur l'amorce (prio 1)
    SELECT r.unit_id, greatest(make_date(r.annee, 1, 1), b.d0), r.nom_apres, 1
    FROM   stg_renames r
    JOIN   bornes b USING (unit_id)
    WHERE  make_date(r.annee, 1, 1) < b.d1
),
dedoublonne AS (
    SELECT DISTINCT ON (unit_id, valid_from) unit_id, valid_from, nom
    FROM   points
    ORDER  BY unit_id, valid_from, prio DESC
),
intervalles AS (
    SELECT d.unit_id, d.nom, d.valid_from,
           coalesce(lead(d.valid_from) OVER (PARTITION BY d.unit_id
                                             ORDER BY d.valid_from),
                    b.d1) AS valid_to
    FROM   dedoublonne d
    JOIN   bornes b USING (unit_id)
)
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT unit_id, nom, valid_from, valid_to
FROM   intervalles
WHERE  valid_from < valid_to;

-- ---------------------------------------------------------------------------
-- 7. régimes électoraux
-- ---------------------------------------------------------------------------
INSERT INTO regime_electoral (annee, n_dep, n_circo, ratio, regime)
SELECT annee, n_dep, n_circo, ratio, regime FROM stg_regime;

ANALYZE;

-- ---------------------------------------------------------------------------
-- 8. Compte rendu
-- ---------------------------------------------------------------------------
\echo ''
\echo '--- Chargement terminé ---'
SELECT 'atom'             AS table, count(*) FROM atom
UNION ALL SELECT 'unit',            count(*) FROM unit
UNION ALL SELECT '  dont provisoires', count(*) FROM unit WHERE provisoire
UNION ALL SELECT 'unit_version',    count(*) FROM unit_version
UNION ALL SELECT 'membership',      count(*) FROM membership
UNION ALL SELECT 'regime_electoral', count(*) FROM regime_electoral
UNION ALL SELECT 'diag_attribution_ambigue',  count(*) FROM diag_attribution_ambigue
UNION ALL SELECT 'diag_commune_fractionnee',  count(*) FROM diag_commune_fractionnee
UNION ALL SELECT 'diag_pseudo_multi_commune', count(*) FROM diag_pseudo_multi_commune
UNION ALL SELECT 'diag_geom_correspondance',  count(*) FROM diag_geom_correspondance;
-- fin du § 02
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 03 — ancien 03_functions.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e03
-- ============================================================================
-- histgis — socle.sql § 03 : requêtes ponctuelles et contrôles d'intégrité
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- snapshot(date, niveau) : la carte administrative telle qu'elle est à une
-- date donnée. Renvoie une ligne par unité vivante, avec son nom d'époque et
-- la liste de ses atomes — c'est cette liste qui servira au dissolve
-- géométrique quand atom_geom sera peuplée.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION snapshot(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (
    unit_id  text,
    niveau   text,
    dep      char(2),
    nom      text,
    n_atomes bigint,
    atomes   text[]
)
LANGUAGE sql STABLE AS $$
    SELECT u.unit_id,
           u.niveau,
           u.dep,
           coalesce(uv.nom, u.nom)          AS nom,
           count(*)                         AS n_atomes,
           array_agg(m.atom_id ORDER BY m.atom_id) AS atomes
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    LEFT   JOIN unit_version uv
           ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    WHERE  m.niveau = p_niveau
      AND  m.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION snapshot(date, text) IS
    'Composition des unités d''un niveau à une date. Ex : SELECT * FROM snapshot(''1885-06-01'', ''canton'');';

-- ---------------------------------------------------------------------------
-- unit_nom(unit_id, date) : nom porté par une unité à une date.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION unit_nom(p_unit_id text, p_date date)
RETURNS text LANGUAGE sql STABLE AS $$
    SELECT coalesce(
        (SELECT uv.nom FROM unit_version uv
          WHERE uv.unit_id = p_unit_id AND uv.periode @> p_date),
        (SELECT u.nom FROM unit u WHERE u.unit_id = p_unit_id)
    );
$$;

-- ---------------------------------------------------------------------------
-- count_units(date) : effectifs par niveau, à confronter aux comptes publiés
-- (87-90 départements, 2861-3028 cantons, 526-598 circonscriptions
-- uninominales selon la période).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION count_units(p_date date)
RETURNS TABLE (niveau text, n_unites bigint, n_departements bigint, n_atomes bigint)
LANGUAGE sql STABLE AS $$
    SELECT m.niveau,
           count(DISTINCT m.unit_id),
           count(DISTINCT u.dep),
           count(DISTINCT m.atom_id)
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    WHERE  m.periode @> p_date
    GROUP  BY m.niveau;
$$;

-- ---------------------------------------------------------------------------
-- check_gaps(niveau) : atomes dont la chronologie est trouée — la commune
-- disparaît des nomenclatures puis réapparaît. Attendu, mais à surveiller :
-- un trou long signale plutôt une fusion mal suivie.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_gaps(p_niveau text DEFAULT 'canton')
RETURNS TABLE (atom_id text, trou_debut date, trou_fin date, duree_annees numeric)
LANGUAGE sql STABLE AS $$
    SELECT atom_id, fin_prec, valid_from,
           round(((valid_from - fin_prec) / 365.25)::numeric, 1)
    FROM (
        SELECT m.atom_id, m.valid_from,
               lag(m.valid_to) OVER (PARTITION BY m.atom_id ORDER BY m.valid_from) AS fin_prec
        FROM   membership m
        WHERE  m.niveau = p_niveau
    ) s
    WHERE  fin_prec IS NOT NULL AND valid_from > fin_prec
    ORDER  BY valid_from - fin_prec DESC;
$$;

-- ---------------------------------------------------------------------------
-- check_coverage(date) : communes historiques (Cassini) rattachées à un
-- canton mais pas à une circonscription, ou l'inverse.
-- Le contrôle porte sur cassini et non sur atom_id : une commune éclatée
-- entre plusieurs cantons a des atomes-fractions côté canton, mais un seul
-- atome-commune côté circonscription — comparer atome à atome produirait des
-- faux positifs par construction.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_coverage(p_date date)
RETURNS TABLE (cassini text, present_canton boolean, present_circo boolean)
LANGUAGE sql STABLE AS $$
    WITH vivants AS (
        SELECT a.cassini,
               bool_or(m.niveau = 'canton') AS c,
               bool_or(m.niveau = 'circo')  AS i
        FROM   atom a
        JOIN   membership m ON m.atom_id = a.atom_id AND m.periode @> p_date
        GROUP  BY a.cassini
    )
    SELECT cassini, c, i FROM vivants WHERE NOT (c AND i);
$$;

-- ---------------------------------------------------------------------------
-- check_nesting(date) : cantons dont les atomes se répartissent sur plusieurs
-- circonscriptions. Sous scrutin de liste (circonscription = département)
-- c'est presque toujours vide ; sous scrutin uninominal, un canton partagé
-- entre deux circonscriptions est possible mais mérite vérification.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_nesting(p_date date)
RETURNS TABLE (canton text, nom text, n_circos bigint, circos text[])
LANGUAGE sql STABLE AS $$
    SELECT c.unit_id,
           unit_nom(c.unit_id, p_date),
           count(DISTINCT i.unit_id),
           array_agg(DISTINCT i.unit_id)
    FROM   membership c
    JOIN   membership i
           ON i.atom_id = c.atom_id AND i.niveau = 'circo' AND i.periode @> p_date
    WHERE  c.niveau = 'canton' AND c.periode @> p_date
    GROUP  BY c.unit_id
    HAVING count(DISTINCT i.unit_id) > 1
    ORDER  BY 3 DESC;
$$;

-- ---------------------------------------------------------------------------
-- check_orphans() : unités sans nom (créées d'office au chargement) et
-- incohérences résiduelles.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_orphans()
RETURNS TABLE (probleme text, n bigint, exemples text[])
LANGUAGE sql STABLE AS $$
    SELECT 'unite provisoire (absente des nomenclatures)', count(*),
           (array_agg(unit_id ORDER BY unit_id))[1:5]
    FROM   unit WHERE provisoire
    UNION ALL
    SELECT 'unite sans aucun membership', count(*),
           (array_agg(u.unit_id ORDER BY u.unit_id))[1:5]
    FROM   unit u
    WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id)
    UNION ALL
    SELECT 'atome sans aucun membership', count(*),
           (array_agg(a.atom_id ORDER BY a.atom_id))[1:5]
    FROM   atom a
    WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id)
    UNION ALL
    SELECT 'atome sans rattachement geometrique (insee_geofla NULL)', count(*),
           (array_agg(a.atom_id ORDER BY a.atom_id))[1:5]
    FROM   atom a WHERE a.insee_geofla IS NULL;
$$;

-- ---------------------------------------------------------------------------
-- Vue de confort : composition courante lisible.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_membership AS
SELECT m.membership_id, m.atom_id, a.cassini, a.fraction,
       m.niveau, m.unit_id, u.dep, unit_nom(m.unit_id, m.valid_from) AS nom_unite,
       m.valid_from, m.valid_to
FROM   membership m
JOIN   atom a USING (atom_id)
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau;

-- ---------------------------------------------------------------------------
-- rogne_poses — une pose dont un BOUT est déjà porté par la base, au MÊME
-- canton (ou à la même circonscription) et d'un seul tenant, est raccourcie à
-- ce qui manque. Ajoutée le 19 décembre 2026 pour `112` et `114`, que la
-- chaîne complète refusait.
--
-- Pourquoi : ces fichiers datent la fin de leurs poses de la date COG de la
-- fraction (1988, 1992) ; `79`, qui remonte les rattachements de 1999 jusqu'au
-- dernier acte qui compte, est allé plus loin quand `acte_sans_effet.csv` a
-- rangé les échanges de parcelles de 1987 et 1989 parmi les actes sans effet.
-- Il pose alors, au même canton, la fin de la période que le fichier allait
-- poser. Les deux lectures s'accordent ; seule la couture se déplace.
--
-- Une pose ENTIÈREMENT portée par la base, au même canton, est retirée de la
-- table de pose (c'est la règle du § 0 de `112` et de `114`) ; elle est rendue
-- avec `du_neuf` et `au_neuf` vides.
--
-- Ce qui n'est PAS rogné, et reste au garde-fou du fichier appelant : un
-- recouvrement par une AUTRE unité, une portion occupée au milieu de la pose.
--
-- La table de pose doit avoir `atom_id`, `unit_id`, `du`, `au`, et peut avoir
-- `niveau` (sinon : 'canton'). La table de trace, si elle est donnée, écarte
-- les rattachements que le fichier a lui-même posés à un passage précédent :
-- par `quoi = p_quoi AND cle = membership_id`, ou par `membership_id`.
-- Modifie la table de pose ; rend les lignes raccourcies.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION rogne_poses(p_pose regclass, p_trace regclass DEFAULT NULL,
                                       p_quoi text DEFAULT 'membership_pose')
RETURNS TABLE (atom_id text, unit_id text, du date, au date, du_neuf date, au_neuf date)
LANGUAGE plpgsql AS $f$
DECLARE
    v_niv  text := '''canton''';
    v_excl text := 'true';
BEGIN
    IF EXISTS (SELECT 1 FROM pg_attribute a WHERE a.attrelid = p_pose
                  AND a.attname = 'niveau' AND NOT a.attisdropped) THEN
        v_niv := 'p.niveau';
    END IF;
    IF p_trace IS NOT NULL THEN
        IF (SELECT count(*) FROM pg_attribute a WHERE a.attrelid = p_trace
               AND a.attname IN ('quoi', 'cle') AND NOT a.attisdropped) = 2 THEN
            v_excl := format('NOT EXISTS (SELECT 1 FROM %s t WHERE t.quoi = %L '
                             'AND t.cle = m.membership_id::text)', p_trace, p_quoi);
        ELSIF EXISTS (SELECT 1 FROM pg_attribute a WHERE a.attrelid = p_trace
                         AND a.attname = 'membership_id' AND NOT a.attisdropped) THEN
            v_excl := format('NOT EXISTS (SELECT 1 FROM %s t '
                             'WHERE t.membership_id = m.membership_id)', p_trace);
        END IF;
    END IF;
    RETURN QUERY EXECUTE format($q$
        WITH r AS (
            SELECT p.atom_id, p.unit_id, p.du, p.au,
                   min(lower(m.periode * daterange(p.du, p.au, '[)'))) AS lo,
                   max(upper(m.periode * daterange(p.du, p.au, '[)'))) AS hi,
                   sum(upper(m.periode * daterange(p.du, p.au, '[)'))
                       - lower(m.periode * daterange(p.du, p.au, '[)'))) AS jours
            FROM   %1$s p
            JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = %2$s
                               AND m.unit_id = p.unit_id
                               AND m.periode && daterange(p.du, p.au, '[)')
            WHERE  %3$s
              AND  NOT EXISTS (SELECT 1 FROM membership x
                                WHERE x.atom_id = p.atom_id AND x.niveau = %2$s
                                  AND x.unit_id <> p.unit_id
                                  AND x.periode && daterange(p.du, p.au, '[)'))
            GROUP  BY 1, 2, 3, 4
        ), c AS (
            SELECT r.atom_id, r.unit_id, r.du, r.au,
                   CASE WHEN r.hi = r.au THEN r.du ELSE r.hi END AS du_neuf,
                   CASE WHEN r.hi = r.au THEN r.lo ELSE r.au END AS au_neuf
            FROM   r
            WHERE  r.jours = r.hi - r.lo
              AND  ((r.hi = r.au AND r.lo > r.du) OR (r.lo = r.du AND r.hi < r.au))
        ), t AS (
            SELECT r.atom_id, r.unit_id, r.du, r.au FROM r
            WHERE  r.lo = r.du AND r.hi = r.au AND r.jours = r.au - r.du
        ), d AS (
            DELETE FROM %1$s p USING t
             WHERE p.atom_id = t.atom_id AND p.unit_id = t.unit_id
               AND p.du = t.du AND p.au = t.au
            RETURNING t.atom_id, t.unit_id, t.du, t.au, NULL::date AS du_neuf, NULL::date AS au_neuf
        ), u AS (
            UPDATE %1$s p SET du = c.du_neuf, au = c.au_neuf
              FROM c
             WHERE p.atom_id = c.atom_id AND p.unit_id = c.unit_id
               AND p.du = c.du AND p.au = c.au
            RETURNING c.atom_id, c.unit_id, c.du, c.au, c.du_neuf, c.au_neuf
        )
        SELECT DISTINCT * FROM (SELECT * FROM u UNION ALL SELECT * FROM d) x
        ORDER BY 1, 3$q$, p_pose, v_niv, v_excl);
END
$f$;
-- fin du § 03
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 04 — ancien 04_checks.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e04
-- ============================================================================
-- histgis — socle.sql § 04 : rapport de recette après chargement
-- Rien n'est modifié ici, tout est en lecture.
-- ============================================================================

SET search_path TO histgis, public;

\echo ''
\echo '=== 1. Effectifs par date (attendu : 87-90 dep, 2861-3028 cantons) ==='
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1876-06-01'), ('1885-06-01'),
               ('1900-06-01'), ('1914-06-01'), ('1928-06-01'),
               ('1936-06-01'), ('1940-06-01')) AS t(d),
       LATERAL count_units(d::date) c
ORDER  BY 1, c.niveau;

\echo ''
\echo '=== 2. Régime électoral déduit, par période ==='
SELECT regime, min(annee) AS depuis, max(annee) AS jusqu_a, count(*) AS n_annees
FROM   regime_electoral GROUP BY regime ORDER BY 2;

\echo ''
\echo '=== 3. Anomalies structurelles ==='
SELECT * FROM check_orphans();

\echo ''
\echo '=== 4. Trous de chronologie (top 10 par durée, niveau canton) ==='
SELECT * FROM check_gaps('canton') LIMIT 10;
\echo '--- volumétrie des trous ---'
SELECT 'canton' AS niveau, count(*) FROM check_gaps('canton')
UNION ALL SELECT 'circo', count(*) FROM check_gaps('circo');

\echo ''
\echo '=== 5. Couverture croisée canton / circo (communes Cassini) ==='
SELECT d::date AS date, count(*) FILTER (WHERE present_canton AND NOT present_circo) AS sans_circo,
       count(*) FILTER (WHERE present_circo AND NOT present_canton) AS sans_canton
FROM   (VALUES ('1876-06-01'), ('1885-06-01'), ('1914-06-01'), ('1936-06-01')) AS t(d),
       LATERAL check_coverage(d::date)
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '=== 6. Cantons à cheval sur plusieurs circonscriptions (1914, top 10) ==='
\echo '    (1914 = scrutin uninominal ; sous scrutin de liste le résultat est vide par construction)'
SELECT * FROM check_nesting('1914-06-01') LIMIT 10;

\echo ''
\echo '=== 7. Cohérence unit_version : la dernière version doit porter unit.nom ==='
SELECT count(*) AS versions_finales_divergentes
FROM (
    SELECT DISTINCT ON (uv.unit_id) uv.unit_id, uv.nom AS nom_final, u.nom
    FROM   unit_version uv JOIN unit u USING (unit_id)
    ORDER  BY uv.unit_id, uv.valid_from DESC
) s
WHERE nom_final IS DISTINCT FROM nom AND nom IS NOT NULL;

\echo ''
\echo '=== 8. Contrôle anti-chevauchement (doit renvoyer 0 partout) ==='
SELECT 'membership' AS objet, count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode
UNION ALL
SELECT 'unit_version', count(*)
FROM   unit_version a JOIN unit_version b
       ON a.unit_id = b.unit_id
      AND a.unit_version_id < b.unit_version_id AND a.periode && b.periode;

\echo ''
\echo '=== 9. Exemple : le canton de Montluçon-Est en 1885 ==='
SELECT unit_id, nom, dep, n_atomes
FROM   snapshot('1885-06-01', 'canton')
WHERE  nom ILIKE 'Montlu%'
ORDER  BY nom;
-- fin du § 04
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 05 — ancien 05_geom.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e05
-- ============================================================================
-- histgis — socle.sql § 05 : géométries
--
-- Prérequis : la trame GEOFLA 2011 doit être chargée AVANT, dans la table
-- histgis.geofla_commune. Voir README, section « Géométrie ».
--
--   ogr2ogr -f PostgreSQL PG:"dbname=histgis" COMMUNE.SHP \
--       -nln histgis.geofla_commune -nlt MULTIPOLYGON \
--       -lco GEOMETRY_NAME=geom -lco FID=gid -a_srs EPSG:2154 -overwrite
--
-- Rejouable : recrée atom_geom à chaque passage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.geofla_commune') IS NULL THEN
        RAISE EXCEPTION 'Table histgis.geofla_commune absente : charger COMMUNE.SHP avec ogr2ogr avant ce script.';
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS geofla_commune_insee_idx ON geofla_commune (insee_com);
CREATE INDEX IF NOT EXISTS geofla_commune_geom_idx  ON geofla_commune USING gist (geom);

-- ---------------------------------------------------------------------------
-- atom_geom : un polygone par atome.
--
-- Deux atomes peuvent porter le MÊME polygone, et c'est voulu :
--   - deux communes historiques fusionnées depuis partagent un code INSEE ;
--   - une commune éclatée entre plusieurs cantons donne autant d'atomes-
--     fractions, sans géométrie propre (l'extracteur le dit explicitement).
-- Conséquence à assumer : si ces atomes tombent dans des unités différentes,
-- les polygones dissous se recouvrent. La colonne `partagee` les repère et
-- check_geom_overlap() mesure l'ampleur du phénomène.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS atom_geom;
CREATE TABLE atom_geom (
    atom_id  text PRIMARY KEY REFERENCES atom(atom_id) ON DELETE CASCADE,
    geom     geometry(MultiPolygon, 2154) NOT NULL,
    -- 'successeur' est posé par socle.sql § 06
    source   text NOT NULL CHECK (source IN ('geofla', 'union_prefixe', 'absorbee', 'successeur')),
    partagee boolean NOT NULL DEFAULT false
);

-- 1. jointure directe sur le code INSEE
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       'geofla'
FROM   atom a
JOIN   geofla_commune g ON g.insee_com = a.insee_geofla
GROUP  BY a.atom_id;

-- 2. rattrapages listés dans geom_correspondance.csv
--    'union_prefixe' : Lyon et Marseille, dont les arrondissements portent
--    des codes préfixés (69381-69389, 13201-13216)
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       'union_prefixe'
FROM   atom a
JOIN   diag_geom_correspondance d ON d.insee = a.insee_geofla
JOIN   geofla_commune g ON g.insee_com LIKE d.cible || '%'
WHERE  d.methode = 'union_prefixe'
  AND  NOT EXISTS (SELECT 1 FROM atom_geom ag WHERE ag.atom_id = a.atom_id)
GROUP  BY a.atom_id;

--    'absorbee' : la commune a fusionné après 2011, on prend l'absorbante
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       'absorbee'
FROM   atom a
JOIN   diag_geom_correspondance d ON d.insee = a.insee_geofla
JOIN   geofla_commune g ON g.insee_com = d.cible
WHERE  d.methode = 'absorbee'
  AND  NOT EXISTS (SELECT 1 FROM atom_geom ag WHERE ag.atom_id = a.atom_id)
GROUP  BY a.atom_id;

-- 3. marquage des polygones servant à plusieurs atomes
UPDATE atom_geom ag SET partagee = true
FROM  (SELECT insee_geofla FROM atom
       WHERE insee_geofla IS NOT NULL
       GROUP BY insee_geofla HAVING count(*) > 1) d
JOIN  atom a ON a.insee_geofla = d.insee_geofla
WHERE ag.atom_id = a.atom_id;

CREATE INDEX atom_geom_geom_idx ON atom_geom USING gist (geom);
ANALYZE atom_geom;

-- ---------------------------------------------------------------------------
-- snapshot_geom(date, niveau) : la carte, enfin. Une ligne par unité vivante,
-- avec sa géométrie dissoute. `n_sans_geom` dit combien d'atomes manquent à
-- l'appel — une unité avec n_sans_geom > 0 est incomplète, pas fausse.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION snapshot_geom(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (
    unit_id     text,
    niveau      text,
    dep         char(2),
    nom         text,
    n_atomes    bigint,
    n_sans_geom bigint,
    n_partagees bigint,
    geom        geometry(MultiPolygon, 2154)
)
LANGUAGE sql STABLE AS $$
    SELECT u.unit_id,
           u.niveau,
           u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           count(*) FILTER (WHERE ag.atom_id IS NULL),
           count(*) FILTER (WHERE ag.partagee),
           ST_Multi(ST_UnaryUnion(ST_Collect(ag.geom)))
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    LEFT   JOIN atom_geom ag ON ag.atom_id = m.atom_id
    WHERE  m.niveau = p_niveau
      AND  m.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION snapshot_geom(date, text) IS
    'Carte dissoute à une date. Ex : SELECT unit_id, nom, geom FROM snapshot_geom(''1885-06-01'');';

-- ---------------------------------------------------------------------------
-- check_geom() : ce qui manque.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_geom()
RETURNS TABLE (probleme text, n bigint, exemples text[])
LANGUAGE sql STABLE AS $$
    SELECT 'atome sans geometrie', count(*),
           (array_agg(a.atom_id ORDER BY a.atom_id))[1:5]
    FROM   atom a
    WHERE  NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = a.atom_id)
    UNION ALL
    SELECT 'polygone partage entre plusieurs atomes', count(*),
           (array_agg(atom_id ORDER BY atom_id))[1:5]
    FROM   atom_geom WHERE partagee
    UNION ALL
    SELECT 'geometrie invalide', count(*),
           (array_agg(atom_id ORDER BY atom_id))[1:5]
    FROM   atom_geom WHERE NOT ST_IsValid(geom)
    UNION ALL
    SELECT 'source ' || source, count(*), (array_agg(atom_id))[1:3]
    FROM   atom_geom GROUP BY source;
$$;

-- ---------------------------------------------------------------------------
-- check_geom_overlap(date, niveau) : unités qui se recouvrent à une date.
-- Conséquence directe des polygones partagés ; à connaître avant de publier
-- une carte. La surface commune est donnée en km².
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_geom_overlap(p_date date, p_niveau text DEFAULT 'canton')
RETURNS TABLE (unit_a text, unit_b text, surface_km2 numeric)
LANGUAGE sql STABLE AS $$
    WITH s AS (SELECT unit_id, geom FROM snapshot_geom(p_date, p_niveau)
               WHERE geom IS NOT NULL)
    SELECT a.unit_id, b.unit_id,
           round((ST_Area(ST_Intersection(a.geom, b.geom)) / 1e6)::numeric, 3)
    FROM   s a JOIN s b ON a.unit_id < b.unit_id AND ST_Overlaps(a.geom, b.geom)
    WHERE  ST_Area(ST_Intersection(a.geom, b.geom)) > 1000   -- > 1000 m²
    ORDER  BY 3 DESC;
$$;

\echo ''
\echo '=== Géométries chargées ==='
SELECT * FROM check_geom();

-- ---------------------------------------------------------------------------
-- Contrôle des préfixes : un préfixe trop long ne casse rien, il ampute en
-- silence. C'est arrivé — `1320` au lieu de `132` pour Marseille ne prenait que
-- les arrondissements 1 à 9 et perdait 133,66 km² sans qu'aucun contrôle ne
-- bronche, l'atome ayant bien une géométrie. Seule la comparaison à une source
-- extérieure l'a révélé. D'où ce tableau, à lire à chaque chargement.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Préfixes union_prefixe : ce que chacun capte ==='
\echo '    Vérifier que le compte correspond au nombre d''arrondissements'
\echo '    attendu — Paris 20, Marseille 16, Lyon 9. Un compte inférieur'
\echo '    signale un préfixe trop long, donc une commune amputée.'
SELECT d.insee,
       d.cible,
       count(g.insee_com)                              AS captees,
       round((sum(ST_Area(g.geom)) / 1e6)::numeric, 2) AS km2,
       (SELECT count(*) FROM geofla_commune g2
         WHERE g2.insee_com LIKE left(d.cible, 3) || '%')
                                                       AS captees_si_3_car,
       min(g.insee_com) || ' … ' || max(g.insee_com)   AS plage
FROM   diag_geom_correspondance d
LEFT   JOIN geofla_commune g ON g.insee_com LIKE d.cible || '%'
WHERE  d.methode = 'union_prefixe'
GROUP  BY d.insee, d.cible
ORDER  BY d.insee;
-- fin du § 05
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 06 — ancien 06_insee_mvt.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e06
-- ============================================================================
-- histgis — socle.sql § 06 : rattraper les communes disparues avant 2011
--
-- Les atomes dont le code INSEE d'époque a disparu (fusions, pour l'essentiel
-- celles de la loi Marcellin de 1971) n'ont pas de polygone GEOFLA. On suit
-- les mouvements de communes publiés par l'INSEE jusqu'au 1er janvier 2011
-- pour trouver la commune qui les a absorbés.
--
-- Prérequis : socle.sql § 05 exécuté, et le fichier INSEE téléchargé :
--   curl -O https://www.insee.fr/fr/statistiques/fichier/8377162/v_mvt_commune_2025.csv
--
-- Usage :
--   psql -d histgis -v mvt=/chemin/v_mvt_commune_2025.csv -v etape=06 -f socle.sql
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Millésime GEOFLA : on ne rejoue les mouvements que jusque-là.
\set butoir '2011-01-01'

-- ---------------------------------------------------------------------------
-- 1. Les mouvements, tels que publiés
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS insee_mvt;
CREATE TABLE insee_mvt (
    mod         text,   -- type de mouvement (31 fusion, 32-34 commune nouvelle…)
    date_eff    date,
    typecom_av  text, com_av text, tncc_av text, ncc_av text,
    nccenr_av   text, libelle_av text,
    typecom_ap  text, com_ap text, tncc_ap text, ncc_ap text,
    nccenr_ap   text, libelle_ap text
);

\set cmd '\\copy insee_mvt FROM ' :'mvt' ' WITH (FORMAT csv, HEADER true)'
:cmd

CREATE INDEX insee_mvt_av_idx ON insee_mvt (com_av);

-- ---------------------------------------------------------------------------
-- 2. Fermeture transitive : ancien code -> code vivant en 2011
--
--    Modalités retenues, celles qui font disparaître un code au profit d'un
--    autre : 31 fusion simple, 32/33 commune nouvelle, 34 transformation de
--    fusion-association, 41 changement de département, 50 transfert de
--    chef-lieu. Les changements de nom (10) ne touchent pas le code, les
--    rétablissements (21) vont dans l'autre sens.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS commune_successeur;
CREATE TABLE commune_successeur (
    insee_ancien char(5) PRIMARY KEY,
    insee_2011   char(5) NOT NULL,
    n_sauts      smallint NOT NULL,
    dans_geofla  boolean NOT NULL
);

WITH RECURSIVE arcs AS (
    SELECT DISTINCT com_av, com_ap
    FROM   insee_mvt
    WHERE  mod IN ('31', '32', '33', '34', '41', '50')
      AND  com_av IS DISTINCT FROM com_ap
      AND  date_eff <= :'butoir'::date
),
chaine (depart, courant, n, vus) AS (
    SELECT com_av, com_ap, 1, ARRAY[com_av, com_ap]
    FROM   arcs
    UNION ALL
    -- `vus` coupe les cycles : une commune peut être absorbée puis rétablie
    SELECT c.depart, a.com_ap, c.n + 1, c.vus || a.com_ap
    FROM   chaine c
    JOIN   arcs a ON a.com_av = c.courant
    WHERE  c.n < 10 AND NOT (a.com_ap = ANY (c.vus))
)
INSERT INTO commune_successeur (insee_ancien, insee_2011, n_sauts, dans_geofla)
SELECT DISTINCT ON (depart)
       depart, courant, n,
       EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = courant)
FROM   chaine
-- une commune encore présente dans GEOFLA n'a pas besoin de successeur :
-- l'exclure évite de la réécrire au passage d'un aller-retour absorption /
-- rétablissement
WHERE  NOT EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = depart)
-- on préfère un aboutissement réellement présent dans GEOFLA, et le plus
-- tardif possible : c'est l'état de la commune au millésime 2011
ORDER  BY depart,
          EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = courant) DESC,
          n DESC;

ANALYZE commune_successeur;

-- ---------------------------------------------------------------------------
-- 3. Étape 4 du chargement géométrique
-- ---------------------------------------------------------------------------
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       'successeur'
FROM   atom a
JOIN   commune_successeur s ON s.insee_ancien = a.insee_geofla
JOIN   geofla_commune g     ON g.insee_com   = s.insee_2011
WHERE  NOT EXISTS (SELECT 1 FROM atom_geom ag WHERE ag.atom_id = a.atom_id)
GROUP  BY a.atom_id;

-- le partage de polygone s'étend forcément : plusieurs communes absorbées
-- par la même commune actuelle pointent désormais vers le même polygone
UPDATE atom_geom ag SET partagee = true
FROM  (SELECT ag2.geom
       FROM   atom_geom ag2
       GROUP  BY ag2.geom HAVING count(*) > 1) d
WHERE ST_Equals(ag.geom, d.geom) AND NOT ag.partagee;

ANALYZE atom_geom;

\echo ''
\echo '=== Correspondances construites ==='
SELECT count(*) AS successions,
       count(*) FILTER (WHERE dans_geofla) AS aboutissant_dans_geofla,
       max(n_sauts) AS chaine_la_plus_longue
FROM   commune_successeur;

\echo ''
\echo '=== Géométries après rattrapage ==='
SELECT * FROM check_geom();

\echo ''
\echo '=== Ce qui résiste (par département) ==='
SELECT left(a.insee_geofla, 2) AS dep, count(*)
FROM   atom a
WHERE  NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = a.atom_id)
GROUP  BY 1 ORDER BY 2 DESC LIMIT 10;
-- fin du § 06
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 07 — ancien 07_reliquat.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e07
-- ============================================================================
-- histgis — socle.sql § 07 : les 17 communes que l'INSEE ne rattrape pas
--
-- Elles ont disparu avant 1943 (hors du champ du fichier des mouvements), ou
-- portent un code 2A/2B forgé par TRF-GIS pour la Corse. Leur devenir est
-- documenté par la base HAC (source_data/HAC/communal.tab), colonne des
-- fusions : « réunie en AAAA, à X / Y ».
--
-- Le rattachement se fait par NOM contre GEOFLA, pas par code : ces codes
-- n'existent nulle part ailleurs.
--
-- Usage : psql -d histgis -v etape=07 -f socle.sql   (après 05 et 06)
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Les sources d'`atom_geom` sont déclarées dans une table, pas dans un CHECK :
-- ce fichier ne connaît pas celles que 15, 21 et 24 poseront après lui, et une
-- liste écrite ici les invaliderait au moindre rejeu. Voir l'explication
-- complète en tête de `socle.sql § 15`.
CREATE TABLE IF NOT EXISTS atom_geom_source (
    source   text PRIMARY KEY,
    pose_par text NOT NULL,
    note     text
);

INSERT INTO atom_geom_source (source, pose_par, note)
SELECT DISTINCT ag.source, 'préexistant',
       'trouvée en base lors de la conversion du CHECK en table'
FROM   atom_geom ag
WHERE  ag.source IS NOT NULL
ON     CONFLICT (source) DO NOTHING;

INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('geofla',        '07_reliquat.sql', 'polygone GEOFLA 2011 tel quel'),
    ('union_prefixe', '07_reliquat.sql', 'union des arrondissements municipaux'),
    ('absorbee',      '07_reliquat.sql', 'commune absorbée, polygone du successeur'),
    ('successeur',    '07_reliquat.sql', 'résolue par la chaîne des mouvements'),
    ('hac',           '07_reliquat.sql', 'fusion ancienne documentée par HAC'),
    ('hac_partage',   '07_reliquat.sql', 'HAC, territoire réparti : premier successeur retenu')
ON CONFLICT (source) DO NOTHING;

ALTER TABLE atom_geom DROP CONSTRAINT IF EXISTS atom_geom_source_check;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint
                    WHERE conname = 'atom_geom_source_fk') THEN
        ALTER TABLE atom_geom
            ADD CONSTRAINT atom_geom_source_fk
            FOREIGN KEY (source) REFERENCES atom_geom_source (source);
    END IF;
END $$;

-- Comparaison de noms tolérante : GEOFLA écrit en capitales sans accents,
-- HAC avec accents et apostrophes typographiques.
CREATE OR REPLACE FUNCTION nom_cle(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $$
    SELECT replace(replace(replace(upper(translate(t,
               'àâäéèêëîïôöùûüçÀÂÄÉÈÊËÎÏÔÖÙÛÜÇ''’',
               'aaaeeeeiioouuucAAAEEEEIIOOUUUC  ')),
           ' ', ''), '-', ''), '.', '');
$$;

-- ---------------------------------------------------------------------------
-- Le relevé, tiré de HAC. `partage` = la commune a été répartie entre
-- plusieurs successeurs ; on retient le premier et on note les autres.
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE reliquat (
    insee_ancien char(5),
    ancien_nom   text,
    cible_nom    text,
    partage      boolean,
    autres       text
);

INSERT INTO reliquat VALUES
 ('01220', 'Lompnes',                   'Hauteville-Lompnes',        false, NULL),
 ('2A237', 'Poggio',                    'Sainte-Lucie-de-Tallano',   false, NULL),
 ('2A294', 'Sant''Andrea',              'Sainte-Lucie-de-Tallano',   false, NULL),
 ('2A325', 'Tivolaggio',                'Propriano',                 false, NULL),
 ('2B044', 'Brustico',                  'Carcheto-Brustico',         false, NULL),
 ('2B076', 'Cassano',                   'Montegrosso',               false, NULL),
 ('2B151', 'Lunghignano',               'Montegrosso',               false, NULL),
 ('54448', 'Regniéville',               'Thiaucourt-Regniéville',    false, NULL),
 ('54454', 'Remenauville',              'Limey-Remenauville',        false, NULL),
 ('66131', 'Palalda',                   'Amélie-les-Bains-Palalda',  false, NULL),
 ('08227', 'Hocmont',                   'Guignicourt-sur-Vence',     true,  'Touligny'),
 ('45117', 'Creuzy',                    'Chevilly',                  true,  'Sougy'),
 ('51385', 'Moronvilliers',             'Pontfaverger-Moronvilliers', true, 'Saint-Hilaire-le-Petit / Saint-Martin-l''Heureux'),
 ('51606', 'Verdey',                    'Les Essarts-lès-Sézanne',   true,  'Lachy / Moeurs-Verdey'),
 ('60606', 'Sarron',                    'Pont-Sainte-Maxence',       true,  'Saint-Martin-Longueau'),
 ('77362', 'Pierrelez',                 'Cerneux',                   true,  'Sancy-lès-Provins');
-- 69232 Saint-Rambert-l'Île-Barbe, réunie à Lyon en 1963, est traitée à part :
-- Lyon n'existe dans GEOFLA que sous forme d'arrondissements (6938x).

-- ---------------------------------------------------------------------------
-- Rattachement par nom
-- ---------------------------------------------------------------------------
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       CASE WHEN r.partage THEN 'hac_partage' ELSE 'hac' END
FROM   atom a
JOIN   reliquat r       ON r.insee_ancien = a.insee_geofla
JOIN   geofla_commune g ON nom_cle(g.nom_comm) = nom_cle(r.cible_nom)
WHERE  NOT EXISTS (SELECT 1 FROM atom_geom ag WHERE ag.atom_id = a.atom_id)
GROUP  BY a.atom_id, r.partage;

-- Saint-Rambert-l'Île-Barbe -> Lyon, c'est-à-dire l'union des arrondissements
INSERT INTO atom_geom (atom_id, geom, source)
SELECT a.atom_id,
       ST_Multi(ST_UnaryUnion(ST_Collect(g.geom))),
       'hac'
FROM   atom a
JOIN   geofla_commune g ON g.insee_com LIKE '6938%'
WHERE  a.insee_geofla = '69232'
  AND  NOT EXISTS (SELECT 1 FROM atom_geom ag WHERE ag.atom_id = a.atom_id)
GROUP  BY a.atom_id;

ANALYZE atom_geom;

-- ---------------------------------------------------------------------------
-- Contrôles
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Noms HAC introuvables dans GEOFLA (doit être vide) ==='
SELECT r.insee_ancien, r.ancien_nom, r.cible_nom
FROM   reliquat r
WHERE  NOT EXISTS (SELECT 1 FROM geofla_commune g
                   WHERE nom_cle(g.nom_comm) = nom_cle(r.cible_nom));

\echo ''
\echo '=== Noms HAC ambigus (plusieurs communes GEOFLA du même nom) ==='
SELECT r.insee_ancien, r.cible_nom, count(*) AS n_communes,
       array_agg(g.insee_com ORDER BY g.insee_com) AS codes
FROM   reliquat r
JOIN   geofla_commune g ON nom_cle(g.nom_comm) = nom_cle(r.cible_nom)
GROUP  BY r.insee_ancien, r.cible_nom
HAVING count(*) > 1;

\echo ''
\echo '=== Géométries, état final ==='
SELECT * FROM check_geom();
-- fin du § 07
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 11 — ancien 11_scission.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e11
-- ============================================================================
-- histgis — socle.sql § 11 : combler les trous de couverture
--
-- Le problème, établi par 09 et 10
-- --------------------------------
-- Il manque 5 926 km² à notre couverture en 1870, 743 en 1940, et l'écart est
-- à sens unique : nous ne revendiquons jamais un territoire de trop. Ce sont
-- des communes de la trame 2011 qu'aucun atome ne réclame — celles nées d'une
-- scission postérieure à la date.
--
-- Ce qui rend le correctif bon marché
-- -----------------------------------
-- L'essentiel de ces communes est né ENTRE 1870 ET 1940. TRF-GIS les suit :
-- elles ont déjà un atome, dont le `membership` commence à leur année de
-- création. Le Grau-du-Roi 1879, La Londe-les-Maures 1901,
-- Port-Saint-Louis-du-Rhône 1904, Le Lavandou 1913, Saint-Martin-de-Crau 1925.
-- Rien à aller chercher dehors : il suffit de prolonger leur rattachement vers
-- l'arrière.
--
-- Ce que cela suppose d'admettre
-- ------------------------------
-- Que le territoire d'une commune soit rattaché à un canton avant que la
-- commune existe. C'est cohérent avec le modèle : l'atome est défini comme la
-- plus petite unité au rattachement STABLE, pas comme une commune. Le
-- territoire du futur Grau-du-Roi appartenait bien à un canton en 1870 — celui
-- d'Aigues-Mortes, dont il a été détaché.
--
-- L'hypothèse de fond : une commune nouvelle reste dans le canton de sa mère.
-- Vraie presque toujours, fausse parfois. Elle n'est pas invérifiable —
-- `controle_gay.sh` la note, avant et après.
--
-- Quatre garde-fous
-- -----------------
--   1. Seul le PREMIER rattachement est prolongé. Les trous en milieu de
--      chronologie ne sont pas comblés : les 1 690 atomes absents de 1871 à
--      1919 sont l'Alsace-Moselle, et ce trou-là doit rester.
--   2. Le prolongement suit la chronologie du canton d'accueil, pas le
--      calendrier. Une commune alsacienne créée sous administration allemande
--      et apparue en 1919 ne sera prolongée que sur les périodes où son canton
--      a lui-même des membres — donc pas entre 1871 et 1919.
--   3. Les recodages sont écartés. Si un autre atome portant le même code
--      INSEE était actif juste avant, le territoire était déjà couvert :
--      prolonger le doublerait au lieu de le combler.
--   4. Le prolongement ne franchit pas une interruption du canton d'accueil.
--
-- Le quatrième mérite un mot, il a été ajouté après coup. Les garde-fous 1 et
-- 2 ne suffisaient pas : ils laissaient passer les cantons d'Alsace-Moselle,
-- dont le canton d'accueil A des membres en 1870 comme en 1921 — mais pas les
-- mêmes cantons. TRF-GIS réutilise les codes `depct` de part et d'autre de la
-- rupture de 1871 : le 5705 de 1870 (numérotation de la Meurthe) et le 5705 de
-- 1921 (Moselle reconstituée) sont deux cantons différents sous une même
-- clé. Prolonger jusqu'en 1870 rattachait donc la commune à un canton qui
-- n'était pas le sien.
--
-- Correction : on ne garde que la plage d'existence CONTINUE du canton
-- d'accueil aboutissant à la date d'apparition. Pour une commune mosellane
-- apparue en 1921, cela donne 1919-1920 et rien avant — ce qui est exact.
-- Le prix est un peu de territoire alsacien-mosellan qui redevient non
-- couvert avant 1871, et c'est honnête : nous ne savons pas à quel canton il
-- appartenait.
--
-- Ce qui a été essayé, mesuré, et ABANDONNÉ — 20 août 2026
-- ---------------------------------------------------------
-- Le pari ci-dessus prolonge l'unité que la commune elle-même rejoint à sa
-- création. HAC — *Des villages de Cassini aux communes d'aujourd'hui* — nomme
-- sa MÈRE, pour 444 créations de la fenêtre sur 447 (`extraction/hac/hac_filiation.py`).
-- Il était tentant de bâtir sur ce fait plutôt que sur un pari : recopier la
-- chronologie de la mère, année par année, et ne garder le pari qu'en repli.
--
-- **C'était plus mauvais.** Mesuré par `controle_gay.sh`, avant et après :
--
--                        paris perdus   taux      atomes mal placés (1870)
--   pari (état actuel)      4 / 414     99,0 %              151
--   filiation HAC          11 / 425     97,4 %              155
--
-- Les sept cas où les deux voies divergeaient sont passés dans le canton de la
-- mère nommée, et **Gay les compte tous les sept comme mal placés** :
-- Pornichet, Charantonnay, Aboën, Bagnoles-de-l'Orne, Saint-Edmond,
-- Le Pont-de-Claix, Beauchamp.
--
-- La cause est claire, et elle était écrite comme réserve dans
-- `45_controle_hac.sql` : **HAC ne nomme qu'une mère quand il y en a
-- plusieurs.** Pornichet est créée en 1900 à partir d'Escoublac ET de
-- Saint-Nazaire ; HAC ne cite qu'Escoublac. Le canton d'attribution à la
-- création reflète où le territoire se trouvait administrativement ; la mère
-- citée reflète l'origine paroissiale. Ce ne sont pas les mêmes faits.
--
-- Ce qu'il faut en retenir. Une source qui nomme un fait n'est pas
-- automatiquement meilleure qu'un pari mesuré : encore faut-il qu'elle nomme
-- LE fait dont on a besoin. Ici la filiation est vraie et ne répond pas à la
-- question posée, qui porte sur le canton.
--
-- HAC garde ses deux emplois utiles : **contrôler** ce pari
-- (`45_controle_hac.sql`, qui ne modifie rien) et nommer la mère des ~37
-- communes nées pendant la série et absentes de TRF-GIS, que ni `11` ni `15`
-- ne peuvent traiter. Voir `RESTE_A_FAIRE.md`.
--
-- Réversible : toutes les lignes ajoutées sont tracées dans `scission_trace`,
-- et la section 5 donne la commande pour les retirer.
--
-- Prérequis : base chargée (load.sh, 05 → 06 → 07). 08-10 non nécessaires.
-- Rejouable : le script retire ses propres lignes avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.membership') IS NULL THEN
        RAISE EXCEPTION 'membership absente : lancer load.sh avant.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Table de trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS scission_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    niveau        text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    debut_reel    date NOT NULL,   -- date d'apparition réelle de l'atome
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM scission_trace t WHERE t.membership_id = m.membership_id);
TRUNCATE scission_trace;

-- ---------------------------------------------------------------------------
-- 1. Les candidats
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS scission_candidat;
CREATE TABLE scission_candidat AS
WITH bornes AS (
    SELECT min(valid_from) AS d0, max(valid_to) AS d1 FROM membership
),
-- première apparition de chaque atome, par niveau
debut AS (
    SELECT m.atom_id, m.niveau, min(m.valid_from) AS debut
    FROM   membership m
    GROUP  BY 1, 2
    HAVING min(m.valid_from) > (SELECT d0 FROM bornes)
),
-- l'unité rejointe à cette première apparition
cible AS (
    SELECT d.atom_id, d.niveau, d.debut, m.unit_id
    FROM   debut d
    JOIN   membership m ON m.atom_id = d.atom_id
                       AND m.niveau  = d.niveau
                       AND m.valid_from = d.debut
)
SELECT c.atom_id, c.niveau, c.debut, c.unit_id,
       a.insee_geofla,
       a.fraction,
       -- garde-fou 3 : un autre atome portait-il déjà ce code juste avant ?
       EXISTS (
           SELECT 1
           FROM   atom ay
           JOIN   membership my ON my.atom_id = ay.atom_id AND my.niveau = c.niveau
           WHERE  ay.atom_id <> c.atom_id
             AND  ay.insee_geofla IS NOT NULL
             AND  ay.insee_geofla = a.insee_geofla
             AND  my.periode @> (c.debut - 1)
       ) AS recodage
FROM   cible c
JOIN   atom a ON a.atom_id = c.atom_id;

CREATE INDEX scission_candidat_idx ON scission_candidat (atom_id, niveau);

\echo ''
\echo '============================================================'
\echo ' SCISSIONS — prolongement des rattachements vers l''arrière'
\echo '============================================================'

\echo ''
\echo '=== 1. Atomes apparus en cours de série ==='
SELECT niveau,
       count(*)                                   AS candidats,
       count(*) FILTER (WHERE recodage)           AS ecartes_recodage,
       count(*) FILTER (WHERE fraction)           AS dont_fractions,
       count(*) FILTER (WHERE insee_geofla IS NULL) AS sans_code_insee,
       min(debut)                                 AS plus_tot,
       max(debut)                                 AS plus_tard
FROM   scission_candidat GROUP BY niveau ORDER BY niveau;

\echo ''
\echo '--- répartition des apparitions par décennie (niveau canton) ---'
SELECT (extract(decade FROM debut) * 10)::int AS decennie,
       count(*) FILTER (WHERE NOT recodage) AS retenus,
       count(*) FILTER (WHERE recodage)     AS ecartes
FROM   scission_candidat WHERE niveau = 'canton'
GROUP  BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 2. Les périodes à combler
--
-- Année par année, on ne retient que celles où le canton d'accueil a
-- lui-même au moins un membre — c'est le garde-fou 2. Les années retenues sont
-- ensuite recollées en intervalles continus (îlots), pour ne pas gonfler
-- `membership` d'une ligne par an.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS scission_ilot;
CREATE TABLE scission_ilot AS
WITH bornes AS (
    SELECT min(valid_from) AS d0, max(valid_to) AS d1 FROM membership
),
annees AS (
    SELECT generate_series(extract(year FROM d0)::int,
                           extract(year FROM d1)::int - 1) AS y
    FROM   bornes
),
vivant AS (
    SELECT c.atom_id, c.niveau, c.unit_id, c.debut, a.y
    FROM   scission_candidat c
    CROSS  JOIN annees a
    WHERE  NOT c.recodage
      -- un atome sans code INSEE n'a pas de polygone : le prolonger
      -- n'apporterait rien et alourdirait `membership` pour rien
      AND  c.insee_geofla IS NOT NULL
      -- l'année entière doit tenir AVANT la date d'apparition. Le test porte
      -- sur la fin de l'année et non sur son début : si une apparition
      -- tombait en cours d'année, un test sur le 1er janvier laisserait
      -- l'intervalle déborder sur `debut` et la contrainte EXCLUDE
      -- refuserait l'insertion.
      AND  make_date(a.y + 1, 1, 1) <= c.debut
      AND  EXISTS (
               SELECT 1 FROM membership mu
               WHERE  mu.unit_id = c.unit_id
                 AND  mu.niveau  = c.niveau
                 AND  mu.periode @> make_date(a.y, 6, 1)
           )
),
-- gaps and islands : y - rang est constant sur une suite d'années consécutives
iles AS (
    SELECT atom_id, niveau, unit_id, debut, y,
           y - row_number() OVER (PARTITION BY atom_id, niveau, unit_id ORDER BY y) AS ilot
    FROM   vivant
),
groupes AS (
    SELECT atom_id, niveau, unit_id, debut,
           min(y) AS y_min, max(y) AS y_max, count(*) AS n_annees
    FROM   iles
    GROUP  BY atom_id, niveau, unit_id, debut, ilot
)
-- garde-fou 4 : seul l'îlot qui TOUCHE la date d'apparition est retenu. Les
-- îlots antérieurs sont séparés de `debut` par une interruption du canton
-- d'accueil — franchir cette interruption, c'est supposer que le canton est
-- resté le même de part et d'autre, ce que la rupture de 1871 dément.
SELECT atom_id, niveau, unit_id, debut,
       make_date(y_min, 1, 1)     AS valid_from,
       make_date(y_max + 1, 1, 1) AS valid_to,
       n_annees,
       (y_max = extract(year FROM debut)::int - 1) AS retenu
FROM   groupes;

DROP TABLE IF EXISTS scission_periode;
CREATE TABLE scission_periode AS
SELECT atom_id, niveau, unit_id, debut, valid_from, valid_to, n_annees
FROM   scission_ilot WHERE retenu;

\echo ''
\echo '=== 2. Périodes reconstituées ==='
SELECT niveau,
       count(DISTINCT atom_id) AS atomes,
       count(*)                AS intervalles,
       sum(n_annees)           AS annees_comblees,
       round(avg(n_annees), 1) AS annees_par_atome
FROM   scission_periode GROUP BY niveau ORDER BY niveau;

\echo ''
\echo '--- îlots écartés par le garde-fou 4 ---'
\echo '    Périodes où le canton d''accueil existait, mais séparées de la date'
\echo '    d''apparition par une interruption. Presque toujours la rupture de'
\echo '    1871 en Alsace-Moselle : le canton portant ce code avant 1871 n''est'
\echo '    pas celui qui porte le même code après 1919.'
SELECT niveau,
       count(*) FILTER (WHERE retenu)     AS ilots_retenus,
       count(*) FILTER (WHERE NOT retenu) AS ilots_ecartes,
       sum(n_annees) FILTER (WHERE NOT retenu) AS annees_ecartees
FROM   scission_ilot GROUP BY niveau ORDER BY niveau;

\echo ''
\echo '--- les 15 plus longs îlots écartés ---'
SELECT atom_id, niveau, unit_id, valid_from, valid_to, debut, n_annees
FROM   scission_ilot WHERE NOT retenu
ORDER  BY n_annees DESC LIMIT 15;

-- ---------------------------------------------------------------------------
-- 3. Insertion
--
-- La contrainte EXCLUDE ne peut pas se plaindre : toutes les périodes posées
-- sont antérieures à `debut`, où l'atome n'avait par définition aucun
-- rattachement. Si elle se plaint quand même, c'est que le raisonnement est
-- faux quelque part — et c'est très bien qu'elle le dise.
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to
    FROM   scission_periode
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO scission_trace (membership_id, atom_id, unit_id, niveau,
                            valid_from, valid_to, debut_reel)
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau,
       i.valid_from, i.valid_to, p.debut
FROM   ins i
JOIN   scission_periode p ON p.atom_id = i.atom_id
                         AND p.niveau  = i.niveau
                         AND p.valid_from = i.valid_from;

ANALYZE membership;

\echo ''
\echo '=== 3. Ce qui a été posé ==='
SELECT niveau, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   scission_trace GROUP BY niveau ORDER BY niveau;

-- ---------------------------------------------------------------------------
-- 4. Effet sur la couverture
--
-- Indicateur, pas mesure : la somme des surfaces majore le gain réel, deux
-- atomes pouvant partager un polygone. La mesure qui fait foi est celle de
-- `controle_gay.sh`, contre une source extérieure.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Surface rendue à la couverture (majorant) ==='
SELECT d::date AS date,
       count(DISTINCT t.atom_id)                          AS atomes_ajoutes,
       round((sum(ST_Area(g.geom)) / 1e6)::numeric, 0)    AS km2
FROM   (VALUES ('1870-06-01'), ('1900-06-01'), ('1940-06-01')) AS v(d)
JOIN   scission_trace t
       ON t.niveau = 'canton'
      AND daterange(t.valid_from, t.valid_to, '[)') @> v.d::date
JOIN   atom_geom g ON g.atom_id = t.atom_id
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '--- les 20 plus grandes surfaces rendues, à 1870 ---'
SELECT t.atom_id, a.insee_geofla, t.unit_id, t.debut_reel,
       round((ST_Area(g.geom) / 1e6)::numeric, 2) AS km2
FROM   scission_trace t
JOIN   atom a      ON a.atom_id = t.atom_id
JOIN   atom_geom g ON g.atom_id = t.atom_id
WHERE  t.niveau = 'canton'
  AND  daterange(t.valid_from, t.valid_to, '[)') @> '1870-06-01'::date
ORDER  BY ST_Area(g.geom) DESC LIMIT 20;

-- ---------------------------------------------------------------------------
-- 5. Recette et réversibilité
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recette ==='
\echo '--- chevauchements introduits (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '--- effectifs après correctif ---'
\echo '    n_unites et n_departements doivent être inchangés : on n''ajoute'
\echo '    aucune unité. n_atomes augmente, c''est tout l''objet du script.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1885-06-01'), ('1914-06-01'), ('1940-06-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'canton'
ORDER  BY 1;

\echo ''
\echo 'Pour tout défaire :'
\echo '  DELETE FROM histgis.membership m USING histgis.scission_trace t'
\echo '   WHERE m.membership_id = t.membership_id;'
\echo '  TRUNCATE histgis.scission_trace;'
\echo ''
\echo 'Pour mesurer le gain contre Gay : cd sql && ./controle_gay.sh'
-- fin du § 11
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 15 — ancien 15_creation_arriere.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e15
-- ============================================================================
-- histgis — socle.sql § 15 : les communes nées après la série
--
-- Le problème, ce qu'il reste du § 6.2
-- ------------------------------------
-- `socle.sql § 11` a comblé les trous de couverture dus aux communes nées
-- ENTRE 1870 et 1940 : TRF-GIS les suit, leur atome existe, il suffisait de
-- prolonger son rattachement vers l'arrière. Restent 811 km² en 1870 et 610 en
-- 1940 — des communes de la trame 2011 nées APRÈS la série. TRF-GIS ne les a
-- jamais vues, elles n'ont aucun atome, et rien à prolonger.
--
-- Ce qu'on sait d'elles
-- ---------------------
-- Le fichier des mouvements de communes de l'INSEE remonte à 1943 et documente
-- leur création : modalités 20 (création) et 21 (rétablissement), où `com_av`
-- nomme la commune dont le territoire a été détaché — la mère. C'est ce que
-- `10_couverture.sql` § 2 exploite déjà pour les compter.
--
-- Le pari, et il est le même qu'en 11
-- -----------------------------------
-- *Le territoire d'une commune née après 1940 appartenait au canton de sa mère.*
-- Ce n'est pas une extrapolation sur l'inconnu : la mère existe dans la base,
-- son rattachement est documenté année par année, et on ne fait que l'étendre
-- à un territoire qui était le sien. Le Grau-du-Roi de 1879 relevait du canton
-- d'Aigues-Mortes ; une commune détachée d'Arles en 1950 relevait, en 1870, du
-- canton d'Arles.
--
-- Le choix de conception
-- ----------------------
-- Deux voies étaient possibles. Élargir la géométrie de l'atome mère en y
-- unionnant le polygone de la fille — simple, mais cela mêle géométrie et
-- attribution, et défait le découplage qui fait tenir tout le reste. Ou créer
-- un ATOME-FRACTION portant le polygone de la fille, et lui recopier
-- l'appartenance de la mère. C'est la seconde, retenue ici : la géométrie reste
-- à sa place, l'ajout est isolable, et il se retire d'un DELETE.
--
-- L'atome créé n'est pas une commune historique et ne prétend pas l'être :
-- `cassini` reçoit une valeur synthétique préfixée 'N', `fraction = true`, et
-- `atom_geom.source = 'creation_arriere'`. Rien ne doit pouvoir le confondre
-- avec un atome issu de TRF-GIS.
--
-- Les garde-fous
-- --------------
--   1. La mère est identifiée d'abord par la GÉOMÉTRIE — `ST_Equals` sur le
--      polygone de `com_av` —, avec repli sur `insee_geofla`. C'est la leçon
--      de `14`, mais amendée : l'empreinte binaire `md5(ST_AsEWKB(geom))`
--      constate qu'un polygone est PARTAGÉ, elle ne teste pas que deux
--      polygones sont LE MÊME. `ST_UnaryUnion`, qui construit `atom_geom`,
--      peut renormaliser une représentation sans changer la géométrie.
--   2. Si plusieurs atomes portent ce polygone et qu'ils NE SONT PAS dans le
--      même canton une année donnée, cette année n'est pas comblée. On ne
--      choisit pas au hasard entre deux mères : on déclare inconnu.
--   3. Rien n'est posé pour une année postérieure à la création. Le territoire
--      cesse d'appartenir à la mère le jour où la fille naît.
--   4. Les années où la mère n'a elle-même aucun rattachement restent vides.
--      Le trou d'Alsace-Moselle 1871-1919 est ainsi préservé sans traitement
--      particulier — et c'est pour cela qu'aucun équivalent du garde-fou 4 de
--      `11` n'est nécessaire ici : on ne franchit aucune interruption, on
--      recopie une chronologie existante.
--   5. Une fille dont le territoire est DÉJÀ COUVERT est écartée — test par
--      point intérieur contenu dans un polygone d'atome, celui de
--      `10_couverture.sql`. L'égalité de polygone ne suffit pas : un
--      arrondissement de Marseille n'égale pas l'union qui le porte, et serait
--      compté deux fois.
--   6. Les codes INSEE sont RÉSOLUS à travers les recodages avant d'être
--      comparés. Voir ci-dessous : sans cela, deux filles sont perdues.
--
-- Le raccord manqué : Chisa et Butry-sur-Oise — 17 août 2026
-- ----------------------------------------------------------
-- Trouvé par Adrien, qui a remarqué **Chisa absente de la Corse 1870-1940**.
--
-- Le test de « commune sans atome » est géométrique et le voyait bien. C'est le
-- raccord au mouvement INSEE qui échouait : il comparait `i.com_ap` au code
-- GEOFLA **moderne**, or la source nomme le code du jour de l'acte.
--
--   Chisa            créée le 1947-04-12 de Ventiseri  20366, GEOFLA 2B366
--   Butry-sur-Oise   créée le 1948-08-01 d'Auvers      78692, GEOFLA 95120
--
-- La Corse a été recodée en 1976 (20 -> 2A/2B), la Seine-et-Oise démembrée en
-- 1968 (78 -> 78/91/95). Les deux bouts bougent : la mère aussi change de code,
-- 20342 -> 2B342 et 78039 -> 95039. Le `JOIN LATERAL ... ON true` étant une
-- jointure INTERNE, les deux filles disparaissaient **en silence**.
--
-- Elles étaient donc rangées parmi les « territoires neufs » avec Tende et La
-- Brigue. C'était faux : Tende et La Brigue sont italiennes jusqu'en 1947 et
-- n'ont légitimement aucun rattachement français ; Chisa et Butry ont toujours
-- été françaises, leur territoire appartenait à leur mère, et leur absence
-- était un trou de couverture.
--
-- L'ampleur, mesurée avant d'écrire : croisement des **904 recodages `mod 41`**
-- avec toutes les créations `mod 20/21` — **4 lignes, 2 communes**. Le défaut
-- ne va pas au-delà de ces deux-là.
--
-- La résolution est TRANSITIVE, et ce n'est pas un luxe : quatre codes sont
-- recodés deux fois de suite (78143 -> 91143, 78620 -> 91620, via un état
-- intermédiaire). Un seul saut suffirait pour Chisa et Butry mais serait faux
-- en général, et c'est le genre de raccourci qui revient. `WITH RECURSIVE`,
-- avec garde contre les cycles.
--
-- Règle, déjà écrite dans `METHODE.md` : **un code INSEE n'est pas une identité
-- stable.** Comparer deux codes de millésimes différents ne compare rien. La
-- géométrie ne souffre pas de ce défaut — c'est pourquoi le garde-fou 1 passe
-- par elle — mais le fichier des mouvements n'a que des codes.
--
-- Pourquoi PAS `commune_successeur`, qui existe déjà
-- --------------------------------------------------
-- `socle.sql § 06` construit une résolution récursive qui inclut `mod 41`, et
-- la règle du dépôt est de préférer un pont déjà vérifié à une reconstruction.
-- Elle ne convient pourtant pas ici, et l'écart est de nature, pas de degré.
--
-- `commune_successeur` mêle les recodages (41) aux FUSIONS (31, 32, 33, 34) :
-- elle répond « par quelle commune de 2011 ce code est-il représenté ». Pour une
-- fusion, la réponse est l'absorbante — **un autre territoire**, souvent dans un
-- autre canton. Résoudre la mère par cette voie reviendrait à recopier
-- l'appartenance d'une commune qui n'a jamais porté le territoire de la fille.
--
-- Seul `mod 41` garantit ce dont ce fichier a besoin : **le code change, le
-- territoire non**. La résolution est donc reconstruite, restreinte à cette
-- seule modalité. Ce n'est pas une duplication : c'est une question différente.
--
-- Contrôle gratuit : sur Chisa et Butry, les deux tables doivent s'accorder,
-- puisque leur chaîne ne contient que des recodages. Si elles divergent, c'est
-- qu'une fusion s'est glissée dans le chemin, et c'est `creation_recodage` qui
-- fait foi ici.
--
-- Nécessaire mais PAS suffisant : `42` finit le travail
-- -----------------------------------------------------
-- La résolution des codes est juste, et elle ne suffit pas. Mesuré au rejeu :
-- Chisa et Butry **n'arrivent jamais jusqu'au raccord**, parce que la section 1
-- les a déjà écartées.
--
-- Leur polygone est en effet porté depuis `communes.sql § 21` par les
-- atomes `M2B366` et `M95120`, rattachés de 1986 à 2013. Le test « commune sans
-- atome » les voit couvertes et passe. Et l'ironie est complète : **ces atomes
-- modernes existent précisément parce que ce fichier avait échoué sur elles.**
-- Les 57 autres filles avaient déjà leur atome `N` quand `21` est passé, donc
-- `21` les a ignorées ; Chisa et Butry n'en avaient pas, `21` a comblé. Les deux
-- fichiers se sont partagé le territoire sans se voir, et personne n'a rattaché
-- le passé.
--
-- Le test de ce fichier demande *« ce territoire est-il porté par un atome ? »*
-- quand la question est *« ce territoire est-il RATTACHÉ à la date voulue ? »*.
-- C'est la confusion de la limite n° 7 de `METHODE.md` : un atome sans
-- rattachement couvre géométriquement et ne couvre rien dans le temps.
--
-- Corriger le test ici obligerait à poser des rattachements sur des atomes que
-- ce fichier n'a pas créés — ce ne serait plus le même fichier, et cela
-- romprait le contrat « je crée mes atomes, je les retire ». Le cas est donc
-- traité par `communes.sql § 42`, additif et tracé, sur le modèle de
-- `40` et `41`.
--
-- La résolution des codes reste ici : elle est juste, et sans elle `42` n'aurait
-- pas de quoi identifier la mère.
--
-- Les deux niveaux sont traités : canton et circonscription. Combler l'un sans
-- l'autre laisserait la couverture des circonscriptions en l'état.
--
-- Réversible : `creation_trace` liste les atomes posés, et la suppression
-- cascade sur `atom_geom` et `membership`.
--
-- Prérequis : base chargée (load.sh, 05 → 06 → 07 → 11), `insee_mvt` peuplée
-- par `06`, et `ctrl_non_couvert` par `controle_gay.sh` (pour la recette
-- seulement — le script sait s'en passer).
-- Rejouable : il retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.insee_mvt') IS NULL THEN
        RAISE EXCEPTION 'insee_mvt absente : lancer socle.sql § 06 avant.';
    END IF;
    IF to_regclass('histgis.geofla_commune') IS NULL THEN
        RAISE EXCEPTION 'geofla_commune absente : charger GEOFLA avant.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Les sources d'`atom_geom` sont déclarées dans une TABLE, pas dans un CHECK
--
-- Le défaut, trouvé le 17 août 2026 en rejouant ce fichier
-- --------------------------------------------------------
-- Quatre fichiers redéfinissaient la même contrainte `atom_geom_source_check`,
-- chacun avec la liste des sources connues LE JOUR OÙ IL A ÉTÉ ÉCRIT :
--
--   07_reliquat          + hac, hac_partage
--   15 (ici)             + creation_arriere
--   21_atomes_modernes   + arrondissement
--   24_canton_moderne    + fraction_cog
--
-- Chacun ÉCRASE la liste au lieu d'y ajouter. Joués dans l'ordre, ils
-- s'empilent correctement. Mais rejouer un seul fichier — ce que celui-ci est
-- précisément conçu pour permettre — réimpose une liste périmée, et la base la
-- refuse :
--
--   ERROR: check constraint "atom_geom_source_check" is violated by some row
--
-- Ajouter les deux valeurs manquantes ici aurait réparé le symptôme et laissé
-- la même bombe amorcée dans `07`. C'est la règle écrite le même jour : réparer
-- la règle, pas le cas.
--
-- Le remplacement
-- ---------------
-- Une table de référence et une clé étrangère. Chaque fichier DÉCLARE la source
-- qu'il pose, sans rien savoir des autres ; l'ordre cesse d'avoir de
-- l'importance, et rejouer n'importe quel fichier est sans danger.
--
-- L'amorçage légitime tout ce qui est déjà en base, de sorte que la conversion
-- ne casse aucun état existant, quel que soit l'ordre où elle atteint les
-- quatre fichiers.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS atom_geom_source (
    source   text PRIMARY KEY,
    pose_par text NOT NULL,
    note     text
);

-- Amorçage : toute valeur déjà présente en base est légitimée.
INSERT INTO atom_geom_source (source, pose_par, note)
SELECT DISTINCT ag.source, 'préexistant',
       'trouvée en base lors de la conversion du CHECK en table'
FROM   atom_geom ag
WHERE  ag.source IS NOT NULL
ON     CONFLICT (source) DO NOTHING;

-- Ce que CE fichier pose.
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('creation_arriere', '15_creation_arriere.sql',
     'atome-fraction d''une commune née après la fin de la série')
ON CONFLICT (source) DO NOTHING;

ALTER TABLE atom_geom DROP CONSTRAINT IF EXISTS atom_geom_source_check;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint
                    WHERE conname = 'atom_geom_source_fk') THEN
        ALTER TABLE atom_geom
            ADD CONSTRAINT atom_geom_source_fk
            FOREIGN KEY (source) REFERENCES atom_geom_source (source);
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
--
-- La suppression des atomes cascade sur atom_geom et membership : ces atomes
-- n'appartiennent qu'à ce script, rien d'autre ne les référence.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS creation_trace (
    atom_id     text PRIMARY KEY,
    insee_fille char(5) NOT NULL,
    nom_fille   text,
    insee_mere  char(5) NOT NULL,
    meres       text NOT NULL,      -- atom_id des mères, séparés par ';'
    n_meres     smallint NOT NULL,
    date_eff    date NOT NULL,
    modalite    text NOT NULL,
    km2         numeric,
    pose_le     timestamptz NOT NULL DEFAULT now()
);

-- Le retrait doit emporter les atomes-FRACTIONS taillés dans ces atomes par
-- `cantons.sql § 24` — `N38567#3809`, `N38567#3844`… Sans cela le
-- nettoyage est incomplet, et le fichier n'est rejouable qu'UNE fois :
--
-- Constaté sur Chamrousse le 17 août 2026. Au deuxième passage, l'atome
-- `N38567` disparaissait, ses deux fractions survivaient, et le test « commune
-- sans atome » de la section 1 voyait Chamrousse couverte — par les débris du
-- passage précédent. La commune sortait donc de la liste des filles et perdait
-- sa couverture de 1870-1940 : 58 filles au premier passage, 57 au second.
--
-- Conséquence à connaître : ce retrait défait aussi la part de `24` qui portait
-- sur ces atomes. **Rejouer `cantons.sql § 24` après ce fichier** pour la
-- rétablir.
--
-- Le retrait ne peut PAS s'appuyer sur la trace, et c'est la deuxième leçon du
-- même jour. Un premier jet engendrait le motif `t.atom_id || '#%'` depuis
-- `creation_trace` : inopérant, puisque la trace ne contenait justement plus
-- Chamrousse — le passage fautif l'avait déjà perdue. **Un nettoyage qui
-- dépend de la trace ne peut pas rattraper ce que la trace a perdu.**
--
-- Le retrait porte donc sur l'ESPACE DE NOMS, qui est un fait de construction
-- et non un état : le préfixe `N` n'appartient qu'à ce fichier — section 4a,
-- `'N' || f.insee_fille` — et les fractions que `24` en tire héritent du
-- préfixe, `N38567#3809`. Aucun autre atome ne commence par `N` : les atomes
-- Cassini sont numériques, les autres portent `S`, `A` ou `M`.
DELETE FROM atom a
 WHERE a.atom_id LIKE 'N%'
    OR EXISTS (SELECT 1 FROM creation_trace t WHERE t.atom_id = a.atom_id);
TRUNCATE creation_trace;

-- ---------------------------------------------------------------------------
-- 0 bis. La résolution des codes INSEE à travers les recodages
--
-- `mod 41` est le changement de code sans changement de territoire : Corse
-- 20 -> 2A/2B en 1976, Seine et Seine-et-Oise démembrées en 1968. Un code cité
-- par un mouvement de 1947 n'est pas celui que porte GEOFLA 2011.
--
-- On construit ici la table `ancien -> moderne`, en suivant la chaîne jusqu'au
-- bout : `DISTINCT ON` garde le saut le plus profond, donc le code final.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS creation_recodage;
CREATE TABLE creation_recodage AS
WITH RECURSIVE saut AS (
    SELECT i.com_av                    AS ancien,
           i.com_ap                    AS moderne,
           1                           AS profondeur,
           ARRAY[i.com_av, i.com_ap]   AS chemin
    FROM   insee_mvt i
    WHERE  i.mod = '41'
      AND  i.com_av IS DISTINCT FROM i.com_ap
      AND  i.com_av IS NOT NULL AND i.com_ap IS NOT NULL
    UNION ALL
    SELECT s.ancien, i.com_ap, s.profondeur + 1, s.chemin || i.com_ap
    FROM   saut s
    JOIN   insee_mvt i ON i.mod = '41'
                      AND i.com_av = s.moderne
                      AND i.com_av IS DISTINCT FROM i.com_ap
    -- garde contre les cycles : on ne repasse pas par un code déjà visité
    WHERE  NOT (i.com_ap = ANY (s.chemin))
      AND  s.profondeur < 10
)
SELECT DISTINCT ON (ancien) ancien, moderne, profondeur
FROM   saut
ORDER  BY ancien, profondeur DESC;

CREATE INDEX creation_recodage_idx ON creation_recodage (ancien);

\echo ''
\echo '=== 0 bis. Recodages de codes INSEE (mod 41), chaînes résolues ==='
SELECT profondeur, count(*) AS codes
FROM   creation_recodage GROUP BY profondeur ORDER BY profondeur;
-- Mesuré le 17 août 2026 : 904 codes, dont 4 à profondeur 2 (Seine-et-Oise).

\echo ''
\echo '--- désaccords avec commune_successeur (une fusion dans le chemin) ---'
\echo '    Doit être vide sur les codes qui nous intéressent. Ailleurs, un'
\echo '    désaccord est normal : commune_successeur suit aussi les fusions.'
SELECT r.ancien, r.moderne AS par_recodage, cs.insee_2011 AS par_successeur
FROM   creation_recodage r
JOIN   commune_successeur cs ON cs.insee_ancien = r.ancien
WHERE  cs.insee_2011 IS DISTINCT FROM r.moderne
  AND  r.ancien IN ('20366', '20342', '78692', '78039');

-- ---------------------------------------------------------------------------
-- 1. Les filles : communes de la trame que nul atome ne porte
--
-- Le test est géométrique et non par code : une commune est « sans atome » si
-- aucun atom_geom ne porte exactement son polygone. Cela inclut d'emblée les
-- cas où le code a changé sans que la géométrie bouge.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS creation_fille;
CREATE TABLE creation_fille AS
WITH sans_atome AS (
    SELECT g.insee_com, g.nom_comm, g.code_dept AS dep, g.geom,
           round((ST_Area(g.geom) / 1e6)::numeric, 2) AS km2
    FROM   geofla_commune g
    -- Test de COUVERTURE, pas d'identité : un point intérieur de la commune
    -- tombe-t-il dans un polygone d'atome ? C'est celui de 10_couverture.sql,
    -- et c'est le seul correct.
    --
    -- La première version comparait des empreintes de polygones entiers. Elle
    -- déclarait « sans atome » les 16 arrondissements de Marseille et 2 de
    -- Lyon, dont le territoire est pourtant porté par un atome
    -- `union_prefixe` — dont le polygone est leur UNION, qu'aucun composant
    -- n'égale. Ils n'ont pas été comblés parce que leur mère 13055 n'existe
    -- pas dans GEOFLA : par chance, pas par conception. Avec une mère
    -- trouvable, Marseille aurait été compté deux fois.
    WHERE  NOT EXISTS (
               SELECT 1 FROM atom_geom ag
               WHERE  ag.geom && g.geom
                 AND  ST_Contains(ag.geom, ST_PointOnSurface(g.geom))
           )
)
SELECT s.insee_com AS insee_fille, s.nom_comm AS nom_fille, s.dep, s.km2, s.geom,
       m.mod       AS modalite,
       m.date_eff,
       m.com_av    AS insee_mere,        -- résolu au millésime de GEOFLA
       m.com_av_source AS insee_mere_source,  -- tel que l'acte le nomme
       m.libelle_av AS nom_mere
FROM   sans_atome s
JOIN   LATERAL (
           -- Garde-fou 6 : les deux bouts sont résolus à travers les recodages
           -- avant comparaison. `rp` porte le code de la FILLE au millésime
           -- moderne, `rv` celui de la MÈRE — que la suite cherche dans GEOFLA
           -- et dans `atom.insee_geofla`, tous deux au millésime 2011.
           SELECT i.mod, i.date_eff,
                  coalesce(rv.moderne, i.com_av) AS com_av,
                  i.com_av                       AS com_av_source,
                  i.libelle_av
           FROM   insee_mvt i
           LEFT   JOIN creation_recodage rp ON rp.ancien = i.com_ap
           LEFT   JOIN creation_recodage rv ON rv.ancien = i.com_av
           WHERE  coalesce(rp.moderne, i.com_ap) = s.insee_com
             AND  i.mod IN ('20', '21')
             AND  i.com_av IS DISTINCT FROM i.com_ap
             AND  i.com_av IS NOT NULL
           -- la création la plus ANCIENNE : c'est celle qui détache le
           -- territoire de la mère historique
           ORDER  BY i.date_eff
           LIMIT  1
       ) m ON true;

CREATE INDEX creation_fille_idx ON creation_fille (insee_fille);

\echo ''
\echo '============================================================'
\echo ' COMMUNES NÉES APRÈS LA SÉRIE — rattachement au canton de la mère'
\echo '============================================================'

\echo ''
\echo '=== 1. Les filles documentées par l''INSEE ==='
SELECT count(*)                                   AS filles,
       round(sum(km2), 0)                         AS km2,
       min(date_eff)                              AS plus_ancienne,
       max(date_eff)                              AS plus_recente,
       count(*) FILTER (WHERE modalite = '20')    AS creations,
       count(*) FILTER (WHERE modalite = '21')    AS retablissements
FROM   creation_fille;

\echo ''
\echo '--- les 20 plus grandes ---'
SELECT insee_fille, nom_fille, dep, km2, modalite, date_eff, nom_mere
FROM   creation_fille ORDER BY km2 DESC LIMIT 20;

\echo ''
\echo '--- filles retrouvées GRÂCE à la résolution des codes (garde-fou 6) ---'
\echo '    Attendu : Chisa 2B366 et Butry-sur-Oise 95120, et elles seules.'
SELECT f.insee_fille, f.nom_fille, f.dep, f.km2, f.date_eff,
       f.insee_mere_source AS mere_dans_l_acte,
       f.insee_mere        AS mere_dans_geofla,
       f.nom_mere
FROM   creation_fille f
WHERE  f.insee_mere IS DISTINCT FROM f.insee_mere_source
    OR EXISTS (SELECT 1 FROM creation_recodage r WHERE r.moderne = f.insee_fille)
ORDER  BY f.km2 DESC;

\echo ''
\echo '--- créées AVANT la fin de la série (à examiner, pas à combler) ---'
\echo '    Une commune née pendant la série devrait avoir un atome TRF-GIS.'
\echo '    Si elle n''en a pas, c''est un autre défaut que celui-ci.'
SELECT insee_fille, nom_fille, dep, km2, date_eff
FROM   creation_fille
WHERE  date_eff < (SELECT max(valid_to) FROM membership)
ORDER  BY km2 DESC;

-- ---------------------------------------------------------------------------
-- 2. Les mères, identifiées par la géométrie
--
-- Garde-fou 1 : on ne suit pas le code `com_av` jusqu'à un atome, on cherche
-- les atomes dont le POLYGONE est celui de `com_av`. Un atome `successeur`
-- porte le polygone de la commune qui l'a absorbé : si c'est celle-là qui a
-- essaimé, il est bien candidat, et le code ne l'aurait pas dit.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS creation_mere;
CREATE TABLE creation_mere AS
WITH mere_geom AS (
    SELECT f.insee_fille, ST_Multi(g.geom) AS geom
    FROM   creation_fille f
    JOIN   geofla_commune g ON g.insee_com = f.insee_mere
),
cand AS (
    -- voie 1 : égalité GÉOMÉTRIQUE. `ST_Equals` et non l'égalité d'empreinte
    -- binaire : `atom_geom.geom` est construit par ST_UnaryUnion, qui peut
    -- renormaliser une représentation sans changer la géométrie. La première
    -- version, qui comparait des md5, perdait ainsi Val-de-Reuil et
    -- Marcheprime — dont les mères Incarville et Biganos sont pourtant des
    -- communes ordinaires. Le `&&` amène l'index gist.
    SELECT m.insee_fille, ag.atom_id, 'geometrie'::text AS voie
    FROM   mere_geom m
    JOIN   atom_geom ag ON ag.geom && m.geom AND ST_Equals(ag.geom, m.geom)
    UNION ALL
    -- voie 2 : repli par le code. Un atome dont `insee_geofla` est le code de
    -- la mère est candidat même si sa géométrie diffère — cas d'une mère
    -- disparue avant 2011, dont l'atome porte le polygone de l'absorbante.
    -- Sans effet sur la géométrie posée : on ne recopie que l'appartenance.
    SELECT f.insee_fille, a.atom_id, 'code'
    FROM   creation_fille f
    JOIN   atom a ON a.insee_geofla = f.insee_mere
)
SELECT c.insee_fille,
       c.atom_id AS mere_atom_id,
       a.cassini,
       string_agg(DISTINCT c.voie, '+' ORDER BY c.voie) AS voie
FROM   cand c
JOIN   atom a       ON a.atom_id = c.atom_id
JOIN   atom_geom ag ON ag.atom_id = c.atom_id   -- une mère sans polygone ne dit rien
GROUP  BY c.insee_fille, c.atom_id, a.cassini;

CREATE INDEX creation_mere_idx ON creation_mere (insee_fille);

\echo ''
\echo '=== 2. Mères retrouvées ==='
-- `count(*)` dans un LATERAL renvoie TOUJOURS une ligne : n vaut 0, jamais
-- NULL. Le premier jet testait `n IS NULL` et rangeait donc les filles sans
-- mère — Tende et La Brigue — dans la branche « plusieurs ». Sans conséquence
-- sur ce qui est posé, mais un rapport qui ment est un rapport à corriger.
SELECT CASE WHEN coalesce(n, 0) = 0 THEN '0 - aucune mere dans la base'
            WHEN n = 1              THEN '1 - mere unique'
            ELSE                         'n - plusieurs atomes sur le polygone mere'
       END                          AS situation,
       count(*)                     AS filles,
       round(sum(f.km2), 0)         AS km2
FROM   creation_fille f
LEFT   JOIN LATERAL (
           SELECT count(*) AS n FROM creation_mere m
           WHERE  m.insee_fille = f.insee_fille
       ) x ON true
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '--- par quelle voie la mère a-t-elle été retrouvée ? ---'
\echo '    `geometrie` = ST_Equals sur le polygone. `code` = repli sur'
\echo '    insee_geofla. La voie `code` seule signale une mère dont le polygone'
\echo '    diffère : mère disparue avant 2011, dont l''atome porte celui de'
\echo '    l''absorbante. Sans effet — on ne recopie que l''appartenance.'
SELECT voie, count(*) AS meres, count(DISTINCT insee_fille) AS filles
FROM   creation_mere GROUP BY voie ORDER BY 2 DESC;

\echo ''
\echo '--- filles sans mère identifiable (non comblées, déclarées inconnues) ---'
SELECT f.insee_fille, f.nom_fille, f.dep, f.km2, f.insee_mere, f.nom_mere
FROM   creation_fille f
WHERE  NOT EXISTS (SELECT 1 FROM creation_mere m WHERE m.insee_fille = f.insee_fille)
ORDER  BY f.km2 DESC;

-- ---------------------------------------------------------------------------
-- 3. Année par année : où la mère était-elle rattachée ?
--
-- Garde-fou 2 : une année n'est retenue que si TOUTES les mères candidates
-- s'accordent sur la même unité. Garde-fou 3 : l'année entière doit précéder
-- la création. Garde-fou 4 : une année où aucune mère n'a de rattachement ne
-- produit pas de ligne, donc reste un trou.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS creation_annee;
CREATE TABLE creation_annee AS
WITH bornes AS (
    SELECT min(valid_from) AS d0, max(valid_to) AS d1 FROM membership
),
annees AS (
    SELECT generate_series(extract(year FROM d0)::int,
                           extract(year FROM d1)::int - 1) AS y
    FROM   bornes
),
niveaux AS (SELECT unnest(ARRAY['canton', 'circo']) AS niveau),
accord AS (
    SELECT f.insee_fille, n.niveau, a.y,
           count(DISTINCT m.unit_id) AS n_unites,
           min(m.unit_id)            AS unit_id
    FROM   creation_fille f
    CROSS  JOIN annees a
    CROSS  JOIN niveaux n
    JOIN   creation_mere cm ON cm.insee_fille = f.insee_fille
    JOIN   membership m ON m.atom_id = cm.mere_atom_id
                       AND m.niveau  = n.niveau
                       AND m.periode @> make_date(a.y, 6, 1)
    -- l'année entière doit tenir avant la création ; le test porte sur la fin
    -- de l'année, comme en 11, pour ne pas déborder sur `date_eff`
    WHERE  make_date(a.y + 1, 1, 1) <= f.date_eff
    GROUP  BY f.insee_fille, n.niveau, a.y
)
SELECT insee_fille, niveau, y, unit_id
FROM   accord WHERE n_unites = 1;

\echo ''
\echo '=== 3. Années comblées, et années écartées faute d''accord ==='
WITH bornes AS (
    SELECT min(valid_from) AS d0, max(valid_to) AS d1 FROM membership
),
annees AS (
    SELECT generate_series(extract(year FROM d0)::int,
                           extract(year FROM d1)::int - 1) AS y
    FROM bornes
),
niveaux AS (SELECT unnest(ARRAY['canton', 'circo']) AS niveau),
tout AS (
    SELECT f.insee_fille, n.niveau, a.y, count(DISTINCT m.unit_id) AS n_unites
    FROM   creation_fille f
    CROSS  JOIN annees a CROSS JOIN niveaux n
    JOIN   creation_mere cm ON cm.insee_fille = f.insee_fille
    JOIN   membership m ON m.atom_id = cm.mere_atom_id
                       AND m.niveau  = n.niveau
                       AND m.periode @> make_date(a.y, 6, 1)
    WHERE  make_date(a.y + 1, 1, 1) <= f.date_eff
    GROUP  BY 1, 2, 3
)
SELECT niveau,
       count(*) FILTER (WHERE n_unites = 1) AS annees_retenues,
       count(*) FILTER (WHERE n_unites > 1) AS annees_ecartees_desaccord,
       count(DISTINCT insee_fille)          AS filles
FROM   tout GROUP BY niveau ORDER BY niveau;

-- ---------------------------------------------------------------------------
-- 4. Recollage en intervalles, puis pose
--
-- Même motif « gaps and islands » qu'en 11 : y - rang est constant sur une
-- suite d'années consécutives dans la même unité.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS creation_periode;
CREATE TABLE creation_periode AS
WITH iles AS (
    SELECT insee_fille, niveau, unit_id, y,
           y - row_number() OVER (PARTITION BY insee_fille, niveau, unit_id
                                  ORDER BY y) AS ilot
    FROM   creation_annee
)
SELECT insee_fille, niveau, unit_id,
       make_date(min(y), 1, 1)     AS valid_from,
       make_date(max(y) + 1, 1, 1) AS valid_to,
       count(*)                    AS n_annees
FROM   iles
GROUP  BY insee_fille, niveau, unit_id, ilot;

-- 4a. les atomes
INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
SELECT 'N' || f.insee_fille,       -- 'N' comme « née après la série »
       'N' || f.insee_fille,       -- cassini synthétique : ce n'est PAS une
                                   -- commune historique, et rien ne doit le
                                   -- laisser croire
       true,
       NULL,
       f.insee_fille
FROM   creation_fille f
WHERE  EXISTS (SELECT 1 FROM creation_periode p WHERE p.insee_fille = f.insee_fille);

-- 4b. les géométries
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT 'N' || f.insee_fille, ST_Multi(f.geom), 'creation_arriere', false
FROM   creation_fille f
WHERE  EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = 'N' || f.insee_fille);

-- 4c. les rattachements
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'N' || p.insee_fille, p.unit_id, p.niveau, p.valid_from, p.valid_to
FROM   creation_periode p
WHERE  EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = 'N' || p.insee_fille);

-- 4d. la trace
INSERT INTO creation_trace (atom_id, insee_fille, nom_fille, insee_mere,
                            meres, n_meres, date_eff, modalite, km2)
SELECT 'N' || f.insee_fille, f.insee_fille, f.nom_fille, f.insee_mere,
       (SELECT string_agg(m.mere_atom_id, ';' ORDER BY m.mere_atom_id)
          FROM creation_mere m WHERE m.insee_fille = f.insee_fille),
       (SELECT count(*) FROM creation_mere m WHERE m.insee_fille = f.insee_fille),
       f.date_eff, f.modalite, f.km2
FROM   creation_fille f
WHERE  EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = 'N' || f.insee_fille);

ANALYZE atom;
ANALYZE atom_geom;
ANALYZE membership;

\echo ''
\echo '=== 4. Ce qui a été posé ==='
SELECT count(*) AS atomes_crees, round(sum(km2), 0) AS km2_rendus,
       count(*) FILTER (WHERE n_meres > 1) AS dont_meres_multiples
FROM   creation_trace;

\echo ''
\echo '--- intervalles posés, par niveau ---'
SELECT niveau, count(*) AS lignes, count(DISTINCT insee_fille) AS filles,
       sum(n_annees) AS annees, min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   creation_periode GROUP BY niveau ORDER BY niveau;

\echo ''
\echo '--- les 20 plus grandes surfaces rendues ---'
SELECT t.atom_id, t.nom_fille, t.insee_mere, t.n_meres, t.date_eff, t.km2
FROM   creation_trace t ORDER BY t.km2 DESC LIMIT 20;

\echo ''
\echo '--- filles écartées faute d''accord entre mères (déclarées inconnues) ---'
SELECT f.insee_fille, f.nom_fille, f.dep, f.km2,
       (SELECT count(*) FROM creation_mere m WHERE m.insee_fille = f.insee_fille) AS n_meres
FROM   creation_fille f
WHERE  NOT EXISTS (SELECT 1 FROM creation_trace t WHERE t.insee_fille = f.insee_fille)
ORDER  BY f.km2 DESC;

-- ---------------------------------------------------------------------------
-- 5. Recette
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recette ==='
\echo '--- chevauchements de membership (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '--- territoire déjà couvert par un autre atome (doit valoir 0) ---'
\echo '    LA recette du script. La première version comparait des empreintes'
\echo '    et ne pouvait donc PAS attraper le cas qu''elle visait : le polygone'
\echo '    d''un arrondissement de Marseille n''égale pas celui de l''union qui'
\echo '    le contient, mais son territoire est bien déjà compté. Le test qui'
\echo '    vaut est l''inclusion, pas l''égalité.'
SELECT count(*) AS territoires_deja_couverts
FROM   atom_geom n
JOIN   atom_geom o ON o.atom_id <> n.atom_id
                  AND o.geom && n.geom
                  AND ST_Contains(o.geom, ST_PointOnSurface(n.geom))
WHERE  n.source = 'creation_arriere';

\echo ''
\echo '--- polygones strictement identiques (doit valoir 0) ---'
SELECT count(*) AS empreintes_partagees
FROM   (SELECT md5(ST_AsEWKB(geom)) AS cle FROM atom_geom
        WHERE  source = 'creation_arriere') n
JOIN   (SELECT md5(ST_AsEWKB(geom)) AS cle FROM atom_geom
        WHERE  source <> 'creation_arriere') o ON o.cle = n.cle;

\echo ''
\echo '--- Chisa et Butry-sur-Oise, les deux filles que le recodage cachait ---'
\echo '    Chisa doit relever du canton de Prunelli-di-Fiumorbo, celui de'
\echo '    Ventiseri sa mère ; Butry de celui d''Auvers-sur-Oise. Les deux'
\echo '    doivent porter une chronologie complète depuis 1870.'
-- `geofla_commune` et non `noms_geofla` : cette dernière est créée par
-- `communes.sql § 37`, qui passe BIEN APRÈS ce fichier dans la chaîne.
-- La recette interrogeait une table qui n'existe pas encore et faisait échouer
-- `rebuild.sh` à sa dernière étape — deux fois, le 20 août 2026. Une recette
-- ne doit dépendre que de ce qui existe à l'instant où le fichier s'exécute.
SELECT a.insee_geofla, g.nom_comm AS nom, m.niveau, u.nom AS unite,
       m.valid_from, m.valid_to
FROM   atom a
JOIN   membership m ON m.atom_id = a.atom_id
JOIN   unit u  ON u.unit_id = m.unit_id AND u.niveau = m.niveau
LEFT   JOIN geofla_commune g ON g.insee_com = a.insee_geofla
WHERE  a.atom_id IN ('N2B366', 'N95120')
ORDER  BY a.insee_geofla, m.niveau, m.valid_from;
-- Attendu : deux atomes, une chronologie de canton continue depuis 1870, et
-- l'alternance liste/uninominal pour la circonscription.
--
-- Si ces deux lignes manquent, c'est que `creation_recodage` n'a pas fait son
-- office : vérifier le rapport « filles retrouvées grâce à la résolution des
-- codes » en section 1.

\echo ''
\echo '--- effectifs après correctif ---'
\echo '    n_unites et n_departements doivent être INCHANGÉS : aucune unité'
\echo '    n''est créée. n_atomes augmente, c''est tout l''objet du script.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1885-06-01'), ('1914-06-01'), ('1940-06-01')) AS t(d),
       LATERAL count_units(d::date) c
ORDER  BY 1, c.niveau;

\echo ''
\echo '--- géométries ---'
SELECT * FROM check_geom();

\echo ''
\echo 'Pour tout défaire (la suppression cascade sur atom_geom et membership) :'
\echo '  DELETE FROM histgis.atom a USING histgis.creation_trace t'
\echo '   WHERE a.atom_id = t.atom_id;'
\echo '  TRUNCATE histgis.creation_trace;'
\echo ''
\echo 'La mesure qui fait foi reste extérieure : cd sql && ./controle_gay.sh'
\echo 'Attendu : territoire non couvert en forte baisse (811 km² en 1870,'
\echo '610 en 1940), IoU stable ou en hausse, nombre de cantons inchangé.'
-- fin du § 15
\endif
