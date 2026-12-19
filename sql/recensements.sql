-- ============================================================================
-- histgis — recensements.sql : les COG 1999-2012 et les jalons des recensements de 1954 et 1968
--
-- 13 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=22 -f sql/recensements.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 22   les tables d'accueil du COG 1999-2012
--          (ancien 22_cog_stage.sql)
--   § 23   ce que le COG 1999-2012 contient, et ce qu'il
--          (ancien 23_cog_diag.sql)
--   § 58   le recensement de 1968 entre en base
--          (ancien 58_cog1968_stage.sql)
--   § 59   le jalon de 1968 entre dans le modèle
--          (ancien 59_cog1968_membership.sql)
--   § 60   un canton que la nomenclature ignore
--          (ancien 60_canton_forbach2.sql)
--   § 65   les noms des communes vivantes en 1954
--          (ancien 65_noms_1954.sql)
--   § 66   le recensement de 1954 entre en base
--          (ancien 66_cog1954_stage.sql)
--   § 67   les trois cantons créés entre 1940 et 1954
--          (ancien 67_cantons_1949_1951.sql)
--   § 68   le jalon de 1954 entre dans le modèle
--          (ancien 68_cog1954_membership.sql)
--   § 69   le pont entre deux numérotations
--          (ancien 69_pont_seine_et_oise.sql)
--   § 96   la géométrie juge les jalons
--          (ancien 96_jalons_lecture_absurde.sql)
--   § 174  les « fractions » de communes
--          (ancien 174_fausses_fractions_c68.sql)
--   § 178  deux communes que `174` laissait,
--          (ancien 178_fractions_c68_seules.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'recensements.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (22, 23, 58, 59, 60, 65, 66, 67, 68, 69, 96, 174, 178).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '22' AS _e22,
       :'etape' = '23' AS _e23,
       :'etape' = '58' AS _e58,
       :'etape' = '59' AS _e59,
       :'etape' = '60' AS _e60,
       :'etape' = '65' AS _e65,
       :'etape' = '66' AS _e66,
       :'etape' = '67' AS _e67,
       :'etape' = '68' AS _e68,
       :'etape' = '69' AS _e69,
       :'etape' = '96' AS _e96,
       :'etape' = '174' AS _e174,
       :'etape' = '178' AS _e178,
       :'etape' IN ('22', '23', '58', '59', '60', '65', '66', '67', '68', '69', '96', '174', '178') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans recensements.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 22 — ancien 22_cog_stage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e22
-- ============================================================================
-- histgis — recensements.sql § 22 : les tables d'accueil du COG 1999-2012
--
-- Deux tables brutes, une ligne par enregistrement et par millésime. On ne
-- transforme rien ici : c'est le dépôt, et il doit rester relisible à côté des
-- fichiers d'origine.
--
-- Ce que portent les fichiers, et pourquoi les deux sont nécessaires
-- -----------------------------------------------------------------
--   france{A}  toutes les communes ayant existé depuis 1943. ACTUAL = 1 pour
--              une commune vivante, 6 pour chacune de ses FRACTIONS cantonales
--              quand elle est multicantonale, 2 à 5 pour les disparues — qui
--              n'ont pas de canton (champ CT vide, vérifié).
--              CDC = 0 monocantonale, 1 fraction, 2 « canton non précisé ».
--   canton{A}  la nomenclature : nom, chef-lieu, et TYPCT, composition
--              communale du canton.
--
-- `comsimp{A}` ne suffirait pas : une commune multicantonale n'y figure qu'une
-- fois, sous le code « canton non précisé » (97, 98, 99). Les 1 138 fractions
-- de 1999 y sont invisibles.
--
-- Structure vérifiée identique sur les 14 millésimes. L'Insee a changé le
-- format en 2019 ; la borne haute du projet étant 2012, la question ne se pose
-- pas.
--
-- Chargement : ./load_cog.sh — les fichiers sont en latin-1, séparés par des
-- tabulations, terminés en CRLF.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DROP TABLE IF EXISTS cog_commune_src;
CREATE TABLE cog_commune_src (
    annee    smallint,          -- posé après le \copy, qui ne sait pas ajouter de constante
    actual   text, cheflieu text, cdc text, rang text,
    reg      text, dep text, com text, ar text, ct text,
    modif    text, pole text, tncc text,
    artmaj   text, ncc text, artmin text, nccenr text,
    articlct text, nccct text
);

DROP TABLE IF EXISTS cog_canton_src;
CREATE TABLE cog_canton_src (
    annee    smallint,
    region   text, dep text, ar text, canton text, typct text,
    cheflieu text, tncc text,
    artmaj   text, ncc text, artmin text, nccenr text
);

\echo 'Tables d''accueil créées : cog_commune_src, cog_canton_src.'
-- fin du § 22
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 23 — ancien 23_cog_diag.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e23
-- ============================================================================
-- histgis — recensements.sql § 23 : ce que le COG 1999-2012 contient, et ce qu'il
--                             faudra créer pour l'accueillir
--
-- Lecture seule. Il mesure avant qu'on écrive, comme `20` l'a fait pour la
-- trame communale — et pour la même raison : `21` a demandé quatre passages
-- parce que des propriétés n'avaient pas été mesurées d'abord.
--
-- Quatre questions, dans l'ordre où elles engagent la suite :
--
--   1. Les millésimes se recoupent-ils ? Un canton qui disparaît puis revient,
--      une commune qui change de canton : c'est ce que le fichier historique
--      ne consigne pas avant 1995 et que le diff des instantanés révèle.
--   2. Combien d'unités `canton` faut-il créer, et sous quel identifiant ?
--   3. Combien d'atomes-fractions ? Une commune multicantonale ne peut pas
--      appartenir à deux cantons à la fois — `membership_non_chevauchant` —
--      donc il lui faut une fraction par canton, comme en 1870-1940.
--   4. Toutes les communes du COG ont-elles un atome dans `commune_moderne` ?
--
-- Prérequis : ./load_cog.sh (tables cog_*_src), communes.sql § 21
-- (table commune_moderne).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.cog_commune_src') IS NULL THEN
        RAISE EXCEPTION 'cog_commune_src absente : lancer load_cog.sh.';
    END IF;
    IF to_regclass('histgis.commune_moderne') IS NULL THEN
        RAISE EXCEPTION 'commune_moderne absente : lancer communes.sql § 21.';
    END IF;
END $$;

\echo ''
\echo '============================================================'
\echo ' COG 1999-2012 — inventaire avant écriture'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Le rattachement commune → canton, millésime par millésime
--
-- On retient les lignes qui portent une appartenance réelle : ACTUAL = 1 pour
-- une commune monocantonale, 6 pour une fraction. On écarte l'enregistrement
-- « canton non précisé » (CDC = 2), qui n'est qu'un pivot de nomenclature, et
-- l'outre-mer, hors périmètre de la trame GEOFLA.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cog_rat;
CREATE TABLE cog_rat AS
SELECT annee,
       dep || com                       AS code,
       dep || ct                        AS canton_cog,
       cdc = '1'                        AS fraction,
       nullif(trim(nccct), '')          AS nom_canton
FROM   cog_commune_src
WHERE  actual IN ('1', '6')
  AND  cdc <> '2'
  AND  ct IS NOT NULL AND trim(ct) <> ''
  AND  left(dep, 2) NOT IN ('97', '98')
  AND  dep NOT IN ('976');

CREATE INDEX cog_rat_idx     ON cog_rat (code, annee);
CREATE INDEX cog_rat_cant_idx ON cog_rat (canton_cog);
ANALYZE cog_rat;

-- La liste des cantons, précalculée une fois.
--
-- Sans elle, l'exemple de collisions du § 3 faisait une sous-requête corrélée
-- sur les 522 000 lignes de `cog_rat`, pour chacune de ces lignes. La requête
-- ne rendait pas la main. 3 886 lignes suffisent à dire la même chose.
DROP TABLE IF EXISTS cog_canton_liste;
CREATE TABLE cog_canton_liste AS
SELECT canton_cog,
       max(nom_canton)      AS nom,
       min(annee)           AS depuis,
       max(annee)           AS jusqu_a,
       count(DISTINCT annee) AS n_millesimes
FROM   cog_rat GROUP BY canton_cog;

ALTER TABLE cog_canton_liste ADD PRIMARY KEY (canton_cog);

\echo ''
\echo '=== 1. Volumétrie retenue (métropole) ==='
SELECT annee,
       count(*)                                   AS rattachements,
       count(DISTINCT code)                       AS communes,
       count(*) FILTER (WHERE fraction)           AS fractions,
       count(DISTINCT canton_cog)                 AS cantons
FROM   cog_rat GROUP BY annee ORDER BY annee;

-- ---------------------------------------------------------------------------
-- 1. Ce que le diff des millésimes révèle
--
-- Le fichier historique ne consigne aucun changement de canton avant 1995.
-- Quatorze instantanés annuels valent mieux : toute différence entre deux
-- millésimes consécutifs EST un changement, qu'il ait été consigné ou non.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Changements détectés par diff des millésimes ==='
\echo '    Une commune qui change de canton d''un 1er janvier à l''autre.'
\echo '    À rapprocher des 66 événements de modalité 43 du fichier'
\echo '    historique, tous antérieurs à 1999 : ce que le diff trouve ici,'
\echo '    aucune source ne le consigne.'
WITH paires AS (
    SELECT a.code, a.annee AS de, b.annee AS vers,
           a.canton_cog AS avant, b.canton_cog AS apres
    FROM   cog_rat a
    JOIN   cog_rat b ON b.code = a.code AND b.annee = a.annee + 1
                    AND NOT a.fraction AND NOT b.fraction
    WHERE  a.canton_cog <> b.canton_cog
)
SELECT vers AS au_1er_janvier, count(*) AS communes_changeant_de_canton
FROM   paires GROUP BY vers ORDER BY vers;

\echo ''
\echo '--- cantons apparus et disparus, par millésime ---'
WITH c AS (SELECT DISTINCT annee, canton_cog FROM cog_rat)
SELECT b.annee,
       count(*) FILTER (WHERE a.canton_cog IS NULL) AS apparus,
       (SELECT count(*) FROM c x WHERE x.annee = b.annee - 1
         AND NOT EXISTS (SELECT 1 FROM c y
                          WHERE y.annee = b.annee AND y.canton_cog = x.canton_cog))
                                                    AS disparus
FROM   c b
LEFT   JOIN c a ON a.annee = b.annee - 1 AND a.canton_cog = b.canton_cog
WHERE  b.annee > (SELECT min(annee) FROM cog_rat)
GROUP  BY b.annee ORDER BY b.annee;

-- ---------------------------------------------------------------------------
-- 2. Les unités à créer
--
-- Piège d'identifiant : `unit_id` d'un canton de 1870-1940 vaut 'DDNN', et un
-- canton du COG aussi. Les deux nomenclatures n'ont RIEN à voir — 59 ans les
-- séparent, et rien ne prouve la continuité d'un code à l'autre. Les fondre
-- serait affirmer une identité que le trou 1943-1999 interdit d'établir.
-- On les mettra donc dans un espace de noms distinct.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Unités canton à créer ==='
SELECT count(*)                                              AS cantons_distincts,
       count(*) FILTER
         (WHERE EXISTS (SELECT 1 FROM unit u
                         WHERE u.niveau = 'canton' AND u.unit_id = canton_cog))
                                                             AS collisions_avec_1870_1940
FROM   cog_canton_liste;

\echo ''
\echo '--- exemples de collisions d''identifiant (même code, deux époques) ---'
\echo '    Le même `unit_id` désignerait deux cantons étrangers l''un à'
\echo '    l''autre. Comparer les deux noms suffit à s''en convaincre.'
SELECT l.canton_cog, u.nom AS nom_1870_1940, l.nom AS nom_cog
FROM   cog_canton_liste l
JOIN   unit u ON u.niveau = 'canton' AND u.unit_id = l.canton_cog
ORDER  BY l.canton_cog LIMIT 12;

\echo ''
\echo '--- cantons du COG absents de tout millésime intermédiaire ---'
\echo '    `n_millesimes` < 14 : le canton n''a pas existé sur toute la'
\echo '    période. C''est ce que le membership devra dater.'
SELECT n_millesimes, count(*) AS cantons
FROM   cog_canton_liste GROUP BY n_millesimes ORDER BY n_millesimes;

-- ---------------------------------------------------------------------------
-- 3. Les atomes-fractions à créer
--
-- Une commune multicantonale ne peut pas appartenir à deux cantons au même
-- instant : la contrainte l'interdit, et c'est ce qui a fait échouer
-- l'éclatement rétroactif des arrondissements. Il lui faut donc une fraction
-- par canton, exactement comme TRF-GIS en fournit pour 1870-1940.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Atomes-fractions requis ==='
SELECT count(DISTINCT code)                        AS communes_multicantonales,
       count(DISTINCT (code, canton_cog))          AS fractions_a_creer,
       count(DISTINCT (code, canton_cog))
         - count(DISTINCT code)                    AS atomes_supplementaires
FROM   cog_rat WHERE fraction;

\echo ''
\echo '--- les 15 communes les plus découpées ---'
SELECT code,
       count(DISTINCT canton_cog) AS cantons,
       min(annee) AS des, max(annee) AS jusqu_a,
       left(string_agg(DISTINCT nom_canton, ' | '), 60) AS exemples
FROM   cog_rat WHERE fraction
GROUP  BY code ORDER BY 2 DESC, 1 LIMIT 15;

-- ---------------------------------------------------------------------------
-- 4. Le raccord aux atomes déjà posés
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Raccord à commune_moderne ==='
\echo '    Toute commune du COG doit avoir un atome, et être vivante à la date'
\echo '    du millésime. Un écart ici est une divergence entre notre'
\echo '    chronologie reconstituée et la nomenclature officielle.'
SELECT r.annee,
       count(DISTINCT r.code)                                       AS communes_cog,
       count(DISTINCT r.code) FILTER (WHERE m.atom_id IS NOT NULL)  AS avec_atome,
       count(DISTINCT r.code) FILTER (WHERE m.atom_id IS NULL)      AS sans_atome
FROM   (SELECT DISTINCT annee, code FROM cog_rat) r
LEFT   JOIN commune_moderne m
       ON m.code = r.code
      AND daterange(m.valid_from, m.valid_to, '[)') @> make_date(r.annee, 1, 1)
GROUP  BY r.annee ORDER BY r.annee;

\echo ''
\echo '--- communes du COG sans atome à cette date (20 premières) ---'
SELECT r.annee, r.code, max(r.nom_canton) AS canton
FROM   (SELECT DISTINCT annee, code, nom_canton FROM cog_rat) r
WHERE  NOT EXISTS (SELECT 1 FROM commune_moderne m
                    WHERE m.code = r.code
                      AND daterange(m.valid_from, m.valid_to, '[)') @> make_date(r.annee, 1, 1))
GROUP  BY r.annee, r.code ORDER BY r.annee, r.code LIMIT 20;

\echo ''
\echo '=== Grille de lecture ==='
\echo '    § 5 `sans_atome` à zéro → la chronologie de `20` et la nomenclature'
\echo '        officielle concordent, on peut poser les rattachements.'
\echo '    § 2 non nul → des changements cantonaux existent entre 1999 et 2012'
\echo '        que le fichier historique ne consigne pas. Le diff fait foi.'
\echo '    § 3 `collisions` non nul → confirmer l''espace de noms distinct pour'
\echo '        les cantons du COG : même code, deux nomenclatures étrangères'
\echo '        l''une à l''autre, 59 ans d''écart et aucune preuve de continuité.'
\echo ''
\echo 'Tables : cog_commune_src, cog_canton_src, cog_rat, cog_canton_liste.'
\echo 'Rien n''a été écrit dans le modèle.'
-- fin du § 23
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 58 — ancien 58_cog1968_stage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e58
-- ============================================================================
-- histgis — recensements.sql § 58 : le recensement de 1968 entre en base
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF, cf. § « le piège »
--   psql -d histgis -v etape=58 -f sql/recensements.sql
--
-- Ce fichier N'ÉCRIT NI DANS `atom` NI DANS `membership`.
--
-- C'est la méthode de `communes.sql § 20`, reprise telle quelle : « elle
-- reconstitue, et dit lesquelles se raccordent à un atome existant. Écrire
-- dans le modèle viendra après, quand ces chiffres auront été notés. » Poser
-- 31 981 rattachements cantonaux sans avoir mesuré combien se résolvent, et
-- contre quoi, serait exactement la faute que `21` a coûté quatre passages.
--
-- L'ENJEU
-- =======
-- `cantons.sql § 24` le dit sans détour : « le `membership` s'arrête en
-- 1941 et reprend en 1999, avec RIEN entre les deux ». Cinquante-huit ans
-- pendant lesquels `snapshot(1970)` ne renvoie aucun canton. C'est le trou
-- cantonal 1943-1999, et il bloque le découpage législatif de 1958, qui se
-- définit par cantons.
--
-- Le recensement de 1968 est **un jalon daté à l'intérieur de ce trou**. Il ne
-- le comble pas : il y plante un repère au 1er janvier 1968.
--
-- CE QUE CE FICHIER NE FERA PAS, ET POURQUOI C'EST LE POINT PRINCIPAL
-- ===================================================================
-- Un recensement dit un ÉTAT à une DATE. Il ne dit pas une durée. Étendre le
-- rattachement de 1968 jusqu'en 1999 — ou le faire remonter à 1941 — serait
-- supposer une stabilité cantonale que rien n'établit, et que
-- `30_stabilite_cantonale.sql` ne concède qu'au cas par cas, département par
-- département, avec un test qu'il déclare lui-même « nécessaire, pas
-- suffisant ».
--
-- Le registre cantonal consolidé date 77 % des démembrements et en compte 48
-- postérieurs à 1986 : la composition BOUGE dans l'intervalle. Une extension
-- automatique produirait des rattachements faux sans qu'aucune recette interne
-- ne puisse les distinguer des vrais — la leçon de l'Ain, § 51.
--
-- Donc : ce fichier MESURE la résolution. L'écriture des `membership`, et le
-- choix de leurs bornes, feront l'objet d'un fichier séparé, une fois ces
-- chiffres connus et notés dans le journal.
--
-- LE PIÈGE DU \copy
-- =================
-- `\copy` résout les chemins relatifs depuis le répertoire de LANCEMENT de
-- psql, pas depuis celui du script. Lancer ce fichier depuis `sql/` cherchera
-- `sql/cog1968/…` et échouera. Se placer à la racine du dépôt.
--
-- Prérequis : base chargée, `communes.sql § 20` (cm_commune, cm_atome),
-- `cantons.sql § 24` (les unités canton). Lecture seule sur le modèle ;
-- crée ses propres tables `c68_*`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set date_1968 '1968-01-01'

-- `c68_trace` est créée par `59`. Au tout premier passage elle n'existe pas
-- encore, et la section 5 bis la joint : on la crée vide plutôt que d'exiger
-- un ordre d'exécution.
CREATE TABLE IF NOT EXISTS c68_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\echo ''
\echo '============================================================'
\echo ' COG 1968 — dépôt et résolution'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Le dépôt brut
--
-- Une ligne par ligne du CSV, sans transformation. Le fichier doit rester
-- relisible à côté de sa source, comme `cog_commune_src` pour 1999-2012.
-- ---------------------------------------------------------------------------
-- L'ORDRE ET LE NOMBRE DES COLONNES SUIVENT LE CSV, et il a bougé deux fois.
--
-- `\copy … WITH (HEADER true)` ne lit PAS l'en-tête pour apparier les colonnes :
-- il le saute, et se fie à l'ordre de la table. Ajouter une colonne en amont —
-- `libelle_canton` dans `extrait_1968.py`, `lectures` dans `fusionne_passes.py`
-- — casse donc le chargement avec un « extra data after last expected column »
-- qui ne dit pas laquelle manque.
--
-- La section 0 ci-dessous compare le compte de colonnes AVANT de charger, pour
-- que l'erreur nomme sa cause. C'est le prix d'un format qui vit : on ne peut
-- pas empêcher le CSV de gagner des colonnes, on peut faire en sorte que le
-- message le dise.
DROP TABLE IF EXISTS c68_src CASCADE;
CREATE TABLE c68_src (
    dep            char(2),
    insee          char(5),
    insee_ocr      text,    -- la lecture d'origine si le code a été réparé
    insee3         text,
    arr            text,
    canton         text,
    nom            text,
    pop1968        text,    -- texte : l'OCR produit des valeurs non numériques
    etoile         text,    -- l'astérisque du fascicule, sens non établi
    libelle_canton text,    -- « | 1er Canton » sur les lignes de continuation
    hors_borne     text,
    page           text,
    accord         text,    -- accord | fraction | majorite | canton_conteste
                            -- | psm6 | psm4 | 600
    desaccord      text,    -- champs divergents entre les lectures
    canton_autre   text,    -- la ou les lectures cantonales écartées
    lectures       text,    -- combien de passes portent cette ligne
    doublon_probable text   -- `codes_orphelins.py` : la commune est déjà lue
                            -- ailleurs sous son bon code, cette ligne-ci est
                            -- une lecture fautive de la même
);

\copy c68_src FROM 'cog1968/communes_1968_fusion.csv' WITH (FORMAT csv, HEADER true)

-- ---------------------------------------------------------------------------
-- 1 bis. Les lignes dont le NOM désigne une autre commune que le CODE
--
-- Ajouté le 21 octobre 2026. `cog1968/controle_nom_code_base.py` a trouvé
-- 629 lignes du dépôt portant le nom d'une autre commune du département que
-- celle de leur code, dont 325 qui mettaient en base un canton faux en 1968 —
-- 286 sous forme de FAUSSES FRACTIONS : le code apparaît deux fois, et `59`
-- coupe la commune en deux (Viriat, Buellas, Trévoux dans l'Ain ; Suippes, Le
-- Pin…). `cog1968/c68_codes_corriges.csv` dit, ligne à ligne :
--   rendre   la ligne passe au code de la commune nommée, qui n'en avait pas
--            et dont c'est bien le canton (`insee_ocr` garde le code lu) ;
--   retirer  la commune nommée a déjà sa ligne, ou le canton n'est celui
--            d'aucune des deux communes — sauf la DERNIÈRE ligne d'un code
--            dont la lecture était déjà écartée en aval : elle reste, `96` la
--            corrige (sans elle, Laon, Dax, Château-Gontier… perdaient leur
--            canton de 1968). 392 lignes : 77 rendues, 315 retirées.
-- Les lignes sont reconnues par (dep, code lu, canton, nom lu, page) : une
-- correction qui ne trouve pas exactement UNE ligne arrête tout, parce qu'un
-- fichier source modifié ne doit pas recevoir en silence les corrections d'un
-- autre. Le détail est gardé dans `c68_correction`.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c68_correction;
CREATE TABLE c68_correction (
    dep text, insee_lu char(5), canton text, nom_lu text, page text,
    action text CHECK (action IN ('rendre', 'retirer')),
    insee_corrige char(5), nom_corrige text, verdict text, motif text
);
\copy c68_correction FROM 'cog1968/c68_codes_corriges.csv' WITH (FORMAT csv, HEADER true)

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM c68_correction c
     WHERE (SELECT count(*) FROM c68_src s
             WHERE s.dep = c.dep AND s.insee = c.insee_lu AND s.canton = c.canton
               AND s.nom = c.nom_lu AND s.page IS NOT DISTINCT FROM c.page) <> 1;
    IF n > 0 THEN
        RAISE EXCEPTION 'CORRECTIONS 1968 : % ligne(s) de c68_codes_corriges.csv ne '
                        'désignent pas exactement une ligne du dépôt.', n;
    END IF;
    SELECT count(*) INTO n FROM c68_correction
     WHERE action = 'rendre' AND (insee_corrige IS NULL OR left(insee_corrige, 2) <> dep);
    IF n > 0 THEN
        RAISE EXCEPTION 'CORRECTIONS 1968 : % ligne(s) à rendre sans code valable.', n;
    END IF;
END $$;

DELETE FROM c68_src s USING c68_correction c
 WHERE c.action = 'retirer'
   AND s.dep = c.dep AND s.insee = c.insee_lu AND s.canton = c.canton
   AND s.nom = c.nom_lu AND s.page IS NOT DISTINCT FROM c.page;

UPDATE c68_src s
   SET insee_ocr = coalesce(s.insee_ocr, s.insee),
       insee     = c.insee_corrige,
       insee3    = right(c.insee_corrige, 3)
  FROM c68_correction c
 WHERE c.action = 'rendre'
   AND s.dep = c.dep AND s.insee = c.insee_lu AND s.canton = c.canton
   AND s.nom = c.nom_lu AND s.page IS NOT DISTINCT FROM c.page;

\echo ''
\echo '-- 1 bis. corrections nom / code appliquées'
SELECT action, count(*) AS lignes FROM c68_correction GROUP BY action ORDER BY action;

\echo ''
\echo '-- 1. dépôt'
SELECT count(*)                              AS lignes,
       count(DISTINCT insee)                 AS communes,
       count(DISTINCT dep)                   AS departements,
       count(DISTINCT dep || canton)         AS cantons_cites
FROM   c68_src;

-- ---------------------------------------------------------------------------
-- 2. Contrôles préalables — ils ANNULENT plutôt que de laisser passer
--
-- La leçon de `21`, appliquée comme dans `24` : rien n'est mesuré tant que la
-- forme n'est pas vérifiée. Un canton sur trois caractères, ou un code INSEE
-- qui ne serait pas dans son département, fausserait toute la suite en
-- silence.
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    -- les prérequis, nommés. Un « relation inexistante » au milieu d'un
    -- diagnostic ne dit pas QUEL fichier il fallait jouer avant.
    IF to_regclass('histgis.cm_commune') IS NULL
       OR to_regclass('histgis.cm_atome') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/communes.sql § 20 (cm_commune, cm_atome).';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE niveau = 'canton') THEN
        RAISE EXCEPTION 'PRÉREQUIS : aucune unité canton — jouer sql/cantons.sql § 24.';
    END IF;

    SELECT count(*) INTO n FROM c68_src WHERE length(canton) <> 2;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % lignes dont le canton ne fait pas 2 caractères.', n;
    END IF;

    SELECT count(*) INTO n FROM c68_src WHERE left(insee, 2) <> dep;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % lignes dont le code INSEE contredit le département.', n;
    END IF;

    -- Les statuts d'accord ont changé quand la fusion est passée à TROIS
    -- lectures : `deux` et `deux+fraction` sont devenus `accord` et `fraction`,
    -- et `majorite` est apparu. Les anciens sont acceptés pour qu'un fichier
    -- produit à deux passes reste chargeable.
    SELECT count(*) INTO n FROM c68_src
     WHERE accord NOT IN ('accord', 'fraction', 'majorite', 'canton_conteste',
                          'psm6', 'psm4', '600',
                          'deux', 'deux+fraction');
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 3 : % lignes au statut d''accord inconnu '
                        '(vu : %).', n,
                        (SELECT string_agg(DISTINCT accord, ', ') FROM c68_src
                          WHERE accord NOT IN ('accord', 'fraction', 'majorite',
                                'canton_conteste', 'psm6', 'psm4', '600',
                                'deux', 'deux+fraction'));
    END IF;

    RAISE NOTICE 'Contrôle préalable : les trois assertions passent.';
END $$;

-- ---------------------------------------------------------------------------
-- 3. Résolution
--
-- Deux jointures indépendantes, et l'on garde la trace de chacune :
--
--   * la COMMUNE — le code INSEE de 1968 désigne-t-il une commune que
--     `cm_commune` sait vivante au 1er janvier 1968, et quel atome la porte ?
--   * le CANTON  — `dep || canton` est-il une unité canton connue ?
--     L'espace de noms est unique 1870-2012 (§ 1 de `24`), aligné sur le COG
--     de 1954 par TRF-GIS. Un canton de 1968 DEVRAIT donc s'y retrouver.
--
-- Les deux peuvent échouer séparément, et le diagnostic doit le dire :
-- confondre « commune inconnue » et « canton inconnu » masquerait deux causes
-- très différentes.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c68_lien;
CREATE TABLE c68_lien AS
SELECT s.dep,
       s.insee,
       s.nom,
       s.canton,
       s.dep || s.canton                                   AS canton_id,
       s.accord,
       s.canton_autre,
       -- la commune existait-elle à cette date, selon les mouvements INSEE ?
       EXISTS (SELECT 1 FROM cm_commune c
                WHERE c.code = s.insee
                  AND daterange(c.valid_from, c.valid_to, '[)')
                      @> :'date_1968'::date)               AS commune_vivante,
       a.atome,
       a.n_atomes,                                          -- > 1 : ambigu
       EXISTS (SELECT 1 FROM unit u
                WHERE u.unit_id = s.dep || s.canton
                  AND u.niveau = 'canton')                 AS canton_connu
FROM   c68_src s
-- `cm_atome` est une UNION ALL de deux voies (directe et par succession) : un
-- même code peut y apparaître plusieurs fois. Un LEFT JOIN nu DUPLIQUERAIT
-- silencieusement les lignes de 1968, et tous les compteurs qui suivent
-- seraient faux sans que rien ne le signale. On agrège, et l'on conserve le
-- nombre d'atomes pour pouvoir écarter les cas ambigus au lieu d'en choisir un.
LEFT   JOIN LATERAL (
           SELECT min(x.atom_id)             AS atome,
                  count(DISTINCT x.atom_id)  AS n_atomes
           FROM   cm_atome x WHERE x.code = s.insee
       ) a ON true;

CREATE INDEX c68_lien_insee_idx  ON c68_lien (insee);
CREATE INDEX c68_lien_canton_idx ON c68_lien (canton_id);

\echo ''
\echo '-- 3. résolution, par classe'
SELECT commune_vivante,
       atome IS NOT NULL AS a_un_atome,
       canton_connu,
       count(*)                       AS lignes,
       count(DISTINCT insee)          AS communes
FROM   c68_lien
GROUP  BY 1, 2, 3
ORDER  BY lignes DESC;

\echo ''
\echo '   la classe pleinement résolue, isolée :'
SELECT count(*)              AS lignes,
       count(DISTINCT insee) AS communes,
       count(DISTINCT atome) AS atomes,
       count(DISTINCT canton_id) AS cantons
FROM   c68_lien
WHERE  commune_vivante AND atome IS NOT NULL
  AND  canton_connu AND n_atomes = 1;

\echo ''
\echo '-- 3 bis. la même chose, croisée avec la confiance de lecture'
SELECT accord,
       count(*)                                                  AS lignes,
       count(*) FILTER (WHERE commune_vivante AND atome IS NOT NULL
                          AND canton_connu)                      AS resolues,
       round(100.0 * count(*) FILTER (WHERE commune_vivante
                                        AND atome IS NOT NULL
                                        AND canton_connu) / count(*), 1) AS pct
FROM   c68_lien
GROUP  BY accord
ORDER  BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 4. Ce qui ne se résout pas — nommé, pas seulement compté
--
-- Un compteur d'échecs sans exemples n'est pas exploitable : on ne sait pas
-- s'il s'agit d'une classe ou d'une poussière.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 4a. cantons cités par 1968 mais inconnus de la nomenclature'
SELECT canton_id,
       count(*)                    AS lignes,
       min(nom)                    AS un_exemple_de_commune
FROM   c68_lien
WHERE  NOT canton_connu
GROUP  BY canton_id
ORDER  BY lignes DESC
LIMIT  25;

\echo ''
\echo '   ... et leur nombre total :'
SELECT count(DISTINCT canton_id) AS cantons_inconnus,
       count(*)                  AS lignes_concernees
FROM   c68_lien WHERE NOT canton_connu;

\echo ''
\echo '-- 4b. communes que cm_commune ne connaît pas vivantes en 1968'
SELECT dep, count(*) AS lignes, min(insee) AS exemple_code, min(nom) AS exemple_nom
FROM   c68_lien
WHERE  NOT commune_vivante
GROUP  BY dep
ORDER  BY lignes DESC
LIMIT  20;

\echo ''
\echo '-- 4c. communes vivantes mais sans atome porteur'
SELECT count(*) AS lignes, count(DISTINCT insee) AS communes
FROM   c68_lien
WHERE  commune_vivante AND atome IS NULL;

\echo ''
\echo '-- 4 bis. lignes parasites repérées par codes_orphelins.py'
\echo '   (la commune est déjà lue ailleurs sous son bon code)'
SELECT count(*)                                        AS lignes,
       count(*) FILTER (WHERE s.accord = 'accord')     AS dont_trois_lectures_accordees
FROM   c68_src s WHERE s.doublon_probable = 'oui';

\echo ''
\echo '   La seconde colonne est le fait notable : les TROIS lectures'
\echo '   s''accordent sur un code faux, et seul le nom le révèle. Un accord'
\echo '   ne garantit pas la justesse — même image, même moteur, erreurs'
\echo '   corrélées.'

\echo ''
\echo '-- 4d. codes portés par PLUSIEURS atomes — à écarter, pas à trancher'
\echo '   (un LEFT JOIN nu sur cm_atome les aurait dupliqués en silence)'
SELECT count(*) AS lignes, count(DISTINCT insee) AS communes
FROM   c68_lien WHERE n_atomes > 1;

\echo ''
\echo '   vérification que le dépôt n''a pas été dupliqué par la jointure :'
SELECT (SELECT count(*) FROM c68_src)  AS lignes_deposees,
       (SELECT count(*) FROM c68_lien) AS lignes_resolues,
       CASE WHEN (SELECT count(*) FROM c68_src) = (SELECT count(*) FROM c68_lien)
            THEN 'identiques — pas de duplication'
            ELSE 'DIVERGENCE : la résolution a changé le nombre de lignes'
       END AS verdict;

-- ---------------------------------------------------------------------------
-- 5. Ce que 1968 apporterait vraiment
--
-- La question qui décide de la suite : combien d'atomes recevraient un
-- rattachement cantonal qu'ils n'ont PAS aujourd'hui à cette date ? Si la
-- réponse est « presque tous », le jalon vaut la peine d'être posé. Si des
-- rattachements existent déjà en 1968, il y a conflit et il faut le savoir
-- AVANT d'écrire.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 5. couverture actuelle de la date, et apport'
SELECT
  (SELECT count(DISTINCT m.atom_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'date_1968'::date)
                                                        AS atomes_deja_rattaches_1968,
  (SELECT count(DISTINCT atome) FROM c68_lien
    WHERE atome IS NOT NULL AND canton_connu AND commune_vivante)
                                                        AS atomes_que_1968_pourrait_rattacher;

-- DEUX SORTES DE RATTACHEMENTS EXISTANTS, à ne pas confondre.
--
-- Au premier passage, la date était vide et tout conflit aurait signifié que
-- 1968 contredit une autre source. Au REJEU, l'écrasante majorité vient de
-- `59` lui-même, qui a posé au tour précédent — et le compter comme un conflit
-- ferait croire à un problème là où il n'y a qu'une chaîne rejouée.
--
-- On distingue donc ce que NOUS avons posé (tracé dans `c68_trace`) de ce
-- qu'un tiers a posé, qui seul mérite le nom de conflit.
\echo ''
\echo '-- 5 bis. rattachements cantonaux déjà présents à cette date'
SELECT count(*) FILTER (WHERE t.cle IS NOT NULL)  AS poses_par_59_au_tour_precedent,
       count(*) FILTER (WHERE t.cle IS NULL)      AS poses_par_un_tiers
FROM   c68_lien l
JOIN   membership m ON m.atom_id = l.atome AND m.niveau = 'canton'
                   AND daterange(m.valid_from, m.valid_to, '[)') @> :'date_1968'::date
LEFT   JOIN c68_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
WHERE  l.atome IS NOT NULL;

\echo ''
\echo '   La colonne « tiers » est celle qui compte : recensements.sql § 60 y'
\echo '   apparaît, et 59 laissera ces atomes en place plutôt que de les'
\echo '   écraser. Un chiffre inattendu ailleurs signalerait une vraie'
\echo '   contradiction entre sources.';

-- ---------------------------------------------------------------------------
-- 6. Le contrôle qui n'est pas circulaire
--
-- Tout ce qui précède mesure 1968 contre des tables construites par ce dépôt.
-- Le seul rapprochement qui ne doive rien à notre chaîne : les cantons que
-- 1968 attribue à une commune sont-ils ceux que le COG DE 1999 lui attribue,
-- pour les communes dont le canton n'a pas bougé ?
--
-- Ce n'est PAS une recette — la composition a pu changer entre 1968 et 1999,
-- et c'est même l'hypothèse par défaut. C'est une MESURE DE DISTANCE : un
-- accord élevé rend l'extension plausible pour ces départements, un accord
-- faible l'interdit. Aucune conclusion ne doit être tirée d'un cas isolé.
-- ---------------------------------------------------------------------------
-- `cog_rat` vient de recensements.sql § 23. Si elle manque, la section 6 est sautée
-- proprement : elle est INDICATIVE, et son absence ne doit pas faire échouer
-- un diagnostic dont tout le reste est valable. `ON_ERROR_STOP` étant actif,
-- il faut tester avant d'exécuter, pas rattraper après.
SELECT to_regclass('histgis.cog_rat') IS NULL AS sauter_6 \gset

\if :sauter_6
\echo ''
\echo '-- 6. SAUTÉE : cog_rat absente. Jouer sql/recensements.sql § 23 pour l''obtenir.'
\else

\echo ''
\echo '-- 6. distance entre le canton de 1968 et celui de 1999 (INDICATIF)'
SELECT count(*)                                              AS communes_comparables,
       count(*) FILTER (WHERE l.canton_id = r99.canton_cog)  AS meme_canton,
       round(100.0 * count(*) FILTER (WHERE l.canton_id = r99.canton_cog)
             / nullif(count(*), 0), 1)                       AS pct_accord
FROM   c68_lien l
JOIN   (SELECT DISTINCT code, canton_cog FROM cog_rat WHERE annee = 1999) r99
       ON r99.code = l.insee
WHERE  l.accord <> 'canton_conteste';

\echo ''
\echo '-- 6 bis. le même accord, par département — c''est là que ça se décide'
SELECT l.dep,
       count(*)                                              AS communes,
       count(*) FILTER (WHERE l.canton_id = r99.canton_cog)  AS meme_canton,
       round(100.0 * count(*) FILTER (WHERE l.canton_id = r99.canton_cog)
             / nullif(count(*), 0), 1)                       AS pct
FROM   c68_lien l
JOIN   (SELECT DISTINCT code, canton_cog FROM cog_rat WHERE annee = 1999) r99
       ON r99.code = l.insee
WHERE  l.accord <> 'canton_conteste'
GROUP  BY l.dep
ORDER  BY pct
LIMIT  25;

\endif

\echo ''
\echo '============================================================'
\echo ' Rien n''a été écrit dans atom ni membership.'
\echo ' Noter ces chiffres dans JOURNAL.md avant d''écrire 59.'
\echo '============================================================'
-- fin du § 58
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 59 — ancien 59_cog1968_membership.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e59
-- ============================================================================
-- histgis — recensements.sql § 59 : le jalon de 1968 entre dans le modèle
--
--   psql -d histgis -1 -v etape=59 -f sql/recensements.sql
--
-- Premier fichier à poser des rattachements cantonaux DANS le trou 1943-1999.
-- À lancer en une seule transaction : il écrit dans `atom` et `membership`.
--
-- LES BORNES, ET POURQUOI ELLES SONT SI COURTES
-- =============================================
--   [1968-01-01, 1969-01-01)
--
-- Un recensement dit un ÉTAT à une DATE ; il ne dit pas une durée. Étendre ce
-- rattachement jusqu'au COG de 1999 ferait répondre `snapshot` sur trente ans
-- d'un coup — et supposerait une stabilité cantonale que rien n'établit. Le
-- registre cantonal consolidé compte 48 démembrements postérieurs à 1986 ; la
-- composition BOUGE dans l'intervalle.
--
-- L'accord de 88,3 % entre 1968 et 1999 (§ 6 de `58`) ne suffit pas : il tombe
-- à 54 % dans le Val-de-Marne, 57 % dans les Bouches-du-Rhône, 58 % dans les
-- Hauts-de-Seine. Une borne large y poserait des rattachements faux qu'AUCUNE
-- recette interne ne saurait distinguer des vrais — c'est exactement ce que
-- l'affaire de l'Ain a coûté (§ 51), et la raison pour laquelle `24` préfère
-- ne rien renvoyer plutôt qu'un canton faux.
--
-- L'extension, département par département et sur pièces, sera un fichier 60.
--
-- MARQUER PLUTÔT QU'EXCLURE — et les deux cas où c'est impossible
-- ===============================================================
-- Décision du 22 août 2026 : tout ce qui PEUT être posé l'est, avec sa qualité
-- inscrite dans `c68_qualite`. C'est la règle du dépôt — on signale, on ne
-- supprime pas — appliquée au chargement lui-même.
--
-- Deux classes échappent à cette règle pour une raison structurelle, non par
-- prudence :
--
--   * CANTON INCONNU (512 lignes, 361 codes). Un `membership` exige un
--     `unit_id` existant. Les poser demanderait de créer 361 unités cantonales
--     dont la moyenne de citation est 1,4 — c'est-à-dire, en écrasante
--     majorité, des codes mal lus. Marquer reviendrait à inventer des cantons.
--     EXCEPTION NOTABLE : `5740` en Moselle, cité 16 fois autour d'Alsting.
--     Un canton cité seize fois n'est pas une coquille ; il est signalé au § 5
--     pour être tranché sur pièces, pas créé ici.
--
--   * SANS ATOME ou COMMUNE NON VIVANTE (~520 lignes). Il n'y a rien à quoi
--     rattacher.
--
-- Ces deux classes restent entières dans `c68_lien`, et le § 5 les compte.
--
-- LES FRACTIONS CANTONALES
-- ========================
-- `membership_non_chevauchant` interdit à un atome d'appartenir à deux cantons
-- au même instant. Les 275 communes multicantonales (559 lignes) reçoivent
-- donc un atome par canton, `<atome>#<canton>`, marqué `fraction`. C'est le
-- mécanisme de `24` § 4, avec sa limite connue : le territoire sera compté
-- autant de fois qu'il y a de fractions, en attendant ANR-COMMUNES.
--
-- REJOUABLE
-- =========
-- Tout ce qui est écrit est tracé dans `c68_trace`, et la section 1 défait le
-- passage précédent AVANT de juger quoi que ce soit. La leçon de `55` : un
-- fichier qui vérifie que la place est libre avant d'avoir retiré sa propre
-- trace refuse de tourner deux fois.
--
-- Prérequis : sql/recensements.sql § 58 (c68_lien).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set jalon_debut '1968-01-01'
\set jalon_fin   '1969-01-01'

\echo ''
\echo '============================================================'
\echo ' COG 1968 — pose du jalon cantonal'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.c68_lien') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 58 d''abord.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS c68_trace (
    quoi text NOT NULL,          -- 'membership' | 'atom'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
--
-- L'ordre compte : les membership d'abord (ils référencent les atomes), les
-- atomes ensuite. Et cette section s'exécute même si rien n'a été posé.
-- ---------------------------------------------------------------------------
DELETE FROM membership m
 USING c68_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

DELETE FROM atom a
 USING c68_trace t
 WHERE t.quoi = 'atom' AND t.cle = a.atom_id;

TRUNCATE c68_trace;

\echo ''
\echo '-- 1. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 2. Ce qui est posable, et avec quelle qualité
--
-- La qualité n'est PAS une opinion : chaque valeur correspond à un fait
-- vérifiable, mesuré par `58`.
-- ---------------------------------------------------------------------------
-- ---------------------------------------------------------------------------
-- LES CANTONS DÉLÉGUÉS À UN AUTRE FICHIER
--
-- Certains cantons ne viennent pas du recensement seul : ils ont demandé une
-- source publiée et un contrôle commune par commune. `5740` (Forbach-II,
-- D. 8.8.1967 - D. 24.12.1984) est posé par `recensements.sql § 60`, qui
-- confronte ses seize communes à la composition publiée et REFUSE d'écrire si
-- une seule manque.
--
-- POURQUOI UNE LISTE EXPLICITE PLUTÔT QU'UN ORDRE D'EXÉCUTION.
--
-- Le § 3 bis écarte déjà ce qui est physiquement posé. Mais cela ne suffit pas :
-- si `60` n'a pas encore tourné — première installation, ou base reconstruite —
-- `59` pose ces seize communes LUI-MÊME, sans le contrôle des 16/16, et `60`
-- échouera ensuite sur la contrainte. Le résultat dépendrait alors de l'ordre
-- dans lequel on a joué les fichiers, ce qui est précisément ce qu'une chaîne
-- rejouable ne doit pas tolérer.
--
-- La liste ci-dessous est donc la déclaration : *ce canton n'est pas à moi*.
-- Elle vaut quel que soit l'état de la base.
DROP TABLE IF EXISTS c68_delegue;
CREATE TABLE c68_delegue (canton_id text PRIMARY KEY, pose_par text, motif text);
INSERT INTO c68_delegue VALUES
  ('5740', '60_canton_forbach2.sql',
   'Forbach-II : absent de TRF-GIS (1940) et du COG (1999), '
   'composition vérifiée sur source publiée');

\echo ''
\echo '-- 2 ter. cantons délégués à un autre fichier — non posés ici'
SELECT d.canton_id, d.pose_par,
       (SELECT count(*) FROM c68_lien l WHERE l.canton_id = d.canton_id) AS lignes
FROM   c68_delegue d;

\echo ''
\echo '   Si ces lignes ne sont pas en base après la chaîne complète,'
\echo '   c''est que le fichier délégué n''a pas été joué.'

DROP TABLE IF EXISTS c68_pose;
CREATE TABLE c68_pose AS
WITH posable AS (
    SELECT l.*,
           count(*) OVER (PARTITION BY l.insee) AS n_cantons
    FROM   c68_lien l
    WHERE  l.commune_vivante
      AND  l.atome IS NOT NULL
      AND  l.canton_connu
      AND  NOT EXISTS (SELECT 1 FROM c68_delegue d
                        WHERE d.canton_id = l.canton_id)
)
SELECT p.insee,
       p.nom,
       p.dep,
       p.canton_id,
       p.atome                                     AS atome_commune,
       p.n_cantons,
       p.n_atomes,
       p.accord,
       p.canton_autre,
       -- l'atome effectivement rattaché : la commune entière, ou sa fraction
       CASE WHEN p.n_cantons > 1
            THEN p.atome || '#' || p.canton_id
            ELSE p.atome
       END                                         AS atome_final,
       p.n_cantons > 1                             AS est_fraction,
       -- LA QUALITÉ, par ordre de gravité décroissante
       CASE
         WHEN p.n_atomes > 1            THEN 'atome_ambigu'
         WHEN p.accord = 'canton_conteste' THEN 'canton_conteste'
         WHEN p.accord IN ('psm6', 'psm4') THEN 'lecture_unique'
         ELSE 'ferme'
       END                                         AS qualite
FROM   posable p;

CREATE INDEX c68_pose_atome_idx ON c68_pose (atome_final);

\echo ''
\echo '-- 2. ce qui va être posé, par qualité'
SELECT qualite,
       count(*)                                  AS lignes,
       count(DISTINCT insee)                     AS communes,
       count(*) FILTER (WHERE est_fraction)      AS dont_fractions
FROM   c68_pose
GROUP  BY qualite
ORDER  BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 2 bis. LES ATOMES PARTAGÉS PAR PLUSIEURS COMMUNES DE 1968
--
-- `cm_atome` fait passer une commune disparue par son successeur. Deux
-- communes distinctes en 1968, fusionnées depuis, se résolvent donc au MÊME
-- atome — et si leurs cantons diffèrent, `membership_non_chevauchant` refuse
-- le second rattachement.
--
-- Ce n'est ni une erreur de lecture ni un défaut du modèle : c'est la
-- conséquence exacte du choix, posé par `20`, de faire porter la période
-- moderne par un continuum d'atomes 1870-2012. L'atome est la maille du
-- territoire, pas de la personne juridique.
--
-- ON ÉCARTE, ET ON COMPTE. Marquer ne peut pas s'appliquer ici : la contrainte
-- est structurelle, pas prudentielle. Poser l'un des deux au hasard donnerait
-- un canton faux à un territoire, sans trace ; les poser tous deux est
-- interdit par la base elle-même.
--
-- Le remède propre — un atome par commune de 1968 — suppose de découper le
-- territoire de l'atome moderne entre ses composantes de 1968, ce qui demande
-- une géométrie que nous n'avons pas. Même limite, même attente
-- qu'ANR-COMMUNES.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c68_atome_partage;
CREATE TABLE c68_atome_partage AS
SELECT atome_final,
       count(*)                        AS n_lignes,
       count(DISTINCT insee)           AS n_communes,
       count(DISTINCT canton_id)       AS n_cantons,
       string_agg(DISTINCT insee, ',' ORDER BY insee)      AS communes,
       string_agg(DISTINCT canton_id, ',' ORDER BY canton_id) AS cantons
FROM   c68_pose
GROUP  BY atome_final
HAVING count(*) > 1;

\echo ''
\echo '-- 2 bis. atomes visés par plusieurs lignes — écartés, cf. en-tête § 2 bis'
SELECT count(*)               AS atomes_partages,
       sum(n_lignes)          AS lignes_ecartees,
       sum(n_communes)        AS communes_concernees,
       count(*) FILTER (WHERE n_cantons = 1) AS dont_meme_canton
FROM   c68_atome_partage;

\echo ''
\echo '   dix exemples :'
SELECT atome_final, communes, cantons FROM c68_atome_partage
ORDER BY n_lignes DESC, atome_final LIMIT 10;

-- Ceux dont TOUTES les lignes désignent le même canton ne posent aucun
-- problème de fond : une seule ligne suffit à porter l'information, et
-- l'écarter perdrait un rattachement juste. On en garde une.
DELETE FROM c68_pose p
 USING c68_atome_partage x
 WHERE p.atome_final = x.atome_final
   AND x.n_cantons > 1;

-- Ceux dont TOUTES les lignes désignent le même canton ne posent aucun
-- problème de fond : une seule ligne suffit à porter l'information, et
-- l'écarter perdrait un rattachement juste. On en garde une.
--
-- LE TRI PAR `insee` NE SUFFIT PAS. Deux lignes peuvent porter le MÊME code et
-- le même canton — cas produit par `codes_orphelins.py` quand deux lectures
-- orphelines sont corrigées vers la même commune. `min(insee)` ne les
-- départage alors pas, et la contrainte d'exclusion refuse l'insertion sur un
-- message qui ne dit pas laquelle des 30 000 lignes est en cause.
--
-- On déduplique donc sur le COUPLE (atome, canton), par `ctid` — l'identité
-- physique de la ligne, seule chose qui distingue deux doublons exacts.
DELETE FROM c68_pose p
 USING c68_atome_partage x
 WHERE p.atome_final = x.atome_final
   AND x.n_cantons = 1
   AND p.ctid <> (SELECT min(q.ctid) FROM c68_pose q
                   WHERE q.atome_final = x.atome_final);

-- garde-fou : après ce ménage, plus aucun doublon ne doit subsister, sans quoi
-- l'insertion en bloc échouerait sur un message qui ne dirait pas laquelle des
-- 30 000 lignes est en cause.
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atome_final) INTO n, ex
      FROM (SELECT atome_final FROM c68_pose
             GROUP BY atome_final HAVING count(*) > 1) x;
    IF n > 0 THEN
        RAISE EXCEPTION 'GARDE-FOU : % atomes finaux encore en double (ex. %).', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 3. Les atomes-fraction
--
-- Créés seulement s'ils n'existent pas déjà : `24` a pu en poser pour
-- 1999-2012 sous le même identifiant, et l'atome est alors réutilisé.
-- ---------------------------------------------------------------------------
WITH nouveau AS (
    SELECT DISTINCT p.atome_final, a.cassini, a.com_act, a.insee_geofla
    FROM   c68_pose p
    JOIN   atom a ON a.atom_id = p.atome_commune
    WHERE  p.est_fraction
      AND  NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = p.atome_final)
),
ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT atome_final, cassini, true, com_act, insee_geofla FROM nouveau
    RETURNING atom_id
)
INSERT INTO c68_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

