-- ============================================================================
-- histgis — 174_fausses_fractions_c68.sql : les « fractions » de communes
--           rurales que la lecture du recensement de 1968 a créées
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/174_fausses_fractions_c68.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/174_fausses_fractions_c68.sql
--   psql -d histgis -1 -v defaire=1 -f sql/174_fausses_fractions_c68.sql
--
-- Trouvé le 7 décembre 2026 (`sql/diag/diag_series_closes.sql` § 4, en écrivant
-- `173`). `c68` crée une fraction `<atome>#<canton>` chaque fois que le
-- recensement de 1968 range une commune dans deux cantons. Pour une ville,
-- c'est juste. Pour une commune rurale, c'est une ligne mal rangée : Aurimont
-- (Gers) reçoit « Canton Nord » (une ligne d'Auch) sous son code, et devient
-- deux fractions, 3202 et 3227, de 1968 à 1973.
--
-- LA POPULATION. Les fractions créées par `c68` (`c68_trace`, quoi = 'atom')
-- d'une commune qui n'a AUCUNE ancre de coupe (`coupe_ville_ancre`) : aucune
-- ligne ne la découpe, il n'y a rien à dessiner. 59 communes le 7 décembre,
-- moins deux vraies villes à plusieurs cantons dont les lignes restent à
-- tracer : Bagnolet (2378) et Sélestat (35751).
--
-- LE GESTE. Une appartenance d'une telle fraction est retirée quand la commune
-- ENTIÈRE est rattachée au même niveau pendant toute sa période : la commune
-- est déjà portée, la fraction la double. Le canton de la commune entière est
-- gardé : il prolonge ceux d'avant et d'après, quand la fraction contredit
-- (102 des 214 cas) c'est elle qui vient de la ligne mal rangée. Ce que la
-- commune entière ne couvre pas reste en place, et dans le diagnostic.
-- Les atomes-fractions restent dans `atom`, sans appartenance.
--
-- Réversible : `p174_trace`. Rejouable. Après `173`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p174_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p174_trace WHERE quoi = 'ancien';
TRUNCATE p174_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p174_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t174_retire;
CREATE TEMP TABLE t174_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       (SELECT w.unit_id FROM membership w
         WHERE w.atom_id = split_part(m.atom_id, '#', 1) AND w.niveau = m.niveau
           AND w.periode && m.periode ORDER BY w.valid_from LIMIT 1) AS unite_entiere
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  m.atom_id IN (SELECT cle FROM c68_trace WHERE quoi = 'atom')
  AND  split_part(m.atom_id, '#', 1) NOT IN ('2378', '35751')
  AND  NOT EXISTS (SELECT 1 FROM coupe_ville_ancre k
                    WHERE split_part(k.atom_id, '#', 1) = split_part(m.atom_id, '#', 1))
  AND  EXISTS (SELECT 1 FROM membership w
                WHERE w.atom_id = split_part(m.atom_id, '#', 1) AND w.niveau = m.niveau
                GROUP BY w.atom_id HAVING range_agg(w.periode) @> m.periode);

\echo '=== Ce qui sera retiré, par niveau'
SELECT niveau, count(DISTINCT split_part(atom_id, '#', 1)) AS communes, count(*) AS appartenances,
       count(*) FILTER (WHERE unit_id = unite_entiere) AS meme_unite,
       count(*) FILTER (WHERE unit_id <> unite_entiere) AS unite_contredite
FROM   t174_retire GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
INSERT INTO p174_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t174_retire;
DELETE FROM membership m USING t174_retire r WHERE m.membership_id = r.membership_id;
\echo '=== Trace'
SELECT quoi, count(*) FROM p174_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : ce qui reste des fractions c68 sans ancre (hors Bagnolet et Sélestat)'
SELECT split_part(m.atom_id, '#', 1) AS mere, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  m.atom_id IN (SELECT cle FROM c68_trace WHERE quoi = 'atom')
  AND  split_part(m.atom_id, '#', 1) NOT IN ('2378', '35751')
  AND  NOT EXISTS (SELECT 1 FROM coupe_ville_ancre k
                    WHERE split_part(k.atom_id, '#', 1) = split_part(m.atom_id, '#', 1))
ORDER  BY 1, 2, 4, 5;

\endif
