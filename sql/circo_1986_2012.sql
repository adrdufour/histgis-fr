-- ============================================================================
-- histgis — circo_1986_2012.sql : les circonscriptions de 1986 et de 2012, et le comblement de la couche circo
--
-- 8 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=27 -f sql/circo_1986_2012.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 27   les circonscriptions législatives de 2012
--          (ancien 27_circo_2012.sql)
--   § 28   les circonscriptions législatives de 1986
--          (ancien 28_circo_1986.sql)
--   § 40   combler les trous de la couche CIRCO
--          (ancien 40_scission_circo.sql)
--   § 43   rendre leur circonscription aux atomes-fractions
--          (ancien 43_circo_fraction.sql)
--   § 47   la circonscription de la MÈRE, quand les voisins se taisent
--          (ancien 47_circo_mere.sql)
--   § 49   lever les indéterminations du découpage de 1986
--          (ancien 49_circo_1986_partage.sql)
--   § 51   corriger le découpage de 1986 là où le tableau
--          (ancien 51_circo_1986_correctif.sql)
--   § 176  les communes sans circonscription de
--          (ancien 176_circo_1986_trous.sql)
--   § 243  les circonscriptions de 2012 qui partagent un canton : Metz,
--          Strasbourg, Lyon, Saint-Priest, Paris
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'circo_1986_2012.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (27, 28, 40, 43, 47, 49, 51, 176, 243).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '27' AS _e27,
       :'etape' = '28' AS _e28,
       :'etape' = '40' AS _e40,
       :'etape' = '43' AS _e43,
       :'etape' = '47' AS _e47,
       :'etape' = '49' AS _e49,
       :'etape' = '51' AS _e51,
       :'etape' = '176' AS _e176,
       :'etape' = '243' AS _e243,
       :'etape' IN ('27', '28', '40', '43', '47', '49', '51', '176', '243') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans circo_1986_2012.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 27 — ancien 27_circo_2012.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e27
-- ============================================================================
-- histgis — circo_1986_2012.sql § 27 : les circonscriptions législatives de 2012
--
--   cd circo && python3 extrait_circo.py
--   cd ../sql && psql -d histgis -1 -v circo=../circo/circo_2012.csv \
--       -v etape=27 -f circo_1986_2012.sql
--
-- Source : tableau de correspondance du ministère de l'Intérieur, Licence
-- Ouverte / Etalab. Lecture et pièges : note_circonscriptions.md.
--
-- Le découpage
-- ------------
-- Ordonnance du 29 juillet 2009, ratifiée par la loi du 23 février 2010, en
-- vigueur pour le renouvellement de juin 2012 (et identique en 2017).
-- 539 circonscriptions métropolitaines — le compte officiel, retrouvé sans
-- correction par la somme des maxima départementaux.
--
-- La période retenue court du **10 juin 2012**, premier tour du renouvellement
-- général, à la fin de la série. Corrigé le 20 août 2026 : elle commençait au
-- 23 février 2010, promulgation de la loi de ratification.
--
-- Le raisonnement d'origine était que « la promulgation est la date à laquelle
-- la carte devient le droit », et qu'aucune législative n'ayant eu lieu entre
-- 2007 et 2012, la borne pouvait se placer n'importe où dans l'intervalle.
-- **C'est faux sur les deux points.** L'ordonnance n° 2009-935 fixe elle-même
-- son entrée en vigueur au prochain renouvellement général : entre 2010 et
-- 2012, le droit applicable restait le découpage de 1986. Et l'intervalle n'est
-- pas vide de scrutins — les législatives PARTIELLES s'y tiennent, sur les
-- circonscriptions alors en vigueur.
--
-- La convention du projet reste celle de l'ACTE. Ce qui change, c'est que la
-- date d'acte pertinente n'est pas celle de la ratification mais celle que
-- l'acte se donne à lui-même.
--
-- Le raccord
-- ----------
-- Chaque ligne source est un couple (canton, entité). L'atome se retrouve par
-- son `insee_geofla`, et se départage par son canton quand la commune est
-- multicantonale — c'est-à-dire quand elle a des atomes-fractions. Pour
-- Marseille et Lyon, dont les arrondissements sont rattachés à un
-- pseudo-canton (§ 6.2 quinquies de METHODE.md), le code INSEE suffit : il n'y
-- a qu'un atome par arrondissement.
--
-- Ce qui ne sera pas posé
-- ----------------------
-- 35 couples (canton, entité) relèvent de DEUX circonscriptions à la fois. La
-- trame ne descend pas plus bas, et choisir serait un rattachement au jugé. Ils
-- sont écartés, comptés et nommés — comme les 3 945 km² du § 6.1.
--
-- Prérequis : 24, 25. Rejouable : retire son propre passage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
-- DÉBUT AU 10 JUIN 2012, et non au 23 février 2010. Corrigé le 20 août 2026.
-- L'ordonnance n° 2009-935 ne s'applique qu'à compter du prochain
-- renouvellement général — juin 2012. Voir l'en-tête de `circo_1986_2012.sql § 28`,
-- où le raisonnement est écrit en entier.
\set debut '2012-06-10'
\set fin   '2013-01-01'
\set date_canton '2012-06-01'

-- ---------------------------------------------------------------------------
-- 0. Trace et retrait
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS circo_moderne_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- CONTRÔLE PRÉALABLE — même raison qu'en `28`, dont l'en-tête détaille le cas.
-- Un nettoyage qui échoue en cours de route laisse la base plus vide qu'il ne
-- l'a trouvée, parce que psql valide chaque instruction séparément.
DO $$
DECLARE t text; n bigint; bloque text := '';
BEGIN
    FOREACH t IN ARRAY ARRAY['circo_partage_trace', 'circo_mere_trace',
                             'scission_circo_trace', 'circo_fraction_trace']
    LOOP
        IF to_regclass('histgis.' || t) IS NULL THEN CONTINUE; END IF;
        EXECUTE format($q$
            SELECT count(*) FROM %I x
             JOIN membership m ON m.membership_id = x.membership_id
             JOIN circo_moderne_trace c ON c.quoi = 'unit' AND c.cle = m.unit_id
        $q$, t) INTO n;
        IF n > 0 THEN
            bloque := bloque || format('  %s : %s rattachement(s)%s', t, n, chr(10));
        END IF;
    END LOOP;
    IF bloque <> '' THEN
        RAISE EXCEPTION E'Des rattachements posés par d''autres fichiers '
            'référencent les unités de 2009 :\n%\n'
            'Les retirer par leur trace avant de rejouer ce fichier, puis les '
            'reposer. Le plus simple : sql/rejouer_circo.sh, qui fait les deux '
            'dans l''ordre.', bloque;
    END IF;
END $$;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_moderne_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_moderne_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_moderne_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE circo_moderne_trace;

-- ---------------------------------------------------------------------------
-- 1. La source
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS circo_src;
CREATE TABLE circo_src (
    canton text, insee text, niveau text, nom text, circo text
);
\set cmd '\\copy circo_src FROM ' :'circo' ' WITH (FORMAT csv, HEADER true)'
:cmd

CREATE INDEX circo_src_idx ON circo_src (insee, canton);

\echo ''
\echo '============================================================'
\echo ' CIRCONSCRIPTIONS LÉGISLATIVES 2012'
\echo '============================================================'

\echo ''
\echo '=== 1. Source ==='
SELECT count(*) AS lignes, count(DISTINCT circo) AS circonscriptions,
       count(DISTINCT insee) AS entites, count(DISTINCT canton) AS cantons,
       count(*) FILTER (WHERE niveau = 'AR') AS lignes_arrondissement
FROM   circo_src;

-- ---------------------------------------------------------------------------
-- 2. Le raccord aux atomes
--
-- `DISTINCT ON` avec un tri qui préfère la correspondance de canton : pour une
-- commune multicantonale, la fraction du bon canton ; sinon l'atome unique.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS circo_rat;
CREATE TABLE circo_rat AS
-- Le canton ne sert qu'à DÉPARTAGER, il ne conditionne pas le raccord.
--
-- Défaut trouvé le 20 août 2026 par Bihorel. La jointure était INTERNE :
-- l'atome devait avoir un canton au 1er juin 2012 pour être retenu. Or Bihorel
-- a fusionné dans Bois-Guillaume le 1er janvier 2012 — sa ligne cantonale
-- 1999-2012 s'arrête là, et celle qui couvre 2012 est posée par `41`, QUI
-- S'EXÉCUTE APRÈS CE FICHIER. La commune disparaissait donc du raccord en
-- silence, comptée parmi les « lignes source sans atome ».
--
-- Le canton n'a jamais servi qu'à choisir entre plusieurs atomes portant le
-- même code INSEE. Une commune qui n'en a qu'un n'a pas besoin d'être
-- départagée. `LEFT JOIN` + `DESC NULLS LAST` : la préférence demeure, la
-- condition disparaît.
SELECT DISTINCT ON (s.canton, s.insee, s.circo)
       s.canton, s.insee, s.niveau, s.circo,
       a.atom_id,
       m.unit_id                       AS canton_pose,
       coalesce(m.unit_id = s.canton, false) AS canton_concorde
FROM   circo_src s
JOIN   atom a       ON a.insee_geofla = s.insee
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> :'date_canton'::date
ORDER  BY s.canton, s.insee, s.circo, (m.unit_id = s.canton) DESC NULLS LAST, a.atom_id;

CREATE INDEX circo_rat_idx ON circo_rat (atom_id);

\echo ''
\echo '=== 2. Raccord ==='
SELECT count(*)                                        AS resolus,
       count(*) FILTER (WHERE canton_concorde)         AS par_canton,
       count(*) FILTER (WHERE NOT canton_concorde)     AS par_code_seul,
       (SELECT count(*) FROM circo_src)                AS lignes_source
FROM   circo_rat;

\echo ''
\echo '--- lignes source sans atome ---'
\echo '    Attendu : quelques communes du millésime 2012 absentes de notre'
\echo '    chronologie. Un nombre élevé signalerait un défaut de raccord.'
SELECT s.insee, s.nom, s.canton, s.circo
FROM   circo_src s
WHERE  NOT EXISTS (SELECT 1 FROM circo_rat r
                    WHERE r.canton = s.canton AND r.insee = s.insee AND r.circo = s.circo)
ORDER  BY s.insee LIMIT 20;

\echo ''
\echo '--- raccords par code seul (Marseille, Lyon : pseudo-canton) ---'
SELECT canton_pose, count(*) AS lignes, count(DISTINCT insee) AS entites
FROM   circo_rat WHERE NOT canton_concorde
GROUP  BY canton_pose ORDER BY 2 DESC LIMIT 10;

-- ---------------------------------------------------------------------------
-- 3. CONTRÔLE PRÉALABLE
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n
      FROM circo_src s
     WHERE NOT EXISTS (SELECT 1 FROM circo_rat r
                        WHERE r.canton = s.canton AND r.insee = s.insee AND r.circo = s.circo);
    IF n > 100 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % lignes source sans atome — défaut de raccord, pas un résidu.', n;
    END IF;
    RAISE NOTICE 'Lignes source sans atome : % (tolérées, déclarées).', n;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT canton, insee, circo FROM circo_src) x
      JOIN unit u ON u.unit_id = x.circo || '@2009' AND u.niveau <> 'circo';
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % identifiants déjà pris par une unité d''un autre niveau.', n;
    END IF;

    SELECT count(*) INTO n
      FROM membership WHERE niveau = 'circo'
       AND periode && daterange('2012-06-10', '2013-01-01', '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 3 : % rattachements circo existent déjà sur la période.', n;
    END IF;

    RAISE NOTICE 'Contrôle préalable : les trois assertions passent.';
END $$;

-- ---------------------------------------------------------------------------
-- 4. Les atomes indivisibles entre deux circonscriptions
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS circo_partage;
CREATE TABLE circo_partage AS
SELECT atom_id, count(DISTINCT circo) AS n_circos,
       string_agg(DISTINCT circo, ' / ' ORDER BY circo) AS circos
FROM   circo_rat GROUP BY atom_id HAVING count(DISTINCT circo) > 1;

\echo ''
\echo '=== 3. Atomes relevant de deux circonscriptions ==='
\echo '    Écartés : la trame ne descend pas plus bas, et choisir serait un'
\echo '    rattachement au jugé. Déclarés, comme les 3 945 km² du § 6.1.'
SELECT p.atom_id, a.insee_geofla, p.circos,
       round((ST_Area(g.geom) / 1e6)::numeric, 2) AS km2
FROM   circo_partage p
JOIN   atom a      ON a.atom_id = p.atom_id
LEFT   JOIN atom_geom g ON g.atom_id = p.atom_id
ORDER  BY 4 DESC NULLS LAST;

-- ---------------------------------------------------------------------------
-- 5. Les unités
--
-- `unit_id` = « 01-05@2009 ». La convention @AAAA est celle des
-- circonscriptions de 1870-1940 (L…@AAAA, U…@AAAA) : même idée, segment de
-- découpage daté, sans risque de collision.
-- Le schéma exige `regime` et `segment_depuis` pour une circonscription.
-- ---------------------------------------------------------------------------
WITH nouveau AS (
    SELECT DISTINCT circo, left(circo, 2) AS dep FROM circo_src
),
ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT n.circo || '@2009', 'circo', n.dep::char(2), n.circo,
           'uninominal', 2009,
           n.dep || 'e circonscription n° ' || right(n.circo, 2), false
    FROM   nouveau n
    WHERE  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = n.circo || '@2009')
    RETURNING unit_id
)
INSERT INTO circo_moderne_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

-- ---------------------------------------------------------------------------
-- 6. Les rattachements
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT r.atom_id, r.circo || '@2009', 'circo',
           :'debut'::date, :'fin'::date
    FROM   circo_rat r
    WHERE  NOT EXISTS (SELECT 1 FROM circo_partage p WHERE p.atom_id = r.atom_id)
    RETURNING membership_id
)
INSERT INTO circo_moderne_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership; ANALYZE unit;

