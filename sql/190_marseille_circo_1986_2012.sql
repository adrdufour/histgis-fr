-- ============================================================================
-- histgis — 190_marseille_circo_1986_2012.sql : les huit circonscriptions de
--           Marseille de 1986 à 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/190_marseille_circo_1986_2012.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/190_marseille_circo_1986_2012.sql
--   psql -d histgis -1 -v defaire=1 -f sql/190_marseille_circo_1986_2012.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, pages de Marseille (`docs/gaudillere/marseille_complet.md`,
-- § 1986) : « Sept arrondissements sont divisés » — Ier, VIe, Xe, XIe, XIIe,
-- XIIIe, XVe —, avec la suite de rues de chaque partage. La loi n° 86-1197 du
-- 24 novembre 1986 (tableau annexé) dit de quel côté va chaque partie ; elle
-- est connue ici par la transcription de Wikipédia, à collationner sur le JO
-- du 25 novembre 1986 :
--
--   1re  IVe, Ier est, XIIe ouest
--   2e   VIIIe, VIe sud
--   3e   IIe, VIIe, Ier ouest
--   4e   IIIe, XVIe, XVe ouest
--   5e   Ve, VIe nord, Xe ouest
--   6e   IXe, Xe est, XIe ouest (deux morceaux)
--   7e   XIVe, XIIIe ouest, XVe est
--   8e   XIe est, XIIe est, XIIIe est
--
-- LE MODÈLE — celui de `189` (1958-1986), décidé par Adrien le 12 décembre
-- 2026 : huit FRACTIONS de la commune (`21387#86-1` à `#86-8`, même `cassini`
-- 21387, même géométrie partagée que les fractions cantonales), un
-- rattachement de niveau `circo` chacune, et des lignes de niveau `circo`
-- (`cartes/coupes_ville_circo.csv`, `13055-c86-…`) : les 33 limites
-- d'arrondissement (IRIS) et les huit lignes des sept partages.
--
-- CE QUI EST RETIRÉ. `28` rattachait les neuf arrondissements entiers
-- (atomes `A13202`… : contour à 6-32 sommets, jusqu'à 450 m des IRIS) à leurs
-- circonscriptions de 1986, et laissait sans circonscription les sept
-- arrondissements divisés. Garder les deux ferait recouvrir les fractions et
-- les arrondissements. Ces neuf rattachements sont retirés sur la période
-- 1986-11-24 – 2012-06-10, et gardés dans `p190_retire` pour `defaire`. Les
-- atomes `A132…` gardent leurs cantons (1999-2013) et leurs circonscriptions
-- de 2012.
--
-- UN SEUL PASSAGE, AVANT `98` : les unités `13-01@1986` à `13-08@1986`
-- naissent avec `28`, au début de la chaîne. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p190_trace`, `p190_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1986-11-24'
\set au '2012-06-10'

CREATE TABLE IF NOT EXISTS p190_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p190_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t190_frac;
CREATE TEMP TABLE t190_frac (atom_id text, unit_id text);
INSERT INTO t190_frac VALUES
  ('21387#86-1', '13-01@1986'), ('21387#86-2', '13-02@1986'),
  ('21387#86-3', '13-03@1986'), ('21387#86-4', '13-04@1986'),
  ('21387#86-5', '13-05@1986'), ('21387#86-6', '13-06@1986'),
  ('21387#86-7', '13-07@1986'), ('21387#86-8', '13-08@1986');

\if :{?defaire}
DELETE FROM membership m USING p190_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p190_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p190_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p190_retire;
DELETE FROM p190_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p190_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p190_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p190_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p190_retire;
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
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t190_frac);
    IF n <> 8 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-0k@1986 sur 8 (28 joué ?)', n; END IF;
    -- aucune autre fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1986-11-24', '2012-06-10')
       AND m.atom_id NOT IN (SELECT atom_id FROM t190_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1986-2012', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t190_frac)
       AND atom_id NOT IN (SELECT cle FROM p190_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#86-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les neuf entiers de `28`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A132%' AND niveau = 'circo' AND periode && daterange('1986-11-24', '2012-06-10');
    IF n > 9 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement sur 1986-2012 (9 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 9 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p190_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t190_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p190_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t190_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t190_frac
    RETURNING membership_id)
INSERT INTO p190_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p190_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p190_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1986 de Marseille au 2000-01-01 (attendu : une fraction 21387#86-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%' OR m.atom_id LIKE 'A132%') marseille
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t190_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2000-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
