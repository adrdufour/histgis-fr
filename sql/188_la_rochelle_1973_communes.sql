-- ============================================================================
-- histgis — 188_la_rochelle_1973_communes.sql : les cinq communes rurales que
--           la base laissait dans La Rochelle-I (1723) de 1973 à 1982,
--           replacées dans les cantons du décret 73-655
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/188_la_rochelle_1973_communes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/188_la_rochelle_1973_communes.sql
--   psql -d histgis -1 -v defaire=1 -f sql/188_la_rochelle_1973_communes.sql
--
-- Vu en faisant `187`, corrigé à la demande d'Adrien le 12 décembre 2026.
--
-- LE DÉFAUT. Sur [1973-09-23, 1982-03-14), la base porte pour les communes
-- autour de La Rochelle les cantons d'avant 1973 : La Rochelle-Est (1723) et
-- La Rochelle-Ouest (1724), reconduits par numéro. Or pour les fractions de
-- la ville, ces numéros désignent les cantons du régime de 1973
-- (`cartes/coupes_ville.csv`, 17300-1973-A à C : « #1723 (I), #1724 (II),
-- #1741 (III), #1742 (IV) »). Cinq communes de l'ancien canton Est restent
-- ainsi dans La Rochelle-I, qui n'en a aucune.
--
-- LE TEXTE. Décret n° 73-655 du 13 juillet 1973, art. 2 (JO du 17 juillet ;
-- `jorf_txt/JORF_19730717_164_col.txt`, l. 1303-1334) :
--   - La Rochelle-I : une portion de la ville, sans commune ;
--   - La Rochelle-II : « Dompierre-sur-Mer, Esnandes, Lagord, L'Houmeau,
--     Marsilly, Nieul-sur-Mer, Puilboreau et Saint-Xandre » ;
--   - La Rochelle-III : une portion de la ville, sans commune ;
--   - La Rochelle-IV : « Angoulins-sur-Mer, Aytre, Châtelaillon-Plage et
--     Périgny ».
-- D'où : Lagord (17200) et Puilboreau (17291) → 1724 ; Angoulins (17010),
-- Aytré (17028) et Châtelaillon-Plage (17094) → 1742. Les autres communes
-- nommées y sont déjà (Dompierre et Périgny depuis `187`).
--
-- LA CIRCONSCRIPTION. Rien à changer : les cinq communes sont dans la 1re de
-- 1958 (17-01@1958) sur toute la fenêtre, comme les cantons où elles vont.
--
-- On retire les cinq lignes 1723 (gardées dans la trace) et on pose les mêmes
-- périodes dans 1724 ou 1742. Garde : on refuse si les cinq lignes ne sont
-- plus exactement 1723 sur [1973-09-23, 1982-03-14), ou si, une fois posé,
-- un canton de 1973 ne porte pas exactement les communes du décret.
--
-- Réversible : `p188_trace`. Rejouable. Après `187`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p188_trace (
    quoi text NOT NULL,              -- 'membership' (posé), 'retire'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p188_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p188_trace WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = p188_trace.cle::bigint);
TRUNCATE p188_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p188_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Le canton du décret pour chaque commune.
DROP TABLE IF EXISTS t188_cible;
CREATE TEMP TABLE t188_cible (code text, nom text, unit_id text);
INSERT INTO t188_cible VALUES
('17200', 'Lagord',             '1724'),
('17291', 'Puilboreau',         '1724'),
('17010', 'Angoulins',          '1742'),
('17028', 'Aytré',              '1742'),
('17094', 'Châtelaillon-Plage', '1742');

DROP TABLE IF EXISTS t188_retire;
CREATE TEMP TABLE t188_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, t.unit_id AS cible
  FROM t188_cible t
  JOIN commune_moderne c ON c.code = t.code
       AND daterange(c.valid_from, c.valid_to) @> daterange('1973-09-23', '1982-03-14')
  JOIN membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton' AND m.unit_id = '1723'
       AND m.periode && daterange('1973-09-23', '1982-03-14');

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p188_trace) THEN
        IF (SELECT count(*) FROM t188_retire) <> 5
           OR EXISTS (SELECT 1 FROM t188_retire
                       WHERE (valid_from, valid_to) <> (DATE '1973-09-23', DATE '1982-03-14')) THEN
            RAISE EXCEPTION 'ATTENDU : 5 lignes 1723 exactement sur [1973-09-23, 1982-03-14) (mesure du 12 décembre 2026), trouvé %',
                (SELECT count(*) FROM t188_retire);
        END IF;
    END IF;
END $$;

\echo '=== Ce qui sera déplacé'
SELECT r.membership_id, c.code, r.atom_id, r.unit_id AS de, r.cible AS vers, r.valid_from, r.valid_to
  FROM t188_retire r JOIN commune_moderne c ON c.atom_id = r.atom_id
       AND daterange(c.valid_from, c.valid_to) @> r.valid_from
 ORDER BY r.cible, c.code;

\if :{?appliquer}
INSERT INTO p188_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t188_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t188_retire);
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, cible, niveau, valid_from, valid_to FROM t188_retire
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p188_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, unit_id, count(*) FROM p188_trace GROUP BY 1, 2 ORDER BY 1, 2;

-- Recette bloquante : au 1er janvier 1975, chaque canton de 1973 porte
-- exactement les communes du décret (plus ses fractions de La Rochelle).
DO $$
DECLARE e record;
BEGIN
    FOR e IN
        WITH attendu(unit_id, codes) AS (VALUES
            ('1723', ''),
            ('1724', '17142 17153 17190 17200 17222 17264 17291 17414'),
            ('1741', ''),
            ('1742', '17010 17028 17094 17274')),
        reel AS (
            SELECT a.unit_id,
                   coalesce((SELECT string_agg(c.code, ' ' ORDER BY c.code)
                               FROM membership m JOIN commune_moderne c ON c.atom_id = m.atom_id
                                    AND daterange(c.valid_from, c.valid_to) @> DATE '1975-01-01'
                              WHERE m.niveau = 'canton' AND m.unit_id = a.unit_id
                                AND m.periode @> DATE '1975-01-01'), '') AS codes
              FROM attendu a)
        SELECT a.unit_id, a.codes AS attendu, x.codes AS trouve
          FROM attendu a JOIN reel x USING (unit_id) WHERE a.codes <> x.codes
    LOOP
        RAISE EXCEPTION 'CANTON % EN 1975 : attendu « % », trouvé « % »', e.unit_id, e.attendu, e.trouve;
    END LOOP;
END $$;
\endif

\echo ''
\echo '=== Recette : cantons de La Rochelle au 1er janvier 1975 (communes, puis fractions)'
SELECT m.unit_id,
       string_agg(coalesce(c.code, m.atom_id), ' ' ORDER BY coalesce(c.code, m.atom_id)) AS porteurs
  FROM membership m
  LEFT JOIN commune_moderne c ON c.atom_id = m.atom_id AND daterange(c.valid_from, c.valid_to) @> DATE '1975-01-01'
 WHERE m.niveau = 'canton' AND m.unit_id IN ('1723', '1724', '1741', '1742') AND m.periode @> DATE '1975-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