\echo ''
\echo '=== 4. Ce qui a été posé ==='
SELECT quoi, count(*) FROM circo_moderne_trace GROUP BY quoi ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 7. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recettes ==='
\echo '--- chevauchements (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '--- effectifs ==='
\echo '    1870-1940 inchangé. 1970 VIDE : le trou de la couche circo.'
\echo '    2000 et 2012-06-01 donnent le découpage de 1986 (533 unités),'
\echo '    qui court jusqu''au 10 juin 2012. C''est seulement APRÈS cette date'
\echo '    que celui de 2009 s''applique : 2012-12-01 doit donner 539.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1914-06-01'), ('1940-06-01'),
               ('1970-06-01'), ('2000-06-01'), ('2012-06-01'),
               ('2012-12-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'circo' ORDER BY 1;

\echo ''
\echo '--- couverture : atomes sans circonscription en 2012 ---'
\echo '    Les 35 indivisibles, plus les éventuels non raccordés.'
SELECT count(*) AS atomes_sans_circo
FROM   membership m
WHERE  m.niveau = 'canton' AND m.periode @> '2012-06-01'::date
  AND  NOT EXISTS (SELECT 1 FROM membership c
                    WHERE c.atom_id = m.atom_id AND c.niveau = 'circo'
                      AND c.periode @> '2012-06-01'::date);

\echo ''
\echo '--- nombre de circonscriptions par département (5 plus grands) ---'
SELECT dep, count(*) AS circos FROM unit
WHERE  niveau = 'circo' AND segment_depuis = 2009
GROUP  BY dep ORDER BY 2 DESC LIMIT 5;

\echo ''
\echo 'Pour tout défaire : DELETE via circo_moderne_trace (membership, puis'
\echo 'unit_version, puis unit), puis TRUNCATE circo_moderne_trace.'
\echo ''
\echo 'Reste : le découpage de 1986 (Paris inutilisable, 145 valeurs'
\echo 'textuelles) et celui de 1958, suspendu au trou cantonal.'
-- fin du § 27
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 28 — ancien 28_circo_1986.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e28
-- ============================================================================
-- histgis — circo_1986_2012.sql § 28 : les circonscriptions législatives de 1986
--
--   psql -d histgis -1 -v circo=../circo/circo_1986.csv -v etape=28 -f circo_1986_2012.sql
--
-- Loi du 24 novembre 1986. Attention au calendrier : l'élection de mars 1986
-- s'est tenue à la PROPORTIONNELLE DÉPARTEMENTALE, sans circonscriptions. La
-- carte dite « de 1986 » sert donc aux scrutins de 1988, 1993, 1997, 2002 et
-- 2007, et cède la place au découpage de 2009 le 10 juin 2012.
--
-- Période retenue : du **24 novembre 1986**, promulgation de la loi, au
-- **9 juin 2012** inclus. Même convention qu'en `27` — la carte devient le
-- droit à sa promulgation, indépendamment de la date du premier scrutin, et
-- le reste tant qu'un autre acte n'a pas pris effet. Corrigé le 20 août 2026 :
-- la borne de fin était le 22 février 2010, ce qui privait ce découpage des
-- deux dernières années où il était pourtant seul applicable.
--
-- Deux amputations, et elles sont déclarées
-- -----------------------------------------
--   * PARIS EST ABSENT. Toutes ses lignes portent « 42 » comme numéro de
--     circonscription, alors que Paris en comptait 21. La preuve par le total
--     est nette : la somme des maxima départementaux donne 576 sièges
--     métropolitains au lieu de 555, et 576 − 42 + 21 = 555 exactement.
--     L'anomalie est entièrement localisée à Paris ; le reste du fichier est
--     juste. 35 lignes écartées.
--   * 135 LIGNES À VALEUR TEXTUELLE — « 1 et 2 », « 3  4 et 5 ». Un canton à
--     cheval sur plusieurs circonscriptions, noté ainsi plutôt que dupliqué.
--     La trame ne descend pas plus bas : écartées, comme les 31 atomes
--     indivisibles de 2012.
--
-- Ce qui reste : **534 circonscriptions pour 534 sièges**, soit exactement les
-- 555 de la carte de 1986 moins les 21 parisiens. Et zéro couple
-- (canton, entité) partagé — les valeurs textuelles étaient le seul mécanisme
-- de partage, et elles sont parties avec.
--
-- Une remarque sur le raccord. Le fichier exprime les circonscriptions de 1986
-- EN CANTONS DE 2012 : c'est une table de correspondance de 2012. Résoudre les
-- atomes par la structure cantonale de 2012 n'ajoute donc aucune hypothèse —
-- c'est ce que fait la source.
--
-- Prérequis : 24, 25, 27. Rejouable : retire son propre passage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
-- BASCULE AU 10 JUIN 2012, et non au 23 février 2010. Corrigé le 20 août 2026.
--
-- `2010-02-23` était la date de la loi n° 2010-165 ratifiant l'ordonnance
-- n° 2009-935. Mais cette ordonnance prévoit elle-même de ne s'appliquer
-- **qu'à compter du prochain renouvellement général de l'Assemblée
-- nationale** — celui de juin 2012. Le découpage de 1986 a donc servi à CINQ
-- élections : 1988, 1993, 1997, 2002 et 2007 (Sénat, dossier pjl09-048).
--
-- Avec l'ancienne borne, 2010 et 2011 affichaient un découpage qui n'avait
-- servi à aucun scrutin, et le découpage réellement en vigueur disparaissait
-- deux ans trop tôt.
--
-- La convention du projet reste celle de l'ACTE, pas du scrutin — c'est
-- pourquoi le début est le 24 novembre 1986, date de la loi, et non juin 1988.
-- Ce qui change ici n'est pas la convention : c'est que la date d'acte retenue
-- était la mauvaise, l'ordonnance fixant elle-même sa propre entrée en vigueur.
-- Le point compte pour les législatives PARTIELLES, qui se tiennent entre deux
-- renouvellements sur le découpage alors en vigueur.
\set debut '1986-11-24'
\set fin   '2012-06-10'
\set date_canton '2012-06-01'

CREATE TABLE IF NOT EXISTS circo1986_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- CONTRÔLE PRÉALABLE : refuser de commencer plutôt que de s'arrêter au milieu.
--
-- Ce fichier supprime ses unités avant de les recréer. Si un AUTRE fichier a
-- posé des rattachements dessus, la clé étrangère arrête la suppression — mais
-- APRÈS que les `membership` de ce fichier ont été supprimés, et psql valide
-- chaque instruction séparément. La base reste alors sans couche de 1986.
--
-- C'est arrivé le 20 août 2026 : 37 000 rattachements tombés à 118, et le seul
-- message parlait d'une contrainte sur l'unité `59-13@1986`. Le remède est de
-- vérifier AVANT, et de nommer le fichier bloquant.
DO $$
DECLARE t text; n bigint; bloque text := '';
BEGIN
    FOREACH t IN ARRAY ARRAY['circo_partage_trace', 'circo_mere_trace',
                             'scission_circo_trace', 'circo_fraction_trace']
    LOOP
        IF to_regclass('histgis.' || t) IS NULL THEN CONTINUE; END IF;
        EXECUTE format($q$
            SELECT count(*) FROM %I x
             JOIN membership m ON m.membership_id = x.membership_id
             JOIN circo1986_trace c ON c.quoi = 'unit' AND c.cle = m.unit_id
        $q$, t) INTO n;
        IF n > 0 THEN
            bloque := bloque || format('  %s : %s rattachement(s)%s', t, n, chr(10));
        END IF;
    END LOOP;
    IF bloque <> '' THEN
        RAISE EXCEPTION E'Des rattachements posés par d''autres fichiers '
            'référencent les unités de 1986 :\n%\n'
            'Les retirer par leur trace avant de rejouer ce fichier, puis les '
            'reposer. Le plus simple : sql/rejouer_circo.sh, qui fait les deux '
            'dans l''ordre.', bloque;
    END IF;
END $$;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo1986_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo1986_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE circo1986_trace;

DROP TABLE IF EXISTS circo86_src;
CREATE TABLE circo86_src (canton text, insee text, niveau text, nom text, circo text);
\set cmd '\\copy circo86_src FROM ' :'circo' ' WITH (FORMAT csv, HEADER true)'
:cmd
CREATE INDEX circo86_src_idx ON circo86_src (insee, canton);

\echo ''
\echo '============================================================'
\echo ' CIRCONSCRIPTIONS LÉGISLATIVES 1986 (scrutins 1988-2007)'
\echo '============================================================'

\echo ''
\echo '=== 1. Source ==='
SELECT count(*) AS lignes, count(DISTINCT circo) AS circonscriptions,
       count(DISTINCT insee) AS entites, count(DISTINCT canton) AS cantons,
       count(*) FILTER (WHERE left(circo, 2) = '75') AS lignes_paris
FROM   circo86_src;

-- ---------------------------------------------------------------------------
-- 2. Raccord aux atomes — même résolution qu'en 27
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS circo86_rat;
CREATE TABLE circo86_rat AS
-- Le canton ne sert qu'à DÉPARTAGER, il ne conditionne pas le raccord.
--
-- Défaut trouvé le 20 août 2026 par Bihorel. La jointure était INTERNE :
-- l'atome devait avoir un canton au 1er juin 2012 pour être retenu. Or Bihorel
-- a fusionné dans Bois-Guillaume le 1er janvier 2012 — sa ligne cantonale
-- 1999-2012 s'arrête là, et celle qui couvre 2012 est posée par `41`, QUI
-- S'EXÉCUTE APRÈS CE FICHIER. La commune disparaissait donc du raccord en
-- silence, comptée parmi les « lignes source sans atome ».
--
-- Le canton n'a jamais servi qu'à choisir entre plusieurs atomes portant le
-- même code INSEE. Une commune qui n'en a qu'un n'a pas besoin d'être
-- départagée. `LEFT JOIN` + `DESC NULLS LAST` : la préférence demeure, la
-- condition disparaît.
SELECT DISTINCT ON (s.canton, s.insee, s.circo)
       s.canton, s.insee, s.circo, a.atom_id,
       coalesce(m.unit_id = s.canton, false) AS canton_concorde
FROM   circo86_src s
JOIN   atom a       ON a.insee_geofla = s.insee
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> :'date_canton'::date
ORDER  BY s.canton, s.insee, s.circo, (m.unit_id = s.canton) DESC NULLS LAST, a.atom_id;

CREATE INDEX circo86_rat_idx ON circo86_rat (atom_id);

\echo ''
\echo '=== 2. Raccord ==='
SELECT count(*) AS resolus,
       count(*) FILTER (WHERE canton_concorde)     AS par_canton,
       count(*) FILTER (WHERE NOT canton_concorde) AS par_code_seul,
       (SELECT count(*) FROM circo86_src)          AS lignes_source
FROM   circo86_rat;

\echo ''
\echo '--- lignes source sans atome ---'
SELECT s.insee, s.nom, s.canton, s.circo FROM circo86_src s
WHERE  NOT EXISTS (SELECT 1 FROM circo86_rat r
                    WHERE r.canton = s.canton AND r.insee = s.insee AND r.circo = s.circo)
ORDER  BY s.insee LIMIT 20;

-- ---------------------------------------------------------------------------
-- 3. CONTRÔLE PRÉALABLE
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM circo86_src s
     WHERE NOT EXISTS (SELECT 1 FROM circo86_rat r
                        WHERE r.canton = s.canton AND r.insee = s.insee AND r.circo = s.circo);
    IF n > 100 THEN
        RAISE EXCEPTION 'PRÉALABLE 1 : % lignes sans atome — défaut de raccord.', n;
    END IF;
    RAISE NOTICE 'Lignes source sans atome : % (tolérées).', n;

    SELECT count(*) INTO n FROM membership
     WHERE niveau = 'circo' AND periode && daterange('1986-11-24', '2012-06-10', '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 2 : % rattachements circo existent déjà sur la période.', n;
    END IF;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT circo FROM circo86_src) x
      JOIN unit u ON u.unit_id = x.circo || '@1986' AND u.niveau <> 'circo';
    IF n > 0 THEN
        RAISE EXCEPTION 'PRÉALABLE 3 : % identifiants pris par un autre niveau.', n;
    END IF;

    RAISE NOTICE 'Contrôle préalable : les trois assertions passent.';
END $$;

-- ---------------------------------------------------------------------------
-- 4. Atomes relevant de deux circonscriptions (attendu : aucun)
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS circo86_partage;
CREATE TABLE circo86_partage AS
SELECT atom_id, count(DISTINCT circo) AS n_circos,
       string_agg(DISTINCT circo, ' / ' ORDER BY circo) AS circos
FROM   circo86_rat GROUP BY atom_id HAVING count(DISTINCT circo) > 1;

\echo ''
\echo '=== 3. Atomes relevant de deux circonscriptions ==='
\echo '    Attendu vide : les valeurs textuelles étaient le seul mécanisme de'
\echo '    partage en 1986, et elles ont été écartées à l''extraction.'
SELECT p.atom_id, a.insee_geofla, p.circos
FROM   circo86_partage p JOIN atom a ON a.atom_id = p.atom_id ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 5. Unités et rattachements
-- ---------------------------------------------------------------------------
WITH nouveau AS (SELECT DISTINCT circo, left(circo, 2) AS dep FROM circo86_src),
ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT n.circo || '@1986', 'circo', n.dep::char(2), n.circo,
           'uninominal', 1986,
           n.dep || 'e circonscription n° ' || right(n.circo, 2), false
    FROM   nouveau n
    WHERE  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = n.circo || '@1986')
    RETURNING unit_id
)
INSERT INTO circo1986_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT r.atom_id, r.circo || '@1986', 'circo', :'debut'::date, :'fin'::date
    FROM   circo86_rat r
    WHERE  NOT EXISTS (SELECT 1 FROM circo86_partage p WHERE p.atom_id = r.atom_id)
    RETURNING membership_id
)
INSERT INTO circo1986_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership; ANALYZE unit;

