-- ============================================================================
-- histgis — circo_1945_1986.sql : les circonscriptions de 1945 à 1986 : liste départementale, ordonnance de 1958, cartes de Gaudillère
--
-- 21 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=113 -f sql/circo_1945_1986.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 113  les circonscriptions de 1958 à 1986,
--          (ancien 113_circo_1958.sql)
--   § 122  le scrutin de liste départemental de
--          (ancien 122_circo_1945_1958.sql)
--   § 123  les villes partagées entre
--          (ancien 123_circo_villes_partagees.sql)
--   § 141  les communes passées dans un
--          (ancien 141_circo_hors_departement.sql)
--   § 142  la liste départementale de
--          (ancien 142_liste_1945_apres_trous.sql)
--   § 146  Toulon-Est et Toulon-Ouest dans les
--          (ancien 146_toulon_1958_doublons.sql)
--   § 147  les circonscriptions de
--          (ancien 147_circo_1958_jura_haute_saone.sql)
--   § 149  les circonscriptions de 1958 confrontées
--          (ancien 149_ordonnance_58_945.sql)
--   § 151  les treize circonscriptions de
--          (ancien 151_circo_1958_unites_absentes.sql)
--   § 153  les circonscriptions de 1958 du
--          (ancien 153_pas_de_calais_circo_1958.sql)
--   § 154  les circonscriptions de 1958 de
--          (ancien 154_seine_maritime_circo_1958.sql)
--   § 155  les circonscriptions de 1958 de la
--          (ancien 155_moselle_circo_1958.sql)
--   § 156  Loire-
--          (ancien 156_circo_1958_nantes_mulhouse_belfort_marseille.sql)
--   § 158  les derniers atomes à canton sans
--          (ancien 158_circo_1958_restes.sql)
--   § 159  les atomes à canton sans
--          (ancien 159_circo_comble_par_commune.sql)
--   § 160  fractions de ville d'avant
--          (ancien 160_circo_comble_par_canton_1958.sql)
--   § 161  l'Isère et le Rhône de
--          (ancien 161_circo_isere_rhone_1973_corse_1978.sql)
--   § 163  fractions de ville
--          (ancien 163_circo_fractions_par_recoupement.sql)
--   § 172  le canton de Montceau-les-Mines est
--          (ancien 172_montceau_circo_1958.sql)
--   § 209  la liste départementale de
--          (ancien 209_liste_1945_fin_de_chaine.sql)
--   § 212  les départements divisés de 1945-1958
--          (circo/liste_1945_divisions.csv)
--   § 303  la Gironde en deux circonscriptions, 1951-1958
--          (circo/liste_1951_divisions.csv)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'circo_1945_1986.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (113, 122, 123, 141, 142, 146, 147, 149, 151, 153, 154, 155, 156, 158, 159, 160, 161, 163, 172, 209, 212, 303).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '113' AS _e113,
       :'etape' = '122' AS _e122,
       :'etape' = '123' AS _e123,
       :'etape' = '141' AS _e141,
       :'etape' = '142' AS _e142,
       :'etape' = '146' AS _e146,
       :'etape' = '147' AS _e147,
       :'etape' = '149' AS _e149,
       :'etape' = '151' AS _e151,
       :'etape' = '153' AS _e153,
       :'etape' = '154' AS _e154,
       :'etape' = '155' AS _e155,
       :'etape' = '156' AS _e156,
       :'etape' = '158' AS _e158,
       :'etape' = '159' AS _e159,
       :'etape' = '160' AS _e160,
       :'etape' = '161' AS _e161,
       :'etape' = '163' AS _e163,
       :'etape' = '172' AS _e172,
       :'etape' = '209' AS _e209,
       :'etape' = '212' AS _e212,
       :'etape' = '303' AS _e303,
       :'etape' IN ('113', '122', '123', '141', '142', '146', '147', '149', '151', '153', '154', '155', '156', '158', '159', '160', '161', '163', '172', '209', '212', '303') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans circo_1945_1986.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 113 — ancien 113_circo_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e113
-- ============================================================================
-- histgis — circo_1945_1986.sql § 113 : les circonscriptions de 1958 à 1986,
--                                d'après les cartes de Gaudillère
--
--   cd ~/Téléchargements/projet_carte
--   python3 circo/composition_1958.py                        -- refaire les CSV
--   psql -d histgis -v etape=113 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=113 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=113 -f sql/circo_1945_1986.sql    -- tout retirer
--
-- CE QUE CE FICHIER EST
-- =====================
-- La base n'avait, entre 1958 et 1986, que les circonscriptions de la Seine.
-- `circo/regles_1958_1986.py` transcrit les cartes « 1958-1986 » de l'atlas
-- (photos du 13 octobre 2026) ; `circo/composition_1958.py` rapproche chaque
-- canton de l'atlas d'une unité de la base et dit quels départements sont
-- POSABLES (`circo/composition_1958_etat.csv`). Celui-ci pose ceux-là, et
-- seulement ceux-là.
--
-- CE QU'IL AFFIRME, ET CE QU'IL N'AFFIRME PAS
-- ===========================================
-- L'atlas dit : tel canton était dans telle circonscription. Le découpage de
-- 1958 est défini sur les cantons de 1958 et n'a pas suivi les remaniements
-- cantonaux de 1973, 1982 et 1985 : un atome garde donc, de 1958 à 1986, la
-- circonscription du canton qu'il avait À LA DATE DE RÉFÉRENCE (1er décembre
-- 1958).
--   * REPLI : un atome sans canton à cette date, mais dont le PREMIER canton
--     connu dans la fenêtre est un canton de 1958, prend la circonscription
--     de ce canton. C'est une hypothèse (il a pu changer de canton entre-
--     temps) ; ces rattachements sont comptés à part (recette 2) et
--     `-v sans_repli=1` ne les pose pas.
--   * La transcription est une LECTURE DE CARTE sur photo, avec une trentaine
--     de « DOUTE » notés dans `regles_1958_1986.py`. Le tableau annexé à
--     l'ordonnance n° 58-945 du 13 octobre 1958 n'a pas été confronté.
--   * COMMUNE : un atome qu'aucune des deux règles ne trouve (fraction d'une
--     ville coupée après 1958 sous un canton neuf) prend la circonscription
--     des autres atomes de sa commune, si elle est unique. Recette 2,
--     `dont_commune` ; `-v sans_commune=1` ne les pose pas.
--   * Les cantons de ville que la base n'a pas en 1958 (Brest-1 et -3,
--     Toulon-1 à -3, Reims-2…) ne reçoivent rien : colonne `atlas_sans_unite`
--     de l'état.
--
-- NON POSÉS — voir `composition_1958_etat.csv`, colonne `raison`
-- ==========================================================
--   * cantons divisés entre deux circonscriptions (13, 33, 37, 38, 62, 69,
--     76, 90) : il faut descendre à l'atome. La Seine-et-Oise (78), dont
--     les six cantons divisés le sont par COMMUNES, est posée depuis le
--     24 octobre 2026 : `composition_1958.py` la descend à la commune
--     (`circo/composition_1958_communes.csv`, colonne `insee` de `t113_div`),
--     sur les cantons que `127` lui a rendus ;
--   * trame cantonale de 1958 absente de la base (61, 71, 72, 73, 74, 77) ;
--   * lecture qui ne fait pas une partition (06, 44, 59, 68, 2A, 2B) ;
--   * 39 et 70 : non photographiés. 75 : déjà en base.
--
-- BORNES — celles de la Seine déjà en base : [1958-01-01, 1986-11-24).
-- La Corse s'arrête au 1er janvier 1978 (deux départements ensuite).
-- UNITÉS — `<dep>-NN@1958`, régime `uninominal`, non provisoires.
--
-- Réversible : `circo_1958_trace`. Le fichier retire sa trace avant de
-- reposer, et se rejoue sans risque.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set fin '1986-11-24'

CREATE TABLE IF NOT EXISTS circo_1958_trace (
    dep  text NOT NULL, quoi text NOT NULL, cle text NOT NULL,
    repli boolean NOT NULL DEFAULT false,
    commune boolean NOT NULL DEFAULT false,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
ALTER TABLE circo_1958_trace ADD COLUMN IF NOT EXISTS commune boolean NOT NULL DEFAULT false;

DROP TABLE IF EXISTS t113_comp;
CREATE TEMP TABLE t113_comp (
    dep text, departement text, depuis int, jusqu int, reference date,
    circonscription text, canton_atlas text, canton_id text, canton_base text,
    note text);
\copy t113_comp FROM 'circo/composition_1958_1986.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS t113_etat;
CREATE TEMP TABLE t113_etat (
    dep text, departement text, depuis int, jusqu int, circos int,
    cantons_base int, posable text, raison text, atlas_sans_unite text);
\copy t113_etat FROM 'circo/composition_1958_etat.csv' WITH (FORMAT csv, HEADER true)

-- Les cantons divisés résolus à la commune (Seine-et-Oise, 24 octobre 2026) :
-- une ligne par (canton, code INSEE de l'atome), voir `composition_1958.py`.
DROP TABLE IF EXISTS t113_comm;
CREATE TEMP TABLE t113_comm (
    dep text, departement text, depuis int, jusqu int, reference date,
    circonscription text, jeton_atlas text, canton_id text, canton_base text,
    insee text);
\copy t113_comm FROM 'circo/composition_1958_communes.csv' WITH (FORMAT csv, HEADER true)

-- la division : canton de la base → unité de circonscription ; `insee` n'est
-- renseigné que pour un canton divisé, rangé commune par commune
DROP TABLE IF EXISTS t113_div;
CREATE TEMP TABLE t113_div AS
SELECT DISTINCT c.dep, c.departement, c.reference, c.canton_id,
       make_date(c.depuis, 1, 1)                                    AS du,
       CASE WHEN c.jusqu = 1986 THEN :'fin'::date
            ELSE make_date(c.jusqu, 1, 1) END                       AS au,
       c.dep || '-' || lpad(c.circonscription, 2, '0') || '@' || c.depuis AS unit_id,
       c.departement || ' ' || c.circonscription
           || CASE WHEN c.circonscription = '1' THEN 're' ELSE 'e' END
           || ' circonscription'                                    AS nom,
       c.depuis, c.insee
  FROM (SELECT dep, departement, depuis, jusqu, reference, circonscription,
               canton_id, NULL::text AS insee FROM t113_comp
        UNION ALL
        SELECT dep, departement, depuis, jusqu, reference, circonscription,
               canton_id, insee FROM t113_comm) c
  JOIN t113_etat e ON e.dep = c.dep AND e.depuis = c.depuis AND e.posable = 'oui'
 WHERE c.canton_id <> ''
\if :{?dep}
   AND c.dep = :'dep'
\endif
;

\echo ''
\echo '=== 1. Ce qui est posable ==='
SELECT count(DISTINCT dep) AS departements, count(DISTINCT unit_id) AS circos,
       count(*) AS cantons FROM t113_div;

-- garde-fou : l'unité citée existe, est un canton, et porte bien ce nom
DROP TABLE IF EXISTS t113_ko;
CREATE TEMP TABLE t113_ko AS
SELECT c.dep, c.canton_id, c.canton_base, u.nom AS nom_en_base
  FROM t113_comp c
  LEFT JOIN unit u ON u.unit_id = c.canton_id AND u.niveau = 'canton'
 WHERE c.canton_id <> ''
   AND (u.unit_id IS NULL
        OR replace(replace(u.nom, '-' || chr(65533) || chr(65533), '-É'),
                   chr(65533) || chr(65533), 'é') <> c.canton_base);
\echo ''
\echo '=== 1 bis. Garde-fou : unités du CSV introuvables ou renommées (attendu : zéro) ==='
SELECT * FROM t113_ko;

-- l'atome et son canton : à la date de référence, sinon le premier connu
DROP TABLE IF EXISTS t113_pose;
CREATE TEMP TABLE t113_pose AS
WITH fen AS (                       -- la vie cantonale de l'atome dans la fenêtre
    SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to, d.dep, d.du, d.au,
           d.reference, d.unit_id AS circo, m.periode @> d.reference AS a_la_ref
      FROM t113_div d
      JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.canton_id
                       AND m.periode && daterange(d.du, d.au, '[)')
      JOIN atom a ON a.atom_id = m.atom_id
     WHERE d.insee IS NULL OR d.insee = a.insee_geofla
), vie AS (                         -- quand l'atome a un canton DU DÉPARTEMENT
    -- Dans le département de la division seulement : Genay et Montanay
    -- passent de l'Ain au Rhône le 20 avril 1969 (canton 6925) et gardaient
    -- jusqu'en 1986 la 3e circonscription de l'Ain — la carte de l'Ain les
    -- dessinait en blanc, sans canton (20 octobre 2026). La Corse change de
    -- code en 1976 (20 → 2A, 2B) sans changer de département.
    SELECT m.atom_id, u.dep2 AS dep, min(m.valid_from) AS ne, max(m.valid_to) AS mort
      FROM membership m
      JOIN (SELECT unit_id, CASE WHEN dep IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep2
              FROM unit WHERE niveau = 'canton') u USING (unit_id)
     WHERE m.niveau = 'canton'
       AND m.atom_id IN (SELECT atom_id FROM fen)
       AND m.periode && daterange('1958-01-01', :'fin'::date, '[)')
     GROUP BY 1, 2
), premier AS (                     -- premier canton connu dans la fenêtre
    SELECT DISTINCT ON (m.atom_id) m.atom_id, m.unit_id
      FROM membership m
     WHERE m.niveau = 'canton'
       AND m.atom_id IN (SELECT atom_id FROM fen)
       AND m.periode && daterange('1958-01-01', :'fin'::date, '[)')
     ORDER BY m.atom_id, m.valid_from
), choix AS (
    SELECT DISTINCT f.atom_id, f.dep, f.circo, f.du, f.au, false AS repli
      FROM fen f WHERE f.a_la_ref
    UNION
    SELECT DISTINCT f.atom_id, f.dep, f.circo, f.du, f.au, true
      FROM fen f
      JOIN premier p ON p.atom_id = f.atom_id AND p.unit_id = f.unit_id
     WHERE NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = f.atom_id AND m.niveau = 'canton'
                          AND m.periode @> f.reference)
)
SELECT c.atom_id, c.dep, c.circo AS unit_id, c.repli,
       greatest(c.du, v.ne)   AS valid_from,
       least(c.au, v.mort)    AS valid_to
  FROM choix c JOIN vie v ON v.atom_id = c.atom_id AND v.dep = c.dep
 WHERE greatest(c.du, v.ne) < least(c.au, v.mort)
\if :{?sans_repli}
   AND NOT c.repli
\endif
;
ALTER TABLE t113_pose ADD COLUMN commune boolean NOT NULL DEFAULT false;

-- HÉRITAGE PAR LA COMMUNE — ajouté le 21 octobre 2026, signalé par Adrien
-- (Bourg-en-Bresse, Oyonnax). Une ville coupée APRÈS 1958 entre un canton de
-- 1958 et un canton neuf (Oyonnax-Nord et -Sud en 1973, Bourg-Nord-Centre en
-- 1982) a une fraction dont aucun canton n'est dans l'atlas : ni la date de
-- référence ni le repli ne la trouvent, et elle restait sans circonscription
-- jusqu'en 1986. Or le découpage de 1958 ne suit pas les cantons créés ensuite :
-- le territoire reste dans la circonscription où il était. Une telle fraction
-- prend donc celle des autres atomes de sa commune — si elle est UNIQUE. Une
-- ville déjà partagée entre deux circonscriptions en 1958 ne lègue rien : il
-- faudrait savoir de quel côté vient la fraction. `-v sans_commune=1` pour ne
-- pas poser ces rattachements ; ils sont comptés à part (recette 2).
\if :{?sans_commune}
\else
INSERT INTO t113_pose (atom_id, dep, unit_id, repli, valid_from, valid_to, commune)
WITH bornes AS (
    SELECT dep, min(du) AS du, max(au) AS au FROM t113_div GROUP BY dep
), vie AS (                         -- comme plus haut : canton DU DÉPARTEMENT
    SELECT m.atom_id, a.cassini, u.dep2 AS dep,
           min(m.valid_from) AS ne, max(m.valid_to) AS mort
      FROM membership m
      JOIN atom a USING (atom_id)
      JOIN (SELECT unit_id, CASE WHEN dep IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep2
              FROM unit WHERE niveau = 'canton') u USING (unit_id)
     WHERE m.niveau = 'canton'
       AND m.periode && daterange('1958-01-01', :'fin'::date, '[)')
       AND m.atom_id NOT IN (SELECT atom_id FROM t113_pose)
     GROUP BY 1, 2, 3
), legue AS (                       -- la circonscription unique de la commune
    SELECT a.cassini, p.dep, min(p.unit_id) AS unit_id
      FROM t113_pose p JOIN atom a USING (atom_id)
     GROUP BY 1, 2
    HAVING count(DISTINCT p.unit_id) = 1
)
SELECT v.atom_id, v.dep, l.unit_id, false,
       greatest(b.du, v.ne), least(b.au, v.mort), true
  FROM vie v
  JOIN bornes b ON b.dep = v.dep
  JOIN legue l ON l.cassini = v.cassini AND l.dep = v.dep
 WHERE greatest(b.du, v.ne) < least(b.au, v.mort)
   AND NOT EXISTS (SELECT 1 FROM membership x
                    WHERE x.atom_id = v.atom_id AND x.niveau = 'circo'
                      AND x.periode && daterange('1958-01-01', :'fin'::date, '[)')
                      AND NOT EXISTS (SELECT 1 FROM circo_1958_trace t
                                       WHERE t.quoi = 'membership'
                                         AND t.cle = x.membership_id::text));
\endif

\echo ''
\echo '=== 2. Ce que chaque département recevra ==='
SELECT dep, count(DISTINCT unit_id) AS circos, count(*) AS rattachements,
       count(*) FILTER (WHERE repli) AS dont_repli,
       count(*) FILTER (WHERE commune) AS dont_commune,
       count(*) FILTER (WHERE valid_from > '1958-01-01') AS nes_apres,
       count(*) FILTER (WHERE valid_to < :'fin'::date AND dep <> '20') AS morts_avant
  FROM t113_pose GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 3. Garde-fou : un atome dans deux circonscriptions (attendu : zéro) ==='
SELECT a.atom_id, a.unit_id, b.unit_id AS autre
  FROM t113_pose a JOIN t113_pose b
    ON b.atom_id = a.atom_id AND b.unit_id > a.unit_id
   AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);

\echo ''
\echo '=== 4. Garde-fou : ces périodes sont-elles libres ? (attendu : zéro) ==='
SELECT p.dep, count(*) AS rattachements_deja_presents
  FROM t113_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
 WHERE NOT EXISTS (SELECT 1 FROM circo_1958_trace t
                    WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text)
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 4 bis. Atomes à canton connu en 1958-1986, dans un département posé, et sans circonscription ==='
SELECT u.dep, count(DISTINCT m.atom_id) AS atomes_sans_circo,
       left(string_agg(DISTINCT u.nom, ', '), 110) AS dans_les_cantons
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id
 WHERE m.niveau = 'canton'
   AND m.periode && daterange('1958-01-01', :'fin'::date, '[)')
   AND u.dep IN (SELECT dep FROM t113_div)
   AND NOT EXISTS (SELECT 1 FROM t113_pose p WHERE p.atom_id = m.atom_id)
   AND NOT EXISTS (SELECT 1 FROM membership x WHERE x.atom_id = m.atom_id
                      AND x.niveau = 'circo'
                      AND x.periode && daterange('1958-01-01', :'fin'::date, '[)'))
 GROUP BY 1 ORDER BY 1;

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_1958_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_1958_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_1958_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM circo_1958_trace;
\endif

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t113_pose;
    IF n = 0 THEN RAISE EXCEPTION 'Rien à poser.'; END IF;

    SELECT count(*) INTO n FROM t113_ko;
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) du CSV introuvables ou renommées : refaire '
            'circo/composition_1958.py. Voir la recette 1 bis.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t113_pose a JOIN t113_pose b
        ON b.atom_id = a.atom_id AND b.unit_id > a.unit_id
       AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) dans deux circonscriptions. Voir la recette 3.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t113_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) existent déjà. Ce fichier COMBLE, '
            'il ne remplace pas. Voir la recette 4.', n;
    END IF;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT unit_id FROM t113_div) d JOIN unit u USING (unit_id);
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) de ce fichier existent déjà en base, hors '
            'de sa trace.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT DISTINCT d.unit_id, 'circo', d.dep, split_part(d.unit_id, '@', 1),
           'uninominal', d.depuis, d.nom, false
      FROM t113_div d
     WHERE d.unit_id IN (SELECT unit_id FROM t113_pose)
    RETURNING unit_id, dep
)
INSERT INTO circo_1958_trace (dep, quoi, cle)
SELECT dep, 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT d.unit_id, d.nom, d.du, d.au FROM t113_div d
 WHERE d.unit_id IN (SELECT unit_id FROM t113_pose);

-- un rattachement à la fois : la trace doit porter `repli` ligne à ligne
DO $$
DECLARE r record; id bigint;
BEGIN
    FOR r IN SELECT * FROM t113_pose LOOP
        INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
        VALUES (r.atom_id, r.unit_id, 'circo', r.valid_from, r.valid_to)
        RETURNING membership_id INTO id;
        INSERT INTO circo_1958_trace (dep, quoi, cle, repli, commune)
        VALUES (r.dep, 'membership', id::text, r.repli, r.commune);
    END LOOP;
END $$;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*), count(*) FILTER (WHERE repli) AS dont_repli,
       count(*) FILTER (WHERE commune) AS dont_commune,
       count(DISTINCT dep) AS departements
  FROM circo_1958_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 6. La France, date par date ==='
SELECT v.d AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'canton') AS atomes_canton,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'circo')  AS atomes_circo,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'circo')  AS circos
  FROM (VALUES ('1957-06-01'::date), ('1958-12-01'), ('1965-06-01'),
               ('1975-06-01'), ('1980-06-01'), ('1986-06-01'),
               ('1987-06-01')) v(d)
  JOIN membership m ON m.periode @> v.d
 GROUP BY v.d ORDER BY v.d;

\echo ''
\echo '=== 7. Aucun atome dans deux unités à la même date, France entière (attendu : rien) ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT a.atom_id, a.niveau FROM membership a JOIN membership b
          ON b.atom_id = a.atom_id AND b.niveau = a.niveau
         AND b.membership_id > a.membership_id AND b.periode && a.periode
         WHERE a.niveau = 'circo'
           AND a.periode && daterange('1958-01-01', :'fin'::date, '[)')) x
 GROUP BY 1;
\else
\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 113
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 122 — ancien 122_circo_1945_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e122
-- ============================================================================
-- histgis — circo_1945_1986.sql § 122 : le scrutin de liste départemental de
--                                     la Quatrième République
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=122 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=122 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=122 -f sql/circo_1945_1986.sql    -- tout retirer
--   (-v dep=01 pour un seul département)
--
-- CE QUE CE FICHIER EST
-- =====================
-- La base n'avait, entre 1945 et 1958, que les six circonscriptions de la
-- Seine (`55`, `88`) : partout ailleurs la carte des circonscriptions était
-- blanche. Les législatives de 1945, 1946 (juin et novembre), 1951 et 1956 se
-- sont tenues à la représentation proportionnelle, au scrutin de liste dans le
-- cadre du DÉPARTEMENT (correction d'Adrien, 21 octobre 2026). Ce fichier pose,
-- pour chaque département hors de la Seine, une unité `L<dep>01@1945`, régime
-- `liste`, sur [1945-01-01, 1958-01-01) — les bornes de la Seine déjà en
-- base —, et y rattache tout atome qui a un canton du département dans la
-- fenêtre, sur la durée de ce canton.
--
-- CE QU'IL N'AFFIRME PAS
-- ======================
--   * 1941-1945 reste vide : il n'y a pas eu d'élection législative entre
--     juillet 1940 et le 21 octobre 1945. C'est `ABSENCES_CIRCO` de
--     `cartes/export_web.py`, qui l'annonce sur la page.
--   * Les quelques départements très peuplés divisés en plusieurs
--     circonscriptions sous la Quatrième République (la Seine, déjà en base ;
--     probablement Seine-et-Oise, Nord, Pas-de-Calais, Seine-Inférieure,
--     Gironde, Bouches-du-Rhône, Rhône) ne sont PAS confrontés à
--     l'ordonnance du 17 août 1945 ni à la loi du 5 octobre 1946 : ils sont
--     posés d'un seul tenant. `-v sauf="'59','62'"` les écarte, le jour où la
--     division sera transcrite.
--   * Un atome qui a déjà une circonscription dans la fenêtre n'est pas
--     touché (garde-fou 3) : ce fichier COMBLE, il ne remplace pas.
--
-- NOMS — le nom du département en 1945, et le nouveau à son changement :
-- Loire-Inférieure → Loire-Atlantique (9 mars 1957), Seine-Inférieure →
-- Seine-Maritime (18 janvier 1955).
--
-- Réversible : `circo_1945_trace`. Le fichier retire sa trace avant de
-- reposer, et se rejoue sans risque. Il LIT les cantons : il passe après tout
-- ce qui en pose ou en corrige, à côté de `113`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set du '1945-01-01'
\set au '1958-01-01'

CREATE TABLE IF NOT EXISTS circo_1945_trace (
    dep  text NOT NULL, quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

-- La trace est retirée AVANT le calcul : la pose se compare à la base sans
-- elle, sans quoi un second passage se verrait lui-même au garde-fou 3.
\if :{?retirer}
-- Avec `-v dep=XX`, seule la trace de ce département est retirée. Sans ce
-- filtre, le passage du 24 octobre 2026 (`-v dep=05`, Hautes-Alpes) a retiré
-- les 89 départements et n'en a reposé qu'un : la France entière sans
-- circonscription de 1945 à 1958 jusqu'au rejeu complet du même soir.
\if :{?dep}
\set dep_retrait :dep
\else
\set dep_retrait '*'
\endif
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_1945_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text
                  AND (:'dep_retrait' = '*' OR t.dep = :'dep_retrait'));
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_1945_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id
                  AND (:'dep_retrait' = '*' OR t.dep = :'dep_retrait'));
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_1945_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id
                  AND (:'dep_retrait' = '*' OR t.dep = :'dep_retrait'));
DELETE FROM circo_1945_trace
 WHERE :'dep_retrait' = '*' OR dep = :'dep_retrait';
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t122_nom;
CREATE TEMP TABLE t122_nom (dep text, nom text, du date, au date);
INSERT INTO t122_nom (dep, nom) VALUES
('01','Ain'), ('02','Aisne'), ('03','Allier'), ('04','Basses-Alpes'),
('05','Hautes-Alpes'), ('06','Alpes-Maritimes'), ('07','Ardèche'),
('08','Ardennes'), ('09','Ariège'), ('10','Aube'), ('11','Aude'),
('12','Aveyron'), ('13','Bouches-du-Rhône'), ('14','Calvados'),
('15','Cantal'), ('16','Charente'), ('17','Charente-Maritime'),
('18','Cher'), ('19','Corrèze'), ('20','Corse'), ('21','Côte-d''Or'),
('22','Côtes-du-Nord'), ('23','Creuse'), ('24','Dordogne'), ('25','Doubs'),
('26','Drôme'), ('27','Eure'), ('28','Eure-et-Loir'), ('29','Finistère'),
('30','Gard'), ('31','Haute-Garonne'), ('32','Gers'), ('33','Gironde'),
('34','Hérault'), ('35','Ille-et-Vilaine'), ('36','Indre'),
('37','Indre-et-Loire'), ('38','Isère'), ('39','Jura'), ('40','Landes'),
('41','Loir-et-Cher'), ('42','Loire'), ('43','Haute-Loire'),
('44','Loire-Inférieure'), ('45','Loiret'), ('46','Lot'),
('47','Lot-et-Garonne'), ('48','Lozère'), ('49','Maine-et-Loire'),
('50','Manche'), ('51','Marne'), ('52','Haute-Marne'), ('53','Mayenne'),
('54','Meurthe-et-Moselle'), ('55','Meuse'), ('56','Morbihan'),
('57','Moselle'), ('58','Nièvre'), ('59','Nord'), ('60','Oise'),
('61','Orne'), ('62','Pas-de-Calais'), ('63','Puy-de-Dôme'),
('64','Basses-Pyrénées'), ('65','Hautes-Pyrénées'),
('66','Pyrénées-Orientales'), ('67','Bas-Rhin'), ('68','Haut-Rhin'),
('69','Rhône'), ('70','Haute-Saône'), ('71','Saône-et-Loire'),
('72','Sarthe'), ('73','Savoie'), ('74','Haute-Savoie'),
('76','Seine-Inférieure'), ('77','Seine-et-Marne'), ('78','Seine-et-Oise'),
('79','Deux-Sèvres'), ('80','Somme'), ('81','Tarn'),
('82','Tarn-et-Garonne'), ('83','Var'), ('84','Vaucluse'), ('85','Vendée'),
('86','Vienne'), ('87','Haute-Vienne'), ('88','Vosges'), ('89','Yonne'),
('90','Territoire de Belfort');
UPDATE t122_nom SET du = :'du', au = :'au';
-- les deux changements de nom de la période
UPDATE t122_nom SET au = '1957-03-09' WHERE dep = '44';
UPDATE t122_nom SET au = '1955-01-18' WHERE dep = '76';
INSERT INTO t122_nom VALUES
('44', 'Loire-Atlantique', '1957-03-09', :'au'),
('76', 'Seine-Maritime',   '1955-01-18', :'au');

