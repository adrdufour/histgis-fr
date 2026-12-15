-- ============================================================================
-- histgis — 192_saujon_marennes_1815.sql : le canton de Saujon dans le collège
--           (arrondissement électoral) de Marennes de 1815 à 1820
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/192_saujon_marennes_1815.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/192_saujon_marennes_1815.sql
--   psql -d histgis -1 -v defaire=1 -f sql/192_saujon_marennes_1815.sql
--
-- Signalé par Adrien le 13 décembre 2026 : « Saujon n'est pas dans la bonne
-- circonscription en 1815, il devrait être dans celle de Marennes. »
--
-- POURQUOI. La règle 1815-1820 du 17 (`circo/regles_1815_1870.py`) reprenait
-- les circonscriptions de 1876 en fusionnant Saintes-1 et Saintes-2 : Saujon,
-- saintais en 1876, suivait donc Saintes. Elle porte maintenant
-- `"deplacer": [(["Saujon"], "Marennes")]`, et `composition_1815_1870.csv` la
-- ligne `1815,1820,…,Marennes,Saujon`.
--
-- POURQUOI PAS `106`. Rejouer `106` sur le 17 efface et recrée toutes ses
-- appartenances de 1815-1870 ; `117` en a retouché depuis (Rochefort avant
-- 1852, La Rochelle sur l'atome de Laleu). Ce fichier change donc l'unité des
-- quatorze rattachements, sur place.
--
-- Réversible : `p192_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p192_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien
  FROM p192_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p192_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p192_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les atomes du canton de Saujon (1736) au milieu de la période, rangés dans
-- le collège de Saintes à partir du 1er janvier 1815.
DROP TABLE IF EXISTS t192_pose;
CREATE TEMP TABLE t192_pose AS
SELECT m.membership_id, m.atom_id,
       '17-Saintes@1815'::text AS ancien, '17-Marennes@1815'::text AS nouveau
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
WHERE  m.niveau = 'circo' AND m.unit_id = '17-Saintes@1815'
  AND  m.valid_from = DATE '1815-01-01';

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '17-Marennes@1815' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ ABSENTE : 17-Marennes@1815';
    END IF;
    -- aucun atome du canton ne doit rester ailleurs que dans Saintes ou Marennes
    SELECT count(*) INTO n
    FROM   membership m
    JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                       AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
    WHERE  m.niveau = 'circo' AND m.periode @> DATE '1817-01-01'
      AND  m.unit_id NOT IN ('17-Saintes@1815', '17-Marennes@1815');
    IF n > 0 THEN RAISE EXCEPTION 'SAUJON HORS DE SAINTES ET DE MARENNES : % rattachements', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p192_trace) AND (SELECT count(*) FROM t192_pose) <> 14 THEN
        RAISE EXCEPTION 'ATTENDU : 14 rattachements à reclasser (mesure du 13 décembre 2026), trouvé %',
            (SELECT count(*) FROM t192_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT atom_id, ancien, nouveau FROM t192_pose ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t192_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p192_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p192_trace;
\endif

\echo ''
\echo '=== Recette : collèges du canton de Saujon en 1817 (attendu : 17-Marennes@1815, 14)'
SELECT m.unit_id, count(*)
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
WHERE  m.niveau = 'circo' AND m.periode @> DATE '1817-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
