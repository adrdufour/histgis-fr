-- ============================================================================
-- histgis — 171_villes_lot_6.sql : Bordeaux-VIII, Moissac, Lens-Nord-Ouest,
--           Rillieux (a_inscrire n° 271, 273, 274, 275)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/171_villes_lot_6.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/171_villes_lot_6.sql
--   psql -d histgis -1 -v defaire=1 -f sql/171_villes_lot_6.sql
--
-- Demande d'Adrien du 7 décembre 2026 : « continue tout ce que tu peux faire
-- seul ». Les quatre entrées d'`a_inscrire_en_base.md` dont la source est lue,
-- dont les unités existent et qui ne demandent aucun arbitrage.
--
-- 271 BORDEAUX. Décret 73-657 du 13 juillet 1973, art. 1er : huit cantons dans
--   la ville, dont Bordeaux-VIII (Caudéran). `4923#3353` posé en 3353 du
--   1973-09-23 au 1982-03-14 (il n'y était qu'à partir de 1982). PAS de
--   circonscription : `#3353` n'en a pas non plus de 1982 à 1986, et la
--   décision d'Adrien du 30 novembre laisse en trou les fractions sans texte.
-- 273 MOISSAC. Décret 73-676 du 13 juillet 1973, art. 3 (JO p. 7717-7718) :
--   Moissac-I = Saint-Paul-d'Espis, Saint-Vincent-Lespinasse, Malause, Boudou
--   et une part de la ville ; Moissac-II = Montesquieu, Lizac et le reste.
--   `22691#8211` et `#8226` posés du 1973-09-23 au 1992-03-22 (la ville n'avait
--   AUCUN canton sur ces années), en 82-02@1958 jusqu'au 1986-11-24 comme la
--   commune entière avant 1973 (82-02@1986 est déjà posé ensuite). Lizac
--   (19750) et Montesquieu (23377) passent de 8211 à 8226 sur la même période :
--   la base les laissait au canton unique d'avant 1973, alors que 8226 n'avait
--   aucune commune (elle les y met elle-même dès 1992).
-- 274 LENS. Décret 62-5 du 10 janvier 1962 : Lens divisée entre Est,
--   Nord-Est et Nord-Ouest ; le décret 91-217 laisse le Nord-Ouest inchangé.
--   `19196#6250` posé en 6250 du 1968-01-01 au 1992-03-22, en 62-13@1958
--   jusqu'au 1986-11-24 (comme de 1964 à 1968).
--   ET la fraction `19196#6259` de 1968-1973 retirée : `c68` l'a créée sur la
--   ligne « LENS » du recensement de 1968, rangée au canton 59, qui n'a aucune
--   autre commune, alors que les communes rurales de Lens-Nord-Ouest
--   (Bénifontaine, Hulluch, Loos, Meurchin, Vendin, Wingles) sont au canton 50.
--   Lecture « 59 » pour « 50 » : c'est le Nord-Ouest. 6259 (Courrières) ne
--   commence qu'en 1982. Sans ancre, `#6259` ne tirait rien sur la carte.
-- 275 RILLIEUX. Décret du 12 avril 1969 (JO du 19 avril, p. 3861) : le canton
--   de Rillieux est créé avec Crépieux-la-Pape, Rillieux, Sathonay-Camp,
--   Sathonay-Village. La base les mettait en 6939 dès le 1967-12-31. Du
--   1967-12-31 au 1969-04-20, ils restent dans leur canton de l'Ain (Montluel
--   pour `29181` et Crépieux `11000`, réunie à Rillieux en 1972 ; Trévoux pour
--   `35431` et `35434`), comme la base le fait déjà
--   pour Genay et Montanay. Circonscriptions inchangées (01-03@1958 jusqu'en
--   1973).
--
-- Noms (aucune `unit_version` de 1941 à 1999 pour ces unités ;
-- `tableau_villes.py` borne chaque appartenance aux noms de son unité) :
-- Bordeaux-VIII, Moissac, Moissac-I, Moissac-II, Lens-Nord-Ouest.
--
-- Réversible : `p171_trace`. Rejouable. Après `170`, avant `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p171_trace (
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
DELETE FROM membership m USING p171_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p171_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p171_trace WHERE quoi = 'ancien';
TRUNCATE p171_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p171_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- 1. retiré
DROP TABLE IF EXISTS t171_retire;
CREATE TEMP TABLE t171_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  (m.atom_id = '19196#6259' AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1973-09-23')
   OR  (m.atom_id IN ('19750', '23377') AND m.niveau = 'canton' AND m.unit_id = '8211'
        AND m.valid_from = DATE '1973-09-23' AND m.valid_to = DATE '1992-03-22')
   OR  (m.atom_id IN ('11000', '29181', '35431', '35434') AND m.niveau = 'canton' AND m.unit_id = '6939'
        AND m.valid_from = DATE '1967-12-31');

-- 2. posé
DROP TABLE IF EXISTS t171_pose;
CREATE TEMP TABLE t171_pose (par int, atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t171_pose VALUES
(271, '4923#3353',  '3353',       'canton', '1973-09-23', '1982-03-14', 'Bordeaux-VIII, décret 73-657 art. 1er'),
(273, '22691#8211', '8211',       'canton', '1973-09-23', '1992-03-22', 'Moissac-I, décret 73-676 art. 3'),
(273, '22691#8211', '82-02@1958', 'circo',  '1973-09-23', '1986-11-24', 'Moissac entière en 82-02 avant 1973'),
(273, '22691#8226', '8226',       'canton', '1973-09-23', '1992-03-22', 'Moissac-II, décret 73-676 art. 3'),
(273, '22691#8226', '82-02@1958', 'circo',  '1973-09-23', '1986-11-24', 'Moissac entière en 82-02 avant 1973'),
(273, '19750',      '8226',       'canton', '1973-09-23', '1992-03-22', 'Lizac à Moissac-II, décret 73-676 art. 3'),
(273, '23377',      '8226',       'canton', '1973-09-23', '1992-03-22', 'Montesquieu à Moissac-II, décret 73-676 art. 3'),
(274, '19196#6250', '6250',       'canton', '1968-01-01', '1992-03-22', 'Lens-Nord-Ouest, décrets 62-5 et 91-217'),
(274, '19196#6250', '62-13@1958', 'circo',  '1968-01-01', '1986-11-24', 'comme de 1964 à 1968'),
(275, '11000',      '0120',       'canton', '1967-12-31', '1969-04-20', 'Crépieux-la-Pape à Montluel jusqu''au décret du 12 avril 1969'),
(275, '11000',      '6939',       'canton', '1969-04-20', '1972-01-01', 'canton de Rillieux, décret du 12 avril 1969 ; réunie à Rillieux en 1972'),
(275, '29181',      '0120',       'canton', '1967-12-31', '1969-04-20', 'Rillieux à Montluel jusqu''au décret du 12 avril 1969'),
(275, '29181',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969'),
(275, '35431',      '0134',       'canton', '1967-12-31', '1969-04-20', 'Sathonay-Village à Trévoux jusqu''au décret du 12 avril 1969'),
(275, '35431',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969'),
(275, '35434',      '0134',       'canton', '1967-12-31', '1969-04-20', 'Sathonay-Camp à Trévoux jusqu''au décret du 12 avril 1969'),
(275, '35434',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969');

-- 3. noms
DROP TABLE IF EXISTS t171_nom;
CREATE TEMP TABLE t171_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t171_nom VALUES
(271, '3353', 'Bordeaux-VIII',   '1973-09-23', '1999-01-01'),
(273, '8211', 'Moissac',         '1941-01-01', '1973-09-23'),
(273, '8211', 'Moissac-I',       '1973-09-23', '1999-01-01'),
(273, '8226', 'Moissac-II',      '1973-09-23', '1999-01-01'),
(274, '6250', 'Lens-Nord-Ouest', '1964-03-08', '1999-01-01');

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(p.unit_id) INTO n, ex FROM t171_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t171_pose p
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p171_trace) THEN
        IF (SELECT count(*) FROM t171_retire) <> 9 THEN
            RAISE EXCEPTION 'ATTENDU : 9 périodes à retirer (3 Lens #6259, 2 Moissac, 4 Rillieux), trouvé %',
                (SELECT count(*) FROM t171_retire);
        END IF;
        SELECT count(*), min(p.atom_id) INTO n, ex FROM t171_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au)
         WHERE m.membership_id NOT IN (SELECT membership_id FROM t171_retire);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées (p. ex. %)', n, ex; END IF;
        SELECT count(*), min(x.unit_id) INTO n, ex FROM t171_nom x JOIN unit_version v
            ON v.unit_id = x.unit_id AND v.periode && daterange(x.du, x.au);
        IF n > 0 THEN RAISE EXCEPTION 'NOM DÉJÀ POSÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au, NULL AS motif FROM t171_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au, motif FROM t171_pose
UNION ALL
SELECT 'nomme', NULL, unit_id, nom, du, au, NULL FROM t171_nom
ORDER BY 1 DESC, 3, 5;

\if :{?appliquer}
INSERT INTO p171_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t171_retire;
DELETE FROM membership m USING t171_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t171_pose
    RETURNING membership_id)
INSERT INTO p171_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t171_nom
    RETURNING unit_version_id)
INSERT INTO p171_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p171_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : cantons des trois villes aux jalons (attendu 1975 et 1988 : Bordeaux 8 en 1975 ; Moissac 2 ; Lens 3)'
SELECT d.jour, split_part(m.atom_id, '#', 1) AS atome, count(*) AS n,
       string_agg(m.atom_id || '→' || m.unit_id, ', ' ORDER BY m.atom_id) AS cantons
FROM   (VALUES (DATE '1970-01-01'), (DATE '1975-01-01'), (DATE '1988-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
                   AND split_part(m.atom_id, '#', 1) IN ('4923', '22691', '19196')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : Moissac-II et Rillieux aux jalons (attendu : Lizac, Montesquieu, #8226 en 1975 ; 6939 vide en 1968, 4 atomes en 1970)'
SELECT d.jour, m.unit_id, string_agg(m.atom_id, ', ' ORDER BY m.atom_id) AS atomes
FROM   (VALUES (DATE '1968-06-01'), (DATE '1970-01-01'), (DATE '1975-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour AND m.unit_id IN ('8226', '6939')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : atome sans canton de 1967 à 1992 parmi ceux touchés (attendu : aucune ligne)'
SELECT a.atom_id, d.jour
FROM   (VALUES ('11000'), ('29181'), ('35431'), ('35434'), ('19750'), ('23377'), ('22691#8211'), ('22691#8226'), ('19196#6250')) a(atom_id)
CROSS  JOIN (VALUES (DATE '1968-06-01'), (DATE '1970-01-01'), (DATE '1980-01-01'), (DATE '1990-01-01')) d(jour)
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> d.jour)
  AND  NOT (a.atom_id LIKE '22691#%' AND d.jour < DATE '1973-09-23')
  AND  NOT (a.atom_id IN ('29181', '35431', '35434') AND d.jour >= DATE '1985-03-10')
  AND  NOT (a.atom_id = '11000' AND d.jour >= DATE '1972-01-01');

\endif