\echo ''
\echo '-- 3. atomes-fraction créés'
SELECT count(*) AS crees FROM c68_trace WHERE quoi = 'atom';

-- ---------------------------------------------------------------------------
-- 4. Les rattachements
-- ---------------------------------------------------------------------------
-- LES ATOMES DÉJÀ RATTACHÉS PAR UN AUTRE FICHIER SONT LAISSÉS EN PLACE.
--
-- `59` défait SA trace (§ 1), jamais celle des autres. Or `60_canton_forbach2`
-- pose seize rattachements sur le canton 5740 et les trace dans `c60_trace`.
--
-- Le piège est circulaire : en CRÉANT l'unité 5740, `60` la rend connue de
-- `unit` — donc `58` cesse de la ranger parmi les cantons inconnus, donc `59`
-- veut poser ces seize communes à son tour, et `membership_non_chevauchant`
-- refuse. **Un fichier qui enrichit la nomenclature change ce que le fichier
-- précédent croit devoir faire**, et l'erreur ne survient qu'au second rejeu de
-- la chaîne, quand tout paraît stable.
--
-- On écarte donc ce qui est déjà posé, et on le compte. Plus sûr qu'un ordre
-- d'exécution imposé : un ordre se perd, un garde-fou reste.
DROP TABLE IF EXISTS c68_deja_pris;
CREATE TABLE c68_deja_pris AS
SELECT p.insee, p.canton_id, p.atome_final, m.unit_id AS pose_par_ailleurs
FROM   c68_pose p
JOIN   membership m ON m.atom_id = p.atome_final AND m.niveau = 'canton'
                   AND daterange(m.valid_from, m.valid_to, '[)')
                       @> :'jalon_debut'::date;

