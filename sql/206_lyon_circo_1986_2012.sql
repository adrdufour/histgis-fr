-- ============================================================================
-- histgis — 206_lyon_circo_1986_2012.sql : les quatre circonscriptions de Lyon
--           de 1986 à 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/206_lyon_circo_1986_2012.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/206_lyon_circo_1986_2012.sql
--   psql -d histgis -1 -v defaire=1 -f sql/206_lyon_circo_1986_2012.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995), p. 527
-- (photo `cartes/sorties/decoupes/69123_lyon/gaudillere/photo_8.jpg`), carte
-- « Découpage législatif 1986 » sur les treize cantons de 1964, et sa note :
-- « Quatre cantons sont divisés » — le 1er (de part et d'autre de la voie
-- ferrée), le 5e (rue Marietton, Grande rue de Vaise, rue Saint-Pierre-de-Vaise,
-- boulevard A.-de-Saint-Exupéry, montée de l'Observance), le 12e (rues Feuillat,
-- M.-Bastié, avenue P.-Santy, passage Comtois, avenue Gal-Frère), le 13e
-- (avenue Berthelot, rue P.-Cazeneuve, avenue F.-de-Pressensé). La note dit le
-- 13e « entre 1re et 2e » : la carte le met entre 1re et 3e, comme Wikipédia.
-- Le côté de chaque partie vient de la loi n° 86-1197 du 24 novembre 1986
-- (tableau annexé), connue ici par Wikipédia (pages des circonscriptions du
-- Rhône, numéros de cantons parfois décalés d'un rang : à collationner sur le
-- JO du 25 novembre 1986, Légifrance refusant la lecture automatique) :
--
--   1re  6e canton, 5e sud-ouest, 1er au sud de la voie ferrée, 13e ouest
--   2e   2e, 3e, 4e cantons, 1er au nord de la voie ferrée, 5e nord-est
--   3e   9e, 10e cantons, 12e ouest, 13e est
--   4e   7e, 8e, 11e cantons, 12e est
--
-- LE MODÈLE — celui de Marseille (`190`) : quatre FRACTIONS de la commune
-- (`20464#86-1` à `#86-4`, même `cassini` 20464, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et des
-- lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`, `69123-c86-…`) :
-- les onze lignes cantonales de 1964 et les cinq lignes des quatre partages.
-- Une circonscription de 1986 est définie par les cantons de 1986 : la carte
-- vaut jusqu'en 2012, à travers le redécoupage cantonal de 2000.
--
-- CE QUI EST RETIRÉ. `28` rattachait cinq arrondissements entiers (atomes
-- `A69381`, `A69384` à `A69387`) à leurs circonscriptions de 1986, et laissait
-- sans circonscription les quatre arrondissements divisés (2e, 3e, 8e, 9e).
-- Ces cinq rattachements sont retirés sur la période 1986-11-24 – 2012-06-10,
-- et gardés dans `p206_retire` pour `defaire`. Les atomes `A6938…` gardent
-- leurs cantons (1999-2013) et leurs circonscriptions de 2012.
--
-- APRÈS `205` (les fractions cantonales jusqu'en 1999), AVANT `98`. Un rejeu ne
-- retire JAMAIS les fractions (leurs ancres partiraient avec) : seulement
-- leurs rattachements.
--
-- Réversible, rejouable : `p206_trace`, `p206_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1986-11-24'
\set au '2012-06-10'

CREATE TABLE IF NOT EXISTS p206_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p206_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t206_frac;
CREATE TEMP TABLE t206_frac (atom_id text, unit_id text);
INSERT INTO t206_frac VALUES
  ('20464#86-1', '69-01@1986'), ('20464#86-2', '69-02@1986'),
  ('20464#86-3', '69-03@1986'), ('20464#86-4', '69-04@1986');

\if :{?defaire}
DELETE FROM membership m USING p206_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p206_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p206_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p206_retire;
DELETE FROM p206_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p206_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p206_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p206_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p206_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '20464#6911' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 20464#6911 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t206_frac);
    IF n <> 4 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 69-0k@1986 sur 4 (28 joué ?)', n; END IF;
    -- aucune autre fraction de Lyon n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.niveau = 'circo'
       AND m.periode && daterange('1986-11-24', '2012-06-10')
       AND m.atom_id NOT IN (SELECT atom_id FROM t206_frac);
    IF n > 0 THEN RAISE EXCEPTION 'LYON A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1986-2012', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t206_frac)
       AND atom_id NOT IN (SELECT cle FROM p206_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 20464#86-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les cinq entiers de `28`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A6938%' AND niveau = 'circo' AND periode && daterange('1986-11-24', '2012-06-10');
    IF n > 5 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement sur 1986-2012 (5 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 5 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A6938%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A6938%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p206_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '20464', true, '69123' FROM t206_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p206_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t206_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '20464#6911'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t206_frac
    RETURNING membership_id)
INSERT INTO p206_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p206_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p206_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1986 de Lyon au 2000-01-01 (attendu : une fraction 20464#86-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '20464%' OR m.atom_id LIKE 'A6938%') lyon
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t206_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2000-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
