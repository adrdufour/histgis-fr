-- ============================================================================
-- histgis — cantons.sql : les cantons 1999-2012, le registre des actes, les compositions de 1973-1982 et les correctifs cantonaux datés
--
-- 22 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=24 -f sql/cantons.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 24   les cantons de 1999 à 2012
--          (ancien 24_canton_moderne.sql)
--   § 25   Marseille et Lyon, 1999-2012
--          (ancien 25_pseudo_canton.sql)
--   § 38   decret n° 82-77 du 25 janvier 1982, cantons de Bourg
--          (ancien 38_decret_1982_ain.sql)
--   § 72   les actes cantonaux entrent en base
--          (ancien 72_registre_actes.sql)
--   § 75   les deux grosses salves entrent
--          (ancien 75_composition_1973_1982.sql)
--   § 76   la longue traîne des actes
--          (ancien 76_composition_salves_restantes.sql)
--   § 77   les changements de canton datés au jour
--          (ancien 77_transferts_dates.sql)
--   § 134  trois trous signalés par Adrien le
--          (ancien 134_correctifs_04_07_1967.sql)
--   § 145  petits correctifs tirés de
--          (ancien 145_correctifs_reste_a_faire.sql)
--   § 148  les six cantons du Nord créés par le
--          (ancien 148_nord_1982_1994.sql)
--   § 150  Décines-Charpieu, Genas et Jons au canton
--          (ancien 150_meyzieu_1968.sql)
--   § 177  six communes de Mézidon-Canon sans
--          (ancien 177_mezidon_1973_1998.sql)
--   § 184  les six communes de l'Aveyron
--          (ancien 184_aveyron_1973_articles_3_4.sql)
--   § 185  Coudoux (13118), resté dans le
--          (ancien 185_coudoux_berre_1973_1992.sql)
--   § 187  Romegoux (17302) dans
--          (ancien 187_romegoux_dompierre_perigny.sql)
--   § 197  l'étang de Berre n'est le sol d'aucune
--          (ancien 197_etang_de_berre.sql)
--   § 210  Saint-Lucien (76601, atome 33057)
--          (ancien 210_saint_lucien_1955_1973.sql)
--   § 211  trous de canton 1941-1968 comblés
--          (ancien 211_notes_1954_transferts.sql)
--   § 213  Bué, Essey-les-Ponts, Sébrazac : communes
--          muettes que le même canton borne des deux côtés
--   § 214  trous de canton 1941-1998 que les décrets du
--          disque ferment (95 rattachements, 75 communes)
--   § 216  trous de canton 1941-1998 : recensements de 1954
--          et 1968 relus à l'image, tables du JO, décrets
--          des villes (231 + 55 corr. + 30 coupées, 7 fractions)
--   § 218  la Corse de 1973 à 1976 sous le code 20 : les
--          douze cantons de 1973, Bonifacio, Chisa
--   § 226  Le Quesnoy-Ouest, Jeumont, Marpent, Blonville, Yves, Camon,
--          cinq dates de 1948-1953, Laval et Mayenne avant 1870
--   § 227  la Seine et Paris, 1815-1870 (arrêté du 24 fructidor an IX)
--   § 228  la Moselle française, 1815-1870 : cantons et circonscriptions
--   § 229  derniers trous de canton d'avant 1870 (Villeurbanne, Montbéliard…)
--   § 230  Mulhouse 1941-1958 et Calais 1941-1968
--   § 232  communes rattachées en double de leurs fractions (231 : villes.sql)
--   § 234  communes blanches sur la carte des cantons, 1968-1992 (233 : avant_1945.sql)
--   § 235  Saint-Hubert (Moselle), 1815-1870
--   § 236  noms de canton donnés par un décret avant 1999
--   § 238  communes réunies à une voisine d'un autre canton (237 : villes.sql)
--   § 241  la Vendée avant la loi du 21 juillet 1824
--   § 244  cinq fractions fantômes du recensement de 1968
--   § 245  cantons d'Échirolles et de Saint-Martin-d'Hères, 1973-1985
--   § 256  canton d'une période faux : jalons de 1968, homonymes, rectificatif de 1976
--   § 262  Lisieux-III né en 1992 et non en 1985 ; Le Muy et Saint-Raphaël dès 1973 ; Allauch
--   § 263  Mareuil-le-Port (51) à Châtillon jusqu'en 1824
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'cantons.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (24, 25, 38, 72, 75, 76, 77, 134, 145, 148, 150, 177, 184, 185, 187, 197, 210, 211, 213, 214, 216, 218, 226, 227, 228, 229, 230, 232, 234, 235, 236, 238, 241, 244, 245, 256, 262).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '24' AS _e24,
       :'etape' = '25' AS _e25,
       :'etape' = '38' AS _e38,
       :'etape' = '72' AS _e72,
       :'etape' = '75' AS _e75,
       :'etape' = '76' AS _e76,
       :'etape' = '77' AS _e77,
       :'etape' = '134' AS _e134,
       :'etape' = '145' AS _e145,
       :'etape' = '148' AS _e148,
       :'etape' = '150' AS _e150,
       :'etape' = '177' AS _e177,
       :'etape' = '184' AS _e184,
       :'etape' = '185' AS _e185,
       :'etape' = '187' AS _e187,
       :'etape' = '197' AS _e197,
       :'etape' = '210' AS _e210,
       :'etape' = '211' AS _e211,
       :'etape' = '213' AS _e213,
       :'etape' = '214' AS _e214,
       :'etape' = '216' AS _e216,
       :'etape' = '218' AS _e218,
       :'etape' = '226' AS _e226,
       :'etape' = '227' AS _e227,
       :'etape' = '228' AS _e228,
       :'etape' = '229' AS _e229,
       :'etape' = '230' AS _e230,
       :'etape' = '232' AS _e232,
       :'etape' = '234' AS _e234,
       :'etape' = '235' AS _e235,
       :'etape' = '236' AS _e236,
       :'etape' = '238' AS _e238,
       :'etape' = '241' AS _e241,
       :'etape' = '244' AS _e244,
       :'etape' = '245' AS _e245,
       :'etape' = '256' AS _e256,
       :'etape' = '262' AS _e262,
       :'etape' = '263' AS _e263,
       :'etape' IN ('24', '25', '38', '72', '75', '76', '77', '134', '145', '148', '150', '177', '184', '185', '187', '197', '210', '211', '213', '214', '216', '218', '226', '227', '228', '229', '230', '232', '234', '235', '236', '238', '241', '244', '245', '256', '262', '263') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans cantons.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 24 — ancien 24_canton_moderne.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e24
-- ============================================================================
-- histgis — cantons.sql § 24 : les cantons de 1999 à 2012
--
-- Premier fichier qui pose des `membership` pour la période moderne. À lancer
-- en une seule transaction :  psql -d histgis -1 -v etape=24 -f cantons.sql
--
-- Les décisions, prises sur pièces
-- -------------------------------
--
-- 1. UN SEUL ESPACE DE NOMS. Un canton garde le même `unit_id` de 1870 à 2012.
--    Ce n'est pas une commodité : `source_code/input/cantons/ct_codes.do` du
--    dépôt TRF-GIS s'intitule « ADJUST CANTONS CODES TO MATCH 1954 COG » et
--    aligne les codes de Gay sur le COG de 1954. La filiation 1954 → 1999 est
--    celle de l'Insee. La continuité de la NOMENCLATURE est donc documentée,
--    et 92,4 % des 2 943 codes partagés portent le même nom.
--
--    Ce qui est affirmé : l'identité du canton. Ce qui ne l'est PAS : sa
--    composition entre 1941 et 1998. `Moulins-Est` devenu `Moulins-Sud` garde
--    son code en ayant vraisemblablement changé de contours. Le `membership`
--    s'arrête donc en 1941 et reprend en 1999, avec RIEN entre les deux :
--    `snapshot(1970)` ne renverra pas un canton faux, il n'en renverra aucun.
--
-- 2. PARIS EST RÉSOLU PAR LA DONNÉE. Paris n'a pas de cantons au sens
--    électoral ; ses arrondissements en tiennent lieu dans les nomenclatures
--    de l'Insee. Et le fichier cantons le dit : `cheflieu` vaut 75101 pour le
--    canton 15, 75102 pour le 16, jusqu'à 75120 pour le 34. Chaque « canton »
--    parisien se rattache donc à l'atome de son arrondissement, sans fraction
--    ni supposition.
--
-- 3. MARSEILLE ET LYON SONT REPORTÉS. Leurs cantons ont `typct = 4` et
--    `cheflieu` renvoie la commune entière : 22 cantons pour 16
--    arrondissements, 13 pour 9. Les deux découpages se croisent, et seule une
--    couche cantonale géométrique (GEOFLA, absente du dépôt de reproduction)
--    peut trancher. Ils sont exclus ici et le resteront jusque-là — déclarés
--    inconnus plutôt que rattachés au jugé.
--
-- 4. LES FRACTIONS. Une commune multicantonale ne peut pas appartenir à deux
--    cantons au même instant : `membership_non_chevauchant` l'interdit. Il lui
--    faut donc un atome par canton, `<atome>#<canton>`, portant le polygone de
--    la commune et marqué `partagee`. C'est le mécanisme de TRF-GIS, et sa
--    limite : le territoire sera compté autant de fois qu'il y a de fractions.
--    Même phénomène que les 3 945 km² du § 6.1, même remède — ANR-COMMUNES.
--
-- La leçon de `21`, appliquée
-- ---------------------------
-- `21` a demandé quatre passages parce que des propriétés n'avaient pas été
-- mesurées avant d'écrire. Ici, la section 2 est un CONTRÔLE PRÉALABLE : trois
-- assertions qui lèvent une exception et annulent la transaction si elles
-- échouent. Rien n'est écrit tant qu'elles ne passent pas.
--
-- Prérequis : load_cog.sh (cog_rat), communes.sql § 21 (commune_moderne).
-- Rejouable : retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set fin_serie '2013-01-01'

DO $$
BEGIN
    IF to_regclass('histgis.cog_rat') IS NULL THEN
        RAISE EXCEPTION 'cog_rat absente : lancer load_cog.sh.';
    END IF;
    IF to_regclass('histgis.commune_moderne') IS NULL THEN
        RAISE EXCEPTION 'commune_moderne absente : lancer communes.sql § 21.';
    END IF;
END $$;

-- Déclaration additive de la source posée ici. Voir l'explication en tête de
-- `socle.sql § 15` : une liste exhaustive écrite dans chaque fichier
-- invalide les sources des autres au moindre rejeu.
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
    ('fraction_cog', '24_canton_moderne.sql',
     'fraction de commune coupée entre plusieurs cantons du COG')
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
-- 0. Trace, et retrait d'un passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS canton_moderne_trace (
    quoi    text NOT NULL,          -- unit | unit_version | atom | membership
    cle     text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM canton_moderne_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM atom a
 WHERE EXISTS (SELECT 1 FROM canton_moderne_trace t
                WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM canton_moderne_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM canton_moderne_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE canton_moderne_trace;

\echo ''
\echo '============================================================'
\echo ' CANTONS 1999-2012'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Résolution : quel atome porte quel canton, quelle année ?
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cmc_rat;
CREATE TABLE cmc_rat AS
WITH base AS (
    SELECT r.annee, r.code, r.canton_cog, r.fraction, r.nom_canton,
           -- Paris : le « canton » EST un arrondissement, que le chef-lieu nomme
           CASE WHEN r.code = '75056'
                THEN (SELECT c.cheflieu FROM cog_canton_src c
                       WHERE c.annee = r.annee AND c.dep || c.canton = r.canton_cog
                       LIMIT 1)
                ELSE r.code
           END AS code_atome,
           r.code = '75056' AS paris
    FROM   cog_rat r
    WHERE  r.code NOT IN ('13055', '69123')      -- reportés, cf. en-tête § 3
)
SELECT b.annee, b.code, b.code_atome, b.canton_cog, b.fraction, b.paris,
       b.nom_canton,
       m.atom_id                                            AS atome_commune,
       CASE WHEN b.fraction AND NOT b.paris
            THEN m.atom_id || '#' || b.canton_cog
            ELSE m.atom_id
       END                                                  AS atome_final
FROM   base b
LEFT   JOIN commune_moderne m ON m.code = b.code_atome
       AND daterange(m.valid_from, m.valid_to, '[)') @> make_date(b.annee, 1, 1);

CREATE INDEX cmc_rat_idx ON cmc_rat (atome_final, annee);

\echo ''
\echo '=== 1. Résolution ==='
SELECT count(*)                                       AS rattachements,
       count(*) FILTER (WHERE paris)                  AS dont_paris,
       count(*) FILTER (WHERE fraction AND NOT paris) AS dont_fractions,
       count(*) FILTER (WHERE atome_final IS NULL)    AS sans_atome,
       count(DISTINCT canton_cog)                     AS cantons
FROM   cmc_rat;

\echo ''
\echo '--- rattachements sans atome (doit être vide) ---'
SELECT annee, code, code_atome, canton_cog, nom_canton
FROM   cmc_rat WHERE atome_final IS NULL ORDER BY annee, code LIMIT 20;

-- ---------------------------------------------------------------------------
-- 2. CONTRÔLE PRÉALABLE — rien n'est écrit tant qu'il ne passe pas
--
-- `21` a demandé quatre passages faute d'avoir mesuré avant d'écrire. Ici, une
-- assertion fausse annule la transaction entière.
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM cmc_rat WHERE atome_final IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % rattachements sans atome. Voir la liste ci-dessus.', n;
    END IF;

    -- un atome ne peut pas relever de deux cantons la même année
    SELECT count(*) INTO n FROM (
        SELECT atome_final, annee FROM cmc_rat
        GROUP BY 1, 2 HAVING count(DISTINCT canton_cog) > 1) x;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % couples (atome, année) portant deux cantons. La contrainte EXCLUDE refuserait.', n;
    END IF;

    -- un identifiant de canton ne doit pas déjà servir à une circonscription
    SELECT count(*) INTO n
      FROM (SELECT DISTINCT canton_cog FROM cmc_rat) c
      JOIN unit u ON u.unit_id = c.canton_cog AND u.niveau <> 'canton';
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 3 : % identifiants déjà pris par une unité d''un autre niveau.', n;
    END IF;

    RAISE NOTICE 'Contrôle préalable : les trois assertions passent.';
END $$;

-- ---------------------------------------------------------------------------
-- 3. Les unités canton
--
-- Celles qui existent déjà — 2 943 héritées de 1870-1940 — sont RÉUTILISÉES :
-- c'est la décision d'espace de noms unique. Seules les nouvelles sont créées,
-- et tracées pour pouvoir être retirées.
-- ---------------------------------------------------------------------------
WITH nouveau AS (
    SELECT DISTINCT c.canton_cog, left(c.canton_cog, 2) AS dep
    FROM   cmc_rat c
    WHERE  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.canton_cog)
),
ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT n.canton_cog, 'canton', n.dep::char(2), n.canton_cog, NULL, NULL,
           (SELECT max(x.nom_canton) FROM cmc_rat x
             WHERE x.canton_cog = n.canton_cog AND x.annee = 2012),
           false
    FROM   nouveau n
    RETURNING unit_id
)
INSERT INTO canton_moderne_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

-- les noms, datés : un intervalle par suite d'années portant le même nom
DROP TABLE IF EXISTS cmc_nom;
CREATE TABLE cmc_nom AS
WITH n AS (
    SELECT DISTINCT canton_cog, annee, nom_canton FROM cmc_rat WHERE nom_canton IS NOT NULL
),
iles AS (
    SELECT canton_cog, nom_canton, annee,
           annee - row_number() OVER (PARTITION BY canton_cog, nom_canton ORDER BY annee) AS ilot
    FROM   n
)
SELECT canton_cog, nom_canton,
       make_date(min(annee), 1, 1)     AS valid_from,
       make_date(max(annee) + 1, 1, 1) AS valid_to
FROM   iles GROUP BY canton_cog, nom_canton, ilot;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT canton_cog, nom_canton, valid_from,
           CASE WHEN valid_to > :'fin_serie'::date THEN :'fin_serie'::date ELSE valid_to END
    FROM   cmc_nom
    RETURNING unit_version_id
)
INSERT INTO canton_moderne_trace (quoi, cle)
SELECT 'unit_version', unit_version_id::text FROM ins;

\echo ''
\echo '=== 2. Unités ==='
SELECT (SELECT count(*) FROM canton_moderne_trace WHERE quoi = 'unit')         AS unites_creees,
       (SELECT count(DISTINCT canton_cog) FROM cmc_rat)                        AS cantons_total,
       (SELECT count(*) FROM canton_moderne_trace WHERE quoi = 'unit_version') AS versions_de_nom;

-- ---------------------------------------------------------------------------
-- 4. Les atomes-fractions
--
-- Le polygone est celui de la commune : une fraction cantonale n'a pas de
-- géométrie propre, et n'en aura pas tant que la trame sera celle de 2011.
-- `partagee` le dit des deux côtés.
-- ---------------------------------------------------------------------------
-- Certaines fractions EXISTENT DÉJÀ, et c'est la conséquence logique de
-- l'espace de noms unique. Un atome-fraction se nomme « la part de la commune
-- X dans le canton Y » : si le canton garde son code de 1870 à 2012, la
-- fraction garde le sien. TRF-GIS avait créé `10142#1614` pour 1870-1940, et
-- c'est le même atome — la même notion territoriale, sans qu'aucune géométrie
-- soit affirmée puisque les fractions n'ont pas de polygone propre.
--
-- On les réutilise donc, et on ne trace que les nouvelles : les anciennes ne
-- doivent pas disparaître au retrait de ce script.
DROP TABLE IF EXISTS cmc_frac;
CREATE TABLE cmc_frac AS
SELECT DISTINCT c.atome_final, c.atome_commune,
       EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atome_final) AS deja_la
FROM   cmc_rat c WHERE c.fraction AND NOT c.paris;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT f.atome_final, a.cassini, true, NULL::smallint, a.insee_geofla
    FROM   cmc_frac f JOIN atom a ON a.atom_id = f.atome_commune
    WHERE  NOT f.deja_la
    RETURNING atom_id
)
INSERT INTO canton_moderne_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT DISTINCT f.atome_final, ag.geom, 'fraction_cog', true
FROM   cmc_frac f
JOIN   atom_geom ag ON ag.atom_id = f.atome_commune
WHERE  NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = f.atome_final);

UPDATE atom_geom ag SET partagee = true
FROM   (SELECT DISTINCT atome_commune FROM cmc_rat WHERE fraction AND NOT paris) f
WHERE  ag.atom_id = f.atome_commune AND NOT ag.partagee;

\echo ''
\echo '=== 3. Atomes-fractions ==='
\echo '    `heritees` : des fractions que TRF-GIS avait déjà créées pour'
\echo '    1870-1940, et que le même code de canton fait retrouver. Leur'
\echo '    membership ancien et le nouveau ne se chevauchent pas — 58 ans les'
\echo '    séparent — donc l''atome sert deux fois sans conflit.'
SELECT count(*)                                  AS fractions_totales,
       count(*) FILTER (WHERE deja_la)           AS heritees_de_1870_1940,
       count(*) FILTER (WHERE NOT deja_la)       AS creees_ici
FROM   cmc_frac;

-- ---------------------------------------------------------------------------
-- 5. Les rattachements
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cmc_periode;
CREATE TABLE cmc_periode AS
WITH iles AS (
    SELECT atome_final, canton_cog, annee,
           annee - row_number() OVER (PARTITION BY atome_final, canton_cog ORDER BY annee) AS ilot
    FROM   (SELECT DISTINCT atome_final, canton_cog, annee FROM cmc_rat) d
)
SELECT atome_final, canton_cog,
       make_date(min(annee), 1, 1)     AS valid_from,
       least(make_date(max(annee) + 1, 1, 1), :'fin_serie'::date) AS valid_to,
       count(*) AS n_annees
FROM   iles GROUP BY atome_final, canton_cog, ilot;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atome_final, canton_cog, 'canton', valid_from, valid_to
    FROM   cmc_periode
    RETURNING membership_id
)
INSERT INTO canton_moderne_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership; ANALYZE unit;

\echo ''
\echo '=== 4. Rattachements posés ==='
SELECT count(*) AS intervalles, count(DISTINCT atome_final) AS atomes,
       count(DISTINCT canton_cog) AS cantons,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   cmc_periode;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recettes ==='
\echo '--- chevauchements de membership (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

-- ---------------------------------------------------------------------------
-- LE TROU 1941-1998 N'EST PLUS UN TROU — recette réécrite le 29 août 2026
--
-- Cette recette comptait les rattachements de la période et EN ATTENDAIT ZÉRO.
-- C'était juste tant que la lacune était totale ; `59`, `74` à `77` puis `79`
-- l'ont comblée pour partie, et la recette rendait des dizaines de milliers là
-- où elle voulait zéro. **Elle mesurait une absence qui n'a plus lieu d'être.**
--
-- Ce qu'il faut vérifier maintenant n'est plus « la période est-elle vide »
-- mais « tout ce qui s'y trouve est-il RECONNU » : chaque rattachement doit
-- venir d'un fichier qui l'assume par sa table de trace. Un rattachement de la
-- période sans trace est un orphelin, et LUI doit valoir zéro.
--
-- *Une recette qui contrôle une absence expire le jour où l'absence est
-- comblée ; une recette qui contrôle une filiation ne périme pas.*
-- ---------------------------------------------------------------------------
-- `24` tourne AVANT les fichiers qui posent dans la période : sur une base
-- reconstruite, leurs traces n'existent pas encore. On les crée vides plutôt
-- que de faire échouer la recette — chacun de ces fichiers les crée lui-même
-- avec `IF NOT EXISTS`, donc la forme est la leur et rien n'est écrasé.
CREATE TABLE IF NOT EXISTS c68_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS c54_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS y67_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p75_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p76_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p77_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p79_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
-- `p38_trace` porte une colonne de plus, `avant` : `38` MODIFIE des lignes
-- autant qu'il en pose, et une mise à jour ne se défait pas sans sa valeur
-- d'origine. La créer ici sans cette colonne ferait échouer `38` au chargement,
-- car `CREATE TABLE IF NOT EXISTS` n'ajoute pas de colonne à une table qui
-- existe déjà. Les deux définitions doivent rester identiques.
CREATE TABLE IF NOT EXISTS p38_trace (quoi text NOT NULL, cle text NOT NULL, avant text, pose timestamptz NOT NULL DEFAULT now());

\echo ''
\echo '--- ce qui occupe 1941-1998, et par quel fichier ---'
\echo '    La période n''est plus vide. Chaque ligne doit venir d''un fichier'
\echo '    qui l''assume par sa trace ; c''est `sans_trace` qui doit valoir 0.'
WITH dans_le_trou AS (
    SELECT m.membership_id
    FROM   membership m
    WHERE  m.niveau = 'canton'
      AND  m.periode && daterange('1941-01-01', '1999-01-01', '[)')
),
trace AS (
    SELECT cle::bigint AS membership_id, '59 (COG 1968)'   AS pose_par FROM c68_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '68 (COG 1954)'          FROM c54_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '74 (Yvelines 1967)'     FROM y67_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '75 (salves 1973/1982)'  FROM p75_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '76 (autres salves)'     FROM p76_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '77 (transferts datés)'  FROM p77_trace       WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '79 (report depuis 1999)' FROM p79_trace      WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint, '38 (décret 82-77, Bourg)' FROM p38_trace      WHERE quoi IN ('membership', 'membership_remontee')
)
SELECT coalesce(t.pose_par, '### SANS TRACE — à expliquer') AS pose_par,
       count(*)                                             AS rattachements
FROM   dans_le_trou d
LEFT   JOIN trace t ON t.membership_id = d.membership_id
GROUP  BY 1 ORDER BY rattachements DESC;

\echo ''
\echo '    le chiffre qui doit valoir 0 :'
WITH dans_le_trou AS (
    SELECT m.membership_id FROM membership m
    WHERE  m.niveau = 'canton'
      AND  m.periode && daterange('1941-01-01', '1999-01-01', '[)')
),
trace AS (
    SELECT cle::bigint AS membership_id FROM c68_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM c54_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM y67_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM p75_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM p76_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM p77_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM p79_trace WHERE quoi = 'membership'
    UNION ALL SELECT cle::bigint FROM p38_trace WHERE quoi IN ('membership', 'membership_remontee')
)
SELECT count(*) AS sans_trace
FROM   dans_le_trou d
WHERE  NOT EXISTS (SELECT 1 FROM trace t WHERE t.membership_id = d.membership_id);

\echo ''
\echo '    NOTE : `cantons.sql § 38` a reçu `p38_trace` le 2 septembre'
\echo '    2026 — dette du 17 août, soldée. Ses lignes sont désormais comptées'
\echo '    ci-dessus, les posées comme les REMONTÉES : `38` fait démarrer trois'
\echo '    rattachements existants en 1982, ce qui les fait entrer dans le trou'
\echo '    sans qu''aucune ligne soit créée. Une trace qui ne dirait que les'
\echo '    insertions les laisserait orphelines ici.'
\echo '    Tant que `38` n''a pas été REJOUÉ, sa trace est vide et ses lignes'
\echo '    ressortent SANS TRACE : c''est exact, et c''est ce qu''il faut lire.'

\echo ''
\echo '--- effectifs cantonaux à quelques dates ---'
\echo '    1870-1940 doit être inchangé. 1970 doit être VIDE. 1999-2012 doit'
\echo '    donner ~3 850 cantons — un peu moins que les 3 876 du COG, Marseille'
\echo '    et Lyon étant reportés.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1940-06-01'), ('1970-06-01'),
               ('1999-06-01'), ('2005-06-01'), ('2012-06-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'canton' ORDER BY 1;

\echo ''
\echo '--- cantons à cheval sur les deux époques ---'
\echo '    Un même unit_id portant des rattachements avant 1941 ET après 1999 :'
\echo '    c''est la décision d''espace de noms unique, rendue visible.'
SELECT count(*) AS cantons_des_deux_epoques
FROM   (SELECT m.unit_id FROM membership m WHERE m.niveau = 'canton'
        GROUP BY m.unit_id
        HAVING min(m.valid_from) < '1941-01-01'::date
           AND max(m.valid_to)   > '1999-01-01'::date) x;

\echo ''
\echo '--- géométries ---'
SELECT * FROM check_geom();

\echo ''
\echo 'Pour tout défaire :'
\echo '  DELETE FROM histgis.membership m USING histgis.canton_moderne_trace t'
\echo '   WHERE t.quoi = ''membership'' AND t.cle = m.membership_id::text;'
\echo '  DELETE FROM histgis.atom a USING histgis.canton_moderne_trace t'
\echo '   WHERE t.quoi = ''atom'' AND t.cle = a.atom_id;'
\echo '  (puis unit_version, unit, et TRUNCATE canton_moderne_trace)'
\echo ''
\echo 'Reste à faire : Marseille (13055) et Lyon (69123), qui demandent une'
\echo 'couche cantonale géométrique — GEOFLA, IGN ou data.gouv.fr.'
-- fin du § 24
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 25 — ancien 25_pseudo_canton.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e25
-- ============================================================================
-- histgis — cantons.sql § 25 : Marseille et Lyon, 1999-2012
--
--   psql -d histgis -1 -v etape=25 -f cantons.sql
--
-- Le problème, et pourquoi il n'a pas de solution fine
-- ---------------------------------------------------
-- `24` a posé les cantons de toute la France sauf deux villes. Marseille a 22
-- cantons pour 16 arrondissements, Lyon 13 pour 9 : nos atomes sont les
-- arrondissements, et le COG n'associe aucun canton à un arrondissement — il
-- les rattache à la commune entière, `typct = 4`, `cheflieu` valant 13055 ou
-- 69123.
--
-- GEOFLA tranche la question, par la négative et sans appel. Sa couche CANTON
-- (édition 2014) ne compte qu'UN canton pour Marseille et UN pour Lyon, codés
-- `CODE_CANT = '99'`, de chef-lieu 13201 et 69381. Même dispositif pour toutes
-- les communes partagées : Villeurbanne 98, Vénissieux 97, Aix 97, Arles 98,
-- Istres 95, Martigues 96. D'où 3 708 cantons GEOFLA contre 3 876 au COG.
--
-- La raison est la nôtre : GEOFLA est bâti sur la trame communale, et une
-- trame communale ne sait pas couper une commune. L'IGN bute au même endroit
-- que Gay en 1870 et que nous en 2012. **Le pseudo-canton n'est donc pas un
-- pis-aller, c'est la convention du domaine.**
--
-- Ce qui est posé ici
-- -------------------
-- Une unité par ville, portant le canton réuni de GEOFLA, à laquelle se
-- rattachent les 16 arrondissements marseillais et les 9 lyonnais. Les 35
-- cantons réels du COG ne sont PAS représentés : nous ne savons pas quel
-- arrondissement relève duquel, et l'inventer serait exactement ce que le
-- projet s'interdit depuis le garde-fou 4 de `11`.
--
-- Le rattachement n'est pas codé en dur : chaque arrondissement est affecté au
-- canton GEOFLA qui CONTIENT son point intérieur. Si les 16 arrondissements de
-- Marseille n'atterrissaient pas tous dans le même, on l'apprendrait — et ce
-- serait une information, pas un échec.
--
-- Prérequis
-- ---------
--   cantons.sql § 24, et la couche CANTON de GEOFLA chargée :
--
--   ogr2ogr -f PostgreSQL PG:"dbname=histgis" \
--       "$(find sources/geofla/canton2014 -name CANTON.SHP | head -1)" \
--       -nln histgis.geofla_canton -nlt MULTIPOLYGON \
--       -lco GEOMETRY_NAME=geom -a_srs EPSG:2154 -overwrite
--
-- Rejouable : retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set debut '1999-01-01'
\set fin   '2013-01-01'

DO $$
BEGIN
    IF to_regclass('histgis.geofla_canton') IS NULL THEN
        RAISE EXCEPTION 'geofla_canton absente : charger CANTON.SHP avec ogr2ogr (cf. en-tête).';
    END IF;
    IF to_regclass('histgis.cog_rat') IS NULL THEN
        RAISE EXCEPTION 'cog_rat absente : lancer load_cog.sh.';
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS geofla_canton_geom_idx ON geofla_canton USING gist (geom);

-- ---------------------------------------------------------------------------
-- 0. Trace et retrait d'un passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pseudo_canton_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM pseudo_canton_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM pseudo_canton_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM pseudo_canton_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE pseudo_canton_trace;

\echo ''
\echo '============================================================'
\echo ' MARSEILLE ET LYON — pseudo-cantons 1999-2012'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Où tombe chaque arrondissement ?
--
-- Test par point intérieur, comme partout ailleurs dans ce projet. On ne
-- suppose pas que les 16 arrondissements marseillais relèvent du même canton
-- GEOFLA : on le vérifie.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pc_arr;
CREATE TABLE pc_arr AS
SELECT a.atom_id,
       a.insee_geofla                              AS code_arr,
       g.code_dept || g.code_cant                  AS canton_geofla,
       g.code_cant, g.code_dept, g.nom_chf,
       g.code_dept || g.code_chf                   AS cheflieu
FROM   atom a
JOIN   atom_geom ag ON ag.atom_id = a.atom_id AND ag.source = 'arrondissement'
LEFT   JOIN geofla_canton g
       ON g.geom && ag.geom
      AND ST_Contains(g.geom, ST_PointOnSurface(ag.geom));

\echo ''
\echo '=== 1. Arrondissements et canton GEOFLA qui les contient ==='
SELECT canton_geofla, code_cant, nom_chf, cheflieu,
       count(*)                       AS arrondissements,
       string_agg(code_arr, ' ' ORDER BY code_arr) AS codes
FROM   pc_arr GROUP BY 1, 2, 3, 4 ORDER BY 1;

\echo ''
\echo '--- arrondissements sans canton GEOFLA (doit être vide) ---'
SELECT atom_id, code_arr FROM pc_arr WHERE canton_geofla IS NULL ORDER BY code_arr;

-- ---------------------------------------------------------------------------
-- 2. CONTRÔLE PRÉALABLE
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM pc_arr WHERE canton_geofla IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % arrondissements hors de tout canton GEOFLA.', n;
    END IF;

    -- chaque arrondissement dans un seul canton : la jointure ne doit pas avoir
    -- dupliqué de ligne
    SELECT count(*) INTO n FROM (
        SELECT atom_id FROM pc_arr GROUP BY atom_id HAVING count(*) > 1) x;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % arrondissements dans plusieurs cantons GEOFLA.', n;
    END IF;

    -- l'unité visée ne doit pas déjà porter de rattachement sur 1999-2012
    SELECT count(*) INTO n
      FROM (SELECT DISTINCT canton_geofla FROM pc_arr) c
      JOIN membership mm ON mm.unit_id = c.canton_geofla AND mm.niveau = 'canton'
     WHERE mm.periode && daterange('1999-01-01', '2013-01-01', '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 3 : % rattachements existent déjà sur ces unités en 1999-2012.', n;
    END IF;

    RAISE NOTICE 'Contrôle préalable : les trois assertions passent.';
END $$;

\echo ''
\echo '=== 2. Les cantons COG que le pseudo-canton remplace ==='
\echo '    Ils ne seront PAS représentés : on ignore quel arrondissement'
\echo '    relève duquel, et l''inventer serait un rattachement au jugé.'
SELECT annee, code, count(DISTINCT canton_cog) AS cantons_cog
FROM   cog_rat WHERE code IN ('13055', '69123')
GROUP  BY annee, code ORDER BY code, annee;

-- ---------------------------------------------------------------------------
-- 3. Les unités
-- ---------------------------------------------------------------------------
WITH nouveau AS (
    SELECT DISTINCT canton_geofla, code_dept, code_cant,
           initcap(nom_chf) || ' (cantons réunis)' AS nom
    FROM   pc_arr
),
ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT n.canton_geofla, 'canton', n.code_dept::char(2), n.code_cant,
           NULL, NULL, n.nom, false
    FROM   nouveau n
    WHERE  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = n.canton_geofla)
    RETURNING unit_id
)
INSERT INTO pseudo_canton_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT DISTINCT canton_geofla, initcap(nom_chf) || ' (cantons réunis)',
           :'debut'::date, :'fin'::date
    FROM   pc_arr
    RETURNING unit_version_id
)
INSERT INTO pseudo_canton_trace (quoi, cle)
SELECT 'unit_version', unit_version_id::text FROM ins;

-- ---------------------------------------------------------------------------
-- 4. Les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, canton_geofla, 'canton', :'debut'::date, :'fin'::date
    FROM   pc_arr
    RETURNING membership_id
)
INSERT INTO pseudo_canton_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership; ANALYZE unit;

\echo ''
\echo '=== 3. Ce qui a été posé ==='
SELECT quoi, count(*) FROM pseudo_canton_trace GROUP BY quoi ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 5. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recettes ==='
\echo '--- chevauchements de membership (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '--- le trou 1941-1998 reste vide (doit valoir 0) ---'
SELECT count(*) AS rattachements_dans_le_trou
FROM   membership WHERE niveau = 'canton'
  AND  periode && daterange('1941-01-01', '1999-01-01', '[)');

\echo ''
\echo '--- effectifs cantonaux ---'
\echo '    1999-2012 doit gagner exactement 2 unités par rapport à 24.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1940-06-01'), ('1999-06-01'), ('2012-06-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'canton' ORDER BY 1;

\echo ''
\echo '--- Marseille et Lyon sont-ils couverts ? ---'
\echo '    Les 25 arrondissements doivent tous avoir un canton à ces dates.'
SELECT d::date AS date, count(*) AS arrondissements_rattaches
FROM   (VALUES ('1999-06-01'), ('2005-06-01'), ('2012-06-01')) AS t(d)
JOIN   atom_geom ag ON ag.source = 'arrondissement'
JOIN   membership m ON m.atom_id = ag.atom_id AND m.niveau = 'canton'
                   AND m.periode @> d::date
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo 'Pour tout défaire : DELETE via pseudo_canton_trace (membership, puis'
\echo 'unit_version, puis unit), puis TRUNCATE pseudo_canton_trace.'
\echo ''
\echo 'Limite à porter en note de méthode : les 22 cantons de Marseille et les'
\echo '13 de Lyon ne sont pas représentés. La ville forme un canton unique,'
\echo 'comme chez l''IGN et pour la même raison — la trame communale ne sait'
\echo 'pas couper une commune.'
-- fin du § 25
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 38 — ancien 38_decret_1982_ain.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e38
-- ============================================================================
-- cantons.sql § 38 — decret n° 82-77 du 25 janvier 1982, cantons de Bourg
--
--   psql -d histgis -v etape=38 -f sql/cantons.sql
--
-- SANS `-1` : ce fichier ouvre et ferme sa PROPRE transaction. Ajouter `-1`
-- n'apporte rien et rend deux avertissements — « there is already a
-- transaction in progress » au BEGIN, « there is no transaction in progress »
-- à la fin. Mesuré le 2 septembre 2026 sur la vraie base.
-- Sa recette (§ 7) est en LECTURE SEULE et tourne après le COMMIT : c'est
-- voulu, elle doit pouvoir se relire sans rien rejouer.
--
-- Ce que fait ce fichier
-- ---------------------
-- Fait remonter au 26 janvier 1982 (publication au JO) l'appartenance
-- cantonale des trois fractions de Bourg-en-Bresse, qui ne demarrait qu'au
-- 1999-01-01 — alors que leur appartenance *circo* demarre bien au
-- 1986-11-24. La base portait donc une ville coupee en trois par des cantons
-- qui, a la meme date, n'existaient pas : au 1986-06-01, la composition
-- cantonale des trois unites etait vide.
--
-- TRACE — ajoutee le 2 septembre 2026
-- -----------------------------------
-- Ce fichier ecrit, donc il porte desormais `p38_trace` et retire son passage
-- avant de recommencer, comme tout le reste du depot. Il ne l'a pas fait
-- pendant trois semaines, et c'est ce qui a bloque la reconstruction de `24` :
-- il posait des rattachements que rien ne savait defaire.
--
-- Il pose TROIS choses distinctes, et la trace les distingue, parce qu'un
-- rejeu partiel en laisse passer une et pas les autres :
--
--   `membership_remontee`  la date de depart des trois fractions ; `avant`
--                          garde la valeur d'origine, seule facon de defaire
--                          une MISE A JOUR (un DELETE ne la defait pas)
--   `unit_version`         les trois noms de 1982
--   `membership`           les trois communes entieres rattachees
--
-- L'idempotence ne suffisait pas : elle protege du rejeu, pas de l'oubli. Un
-- fichier idempotent qu'un `rebuild.sh` a defait se tait exactement comme un
-- fichier qui vient de reussir.
--
-- L'arbitrage qu'il applique — REVISE LE 15 AOUT 2026
-- ---------------------------------------------------
-- Premiere version : les trois cantons ne contenaient QUE la commune 01053,
-- chacun une portion de son territoire. Consequence assumee alors, et c'est
-- ce qui a fait revoir la decision : Montagnat, Saint-Just et
-- Saint-Denis-les-Bourg ne relevaient d'AUCUN canton entre 1982 et 1999.
--
-- Un trou de couverture cree volontairement, contre le texte primaire, au
-- profit d'une lecture derivee. Or les deux sources disent la meme chose :
--
--   * `cantons/communes_coupees_1973_1984.csv`, colonne `texte` :
--     « Canton de Bourg-Est comprenant les communes de Montagnat et
--       Saint-Just ainsi que la portion de territoire de la ville de
--       Bourg-en-Bresse delimitee… »
--   * `circo/bourg_en_bresse_1986_delimitations.md`, transcrit depuis
--     `sources/modif_canton/JORF_19820126_21.pdf` : meme phrase.
--
-- Ce n'etait donc pas la source qui hesitait, mais la base a qui il manquait
-- les rattachements. Le decret est suivi.
--
--   0105 Bourg-Est  <- 01254 Montagnat, 01369 Saint-Just
--   0138 Bourg-Sud  <- 01344 Saint-Denis-les-Bourg
--   0137 Bourg-Nord-Centre : aucune commune entiere, le texte n'en cite pas
--
-- Regle appliquee, celle de METHODE.md : le texte fait foi. Un trou de
-- couverture est un fait qu'on constate, jamais un fait qu'on produit.
--
-- LE PIEGE DU REJEU, ET CE QUI LE DECOUVRE MAINTENANT
-- ---------------------------------------------------
-- `38` n'insere que si la periode est libre. Depuis que `75`, `76` et `79`
-- ecrivent sur 1982-1999, il peut ne rien poser SANS RIEN DIRE — le code de
-- retour vaut zero dans les deux cas. La recette du § 7 compare donc ce qui
-- est trace a ce qui etait attendu, nomme l'occupant quand il y en a un, et
-- leve un WARNING. **Lire le § 7, jamais le code de retour.**
--
-- Un WARNING et non une EXCEPTION : une periode occupee par un decret mieux
-- date que celui-ci n'est pas une erreur, c'est une meilleure source. Ce qui
-- serait une erreur, c'est de ne pas le savoir.
--
-- Ce que ce fichier NE fait PAS, faute de source
-- ----------------------------------------------
-- `communes_coupees_1973_1984.csv` est un registre de communes *coupees*
-- (579 lignes, 117 decrets), pas une table de composition : ses colonnes
-- structurees sont canton / commune_coupee, jamais canton / commune. Pour le
-- decret 82-77 elle ne porte que 4 lignes — les trois cantons de Bourg et
-- Oyonnax-Sud. `decrets_1973_1984.csv` est un catalogue de 137 decrets, sans
-- composition non plus.
--
-- Restent donc ouverts, et hors de portee de ces deux fichiers :
--
--   * Bourg-Couronne, quatrieme canton cree par le decret, n'a aucun unit_id
--     dans la base. Ses onze communes ne sont listees que dans le texte
--     transcrit a la main dans `circo/bourg_en_bresse_1986_delimitations.md`.
--     La base ne connait que ses deux successeurs de 1999, 0139 Peronnas et
--     0143 Viriat.
--   * le trou 1941 → 1982 subsiste. Il releve du decret n° 73-810 du
--     16 aout 1973 (Bourg-en-Bresse-I, II et III), trois cantons qui n'ont
--     pas davantage d'unit_id.
--
-- Les combler suppose de creer des unites, donc une decision de nomenclature
-- qui n'est pas dans les donnees.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. CE QUE LE DECRET DIT
--
-- Publication au JO. Le decret est signe la veille, le 25 ; le projet date les
-- effets a la publication, comme pour la loi de 1986 (circo au 1986-11-24).
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE d82(atom_id text, unit_id text, nom text) ON COMMIT DROP;
INSERT INTO d82 VALUES
    ('5260#0105', '0105', 'Bourg-Est'),
    ('5260#0137', '0137', 'Bourg-Nord-Centre'),
    ('5260#0138', '0138', 'Bourg-Sud');

CREATE TEMP TABLE entieres(insee char(5), unit_id text, nom text) ON COMMIT DROP;
INSERT INTO entieres VALUES
    ('01254', '0105', 'Montagnat'),
    ('01369', '0105', 'Saint-Just'),
    ('01344', '0138', 'Saint-Denis-les-Bourg');

-- ---------------------------------------------------------------------------
-- 2. DEFAIRE LE PASSAGE PRECEDENT
--
-- Dans l'ordre inverse de la pose. `p38_trace` ne porte que ce que ce fichier
-- a ecrit lui-meme ; rien d'autre n'est touche, donc rien d'autre n'est a
-- defaire.
--
-- Une MISE A JOUR ne se defait pas par un DELETE : la colonne `avant` garde la
-- valeur d'origine de `valid_from`, et c'est elle qu'on restaure. Retrecir une
-- periode ne peut pas heurter la contrainte EXCLUDE — c'est l'elargir qui le
-- peut, et c'est le § 4 qui s'en garde.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p38_trace (
    quoi  text NOT NULL,          -- 'membership_remontee' | 'unit_version' | 'membership'
    cle   text NOT NULL,
    avant text,                   -- valeur d'origine, pour les mises a jour
    pose  timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p38_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

DELETE FROM unit_version v
 USING p38_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;

UPDATE membership m
   SET valid_from = t.avant::date
  FROM p38_trace t
 WHERE t.quoi = 'membership_remontee'
   AND t.cle  = m.membership_id::text;

TRUNCATE p38_trace;

-- ---------------------------------------------------------------------------
-- 3. CE QUI BLOQUERAIT LA REMONTEE
--
-- La remontee ELARGIT une periode vers l'arriere. Si un autre fichier occupe
-- deja 1982-1999 pour l'un des trois atomes-fractions, la contrainte EXCLUDE
-- refuse la ligne et la transaction entiere echoue — comportement voulu, mais
-- sur un message opaque. On le dit avant plutot que de le subir.
-- ---------------------------------------------------------------------------
DO $$
DECLARE bloquant text;
BEGIN
    SELECT string_agg(format('%s occupe par %s sur %s',
                             m.atom_id, m.unit_id, m.periode), ' ; ')
      INTO bloquant
      FROM membership m
      JOIN d82 ON d82.atom_id = m.atom_id
     WHERE m.niveau = 'canton'
       AND m.valid_from <> DATE '1999-01-01'
       AND m.periode && daterange(DATE '1982-01-26', DATE '1999-01-01', '[)');
    IF bloquant IS NOT NULL THEN
        RAISE EXCEPTION
          'REMONTEE IMPOSSIBLE — la fenetre 1982-1999 est deja prise : %',
          bloquant
        USING HINT = 'Defaire le fichier qui l''occupe (sa trace), puis rejouer 38.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 4. LA REMONTEE DES TROIS FRACTIONS
--
-- L'objet et sa trace dans la MEME instruction, par RETURNING : c'est la regle
-- de METHODE.md, et elle vient d'un incident — 25 atomes committes sans trace,
-- donc invisibles au retrait.
-- ---------------------------------------------------------------------------
WITH maj AS (
    UPDATE membership m
       SET valid_from = DATE '1982-01-26'
      FROM d82
     WHERE m.atom_id    = d82.atom_id
       AND m.unit_id    = d82.unit_id
       AND m.niveau     = 'canton'
       AND m.valid_from = DATE '1999-01-01'
    RETURNING m.membership_id
)
INSERT INTO p38_trace (quoi, cle, avant)
SELECT 'membership_remontee', membership_id::text, '1999-01-01' FROM maj;

-- ---------------------------------------------------------------------------
-- 5. LES NOMS DE 1982
--
-- Le nom de 1982 n'est pas celui de 1999 : le decret dit « Bourg-Est », le COG
-- « Bourg-en-Bresse-Est ». Deux versions distinctes plutot qu'une periode
-- etiree, sans quoi une carte de 1990 afficherait le libelle de 1999.
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT d82.unit_id, d82.nom, DATE '1982-01-26', DATE '1999-01-01'
      FROM d82
     WHERE NOT EXISTS (SELECT 1 FROM unit_version uv
                        WHERE uv.unit_id = d82.unit_id
                          AND uv.periode && daterange(DATE '1982-01-26',
                                                      DATE '1999-01-01', '[)'))
    RETURNING unit_version_id
)
INSERT INTO p38_trace (quoi, cle)
SELECT 'unit_version', unit_version_id::text FROM ins;

-- ---------------------------------------------------------------------------
-- 6. LES TROIS COMMUNES ENTIERES QUE LE DECRET RATTACHE
--
-- On resout par insee_geofla plutot que par atom_id : l'atome d'une commune
-- non fractionnee porte son identifiant Cassini, que ce fichier n'a pas a
-- connaitre. Et on n'insere QUE si la periode est libre — c'est ici que se
-- joue le silence du rejeu, que le § 7 rompt.
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT a.atom_id, e.unit_id, 'canton', DATE '1982-01-26', DATE '1999-01-01'
      FROM entieres e
      JOIN atom a ON a.insee_geofla = e.insee AND NOT a.fraction
     WHERE NOT EXISTS (
            SELECT 1 FROM membership m
             WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
               AND m.periode && daterange(DATE '1982-01-26',
                                          DATE '1999-01-01', '[)'))
    RETURNING membership_id
)
INSERT INTO p38_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

COMMIT;

-- ===========================================================================
-- 7. RECETTE — CE QUI EST TRACE, ET CE QUI MANQUE A L'APPEL
--
-- Trois lignes attendues par categorie. Toute autre valeur est une question,
-- et le § 7 b dit par quoi la place etait prise.
-- ===========================================================================
\echo ''
\echo '-- 7 a. ce que 38 a pose, par categorie (attendu : 3, 3, 3)'

WITH attendu(quoi, n, role) AS (
    VALUES ('membership_remontee', 3, 'les trois fractions remontees a 1982-01-26'),
           ('unit_version',        3, 'les trois noms de 1982'),
           ('membership',          3, 'Montagnat, Saint-Just, Saint-Denis-les-Bourg'))
SELECT a.quoi,
       a.n                                   AS attendu,
       count(t.cle)                          AS trace,
       CASE WHEN count(t.cle) = a.n THEN 'conforme'
            WHEN count(t.cle) = 0   THEN 'RIEN POSE — voir 7 b'
            ELSE                         'POSE PARTIEL — voir 7 b'
       END                                   AS verdict,
       a.role
  FROM attendu a
  LEFT JOIN p38_trace t ON t.quoi = a.quoi
 GROUP BY a.quoi, a.n, a.role
 ORDER BY a.quoi;

\echo ''
\echo '-- 7 b. les communes entieres que 38 n''a PAS pu poser, et l''occupant'
\echo '--      (zero ligne = rien ne manque)'

WITH entieres(insee, unit_id, nom) AS (
    VALUES ('01254','0105','Montagnat'),
           ('01369','0105','Saint-Just'),
           ('01344','0138','Saint-Denis-les-Bourg'))
SELECT e.insee, e.nom, e.unit_id AS attendu,
       m.unit_id                 AS occupe_par,
       m.periode                 AS sur,
       CASE WHEN m.membership_id IS NULL
            THEN 'ABSENTE ET NON OCCUPEE — 38 aurait du poser, a regarder'
            ELSE 'OCCUPEE — 38 s''est taise, la place n''etait pas libre'
       END                       AS verdict
  FROM entieres e
  JOIN atom a ON a.insee_geofla = e.insee AND NOT a.fraction
  LEFT JOIN membership m
         ON m.atom_id = a.atom_id AND m.niveau = 'canton'
        AND m.periode && daterange(DATE '1982-01-26', DATE '1999-01-01', '[)')
 WHERE NOT EXISTS (SELECT 1 FROM p38_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle  = m.membership_id::text);

-- Le WARNING : un code de retour nul ne distingue pas « pose » de « s'est tu ».
DO $$
DECLARE n_pose int; n_att CONSTANT int := 3;
BEGIN
    SELECT count(*) INTO n_pose FROM p38_trace WHERE quoi = 'membership';
    IF n_pose < n_att THEN
        RAISE WARNING
          '38 : % rattachement(s) sur % pose(s) — la fenetre 1982-1999 etait deja prise. Lire le § 7 b.',
          n_pose, n_att;
    END IF;
END $$;

\echo ''
\echo '-- 7 c. l''etat vu par la carte : les trois cantons au 1er juin 1986,'
\echo '--      date a laquelle la requete rendait zero ligne avant 38'

SELECT m.unit_id,
       (SELECT nom FROM unit_version uv
         WHERE uv.unit_id = m.unit_id
           AND uv.periode @> DATE '1986-06-01')      AS nom_d_epoque,
       m.atom_id,
       a.insee_geofla,
       m.valid_from
  FROM membership m
  JOIN atom a USING (atom_id)
 WHERE m.niveau = 'canton'
   AND m.periode @> DATE '1986-06-01'
   AND a.insee_geofla IN ('01053', '01254', '01369', '01344')
 ORDER BY m.unit_id, a.insee_geofla;

-- Attendu : six lignes. Les trois fractions de Bourg-en-Bresse, plus
-- Montagnat et Saint-Just sous 0105, Saint-Denis-les-Bourg sous 0138.
--
-- Pour tout defaire sans rejouer : vider p38_trace ne suffit PAS, il faut
-- rejouer le § 2, qui restaure les dates avant de supprimer les lignes.
-- fin du § 38
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 72 — ancien 72_registre_actes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e72
-- ============================================================================
-- histgis — cantons.sql § 72 : les actes cantonaux entrent en base
--
--   psql -d histgis -1 -v etape=72 -f sql/cantons.sql
--   (à lancer depuis la RACINE du dépôt : les \copy sont relatifs au
--    répertoire de lancement, cf. le piège noté par `58`)
--
-- CE QUE CE FICHIER FAIT, ET CE QU'IL NE FAIT PAS
-- ===============================================
-- Il pose TROIS TABLES DE RÉFÉRENCE et n'écrit pas une seule ligne de
-- `membership`. Aucun `snapshot` ne répondra différemment après son passage.
--
-- Ce n'est pas une timidité, c'est le bon ordre. Le report d'un état d'une
-- date à l'autre — la méthode retenue pour combler 1943-1999 — n'est licite
-- que si la LISTE DES ACTES de l'intervalle est complète. Tant que cette liste
-- n'est pas en base, la condition n'est pas vérifiable : on ne peut pas
-- distinguer « rien ne s'est passé » de « on ne sait pas ». Avec ces tables,
-- la distinction devient une requête.
--
-- C'est donc la colonne vertébrale de tout ce qui suivra, et c'est aussi la
-- seule chose qui puisse être posée sans trancher la convention de date
-- d'effet (cf. § 5 et `cantons/note_decrets.md` (partie « Ce qui peut entrer en base »)).
--
-- LES TROIS TABLES
-- ================
--   acte_cantonal    343 décrets 1958-1999 : date, département, objet, URL
--   acte_composition 4 958 lignes (acte × canton × commune)
--   acte_transfert   5 mouvements isolés de commune, datés au jour près
--
-- LA RÉSOLUTION VERS LE MODÈLE
-- ============================
-- Chaque commune citée est rattachée à un atome par `cm_atome`, exactement
-- comme `58` le fait pour le recensement de 1968 — même fonction, mêmes
-- limites, y compris celle des codes nés après 1943 puis disparus, dont
-- l'atome trouvé est surdimensionné.
--
-- La résolution est STOCKÉE, pas imposée : une ligne sans atome reste dans la
-- table avec `atome IS NULL`. On signale, on ne supprime pas.
--
-- CE QUI N'EST PAS RÉSOLU, ET POURQUOI
-- ====================================
-- Les cantons sont nommés par les décrets, pas codés. Les rapprocher d'un
-- `unit_id` demande de passer par la composition (c'est ce que fait
-- `cantons/controle_composition.py`, et ce que `73` refait en SQL pour 1967).
-- Ce fichier ne le tente pas : il laisse `canton` en texte. Un nom de canton
-- n'est pas une identité, et le dépôt a déjà payé pour l'avoir cru — la série
-- havraise décalée d'un rang après 1991 en est l'exemple.
--
-- REJOUABLE
-- =========
-- Les trois tables sont reconstruites de zéro à chaque passage. Rien n'est
-- écrit hors d'elles, donc rien à défaire ailleurs.
--
-- Prérequis : `communes.sql § 20` (cm_atome).
-- Sources : cantons/decrets_cantonaux.csv, composition_jo.csv,
--           composition_legifrance.csv, transferts_legifrance.csv
--           — voir cantons/note_decrets.md (partie « Moissonnage Légifrance »), note_decrets.md (partie « Dépouillement des JO numérisés »)
--           et note_decrets.md (partie « 1990-1999 sur Légifrance »).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' REGISTRE DES ACTES CANTONAUX 1958-1999'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.cm_atome') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/communes.sql § 20 (cm_atome).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les actes
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS acte_composition;   -- dépend de acte_cantonal
DROP TABLE IF EXISTS acte_sans_effet;    -- dépend de acte_cantonal
DROP TABLE IF EXISTS acte_departement;   -- dépend de acte_cantonal
DROP TABLE IF EXISTS acte_transfert;
DROP TABLE IF EXISTS acte_cantonal;

CREATE TABLE acte_cantonal (
    legifrance_id   text PRIMARY KEY,
    date_signature  date NOT NULL,
    date_publication date,
    decret          text,          -- 'n° 73-651' ; vide pour un décret simple
    dep             text,          -- vide pour « divers départements » (82-82)
    dep_nom         text,
    objet           text NOT NULL,
    cantons_titre   text,
    url             text NOT NULL,
    deja_repere     text NOT NULL, -- 'oui' = connu avant le moissonnage d'août 2026
    texte_integral  text NOT NULL  -- 'oui' = lisible sur Légifrance, sans PDF
);

\copy acte_cantonal (date_signature, date_publication, decret, dep, dep_nom, objet, cantons_titre, legifrance_id, url, deja_repere, texte_integral) FROM 'cantons/decrets_cantonaux.csv' WITH (FORMAT csv, HEADER true)

CREATE INDEX acte_cantonal_dep_date_idx ON acte_cantonal (dep, date_signature);
CREATE INDEX acte_cantonal_date_idx     ON acte_cantonal (date_signature);

\echo ''
\echo '-- 1. actes chargés'
SELECT count(*) AS actes,
       count(*) FILTER (WHERE deja_repere = 'non')    AS nouveaux_aout_2026,
       count(*) FILTER (WHERE texte_integral = 'oui') AS texte_sur_legifrance,
       count(*) FILTER (WHERE dep = '')               AS sans_departement,
       min(date_signature) AS du, max(date_signature) AS au
FROM   acte_cantonal;

\echo ''
\echo '   par objet'
SELECT objet, count(*) AS actes
FROM   acte_cantonal GROUP BY objet ORDER BY actes DESC;

-- ---------------------------------------------------------------------------
-- 2. Les compositions
--
-- Deux extractions, une seule table. `provenance` dit laquelle :
--   'jo'          le texte OCRisé du Journal officiel numérisé
--   'legifrance'  le texte intégral natif, 1991-1997
-- Elles n'ont ni le même point d'entrée ni le même découpage ; là où elles
-- traitent le même canton, 277 listes sur 283 sont identiques et aucune ne
-- diverge (cf. note_decrets.md (partie « Dépouillement des JO numérisés ») § 4).
-- ---------------------------------------------------------------------------
CREATE TABLE acte_composition (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    jo            text,     -- numéro du JO d'où vient la lecture, ou 'legifrance'
    decret        text,
    date_acte     date NOT NULL,
    dep           text,
    canton        text NOT NULL,   -- le NOM tel que le décret l'écrit
    nom_texte     text,            -- la commune telle que le décret l'écrit
    insee         text,
    nom_ref       text,            -- la commune telle que le référentiel l'écrit
    dep_insee     text,            -- département du code INSEE trouvé
    appariement   text NOT NULL,   -- exact | disparue | ressemblance | …
    attribution   text NOT NULL,   -- ancre | vote (ancre contredite) | vote | titre
    url           text,
    -- laissée nullable le temps du chargement : les deux \copy ne la
    -- renseignent pas, c'est l'UPDATE qui suit chacun d'eux qui la pose.
    -- Le NOT NULL est ajouté ensuite, et sert alors de recette.
    provenance    text,
    atome         text             -- rempli au § 4
);

\copy acte_composition (jo, decret, date_acte, dep, canton, nom_texte, insee, nom_ref, dep_insee, appariement, attribution, url) FROM 'cantons/composition_jo.csv' WITH (FORMAT csv, HEADER true)
UPDATE acte_composition SET provenance = 'jo' WHERE provenance IS NULL;

\copy acte_composition (jo, decret, date_acte, dep, canton, nom_texte, insee, nom_ref, dep_insee, appariement, attribution, url) FROM 'cantons/composition_legifrance.csv' WITH (FORMAT csv, HEADER true)
UPDATE acte_composition SET provenance = 'legifrance' WHERE provenance IS NULL;

ALTER TABLE acte_composition ALTER COLUMN provenance SET NOT NULL;
CREATE INDEX acte_composition_date_idx   ON acte_composition (date_acte, dep);
CREATE INDEX acte_composition_canton_idx ON acte_composition (dep, canton);
CREATE INDEX acte_composition_insee_idx  ON acte_composition (insee);

\echo ''
\echo '-- 2. compositions chargées'
SELECT provenance,
       count(*)                          AS lignes,
       count(DISTINCT (dep, canton))     AS cantons,
       count(DISTINCT insee)             AS communes,
       count(DISTINCT date_acte)         AS dates
FROM   acte_composition GROUP BY provenance ORDER BY lignes DESC;

\echo ''
\echo '   qualité de l''appariement des noms de communes'
SELECT appariement, count(*) AS lignes,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   acte_composition GROUP BY appariement ORDER BY lignes DESC;

\echo ''
\echo '   comment le décret a été attribué au segment de texte'
\echo '   (« vote (ancre contredite) » = l''OCR avait perdu le numéro du décret'
\echo '    et les communes ont désigné un autre département — cf. § 5 de la note)'
SELECT attribution, count(*) AS lignes
FROM   acte_composition GROUP BY attribution ORDER BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 3. Les transferts isolés de commune
--
-- Cinq lignes, et elles valent leur table. `mouvements_cantonaux.csv` porte,
-- dès sa première ligne, la remarque : « l'annexe VII ne recense jamais ce
-- type de mouvement ». Le dépôt en compte 274 non datés. Voici les cinq dont
-- le texte donne la date, la commune, le canton d'origine ET le canton
-- d'arrivée — les quatre à la fois.
--
-- Les cinq sont confirmées par le COG 1999 : chaque commune s'y trouve dans le
-- canton nommé comme destination.
-- ---------------------------------------------------------------------------
CREATE TABLE acte_transfert (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    decret        text,
    date_acte     date NOT NULL,
    dep           text NOT NULL,
    commune       text NOT NULL,
    insee         text,
    nom_ref       text,
    appariement   text,
    canton_source text NOT NULL,
    canton_dest   text NOT NULL,
    url           text,
    atome         text            -- rempli au § 4
);

\copy acte_transfert (decret, date_acte, dep, commune, insee, nom_ref, appariement, canton_source, canton_dest, url) FROM 'cantons/transferts_legifrance.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 3. transferts isolés de commune'
SELECT date_acte, dep, commune, insee, canton_source, canton_dest
FROM   acte_transfert ORDER BY date_acte, dep;

-- ---------------------------------------------------------------------------
-- 3 bis. QUEL DÉPARTEMENT UN ACTE TOUCHE-T-IL ? — table ajoutée le 29 août 2026
--
-- `acte_cantonal.dep` est une colonne unique sous clé primaire `legifrance_id` :
-- **un acte ne peut y désigner qu'un seul département**. Le modèle ne le
-- supportait pas, et deux actes l'ont montré :
--
--   * le décret **n° 96-709** du 7 août 1996 rattache Han-devant-Pierrepont de
--     la Meuse à la Meurthe-et-Moselle — il touche 54 ET 55 ;
--   * le décret **82-82**, « dans divers départements », n'en nomme aucun, et
--     l'ancien fichier lui donnait 54 par défaut, ce qui était une invention.
--
-- Tant qu'un acte reste sans département, il interdit tout report par-dessus sa
-- date DANS TOUS LES DÉPARTEMENTS, puisqu'on ignore lequel il touche. C'est le
-- plafond mesuré par `78` § 3 bis, et il coûtait cher : 204 département-années
-- au lieu de 986.
--
-- La table est bâtie EN CREUX : un acte dont le département est connu et
-- unique tire sa ligne de `acte_cantonal` ; seuls les cas irréguliers sont
-- listés à la main dans le CSV, avec le FONDEMENT de l'attribution. Le CSV
-- l'emporte quand il parle. *Un fichier d'exceptions ne doit contenir que des
-- exceptions, sinon il devient une seconde source de vérité.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS acte_departement;
CREATE TABLE acte_departement (
    legifrance_id text NOT NULL REFERENCES acte_cantonal(legifrance_id),
    dep           text NOT NULL,
    origine       text NOT NULL,   -- 'registre' | 'lecture de l''acte'
    fondement     text,            -- pourquoi, pour les seules lectures
    PRIMARY KEY (legifrance_id, dep)
);

DROP TABLE IF EXISTS ad_lu;
CREATE TABLE ad_lu (legifrance_id text, dep text, fondement text);
\copy ad_lu (legifrance_id, dep, fondement) FROM 'cantons/acte_departement.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO acte_departement (legifrance_id, dep, origine, fondement)
SELECT legifrance_id, dep, 'lecture de l''acte', fondement FROM ad_lu;

INSERT INTO acte_departement (legifrance_id, dep, origine, fondement)
SELECT a.legifrance_id, a.dep, 'registre', NULL
FROM   acte_cantonal a
WHERE  a.dep IS NOT NULL AND a.dep <> ''
  AND  NOT EXISTS (SELECT 1 FROM ad_lu l WHERE l.legifrance_id = a.legifrance_id);

DROP TABLE ad_lu;
CREATE INDEX acte_departement_dep_idx ON acte_departement (dep);

-- ---------------------------------------------------------------------------
-- 3 ter. LES ACTES SANS EFFET SUR L'APPARTENANCE — table du 29 août 2026
--
-- « Modification de limites cantonales » recouvre deux choses que le titre ne
-- distingue pas, et qui n'ont rien à voir :
--
--   * un décret qui déplace une COMMUNE d'un canton à un autre — événement ;
--   * un décret qui échange des PARCELLES entre deux communes voisines. Les
--     limites cantonales bougent « par voie de conséquence », mais aucune
--     commune ne change de canton. Pour le `membership`, c'est un
--     non-événement ; c'est de la géométrie, et la géométrie du dépôt est
--     celle de 2011.
--
-- La distinction ne se lit QUE dans le texte. Sept actes ont été lus au JO le
-- 29 août 2026 et relèvent tous du second cas — c'est ce qui a permis de lever
-- le plafond sans avoir à leur attribuer un département.
--
-- **Un acte inscrit ici ne borne plus le report** : il n'entre ni dans le
-- calcul du plancher, ni dans celui du plafond. C'est une affirmation forte, et
-- c'est pourquoi la colonne `fondement` doit citer le passage lu — le CSV n'est
-- pas une liste d'identifiants, c'est un recueil de preuves.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS acte_sans_effet;
CREATE TABLE acte_sans_effet (
    legifrance_id text PRIMARY KEY REFERENCES acte_cantonal(legifrance_id),
    fondement     text NOT NULL
);
\copy acte_sans_effet (legifrance_id, fondement) FROM 'cantons/acte_sans_effet.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 3 ter. actes lus et déclarés sans effet sur l''appartenance'
SELECT a.date_signature,
       coalesce(nullif(a.decret, ''), '(non numéroté)') AS decret,
       a.objet,
       left(s.fondement, 60) || '…'                     AS fondement
FROM   acte_sans_effet s
JOIN   acte_cantonal a ON a.legifrance_id = s.legifrance_id
ORDER  BY a.date_signature DESC;

\echo ''
\echo '-- 3 bis. attribution des actes à un département'
SELECT origine, count(*) AS lignes, count(DISTINCT legifrance_id) AS actes
FROM   acte_departement GROUP BY origine ORDER BY origine;

\echo ''
\echo '   actes ENCORE anonymes — ils plafonnent le report partout'
\echo '   (un acte lu et déclaré sans effet, § 3 ter, ne plafonne plus rien)'
SELECT a.date_signature, coalesce(nullif(a.decret, ''), '(non numéroté)') AS decret,
       a.objet, a.texte_integral, a.url
FROM   acte_cantonal a
WHERE  NOT EXISTS (SELECT 1 FROM acte_departement d
                    WHERE d.legifrance_id = a.legifrance_id)
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet s
                    WHERE s.legifrance_id = a.legifrance_id)
ORDER  BY a.date_signature DESC;

\echo ''
\echo '   le plafond qu''ils imposent (métropole, avant la fin de série)'
SELECT max(a.date_signature) AS plafond, count(*) AS actes_anonymes
FROM   acte_cantonal a
WHERE  a.date_signature < '1999-01-01'
  AND  NOT EXISTS (SELECT 1 FROM acte_departement d
                    WHERE d.legifrance_id = a.legifrance_id)
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet s
                    WHERE s.legifrance_id = a.legifrance_id);

-- ---------------------------------------------------------------------------
-- 4. Raccord au continuum d'atomes
--
-- Même mécanique que `58` § 3 : `cm_atome` est une UNION ALL de deux voies
-- (directe et par succession). Un LEFT JOIN nu dupliquerait les lignes en
-- silence ; on prend donc l'atome par sous-requête, et on compte séparément
-- les codes qui en ont plusieurs.
-- ---------------------------------------------------------------------------
UPDATE acte_composition c
   SET atome = (SELECT min(x.atom_id) FROM cm_atome x WHERE x.code = c.insee)
 WHERE c.insee <> '' AND c.insee IS NOT NULL;

UPDATE acte_transfert t
   SET atome = (SELECT min(x.atom_id) FROM cm_atome x WHERE x.code = t.insee)
 WHERE t.insee <> '' AND t.insee IS NOT NULL;

\echo ''
\echo '-- 4. raccord des communes citées au continuum d''atomes'
SELECT CASE
         WHEN insee IS NULL OR insee = '' THEN 'a - pas de code INSEE (fraction, ou nom non apparié)'
         WHEN atome IS NULL               THEN 'b - code INSEE sans atome'
         ELSE                                  'c - atome trouvé'
       END        AS situation,
       count(*)   AS lignes,
       count(DISTINCT insee) FILTER (WHERE insee <> '') AS codes
FROM   acte_composition GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   les codes INSEE portés par PLUSIEURS atomes (cf. `58` § 3)'
SELECT count(*) AS codes_a_plusieurs_atomes
FROM   (SELECT c.insee FROM acte_composition c
        WHERE  c.insee <> ''
        GROUP  BY c.insee
        HAVING (SELECT count(*) FROM cm_atome x WHERE x.code = c.insee) > 1) q;

-- ---------------------------------------------------------------------------
-- 5. LA RECETTE QUI JUSTIFIE CE FICHIER : le silence par département
--
-- Pour chaque département, l'intervalle autour du jalon de 1968 dans lequel
-- AUCUN acte n'est enregistré. C'est la matière première de l'extension que
-- `RESTE_A_FAIRE.md` appelait de ses vœux (« demande une source par
-- département, pas un seuil »).
--
-- ATTENTION À LA LECTURE. Un silence n'est pas une preuve de stabilité : c'est
-- une absence d'acte DANS NOTRE LISTE. La liste est exhaustive pour ce que
-- l'index par titre de Légifrance contient — vérifié : sur 32 numéros de JO à
-- numérotation contiguë, 128 numéros voisins apparaissent dans le texte sans
-- figurer à l'index, et un seul parle de cantons (une coquille d'OCR du
-- sommaire). Mais le fonds JORF est clairsemé avant 1970 : dix-huit décrets
-- pour 1958-1972, quand le registre en suppose davantage.
--
-- La mesure disponible, faite hors base sur 25 398 communes lues en 1954 ET en
-- 1968 : 94,2 % d'accord là où aucun acte n'est enregistré, 90,9 % là où il y
-- en a. L'écart va dans le bon sens — la liste porte de l'information — mais
-- 94,2 % n'est pas 100 %, et les deux lectures viennent d'un OCR.
--
-- Cette table est donc un OUTIL DE TRAVAIL, pas une autorisation d'étendre.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS acte_silence;
CREATE TABLE acte_silence AS
WITH deps AS (
    SELECT DISTINCT dep FROM acte_cantonal WHERE dep <> '' AND dep IS NOT NULL
)
SELECT d.dep,
       (SELECT max(a.date_signature) FROM acte_cantonal a
         WHERE a.dep = d.dep AND a.date_signature < DATE '1968-01-01')  AS dernier_acte_avant,
       (SELECT min(a.date_signature) FROM acte_cantonal a
         WHERE a.dep = d.dep AND a.date_signature >= DATE '1969-01-01') AS premier_acte_apres,
       (SELECT count(*) FROM acte_cantonal a
         WHERE a.dep = d.dep AND a.date_signature BETWEEN DATE '1943-01-01'
                                                      AND DATE '1999-12-31') AS actes_1943_1999
FROM   deps d;

ALTER TABLE acte_silence ADD PRIMARY KEY (dep);

\echo ''
\echo '-- 5. le silence autour du jalon de 1968, par département'
\echo '   (borne basse = 1943-01-01 quand aucun acte n''est connu avant 1968)'
SELECT count(*)                                                   AS departements,
       count(*) FILTER (WHERE dernier_acte_avant IS NULL)         AS aucun_acte_avant_1968,
       count(*) FILTER (WHERE premier_acte_apres IS NULL)         AS aucun_acte_apres_1968,
       round(avg(extract(year FROM coalesce(premier_acte_apres, DATE '1999-01-01'))
               - extract(year FROM coalesce(dernier_acte_avant,  DATE '1943-01-01'))), 1)
                                                                  AS silence_moyen_annees
FROM   acte_silence;

\echo ''
\echo '   les dix départements au silence le plus court — ceux où il y a le'
\echo '   plus à lire, et le moins à supposer'
SELECT dep, dernier_acte_avant, premier_acte_apres, actes_1943_1999
FROM   acte_silence
ORDER  BY coalesce(premier_acte_apres, DATE '1999-01-01')
        - coalesce(dernier_acte_avant,  DATE '1943-01-01')
LIMIT  10;

-- ---------------------------------------------------------------------------
-- 6. Cohérence interne
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. cohérence'

\echo '   compositions dont l''acte n''est pas au registre (doit valoir 0) :'
SELECT count(*) AS orphelines
FROM   acte_composition c
WHERE  NOT EXISTS (SELECT 1 FROM acte_cantonal a WHERE a.url = c.url);

\echo '   transferts dont l''acte n''est pas au registre (doit valoir 0) :'
SELECT count(*) AS orphelins
FROM   acte_transfert t
WHERE  NOT EXISTS (SELECT 1 FROM acte_cantonal a WHERE a.url = t.url);

\echo '   actes dont on a le texte mais aucune composition ni transfert :'
\echo '   (attendu : les modifications de limites décrites par des rues, et'
\echo '    les transferts de parcelles entre communes — sans effet cantonal)'
SELECT count(*) AS actes_muets
FROM   acte_cantonal a
WHERE  NOT EXISTS (SELECT 1 FROM acte_composition c WHERE c.url = a.url)
  AND  NOT EXISTS (SELECT 1 FROM acte_transfert  t WHERE t.url = a.url);

ANALYZE acte_cantonal; ANALYZE acte_composition; ANALYZE acte_transfert;
ANALYZE acte_departement; ANALYZE acte_sans_effet;

\echo ''
\echo '============================================================'
\echo ' Le registre est posé. Aucun membership n''a été touché.'
\echo ' Suite : 73 (recette 1967 contre le COG 1968), puis la pose'
\echo ' des compositions — qui demande d''abord de trancher la'
\echo ' convention de date d''effet (note_decrets.md (partie « Ce qui peut entrer en base ») § 4).'
\echo '============================================================'
-- fin du § 72
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 75 — ancien 75_composition_1973_1982.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e75
-- ============================================================================
-- histgis — cantons.sql § 75 : les deux grosses salves entrent
--                                          dans le membership
--
--   psql -d histgis -1 -v etape=75 -f sql/cantons.sql
--
-- PREMIER FICHIER À POSER DES RATTACHEMENTS SUR UNE DATE CONVENTIONNELLE
-- =====================================================================
-- `59` a posé 1968 sur la date d'un recensement — un fait. `74` a posé les
-- Yvelines sur la date de naissance du département — un fait juridique. Ici,
-- la date d'effet n'est PAS dans la source, et c'est tout le problème du
-- fichier.
--
-- Les décrets de 1973 et de 1982 ne portent aucune clause d'effet. Leur
-- article final dit seulement « … est chargé de l'exécution du présent décret,
-- qui sera publié au Journal officiel de la République française ». Vérifié
-- sur les 233 segments de décret cantonal des JO : sept seulement portent une
-- clause explicite.
--
-- LA CONVENTION RETENUE, ET CE QU'ELLE COÛTE
-- ==========================================
--     valid_from = PREMIER TOUR DU RENOUVELLEMENT DES CONSEILS GÉNÉRAUX
--                  QUI SUIT LA SIGNATURE
--
-- Ce n'est pas un choix arbitraire. Chaque salve est signée quelques semaines
-- avant un renouvellement — juillet-août 1973 pour le scrutin du 23 septembre
-- 1973, janvier-février 1982 pour celui du 14 mars 1982 — et le seul décret de
-- tout le lot qui le dise en toutes lettres, celui de 1997, dit précisément
-- cela : « prendra effet pour le prochain renouvellement des conseils
-- généraux ». Le découpage doit être en vigueur au scrutin QUI ÉLIT, donc au
-- premier tour ; c'est pourquoi la borne est le premier tour et non le second.
--
-- MAIS LES CONSEILS GÉNÉRAUX SE RENOUVELAIENT PAR MOITIÉ. « Le prochain
-- renouvellement » d'un canton donné dépend de sa SÉRIE, que nous n'avons pas.
--
--   * pour un canton CRÉÉ, la question ne se pose guère : il entre en vigueur
--     au scrutin qui l'élit ;
--   * pour un canton MODIFIÉ, elle se pose entièrement, et le décalage
--     possible est d'un renouvellement — TROIS ANS.
--
-- Cette incertitude n'est pas cachée : elle est inscrite ligne à ligne dans
-- `p75_qualite` (`serie_inconnue`, `decalage_max_annees`), sur le modèle de
-- `c68_qualite`. **Une convention doit être lisible comme une convention.**
-- Ce fichier n'affirme pas une date ; il affirme une règle, et dit où la règle
-- peut se tromper.
--
-- LA BORNE HAUTE — ÉTROITE, COMME CELLE DE 1968
-- =============================================
--     valid_to = date d'effet du PREMIER ACTE POSTÉRIEUR touchant le même
--                département, sans dépasser 1999-01-01 où `24` reprend la main
--
-- Un acte vaut jusqu'au suivant, et le suivant prend effet à SON scrutin — pas
-- à sa signature. Fermer à la signature créerait un trou pendant lequel
-- l'ancienne composition était pourtant, elle, toujours en vigueur.
--
-- Cette borne suppose que la LISTE DES ACTES est complète sur l'intervalle. On
-- ne le sait pas, et `72` § 5 le dit sans détour : un silence est une absence
-- d'acte DANS NOTRE LISTE, pas une preuve de stabilité. La borne haute est
-- donc la partie fragile du fichier, et la seule mesure disponible — 94,2 %
-- d'accord 1954/1968 là où aucun acte n'est enregistré — n'est pas 100 %.
--
-- Deux garde-fous : tout acte postérieur ferme l'intervalle, MÊME muet (un
-- transfert de parcelles n'a aucun effet cantonal, mais fermer trop tôt ne
-- coûte que de la couverture, tandis que fermer trop tard pose des
-- rattachements faux) ; et le § 2 compte séparément ce que coûte ce choix.
--
-- L'IDENTITÉ DES CANTONS — PAR LA COMPOSITION, JAMAIS PAR LE NOM
-- ==============================================================
-- Reprise telle quelle de `74` : le canton retenu est celui de 1999 (posé par
-- `24`) qui partage au moins 80 % des communes de la liste du décret, sur au
-- moins trois communes entières. Un nom de canton n'est pas une identité, et
-- le dépôt a déjà payé pour l'avoir cru — la série havraise décalée d'un rang
-- après 1991.
--
-- On NE résout PAS contre le jalon de 1968, et c'est délibéré : un canton créé
-- en 1973 par scission a toutes ses communes dans le canton-mère en 1968, et
-- le vote désignerait la mère. Ce serait fabriquer une identité fausse. 1968
-- sert ici de DIAGNOSTIC (§ 8), pas de résolution.
--
-- LE PIÈGE DE LA CORSE
-- ====================
-- Les décrets de 1973 écrivent `20`, ceux de 1982 écrivent `2A` et `2B` : le
-- recodage de 1976 tombe entre les deux salves. Une comparaison de
-- département faite au caractère près écarterait la Corse de 1973 en silence —
-- exactement le défaut qui a coûté Chisa à `15`. Le § 5 normalise.
--
-- ON REFUSE PLUTÔT QUE DE DEVINER
-- ===============================
-- Trop court, accord partiel, désaccord, département incompatible, deux
-- cantons du décret résolus vers la même unité : rien n'est posé, tout est
-- listé au § 9 avec son motif. Règle de `60` — mieux vaut un canton absent
-- qu'un canton faux, puisqu'aucune recette interne ne saurait distinguer le
-- second d'un vrai.
--
-- CE QUI RESTE HORS DE CE FICHIER
-- ===============================
--   * le décret n° 82-82, « divers départements » : son titre ne nomme aucun
--     département et le JO en montre au moins deux. Tant qu'ils ne sont pas
--     établis un par un, ses compositions ne sont pas posées (`note_entree_en
--     _base.md` § 6). Elles restent dans `acte_composition`.
--   * les salves de 1967, 1970, 1974-1976, 1984, 1985, 1988 et 1991-1997 :
--     ce sera `76`, qui réutilise `scrutin_cantonal` et `acte_effet` posés ici.
--   * les cinq transferts isolés de commune : ce sera `77`, une fois la
--     présente convention éprouvée.
--
-- REJOUABLE
-- =========
-- Tout ce qui est écrit dans `membership` est tracé dans `p75_trace`, et le
-- § 3 défait le passage précédent AVANT de juger quoi que ce soit. Leçon de
-- `55` : un fichier qui vérifie que la place est libre avant d'avoir retiré sa
-- propre trace refuse de tourner deux fois.
--
-- Prérequis : `cantons.sql § 72`, `cantons.sql § 24`.
--             (`58` + `59` seulement pour le diagnostic du § 8 ; leur absence
--              n'empêche pas la pose.)
--
-- Sources des dates de scrutin :
--   https://www.france-politique.fr/elections-cantonales.htm  (consulté le
--   28 août 2026 ; premier et second tour de 1961 à 2015)
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ATTENTION : `\set` prend TOUTE la fin de la ligne, commentaire compris.
-- Un `-- …` après la valeur entre dans la variable et casse le premier cast.
-- Les commentaires vont donc au-dessus, jamais à côté.
--
-- fin_serie : la date où `cantons.sql § 24` reprend la main.
\set fin_serie   '1999-01-01'
\set jalon_1999  '1999-06-01'
\set jalon_1968  '1968-06-01'
-- mini  : communes entières minimales pour qu'un canton soit jugeable
-- seuil : part de la liste du décret retrouvée en 1999 pour conclure
\set mini        3
\set seuil       0.8

\echo ''
\echo '============================================================'
\echo ' COMPOSITIONS DE 1973 ET 1982 — pose sur convention déclarée'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_composition') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 72 d''abord.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> DATE '1999-06-01') THEN
        RAISE EXCEPTION
          'PRÉREQUIS : les cantons de 1999 ne sont pas en base (sql/24). '
          'Sans eux, aucun canton du décret ne peut être identifié.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les renouvellements des conseils généraux
--
-- Table de référence, sourcée, indépendante du reste. Elle porte les deux
-- tours parce que la distinction compte : la borne retenue est le PREMIER,
-- celui qui élit sous le nouveau découpage.
--
-- 2001 y figure pour une seule raison : sans lui, les actes de 1998 et 1999
-- n'auraient « aucun scrutin suivant » et l'on ne saurait pas les distinguer
-- des actes qu'aucune donnée ne borne. Avec lui, ils sont proprement écartés
-- comme postérieurs à la fin de série (§ 2).
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS scrutin_cantonal;
CREATE TABLE scrutin_cantonal (
    tour1 date PRIMARY KEY,
    tour2 date NOT NULL,
    CONSTRAINT scrutin_ordre CHECK (tour1 < tour2)
);

INSERT INTO scrutin_cantonal (tour1, tour2) VALUES
    ('1961-06-04', '1961-06-11'),
    ('1964-03-08', '1964-03-15'),
    ('1967-09-24', '1967-10-01'),
    ('1970-03-08', '1970-03-15'),
    ('1973-09-23', '1973-09-30'),
    ('1976-03-07', '1976-03-14'),
    ('1979-03-18', '1979-03-25'),
    ('1982-03-14', '1982-03-21'),
    ('1985-03-10', '1985-03-17'),
    ('1988-09-25', '1988-10-02'),
    ('1992-03-22', '1992-03-29'),
    ('1994-03-20', '1994-03-27'),
    ('1998-03-15', '1998-03-22'),
    ('2001-03-11', '2001-03-18');

COMMENT ON TABLE scrutin_cantonal IS
'Renouvellements des conseils généraux, 1961-2001. Source : france-politique.fr'
', consulté le 28 août 2026. Sert de date d''effet conventionnelle aux décrets'
' cantonaux dépourvus de clause d''effet (cf. sql/75).';

\echo ''
\echo '-- 1. scrutins de référence'
SELECT count(*) AS scrutins, min(tour1) AS du, max(tour1) AS au
FROM   scrutin_cantonal;

-- ---------------------------------------------------------------------------
-- 2. La date d'effet et la borne haute de CHAQUE acte
--
-- Calculées pour les 343 actes du registre, pas seulement pour les deux
-- salves : `76` reprendra cette table telle quelle, et une convention qui
-- change entre deux fichiers n'est plus une convention.
--
-- `date_fin` est la date d'effet du premier acte du MÊME DÉPARTEMENT dont
-- l'effet est STRICTEMENT postérieur. Le « strictement » n'est pas un détail :
-- une salve compte jusqu'à cinq décrets pour un même département, tous signés
-- entre deux scrutins, donc tous de même date d'effet. Sans lui, chaque décret
-- fermerait l'intervalle de son voisin et l'on poserait des périodes vides.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS acte_effet;
CREATE TABLE acte_effet AS
WITH base AS (
    SELECT a.legifrance_id,
           a.dep,
           a.objet,
           a.date_signature,
           (SELECT min(s.tour1) FROM scrutin_cantonal s
             WHERE s.tour1 >= a.date_signature)          AS date_effet
    FROM   acte_cantonal a
)
SELECT b.legifrance_id,
       b.dep,
       b.objet,
       b.date_signature,
       b.date_effet,
       (SELECT min(c.date_effet) FROM base c
         WHERE c.dep = b.dep AND c.dep <> '' AND c.dep IS NOT NULL
           AND c.date_effet > b.date_effet)              AS effet_acte_suivant,
       CASE
         WHEN b.date_effet IS NULL                       THEN 'aucun scrutin connu après la signature'
         WHEN b.date_effet >= :'fin_serie'::date         THEN 'effet postérieur à la fin de série'
         WHEN b.dep = '' OR b.dep IS NULL                THEN 'département non attribué'
         WHEN length(b.dep) > 2                          THEN 'outre-mer : hors nomenclature métropolitaine'
         ELSE                                                 'posable'
       END                                               AS statut
FROM   base b;

ALTER TABLE acte_effet ADD PRIMARY KEY (legifrance_id);

-- la borne haute proprement dite : l'acte suivant, à défaut la fin de série
ALTER TABLE acte_effet ADD COLUMN date_fin date;
UPDATE acte_effet
   SET date_fin = least(coalesce(effet_acte_suivant, :'fin_serie'::date),
                        :'fin_serie'::date);

ALTER TABLE acte_effet ADD COLUMN borne_haute_source text;
UPDATE acte_effet
   SET borne_haute_source = CASE
         WHEN effet_acte_suivant IS NULL                     THEN 'fin de série (aucun acte postérieur connu)'
         WHEN effet_acte_suivant >= :'fin_serie'::date       THEN 'fin de série (l''acte suivant est postérieur)'
         ELSE                                                     'acte postérieur du même département'
       END;

CREATE INDEX acte_effet_dep_idx ON acte_effet (dep, date_effet);

\echo ''
\echo '-- 2. date d''effet conventionnelle des 343 actes'
SELECT statut, count(*) AS actes
FROM   acte_effet GROUP BY statut ORDER BY actes DESC;

\echo ''
\echo '   d''où vient la borne haute (actes posables)'
SELECT borne_haute_source, count(*) AS actes,
       round(avg(date_fin - date_effet) / 365.25, 1) AS duree_moyenne_annees
FROM   acte_effet WHERE statut = 'posable'
GROUP  BY borne_haute_source ORDER BY actes DESC;

\echo ''
\echo '   CE QUE COÛTE LE CHOIX DE FERMER SUR TOUT ACTE, MÊME MUET'
\echo '   (un acte muet — transfert de parcelles, tracé de rues — ne change'
\echo '    l''appartenance d''aucune commune ; fermer dessus raccourcit un'
\echo '    intervalle sans nécessité. On l''assume et on le chiffre.)'
SELECT count(*) AS intervalles_fermes_par_un_acte_muet
FROM   acte_effet e
WHERE  e.statut = 'posable'
  AND  e.borne_haute_source = 'acte postérieur du même département'
  AND  EXISTS (
         SELECT 1 FROM acte_effet f
         JOIN   acte_cantonal a ON a.legifrance_id = f.legifrance_id
          WHERE f.dep = e.dep AND f.date_effet = e.effet_acte_suivant
            AND NOT EXISTS (SELECT 1 FROM acte_composition c WHERE c.url = a.url)
            AND NOT EXISTS (SELECT 1 FROM acte_transfert  t WHERE t.url = a.url));

\echo ''
\echo '   le décret n° 82-82 (« divers départements ») ne ferme aucun'
\echo '   intervalle, faute de département — limite déclarée, non corrigée :'
SELECT legifrance_id, date_signature, statut
FROM   acte_effet WHERE dep = '' OR dep IS NULL ORDER BY date_signature;

-- ---------------------------------------------------------------------------
-- 3. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p75_trace (
    quoi text NOT NULL,          -- 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p75_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p75_trace;

\echo ''
\echo '-- 3. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 4. Les salves traitées ici
--
-- Deux années, 2 986 lignes de composition. Le reste attend `76` : on
-- commence par les deux salves les plus grosses ET les mieux datées, pour que
-- la convention soit éprouvée là où elle a le plus de matière.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p75_salve;
CREATE TABLE p75_salve (annee smallint PRIMARY KEY);
INSERT INTO p75_salve VALUES (1973), (1982);

-- `canton_norme` : la même graphie pour un même canton. Le banc a montré
-- « Saint-Quentin - Sud » et « Saint-Quentin-Sud » traités comme deux cantons
-- rivaux, puis refusés tous les deux pour collision — un canton perdu par une
-- espace. La normalisation ne fait QUE cela : elle uniformise les espaces
-- autour des traits d'union et la casse. Elle ne rapproche pas deux noms
-- voisins, et n'a donc rien de commun avec l'appariement par le nom que le
-- dépôt s'interdit : deux noms qui ne diffèrent que par une espace ne sont
-- pas deux noms.
DROP TABLE IF EXISTS p75_dit;
CREATE TABLE p75_dit AS
SELECT c.url,
       e.dep                              AS dep_acte,
       c.canton,
       lower(trim(regexp_replace(regexp_replace(c.canton, '\s*-\s*', '-', 'g'),
                                 '\s+', ' ', 'g')))  AS canton_norme,
       c.atome,
       e.date_effet                       AS valid_from,
       e.date_fin                         AS valid_to,
       e.objet,
       c.provenance
FROM   acte_composition c
JOIN   acte_cantonal   a ON a.url = c.url
JOIN   acte_effet      e ON e.legifrance_id = a.legifrance_id
WHERE  extract(year FROM c.date_acte)::smallint IN (SELECT annee FROM p75_salve)
  AND  e.statut = 'posable'
  AND  c.atome IS NOT NULL
GROUP  BY 1,2,3,4,5,6,7,8,9;   -- une commune peut être citée deux fois par un décret

CREATE INDEX p75_dit_idx ON p75_dit (dep_acte, canton);

\echo ''
\echo '-- 4. ce qui est donné à poser'
SELECT extract(year FROM valid_from) AS scrutin,
       count(*)                             AS lignes,
       count(DISTINCT (dep_acte, canton))   AS cantons,
       count(DISTINCT dep_acte)             AS departements,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   p75_dit GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   lignes des deux salves ÉCARTÉES avant tout jugement, et pourquoi'
SELECT CASE
         WHEN c.atome IS NULL THEN 'a - pas d''atome (fraction de ville, ou nom non apparié)'
         ELSE 'b - acte non posable : ' || e.statut
       END                                  AS motif,
       count(*)                             AS lignes
FROM   acte_composition c
JOIN   acte_cantonal   a ON a.url = c.url
JOIN   acte_effet      e ON e.legifrance_id = a.legifrance_id
WHERE  extract(year FROM c.date_acte)::smallint IN (SELECT annee FROM p75_salve)
  AND  (c.atome IS NULL OR e.statut <> 'posable')
GROUP  BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 5. Résolution : quel canton de 1999 porte chaque canton du décret ?
--
-- Le vote se fait sur les atomes, sans restriction de département, PUIS la
-- compatibilité de département est vérifiée. L'ordre compte : restreindre
-- d'abord écarterait la Corse de 1973 (`20` contre `2A`/`2B`) en silence,
-- et un filtre qui écarte en silence est le défaut le plus cher du dépôt.
-- ---------------------------------------------------------------------------
-- LE VOTE SE COMPTE SUR DES COMMUNES DISTINCTES, PAS SUR DES LIGNES. Une
-- commune citée par deux décrets de la même salve — ou lue à la fois par le
-- JO et par Légifrance — apparaît deux fois dans `p75_dit`. Comptée deux
-- fois, elle donnait au banc un taux de 333 % pour Aureilhan : un canton de
-- trois communes qui en « retrouvait » dix. Un taux supérieur à 100 % n'est
-- pas un bon score, c'est un défaut de dénombrement.
DROP TABLE IF EXISTS p75_uniq;
CREATE TABLE p75_uniq AS
SELECT DISTINCT dep_acte, canton_norme, atome, valid_from, valid_to
FROM   p75_dit;
CREATE INDEX p75_uniq_idx ON p75_uniq (dep_acte, canton_norme);

DROP TABLE IF EXISTS p75_lien;
CREATE TABLE p75_lien AS
WITH taille AS (
    SELECT dep_acte, canton_norme, valid_from, valid_to, count(*) AS communes
    FROM   p75_uniq GROUP BY 1,2,3,4
),
graphies AS (
    SELECT dep_acte, canton_norme,
           string_agg(DISTINCT canton, ' | ' ORDER BY canton) AS cantons_lus
    FROM   p75_dit GROUP BY 1,2
),
base99 AS (
    SELECT split_part(m.atom_id, '#', 1) AS atome, m.unit_id, u.dep
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
    WHERE  m.niveau = 'canton'
      AND  m.periode @> :'jalon_1999'::date
    GROUP  BY 1,2,3
),
-- LE VOTE SE COMPTE PAR PÉRIODE, PAS PAR CANTON. Un canton peut être cité par
-- les DEUX salves : il a alors deux lignes dans `taille`, une par période,
-- mais un vote agrégé sans la période additionnait les deux et rendait un taux
-- de 367 % pour Aureilhan — trois communes qui en « retrouvaient » onze. Même
-- symptôme que le comptage sur les lignes corrigé plus haut, autre cause :
-- ici, ce n'est pas la commune qui était comptée deux fois, c'est la DATE qui
-- avait disparu de la clé. Le § 5 ter refuse désormais tout taux > 100 %.
votes AS (
    SELECT d.dep_acte, d.canton_norme, d.valid_from, d.valid_to,
           b.unit_id, b.dep AS dep_1999, count(*) AS n
    FROM   p75_uniq d JOIN base99 b ON b.atome = d.atome
    GROUP  BY 1,2,3,4,5,6
),
meilleur AS (
    SELECT DISTINCT ON (dep_acte, canton_norme, valid_from, valid_to)
           dep_acte, canton_norme, valid_from, valid_to, unit_id, dep_1999, n
    FROM   votes
    ORDER  BY dep_acte, canton_norme, valid_from, valid_to, n DESC, unit_id
)
SELECT t.dep_acte, t.canton_norme, g.cantons_lus,
       t.valid_from, t.valid_to, t.communes,
       m.unit_id, m.dep_1999, coalesce(m.n, 0) AS partagees,
       CASE WHEN t.communes > 0
            THEN round(100.0 * coalesce(m.n, 0) / t.communes, 0) END AS taux,
       -- normalisation Corse : le recodage de 1976 tombe ENTRE les deux salves
       (CASE WHEN t.dep_acte  IN ('20','2A','2B') THEN 'CORSE' ELSE t.dep_acte  END)
     = (CASE WHEN m.dep_1999  IN ('20','2A','2B') THEN 'CORSE' ELSE m.dep_1999  END)
                                                                     AS dep_compatible,
       NULL::text AS verdict
FROM   taille t
LEFT   JOIN meilleur m USING (dep_acte, canton_norme, valid_from, valid_to)
LEFT   JOIN graphies g USING (dep_acte, canton_norme);

UPDATE p75_lien SET verdict = CASE
    WHEN communes < :mini                        THEN 'trop court'
    WHEN unit_id IS NULL                         THEN 'aucun canton de 1999 en commun'
    WHEN dep_compatible IS NOT TRUE              THEN 'département incompatible'
    WHEN partagees::numeric / communes >= :seuil THEN 'resolu'
    WHEN partagees::numeric / communes >= 0.5    THEN 'accord partiel'
    ELSE                                              'desaccord'
END;

-- Deux cantons du décret résolus vers la MÊME unité sur la MÊME période :
-- la résolution n'est plus injective, donc elle n'identifie plus rien. On
-- refuse les deux plutôt que d'en choisir un.
UPDATE p75_lien l SET verdict = 'collision'
 WHERE l.verdict = 'resolu'
   AND EXISTS (SELECT 1 FROM p75_lien k
                WHERE k.verdict = 'resolu'
                  AND k.unit_id = l.unit_id
                  AND k.valid_from = l.valid_from AND k.valid_to = l.valid_to
                  AND (k.dep_acte, k.canton_norme)
                      IS DISTINCT FROM (l.dep_acte, l.canton_norme));

CREATE INDEX p75_lien_idx ON p75_lien (dep_acte, canton_norme);

-- ---------------------------------------------------------------------------
-- 5 ter. LA BORNE DU TAUX — garde-fou, et non recette
--
-- `partagees` est un sous-ensemble de `communes` : le taux ne PEUT pas
-- dépasser 100 %. Il l'a fait deux fois, pour deux causes différentes — les
-- lignes comptées au lieu des communes, puis la période absente de la clé du
-- vote. Les deux fois, le résultat était cohérent et faux, et les deux fois le
-- dépassement était le seul signe visible.
--
-- Un dépassement fausse le seuil de 80 % DANS LE SENS PERMISSIF : il fait
-- passer des cantons que la règle aurait dû refuser. C'est la seule direction
-- où plus rien ne le signale ensuite. D'où un refus total, et non un tri.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 5 ter. taux supérieurs à 100 % (doit valoir 0 — la part ne peut pas'
\echo '   dépasser son tout ; si elle le fait, c''est le dénombrement qui ment)'
SELECT count(*) AS taux_impossibles FROM p75_lien WHERE taux > 100;

DO $$
DECLARE n integer; ex text;
BEGIN
    SELECT count(*), min(cantons_lus) INTO n, ex FROM p75_lien WHERE taux > 100;
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % canton(s) au taux supérieur à 100 %% (p. ex. %). '
          'Le dénombrement est faux, pas le score. Rien n''est posé.', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5 bis. LES COMMUNES DISPUTÉES — une contradiction dans la source
--
-- Une commune citée par DEUX cantons résolus sur la même période. Le modèle
-- l'interdit (`membership_non_chevauchant`), et il a raison : une commune
-- n'appartient qu'à un canton.
--
-- Trouvé au banc d'essai, sur les vraies compositions : 14163 est donnée à la
-- fois à Ouistreham-Riva-Bella et à Troarn par la salve de 1982. Ce peut être
-- une erreur d'OCR, une commune réellement partagée, ou deux décrets de la
-- même salve qui se succèdent sans que la lecture ait vu l'ordre.
--
-- ON ÉCARTE LA COMMUNE, PAS LES DEUX CANTONS. La contradiction porte sur
-- cette ligne-là ; les autres communes des deux cantons ne sont contestées
-- par personne. C'est le traitement que `59` réserve à ses 460
-- `atome_ambigu`, et le refus en bloc serait ici une punition collective.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p75_atome_dispute;
CREATE TABLE p75_atome_dispute AS
SELECT d.atome, d.valid_from, d.valid_to,
       min(d.dep_acte)                               AS dep_acte,
       count(DISTINCT (d.dep_acte, d.canton_norme))  AS n_cantons,
       string_agg(DISTINCT l.cantons_lus, ' | ' ORDER BY l.cantons_lus) AS cantons
FROM   p75_uniq d
JOIN   p75_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu'
GROUP  BY d.atome, d.valid_from, d.valid_to
HAVING count(DISTINCT l.unit_id) > 1;

\echo ''
\echo '-- 5 bis. communes réclamées par deux cantons sur la même période'
SELECT atome, dep_acte, n_cantons, cantons, valid_from
FROM   p75_atome_dispute ORDER BY dep_acte, atome;

\echo ''
\echo '   Elles ne sont pas posées, et les cantons qui les citent le sont'
\echo '   quand même : la contradiction porte sur la commune, pas sur eux.'

\echo ''
\echo '-- 5. résolution des cantons du décret vers la nomenclature'
SELECT verdict, count(*) AS cantons, sum(communes) AS communes
FROM   p75_lien GROUP BY verdict ORDER BY cantons DESC;

\echo ''
\echo '   le piège de la Corse : le décret écrit `20` en 1973, `2A`/`2B` en 1982'
SELECT dep_acte, count(*) AS cantons,
       count(*) FILTER (WHERE verdict = 'resolu') AS resolus,
       min(dep_1999) AS dep_1999_min, max(dep_1999) AS dep_1999_max
FROM   p75_lien WHERE dep_acte IN ('20','2A','2B')
GROUP  BY dep_acte ORDER BY dep_acte;

-- ---------------------------------------------------------------------------
-- 6. Ce qui va être posé — et les deux garde-fous d'écriture
-- ---------------------------------------------------------------------------
-- UN RATTACHEMENT, PAS UNE LIGNE DE LECTURE. Le regroupement n'est pas
-- cosmétique : une même commune est souvent citée deux fois pour le même
-- canton — par deux décrets d'une même salve, ou par les deux extractions
-- (le JO OCRisé et Légifrance) qui se recouvrent sur 283 cantons. Sans lui,
-- l'insertion pose deux lignes identiques et `membership_non_chevauchant`
-- refuse la seconde, au milieu de l'écriture. Trouvé au banc d'essai sur
-- 02089, et c'est la deuxième fois que le dépôt paie ce défaut : `42` avait
-- déjà cru dédoublonner avec un `>` là où il fallait grouper.
DROP TABLE IF EXISTS p75_pose;
CREATE TABLE p75_pose AS
SELECT d.atome,
       l.unit_id,
       d.valid_from,
       d.valid_to,
       min(d.dep_acte)                                   AS dep_acte,
       string_agg(DISTINCT d.canton, ' | ')              AS canton,
       min(l.taux)                                       AS taux,
       min(l.communes)                                   AS communes,
       string_agg(DISTINCT d.provenance, '+')            AS provenance,
       count(DISTINCT d.url)                             AS n_actes,
       -- un seul acte de création suffit à lever l'incertitude de série
       bool_and(d.objet <> 'creation de cantons')        AS serie_inconnue
FROM   p75_dit d
JOIN   p75_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu'
  AND  NOT EXISTS (SELECT 1 FROM p75_atome_dispute x
                    WHERE x.atome = d.atome AND x.valid_from = d.valid_from)
  AND  NOT EXISTS (
         SELECT 1 FROM membership m
          WHERE m.atom_id = d.atome AND m.niveau = 'canton'
            AND m.periode && daterange(d.valid_from, d.valid_to, '[)'))
GROUP  BY d.atome, l.unit_id, d.valid_from, d.valid_to;

\echo ''
\echo '-- 6. à poser'
SELECT count(*)                AS rattachements,
       count(DISTINCT unit_id) AS cantons,
       count(DISTINCT atome)   AS atomes
FROM   p75_pose;

\echo ''
\echo '   atomes écartés parce que la place n''était pas libre'
\echo '   (attendu : la ligne unique de `cantons.sql § 38`, qui court du'
\echo '    26 janvier 1982 au 1er janvier 1999 et occupe donc la période que'
\echo '    la salve de 1982 veut écrire. Tout autre occupant est à regarder.)'
SELECT m.unit_id AS occupe_par, count(*) AS lignes, min(d.atome) AS un_exemple
FROM   p75_uniq d
JOIN   p75_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
JOIN   membership m ON m.atom_id = d.atome AND m.niveau = 'canton'
                   AND m.periode && daterange(d.valid_from, d.valid_to, '[)')
WHERE  l.verdict = 'resolu'
GROUP  BY 1 ORDER BY lignes DESC LIMIT 10;

-- GARDE-FOU 1 : après le retrait des communes disputées, plus aucun atome ne
-- doit être réclamé deux fois sur des périodes qui se recouvrent.
-- `membership_non_chevauchant` lèverait l'erreur au milieu de l'écriture ; on
-- préfère refuser AVANT, en bloc, et savoir pourquoi.
--
-- Le § 5 bis retire les conflits ATTENDUS (deux cantons du décret). Ce qui
-- resterait ici serait d'une autre nature — un atome porté par deux lignes de
-- périodes différentes mais sécantes, donc un défaut de la convention de
-- bornes elle-même. C'est pour cela que le refus est ici total et non ligne à
-- ligne : si la convention se contredit, rien de ce qu'elle produit ne vaut.
\echo ''
\echo '   atomes réclamés par deux cantons sur des périodes qui se recouvrent'
\echo '   (doit valoir 0 après le § 5 bis — sinon la CONVENTION se contredit) :'
SELECT count(*) AS conflits
FROM   p75_pose a JOIN p75_pose b
       ON a.atome = b.atome
      AND (a.unit_id, a.valid_from, a.valid_to)
        < (b.unit_id, b.valid_from, b.valid_to)
      AND daterange(a.valid_from, a.valid_to, '[)')
       && daterange(b.valid_from, b.valid_to, '[)');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n
      FROM p75_pose a JOIN p75_pose b
           ON a.atome = b.atome
          AND (a.unit_id, a.valid_from, a.valid_to)
            < (b.unit_id, b.valid_from, b.valid_to)
          AND daterange(a.valid_from, a.valid_to, '[)')
           && daterange(b.valid_from, b.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % conflit(s) d''atome entre deux cantons. Rien n''est posé.', n;
    END IF;
END $$;

-- GARDE-FOU 2 : l'ordre de grandeur des communes disputées. Une poignée est
-- un bruit de lecture ; plusieurs dizaines diraient que la salve n'est pas
-- lue comme un ensemble ordonné, et le retrait ligne à ligne masquerait le
-- défaut au lieu de le montrer. Seuil posé avant la mesure, à 50.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM p75_atome_dispute;
    IF n > 50 THEN
        RAISE EXCEPTION
          'REFUS : % communes réclamées par deux cantons. Ce n''est plus du '
          'bruit de lecture — la salve est à relire avant d''être posée.', n;
    END IF;
END $$;

-- GARDE-FOU 3 : l'ordre de grandeur. Leçon de `42`, où trois requêtes bien
-- formées et absurdes n'ont été démasquées que par le nombre de lignes
-- qu'elles rendaient. Les deux salves portent 2 986 lignes de composition ;
-- au-delà de 6 000 rattachements, la sélection a dérivé.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM p75_pose;
    IF n > 6000 THEN
        RAISE EXCEPTION
          'REFUS : % rattachements à poser, très au-delà des 2 986 lignes de '
          'composition des deux salves. La sélection a dérivé.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. La pose, et la qualité attachée à chaque rattachement
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atome, unit_id, 'canton', valid_from, valid_to
    FROM   p75_pose
    RETURNING membership_id
)
INSERT INTO p75_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

DROP TABLE IF EXISTS p75_qualite;
CREATE TABLE p75_qualite AS
-- Un canton CRÉÉ entre en vigueur au scrutin qui l'élit : la série ne se pose
-- pas. Un canton MODIFIÉ dépend de la série de son département, que nous
-- n'avons pas. L'objet de l'acte est le seul discriminant disponible, et il
-- ne tranche que dans un sens — d'où `serie_inconnue` calculé au § 6.
SELECT m.membership_id,
       p.dep_acte,
       p.canton                              AS canton_decret,
       p.unit_id,
       p.taux,
       p.communes,
       p.provenance,                          -- 'jo' (OCR), 'legifrance', ou les deux
       p.n_actes,
       'scrutin_suivant'::text                AS convention,
       p.serie_inconnue,
       CASE WHEN p.serie_inconnue THEN 3 ELSE 0 END
                                              AS decalage_max_annees,
       (SELECT min(e.borne_haute_source) FROM acte_effet e
         WHERE e.dep = p.dep_acte AND e.date_effet = p.valid_from)
                                              AS borne_haute_source
FROM   membership m
JOIN   p75_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
JOIN   p75_pose  p ON p.atome = m.atom_id AND p.unit_id = m.unit_id
                  AND p.valid_from = m.valid_from;

CREATE INDEX p75_qualite_m_idx ON p75_qualite (membership_id);
CREATE INDEX p75_qualite_s_idx ON p75_qualite (serie_inconnue);

ANALYZE membership;
ANALYZE p75_qualite;

\echo ''
\echo '-- 7. posé'
SELECT count(*) AS rattachements FROM p75_trace WHERE quoi = 'membership';

\echo ''
\echo '   LA LIGNE À LIRE AVANT TOUTE AUTRE : la part des rattachements dont'
\echo '   la date de début peut être fausse de trois ans, faute de connaître'
\echo '   la série de renouvellement du département.'
SELECT serie_inconnue, decalage_max_annees, count(*) AS rattachements,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   p75_qualite GROUP BY 1,2 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 8. DIAGNOSTIC — ce que le jalon de 1968 dit des cantons résolus
--
-- Ce n'est PAS une recette : 1968 n'a pas servi à résoudre, et un désaccord
-- ici n'accuse personne. Il se lit à l'envers — un canton du décret dont la
-- meilleure correspondance en 1968 n'est pas celle de 1999 est très
-- probablement un canton CRÉÉ ou REDÉCOUPÉ par l'acte, c'est-à-dire
-- exactement ce que l'acte dit faire.
--
-- L'information utile est l'inverse : les cantons dont 1968 et 1999 désignent
-- la MÊME unité sont ceux dont l'identité est établie par deux sources qui
-- n'ont rien en commun — un décret OCRisé du JO et un recensement OCRisé.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p75_diag_1968;
CREATE TABLE p75_diag_1968 AS
WITH base68 AS (
    SELECT split_part(m.atom_id, '#', 1) AS atome, m.unit_id
    FROM   membership m
    WHERE  m.niveau = 'canton' AND m.periode @> :'jalon_1968'::date
    GROUP  BY 1,2
),
votes AS (
    SELECT d.dep_acte, d.canton_norme, d.valid_from, d.valid_to,
           b.unit_id, count(*) AS n
    FROM   p75_uniq d JOIN base68 b ON b.atome = d.atome
    GROUP  BY 1,2,3,4,5
),
meilleur AS (
    SELECT DISTINCT ON (dep_acte, canton_norme, valid_from, valid_to)
           dep_acte, canton_norme, valid_from, valid_to, unit_id, n
    FROM   votes
    ORDER  BY dep_acte, canton_norme, valid_from, valid_to, n DESC, unit_id
)
SELECT l.dep_acte, l.cantons_lus, l.valid_from, l.communes,
       l.unit_id AS unit_1999,
       m.unit_id AS unit_1968, coalesce(m.n, 0) AS partagees_1968
FROM   p75_lien l
LEFT   JOIN meilleur m USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu';

\echo ''
\echo '-- 8. diagnostic : 1968 désigne-t-il la même unité que 1999 ?'
SELECT CASE
         WHEN unit_1968 IS NULL          THEN 'c - aucune commune retrouvée en 1968 (fascicule manquant, ou rappel de l''OCR)'
         WHEN unit_1968 = unit_1999      THEN 'a - même unité : identité confirmée par deux sources sans lien'
         ELSE                                 'b - unité différente : signature attendue d''une création ou d''un redécoupage'
       END      AS lecture,
       count(*) AS cantons
FROM   p75_diag_1968 GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 9. Ce qui n'a PAS été posé, et pourquoi
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 9. refusés, par motif'
SELECT verdict, count(*) AS cantons, sum(communes) AS communes
FROM   p75_lien WHERE verdict <> 'resolu'
GROUP  BY verdict ORDER BY cantons DESC;

\echo ''
\echo '   les désaccords et les collisions, en clair — ce sont les seuls'
\echo '   refus qui accusent une LECTURE plutôt qu''une nomenclature disparue'
SELECT dep_acte, cantons_lus, valid_from, communes, unit_id, partagees, taux, verdict
FROM   p75_lien
WHERE  verdict IN ('desaccord', 'collision', 'département incompatible')
ORDER  BY verdict, dep_acte, cantons_lus;

\echo ''
\echo '   Ces cantons-là restent absents. Règle de `60` : mieux vaut un canton'
\echo '   absent qu''un canton faux, puisqu''aucune recette interne ne saurait'
\echo '   distinguer le second d''un vrai.'

-- ---------------------------------------------------------------------------
-- 10. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10. recettes'

\echo ''
\echo '   a. aucun chevauchement introduit (la contrainte l''aurait refusé,'
\echo '      mais on le redit pour que la recette soit lisible sans elle) :'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id
      AND a.periode && b.periode
WHERE  a.niveau = 'canton';

\echo ''
\echo '   b. snapshot répond-il désormais à ces dates ?'
\echo '      (1968-06-01 : le jalon de 59 — inchangé)'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date)       AS rattachements,
       (SELECT count(DISTINCT m.unit_id) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date)       AS cantons
FROM   (VALUES ('1968-06-01'), ('1972-01-01'), ('1974-01-01'),
               ('1980-01-01'), ('1983-01-01'), ('1990-01-01')) v(d)
ORDER  BY 1;

\echo ''
\echo '      1972 et 1990 doivent rester quasi vides : aucune salve ne les'
\echo '      couvre. 1974 et 1983 sont ce que ce fichier apporte.'

\echo ''
\echo '   c. couverture par département, au 1er janvier 1974 et 1983'
SELECT extract(year FROM p.valid_from) AS scrutin,
       count(DISTINCT p.dep_acte)      AS departements,
       count(DISTINCT p.unit_id)       AS cantons,
       count(*)                        AS rattachements
FROM   p75_pose p GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   d. aucune période vide ni inversée (doit valoir 0) :'
SELECT count(*) AS periodes_absurdes
FROM   p75_pose WHERE valid_from >= valid_to;

\echo ''
\echo '   e. aucun rattachement posé au-delà de la reprise de `24` (doit valoir 0) :'
SELECT count(*) AS deborde_1999
FROM   p75_qualite q JOIN membership m USING (membership_id)
WHERE  m.valid_to > :'fin_serie'::date;

\echo ''
\echo '   f. cohérence de la table de qualité (doit valoir 0) :'
SELECT count(*) AS traces_sans_qualite
FROM   p75_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p75_qualite q
                    WHERE q.membership_id = t.cle::bigint);

-- ---------------------------------------------------------------------------
-- 11. CE QUI SÉPARE LA SALVE DE 1999 — pourquoi la résolution échoue
--
-- Ajouté le 28 août 2026 après lecture du JO, et c'est une leçon d'ensemble.
--
-- La collision « Laval - Nord-Ouest / Laval - Sud-Ouest » (53) n'était pas une
-- erreur de lecture. Le décret du 17 juillet 1973 crée quatre cantons à Laval,
-- chacun avec trois communes rurales et une portion de ville. **Le décret du
-- 24 décembre 1984 remplace Laval-Nord-Ouest, Laval-Sud-Ouest et Laval-Est par
-- quatre cantons définis uniquement par des portions de la ville** : les
-- communes rurales sont parties ailleurs. En 1999, elles se retrouvent
-- ensemble, et les deux cantons de 1973 votent donc pour la même unité.
--
-- Le refus est juste. Mais le motif inscrit — « la résolution n'est plus
-- injective » — décrit le symptôme et non la cause. La cause est qu'UN ACTE
-- EST PASSÉ ENTRE LES DEUX DATES, et le registre le sait déjà.
--
-- D'où ce diagnostic : la résolution contre 1999 doit se dégrader à mesure que
-- des actes s'intercalent. Si la statistique le montre, alors les refus ne
-- sont pas du bruit — ils ont une cause nommée et datée, et `76` saura où la
-- résolution contre 1999 n'est pas le bon juge.
--
-- Lecture seule ; ne change rien à ce qui a été posé.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p75_intercale;
CREATE TABLE p75_intercale AS
SELECT l.dep_acte, l.cantons_lus, l.valid_from, l.communes, l.taux, l.verdict,
       (SELECT count(*) FROM acte_cantonal a
         WHERE a.dep = l.dep_acte
           AND a.date_signature >  l.valid_from
           AND a.date_signature <  :'fin_serie'::date) AS actes_intercales
FROM   p75_lien l;

\echo ''
\echo '-- 11. la résolution contre 1999 se dégrade-t-elle quand un acte'
\echo '   s''intercale entre la salve et 1999 ?'
SELECT CASE WHEN actes_intercales = 0 THEN 'a - aucun acte intercalé'
            WHEN actes_intercales <= 2 THEN 'b - 1 ou 2 actes'
            ELSE                            'c - 3 actes ou plus'
       END                                                        AS intervalle,
       count(*)                                                   AS cantons,
       count(*) FILTER (WHERE verdict = 'resolu')                 AS resolus,
       round(100.0 * count(*) FILTER (WHERE verdict = 'resolu')
             / nullif(count(*), 0), 1)                            AS pct_resolus,
       count(*) FILTER (WHERE verdict = 'accord partiel')         AS partiels,
       count(*) FILTER (WHERE verdict IN ('desaccord','collision')) AS pires
FROM   p75_intercale GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   Si `pct_resolus` baisse de a vers c, les refus ne sont pas du bruit :'
\echo '   ils ont une cause nommée et datée. C''est aussi la mesure de ce que'
\echo '   `76` fera gagner — chaque salve posée rapproche le point de'
\echo '   comparaison, et les cantons d''aujourd''hui refusés se résoudront'
\echo '   contre un jalon plus proche que 1999.'

\echo ''
\echo '   les départements où le plus de cantons échouent avec le plus d''actes'
\echo '   intercalés — à traiter en premier par `76`'
SELECT dep_acte, count(*) AS cantons,
       count(*) FILTER (WHERE verdict <> 'resolu') AS refuses,
       max(actes_intercales)                       AS actes_intercales
FROM   p75_intercale
GROUP  BY dep_acte
HAVING count(*) FILTER (WHERE verdict <> 'resolu') > 0
ORDER  BY refuses DESC, actes_intercales DESC
LIMIT  12;

\echo ''
\echo '============================================================'
\echo ' Les deux salves sont posées — sur une CONVENTION, et elle'
\echo ' est écrite dans p75_qualite ligne à ligne. Ce fichier'
\echo ' n''affirme pas une date : il affirme une règle, et dit où'
\echo ' la règle peut se tromper de trois ans.'
\echo ''
\echo ' Suite : `76` (les autres salves, même convention, mêmes'
\echo ' tables `scrutin_cantonal` et `acte_effet`), puis `77`'
\echo ' (les cinq transferts isolés).'
\echo '============================================================'
-- fin du § 75
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 76 — ancien 76_composition_salves_restantes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e76
-- ============================================================================
-- histgis — cantons.sql § 76 : la longue traîne des actes
--
--   psql -d histgis -1 -v etape=76 -f sql/cantons.sql
--   (après `75`, dont il reprend la convention)
--
-- CE QU'IL POSE
-- =============
-- Les compositions de toutes les salves que `75` n'a pas prises : 1961, 1970,
-- 1974-1976, 1984, 1985, 1988, 1991-1997. Environ 1 240 lignes sur 383 cantons.
-- Chaque année compte peu ; l'ensemble compte.
--
-- La liste des salves est définie EN CREUX — les années des actes posables,
-- moins celles de `75`, moins 1967 — et non écrite à la main. Un décret qui
-- entrerait demain au registre tomberait donc dans `76` sans qu'on y pense.
-- Le 28 août au matin, 207 y sont entrés d'un coup.
--
-- JUMEAU DE `75`, ET LA PARENTÉ S'ARRÊTE À UN ENDROIT PRÉCIS
-- ==========================================================
-- La mécanique est la même, section par section, et les numéros de section
-- SUIVENT CEUX DE `75` pour que les deux fichiers se lisent en regard. Il n'y
-- a pas de § 2 ici, et c'est tout le propos :
--
--     `scrutin_cantonal` et `acte_effet` ne sont PAS reconstruites.
--     La convention de date d'effet n'existe qu'à un seul endroit.
--
-- C'est la seule chose qu'il fallait absolument ne pas dupliquer. Deux
-- fichiers qui définiraient chacun leur convention finiraient par diverger, et
-- le jour où ils divergeraient **rien ne le dirait** : chacun rendrait des
-- chiffres cohérents, et la base porterait deux règles sous un seul nom.
--
-- La duplication de la mécanique, elle, est assumée. Elle a un coût — un
-- correctif porté à `75` doit être reporté ici — et le § 10 f le rend
-- vérifiable : il compte ce que les deux fichiers couvrent ensemble.
--
-- 1967 EST EXCLU, ET CE N'EST PAS UN OUBLI
-- ========================================
-- Les six décrets du 20 juillet 1967 prennent effet à la naissance des
-- départements d'Île-de-France, le 1er janvier 1968 — un fait juridique, pas
-- le scrutin suivant. La convention y serait fausse de deux mois et demi, et
-- ces cantons sont déjà en base par deux voies exactes : le recensement de
-- 1968 (`58` + `59`) pour cinq départements, `74` pour les Yvelines dont le
-- fascicule manque. `73` a mesuré leur accord : 45 accords, 0 désaccord.
--
-- *Une convention ne s'applique pas là où un fait est disponible.*
--
-- LA CONVENTION COÛTE BEAUCOUP PLUS CHER ICI QUE DANS `75` — MESURÉ
-- =================================================================
-- C'est le fait le plus important de ce fichier, et il n'était pas prévu.
--
-- L'incertitude de série ne pèse que sur les cantons MODIFIÉS : un canton créé
-- entre en vigueur au scrutin qui l'élit. Or la part des actes de création
-- pure s'effondre avec le temps :
--
--     1967            764 lignes — « creation de cantons » 100,0 %
--     1973 / 1982   2 988 lignes — « creation de cantons »  63,8 %
--     le reste        987 lignes — « creation de cantons »   9,1 %
--
-- Conséquence mesurée sur la vraie base : `75` pose 37,0 % de ses
-- rattachements avec un décalage possible de trois ans ; **`76` en pose
-- 93,7 %**.
--
-- Autrement dit : la couverture que ce fichier ajoute est RÉELLE mais
-- nettement plus MOLLE que celle de `75`. Les années 1985-1998 reposent
-- presque entièrement sur une convention, là où 1973 et 1982 reposaient pour
-- près des deux tiers sur des créations dont la date se déduit d'elle-même.
--
-- Cela ne condamne pas la pose — `p76_qualite` le porte ligne à ligne, et une
-- incertitude déclarée vaut mieux qu'un trou muet. Mais **toute lecture des
-- cantons entre 1985 et 1998 doit joindre `p76_qualite`**, faute de quoi elle
-- prendra une convention pour un fait.
--
-- CE QUE LA CONVENTION COÛTE — rappel, car il vaut ici aussi
-- ==========================================================
--     valid_from = premier tour du renouvellement des conseils généraux
--                  qui suit la signature
--
-- Les conseils généraux se renouvelaient par MOITIÉ : « le prochain
-- renouvellement » d'un canton dépend de sa série, que nous n'avons pas. Pour
-- un canton créé la question ne se pose guère ; pour un canton modifié, le
-- décalage possible est de trois ans. `p76_qualite` porte `serie_inconnue` et
-- `decalage_max_annees` ligne à ligne, comme `p75_qualite`.
--
-- La borne haute reste la date d'effet du premier acte postérieur du même
-- département, plafonnée à 1999-01-01 où `24` reprend la main.
--
-- CE QUI SE JOUE ICI ET PAS DANS `75`
-- ===================================
-- Les salves tardives — 1984, 1985, 1991, 1997 — sont proches de 1999. La
-- résolution des cantons contre la nomenclature de 1999 devrait donc y être
-- MEILLEURE que pour 1973, puisque moins d'actes s'intercalent. Le § 11 de
-- `75` mesurait 63,6 % de résolution sans acte intercalé contre 50,8 % au-delà
-- de trois : si ce fichier rend un taux nettement supérieur, l'explication
-- tient, et elle vaut rétrospectivement pour `75`.
--
-- REJOUABLE
-- =========
-- Tout ce qui est écrit est tracé dans `p76_trace`, et le § 3 défait le
-- passage précédent AVANT de juger quoi que ce soit.
--
-- Prérequis : `cantons.sql § 72`, `cantons.sql § 24`,
--             `cantons.sql § 75` (pour la convention).
--             (`58` + `59` seulement pour le diagnostic du § 8.)
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ATTENTION : `\set` prend TOUTE la fin de la ligne, commentaire compris.
-- Un `-- …` après la valeur entre dans la variable et casse le premier cast.
-- Les commentaires vont donc au-dessus, jamais à côté.
--
-- fin_serie : la date où `cantons.sql § 24` reprend la main.
\set fin_serie   '1999-01-01'
\set jalon_1999  '1999-06-01'
\set jalon_1968  '1968-06-01'
-- mini  : communes entières minimales pour qu'un canton soit jugeable
-- seuil : part de la liste du décret retrouvée en 1999 pour conclure
\set mini        3
\set seuil       0.8

\echo ''
\echo '============================================================'
\echo ' LES SALVES RESTANTES — même convention, même mécanique'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_composition') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 72 d''abord.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> DATE '1999-06-01') THEN
        RAISE EXCEPTION
          'PRÉREQUIS : les cantons de 1999 ne sont pas en base (sql/24). '
          'Sans eux, aucun canton du décret ne peut être identifié.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. LA CONVENTION N'EST PAS REDÉFINIE ICI
--
-- `scrutin_cantonal` et `acte_effet` sont posées par `75`, et ce fichier les
-- REPREND telles quelles. C'est le seul point qui compte dans la parenté des
-- deux fichiers : la mécanique de pose est jumelle, mais **la convention de
-- date d'effet n'existe qu'à un seul endroit**. Une convention qui se
-- recopierait finirait par diverger, et le jour où elle divergerait rien ne le
-- dirait — les deux fichiers rendraient des chiffres cohérents et faux.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_effet') IS NULL
       OR to_regclass('histgis.scrutin_cantonal') IS NULL THEN
        RAISE EXCEPTION
          'PRÉREQUIS : `scrutin_cantonal` et `acte_effet` sont posées par '
          'sql/cantons.sql § 75. Le jouer d''abord.';
    END IF;
END $$;

\echo ''
\echo '-- 1. convention reprise de `75`'
SELECT (SELECT count(*) FROM scrutin_cantonal)                        AS scrutins,
       (SELECT count(*) FROM acte_effet WHERE statut = 'posable')     AS actes_posables,
       (SELECT count(*) FROM acte_effet WHERE statut <> 'posable')    AS actes_ecartes;

-- ---------------------------------------------------------------------------
-- 3. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p76_trace (
    quoi text NOT NULL,          -- 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p76_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p76_trace;

\echo ''
\echo '-- 3. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 4. Les salves traitées ici : TOUT LE RESTE
--
-- 1961, 1970, 1974-1976, 1984, 1985, 1988, 1991-1997 — environ 1 240 lignes
-- de composition sur 383 cantons. `75` a pris les deux grosses salves ; celle-ci
-- prend la longue traîne, où chaque année compte peu et où l'ensemble compte.
--
-- 1967 EST EXCLU, ET CE N'EST PAS UN OUBLI
-- ========================================
-- Les six décrets du 20 juillet 1967 créent les cantons de l'Essonne, des
-- Hauts-de-Seine, de la Seine-Saint-Denis, du Val-de-Marne, du Val-d'Oise et
-- des Yvelines, **avec effet à la naissance de ces départements le 1er janvier
-- 1968**. Leur date d'effet est un fait juridique, pas le scrutin suivant : la
-- convention de ce fichier y serait fausse, et de deux mois et demi.
--
-- Ils sont déjà en base par deux voies exactes :
--   * le recensement de 1968 (`58` + `59`) pour cinq de ces départements ;
--   * `74` pour les Yvelines, dont le fascicule manque, sur la date du décret.
--
-- Et `73` a mesuré l'accord des deux : 45 accords, 0 désaccord.
--
-- *Une convention ne s'applique pas là où un fait est disponible.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p76_salve;
CREATE TABLE p76_salve (annee smallint PRIMARY KEY);

-- Tout ce qui reste, défini EN CREUX plutôt qu'en dur : les années des actes
-- posables, moins celles que `75` a déjà posées, moins 1967.
--
-- Le creux n'est pas une élégance, c'est une garantie. Une liste écrite à la
-- main se serait désynchronisée le jour où un décret de plus entrerait au
-- registre — et il en est entré 207 le 28 août au matin. Ici, un acte nouveau
-- tombe automatiquement dans `76` s'il n'est pas dans `75`.
INSERT INTO p76_salve (annee)
SELECT DISTINCT extract(year FROM c.date_acte)::smallint
FROM   acte_effet e
JOIN   acte_cantonal a ON a.legifrance_id = e.legifrance_id
JOIN   acte_composition c ON c.url = a.url
WHERE  e.statut = 'posable'
  AND  extract(year FROM c.date_acte)::smallint NOT IN (1973, 1982, 1967);

-- `canton_norme` : la même graphie pour un même canton. Le banc a montré
-- « Saint-Quentin - Sud » et « Saint-Quentin-Sud » traités comme deux cantons
-- rivaux, puis refusés tous les deux pour collision — un canton perdu par une
-- espace. La normalisation ne fait QUE cela : elle uniformise les espaces
-- autour des traits d'union et la casse. Elle ne rapproche pas deux noms
-- voisins, et n'a donc rien de commun avec l'appariement par le nom que le
-- dépôt s'interdit : deux noms qui ne diffèrent que par une espace ne sont
-- pas deux noms.
DROP TABLE IF EXISTS p76_dit;
CREATE TABLE p76_dit AS
SELECT c.url,
       e.dep                              AS dep_acte,
       c.canton,
       lower(trim(regexp_replace(regexp_replace(c.canton, '\s*-\s*', '-', 'g'),
                                 '\s+', ' ', 'g')))  AS canton_norme,
       c.atome,
       e.date_effet                       AS valid_from,
       e.date_fin                         AS valid_to,
       e.objet,
       c.provenance
FROM   acte_composition c
JOIN   acte_cantonal   a ON a.url = c.url
JOIN   acte_effet      e ON e.legifrance_id = a.legifrance_id
WHERE  extract(year FROM c.date_acte)::smallint IN (SELECT annee FROM p76_salve)
  AND  e.statut = 'posable'
  AND  c.atome IS NOT NULL
GROUP  BY 1,2,3,4,5,6,7,8,9;   -- une commune peut être citée deux fois par un décret

CREATE INDEX p76_dit_idx ON p76_dit (dep_acte, canton);

\echo ''
\echo '-- 4. ce qui est donné à poser'
SELECT extract(year FROM valid_from) AS scrutin,
       count(*)                             AS lignes,
       count(DISTINCT (dep_acte, canton))   AS cantons,
       count(DISTINCT dep_acte)             AS departements,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   p76_dit GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   lignes des salves ÉCARTÉES avant tout jugement, et pourquoi'
SELECT CASE
         WHEN c.atome IS NULL THEN 'a - pas d''atome (fraction de ville, ou nom non apparié)'
         ELSE 'b - acte non posable : ' || e.statut
       END                                  AS motif,
       count(*)                             AS lignes
FROM   acte_composition c
JOIN   acte_cantonal   a ON a.url = c.url
JOIN   acte_effet      e ON e.legifrance_id = a.legifrance_id
WHERE  extract(year FROM c.date_acte)::smallint IN (SELECT annee FROM p76_salve)
  AND  (c.atome IS NULL OR e.statut <> 'posable')
GROUP  BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 5. Résolution : quel canton de 1999 porte chaque canton du décret ?
--
-- Le vote se fait sur les atomes, sans restriction de département, PUIS la
-- compatibilité de département est vérifiée. L'ordre compte : restreindre
-- d'abord écarterait la Corse de 1973 (`20` contre `2A`/`2B`) en silence,
-- et un filtre qui écarte en silence est le défaut le plus cher du dépôt.
-- ---------------------------------------------------------------------------
-- LE VOTE SE COMPTE SUR DES COMMUNES DISTINCTES, PAS SUR DES LIGNES. Une
-- commune citée par deux décrets de la même salve — ou lue à la fois par le
-- JO et par Légifrance — apparaît deux fois dans `p76_dit`. Comptée deux
-- fois, elle donnait au banc un taux de 333 % pour Aureilhan : un canton de
-- trois communes qui en « retrouvait » dix. Un taux supérieur à 100 % n'est
-- pas un bon score, c'est un défaut de dénombrement.
DROP TABLE IF EXISTS p76_uniq;
CREATE TABLE p76_uniq AS
SELECT DISTINCT dep_acte, canton_norme, atome, valid_from, valid_to
FROM   p76_dit;
CREATE INDEX p76_uniq_idx ON p76_uniq (dep_acte, canton_norme);

DROP TABLE IF EXISTS p76_lien;
CREATE TABLE p76_lien AS
WITH taille AS (
    SELECT dep_acte, canton_norme, valid_from, valid_to, count(*) AS communes
    FROM   p76_uniq GROUP BY 1,2,3,4
),
graphies AS (
    SELECT dep_acte, canton_norme,
           string_agg(DISTINCT canton, ' | ' ORDER BY canton) AS cantons_lus
    FROM   p76_dit GROUP BY 1,2
),
base99 AS (
    SELECT split_part(m.atom_id, '#', 1) AS atome, m.unit_id, u.dep
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
    WHERE  m.niveau = 'canton'
      AND  m.periode @> :'jalon_1999'::date
    GROUP  BY 1,2,3
),
-- LE VOTE SE COMPTE PAR PÉRIODE, PAS PAR CANTON. Un canton peut être cité par
-- les DEUX salves : il a alors deux lignes dans `taille`, une par période,
-- mais un vote agrégé sans la période additionnait les deux et rendait un taux
-- de 367 % pour Aureilhan — trois communes qui en « retrouvaient » onze. Même
-- symptôme que le comptage sur les lignes corrigé plus haut, autre cause :
-- ici, ce n'est pas la commune qui était comptée deux fois, c'est la DATE qui
-- avait disparu de la clé. Le § 5 ter refuse désormais tout taux > 100 %.
votes AS (
    SELECT d.dep_acte, d.canton_norme, d.valid_from, d.valid_to,
           b.unit_id, b.dep AS dep_1999, count(*) AS n
    FROM   p76_uniq d JOIN base99 b ON b.atome = d.atome
    GROUP  BY 1,2,3,4,5,6
),
meilleur AS (
    SELECT DISTINCT ON (dep_acte, canton_norme, valid_from, valid_to)
           dep_acte, canton_norme, valid_from, valid_to, unit_id, dep_1999, n
    FROM   votes
    ORDER  BY dep_acte, canton_norme, valid_from, valid_to, n DESC, unit_id
)
SELECT t.dep_acte, t.canton_norme, g.cantons_lus,
       t.valid_from, t.valid_to, t.communes,
       m.unit_id, m.dep_1999, coalesce(m.n, 0) AS partagees,
       CASE WHEN t.communes > 0
            THEN round(100.0 * coalesce(m.n, 0) / t.communes, 0) END AS taux,
       -- normalisation Corse : reprise telle quelle de `75`. Elle ne sert pas
       -- ici (aucun acte corse dans ces salves), et elle reste — une règle
       -- retirée parce qu'elle ne sert pas aujourd'hui est une règle qui
       -- manquera le jour où un décret corse entrera au registre.
       (CASE WHEN t.dep_acte  IN ('20','2A','2B') THEN 'CORSE' ELSE t.dep_acte  END)
     = (CASE WHEN m.dep_1999  IN ('20','2A','2B') THEN 'CORSE' ELSE m.dep_1999  END)
                                                                     AS dep_compatible,
       NULL::text AS verdict
FROM   taille t
LEFT   JOIN meilleur m USING (dep_acte, canton_norme, valid_from, valid_to)
LEFT   JOIN graphies g USING (dep_acte, canton_norme);

UPDATE p76_lien SET verdict = CASE
    WHEN communes < :mini                        THEN 'trop court'
    WHEN unit_id IS NULL                         THEN 'aucun canton de 1999 en commun'
    WHEN dep_compatible IS NOT TRUE              THEN 'département incompatible'
    WHEN partagees::numeric / communes >= :seuil THEN 'resolu'
    WHEN partagees::numeric / communes >= 0.5    THEN 'accord partiel'
    ELSE                                              'desaccord'
END;

-- Deux cantons du décret résolus vers la MÊME unité sur la MÊME période :
-- la résolution n'est plus injective, donc elle n'identifie plus rien. On
-- refuse les deux plutôt que d'en choisir un.
UPDATE p76_lien l SET verdict = 'collision'
 WHERE l.verdict = 'resolu'
   AND EXISTS (SELECT 1 FROM p76_lien k
                WHERE k.verdict = 'resolu'
                  AND k.unit_id = l.unit_id
                  AND k.valid_from = l.valid_from AND k.valid_to = l.valid_to
                  AND (k.dep_acte, k.canton_norme)
                      IS DISTINCT FROM (l.dep_acte, l.canton_norme));

CREATE INDEX p76_lien_idx ON p76_lien (dep_acte, canton_norme);

-- ---------------------------------------------------------------------------
-- 5 ter. LA BORNE DU TAUX — garde-fou, et non recette
--
-- `partagees` est un sous-ensemble de `communes` : le taux ne PEUT pas
-- dépasser 100 %. Il l'a fait deux fois, pour deux causes différentes — les
-- lignes comptées au lieu des communes, puis la période absente de la clé du
-- vote. Les deux fois, le résultat était cohérent et faux, et les deux fois le
-- dépassement était le seul signe visible.
--
-- Un dépassement fausse le seuil de 80 % DANS LE SENS PERMISSIF : il fait
-- passer des cantons que la règle aurait dû refuser. C'est la seule direction
-- où plus rien ne le signale ensuite. D'où un refus total, et non un tri.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 5 ter. taux supérieurs à 100 % (doit valoir 0 — la part ne peut pas'
\echo '   dépasser son tout ; si elle le fait, c''est le dénombrement qui ment)'
SELECT count(*) AS taux_impossibles FROM p76_lien WHERE taux > 100;

DO $$
DECLARE n integer; ex text;
BEGIN
    SELECT count(*), min(cantons_lus) INTO n, ex FROM p76_lien WHERE taux > 100;
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % canton(s) au taux supérieur à 100 %% (p. ex. %). '
          'Le dénombrement est faux, pas le score. Rien n''est posé.', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5 bis. LES COMMUNES DISPUTÉES — une contradiction dans la source
--
-- Une commune citée par DEUX cantons résolus sur la même période. Le modèle
-- l'interdit (`membership_non_chevauchant`), et il a raison : une commune
-- n'appartient qu'à un canton.
--
-- Trouvé au banc d'essai, sur les vraies compositions : 14163 est donnée à la
-- fois à Ouistreham-Riva-Bella et à Troarn par la salve de 1982. Ce peut être
-- une erreur d'OCR, une commune réellement partagée, ou deux décrets de la
-- même salve qui se succèdent sans que la lecture ait vu l'ordre.
--
-- ON ÉCARTE LA COMMUNE, PAS LES DEUX CANTONS. La contradiction porte sur
-- cette ligne-là ; les autres communes des deux cantons ne sont contestées
-- par personne. C'est le traitement que `59` réserve à ses 460
-- `atome_ambigu`, et le refus en bloc serait ici une punition collective.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p76_atome_dispute;
CREATE TABLE p76_atome_dispute AS
SELECT d.atome, d.valid_from, d.valid_to,
       min(d.dep_acte)                               AS dep_acte,
       count(DISTINCT (d.dep_acte, d.canton_norme))  AS n_cantons,
       string_agg(DISTINCT l.cantons_lus, ' | ' ORDER BY l.cantons_lus) AS cantons
FROM   p76_uniq d
JOIN   p76_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu'
GROUP  BY d.atome, d.valid_from, d.valid_to
HAVING count(DISTINCT l.unit_id) > 1;

\echo ''
\echo '-- 5 bis. communes réclamées par deux cantons sur la même période'
SELECT atome, dep_acte, n_cantons, cantons, valid_from
FROM   p76_atome_dispute ORDER BY dep_acte, atome;

\echo ''
\echo '   Elles ne sont pas posées, et les cantons qui les citent le sont'
\echo '   quand même : la contradiction porte sur la commune, pas sur eux.'

\echo ''
\echo '-- 5. résolution des cantons du décret vers la nomenclature'
SELECT verdict, count(*) AS cantons, sum(communes) AS communes
FROM   p76_lien GROUP BY verdict ORDER BY cantons DESC;

\echo ''
\echo '   le piège de la Corse (0 ligne attendue ici : aucun acte corse dans'
\echo '   ces salves — le recodage de 1976 concernait `75`, pas `76`)'
SELECT dep_acte, count(*) AS cantons,
       count(*) FILTER (WHERE verdict = 'resolu') AS resolus,
       min(dep_1999) AS dep_1999_min, max(dep_1999) AS dep_1999_max
FROM   p76_lien WHERE dep_acte IN ('20','2A','2B')
GROUP  BY dep_acte ORDER BY dep_acte;

-- ---------------------------------------------------------------------------
-- 6. Ce qui va être posé — et les deux garde-fous d'écriture
-- ---------------------------------------------------------------------------
-- UN RATTACHEMENT, PAS UNE LIGNE DE LECTURE. Le regroupement n'est pas
-- cosmétique : une même commune est souvent citée deux fois pour le même
-- canton — par deux décrets d'une même salve, ou par les deux extractions
-- (le JO OCRisé et Légifrance) qui se recouvrent sur 283 cantons. Sans lui,
-- l'insertion pose deux lignes identiques et `membership_non_chevauchant`
-- refuse la seconde, au milieu de l'écriture. Trouvé au banc d'essai sur
-- 02089, et c'est la deuxième fois que le dépôt paie ce défaut : `42` avait
-- déjà cru dédoublonner avec un `>` là où il fallait grouper.
DROP TABLE IF EXISTS p76_pose;
CREATE TABLE p76_pose AS
SELECT d.atome,
       l.unit_id,
       d.valid_from,
       d.valid_to,
       min(d.dep_acte)                                   AS dep_acte,
       string_agg(DISTINCT d.canton, ' | ')              AS canton,
       min(l.taux)                                       AS taux,
       min(l.communes)                                   AS communes,
       string_agg(DISTINCT d.provenance, '+')            AS provenance,
       count(DISTINCT d.url)                             AS n_actes,
       -- un seul acte de création suffit à lever l'incertitude de série
       bool_and(d.objet <> 'creation de cantons')        AS serie_inconnue
FROM   p76_dit d
JOIN   p76_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu'
  AND  NOT EXISTS (SELECT 1 FROM p76_atome_dispute x
                    WHERE x.atome = d.atome AND x.valid_from = d.valid_from)
  AND  NOT EXISTS (
         SELECT 1 FROM membership m
          WHERE m.atom_id = d.atome AND m.niveau = 'canton'
            AND m.periode && daterange(d.valid_from, d.valid_to, '[)'))
GROUP  BY d.atome, l.unit_id, d.valid_from, d.valid_to;

\echo ''
\echo '-- 6. à poser'
SELECT count(*)                AS rattachements,
       count(DISTINCT unit_id) AS cantons,
       count(DISTINCT atome)   AS atomes
FROM   p76_pose;

\echo ''
\echo '   atomes écartés parce que la place n''était pas libre'
\echo '   (attendu ici : ce que `75` a posé pour 1973 ou 1982 et qui court'
\echo '    encore, et la ligne unique de `cantons.sql § 38`. Un occupant'
\echo '    qui ne serait ni l''un ni l''autre est à regarder.)'
SELECT m.unit_id AS occupe_par, count(*) AS lignes, min(d.atome) AS un_exemple
FROM   p76_uniq d
JOIN   p76_lien l USING (dep_acte, canton_norme, valid_from, valid_to)
JOIN   membership m ON m.atom_id = d.atome AND m.niveau = 'canton'
                   AND m.periode && daterange(d.valid_from, d.valid_to, '[)')
WHERE  l.verdict = 'resolu'
GROUP  BY 1 ORDER BY lignes DESC LIMIT 10;

-- GARDE-FOU 1 : après le retrait des communes disputées, plus aucun atome ne
-- doit être réclamé deux fois sur des périodes qui se recouvrent.
-- `membership_non_chevauchant` lèverait l'erreur au milieu de l'écriture ; on
-- préfère refuser AVANT, en bloc, et savoir pourquoi.
--
-- Le § 5 bis retire les conflits ATTENDUS (deux cantons du décret). Ce qui
-- resterait ici serait d'une autre nature — un atome porté par deux lignes de
-- périodes différentes mais sécantes, donc un défaut de la convention de
-- bornes elle-même. C'est pour cela que le refus est ici total et non ligne à
-- ligne : si la convention se contredit, rien de ce qu'elle produit ne vaut.
\echo ''
\echo '   atomes réclamés par deux cantons sur des périodes qui se recouvrent'
\echo '   (doit valoir 0 après le § 5 bis — sinon la CONVENTION se contredit) :'
SELECT count(*) AS conflits
FROM   p76_pose a JOIN p76_pose b
       ON a.atome = b.atome
      AND (a.unit_id, a.valid_from, a.valid_to)
        < (b.unit_id, b.valid_from, b.valid_to)
      AND daterange(a.valid_from, a.valid_to, '[)')
       && daterange(b.valid_from, b.valid_to, '[)');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n
      FROM p76_pose a JOIN p76_pose b
           ON a.atome = b.atome
          AND (a.unit_id, a.valid_from, a.valid_to)
            < (b.unit_id, b.valid_from, b.valid_to)
          AND daterange(a.valid_from, a.valid_to, '[)')
           && daterange(b.valid_from, b.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % conflit(s) d''atome entre deux cantons. Rien n''est posé.', n;
    END IF;
END $$;

-- GARDE-FOU 2 : l'ordre de grandeur des communes disputées. Une poignée est
-- un bruit de lecture ; plusieurs dizaines diraient que la salve n'est pas
-- lue comme un ensemble ordonné, et le retrait ligne à ligne masquerait le
-- défaut au lieu de le montrer. Seuil posé avant la mesure, à 50.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM p76_atome_dispute;
    IF n > 50 THEN
        RAISE EXCEPTION
          'REFUS : % communes réclamées par deux cantons. Ce n''est plus du '
          'bruit de lecture — la salve est à relire avant d''être posée.', n;
    END IF;
END $$;

-- GARDE-FOU 3 : l'ordre de grandeur. Leçon de `42`, où trois requêtes bien
-- formées et absurdes n'ont été démasquées que par le nombre de lignes
-- qu'elles rendaient. Ces salves portent environ 1 240 lignes de composition ;
-- au-delà de 3 000 rattachements, la sélection a dérivé.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM p76_pose;
    IF n > 3000 THEN
        RAISE EXCEPTION
          'REFUS : % rattachements à poser, très au-delà des ~1 240 lignes de '
          'composition de ces salves. La sélection a dérivé.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. La pose, et la qualité attachée à chaque rattachement
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atome, unit_id, 'canton', valid_from, valid_to
    FROM   p76_pose
    RETURNING membership_id
)
INSERT INTO p76_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

DROP TABLE IF EXISTS p76_qualite;
CREATE TABLE p76_qualite AS
-- Un canton CRÉÉ entre en vigueur au scrutin qui l'élit : la série ne se pose
-- pas. Un canton MODIFIÉ dépend de la série de son département, que nous
-- n'avons pas. L'objet de l'acte est le seul discriminant disponible, et il
-- ne tranche que dans un sens — d'où `serie_inconnue` calculé au § 6.
SELECT m.membership_id,
       p.dep_acte,
       p.canton                              AS canton_decret,
       p.unit_id,
       p.taux,
       p.communes,
       p.provenance,                          -- 'jo' (OCR), 'legifrance', ou les deux
       p.n_actes,
       'scrutin_suivant'::text                AS convention,
       p.serie_inconnue,
       CASE WHEN p.serie_inconnue THEN 3 ELSE 0 END
                                              AS decalage_max_annees,
       (SELECT min(e.borne_haute_source) FROM acte_effet e
         WHERE e.dep = p.dep_acte AND e.date_effet = p.valid_from)
                                              AS borne_haute_source
FROM   membership m
JOIN   p76_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
JOIN   p76_pose  p ON p.atome = m.atom_id AND p.unit_id = m.unit_id
                  AND p.valid_from = m.valid_from;

CREATE INDEX p76_qualite_m_idx ON p76_qualite (membership_id);
CREATE INDEX p76_qualite_s_idx ON p76_qualite (serie_inconnue);

ANALYZE membership;
ANALYZE p76_qualite;

\echo ''
\echo '-- 7. posé'
SELECT count(*) AS rattachements FROM p76_trace WHERE quoi = 'membership';

\echo ''
\echo '   LA LIGNE À LIRE AVANT TOUTE AUTRE : la part des rattachements dont'
\echo '   la date de début peut être fausse de trois ans, faute de connaître'
\echo '   la série de renouvellement du département.'
\echo '   ATTENDU ICI : environ 94 %, contre 37 % dans `75`. Ces salves sont'
\echo '   faites de MODIFICATIONS et non de créations (9,1 % de « creation de'
\echo '   cantons » contre 63,8 %), et un canton modifié ne dit pas sa date.'
\echo '   La couverture ajoutée est réelle, et molle. Elle se lit avec'
\echo '   p76_qualite, jamais sans.'
SELECT serie_inconnue, decalage_max_annees, count(*) AS rattachements,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   p76_qualite GROUP BY 1,2 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 8. DIAGNOSTIC — ce que le jalon de 1968 dit des cantons résolus
--
-- Ce n'est PAS une recette : 1968 n'a pas servi à résoudre, et un désaccord
-- ici n'accuse personne. Il se lit à l'envers — un canton du décret dont la
-- meilleure correspondance en 1968 n'est pas celle de 1999 est très
-- probablement un canton CRÉÉ ou REDÉCOUPÉ par l'acte, c'est-à-dire
-- exactement ce que l'acte dit faire.
--
-- L'information utile est l'inverse : les cantons dont 1968 et 1999 désignent
-- la MÊME unité sont ceux dont l'identité est établie par deux sources qui
-- n'ont rien en commun — un décret OCRisé du JO et un recensement OCRisé.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p76_diag_1968;
CREATE TABLE p76_diag_1968 AS
WITH base68 AS (
    SELECT split_part(m.atom_id, '#', 1) AS atome, m.unit_id
    FROM   membership m
    WHERE  m.niveau = 'canton' AND m.periode @> :'jalon_1968'::date
    GROUP  BY 1,2
),
votes AS (
    SELECT d.dep_acte, d.canton_norme, d.valid_from, d.valid_to,
           b.unit_id, count(*) AS n
    FROM   p76_uniq d JOIN base68 b ON b.atome = d.atome
    GROUP  BY 1,2,3,4,5
),
meilleur AS (
    SELECT DISTINCT ON (dep_acte, canton_norme, valid_from, valid_to)
           dep_acte, canton_norme, valid_from, valid_to, unit_id, n
    FROM   votes
    ORDER  BY dep_acte, canton_norme, valid_from, valid_to, n DESC, unit_id
)
SELECT l.dep_acte, l.cantons_lus, l.valid_from, l.communes,
       l.unit_id AS unit_1999,
       m.unit_id AS unit_1968, coalesce(m.n, 0) AS partagees_1968
FROM   p76_lien l
LEFT   JOIN meilleur m USING (dep_acte, canton_norme, valid_from, valid_to)
WHERE  l.verdict = 'resolu';

\echo ''
\echo '-- 8. diagnostic : 1968 désigne-t-il la même unité que 1999 ?'
SELECT CASE
         WHEN unit_1968 IS NULL          THEN 'c - aucune commune retrouvée en 1968 (fascicule manquant, ou rappel de l''OCR)'
         WHEN unit_1968 = unit_1999      THEN 'a - même unité : identité confirmée par deux sources sans lien'
         ELSE                                 'b - unité différente : signature attendue d''une création ou d''un redécoupage'
       END      AS lecture,
       count(*) AS cantons
FROM   p76_diag_1968 GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 9. Ce qui n'a PAS été posé, et pourquoi
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 9. refusés, par motif'
SELECT verdict, count(*) AS cantons, sum(communes) AS communes
FROM   p76_lien WHERE verdict <> 'resolu'
GROUP  BY verdict ORDER BY cantons DESC;

\echo ''
\echo '   les désaccords et les collisions, en clair — ce sont les seuls'
\echo '   refus qui accusent une LECTURE plutôt qu''une nomenclature disparue'
SELECT dep_acte, cantons_lus, valid_from, communes, unit_id, partagees, taux, verdict
FROM   p76_lien
WHERE  verdict IN ('desaccord', 'collision', 'département incompatible')
ORDER  BY verdict, dep_acte, cantons_lus;

\echo ''
\echo '   Ces cantons-là restent absents. Règle de `60` : mieux vaut un canton'
\echo '   absent qu''un canton faux, puisqu''aucune recette interne ne saurait'
\echo '   distinguer le second d''un vrai.'

-- ---------------------------------------------------------------------------
-- 10. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10. recettes'

\echo ''
\echo '   a. aucun chevauchement introduit (la contrainte l''aurait refusé,'
\echo '      mais on le redit pour que la recette soit lisible sans elle) :'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id
      AND a.periode && b.periode
WHERE  a.niveau = 'canton';

\echo ''
\echo '   b. snapshot répond-il désormais à ces dates ?'
\echo '      (1968-06-01 : le jalon de 59 — inchangé)'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date)       AS rattachements,
       (SELECT count(DISTINCT m.unit_id) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date)       AS cantons
FROM   (VALUES ('1968-06-01'), ('1972-01-01'), ('1974-01-01'),
               ('1977-01-01'), ('1980-01-01'), ('1983-01-01'),
               ('1986-01-01'), ('1990-01-01'), ('1993-01-01'),
               ('1996-01-01'), ('1998-06-01')) v(d)
ORDER  BY 1;

\echo ''
\echo '      1968 est le jalon de `59`, inchangé. Les autres dates sont ce que'
\echo '      `75` et `76` apportent ENSEMBLE — ce fichier ne se lit pas seul.'

\echo ''
\echo '   c. couverture par département, au 1er janvier 1974 et 1983'
SELECT extract(year FROM p.valid_from) AS scrutin,
       count(DISTINCT p.dep_acte)      AS departements,
       count(DISTINCT p.unit_id)       AS cantons,
       count(*)                        AS rattachements
FROM   p76_pose p GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   d. aucune période vide ni inversée (doit valoir 0) :'
SELECT count(*) AS periodes_absurdes
FROM   p76_pose WHERE valid_from >= valid_to;

\echo ''
\echo '   e. aucun rattachement posé au-delà de la reprise de `24` (doit valoir 0) :'
SELECT count(*) AS deborde_1999
FROM   p76_qualite q JOIN membership m USING (membership_id)
WHERE  m.valid_to > :'fin_serie'::date;

\echo ''
\echo '   f. LA RECETTE QUI JUSTIFIE LA PAIRE : `75` et `76` couvrent-ils'
\echo '      ensemble tous les actes posables porteurs d''une composition ?'
\echo '      (le reste attendu : 1967, traité par `59` et `74` sur des dates'
\echo '       exactes, et les actes sans composition lue)'
SELECT count(DISTINCT a.legifrance_id)                                AS actes_posables_avec_composition,
       count(DISTINCT a.legifrance_id) FILTER (
         WHERE extract(year FROM c.date_acte) IN (1973, 1982))        AS pris_par_75,
       count(DISTINCT a.legifrance_id) FILTER (
         WHERE extract(year FROM c.date_acte)::smallint
               IN (SELECT annee FROM p76_salve))                      AS pris_par_76,
       count(DISTINCT a.legifrance_id) FILTER (
         WHERE extract(year FROM c.date_acte) = 1967)                 AS laisses_a_1967
FROM   acte_cantonal a
JOIN   acte_effet e   ON e.legifrance_id = a.legifrance_id AND e.statut = 'posable'
JOIN   acte_composition c ON c.url = a.url;

\echo ''
\echo '   g. cohérence de la table de qualité (doit valoir 0) :'
SELECT count(*) AS traces_sans_qualite
FROM   p76_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p76_qualite q
                    WHERE q.membership_id = t.cle::bigint);

-- ---------------------------------------------------------------------------
-- 11. CE QUI SÉPARE LA SALVE DE 1999 — pourquoi la résolution échoue
--
-- Ajouté le 28 août 2026 après lecture du JO, et c'est une leçon d'ensemble.
--
-- La collision « Laval - Nord-Ouest / Laval - Sud-Ouest » (53) n'était pas une
-- erreur de lecture. Le décret du 17 juillet 1973 crée quatre cantons à Laval,
-- chacun avec trois communes rurales et une portion de ville. **Le décret du
-- 24 décembre 1984 remplace Laval-Nord-Ouest, Laval-Sud-Ouest et Laval-Est par
-- quatre cantons définis uniquement par des portions de la ville** : les
-- communes rurales sont parties ailleurs. En 1999, elles se retrouvent
-- ensemble, et les deux cantons de 1973 votent donc pour la même unité.
--
-- Le refus est juste. Mais le motif inscrit — « la résolution n'est plus
-- injective » — décrit le symptôme et non la cause. La cause est qu'UN ACTE
-- EST PASSÉ ENTRE LES DEUX DATES, et le registre le sait déjà.
--
-- D'où ce diagnostic : la résolution contre 1999 doit se dégrader à mesure que
-- des actes s'intercalent. Si la statistique le montre, alors les refus ne
-- sont pas du bruit — ils ont une cause nommée et datée, et `76` saura où la
-- résolution contre 1999 n'est pas le bon juge.
--
-- Lecture seule ; ne change rien à ce qui a été posé.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p76_intercale;
CREATE TABLE p76_intercale AS
SELECT l.dep_acte, l.cantons_lus, l.valid_from, l.communes, l.taux, l.verdict,
       (SELECT count(*) FROM acte_cantonal a
         WHERE a.dep = l.dep_acte
           AND a.date_signature >  l.valid_from
           AND a.date_signature <  :'fin_serie'::date) AS actes_intercales
FROM   p76_lien l;

\echo ''
\echo '-- 11. la résolution contre 1999 se dégrade-t-elle quand un acte'
\echo '   s''intercale entre la salve et 1999 ?'
SELECT CASE WHEN actes_intercales = 0 THEN 'a - aucun acte intercalé'
            WHEN actes_intercales <= 2 THEN 'b - 1 ou 2 actes'
            ELSE                            'c - 3 actes ou plus'
       END                                                        AS intervalle,
       count(*)                                                   AS cantons,
       count(*) FILTER (WHERE verdict = 'resolu')                 AS resolus,
       round(100.0 * count(*) FILTER (WHERE verdict = 'resolu')
             / nullif(count(*), 0), 1)                            AS pct_resolus,
       count(*) FILTER (WHERE verdict = 'accord partiel')         AS partiels,
       count(*) FILTER (WHERE verdict IN ('desaccord','collision')) AS pires
FROM   p76_intercale GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   MÊME LECTURE QUE DANS `75`, ET C''EST ICI QU''ELLE SE VÉRIFIE.'
\echo '   Ces salves sont pour la plupart PLUS PROCHES de 1999 que celles de'
\echo '   1973 : si l''explication tient, la ligne « a » doit y être meilleure'
\echo '   que les 63,6 % mesurés par `75`. Le gradient a-t-il la même pente ?'
\echo '   S''il l''a, les refus des deux fichiers ont une seule et même cause,'
\echo '   et elle est datée.'

\echo ''
\echo '   les départements où le plus de cantons échouent avec le plus d''actes'
\echo '   intercalés. Ils ne seront pas rattrapés par une salve de plus : il'
\echo '   faudrait, pour eux, un jalon intermédiaire — un recensement, ou la'
\echo '   composition d''un acte que le registre ignore encore.'
SELECT dep_acte, count(*) AS cantons,
       count(*) FILTER (WHERE verdict <> 'resolu') AS refuses,
       max(actes_intercales)                       AS actes_intercales
FROM   p76_intercale
GROUP  BY dep_acte
HAVING count(*) FILTER (WHERE verdict <> 'resolu') > 0
ORDER  BY refuses DESC, actes_intercales DESC
LIMIT  12;

\echo ''
\echo '============================================================'
\echo ' Les salves restantes sont posées — même convention, et elle'
\echo ' est écrite dans p76_qualite ligne à ligne, comme dans p75.'
\echo ''
\echo ' Avec `75`, toutes les salves posables sont en base — sauf'
\echo ' 1967, qui n''en avait pas besoin. Suite : `77`, les cinq'
\echo ' transferts isolés de commune, que `73` § 5 simule déjà.'
\echo '============================================================'
-- fin du § 76
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 77 — ancien 77_transferts_dates.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e77
-- ============================================================================
-- histgis — cantons.sql § 77 : les changements de canton datés au jour
--
--   psql -d histgis -1 -v etape=77 -f sql/cantons.sql
--   (à lancer depuis la RACINE du dépôt : le \copy est relatif au répertoire
--    de lancement)
--
-- CE QUE CE FICHIER POSE, ET POURQUOI IL EST DIFFÉRENT DES DEUX PRÉCÉDENTS
-- =======================================================================
-- `75` et `76` posent des COMPOSITIONS de cantons sur une convention de date.
-- Ici, ce sont des mouvements de commune, et **la date est un fait**.
--
-- Le fichier historique du COG 1999 — `Corhistoriq1999.txt`, modalité 43,
-- « changement de canton » — porte 66 mouvements avec, pour chacun, la date de
-- l'acte, celle de sa publication et **sa date d'effet**, plus le canton
-- d'arrivée codé. C'est `cantons/transferts_insee.py` qui l'en extrait.
--
-- Le dépôt connaissait ce fichier depuis le 9 août et en avait tiré la
-- conclusion juste — il ne contient que 66 changements, tous postérieurs à
-- 1995, donc aucune reconstitution de 1943-1995 n'est possible par là. Ce qui
-- avait échappé, c'est qu'il répondait à une AUTRE question :
--
--     une source trop pauvre pour combler un trou peut être exactement
--     assez riche pour dater ce qu'on a déjà.
--
-- `73` § 5 attendait depuis le 28 août « qu'il ne manque que la convention »
-- pour cinq transferts. Il n'en manquait pas : il manquait de regarder.
--
-- CE QUE LES DATES DISENT, ET QUI CONFIRME `75` AU LIEU DE LE DÉMENTIR
-- ===================================================================
--     Saint-Denis-des-Puits, Villebon (28)
--         décret du 10 avril 1995, JO du 15, EFFET LE 16 — le lendemain.
--     Saint-Alban-de-Roche (38) et soixante autres
--         décret du 26 février 1997, JO du 27, EFFET LE 1er AVRIL 1998.
--
-- Aucune des deux n'est le premier tour du renouvellement, qui est la
-- convention de `75` et `76`. On pourrait y lire un démenti ; c'est
-- l'inverse, et la raison tient à la nature des actes :
--
--   * un REDÉCOUPAGE crée ou modifie des cantons. La carte doit exister au
--     scrutin QUI ÉLIT, donc au premier tour — convention de `75`.
--   * un simple RATTACHEMENT de commune ne demande aucune élection. Il prend
--     effet quand l'acte le dit : le lendemain de sa publication en 1995, à
--     l'installation du nouveau conseil (1er avril 1998, après le second tour
--     du 22 mars) pour la salve de 1997 — dont le décret annonçait justement
--     l'effet « pour le prochain renouvellement des conseils généraux ».
--
-- **Deux règles différentes parce que les actes sont de nature différente**,
-- et non parce que l'une aurait été mal choisie. C'est le premier élément
-- extérieur qui vienne éclairer la convention de `75` depuis qu'elle est posée.
--
-- LES DEUX QUI RESTENT SANS FAIT
-- ==============================
-- Laprade (11) et Vasselin (38), janvier 1993, connus par Légifrance seul : le
-- fichier de l'INSEE ne répertorie les changements de canton que depuis 1994.
-- Ils sont posés **au lendemain de la publication au JO**, qui est ce que
-- l'INSEE enregistre pour les deux cas de 1995 — la meilleure estimation
-- disponible, et une convention, marquée comme telle dans `p77_qualite`.
-- L'incertitude est BORNÉE et inscrite : au pire, l'effet a été différé au
-- renouvellement du 20 mars 1994, soit quatorze mois.
--
-- DEUX SOURCES DOIVENT DIRE LA MÊME CHOSE
-- =======================================
-- Le canton d'arrivée est codé par l'INSEE (`dep || CT`). On ne le croit pas
-- sur parole : le § 3 vérifie que **le COG de 1999 place bien la commune dans
-- cette unité**, par `24`. Les deux viennent de l'INSEE mais pas du même
-- fichier ni du même travail, et surtout la seconde est déjà en base et sert
-- ailleurs. Un désaccord est refusé et listé.
--
-- Contrôle croisé gratuit : trois de ces mouvements sont aussi connus par le
-- texte des décrets (`acte_transfert`, via Légifrance). Le § 6 c compare les
-- deux lectures — canton d'arrivée nommé d'un côté, codé de l'autre.
--
-- CE QUI SERA ÉCARTÉ, ET CE QUE CELA VOUDRA DIRE
-- ==============================================
-- Beaucoup de ces communes sont déjà rattachées par `76` : la salve de 1997
-- qu'il a posée est la même que celle qui produit 61 de ces 66 mouvements. Un
-- transfert dont la place n'est pas libre n'est donc pas un échec — c'est le
-- signe que la composition du canton d'arrivée, elle, était déjà lue. Le § 4
-- les compte à part.
--
-- REJOUABLE
-- =========
-- Tout ce qui est écrit est tracé dans `p77_trace`, et le § 2 défait le
-- passage précédent AVANT de juger quoi que ce soit.
--
-- Prérequis : `cantons.sql § 72`, `cantons.sql § 24`,
--             `cantons.sql § 75` (pour `scrutin_cantonal`),
--             et `cantons/transferts_insee.py` pour le CSV.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- fin_serie : la date où `cantons.sql § 24` reprend la main.
\set fin_serie  '1999-01-01'
\set jalon_1999 '1999-06-01'

\echo ''
\echo '============================================================'
\echo ' TRANSFERTS DE COMMUNE — la date est un fait, pas une règle'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_transfert') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 72 d''abord.';
    END IF;
    IF to_regclass('histgis.scrutin_cantonal') IS NULL THEN
        RAISE EXCEPTION
          'PRÉREQUIS : `scrutin_cantonal` est posée par sql/75. Le jouer d''abord.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> DATE '1999-06-01') THEN
        RAISE EXCEPTION 'PRÉREQUIS : les cantons de 1999 ne sont pas en base (sql/24).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les mouvements datés par l'INSEE
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS transfert_insee;
CREATE TABLE transfert_insee (
    dep            text NOT NULL,
    insee          text NOT NULL,
    commune        text,
    canton_arrivee text NOT NULL,   -- unit_id, 'DDNN'
    date_acte      date,
    date_jo        date,
    date_effet     date NOT NULL,
    atome          text
);

\copy transfert_insee (dep, insee, commune, canton_arrivee, date_acte, date_jo, date_effet) FROM 'cantons/transferts_insee.csv' WITH (FORMAT csv, HEADER true)

-- même mécanique que `72` § 4 : `cm_atome` est une UNION ALL, on prend
-- l'atome par sous-requête pour ne pas dupliquer les lignes en silence
UPDATE transfert_insee t
   SET atome = (SELECT min(x.atom_id) FROM cm_atome x WHERE x.code = t.insee);

\echo ''
\echo '-- 1. changements de canton datés par le COG 1999 (modalité 43)'
SELECT count(*)                                AS mouvements,
       count(DISTINCT insee)                   AS communes,
       count(DISTINCT canton_arrivee)          AS cantons_arrivee,
       count(DISTINCT dep)                     AS departements,
       count(*) FILTER (WHERE atome IS NULL)   AS sans_atome
FROM   transfert_insee;

\echo ''
\echo '   par date d''effet — trois dates, et aucune n''est un premier tour'
SELECT date_effet, count(*) AS communes,
       string_agg(DISTINCT dep, ' ' ORDER BY dep) AS departements
FROM   transfert_insee GROUP BY date_effet ORDER BY date_effet;

-- ---------------------------------------------------------------------------
-- 2. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p77_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p77_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p77_trace;

\echo ''
\echo '-- 2. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 3. Les candidats : ce que l'INSEE date, plus ce que Légifrance seul connaît
--
-- `origine` dit d'où vient la DATE, et c'est la seule chose qui distingue les
-- deux lots :
--   'insee'      la date d'effet est écrite dans le fichier historique — un fait
--   'convention' le lendemain de la publication au JO, faute de mieux
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p77_candidat;
CREATE TABLE p77_candidat AS
SELECT t.insee,
       t.commune,
       t.dep,
       t.atome,
       t.canton_arrivee                        AS unit_id,
       t.date_effet                            AS valid_from,
       'insee'::text                           AS origine,
       NULL::date                              AS incertitude_jusqu_au,
       NULL::text                              AS canton_dest_nomme
FROM   transfert_insee t

UNION ALL

-- Les mouvements que Légifrance donne et que l'INSEE ignore : antérieurs à
-- 1994, hors de portée de son fichier historique. Le canton d'arrivée y est
-- NOMMÉ et non codé — on le résout par le COG de 1999, ce qui revient à dire
-- que la base doit y placer la commune. C'est faible, et c'est déclaré.
SELECT a.insee,
       a.commune,
       a.dep,
       a.atome,
       (SELECT m.unit_id FROM membership m
         WHERE m.atom_id = a.atome AND m.niveau = 'canton'
           AND m.periode @> :'jalon_1999'::date LIMIT 1)   AS unit_id,
       -- Lendemain de la publication : c'est ce que l'INSEE enregistre pour
       -- les deux mouvements de 1995, seul patron disponible.
       --
       -- `date_publication` est VIDE pour ces deux actes de 1993 — le
       -- moissonnage de Légifrance ne l'a pas rendue. On retombe alors sur le
       -- lendemain de la SIGNATURE, qui la précède de un à trois jours. Sans
       -- ce repli, `valid_from` restait NULL et la ligne partait en écriture
       -- avec une date vide ; le banc ne l'a pas vu, ses deux atomes n'étant
       -- pas résolus.
       coalesce((SELECT min(c.date_publication) FROM acte_cantonal c
                  WHERE c.url = a.url),
                a.date_acte) + 1                           AS valid_from,
       'convention'::text                                  AS origine,
       -- borne de l'incertitude : au pire l'effet a été différé au
       -- renouvellement suivant, comme pour la salve de 1997
       (SELECT min(s.tour1) FROM scrutin_cantonal s
         WHERE s.tour1 > a.date_acte)                      AS incertitude_jusqu_au,
       a.canton_dest                                       AS canton_dest_nomme
FROM   acte_transfert a
WHERE  NOT EXISTS (SELECT 1 FROM transfert_insee t WHERE t.insee = a.insee);

-- ---------------------------------------------------------------------------
-- 3 bis. UN MOUVEMENT PAR COMMUNE ET PAR CANTON D'ARRIVÉE
--
-- Trouvé par le garde-fou du § 5, qui a refusé de poser : deux communes
-- figurent DEUX FOIS dans le fichier de l'INSEE — Maxéville et
-- Villers-lès-Nancy, le 1er avril 1998 puis le 13 novembre 1998, **vers le
-- même canton les deux fois**.
--
-- Ce n'est donc pas un double déplacement mais une seconde écriture du même
-- fait : le décret de 1997 les avait déplacées, un acte de novembre 1998 le
-- redit — probablement un rectificatif, la troisième commune du lot (Laxou)
-- n'ayant, elle, qu'une seule ligne.
--
-- On garde la PREMIÈRE date d'effet : la commune est dans ce canton à partir
-- de là, et l'écriture postérieure ne l'en sort pas. `n_actes` conserve la
-- trace du doublon plutôt que de l'effacer.
--
-- Le cas d'un vrai double déplacement — deux cantons d'arrivée différents —
-- n'existe pas dans ces données, mais le § 5 le traite quand même : les
-- périodes s'enchaînent, chacune s'arrêtant au mouvement suivant. Une règle
-- écrite pour un cas absent aujourd'hui est une règle qui ne manquera pas
-- demain.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p77_mouvement;
CREATE TABLE p77_mouvement AS
SELECT insee, dep, atome, unit_id,
       min(valid_from)                        AS valid_from,
       min(commune)                           AS commune,
       min(origine)                           AS origine,
       min(incertitude_jusqu_au)              AS incertitude_jusqu_au,
       min(canton_dest_nomme)                 AS canton_dest_nomme,
       count(*)                               AS n_actes
FROM   p77_candidat
GROUP  BY insee, dep, atome, unit_id;

\echo ''
\echo '-- 3 bis. mouvements écrits deux fois par la source (même canton)'
SELECT insee, commune, dep, unit_id, valid_from, n_actes
FROM   p77_mouvement WHERE n_actes > 1 ORDER BY insee;

\echo ''
\echo '   communes déplacées vers PLUSIEURS cantons — une vraie chronologie,'
\echo '   dont les périodes devront s''enchaîner (0 attendu dans ces données) :'
SELECT count(*) AS communes
FROM   (SELECT atome FROM p77_mouvement WHERE atome IS NOT NULL
         GROUP BY atome HAVING count(DISTINCT unit_id) > 1) q;

\echo ''
\echo '-- 3. candidats, par origine de la DATE'
SELECT origine, count(*) AS mouvements,
       min(valid_from) AS du, max(valid_from) AS au,
       count(*) FILTER (WHERE unit_id IS NULL) AS sans_canton_arrivee,
       count(*) FILTER (WHERE atome IS NULL)   AS sans_atome
FROM   p77_candidat GROUP BY origine ORDER BY origine;

\echo ''
\echo '   les mouvements sous convention, en clair (il ne doit y en avoir que'
\echo '   deux : janvier 1993, hors de portée du fichier de l''INSEE)'
SELECT insee, commune, dep, unit_id, canton_dest_nomme,
       valid_from, incertitude_jusqu_au
FROM   p77_candidat WHERE origine = 'convention' ORDER BY insee;

-- ---------------------------------------------------------------------------
-- 4. Le verdict — et la seconde source qui doit confirmer la première
--
-- Le canton d'arrivée vient d'un fichier ; le COG de 1999 posé par `24` vient
-- d'un autre. Ils doivent désigner la même unité. Ce n'est pas une tautologie :
-- `24` a été construit sans jamais lire `Corhistoriq1999.txt`.
--
-- Un désaccord ne serait pas forcément une erreur — quatre ans séparent 1995
-- de 1999, la commune a pu rebouger — mais il rend le rattachement
-- indéfendable, et on ne pose pas ce qu'on ne peut pas défendre.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p77_lien;
CREATE TABLE p77_lien AS
SELECT c.*,
       (SELECT m.unit_id FROM membership m
         WHERE m.atom_id = c.atome AND m.niveau = 'canton'
           AND m.periode @> :'jalon_1999'::date LIMIT 1)   AS unit_1999,
       EXISTS (SELECT 1 FROM unit u
                WHERE u.unit_id = c.unit_id AND u.niveau = 'canton') AS unit_connue,
       EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = c.atome AND m.niveau = 'canton'
                  AND m.periode && daterange(c.valid_from,
                                             :'fin_serie'::date, '[)')) AS place_prise,
       NULL::text AS verdict
FROM   p77_mouvement c;

UPDATE p77_lien SET verdict = CASE
    WHEN atome IS NULL                       THEN 'commune sans atome'
    WHEN valid_from IS NULL                  THEN 'sans date d''effet ni de publication'
    WHEN unit_id IS NULL                     THEN 'canton d''arrivée inconnu'
    WHEN NOT unit_connue                     THEN 'unité absente de la nomenclature'
    WHEN unit_1999 IS DISTINCT FROM unit_id  THEN 'le COG 1999 dit un autre canton'
    WHEN valid_from >= :'fin_serie'::date    THEN 'effet postérieur à la fin de série'
    WHEN place_prise                         THEN 'place déjà occupée'
    ELSE                                          'posable'
END;

\echo ''
\echo '-- 4. verdict'
SELECT verdict, count(*) AS mouvements,
       count(*) FILTER (WHERE origine = 'insee')      AS dont_datés_par_l_insee,
       count(*) FILTER (WHERE origine = 'convention') AS dont_sous_convention
FROM   p77_lien GROUP BY verdict ORDER BY mouvements DESC;

\echo ''
\echo '   « place déjà occupée » N''EST PAS UN ÉCHEC : c''est le signe que la'
\echo '   composition du canton d''arrivée était déjà lue, le plus souvent par'
\echo '   `76` — la salve de 1997 qu''il pose est celle qui produit 61 de ces'
\echo '   66 mouvements. Qui occupe la place :'
SELECT m.unit_id AS occupe_par, count(*) AS mouvements,
       min(l.commune) AS un_exemple,
       min(m.valid_from) AS depuis
FROM   p77_lien l
JOIN   membership m ON m.atom_id = l.atome AND m.niveau = 'canton'
                   AND m.periode && daterange(l.valid_from, :'fin_serie'::date, '[)')
WHERE  l.verdict = 'place déjà occupée'
GROUP  BY 1 ORDER BY mouvements DESC LIMIT 12;

\echo ''
\echo '   les désaccords entre le fichier historique et le COG de 1999 —'
\echo '   à regarder un par un, ils accusent une lecture'
SELECT insee, commune, dep, unit_id AS dit_par_l_insee, unit_1999 AS dit_par_le_cog,
       valid_from
FROM   p77_lien WHERE verdict = 'le COG 1999 dit un autre canton' ORDER BY insee;

-- ---------------------------------------------------------------------------
-- 5. La pose
-- ---------------------------------------------------------------------------
-- Les périodes S'ENCHAÎNENT : un mouvement vaut jusqu'au suivant de la même
-- commune, et à défaut jusqu'à la reprise de `24`. C'est la seule façon de
-- poser une commune qui change deux fois de canton sans que la contrainte
-- `membership_non_chevauchant` s'y oppose — et sans inventer de bornes.
DROP TABLE IF EXISTS p77_pose;
CREATE TABLE p77_pose AS
SELECT atome, unit_id, valid_from,
       coalesce(lead(valid_from) OVER (PARTITION BY atome ORDER BY valid_from),
                :'fin_serie'::date)            AS valid_to,
       insee, commune, dep, origine, incertitude_jusqu_au, n_actes
FROM   p77_lien WHERE verdict = 'posable';

-- une période vide n'a pas de sens : elle naîtrait de deux mouvements le même
-- jour vers deux cantons différents, ce qui serait une contradiction
DELETE FROM p77_pose WHERE valid_from >= valid_to;

-- GARDE-FOU 1 : après enchaînement, deux mouvements d'une même commune ne
-- doivent plus se recouvrir. Le garde-fou ne porte plus sur la RÉPÉTITION —
-- une commune a le droit de bouger deux fois — mais sur le CHEVAUCHEMENT, qui
-- seul est impossible.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n
      FROM p77_pose a JOIN p77_pose b
           ON a.atome = b.atome AND a.valid_from < b.valid_from
          AND daterange(a.valid_from, a.valid_to, '[)')
           && daterange(b.valid_from, b.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % recouvrement(s) après enchaînement. Rien n''est posé.', n;
    END IF;
END $$;

-- GARDE-FOU 2 : l'ordre de grandeur. 66 mouvements datés plus 2 sous
-- convention ; au-delà de 100 rattachements, la sélection a dérivé.
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM p77_pose;
    IF n > 100 THEN
        RAISE EXCEPTION
          'REFUS : % rattachements à poser, très au-delà des 68 mouvements '
          'connus. La sélection a dérivé.', n;
    END IF;
END $$;

\echo ''
\echo '-- 5. à poser'
SELECT count(*) AS rattachements, count(DISTINCT unit_id) AS cantons,
       min(valid_from) AS du, max(valid_from) AS au
FROM   p77_pose;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atome, unit_id, 'canton', valid_from, valid_to FROM p77_pose
    RETURNING membership_id
)
INSERT INTO p77_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

DROP TABLE IF EXISTS p77_qualite;
CREATE TABLE p77_qualite AS
SELECT m.membership_id,
       p.insee, p.commune, p.dep, p.unit_id,
       p.origine,                        -- 'insee' = la date est un fait
       (p.origine <> 'insee')            AS date_conventionnelle,
       p.incertitude_jusqu_au            -- borne haute de l'erreur possible
FROM   membership m
JOIN   p77_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
JOIN   p77_pose  p ON p.atome = m.atom_id AND p.unit_id = m.unit_id
                  AND p.valid_from = m.valid_from;

CREATE INDEX p77_qualite_m_idx ON p77_qualite (membership_id);

ANALYZE membership;
ANALYZE p77_qualite;

\echo ''
\echo '-- 5 bis. posé, par origine de la date'
SELECT origine, count(*) AS rattachements,
       count(*) FILTER (WHERE date_conventionnelle) AS dont_conventionnelles
FROM   p77_qualite GROUP BY origine ORDER BY origine;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. recettes'

\echo ''
\echo '   a. aucun chevauchement introduit (doit valoir 0) :'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode
WHERE  a.niveau = 'canton';

\echo ''
\echo '   b. aucun rattachement au-delà de la reprise de `24` (doit valoir 0) :'
SELECT count(*) AS deborde_1999
FROM   p77_qualite q JOIN membership m USING (membership_id)
WHERE  m.valid_to > :'fin_serie'::date;

\echo ''
\echo '   c. CONTRÔLE CROISÉ — trois de ces mouvements sont aussi connus par le'
\echo '      TEXTE des décrets (Légifrance), qui nomme le canton d''arrivée là'
\echo '      où l''INSEE le code. Les deux lectures se recoupent-elles ?'
-- Le nom se lit dans `unit_version` À LA DATE, par `unit_nom()`, et non dans
-- `unit.nom` — qui est documenté comme « dernier nom connu (dénormalisé,
-- confort) » et porte souvent celui de 1870-1940. Le premier passage sur la
-- vraie base a montré l'écart : pour `3804`, `unit.nom` dit « Bourgoin » quand
-- le décret et le COG disent « Bourgoin-Jallieu - Sud ». Le canton est le bon,
-- c'est le champ lu qui ne l'était pas.
SELECT a.commune,
       a.canton_dest                                  AS nommé_par_le_décret,
       t.canton_arrivee                               AS codé_par_l_insee,
       unit_nom(t.canton_arrivee, t.date_effet)       AS nom_à_la_date,
       u.nom                                          AS nom_dénormalisé,
       t.date_effet
FROM   acte_transfert a
JOIN   transfert_insee t ON t.insee = a.insee
LEFT   JOIN unit u ON u.unit_id = t.canton_arrivee AND u.niveau = 'canton'
ORDER  BY a.insee;

\echo ''
\echo '   d. snapshot aux dates que ce fichier touche'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements,
       (SELECT count(DISTINCT m.unit_id) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS cantons
FROM   (VALUES ('1993-06-01'), ('1995-06-01'), ('1998-06-01'), ('1998-12-01')) v(d)
ORDER  BY 1;

\echo ''
\echo '   e. cohérence de la table de qualité (doit valoir 0) :'
SELECT count(*) AS traces_sans_qualite
FROM   p77_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p77_qualite q
                    WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '============================================================'
\echo ' Les transferts sont posés. Pour la première fois dans ce'
\echo ' chantier, la date de début vient de la source elle-même —'
\echo ' sauf pour deux mouvements de 1993, marqués comme tels dans'
\echo ' p77_qualite, et dont l''erreur possible est bornée.'
\echo '============================================================'
-- fin du § 77
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 134 — ancien 134_correctifs_04_07_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e134
-- ============================================================================
-- histgis — cantons.sql § 134 : trois trous signalés par Adrien le
--           25 octobre 2026
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=134 -f sql/cantons.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=134 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=134 -f sql/cantons.sql
--
-- 1. ALPES-DE-HAUTE-PROVENCE, 1973-1988. Les cantons d'Allos, de Saint-Paul
--    et de Senez s'arrêtaient au 1973-09-23 (premier tour qui suit le décret
--    n° 73-714, qui ne les nomme pas), et leurs communes reparaissaient au
--    1988-09-25 dans Colmars, Barcelonnette, Barrême et Mézel : quinze ans sans
--    canton NI circonscription, donc absentes de la carte. Relus dans l'OCR :
--      n° 73-714 du 23 juillet 1973, `jorf_txt/JORF_19730725_171_col.txt` :
--        Saint-Martin-les-Eaux au canton de Manosque-Nord (art. 3) ;
--      n° 85-127 du 29 janvier 1985, `jorf_txt/JORF_19850130_25_col.txt` :
--        Allos rattachée à Colmars, « qui prend la dénomination
--        d'Allos-Colmars » ; canton d'Allos supprimé (art. 1er) ;
--        Saint-Martin-les-Eaux reste à Manosque-Nord (art. 3) ;
--      n° 86-251 du 20 février 1986, `jorf_txt/JORF_19860226_48_col.txt` :
--        Larche, Meyronnes, Saint-Paul à Barcelonnette ; Blieux et Senez à
--        Barrême, Majastres à Mézel ; cantons de Saint-Paul et de Senez
--        supprimés. Pas de cantonales avant celles du 25 septembre 1988 : la
--        base fait jouer la suppression au premier tour qui suit.
--      n° 88-514 du 5 mai 1988, `jorf_txt/JORF_19880506_106_col.txt`
--        l. 2586 : 86-251 est RETIRÉ, « les cantons de Senez et de Saint-Paul
--        […] sont maintenus en l'état » ;
--      n° 88-891 du 24 août 1988, `jorf_txt/JORF_19880825_198_col.txt`
--        l. 2160 : la même suppression, refaite à l'identique (art. 1er et 2).
--    Lus le 29 novembre 2026 : la borne du 1988-09-25 tient, mais elle vient
--    de 88-891 et non de 86-251, qui n'a jamais joué.
--    Saint-Martin-les-Eaux est réunie à Manosque du 1975-01-01 au 1980-06-12
--    (COG) : rien pendant ce temps-là, comme toute commune absorbée.
--    Les circonscriptions suivent celles de 1958 jusqu'au 1986-11-24.
--    Marcoux (Digne, puis Digne-Est par 73-714 art. 1er) : même canton aux
--    deux bouts, trou de 1955 à 1973 comblé.
--
-- 2. ARDÈCHE, Vesseaux : au canton d'Aubenas jusqu'au jalon de 1954, à celui
--    de Vals-les-Bains dès 1973 ; rien entre les deux, et aucune
--    circonscription de 1955 à 1986. Comblé par le bout gauche (Aubenas,
--    dont les seize autres atomes sont dans la 3e de 1958) puis par la 3e
--    jusqu'en 1986, comme les sept atomes de Vals-les-Bains.
--
-- 3. LA PETITE COURONNE EN 1967. Six communes de l'ancienne Seine-et-Oise
--    (Le Raincy, Saint-Cloud, Sèvres, Chennevières, Juvisy, Argenteuil-atome
--    95014) passaient dans les cantons des nouveaux départements dès le
--    1967-09-24 (cantonales des 92 à 95), avec un trou de circonscription
--    jusqu'au 1968-01-01 : la carte du 1er décembre 1967 dessinait les 92, 93,
--    94 avec une ou deux communes, sans circonscription. Le reste de la petite
--    couronne bascule au 1968-01-01 (`125`, `127`) : ces six-là aussi. Bornes
--    déplacées en place, anciennes valeurs dans la trace.
--
-- Réversible : `p134_trace`. Rejouable. Après `133`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p134_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p134_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM p134_trace t
                WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text);
-- bornes rendues : d'abord celles qu'on avait allongées, puis les raccourcies
UPDATE membership m SET valid_to = t.ancien_to
  FROM p134_trace t WHERE t.quoi = 'allonge' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = t.ancien_from
  FROM p134_trace t WHERE t.quoi = 'raccourci' AND t.cle = m.membership_id::text;
DELETE FROM p134_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t134_lu;
CREATE TEMP TABLE t134_lu (atom_id text, niveau text, unit_id text, du date, au date, fonde text);
INSERT INTO t134_lu VALUES
-- 1. Alpes-de-Haute-Provence
('18753','canton','0424','1973-09-23','1988-09-25','Larche : canton de Saint-Paul jusqu''à 86-251'),
('21865','canton','0424','1973-09-23','1988-09-25','Meyronnes : canton de Saint-Paul jusqu''à 86-251'),
('33979','canton','0424','1973-09-23','1988-09-25','Saint-Paul : canton de Saint-Paul jusqu''à 86-251'),
('4529', 'canton','0425','1973-09-23','1988-09-25','Blieux : canton de Senez jusqu''à 86-251'),
('35979','canton','0425','1973-09-23','1988-09-25','Senez : canton de Senez jusqu''à 86-251'),
('20747','canton','0425','1973-09-23','1988-09-25','Majastres : canton de Senez jusqu''à 86-251'),
('510',  'canton','0401','1973-09-23','1985-03-10','Allos : canton d''Allos jusqu''à 85-127'),
('510',  'canton','0407','1985-03-10','1988-09-25','Allos : 85-127 art. 1er, Allos-Colmars'),
('33351','canton','0413','1973-09-23','1975-01-01','Saint-Martin-les-Eaux : 73-714 art. 3, Manosque-Nord'),
('33351','canton','0413','1980-06-12','1988-09-25','Saint-Martin-les-Eaux rétablie : 85-127 art. 3, Manosque-Nord'),
('21097','canton','0408','1955-01-01','1973-09-23','Marcoux : canton de Digne aux deux bouts'),
('18753','circo','04-01@1958','1973-09-23','1986-11-24','1958 : canton de Saint-Paul'),
('21865','circo','04-01@1958','1973-09-23','1986-11-24','1958 : canton de Saint-Paul'),
('33979','circo','04-01@1958','1973-09-23','1986-11-24','1958 : canton de Saint-Paul'),
('4529', 'circo','04-02@1958','1973-09-23','1986-11-24','1958 : canton de Senez'),
('35979','circo','04-02@1958','1973-09-23','1986-11-24','1958 : canton de Senez'),
('20747','circo','04-02@1958','1973-09-23','1986-11-24','1958 : canton de Senez'),
('510',  'circo','04-01@1958','1973-09-23','1986-11-24','1958 : canton d''Allos'),
('33351','circo','04-02@1958','1973-09-23','1975-01-01','1958 : Manosque, Reillanne'),
('33351','circo','04-02@1958','1980-06-12','1986-11-24','1958 : Manosque'),
('21097','circo','L0401@1945','1955-01-01','1958-01-01','liste départementale'),
('21097','circo','04-01@1958','1958-01-01','1973-09-23','1958 : canton de Digne'),
-- 2. Ardèche
('38588','canton','0703','1955-01-01','1973-09-23','Vesseaux : canton d''Aubenas (bout gauche)'),
('38588','circo','L0701@1945','1955-01-01','1958-01-01','liste départementale'),
('38588','circo','07-03@1958','1958-01-01','1986-11-24','1958 : Aubenas, puis Vals-les-Bains');

\echo ''
\echo '=== 1-2. À poser (attendu : 25 lignes, aucune collision) ==='
SELECT l.atom_id, l.niveau, l.unit_id, l.du, l.au,
       (SELECT string_agg(m.unit_id||' '||m.valid_from||'→'||m.valid_to, ', ')
          FROM membership m WHERE m.atom_id = l.atom_id AND m.niveau = l.niveau
           AND m.periode && daterange(l.du, l.au, '[)')) AS collision
  FROM t134_lu l ORDER BY 1, 2, 4;

-- 3. Les six bascules du 1967-09-24
DROP TABLE IF EXISTS t134_bascule;
CREATE TEMP TABLE t134_bascule AS
SELECT n.membership_id AS neuf, p.membership_id AS ancien, i.membership_id AS circo, n.atom_id
  FROM membership n
  JOIN unit un ON un.unit_id = n.unit_id
  JOIN membership p ON p.atom_id = n.atom_id AND p.niveau = 'canton' AND p.valid_to = '1967-09-24'
  JOIN unit up ON up.unit_id = p.unit_id
  JOIN membership i ON i.atom_id = n.atom_id AND i.niveau = 'circo' AND i.valid_to = '1967-09-24'
 WHERE n.niveau = 'canton' AND n.valid_from = '1967-09-24'
   AND un.dep IN ('91','92','93','94','95') AND up.dep = '78';

\echo ''
\echo '=== 3. Bascules de 1967 ramenées au 1968-01-01 (attendu : 6) ==='
SELECT b.atom_id, a.insee_geofla, n.unit_id AS neuf, p.unit_id AS ancien, i.unit_id AS circo
  FROM t134_bascule b JOIN atom a USING (atom_id)
  JOIN membership n ON n.membership_id = b.neuf
  JOIN membership p ON p.membership_id = b.ancien
  JOIN membership i ON i.membership_id = b.circo ORDER BY 2;

\if :{?appliquer}
INSERT INTO p134_trace (quoi, cle, ancien_from, ancien_to)
SELECT 'raccourci', m.membership_id::text, m.valid_from, m.valid_to
  FROM membership m WHERE m.membership_id IN (SELECT neuf FROM t134_bascule);
INSERT INTO p134_trace (quoi, cle, ancien_from, ancien_to)
SELECT 'allonge', m.membership_id::text, m.valid_from, m.valid_to
  FROM membership m WHERE m.membership_id IN (SELECT ancien FROM t134_bascule
                                              UNION SELECT circo FROM t134_bascule);
UPDATE membership SET valid_from = '1968-01-01'
 WHERE membership_id IN (SELECT neuf FROM t134_bascule);
UPDATE membership SET valid_to = '1968-01-01'
 WHERE membership_id IN (SELECT ancien FROM t134_bascule UNION SELECT circo FROM t134_bascule);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, du, au FROM t134_lu
  RETURNING membership_id)
INSERT INTO p134_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH ins AS (
  INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
  VALUES ('0407', 'Allos-Colmars', '1985-03-10', '1999-01-01')
  RETURNING unit_version_id)
INSERT INTO p134_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p134_trace GROUP BY 1 ORDER BY 1;
\endif
\endif
-- fin du § 134
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 145 — ancien 145_correctifs_reste_a_faire.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e145
-- ============================================================================
-- histgis — cantons.sql § 145 : petits correctifs tirés de
--           `RESTE_A_FAIRE.md`, chacun sourcé, sur le modèle de `144`
--
--   psql -d histgis -v etape=145 -f sql/cantons.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=145 -f sql/cantons.sql
--
-- Trois gestes : borner, poser, changer d'unité (cas F).
-- Écrit pendant l'absence d'Adrien (16-23 novembre 2026), à sa demande :
-- « avance sur le document reste à faire ». Seulement des cas où un acte
-- publié dit la date et l'unité ; rien n'est créé (ni unité, ni atome).
-- Deux gestes : BORNER une appartenance existante (nouvelles dates), POSER
-- une appartenance neuve. Tout se défait par la trace `p145_trace`, rejouée
-- en tête du fichier sous `appliquer` : le rejeu est idempotent.
--
-- Joué APRÈS `144` dans `rejouer_apres_rebuild.sh`.
--
-- LES CAS
-- -------
-- A. Bourg-en-Bresse, communes de la couronne, 1985-1999 (« Ce que `38`
--    laisse ouvert », RESTE_A_FAIRE § 0). `38` § 6 pose Montagnat et Saint-Just
--    à Bourg-Est (0105) et Saint-Denis-lès-Bourg à Bourg-Sud (0138) du
--    1982-01-26 au 1999-01-01. Or le décret n° 84-1222 du 24 décembre 1984
--    crée les cantons de Péronnas (Bourg-Couronne + Bourg-Est : 01211 01254
--    01264 01289 01336 01369 01385 01405) et de Viriat (Bourg-Couronne +
--    Bourg-Sud : 01065 01259 01301 01344 01451) — `cantons/mouvements_cantonaux.csv`
--    l. 8-9, `cantons/controle_composition_jo.csv` (7 et 5 communes, accord
--    100 %). La base pose déjà 0139 et 0143 dès le 1985-03-10 pour les autres
--    communes du décret ; seules ces trois-là restaient à Bourg jusqu'en 1999.
--    Geste : borner leur ligne de 1982 au 1985-03-10 (premier tour suivant le
--    décret), poser 0139 / 0143 du 1985-03-10 au 1999-01-01.
--
-- B. Han-devant-Pierrepont (55229, aujourd'hui 54602 ; atome 16629),
--    RESTE_A_FAIRE § 1. Canton de Spincourt (5519) jusqu'au 1973-09-23, puis
--    RIEN jusqu'au 1998-03-15 ; circonscription vide de 1973 à 1986, puis
--    54-07@1986 dès 1986 alors que la commune est meusienne jusqu'en 1997.
--    Le décret n° 96-709 du 7 août 1996 (`cantons/acte_departement.csv`) la
--    rattache à la Meurthe-et-Moselle, canton de Longuyon (5415), « effet au
--    1er janvier 1997, dit par le décret ». Les 22 autres communes de
--    Spincourt sont en 5519 de 1973 à 2013, en 55-02@1958 jusqu'au
--    1986-11-24 puis en 55-02@1986. Geste : canton 5519 du 1973-09-23 au
--    1997-01-01, 5415 du 1997-01-01 au 1998-03-15 (la ligne suivante existe) ;
--    circo 55-02@1958 du 1973-09-23 au 1986-11-24, 55-02@1986 du 1986-11-24 au
--    1997-01-01, et la ligne 54-07@1986 bornée au 1997-01-01.
--    RÉSERVE : la circonscription d'une commune qui change de département
--    entre deux redécoupages n'est dite par aucun texte ; on suit le
--    département (Longuyon est en 54-07@1986). Une ligne à relire si une
--    source dit que Han a voté dans la Meuse en mai 1997.
--
-- C. Trous laissés par `137` pour un nom de canton « introuvable »
--    (RESTE_A_FAIRE § 0 point 1 ; `p137_reste`, motif
--    `canton_nomme_introuvable`). La règle de `137` (§ 5) est appliquée telle
--    quelle — l'ancien canton jusqu'à l'effet de l'acte (premier tour
--    suivant), le canton nommé ensuite —, avec la seule différence que le nom
--    lu est apparié ici À LA MAIN, là où `137` ne trouvait pas d'unité unique :
--      « Bemay-Est » (85-145)            = 2741 Bernay-Est  (OCR rn → m)
--      « Lisieux-Il » (85-144)           = 1422 Lisieux 2e canton (OCR II → Il)
--      « Saint-Etienne - Nord-Ouest-I » (73-662) = 4221 : effet au 1973-09-23,
--                                          fin du trou de Villars (1941-1973),
--                                          qui reste donc à Saint-Héand
--    `p137_reste` date du 26 octobre : Saint-Memmie (Châlons 4e) et la suite
--    de Villars et de Montigny-en-Gohelle après 1973 ont été comblées depuis
--    (`144`). Les lignes ci-dessous sont celles des trous ENCORE ouverts le
--    16 novembre 2026, vérifiés un par un.
--      « Hénin-Liétard » (62-5)          = 6248 Hénin-Beaumont (la commune est
--                                          renommée en 1971, le canton la suit)
--      « Bruay-en-Artois » (62-5)        = 6247 Bruay-la-Buissière (renommée
--                                          en 1987)
--      « Champs-sur-Mame » (85-76)       = 7738 Champs-sur-Marne ; « Torcy »
--                                          (75-1033) = 7735, que `137` trouvait
--    Le décret n° 62-5 (effet au renouvellement de 1964-03-08) crée Bruay et
--    Hénin ; la base ne les fait naître qu'en 1968 et laisse leurs communes
--    sans canton de 1955 à 1968. Elles sont TOUTES ici : le canton naît en
--    entier, sans commune posée ailleurs.
--    Leurs circonscriptions, absentes de 1955 à 1986 (aucun canton, donc
--    rien pour la règle circo de `137` § 8) : la liste départementale de
--    1945-1958, puis la circonscription de 1958 de leur canton DE 1958 —
--    Carvin (62-14, comme ses quatre autres communes), Lagny (77-02, ses 27
--    communes), Lisieux 2e (14-02, à partir de 1973). Le canton de Houdain
--    n'a AUCUNE circonscription en base de 1958 à 1986 (`137` § 8, le reste
--    du Pas-de-Calais) : ses dix communes ne reçoivent que 1955-1958.
--    Laissés, faute d'unité ou d'appariement sûr : Angers-II à VIII,
--    Brest-I et VII, Rennes-IV, VI, VII-1, La Rochelle-VIII, Laval-Est et
--    Sud-Est, Saint-Dizier-Est, Limoges-XII, Cholet-Ouest, Albi-Nord,
--    Chalon-sur-Saône-périphérie, Liévin-Nord-Ouest (les sept communes vont à
--    6251 Bully-les-Mines en 1968 : même canton renommé ? à lire), Échirolles
--    (Eybens), Villers-lès-Nancy (Maxéville), Caluire (Neuville-sur-Saône en
--    1973 ?), Châtenois-les-Forges (Bué, Cher : appariement faux de la
--    lecture), et sept noms d'OCR isolés que la reconstruction des
--    événements de `137` hors de son fichier ne retrouve pas (Nunlron,
--    Cliinon, Puy-UEvéque, Sainl-Scine-l'Abbaye, Haumont, Pont-Château,
--    Trouville, Yvelot) — ceux-là demandent `137` lui-même : fait le 20
--    décembre 2026 par `cantons/alias_ocr_137.csv`, que `137` lit (Marçay,
--    Sainte-Anne-sur-Brivet ; cinq autres sont comblés par `211`,
--    Boussières-sur-Sambre attend le canton de Hautmont de 1961).
--
-- D. Seine-et-Oise, 1964-1968 : Argenteuil, Sarcelles, Corbeil sans
--    circonscription (RESTE_A_FAIRE § 4 bis). Les décrets du 28 janvier 1964
--    redécoupent les CANTONS ; les circonscriptions de l'ordonnance 58-945,
--    tracées sur les cantons de 1958, ne changent qu'avec la loi n° 66-1022
--    (en base au 1968-01-01, convention de `128`). Chaque commune garde donc
--    la circonscription de 1958 qu'elle portait au 1964-03-08 : celle de son
--    canton de 1958, Argenteuil (78-01), Écouen pour Sarcelles (78-10),
--    Corbeil (78-13). Argenteuil et Sarcelles sont posées sur l'atome ENTIER,
--    qui n'a pas de canton de 1964 à 1968 (fractions à tracer) : la commune
--    entière était dans une seule circonscription, ce que l'atome dit.
--    Versailles, partagée en 1958 entre trois circonscriptions, est posée
--    par ses trois fractions d'avant 1964 (29 novembre 2026, planche de
--    Gaudillère p. 618 photographiée par Adrien : « 1958-1967 », les
--    cantons Ouest 4e, Nord 5e, Sud 6e, limites A-D et B-C en gras) :
--    #7839 (Ouest) 78-04, #7838 (Nord) 78-05, #7840 (Sud) 78-06.
--
-- E. Banlieue de Caen, 1973-1998 (RESTE_A_FAIRE § 1, « les 24 actes dont le
--    JO manque » : `sources/JORF/JORF_19820206_31.pdf` était sur le disque
--    depuis le 7 octobre, avec sa couche texte, et jamais lu). Deux décrets :
--      n° 73-763 du 2 août 1973 (`acte_composition`) — Caen-I : Bretteville-
--        sur-Odon, Louvigny, Carpiquet ; II : Saint-Germain-la-Blanche-Herbe,
--        Authie ; III : Saint-Contest, Épron ; IV : Hérouville, Mondeville ;
--        VI : Ifs, Fleury-sur-Orne, Cormelles-le-Royal ;
--      n° 82-132 du 5 février 1982 (JO du 6 février, p. 489-490), « en
--        remplacement des cantons de Caen-I à VI, il est créé dix cantons » —
--        I : Bretteville-sur-Odon ; II : Carpiquet, Saint-Germain-la-Blanche-
--        Herbe, Authie, Saint-Contest ; IV : Épron ; VII : Mondeville ;
--        VIII : Louvigny, Fleury-sur-Orne ; X : Cormelles-le-Royal, Ifs.
--    Le décret 85-144 ne touche que Lisieux : le régime de 1982 vaut jusqu'au
--    1998-03-15, où la base reprend. Les unités sont celles des fractions de
--    Caen, par leur rang : I 1408, II 1409, III 1439, IV 1440, VI 1442,
--    VII 1443, VIII 1444, X 1446 — et chaque commune porte en 1998 l'unité
--    que 82-132 lui donne (Authie 1409, Bretteville 1408, Cormelles et Ifs
--    1446, Épron 1440, Fleury et Louvigny 1444, Mondeville 1443,
--    Saint-Contest 1409) : le rang se vérifie sur dix communes.
--    CARPIQUET : la base la pose à 1409 (Caen-II) de 1973 à 1998 ; 73-763 la
--    met à Caen-I (1408) jusqu'en 1982. Le texte fait foi : bornée au
--    1982-03-14, et 1408 posé avant.
--    Circonscriptions : 14-01@1958, que toutes portaient jusqu'au 1973-09-23,
--    prolongée jusqu'à 1986. Ifs n'a ni canton de 1955 à 1973 ni
--    circonscription avant 1973 (aucun acte lu) : non touché avant 1973.
--
-- F. Orgerus (78465 ; atome 25692), RESTE_A_FAIRE § 1 quater : « la base la
--    met en 7815 ». La table analytique du JO de 1970 (p. 11591,
--    `cantons/transferts_tables_jo.csv` l. 81 ; `dates_par_tables_jo.csv`)
--    donne « Orgerus (Yvelines) au canton de Houdan, d. 9 déc. 1970 ». La
--    base la garde à Montfort-l'Amaury (7815) jusqu'au 1994-03-20, puis à
--    Houdan (7808) — elle a suivi le COG, en retard de 24 ans ; `133` l'a
--    laissée « non touchée en 1976 », ce qui s'accorde avec un départ en 1970.
--    Date d'effet : règle C de `110` (rattachement d'une commune : lendemain
--    de la publication ; JO daté par la page, 1970-12-16) → 1970-12-17.
--    Gestes : borner 7815 au 1970-12-17, poser 7808 jusqu'au 1976-03-07,
--    CHANGER D'UNITÉ la ligne 1976-1994 (7815 → 7808). La circonscription
--    (78-08@1967, tracée sur les cantons de 1966) ne bouge pas.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p145_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_borne | membership_unite
    cle   text NOT NULL,   -- membership_id
    avant text,            -- 'du|au' pour une borne ; l'ancienne unité pour un changement d'unité
    cas   text,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p145_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p145_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date,
                        valid_to   = split_part(t.avant, '|', 2)::date
  FROM p145_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text;
TRUNCATE p145_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, cas, count(*) FROM p145_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

DROP TABLE IF EXISTS t145_borne, t145_pose, t145_unite;

-- Une ligne à borner est désignée par ce qu'elle porte AVANT (atome, unité,
-- niveau, dates) ; elle doit exister exactement une fois.
CREATE TEMP TABLE t145_borne (cas text, atom_id text, unit_id text, niveau text,
                              du_avant date, au_avant date, du date, au date);
INSERT INTO t145_borne VALUES
  ('A', '23054', '0105', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Montagnat
  ('A', '32737', '0105', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Saint-Just
  ('A', '31125', '0138', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Saint-Denis-lès-Bourg
  ('B', '16629', '54-07@1986', 'circo', '1986-11-24', '2012-06-10', '1997-01-01', '2012-06-10'),  -- Han-devant-Pierrepont
  ('E', '6975', '1409', 'canton', '1973-09-23', '1998-03-15', '1982-03-14', '1998-03-15'),  -- Carpiquet : Caen-II dès 1982 seulement
  ('F', '25692', '7815', 'canton', '1969-01-01', '1976-03-07', '1969-01-01', '1970-12-17');  -- Orgerus : Montfort-l'Amaury jusqu'au transfert

-- Un changement d'unité garde les dates de la ligne : désignée comme une borne.
CREATE TEMP TABLE t145_unite (cas text, atom_id text, avant text, apres text, niveau text, du date, au date);
INSERT INTO t145_unite VALUES
  ('F', '25692', '7815', '7808', 'canton', '1976-03-07', '1994-03-20');  -- Orgerus : Houdan depuis le décret du 9 décembre 1970

CREATE TEMP TABLE t145_pose (cas text, atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t145_pose VALUES
  ('A', '23054', '0139', 'canton', '1985-03-10', '1999-01-01'),  -- Montagnat → Péronnas, décret 84-1222
  ('A', '32737', '0139', 'canton', '1985-03-10', '1999-01-01'),  -- Saint-Just → Péronnas
  ('A', '31125', '0143', 'canton', '1985-03-10', '1999-01-01'),  -- Saint-Denis-lès-Bourg → Viriat
  ('B', '16629', '5519', 'canton', '1973-09-23', '1997-01-01'),  -- Han : Spincourt jusqu'au décret 96-709
  ('B', '16629', '5415', 'canton', '1997-01-01', '1998-03-15'),  -- Han : Longuyon dès le 1er janvier 1997
  ('B', '16629', '55-02@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Han : 2e de la Meuse (1958), comme les 22 autres communes de Spincourt
  ('B', '16629', '55-02@1986', 'circo', '1986-11-24', '1997-01-01'),  -- Han : 2e de la Meuse (1986), jusqu'au changement de département
  ('C', '10354', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '14181', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '20912', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '30569', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '30967', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '32940', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '36100', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '6991', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '33327', '1422', 'canton', '1973-09-23', '1998-03-15'),  -- Saint-Martin-de-la-Lieue : Lisieux 2e, aux deux bouts et dans 85-144
  ('C', '40057', '4228', 'canton', '1941-01-01', '1973-09-23'),  -- Villars : Saint-Héand
  ('C', '10634', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '10634', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '12148', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '12148', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '13343', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '13343', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '14356', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '14356', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '16935', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '16935', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '25327', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '25327', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '23546', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Montigny-en-Gohelle : Carvin
  ('C', '23546', '6248', 'canton', '1964-03-08', '1973-09-23'),  -- Montigny : Hénin-Liétard (62-5) ; la suite est déjà en base
  ('C', '12246', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '12246', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '15750', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '15750', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '16567', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '16567', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '17077', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '17077', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '17293', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '17293', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '2697', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '2697', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '30035', '6228', 'canton', '1941-01-01', '1964-03-08'),  -- Houdain
  ('C', '30035', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '39032', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '39032', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '6106', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '6106', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '6250', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '6250', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '12599', '7714', 'canton', '1955-01-01', '1976-03-07'),  -- Émerainville : Lagny
  ('C', '12599', '7735', 'canton', '1976-03-07', '1985-03-10'),  -- Émerainville : Torcy, décret 75-1033
  ('C', '12599', '7738', 'canton', '1985-03-10', '1994-03-20'),  -- Émerainville : Champs-sur-Marne, décret 85-76
  ('C', '8004', '7714', 'canton', '1955-01-01', '1976-03-07'),  -- Champs-sur-Marne : Lagny
  ('C', '8004', '7735', 'canton', '1976-03-07', '1985-03-10'),  -- Champs-sur-Marne : Torcy, décret 75-1033
  ('C', '8004', '7738', 'canton', '1985-03-10', '1994-03-20'),  -- Champs-sur-Marne : Champs-sur-Marne, décret 85-76
  ('C', '33327', '14-02@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Saint-Martin-de-la-Lieue : celle du canton de Lisieux 2e en 1958
  ('C', '10634', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '10634', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '12148', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '12148', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '13343', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '13343', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '14356', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '14356', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '16935', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '16935', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '23546', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '23546', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '25327', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '25327', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '12246', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '15750', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '16567', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '17077', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '17293', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '2697', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '30035', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '39032', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '6106', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '6250', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '12599', 'L7701@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Lagny : liste départementale
  ('C', '12599', '77-02@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Lagny en 1958 : 2e (ses 27 communes)
  ('C', '8004', 'L7701@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Lagny : liste départementale
  ('C', '8004', '77-02@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Lagny en 1958 : 2e (ses 27 communes)
  ('D', '1196', '78-01@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Argenteuil, commune entière
  ('D', '35344', '78-10@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Sarcelles, commune entière
  ('D', '10246', '78-13@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Corbeil (canton 7807 inchangé)
  ('D', '39569#7839', '78-04@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Ouest (Gaudillère p. 618)
  ('D', '39569#7838', '78-05@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Nord (Gaudillère p. 618)
  ('D', '39569#7840', '78-06@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Sud (Gaudillère p. 618)
  ('E', '5806', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Bretteville-sur-Odon : décret 73-763
  ('E', '5806', '1408', 'canton', '1982-03-14', '1998-03-15'),  -- Bretteville-sur-Odon : décret 82-132
  ('E', '5806', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Bretteville-sur-Odon : la circonscription qu'elle porte jusqu'en 1973
  ('E', '20199', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Louvigny : décret 73-763
  ('E', '20199', '1444', 'canton', '1982-03-14', '1998-03-15'),  -- Louvigny : décret 82-132
  ('E', '20199', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Louvigny : la circonscription qu'elle porte jusqu'en 1973
  ('E', '6975', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Carpiquet : décret 73-763
  ('E', '1973', '1409', 'canton', '1973-09-23', '1982-03-14'),  -- Authie : décret 73-763
  ('E', '1973', '1409', 'canton', '1982-03-14', '1998-03-15'),  -- Authie : décret 82-132
  ('E', '1973', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Authie : la circonscription qu'elle porte jusqu'en 1973
  ('E', '31025', '1439', 'canton', '1973-09-23', '1982-03-14'),  -- Saint-Contest : décret 73-763
  ('E', '31025', '1409', 'canton', '1982-03-14', '1998-03-15'),  -- Saint-Contest : décret 82-132
  ('E', '31025', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Saint-Contest : la circonscription qu'elle porte jusqu'en 1973
  ('E', '12792', '1439', 'canton', '1973-09-23', '1982-03-14'),  -- Épron : décret 73-763
  ('E', '12792', '1440', 'canton', '1982-03-14', '1998-03-15'),  -- Épron : décret 82-132
  ('E', '12792', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Épron : la circonscription qu'elle porte jusqu'en 1973
  ('E', '22884', '1440', 'canton', '1973-09-23', '1982-03-14'),  -- Mondeville : décret 73-763
  ('E', '22884', '1443', 'canton', '1982-03-14', '1998-03-15'),  -- Mondeville : décret 82-132
  ('E', '22884', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Mondeville : la circonscription qu'elle porte jusqu'en 1973
  ('E', '17454', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Ifs : décret 73-763
  ('E', '17454', '1446', 'canton', '1982-03-14', '1998-03-15'),  -- Ifs : décret 82-132
  ('E', '17454', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Ifs : la circonscription qu'elle porte jusqu'en 1973
  ('E', '453', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Fleury-sur-Orne : décret 73-763
  ('E', '453', '1444', 'canton', '1982-03-14', '1998-03-15'),  -- Fleury-sur-Orne : décret 82-132
  ('E', '453', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Fleury-sur-Orne : la circonscription qu'elle porte jusqu'en 1973
  ('E', '10377', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Cormelles-le-Royal : décret 73-763
  ('E', '10377', '1446', 'canton', '1982-03-14', '1998-03-15'),  -- Cormelles-le-Royal : décret 82-132
  ('E', '10377', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Cormelles-le-Royal : la circonscription qu'elle porte jusqu'en 1973
  ('F', '25692', '7808', 'canton', '1970-12-17', '1976-03-07');  -- Orgerus : Houdan, lendemain du JO (règle C de `110`)

-- GARDE-FOUS --------------------------------------------------------------
DO $$
DECLARE r record; n int;
BEGIN
    FOR r IN SELECT * FROM t145_borne LOOP
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id AND m.niveau = r.niveau
           AND m.valid_from = r.du_avant AND m.valid_to = r.au_avant;
        IF n <> 1 AND NOT EXISTS (SELECT 1 FROM p145_trace) THEN
            RAISE EXCEPTION 'BORNE IMPOSSIBLE (cas %) : % lignes pour % % % [%, %)',
                r.cas, n, r.atom_id, r.unit_id, r.niveau, r.du_avant, r.au_avant;
        END IF;
    END LOOP;
    FOR r IN SELECT * FROM t145_unite LOOP
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.unit_id = r.avant AND m.niveau = r.niveau
           AND m.valid_from = r.du AND m.valid_to = r.au;
        IF n <> 1 AND NOT EXISTS (SELECT 1 FROM p145_trace) THEN
            RAISE EXCEPTION 'CHANGEMENT D''UNITÉ IMPOSSIBLE (cas %) : % lignes pour % % [%, %)',
                r.cas, n, r.atom_id, r.avant, r.du, r.au;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.apres AND u.niveau = r.niveau) THEN
            RAISE EXCEPTION 'UNITÉ ABSENTE (cas %) : %', r.cas, r.apres;
        END IF;
    END LOOP;
    FOR r IN SELECT * FROM t145_pose LOOP
        IF NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.unit_id AND u.niveau = r.niveau) THEN
            RAISE EXCEPTION 'UNITÉ ABSENTE (cas %) : % %', r.cas, r.unit_id, r.niveau;
        END IF;
        -- la place doit être libre, une fois les bornes appliquées
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = r.niveau
           AND m.periode && daterange(r.du, r.au, '[)')
           AND NOT EXISTS (SELECT 1 FROM t145_borne b
                            WHERE b.atom_id = m.atom_id AND b.unit_id = m.unit_id
                              AND b.niveau = m.niveau AND b.du_avant = m.valid_from
                              AND b.au_avant = m.valid_to
                              AND NOT daterange(b.du, b.au, '[)') && daterange(r.du, r.au, '[)'))
           AND NOT EXISTS (SELECT 1 FROM p145_trace t WHERE t.cle = m.membership_id::text
                            AND t.quoi = 'membership_pose');
        IF n > 0 THEN
            RAISE EXCEPTION 'PLACE PRISE (cas %) : % % [%, %) chevauche % ligne(s)',
                r.cas, r.atom_id, r.niveau, r.du, r.au, n;
        END IF;
    END LOOP;
END $$;

\if :{?appliquer}
WITH b AS (
    UPDATE membership m SET valid_from = t.du, valid_to = t.au
      FROM t145_borne t
     WHERE m.atom_id = t.atom_id AND m.unit_id = t.unit_id AND m.niveau = t.niveau
       AND m.valid_from = t.du_avant AND m.valid_to = t.au_avant
    RETURNING m.membership_id, t.du_avant, t.au_avant, t.cas)
INSERT INTO p145_trace (quoi, cle, avant, cas)
SELECT 'membership_borne', membership_id::text, du_avant || '|' || au_avant, cas FROM b;

WITH u AS (
    UPDATE membership m SET unit_id = t.apres
      FROM t145_unite t
     WHERE m.atom_id = t.atom_id AND m.unit_id = t.avant AND m.niveau = t.niveau
       AND m.valid_from = t.du AND m.valid_to = t.au
    RETURNING m.membership_id, t.avant, t.cas)
INSERT INTO p145_trace (quoi, cle, avant, cas)
SELECT 'membership_unite', membership_id::text, avant, cas FROM u;

WITH p AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t145_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from)
INSERT INTO p145_trace (quoi, cle, cas)
SELECT 'membership_pose', p.membership_id::text, t.cas
  FROM p JOIN t145_pose t USING (atom_id, unit_id, niveau)
 WHERE t.du = p.valid_from;

\echo ''
\echo '=== Écrit :'
SELECT quoi, cas, count(*) FROM p145_trace GROUP BY 1, 2 ORDER BY 1, 2;
\else
\echo ''
\echo '=== À blanc : bornes et poses prévues (garde-fous passés).'
SELECT 'borne' AS geste, * FROM t145_borne;
SELECT 'pose'  AS geste, * FROM t145_pose;
SELECT 'unité' AS geste, * FROM t145_unite;
\endif

-- RECETTE ------------------------------------------------------------------
\echo ''
\echo '=== Recette : chronologie des atomes touchés depuis 1941 (lue en base)'
SELECT m.atom_id, m.niveau, m.unit_id, coalesce(uv.nom, u.nom) AS nom,
       m.valid_from, m.valid_to
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> m.valid_from
 WHERE m.atom_id IN (SELECT atom_id FROM t145_pose UNION SELECT atom_id FROM t145_unite)
   AND m.valid_to > DATE '1941-01-01'
 ORDER BY m.atom_id, m.niveau, m.valid_from;

\echo ''
\echo '=== Recette : trous restants pour ces atomes entre 1941 et 2013, hors 1941-1945 en circo (attendu : 20 lignes — les 8 communes du canton de Houdain en circo 1958-1986, voir C ; 6 communes de la banlieue de Caen avant 1968-1973, canton et circo, voir E)'
WITH s AS (
    SELECT atom_id, niveau, valid_from, valid_to,
           lag(valid_to) OVER (PARTITION BY atom_id, niveau ORDER BY valid_from) AS prec
      FROM membership
     WHERE atom_id IN (SELECT atom_id FROM t145_pose) AND valid_to > DATE '1941-01-01')
SELECT atom_id, niveau, prec AS trou_du, valid_from AS trou_au
  FROM s WHERE prec IS NOT NULL AND prec < valid_from
   AND NOT (niveau = 'circo' AND prec >= DATE '1941-01-01' AND valid_from <= DATE '1945-01-01')
 ORDER BY 1, 2, 3;
-- fin du § 145
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 148 — ancien 148_nord_1982_1994.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e148
-- ============================================================================
-- histgis — cantons.sql § 148 : les six cantons du Nord créés par le
--           décret n° 82-128, du 14 mars 1982 au 20 mars 1994
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=148 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=148 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=148 -f sql/cantons.sql
--
-- LA SOURCE. Décret n° 82-128 du 4 février 1982 (JO du 5 février 1982,
-- `jorf_txt/JORF_19820205_30_col.txt`, l. 342-530), lu le 29 novembre 2026 :
--   art. 1er  Haubourdin divisé : Haubourdin (Emmerin, Loos, Santes, Wavrin,
--             Haubourdin) ; LOMME (Beaucamps-Ligny, Englos, Ennetières-en-
--             Weppes, Erquinghem-le-Sec, Escobecques, Hallennes-lez-
--             Haubourdin, Le Maisnil, Radinghem-en-Weppes, Sequedin, Lomme).
--   art. 2    Lannoy divisé : VILLENEUVE-D'ASCQ (la commune) ; Lannoy (le
--             reste, treize communes).
--   art. 3    Roubaix-Est divisé : ROUBAIX-CENTRE (une portion de Roubaix) ;
--             Roubaix-Est (Wattrelos et une portion de Roubaix).
--   art. 4    Valenciennes-Nord divisé : Valenciennes-Nord (Aubry-du-Hainaut,
--             Bellaing, Petite-Forêt, Wallers, une portion de Valenciennes) ;
--             ANZIN (Beuvrages, Bruay-sur-l'Escaut, Saint-Saulve, Anzin).
--   art. 5    Dunkerque-Est et -Ouest remplacés par quatre cantons :
--             GRANDE-SYNTHE (Grande-Synthe, Fort-Mardyck, une portion de
--             Dunkerque) ; Dunkerque-Ouest (Cappelle-la-Grande, Saint-Pol-
--             sur-Mer, une portion) ; COUDEKERQUE-BRANCHE (Coudekerque,
--             Coudekerque-Branche, une portion) ; Dunkerque-Est (Téteghem,
--             Uxem, Leffrinckoucke, Zuydcoote, Bray-Dunes, une portion).
-- Effet : cantonales du 14 mars 1982. Fin : cantonales du 20 mars 1994, où la
-- base fait déjà naître ces cantons (et coupe Villeneuve-d'Ascq en Nord et
-- Sud, décret n° 91-216).
--
-- LE TROU. La base n'avait ces six cantons qu'à partir du 1994-03-20 : de
-- 1982 à 1994, Anzin et ses trois voisines restaient à Valenciennes-Nord,
-- Lomme et ses neuf voisines à Haubourdin, Grande-Synthe et Fort-Mardyck à
-- Dunkerque-Ouest, Coudekerque et Coudekerque-Branche à Dunkerque-Est ;
-- Villeneuve-d'Ascq (`696`) n'avait aucun canton.
--
-- LE GESTE, sur [1982-03-14, 1994-03-20) :
--   (a) communes entières : le rattachement à l'ancien canton est coupé, la
--       fenêtre passe au canton neuf (unités existantes 5971-5974) ;
--   (b) fractions de ville déjà en base pour 1994 (`12297#5972`,
--       `12297#5973`, `29736#5975`) : prolongées en arrière jusqu'au
--       1982-03-14. Les fractions anciennes (`12297#5925`, `#5926`,
--       `29736#5952`) gardent leur canton ; leur étendue change, mais la
--       géométrie des fractions vient des coupes de ville, et ni Dunkerque ni
--       Roubaix n'ont encore de coupe pour 1982-1994 ;
--   (c) Villeneuve-d'Ascq d'un seul tenant : UNITÉ NEUVE
--       `C59-Villeneuve-d-Ascq` (provisoire : absente de TRF-GIS), accord
--       d'Adrien du 29 novembre 2026.
-- Les compositions restantes vérifiées contre le décret : Haubourdin (5),
-- Valenciennes-Nord (4 + fraction), Dunkerque-Ouest (2 + fraction),
-- Dunkerque-Est (5 + fraction) sont exactement celles des articles.
--
-- CIRCONSCRIPTIONS. Les communes entières gardent les leurs (rattachement
-- par atome, indépendant du canton). Pour les atomes qui gagnent un canton
-- sans avoir de circonscription, on comble seulement le vide :
--   `696` : 59-03@1958 (celle qu'il avait jusqu'en 1982) jusqu'au 1986-11-24,
--           puis 59-02@1986 (celle de ses deux fractions de 1994) ;
--   `12297#5972`, `12297#5973` : 59-11@1958 (tout Dunkerque) jusqu'au
--           1986-11-24 ; la suite est déjà en base ;
--   `29736#5975` : 59-07@1958 (Roubaix-Est, dont il est tiré) jusqu'au
--           1986-11-24. De 1986 à 2012 la base ne lui en donne aucune, avant
--           comme après ce fichier : à lire dans la loi n° 86-1197.
--
-- Réversible : `p148_trace`. Rejouable. Après `147`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p148_trace (
    quoi       text NOT NULL,  -- unit | version | membership (posé) | ancien (supprimé)
    cle        text NOT NULL,
    atom_id    text, unit_id text, niveau text, valid_from date, valid_to date,
    pose       timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- Défaire (aussi joué en tête sous `appliquer` : rejouable)
-- ---------------------------------------------------------------------------
\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p148_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p148_trace WHERE quoi = 'ancien';
DELETE FROM unit_version v USING p148_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p148_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p148_trace;
\echo '=== Trace rembobinée.'
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p148_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ---------------------------------------------------------------------------
-- Ce que dit le décret, atome par atome
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t148_reaffect;
CREATE TEMP TABLE t148_reaffect (atom_id text, ancien text, neuf text, qui text);
INSERT INTO t148_reaffect VALUES
-- art. 4 : Anzin, de Valenciennes-Nord (5966)
('2099',  '5966', '5971', 'Anzin'),
('4092',  '5966', '5971', 'Beuvrages'),
('6107',  '5966', '5971', 'Bruay-sur-l''Escaut'),
('34542', '5966', '5971', 'Saint-Saulve'),
-- art. 1er : Lomme, d'Haubourdin (5928)
('3120',  '5928', '5974', 'Beaucamps-Ligny'),
('12636', '5928', '5974', 'Englos'),
('12647', '5928', '5974', 'Ennetières-en-Weppes'),
('12873', '5928', '5974', 'Erquinghem-le-Sec'),
('12940', '5928', '5974', 'Escobecques'),
('16579', '5928', '5974', 'Hallennes-lez-Haubourdin'),
('20688', '5928', '5974', 'Le Maisnil'),
('28543', '5928', '5974', 'Radinghem-en-Weppes'),
('36058', '5928', '5974', 'Sequedin'),
('19872', '5928', '5974', 'Lomme'),
-- art. 5 : Grande-Synthe, de Dunkerque-Ouest (5926)
('14403', '5926', '5973', 'Fort-Mardyck'),
('36955', '5926', '5973', 'Grande-Synthe'),
-- art. 5 : Coudekerque-Branche, de Dunkerque-Est (5925)
('10476', '5925', '5972', 'Coudekerque'),
('10477', '5925', '5972', 'Coudekerque-Branche'),
-- fractions et commune sans canton : comblées (ancien NULL)
('12297#5972', NULL, '5972', 'Dunkerque, portion de Coudekerque-Branche'),
('12297#5973', NULL, '5973', 'Dunkerque, portion de Grande-Synthe'),
('29736#5975', NULL, '5975', 'Roubaix, portion de Roubaix-Centre'),
('696',        NULL, 'C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq');

DROP TABLE IF EXISTS t148_circo;
CREATE TEMP TABLE t148_circo (atom_id text, circo text, du date, au date);
INSERT INTO t148_circo VALUES
('696',        '59-03@1958', '1982-03-14', '1986-11-24'),
('696',        '59-02@1986', '1986-11-24', '1994-03-20'),
('12297#5972', '59-11@1958', '1982-03-14', '1986-11-24'),
('12297#5973', '59-11@1958', '1982-03-14', '1986-11-24'),
('29736#5975', '59-07@1958', '1982-03-14', '1986-11-24');

\set fen 'daterange(DATE ''1982-03-14'', DATE ''1994-03-20'')'

-- Les rattachements à couper : l'ancien canton, sur la fenêtre
DROP TABLE IF EXISTS t148_coupe;
CREATE TEMP TABLE t148_coupe AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, m.periode, r.neuf
FROM   membership m
JOIN   t148_reaffect r ON r.atom_id = m.atom_id AND r.ancien = m.unit_id
WHERE  m.niveau = 'canton' AND m.periode && :fen;

-- Les morceaux à poser : hors fenêtre, l'ancien canton ; dans la fenêtre, le neuf
DROP TABLE IF EXISTS t148_pose;
CREATE TEMP TABLE t148_pose AS
SELECT c.atom_id, c.unit_id, 'canton'::text AS niveau, r AS periode, 'reste_ancien' AS motif
FROM   t148_coupe c, unnest(datemultirange(c.periode) - datemultirange(:fen)) r
UNION ALL
SELECT c.atom_id, c.neuf, 'canton', c.periode * :fen, 'canton_82_128'
FROM   t148_coupe c
UNION ALL
-- comblement : la fenêtre, moins ce que l'atome a déjà
SELECT r.atom_id, r.neuf, 'canton', x, 'comble_82_128'
FROM   t148_reaffect r,
       unnest(datemultirange(:fen)
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) x
WHERE  r.ancien IS NULL
UNION ALL
SELECT c.atom_id, c.circo, 'circo', x, 'circo_comble'
FROM   t148_circo c,
       unnest(datemultirange(daterange(c.du, c.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = c.atom_id AND m.niveau = 'circo'),
                         '{}'::datemultirange)) x;

-- ---------------------------------------------------------------------------
-- Garde-fous
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(r.atom_id) INTO n, ex FROM t148_reaffect r
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INCONNU : % (p. ex. %)', n, ex; END IF;
    -- chaque commune entière doit être à son ancien canton sur TOUTE la fenêtre
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'
                          AND m.unit_id = r.ancien
                          AND m.periode @> DATE '1982-03-14')
       AND NOT EXISTS (SELECT 1 FROM p148_trace t WHERE t.quoi = 'ancien' AND t.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'PAS À SON ANCIEN CANTON au 1982-03-14 : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'
                          AND m.unit_id = r.ancien
                          AND m.periode @> DATE '1994-03-19')
       AND NOT EXISTS (SELECT 1 FROM p148_trace t WHERE t.quoi = 'ancien' AND t.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'PAS À SON ANCIEN CANTON au 1994-03-19 : % (p. ex. %)', n, ex; END IF;
    -- un comblement doit couvrir toute la fenêtre (sinon l'atome a déjà un canton)
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NULL
       AND (SELECT coalesce(sum(upper(p.periode) - lower(p.periode)), 0) FROM t148_pose p
             WHERE p.atom_id = r.atom_id AND p.motif = 'comble_82_128')
           <> DATE '1994-03-20' - DATE '1982-03-14';
    IF n > 0 THEN RAISE EXCEPTION 'COMBLEMENT PARTIEL (canton déjà posé) : % (p. ex. %)', n, ex; END IF;
    IF EXISTS (SELECT 1 FROM unit WHERE unit_id = 'C59-Villeneuve-d-Ascq')
       AND NOT EXISTS (SELECT 1 FROM p148_trace WHERE quoi = 'unit') THEN
        RAISE EXCEPTION 'UNITÉ C59-Villeneuve-d-Ascq DÉJÀ EN BASE hors de la trace';
    END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait'
SELECT p.niveau, p.motif, p.unit_id, coalesce(unit_nom(p.unit_id, lower(p.periode)), '(neuve)') AS nom,
       count(*) AS lignes, string_agg(p.atom_id, ' ' ORDER BY p.atom_id) AS atomes,
       min(lower(p.periode)) AS du, max(upper(p.periode)) AS au
FROM   t148_pose p
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 2, 3;
SELECT count(*) AS rattachements_coupes FROM t148_coupe;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, nom, provisoire)
VALUES ('C59-Villeneuve-d-Ascq', 'canton', '59', 'C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq', true);
INSERT INTO p148_trace (quoi, cle) VALUES ('unit', 'C59-Villeneuve-d-Ascq');
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    VALUES ('C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq', DATE '1982-03-14', DATE '1994-03-20')
    RETURNING unit_version_id)
INSERT INTO p148_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

INSERT INTO p148_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t148_coupe;
DELETE FROM membership m USING t148_coupe c WHERE m.membership_id = c.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t148_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p148_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;
\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p148_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : les cantons touchés au 1er janvier 1985 (attendu : la
-- composition des articles 1er à 5)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : cantons touchés au 1985-01-01'
SELECT m.unit_id, unit_nom(m.unit_id, DATE '1985-01-01') AS canton, count(*) AS atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) AS liste
FROM   membership m
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1985-01-01'
  AND  m.unit_id IN ('5925', '5926', '5928', '5933', '5952', '5966',
                     '5971', '5972', '5973', '5974', '5975', 'C59-Villeneuve-d-Ascq')
GROUP  BY 1 ORDER BY 2;

\endif
-- fin du § 148
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 150 — ancien 150_meyzieu_1968.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e150
-- ============================================================================
-- histgis — cantons.sql § 150 : Décines-Charpieu, Genas et Jons au canton
--           (rhodanien) de Meyzieu de 1968 à 1982
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=150 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=150 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=150 -f sql/cantons.sql
--
-- LES SOURCES, lues le 29 novembre 2026 :
--   loi n° 67-1205 du 29 décembre 1967 (JO du 30, `jorf_txt/JORF_19671230_303_col.txt`
--   l. 493 sq.), art. 1er, 2° : « les communes de Décines-Charpieu, Chassieu,
--   Meyzieux, Gênas, Pusignan, Jonage et Jons (canton de Meyzieux,
--   département de l'Isère) » sont rattachées au Rhône ;
--   décret n° 68-168 du 21 février 1968 (JO du 22, `jorf_txt/JORF_19680222_44_col.txt`
--   l. 887 sq.), art. 2 : « Le canton de Meyzieux comprend en outre les
--   communes de Décines-Charpieu, Chassieu, Meyzieux, Gênas, Pusignan,
--   Jonage et Jons », avec Saint-Bonnet-de-Mure et Saint-Laurent-de-Mure.
--
-- LE TROU. La base pose bien le canton rhodanien de Meyzieu (6937) au
-- 1968-01-01 pour Chassieu, Meyzieu, Jonage, Pusignan et les deux Mure, mais
-- laisse Décines-Charpieu (11670), Genas (15242) et Jons (17891) dans le
-- canton ISÉROIS de Meyzieu (3817) jusqu'au 1982-03-14 : un canton de l'Isère
-- qui ne contient plus que trois communes du Rhône.
--
-- LE GESTE. Sur [1968-01-01, 1982-03-14), les trois atomes passent de 3817 à
-- 6937 (même date que leurs voisines). En 1982, Décines et Genas vont au
-- canton de Décines-Charpieu, Jons reste à Meyzieu : déjà en base.
-- Circonscription : 38-05@1958 jusqu'en 1973, posée par `149`.
--
-- Réversible : `p150_trace`. Rejouable. Après `149`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p150_trace (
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
DELETE FROM membership m USING p150_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p150_trace WHERE quoi = 'ancien';
TRUNCATE p150_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p150_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1968-01-01'', DATE ''1982-03-14'')'

DROP TABLE IF EXISTS t150_coupe;
CREATE TEMP TABLE t150_coupe AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, m.periode
FROM   membership m
WHERE  m.atom_id IN ('11670', '15242', '17891') AND m.niveau = 'canton'
  AND  m.unit_id = '3817' AND m.periode && :fen;

DROP TABLE IF EXISTS t150_pose;
CREATE TEMP TABLE t150_pose AS
SELECT c.atom_id, c.unit_id, r AS periode
FROM   t150_coupe c, unnest(datemultirange(c.periode) - datemultirange(:fen)) r
UNION ALL
SELECT c.atom_id, '6937', c.periode * :fen FROM t150_coupe c;

DO $$
BEGIN
    IF (SELECT count(DISTINCT atom_id) FROM t150_coupe) <> 3
       AND NOT EXISTS (SELECT 1 FROM p150_trace) THEN
        RAISE EXCEPTION 'ATTENDU : trois atomes au canton 3817 sur la fenêtre';
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT atom_id, unit_id, lower(periode) AS du, upper(periode) AS au FROM t150_pose ORDER BY 1, 3;

\if :{?appliquer}
INSERT INTO p150_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t150_coupe;
DELETE FROM membership m USING t150_coupe c WHERE m.membership_id = c.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t150_pose
    WHERE NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p150_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\endif

\echo '=== Recette : le canton de Meyzieu (6937) au 1970-01-01 (attendu : 9 communes)'
SELECT count(*) AS atomes, string_agg(a.insee_geofla, ' ' ORDER BY a.insee_geofla) AS insee
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '6937' AND m.niveau = 'canton' AND m.periode @> DATE '1970-01-01';

\endif
-- fin du § 150
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 177 — ancien 177_mezidon_1973_1998.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e177
-- ============================================================================
-- histgis — cantons.sql § 177 : six communes de Mézidon-Canon sans
--           canton de 1973 à 1998
--
--   psql -d histgis -v etape=177 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=177 -f sql/cantons.sql
--
-- LES SIX : Crèvecœur-en-Auge (11072), Lécaude (12371), Monteille (23326),
-- Notre-Dame-de-Livaye (19718), Saint-Laurent-du-Mont (32875), Saint-Loup-de-
-- Fribois (33035). Dans Mézidon (1424) jusqu'au 1973-09-23 et dès le
-- 1998-03-15 ; rien entre les deux. `137` les classait « coexistent ».
--
-- LES TEXTES (lus le 9 décembre 2026) :
--   * décret 85-144 du 31 janvier 1985 (`acte_composition`, JO du 1er février
--     1985) : les six sont nommées dans Lisieux-III, avec douze autres
--     communes ; la base pose Lisieux-III (1449) aux douze dès le 1985-03-10 ;
--   * décret 91-210 du 27 février 1991 (`jorf_txt/JORF_19910228_51_col.txt`
--     l. 1455-1505) : « Il est CRÉÉ un canton de Lisieux-III » avec les douze
--     seulement et une portion de Lisieux ; Lisieux-II « modifié par voie de
--     conséquence ». Les six n'y sont pas. Effet au renouvellement de 1992.
--
-- CE QUI EST CERTAIN, quelle que soit la vie du décret de 1985 :
--   * 1973-09-23 → 1985-03-10 : aucun acte ne les déplace ; Mézidon avant et
--     après → 1424 ;
--   * 1992-03-22 → 1998-03-15 : 91-210 les laisse hors de Lisieux-III, et elles
--     sont dans Mézidon-Canon en 1998 → 1424.
-- CE QUI NE L'EST PAS, ET N'EST PAS POSÉ : 1985-03-10 → 1992-03-22. Si 85-144
-- a vécu, elles sont dans Lisieux-III (1449). Mais « il est créé un canton de
-- Lisieux-III » en 1991 suggère que le canton de 1985 n'existait plus
-- (annulation par le Conseil d'État ?) ; alors elles sont dans Mézidon et les
-- douze autres sont à tort dans 1449 de 1985 à 1992. Question à Adrien.
--
-- RÉVERSIBLE ET REJOUABLE : `p177_trace`. Département 14 seul.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p177_trace (
    membership_id bigint NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p177_trace t WHERE m.membership_id = t.membership_id;
DELETE FROM p177_trace;
\endif

DROP TABLE IF EXISTS t177_pose;
CREATE TEMP TABLE t177_pose AS
SELECT a.atom_id, '1424'::text AS unit_id, p.debut, p.fin
FROM   unnest(ARRAY['11072','12371','23326','19718','32875','33035']) a(atom_id)
CROSS  JOIN (VALUES ('1973-09-23'::date, '1985-03-10'::date),
                    ('1992-03-22'::date, '1998-03-15'::date)) p(debut, fin)
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
                     AND m.periode && daterange(p.debut, p.fin));

\echo '=== À poser (attendu : 12)'
SELECT * FROM t177_pose ORDER BY atom_id, debut;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'canton', debut, fin FROM t177_pose
  RETURNING membership_id)
INSERT INTO p177_trace (membership_id) SELECT membership_id FROM ins;
\endif

\echo '=== Recette : canton des six au 1er janvier 1980, 1988, 1995'
SELECT d::date, count(*) FILTER (WHERE m.unit_id = '1424') AS mezidon, count(m.atom_id) AS avec_canton
FROM   unnest(ARRAY['1980-01-01','1988-01-01','1995-01-01']::date[]) d
CROSS  JOIN unnest(ARRAY['11072','12371','23326','19718','32875','33035']) a(atom_id)
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> d
GROUP  BY 1 ORDER BY 1;
-- fin du § 177
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 184 — ancien 184_aveyron_1973_articles_3_4.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e184
-- ============================================================================
-- histgis — cantons.sql § 184 : les six communes de l'Aveyron
--           que le décret du 2 août 1973 déplace et que la base laissait sans
--           canton de 1973 à 1988
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=184 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=184 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=184 -f sql/cantons.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« vérifier le canton de Moyrazes en
-- 1825 », puis « à quel moment elle rejoint le canton de Sauveterre ? »).
--
-- L'ACTE. Décret n° 73-762 du 2 août 1973, JO du 4 août 1973, p. 8532-8533
-- (JORFTEXT000000858748 ; `jorf_txt/JORF_19730804_180_col.txt`, l. 2151-2215).
-- Art. 1 et 2 : Millau et Rodez coupés en deux. Art. 3 : Naucelle, Bozouls,
-- Espalion, Cassagnes-Bégonhès et Sauveterre-de-Rouergue « modifiés comme
-- suit » ; Sauveterre « prend le nom de Baraqueville-Sauveterre. Son chef-lieu
-- est transféré à Baraqueville ». Art. 4 : Camarès et Saint-Affrique modifiés.
-- Effet aux cantonales du 23 septembre 1973, comme pour les art. 1 et 2.
--
-- POURQUOI LA BASE LES LAISSAIT. `composition_jo.csv` (donc `acte_composition`)
-- n'a lu que les art. 1 et 2 : treize lignes, Millau et Rodez. Les communes que
-- les art. 3 et 4 font changer de canton avaient donc un canton à gauche
-- (l'ancien, jusqu'au 23 septembre 1973) et un autre à droite (celui du décret,
-- à partir du 25 septembre 1988), sans aucun acte lu entre les deux : `120` les
-- mettait dans `p120_reste` (`desaccord_sans_acte`), `137` dans `p137_reste`
-- (`coexistent`). Six trous, du 23 septembre 1973 au 25 septembre 1988 :
--
--   Moyrazes (12162)                Rodez              → Baraqueville-Sauveterre
--   Manhac (12137)                  Cassagnes-Bégonhès → Baraqueville-Sauveterre
--   Camboulazet (12045)             Naucelle           → Baraqueville-Sauveterre
--   Cabanès (12041)                 Sauveterre         → Naucelle
--   Gabriac (12106)                 Espalion           → Bozouls
--   Saint-Félix-de-Sorgues (12222)  Camarès            → Saint-Affrique
--
-- Le canton de droite est chaque fois celui du décret : ce fichier ne fait que
-- poser, dès l'effet du décret, ce que la base posait déjà à partir de 1988.
--
-- CE QUI EST ÉCRIT. La lecture des art. 3 et 4 tient dans `t184_decret`
-- (57 communes, sept cantons). Pour chacune, on pose son canton du décret sur
-- [1973-09-23, 1988-09-25), SEULEMENT DANS LES TROUS. La recette vérifie
-- ensuite que les 57 communes sont, au 1er janvier 1980, dans le canton du
-- décret — les 51 autres l'étaient déjà par `95`/`120`/`137`.
--
-- Garde : on refuse si un trou ne commence pas au 23 septembre 1973, ou si le
-- canton qui suit le trou n'est pas celui du décret (chaîne non fermée).
--
-- LES CIRCONSCRIPTIONS. Les six atomes n'avaient pas non plus de
-- circonscription du 23 septembre 1973 au 24 novembre 1986. Les
-- circonscriptions de l'ordonnance n° 58-945 sont faites des cantons de 1958 ;
-- un décret qui déplace une commune d'un canton à l'autre ne les touche pas.
-- C'est la règle que la base suit ailleurs : le 12 décembre 2026, des
-- communes entières qui changent de canton entre 1970 et 1980 pour un canton
-- d'une autre circonscription de 1958, 37 sur 38 gardent la leur. Chaque
-- atome garde donc sa circonscription de 1958 jusqu'au régime de 1986. Cinq
-- des six restent de toute façon dans la même (12-01 ou 12-03) ; seul Manhac
-- passe de Cassagnes-Bégonhès (12-03) à Baraqueville-Sauveterre (12-01) et
-- reste dans la 3e.
--
-- LE NOM. Le même article renomme le canton : « Ce canton prend le nom de
-- Baraqueville-Sauveterre ». `unit_version` ne portait ce nom qu'à partir de
-- 1999 (« Sauveterre » par défaut avant) ; on ajoute la version
-- [1973-09-23, 1999-01-01), comme Rodez-Est (1228) a la sienne.
--
-- Réversible : `p184_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p184_trace (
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
DELETE FROM membership m USING p184_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p184_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
TRUNCATE p184_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p184_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les art. 3 et 4, tels que le JO les donne (ordre du texte).
DROP TABLE IF EXISTS t184_decret;
CREATE TEMP TABLE t184_decret (art int, canton text, unit_id text, commune text, insee text, atom_id text);
INSERT INTO t184_decret VALUES
(3, 'Naucelle', '1222', 'Camjac', '12046', '6800'),
(3, 'Naucelle', '1222', 'Centrès', '12065', '7463'),
(3, 'Naucelle', '1222', 'Meljac', '12144', '21892'),
(3, 'Naucelle', '1222', 'Naucelle', '12169', '24608'),
(3, 'Naucelle', '1222', 'Quins', '12194', '28497'),
(3, 'Naucelle', '1222', 'Saint-Just-sur-Viaur', '12235', '32748'),
(3, 'Naucelle', '1222', 'Tauriac-de-Naucelle', '12276', '37135'),
(3, 'Naucelle', '1222', 'Cabanès', '12041', '6471'),
(3, 'Bozouls', '1203', 'Bozouls', '12033', '5531'),
(3, 'Bozouls', '1203', 'La Loubière', '12131', '20073'),
(3, 'Bozouls', '1203', 'Montrozier', '12157', '23854'),
(3, 'Bozouls', '1203', 'Rodelle', '12201', '29433'),
(3, 'Bozouls', '1203', 'Gabriac', '12106', '14958'),
(3, 'Espalion', '1212', 'Bessuéjouls', '12027', '3988'),
(3, 'Espalion', '1212', 'Castelnau-de-Mandailles', '12061', '7128'),
(3, 'Espalion', '1212', 'Le Cayrol', '12064', '7322'),
(3, 'Espalion', '1212', 'Espalion', '12096', '12994'),
(3, 'Espalion', '1212', 'Lassouts', '12124', '41441'),
(3, 'Espalion', '1212', 'Saint-Côme-d''Olt', '12216', '31015'),
(3, 'Cassagnes-Bégonhès', '1207', 'Arvieu', '12011', '2305'),
(3, 'Cassagnes-Bégonhès', '1207', 'Auriac-Lagast', '12015', '1902'),
(3, 'Cassagnes-Bégonhès', '1207', 'Calmont', '12043', '6610'),
(3, 'Cassagnes-Bégonhès', '1207', 'Cassagnes-Bégonhès', '12057', '7029'),
(3, 'Cassagnes-Bégonhès', '1207', 'Comps-la-Grand-Ville', '12073', '10051'),
(3, 'Cassagnes-Bégonhès', '1207', 'Sainte-Juliette-sur-Viaur', '12234', '31437'),
(3, 'Cassagnes-Bégonhès', '1207', 'Salmiech', '12255', '35176'),
(3, 'Baraqueville-Sauveterre', '1239', 'Baraqueville', '12056', '6914'),
(3, 'Baraqueville-Sauveterre', '1239', 'Boussac', '12032', '5405'),
(3, 'Baraqueville-Sauveterre', '1239', 'Gramond', '12113', '15924'),
(3, 'Baraqueville-Sauveterre', '1239', 'Colombiès', '12068', '9931'),
(3, 'Baraqueville-Sauveterre', '1239', 'Castanet', '12059', '7112'),
(3, 'Baraqueville-Sauveterre', '1239', 'Sauveterre-de-Rouergue', '12262', '35599'),
(3, 'Baraqueville-Sauveterre', '1239', 'Pradinas', '12189', '27876'),
(3, 'Baraqueville-Sauveterre', '1239', 'Moyrazès', '12162', '24370'),
(3, 'Baraqueville-Sauveterre', '1239', 'Manhac', '12137', '20896'),
(3, 'Baraqueville-Sauveterre', '1239', 'Camboulazet', '12045', '6661'),
(4, 'Camarès', '1204', 'Arnac-sur-Dourdou', '12009', '1286'),
(4, 'Camarès', '1204', 'Brusque', '12039', '6157'),
(4, 'Camarès', '1204', 'Camarès', '12044', '6630'),
(4, 'Camarès', '1204', 'Fayet', '12099', '13617'),
(4, 'Camarès', '1204', 'Gissac', '12109', '15564'),
(4, 'Camarès', '1204', 'Mélagues', '12143', '21875'),
(4, 'Camarès', '1204', 'Montagnol', '12147', '23068'),
(4, 'Camarès', '1204', 'Peux-et-Couffouleux', '12179', '26641'),
(4, 'Camarès', '1204', 'Sylvanès', '12274', '36358'),
(4, 'Camarès', '1204', 'Tauriac-de-Camarès', '12275', '37134'),
(4, 'Saint-Affrique', '1229', 'La Bastide-Pradines', '12022', '2860'),
(4, 'Saint-Affrique', '1229', 'Calmels-et-le-Viala', '12042', '6607'),
(4, 'Saint-Affrique', '1229', 'Roquefort-sur-Soulzon', '12203', '29627'),
(4, 'Saint-Affrique', '1229', 'Saint-Affrique', '12208', '30225'),
(4, 'Saint-Affrique', '1229', 'Saint-Izaire', '12228', '32387'),
(4, 'Saint-Affrique', '1229', 'Saint-Jean-d''Alcapiès', '12229', '32441'),
(4, 'Saint-Affrique', '1229', 'Saint-Rome-de-Cernon', '12243', '34500'),
(4, 'Saint-Affrique', '1229', 'Tournemire', '12282', '37882'),
(4, 'Saint-Affrique', '1229', 'Vabres-l''Abbaye', '12286', '38533'),
(4, 'Saint-Affrique', '1229', 'Versols-et-Lapeyre', '12292', '39581'),
(4, 'Saint-Affrique', '1229', 'Saint-Félix-de-Sorgues', '12222', '31745');

-- Les trous de canton de ces atomes dans la fenêtre du décret.
DROP TABLE IF EXISTS t184_pose;
CREATE TEMP TABLE t184_pose AS
SELECT d.atom_id, d.unit_id, d.commune, d.canton, r AS periode
FROM   t184_decret d,
       unnest(datemultirange(daterange('1973-09-23', '1988-09-25'))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = d.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int; ex text;
BEGIN
    IF (SELECT count(*) FROM t184_decret) <> 57 THEN
        RAISE EXCEPTION 'ATTENDU : 57 communes aux art. 3 et 4, trouvé %', (SELECT count(*) FROM t184_decret);
    END IF;
    -- unités : celles du département, au nom attendu
    SELECT count(*), min(d.unit_id) INTO n, ex FROM (SELECT DISTINCT unit_id FROM t184_decret) d
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = d.unit_id AND u.niveau = 'canton' AND u.dep = '12');
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE DANS LE 12 : %', ex; END IF;
    -- atomes : celui de la commune moderne en 1980
    SELECT count(*), min(d.commune) INTO n, ex FROM t184_decret d
     WHERE NOT EXISTS (SELECT 1 FROM commune_moderne c WHERE c.code = d.insee AND c.atom_id = d.atom_id
                        AND daterange(c.valid_from, c.valid_to) @> DATE '1980-01-01');
    IF n > 0 THEN RAISE EXCEPTION 'ATOME QUI N''EST PAS CELUI DE LA COMMUNE EN 1980 : % (p. ex. %)', n, ex; END IF;
    -- un trou doit commencer à l'effet du décret et se fermer sur le canton du décret
    SELECT count(*), min(p.commune) INTO n, ex FROM t184_pose p
     WHERE lower(p.periode) <> DATE '1973-09-23'
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                        AND m.valid_from = upper(p.periode) AND m.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'TROU QUI NE VA PAS DE L''EFFET AU CANTON DU DÉCRET : % (p. ex. %)', n, ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p184_trace) AND (SELECT count(*) FROM t184_pose) <> 6 THEN
        RAISE EXCEPTION 'ATTENDU : 6 trous (mesure du 12 décembre 2026), trouvé %', (SELECT count(*) FROM t184_pose);
    END IF;
END $$;

-- Circonscriptions : celle que l'atome porte la veille de l'effet, sur son
-- trou jusqu'au régime de 1986.
DROP TABLE IF EXISTS t184_circo;
CREATE TEMP TABLE t184_circo AS
SELECT d.atom_id, c.unit_id, d.commune, r AS periode
FROM   t184_decret d
JOIN   membership c ON c.atom_id = d.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1973-09-22',
       unnest(datemultirange(daterange('1973-09-23', '1986-11-24'))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = d.atom_id AND m.niveau = 'circo'),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int; ex text;
BEGIN
    -- le trou va de l'effet au régime de 1986, l'unité de 1958 vit encore
    SELECT count(*), min(p.commune) INTO n, ex FROM t184_circo p
     WHERE p.periode <> daterange('1973-09-23', '1986-11-24')
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'circo' AND u.segment_depuis = 1958)
        OR NOT (SELECT range_agg(v.periode) FROM unit_version v WHERE v.unit_id = p.unit_id) @> p.periode
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
                        AND m.valid_from = DATE '1986-11-24');
    IF n > 0 THEN RAISE EXCEPTION 'TROU DE CIRCONSCRIPTION INATTENDU : % (p. ex. %)', n, ex; END IF;
    -- Six trous sur la base de travail (mesure du 12 décembre 2026). Après un
    -- rebuild, `79` donne aux six communes leur canton de 1999 dès le
    -- 1982-03-14, et `113` pose alors lui-même leur circonscription de 1958
    -- jusqu'au 1986-11-24 : aucun trou, et la chaîne s'arrêtait ici
    -- (19 décembre 2026). Ce qu'on exige désormais, c'est le résultat : après la
    -- pose, chaque commune du décret a, du 1973-09-23 au 1986-11-24, la
    -- circonscription qu'elle portait la veille de l'effet, et elle seule.
    SELECT count(*), min(d.commune) INTO n, ex FROM t184_decret d
      JOIN membership c ON c.atom_id = d.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1973-09-22'
     WHERE coalesce((SELECT range_agg(m.periode) FROM membership m
                      WHERE m.atom_id = d.atom_id AND m.niveau = 'circo' AND m.unit_id = c.unit_id), '{}'::datemultirange)
           + coalesce((SELECT range_agg(p.periode) FROM t184_circo p WHERE p.atom_id = d.atom_id), '{}'::datemultirange)
           @> daterange('1973-09-23', '1986-11-24') IS NOT TRUE;
    IF n > 0 THEN
        RAISE EXCEPTION 'CIRCONSCRIPTION 1973-1986 AUTRE QUE CELLE DE LA VEILLE : % (p. ex. %)', n, ex;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM p184_trace) AND (SELECT count(*) FROM t184_circo) NOT IN (0, 6) THEN
        RAISE EXCEPTION 'ATTENDU : 6 trous de circonscription (ou aucun après un rebuild), trouvé %',
            (SELECT count(*) FROM t184_circo);
    END IF;
END $$;

\echo '=== Ce qui sera posé : cantons'
SELECT atom_id, commune, unit_id, canton, lower(periode) AS du, upper(periode) AS au
FROM   t184_pose ORDER BY canton, commune;
\echo '=== Ce qui sera posé : circonscriptions de 1958'
SELECT atom_id, commune, unit_id, lower(periode) AS du, upper(periode) AS au
FROM   t184_circo ORDER BY unit_id, commune;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t184_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', lower(periode), upper(periode) FROM t184_circo
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT '1239', 'Baraqueville-Sauveterre', DATE '1973-09-23', DATE '1999-01-01'
    WHERE  NOT EXISTS (SELECT 1 FROM unit_version WHERE unit_id = '1239'
                        AND periode && daterange('1973-09-23', '1999-01-01'))
    RETURNING unit_version_id, unit_id, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'unit_version', unit_version_id::text, unit_id, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p184_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : les six atomes, canton et circonscription aux jalons (attendu : rien de vide)'
SELECT d.commune, j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = d.atom_id AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = d.atom_id AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   t184_decret d,
       (VALUES (DATE '1973-01-01'), (DATE '1980-01-01'), (DATE '1987-01-01'), (DATE '1990-01-01')) j(jour)
WHERE  d.atom_id IN ('24370', '20896', '6661', '6471', '14958', '31745')
ORDER  BY d.commune, j.jour;

\echo '=== Recette : communes des art. 3 et 4 qui ne sont PAS au 1er janvier 1980 dans le canton du décret (attendu après pose : aucune)'
SELECT d.commune, d.canton,
       (SELECT string_agg(m.unit_id, ',') FROM membership m
         WHERE m.atom_id = d.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1980-01-01') AS canton_1980
FROM   t184_decret d
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = d.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = d.unit_id AND m.periode @> DATE '1980-01-01')
ORDER  BY d.canton, d.commune;

\echo '=== Recette : sept cantons au 1er janvier 1980 (attendu : 8, 5, 6, 7, 10, 10, 11 communes ; 1239 nommé Baraqueville-Sauveterre)'
SELECT s.unit_id, s.nom, s.n_atomes
FROM   snapshot(DATE '1980-01-01', 'canton') s
WHERE  s.unit_id IN (SELECT DISTINCT unit_id FROM t184_decret)
ORDER  BY s.unit_id;

\endif
-- fin du § 184
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 185 — ancien 185_coudoux_berre_1973_1992.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e185
-- ============================================================================
-- histgis — cantons.sql § 185 : Coudoux (13118), resté dans le
--           canton de Berre-l'Étang de 1973 à 1992, que la base laissait sans
--           canton ni circonscription
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=185 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=185 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=185 -f sql/cantons.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« il y a plein de trous dans les
-- Bouches-du-Rhône »). Mesuré sur l'export web du 8 décembre : hors Marseille
-- (trous déclarés, voir JOURNAL), le seul blanc de terre ferme est Coudoux,
-- 12 km², sur les cartes cantonales de 1973 à 1991 et les circonscriptions de
-- 1973 à 1985.
--
-- LE TROU. `N13118` (Coudoux, créée le 12 mai 1950) est dans Berre-l'Étang
-- (1306) jusqu'au 23 septembre 1973, dans Pélissanne (1351) à partir du
-- 22 mars 1992, et rien entre les deux. `120` l'a laissé dans `p120_reste`
-- (`1306` à gauche, `1351` à droite, acte de 1991 seulement), `137` dans
-- `p137_reste` (`fraction_desaccord`).
--
-- POURQUOI BERRE. Le seul décret de 1973 qui touche le département est le
-- décret n° 73-812 du 16 août 1973 (JO du 17 août ; `jorf_txt/
-- JORF_19730817_190_col.txt`, l. 922-1300) : il redécoupe Marseille et
-- Allauch (art. 1) et crée le canton de Marignane (art. 2 : Marignane,
-- Carry-le-Rouet, Châteauneuf-lès-Martigues, Gignac-la-Nerthe,
-- Ensuès-la-Redonne, Le Rove, Saint-Victoret, Sausset-les-Pins), pris sur
-- Martigues seul (art. 3). Berre n'y est pas nommé, Coudoux non plus. Ses
-- voisines de Berre — Rognac, Velaux, Ventabren, La Fare — y restent dans la
-- base sur [1973-09-23, 1992-03-22). Coudoux n'en sort que par le décret du
-- 27 février 1991 qui crée Pélissanne (`composition_legifrance.csv`,
-- JORFTEXT000000718411), effet aux cantonales du 22 mars 1992 : c'est la
-- borne que la base porte déjà.
--
-- LA CIRCONSCRIPTION. Règle de la base (voir `184`) : un changement de canton
-- ne change pas la circonscription de 1958 ; ici le canton ne change même
-- pas. Coudoux garde donc la 10e (13-10@1958), comme Berre et ses voisines,
-- jusqu'au régime de 1986, où il est déjà en 13-11@1986.
--
-- Garde : on refuse si le trou n'est plus exactement celui mesuré le
-- 12 décembre 2026, ou si la chaîne ne se ferme pas sur 1351 / 13-11@1986.
--
-- Réversible : `p185_trace`. Rejouable. Après `184`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p185_trace (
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
DELETE FROM membership m USING p185_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p185_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p185_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Ce qu'on pose, et la chaîne qui doit l'encadrer.
DROP TABLE IF EXISTS t185_pose;
CREATE TEMP TABLE t185_pose (atom_id text, niveau text, unit_id text, du date, au date,
                             avant text, apres text);
INSERT INTO t185_pose VALUES
('N13118', 'canton', '1306',       '1973-09-23', '1992-03-22', '1306',       '1351'),
('N13118', 'circo',  '13-10@1958', '1973-09-23', '1986-11-24', '13-10@1958', '13-11@1986');

-- Les trous réels de l'atome sur ces fenêtres.
DROP TABLE IF EXISTS t185_trou;
CREATE TEMP TABLE t185_trou AS
SELECT p.*, r AS periode
FROM   t185_pose p,
       unnest(datemultirange(daterange(p.du, p.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int;
BEGIN
    -- l'atome est bien celui de Coudoux sur toute la fenêtre
    IF NOT EXISTS (SELECT 1 FROM commune_moderne c WHERE c.code = '13118' AND c.atom_id = 'N13118'
                    AND daterange(c.valid_from, c.valid_to) @> daterange('1973-09-23', '1992-03-22')) THEN
        RAISE EXCEPTION 'N13118 N''EST PLUS L''ATOME DE COUDOUX SUR 1973-1992';
    END IF;
    -- les unités existent et d'autres atomes les portent sur toute la fenêtre
    -- (ni 1306 ni 13-10@1958 n'ont de `unit_version` sur 1941-1999 : le nom
    -- manque, pas l'unité)
    SELECT count(*) INTO n FROM t185_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau AND u.dep = '13')
        OR NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.unit_id = p.unit_id AND m.niveau = p.niveau AND m.atom_id <> p.atom_id)
                        @> daterange(p.du, p.au), false);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU INHABITÉE SUR LA FENÊTRE : %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p185_trace) THEN
        -- le trou est entier, et la chaîne se ferme des deux côtés
        SELECT count(*) INTO n FROM t185_trou t
         WHERE t.periode = daterange(t.du, t.au)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                        AND m.valid_to = t.du AND m.unit_id = t.avant)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                        AND m.valid_from = t.au AND m.unit_id = t.apres);
        IF n <> 2 OR (SELECT count(*) FROM t185_trou) <> 2 THEN
            RAISE EXCEPTION 'ATTENDU : 2 trous entiers encadrés par 1306/1351 et 13-10@1958/13-11@1986 (mesure du 12 décembre 2026), trouvé % sur %',
                n, (SELECT count(*) FROM t185_trou);
        END IF;
    END IF;
    -- les voisines de Berre sont bien dans 1306 au 1er janvier 1980
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE c.code IN ('13037', '13081', '13112', '13114', '13117')
       AND daterange(c.valid_from, c.valid_to) @> DATE '1980-01-01'
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = '1306' AND m.periode @> DATE '1980-01-01');
    IF n <> 5 THEN RAISE EXCEPTION 'ATTENDU : 5 voisines dans Berre-l''Étang en 1980, trouvé %', n; END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au FROM t185_trou ORDER BY niveau;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t185_trou
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p185_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p185_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : Coudoux aux jalons (attendu : rien de vide de 1955 à 2012)'
SELECT j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = 'N13118' AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = 'N13118' AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   (VALUES (DATE '1972-01-01'), (DATE '1975-01-01'), (DATE '1985-01-01'), (DATE '1988-01-01'),
               (DATE '1991-01-01'), (DATE '1993-01-01'), (DATE '2012-01-01')) j(jour)
ORDER  BY j.jour;

\endif
-- fin du § 185
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 187 — ancien 187_romegoux_dompierre_perigny.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e187
-- ============================================================================
-- histgis — cantons.sql § 187 : Romegoux (17302) dans
--           Saint-Porchaire de 1955 à 1985 ; Dompierre-sur-Mer (17142) et
--           Périgny (17274) dans les cantons de La Rochelle de 1973 à 1985
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=187 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=187 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=187 -f sql/cantons.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« trou ROMEGOUX, Dompierre-sur-Mer »).
--
-- ROMEGOUX (`29529`). Dans Saint-Porchaire (1732) de 1815 à 1955 (COG de 1872
-- à 1932) et de 1985 à 2015 (COG de 1999 à 2011) ; rien de 1955 à 1968 ;
-- Saint-Savinien (1733) de 1968 au 23 septembre 1973 ; rien de 1973 à 1985.
--   - 1955-1968 : la commune manque à l'OCR du COG 1954 (ni `communes_1954`,
--     ni `non_apparies_1954`, ni `ocr_brut`) ; `137` l'a laissée
--     (`desaccord_sans_acte`, Saint-Porchaire à gauche, Saint-Savinien à
--     droite).
--   - 1968-1973 : Saint-Savinien vient du seul COG de 1968
--     (`cog1968/communes_1968_fusion.csv` l. 6384 : canton 33 à la majorité
--     de deux lectures, l'autre lisant 32 = Saint-Porchaire). Aucun acte ne
--     nomme Romegoux (`jorf_txt`, `cantons/*.csv`) : ni pour l'en faire sortir
--     de Saint-Porchaire, ni pour l'y faire revenir en 1985. Romegoux touche
--     cinq communes de Saint-Porchaire et une seule de Saint-Savinien. On lit
--     donc 32 : la commune reste à Saint-Porchaire, et la ligne de 1968 est
--     RETIRÉE (deux lignes, `415038` et `516790`, gardées dans la trace).
--   - 1973-1985 : même trou, fermé par la même lecture.
--   - Circonscription : rien de 1955 à 1958, faute de canton (`142` part du
--     canton). Liste départementale `L1701@1945`, comme avant 1955. De 1958
--     à 1986, la base porte déjà 17-03@1958, celle de Saint-Porchaire comme de
--     Saint-Savinien : rien à changer.
--
-- DOMPIERRE-SUR-MER (`12013`) ET PÉRIGNY (`26484`). Dans La Rochelle-Est
-- (1723) jusqu'au 23 septembre 1973, dans La Rochelle-VIII (1749) depuis le
-- 10 mars 1985 (décret 85-128, COG 1999), rien entre les deux. `137` les a
-- laissées (`canton_nomme_introuvable` : il cherchait « La Rochelle-VI II »,
-- coquille de l'OCR pour VIII). Deux décrets les nomment pourtant :
--   - décret n° 73-655 du 13 juillet 1973, art. 2 (JO du 17 juillet ;
--     `jorf_txt/JORF_19730717_164_col.txt`, l. 1303-1334) : Dompierre dans
--     La Rochelle-II, Périgny dans La Rochelle-IV. Les unités de ce régime
--     sont celles des fractions de La Rochelle (`cartes/coupes_ville.csv`,
--     17300-1973-A à C : « #1723 (I), #1724 (II), #1741 (III), #1742 (IV) ») :
--     Dompierre → 1724, Périgny → 1742, sur [1973-09-23, 1982-03-14).
--   - décret n° 82-26 du 15 janvier 1982, art. 1er (JO du 16 janvier ;
--     `jorf_txt/JORF_19820116_13_col.txt`, l. 1086-1094) : La Rochelle-V
--     « comprenant les communes d'Esnandes, Marsilly, Saint-Xandre,
--     Puilboreau, Dompierre-sur-Mer et Périgny ». La base y met déjà les
--     quatre premières (1744) : les deux autres → 1744 sur
--     [1982-03-14, 1985-03-10).
--   Circonscription : 17-01@1958 sur 1958-1986, déjà posée.
--
-- NON TOUCHÉ, signalé : sur [1973-09-23, 1982-03-14), la base garde pour les
-- communes rurales les cantons d'avant 1973 (Est = 1723, Ouest = 1724). Elle
-- met donc Angoulins, Aytré, Châtelaillon-Plage, Lagord et Puilboreau dans
-- 1723, qui est La Rochelle-I pour les fractions, alors que le décret 73-655
-- met Lagord et Puilboreau dans II (1724) et les trois autres dans IV (1742).
-- Ce ne sont pas des trous ; à trancher à part.
--
-- Garde : on refuse si les trous ne sont plus exactement ceux mesurés le
-- 12 décembre 2026, si la chaîne ne se ferme pas, ou si les voisines
-- nommées par le décret de 1982 ne sont pas dans 1744 au 1er janvier 1983.
--
-- Réversible : `p187_trace` (le défaire remet les deux lignes de 1968).
-- Rejouable. Après `186`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p187_trace (
    quoi text NOT NULL,              -- 'membership' (posé), 'retire'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p187_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p187_trace WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = p187_trace.cle::bigint);
TRUNCATE p187_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p187_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Ce qu'on retire : Romegoux dans Saint-Savinien, lecture 33 du COG de 1968.
DROP TABLE IF EXISTS t187_retire;
CREATE TEMP TABLE t187_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM membership
 WHERE atom_id = '29529' AND niveau = 'canton' AND unit_id = '1733'
   AND periode && daterange('1955-01-01', '1985-03-10');

-- Ce qu'on pose, et la chaîne qui doit l'encadrer (avant / après, sur la
-- base une fois le retrait fait).
DROP TABLE IF EXISTS t187_pose;
CREATE TEMP TABLE t187_pose (atom_id text, niveau text, unit_id text, du date, au date);
INSERT INTO t187_pose VALUES
-- Romegoux
('29529', 'canton', '1732',       '1955-01-01', '1968-01-01'),
('29529', 'canton', '1732',       '1968-01-01', '1973-09-23'),
('29529', 'canton', '1732',       '1973-09-23', '1985-03-10'),
('29529', 'circo',  'L1701@1945', '1955-01-01', '1958-01-01'),
-- Dompierre-sur-Mer
('12013', 'canton', '1724',       '1973-09-23', '1982-03-14'),
('12013', 'canton', '1744',       '1982-03-14', '1985-03-10'),
-- Périgny
('26484', 'canton', '1742',       '1973-09-23', '1982-03-14'),
('26484', 'canton', '1744',       '1982-03-14', '1985-03-10');

-- Les trous réels de chaque atome sur ces fenêtres, retrait compris.
DROP TABLE IF EXISTS t187_trou;
CREATE TEMP TABLE t187_trou AS
SELECT p.*, r AS periode
FROM   t187_pose p,
       unnest(datemultirange(daterange(p.du, p.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                             AND m.membership_id NOT IN (SELECT membership_id FROM t187_retire)),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int;
BEGIN
    -- les atomes sont bien ceux des trois communes sur toute la fenêtre
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE (c.code, c.atom_id) IN (('17302', '29529'), ('17142', '12013'), ('17274', '26484'))
       AND daterange(c.valid_from, c.valid_to) @> daterange('1955-01-01', '1985-03-10');
    IF n <> 3 THEN RAISE EXCEPTION 'ATOMES DE ROMEGOUX / DOMPIERRE / PÉRIGNY CHANGÉS : % sur 3', n; END IF;
    -- les unités existent dans le 17 et d'autres atomes les portent sur toute la fenêtre
    SELECT count(*) INTO n FROM t187_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau AND u.dep = '17')
        OR NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.unit_id = p.unit_id AND m.niveau = p.niveau AND m.atom_id <> p.atom_id)
                        @> daterange(p.du, p.au), false);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU INHABITÉE SUR LA FENÊTRE : %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p187_trace) THEN
        -- le retrait est exactement Saint-Savinien sur [1968-01-01, 1973-09-23)
        IF (SELECT count(*) FROM t187_retire) <> 2
           OR (SELECT range_agg(daterange(valid_from, valid_to)) FROM t187_retire)
              <> datemultirange(daterange('1968-01-01', '1973-09-23')) THEN
            RAISE EXCEPTION 'ATTENDU : Romegoux dans 1733 sur [1968-01-01, 1973-09-23) en deux lignes (mesure du 12 décembre 2026)';
        END IF;
        -- chaque fenêtre est un trou entier
        SELECT count(*) INTO n FROM t187_trou t WHERE t.periode = daterange(t.du, t.au);
        IF n <> 8 OR (SELECT count(*) FROM t187_trou) <> 8 THEN
            RAISE EXCEPTION 'ATTENDU : 8 fenêtres vides entières (mesure du 12 décembre 2026), trouvé % sur %',
                n, (SELECT count(*) FROM t187_trou);
        END IF;
        -- la chaîne se ferme : 1732 / L1701@1945 / 1723 avant, 1732 / 17-03@1958 / 1749 après
        SELECT count(*) INTO n FROM (VALUES
            ('29529', 'canton', DATE '1955-01-01', '1732', DATE '1985-03-10', '1732'),
            ('29529', 'circo',  DATE '1955-01-01', 'L1701@1945', DATE '1958-01-01', '17-03@1958'),
            ('12013', 'canton', DATE '1973-09-23', '1723', DATE '1985-03-10', '1749'),
            ('26484', 'canton', DATE '1973-09-23', '1723', DATE '1985-03-10', '1749')) c(a, niv, du, avant, au, apres)
         WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.a AND m.niveau = c.niv
                        AND m.valid_to = c.du AND m.unit_id = c.avant)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.a AND m.niveau = c.niv
                        AND m.valid_from = c.au AND m.unit_id = c.apres);
        IF n <> 4 THEN RAISE EXCEPTION 'ATTENDU : 4 chaînes fermées, trouvé %', n; END IF;
    END IF;
    -- Esnandes, Marsilly, Saint-Xandre, Puilboreau dans La Rochelle-V (1744) au 1er janvier 1983
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE c.code IN ('17153', '17222', '17414', '17291')
       AND daterange(c.valid_from, c.valid_to) @> DATE '1983-01-01'
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = '1744' AND m.periode @> DATE '1983-01-01');
    IF n <> 4 THEN RAISE EXCEPTION 'ATTENDU : 4 voisines dans 1744 en 1983, trouvé %', n; END IF;
END $$;

\echo '=== Ce qui sera retiré'
SELECT * FROM t187_retire ORDER BY valid_from;
\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au FROM t187_trou ORDER BY atom_id, niveau, du;

\if :{?appliquer}
INSERT INTO p187_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t187_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t187_retire);
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t187_trou
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p187_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p187_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : les trois communes aux jalons (attendu : rien de vide de 1945 à 2012)'
SELECT c.code, j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = c.atom_id AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = c.atom_id AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   (VALUES ('17302', '29529'), ('17142', '12013'), ('17274', '26484')) c(code, atom_id),
       (VALUES (DATE '1950-01-01'), (DATE '1956-01-01'), (DATE '1960-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1983-01-01'), (DATE '1990-01-01'), (DATE '2012-01-01')) j(jour)
ORDER  BY c.code, j.jour;

\endif
-- fin du § 187
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 197 — ancien 197_etang_de_berre.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e197
-- ============================================================================
-- histgis — cantons.sql § 197 : l'étang de Berre n'est le sol d'aucune
--           commune ; la partition ne le donne plus à Berre-l'Étang de 1992
--           à 2012
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=197 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=197 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=197 -f sql/cantons.sql
--
-- Signalé par Adrien le 14 décembre 2026 (« enlever l'étang de Berre de 1992
-- à 2012 »). Le JOURNAL du 12 décembre l'avait noté : « blanc jusqu'en 1991
-- et couvert ensuite. Aucun polygone source, ANR ou GEOFLA, ne le contient :
-- sa présence tardive vient de la partition (`84`) ».
--
-- LE MÉCANISME, mesuré sur `partition_un_dep(…, '13')` :
--   * 1990 : l'étang touche la mer par le chenal de Caronte. Le treillis ne
--     ferme pas un trou ouvert : pas de face, la carte est blanche ;
--   * 1995 : Martigues (21437#1325, #1350) et Istres (17661#1311, #1349) sont
--     en fractions du 22 mars 1992 au 1er janvier 2013. Une fraction n'a pas
--     d'ANR à elle et tombe sur son repli GEOFLA ; celui de Martigues
--     (75,2 km², d'un seul tenant) enjambe le chenal. L'étang devient une face
--     fermée de 154,8 km², orpheline, que le comblement (§ e de `84`) donne
--     d'un bloc au voisin de plus long bord : Berre-l'Étang (3843), 43,8 km²
--     dessinés sur 198,6.
-- C'est la SEULE face comblée du département en 1995 qu'aucun polygone ANR
-- d'aucune date ni aucun polygone GEOFLA ne couvre ; les autres (≤ 0,45 km²)
-- sont des lisières entre sources.
--
-- LE REMÈDE. `84` lit désormais `plan_eau` : une face orpheline dont le point
-- intérieur y tombe reste blanche (motif `eau`). Ce fichier y pose l'étang,
-- pris tel que le treillis le ferme en 1995 — la face même qui était comblée.
-- Il n'écrit rien d'autre : `membership`, `atom_geom`, `atom_geom_anr`
-- intacts. Avant 1992 rien ne change (pas de face). Après, l'étang est blanc
-- aux deux niveaux, canton et circonscription.
--
-- Garde : on refuse si la face qui porte le point de l'étang n'a plus
-- 154,8 km² (± 1), ou si un polygone source la couvre.
--
-- Prérequis : `84` du 14 décembre 2026 ou après (table `plan_eau`, motif
-- `eau`). Réversible : `p197_trace`. Rejouable. À jouer AVANT tout export du
-- 13 ; l'export de 1992-2012 est à refaire après.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.plan_eau') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : plan_eau absente — rejouer sql/anr.sql § 84 (14 décembre 2026 ou après) puis 99.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS p197_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM plan_eau e USING p197_trace t
 WHERE t.quoi = 'plan_eau' AND t.cle = e.nom;
TRUNCATE p197_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, cle, pose FROM p197_trace ORDER BY 1, 2;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Le treillis du 13 en 1995. Ses tables sont ON COMMIT DROP : on les lit dans
-- le même bloc que l'appel, qui tient en une transaction avec ou sans `-1`.
DROP TABLE IF EXISTS t197_etang;
DO $$
BEGIN
    PERFORM count(*) FROM partition_un_dep('1995-01-01', '13');
    CREATE TEMP TABLE t197_etang AS
    WITH centre AS (SELECT ST_Transform(ST_SetSRID(ST_Point(5.12, 43.47), 4326), 2154) AS g)
    SELECT f.fid, f.pid, f.motif, ST_Multi(f.geom)::geometry(MultiPolygon, 2154) AS geom,
           ST_Area(f.geom) / 1e6 AS km2,
           EXISTS (SELECT 1 FROM atom_geom_anr a WHERE a.geom && f.geom AND ST_Intersects(a.geom, f.pt)) AS anr,
           EXISTS (SELECT 1 FROM atom_geom a WHERE a.geom && f.geom AND ST_Intersects(a.geom, f.pt)) AS geofla
    FROM   t84_face f, centre c
    WHERE  ST_Intersects(f.geom, c.g);
END $$;

\echo '=== La face qui porte l''étang en 1995 (attendu : 1 face, ≈ 154,8 km², ni ANR ni GEOFLA)'
SELECT fid, pid, motif, round(km2::numeric, 3) AS km2, anr, geofla FROM t197_etang;

DO $$
DECLARE n int; a numeric;
BEGIN
    SELECT count(*), max(km2) INTO n, a FROM t197_etang;
    IF n <> 1 THEN RAISE EXCEPTION 'ATTENDU : une seule face au centre de l''étang, trouvé %', n; END IF;
    IF a NOT BETWEEN 153.8 AND 155.8 THEN
        RAISE EXCEPTION 'ATTENDU : 154,8 km² (mesure du 14 décembre 2026), trouvé %', round(a, 3);
    END IF;
    IF EXISTS (SELECT 1 FROM t197_etang WHERE anr OR geofla) THEN
        RAISE EXCEPTION 'UN POLYGONE SOURCE COUVRE LA FACE : ce n''est plus un trou, ne rien poser';
    END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO plan_eau (nom, geom, note)
    SELECT 'etang_de_berre', geom,
           'Face fermée du treillis de 84, 13, 1995-01-01 : couverte par aucun polygone ANR ni GEOFLA (197, 14 décembre 2026).'
    FROM   t197_etang
    ON CONFLICT (nom) DO NOTHING
    RETURNING nom)
INSERT INTO p197_trace (quoi, cle) SELECT 'plan_eau', nom FROM ins;
\echo '=== Trace'
SELECT quoi, cle FROM p197_trace;
\endif

\endif
-- fin du § 197
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 210 — ancien 210_saint_lucien_1955_1973.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e210
-- ============================================================================
-- histgis — cantons.sql § 210 : Saint-Lucien (76601, atome 33057)
--           dans le canton d'Argueil de 1955 à son absorption en 1973
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=210 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=210 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=210 -f sql/cantons.sql
--   AVANT `209` (qui ne trouverait alors plus rien à poser pour elle).
--
-- LE TROU. Saint-Lucien est dans le canton d'Argueil (7601) jusqu'au
-- 1er janvier 1955, puis sans rien jusqu'à sa fin. ANR la dessine jusqu'au
-- 1er janvier 1973, le COG la fait finir le 1er juin 1973 (`commune_moderne`).
-- C'est l'un des deux atomes « sans relais » de `diag_series_closes.sql`
-- (RESTE_A_FAIRE § 8) : son trou n'a pas de bord droit sur lui-même, et `137`
-- ne l'a donc pas vu (absent de `p137_reste`).
--
-- LES DEUX BOUTS.
--   * À gauche : le recensement de 1954 la lit dans le canton 01 de
--     l'arrondissement 1 (`cog1954/communes_1954.csv`, l. 773, « St-Lucien »),
--     soit Argueil ; la base la pose dans 7601 jusqu'au 1955-01-01.
--   * À droite : l'absorbante. Son sol est repris en 1973 par Sigy-en-Bray
--     (76676, atome 36335 ; ANR, 9,1 km² de recouvrement), qui est dans 7601
--     sans interruption de 1941 à 1992.
--   * Aucun acte du disque ne la nomme entre les deux (`jorf_txt` : une cession
--     de terrain domanial en 1951, rien de cantonal ; `cantons/*.csv` : rien).
-- Les deux bouts portent le même canton : c'est la règle de `95` / `97`.
--
-- CE QUI EST POSÉ.
--   * canton 7601 sur [1955-01-01, 1973-06-01) ;
--   * circonscription L7601@1945 sur [1955-01-01, 1958-01-01) (liste
--     départementale) et 76-10@1958 sur [1958-01-01, 1973-06-01), celle de
--     Sigy-en-Bray et des quatorze communes du canton d'Argueil en 1965.
--
-- Réversible, rejouable : `p210_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p210_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t210_pose;
CREATE TEMP TABLE t210_pose (atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t210_pose VALUES
  ('33057', '7601',       'canton', '1955-01-01', '1973-06-01'),
  ('33057', 'L7601@1945', 'circo',  '1955-01-01', '1958-01-01'),
  ('33057', '76-10@1958', 'circo',  '1958-01-01', '1973-06-01');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p210_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p210_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t210_pose p JOIN membership m
        ON m.atom_id = p.atom_id AND m.niveau = p.niveau
       AND m.periode && daterange(p.du, p.au);
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s) pour Saint-Lucien', n;
    END IF;
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '36335' AND niveau = 'canton' AND unit_id = '7601'
       AND periode @> daterange('1955-01-01', '1973-06-01');
    IF n <> 1 THEN
        RAISE EXCEPTION 'PRÉREQUIS : Sigy-en-Bray (36335) n''est plus dans 7601 de 1955 à 1973';
    END IF;
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '33057' AND niveau = 'canton' AND unit_id = '7601'
       AND upper(periode) = DATE '1955-01-01';
    IF n <> 1 THEN
        RAISE EXCEPTION 'PRÉREQUIS : Saint-Lucien ne finit plus dans 7601 au 1955-01-01';
    END IF;
END $$;

\echo '=== À poser'
SELECT * FROM t210_pose ORDER BY niveau, du;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t210_pose
    RETURNING membership_id)
INSERT INTO p210_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p210_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : Saint-Lucien 1950-1975 (attendu : 7601 continu jusqu''au 1973-06-01)'
SELECT niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id = '33057' AND valid_to > '1950-01-01'
 ORDER BY niveau, valid_from;

\endif
-- fin du § 210
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 211 — ancien 211_notes_1954_transferts.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e211
-- ============================================================================
-- histgis — cantons.sql § 211 : trous de canton 1941-1968 comblés
--           par les transferts que datent les notes du recensement de 1954
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=211 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=211 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=211 -f sql/cantons.sql
--   Après `210`, AVANT `209` (il pose lui-même la liste 1945-1958 de ses atomes).
--
-- LA SOURCE. Les renvois de bas de page du volume « Population de la France,
-- recensement de 1954 » (`cog1954/ocr_brut`) : « Par décret du …, la commune
-- de X, qui était rattachée au canton de A, est désormais rattachée au canton
-- de B. » 64 transferts relevés à la main dans `cog1954/notes_transferts_1954.csv`
-- (page, date du décret, A, B) ; confrontés à la base dans
-- `build/diag/notes_1954_confrontees.csv` (19 décembre).
--
-- CE QUE DIT LA CONFRONTATION.
--   * 32 sont déjà en base, à quelques jours près (date de parution estimée
--     par `cantons/transferts_tables_jo.csv`) : rien à faire ;
--   * 28 tombent dans un trou : A jusqu'au 1941-01-01, puis rien jusqu'à B en
--     1954, 1968, 1972 ou 1985 (trous de `137`, RESTE § 1). Le décret est
--     l'acte, B l'absorbante, A le bord gauche : on comble ;
--   * 2 communes non retrouvées (Sainte-Suzanne-en-Bauptois, Zollingen) ;
--   * restent hors de ce passage : Arthenas (39), Dossenheim-sur-Zinsel et
--     Neuwiller-lès-Saverne (67), date du décret illisible ; le bord gauche de
--     Blonville-sur-Mer et Tourgéville (14), que l'acte dit à Dozulé quand la
--     base les met à Pont-l'Évêque jusqu'en 1941 (seul le côté droit, à
--     Trouville, est posé).
--
-- CE QUI EST POSÉ, POUR CHAQUE CAS.
--   * canton A sur [1941-01-01, décret) si le trou commence au 1941-01-01 ;
--   * canton B sur [décret, première appartenance suivante), qui doit être B
--     (sinon REFUS) ; à Carpiquet le bord gauche reste celui de la base
--     (1947-11-21, parution au JO) et B est Caen-Ouest (1409), le « Caen
--     2e canton » de la table du JO ;
--   * la liste départementale L<dep>01@1945 sur la part de [1945, 1958) ;
--   * sur la part postérieure au 1958-01-01, la circonscription de 1958 que
--     portent tous les autres atomes du canton B au début ET à la fin du
--     segment (si elles ne sont pas une seule, rien n'est posé).
-- Rien n'est posé là où l'atome a déjà une appartenance du même niveau.
--
-- LA DATE. La bascule est à la date du décret. Les transferts déjà en base
-- basculent à la parution au JO, quelques jours après (date estimée par la
-- page de la table analytique) ; `164` avait pris pour Senneville-sur-Fécamp
-- le jalon du 1955-01-01 (décret du 24 août 1953), qu'on ne touche pas ici.
--
-- Réversible, rejouable : `p211_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p211_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t211_cas;
CREATE TEMP TABLE t211_cas (
    atom_id text, insee text, commune text, page text, decret date,
    avant text,        -- canton A (NULL : bord gauche non posé)
    apres text         -- canton B
);
INSERT INTO t211_cas VALUES
  ('4556',  '14079', 'Blonville-sur-Mer',           'p0185', '1949-04-22', NULL,   '1435'),
  ('37853', '14701', 'Tourgéville',                 'p0185', '1949-04-22', NULL,   '1435'),
  ('6975',  '14137', 'Carpiquet',                   'p0187', '1947-11-12', NULL,   '1409'),
  ('41075', '16422', 'Vouzan',                      'p0213', '1953-10-09', '1628', '1603'),
  ('8049',  '21142', 'Chanceaux',                   'p0248', '1950-08-07', '2136', '2130'),
  ('30433', '24528', 'Sceau-Saint-Angel',           'p0284', '1950-10-18', '2409', '2426'),
  ('8865',  '26089', 'Chaudebonne',                 'p0300', '1949-09-29', '2617', '2618'),
  ('29471', '26287', 'Roynac',                      'p0304', '1948-06-21', '2608', '2615'),
  ('30757', '26297', 'Saint-Bonnet-de-Valclérieux', 'p0304', '1947-01-16', '2611', '2621'),
  ('31433', '26306', 'Sainte-Jalle',                'p0304', '1947-01-16', '2603', '2618'),
  ('8967',  '27153', 'Chauvincourt',                'p0309', '1947-06-23', '2720', '2715'),
  ('25600', '31403', 'Ondes',                       'p0352', '1947-05-05', '3114', '3115'),
  ('23594', '32288', 'Montiron',                    'p0361', '1951-11-26', '3226', '3209'),
  ('36667', '36218', 'Sougé',                       'p0397', '1950-09-11', '3610', '3606'),
  ('13743', '37106', 'La Ferrière',                 'p0401', '1951-10-31', '3717', '3706'),
  ('18920', '40147', 'Laurède',                     'p0431', '1948-06-16', '4012', '4014'),
  ('33549', '40275', 'Saint-Maurice-sur-Adour',     'p0433', '1948-12-06', '4022', '4007'),
  ('9670',  '42066', 'Cleppé',                      'p0442', '1948-05-10', '4202', '4207'),
  ('24701', '42155', 'Nervieux',                    'p0442', '1948-05-10', '4202', '4207'),
  ('27465', '42174', 'Poncins',                     'p0442', '1948-05-10', '4202', '4207'),
  ('7024',  '46061', 'Cassagnes',                   'p0469', '1954-05-10', '4607', '4623'),
  ('40423', '55581', 'Willeroncourt',               'p0562', '1949-09-08', '5505', '5511'),
  ('6288',  '76055', 'Baons-le-Comte',              'p0762', '1949-05-27', '7654', '7655'),
  ('6958',  '77062', 'Carnetin',                    'p0777', '1951-07-13', '7706', '7714'),
  ('13497', '77176', 'Faremoutiers',                'p0779', '1951-04-10', '7727', '7707'),
  ('25782', '78470', 'Orphin',                      'p0796', '1950-10-21', '7809', '7834'),
  ('37040', '80746', 'Talmas',                      'p0823', '1949-04-11', '8020', '8041');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p211_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p211_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 1. Les segments de canton -------------------------------------------------
-- la base sans ce que ce passage a posé (pour qu'un essai à blanc après
-- application voie les mêmes bords)
DROP TABLE IF EXISTS t211_base;
CREATE TEMP TABLE t211_base AS
SELECT m.* FROM membership m
 WHERE m.niveau = 'canton' AND m.atom_id IN (SELECT atom_id FROM t211_cas)
   AND NOT EXISTS (SELECT 1 FROM p211_trace t WHERE t.cle = m.membership_id::text);

DROP TABLE IF EXISTS t211_seg;
CREATE TEMP TABLE t211_seg AS
WITH bords AS (
    SELECT c.*,
           (SELECT max(upper(m.periode)) FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) < c.decret)                     AS fin_gauche,
           (SELECT m.unit_id FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) < c.decret
             ORDER BY lower(m.periode) DESC LIMIT 1)                AS unit_gauche,
           (SELECT min(lower(m.periode)) FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) >= c.decret)                    AS debut_droit
      FROM t211_cas c)
SELECT b.*, s.unit_id, s.du, s.au,
       (SELECT m.unit_id FROM t211_base m
         WHERE m.atom_id = b.atom_id 
           AND lower(m.periode) = b.debut_droit)                    AS unit_droit
  FROM bords b
 CROSS JOIN LATERAL (VALUES
        (b.avant, DATE '1941-01-01', b.decret),
        (b.apres, greatest(b.decret, b.fin_gauche), b.debut_droit)) s(unit_id, du, au)
 WHERE s.unit_id IS NOT NULL
   AND (s.unit_id = b.apres OR b.fin_gauche = DATE '1941-01-01');

DO $$
DECLARE r record; n int;
BEGIN
    FOR r IN SELECT * FROM t211_seg LOOP
        IF r.unit_id = r.apres AND r.unit_droit IS DISTINCT FROM r.apres THEN
            RAISE EXCEPTION 'REFUS : % (%) : le bord droit (% au %) n''est pas le canton d''arrivée %',
                r.commune, r.atom_id, r.unit_droit, r.debut_droit, r.apres;
        END IF;
        IF r.unit_id = r.avant AND r.unit_gauche IS DISTINCT FROM r.avant THEN
            RAISE EXCEPTION 'REFUS : % (%) : le bord gauche (%) n''est pas le canton de départ %',
                r.commune, r.atom_id, r.unit_gauche, r.avant;
        END IF;
        IF r.du >= r.au THEN
            RAISE EXCEPTION 'REFUS : % (%) : segment vide % → %', r.commune, r.atom_id, r.du, r.au;
        END IF;
        SELECT count(*) INTO n FROM t211_base m
         WHERE m.atom_id = r.atom_id AND m.periode && daterange(r.du, r.au);
        IF n > 0 THEN
            RAISE EXCEPTION 'REFUS : % (%) : canton déjà occupé sur [%, %)', r.commune, r.atom_id, r.du, r.au;
        END IF;
    END LOOP;
END $$;

-- § 2. Les circonscriptions ------------------------------------------------
DROP TABLE IF EXISTS t211_pose;
CREATE TEMP TABLE t211_pose (atom_id text, unit_id text, niveau text, du date, au date, motif text);

INSERT INTO t211_pose
SELECT atom_id, unit_id, 'canton', du, au, commune || ', décret du ' || decret || ' (' || page || ')'
  FROM t211_seg;

-- liste départementale 1945-1958
INSERT INTO t211_pose
SELECT s.atom_id, 'L' || substr(s.insee, 1, 2) || '01@1945', 'circo',
       greatest(s.du, DATE '1945-01-01'), least(s.au, DATE '1958-01-01'),
       s.commune || ', liste départementale'
  FROM t211_seg s
 WHERE s.du < DATE '1958-01-01' AND s.au > DATE '1945-01-01'
   AND EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = 'L' || substr(s.insee, 1, 2) || '01@1945');

-- circonscription de 1958 : celle des autres atomes du canton, au début et à la fin
INSERT INTO t211_pose
SELECT s.atom_id, d.c, 'circo', greatest(s.du, DATE '1958-01-01'), s.au,
       s.commune || ', circonscription de tout le canton ' || s.unit_id
  FROM t211_seg s
 CROSS JOIN LATERAL (
        SELECT min(m2.unit_id) AS c, count(DISTINCT m2.unit_id) AS n, j.jour
          FROM (VALUES (greatest(s.du, DATE '1958-01-01')), (s.au - 1)) j(jour)
          JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = s.unit_id
                            AND m1.periode @> j.jour AND m1.atom_id <> s.atom_id
          JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id
                            AND m2.periode @> j.jour
         GROUP BY j.jour) d0
 CROSS JOIN LATERAL (SELECT d0.c) d(c)
 WHERE s.au > DATE '1958-01-01'
 GROUP BY s.atom_id, d.c, s.du, s.au, s.commune, s.unit_id
HAVING count(*) = 2 AND bool_and(d0.n = 1) AND count(DISTINCT d0.c) = 1;

-- rien là où l'atome a déjà quelque chose du même niveau
DELETE FROM t211_pose p USING membership m
 WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
   AND m.periode && daterange(p.du, p.au)
   AND NOT EXISTS (SELECT 1 FROM p211_trace t WHERE t.cle = m.membership_id::text);

\echo '=== À poser'
SELECT atom_id, niveau, unit_id, du, au, motif FROM t211_pose ORDER BY motif, niveau, du;
SELECT niveau, count(*) AS rattachements, count(DISTINCT atom_id) AS atomes FROM t211_pose GROUP BY 1;

\echo '=== Segments de canton sans circonscription de 1958 (canton partagé ou vide)'
SELECT s.commune, s.unit_id, greatest(s.du, DATE '1958-01-01') AS du, s.au
  FROM t211_seg s
 WHERE s.au > DATE '1958-01-01'
   AND NOT EXISTS (SELECT 1 FROM t211_pose p WHERE p.atom_id = s.atom_id AND p.niveau = 'circo'
                     AND p.du >= DATE '1958-01-01')
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = s.atom_id AND m.niveau = 'circo'
                     AND m.periode && daterange(greatest(s.du, DATE '1958-01-01'), s.au));

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t211_pose
    RETURNING membership_id)
INSERT INTO p211_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p211_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : atomes du passage sans canton entre 1941 et leur bord droit (attendu : Blonville, Tourgéville avant le décret)'
SELECT c.commune, min(y) AS de, max(y) AS a, count(*) AS annees
  FROM t211_cas c
 CROSS JOIN generate_series(1941, 1967) y
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                     AND m.periode @> make_date(y, 7, 1))
   AND make_date(y, 7, 1) < (SELECT min(lower(m.periode)) FROM membership m
                               WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                                 AND lower(m.periode) > c.decret)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 211
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 213 — Bué, Essey-les-Ponts, Sébrazac
-- ════════════════════════════════════════════════════════════════════════════
\if :_e213
-- ============================================================================
-- histgis — cantons.sql § 213 : trois communes muettes que le même canton
--           borne des deux côtés
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=213 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=213 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=213 -f sql/cantons.sql
--   Après `211`, AVANT `209` (il pose lui-même la liste 1945-1958 de ses atomes).
--
-- Signalé par Adrien le 20 décembre 2026 : « Bué disparaît à partir de 1945 ».
--
-- BUÉ (Cher, 18039, atome 6209). Sancerre (1825) jusqu'au 1941-01-01 et dès le
-- 1968-01-01, rien entre les deux, ni canton ni circonscription : la commune
-- était blanche sur la carte de 1941 à 1967. Deux fautes l'expliquent.
--   * Sa ligne du recensement de 1954 est illisible côté population
--     (`cog1954/ocr_brut/p0225.txt` : « 472 440 1 25 | Bué. ail 411 … ») et
--     l'extraction l'a écartée : Bué est un « absent de 1954 ».
--   * `trous_reports.sql § 97` pose les absents de 1954 quand 1940 et 1968
--     s'accordent et qu'aucun acte ne nomme la commune. Or un acte la
--     « nommait » : le décret 67-672 (Territoire de Belfort) range « Bue » —
--     Buc, 90020, lu sans cédille — au canton de Châtenois-les-Forges, et le
--     repli « autre departement » de `cantons/composition_jo.py`, faute de Bue
--     dans le département, l'a donné à Bué, unique en France. Verdict de `97` :
--     `accord_nomme`, laissé vide.
--   La ligne est corrigée à la source (`composition_jo.csv`, table RELUS du
--   script) et dans `acte_composition`. Au prochain rebuild, `97` posera Bué
--   lui-même ; ce passage ne posera alors plus rien (garde du § 2).
--   Trois relevés indépendants disent Sancerre : TRF-GIS 1940, le recensement
--   de 1954 (« 1 25 » : arrondissement de Sancerre, canton 25), le jalon de
--   1968. → 1825 sur [1941-01-01, 1968-01-01).
--
-- ESSEY-LES-PONTS (Haute-Marne, 52192, atome 13094), absorbée par
-- Châteauvillain en 1972. Châteauvillain (5206) jusqu'en 1941 ; de 1968 à 1973
-- Châteauvillain aussi, depuis `recensements.sql § 178` qui a rangé la ligne
-- de 1968 (deux fractions, dont une « Saint-Dizier » impossible). `97` ne l'a
-- pas vue, son bout droit n'existant pas encore ; `178` a laissé le trou
-- (« pas de trou intérieur refermé d'office »). Le second bout manquait : le
-- recensement de 1954 le donne, `p0525.txt` l. 11 : « Essey-les-Ponts » au
-- canton « 06 » (chiffre d'arrondissement illisible), celui de Châteauvillain
-- (« 1 06 », p0523). Même règle que `97` : trois relevés, un canton.
-- → 5206 sur [1941-01-01, 1968-01-01).
--
-- SÉBRAZAC (Aveyron, 12265, atome 35797). `avant_1945.sql § 168` lui a rendu
-- Estaing de 1815 à 1870, pas de 1870 à 1882 : ces douze ans, la commune est
-- portée par l'atome 39194 (Vérières, son nom d'avant 1882), qui n'a pas de
-- polygone ANR. Le polygone de Sébrazac restait muet (25,2 km²) — hors de la
-- fenêtre de `diag_communes_muettes.sql`, qui commence en 1919.
-- → 35797 reçoit les rattachements de 39194 sur [1870-01-01, 1882-01-01),
--   canton et circonscriptions, comme `168` l'a fait avant 1870. 39194 n'est
--   pas touché : la commune est comptée deux fois dans la composition
--   d'Estaing de 1870 à 1882, une seule fois sur la carte.
--
-- CIRCONSCRIPTIONS (Bué, Essey) : la liste départementale L<dep>01@1945 sur
-- [1945, 1958) — ni le Cher ni la Haute-Marne ne sont divisés (`212`) — puis,
-- de 1958 à 1968, la circonscription de 1958 que portent tous les autres
-- atomes du canton au début ET à la fin du segment (règle de `211`).
--
-- CE QUI RESTE MUET, ET POURQUOI (relevé du 20 décembre 2026) : les autres
-- trous « même canton des deux côtés » sont laissés exprès — Mézidon 1985-1992
-- (`177`, question ouverte), Changé, Maxéville, Mazingarbe, Chauvincourt (un
-- acte les place ailleurs : `p120_reste`). Les trous de 1955-1958 (64) sont
-- des transferts entre 1954 et 1968 dont la date manque.
--
-- Réversible, rejouable : `p213_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p213_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t213_cas;
CREATE TEMP TABLE t213_cas (
    atom_id text, insee text, commune text,
    unit_id text, du date, au date,
    circo   text,      -- 'liste_1958' : liste de 1945 puis circo de 1958 du canton ;
                       -- sinon : atome dont on recopie les circonscriptions
    source  text
);
INSERT INTO t213_cas VALUES
  ('6209',  '18039', 'Bué',             '1825', '1941-01-01', '1968-01-01', 'liste_1958',
   'TRF-GIS 1940, recensement 1954 p0225 (1 25), jalon 1968'),
  ('13094', '52192', 'Essey-les-Ponts', '5206', '1941-01-01', '1968-01-01', 'liste_1958',
   'TRF-GIS 1940, recensement 1954 p0525 (06), jalon 1968 (178)'),
  ('35797', '12265', 'Sébrazac',        '1213', '1870-01-01', '1882-01-01', '39194',
   'rattachements de 39194 (Vérières), comme 168');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p213_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p213_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 1. Les bords : le même canton juste avant et juste après le segment ---------
DO $$
DECLARE r record; g text; d text;
BEGIN
    FOR r IN SELECT * FROM t213_cas LOOP
        SELECT m.unit_id INTO g FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = 'canton' AND m.valid_to = r.du;
        SELECT m.unit_id INTO d FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = 'canton' AND m.valid_from = r.au;
        IF g IS DISTINCT FROM r.unit_id OR d IS DISTINCT FROM r.unit_id THEN
            RAISE EXCEPTION 'REFUS : % (%) : bords % et % au lieu de %',
                r.commune, r.atom_id, g, d, r.unit_id;
        END IF;
    END LOOP;
END $$;

-- § 2. Ce qui est à poser ---------------------------------------------------------
DROP TABLE IF EXISTS t213_pose;
CREATE TEMP TABLE t213_pose (atom_id text, unit_id text, niveau text, du date, au date, motif text);

INSERT INTO t213_pose
SELECT atom_id, unit_id, 'canton', du, au, commune || ' : ' || source FROM t213_cas;

-- liste départementale 1945-1958
INSERT INTO t213_pose
SELECT c.atom_id, 'L' || substr(c.insee, 1, 2) || '01@1945', 'circo',
       greatest(c.du, DATE '1945-01-01'), least(c.au, DATE '1958-01-01'),
       c.commune || ' : liste départementale'
  FROM t213_cas c
 WHERE c.circo = 'liste_1958' AND c.du < DATE '1958-01-01' AND c.au > DATE '1945-01-01';

-- circonscription de 1958 : celle des autres atomes du canton, au début et à la fin
INSERT INTO t213_pose
SELECT c.atom_id, min(d0.c), 'circo', greatest(c.du, DATE '1958-01-01'), c.au,
       c.commune || ' : circonscription de tout le canton ' || c.unit_id
  FROM t213_cas c
 CROSS JOIN LATERAL (
        SELECT min(m2.unit_id) AS c, count(DISTINCT m2.unit_id) AS n
          FROM (VALUES (greatest(c.du, DATE '1958-01-01')), (c.au - 1)) j(jour)
          JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = c.unit_id
                            AND m1.periode @> j.jour AND m1.atom_id <> c.atom_id
          JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id
                            AND m2.periode @> j.jour
         GROUP BY j.jour) d0
 WHERE c.circo = 'liste_1958' AND c.au > DATE '1958-01-01'
 GROUP BY c.atom_id, c.du, c.au, c.commune, c.unit_id
HAVING count(*) = 2 AND bool_and(d0.n = 1) AND count(DISTINCT d0.c) = 1;

-- circonscriptions recopiées d'un autre atome (Sébrazac ← Vérières)
INSERT INTO t213_pose
SELECT c.atom_id, m.unit_id, 'circo', greatest(m.valid_from, c.du), least(m.valid_to, c.au),
       c.commune || ' : circonscription de l''atome ' || c.circo
  FROM t213_cas c
  JOIN membership m ON m.atom_id = c.circo AND m.niveau = 'circo'
                   AND m.periode && daterange(c.du, c.au)
 WHERE c.circo <> 'liste_1958';

-- rien là où l'atome a déjà quelque chose du même niveau (au rebuild, `97` aura
-- posé Bué : ce passage n'y pose alors plus rien)
DELETE FROM t213_pose p USING membership m
 WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
   AND m.periode && daterange(p.du, p.au)
   AND NOT EXISTS (SELECT 1 FROM p213_trace t WHERE t.cle = m.membership_id::text);

\echo '=== À poser'
SELECT atom_id, niveau, unit_id, du, au, motif FROM t213_pose ORDER BY atom_id, niveau, du;
SELECT niveau, count(*) AS rattachements, count(DISTINCT atom_id) AS atomes FROM t213_pose GROUP BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t213_pose
    RETURNING membership_id)
INSERT INTO p213_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p213_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : années sans canton ou sans circonscription dans le segment (attendu : 1941-1944 sans circo, rien d''autre)'
SELECT c.commune, n.niveau, min(y) AS de, max(y) AS a
  FROM t213_cas c
 CROSS JOIN (VALUES ('canton'), ('circo')) n(niveau)
 CROSS JOIN LATERAL generate_series(extract(year FROM c.du)::int, extract(year FROM c.au)::int - 1) y
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = n.niveau
                     AND m.periode @> make_date(y, 7, 1))
 GROUP BY 1, 2 ORDER BY 1, 2;

\endif
-- fin du § 213
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 214 — trous de canton 1941-1998 que les décrets du disque ferment
-- ════════════════════════════════════════════════════════════════════════════
\if :_e214
-- ============================================================================
-- histgis — cantons.sql § 214 : trous de canton 1941-1998 que les décrets
--           du disque ferment
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=214 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=214 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=214 -f sql/cantons.sql
--   Après `213`, AVANT `209` (qui pose la liste de 1945 sur ces cantons) et
--   avant `215` (les circonscriptions des trous).
--
-- LA MESURE (20 décembre 2026). Trous INTÉRIEURS d'une commune-mère vivante
-- (polygone ANR) : ni elle ni aucune de ses fractions n'a de canton, entre
-- deux périodes qui en ont. Hors trous voulus (Alsace-Moselle 1871-1918).
-- 216 trous sur 197 communes. Pour chacun, la commune est cherchée dans les
-- JO du disque (`jorf_txt/`, fenêtre du trou) près du mot « canton », et
-- dans les tables de transferts du projet (`cantons/transferts_*.csv`).
--
-- CE QUI EST POSÉ : 95 rattachements sur 75 communes, là où un texte dit où était la commune, ou d'où
-- elle part, et où les deux bords de la base s'accordent avec lui. Six
-- familles, chaque ligne de `t214_cas` porte sa source.
--   A. Décret qui DIVISE ou REMPLACE le canton de gauche et range la commune
--      dans un canton nouveau (Chalon-sur-Saône-Nord 1973, Laval-Est et
--      Laval-Ouest 1973, Saint-Dizier 1973, Douvres et Troarn 1982, Évreux-Sud
--      1982, Neuville-sur-Saône 1982 ; Caen 1967, sept communes, et Jeumont
--      1958 à la date de bascule que la base donne au même décret ou, à
--      défaut, à celle du décret) : canton de gauche jusqu'à l'élection
--      cantonale qui suit le décret, canton nouveau ensuite. Les dates sont
--      celles de la base pour les autres communes du même décret (1973-09-23,
--      1982-03-14, 1985-03-10, 1992-03-22, 1998-03-15) ;
--   B. Décret qui DÉTACHE la commune d'un canton nommé (Ligardes, Réminiac,
--      Bages et Ortaffa, Anjoutey et six autres du Territoire de Belfort,
--      Vasselin, Villebon et Saint-Denis-des-Puits, Cucq et Le Touquet,
--      Marthod, Saint-Alban-de-Roche) : le canton nommé jusqu'à la bascule,
--      qui est le bord droit de la base ;
--   C. Corse, décret d'août 1973 (JORF 1973-08-19) : « En remplacement des
--      cantons de A et de B … il est créé un nouveau canton ». La commune
--      était dans A en 1954 (ou en 1940) et dans la fusion après 1973 : A
--      jusqu'au 1973-09-23. Vingt communes ;
--   D. Transferts datés par les tables analytiques du JO
--      (`transferts_tables_jo.csv`, `transferts_tables_trous.csv`) : Marçay
--      1957, Saint-Léger-sous-Cholet 1963, Sainte-Anne-sur-Brivet 1980 (la
--      bascule à la date du décret, comme `211`) ; Rivière et Brouennes 1968,
--      Tréglonou 1970, que la base laisse à gauche jusqu'en 1973 (on ne pose
--      que le trou, à droite) ;
--   E. Composition d'un décret de 1973 que la base porte déjà pour les
--      voisines : Boulay-les-Barres (Patay), Bretteville (Tourlaville),
--      Avion, Figari, Mexy (unité 5430 comme Longlaville), Navès (8108 comme
--      Saïx), Saint-Alban-de-Roche (La Verpillière modifiée en 1985) ;
--   F. Le même canton des deux côtés, confirmé par un texte (Entrammes 1984,
--      Maxéville 1995) ; Stundwiller et Aschbach (fusion du 17 juin 1974,
--      rattachée à Soultz-sous-Forêts au 1er juillet). Les cinq quartiers de
--      Paris (PQ45, PQ46, PQ61-63) sans canton de 1885 à 1889 ne sont pas des
--      trous : au scrutin de liste Paris est porté par ses arrondissements,
--      aucun quartier n'a d'appartenance ; ces cinq-là ressortaient de la
--      mesure parce qu'ils ont un polygone ANR.
--
-- CE QUI RESTE, ET POURQUOI (relevé du 20 décembre 2026, détail dans le
-- JOURNAL) : les villes partagées entre cantons (Brest, Pau, Amiens, Annecy,
-- Le Mans, Versailles, Argenteuil, Sarcelles…, 22 : affaire de découpe) ;
-- Rennes 1973-1992 (les cantons numérotés de 1973 ne s'apparient pas aux
-- unités) ; Mézidon 1985-1992 (`177`, question ouverte) ; Mazingarbe et
-- Chauvincourt (un acte les place ailleurs) ; les allers-retours A → B → A
-- entre 1941 et 1968 (Sérilhac, Lamargelle, Jeumont 1941-1954, Vaubecourt…), où la
-- ligne du recensement de 1954 est probablement fausse — Vaubecourt, chef-lieu
-- de son canton, est mise à Vavincourt en 1968 ; une trentaine de transferts
-- 1954-1968 sans acte lu.
--
-- Ne pose que dans le vide : un rattachement de canton déjà là sur la
-- période l'emporte (le cas est alors signalé, pas forcé).
-- Réversible, rejouable : `p214_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p214_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t214_cas;
CREATE TEMP TABLE t214_cas (
    famille text, atom_id text, insee text, commune text,
    unit_id text, du date, au date, source text
);
INSERT INTO t214_cas VALUES
-- A. canton divisé ou remplacé
  ('A', '9873',  '14166', 'Colleville-Montgomery', '1414', '1973-09-23', '1982-03-14', 'décret de janvier 1982 (JORF 1982-01-28) : Douvres divisé, « Colleville » à Ouistreham-Riva-Bella'),
  ('A', '9873',  '14166', 'Colleville-Montgomery', '1448', '1982-03-14', '1998-03-15', 'idem'),
  ('A', '15723', '14306', 'Gonneville-en-Auge',    '1434', '1973-09-23', '1982-03-14', 'décret de janvier 1982 (JORF 1982-01-28) : Troarn divisé, « Gonneville » à Cabourg'),
  ('A', '15723', '14306', 'Gonneville-en-Auge',    '1447', '1982-03-14', '1998-03-15', 'idem'),
  ('A', '30493', '27684', 'Le Vieil-Évreux',       '2737', '1982-03-14', '1992-03-22', 'décret de janvier 1982 (JORF 1982-01-22, art. 1er) : Évreux-Sud divisé, « Viel-Evreux » à Évreux-Est'),
  ('A', '6625',  '69034', 'Caluire-et-Cuire',      '6925', '1973-09-23', '1982-03-14', 'décret de janvier 1982 (JORF 1982-01-22, art. 3) : Neuville-sur-Saône divisé, canton de Caluire-et-Cuire'),
  ('A', '6625',  '69034', 'Caluire-et-Cuire',      '6943', '1982-03-14', '1985-03-10', 'idem'),
  ('A', '7841',  '52099', 'Chamouilley',           '5225', '1955-01-01', '1973-09-23', 'décret d''août 1973 (JORF 1973-08-17, art. 1er) : Saint-Dizier divisé en trois, Chamouilley à Saint-Dizier-Est ; Saint-Dizier en 1954'),
  ('A', '12663', '53094', 'Entrammes',             '5317', '1955-01-01', '1973-09-23', 'décret de juillet 1973 (JORF 1973-07-17) : « en remplacement des cantons de Laval-Est et de Laval-Ouest » ; Laval-Est en 1954'),
  ('A', '7932',  '71081', 'Champforgeuil',         '7106', '1941-01-01', '1973-09-23', 'décret d''août 1973 (JORF 1973-08-04, art. 4) : « le canton de Chalon-sur-Saône-Nord est divisé », la commune à Chalon-périphérie'),
  ('A', '8798',  '71118', 'Châtenoy-le-Royal',     '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '11113', '71154', 'Crissey',               '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '13484', '71194', 'Farges-lès-Chalon',     '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '14547', '71204', 'Fragnes',               '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '20223', '71265', 'La Loyère',             '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '35422', '71502', 'Sassenay',              '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '40814', '71585', 'Virey-le-Grand',        '7106', '1955-01-01', '1973-09-23', 'idem'),
  ('A', '1973',  '14030', 'Authie',                '1409', '1955-01-01', '1967-09-24', 'décret n° 67-668 du 8 août 1967 (JORF 1967-08-09) : « en remplacement des cantons de Caen-Est et de Caen-Ouest », quatre cantons ; Authie à Caen-Nord (unité 1439, « Caen 3e Canton »), bascule au 1967-09-24 comme les fractions de Caen'),
  ('A', '1973',  '14030', 'Authie',                '1439', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '12792', '14242', 'Épron',                 '1408', '1955-01-01', '1967-09-24', 'idem : Épron à Caen-Nord (1439)'),
  ('A', '12792', '14242', 'Épron',                 '1439', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '31025', '14566', 'Saint-Contest',         '1408', '1941-01-01', '1967-09-24', 'idem : Saint-Contest à Caen-Nord (1439)'),
  ('A', '31025', '14566', 'Saint-Contest',         '1439', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '10377', '14181', 'Cormelles-le-Royal',    '1408', '1955-01-01', '1967-09-24', 'idem : Cormelles à Caen-Sud (unité 1440, « Caen 4e Canton »)'),
  ('A', '10377', '14181', 'Cormelles-le-Royal',    '1440', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '453',   '14271', 'Fleury-sur-Orne',       '1408', '1941-01-01', '1967-09-24', 'idem : Fleury-sur-Orne à Caen-Sud (1440)'),
  ('A', '453',   '14271', 'Fleury-sur-Orne',       '1440', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '17454', '14341', 'Ifs',                   '1408', '1955-01-01', '1967-09-24', 'idem : Ifs à Caen-Sud (1440) ; Caen-Hérouville (1442) en 1973 comme Cormelles et Fleury'),
  ('A', '17454', '14341', 'Ifs',                   '1440', '1967-09-24', '1973-09-23', 'idem'),
  ('A', '22884', '14437', 'Mondeville',            '1408', '1955-01-01', '1967-09-24', 'idem : Mondeville à Caen-Sud (1440)'),
  ('A', '22884', '14437', 'Mondeville',            '1440', '1967-09-24', '1968-01-01', 'idem'),
  ('A', '17844', '59324', 'Jeumont',               '5945', '1955-01-01', '1958-03-26', 'décret du 26 mars 1958 (JORF 1958-03-27, art. 2) créant Hautmont : Marpent et Jeumont « distraites » de Maubeuge-Sud pour Maubeuge-Nord ; Maubeuge-Sud en 1954 dans la base ; bascule à la date du décret, comme `211`'),
  ('A', '17844', '59324', 'Jeumont',               '5944', '1958-03-26', '1968-01-01', 'idem'),
-- B. détachée d'un canton nommé
  ('B', '19518', '32212', 'Ligardes',              '3212', '1973-09-23', '1985-03-10', 'décret de décembre 1984 (JORF 1984-12-30) : « détachée du canton de Lectoure et rattachée au canton de Condom »'),
  ('B', '28881', '56191', 'Réminiac',              '5619', '1941-01-01', '1985-03-10', 'décret de 1985 (JORF 1985-02-01) : « détachée du canton de Malestroit et rattachée au canton de Guer »'),
  ('B', '2357',  '66011', 'Bages',                 '6628', '1985-03-10', '1998-03-15', 'décret de 1985 (JORF 1985-02-01) : Bages et Ortaffa « détachées du canton de Thuir et rattachées au canton d''Elne »'),
  ('B', '25801', '66129', 'Ortaffa',               '6628', '1985-03-10', '1998-03-15', 'idem'),
  ('B', '881',   '90003', 'Anjoutey',              '9004', '1955-01-01', '1985-03-10', 'décret de décembre 1984 (JORF 1984-12-30, art. 2) : « détachées du canton de Giromagny », rattachées à Rougemont-le-Château'),
  ('B', '5256',  '90016', 'Bourg-sous-Châtelet',   '9004', '1970-03-08', '1985-03-10', 'idem'),
  ('B', '13302', '90041', 'Étueffont',             '9004', '1970-03-08', '1985-03-10', 'idem'),
  ('B', '20536', '90061', 'Lamadeleine-Val-des-Anges', '9004', '1970-03-08', '1985-03-10', 'idem'),
  ('B', '13666', '90044', 'Félon',                 '9003', '1970-03-08', '1985-03-10', 'idem : « détachées du canton de Fontaine »'),
  ('B', '8339',  '90058', 'Lachapelle-sous-Rougemont', '9003', '1970-03-08', '1985-03-10', 'idem : « détachées du canton de Fontaine »'),
  ('B', '32040', '90091', 'Saint-Germain-le-Châtelet', '9003', '1970-03-08', '1985-03-10', 'idem : « détachées du canton de Fontaine »'),
  ('B', '38938', '38525', 'Vasselin',              '3833', '1941-01-01', '1993-01-28', 'décret du 27 janvier 1993 (JORF 1993-01-29) : « Vasselin (canton de La Tour-du-Pin …) est rattachée au canton de Morestel »'),
  ('B', '40119', '28414', 'Villebon',              '2817', '1973-09-23', '1995-04-16', 'décret du 10 avril 1995 (JORF 1995-04-15) : Saint-Denis-des-Puits et Villebon « (canton de La Loupe …) »'),
  ('B', '31155', '28333', 'Saint-Denis-des-Puits', '2817', '1973-09-23', '1995-04-16', 'idem'),
  ('B', '11361', '62261', 'Cucq',                  '6222', '1973-09-23', '1992-03-22', 'décret de février 1991 (JORF 1991-02-28, art. 5) : Cucq et Le Touquet « détachées au canton d''Étaples », rattachées à Montreuil'),
  ('B', '37825', '62826', 'Le Touquet-Paris-Plage', '6222', '1973-09-23', '1992-03-22', 'idem'),
  ('B', '21418', '73153', 'Marthod',               '7305', '1955-01-01', '1973-09-23', 'décret d''août 1973 (JORF 1973-08-04, art. 5) : « Marthod, dépendant de l''ancien canton d''Albertville … est rattachée au canton d''Ugine »'),
  ('B', '21418', '73153', 'Marthod',               '7328', '1973-09-23', '1985-03-10', 'idem'),
  ('B', '30272', '38352', 'Saint-Alban-de-Roche',  '3837', '1973-09-23', '1985-03-10', 'décret 85-92 (JORF 1985-01-25, art. 5) : canton de L''Isle-d''Abeau créé avec Saint-Alban, « le canton de La Verpillière est modifié par voie de conséquence »'),
  ('B', '30272', '38352', 'Saint-Alban-de-Roche',  '3858', '1985-03-10', '1998-04-01', 'idem ; rattachée à Bourgoin-Jallieu-Sud au 1998-04-01 (décret du 26 février 1997)'),
-- C. Corse, fusions de 1973 (JORF 1973-08-19, art. 2 et 3)
  ('C', '25808', '2A196', 'Orto',                  '2056', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Soccia et de Vico »'),
  ('C', '37152', '2A323', 'Tavaco',                '2052', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Bocognano et de Sarrola-Carcopino »'),
  ('C', '1157',  '2B020', 'Aregno',                '2027', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Belgodere, Muro et Olmi-Cappella »'),
  ('C', '21672', '2B156', 'Mausoléo',              '2031', '1955-01-01', '1973-09-23', 'idem'),
  ('C', '38740', '2B339', 'Vallica',               '2031', '1941-01-01', '1973-09-23', 'idem'),
  ('C', '1475',  '2B023', 'Asco',                  '2015', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Castifao et de Morosaglia »'),
  ('C', '7162',  '2B080', 'Castifao',              '2015', '1941-01-01', '1973-09-23', 'idem (chef-lieu)'),
  ('C', '2668',  '2B030', 'Barrettali',            '2023', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Luri et de Rogliano »'),
  ('C', '6535',  '2B046', 'Cagnano',               '2023', '1955-01-01', '1973-09-23', 'idem'),
  ('C', '20381', '2B152', 'Luri',                  '2023', '1955-01-01', '1973-09-23', 'idem (chef-lieu)'),
  ('C', '22074', '2B159', 'Meria',                 '2023', '1955-01-01', '1973-09-23', 'idem'),
  ('C', '11121', '2B102', 'Crocicchia',            '2013', '1941-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Campile et de Campitello »'),
  ('C', '25559', '2B192', 'Olmo',                  '2013', '1941-01-01', '1973-09-23', 'idem'),
  ('C', '13495', '2B109', 'Farinole',              '2043', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons d''Oletta et de Saint-Florent »'),
  ('C', '18669', '2B137', 'Lano',                  '2044', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Piedicorte-di-Gaggio, San-Lorenzo et Sermano »'),
  ('C', '26759', '2B218', 'Piedicorte-di-Gaggio',  '2036', '1955-01-01', '1973-09-23', 'idem (chef-lieu)'),
  ('C', '26762', '2B220', 'Piedigriggio',          '2032', '1941-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Calacuccia et d''Omessa »'),
  ('C', '26921', '2B234', 'Piobetta',              '2057', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Piedicroce et de Valle-d''Alesani »'),
  ('C', '38708', '2B334', 'Valle-d''Alesani',      '2057', '1941-01-01', '1973-09-23', 'idem (chef-lieu)'),
  ('C', '27307', '2B242', 'Poggio-Mezzana',        '2033', '1955-01-01', '1973-09-23', 'Corse 1973 : « en remplacement des cantons de Pero-Casevecchie et de [La Porta] »'),
-- D. transferts datés par les tables analytiques du JO
  ('D', '21381', '37144', 'Marçay',                '3719', '1955-01-01', '1957-07-20', 'table analytique du JO 1957, p. 7141 : rattachée à Chinon (`transferts_tables_trous.csv`)'),
  ('D', '21381', '37144', 'Marçay',                '3707', '1957-07-20', '1968-01-01', 'idem'),
  ('D', '32927', '49299', 'Saint-Léger-sous-Cholet', '4906', '1955-01-01', '1963-03-18', 'table analytique du JO 1963, p. 2770 : rattachée à Cholet-Ouest (unité 4935, créée le 1961-08-10)'),
  ('D', '32927', '49299', 'Saint-Léger-sous-Cholet', '4935', '1963-03-18', '1968-01-01', 'idem'),
  ('D', '31244', '44152', 'Sainte-Anne-sur-Brivet', '4443', '1973-09-23', '1980-06-12', 'table analytique du JO 1980, p. 5360 : rattachée à Pontchâteau, décret du 12 juin 1980'),
  ('D', '31244', '44152', 'Sainte-Anne-sur-Brivet', '4431', '1980-06-12', '1985-03-10', 'idem'),
  ('D', '29257', '37201', 'Rivière',               '3707', '1973-09-23', '1985-03-10', 'table analytique du JO 1968, p. 9757 : rattachée à Chinon en octobre 1968'),
  ('D', '6070',  '55083', 'Brouennes',             '5520', '1973-09-23', '1998-03-15', 'table analytique du JO 1968, p. 5807 : rattachée à Stenay en juin 1968'),
  ('D', '38058', '29290', 'Tréglonou',             '2920', '1973-09-23', '1992-03-22', 'table analytique du JO 1970, p. 3137 : rattachée à Lannilis en mars 1970'),
-- E. composition d'un décret que la base porte pour les voisines
  ('E', '5158',  '45046', 'Boulay-les-Barres',     '4528', '1973-09-23', '1982-03-14', 'décret de juillet 1973 (JORF 1973-07-25, art. 6) : « rattachée au canton de Patay »'),
  ('E', '5778',  '50077', 'Bretteville',           '5051', '1973-09-23', '1982-03-14', 'décret de juillet 1973 (JORF 1973-07-17) : canton de Tourlaville avec « Bretteville-en-Saire »'),
  ('E', '2191',  '62065', 'Avion',                 '6252', '1973-09-23', '1992-03-22', 'décret d''août 1973 (JORF 1973-08-17) : canton d''Avion créé (Avion, Drocourt, Méricourt, Rouvroy) ; « modifié par voie de conséquence » en 1984'),
  ('E', '13861', '2A114', 'Figari',                '2A70', '1973-09-23', '1976-01-01', 'Corse 1973 (art. 4) : canton de Figari créé avec « la commune de Figari (canton de Levie) »'),
  ('E', '22390', '54367', 'Mexy',                  '5430', '1973-09-23', '1998-03-15', 'décret d''août 1973 (JORF 1973-08-04) : canton d''Hersérange avec Longlaville et Mexy (Longlaville en 5430 dans la base)'),
  ('E', '24634', '81195', 'Navès',                 '8108', '1973-09-23', '1998-03-15', 'décret de juillet 1973 (JORF 1973-07-17) : Castres-Sud avec Saïx et Navès (Saïx en 8108 dans la base)'),
  ('E', '24634', '81195', 'Navès',                 '8146', '1998-03-15', '1998-04-01', 'décret de février 1997 (JORF 1997-02-23, art. 2) : Castres-Ouest avec Saïx et Navès (Saïx en 8146 dès le 1998-03-15)'),
-- F. même canton des deux côtés ; fusion de 1974
  ('F', '12663', '53094', 'Entrammes',             '5328', '1985-03-10', '1992-03-22', 'décret de décembre 1984 (JORF 1984-12-30) : « canton de Laval-Est comprenant la commune d''Entrammes »'),
  ('F', '21711', '54357', 'Maxéville',             '5434', '1985-03-10', '1998-04-01', 'décret de novembre 1995 (JORF 1995-11-04) : « commune de Maxéville (canton de Pompey …) »'),
  ('F', '36846', '67484', 'Stundwiller',           '6725', '1973-09-23', '1974-07-01', 'décret du 17 juin 1974 (JORF 1974-06-22) : Aschbach, Stundwiller (« canton de Seltz ») et Oberroedern fusionnées, rattachées à Soultz-sous-Forêts au 1er juillet 1974'),
  ('F', '36846', '67484', 'Stundwiller',           '6726', '1974-07-01', '1992-03-22', 'idem'),
  ('F', '1473',  '67012', 'Aschbach',              '6725', '1973-09-23', '1974-01-01', 'idem (« Aschbach (canton de Seltz) »)'),
  ('F', '1473',  '67012', 'Aschbach',              '6726', '1988-01-01', '1992-03-22', 'idem : commune associée de Stundwiller, Soultz-sous-Forêts');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p214_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p214_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 1. Gardes : l'atome et l'unité existent, les segments d'un atome ne se
--      chevauchent pas.
DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT c.* FROM t214_cas c
              WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
                 OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id AND u.niveau = 'canton') LOOP
        RAISE EXCEPTION 'REFUS : % (%) : atome ou unité % introuvable', r.commune, r.atom_id, r.unit_id;
    END LOOP;
    FOR r IN SELECT a.atom_id, a.commune FROM t214_cas a JOIN t214_cas b
               ON a.atom_id = b.atom_id AND a.ctid < b.ctid
              AND daterange(a.du, a.au) && daterange(b.du, b.au) LOOP
        RAISE EXCEPTION 'REFUS : % (%) : deux segments se chevauchent', r.commune, r.atom_id;
    END LOOP;
END $$;

-- § 2. Ce qui est à poser : la part de chaque segment que rien n'occupe ----------
DROP TABLE IF EXISTS t214_pose;
CREATE TEMP TABLE t214_pose AS
SELECT c.famille, c.atom_id, c.commune, c.unit_id, lower(g) AS du, upper(g) AS au, c.source
  FROM t214_cas c,
       unnest(datemultirange(daterange(c.du, c.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE split_part(m.atom_id, '#', 1) = c.atom_id AND m.niveau = 'canton'
                             AND NOT EXISTS (SELECT 1 FROM p214_trace t WHERE t.cle = m.membership_id::text)),
                         '{}'::datemultirange)) g;

\echo '=== Segments déjà occupés en tout ou partie (rien n''y est forcé)'
SELECT c.famille, c.commune, c.atom_id, c.unit_id, c.du, c.au,
       coalesce(sum(p.au - p.du), 0) AS jours_poses, c.au - c.du AS jours_voulus
  FROM t214_cas c LEFT JOIN t214_pose p ON p.atom_id = c.atom_id AND p.unit_id = c.unit_id AND p.du >= c.du AND p.au <= c.au
 GROUP BY 1, 2, 3, 4, 5, 6
HAVING coalesce(sum(p.au - p.du), 0) <> c.au - c.du
 ORDER BY 2, 5;

\echo '=== À poser, par famille'
SELECT famille, count(*) AS rattachements, count(DISTINCT atom_id) AS atomes,
       round(sum(au - du) / 365.25, 1) AS annees_atome
  FROM t214_pose GROUP BY ROLLUP (1) ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t214_pose
    RETURNING membership_id)
INSERT INTO p214_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p214_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : jours sans canton dans les segments voulus (attendu : 0 partout)'
SELECT c.commune, c.atom_id, c.du, c.au,
       (c.au - c.du) - coalesce((SELECT sum(upper(r) - lower(r))
                                   FROM unnest((SELECT range_agg(m.periode) FROM membership m
                                                 WHERE split_part(m.atom_id, '#', 1) = c.atom_id
                                                   AND m.niveau = 'canton') * datemultirange(daterange(c.du, c.au))) r), 0) AS jours_vides
  FROM t214_cas c
 ORDER BY 5 DESC, 1 LIMIT 10;

\endif
-- fin du § 214
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 216 — trous de canton 1941-1985 : notes et lignes du recensement de 1954
--          relues à l'image, tables analytiques du JO
-- ════════════════════════════════════════════════════════════════════════════
\if :_e216
-- ============================================================================
-- histgis — cantons.sql § 216 : trous de canton 1941-1985 que le
--           recensement de 1954 relu et les tables du JO ferment
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=216 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=216 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=216 -f sql/cantons.sql
--   psql -d histgis -1 -v atomes=1 -v etape=216 -f sql/cantons.sql   -- § 0 seul
--   Après `214`, AVANT `209` et avant `215` (les circonscriptions des trous) ;
--   le § 0 seul (`atomes`) AVANT `98`, pour les ancres de Sarcelles 1964.
--
-- Suite de `214` (20 décembre 2026), sur les trous qu'il laissait. Dix-neuf
-- familles, chaque ligne de `t216_cas` porte sa source.
--   G. Les renvois du recensement de 1954 dont `notes_transferts_1954.csv`
--      n'avait pas lu la date, relus sur l'image de la page
--      (`sources/rp1954/`, pdftoppm) : Arthenas (p. 416, décret du 17 avril
--      1947, Beaufort → Orgelet) ; Dossenheim-sur-Zinsel et
--      Neuwiller-lès-Saverne (p. 687, décret du 16 janvier 1947, La
--      Petite-Pierre → Bouxwiller) ; La Villotte (p. 885, décret du 7 juillet
--      1947, Aillant → Toucy, à la date que la base donne déjà à
--      Villiers-Saint-Benoît, même décret) ; Villers-sur-Mer, que la table du
--      JO de 1949 (p. 4183) range à Trouville avec Blonville et Tourgéville,
--      décret du 22 avril 1949 (renvoi p. 185) ; Saint-Julien-sur-Dheune
--      (p. 731, 29 avril 1947, Couches → Montchanin) ; Sabarros (p. 677,
--      6 décembre 1940, Castelnau-Magnoac → Galan : Galan dès 1941) ;
--      Sainte-Magnance (p. 882, 11 mai 1950, Quarré-les-Tombes → Guillon) ;
--      Pont-d'Ouilly (p. 193, 23 août 1947, réunion de Saint-Marc-d'Ouilly,
--      canton de Thury-Harcourt, et d'Ouilly-le-Basset, rattachée à
--      Falaise-Nord). Ces quatre renvois manquent à
--      `notes_transferts_1954.csv`. Et deux renvois du recensement de 1968 :
--      Andrézieux-Bouthéon (décret du 18 janvier 1965, Saint-Rambert →
--      Saint-Galmier) et Faux-Vésigneul (22 mars 1967, Sompuis → Écury). Le
--      canton de gauche jusqu'au décret, celui de droite ensuite.
--   H. Des lignes du recensement de 1954 que l'appariement n'a pas prises :
--      la trame des noms (`noms_1954.csv`) n'a pas de nom pour ces codes
--      (« sans nom »), la ligne est restée « nom introuvable ». Lues sur
--      l'OCR et, au moindre doute, sur l'image (p. 604 : « Villers-Pol 1 50 »
--      que l'OCR lit « 1 59 »). Le jalon de 1954 est posé, et prolongé comme
--      le font `93` et `97` : jusqu'en 1941 si la ligne de 1940 donne le même
--      canton, jusqu'en 1968 si le jalon de 1968 le donne. Le Quesnoy-Ouest
--      (Bry, Eth, Villereau, Villers-Pol, Wargnies-le-Grand et -le-Petit :
--      1954-1968 ; 1941-1954 reste vide, la ligne de 1940 met tout le
--      canton rural au Quesnoy-Est) ; Yves, Quitteur, Bischtroff-sur-Sarre
--      (1941-1955, 1940 et 1954 d'accord) ; Camon (Amiens-3 en 1954 et en
--      1968, « Camor 2 9 »).
--   I. Les tables analytiques du JO (`cantons/tables_jo_actes.csv`), décret
--      daté, canton d'arrivée nommé, et qui s'accorde avec le bord droit de
--      la base : Julliangès et Saint-Victor-sur-Arlanc (Craponne, JO 1946
--      p. 10475 ; date de parution estimée par la page, comme
--      `transferts_tables_jo.csv` : 1946-10-14 ; la ligne de 1954, « 2 08 »,
--      le confirme) ; Bischtroff-sur-Sarre et Wolfskirchen (Sarre-Union,
--      21 déc. 1961) ; Domarin (Bourgoin, 18 déc. 1964) ; Belmont et La
--      Lanterne-et-les-Armonts (Mélisey, 10 nov. 1966) ; Saint-Genest-Lerpt
--      (Saint-Étienne-Nord-Ouest, JO 1960 p. 6725 ; la base coupe déjà Le
--      Chambon-Feugerolles au 1960-07-23) ; Maurens (Gimont, 16 oct. 1981) ;
--      Saint-Martin-de-la-Cluze (Monestier-de-Clermont, 11 juin 1979) ;
--      Porcieu-Amblagnieu (Morestel, 30 mai 1984) ; Cazals (Saint-Antonin,
--      17 nov. 1982 ; Nègrepelisse, son canton de 1954, jusque-là).
--      Bascule à la date du décret, comme `211`.
--   J. Deux jalons de 1954 faux par un défaut de découpe de la ligne : la
--      barre de colonne lue « 1 » derrière le numéro de canton décale la
--      lecture d'un cran (« 1 04 1 Sérilhac » → arr. 4, canton 1 : Brive au
--      lieu de Beynat ; « 2 07 1|Bosc-Roger » → canton 1, Amfreville au lieu
--      de Bourgtheroulde). 36 lignes de `communes_1954_redecoupe.csv` ont
--      cette forme, ces deux-là seules étaient entrées dans `membership`.
--      Le jalon est corrigé en place (`p216_corrige`), puis 1941-1954 et
--      1955-1968 comblés : 1940, 1954 relu et 1968 donnent le même canton.
--      L'aller-retour A → B → A de ces deux communes n'était que cela.
--   K. Les autres allers-retours A → B → A : le jalon du milieu est une
--      faute de lecture d'UN chiffre, voisine du vrai canton, que `96` (qui
--      ne juge que les cantons non contigus) laisse passer. Relus sur
--      l'image : en 1954, Lamargelle « 2 30 » (lu 36), Ceyssac « 2 19 » (lu
--      12), Hitte « 3 23 » (lu 22), Laboissière-en-Thelle « 1 28 » (lu 23) ;
--      en 1968 (lecture « contestée » ou « majorité » dans
--      `communes_1968_fusion.csv`, la base avait pris la mauvaise), Boisset
--      « 3 03 », Lisle-en-Barrois et Vaubecourt « 1 23 », Rauzan « 5 37 »,
--      Saint-Christol-lès-Alès « 1 03 », Maucourt-sur-Orne « 3 08 », Naves
--      « 2 13 », Romagné « 1 13 », Vergaville « 2 08 », Ittenheim « 6 22 »
--      (sa ligne « 6 31 » est celle d'Ittlenheim). Le jalon — et pour 1968
--      son report de `81` jusqu'au 1973-09-23 — est corrigé en place ; les
--      trous de part et d'autre ont alors le même canton aux deux bords.
--      Second lot, les trous 1955-1968 dont le bord droit était le jalon de
--      1968 : Daumazan-sur-Arize « 2 08 », Vivario « 3 58 », Josse « 1 23 »,
--      La Mayrand « 3 03 », Monnetay « 2 27 », Quitteur « 2 08 », Yves
--      « 2 22 », Brain-sur-l'Authion « 1 03 », Annappes « 5 33 » (avec son
--      report jusqu'en 1982) ; Trélazé « 1 03 », dont la
--      ligne avait été prise pour celle de Seiches-sur-le-Loir (pas de jalon
--      posé). Restent lus tels quels : Ittenheim 1973-1992 (Truchtersheim,
--      posé par l'acte, `137`) ; Yves 1973-1985, Rochefort-Nord, que `95`
--      avait posé parce que le faux jalon de 1968 et le décret de 1985
--      s'accordaient : il n'a plus de fondement (RESTE_A_FAIRE).
--   L. La composition d'un décret que la base porte déjà pour les voisines
--      du même décret : Roncourt (Rombas 1967, Marange-Silvange 1985, comme
--      Amanvillers) ; Eybens et Échirolles (canton d'Échirolles de 1973, que
--      la base range en 3814 avec Bresson) ; Laxou (canton de Laxou, décret
--      82-82, 5439 au bord droit) ; Lebetain (Beaucourt 1970, comme ses six
--      voisines du décret, jusqu'à Delle en 1985).
--   P. Le Quesnoy-Ouest. L'arrêté de l'an X (Rondonneau t. 8) lui donne
--      Bry, Eth, Frasnoy, Gommegnies, Jenlain, Maresches, Orsinval,
--      Preux-au-Sart, Sepmeries, Villereau, Villers-Pol et les deux
--      Wargnies ; le recensement de 1954 aussi. La base les met toutes au
--      Quesnoy-Est jusqu'en 1954 (Le Quesnoy-Ouest n'y a que son chef-lieu) :
--      les six sans ligne de 1940 sont posées à l'Ouest de 1941 à 1954, les
--      sept autres corrigées aux mêmes dates (`t216_faux`). 1815-1941 reste
--      faux pour les treize : RESTE_A_FAIRE.
--   M. Le canton d'Hautmont, créé le 26 mars 1958 (JORF du 27, p. 3009)
--      avec cinq communes de Maubeuge-Nord et Neuf-Mesnil, de Bavay, que la
--      base n'ouvrait qu'en 1968 : leurs lignes 1955-1968 sont coupées au
--      décret (`t216_coupe`, ancienne fin gardée dans `p216_coupe`), la suite
--      posée à Hautmont ; Boussières-sur-Sambre y entre le 15 novembre 1961.
--      Le même décret dit Marpent et Jeumont « dépendant actuellement » de
--      Maubeuge-Sud, comme le recensement de 1954 : Jeumont y est posée de
--      1941 à 1954, et la ligne de Marpent (Maubeuge-Nord 1941-1968) coupée
--      au décret et corrigée avant.
--   N. Des actes lus dans le texte intégral du JO ou ses tables, pour des
--      communes que leur canton de départ, qui continue, garde jusqu'à
--      l'acte : Étouvans (Pont-de-Roide, 1982), Crasville et
--      Crosville-la-Vieille (la coquille « Crosville » du décret 82-56,
--      rectifiée au JO du 5 février 1982), Plans (ligne de 1968 prise pour
--      celle des Plantiers), Brouilh-Monbert (1974), Sérignac-Péboudou
--      (1974), Vy-lès-Rupt (1975), Livilliers (1951), Grandchamp,
--      Saint-Seurin-de-Cadourne (1956), Vaivre (Vesoul-Ouest, 1973),
--      Livry-sur-Seine (Melun-Sud, 1975), Chauvincourt-Provemont (Étrépagny,
--      aucun acte de 1982 à 1992).
--   O. Des communes rétablies (tables du JO 1979-1987) : le canton de la
--      commune dont elles sortent, qui est aussi celui du bord droit
--      (Luzy-sur-Marne, La Haie-Traversaine, Mouacourt, Desseling,
--      Kolbsheim, et Kolbsheim 1973 au canton de Mundolsheim, du décret).
--
--   Q. Rennes et Brest, 1955-1992. Acigné, Saint-Grégoire et Gouesnou
--      manquaient à l'extraction de 1968 ; leurs lignes, relues à l'image,
--      confirment le jalon de 1954. De 1973 à 1992, un canton numéroté qui
--      continue garde son unité : Rennes-VI (Acigné), que la base range en
--      3531 avec Cesson-Sévigné ; Rennes-VII, dont VII-1 garde Chantepie et
--      Vern en 1982 et devient Rennes-Sud-Est en 1985 (3546) ; Brest-VII,
--      dont le nom passe à la part de Bohars, Gouesnou et Guilers en 1985
--      (Guipavas en sort) et que 91-211 partage : 2944, qui en prend la plus
--      grande part (règle du 13 octobre). Guipavas et Le Relecq, que la base
--      mettait à Landerneau de 1973 à 1985, corrigés (`t216_faux`).
--   R. Mézidon-Canon 1985-1992 : Lisieux-III (1449) avec les douze autres
--      communes de l'article de 85-144. 91-210 « crée » Lisieux-III sans
--      les six : s'il faut tenir 85-144 pour tombé, ce sont les dix-huit
--      qu'il faut revoir, pas seulement celles-ci (RESTE_A_FAIRE).
--   S. Des décrets relus qui ne déplacent pas la commune : Mazingarbe
--      (Liévin-Nord, 6232 en base), Duttlenheim (Geispolsheim jusqu'en
--      1992), Méricourt (commune entière au canton d'Avion de 1973),
--      Idron (Pau-II-Est jusqu'en 1982).
--   T. Chis et Camon, 1941-1954 : le canton du recensement de 1954, sans
--      renvoi et sans acte dans les tables du JO 1941-1953 ; la base
--      d'avant 1941 les met ailleurs (RESTE_A_FAIRE).
--   U. Des villes qu'aucun texte ne coupait encore pendant le trou : la
--      commune entière dans son canton (Castelsarrasin avant 1973,
--      Thonon-les-Bains avant 1998, Aix-les-Bains et Saint-Avold avant 1985).
--      Anglet (1973-1982) et Vénissieux (1973-1985) ont formé seules un
--      canton que la base n'a pas : l'unité de la plus grande part au partage
--      (règle du 13 octobre).
--   V. Castelsarrasin 1973-1992 : la ligne du décret de 1973 et les ancres
--      sont déjà en base ; seules manquaient les appartenances des fractions.
--   W. Pau, Amiens, Brest (1941-1968) et Annecy (1941-1973) : les décrets
--      de 1973 remplacent nommément les cantons de 1940, et les tables du JO
--      n'ont aucun acte cantonal pour ces villes entre-temps : leurs
--      fractions de 1940 continuent (règle A de `116`, que la ville entière
--      du jalon de 1968 avait empêchée). Ces fractions n'ont pas de ligne de
--      coupe avant 1973, pas plus qu'en 1870-1940 (RESTE_A_FAIRE).
--   X. Les villes que la Seine-et-Oise, le Rhône et les Yvelines partagent
--      en 1964 et 1967 (§ 127 de `seine_idf.sql` les avait laissées sans
--      canton). Décret du 28 janvier 1964 (JO du 30, art. 7, 14, 16) :
--      Sarcelles entre Écouen-Lochères (7810) et Sarcelles-Centre, Argenteuil
--      entre Argenteuil-Nord (7801, qui garde le code) et Argenteuil-Sud,
--      Versailles entre ses quatre cantons (« tracé sur le plan »). Décret du
--      10 janvier 1964 (JO du 15) : Villeurbanne-Nord et -Sud, sur plan, les
--      fractions de 1968. Décret 67-589 des Yvelines (JO du 22 juillet 1967) :
--      Versailles-Nord, -Sud, -Nord-Ouest, -Ouest, jusqu'au décret 91-222
--      (JO du 28 février 1991), qui réunit la part de l'Ouest au Nord-Ouest ;
--      le décret de 1976 (Le Chesnay, Saint-Cyr-l'École) n'est pas dans le
--      dépôt : la ville y est supposée inchangée, ce que 91-222 confirme (le
--      Nord-Ouest n'est plus qu'une « portion de territoire de la commune de
--      Versailles », l'Ouest en a encore une). Décret 67-593 du Val-d'Oise
--      (JO du 22 juillet 1967) : « canton de Sarcelles comprenant la commune
--      de Sarcelles », sans unité en base jusqu'à sa division de 1976 :
--      règle du 13 octobre, Sarcelles-Est (9523, 478 ha contre 365).
--   Y. Le Mans 1967-1982 et Joué-lès-Tours 1982-1985.
--      Le Mans : décret du 8 août 1967 (JO du 9), six cantons à la place des
--      trois de 1892 ; la base gardait les trois jusqu'en 1982, communes
--      rurales comprises. Les codes de 1982 suivent l'ordre alphabétique de
--      1967 : Centre 7219, Est 7220, Nord 7221 gardent les anciens, Nord-Ouest
--      7234, Sud 7235, Sud-Ouest 7236 sont les nouveaux. Les 23 communes
--      rurales passent au canton que le décret leur donne (lignes coupées au
--      8 août 1967, `t216_coupe`).
--      Joué-lès-Tours : décret 82-66 (JO du 22 janvier 1982, art. 3), Joué-Ville
--      et la part de Joué au canton de Ballan-Miré (3731), séparées par le
--      C.D. 751, le boulevard Jean-Jaurès, la rue des Martyrs et la voie
--      ferrée. Joué-Ville n'a pas d'unité : règle du 13 octobre, Joué-Sud de
--      1985 (3735), qui en est la plus grande part (2 401 ha de 3 245 ; le
--      Nord de 1985 prend la part de Ballan-Miré).
--      Les fractions nouvelles (`#7801`, `#C78-…`, `#Y78-Versailles-Ouest`,
--      `17916#3731`) sont créées ici (§ 0), sans ligne de coupe : les lignes
--      d'Argenteuil 1964, de Joué 1982, du Mans 1967 et de Versailles
--      1964-1992 restent à tracer, et la ligne de Sarcelles 1964
--      (`95585-1964`) attend ses ancres, que `98` ne peut charger qu'une
--      fois ces atomes créés avant lui (RESTE_A_FAIRE).
--
-- Blonville-sur-Mer et Tourgéville (famille G) : à Dozulé de 1941 au décret
-- de 1949, comme le disent le renvoi de 1954 et l'acte ; la base les met à
-- Pont-l'Évêque jusqu'en 1941 (1872-1941 pour Blonville) : à revoir avec la
-- source d'avant 1941 (RESTE_A_FAIRE), comme Le Quesnoy et Marpent.
--
-- Ne pose que dans le vide. Réversible, rejouable : `p216_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p216_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t216_cas;
CREATE TEMP TABLE t216_cas (
    famille text, atom_id text, insee text, commune text,
    unit_id text, du date, au date, source text
);
INSERT INTO t216_cas VALUES
-- G. renvois du recensement de 1954, date relue sur l'image
  ('G', '1418',  '39021', 'Arthenas',              '3903', '1941-01-01', '1947-04-17', 'recensement de 1954, p. 416, renvoi (2) : « Par décret du 17 avril 1947, la commune d''ARTHENAS, qui était rattachée au canton de BEAUFORT, est désormais rattachée au canton d''ORGELET »'),
  ('G', '1418',  '39021', 'Arthenas',              '3921', '1947-04-17', '1968-01-01', 'idem ; ligne « 2 21 » (Orgelet) en 1954, Orgelet en 1968'),
  ('G', '12099', '67103', 'Dossenheim-sur-Zinsel', '6717', '1941-01-01', '1947-01-16', 'recensement de 1954, p. 687, renvoi (2) : « Par décret du 16 janvier 1947, les communes de DOSSENHEIM-SUR-ZINSEL et NEUWILLER-LÈS-SAVERNE, qui étaient rattachées au canton de LA PETITE-PIERRE, sont désormais rattachées au canton de BOUXWILLER »'),
  ('G', '12099', '67103', 'Dossenheim-sur-Zinsel', '6704', '1947-01-16', '1954-01-01', 'idem'),
  ('G', '24960', '67322', 'Neuwiller-lès-Saverne', '6717', '1941-01-01', '1947-01-16', 'idem'),
  ('G', '24960', '67322', 'Neuwiller-lès-Saverne', '6704', '1947-01-16', '1968-01-01', 'idem ; ligne « 4 04 » (Bouxwiller) en 1954, Bouxwiller en 1968'),
  ('G', '40702', '89476', 'La Villotte',           '8901', '1941-01-01', '1947-07-09', 'recensement de 1954, p. 885, renvoi (1) : « Par décret du 7 juillet 1947, les communes de VILLIERS-SAINT-BENOÎT et de LA VILLOTTE, qui étaient rattachées au canton d''AILLANT, sont désormais rattachées au canton de TOUCY » ; date de la base pour Villiers-Saint-Benoît'),
  ('G', '40702', '89476', 'La Villotte',           '8933', '1947-07-09', '1954-01-01', 'idem'),
  ('G', '40543', '14754', 'Villers-sur-Mer',       '1415', '1941-01-01', '1949-04-22', 'table analytique du JO 1949, p. 4183 : « Villers-sur-Mer, Blonville-sur-Mer et Tourgeville au canton de Trouville-sur-Mer » ; décret du 22 avril 1949 (recensement de 1954, p. 185, renvoi (1)) ; Dozulé, bord gauche de la base'),
  ('G', '40543', '14754', 'Villers-sur-Mer',       '1435', '1949-04-22', '1954-01-01', 'idem'),
  ('G', '4556',  '14079', 'Blonville-sur-Mer',     '1415', '1941-01-01', '1949-04-22', 'renvoi du recensement de 1954 (p. 185) et table du JO 1949 (p. 4183) : décret du 22 avril 1949, de Dozulé à Trouville-sur-Mer, avec Villers-sur-Mer ; aucun transfert dans les tables de 1941 à 1948. La base la met à Pont-l''Évêque de 1872 à 1941 (RESTE_A_FAIRE)'),
  ('G', '37853', '14701', 'Tourgéville',           '1415', '1941-01-01', '1949-04-22', 'idem ; Pont-l''Évêque dans la base de 1815 à 1941'),
  ('G', '32722', '71435', 'Saint-Julien-sur-Dheune', '7113', '1941-01-01', '1947-04-29', 'recensement de 1954, p. 731, renvoi (1) : « Par décret du 29 avril 1947, la commune de SAINT-JULIEN-SUR-DHEUNE, qui était rattachée au canton de COUCHES-LES-MINES, est désormais rattachée au canton de MONTCHANIN-LES-MINES »'),
  ('G', '32722', '71435', 'Saint-Julien-sur-Dheune', '7133', '1947-04-29', '1985-03-10', 'idem ; ligne « 2 33 » (Montchanin) en 1954, Montchanin au bord droit de la base (1985)'),
  ('G', '30112', '65381', 'Sabarros',              '6510', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 677, renvoi (1) : « Par décret du 6 décembre 1940, la commune de SABARROS, qui était rattachée au canton de CASTELNAU-MAGNOAC, est désormais rattachée au canton de GALAN » ; Galan en 1954'),
  ('G', '31471', '89351', 'Sainte-Magnance',       '8923', '1941-01-01', '1950-05-11', 'recensement de 1954, p. 882, renvoi (1) : « Par décret du 11 mai 1950, la commune de SAINTE-MAGNANCE, qui était rattachée au canton de QUARRÉ-LES-TOMBES, est désormais rattachée au canton de GUILLON »'),
  ('G', '31471', '89351', 'Sainte-Magnance',       '8917', '1950-05-11', '1954-01-01', 'idem'),
  ('G', '33119', '14764', 'Pont-d''Ouilly',        '1431', '1941-01-01', '1947-08-23', 'recensement de 1954, p. 193, renvoi (1) : « Par décret du 23 août 1947, les communes de SAINT-MARC-D''OUILLY (canton de THURY-HARCOURT) et d''OUILLY-LE-BASSET (canton de FALAISE-NORD) ont été réunies en une seule commune qui prend le nom de PONT-D''OUILLY et est rattachée au canton de FALAISE-NORD » ; l''atome est Saint-Marc-d''Ouilly'),
  ('G', '33119', '14764', 'Pont-d''Ouilly',        '1417', '1947-08-23', '1954-01-01', 'idem'),
  ('G', '780',   '42005', 'Andrézieux-Bouthéon',   '4231', '1955-01-01', '1965-01-18', 'recensement de 1968 (Loire p. 5, image), renvoi (1) : « Par décret du 18 janvier 1965, les communes d''Andrézieux (canton de Saint-Rambert-sur-Loire […]) et de Bouthéon (canton de Saint-Galmier […]) ont été réunies en une seule commune qui prend le nom d''Andrézieux-Bouthéon (canton de Saint-Galmier) »'),
  ('G', '780',   '42005', 'Andrézieux-Bouthéon',   '4223', '1965-01-18', '1968-01-01', 'idem ; ligne « 1 23 005 » en 1968'),
  ('G', '13554', '51244', 'Faux-Vésigneul',        '5126', '1955-01-01', '1967-03-22', 'recensement de 1968 (Marne p. 11, image), renvoi (1) : « Par décret du 22 mars 1967, les communes de Faux-sur-Coole (canton de Sompuis […]) et de Vésigneul-sur-Coole (canton d''Écury-sur-Coole […]) ont été réunies en une seule commune qui prend le nom de Faux-Vésigneul (canton d''Écury-sur-Coole) » ; l''atome est Faux-sur-Coole'),
  ('G', '13554', '51244', 'Faux-Vésigneul',        '5110', '1967-03-22', '1968-01-01', 'idem'),
-- H. lignes de 1954 que l'appariement n'a pas prises (trame « sans nom »)
  ('H', '6179',  '59116', 'Bry',                   '5950', '1954-01-01', '1968-01-01', 'recensement de 1954, p. 594 : « Bry 1 50 » (Le Quesnoy-Ouest) ; Le Quesnoy-Ouest en 1968'),
  ('H', '13227', '59217', 'Eth',                   '5950', '1954-01-01', '1968-01-01', 'idem, p. 596 : « Eth 1 50 »'),
  ('H', '40413', '59619', 'Villereau',             '5950', '1954-01-01', '1968-01-01', 'idem, p. 604, lu sur l''image : « Villereau 1 50 »'),
  ('H', '40512', '59626', 'Villers-Pol',           '5950', '1954-01-01', '1968-01-01', 'idem, p. 604, lu sur l''image : « Villers-Pol 1 50 » (l''OCR lit « 1 59 », Solre-le-Château)'),
  ('H', '41189', '59639', 'Wargnies-le-Grand',     '5950', '1954-01-01', '1968-01-01', 'idem, p. 604 : « Wargnies-le-Grand 1 50 »'),
  ('H', '41190', '59640', 'Wargnies-le-Petit',     '5950', '1954-01-01', '1968-01-01', 'idem, p. 604 : « Wargnies-le-Petit 1 50 »'),
  ('H', '41416', '17483', 'Yves',                  '1722', '1941-01-01', '1955-01-01', 'recensement de 1954, p. 223 : « Yves 2 22 » (Rochefort-Sud, l''OCR lit « vves ») ; Rochefort-Sud en 1940'),
  ('H', '28521', '70434', 'Quitteur',              '7008', '1941-01-01', '1955-01-01', 'recensement de 1954, p. 720 : « Quitteur 2 08 » (Fresne-Saint-Mamès) ; idem en 1940'),
  ('H', '6687',  '80164', 'Camon',                 '8009', '1954-01-01', '1968-01-01', 'recensement de 1954, p. 812 : « Camon 2 9 » (Amiens-3, l''OCR lit « Camor ») ; Amiens-3 en 1968'),
-- I. tables analytiques du JO
  ('I', '26952', '67376', 'Bischtroff-sur-Sarre',  '6706', '1941-01-01', '1961-12-21', 'recensement de 1954, p. 686 : « Bischtroff-sur-Sarre 4 06 » (Drulingen), Drulingen en 1940 ; puis table analytique du JO 1961, p. 11952 : « Communes de Bischtroff-sur-Sarre et de Wolfskirchen, au canton de Sarre-Union. — D. 21 déc. 1961 »'),
  ('I', '26952', '67376', 'Bischtroff-sur-Sarre',  '6720', '1961-12-21', '1968-01-01', 'idem'),
  ('I', '41340', '67552', 'Wolfskirchen',          '6706', '1955-01-01', '1961-12-21', 'idem (Drulingen en 1954 dans la base)'),
  ('I', '41340', '67552', 'Wolfskirchen',          '6720', '1961-12-21', '1968-01-01', 'idem'),
  ('I', '17999', '43108', 'Julliangès',            '4307', '1941-01-01', '1946-10-14', 'table analytique du JO 1946 : « Jullianges au canton de Craponne (Haute-Loire), p. 10475 » ; date de parution estimée par la page (`transferts_tables.py`) ; ligne « 2 08 » (Craponne) en 1954'),
  ('I', '17999', '43108', 'Julliangès',            '4308', '1946-10-14', '1954-01-01', 'idem'),
  ('I', '34921', '43228', 'Saint-Victor-sur-Arlanc', '4307', '1941-01-01', '1946-10-14', 'même table, même page : « Saint-Victor-sur-Arlanc au canton de Craponne » ; ligne « St-Victor-Arlanc 2 08 » en 1954 (p. 452), Craponne en 1968'),
  ('I', '34921', '43228', 'Saint-Victor-sur-Arlanc', '4308', '1946-10-14', '1968-01-01', 'idem'),
  ('I', '11926', '38149', 'Domarin',               '3837', '1955-01-01', '1964-12-18', 'table analytique du JO 1964, p. 11472 : « Domarin, Maubec et Meyrie, au canton de Bourgoin (Isère). — D. 18 déc. 1964 »'),
  ('I', '11926', '38149', 'Domarin',               '3804', '1964-12-18', '1968-01-01', 'idem'),
  ('I', '3599',  '70062', 'Belmont',               '7014', '1955-01-01', '1966-11-10', 'table analytique du JO 1966, p. 9996 : « Belmont et La Lanterne-et-les-Armonts. Rattachement au canton de Melisey (Haute-Saône). — D. 10 nov. 1966 »'),
  ('I', '3599',  '70062', 'Belmont',               '7016', '1966-11-10', '1968-01-01', 'idem'),
  ('I', '18695', '70295', 'La Lanterne-et-les-Armonts', '7014', '1955-01-01', '1966-11-10', 'idem'),
  ('I', '18695', '70295', 'La Lanterne-et-les-Armonts', '7016', '1966-11-10', '1968-01-01', 'idem'),
  ('I', '31866', '42223', 'Saint-Genest-Lerpt',    '4221', '1960-07-23', '1968-01-01', 'table analytique du JO 1960, p. 6725 : « Commune de Saint-Genest-Lerpt au canton de Saint-Etienne-Nord-Ouest (Loire) » ; la base clôt Le Chambon-Feugerolles au 1960-07-23 ; Saint-Étienne-Nord-Ouest en 1968'),
  ('I', '21644', '32247', 'Maurens',               '3210', '1973-09-23', '1981-10-16', 'table analytique du JO 1981, p. 9351 : « Maurens (Gers). Rattachement au canton de Gimont. — D. 16 oct. 1981 »'),
  ('I', '21644', '32247', 'Maurens',               '3209', '1981-10-16', '1985-03-10', 'idem'),
  ('I', '9767',  '38115', 'Saint-Martin-de-la-Cluze', '3840', '1973-09-23', '1979-06-11', 'table analytique du JO 1979, p. 4960 : « Commune de Saint-Martin-de-la-Cluze. Rattachement au canton de Monestier-de-Clermont (Isère). — D. 11 juin 1979 »'),
  ('I', '9767',  '38115', 'Saint-Martin-de-la-Cluze', '3818', '1979-06-11', '1998-03-15', 'idem'),
  ('I', '605',   '38320', 'Porcieu-Amblagnieu',    '3808', '1973-09-23', '1984-05-30', 'table analytique du JO 1984, p. 5058 : « Porcieu-Amblagnieu (Isère). Rattachement au canton de Morestel. — D. 30 mai 1984 »'),
  ('I', '605',   '38320', 'Porcieu-Amblagnieu',    '3819', '1984-05-30', '1998-03-15', 'idem'),
  ('I', '7331',  '82041', 'Cazals',                '8219', '1955-01-01', '1982-11-17', 'table analytique du JO 1982, p. 10473 : « Cazals (Tarn-et-Garonne). Rattachement au canton de Saint-Antonin-Noble-Val. — D. 17 nov. 1982 » ; Nègrepelisse, son canton de 1954, jusque-là'),
  ('I', '7331',  '82041', 'Cazals',                '8220', '1982-11-17', '1992-03-22', 'idem'),
  ('I', '3947',  '16041', 'Bessac',                '1621', '1955-01-01', '1970-08-19', 'table analytique du JO 1970, p. 8096 : « Bessac (Charente) au canton de Blanzac. — D. 19 août 1970 » ; Montmoreau, son canton de 1954, jusque-là'),
  ('I', '3947',  '16041', 'Bessac',                '1607', '1970-08-19', '1982-03-14', 'idem'),
-- J. jalon de 1954 mal découpé (voir t216_faux) : 1940, 1954 relu et 1968 d'accord
  ('J', '36078', '19257', 'Sérilhac',              '1904', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 235 : « 1 04 | Sérilhac » (Beynat), que l''extraction a lu arr. 4, canton 1 ; Beynat en 1940 et en 1968'),
  ('J', '36078', '19257', 'Sérilhac',              '1904', '1955-01-01', '1968-01-01', 'idem'),
  ('J', '4986',  '27090', 'Le Bosc-Roger-en-Roumois', '2707', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 308 : « 2 07 1|Bosc-Roger-en-Roumois (Le) » (Bourgtheroulde), lu arr. 7, canton 1 ; Bourgtheroulde en 1940 et en 1968'),
  ('J', '4986',  '27090', 'Le Bosc-Roger-en-Roumois', '2707', '1955-01-01', '1968-01-01', 'idem'),
-- K. jalons de 1954 ou de 1968 mal lus, relus sur l'image (voir t216_faux)
  ('K', '21168', '21338', 'Lamargelle', '2130', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 251, image : « 2 30 Lamargelle » (Saint-Seine-l''Abbaye ; l''OCR lit « 2 36 », Venarey) ; idem en 1940 et en 1968'),
  ('K', '21168', '21338', 'Lamargelle', '2130', '1955-01-01', '1968-01-01', 'idem'),
  ('K', '7388', '43045', 'Ceyssac', '4319', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 449, image : « 2 19 Ceyssac » (Le Puy-Nord-Ouest ; l''OCR lit « 2 12 ») ; idem en 1940 et en 1968'),
  ('K', '7388', '43045', 'Ceyssac', '4319', '1955-01-01', '1968-01-01', 'idem'),
  ('K', '17172', '65222', 'Hitte', '6523', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 674, image : « 3 23 Hitte » (l''OCR lit « 3 22 ») ; idem en 1940 et en 1968'),
  ('K', '17172', '65222', 'Hitte', '6523', '1955-01-01', '1968-01-01', 'idem'),
  ('K', '4715', '60330', 'Laboissière-en-Thelle', '6028', '1941-01-01', '1954-01-01', 'recensement de 1954, p. 611, image : « 1 28 » (Noailles ; l''OCR lit « 1 23 », Méru) ; recensement de 1968 (Oise p. 11, image) : « 1 28 330 » ; Noailles en 1940 et en 1998'),
  ('K', '4715', '60330', 'Laboissière-en-Thelle', '6028', '1955-01-01', '1998-03-15', 'idem'),
  ('K', '4696', '43034', 'Boisset', '4303', '1955-01-01', '1968-01-01', 'recensement de 1968 (Haute-Loire p. 5, image) : « 3 03 034 Boisset » (Bas-en-Basset ; lecture contestée, la base avait pris 08, Craponne) ; Bas-en-Basset en 1954 et en 1985'),
  ('K', '4696', '43034', 'Boisset', '4303', '1973-09-23', '1985-03-10', 'idem'),
  ('K', '17493', '55295', 'Lisle-en-Barrois', '5523', '1955-01-01', '1968-01-01', 'recensement de 1968 (Meuse p. 10, image) : « 1 23 295 » (Vaubecourt ; lecture contestée, la base avait pris 25, Vavincourt) ; Vaubecourt en 1954 et en 1998'),
  ('K', '17493', '55295', 'Lisle-en-Barrois', '5523', '1985-01-01', '1998-03-15', 'idem'),
  ('K', '38966', '55532', 'Vaubecourt', '5523', '1955-01-01', '1968-01-01', 'recensement de 1968 (Meuse p. 16, image) : « 1 23 532 Vaubecourt », chef-lieu de son canton (lecture contestée, la base avait pris 25, Vavincourt)'),
  ('K', '38966', '55532', 'Vaubecourt', '5523', '1973-09-23', '1998-03-15', 'idem'),
  ('K', '28684', '33350', 'Rauzan', '3337', '1955-01-01', '1968-01-01', 'recensement de 1968 (Gironde p. 13, image) : « 5 37 350 Rauzan » (Pujols ; la base avait pris 47, Sauveterre) ; Pujols en 1954 et en 1982'),
  ('K', '28684', '33350', 'Rauzan', '3337', '1973-09-23', '1982-03-14', 'idem'),
  ('K', '30879', '30243', 'Saint-Christol-lès-Alès', '3003', '1955-01-01', '1968-01-01', 'recensement de 1968 (Gard p. 10, image) : « 1 03 243 » (Alès-Ouest ; la base avait pris 05, Anduze) ; Alès-Ouest en 1954 et en 1992'),
  ('K', '30879', '30243', 'Saint-Christol-lès-Alès', '3003', '1973-09-23', '1992-03-22', 'idem'),
  ('K', '21602', '55325', 'Maucourt-sur-Orne', '5508', '1955-01-01', '1968-01-01', 'recensement de 1968 (Meuse p. 11, image) : « 3 08 325 » (Étain ; la base avait pris 06, Damvillers) ; Étain en 1954 et en 1998'),
  ('K', '21602', '55325', 'Maucourt-sur-Orne', '5508', '1973-09-23', '1998-03-15', 'idem'),
  ('K', '24630', '59422', 'Naves', '5913', '1955-01-01', '1968-01-01', 'recensement de 1968 (Nord p. 15, image) : « 2 13 422 Naves » (Cambrai-Est ; la base avait pris 15, Carnières) ; Cambrai-Est en 1954 et en 1994'),
  ('K', '24630', '59422', 'Naves', '5913', '1982-03-14', '1994-03-20', 'idem'),
  ('K', '29495', '35243', 'Romagné', '3513', '1955-01-01', '1968-01-01', 'recensement de 1968 (Ille-et-Vilaine p. 10, image) : « 1 13 243 Romagné » (Fougères-Sud ; la base avait pris 15, La Guerche) ; Fougères-Sud en 1954 et en 1992'),
  ('K', '29495', '35243', 'Romagné', '3513', '1973-09-23', '1992-03-22', 'idem'),
  ('K', '39392', '57706', 'Vergaville', '5708', '1955-01-01', '1968-01-01', 'recensement de 1968 (Moselle p. 21, image) : « 2 08 706 Vergaville » (Dieuze ; la base avait pris 06, Château-Salins) ; Dieuze en 1954 et en 1992'),
  ('K', '39392', '57706', 'Vergaville', '5708', '1973-09-23', '1992-03-22', 'idem'),
  ('K', '17668', '67226', 'Ittenheim', '6722', '1955-01-01', '1968-01-01', 'recensement de 1968 (Bas-Rhin p. 10, image) : « 6 22 226 Ittenheim » ; la ligne « 6 31 » prise pour elle est celle d''Ittlenheim (67228) ; Schiltigheim en 1954, Truchtersheim par l''acte de 1973 (`137`)'),
  ('K', '11644', '09105', 'Daumazan-sur-Arize', '0908', '1955-01-01', '1968-01-01', 'recensement de 1968 (Ariège p. 6, image) : « 2 08 105 » (lecture « majorité » 06, la base l''avait prise) ; idem en 1954 et dès 1985'),
  ('K', '15140', '2B354', 'Vivario', '2058', '1955-01-01', '1968-01-01', 'recensement de 1968 (Corse p. 12, image) : « 3 58 354 Vivario » (lecture unique 56) ; idem en 1954 et en 1973'),
  ('K', '17904', '40129', 'Josse', '4023', '1955-01-01', '1968-01-01', 'recensement de 1968 (Landes p. 6, image) : « 1 23 129 Josse » (« majorité » 25) ; idem en 1954 et dès 1973'),
  ('K', '21729', '63217', 'La Mayrand', '6303', '1955-01-01', '1968-01-01', 'recensement de 1968 (Puy-de-Dôme, image) : « 3 03 217 Mayrand (La) » (lecture unique 05) ; idem en 1954'),
  ('K', '22914', '39343', 'Monnetay', '3927', '1955-01-01', '1968-01-01', 'recensement de 1968 (Jura p. 12, image) : « 2 27 343 Monnetay » (lecture unique 21) ; idem en 1954 et dès 1973'),
  ('K', '28521', '70434', 'Quitteur', '7008', '1955-01-01', '1968-01-01', 'recensement de 1968 (Haute-Saône p. 13, image) : « 2 08 434 Quitteur » (« majorité » 06) ; idem en 1954 (famille H)'),
  ('K', '41416', '17483', 'Yves', '1722', '1955-01-01', '1968-01-01', 'recensement de 1968 (Charente-Maritime p. 15, image) : « 2 22 483 Yves » (« majorité » 21) ; idem en 1954 (famille H) ; Rochefort-Nord par le décret 85-128'),
  ('K', '5559', '49042', 'Brain-sur-lAuthion', '4903', '1955-01-01', '1968-01-01', 'recensement de 1968 (Maine-et-Loire p. 6, image) : « 1 03 042 » (lecture contestée, la base avait pris 05) ; idem en 1954'),
  ('K', '38088', '49353', 'Trélazé', '4903', '1955-01-01', '1973-09-23', 'recensement de 1968 (Maine-et-Loire p. 13, image) : « 1 03 353 Trélazé » — la ligne lue pour 49353 était celle de Seiches-sur-le-Loir, le jalon n''avait pas été posé ; idem en 1954'),
  ('K', '696',   '59009', 'Annappes',              '5933', '1955-01-01', '1968-01-01', 'recensement de 1968 (Nord p. 7, image) : « 5 33 009 Annappes », Lannoy (lecture unique 35, prise par la base, et reportée par `81` jusqu''en 1982) ; Lannoy en 1954 ; Anstaing et Ascq, ses voisines, à Lannoy de 1968 à 1982'),
-- L. composition d'un décret que la base porte déjà pour les voisines
  ('L', '29566', '57593', 'Roncourt',              '5742', '1973-09-23', '1985-03-10', 'décret 67-670 (JORF 1967-08-09) : Roncourt au canton de Rombas ; décret 84-1235 (JORF 1984-12-30) : au canton de Marange-Silvange (« Roneourt ») ; Amanvillers, des deux mêmes listes, est en 5742 puis 5748 aux mêmes dates dans la base'),
  ('L', '29566', '57593', 'Roncourt',              '5748', '1985-03-10', '1992-03-22', 'idem'),
  ('L', '13370', '38158', 'Eybens',                '3814', '1955-01-01', '1985-03-10', 'Grenoble-Sud en 1954 (« 1 14 ») ; décret 73-766 (JORF 1973-08-04) : canton d''Échirolles avec Bresson et Échirolles, que la base range en 3814 de 1973 à 1985 (Bresson) ; Eybens au canton d''Eybens par le décret 85-92'),
  ('L', '12421', '38151', 'Échirolles',            '3814', '1973-09-23', '1985-03-10', 'décret 73-766 : la commune d''Échirolles au canton d''Échirolles, 3814 dans la base pour Bresson ; Grenoble-Sud en 1968 ; scindée en 1985 (3847, 3854)'),
  ('L', '19045', '54304', 'Laxou',                 '5439', '1985-03-10', '1998-11-13', 'décret 82-82 (JORF 1982-01-26) : canton de Laxou, avec la commune de Laxou ; Laxou (5439) au bord droit de la base. La base la laisse à Pompey jusqu''en 1985 (RESTE_A_FAIRE)'),
  ('L', '19080', '90063', 'Lebetain',              '9012', '1982-03-14', '1985-03-10', 'décret de janvier 1970 ([500541], JORF 1970-01-19) : Lebetain au canton de Beaucourt, avec Beaucourt, Croix, Fêche-l''Église, Montbouton, Saint-Dizier-l''Évêque, Villars-le-Sec, que la base garde à Beaucourt de 1982 à 1985 ; à Delle au 10 mars 1985'),
-- P. Le Quesnoy-Ouest, 1941-1954 (voir t216_faux pour ses sept autres communes)
  ('P', '6179', '59116', 'Bry', '5950', '1941-01-01', '1954-01-01', 'arrêté du 9 pluviôse an X (29 janvier 1802, Rondonneau t. 8, Nord, arrondissement d''Avesnes) : « Quesnoy (Ouest). […] Bry, Eth, Frasnoy, Gommegnies, Jenlain, Maresches, Orsinval, Preux-au-Sart, le Quesnoy (partie de l''Ouest), Sepmeries, Villereau, Villers-Pol, le Grand-Wargnies, le Petit-Wargnies » ; Le Quesnoy-Ouest au recensement de 1954 ; aucun acte dans les tables du JO de 1941 à 1953'),
  ('P', '13227', '59217', 'Eth', '5950', '1941-01-01', '1954-01-01', 'idem'),
  ('P', '40413', '59619', 'Villereau', '5950', '1941-01-01', '1954-01-01', 'idem'),
  ('P', '40512', '59626', 'Villers-Pol', '5950', '1941-01-01', '1954-01-01', 'idem'),
  ('P', '41189', '59639', 'Wargnies-le-Grand', '5950', '1941-01-01', '1954-01-01', 'idem'),
  ('P', '41190', '59640', 'Wargnies-le-Petit', '5950', '1941-01-01', '1954-01-01', 'idem'),
-- M. la composition d'Hautmont, 1958-1968 (voir t216_coupe)
  ('M', '17844', '59324', 'Jeumont',               '5945', '1941-01-01', '1954-01-01', 'décret du 26 mars 1958, art. 2 : « les communes de Marpent et de Jeumont, dépendant actuellement du canton de Maubeuge-Sud » ; Maubeuge-Sud au recensement de 1954 (« 1 45 ») ; la coupe de Maubeuge en 1910 donne déjà Boussois, Recquignies, Rousies au Sud'),
  ('M', '21322', '59385', 'Marpent',               '5944', '1958-03-26', '1968-01-01', 'idem ; « 1 45 Murpeni » au recensement de 1954 ; sa ligne 1941-1968 au Nord est coupée au décret et corrigée avant (`t216_coupe`, `t216_faux`)'),
  ('M', '3158',  '59058', 'Beaufort',              '5969', '1958-03-26', '1968-01-01', 'décret du 26 mars 1958 (JORF 1958-03-27, p. 3009), art. 1er : canton d''Hautmont créé avec Hautmont, Saint-Remy-du-Nord, Limont-Fontaine, Éclaibes et Beaufort, « dépendant actuellement du canton de Maubeuge-Nord », et Neuf-Mesnil, « distraite du canton de Bavay » ; la base ne l''ouvrait qu''en 1968'),
  ('M', '12429', '59187', 'Éclaibes',              '5969', '1958-03-26', '1968-01-01', 'idem'),
  ('M', '16811', '59291', 'Hautmont',              '5969', '1958-03-26', '1968-01-01', 'idem'),
  ('M', '19617', '59351', 'Limont-Fontaine',       '5969', '1958-03-26', '1968-01-01', 'idem'),
  ('M', '24753', '59424', 'Neuf-Mesnil',           '5969', '1958-03-26', '1968-01-01', 'idem'),
  ('M', '34399', '59543', 'Saint-Remy-du-Nord',    '5969', '1958-03-26', '1968-01-01', 'idem'),
  ('M', '5426',  '59103', 'Boussières-sur-Sambre', '5910', '1955-01-01', '1961-11-15', 'table analytique du JO 1961 : « Commune de Boussières-sur-Sambre, au canton d''Haumont (Nord). — D. 15 nov. 1961 » ; Berlaimont en 1954'),
  ('M', '5426',  '59103', 'Boussières-sur-Sambre', '5969', '1961-11-15', '1968-01-01', 'idem'),
-- N. actes lus dans le texte intégral du JO ou ses tables, pour des communes
--    que leur canton de départ garde jusqu'à l'acte (il continue, toutes ses
--    autres communes avec lui)
  ('N', '13252', '25224', 'Étouvans',              '2503', '1973-09-23', '1982-03-14', 'Audincourt depuis 1820 ; aucun acte de 1973 ne touche Audincourt (vingt communes en 1973 et en 1981 dans la base) ; le décret du 20 janvier 1982 (Doubs, JORF 1982-01-22, art. 5) la met au nouveau canton de Pont-de-Roide'),
  ('N', '10942', '27184', 'Crasville',             '2739', '1982-03-14', '1992-03-22', 'décret 82-56 (Eure, JORF 1982-01-22, art. 3) : canton de Louviers-Sud « Crosville », que le rectificatif du JO du 5 février 1982 (p. 337) fait lire « Crasville » ; Louviers-Sud au bord droit'),
  ('N', '11207', '27192', 'Crosville-la-Vieille',  '2724', '1985-03-10', '1992-03-22', 'idem : la ligne de Louviers-Sud 1982-1985 venait de la coquille « Crosville » (corrigée, voir t216_faux) ; Le Neubourg avant et après'),
  ('N', '27041', '30197', 'Plans',                 '3002', '1955-01-01', '1973-09-23', 'recensement de 1968 (Gard p. 9, image) : « 1 02 197 Plans (Les) », Alès-Est ; la ligne avait été prise pour celle des Plantiers ; Alès-Est en 1954 ; décret 73-721 : Alès-Sud-Est'),
  ('N', '20084', '32065', 'Brouilh-Monbert',       '3211', '1973-09-23', '1974-07-08', 'table analytique du JO 1974 : « Communes de Monbert et Le Brouilh (Gers). Fusion et rattachement au canton d''Auch-Sud-Ouest. — D. 8 juil. 1974, p. 7352 » ; Jegun jusque-là'),
  ('N', '20084', '32065', 'Brouilh-Monbert',       '3231', '1974-07-08', '1985-03-10', 'idem'),
  ('N', '36108', '47299', 'Sérignac-Péboudou',     '4717', '1973-09-23', '1974-02-04', 'table analytique du JO 1974 : « Commune de Sérignac-Péboudou (Lot-et-Garonne). Rattachement au canton de Castillonnès. — D. 4 février 1974, p. 1591 » ; Lauzun jusque-là'),
  ('N', '36108', '47299', 'Sérignac-Péboudou',     '4709', '1974-02-04', '1988-09-25', 'idem'),
  ('N', '41138', '70582', 'Vy-lès-Rupt',           '7006', '1973-09-23', '1975-06-04', 'table analytique du JO 1975 : « Commune de Vy-lès-Rupt. Rattachement au canton de Scey-sur-Saône (Haute-Saône). — D. 4 juin 1975, p. 5883 » ; Dampierre-sur-Salon jusque-là'),
  ('N', '41138', '70582', 'Vy-lès-Rupt',           '7024', '1975-06-04', '1985-03-10', 'idem'),
  ('N', '19386', '95341', 'Livilliers',            '7815', '1941-01-01', '1951-05-25', 'table analytique du JO 1951 : « Livilliers au canton de Pontoise (Seine-et-Oise), p. 5233 » (date de parution estimée par la page : 1951-05-25) ; L''Isle-Adam en 1940 ; `127` (seine_idf.sql) la pose à Pontoise dès 1955'),
  ('N', '19386', '95341', 'Livilliers',            '7832', '1951-05-25', '1955-01-01', 'idem'),
  ('N', '15952', '52228', 'Grandchamp',            '5217', '1973-09-23', '1974-01-01', 'Longeau en 1968 ; le décret 73-816 ne touche que Chaumont et Saint-Dizier ; absorbée au 1er janvier 1974 (fin de sa vie ANR)'),
  ('N', '34638', '33476', 'Saint-Seurin-de-Cadourne', '3329', '1955-01-01', '1956-10-28', 'table analytique du JO 1956 : « Commune de Saint-Seurin-de-Cadourne, au canton de Pauillac (Gironde), p. 10368 » (parution estimée par la page : 1956-10-28) ; Lesparre en 1954 (« 4 29 »), Pauillac en 1968 (« 4 33 »)'),
  ('N', '34638', '33476', 'Saint-Seurin-de-Cadourne', '3333', '1956-10-28', '1968-01-01', 'idem'),
  ('N', '38592', '70513', 'Vaivre-et-Montoille',   '7029', '1973-09-23', '1985-03-10', 'décret du 13 juillet 1973 (JORF 1973-07-17) : canton de Vesoul-Ouest « comprenant les communes d''Andelarre, […] Pusy et Epenoux et La Vaivre » ; Vesoul-Ouest au bord droit'),
  ('N', '19740', '77255', 'Livry-sur-Seine',       '7718', '1955-01-01', '1976-03-07', 'décret du 28 octobre 1975 (JORF 1975-11-09) : « En remplacement des cantons de Melun-Nord et de Melun-Sud […] un canton de Melun-Sud […] comprend les communes de La Rochette et Livry-sur-Seine » ; Melun-Nord de 1815 à 1954 ; effet aux cantonales du 7 mars 1976'),
  ('N', '19740', '77255', 'Livry-sur-Seine',       '7719', '1976-03-07', '1994-03-20', 'idem'),
  ('N', '8967',  '27153', 'Chauvincourt-Provemont', '2715', '1982-03-14', '1992-03-22', 'Étrépagny depuis le décret de 1947 (table du JO 1947, p. 5899) et au bord droit ; les décrets de l''Eure de 1982 (82-56 : Évreux, Vernon, Louviers) ne touchent pas Étrépagny, qui garde ses dix-neuf autres communes'),
-- O. communes rétablies : le canton de la commune dont elles sortent
  ('O', '20456', '52297', 'Luzy-sur-Marne',        '5229', '1979-01-01', '1982-03-14', 'table analytique du JO 1979 : « Luzy-sur-Marne (Haute-Marne). Détachement de la commune de Foulain. — Arr. 23 janv. 1979 » ; Foulain à Chaumont-Sud depuis 1976 dans la base, Chaumont-Sud au bord droit'),
  ('O', '16563', '53111', 'La Haie-Traversaine',   '5301', '1986-01-01', '1992-03-22', 'table analytique du JO 1987 : « La Haie-Traversaine (Mayenne). Erection en commune distincte d''Ambrières-les-Vallées. — Arr. 7 nov. 1986 et 17 déc. 1986 » ; Ambrières-les-Vallées et le bord droit : Ambrières'),
  ('O', '22789', '54388', 'Mouacourt',             '5401', '1986-01-01', '1998-03-15', 'table analytique du JO 1987 : « Coincourt, Mouacourt et Xures (Meurthe-et-Moselle). Erection en communes distinctes de Parroy. — Arr. 26 déc. 1986 » ; Parroy, Coincourt, Xures et le bord droit : Arracourt'),
  ('O', '11743', '57173', 'Desseling',             '5710', '1985-01-01', '1992-03-22', 'table analytique du JO 1985 : « Desseling (Moselle). Erection en commune distincte de Belles-Forêts. — Arr. 22 nov. 1985 » ; Belles-Forêts et le bord droit : Fénétrange'),
  ('O', '18157', '67247', 'Kolbsheim',             '6743', '1973-09-23', '1974-01-01', 'décret de juillet 1973 (JORF 1973-07-17, art. 3) : canton de Mundolsheim « comprenant les communes d''Achenheim, Breuschwickersheim, […] Kolbsheim » ; associée à Duppigheim de 1974 à 1982'),
  ('O', '18157', '67247', 'Kolbsheim',             '6708', '1982-01-01', '1992-03-22', 'table analytique du JO 1982 : « Kolbsheim (Bas-Rhin). Erection en commune distincte de Duppigheim. — Arr. 6 janv. 1982 » ; Duppigheim et le bord droit : Geispolsheim'),
-- Z. Saint-Étienne 1969-1973 : l'ancienne commune de Saint-Victor-sur-Loire,
--    annexée en 1969, reste au canton de Firminy jusqu'au décret 73-662, qui
--    la nomme pour la donner à Nord-Ouest-II (une annexion ne déplace pas les
--    limites de canton). Fraction de la ville dans un autre canton, modèle de
--    Chambéry 1961-1973. Terrenoire et Rochetaillée, dans des cantons de la
--    ville, ne demandent que des ancres (coupes_ville_ancres.csv).
  ('Z', '31635#4208', '42218', 'Saint-Étienne (ancienne commune de Saint-Victor-sur-Loire)', '4208', '1969-01-01', '1973-09-23', 'annexée le 18 octobre 1969 (ANR : 1969-01-01), restée du canton de Firminy jusqu''au décret 73-662 du 13 juillet 1973 (JO du 17 juillet, jorf_txt/JORF_19730717_164_col.txt), qui donne « l''ancienne commune de Saint-Victor-sur-Loire » à Nord-Ouest-II ; ligne fermée 42218-4. RÈGLE appliquée le 20 décembre 2026, à valider par Adrien'),
  ('O', '39852', '18279', 'Vierzon (commune créée en 1886)', '1829', '1886-01-01', '1887-01-01', 'signalé par Adrien le 20 décembre 2026 (trou à Vierzon en 1886) : l''ANR fait naître l''atome le 1er janvier 1886 et réduit d''autant Vierzon-Village (39851, canton de Vierzon, 7 206 → 6 165 ha), mais ses rattachements ne commencent qu''en 1887 ; le canton de la commune dont il sort, qui est aussi le sien de 1887 à 1937'),
-- Q. Rennes et Brest, 1955-1992 : recensements relus, puis l'unité du canton
--    numéroté qui continue (voir l'en-tête)
  ('Q', '104',   '35001', 'Acigné',                '3531', '1955-01-01', '1973-09-23', 'recensement de 1954 (3531, p93_1954) et de 1968, relu à l''image (« 3 31 001 Acigné », p. 9 du fascicule) : la ligne manquait à l''extraction de 1968'),
  ('Q', '104',   '35001', 'Acigné',                '3531', '1973-09-23', '1992-03-22', 'décret 73-723 : Rennes-VI « Acigné, Cesson-Sévigné, Thorigné » et une part de la ville ; la base range Rennes-VI en 3531 (Cesson-Sévigné 1973-1992) ; renommé Rennes-Est en 1985'),
  ('Q', '32220', '35278', 'Saint-Grégoire',        '3529', '1955-01-01', '1973-09-23', 'recensement de 1954 (3529) et de 1968, relu à l''image (« 3 29 278 Saint-Grégoire », p. 17) : la ligne manquait à l''extraction'),
  ('Q', '8107',  '35055', 'Chantepie',             '3546', '1973-09-23', '1992-03-22', 'décret 73-723 : Rennes-VII « Chantepie, Vern-sur-Seiche » et une part de la ville ; 82-80 le divise, Rennes-VII-1 garde les deux communes ; renommé Rennes-Sud-Est en 1985 (décret du 16 janvier 1985), 3546 en 1992'),
  ('Q', '39441', '35352', 'Vern-sur-Seiche',       '3546', '1973-09-23', '1992-03-22', 'idem'),
  ('Q', '15781', '29061', 'Gouesnou',              '2904', '1955-01-01', '1973-09-23', 'recensement de 1954 (2904) et de 1968, relu à l''image (« 1 04 061 Gouesnou », p. 10) : la ligne manquait à l''extraction'),
  ('Q', '15781', '29061', 'Gouesnou',              '2944', '1973-09-23', '1992-03-22', 'décret 73-720 : Brest-VII « Bohars, Gouesnou, Guipavas, Le Relecq-Kerhuon » ; 85-74 garde le nom Brest-VII (Bohars, Gouesnou, Guilers) et en sort Guipavas ; 91-211 le partage, la plus grande part (26,5 km² contre 12,3) va à 2944'),
  ('Q', '4606',  '29011', 'Bohars',                '2944', '1973-09-23', '1992-03-22', 'idem'),
  ('Q', '16427', '29069', 'Guilers',               '2944', '1985-03-10', '1992-03-22', 'décret 85-74 : Brest-VII « Bohars, Gouesnou, Guilers » ; 2944 comme ci-dessus'),
-- R. Mézidon-Canon et Lisieux-III, 1985-1992 : l'article de 85-144 dont la
--    base porte déjà les douze autres communes en 1449
  ('R', '11072', '14201', 'Crèvecœur-en-Auge',     '1449', '1985-03-10', '1992-03-22', 'décret 85-144 (JORF 1985-02-01) : Lisieux-III, dix-huit communes ; les douze autres y sont en base (1449). 91-210 « crée » Lisieux-III sans elles : si 85-144 est tombé, les dix-huit sont à revoir ensemble (RESTE_A_FAIRE)'),
  ('R', '12371', '14359', 'Lécaude',               '1449', '1985-03-10', '1992-03-22', 'idem'),
  ('R', '23326', '14444', 'Monteille',             '1449', '1985-03-10', '1992-03-22', 'idem'),
  ('R', '19718', '14473', 'Notre-Dame-de-Livaye',  '1449', '1985-03-10', '1992-03-22', 'idem'),
  ('R', '32875', '14604', 'Saint-Laurent-du-Mont', '1449', '1985-03-10', '1992-03-22', 'idem'),
  ('R', '33035', '14608', 'Saint-Loup-de-Fribois', '1449', '1985-03-10', '1992-03-22', 'idem'),
-- S. des décrets relus qui ne déplacent pas la commune
  ('S', '21779', '62563', 'Mazingarbe',            '6232', '1973-09-23', '1982-03-14', 'décret 73-818 (JORF 1973-08-17) : Liévin-Nord perd Nœux-les-Mines (art. 7) et prend Éleu (art. 6), rien d''autre ; 82-35 la dit encore à Liévin-Nord, avec Grenay. La base range Liévin-Nord en 6232 (Nœux 1964-1973, Grenay 1941-1999) ; les deux bords y sont'),
  ('S', '12336', '67112', 'Duttlenheim',           '6708', '1973-09-23', '1992-03-22', 'recensement de 1968 (« 1 08 », Geispolsheim) ; décret 73-670 (JORF 1973-07-17) : Geispolsheim perd Illkirch, Ostwald et Lingolsheim, rien d''autre ; aucun acte vers Molsheim dans les tables du JO 1973-1990 : le passage est celui de 1992 que la base porte'),
  ('S', '22076', '62570', 'Méricourt',             '6252', '1973-09-23', '1985-03-10', 'décret 73-818, art. 5 : « Canton d''Avion comprenant les communes d''Avion, Drocourt, Méricourt et Rouvroy » : commune entière ; coupée en 1985'),
  ('S', '17449', '64269', 'Idron',                 '6431', '1976-03-07', '1982-03-14', 'décret 73-669 : Pau-II-Est « Nousty, Artigueloutan, Ousse, Lée et Idron » ; le décret de 1975 (JORF 1975-09-26) ne récrit que Pau-III et Pau-IV : Idron reste entière à Pau-II-Est jusqu''en 1982'),
-- T. 1941-1954 : le canton de 1954, sans acte entre les deux
  ('T', '9392',  '65146', 'Chis',                  '6521', '1941-01-01', '1954-01-01', 'recensement de 1954 (« 3 21 Chis », p. 673, sans renvoi) ; aucun acte dans les tables du JO 1941-1953. La base la met à Pouyastruc jusqu''en 1941, l''arrêté de l''an X à Aubarède : écart d''avant 1941 (RESTE_A_FAIRE)'),
  ('T', '6687',  '80164', 'Camon',                 '8009', '1941-01-01', '1954-01-01', 'recensement de 1954 (Amiens-3) ; aucun acte dans les tables du JO 1941-1953. La base la met à Amiens-2 jusqu''en 1941 : écart d''avant 1941 (RESTE_A_FAIRE)'),
-- U. villes qu'aucun texte ne coupait encore pendant le trou : commune entière
  ('U', '7140',  '82033', 'Castelsarrasin',        '8204', '1955-01-01', '1973-09-23', 'recensement de 1954 (8204) ; décret 73-676 (JORF 1973-07-17), art. 2 : « En remplacement du canton de Castelsarrasin » sont créés Castelsarrasin-I et -II : la ville n''était pas coupée avant'),
  ('U', '37523', '74281', 'Thonon-les-Bains',      '7427', '1955-01-01', '1998-03-15', 'recensement de 1954 (7427) ; décret du 26 février 1997 (JORF 1997-02-27) : crée Thonon-Ouest, « Le canton de Thonon-les-Bains est modifié par voie de conséquence et prend la dénomination de Thonon-les-Bains-Est » ; 7427 est l''unité de Thonon-Est'),
  ('U', '319',   '73008', 'Aix-les-Bains',         '7303', '1955-01-01', '1985-03-10', 'recensement de 1954 (7303) ; décret de 1973 (JORF 1973-08-04), art. 3 : « L''ancien canton d''Aix-les-Bains [...] est composé de la seule commune d''Aix-les-Bains » ; coupée par le décret de 1985 (JORF 1985-01-24, art. 3), 7303 au Centre'),
  ('U', '30616', '57606', 'Saint-Avold',           '5727', '1973-09-23', '1985-03-10', 'décret de 1967 (JORF 1967-08-09), art. 6 : « Le canton de Saint-Avold comprend les communes de Saint-Avold, Altviller [...] » ; coupée par le décret de 1984 (JORF 1984-12-30, art. 3), « en remplacement des cantons de Freyming-Merlebach et de Saint-Avold »'),
  ('U', '840',   '64024', 'Anglet',                '6442', '1973-09-23', '1982-03-14', 'décret 73-669 (JORF 1973-07-17), art. 2 : « Canton d''Anglet, constitué par la totalité de la commune d''Anglet » ; partagé en 1982 entre Anglet-Nord (6442, 13,70 km²) et Anglet-Sud (6450, 13,21 km²) : la plus grande part (règle du 13 octobre)'),
  ('U', '39301', '69259', 'Vénissieux',            '6941', '1973-09-23', '1985-03-10', 'décret de 1973 (JORF 1973-07-17), art. 1 : « un canton comprenant la commune de Vénissieux » ; divisé par 82-66 (art. 5), effet en 1985 comme Villeurbanne (art. 6) dans la base ; Vénissieux-Nord (6941, 9,13 km²) contre Sud (6942, 6,29 km²) : la plus grande part (règle du 13 octobre)'),
-- V. fractions de ville dont la ligne et les ancres sont déjà en base
  ('V', '7140#8204', '82033', 'Castelsarrasin-I',  '8204', '1973-09-23', '1992-03-22', 'décret 73-676, art. 2 : Castelsarrasin-I, la portion de la ville que délimitent la rue de l''Usine, l''avenue de Moissac, les boulevards du 4-Septembre et de la République et l''avenue de Toulouse ; ligne 82033-1973 (1973-2013) et ancres non datées déjà en base, la fraction n''avait d''appartenance qu''à partir de 1992'),
  ('V', '7140#8225', '82033', 'Castelsarrasin-II', '8225', '1973-09-23', '1992-03-22', 'idem, Castelsarrasin-II : le reste de la ville et cinq communes'),
-- W. villes coupées dont le régime de 1940 dure jusqu'au décret de 1973 : leurs fractions de 1940
  ('W', '26299#6430', '64445', 'Pau-Est (fraction)', '6430', '1941-01-01', '1968-01-01', 'décret 73-669 (JORF 1973-07-17), art. 1 : « En remplacement des cantons de Pau-Est et Pau-Ouest » ; aucun acte cantonal pour Pau dans les tables du JO 1941-1973 : les fractions de 1940 valent jusqu''au jalon de 1968'),
  ('W', '26299#6431', '64445', 'Pau-Ouest (fraction)', '6431', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '659#8007', '80021', 'Amiens (8007)', '8007', '1941-01-01', '1968-01-01', 'décret de 1973 (JORF 1973-08-04), art. 1 : « En remplacement des cantons d''Amiens-Nord-Est, Amiens-Nord-Ouest, Amiens-Sud-Est et Amiens-Sud-Ouest » ; aucun acte cantonal pour Amiens dans les tables du JO 1941-1973'),
  ('W', '659#8008', '80021', 'Amiens (8008)', '8008', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '659#8009', '80021', 'Amiens (8009)', '8009', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '659#8010', '80021', 'Amiens (8010)', '8010', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '5761#2903', '29019', 'Brest (2903)', '2903', '1941-01-01', '1968-01-01', 'décret 73-720 (JORF 1973-07-25), art. 2 : « En remplacement des cantons de Brest-I, Brest-II et Brest-III » ; aucun acte cantonal dans les tables du JO 1941-1973 (la fusion de 1945, décret 45-2342, ne touche pas aux cantons)'),
  ('W', '5761#2904', '29019', 'Brest (2904)', '2904', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '5761#2905', '29019', 'Brest (2905)', '2905', '1941-01-01', '1968-01-01', 'idem'),
  ('W', '891#7403', '74010', 'Annecy-Nord (fraction)', '7403', '1941-01-01', '1973-09-23', 'décret de 1973, art. 4 : « Les cantons d''Annecy-Nord et Annecy-Sud sont » redécoupés ; aucun acte cantonal pour Annecy dans les tables du JO 1941-1973'),
  ('W', '891#7404', '74010', 'Annecy-Sud (fraction)', '7404', '1941-01-01', '1973-09-23', 'idem'),
-- X. Seine-et-Oise, Rhône, Yvelines, Val-d'Oise 1964-1992
  ('X', '35344#7810', '95585', 'Sarcelles (Écouen-Lochères)', '7810', '1964-03-08', '1968-01-01', 'décret du 28 janvier 1964 (JO du 30 janvier 1964, jorf_txt/JORF_19640130_25_col.txt), art. 7 : « la partie de la commune de Sarcelles sise à l''Est et au Sud » de la déviation de la RN 16 ; ligne 95585-1964 déjà tracée'),
  ('X', '35344#C78-Sarcelles-Centre', '95585', 'Sarcelles (Sarcelles-Centre)', 'C78-Sarcelles-Centre', '1964-03-08', '1968-01-01', 'idem, « la partie de la ville de Sarcelles sise à l''Ouest et au Nord »'),
  ('X', '35344', '95585', 'Sarcelles', '9523', '1968-01-01', '1976-03-07', 'décret 67-593 (JO du 22 juillet 1967), art. 1er, 22 : « canton de Sarcelles comprenant la commune de Sarcelles » ; pas d''unité en base : règle du 13 octobre, Sarcelles-Est de 1976 (478 ha contre 365 à Sarcelles-Saint-Brice)'),
  ('X', '1196#7801', '95018', 'Argenteuil (Argenteuil-Nord)', '7801', '1964-03-08', '1968-01-01', 'décret du 28 janvier 1964 (JO du 30 janvier 1964, jorf_txt/JORF_19640130_25_col.txt), art. 14 : « la partie de la ville d''Argenteuil sise au Nord » des rues Jean-Borderel, Paul-Vaillant-Couturier, de la Chaussée, Henri-Barbusse, du Colonel-Prud''hon, Louis-Lhérault, des Cévennes et Vignol ; 7801 est le canton remplacé (§ 127)'),
  ('X', '1196#C78-Argenteuil-Sud', '95018', 'Argenteuil (Argenteuil-Sud)', 'C78-Argenteuil-Sud', '1964-03-08', '1968-01-01', 'idem, la partie au Sud, avec Bezons'),
  ('X', '39569#7838', '78646', 'Versailles (Versailles-Nord)', '7838', '1964-03-08', '1968-01-01', 'décret du 28 janvier 1964 (JO du 30 janvier 1964, jorf_txt/JORF_19640130_25_col.txt), art. 16 : « tracé jaune sur ledit plan » ; aucun texte de limite'),
  ('X', '39569#C78-Versailles-Nord-Ouest', '78646', 'Versailles (Versailles-Nord-Ouest)', 'C78-Versailles-Nord-Ouest', '1964-03-08', '1968-01-01', 'idem, art. 16 : Versailles partagée entre quatre cantons par des tracés de couleur sur le plan annexé (tracé vert)'),
  ('X', '39569#7839', '78646', 'Versailles (Versailles-Ouest)', '7839', '1964-03-08', '1968-01-01', 'idem, art. 16 : Versailles partagée entre quatre cantons par des tracés de couleur sur le plan annexé (tracé rouge)'),
  ('X', '39569#7840', '78646', 'Versailles (Versailles-Sud)', '7840', '1964-03-08', '1968-01-01', 'idem, art. 16 : Versailles partagée entre quatre cantons par des tracés de couleur sur le plan annexé (tracé bleu)'),
  ('X', '39569#7826', '78646', 'Versailles (Versailles-Nord)', '7826', '1968-01-01', '1994-03-20', 'décret 67-589 (Yvelines, JO du 22 juillet 1967, jorf_txt/JORF_19670722_169_col.txt l. 1749-1795), art. 1er, 1 : Versailles-Nord, de la place Louis-XIV par l''avenue de Paris, les rues Montbauron, de Provence, du Parc-de-Clagny, l''avenue Jean-Jaurès ; inchangé par 91-222'),
  ('X', '39569#7827', '78646', 'Versailles (Versailles-Nord-Ouest)', '7827', '1968-01-01', '1994-03-20', 'décret 67-589 (Yvelines, JO du 22 juillet 1967, jorf_txt/JORF_19670722_169_col.txt l. 1749-1795), art. 1er, 3 ; 91-222 (JO du 28 février 1991) lui réunit la part de l''Ouest au renouvellement de 1992'),
  ('X', '39569#7829', '78646', 'Versailles (Versailles-Sud)', '7829', '1968-01-01', '1994-03-20', 'décret 67-589 (Yvelines, JO du 22 juillet 1967, jorf_txt/JORF_19670722_169_col.txt l. 1749-1795), art. 1er, 2 : avenue de Paris, avenue Thiers, rue Royale, rue des Bourdonnais, rue Édouard-Charton, voie ferrée de Chartres'),
  ('X', '39569#Y78-Versailles-Ouest', '78646', 'Versailles (Versailles-Ouest)', 'Y78-Versailles-Ouest', '1968-01-01', '1992-03-22', 'décret 67-589 (Yvelines, JO du 22 juillet 1967, jorf_txt/JORF_19670722_169_col.txt l. 1749-1795), art. 1er, 4 ; supprimé par 91-222 au renouvellement de 1992'),
  ('X', '40608#6933', '69266', 'Villeurbanne (Villeurbanne-Nord)', '6933', '1964-03-08', '1968-01-01', 'décret du 10 janvier 1964 (JO du 15 janvier 1964, jorf_txt/JORF_19640115_12_col.txt l. 4041-4053) : « Villeurbanne-Nord et Villeurbanne-Sud », limites « conformément au plan annexé » ; mêmes fractions qu''au jalon de 1968'),
  ('X', '40608#6934', '69266', 'Villeurbanne (Villeurbanne-Sud)', '6934', '1964-03-08', '1968-01-01', 'idem'),
-- Y. Le Mans 1967-1982, Joué-lès-Tours 1982-1985
  ('Y', '20932#7219', '72181', 'Le Mans (Le Mans-Centre)', '7219', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 2. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '20932#7220', '72181', 'Le Mans (Le Mans-Est)', '7220', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 3. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '20932#7221', '72181', 'Le Mans (Le Mans-Nord)', '7221', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 1. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '20932#7234', '72181', 'Le Mans (Le Mans-Nord-Ouest)', '7234', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 6. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '20932#7235', '72181', 'Le Mans (Le Mans-Sud)', '7235', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 4. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '20932#7236', '72181', 'Le Mans (Le Mans-Sud-Ouest)', '7236', '1967-08-08', '1982-03-14', 'décret du 8 août 1967 (Sarthe, JO du 9 août 1967, jorf_txt/JORF_19670809_184_col.txt l. 600-700), art. 1er, 5. a) ; code selon l''ordre alphabétique de 1967 (Centre, Est, Nord gardent 7219-7221 ; Nord-Ouest, Sud, Sud-Ouest prennent 7234-7236)'),
  ('Y', '10517', '72095', 'Coulaines', '7221', '1967-08-08', '1982-03-14', 'idem, 1. b)'),
  ('Y', '24855', '72217', 'Neuville-sur-Sarthe', '7221', '1967-08-08', '1982-03-14', 'idem, 1. b)'),
  ('Y', '34025', '72310', 'Saint-Pavace', '7221', '1967-08-08', '1982-03-14', 'idem, 1. b)'),
  ('Y', '7713', '72053', 'Challes', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '8061', '72058', 'Changé', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '26201', '72231', 'Parigné-l''Évêque', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '35359', '72328', 'Sargé-lès-le-Mans', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '35675', '72329', 'Savigné-l''Évêque', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '41431', '72386', 'Yvré-l''Évêque', '7220', '1967-08-08', '1982-03-14', 'idem, 3. b)'),
  ('Y', '1290', '72008', 'Arnage', '7235', '1967-08-08', '1982-03-14', 'idem, 4. b)'),
  ('Y', '29983', '72260', 'Ruaudin', '7235', '1967-08-08', '1982-03-14', 'idem, 4. b)'),
  ('Y', '506', '72003', 'Allonnes', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '8894', '72073', 'Chaufour-Notre-Dame', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '13597', '72130', 'Fay', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '28147', '72247', 'Pruillé-le-Chétif', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '29798', '72257', 'Rouillon', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '16005', '72280', 'Saint-Georges-du-Bois', '7236', '1967-08-08', '1982-03-14', 'idem, 5. b)'),
  ('Y', '212', '72001', 'Aigné', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '3082', '72024', 'La Bazoge', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '30508', '72065', 'La Chapelle-Saint-Aubin', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '22493', '72198', 'La Milesse', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '34528', '72320', 'Saint-Saturnin', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '37990', '72360', 'Trangé', '7234', '1967-08-08', '1982-03-14', 'idem, 6. b)'),
  ('Y', '17916#3735', '37122', 'Joué-lès-Tours (Joué-Ville)', '3735', '1982-03-14', '1985-03-10', 'décret 82-66 (Indre-et-Loire, JO du 22 janvier 1982, jorf_txt/JORF_19820122_18_col.txt l. 821-837), art. 3 : Joué-Ville, bornée par le C.D. 751, le boulevard Jean-Jaurès, la rue des Martyrs, la voie ferrée et les limites de Chambray, Monts et Ballan-Miré ; pas d''unité : règle du 13 octobre, Joué-Sud de 1985 (3735)'),
  ('Y', '17916#3731', '37122', 'Joué-lès-Tours (part de Ballan-Miré)', '3731', '1982-03-14', '1985-03-10', 'décret 82-66 (Indre-et-Loire, JO du 22 janvier 1982, jorf_txt/JORF_19820122_18_col.txt l. 821-837), art. 3 : la part de Joué au canton de Ballan-Miré, côté Tours et La Riche');

-- Les deux jalons de 1954 faux : la barre de colonne lue « 1 » après le numéro
-- de canton décale la lecture d'un cran (« 1 04 1 Sérilhac » → arr. 4,
-- canton 1). 36 lignes du fichier ont cette forme ; ces deux-là seules sont
-- entrées dans `membership` (les autres ont été écartées ou corrigées par
-- `96`). Corrigées EN PLACE, comme `96` : la ligne garde son identifiant et
-- sa trace `c54_trace` ; l'unité d'avant est gardée dans `p216_corrige`.
DROP TABLE IF EXISTS t216_faux;
CREATE TEMP TABLE t216_faux (atom_id text, du date, au date, faux text, juste text);
INSERT INTO t216_faux VALUES
  ('36078', '1954-01-01', '1955-01-01', '1901', '1904'),
  ('4986',  '1954-01-01', '1955-01-01', '2701', '2707'),
-- famille K : quatre jalons de 1954, dix de 1968 (avec leur report de `81` jusqu'au 1973-09-23)
  ('21168', '1954-01-01', '1955-01-01', '2136', '2130'),
  ('7388', '1954-01-01', '1955-01-01', '4312', '4319'),
  ('17172', '1954-01-01', '1955-01-01', '6522', '6523'),
  ('4715', '1954-01-01', '1955-01-01', '6023', '6028'),
  ('4696', '1968-01-01', '1969-01-01', '4308', '4303'),
  ('4696', '1969-01-01', '1973-09-23', '4308', '4303'),
  ('17493', '1968-01-01', '1969-01-01', '5525', '5523'),
  ('17493', '1969-01-01', '1973-09-23', '5525', '5523'),
  ('38966', '1968-01-01', '1969-01-01', '5525', '5523'),
  ('38966', '1969-01-01', '1973-09-23', '5525', '5523'),
  ('28684', '1968-01-01', '1969-01-01', '3347', '3337'),
  ('28684', '1969-01-01', '1973-09-23', '3347', '3337'),
  ('30879', '1968-01-01', '1969-01-01', '3005', '3003'),
  ('30879', '1969-01-01', '1973-09-23', '3005', '3003'),
  ('21602', '1968-01-01', '1969-01-01', '5506', '5508'),
  ('21602', '1969-01-01', '1973-09-23', '5506', '5508'),
  ('29495', '1968-01-01', '1969-01-01', '3515', '3513'),
  ('29495', '1969-01-01', '1973-09-23', '3515', '3513'),
  ('39392', '1968-01-01', '1969-01-01', '5706', '5708'),
  ('39392', '1969-01-01', '1973-09-23', '5706', '5708'),
  ('17668', '1968-01-01', '1969-01-01', '6731', '6722'),
  ('17668', '1969-01-01', '1973-09-23', '6731', '6722'),
  ('24630', '1968-01-01', '1969-01-01', '5915', '5913'),
  ('24630', '1969-01-01', '1982-03-14', '5915', '5913'),
  ('11644', '1968-01-01', '1969-01-01', '0906', '0908'),
  ('11644', '1969-01-01', '1985-03-10', '0906', '0908'),
  ('15140', '1968-01-01', '1969-01-01', '2056', '2058'),
  ('15140', '1969-01-01', '1973-09-23', '2056', '2058'),
  ('17904', '1968-01-01', '1969-01-01', '4025', '4023'),
  ('17904', '1969-01-01', '1973-09-23', '4025', '4023'),
  ('22914', '1968-01-01', '1969-01-01', '3921', '3927'),
  ('22914', '1969-01-01', '1973-09-23', '3921', '3927'),
  ('28521', '1968-01-01', '1969-01-01', '7006', '7008'),
  ('28521', '1969-01-01', '1973-09-23', '7006', '7008'),
  ('41416', '1968-01-01', '1969-01-01', '1721', '1722'),
  ('41416', '1969-01-01', '1973-09-23', '1721', '1722'),
  ('5559', '1968-01-01', '1969-01-01', '4905', '4903'),
  ('5559', '1969-01-01', '1973-09-23', '4905', '4903'),
  ('21729', '1968-01-01', '1969-01-01', '6305', '6303'),
  ('21729', '1969-01-01', '1982-03-14', '6305', '6303'),
  ('11207', '1982-03-14', '1985-03-10', '2739', '2724'),
  ('696',   '1968-01-01', '1969-01-01', '5935', '5933'),
  ('696',   '1969-01-01', '1982-03-14', '5935', '5933'),
-- famille P : les sept autres communes du Quesnoy-Ouest de l'an X, 1941-1954
  ('14641', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('15686', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('17841', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('21133', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('25827', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('28039', '1941-01-01', '1954-01-01', '5949', '5950'),
  ('36034', '1941-01-01', '1954-01-01', '5949', '5950'),
-- Marpent, Maubeuge-Sud jusqu'au décret de 1958 (la ligne est d'abord coupée, voir t216_coupe)
  ('21322', '1941-01-01', '1958-03-26', '5944', '5945'),
-- Guipavas et Le Relecq-Kerhuon : Brest-VII de 1973 (décret 73-720), pas Landerneau (famille Q)
  ('16462', '1973-09-23', '1985-03-10', '2917', '2944'),
  ('28847', '1973-09-23', '1985-03-10', '2917', '2944');
-- Les circonscriptions 1958-1986 qu'une passe avait déduites des jalons de
-- canton faux ci-dessus : remises à celle des autres communes du canton
-- corrigé (Brain-sur-l'Authion 1973-1986 : trois sur quatre). Même mécanique,
-- même table `p216_corrige`.
DROP TABLE IF EXISTS t216_faux_circo;
CREATE TEMP TABLE t216_faux_circo (atom_id text, du date, au date, faux text, juste text);
INSERT INTO t216_faux_circo VALUES
  ('15140', '1968-01-01', '1978-01-01', '20-01@1958', '20-03@1958'),  -- Vivario, Venaco
  ('28684', '1968-01-01', '1969-01-01', '33-08@1958', '33-09@1958'),  -- Rauzan, Pujols
  ('28684', '1969-01-01', '1973-09-23', '33-08@1958', '33-09@1958'),
  ('29495', '1968-01-01', '1973-09-23', '35-03@1958', '35-05@1958'),  -- Romagné, Fougères-Sud
  ('36078', '1958-01-01', '1968-01-01', '19-01@1958', '19-02@1958'),  -- Sérilhac, Beynat
  ('4696',  '1968-01-01', '1986-11-24', '43-02@1958', '43-01@1958'),  -- Boisset, Bas-en-Basset
  ('5559',  '1968-01-01', '1986-11-24', '49-03@1958', '49-02@1958'),  -- Brain-sur-l'Authion
  ('696',   '1968-01-01', '1969-01-01', '59-03@1958', '59-07@1958'),  -- Annappes, Lannoy
  ('696',   '1969-01-01', '1982-03-14', '59-03@1958', '59-07@1958');

-- Les lignes 1955-1968 que le canton d'Hautmont (26 mars 1958) coupe : la
-- ligne garde son identifiant, sa fin est ramenée au décret (`p216_coupe`
-- garde l'ancienne), la suite est posée par la famille M.
DROP TABLE IF EXISTS t216_coupe;
CREATE TEMP TABLE t216_coupe (atom_id text, du date, au date, unit_id text, coupe date);
INSERT INTO t216_coupe VALUES
  ('3158',  '1955-01-01', '1968-01-01', '5944', '1958-03-26'),
  ('12429', '1955-01-01', '1968-01-01', '5944', '1958-03-26'),
  ('16811', '1955-01-01', '1968-01-01', '5944', '1958-03-26'),
  ('19617', '1955-01-01', '1968-01-01', '5944', '1958-03-26'),
  ('24753', '1955-01-01', '1968-01-01', '5908', '1958-03-26'),
  ('34399', '1955-01-01', '1968-01-01', '5944', '1958-03-26'),
  ('21322', '1941-01-01', '1968-01-01', '5944', '1958-03-26'),   -- Marpent
-- Le Mans : les 23 communes rurales, coupées au décret du 8 août 1967 (famille Y)
  ('10517', '1955-01-01', '1982-03-14', '7219', '1967-08-08'),
  ('24855', '1955-01-01', '1982-03-14', '7219', '1967-08-08'),
  ('34025', '1955-01-01', '1982-03-14', '7219', '1967-08-08'),
  ('212', '1941-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('506', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('3082', '1941-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('30508', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('8894', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('13597', '1941-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('22493', '1941-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('28147', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('29798', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('16005', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('34528', '1941-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('37990', '1955-01-01', '1982-03-14', '7220', '1967-08-08'),
  ('1290', '1941-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('7713', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('8061', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('26201', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('29983', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('35359', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('35675', '1955-01-01', '1982-03-14', '7221', '1967-08-08'),
  ('41431', '1955-01-01', '1982-03-14', '7221', '1967-08-08');
CREATE TABLE IF NOT EXISTS p216_coupe (
    membership_id bigint PRIMARY KEY,
    au_avant      date NOT NULL,
    au_apres      date NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

-- Le Mans, DEUX NIVEAUX (20 décembre 2026, soir). Les circonscriptions de
-- l'ordonnance de 1958 sont faites des cantons de 1958 et ne changent pas
-- avec le décret 67-669 : de 1967 à 1986, Le Mans-1, -2, -3 (cantons de
-- 1892, lignes 72181-31 à -33) restent la 1re, la 4e et la 2e. Les fractions
-- `#7219` à `#7221` portent dès 1967 les cantons Centre, Est et Nord, d'une
-- autre forme : leurs circonscriptions sont coupées au décret et la suite va à
-- trois fractions de circonscription (créées au § 0, avant `98`, qui charge
-- leurs ancres ; lignes de niveau circo `72181-c58-*` dans
-- `cartes/coupes_ville_circo.csv`). Modèle de Marseille 1958-1986 (`189`).
DROP TABLE IF EXISTS t216_circo58;
CREATE TEMP TABLE t216_circo58 (atom_id text, unit_id text, ancien text, du date, au date, coupe date);
INSERT INTO t216_circo58 VALUES
  ('20932#c58-1', '72-01@1958', '20932#7219', '1958-01-01', '1986-11-24', '1967-08-08'),   -- Le Mans-1
  ('20932#c58-2', '72-04@1958', '20932#7220', '1958-01-01', '1986-11-24', '1967-08-08'),   -- Le Mans-2
  ('20932#c58-3', '72-02@1958', '20932#7221', '1958-01-01', '1986-11-24', '1967-08-08');   -- Le Mans-3

-- Versailles-Ouest (1968-1992) dans la 1re circonscription des Yvelines de 1986
-- (20 décembre 2026, soir). Loi 86-1197 : la 1re est faite des cantons de
-- Versailles-Nord, Versailles-Nord-Ouest, Versailles-Ouest et Viroflay
-- (Wikipédia, « Première circonscription des Yvelines », composition de 1988
-- à 2012 ; la 2e a Versailles-Sud) ; Guyancourt et Montigny, ses communes
-- rurales, y sont déjà dans la base. La fraction n'avait pas de
-- circonscription : un trou de 1 153 ha dès que la ville est coupée.
DROP TABLE IF EXISTS t216_circo_pose;
CREATE TEMP TABLE t216_circo_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t216_circo_pose VALUES
  ('39569#Y78-Versailles-Ouest', '78-01@1986', '1986-11-24', '1992-03-22'),
  -- Vierzon, la commune née le 1er janvier 1886 (famille O) : scrutin de liste
  -- de 1885-1889, la liste du Cher, celle de Vierzon-Village dont elle sort.
  -- `215` ne la pose pas : le trou est au début de la vie de l'atome.
  ('39852', 'L1801@1870', '1886-01-01', '1887-01-01'),
  -- Saint-Victor-sur-Loire dans Saint-Étienne, 1969-1973 (famille Z) : la 4e,
  -- celle du canton de Firminy (ordonnance 58-945 ; l'atome 34944 l'a jusqu'en 1969).
  ('31635#4208', '42-04@1958', '1969-01-01', '1973-09-23'),
  -- Nantes-6 (décret 73-725, même unité jusqu'en 1999) : sans circonscription
  -- de 1973 à 1985, la 1re de 1985 à 1986, dans le même régime de 1958 ;
  -- celle du bord droit (règle 4 de `215`, à valider par Adrien).
  ('12140#4425', '44-01@1958', '1973-09-23', '1985-03-10'),
  -- Angers-Trélazé : la 2e de 1973 à 1985 et en 1986 (49-02@1986), rien de
  -- 1985 à 1986 ; celle des deux bords (règle 4 a de `215`).
  ('804#4936', '49-02@1958', '1985-03-10', '1986-11-24');

CREATE TABLE IF NOT EXISTS p216_corrige (
    membership_id bigint PRIMARY KEY,
    unit_avant    text NOT NULL,
    unit_apres    text NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p216_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p216_trace WHERE quoi = 'membership';
-- Les fractions créées (§ 0) restent au rejeu : les ancres de `98`, joué
-- avant, les référencent (clé étrangère en cascade). `defaire` seul les ôte.
\if :{?defaire}
DELETE FROM atom a USING p216_trace t
 WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p216_trace;
\endif
UPDATE membership m SET unit_id = c.unit_avant
  FROM p216_corrige c WHERE c.membership_id = m.membership_id;
DELETE FROM p216_corrige;
UPDATE membership m SET valid_to = c.au_avant
  FROM p216_coupe c WHERE c.membership_id = m.membership_id;
DELETE FROM p216_coupe;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 0. Les fractions nouvelles (familles X et Y) : même modèle que les
--      autres fractions, géométrie de la commune partagée (`fraction_cog`).
--      `-v atomes=1` ne joue que ce paragraphe : la chaîne l'appelle AVANT
--      `98`, dont les ancres (Sarcelles 1964) référencent ces fractions.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH f AS (
    SELECT DISTINCT x.atom_id, split_part(x.atom_id, '#', 1) AS mere
      FROM (SELECT atom_id FROM t216_cas UNION SELECT atom_id FROM t216_circo58) x
     WHERE x.atom_id LIKE '%#%' AND NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = x.atom_id)),
ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla FROM f JOIN atom a ON a.atom_id = f.mere
    RETURNING atom_id)
INSERT INTO p216_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.cle, g.geom, 'fraction_cog', true
  FROM p216_trace t JOIN atom_geom g ON g.atom_id = split_part(t.cle, '#', 1)
 WHERE t.quoi = 'atom' AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = t.cle);
\echo '=== Fractions créées'
SELECT cle FROM p216_trace WHERE quoi = 'atom' ORDER BY 1;
\else
\echo '=== À blanc : fractions à créer'
SELECT DISTINCT x.atom_id FROM (SELECT atom_id FROM t216_cas UNION SELECT atom_id FROM t216_circo58) x
 WHERE x.atom_id LIKE '%#%' AND NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = x.atom_id);
\endif

\if :{?atomes}
\echo '=== Fractions seules (avant 98) : le reste de 216 joue plus loin dans la chaîne.'
\else

-- § 1. Gardes : l'atome et l'unité existent, les segments d'un atome ne se
--      chevauchent pas.
DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT c.* FROM t216_cas c
              WHERE (NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
                     AND NOT (c.atom_id LIKE '%#%' AND EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = split_part(c.atom_id, '#', 1))))
                 OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id AND u.niveau = 'canton') LOOP
        RAISE EXCEPTION 'REFUS : % (%) : atome ou unité % introuvable', r.commune, r.atom_id, r.unit_id;
    END LOOP;
    FOR r IN SELECT a.atom_id, a.commune FROM t216_cas a JOIN t216_cas b
               ON a.atom_id = b.atom_id AND a.ctid < b.ctid
              AND daterange(a.du, a.au) && daterange(b.du, b.au) LOOP
        RAISE EXCEPTION 'REFUS : % (%) : deux segments se chevauchent', r.commune, r.atom_id;
    END LOOP;
END $$;

-- § 2. Ce qui est à poser : la part de chaque segment que rien n'occupe ----------
DROP TABLE IF EXISTS t216_pose;
CREATE TEMP TABLE t216_pose AS
SELECT c.famille, c.atom_id, c.commune, c.unit_id, lower(g) AS du, upper(g) AS au, c.source
  FROM t216_cas c,
       unnest(datemultirange(daterange(c.du, c.au))
              - coalesce((SELECT range_agg(CASE WHEN k.coupe IS NULL THEN m.periode
                                                ELSE daterange(m.valid_from, k.coupe) END)
                            FROM membership m
                            LEFT JOIN t216_coupe k ON k.atom_id = m.atom_id AND k.du = m.valid_from
                                 AND k.au = m.valid_to AND k.unit_id = m.unit_id AND m.niveau = 'canton'
                           WHERE split_part(m.atom_id, '#', 1) = c.atom_id AND m.niveau = 'canton'
                             AND NOT EXISTS (SELECT 1 FROM p216_trace t WHERE t.cle = m.membership_id::text)),
                         '{}'::datemultirange)) g;

\echo '=== Segments déjà occupés en tout ou partie (rien n''y est forcé)'
SELECT c.famille, c.commune, c.atom_id, c.unit_id, c.du, c.au,
       coalesce(sum(p.au - p.du), 0) AS jours_poses, c.au - c.du AS jours_voulus
  FROM t216_cas c LEFT JOIN t216_pose p ON p.atom_id = c.atom_id AND p.unit_id = c.unit_id AND p.du >= c.du AND p.au <= c.au
 GROUP BY 1, 2, 3, 4, 5, 6
HAVING coalesce(sum(p.au - p.du), 0) <> c.au - c.du
 ORDER BY 2, 5;

\echo '=== À poser, par famille'
SELECT famille, count(*) AS rattachements, count(DISTINCT atom_id) AS atomes,
       round(sum(au - du) / 365.25, 1) AS annees_atome
  FROM t216_pose GROUP BY ROLLUP (1) ORDER BY 1;

\echo '=== Jalons à corriger (attendu : 55 lignes ; celle de Marpent n'existe qu'après la coupe)'
SELECT f.*, m.membership_id FROM t216_faux f
  LEFT JOIN membership m ON m.atom_id = f.atom_id AND m.niveau = 'canton'
       AND m.valid_from = f.du AND m.valid_to = f.au AND m.unit_id = f.faux;

\echo '=== Circonscriptions à corriger (attendu : 9 lignes, toutes avec membership_id)'
SELECT f.*, m.membership_id FROM t216_faux_circo f
  LEFT JOIN membership m ON m.atom_id = f.atom_id AND m.niveau = 'circo'
       AND m.valid_from = f.du AND m.valid_to = f.au AND m.unit_id = f.faux;

\echo '=== Lignes à couper (attendu : 30, toutes avec membership_id)'
SELECT k.*, m.membership_id FROM t216_coupe k
  LEFT JOIN membership m ON m.atom_id = k.atom_id AND m.niveau = 'canton'
       AND m.valid_from = k.du AND m.valid_to = k.au AND m.unit_id = k.unit_id;

\echo '=== Le Mans, circonscriptions de 1958 à couper (attendu : 3, toutes avec membership_id)'
SELECT k.*, m.membership_id FROM t216_circo58 k
  LEFT JOIN membership m ON m.atom_id = k.ancien AND m.niveau = 'circo'
       AND m.valid_from = k.du AND m.valid_to = k.au AND m.unit_id = k.unit_id;

\echo '=== Circonscriptions à poser (attendu : 5, sans chevauchement)'
SELECT k.*, (SELECT count(*) FROM membership m WHERE m.atom_id = k.atom_id AND m.niveau = 'circo'
              AND m.periode && daterange(k.du, k.au)
              AND NOT EXISTS (SELECT 1 FROM p216_trace t WHERE t.cle = m.membership_id::text)) AS deja
  FROM t216_circo_pose k;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT k.atom_id, k.unit_id, 'circo', k.du, k.au FROM t216_circo_pose k
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = k.atom_id AND m.niveau = 'circo'
                        AND m.periode && daterange(k.du, k.au))
    RETURNING membership_id)
INSERT INTO p216_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH c AS (
    UPDATE membership m SET valid_to = k.coupe
      FROM t216_circo58 k
     WHERE m.atom_id = k.ancien AND m.niveau = 'circo'
       AND m.valid_from = k.du AND m.valid_to = k.au AND m.unit_id = k.unit_id
    RETURNING m.membership_id, k.au, k.coupe)
INSERT INTO p216_coupe (membership_id, au_avant, au_apres) SELECT * FROM c;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT k.atom_id, k.unit_id, 'circo', k.coupe, k.au FROM t216_circo58 k
     WHERE EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = k.atom_id)
    RETURNING membership_id)
INSERT INTO p216_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH c AS (
    UPDATE membership m SET valid_to = k.coupe
      FROM t216_coupe k
     WHERE m.atom_id = k.atom_id AND m.niveau = 'canton'
       AND m.valid_from = k.du AND m.valid_to = k.au AND m.unit_id = k.unit_id
    RETURNING m.membership_id, k.au, k.coupe)
INSERT INTO p216_coupe (membership_id, au_avant, au_apres) SELECT * FROM c;
WITH c AS (
    UPDATE membership m SET unit_id = f.juste
      FROM t216_faux f
     WHERE m.atom_id = f.atom_id AND m.niveau = 'canton'
       AND m.valid_from = f.du AND m.valid_to = f.au AND m.unit_id = f.faux
    RETURNING m.membership_id, f.faux, f.juste)
INSERT INTO p216_corrige (membership_id, unit_avant, unit_apres) SELECT * FROM c;
WITH c AS (
    UPDATE membership m SET unit_id = f.juste
      FROM t216_faux_circo f
     WHERE m.atom_id = f.atom_id AND m.niveau = 'circo'
       AND m.valid_from = f.du AND m.valid_to = f.au AND m.unit_id = f.faux
    RETURNING m.membership_id, f.faux, f.juste)
INSERT INTO p216_corrige (membership_id, unit_avant, unit_apres) SELECT * FROM c;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t216_pose
    RETURNING membership_id)
INSERT INTO p216_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p216_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : jours sans canton dans les segments voulus (attendu : 0 partout)'
SELECT c.commune, c.atom_id, c.du, c.au,
       (c.au - c.du) - coalesce((SELECT sum(upper(r) - lower(r))
                                   FROM unnest((SELECT range_agg(m.periode) FROM membership m
                                                 WHERE split_part(m.atom_id, '#', 1) = split_part(c.atom_id, '#', 1)
                                                   AND m.niveau = 'canton') * datemultirange(daterange(c.du, c.au))) r), 0) AS jours_vides
  FROM t216_cas c
 ORDER BY 5 DESC, 1 LIMIT 10;

\endif
\endif
-- fin du § 216
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 218 — la Corse de 1973 à 1976 : un département, un codage
-- ════════════════════════════════════════════════════════════════════════════
\if :_e218
-- ============================================================================
-- histgis — cantons.sql § 218 : les cantons corses de 1973 à 1976 sous le
--           code de la Corse entière ; Bonifacio et Chisa au 1er janvier 1976
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=218 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=218 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=218 -f sql/cantons.sql
--   DERNIÈRE ÉTAPE MÉTROPOLITAINE, après `217`. Il découpe des lignes que
--   d'autres étapes ont posées (`75`, `95`, `161`, `179`, `214`) : pour rejouer
--   l'une d'elles seule, défaire `218` d'abord.
--
-- Signalé par Adrien le 20 décembre 2026 : « il y a des cantons absents en
-- Corse à partir de 1973 ». Accord d'Adrien le même jour pour corriger dans la
-- base, en créant les unités 2063 à 2070.
--
-- LE DÉFAUT. La Corse n'est partagée en Corse-du-Sud et Haute-Corse qu'au
-- 1er janvier 1976 (loi n° 75-356 du 15 mai 1975). La base range déjà sous
-- `20NN` jusqu'à cette date, puis sous `2ANN` / `2BNN`, les cantons qui
-- existaient avant le décret n° 73-825 (`trous_reports.sql § 95`, règle
-- `accord_corse_1976`). Mais les douze cantons CRÉÉS par ce décret portaient
-- `2A`/`2B` dès le 23 septembre 1973 : Ajaccio-I à V, Bastia-I à V,
-- Tallano-Scopamène, Figari. La carte, qui range un canton dans le département
-- de son code (`unit.dep`), montrait donc de 1973 à 1975 une Corse à 37
-- cantons, trouée à Ajaccio, Bastia, dans l'Alta Rocca et à Figari, et une
-- Corse-du-Sud et une Haute-Corse partielles trois ans avant leur création.
--
-- LE GESTE.
--   1. Les douze cantons de 1973 prennent sur [1973-09-23, 1976-01-01) le code
--      `20NN` de même numéro — c'est le numéro qu'ils portaient avant le
--      partage, et que le recodage de 1976 a conservé (2A63 ← 2063). 2001,
--      2003, 2004, 2055 existent (Ajaccio, Bastia-Terravecchia, Bastia-
--      Terranova, Serra-di-Scopamène, fermés le 1973-09-23) ; 2063 à 2070 sont
--      créés. Les fractions d'Ajaccio et de Bastia (`339#2A01`…) gardent leur
--      identifiant : seul leur rattachement change sur la fenêtre. Les noms de
--      1973 (Ajaccio-I…) passent sur la version 1973-1976 du code 20NN.
--   2. Bonifacio (2A041, atome 4806) restait dans `2007` jusqu'au 1982-03-14 :
--      sa ligne, d'un seul tenant depuis 1955, n'était pas un trou et `95` ne
--      l'a pas recodée. → 2007 jusqu'au 1976-01-01, 2A07 ensuite.
--      Sa circonscription restait `20-03@1958` jusqu'au 1986-11-24, pour la
--      même raison : `161` ne reclasse que dans sa fenêtre et n'a pas coupé une
--      ligne qui la traverse. La loi de 1975 range Bonifacio dans la 2e de
--      Corse-du-Sud (`161`, tableau). → 20-03@1958 jusqu'au 1978-01-01,
--      2A-02@1978 ensuite.
--   3. Chisa (2B366, atome N2B366) n'avait aucun canton du 1973-09-23 au
--      1982-03-14, entre Prunelli-di-Fiumorbo (2041) et 2B41 : même numéro aux
--      deux bouts, aucun acte ne la nomme, mais `95` l'a écartée comme
--      fraction. → 2041 jusqu'au 1976-01-01, 2B41 ensuite (règle de `95`).
--   4. Les seize cantons que 1973 a renommés en gardant leur numéro (La Porta
--      devenu Fiumalto-d'Ampugnani…) portaient l'ancien nom de 1973 à 1976 —
--      la « réserve » de `95`. Ils reçoivent sur cette fenêtre le nom de leur
--      successeur de 1976. L'Île-Rousse / Île-Rousse n'est pas un renommage.
--
-- Réversible, rejouable : `p218_trace` (créé), `p218_avant` (modifié).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p218_trace (
    quoi text NOT NULL,            -- membership | unit_version | unit : créés ici
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
CREATE TABLE IF NOT EXISTS p218_avant (
    quoi       text   NOT NULL,    -- membership | unit_version : valeurs d'origine
    cle        bigint NOT NULL,
    unit_id    text,
    valid_from date,
    valid_to   date,
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p218_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p218_avant a WHERE a.quoi = 'membership' AND a.cle = m.membership_id;
DELETE FROM unit_version v USING p218_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
UPDATE unit_version v SET valid_from = a.valid_from, valid_to = a.valid_to
  FROM p218_avant a WHERE a.quoi = 'unit_version' AND a.cle = v.unit_version_id;
DELETE FROM unit u USING p218_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p218_trace;
DELETE FROM p218_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 1. Les douze cantons de 1973 -------------------------------------------------
DROP TABLE IF EXISTS t218_neuf;
CREATE TEMP TABLE t218_neuf AS
SELECT u.unit_id AS neuf, '20' || substr(u.unit_id, 3) AS ancien,
       coalesce((SELECT v.nom FROM unit_version v
                  WHERE v.unit_id = u.unit_id AND v.periode @> DATE '1974-06-01'), u.nom) AS nom
FROM   unit u
WHERE  u.niveau = 'canton' AND u.dep IN ('2A', '2B')
  AND  EXISTS (SELECT 1 FROM membership m
                WHERE m.unit_id = u.unit_id AND m.niveau = 'canton'
                  AND m.valid_from < DATE '1976-01-01');

DO $$
DECLARE n int; l text;
BEGIN
    SELECT count(*), string_agg(neuf, ' ' ORDER BY neuf) INTO n, l FROM t218_neuf;
    IF l IS DISTINCT FROM '2A01 2A55 2A63 2A64 2A65 2A66 2A70 2B03 2B04 2B67 2B68 2B69' THEN
        RAISE EXCEPTION 'REFUS : cantons 2A/2B rattachés avant 1976 : % (12 attendus)', l;
    END IF;
    SELECT count(*) INTO n FROM membership m JOIN t218_neuf k ON m.unit_id = k.neuf
     WHERE m.niveau = 'canton' AND m.valid_from < DATE '1976-01-01'
       AND m.valid_from <> DATE '1973-09-23';
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % ligne(s) de 2A/2B commencent avant 1976 ailleurs qu''au 1973-09-23', n; END IF;
    -- les codes 20NN cibles : libres sur la fenêtre, et créés seulement s'ils manquent
    SELECT count(*) INTO n FROM membership m JOIN t218_neuf k ON m.unit_id = k.ancien
     WHERE m.niveau = 'canton' AND m.periode && daterange('1973-09-23', '1976-01-01');
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % ligne(s) déjà dans un code 20NN cible sur 1973-1976', n; END IF;
    SELECT string_agg(k.ancien, ' ' ORDER BY k.ancien) INTO l FROM t218_neuf k
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = k.ancien);
    IF l IS DISTINCT FROM '2063 2064 2065 2066 2067 2068 2069 2070' THEN
        RAISE EXCEPTION 'REFUS : codes à créer : % (2063 à 2070 attendus)', l;
    END IF;
    SELECT count(*) INTO n FROM unit_version v JOIN t218_neuf k ON v.unit_id = k.ancien
     WHERE v.periode && daterange('1973-09-23', '1976-01-01');
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % version(s) de nom déjà sur 1973-1976', n; END IF;
    SELECT count(*) INTO n FROM unit_version v JOIN t218_neuf k ON v.unit_id = k.neuf
     WHERE v.valid_from < DATE '1976-01-01' AND v.valid_to <= DATE '1976-01-01';
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % version(s) de 2A/2B finissent avant 1976', n; END IF;
END $$;

-- § 2. Les lignes à couper ---------------------------------------------------------
-- gauche jusqu'au jour, droite ensuite (droite NULL : la ligne finit avant le jour)
DROP TABLE IF EXISTS t218_coupe;
CREATE TEMP TABLE t218_coupe AS
SELECT m.membership_id, m.atom_id, m.niveau, m.valid_from AS du, m.valid_to AS au,
       m.unit_id AS avant, k.ancien AS gauche,
       CASE WHEN m.valid_to > DATE '1976-01-01' THEN m.unit_id END AS droite,
       DATE '1976-01-01' AS jour, 'canton créé en 1973' AS motif
FROM   membership m JOIN t218_neuf k ON k.neuf = m.unit_id
WHERE  m.niveau = 'canton' AND m.valid_from < DATE '1976-01-01'
UNION ALL
-- Bonifacio : un code 20NN qui traverse le 1er janvier 1976
SELECT m.membership_id, m.atom_id, m.niveau, m.valid_from, m.valid_to,
       m.unit_id, m.unit_id, left(a.insee_geofla, 2) || substr(m.unit_id, 3),
       DATE '1976-01-01', 'code 20NN au-delà du partage'
FROM   membership m JOIN atom a ON a.atom_id = m.atom_id
WHERE  m.niveau = 'canton' AND m.unit_id ~ '^20[0-9]{2}$'
  AND  m.valid_from < DATE '1976-01-01' AND m.valid_to > DATE '1976-01-01'
UNION ALL
-- Bonifacio : la circonscription de 1958 au-delà de 1978 (loi de 1975 : 2e de Corse-du-Sud)
SELECT m.membership_id, m.atom_id, m.niveau, m.valid_from, m.valid_to,
       m.unit_id, m.unit_id, '2A-02@1978', DATE '1978-01-01', 'circonscription de 1958 au-delà de 1978'
FROM   membership m
WHERE  m.niveau = 'circo' AND m.unit_id LIKE '20-%' AND m.valid_to > DATE '1978-01-01';

DO $$
DECLARE n int; l text;
BEGIN
    SELECT string_agg(atom_id || ':' || avant || '>' || droite, ' ') INTO l FROM t218_coupe
     WHERE motif <> 'canton créé en 1973';
    IF l IS DISTINCT FROM '4806:2007>2A07 4806:20-03@1958>2A-02@1978' THEN
        RAISE EXCEPTION 'REFUS : lignes Bonifacio attendues, trouvé : %', l;
    END IF;
    SELECT count(*) INTO n FROM t218_coupe c
     WHERE c.droite IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.droite AND u.niveau = c.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % unité(s) de droite inconnues', n; END IF;
    SELECT count(*) INTO n FROM t218_coupe c JOIN membership m
        ON m.atom_id = c.atom_id AND m.niveau = c.niveau AND m.membership_id <> c.membership_id
       AND m.unit_id = '2A-02@1978' AND c.droite = '2A-02@1978';
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : Bonifacio a déjà une ligne dans 2A-02@1978'; END IF;
END $$;

-- § 3. Chisa ------------------------------------------------------------------------
DROP TABLE IF EXISTS t218_pose;
CREATE TEMP TABLE t218_pose (atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t218_pose
SELECT 'N2B366', u, 'canton', du, au, 'Chisa : Prunelli-di-Fiumorbo aux deux bouts (règle de 95)'
FROM (VALUES ('2041', DATE '1973-09-23', DATE '1976-01-01'),
             ('2B41', DATE '1976-01-01', DATE '1982-03-14')) v(u, du, au)
WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = 'N2B366' AND m.niveau = 'canton'
                 AND m.unit_id = '2041' AND m.valid_to = DATE '1973-09-23')
  AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = 'N2B366' AND m.niveau = 'canton'
                 AND m.unit_id = '2B41' AND m.valid_from = DATE '1982-03-14')
  AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = 'N2B366' AND m.niveau = 'canton'
                     AND m.periode && daterange('1973-09-23', '1982-03-14'));

-- § 4. Les noms de 1973-1976 ------------------------------------------------------
DROP TABLE IF EXISTS t218_nom;
CREATE TEMP TABLE t218_nom AS
SELECT k.ancien AS unit_id, k.nom, DATE '1973-09-23' AS du, DATE '1976-01-01' AS au,
       'canton créé en 1973 (' || k.neuf || ')' AS motif
FROM   t218_neuf k
UNION ALL
SELECT u.unit_id, coalesce(xv.nom, x.nom), DATE '1973-09-23', DATE '1976-01-01',
       'renommé en 1973 (' || x.unit_id || ')'
FROM   unit u
JOIN   unit x ON x.niveau = 'canton' AND x.unit_id ~ '^2[AB][0-9]{2}$'
             AND substr(x.unit_id, 3) = substr(u.unit_id, 3)
LEFT   JOIN unit_version v  ON v.unit_id = u.unit_id  AND v.periode  @> DATE '1974-06-01'
LEFT   JOIN unit_version xv ON xv.unit_id = x.unit_id AND xv.periode @> DATE '1976-06-01'
WHERE  u.niveau = 'canton' AND u.unit_id ~ '^20[0-9]{2}$'
  AND  u.unit_id <> '2020'                    -- L'Île-Rousse / Île-Rousse : l'article seul
  AND  u.unit_id NOT IN (SELECT ancien FROM t218_neuf)
  AND  EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id AND m.niveau = 'canton'
                  AND m.periode && daterange('1973-09-23', '1976-01-01'))
  AND  coalesce(v.nom, u.nom) <> coalesce(xv.nom, x.nom);

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t218_nom WHERE motif LIKE 'renommé%';
    IF n <> 16 THEN RAISE EXCEPTION 'REFUS : % renommage(s) de 1973, 16 attendus', n; END IF;
    SELECT count(*) INTO n FROM t218_nom t JOIN unit_version v
        ON v.unit_id = t.unit_id AND v.periode && daterange(t.du, t.au);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % nom(s) déjà posés sur 1973-1976', n; END IF;
END $$;

\echo '=== Unités à créer'
SELECT ancien AS unit_id, nom, neuf AS successeur FROM t218_neuf
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = ancien) ORDER BY 1;
\echo '=== Lignes coupées'
SELECT motif, niveau, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       string_agg(DISTINCT avant || '>' || gauche || coalesce('|' || droite, ''), ' ') AS codes
  FROM t218_coupe GROUP BY 1, 2 ORDER BY 1, 2;
\echo '=== Posé dans le vide'
SELECT * FROM t218_pose;
\echo '=== Noms 1973-1976'
SELECT unit_id, nom, motif FROM t218_nom ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, nom)
    SELECT ancien, 'canton', '20', NULL, nom FROM t218_neuf
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = ancien)
    RETURNING unit_id)
INSERT INTO p218_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO p218_avant (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'unit_version', v.unit_version_id, v.unit_id, v.valid_from, v.valid_to
  FROM unit_version v JOIN t218_neuf k ON v.unit_id = k.neuf
 WHERE v.valid_from < DATE '1976-01-01';
UPDATE unit_version v SET valid_from = DATE '1976-01-01'
  FROM p218_avant a WHERE a.quoi = 'unit_version' AND a.cle = v.unit_version_id;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t218_nom
    RETURNING unit_version_id)
INSERT INTO p218_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

INSERT INTO p218_avant (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'membership', membership_id, avant, du, au FROM t218_coupe;
UPDATE membership m SET unit_id = c.gauche, valid_to = least(c.au, c.jour)
  FROM t218_coupe c WHERE m.membership_id = c.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, droite, niveau, jour, au FROM t218_coupe WHERE droite IS NOT NULL
    UNION ALL
    SELECT atom_id, unit_id, niveau, du, au FROM t218_pose
    RETURNING membership_id)
INSERT INTO p218_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p218_trace GROUP BY 1 UNION ALL
SELECT 'avant:' || quoi, count(*) FROM p218_avant GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : cantons corses par code, au 1er juin (attendu : 62 en 20 jusqu''en 1973 ;'
\echo '    49 en 20 de 1974 à 1975 ; 20 en 2A, 29 en 2B de 1976 à 1981 ; 22 et 30 ensuite)'
SELECT y, count(DISTINCT m.unit_id) FILTER (WHERE m.unit_id LIKE '20%') AS "20",
          count(DISTINCT m.unit_id) FILTER (WHERE m.unit_id LIKE '2A%') AS "2A",
          count(DISTINCT m.unit_id) FILTER (WHERE m.unit_id LIKE '2B%') AS "2B"
  FROM generate_series(1972, 1983) y
  JOIN membership m ON m.niveau = 'canton' AND m.unit_id ~ '^2[0AB][0-9]{2}$'
                   AND m.periode @> make_date(y, 6, 1)
 GROUP BY y ORDER BY y;
\echo '=== Recette : atomes corses avec une circonscription et sans canton, 1973-1982 (attendu : 339 et 2849, portés par leurs fractions)'
SELECT DISTINCT c.atom_id
  FROM generate_series(1973, 1982) y
  JOIN membership c ON c.niveau = 'circo' AND c.periode @> make_date(y, 6, 1)
  JOIN unit u ON u.unit_id = c.unit_id AND u.dep IN ('20', '2A', '2B')
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                     AND m.periode @> make_date(y, 6, 1))
 ORDER BY 1;
\echo '=== Recette : codes hors de leur temps (attendu : aucune ligne)'
SELECT m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE (u.dep IN ('2A', '2B') AND m.valid_from < DATE '1976-01-01')
    OR (u.dep = '20' AND m.niveau = 'canton' AND m.valid_to > DATE '1976-01-01')
    OR (u.dep = '20' AND m.niveau = 'circo'  AND m.valid_to > DATE '1978-01-01');

\endif
-- fin du § 218
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 226 — erreurs de canton d'avant 1955 et trois restes de circonscription
-- ════════════════════════════════════════════════════════════════════════════
\if :_e226
-- ============================================================================
-- histgis — cantons.sql § 226 (22 décembre 2026)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=226 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=226 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=226 -f sql/cantons.sql
--   Après `216` et `218` : il repeint des lignes que d'autres étapes ont
--   posées. Pour rejouer l'une d'elles seule, défaire `226` d'abord.
--
-- Chaque ligne de `t226` dit : sur [du, au), cet atome est dans cette unité.
-- Ce que la base portait sur la fenêtre est coupé ou remplacé ; la ligne garde
-- son identifiant (d'autres traces le citent) et `p226_avant` garde ses
-- valeurs d'origine. Rien n'est inscrit là où l'unité est déjà la bonne.
--
--   A. Le Quesnoy-Ouest, 1815-1941. Arrêté du 15 vendémiaire an X (Rondonneau
--      t. 8, p. 402 ; a_inscrire_en_base.md n° 276) : treize communes rurales à
--      l'Ouest. `216` (famille P) l'a fait à partir de 1941. Les deux cantons
--      sont toujours dans la même circonscription.
--   B. Jeumont et Marpent, 1910-1941. Loi du 7 juillet 1910 (JO du 8,
--      p. 5870) : nommées dans Maubeuge-Sud. Date de la base pour cette loi :
--      le 1er janvier 1910, comme les douze autres communes du Sud.
--   C. Blonville-sur-Mer et Tourgéville, 1941-1949 : Pont-l'Évêque, et non
--      Dozulé. Le renvoi du recensement de 1954 (p. 185) est sur DEUX COLONNES :
--      « les communes de Blonville-sur-Mer et de Tourgéville, qui étaient
--      rattachées au canton de | Pont-l'Évêque, et la commune de Villers-sur-Mer,
--      qui était | rattachée au canton de Dozulé, sont désormais rattachées au
--      canton de Trouville-sur-Mer ». `216` (famille G) avait lu Dozulé pour les
--      trois. Il n'y a donc pas d'erreur avant 1941.
--   D. Cinq dates de bascule. L'année et la page viennent des tables
--      analytiques du JO ; la page avait été prise à la ligne d'à côté (mise en
--      colonnes) ou mal lue. Relu sur l'image de la table ou dans son texte :
--        Samoussy          p. 12039 (et non 4154)   décret du 6 décembre 1948
--        Luxé              p. 1459  (et non 100)    décret du 7 février 1949
--        Équilly           p. 4951  (et non 10066)  décret du 14 mai 1949
--        Cheylard-l'Évêque p. 4894  (et non 12)     décret du 12 mai 1952
--        Senneville        p. 7716                  décret du 24 août 1953
--      Date d'effet : lendemain de la parution, estimée par la page
--      (`cantons/transferts_tables.py`, comme `110`) ; pour Samoussy, la table de
--      1949 donne le JO du 10 décembre 1948 pour cette même page 12039.
--      INCHANGÉS, la base a raison : Saint-Aubin-Épinay (p. 3602, 12 avril
--      1951 ; le renvoi dit « 10 avril », l'OCR avait lu 20) et Missy-aux-Bois
--      (p. 10456, lue à l'image, donc octobre 1950 ; le « 4 août » du
--      recensement ne va pas avec cette page).
--   E. Yves, 1973-1985 : Rochefort-Sud. Loi du 29 juin 1852, aucun acte avant le
--      décret 85-128 ; Fouras, Vergeroux et Saint-Laurent y sont déjà. `95`
--      l'avait mise au Nord d'après un jalon de 1968 mal lu, corrigé depuis.
--   F. Camon, 1941-1954 : 8008, comme Cagny, Longueau et Rivery, avec qui
--      l'arrêté de l'an X la range (Amiens, 2e arrondissement, Sud-Est). Le
--      même canton est 8008 jusqu'en 1954 et 8009 ensuite : `216` (famille T)
--      avait pris le code de 1954 et isolé la commune de ses voisines. Il n'y a
--      donc pas d'erreur avant 1941.
--   G. Congerville et Maincourt-sur-Yvette, 1968 à leur fusion : elles
--      gardaient le code d'avant 1968, donné depuis à un autre canton (7825,
--      Méréville puis Triel ; 7806, Chevreuse puis Conflans). Le canton et la
--      circonscription de la commune qui les absorbe en 1974
--      (Congerville-Thionville 91613, Dampierre 78193).
--   H. Laval et Mayenne, 1815-1870 : les quatre fractions n'avaient pas de
--      circonscription. Celle de leur canton entier dans `c15_composition`,
--      que portent toutes ses communes rurales.
--   I. Saint-Fons, 1881-1885 : la circonscription de Vénissieux, dont elle
--      n'est détachée qu'en 1888.
--
-- PAS CORRIGÉ : Chis (65146). L'an X la met à Aubarède, devenu Pouyastruc : la
-- base a raison jusqu'à une date inconnue avant le recensement de 1954, qui la
-- met à Tarbes-Nord. Aucun acte trouvé.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p226_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p226_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t226;
CREATE TEMP TABLE t226 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t226
SELECT 'A', a.atom_id, v.nom, 'canton', '5950', DATE '1815-01-01', DATE '1941-01-01'
FROM (VALUES ('59116','Bry'),('59217','Eth'),('59251','Frasnoy'),('59265','Gommegnies'),
             ('59323','Jenlain'),('59381','Maresches'),('59451','Orsinval'),
             ('59473','Preux-au-Sart'),('59565','Sepmeries'),('59619','Villereau'),
             ('59626','Villers-Pol'),('59639','Wargnies-le-Grand'),
             ('59640','Wargnies-le-Petit')) v(insee, nom)
JOIN atom a ON a.insee_geofla = v.insee AND NOT a.fraction;
INSERT INTO t226
SELECT 'B', a.atom_id, v.nom, 'canton', '5945', DATE '1910-01-01', DATE '1941-01-01'
FROM (VALUES ('59324','Jeumont'),('59385','Marpent')) v(insee, nom)
JOIN atom a ON a.insee_geofla = v.insee AND NOT a.fraction;
INSERT INTO t226 VALUES
 ('C', '4556',  'Blonville-sur-Mer', 'canton', '1427', '1941-01-01', '1949-04-22'),
 ('C', '37853', 'Tourgéville',       'canton', '1427', '1941-01-01', '1949-04-22'),
 -- D : la fenêtre va de l'ancienne bascule à la nouvelle
 ('D', '35234', 'Samoussy',              'canton', '0230', '1948-04-30', '1948-12-11'),
 ('D', '20435', 'Luxé',                  'canton', '1601', '1949-01-17', '1949-02-10'),
 ('D', '12811', 'Équilly',               'canton', '5017', '1949-05-21', '1949-10-08'),
 ('D', '9327',  'Cheylard-l''Évêque',    'canton', '4806', '1952-01-02', '1952-05-15'),
 ('D', '35999', 'Senneville-sur-Fécamp', 'canton', '7621', '1953-08-28', '1955-01-01'),
 ('E', '41416', 'Yves',                  'canton', '1722', '1973-09-23', '1985-03-10'),
 ('F', '6687',  'Camon',                 'canton', '8008', '1941-01-01', '1954-01-01'),
 ('G', '10150', 'Congerville',           'canton', '9117', '1968-01-01', '1973-01-01'),
 ('G', '10150', 'Congerville',           'circo',  '91-02@1967', '1968-01-01', '1973-01-01'),
 ('G', '20658', 'Maincourt-sur-Yvette',  'canton', '7805', '1968-01-01', '1974-01-01'),
 ('G', '20658', 'Maincourt-sur-Yvette',  'circo',  '78-08@1967', '1968-01-01', '1974-01-01'),
 ('I', '31785', 'Saint-Fons',            'circo',  'U6906@1881', '1881-01-01', '1885-01-01');
INSERT INTO t226
SELECT 'H', f.atom_id, f.nom, 'circo', p.u, p.du, p.au
FROM (VALUES ('18964#5317','Laval-Est','L'),('18964#5318','Laval-Ouest','L'),
             ('21721#5320','Mayenne-Est','M'),('21721#5321','Mayenne-Ouest','M')) f(atom_id, nom, v)
JOIN (VALUES ('L','53-Laval@1815',  DATE '1815-01-01', DATE '1820-01-01'),
             ('L','53-01@1820',     DATE '1820-01-01', DATE '1831-01-01'),
             ('L','53-01@1831',     DATE '1831-01-01', DATE '1848-01-01'),
             ('L','L5301@1848',     DATE '1848-01-01', DATE '1852-01-01'),
             ('L','53-01@1852',     DATE '1852-01-01', DATE '1870-01-01'),
             ('M','53-Mayenne@1815',DATE '1815-01-01', DATE '1820-01-01'),
             ('M','53-03@1820',     DATE '1820-01-01', DATE '1831-01-01'),
             ('M','53-03@1831',     DATE '1831-01-01', DATE '1848-01-01'),
             ('M','L5301@1848',     DATE '1848-01-01', DATE '1852-01-01'),
             ('M','53-02@1852',     DATE '1852-01-01', DATE '1870-01-01')) p(v, u, du, au) USING (v);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p226_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p226_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p226_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p226_trace;
DELETE FROM p226_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int; l text;
BEGIN
    SELECT count(*) INTO n FROM t226 WHERE famille = 'A';
    IF n <> 13 THEN RAISE EXCEPTION 'REFUS : % commune(s) du Quesnoy-Ouest, 13 attendues', n; END IF;
    SELECT count(*) INTO n FROM t226 WHERE famille = 'B';
    IF n <> 2 THEN RAISE EXCEPTION 'REFUS : % commune(s) de Maubeuge-Sud, 2 attendues', n; END IF;
    -- un code INSEE pris pour un autre se voit ici (Preux-au-Bois, à Landrecies)
    SELECT string_agg(DISTINCT t.commune || ' : ' || m.unit_id, ', ') INTO l FROM t226 t JOIN membership m
        ON m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.periode && daterange(t.du, t.au)
     WHERE (t.famille = 'A' AND m.unit_id NOT IN ('5949', '5950'))
        OR (t.famille = 'B' AND m.unit_id NOT IN ('5944', '5945'));
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : canton de départ inattendu : %', l; END IF;
    SELECT string_agg(commune || ' ' || unit_id, ', ') INTO l FROM t226 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce que la base porte sur chaque fenêtre, et ce qui y est posé'
SELECT t.famille, t.commune, t.niveau, t.du, t.au, t.unit_id AS juste,
       string_agg(m.unit_id || ' ' || m.periode, ' + ' ORDER BY m.valid_from) AS en_base
  FROM t226 t LEFT JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = t.niveau
       AND m.periode && daterange(t.du, t.au)
 GROUP BY 1, 2, 3, 4, 5, 6 ORDER BY 1, 2, 3, 4;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t226 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p226_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p226_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p226_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p226_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p226_trace) AS creees, (SELECT count(*) FROM p226_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t226 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 226
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 227 — les cantons de la Seine et de Paris, 1815-1870
-- ════════════════════════════════════════════════════════════════════════════
\if :_e227
-- ============================================================================
-- histgis — cantons.sql § 227 (22 décembre 2026)
--
--   psql -d histgis -v etape=227 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=227 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=227 -f sql/cantons.sql
--   Après les étapes qui posent les circonscriptions 1815-1870 de la Seine et
--   les fractions de Belleville : la vie de chaque atome est lue sur elles.
--
-- La Seine n'avait aucun canton avant 1870, sauf dans ses circonscriptions.
--
-- SOURCE. Arrêté du 24 fructidor an IX (11 septembre 1801), Bulletin des lois
-- III, B. 101, n° 851 ; Rondonneau t. 8 : vingt justices de paix, huit en
-- banlieue, une par arrondissement de Paris (douze).
--
--   BANLIEUE. Les huit cantons de 1801 ont exactement les communes des huit
--   cantons de 1870 en base, une fois ôtées les communes nées entre-temps
--   (Levallois-Perret, Les Lilas) et remises les onze que Paris a annexées. Un
--   seul acte de la Seine entre les deux dans la chronologie cantonale
--   (`cantons/annexe_vii.csv`) : le 1er mars 1829, le chef-lieu de Nanterre
--   passe à Courbevoie, sans changement de composition. Le report est donc sûr.
--   Batignolles-Monceau (née de Clichy) et Grenelle (née de Vaugirard) en 1830
--   gardent le canton de leur commune mère ; déduit, aucun acte ne le dit ici.
--
--   PARIS JUSQU'EN 1863. Douze cantons, créés ici : un par ancien
--   arrondissement, d'après `paris_quartier_1815.arrondissement`.
--   PARIS DE 1863 À 1870. Un juge de paix par arrondissement nouveau : le canton
--   que chaque quartier a en 1876 (de 1870 à 1876 la base dessine l'arrondissement
--   entier, dans le même canton).
--
-- ÉCART DÉCLARÉ : la loi du 16 juin 1859 prend effet le 1er janvier 1860, mais
-- les atomes d'avant l'annexion vivent en base jusqu'au 1er janvier 1863 (date
-- du scrutin). De 1860 à 1862 la carte montre donc encore les anciens cantons,
-- comme elle montre déjà les anciennes circonscriptions.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p227_trace (
    genre text NOT NULL, id text NOT NULL,   -- membership, unit_version, unit
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (genre, id)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership   m USING p227_trace t WHERE t.genre = 'membership'   AND t.id = m.membership_id::text;
DELETE FROM unit_version v USING p227_trace t WHERE t.genre = 'unit_version' AND t.id = v.unit_version_id::text;
DELETE FROM unit         u USING p227_trace t WHERE t.genre = 'unit'         AND t.id = u.unit_id;
DELETE FROM p227_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS u227;
CREATE TEMP TABLE u227 (unit_id text, nom text, du date, au date, nouvelle boolean);
INSERT INTO u227 VALUES
 ('7504', 'Charenton',         '1815-01-01', '1870-01-01', false),
 ('7507', 'Nanterre',          '1815-01-01', '1829-03-01', false),
 ('7507', 'Courbevoie',        '1829-03-01', '1870-01-01', false),
 ('7511', 'Neuilly-sur-Seine', '1815-01-01', '1870-01-01', false),
 ('7514', 'Pantin',            '1815-01-01', '1870-01-01', false),
 ('7536', 'Saint-Denis',       '1815-01-01', '1870-01-01', false),
 ('7539', 'Sceaux',            '1815-01-01', '1870-01-01', false),
 ('7541', 'Villejuif',         '1815-01-01', '1870-01-01', false),
 ('7542', 'Vincennes',         '1815-01-01', '1870-01-01', false);
INSERT INTO u227
SELECT 'C75-' || lpad(n::text, 2, '0') || '@1815',
       'Paris ' || n || CASE n WHEN 1 THEN 'er' ELSE 'e' END || ' arrondissement (ancien)',
       '1815-01-01', '1863-01-01', true
  FROM generate_series(1, 12) n;
INSERT INTO u227
SELECT (7514 + n)::text, 'Paris-' || lpad(n::text, 2, '0'), '1863-01-01', '1870-01-01', false
  FROM generate_series(1, 20) n;

-- la vie de chaque atome de la Seine avant 1870, lue sur ses circonscriptions
DROP TABLE IF EXISTS v227;
CREATE TEMP TABLE v227 AS
SELECT m.atom_id, min(m.valid_from) AS du, LEAST(max(m.valid_to), DATE '1870-01-01') AS au
  FROM membership m JOIN unit u USING (unit_id)
 WHERE m.niveau = 'circo' AND u.dep = '75' AND m.valid_from < '1870-01-01'
 GROUP BY 1;

DROP TABLE IF EXISTS t227;
CREATE TEMP TABLE t227 (famille text, atom_id text, unit_id text, du date, au date);
INSERT INTO t227
SELECT 'annexée', v.atom_id, x.u, v.du, v.au
  FROM (VALUES ('1960','7511'),    -- Auteuil
               ('2924','7511'),    -- Batignolles-Monceau
               ('3564','7514'),    -- Belleville, et ses deux fractions de 1857
               ('3564#5','7514'), ('3564#9','7514'),
               ('3719','7504'),    -- Bercy
               ('8509','7514'),    -- Charonne
               ('16141','7539'),   -- Grenelle
               ('8165','7536'),    -- La Chapelle
               ('40600','7514'),   -- La Villette
               ('23671','7511'),   -- Montmartre
               ('26284','7511'),   -- Passy
               ('39042','7539')) x(a, u)  -- Vaugirard
  JOIN v227 v ON v.atom_id = x.a;
INSERT INTO t227
SELECT 'Paris ancien', v.atom_id, 'C75-' || lpad(q.arrondissement::text, 2, '0') || '@1815', v.du, v.au
  FROM v227 v JOIN paris_quartier_1815 q ON v.atom_id = 'PV' || lpad(q.quartier::text, 2, '0');
INSERT INTO t227
SELECT CASE WHEN v.atom_id LIKE 'PQ%' THEN 'Paris nouveau' ELSE 'banlieue' END,
       v.atom_id, m.unit_id, v.du, v.au
  FROM v227 v JOIN membership m ON m.atom_id = v.atom_id AND m.niveau = 'canton'
       AND m.periode @> CASE WHEN v.atom_id LIKE 'PQ%' THEN DATE '1876-01-01' ELSE DATE '1870-01-01' END
 WHERE v.au = '1870-01-01';

DO $$
DECLARE n int; l text;
BEGIN
    SELECT string_agg(atom_id, ' ') INTO l FROM v227 v
     WHERE (SELECT count(*) FROM t227 t WHERE t.atom_id = v.atom_id) <> 1;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome sans canton ou à deux cantons : %', l; END IF;
    SELECT string_agg(t.atom_id || ' ' || t.unit_id, ', ') INTO l FROM t227 t
     WHERE NOT EXISTS (SELECT 1 FROM u227 u WHERE u.unit_id = t.unit_id AND u.du <= t.du AND t.du < u.au);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : canton hors de la liste : %', l; END IF;
    SELECT count(DISTINCT unit_id) INTO n FROM t227;
    IF n <> 40 THEN RAISE EXCEPTION 'REFUS : % cantons, 40 attendus (8 + 12 + 20)', n; END IF;
    SELECT string_agg(DISTINCT t.atom_id, ' ') INTO l FROM t227 t JOIN membership m
        ON m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.periode && daterange(t.du, t.au);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : déjà un canton : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT famille, unit_id, min(du) AS du, max(au) AS au, count(*) AS atomes FROM t227 GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
WITH i AS (INSERT INTO unit (unit_id, niveau, dep, code, nom, provisoire)
           SELECT unit_id, 'canton', '75', unit_id, nom, true FROM u227 WHERE nouvelle RETURNING unit_id)
INSERT INTO p227_trace SELECT 'unit', unit_id FROM i;
WITH i AS (INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
           SELECT unit_id, nom, du, au FROM u227 RETURNING unit_version_id)
INSERT INTO p227_trace SELECT 'unit_version', unit_version_id::text FROM i;
WITH i AS (INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
           SELECT atom_id, unit_id, 'canton', du, au FROM t227 RETURNING membership_id)
INSERT INTO p227_trace SELECT 'membership', membership_id::text FROM i;
\echo '=== Trace'
SELECT genre, count(*) FROM p227_trace GROUP BY 1 ORDER BY 1;
\echo '=== Recette : jours avec circonscription et sans canton (attendu : aucune ligne)'
SELECT v.* FROM v227 v
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = v.atom_id AND m.niveau = 'canton') @> daterange(v.du, v.au);
\endif
\endif
-- fin du § 227
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 228 — la Moselle française, 1815-1870 : cantons et circonscriptions
-- ════════════════════════════════════════════════════════════════════════════
\if :_e228
-- ============================================================================
-- histgis — cantons.sql § 228 (22 décembre 2026)
--
--   psql -d histgis -v etape=228 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=228 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=228 -f sql/cantons.sql
--   Prérequis : `64` (c15_composition), `82` (atom_geom_anr), `15`.
--
-- `106` et `107` refusaient le 57 : « pas de trame de 1870, le code 57 porte
-- déjà le Bezirk Lothringen, l'arrondissement de Briey n'a aucun atome avant
-- 1871 ». C'EST FAUX. `unit.nom` donne le nom TARDIF d'un code réutilisé
-- (5701 = « Albestroff ») ; `unit_version` donne celui de 1870 (5701 =
-- Audun-le-Roman). Au 1er janvier 1870 les codes 57xx sont les 27 cantons de la
-- Moselle française, Briey compris, avec leurs communes. Les noms sont donc lus
-- ici dans `unit_version`, jamais dans `unit`.
--
-- COMPOSITION : celle de 1870, remontée à 1815 comme dans `107`. La chronologie
-- cantonale (`cantons/annexe_vii.csv`) n'a aucune création ni suppression entre
-- le traité du 20 novembre 1815 et 1871. Confrontée commune par commune à
-- l'arrêté du 29 vendémiaire an X (Rondonneau t. 8, p. 464-468) et à ses quatre
-- rectificatifs (9 pluviôse, 3 ventôse, 25 ventôse, 12 floréal an X), elle
-- concorde, sauf :
--   * neuf communes dont le canton de l'an X n'est pas celui de 1870, sans acte
--     connu. Elles ont ICI LEUR CANTON DE 1870, à partir d'une date inconnue :
--       Lubey (Conflans → Briey), Giraumont (Briey → Conflans), Brettnach et
--       Remelfang (Boulay → Bouzonville), Condé-Northen (Vigy → Boulay), Manom
--       et Algrange (Cattenom → Thionville), Haute-Kontz (Cattenom → Sierck),
--       Malling (Metzervisse → Sierck).
--     La circonscription n'en dépend que pour Brettnach, Remelfang et
--     Condé-Northen ; les six autres restent dans le même arrondissement ;
--   * les communes françaises des cantons de Sarrelouis et de Rellingen, cédés à
--     la Prusse en novembre 1815 (Merten, Falck, Creutzwald, Varsberg, Bisten,
--     Porcelette, Schwerdorff…) : leur canton de 1870 dès le 1er janvier 1815,
--     onze mois trop tôt.
--
-- CIRCONSCRIPTIONS : `c15_composition` (planches Gaudillère), et le scrutin de
-- liste de 1848. Mêmes identifiants, régimes et noms que `106`.
--
-- NAISSANCES, comme `106` : première période ANR ; une fraction naît avec sa
-- commune, un atome « N » avec sa mère. Un atome né en 1870 ou après, ou sans
-- naissance connue (Saint-Hubert), n'est pas posé : son territoire est dans sa
-- commune mère, que l'ANR dessine entière.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p228_trace (
    genre text NOT NULL, id text NOT NULL,   -- membership, unit_version, unit
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (genre, id)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership   m USING p228_trace t WHERE t.genre = 'membership'   AND t.id = m.membership_id::text;
DELETE FROM unit_version v USING p228_trace t WHERE t.genre = 'unit_version' AND t.id = v.unit_version_id::text;
DELETE FROM unit         u USING p228_trace t WHERE t.genre = 'unit'         AND t.id = u.unit_id;
DELETE FROM p228_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS a228;
CREATE TEMP TABLE a228 AS
SELECT m.atom_id, m.unit_id AS canton_id, v.nom AS canton_1870,
       CASE v.nom WHEN 'Sierck' THEN 'Sierck-les-Bains' WHEN 'Rohrbach' THEN 'Rohrbach-lès-Bitche'
                  ELSE v.nom END AS canton,          -- le nom de c15_composition
       (SELECT min(lower(g.periode)) FROM atom_geom_anr g
         WHERE g.atom_id = CASE WHEN a.atom_id LIKE 'N%'
                                THEN (SELECT split_part(t.meres, ';', 1) FROM creation_trace t WHERE t.atom_id = a.atom_id)
                                WHEN a.fraction THEN a.cassini ELSE a.atom_id END) AS ne_le
  FROM membership m JOIN atom a USING (atom_id)
  JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '1870-01-01'
 WHERE m.niveau = 'canton' AND m.unit_id ~ '^57' AND m.periode @> DATE '1870-01-01';

DROP TABLE IF EXISTS d228;
CREATE TEMP TABLE d228 AS
SELECT DISTINCT canton, make_date(depuis, 1, 1) AS du, make_date(jusqu, 1, 1) AS au, depuis::int AS depuis,
       '57-' || CASE WHEN circonscription ~ '^[0-9]+$' THEN lpad(circonscription, 2, '0')
                     ELSE circonscription END || '@' || depuis AS unit_id,
       CASE WHEN circonscription ~ '^[0-9]+$'
            THEN 'Moselle ' || circonscription || CASE circonscription WHEN '1' THEN 're' ELSE 'e' END || ' circonscription'
            ELSE 'Moselle — collège de ' || circonscription END AS nom,
       depuis < 1848 AS provisoire, 'uninominal'::text AS regime
  FROM c15_composition WHERE dep = '57';
INSERT INTO d228
SELECT DISTINCT canton, DATE '1848-01-01', DATE '1852-01-01', 1848, 'L5701@1848',
       'Moselle — scrutin de liste départemental', false, 'liste' FROM a228;

DROP TABLE IF EXISTS t228;
CREATE TEMP TABLE t228 AS
SELECT 'canton'::text AS niveau, atom_id, canton_id AS unit_id,
       GREATEST(ne_le, DATE '1815-01-01') AS du, DATE '1870-01-01' AS au
  FROM a228 WHERE ne_le < '1870-01-01'
UNION ALL
SELECT 'circo', a.atom_id, d.unit_id, GREATEST(a.ne_le, d.du), d.au
  FROM a228 a JOIN d228 d USING (canton) WHERE a.ne_le < d.au;

DO $$
DECLARE n int; l text;
BEGIN
    SELECT count(DISTINCT canton_id) INTO n FROM a228;
    IF n <> 27 THEN RAISE EXCEPTION 'REFUS : % cantons en 1870, 27 attendus', n; END IF;
    SELECT string_agg(k.canton || ' ' || x.depuis, ', ') INTO l
      FROM (SELECT DISTINCT canton FROM a228) k CROSS JOIN (SELECT DISTINCT depuis FROM d228) x
     WHERE (SELECT count(*) FROM d228 d WHERE d.canton = k.canton AND d.depuis = x.depuis) <> 1;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : canton sans circonscription ou à deux : %', l; END IF;
    SELECT string_agg(DISTINCT d.canton, ', ') INTO l FROM d228 d WHERE d.canton NOT IN (SELECT canton FROM a228);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : canton de l''atlas sans atome : %', l; END IF;
    SELECT count(*) INTO n FROM a228 WHERE ne_le IS NULL;
    IF n > 1 THEN RAISE EXCEPTION 'REFUS : % atomes sans naissance, 1 attendu (Saint-Hubert)', n; END IF;
    SELECT count(*) INTO n FROM t228 t JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = t.niveau
       AND m.periode && daterange(t.du, t.au);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s)', n; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT niveau, unit_id, min(du) AS du, max(au) AS au, count(*) AS atomes FROM t228 GROUP BY 1, 2 ORDER BY 1, 3, 2;
\echo '=== Non posés : nés en 1870 ou après, ou sans naissance connue'
SELECT count(*) AS atomes, count(*) FILTER (WHERE ne_le IS NULL) AS sans_naissance
  FROM a228 WHERE ne_le IS NULL OR ne_le >= '1870-01-01';

\if :{?appliquer}
WITH i AS (INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
           SELECT DISTINCT unit_id, 'circo', '57', split_part(unit_id, '@', 1), regime, depuis, nom, provisoire
             FROM d228 RETURNING unit_id)
INSERT INTO p228_trace SELECT 'unit', unit_id FROM i;
WITH i AS (INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
           SELECT DISTINCT unit_id, nom, du, au FROM d228
           UNION ALL
           SELECT DISTINCT canton_id, canton_1870, DATE '1815-01-01', DATE '1870-01-01' FROM a228
           RETURNING unit_version_id)
INSERT INTO p228_trace SELECT 'unit_version', unit_version_id::text FROM i;
WITH i AS (INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
           SELECT atom_id, unit_id, niveau, du, au FROM t228 RETURNING membership_id)
INSERT INTO p228_trace SELECT 'membership', membership_id::text FROM i;
\echo '=== Trace'
SELECT genre, count(*) FROM p228_trace GROUP BY 1 ORDER BY 1;
\echo '=== Recette : surface de l''union et chevauchements, avant et après (attendu : près de 5 370 km², sous 10 km²)'
SELECT d AS a_la_date, count(*) AS atomes, round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 1) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 1) AS recouvrement_km2
  FROM (VALUES (DATE '1816-06-01'), ('1850-06-01'), ('1869-06-01')) v(d),
       LATERAL (SELECT g.geom FROM membership m JOIN atom_geom_anr g ON g.atom_id = m.atom_id AND g.periode @> v.d
                 WHERE m.niveau = 'canton' AND m.unit_id ~ '^57' AND m.periode @> v.d) x
 GROUP BY 1 ORDER BY 1;
\echo '=== Recette : jours avec canton et sans circonscription (attendu : aucune ligne)'
SELECT t.atom_id FROM t228 t WHERE t.niveau = 'canton'
   AND NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = 'circo') @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 228
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 229 — derniers trous de canton d'avant 1870
-- ════════════════════════════════════════════════════════════════════════════
\if :_e229
-- ============================================================================
-- histgis — cantons.sql § 229 (22 décembre 2026)
--
--   psql -d histgis -v etape=229 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=229 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=229 -f sql/cantons.sql
--   Après `106` et `107`. Même mécanique que `226`.
--
--   A. Villeurbanne, Bron et Vaulx-en-Velin (canton de Meyzieu), Vénissieux
--      (canton de Saint-Symphorien-d'Ozon) : iséroises jusqu'au décret du
--      24 mars 1852 (`cantons/annexe_vii.csv` ; arrêté de l'an X, Rondonneau
--      t. 8, pour Vaulx, Villeurbanne et Vénissieux). La base les fait
--      rhodaniennes au 1er janvier 1852 : on s'arrête à cette date. Elles
--      étaient dans la liste du RHÔNE en 1848-1852 : elles passent à celle de
--      l'Isère.
--   B. Montbéliard et Audincourt, 1816-1820 : au Doubs depuis la loi du
--      9 janvier 1816. Avant, ils sont au Haut-Rhin : trou voulu. Leur
--      circonscription de 1816-1820 n'est pas dite par l'atlas : non posée.
--   C. L'Aubépin (Jura) et Belmontet (Tarn-et-Garonne), 1815-1870 : leur
--      territoire est porté en 1870 par les atomes 40602 et 3612, sans polygone
--      ANR, que `107` sautait faute de naissance. Le même canton, remonté.
--   D. Les Roches-Prémarie et Andillé (Vienne), 1815-1819 : deux communes
--      jusqu'à leur réunion en 1819, dans le canton de la commune réunie.
--
-- La circonscription est celle des autres communes du canton quand elles sont
-- unanimes ; rien n'est posé sinon.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p229_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p229_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t229;
CREATE TEMP TABLE t229 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t229 VALUES
 ('A', '40608', 'Villeurbanne',         'canton', '3817', '1815-01-01', '1852-01-01'),
 ('A', '6036',  'Bron',                 'canton', '3817', '1815-01-01', '1852-01-01'),
 ('A', '39055', 'Vaulx-en-Velin',       'canton', '3817', '1815-01-01', '1852-01-01'),
 ('A', '39301', 'Vénissieux',           'canton', '3831', '1815-01-01', '1852-01-01'),
 ('C', '40602', 'L''Aubépin',           'canton', '3925', '1815-01-01', '1870-01-01'),
 ('C', '3612',  'Belmontet',            'canton', '8213', '1815-01-01', '1870-01-01'),
 ('D', '29382', 'Les Roches-Prémarie',  'canton', '8628', '1815-01-01', '1819-01-01'),
 ('D', '758',   'Andillé',              'canton', '8628', '1815-01-01', '1819-01-01');
-- la circonscription des voisines de canton, division par division
INSERT INTO t229
SELECT t.famille, t.atom_id, t.commune, 'circo', x.unit_id, GREATEST(x.du, t.du), LEAST(x.au, t.au)
  FROM t229 t CROSS JOIN LATERAL (
       SELECT min(c.unit_id) AS unit_id, v.valid_from AS du, v.valid_to AS au
         FROM (SELECT DISTINCT o.valid_from, o.valid_to
                 FROM membership k JOIN membership o ON o.atom_id = k.atom_id AND o.niveau = 'circo'
                WHERE k.niveau = 'canton' AND k.unit_id = t.unit_id AND k.periode && daterange(t.du, t.au)
                  AND k.atom_id NOT IN (SELECT atom_id FROM t229) AND o.periode && daterange(t.du, t.au)
                  AND EXISTS (SELECT 1 FROM unit_version w WHERE w.unit_id = o.unit_id
                                 AND w.valid_from = o.valid_from AND w.valid_to = o.valid_to)) v
         JOIN membership k ON k.niveau = 'canton' AND k.unit_id = t.unit_id AND k.periode && daterange(t.du, t.au)
              AND k.atom_id NOT IN (SELECT atom_id FROM t229)
         JOIN membership c ON c.atom_id = k.atom_id AND c.niveau = 'circo'
              AND c.periode && daterange(v.valid_from, v.valid_to)
        GROUP BY v.valid_from, v.valid_to HAVING count(DISTINCT c.unit_id) = 1) x
 WHERE t.niveau = 'canton';
INSERT INTO t229
SELECT 'B', m.atom_id, u.nom, 'canton', m.unit_id, DATE '1816-01-10', DATE '1820-01-01'
  FROM membership m JOIN unit u USING (unit_id)
 WHERE m.unit_id IN ('2503', '2514') AND m.valid_from = '1820-01-01';

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p229_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p229_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p229_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p229_trace;
DELETE FROM p229_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int; l text;
BEGIN
    SELECT count(*) INTO n FROM t229 WHERE famille = 'B';
    IF n <> 43 THEN RAISE EXCEPTION 'REFUS : % communes de Montbéliard et Audincourt, 43 attendues', n; END IF;
    -- la circonscription doit couvrir toute la fenêtre du canton
    SELECT string_agg(t.commune, ', ') INTO l FROM t229 t WHERE t.niveau = 'canton' AND t.famille <> 'B'
       AND NOT (SELECT coalesce(range_agg(daterange(c.du, c.au)), '{}') FROM t229 c
                 WHERE c.atom_id = t.atom_id AND c.niveau = 'circo') @> daterange(t.du, t.au);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : circonscription incomplète : %', l; END IF;
    SELECT string_agg(commune || ' ' || unit_id, ', ') INTO l FROM t229 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce que la base porte sur chaque fenêtre, et ce qui y est posé'
SELECT t.famille, t.commune, t.niveau, t.du, t.au, t.unit_id AS juste,
       string_agg(DISTINCT m.unit_id || ' ' || m.periode, ' + ') AS en_base, count(DISTINCT t.atom_id) AS atomes
  FROM t229 t LEFT JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = t.niveau
       AND m.periode && daterange(t.du, t.au)
 GROUP BY 1, 2, 3, 4, 5, 6 ORDER BY 1, 2, 3, 4;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t229 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p229_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p229_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p229_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p229_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p229_trace) AS creees, (SELECT count(*) FROM p229_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t229 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 229
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 230 — Mulhouse 1941-1958 et Calais 1941-1968
-- ════════════════════════════════════════════════════════════════════════════
\if :_e230
-- ============================================================================
-- histgis — cantons.sql § 230 (22 décembre 2026)
--
--   psql -d histgis -v etape=230 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=230 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=230 -f sql/cantons.sql
--   Même mécanique que `226`. Après `98` (les fractions existent).
--
-- Les deux villes changent d'atome en cours de route (24395 → 12088, 6584 →
-- 34088) et restaient sans canton entre les deux. Leurs communes voisines, dans
-- les mêmes cantons, sont continues.
--
--   MULHOUSE, Nord et Sud : loi du 3 juillet 1861 jusqu'au décret du 26 février
--   1958 (JO du 27, p. 2118 ; en base au 20 avril 1958). Fractions 24395#6816 et
--   #6817, dont les lignes de coupe couvrent déjà 1861-1958.
--   CALAIS, Nord-Ouest et Sud-Est : loi du 19 mars 1887 jusqu'au décret 73-818
--   du 16 août 1973. Fractions 34088#6215 et #6216, qui portent déjà la
--   circonscription à partir de 1958 et le canton à partir de 1968.
--   Aucun autre acte dans `cantons/annexe_vii.csv`.
--
--   CIRCONSCRIPTIONS : listes de 1945 (Haut-Rhin ; Pas-de-Calais 1re), comme
--   toutes les voisines ; Mulhouse, du 1er janvier au 20 avril 1958, en 4e
--   comme ensuite. Rien de 1941 à 1945 : pas d'assemblée élue.
--
-- Les lignes 62193-1968-* et les deux ancres de Calais doivent partir du
-- 1941-01-01 pour que la carte sépare les deux cantons avant 1968.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p230_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p230_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t230;
CREATE TEMP TABLE t230 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t230 VALUES
 ('M', '24395#6816', 'Mulhouse-Nord',     'canton', '6816',       '1941-01-01', '1958-04-20'),
 ('M', '24395#6817', 'Mulhouse-Sud',      'canton', '6817',       '1941-01-01', '1958-04-20'),
 ('M', '24395#6816', 'Mulhouse-Nord',     'circo',  'L6801@1945', '1945-01-01', '1958-01-01'),
 ('M', '24395#6817', 'Mulhouse-Sud',      'circo',  'L6801@1945', '1945-01-01', '1958-01-01'),
 ('M', '24395#6816', 'Mulhouse-Nord',     'circo',  '68-04@1958', '1958-01-01', '1958-04-20'),
 ('M', '24395#6817', 'Mulhouse-Sud',      'circo',  '68-04@1958', '1958-01-01', '1958-04-20'),
 ('C', '34088#6215', 'Calais-Nord-Ouest', 'canton', '6215',       '1941-01-01', '1968-01-01'),
 ('C', '34088#6216', 'Calais-Sud-Est',    'canton', '6216',       '1941-01-01', '1968-01-01'),
 ('C', '34088#6215', 'Calais-Nord-Ouest', 'circo',  'L6201@1945', '1945-01-01', '1958-01-01'),
 ('C', '34088#6216', 'Calais-Sud-Est',    'circo',  'L6201@1945', '1945-01-01', '1958-01-01');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p230_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p230_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p230_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p230_trace;
DELETE FROM p230_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    SELECT string_agg(t.commune || ' : ' || m.unit_id || ' ' || m.periode, ', ') INTO l
      FROM t230 t JOIN membership m ON m.niveau = t.niveau AND m.periode && daterange(t.du, t.au)
           AND split_part(m.atom_id, '#', 1) IN ('24395', '12088', '6584', '34088')
           AND CASE t.famille WHEN 'M' THEN m.atom_id ~ '^(24395|12088)' ELSE m.atom_id ~ '^(6584|34088)' END;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : la ville a déjà un rattachement : %', l; END IF;
    SELECT string_agg(atom_id || ' ' || unit_id, ', ') INTO l FROM t230 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT * FROM t230 ORDER BY 1, 4, 6, 2;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t230 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p230_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p230_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p230_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p230_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p230_trace) AS creees, (SELECT count(*) FROM p230_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t230 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 230
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 232 — communes entières rattachées en double de leurs fractions
-- ════════════════════════════════════════════════════════════════════════════
\if :_e232
-- ============================================================================
-- histgis — cantons.sql § 232 (22 décembre 2026)
--
--   psql -d histgis -v etape=232 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=232 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=232 -f sql/cantons.sql
--
-- Trouvé par `cartes/superpositions_carte.py`. Trois causes :
--
--   A. FAUSSES FRACTIONS, retirées. Elles n'ont pas de géométrie ; la commune
--      entière a son canton sans interruption.
--      1954 : le volume du recensement donne en tête de département la liste des
--      cantons, que l'OCR a prise pour des communes (« Durban-Corbières 3 15 |
--      Peyriac-Minervois 1 25 » : Peyriac-Minervois « à Durban »). Peyriac-
--      Minervois, Saint-Pierre-d'Oléron, Saint-Bonnet-le-Château, Port-sur-Saône.
--      1968 : Sélestat « à Seltz » et « à Strasbourg-5 », Bagnolet « à Aulnay-
--      sous-Bois-Sud ». `174` les avait gardées comme de vraies villes à tracer :
--      elles n'ont chacune qu'un canton, avant comme après.
--   B. LENS 1954 : la commune entière à Lens-Est, en plus de la fraction qui
--      porte la ville de 1941 à 1968. Retirée.
--   C. FRACTIONS DE 1986 TROP TÔT : la circonscription de six communes est portée
--      par la commune entière jusqu'à sa division en cantons, et aussi par ses
--      fractions depuis le 24 novembre 1986. Les fractions commencent désormais
--      avec leur canton. À Adelans, l'une d'elles couvrait Bithaine (7 km²),
--      commune distincte jusqu'en 1993.
--
-- Rien ne change de canton ni de circonscription. Idron, même cas : villes.sql § 231.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p232_trace (
    membership_id bigint PRIMARY KEY,        -- lignes retirées ou raccourcies : valeurs d'origine
    geste text NOT NULL, atom_id text NOT NULL, unit_id text NOT NULL, niveau text NOT NULL,
    valid_from date NOT NULL, valid_to date NOT NULL
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
UPDATE membership m SET valid_from = t.valid_from
  FROM p232_trace t WHERE t.membership_id = m.membership_id AND t.geste = 'raccourcie';
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to) OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p232_trace t
 WHERE geste = 'retirée' AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.membership_id);
DELETE FROM p232_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS g232;
CREATE TEMP TABLE g232 AS
SELECT m.*, 'retirée' AS geste, NULL::date AS debut
  FROM membership m
 WHERE (split_part(m.atom_id, '#', 1) IN ('26651', '34086', '30760', '27688')
        AND m.atom_id LIKE '%#%' AND m.valid_from = '1954-01-01' AND m.valid_to = '1955-01-01')
    OR (split_part(m.atom_id, '#', 1) IN ('35751', '2378')
        AND m.atom_id LIKE '%#%' AND m.valid_from >= '1968-01-01' AND m.valid_to <= '1976-03-07')
    OR (m.atom_id = '19196' AND m.valid_from = '1954-01-01' AND m.valid_to = '1955-01-01')
UNION ALL
SELECT m.*, 'raccourcie', c.debut
  FROM membership m
  JOIN (SELECT atom_id, min(valid_from) AS debut FROM membership WHERE niveau = 'canton' GROUP BY 1) c USING (atom_id)
 WHERE m.niveau = 'circo' AND m.atom_id LIKE '%#%'
   AND split_part(m.atom_id, '#', 1) IN ('38822', '696', '35807', '6106', '16935', '125')
   AND m.valid_from = '1986-11-24' AND c.debut > m.valid_from AND c.debut < m.valid_to;

\echo '=== Les gestes'
SELECT geste, atom_id, niveau, unit_id, periode, debut FROM g232 ORDER BY 1, 2, 3, 5;

DO $$
DECLARE l text;
BEGIN
    IF (SELECT count(*) FROM g232 WHERE geste = 'raccourcie') <> 11 OR (SELECT count(*) FROM g232 WHERE geste = 'retirée') <> 32 THEN
        RAISE EXCEPTION 'REFUS : % gestes au lieu de 32 + 11', (SELECT count(*) FROM g232);
    END IF;
    -- ce qu'on enlève doit rester porté par un autre atome de la même commune
    SELECT string_agg(g.atom_id || ' ' || g.niveau || ' ' || g.periode, ', ') INTO l FROM g232 g
     WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
                 WHERE m.niveau = g.niveau AND m.membership_id NOT IN (SELECT membership_id FROM g232)
                   AND CASE WHEN g.atom_id LIKE '%#%' THEN m.atom_id = split_part(g.atom_id, '#', 1)
                            ELSE split_part(m.atom_id, '#', 1) = g.atom_id END)
               @> daterange(g.valid_from, coalesce(g.debut, g.valid_to));
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : un trou s''ouvrirait : %', l; END IF;
END $$;

\if :{?appliquer}
INSERT INTO p232_trace SELECT membership_id, geste, atom_id, unit_id, niveau, valid_from, valid_to FROM g232;
DELETE FROM membership m USING g232 g WHERE g.membership_id = m.membership_id AND g.geste = 'retirée';
UPDATE membership m SET valid_from = g.debut FROM g232 g WHERE g.membership_id = m.membership_id AND g.geste = 'raccourcie';
\echo '=== Trace'
SELECT geste, count(*) FROM p232_trace GROUP BY 1;
\echo '=== Recette : commune entière et fraction en même temps (attendu : Idron seul, puis rien après villes.sql § 231)'
SELECT DISTINCT f.niveau, e.atom_id FROM membership f
  JOIN membership e ON e.atom_id = split_part(f.atom_id, '#', 1) AND e.niveau = f.niveau AND e.periode && f.periode
 WHERE f.atom_id LIKE '%#%';
\endif
\endif
-- fin du § 232
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 234 — communes blanches sur la carte des cantons, 1968-1992
-- ════════════════════════════════════════════════════════════════════════════
\if :_e234
-- ============================================================================
-- histgis — cantons.sql § 234 (22 décembre 2026)
--
--   psql -d histgis -v etape=234 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=234 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=234 -f sql/cantons.sql
--
-- Signalé par Adrien : Pont-Péan n'a pas de canton en 1988. Recherche étendue à
-- toute la France depuis 1946 (territoire des circonscriptions que les cantons
-- ne couvrent pas) : treize communes, et Sérézin dessinée hors de son département.
--
--   COMMUNES CRÉÉES, dans le canton de leur commune mère :
--     Pont-Péan, 1er janvier 1986, détachée de Saint-Erblon (Bruz) ;
--     Les Ulis, 19 février 1977, détachée d'Orsay et de Bures (canton d'Orsay).
--   COMMUNES ASSOCIÉES à une voisine pendant le trou (COG, mouvements 33 et 21) :
--     leur sol suit le canton de l'absorbante.
--     Haute-Marne : le décret du 10 juin 1976 (table analytique du JO, p. 3653 ;
--     en base au 23 juin) rattache chaque commune fusionnée à un canton : Val-de-
--     Gris (Andilly, Chatenay-Vaudin) et Rolampont (Beauchemin) à Val-de-Gris
--     (5220), Chassigny-Aisey (Grandchamp) à Prauthoy, Hauts-de-Vingeanne
--     (Leuchey) au Vallinot (5217), Foulain (Luzy) à Chaumont-Sud, Marcilly-
--     Plesnoy à Terre-Natale. Avant lui, l'ancien canton.
--     Rosoy (Sens) : décret 73-774, Sens-Sud-Est a toute la partie de Sens que
--     Sens-Nord-Est n'a pas.
--     Aschbach (Stundwiller) : comme l'absorbante en base, Soultz au 1er juillet 1974.
--     Sa circonscription manquait aussi, du 1er janvier 1974 au 24 novembre 1986.
--     Le Mesnil-Ozenne (Saint-Ovin) : Ducey avant, pendant et après.
--     Desseling (Belles-Forêts) : HYPOTHÈSE, canton de l'absorbante ; aucun acte lu.
--   SÉRÉZIN-DU-RHÔNE : passée au Rhône le 31 décembre 1967 (COG), restée au canton
--     isérois 3831 jusqu'en 1982 ; à 6938 au 1er janvier 1968 comme ses voisines.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p234_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p234_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t234;
CREATE TEMP TABLE t234 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t234 VALUES
 ('35', 'N35363', 'Pont-Péan',         'canton', '3547',       '1986-01-01', '1992-03-22'),
 ('35', 'N35363', 'Pont-Péan',         'circo',  '35-02@1958', '1986-01-01', '1986-11-24'),
 ('91', 'N91692', 'Les Ulis',          'canton', '9121',       '1977-02-19', '1985-03-10'),
 ('52', '762',    'Andilly',           'canton', '5226',       '1973-09-23', '1976-06-23'),
 ('52', '762',    'Andilly',           'canton', '5220',       '1976-06-23', '1982-03-14'),
 ('52', '8787',   'Chatenay-Vaudin',   'canton', '5216',       '1973-09-23', '1976-06-23'),
 ('52', '8787',   'Chatenay-Vaudin',   'canton', '5220',       '1976-06-23', '1982-03-14'),
 ('52', '3133',   'Beauchemin',        'canton', '5216',       '1973-09-23', '1976-06-23'),
 ('52', '3133',   'Beauchemin',        'canton', '5220',       '1976-06-23', '1982-03-14'),
 ('52', '15952',  'Grandchamp',        'canton', '5217',       '1974-01-01', '1976-06-23'),
 ('52', '15952',  'Grandchamp',        'canton', '5223',       '1976-06-23', '1982-03-14'),
 ('52', '19339',  'Leuchey',           'canton', '5223',       '1973-09-23', '1976-06-23'),
 ('52', '19339',  'Leuchey',           'canton', '5217',       '1976-06-23', '1982-03-14'),
 ('52', '20456',  'Luzy-sur-Marne',    'canton', '5207',       '1973-09-23', '1976-06-23'),
 ('52', '20456',  'Luzy-sur-Marne',    'canton', '5229',       '1976-06-23', '1979-01-01'),
 ('52', '27093',  'Plesnoy',           'canton', '5226',       '1976-06-23', '1982-03-14'),
 ('89', '29703',  'Rosoy',             'canton', '8940',       '1973-09-23', '1992-03-22'),
 ('89', '29703',  'Rosoy',             'circo',  '89-03@1958', '1973-09-23', '1986-11-24'),
 ('67', '1473',   'Aschbach',          'canton', '6725',       '1974-01-01', '1974-07-01'),
 ('67', '1473',   'Aschbach',          'canton', '6726',       '1974-07-01', '1988-01-01'),
 ('67', '1473',   'Aschbach',          'circo',  '67-07@1958', '1974-01-01', '1986-11-24'),
 ('57', '11743',  'Desseling',         'canton', '5710',       '1973-09-23', '1985-01-01'),
 ('50', '22265',  'Le Mesnil-Ozenne',  'canton', '5013',       '1973-01-01', '1984-01-01'),
 ('69', '36095',  'Sérézin-du-Rhône',  'canton', '6938',       '1968-01-01', '1982-03-14');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p234_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p234_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p234_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p234_trace;
DELETE FROM p234_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    -- hors Sérézin (canton de l'Isère à remplacer), la place doit être vide
    SELECT string_agg(t.commune || ' : ' || m.unit_id || ' ' || m.periode, ', ') INTO l
      FROM t234 t JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.periode && daterange(t.du, t.au)
     WHERE NOT (t.atom_id = '36095' AND m.unit_id = '3831');
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : période déjà occupée : %', l; END IF;
    SELECT string_agg(atom_id || ' ' || unit_id, ', ') INTO l FROM t234 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT * FROM t234 ORDER BY 1, 4, 6, 2;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t234 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p234_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p234_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p234_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p234_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p234_trace) AS creees, (SELECT count(*) FROM p234_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t234 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 234
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 235 — Saint-Hubert (Moselle), 1815-1870
-- ════════════════════════════════════════════════════════════════════════════
\if :_e235
-- ============================================================================
-- histgis — cantons.sql § 235 (22 décembre 2026)
--
--   psql -d histgis -v etape=235 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=235 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=235 -f sql/cantons.sql
--
-- 15,5 km² absents de la carte avant 1870. Même cas que L'Aubépin (§ 229) : deux
-- atomes pour une commune, 40447 en 1870 et 32355 depuis 1919 ; `228` avait pris
-- 40447 pour un doublon sans territoire. C'est lui que la partition dessine.
-- Canton de 1870 (Vigy) et circonscriptions de Vigy, comme les autres communes du § 228.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p235_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p235_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t235;
CREATE TEMP TABLE t235 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t235 VALUES
 ('57', '40447', 'Saint-Hubert', 'canton', '5735', '1815-01-01', '1870-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', '57-Metz@1815', '1815-01-01', '1820-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', '57-03@1820', '1820-01-01', '1831-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', '57-02@1831', '1831-01-01', '1848-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', 'L5701@1848', '1848-01-01', '1852-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', '57-01@1852', '1852-01-01', '1869-01-01'),
 ('57', '40447', 'Saint-Hubert', 'circo', '57-01@1869', '1869-01-01', '1870-01-01');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p235_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p235_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p235_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p235_trace;
DELETE FROM p235_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    -- la place doit être vide
    SELECT string_agg(t.commune || ' : ' || m.unit_id || ' ' || m.periode, ', ') INTO l
      FROM t235 t JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.periode && daterange(t.du, t.au);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : période déjà occupée : %', l; END IF;
    SELECT string_agg(atom_id || ' ' || unit_id, ', ') INTO l FROM t235 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT * FROM t235 ORDER BY 1, 4, 6, 2;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t235 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p235_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p235_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p235_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p235_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p235_trace) AS creees, (SELECT count(*) FROM p235_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t235 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 235
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 236 — noms de canton donnés par un décret avant 1999
-- ════════════════════════════════════════════════════════════════════════════
\if :_e236
-- ============================================================================
-- histgis — cantons.sql § 236 (22 décembre 2026)
--
--   psql -d histgis -v etape=236 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=236 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=236 -f sql/cantons.sql
--
-- Sans ligne dans `unit_version`, la carte affiche `unit.nom`, le plus ancien :
-- Wittenheim s'affichait « Belfort » de 1958 à 1998 (code repris après 1919),
-- Herserange « Gorze », Oyonnax-Nord « Oyonnax ». On pose le nom de 1999, tel
-- que la base l'écrit déjà, à partir de l'élection qui suit le décret qui le
-- donne ; la composition de l'acte et celle de la base ont été confrontées.
-- N'écrit que des noms : aucune appartenance n'est touchée.
-- Laissés : Angers, Perpignan, Villeurbanne, Le Havre (correspondance non établie).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p236_trace (
    unit_version_id bigint PRIMARY KEY,
    pose timestamptz NOT NULL DEFAULT now()
);
DROP TABLE IF EXISTS t236;
CREATE TEMP TABLE t236 (unit_id text PRIMARY KEY, nom text, du date, acte text);
INSERT INTO t236 VALUES
 ('0701', 'Annonay-Nord', '1973-09-23', 'n° 73-761'),
 ('0805', 'Charleville-Centre', '1973-09-23', 'n° 73-715'),
 ('0815', 'Mézières-Centre-Ouest', '1973-09-23', 'n° 73-715'),
 ('8106', 'Carmaux-Nord', '1973-09-23', 'n° 73-675'),
 ('0329', 'Vichy-Nord', '1973-09-23', 'n° 73-713'),
 ('7931', 'Thouars  1er Canton', '1973-09-23', 'n° 73-673'),
 ('8204', 'Castelsarrasin  1er Canton', '1973-09-23', 'n° 73-676'),
 ('6521', 'Aureilhan', '1973-09-23', 'n° 73-729'),
 ('6522', 'Séméac', '1973-09-23', 'n° 73-729'),
 ('6408', 'Biarritz-Est', '1973-09-23', 'n° 73-669'),
 ('6406', 'Bayonne-Est', '1973-09-23', 'n° 73-669'),
 ('4734', 'Villeneuve-sur-Lot-Nord', '1973-09-23', 'n° 73-663'),
 ('4719', 'Marmande-Est', '1973-09-23', 'n° 73-663'),
 ('1408', 'Caen  1er Canton', '1973-09-23', 'n° 73-763'),
 ('1409', 'Caen  2e  Canton', '1973-09-23', 'n° 73-763'),
 ('8327', 'Toulon  1er Canton', '1973-09-23', 'n° 73-771'),
 ('8328', 'Toulon  2e  Canton', '1973-09-23', 'n° 73-771'),
 ('5430', 'Herserange', '1973-09-23', 'n° 73-768'),
 ('5431', 'Homécourt', '1973-09-23', 'n° 73-768'),
 ('5432', 'Mont-Saint-Martin', '1973-09-23', 'n° 73-768'),
 ('5111', 'Épernay  1er Canton', '1973-09-23', 'n° 73-665'),
 ('3915', 'Lons-le-Saunier-Nord', '1973-09-23', 'n° 73-659'),
 ('3913', 'Dole-Nord-Est', '1973-09-23', 'n° 73-659'),
 ('0506', 'Briançon-Nord', '1973-09-23', 'n° 73-651'),
 ('7714', 'Lagny-sur-Marne', '1976-03-07', 'n° 75-1033'),
 ('0306', 'Cusset-Nord', '1985-03-10', 'n° 85-82'),
 ('7303', 'Aix-les-Bains-Centre', '1985-03-10', 'n° 85-86'),
 ('1424', 'Mézidon-Canon', '1985-03-10', 'n° 85-144'),
 ('1723', 'Rochelle  1er Canton', '1985-03-10', 'n° 85-128'),
 ('1724', 'Rochelle  2e  Canton', '1985-03-10', 'n° 85-128'),
 ('7106', 'Chalon-sur-Saône-Centre', '1985-03-10', 'n° 84-1237'),
 ('5727', 'Saint-Avold  1er Canton', '1985-03-10', 'n° 84-1235'),
 ('3335', 'Pessac  1er Canton', '1982-03-14', 'n° 82-29'),
 ('4523', 'Orléans-Bannier', '1982-03-14', 'n° 82-81'),
 ('4524', 'Orléans-Saint-Marc-Argonne', '1982-03-14', 'n° 82-81'),
 ('4525', 'Orléans-Saint-Marceau', '1982-03-14', 'n° 82-81'),
 ('8621', 'Poitiers  1er Canton', '1982-03-14', 'n° 82-94'),
 ('8622', 'Poitiers  2e  Canton', '1982-03-14', 'n° 82-94'),
 ('6407', 'Bayonne-Nord', '1982-03-14', 'n° 82-95'),
 ('7660', 'Bois-Guillaume', '1982-03-14', 'n° 82-97'),
 ('7220', 'Mans-Ville-Est', '1982-03-14', 'n° 82-123'),
 ('7221', 'Mans-Nord-Ville', '1982-03-14', 'n° 82-123'),
 ('6118', 'Aigle-Est', '1982-03-14', 'n° 82-64'),
 ('6101', 'Alençon  2e  Canton', '1982-03-14', 'n° 82-64'),
 ('6102', 'Alençon  1er Canton', '1982-03-14', 'n° 82-64'),
 ('6103', 'Argentan-Est', '1982-03-14', 'n° 82-64'),
 ('2244', 'Saint-Brieuc-Nord', '1982-03-14', 'n° 82-54'),
 ('2245', 'Saint-Brieuc-Sud', '1982-03-14', 'n° 82-54'),
 ('0614', 'Nice  1er Canton', '1982-03-14', 'n° 82-79'),
 ('0123', 'Oyonnax-Nord', '1982-03-14', 'n° 82-77'),
 ('7219', 'Mans-Centre', '1967-08-08', 'n° 67-669'),
 ('5720', 'Montigny-lès-Metz', '1967-09-24', 'n° 67-670'),
 ('6827', 'Wittenheim', '1958-04-20', 'décret du 26 février 1958');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM unit_version v USING p236_trace t WHERE t.unit_version_id = v.unit_version_id;
DELETE FROM p236_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else
DO $$
DECLARE l text;
BEGIN
    SELECT string_agg(t.unit_id || ' ' || v.nom || ' ' || v.periode, ', ') INTO l
      FROM t236 t JOIN unit_version v ON v.unit_id = t.unit_id AND v.periode && daterange(t.du, '1999-01-01');
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : un nom est déjà daté : %', l; END IF;
    SELECT string_agg(t.unit_id, ', ') INTO l FROM t236 t
     WHERE NOT EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = t.unit_id AND v.nom = t.nom AND v.valid_from = '1999-01-01')
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = t.unit_id AND m.niveau = 'canton' AND m.periode @> t.du);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : nom de 1999 différent, ou canton vide à la date : %', l; END IF;
END $$;
\echo '=== Ce qui est posé'
SELECT t.*, u.nom AS affiche_avant FROM t236 t JOIN unit u USING (unit_id) ORDER BY 1;
\if :{?appliquer}
WITH ins AS (INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
             SELECT unit_id, nom, du, '1999-01-01' FROM t236 RETURNING unit_version_id)
INSERT INTO p236_trace SELECT unit_version_id FROM ins;
\echo '=== Trace'
SELECT count(*) AS noms_poses FROM p236_trace;
\endif
\endif
-- fin du § 236
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 238 — communes réunies à une voisine d'un autre canton
-- ════════════════════════════════════════════════════════════════════════════
\if :_e238
-- ============================================================================
-- histgis — cantons.sql § 238 (22 décembre 2026)
--
--   psql -d histgis -v etape=238 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=238 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=238 -f sql/cantons.sql
--
-- Montaïn réunie à Bourret (1813-1823) et Torcy-en-Valois à Belleau (1822-1832) ;
-- Houat et Hœdic au Palais jusqu'en 1891, L'Horme à Saint-Paul-en-Jarez jusqu'en
-- 1905, Les Quatre-Routes à Cazillac jusqu'en 1912, avant leur création. Ces dates
-- sont celles des contours de l'ANR ; TRF-GIS ne connaît pas ces communes avant leur
-- création. La base leur donnait déjà leur canton d'après. Leur sol suit ici, sur la
-- période, le canton et les circonscriptions de la commune qui les contient.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p238_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p238_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t238;
CREATE TEMP TABLE t238 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t238
SELECT v.dep, v.atom_id, v.commune, m.niveau, m.unit_id, GREATEST(m.valid_from, v.du), LEAST(m.valid_to, v.au)
  FROM (VALUES
 ('82', '24301', 'Montaïn',               '5375',  '1815-01-01'::date, '1823-01-01'::date),
 ('02', '37748', 'Torcy-en-Valois',       '3495',  '1822-01-01', '1832-01-01'),
 ('56', '17501', 'Houat',                 '19069', '1815-01-01', '1891-01-01'),
 ('56', '17191', 'Hœdic',                 '19069', '1815-01-01', '1891-01-01'),
 ('42', '17265', 'L''Horme',              '34008', '1870-01-01', '1905-01-01'),
 ('46', '28373', 'Les Quatre-Routes-du-Lot', '7366', '1870-01-01', '1912-01-01')
  ) v (dep, atom_id, commune, mere, du, au)
  JOIN membership m ON m.atom_id = v.mere AND m.periode && daterange(v.du, v.au);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p238_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p238_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p238_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p238_trace;
DELETE FROM p238_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    IF (SELECT count(DISTINCT atom_id) FROM t238) <> 6 THEN RAISE EXCEPTION 'REFUS : une commune mère sans rattachement'; END IF;
    SELECT string_agg(atom_id || ' ' || unit_id, ', ') INTO l FROM t238 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT * FROM t238 ORDER BY 1, 4, 6, 2;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t238 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p238_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p238_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p238_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p238_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p238_trace) AS creees, (SELECT count(*) FROM p238_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t238 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 238
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 241 — la Vendée avant la loi du 21 juillet 1824
-- ════════════════════════════════════════════════════════════════════════════
\if :_e241
-- ============================================================================
-- histgis — cantons.sql § 241 (22 décembre 2026)
--
--   psql -d histgis -v etape=241 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=241 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=241 -f sql/cantons.sql
--
-- L'article 2 de la loi du 21 juillet 1824 (Bulletin des lois, 1824, 2e semestre,
-- p. 41) change dix-neuf communes de canton ; la base leur donnait dès 1815 celui
-- d'après. Seize ont leur atome (Sainte-Gemme-des-Bruyères et Les Redoux n'en ont
-- pas ; Puymaufrais porte aussi Saint-Vincent-Fort-du-Lay, réunie en 1833) :
--   Bournezeau, Puymaufrais                      Sainte-Hermine -> Chantonnay
--   Tallud, Chavagnes-les-Redoux, Monsireigne    Chantonnay -> Pouzauges
--   Saint-Paul-en-Pareds, Saint-Mars, Les Épesses Pouzauges -> Les Herbiers
--   Mallièvre, Treize-Vents                      Pouzauges -> Mortagne
--   Aubigny                                      La Mothe-Achard -> Bourbon
--   Nesmy, Chaillé, Saint-Florent, Le Tablier    Les Moutiers -> Bourbon
--   Château-Guibert                              Les Moutiers -> Mareuil
-- Le canton de 1801 des six dernières : arrêté du 9 brumaire an X. Loi et arrêté
-- lus par les articles de Wikipédia qui les citent, non sur Gallica.
--
-- La même loi fait passer d'un arrondissement à l'autre Mareuil (Fontenay ->
-- Bourbon) et les communes ci-dessus ; or les collèges de 1815 sont les
-- arrondissements. Ils sont donc remis à ceux d'avant 1824.
--
-- 1820-1831 : RIEN À CHANGER. L'atlas met en 1re circonscription les communes que
-- la loi donnera à Bourbon et à Chantonnay, et la base le fait déjà. Château-Guibert
-- reste en 2e avec Mareuil, où l'atlas la dessine ; sa note n'en parle pas.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p241_trace (
    membership_id bigint PRIMARY KEY,        -- lignes créées ici
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p241_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

DROP TABLE IF EXISTS t241;
CREATE TEMP TABLE t241 (famille text, atom_id text, commune text, niveau text,
                        unit_id text, du date, au date);
INSERT INTO t241
SELECT '85', * FROM (VALUES
 ('5360', 'Bournezeau', 'canton', '8527', DATE '1815-01-01', DATE '1824-07-21'),
 ('34978', 'Puymaufrais', 'canton', '8527', DATE '1815-01-01', DATE '1824-07-21'),
 ('37038', 'Tallud', 'canton', '8504', DATE '1815-01-01', DATE '1824-07-21'),
 ('8998', 'Chavagnes-les-Redoux', 'canton', '8504', DATE '1815-01-01', DATE '1824-07-21'),
 ('23020', 'Monsireigne', 'canton', '8504', DATE '1815-01-01', DATE '1824-07-21'),
 ('34009', 'Saint-Paul-en-Pareds', 'canton', '8521', DATE '1815-01-01', DATE '1824-07-21'),
 ('33189', 'Saint-Mars-la-Réorthe', 'canton', '8521', DATE '1815-01-01', DATE '1824-07-21'),
 ('12723', 'Les Épesses', 'canton', '8521', DATE '1815-01-01', DATE '1824-07-21'),
 ('20814', 'Mallièvre', 'canton', '8521', DATE '1815-01-01', DATE '1824-07-21'),
 ('38085', 'Treize-Vents', 'canton', '8521', DATE '1815-01-01', DATE '1824-07-21'),
 ('1671', 'Aubigny', 'canton', '8516', DATE '1815-01-01', DATE '1824-07-21'),
 ('24719', 'Nesmy', 'canton', '8517', DATE '1815-01-01', DATE '1824-07-21'),
 ('7643', 'Chaillé-sous-les-Ormeaux', 'canton', '8517', DATE '1815-01-01', DATE '1824-07-21'),
 ('31774', 'Saint-Florent-des-Bois', 'canton', '8517', DATE '1815-01-01', DATE '1824-07-21'),
 ('36961', 'Le Tablier', 'canton', '8517', DATE '1815-01-01', DATE '1824-07-21'),
 ('8653', 'Château-Guibert', 'canton', '8517', DATE '1815-01-01', DATE '1824-07-21'),
 ('34009', 'Saint-Paul-en-Pareds', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('33189', 'Saint-Mars-la-Réorthe', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('12723', 'Les Épesses', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('20814', 'Mallièvre', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('38085', 'Treize-Vents', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('1671', 'Aubigny', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('24719', 'Nesmy', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('7643', 'Chaillé-sous-les-Ormeaux', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('31774', 'Saint-Florent-des-Bois', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('36961', 'Le Tablier', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('8653', 'Château-Guibert', 'circo', '85-Les Sables-d''Olonne@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('3955', 'Bessay', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('10378', 'Corpe', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('11875', 'Dissais', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('5792', 'La Bretonnière', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('9641', 'La Claye', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('10863', 'La Couture', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('26901', 'Les Pineaux', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('21145', 'Mareuil-sur-Lay', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('24330', 'Moutiers-sur-le-Lay', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('26349', 'Péault', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('29696', 'Rosnay', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01'),
 ('34052', 'Sainte-Pexine', 'circo', '85-Fontenay-le-Comte@1815', DATE '1815-01-01', DATE '1820-01-01')
  ) v (atom_id, commune, niveau, unit_id, du, au);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p241_trace t WHERE t.membership_id = m.membership_id;
-- deux temps : rétrécir d'abord, la contrainte de non-chevauchement est immédiate
UPDATE membership m SET valid_to = LEAST(m.valid_to, a.valid_to), valid_from = GREATEST(m.valid_from, a.valid_from)
  FROM p241_avant a WHERE a.membership_id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_from = a.valid_from, valid_to = a.valid_to
  FROM p241_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p241_trace;
DELETE FROM p241_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    IF (SELECT count(*) FROM t241) <> 39 THEN RAISE EXCEPTION 'REFUS : liste incomplète'; END IF;
    SELECT string_agg(atom_id || ' ' || unit_id, ', ') INTO l FROM t241 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome ou unité introuvable : %', l; END IF;
END $$;

\echo '=== Ce qui est posé'
SELECT * FROM t241 ORDER BY 1, 4, 6, 2;

\if :{?appliquer}
DO $$
DECLARE t record; m record; id bigint;
BEGIN
    FOR t IN SELECT * FROM t241 ORDER BY atom_id, niveau, du LOOP
        FOR m IN SELECT * FROM membership x WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau
                    AND x.periode && daterange(t.du, t.au) AND x.unit_id <> t.unit_id
                  ORDER BY x.valid_from LOOP
            -- une ligne créée par ce passage n'a pas de valeurs d'origine à garder
            IF NOT EXISTS (SELECT 1 FROM p241_trace p WHERE p.membership_id = m.membership_id) THEN
                INSERT INTO p241_avant VALUES (m.membership_id, m.unit_id, m.valid_from, m.valid_to)
                ON CONFLICT DO NOTHING;
            END IF;
            IF m.valid_from < t.du THEN
                UPDATE membership SET valid_to = t.du WHERE membership_id = m.membership_id;
                IF m.valid_to > t.au THEN
                    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
                    VALUES (m.atom_id, m.unit_id, m.niveau, t.au, m.valid_to) RETURNING membership_id INTO id;
                    INSERT INTO p241_trace VALUES (id);
                END IF;
            ELSIF m.valid_to > t.au THEN
                UPDATE membership SET valid_from = t.au WHERE membership_id = m.membership_id;
            ELSE
                UPDATE membership SET unit_id = t.unit_id WHERE membership_id = m.membership_id;
            END IF;
        END LOOP;
        WITH ins AS (
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            SELECT t.atom_id, t.unit_id, t.niveau, lower(g), upper(g)
              FROM unnest(datemultirange(daterange(t.du, t.au))
                          - coalesce((SELECT range_agg(x.periode) FROM membership x
                                       WHERE x.atom_id = t.atom_id AND x.niveau = t.niveau), '{}')) g
            RETURNING membership_id)
        INSERT INTO p241_trace SELECT membership_id FROM ins;
    END LOOP;
END $$;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p241_trace) AS creees, (SELECT count(*) FROM p241_avant) AS modifiees;
\echo '=== Recette : jours de chaque fenêtre hors de l''unité voulue (attendu : aucune ligne)'
SELECT t.* FROM t241 t
 WHERE NOT (SELECT coalesce(range_agg(m.periode), '{}') FROM membership m
             WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.unit_id)
           @> daterange(t.du, t.au);
\endif
\endif
-- fin du § 241
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 244 — cinq fractions fantômes du recensement de 1968
-- ════════════════════════════════════════════════════════════════════════════
\if :_e244
-- ============================================================================
-- histgis — cantons.sql § 244 (23 décembre 2026)
--
--   psql -d histgis -v etape=244 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=244 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=244 -f sql/cantons.sql
--
-- Le numéro de canton d'une ville, mal lu dans le fascicule de 1968, a mis une
-- part de la ville dans un canton rural. Relu sur les pages (sources/rp1968) :
--   Fougères, Canton Sud     13, lu 15 (La Guerche)          p. 11
--   Lille, Canton Nord       36, lu 46 (Merville)            p. 18
--   Arras, Canton Nord       03, lu 08 (Avesnes-le-Comte)    p. 9
--   Montauban, Canton Ouest  16, lu 18 (Montpezat)           p. 10
--   Belfort, Canton Nord     08, lu 06 (Valdoie)             p. 8
-- Le bon canton existe déjà en base, sur toute la période : on retire donc les
-- lignes de la fraction, sans rien poser. Elle n'a pas de contour, la carte ne
-- change pas. Les atomes restent, sans rattachement.
-- Même erreur à Toulon (2e canton, 28, lu 26) : c'est `villes.sql § 224`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p244_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t244;
CREATE TEMP TABLE t244 (ville text, faux text, canton_faux text, bon text, canton_bon text);
INSERT INTO t244 VALUES
 ('Fougères',  '14453#3515', '3515', '14453#3513', '3513'),
 ('Lille',     '19581#5946', '5946', '19581#5936', '5936'),
 ('Arras',     '1348#6208',  '6208', '1348#6203',  '6203'),
 ('Montauban', '23155#8218', '8218', '23155#8216', '8216'),
 ('Belfort',   '3469#9006',  '9006', '3469#9008',  '9008');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p244_retire;
DELETE FROM p244_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    -- la bonne fraction doit couvrir, à chaque niveau, tout ce que porte la fausse
    SELECT string_agg(t.ville || ' ' || m.niveau || ' ' || m.periode, ', ') INTO l
      FROM t244 t JOIN membership m ON m.atom_id = t.faux
     WHERE NOT coalesce((SELECT range_agg(b.periode) FROM membership b
                          WHERE b.atom_id = t.bon AND b.niveau = m.niveau
                            AND (b.niveau = 'circo' OR b.unit_id = t.canton_bon)), '{}') @> m.periode;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : la bonne fraction ne couvre pas : %', l; END IF;
    -- rien d'autre que le canton fautif, ni contour
    SELECT string_agg(m.atom_id || ' ' || m.unit_id, ', ') INTO l
      FROM t244 t JOIN membership m ON m.atom_id = t.faux
     WHERE m.niveau = 'canton' AND m.unit_id <> t.canton_faux;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : canton inattendu : %', l; END IF;
    SELECT string_agg(g.atom_id, ', ') INTO l FROM t244 t JOIN atom_geom g ON g.atom_id = t.faux;
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : la fraction a un contour : %', l; END IF;
END $$;

\echo '=== Ce qui est retiré'
SELECT t.ville, m.atom_id, m.niveau, m.unit_id, m.periode
  FROM t244 t JOIN membership m ON m.atom_id = t.faux ORDER BY 1, 3, 5;

\if :{?appliquer}
WITH d AS (DELETE FROM membership m USING t244 t WHERE m.atom_id = t.faux
           RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p244_retire SELECT * FROM d;
\echo '=== Trace'
SELECT count(*) AS retirees FROM p244_retire;
\endif
\endif
-- fin du § 244
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 245 — cantons d'Échirolles et de Saint-Martin-d'Hères, 1973-1985
-- ════════════════════════════════════════════════════════════════════════════
\if :_e245
-- ============================================================================
-- histgis — cantons.sql § 245 (23 décembre 2026)
--
--   psql -d histgis -v etape=245 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=245 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=245 -f sql/cantons.sql
--
-- Décret 73-766 du 2 août 1973 (JO du 4, JORF_19730804_180_col.txt) :
--   canton d'Échirolles : Bresson, Échirolles, Eybens ;
--   canton de Saint-Martin-d'Hères : Gières, Herbeys, Poisat,
--   Saint-Martin-d'Hères, Venon.
-- Le décret 85-92 du 24 janvier 1985 les remplace. La base rangeait les trois
-- premières à Grenoble-III (3814) et les cinq autres à Eybens (3855), canton
-- créé en 1985 seulement.
-- Codes : règle de nomenclature du 13 octobre 2026, la plus grande part de la
-- ville. Échirolles-Ouest 3854 (526 ha contre 287) ; Saint-Martin-d'Hères-Nord
-- 3852 (675 ha contre 274). Application hors de la liste validée : à relire.
-- Noms posés aussi de 1985 à 1999 pour 3852, 3859 et 3855 : sans eux la carte
-- afficherait à 3852 le nom de 1973.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p245_avant (
    membership_id bigint PRIMARY KEY,        -- lignes modifiées : valeurs d'origine
    unit_id text NOT NULL, valid_to date NOT NULL
);
CREATE TABLE IF NOT EXISTS p245_trace (
    quoi text NOT NULL, id bigint NOT NULL,  -- lignes créées : membership ou unit_version
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, id)
);

DROP TABLE IF EXISTS t245, t245_nom;
CREATE TEMP TABLE t245 (atom_id text, insee text, commune text, avant text, unit_id text);
INSERT INTO t245 VALUES
 ('12421', '38151', 'Échirolles',           '3814', '3854'),
 ('5758',  '38057', 'Bresson',              '3814', '3854'),
 ('13370', '38158', 'Eybens',               '3814', '3854'),
 ('21449', '38421', 'Saint-Martin-d''Hères', '3855', '3852'),
 ('15460', '38179', 'Gières',               '3855', '3852'),
 ('16970', '38188', 'Herbeys',              '3855', '3852'),
 ('27341', '38309', 'Poisat',               '3855', '3852'),
 ('39308', '38533', 'Venon',                '3855', '3852');
CREATE TEMP TABLE t245_nom (unit_id text, nom text, du date, au date);
INSERT INTO t245_nom VALUES
 ('3854', 'Échirolles',                '1973-09-23', '1985-03-10'),
 ('3852', 'Saint-Martin-d''Hères',      '1973-09-23', '1985-03-10'),
 ('3852', 'Saint-Martin-d''Hères-Nord', '1985-03-10', '1999-01-01'),
 ('3859', 'Saint-Martin-d''Hères-Sud',  '1985-03-10', '1999-01-01'),
 ('3855', 'Eybens',                    '1985-03-10', '1999-01-01');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM unit_version v USING p245_trace t WHERE t.quoi = 'unit_version' AND t.id = v.unit_version_id;
DELETE FROM membership m USING p245_trace t WHERE t.quoi = 'membership' AND t.id = m.membership_id;
UPDATE membership m SET unit_id = a.unit_id, valid_to = a.valid_to
  FROM p245_avant a WHERE a.membership_id = m.membership_id;
DELETE FROM p245_trace;
DELETE FROM p245_avant;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    SELECT string_agg(t.commune, ', ') INTO l FROM t245 t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id AND a.insee_geofla = t.insee);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : atome inattendu : %', l; END IF;
    -- chaque commune doit être dans le canton fautif, sur toute la période
    SELECT string_agg(t.commune, ', ') INTO l FROM t245 t
     WHERE NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.unit_id = t.avant), '{}')
               @> daterange('1973-09-23', '1985-03-10');
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : autre canton que prévu : %', l; END IF;
    -- une seule ligne sur la période, close au scrutin de 1985
    IF (SELECT count(*) FROM t245 t JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = 'canton'
           AND m.periode && daterange('1973-09-23', '1985-03-10')
         WHERE m.valid_to = '1985-03-10') <> 8 THEN RAISE EXCEPTION 'REFUS : découpage des lignes inattendu'; END IF;
    SELECT string_agg(n.unit_id || ' ' || v.nom, ', ') INTO l FROM t245_nom n
      JOIN unit_version v ON v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au);
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : nom déjà posé : %', l; END IF;
END $$;

\echo '=== Ce qui change'
SELECT * FROM t245 ORDER BY 5, 3;

\if :{?appliquer}
INSERT INTO p245_avant
SELECT m.membership_id, m.unit_id, m.valid_to FROM t245 t JOIN membership m
    ON m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.periode && daterange('1973-09-23', '1985-03-10');
-- une ligne commencée avant 1973 (Eybens) est coupée au scrutin
CREATE TEMP TABLE t245_cut ON COMMIT DROP AS
SELECT m.membership_id, t.atom_id, t.unit_id FROM t245 t JOIN membership m ON m.atom_id = t.atom_id
  JOIN p245_avant a USING (membership_id) WHERE m.valid_from < '1973-09-23';
UPDATE membership m SET valid_to = '1973-09-23' FROM t245_cut c WHERE c.membership_id = m.membership_id;
UPDATE membership m SET unit_id = t.unit_id FROM p245_avant a, t245 t
 WHERE a.membership_id = m.membership_id AND t.atom_id = m.atom_id AND m.valid_from >= '1973-09-23';
WITH ins AS (INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', '1973-09-23', '1985-03-10' FROM t245_cut RETURNING membership_id)
INSERT INTO p245_trace (quoi, id) SELECT 'membership', membership_id FROM ins;
WITH ins AS (INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t245_nom RETURNING unit_version_id)
INSERT INTO p245_trace (quoi, id) SELECT 'unit_version', unit_version_id FROM ins;
\echo '=== Trace (attendu : 8 modifiées, 1 rattachement et 5 noms créés)'
SELECT (SELECT count(*) FROM p245_avant) AS modifiees, quoi, count(*) FROM p245_trace GROUP BY 2 ORDER BY 2;
\echo '=== Recette : hors du canton voulu de 1973 à 1985 (attendu : aucune ligne)'
SELECT t.* FROM t245 t
 WHERE NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                      WHERE m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.unit_id = t.unit_id), '{}')
           @> daterange('1973-09-23', '1985-03-10');
\endif
\endif
-- fin du § 245
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 256 — canton d'une période faux : jalons de 1968, homonymes, rectificatif de 1976
-- ════════════════════════════════════════════════════════════════════════════
\if :_e256
-- ============================================================================
-- histgis — cantons.sql § 256 (23 décembre 2026)
--
--   psql -d histgis -v etape=256 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=256 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=256 -f sql/cantons.sql
--
-- Trouvés en cherchant les allers-retours A → B → A de canton (1930-1985) et les
-- communes qui rejoignent un canton qu'elles ne touchent pas.
--   Rivière (37201) : au canton de Chinon, décret du 11 octobre 1968 (table
--     analytique du JO, p. 9757). Brouennes (55083) : au canton de Stenay,
--     décret du 13 juin 1968 (p. 5807). La base bascule bien en 1968, mais
--     le report de `81` (1969-1973) a repris le jalon du recensement, donc
--     l'ancien canton. Ce sont les deux seuls cas.
--   Brindas (69028) : « 1 51 » au recensement de 1968, « 1 31 » (Vaugneray)
--     en 1954 et Vaugneray encore en 1973. Elle serait seule dans 6951
--     (Tassin-la-Demi-Lune, sans nom avant 1999) : un 3 lu 5. Pas relu sur
--     l'image, le fascicule n'est plus sur le disque.
--   La Vaivre (70512) : le décret 73-672 du 13 juillet 1973 met « La Vaivre »
--     au canton de Vesoul-Ouest. C'est Vaivre-et-Montoille (70513), voisine de
--     Vesoul, que la base y range déjà ; 70512 est près de Saint-Loup-sur-
--     Semouse, son canton avant 1973 et après 1985. Homonymie de lecture.
--   Notre-Dame-du-Pé (72232) : le décret 82-123 du 2 février 1982 met au canton
--     d'Allonnes « Chaufour, Notre-Dame » : une seule commune, Chaufour-Notre-
--     Dame (72073), que la base y range déjà. 72232 reste à Sablé (7227).
--   Saint-Rémy-lès-Chevreuse (78575) et Saint-Rémy-l'Honoré (78576) : le décret
--     76-57 rattache la première à Montfort-l'Amaury, mais son rectificatif
--     (JO du 29 janvier 1976) dit de lire Saint-Rémy-l'Honoré. `seine_idf.sql
--     § 133` a suivi le décret non rectifié. La ligne de 78576 est coupée au
--     1976-03-07.
-- Corrigé en place, réversible : `p256_trace` garde l'unité d'avant, `p256_coupe`
-- la fin d'avant et la ligne créée.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p256_trace (
    membership_id bigint PRIMARY KEY, unit_avant text NOT NULL,
    unit_apres text NOT NULL, pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p256_coupe (
    membership_id bigint PRIMARY KEY, au_avant date NOT NULL,
    cree bigint NOT NULL, pose timestamptz NOT NULL DEFAULT now()
);
DROP TABLE IF EXISTS t256;
CREATE TEMP TABLE t256 (atom_id text, commune text, du date, au date, avant text, apres text);
INSERT INTO t256 VALUES
 ('29257', 'Rivière',   '1969-01-01', '1973-09-23', '3710', '3707'),
 ('6070',  'Brouennes', '1969-01-01', '1973-09-23', '5514', '5520'),
 ('5955',  'Brindas',   '1968-01-01', '1969-01-01', '6951', '6931'),
 ('5955',  'Brindas',   '1969-01-01', '1973-09-23', '6951', '6931'),
 ('38594', 'La Vaivre', '1973-09-23', '1985-03-10', '7029', '7022'),
 ('26344', 'Notre-Dame-du-Pé', '1982-03-14', '1999-01-01', '7240', '7227'),
 ('34434', 'Saint-Rémy-lès-Chevreuse', '1976-03-07', '1994-03-20', '7815', '7805');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
UPDATE membership m SET unit_id = t.unit_avant FROM p256_trace t
 WHERE t.membership_id = m.membership_id AND m.unit_id = t.unit_apres;
DELETE FROM p256_trace;
DELETE FROM membership m USING p256_coupe c WHERE m.membership_id = c.cree;
UPDATE membership m SET valid_to = c.au_avant FROM p256_coupe c WHERE c.membership_id = m.membership_id;
DELETE FROM p256_coupe;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else
\echo '=== À corriger (attendu : 7 lignes, chacune avec membership_id, ou rien si déjà appliqué)'
SELECT t.*, m.membership_id FROM t256 t LEFT JOIN membership m
    ON m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.unit_id = t.avant
   AND m.valid_from = t.du AND m.valid_to = t.au ORDER BY t.commune, t.du;
\if :{?appliquer}
WITH c AS (
    UPDATE membership m SET unit_id = t.apres FROM t256 t
     WHERE m.atom_id = t.atom_id AND m.niveau = 'canton' AND m.unit_id = t.avant
       AND m.valid_from = t.du AND m.valid_to = t.au
    RETURNING m.membership_id, t.avant, t.apres)
INSERT INTO p256_trace (membership_id, unit_avant, unit_apres) SELECT * FROM c;
DO $$ BEGIN
    IF (SELECT count(*) FROM p256_trace) <> 7 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) corrigée(s), 7 attendues.', (SELECT count(*) FROM p256_trace);
    END IF;
END $$;
-- Saint-Rémy-l'Honoré : une ligne 1968-1994 à Chevreuse, coupée en 1976.
WITH c AS (
    UPDATE membership SET valid_to = '1976-03-07'
     WHERE atom_id = '34435' AND niveau = 'canton' AND unit_id = '7805'
       AND valid_from = '1968-01-01' AND valid_to = '1994-03-20'
    RETURNING membership_id),
n AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT '34435', '7815', 'canton', '1976-03-07', '1994-03-20' FROM c RETURNING membership_id)
INSERT INTO p256_coupe (membership_id, au_avant, cree)
SELECT c.membership_id, '1994-03-20', n.membership_id FROM c, n;
DO $$ BEGIN
    IF (SELECT count(*) FROM p256_coupe) <> 1 THEN
        RAISE EXCEPTION 'REFUS : Saint-Rémy-l''Honoré 1968-1994 introuvable.';
    END IF;
END $$;
\echo '=== 7 lignes corrigées, 1 coupée.'
\endif
\endif
-- fin du § 256
\endif


-- ============================================================================
\if :_e262
-- histgis — cantons.sql § 262 (23 décembre 2026)
--
--   psql -d histgis -v etape=262 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=262 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=262 -f sql/cantons.sql
--
-- Réponses d'Adrien du 23 décembre 2026 (RESTE_A_FAIRE § 0, n° 4 et 7).
--   A. Lisieux-III (1449), 1985-1992. Le tableau annexé à la loi 86-1197 (JO du
--      25 novembre 1986) nomme, pour le Calvados, Lisieux I, Lisieux II et
--      Mézidon-Canon, aucun Lisieux III : le canton du décret 85-144 n'existait
--      plus. Wikipédia le dit annulé par le Conseil d'État le 23 octobre 1985
--      (n° 66.608 ; arrêt non lu). Le canton naît du décret 91-210, au
--      1992-03-22. D'ici là six communes sont à Mézidon-Canon (1424) et douze
--      à Lisieux-II (1422), leur canton de 1973 à 1985. Reprend la famille R
--      du § 216.
--   B. Var, 1973-1998 : décret 73-771 du 2 août 1973, art. 5 (JO du 4 août) :
--      Le Muy, Roquebrune, Le Puget au canton du Muy (8337), Saint-Raphaël au
--      canton de Saint-Raphaël (8339). La base gardait Fréjus (8313).
--   C. Allauch et Plan-de-Cuques, 1973-1992 : canton d'Allauch (1335), décret
--      73-812. Déjà fait en base ; la chaîne les rendait à 1324.
--   D. Allauch, 1831-1848 : canton de Marseille-6, que composition_1815_1870.csv
--      met dans la 3e circonscription, avec la fraction de la ville.
--   E. Le Mesnil-Ozenne (22265), 1984-1999 : Ducey (5013). Déjà en base, manquait
--      à la chaîne.
-- `p262_trace` garde l'unité d'avant ; unit_avant nul = ligne créée.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p262_trace (
    membership_id bigint PRIMARY KEY, unit_avant text,
    unit_apres text NOT NULL, pose timestamptz NOT NULL DEFAULT now()
);
DROP TABLE IF EXISTS t262;
CREATE TEMP TABLE t262 (famille text, atom_id text, niveau text, du date, au date, avant text, apres text);
INSERT INTO t262
SELECT 'A', a, 'canton', '1985-03-10'::date, '1992-03-22'::date, '1449', '1424'
  FROM unnest(ARRAY['11072','12371','19718','23326','32875','33035']) a
UNION ALL
SELECT 'A', a, 'canton', '1985-03-10', '1992-03-22', '1449', '1422'
  FROM unnest(ARRAY['17292','19307','22236','22286','22828','26782','27946','28025','31180','32061','32489','4716']) a
UNION ALL
SELECT 'B', a, 'canton', '1973-09-23', '1998-03-15', '8313', '8337'
  FROM unnest(ARRAY['24478','28253','29606']) a
UNION ALL VALUES
 ('B', '34387', 'canton', '1973-09-23'::date, '1998-03-15'::date, '8313', '8339'),
 ('C', '447',   'canton', '1973-09-23', '1992-03-22', '1324', '1335'),
 ('C', '27027', 'canton', '1973-09-23', '1992-03-22', '1324', '1335'),
 ('D', '447',   'circo',  '1831-01-01', '1848-01-01', '13-02@1831', '13-03@1831'),
 ('E', '22265', 'canton', '1984-01-01', '1999-01-01', NULL, '5013');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p262_trace t WHERE t.membership_id = m.membership_id AND t.unit_avant IS NULL;
UPDATE membership m SET unit_id = t.unit_avant FROM p262_trace t
 WHERE t.membership_id = m.membership_id AND t.unit_avant IS NOT NULL AND m.unit_id = t.unit_apres;
DELETE FROM p262_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else
\echo '=== À corriger, par famille (en base le 23 décembre : A 18, B 4, D 1)'
SELECT t.famille, t.avant, t.apres, count(*) FROM t262 t JOIN membership m
    ON m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.avant
   AND m.valid_from >= t.du AND m.valid_to <= t.au GROUP BY 1, 2, 3 ORDER BY 1, 3;
\if :{?appliquer}
WITH c AS (
    UPDATE membership m SET unit_id = t.apres FROM t262 t
     WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.unit_id = t.avant
       AND m.valid_from >= t.du AND m.valid_to <= t.au
    RETURNING m.membership_id, t.avant, t.apres)
INSERT INTO p262_trace (membership_id, unit_avant, unit_apres) SELECT * FROM c;
WITH c AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT t.atom_id, t.apres, t.niveau, t.du, t.au FROM t262 t
     WHERE t.avant IS NULL AND NOT EXISTS (SELECT 1 FROM membership m
           WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau AND m.periode && daterange(t.du, t.au))
    RETURNING membership_id, unit_id)
INSERT INTO p262_trace (membership_id, unit_apres) SELECT * FROM c;
-- Recette : chaque période est couverte en entier par l'unité voulue.
DO $$ DECLARE faux text; BEGIN
    SELECT string_agg(t.atom_id || ' ' || t.apres, ', ') INTO faux FROM t262 t
     WHERE (t.au - t.du) <> coalesce((SELECT sum(least(m.valid_to, t.au) - greatest(m.valid_from, t.du))
              FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
               AND m.unit_id = t.apres AND m.periode && daterange(t.du, t.au)), 0);
    IF faux IS NOT NULL THEN RAISE EXCEPTION 'REFUS : période non couverte : %', faux; END IF;
    IF EXISTS (SELECT 1 FROM membership WHERE unit_id = '1449' AND valid_from < '1992-03-22') THEN
        RAISE EXCEPTION 'REFUS : Lisieux-III porte encore une commune avant 1992.';
    END IF;
END $$;
SELECT unit_avant, unit_apres, count(*) FROM p262_trace GROUP BY 1, 2 ORDER BY 2;
\echo '=== Appliqué : toutes les périodes sont couvertes.'
\endif
\endif
-- fin du § 262
\endif


-- ============================================================================
\if :_e263
-- histgis — cantons.sql § 263 (23 décembre 2026)
--
--   psql -d histgis -v etape=263 -f sql/cantons.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=263 -f sql/cantons.sql
--   psql -d histgis -1 -v defaire=1 -v etape=263 -f sql/cantons.sql
--
-- Mareuil-le-Port (51346, atome 21156) est du canton de Châtillon-sur-Marne
-- (5107) jusqu'en 1824, puis de Dormans (5109).
--   Texte : arrêté du 29 fructidor an IX (Bulletin des lois, 3e série, n° 105,
--   p. 400, « Mareuil-sur-le-Port-à-Buisson »), lu à l'image. L'année 1824 vient
--   de la notice communale de l'EHESS, acte non trouvé ; faute de jour, 1er janvier.
-- Circonscription : celle de Châtillon, collège de Reims en 1815, 3e en 1820.
--   Elle reste dans la 3e jusqu'en 1831 : DÉCISION d'Adrien du 23 décembre 2026
--   (« Garder la 3e »), aucun texte ne disant ce que devient le collège en 1824.
--   Exception voulue à la règle du § 106 (la commune suit son nouveau canton à
--   la date de l'acte, donc la 1re dès 1824) : ne pas « corriger », et ne pas
--   passer par cantons/changements_communes_1815_1870.csv, qui l'appliquerait.
-- Seule commune mal placée des 31 cantons de la Marne en 1815 (les 9 pages de
-- l'arrêté comparées à la base). Accord d'Adrien le 23 décembre 2026.
-- `p263_trace` garde l'état d'avant ; unite_avant nulle = ligne créée.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p263_trace (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unite_avant text,
    fin_avant date, unite_apres text NOT NULL, pose timestamptz NOT NULL DEFAULT now()
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p263_trace t WHERE t.membership_id = m.membership_id AND t.unite_avant IS NULL;
UPDATE membership m SET unit_id = t.unite_avant, valid_to = t.fin_avant FROM p263_trace t
 WHERE t.membership_id = m.membership_id AND t.unite_avant IS NOT NULL;
DELETE FROM p263_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else
\echo '=== À corriger (attendu : 1 canton coupé en 1824, 2 circonscriptions)'
SELECT niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id = '21156'
   AND ((niveau = 'canton' AND unit_id = '5109' AND valid_from = '1815-01-01' AND valid_to > '1824-01-01')
     OR (niveau = 'circo' AND unit_id IN ('51-Épernay@1815', '51-01@1820')))
 ORDER BY niveau, valid_from;
\if :{?appliquer}
INSERT INTO p263_trace (membership_id, atom_id, unite_avant, fin_avant, unite_apres)
SELECT membership_id, atom_id, unit_id, valid_to,
       CASE unit_id WHEN '5109' THEN '5107' WHEN '51-Épernay@1815' THEN '51-Reims@1815' ELSE '51-03@1820' END
  FROM membership WHERE atom_id = '21156'
   AND ((niveau = 'canton' AND unit_id = '5109' AND valid_from = '1815-01-01' AND valid_to > '1824-01-01')
     OR (niveau = 'circo' AND unit_id IN ('51-Épernay@1815', '51-01@1820')));
UPDATE membership m SET unit_id = t.unite_apres,
       valid_to = CASE m.niveau WHEN 'canton' THEN '1824-01-01'::date ELSE m.valid_to END
  FROM p263_trace t WHERE t.membership_id = m.membership_id;
WITH c AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, '5109', 'canton', '1824-01-01', fin_avant FROM p263_trace WHERE unite_avant = '5109'
    RETURNING membership_id, atom_id, unit_id)
INSERT INTO p263_trace (membership_id, atom_id, unite_apres) SELECT * FROM c;
-- Recette : les quatre états voulus, sans trou.
DO $$ BEGIN
    IF (SELECT count(*) FROM p263_trace) <> 4 THEN
        RAISE EXCEPTION 'REFUS : % lignes tracées, 4 attendues.', (SELECT count(*) FROM p263_trace);
    END IF;
    IF (SELECT count(*) FROM (VALUES
          ('canton', '1816-01-01'::date, '5107'), ('canton', '1823-12-31', '5107'),
          ('canton', '1824-01-01', '5109'), ('canton', '1869-12-31', '5109'),
          ('circo', '1816-01-01', '51-Reims@1815'), ('circo', '1820-01-01', '51-03@1820'),
          ('circo', '1830-12-31', '51-03@1820'), ('circo', '1831-01-01', '51-04@1831')) v(n, d, u)
        JOIN membership m ON m.atom_id = '21156' AND m.niveau = v.n AND m.unit_id = v.u AND m.periode @> v.d) <> 8 THEN
        RAISE EXCEPTION 'REFUS : Mareuil-le-Port n''est pas rattachée comme prévu.';
    END IF;
END $$;
\echo '=== Appliqué : Mareuil-le-Port à Châtillon jusqu''en 1824.'
\endif
\endif
-- fin du § 263
\endif