\echo ''
\echo '-- 3 bis. atomes déjà rattachés par un autre fichier — laissés en place'
SELECT pose_par_ailleurs AS canton, count(*) AS lignes, min(insee) AS un_exemple
FROM   c68_deja_pris GROUP BY 1 ORDER BY lignes DESC LIMIT 10;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atome_final, p.canton_id, 'canton',
           :'jalon_debut'::date, :'jalon_fin'::date
    FROM   c68_pose p
    WHERE  NOT EXISTS (SELECT 1 FROM c68_deja_pris d
                        WHERE d.atome_final = p.atome_final)
    RETURNING membership_id, atom_id
)
INSERT INTO c68_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 4. rattachements posés'
SELECT count(*) AS membership FROM c68_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 5. La qualité, attachée à chaque rattachement
--
-- Le modèle n'a pas de colonne de qualité sur `membership`, et lui en ajouter
-- une pour un seul jalon serait payer très cher. Une table à côté suffit, et
-- se lit par jointure.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c68_qualite;
CREATE TABLE c68_qualite AS
SELECT m.membership_id,
       p.insee,
       p.canton_id,
       p.qualite,
       p.accord,
       p.canton_autre,          -- la lecture cantonale écartée, si contestée
       p.n_atomes
FROM   membership m
JOIN   c68_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
JOIN   c68_pose  p ON p.atome_final = m.atom_id;

CREATE INDEX c68_qualite_m_idx ON c68_qualite (membership_id);
CREATE INDEX c68_qualite_q_idx ON c68_qualite (qualite);

\echo ''
\echo '-- 5. ce qui N''A PAS été posé, et pourquoi'
SELECT CASE
         WHEN NOT commune_vivante THEN 'commune inconnue de cm_commune en 1968'
         WHEN atome IS NULL       THEN 'commune vivante mais sans atome'
         WHEN NOT canton_connu    THEN 'canton absent de la nomenclature'
       END                                   AS motif,
       count(*)                              AS lignes,
       count(DISTINCT insee)                 AS communes
FROM   c68_lien
WHERE  NOT (commune_vivante AND atome IS NOT NULL AND canton_connu)
GROUP  BY motif
ORDER  BY lignes DESC;

\echo ''
\echo '   plus les lignes écartées faute d''atome propre (§ 2 bis) :'
SELECT sum(n_lignes) FILTER (WHERE n_cantons > 1) AS cantons_divergents,
       sum(n_lignes - 1) FILTER (WHERE n_cantons = 1) AS doublons_meme_canton
FROM   c68_atome_partage;

\echo ''
\echo '   les cantons inconnus cités 5 fois ou plus — candidats CRÉATION,'
\echo '   à trancher sur pièces et non à créer ici :'
SELECT canton_id, count(*) AS lignes, min(dep) AS dep, min(nom) AS exemple
FROM   c68_lien WHERE NOT canton_connu
GROUP  BY canton_id HAVING count(*) >= 5
ORDER  BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 6. Recette
--
-- Ce qui est vérifié ici ne doit rien à `c68_pose` : on interroge le MODÈLE,
-- pas la table qui a servi à le remplir. Une recette qui relit sa propre
-- source ne vérifie que la copie.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. recette, lue depuis le modèle'
SELECT
  (SELECT count(DISTINCT m.atom_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'jalon_debut'::date)
                                                       AS atomes_rattaches_1968,
  (SELECT count(DISTINCT m.unit_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'jalon_debut'::date)
                                                       AS cantons_peuples_1968,
  (SELECT count(*) FROM membership m
    WHERE m.niveau = 'canton' AND m.valid_from = :'jalon_debut'::date
      AND m.valid_to = :'jalon_fin'::date)             AS lignes_du_jalon;

\echo ''
\echo '   le jalon n''a-t-il rien débordé ? (aucun rattachement hors 1968)'
SELECT count(*) AS hors_bornes
FROM   membership m
JOIN   c68_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
WHERE  m.valid_from <> :'jalon_debut'::date OR m.valid_to <> :'jalon_fin'::date;

\echo ''
\echo '   snapshot(1967-12-31) doit rester VIDE : le jalon ne déborde pas en amont'
SELECT count(DISTINCT m.atom_id) AS atomes_au_31_12_1967
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  daterange(m.valid_from, m.valid_to, '[)') @> '1967-12-31'::date;

\echo ''
\echo '   part de rattachements de qualité `ferme` :'
SELECT qualite, count(*) AS n,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   c68_qualite GROUP BY qualite ORDER BY n DESC;

\echo ''
\echo '   les cantons délégués sont-ils en base ? (sinon, le fichier manque)'
SELECT d.canton_id, d.pose_par,
       (SELECT count(*) FROM membership m
         WHERE m.unit_id = d.canton_id AND m.niveau = 'canton'
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> :'jalon_debut'::date)                     AS en_base,
       (SELECT count(*) FROM c68_lien l
         WHERE l.canton_id = d.canton_id
           AND l.commune_vivante AND l.atome IS NOT NULL)   AS attendu
FROM   c68_delegue d;

\echo ''
\echo '   `en_base` à 0 signifie que le fichier délégué n''a pas été joué :'
\echo '   ces communes sont alors ABSENTES du jalon, et non mal rattachées.'

\echo ''
\echo '============================================================'
\echo ' Jalon posé sur [1968-01-01, 1969-01-01) et sur cette année SEULE.'
\echo ' Toute extension est une décision distincte, à prendre sur pièces,'
\echo ' département par département — ce sera 60.'
\echo '============================================================'
-- fin du § 59
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 60 — ancien 60_canton_forbach2.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e60
-- ============================================================================
-- histgis — recensements.sql § 60 : un canton que la nomenclature ignore
--
--   psql -d histgis -1 -v etape=60 -f sql/recensements.sql
--
-- LE CAS
-- ======
-- Le recensement de 1968 rattache seize communes de Moselle à un canton `5740`
-- que `unit` ne connaît pas. Ce n'était pas une erreur de lecture.
--
--   Décret du 8 août 1967 — dédoublement du canton de Forbach en Forbach-I et
--   Forbach-II. Le même décret crée Florange, Freyming, Montigny-lès-Metz,
--   Rombas, Woippy et Basse-Yutz : la Moselle passe de 36 à 42 cantons.
--
--   Décret du 24 décembre 1984 — Forbach-I et Forbach-II DISPARAISSENT,
--   redivisés en Forbach, Stiring-Wendel et Behren-lès-Forbach.
--
-- Forbach-II n'existe donc ni en 1940 (TRF-GIS) ni en 1999 (COG) : les deux
-- seules sources dont `unit` est faite. **Il est invisible par construction**,
-- et le serait resté sans le recensement.
--
-- LA VÉRIFICATION, ET CE QU'ELLE VAUT
-- ===================================
-- Wikipédia donne la composition de Forbach-II : Alsting, Bousbach, Cocheren,
-- Diebling, Etzling, Farschviller, Folkling, Kerbach, Merlebach, Metzing,
-- Morsbach, Nousseviller-Saint-Nabor, Rosbruck, Spicheren, Théding, Tenteling.
-- **Seize communes, et notre lecture porte exactement les seize.**
--
--   <https://fr.wikipedia.org/wiki/Canton_de_Forbach-II>   (CC BY-SA)
--   <https://fr.wikipedia.org/wiki/Liste_des_cantons_de_la_Moselle>
--
-- C'est une concordance avec une source INDÉPENDANTE de notre chaîne — ni
-- TRF-GIS, ni le COG, ni l'OCR. La section 3 la rejoue et ÉCHOUE si la
-- composition lue s'écarte de celle-ci : le contrôle n'est pas dans un
-- commentaire, il est dans le fichier.
--
-- POURQUOI CE CANTON ET PAS LES TROIS AUTRES
-- ==========================================
-- `59` signalait quatre cantons inconnus cités au moins cinq fois. Les trois
-- autres sont des erreurs de lecture du chiffre des DIZAINES, conformes à la
-- table de confusion mesurée le 22 août (« 5 lu pour 3 » 350 fois, « 8 lu pour
-- 3 » 175 fois) :
--
--     1454 -> 1434 Troarn            Amfreville, Escoville, Vimont, Giberville
--                                    s'imbriquent dans Bavent, Bréville, Argences
--     8051 -> 8031 Nouvion           Agenvillers, Gapennes voisines de Domvast
--     5181 -> 5131 Ville-en-Tardenois  Faverolles-et-Coëmy voisine de Branscourt
--
-- Deux preuves les distinguent de Forbach-II :
--   * l'annexe VII de Gaudillère ne signale AUCUNE création dans le Calvados
--     rural, la Somme ou la Marne entre 1954 et 1968 — seulement Caen-N. et
--     Caen-S., qui sont urbains ;
--   * `5181` répartit ses cinq communes sur TROIS arrondissements. Un canton
--     ne chevauche pas trois arrondissements.
--
-- Un test que j'avais cru décisif ne l'était pas : mesurer le chevauchement
-- entre le canton fantôme et son voisin par substitution. Il est nul dans les
-- deux hypothèses — une commune mal lue quitte le vrai canton pour le faux —
-- et ne pouvait donc rien départager. C'est la géographie qui tranche.
--
-- Prérequis : sql/recensements.sql § 59.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set jalon_debut '1968-01-01'
\set jalon_fin   '1969-01-01'
\set canton      '5740'

\echo ''
\echo '============================================================'
\echo ' Canton 5740 — Forbach-II (D. 8.8.1967 - D. 24.12.1984)'
\echo '============================================================'

DO $$
BEGIN
    IF to_regclass('histgis.c68_lien') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/58 puis sql/59.';
    END IF;

    -- LE GARDE-FOU SYMÉTRIQUE. `59` déclare 5740 dans `c68_delegue` et ne le
    -- pose donc pas. Si cette déclaration disparaissait — refonte de `59`,
    -- copie d'une ancienne version — les DEUX fichiers poseraient le canton et
    -- `membership_non_chevauchant` refuserait, sur un message qui ne dirait pas
    -- pourquoi.
    --
    -- Une délégation n'existe que si les deux côtés la connaissent. On vérifie
    -- donc ici que l'autre côté la connaît toujours.
    IF to_regclass('histgis.c68_delegue') IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM c68_delegue WHERE canton_id = '5740') THEN
        RAISE EXCEPTION
          'INCOHÉRENCE : le canton 5740 n''est pas déclaré dans `c68_delegue`. '
          '`59` va donc le poser lui-même, et ce fichier ferait doublon. '
          'Rétablir la ligne dans sql/recensements.sql § 59.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent, avant tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS c60_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m USING c60_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit u USING c60_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE c60_trace;

-- ---------------------------------------------------------------------------
-- 2. La composition lue
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c60_forbach2;
CREATE TABLE c60_forbach2 AS
SELECT l.insee, l.nom, l.atome, l.accord, l.n_atomes
FROM   c68_lien l
WHERE  l.canton_id = :'canton'
  AND  l.commune_vivante
  AND  l.atome IS NOT NULL;

\echo ''
\echo '-- 2. composition lue par le recensement'
SELECT insee, nom, accord FROM c60_forbach2 ORDER BY insee;

-- ---------------------------------------------------------------------------
-- 3. LE CONTRÔLE — la composition de Wikipédia, écrite ici et confrontée
--
-- On compare sur le CODE INSEE, pas sur le nom : le nom vient de l'OCR et
-- comparer l'OCR à lui-même ne prouverait rien.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c60_attendu;
CREATE TABLE c60_attendu (insee char(5) PRIMARY KEY, nom text);
INSERT INTO c60_attendu (insee, nom) VALUES
  ('57013', 'Alsting'),      ('57101', 'Bousbach'),
  ('57144', 'Cocheren'),     ('57176', 'Diebling'),
  ('57202', 'Etzling'),      ('57208', 'Farschviller'),
  ('57222', 'Folkling'),     ('57360', 'Kerbach'),
  ('57458', 'Merlebach'),    ('57466', 'Metzing'),
  ('57484', 'Morsbach'),     ('57514', 'Nousseviller-Saint-Nabor'),
  ('57596', 'Rosbruck'),     ('57659', 'Spicheren'),
  ('57665', 'Tenteling'),    ('57669', 'Théding');

\echo ''
\echo '-- 3. confrontation à la composition publiée (Wikipédia, CC BY-SA)'
SELECT
  (SELECT count(*) FROM c60_attendu)                              AS attendu,
  (SELECT count(*) FROM c60_forbach2)                             AS lu,
  (SELECT count(*) FROM c60_attendu a
     JOIN c68_lien l ON l.insee = a.insee AND l.canton_id = :'canton')
                                                                  AS concordants,
  (SELECT count(*) FROM c60_attendu a
    WHERE NOT EXISTS (SELECT 1 FROM c68_lien l
                       WHERE l.insee = a.insee AND l.canton_id = :'canton'))
                                                                  AS manquants;

DO $$
DECLARE n_att bigint; n_ok bigint; n_sup bigint;
BEGIN
    SELECT count(*) INTO n_att FROM c60_attendu;
    SELECT count(*) INTO n_ok FROM c60_attendu a
      JOIN c68_lien l ON l.insee = a.insee AND l.canton_id = '5740';
    SELECT count(*) INTO n_sup FROM c68_lien l
     WHERE l.canton_id = '5740'
       AND NOT EXISTS (SELECT 1 FROM c60_attendu a WHERE a.insee = l.insee);

    -- Le contrôle EST le garde-fou. Si la lecture s'écarte de la source
    -- publiée, on n'écrit rien : un canton posé sur une composition qui ne
    -- correspond à aucune source vaut moins que pas de canton du tout.
    IF n_ok <> n_att OR n_sup > 0 THEN
        RAISE EXCEPTION 'CONTRÔLE : % / % communes concordent, % en trop. '
                        'La lecture s''écarte de la composition publiée — '
                        'rien n''est posé.', n_ok, n_att, n_sup;
    END IF;
    RAISE NOTICE 'Contrôle : % communes sur %, aucune en trop.', n_ok, n_att;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Les atomes déjà pris
--
-- `cm_atome` fait passer une commune disparue par son successeur. MERLEBACH
-- (57458) a fusionné avec Freyming en 1971 : elle se résout donc à l'atome de
-- Freyming-Merlebach — que `59` a peut-être déjà rattaché au canton 5741
-- (Freyming) pour la commune 57240.
--
-- `membership_non_chevauchant` refuserait le second rattachement. On repère le
-- cas AVANT d'insérer, et on l'écarte en le nommant : poser Merlebach en
-- écrasant Freyming donnerait un canton faux à un territoire réel.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c60_atome_pris;
CREATE TABLE c60_atome_pris AS
SELECT f.insee, f.nom, f.atome, m.unit_id AS deja_rattache_a
FROM   c60_forbach2 f
JOIN   membership m ON m.atom_id = f.atome AND m.niveau = 'canton'
                   AND daterange(m.valid_from, m.valid_to, '[)')
                       @> :'jalon_debut'::date;

\echo ''
\echo '-- 4. communes dont l''atome est déjà rattaché à cette date'
SELECT * FROM c60_atome_pris;

-- ---------------------------------------------------------------------------
-- 5. L'unité, puis les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    VALUES (:'canton', 'canton', '57', :'canton', NULL, NULL,
            'Forbach-II', false)
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO c60_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT f.atome, :'canton', 'canton',
           :'jalon_debut'::date, :'jalon_fin'::date
    FROM   c60_forbach2 f
    WHERE  f.n_atomes = 1
      AND  NOT EXISTS (SELECT 1 FROM c60_atome_pris p WHERE p.insee = f.insee)
    RETURNING membership_id
)
INSERT INTO c60_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 5. posé'
SELECT quoi, count(*) FROM c60_trace GROUP BY quoi ORDER BY quoi;

