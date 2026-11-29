-- ============================================================================
-- histgis — 147_circo_1958_jura_haute_saone.sql : les circonscriptions de
--           1958-1986 du Jura et de la Haute-Saône, d'après Wikipédia (JO des
--           14-15 octobre 1958)
--
--   psql -d histgis -f sql/147_circo_1958_jura_haute_saone.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/147_circo_1958_jura_haute_saone.sql
--
-- PRÉPARÉ LE 17 NOVEMBRE 2026, NON APPLIQUÉ. Le fichier CRÉE quatre unités
-- (39-01@1958, 39-02@1958, 70-01@1958, 70-02@1958) : la règle du projet veut
-- l'accord d'Adrien pour toute création d'unité. Il attend cet accord.
--
-- LE TROU. Les deux départements n'ont aucune circonscription de 1958 à 1986 :
-- 577 et 580 atomes au 1960-01-01 (RESTE_A_FAIRE, « Le Jura et la
-- Haute-Saône, 1958-1986 » : aucune photo de l'atlas de Gaudillère).
--
-- LA SOURCE. Wikipédia, pages « Première » et « Deuxième circonscription du
-- Jura » et « … de la Haute-Saône », section « De 1958 à 1986 », qui citent
-- le Journal officiel des 14-15 octobre 1958 (sauf la 2e de Haute-Saône, sans
-- référence). Relevé complet et rapprochement : `docs/circo_1958_jura_haute_saone.md`.
-- Deux circonscriptions par département ; les 32 cantons du Jura et les 28 de
-- la Haute-Saône au 1958-12-01 sont tous rangés, chacun une fois.
--
-- UNE RÉSERVE, DITE. La 2e de Haute-Saône est donnée avec les cantons
-- d'après 1973 (Héricourt-Est et -Ouest, Lure-Nord et -Sud, Saint-Sauveur).
-- Ramenés à 1958 (Héricourt, Lure ; Saint-Sauveur sort de Luxeuil), ils
-- complètent exactement la 1re : aucun canton de 1958 n'est dans les deux ni
-- dans aucune. La lecture n'a pas d'ambiguïté, mais la page est anachronique.
--
-- LE GESTE : la règle de `113`. Chaque atome prend la circonscription de son
-- canton du 1er décembre 1958 et la garde jusqu'au 1986-11-24, sur sa vie
-- cantonale, et seulement là où il n'a encore aucune circonscription. Deux
-- règles de secours, chacune nommée dans la sortie : un atome sans canton ce
-- jour-là (trou de la base) prend son premier canton de 1958 dans la
-- fenêtre ; une fraction née en 1973 dans un canton neuf (Dole-Sud-Ouest,
-- Lons-le-Saunier-Sud, Vesoul-Ouest) prend celle de la ville entière.
--
-- Réversible : `p147_trace`, rejouée en tête sous `appliquer` (idempotent).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p147_trace (
    quoi  text NOT NULL,   -- unit | version | membership
    cle   text NOT NULL,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p147_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p147_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p147_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p147_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p147_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- La composition, sous les noms de la base au 1958-12-01
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t147_comp;
CREATE TEMP TABLE t147_comp (dep text, circo text, canton text);
INSERT INTO t147_comp VALUES
-- Jura, 1re (Wikipédia : JO des 14-15 octobre 1958)
('39','39-01@1958','Arinthod'), ('39','39-01@1958','Beaufort'), ('39','39-01@1958','Bletterans'),
('39','39-01@1958','Les Bouchoux'), ('39','39-01@1958','Clairvaux-les-Lacs'), ('39','39-01@1958','Conliège'),
('39','39-01@1958','Lons-le-Saunier'), ('39','39-01@1958','Moirans-en-Montagne'), ('39','39-01@1958','Morez'),
('39','39-01@1958','Orgelet'), ('39','39-01@1958','Saint-Amour'), ('39','39-01@1958','Saint-Claude'),
('39','39-01@1958','Saint-Julien'), ('39','39-01@1958','Saint-Laurent'), ('39','39-01@1958','Sellières'),
('39','39-01@1958','Voiteur'),
-- Jura, 2e
('39','39-02@1958','Arbois'), ('39','39-02@1958','Champagnole'), ('39','39-02@1958','Chaumergy'),
('39','39-02@1958','Chaussin'), ('39','39-02@1958','Chemin'), ('39','39-02@1958','Dampierre'),
('39','39-02@1958','Dole'), ('39','39-02@1958','Gendrey'), ('39','39-02@1958','Montbarrey'),
('39','39-02@1958','Montmirey-le-Château'), ('39','39-02@1958','Nozeroy'),
('39','39-02@1958','Les Planches-en-Montagne'), ('39','39-02@1958','Poligny'),
('39','39-02@1958','Rochefort-sur-Nenon'), ('39','39-02@1958','Salins-les-Bains'),
('39','39-02@1958','Villers-Farlay'),
-- Haute-Saône, 1re (Wikipédia : JO des 14-15 octobre 1958)
('70','70-01@1958','Amance'), ('70','70-01@1958','Autrey-lès-Gray'), ('70','70-01@1958','Champlitte-et-le-Prélot'),
('70','70-01@1958','Combeaufontaine'), ('70','70-01@1958','Dampierre-sur-Salon'), ('70','70-01@1958','Fresne-Saint-Mamès'),
('70','70-01@1958','Gray'), ('70','70-01@1958','Gy'), ('70','70-01@1958','Jussey'), ('70','70-01@1958','Marnay'),
('70','70-01@1958','Pesmes'), ('70','70-01@1958','Port-sur-Saône'), ('70','70-01@1958','Rioz'),
('70','70-01@1958','Scey-sur-Saône-et-Saint-Albin'), ('70','70-01@1958','Vesoul'), ('70','70-01@1958','Vitrey'),
-- Haute-Saône, 2e (Wikipédia, sans référence ; cantons de 1958 : voir l'en-tête)
('70','70-02@1958','Champagney'), ('70','70-02@1958','Faucogney-et-la-Mer'), ('70','70-02@1958','Héricourt'),
('70','70-02@1958','Lure'), ('70','70-02@1958','Luxeuil-les-Bains'), ('70','70-02@1958','Mélisey'),
('70','70-02@1958','Montbozon'), ('70','70-02@1958','Noroy-le-Bourg'), ('70','70-02@1958','Saint-Loup-sur-Semouse'),
('70','70-02@1958','Saulx'), ('70','70-02@1958','Vauvillers'), ('70','70-02@1958','Villersexel');

DROP TABLE IF EXISTS t147_unit;
CREATE TEMP TABLE t147_unit (unit_id text, dep text, nom text);
INSERT INTO t147_unit VALUES
('39-01@1958', '39', 'Jura 1re circonscription'),
('39-02@1958', '39', 'Jura 2e circonscription'),
('70-01@1958', '70', 'Haute-Saône 1re circonscription'),
('70-02@1958', '70', 'Haute-Saône 2e circonscription');

-- Le canton de la base, par son nom, vivant au 1958-12-01.
DROP TABLE IF EXISTS t147_canton;
CREATE TEMP TABLE t147_canton AS
SELECT c.dep, c.circo, c.canton,
       (SELECT min(u.unit_id) FROM unit u
         WHERE u.niveau = 'canton' AND u.dep = c.dep AND u.nom = c.canton
           AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                        AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01')) AS canton_id
FROM   t147_comp c;

-- ---------------------------------------------------------------------------
-- Les poses : vie cantonale de l'atome ∩ [1958-01-01, 1986-11-24), moins ce
-- qui a déjà une circonscription.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t147_pose;
CREATE TEMP TABLE t147_pose AS
WITH a1 AS (
    -- règle de `113` : le canton du 1er décembre 1958
    SELECT DISTINCT m.atom_id, k.circo, 'canton_1958' AS regle
    FROM   membership m
    JOIN   t147_canton k ON k.canton_id = m.unit_id
    WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
),
a2 AS (
    -- sans canton ce jour-là (trou de la base) : le PREMIER canton de 1958
    -- qu'il ait dans la fenêtre — Arthenas, Monnetay, Belmont, La Lanterne
    SELECT DISTINCT ON (m.atom_id) m.atom_id, k.circo, 'premier_canton_1958' AS regle
    FROM   membership m
    JOIN   t147_canton k ON k.canton_id = m.unit_id
    WHERE  m.niveau = 'canton'
      AND  m.periode && daterange(DATE '1958-01-01', DATE '1986-11-24')
      AND  m.atom_id NOT IN (SELECT atom_id FROM a1)
    ORDER  BY m.atom_id, lower(m.periode)
),
a3 AS (
    -- une fraction née après 1958 (Dole, Lons-le-Saunier, Vesoul, 1973) dont
    -- le canton n'existait pas en 1958 : la circonscription de la ville entière
    SELECT DISTINCT f.atom_id, x.circo, 'ville_entiere' AS regle
    FROM   atom f
    JOIN  (SELECT atom_id, circo FROM a1 UNION SELECT atom_id, circo FROM a2) x
           ON x.atom_id = f.cassini      -- Dole entière : sans canton de 1955 à 1973
    WHERE  f.atom_id LIKE '%#%'
      AND  f.atom_id NOT IN (SELECT atom_id FROM a1 UNION SELECT atom_id FROM a2)
      AND  EXISTS (SELECT 1 FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                    WHERE m.atom_id = f.atom_id AND m.niveau = 'canton' AND u.dep IN ('39', '70')
                      AND m.periode && daterange(DATE '1958-01-01', DATE '1986-11-24'))
),
a AS (SELECT * FROM a1 UNION ALL SELECT * FROM a2 UNION ALL SELECT * FROM a3),
libre AS (
    SELECT a.atom_id, a.circo, a.regle,
           (SELECT range_agg(c.periode) FROM membership c
             WHERE c.atom_id = a.atom_id AND c.niveau = 'canton')
           * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
           - coalesce((SELECT range_agg(c.periode) FROM membership c
                        WHERE c.atom_id = a.atom_id AND c.niveau = 'circo'),
                      '{}'::datemultirange) AS mr
    FROM   a
)
SELECT l.atom_id, l.circo, l.regle, r AS periode
FROM   libre l, unnest(l.mr) r;

-- ---------------------------------------------------------------------------
-- Garde-fous
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(canton) INTO n, ex FROM t147_canton WHERE canton_id IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON INTROUVABLE au 1958-12-01 : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(canton_id) INTO n, ex
      FROM (SELECT canton_id FROM t147_canton GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(u.nom) INTO n, ex
      FROM unit u
     WHERE u.niveau = 'canton' AND u.dep IN ('39', '70')
       AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                    AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01')
       AND u.unit_id NOT IN (SELECT canton_id FROM t147_canton);
    IF n > 0 THEN
        RAISE EXCEPTION 'CANTON DE LA BASE NON RANGÉ : % (p. ex. %)', n, ex;
    END IF;
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t147_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p147_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex;
    END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait : unités, et poses par circonscription'
SELECT unit_id, nom FROM t147_unit ORDER BY 1;
SELECT circo, regle, count(DISTINCT atom_id) AS atomes, count(*) AS lignes,
       min(lower(periode)) AS du, max(upper(periode)) AS au
FROM   t147_pose GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false
FROM   t147_unit;
INSERT INTO p147_trace (quoi, cle) SELECT 'unit', unit_id FROM t147_unit;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t147_unit
    RETURNING unit_version_id)
INSERT INTO p147_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t147_pose
    RETURNING membership_id)
INSERT INTO p147_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p147_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : atomes à canton sans circonscription, aux deux dates de contrôle
-- (avant : 577 et 580 au 1960 ; attendu après : 0 et 0, hors atomes nés
-- après 1958 qui n'ont pas de canton au 1958-12-01)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : atomes à canton sans circonscription (attendu après application : 0 au 1960)'
SELECT d::date AS date, u.dep, count(DISTINCT m.atom_id) AS sans_circo
FROM  (VALUES ('1960-01-01'), ('1980-01-01')) x(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d::date
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
WHERE  u.dep IN ('39', '70')
  AND  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d::date)
GROUP  BY 1, 2 ORDER BY 1, 2;