-- l'atome et sa vie cantonale dans le département, sur la fenêtre
DROP TABLE IF EXISTS t122_pose;
CREATE TEMP TABLE t122_pose AS
SELECT m.atom_id, u.dep::text AS dep,
       'L' || u.dep || '01@1945' AS unit_id,
       greatest(min(m.valid_from), :'du'::date) AS valid_from,
       least(max(m.valid_to), :'au'::date)      AS valid_to,
       count(*) AS periodes
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id
 WHERE m.niveau = 'canton'
   AND m.periode && daterange(:'du', :'au', '[)')
   AND u.dep::text IN (SELECT dep FROM t122_nom)
\if :{?dep}
   AND u.dep = :'dep'
\endif
\if :{?sauf}
   AND u.dep::text NOT IN (:sauf)
\endif
 GROUP BY 1, 2, 3;

\echo ''
\echo '=== 1. Ce que chaque département recevra ==='
SELECT count(DISTINCT dep) AS departements, count(*) AS rattachements,
       count(*) FILTER (WHERE valid_from > :'du'::date) AS nes_apres,
       count(*) FILTER (WHERE valid_to < :'au'::date)   AS morts_avant
  FROM t122_pose;

\echo ''
\echo '=== 2. Garde-fou : un atome dans deux départements (attendu : zéro) ==='
-- Une vie cantonale prise d'un bloc (min, max) suppose un département : un
-- atome qui en change dans la fenêtre aurait deux périodes qui se recouvrent.
SELECT a.atom_id, a.dep, a.valid_from, a.valid_to, b.dep AS autre,
       b.valid_from AS du2, b.valid_to AS au2
  FROM t122_pose a JOIN t122_pose b
    ON b.atom_id = a.atom_id AND b.dep > a.dep
   AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);

\echo ''
\echo '=== 2 bis. Atomes à trou cantonal dans la fenêtre (posés sur toute leur vie) ==='
SELECT p.dep, count(*) AS atomes
  FROM t122_pose p
 WHERE (SELECT sum(least(m.valid_to, p.valid_to) - greatest(m.valid_from, p.valid_from))
          FROM membership m JOIN unit u ON u.unit_id = m.unit_id
         WHERE m.atom_id = p.atom_id AND m.niveau = 'canton' AND u.dep::text = p.dep
           AND m.periode && daterange(p.valid_from, p.valid_to))
       < p.valid_to - p.valid_from
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 3. Garde-fou : ces périodes sont-elles libres ? (attendu : zéro) ==='
DROP TABLE IF EXISTS t122_pris;
CREATE TEMP TABLE t122_pris AS
SELECT p.dep, p.atom_id, m.unit_id
  FROM t122_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
SELECT dep, count(*) AS deja_pris, left(string_agg(DISTINCT unit_id, ', '), 80)
  FROM t122_pris GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t122_pose;
    IF n = 0 THEN RAISE EXCEPTION 'Rien à poser.'; END IF;
    SELECT count(*) INTO n
      FROM t122_pose a JOIN t122_pose b
        ON b.atom_id = a.atom_id AND b.dep > a.dep
       AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) dans deux départements. Voir la recette 2.', n;
    END IF;
    SELECT count(*) INTO n FROM t122_pris;
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) existent déjà. Ce fichier COMBLE, '
            'il ne remplace pas. Voir la recette 3.', n;
    END IF;
    SELECT count(*) INTO n
      FROM (SELECT DISTINCT unit_id FROM t122_pose) d JOIN unit u USING (unit_id);
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) de ce fichier existent déjà en base, hors '
            'de sa trace.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT DISTINCT p.unit_id, 'circo', p.dep, split_part(p.unit_id, '@', 1),
           'liste', 1945,
           n.nom || ' — scrutin de liste départemental', false
      FROM t122_pose p JOIN t122_nom n ON n.dep = p.dep AND n.du = :'du'::date
    RETURNING unit_id, dep
)
INSERT INTO circo_1945_trace (dep, quoi, cle)
SELECT dep, 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT p.unit_id, n.nom || ' — scrutin de liste départemental',
       n.du, n.au
  FROM t122_pose p JOIN t122_nom n ON n.dep = p.dep;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t122_pose
    RETURNING membership_id, unit_id
)
INSERT INTO circo_1945_trace (dep, quoi, cle)
SELECT substr(unit_id, 2, 2), 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 4. Pose ==='
SELECT quoi, count(*), count(DISTINCT dep) AS departements
  FROM circo_1945_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 5. Atomes à canton et sans circonscription, date par date ==='
SELECT v.d AS a_la_date,
       count(DISTINCT c.atom_id) AS atomes_canton,
       count(DISTINCT c.atom_id) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership i WHERE i.atom_id = c.atom_id
              AND i.niveau = 'circo' AND i.periode @> v.d)) AS sans_circo
  FROM (VALUES ('1946-06-01'::date), ('1951-06-17'), ('1956-01-02'),
               ('1957-12-31')) v(d)
  JOIN membership c ON c.niveau = 'canton' AND c.periode @> v.d
 GROUP BY v.d ORDER BY v.d;
\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 122
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 123 — ancien 123_circo_villes_partagees.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e123
-- ============================================================================
-- histgis — circo_1945_1986.sql § 123 : les villes partagées entre
--                                            plusieurs circonscriptions
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=123 -f sql/circo_1945_1986.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=123 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=123 -f sql/circo_1945_1986.sql
--
-- CE QUE CE FICHIER EST
-- =====================
-- `circo/partition_ville.csv` (Adrien, 21 octobre 2026, en cours) dit, pour
-- une ville coupée entre plusieurs cantons, dans quelle circonscription était
-- chacun de ses cantons, et quand. Une ligne par (canton, période) ;
-- `depuis`-`jusqu` sont des années incluses, `jusqu` vide = jusqu'au découpage
-- suivant (1986 → 2012).
--
-- Ce fichier lit chaque ligne, la confronte à la base et COMBLE ce qui manque.
-- Il ne remplace rien : une ligne que la base contredit est montrée
-- (recette 2, `desaccord`), pas corrigée.
--
-- LE CAS QU'IL TRAITE VRAIMENT : 1876-1940
-- =======================================
-- Sous la Troisième République, la base portait la circonscription d'une ville
-- partagée sur l'atome-MÈRE entier, dans une unité fusionnée — « Moulins
-- (1-2) », U0381@1876 — tandis que les fractions portaient les cantons. La
-- carte ne pouvait donc pas dire quelle moitié de Moulins votait dans la 1re.
-- Pour chaque ligne de cette période :
--   * la fraction `<mère>#<canton>` reçoit la circonscription `<ville>-<n>` du
--     segment en vigueur, là où la mère est dans une unité fusionnée ;
--   * la mère perd ce morceau de son appartenance fusionnée. Elle n'a alors
--     plus rien à la date, comme après 1958 où les fractions portent tout ;
--     `99` § a0 ne lui rend son sol que si elle est vivante, et elle ne l'est
--     plus : les fractions sont dessinées avec leur circonscription.
--   * TOUT OU RIEN par mère et par appartenance fusionnée : si une fraction
--     vivante de la ville n'est pas dans le CSV pour ce morceau, rien n'est
--     posé ni retiré pour la ville (recette 4) — sans quoi cette fraction
--     deviendrait blanche.
-- Les années du CSV qui tombent sur un scrutin de liste (1885-1889,
-- 1919-1928) ne posent rien : la mère y est dans `L<dep>01@1870`, unité
-- ordinaire, et ce fichier ne touche qu'aux unités fusionnées.
--
-- DEUX UNITÉS CRÉÉES, faute d'exister : Nice-2 de 1910 (U0604@1910) et Nice-1
-- de 1928 (U0603@1928). La base ne connaissait ces circonscriptions qu'à
-- travers « Nice (1-2) » et « Nice (1-2-3) » ; elles ne portent ici que leurs
-- fractions de Nice, leurs communes rurales éventuelles ne sont pas lues.
--
-- AILLEURS
-- ========
-- 1958-1986 : les fractions de 1958 sont posées par `113` (alias Nice-1 →
-- Nice-Est dans `circo/composition_1958.py`, 21 octobre 2026). Ce fichier ne
-- comble que les fractions nées après 1958 sous un canton neuf (Nice 5e et
-- 6e, 1973) : il passe APRÈS `113`. 1986, 1820, 1863 : la base avait déjà
-- tout, le fichier le vérifie.
--
-- 25 OCTOBRE 2026 : 44 villes de plus (Brest à Mulhouse), mises au propre par
-- `circo/partition_ville_propre.py`. Trois ajouts :
--   * `circo_ville` : le nom de la circonscription quand ce n'est pas celui de
--     la ville (Roubaix dans « Lille-7 », Lens dans « Béthune-2 ») ;
--   * `circonscription` = « 2-3 » : canton PARTAGÉ entre deux circonscriptions
--     (Bordeaux 5e en 1928-1940) ; la fraction prend l'unité fusionnée de sa
--     mère, en 1871-1940 seulement ;
--   * quatorze unités créées comme celles de Nice (`U<dep>V<n>`), et deux
--     graphies d'unité fusionnée reconnues (« Tourcoing () »,
--     « Strasbourg (Ville-1-Ville-2) »).
-- Avant 1871, la saisie a d'abord corrigé `circo/regles_1815_*.py` (puis `64`,
-- `106`) : ce fichier ne fait que vérifier ces périodes.
--
-- Réversible : `circo_ville_trace` (pose, reste, retire, unit). Le fichier
-- retire sa trace avant de reposer.
-- NE PAS LE REJOUER SEUL SUR LA BASE FINIE (23 décembre 2026, essai) : il rend
-- les rattachements que `217`, `239`, `257`… ont retirés après lui (Metz, Reims,
-- Nice, Strasbourg, Bordeaux…). Soit la chaîne entière, soit une pose ciblée.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS circo_ville_trace (
    quoi text NOT NULL,        -- pose | reste | retire | unit
    cle  text NOT NULL,        -- membership_id, ou unit_id
    atom_id text, unit_id text, valid_from date, valid_to date,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t123_csv;
CREATE TEMP TABLE t123_csv (
    n serial,                  -- rang dans le CSV, en-tête non compté
    dep text, insee text, ville text, canton_id text, canton text,
    circonscription text, depuis int, jusqu int, etat text, note text,
    circo_ville text);
\copy t123_csv (dep, insee, ville, canton_id, canton, circonscription, depuis, jusqu, etat, note, circo_ville) FROM 'circo/partition_ville.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS t123_unit_neuve;
CREATE TEMP TABLE t123_unit_neuve AS
SELECT * FROM (VALUES
    ('U0604@1910', '06', '0604', 'Nice-2', 1910, date '1910-01-01', date '1919-01-01'),
    ('U0603@1928', '06', '0603', 'Nice-1', 1928, date '1928-01-01', date '1941-01-01'),
    -- 25 octobre 2026 : le numéro que l'unité fusionnée de la ville avait pris
    -- (« Toulouse (1-2) », « Roubaix (6-7) »…). Pas d'identifiant numérique
    -- libre : `U<dep>V<n>`.
    ('U31V1@1876', '31', '3101', 'Toulouse-1', 1876, date '1876-01-01', date '1919-01-01'),
    ('U31V1@1928', '31', '3101', 'Toulouse-1', 1928, date '1928-01-01', date '1941-01-01'),
    ('U44V1@1876', '44', '4401', 'Nantes-1', 1876, date '1876-01-01', date '1885-01-01'),
    ('U44V1@1910', '44', '4401', 'Nantes-1', 1910, date '1910-01-01', date '1941-01-01'),
    ('U33V1@1876', '33', '3301', 'Bordeaux-1', 1876, date '1876-01-01', date '1881-01-01'),
    ('U33V2@1876', '33', '3302', 'Bordeaux-2', 1876, date '1876-01-01', date '1881-01-01'),
    ('U33V4@1928', '33', '3304', 'Bordeaux-4', 1928, date '1928-01-01', date '1941-01-01'),
    ('U59V1@1889', '59', '5901', 'Lille-1', 1889, date '1889-01-01', date '1893-01-01'),
    ('U59V2@1902', '59', '5902', 'Lille-2', 1902, date '1902-01-01', date '1919-01-01'),
    ('U59V2@1928', '59', '5902', 'Lille-2', 1928, date '1928-01-01', date '1941-01-01'),
    ('U59V7@1893', '59', '5907', 'Lille-7', 1893, date '1893-01-01', date '1902-01-01'),
    ('U59V7@1902', '59', '5907', 'Lille-7', 1902, date '1902-01-01', date '1919-01-01'),
    ('U67V1@1928', '67', '6701', 'Strasbourg-Ville-1', 1928, date '1928-01-01', date '1941-01-01'),
    ('U67V2@1928', '67', '6702', 'Strasbourg-Ville-2', 1928, date '1928-01-01', date '1941-01-01'),
    -- 23 décembre 2026 : la 1re de Rouen, que « Rouen (1-2) » cachait (loi du 21 juillet 1927)
    ('U76V1@1928', '76', '7601', 'Rouen-1', 1928, date '1928-01-01', date '1941-01-01'),
    -- 25 décembre 2026 : Toulon-1 de 1914, que « Toulon (1-2) » cachait (l'unité de 1876 finit en 1914)
    ('U83V1@1914', '83', '8303', 'Toulon-1', 1914, date '1914-01-01', date '1919-01-01')
) v(unit_id, dep, code, nom, segment, du, au);

-- 23 décembre 2026 : deux unités « fusionnées » de 1928 ne contiennent que la
-- ville, qui est entière dans la 1re ; seules les parties rurales de ses cantons
-- vont dans la 2e (loi du 21 juillet 1927, JO du 22). Un nom à corriger, rien à
-- couper. Liste fixe : défaire rend l'ancien nom.
-- 25 décembre 2026 : même cas en 1898-1902 (note de l'atlas donnée par Adrien) :
-- la ville forme Amiens-1, les autres communes de NO et NE vont dans Amiens-3,
-- celles de SO et SE dans Amiens-2. Les rattachements étaient déjà justes.
DROP TABLE IF EXISTS t123_nom;
CREATE TEMP TABLE t123_nom AS
SELECT * FROM (VALUES
    ('U8080@1898', 'Amiens (1-2-3)', 'Amiens-1'),
    ('U8080@1928', 'Amiens (1-2)',   'Amiens-1'),
    ('U6804@1928', 'Mulhouse (1-2)', 'Mulhouse-1')
) v(unit_id, ancien, nouveau);

-- ---------------------------------------------------------------------------
-- Retirer la trace (défaire, ou avant de reposer)
-- ---------------------------------------------------------------------------
\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
UPDATE unit u SET nom = n.ancien FROM t123_nom n WHERE u.unit_id = n.unit_id AND u.nom = n.nouveau;
UPDATE unit_version v SET nom = n.ancien FROM t123_nom n WHERE v.unit_id = n.unit_id AND v.nom = n.nouveau;
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_ville_trace t
                WHERE t.quoi IN ('pose', 'reste') AND t.cle = m.membership_id::text);
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'circo', valid_from, valid_to
  FROM circo_ville_trace WHERE quoi = 'retire';
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_ville_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_ville_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM circo_ville_trace;
\endif

-- ---------------------------------------------------------------------------
-- Résolution : la fraction, la fenêtre, l'unité attendue
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t123_ligne;
CREATE TEMP TABLE t123_ligne AS
SELECT c.*, f.atom_id AS fraction, f.cassini AS mere,
       daterange(make_date(c.depuis, 1, 1),
                 CASE WHEN c.jusqu IS NOT NULL THEN make_date(c.jusqu + 1, 1, 1) END) AS fenetre
  FROM t123_csv c
  LEFT JOIN atom f ON f.insee_geofla = c.insee AND f.fraction
                  AND f.atom_id = f.cassini || '#' || c.canton_id;

DROP TABLE IF EXISTS t123_version;
CREATE TEMP TABLE t123_version AS
SELECT u.unit_id, u.dep::text AS dep, u.code, u.segment_depuis, v.nom, v.periode
  FROM unit u JOIN unit_version v USING (unit_id)
 WHERE u.niveau = 'circo'
UNION ALL
-- Les unités de 1986 et de 2009 n'ont presque pas de version : leur durée est
-- celle de leurs appartenances.
SELECT u.unit_id, u.dep::text, u.code, u.segment_depuis, u.nom,
       daterange(min(m.valid_from), max(m.valid_to))
  FROM unit u JOIN membership m USING (unit_id)
 WHERE u.niveau = 'circo'
   AND NOT EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = u.unit_id)
 GROUP BY u.unit_id, u.dep, u.code, u.segment_depuis, u.nom
UNION ALL
SELECT n.unit_id, n.dep, n.code, n.segment, n.nom, daterange(n.du, n.au)
  FROM t123_unit_neuve n
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = n.unit_id);

-- Une unité fusionnée : « Moulins (1-2) », « Nice (1-2-3) », et deux graphies
-- de l'export de 1876-1940 : « Strasbourg (Ville-1-Ville-2) », « Tourcoing () ».
DROP TABLE IF EXISTS t123_fusion;
CREATE TEMP TABLE t123_fusion AS
SELECT unit_id FROM unit WHERE niveau = 'circo'
   AND (nom ~ ' \((Ville-)?\d+(-(Ville-)?\d+)+\)$' OR nom ~ ' \(\)$'
   OR nom = 'Chalon (sur-Saône-1-sur-Saône-2)');

-- Le morceau attendu : fenêtre ∩ version de l'unité ∩ vie cantonale de la fraction.
--   1871-1940 : l'unité porte le nom `<ville>-<n>` ;
--   sinon     : le code `<dep>-<nn>`, du segment de la ligne à partir de 1958.
DROP TABLE IF EXISTS t123_attendu;
CREATE TEMP TABLE t123_attendu AS
WITH vie AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'canton' GROUP BY atom_id
)
SELECT l.n, l.fraction, l.mere, v.unit_id, l.depuis,
       datemultirange(l.fenetre * v.periode) * coalesce(vie.mr, '{}') AS mr,
       datemultirange(l.fenetre * v.periode) - coalesce(vie.mr, '{}') AS hors_canton
  FROM t123_ligne l
  JOIN t123_version v
    ON v.dep = l.dep AND v.periode && l.fenetre
   AND CASE WHEN l.depuis BETWEEN 1871 AND 1940
            THEN v.nom = coalesce(nullif(l.circo_ville, ''), l.ville) || '-' || l.circonscription
            ELSE v.code = l.dep || '-' || lpad(l.circonscription, 2, '0')
                 AND (l.depuis < 1958 OR v.segment_depuis = l.depuis) END
  LEFT JOIN vie ON vie.atom_id = l.fraction
 WHERE l.fraction IS NOT NULL AND l.circonscription !~ '-'
UNION ALL
-- Un canton PARTAGÉ (« 2-3 » : Bordeaux 5e en 1928, coupé par la rue
-- Sainte-Catherine) va dans l'unité fusionnée de sa mère, là où elle y est :
-- la seule chose vraie à l'échelle de la fraction. Hors 1871-1940, rien.
SELECT l.n, l.fraction, l.mere, m.unit_id, l.depuis,
       datemultirange(l.fenetre * m.periode) * coalesce(vie.mr, '{}'),
       datemultirange(l.fenetre * m.periode) - coalesce(vie.mr, '{}')
  FROM t123_ligne l
  JOIN membership m ON m.atom_id = l.mere AND m.niveau = 'circo'
   AND m.periode && l.fenetre
   AND m.unit_id IN (SELECT unit_id FROM t123_fusion)
  LEFT JOIN vie ON vie.atom_id = l.fraction
 WHERE l.fraction IS NOT NULL AND l.circonscription ~ '-'
   AND l.depuis BETWEEN 1871 AND 1940;

-- Ce que la base dit déjà, pour la fraction et pour sa mère.
DROP TABLE IF EXISTS t123_bilan;
CREATE TEMP TABLE t123_bilan AS
WITH fc AS (
    SELECT atom_id, unit_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'circo' GROUP BY atom_id, unit_id
), ftout AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'circo' GROUP BY atom_id
), mere_ordinaire AS (            -- la mère dans une unité non fusionnée
    SELECT m.atom_id, range_agg(m.periode) AS mr
      FROM membership m
     WHERE m.niveau = 'circo'
       AND m.unit_id NOT IN (SELECT unit_id FROM t123_fusion)
     GROUP BY m.atom_id
)
SELECT a.n, a.fraction, a.mere, a.unit_id, a.depuis, a.hors_canton,
       a.mr * coalesce(meme.mr, '{}')                              AS deja,
       a.mr * (coalesce(tout.mr, '{}') - coalesce(meme.mr, '{}'))   AS desaccord,
       (a.mr - coalesce(tout.mr, '{}')) * coalesce(mo.mr, '{}')     AS mere_entiere,
       (a.mr - coalesce(tout.mr, '{}')) - coalesce(mo.mr, '{}')     AS a_poser
  FROM t123_attendu a
  LEFT JOIN fc meme ON meme.atom_id = a.fraction AND meme.unit_id = a.unit_id
  LEFT JOIN ftout tout ON tout.atom_id = a.fraction
  LEFT JOIN mere_ordinaire mo ON mo.atom_id = a.mere;

-- Tout ou rien, par appartenance fusionnée de la mère.
DROP TABLE IF EXISTS t123_coupe;
CREATE TEMP TABLE t123_coupe AS
WITH poses AS (
    SELECT mere, range_agg(r) AS mr
      FROM t123_bilan b, unnest(b.a_poser) r GROUP BY mere
)
SELECT m.membership_id, m.atom_id AS mere, m.unit_id, m.valid_from, m.valid_to,
       datemultirange(m.periode) * p.mr AS coupe
  FROM membership m
  JOIN poses p ON p.mere = m.atom_id
 WHERE m.niveau = 'circo' AND m.unit_id IN (SELECT unit_id FROM t123_fusion)
   AND NOT isempty(datemultirange(m.periode) * p.mr);

-- Une fraction vivante dans le morceau coupé, et qui n'y aurait rien.
DROP TABLE IF EXISTS t123_trou;
CREATE TEMP TABLE t123_trou AS
WITH vie AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'canton' GROUP BY atom_id
), couvert AS (
    SELECT f.atom_id, range_agg(r) AS mr
      FROM (SELECT b.fraction AS atom_id, r FROM t123_bilan b, unnest(b.a_poser) r
            UNION ALL
            SELECT m.atom_id, m.periode FROM membership m WHERE m.niveau = 'circo') f(atom_id, r)
     GROUP BY f.atom_id
)
SELECT c.membership_id, c.mere, c.unit_id, f.atom_id AS fraction,
       (vie.mr * c.coupe) - coalesce(cv.mr, '{}') AS sans_rien
  FROM t123_coupe c
  JOIN atom f ON f.cassini = c.mere AND f.fraction
  JOIN vie ON vie.atom_id = f.atom_id
  LEFT JOIN couvert cv ON cv.atom_id = f.atom_id
 WHERE NOT isempty((vie.mr * c.coupe) - coalesce(cv.mr, '{}'));

-- Les poses retenues : hors des villes incomplètes. Une pose sans mère
-- fusionnée (fraction née après 1958) passe telle quelle.
DROP TABLE IF EXISTS t123_pose;
CREATE TEMP TABLE t123_pose AS
SELECT b.n, b.fraction AS atom_id, b.unit_id, lower(r) AS valid_from, upper(r) AS valid_to
  FROM t123_bilan b, unnest(b.a_poser) r
 WHERE NOT EXISTS (SELECT 1 FROM t123_trou t
                    WHERE t.mere = b.mere
                      AND EXISTS (SELECT 1 FROM t123_coupe c
                                   WHERE c.membership_id = t.membership_id
                                     AND c.coupe && datemultirange(r)));
DELETE FROM t123_coupe c WHERE c.membership_id IN (SELECT membership_id FROM t123_trou);

-- ---------------------------------------------------------------------------
-- Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 1. Lignes du CSV sans fraction en base (attendu : rien) ==='
SELECT n, dep, ville, canton_id, canton, depuis, jusqu FROM t123_ligne WHERE fraction IS NULL;

\echo ''
\echo '=== 1 bis. Lignes sans unité attendue (attendu : rien) ==='
SELECT l.n, l.ville, l.canton, l.circonscription, l.depuis, l.jusqu
  FROM t123_ligne l
 WHERE l.fraction IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM t123_attendu a WHERE a.n = l.n);

\echo ''
\echo '=== 2. État ligne par ligne ==='
SELECT l.n, l.ville, l.canton_id, l.canton, l.circonscription AS circo,
       l.depuis, l.jusqu,
       CASE WHEN bool_or(NOT isempty(b.desaccord)) THEN 'desaccord'
            WHEN bool_or(NOT isempty(b.a_poser))
                 AND bool_or(p.atom_id IS NOT NULL) THEN '123'
            WHEN bool_or(NOT isempty(b.a_poser)) THEN 'ville incomplète'
            WHEN bool_or(NOT isempty(b.deja)) THEN 'deja'
            WHEN bool_or(NOT isempty(b.mere_entiere)) THEN 'commune entière'
            ELSE 'rien' END AS etat,
       string_agg(DISTINCT b.unit_id, ' ') AS unites,
       range_agg(r_dej) FILTER (WHERE r_dej IS NOT NULL)::text AS deja,
       (SELECT string_agg(DISTINCT m.unit_id || ' ' || m.valid_from || '/' || m.valid_to, ' ; ')
          FROM membership m, t123_bilan b2, unnest(b2.desaccord) d
         WHERE b2.n = l.n AND m.atom_id = l.fraction AND m.niveau = 'circo'
           AND m.periode && d) AS base_dit,
       range_agg(r_hors) FILTER (WHERE r_hors IS NOT NULL)::text AS hors_canton
  FROM t123_ligne l
  LEFT JOIN t123_bilan b ON b.n = l.n
  LEFT JOIN LATERAL unnest(b.deja) r_dej ON true
  LEFT JOIN LATERAL unnest(b.hors_canton) r_hors ON true
  LEFT JOIN LATERAL (SELECT atom_id FROM t123_pose p WHERE p.n = l.n LIMIT 1) p ON true
 GROUP BY l.n, l.ville, l.canton_id, l.canton, l.circonscription, l.depuis, l.jusqu, l.fraction
 ORDER BY l.n;

\echo ''
\echo '=== 3. Ce qui sera posé, et ce que la mère perd ==='
SELECT atom_id, unit_id, valid_from, valid_to FROM t123_pose ORDER BY atom_id, valid_from;
SELECT mere, unit_id, valid_from, valid_to, coupe::text AS retire FROM t123_coupe ORDER BY mere, valid_from;

\echo ''
\echo '=== 4. Villes incomplètes : fraction vivante sans ligne (rien posé pour ce morceau) ==='
SELECT mere, unit_id, fraction, sans_rien::text FROM t123_trou ORDER BY mere, fraction;