-- ---------------------------------------------------------------------------
-- 6. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. recette'
SELECT u.unit_id, u.nom, u.dep,
       (SELECT count(*) FROM membership m
         WHERE m.unit_id = u.unit_id
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> :'jalon_debut'::date)                AS communes_1968
FROM   unit u WHERE u.unit_id = :'canton';

\echo ''
\echo '   le canton ne doit exister QU''en 1968 (bornes du jalon) :'
SELECT min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   membership WHERE unit_id = :'canton';

\echo ''
\echo '============================================================'
\echo ' Forbach-II posé. Le décret du 8.8.1967 en a créé sept autres'
\echo ' en Moselle, et l''annexe VII compte 30 créations 1954-1968 —'
\echo ' surtout urbaines, et souvent disparues avant 1999. Voir 61.'
\echo '============================================================'
-- fin du § 60
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 65 — ancien 65_noms_1954.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e65
-- ============================================================================
-- histgis — recensements.sql § 65 : les noms des communes vivantes en 1954
--
--   cd ~/Téléchargements/projet_carte        <-- le \copy résout depuis ICI
--   psql -d histgis -v etape=65 -f sql/recensements.sql
--
-- LECTURE SEULE. Produit `cog1954/noms_1954.csv`.
--
-- POURQUOI CE FICHIER EXISTE
-- ==========================
-- `essai_troisieme_1954.py` comptait comme « bruit » tout nom lu qui ne
-- s'apparie pas à `build/noms_geofla.csv` — la trame de 2011.
--
-- **C'est faux, et de beaucoup.** Une commune vivante en 1954 puis absorbée
-- depuis n'est pas dans la trame 2011 : elle était donc comptée comme du bruit
-- alors qu'elle est exactement ce que le dépouillement cherche. Le témoin
-- lui-même — la lecture EN SERVICE — affichait 82 bruits sur l'Ariège pour 123
-- justes. Un tel taux sur une chaîne éprouvée n'est pas crédible : c'est le
-- référentiel qui était faux, pas la lecture.
--
-- *C'est la deuxième fois dans la journée qu'un compteur, et non un
-- échantillon, fausse une conclusion.*
--
-- OÙ SONT LES NOMS DE 1954
-- ========================
-- `cm_commune` donne les CODES vivants à une date, sans nom. Deux sources se
-- complètent pour les noms :
--
--   * `geofla_commune` / `noms_geofla` — les communes encore là en 2011 ;
--   * `insee_mvt.libelle_av` — le libellé AVANT mouvement, donc le nom que
--     portait une commune au moment où elle a disparu. C'est le dispositif que
--     `archives/remplaces/composition_decrets.py` utilise déjà, et que `note_1954.md`
--     signale comme « à reprendre tel quel pour 1954 ».
--
-- CE QUE CE RÉFÉRENTIEL NE RÈGLE PAS
-- ==================================
-- Le nom de 1954 n'est pas toujours celui du mouvement : une commune peut avoir
-- changé de nom (mod 10) entre 1954 et sa disparition. On prend le libellé le
-- PLUS ANCIEN connu, qui en est le plus proche — et l'on garde tous les
-- libellés rencontrés plutôt qu'un seul, pour que l'appariement puisse essayer
-- chacun.
--
-- Prérequis : `socle.sql § 06` et `communes.sql § 20`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Le recensement de 1954 a été effectué le 10 mai 1954.
\set date_1954 '1954-05-10'

\echo ''
\echo '============================================================'
\echo ' Communes vivantes au 10 mai 1954 — codes et noms'
\echo '============================================================'

DO $$
BEGIN
    IF to_regclass('histgis.cm_commune') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/communes.sql § 20.';
    END IF;
    IF to_regclass('histgis.insee_mvt') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/socle.sql § 06.';
    END IF;
END $$;

DROP TABLE IF EXISTS n54_commune;
CREATE TABLE n54_commune AS
WITH vivantes AS (
    SELECT DISTINCT code
    FROM   cm_commune
    WHERE  daterange(valid_from, valid_to, '[)') @> :'date_1954'::date
),
-- `noms_geofla` est un CSV du dépôt, pas une table en base : les noms des
-- communes SURVIVANTES seront joints côté Python. Ici on ne cherche que les
-- noms que la base est seule à connaître — ceux des communes disparues.
survivantes AS (
    SELECT v.code,
           coalesce(
             (SELECT m.libelle_ap FROM insee_mvt m
               WHERE m.com_ap = v.code AND m.libelle_ap IS NOT NULL
               ORDER BY m.date_eff LIMIT 1),
             NULL)                              AS nom_apres,
           (SELECT m.libelle_av FROM insee_mvt m
             WHERE m.com_av = v.code AND m.libelle_av IS NOT NULL
             ORDER BY m.date_eff LIMIT 1)       AS nom_avant
    FROM   vivantes v
)
SELECT s.code,
       -- Le libellé AVANT mouvement est le plus proche de 1954 : c'est le nom
       -- que la commune portait quand elle a cessé d'exister, ou d'être citée.
       coalesce(s.nom_avant, s.nom_apres)       AS nom,
       CASE WHEN s.nom_avant IS NOT NULL THEN 'libelle_av'
            WHEN s.nom_apres IS NOT NULL THEN 'libelle_ap'
            ELSE 'sans nom' END                 AS voie
FROM   survivantes s;

CREATE INDEX n54_code_idx ON n54_commune (code);

\echo ''
\echo '-- 1. ce que le référentiel contient'
SELECT count(*)                                    AS communes_1954,
       count(*) FILTER (WHERE nom IS NOT NULL)     AS avec_un_nom,
       count(*) FILTER (WHERE nom IS NULL)         AS sans_nom
FROM   n54_commune;

\echo ''
\echo '-- 2. par voie'
SELECT voie, count(*) FROM n54_commune GROUP BY voie ORDER BY count(*) DESC;

\echo ''
\echo '   Les « sans nom » sont les communes que les mouvements INSEE ne'
\echo '   nomment jamais — celles qui n''ont pas bougé depuis 1943. Leur nom'
\echo '   est dans la trame 2011, que le script Python joindra de son côté.'

\copy (SELECT code, coalesce(nom, '') AS nom, voie FROM n54_commune ORDER BY code) TO 'cog1954/noms_1954.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo 'cog1954/noms_1954.csv écrit.'
\echo ''
\echo 'Relancer ensuite le banc :'
\echo '   python3 archives/essais/essai_troisieme_1954.py --dep 09 --dep 34 --dep 90'
\echo 'Le `bruit` y deviendra interprétable — aujourd''hui il compte comme'
\echo 'fautives les communes disparues entre 1954 et 2011.'
-- fin du § 65
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 66 — ancien 66_cog1954_stage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e66
-- ============================================================================
-- histgis — recensements.sql § 66 : le recensement de 1954 entre en base
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour le \copy
--   psql -d histgis -v etape=66 -f sql/recensements.sql
--
-- Ce fichier N'ÉCRIT NI DANS `atom` NI DANS `membership`. C'est la méthode de
-- `20` et de `58` : mesurer la résolution, la noter, écrire ensuite.
--
-- L'ENJEU : UN SECOND JALON DANS LE TROU 1943-1999
-- =================================================
-- `59` a posé le jalon de 1968 — 32 659 rattachements au 1er janvier 1968.
-- Un seul point sur cinquante-six ans. **1954 en donne un second**, quatorze
-- ans plus tôt, et deux points valent bien plus que deux fois un point : entre
-- eux, la stabilité devient vérifiable au lieu d'être supposée.
--
-- CE QUE 1954 A DE DIFFÉRENT, ET QUI A COÛTÉ 7 576 COMMUNES
-- ==========================================================
-- **Le volume de 1954 n'imprime pas le code INSEE.** La jointure passe par le
-- nom, et c'est là que le dépouillement perdait un quart de ses lignes.
--
-- Deux passes l'ont réglé, sans un seul appel à l'OCR :
--
--   `apparie_noms.py`        26 202 codes, correspondance EXACTE et unique,
--                            après reconstruction des formes du nom
--                            (article postposé, « St » déployé, caractère
--                            parasite initial) ;
--   `confirme_par_canton.py`  3 361 de plus, appariements FLOUS confirmés par
--                            le canton — 97 % des jugeables.
--
-- Soit **29 563 lignes sur 31 400 — 94,1 %**.
--
-- La colonne `appariement` dit d'où vient chaque code, et c'est elle qui
-- distingue un fait d'une conjecture :
--
--     ferme               exact et unique
--     ferme_canton        flou, confirmé par un signal indépendant du nom
--     canton_contredit    le canton dément le nom — NON POSÉ
--     canton_indetermine  commune absente de 1940, ou canton illisible
--     exact_collision     deux lignes visent la même commune
--     aucun               rien trouvé
--
-- LES TROIS CANTONS QUE LA NOMENCLATURE NE PEUT PAS CONNAÎTRE
-- ============================================================
-- TRF-GIS s'arrête en 1940. Trois cantons créés entre 1940 et 1954 lui sont
-- donc invisibles — et l'annexe VII de Gaudillère les nomme :
--
--     1930   Brive-Sud     D. 13.9.1951    7 communes lues
--     4630   Sousceyrac    D. 5.9.1949     4 communes lues
--     0631   Tende         D. 10.9.1951    2 communes lues
--
-- **Les trois portent un numéro en FIN de série** — 1930 quand la Corrèze
-- s'arrête à 1929, 4630 quand le Lot s'arrête à 4629, 0631 quand les
-- Alpes-Maritimes s'arrêtent à 0630. C'est le motif exact de Forbach-II en
-- 1968 (5740 pour une série finissant à 5736), et il vaut confirmation
-- croisée : la source les date, la numérotation les situe.
--
-- Ils sont posés par `recensements.sql § 67`, pas ici.
--
-- CORRECTION DU 28 AOÛT 2026 — « invisibles » était faux
-- -------------------------------------------------------
-- `67` a créé ZÉRO unité : `INSERT 0 0`. Les trois `unit_id` existaient déjà,
-- apportés par `cantons.sql § 24` depuis le COG de 1999. Ils ne sont
-- invisibles qu'à TRF-GIS ; la nomenclature MODERNE les connaît, et le § 4a
-- ci-dessous le disait déjà en ne les listant pas parmi les cantons inconnus.
-- Je ne l'avais pas lu ainsi.
--
-- La conséquence n'est pas nulle : réutiliser `1930` AFFIRME que le Brive-Sud
-- de 1951 est la même unité que le `1930` de 1999, qui s'appelle
-- « Brive-la-Gaillarde-Sud-Est ». `68` § 2 bis confronte les compositions.
--
-- Prérequis : `communes.sql § 20`, `cantons.sql § 24`, et les deux
-- passes d'appariement Python. Lecture seule ; crée ses tables `c54_*`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- Le recensement de 1954 a été effectué le 10 mai 1954.
\set date_1954 '1954-05-10'

\echo ''
\echo '============================================================'
\echo ' COG 1954 — dépôt et résolution'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Le dépôt brut
--
-- Les colonnes suivent l'ORDRE du CSV : `\copy … WITH (HEADER true)` saute
-- l'en-tête sans le lire, et se fie à l'ordre de la table. Une colonne ajoutée
-- en amont casse le chargement sur un message qui ne dit pas laquelle.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_src CASCADE;
-- `dep` est du TEXTE, pas `char(2)` : la **Seine-et-Oise** y porte le code
-- `78O` sur TROIS caractères. Le département a été éclaté en 1968 entre les
-- Yvelines, l'Essonne, les Hauts-de-Seine, la Seine-Saint-Denis, le
-- Val-de-Marne et le Val-d'Oise, et le dépôt le distingue ainsi du 78 actuel.
-- 576 lignes sont concernées — cf. § 4d.
CREATE TABLE c54_src (
    page            text,
    dep             text,
    dep_nom         text,
    arr             text,
    canton          text,      -- numéro dans le département, 1 ou 2 chiffres
    commune         text,      -- le nom LU, avec ses défauts d'OCR
    pop_1954        text,
    ligne_brute     text,
    entete_heritee  text,
    dep_avant       text,
    insee           text,      -- posé par apparie_noms / confirme_par_canton
    appariement     text,
    insee_propose   text       -- proposition non retenue, conservée
);

\copy c54_src FROM 'cog1954/communes_1954_redecoupe.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 1. dépôt'
SELECT count(*)                                    AS lignes,
       count(*) FILTER (WHERE insee <> '')         AS avec_code,
       count(DISTINCT nullif(insee, ''))           AS communes,
       count(DISTINCT dep)                         AS departements
FROM   c54_src;

\echo ''
\echo '-- 1 bis. par qualité d''appariement'
SELECT appariement, count(*),
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   c54_src GROUP BY appariement ORDER BY count(*) DESC;

-- ---------------------------------------------------------------------------
-- 2. Contrôles préalables
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF to_regclass('histgis.cm_commune') IS NULL
       OR to_regclass('histgis.cm_atome') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/communes.sql § 20.';
    END IF;

    -- La Seine-et-Oise est écartée du contrôle : son code `78O` ne peut par
    -- construction correspondre à aucun préfixe de code INSEE moderne.
    SELECT count(*) INTO n FROM c54_src
     WHERE insee <> '' AND dep <> '78O' AND left(insee, 2) <> dep;
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % lignes dont le code contredit le département.', n;
    END IF;

    -- `flou_collision` et `homonyme` viennent de `seine_et_oise.py` : le
    -- premier marque un appariement flou dont la cible était déjà prise par un
    -- exact, le second un nom que plusieurs communes du vivier portent.
    SELECT count(*) INTO n FROM c54_src
     WHERE appariement NOT IN ('ferme', 'ferme_canton', 'canton_contredit',
                               'canton_indetermine', 'exact_collision',
                               'flou_collision', 'homonyme', 'aucun');
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % lignes au statut d''appariement inconnu (%).',
            n, (SELECT string_agg(DISTINCT appariement, ', ') FROM c54_src
                 WHERE appariement NOT IN ('ferme', 'ferme_canton',
                     'canton_contredit', 'canton_indetermine',
                     'exact_collision', 'flou_collision', 'homonyme',
                     'aucun'));
    END IF;

    RAISE NOTICE 'Contrôle préalable : les deux assertions passent.';
END $$;

-- ---------------------------------------------------------------------------
-- 3. Résolution
--
-- Deux jointures indépendantes, comme pour 1968 : la COMMUNE existait-elle au
-- 10 mai 1954 et quel atome la porte, le CANTON est-il une unité connue.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_lien;
CREATE TABLE c54_lien AS
SELECT s.dep,
       s.insee,
       s.commune                                          AS nom_lu,
       s.canton,
       -- La Seine-et-Oise est lue `78O` mais ses cantons sont `78xx` dans la
       -- base : `78O` || `26` donnerait `78O26`, qui n'existe pas.
       CASE WHEN s.dep = '78O' THEN '78' ELSE s.dep END
         || lpad(s.canton, 2, '0')                        AS canton_id,
       s.appariement,
       EXISTS (SELECT 1 FROM cm_commune c
                WHERE c.code = s.insee
                  AND daterange(c.valid_from, c.valid_to, '[)')
                      @> :'date_1954'::date)              AS commune_vivante,
       a.atome,
       a.n_atomes,
       EXISTS (SELECT 1 FROM unit u
                WHERE u.unit_id = CASE WHEN s.dep = '78O' THEN '78'
                                       ELSE s.dep END
                                  || lpad(s.canton, 2, '0')
                  AND u.niveau = 'canton')                AS canton_connu
FROM   c54_src s
-- `cm_atome` est une UNION ALL : un code peut y avoir plusieurs atomes. Un
-- LEFT JOIN nu dupliquerait les lignes en silence — la faute évitée dans `58`.
LEFT   JOIN LATERAL (
           SELECT min(x.atom_id) AS atome, count(DISTINCT x.atom_id) AS n_atomes
           FROM   cm_atome x WHERE x.code = s.insee
       ) a ON true
WHERE  s.insee <> '';

CREATE INDEX c54_lien_insee_idx  ON c54_lien (insee);
CREATE INDEX c54_lien_canton_idx ON c54_lien (canton_id);

\echo ''
\echo '-- 3. résolution, par classe'
SELECT commune_vivante,
       atome IS NOT NULL AS a_un_atome,
       canton_connu,
       count(*) AS lignes, count(DISTINCT insee) AS communes
FROM   c54_lien GROUP BY 1, 2, 3 ORDER BY lignes DESC;

\echo ''
\echo '   la classe pleinement résolue :'
SELECT count(*) AS lignes, count(DISTINCT insee) AS communes,
       count(DISTINCT atome) AS atomes, count(DISTINCT canton_id) AS cantons
FROM   c54_lien
WHERE  commune_vivante AND atome IS NOT NULL AND canton_connu AND n_atomes = 1;

\echo ''
\echo '-- 3 bis. croisé avec la qualité de l''appariement'
SELECT appariement, count(*) AS lignes,
       count(*) FILTER (WHERE commune_vivante AND atome IS NOT NULL
                          AND canton_connu)                       AS resolues,
       round(100.0 * count(*) FILTER (WHERE commune_vivante
                                        AND atome IS NOT NULL
                                        AND canton_connu) / count(*), 1) AS pct
FROM   c54_lien GROUP BY appariement ORDER BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 4. Les cantons inconnus — les trois créations, et le reste
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 4a. cantons cités par 1954 et inconnus de la nomenclature'
SELECT canton_id, count(*) AS lignes,
       string_agg(nom_lu, ', ' ORDER BY insee) AS composition
FROM   c54_lien WHERE NOT canton_connu
GROUP  BY canton_id HAVING count(*) >= 2
ORDER  BY lignes DESC;

\echo ''
\echo '   Les trois premiers sont datés par l''annexe VII de Gaudillère :'
\echo '     1930 Brive-Sud (1951), 4630 Sousceyrac (1949), 0631 Tende (1951).'
\echo '   Ils portent un numéro en FIN de série — le motif de Forbach-II.'
\echo '   Les autres, cités une ou deux fois, sont des cantons mal lus.'

\echo ''
SELECT count(DISTINCT canton_id) AS cantons_inconnus, count(*) AS lignes
FROM   c54_lien WHERE NOT canton_connu;

\echo ''
\echo '-- 4b. communes que cm_commune ne connaît pas vivantes en 1954'
SELECT dep, count(*) AS lignes, min(insee) AS exemple, min(nom_lu) AS nom
FROM   c54_lien WHERE NOT commune_vivante
GROUP  BY dep ORDER BY lignes DESC LIMIT 12;

\echo ''
\echo '-- 4d. la Seine-et-Oise, un cas à part'
SELECT count(*)                             AS lignes,
       count(*) FILTER (WHERE insee <> '')  AS avec_un_code
FROM   c54_src WHERE dep = '78O';

\echo ''
\echo '   RÉGLÉ le 28 août 2026 par `recensements.sql § 69` et'
\echo '   `cog1954/seine_et_oise.py`. Ces 576 lignes étaient toutes classées'
\echo '   `aucun` — un tiers des sans-piste — parce qu''`apparie_noms.py`'
\echo '   cherche le nom DANS LE DÉPARTEMENT LU et que `78O` n''est dans aucun'
\echo '   référentiel. Le piège suivant était pire : les codes MODERNES'
\echo '   (91, 92, 93, 94, 95) n''existent pas en 1954, et les poser aurait'
\echo '   donné `commune_vivante = false` sur toute la série, sans erreur.'
\echo '   Le pont passe par l''ATOME, qui ne change pas quand l''INSEE'
\echo '   renumérote. `avec_un_code` doit valoir 556 sur 576.'

\echo ''
\echo '-- 4c. vérification que la jointure n''a pas dupliqué'
SELECT (SELECT count(*) FROM c54_src WHERE insee <> '') AS deposees,
       (SELECT count(*) FROM c54_lien)                  AS resolues,
       CASE WHEN (SELECT count(*) FROM c54_src WHERE insee <> '')
               = (SELECT count(*) FROM c54_lien)
            THEN 'identiques — pas de duplication'
            ELSE 'DIVERGENCE' END AS verdict;

