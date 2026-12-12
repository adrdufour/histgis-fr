-- ============================================================================
-- histgis — 184_aveyron_1973_articles_3_4.sql : les six communes de l'Aveyron
--           que le décret du 2 août 1973 déplace et que la base laissait sans
--           canton de 1973 à 1988
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/184_aveyron_1973_articles_3_4.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/184_aveyron_1973_articles_3_4.sql
--   psql -d histgis -1 -v defaire=1 -f sql/184_aveyron_1973_articles_3_4.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« vérifier le canton de Moyrazes en
-- 1825 », puis « à quel moment elle rejoint le canton de Sauveterre ? »).
--
-- L'ACTE. Décret n° 73-762 du 2 août 1973, JO du 4 août 1973, p. 8532-8533
-- (JORFTEXT000000858748 ; `jorf_txt/JORF_19730804_180_col.txt`, l. 2151-2215).
-- Art. 1 et 2 : Millau et Rodez coupés en deux. Art. 3 : Naucelle, Bozouls,
-- Espalion, Cassagnes-Bégonhès et Sauveterre-de-Rouergue « modifiés comme
-- suit » ; Sauveterre « prend le nom de Baraqueville-Sauveterre. Son chef-lieu
-- est transféré à Baraqueville ». Art. 4 : Camarès et Saint-Affrique modifiés.
-- Effet aux cantonales du 23 septembre 1973, comme pour les art. 1 et 2.
--
-- POURQUOI LA BASE LES LAISSAIT. `composition_jo.csv` (donc `acte_composition`)
-- n'a lu que les art. 1 et 2 : treize lignes, Millau et Rodez. Les communes que
-- les art. 3 et 4 font changer de canton avaient donc un canton à gauche
-- (l'ancien, jusqu'au 23 septembre 1973) et un autre à droite (celui du décret,
-- à partir du 25 septembre 1988), sans aucun acte lu entre les deux : `120` les
-- mettait dans `p120_reste` (`desaccord_sans_acte`), `137` dans `p137_reste`
-- (`coexistent`). Six trous, du 23 septembre 1973 au 25 septembre 1988 :
--
--   Moyrazes (12162)                Rodez              → Baraqueville-Sauveterre
--   Manhac (12137)                  Cassagnes-Bégonhès → Baraqueville-Sauveterre
--   Camboulazet (12045)             Naucelle           → Baraqueville-Sauveterre
--   Cabanès (12041)                 Sauveterre         → Naucelle
--   Gabriac (12106)                 Espalion           → Bozouls
--   Saint-Félix-de-Sorgues (12222)  Camarès            → Saint-Affrique
--
-- Le canton de droite est chaque fois celui du décret : ce fichier ne fait que
-- poser, dès l'effet du décret, ce que la base posait déjà à partir de 1988.
--
-- CE QUI EST ÉCRIT. La lecture des art. 3 et 4 tient dans `t184_decret`
-- (57 communes, sept cantons). Pour chacune, on pose son canton du décret sur
-- [1973-09-23, 1988-09-25), SEULEMENT DANS LES TROUS. La recette vérifie
-- ensuite que les 57 communes sont, au 1er janvier 1980, dans le canton du
-- décret — les 51 autres l'étaient déjà par `95`/`120`/`137`.
--
-- Garde : on refuse si un trou ne commence pas au 23 septembre 1973, ou si le
-- canton qui suit le trou n'est pas celui du décret (chaîne non fermée).
--
-- LES CIRCONSCRIPTIONS. Les six atomes n'avaient pas non plus de
-- circonscription du 23 septembre 1973 au 24 novembre 1986. Les
-- circonscriptions de l'ordonnance n° 58-945 sont faites des cantons de 1958 ;
-- un décret qui déplace une commune d'un canton à l'autre ne les touche pas.
-- C'est la règle que la base suit ailleurs : le 12 décembre 2026, des
-- communes entières qui changent de canton entre 1970 et 1980 pour un canton
-- d'une autre circonscription de 1958, 37 sur 38 gardent la leur. Chaque
-- atome garde donc sa circonscription de 1958 jusqu'au régime de 1986. Cinq
-- des six restent de toute façon dans la même (12-01 ou 12-03) ; seul Manhac
-- passe de Cassagnes-Bégonhès (12-03) à Baraqueville-Sauveterre (12-01) et
-- reste dans la 3e.
--
-- LE NOM. Le même article renomme le canton : « Ce canton prend le nom de
-- Baraqueville-Sauveterre ». `unit_version` ne portait ce nom qu'à partir de
-- 1999 (« Sauveterre » par défaut avant) ; on ajoute la version
-- [1973-09-23, 1999-01-01), comme Rodez-Est (1228) a la sienne.
--
-- Réversible : `p184_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p184_trace (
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
DELETE FROM membership m USING p184_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p184_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
TRUNCATE p184_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p184_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les art. 3 et 4, tels que le JO les donne (ordre du texte).
DROP TABLE IF EXISTS t184_decret;
CREATE TEMP TABLE t184_decret (art int, canton text, unit_id text, commune text, insee text, atom_id text);
INSERT INTO t184_decret VALUES
(3, 'Naucelle', '1222', 'Camjac', '12046', '6800'),
(3, 'Naucelle', '1222', 'Centrès', '12065', '7463'),
(3, 'Naucelle', '1222', 'Meljac', '12144', '21892'),
(3, 'Naucelle', '1222', 'Naucelle', '12169', '24608'),
(3, 'Naucelle', '1222', 'Quins', '12194', '28497'),
(3, 'Naucelle', '1222', 'Saint-Just-sur-Viaur', '12235', '32748'),
(3, 'Naucelle', '1222', 'Tauriac-de-Naucelle', '12276', '37135'),
(3, 'Naucelle', '1222', 'Cabanès', '12041', '6471'),
(3, 'Bozouls', '1203', 'Bozouls', '12033', '5531'),
(3, 'Bozouls', '1203', 'La Loubière', '12131', '20073'),
(3, 'Bozouls', '1203', 'Montrozier', '12157', '23854'),
(3, 'Bozouls', '1203', 'Rodelle', '12201', '29433'),
(3, 'Bozouls', '1203', 'Gabriac', '12106', '14958'),
(3, 'Espalion', '1212', 'Bessuéjouls', '12027', '3988'),
(3, 'Espalion', '1212', 'Castelnau-de-Mandailles', '12061', '7128'),
(3, 'Espalion', '1212', 'Le Cayrol', '12064', '7322'),
(3, 'Espalion', '1212', 'Espalion', '12096', '12994'),
(3, 'Espalion', '1212', 'Lassouts', '12124', '41441'),
(3, 'Espalion', '1212', 'Saint-Côme-d''Olt', '12216', '31015'),
(3, 'Cassagnes-Bégonhès', '1207', 'Arvieu', '12011', '2305'),
(3, 'Cassagnes-Bégonhès', '1207', 'Auriac-Lagast', '12015', '1902'),
(3, 'Cassagnes-Bégonhès', '1207', 'Calmont', '12043', '6610'),
(3, 'Cassagnes-Bégonhès', '1207', 'Cassagnes-Bégonhès', '12057', '7029'),
(3, 'Cassagnes-Bégonhès', '1207', 'Comps-la-Grand-Ville', '12073', '10051'),
(3, 'Cassagnes-Bégonhès', '1207', 'Sainte-Juliette-sur-Viaur', '12234', '31437'),
(3, 'Cassagnes-Bégonhès', '1207', 'Salmiech', '12255', '35176'),
(3, 'Baraqueville-Sauveterre', '1239', 'Baraqueville', '12056', '6914'),
(3, 'Baraqueville-Sauveterre', '1239', 'Boussac', '12032', '5405'),
(3, 'Baraqueville-Sauveterre', '1239', 'Gramond', '12113', '15924'),
(3, 'Baraqueville-Sauveterre', '1239', 'Colombiès', '12068', '9931'),
(3, 'Baraqueville-Sauveterre', '1239', 'Castanet', '12059', '7112'),
(3, 'Baraqueville-Sauveterre', '1239', 'Sauveterre-de-Rouergue', '12262', '35599'),
(3, 'Baraqueville-Sauveterre', '1239', 'Pradinas', '12189', '27876'),
(3, 'Baraqueville-Sauveterre', '1239', 'Moyrazès', '12162', '24370'),
(3, 'Baraqueville-Sauveterre', '1239', 'Manhac', '12137', '20896'),
(3, 'Baraqueville-Sauveterre', '1239', 'Camboulazet', '12045', '6661'),
(4, 'Camarès', '1204', 'Arnac-sur-Dourdou', '12009', '1286'),
(4, 'Camarès', '1204', 'Brusque', '12039', '6157'),
(4, 'Camarès', '1204', 'Camarès', '12044', '6630'),
(4, 'Camarès', '1204', 'Fayet', '12099', '13617'),
(4, 'Camarès', '1204', 'Gissac', '12109', '15564'),
(4, 'Camarès', '1204', 'Mélagues', '12143', '21875'),
(4, 'Camarès', '1204', 'Montagnol', '12147', '23068'),
(4, 'Camarès', '1204', 'Peux-et-Couffouleux', '12179', '26641'),
(4, 'Camarès', '1204', 'Sylvanès', '12274', '36358'),
(4, 'Camarès', '1204', 'Tauriac-de-Camarès', '12275', '37134'),
(4, 'Saint-Affrique', '1229', 'La Bastide-Pradines', '12022', '2860'),
(4, 'Saint-Affrique', '1229', 'Calmels-et-le-Viala', '12042', '6607'),
(4, 'Saint-Affrique', '1229', 'Roquefort-sur-Soulzon', '12203', '29627'),
(4, 'Saint-Affrique', '1229', 'Saint-Affrique', '12208', '30225'),
(4, 'Saint-Affrique', '1229', 'Saint-Izaire', '12228', '32387'),
(4, 'Saint-Affrique', '1229', 'Saint-Jean-d''Alcapiès', '12229', '32441'),
(4, 'Saint-Affrique', '1229', 'Saint-Rome-de-Cernon', '12243', '34500'),
(4, 'Saint-Affrique', '1229', 'Tournemire', '12282', '37882'),
(4, 'Saint-Affrique', '1229', 'Vabres-l''Abbaye', '12286', '38533'),
(4, 'Saint-Affrique', '1229', 'Versols-et-Lapeyre', '12292', '39581'),
(4, 'Saint-Affrique', '1229', 'Saint-Félix-de-Sorgues', '12222', '31745');

-- Les trous de canton de ces atomes dans la fenêtre du décret.
DROP TABLE IF EXISTS t184_pose;
CREATE TEMP TABLE t184_pose AS
SELECT d.atom_id, d.unit_id, d.commune, d.canton, r AS periode
FROM   t184_decret d,
       unnest(datemultirange(daterange('1973-09-23', '1988-09-25'))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = d.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int; ex text;
BEGIN
    IF (SELECT count(*) FROM t184_decret) <> 57 THEN
        RAISE EXCEPTION 'ATTENDU : 57 communes aux art. 3 et 4, trouvé %', (SELECT count(*) FROM t184_decret);
    END IF;
    -- unités : celles du département, au nom attendu
    SELECT count(*), min(d.unit_id) INTO n, ex FROM (SELECT DISTINCT unit_id FROM t184_decret) d
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = d.unit_id AND u.niveau = 'canton' AND u.dep = '12');
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE DANS LE 12 : %', ex; END IF;
    -- atomes : celui de la commune moderne en 1980
    SELECT count(*), min(d.commune) INTO n, ex FROM t184_decret d
     WHERE NOT EXISTS (SELECT 1 FROM commune_moderne c WHERE c.code = d.insee AND c.atom_id = d.atom_id
                        AND daterange(c.valid_from, c.valid_to) @> DATE '1980-01-01');
    IF n > 0 THEN RAISE EXCEPTION 'ATOME QUI N''EST PAS CELUI DE LA COMMUNE EN 1980 : % (p. ex. %)', n, ex; END IF;
    -- un trou doit commencer à l'effet du décret et se fermer sur le canton du décret
    SELECT count(*), min(p.commune) INTO n, ex FROM t184_pose p
     WHERE lower(p.periode) <> DATE '1973-09-23'
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                        AND m.valid_from = upper(p.periode) AND m.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'TROU QUI NE VA PAS DE L''EFFET AU CANTON DU DÉCRET : % (p. ex. %)', n, ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p184_trace) AND (SELECT count(*) FROM t184_pose) <> 6 THEN
        RAISE EXCEPTION 'ATTENDU : 6 trous (mesure du 12 décembre 2026), trouvé %', (SELECT count(*) FROM t184_pose);
    END IF;
END $$;

-- Circonscriptions : celle que l'atome porte la veille de l'effet, sur son
-- trou jusqu'au régime de 1986.
DROP TABLE IF EXISTS t184_circo;
CREATE TEMP TABLE t184_circo AS
SELECT d.atom_id, c.unit_id, d.commune, r AS periode
FROM   t184_decret d
JOIN   membership c ON c.atom_id = d.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1973-09-22',
       unnest(datemultirange(daterange('1973-09-23', '1986-11-24'))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = d.atom_id AND m.niveau = 'circo'),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int; ex text;
BEGIN
    -- le trou va de l'effet au régime de 1986, l'unité de 1958 vit encore
    SELECT count(*), min(p.commune) INTO n, ex FROM t184_circo p
     WHERE p.periode <> daterange('1973-09-23', '1986-11-24')
        OR NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'circo' AND u.segment_depuis = 1958)
        OR NOT (SELECT range_agg(v.periode) FROM unit_version v WHERE v.unit_id = p.unit_id) @> p.periode
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
                        AND m.valid_from = DATE '1986-11-24');
    IF n > 0 THEN RAISE EXCEPTION 'TROU DE CIRCONSCRIPTION INATTENDU : % (p. ex. %)', n, ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p184_trace) AND (SELECT count(*) FROM t184_circo) <> 6 THEN
        RAISE EXCEPTION 'ATTENDU : 6 trous de circonscription, trouvé %', (SELECT count(*) FROM t184_circo);
    END IF;
END $$;

\echo '=== Ce qui sera posé : cantons'
SELECT atom_id, commune, unit_id, canton, lower(periode) AS du, upper(periode) AS au
FROM   t184_pose ORDER BY canton, commune;
\echo '=== Ce qui sera posé : circonscriptions de 1958'
SELECT atom_id, commune, unit_id, lower(periode) AS du, upper(periode) AS au
FROM   t184_circo ORDER BY unit_id, commune;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t184_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', lower(periode), upper(periode) FROM t184_circo
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT '1239', 'Baraqueville-Sauveterre', DATE '1973-09-23', DATE '1999-01-01'
    WHERE  NOT EXISTS (SELECT 1 FROM unit_version WHERE unit_id = '1239'
                        AND periode && daterange('1973-09-23', '1999-01-01'))
    RETURNING unit_version_id, unit_id, valid_from, valid_to)
INSERT INTO p184_trace (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'unit_version', unit_version_id::text, unit_id, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p184_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : les six atomes, canton et circonscription aux jalons (attendu : rien de vide)'
SELECT d.commune, j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = d.atom_id AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = d.atom_id AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   t184_decret d,
       (VALUES (DATE '1973-01-01'), (DATE '1980-01-01'), (DATE '1987-01-01'), (DATE '1990-01-01')) j(jour)
WHERE  d.atom_id IN ('24370', '20896', '6661', '6471', '14958', '31745')
ORDER  BY d.commune, j.jour;

\echo '=== Recette : communes des art. 3 et 4 qui ne sont PAS au 1er janvier 1980 dans le canton du décret (attendu après pose : aucune)'
SELECT d.commune, d.canton,
       (SELECT string_agg(m.unit_id, ',') FROM membership m
         WHERE m.atom_id = d.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1980-01-01') AS canton_1980
FROM   t184_decret d
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = d.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = d.unit_id AND m.periode @> DATE '1980-01-01')
ORDER  BY d.canton, d.commune;

\echo '=== Recette : sept cantons au 1er janvier 1980 (attendu : 8, 5, 6, 7, 10, 10, 11 communes ; 1239 nommé Baraqueville-Sauveterre)'
SELECT s.unit_id, s.nom, s.n_atomes
FROM   snapshot(DATE '1980-01-01', 'canton') s
WHERE  s.unit_id IN (SELECT DISTINCT unit_id FROM t184_decret)
ORDER  BY s.unit_id;

\endif
