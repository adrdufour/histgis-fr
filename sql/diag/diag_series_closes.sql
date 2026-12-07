-- ============================================================================
-- histgis — diag_series_closes.sql : les séries de cantons qui s'arrêtent
--           avant 1999 alors que la commune vit encore (LECTURE SEULE)
--
--   psql -d histgis -f sql/diag/diag_series_closes.sql
--
-- `RESTE_A_FAIRE.md` § 8 : « une commune omise en fin de série ne laisse pas de
-- trou intérieur » — les mesures de trous (`137`, `diag_passages`) ne la voient
-- pas. Écrit le 7 décembre 2026.
--
-- Population : atomes entiers (non fractions) dont la dernière appartenance
-- cantonale finit dans ]1941, 1999[. Classe :
--   * `fusion`      — ANR cesse de dessiner l'atome à moins de 13 mois de là :
--                     la série s'arrête avec la commune ;
--   * `anr_avant`   — ANR cesse AVANT (atome rattaché par report) ;
--   * `relais`      — ANR continue, et des fractions de l'atome couvrent le
--                     lendemain (elles commencent ce jour-là ou avant) : ville
--                     découpée, voulu — mais si elles commencent AVANT, l'atome
--                     entier les doublait (§ 3) ;
--   * `relais_tard` — ANR continue, les fractions ne commencent que plus tard :
--                     la ville est SANS CANTON entre les deux (trou de ville) ;
--   * `rien`        — ANR continue, rien ne prend le relais.
-- ============================================================================
SET search_path TO histgis, public;

DROP TABLE IF EXISTS pg_temp.sc;
CREATE TEMP TABLE sc AS
WITH c AS (SELECT atom_id, max(valid_to) AS fin FROM membership WHERE niveau = 'canton' GROUP BY 1),
     g AS (SELECT atom_id, max(upper(periode)) AS fin_anr FROM atom_geom_anr GROUP BY 1)
SELECT c.atom_id, a.insee_geofla, c.fin, g.fin_anr,
       (SELECT min(m.valid_from) FROM membership m
         WHERE m.atom_id LIKE c.atom_id || '#%' AND m.niveau = 'canton'
           AND m.valid_to > c.fin) AS relais_des
FROM   c JOIN atom a USING (atom_id) LEFT JOIN g USING (atom_id)
WHERE  NOT a.fraction AND c.fin > DATE '1941-01-01' AND c.fin < DATE '1999-01-01';

ALTER TABLE sc ADD COLUMN classe text;
UPDATE sc SET classe = CASE
    WHEN fin_anr IS NULL OR fin_anr <= fin + 400 AND fin_anr >= fin - 400 THEN 'fusion'
    WHEN fin_anr < fin - 400 THEN 'anr_avant'
    WHEN relais_des <= fin THEN 'relais'
    WHEN relais_des IS NOT NULL THEN 'relais_tard'
    ELSE 'rien' END;

\echo '-- 1. par classe'
SELECT classe, count(*) FROM sc GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\echo '-- 2. relais_tard et rien : villes sans canton entre la fin de l''atome entier et ses fractions'
SELECT sc.atom_id, n.nom, sc.insee_geofla, sc.fin, sc.relais_des, sc.classe
FROM   sc LEFT JOIN noms_geofla n ON n.insee = sc.insee_geofla
WHERE  classe IN ('relais_tard', 'rien')
ORDER  BY sc.fin, n.nom;

\echo ''
\echo '-- 3. DOUBLONS : l''atome entier rattaché en même temps que ses fractions, même niveau'
\echo '   (le défaut que `144` et `167` ont retiré pour Cahors, Orléans, Dunkerque, Sens)'
DROP TABLE IF EXISTS pg_temp.fr;
CREATE TEMP TABLE fr AS
SELECT split_part(atom_id, '#', 1) AS mere, atom_id, niveau, periode
FROM   membership WHERE atom_id LIKE '%#%';
CREATE INDEX ON fr (mere, niveau);
ANALYZE fr;
DROP TABLE IF EXISTS pg_temp.dbl;
CREATE TEMP TABLE dbl AS
SELECT e.atom_id, e.niveau, e.unit_id, e.valid_from, e.valid_to, count(DISTINCT f.atom_id) AS fractions
FROM   membership e
JOIN   fr f ON f.mere = e.atom_id AND f.niveau = e.niveau AND f.periode && e.periode
WHERE  e.atom_id NOT LIKE '%#%'
GROUP  BY 1, 2, 3, 4, 5;
SELECT niveau, count(DISTINCT atom_id) AS atomes, count(*) AS periodes,
       round(sum(valid_to - valid_from) / 365.25) AS atome_annees
FROM   dbl GROUP BY 1 ORDER BY 1;
SELECT d.atom_id, n.nom, d.niveau, d.unit_id, d.valid_from, d.valid_to, d.fractions
FROM   dbl d JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY 2, 3, 5;

\echo ''
\echo '-- 4. FRACTIONS SANS ANCRE d''une commune qui n''en a aucune : pas de ligne de coupe,'
\echo '   donc rien à dessiner ; la plupart viennent de lignes du recensement de 1968'
\echo '   mal rangées (`c68`, Aurimont). `173` les ignore.'
SELECT split_part(m.atom_id, '#', 1) AS mere, n.nom,
       string_agg(DISTINCT m.atom_id, ', ') AS fractions,
       min(m.valid_from) AS du, max(m.valid_to) AS au,
       EXISTS (SELECT 1 FROM c68_trace t WHERE t.quoi = 'atom' AND t.cle = min(m.atom_id)) AS par_c68
FROM   membership m
JOIN   atom a ON a.atom_id = split_part(m.atom_id, '#', 1)
LEFT   JOIN noms_geofla n ON n.insee = a.insee_geofla
WHERE  m.atom_id LIKE '%#%'
  AND  NOT EXISTS (SELECT 1 FROM coupe_ville_ancre k WHERE split_part(k.atom_id, '#', 1) = split_part(m.atom_id, '#', 1))
GROUP  BY 1, 2 ORDER BY 6 DESC, 2;
