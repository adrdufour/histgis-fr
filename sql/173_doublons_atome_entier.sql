-- ============================================================================
-- histgis — 173_doublons_atome_entier.sql : l'atome entier d'une ville retiré
--           là où ses fractions sont déjà rattachées, au même niveau
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/173_doublons_atome_entier.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/173_doublons_atome_entier.sql
--   psql -d histgis -1 -v defaire=1 -f sql/173_doublons_atome_entier.sql
--
-- Trouvé le 7 décembre 2026 par `sql/diag/diag_series_closes.sql` § 3. Le
-- défaut que `144` (Cahors, Orléans…) et `167` (Dunkerque, Sens) ont retiré
-- ville par ville est général : 68 atomes au niveau canton, 96 au niveau
-- circo, sont rattachés EN ENTIER pendant que leurs fractions le sont aussi.
-- La plupart viennent des jalons de 1954 et 1968 (`c54`, `c68`), qui posent la
-- commune entière, et des circonscriptions de 1958 posées commune par commune
-- avant que les fractions ne reçoivent la leur. Une ville est alors comptée
-- deux fois, et la carte la tire tantôt entière, tantôt coupée.
--
-- LA RÈGLE. Pour chaque appartenance d'un atome entier, on retire les jours où
-- AU MOINS DEUX de ses fractions sont rattachées au même niveau (la ville est
-- coupée et ses morceaux sont posés). Le reste de la période est gardé : avant
-- et après les fractions, l'atome entier porte la ville. Là où une SEULE
-- fraction est posée, rien n'est retiré (la ville n'est pas couverte : retirer
-- l'atome entier y ouvrirait un trou) ; ces cas restent dans le diagnostic.
-- On ne regarde PAS l'unité : que l'atome entier soit au même canton que l'une
-- de ses fractions ou à un autre, il double la ville.
--
-- SEULES COMPTENT LES FRACTIONS QUI ONT UNE ANCRE de coupe
-- (`coupe_ville_ancre`), c'est-à-dire un morceau dessiné d'une ville
-- découpée. La première version à blanc comptait toutes les fractions, et
-- retirait la commune entière de petites communes rurales (Aurimont,
-- Bénouville, Bouligneux…) au profit de « fractions » de 1968-1973 que `c68` a
-- créées sur des lignes du recensement mal rangées (Aurimont : une ligne
-- « Canton Nord » sous son code). Ces fausses fractions sont un autre défaut,
-- listé au § 4 de `sql/diag/diag_series_closes.sql`.
--
-- Réversible : `p173_trace`. Rejouable. Après `172`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p173_trace (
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
DELETE FROM membership m USING p173_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p173_trace WHERE quoi = 'ancien';
TRUNCATE p173_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p173_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- les fractions, indexées par leur atome mère
DROP TABLE IF EXISTS t173_fr;
CREATE TEMP TABLE t173_fr AS
SELECT split_part(m.atom_id, '#', 1) AS mere, m.atom_id, m.niveau, m.periode
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  EXISTS (SELECT 1 FROM coupe_ville_ancre k WHERE k.atom_id = m.atom_id);
CREATE INDEX ON t173_fr (mere, niveau);
ANALYZE t173_fr;

-- les jours où au moins deux fractions d'une mère sont posées, par niveau
DROP TABLE IF EXISTS t173_couvert;
CREATE TEMP TABLE t173_couvert AS
SELECT a.mere, a.niveau, range_agg(a.periode * b.periode) AS mr
FROM   t173_fr a JOIN t173_fr b
       ON b.mere = a.mere AND b.niveau = a.niveau AND b.atom_id > a.atom_id AND b.periode && a.periode
GROUP  BY 1, 2;

-- les appartenances d'atome entier touchées, et ce qui en reste
DROP TABLE IF EXISTS t173_retire;
CREATE TEMP TABLE t173_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       datemultirange(m.periode) - c.mr AS reste
FROM   membership m
JOIN   t173_couvert c ON c.mere = m.atom_id AND c.niveau = m.niveau AND c.mr && m.periode
WHERE  m.atom_id NOT LIKE '%#%';

DROP TABLE IF EXISTS t173_pose;
CREATE TEMP TABLE t173_pose AS
SELECT r.atom_id, r.unit_id, r.niveau, lower(p) AS du, upper(p) AS au
FROM   t173_retire r, unnest(r.reste) p;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t173_pose WHERE du >= au OR du IS NULL OR au IS NULL;
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % morceau(x) vide(s) ou ouvert(s)', n; END IF;
END $$;

\echo '=== Ce qui sera fait, par niveau'
SELECT r.niveau, count(DISTINCT r.atom_id) AS atomes, count(*) AS retirees,
       (SELECT count(*) FROM t173_pose p WHERE p.niveau = r.niveau) AS morceaux_gardes,
       round(sum((r.valid_to - r.valid_from)
                 - coalesce((SELECT sum(p.au - p.du) FROM t173_pose p
                              WHERE p.atom_id = r.atom_id AND p.niveau = r.niveau
                                AND p.unit_id = r.unit_id AND p.du >= r.valid_from AND p.au <= r.valid_to), 0))
             / 365.25) AS atome_annees_retirees
FROM   t173_retire r GROUP BY 1 ORDER BY 1;

\echo '=== Détail'
SELECT r.atom_id, n.nom, r.niveau, r.unit_id, r.valid_from, r.valid_to, r.reste
FROM   t173_retire r JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY 2, 3, 5;

\if :{?appliquer}
INSERT INTO p173_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t173_retire;
DELETE FROM membership m USING t173_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t173_pose
    RETURNING membership_id)
INSERT INTO p173_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p173_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atome entier et deux fractions ou plus en même temps (attendu : aucune ligne)'
SELECT m.atom_id, m.niveau, m.unit_id, m.periode
FROM   membership m
JOIN   t173_couvert c ON c.mere = m.atom_id AND c.niveau = m.niveau AND c.mr && m.periode
WHERE  m.atom_id NOT LIKE '%#%';

\endif
