-- ============================================================================
-- histgis — 164_grenoble_1973_senneville.sql : Grenoble-IV, V, VI hors de la
--           5e circonscription de l'Isère (1973-1986) ; Senneville-sur-Fécamp
--           sans canton de 1941 à 1992
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/164_grenoble_1973_senneville.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/164_grenoble_1973_senneville.sql
--   psql -d histgis -1 -v defaire=1 -f sql/164_grenoble_1973_senneville.sql
--
-- GRENOBLE (constat du 30 novembre 2026). `159` (circonscription unique de la
-- commune par régime) a posé 38-05@1973 sur 16147#3848 (Grenoble-IV), #3849
-- (V) et #3857 (VI, 1985) : la seule circonscription de Grenoble qu'il ait
-- vue sous le régime de 1973 était celle de la fraction fantôme 16147#3815
-- (« Heyrieux », sans aucun canton : retirée par `144`, mais `137` lui avait
-- posé 38-05@1958 puis 38-05@1973 de 1968 au 1973-09-23). Or la ville n'est
-- dans la 5e à aucune date : l'ordonnance 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241.txt` l. 985-995) met Grenoble-Est en 1re,
-- Grenoble-Sud en 2e, Grenoble-Nord en 4e, et la loi 72-522 ne touche que
-- les 5e, 6e et 7e (`circo/loi_72_522_ocr.txt`).
--   Les trois circonscriptions fantômes de #3815 sont retirées.
--   Le décret 73-766 (« en remplacement des cantons de Grenoble-Est,
--   Grenoble-Nord et Grenoble-Sud ») ne dit pas d'où vient chaque nouveau
--   canton, et les limites de 1801-1973 ne sont pas tracées. Rattachement
--   GÉOGRAPHIQUE, À CONFIRMER (Gaudillère, planche Isère 1973) :
--     V  (#3849) : touche Saint-Martin-le-Vinoux (2 520 m) et Saint-Égrève,
--        communes de Grenoble-Nord, et aucune de l'Est ni du Sud → 4e ;
--     VI (#3857) : touche Échirolles (1 733 m), commune de Grenoble-Sud → 2e ;
--     IV (#3848) : enclavé, entre II (2 049 m, 4e par `161`), V (1 675 m)
--        et III (1 034 m, 2e) → 4e.
--
-- SENNEVILLE-SUR-FÉCAMP (76670, atome 35999). Valmont (7653) jusqu'en 1941,
-- Fécamp (7621) dès 1992, rien entre les deux, donc aucune circonscription de
-- 1958 à 1986. Le recensement de 1954 (`cog1954/ocr_brut/p0774.txt` l. 24 et
-- note l. 70) : « 2 21 | Senneville-sur-Fécamp (1) » et « Par décret du 24 août
-- 1953, la commune de Senneville-sur-Fécamp, qui était rattachée au canton de
-- Valmont, est désormais rattachée au canton de Fécamp ». Effet au jalon de la
-- passe `c54` (1955-01-01), avant les cantonales d'avril 1955, premier scrutin
-- après la signature :
--     Valmont 7653 [1941-01-01, 1955-01-01) ; Fécamp 7621 [1955-01-01, 1992-03-22) ;
--     L7601@1945 [1945-01-01, 1958-01-01) (liste départementale) ;
--     76-05@1958 [1958-01-01, 1986-11-24) (Fécamp, 5e de 58-945, règle de `113`).
--
-- Réversible : `p164_trace`. Rejouable. Après `163`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p164_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p164_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p164_trace WHERE quoi = 'ancien';
TRUNCATE p164_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p164_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ce qui est retiré : toute circonscription de la 5e sur une fraction de Grenoble
DROP TABLE IF EXISTS t164_retire;
CREATE TEMP TABLE t164_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id LIKE '16147#%' AND m.niveau = 'circo'
  AND  m.unit_id IN ('38-05@1958', '38-05@1973');

DROP TABLE IF EXISTS t164_voulu;
CREATE TEMP TABLE t164_voulu (atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t164_voulu VALUES
('16147#3848', '38-04@1973', 'circo',  '1973-09-23', '1986-11-24', 'Grenoble-IV, enclavé entre II et V (4e) — à confirmer'),
('16147#3849', '38-04@1973', 'circo',  '1973-09-23', '1986-11-24', 'Grenoble-V, voisin des communes de Grenoble-Nord — à confirmer'),
('16147#3857', '38-02@1973', 'circo',  '1985-03-10', '1986-11-24', 'Grenoble-VI, voisin d''Échirolles (Grenoble-Sud) — à confirmer'),
('35999',      '7653',       'canton', '1941-01-01', '1955-01-01', 'Senneville, Valmont jusqu''au décret du 24 août 1953'),
('35999',      '7621',       'canton', '1955-01-01', '1992-03-22', 'Senneville, Fécamp (décret du 24 août 1953, recensement de 1954)'),
('35999',      'L7601@1945', 'circo',  '1945-01-01', '1958-01-01', 'Senneville, liste départementale'),
('35999',      '76-05@1958', 'circo',  '1958-01-01', '1986-11-24', 'Senneville, canton de Fécamp (5e de 58-945)');

-- on ne pose que dans les trous (après retrait des lignes de t164_retire)
DROP TABLE IF EXISTS t164_pose;
CREATE TEMP TABLE t164_pose AS
SELECT v.atom_id, v.unit_id, v.niveau, v.motif, r AS periode
FROM   t164_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = v.niveau
                             AND m.membership_id NOT IN (SELECT membership_id FROM t164_retire)),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(v.unit_id) INTO n, ex FROM t164_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = v.unit_id AND u.niveau = v.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(v.atom_id) INTO n, ex FROM t164_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = v.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p164_trace) THEN
        IF (SELECT count(*) FROM t164_retire) <> 6 THEN
            RAISE EXCEPTION 'ATTENDU : 6 lignes de la 5e sur Grenoble (3 de #3815, 3 de IV, V, VI), trouvé %',
                (SELECT count(*) FROM t164_retire);
        END IF;
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t164_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t164_pose p WHERE p.atom_id = v.atom_id AND p.unit_id = v.unit_id
                            AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, valid_from AS du, valid_to AS au, NULL AS motif FROM t164_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, lower(periode), upper(periode), motif FROM t164_pose WHERE NOT isempty(periode)
ORDER BY 1 DESC, 2, 4;

\if :{?appliquer}
INSERT INTO p164_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t164_retire;
DELETE FROM membership m USING t164_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t164_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p164_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p164_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : circonscriptions de Grenoble, 1958-1986 (attendu : 38-01, 02, 04 seulement)'
SELECT DISTINCT m.unit_id FROM membership m
WHERE  m.atom_id LIKE '16147%' AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
ORDER  BY 1;
\echo '=== Recette : Senneville-sur-Fécamp, canton et circonscription aux jalons (attendu : 4 lignes pleines)'
SELECT d.jour,
       (SELECT unit_id FROM membership WHERE atom_id = '35999' AND niveau = 'canton' AND periode @> d.jour) AS canton,
       (SELECT unit_id FROM membership WHERE atom_id = '35999' AND niveau = 'circo'  AND periode @> d.jour) AS circo
FROM   (VALUES (DATE '1950-01-01'), (DATE '1960-01-01'), (DATE '1975-01-01'), (DATE '1990-01-01')) d(jour);

\endif
