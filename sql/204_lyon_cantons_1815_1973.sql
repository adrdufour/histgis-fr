-- ============================================================================
-- histgis — 204_lyon_cantons_1815_1973.sql : Lyon de 1815 à 1973, ce que
--           Gaudillère décrit et que la base n'avait pas
--           (`cartes/a_inscrire_en_base.md`, n° 279, points 1 à 5)
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour les \copy
--   psql -d histgis -f sql/204_lyon_cantons_1815_1973.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/204_lyon_cantons_1815_1973.sql
--   psql -d histgis -1 -v defaire=1 -f sql/204_lyon_cantons_1815_1973.sql
--   APRÈS `203`, AVANT `98` : les ancres des fractions `20464#43-G` et
--   `20464#64-13` (`cartes/coupes_ville_ancres.csv`) les référencent.
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995),
-- p. 520-527 (photos d'Adrien du 16 décembre 2026, transcription dans
-- `cartes/sorties/decoupes/69123_lyon/gaudillere/TRANSCRIPTION.md`).
--
-- CE QUE LA BASE AVAIT (17 décembre 2026) ET CE QUE CE FICHIER POSE
--
-- 1. VAISE, LA CROIX-ROUSSE, LA GUILLOTIÈRE AVANT 1852. Aucun atome : le sol
--    annexé le 24 mars 1852 (3 185 ha) n'était à personne, et la carte
--    dessinait à sa place les fractions de Lyon sur leur repli (4 371 ha,
--    huit cantons superposés). ANR les dessine (Cassini 38585, 11174, 16440 ;
--    `circo/lyon_annexees_1790_1852.csv`, tiré du GeoPackage du 22 avril 2026) :
--    leur union avec le Lyon de 1790 est EXACTEMENT le Lyon de 1852
--    (4 436 ha, différence symétrique nulle, aucun recouvrement).
--    Sur le modèle de `89` (les annexées de Paris) : atomes à `com_act = 3`,
--    sans `insee_geofla`, géométrie dans `atom_geom_anr` seulement.
--      * Vaise (38585) : 5e canton, 1815-1852 ;
--      * La Guillotière (16440) : 1er canton jusqu'à l'ordonnance du 24 juillet
--        1843, puis canton de La Guillotière (unité provisoire
--        `C69-La-Guillotiere`) jusqu'à l'annexion ;
--      * La Croix-Rousse « divisée entre 3ème et 4ème canton » : deux
--        FRACTIONS `11174#6913` (est, 59 ha) et `11174#6914` (ouest, 238 ha),
--        coupées par la ligne A-B telle que la découpe de 1852 de Lyon la
--        trace sur le même sol (`69123-1852-ab` : Grande-Rue et place de la
--        Croix-Rousse ; `circo/lyon_croix_rousse_1801.csv`). Chacune a son
--        polygone dans `atom_geom_anr` (source `anr+coupe_204`). PAS d'atome-
--        mère `11174` : une mère dessinée par ANR et sans rattachement
--        rendrait à chaque fraction la commune entière (`99`, règle
--        `mere_anr`), et la clé de découpe `A11174` ne tient pas dans
--        `coupe_ville.insee` (char(5)). Écart déclaré.
--
-- 2. LYON-7 ET LYON-8 n'existent qu'au décret du 22 juin 1854 et à celui du
--    6 juillet 1862 ; la base les posait dès 1815. Leurs rattachements de
--    canton commencent désormais à ces dates ; leurs rattachements de circo
--    antérieurs sont retirés.
--
-- 3. LE CANTON DE LA GUILLOTIÈRE 1843-1854. Après l'annexion de 1852, il est
--    une fraction de Lyon, `20464#43-G`, du 1852-01-01 (date où ANR fait
--    commencer le Lyon agrandi, voir `203`) au 22 juin 1854. La part de Lyon
--    au canton de Villeurbanne, `20464#6933`, ne commence qu'au 22 juin 1854
--    (elle commençait au 1er janvier 1852) et finit au 10 avril 1914. Le
--    passage au régime de 1914 (loi du 10 avril) est porté à cette date pour
--    TOUTES les fractions de Lyon (il était au 1er janvier) : les lignes
--    `69123-1867-*` valent jusqu'au 10 avril, les fractions doivent les suivre.
--
-- 4. LYON-1, 5 ET 10 DE 1941 À 1973 : la carte de 1914 vaut jusqu'en 1964
--    (Gaudillère p. 527) ; seuls ces trois cantons manquaient. LYON-13, créé
--    par le décret du 28 janvier 1964 (scission du 12e : Berliet, Santy,
--    Beauvisage), unité provisoire `C69-Lyon-13`, fraction `20464#64-13`,
--    jusqu'au 1973-09-23 comme les autres (rien en base de 1973 à 1999).
--    Circonscriptions 1958-1973 (Gaudillère p. 526, ordonnance 58-945) :
--    1re = 1er, 10e, 12e ; 2e = 5e, 6e. Le 13e est pris au 12e : 1re
--    (une scission de canton ne déplace pas une limite de circonscription).
--
-- 5. LES CIRCONSCRIPTIONS DE 1831-1848 (Gaudillère p. 520) : 1 = La
--    Guillotière, 1er, 2e ; 2 = La Croix-Rousse, 4e, 3e ; 3 = Vaise, 5e, 6e.
--    La base mettait tout Lyon dans la 1re et n'avait ni la 2e ni la 3e de
--    1831 : `69-02@1831` et `69-03@1831` sont créées (provisoires, comme
--    `69-01@1831`). Les trois communes suivent leur canton aux autres
--    périodes : collège de Lyon (1815-1820), 1re (1820-1831), liste
--    départementale (1848-1852).
--
-- Réversible, rejouable : `p204_trace` (créations), `p204_modif` (rattachements
-- modifiés, valeurs d'avant), `p204_retire` (rattachements retirés). Un rejeu
-- sous `appliquer` rend tout puis repose, SANS retirer les deux fractions de
-- Lyon (leurs ancres partiraient avec, ON DELETE CASCADE) ; `defaire` retire
-- tout, atomes compris : rejouer alors `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p204_trace (
    quoi text NOT NULL,           -- unit | unit_version | atom | geom_anr | atom_geom | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p204_modif (
    membership_id bigint PRIMARY KEY,
    unit_id    text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    modifie    timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p204_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

-- ---------------------------------------------------------------------------
-- 0. Ce que ce fichier pose, en tables
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t204_anr;
CREATE TEMP TABLE t204_anr (id_com text, namecom text, poly_id text, startdt text, enddt text, wkt text);
\copy t204_anr FROM 'circo/lyon_annexees_1790_1852.csv' WITH (FORMAT csv, HEADER true)
DROP TABLE IF EXISTS t204_cr;
CREATE TEMP TABLE t204_cr (atom_id text, note text, wkt text);
\copy t204_cr FROM 'circo/lyon_croix_rousse_1801.csv' WITH (FORMAT csv, HEADER true)

-- les atomes : (atom_id, cassini, fraction, com_act, insee_geofla)
DROP TABLE IF EXISTS t204_atom;
CREATE TEMP TABLE t204_atom (atom_id text, cassini text, fraction boolean, com_act smallint, insee text);
INSERT INTO t204_atom VALUES
    ('38585',       '38585', false, 3,    NULL),     -- Vaise
    ('16440',       '16440', false, 3,    NULL),     -- La Guillotière
    ('11174#6913',  '11174', true,  3,    NULL),     -- La Croix-Rousse, est (3e canton)
    ('11174#6914',  '11174', true,  3,    NULL),     -- La Croix-Rousse, ouest (4e canton)
    ('20464#43-G',  '20464', true,  NULL, '69123'),  -- canton de La Guillotière, 1852-1854
    ('20464#64-13', '20464', true,  NULL, '69123');  -- Lyon-13, 1964

-- les unités : (unit_id, niveau, code, regime, segment, nom, du, au)
DROP TABLE IF EXISTS t204_unit;
CREATE TEMP TABLE t204_unit (unit_id text, niveau text, code text, regime text, segment smallint,
                             nom text, du date, au date);
INSERT INTO t204_unit VALUES
    ('C69-La-Guillotiere', 'canton', 'C69-La-Guillotiere', NULL, NULL, 'La Guillotière',
     '1843-07-24', '1854-06-22'),
    ('C69-Lyon-13', 'canton', 'C69-Lyon-13', NULL, NULL, 'Lyon-13', '1964-01-28', '1973-09-23'),
    ('69-02@1831', 'circo', '69-02', 'uninominal', 1831, 'Rhône 2e circonscription', '1831-01-01', '1848-01-01'),
    ('69-03@1831', 'circo', '69-03', 'uninominal', 1831, 'Rhône 3e circonscription', '1831-01-01', '1848-01-01');

-- les rattachements posés : (atom_id, unit_id, niveau, du, au)
DROP TABLE IF EXISTS t204_rat;
CREATE TEMP TABLE t204_rat (atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t204_rat VALUES
    -- point 1 : les trois communes, cantons
    ('38585',       '6915',               'canton', '1815-01-01', '1852-01-01'),
    ('16440',       '6911',               'canton', '1815-01-01', '1843-07-24'),
    ('16440',       'C69-La-Guillotiere', 'canton', '1843-07-24', '1852-01-01'),
    ('11174#6913',  '6913',               'canton', '1815-01-01', '1852-01-01'),
    ('11174#6914',  '6914',               'canton', '1815-01-01', '1852-01-01'),
    -- point 1 et 5 : les trois communes, circonscriptions
    ('38585',       '69-Lyon@1815',       'circo',  '1815-01-01', '1820-01-01'),
    ('16440',       '69-Lyon@1815',       'circo',  '1815-01-01', '1820-01-01'),
    ('11174#6913',  '69-Lyon@1815',       'circo',  '1815-01-01', '1820-01-01'),
    ('11174#6914',  '69-Lyon@1815',       'circo',  '1815-01-01', '1820-01-01'),
    ('38585',       '69-01@1820',         'circo',  '1820-01-01', '1831-01-01'),
    ('16440',       '69-01@1820',         'circo',  '1820-01-01', '1831-01-01'),
    ('11174#6913',  '69-01@1820',         'circo',  '1820-01-01', '1831-01-01'),
    ('11174#6914',  '69-01@1820',         'circo',  '1820-01-01', '1831-01-01'),
    ('38585',       '69-03@1831',         'circo',  '1831-01-01', '1848-01-01'),
    ('16440',       '69-01@1831',         'circo',  '1831-01-01', '1848-01-01'),
    ('11174#6913',  '69-02@1831',         'circo',  '1831-01-01', '1848-01-01'),
    ('11174#6914',  '69-02@1831',         'circo',  '1831-01-01', '1848-01-01'),
    ('38585',       'L6901@1848',         'circo',  '1848-01-01', '1852-01-01'),
    ('16440',       'L6901@1848',         'circo',  '1848-01-01', '1852-01-01'),
    ('11174#6913',  'L6901@1848',         'circo',  '1848-01-01', '1852-01-01'),
    ('11174#6914',  'L6901@1848',         'circo',  '1848-01-01', '1852-01-01'),
    -- point 3 : le canton de La Guillotière dans Lyon (pas de circo : de 1852
    -- à 1863, Lyon n'a au niveau circo que ses fractions `#52-*`, voir 203)
    ('20464#43-G',  'C69-La-Guillotiere', 'canton', '1852-01-01', '1854-06-22'),
    -- point 4 : Lyon-1, 5, 10 de 1941 à 1973, Lyon-13
    ('20464#6911',  '6911',               'canton', '1941-01-01', '1973-09-23'),
    ('20464#6915',  '6915',               'canton', '1941-01-01', '1973-09-23'),
    ('20464#6920',  '6920',               'canton', '1941-01-01', '1973-09-23'),
    ('20464#64-13', 'C69-Lyon-13',        'canton', '1964-01-28', '1973-09-23'),
    ('20464#6911',  'L6901@1945',         'circo',  '1945-01-01', '1958-01-01'),
    ('20464#6915',  'L6901@1945',         'circo',  '1945-01-01', '1958-01-01'),
    ('20464#6920',  'L6901@1945',         'circo',  '1945-01-01', '1958-01-01'),
    ('20464#6911',  '69-01@1958',         'circo',  '1958-01-01', '1973-01-01'),
    ('20464#6915',  '69-02@1958',         'circo',  '1958-01-01', '1973-01-01'),
    ('20464#6920',  '69-01@1958',         'circo',  '1958-01-01', '1973-01-01'),
    ('20464#64-13', '69-01@1958',         'circo',  '1964-01-28', '1973-01-01'),
    ('20464#6911',  '69-01@1973',         'circo',  '1973-01-01', '1973-09-23'),
    ('20464#6915',  '69-02@1973',         'circo',  '1973-01-01', '1973-09-23'),
    ('20464#6920',  '69-01@1973',         'circo',  '1973-01-01', '1973-09-23'),
    ('20464#64-13', '69-01@1973',         'circo',  '1973-01-01', '1973-09-23');

-- les rattachements modifiés : la ligne d'avant (atom, unité, niveau, du, au),
-- et ce qu'elle devient (unité, du, au). `retreint` : la nouvelle période est
-- dans l'ancienne — ces lignes passent les premières (contrainte d'exclusion).
DROP TABLE IF EXISTS t204_mod;
CREATE TEMP TABLE t204_mod (atom_id text, niveau text, unit_id text, du date, au date,
                            n_unit text, n_du date, n_au date);
