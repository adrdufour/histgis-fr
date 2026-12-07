-- ============================================================================
-- histgis — 158_circo_1958_restes.sql : les derniers atomes à canton sans
--           circonscription de 1958 lisibles dans l'ordonnance 58-945
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/158_circo_1958_restes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/158_circo_1958_restes.sql
--   psql -d histgis -1 -v defaire=1 -f sql/158_circo_1958_restes.sql
--
-- LA SOURCE. Tableau de l'ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`), lu le 29 novembre 2026 :
--   Saône-et-Loire (l. 2870) : 3e « Autun, Couches-les-Mines, le Creusot,
--     [...] » ; 5e « Buxy, Chagny, [...] Montceau-les-Mines, [...] ».
--     LECTURE FAUSSE pour Montceau (7 décembre 2026) : cette liste est la 4e,
--     les titres « 4e » et « 5* » de l'OCR précèdent les deux listes. `172`
--     reclasse Montceau et Saint-Vallier en 71-04@1958.
--   Tarn (l. 3604) : 1re « Alban, Albi, Carmaux, [...] ».
--   Corse (l. 1097) : 2e « Bastia-I, Bastia-II, Borgo, [...] ».
--   Rhône (l. 2735) : 7e « Limonest, Neuville-sur-Saône, Saint-Genis-Laval ;
--     commune de Tassin-la-Demi-Lune » ; 8e « [...] Vaugneray (moins commune
--     de Tassin-la-Demi-Lune) ».
--   Isère : Saint-Vérand, rattaché par la passe `c54` au canton de Meylan
--     (3850, qui n'existe pas en 1954), est du canton de Saint-Marcellin (3830)
--     avant 1954 et après 1973 : son canton est corrigé, et il reçoit la
--     circonscription de Saint-Marcellin (38-04@1958, puis 38-04@1973).
--
--   Finistère (l. 1330) : 2e « Brest-I, Brest-II, Brest-III » ; Savoie
--     (l. 2941) : 1re « Aix-les-Bains, [...] » ; Haute-Savoie (l. 2960) :
--     1re « [...] Annecy-Nord, Annecy-Sud, [...] ». Brest, Aix-les-Bains,
--     Annecy et Champforgeuil (canton de Chalon-Nord, 5e) n'ont aucun canton
--     en base pendant une partie de la période (passe `c54`) : la ville
--     entière est dans une seule circonscription, posée sur tous ses atomes
--     et sur l'atome entier jusqu'au premier canton de la commune.
--
-- LE GESTE. Pose sur la vie cantonale de chaque atome, dans la version de
-- l'unité, là où il n'a aucune circonscription. Aucune unité créée.
--
-- Réversible : `p158_trace`. Rejouable. Après `157`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p158_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p158_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p158_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p158_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p158_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Saint-Vérand : canton
DROP TABLE IF EXISTS t158_reclasse;
CREATE TEMP TABLE t158_reclasse AS
SELECT membership_id, unit_id AS ancien, '3830'::text AS neuf FROM membership
WHERE  atom_id = '34913' AND niveau = 'canton' AND unit_id = '3850' AND valid_to <= DATE '1973-09-23';

-- atomes des cantons au 1965-01-01 et leur circonscription
DROP TABLE IF EXISTS t158_atome;
CREATE TEMP TABLE t158_atome AS
SELECT DISTINCT m.atom_id, CASE WHEN a.insee_geofla = '69244' THEN '69-07@1958' ELSE c.circo END AS circo
FROM   (VALUES ('7114', '71-03@1958'), ('7131', '71-05@1958'), ('8102', '81-01@1958'),
               ('2003', '20-02@1958'), ('2004', '20-02@1958'), ('6931', '69-08@1958')) c(canton, circo)
JOIN   membership m ON m.unit_id = c.canton AND m.niveau = 'canton' AND m.periode @> DATE '1965-01-01'
JOIN   atom a ON a.atom_id = m.atom_id
UNION
SELECT '34913', '38-04@1958'
UNION
SELECT '34913', '38-04@1973'
UNION
-- villes entières dans une seule circonscription, sans canton en base sur une
-- partie de 1958-1986 (passe `c54`) : tous leurs atomes
SELECT a.atom_id, v.circo
FROM   (VALUES ('29019', '29-02@1958'),    -- Brest (Brest-I, II, III : 2e)
               ('73008', '73-01@1958'),    -- Aix-les-Bains (1re)
               ('74010', '74-01@1958'),    -- Annecy (Annecy-Nord, -Sud : 1re)
               ('71081', '71-05@1958')) v(insee, circo)   -- Champforgeuil (canton de Chalon-Nord, 5e)
JOIN   atom a ON a.insee_geofla = v.insee;

-- et l'atome entier hors vie cantonale, jusqu'au premier canton de la commune
DROP TABLE IF EXISTS t158_hors;
CREATE TEMP TABLE t158_hors (atom_id text, circo text, du date, au date);
INSERT INTO t158_hors VALUES
('5761',  '29-02@1958', '1958-01-01', '1968-01-01'),
('319',   '73-01@1958', '1958-01-01', '1985-03-10'),
('891',   '74-01@1958', '1958-01-01', '1973-09-23'),
('7932',  '71-05@1958', '1958-01-01', '1973-09-23');

DROP TABLE IF EXISTS t158_pose;
CREATE TEMP TABLE t158_pose AS
SELECT x.atom_id, x.circo, r AS periode
FROM   t158_atome x
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = x.circo,
       unnest( (coalesce((SELECT range_agg(c.periode) FROM membership c
                           WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
                + CASE WHEN x.atom_id = '34913' THEN datemultirange(daterange(DATE '1954-01-01', DATE '1998-03-15'))
                       ELSE '{}'::datemultirange END)
             * v.v * datemultirange(daterange(DATE '1958-01-01', DATE '1986-11-24'))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, r
FROM   t158_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t158_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo'
      JOIN unit u ON u.unit_id = m.unit_id AND u.segment_depuis = split_part(x.circo, '@', 2)::int
     WHERE m.unit_id <> x.circo AND m.periode && daterange('1958-01-01', '1986-11-24');
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'canton 3850 -> 3830' AS geste, count(*) FROM t158_reclasse
UNION ALL
SELECT circo, count(*) FROM t158_pose WHERE NOT isempty(periode) GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
INSERT INTO p158_trace (quoi, cle, ancien) SELECT 'reclasse', membership_id::text, ancien FROM t158_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t158_reclasse r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t158_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p158_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p158_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes à canton sans circonscription au 1965-01-01 (attendu : Marseille, Paris)'
SELECT u.dep, count(*) FROM membership m JOIN unit u USING (unit_id)
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1965-01-01'
  AND  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1965-01-01')
GROUP  BY 1 ORDER BY 1;

\endif
