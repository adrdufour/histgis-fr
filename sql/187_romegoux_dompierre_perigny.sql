-- ============================================================================
-- histgis — 187_romegoux_dompierre_perigny.sql : Romegoux (17302) dans
--           Saint-Porchaire de 1955 à 1985 ; Dompierre-sur-Mer (17142) et
--           Périgny (17274) dans les cantons de La Rochelle de 1973 à 1985
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/187_romegoux_dompierre_perigny.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/187_romegoux_dompierre_perigny.sql
--   psql -d histgis -1 -v defaire=1 -f sql/187_romegoux_dompierre_perigny.sql
--
-- Signalé par Adrien le 12 décembre 2026 (« trou ROMEGOUX, Dompierre-sur-Mer »).
--
-- ROMEGOUX (`29529`). Dans Saint-Porchaire (1732) de 1815 à 1955 (COG de 1872
-- à 1932) et de 1985 à 2015 (COG de 1999 à 2011) ; rien de 1955 à 1968 ;
-- Saint-Savinien (1733) de 1968 au 23 septembre 1973 ; rien de 1973 à 1985.
--   - 1955-1968 : la commune manque à l'OCR du COG 1954 (ni `communes_1954`,
--     ni `non_apparies_1954`, ni `ocr_brut`) ; `137` l'a laissée
--     (`desaccord_sans_acte`, Saint-Porchaire à gauche, Saint-Savinien à
--     droite).
--   - 1968-1973 : Saint-Savinien vient du seul COG de 1968
--     (`cog1968/communes_1968_fusion.csv` l. 6384 : canton 33 à la majorité
--     de deux lectures, l'autre lisant 32 = Saint-Porchaire). Aucun acte ne
--     nomme Romegoux (`jorf_txt`, `cantons/*.csv`) : ni pour l'en faire sortir
--     de Saint-Porchaire, ni pour l'y faire revenir en 1985. Romegoux touche
--     cinq communes de Saint-Porchaire et une seule de Saint-Savinien. On lit
--     donc 32 : la commune reste à Saint-Porchaire, et la ligne de 1968 est
--     RETIRÉE (deux lignes, `415038` et `516790`, gardées dans la trace).
--   - 1973-1985 : même trou, fermé par la même lecture.
--   - Circonscription : rien de 1955 à 1958, faute de canton (`142` part du
--     canton). Liste départementale `L1701@1945`, comme avant 1955. De 1958
--     à 1986, la base porte déjà 17-03@1958, celle de Saint-Porchaire comme de
--     Saint-Savinien : rien à changer.
--
-- DOMPIERRE-SUR-MER (`12013`) ET PÉRIGNY (`26484`). Dans La Rochelle-Est
-- (1723) jusqu'au 23 septembre 1973, dans La Rochelle-VIII (1749) depuis le
-- 10 mars 1985 (décret 85-128, COG 1999), rien entre les deux. `137` les a
-- laissées (`canton_nomme_introuvable` : il cherchait « La Rochelle-VI II »,
-- coquille de l'OCR pour VIII). Deux décrets les nomment pourtant :
--   - décret n° 73-655 du 13 juillet 1973, art. 2 (JO du 17 juillet ;
--     `jorf_txt/JORF_19730717_164_col.txt`, l. 1303-1334) : Dompierre dans
--     La Rochelle-II, Périgny dans La Rochelle-IV. Les unités de ce régime
--     sont celles des fractions de La Rochelle (`cartes/coupes_ville.csv`,
--     17300-1973-A à C : « #1723 (I), #1724 (II), #1741 (III), #1742 (IV) ») :
--     Dompierre → 1724, Périgny → 1742, sur [1973-09-23, 1982-03-14).
--   - décret n° 82-26 du 15 janvier 1982, art. 1er (JO du 16 janvier ;
--     `jorf_txt/JORF_19820116_13_col.txt`, l. 1086-1094) : La Rochelle-V
--     « comprenant les communes d'Esnandes, Marsilly, Saint-Xandre,
--     Puilboreau, Dompierre-sur-Mer et Périgny ». La base y met déjà les
--     quatre premières (1744) : les deux autres → 1744 sur
--     [1982-03-14, 1985-03-10).
--   Circonscription : 17-01@1958 sur 1958-1986, déjà posée.
--
-- NON TOUCHÉ, signalé : sur [1973-09-23, 1982-03-14), la base garde pour les
-- communes rurales les cantons d'avant 1973 (Est = 1723, Ouest = 1724). Elle
-- met donc Angoulins, Aytré, Châtelaillon-Plage, Lagord et Puilboreau dans
-- 1723, qui est La Rochelle-I pour les fractions, alors que le décret 73-655
-- met Lagord et Puilboreau dans II (1724) et les trois autres dans IV (1742).
-- Ce ne sont pas des trous ; à trancher à part.
--
-- Garde : on refuse si les trous ne sont plus exactement ceux mesurés le
-- 12 décembre 2026, si la chaîne ne se ferme pas, ou si les voisines
-- nommées par le décret de 1982 ne sont pas dans 1744 au 1er janvier 1983.
--
-- Réversible : `p187_trace` (le défaire remet les deux lignes de 1968).
-- Rejouable. Après `186`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p187_trace (
    quoi text NOT NULL,              -- 'membership' (posé), 'retire'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p187_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p187_trace WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = p187_trace.cle::bigint);
TRUNCATE p187_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p187_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Ce qu'on retire : Romegoux dans Saint-Savinien, lecture 33 du COG de 1968.
DROP TABLE IF EXISTS t187_retire;
CREATE TEMP TABLE t187_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM membership
 WHERE atom_id = '29529' AND niveau = 'canton' AND unit_id = '1733'
   AND periode && daterange('1955-01-01', '1985-03-10');

-- Ce qu'on pose, et la chaîne qui doit l'encadrer (avant / après, sur la
-- base une fois le retrait fait).
DROP TABLE IF EXISTS t187_pose;
CREATE TEMP TABLE t187_pose (atom_id text, niveau text, unit_id text, du date, au date);
INSERT INTO t187_pose VALUES
-- Romegoux
('29529', 'canton', '1732',       '1955-01-01', '1968-01-01'),
('29529', 'canton', '1732',       '1968-01-01', '1973-09-23'),
('29529', 'canton', '1732',       '1973-09-23', '1985-03-10'),
('29529', 'circo',  'L1701@1945', '1955-01-01', '1958-01-01'),
-- Dompierre-sur-Mer
('12013', 'canton', '1724',       '1973-09-23', '1982-03-14'),
('12013', 'canton', '1744',       '1982-03-14', '1985-03-10'),
-- Périgny
('26484', 'canton', '1742',       '1973-09-23', '1982-03-14'),
('26484', 'canton', '1744',       '1982-03-14', '1985-03-10');

-- Les trous réels de chaque atome sur ces fenêtres, retrait compris.
DROP TABLE IF EXISTS t187_trou;
CREATE TEMP TABLE t187_trou AS
SELECT p.*, r AS periode
FROM   t187_pose p,
       unnest(datemultirange(daterange(p.du, p.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                             AND m.membership_id NOT IN (SELECT membership_id FROM t187_retire)),
                         '{}'::datemultirange)) r
WHERE  NOT isempty(r);

DO $$
DECLARE n int;
BEGIN
    -- les atomes sont bien ceux des trois communes sur toute la fenêtre
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE (c.code, c.atom_id) IN (('17302', '29529'), ('17142', '12013'), ('17274', '26484'))
       AND daterange(c.valid_from, c.valid_to) @> daterange('1955-01-01', '1985-03-10');
    IF n <> 3 THEN RAISE EXCEPTION 'ATOMES DE ROMEGOUX / DOMPIERRE / PÉRIGNY CHANGÉS : % sur 3', n; END IF;
    -- les unités existent dans le 17 et d'autres atomes les portent sur toute la fenêtre
    SELECT count(*) INTO n FROM t187_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau AND u.dep = '17')
        OR NOT coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.unit_id = p.unit_id AND m.niveau = p.niveau AND m.atom_id <> p.atom_id)
                        @> daterange(p.du, p.au), false);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU INHABITÉE SUR LA FENÊTRE : %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p187_trace) THEN
        -- le retrait est exactement Saint-Savinien sur [1968-01-01, 1973-09-23)
        IF (SELECT count(*) FROM t187_retire) <> 2
           OR (SELECT range_agg(daterange(valid_from, valid_to)) FROM t187_retire)
              <> datemultirange(daterange('1968-01-01', '1973-09-23')) THEN
            RAISE EXCEPTION 'ATTENDU : Romegoux dans 1733 sur [1968-01-01, 1973-09-23) en deux lignes (mesure du 12 décembre 2026)';
        END IF;
        -- chaque fenêtre est un trou entier
        SELECT count(*) INTO n FROM t187_trou t WHERE t.periode = daterange(t.du, t.au);
        IF n <> 8 OR (SELECT count(*) FROM t187_trou) <> 8 THEN
            RAISE EXCEPTION 'ATTENDU : 8 fenêtres vides entières (mesure du 12 décembre 2026), trouvé % sur %',
                n, (SELECT count(*) FROM t187_trou);
        END IF;
        -- la chaîne se ferme : 1732 / L1701@1945 / 1723 avant, 1732 / 17-03@1958 / 1749 après
        SELECT count(*) INTO n FROM (VALUES
            ('29529', 'canton', DATE '1955-01-01', '1732', DATE '1985-03-10', '1732'),
            ('29529', 'circo',  DATE '1955-01-01', 'L1701@1945', DATE '1958-01-01', '17-03@1958'),
            ('12013', 'canton', DATE '1973-09-23', '1723', DATE '1985-03-10', '1749'),
            ('26484', 'canton', DATE '1973-09-23', '1723', DATE '1985-03-10', '1749')) c(a, niv, du, avant, au, apres)
         WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.a AND m.niveau = c.niv
                        AND m.valid_to = c.du AND m.unit_id = c.avant)
           AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.a AND m.niveau = c.niv
                        AND m.valid_from = c.au AND m.unit_id = c.apres);
        IF n <> 4 THEN RAISE EXCEPTION 'ATTENDU : 4 chaînes fermées, trouvé %', n; END IF;
    END IF;
    -- Esnandes, Marsilly, Saint-Xandre, Puilboreau dans La Rochelle-V (1744) au 1er janvier 1983
    SELECT count(*) INTO n FROM commune_moderne c
     WHERE c.code IN ('17153', '17222', '17414', '17291')
       AND daterange(c.valid_from, c.valid_to) @> DATE '1983-01-01'
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                    AND m.unit_id = '1744' AND m.periode @> DATE '1983-01-01');
    IF n <> 4 THEN RAISE EXCEPTION 'ATTENDU : 4 voisines dans 1744 en 1983, trouvé %', n; END IF;
END $$;

\echo '=== Ce qui sera retiré'
SELECT * FROM t187_retire ORDER BY valid_from;
\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au FROM t187_trou ORDER BY atom_id, niveau, du;

\if :{?appliquer}
INSERT INTO p187_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t187_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t187_retire);
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t187_trou
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p187_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p187_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\echo ''
\echo '=== Recette : les trois communes aux jalons (attendu : rien de vide de 1945 à 2012)'
SELECT c.code, j.jour,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = c.atom_id AND niveau = 'canton' AND periode @> j.jour) AS canton,
       (SELECT string_agg(unit_id, ',') FROM membership WHERE atom_id = c.atom_id AND niveau = 'circo'  AND periode @> j.jour) AS circo
FROM   (VALUES ('17302', '29529'), ('17142', '12013'), ('17274', '26484')) c(code, atom_id),
       (VALUES (DATE '1950-01-01'), (DATE '1956-01-01'), (DATE '1960-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1983-01-01'), (DATE '1990-01-01'), (DATE '2012-01-01')) j(jour)
ORDER  BY c.code, j.jour;

\endif
