-- ============================================================================
-- histgis — 208_seine_circo_1945_1958_noms.sql : « Paris 1e à 3e
--           circonscription (1945-1958) » renommées « Seine 1e à 3e »
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/208_seine_circo_1945_1958_noms.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/208_seine_circo_1945_1958_noms.sql
--   psql -d histgis -1 -v defaire=1 -f sql/208_seine_circo_1945_1958_noms.sql
--   APRÈS `55` (qui crée `V1945_1958#1` à `#3`) et `88` (`#4` à `#6`).
--
-- POURQUOI. De 1945 à 1958, la Seine élit ses députés au scrutin de liste dans
-- six circonscriptions départementales : trois dans Paris, trois en banlieue.
-- C'est une seule série, numérotée de 1 à 6 dans le département de la Seine
-- (`88` le dit : « les circonscriptions 4 à 6 continuent la série 1 à 3 de
-- Paris »). `55` nomme les trois premières comme toutes ses circonscriptions
-- parisiennes, « Paris Ne circonscription », et `88` les trois suivantes
-- « Seine Ne circonscription ». La carte de 1950 montrait donc « Paris 1e » à
-- côté de « Seine 4e », comme si c'étaient deux séries. Paris n'est pas un
-- département avant 1968.
--
-- CE QUI EST FAIT. Les trois `unit.nom` et les trois `unit_version.nom` de
-- `V1945_1958#1` à `#3` : « Paris » devient « Seine ». Rien d'autre ne bouge,
-- ni rattachement ni code (`75-1` à `75-3`, comme `75-4` à `75-6`).
--
-- CE QUI N'EST PAS FAIT. Les autres séries parisiennes gardent « Paris » : sous
-- la IIIᵉ République et de 1958 à 1967, les circonscriptions de Paris sont
-- numérotées dans Paris (arrondissements), et celles de la banlieue à part ;
-- les nommer « Seine » serait faux.
--
-- Réversible, rejouable : `p208_trace` garde l'ancien nom de chaque ligne.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p208_trace (
    quoi       text NOT NULL,          -- unit | unit_version
    cle        text NOT NULL,          -- unit_id | unit_version_id
    ancien_nom text NOT NULL,
    pose       timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
UPDATE unit u SET nom = t.ancien_nom
  FROM p208_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
UPDATE unit_version v SET nom = t.ancien_nom
  FROM p208_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM p208_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int; m int;
BEGIN
    SELECT count(*) INTO n FROM unit
     WHERE unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND nom ~ '^Paris [123]e circonscription';
    SELECT count(*) INTO m FROM unit_version
     WHERE unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND nom ~ '^Paris [123]e circonscription';
    IF n <> 3 OR m <> 3 THEN
        RAISE EXCEPTION 'PRÉREQUIS : % unité(s) et % version(s) « Paris » trouvées sur 3 et 3 (55 non joué, ou déjà renommées hors trace ?)', n, m;
    END IF;
END $$;

\echo '=== À renommer'
SELECT 'unit' AS quoi, unit_id AS cle, nom FROM unit
 WHERE unit_id LIKE 'V1945\_1958#%' AND nom ~ '^Paris '
UNION ALL
SELECT 'unit_version', unit_version_id::text, nom FROM unit_version
 WHERE unit_id LIKE 'V1945\_1958#%' AND nom ~ '^Paris '
ORDER BY 1, 2;

\if :{?appliquer}
WITH up AS (
    UPDATE unit u SET nom = regexp_replace(u.nom, '^Paris ', 'Seine ')
     WHERE u.unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND u.nom ~ '^Paris '
    RETURNING u.unit_id, regexp_replace(u.nom, '^Seine ', 'Paris ') AS ancien)
INSERT INTO p208_trace (quoi, cle, ancien_nom) SELECT 'unit', unit_id, ancien FROM up;
WITH up AS (
    UPDATE unit_version v SET nom = regexp_replace(v.nom, '^Paris ', 'Seine ')
     WHERE v.unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND v.nom ~ '^Paris '
    RETURNING v.unit_version_id, regexp_replace(v.nom, '^Seine ', 'Paris ') AS ancien)
INSERT INTO p208_trace (quoi, cle, ancien_nom)
SELECT 'unit_version', unit_version_id::text, ancien FROM up;
\echo '=== Trace'
SELECT quoi, count(*) FROM p208_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : la série de la Seine en 1950 (attendu : Seine 1e à 6e)'
SELECT u.unit_id, u.nom, v.nom AS nom_1950
  FROM unit u
  LEFT JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> DATE '1950-06-01'
 WHERE u.unit_id LIKE 'V1945\_1958#%'
 ORDER BY u.unit_id;

\endif
