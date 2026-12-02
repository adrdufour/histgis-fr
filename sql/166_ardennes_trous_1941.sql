-- ============================================================================
-- histgis — 166_ardennes_trous_1941.sql : Charleville, Saint-Aignan et
--           Bosseval sans canton après 1941 (Ardennes)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/166_ardennes_trous_1941.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/166_ardennes_trous_1941.sql
--   psql -d histgis -1 -v defaire=1 -f sql/166_ardennes_trous_1941.sql
--
-- Signalé par Adrien le 1er décembre 2026 : trou à Saint-Aignan et à
-- Charleville-Mézières à partir de 1941.
--
-- Cause : les deux communes manquent à l'extraction OCR du COG 1954 des
-- Ardennes (`cog1954/communes_1954.csv`, p. 137-146 : Charleville entre
-- Aiglemont et Montcy n'y est pas, Saint-Aignan non plus). Rien ne les
-- rattache donc de 1941 à 1968, et les règles de `137` ne prennent pas :
-- Charleville change de canton à la fusion de 1966 (Charleville avant,
-- Mézières dans le COG 1968), Saint-Aignan est absorbée en 1964 par
-- Cheveuges et ne revient qu'en 1985.
--
--   8443 (Charleville, 08105)
--     1941-1966  canton 0805 Charleville, le même avant 1941 ;
--     1966-1968  canton 0815 Mézières, comme 1968-1973 dans la base (COG
--                1968 : « MÉZIÈRES (1) »). La ville fusionnée était en fait
--                partagée entre les deux cantons jusqu'au décret 73-715 :
--                c'est le choix déjà fait pour 1968-1973, prolongé ;
--     circo      L0801@1945 de 1945 à 1958, puis 08-02@1958 (canton de
--                Charleville, comme ses 10 voisines) jusqu'en 1966, puis
--                08-01@1958 (canton de Mézières) jusqu'en 1968.
--   30249 (Saint-Aignan, 08377)
--     1941-1964  canton 0827 Sedan-Sud, le même avant 1941 ; L0801@1945 puis
--                08-03@1958, comme les 18 communes du canton.
--   5013 (Bosseval-et-Briancourt, 08072), trouvé en cherchant les autres
--     1973-1982  canton 0836 Sedan-Ouest : décret 73-715 (JO du 25 juillet
--                1973, jorf_txt/JORF_19730725_171_col.txt l. 998), « Canton
--                de Sedan-Ouest, comprenant les communes de Bosseval et
--                Briancourt, … ». Les dix autres y sont dès 1973.
--   fractions de Charleville-Mézières, 1973-1982 : canton posé, mais aucune
--     circonscription. Chacune reçoit celle qu'elle a en 1982, qui est celle
--     des communes rurales de son canton (0805 et 0832 : 08-02@1958 ; 0815 et
--     0833 : 08-01@1958). La carte de 1958 ne change pas avant 1986.
--
-- Réversible : `p166_trace`. Rejouable. Après `165`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p166_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p166_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p166_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p166_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t166_pose;
CREATE TEMP TABLE t166_pose (atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t166_pose VALUES
    ('8443',       '0805',       'canton', '1941-01-01', '1966-01-01'),
    ('8443',       '0815',       'canton', '1966-01-01', '1968-01-01'),
    ('8443',       'L0801@1945', 'circo',  '1945-01-01', '1958-01-01'),
    ('8443',       '08-02@1958', 'circo',  '1958-01-01', '1966-01-01'),
    ('8443',       '08-01@1958', 'circo',  '1966-01-01', '1968-01-01'),
    ('30249',      '0827',       'canton', '1941-01-01', '1964-01-01'),
    ('30249',      'L0801@1945', 'circo',  '1945-01-01', '1958-01-01'),
    ('30249',      '08-03@1958', 'circo',  '1958-01-01', '1964-01-01'),
    ('5013',       '0836',       'canton', '1973-09-23', '1982-03-14'),
    ('8443#0805',  '08-02@1958', 'circo',  '1973-09-23', '1982-03-14'),
    ('8443#0815',  '08-01@1958', 'circo',  '1973-09-23', '1982-03-14'),
    ('8443#0832',  '08-02@1958', 'circo',  '1973-09-23', '1982-03-14'),
    ('8443#0833',  '08-01@1958', 'circo',  '1973-09-23', '1982-03-14');

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p166_trace) THEN
        -- ni l'atome, ni sa mère, ni ses fractions ne doivent déjà tenir le niveau
        SELECT count(*) INTO n FROM t166_pose p JOIN membership m
            ON m.niveau = p.niveau AND m.periode && daterange(p.du, p.au)
           AND (m.atom_id = p.atom_id
                OR m.atom_id = split_part(p.atom_id, '#', 1)
                OR (p.atom_id NOT LIKE '%#%' AND m.atom_id LIKE p.atom_id || '#%'));
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées', n; END IF;
        SELECT count(*) INTO n FROM t166_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id)
                                                OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
        IF n > 0 THEN RAISE EXCEPTION 'ATOME OU UNITÉ INCONNUS : %', n; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT * FROM t166_pose ORDER BY atom_id, niveau, du;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t166_pose
    RETURNING membership_id)
INSERT INTO p166_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p166_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : sans canton ni circonscription sur [1941, 2013) dans la vie ANR (attendu : circo 1941-1945 seulement)'
WITH vie AS (SELECT atom_id, range_agg(periode) * datemultirange(daterange('1941-01-01', '2013-01-01')) AS mr
             FROM atom_geom_anr WHERE atom_id IN ('8443', '30249', '5013') GROUP BY 1)
SELECT v.atom_id, n.niveau,
       v.mr - coalesce((SELECT range_agg(m.periode) FROM membership m
                        WHERE split_part(m.atom_id, '#', 1) = v.atom_id AND m.niveau = n.niveau), '{}') AS trou
FROM vie v CROSS JOIN (VALUES ('canton'), ('circo')) n(niveau)
ORDER BY 1, 2;

\endif
