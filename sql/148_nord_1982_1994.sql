-- ============================================================================
-- histgis — 148_nord_1982_1994.sql : les six cantons du Nord créés par le
--           décret n° 82-128, du 14 mars 1982 au 20 mars 1994
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/148_nord_1982_1994.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/148_nord_1982_1994.sql
--   psql -d histgis -1 -v defaire=1 -f sql/148_nord_1982_1994.sql
--
-- LA SOURCE. Décret n° 82-128 du 4 février 1982 (JO du 5 février 1982,
-- `jorf_txt/JORF_19820205_30_col.txt`, l. 342-530), lu le 29 novembre 2026 :
--   art. 1er  Haubourdin divisé : Haubourdin (Emmerin, Loos, Santes, Wavrin,
--             Haubourdin) ; LOMME (Beaucamps-Ligny, Englos, Ennetières-en-
--             Weppes, Erquinghem-le-Sec, Escobecques, Hallennes-lez-
--             Haubourdin, Le Maisnil, Radinghem-en-Weppes, Sequedin, Lomme).
--   art. 2    Lannoy divisé : VILLENEUVE-D'ASCQ (la commune) ; Lannoy (le
--             reste, treize communes).
--   art. 3    Roubaix-Est divisé : ROUBAIX-CENTRE (une portion de Roubaix) ;
--             Roubaix-Est (Wattrelos et une portion de Roubaix).
--   art. 4    Valenciennes-Nord divisé : Valenciennes-Nord (Aubry-du-Hainaut,
--             Bellaing, Petite-Forêt, Wallers, une portion de Valenciennes) ;
--             ANZIN (Beuvrages, Bruay-sur-l'Escaut, Saint-Saulve, Anzin).
--   art. 5    Dunkerque-Est et -Ouest remplacés par quatre cantons :
--             GRANDE-SYNTHE (Grande-Synthe, Fort-Mardyck, une portion de
--             Dunkerque) ; Dunkerque-Ouest (Cappelle-la-Grande, Saint-Pol-
--             sur-Mer, une portion) ; COUDEKERQUE-BRANCHE (Coudekerque,
--             Coudekerque-Branche, une portion) ; Dunkerque-Est (Téteghem,
--             Uxem, Leffrinckoucke, Zuydcoote, Bray-Dunes, une portion).
-- Effet : cantonales du 14 mars 1982. Fin : cantonales du 20 mars 1994, où la
-- base fait déjà naître ces cantons (et coupe Villeneuve-d'Ascq en Nord et
-- Sud, décret n° 91-216).
--
-- LE TROU. La base n'avait ces six cantons qu'à partir du 1994-03-20 : de
-- 1982 à 1994, Anzin et ses trois voisines restaient à Valenciennes-Nord,
-- Lomme et ses neuf voisines à Haubourdin, Grande-Synthe et Fort-Mardyck à
-- Dunkerque-Ouest, Coudekerque et Coudekerque-Branche à Dunkerque-Est ;
-- Villeneuve-d'Ascq (`696`) n'avait aucun canton.
--
-- LE GESTE, sur [1982-03-14, 1994-03-20) :
--   (a) communes entières : le rattachement à l'ancien canton est coupé, la
--       fenêtre passe au canton neuf (unités existantes 5971-5974) ;
--   (b) fractions de ville déjà en base pour 1994 (`12297#5972`,
--       `12297#5973`, `29736#5975`) : prolongées en arrière jusqu'au
--       1982-03-14. Les fractions anciennes (`12297#5925`, `#5926`,
--       `29736#5952`) gardent leur canton ; leur étendue change, mais la
--       géométrie des fractions vient des coupes de ville, et ni Dunkerque ni
--       Roubaix n'ont encore de coupe pour 1982-1994 ;
--   (c) Villeneuve-d'Ascq d'un seul tenant : UNITÉ NEUVE
--       `C59-Villeneuve-d-Ascq` (provisoire : absente de TRF-GIS), accord
--       d'Adrien du 29 novembre 2026.
-- Les compositions restantes vérifiées contre le décret : Haubourdin (5),
-- Valenciennes-Nord (4 + fraction), Dunkerque-Ouest (2 + fraction),
-- Dunkerque-Est (5 + fraction) sont exactement celles des articles.
--
-- CIRCONSCRIPTIONS. Les communes entières gardent les leurs (rattachement
-- par atome, indépendant du canton). Pour les atomes qui gagnent un canton
-- sans avoir de circonscription, on comble seulement le vide :
--   `696` : 59-03@1958 (celle qu'il avait jusqu'en 1982) jusqu'au 1986-11-24,
--           puis 59-02@1986 (celle de ses deux fractions de 1994) ;
--   `12297#5972`, `12297#5973` : 59-11@1958 (tout Dunkerque) jusqu'au
--           1986-11-24 ; la suite est déjà en base ;
--   `29736#5975` : 59-07@1958 (Roubaix-Est, dont il est tiré) jusqu'au
--           1986-11-24. De 1986 à 2012 la base ne lui en donne aucune, avant
--           comme après ce fichier : à lire dans la loi n° 86-1197.
--
-- Réversible : `p148_trace`. Rejouable. Après `147`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p148_trace (
    quoi       text NOT NULL,  -- unit | version | membership (posé) | ancien (supprimé)
    cle        text NOT NULL,
    atom_id    text, unit_id text, niveau text, valid_from date, valid_to date,
    pose       timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- Défaire (aussi joué en tête sous `appliquer` : rejouable)
-- ---------------------------------------------------------------------------
\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p148_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p148_trace WHERE quoi = 'ancien';
DELETE FROM unit_version v USING p148_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u USING p148_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p148_trace;
\echo '=== Trace rembobinée.'
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p148_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ---------------------------------------------------------------------------
-- Ce que dit le décret, atome par atome
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t148_reaffect;
CREATE TEMP TABLE t148_reaffect (atom_id text, ancien text, neuf text, qui text);
INSERT INTO t148_reaffect VALUES
-- art. 4 : Anzin, de Valenciennes-Nord (5966)
('2099',  '5966', '5971', 'Anzin'),
('4092',  '5966', '5971', 'Beuvrages'),
('6107',  '5966', '5971', 'Bruay-sur-l''Escaut'),
('34542', '5966', '5971', 'Saint-Saulve'),
-- art. 1er : Lomme, d'Haubourdin (5928)
('3120',  '5928', '5974', 'Beaucamps-Ligny'),
('12636', '5928', '5974', 'Englos'),
('12647', '5928', '5974', 'Ennetières-en-Weppes'),
('12873', '5928', '5974', 'Erquinghem-le-Sec'),
('12940', '5928', '5974', 'Escobecques'),
('16579', '5928', '5974', 'Hallennes-lez-Haubourdin'),
('20688', '5928', '5974', 'Le Maisnil'),
('28543', '5928', '5974', 'Radinghem-en-Weppes'),
('36058', '5928', '5974', 'Sequedin'),
('19872', '5928', '5974', 'Lomme'),
-- art. 5 : Grande-Synthe, de Dunkerque-Ouest (5926)
('14403', '5926', '5973', 'Fort-Mardyck'),
('36955', '5926', '5973', 'Grande-Synthe'),
-- art. 5 : Coudekerque-Branche, de Dunkerque-Est (5925)
('10476', '5925', '5972', 'Coudekerque'),
('10477', '5925', '5972', 'Coudekerque-Branche'),
-- fractions et commune sans canton : comblées (ancien NULL)
('12297#5972', NULL, '5972', 'Dunkerque, portion de Coudekerque-Branche'),
('12297#5973', NULL, '5973', 'Dunkerque, portion de Grande-Synthe'),
('29736#5975', NULL, '5975', 'Roubaix, portion de Roubaix-Centre'),
('696',        NULL, 'C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq');

DROP TABLE IF EXISTS t148_circo;
CREATE TEMP TABLE t148_circo (atom_id text, circo text, du date, au date);
INSERT INTO t148_circo VALUES
('696',        '59-03@1958', '1982-03-14', '1986-11-24'),
('696',        '59-02@1986', '1986-11-24', '1994-03-20'),
('12297#5972', '59-11@1958', '1982-03-14', '1986-11-24'),
('12297#5973', '59-11@1958', '1982-03-14', '1986-11-24'),
('29736#5975', '59-07@1958', '1982-03-14', '1986-11-24');

\set fen 'daterange(DATE ''1982-03-14'', DATE ''1994-03-20'')'

-- Les rattachements à couper : l'ancien canton, sur la fenêtre
DROP TABLE IF EXISTS t148_coupe;
CREATE TEMP TABLE t148_coupe AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, m.periode, r.neuf
FROM   membership m
JOIN   t148_reaffect r ON r.atom_id = m.atom_id AND r.ancien = m.unit_id
WHERE  m.niveau = 'canton' AND m.periode && :fen;

-- Les morceaux à poser : hors fenêtre, l'ancien canton ; dans la fenêtre, le neuf
DROP TABLE IF EXISTS t148_pose;
CREATE TEMP TABLE t148_pose AS
SELECT c.atom_id, c.unit_id, 'canton'::text AS niveau, r AS periode, 'reste_ancien' AS motif
FROM   t148_coupe c, unnest(datemultirange(c.periode) - datemultirange(:fen)) r
UNION ALL
SELECT c.atom_id, c.neuf, 'canton', c.periode * :fen, 'canton_82_128'
FROM   t148_coupe c
UNION ALL
-- comblement : la fenêtre, moins ce que l'atome a déjà
SELECT r.atom_id, r.neuf, 'canton', x, 'comble_82_128'
FROM   t148_reaffect r,
       unnest(datemultirange(:fen)
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) x
WHERE  r.ancien IS NULL
UNION ALL
SELECT c.atom_id, c.circo, 'circo', x, 'circo_comble'
FROM   t148_circo c,
       unnest(datemultirange(daterange(c.du, c.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = c.atom_id AND m.niveau = 'circo'),
                         '{}'::datemultirange)) x;

-- ---------------------------------------------------------------------------
-- Garde-fous
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(r.atom_id) INTO n, ex FROM t148_reaffect r
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INCONNU : % (p. ex. %)', n, ex; END IF;
    -- chaque commune entière doit être à son ancien canton sur TOUTE la fenêtre
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'
                          AND m.unit_id = r.ancien
                          AND m.periode @> DATE '1982-03-14')
       AND NOT EXISTS (SELECT 1 FROM p148_trace t WHERE t.quoi = 'ancien' AND t.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'PAS À SON ANCIEN CANTON au 1982-03-14 : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM membership m
                        WHERE m.atom_id = r.atom_id AND m.niveau = 'canton'
                          AND m.unit_id = r.ancien
                          AND m.periode @> DATE '1994-03-19')
       AND NOT EXISTS (SELECT 1 FROM p148_trace t WHERE t.quoi = 'ancien' AND t.atom_id = r.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'PAS À SON ANCIEN CANTON au 1994-03-19 : % (p. ex. %)', n, ex; END IF;
    -- un comblement doit couvrir toute la fenêtre (sinon l'atome a déjà un canton)
    SELECT count(*), min(r.qui) INTO n, ex FROM t148_reaffect r
     WHERE r.ancien IS NULL
       AND (SELECT coalesce(sum(upper(p.periode) - lower(p.periode)), 0) FROM t148_pose p
             WHERE p.atom_id = r.atom_id AND p.motif = 'comble_82_128')
           <> DATE '1994-03-20' - DATE '1982-03-14';
    IF n > 0 THEN RAISE EXCEPTION 'COMBLEMENT PARTIEL (canton déjà posé) : % (p. ex. %)', n, ex; END IF;
    IF EXISTS (SELECT 1 FROM unit WHERE unit_id = 'C59-Villeneuve-d-Ascq')
       AND NOT EXISTS (SELECT 1 FROM p148_trace WHERE quoi = 'unit') THEN
        RAISE EXCEPTION 'UNITÉ C59-Villeneuve-d-Ascq DÉJÀ EN BASE hors de la trace';
    END IF;
END $$;

\echo ''
\echo '=== Ce qui sera fait'
SELECT p.niveau, p.motif, p.unit_id, coalesce(unit_nom(p.unit_id, lower(p.periode)), '(neuve)') AS nom,
       count(*) AS lignes, string_agg(p.atom_id, ' ' ORDER BY p.atom_id) AS atomes,
       min(lower(p.periode)) AS du, max(upper(p.periode)) AS au
FROM   t148_pose p
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 2, 3;
SELECT count(*) AS rattachements_coupes FROM t148_coupe;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, nom, provisoire)
VALUES ('C59-Villeneuve-d-Ascq', 'canton', '59', 'C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq', true);
INSERT INTO p148_trace (quoi, cle) VALUES ('unit', 'C59-Villeneuve-d-Ascq');
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    VALUES ('C59-Villeneuve-d-Ascq', 'Villeneuve-d''Ascq', DATE '1982-03-14', DATE '1994-03-20')
    RETURNING unit_version_id)
INSERT INTO p148_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

INSERT INTO p148_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t148_coupe;
DELETE FROM membership m USING t148_coupe c WHERE m.membership_id = c.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t148_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p148_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;
\echo ''
\echo '=== Trace'
SELECT quoi, count(*) FROM p148_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- Recette : les cantons touchés au 1er janvier 1985 (attendu : la
-- composition des articles 1er à 5)
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== Recette : cantons touchés au 1985-01-01'
SELECT m.unit_id, unit_nom(m.unit_id, DATE '1985-01-01') AS canton, count(*) AS atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) AS liste
FROM   membership m
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1985-01-01'
  AND  m.unit_id IN ('5925', '5926', '5928', '5933', '5952', '5966',
                     '5971', '5972', '5973', '5974', '5975', 'C59-Villeneuve-d-Ascq')
GROUP  BY 1 ORDER BY 2;

\endif
