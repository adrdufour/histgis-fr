-- ============================================================================
-- histgis — 189_marseille_circo_1958_1986.sql : les huit circonscriptions de
--           Marseille de 1958 à 1986, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/189_marseille_circo_1958_1986.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/189_marseille_circo_1958_1986.sql
--   psql -d histgis -1 -v defaire=1 -f sql/189_marseille_circo_1958_1986.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Ordonnance n° 58-945 du 13 octobre 1958 (JO du 14,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 822-860) et Gaudillère, pages de
-- Marseille (`docs/gaudillere/marseille_complet.md`, § 1958-1986) :
--
--   1re  1er arrondissement, partie nord du VIe
--   2e   8e, 9e, partie sud du VIe
--   3e   2e, 7e
--   4e   14e, 15e, 16e
--   5e   5e, 10e
--   6e   11e (et Aubagne, La Ciotat, Allauch, déjà en base)
--   7e   3e, partie nord du IVe
--   8e   12e, 13e, partie sud du IVe (et Roquevaire, Plan-de-Cuques, en base)
--
-- Le 2e arrondissement avec le 7e : l'ordonnance, pas le plan (tranché le
-- 12 décembre 2026). Le partage du IVe (« avenue de Saint-Barnabé, boulevards
-- de la Blancarde, de la Libération ») et du VIe (« rues Fontange, de Lodi, …
-- rue Montée-Notre-Dame ») est celui de Gaudillère ; l'ordonnance le donne par
-- bureaux de vote. Quelle part va à quelle circonscription : le plan (la part
-- sud du IVe touche le XIIe par un trait fin) et la contiguïté (la part nord
-- du VIe touche le 1er).
--
-- LE MODÈLE — décision d'Adrien du 12 décembre 2026 : « découpe à deux
-- niveaux ». De 1958 à 1973, Marseille est déjà coupée en six CANTONS
-- (`21387#1313` à `#1318`, lignes `13055-…` de `98`). Ses circonscriptions
-- suivent d'autres limites. Ce fichier pose donc huit FRACTIONS de la commune
-- (`21387#58-1` à `#58-8`, même `cassini` 21387, même géométrie partagée que
-- les fractions cantonales), avec un rattachement de niveau `circo` chacune.
-- Les lignes qui les séparent sont de niveau `circo` (`cartes/coupes_ville_circo.csv`,
-- `13055-c58-…`) : les limites des arrondissements (IRIS) et les deux partages
-- du texte. `98` et `99` découpent chaque niveau avec ses propres lignes.
--
-- Il crée six unités : `13-01@1958` à `13-05@1958` et `13-07@1958`, toutes
-- marseillaises, absentes de la base. `13-06@1958` et `13-08@1958` existent
-- (communes rurales) : les fractions s'y ajoutent.
--
-- DEUX PASSAGES DANS LA CHAÎNE. Les ancres de `98` référencent les fractions
-- (clé étrangère vers `atom`) : elles doivent exister AVANT `98`. Mais
-- `13-06@1958` et `13-08@1958` ne naissent qu'avec `113`, qui passe après. Le
-- fichier est donc joué deux fois dans `rejouer_apres_rebuild.sh` :
--   * avant `98` : il crée les six unités marseillaises et les huit fractions,
--     et remet les rattachements à plus tard (les deux unités rurales manquent) ;
--   * en fin de chaîne : il pose les huit rattachements.
-- Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient avec,
-- ON DELETE CASCADE) : seulement leurs rattachements. `-v defaire=1` retire
-- tout, et demande de rejouer `98`.
--
-- Réversible, rejouable : `p189_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1958-01-01'
\set au '1986-11-24'

CREATE TABLE IF NOT EXISTS p189_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t189_frac;
CREATE TEMP TABLE t189_frac (atom_id text, unit_id text, rang text);
INSERT INTO t189_frac VALUES
  ('21387#58-1', '13-01@1958', '1re'), ('21387#58-2', '13-02@1958', '2e'),
  ('21387#58-3', '13-03@1958', '3e'),  ('21387#58-4', '13-04@1958', '4e'),
  ('21387#58-5', '13-05@1958', '5e'),  ('21387#58-6', '13-06@1958', '6e'),
  ('21387#58-7', '13-07@1958', '7e'),  ('21387#58-8', '13-08@1958', '8e');

\if :{?defaire}
DELETE FROM membership m USING p189_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p189_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p189_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p189_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p189_trace;
\echo '=== Trace rembobinée.'
\elif :{?appliquer}
DELETE FROM membership m USING p189_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p189_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p189_trace GROUP BY 1;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    -- la mère et sa géométrie partagée
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1958-01-01', '1986-11-24')
       AND m.atom_id NOT IN (SELECT atom_id FROM t189_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1958-1986', n; END IF;
    -- les six unités marseillaises : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('13-01@1958', '13-02@1958', '13-03@1958',
                                                       '13-04@1958', '13-05@1958', '13-07@1958')
       AND unit_id NOT IN (SELECT cle FROM p189_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) marseillaise(s) de 1958 existent hors trace', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t189_frac)
       AND atom_id NOT IN (SELECT cle FROM p189_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#58-… existent hors trace', n; END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, u.unit_id IS NOT NULL AS unite_existe
  FROM t189_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', split_part(f.unit_id, '@', 1), 'uninominal', 1958,
           'Bouches-du-Rhône ' || f.rang || ' circonscription', false
        FROM t189_frac f
     WHERE f.unit_id NOT IN ('13-06@1958', '13-08@1958')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t189_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t189_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

-- Les rattachements, tout ou rien : seulement si `113` a créé les deux unités
-- rurales (second passage de la chaîne).
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t189_frac
     WHERE (SELECT count(*) FROM unit WHERE unit_id IN ('13-06@1958', '13-08@1958')) = 2
    RETURNING membership_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p189_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1958 du 13 et leurs atomes au 1970-01-01 (attendu : 13-01 à 13-05 et 13-07 une fraction de Marseille chacune)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1970-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