INSERT INTO t204_mod VALUES
    -- point 2
    ('20464#6917', 'canton', '6917', '1815-01-01', '1870-01-01', '6917', '1854-06-22', '1870-01-01'),
    ('20464#6918', 'canton', '6918', '1815-01-01', '1870-01-01', '6918', '1862-07-06', '1870-01-01'),
    -- point 3
    ('20464#6933', 'canton', '6933', '1852-01-01', '1870-01-01', '6933', '1854-06-22', '1870-01-01'),
    ('20464#6933', 'canton', '6933', '1870-01-01', '1914-01-01', '6933', '1870-01-01', '1914-04-10'),
    -- point 5 : 1831-1848
    ('20464#6913', 'circo', '69-01@1831', '1831-01-01', '1848-01-01', '69-02@1831', '1831-01-01', '1848-01-01'),
    ('20464#6914', 'circo', '69-01@1831', '1831-01-01', '1848-01-01', '69-02@1831', '1831-01-01', '1848-01-01'),
    ('20464#6915', 'circo', '69-01@1831', '1831-01-01', '1848-01-01', '69-03@1831', '1831-01-01', '1848-01-01'),
    ('20464#6916', 'circo', '69-01@1831', '1831-01-01', '1848-01-01', '69-03@1831', '1831-01-01', '1848-01-01');