\echo ''
\echo '=== 4. Ce qui a été posé ==='
SELECT quoi, count(*) FROM circo1986_trace GROUP BY quoi ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recettes ==='
\echo '--- chevauchements (doit valoir 0) ---'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '--- effectifs par date ---'
\echo '    1870-1940 inchangé. 1970 VIDE (trou). 1988 à 2007 : 534.'
\echo '    2012 : 524, inchangé par ce fichier.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1940-06-01'), ('1970-06-01'),
               ('1988-06-12'), ('1997-06-01'), ('2007-06-10'),
               ('2011-06-01'), ('2012-06-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'circo' ORDER BY 1;

\echo ''
\echo '--- Paris est-il bien absent en 1986 ? (doit valoir 0) ---'
SELECT count(*) AS unites_paris_1986
FROM   unit WHERE niveau = 'circo' AND segment_depuis = 1986 AND dep = '75';

\echo ''
\echo '--- la bascule du 10 juin 2012 ---'
\echo '    Un atome ne doit jamais relever des deux découpages à la fois.'
SELECT count(*) AS atomes_aux_deux_decoupages
FROM   membership a JOIN membership b ON b.atom_id = a.atom_id
WHERE  a.niveau = 'circo' AND b.niveau = 'circo'
  AND  a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo 'Pour tout défaire : DELETE via circo1986_trace, puis TRUNCATE.'
\echo ''
\echo 'Limites à porter en note de méthode : Paris absent du découpage de 1986'
\echo '(21 circonscriptions), et 135 lignes écartées pour valeur textuelle.'
-- fin du § 28
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 40 — ancien 40_scission_circo.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e40
-- ============================================================================
-- circo_1986_2012.sql § 40 — combler les trous de la couche CIRCO
--
--   psql -d histgis -v etape=40 -f sql/circo_1986_2012.sql
--
-- Le défaut, trouvé le 15 août 2026 par Arrien-en-Bethmale
-- --------------------------------------------------------
-- Cette commune de l'Ariège, née en 1931 par détachement de Bethmale, apparaît
-- dans le canton de Castillon dès 1870 — `socle.sql § 11` a fait son travail —
-- mais **n'a aucune circonscription avant 1928**.
--
-- La cause est le garde-fou 4 de `11`, qui refuse de franchir une interruption
-- de l'unité d'accueil. Il a été écrit pour les cantons, et il y est juste :
-- TRF-GIS réutilise les codes de canton de part et d'autre de 1871 en
-- Alsace-Moselle, si bien qu'une interruption peut cacher deux cantons
-- différents sous une même clé.
--
-- **Mais une interruption de circonscription n'est pas une interruption de
-- territoire.** Elle signale l'alternance du mode de scrutin. `U0903@1876` —
-- uninominal, segment ouvert en 1876 — n'a pas de membres entre 1885 et 1889
-- parce que l'Ariège votait alors au scrutin de liste, sous `L0901@1870`. Le
-- territoire, lui, n'a jamais cessé d'appartenir à une circonscription.
--
-- Le garde-fou, juste pour les cantons, se trompe de cible sur les circos.
--
-- L'ampleur, mesurée avant d'écrire
-- ---------------------------------
--   462 atomes ont leur premier rattachement circo après 1870
--   356 d'entre eux voient leur prolongement bloqué avant 1870
--   9 500 années-communes de trou résiduel dans la couche circo
--
-- Ce que la première version laissait passer (20 août 2026)
-- ---------------------------------------------------------
-- Villeneuve-la-Garenne, vue sur la carte sans circonscription de 1893 à 1928,
-- a montré que ce fichier ne comblait qu'une part du trou qu'il annonçait
-- traiter. Recompté sur toute la série, atome par atome et année par année :
--
--   trou de tête, voisins unanimes      17 340 années-communes   270 atomes
--   trou intérieur, voisins unanimes       265 années-communes    12 atomes
--   aucun voisin renseigné               4 325 années-communes    77 atomes
--   voisins partagés                        21 années-communes     3 atomes
--
-- Les deux premières lignes sont posables sans rien inventer ; les deux
-- dernières restent des limites connues, et doivent le rester. La version
-- d'origine n'en posait que 967 lignes sur 308 atomes : elle ne voyait ni les
-- atomes dépourvus de toute circonscription, ni les trous de milieu de
-- chronologie. Voir le § 2 pour le détail des deux angles morts.
--
-- Les blocages tombent exactement sur les bascules de régime — 1889 (104
-- atomes), 1876 (86), 1919 (59), 1928 (43), 1885 (19). La signature ne laisse
-- aucun doute sur la cause.
--
-- La règle retenue, et pourquoi elle est sûre
-- -------------------------------------------
-- On ne cherche PAS la commune mère : `11` ne connaît pas la filiation, et la
-- reconstruire par la géométrie serait un chantier à part. On passe par un
-- pont déjà construit — **le canton**, que `11` a correctement prolongé.
--
--   « À une date donnée, l'atome reçoit la circonscription de ses VOISINS DE
--     CANTON, si et seulement si ceux-ci sont unanimes. »
--
-- Mesuré sur 15 dates quinquennales et 2 561 cas atome-date :
--
--   unanime          87,7 %   -> on pose
--   canton partagé    0,0 %   -> jamais rencontré
--   aucun voisin     12,3 %   -> on s'abstient
--
-- Ce « jamais rencontré » était un artefact de l'échantillon : 15 dates
-- quinquennales sur les seuls atomes alors candidats. Le recomptage exhaustif
-- de 2026-08-20 trouve **21 années-communes sur 3 atomes** où le canton est
-- partagé entre deux circonscriptions. C'est rare, mais ce n'est pas nul, et
-- le garde-fou qui s'abstient dans ce cas n'était donc pas décoratif.
--
-- **Zéro cas ambigu.** La règle ne tranche jamais un conflit, elle constate un
-- accord ou se tait. Les 12,3 % d'abstention sont les cantons dont aucun membre
-- n'a de circonscription à cette date — l'Alsace-Moselle entre 1871 et 1919,
-- qui doit rester non couverte.
--
-- Ce que la règle suppose, et qu'il faut assumer
-- ----------------------------------------------
-- Qu'une commune née d'une scission reste dans la circonscription de son
-- canton. C'est l'exacte transposition de l'hypothèse de `11` — « une commune
-- nouvelle reste dans le canton de sa mère » — d'un niveau à l'autre, et elle
-- est plus solide ici : le canton est une brique de la circonscription pendant
-- toute la période, alors que la mère n'est qu'une voisine.
--
-- Elle est fausse dans un cas : une commune coupée entre deux circonscriptions.
-- Le garde-fou 3 l'écarte.
--
-- Pourquoi une découpe ANNUELLE
-- -----------------------------
-- Toutes les dates de `membership` tombent au 1er janvier — vérifié, sans
-- exception. Un traitement année par année est donc EXACT et non approché, et
-- il rend le fichier lisible là où une algèbre d'intervalles ne le serait pas.
--
-- Réversible : tout est tracé dans `scission_circo_trace`, et la section 5
-- donne la commande pour retirer le passage.
-- Rejouable : le script retire ses propres lignes avant de recommencer.
-- Prérequis : `socle.sql § 11` doit avoir été joué — c'est lui qui fournit le
-- canton prolongé sur lequel tout repose.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.scission_trace') IS NULL THEN
        RAISE EXCEPTION 'socle.sql § 11 doit être joué avant : le canton '
                        'prolongé est le pont de ce correctif.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS scission_circo_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    debut_reel    date,            -- première circo réelle de l'atome, ou NULL
    voisins       int  NOT NULL,   -- combien de voisins de canton l'ont dicté
    pose_le       timestamptz NOT NULL DEFAULT now()
);

-- `debut_reel` était NOT NULL tant que le fichier ne traitait que les atomes
-- ayant DÉJÀ une circonscription. Depuis qu'il traite aussi ceux qui n'en ont
-- aucune, la colonne doit accepter NULL — c'est justement ce vide qu'elle
-- documente. Sur une base existante, la contrainte se relâche ici.
ALTER TABLE scission_circo_trace ALTER COLUMN debut_reel DROP NOT NULL;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM scission_circo_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE scission_circo_trace;

-- ---------------------------------------------------------------------------
-- 1. Le calendrier des années couvertes par la base
-- ---------------------------------------------------------------------------
-- ÉCHANTILLONNÉ AU 1er DÉCEMBRE, et non au 1er janvier. Changé le 20 août 2026.
--
-- Deux bornes de la couche circo tombent en cours d'année : le 24 novembre 1986
-- et le 10 juin 2012. Au 1er janvier, ce fichier les manquait toutes les deux —
-- il interrogeait les voisins sur l'ancien découpage puis posait l'année
-- entière, débordant sur le nouveau.
--
-- C'est la même date de référence que `MOIS_JOUR` dans `cartes/export_web.py`.
-- **Les deux doivent rester d'accord** : si la carte échantillonne l'année à
-- une date et ce correctif à une autre, il comble un trou que la carte ne voit
-- pas, et laisse un trou qu'elle montre.
DROP TABLE IF EXISTS sc_annee;
CREATE TEMP TABLE sc_annee AS
SELECT an, make_date(an, 12, 1) AS d
  FROM generate_series(
           -- Niveau CANTON, et non tous niveaux : depuis `54`, `min(valid_from)`
           -- sur tout `membership` vaut 1815 (Paris), et la serie balayait
           -- cinquante-cinq annees ou aucun atome n'a de canton — donc aucune
           -- candidate possible. Provablement vide, mais coûteux et trompeur.
           -- Aligné le 6 septembre 2026 sur `42` et `46`, où le même
           -- glissement changeait, lui, le RÉSULTAT.
           extract(year FROM (SELECT min(valid_from) FROM membership
                               WHERE niveau = 'canton'))::int,
           extract(year FROM (SELECT max(valid_to)   FROM membership))::int - 1
       ) AS an;

-- ---------------------------------------------------------------------------
-- 2. Les candidats : TOUTE année où l'atome a un canton et pas de circo
--
-- Cette définition a remplacé le 20 août 2026 une sélection qui avait deux
-- angles morts, mesurés :
--
--   « SELECT atom_id, min(valid_from) FROM membership WHERE niveau='circo'
--     GROUP BY atom_id HAVING min(valid_from) > (début de la base) »
--
--   1. Un atome SANS AUCUNE circonscription n'apparaît pas dans ce GROUP BY.
--      Il n'était donc jamais candidat — alors que c'est le cas le plus grave.
--      **270 atomes, 17 340 années-communes**, dont les voisins de canton sont
--      pourtant unanimes.
--   2. La dictée ne portait que sur les années ANTÉRIEURES au premier
--      rattachement (`WHERE an < debut`). Un trou de MILIEU de chronologie
--      restait invisible : **12 atomes, 265 années-communes**. Villeneuve-la-
--      Garenne, née en 1929 de Gennevilliers, en est le témoin — 1893 à 1927
--      sans circonscription alors que sa mère a une chaîne continue.
--
-- Le second angle mort était le plus instructif : l'en-tête de ce fichier
-- reproche au garde-fou 1 de `socle.sql § 11` de ne prolonger que le premier
-- rattachement, et **reproduisait exactement le même défaut**. Une critique
-- juste ne protège pas de la faute qu'elle nomme.
--
-- Effet de bord réparé au passage : l'ancienne sélection dépendait de l'ORDRE
-- de la chaîne. Si `communes.sql § 46` passait avant, il donnait à l'atome
-- une circo dès 1870 ; `min(valid_from) > début` devenait faux et l'atome
-- sortait des candidats, trou intérieur compris. La définition par le trou est
-- insensible à l'ordre : elle décrit un état, pas une histoire.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS sc_trou;
CREATE TEMP TABLE sc_trou AS
SELECT mc.atom_id,
       a.an,
       a.d,
       mc.unit_id AS canton
  FROM sc_annee a
  JOIN membership mc ON mc.niveau = 'canton' AND mc.periode @> a.d
 WHERE NOT EXISTS (SELECT 1 FROM membership mx
                    WHERE mx.atom_id = mc.atom_id
                      AND mx.niveau  = 'circo'
                      AND mx.periode @> a.d);

-- Garde-fou 3 : on écarte les atomes-fraction. Une commune coupée entre deux
-- circonscriptions ne peut pas hériter d'une circo unique, et c'est justement
-- le cas où l'unanimité des voisins ne prouverait rien.
DELETE FROM sc_trou t
 USING atom a
 WHERE a.atom_id = t.atom_id AND a.fraction;

CREATE INDEX sc_trou_canton_idx ON sc_trou (canton, d);
ANALYZE sc_trou;

-- Première circonscription réelle de l'atome, pour la trace seulement. NULL
-- quand l'atome n'en a aucune — cas que l'ancienne sélection ne voyait pas.
DROP TABLE IF EXISTS sc_debut;
CREATE TEMP TABLE sc_debut AS
SELECT atom_id, min(valid_from) AS debut
  FROM membership WHERE niveau = 'circo' GROUP BY atom_id;

-- ---------------------------------------------------------------------------
-- 3. Ce que les voisins de canton disent, année par année
--
-- On ne retient une année que si les voisins sont UNANIMES. Le `count(DISTINCT
-- unit_id) = 1` est tout le correctif : il pose quand la donnée est d'accord
-- avec elle-même, et se tait sinon.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS sc_dicte;
CREATE TEMP TABLE sc_dicte AS
WITH voisin AS (
    -- ce que portent les AUTRES membres du canton, cette année-là
    SELECT t.atom_id, t.an, t.d, mv.unit_id AS circo
      FROM sc_trou t
      JOIN membership mk ON mk.niveau  = 'canton'
                        AND mk.unit_id = t.canton
                        AND mk.atom_id <> t.atom_id
                        AND mk.periode @> t.d
      JOIN membership mv ON mv.atom_id = mk.atom_id
                        AND mv.niveau  = 'circo'
                        AND mv.periode @> t.d
)
SELECT v.atom_id, b.debut, v.an, v.d,
       min(v.circo)              AS circo,
       count(*)                  AS voisins
  FROM voisin v
  LEFT JOIN sc_debut b ON b.atom_id = v.atom_id
 GROUP BY v.atom_id, b.debut, v.an, v.d
HAVING count(DISTINCT v.circo) = 1;

-- ---------------------------------------------------------------------------
-- 4. Recoller les années consécutives en périodes
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS sc_periode;
CREATE TEMP TABLE sc_periode AS
WITH marque AS (
    SELECT *,
           an - row_number() OVER (PARTITION BY atom_id, circo ORDER BY an)
               AS groupe
      FROM sc_dicte
)
SELECT atom_id, circo, debut,
       make_date(min(an), 1, 1)     AS valid_from,
       make_date(max(an) + 1, 1, 1) AS valid_to,
       round(avg(voisins))::int     AS voisins
  FROM marque
 GROUP BY atom_id, circo, debut, groupe;

-- Garde-fou 5 : ne jamais emprunter une unité en dehors de sa propre vie.
--
-- Les périodes sont recollées par années CIVILES, mais deux découpages
-- électoraux commencent en cours d'année. Une année dictée au 1er décembre
-- 2012 produisait ainsi la période [2012-01-01, 2013-01-01) sur une unité
-- `@2009` qui n'existe que depuis le 10 juin — et, symétriquement, l'ancienne
-- version posait `55-02@1986` jusqu'en 2013 sur les villages détruits de la
-- Meuse, alors que ce découpage s'arrête en juin 2012.
--
-- On borne donc chaque période à l'intervalle où l'unité a RÉELLEMENT des
-- membres ailleurs. C'est une mesure, pas une convention : si personne d'autre
-- ne relève de cette circonscription à cette date, elle n'existe pas.
DROP TABLE IF EXISTS sc_vie;
CREATE TEMP TABLE sc_vie AS
SELECT unit_id, min(valid_from) AS debut, max(valid_to) AS fin
  FROM membership WHERE niveau = 'circo' GROUP BY unit_id;

UPDATE sc_periode p
   SET valid_from = greatest(p.valid_from, v.debut),
       valid_to   = least(p.valid_to,   v.fin)
  FROM sc_vie v
 WHERE v.unit_id = p.circo;

DELETE FROM sc_periode WHERE valid_from >= valid_to;

