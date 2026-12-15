-- ============================================================================
-- histgis — 194_marseille_cantons_1973.sql : les vingt cantons de Marseille
--           de 1973 à 1982 (décret 73-812), et le canton d'Allauch
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/194_marseille_cantons_1973.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/194_marseille_cantons_1973.sql
--   psql -d histgis -1 -v defaire=1 -f sql/194_marseille_cantons_1973.sql
--   puis : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Décret n° 73-812 du 16 août 1973, JO du 17 août 1973, p. 8917-8920
-- (`jorf_txt/JORF_19730817_190_col.txt`, l. 922-1290) : « En remplacement des
-- actuels cantons de Marseille-I […] Marseille-XII sont créées les nouvelles
-- circonscriptions cantonales » Marseille-I à Marseille-XX, chacune « portion
-- de territoire de la ville de Marseille délimitée par l'axe des voies
-- ci-après », et le « canton d'Allauch comprenant les communes d'Allauch et de
-- Plan-de-Cuques ».
--
-- CE QUE LA BASE AVAIT. Les douze fractions d'avant 1973 (`21387#1313` à
-- `#1324`) finissent le 1973-09-23 ; rien ne prenait la suite jusqu'au
-- canton unique `1399` de 1999 : Marseille était blanche de 1973 à 1999.
-- Allauch et Plan-de-Cuques restaient dans `1324` (Marseille-12, mort en 1973)
-- jusqu'au 1992-03-22, et l'unité `1335` (Allauch) n'avait de nom qu'à partir
-- de 1999.
--
-- CE QUI EST POSÉ.
--   * vingt unités provisoires `C13-Marseille-I` à `C13-Marseille-XX` (modèle
--     de `117` : code = unit_id, régime et segment vides), nommées du
--     1973-09-23 au 1982-03-14 ; `195` prolonge celles que le décret 82-119
--     garde ;
--   * vingt fractions `21387#73-I` à `#73-XX` (même `cassini` 21387, géométrie
--     partagée copiée de `21387#1313`), une par unité, rattachées du
--     1973-09-23 au 1982-03-14. La découpe vient des lignes `13055-73-*` de
--     `cartes/coupes_ville.csv` et des ancres datées ;
--   * Allauch (27027) et Plan-de-Cuques (447) passent de `1324` à `1335` sur
--     1973-09-23 – 1992-03-22 (l'ancienne unité est gardée dans la trace), et
--     `1335` est nommé Allauch du 1973-09-23 au 1999-01-01.
--
-- Les dates : 1973-09-23, premier tour des cantonales et date de bascule de
-- la base pour tout le département ; 1982-03-14, de même pour le décret 82-119.
--
-- AVANT `98` : ses ancres référencent les fractions. Réversible, rejouable :
-- `p194_trace` (quoi, cle, avant).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1973-09-23'
\set au '1982-03-14'

CREATE TABLE IF NOT EXISTS p194_trace (
    quoi  text NOT NULL,   -- unit | unit_version | atom | membership | membership_unite
    cle   text NOT NULL,
    avant text,
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t194_canton;
CREATE TEMP TABLE t194_canton (num text, unit_id text, atom_id text, nom text);
INSERT INTO t194_canton
SELECT n, 'C13-Marseille-' || n, '21387#73-' || n, 'Marseille-' || n
  FROM unnest(ARRAY['I','II','III','IV','V','VI','VII','VIII','IX','X',
                    'XI','XII','XIII','XIV','XV','XVI','XVII','XVIII','XIX','XX']) n;

-- 0. Défaire le passage précédent (sous appliquer comme sous defaire)
\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p194_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p194_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p194_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
\if :{?defaire}
-- les fractions ne partent qu'avec `defaire` : leurs ancres partent avec elles
DELETE FROM atom a USING p194_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p194_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p194_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p194_trace WHERE quoi IN ('membership', 'membership_unite', 'unit_version');
\echo '=== Rattachements et noms du passage précédent retirés ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p194_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '1335') THEN
        RAISE EXCEPTION 'PRÉREQUIS : unité 1335 (Allauch) absente.';
    END IF;
    -- aucune autre fraction de Marseille n'a de canton sur 1973-1982
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('1973-09-23', '1982-03-14')
       AND m.atom_id NOT IN (SELECT atom_id FROM t194_canton);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 1973-1982', n; END IF;
    -- unités et fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t194_canton)
       AND unit_id NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) C13-Marseille-… existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t194_canton)
       AND atom_id NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#73-… existent hors trace', n; END IF;
    -- Allauch et Plan-de-Cuques : sur 1324 (état fautif), rien d'autre
    SELECT count(*) INTO n FROM membership
     WHERE atom_id IN ('27027', '447') AND niveau = 'canton'
       AND periode && daterange('1973-09-23', '1992-03-22') AND unit_id NOT IN ('1324', '1335');
    IF n > 0 THEN RAISE EXCEPTION 'Allauch / Plan-de-Cuques : % rattachement(s) inattendu(s) sur 1973-1992', n; END IF;
    -- un nom de 1335 qui chevaucherait 1973-1999
    SELECT count(*) INTO n FROM unit_version WHERE unit_id = '1335'
       AND periode && daterange('1973-09-23', '1999-01-01')
       AND unit_version_id::text NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'unit_version');
    IF n > 0 THEN RAISE EXCEPTION '1335 a déjà % nom(s) sur 1973-1999', n; END IF;
END $$;

\echo '=== Allauch et Plan-de-Cuques sur 1973-1992 (attendu : 1324 au premier passage)'
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id IN ('27027', '447') AND m.niveau = 'canton'
   AND m.periode && daterange('1973-09-23', '1992-03-22') ORDER BY 2, 4;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t194_canton c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t194_canton c
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t194_canton c CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t194_canton
    UNION ALL SELECT '1335', 'Allauch', DATE '1973-09-23', DATE '1999-01-01'
    RETURNING unit_version_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t194_canton
    RETURNING membership_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH cible AS (
    SELECT membership_id, unit_id FROM membership
     WHERE atom_id IN ('27027', '447') AND niveau = 'canton' AND unit_id = '1324'
       AND periode && daterange('1973-09-23', '1992-03-22')),
     tr AS (INSERT INTO p194_trace (quoi, cle, avant)
            SELECT 'membership_unite', membership_id::text, unit_id FROM cible RETURNING cle)
UPDATE membership m SET unit_id = '1335' FROM tr WHERE m.membership_id::text = tr.cle;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p194_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 1980-01-01 (attendu : 20 unités, une fraction 21387#73-k chacune ; Allauch = 27027 et 447)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '1980-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '1980-01-01'
   AND (m.unit_id IN (SELECT unit_id FROM t194_canton) OR m.unit_id IN ('1324', '1335'))
 GROUP BY 1, 2 ORDER BY 1;

\endif