-- point 3 : le passage de 1914 au 10 avril, pour les douze fractions
INSERT INTO t204_mod
SELECT '20464#' || k, 'canton', k, '1870-01-01', '1914-01-01', k, '1870-01-01', '1914-04-10'
  FROM generate_series(6911, 6918) k;
INSERT INTO t204_mod
SELECT '20464#' || k, 'canton', k, '1914-01-01', '1941-01-01', k, '1914-04-10', '1941-01-01'
  FROM generate_series(6911, 6922) k;

-- les rattachements retirés (point 2 et 3) : circonscriptions de Lyon-7 avant
-- 1854, de Lyon-8 avant 1862, et de la part « Villeurbanne » avant 1854
DROP TABLE IF EXISTS t204_ret;
CREATE TEMP TABLE t204_ret (atom_id text, niveau text, avant date);
INSERT INTO t204_ret VALUES
    ('20464#6917', 'circo', '1854-06-22'),
    ('20464#6918', 'circo', '1862-07-06'),
    ('20464#6933', 'circo', '1854-06-22');

-- ---------------------------------------------------------------------------
-- 1. Rendre le passage précédent (sous appliquer et defaire)
-- ---------------------------------------------------------------------------
\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p204_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p204_trace WHERE quoi = 'membership';
-- les modifiées : d'abord celles dont l'ancienne période est dans la nouvelle
-- (on les rétrécit), puis les autres (on les élargit)
UPDATE membership m SET unit_id = d.unit_id, valid_from = d.valid_from, valid_to = d.valid_to
  FROM p204_modif d
 WHERE d.membership_id = m.membership_id
   AND daterange(d.valid_from, d.valid_to) <@ m.periode;
