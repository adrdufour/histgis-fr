-- ============================================================================
-- histgis — 193_aix_circo_2012.sql : Aix-en-Provence partagée entre les 11e
--           et 14e circonscriptions de 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/193_aix_circo_2012.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/193_aix_circo_2012.sql
--   psql -d histgis -1 -v defaire=1 -f sql/193_aix_circo_2012.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LE SIGNALEMENT. Adrien, 13 décembre 2026 : « Aix-en-Provence Nord-Est n'a
-- pas de circonscription en 2012 ». La fraction d'Aix du canton Nord-Est
-- (`320#1301`, 73 km²) n'a aucun rattachement de circo sur 2012-06-10 –
-- 2013-01-01 : la clé du ministère, que `27` a chargée, partage ce canton entre
-- 13-11 et 13-14, et `27` ne sait pas rattacher une partie de fraction.
--
-- LA SOURCE. Ordonnance n° 2009-935 du 29 juillet 2009, tableau n° 1,
-- Bouches-du-Rhône (ratifiée par la loi n° 2010-165), lue dans le PDF de la
-- Banque des Territoires (`cartes/sorties/decoupes/13055_marseille/`, hors dépôt), à
-- collationner sur le JO du 30 juillet 2009 :
--
--   11e  « Aix-en-Provence Nord-Est (partie comprenant la portion de
--        territoire de la commune d'Aix-en-Provence délimitée, au nord, par la
--        voie ferrée entre le passage à niveau de la Calade et la limite de la
--        commune de Venelles, à l'est, par la limite de la commune de Venelles,
--        l'autoroute A51, la route de Sisteron, l'ancienne route des Alpes
--        jusqu'à la limite du canton d'Aix-en-Provence Centre, au sud, par la
--        limite du canton d'Aix-en-Provence Centre, à l'ouest, par la limite du
--        canton d'Aix-en-Provence Sud-Ouest), Aix-en-Provence Sud-Ouest (moins
--        la commune de Meyreuil), Les Pennes-Mirabeau »
--   14e  « Aix-en-Provence Centre, Aix-en-Provence Nord-Est (partie non
--        comprise dans la 11ème circonscription), Peyrolles-en-Provence,
--        Trets »
--
-- LE MODÈLE — celui de `191` (Marseille 2012) : deux FRACTIONS de la commune,
-- `320#12-11` et `320#12-14` (même `cassini` 320, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et des
-- lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`, `13001-c12-…`) :
-- les deux limites cantonales de 1982 reprises, la voie ferrée et la ligne
-- A51 – route de Sisteron – artère des Alpes. La 11e reçoit le Sud-Ouest et le
-- secteur de Nord-Est que borne le texte ; la 14e le Centre et le reste de
-- Nord-Est (deux morceaux : au nord de la voie ferrée, à l'est de la route de
-- Sisteron).
--
-- CE QUI EST RETIRÉ. `27` rattachait `320#1302` (Sud-Ouest) à 13-11@2009 et
-- `320#1347` (Centre) à 13-14@2009 sur 2012-06-10 – 2013-01-01. Une ville coupée
-- à deux niveaux ne peut garder au niveau circo que ses fractions de circo
-- (`99` § a les grouperait avec elles). Ces deux rattachements sont retirés et
-- gardés dans `p193_retire` pour `defaire`. Les fractions cantonales gardent
-- leurs cantons.
--
-- UN SEUL PASSAGE, AVANT `98` : les unités 13-11@2009 et 13-14@2009 naissent
-- avec `27`. Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient
-- avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p193_trace`, `p193_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2012-06-10'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p193_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p193_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t193_frac;
CREATE TEMP TABLE t193_frac (atom_id text, unit_id text);
INSERT INTO t193_frac VALUES ('320#12-11', '13-11@2009'), ('320#12-14', '13-14@2009');

\if :{?defaire}
DELETE FROM membership m USING p193_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p193_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p193_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p193_retire;
DELETE FROM p193_trace;
\echo '=== Trace rembobinée, rattachements de 320#1302 et 320#1347 rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p193_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p193_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p193_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p193_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '320#1301' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 320#1301 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t193_frac);
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-11@2009 / 13-14@2009 sur 2 (27 joué ?)', n; END IF;
    -- la fraction de Nord-Est n'a toujours pas de circonscription en 2012
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '320#1301' AND niveau = 'circo' AND periode && daterange('2012-06-10', '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '320#1301 A % RATTACHEMENT(S) DE CIRCO EN 2012 : relire 27', n; END IF;
    -- les deux fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t193_frac)
       AND atom_id NOT IN (SELECT cle FROM p193_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 320#12-… existent hors trace', n; END IF;
    -- Aix au niveau circo sur la fenêtre : au plus les deux rattachements de `27`
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '320' AND m.niveau = 'circo'
       AND m.periode && daterange('2012-06-10', '2013-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t193_frac)
       AND m.atom_id NOT IN ('320#1302', '320#1347');
    IF n > 0 THEN RAISE EXCEPTION 'AIX A % AUTRE(S) RATTACHEMENT(S) DE CIRCO EN 2012', n; END IF;
END $$;

\echo '=== Rattachements de circo à retirer (attendu : 2 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id IN ('320#1302', '320#1347') AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id IN ('320#1302', '320#1347') AND m.niveau = 'circo'
       AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p193_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '320', true, '13001' FROM t193_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p193_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t193_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '320#1301'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t193_frac
    RETURNING membership_id)
INSERT INTO p193_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p193_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p193_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Aix au niveau circo au 2012-07-01 (attendu : 320#12-11 dans 13-11@2009, 320#12-14 dans 13-14@2009, rien d''autre)'
SELECT m.atom_id, m.unit_id FROM membership m JOIN atom a USING (atom_id)
 WHERE a.cassini = '320' AND m.niveau = 'circo' AND m.periode @> DATE '2012-07-01'
 ORDER BY 1;

\endif
