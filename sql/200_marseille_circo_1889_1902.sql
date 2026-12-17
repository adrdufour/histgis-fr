-- ============================================================================
-- histgis — 200_marseille_circo_1889_1902.sql : les cinq circonscriptions
--           de Marseille de 1889 à 1902, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/200_marseille_circo_1889_1902.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/200_marseille_circo_1889_1902.sql
--   psql -d histgis -1 -v defaire=1 -f sql/200_marseille_circo_1889_1902.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--
-- LA SOURCE. Gaudillère, pages de Marseille, plan « 1889-1902 » (photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « Le 5ème canton était partagé selon la ligne : rue Bénédit,
-- boulevards C. Flammarion, Cassini, du Jardin Zoologique. La partie située au
-- Nord constituait avec le 4ème canton la 2ème circonscription ; celle située
-- au Sud était réunie avec le 2ème canton dans la 3ème circonscription. Cf. A.
-- Préf. du 2-9-1889 et carte A.D., dossier III M 31. » Les traits épais du plan
-- (cantons de 1886-1901, `21387#1313` à `#1320`) :
--
--   Marseille-1  1er et 3e cantons
--   Marseille-2  4e canton et partie nord du 5e
--   Marseille-3  2e canton et partie sud du 5e
--   Marseille-4  6e et 8e cantons (trait fin entre eux ; Allauch,
--                Plan-de-Cuques et les communes de l'est, déjà en base)
--   Marseille-5  7e canton (Aubagne, La Ciotat, Roquevaire, déjà en base)
--
-- LE MODÈLE : celui de `189` et `199`. Cinq FRACTIONS de la commune
-- (`21387#89-1` à `#89-5`, géométrie partagée copiée de `21387#1313`), un
-- rattachement de niveau `circo` chacune. Lignes de niveau circo dans
-- `cartes/coupes_ville_circo.csv` (`13055-c89-…`) : les dix limites
-- cantonales en vigueur de 1886 à 1901 (même WKT) et la ligne Bénédit /
-- Flammarion / Cassini / Jardin-Zoologique. Une ancre par morceau cantonal.
--
-- La base mettait Marseille entière dans `U1380@1889` « Marseille (1-2-3-4-5) ».
-- Ce rattachement est retiré sur la fenêtre et gardé dans `p200_retire`. Trois
-- unités manquent et sont créées : `U1304@1889` à `U1306@1889`.
-- `U1307@1889` et `U1308@1889` existent.
--
-- UN SEUL PASSAGE, avant `98`. Un rejeu ne retire JAMAIS les fractions
-- (ON DELETE CASCADE des ancres) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p200_trace`, `p200_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1889-01-01'
\set au '1902-01-01'

CREATE TABLE IF NOT EXISTS p200_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p200_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t200_frac;
CREATE TEMP TABLE t200_frac (atom_id text, unit_id text, nom text);
INSERT INTO t200_frac VALUES
  ('21387#89-1', 'U1304@1889', 'Marseille-1'), ('21387#89-2', 'U1305@1889', 'Marseille-2'),
  ('21387#89-3', 'U1306@1889', 'Marseille-3'), ('21387#89-4', 'U1307@1889', 'Marseille-4'),
  ('21387#89-5', 'U1308@1889', 'Marseille-5');

\if :{?defaire}
DELETE FROM membership m USING p200_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p200_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p200_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p200_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p200_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p200_retire;
DELETE FROM p200_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1889 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p200_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p200_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p200_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p200_retire;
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
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1307@1889', 'U1308@1889');
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : U1307@1889 et U1308@1889 (% sur 2)', n; END IF;
    -- Marseille-1 et -3 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1889', 'U1305@1889', 'U1306@1889')
       AND unit_id NOT IN (SELECT cle FROM p200_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304 à U1306@1889 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1889-01-01', '1902-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t200_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1889-1902', n; END IF;
    -- la mère : au plus son rattachement à U1380@1889
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1889-01-01', '1902-01-01')
       AND unit_id <> 'U1380@1889';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1889-1902', n; END IF;
    -- les quatre fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t200_frac)
       AND atom_id NOT IN (SELECT cle FROM p200_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#89-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t200_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p200_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1889,
           f.nom, false
      FROM t200_frac f
     WHERE f.unit_id IN ('U1304@1889', 'U1305@1889', 'U1306@1889')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t200_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t200_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t200_frac
    RETURNING membership_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p200_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p200_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1889 du 13 au 1895-07-01 (attendu : U1304 à U1308 une fraction de Marseille chacune, U1380 vide)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1895-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
