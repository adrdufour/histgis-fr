-- ============================================================================
-- histgis — 178_fractions_c68_seules.sql : deux communes que `174` laissait,
--           faute de commune entière rattachée en 1968-1973
--
--   psql -d histgis -f sql/178_fractions_c68_seules.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/178_fractions_c68_seules.sql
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
