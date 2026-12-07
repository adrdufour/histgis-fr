-- histgis — diag_succession.sql : le sol des communes sans atome, par département
--
--   psql -d histgis -v d=1815-12-01 -v dep=12 -f sql/diag/diag_succession.sql
--
-- Rejoue `partition_un_dep` (84) dans une transaction annulée et classe les
-- faces qui n'avaient AUCUN candidat (sol qu'aucun atome vivant ne réclame, trous
-- ouverts sur le bord du treillis compris) :
--   succession   rendue au premier atome vivant dont un polygone ANR postérieur
--                la couvre (§ d bis de `84`, 6 décembre 2026) ;
--   comblement   restée au comblement, et on dit pourquoi :
--     successeur_pas_ne : un atome la couvre plus tard, mais n'a pas de
--                         rattachement à la date (Druelle avant 1837) ;
--     sans_successeur   : aucun polygone ANR postérieur ne la couvre.
-- Une ligne par (département, date, classe, propriétaire) au-delà de 1 ha.
\set ON_ERROR_STOP on
\pset footer off
SET search_path TO histgis, public;
BEGIN;
SELECT count(*) AS atomes FROM partition_un_dep(:'d'::date, :'dep') \gset
SELECT :'dep' AS dep, :'d'::date AS d, x.classe, s.atom_id AS proprio, x.successeur,
       count(*) AS faces, round((sum(ST_Area(x.geom)) / 1e6)::numeric, 2) AS km2
FROM  (SELECT f.pid, f.geom,
              CASE WHEN f.motif = 'succession' THEN 'succession'
                   WHEN c.atom_id IS NOT NULL   THEN 'successeur_pas_ne'
                   ELSE 'sans_successeur' END AS classe,
              c.atom_id AS successeur
       FROM   t84_face f
       LEFT   JOIN LATERAL (
              SELECT g.atom_id FROM atom_geom_anr g
              WHERE  g.geom && f.pt AND ST_Intersects(g.geom, f.pt)
                AND  lower(g.periode) > :'d'::date
              ORDER  BY lower(g.periode), g.atom_id LIMIT 1) c ON f.motif = 'comblement'
       WHERE  f.motif IN ('succession', 'comblement')
         AND  ST_Area(f.geom) > 1e4) x
JOIN   t84_prop p ON p.pid = x.pid
JOIN   LATERAL (SELECT s.atom_id FROM t84_src s
                WHERE p.empreinte = md5(ST_AsBinary(s.geom)) AND s.dedans
                ORDER BY s.atom_id LIMIT 1) s ON true
GROUP  BY 1, 2, 3, 4, 5;
ROLLBACK;
