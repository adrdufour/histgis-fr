-- ============================================================================
-- histgis — 199_marseille_circo_1876_1885.sql : les quatre circonscriptions
--           de Marseille de 1876 à 1885, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/199_marseille_circo_1876_1885.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/199_marseille_circo_1876_1885.sql
--   psql -d histgis -1 -v defaire=1 -f sql/199_marseille_circo_1876_1885.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, pages de Marseille, plan « 1876-1885 » (photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « La loi de découpage plaçait la "partie rurale" du 5ème canton
-- dans la 4ème circonscription, et la "partie urbaine" dans la 3ème
-- circonscription, en précisant qu'il s'agissait des bureaux de vote du
-- boulevard Chave et de la rue d'Oran (J.O. 19/12/1875, p. 10.535). »
-- L'arrêté préfectoral du 12 février 1876 n'a pas été retrouvé ; Gaudillère
-- établit « approximativement la ligne de division du canton : boulevard
-- Sakakini, rues Saint-Pierre, A. Blanqui ». Les traits épais du plan :
--
--   Marseille-1  1er et 3e cantons
--   Marseille-2  4e et 6e cantons (et Allauch, Plan-de-Cuques, déjà en base)
--   Marseille-3  2e canton et partie urbaine du 5e
--   Marseille-4  partie rurale du 5e (et les cantons d'Aubagne, La Ciotat,
--                Roquevaire, déjà en base)
--
-- Les cantons sont ceux de 1801-1886 (`21387#1313` à `#1318`).
--
-- LE MODÈLE : celui de `189` (« découpe à deux niveaux », décision d'Adrien du
-- 12 décembre 2026). Quatre FRACTIONS de la commune (`21387#76-1` à `#76-4`,
-- même `cassini`, géométrie partagée copiée de `21387#1313`), un rattachement
-- de niveau `circo` chacune. Les lignes de niveau circo sont dans
-- `cartes/coupes_ville_circo.csv` (`13055-c76-…`) : les huit limites de
-- cantons de 1801-1886 reprises sous un identifiant du régime, plus la ligne
-- Sakakini / Saint-Pierre / Blanqui. Deux limites séparent deux morceaux
-- d'une même circonscription (1er / 3e, 4e / 6e) : une ancre par morceau.
--
-- La base mettait Marseille entière dans `U1380@1876` « Marseille (1-2-3-4) »
-- (rattachement de l'atome-mère, comme les villes partagées avant `123`). Ce
-- rattachement est retiré sur la fenêtre et gardé dans `p199_retire` pour
-- `defaire`. Deux unités manquent et sont créées : `U1304@1876` Marseille-1
-- et `U1306@1876` Marseille-3. `U1305@1876` et `U1307@1876` existent.
--
-- UN SEUL PASSAGE, avant `98` : les unités de 1876 et le rattachement de la
-- mère viennent de la construction de base. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec, ON DELETE CASCADE) : seulement
-- leurs rattachements. `-v defaire=1` retire tout, et demande de rejouer `98`.
--
-- Réversible, rejouable : `p199_trace`, `p199_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1876-01-01'
\set au '1885-01-01'

CREATE TABLE IF NOT EXISTS p199_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p199_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t199_frac;
CREATE TEMP TABLE t199_frac (atom_id text, unit_id text, nom text);
INSERT INTO t199_frac VALUES
  ('21387#76-1', 'U1304@1876', 'Marseille-1'), ('21387#76-2', 'U1305@1876', 'Marseille-2'),
  ('21387#76-3', 'U1306@1876', 'Marseille-3'), ('21387#76-4', 'U1307@1876', 'Marseille-4');

\if :{?defaire}
DELETE FROM membership m USING p199_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p199_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p199_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p199_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p199_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p199_retire;
DELETE FROM p199_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1876 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p199_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p199_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p199_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p199_retire;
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
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1305@1876', 'U1307@1876');
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : U1305@1876 et U1307@1876 (% sur 2)', n; END IF;
    -- Marseille-1 et -3 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1876', 'U1306@1876')
       AND unit_id NOT IN (SELECT cle FROM p199_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304/U1306@1876 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1876-01-01', '1885-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t199_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1876-1885', n; END IF;
    -- la mère : au plus son rattachement à U1380@1876
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1876-01-01', '1885-01-01')
       AND unit_id <> 'U1380@1876';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1876-1885', n; END IF;
    -- les quatre fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t199_frac)
       AND atom_id NOT IN (SELECT cle FROM p199_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#76-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t199_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p199_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1876,
           f.nom, false
      FROM t199_frac f
     WHERE f.unit_id IN ('U1304@1876', 'U1306@1876')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t199_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t199_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t199_frac
    RETURNING membership_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p199_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p199_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1876 du 13 au 1880-07-01 (attendu : U1304 à U1307 une fraction de Marseille chacune, U1380 vide)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1880-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
