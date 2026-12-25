-- ============================================================================
-- histgis — lyon.sql : Lyon : cantons et circonscriptions de 1815 à 2012
--
-- 5 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=203 -f sql/lyon.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 203  Lyon partagée entre les 1re et 2e
--          (ancien 203_lyon_circo_1852_1863.sql)
--   § 204  Lyon de 1815 à 1973, ce que
--          (ancien 204_lyon_cantons_1815_1973.sql)
--   § 205  les treize cantons de Lyon de 1973
--          (ancien 205_lyon_cantons_1973_1999.sql)
--   § 206  les quatre circonscriptions de Lyon
--          (ancien 206_lyon_circo_1986_2012.sql)
--   § 207  les circonscriptions de Lyon de
--          (ancien 207_lyon_circo_1863_1870.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'lyon.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (203, 204, 205, 206, 207).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '203' AS _e203,
       :'etape' = '204' AS _e204,
       :'etape' = '205' AS _e205,
       :'etape' = '206' AS _e206,
       :'etape' = '207' AS _e207,
       :'etape' IN ('203', '204', '205', '206', '207') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans lyon.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 203 — ancien 203_lyon_circo_1852_1863.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e203
-- ============================================================================
-- histgis — lyon.sql § 203 : Lyon partagée entre les 1re et 2e
--           circonscriptions du Rhône de 1852 à 1863, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=203 -f sql/lyon.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=203 -f sql/lyon.sql
--   psql -d histgis -1 -v defaire=1 -v etape=203 -f sql/lyon.sql
--   puis : les lignes `69123-c52-*` et leurs ancres (niveau circo), par
--          `cartes/sorties/decoupes/69123_lyon/passe_c52.sh --ecrire`, et
--          psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995), p. 521
-- et 522 (photos d'Adrien du 16 décembre 2026, transcription dans
-- `cartes/sorties/decoupes/69123_lyon/gaudillere/TRANSCRIPTION.md`) :
--
--   1852-1857  « Le 2ème canton est divisé selon la ligne suivante : rues
--              P. Chenavard, de Brest, E. Zola. » Le décret avait prévu de
--              couper aussi le 1er canton (rue Victor-Hugo) ; un arrêté du préfet
--              (B.O.D. du 18 février 1852) l'a mis tout entier dans la 1re.
--              Carte : 1 = Vaise, 5e, 6e, La Croix-Rousse, 4e, partie ouest du
--              2e, 1er ; 2 = 3e canton, partie est du 2e, La Guillotière.
--   1857-1863  « Il s'agit des mêmes limites législatives qu'en 1852 » ; 2 = 3e,
--              partie est du 2e, 7e (et la partie de Lyon au canton de
--              Villeurbanne).
--
-- LA BASE (17 décembre 2026). Les huit fractions cantonales `20464#6911` à
-- `#6918` sont toutes rattachées à la 1re circonscription (69-01@1852,
-- 69-01@1857), et la part de Lyon au canton de Villeurbanne, `20464#6933`, à la
-- 3e en 1852-1857 (69-03@1852) puis à la 2e (69-02@1857). Gaudillère met la
-- rive gauche dans la 2e dès 1852 : les quatre communes de l'Isère rattachées
-- au Rhône en 1852 votaient encore dans l'Isère en février 1852, mais la part
-- de Lyon, elle, est la Guillotière.
--
-- LE MODÈLE — celui de `193` (Aix 2012) et `189` (Marseille) : deux FRACTIONS
-- de la commune, `20464#52-1` (ouest, 1re) et `20464#52-2` (est, 2e), même
-- `cassini` 20464, même géométrie partagée que les fractions cantonales, deux
-- rattachements de niveau `circo` chacune (1852-1857 et 1857-1863), et des
-- lignes de niveau `circo` dans `cartes/coupes_ville_circo.csv` : Saône, K-L,
-- A-B de 1801, Chenavard - Brest - Zola, C-D de 1801, Rhône. Sept morceaux,
-- quatre à la 1re (rive droite, 4e, ouest du 2e, 1er), trois à la 2e (3e, est
-- du 2e, rive gauche).
--
-- CE QUI EST RETIRÉ. Les rattachements de circo de toutes les fractions
-- cantonales de Lyon (`20464#69..`) sur 1852-01-01 - 1863-01-01 : une ville
-- coupée à deux niveaux ne garde au niveau circo que ses fractions de circo
-- (`99` § a les grouperait avec elles). 18 rattachements, gardés dans
-- `p203_retire` pour `defaire`. Les fractions cantonales gardent leurs cantons.
--
-- AVANT `98` : les ancres des lignes `69123-c52-*` référencent les fractions.
-- Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient avec) :
-- seulement leurs rattachements.
--
-- Réversible, rejouable : `p203_trace`, `p203_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1852-01-01'
\set au '1863-01-01'

CREATE TABLE IF NOT EXISTS p203_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p203_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t203_rat;
CREATE TEMP TABLE t203_rat (atom_id text, unit_id text, valid_from date, valid_to date);
INSERT INTO t203_rat VALUES
    ('20464#52-1', '69-01@1852', '1852-01-01', '1857-01-01'),
    ('20464#52-1', '69-01@1857', '1857-01-01', '1863-01-01'),
    ('20464#52-2', '69-02@1852', '1852-01-01', '1857-01-01'),
    ('20464#52-2', '69-02@1857', '1857-01-01', '1863-01-01');

\if :{?defaire}
DELETE FROM membership m USING p203_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p203_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p203_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p203_retire;
DELETE FROM p203_trace;
\echo '=== Trace rembobinée, rattachements de circo des fractions cantonales rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p203_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p203_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p203_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p203_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '20464#6911' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 20464#6911 et sa géométrie partagée absents.';
    END IF;
    SELECT count(DISTINCT unit_id) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t203_rat);
    IF n <> 4 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 69-0k@1852 / @1857 sur 4', n; END IF;
    -- les deux fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t203_rat)
       AND atom_id NOT IN (SELECT cle FROM p203_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 20464#52-… existent hors trace', n; END IF;
    -- Lyon au niveau circo sur la fenêtre : rien d'autre que les fractions cantonales 20464#69..
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.niveau = 'circo'
       AND m.periode && daterange('1852-01-01', '1863-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t203_rat)
       AND m.atom_id !~ '^20464#69[0-9][0-9]$';
    IF n > 0 THEN RAISE EXCEPTION 'LYON A % AUTRE(S) RATTACHEMENT(S) DE CIRCO EN 1852-1863', n; END IF;
    -- aucun rattachement à retirer ne déborde de la fenêtre (on ne coupe pas de période)
    SELECT count(*) INTO n FROM membership m
     WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo'
       AND m.periode && daterange('1852-01-01', '1863-01-01')
       AND NOT (m.periode <@ daterange('1852-01-01', '1863-01-01'));
    IF n > 0 THEN RAISE EXCEPTION '% RATTACHEMENT(S) DE CIRCO À CHEVAL SUR 1852 OU 1863 : à couper à la main', n; END IF;
END $$;

\echo '=== Rattachements de circo à retirer (attendu : 18 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY m.valid_from, 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo'
       AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p203_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT DISTINCT atom_id, '20464', true, '69123' FROM t203_rat f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p203_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM (SELECT DISTINCT atom_id FROM t203_rat) f CROSS JOIN atom_geom g
 WHERE g.atom_id = '20464#6911'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t203_rat
    RETURNING membership_id)
INSERT INTO p203_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p203_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p203_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Lyon au niveau circo aux 1853-06-01 et 1860-06-01 (attendu : 20464#52-1 dans la 1re, 20464#52-2 dans la 2e, rien d''autre)'
SELECT d.d, m.atom_id, m.unit_id FROM (VALUES (DATE '1853-06-01'), (DATE '1860-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d AND m.niveau = 'circo'
  JOIN atom a USING (atom_id)
 WHERE a.cassini = '20464'
 ORDER BY 1, 2;

\endif
-- fin du § 203
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 204 — ancien 204_lyon_cantons_1815_1973.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e204
-- ============================================================================
-- histgis — lyon.sql § 204 : Lyon de 1815 à 1973, ce que
--           Gaudillère décrit et que la base n'avait pas
--           (`cartes/a_inscrire_en_base.md`, n° 279, points 1 à 5)
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour les \copy
--   psql -d histgis -v etape=204 -f sql/lyon.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=204 -f sql/lyon.sql
--   psql -d histgis -1 -v defaire=1 -v etape=204 -f sql/lyon.sql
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
--    périodes : collège de Lyon (1815-1820), 1re (1820-1831 ; La
--    Guillotière, du 1er canton, dans la 2e : `avant_1945.sql § 268`), liste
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
    ('16440',       '69-02@1820',         'circo',  '1820-01-01', '1831-01-01'),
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
-- 0 bis. DEUX PASSAGES DANS LA CHAÎNE (19 décembre 2026), comme `189`
--
-- Les rattachements de circonscription de Lyon-1, 5, 10, 12 et 13 visent
-- `L6901@1945` (créée par `209`), `69-01@1958`, `69-02@1958` (`113`) et
-- `69-01@1973`, `69-02@1973` (`161`). Ces trois fichiers passent APRÈS `98`,
-- et celui-ci AVANT (les ancres de `98` référencent ses fractions) : la
-- reconstruction s'arrêtait ici, « PRÉREQUIS : unité … absente ». Le premier
-- passage (`-v appliquer=1`) remet donc à plus tard ceux dont l'unité n'existe
-- pas encore (§ 1 bis). Le second (`-v complet=1 -v appliquer=1`, en fin de
-- chaîne) ne rend ni ne refait rien d'autre : il pose ce qui manque, sans
-- toucher aux passes jouées entre les deux. Un rattachement que la base porte
-- déjà à l'identique est compté comme fait ; tout autre chevauchement est
-- refusé. Sur une base où toutes les unités existent, le premier passage ne
-- remet rien et le second ne trouve rien.
-- ---------------------------------------------------------------------------
\if :{?complet}
DROP TABLE IF EXISTS t204_tardif;
CREATE TEMP TABLE t204_tardif AS
SELECT r.* FROM t204_rat r
 WHERE r.unit_id NOT IN (SELECT unit_id FROM t204_unit)
   AND NOT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id AND m.niveau = r.niveau
                      AND m.valid_from = r.du AND m.valid_to = r.au);
\echo '=== Second passage : rattachements à poser'
SELECT * FROM t204_tardif ORDER BY 1, 4;
DO $$
DECLARE n int; r record;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p204_trace WHERE quoi = 'atom') THEN
        RAISE EXCEPTION 'SECOND PASSAGE sans premier : jouer d''abord 204 sous appliquer.';
    END IF;
    FOR r IN SELECT DISTINCT unit_id, niveau FROM t204_tardif t
              WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = t.niveau) LOOP
        RAISE EXCEPTION 'SECOND PASSAGE : unité % (%) toujours absente', r.unit_id, r.niveau;
    END LOOP;
    SELECT count(*) INTO n FROM t204_tardif p JOIN membership m
        ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au);
    IF n > 0 THEN RAISE EXCEPTION 'SECOND PASSAGE : % rattachement(s) à poser en chevauchent un autre', n; END IF;
END $$;
\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t204_tardif
    RETURNING membership_id)
INSERT INTO p204_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p204_trace GROUP BY 1 ORDER BY 1;
\endif
\else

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
-- 1 bis. Premier passage : les rattachements dont l'unité n'existe pas encore
-- (voir « DEUX PASSAGES » au § 0 bis) sont remis au second, et listés.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t204_differe;
CREATE TEMP TABLE t204_differe AS
SELECT r.* FROM t204_rat r
 WHERE r.unit_id NOT IN (SELECT unit_id FROM t204_unit)
   AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.unit_id AND u.niveau = r.niveau);
DELETE FROM t204_rat r USING t204_differe d
 WHERE d.atom_id = r.atom_id AND d.unit_id = r.unit_id AND d.niveau = r.niveau AND d.du = r.du;
\echo '=== Rattachements remis au second passage (unité pas encore créée ; aucun hors chaîne)'
SELECT * FROM t204_differe ORDER BY 1, 4;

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
\endif
-- fin du § 204
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 205 — ancien 205_lyon_cantons_1973_1999.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e205
-- ============================================================================
-- histgis — lyon.sql § 205 : les treize cantons de Lyon de 1973
--           à 1999, et leurs circonscriptions de 1973 à 1986
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=205 -f sql/lyon.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=205 -f sql/lyon.sql
--   psql -d histgis -1 -v defaire=1 -v etape=205 -f sql/lyon.sql
--   APRÈS `204` (Lyon-13 et Lyon-1, 5, 10 y sont posés jusqu'au 1973-09-23).
--
-- LE TROU. Les fractions cantonales de Lyon (`20464#6911` à `#6922`, `#64-13`)
-- s'arrêtaient toutes au 1973-09-23, première date conventionnelle des
-- compositions de 1973 (`75`), et rien ne prenait la suite avant 1999, où les
-- atomes d'arrondissement `A69381` à `A69389` entrent dans le pseudo-canton
-- 6999. Lyon était blanche sur la carte des cantons de 1973 à 1998, et ses cinq
-- circonscriptions (69-01 à 69-05@1973) vides de 1973 à 1986.
--
-- LA CARTE DE 1964 VAUT JUSQU'EN 1999. Aucun acte ne touche Lyon entre le
-- décret du 12 août 1964 et la décision du Conseil d'État du 6 janvier 1999
-- (n° 178.608, suppression du 2e canton) suivie du décret du 28 février 2000
-- (renumérotation et redécoupage) :
--   * les trois décrets du Rhône de la période, lus dans les JO du dépôt, ne
--     nomment que des communes de banlieue : 73-671 (Vénissieux, Oullins ;
--     `jorf_txt/JORF_19730717_164`), 82-66 (Saint-Priest, Décines, Caluire,
--     Bron, Vaulx, Vénissieux-Nord et -Sud, Villeurbanne ;
--     `JORF_19820122_18`), 85-75 (Sainte-Foy, Irigny, Saint-Fons, Tassin ;
--     `JORF_19850123_19`) ;
--   * Gaudillère (1995), p. 527 : « Découpage cantonal depuis 1964 », trois
--     modifications seulement depuis 1958, toutes de 1963-1964 ; et sa note de
--     1986 coupe les 1er, 5e, 12e et 13e cantons : il y en a TREIZE en 1986 ;
--   * Wikipédia, « Liste des cantons du Rhône » (historique, lu dans
--     `cantons/wikipedia/changements_wikipedia.csv`, lignes 87 à 93) : rien
--     pour Lyon entre 1964 et 1999.
-- Les quatorze codes du COG de 1999 (Lyon-I à Lyon-XIV, 6936, 6954, 6955) sont
-- ceux du découpage de 2000 : ils ne disent rien de 1973-1999. Les lignes
-- `69123-1964b-*` valent déjà jusqu'au 1999-01-01, avec leurs treize ancres.
--
-- CE QUI EST POSÉ. Pour chaque fraction, un rattachement de canton du
-- 1973-09-23 au 1999-01-01 (même unité qu'avant), et un rattachement de circo
-- du 1973-09-23 au 1986-11-24 dans la circonscription de 1973 qu'elle avait au
-- 1er janvier 1973 (le régime de 1973 court jusqu'au 1986-11-24, voir
-- `unit_version`). Un nom pour l'unité provisoire `C69-Lyon-13` sur la période.
-- Les circonscriptions de 1986-1999 ne sont PAS posées (n° 279, point 5).
--
-- Réversible, rejouable : `p205_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p205_trace (
    quoi text NOT NULL,           -- unit_version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\set du '1973-09-23'
\set au_canton '1999-01-01'
\set au_circo '1986-11-24'

DROP TABLE IF EXISTS t205_frac;
CREATE TEMP TABLE t205_frac AS
SELECT m.atom_id, m.unit_id
  FROM membership m
 WHERE m.atom_id ~ '^20464#(69(1[1-9]|2[0-2])|64-13)$'
   AND m.niveau = 'canton' AND m.valid_to = DATE :'du';

DROP TABLE IF EXISTS t205_circo;
CREATE TEMP TABLE t205_circo AS
SELECT m.atom_id, m.unit_id
  FROM membership m
 WHERE m.atom_id ~ '^20464#(69(1[1-9]|2[0-2])|64-13)$'
   AND m.niveau = 'circo' AND m.unit_id ~ '^69-0[1-5]@1973$' AND m.valid_to = DATE :'du';

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p205_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p205_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM p205_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t205_frac;
    IF n <> 13 THEN RAISE EXCEPTION 'PRÉREQUIS : % fraction(s) de Lyon finissant au 1973-09-23, 13 attendues (204 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM t205_circo;
    IF n <> 13 THEN RAISE EXCEPTION 'PRÉREQUIS : % rattachement(s) de circo 69-0k@1973 finissant au 1973-09-23, 13 attendus', n; END IF;
    -- rien sur la période, hors ce fichier
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.atom_id LIKE '20464#%'
       AND ((m.niveau = 'canton' AND m.periode && daterange('1973-09-23', '1999-01-01'))
         OR (m.niveau = 'circo'  AND m.periode && daterange('1973-09-23', '1986-11-24')))
       AND m.membership_id::text NOT IN (SELECT cle FROM p205_trace WHERE quoi = 'membership');
    IF n > 0 AND NOT EXISTS (SELECT 1 FROM p205_trace) THEN
        RAISE EXCEPTION 'LES FRACTIONS DE LYON ONT DÉJÀ % RATTACHEMENT(S) SUR 1973-1999', n;
    END IF;
END $$;

\echo '=== À poser : 13 cantons 1973-1999, 13 circos 1973-1986'
SELECT f.atom_id, f.unit_id AS canton, c.unit_id AS circo
  FROM t205_frac f JOIN t205_circo c USING (atom_id) ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', DATE :'du', DATE :'au_canton' FROM t205_frac
    UNION ALL
    SELECT atom_id, unit_id, 'circo', DATE :'du', DATE :'au_circo' FROM t205_circo
    RETURNING membership_id)
INSERT INTO p205_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    VALUES ('C69-Lyon-13', 'Lyon-13', DATE :'du', DATE :'au_canton')
    RETURNING unit_version_id)
INSERT INTO p205_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p205_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Lyon en 1980 et 1990 (attendu : 13 cantons ; 5 circos en 1980, aucune en 1990)'
SELECT d.d, m.niveau, count(*), string_agg(DISTINCT m.unit_id, ' ' ORDER BY m.unit_id)
  FROM (VALUES (DATE '1980-06-01'), (DATE '1990-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d
 WHERE m.atom_id LIKE '20464#%'
 GROUP BY 1, 2 ORDER BY 1, 2;

\endif
-- fin du § 205
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 206 — ancien 206_lyon_circo_1986_2012.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e206
-- ============================================================================
-- histgis — lyon.sql § 206 : les quatre circonscriptions de Lyon
--           de 1986 à 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=206 -f sql/lyon.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=206 -f sql/lyon.sql
--   psql -d histgis -1 -v defaire=1 -v etape=206 -f sql/lyon.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995), p. 527
-- (photo `cartes/sorties/decoupes/69123_lyon/gaudillere/photo_8.jpg`), carte
-- « Découpage législatif 1986 » sur les treize cantons de 1964, et sa note :
-- « Quatre cantons sont divisés » — le 1er (de part et d'autre de la voie
-- ferrée), le 5e (rue Marietton, Grande rue de Vaise, rue Saint-Pierre-de-Vaise,
-- boulevard A.-de-Saint-Exupéry, montée de l'Observance), le 12e (rues Feuillat,
-- M.-Bastié, avenue P.-Santy, passage Comtois, avenue Gal-Frère), le 13e
-- (avenue Berthelot, rue P.-Cazeneuve, avenue F.-de-Pressensé). La note dit le
-- 13e « entre 1re et 2e » : la carte le met entre 1re et 3e, comme Wikipédia.
-- Le côté de chaque partie vient de la loi n° 86-1197 du 24 novembre 1986
-- (tableau annexé), connue ici par Wikipédia (pages des circonscriptions du
-- Rhône, numéros de cantons parfois décalés d'un rang : à collationner sur le
-- JO du 25 novembre 1986, Légifrance refusant la lecture automatique) :
--
--   1re  6e canton, 5e sud-ouest, 1er au sud de la voie ferrée, 13e ouest
--   2e   2e, 3e, 4e cantons, 1er au nord de la voie ferrée, 5e nord-est
--   3e   9e, 10e cantons, 12e ouest, 13e est
--   4e   7e, 8e, 11e cantons, 12e est
--
-- LE MODÈLE — celui de Marseille (`190`) : quatre FRACTIONS de la commune
-- (`20464#86-1` à `#86-4`, même `cassini` 20464, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et des
-- lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`, `69123-c86-…`) :
-- les onze lignes cantonales de 1964 et les cinq lignes des quatre partages.
-- Une circonscription de 1986 est définie par les cantons de 1986 : la carte
-- vaut jusqu'en 2012, à travers le redécoupage cantonal de 2000.
--
-- CE QUI EST RETIRÉ. `28` rattachait cinq arrondissements entiers (atomes
-- `A69381`, `A69384` à `A69387`) à leurs circonscriptions de 1986, et laissait
-- sans circonscription les quatre arrondissements divisés (2e, 3e, 8e, 9e).
-- Ces cinq rattachements sont retirés sur la période 1986-11-24 – 2012-06-10,
-- et gardés dans `p206_retire` pour `defaire`. Les atomes `A6938…` gardent
-- leurs cantons (1999-2013) et leurs circonscriptions de 2012.
--
-- AVANT `98` (il ne lit rien de `205`, joué en fin de chaîne). Un rejeu ne
-- retire JAMAIS les fractions (leurs ancres partiraient avec) : seulement
-- leurs rattachements.
--
-- Réversible, rejouable : `p206_trace`, `p206_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1986-11-24'
\set au '2012-06-10'

CREATE TABLE IF NOT EXISTS p206_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p206_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t206_frac;
CREATE TEMP TABLE t206_frac (atom_id text, unit_id text);
INSERT INTO t206_frac VALUES
  ('20464#86-1', '69-01@1986'), ('20464#86-2', '69-02@1986'),
  ('20464#86-3', '69-03@1986'), ('20464#86-4', '69-04@1986');

\if :{?defaire}
DELETE FROM membership m USING p206_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p206_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p206_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p206_retire;
DELETE FROM p206_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p206_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p206_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p206_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p206_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '20464#6911' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 20464#6911 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t206_frac);
    IF n <> 4 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 69-0k@1986 sur 4 (28 joué ?)', n; END IF;
    -- aucune autre fraction de Lyon n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.niveau = 'circo'
       AND m.periode && daterange('1986-11-24', '2012-06-10')
       AND m.atom_id NOT IN (SELECT atom_id FROM t206_frac);
    IF n > 0 THEN RAISE EXCEPTION 'LYON A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1986-2012', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t206_frac)
       AND atom_id NOT IN (SELECT cle FROM p206_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 20464#86-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les cinq entiers de `28`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A6938%' AND niveau = 'circo' AND periode && daterange('1986-11-24', '2012-06-10');
    IF n > 5 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement sur 1986-2012 (5 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 5 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A6938%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A6938%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p206_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '20464', true, '69123' FROM t206_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p206_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t206_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '20464#6911'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t206_frac
    RETURNING membership_id)
INSERT INTO p206_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p206_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p206_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1986 de Lyon au 2000-01-01 (attendu : une fraction 20464#86-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '20464%' OR m.atom_id LIKE 'A6938%') lyon
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t206_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2000-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 206
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 207 — ancien 207_lyon_circo_1863_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e207
-- ============================================================================
-- histgis — lyon.sql § 207 : les circonscriptions de Lyon de
--           1863-1869 et de 1869-1870, canton par canton
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=207 -f sql/lyon.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=207 -f sql/lyon.sql
--   psql -d histgis -1 -v defaire=1 -v etape=207 -f sql/lyon.sql
--   APRÈS `204` (Lyon-7 et 8 datés de 1854 et 1862, `#6933` de 1854 à 1914).
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995),
-- p. 522 « Découpage législatif 1863-1869 » et p. 523 « Découpage législatif
-- 1869-1870 » : deux cartes sans texte, sur les cantons de 1862 et de 1867
-- (photos `cartes/sorties/decoupes/69123_lyon/gaudillere/photo_3.jpg` et
-- `photo_4.jpg`, lues redressées le 18 décembre 2026). Aucun canton n'est coupé :
-- les traits épais suivent des limites cantonales.
--
--   1863-1869  1re : 1er, 3e, 4e, 7e cantons (deux morceaux : la presqu'île au
--                    sud du 2e canton, et le bloc Croix-Rousse, Terreaux, Brotteaux)
--              2e  : 2e, 5e, 6e cantons (flèche vers l'ouest : Limonest, Vaugneray)
--              3e  : 8e canton et la part lyonnaise du canton de Villeurbanne
--   1869-1870  1re : 1er, 2e, 6e, 8e cantons et la part de Villeurbanne
--              2e  : 3e, 4e, 5e, 7e cantons
--
-- CE QUE LA BASE AVAIT. Toutes les fractions de Lyon à la 1re en 1863-1869 (sauf
-- `#6933`, à la 3e) et en 1869-1870 ; pas d'unité `69-02@1869`. Les communes
-- rurales de la base s'accordent avec les cartes : la 2e de 1863 a Limonest et
-- Vaugneray, qui touchent les 5e et 6e cantons ; la 1re de 1869 a Vaugneray et
-- Villeurbanne, qui touchent le 6e canton et la part de Villeurbanne. Elles ne
-- sont pas touchées.
--
-- CE QUI EST FAIT. Huit rattachements changent d'unité (l'ancienne est gardée
-- dans `p207_modif`) ; `69-02@1869` est créée, provisoire, avec son nom.
--
-- Réversible, rejouable : `p207_trace`, `p207_modif`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p207_trace (
    quoi text NOT NULL,           -- unit | unit_version
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p207_modif (
    membership_id bigint PRIMARY KEY,
    ancien_unit   text NOT NULL,
    nouvel_unit   text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t207_mod;
CREATE TEMP TABLE t207_mod (atom_id text, valid_from date, ancien text, nouvel text);
INSERT INTO t207_mod VALUES
  -- 1863-1869
  ('20464#6912', '1863-01-01', '69-01@1863', '69-02@1863'),
  ('20464#6915', '1863-01-01', '69-01@1863', '69-02@1863'),
  ('20464#6916', '1863-01-01', '69-01@1863', '69-02@1863'),
  ('20464#6918', '1863-01-01', '69-01@1863', '69-03@1863'),
  -- 1869-1870
  ('20464#6913', '1869-01-01', '69-01@1869', '69-02@1869'),
  ('20464#6914', '1869-01-01', '69-01@1869', '69-02@1869'),
  ('20464#6915', '1869-01-01', '69-01@1869', '69-02@1869'),
  ('20464#6917', '1869-01-01', '69-01@1869', '69-02@1869');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
UPDATE membership m SET unit_id = p.ancien_unit FROM p207_modif p WHERE m.membership_id = p.membership_id;
DELETE FROM p207_modif;
DELETE FROM unit_version v USING p207_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p207_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p207_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t207_mod t JOIN membership m
        ON m.atom_id = t.atom_id AND m.niveau = 'circo' AND m.unit_id = t.ancien AND m.valid_from = t.valid_from;
    IF n <> 8 THEN
        RAISE EXCEPTION 'PRÉREQUIS : % rattachement(s) à changer trouvé(s) sur 8 (déjà posé hors trace, ou 204 non joué ?)', n;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '69-02@1863') OR NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '69-03@1863') THEN
        RAISE EXCEPTION 'PRÉREQUIS : unités 69-02@1863 / 69-03@1863 absentes';
    END IF;
    IF EXISTS (SELECT 1 FROM unit WHERE unit_id = '69-02@1869') THEN
        RAISE EXCEPTION '69-02@1869 existe déjà hors trace';
    END IF;
END $$;

\echo '=== À changer : 8 rattachements de circo'
SELECT t.*, m.valid_to FROM t207_mod t JOIN membership m
    ON m.atom_id = t.atom_id AND m.niveau = 'circo' AND m.unit_id = t.ancien AND m.valid_from = t.valid_from
 ORDER BY t.valid_from, t.atom_id;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    VALUES ('69-02@1869', 'circo', '69', '69-02', 'uninominal', 1869, 'Rhône 2e circonscription', true)
    RETURNING unit_id)