-- ---------------------------------------------------------------------------
-- 5. L'apport, et le conflit éventuel
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 5. couverture actuelle de la date, et apport'
SELECT
  (SELECT count(DISTINCT m.atom_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'date_1954'::date)
                                                    AS atomes_deja_rattaches,
  (SELECT count(DISTINCT atome) FROM c54_lien
    WHERE atome IS NOT NULL AND canton_connu AND commune_vivante)
                                                    AS atomes_posables;

\echo ''
\echo '   `atomes_deja_rattaches` vaut 0 au PREMIER passage : le membership'
\echo '   cantonal s''arrête en 1941 et ne reprend qu''en 1968 depuis `59`.'
\echo '   Au rejeu il vaut ce que `68` a posé la fois précédente — `68` § 1'
\echo '   défait sa propre trace avant de réécrire, donc ce n''est pas un'
\echo '   conflit. Ce qu''il faut lire ici est `atomes_posables`.'

-- ---------------------------------------------------------------------------
-- 6. LA MESURE QUI JUSTIFIE TOUT — 1954 confronté à 1968
--
-- Deux jalons distants de quatorze ans, tous deux lus par nous. Leur accord
-- mesure la stabilité cantonale de l'intervalle — et c'est précisément ce que
-- le trou 1943-1999 empêchait de savoir.
--
-- Ce n'est PAS une recette : un désaccord peut venir d'un vrai changement
-- comme d'une erreur de lecture. Mais un accord ÉLEVÉ, département par
-- département, autoriserait à relier les deux jalons — ce qu'aucune source ne
-- permet aujourd'hui.
--
-- LA JOINTURE PASSE PAR L'ATOME, PAS PAR LE CODE — corrigé le 28 août 2026
-- ------------------------------------------------------------------------
-- La première version joignait sur `insee`. Elle marchait pour 88 départements
-- et **excluait silencieusement la Seine-et-Oise et la Seine** : 1968 les code
-- en moderne (`95008`), 1954 en numérotation d'époque (`78008`). Deux lignes
-- décrivant la même commune n'y étaient jamais rapprochées.
--
-- L'atome, lui, est le même aux deux dates — c'est sa raison d'être. On exige
-- `n_atomes = 1` des deux côtés : un code qui résout à plusieurs atomes rendrait
-- la comparaison ambiguë, et un dénominateur douteux vaut moins qu'un
-- dénominateur plus petit.
--
-- … ET LE CANTON NON PLUS N'A PAS LE MÊME NOM AUX DEUX DATES
-- -----------------------------------------------------------
-- Le correctif ci-dessus a rendu les deux départements disparus comparables, et
-- ils sont ressortis à **0,0 %** sur 406 communes. Ce n'est pas un désaccord :
-- c'est le MÊME défaut, un cran plus haut.
--
-- 1954 désigne un canton de Seine-et-Oise par `78` + son numéro ; 1968 le lit
-- dans le fascicule du département SUCCESSEUR et l'appelle `95nn`, `91nn`,
-- `78nn`… Les deux identifiants ne peuvent jamais coïncider, quelle que soit la
-- réalité du terrain. *J'ai corrigé la numérotation des communes sans voir que
-- celle des cantons posait exactement la même question.*
--
-- Un 0,0 % qui porte sur la totalité d'un département n'est jamais une mesure :
-- c'est une incompatibilité de définitions. Les deux départements sont donc
-- ÉCARTÉS de cette comparaison, et traités à part au § 6 ter — par la seule
-- voie que leurs identifiants autorisent, la comparaison des PARTITIONS.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. accord entre le canton de 1954 et celui de 1968 (INDICATIF)'
SELECT count(*)                                                  AS comparables,
       count(*) FILTER (WHERE l.canton_id = j.canton_id)         AS meme_canton,
       round(100.0 * count(*) FILTER (WHERE l.canton_id = j.canton_id)
             / nullif(count(*), 0), 1)                           AS pct
FROM  (SELECT DISTINCT atome, canton_id, dep FROM c54_lien
        WHERE appariement IN ('ferme', 'ferme_canton')
          AND commune_vivante AND canton_connu AND n_atomes = 1
          AND dep NOT IN ('78O', '75')) l
JOIN  (SELECT DISTINCT atome, canton_id FROM c68_lien
        WHERE commune_vivante AND canton_connu AND n_atomes = 1) j
       ON j.atome = l.atome;

\echo ''
\echo '-- 6 bis. le même accord par département — les 20 plus faibles'
SELECT l.dep, count(*) AS communes,
       count(*) FILTER (WHERE l.canton_id = j.canton_id) AS meme_canton,
       round(100.0 * count(*) FILTER (WHERE l.canton_id = j.canton_id)
             / nullif(count(*), 0), 1)                   AS pct
FROM  (SELECT DISTINCT atome, canton_id, dep FROM c54_lien
        WHERE appariement IN ('ferme', 'ferme_canton')
          AND commune_vivante AND canton_connu AND n_atomes = 1
          AND dep NOT IN ('78O', '75')) l
JOIN  (SELECT DISTINCT atome, canton_id FROM c68_lien
        WHERE commune_vivante AND canton_connu AND n_atomes = 1) j
       ON j.atome = l.atome
GROUP  BY l.dep ORDER BY pct LIMIT 20;

\echo ''
\echo '   La Seine-et-Oise (`78O`) et la Seine (`75`) sont ÉCARTÉES : leurs'
\echo '   cantons n''ont pas le même identifiant aux deux dates, et le 0,0 %'
\echo '   qu''elles affichaient ne mesurait rien. Voir le § 6 ter.'

-- ---------------------------------------------------------------------------
-- 6 ter. LES DEUX DÉPARTEMENTS DISPARUS — comparer des PARTITIONS
--
-- Leurs cantons n'ont pas d'identifiant commun aux deux dates, donc « même
-- canton ? » n'a pas de sens. Mais « ces deux communes sont-elles ENSEMBLE ? »
-- en a un, et il ne dépend d'aucune nomenclature : c'est une propriété du
-- découpage, pas de son étiquetage.
--
-- On compare donc, pour chaque PAIRE de communes lues aux deux dates :
--
--     ensemble_aux_deux_dates   la paire est dans un même canton en 1954 ET
--                               en 1968 — le découpage local n'a pas bougé
--     separees_en_1968          ensemble en 1954, séparées en 1968
--     reunies_en_1968           séparées en 1954, ensemble en 1968
--
-- Le taux qui compte est `ensemble_aux_deux_dates` rapporté aux paires
-- ensemble en 1954 : c'est la part du découpage de 1954 que 1968 conserve.
--
-- **Cette mesure n'est disponible NULLE PART ailleurs** : c'est la seule façon
-- de confronter deux lectures dont les étiquettes sont incomparables.
--
-- ELLE EST CALCULÉE POUR TOUS LES DÉPARTEMENTS, ET C'EST LE POINT
-- ----------------------------------------------------------------
-- Le premier jet ne la calculait que pour `78O` et `75`, et sortait 46,4 % et
-- 10,0 %. Ces deux nombres n'étaient **pas interprétables** : je les invitais à
-- se comparer aux 93 % du § 6, qui ne mesurent pas la même chose. Une part de
-- paires conservées et une part de communes au même canton ne vivent pas sur la
-- même échelle, et rien ne dit qu'un découpage inchangé donnerait 93 % ici.
--
-- *Une mesure sans échelle n'est pas une mesure.* On la calcule donc partout :
-- les 88 autres départements fournissent la référence, et la région parisienne
-- se lit dans une distribution au lieu d'être jugée contre un chiffre étranger.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6 ter. accord des PARTITIONS — la mesure qui ignore les étiquettes'
DROP TABLE IF EXISTS c54_partition;
CREATE TABLE c54_partition AS
WITH aux_deux AS (
    SELECT l.atome, l.dep, l.canton_id AS c54, j.canton_id AS c68
    FROM  (SELECT DISTINCT atome, canton_id, dep FROM c54_lien
            WHERE appariement IN ('ferme', 'ferme_canton')
              AND commune_vivante AND canton_connu AND n_atomes = 1) l
    JOIN  (SELECT DISTINCT atome, canton_id FROM c68_lien
            WHERE commune_vivante AND canton_connu AND n_atomes = 1) j
           ON j.atome = l.atome
)
SELECT x.dep,
       count(*) FILTER (WHERE x.c54 = y.c54)                    AS ensemble_1954,
       count(*) FILTER (WHERE x.c54 = y.c54 AND x.c68 = y.c68)  AS encore_ensemble,
       count(*) FILTER (WHERE x.c54 = y.c54 AND x.c68 <> y.c68) AS separees_en_1968,
       count(*) FILTER (WHERE x.c54 <> y.c54 AND x.c68 = y.c68) AS reunies_en_1968
FROM   aux_deux x JOIN aux_deux y ON y.dep = x.dep AND y.atome > x.atome
GROUP  BY x.dep;

\echo ''
\echo '   national, puis les 12 départements les plus bas :'
SELECT 'FRANCE'                                     AS dep,
       sum(ensemble_1954)                           AS ensemble_1954,
       sum(encore_ensemble)                         AS encore_ensemble,
       round(100.0 * sum(encore_ensemble)
             / nullif(sum(ensemble_1954), 0), 1)    AS pct_conserve
FROM   c54_partition
UNION ALL
SELECT dep, ensemble_1954, encore_ensemble,
       round(100.0 * encore_ensemble / nullif(ensemble_1954, 0), 1)
FROM  (SELECT * FROM c54_partition
        ORDER BY encore_ensemble::numeric / nullif(ensemble_1954, 0)
        LIMIT 12) x
ORDER  BY 4;

\echo ''
\echo '   `pct_conserve` = part des paires de communes réunies dans un même'
\echo '   canton en 1954 qui le sont encore en 1968. La ligne FRANCE donne'
\echo '   l''échelle ; sans elle, les chiffres de `78O` et `75` ne voulaient'
\echo '   rien dire. Un département très bas a été REDÉCOUPÉ, ce que la mesure'
\echo '   ordinaire du § 6 ne sait pas distinguer d''une nomenclature changée.'

\echo ''
\echo '============================================================'
\echo ' Rien n''a été écrit dans atom ni membership.'
\echo ' Noter ces chiffres avant de jouer 67 puis 68.'
\echo '============================================================'
-- fin du § 66
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 67 — ancien 67_cantons_1949_1951.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e67
-- ============================================================================
-- histgis — recensements.sql § 67 : les trois cantons créés entre 1940 et 1954
--
--   psql -d histgis -1 -v etape=67 -f sql/recensements.sql
--
-- LE CAS, ET POURQUOI IL SE REPRODUIT
-- ===================================
-- `unit` est faite de deux sources : TRF-GIS (1870-1940) et le COG (1999-2012).
-- **Un canton créé entre les deux et disparu avant 1999 n'est dans ni l'une ni
-- l'autre.** C'était Forbach-II pour 1968 (`60`) ; c'est ici trois cantons de
-- 1949-1951, invisibles à la nomenclature mais cités par le recensement.
--
--   1930   Brive-Sud     D. 13.9.1951   dédoublement de Brive
--   4630   Sousceyrac    D. 5.9.1949    Latronquière + Bretenoux + Saint-Céré
--   0631   Tende         D. 10.9.1951   division de Breil
--
-- Source : annexe VII de Gaudillère, transcrite dans `cantons/annexe_vii.csv`.
--
-- DEUX SIGNAUX INDÉPENDANTS LES CONFIRMENT
-- ========================================
-- 1. **L'atlas les date**, au décret près.
-- 2. **Leur numéro est en FIN de série** : 1930 quand la Corrèze s'arrête à
--    1929, 4630 quand le Lot s'arrête à 4629, 0631 quand les Alpes-Maritimes
--    s'arrêtent à 0630. Un canton créé reçoit le numéro suivant, il ne s'insère
--    pas dans l'ordre alphabétique.
--
-- C'est exactement le motif de Forbach-II — 5740 pour une série finissant à
-- 5736 — et la coïncidence des deux signaux vaut mieux que chacun seul : l'un
-- vient d'un livre, l'autre de la numérotation.
--
-- TENDE ET LA BRIGUE, UN CAS PARTICULIER QU'IL FAUT CONNAÎTRE
-- ===========================================================
-- Les deux communes du canton 0631 n'étaient pas françaises avant 1947 : le
-- traité de Paris les a rattachées à la France, et le canton a suivi en 1951.
-- Elles n'existent donc pas dans TRF-GIS (1870-1940) pour une raison qui n'a
-- rien à voir avec l'OCR — et si elles manquent à `cm_atome`, le § 4 le dira.
--
-- LE CONTRÔLE EST DANS LE FICHIER
-- ===============================
-- La composition attendue est écrite ci-dessous, commune par commune, et la
-- section 3 lève une exception si la lecture s'en écarte. Comme pour
-- Forbach-II : rien n'est posé si la concordance n'est pas parfaite.
--
-- **Réserve, et elle est réelle** : ici la composition n'est PAS confrontée à
-- une source publiée indépendante. Elle est celle que NOUS avons lue. Les
-- treize communes sont toutes en appariement `ferme` — exact et unique — mais
-- cela vérifie la cohérence de notre lecture, pas son exactitude. Forbach-II
-- avait Wikipédia ; ces trois-là attendent leur contrôle externe.
--
-- Prérequis : sql/recensements.sql § 66.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set jalon_debut '1954-01-01'
\set jalon_fin   '1955-01-01'

\echo ''
\echo '============================================================'
\echo ' Trois cantons créés entre 1940 et 1954'
\echo '============================================================'

DO $$
BEGIN
    IF to_regclass('histgis.c54_lien') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 66.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent, AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS c67_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m USING c67_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit u USING c67_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE c67_trace;

-- ---------------------------------------------------------------------------
-- 2. La composition attendue, transcrite de notre lecture
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c67_attendu;
CREATE TABLE c67_attendu (canton_id text, nom_canton text, dep char(2),
                          insee char(5), nom text, decret text);
INSERT INTO c67_attendu VALUES
  ('1930', 'Brive-Sud', '19', '19043', 'La Chapelle-aux-Brocs', 'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19063', 'Cosnac',                'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19077', 'Estivals',              'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19093', 'Jugeals-Nazareth',      'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19123', 'Malemort-sur-Corrèze',  'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19147', 'Nespouls',              'D. 13.9.1951'),
  ('1930', 'Brive-Sud', '19', '19151', 'Noailles',              'D. 13.9.1951'),
  ('4630', 'Sousceyrac', '46', '46071', 'Comiac',           'D. 5.9.1949'),
  ('4630', 'Sousceyrac', '46', '46141', 'Lacam-d''Ourcet',  'D. 5.9.1949'),
  ('4630', 'Sousceyrac', '46', '46150', 'Lamativie',        'D. 5.9.1949'),
  ('4630', 'Sousceyrac', '46', '46311', 'Sousceyrac',       'D. 5.9.1949'),
  ('0631', 'Tende', '06', '06162', 'La Brigue', 'D. 10.9.1951'),
  ('0631', 'Tende', '06', '06163', 'Tende',     'D. 10.9.1951');

\echo ''
\echo '-- 2. ce que le recensement a lu pour ces trois cantons'
SELECT l.canton_id, l.insee, l.nom_lu, l.appariement
FROM   c54_lien l
WHERE  l.canton_id IN ('1930', '4630', '0631')
ORDER  BY l.canton_id, l.insee;

-- ---------------------------------------------------------------------------
-- 3. LE CONTRÔLE — il est le garde-fou
--
-- La comparaison porte sur le CODE INSEE, jamais sur le nom : le nom vient de
-- l'OCR, et le comparer à lui-même ne prouverait rien.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3. confrontation'
SELECT a.canton_id, a.nom_canton, a.decret,
       count(*)                                                  AS attendu,
       count(*) FILTER (WHERE l.insee IS NOT NULL)               AS concordants,
       (SELECT count(*) FROM c54_lien x
         WHERE x.canton_id = a.canton_id
           AND NOT EXISTS (SELECT 1 FROM c67_attendu y
                            WHERE y.insee = x.insee
                              AND y.canton_id = a.canton_id))    AS en_trop
FROM   c67_attendu a
LEFT   JOIN c54_lien l ON l.insee = a.insee AND l.canton_id = a.canton_id
GROUP  BY a.canton_id, a.nom_canton, a.decret
ORDER  BY a.canton_id;

DO $$
DECLARE n_att bigint; n_ok bigint; n_sup bigint;
BEGIN
    SELECT count(*) INTO n_att FROM c67_attendu;
    SELECT count(*) INTO n_ok FROM c67_attendu a
      JOIN c54_lien l ON l.insee = a.insee AND l.canton_id = a.canton_id;
    SELECT count(*) INTO n_sup FROM c54_lien x
     WHERE x.canton_id IN ('1930', '4630', '0631')
       AND NOT EXISTS (SELECT 1 FROM c67_attendu y WHERE y.insee = x.insee);

    IF n_ok <> n_att OR n_sup > 0 THEN
        RAISE EXCEPTION 'CONTRÔLE : % / % communes concordent, % en trop. '
                        'Rien n''est posé.', n_ok, n_att, n_sup;
    END IF;
    RAISE NOTICE 'Contrôle : % communes sur %, aucune en trop.', n_ok, n_att;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Ce qui pourrait empêcher la pose
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 4. communes sans atome, ou dont l''atome est déjà pris à cette date'
SELECT l.canton_id, l.insee, l.nom_lu,
       l.atome,
       l.commune_vivante,
       (SELECT m.unit_id FROM membership m
         WHERE m.atom_id = l.atome AND m.niveau = 'canton'
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> :'jalon_debut'::date LIMIT 1)  AS deja_rattache_a
FROM   c54_lien l
WHERE  l.canton_id IN ('1930', '4630', '0631')
  AND  (l.atome IS NULL OR NOT l.commune_vivante
        OR EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = l.atome AND m.niveau = 'canton'
                      AND daterange(m.valid_from, m.valid_to, '[)')
                          @> :'jalon_debut'::date));

\echo ''
\echo '   Tende et La Brigue n''étaient pas françaises avant 1947 : si elles'
\echo '   apparaissent ici sans atome, la cause est le traité de Paris, pas'
\echo '   l''OCR.'

-- ---------------------------------------------------------------------------
-- 5. Les unités, puis les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    -- `regime` et `segment_depuis` sont NULS pour un canton — le schéma
    -- l'EXIGE (contrainte `unit_canton_attrs`). Les casts explicites ne sont
    -- pas décoratifs : dans un INSERT … SELECT, un `NULL` nu est typé `text`,
    -- alors que dans un INSERT … VALUES il prend le type de la colonne visée.
    -- `60` écrit les mêmes deux NULL sans cast et passe ; ici la même écriture
    -- échouait sur « segment_depuis is of type smallint ».
    SELECT DISTINCT a.canton_id, 'canton', a.dep, a.canton_id,
           NULL::text, NULL::smallint,
           a.nom_canton, false
    FROM   c67_attendu a
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO c67_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT l.atome, l.canton_id, 'canton',
           :'jalon_debut'::date, :'jalon_fin'::date
    FROM   c54_lien l
    WHERE  l.canton_id IN ('1930', '4630', '0631')
      AND  l.atome IS NOT NULL AND l.commune_vivante AND l.n_atomes = 1
      AND  NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = l.atome AND m.niveau = 'canton'
                          AND daterange(m.valid_from, m.valid_to, '[)')
                              @> :'jalon_debut'::date)
    RETURNING membership_id
)
INSERT INTO c67_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 5. posé'
SELECT quoi, count(*) FROM c67_trace GROUP BY quoi ORDER BY quoi;

-- ---------------------------------------------------------------------------
-- 6. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. recette'
SELECT u.unit_id, u.nom, u.dep,
       (SELECT count(*) FROM membership m
         WHERE m.unit_id = u.unit_id
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> :'jalon_debut'::date)              AS communes_1954
FROM   unit u WHERE u.unit_id IN ('1930', '4630', '0631')
ORDER  BY u.unit_id;

\echo ''
\echo '   ces cantons ne doivent exister QU''en 1954 :'
SELECT unit_id, min(valid_from) AS depuis, max(valid_to) AS jusqu_a
FROM   membership WHERE unit_id IN ('1930', '4630', '0631')
GROUP  BY unit_id ORDER BY unit_id;

\echo ''
\echo '============================================================'
\echo ' Trois cantons posés. Leur composition vient de NOTRE lecture,'
\echo ' pas d''une source publiée : elle est cohérente, pas vérifiée.'
\echo ' Forbach-II avait Wikipédia ; ceux-ci attendent leur contrôle.'
\echo '============================================================'
-- fin du § 67
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 68 — ancien 68_cog1954_membership.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e68
-- ============================================================================
-- histgis — recensements.sql § 68 : le jalon de 1954 entre dans le modèle
--
--   psql -d histgis -1 -v etape=68 -f sql/recensements.sql
--
-- SECOND jalon cantonal dans le trou 1943-1999, quatorze ans avant celui de
-- 1968. À lancer en une seule transaction : il écrit dans `atom` et
-- `membership`.
--
-- POURQUOI DEUX POINTS VALENT BIEN PLUS QUE DEUX FOIS UN POINT
-- ============================================================
-- Avec le seul jalon de 1968, la composition cantonale entre 1943 et 1999 était
-- connue en un instant et supposée partout ailleurs. Avec 1954 et 1968, elle
-- devient CONFRONTABLE : le § 6 de `66` mesure **94,2 % d'accord sur 25 370
-- communes** entre deux lectures qui ne partagent ni le fascicule, ni la chaîne
-- OCR, ni la méthode d'appariement.
--
-- Ce chiffre ne dit pas que les deux lectures sont justes — deux OCR peuvent se
-- tromper de la même façon sur une même typographie. Il dit qu'elles sont
-- INDÉPENDAMMENT cohérentes, ce qui est le seul contrôle dont nous disposions
-- sur cette période. *La cohérence n'est pas l'exactitude.*
--
-- LES BORNES, ET CE QU'ELLES SUPPOSENT
-- =====================================
--   [1954-01-01, 1955-01-01)
--
-- Mêmes bornes que `67`, pour que l'année 1954 forme un jalon unique et non
-- deux morceaux disjoints. Mais **le recensement observe le 10 MAI, pas le
-- 1er janvier** : la borne est plus large que la source de quatre mois en
-- amont. Le § 7 mesure ce que cet élargissement coûte — le nombre d'atomes
-- posés dont la commune n'existait pas encore au 1er janvier 1954. Un écart
-- nul rendrait la question théorique ; un écart non nul devra être resserré.
--
-- Comme pour 1968, la borne s'arrête au 31 décembre. Étendre jusqu'en 1968
-- supposerait une stabilité que l'annexe VII de Gaudillère dément — elle compte
-- TRENTE créations cantonales entre 1954 et 1968.
--
-- CE QUI DISTINGUE 1954 DE 1968 DANS LA QUALITÉ
-- ==============================================
-- 1968 imprime le code INSEE : la clé est lue, et le nom sert de contrôle.
-- 1954 ne porte que le NOM, et le code a été reconstruit en deux passes :
--
--   `ferme`         26 202   correspondance EXACTE et unique sur le nom
--   `ferme_canton`   3 361   ressemblance CONFIRMÉE par le canton, signal
--                            indépendant du nom
--
-- Les deux sont posées, avec leur origine inscrite dans `c54_qualite`. La
-- seconde n'est pas moins sûre en principe — un appariement flou confirmé par
-- une information étrangère à la ressemblance vaut mieux qu'un exact non
-- confirmé — mais elle repose sur un signal de plus, donc sur une hypothèse de
-- plus. On les distingue pour pouvoir les distinguer plus tard.
--
-- NE SONT PAS POSÉES : `canton_contredit` (115), `canton_indetermine` (55),
-- `exact_collision` (40), `aucun` (1 627). Elles n'ont pas de code INSEE et
-- n'entrent donc même pas dans `c54_lien`.
--
-- LA COLLISION QUE PERSONNE N'A ENCORE CHERCHÉE
-- ==============================================
-- `apparie_noms.py` juge l'unicité en seconde passe, mais SEULEMENT parmi ses
-- propres appariements exacts. `confirme_par_canton.py` pose ensuite 3 361
-- codes sans vérifier qu'aucun d'eux ne vise une commune déjà prise par un
-- `ferme`. **Ce contrôle n'a jamais été fait**, et le § 2 bis le fait ici : il
-- compte les communes visées par plus d'une ligne. C'est le même angle mort que
-- `codes_orphelins.py` avait en 1968 — un garde-fou qui regarde en arrière mais
-- pas de côté.
--
-- Prérequis : `recensements.sql § 66` (c54_lien), puis `67` pour les trois
-- cantons délégués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set jalon_debut '1954-01-01'
\set jalon_fin   '1955-01-01'
\set date_1954   '1954-05-10'

\echo ''
\echo '============================================================'
\echo ' COG 1954 — pose du jalon cantonal'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.c54_lien') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 66 d''abord.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS c54_trace (
    quoi text NOT NULL,          -- 'membership' | 'atom'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
--
-- Les membership d'abord, ils référencent les atomes. Et jamais la trace des
-- autres fichiers : `67` défait la sienne, `68` la sienne.
-- ---------------------------------------------------------------------------
DELETE FROM membership m
 USING c54_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

DELETE FROM atom a
 USING c54_trace t
 WHERE t.quoi = 'atom' AND t.cle = a.atom_id;

TRUNCATE c54_trace;

