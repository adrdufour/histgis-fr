-- ============================================================================
-- histgis — 191_marseille_circo_2012.sql : les sept circonscriptions de
--           Marseille de 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/191_marseille_circo_2012.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/191_marseille_circo_2012.sql
--   psql -d histgis -1 -v defaire=1 -f sql/191_marseille_circo_2012.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Ordonnance n° 2009-935 du 29 juillet 2009 portant répartition
-- des sièges et délimitation des circonscriptions pour l'élection des
-- députés, tableau n° 1, Bouches-du-Rhône (ratifiée par la loi n° 2010-165
-- du 23 février 2010). Lue dans le texte que publie la Banque des Territoires
-- (PDF, p. 15-16), à collationner sur le JO du 30 juillet 2009 : Légifrance
-- oppose une vérification anti-robot. Cinq arrondissements sont divisés :
--
--   1re  XIe, Xe nord, XIIe sud
--   2e   VIIe, VIIIe
--   3e   XIIIe, XIIe nord, XIVe est (« Les Églantines » et « Les Rosiers » inclus)
--   4e   Ier, IIe, IIIe, Ve ouest, VIe est
--   5e   IVe, Ve est, VIe ouest et sud
--   6e   IXe, Xe sud
--   7e   XVe, XVIe, XIVe ouest
--   (8e : hors de Marseille)
--
-- LE MODÈLE — celui de `189` et `190` : sept FRACTIONS de la commune
-- (`21387#12-1` à `#12-7`, même `cassini` 21387, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et
-- des lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`,
-- `13055-c12-…`) : les 33 limites d'arrondissement (IRIS) et les cinq lignes
-- des partages, tracées dans la BD TOPO.
--
-- CE QUI EST RETIRÉ. `27` rattachait les onze arrondissements entiers (atomes
-- `A132…`, contour grossier) à leurs circonscriptions de 2012, et laissait
-- sans circonscription les cinq arrondissements divisés (Ve, VIe, Xe, XIIe,
-- XIVe). Ces onze rattachements sont retirés sur la période 2012-06-10 –
-- 2013-01-01, et gardés dans `p191_retire` pour `defaire`. Les atomes `A132…`
-- gardent leurs cantons (1999-2013).
--
-- UN SEUL PASSAGE, AVANT `98` : les unités `13-01@2009` à `13-07@2009`
-- naissent avec `27`, au début de la chaîne. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p191_trace`, `p191_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2012-06-10'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p191_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p191_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t191_frac;
CREATE TEMP TABLE t191_frac (atom_id text, unit_id text);
INSERT INTO t191_frac VALUES
  ('21387#12-1', '13-01@2009'), ('21387#12-2', '13-02@2009'),
  ('21387#12-3', '13-03@2009'), ('21387#12-4', '13-04@2009'),
  ('21387#12-5', '13-05@2009'), ('21387#12-6', '13-06@2009'),
  ('21387#12-7', '13-07@2009');

\if :{?defaire}
DELETE FROM membership m USING p191_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p191_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p191_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p191_retire;
DELETE FROM p191_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p191_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p191_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p191_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p191_retire;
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
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t191_frac);
    IF n <> 7 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-0k@2009 sur 7 (27 joué ?)', n; END IF;
    -- aucune autre fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('2012-06-10', '2013-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t191_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 2012', n; END IF;
    -- les sept fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t191_frac)
       AND atom_id NOT IN (SELECT cle FROM p191_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#12-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les onze entiers de `27`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A132%' AND niveau = 'circo' AND periode && daterange('2012-06-10', '2013-01-01');
    IF n > 11 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement en 2012 (11 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 11 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p191_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t191_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p191_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t191_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t191_frac
    RETURNING membership_id)
INSERT INTO p191_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p191_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p191_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 2012 de Marseille au 2012-07-01 (attendu : une fraction 21387#12-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%' OR m.atom_id LIKE 'A132%') marseille
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t191_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2012-07-01'
 GROUP BY 1 ORDER BY 1;

\endif