INSERT INTO p207_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    VALUES ('69-02@1869', 'Rhône 2e circonscription', '1869-01-01', '1870-01-01')
    RETURNING unit_version_id)
INSERT INTO p207_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH up AS (
    UPDATE membership m SET unit_id = t.nouvel
      FROM t207_mod t
     WHERE m.atom_id = t.atom_id AND m.niveau = 'circo' AND m.unit_id = t.ancien AND m.valid_from = t.valid_from
    RETURNING m.membership_id, t.ancien, t.nouvel)
INSERT INTO p207_modif (membership_id, ancien_unit, nouvel_unit) SELECT membership_id, ancien, nouvel FROM up;

ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p207_trace GROUP BY 1 UNION ALL SELECT 'modifiés', count(*) FROM p207_modif ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Lyon en 1865 et 1869-06 (attendu 1865 : 01 = 6911 6913 6914 6917 ; 02 = 6912 6915 6916 ; 03 = 6918 6933 — 1869 : 01 = 6911 6912 6916 6918 6933 ; 02 = 6913 6914 6915 6917)'
SELECT d.d, m.unit_id, string_agg(replace(m.atom_id, '20464#', ''), ' ' ORDER BY m.atom_id)
  FROM (VALUES (DATE '1865-06-01'), (DATE '1869-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d AND m.niveau = 'circo' AND m.atom_id LIKE '20464#%'
 GROUP BY 1, 2 ORDER BY 1, 2;

\endif
-- fin du § 207
\endif
