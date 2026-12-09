-- ============================================================================
-- histgis — 176_circo_1986_trous.sql : les communes sans circonscription de
--           1986 à 2012 dont la circonscription ne fait pas de doute
--
--   psql -d histgis -f sql/176_circo_1986_trous.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/176_circo_1986_trous.sql
--
-- LE CONSTAT (9 décembre 2026). `RESTE_A_FAIRE.md` § 0 bis annonçait 13
-- communes blanches sur la carte de 1986-2012. Mesuré : 68 atomes ont un
-- canton sans circonscription sur une partie de [1986-11-24, 2012-06-10).
-- La plupart ne sont pas des indéterminations mais des oublis de clé : `28`
-- lit le tableau du ministère par commune de 2012, et une commune fusionnée
-- avant 2012 (villages détruits de la Meuse, Bruay et Labuissière, communes
-- de la Haute-Marne nées en 2012…) n'y figure pas, ou n'y figure qu'à partir
-- de la date d'un autre passage (1999).
--
-- LA RÈGLE, en deux temps, et rien d'autre :
--   B. une commune ENTIÈRE dont toutes les fractions ont, sur la période, une
--      seule et même circonscription de 1986, la prend sur son trou
--      (Bruay-la-Buissière 1986-1992, Villeneuve-d'Ascq 1986-1994) ;
--   A. un atome dont le canton, sur le trou, n'est pas dans la liste des
--      cantons partagés du ministère (`circo/circo_1986_indetermine.csv`), et
--      dont TOUTES les autres communes du canton ont une seule et même
--      circonscription de 1986 sur ce trou, la prend. Les voisines elles-mêmes
--      sans circonscription (autres villages détruits de la Meuse) ne comptent
--      pas. Joué après B (Labuissière n'a pour voisine que Bruay).
-- Le canton entier dans une seule circonscription : c'est la définition même
-- du tableau du ministère, qui ne divise que les 24 cantons de la liste.
--
-- CE QUI RESTE, ET RESTE EXPRÈS (à lire sur Gaudillère, § 5 et planches) :
-- Cappelle-la-Grande (1160) et Saint-Pol-sur-Mer (34255), la fraction de
-- Dunkerque au canton 5926 (1986-1994), Roubaix-Centre (29736#5975), les
-- arrondissements 2, 3, 8, 9 de Lyon et 1, 6, 10, 11, 12, 13, 15 de Marseille
-- (1999-2012). Ils sont dans des cantons partagés, ou ont plusieurs candidats.
--
-- RÉVERSIBLE ET REJOUABLE : `p176_trace`. Après `174`, en fin de chaîne : il
-- mesure ce qui est en base.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p176_trace (
    membership_id bigint NOT NULL,
    regle         text   NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p176_trace t WHERE m.membership_id = t.membership_id;
DELETE FROM p176_trace;
\endif

-- Les cantons partagés selon le ministère (codes de 2012 = unités de la base)
DROP TABLE IF EXISTS t176_partages;
CREATE TEMP TABLE t176_partages (canton text PRIMARY KEY);
INSERT INTO t176_partages VALUES
  ('1311'),('1351'),('1751'),('2613'),('5922'),('5924'),('5925'),('5926'),
  ('5933'),('5940'),('5966'),('5967'),('5971'),('5975'),('5977'),('6716'),
  ('6910'),('6911'),('6915'),('6922'),('6936'),('6952'),('6955'),('9309');

DROP TABLE IF EXISTS t176_pose;
CREATE TEMP TABLE t176_pose (atom_id text, unit_id text, debut date, fin date, regle text);

-- Les trous, recalculés avant chaque règle
CREATE OR REPLACE FUNCTION pg_temp.trous() RETURNS TABLE (atom_id text, trou daterange)
LANGUAGE sql AS $$
  WITH per AS (SELECT daterange('1986-11-24','2012-06-10') p),
  can AS (SELECT m.atom_id, range_agg(m.periode * per.p) r FROM histgis.membership m, per
           WHERE m.niveau='canton' AND m.periode && per.p GROUP BY m.atom_id),
  cir AS (SELECT m.atom_id, range_agg(m.periode) r FROM histgis.membership m
           WHERE m.niveau='circo' GROUP BY m.atom_id)
  SELECT can.atom_id, unnest(can.r - coalesce(cir.r, '{}'::datemultirange))
  FROM can LEFT JOIN cir USING (atom_id)
$$;

\echo '=== Avant : atomes sans circonscription 1986-2012'
SELECT count(DISTINCT atom_id) AS atomes FROM pg_temp.trous();

-- B. Commune entière : toutes ses fractions dans une seule circonscription
INSERT INTO t176_pose
SELECT t.atom_id, min(c.unit_id), lower(t.trou), upper(t.trou), 'B'
FROM   pg_temp.trous() t
JOIN   membership c ON c.atom_id LIKE t.atom_id || '#%' AND c.niveau = 'circo'
                   AND c.unit_id LIKE '%@1986' AND c.periode && daterange('1986-11-24','2012-06-10')
WHERE  t.atom_id NOT LIKE '%#%'
GROUP  BY t.atom_id, t.trou
HAVING count(DISTINCT c.unit_id) = 1;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', debut, fin FROM t176_pose WHERE regle = 'B'
  RETURNING membership_id)
INSERT INTO p176_trace (membership_id, regle) SELECT membership_id, 'B' FROM ins;
\endif

-- A. Canton non partagé, toutes les autres communes dans une seule circonscription.
--    Le trou est découpé par les appartenances de canton qui le traversent.
INSERT INTO t176_pose
SELECT q.atom_id, min(q.cand), q.debut, q.fin, 'A'
FROM (
  SELECT t.atom_id, mc.unit_id AS canton,
         lower(t.trou * mc.periode) AS debut, upper(t.trou * mc.periode) AS fin,
         c2.unit_id AS cand
  FROM   pg_temp.trous() t
  JOIN   membership mc ON mc.atom_id = t.atom_id AND mc.niveau = 'canton' AND mc.periode && t.trou
  JOIN   membership m2 ON m2.niveau = 'canton' AND m2.unit_id = mc.unit_id
                      AND m2.atom_id <> t.atom_id AND m2.periode && (t.trou * mc.periode)
  LEFT JOIN membership c2 ON c2.atom_id = m2.atom_id AND c2.niveau = 'circo'
                      AND c2.periode && (t.trou * mc.periode * m2.periode)
  WHERE  mc.unit_id NOT IN (SELECT canton FROM t176_partages)
    AND  t.atom_id NOT IN (SELECT atom_id FROM t176_pose WHERE regle = 'B')
) q
GROUP  BY q.atom_id, q.debut, q.fin
HAVING count(DISTINCT q.cand) = 1          -- les voisines sans circonscription
   AND min(q.cand) LIKE '%@1986';          -- (autres trous) ne comptent pas

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', debut, fin FROM t176_pose WHERE regle = 'A'
  RETURNING membership_id)
INSERT INTO p176_trace (membership_id, regle) SELECT membership_id, 'A' FROM ins;
\endif

\echo '=== Posé'
SELECT regle, count(*) AS appartenances, count(DISTINCT atom_id) AS atomes FROM t176_pose GROUP BY 1 ORDER BY 1;
SELECT p.regle, p.atom_id, a.insee_geofla, n.nom, p.unit_id, p.debut, p.fin
FROM   t176_pose p JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY a.insee_geofla, p.debut;

\echo '=== Ce qui reste (à blanc : avant pose de A ; appliqué : le reste réel)'
SELECT t.atom_id, a.insee_geofla, n.nom, t.trou
FROM   pg_temp.trous() t JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
WHERE  t.atom_id NOT IN (SELECT atom_id FROM t176_pose)
ORDER  BY a.insee_geofla, lower(t.trou);