-- Et refermer la couture que le bornage vient d'ouvrir.
--
-- Reculer le début de l'îlot suivant laisse un trou derrière lui : les
-- villages détruits de la Meuse sortaient avec `55-02@1986` jusqu'au
-- 1er janvier 2012 puis `55-02@2009` à partir du 10 juin, et rien entre les
-- deux — alors qu'ils relevaient bien de l'ancienne circonscription jusqu'au
-- 9 juin.
--
-- On referme donc chaque période sur la suivante, **à la stricte condition que
-- le trou tienne dans une seule année civile**. C'est ce qui distingue une
-- couture d'un vrai vide : le trou d'Alsace-Moselle, de 1871 à 1919, traverse
-- quarante-huit ans et ne doit jamais être refermé. La condition sur l'année
-- est le garde-fou, et elle est vérifiable d'un coup d'œil.
UPDATE sc_periode p
   SET valid_to = least(s.suivant, v.fin)
  FROM (SELECT atom_id, circo, valid_from,
               lead(valid_from) OVER (PARTITION BY atom_id ORDER BY valid_from)
                   AS suivant
          FROM sc_periode) s,
       sc_vie v
 WHERE s.atom_id = p.atom_id AND s.circo = p.circo
   AND s.valid_from = p.valid_from
   AND v.unit_id = p.circo
   AND s.suivant IS NOT NULL
   AND s.suivant > p.valid_to
   AND date_trunc('year', s.suivant) = date_trunc('year', p.valid_to);

-- Garde-fou 4 : ne jamais chevaucher un rattachement déjà présent. La
-- contrainte EXCLUDE le refuserait de toute façon, mais autant ne pas lui
-- faire annuler la transaction entière.
DELETE FROM sc_periode p
 WHERE EXISTS (
    SELECT 1 FROM membership m
     WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
       AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

\echo ''
\echo '=== 1. Ce qui va être posé ==='
SELECT count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
  FROM sc_periode;

-- ---------------------------------------------------------------------------
-- 5. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', valid_from, valid_to
      FROM sc_periode
    RETURNING membership_id, atom_id, unit_id, valid_from, valid_to
)
INSERT INTO scission_circo_trace (membership_id, atom_id, unit_id,
                                  valid_from, valid_to, debut_reel, voisins)
SELECT i.membership_id, i.atom_id, i.unit_id, i.valid_from, i.valid_to,
       p.debut, p.voisins
  FROM ins i
  JOIN sc_periode p ON p.atom_id = i.atom_id
                   AND p.circo   = i.unit_id
                   AND p.valid_from = i.valid_from;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Posé, par décennie d''apparition réelle ==='
SELECT coalesce(((extract(year FROM debut_reel)::int / 10) * 10)::text,
                'aucune circo native') AS decennie,
       count(DISTINCT atom_id) AS atomes, count(*) AS periodes
  FROM scission_circo_trace GROUP BY 1 ORDER BY 1;
-- La ligne « aucune circo native » est le premier angle mort réparé : ces
-- atomes n'avaient AUCUNE circonscription, à aucune date, et l'ancienne
-- sélection ne pouvait pas les voir. Attendu de l'ordre de 270 atomes.

\echo ''
\echo '=== 2bis. Villeneuve-la-Garenne, témoin du trou INTÉRIEUR ==='
SELECT m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 40' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  LEFT JOIN scission_circo_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '92078' AND m.niveau = 'circo'
 ORDER BY m.valid_from;
-- Née en 1929 par détachement de Gennevilliers (Wikipédia, fiche Cassini
-- 40353). Attendu : plus aucune interruption entre 1870 et 1941. Le bloc
-- 1893-1928 doit porter « posé par 40 » ; sa mère, elle, a toujours eu la
-- chaîne complète — ce n'était donc pas un manque de source.

\echo ''
\echo '=== 3. Arrien-en-Bethmale, le cas qui a révélé le défaut ==='
SELECT m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 40' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  LEFT JOIN scission_circo_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '09017' AND m.niveau = 'circo'
 ORDER BY m.valid_from;
-- Attendu : une chaîne continue depuis 1870, alternant L0901@1870 et
-- U0903@1876 au rythme des changements de mode de scrutin, puis la ligne
-- native de 1931.

\echo ''
\echo '=== 4. Aucun atome dans deux circos à la même date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode
          FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0.

\echo ''
\echo '=== 5. Trou résiduel : atomes sans circo alors qu''ils ont un canton ==='
SELECT (extract(year FROM d)::int) AS annee,
       count(*) AS atomes_sans_circo
  FROM (VALUES ('1870-06-01'::date), ('1890-06-01'), ('1910-06-01'),
               ('1930-06-01')) v(d)
  JOIN membership mc ON mc.niveau = 'canton' AND mc.periode @> v.d
 WHERE NOT EXISTS (SELECT 1 FROM membership mi
                    WHERE mi.atom_id = mc.atom_id AND mi.niveau = 'circo'
                      AND mi.periode @> v.d)
 GROUP BY 1 ORDER BY 1;
-- Ce qui reste doit être l'Alsace-Moselle et les cantons dont aucun membre
-- n'avait de circonscription. À comparer au même chiffre AVANT le passage.

\echo ''
\echo '=== 6. Avant / après : ce que le correctif a comblé ==='
-- Le trou d'AVANT ne se mesure plus directement, le correctif étant posé. Mais
-- la trace le reconstitue : il suffit d'ajouter au trou résiduel le nombre
-- d'atomes que 40 couvre à cette date.
WITH dates(d) AS (
    VALUES ('1870-06-01'::date), ('1890-06-01'), ('1910-06-01'), ('1930-06-01')
),
reste AS (
    SELECT d, count(*) AS apres
      FROM dates
      JOIN membership mc ON mc.niveau = 'canton' AND mc.periode @> d
     WHERE NOT EXISTS (SELECT 1 FROM membership mi
                        WHERE mi.atom_id = mc.atom_id AND mi.niveau = 'circo'
                          AND mi.periode @> d)
     GROUP BY d
),
comble AS (
    SELECT d, count(DISTINCT t.atom_id) AS pose
      FROM dates
      JOIN scission_circo_trace t
        ON daterange(t.valid_from, t.valid_to, '[)') @> d
     GROUP BY d
)
SELECT extract(year FROM r.d)::int          AS annee,
       r.apres + coalesce(c.pose, 0)        AS trou_avant,
       coalesce(c.pose, 0)                  AS comble_par_40,
       r.apres                              AS trou_apres,
       round(100.0 * coalesce(c.pose, 0)
             / nullif(r.apres + coalesce(c.pose, 0), 0), 1) AS pct_comble
  FROM reste r LEFT JOIN comble c USING (d)
 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 7. Pour défaire
--
--   DELETE FROM membership m USING scission_circo_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE scission_circo_trace;
-- ---------------------------------------------------------------------------
-- fin du § 40
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 43 — ancien 43_circo_fraction.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e43
-- ============================================================================
-- circo_1986_2012.sql § 43 — rendre leur circonscription aux atomes-fractions
--
--   psql -d histgis -v etape=43 -f sql/circo_1986_2012.sql
--
-- Le défaut, trouvé le 20 août 2026 par Biarritz
-- ----------------------------------------------
-- Adrien, sur la carte : « je vois des communes disparaître entre 1987 et
-- 2000 ». De 1987 à 1999 la couche cantonale n'existe pas — c'est le trou
-- 1941-1998 — et seule la couche des circonscriptions alimente l'affichage.
-- Une commune sans circonscription y est donc invisible.
--
-- Mesuré sur les Basses-Pyrénées : **quatre polygones** ne sont couverts par
-- aucun atome rattaché — Biarritz, Anglet, Lacq et Nay. Pau, pourtant coupée
-- elle aussi, s'affiche normalement.
--
-- La différence tient à l'ORIGINE des atomes-fractions. `cantons.sql § 24`
-- en compte 998 : **266 héritées de TRF-GIS** pour 1870-1940, que le même code
-- de canton fait retrouver, et **732 créées par lui**. Pau repose sur des
-- fractions héritées, Biarritz sur des fractions créées.
--
-- Or `24` a été reconstruit le 17 août : il a supprimé ses 732 atomes, et la
-- suppression a **cascadé sur `membership`**, emportant les rattachements de
-- circonscription que `27` et `28` avaient posés dessus. `24` a bien recréé les
-- atomes ; rien n'a recréé les circonscriptions.
--
-- Mesure qui tranche : sur la période 1986-2010, 36 353 rattachements de
-- circonscription, dont **261 seulement sur des fractions** — les héritées. Les
-- 732 autres en ont zéro.
--
-- Ce n'est donc pas un défaut du chargeur : c'est une dépendance de chaîne non
-- écrite, la même qui a fait échouer `24` le 17 août. Elle est désormais dans
-- `sql/README.md`.
--
-- Pourquoi ce fichier plutôt qu'un rejeu de 27 et 28
-- --------------------------------------------------
-- `27` et `28` sont rejouables : ils retirent leur passage par leur trace. Mais
-- ils retirent aussi **leurs unités**, et depuis leur premier passage `15`,
-- `41` et `42` ont posé des rattachements qui les référencent. La clé étrangère
-- `membership_unit_fk` refuserait, exactement comme pour `24`.
--
-- Il faudrait donc défaire trois fichiers, rejouer les deux couches, puis les
-- refaire. Beaucoup de mouvement pour reposer ce qui manque. Ce fichier ne crée
-- **aucune unité, aucun atome, aucune géométrie** : il repose uniquement les
-- rattachements absents, par la même résolution que `27` et `28`.
--
-- La règle
-- --------
--   « Une ligne source dont l'atome résolu n'a AUCUNE circonscription sur la
--     période de sa couche reçoit celle que la source lui donne. »
--
-- Aucune interprétation : c'est la requête de `27` et `28`, restreinte à ce qui
-- manque. Si un atome a déjà une circonscription sur la période, on ne touche à
-- rien — ce fichier ne corrige pas une attribution, il comble une absence.
--
-- Trois garde-fous
-- ----------------
--   1. Les tables source `circo86_src` et `circo_src`, laissées en base par
--      `28` et `27`, doivent exister. Sans elles on ne sait rien.
--   2. L'unité visée doit exister. On ne crée aucune circonscription : si elle
--      manque, c'est que la couche n'a pas été chargée, et il faut la charger.
--   3. Rien n'est posé sur un atome qui a déjà une circonscription sur la
--      période, ni sur une période déjà occupée.
--
-- Réversible : `circo_fraction_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set d86_debut '1986-11-24'
-- Bascule alignée sur `27`, `28` et `40_outremer` : 10 juin 2012. Voir
-- l'en-tête de `circo_1986_2012.sql § 28`. Corrigé le 20 août 2026.
\set d86_fin   '2012-06-10'
\set d09_debut '2012-06-10'
\set d09_fin   '2013-01-01'
-- Même date de référence que `27` et `28` pour lire la structure cantonale :
-- c'est elle qui a servi à découper les atomes-fractions.
\set date_canton '2012-06-01'

DO $$
BEGIN
    IF to_regclass('histgis.circo86_src') IS NULL
    OR to_regclass('histgis.circo_src')   IS NULL THEN
        RAISE EXCEPTION 'circo86_src ou circo_src absente : jouer 28 et 27 avant.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS circo_fraction_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    couche        text NOT NULL,      -- '1986' ou '2009'
    insee         char(5),
    canton_source text,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_fraction_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE circo_fraction_trace;

-- ---------------------------------------------------------------------------
-- 1. Résolution, identique à celle de 27 et 28
--
-- `DISTINCT ON (canton, insee, circo)` avec préférence à l'atome dont le canton
-- CONCORDE avec celui de la ligne source : c'est ce qui envoie chaque fraction
-- vers la bonne ligne. Pour Biarritz, la ligne du canton 6408 choisit
-- `4174#6408` et celle du canton 6444 choisit `4174#6444`.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cf_rat;
CREATE TEMP TABLE cf_rat AS
SELECT '1986' AS couche, s.canton, s.insee, s.circo || '@1986' AS unit_id,
       a.atom_id, :'d86_debut'::date AS d0, :'d86_fin'::date AS d1
  FROM (SELECT DISTINCT ON (s.canton, s.insee, s.circo)
               s.canton, s.insee, s.circo, a.atom_id
          FROM circo86_src s
          JOIN atom a       ON a.insee_geofla = s.insee
          JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                           AND m.periode @> :'date_canton'::date
         WHERE s.niveau = 'commune'
         ORDER BY s.canton, s.insee, s.circo,
                  (m.unit_id = s.canton) DESC, a.atom_id) s
  JOIN atom a ON a.atom_id = s.atom_id
UNION ALL
SELECT '2009', s.canton, s.insee, s.circo || '@2009',
       a.atom_id, :'d09_debut'::date, :'d09_fin'::date
  FROM (SELECT DISTINCT ON (s.canton, s.insee, s.circo)
               s.canton, s.insee, s.circo, a.atom_id
          FROM circo_src s
          JOIN atom a       ON a.insee_geofla = s.insee
          JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                           AND m.periode @> :'date_canton'::date
         WHERE s.niveau = 'commune'
         ORDER BY s.canton, s.insee, s.circo,
                  (m.unit_id = s.canton) DESC, a.atom_id) s
  JOIN atom a ON a.atom_id = s.atom_id;

-- ---------------------------------------------------------------------------
-- 2. Ce qui manque : l'atome n'a AUCUNE circonscription sur la période
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cf_manque;
CREATE TEMP TABLE cf_manque AS
SELECT DISTINCT r.couche, r.atom_id, r.unit_id, r.insee, r.canton, r.d0, r.d1
  FROM cf_rat r
 WHERE NOT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = r.atom_id AND m.niveau = 'circo'
                      AND m.periode && daterange(r.d0, r.d1, '[)'))
   -- garde-fou 2 : l'unité doit exister, on n'en crée aucune
   AND EXISTS (SELECT 1 FROM unit u
                WHERE u.unit_id = r.unit_id AND u.niveau = 'circo');

-- Un atome ne peut relever que d'une circonscription par couche. Si la source
-- en donne deux, on ne tranche pas : on écarte et on le dit.
DROP TABLE IF EXISTS cf_ambigu;
CREATE TEMP TABLE cf_ambigu AS
SELECT couche, atom_id, count(DISTINCT unit_id) AS n,
       string_agg(DISTINCT unit_id, ' / ') AS unites
  FROM cf_manque GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1;

DELETE FROM cf_manque m USING cf_ambigu a
 WHERE a.couche = m.couche AND a.atom_id = m.atom_id;

\echo ''
\echo '=== 1. Ce qui manque, par couche ==='
SELECT couche, count(*) AS rattachements,
       count(DISTINCT atom_id) AS atomes,
       count(DISTINCT insee)   AS communes
  FROM cf_manque GROUP BY 1 ORDER BY 1;
