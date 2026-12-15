-- ============================================================================
-- histgis — 198_saint_pierre_marennes_1928.sql : le canton de Saint-Pierre
--           (d'Oléron) dans la circonscription de Marennes de 1928 à 1940
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/198_saint_pierre_marennes_1928.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/198_saint_pierre_marennes_1928.sql
--   psql -d histgis -1 -v defaire=1 -f sql/198_saint_pierre_marennes_1928.sql
--
-- Signalé par Adrien le 14 décembre 2026 : « pour les circo 1928-1940 [le
-- découpage] doit correspondre à 1815, le canton de Saint-Pierre va dans la
-- circo de Marennes. »
--
-- CONSTAT (14 décembre 2026). Canton par canton, les six circonscriptions
-- U1701@1928 à U1706@1928 reprennent exactement les collèges de 1815
-- (17-*@1815, Saujon dans Marennes depuis `192`), à UNE exception près : les
-- quatre atomes du canton 1731 (Saint-Pierre) étaient dans U1702@1928 (La
-- Rochelle), alors qu'ils sont dans le collège de Marennes en 1815 et dans
-- U1703@1876 (Marennes) en 1876. Ce fichier les passe dans U1703@1928.
--
-- Atomes : 31135 Saint-Denis-d'Oléron, 31925 Saint-Georges-d'Oléron,
-- 34086 Saint-Pierre-d'Oléron, N17486 La Brée-les-Bains.
--
-- Réversible : `p198_trace` garde l'unité d'avant. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p198_trace (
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
  FROM p198_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p198_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p198_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les atomes du canton de Saint-Pierre (1731) au milieu de la période,
-- rangés dans la circonscription de La Rochelle de 1928.
DROP TABLE IF EXISTS t198_pose;
CREATE TEMP TABLE t198_pose AS
SELECT m.membership_id, m.atom_id,
       'U1702@1928'::text AS ancien, 'U1703@1928'::text AS nouveau
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
WHERE  m.niveau = 'circo' AND m.unit_id = 'U1702@1928'
  AND  m.periode && daterange('1928-01-01', '1941-01-01');

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'U1703@1928' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ ABSENTE : U1703@1928';
    END IF;
    -- aucun atome du canton ne doit être ailleurs que dans La Rochelle ou Marennes
    SELECT count(*) INTO n
    FROM   membership m
    JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                       AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
    WHERE  m.niveau = 'circo' AND m.periode @> DATE '1934-01-01'
      AND  m.unit_id NOT IN ('U1702@1928', 'U1703@1928');
    IF n > 0 THEN RAISE EXCEPTION 'SAINT-PIERRE HORS DE LA ROCHELLE ET DE MARENNES : % rattachements', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p198_trace) AND (SELECT count(*) FROM t198_pose) <> 4 THEN
        RAISE EXCEPTION 'ATTENDU : 4 rattachements à reclasser (mesure du 14 décembre 2026), trouvé %',
            (SELECT count(*) FROM t198_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT p.atom_id, a.insee_geofla, p.ancien, p.nouveau
FROM   t198_pose p JOIN atom a USING (atom_id) ORDER BY p.atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t198_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p198_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p198_trace;
\endif

\echo ''
\echo '=== Recette : circonscriptions du canton de Saint-Pierre en 1934 (attendu : U1703@1928, 4)'
SELECT m.unit_id, count(*)
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
WHERE  m.niveau = 'circo' AND m.periode @> DATE '1934-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