UPDATE membership m SET unit_id = d.unit_id, valid_from = d.valid_from, valid_to = d.valid_to
  FROM p204_modif d
 WHERE d.membership_id = m.membership_id
   AND (m.unit_id, m.valid_from, m.valid_to) IS DISTINCT FROM (d.unit_id, d.valid_from, d.valid_to);
DELETE FROM p204_modif;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p204_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p204_retire;
DELETE FROM unit_version v USING p204_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM p204_trace WHERE quoi = 'unit_version';
DELETE FROM unit u USING p204_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p204_trace WHERE quoi = 'unit';
\echo '=== Passage précédent rendu (rattachements, unités).'
\endif

\if :{?defaire}
DELETE FROM atom_geom_anr g USING p204_trace t WHERE t.quoi = 'geom_anr' AND t.cle = g.atom_id || '|' || g.periode::text;
DELETE FROM atom a USING p204_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p204_trace;
\echo '=== Défait, atomes compris. Rejouer 98 sous appliquer.'
\else

\if :{?appliquer}
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p204_trace GROUP BY 1 UNION ALL
SELECT 'modifiés', count(*) FROM p204_modif UNION ALL
SELECT 'retirés', count(*) FROM p204_retire ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 2. Prérequis
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int; r record;
BEGIN
    -- À blanc sur une base déjà posée : les prérequis décrivent l'état d'avant,
    -- ils ne se vérifient plus (sous `appliquer`, le § 1 a tout rendu).
    IF EXISTS (SELECT 1 FROM p204_trace WHERE quoi = 'membership') THEN
        RAISE NOTICE 'Base déjà posée par 204 : prérequis non vérifiés à blanc.';
        RETURN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '20464#6911' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 20464#6911 et sa géométrie partagée absents.';
    END IF;
    IF (SELECT count(*) FROM t204_anr) <> 4 OR (SELECT count(*) FROM t204_cr) <> 2 THEN
        RAISE EXCEPTION 'PRÉREQUIS : les deux CSV circo/lyon_*.csv (4 et 2 lignes attendues).';
    END IF;
    -- les atomes : absents, ou posés par ce fichier
    SELECT count(*) INTO n FROM atom a JOIN t204_atom t USING (atom_id)
     WHERE a.atom_id NOT IN (SELECT cle FROM p204_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% atome(s) de t204_atom existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom a WHERE a.cassini IN ('38585', '16440', '11174')
       AND a.atom_id NOT IN (SELECT cle FROM p204_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION 'la base connaît déjà % atome(s) de Vaise, La Croix-Rousse ou La Guillotière', n; END IF;
    -- les unités : absentes (le § 1 a rendu celles de ce fichier)
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t204_unit);
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) de t204_unit existent hors trace', n; END IF;
    -- les unités référencées existent (hors celles de ce fichier)
    FOR r IN SELECT DISTINCT unit_id, niveau FROM t204_rat
              WHERE unit_id NOT IN (SELECT unit_id FROM t204_unit)
                AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t204_rat.unit_id
                                   AND u.niveau = t204_rat.niveau) LOOP
        RAISE EXCEPTION 'PRÉREQUIS : unité % (%) absente', r.unit_id, r.niveau;
    END LOOP;
    -- chaque modification vise exactement une ligne
    FOR r IN SELECT d.*, (SELECT count(*) FROM membership m
                           WHERE m.atom_id = d.atom_id AND m.niveau = d.niveau AND m.unit_id = d.unit_id
                             AND m.valid_from = d.du AND m.valid_to = d.au) AS n
               FROM t204_mod d LOOP
        IF r.n <> 1 THEN
            RAISE EXCEPTION 'MODIFICATION SANS CIBLE UNIQUE : % % % [%, %) — % ligne(s)',
                r.atom_id, r.niveau, r.unit_id, r.du, r.au, r.n;
        END IF;
    END LOOP;
    -- les rattachements posés ne chevauchent rien (hors lignes modifiées ou retirées)
    SELECT count(*) INTO n FROM t204_rat p JOIN membership m
        ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au)
     WHERE NOT EXISTS (SELECT 1 FROM t204_mod d WHERE d.atom_id = m.atom_id AND d.niveau = m.niveau
                          AND d.du = m.valid_from AND d.unit_id = m.unit_id);
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) à poser en chevauchent un autre', n; END IF;
END $$;

