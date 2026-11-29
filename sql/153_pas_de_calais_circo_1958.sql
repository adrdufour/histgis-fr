-- ============================================================================
-- histgis — 153_pas_de_calais_circo_1958.sql : les circonscriptions de 1958 du
--           Pas-de-Calais (ordonnance n° 58-945), cantons divisés compris
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/153_pas_de_calais_circo_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/153_pas_de_calais_circo_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/153_pas_de_calais_circo_1958.sql
--
-- LA SOURCE. Tableau annexé à l'ordonnance n° 58-945 du 13 octobre 1958 (JO du
-- 14, `jorf_txt/JORF_19581014_241_col.txt` l. 2444-2530), lu le 29 novembre
-- 2026. « Quatorze circonscriptions » :
--   1re  Arras-Nord, Arras-Sud, Vimy (moins Avion, Éleu-dit-Leauwette,
--        Gavrelle, Izel-lès-Équerchin, Neuvireuil, Oppy, Quiéry-la-Motte)
--   2e   [...] ; communes de Gavrelle, Izel, Neuvireuil, Oppy, Quiéry
--   3e   Aubigny, Auxi, Heuchin, le Parcq, Saint-Pol ; communes de Beugin,
--        Calonne-Ricouart, Camblain-Châtelain, Caucourt, Divion, Estrée-Cauchy,
--        Gauchin-Légal, Hermin, Houdain, Ourton, Ranchicourt, Rebreuve
--   5e   Boulogne-Sud, Desvres, Samer ;  6e Boulogne-Nord, Ardres, Guînes, [...]
--   8e   [...], Norrent-Fontes (moins Auchel, Cauchy-à-la-Tour, Lozinghem)
--   9e   Béthune, Lillers ; communes d'Auchel, Cauchy-à-la-Tour, Lozinghem
--   10e  communes de Barlin, Bouvigny-Boyeffles, Bruay, Drouvin, Fresnicourt,
--        Gosnay, Gouy-Servins, Haillicourt, Hersin-Coupigny, Hesdigneul,
--        Houchin, Labuissière, Maisnil, Marles, Nœux, Ruitz, Sains, Servins,
--        Vaudricourt (le reste du canton de Houdain)
--   11e  Cambrin, Laventie, Lens (moins Billy-Montigny, Fouquières, Lens,
--        Loison, Noyelles-sous-Lens, Sallaumines)
--   12e  canton de Liévin ; communes d'Avion, Éleu-dit-Leauwette
--   13e  communes de Billy-Montigny, Fouquières-lès-Lens, Lens, Loison-sous-
--        Lens, Noyelles-sous-Lens, Sallaumines
--   14e  Carvin
-- Le canton « Lens » du JO est l'unité 6231 (Lens-Est en base), « Liévin »
-- l'unité 6232 (Lens-Ouest en base ; voir `152`).
--
-- CRÉATION D'UNITÉS : 62-10@1958, 62-12@1958, 62-13@1958, absentes ; accord
-- d'Adrien du 29 novembre 2026. Version [1958-01-01, 1986-11-24).
--
-- LE GESTE. Règle de `113` : une commune garde la circonscription de son
-- canton du 1958-12-01 jusqu'au 1986-11-24, quels que soient les cantons
-- suivants (Bruay, Hénin, Lens-Nord-Est, Liévin-Nord-Ouest... en 1964). Sur
-- chaque atome de la commune, on pose la circonscription sur sa vie cantonale
-- dans la fenêtre, là où il n'en a aucune. Boulogne-sur-Mer est partagée par
-- ses deux fractions de 1958 (#6213 Nord 6e, #6214 Sud 5e) ; sa fraction de
-- 1985 (#6265) n'est pas posée (de quel côté ? à lire). Arras (#6258),
-- Béthune, Calais (fractions postérieures à 1958) : leurs deux cantons de 1958
-- étaient dans la même circonscription ; la fraction d'Arras rattachée à
-- Avesnes-le-Comte de 1968 à 1973 (#6208, 2e en base) n'est pas touchée. Hors vie cantonale, sur l'atome lui-même (les cantons
-- de 1973 manquent en base) : Avion, Mazingarbe (12e), Méricourt (1re), Cucq,
-- Le Touquet (4e) après 1973 ; Calais (7e) de 1958 à 1968.
-- Aucune circonscription déjà en base ne contredit le JO (vérifié avant
-- écriture : la garde le revérifie).
--
-- Réversible : `p153_trace`. Rejouable. Après `152`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p153_trace (
    quoi text NOT NULL,   -- unit | version | membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p153_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p153_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p153_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p153_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p153_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

\set fen 'daterange(DATE ''1958-01-01'', DATE ''1986-11-24'')'

DROP TABLE IF EXISTS t153_unit;
CREATE TEMP TABLE t153_unit (unit_id text, nom text);
INSERT INTO t153_unit VALUES
('62-10@1958', 'Pas-de-Calais 10e circonscription'),
('62-12@1958', 'Pas-de-Calais 12e circonscription'),
('62-13@1958', 'Pas-de-Calais 13e circonscription');

-- circonscription par défaut des cantons de 1958 traités ici
DROP TABLE IF EXISTS t153_canton;
CREATE TEMP TABLE t153_canton (canton_id text, circo text);
INSERT INTO t153_canton VALUES
('6245', '62-01@1958'),   -- Vimy
('6239', '62-03@1958'),   -- Le Parcq
('6214', '62-05@1958'),   -- Boulogne-Sud (sauf la ville, posée par fraction)
('6213', '62-06@1958'),   -- Boulogne-Nord (idem)
('6238', '62-08@1958'),   -- Norrent-Fontes
('6228', '62-10@1958'),   -- Houdain (reste)
('6231', '62-11@1958'),   -- Lens (reste)
('6232', '62-12@1958');   -- Liévin

-- communes nommées par le JO
DROP TABLE IF EXISTS t153_exception;
CREATE TEMP TABLE t153_exception (insee text, circo text);
INSERT INTO t153_exception VALUES
('62369', '62-02@1958'), ('62476', '62-02@1958'), ('62612', '62-02@1958'),
('62639', '62-02@1958'), ('62680', '62-02@1958'),             -- Gavrelle... Quiéry
('62065', '62-12@1958'), ('62291', '62-12@1958'),             -- Avion, Éleu
('62048', '62-09@1958'), ('62217', '62-09@1958'), ('62532', '62-09@1958'),  -- Auchel...
('62120', '62-03@1958'), ('62194', '62-03@1958'), ('62197', '62-03@1958'),
('62218', '62-03@1958'), ('62270', '62-03@1958'), ('62314', '62-03@1958'),
('62366', '62-03@1958'), ('62441', '62-03@1958'), ('62457', '62-03@1958'),
('62642', '62-03@1958'), ('62687', '62-03@1958'), ('62693', '62-03@1958'),  -- Houdain → 3e
('62133', '62-13@1958'), ('62351', '62-13@1958'), ('62498', '62-13@1958'),
('62523', '62-13@1958'), ('62628', '62-13@1958'), ('62771', '62-13@1958'); -- Lens → 13e

-- communes hors de ces cantons dont des atomes sont sans circonscription
DROP TABLE IF EXISTS t153_ailleurs;
CREATE TEMP TABLE t153_ailleurs (insee text, circo text);
INSERT INTO t153_ailleurs VALUES
('62119', '62-09@1958'),   -- Béthune
('62193', '62-07@1958'),   -- Calais (Nord-Ouest et Sud-Est)
('62305', '62-03@1958');   -- canton d'Auxi-le-Château

DROP TABLE IF EXISTS t153_commune;
CREATE TEMP TABLE t153_commune AS
SELECT DISTINCT a.insee_geofla AS insee, coalesce(e.circo, c.circo) AS circo
FROM   t153_canton c
JOIN   membership m ON m.unit_id = c.canton_id AND m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
JOIN   atom a ON a.atom_id = m.atom_id
LEFT   JOIN t153_exception e ON e.insee = a.insee_geofla
WHERE  a.insee_geofla <> '62160'
UNION
SELECT insee, circo FROM t153_ailleurs;

DROP TABLE IF EXISTS t153_atome;
CREATE TEMP TABLE t153_atome AS
SELECT a.atom_id, k.circo FROM t153_commune k JOIN atom a ON a.insee_geofla = k.insee
UNION ALL
SELECT * FROM (VALUES ('5200#6213', '62-06@1958'), ('5200#6214', '62-05@1958'),
                      ('1348#6258', '62-01@1958')) v(a, c);   -- Arras, fraction de 1982 (Arras-Nord et -Sud)

-- hors vie cantonale
DROP TABLE IF EXISTS t153_hors;
CREATE TEMP TABLE t153_hors (atom_id text, circo text, du date, au date);
INSERT INTO t153_hors VALUES
('2191',       '62-12@1958', '1973-09-23', '1986-11-24'),   -- Avion
('21779',      '62-12@1958', '1973-09-23', '1982-03-14'),   -- Mazingarbe
('22076',      '62-01@1958', '1973-09-23', '1985-03-10'),   -- Méricourt
('11361',      '62-04@1958', '1973-09-23', '1986-11-24'),   -- Cucq
('37825',      '62-04@1958', '1973-09-23', '1986-11-24'),   -- Le Touquet
('34088#6215', '62-07@1958', '1958-01-01', '1968-01-01'),   -- Calais
('34088#6216', '62-07@1958', '1958-01-01', '1968-01-01');   -- Calais

DROP TABLE IF EXISTS t153_pose;
CREATE TEMP TABLE t153_pose AS
SELECT x.atom_id, x.circo, 'canton' AS base, r AS periode
FROM   t153_atome x,
       unnest( coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'canton'), '{}'::datemultirange)
             * datemultirange(:fen)
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = x.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r
UNION ALL
SELECT h.atom_id, h.circo, 'hors', r
FROM   t153_hors h,
       unnest( datemultirange(daterange(h.du, h.au))
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = h.atom_id AND c.niveau IN ('circo', 'canton')), '{}'::datemultirange) ) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(t.unit_id) INTO n, ex FROM t153_unit t
     WHERE EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
       AND NOT EXISTS (SELECT 1 FROM p153_trace p WHERE p.quoi = 'unit' AND p.cle = t.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ DÉJÀ EN BASE hors de la trace : %', ex; END IF;
    SELECT count(*), min(insee) INTO n, ex
      FROM (SELECT insee FROM t153_commune GROUP BY 1 HAVING count(DISTINCT circo) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DANS DEUX CIRCONSCRIPTIONS : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(e.insee) INTO n, ex FROM t153_exception e
     WHERE NOT EXISTS (SELECT 1 FROM t153_commune k WHERE k.insee = e.insee);
    IF n > 0 THEN RAISE EXCEPTION 'COMMUNE DU JO HORS DES CANTONS DE 1958 : %', ex; END IF;
    SELECT count(*) INTO n FROM t153_commune;
    IF n <> 142 + 3 AND NOT EXISTS (SELECT 1 FROM p153_trace) THEN
        RAISE EXCEPTION 'ATTENDU 145 communes (142 + 3 ailleurs, Boulogne à part), trouvé %', n;
    END IF;
    -- une circonscription de 1958 déjà en base qui contredirait le JO
    SELECT count(*), min(m.atom_id) INTO n, ex FROM t153_atome x
      JOIN membership m ON m.atom_id = x.atom_id AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
     WHERE m.unit_id <> x.circo;
    IF n > 0 THEN RAISE EXCEPTION 'CIRCONSCRIPTION CONTRAIRE AU JO : % (p. ex. %)', n, ex; END IF;
    -- hors vie cantonale : l'intervalle doit être un trou entier
    IF NOT EXISTS (SELECT 1 FROM p153_trace) THEN
        SELECT count(*), min(h.atom_id) INTO n, ex FROM t153_hors h
         WHERE NOT EXISTS (SELECT 1 FROM t153_pose p WHERE p.atom_id = h.atom_id
                            AND p.base = 'hors' AND p.periode = daterange(h.du, h.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU HORS CANTON DÉJÀ EN PARTIE COMBLÉ : %', ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT circo, base, count(DISTINCT atom_id) AS atomes, count(*) AS periodes
FROM   t153_pose WHERE NOT isempty(periode) GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', '62', split_part(unit_id, '@', 1), 'uninominal', 1958, nom, false FROM t153_unit;
INSERT INTO p153_trace (quoi, cle) SELECT 'unit', unit_id FROM t153_unit;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, DATE '1958-01-01', DATE '1986-11-24' FROM t153_unit
    RETURNING unit_version_id)
INSERT INTO p153_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t153_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p153_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p153_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atomes du Pas-de-Calais dans un canton mais sans circonscription (attendu : Boulogne #6265 en 1986 seulement)'
SELECT d.jour, a.atom_id, a.insee_geofla, string_agg(m.unit_id, ',') AS canton
FROM   (VALUES (DATE '1959-01-01'), (DATE '1965-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1980-01-01'), (DATE '1986-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '62'
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  NOT EXISTS (SELECT 1 FROM membership c WHERE c.atom_id = a.atom_id
                    AND c.niveau = 'circo' AND c.periode @> d.jour)
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
\echo '=== Recette : communes par circonscription de 1958 au 1960-01-01'
SELECT c.unit_id, count(DISTINCT a.insee_geofla) AS communes
FROM   membership c JOIN atom a USING (atom_id)
WHERE  c.unit_id LIKE '62-%@1958' AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