-- Mesuré le 20 août 2026 avant correctif : 261 rattachements de circo sur
-- fractions pour 998 fractions existantes. Le manque doit être de l'ordre des
-- 732 fractions créées par `24`, par couche.

\echo ''
\echo '--- écartés faute de circonscription unique (rien n''est posé) ---'
SELECT * FROM cf_ambigu ORDER BY couche, atom_id LIMIT 20;

-- ---------------------------------------------------------------------------
-- 3. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', d0, d1 FROM cf_manque
    RETURNING membership_id, atom_id, unit_id, valid_from
)
INSERT INTO circo_fraction_trace (membership_id, atom_id, unit_id, couche,
                                  insee, canton_source)
SELECT i.membership_id, i.atom_id, i.unit_id, m.couche, m.insee, m.canton
  FROM ins i
  JOIN cf_manque m ON m.atom_id = i.atom_id AND m.unit_id = i.unit_id
                  AND m.d0 = i.valid_from;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Posé ==='
SELECT couche, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       count(DISTINCT insee) AS communes
  FROM circo_fraction_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 3. Les quatre communes du 64 qui ont révélé le défaut ==='
SELECT a.insee_geofla, coalesce(n.nom, '?') AS commune, a.atom_id,
       m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 43' END AS origine
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'circo'
                   AND m.valid_to > DATE '1986-01-01'
  LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
  LEFT JOIN circo_fraction_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla IN ('64122', '64024', '64300', '64417')
 ORDER BY a.insee_geofla, a.atom_id, m.valid_from;
-- Attendu : Biarritz 64-06, Anglet 64-05, Lacq 64-03, Nay 64-02, sur leurs
-- deux fractions chacune, pour les deux couches.

\echo ''
\echo '=== 4. Aucun atome dans deux circonscriptions à la même date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0.

\echo ''
\echo '=== 5. Chevauchements (doit valoir 0) ==='
SELECT count(*) AS chevauchements
  FROM membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

\echo ''
\echo '=== 6. Polygones sans circonscription au 1er juin 1990 ==='
\echo '    LA recette de ce fichier : c''est ce que la carte montre entre 1987'
\echo '    et 1999, où la couche cantonale n''existe pas. On teste le POLYGONE,'
\echo '    pas l''atome — un polygone porté par plusieurs atomes est couvert dès'
\echo '    que l''un d''eux est rattaché.'
SELECT count(*) AS polygones_sans_circo,
       round(sum(km2)) AS km2
  FROM (SELECT md5(ST_AsEWKB(ag.geom)) AS cle,
               max(ST_Area(ag.geom) / 1e6) AS km2
          FROM atom_geom ag
         GROUP BY 1
        HAVING NOT bool_or(EXISTS (
                   SELECT 1 FROM membership m
                    WHERE m.atom_id = ag.atom_id AND m.niveau = 'circo'
                      AND m.periode @> DATE '1990-06-01'))) x;
-- Attendu : très bas. Les communes légitimement absentes de la couche de 1986
-- (Tende et La Brigue avant 1947 sont hors période ; les communes nées après
-- 1986) doivent seules y figurer.

-- ---------------------------------------------------------------------------
-- 5. Pour défaire
--
--   DELETE FROM membership m USING circo_fraction_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE circo_fraction_trace;
-- ---------------------------------------------------------------------------
-- fin du § 43
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 47 — ancien 47_circo_mere.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e47
-- ============================================================================
-- circo_1986_2012.sql § 47 — la circonscription de la MÈRE, quand les voisins se taisent
--
--   psql -d histgis -v etape=47 -f sql/circo_1986_2012.sql        # depuis la RACINE
--
-- Ce qu'il complète
-- -----------------
-- `circo_1986_2012.sql § 40` comble les trous de la couche circo par l'unanimité
-- des VOISINS DE CANTON. C'est une réponse par procuration, et elle est muette
-- dans un cas : quand aucun autre membre du canton n'a lui-même de
-- circonscription à cette date.
--
-- Le cas pur, trouvé le 20 août 2026 sur la carte
-- -----------------------------------------------
-- **Port-Saint-Louis-du-Rhône**, née en 1904 par détachement d'Arles, n'a
-- aucune circonscription de 1870 à 1901. Son canton 1304 ne compte alors que
-- deux membres : elle, et une FRACTION d'Arles — laquelle n'a pas de
-- circonscription précisément parce que le garde-fou 3 de `40` écarte les
-- fractions. Le voisin unique est muet par construction : la circularité est
-- parfaite, et aucun élargissement de `40` ne l'ouvrirait.
--
-- Pourtant la réponse est à côté. L'atome PLEIN d'Arles, `1256`, porte une
-- chaîne continue de 1870 à 1941. Le territoire de Port-Saint-Louis étant
-- arlésien jusqu'en 1904, il relevait de ces circonscriptions-là.
--
-- La règle
-- --------
--   « Quand un atome plein n'a pas de circonscription, que ses voisins de
--     canton n'en ont pas non plus, et que la mère nommée par HAC en a une
--     seule à cette date, l'atome reçoit celle de sa mère. »
--
-- C'est le principe de `communes.sql § 46` — la filiation répond mieux que
-- la procuration — porté sur la couche électorale.
--
-- Pourquoi une règle et non un cas nommé
-- --------------------------------------
-- `48_diag_mere_muette.sql` a mesuré la classe AVANT que ce fichier soit
-- écrit : **32 années-communes, un seul atome**. Il aurait donc été tentant
-- d'inscrire Port-Saint-Louis en dur, comme `communes.sql § 44` le
-- fait pour Cherré. Deux raisons de ne pas le faire.
--
-- La première est que la classe n'est petite qu'AUJOURD'HUI. Elle est tenue
-- basse par le garde-fou 3 de `40`, qui prive 243 fractions de
-- circonscription ; le jour où celles-ci en recevront une — après
-- ANR-COMMUNES — d'autres communes cesseront d'avoir des voisins muets, mais
-- d'autres encore apparaîtront. Une règle s'adapte, une liste non.
--
-- La seconde est qu'une règle mesurée se réfute. Si elle se met un jour à
-- poser des dizaines de cas douteux, la recette 2 le montrera. Un cas écrit en
-- dur ne dit jamais qu'il a cessé d'être vrai.
--
-- Six garde-fous
-- --------------
--   1. Atomes PLEINS seulement. Les fractions restent hors jeu tant qu'elles
--      partagent le polygone de leur mère — 14 281 km² seraient dessinés deux
--      fois. Décision du 20 août 2026, à rouvrir le 1er septembre.
--   2. Les voisins de canton doivent être MUETS. Là où `40` sait répondre, il
--      répond ; ce fichier ne le contredit jamais, il ramasse derrière lui.
--   3. La filiation vient de HAC, résolue de façon UNIQUE (`voie = 'unique'`).
--   4. La mère est retrouvée par son `cassini`, jamais par son nom.
--   5. La mère doit avoir UNE SEULE circonscription à cette date. Une mère
--      partagée entre deux circos ne dit pas laquelle vaut pour la fille.
--   6. Rien n'est posé sur une période déjà occupée.
--
-- Et un contrôle gratuit, en recette 3
-- ------------------------------------
-- Port-Saint-Louis porte NATIVEMENT `U1303@1902` à partir de 1902. La chaîne
-- de sa mère s'arrête sur `U1303@1889`, qui court jusqu'en 1902. Les deux se
-- raccordent donc sans rupture ni chevauchement, sur la même circonscription
-- de Bouches-du-Rhône. **La donnée confirme la filiation d'elle-même**, sans
-- que HAC ni Wikipédia aient à être crus sur parole. C'est le contraire du
-- piège de Cherré, où le témoin était resté muet.
--
-- Réversible : `circo_mere_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- Prérequis : `40` et `46` joués — `hac_filiation` est créée par `46`.
-- Place dans la chaîne : APRÈS `46`, AVANT `40`. Une réponse directe passe
-- toujours avant une réponse par procuration.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.hac_filiation') IS NULL THEN
        RAISE EXCEPTION 'hac_filiation absente : jouer communes.sql § 46 '
                        'avant (c''est lui qui charge la filiation HAC).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS circo_mere_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    cassini_mere  text NOT NULL,
    nom_mere_hac  text,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_mere_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE circo_mere_trace;

-- ---------------------------------------------------------------------------
-- 1. Les années où la couche circo existe
--
-- Bornée par la donnée et non par une constante : entre 1941 et 1986 il n'y a
-- AUCUNE circonscription dans la base, et l'absence n'y est pas un trou. Sans
-- ce filtre, chaque atome serait candidat sur quarante-cinq ans.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_annee;
-- Échantillonné au 1er décembre, comme `40_scission_circo` et comme
-- `MOIS_JOUR` dans `cartes/export_web.py` : deux bornes de la couche circo
-- tombent en cours d'année (24 novembre 1986, 10 juin 2012), et les trois
-- doivent regarder l'année à la même date.
CREATE TEMP TABLE cm_annee AS
SELECT y, make_date(y, 12, 1) AS d
  FROM generate_series(
           -- Niveau CANTON, et non tous niveaux : depuis `54`, `min(valid_from)`
           -- sur tout `membership` vaut 1815 (Paris), et la serie balayait
           -- cinquante-cinq annees ou aucun atome n'a de canton — donc aucune
           -- candidate possible. Provablement vide, mais coûteux et trompeur.
           -- Aligné le 6 septembre 2026 sur `42` et `46`, où le même
           -- glissement changeait, lui, le RÉSULTAT.
           extract(year FROM (SELECT min(valid_from) FROM membership
                               WHERE niveau = 'canton'))::int,
           extract(year FROM (SELECT max(valid_to)   FROM membership))::int - 1
       ) y
 WHERE EXISTS (SELECT 1 FROM membership mx
                WHERE mx.niveau = 'circo'
                  AND mx.periode @> make_date(y, 12, 1));

-- ---------------------------------------------------------------------------
-- 2. Garde-fous 1 et 2 : atome plein, sans circo, dont les voisins se taisent
-- ---------------------------------------------------------------------------
-- EN DEUX TEMPS, et ce n'est pas une coquetterie.
--
-- La première version fondait les deux conditions dans une seule requête. Le
-- planificateur appliquait alors le test des voisins — corrélé sur le canton,
-- donc coûteux — à l'ensemble du produit années × atomes, soit des millions de
-- lignes. Le fichier a tourné vingt minutes sans rendre la main, pour poser
-- quatre lignes. `48_diag_mere_muette.sql`, qui fait le même calcul en deux
-- temps, répond en quelques secondes.
--
-- Réduire d'abord, tester ensuite : la table des trous est petite (quelques
-- dizaines de milliers de lignes), et c'est à elle seule qu'on demande ce que
-- disent les voisins.
-- PARTIR DE LA FILIATION, et non des années.
--
-- Ce fichier ne peut poser que là où HAC nomme une mère de façon unique :
-- `hac_filiation` compte 444 lignes, quand le produit années × atomes en
-- compte 3,6 millions. Conduire la requête par la table la plus sélective
-- réduit le problème d'un facteur mille.
--
-- La première version balayait tous les couples année × atome avant de
-- confronter à la filiation. Elle a tourné six minutes sans finir, le
-- 20 août 2026 — la deuxième fois dans la même soirée que je place le filtre
-- coûteux avant le filtre sélectif. **L'ordre des jointures n'est pas un
-- détail d'optimisation : c'est la différence entre une requête et une attente.**
DROP TABLE IF EXISTS cm_trou;
CREATE TEMP TABLE cm_trou AS
SELECT mc.atom_id, a.cassini, y.y, y.d, mc.unit_id AS canton
  FROM hac_filiation f
  JOIN atom a ON a.cassini = f.cassini_fille AND NOT a.fraction
  JOIN membership mc ON mc.atom_id = a.atom_id AND mc.niveau = 'canton'
  JOIN cm_annee y ON mc.periode @> y.d
 WHERE f.voie = 'unique'
   AND NOT EXISTS (SELECT 1 FROM membership mx
                    WHERE mx.atom_id = mc.atom_id AND mx.niveau = 'circo'
                      AND mx.periode @> y.d);

CREATE INDEX cm_trou_idx ON cm_trou (canton, d);
ANALYZE cm_trou;

DROP TABLE IF EXISTS cm_muet;
CREATE TEMP TABLE cm_muet AS
SELECT t.*
  FROM cm_trou t
 WHERE NOT EXISTS (
       SELECT 1 FROM membership mk
         JOIN membership mv ON mv.atom_id = mk.atom_id AND mv.niveau = 'circo'
                           AND mv.periode @> t.d
        WHERE mk.niveau = 'canton' AND mk.unit_id = t.canton
          AND mk.atom_id <> t.atom_id AND mk.periode @> t.d);

ANALYZE cm_muet;

-- ---------------------------------------------------------------------------
-- 3. Garde-fous 3, 4 et 5 : ce que dit la mère, si elle dit une seule chose
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_dicte;
CREATE TEMP TABLE cm_dicte AS
SELECT m.atom_id, m.y, f.cassini_mere, f.nom_mere_hac,
       min(mv.unit_id) AS circo
  FROM cm_muet m
  JOIN hac_filiation f ON f.cassini_fille = m.cassini AND f.voie = 'unique'
  JOIN atom am ON am.cassini = f.cassini_mere AND NOT am.fraction
  JOIN membership mv ON mv.atom_id = am.atom_id AND mv.niveau = 'circo'
                    AND mv.periode @> m.d
 GROUP BY m.atom_id, m.y, f.cassini_mere, f.nom_mere_hac
HAVING count(DISTINCT mv.unit_id) = 1;

-- ---------------------------------------------------------------------------
-- 4. Recoller les années consécutives en périodes
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_periode;
CREATE TEMP TABLE cm_periode AS
WITH marque AS (
    SELECT *,
           y - row_number() OVER (PARTITION BY atom_id, circo ORDER BY y)
               AS groupe
      FROM cm_dicte
)
SELECT atom_id, circo, cassini_mere, nom_mere_hac,
       make_date(min(y), 1, 1)     AS valid_from,
       make_date(max(y) + 1, 1, 1) AS valid_to
  FROM marque
 GROUP BY atom_id, circo, cassini_mere, nom_mere_hac, groupe;

-- Garde-fou 7 : ne jamais emprunter une unité en dehors de sa propre vie.
-- Les périodes sont recollées par années civiles, mais deux découpages
-- électoraux commencent en cours d'année. Même raisonnement et même remède
-- qu'au garde-fou 5 de `circo_1986_2012.sql § 40`.
DROP TABLE IF EXISTS cm_vie;
CREATE TEMP TABLE cm_vie AS
SELECT unit_id, min(valid_from) AS debut, max(valid_to) AS fin
  FROM membership WHERE niveau = 'circo' GROUP BY unit_id;

UPDATE cm_periode p
   SET valid_from = greatest(p.valid_from, v.debut),
       valid_to   = least(p.valid_to,   v.fin)
  FROM cm_vie v
 WHERE v.unit_id = p.circo;

DELETE FROM cm_periode WHERE valid_from >= valid_to;

-- Refermer la couture ouverte par le bornage, uniquement si le trou tient dans
-- une seule année civile. Même raisonnement qu'en `circo_1986_2012.sql § 40` :
-- une couture se referme, un vide de quarante-huit ans ne se referme pas.
UPDATE cm_periode p
   SET valid_to = least(s.suivant, v.fin)
  FROM (SELECT atom_id, circo, valid_from,
               lead(valid_from) OVER (PARTITION BY atom_id ORDER BY valid_from)
                   AS suivant
          FROM cm_periode) s,
       cm_vie v
 WHERE s.atom_id = p.atom_id AND s.circo = p.circo
   AND s.valid_from = p.valid_from
   AND v.unit_id = p.circo
   AND s.suivant IS NOT NULL
   AND s.suivant > p.valid_to
   AND date_trunc('year', s.suivant) = date_trunc('year', p.valid_to);

-- Garde-fou 6 : ne jamais chevaucher un rattachement déjà présent. La
-- contrainte EXCLUDE le refuserait, mais autant ne pas lui faire annuler la
-- transaction entière.
DELETE FROM cm_periode p
 WHERE EXISTS (
    SELECT 1 FROM membership m
     WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
       AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

\echo ''
\echo '=== 1. Ce qui va etre pose ==='
SELECT count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
  FROM cm_periode;
-- Mesure du 20 aout 2026, avant ecriture : 4 periodes, 1 atome, 1870 -> 1902.

-- ---------------------------------------------------------------------------
-- 5. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', valid_from, valid_to
      FROM cm_periode
    RETURNING membership_id, atom_id, unit_id, valid_from, valid_to
)
INSERT INTO circo_mere_trace (membership_id, atom_id, unit_id,
                              valid_from, valid_to, cassini_mere, nom_mere_hac)
SELECT i.membership_id, i.atom_id, i.unit_id, i.valid_from, i.valid_to,
       p.cassini_mere, p.nom_mere_hac
  FROM ins i
  JOIN cm_periode p ON p.atom_id = i.atom_id
                   AND p.circo   = i.unit_id
                   AND p.valid_from = i.valid_from;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Qui a recu quoi, et de quelle mere ==='
SELECT coalesce(n.nom, '?') AS commune, coalesce(n.dep, '?') AS dep,
       t.nom_mere_hac AS mere, count(*) AS periodes,
       min(t.valid_from) AS de, max(t.valid_to) AS a
  FROM circo_mere_trace t
  JOIN atom a ON a.atom_id = t.atom_id
  LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
 GROUP BY 1, 2, 3 ORDER BY periodes DESC, 2, 1;
-- Si cette liste s'allonge un jour au-dela de quelques communes, la relire
-- avant de la croire : la regle vaut par sa rarete autant que par sa logique.

\echo ''
\echo '=== 3. Port-Saint-Louis-du-Rhone : la jonction avec la chaine native ==='
-- `scission_circo_trace` est la table de `40`, et `40` passe APRES ce fichier
-- dans `rejouer_apres_rebuild.sh` -- a dessein, voir le commentaire qui les
-- ordonne. Sur une base reconstruite elle n'existe donc pas encore ici, et la
-- jointure arretait la chaine (cinquieme passage, 22 septembre 2026) -- APRES
-- la pose, sur un paragraphe de lecture. Sur `histgis`, `40` avait ete joue
-- en aout hors de toute chaine : la table etait la, le defaut invisible.
-- Meme famille qu'`anr_commune` ou `hac_filiation` : un fichier joue a la
-- main sur une base deja peuplee ne dit rien de ce qu'il lit.
--
-- Sans `40`, aucune ligne ne peut venir de lui ; le controle de jonction
-- ci-dessous reste entier.
SELECT to_regclass('scission_circo_trace') IS NOT NULL AS a_40 \gset
\if :a_40
SELECT m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NOT NULL THEN 'pose par 47 (mere Arles)'
            WHEN s.membership_id IS NOT NULL THEN 'pose par 40 (voisins)'
            ELSE '' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  LEFT JOIN circo_mere_trace   t ON t.membership_id = m.membership_id
  LEFT JOIN scission_circo_trace s ON s.membership_id = m.membership_id
 WHERE a.insee_geofla = '13078' AND m.niveau = 'circo'
 ORDER BY m.valid_from;
\else
\echo '    (40 pas encore joue : aucune ligne ne peut venir de lui)'
SELECT m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NOT NULL THEN 'pose par 47 (mere Arles)'
            ELSE '' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  LEFT JOIN circo_mere_trace   t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '13078' AND m.niveau = 'circo'
 ORDER BY m.valid_from;
\endif
-- CONTROLE : la derniere ligne posee par 47 doit etre U1303@1889, se fermant
-- exactement ou s'ouvre la ligne NATIVE U1303@1902. Meme circonscription, pas
-- de trou, pas de chevauchement. La donnee confirme la filiation d'elle-meme.
-- Si la jonction ne se fait pas, la filiation est a rouvrir — pas a forcer.

\echo ''
\echo '=== 4. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode
          FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0.

\echo ''
\echo '=== 5. Pour tout defaire ==='
\echo '    DELETE FROM membership m USING circo_mere_trace t'
\echo '     WHERE t.membership_id = m.membership_id;'
\echo '    TRUNCATE circo_mere_trace;'
-- fin du § 47
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 49 — ancien 49_circo_1986_partage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e49
-- ============================================================================
-- circo_1986_2012.sql § 49 — lever les indéterminations du découpage de 1986
--
--   python3 circo/resoudre_1986_partage.py
--   psql -d histgis -v partage=circo/circo_1986_partage.csv \
--        -v etape=49 -f sql/circo_1986_2012.sql          # depuis la RACINE
--
-- Le trou
-- -------
-- `circo_1986_2012.sql § 28` charge le tableau de correspondance du ministère de
-- l'Intérieur, dont la colonne « 1986 » vaut parfois « 16 et 17 » : le canton
-- de 2012, qui sert de clé, chevauchait deux circonscriptions de 1986.
-- `extrait_circo.py` a écarté ces cas plutôt que de trancher — **125 communes,
-- 13 cantons**, dans `circo_1986_indetermine.csv`.
--
-- Sur la carte, ces communes n'apparaissaient pas du tout, ce qui donnait à voir
-- une lacune de la base là où il y avait une incertitude documentée. C'est le
-- signalement du 20 août 2026 : « certains cantons ne sont pas présents dans le
-- Nord, ce qui enlève également les communes ».
--
-- La source, et pourquoi elle a le droit de trancher
-- --------------------------------------------------
-- Le **§ 5 de l'atlas Gaudillère** énumère les cantons divisés de 1986 et dit,
-- pour chacun, quelles communes vont dans quelle circonscription. Elle est
-- INDÉPENDANTE du ministère : elle ne recopie pas la donnée qu'elle lève.
--
-- Et elle se contrôle. Pour chacun des 13 cantons, le ministère annonçait une
-- PAIRE de circonscriptions possibles sans dire laquelle ; l'atlas nomme les
-- communes. Les deux sources se recoupent donc sur la paire, et divergent
-- seulement sur la répartition — que seule l'une des deux donne.
--
--   circonscriptions posées hors de la paire annoncée : **0 sur 118**
--
-- Ce n'est pas une vérification de forme : un écart aurait signalé une règle
-- mal transcrite, un canton mal identifié, ou une confusion entre les
-- découpages cantonaux de 1986 et de 2012.
--
-- Trois degrés de certitude, portés par la colonne `voie`
-- -------------------------------------------------------
--   `nommee`   42 — la commune est nommée dans le texte ;
--   `reste`    72 — elle tombe sous « le reste du canton » ;
--   `reserve`   4 — idem, mais l'identification du canton de 1986 avec celui de
--                   2012 repose sur une correspondance de noms entre deux
--                   découpages cantonaux. Douai-Nord-Est, créé en 1991
--                   (décret n° 91-216), rattaché au « canton douai ouest » du
--                   texte. À relire sur l'original.
--
-- Ce qui reste, et pourquoi
-- -------------------------
-- **10 communes.** Les arrondissements de Lyon et Roubaix, que l'atlas exclut
-- explicitement de son § 5 ; Drancy, Dugny et Le Bourget, dont le canton
-- chevauche TROIS circonscriptions ; Cappelle-la-Grande et Saint-Pol-sur-Mer,
-- dans un canton de Dunkerque que le texte ne traite pas. Elles restent
-- indéterminées, et c'est exact.
--
-- Deux désaccords, signalés et non résolus
-- ----------------------------------------
-- L'atlas déclare divisés les cantons de **Douai-Ouest** et de **Condé-sur-
-- Escaut**, que le ministère donne d'un seul tenant. Aucune des deux sources
-- n'a autorité sur l'autre ici. Consigné dans `circo/annexe_vi.md`.
--
-- Réversible : `circo_partage_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- Prérequis : `24` (atomes-fractions) et `28` (unités de 1986) joués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?partage}
\else
  \set partage 'circo/circo_1986_partage.csv'
  \echo 'partage non fourni : circo/circo_1986_partage.csv par défaut'
