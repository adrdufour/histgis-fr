-- ============================================================================
-- histgis — 195_marseille_cantons_1982.sql : les vingt-deux cantons de
--           Marseille de 1982 à 2004 (décret 82-119)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/195_marseille_cantons_1982.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/195_marseille_cantons_1982.sql
--   psql -d histgis -1 -v defaire=1 -f sql/195_marseille_cantons_1982.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--
-- LA SOURCE. Décret n° 82-119 du 2 février 1982, JO du 4 février 1982,
-- p. 455-457 (`jorf_txt/JORF_19820204_29_col.txt`, l. 360-610) : il remplace
-- Marseille-XI, XII, XIII, XVII, XVIII et XIX par de nouveaux cantons du même
-- nom, et divise Marseille-XIV (XIV A, XIV B) et Marseille-XX (XX A, XX B).
-- I à X, XV et XVI ne sont pas touchés.
--
-- CE QUE LA BASE AVAIT. Rien pour Marseille de 1982 à 1999 ; de 1999 à 2013,
-- le canton unique `1399` (« Marseille (cantons réunis) ») portant les seize
-- arrondissements `A13201` à `A13216`.
--
-- CE QUI EST POSÉ.
--   * les dix-huit unités de `194` qui passent 1982 (toutes sauf XIV et XX)
--     sont nommées et rattachées de nouveau, avec leur fraction `21387#73-k`,
--     du 1982-03-14 au 2004-03-21 : une unité qui garde son nom garde sa
--     fraction, même redéfinie ; ce sont les lignes `13055-82-*` et les ancres
--     datées qui disent son étendue ;
--   * quatre unités provisoires `C13-Marseille-XIV-A`, `-XIV-B`, `-XX-A`,
--     `-XX-B`, et leurs fractions `21387#82-XIVA`… (géométrie partagée de
--     `21387#1313`), sur la même période ;
--   * les seize rattachements d'arrondissement à `1399` commencent au
--     2004-03-21 au lieu du 1999-01-01 (l'ancien début est gardé dans la
--     trace), et le nom de `1399` aussi : de 1999 à 2004, Marseille est
--     découpée par les cantons de 1982, non réunie.
--
-- CE QUI RESTE. Le décret n° 2003-156 du 27 février 2003 (JORFTEXT000000418871) (vingt-cinq cantons à
-- partir des cantonales de mars 2004) n'est pas dans le dépôt : de 2004 à 2013
-- `1399` est gardé tel quel, en attendant le texte.
--
-- APRÈS `194`, AVANT `98`. Réversible, rejouable : `p195_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1982-03-14'
\set au '2004-03-21'

CREATE TABLE IF NOT EXISTS p195_trace (
    quoi  text NOT NULL,   -- unit | unit_version | atom | membership | membership_debut | unit_version_debut
    cle   text NOT NULL,
    avant text,
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t195_canton;
CREATE TEMP TABLE t195_canton (unit_id text, atom_id text, nom text, cree boolean);
INSERT INTO t195_canton
SELECT 'C13-Marseille-' || n, '21387#73-' || n, 'Marseille-' || n, false
  FROM unnest(ARRAY['I','II','III','IV','V','VI','VII','VIII','IX','X',
                    'XI','XII','XIII','XV','XVI','XVII','XVIII','XIX']) n
UNION ALL VALUES
  ('C13-Marseille-XIV-A', '21387#82-XIVA', 'Marseille-XIV A', true),
  ('C13-Marseille-XIV-B', '21387#82-XIVB', 'Marseille-XIV B', true),
  ('C13-Marseille-XX-A',  '21387#82-XXA',  'Marseille-XX A',  true),
  ('C13-Marseille-XX-B',  '21387#82-XXB',  'Marseille-XX B',  true);

\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p195_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = t.avant::date FROM p195_trace t
 WHERE t.quoi = 'membership_debut' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p195_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
UPDATE unit_version v SET valid_from = t.avant::date FROM p195_trace t
 WHERE t.quoi = 'unit_version_debut' AND t.cle = v.unit_version_id::text;
\if :{?defaire}
DELETE FROM atom a USING p195_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p195_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p195_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p195_trace WHERE quoi IN ('membership', 'membership_debut', 'unit_version', 'unit_version_debut');
\echo '=== Rattachements, noms et débuts du passage précédent rendus ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p195_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM t195_canton c
     WHERE NOT c.cree AND (NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
                           OR NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id));
    IF n > 0 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) ou fraction(s) de 194 absentes (194 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('1982-03-14', '2004-03-21')
       AND m.membership_id::text NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'membership');
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 1982-2004', n; END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t195_canton WHERE cree)
       AND unit_id NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) XIV-A… existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t195_canton WHERE cree)
       AND atom_id NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#82-… existent hors trace', n; END IF;
    -- 1399 : seize arrondissements du 1999-01-01 au 2013-01-01, rien d'autre
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399'
       AND NOT (atom_id LIKE 'A132%' AND valid_from = DATE '1999-01-01' AND valid_to = DATE '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '1399 : % rattachement(s) inattendu(s)', n; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t195_canton c
     WHERE c.cree AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t195_canton c
     WHERE c.cree AND NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t195_canton c CROSS JOIN atom_geom g
 WHERE c.cree AND g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t195_canton
    RETURNING unit_version_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t195_canton
    RETURNING membership_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- 1399 ne commence qu'en 2004
WITH c AS (SELECT membership_id, valid_from FROM membership WHERE unit_id = '1399' AND valid_from < :'au'),
     tr AS (INSERT INTO p195_trace (quoi, cle, avant)
            SELECT 'membership_debut', membership_id::text, valid_from::text FROM c RETURNING cle)
UPDATE membership m SET valid_from = :'au' FROM tr WHERE m.membership_id::text = tr.cle;
WITH c AS (SELECT unit_version_id, valid_from FROM unit_version WHERE unit_id = '1399' AND valid_from < :'au'),
     tr AS (INSERT INTO p195_trace (quoi, cle, avant)
            SELECT 'unit_version_debut', unit_version_id::text, valid_from::text FROM c RETURNING cle)
UPDATE unit_version v SET valid_from = :'au' FROM tr WHERE v.unit_version_id::text = tr.cle;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p195_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 2000-01-01 (attendu : 22 unités C13-Marseille-*, une fraction chacune ; 1399 vide)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '2000-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '2000-01-01'
   AND (m.unit_id LIKE 'C13-Marseille-%' OR m.unit_id = '1399')
 GROUP BY 1, 2 ORDER BY 1;
\echo '=== 1399 au 2010-01-01 (attendu : 16 arrondissements)'
SELECT count(*) FROM membership WHERE unit_id = '1399' AND periode @> DATE '2010-01-01';

\endif
