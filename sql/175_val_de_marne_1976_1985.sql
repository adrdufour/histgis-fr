-- ============================================================================
-- histgis — 175_val_de_marne_1976_1985.sql : Villejuif, Fontenay-sous-Bois et
--           Vincennes sous le décret 76-77 (1976-1985)
--
--   psql -d histgis -f sql/175_val_de_marne_1976_1985.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/175_val_de_marne_1976_1985.sql
--
-- ACCORD D'ADRIEN, 8 décembre 2026 : « Oui, 9430 pour Nord », puis « Oui,
-- écris 175 ». Entrées 248, 251 et 253 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCE : décret 76-77 du 28 janvier 1976 (JO du 29 janvier 1976,
-- `jorf_txt/JORF_19760129_24_col.txt` l. 441-531), en vigueur au renouvellement
-- de mars 1976 (1976-03-07, date où la base fait déjà commencer 9416 et 9431).
--   Art. 2 — Villejuif en quatre parts : cantons de Villejuif (9427), du
--     Kremlin-Bicêtre (9416), de L'Haÿ-les-Roses (9412), d'Ivry-sur-Seine-
--     Ouest (9414).
--   Art. 5 — Vincennes-Est prend le nom de Vincennes-Fontenay-Nord : partie
--     est de Vincennes et partie de Fontenay ; Fontenay-sous-Bois prend le nom
--     de Fontenay-sous-Bois-Est (9411).
--   Art. 6 — nouveau canton de Vincennes-Fontenay-Sud : parties de Vincennes
--     et de Fontenay. Chef-lieu Vincennes.
--
-- LES UNITÉS. Vincennes-Fontenay-Nord = `9430` (décision d'Adrien) : c'est
-- l'unité que la base donne à Vincennes-Est de 1968 à 1976, et à Fontenay-
-- sous-Bois-Ouest à partir de 1985 ; nommée ici pour 1968-1976 et 1976-1985
-- (`unit.nom` garde « Fontenay-sous-Bois-Ouest », juste après 1985).
-- Vincennes-Fontenay-Sud : unité `C94-Vincennes-Fontenay-Sud` CRÉÉE
-- (provisoire, comme celles de `117`).
--
-- LES GESTES, tous du 1976-03-07 au 1985-03-10, où les trois communes n'ont
-- aujourd'hui AUCUNE appartenance de canton :
--   * cinq fractions CRÉÉES (même forme et même source que leur sœur) :
--     `40231#9412`, `40231#9414`, `40231#9416`, `14286#C94-…`, `40749#C94-…` ;
--   * neuf appartenances posées : Villejuif ×4, Fontenay ×3, Vincennes ×2
--     (Vincennes-Ouest, `40749#9431`, est déjà en base de 1976 à 1994) ;
--   * deux noms de `9430`.
-- Les communes entières (Le Kremlin-Bicêtre, L'Haÿ, Ivry) sont déjà dans
-- leur canton : rien à faire.
--
-- CE QUE CE FICHIER NE FAIT PAS : les circonscriptions (les communes entières
-- y sont déjà), les ancres (`cartes/coupes_ville_ancres.csv`, posées par `98` ;
-- celles des fractions créées ne peuvent y entrer qu'après ce fichier, la clé
-- étrangère de `coupe_ville_ancre` vers `atom` l'interdit avant).
--
-- Dans `rejouer_apres_rebuild.sh`, AVANT `98` (comme `117`) : il crée des
-- atomes que les ancres référencent. Il ne dépend ni de `144` (1985-1994) ni
-- de `173`-`174`. RÉVERSIBLE ET REJOUABLE : `p175_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p175_trace (
    quoi  text NOT NULL,   -- unit | atom | membership_pose | unit_version_pose
    cle   text NOT NULL,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
DELETE FROM unit_version v USING p175_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p175_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p175_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;   -- atom_geom suit (cascade)
DELETE FROM unit u USING p175_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p175_trace;
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p175_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t175_unit, t175_atom, t175_pose, t175_nom;

CREATE TEMP TABLE t175_unit (unit_id text, dep text, nom text);
INSERT INTO t175_unit VALUES ('C94-Vincennes-Fontenay-Sud', '94', 'Vincennes-Fontenay-Sud');

CREATE TEMP TABLE t175_atom (atom_id text, soeur text);
INSERT INTO t175_atom VALUES
  ('40231#9412', '40231#9427'),                       -- Villejuif, part de L'Haÿ-les-Roses
  ('40231#9414', '40231#9427'),                       -- Villejuif, part d'Ivry-sur-Seine-Ouest
  ('40231#9416', '40231#9427'),                       -- Villejuif, part du Kremlin-Bicêtre
  ('14286#C94-Vincennes-Fontenay-Sud', '14286#9411'), -- Fontenay, part de Vincennes-Fontenay-Sud
  ('40749#C94-Vincennes-Fontenay-Sud', '40749#9431'); -- Vincennes, part de Vincennes-Fontenay-Sud

CREATE TEMP TABLE t175_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t175_pose VALUES
  -- Villejuif (art. 2) ; lignes 94076-1976-nord, -kb-ivry, -hay
  (251, '40231#9427', '9427', '1976-03-07', '1985-03-10'),   -- Villejuif, 354,9 ha
  (251, '40231#9412', '9412', '1976-03-07', '1985-03-10'),   -- L'Haÿ-les-Roses, 71,6 ha
  (251, '40231#9416', '9416', '1976-03-07', '1985-03-10'),   -- Le Kremlin-Bicêtre, 59,3 ha
  (251, '40231#9414', '9414', '1976-03-07', '1985-03-10'),   -- Ivry-sur-Seine-Ouest, 42,4 ha
  -- Fontenay-sous-Bois (art. 5-6) ; lignes 94033-1976-est, -vf
  (248, '14286#9411', '9411', '1976-03-07', '1985-03-10'),   -- Fontenay-sous-Bois-Est, 310,1 ha
  (248, '14286#9430', '9430', '1976-03-07', '1985-03-10'),   -- Vincennes-Fontenay-Nord, 117,9 ha
  (248, '14286#C94-Vincennes-Fontenay-Sud', 'C94-Vincennes-Fontenay-Sud', '1976-03-07', '1985-03-10'),   -- 128,4 ha
  -- Vincennes (art. 5-6) ; lignes 94080-1976-est-ouest, -vf ; Ouest (9431) déjà en base
  (253, '40749#9430', '9430', '1976-03-07', '1985-03-10'),   -- Vincennes-Fontenay-Nord, 43,0 ha
  (253, '40749#C94-Vincennes-Fontenay-Sud', 'C94-Vincennes-Fontenay-Sud', '1976-03-07', '1985-03-10');  -- 56,2 ha

CREATE TEMP TABLE t175_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t175_nom VALUES
  (253, '9430', 'Vincennes-Est',           '1968-01-01', '1976-03-07'),   -- décret 67-592
  (253, '9430', 'Vincennes-Fontenay-Nord', '1976-03-07', '1985-03-10');  -- décret 76-77 art. 5

\echo '=== 1. Ce qui sera fait ==='
SELECT 'unités créées' quoi, count(*) FROM t175_unit
UNION ALL SELECT 'fractions créées', count(*) FROM t175_atom
UNION ALL SELECT 'appartenances posées', count(*) FROM t175_pose
UNION ALL SELECT 'noms', count(*) FROM t175_nom;

DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p175_trace) THEN
        RAISE NOTICE 'Trace non vide : garde-fous sautés.'; RETURN;
    END IF;
    SELECT count(*) INTO n FROM t175_unit t JOIN unit u USING (unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t175_atom t JOIN atom a USING (atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t175_atom t WHERE NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = t.soeur);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % sœur(s) sans géométrie.', n; END IF;
    -- Les unités existantes, au niveau canton, dans le Val-de-Marne.
    SELECT count(*) INTO n FROM (SELECT DISTINCT unit_id FROM t175_pose) p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton' AND u.dep = '94')
       AND NOT EXISTS (SELECT 1 FROM t175_unit c WHERE c.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ : % unité(s) absente(s) ou hors du 94.', n; END IF;
    -- Les trois communes n'ont rien en 1976-1985, ni entières ni en fraction.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) IN ('14286', '40231', '40749')
       AND m.atom_id <> '40749#9431'
       AND m.periode && daterange('1976-03-07', '1985-03-10', '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % appartenance(s) déjà en 1976-1985 (hors Vincennes-Ouest).', n; END IF;
    -- Vincennes-Ouest couvre bien 1976-1985.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND m.atom_id = '40749#9431' AND m.unit_id = '9431'
       AND m.periode @> daterange('1976-03-07', '1985-03-10', '[)');
    IF n <> 1 THEN RAISE EXCEPTION 'VINCENNES-OUEST : 40749#9431 ne couvre pas 1976-1985.'; END IF;
    SELECT count(*) INTO n FROM t175_pose p
     WHERE split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) hors de leur canton.', n; END IF;
    -- 9430 sans nom sur les périodes nommées ici.
    SELECT count(*) INTO n FROM t175_nom t JOIN unit_version v
        ON v.unit_id = t.unit_id AND v.periode && daterange(t.du, t.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOM : % période(s) déjà nommée(s).', n; END IF;
END $$;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'canton', dep, unit_id, NULL, NULL, nom, true FROM t175_unit;
INSERT INTO p175_trace (quoi, cle) SELECT 'unit', unit_id FROM t175_unit;

INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT t.atom_id, s.cassini, true, s.insee_geofla FROM t175_atom t JOIN atom s ON s.atom_id = t.soeur;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true FROM t175_atom t JOIN atom_geom g ON g.atom_id = t.soeur;
INSERT INTO p175_trace (quoi, cle) SELECT 'atom', atom_id FROM t175_atom;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t175_pose RETURNING membership_id)
INSERT INTO p175_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t175_nom RETURNING unit_version_id)
INSERT INTO p175_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
ANALYZE membership;
\echo '=== 2. Écrit ==='
SELECT quoi, count(*) FROM p175_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== 3. Recette : les trois communes au 1980-01-01 (attendu : 4 + 3 + 3 lignes) ==='
SELECT split_part(m.atom_id, '#', 1) AS commune, m.atom_id, m.unit_id,
       coalesce(v.nom, u.nom) AS nom, m.valid_from, m.valid_to
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
LEFT   JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> DATE '1980-01-01'
WHERE  m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) IN ('14286', '40231', '40749')
  AND  m.periode @> DATE '1980-01-01'
ORDER  BY 1, 2;

\echo '=== 4. Atome entier et fractions en même temps (attendu : aucune ligne) ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = f.niveau AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN ('14286', '40231', '40749');

\if :{?appliquer}
\echo 'Ensuite : ancres des fractions créées dans cartes/coupes_ville_ancres.csv, puis'
\echo '          psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql'
\else
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
