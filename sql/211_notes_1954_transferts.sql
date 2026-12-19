-- ============================================================================
-- histgis — 211_notes_1954_transferts.sql : trous de canton 1941-1968 comblés
--           par les transferts que datent les notes du recensement de 1954
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/211_notes_1954_transferts.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/211_notes_1954_transferts.sql
--   psql -d histgis -1 -v defaire=1 -f sql/211_notes_1954_transferts.sql
--   Après `210`, AVANT `209` (il pose lui-même la liste 1945-1958 de ses atomes).
--
-- LA SOURCE. Les renvois de bas de page du volume « Population de la France,
-- recensement de 1954 » (`cog1954/ocr_brut`) : « Par décret du …, la commune
-- de X, qui était rattachée au canton de A, est désormais rattachée au canton
-- de B. » 64 transferts relevés à la main dans `cog1954/notes_transferts_1954.csv`
-- (page, date du décret, A, B) ; confrontés à la base dans
-- `build/diag/notes_1954_confrontees.csv` (19 décembre).
--
-- CE QUE DIT LA CONFRONTATION.
--   * 32 sont déjà en base, à quelques jours près (date de parution estimée
--     par `cantons/transferts_tables_jo.csv`) : rien à faire ;
--   * 28 tombent dans un trou : A jusqu'au 1941-01-01, puis rien jusqu'à B en
--     1954, 1968, 1972 ou 1985 (trous de `137`, RESTE § 1). Le décret est
--     l'acte, B l'absorbante, A le bord gauche : on comble ;
--   * 2 communes non retrouvées (Sainte-Suzanne-en-Bauptois, Zollingen) ;
--   * restent hors de ce passage : Arthenas (39), Dossenheim-sur-Zinsel et
--     Neuwiller-lès-Saverne (67), date du décret illisible ; le bord gauche de
--     Blonville-sur-Mer et Tourgéville (14), que l'acte dit à Dozulé quand la
--     base les met à Pont-l'Évêque jusqu'en 1941 (seul le côté droit, à
--     Trouville, est posé).
--
-- CE QUI EST POSÉ, POUR CHAQUE CAS.
--   * canton A sur [1941-01-01, décret) si le trou commence au 1941-01-01 ;
--   * canton B sur [décret, première appartenance suivante), qui doit être B
--     (sinon REFUS) ; à Carpiquet le bord gauche reste celui de la base
--     (1947-11-21, parution au JO) et B est Caen-Ouest (1409), le « Caen
--     2e canton » de la table du JO ;
--   * la liste départementale L<dep>01@1945 sur la part de [1945, 1958) ;
--   * sur la part postérieure au 1958-01-01, la circonscription de 1958 que
--     portent tous les autres atomes du canton B au début ET à la fin du
--     segment (si elles ne sont pas une seule, rien n'est posé).
-- Rien n'est posé là où l'atome a déjà une appartenance du même niveau.
--
-- LA DATE. La bascule est à la date du décret. Les transferts déjà en base
-- basculent à la parution au JO, quelques jours après (date estimée par la
-- page de la table analytique) ; `164` avait pris pour Senneville-sur-Fécamp
-- le jalon du 1955-01-01 (décret du 24 août 1953), qu'on ne touche pas ici.
--
-- Réversible, rejouable : `p211_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p211_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t211_cas;
CREATE TEMP TABLE t211_cas (
    atom_id text, insee text, commune text, page text, decret date,
    avant text,        -- canton A (NULL : bord gauche non posé)
    apres text         -- canton B
);
INSERT INTO t211_cas VALUES
  ('4556',  '14079', 'Blonville-sur-Mer',           'p0185', '1949-04-22', NULL,   '1435'),
  ('37853', '14701', 'Tourgéville',                 'p0185', '1949-04-22', NULL,   '1435'),
  ('6975',  '14137', 'Carpiquet',                   'p0187', '1947-11-12', NULL,   '1409'),
  ('41075', '16422', 'Vouzan',                      'p0213', '1953-10-09', '1628', '1603'),
  ('8049',  '21142', 'Chanceaux',                   'p0248', '1950-08-07', '2136', '2130'),
  ('30433', '24528', 'Sceau-Saint-Angel',           'p0284', '1950-10-18', '2409', '2426'),
  ('8865',  '26089', 'Chaudebonne',                 'p0300', '1949-09-29', '2617', '2618'),
  ('29471', '26287', 'Roynac',                      'p0304', '1948-06-21', '2608', '2615'),
  ('30757', '26297', 'Saint-Bonnet-de-Valclérieux', 'p0304', '1947-01-16', '2611', '2621'),
  ('31433', '26306', 'Sainte-Jalle',                'p0304', '1947-01-16', '2603', '2618'),
  ('8967',  '27153', 'Chauvincourt',                'p0309', '1947-06-23', '2720', '2715'),
  ('25600', '31403', 'Ondes',                       'p0352', '1947-05-05', '3114', '3115'),
  ('23594', '32288', 'Montiron',                    'p0361', '1951-11-26', '3226', '3209'),
  ('36667', '36218', 'Sougé',                       'p0397', '1950-09-11', '3610', '3606'),
  ('13743', '37106', 'La Ferrière',                 'p0401', '1951-10-31', '3717', '3706'),
  ('18920', '40147', 'Laurède',                     'p0431', '1948-06-16', '4012', '4014'),
  ('33549', '40275', 'Saint-Maurice-sur-Adour',     'p0433', '1948-12-06', '4022', '4007'),
  ('9670',  '42066', 'Cleppé',                      'p0442', '1948-05-10', '4202', '4207'),
  ('24701', '42155', 'Nervieux',                    'p0442', '1948-05-10', '4202', '4207'),
  ('27465', '42174', 'Poncins',                     'p0442', '1948-05-10', '4202', '4207'),
  ('7024',  '46061', 'Cassagnes',                   'p0469', '1954-05-10', '4607', '4623'),
  ('40423', '55581', 'Willeroncourt',               'p0562', '1949-09-08', '5505', '5511'),
  ('6288',  '76055', 'Baons-le-Comte',              'p0762', '1949-05-27', '7654', '7655'),
  ('6958',  '77062', 'Carnetin',                    'p0777', '1951-07-13', '7706', '7714'),
  ('13497', '77176', 'Faremoutiers',                'p0779', '1951-04-10', '7727', '7707'),
  ('25782', '78470', 'Orphin',                      'p0796', '1950-10-21', '7809', '7834'),
  ('37040', '80746', 'Talmas',                      'p0823', '1949-04-11', '8020', '8041');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p211_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p211_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 1. Les segments de canton -------------------------------------------------
-- la base sans ce que ce passage a posé (pour qu'un essai à blanc après
-- application voie les mêmes bords)
DROP TABLE IF EXISTS t211_base;
CREATE TEMP TABLE t211_base AS
SELECT m.* FROM membership m
 WHERE m.niveau = 'canton' AND m.atom_id IN (SELECT atom_id FROM t211_cas)
   AND NOT EXISTS (SELECT 1 FROM p211_trace t WHERE t.cle = m.membership_id::text);

DROP TABLE IF EXISTS t211_seg;
CREATE TEMP TABLE t211_seg AS
WITH bords AS (
    SELECT c.*,
           (SELECT max(upper(m.periode)) FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) < c.decret)                     AS fin_gauche,
           (SELECT m.unit_id FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) < c.decret
             ORDER BY lower(m.periode) DESC LIMIT 1)                AS unit_gauche,
           (SELECT min(lower(m.periode)) FROM t211_base m
             WHERE m.atom_id = c.atom_id 
               AND lower(m.periode) >= c.decret)                    AS debut_droit
      FROM t211_cas c)
SELECT b.*, s.unit_id, s.du, s.au,
       (SELECT m.unit_id FROM t211_base m
         WHERE m.atom_id = b.atom_id 
           AND lower(m.periode) = b.debut_droit)                    AS unit_droit
  FROM bords b
 CROSS JOIN LATERAL (VALUES
        (b.avant, DATE '1941-01-01', b.decret),
        (b.apres, greatest(b.decret, b.fin_gauche), b.debut_droit)) s(unit_id, du, au)
 WHERE s.unit_id IS NOT NULL
   AND (s.unit_id = b.apres OR b.fin_gauche = DATE '1941-01-01');

DO $$
DECLARE r record; n int;
BEGIN
    FOR r IN SELECT * FROM t211_seg LOOP
        IF r.unit_id = r.apres AND r.unit_droit IS DISTINCT FROM r.apres THEN
            RAISE EXCEPTION 'REFUS : % (%) : le bord droit (% au %) n''est pas le canton d''arrivée %',
                r.commune, r.atom_id, r.unit_droit, r.debut_droit, r.apres;
        END IF;
        IF r.unit_id = r.avant AND r.unit_gauche IS DISTINCT FROM r.avant THEN
            RAISE EXCEPTION 'REFUS : % (%) : le bord gauche (%) n''est pas le canton de départ %',
                r.commune, r.atom_id, r.unit_gauche, r.avant;
        END IF;
        IF r.du >= r.au THEN
            RAISE EXCEPTION 'REFUS : % (%) : segment vide % → %', r.commune, r.atom_id, r.du, r.au;
        END IF;
        SELECT count(*) INTO n FROM t211_base m
         WHERE m.atom_id = r.atom_id AND m.periode && daterange(r.du, r.au);
        IF n > 0 THEN
            RAISE EXCEPTION 'REFUS : % (%) : canton déjà occupé sur [%, %)', r.commune, r.atom_id, r.du, r.au;
        END IF;
    END LOOP;
END $$;

-- § 2. Les circonscriptions ------------------------------------------------
DROP TABLE IF EXISTS t211_pose;
CREATE TEMP TABLE t211_pose (atom_id text, unit_id text, niveau text, du date, au date, motif text);

INSERT INTO t211_pose
SELECT atom_id, unit_id, 'canton', du, au, commune || ', décret du ' || decret || ' (' || page || ')'
  FROM t211_seg;

-- liste départementale 1945-1958
INSERT INTO t211_pose
SELECT s.atom_id, 'L' || substr(s.insee, 1, 2) || '01@1945', 'circo',
       greatest(s.du, DATE '1945-01-01'), least(s.au, DATE '1958-01-01'),
       s.commune || ', liste départementale'
  FROM t211_seg s
 WHERE s.du < DATE '1958-01-01' AND s.au > DATE '1945-01-01'
   AND EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = 'L' || substr(s.insee, 1, 2) || '01@1945');

-- circonscription de 1958 : celle des autres atomes du canton, au début et à la fin
INSERT INTO t211_pose
SELECT s.atom_id, d.c, 'circo', greatest(s.du, DATE '1958-01-01'), s.au,
       s.commune || ', circonscription de tout le canton ' || s.unit_id
  FROM t211_seg s
 CROSS JOIN LATERAL (
        SELECT min(m2.unit_id) AS c, count(DISTINCT m2.unit_id) AS n, j.jour
          FROM (VALUES (greatest(s.du, DATE '1958-01-01')), (s.au - 1)) j(jour)
          JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = s.unit_id
                            AND m1.periode @> j.jour AND m1.atom_id <> s.atom_id
          JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id
                            AND m2.periode @> j.jour
         GROUP BY j.jour) d0
 CROSS JOIN LATERAL (SELECT d0.c) d(c)
 WHERE s.au > DATE '1958-01-01'
 GROUP BY s.atom_id, d.c, s.du, s.au, s.commune, s.unit_id
HAVING count(*) = 2 AND bool_and(d0.n = 1) AND count(DISTINCT d0.c) = 1;

-- rien là où l'atome a déjà quelque chose du même niveau
DELETE FROM t211_pose p USING membership m
 WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
   AND m.periode && daterange(p.du, p.au)
   AND NOT EXISTS (SELECT 1 FROM p211_trace t WHERE t.cle = m.membership_id::text);

\echo '=== À poser'
SELECT atom_id, niveau, unit_id, du, au, motif FROM t211_pose ORDER BY motif, niveau, du;
SELECT niveau, count(*) AS rattachements, count(DISTINCT atom_id) AS atomes FROM t211_pose GROUP BY 1;

\echo '=== Segments de canton sans circonscription de 1958 (canton partagé ou vide)'
SELECT s.commune, s.unit_id, greatest(s.du, DATE '1958-01-01') AS du, s.au
  FROM t211_seg s
 WHERE s.au > DATE '1958-01-01'
   AND NOT EXISTS (SELECT 1 FROM t211_pose p WHERE p.atom_id = s.atom_id AND p.niveau = 'circo'
                     AND p.du >= DATE '1958-01-01')
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = s.atom_id AND m.niveau = 'circo'
                     AND m.periode && daterange(greatest(s.du, DATE '1958-01-01'), s.au));

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t211_pose
    RETURNING membership_id)
INSERT INTO p211_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p211_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : atomes du passage sans canton entre 1941 et leur bord droit (attendu : Blonville, Tourgéville avant le décret)'
SELECT c.commune, min(y) AS de, max(y) AS a, count(*) AS annees
  FROM t211_cas c
 CROSS JOIN generate_series(1941, 1967) y
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                     AND m.periode @> make_date(y, 7, 1))
   AND make_date(y, 7, 1) < (SELECT min(lower(m.periode)) FROM membership m
                               WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                                 AND lower(m.periode) > c.decret)
 GROUP BY 1 ORDER BY 1;

\endif
