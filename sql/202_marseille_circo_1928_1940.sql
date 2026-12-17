-- ============================================================================
-- histgis — 202_marseille_circo_1928_1940.sql : les huit circonscriptions
--           de Marseille de 1928 à 1940, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/202_marseille_circo_1928_1940.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/202_marseille_circo_1928_1940.sql
--   psql -d histgis -1 -v defaire=1 -f sql/202_marseille_circo_1928_1940.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--
-- LA SOURCE. Gaudillère, Marseille, plan « 1928-1940 » (p. 162 ; photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « Onze cantons sont divisés », chaque ligne avec les deux
-- circonscriptions qu'elle sépare. Cantons de 1901-1941 (`21387#1313` à
-- `#1324`). De 1919 à 1927, scrutin de liste départemental : rien à couper.
-- Lecture du texte et du plan :
--
--   Marseille-1  3e ; 1er à l'ouest du cours Belsunce ; 2e au nord-ouest
--                (ouest de la rue Fort-Notre-Dame) ; 11e au nord (Pharo,
--                Catalans, au nord de la ligne Corse … Vallon-des-Auffes)
--   Marseille-2  5e au nord-est (bd National … ruisseau des Aygalades) ;
--                7e à l'ouest (chemin de fer, Commanderie, vallon des Peyrards)
--   Marseille-3  4e à l'ouest de la rue d'Aix ; 5e au sud-ouest
--   Marseille-4  1er et 4e à l'est ; 2e au nord-est (Aubagne, Estelle,
--                Grignan, Paradis, Dragon, Berlioz) ; 6e et 8e à l'ouest
--   Marseille-5  7e à l'est ; 12e au nord (communes du nord-est en base)
--   Marseille-6  6e et 8e à l'est ; 9e au nord (Sète, Lauze, Capelette,
--                Jean-Moulin) ; 12e au sud (communes de l'est en base)
--   Marseille-7  2e au centre ; 10e à l'ouest (Prado … Parangon) ; 11e au sud
--   Marseille-8  9e au sud ; 10e à l'est (communes de l'est en base)
--
-- LE MODÈLE : celui de `199` à `201`. Huit FRACTIONS de la commune
-- (`21387#28-1` à `#28-8`, géométrie partagée copiée de `21387#1313`), un
-- rattachement de niveau `circo` chacune. Lignes de niveau circo dans
-- `cartes/coupes_ville_circo.csv` (`13055-c28-…`) : les quatorze limites
-- cantonales de 1901-1941 (bouts des partages insérés comme sommets) et dix
-- lignes de partage (`13055-c28-p…`). Une ancre par morceau (24 ancres).
--
-- La base mettait Marseille entière dans `U1380@1928` « Marseille
-- (1-2-3-4-5-6-7-8) ». Ce rattachement est retiré sur la fenêtre et gardé dans
-- `p202_retire`. Cinq unités manquent et sont créées : `U1304@1928` à
-- `U1307@1928` et `U1310@1928`. `U1308`, `U1309` et `U1311@1928` existent.
--
-- UN SEUL PASSAGE, avant `98`. Un rejeu ne retire JAMAIS les fractions
-- (ON DELETE CASCADE des ancres) : seulement leurs rattachements.
--
-- Allauch et Plan-de-Cuques, que la base mettait dans `U1381@1928` (unité
-- sans nom), passent dans Marseille-5 `U1308@1928` (16 décembre 2026).
--
-- Réversible, rejouable : `p202_trace`, `p202_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1928-01-01'
\set au '1941-01-01'

CREATE TABLE IF NOT EXISTS p202_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p202_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t202_frac;
CREATE TEMP TABLE t202_frac (atom_id text, unit_id text, nom text);
INSERT INTO t202_frac VALUES
  ('21387#28-1', 'U1304@1928', 'Marseille-1'), ('21387#28-2', 'U1305@1928', 'Marseille-2'),
  ('21387#28-3', 'U1306@1928', 'Marseille-3'), ('21387#28-4', 'U1307@1928', 'Marseille-4'),
  ('21387#28-5', 'U1308@1928', 'Marseille-5'), ('21387#28-6', 'U1309@1928', 'Marseille-6'),
  ('21387#28-7', 'U1310@1928', 'Marseille-7'), ('21387#28-8', 'U1311@1928', 'Marseille-8');

\if :{?defaire}
DELETE FROM membership m USING p202_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p202_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p202_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p202_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p202_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p202_retire;
DELETE FROM p202_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1928 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p202_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p202_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p202_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p202_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1308@1928', 'U1309@1928', 'U1311@1928');
    IF n <> 3 THEN RAISE EXCEPTION 'PRÉREQUIS : U1308, U1309 et U1311@1928 (% sur 3)', n; END IF;
    -- Marseille-1 à -4 et -7 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1928', 'U1305@1928', 'U1306@1928', 'U1307@1928', 'U1310@1928')
       AND unit_id NOT IN (SELECT cle FROM p202_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304 à U1307, U1310@1928 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t202_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1928-1940', n; END IF;
    -- la mère : au plus son rattachement à U1380@1928
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1928-01-01', '1941-01-01')
       AND unit_id <> 'U1380@1928';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1928-1940', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t202_frac)
       AND atom_id NOT IN (SELECT cle FROM p202_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#28-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t202_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p202_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1928,
           f.nom, false
      FROM t202_frac f
     WHERE f.unit_id IN ('U1304@1928', 'U1305@1928', 'U1306@1928', 'U1307@1928', 'U1310@1928')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t202_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t202_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t202_frac
    RETURNING membership_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- Allauch (447) et Plan-de-Cuques (27027) : la base les mettait dans
-- `U1381@1928`, unité sans nom ; elles touchent le 12e nord et le 7e est, qui
-- sont à Marseille-5, et passent à `U1308@1928` (décision d'Adrien, 16 décembre
-- 2026). Les périodes de la base sont gardées telles quelles (Plan-de-Cuques :
-- 1928-1937, puis 1937-1941).
WITH del AS (
    DELETE FROM membership m
     WHERE m.unit_id = 'U1381@1928' AND m.niveau = 'circo' AND m.atom_id IN ('447', '27027')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p202_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT r.atom_id, 'U1308@1928', 'circo', r.valid_from, r.valid_to
      FROM p202_retire r
     WHERE r.unit_id = 'U1381@1928' AND r.atom_id IN ('447', '27027')
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id
                       AND m.unit_id = 'U1308@1928' AND m.niveau = 'circo' AND m.valid_from = r.valid_from)
    RETURNING membership_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p202_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p202_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1928 du 13 au 1932-07-01 (attendu : U1304 à U1311 une fraction de Marseille chacune, U1308 avec Allauch et Plan-de-Cuques, U1380 et U1381 vides)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1932-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