\echo '=== Rattachements à retirer (attendu : 9 au premier passage)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m JOIN t204_ret r
    ON r.atom_id = m.atom_id AND r.niveau = m.niveau AND m.valid_from < r.avant
 ORDER BY 1, 3;
\echo '=== Rattachements à modifier (attendu : 28)'
SELECT count(*) FROM t204_mod;

-- ---------------------------------------------------------------------------
-- 3. La pose
-- ---------------------------------------------------------------------------
\if :{?appliquer}
-- 3 a. retraits
WITH del AS (
    DELETE FROM membership m USING t204_ret r
     WHERE r.atom_id = m.atom_id AND r.niveau = m.niveau AND m.valid_from < r.avant
    RETURNING m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p204_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT * FROM del ON CONFLICT DO NOTHING;
DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM membership m JOIN t204_ret r
        ON r.atom_id = m.atom_id AND r.niveau = m.niveau AND m.periode && daterange(NULL, r.avant);
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) de circo à cheval sur 1854 ou 1862 : à couper à la main', n; END IF;
END $$;

-- 3 b. unités (avant les modifications, qui les référencent)
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, niveau, '69', code, regime, segment, nom, true FROM t204_unit
    RETURNING unit_id)
INSERT INTO p204_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t204_unit
    RETURNING unit_version_id)
