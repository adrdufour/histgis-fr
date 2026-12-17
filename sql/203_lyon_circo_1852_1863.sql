-- ============================================================================
-- histgis — 203_lyon_circo_1852_1863.sql : Lyon partagée entre les 1re et 2e
--           circonscriptions du Rhône de 1852 à 1863, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/203_lyon_circo_1852_1863.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/203_lyon_circo_1852_1863.sql
--   psql -d histgis -1 -v defaire=1 -f sql/203_lyon_circo_1852_1863.sql
--   puis : les lignes `69123-c52-*` et leurs ancres (niveau circo), par
--          `cartes/sorties/decoupes/69123_lyon/passe_c52.sh --ecrire`, et
--          psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, Atlas des circonscriptions électorales (1995), p. 521
-- et 522 (photos d'Adrien du 16 décembre 2026, transcription dans
-- `cartes/sorties/decoupes/69123_lyon/gaudillere/TRANSCRIPTION.md`) :
--
--   1852-1857  « Le 2ème canton est divisé selon la ligne suivante : rues
--              P. Chenavard, de Brest, E. Zola. » Le décret avait prévu de
--              couper aussi le 1er canton (rue Victor-Hugo) ; un arrêté du préfet
--              (B.O.D. du 18 février 1852) l'a mis tout entier dans la 1re.
--              Carte : 1 = Vaise, 5e, 6e, La Croix-Rousse, 4e, partie ouest du
--              2e, 1er ; 2 = 3e canton, partie est du 2e, La Guillotière.
--   1857-1863  « Il s'agit des mêmes limites législatives qu'en 1852 » ; 2 = 3e,
--              partie est du 2e, 7e (et la partie de Lyon au canton de
--              Villeurbanne).
--
-- LA BASE (17 décembre 2026). Les huit fractions cantonales `20464#6911` à
-- `#6918` sont toutes rattachées à la 1re circonscription (69-01@1852,
-- 69-01@1857), et la part de Lyon au canton de Villeurbanne, `20464#6933`, à la
-- 3e en 1852-1857 (69-03@1852) puis à la 2e (69-02@1857). Gaudillère met la
-- rive gauche dans la 2e dès 1852 : les quatre communes de l'Isère rattachées
-- au Rhône en 1852 votaient encore dans l'Isère en février 1852, mais la part
-- de Lyon, elle, est la Guillotière.
--
-- LE MODÈLE — celui de `193` (Aix 2012) et `189` (Marseille) : deux FRACTIONS
-- de la commune, `20464#52-1` (ouest, 1re) et `20464#52-2` (est, 2e), même
-- `cassini` 20464, même géométrie partagée que les fractions cantonales, deux
-- rattachements de niveau `circo` chacune (1852-1857 et 1857-1863), et des
-- lignes de niveau `circo` dans `cartes/coupes_ville_circo.csv` : Saône, K-L,
-- A-B de 1801, Chenavard - Brest - Zola, C-D de 1801, Rhône. Sept morceaux,
-- quatre à la 1re (rive droite, 4e, ouest du 2e, 1er), trois à la 2e (3e, est
-- du 2e, rive gauche).
--
-- CE QUI EST RETIRÉ. Les rattachements de circo de toutes les fractions
-- cantonales de Lyon (`20464#69..`) sur 1852-01-01 - 1863-01-01 : une ville
-- coupée à deux niveaux ne garde au niveau circo que ses fractions de circo
-- (`99` § a les grouperait avec elles). 18 rattachements, gardés dans
-- `p203_retire` pour `defaire`. Les fractions cantonales gardent leurs cantons.
--
-- AVANT `98` : les ancres des lignes `69123-c52-*` référencent les fractions.
-- Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient avec) :
-- seulement leurs rattachements.
--
-- Réversible, rejouable : `p203_trace`, `p203_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1852-01-01'
\set au '1863-01-01'

CREATE TABLE IF NOT EXISTS p203_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p203_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t203_rat;
CREATE TEMP TABLE t203_rat (atom_id text, unit_id text, valid_from date, valid_to date);
INSERT INTO t203_rat VALUES
    ('20464#52-1', '69-01@1852', '1852-01-01', '1857-01-01'),
    ('20464#52-1', '69-01@1857', '1857-01-01', '1863-01-01'),
    ('20464#52-2', '69-02@1852', '1852-01-01', '1857-01-01'),
    ('20464#52-2', '69-02@1857', '1857-01-01', '1863-01-01');

\if :{?defaire}
DELETE FROM membership m USING p203_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p203_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p203_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p203_retire;
DELETE FROM p203_trace;
\echo '=== Trace rembobinée, rattachements de circo des fractions cantonales rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p203_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p203_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p203_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p203_retire;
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
    SELECT count(DISTINCT unit_id) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t203_rat);
    IF n <> 4 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 69-0k@1852 / @1857 sur 4', n; END IF;
    -- les deux fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t203_rat)
       AND atom_id NOT IN (SELECT cle FROM p203_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 20464#52-… existent hors trace', n; END IF;
    -- Lyon au niveau circo sur la fenêtre : rien d'autre que les fractions cantonales 20464#69..
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '20464' AND m.niveau = 'circo'
       AND m.periode && daterange('1852-01-01', '1863-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t203_rat)
       AND m.atom_id !~ '^20464#69[0-9][0-9]$';
    IF n > 0 THEN RAISE EXCEPTION 'LYON A % AUTRE(S) RATTACHEMENT(S) DE CIRCO EN 1852-1863', n; END IF;
    -- aucun rattachement à retirer ne déborde de la fenêtre (on ne coupe pas de période)
    SELECT count(*) INTO n FROM membership m
     WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo'
       AND m.periode && daterange('1852-01-01', '1863-01-01')
       AND NOT (m.periode <@ daterange('1852-01-01', '1863-01-01'));
    IF n > 0 THEN RAISE EXCEPTION '% RATTACHEMENT(S) DE CIRCO À CHEVAL SUR 1852 OU 1863 : à couper à la main', n; END IF;
END $$;

\echo '=== Rattachements de circo à retirer (attendu : 18 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY m.valid_from, 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id ~ '^20464#69[0-9][0-9]$' AND m.niveau = 'circo'
       AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p203_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT DISTINCT atom_id, '20464', true, '69123' FROM t203_rat f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p203_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM (SELECT DISTINCT atom_id FROM t203_rat) f CROSS JOIN atom_geom g
 WHERE g.atom_id = '20464#6911'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t203_rat
    RETURNING membership_id)
INSERT INTO p203_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p203_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p203_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Lyon au niveau circo aux 1853-06-01 et 1860-06-01 (attendu : 20464#52-1 dans la 1re, 20464#52-2 dans la 2e, rien d''autre)'
SELECT d.d, m.atom_id, m.unit_id FROM (VALUES (DATE '1853-06-01'), (DATE '1860-06-01')) d(d)
  JOIN membership m ON m.periode @> d.d AND m.niveau = 'circo'
  JOIN atom a USING (atom_id)
 WHERE a.cassini = '20464'
 ORDER BY 1, 2;

\endif
