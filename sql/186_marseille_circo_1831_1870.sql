-- ============================================================================
-- histgis — 186_marseille_circo_1831_1870.sql : la circonscription des six
--           cantons de Marseille de 1831 à 1870, reprise sur les plans de la
--           ville
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/186_marseille_circo_1831_1870.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/186_marseille_circo_1831_1870.sql
--   psql -d histgis -1 -v defaire=1 -f sql/186_marseille_circo_1831_1870.sql
--
-- LA SOURCE. Gaudillère, pages de Marseille (photos d'Adrien du 12 décembre
-- 2026 ; transcription `docs/gaudillere/marseille_complet.md`). Ses plans de
-- 1831-1848, 1852-1863 et 1863-1870 nomment les cantons, ce que la carte
-- départementale ne fait pas. `106` avait posé Marseille sur celle-ci, « lecture
-- approchée, à reprendre à l'atome » (`circo/regles_1815_1870.py`,
-- `circo/verif_1815_1870.md`) :
--
--   1831-1848  « la 1ère circonscription est séparée en deux tronçons : le 1er
--              et le 4ème canton d'une part, le canton de Roquevaire d'autre
--              part. La 3ème circonscription est composée de trois tronçons
--              distincts : 3ème canton ; 6ème canton ; canton de La Ciotat. »
--              Le 2e canton va donc à la 2e, avec le 5e (flèche 2 depuis le 5e).
--   1852-1863  le 4e canton, cerné d'un trait épais, porte la flèche « 2 » ; les
--              cinq autres sont dans la 1re.
--   1863-1870  « de 1863 à 1869, la 1ère circonscription était séparée en deux
--              parties : les trois cantons intra-muros de Marseille d'une part,
--              le canton de La Ciotat d'autre part » ; le 4e porte le « 2 », les
--              5e et 6e le « 4 ».
--
-- Les six cantons sont ceux de 1801-1886 : `21387#1313` à `#1318` (Marseille-1
-- à -6, ancres de `coupes_ville_ancres.csv`).
--
-- POURQUOI PAS `106`. La règle est corrigée dans `regles_1815_1870.py` et dans
-- `composition_1815_1870.csv` (dix lignes du 13), mais `106` ne se rejoue plus
-- sur le 13 : son garde-fou « atomes sans naissance > 2 % » refuse le
-- département (dix fractions sur 124), ajouté après la première pose. Ce
-- fichier change donc l'unité des dix rattachements, sur place.
--
-- Réversible : `p186_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p186_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien
  FROM p186_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p186_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p186_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t186_regle;
CREATE TEMP TABLE t186_regle (atom_id text, canton text, debut date, ancien text, nouveau text);
INSERT INTO t186_regle VALUES
('21387#1314', 'Marseille-2', '1831-01-01', '13-03@1831', '13-02@1831'),
('21387#1316', 'Marseille-4', '1831-01-01', '13-03@1831', '13-01@1831'),
('21387#1318', 'Marseille-6', '1831-01-01', '13-02@1831', '13-03@1831'),
('21387#1316', 'Marseille-4', '1852-01-01', '13-01@1852', '13-02@1852'),
('21387#1314', 'Marseille-2', '1863-01-01', '13-04@1863', '13-01@1863'),
('21387#1315', 'Marseille-3', '1863-01-01', '13-04@1863', '13-01@1863'),
('21387#1316', 'Marseille-4', '1863-01-01', '13-04@1863', '13-02@1863'),
('21387#1314', 'Marseille-2', '1869-01-01', '13-04@1869', '13-01@1869'),
('21387#1315', 'Marseille-3', '1869-01-01', '13-04@1869', '13-01@1869'),
('21387#1316', 'Marseille-4', '1869-01-01', '13-04@1869', '13-02@1869');

DROP TABLE IF EXISTS t186_pose;
CREATE TEMP TABLE t186_pose AS
SELECT m.membership_id, r.*
FROM   t186_regle r
JOIN   membership m ON m.atom_id = r.atom_id AND m.niveau = 'circo'
                   AND m.valid_from = r.debut AND m.unit_id = r.ancien;

DO $$
DECLARE n int;
BEGIN
    -- les unités nouvelles existent, dans le 13, et sont déjà habitées à leur date
    SELECT count(*) INTO n FROM (SELECT DISTINCT nouveau, debut FROM t186_regle) r
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.nouveau AND u.niveau = 'circo' AND u.dep = '13')
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = r.nouveau AND m.niveau = 'circo'
                        AND m.periode @> r.debut AND m.atom_id NOT IN (SELECT atom_id FROM t186_regle));
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU VIDE : %', n; END IF;
    -- chaque règle trouve son rattachement, à l'ancienne unité ou déjà à la nouvelle
    SELECT count(*) INTO n FROM t186_regle r
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.niveau = 'circo'
                        AND m.valid_from = r.debut AND m.unit_id IN (r.ancien, r.nouveau));
    IF n > 0 THEN RAISE EXCEPTION 'RATTACHEMENT INTROUVABLE (ni ancien ni nouveau) : %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p186_trace) AND (SELECT count(*) FROM t186_pose) <> 10 THEN
        RAISE EXCEPTION 'ATTENDU : 10 rattachements à reclasser (mesure du 12 décembre 2026), trouvé %',
            (SELECT count(*) FROM t186_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT atom_id, canton, debut, ancien, nouveau FROM t186_pose ORDER BY debut, atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t186_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p186_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p186_trace;
\endif

\echo ''
\echo '=== Recette : circonscription des six cantons par période (attendu : 1831 1,2,3,1,2,3 ; 1852 1,1,1,2,1,1 ; 1863 et 1869 1,1,1,2,4,4)'
SELECT j.jour,
       string_agg(split_part(m.unit_id, '@', 1), ', ' ORDER BY m.atom_id) AS m1_a_m6
FROM   (VALUES (DATE '1840-01-01'), (DATE '1855-01-01'), (DATE '1865-01-01'), (DATE '1869-06-01')) j(jour)
JOIN   membership m ON m.niveau = 'circo' AND m.periode @> j.jour
                   AND m.atom_id IN ('21387#1313', '21387#1314', '21387#1315', '21387#1316', '21387#1317', '21387#1318')
GROUP  BY j.jour ORDER BY j.jour;

\endif