-- ---------------------------------------------------------------------------
-- Pose
-- ---------------------------------------------------------------------------
\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t123_pose;
    IF n = 0 THEN RAISE EXCEPTION 'Rien à poser.'; END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT n.unit_id, 'circo', n.dep, n.code, 'uninominal', n.segment, n.nom, false
      FROM t123_unit_neuve n
     WHERE n.unit_id IN (SELECT unit_id FROM t123_pose)
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = n.unit_id)
    RETURNING unit_id
)
INSERT INTO circo_ville_trace (quoi, cle, unit_id) SELECT 'unit', unit_id, unit_id FROM ins;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT n.unit_id, n.nom, n.du, n.au FROM t123_unit_neuve n
 WHERE n.unit_id IN (SELECT cle FROM circo_ville_trace WHERE quoi = 'unit');

-- La mère d'abord : ses morceaux fusionnés libèrent la place.
DO $$
DECLARE c record; r daterange; id bigint;
BEGIN
    FOR c IN SELECT * FROM t123_coupe LOOP
        DELETE FROM membership WHERE membership_id = c.membership_id;
        INSERT INTO circo_ville_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
        VALUES ('retire', c.membership_id::text, c.mere, c.unit_id, c.valid_from, c.valid_to);
        FOR r IN SELECT unnest(datemultirange(daterange(c.valid_from, c.valid_to)) - c.coupe) LOOP
            INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
            VALUES (c.mere, c.unit_id, 'circo', lower(r), upper(r))
            RETURNING membership_id INTO id;
            INSERT INTO circo_ville_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
            VALUES ('reste', id::text, c.mere, c.unit_id, lower(r), upper(r));
        END LOOP;
    END LOOP;
END $$;

DO $$
DECLARE p record; id bigint;
BEGIN
    FOR p IN SELECT * FROM t123_pose LOOP
        INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
        VALUES (p.atom_id, p.unit_id, 'circo', p.valid_from, p.valid_to)
        RETURNING membership_id INTO id;
        INSERT INTO circo_ville_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
        VALUES ('pose', id::text, p.atom_id, p.unit_id, p.valid_from, p.valid_to);
    END LOOP;
END $$;

UPDATE unit u SET nom = n.nouveau FROM t123_nom n WHERE u.unit_id = n.unit_id AND u.nom = n.ancien;
UPDATE unit_version v SET nom = n.nouveau FROM t123_nom n WHERE v.unit_id = n.unit_id AND v.nom = n.ancien;
DO $$
BEGIN
    IF (SELECT count(*) FROM t123_nom n JOIN unit u ON u.unit_id = n.unit_id AND u.nom = n.nouveau
          JOIN unit_version v ON v.unit_id = n.unit_id AND v.nom = n.nouveau) <> 3 THEN
        RAISE EXCEPTION '123 : Amiens-1 (1898 et 1928) et Mulhouse-1 attendues.';
    END IF;
END $$;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM circo_ville_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 6. Unités fusionnées restées sans appartenance ==='
SELECT f.unit_id, u.nom FROM t123_fusion f JOIN unit u USING (unit_id)
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = f.unit_id)
 ORDER BY 1;
\else
\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 123
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 141 — ancien 141_circo_hors_departement.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e141
-- ============================================================================
-- histgis — circo_1945_1986.sql § 141 : les communes passées dans un
--           autre département ne gardent plus la circonscription de l'ancien
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=141 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=141 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=141 -f sql/circo_1945_1986.sql
--
-- Relevé le 1er novembre 2026, à la demande d'Adrien : « RILLIEUX-LA-PAPE n'a
-- pas de canton en 1973 ». Sur la planche de l'Ain, Rillieux était dessinée
-- par sa circonscription (01-03@1958) sans canton de l'Ain : la base la met au
-- canton de Rillieux (6939, Rhône) dès la cession de 1967 (`121`), mais dans
-- la 3e circonscription de l'Ain jusqu'en 1986. Sur la planche du Rhône, elle
-- avait un canton et aucune circonscription.
--
-- LA CAUSE : `137` § 8, règles `circo_canton_1958` et `circo_atlas_partiel`.
-- Pour un atome à canton sans circonscription, elles prenaient le canton du
-- 1er décembre 1958 sans regarder son département. Une commune passée dans
-- un autre département après 1958 recevait donc la circonscription de
-- l'ancien — ce que `113` refusait depuis le 20 octobre 2026 (Genay,
-- Montanay, Ytres : « la vie cantonale bornée aux cantons du département »).
-- `137` est corrigé ; ce fichier corrige la base sans le rejouer (le
-- rejouer seul défairait ce que `138`-`140` ont posé par-dessus).
--
-- 1. RETIRÉ. Toute circonscription posée par `137` (`p137_trace`) sur une
--    période où le canton de l'atome est d'un autre département ; seule la
--    partie croisée est retirée. 39 lignes, 12 atomes au 1er novembre 2026 :
--      Ain → Rhône (loi n° 67-1205) : Rillieux-la-Pape, Crépieux-la-Pape,
--        Sathonay-Camp, Sathonay-Village (1967-12-31), Genay et Montanay
--        (1969-04-20, décret du 12 avril 1969, canton de Neuville) ;
--      Isère → Rhône (même loi) : cinq atomes des cantons de Meyzieu (6937)
--        et de Saint-Symphorien-d'Ozon (6938), qui avaient la 5e de l'Isère ;
--      Somme → Pas-de-Calais : Ytres (canton de Bertincourt, 1970-12-02).
--    Non touché : deux lignes de 8 jours en 1969 (78143, 78620 : canton 9103
--    de l'Essonne, circonscription 78-06@1967), qui ne viennent pas de `137`.
--
-- 2. POSÉ. Dans les trous ainsi ouverts — et dans ceux qu'avaient déjà les
--    autres atomes de ces cantons —, la règle `circo_atlas_partiel` de `137`
--    corrigée : la circonscription où l'atlas range le canton du trou
--    (`circo/composition_1958_1986.csv`), dans les départements que `113`
--    n'a pas posés, le canton étant entier dans une seule circonscription.
--    Le canton du 1er décembre 1958 compte s'il est du même département.
--    Attendu : la 7e du Rhône pour Rillieux et les Sathonay de 1973 à 1986
--    (69-07@1973), pour Genay et Montanay de 1969 à 1986 (69-07@1958 puis
--    @1973) ; la 13e (Meyzieu) et la 11e (Saint-Symphorien-d'Ozon) de 1973 à
--    1986 pour les communes cédées par l'Isère — unités 69-11@1973 et
--    69-13@1973 créées ici ; la 2e du Pas-de-Calais pour Ytres.
--    Restent sans circonscription, faute de source : Rillieux, Crépieux, les
--    Sathonay, Meyzieu et Saint-Symphorien de 1968 à 1973 — leurs cantons
--    naissent après l'atlas de 1958, qui ne les range nulle part.
--
-- Réversible : `p141_trace` (identifiants d'origine rendus). Rejouable.
-- Après `137` et `138`. Rejouer `137` demande de défaire celui-ci d'abord.
-- Depuis la RACINE du dépôt (`\copy` relatif).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p141_trace (
    quoi text NOT NULL,              -- 'membership', 'retire', 'unit', 'version'
    cle  text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p141_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p141_trace WHERE quoi = 'retire';
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM p141_trace t WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM p141_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM p141_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t141_udep;
CREATE TEMP TABLE t141_udep AS
SELECT unit_id, CASE WHEN dep::text IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep
  FROM unit;
CREATE INDEX ON t141_udep (unit_id);

-- 1. Les circonscriptions de `137` croisées avec un canton d'un autre département
DROP TABLE IF EXISTS t141_retire;
CREATE TEMP TABLE t141_retire AS
SELECT x.membership_id, x.atom_id, x.unit_id, x.niveau, x.valid_from, x.valid_to,
       range_agg(x.periode * c.periode) AS croise
  FROM membership x
  JOIN p137_trace t ON t.quoi = 'membership' AND t.cle = x.membership_id::text
  JOIN membership c ON c.atom_id = x.atom_id AND c.niveau = 'canton' AND c.periode && x.periode
  JOIN t141_udep dx ON dx.unit_id = x.unit_id
  JOIN t141_udep dc ON dc.unit_id = c.unit_id
 WHERE x.niveau = 'circo' AND dx.dep <> dc.dep
 GROUP BY 1, 2, 3, 4, 5, 6;

-- ce qui reste de chacune, hors de la partie croisée
DROP TABLE IF EXISTS t141_reste;
CREATE TEMP TABLE t141_reste AS
SELECT atom_id, unit_id, p
  FROM (SELECT atom_id, unit_id,
               unnest(datemultirange(daterange(valid_from, valid_to, '[)')) - croise) AS p
          FROM t141_retire) s
 WHERE NOT isempty(p);

-- 2. Les trous à combler : les atomes de ces cantons, de 1958 à 1986
DROP TABLE IF EXISTS t141_comp;
CREATE TEMP TABLE t141_comp (
    dep text, departement text, depuis int, jusqu int, reference date,
    circonscription text, canton_atlas text, canton_id text, canton_base text, note text);
\copy t141_comp FROM 'circo/composition_1958_1986.csv' WITH (FORMAT csv, HEADER true)
DROP TABLE IF EXISTS t141_etat;
CREATE TEMP TABLE t141_etat (
    dep text, departement text, depuis int, jusqu int, circos int,
    cantons_base int, posable text, raison text, atlas_sans_unite text);
\copy t141_etat FROM 'circo/composition_1958_etat.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS t141_div;
CREATE TEMP TABLE t141_div AS
SELECT DISTINCT CASE WHEN c.dep IN ('2A', '2B') THEN '20' ELSE c.dep END AS dep, c.depuis, c.canton_id,
       daterange(make_date(c.depuis, 1, 1),
                 CASE WHEN c.jusqu = 1986 THEN DATE '1986-11-24' ELSE make_date(c.jusqu, 1, 1) END) AS fen,
       c.dep || '-' || lpad(c.circonscription, 2, '0') || '@' || c.depuis AS circo,
       c.departement || ' ' || c.circonscription
           || CASE WHEN c.circonscription = '1' THEN 're' ELSE 'e' END || ' circonscription' AS nom
  FROM t141_comp c
  JOIN t141_etat e ON e.dep = c.dep AND e.depuis = c.depuis AND e.posable = 'non'
 WHERE c.canton_id <> ''
   AND NOT EXISTS (SELECT 1 FROM t141_comp x
                    WHERE x.dep = c.dep AND x.depuis = c.depuis AND x.canton_id = c.canton_id
                      AND x.circonscription <> c.circonscription);

-- les cantons touchés : ceux où l'on retire, au moment où l'on retire
DROP TABLE IF EXISTS t141_cantons;
CREATE TEMP TABLE t141_cantons AS
SELECT DISTINCT c.unit_id AS canton
  FROM t141_retire r
  JOIN membership c ON c.atom_id = r.atom_id AND c.niveau = 'canton'
                   AND c.periode && r.croise::datemultirange
  JOIN t141_udep dc ON dc.unit_id = c.unit_id
  JOIN t141_udep dx ON dx.unit_id = r.unit_id AND dx.dep <> dc.dep;

DROP TABLE IF EXISTS t141_trou;
CREATE TEMP TABLE t141_trou AS
WITH can AS (
    SELECT m.atom_id, m.unit_id AS canton, m.periode * daterange('1958-01-01', '1986-11-24') AS p
      FROM membership m
     WHERE m.niveau = 'canton' AND m.unit_id IN (SELECT canton FROM t141_cantons)
       AND m.periode && daterange('1958-01-01', '1986-11-24')
), circ AS (                        -- les circonscriptions qui resteront
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership
     WHERE niveau = 'circo' AND atom_id IN (SELECT atom_id FROM can)
       AND membership_id NOT IN (SELECT membership_id FROM t141_retire)
     GROUP BY 1
    UNION ALL
    SELECT atom_id, range_agg(p) FROM t141_reste GROUP BY 1
), circ1 AS (SELECT atom_id, range_agg(r) AS mr FROM circ, unnest(mr) r GROUP BY 1)
SELECT c.atom_id, c.canton, unnest(datemultirange(c.p) - coalesce(ci.mr, '{}'::datemultirange)) AS p
  FROM can c LEFT JOIN circ1 ci USING (atom_id);
DELETE FROM t141_trou WHERE isempty(p);

DROP TABLE IF EXISTS t141_pose;
CREATE TEMP TABLE t141_pose AS
SELECT DISTINCT ON (g.atom_id, g.p, d.fen) g.atom_id, g.canton, g.p * d.fen AS p, d.circo, d.dep, d.depuis, d.nom, d.fen
  FROM t141_trou g
  JOIN t141_udep ug ON ug.unit_id = g.canton
  LEFT JOIN membership r0 ON r0.atom_id = g.atom_id AND r0.niveau = 'canton'
                         AND r0.periode @> DATE '1958-12-01'
                         AND EXISTS (SELECT 1 FROM t141_udep ur WHERE ur.unit_id = r0.unit_id AND ur.dep = ug.dep)
  JOIN t141_div d ON d.canton_id = coalesce(r0.unit_id, g.canton) AND d.fen && g.p AND d.dep = ug.dep
 ORDER BY g.atom_id, g.p, d.fen;
DELETE FROM t141_pose WHERE isempty(p);

\echo ''
\echo '=== 1. Retirés (attendu : 39 lignes, 12 atomes) ==='
SELECT a.insee_geofla, r.atom_id, r.unit_id, r.valid_from, r.valid_to, r.croise
  FROM t141_retire r JOIN atom a USING (atom_id) ORDER BY 1, 4;
SELECT count(*) AS lignes, count(DISTINCT atom_id) AS atomes FROM t141_retire;

\echo ''
\echo '=== 1 bis. Gardé de chacune, hors partie croisée ==='
SELECT * FROM t141_reste ORDER BY 1, 3;

\echo ''
\echo '=== 2. Posés, par canton et circonscription ==='
SELECT canton, circo, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(lower(p)) AS du, max(upper(p)) AS au,
       NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = circo) AS unite_neuve
  FROM t141_pose GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 2 bis. Trous laissés (pas de canton atlasé dans le département) ==='
SELECT g.canton, count(*) AS periodes, count(DISTINCT g.atom_id) AS atomes, min(lower(g.p)), max(upper(g.p))
  FROM t141_trou g
 WHERE NOT EXISTS (SELECT 1 FROM t141_pose x WHERE x.atom_id = g.atom_id AND x.p && g.p)
 GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    -- après un rebuild, `137` corrigé ne pose plus rien de croisé : sans objet
    IF (SELECT count(*) FROM t141_retire) = 0 THEN
        RAISE NOTICE 'Rien à retirer : `137` est passé corrigé, ce fichier est sans objet.';
    END IF;
END $$;

INSERT INTO p141_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to
  FROM t141_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t141_retire);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', lower(p), upper(p) FROM t141_reste
  RETURNING membership_id)
INSERT INTO p141_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- les unités que l'atlas nomme et que la base n'a pas (comme `137`)
DROP TABLE IF EXISTS t141_unit_neuve;
CREATE TEMP TABLE t141_unit_neuve AS
SELECT DISTINCT circo AS unit_id, dep, depuis, nom, fen
  FROM t141_pose WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = circo);
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', depuis, nom, false
  FROM t141_unit_neuve;
INSERT INTO p141_trace (quoi, cle) SELECT 'unit', unit_id FROM t141_unit_neuve;
WITH ins AS (
  INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
  SELECT unit_id, nom, lower(fen), upper(fen) FROM t141_unit_neuve
  RETURNING unit_version_id)
INSERT INTO p141_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, circo, 'circo', lower(p), upper(p) FROM t141_pose
  RETURNING membership_id)
INSERT INTO p141_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p141_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. Plus aucune circonscription d''un autre département que le canton (hors 78143, 78620) ==='
SELECT a.insee_geofla, c.unit_id AS canton, x.unit_id AS circo,
       lower(c.periode * x.periode) AS du, upper(c.periode * x.periode) AS au
  FROM membership x
  JOIN membership c ON c.atom_id = x.atom_id AND c.niveau = 'canton' AND c.periode && x.periode
  JOIN t141_udep dx ON dx.unit_id = x.unit_id
  JOIN t141_udep dc ON dc.unit_id = c.unit_id
  JOIN atom a ON a.atom_id = x.atom_id
 WHERE x.niveau = 'circo' AND dx.dep <> dc.dep
 ORDER BY 1, 4;

\echo ''
\echo '=== 4. Rillieux-la-Pape (29181), 1958-1990 ==='
SELECT niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id = '29181' AND valid_to > '1958-01-01' AND valid_from < '1990-01-01'
 ORDER BY niveau, valid_from;
\endif
-- fin du § 141
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 142 — ancien 142_liste_1945_apres_trous.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e142
-- ============================================================================
-- histgis — circo_1945_1986.sql § 142 : la liste départementale de
--           1945-1958 sur les cantons que `137` a prolongés après `122`
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=142 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=142 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=142 -f sql/circo_1945_1986.sql
--
-- Relevé le 1er novembre 2026, en corrigeant Aurent (`138`, cas `jumeau`) :
-- en 1957, 198 atomes dessinés par ANR avaient un canton et pas de
-- circonscription — Seine-et-Marne 47, Moselle 26, Territoire de Belfort 24,
-- Orne 21, Haute-Savoie 16, Sarthe 15, Rhône 14, Savoie 13,
-- Seine-Inférieure 9, Isère 8, Saône-et-Loire 4, Corse-du-Sud 1 (préfixe du
-- code GEOFLA). Tous ont la liste `L<dep>01@1945` de 1945 au 1er janvier
-- 1955, puis rien jusqu'en 1958.
--
-- LA CAUSE : l'ordre `122` → `137`, et une règle en une seule passe.
--   * `122` (21 octobre) pose la liste sur la DURÉE DU CANTON de l'atome
--     dans la fenêtre. Ces atomes avaient alors un trou cantonal ouvert au
--     1er janvier 1955 (fin de la lecture de 1954) : la liste s'arrêtait là.
--   * `137` (26 octobre) comble le trou cantonal — membership posée dès
--     1955, jusqu'en 1967, 1982, 1985 ou 1998 —, puis son § 8 cherche la
--     circonscription du trou [1955, 1958) chez les AUTRES atomes du canton
--     (`circo_meme_canton`). Or, dans ces 19 cantons, aucun autre atome
--     n'en avait sur [1955, 1958) au moment du calcul : ceux qui avaient le
--     même trou ne s'aident pas entre eux, et ceux qui n'avaient rien du
--     tout ne reçoivent la liste que dans la même passe. Rien n'est posé.
--   Ce n'est ni le report `93`/`97`, ni un jalon, ni un atome fantôme. Les
--   communes cédées depuis (quatre du canton de Meyzieu et dix de celui de
--   Saint-Symphorien-d'Ozon, de l'Isère au Rhône en 1967-1968, préfixe 69)
--   étaient en 1957 dans un canton de l'Isère : elles reçoivent la liste de
--   l'Isère.
--
-- LA RÈGLE, celle de `122`, rejouée sur les cantons d'aujourd'hui : sous la
-- Quatrième République le département est UNE circonscription (la Seine à
-- part, qui n'a pas d'unité `L75…`). Un atome qui a un canton du département
-- D (Corse ramenée à 20) sur une période de [1945-01-01, 1958-01-01) sans
-- aucune circonscription reçoit `L<D>01@1945` sur cette période, bornée à la
-- vie de l'unité. Aucune lecture n'est à faire : la liste est unique.
--   Prise sur toute la fenêtre et sur tous les atomes, la règle trouve au
--   1er novembre 2026 222 périodes sur 222 atomes : les 198 de 1957, et 24
--   autres du même mécanisme — six communes de la Somme (cantons 8008 et
--   8010, Amiens) et Furiani (2B120) de 1945 à 1954 ; les fractions de Lille (5934,
--   5939, 5941), de Lyon (neuf cantons), d'Orléans, de Strasbourg et de
--   Tours, sans liste de 1945 à 1958 alors que leurs voisines l'ont.
--
-- Réversible : `p142_trace`. Rejouable (la trace est retirée avant le
-- calcul). Après `141`. Ne pose que dans des trous : `122` et `137` rejoués
-- ensuite le verraient comme déjà posé ; les rejouer demande de défaire
-- celui-ci d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p142_trace (
    quoi text NOT NULL,              -- 'membership'
    cle  text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p142_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM p142_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t142_udep;
CREATE TEMP TABLE t142_udep AS
SELECT unit_id, CASE WHEN dep::text IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep
  FROM unit;
CREATE INDEX ON t142_udep (unit_id);

-- les listes de 1945, et leur vie
DROP TABLE IF EXISTS t142_liste;
CREATE TEMP TABLE t142_liste AS
SELECT u.unit_id, d.dep, daterange(min(v.valid_from), max(v.valid_to)) AS vie
  FROM unit u
  JOIN t142_udep d USING (unit_id)
  JOIN unit_version v USING (unit_id)
 WHERE u.niveau = 'circo' AND u.unit_id ~ '^L.*@1945$'
 GROUP BY 1, 2;

-- 1. Les trous : canton dans la fenêtre, aucune circonscription
DROP TABLE IF EXISTS t142_trou;
CREATE TEMP TABLE t142_trou AS
WITH circ AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'circo' GROUP BY 1
), can AS (
    SELECT m.atom_id, m.unit_id AS canton, m.periode * daterange('1945-01-01', '1958-01-01') AS p
      FROM membership m
     WHERE m.niveau = 'canton' AND m.periode && daterange('1945-01-01', '1958-01-01')
)
SELECT c.atom_id, c.canton,
       unnest(datemultirange(c.p) - coalesce(ci.mr, '{}'::datemultirange)) AS p
  FROM can c LEFT JOIN circ ci USING (atom_id);
DELETE FROM t142_trou WHERE isempty(p);

DROP TABLE IF EXISTS t142_pose;
CREATE TEMP TABLE t142_pose AS
SELECT g.atom_id, g.canton, l.unit_id AS circo, g.p * l.vie AS p
  FROM t142_trou g
  JOIN t142_udep dc ON dc.unit_id = g.canton
  JOIN t142_liste l ON l.dep = dc.dep AND l.unit_id = 'L' || dc.dep || '01@1945';
DELETE FROM t142_pose WHERE isempty(p);

\echo ''
\echo '=== 1. Trous trouvés, par département du canton (attendu : 222 sur 222 atomes) ==='
SELECT d.dep, count(*) AS periodes, count(DISTINCT g.atom_id) AS atomes,
       count(*) FILTER (WHERE a.fraction) AS fractions,
       count(*) FILTER (WHERE g.p @> DATE '1957-06-01') AS en_1957,
       min(lower(g.p)) AS du, max(upper(g.p)) AS au,
       string_agg(DISTINCT g.canton, ' ' ORDER BY g.canton) AS cantons
  FROM t142_trou g JOIN t142_udep d ON d.unit_id = g.canton JOIN atom a USING (atom_id)
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 1 bis. Trous sans liste de 1945 (attendu : zéro) ==='
SELECT g.*, d.dep FROM t142_trou g JOIN t142_udep d ON d.unit_id = g.canton
 WHERE NOT EXISTS (SELECT 1 FROM t142_pose x WHERE x.atom_id = g.atom_id AND x.p && g.p);

\echo ''
\echo '=== 1 ter. Communes dont le code GEOFLA n''est pas du département du canton ==='
SELECT a.insee_geofla, x.atom_id, x.canton, x.circo, x.p
  FROM t142_pose x JOIN atom a USING (atom_id) JOIN t142_udep d ON d.unit_id = x.canton
 WHERE CASE WHEN left(a.insee_geofla, 2) IN ('2A', '2B') THEN '20' ELSE left(a.insee_geofla, 2) END <> d.dep
 ORDER BY 1;

\echo ''
\echo '=== 2. Posés, par circonscription ==='
SELECT circo, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(lower(p)) AS du, max(upper(p)) AS au
  FROM t142_pose GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(x.atom_id) INTO n, ex FROM t142_pose x
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                      AND m.periode && x.p)
        OR EXISTS (SELECT 1 FROM t142_pose y WHERE y.atom_id = x.atom_id AND y.p && x.p
                      AND (y.circo, lower(y.p)) <> (x.circo, lower(x.p)));
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s) (p. ex. %).', n, ex; END IF;
    IF (SELECT count(*) FROM t142_pose) = 0 THEN
        RAISE NOTICE 'Rien à poser : la liste de 1945 couvre déjà tous les cantons.';
    END IF;
END $$;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, circo, 'circo', lower(p), upper(p) FROM t142_pose
  RETURNING membership_id, atom_id, unit_id, valid_from, valid_to)
INSERT INTO p142_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, 'circo', valid_from, valid_to FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p142_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. En 1957, atomes dessinés par ANR à canton sans circonscription (attendu après pose : zéro) ==='
SELECT left(a.insee_geofla, 2) AS dep, count(*)
  FROM atom a
 WHERE EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = a.atom_id AND g.periode @> DATE '1957-06-01')
   AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
                  AND m.periode @> DATE '1957-06-01')
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'circo'
                      AND m.periode @> DATE '1957-06-01')
 GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\echo '=== 4. Cravanche (90, atome 10945), 1945-1958 ==='
SELECT niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id = '10945' AND valid_to > '1945-01-01' AND valid_from < '1958-01-01'
 ORDER BY niveau, valid_from;
\endif
-- fin du § 142
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 146 — ancien 146_toulon_1958_doublons.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e146
-- ============================================================================
-- histgis — circo_1945_1986.sql § 146 : Toulon-Est et Toulon-Ouest dans les
--           circonscriptions de 1958, et les deux atomes doublons retirés
--
--   psql -d histgis -v etape=146 -f sql/circo_1945_1986.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=146 -f sql/circo_1945_1986.sql
--
-- Décisions d'Adrien du 16 novembre 2026 (RETOUR_23_NOVEMBRE.md § 4, points 1
-- et 4). Deux gestes : POSER une appartenance, RETIRER les appartenances d'un
-- atome doublon. Tout se défait par la trace `p146_trace`, rejouée en tête du
-- fichier sous `appliquer` : le rejeu est idempotent.
--
-- Joué APRÈS `145` dans `rejouer_apres_rebuild.sh`.
--
-- A. TOULON, 1958-1986. Les fractions 37812#8327 (Toulon-Est, devenu « Toulon
--    1er canton » en 1901) et 37812#8328 (Toulon-Ouest, « 2e canton ») n'ont
--    pas de circonscription de 1958 à 1986 : `circo/composition_1958.py` ne
--    rapprochait pas « Toulon-1 » et « Toulon-2 » de l'atlas de ces unités, et
--    le Var n'était pas posable par `113`. Ses circonscriptions de 1958 sont
--    venues de `137` § 8, canton par canton, et Toulon-Est et -Ouest n'en
--    avaient pas.
--    Source : l'atlas de Gaudillère, et Wikipédia, pages « Troisième » et
--    « Quatrième circonscription du Var » (composition 1958-1986, d'après le JO
--    des 14-15 octobre 1958) : Toulon-I dans la 4e, Toulon-II à -IV dans la 3e.
--    La loi du 8 juillet 1901 a fait des deux cantons de Toulon quatre
--    cantons numérotés (« Liste des cantons du Var »).
--    Geste : la règle de `113` (la circonscription du canton du 1er décembre
--    1958, gardée jusqu'au 1986-11-24) : #8327 → 83-04@1958, #8328 →
--    83-03@1958, du 1958-01-01 au 1986-11-24.
--    L'alias est aussi dans `composition_1958.py`, et le Var est « posable »
--    dans `composition_1958_etat.csv` : au prochain rebuild, `113` posera
--    lui-même ces deux lignes, et ce fichier les trouvera faites (il ne pose
--    que ce qui manque ; il refuse ce qui contredit).
--
-- B. LES DOUBLONS DE `a82_doublon` (`82`). L'atome 13413 (57225) double 14327,
--    et 20324 (2B341, Venaco) double 36152 : même commune, mêmes unités, aux
--    deux niveaux. Pour chaque ligne du doublon, l'atome gardé (celui que
--    retient ANR, seul pourvu dans `atom_geom_anr`) a la même unité sur toute
--    la période : la commune comptait deux fois. Geste : retirer les
--    appartenances du doublon ; l'atome reste dans `atom`, sans appartenance.
--    Garde-fou : une ligne que l'atome gardé ne couvre pas fait tout refuser.
--
-- Réversible : `p146_trace`. Une pose se défait en supprimant la ligne, un
-- retrait en réinsérant la ligne gardée en clair dans `avant`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p146_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_retrait
    cle   text NOT NULL,   -- membership_id (pose) ; ancien membership_id (retrait)
    avant text,            -- retrait : 'atom_id|unit_id|niveau|du|au'
    cas   text,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p146_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(avant, '|', 1), split_part(avant, '|', 2), split_part(avant, '|', 3),
       split_part(avant, '|', 4)::date, split_part(avant, '|', 5)::date
  FROM p146_trace WHERE quoi = 'membership_retrait';