\echo ''
\echo '-- 1. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 2. Les cantons délégués à `67`
--
-- Même déclaration explicite que `c68_delegue`, et pour la même raison : le
-- § 4 écarte déjà ce qui est physiquement posé, mais cela ferait dépendre le
-- résultat de l'ordre d'exécution. Si `67` n'a pas tourné, `68` poserait ces
-- treize communes lui-même, sans le contrôle 13/13 face aux décrets — et `67`
-- échouerait ensuite sur la contrainte d'exclusion.
--
-- *Un ordre se perd, un garde-fou reste.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_delegue;
CREATE TABLE c54_delegue (canton_id text PRIMARY KEY, pose_par text, motif text);
INSERT INTO c54_delegue VALUES
  ('1930', '67_cantons_1949_1951.sql', 'Brive-Sud, D. 13.9.1951'),
  ('4630', '67_cantons_1949_1951.sql', 'Sousceyrac, D. 5.9.1949'),
  ('0631', '67_cantons_1949_1951.sql', 'Tende, D. 10.9.1951 — Tende et La '
   'Brigue sont françaises depuis 1947 et n''ont pas d''atome');

\echo ''
\echo '-- 2 ter. cantons délégués à 67 — non posés ici'
SELECT d.canton_id, d.motif,
       (SELECT count(*) FROM c54_lien l WHERE l.canton_id = d.canton_id) AS lignes
FROM   c54_delegue d ORDER BY d.canton_id;

-- ---------------------------------------------------------------------------
-- 2 bis. CE QUE `67` A RÉVÉLÉ SANS LE CHERCHER
--
-- `67` a posé ses onze rattachements mais créé ZÉRO unité : `INSERT 0 0`. Les
-- trois `unit_id` existaient déjà, apportés par `cantons.sql § 24` depuis
-- le COG de 1999.
--
-- **La prémisse écrite dans l'en-tête de `66` était donc fausse** : ces cantons
-- ne sont invisibles qu'à TRF-GIS, qui s'arrête en 1940 ; la nomenclature
-- moderne les connaît. Le § 4a de `66` le disait déjà en ne les listant pas
-- parmi les cantons inconnus — je ne l'avais pas lu ainsi.
--
-- Ce qui en découle n'est pas anodin. Réutiliser `1930` pour le Brive-Sud de
-- 1951 AFFIRME que c'est la même unité que le `1930` de 1999, lequel s'appelle
-- « Brive-la-Gaillarde-Sud-Est ». Le nom a changé ; le territoire aussi,
-- peut-être. Le contrôle ci-dessous confronte les deux compositions.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 2 bis. les cantons de 67 : composition de 1954 vs composition moderne'
SELECT d.canton_id,
       (SELECT u.nom FROM unit u WHERE u.unit_id = d.canton_id)  AS nom_moderne,
       (SELECT count(*) FROM membership m
         WHERE m.unit_id = d.canton_id AND m.niveau = 'canton'
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> :'jalon_debut'::date)                          AS atomes_1954,
       (SELECT count(DISTINCT m.atom_id) FROM membership m
         WHERE m.unit_id = d.canton_id AND m.niveau = 'canton'
           AND daterange(m.valid_from, m.valid_to, '[)')
               @> '1999-01-01'::date)                            AS atomes_1999,
       (SELECT count(*) FROM membership a
         JOIN membership b ON b.atom_id = a.atom_id
                          AND b.unit_id = d.canton_id AND b.niveau = 'canton'
                          AND daterange(b.valid_from, b.valid_to, '[)')
                              @> '1999-01-01'::date
         WHERE a.unit_id = d.canton_id AND a.niveau = 'canton'
           AND daterange(a.valid_from, a.valid_to, '[)')
               @> :'jalon_debut'::date)                          AS communs
FROM   c54_delegue d ORDER BY d.canton_id;

\echo ''
\echo '   `communs` = 0 avec `atomes_1954` et `atomes_1999` non nuls voudrait'
\echo '   dire que le même numéro désigne DEUX territoires disjoints à 45 ans'
\echo '   d''écart — l''identité serait alors une invention du chargement, pas'
\echo '   un fait. Un recouvrement large la rend au contraire plausible.'

-- ---------------------------------------------------------------------------
-- 3. Ce qui est posable, et avec quelle qualité
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_pose;
CREATE TABLE c54_pose AS
WITH retenu AS (
    SELECT l.*
    FROM   c54_lien l
    WHERE  l.commune_vivante
      AND  l.atome IS NOT NULL
      AND  l.canton_connu
      AND  NOT EXISTS (SELECT 1 FROM c54_delegue d
                        WHERE d.canton_id = l.canton_id)
),
-- `count(DISTINCT …) OVER (…)` n'existe pas en PostgreSQL — la fenêtre ne sait
-- pas dédupliquer. On agrège d'abord, on rejoint ensuite : c'est plus verbeux
-- et strictement équivalent.
n_par_commune AS (
    SELECT insee, count(DISTINCT canton_id) AS n_cantons
    FROM   retenu GROUP BY insee
),
posable AS (
    SELECT r.*, n.n_cantons
    FROM   retenu r JOIN n_par_commune n ON n.insee = r.insee
)
SELECT p.insee,
       p.nom_lu,
       p.dep,
       p.canton_id,
       p.atome                                     AS atome_commune,
       p.n_cantons,
       p.n_atomes,
       p.appariement,
       CASE WHEN p.n_cantons > 1
            THEN p.atome || '#' || p.canton_id
            ELSE p.atome
       END                                         AS atome_final,
       p.n_cantons > 1                             AS est_fraction,
       -- LA QUALITÉ, par ordre de gravité décroissante
       CASE
         WHEN p.n_atomes > 1                  THEN 'atome_ambigu'
         WHEN p.appariement = 'ferme_canton'  THEN 'nom_flou_confirme'
         ELSE 'ferme'
       END                                         AS qualite
FROM   posable p;

CREATE INDEX c54_pose_atome_idx ON c54_pose (atome_final);

\echo ''
\echo '-- 3. ce qui va être posé, par qualité'
SELECT qualite,
       count(*)                                  AS lignes,
       count(DISTINCT insee)                     AS communes,
       count(*) FILTER (WHERE est_fraction)      AS dont_fractions
FROM   c54_pose GROUP BY qualite ORDER BY lignes DESC;

-- ---------------------------------------------------------------------------
-- 3 bis. LES COMMUNES VISÉES PAR PLUSIEURS LIGNES — le contrôle manquant
--
-- Deux causes, qu'il faut séparer :
--
--   * MULTICANTONALES. Une commune partagée entre deux cantons est lue deux
--     fois, à deux cantons différents. C'est un FAIT du territoire, traité par
--     l'atome-fraction comme dans `24` § 4 et `59` § 3.
--
--   * COLLISION D'APPARIEMENT. Deux lignes distinctes ont reçu le même code
--     INSEE — l'une par `apparie_noms`, l'autre par `confirme_par_canton`, qui
--     n'a jamais vérifié que sa cible était libre. Ici l'une des deux est
--     nécessairement fausse.
--
-- Le canton les départage : cantons différents = probablement multicantonale,
-- canton identique = probablement collision. Ce n'est pas une preuve, c'est un
-- tri — et il faut le lire avant de croire au chiffre des fractions.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_multi_ligne;
CREATE TABLE c54_multi_ligne AS
SELECT insee,
       count(*)                                             AS n_lignes,
       count(DISTINCT canton_id)                            AS n_cantons,
       string_agg(DISTINCT canton_id, ',' ORDER BY canton_id) AS cantons,
       string_agg(DISTINCT nom_lu, ' | ')                   AS noms_lus,
       string_agg(DISTINCT appariement, ',')                AS appariements
FROM   c54_pose GROUP BY insee HAVING count(*) > 1;

\echo ''
\echo '-- 3 bis. communes visées par plus d''une ligne'
SELECT count(*) FILTER (WHERE n_cantons > 1)  AS multicantonales_probables,
       count(*) FILTER (WHERE n_cantons = 1)  AS collisions_probables,
       sum(n_lignes)                          AS lignes_concernees
FROM   c54_multi_ligne;

\echo ''
\echo '   les collisions probables — MÊME code, MÊME canton, deux noms lus :'
SELECT insee, noms_lus, cantons, appariements
FROM   c54_multi_ligne WHERE n_cantons = 1
ORDER  BY insee LIMIT 15;

\echo ''
\echo '   les multicantonales probables, dix exemples :'
SELECT insee, noms_lus, cantons FROM c54_multi_ligne WHERE n_cantons > 1
ORDER  BY n_lignes DESC, insee LIMIT 10;

-- Une commune lue deux fois AU MÊME CANTON n'apporte rien de plus la seconde
-- fois : ou c'est un doublon de lecture, ou c'est une collision — dans les deux
-- cas un seul rattachement est justifié, et le second serait faux.
-- On en garde UNE, choisie par `ctid` : l'identité physique de la ligne est la
-- seule chose qui départage deux doublons exacts. C'est la leçon de `59` § 2
-- bis, où `min(insee)` ne suffisait pas.
DELETE FROM c54_pose p
 WHERE p.ctid <> (SELECT min(q.ctid) FROM c54_pose q
                   WHERE q.insee = p.insee AND q.canton_id = p.canton_id);

-- ---------------------------------------------------------------------------
-- 3 ter. LES ATOMES PARTAGÉS PAR PLUSIEURS COMMUNES DE 1954
--
-- `cm_atome` fait passer une commune disparue par son successeur : deux
-- communes distinctes en 1954, fusionnées depuis, se résolvent au MÊME atome.
-- Si leurs cantons diffèrent, `membership_non_chevauchant` refuse le second.
--
-- Ce n'est pas un défaut de lecture mais la conséquence du choix de `20` : la
-- période moderne est portée par un continuum d'atomes 1870-2012, et l'atome
-- est la maille du TERRITOIRE, pas de la personne juridique. En 1954 le cas est
-- mécaniquement plus fréquent qu'en 1968 — quatorze ans de fusions en plus.
--
-- On écarte, et on compte. Poser l'un des deux au hasard donnerait un canton
-- faux à un territoire, sans trace.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_atome_partage;
CREATE TABLE c54_atome_partage AS
SELECT atome_final,
       count(*)                        AS n_lignes,
       count(DISTINCT insee)           AS n_communes,
       count(DISTINCT canton_id)       AS n_cantons,
       string_agg(DISTINCT insee, ',' ORDER BY insee)         AS communes,
       string_agg(DISTINCT canton_id, ',' ORDER BY canton_id) AS cantons
FROM   c54_pose GROUP BY atome_final HAVING count(*) > 1;

\echo ''
\echo '-- 3 ter. atomes visés par plusieurs lignes'
SELECT count(*)                                  AS atomes_partages,
       sum(n_lignes)                             AS lignes,
       sum(n_communes)                           AS communes,
       count(*) FILTER (WHERE n_cantons = 1)     AS dont_meme_canton
FROM   c54_atome_partage;

\echo ''
\echo '   dix exemples :'
SELECT atome_final, communes, cantons FROM c54_atome_partage
ORDER BY n_lignes DESC, atome_final LIMIT 10;

-- Cantons divergents : on écarte tout, aucune des deux lectures ne prime.
DELETE FROM c54_pose p
 USING c54_atome_partage x
 WHERE p.atome_final = x.atome_final AND x.n_cantons > 1;

-- Même canton : une seule ligne suffit à porter l'information.
DELETE FROM c54_pose p
 USING c54_atome_partage x
 WHERE p.atome_final = x.atome_final
   AND x.n_cantons = 1
   AND p.ctid <> (SELECT min(q.ctid) FROM c54_pose q
                   WHERE q.atome_final = x.atome_final);

DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atome_final) INTO n, ex
      FROM (SELECT atome_final FROM c54_pose
             GROUP BY atome_final HAVING count(*) > 1) x;
    IF n > 0 THEN
        RAISE EXCEPTION 'GARDE-FOU : % atomes finaux encore en double (ex. %).', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Les atomes-fraction
--
-- Créés seulement s'ils n'existent pas : `24` et `59` ont pu poser le même
-- identifiant, et l'atome est alors réutilisé.
-- ---------------------------------------------------------------------------
WITH nouveau AS (
    SELECT DISTINCT p.atome_final, a.cassini, a.com_act, a.insee_geofla
    FROM   c54_pose p
    JOIN   atom a ON a.atom_id = p.atome_commune
    WHERE  p.est_fraction
      AND  NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = p.atome_final)
),
ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT atome_final, cassini, true, com_act, insee_geofla FROM nouveau
    RETURNING atom_id
)
INSERT INTO c54_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

\echo ''
\echo '-- 4. atomes-fraction créés'
SELECT count(*) AS crees FROM c54_trace WHERE quoi = 'atom';

-- ---------------------------------------------------------------------------
-- 5. Les rattachements
--
-- Ce que `67` a déjà posé est laissé en place : `68` ne défait que SA trace.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_deja_pris;
CREATE TABLE c54_deja_pris AS
SELECT p.insee, p.canton_id, p.atome_final, m.unit_id AS pose_par_ailleurs
FROM   c54_pose p
JOIN   membership m ON m.atom_id = p.atome_final AND m.niveau = 'canton'
                   AND daterange(m.valid_from, m.valid_to, '[)')
                       @> :'jalon_debut'::date;

\echo ''
\echo '-- 5 bis. atomes déjà rattachés par un autre fichier — laissés en place'
SELECT pose_par_ailleurs AS canton, count(*) AS lignes, min(insee) AS un_exemple
FROM   c54_deja_pris GROUP BY 1 ORDER BY lignes DESC LIMIT 10;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atome_final, p.canton_id, 'canton',
           :'jalon_debut'::date, :'jalon_fin'::date
    FROM   c54_pose p
    WHERE  NOT EXISTS (SELECT 1 FROM c54_deja_pris d
                        WHERE d.atome_final = p.atome_final)
    RETURNING membership_id, atom_id
)
INSERT INTO c54_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 5. rattachements posés'
SELECT count(*) AS membership FROM c54_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 6. La qualité, attachée à chaque rattachement
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS c54_qualite;
CREATE TABLE c54_qualite AS
SELECT m.membership_id, p.insee, p.canton_id, p.qualite, p.appariement,
       p.n_atomes, p.est_fraction
FROM   membership m
JOIN   c54_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
JOIN   c54_pose  p ON p.atome_final = m.atom_id;

CREATE INDEX c54_qualite_m_idx ON c54_qualite (membership_id);
CREATE INDEX c54_qualite_q_idx ON c54_qualite (qualite);

\echo ''
\echo '-- 6. ce qui N''A PAS été posé, et pourquoi'
SELECT CASE
         WHEN NOT commune_vivante THEN 'commune inconnue de cm_commune en 1954'
         WHEN atome IS NULL       THEN 'commune vivante mais sans atome'
         WHEN NOT canton_connu    THEN 'canton absent de la nomenclature'
       END                                   AS motif,
       count(*)                              AS lignes,
       count(DISTINCT insee)                 AS communes
FROM   c54_lien
WHERE  NOT (commune_vivante AND atome IS NOT NULL AND canton_connu)
GROUP  BY motif ORDER BY lignes DESC;