INSERT INTO p204_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

-- 3 c. modifications : les rétrécies d'abord, puis les autres
DO $$
DECLARE r record; mid bigint;
BEGIN
    FOR r IN SELECT d.*, daterange(d.n_du, d.n_au) <@ daterange(d.du, d.au) AS retreint
               FROM t204_mod d ORDER BY 9 DESC, d.atom_id, d.du LOOP
        SELECT membership_id INTO mid FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = r.niveau AND m.unit_id = r.unit_id
           AND m.valid_from = r.du AND m.valid_to = r.au;
        INSERT INTO p204_modif (membership_id, unit_id, valid_from, valid_to)
        VALUES (mid, r.unit_id, r.du, r.au);
        UPDATE membership SET unit_id = r.n_unit, valid_from = r.n_du, valid_to = r.n_au
         WHERE membership_id = mid;
    END LOOP;
END $$;

-- 3 d. atomes et géométries (gardés d'un passage à l'autre)
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT atom_id, cassini, fraction, com_act, insee FROM t204_atom t
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
    RETURNING atom_id)
INSERT INTO p204_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

-- Vaise et La Guillotière : leurs fenêtres ANR, telles quelles (années
-- entières, semi-ouvertes, comme `82` ; aucune n'a de variante dans
-- `anr_variante`)
WITH ins AS (
    INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
    SELECT s.id_com,
           daterange(make_date(s.startdt::numeric::int, 1, 1), make_date(s.enddt::numeric::int, 1, 1), '[)'),
           ST_Multi(ST_SetSRID(ST_GeomFromText(s.wkt), 2154)), s.poly_id, false, 'anr'
      FROM t204_anr s
     WHERE s.id_com IN ('38585', '16440')
       AND NOT EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = s.id_com)
    RETURNING atom_id, periode)