TRUNCATE p146_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, cas, count(*) FROM p146_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

-- ---------------------------------------------------------------------------
-- A. Les poses
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t146_pose;
CREATE TEMP TABLE t146_pose (cas text, atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t146_pose VALUES
('A', '37812#8327', '83-04@1958', 'circo', '1958-01-01', '1986-11-24'),   -- Toulon-Est = Toulon-I
('A', '37812#8328', '83-03@1958', 'circo', '1958-01-01', '1986-11-24');   -- Toulon-Ouest = Toulon-II

-- déjà posé (par `113` après un rebuild) : on ne pose que le reste. `113` ne
-- pose que sur la vie du canton : #8327 et #8328 n'ont de canton que jusqu'au
-- 1964-01-28, il les met donc en 83-04 et 83-03@1958 de 1958 à 1964, et la
-- chaîne s'arrêtait ici (« PLACE PRISE ») — 19 décembre 2026. On retire de
-- chaque pose ce que la base porte déjà dans la MÊME unité ; ce qui chevauche
-- une autre unité reste refusé par le garde-fou.
DROP TABLE IF EXISTS t146_pose_reste;
CREATE TEMP TABLE t146_pose_reste AS
SELECT p.cas, p.atom_id, p.unit_id, p.niveau, lower(r) AS du, upper(r) AS au
  FROM t146_pose p,
       unnest(datemultirange(daterange(p.du, p.au, '[)'))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = p.atom_id AND m.unit_id = p.unit_id AND m.niveau = p.niveau
                             AND NOT EXISTS (SELECT 1 FROM p146_trace t WHERE t.cle = m.membership_id::text
                                              AND t.quoi = 'membership_pose')),
                         '{}'::datemultirange)) r;
TRUNCATE t146_pose;
INSERT INTO t146_pose SELECT * FROM t146_pose_reste;

-- ---------------------------------------------------------------------------
-- B. Les retraits
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t146_doublon;
CREATE TEMP TABLE t146_doublon (cas text, doublon text, garde text);
INSERT INTO t146_doublon VALUES
('B', '13413', '14327'),    -- 57225
('B', '20324', '36152');    -- 2B341, Venaco

DROP TABLE IF EXISTS t146_retrait;
CREATE TEMP TABLE t146_retrait AS
SELECT d.cas, m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       (SELECT range_agg(g.periode) FROM membership g
         WHERE g.atom_id = d.garde AND g.unit_id = m.unit_id AND g.niveau = m.niveau)
           @> m.periode AS couvert
  FROM t146_doublon d JOIN membership m ON m.atom_id = d.doublon;

-- ---------------------------------------------------------------------------
-- Garde-fous
-- ---------------------------------------------------------------------------
DO $$
DECLARE r record; n int;
BEGIN
    FOR r IN SELECT * FROM t146_pose LOOP
        PERFORM 1 FROM unit WHERE unit_id = r.unit_id AND niveau = r.niveau;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'UNITÉ ABSENTE (cas %) : %', r.cas, r.unit_id;
        END IF;
        PERFORM 1 FROM atom WHERE atom_id = r.atom_id;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'ATOME ABSENT (cas %) : %', r.cas, r.atom_id;
        END IF;
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = r.niveau
           AND m.periode && daterange(r.du, r.au, '[)')
           AND NOT EXISTS (SELECT 1 FROM p146_trace t WHERE t.cle = m.membership_id::text
                            AND t.quoi = 'membership_pose');
        IF n > 0 THEN
            RAISE EXCEPTION 'PLACE PRISE (cas %) : % % [%, %) chevauche % ligne(s)',
                r.cas, r.atom_id, r.niveau, r.du, r.au, n;
        END IF;
    END LOOP;

    SELECT count(*) INTO n FROM t146_retrait WHERE NOT coalesce(couvert, false);
    IF n > 0 THEN
        RAISE EXCEPTION 'DOUBLON NON COUVERT : % ligne(s) du doublon sans la même '
            'unité chez l''atome gardé. Voir la liste à blanc.', n;
    END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait'
SELECT 'pose' AS geste, cas, atom_id, unit_id, niveau, du, au FROM t146_pose
UNION ALL
SELECT 'retrait', cas, atom_id, unit_id, niveau, valid_from, valid_to FROM t146_retrait
ORDER BY 1, 3, 5, 6;

\if :{?appliquer}
WITH p AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t146_pose
    RETURNING membership_id, atom_id, unit_id, niveau)
INSERT INTO p146_trace (quoi, cle, cas)
SELECT 'membership_pose', p.membership_id::text, t.cas
  FROM p JOIN t146_pose t USING (atom_id, unit_id, niveau);

INSERT INTO p146_trace (quoi, cle, avant, cas)
SELECT 'membership_retrait', membership_id::text,
       concat_ws('|', atom_id, unit_id, niveau, valid_from, valid_to), cas
  FROM t146_retrait;
DELETE FROM membership m USING t146_retrait r WHERE m.membership_id = r.membership_id;

ANALYZE membership;

\echo ''
\echo '=== Trace'
SELECT quoi, cas, count(*) FROM p146_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

-- ---------------------------------------------------------------------------
-- Recette
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette A : Toulon au 1er décembre 1958 et au 1er janvier 1980 (attendu : Est en 4e, Ouest en 3e)'
SELECT m.atom_id, d.d AS date, m.unit_id
  FROM (VALUES (DATE '1958-12-01'), (DATE '1980-01-01')) d(d)
  JOIN membership m ON m.niveau = 'circo' AND m.periode @> d.d
 WHERE m.atom_id LIKE '37812#%'
 ORDER BY 2, 1;

\echo ''
\echo '=== Recette B : les doublons n''ont plus d''appartenance (attendu : 0 0) ; les gardés, inchangés'
SELECT d.doublon, (SELECT count(*) FROM membership WHERE atom_id = d.doublon) AS lignes_doublon,
       d.garde,   (SELECT count(*) FROM membership WHERE atom_id = d.garde)   AS lignes_garde
  FROM t146_doublon d;