\endif

-- Mêmes bornes que `28`. Le 10 juin 2012 est le premier tour du renouvellement
-- général à partir duquel l'ordonnance n° 2009-935 s'applique.
\set debut '1986-11-24'
\set fin   '2012-06-10'
\set date_canton '2012-06-01'

DO $$
BEGIN
    IF to_regclass('histgis.circo1986_trace') IS NULL THEN
        RAISE EXCEPTION 'circo_1986_2012.sql § 28 doit être joué avant : ce fichier '
                        'complète sa couche, il ne la remplace pas.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS circo_partage_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    canton_2012   text NOT NULL,
    insee         char(5) NOT NULL,
    voie          text NOT NULL,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_partage_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE circo_partage_trace;

-- ---------------------------------------------------------------------------
-- 1. La source
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS partage_src;
CREATE TABLE partage_src (
    canton text, insee char(5), nom text, circo text, voie text
);
\set cmd '\\copy partage_src FROM ' :'partage' ' WITH (FORMAT csv, HEADER true)'
:cmd

\echo ''
\echo '=== 1. Source lue ==='
SELECT count(*) AS lignes, count(DISTINCT insee) AS communes,
       count(DISTINCT canton) AS cantons,
       count(*) FILTER (WHERE voie = 'nommee')  AS nommees,
       count(*) FILTER (WHERE voie = 'reste')   AS reste,
       count(*) FILTER (WHERE voie = 'reserve') AS reserve
  FROM partage_src;

-- ---------------------------------------------------------------------------
-- 2. Poser la ligne sur le BON atome
--
-- Une commune coupée entre cantons a plusieurs atomes, un par canton
-- (`cassini#canton`). La source donne le canton : on choisit l'atome dont le
-- rattachement cantonal concorde, et l'atome plein à défaut. C'est la même
-- règle que `27` et `28`, et le LEFT JOIN est délibéré — une ligne qui ne
-- concorde avec aucun canton doit atterrir quand même, pas disparaître.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cp_cible;
CREATE TEMP TABLE cp_cible AS
SELECT DISTINCT ON (s.canton, s.insee)
       s.canton, s.insee, s.circo, s.voie,
       a.atom_id,
       coalesce(m.unit_id = s.canton, false) AS canton_concorde
  FROM partage_src s
  JOIN atom a ON a.insee_geofla = s.insee
  LEFT JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                        AND m.periode @> :'date_canton'::date
 ORDER BY s.canton, s.insee,
          (m.unit_id = s.canton) DESC NULLS LAST, a.atom_id;

\echo ''
\echo '=== 2. Lignes source sans atome ==='
SELECT s.canton, s.insee, s.nom
  FROM partage_src s
 WHERE NOT EXISTS (SELECT 1 FROM cp_cible c
                    WHERE c.canton = s.canton AND c.insee = s.insee);
-- Attendu : aucune.

\echo ''
\echo '=== 3. Unités de 1986 manquantes ==='
SELECT DISTINCT c.circo || '@1986' AS unite_attendue
  FROM cp_cible c
 WHERE NOT EXISTS (SELECT 1 FROM unit u
                    WHERE u.unit_id = c.circo || '@1986' AND u.niveau = 'circo');
-- Attendu : aucune. `28` les a toutes créées — l'atlas ne nomme aucune
-- circonscription que le ministère ignore.

-- ---------------------------------------------------------------------------
-- 3. Garde-fou : ne rien poser sur une période déjà occupée
--
-- Certaines de ces communes ont DÉJÀ un rattachement pour 1986 — quand le
-- ministère avait tranché pour une partie d'entre elles. On ne les contredit
-- pas : la source qui a posé reste maîtresse de sa période.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cp_pose;
CREATE TEMP TABLE cp_pose AS
SELECT c.*
  FROM cp_cible c
 WHERE EXISTS (SELECT 1 FROM unit u
                WHERE u.unit_id = c.circo || '@1986' AND u.niveau = 'circo')
   AND NOT EXISTS (
       SELECT 1 FROM membership m
        WHERE m.atom_id = c.atom_id AND m.niveau = 'circo'
          AND m.periode && daterange(:'debut', :'fin', '[)'));

\echo ''
\echo '=== 4. Ce qui va etre pose ==='
SELECT count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       count(*) FILTER (WHERE canton_concorde) AS sur_le_bon_canton
  FROM cp_pose;

\echo ''
\echo '=== 5. Ecarte parce que la periode etait deja occupee ==='
SELECT c.canton, c.insee, c.circo, c.voie
  FROM cp_cible c
 WHERE NOT EXISTS (SELECT 1 FROM cp_pose p
                    WHERE p.canton = c.canton AND p.insee = c.insee)
 ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 4. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo || '@1986', 'circo', :'debut'::date, :'fin'::date
      FROM cp_pose
    RETURNING membership_id, atom_id, unit_id
)
INSERT INTO circo_partage_trace (membership_id, atom_id, unit_id,
                                 canton_2012, insee, voie)
SELECT i.membership_id, i.atom_id, i.unit_id, p.canton, p.insee, p.voie
  FROM ins i
  JOIN cp_pose p ON p.atom_id = i.atom_id
                AND p.circo || '@1986' = i.unit_id;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 5. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 6. Pose, par departement et par voie ==='
SELECT left(t.insee, 2) AS dep, t.voie, count(*) AS communes
  FROM circo_partage_trace t GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 7. Anzin, Douai et Valenciennes ==='
SELECT t.insee, coalesce(n.nom, '?') AS commune, t.canton_2012, t.unit_id, t.voie
  FROM circo_partage_trace t
  LEFT JOIN noms_geofla n ON n.insee = t.insee
 WHERE t.insee IN ('59014', '59178', '59606', '59544', '59346', '59507')
 ORDER BY t.insee, t.canton_2012;