INSERT INTO p204_trace (quoi, cle) SELECT 'geom_anr', atom_id || '|' || periode::text FROM ins;
-- La Croix-Rousse : ses deux moitiés, sur la fenêtre de son polygone ANR
WITH ins AS (
    INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
    SELECT c.atom_id, daterange('1790-01-01', '1852-01-01', '[)'),
           ST_Multi(ST_SetSRID(ST_GeomFromText(c.wkt), 2154)),
           s.poly_id || '#' || right(c.atom_id, 4), false, 'anr+coupe_204'
      FROM t204_cr c CROSS JOIN t204_anr s
     WHERE s.id_com = '11174'
       AND NOT EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = c.atom_id)
    RETURNING atom_id, periode)
INSERT INTO p204_trace (quoi, cle) SELECT 'geom_anr', atom_id || '|' || periode::text FROM ins;
-- les deux fractions de Lyon : la géométrie partagée de leurs sœurs
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true
  FROM t204_atom t CROSS JOIN atom_geom g
 WHERE g.atom_id = '20464#6911' AND t.cassini = '20464'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = t.atom_id);

-- 3 e. rattachements
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t204_rat
    RETURNING membership_id)
INSERT INTO p204_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom_anr; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p204_trace GROUP BY 1 UNION ALL
SELECT 'modifiés', count(*) FROM p204_modif UNION ALL
SELECT 'retirés', count(*) FROM p204_retire ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 4. Recette
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette 1 : Lyon et ses trois voisines, cantons, à six dates'
SELECT d.d, string_agg(m.atom_id || '→' || coalesce(v.nom, m.unit_id), ', ' ORDER BY m.atom_id) AS cantons
  FROM (VALUES (DATE '1830-06-01'), (DATE '1845-06-01'), (DATE '1853-06-01'), (DATE '1858-06-01'),
               (DATE '1914-02-01'), (DATE '1965-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d AND m.niveau = 'canton'
  JOIN atom a ON a.atom_id = m.atom_id
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> d.d
 WHERE a.cassini IN ('20464', '38585', '16440', '11174')
 GROUP BY d.d ORDER BY d.d;
\echo ''
\echo '=== Recette 2 : circonscriptions en 1840 (attendu : 1re = 1er, 2e, Guillotière ; 2e = 3e, 4e, Croix-Rousse ; 3e = 5e, 6e, Vaise)'
SELECT m.unit_id, string_agg(m.atom_id, ', ' ORDER BY m.atom_id)
  FROM membership m JOIN atom a USING (atom_id)
 WHERE m.periode @> DATE '1840-06-01' AND m.niveau = 'circo'
   AND a.cassini IN ('20464', '38585', '16440', '11174')
 GROUP BY 1 ORDER BY 1;
\echo ''
\echo '=== Recette 3 : le sol de 1840 (attendu : 4 436 ha, comme le Lyon de 1852)'
SELECT round((ST_Area(ST_Union(g.geom)) / 1e4)::numeric) AS ha,
       round(((sum(ST_Area(g.geom)) - ST_Area(ST_Union(g.geom))) / 1e4)::numeric, 3) AS recouvrement_ha
  FROM atom_geom_anr g
 WHERE g.periode @> DATE '1840-06-01'
   AND g.atom_id IN ('20464', '38585', '16440', '11174#6913', '11174#6914');

\endif
