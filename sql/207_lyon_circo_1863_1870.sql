-- ============================================================================
-- histgis — 207_lyon_circo_1863_1870.sql : les circonscriptions de Lyon de
--           1863-1869 et de 1869-1870, canton par canton
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/207_lyon_circo_1863_1870.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/207_lyon_circo_1863_1870.sql
--   psql -d histgis -1 -v defaire=1 -f sql/207_lyon_circo_1863_1870.sql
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