-- Anzin (59014) doit etre en 59-20, Saint-Saulve (59544) en 59-21 : c'est la
-- phrase de l'atlas, et c'est le cas qui a montre que la liste du § 5 n'etait
-- pas celle que nous en avions transcrite.

\echo ''
\echo '=== 8. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode
          FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0.

\echo ''
\echo '=== 9. Ce qui reste indetermine ==='
\echo '    10 communes : arrondissements de Lyon et Roubaix (exclus du § 5),'
\echo '    Drancy/Dugny/Le Bourget (canton a TROIS circonscriptions),'
\echo '    Cappelle-la-Grande et Saint-Pol-sur-Mer (canton non traite).'
\echo ''
\echo '=== 10. Pour tout defaire ==='
\echo '    DELETE FROM membership m USING circo_partage_trace t'
\echo '     WHERE t.membership_id = m.membership_id;'
\echo '    TRUNCATE circo_partage_trace;'
-- fin du § 49
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 51 — ancien 51_circo_1986_correctif.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e51
-- ============================================================================
-- circo_1986_2012.sql § 51 — corriger le découpage de 1986 là où le tableau
--                                du ministère est faux
--
--   psql -d histgis -v correctif=circo/circo_1986_correctifs.csv \
--        -v etape=51 -f sql/circo_1986_2012.sql          -- diagnostic
--   psql -d histgis -1 -v appliquer=1 \
--        -v correctif=circo/circo_1986_correctifs.csv \
--        -v etape=51 -f sql/circo_1986_2012.sql
--
-- Ce qui a été trouvé, le 21 août 2026
-- ------------------------------------
-- La carte des circonscriptions de l'Ain entre 1987 et 2012 sortait **en
-- miettes** : quatre circonscriptions pour vingt-trois morceaux disjoints. Or
-- l'article L. 125 du code électoral impose un territoire continu.
--
-- Mesuré sur les 95 départements, c'est un cas isolé. Les 25 autres
-- départements « fragmentés » de la couche 1986 le sont autant en 2009 : ce
-- sont les départements à ÎLES — Morbihan, Finistère, Charente-Maritime, Var,
-- Vendée, Côtes-d'Armor. Belle-Île n'est pas un défaut. L'Ain, lui, n'a pas
-- d'île, et sort d'un seul tenant en 2009.
--
-- La cause : la colonne « Circ. législative 1986 » de
-- `correspondance_2012.xls` est brouillée pour ce département. **Trente
-- cantons sur quarante-trois** y portent la mauvaise circonscription. La
-- colonne 2012 du même fichier, elle, est juste — c'est ce qui rend le défaut
-- invisible à toute recette interne.
--
-- La source qui fait foi
-- ----------------------
-- Loi n° 86-1197 du 24 novembre 1986 (JO du 25 novembre 1986, p. 14171), et
-- **Gaudillère, Atlas historique des circonscriptions électorales françaises,
-- p. 89**. Composition reprise par Wikipédia, article « Liste des
-- circonscriptions législatives de l'Ain », vérifiable par URL publique.
--
-- Le contrôle interne du correctif : les quatre listes totalisent **43
-- cantons, chacun une fois exactement** — ni oubli, ni doublon. C'est la
-- source elle-même qui se recoupe, avant toute confrontation à notre base.
--
-- Ce que cela oblige à réviser
-- ----------------------------
-- **`circo/note_bourg_1986.md` est faux.** Sa thèse — Bourg-en-Bresse coupée
-- entre trois circonscriptions — vient tout entière de la colonne corrompue.
-- Les trois cantons de Bourg (Est, Nord-Centre, Sud) sont dans la SEULE 1re
-- circonscription. Le décret de 1982 que la note cite reste juste pour les
-- cantons ; c'est leur affectation aux circonscriptions qui était fausse.
--
-- **`circo/circo_1986_ain.csv` est dérivé du même tableau**, donc faux aussi.
-- Il avait servi de « contrôle » et rendu zéro désaccord — comparer une source
-- à sa propre copie donne toujours zéro désaccord.
--
-- Pourquoi un fichier générique
-- -----------------------------
-- La table `circo_1986_correctifs.csv` porte `dep, canton, canton_nom, circo,
-- source`. Rien n'y est propre à l'Ain : si un autre département se révèle
-- brouillé, il s'ajoute au CSV sans toucher au SQL. La colonne `source` est
-- obligatoire et doit nommer un texte, pas un raisonnement.
--
-- 22 décembre 2026 : une colonne `insee`, vide pour un canton entier, remplie
-- pour une commune d'un canton DIVISÉ. Premier cas, Thiaucourt (54), note de
-- l'atlas donnée par Adrien : « les communes d'Arnaville, Bayonville et
-- Vandelainville, qui en font juridiquement partie mais sont enclavées entre
-- les cantons de Chambley et Dieulouard, sont placées comme ces dernières dans
-- la 6e circonscription ». Le ministère les met en 5 en 1986 et en 6 en 2012.
--
-- Réversible : `circo_correctif_trace`, section 4.
-- Prérequis : `28` joué. Sans `-v appliquer=1`, ne fait que mesurer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?correctif}
\else
  \set correctif 'circo/circo_1986_correctifs.csv'
\endif

\set date_canton '2012-06-01'

DO $$
BEGIN
    IF to_regclass('histgis.circo1986_trace') IS NULL THEN
        RAISE EXCEPTION 'circo_1986_2012.sql § 28 doit être joué avant.';
    END IF;
END $$;

DROP TABLE IF EXISTS circo_correctif_src;
CREATE TABLE circo_correctif_src (
    dep text, canton text, canton_nom text, circo text, source text,
    insee text      -- vide : le canton entier ; sinon cette commune seule
);
\set cmd '\\copy circo_correctif_src FROM ' :'correctif' ' WITH (FORMAT csv, HEADER true)'
:cmd

\echo ''
\echo '=== 1. Le correctif ==='
SELECT dep, count(DISTINCT canton) AS cantons, count(insee) AS communes_seules,
       count(DISTINCT circo) AS circos, min(source) AS source
  FROM circo_correctif_src GROUP BY dep ORDER BY dep;

-- ---------------------------------------------------------------------------
-- Ce qu'il faut changer : tout rattachement de la couche 1986 porté par un
-- atome dont le CANTON figure au correctif, et dont la circonscription diffère.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cc_cible;
CREATE TEMP TABLE cc_cible AS
SELECT m.membership_id, m.atom_id, m.unit_id AS avant,
       c.circo || '@1986' AS apres, c.canton, c.canton_nom, c.dep
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
  JOIN membership mc ON mc.atom_id = m.atom_id AND mc.niveau = 'canton'
                    AND mc.periode @> :'date_canton'::date
  JOIN atom a ON a.atom_id = m.atom_id
  JOIN circo_correctif_src c ON c.canton = mc.unit_id
                            AND (c.insee IS NULL OR c.insee = a.insee_geofla)
 WHERE m.niveau = 'circo'
   AND m.unit_id LIKE '%@1986'
   AND m.unit_id <> c.circo || '@1986';

\echo ''
\echo '=== 2. Rattachements a corriger ==='
SELECT dep, avant, apres, count(*) AS communes
  FROM cc_cible GROUP BY dep, avant, apres ORDER BY dep, avant, apres;

\echo ''
\echo '=== 3. Atomes du departement SANS canton a la date de reference ==='
-- Ceux-la ne peuvent pas etre corriges par cette voie : leur circonscription
-- restera celle du ministere. A nommer plutot qu'a ignorer.
SELECT DISTINCT a.atom_id, a.insee_geofla, coalesce(n.nom, '?') AS nom
  FROM membership m
  JOIN atom a ON a.atom_id = m.atom_id
  LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
 WHERE m.niveau = 'circo' AND m.unit_id LIKE '%@1986'
   AND left(a.insee_geofla, 2) IN (SELECT DISTINCT dep FROM circo_correctif_src)
   AND NOT EXISTS (SELECT 1 FROM membership mc
                    WHERE mc.atom_id = a.atom_id AND mc.niveau = 'canton'
                      AND mc.periode @> :'date_canton'::date)
 ORDER BY 2;

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS circo_correctif_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    avant         text NOT NULL,
    apres         text NOT NULL,
    canton        text NOT NULL,
    dep           text NOT NULL,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

INSERT INTO circo_correctif_trace (membership_id, atom_id, avant, apres, canton, dep)
SELECT membership_id, atom_id, avant, apres, canton, dep FROM cc_cible
ON CONFLICT (membership_id) DO NOTHING;

UPDATE membership m SET unit_id = c.apres
  FROM cc_cible c WHERE c.membership_id = m.membership_id;

ANALYZE membership;

\echo ''
\echo '=== 4. Apres correction ==='
SELECT u.dep, m.unit_id, count(*) AS communes
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
 WHERE m.niveau = 'circo' AND m.unit_id LIKE '%@1986'
   AND u.dep IN (SELECT DISTINCT dep FROM circo_correctif_src)
 GROUP BY 1, 2 ORDER BY 1, 2;
-- Attendu pour l'Ain : 01-01 puis 01-02, 01-03, 01-04, sans commune orpheline.

