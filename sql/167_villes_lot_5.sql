-- ============================================================================
-- histgis — 167_villes_lot_5.sql : Dunkerque, Saint-Omer, Sens, Auxerre
--           (a_inscrire n° 267, 268, 270)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/167_villes_lot_5.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/167_villes_lot_5.sql
--   psql -d histgis -1 -v defaire=1 -f sql/167_villes_lot_5.sql
--
-- Demande d'Adrien du 1er décembre 2026 : « traite les autres entrées de
-- a_inscrire en base qui ne sont pas déjà faites ». Des 33 entrées sans mention
-- d'inscription, ces trois-là se font sans créer d'unité ni de fraction et sans
-- arbitrage ; les autres sont des constats déjà réglés, des questions ou des
-- créations (voir le journal du 1er décembre).
--
-- 267 DUNKERQUE. L'atome entier `12297` est à Dunkerque-Est (5925) et en
--   59-11@1958 de 1968 au 1982-03-14, en même temps que ses fractions `#5925` et
--   `#5926` : doublon des fractions, retiré (même geste que Cahors ou Orléans
--   dans `144`). Petite-Synthe (36956) garde son appartenance (règle d'Adrien
--   du 13 octobre 2026 pour les communes fusionnées, entrée 78).
-- 268 SAINT-OMER. Décret 84-1236 du 24 décembre 1984, art. 5 : canton d'Arques
--   avec la part de Saint-Omer à l'est du canal. `33826#6262` posé du
--   1985-03-10 (premier tour) au 1992-03-22, en 6262 et en 62-08@1958 jusqu'au
--   1986-11-24 (Saint-Omer est entière dans la 8e de 58-945). La ligne
--   `62765-1985-arques` et son ancre existent déjà.
-- 270 SENS ET AUXERRE. Décret 73-774 du 2 août 1973 : Sens-Nord coupé en
--   Nord-Est / Sud-Est, Sens-Sud renommé Ouest ; Auxerre-Ouest coupé en
--   Nord-Ouest / Sud-Ouest. `36018#8940` (Sud-Est) et `2069#8938` (Sud-Ouest)
--   posés du 1973-09-23 au 1992-03-22, avec la circonscription de leur ville
--   (89-03@1958, 89-01@1958) jusqu'au 1986-11-24. L'atome entier `36018`
--   (Sens-Nord et 89-03@1958, 1968-1973) double les fractions : retiré. Noms
--   de 1973 à 1999 (aucune `unit_version` de 1941 à 1999) : Sens-Nord-Est,
--   Sens-Ouest, Sens-Sud-Est, Auxerre-Nord-Ouest, Auxerre-Sud-Ouest ; Arques
--   de 1985 à 1999.
--   Et les anciens noms de 1941 à 1973 (Sens-Nord, Sens-Sud, Auxerre-Ouest) :
--   sans eux, `tableau_villes.py`, qui borne chaque appartenance aux versions
--   de nom de son unité, perdait Sens de 1941 à 1973.
--
-- Réversible : `p167_trace`. Rejouable. Après `166` (Ardennes), avant `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p167_trace (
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
DELETE FROM membership m USING p167_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p167_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p167_trace WHERE quoi = 'ancien';
TRUNCATE p167_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p167_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- 1. retiré : les atomes entiers qui doublent leurs fractions
DROP TABLE IF EXISTS t167_retire;
CREATE TEMP TABLE t167_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  (m.atom_id = '12297' AND m.unit_id IN ('5925', '59-11@1958')
        AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1982-03-14')
   OR  (m.atom_id = '36018' AND m.unit_id IN ('8929', '89-03@1958')
        AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1973-09-23');

-- 2. posé : les fractions manquantes
DROP TABLE IF EXISTS t167_pose;
CREATE TEMP TABLE t167_pose (par int, atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t167_pose VALUES
(268, '33826#6262', '6262',       'canton', '1985-03-10', '1992-03-22', 'Arques, décret 84-1236 art. 5'),
(268, '33826#6262', '62-08@1958', 'circo',  '1985-03-10', '1986-11-24', 'Saint-Omer entière dans la 8e de 58-945'),
(270, '36018#8940', '8940',       'canton', '1973-09-23', '1992-03-22', 'Sens-Sud-Est, décret 73-774'),
(270, '36018#8940', '89-03@1958', 'circo',  '1973-09-23', '1986-11-24', 'Sens dans la 3e de 58-945'),
(270, '2069#8938',  '8938',       'canton', '1973-09-23', '1992-03-22', 'Auxerre-Sud-Ouest, décret 73-774'),
(270, '2069#8938',  '89-01@1958', 'circo',  '1973-09-23', '1986-11-24', 'Auxerre dans la 1re de 58-945');

-- 3. noms
DROP TABLE IF EXISTS t167_nom;
CREATE TEMP TABLE t167_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t167_nom VALUES
(268, '6262', 'Arques',             '1985-03-10', '1999-01-01'),
(270, '8929', 'Sens-Nord',          '1941-01-01', '1973-09-23'),
(270, '8930', 'Sens-Sud',           '1941-01-01', '1973-09-23'),
(270, '8904', 'Auxerre-Ouest',      '1941-01-01', '1973-09-23'),
(270, '8929', 'Sens-Nord-Est',      '1973-09-23', '1999-01-01'),
(270, '8930', 'Sens-Ouest',         '1973-09-23', '1999-01-01'),
(270, '8940', 'Sens-Sud-Est',       '1973-09-23', '1999-01-01'),
(270, '8904', 'Auxerre-Nord-Ouest', '1973-09-23', '1999-01-01'),
(270, '8938', 'Auxerre-Sud-Ouest',  '1973-09-23', '1999-01-01');

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(p.unit_id) INTO n, ex FROM t167_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t167_pose p
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p167_trace) THEN
        IF (SELECT count(*) FROM t167_retire) <> 7 THEN
            RAISE EXCEPTION 'ATTENDU : 7 périodes d''atome entier (4 Dunkerque, 3 Sens), trouvé %',
                (SELECT count(*) FROM t167_retire);
        END IF;
        SELECT count(*), min(p.atom_id) INTO n, ex FROM t167_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées (p. ex. %)', n, ex; END IF;
        SELECT count(*), min(x.unit_id) INTO n, ex FROM t167_nom x JOIN unit_version v
            ON v.unit_id = x.unit_id AND v.periode && daterange(x.du, x.au);
        IF n > 0 THEN RAISE EXCEPTION 'NOM DÉJÀ POSÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au, NULL AS motif FROM t167_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au, motif FROM t167_pose
UNION ALL
SELECT 'nomme', NULL, unit_id, nom, du, au, NULL FROM t167_nom
ORDER BY 1 DESC, 3, 5;

\if :{?appliquer}
INSERT INTO p167_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t167_retire;
DELETE FROM membership m USING t167_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t167_pose
    RETURNING membership_id)
INSERT INTO p167_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t167_nom
    RETURNING unit_version_id)
INSERT INTO p167_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p167_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : cantons des quatre villes aux jalons (attendu : 2, 3, 2+2 fractions ; jamais l''atome entier)'
SELECT d.jour, split_part(m.atom_id, '#', 1) AS atome, string_agg(m.atom_id || '→' || m.unit_id, ', ' ORDER BY m.atom_id) AS cantons
FROM   (VALUES (DATE '1970-01-01'), (DATE '1975-01-01'), (DATE '1988-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
                   AND split_part(m.atom_id, '#', 1) IN ('12297', '33826', '36018', '2069')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : atome entier et fractions en même temps (attendu : aucune ligne)'
SELECT e.atom_id, e.niveau, e.unit_id, e.periode, f.atom_id, f.periode
FROM   membership e
JOIN   membership f ON f.atom_id LIKE e.atom_id || '#%' AND f.niveau = e.niveau AND f.periode && e.periode
WHERE  e.atom_id IN ('12297', '33826', '36018', '2069');

\endif
