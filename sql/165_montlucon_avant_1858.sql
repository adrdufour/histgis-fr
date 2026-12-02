-- ============================================================================
-- histgis — 165_montlucon_avant_1858.sql : Montluçon entière avant la loi du
--           17 mars 1858 (a_inscrire n° 152, reste)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/165_montlucon_avant_1858.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/165_montlucon_avant_1858.sql
--   psql -d histgis -1 -v defaire=1 -f sql/165_montlucon_avant_1858.sql
--
-- La loi du 17 mars 1858 (Bulletin des lois, XIe série, B. n° 586, p. 394-395)
-- coupe le canton de Montluçon en deux, la ville par le Cher. Avant, la ville
-- n'est pas partagée. La base y mettait pourtant ses deux fractions
-- `23649#0320` et `#0321` dès 1815, toutes deux dans `C03-Montluçon` et dans les
-- mêmes circonscriptions : le tableau de suivi des villes (`tableau_villes.py`)
-- comptait donc 1815-1858 comme une période de partage non couverte par une
-- ligne. `144` a ramené la fin du canton unique au 1858-03-17 et laissé ce
-- point de côté.
--
-- Ici, avant le 1858-03-17, l'atome entier `23649` remplace les deux fractions,
-- au canton comme aux circonscriptions (même règle que Brive et Valence dans
-- `124`, Cholet dans `144`) :
--   retiré  toutes les périodes des deux fractions qui commencent avant le
--           1858-03-17 (2 de canton, 12 de circonscription) ;
--   posé    23649 aux mêmes unités, bornées au 1858-03-17 ; les fractions
--           gardent 03-03@1857 du 1858-03-17 au 1863-01-01.
--
-- Réversible : `p165_trace`. Rejouable. Après `164`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p165_trace (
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
DELETE FROM membership m USING p165_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p165_trace WHERE quoi = 'ancien';
TRUNCATE p165_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p165_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ce qui est retiré : les périodes des deux fractions commencées avant la loi
DROP TABLE IF EXISTS t165_retire;
CREATE TEMP TABLE t165_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id IN ('23649#0320', '23649#0321')
  AND  m.niveau IN ('canton', 'circo')
  AND  m.valid_from < DATE '1858-03-17';

-- ce qui est posé : l'atome entier jusqu'à la loi (une ligne par unité, les
-- deux fractions ayant les mêmes) ; les fractions pour le reste de la période
DROP TABLE IF EXISTS t165_pose;
CREATE TEMP TABLE t165_pose AS
SELECT DISTINCT '23649'::text AS atom_id, unit_id, niveau,
       valid_from AS du, least(valid_to, DATE '1858-03-17') AS au
FROM   t165_retire
UNION ALL
SELECT atom_id, unit_id, niveau, DATE '1858-03-17', valid_to
FROM   t165_retire
WHERE  valid_to > DATE '1858-03-17';

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p165_trace) THEN
        IF (SELECT count(*) FROM t165_retire) <> 14 THEN
            RAISE EXCEPTION 'ATTENDU : 14 périodes des fractions avant 1858 (2 canton, 12 circo), trouvé %',
                (SELECT count(*) FROM t165_retire);
        END IF;
        -- les deux fractions doivent avoir exactement les mêmes unités aux mêmes dates
        SELECT count(*) INTO n FROM (
            SELECT unit_id, niveau, valid_from, valid_to FROM t165_retire WHERE atom_id = '23649#0320'
            EXCEPT
            SELECT unit_id, niveau, valid_from, valid_to FROM t165_retire WHERE atom_id = '23649#0321') x;
        IF n > 0 THEN RAISE EXCEPTION 'LES DEUX FRACTIONS DIFFÈRENT AVANT 1858 : % périodes', n; END IF;
        IF (SELECT count(*) FROM t165_pose WHERE atom_id = '23649') <> 7 THEN
            RAISE EXCEPTION 'ATTENDU : 7 périodes de l''atome entier, trouvé %',
                (SELECT count(*) FROM t165_pose WHERE atom_id = '23649');
        END IF;
        -- l'atome entier doit être libre sur ce qu'on lui pose
        SELECT count(*) INTO n FROM t165_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau
           AND m.periode && daterange(p.du, p.au)
           AND m.membership_id NOT IN (SELECT membership_id FROM t165_retire);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées', n; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au FROM t165_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au FROM t165_pose
ORDER BY 1 DESC, 4, 2, 5;

\if :{?appliquer}
INSERT INTO p165_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t165_retire;
DELETE FROM membership m USING t165_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t165_pose
    RETURNING membership_id)
INSERT INTO p165_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p165_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Montluçon aux jalons (attendu : entier jusqu''en 1858, fractions ensuite, jamais les deux)'
SELECT d.jour, m.atom_id, m.niveau, m.unit_id
FROM   (VALUES (DATE '1816-01-01'), (DATE '1857-06-01'), (DATE '1858-06-01'), (DATE '1865-01-01')) d(jour)
JOIN   membership m ON m.atom_id LIKE '23649%' AND m.niveau IN ('canton', 'circo') AND m.periode @> d.jour
ORDER  BY 1, 3, 2;
\echo '=== Recette : atome entier et fractions en même temps (attendu : aucune ligne)'
SELECT e.niveau, e.unit_id, e.periode, f.atom_id, f.periode
FROM   membership e
JOIN   membership f ON f.atom_id LIKE '23649#%' AND f.niveau = e.niveau AND f.periode && e.periode
WHERE  e.atom_id = '23649';

\endif