\echo ''
\echo '=== 5. Aucun atome dans deux circos a la meme date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\echo ''
\echo '=== 6. Pour tout defaire ==='
\echo '    UPDATE membership m SET unit_id = t.avant'
\echo '      FROM circo_correctif_trace t WHERE t.membership_id = m.membership_id;'
\echo '    TRUNCATE circo_correctif_trace;'

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 51
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 176 — ancien 176_circo_1986_trous.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e176
-- ============================================================================
-- histgis — circo_1986_2012.sql § 176 : les communes sans circonscription de
--           1986 à 2012 dont la circonscription ne fait pas de doute
--
--   psql -d histgis -v etape=176 -f sql/circo_1986_2012.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=176 -f sql/circo_1986_2012.sql
--
-- LE CONSTAT (9 décembre 2026). `RESTE_A_FAIRE.md` § 0 bis annonçait 13
-- communes blanches sur la carte de 1986-2012. Mesuré : 68 atomes ont un
-- canton sans circonscription sur une partie de [1986-11-24, 2012-06-10).
-- La plupart ne sont pas des indéterminations mais des oublis de clé : `28`
-- lit le tableau du ministère par commune de 2012, et une commune fusionnée
-- avant 2012 (villages détruits de la Meuse, Bruay et Labuissière, communes
-- de la Haute-Marne nées en 2012…) n'y figure pas, ou n'y figure qu'à partir
-- de la date d'un autre passage (1999).
--
-- LA RÈGLE, en deux temps, et rien d'autre :
--   B. une commune ENTIÈRE dont toutes les fractions ont, sur la période, une
--      seule et même circonscription de 1986, la prend sur son trou
--      (Bruay-la-Buissière 1986-1992, Villeneuve-d'Ascq 1986-1994) ;
--   A. un atome dont le canton, sur le trou, n'est pas dans la liste des
--      cantons partagés du ministère (`circo/circo_1986_indetermine.csv`), et
--      dont TOUTES les autres communes du canton ont une seule et même
--      circonscription de 1986 sur ce trou, la prend. Les voisines elles-mêmes
--      sans circonscription (autres villages détruits de la Meuse) ne comptent
--      pas. Joué après B (Labuissière n'a pour voisine que Bruay).
-- Le canton entier dans une seule circonscription : c'est la définition même
-- du tableau du ministère, qui ne divise que les 24 cantons de la liste.
--
-- CE QUI RESTE, ET RESTE EXPRÈS (à lire sur Gaudillère, § 5 et planches) :
-- Cappelle-la-Grande (1160) et Saint-Pol-sur-Mer (34255), la fraction de
-- Dunkerque au canton 5926 (1986-1994), Roubaix-Centre (29736#5975), les
-- arrondissements 2, 3, 8, 9 de Lyon et 1, 6, 10, 11, 12, 13, 15 de Marseille
-- (1999-2012). Ils sont dans des cantons partagés, ou ont plusieurs candidats.
--
-- RÉVERSIBLE ET REJOUABLE : `p176_trace`. Après `174`, en fin de chaîne : il
-- mesure ce qui est en base.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p176_trace (
    membership_id bigint NOT NULL,
    regle         text   NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p176_trace t WHERE m.membership_id = t.membership_id;
DELETE FROM p176_trace;
\endif

-- Les cantons partagés selon le ministère (codes de 2012 = unités de la base)
DROP TABLE IF EXISTS t176_partages;
CREATE TEMP TABLE t176_partages (canton text PRIMARY KEY);
INSERT INTO t176_partages VALUES
  ('1311'),('1351'),('1751'),('2613'),('5922'),('5924'),('5925'),('5926'),
  ('5933'),('5940'),('5966'),('5967'),('5971'),('5975'),('5977'),('6716'),
  ('6910'),('6911'),('6915'),('6922'),('6936'),('6952'),('6955'),('9309');

DROP TABLE IF EXISTS t176_pose;
CREATE TEMP TABLE t176_pose (atom_id text, unit_id text, debut date, fin date, regle text);

-- Les trous, recalculés avant chaque règle
CREATE OR REPLACE FUNCTION pg_temp.trous() RETURNS TABLE (atom_id text, trou daterange)
LANGUAGE sql AS $$
  WITH per AS (SELECT daterange('1986-11-24','2012-06-10') p),
  can AS (SELECT m.atom_id, range_agg(m.periode * per.p) r FROM histgis.membership m, per
           WHERE m.niveau='canton' AND m.periode && per.p GROUP BY m.atom_id),
  cir AS (SELECT m.atom_id, range_agg(m.periode) r FROM histgis.membership m
           WHERE m.niveau='circo' GROUP BY m.atom_id)
  SELECT can.atom_id, unnest(can.r - coalesce(cir.r, '{}'::datemultirange))
  FROM can LEFT JOIN cir USING (atom_id)
$$;

\echo '=== Avant : atomes sans circonscription 1986-2012'
SELECT count(DISTINCT atom_id) AS atomes FROM pg_temp.trous();

-- B. Commune entière : toutes ses fractions dans une seule circonscription
INSERT INTO t176_pose
SELECT t.atom_id, min(c.unit_id), lower(t.trou), upper(t.trou), 'B'
FROM   pg_temp.trous() t
JOIN   membership c ON c.atom_id LIKE t.atom_id || '#%' AND c.niveau = 'circo'
                   AND c.unit_id LIKE '%@1986' AND c.periode && daterange('1986-11-24','2012-06-10')
WHERE  t.atom_id NOT LIKE '%#%'
GROUP  BY t.atom_id, t.trou
HAVING count(DISTINCT c.unit_id) = 1;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', debut, fin FROM t176_pose WHERE regle = 'B'
  RETURNING membership_id)
INSERT INTO p176_trace (membership_id, regle) SELECT membership_id, 'B' FROM ins;
\endif

-- A. Canton non partagé, toutes les autres communes dans une seule circonscription.
--    Le trou est découpé par les appartenances de canton qui le traversent.
INSERT INTO t176_pose
SELECT q.atom_id, min(q.cand), q.debut, q.fin, 'A'
FROM (
  SELECT t.atom_id, mc.unit_id AS canton,
         lower(t.trou * mc.periode) AS debut, upper(t.trou * mc.periode) AS fin,
         c2.unit_id AS cand
  FROM   pg_temp.trous() t
  JOIN   membership mc ON mc.atom_id = t.atom_id AND mc.niveau = 'canton' AND mc.periode && t.trou
  JOIN   membership m2 ON m2.niveau = 'canton' AND m2.unit_id = mc.unit_id
                      AND m2.atom_id <> t.atom_id AND m2.periode && (t.trou * mc.periode)
  LEFT JOIN membership c2 ON c2.atom_id = m2.atom_id AND c2.niveau = 'circo'
                      AND c2.periode && (t.trou * mc.periode * m2.periode)
  WHERE  mc.unit_id NOT IN (SELECT canton FROM t176_partages)
    AND  t.atom_id NOT IN (SELECT atom_id FROM t176_pose WHERE regle = 'B')
) q
GROUP  BY q.atom_id, q.debut, q.fin
HAVING count(DISTINCT q.cand) = 1          -- les voisines sans circonscription
   AND min(q.cand) LIKE '%@1986';          -- (autres trous) ne comptent pas

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', debut, fin FROM t176_pose WHERE regle = 'A'
  RETURNING membership_id)
INSERT INTO p176_trace (membership_id, regle) SELECT membership_id, 'A' FROM ins;
\endif

\echo '=== Posé'
SELECT regle, count(*) AS appartenances, count(DISTINCT atom_id) AS atomes FROM t176_pose GROUP BY 1 ORDER BY 1;
SELECT p.regle, p.atom_id, a.insee_geofla, n.nom, p.unit_id, p.debut, p.fin
FROM   t176_pose p JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY a.insee_geofla, p.debut;

\echo '=== Ce qui reste (à blanc : avant pose de A ; appliqué : le reste réel)'
SELECT t.atom_id, a.insee_geofla, n.nom, t.trou
FROM   pg_temp.trous() t JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
WHERE  t.atom_id NOT IN (SELECT atom_id FROM t176_pose)
ORDER  BY a.insee_geofla, lower(t.trou);
-- fin du § 176
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 243 — les circonscriptions de 2012 qui partagent un canton : Metz,
--         Strasbourg, Lyon, Saint-Priest, Paris
-- ════════════════════════════════════════════════════════════════════════════
\if :_e243
-- ============================================================================
--   psql -d histgis -1 -v atomes=1    -v etape=243 -f sql/circo_1986_2012.sql   -- AVANT villes.sql § 98
--   psql -d histgis    -v etape=243 -f sql/circo_1986_2012.sql                  -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=243 -f sql/circo_1986_2012.sql   -- après paris.sql § 101 et § 103
--   psql -d histgis -1 -v defaire=1   -v etape=243 -f sql/circo_1986_2012.sql
--
-- Écrit le 22 décembre 2026. LE TROU : du 10 juin 2012 au 1er janvier 2013, une
-- commune ou un arrondissement que l'ordonnance partage n'avait aucune
-- circonscription (§ 27 ne pose que ce qui est entier) : 89 km² blancs à Paris,
-- 62 à Lyon et Saint-Priest, 6,6 à Strasbourg, 12 à Metz (ce dernier caché jusqu'à la
-- découpe de Metz en quatre cantons).
--
-- LA SOURCE. Ordonnance n° 2009-935 du 29 juillet 2009, tableau n° 1, PDF local
-- `sources/outremer/textes_pacifique/ordonnance_2009-935_tableaux.pdf` ; le texte de
-- chaque ligne est cité dans sa note (`cartes/coupes_ville.csv` pour les quartiers
-- de Paris, `coupes_ville_circo.csv` pour les autres).
--
-- LE MODÈLE.
--   * Metz, Strasbourg, Saint-Priest : fractions de circonscription `#c12-`, comme
--     Toulouse et Courbevoie (trous_reports.sql § 217) ; les fractions cantonales
--     perdent leur circonscription sur la fenêtre. Saint-Priest n'a qu'un canton (6945) : ses
--     deux moitiés le portent toutes les deux, et l'atome entier s'arrête au 10 juin 2012
--     (sinon `99` garde la mère, entière, au niveau canton) — comme Saint-Dié, § 242.
--   * Lyon : « sans changement » pour les 1re à 4e ; les fractions `20464#86-n` de 1986
--     sont prolongées, et les arrondissements entiers perdent la leur.
--   * Paris : la trame des QUARTIERS, déjà celle de 1941-2012 (paris.sql § 103), est
--     prolongée jusqu'à la fin de la série, canton et circonscription ; les quinze
--     quartiers partagés ont deux fractions `PQnn#12…` ; les arrondissements (762xx)
--     perdent leurs rattachements sur la fenêtre. Une seule trame à la fois.
--     Ne pas rejouer § 101 ni § 103 sans défaire § 243 d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TEMP TABLE t243_frac (atom_id text, mere text, unit_id text, canton text);
INSERT INTO t243_frac VALUES
  ('11767#c12-1', '11767', '57-01@2009', NULL), ('36842#c12-1', '36842', '67-01@2009', NULL),
  ('11767#c12-2', '11767', '57-02@2009', NULL), ('36842#c12-2', '36842', '67-02@2009', NULL),
  ('11767#c12-3', '11767', '57-03@2009', NULL), ('36842#c12-3', '36842', '67-03@2009', NULL),
  ('34291#c12-13', '34291', '69-13@2009', '6945'), ('34291#c12-14', '34291', '69-14@2009', '6945'),
  ('PQ36#12S', 'PQ36', '75-01@2009', '7523'), ('PQ36#12N', 'PQ36', '75-18@2009', '7523'),
  ('PQ69#12SE', 'PQ69', '75-18@2009', '7532'), ('PQ69#12NO', 'PQ69', '75-03@2009', '7532'),
  ('PQ63#12N', 'PQ63', '75-04@2009', '7530'), ('PQ63#12S', 'PQ63', '75-14@2009', '7530'),
  ('PQ41#12O', 'PQ41', '75-07@2009', '7525'), ('PQ41#12E', 'PQ41', '75-06@2009', '7525'),
  ('PQ42#12O', 'PQ42', '75-07@2009', '7525'), ('PQ42#12E', 'PQ42', '75-06@2009', '7525'),
  ('PQ43#12O', 'PQ43', '75-07@2009', '7525'), ('PQ43#12E', 'PQ43', '75-06@2009', '7525'),
  ('PQ44#12O', 'PQ44', '75-07@2009', '7525'), ('PQ44#12E', 'PQ44', '75-06@2009', '7525'),
  ('PQ77#12O', 'PQ77', '75-06@2009', '7534'), ('PQ77#12E', 'PQ77', '75-15@2009', '7534'),
  ('PQ79#12O', 'PQ79', '75-06@2009', '7534'), ('PQ79#12E', 'PQ79', '75-15@2009', '7534'),
  ('PQ80#12N', 'PQ80', '75-15@2009', '7534'), ('PQ80#12S', 'PQ80', '75-08@2009', '7534'),
  ('PQ54#12S', 'PQ54', '75-10@2009', '7528'), ('PQ54#12N', 'PQ54', '75-11@2009', '7528'),
  ('PQ55#12S', 'PQ55', '75-10@2009', '7528'), ('PQ55#12N', 'PQ55', '75-11@2009', '7528'),
  ('PQ56#12S', 'PQ56', '75-10@2009', '7528'), ('PQ56#12N', 'PQ56', '75-11@2009', '7528'),
  ('PQ57#12S', 'PQ57', '75-13@2009', '7529'), ('PQ57#12N', 'PQ57', '75-12@2009', '7529'),
  ('PQ76#12S', 'PQ76', '75-16@2009', '7533'), ('PQ76#12O', 'PQ76', '75-17@2009', '7533');

-- Les quartiers entiers de Paris et leur circonscription.
CREATE TEMP TABLE t243_quartier (quartier int, circo int);
INSERT INTO t243_quartier VALUES
  (1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1), (8, 1), (9, 5), (10, 5),
  (11, 5), (12, 5), (13, 7), (14, 7), (15, 7), (16, 7), (17, 2), (18, 2), (19, 2), (20, 2),
  (21, 2), (22, 2), (23, 11), (24, 2), (25, 2), (26, 2), (27, 12), (28, 2), (29, 1), (30, 1),
  (31, 1), (32, 1), (33, 1), (34, 1), (35, 1), (37, 5), (38, 5), (39, 5), (40, 5), (45, 8),
  (46, 8), (47, 8), (48, 7), (49, 9), (50, 9), (51, 10), (52, 9), (53, 11), (58, 12), (59, 12),
  (60, 13), (61, 14), (62, 14), (64, 4), (65, 4), (66, 4), (67, 3), (68, 3), (70, 18), (71, 17),
  (72, 17), (73, 17), (74, 16), (75, 16), (78, 15);

CREATE TABLE IF NOT EXISTS p243_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p243_retire (membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
                                        niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
                                        pose timestamptz NOT NULL DEFAULT now());

CREATE TABLE IF NOT EXISTS p243_coupe (membership_id bigint PRIMARY KEY, au_avant date NOT NULL,
                                       pose timestamptz NOT NULL DEFAULT now());

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p243_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p243_trace WHERE quoi = 'membership';
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p243_retire;
DELETE FROM p243_retire;
UPDATE membership m SET valid_to = c.au_avant FROM p243_coupe c WHERE c.membership_id = m.membership_id;
DELETE FROM p243_coupe;
\endif

\if :{?defaire}
-- Les ancres tombent avec les fractions (clé en cascade) : rejouer 98 ensuite.
DELETE FROM atom a USING p243_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p243_trace;
\echo '=== 243 défait.'
\else

\if :{?atomes}
\set creer 1
\elif :{?appliquer}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, f.mere, true, a.insee_geofla
      FROM t243_frac f JOIN atom a ON a.atom_id = f.mere
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p243_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, CASE WHEN f.mere LIKE 'PQ%' THEN g.source ELSE 'fraction_cog' END, true
  FROM t243_frac f JOIN atom_geom g ON g.atom_id = f.mere
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\endif

\if :{?atomes}
\echo '=== 243 : fractions seules, avant 98.'
\else

-- 1. Ce qui sera posé
CREATE TEMP TABLE t243_pose AS
SELECT atom_id, unit_id, 'circo' AS niveau FROM t243_frac
UNION ALL SELECT atom_id, canton, 'canton' FROM t243_frac WHERE canton IS NOT NULL
UNION ALL SELECT 'PQ' || lpad(quartier::text, 2, '0'), '75-' || lpad(circo::text, 2, '0') || '@2009', 'circo' FROM t243_quartier
UNION ALL SELECT 'PQ' || lpad(quartier::text, 2, '0'), (7515 + (quartier - 1) / 4)::text, 'canton' FROM t243_quartier
UNION ALL SELECT '20464#86-' || n, '69-0' || n || '@2009', 'circo' FROM generate_series(1, 4) n;

-- 2. Ce qui sera retiré : l'autre trame, sur la fenêtre
CREATE TEMP TABLE t243_touche AS
SELECT m.*
  FROM membership m JOIN atom a USING (atom_id)
 WHERE m.periode && daterange('2012-06-10', '2013-01-01')
   AND m.membership_id::text NOT IN (SELECT cle FROM p243_trace WHERE quoi = 'membership')
   AND m.atom_id NOT IN (SELECT atom_id FROM t243_pose)
   AND ((m.niveau = 'circo' AND (a.cassini IN ('11767', '36842', '34291') OR a.insee_geofla ~ '^6938[1-9]$'))
     OR a.insee_geofla ~ '^751(0[1-9]|1[0-9]|20)$'
     OR (m.niveau = 'canton' AND m.atom_id = '34291'));

\echo '=== 1. À poser, par département et niveau'
SELECT u.dep, p.niveau, count(*) AS appartenances, count(DISTINCT p.unit_id) AS unites
  FROM t243_pose p LEFT JOIN unit u USING (unit_id) GROUP BY 1, 2 ORDER BY 1, 2;
\echo '=== 2. À retirer sur la fenêtre'
SELECT niveau, valid_from, valid_to, count(*), string_agg(atom_id, ' ' ORDER BY atom_id) FROM t243_touche GROUP BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== 3. Refus (attendu : 0 ligne) : unité ou atome inconnu, rattachement qui déborde, déjà posé'
SELECT 'inconnu' AS motif, p.atom_id, p.unit_id FROM t243_pose p
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau)
    OR (NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id) AND p.atom_id NOT IN (SELECT atom_id FROM t243_frac))
UNION ALL SELECT 'déborde', atom_id, unit_id FROM t243_touche WHERE (valid_from < '2012-06-10' AND atom_id <> '34291') OR valid_to > '2013-01-01'
UNION ALL SELECT 'déjà', p.atom_id, m.unit_id FROM t243_pose p JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
   AND m.periode && daterange('2012-06-10', '2013-01-01')
   AND m.membership_id::text NOT IN (SELECT cle FROM p243_trace WHERE quoi = 'membership');

\if :{?appliquer}
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM t243_touche WHERE (valid_from < '2012-06-10' AND atom_id <> '34291') OR valid_to > '2013-01-01') THEN RAISE EXCEPTION '243 : un rattachement déborde de la fenêtre'; END IF;
  IF EXISTS (SELECT 1 FROM t243_pose p JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
              AND m.periode && daterange('2012-06-10', '2013-01-01')) THEN RAISE EXCEPTION '243 : déjà posé'; END IF;
END $$;
INSERT INTO p243_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM t243_touche WHERE valid_from >= '2012-06-10';
DELETE FROM membership m USING t243_touche t WHERE t.membership_id = m.membership_id AND t.valid_from >= '2012-06-10';
INSERT INTO p243_coupe (membership_id, au_avant) SELECT membership_id, valid_to FROM t243_touche WHERE valid_from < '2012-06-10';
UPDATE membership m SET valid_to = '2012-06-10' FROM t243_touche t WHERE t.membership_id = m.membership_id AND t.valid_from < '2012-06-10';
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, '2012-06-10', '2013-01-01' FROM t243_pose
    RETURNING membership_id)
INSERT INTO p243_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== 243 appliqué'
SELECT 'trace ' || quoi, count(*) FROM p243_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p243_retire;
\endif
\endif
\endif
-- fin du § 243
\endif