\echo ''
\echo '   et les lignes du CSV sans code INSEE, qui n''entrent même pas ici :'
SELECT appariement, count(*) FROM c54_src WHERE insee = ''
GROUP BY appariement ORDER BY count(*) DESC;

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le MODÈLE
--
-- Ce qui est vérifié ici ne doit rien à `c54_pose` : une recette qui relit sa
-- propre source ne vérifie que la copie.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 7. recette'
SELECT
  (SELECT count(DISTINCT m.atom_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'jalon_debut'::date)
                                                       AS atomes_rattaches_1954,
  (SELECT count(DISTINCT m.unit_id) FROM membership m
    WHERE m.niveau = 'canton'
      AND daterange(m.valid_from, m.valid_to, '[)') @> :'jalon_debut'::date)
                                                       AS cantons_peuples_1954,
  (SELECT count(*) FROM membership m
    WHERE m.niveau = 'canton' AND m.valid_from = :'jalon_debut'::date
      AND m.valid_to = :'jalon_fin'::date)             AS lignes_du_jalon;

\echo ''
\echo '   le jalon n''a-t-il rien débordé ?'
SELECT count(*) AS hors_bornes
FROM   membership m
JOIN   c54_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
WHERE  m.valid_from <> :'jalon_debut'::date OR m.valid_to <> :'jalon_fin'::date;

\echo ''
\echo '   snapshot(1953-12-31) doit rester VIDE — rien en amont du jalon'
SELECT count(DISTINCT m.atom_id) AS atomes_au_31_12_1953
FROM   membership m WHERE m.niveau = 'canton'
  AND  daterange(m.valid_from, m.valid_to, '[)') @> '1953-12-31'::date;

\echo ''
\echo '   snapshot(1955-01-01) doit rester VIDE — rien en aval'
SELECT count(DISTINCT m.atom_id) AS atomes_au_01_01_1955
FROM   membership m WHERE m.niveau = 'canton'
  AND  daterange(m.valid_from, m.valid_to, '[)') @> '1955-01-01'::date;

\echo ''
\echo '   LE PRIX DE LA BORNE ÉLARGIE : le recensement observe le 10 MAI, la'
\echo '   borne part du 1er JANVIER. Combien de communes posées n''existaient'
\echo '   pas encore au 1er janvier 1954 ?'
SELECT count(*) AS communes_nees_entre_janvier_et_mai
FROM   c54_pose p
WHERE  NOT EXISTS (SELECT 1 FROM cm_commune c
                    WHERE c.code = p.insee
                      AND daterange(c.valid_from, c.valid_to, '[)')
                          @> :'jalon_debut'::date);

\echo ''
\echo '   part de rattachements par qualité :'
SELECT qualite, count(*) AS n,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct
FROM   c54_qualite GROUP BY qualite ORDER BY n DESC;

\echo ''
\echo '   les deux jalons côte à côte — 1954 et 1968 dans le même trou :'
SELECT '1954' AS jalon,
       count(DISTINCT m.atom_id) AS atomes, count(DISTINCT m.unit_id) AS cantons
FROM   membership m WHERE m.niveau = 'canton'
  AND  daterange(m.valid_from, m.valid_to, '[)') @> '1954-06-01'::date
UNION ALL
SELECT '1968',
       count(DISTINCT m.atom_id), count(DISTINCT m.unit_id)
FROM   membership m WHERE m.niveau = 'canton'
  AND  daterange(m.valid_from, m.valid_to, '[)') @> '1968-06-01'::date;

\echo ''
\echo '============================================================'
\echo ' Jalon posé sur [1954-01-01, 1955-01-01) et sur cette année SEULE.'
\echo ' Le trou 1943-1999 a maintenant DEUX points au lieu d''un — mais'
\echo ' cinquante-quatre années restent sans aucune source.'
\echo '============================================================'
-- fin du § 68
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 69 — ancien 69_pont_seine_et_oise.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e69
-- ============================================================================
-- histgis — recensements.sql § 69 : le pont entre deux numérotations
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour le \copy
--   psql -d histgis -v etape=69 -f sql/recensements.sql
--
-- LECTURE SEULE. Produit `cog1954/pont_departements_disparus.csv`.
--
-- LE PROBLÈME, DÉCOUVERT LE 28 AOÛT 2026 EN VOULANT POSER 549 CODES
-- ==================================================================
-- Deux départements de 1954 n'existent plus : la **Seine-et-Oise**, éclatée en
-- 1968 entre 78, 91, 92, 93, 94 et 95, et la **Seine**, partagée entre 75, 92,
-- 93 et 94. Leurs communes n'ont pas seulement changé de département : elles ont
-- changé de CODE.
--
-- La base le modélise correctement — et c'est ce qui a failli me piéger :
--
--     codes 78xxx vivants au 10 mai 1954 ......... 691
--     codes 75xxx vivants au 10 mai 1954 ......... 100
--     codes 91, 92, 93, 94, 95 vivants en 1954 ..... 0
--
-- L'appariement par le nom, lui, ne peut travailler que sur le référentiel
-- MODERNE : `build/noms_geofla.csv` est la trame de 2011, et sur les 691 codes
-- de 1954 **seuls 454 portent un nom** dans `noms_1954.csv` — les 237 autres ne
-- sont jamais nommés par les mouvements INSEE.
--
-- Il apparie donc vers `95008`, `91225`, `92072`… que `cm_commune` ne connaît
-- pas vivants en 1954. Posés tels quels, ces 549 codes auraient donné
-- `commune_vivante = false` et **zéro rattachement**, sans message d'erreur.
--
-- *Deux ensembles de même effectif — 691 d'un côté, 691 de l'autre — décrits par
-- deux numérotations différentes. J'ai pris la coïncidence des comptes pour une
-- identité des clés.*
--
-- LE PONT : L'ATOME, PAS LE CODE
-- ===============================
-- C'est la raison d'être du modèle. **L'atome est la maille du territoire**, et
-- il ne change pas quand l'INSEE renumérote : `cm_atome` atteint le même atome
-- par le code de 1954 et par le code moderne. Le pont est mécanique, il ne
-- suppose rien, et il se mesure — cf. § 4.
--
-- CE QUE CE FICHIER N'ÉCRIT PAS
-- ==============================
-- Rien dans `atom`, rien dans `membership`, rien dans `c54_*`. Il produit une
-- table de correspondance que `cog1954/seine_et_oise.py` consommera pour viser
-- le bon code. La décision d'appariement reste au script, la traduction reste
-- ici : chacun fait ce qu'il sait faire.
--
-- Prérequis : `communes.sql § 20` (cm_commune, cm_atome).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set date_1954 '1954-05-10'
\set date_now  '2012-01-01'

\echo ''
\echo '============================================================'
\echo ' Le pont entre la numérotation de 1954 et la moderne'
\echo '============================================================'

DO $$
BEGIN
    IF to_regclass('histgis.cm_commune') IS NULL
       OR to_regclass('histgis.cm_atome') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/communes.sql § 20.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Les deux départements disparus, tels que 1954 les connaît
--
-- On les repère par le PRÉFIXE du code, pas par une liste de communes : c'est
-- la seule information dont on dispose avant d'avoir construit le pont.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p78_1954;
CREATE TABLE p78_1954 AS
SELECT DISTINCT c.code                              AS code_1954,
       left(c.code, 2)                              AS dep_1954
FROM   cm_commune c
WHERE  daterange(c.valid_from, c.valid_to, '[)') @> :'date_1954'::date
  AND  left(c.code, 2) IN ('78', '75');

CREATE INDEX p78_1954_idx ON p78_1954 (code_1954);

\echo ''
\echo '-- 1. communes vivantes au 10 mai 1954 dans les deux départements'
SELECT dep_1954,
       CASE dep_1954 WHEN '78' THEN 'Seine-et-Oise'
                     WHEN '75' THEN 'Seine' END     AS nom,
       count(*)                                     AS communes
FROM   p78_1954 GROUP BY dep_1954 ORDER BY dep_1954;

-- ---------------------------------------------------------------------------
-- 2. L'atome de chacune, puis le code moderne de cet atome
--
-- `cm_atome` est une UNION ALL : un code peut porter plusieurs atomes. On
-- compte au lieu de joindre naïvement — la faute évitée dans `58` et `66`.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p78_pont;
CREATE TABLE p78_pont AS
WITH atome_1954 AS (
    SELECT v.code_1954, v.dep_1954, a.atom_id
    FROM   p78_1954 v
    JOIN   cm_atome a ON a.code = v.code_1954
),
-- Le code « moderne » est celui que porte l'atome à une date où la
-- numérotation actuelle est en vigueur. 2012 est la borne haute de la base.
moderne AS (
    SELECT a.atom_id, a.code AS code_moderne
    FROM   cm_atome a
    JOIN   cm_commune c ON c.code = a.code
    WHERE  daterange(c.valid_from, c.valid_to, '[)') @> :'date_now'::date
)
SELECT x.code_1954,
       x.dep_1954,
       x.atom_id,
       m.code_moderne
FROM   atome_1954 x
LEFT   JOIN moderne m ON m.atom_id = x.atom_id;

CREATE INDEX p78_pont_1954_idx    ON p78_pont (code_1954);
CREATE INDEX p78_pont_moderne_idx ON p78_pont (code_moderne);

\echo ''
\echo '-- 2. le pont, par département'
SELECT dep_1954,
       count(DISTINCT code_1954)                                AS codes_1954,
       count(DISTINCT code_1954) FILTER (WHERE code_moderne IS NOT NULL)
                                                                AS avec_un_code_moderne,
       count(DISTINCT code_moderne)                             AS codes_modernes,
       count(DISTINCT atom_id)                                  AS atomes
FROM   p78_pont GROUP BY dep_1954 ORDER BY dep_1954;

-- ---------------------------------------------------------------------------
-- 3. Les cas où le pont n'est pas une bijection
--
-- Ils ne sont pas des défauts : une fusion postérieure fait converger deux
-- codes de 1954 vers un seul code moderne, et c'est exact. Mais ils rendent la
-- traduction ambiguë DANS L'AUTRE SENS — du moderne vers 1954 — qui est
-- justement le sens dont l'appariement a besoin. On les compte pour savoir
-- combien de lignes seront concernées.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3. ambiguïtés du sens moderne -> 1954 (fusions postérieures)'
SELECT count(*)                                     AS codes_modernes_ambigus,
       sum(n)                                       AS codes_1954_concernes
FROM  (SELECT code_moderne, count(DISTINCT code_1954) AS n
       FROM   p78_pont WHERE code_moderne IS NOT NULL
       GROUP  BY code_moderne HAVING count(DISTINCT code_1954) > 1) x;

\echo ''
\echo '   dix exemples — plusieurs communes de 1954 sous un code d''aujourd''hui :'
SELECT code_moderne, count(DISTINCT code_1954) AS n,
       string_agg(DISTINCT code_1954, ',' ORDER BY code_1954) AS codes_1954
FROM   p78_pont WHERE code_moderne IS NOT NULL
GROUP  BY code_moderne HAVING count(DISTINCT code_1954) > 1
ORDER  BY n DESC, code_moderne LIMIT 10;

\echo ''
\echo '   et les communes de 1954 sans code moderne — disparues sans successeur'
\echo '   identifiable, ou absentes de cm_atome :'
SELECT dep_1954, count(*) AS sans_code_moderne
FROM   p78_pont WHERE code_moderne IS NULL
GROUP  BY dep_1954 ORDER BY dep_1954;

-- ---------------------------------------------------------------------------
-- 4. LE CONTRÔLE : le pont dit-il la même chose que la géographie ?
--
-- Un pont mécanique se vérifie. Le département moderne d'une commune de
-- Seine-et-Oise doit être l'un des SIX successeurs, et celui d'une commune de
-- la Seine l'un des QUATRE. Un code moderne hors de ces listes signalerait que
-- l'atome fait passer la commune par un successeur qu'elle n'a jamais eu.
--
-- Ce contrôle ne doit RIEN au pont lui-même : les successeurs sont un fait
-- historique, pas une sortie de la base.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 4. contrôle : le département moderne est-il un successeur légitime ?'
SELECT p.dep_1954,
       left(p.code_moderne, 2)                      AS dep_moderne,
       count(DISTINCT p.code_1954)                  AS communes,
       CASE
         WHEN p.dep_1954 = '78'
              AND left(p.code_moderne, 2) IN ('78','91','92','93','94','95')
              THEN 'successeur légitime'
         WHEN p.dep_1954 = '75'
              AND left(p.code_moderne, 2) IN ('75','92','93','94')
              THEN 'successeur légitime'
         ELSE '*** INATTENDU ***'
       END                                          AS verdict
FROM   p78_pont p WHERE p.code_moderne IS NOT NULL
GROUP  BY 1, 2, 4 ORDER BY 1, 3 DESC;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM p78_pont p
     WHERE p.code_moderne IS NOT NULL
       AND NOT ((p.dep_1954 = '78' AND left(p.code_moderne, 2)
                     IN ('78','91','92','93','94','95'))
             OR (p.dep_1954 = '75' AND left(p.code_moderne, 2)
                     IN ('75','92','93','94')));
    IF n > 0 THEN
        RAISE WARNING 'CONTRÔLE : % communes atterrissent hors des successeurs '
                      'connus — le pont est à examiner avant usage.', n;
    ELSE
        RAISE NOTICE 'Contrôle : tous les codes modernes tombent dans un '
                     'département successeur légitime.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5. Export
-- ---------------------------------------------------------------------------
\copy (SELECT code_1954, dep_1954, atom_id, coalesce(code_moderne, '') AS code_moderne FROM p78_pont ORDER BY code_1954, code_moderne) TO 'cog1954/pont_departements_disparus.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo 'cog1954/pont_departements_disparus.csv écrit.'
\echo ''
\echo 'Enchaîner :'
\echo '   python3 cog1954/seine_et_oise.py               # à blanc'
\echo '   python3 cog1954/seine_et_oise.py --appliquer'
\echo '   psql -d histgis -v etape=66 -f  sql/recensements.sql'
\echo '   psql -d histgis -1 -v etape=67 -f sql/recensements.sql'
\echo '   psql -d histgis -1 -v etape=68 -f sql/recensements.sql'
\echo ''
\echo '============================================================'
\echo ' Rien n''a été écrit dans le modèle.'
\echo '============================================================'
-- fin du § 69
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 96 — ancien 96_jalons_lecture_absurde.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e96
-- ============================================================================
-- histgis — recensements.sql § 96 : la géométrie juge les jalons
--                                           de 1954 et de 1968
--
--   psql -d histgis -v etape=96 -f sql/recensements.sql                 (à blanc)
--   psql -d histgis -1 -v appliquer=1 -v etape=96 -f sql/recensements.sql
--
-- Puis, parce qu'ils lisent les jalons dans `membership` :
--   psql -d histgis -1 -v etape=81 -f sql/trous_reports.sql
--   psql -d histgis -1 -v etape=93 -f sql/trous_reports.sql
--   psql -d histgis -1 -v etape=95 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`, et SEULEMENT sur les lignes de `59` et de `68`
-- (celles de `c68_trace` et de `c54_trace`). Tout est tracé dans `p96_trace` ;
-- le passage précédent est défait avant d'écrire, et le JUGEMENT est rendu
-- sur les lectures brutes, reconstituées depuis la trace : le fichier donne
-- donc le même verdict à blanc, après un premier passage ou sur une base neuve.
--
-- CE QUI L'A FAIT ÉCRIRE — 23 septembre 2026
-- ==========================================
-- Mesuré sur l'export de la carte (`sorties/diag_comblements_2026-09-23/`) :
-- les communes à plus de 15 km de tout autre membre de leur canton sont
--
--     1940 : 9      1950 (`93`) : 9      1954 : 158
--     1968-1972 : 446                     1999 : 3
--
-- Les comblements (`93`, `95`) sont propres ; les deux JALONS ne le sont pas,
-- et `81` prolonge celui de 1968 jusqu'au premier acte sans jamais le
-- confronter à l'autre bout. 804 communes ont en 1968 un canton qui contredit
-- 1954 (ou 1940) ET 1999 alors que ceux-ci s'accordent ; 84 % ne diffèrent
-- que d'UN chiffre, et les couples sont ceux de l'OCR : 3/5, 3/8, 6/8, 0/9.
-- Laon « dans » Sains-Richaumont, Montluçon « dans » Ébreuil, La Salle-les-
-- Alpes « dans » Orpierre à 95 km. Et Lamastre, chef-lieu de SON canton, lue
-- « 3 19 » au lieu de « 3 10 » dans le fascicule de 1954 (p. 132) : placée à
-- Saint-Péray en 1954, donc en désaccord avec 1940, donc laissée vide par `93`
-- de 1941 à 1953 — la commune disparaît de la carte pendant treize ans.
--
-- `71` avait mesuré ces lectures pour 1954 (227 « transferts » SÉPARÉS sur
-- 311) ; il ne corrigeait rien, et le jalon les a gardées. *Un diagnostic qui
-- n'entre pas dans la chaîne ne protège que celui qui le relit.*
--
-- LA RÈGLE — trois arbitres indépendants, comme le séparateur de 1954
-- ====================================================================
-- Une ligne de jalon est ABSURDE quand :
--   * la commune ne TOUCHE pas son canton lu (aucun membre à moins de
--     :seuil_contigu m, distance entre polygones, `atom_geom`, Lambert 93) —
--     le canton étant pris dans son EMPRISE : l'union de ses membres aux
--     quatre dates (1940, 1954, 1968, 1999). Un jalon ne lit que 79 % des
--     communes en 1954 : le voisin qui ferait la jonction manque souvent à la
--     date même, pas dans l'emprise ;
--   * ET son canton n'est confirmé par AUCUN bout attesté — 1940 (TRF-GIS),
--     l'autre jalon, 1999 (COG) ; faute de tout bout, il faut :seuil_sans_bout m.
-- Une île loin de son chef-lieu mais confirmée par 1940 n'est donc pas
-- absurde : c'est `loin_confirme`, compté et laissé.
--
-- PREMIER PASSAGE À BLANC, 23 septembre 2026 : le seuil était de 5 km, celui
-- que `71` appelait « éloigné ». Lamastre n'est pas sortie : Saint-Péray est à
-- moins de 5 km de son bord. **Un vrai transfert se fait vers un canton
-- CONTIGU** — c'est l'argument même de `71` —, et l'exiger ne coûte rien à la
-- prudence tant que le bout attesté protège les lectures confirmées.
--
-- Une ligne absurde est CORRIGÉE si un canton EXISTANT À LA DATE du jalon,
-- et un seul, satisfait à la fois :
--   A1 la GÉOMÉTRIE — son emprise touche la commune (≤ :seuil_contigu m) ;
--   A2 la LECTURE   — son numéro ne diffère du numéro lu que d'un chiffre,
--                     ou il porte le nom de la commune (chef-lieu) ;
--   A3 un BOUT      — 1940, l'autre jalon ou 1999 le donne.
-- Sinon elle est RETIRÉE : un trou déclaré plutôt qu'un canton faux. C'est la
-- préférence du dépôt, et un retrait ne coûte que l'année du jalon et le
-- report de `81`, qu'un canton faux coûtait tout autant.
--
-- Aucun arbitre ne suffit seul. La géométrie seule prendrait n'importe quel
-- voisin ; la lecture seule, n'importe quel numéro voisin ; un bout seul
-- reviendrait à reporter. C'est leur CONJONCTION qui fait une correction,
-- exactement comme la nomenclature et le dictionnaire de noms arbitrent
-- ensemble le séparateur relâché de 1954.
--
-- CE QUE LE FICHIER NE TOUCHE PAS
-- ===============================
--   * les FRACTIONS (`atome#canton`) : leur identifiant porte le canton lu ;
--     le corriger serait renommer un atome. Comptées au § 4.
--   * les lignes des autres fichiers au même instant (`60` Forbach-II, `87`
--     Seine…) : elles servent de voisins, jamais de cibles.
--   * les échanges croisés entre deux cantons CONTIGUS (Falaise-Nord/Sud,
--     Issoudun) : chaque ligne est géographiquement plausible, la distance ne
--     les voit pas. Ils restent au § 5 de `71`.
--
-- Prérequis : `05` (atom_geom), `24` (couche 1999), `59` et `68` (les jalons).
-- Place dans la chaîne : après `87`/`88`, avant `72` — donc avant `79`, `81`,
-- `93` et `95`, qui lisent les jalons.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set seuil_sans_bout 15000
\set seuil_contigu   1000

\echo ''
\echo '============================================================'
\echo ' 96 — les jalons de 1954 et 1968 jugés par la géométrie'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.c68_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 59.';
    END IF;
    IF to_regclass('histgis.c54_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 68.';
    END IF;
    IF to_regclass('histgis.atom_geom') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : atom_geom (sql/socle.sql § 05).';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> DATE '1999-06-01') THEN
        RAISE EXCEPTION 'PRÉREQUIS : la couche 1999 est vide (sql/cantons.sql § 24).';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS p96_trace (
    membership_id bigint   NOT NULL,
    jalon         smallint NOT NULL,    -- 1954 | 1968
    atom_id       text     NOT NULL,
    unit_lu       text     NOT NULL,    -- la lecture du fascicule
    unit_pose     text,                 -- le canton corrigé ; NULL si retiré
    valid_from    date     NOT NULL,
    valid_to      date     NOT NULL,
    action        text     NOT NULL CHECK (action IN ('corrige', 'retire')),
    pose          timestamptz NOT NULL DEFAULT now()
);

-- Normalisation des noms pour l'arbitre « chef-lieu ». Sans `unaccent`, pour
-- ne pas ajouter une dépendance d'extension à la chaîne.
CREATE OR REPLACE FUNCTION p96_norme(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT btrim(regexp_replace(
             translate(upper(coalesce(t, '')),
                       'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-',
                       'AAAAACEEEEIIIINOOOOOUUUUY   '),
             '\s+', ' ', 'g'))
$f$;

-- ---------------------------------------------------------------------------
-- 1. Les lectures BRUTES, reconstituées
--
-- Ce qui est en base peut déjà porter un passage de ce fichier. On rend donc
-- à chaque ligne corrigée son canton lu, et on réintègre les lignes retirées,
-- depuis `p96_trace`. Le jugement ne lit que cette table : il ne dépend pas
-- de l'état laissé par le passage précédent.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p96_ligne;
CREATE TABLE p96_ligne AS
WITH jalon AS (
    SELECT 1954::smallint AS jalon, DATE '1954-06-01' AS d, 'c54' AS src, cle
      FROM c54_trace WHERE quoi = 'membership'
    UNION ALL
    SELECT 1968::smallint, DATE '1968-06-01', 'c68', cle
      FROM c68_trace WHERE quoi = 'membership'
)
SELECT j.jalon, j.d, m.atom_id,
       coalesce(t.unit_lu, m.unit_id) AS unit_lu,
       m.valid_from, m.valid_to
FROM   jalon j
JOIN   membership m ON m.membership_id::text = j.cle AND m.niveau = 'canton'
LEFT   JOIN p96_trace t ON t.membership_id = m.membership_id
                       AND t.action = 'corrige'
UNION ALL
SELECT t.jalon, CASE t.jalon WHEN 1954 THEN DATE '1954-06-01'
                             ELSE DATE '1968-06-01' END,
       t.atom_id, t.unit_lu, t.valid_from, t.valid_to
FROM   p96_trace t
WHERE  t.action = 'retire';

CREATE INDEX p96_ligne_idx ON p96_ligne (jalon, atom_id);

\echo ''
\echo '-- 1. lectures brutes des deux jalons'
SELECT jalon, count(*) AS lignes,
       count(*) FILTER (WHERE atom_id LIKE '%#%') AS dont_fractions
FROM   p96_ligne GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 2. L'état cantonal aux quatre dates, et les membres géométrés
--
-- 1940 et 1999 : tel qu'en base (ni `79`, ni `81`, ni `93`, ni `95` n'y
-- touchent). 1954 et 1968 : les lectures brutes du § 1, plus les lignes des
-- AUTRES fichiers au même instant (Seine, Forbach-II…).
-- La base d'un atome-fraction est sa commune : une fraction de X dans le
-- canton C dit que X touche C.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p96_etat;
CREATE TABLE p96_etat AS
SELECT d, split_part(atom_id, '#', 1) AS base, atom_id, unit_id
FROM (
    SELECT DATE '1940-06-01' AS d, atom_id, unit_id FROM membership
     WHERE niveau = 'canton' AND periode @> DATE '1940-06-01'
    UNION ALL
    SELECT DATE '1999-06-01', atom_id, unit_id FROM membership
     WHERE niveau = 'canton' AND periode @> DATE '1999-06-01'
    UNION ALL
    SELECT d, atom_id, unit_lu FROM p96_ligne
    UNION ALL
    SELECT x.d, m.atom_id, m.unit_id
    FROM   (VALUES (DATE '1954-06-01'), (DATE '1968-06-01')) x(d)
    JOIN   membership m ON m.niveau = 'canton' AND m.periode @> x.d
    WHERE  NOT EXISTS (SELECT 1 FROM c54_trace t
                        WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text)
      AND  NOT EXISTS (SELECT 1 FROM c68_trace t
                        WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text)
) s;

CREATE INDEX p96_etat_idx ON p96_etat (base, d);

DROP TABLE IF EXISTS p96_membre;
CREATE TABLE p96_membre AS
SELECT e.d, e.unit_id, e.base, g.geom
FROM   p96_etat e JOIN atom_geom g ON g.atom_id = e.base;

CREATE INDEX p96_membre_u_idx ON p96_membre (d, unit_id);
CREATE INDEX p96_membre_g_idx ON p96_membre USING gist (geom);
-- L'emprise : le canton à toutes les dates, sans la date.
DROP TABLE IF EXISTS p96_emprise;
CREATE TABLE p96_emprise AS
SELECT DISTINCT unit_id, base FROM p96_etat;
ALTER TABLE p96_emprise ADD COLUMN geom geometry;
UPDATE p96_emprise e SET geom = g.geom FROM atom_geom g WHERE g.atom_id = e.base;
DELETE FROM p96_emprise WHERE geom IS NULL;
CREATE INDEX p96_emprise_u_idx ON p96_emprise (unit_id);
CREATE INDEX p96_emprise_g_idx ON p96_emprise USING gist (geom);
ANALYZE p96_etat; ANALYZE p96_membre; ANALYZE p96_emprise;

\echo ''
\echo '-- 2. membres géométrés, par date'
SELECT d, count(*) AS lignes, count(DISTINCT unit_id) AS cantons
FROM   p96_membre GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 3. LE TÉMOIN — la même mesure sur les deux couches de référence
--
-- Combien de lignes de 1940 et de 1999 ne touchent pas l'emprise de leur
-- canton (:seuil_contigu m) ? C'est le bruit de fond — îles, enclaves, polygones
-- GEOFLA partagés — auquel les jalons doivent être ramenés.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3. témoin : lignes sans voisin de leur canton, 1940 et 1999'
SELECT a.d,
       count(*)                                          AS lignes,
       count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM p96_emprise b
            WHERE b.unit_id = a.unit_id AND b.base <> a.base
              AND ST_DWithin(a.geom, b.geom, :seuil_contigu)))
                                                         AS sans_voisin
FROM   p96_membre a
WHERE  a.d IN (DATE '1940-06-01', DATE '1999-06-01')
  AND  EXISTS (SELECT 1 FROM p96_emprise b
                WHERE b.unit_id = a.unit_id AND b.base <> a.base)
GROUP  BY a.d ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 3 bis. LES LECTURES QUI SE PORTENT GARANTES LES UNES DES AUTRES
--
-- Ajouté le 20 octobre 2026, sur Saint-Rambert-en-Bugey. Le jalon de 1968 lit
-- « 26 » (Pont-de-Vaux, en Bresse) pour trois voisines du Bugey —
-- Saint-Rambert, Oncieu, Nivollet-Montgriffon — au lieu de « 28 »
-- (Saint-Rambert). L'emprise de 0126 contenait donc ces trois lectures, et
-- chacune « touchait » Pont-de-Vaux par les deux autres : classées `contigu`,
-- jamais jugées. Saint-Rambert restait sans canton de 1941 à 1998.
--
-- Règle : une lecture qu'AUCUN bout ne confirme ne se fait garantir que par
-- un voisin SÛR — ligne de 1940, de 1999, d'un autre fichier, ou lecture de
-- jalon confirmée. Les lectures non confirmées d'un même canton forment des
-- grappes de voisines ; une grappe est rattachée si l'un de ses membres touche
-- l'emprise SÛRE du canton. Si le canton n'a aucun membre sûr (créé entre
-- 1954 et 1968 et disparu avant 1999), rien ne change : ses lectures se
-- garantissent entre elles, comme avant.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p96_ligne_conf;
CREATE TABLE p96_ligne_conf AS
SELECT l.*, g.geom,
       EXISTS (SELECT 1 FROM p96_etat e
                WHERE e.base = l.atom_id AND e.d <> l.d AND e.unit_id = l.unit_lu
                  AND e.d IN (DATE '1940-06-01', DATE '1954-06-01',
                              DATE '1968-06-01', DATE '1999-06-01')) AS confirme
FROM   p96_ligne l LEFT JOIN atom_geom g ON g.atom_id = l.atom_id
WHERE  l.atom_id NOT LIKE '%#%';

DROP TABLE IF EXISTS p96_emprise_sure;
CREATE TABLE p96_emprise_sure AS
SELECT DISTINCT e.unit_id, e.base, g.geom
FROM   p96_etat e JOIN atom_geom g ON g.atom_id = e.base
WHERE  NOT EXISTS (SELECT 1 FROM p96_ligne_conf c
                    WHERE c.d = e.d AND c.atom_id = e.atom_id AND c.unit_lu = e.unit_id
                      AND NOT c.confirme);
CREATE INDEX p96_emprise_sure_u_idx ON p96_emprise_sure (unit_id);
CREATE INDEX p96_emprise_sure_g_idx ON p96_emprise_sure USING gist (geom);

DROP TABLE IF EXISTS p96_grappe;
CREATE TABLE p96_grappe AS
SELECT jalon, d, atom_id, unit_lu, geom,
       ST_ClusterDBSCAN(geom, eps := :seuil_contigu, minpoints := 1)
           OVER (PARTITION BY jalon, unit_lu) AS grappe
FROM   p96_ligne_conf WHERE NOT confirme AND geom IS NOT NULL;
ALTER TABLE p96_grappe ADD COLUMN rattachee boolean;
UPDATE p96_grappe x SET rattachee = EXISTS (
    SELECT 1 FROM p96_grappe y JOIN p96_emprise_sure b
      ON b.unit_id = y.unit_lu AND b.base <> y.atom_id
     AND ST_DWithin(y.geom, b.geom, :seuil_contigu)
    WHERE y.jalon = x.jalon AND y.unit_lu = x.unit_lu AND y.grappe = x.grappe)
  OR NOT EXISTS (SELECT 1 FROM p96_emprise_sure b
                  WHERE b.unit_id = x.unit_lu AND b.base <> x.atom_id);

