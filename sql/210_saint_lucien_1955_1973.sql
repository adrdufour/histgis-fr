-- ============================================================================
-- histgis — 210_saint_lucien_1955_1973.sql : Saint-Lucien (76601, atome 33057)
--           dans le canton d'Argueil de 1955 à son absorption en 1973
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/210_saint_lucien_1955_1973.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/210_saint_lucien_1955_1973.sql
--   psql -d histgis -1 -v defaire=1 -f sql/210_saint_lucien_1955_1973.sql
--   AVANT `209` (qui ne trouverait alors plus rien à poser pour elle).
--
-- LE TROU. Saint-Lucien est dans le canton d'Argueil (7601) jusqu'au
-- 1er janvier 1955, puis sans rien jusqu'à sa fin. ANR la dessine jusqu'au
-- 1er janvier 1973, le COG la fait finir le 1er juin 1973 (`commune_moderne`).
-- C'est l'un des deux atomes « sans relais » de `diag_series_closes.sql`
-- (RESTE_A_FAIRE § 8) : son trou n'a pas de bord droit sur lui-même, et `137`
-- ne l'a donc pas vu (absent de `p137_reste`).
--
-- LES DEUX BOUTS.
--   * À gauche : le recensement de 1954 la lit dans le canton 01 de
--     l'arrondissement 1 (`cog1954/communes_1954.csv`, l. 773, « St-Lucien »),
--     soit Argueil ; la base la pose dans 7601 jusqu'au 1955-01-01.
--   * À droite : l'absorbante. Son sol est repris en 1973 par Sigy-en-Bray
--     (76676, atome 36335 ; ANR, 9,1 km² de recouvrement), qui est dans 7601
--     sans interruption de 1941 à 1992.
--   * Aucun acte du disque ne la nomme entre les deux (`jorf_txt` : une cession
--     de terrain domanial en 1951, rien de cantonal ; `cantons/*.csv` : rien).
-- Les deux bouts portent le même canton : c'est la règle de `95` / `97`.
--
-- CE QUI EST POSÉ.
--   * canton 7601 sur [1955-01-01, 1973-06-01) ;
--   * circonscription L7601@1945 sur [1955-01-01, 1958-01-01) (liste
--     départementale) et 76-10@1958 sur [1958-01-01, 1973-06-01), celle de
--     Sigy-en-Bray et des quatorze communes du canton d'Argueil en 1965.
--
-- Réversible, rejouable : `p210_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p210_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS t210_pose;
CREATE TEMP TABLE t210_pose (atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t210_pose VALUES
  ('33057', '7601',       'canton', '1955-01-01', '1973-06-01'),
  ('33057', 'L7601@1945', 'circo',  '1955-01-01', '1958-01-01'),
  ('33057', '76-10@1958', 'circo',  '1958-01-01', '1973-06-01');

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p210_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p210_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t210_pose p JOIN membership m
        ON m.atom_id = p.atom_id AND m.niveau = p.niveau
       AND m.periode && daterange(p.du, p.au);
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % période(s) déjà occupée(s) pour Saint-Lucien', n;
    END IF;
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '36335' AND niveau = 'canton' AND unit_id = '7601'
       AND periode @> daterange('1955-01-01', '1973-06-01');
    IF n <> 1 THEN
        RAISE EXCEPTION 'PRÉREQUIS : Sigy-en-Bray (36335) n''est plus dans 7601 de 1955 à 1973';
    END IF;
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '33057' AND niveau = 'canton' AND unit_id = '7601'
       AND upper(periode) = DATE '1955-01-01';
    IF n <> 1 THEN
        RAISE EXCEPTION 'PRÉREQUIS : Saint-Lucien ne finit plus dans 7601 au 1955-01-01';
    END IF;
END $$;

\echo '=== À poser'
SELECT * FROM t210_pose ORDER BY niveau, du;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t210_pose
    RETURNING membership_id)
INSERT INTO p210_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p210_trace GROUP BY 1;
\endif

\echo ''
\echo '=== Recette : Saint-Lucien 1950-1975 (attendu : 7601 continu jusqu''au 1973-06-01)'
SELECT niveau, unit_id, valid_from, valid_to FROM membership
 WHERE atom_id = '33057' AND valid_to > '1950-01-01'
 ORDER BY niveau, valid_from;

\endif
