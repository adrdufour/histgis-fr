-- ============================================================================
-- histgis — 196_marseille_cantons_2004.sql : les vingt-cinq cantons de
--           Marseille de 2004 à 2015 (décret 2003-156)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/196_marseille_cantons_2004.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/196_marseille_cantons_2004.sql
--   psql -d histgis -1 -v defaire=1 -f sql/196_marseille_cantons_2004.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--
-- LA SOURCE. Décret n° 2003-156 du 27 février 2003 portant création et
-- modification de cantons dans le département des Bouches-du-Rhône, JO du
-- 28 février 2003 (JORFTEXT000000418871), texte transmis par Adrien le
-- 13 décembre 2026 (Légifrance oppose une vérification anti-robot). Il
-- supprime Marseille-I à XX B et crée vingt-cinq cantons « dénommés et
-- délimités » par des axes de voies, chefs-lieux à Marseille, à compter du
-- renouvellement de mars 2004. Ils durent jusqu'au redécoupage de 2015 ; la
-- base s'arrête au 2013-01-01, comme les autres cantons du département.
--
-- LES CODES OFFICIELS (populations légales 2011, INSEE, dep13, canton
-- « code ») ne peuvent pas servir d'identifiant : `1313` est déjà
-- Marseille-1 de 1815. Ils sont dans le nom de la fraction : `21387#04-13`
-- est Marseille-Belsunce, canton 13.
--
-- CE QUE LA BASE AVAIT. De 2004 à 2013, le canton unique `1399` (« Marseille
-- (cantons réunis) ») portant les seize arrondissements `A13201` à `A13216`
-- (son début a été reporté de 1999 au 2004-03-21 par `195`).
--
-- CE QUI EST POSÉ.
--   * vingt-cinq unités provisoires `C13-Marseille-<nom>`, et leurs fractions
--     `21387#04-<code>` (géométrie partagée de `21387#1313`), rattachées du
--     2004-03-21 au 2013-01-01 ; ce sont les lignes `13055-04-*` et les
--     ancres datées qui disent leur étendue ;
--   * les seize rattachements d'arrondissement à `1399` et sa version de nom
--     sont retirés sur la période (gardés dans la trace pour `defaire`) : de
--     2004 à 2013, Marseille est découpée par ses cantons, non réunie.
--
-- APRÈS `195`, AVANT `98`. Réversible, rejouable : `p196_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2004-03-21'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p196_trace (
    quoi  text NOT NULL,   -- unit | atom | unit_version | membership | membership_retire | unit_version_retire
    cle   text NOT NULL,
    avant text,            -- pour un retrait : les colonnes de la ligne retirée, séparées par |
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t196_canton;
CREATE TEMP TABLE t196_canton (code text, unit_id text, atom_id text, nom text);
INSERT INTO t196_canton
SELECT c, 'C13-Marseille-' || replace(n, ' ', '-'), '21387#04-' || c, 'Marseille-' || n
  FROM (VALUES ('13', 'Belsunce'), ('14', 'Notre-Dame-du-Mont'),
               ('16', 'Les Grands-Carmes'), ('17', 'La Belle-de-Mai'),
               ('18', 'Les Cinq-Avenues'), ('19', 'Le Camas'),
               ('21', 'Saint-Just'), ('22', 'Montolivet'),
               ('23', 'La Capelette'), ('24', 'Saint-Giniez'),
               ('37', 'Saint-Lambert'), ('38', 'Saint-Mauront'),
               ('39', 'Verduron'), ('40', 'La Rose'),
               ('41', 'Les Olives'), ('42', 'Saint-Marcel'),
               ('43', 'La Pomme'), ('44', 'La Pointe-Rouge'),
               ('45', 'Saint-Barthélemy'), ('46', 'Mazargues'),
               ('55', 'La Blancarde'), ('56', 'Les Trois-Lucs'),
               ('57', 'Notre-Dame-Limite'), ('58', 'Sainte-Marguerite'),
               ('59', 'Vauban')) v(c, n);

\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p196_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p196_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(avant, '|', 1), split_part(avant, '|', 2), split_part(avant, '|', 3),
       split_part(avant, '|', 4)::date, split_part(avant, '|', 5)::date
  FROM p196_trace WHERE quoi = 'membership_retire';
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT split_part(avant, '|', 1), split_part(avant, '|', 2),
       split_part(avant, '|', 3)::date, split_part(avant, '|', 4)::date
  FROM p196_trace WHERE quoi = 'unit_version_retire';
\if :{?defaire}
DELETE FROM atom a USING p196_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p196_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p196_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p196_trace WHERE quoi IN ('membership', 'unit_version', 'membership_retire', 'unit_version_retire');
\echo '=== Rattachements et retraits du passage précédent rendus ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p196_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('2004-03-21', '2013-01-01')
       AND m.membership_id::text NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'membership');
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 2004-2013', n; END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t196_canton)
       AND unit_id NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) C13-Marseille-<nom> existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t196_canton)
       AND atom_id NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#04-… existent hors trace', n; END IF;
    -- 1399 : seize arrondissements du 2004-03-21 au 2013-01-01 (après 195), rien d'autre
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399'
       AND NOT (atom_id LIKE 'A132%' AND valid_from = DATE '2004-03-21' AND valid_to = DATE '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '1399 : % rattachement(s) inattendu(s) (195 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399';
    IF n NOT IN (0, 16) THEN RAISE EXCEPTION '1399 : % rattachements au lieu de 16', n; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t196_canton c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t196_canton c
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t196_canton c CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t196_canton
    RETURNING unit_version_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t196_canton
    RETURNING membership_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- 1399 se retire de 2004-2013 (sa seule période depuis 195)
WITH r AS (DELETE FROM membership WHERE unit_id = '1399' AND valid_from >= :'du' AND valid_to <= :'au'
           RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p196_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       concat_ws('|', atom_id, unit_id, niveau, valid_from, valid_to) FROM r;
WITH r AS (DELETE FROM unit_version WHERE unit_id = '1399' AND valid_from >= :'du' AND valid_to <= :'au'
           RETURNING unit_version_id, unit_id, nom, valid_from, valid_to)
INSERT INTO p196_trace (quoi, cle, avant)
SELECT 'unit_version_retire', unit_version_id::text,
       concat_ws('|', unit_id, nom, valid_from, valid_to) FROM r;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p196_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 2010-01-01 (attendu : 25 unités C13-Marseille-<nom>, une fraction chacune ; 1399 absent)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '2010-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '2010-01-01'
   AND (m.unit_id LIKE 'C13-Marseille-%' OR m.unit_id = '1399')
 GROUP BY 1, 2 ORDER BY 1;

\endif
