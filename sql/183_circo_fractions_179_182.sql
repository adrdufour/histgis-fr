-- ============================================================================
-- histgis — 183_circo_fractions_179_182.sql : la circonscription des fractions
--           et communes que `179`, `180` et `182` rangent dans un canton
--
--   psql -d histgis -f sql/183_circo_fractions_179_182.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/183_circo_fractions_179_182.sql
--
-- Les circonscriptions de 1958 (et de 1967 en petite et grande couronne) ne
-- bougent pas avec les cantons de 1973 : une ville entière dans une seule
-- circonscription y reste quand on la coupe en cantons. Chaque ligne ci-dessous
-- n'a qu'un candidat, et tous les indices s'accordent (relevé du 9 décembre) :
-- circonscription de la commune entière juste avant, des fractions sœurs pendant,
-- de la fraction juste après, ou des communes du même canton.
--
-- Bastia, Ajaccio et Saint-Maur 1976-1985 ne sont pas ici : la commune entière y
-- porte déjà la circonscription sur la période.
--
-- RÉVERSIBLE ET REJOUABLE : `p183_trace`. Après `182`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p183_trace (membership_id bigint NOT NULL, pose timestamptz NOT NULL DEFAULT now());

\if :{?appliquer}
DELETE FROM membership m USING p183_trace t WHERE m.membership_id = t.membership_id;
TRUNCATE p183_trace;
\endif

DROP TABLE IF EXISTS t183;
CREATE TEMP TABLE t183 (atom_id text, unit_id text, du date, au date, indice text);
INSERT INTO t183 VALUES
  ('10039#6037', '60-02@1958', '1973-09-23', '1982-03-14', 'Compiègne : entière avant, Nord pendant, Sud-Est après'),
  ('12219#2813', '28-02@1958', '1973-09-23', '1982-03-14', 'Dreux : entière avant, même fraction après'),
  ('12219#2828', '28-02@1958', '1973-09-23', '1982-03-14', 'Dreux : entière avant, même fraction après'),
  ('18964#5328', '53-01@1958', '1973-09-23', '1982-03-14', 'Laval : les trois sœurs pendant, même fraction après'),
  ('12663',      '53-01@1958', '1973-09-23', '1985-03-10', 'Entrammes : L''Huisserie, même canton'),
  ('31223#C52-Saint-Dizier-Est', '52-02@1958', '1973-09-23', '1982-03-14', 'Saint-Dizier : entière avant, Centre et Ouest pendant'),
  ('7841',       '52-02@1958', '1973-09-23', '1982-03-14', 'Chamouilley : même commune après'),
  ('38822',      '54-02@1958', '1973-09-23', '1986-11-24', 'Vandœuvre : entière avant'),
  ('38822',      '54-02@1986', '1986-11-24', '1998-03-15', 'Vandœuvre : ses deux fractions après (tableau de 1986)'),
  ('7488',       '95-01@1967', '1976-03-07', '1985-03-10', 'Cergy : entière avant, Nord et Sud après'),
  ('1196#9504',  '95-03@1967', '1968-01-01', '1985-03-10', 'Argenteuil : les sœurs pendant, Bezons'),
  ('33527#9403', '94-05@1967', '1976-03-07', '1985-03-10', 'Saint-Maur : sœurs et entière pendant');

\echo '=== Garde-fous (attendu : rien)'
SELECT 'déjà une circo' defaut, t.*, m.unit_id present FROM t183 t
JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = 'circo' AND m.periode && daterange(t.du, t.au)
WHERE NOT EXISTS (SELECT 1 FROM p183_trace p WHERE p.membership_id = m.membership_id);
SELECT 'unité absente' defaut, t.* FROM t183 t WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = 'circo');

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', du, au FROM t183 RETURNING membership_id)
INSERT INTO p183_trace (membership_id) SELECT membership_id FROM ins;
\echo '=== Écrit'
SELECT count(*) FROM p183_trace;
\endif