-- fin du § 146
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 147 — ancien 147_circo_1958_jura_haute_saone.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e147
-- ============================================================================
-- histgis — circo_1945_1986.sql § 147 : les circonscriptions de
--           1958-1986 du Jura et de la Haute-Saône, d'après Wikipédia (JO des
--           14-15 octobre 1958)
--
--   psql -d histgis -v etape=147 -f sql/circo_1945_1986.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=147 -f sql/circo_1945_1986.sql
--
-- PRÉPARÉ LE 17 NOVEMBRE 2026, NON APPLIQUÉ. Le fichier CRÉE quatre unités
-- (39-01@1958, 39-02@1958, 70-01@1958, 70-02@1958) : la règle du projet veut
-- l'accord d'Adrien pour toute création d'unité. Il attend cet accord.
--
-- LE TROU. Les deux départements n'ont aucune circonscription de 1958 à 1986 :
-- 577 et 580 atomes au 1960-01-01 (RESTE_A_FAIRE, « Le Jura et la
-- Haute-Saône, 1958-1986 » : aucune photo de l'atlas de Gaudillère).
--
-- LA SOURCE. Wikipédia, pages « Première » et « Deuxième circonscription du
-- Jura » et « … de la Haute-Saône », section « De 1958 à 1986 », qui citent
-- le Journal officiel des 14-15 octobre 1958 (sauf la 2e de Haute-Saône, sans
-- référence). Relevé complet et rapprochement : `docs/circo_1958_jura_haute_saone.md`.
-- Deux circonscriptions par département ; les 32 cantons du Jura et les 28 de
-- la Haute-Saône au 1958-12-01 sont tous rangés, chacun une fois.
--
-- UNE RÉSERVE, DITE. La 2e de Haute-Saône est donnée avec les cantons
-- d'après 1973 (Héricourt-Est et -Ouest, Lure-Nord et -Sud, Saint-Sauveur).
-- Ramenés à 1958 (Héricourt, Lure ; Saint-Sauveur sort de Luxeuil), ils
-- complètent exactement la 1re : aucun canton de 1958 n'est dans les deux ni
-- dans aucune. La lecture n'a pas d'ambiguïté, mais la page est anachronique.
--
-- LE GESTE : la règle de `113`. Chaque atome prend la circonscription de son
-- canton du 1er décembre 1958 et la garde jusqu'au 1986-11-24, sur sa vie
-- cantonale, et seulement là où il n'a encore aucune circonscription. Deux
-- règles de secours, chacune nommée dans la sortie : un atome sans canton ce
-- jour-là (trou de la base) prend son premier canton de 1958 dans la
-- fenêtre ; une fraction née en 1973 dans un canton neuf (Dole-Sud-Ouest,
-- Lons-le-Saunier-Sud, Vesoul-Ouest) prend celle de la ville entière.
--
-- Réversible : `p147_trace`, rejouée en tête sous `appliquer` (idempotent).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p147_trace (
    quoi  text NOT NULL,   -- unit | version | membership
    cle   text NOT NULL,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p147_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p147_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p147_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p147_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p147_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- La composition, sous les noms de la base au 1958-12-01
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t147_comp;
CREATE TEMP TABLE t147_comp (dep text, circo text, canton text);
INSERT INTO t147_comp VALUES
-- Jura, 1re (Wikipédia : JO des 14-15 octobre 1958)
('39','39-01@1958','Arinthod'), ('39','39-01@1958','Beaufort'), ('39','39-01@1958','Bletterans'),
('39','39-01@1958','Les Bouchoux'), ('39','39-01@1958','Clairvaux-les-Lacs'), ('39','39-01@1958','Conliège'),
('39','39-01@1958','Lons-le-Saunier'), ('39','39-01@1958','Moirans-en-Montagne'), ('39','39-01@1958','Morez'),
('39','39-01@1958','Orgelet'), ('39','39-01@1958','Saint-Amour'), ('39','39-01@1958','Saint-Claude'),
('39','39-01@1958','Saint-Julien'), ('39','39-01@1958','Saint-Laurent'), ('39','39-01@1958','Sellières'),
('39','39-01@1958','Voiteur'),
-- Jura, 2e
('39','39-02@1958','Arbois'), ('39','39-02@1958','Champagnole'), ('39','39-02@1958','Chaumergy'),
('39','39-02@1958','Chaussin'), ('39','39-02@1958','Chemin'), ('39','39-02@1958','Dampierre'),
('39','39-02@1958','Dole'), ('39','39-02@1958','Gendrey'), ('39','39-02@1958','Montbarrey'),
('39','39-02@1958','Montmirey-le-Château'), ('39','39-02@1958','Nozeroy'),
('39','39-02@1958','Les Planches-en-Montagne'), ('39','39-02@1958','Poligny'),
('39','39-02@1958','Rochefort-sur-Nenon'), ('39','39-02@1958','Salins-les-Bains'),
('39','39-02@1958','Villers-Farlay'),
-- Haute-Saône, 1re (Wikipédia : JO des 14-15 octobre 1958)
('70','70-01@1958','Amance'), ('70','70-01@1958','Autrey-lès-Gray'), ('70','70-01@1958','Champlitte-et-le-Prélot'),
('70','70-01@1958','Combeaufontaine'), ('70','70-01@1958','Dampierre-sur-Salon'), ('70','70-01@1958','Fresne-Saint-Mamès'),
('70','70-01@1958','Gray'), ('70','70-01@1958','Gy'), ('70','70-01@1958','Jussey'), ('70','70-01@1958','Marnay'),
('70','70-01@1958','Pesmes'), ('70','70-01@1958','Port-sur-Saône'), ('70','70-01@1958','Rioz'),
('70','70-01@1958','Scey-sur-Saône-et-Saint-Albin'), ('70','70-01@1958','Vesoul'), ('70','70-01@1958','Vitrey'),
-- Haute-Saône, 2e (Wikipédia, sans référence ; cantons de 1958 : voir l'en-tête)
('70','70-02@1958','Champagney'), ('70','70-02@1958','Faucogney-et-la-Mer'), ('70','70-02@1958','Héricourt'),
('70','70-02@1958','Lure'), ('70','70-02@1958','Luxeuil-les-Bains'), ('70','70-02@1958','Mélisey'),
('70','70-02@1958','Montbozon'), ('70','70-02@1958','Noroy-le-Bourg'), ('70','70-02@1958','Saint-Loup-sur-Semouse'),
('70','70-02@1958','Saulx'), ('70','70-02@1958','Vauvillers'), ('70','70-02@1958','Villersexel');

DROP TABLE IF EXISTS t147_unit;
CREATE TEMP TABLE t147_unit (unit_id text, dep text, nom text);
INSERT INTO t147_unit VALUES
('39-01@1958', '39', 'Jura 1re circonscription'),
('39-02@1958', '39', 'Jura 2e circonscription'),
('70-01@1958', '70', 'Haute-Saône 1re circonscription'),
('70-02@1958', '70', 'Haute-Saône 2e circonscription');

-- Le canton de la base, par son nom, vivant au 1958-12-01.
DROP TABLE IF EXISTS t147_canton;
CREATE TEMP TABLE t147_canton AS
SELECT c.dep, c.circo, c.canton,
       (SELECT min(u.unit_id) FROM unit u
         WHERE u.niveau = 'canton' AND u.dep = c.dep AND u.nom = c.canton
           AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                        AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01')) AS canton_id
FROM   t147_comp c;

-- ---------------------------------------------------------------------------
-- Les poses : vie cantonale de l'atome ∩ [1958-01-01, 1986-11-24), moins ce
-- qui a déjà une circonscription.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t147_pose;
CREATE TEMP TABLE t147_pose AS
WITH a1 AS (
    -- règle de `113` : le canton du 1er décembre 1958
    SELECT DISTINCT m.atom_id, k.circo, 'canton_1958' AS regle
    FROM   membership m
    JOIN   t147_canton k ON k.canton_id = m.unit_id
    WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
),
a2 AS (
    -- sans canton ce jour-là (trou de la base) : le PREMIER canton de 1958
    -- qu'il ait dans la fenêtre — Arthenas, Monnetay, Belmont, La Lanterne
    SELECT DISTINCT ON (m.atom_id) m.atom_id, k.circo, 'premier_canton_1958' AS regle
    FROM   membership m
    JOIN   t147_canton k ON k.canton_id = m.unit_id
    WHERE  m.niveau = 'canton'
      AND  m.periode && daterange(DATE '1958-01-01', DATE '1986-11-24')
      AND  m.atom_id NOT IN (SELECT atom_id FROM a1)
    ORDER  BY m.atom_id, lower(m.periode)
),
a3 AS (
    -- une fraction née après 1958 (Dole, Lons-le-Saunier, Vesoul, 1973) dont
    -- le canton n'existait pas en 1958 : la circonscription de la ville entière
    SELECT DISTINCT f.atom_id, x.circo, 'ville_entiere' AS regle
    FROM   atom f
    JOIN  (SELECT atom_id, circo FROM a1 UNION SELECT atom_id, circo FROM a2) x
           ON x.atom_id = f.cassini      -- Dole entière : sans canton de 1955 à 1973
    WHERE  f.atom_id LIKE '%#%'
      AND  f.atom_id NOT IN (SELECT atom_id FROM a1 UNION SELECT atom_id FROM a2)
      AND  EXISTS (SELECT 1 FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                    WHERE m.atom_id = f.atom_id AND m.niveau = 'canton' AND u.dep IN ('39', '70')
                      AND m.periode && daterange(DATE '1958-01-01', DATE '1986-11-24'))
),
a AS (SELECT * FROM a1 UNION ALL SELECT * FROM a2 UNION ALL SELECT * FROM a3),
libre AS (
    SELECT a.atom_id, a.circo, a.regle,
           (SELECT range_agg(c.periode) FROM membership c
             WHERE c.atom_id = a.atom_id AND c.niveau = 'canton')
           * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
           - coalesce((SELECT range_agg(c.periode) FROM membership c
                        WHERE c.atom_id = a.atom_id AND c.niveau = 'circo'),
                      '{}'::datemultirange) AS mr
    FROM   a
)
SELECT l.atom_id, l.circo, l.regle, r AS periode
FROM   libre l, unnest(l.mr) r;

-- ---------------------------------------------------------------------------
-- Garde-fous
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(canton) INTO n, ex FROM t147_canton WHERE canton_id IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON INTROUVABLE au 1958-12-01 : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(canton_id) INTO n, ex
      FROM (SELECT canton_id FROM t147_canton GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(u.nom) INTO n, ex
      FROM unit u
     WHERE u.niveau = 'canton' AND u.dep IN ('39', '70')
       AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                    AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01')
       AND u.unit_id NOT IN (SELECT canton_id FROM t147_canton);
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON DE LA BASE NON RANGÉ : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t147_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p147_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex;
    END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait : unités, et poses par circonscription'
SELECT unit_id, nom FROM t147_unit ORDER BY 1;
SELECT circo, regle, count(DISTINCT atom_id) AS atomes, count(*) AS lignes,
       min(lower(periode)) AS du, max(upper(periode)) AS au
FROM   t147_pose GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false
FROM   t147_unit;
INSERT INTO p147_trace (quoi, cle) SELECT 'unit', unit_id FROM t147_unit;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t147_unit
    RETURNING unit_version_id)
INSERT INTO p147_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t147_pose
    RETURNING membership_id)
INSERT INTO p147_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p147_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : atomes à canton sans circonscription, aux deux dates de contrôle
-- (avant : 577 et 580 au 1960 ; attendu après : 0 et 0, hors atomes nés
-- après 1958 qui n'ont pas de canton au 1958-12-01)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : atomes à canton sans circonscription (attendu après application : 0 au 1960)'
SELECT d::date AS date, u.dep, count(DISTINCT m.atom_id) AS sans_circo
FROM  (VALUES ('1960-01-01'), ('1980-01-01')) x(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d::date
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
WHERE  u.dep IN ('39', '70')
  AND  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d::date)
GROUP  BY 1, 2 ORDER BY 1, 2;
-- fin du § 147
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 149 — ancien 149_ordonnance_58_945.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e149
-- ============================================================================
-- histgis — circo_1945_1986.sql § 149 : les circonscriptions de 1958 confrontées
--           au tableau de l'ordonnance n° 58-945 du 13 octobre 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=149 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=149 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=149 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Ordonnance n° 58-945 du 13 octobre 1958 relative à l'élection des
-- députés à l'Assemblée nationale, tableau annexé (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 490-3990), lue le 29 novembre 2026.
-- La couche 1958-1986 venait jusqu'ici de la lecture des cartes de l'atlas de
-- Gaudillère (`circo/regles_1958_1986.py`, « le tableau annexé […] n'est pas
-- dans le dépôt : c'est lui qui départagerait »). Il départage.
--
-- LA LECTURE. `circo/ordonnance_58_945.py` découpe le tableau par département
-- et par circonscription (`circo/ordonnance_58_945.csv`) ; le compte annoncé
-- (« Trois circonscriptions. ») est retrouvé dans 82 départements sur 90. Les
-- huit autres (13, 44, 56, 62, 71, 75, 76, 78), où des circonscriptions sont
-- faites de communes, de quartiers ou de fractions de canton, sont laissés
-- hors de ce fichier, comme 06 (Nice), 67 (Strasbourg), 68 (Colmar, Mulhouse),
-- 83 (Toulon, vu par `146`) et 90 (Belfort). Chaque canton du JO a été
-- rapproché du canton de la base vivant au 1958-12-01, et sa circonscription
-- en base comparée au rang que lui donne le JO. La numérotation de la base est
-- celle du JO partout où elle a été vérifiée.
--
-- LES POSES, une ligne par canton, dans `circo/ordonnance_58_945_poses.csv`
-- (relue à la main ; trois appariements faux retirés : Bastelica pris pour
-- Bastia-II, Limonest et Neuville déplacés par une circonscription mal coupée) :
--   reclasse (16 cantons) : la base, d'après l'atlas, met le canton dans une
--     autre circonscription que le JO. Les rattachements à l'ancienne
--     circonscription de 1958 des atomes du canton sont reportés sur celle du
--     JO, bornes inchangées. Briec (29-07), Branne (33-08), Agde (34-04),
--     Bourg-Argental et Saint-Genest-Malifaux (42-04), Angers-Sud-Est
--     (49-02), Lille-Est (59-04), Mouy (60-05),
--     Saint-Dier (63-01), Saint-Genis-Laval (69-07), Chambéry-Sud (73-03),
--     Villers-Bocage (80-02), La Châtaigneraie et Pouzauges (85-01),
--     Bains-les-Bains et Xertigny (88-04).
--     Sainte-Mère-Église (Manche) en faisait partie à tort jusqu'au 23 décembre
--     2026 : l'OCR avait rejeté « Sainte-Mère- » après la 5e. Le JO la met dans
--     la 4e (« Quettehou, Sainte-Mère-Eglise, Saint-Sauveur… »), comme l'atlas.
--   comble (46 cantons) : des atomes du canton n'ont aucune circonscription ;
--     on pose celle du JO sur leur vie cantonale, de 1958 jusqu'au régime
--     suivant (le premier rattachement à une circonscription d'un autre
--     découpage, pour l'atome ou pour son département : 1973 dans l'Isère et
--     le Rhône, 1978 en Corse, sinon le 1986-11-24), et seulement là où il n'y
--     a rien. Cantons entiers comblés, entre autres : Meyzieu et
--     Saint-Symphorien-d'Ozon (38-05), Monestier-de-Clermont (38-03),
--     Grenoble-Nord (38-04), Vienne-Sud (38-06), Douai-Nord (59-14),
--     Alençon-Ouest (61-01), Flers (61-03), Montfort-le-Rotrou (72-02),
--     Aix-les-Bains (73-01), Thorens et Thonon (74-01, 74-02), Crécy-en-Brie
--     (77-03), Donnemarie et Montereau (77-04), les communes rurales de
--     Tours-Nord, -Est et -Ouest (37-02, -03, -04 ; Tours, Saint-Avertin et
--     Saint-Pierre-des-Corps, que le JO met dans la 1re, restent sans : 37-01
--     n'existe pas en base).
--   Meyzieu et Saint-Symphorien-d'Ozon passent au Rhône en 1968 (loi
--   n° 67-1205, décret n° 68-168, qui ne disent rien des circonscriptions) :
--   le tableau de 1958 les nomme dans l'Isère 5e et n'est modifié qu'en 1973,
--   d'où 38-05@1958 jusqu'au 1973-01-01.
--
-- HORS DE CE FICHIER, parce qu'il faudrait CRÉER des unités (accord
-- d'Adrien) : 85-04@1958 (Les Essarts, Les Herbiers, Montaigu, Mortagne,
-- Palluau, Le Poiré, Rocheservière, Saint-Fulgent, que la base met en 85-01) ;
-- 59-02@1958 (Lille-Sud, Lille-Sud-Ouest) ; 69-01 à 05@1958 (Lyon) ;
-- 67-01, 67-02@1958 (Strasbourg) ; 37-01@1958 (Tours) ; 33-01 à 03@1958
-- (Bordeaux).
--
-- Réversible : `p149_trace`. Rejouable. Après `148`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p149_trace (
    quoi       text NOT NULL,   -- membership (posé) | reclasse (unit_id d'avant)
    cle        text NOT NULL,
    ancien     text,
    pose       timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p149_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien
  FROM p149_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p149_trace;
\echo '=== Trace rembobinée.'
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p149_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t149_csv;
CREATE TEMP TABLE t149_csv (dep text, canton_id text, canton_base text, canton_jo text,
                            circo_jo text, base text, geste text, appariement text);
\copy t149_csv FROM 'circo/ordonnance_58_945_poses.csv' WITH (FORMAT csv, HEADER true)

-- Les atomes de chaque canton au 1958-12-01 (hors Tours, Saint-Avertin,
-- Saint-Pierre-des-Corps : 1re d'Indre-et-Loire, absente de la base)
DROP TABLE IF EXISTS t149_atome;
CREATE TEMP TABLE t149_atome AS
SELECT DISTINCT m.atom_id, c.canton_id, c.circo_jo, c.geste
FROM   t149_csv c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton'
                   AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT (c.dep = '37' AND coalesce(a.insee_geofla, '') IN ('37261', '37208', '37233'));

-- Fin du régime de 1958 : pour le département de la circonscription
DROP TABLE IF EXISTS t149_regime;
CREATE TEMP TABLE t149_regime AS
SELECT left(u.dep, 2) AS dep, min(m.valid_from) AS fin
FROM   membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
WHERE  m.niveau = 'circo' AND m.unit_id NOT LIKE '%@1958'
  AND  m.valid_from > DATE '1958-12-01' AND m.valid_from < DATE '1986-11-24'
GROUP  BY 1;

-- reclasse : les rattachements à une circonscription de 1958 autre que celle du JO
DROP TABLE IF EXISTS t149_reclasse;
CREATE TEMP TABLE t149_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo_jo AS neuf, m.valid_from, m.valid_to
FROM   t149_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
                   AND m.unit_id LIKE '%@1958' AND m.unit_id <> x.circo_jo
WHERE  x.geste = 'reclasse';

-- comble : vie cantonale ∩ [1958-01-01, fin) moins toute circonscription déjà posée
DROP TABLE IF EXISTS t149_pose;
CREATE TEMP TABLE t149_pose AS
WITH f AS (
    SELECT x.atom_id, x.circo_jo,
           least(coalesce((SELECT min(m.valid_from) FROM membership m
                            WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                              AND m.unit_id NOT LIKE '%@1958' AND m.valid_from > DATE '1958-12-01'),
                          DATE '1986-11-24'),
                 coalesce((SELECT r.fin FROM t149_regime r WHERE r.dep = left(x.circo_jo, 2)),
                          DATE '1986-11-24')) AS fin
    FROM   t149_atome x
    WHERE  x.geste = 'comble'
)
SELECT f.atom_id, f.circo_jo, r AS periode
FROM   f,
       unnest( (SELECT range_agg(c.periode) FROM membership c
                 WHERE c.atom_id = f.atom_id AND c.niveau = 'canton')
             * datemultirange(daterange(DATE '1958-01-01', f.fin))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = f.atom_id AND c.niveau = 'circo'),
                        '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t149_csv c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.circo_jo AND u.niveau = 'circo');
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION ABSENTE : % (p. ex. canton %)', n, ex; END IF;
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t149_csv c
     WHERE NOT EXISTS (SELECT 1 FROM t149_atome a WHERE a.canton_id = c.canton_id);
    IF n > 0 THEN RAISE EXCEPTION 'CANTON SANS ATOME au 1958-12-01 : % (p. ex. %)', n, ex; END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS geste, count(*) AS lignes, count(DISTINCT atom_id) AS atomes FROM t149_reclasse
UNION ALL
SELECT 'comble', count(*), count(DISTINCT atom_id) FROM t149_pose;
SELECT ancien, neuf, count(DISTINCT atom_id) AS atomes FROM t149_reclasse GROUP BY 1, 2 ORDER BY 2;

\if :{?appliquer}
INSERT INTO p149_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t149_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t149_reclasse r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo_jo, 'circo', lower(periode), upper(periode) FROM t149_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p149_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p149_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : pour chaque canton de la liste, circonscription(s) de ses atomes
-- au 1960-01-01 (attendu : la seule circonscription du JO)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : cantons de la liste dont un atome n''est pas, en 1960, dans la circonscription du JO'
SELECT c.dep, c.canton_base, c.circo_jo,
       string_agg(DISTINCT coalesce(ci.unit_id, 'AUCUNE'), ', ') AS en_base
FROM   t149_csv c
JOIN   t149_atome a ON a.canton_id = c.canton_id
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1960-01-01'
LEFT   JOIN membership ci ON ci.atom_id = a.atom_id AND ci.niveau = 'circo' AND ci.periode @> DATE '1960-01-01'
GROUP  BY 1, 2, 3
HAVING bool_or(ci.unit_id IS DISTINCT FROM c.circo_jo)
ORDER  BY 1, 2;

\endif
-- fin du § 149
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 151 — ancien 151_circo_1958_unites_absentes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e151
-- ============================================================================
-- histgis — circo_1945_1986.sql § 151 : les treize circonscriptions de
--           l'ordonnance n° 58-945 absentes de la base
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=151 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=151 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=151 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 ; voir
-- `149` et `circo/ordonnance_58_945.csv`. CRÉATION D'UNITÉS : accord d'Adrien
-- du 29 novembre 2026.
--
-- LES UNITÉS ET LEUR COMPOSITION (texte du JO) :
--   33-01  « Bordeaux-I (moins la commune de Bruges), Bordeaux-II »
--   33-02  « Bordeaux-III, Bordeaux-IV (moins la commune de Talence) »
--   33-03  « Bordeaux-V, Bordeaux-VI (moins la commune de Bègles) ; commune de
--          Talence »
--   37-01  « Communes de : Saint-Avertin, Saint-Pierre-des-Corps, Tours »
--   59-02  « Lille-Sud, Lille-Sud-Ouest »
--   67-01  « Strasbourg-Nord, Strasbourg-Sud » ; 67-02 « Strasbourg-Est,
--          Strasbourg-Ouest » (la base n'a, en 1958, que les fractions de
--          Strasbourg-Sud et -Ouest)
--   69-01  « Lyon-I, Lyon-XII » ; 69-02 « Lyon-II, Lyon-V, Lyon-VI » ;
--   69-03  « Lyon-III, Lyon-IV » ; 69-04 « Lyon-VII, Lyon-VIII, Lyon-XI » ;
--   69-05  « Lyon-IX, Lyon-X » (la base n'a pas, en 1958, les fractions de
--          Lyon-1, 5 et 10)
--   85-04  « Les Essarts, les Herbiers, Montaigu, Mortagne-sur-Sèvre, Palluau,
--          le Poiré-sur-Vie, Rocheservière, Saint-Fulgent »
-- Et, sur des unités existantes : Bruges en 33-05 et Bègles en 33-06
-- (« commune de Bruges », « commune de Bègles »), sans circonscription en base.
--
-- LE GESTE. Unités `NN-0K@1958`, uninominales, version [1958-01-01,
-- 1986-11-24) — [1958-01-01, 1973-01-01) dans le Rhône, comme ses autres
-- circonscriptions de 1958. Les huit cantons vendéens étaient en 85-01 (lecture
-- de l'atlas) : leurs rattachements à 85-01@1958 passent à 85-04@1958, bornes
-- inchangées. Ailleurs, les atomes n'avaient rien : on pose la circonscription
-- sur leur vie cantonale dans la fenêtre de l'unité, là où il n'y a rien.
--
-- Réversible : `p151_trace`. Rejouable. Après `150`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p151_trace (
    quoi   text NOT NULL,   -- unit | version | membership | reclasse
    cle    text NOT NULL,
    ancien text,
    pose   timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p151_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p151_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p151_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p151_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p151_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p151_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t151_unit;
CREATE TEMP TABLE t151_unit (unit_id text, dep text, nom text, fin date);
INSERT INTO t151_unit VALUES
('33-01@1958', '33', 'Gironde 1re circonscription', '1986-11-24'),
('33-02@1958', '33', 'Gironde 2e circonscription',  '1986-11-24'),
('33-03@1958', '33', 'Gironde 3e circonscription',  '1986-11-24'),
('37-01@1958', '37', 'Indre-et-Loire 1re circonscription', '1986-11-24'),
('59-02@1958', '59', 'Nord 2e circonscription',     '1986-11-24'),
('67-01@1958', '67', 'Bas-Rhin 1re circonscription', '1986-11-24'),
('67-02@1958', '67', 'Bas-Rhin 2e circonscription',  '1986-11-24'),
('69-01@1958', '69', 'Rhône 1re circonscription',   '1973-01-01'),
('69-02@1958', '69', 'Rhône 2e circonscription',    '1973-01-01'),
('69-03@1958', '69', 'Rhône 3e circonscription',    '1973-01-01'),
('69-04@1958', '69', 'Rhône 4e circonscription',    '1973-01-01'),
('69-05@1958', '69', 'Rhône 5e circonscription',    '1973-01-01'),
('85-04@1958', '85', 'Vendée 4e circonscription',   '1986-11-24');

-- Cantons entiers (atomes au 1958-12-01), sauf les communes retirées par le JO
DROP TABLE IF EXISTS t151_canton;
CREATE TEMP TABLE t151_canton (canton_id text, circo text, geste text, sauf text[]);
INSERT INTO t151_canton VALUES
('3308', '33-01@1958', 'comble', '{33075}'),    -- Bordeaux-1 moins Bruges
('3309', '33-01@1958', 'comble', '{}'),
('3310', '33-02@1958', 'comble', '{}'),
('3311', '33-02@1958', 'comble', '{33522}'),    -- Bordeaux-4 moins Talence
('3312', '33-03@1958', 'comble', '{}'),
('3313', '33-03@1958', 'comble', '{33039}'),    -- Bordeaux-6 moins Bègles
('5939', '59-02@1958', 'comble', '{}'),
('5941', '59-02@1958', 'comble', '{}'),
('6730', '67-01@1958', 'comble', '{}'),         -- Strasbourg-Sud
('6729', '67-02@1958', 'comble', '{}'),         -- Strasbourg-Ouest
('6922', '69-01@1958', 'comble', '{}'),         -- Lyon-12
('6912', '69-02@1958', 'comble', '{}'),
('6916', '69-02@1958', 'comble', '{}'),
('6913', '69-03@1958', 'comble', '{}'),
('6914', '69-03@1958', 'comble', '{}'),
('6917', '69-04@1958', 'comble', '{}'),
('6918', '69-04@1958', 'comble', '{}'),
('6921', '69-04@1958', 'comble', '{}'),
('6919', '69-05@1958', 'comble', '{}'),
('8506', '85-04@1958', 'reclasse', '{}'),       -- Les Essarts
('8508', '85-04@1958', 'reclasse', '{}'),       -- Les Herbiers
('8514', '85-04@1958', 'reclasse', '{}'),       -- Montaigu
('8515', '85-04@1958', 'reclasse', '{}'),       -- Mortagne
('8519', '85-04@1958', 'reclasse', '{}'),       -- Palluau
('8520', '85-04@1958', 'reclasse', '{}'),       -- Le Poiré-sur-Vie
('8522', '85-04@1958', 'reclasse', '{}'),       -- Rocheservière
('8525', '85-04@1958', 'reclasse', '{}');       -- Saint-Fulgent

-- Communes nommées par le JO (tous leurs atomes dans un canton du département
-- au 1958-12-01 : Tours y est coupée en cinq fractions)
DROP TABLE IF EXISTS t151_commune;
CREATE TEMP TABLE t151_commune (insee text, circo text);
INSERT INTO t151_commune VALUES
('33522', '33-03@1958'),   -- Talence
('33075', '33-05@1958'),   -- Bruges
('33039', '33-06@1958'),   -- Bègles
('37261', '37-01@1958'),   -- Tours
('37208', '37-01@1958'),   -- Saint-Avertin
('37233', '37-01@1958');   -- Saint-Pierre-des-Corps

DROP TABLE IF EXISTS t151_atome;
CREATE TEMP TABLE t151_atome AS
SELECT DISTINCT m.atom_id, c.circo, c.geste
FROM   t151_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT (coalesce(a.insee_geofla, '') = ANY (c.sauf))
UNION
SELECT DISTINCT a.atom_id, k.circo, 'comble'
FROM   t151_commune k
JOIN   atom a ON a.insee_geofla = k.insee
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01';

DROP TABLE IF EXISTS t151_reclasse;
CREATE TEMP TABLE t151_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo AS neuf
FROM   t151_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.unit_id = '85-01@1958'
WHERE  x.geste = 'reclasse';

DROP TABLE IF EXISTS t151_pose;
CREATE TEMP TABLE t151_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t151_atome x
JOIN   (SELECT unit_id, fin FROM t151_unit
        UNION ALL SELECT '33-05@1958', DATE '1986-11-24'
        UNION ALL SELECT '33-06@1958', DATE '1986-11-24') f ON f.unit_id = x.circo,
       unnest( (SELECT range_agg(c.periode) FROM membership c
                 WHERE c.atom_id = x.atom_id AND c.niveau = 'canton')
             * datemultirange(daterange(DATE '1958-01-01', f.fin))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'),
                        '{}'::datemultirange) ) r
WHERE  x.geste = 'comble';

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t151_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p151_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(c.canton_id) INTO n, ex FROM t151_canton c
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = c.canton_id
                        AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01');
    IF n > 0 THEN RAISE EXCEPTION 'CANTON SANS ATOME au 1958-12-01 : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(k.insee) INTO n, ex FROM t151_commune k
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = k.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE INTROUVABLE : %', ex; END IF;
    -- un atome, une seule circonscription
    SELECT count(*), min(atom_id) INTO n, ex
      FROM (SELECT atom_id FROM t151_atome GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'ATOME DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT x.circo, x.geste, count(DISTINCT x.atom_id) AS atomes,
       string_agg(DISTINCT x.atom_id, ' ') AS liste
FROM   t151_atome x GROUP BY 1, 2 ORDER BY 1;
SELECT 'reclasse' AS geste, count(*) FROM t151_reclasse
UNION ALL SELECT 'pose', count(*) FROM t151_pose WHERE NOT isempty(periode);

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t151_unit;
INSERT INTO p151_trace (quoi, cle) SELECT 'unit', unit_id FROM t151_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', fin FROM t151_unit
    RETURNING unit_version_id)
INSERT INTO p151_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

INSERT INTO p151_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t151_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t151_reclasse r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t151_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p151_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p151_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la liste qui ne sont pas, en 1960, dans la circonscription du JO (attendu : 0)'
SELECT x.atom_id, x.circo, string_agg(coalesce(c.unit_id, 'AUCUNE'), ', ') AS en_base
FROM   t151_atome x
LEFT   JOIN membership c ON c.atom_id = x.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
WHERE  EXISTS (SELECT 1 FROM membership k WHERE k.atom_id = x.atom_id AND k.niveau = 'canton'
                AND k.periode @> DATE '1960-01-01')
GROUP  BY 1, 2
HAVING bool_or(c.unit_id IS DISTINCT FROM x.circo)
ORDER  BY 2, 1;

\endif
-- fin du § 151
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 153 — ancien 153_pas_de_calais_circo_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e153
-- ============================================================================
-- histgis — circo_1945_1986.sql § 153 : les circonscriptions de 1958 du
--           Pas-de-Calais (ordonnance n° 58-945), cantons divisés compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=153 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=153 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=153 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 2444-2530), lu le 29 novembre
-- 2026. « Quatorze circonscriptions » :
--   1re  Arras-Nord, Arras-Sud, Vimy (moins Avion, Éleu-dit-Leauwette,
--        Gavrelle, Izel-lès-Équerchin, Neuvireuil, Oppy, Quiéry-la-Motte)
--   2e   [...] ; communes de Gavrelle, Izel, Neuvireuil, Oppy, Quiéry
--   3e   Aubigny, Auxi, Heuchin, le Parcq, Saint-Pol ; communes de Beugin,
--        Calonne-Ricouart, Camblain-Châtelain, Caucourt, Divion, Estrée-Cauchy,
--        Gauchin-Légal, Hermin, Houdain, Ourton, Ranchicourt, Rebreuve
--   5e   Boulogne-Sud, Desvres, Samer ;  6e Boulogne-Nord, Ardres, Guînes, [...]
--   8e   [...], Norrent-Fontes (moins Auchel, Cauchy-à-la-Tour, Lozinghem)
--   9e   Béthune, Lillers ; communes d'Auchel, Cauchy-à-la-Tour, Lozinghem
--   10e  communes de Barlin, Bouvigny-Boyeffles, Bruay, Drouvin, Fresnicourt,
--        Gosnay, Gouy-Servins, Haillicourt, Hersin-Coupigny, Hesdigneul,
--        Houchin, Labuissière, Maisnil, Marles, Nœux, Ruitz, Sains, Servins,
--        Vaudricourt (le reste du canton de Houdain)
--   11e  Cambrin, Laventie, Lens (moins Billy-Montigny, Fouquières, Lens,
--        Loison, Noyelles-sous-Lens, Sallaumines)
--   12e  canton de Liévin ; communes d'Avion, Éleu-dit-Leauwette
--   13e  communes de Billy-Montigny, Fouquières-lès-Lens, Lens, Loison-sous-
--        Lens, Noyelles-sous-Lens, Sallaumines
--   14e  Carvin
-- Le canton « Lens » du JO est l'unité 6231 (Lens-Est en base), « Liévin »
-- l'unité 6232 (Lens-Ouest en base ; voir `152`).
--
-- CRÉATION D'UNITÉS : 62-10@1958, 62-12@1958, 62-13@1958, absentes ; accord
-- d'Adrien du 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- LE GESTE. Règle de `113` : une commune garde la circonscription de son
-- canton du 1958-12-01 jusqu'au 1986-11-24, quels que soient les cantons
-- suivants (Bruay, Hénin, Lens-Nord-Est, Liévin-Nord-Ouest... en 1964). Sur
-- chaque atome de la commune, on pose la circonscription sur sa vie cantonale
-- dans la fenêtre, là où il n'en a aucune. Boulogne-sur-Mer est partagée par
-- ses deux fractions de 1958 (#6213 Nord 6e, #6214 Sud 5e) ; sa fraction de
-- 1985 (#6265) n'est pas posée (de quel côté ? à lire). Arras (#6258),
-- Béthune, Calais (fractions postérieures à 1958) : leurs deux cantons de 1958
-- étaient dans la même circonscription ; la fraction d'Arras rattachée à
-- Avesnes-le-Comte de 1968 à 1973 (#6208, 2e en base) n'est pas touchée. Hors vie cantonale, sur l'atome lui-même (les cantons
-- de 1973 manquent en base) : Avion, Mazingarbe (12e), Méricourt (1re), Cucq,
-- Le Touquet (4e) après 1973 ; Calais (7e) de 1958 à 1968.
-- Aucune circonscription déjà en base ne contredit le JO (vérifié avant
-- écriture : la garde le revérifie).
--
-- Réversible : `p153_trace`. Rejouable. Après `152`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p153_trace (
    quoi text NOT NULL,   -- unit | version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p153_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p153_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p153_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p153_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p153_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t153_unit;
CREATE TEMP TABLE t153_unit (unit_id text, nom text);
INSERT INTO t153_unit VALUES
('62-10@1958', 'Pas-de-Calais 10e circonscription'),
('62-12@1958', 'Pas-de-Calais 12e circonscription'),
('62-13@1958', 'Pas-de-Calais 13e circonscription');

-- circonscription par défaut des cantons de 1958 traités ici
DROP TABLE IF EXISTS t153_canton;
CREATE TEMP TABLE t153_canton (canton_id text, circo text);
INSERT INTO t153_canton VALUES
('6245', '62-01@1958'),   -- Vimy
('6239', '62-03@1958'),   -- Le Parcq
('6214', '62-05@1958'),   -- Boulogne-Sud (sauf la ville, posée par fraction)
('6213', '62-06@1958'),   -- Boulogne-Nord (idem)
('6238', '62-08@1958'),   -- Norrent-Fontes
('6228', '62-10@1958'),   -- Houdain (reste)
('6231', '62-11@1958'),   -- Lens (reste)
('6232', '62-12@1958');   -- Liévin

-- communes nommées par le JO
DROP TABLE IF EXISTS t153_exception;
CREATE TEMP TABLE t153_exception (insee text, circo text);
INSERT INTO t153_exception VALUES
('62369', '62-02@1958'), ('62476', '62-02@1958'), ('62612', '62-02@1958'),
('62639', '62-02@1958'), ('62680', '62-02@1958'),             -- Gavrelle... Quiéry
('62065', '62-12@1958'), ('62291', '62-12@1958'),             -- Avion, Éleu
('62048', '62-09@1958'), ('62217', '62-09@1958'), ('62532', '62-09@1958'),  -- Auchel...
('62120', '62-03@1958'), ('62194', '62-03@1958'), ('62197', '62-03@1958'),
('62218', '62-03@1958'), ('62270', '62-03@1958'), ('62314', '62-03@1958'),
('62366', '62-03@1958'), ('62441', '62-03@1958'), ('62457', '62-03@1958'),
('62642', '62-03@1958'), ('62687', '62-03@1958'), ('62693', '62-03@1958'),  -- Houdain → 3e
('62133', '62-13@1958'), ('62351', '62-13@1958'), ('62498', '62-13@1958'),
('62523', '62-13@1958'), ('62628', '62-13@1958'), ('62771', '62-13@1958'); -- Lens → 13e

-- communes hors de ces cantons dont des atomes sont sans circonscription
DROP TABLE IF EXISTS t153_ailleurs;
CREATE TEMP TABLE t153_ailleurs (insee text, circo text);
INSERT INTO t153_ailleurs VALUES
('62119', '62-09@1958'),   -- Béthune
('62193', '62-07@1958'),   -- Calais (Nord-Ouest et Sud-Est)
('62305', '62-03@1958');   -- canton d'Auxi-le-Château

DROP TABLE IF EXISTS t153_commune;
CREATE TEMP TABLE t153_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t153_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t153_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla <> '62160'
UNION
SELECT insee, circo FROM t153_ailleurs;

DROP TABLE IF EXISTS t153_atome;
CREATE TEMP TABLE t153_atome AS
SELECT a.atom_id, k.circo FROM t153_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES ('5200#6213', '62-06@1958'), ('5200#6214', '62-05@1958'),
                      ('1348#6258', '62-01@1958')) v(a, c);   -- Arras, fraction de 1982 (Arras-Nord et -Sud)

-- hors vie cantonale
DROP TABLE IF EXISTS t153_hors;
CREATE TEMP TABLE t153_hors (atom_id text, circo text, du date, au date);
INSERT INTO t153_hors VALUES
('2191',       '62-12@1958', '1973-09-23', '1986-11-24'),   -- Avion
('21779',      '62-12@1958', '1973-09-23', '1982-03-14'),   -- Mazingarbe
('22076',      '62-01@1958', '1973-09-23', '1985-03-10'),   -- Méricourt
('11361',      '62-04@1958', '1973-09-23', '1986-11-24'),   -- Cucq
('37825',      '62-04@1958', '1973-09-23', '1986-11-24'),   -- Le Touquet
('34088#6215', '62-07@1958', '1958-01-01', '1968-01-01'),   -- Calais
('34088#6216', '62-07@1958', '1958-01-01', '1968-01-01');   -- Calais

DROP TABLE IF EXISTS t153_pose;
CREATE TEMP TABLE t153_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t153_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t153_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t153_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p153_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t153_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t153_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t153_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t153_commune;
    IF n <> 142 + 3 AND NOT EXISTS (SELECT 1 FROM p153_trace) THEN
        RAISE EXCEPTION 'ATTENDU 145 communes (142 + 3 ailleurs, Boulogne à part), trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t153_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo;
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p153_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t153_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t153_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t153_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', '62', split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t153_unit;
INSERT INTO p153_trace (quoi, cle) SELECT 'unit', unit_id FROM t153_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t153_unit
    RETURNING unit_version_id)
INSERT INTO p153_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t153_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p153_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p153_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes du Pas-de-Calais dans un canton mais sans circonscription (attendu : Boulogne #6265 en 1986 seulement)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '62'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '62-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 153
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 154 — ancien 154_seine_maritime_circo_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e154
-- ============================================================================
-- histgis — circo_1945_1986.sql § 154 : les circonscriptions de 1958 de
--           la Seine-Maritime (ordonnance n° 58-945), Rouen et Le Havre compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=154 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=154 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=154 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 3300-3350), lu le 29 novembre
-- 2026. « Dix circonscriptions » :
--   1re  Darnétal, Rouen-II, Rouen-IV, Rouen-V
--   2e   Boos, Elbeuf, Grand-Couronne
--   3e   Rouen-I, Rouen-III, Rouen-VI, Sotteville-lès-Rouen
--   4e   Clères, Duclair, Maromme, Pavilly ;  5e Bolbec, Caudebec, [...]
--   6e   Le Havre-I, II, V, VI, Montivilliers (moins Gainneville,
--        Gonfreville-l'Orcher)
--   7e   Le Havre-III, IV ; communes de Gainneville, Gonfreville-l'Orcher
--   8e   [...] ;  9e Dieppe, Envermeu, Eu, Longueville, Offranville ;  10e [...]
-- Les cantons du Havre sont, depuis 1888, Le Havre-1 à 6 (chronologie,
-- 7 juillet 1888) ; la base nomme encore 7627-7629 « Nord, Sud, Est », mais
-- les ancres de la coupe 76351 (`cartes/coupes_ville.csv`) donnent : 1er =
-- 16833#7627, 2e #7628, 3e #7629, 4e #7630, 5e #7631, 6e #7632. Rouen :
-- 29752#7642 à #7647 = Rouen-1 à 6.
--
-- CRÉATION D'UNITÉS : 76-03@1958, 76-06@1958, 76-07@1958, absentes ; accord
-- d'Adrien du 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- LE GESTE. Règle de `113` : la circonscription du canton du 1958-12-01
-- jusqu'au 1986-11-24, posée sur la vie cantonale de chaque atome là où il
-- n'en a aucune. Communes entières des cantons de Dieppe (9e),
-- Grand-Couronne (Grand-Quevilly, 2e), Montivilliers, Sotteville et de
-- Sainte-Adresse (Le Havre-6) ; fractions de Rouen et du Havre une à une.
-- Le Havre n'a plus aucun canton en base après le 1964-01-28 (Le Havre-7,
-- décret du 28 janvier 1964) : ses six fractions de 1888 portent la
-- circonscription jusqu'en 1986, hors vie cantonale (la circonscription suit
-- les limites des cantons de 1958, que ces fractions décrivent).
-- Les seules circonscriptions de 1958 déjà en base pour ces communes
-- (Grand-Couronne, 2e) sont conformes au JO.
--
-- Réversible : `p154_trace`. Rejouable. Après `153`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p154_trace (
    quoi text NOT NULL,   -- unit | version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p154_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p154_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p154_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p154_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p154_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t154_unit;
CREATE TEMP TABLE t154_unit (unit_id text, nom text);
INSERT INTO t154_unit VALUES
('76-03@1958', 'Seine-Maritime 3e circonscription'),
('76-06@1958', 'Seine-Maritime 6e circonscription'),
('76-07@1958', 'Seine-Maritime 7e circonscription');

-- circonscription par défaut des cantons de 1958 traités ici
DROP TABLE IF EXISTS t154_canton;
CREATE TEMP TABLE t154_canton (canton_id text, circo text);
INSERT INTO t154_canton VALUES
('7614', '76-09@1958'),   -- Dieppe
('7626', '76-02@1958'),   -- Grand-Couronne
('7637', '76-06@1958'),   -- Montivilliers (reste)
('7651', '76-03@1958'),   -- Sotteville
('7632', '76-06@1958');   -- Le Havre-6 (Sainte-Adresse ; la ville par fraction)

-- communes nommées par le JO
DROP TABLE IF EXISTS t154_exception;
CREATE TEMP TABLE t154_exception (insee text, circo text);
INSERT INTO t154_exception VALUES
('76296', '76-07@1958'),   -- Gainneville
('76305', '76-07@1958');   -- Gonfreville-l'Orcher

DROP TABLE IF EXISTS t154_commune;
CREATE TEMP TABLE t154_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t154_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t154_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla NOT IN ('76351', '76540');

DROP TABLE IF EXISTS t154_atome;
CREATE TEMP TABLE t154_atome AS
SELECT a.atom_id, k.circo FROM t154_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES
  ('29752#7642', '76-03@1958'), ('29752#7643', '76-01@1958'), ('29752#7644', '76-03@1958'),
  ('29752#7645', '76-01@1958'), ('29752#7646', '76-01@1958'), ('29752#7647', '76-03@1958'),
  ('16833#7627', '76-06@1958'), ('16833#7628', '76-06@1958'), ('16833#7629', '76-07@1958'),
  ('16833#7630', '76-07@1958'), ('16833#7631', '76-06@1958'), ('16833#7632', '76-06@1958')) v(a, c);

-- hors vie cantonale : Le Havre après 1964
DROP TABLE IF EXISTS t154_hors;
CREATE TEMP TABLE t154_hors (atom_id text, circo text, du date, au date);
INSERT INTO t154_hors
SELECT a, c, DATE '1964-01-28', DATE '1986-11-24' FROM (VALUES
  ('16833#7627', '76-06@1958'), ('16833#7628', '76-06@1958'), ('16833#7629', '76-07@1958'),
  ('16833#7630', '76-07@1958'), ('16833#7631', '76-06@1958'), ('16833#7632', '76-06@1958')) v(a, c);

DROP TABLE IF EXISTS t154_pose;
CREATE TEMP TABLE t154_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t154_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t154_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t154_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p154_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t154_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t154_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t154_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t154_commune;
    IF n <> 38 AND NOT EXISTS (SELECT 1 FROM p154_trace) THEN
        RAISE EXCEPTION 'ATTENDU 38 communes (Rouen et Le Havre à part), trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t154_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo;
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p154_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t154_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t154_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t154_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', '76', split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t154_unit;
INSERT INTO p154_trace (quoi, cle) SELECT 'unit', unit_id FROM t154_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t154_unit
    RETURNING unit_version_id)
INSERT INTO p154_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t154_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p154_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p154_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la Seine-Maritime dans un canton mais sans circonscription (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '76'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '76-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 154
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 155 — ancien 155_moselle_circo_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e155
-- ============================================================================
-- histgis — circo_1945_1986.sql § 155 : les circonscriptions de 1958 de la
--           Moselle (ordonnance n° 58-945), Metz et Metz-Campagne compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=155 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=155 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=155 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 2186-2225), lu le 29 novembre
-- 2026. « Huit circonscriptions » :
--   1re  Ars, Metz-I, Metz-II, Metz-Campagne (partie située sur la rive
--        gauche de la Moselle)
--   2e   Metz-III, Metz-Campagne (partie située sur la rive droite de la
--        Moselle), Pange, Verny, Vigy
--   3e   Fontoy, Hayange, Moyeuvre-Grande ;  4e Cattenom, Metzervisse,
--        Sierck-les-Bains, Thionville ;  5e Boulay, Bouzonville, Faulquemont,
--        Saint-Avold ;  6e Forbach, Grostenquin, Sarralbe ;  7e Bitche,
--        Rohrbach, Sarreguemines, Volmunster ;  8e Albestroff, Château-Salins,
--        Delme, Dieuze, Fénétrange, Lorquin, Phalsbourg, Réchicourt, Sarrebourg,
--        Vic-sur-Seille
-- « Ars » est l'unité 5713 (Gorze en base), déjà en 1re. Toutes les
-- circonscriptions en base sont conformes au JO SAUF Metz-III, que la lecture
-- de l'atlas (« Metz-Ville », 1re) mettait en 1re : ses rattachements
-- (fractions #5719 de Metz, 1958-1973) passent en 2e.
--
-- METZ-CAMPAGNE, LES DEUX RIVES. Le JO ne nomme pas les communes. Aucune
-- source du disque ne les range ; la couche BD TOPO de Metz (`mz_eau`) ne
-- couvre pas le nord du canton et la Moselle y a plusieurs bras. Répartition
-- GÉOGRAPHIQUE (à confirmer par Gaudillère) :
--   rive droite (2e) : Montigny-lès-Metz et Augny (entre Moselle et Seille),
--     La Maxe, Hauconcourt, Saint-Julien-lès-Metz, Chieulles, Vantoux, Vany,
--     Mey, Borny, Vallières ;
--   rive gauche (1re) : les 26 autres (Woippy, Maizières, Hagondange,
--     Talange, Amnéville, Rombas, le Ban-Saint-Martin, Longeville, Moulins,
--     Scy-Chazelles, Plappeville, Lorry, Saulny, Amanvillers, Saint-Privat...).
--
-- LE GESTE. Règle de `113` : la circonscription du canton du 1958-12-01
-- jusqu'au 1986-11-24, posée sur la vie cantonale de chaque atome là où il
-- n'en a aucune ; Metz par fraction de canton (#5717, #5718 en 1re, #5719 en
-- 2e : après 1973 ces fractions sont celles des cantons de 1973, à défaut de
-- la coupe de 1958). Communes fusionnées de 1970-1973 et fractions de
-- Thionville, Forbach, Saint-Avold : la circonscription de leur canton. La
-- fraction de Racrange rattachée à Château-Salins de 1968 à 1973 (#5706, 8e
-- en base, comme son canton) n'est pas touchée.
-- Hors vie cantonale, sur l'atome (cantons de 1973 absents en base) :
-- Saint-Avold 1973-1985, Desseling, Roncourt, Vergaville après 1973,
-- Vergaville 1958-1968. Forbach, chef-lieu de canton, n'avait aucun canton
-- en base de 1955 à 1985 (passe `c54`) : il est remis dans le sien (5712) et
-- reçoit la 6e. Aucune unité créée.
--
-- Réversible : `p155_trace`. Rejouable. Après `154`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p155_trace (
    quoi   text NOT NULL,   -- membership | reclasse
    cle    text NOT NULL,
    ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p155_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p155_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p155_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p155_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t155_canton;
CREATE TEMP TABLE t155_canton (canton_id text, circo text);
INSERT INTO t155_canton VALUES
('5713','57-01@1958'), ('5720','57-01@1958'),
('5723','57-02@1958'), ('5733','57-02@1958'), ('5735','57-02@1958'),
('5711','57-03@1958'), ('5715','57-03@1958'), ('5722','57-03@1958'),
('5705','57-04@1958'), ('5721','57-04@1958'), ('5731','57-04@1958'), ('5732','57-04@1958'),
('5703','57-05@1958'), ('5704','57-05@1958'), ('5709','57-05@1958'), ('5727','57-05@1958'),
('5712','57-06@1958'), ('5714','57-06@1958'), ('5728','57-06@1958'),
('5702','57-07@1958'), ('5726','57-07@1958'), ('5730','57-07@1958'), ('5736','57-07@1958'),
('5701','57-08@1958'), ('5706','57-08@1958'), ('5707','57-08@1958'), ('5708','57-08@1958'),
('5710','57-08@1958'), ('5716','57-08@1958'), ('5724','57-08@1958'), ('5725','57-08@1958'),
('5729','57-08@1958'), ('5734','57-08@1958');

-- Metz-Campagne, rive droite
DROP TABLE IF EXISTS t155_exception;
CREATE TEMP TABLE t155_exception (insee text, circo text);
INSERT INTO t155_exception VALUES
('57480','57-02@1958'), ('57039','57-02@1958'), ('57452','57-02@1958'), ('57303','57-02@1958'),
('57616','57-02@1958'), ('57142','57-02@1958'), ('57693','57-02@1958'), ('57694','57-02@1958'),
('57467','57-02@1958'), ('57094','57-02@1958'), ('57688','57-02@1958');

DROP TABLE IF EXISTS t155_commune;
CREATE TEMP TABLE t155_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t155_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t155_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla <> '57463';

DROP TABLE IF EXISTS t155_atome;
CREATE TEMP TABLE t155_atome AS
SELECT a.atom_id, k.circo FROM t155_commune k JOIN atom a ON a.insee_geofla = k.insee
WHERE  a.atom_id <> '28536#5706'   -- Racrange, fraction à Château-Salins 1968-1973, 8e en base
UNION ALL
SELECT * FROM (VALUES
  ('22347#5717','57-01@1958'), ('22347#5718','57-01@1958'), ('22347#5719','57-02@1958'),
  ('11767#5717','57-01@1958'), ('11767#5718','57-01@1958'), ('11767#5719','57-02@1958'),
  ('14339#5712','57-06@1958'), ('14339#5751','57-06@1958')) v(a, c);   -- Forbach, fractions de 1985

-- Metz-III : reclassement
DROP TABLE IF EXISTS t155_reclasse;
CREATE TEMP TABLE t155_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, '57-02@1958'::text AS neuf
FROM   membership m
WHERE  m.atom_id IN ('22347#5719', '11767#5719') AND m.niveau = 'circo' AND m.unit_id = '57-01@1958';

DROP TABLE IF EXISTS t155_hors;
CREATE TEMP TABLE t155_hors (atom_id text, circo text, du date, au date);
INSERT INTO t155_hors VALUES
('14339', '57-06@1958', '1958-01-01', '1985-03-10'),   -- Forbach (canton posé ci-dessous)
('30616', '57-05@1958', '1973-09-23', '1985-03-10'),   -- Saint-Avold
('11743', '57-08@1958', '1973-09-23', '1986-11-24'),   -- Desseling (Réchicourt)
('29566', '57-01@1958', '1973-09-23', '1986-11-24'),   -- Roncourt (Metz-Campagne, rive gauche)
('39392', '57-08@1958', '1958-01-01', '1968-01-01'),   -- Vergaville (Dieuze)
('39392', '57-08@1958', '1973-09-23', '1986-11-24');

-- Forbach, chef-lieu de son canton, sans canton en base de 1955 à 1985
DROP TABLE IF EXISTS t155_canton_pose;
CREATE TEMP TABLE t155_canton_pose AS
SELECT '14339'::text AS atom_id, '5712'::text AS unit_id, r AS periode
FROM   unnest(datemultirange(daterange(DATE '1955-01-01', DATE '1985-03-10'))
              - coalesce((SELECT range_agg(periode) FROM membership
                           WHERE atom_id = '14339' AND niveau = 'canton'), '{}'::datemultirange)) r;

DROP TABLE IF EXISTS t155_pose;
CREATE TEMP TABLE t155_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t155_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t155_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t155_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t155_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t155_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t155_reclasse;
    IF n <> 2 AND NOT EXISTS (SELECT 1 FROM p155_trace) THEN
        RAISE EXCEPTION 'ATTENDU 2 rattachements de Metz-III en 1re, trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t155_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo
       AND m.membership_id NOT IN (SELECT membership_id FROM t155_reclasse);
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier, ou déjà porté
    -- dans la MÊME circonscription (19 décembre 2026 : après un rebuild, `79`
    -- donne à Desseling, 11743, le canton 5710 dès 1985, et `113` la met
    -- alors lui-même en 57-08@1958 jusqu'en 1986 ; la chaîne s'arrêtait ici).
    -- Refusé : une autre circonscription sur l'intervalle, ou un reste que ni
    -- la base ni ce fichier ne couvrent.
    IF NOT EXISTS (SELECT 1 FROM p155_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t155_hors h
         WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = h.atom_id AND m.niveau = 'circo'
                          AND m.unit_id <> h.circo AND m.periode && daterange(h.du, h.au)
                          AND m.membership_id NOT IN (SELECT membership_id FROM t155_reclasse))
            OR NOT isempty(range_merge(
                   datemultirange(daterange(h.du, h.au))
                   - coalesce((SELECT range_agg(m.periode) FROM membership m
                                WHERE m.atom_id = h.atom_id AND m.niveau = 'circo'
                                  AND m.unit_id = h.circo), '{}'::datemultirange)
                   - coalesce((SELECT range_agg(p.periode) FROM t155_pose p
                                WHERE p.atom_id = h.atom_id AND p.circo = h.circo), '{}'::datemultirange)));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS circo, '' AS base, count(*) AS atomes, 0 AS periodes FROM t155_reclasse
UNION ALL
SELECT 'canton 5712', 'Forbach', 1, count(*) FROM t155_canton_pose WHERE NOT isempty(periode)
UNION ALL
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t155_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO p155_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t155_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t155_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t155_canton_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p155_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t155_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p155_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p155_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de la Moselle dans un canton mais sans circonscription (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '57'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '57-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 155
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 156 — ancien 156_circo_1958_nantes_mulhouse_belfort_marseille.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e156
-- ============================================================================
-- histgis — circo_1945_1986.sql § 156 : Loire-
--           Atlantique, Haut-Rhin, Territoire de Belfort, Bouches-du-Rhône
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=156 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=156 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=156 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 :
--   Loire-Atlantique (l. 1833) : 1re Nantes-I, II, III ; 2e Nantes-V, VI, VII ;
--     3e Bouaye, Nantes-IV, Vertou.
--   Haut-Rhin (l. 2719) : 1re Andolsheim, Colmar, [...] ; 4e « Mulhouse-Sud,
--     Mulhouse-Nord (moins communes rurales) » ; 5e « Habsheim, Huningue,
--     Sierentz, Mulhouse-Nord » (les communes rurales ; l'OCR répète « moins »).
--   Territoire de Belfort (l. 3880) : 1re « Belfort, moins les communes de
--     Bavilliers, Cravanche, Essert, Salbert » ; 2e Delle, Fontaine,
--     Giromagny, Rougemont-le-Château et ces quatre communes.
--   Bouches-du-Rhône (l. 822) : Marseille découpée par arrondissements
--     municipaux et bureaux de vote ; « commune d'Allauch » avec Aubagne et La
--     Ciotat (6e en base), « commune de Plan-de-Cuques » avec Roquevaire
--     (8e), Saintes-Maries-de-la-Mer avec Arles (11e).
--
-- CRÉATION D'UNITÉS : 44-01, 44-02, 68-04, 90-01@1958 ; accord d'Adrien du
-- 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- HAUT-RHIN. La base applique dès le 1958-04-20 la réforme des cantons de
-- Colmar et de Mulhouse (Colmar-Sud 6828, Mulhouse-Est 6829, -Ouest 6830,
-- Wittenheim 6827, sous des identifiants qui furent ceux des cantons du
-- Territoire avant 1871) ; l'ordonnance d'octobre parle encore des anciens
-- cantons. On pose donc par commune : Colmar et Sainte-Croix-en-Plaine
-- (ancien canton de Colmar) en 1re ; Mulhouse entière en 4e (Mulhouse-Sud
-- et la ville de Mulhouse-Nord) ; Kingersheim, Lutterbach, Pfastatt,
-- Reiningue, Richwiller, Wittenheim (communes rurales de Mulhouse-Nord) en
-- 5e. Les huit communes rurales de Mulhouse-Sud (Brunstatt, Bruebach,
-- Didenheim, Flaxlanden, Galfingue, Heimsbrunn, Morschwiller-le-Bas,
-- Zillisheim), que la lecture de l'atlas mettait en 5e, passent en 4e.
--
-- LE GESTE. Règle de `113` sur la vie cantonale de chaque atome, là où il n'a
-- aucune circonscription ; Nantes par fraction de canton (24557#4420 à
-- #4426). Marseille (fractions de canton, sans arrondissements en base)
-- n'est pas posée : il faut d'abord les arrondissements et les bureaux.
--
-- Réversible : `p156_trace`. Rejouable. Après `155`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p156_trace (
    quoi   text NOT NULL,   -- unit | version | membership | reclasse
    cle    text NOT NULL,
    ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p156_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p156_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p156_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p156_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p156_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p156_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t156_unit;
CREATE TEMP TABLE t156_unit (unit_id text, dep text, nom text);
INSERT INTO t156_unit VALUES
('44-01@1958', '44', 'Loire-Atlantique 1re circonscription'),
('44-02@1958', '44', 'Loire-Atlantique 2e circonscription'),
('68-04@1958', '68', 'Haut-Rhin 4e circonscription'),
('90-01@1958', '90', 'Territoire de Belfort 1re circonscription');

DROP TABLE IF EXISTS t156_commune;
CREATE TEMP TABLE t156_commune (insee text, circo text);
INSERT INTO t156_commune VALUES
('44190','44-03@1958'), ('44143','44-03@1958'),                       -- Saint-Sébastien (Nantes-IV), Rezé (Bouaye)
('44074','44-02@1958'), ('44162','44-02@1958'),                       -- Indre, Saint-Herblain (Nantes-VII)
('68066','68-01@1958'), ('68295','68-01@1958'),                       -- Colmar, Sainte-Croix-en-Plaine
('68224','68-04@1958'),                                               -- Mulhouse
('68055','68-04@1958'), ('68056','68-04@1958'), ('68070','68-04@1958'), ('68093','68-04@1958'),
('68101','68-04@1958'), ('68129','68-04@1958'), ('68218','68-04@1958'), ('68384','68-04@1958'),  -- rurales de Mulhouse-Sud
('68166','68-05@1958'), ('68195','68-05@1958'), ('68256','68-05@1958'), ('68267','68-05@1958'),
('68270','68-05@1958'), ('68376','68-05@1958'),                       -- rurales de Mulhouse-Nord
('90008','90-02@1958'), ('90029','90-02@1958'), ('90039','90-02@1958'), ('90092','90-02@1958'),  -- Bavilliers, Cravanche, Essert, Salbert
('13002','13-06@1958'), ('13075','13-08@1958'), ('13096','13-11@1958');  -- Allauch, Plan-de-Cuques, Saintes-Maries

-- le reste du canton de Belfort (au 1958-12-01) en 1re
INSERT INTO t156_commune
SELECT DISTINCT a.insee_geofla, '90-01@1958' FROM membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '9001' AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
  AND  a.insee_geofla NOT IN ('90008', '90029', '90039', '90092');

DROP TABLE IF EXISTS t156_atome;
CREATE TEMP TABLE t156_atome AS
SELECT a.atom_id, k.circo FROM t156_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES
  ('24557#4420','44-01@1958'), ('24557#4421','44-01@1958'), ('24557#4422','44-01@1958'),
  ('24557#4423','44-03@1958'),
  ('24557#4424','44-02@1958'), ('24557#4425','44-02@1958'), ('24557#4426','44-02@1958')) v(a, c);

-- Mulhouse-Sud rural : 5e en base, 4e au JO
DROP TABLE IF EXISTS t156_reclasse;
CREATE TEMP TABLE t156_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, '68-04@1958'::text AS neuf
FROM   membership m JOIN atom a USING (atom_id)
WHERE  a.insee_geofla IN ('68055','68056','68070','68093','68101','68129','68218','68384')
  AND  m.niveau = 'circo' AND m.unit_id = '68-05@1958'
UNION
-- Et ce que `137` a deviné contre le JO (19 décembre 2026). `137` comble les
-- trous de circonscription d'après le canton ; après un rebuild, `79` fait
-- commencer Mulhouse-Sud (12088#6817) au 1982-03-14, et `137` la met en
-- 68-05@1958 de 1982 à 1986, que le JO dément (Mulhouse entière en 4e) : la
-- chaîne s'arrêtait ici (« CIRCONSCRIPTION CONTRAIRE AU JO »). Seules les
-- lignes que `p137_trace` dit posées par `137` sont reclassées ; toute autre
-- contradiction reste refusée.
SELECT m.membership_id, m.atom_id, m.unit_id, x.circo
FROM   t156_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange('1958-01-01', '1986-11-24') AND m.unit_id <> x.circo
WHERE  EXISTS (SELECT 1 FROM p137_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);

DROP TABLE IF EXISTS t156_hors;
CREATE TEMP TABLE t156_hors (atom_id text, circo text, du date, au date);

DROP TABLE IF EXISTS t156_canton_pose;
CREATE TEMP TABLE t156_canton_pose (atom_id text, unit_id text, periode daterange);

DROP TABLE IF EXISTS t156_pose;
CREATE TEMP TABLE t156_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t156_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t156_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t156_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t156_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p156_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(k.insee) INTO n, ex FROM t156_commune k
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = k.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE INTROUVABLE : %', ex; END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t156_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo
       AND m.membership_id NOT IN (SELECT membership_id FROM t156_reclasse);
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p156_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t156_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t156_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'reclasse' AS circo, '' AS base, count(*) AS atomes, 0 AS periodes FROM t156_reclasse
UNION ALL
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t156_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t156_unit;
INSERT INTO p156_trace (quoi, cle) SELECT 'unit', unit_id FROM t156_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t156_unit
    RETURNING unit_version_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
INSERT INTO p156_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t156_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t156_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t156_canton_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t156_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p156_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p156_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes de 44, 68, 90 dans un canton mais sans circonscription (attendu : rien avant 1973)'
SELECT d.jour, u.dep, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep IN ('44', '68', '90')
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 2, 3;
\echo '=== Recette : communes par circonscription au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id ~ '^(44|68|90)-' AND c.unit_id LIKE '%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 156
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 158 — ancien 158_circo_1958_restes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e158
-- ============================================================================
-- histgis — circo_1945_1986.sql § 158 : les derniers atomes à canton sans
--           circonscription de 1958 lisibles dans l'ordonnance 58-945
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=158 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=158 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=158 -f sql/circo_1945_1986.sql
--
-- LA SOURCE. Tableau de l'ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 :
--   Saône-et-Loire (l. 2870) : 3e « Autun, Couches-les-Mines, le Creusot,
--     [...] » ; 5e « Buxy, Chagny, [...] Montceau-les-Mines, [...] ».
--     LECTURE FAUSSE pour Montceau (7 décembre 2026) : cette liste est la 4e,
--     les titres « 4e » et « 5* » de l'OCR précèdent les deux listes. `172`
--     reclasse Montceau et Saint-Vallier en 71-04@1958.
--   Tarn (l. 3604) : 1re « Alban, Albi, Carmaux, [...] ».
--   Corse (l. 1097) : 2e « Bastia-I, Bastia-II, Borgo, [...] ».
--   Rhône (l. 2735) : 7e « Limonest, Neuville-sur-Saône, Saint-Genis-Laval ;
--     commune de Tassin-la-Demi-Lune » ; 8e « [...] Vaugneray (moins commune
--     de Tassin-la-Demi-Lune) ».
--   Isère : Saint-Vérand, rattaché par la passe `c54` au canton de Meylan
--     (3850, qui n'existe pas en 1954), est du canton de Saint-Marcellin (3830)
--     avant 1954 et après 1973 : son canton est corrigé, et il reçoit la
--     circonscription de Saint-Marcellin (38-04@1958, puis 38-04@1973).
--
--   Finistère (l. 1330) : 2e « Brest-I, Brest-II, Brest-III » ; Savoie
--     (l. 2941) : 1re « Aix-les-Bains, [...] » ; Haute-Savoie (l. 2960) :
--     1re « [...] Annecy-Nord, Annecy-Sud, [...] ». Brest, Aix-les-Bains,
--     Annecy et Champforgeuil (canton de Chalon-Nord, 5e) n'ont aucun canton
--     en base pendant une partie de la période (passe `c54`) : la ville
--     entière est dans une seule circonscription, posée sur tous ses atomes
--     et sur l'atome entier jusqu'au premier canton de la commune.
--
-- LE GESTE. Pose sur la vie cantonale de chaque atome, dans la version de
-- l'unité, là où il n'a aucune circonscription. Aucune unité créée.
--
-- Réversible : `p158_trace`. Rejouable. Après `157`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p158_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p158_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p158_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p158_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p158_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Saint-Vérand : canton
DROP TABLE IF EXISTS t158_reclasse;
CREATE TEMP TABLE t158_reclasse AS
SELECT membership_id, unit_id AS ancien, '3830'::text AS neuf FROM membership
WHERE  atom_id = '34913' AND niveau = 'canton' AND unit_id = '3850' AND valid_to <= DATE '1973-09-23';

-- atomes des cantons au 1965-01-01 et leur circonscription
DROP TABLE IF EXISTS t158_atome;
CREATE TEMP TABLE t158_atome AS
SELECT DISTINCT m.atom_id, CASE WHEN a.insee_geofla = '69244' THEN '69-07@1958' ELSE c.circo END AS circo
FROM   (VALUES ('7114', '71-03@1958'), ('7131', '71-05@1958'), ('8102', '81-01@1958'),
               ('2003', '20-02@1958'), ('2004', '20-02@1958'), ('6931', '69-08@1958')) c(canton, circo)
JOIN   membership m ON m.unit_id = c.canton AND m.niveau = 'canton' AND m.periode @> DATE '1965-01-01'
JOIN   atom a ON a.atom_id = m.atom_id
UNION
SELECT '34913', '38-04@1958'
UNION
SELECT '34913', '38-04@1973'
UNION
-- villes entières dans une seule circonscription, sans canton en base sur une
-- partie de 1958-1986 (passe `c54`) : tous leurs atomes
SELECT a.atom_id, v.circo
FROM   (VALUES ('29019', '29-02@1958'),    -- Brest (Brest-I, II, III : 2e)
               ('73008', '73-01@1958'),    -- Aix-les-Bains (1re)
               ('74010', '74-01@1958'),    -- Annecy (Annecy-Nord, -Sud : 1re)
               ('71081', '71-05@1958')) v(insee, circo)   -- Champforgeuil (canton de Chalon-Nord, 5e)
JOIN   atom a ON a.insee_geofla = v.insee;

-- et l'atome entier hors vie cantonale, jusqu'au premier canton de la commune
DROP TABLE IF EXISTS t158_hors;
CREATE TEMP TABLE t158_hors (atom_id text, circo text, du date, au date);
INSERT INTO t158_hors VALUES
('5761',  '29-02@1958', '1958-01-01', '1968-01-01'),
('319',   '73-01@1958', '1958-01-01', '1985-03-10'),
('891',   '74-01@1958', '1958-01-01', '1973-09-23'),
('7932',  '71-05@1958', '1958-01-01', '1973-09-23');

DROP TABLE IF EXISTS t158_pose;
CREATE TEMP TABLE t158_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t158_atome x
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = x.circo,
       unnest( (coalesce((SELECT range_agg(c.periode) FROM membership c
                           WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
                + CASE WHEN x.atom_id = '34913' THEN datemultirange(daterange(DATE '1954-01-01', DATE '1998-03-15'))
                       ELSE '{}'::datemultirange END)
             * v.v * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, r
FROM   t158_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t158_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
      JOIN unit u ON u.unit_id = m.unit_id AND u.segment_depuis = split_part(x.circo, '@', 2)::int
     WHERE m.unit_id <> x.circo AND m.periode && daterange('1958-01-01', '1986-11-24');
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'canton 3850 -> 3830' AS geste, count(*) FROM t158_reclasse
UNION ALL
SELECT circo, count(*) FROM t158_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
INSERT INTO p158_trace (quoi, cle, ancien) SELECT 'reclasse', membership_id::text, ancien FROM t158_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t158_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t158_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p158_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p158_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription au 1965-01-01 (attendu : Marseille, Paris)'
SELECT u.dep, count(*) FROM membership m JOIN unit u USING (unit_id)
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1965-01-01'
  AND  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1965-01-01')
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 158
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 159 — ancien 159_circo_comble_par_commune.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e159
-- ============================================================================
-- histgis — circo_1945_1986.sql § 159 : les atomes à canton sans
--           circonscription de 1958 à 1986, comblés par la circonscription
--           UNIQUE que leur commune porte déjà dans le même régime
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=159 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=159 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=159 -f sql/circo_1945_1986.sql
--
-- LE CONSTAT (29 novembre 2026, après `149`-`158`). Dans presque tous les
-- départements, quelques atomes ont un canton mais pas de circonscription
-- entre 1958 et 1986 : fractions de ville créées par les cantons de 1968,
-- 1973, 1982 ou 1985 (Nantes, Saint-Nazaire, Belfort, Cholet, Montauban,
-- Albi...), communes fusionnées dont l'atome garde un canton, communes
-- passées dans un canton créé après 1958. Les poses de `113`, `137`, `149`
-- suivaient le canton ; ces cantons-là n'avaient pas de circonscription.
--
-- LA RÈGLE (celle de `113` : une commune garde la circonscription de 1958
-- jusqu'au régime suivant, quel que soit son canton). Un RÉGIME est la
-- période de version d'une unité circo des segments 1958 à 1985
-- ([1958-01-01, 1986-11-24) le plus souvent ; [1958, 1973) puis [1973, 1986)
-- dans l'Isère et le Rhône ; la Corse...). Pour chaque commune et chaque
-- régime, on rassemble les unités de ce régime que portent ses atomes. S'il
-- y en a UNE seule, chaque atome de la commune la reçoit sur sa vie
-- cantonale dans le régime, là où il n'a aucune circonscription. S'il y en a
-- plusieurs (ville partagée : Paris, Marseille, Nantes, Toulouse...), rien
-- n'est posé : la coupe de 1958 n'est pas dans l'atome. S'il n'y en a aucune,
-- rien non plus (Senneville-sur-Fécamp, quartiers coupés de Paris).
-- Rien n'est reclassé ; aucune unité créée.
--
-- Réversible : `p159_trace`. Rejouable. Après `158`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p159_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p159_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p159_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p159_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- unités circo des régimes 1958-1985 et leur période de version
DROP TABLE IF EXISTS t159_regime;
CREATE TEMP TABLE t159_regime AS
SELECT u.unit_id, range_agg(v.periode) AS regime
FROM   unit u JOIN unit_version v USING (unit_id)
WHERE  u.niveau = 'circo' AND u.segment_depuis BETWEEN 1958 AND 1985
GROUP  BY 1;
ALTER TABLE t159_regime ADD COLUMN r daterange;
UPDATE t159_regime SET r = daterange(lower(regime), upper(regime));

-- par commune et par régime, les unités portées
DROP TABLE IF EXISTS t159_cand;
CREATE TEMP TABLE t159_cand AS
SELECT a.insee_geofla AS insee, g.r, array_agg(DISTINCT g.unit_id) AS unites
FROM   membership m JOIN atom a USING (atom_id) JOIN t159_regime g ON g.unit_id = m.unit_id
WHERE  m.niveau = 'circo' AND a.insee_geofla IS NOT NULL
GROUP  BY 1, 2;

DROP TABLE IF EXISTS t159_pose;
CREATE TEMP TABLE t159_pose AS
SELECT a.atom_id, k.insee, k.unites[1] AS circo, x AS periode
FROM   t159_cand k
JOIN   atom a ON a.insee_geofla = k.insee,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = a.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(k.r)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = a.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) x
WHERE  cardinality(k.unites) = 1;

DO $$
DECLARE n int; ex text;
BEGIN
    -- un atome, une période : une seule pose (les régimes ne se chevauchent pas)
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t159_pose p JOIN t159_pose q
        ON q.atom_id = p.atom_id AND q.periode && p.periode AND q.circo <> p.circo;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX POSES CONCURRENTES : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait, par département'
SELECT left(insee, 2) AS dep, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t159_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t159_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p159_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p159_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription, par date et département (le reste)'
SELECT d.jour, u.dep, count(*) AS atomes
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2 ORDER BY 2, 1;

\endif
-- fin du § 159
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 160 — ancien 160_circo_comble_par_canton_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e160
-- ============================================================================
-- histgis — circo_1945_1986.sql § 160 : fractions de ville d'avant
--           1973 sans circonscription, comblées par la circonscription unique
--           de leur canton de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=160 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=160 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=160 -f sql/circo_1945_1986.sql
--
-- LE CONSTAT. Après `159`, des fractions de ville créées en 1968 (nouvel
-- identifiant cassini, Nantes 12140#4421...) restent sans circonscription
-- jusqu'en 1973 : leur commune est partagée entre plusieurs circonscriptions,
-- `159` ne pose rien. Mais de 1968 à 1973 ces villes gardent leurs cantons de
-- 1958 : la fraction rattachée au canton C est dans la circonscription de C.
--
-- LA RÈGLE. Pour un atome à canton C sans circonscription avant le
-- 1973-09-23 (cantons de 1973), si C existait au 1958-12-01 et que ses atomes
-- d'alors ne portent qu'UNE circonscription des régimes 1958-1985, l'atome la
-- reçoit sur ces périodes, dans la version de l'unité. Rien après 1973.
--
-- Réversible : `p160_trace`. Rejouable. Après `159`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p160_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p160_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p160_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p160_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t160_canton;
CREATE TEMP TABLE t160_canton AS
SELECT m.unit_id AS canton, (array_agg(DISTINCT c.unit_id))[1] AS circo
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
JOIN   unit u ON u.unit_id = c.unit_id AND u.segment_depuis BETWEEN 1958 AND 1985
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
GROUP  BY 1 HAVING count(DISTINCT c.unit_id) = 1;

DROP TABLE IF EXISTS t160_pose;
CREATE TEMP TABLE t160_pose AS
SELECT m.atom_id, a.insee_geofla AS insee, k.circo, r AS periode
FROM   membership m
JOIN   atom a USING (atom_id)
JOIN   t160_canton k ON k.canton = m.unit_id
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = k.circo,
       unnest( datemultirange(m.periode) * v.v
             * datemultirange(daterange(DATE '1958-01-01', DATE '1973-09-23'))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = m.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
WHERE  m.niveau = 'canton' AND m.periode && daterange(DATE '1958-01-01', DATE '1973-09-23');

DO $$
DECLARE n int; ex text;
BEGIN
    -- un atome, une période : une seule pose (les régimes ne se chevauchent pas)
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t160_pose p JOIN t160_pose q
        ON q.atom_id = p.atom_id AND q.periode && p.periode AND q.circo <> p.circo;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX POSES CONCURRENTES : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait, par département'
SELECT left(insee, 2) AS dep, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t160_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t160_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p160_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p160_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription, par date et département (le reste)'
SELECT d.jour, u.dep, count(*) AS atomes
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2 ORDER BY 2, 1;

\endif
-- fin du § 160
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 161 — ancien 161_circo_isere_rhone_1973_corse_1978.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e161
-- ============================================================================
-- histgis — circo_1945_1986.sql § 161 : l'Isère et le Rhône de
--           1973 à 1986 (loi n° 72-522), la Corse de 1978 à 1986 (loi de 1975)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=161 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=161 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=161 -f sql/circo_1945_1986.sql
--
-- LES SOURCES (téléchargées et lues le 29 novembre 2026 ; scans sans texte,
-- OCR tesseract gardé dans `circo/`) :
--   loi n° 72-522 du 29 juin 1972, texte définitif adopté par le Sénat le
--     15 juin 1972 (n° 107, `circo/loi_72_522_ocr.txt`), en vigueur « lors
--     des prochaines élections législatives » (1973). Tableau rectificatif :
--     Isère 5e « Bourgoin-Jallieu, Heyrieux, La Verpillière, Vienne-Nord,
--       Vienne-Sud (moins les communes autres que Vienne) » ; 6e « Beaurepaire,
--       La Côte-Saint-André, Roussillon, Roybon, Saint-Étienne-de-Saint-Geoirs,
--       Saint-Jean-de-Bournay, Vienne-Sud (communes autres que Vienne) » ; 7e
--       « Crémieu, Le Grand-Lemps, Morestel, Pont-de-Beauvoisin, Pont-de-Chéruy,
--       Saint-Geoire-en-Valdaine, La Tour-du-Pin, Virieu ». Les 1re à 4e ne
--       sont pas modifiées : celles de 1958.
--     Rhône 6e « Commune de Villeurbanne » ; 7e « Limonest, Neuville-sur-Saône,
--       Rillieux » ; 8e « L'Arbresle, Condrieu, Givors, Mornant, Saint-
--       Symphorien-sur-Coise, Vaugneray (moins les communes de Tassin-la-Demi-
--       Lune et Francheville) » ; 11e « Canton de Saint-Symphorien-d'Ozon,
--       communes de Saint-Fons, Vénissieux » ; 12e « Canton de Saint-Genis-
--       Laval ; commune de Tassin-la-Demi-Lune, commune de Francheville » ; 13e
--       « Canton de Meyzieux, communes de Bron, Vaulx-en-Velin ». Les 1re à 5e
--       (Lyon), 9e et 10e : celles de 1958.
--   loi de 1975, texte définitif adopté par le Sénat le 30 avril 1975 (n° 104,
--     `circo/loi_1975_corse_ocr.txt`), en vigueur aux élections générales
--     suivantes (1978). Corse-du-Sud 1re « Ajaccio[-I à V], Bastelica,
--     Celavo-Mezzana, Cruzini-Cinarca, les Deux-Sevi, les Deux-Sorru, Santa-
--     Maria-Siché, Zicavo » ; 2e « Bonifacio, Figari, Levie, Olmeto, Petreto-
--     Bicchisano, Porto-Vecchio, Sartène, Tallano-Scopamène ». Haute-Corse 1re
--     « Alto-di-Casaconi, Bastia[-I à V], Borgo, Campoloro-di-Moriani,
--     Capobianco, la Conca-d'Oro, Fiumalto-d'Ampugnani, le Haut-Nebbio, Sagro-
--     di-Santa-Giulia, San-Martino-di-Lota, Vescovato » ; 2e « Belgodère,
--     Bustanico, Calenzana, Calvi, Castifao-Morosaglia, Corte, Ghisoni,
--     L'Île-Rousse, Moïta-Verde, Niolu-Omessa, Orezza-Alesani, Prunelli-di-
--     Fiumorbo, Venaco, Vezzani ».
--
-- CRÉATION D'UNITÉS : 38-02@1973, 69-01 à 69-06@1973 (version [1973-01-01,
-- 1986-11-24)), 2A-02@1978 ([1978-01-01, 1986-11-24)) ; accord d'Adrien du
-- 29 novembre 2026.
--
-- LE GESTE. Les cantons sont ceux du 1972-06-29 (Isère, Rhône) et du
-- 1978-06-01 (Corse). Par commune : la circonscription du texte ; dans
-- l'Isère, hors des cantons cités, la circonscription de 1958 de la commune
-- (1re à 4e). Grenoble et Lyon, partagées, par fraction de canton (1958 :
-- Grenoble-Est 1re, Grenoble-Sud 2e, Grenoble-Nord 4e ; Lyon-12 1re, Lyon-2
-- et 6 2e, Lyon-3 et 4 3e, Lyon-7, 8, 11 4e, Lyon-9 5e), sur tout le régime
-- comme à Metz (`155`) : après le 1973-09-23 ces fractions sont celles des
-- cantons de 1973, à défaut de la coupe de 1958. La base mettait toutes les
-- fractions de Grenoble en 38-05@1973, ce que la loi exclut (la 5e ne
-- contient pas Grenoble) ; celles des cantons créés en 1973 (#3848, #3849,
-- #3857) restent ainsi, à recouper. Les rattachements du régime (unités @1973,
-- @1978) qui contredisent le texte sont reportés ; ailleurs on pose sur la
-- vie cantonale, là où il n'y a rien. Ajaccio, Bastia (1973-1982), le
-- canton de Prunelli (N2B366) et la commune 38158 (Grenoble-Sud, sans canton
-- de 1955 à 1985, passe `c54`) sont posés aussi sur l'atome entier, hors vie
-- cantonale.
--
-- Réversible : `p161_trace`. Rejouable. Après `160`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p161_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p161_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p161_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p161_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p161_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p161_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p161_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t161_unit;
CREATE TEMP TABLE t161_unit (unit_id text, dep text, nom text, du date);
INSERT INTO t161_unit VALUES
('38-02@1973', '38', 'Isère 2e circonscription', '1973-01-01'),
('69-01@1973', '69', 'Rhône 1re circonscription', '1973-01-01'),
('69-02@1973', '69', 'Rhône 2e circonscription', '1973-01-01'),
('69-03@1973', '69', 'Rhône 3e circonscription', '1973-01-01'),
('69-04@1973', '69', 'Rhône 4e circonscription', '1973-01-01'),
('69-05@1973', '69', 'Rhône 5e circonscription', '1973-01-01'),
('69-06@1973', '69', 'Rhône 6e circonscription', '1973-01-01'),
('2A-02@1978', '2A', 'Corse-du-Sud 2e circonscription', '1978-01-01');

-- canton cité -> circonscription
DROP TABLE IF EXISTS t161_canton;
CREATE TEMP TABLE t161_canton (canton text, circo text, jour date);
INSERT INTO t161_canton
SELECT c, k, DATE '1972-06-29' FROM (VALUES
 ('3804','38-05@1973'), ('3815','38-05@1973'), ('3837','38-05@1973'), ('3838','38-05@1973'),
 ('3802','38-06@1973'), ('3807','38-06@1973'), ('3824','38-06@1973'), ('3825','38-06@1973'),
 ('3826','38-06@1973'), ('3828','38-06@1973'), ('3839','38-06@1973'),
 ('3808','38-07@1973'), ('3811','38-07@1973'), ('3819','38-07@1973'), ('3821','38-07@1973'),
 ('3846','38-07@1973'), ('3827','38-07@1973'), ('3833','38-07@1973'), ('3843','38-07@1973'),
 ('6933','69-06@1973'), ('6934','69-06@1973'),
 ('6910','69-07@1973'), ('6925','69-07@1973'), ('6939','69-07@1973'),
 ('6903','69-08@1973'), ('6907','69-08@1973'), ('6908','69-08@1973'), ('6924','69-08@1973'),
 ('6928','69-08@1973'), ('6931','69-08@1973'), ('6951','69-08@1973'),
 ('6901','69-09@1973'), ('6906','69-09@1973'), ('6909','69-09@1973'), ('6927','69-09@1973'),
 ('6929','69-09@1973'), ('6930','69-09@1973'),
 ('6902','69-10@1973'), ('6904','69-10@1973'), ('6905','69-10@1973'), ('6923','69-10@1973'),
 ('6932','69-10@1973'),
 ('6938','69-11@1973'), ('6926','69-12@1973'), ('6937','69-13@1973')) v(c, k)
UNION ALL
SELECT c, k, DATE '1978-06-01' FROM (VALUES
 ('2001','2A-01@1978'), ('2A02','2A-01@1978'), ('2A06','2A-01@1978'), ('2A51','2A-01@1978'),
 ('2A35','2A-01@1978'), ('2A61','2A-01@1978'), ('2A48','2A-01@1978'), ('2A62','2A-01@1978'),
 ('2007','2A-02@1978'), ('2A70','2A-02@1978'), ('2A22','2A-02@1978'), ('2A30','2A-02@1978'),
 ('2A34','2A-02@1978'), ('2A40','2A-02@1978'), ('2A53','2A-02@1978'), ('2A55','2A-02@1978'),
 ('2B14','2B-01@1978'), ('2003','2B-01@1978'), ('2B08','2B-01@1978'), ('2B16','2B-01@1978'),
 ('2B42','2B-01@1978'), ('2B29','2B-01@1978'), ('2B39','2B-01@1978'), ('2B26','2B-01@1978'),
 ('2B09','2B-01@1978'), ('2B45','2B-01@1978'), ('2B59','2B-01@1978'),
 ('2B05','2B-02@1978'), ('2B54','2B-02@1978'), ('2B11','2B-02@1978'), ('2B12','2B-02@1978'),
 ('2B25','2B-02@1978'), ('2B17','2B-02@1978'), ('2B19','2B-02@1978'), ('2B20','2B-02@1978'),
 ('2B24','2B-02@1978'), ('2B10','2B-02@1978'), ('2B37','2B-02@1978'), ('2B41','2B-02@1978'),
 ('2B58','2B-02@1978'), ('2B60','2B-02@1978')) v(c, k);

-- communes nommées
DROP TABLE IF EXISTS t161_force;
CREATE TEMP TABLE t161_force (insee text, circo text);
INSERT INTO t161_force VALUES
('38544', '38-05@1973'),                            -- Vienne
('69244', '69-12@1973'), ('69089', '69-12@1973'),   -- Tassin, Francheville
('69029', '69-13@1973'), ('69256', '69-13@1973'),   -- Bron, Vaulx-en-Velin
('69199', '69-11@1973'), ('69259', '69-11@1973'),   -- Saint-Fons, Vénissieux
('69266', '69-06@1973'),                            -- Villeurbanne
-- sans canton en base au jour de référence (trous de 1955-1985 ou 1973-1982)
('2A004', '2A-01@1978'),                            -- Ajaccio
('2B033', '2B-01@1978'),                            -- Bastia
('2B366', '2B-02@1978'),                            -- canton de Prunelli-di-Fiumorbo
('38158', '38-02@1973');                            -- canton de Grenoble-Sud (2e, inchangée)

-- par commune : circonscription(s) des cantons du jour
DROP TABLE IF EXISTS t161_commune;
CREATE TEMP TABLE t161_commune AS
WITH par_canton AS (
    SELECT a.insee_geofla AS insee, array_agg(DISTINCT k.circo) AS c
    FROM   t161_canton k
    JOIN   membership m ON m.unit_id = k.canton AND m.niveau = 'canton' AND m.periode @> k.jour
    JOIN   atom a ON a.atom_id = m.atom_id
    WHERE  a.insee_geofla NOT IN ('38185', '69123')   -- Grenoble, Lyon : par fraction
      AND  a.insee_geofla <> '69299'   -- Colombier-Saugnieu : passée au Rhône, canton isérois en base jusqu'en 1982 ; laissée
    GROUP  BY 1
),
isere_1958 AS (   -- Isère hors cantons cités : 1re à 4e de 1958
    SELECT a.insee_geofla AS insee, array_agg(DISTINCT replace(c.unit_id, '@1958', '@1973')) AS c
    FROM   membership c JOIN atom a USING (atom_id)
    WHERE  c.niveau = 'circo' AND c.unit_id IN ('38-01@1958', '38-02@1958', '38-03@1958', '38-04@1958')
      AND  a.insee_geofla LIKE '38%' AND a.insee_geofla <> '38185'
    GROUP  BY 1
)
SELECT coalesce(f.insee, p.insee, i.insee) AS insee,
       coalesce(f.circo, CASE WHEN cardinality(p.c) = 1 THEN p.c[1] END,
                CASE WHEN p.insee IS NULL AND cardinality(i.c) = 1 THEN i.c[1] END) AS circo,
       p.c AS par_canton, i.c AS de_1958
FROM   par_canton p
FULL   JOIN isere_1958 i USING (insee)
FULL   JOIN t161_force f ON f.insee = coalesce(p.insee, i.insee);

-- régime de chaque unité
DROP TABLE IF EXISTS t161_regime;
CREATE TEMP TABLE t161_regime AS
SELECT unit_id, daterange(DATE '1973-01-01', DATE '1986-11-24') AS r FROM unit
 WHERE niveau = 'circo' AND unit_id ~ '^(38|69)-..@1973$'
UNION SELECT unit_id, daterange(DATE '1973-01-01', DATE '1986-11-24') FROM t161_unit WHERE du = DATE '1973-01-01'
UNION SELECT unit_id, daterange(DATE '1978-01-01', DATE '1986-11-24') FROM unit
 WHERE niveau = 'circo' AND unit_id ~ '^2[AB]-..@1978$'
UNION SELECT unit_id, daterange(DATE '1978-01-01', DATE '1986-11-24') FROM t161_unit WHERE du = DATE '1978-01-01';

-- atome -> circonscription, sur une fenêtre
DROP TABLE IF EXISTS t161_atome;
CREATE TEMP TABLE t161_atome AS
SELECT a.atom_id, k.circo, g.r AS fenetre
FROM   t161_commune k JOIN atom a ON a.insee_geofla = k.insee JOIN t161_regime g ON g.unit_id = k.circo
WHERE  k.circo IS NOT NULL
UNION ALL
SELECT m.atom_id, f.circo, daterange(DATE '1973-01-01', DATE '1986-11-24')
FROM   (VALUES ('3812','38-01@1973'), ('3813','38-04@1973'), ('3814','38-02@1973'),
               ('6922','69-01@1973'), ('6912','69-02@1973'), ('6916','69-02@1973'),
               ('6913','69-03@1973'), ('6914','69-03@1973'), ('6917','69-04@1973'),
               ('6918','69-04@1973'), ('6921','69-04@1973'), ('6919','69-05@1973')) f(canton, circo)
JOIN   membership m ON m.unit_id = f.canton AND m.niveau = 'canton' AND m.periode @> DATE '1972-06-29'
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla IN ('38185', '69123');

-- hors vie cantonale, sur l'atome entier, là où la commune n'a aucun canton
DROP TABLE IF EXISTS t161_hors;
CREATE TEMP TABLE t161_hors (atom_id text, circo text, du date, au date);
INSERT INTO t161_hors VALUES
('339',    '20-01@1958', '1973-09-23', '1978-01-01'), ('339',    '2A-01@1978', '1978-01-01', '1982-03-14'),
('2849',   '20-02@1958', '1973-09-23', '1978-01-01'), ('2849',   '2B-01@1978', '1978-01-01', '1982-03-14'),
('N2B366', '2B-02@1978', '1978-01-01', '1982-03-14'),
('13370',  '38-02@1958', '1958-01-01', '1973-01-01'), ('13370',  '38-02@1973', '1973-01-01', '1985-03-10');

-- reports : rattachements du régime contraires au texte, dans la fenêtre
DROP TABLE IF EXISTS t161_reclasse;
CREATE TEMP TABLE t161_reclasse AS
SELECT m.membership_id, m.atom_id, m.unit_id AS ancien, x.circo AS neuf
FROM   t161_atome x
JOIN   membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode <@ x.fenetre
JOIN   t161_regime g ON g.unit_id = m.unit_id
WHERE  m.unit_id <> x.circo;

DROP TABLE IF EXISTS t161_pose;
CREATE TEMP TABLE t161_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t161_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(x.fenetre)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, r
FROM   t161_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t161_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p161_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(atom_id) INTO n, ex FROM (SELECT atom_id FROM t161_atome GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'ATOME DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    -- un rattachement à cheval sur la fenêtre qu'on voudrait reporter
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t161_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
      JOIN t161_regime g ON g.unit_id = m.unit_id
     WHERE m.unit_id <> x.circo AND m.periode && x.fenetre AND NOT m.periode <@ x.fenetre;
    IF n > 0 THEN RAISE EXCEPTION 'RATTACHEMENT À CHEVAL : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Communes sans circonscription déterminée (texte ambigu pour elles)'
SELECT insee, par_canton, de_1958 FROM t161_commune WHERE circo IS NULL ORDER BY 1;

\echo '=== Ce qui sera fait'
SELECT 'report ' || ancien || ' -> ' || neuf AS geste, count(*) FROM t161_reclasse GROUP BY 1
UNION ALL
SELECT 'pose ' || circo, count(*) FROM t161_pose WHERE NOT isempty(periode) GROUP BY 1
ORDER BY 1;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal',
       extract(year FROM du)::int, nom, false FROM t161_unit;
INSERT INTO p161_trace (quoi, cle) SELECT 'unit', unit_id FROM t161_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, DATE '1986-11-24' FROM t161_unit
    RETURNING unit_version_id)
INSERT INTO p161_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
INSERT INTO p161_trace (quoi, cle, ancien) SELECT 'reclasse', membership_id::text, ancien FROM t161_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t161_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t161_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p161_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p161_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription (38, 69, 2A, 2B, 20)'
SELECT d.jour, u.dep, count(*) AS atomes, string_agg(DISTINCT a.insee_geofla, ' ') AS insee
FROM   (VALUES (DATE '1973-06-01'), (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep IN ('38', '69', '2A', '2B', '20')
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : communes par circonscription au 1975-01-01 et au 1980-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.niveau = 'circo' AND (c.unit_id ~ '^(38|69)-..@1973$' AND c.periode @> DATE '1975-01-01'
                            OR c.unit_id ~ '^2[AB]-..@1978$' AND c.periode @> DATE '1980-01-01')
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 161
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 163 — ancien 163_circo_fractions_par_recoupement.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e163
-- ============================================================================
-- histgis — circo_1945_1986.sql § 163 : fractions de ville
--           postérieures à 1958 sans circonscription, rattachées par
--           recoupement géométrique avec la coupe de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=163 -f sql/circo_1945_1986.sql                    -- à blanc (~4 min)
--   psql -d histgis -1 -v appliquer=1 -v etape=163 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=163 -f sql/circo_1945_1986.sql
--
-- LE CONSTAT. Après `159`-`162`, il reste des fractions de ville créées par
-- les cantons de 1973, 1982 ou 1985 dans des communes partagées en 1958 entre
-- plusieurs circonscriptions (Nantes, Toulouse, Montpellier, Saint-Étienne...).
-- La règle de `113` (la circonscription de 1958 jusqu'en 1986) demande de
-- savoir dans quelle partie de la coupe de 1958 tombe chaque fraction.
--
-- LA RÈGLE. `carte_coupe_ville(insee, date)` (`98`) découpe la commune au
-- tirage d'après les lignes de `coupe_ville`. Pour chaque période sans
-- circonscription d'une fraction, on découpe la ville à la date du début de
-- la période (le morceau de la fraction) et au 1965-01-01 (les morceaux de
-- 1958, chacun avec sa circonscription au 1965-01-01) ; la fraction reçoit la
-- circonscription qui couvre AU MOINS 90 % de sa surface. En dessous, ou si
-- la ville n'a pas de coupe à l'une des deux dates (Nice, Strasbourg,
-- Limoges, Le Mans, Clermont-Ferrand, Reims, Charleville, Toulon, Chalon,
-- Bordeaux en 1982...), rien n'est posé : la coupe manquante est à tracer
-- (skill `decoupe-ville`).
--
-- Réversible : `p163_trace`. Rejouable. Après `162`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p163_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p163_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p163_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p163_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t163_trou;
CREATE TEMP TABLE t163_trou AS
SELECT m.atom_id, a.insee_geofla insee, r AS periode
FROM membership m JOIN atom a USING(atom_id) JOIN unit u ON u.unit_id=m.unit_id,
 unnest(datemultirange(m.periode) * datemultirange(daterange('1958-01-01','1986-11-24'))
   - coalesce((SELECT range_agg(c.periode) FROM membership c WHERE c.atom_id=m.atom_id AND c.niveau='circo'),'{}'::datemultirange)) r
WHERE m.niveau='canton' AND a.fraction AND a.insee_geofla NOT IN ('13055') AND a.insee_geofla NOT LIKE '75%';
DROP TABLE IF EXISTS t163_res;
CREATE TEMP TABLE t163_res (atom_id text, insee text, periode daterange, circo text, part numeric, detail text);
DO $$
DECLARE t record; best record;
BEGIN
  FOR t IN SELECT * FROM t163_trou LOOP
    BEGIN
    WITH now_p AS (SELECT geom FROM carte_coupe_ville(t.insee, lower(t.periode)) WHERE atom_id = t.atom_id),
         p58 AS (SELECT c.atom_id, c.geom, k.unit_id circo FROM carte_coupe_ville(t.insee, DATE '1965-01-01') c
                 JOIN membership k ON k.atom_id=c.atom_id AND k.niveau='circo' AND k.periode @> DATE '1965-01-01'),
         sh AS (SELECT p58.circo, (sum(ST_Area(ST_Intersection(n.geom, p58.geom))) / max(ST_Area(n.geom)))::numeric part
                FROM now_p n, p58 WHERE ST_Intersects(n.geom, p58.geom) GROUP BY 1)
    SELECT circo, part, (SELECT string_agg(circo||':'||round(part::numeric,2), ' ') FROM sh) d INTO best FROM sh ORDER BY part DESC LIMIT 1;
    INSERT INTO t163_res VALUES (t.atom_id, t.insee, t.periode, best.circo, best.part, best.d);
    EXCEPTION WHEN others THEN INSERT INTO t163_res VALUES (t.atom_id, t.insee, t.periode, NULL, NULL, SQLERRM);
    END;
  END LOOP;
END $$;

\echo '=== Recoupements (part de la circonscription majoritaire)'
SELECT insee, atom_id, lower(periode) AS du, upper(periode) AS au, circo, round(part, 3) AS part,
       CASE WHEN part >= 0.9 THEN 'pose' ELSE 'laissé' END AS geste
FROM   t163_res ORDER BY insee, atom_id, du;

DROP TABLE IF EXISTS t163_pose;
CREATE TEMP TABLE t163_pose AS
SELECT r.atom_id, r.circo, x AS periode
FROM   t163_res r
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = r.circo,
       unnest(datemultirange(r.periode) * v.v) x
WHERE  r.part >= 0.9;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t163_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p163_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p163_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 163
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 172 — ancien 172_montceau_circo_1958.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e172
-- ============================================================================
-- histgis — circo_1945_1986.sql § 172 : le canton de Montceau-les-Mines est
--           dans la 4e circonscription de Saône-et-Loire (1958-1986), pas la 5e
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=172 -f sql/circo_1945_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=172 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=172 -f sql/circo_1945_1986.sql
--
-- Trouvé le 7 décembre 2026 en régénérant `circo/composition_1958.py`.
--
-- LA SOURCE. Ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 2876-2911). L'OCR en colonnes pose
-- les titres « 4e » et « 5* » l'un sous l'autre, AVANT les deux listes :
--   4e « Buxy, Chagny, Chalon-sur-Saône-Sud, Givry, Montceau-les-Mines,
--        Montchanin-les-Mines, Mont-Saint-Vincent, Sennecey-le-Grand » ;
--   5e « Beaurepaire-en-Bresse, Chalon-sur-Saône-Nord, Louhans, Montret,
--        Pierre, Saint-Germain-du-Bois, Saint-Germain-du-Plain,
--        Saint-Martin-en-Bresse, Verdun-sur-le-Doubs ».
-- L'atlas (`circo/regles_1958_1986.py`, Saône-et-Loire) range aussi Montceau
-- dans la 4e, avec un doute sur le tracé que le JO lève. La base range déjà
-- Buxy, Chagny, Chalon-Sud, Givry, Montchanin, Mont-Saint-Vincent et Sennecey
-- en 71-04@1958.
--
-- L'ERREUR. `158` a lu Montceau-les-Mines dans la 5e (« 5e : Buxy, Chagny,
-- [...] Montceau-les-Mines ») et a posé 71-05@1958 sur Montceau (23240,
-- 1958-1973) et Saint-Vallier (34898, 1958-1986) ; `159` l'a recopié sur les
-- deux fractions de la ville de 1973 à 1986 (23240#7131, 23240#7156).
-- Champforgeuil (7932, canton de Chalon-Nord), que `158` pose aussi en 5e, est
-- juste.
--
-- LE GESTE. Les quatre appartenances passent de 71-05@1958 à 71-04@1958, mêmes
-- dates. Aucune unité créée.
--
-- Réversible : `p172_trace`. Rejouable. Après `159` (et `171`).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p172_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien FROM p172_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p172_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p172_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t172_reclasse;
CREATE TEMP TABLE t172_reclasse AS
SELECT membership_id, atom_id, unit_id AS ancien, '71-04@1958'::text AS neuf, valid_from, valid_to
FROM   membership
WHERE  niveau = 'circo' AND unit_id = '71-05@1958'
  AND  atom_id IN ('23240', '34898', '23240#7131', '23240#7156');

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p172_trace) AND (SELECT count(*) FROM t172_reclasse) <> 4 THEN
        RAISE EXCEPTION 'ATTENDU : 4 appartenances en 71-05@1958 (Montceau, Saint-Vallier, deux fractions), trouvé %',
            (SELECT count(*) FROM t172_reclasse);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '71-04@1958' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ INTROUVABLE : 71-04@1958';
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT * FROM t172_reclasse ORDER BY atom_id, valid_from;

\if :{?appliquer}
INSERT INTO p172_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t172_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t172_reclasse r WHERE m.membership_id = r.membership_id;
\echo '=== Trace'
SELECT quoi, count(*) FROM p172_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : circonscriptions des cantons du groupe de Montceau (attendu : tout en 71-04@1958 sauf Chalon-Nord en 71-05)'
SELECT d, u.nom, c.unit_id AS circo, count(*) AS atomes
FROM   unnest(ARRAY['1960-06-01', '1980-06-01']::date[]) d
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '71'
           AND u.unit_id IN ('7104', '7105', '7106', '7107', '7119', '7131', '7133', '7136', '7147', '7156')
LEFT   JOIN membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> d
GROUP  BY 1, 2, 3 ORDER BY 1, 2;

\endif
-- fin du § 172
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 209 — ancien 209_liste_1945_fin_de_chaine.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e209
-- ============================================================================
-- histgis — circo_1945_1986.sql § 209 : la liste départementale de
--           1945-1958 sur les cantons posés après `142`
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=209 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=209 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=209 -f sql/circo_1945_1986.sql
--   EN FIN DE CHAÎNE : après tout ce qui pose des cantons de 1945-1958.
--
-- Relevé le 19 décembre 2026 en mesurant les blancs de circonscription sur la
-- carte exportée (`build/diag/blancs_carte_2026-12-19.csv` : contour du
-- département moins l'union des circonscriptions, année par année). De 1945 à
-- 1957, 29 départements avaient des communes à canton et sans circonscription :
-- l'Indre surtout (19 communes des cantons 3612 et 3613, Issoudun, ~520 km²),
-- puis le Pas-de-Calais (Liévin, Ruitz…), la Haute-Vienne (Limoges), l'Orne
-- (Flers, L'Aigle, Argentan, Alençon), la Saône-et-Loire (Autun, Le Creusot,
-- Montceau, 1955-1957), Colmar…, 59 atomes en tout.
--
-- LA CAUSE est celle de `142`, une passe plus loin. `122` puis `142` posent la
-- liste `L<dep>01@1945` sur les périodes de canton qu'ils VOIENT ; les passes
-- qui posent des cantons de 1945-1958 après eux (`144`, `152`, `177`, `204`
-- et d'autres) ouvrent des périodes de canton que personne ne couvre.
--
-- LA RÈGLE, celle de `122` et de `142`, mot pour mot : sous la Quatrième
-- République le département est UNE circonscription (la Seine à part, qui n'a
-- pas d'unité `L75…`). Un atome qui a un canton du département D (Corse
-- ramenée à 20) sur une période de [1945-01-01, 1958-01-01) sans aucune
-- circonscription reçoit `L<D>01@1945` sur cette période, bornée à la vie de
-- l'unité. Aucune lecture n'est à faire : la liste est unique. Le Nord, le
-- Pas-de-Calais et la Seine-et-Oise, divisés en 1946 mais d'un seul tenant en
-- base (RESTE_A_FAIRE § 3), suivent la convention de la base.
--
-- POURQUOI UN FICHIER ET NON `142` REJOUÉ EN FIN DE CHAÎNE : `142` retire ses
-- rattachements avant de reposer, et une passe postérieure peut en avoir repris
-- un. Celui-ci ne pose que dans des trous, et ne retire que ce qu'il a posé.
--
-- Réversible : `p209_trace`. Rejouable (la trace est retirée avant le calcul).
-- Le corps est celui de `142` (sans son § 4, propre à Cravanche).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p209_trace (
    quoi text NOT NULL,              -- 'membership'
    cle  text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p209_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM p209_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t209_udep;
CREATE TEMP TABLE t209_udep AS
SELECT unit_id, CASE WHEN dep::text IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep
  FROM unit;
CREATE INDEX ON t209_udep (unit_id);

-- les listes de 1945, et leur vie
DROP TABLE IF EXISTS t209_liste;
CREATE TEMP TABLE t209_liste AS
SELECT u.unit_id, d.dep, daterange(min(v.valid_from), max(v.valid_to)) AS vie
  FROM unit u
  JOIN t209_udep d USING (unit_id)
  JOIN unit_version v USING (unit_id)
 WHERE u.niveau = 'circo' AND u.unit_id ~ '^L.*@1945$'
 GROUP BY 1, 2;

-- 1. Les trous : canton dans la fenêtre, aucune circonscription
DROP TABLE IF EXISTS t209_trou;
CREATE TEMP TABLE t209_trou AS
WITH circ AS (
    SELECT atom_id, range_agg(periode) AS mr
      FROM membership WHERE niveau = 'circo' GROUP BY 1
), can AS (
    SELECT m.atom_id, m.unit_id AS canton, m.periode * daterange('1945-01-01', '1958-01-01') AS p
      FROM membership m
     WHERE m.niveau = 'canton' AND m.periode && daterange('1945-01-01', '1958-01-01')
)
SELECT c.atom_id, c.canton,
       unnest(datemultirange(c.p) - coalesce(ci.mr, '{}'::datemultirange)) AS p
  FROM can c LEFT JOIN circ ci USING (atom_id);
DELETE FROM t209_trou WHERE isempty(p);

DROP TABLE IF EXISTS t209_pose;
CREATE TEMP TABLE t209_pose AS
SELECT g.atom_id, g.canton, l.unit_id AS circo, g.p * l.vie AS p
  FROM t209_trou g
  JOIN t209_udep dc ON dc.unit_id = g.canton
  JOIN t209_liste l ON l.dep = dc.dep AND l.unit_id = 'L' || dc.dep || '01@1945';
DELETE FROM t209_pose WHERE isempty(p);

\echo ''
\echo '=== 1. Trous trouvés, par département du canton (attendu au 19 décembre 2026 : 59 atomes, 29 départements) ==='
SELECT d.dep, count(*) AS periodes, count(DISTINCT g.atom_id) AS atomes,
       count(*) FILTER (WHERE a.fraction) AS fractions,
       count(*) FILTER (WHERE g.p @> DATE '1957-06-01') AS en_1957,
       min(lower(g.p)) AS du, max(upper(g.p)) AS au,
       string_agg(DISTINCT g.canton, ' ' ORDER BY g.canton) AS cantons
  FROM t209_trou g JOIN t209_udep d ON d.unit_id = g.canton JOIN atom a USING (atom_id)
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 1 bis. Trous sans liste de 1945 (attendu : zéro) ==='
SELECT g.*, d.dep FROM t209_trou g JOIN t209_udep d ON d.unit_id = g.canton
 WHERE NOT EXISTS (SELECT 1 FROM t209_pose x WHERE x.atom_id = g.atom_id AND x.p && g.p);

\echo ''
\echo '=== 1 ter. Communes dont le code GEOFLA n''est pas du département du canton ==='
SELECT a.insee_geofla, x.atom_id, x.canton, x.circo, x.p
  FROM t209_pose x JOIN atom a USING (atom_id) JOIN t209_udep d ON d.unit_id = x.canton
 WHERE CASE WHEN left(a.insee_geofla, 2) IN ('2A', '2B') THEN '20' ELSE left(a.insee_geofla, 2) END <> d.dep
 ORDER BY 1;

\echo ''
\echo '=== 2. Posés, par circonscription ==='
SELECT circo, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(lower(p)) AS du, max(upper(p)) AS au
  FROM t209_pose GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(x.atom_id) INTO n, ex FROM t209_pose x
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                      AND m.periode && x.p)
        OR EXISTS (SELECT 1 FROM t209_pose y WHERE y.atom_id = x.atom_id AND y.p && x.p
                      AND (y.circo, lower(y.p)) <> (x.circo, lower(x.p)));
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s) (p. ex. %).', n, ex; END IF;
    IF (SELECT count(*) FROM t209_pose) = 0 THEN
        RAISE NOTICE 'Rien à poser : la liste de 1945 couvre déjà tous les cantons.';
    END IF;
END $$;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, circo, 'circo', lower(p), upper(p) FROM t209_pose
  RETURNING membership_id, atom_id, unit_id, valid_from, valid_to)
INSERT INTO p209_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, 'circo', valid_from, valid_to FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p209_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. En 1957, atomes dessinés par ANR à canton sans circonscription (attendu après pose : zéro) ==='
SELECT left(a.insee_geofla, 2) AS dep, count(*)
  FROM atom a
 WHERE EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = a.atom_id AND g.periode @> DATE '1957-06-01')
   AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
                  AND m.periode @> DATE '1957-06-01')
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'circo'
                      AND m.periode @> DATE '1957-06-01')
 GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\endif
-- fin du § 209
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 212 — les départements divisés de 1945-1958
-- ════════════════════════════════════════════════════════════════════════════
\if :_e212
-- ============================================================================
-- histgis — circo_1945_1986.sql § 212 : les départements divisés en plusieurs
--           circonscriptions sous la Quatrième République
--
--   cd ~/Téléchargements/projet_carte          -- `\copy` relatif
--   psql -d histgis -v etape=212 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=212 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=212 -f sql/circo_1945_1986.sql
--   EN FIN DE CHAÎNE : après `209` et le second passage de `204`, qui posent
--   encore la liste `L<dep>01@1945`.
--
-- POURQUOI. `122`, `142` et `209` posent UNE liste par département de 1945 à
-- 1958 (`L<dep>01@1945`). Or les départements de plus de neuf sièges étaient
-- divisés en circonscriptions de trois à neuf sièges (ordonnance du
-- 17 août 1945, reprise par la loi n° 46-2151 du 5 octobre 1946 ; la Seine,
-- en six, est déjà en base : `55`, `88`, `208`). Relevé par Adrien le
-- 19 décembre 2026 sur les Bouches-du-Rhône.
--
-- LA TABLE `circo/liste_1945_divisions.csv` dit, pour chaque département
-- divisé, à quelle circonscription va chacun de ses cantons de 1945-1958
-- (`dep, num, canton, nom_canton, source`), d'après le TABLEAU ANNEXE N° 1 de
-- la loi n° 46-2151 du 5 octobre 1946 (JORF du 8 octobre 1946, p. 8497,
-- `sources/JORF/JORF_19461008_235.pdf`, texte `jorf_txt/JORF_19461008_235.txt`).
-- L'article 3 nomme les SEPT départements divisés : Bouches-du-Rhône (2),
-- Nord (3), Pas-de-Calais (2), Rhône (2), Seine (6, déjà en base),
-- Seine-et-Oise (2), Seine-Inférieure (2). Le tableau compose par
-- arrondissements ; le canton est rangé dans son arrondissement de 1954 (la
-- majorité de ses communes dans `cog1954/communes_1954.csv`, nette pour chaque
-- canton), par son nom pour les cantons d'une seule commune (Lyon, Rouen,
-- Le Havre). L'« ancien arrondissement de Neufchâtel » (supprimé en 1926) :
-- Argueil, Aumale, Blangy, Forges-les-Eaux, Gournay, Londinières,
-- Neufchâtel, Saint-Saëns. Un département de plus s'ajoute au CSV : le fichier
-- n'a rien à changer.
--
-- CE QUI EST FAIT.
--   1. `L<dep>01@1945` devient « <département> 1re circonscription » (unité
--      et versions) ; `L<dep>0k@1945` (k ≥ 2) est créée sur les versions de la
--      première, même vie, même changement de nom (Seine-Inférieure 1955…).
--   2. Chaque rattachement à `L<dep>01@1945` est découpé selon le canton de
--      l'atome : la part passée dans un canton de la k-ième circonscription
--      va à `L<dep>0k@1945`. Le rattachement est MODIFIÉ en place (premier
--      morceau) et les autres morceaux insérés : les traces de `122`, `142`,
--      `209` gardent leur `membership_id`. La part sans canton du CSV reste à
--      la 1re et est comptée au § 3.
--   Garde-fou : tout canton du département qui a un atome dans la fenêtre doit
--   être au CSV, sans quoi REFUS.
--
-- Réversible, rejouable : `p212_trace` (ancien état des rattachements
-- modifiés, ceux insérés, les unités créées, les anciens noms).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p212_trace (
    quoi        text NOT NULL,   -- membership_maj | membership | unit | unit_nom | version_nom
    cle         text NOT NULL,
    ancien_unit text, ancien_from date, ancien_to date, ancien_nom text,
    pose_le     timestamptz NOT NULL DEFAULT now(),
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
 USING p212_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m
   SET unit_id = t.ancien_unit, valid_from = t.ancien_from, valid_to = t.ancien_to
  FROM p212_trace t WHERE t.quoi = 'membership_maj' AND t.cle = m.membership_id::text;
DELETE FROM unit u
 USING p212_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
UPDATE unit u SET nom = t.ancien_nom
  FROM p212_trace t WHERE t.quoi = 'unit_nom' AND t.cle = u.unit_id;
UPDATE unit_version v SET nom = t.ancien_nom
  FROM p212_trace t WHERE t.quoi = 'version_nom' AND t.cle = v.unit_version_id::text;
DELETE FROM p212_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t212_div;
CREATE TEMP TABLE t212_div (dep text, num int, canton text, nom_canton text, source text);
\copy t212_div FROM 'circo/liste_1945_divisions.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS t212_unite;
CREATE TEMP TABLE t212_unite AS
SELECT DISTINCT dep, num,
       'L' || dep || '01@1945' AS premiere,
       'L' || dep || lpad(num::text, 2, '0') || '@1945' AS unit_id,
       CASE num WHEN 1 THEN '1re' ELSE num || 'e' END AS rang
  FROM t212_div;

\echo ''
\echo '=== 0. Les départements divisés du CSV ==='
SELECT dep, count(DISTINCT num) AS circos, count(*) AS cantons FROM t212_div GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 0 bis. Garde-fous (attendu : zéro ligne chacun) ==='
-- canton du CSV absent de la base, ou d'un autre département
SELECT 'canton inconnu ou hors département' AS defaut, d.dep, d.canton
  FROM t212_div d LEFT JOIN unit u ON u.unit_id = d.canton AND u.niveau = 'canton'
 WHERE u.unit_id IS NULL OR u.dep::text <> d.dep
UNION ALL
-- canton porté deux fois
SELECT 'canton en double', dep, canton FROM t212_div GROUP BY dep, canton HAVING count(*) > 1
UNION ALL
-- canton du département, avec un atome dans la fenêtre, que le CSV ne range pas
SELECT DISTINCT 'canton absent du CSV', u.dep::text, u.unit_id
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id
 WHERE m.niveau = 'canton' AND m.periode && daterange('1945-01-01', '1958-01-01')
   AND u.dep::text IN (SELECT dep FROM t212_div)
   AND u.unit_id NOT IN (SELECT canton FROM t212_div)
UNION ALL
-- première liste absente
SELECT DISTINCT 'liste L<dep>01@1945 absente', x.dep, x.premiere
  FROM t212_unite x WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = x.premiere);

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM (
        SELECT 1 FROM t212_div d LEFT JOIN unit u ON u.unit_id = d.canton AND u.niveau = 'canton'
         WHERE u.unit_id IS NULL OR u.dep::text <> d.dep
        UNION ALL SELECT 1 FROM t212_div GROUP BY dep, canton HAVING count(*) > 1
        UNION ALL SELECT 1 FROM membership m JOIN unit u ON u.unit_id = m.unit_id
         WHERE m.niveau = 'canton' AND m.periode && daterange('1945-01-01', '1958-01-01')
           AND u.dep::text IN (SELECT dep FROM t212_div)
           AND u.unit_id NOT IN (SELECT canton FROM t212_div)
        UNION ALL SELECT 1 FROM t212_unite x WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = x.premiere)
    ) z;
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % défaut(s) au § 0 bis.', n; END IF;
END $$;

-- 1. Les morceaux : chaque rattachement à la première liste, coupé par canton
DROP TABLE IF EXISTS t212_m;
CREATE TEMP TABLE t212_m AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.periode, x.dep
  FROM membership m
  JOIN (SELECT DISTINCT dep, premiere FROM t212_unite) x ON x.premiere = m.unit_id
 WHERE m.niveau = 'circo';

DROP TABLE IF EXISTS t212_morceau;
CREATE TEMP TABLE t212_morceau AS
WITH par_canton AS (
    SELECT r.membership_id, u.unit_id AS cible, r.periode * c.periode AS p
      FROM t212_m r
      JOIN membership c ON c.atom_id = r.atom_id AND c.niveau = 'canton' AND c.periode && r.periode
      JOIN t212_div d ON d.canton = c.unit_id AND d.dep = r.dep
      JOIN t212_unite u ON u.dep = d.dep AND u.num = d.num
), reste AS (
    SELECT r.membership_id, r.unit_id AS cible,
           datemultirange(r.periode) - coalesce(
             (SELECT range_agg(pc.p) FROM par_canton pc WHERE pc.membership_id = r.membership_id),
             '{}'::datemultirange) AS mr
      FROM t212_m r
), tout AS (
    SELECT membership_id, cible, range_agg(p) AS mr FROM par_canton GROUP BY 1, 2
    UNION ALL
    SELECT membership_id, cible, mr FROM reste WHERE NOT isempty(mr)
)
SELECT membership_id, cible, unnest(mr) AS p, false AS reste FROM tout;
-- marquer la part sans canton du CSV (restée à la première)
UPDATE t212_morceau t SET reste = true
  FROM t212_m r
 WHERE r.membership_id = t.membership_id AND t.cible = r.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership c JOIN t212_div d ON d.canton = c.unit_id
                    WHERE c.atom_id = r.atom_id AND c.niveau = 'canton' AND c.periode && t.p);

-- ne garder que les rattachements qui changent
DROP TABLE IF EXISTS t212_change;
CREATE TEMP TABLE t212_change AS
SELECT DISTINCT t.membership_id FROM t212_morceau t JOIN t212_m r USING (membership_id)
 WHERE t.cible <> r.unit_id;

\echo ''
\echo '=== 1. Par circonscription : morceaux, atomes (fractions), période ==='
SELECT t.cible, count(*) AS morceaux, count(DISTINCT r.atom_id) AS atomes,
       count(DISTINCT r.atom_id) FILTER (WHERE a.fraction) AS fractions,
       min(lower(t.p)) AS du, max(upper(t.p)) AS au
  FROM t212_morceau t JOIN t212_m r USING (membership_id) JOIN atom a ON a.atom_id = r.atom_id
 GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 2. Rattachements coupés en plusieurs circonscriptions (atome qui change de canton) ==='
SELECT r.atom_id, a.insee_geofla, string_agg(t.cible || ' ' || t.p::text, ' ; ' ORDER BY lower(t.p)) AS morceaux
  FROM t212_morceau t JOIN t212_m r USING (membership_id) JOIN atom a ON a.atom_id = r.atom_id
 WHERE t.membership_id IN (SELECT membership_id FROM t212_morceau GROUP BY 1 HAVING count(DISTINCT cible) > 1)
 GROUP BY 1, 2 ORDER BY 2;

\echo ''
\echo '=== 3. Parts sans canton du CSV, restées à la 1re (attendu : zéro, sinon à regarder) ==='
SELECT r.dep, r.atom_id, a.insee_geofla, t.p
  FROM t212_morceau t JOIN t212_m r USING (membership_id) JOIN atom a ON a.atom_id = r.atom_id
 WHERE t.reste ORDER BY 1, 3;

\if :{?appliquer}
-- unités k ≥ 2
WITH ins AS (
  INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
  SELECT x.unit_id, 'circo', p.dep, 'L' || x.dep || lpad(x.num::text, 2, '0'), p.regime, p.segment_depuis,
         split_part(p.nom, ' — ', 1) || ' ' || x.rang || ' circonscription (1945-1958)', p.provisoire
    FROM t212_unite x JOIN unit p ON p.unit_id = x.premiere
   WHERE x.num > 1
  RETURNING unit_id)
INSERT INTO p212_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT x.unit_id, split_part(v.nom, ' — ', 1) || ' ' || x.rang || ' circonscription', v.valid_from, v.valid_to
  FROM t212_unite x JOIN unit_version v ON v.unit_id = x.premiere
 WHERE x.num > 1;

-- la première renommée
INSERT INTO p212_trace (quoi, cle, ancien_nom)
SELECT 'unit_nom', u.unit_id, u.nom FROM unit u
 WHERE u.unit_id IN (SELECT premiere FROM t212_unite);
UPDATE unit u SET nom = split_part(u.nom, ' — ', 1) || ' 1re circonscription (1945-1958)'
 WHERE u.unit_id IN (SELECT premiere FROM t212_unite);
INSERT INTO p212_trace (quoi, cle, ancien_nom)
SELECT 'version_nom', v.unit_version_id::text, v.nom FROM unit_version v
 WHERE v.unit_id IN (SELECT premiere FROM t212_unite);
UPDATE unit_version v SET nom = split_part(v.nom, ' — ', 1) || ' 1re circonscription'
 WHERE v.unit_id IN (SELECT premiere FROM t212_unite);

-- les rattachements : premier morceau en place, les autres insérés
DROP TABLE IF EXISTS t212_rang;
CREATE TEMP TABLE t212_rang AS
SELECT t.*, row_number() OVER (PARTITION BY t.membership_id ORDER BY lower(t.p)) AS k
  FROM t212_morceau t WHERE t.membership_id IN (SELECT membership_id FROM t212_change);

INSERT INTO p212_trace (quoi, cle, ancien_unit, ancien_from, ancien_to)
SELECT 'membership_maj', m.membership_id::text, m.unit_id, m.valid_from, m.valid_to
  FROM membership m WHERE m.membership_id IN (SELECT membership_id FROM t212_change);
UPDATE membership m SET unit_id = r.cible, valid_from = lower(r.p), valid_to = upper(r.p)
  FROM t212_rang r WHERE r.membership_id = m.membership_id AND r.k = 1;
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT m.atom_id, r.cible, 'circo', lower(r.p), upper(r.p)
    FROM t212_rang r JOIN t212_m m USING (membership_id) WHERE r.k > 1
  RETURNING membership_id)
INSERT INTO p212_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p212_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 4. Recette : en 1950, atomes par circonscription des départements divisés ==='
SELECT u.unit_id, v.nom, count(DISTINCT m.atom_id) AS atomes
  FROM unit u
  JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> DATE '1950-06-01'
  LEFT JOIN membership m ON m.unit_id = u.unit_id AND m.periode @> DATE '1950-06-01'
 WHERE u.unit_id ~ '^L.*@1945$' AND u.dep::text IN (SELECT dep FROM t212_div)
 GROUP BY 1, 2 ORDER BY 1;

\echo ''
\endif
\endif
-- fin du § 212


-- ════════════════════════════════════════════════════════════════════════════
-- § 303 — la Gironde en deux circonscriptions, 1951-1958
-- ════════════════════════════════════════════════════════════════════════════
\if :_e303
-- ============================================================================
-- histgis — circo_1945_1986.sql § 303 : les départements divisés par la loi
--           électorale du 9 mai 1951 (législatives de 1951 et de 1956)
--
--   psql -d histgis -v etape=303 -f sql/circo_1945_1986.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=303 -f sql/circo_1945_1986.sql
--   psql -d histgis -1 -v defaire=1 -v etape=303 -f sql/circo_1945_1986.sql
--   EN FIN DE CHAÎNE : après tout ce qui pose ou lit `L3301@1945`.
--
-- POURQUOI. La loi de 1946 (`212`) laisse la Gironde en une circonscription.
-- Portée à dix sièges en 1951, elle dépasse le plafond de neuf : elle est
-- coupée en deux (6 et 4 sièges). Relevé par Adrien le 25 décembre 2026.
-- Elle est la seule ajoutée en métropole : 102 circonscriptions d'après la loi
-- de 1946 (83 départements entiers, 19 pour les sept divisés), 103 en 1951.
--
-- LA TABLE `circo/liste_1951_divisions.csv` : 1re, arrondissements de Bordeaux
-- et de Lesparre moins cinq cantons (Carbon-Blanc, Créon, Cadillac,
-- Saint-André-de-Cubzac, Podensac) ; 2e, le reste. Arrondissement des cantons :
-- `cog1954/communes_1954.csv`. SOURCE SECONDAIRE (Wikipédia) : le tableau de la
-- loi, au JO du 10 mai 1951, reste à lire.
--
-- CE QUI EST FAIT. `L3301@1945` s'arrête au 1951-01-01 (bornes à l'année, comme
-- 1945 et 1958) ; `L3301@1951` et `L3302@1951` prennent la suite, par canton.
-- Réversible, rejouable : `p303_trace`.
-- ============================================================================
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p303_trace (
    quoi        text NOT NULL,   -- membership_maj | membership | unit | version_fin
    cle         text NOT NULL,
    ancien_unit text, ancien_from date, ancien_to date,
    pose_le     timestamptz NOT NULL DEFAULT now(),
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
 USING p303_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m
   SET unit_id = t.ancien_unit, valid_from = t.ancien_from, valid_to = t.ancien_to
  FROM p303_trace t WHERE t.quoi = 'membership_maj' AND t.cle = m.membership_id::text;
DELETE FROM unit u USING p303_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
UPDATE unit_version v SET valid_to = t.ancien_to
  FROM p303_trace t WHERE t.quoi = 'version_fin' AND t.cle = v.unit_version_id::text;
DELETE FROM p303_trace;
\endif

\if :{?defaire}
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t303_div;
CREATE TEMP TABLE t303_div (dep text, num int, canton text, nom_canton text, source text);
\copy t303_div FROM 'circo/liste_1951_divisions.csv' WITH (FORMAT csv, HEADER true)

-- 1. Les morceaux : la liste départementale après 1951, coupée par canton
DROP TABLE IF EXISTS t303_m;
CREATE TEMP TABLE t303_m AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to, d.dep,
       m.periode * daterange('1951-01-01', '1958-01-01') AS p
  FROM membership m
  JOIN (SELECT DISTINCT dep FROM t303_div) d ON m.unit_id = 'L' || d.dep || '01@1945'
 WHERE m.niveau = 'circo' AND m.periode && daterange('1951-01-01', '1958-01-01');

DROP TABLE IF EXISTS t303_morceau;
CREATE TEMP TABLE t303_morceau AS
SELECT membership_id, atom_id, cible, unnest(range_agg(p)) AS p
  FROM (SELECT r.membership_id, r.atom_id,
               'L' || r.dep || lpad(d.num::text, 2, '0') || '@1951' AS cible, r.p * c.periode AS p
          FROM t303_m r
          JOIN membership c ON c.atom_id = r.atom_id AND c.niveau = 'canton' AND c.periode && r.p
          JOIN t303_div d ON d.canton = c.unit_id AND d.dep = r.dep) z
 GROUP BY 1, 2, 3;

\echo ''
\echo '=== 1. Parts sans canton de la table (attendu : zéro ligne) ==='
DROP TABLE IF EXISTS t303_reste;
CREATE TEMP TABLE t303_reste AS
SELECT r.atom_id, r.p, datemultirange(r.p) - coalesce(
         (SELECT range_agg(t.p) FROM t303_morceau t WHERE t.membership_id = r.membership_id),
         '{}'::datemultirange) AS manque
  FROM t303_m r;
SELECT * FROM t303_reste WHERE NOT isempty(manque);

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t303_reste WHERE NOT isempty(manque)) THEN
        RAISE EXCEPTION 'REFUS : des parts sans canton de la table (§ 1).'; END IF;
    IF NOT EXISTS (SELECT 1 FROM t303_m) THEN
        RAISE EXCEPTION 'REFUS : aucune liste départementale à couper après 1951 (`303` déjà posé ?).'; END IF;
    IF EXISTS (SELECT 1 FROM t303_div d LEFT JOIN unit u ON u.unit_id = d.canton AND u.niveau = 'canton'
                WHERE u.unit_id IS NULL OR u.dep::text <> d.dep)
       OR EXISTS (SELECT 1 FROM t303_div GROUP BY canton HAVING count(*) > 1) THEN
        RAISE EXCEPTION 'REFUS : canton inconnu, hors département ou en double dans la table.'; END IF;
END $$;

\echo ''
\echo '=== 2. Par circonscription ==='
SELECT cible, count(*) AS morceaux, count(DISTINCT atom_id) AS atomes, min(lower(p)) AS du, max(upper(p)) AS au
  FROM t303_morceau GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
  SELECT 'L' || x.dep || lpad(x.num::text, 2, '0') || '@1951', 'circo', p.dep,
         'L' || x.dep || lpad(x.num::text, 2, '0'), 'liste', 1951,
         split_part(p.nom, ' — ', 1) || CASE x.num WHEN 1 THEN ' 1re' ELSE ' ' || x.num || 'e' END
           || ' circonscription (1951-1958)', false
    FROM (SELECT DISTINCT dep, num FROM t303_div) x
    JOIN unit p ON p.unit_id = 'L' || x.dep || '01@1945'
  RETURNING unit_id)
INSERT INTO p303_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT u.unit_id, replace(u.nom, ' (1951-1958)', ''), '1951-01-01', '1958-01-01'
  FROM unit u JOIN p303_trace t ON t.quoi = 'unit' AND t.cle = u.unit_id;

INSERT INTO p303_trace (quoi, cle, ancien_from, ancien_to)
SELECT 'version_fin', v.unit_version_id::text, v.valid_from, v.valid_to
  FROM unit_version v JOIN (SELECT DISTINCT dep FROM t303_div) d ON v.unit_id = 'L' || d.dep || '01@1945'
 WHERE v.periode @> DATE '1951-01-01';
UPDATE unit_version v SET valid_to = '1951-01-01'
  FROM p303_trace t WHERE t.quoi = 'version_fin' AND t.cle = v.unit_version_id::text;

-- les rattachements : modifiés en place, le reste inséré
INSERT INTO p303_trace (quoi, cle, ancien_unit, ancien_from, ancien_to)
SELECT 'membership_maj', membership_id::text, unit_id, valid_from, valid_to FROM t303_m;
DROP TABLE IF EXISTS t303_rang;
CREATE TEMP TABLE t303_rang AS
SELECT t.*, r.valid_from < '1951-01-01' AS avant,
       row_number() OVER (PARTITION BY t.membership_id ORDER BY lower(t.p)) AS k
  FROM t303_morceau t JOIN t303_m r USING (membership_id);
UPDATE membership m SET valid_to = '1951-01-01'
  FROM t303_m r WHERE r.membership_id = m.membership_id AND r.valid_from < '1951-01-01';
UPDATE membership m SET unit_id = r.cible, valid_from = lower(r.p), valid_to = upper(r.p)
  FROM t303_rang r WHERE r.membership_id = m.membership_id AND NOT r.avant AND r.k = 1;
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, cible, 'circo', lower(p), upper(p) FROM t303_rang WHERE avant OR k > 1
  RETURNING membership_id)
INSERT INTO p303_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p303_trace GROUP BY 1 ORDER BY 1;
\endif
\endif
\endif
-- fin du § 303
