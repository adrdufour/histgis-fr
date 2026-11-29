-- ============================================================================
-- histgis — 146_toulon_1958_doublons.sql : Toulon-Est et Toulon-Ouest dans les
--           circonscriptions de 1958, et les deux atomes doublons retirés
--
--   psql -d histgis -f sql/146_toulon_1958_doublons.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/146_toulon_1958_doublons.sql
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

-- déjà posé (par `113` après un rebuild) : rien à faire
DELETE FROM t146_pose p
 WHERE EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = p.atom_id AND m.unit_id = p.unit_id AND m.niveau = p.niveau
                  AND m.valid_from <= p.du AND m.valid_to >= p.au);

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
