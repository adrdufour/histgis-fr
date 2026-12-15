-- ============================================================================
-- histgis — 185_coudoux_berre_1973_1992.sql : Coudoux (13118), resté dans le
--           canton de Berre-l'Étang de 1973 à 1992, que la base laissait sans
--           canton ni circonscription
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/185_coudoux_berre_1973_1992.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/185_coudoux_berre_1973_1992.sql
--   psql -d histgis -1 -v defaire=1 -f sql/185_coudoux_berre_1973_1992.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« il y a plein de trous dans les
-- Bouches-du-Rhône »). Mesuré sur l'export web du 8 décembre : hors Marseille
-- (trous déclarés, voir JOURNAL), le seul blanc de terre ferme est Coudoux,
-- 12 km², sur les cartes cantonales de 1973 à 1991 et les circonscriptions de
-- 1973 à 1985.
--
-- LE TROU. `N13118` (Coudoux, créée le 12 mai 1950) est dans Berre-l'Étang
-- (1306) jusqu'au 23 septembre 1973, dans Pélissanne (1351) à partir du
-- 22 mars 1992, et rien entre les deux. `120` l'a laissé dans `p120_reste`
-- (`1306` à gauche, `1351` à droite, acte de 1991 seulement), `137` dans
-- `p137_reste` (`fraction_desaccord`).
--
-- POURQUOI BERRE. Le seul décret de 1973 qui touche le département est le
-- décret n° 73-812 du 16 août 1973 (JO du 17 août ; `jorf_txt/
-- JORF_19730817_190_col.txt`, l. 922-1300) : il redécoupe Marseille et
-- Allauch (art. 1) et crée le canton de Marignane (art. 2 : Marignane,
-- Carry-le-Rouet, Châteauneuf-lès-Martigues, Gignac-la-Nerthe,
-- Ensuès-la-Redonne, Le Rove, Saint-Victoret, Sausset-les-Pins), pris sur
-- Martigues seul (art. 3). Berre n'y est pas nommé, Coudoux non plus. Ses
-- voisines de Berre — Rognac, Velaux, Ventabren, La Fare — y restent dans la
-- base sur [1973-09-23, 1992-03-22). Coudoux n'en sort que par le décret du
-- 27 février 1991 qui crée Pélissanne (`composition_legifrance.csv`,
-- JORFTEXT000000718411), effet aux cantonales du 22 mars 1992 : c'est la
-- borne que la base porte déjà.
--
-- LA CIRCONSCRIPTION. Règle de la base (voir `184`) : un changement de canton
-- ne change pas la circonscription de 1958 ; ici le canton ne change même
-- pas. Coudoux garde donc la 10e (13-10@1958), comme Berre et ses voisines,
-- jusqu'au régime de 1986, où il est déjà en 13-11@1986.
--
-- Garde : on refuse si le trou n'est plus exactement celui mesuré le
-- 12 décembre 2026, ou si la chaîne ne se ferme pas sur 1351 / 13-11@1986.
--
-- Réversible : `p185_trace`. Rejouable. Après `184`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p185_trace (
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
DELETE FROM membership m USING p185_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p185_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p185_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Ce qu'on pose, et la chaîne qui doit l'encadrer.
DROP TABLE IF EXISTS t185_pose;
CREATE TEMP TABLE t185_pose (atom_id text, niveau text, unit_id text, du date, au date,
                             avant text, apres text);
INSERT INTO t185_pose VALUES
('N13118', 'canton', '1306',       '1973-09-23', '1992-03-22', '1306',       '1351'),
('N13118', 'circo',  '13-10@1958', '1973-09-23', '1986-11-24', '13-10@1958', '13-11@1986');

-- Les trous réels de l'atome sur ces fenêtres.
DROP TABLE IF EXISTS t185_trou;
CREATE TEMP TABLE t185_trou AS
SELECT p.*, r AS periode
FROM   t185_pose p,
       unnest(datemultirange(daterange(p.du, p.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int;
BEGIN
    -- l'atome est bien celui de Coudoux sur toute la fenêtre
    IF NOT EXISTS (SELECT 1 FROM commune_moderne c WHERE c.code = '13118' AND c.atom_id = 'N13118'
                    AND daterange(c.valid_from, c.valid_to) @> daterange('1973-09-23', '1992-03-22')) THEN
        RAISE EXCEPTION 'N13118 N''EST PLUS L''ATOME DE COUDOUX SUR 1973-1992';
    END IF;
    -- les unités existent et d'autres atomes les portent sur toute la fenêtre
    -- (ni 1306 ni 13-10@1958 n'ont de `unit_version` sur 1941-1999 : le nom
    -- manque, pas l'unité)
    SELECT count(*) INTO n FROM t185_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau AND u.dep = '13')
        OR NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.unit_id = p.unit_id AND m.niveau = p.niveau AND m.atom_id <> p.atom_id)
                        @> daterange(p.du, p.au), false);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU INHABITÉE SUR LA FENÊTRE : %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p185_trace) THEN
        -- le trou est entier, et la chaîne se ferme des deux côtés
        SELECT count(*) INTO n FROM t185_trou t
         WHERE t.periode = daterange(t.du, t.au)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                        AND m.valid_to = t.du AND m.unit_id = t.avant)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                        AND m.valid_from = t.au AND m.unit_id = t.apres);
        IF n <> 2 OR (SELECT count(*) FROM t185_trou) <> 2 THEN
            RAISE EXCEPTION 'ATTENDU : 2 trous entiers encadrés par 1306/1351 et 13-10@1958/13-11@1986 (mesure du 12 décembre 2026), trouvé % sur %',
                n, (SELECT count(*) FROM t185_trou);
        END IF;
    END IF;
    -- les voisines de Berre sont bien dans 1306 au 1er janvier 1980
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE c.code IN ('13037', '13081', '13112', '13114', '13117')
       AND daterange(c.valid_from, c.valid_to) @> DATE '1980-01-01'
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = '1306' AND m.periode @> DATE '1980-01-01');
    IF n <> 5 THEN RAISE EXCEPTION 'ATTENDU : 5 voisines dans Berre-l''Étang en 1980, trouvé %', n; END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au FROM t185_trou ORDER BY niveau;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t185_trou
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p185_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p185_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : Coudoux aux jalons (attendu : rien de vide de 1955 à 2012)'
SELECT j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = 'N13118' AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = 'N13118' AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   (VALUES (DATE '1972-01-01'), (DATE '1975-01-01'), (DATE '1985-01-01'), (DATE '1988-01-01'),
               (DATE '1991-01-01'), (DATE '1993-01-01'), (DATE '2012-01-01')) j(jour)
ORDER  BY j.jour;

\endif