\echo ''
\echo '-- 3 bis. lectures non confirmées dont la grappe ne touche aucun membre sûr'
SELECT jalon, count(*) AS lignes, count(DISTINCT (unit_lu, grappe)) AS grappes
FROM   p96_grappe WHERE NOT rattachee GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 4. La mesure, ligne à ligne
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p96_mesure;
CREATE TABLE p96_mesure AS
WITH l AS (
    SELECT l.*, g.geom,
           (SELECT count(*) FROM p96_emprise b
             WHERE b.unit_id = l.unit_lu
               AND b.base <> l.atom_id)                       AS n_autres,
           EXISTS (SELECT 1 FROM p96_emprise b
                    WHERE b.unit_id = l.unit_lu
                      AND b.base <> l.atom_id
                      AND ST_DWithin(g.geom, b.geom, :seuil_contigu))
           -- 3 bis : une lecture non confirmée dont la grappe n'est rattachée
           -- à aucun membre sûr n'est pas « proche »
           AND NOT EXISTS (SELECT 1 FROM p96_grappe x
                            WHERE x.jalon = l.jalon AND x.atom_id = l.atom_id
                              AND NOT x.rattachee)                AS proche,
           ARRAY(SELECT DISTINCT e.unit_id FROM p96_etat e
                  WHERE e.base = l.atom_id AND e.d <> l.d
                    AND e.d IN (DATE '1940-06-01', DATE '1954-06-01',
                                DATE '1968-06-01', DATE '1999-06-01')
                  ORDER BY 1)                                 AS bouts
    FROM   p96_ligne l
    LEFT   JOIN atom_geom g ON g.atom_id = l.atom_id
    WHERE  l.atom_id NOT LIKE '%#%'
)
SELECT l.jalon, l.d, l.atom_id, l.unit_lu, l.valid_from, l.valid_to,
       l.n_autres, l.proche, l.bouts,
       l.unit_lu = ANY (l.bouts)                               AS lu_confirme,
       CASE WHEN l.geom IS NULL OR l.proche OR l.n_autres = 0 THEN NULL
            ELSE (SELECT round(min(ST_Distance(l.geom, b.geom))::numeric)
                    FROM p96_emprise b
                   WHERE b.unit_id = l.unit_lu
                     AND b.base <> l.atom_id)
       END                                                     AS d_lu_m,
       l.geom
FROM   l;

ALTER TABLE p96_mesure ADD COLUMN classe text;
UPDATE p96_mesure SET classe = CASE
    WHEN geom IS NULL                               THEN 'sans_geometrie'
    WHEN n_autres = 0                               THEN 'seul_dans_son_canton'
    WHEN proche                                     THEN 'contigu'
    WHEN lu_confirme                                THEN 'loin_confirme'
    WHEN cardinality(bouts) > 0                     THEN 'absurde'
    WHEN d_lu_m > :seuil_sans_bout                  THEN 'absurde'
    ELSE                                                 'douteux_sans_bout'
END;

\echo ''
\echo '-- 4. les lignes des jalons, par classe (fractions exclues)'
SELECT jalon, classe, count(*) AS lignes
FROM   p96_mesure GROUP BY 1, 2 ORDER BY 1, 3 DESC;

-- ---------------------------------------------------------------------------
-- 5. Les candidats d'une ligne absurde, et leurs trois arbitres
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p96_candidat;
CREATE TABLE p96_candidat AS
WITH abs AS (SELECT * FROM p96_mesure WHERE classe = 'absurde'),
cand AS (
    SELECT a.jalon, a.atom_id, unnest(a.bouts) AS unit_id FROM abs a
    UNION
    SELECT a.jalon, a.atom_id, b.unit_id
    FROM   abs a JOIN p96_emprise b
      ON   b.base <> a.atom_id
     AND   ST_DWithin(a.geom, b.geom, :seuil_contigu)
)
SELECT c.jalon, c.atom_id, a.unit_lu, c.unit_id,
       -- A1 la géométrie
       -- A0 le canton existe à la date du jalon (un canton de 1999 créé en
       --    1973 ne corrige pas une lecture de 1954)
       EXISTS (SELECT 1 FROM p96_etat e
                WHERE e.d = a.d AND e.unit_id = c.unit_id)              AS a0_existe,
       EXISTS (SELECT 1 FROM p96_emprise b
                WHERE b.unit_id = c.unit_id AND b.base <> a.atom_id
                  AND ST_DWithin(a.geom, b.geom, :seuil_contigu))      AS a1_contigu,
       -- A2 la lecture : un seul chiffre du numéro, ou le nom du chef-lieu
       (length(c.unit_id) = length(a.unit_lu)
        AND left(c.unit_id, 2) = left(a.unit_lu, 2)
        AND (substr(c.unit_id, 3, 1) = substr(a.unit_lu, 3, 1))::int
          + (substr(c.unit_id, 4, 1) = substr(a.unit_lu, 4, 1))::int = 1) AS a2_un_chiffre,
       (p96_norme(coalesce(
            (SELECT v.nom FROM unit_version v
              WHERE v.unit_id = c.unit_id AND v.periode @> a.d LIMIT 1),
            (SELECT u.nom FROM unit u WHERE u.unit_id = c.unit_id)))
          || ' ') LIKE p96_norme(n.nom) || ' %'                       AS a2_chef_lieu,
       -- A3 un bout attesté
       c.unit_id = ANY (a.bouts)                                        AS a3_bout
FROM   cand c
JOIN   abs a ON a.jalon = c.jalon AND a.atom_id = c.atom_id
LEFT   JOIN atom t ON t.atom_id = a.atom_id
LEFT   JOIN noms_geofla n ON n.insee = t.insee_geofla
WHERE  c.unit_id <> a.unit_lu;

DROP TABLE IF EXISTS p96_decision;
CREATE TABLE p96_decision AS
WITH ok AS (
    SELECT jalon, atom_id,
           count(*) FILTER (WHERE a0_existe AND a1_contigu AND a3_bout
                              AND (a2_un_chiffre OR coalesce(a2_chef_lieu, false))) AS n_ok,
           min(unit_id) FILTER (WHERE a0_existe AND a1_contigu AND a3_bout
                              AND (a2_un_chiffre OR coalesce(a2_chef_lieu, false))) AS unit_ok,
           bool_or(a0_existe AND a1_contigu AND a3_bout)                                         AS voisin_confirme
    FROM   p96_candidat GROUP BY 1, 2
)
SELECT m.jalon, m.atom_id, m.unit_lu, m.valid_from, m.valid_to, m.d_lu_m, m.bouts,
       CASE WHEN o.n_ok = 1 THEN 'corrige' ELSE 'retire' END   AS action,
       CASE WHEN o.n_ok = 1 THEN o.unit_ok END                 AS unit_pose,
       CASE WHEN o.n_ok = 1        THEN 'trois arbitres, un seul canton'
            WHEN o.n_ok > 1        THEN 'plusieurs cantons satisfont les trois arbitres'
            WHEN o.voisin_confirme THEN 'voisin confirmé par un bout, numéro trop éloigné'
            WHEN cardinality(m.bouts) = 0 THEN 'aucun bout attesté'
            ELSE 'aucun canton contigu confirmé par un bout'
       END                                                     AS motif
FROM   p96_mesure m
LEFT   JOIN ok o ON o.jalon = m.jalon AND o.atom_id = m.atom_id
WHERE  m.classe = 'absurde';

\echo ''
\echo '-- 5. décision, par jalon'
SELECT jalon, action, motif, count(*) AS lignes
FROM   p96_decision GROUP BY 1, 2, 3 ORDER BY 1, 2, 4 DESC;

\echo ''
\echo '-- 5 bis. les corrections : couples lu → posé les plus fréquents'
SELECT jalon, right(unit_lu, 2) AS lu, right(unit_pose, 2) AS pose, count(*) AS n
FROM   p96_decision WHERE action = 'corrige'
GROUP  BY 1, 2, 3 ORDER BY n DESC LIMIT 15;

\echo ''
\echo '-- 5 ter. contrôles nommés (Lamastre 07129, Laon 02408, Holnon 02382,'
\echo '         Montluçon 03185, La Salle-les-Alpes 05161)'
SELECT d.jalon, t.insee_geofla AS insee, n.nom, d.unit_lu, d.action, d.unit_pose,
       d.d_lu_m, d.motif
FROM   p96_decision d
JOIN   atom t ON t.atom_id = d.atom_id
LEFT   JOIN noms_geofla n ON n.insee = t.insee_geofla
WHERE  t.insee_geofla IN ('07129', '02408', '02382', '03185', '05161')
ORDER  BY 2, 1;
-- Attendu : Lamastre 1954 corrigée 0719 → 0710 ; Holnon 1968 corrigée
-- 0235 → 0233 ; La Salle-les-Alpes 1968 corrigée 0515 → 0513.

\echo ''
\echo '-- 5 quater. les 20 retraits les plus lointains'
SELECT d.jalon, t.insee_geofla AS insee, n.nom, d.unit_lu,
       round(d.d_lu_m / 1000.0, 1) AS km, d.bouts, d.motif
FROM   p96_decision d
JOIN   atom t ON t.atom_id = d.atom_id
LEFT   JOIN noms_geofla n ON n.insee = t.insee_geofla
WHERE  d.action = 'retire'
ORDER  BY d.d_lu_m DESC NULLS LAST LIMIT 20;

-- ---------------------------------------------------------------------------
-- 6. L'ÉCRITURE — sous -v appliquer=1 seulement
-- ---------------------------------------------------------------------------
\if :{?appliquer}

-- 6 a. Défaire le passage précédent.
--
-- Une correction se défait en place. Un retrait se défait en reposant la
-- ligne — si la place est libre : `59` ou `68` rejoués depuis l'ont peut-être
-- déjà reposée — et en rendant son nouvel identifiant à la trace et à la
-- qualité du fichier d'origine, sans quoi le prochain rejeu de `59`/`68` ne
-- la retrouverait pas.
UPDATE membership m
   SET unit_id = t.unit_lu
  FROM p96_trace t
 WHERE t.action = 'corrige'
   AND m.membership_id = t.membership_id
   AND m.unit_id = t.unit_pose;

DO $$
DECLARE r record; nouveau bigint;
BEGIN
    FOR r IN SELECT * FROM p96_trace WHERE action = 'retire' LOOP
        IF NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'
                          AND m.periode && daterange(r.valid_from, r.valid_to, '[)')) THEN
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            VALUES (r.atom_id, r.unit_lu, 'canton', r.valid_from, r.valid_to)
            RETURNING membership_id INTO nouveau;
            IF r.jalon = 1954 THEN
                UPDATE c54_trace SET cle = nouveau::text
                 WHERE quoi = 'membership' AND cle = r.membership_id::text;
                UPDATE c54_qualite SET membership_id = nouveau
                 WHERE membership_id = r.membership_id;
            ELSE
                UPDATE c68_trace SET cle = nouveau::text
                 WHERE quoi = 'membership' AND cle = r.membership_id::text;
                UPDATE c68_qualite SET membership_id = nouveau
                 WHERE membership_id = r.membership_id;
            END IF;
        END IF;
    END LOOP;
END $$;

TRUNCATE p96_trace;

-- 6 b. Garde-fou : chaque décision retrouve sa ligne, une et une seule.
DROP TABLE IF EXISTS p96_cible;
CREATE TABLE p96_cible AS
SELECT d.*, m.membership_id
FROM   p96_decision d
JOIN   membership m ON m.atom_id = d.atom_id AND m.niveau = 'canton'
                   AND m.valid_from = d.valid_from AND m.valid_to = d.valid_to
                   AND m.unit_id = d.unit_lu
WHERE  EXISTS (SELECT 1 FROM c54_trace t WHERE d.jalon = 1954
                  AND t.quoi = 'membership' AND t.cle = m.membership_id::text)
   OR  EXISTS (SELECT 1 FROM c68_trace t WHERE d.jalon = 1968
                  AND t.quoi = 'membership' AND t.cle = m.membership_id::text);

DO $$
DECLARE n_dec bigint; n_cib bigint; n_dbl bigint;
BEGIN
    SELECT count(*) INTO n_dec FROM p96_decision;
    SELECT count(*), count(*) - count(DISTINCT (jalon, atom_id))
      INTO n_cib, n_dbl FROM p96_cible;
    IF n_cib <> n_dec OR n_dbl > 0 THEN
        RAISE EXCEPTION 'GARDE-FOU : % décisions, % lignes retrouvées (% en double). '
            'La base ne porte pas les lectures que le § 1 a reconstituées.',
            n_dec, n_cib, n_dbl;
    END IF;
    -- l'alarme sur l'effectif, celle de `42` : ce fichier corrige des
    -- lectures, il ne refait pas un jalon
    IF n_dec > 3000 THEN
        RAISE EXCEPTION 'GARDE-FOU : % lignes jugées absurdes — plus de 3 000, '
            'c''est la règle qui est fausse, pas les jalons.', n_dec;
    END IF;
END $$;

-- 6 c. Écrire, et tracer.
WITH maj AS (
    UPDATE membership m
       SET unit_id = c.unit_pose
      FROM p96_cible c
     WHERE c.action = 'corrige' AND m.membership_id = c.membership_id
    RETURNING m.membership_id
)
INSERT INTO p96_trace (membership_id, jalon, atom_id, unit_lu, unit_pose,
                       valid_from, valid_to, action)
SELECT c.membership_id, c.jalon, c.atom_id, c.unit_lu, c.unit_pose,
       c.valid_from, c.valid_to, 'corrige'
FROM   p96_cible c JOIN maj USING (membership_id);

WITH sup AS (
    DELETE FROM membership m
     USING p96_cible c
     WHERE c.action = 'retire' AND m.membership_id = c.membership_id
    RETURNING m.membership_id
)
INSERT INTO p96_trace (membership_id, jalon, atom_id, unit_lu, unit_pose,
                       valid_from, valid_to, action)
SELECT c.membership_id, c.jalon, c.atom_id, c.unit_lu, NULL,
       c.valid_from, c.valid_to, 'retire'
FROM   p96_cible c JOIN sup USING (membership_id);

ANALYZE membership;

\echo ''
\echo '-- 6. écrit'
SELECT jalon, action, count(*) FROM p96_trace GROUP BY 1, 2 ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 7. RECETTES
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 7 a. une ligne corrigée qui ne touche pas son nouveau canton (doit valoir 0)'
SELECT count(*) FROM p96_trace t
JOIN   atom_geom g ON g.atom_id = t.atom_id
WHERE  t.action = 'corrige'
  AND  NOT EXISTS (
         SELECT 1 FROM p96_emprise b
          WHERE b.unit_id = t.unit_pose AND b.base <> t.atom_id
            AND ST_DWithin(g.geom, b.geom, :seuil_contigu));

\echo ''
\echo '-- 7 b. 1940 et 1999 intacts (écarts à 0)'
SELECT (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1940-06-01')
     - (SELECT count(*) FROM p96_etat WHERE d = DATE '1940-06-01') AS ecart_1940,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1999-06-01')
     - (SELECT count(*) FROM p96_etat WHERE d = DATE '1999-06-01') AS ecart_1999;

\echo ''
\echo '-- 7 c. les jalons : effectif avant, retraits, effectif après (écart à 0)'
SELECT e.d,
       count(*)                                                     AS avant,
       (SELECT count(*) FROM p96_trace t WHERE t.action = 'retire'
          AND t.jalon = extract(year FROM e.d))                     AS retraits,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'canton'
          AND m.periode @> e.d)                                     AS apres,
       count(*)
     - (SELECT count(*) FROM p96_trace t WHERE t.action = 'retire'
          AND t.jalon = extract(year FROM e.d))
     - (SELECT count(*) FROM membership m WHERE m.niveau = 'canton'
          AND m.periode @> e.d)                                     AS ecart
FROM   p96_etat e
WHERE  e.d IN (DATE '1954-06-01', DATE '1968-06-01')
GROUP  BY e.d ORDER BY 1;

\echo ''
\echo '   Suite obligée : rejouer 81, 93 puis 95, qui lisent les jalons.'
\echo '   Revenir aux jalons bruts : rejouer 59 et 68, puis TRUNCATE p96_trace.'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 96
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 174 — ancien 174_fausses_fractions_c68.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e174
-- ============================================================================
-- histgis — recensements.sql § 174 : les « fractions » de communes
--           rurales que la lecture du recensement de 1968 a créées
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=174 -f sql/recensements.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=174 -f sql/recensements.sql
--   psql -d histgis -1 -v defaire=1 -v etape=174 -f sql/recensements.sql
--
-- Trouvé le 7 décembre 2026 (`sql/diag/diag_series_closes.sql` § 4, en écrivant
-- `173`). `c68` crée une fraction `<atome>#<canton>` chaque fois que le
-- recensement de 1968 range une commune dans deux cantons. Pour une ville,
-- c'est juste. Pour une commune rurale, c'est une ligne mal rangée : Aurimont
-- (Gers) reçoit « Canton Nord » (une ligne d'Auch) sous son code, et devient
-- deux fractions, 3202 et 3227, de 1968 à 1973.
--
-- LA POPULATION. Les fractions créées par `c68` (`c68_trace`, quoi = 'atom')
-- d'une commune qui n'a AUCUNE ancre de coupe (`coupe_ville_ancre`) : aucune
-- ligne ne la découpe, il n'y a rien à dessiner. 59 communes le 7 décembre,
-- moins deux vraies villes à plusieurs cantons dont les lignes restent à
-- tracer : Bagnolet (2378) et Sélestat (35751).
--
-- LE GESTE. Une appartenance d'une telle fraction est retirée quand la commune
-- ENTIÈRE est rattachée au même niveau pendant toute sa période : la commune
-- est déjà portée, la fraction la double. Le canton de la commune entière est
-- gardé : il prolonge ceux d'avant et d'après, quand la fraction contredit
-- (102 des 214 cas) c'est elle qui vient de la ligne mal rangée. Ce que la
-- commune entière ne couvre pas reste en place, et dans le diagnostic.
-- Les atomes-fractions restent dans `atom`, sans appartenance.
--
-- Réversible : `p174_trace`. Rejouable. Après `173`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p174_trace (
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
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p174_trace WHERE quoi = 'ancien';
TRUNCATE p174_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p174_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t174_retire;
CREATE TEMP TABLE t174_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       (SELECT w.unit_id FROM membership w
         WHERE w.atom_id = split_part(m.atom_id, '#', 1) AND w.niveau = m.niveau
           AND w.periode && m.periode ORDER BY w.valid_from LIMIT 1) AS unite_entiere
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  m.atom_id IN (SELECT cle FROM c68_trace WHERE quoi = 'atom')
  AND  split_part(m.atom_id, '#', 1) NOT IN ('2378', '35751')
  AND  NOT EXISTS (SELECT 1 FROM coupe_ville_ancre k
                    WHERE split_part(k.atom_id, '#', 1) = split_part(m.atom_id, '#', 1))
  AND  EXISTS (SELECT 1 FROM membership w
                WHERE w.atom_id = split_part(m.atom_id, '#', 1) AND w.niveau = m.niveau
                GROUP BY w.atom_id HAVING range_agg(w.periode) @> m.periode);

\echo '=== Ce qui sera retiré, par niveau'
SELECT niveau, count(DISTINCT split_part(atom_id, '#', 1)) AS communes, count(*) AS appartenances,
       count(*) FILTER (WHERE unit_id = unite_entiere) AS meme_unite,
       count(*) FILTER (WHERE unit_id <> unite_entiere) AS unite_contredite
FROM   t174_retire GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
INSERT INTO p174_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t174_retire;
DELETE FROM membership m USING t174_retire r WHERE m.membership_id = r.membership_id;
\echo '=== Trace'
SELECT quoi, count(*) FROM p174_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : ce qui reste des fractions c68 sans ancre (hors Bagnolet et Sélestat)'
SELECT split_part(m.atom_id, '#', 1) AS mere, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  m.atom_id IN (SELECT cle FROM c68_trace WHERE quoi = 'atom')
  AND  split_part(m.atom_id, '#', 1) NOT IN ('2378', '35751')
  AND  NOT EXISTS (SELECT 1 FROM coupe_ville_ancre k
                    WHERE split_part(k.atom_id, '#', 1) = split_part(m.atom_id, '#', 1))
ORDER  BY 1, 2, 4, 5;

\endif
-- fin du § 174
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 178 — ancien 178_fractions_c68_seules.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e178
-- ============================================================================
-- histgis — recensements.sql § 178 : deux communes que `174` laissait,
--           faute de commune entière rattachée en 1968-1973
--
--   psql -d histgis -v etape=178 -f sql/recensements.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=178 -f sql/recensements.sql
--
-- `diag_series_closes.sql` § 4 (7 décembre) : trois communes ont des fractions
-- de `c68` sans ancre, et pas de commune entière qui les couvre. Lues le
-- 9 décembre :
--   * 11333 (INSEE 55138, Meuse) : entière dans Ligny-en-Barrois (5511) de
--     1815 à 1968 ; de 1968 à 1973, UNE fraction, `11333#5511`, même canton,
--     même circonscription (55-01@1958). Une fraction unique n'est pas une
--     coupe : c'est la commune. → la commune entière reprend ses deux
--     appartenances (canton et circo), la fraction n'en a plus.
--   * 13094 (INSEE 52192, Haute-Marne) : entière dans Châteauvillain (5206)
--     jusqu'en 1941 ; de 1968 à 1973, deux fractions, `#5206` (Châteauvillain)
--     et `#5225` (Saint-Dizier), deux cantons aux deux bouts du département. Une
--     commune rurale à cheval sur eux est impossible : la ligne Saint-Dizier
--     est une ligne du recensement de 1968 mal rangée (le cas d'Aurimont).
--     → la commune entière prend Châteauvillain et 52-01@1958 de 1968 à 1973 ;
--     les deux fractions n'ont plus rien. Le trou 1941-1968 n'est PAS comblé
--     (règle : pas de trou intérieur refermé d'office).
--   * 13837 Feytiat (87) : Limoges-Est et Limoges-Sud en 1968-1973, deux
--     cantons voisins : plausible pour une commune de banlieue. Non touché.
--
-- RÉVERSIBLE ET REJOUABLE : `p178_trace`. Après `174` et `176`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p178_trace (
    quoi text NOT NULL,                     -- 'ancien' (retiré) | 'pose'
    membership_id bigint NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p178_trace t WHERE t.quoi = 'pose' AND m.membership_id = t.membership_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p178_trace WHERE quoi = 'ancien';
DELETE FROM p178_trace;
\endif

DROP TABLE IF EXISTS t178_retire;
CREATE TEMP TABLE t178_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
FROM   membership
WHERE  atom_id IN ('11333#5511', '13094#5206', '13094#5225')
  AND  valid_from >= '1968-01-01' AND valid_to <= '1973-09-23';

DROP TABLE IF EXISTS t178_pose;
CREATE TEMP TABLE t178_pose AS
SELECT split_part(atom_id, '#', 1) AS atom_id, unit_id, niveau, valid_from, valid_to
FROM   t178_retire WHERE atom_id IN ('11333#5511', '13094#5206');

\echo '=== Retiré (attendu : 9, trois par fraction)'
SELECT * FROM t178_retire ORDER BY atom_id, niveau, valid_from;
\echo '=== Posé sur la commune entière'
SELECT * FROM t178_pose ORDER BY atom_id, niveau, valid_from;

\if :{?appliquer}
INSERT INTO p178_trace (quoi, membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM t178_retire;
DELETE FROM membership m USING t178_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t178_pose
  RETURNING membership_id)
INSERT INTO p178_trace (quoi, membership_id) SELECT 'pose', membership_id FROM ins;
\endif
-- fin du § 178
\endif
