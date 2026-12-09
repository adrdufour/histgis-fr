-- ============================================================================
-- histgis — 179_regimes_1973_unites.sql : les régimes de 1973 (1976 à Cergy)
--           de huit villes, unités créées ou retrouvées par la règle du 13 octobre
--
--   psql -d histgis -f sql/179_regimes_1973_unites.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/179_regimes_1973_unites.sql
--
-- ACCORD D'ADRIEN, 9 décembre 2026 : « Unités à créer ok, nomenclature ok,
-- [Val-de-Marne] ok, [Ajaccio et Bastia] ok ». La RÈGLE DU 13 OCTOBRE : un
-- canton sans unité prend l'unité du régime suivant qui hérite de la plus
-- grande part de son territoire (`docs/cantons_sans_unite_wikipedia.md`).
-- Quand elle ne désigne rien (une commune seule, ou deux héritiers égaux),
-- l'unité est créée.
--
-- PAR VILLE (entrées de `cartes/a_inscrire_en_base.md`) :
--   * Dreux (127), 73-719 : Nord-Est = 2813 (Dreux-Est en reçoit 8 communes
--     sur 10), Sud-Ouest = 2828 (Dreux-Sud). Les douze communes du Sud-Ouest,
--     posées à 2813, passent à 2828.
--   * Ajaccio (129), 73-825 : I à V = 2A01, 2A63, 2A64, 2A65, 2A66, les mêmes
--     cantons en 1982 ; codes 2A dès 1973, comme 2A55 et 2A70. Alata et
--     Villanova au IV, Appietto, Afa, Bastelicaccia au V (au lieu de 2001).
--   * Bastia (132), 73-825 art. 2 : I à V = 2B03, 2B04, 2B67, 2B68, 2B69 ;
--     Furiani au V (au lieu de 2003).
--   * Saint-Dizier (182), 73-816 : Est CRÉÉ (Nord-Est et Sud-Est de 1982 en
--     héritent à parts presque égales) avec Bettancourt-la-Ferrée, Chamouilley,
--     Chancenay, Roches-sur-Marne et une fraction de la ville.
--   * Laval (184), 73-666 (`jorf_txt/JORF_19730717_164_col.txt` l. 2629-2660)
--     et 82-34 (`JORF_19820116_13_col.txt` l. 1609-1627) : Sud-Est = 5328
--     (Laval-Est de 1982 en hérite, avec Entrammes et L'Huisserie). Entrammes
--     et L'Huisserie à 5328 de 1973 à 1985 ; Courbeveille (Nord-Ouest),
--     Montigné-le-Brillant et Nuillé-sur-Vicoin (Sud-Ouest), posées à 5317,
--     remises à leur canton du décret sur 1973-1985.
--   * Compiègne (196), 73-668 (`JORF_19730717_164_col.txt` l. 2731-2746) :
--     Sud = 6037 (Sud-Est, 80,6 km² contre 34,9) ; ses neuf communes, posées à
--     6009 ou 6014, passent à 6037.
--   * Vandœuvre-lès-Nancy (185), 73-768 (`JORF_19730804_180_col.txt` l. 3000) :
--     canton CRÉÉ (une commune seule, coupée en deux en 1998) : Vandœuvre et
--     Villers-lès-Nancy de 1973 à 1982 (Villers posée à 5420), Vandœuvre seule
--     de 1982 à 1998.
--   * Cergy (256), 76-78 art. 1er : canton de Cergy = 9539 (l'Hautil reçoit six
--     des sept communes en 1985) ; Cergy entière et les six autres, posées à
--     Pontoise (9519), y passent de 1976 à 1985.
--
-- CE QUI N'EST PAS FAIT ICI : Montauban III et IV (régime de 1973 non tracé),
-- Brest, Rennes, Saint-Maur, Argenteuil (fichiers suivants), les ancres
-- (`cartes/coupes_ville_ancres.csv`, puis `98`), les circonscriptions.
--
-- LES CRÉATIONS (deux unités, une fraction) sont dans `181`, joué AVANT `98`
-- (les ancres référencent la fraction) ; ce fichier passe en FIN de chaîne, après
-- `137` et `144` qui posent les appartenances qu'il modifie.
-- RÉVERSIBLE ET REJOUABLE : `p179_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p179_trace (
    quoi  text NOT NULL,   -- unit | atom | membership_pose | membership_change | unit_version_pose
    cle   text NOT NULL,
    ancien text,           -- membership_change : l'unité d'avant
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
DELETE FROM unit_version v USING p179_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
UPDATE membership m SET unit_id = t.ancien FROM p179_trace t
 WHERE t.quoi = 'membership_change' AND t.cle = m.membership_id::text;
DELETE FROM membership m USING p179_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
TRUNCATE p179_trace;
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p179_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t179_unit, t179_atom, t179_pose, t179_change, t179_nom;

CREATE TEMP TABLE t179_unit (unit_id text, dep text, nom text);
INSERT INTO t179_unit VALUES
  ('C52-Saint-Dizier-Est',        '52', 'Saint-Dizier-Est'),
  ('C54-Vandoeuvre-les-Nancy',    '54', 'Vandœuvre-lès-Nancy');

CREATE TEMP TABLE t179_atom (atom_id text, soeur text);
INSERT INTO t179_atom VALUES ('31223#C52-Saint-Dizier-Est', '31223#5225');

-- Appartenances nouvelles (dans des trous)
CREATE TEMP TABLE t179_pose (ville text, atom_id text, unit_id text, du date, au date);
INSERT INTO t179_pose VALUES
  ('Dreux',        '12219#2813', '2813', '1973-09-23', '1982-03-14'),
  ('Dreux',        '12219#2828', '2828', '1973-09-23', '1982-03-14'),
  ('Ajaccio',      '339#2A01',   '2A01', '1973-09-23', '1982-03-14'),
  ('Ajaccio',      '339#2A63',   '2A63', '1973-09-23', '1982-03-14'),
  ('Ajaccio',      '339#2A64',   '2A64', '1973-09-23', '1982-03-14'),
  ('Ajaccio',      '339#2A65',   '2A65', '1973-09-23', '1982-03-14'),
  ('Ajaccio',      '339#2A66',   '2A66', '1973-09-23', '1982-03-14'),
  ('Bastia',       '2849#2B03',  '2B03', '1973-09-23', '1982-03-14'),
  ('Bastia',       '2849#2B04',  '2B04', '1973-09-23', '1982-03-14'),
  ('Bastia',       '2849#2B67',  '2B67', '1973-09-23', '1982-03-14'),
  ('Bastia',       '2849#2B68',  '2B68', '1973-09-23', '1982-03-14'),
  ('Bastia',       '2849#2B69',  '2B69', '1973-09-23', '1982-03-14'),
  ('Saint-Dizier', '31223#C52-Saint-Dizier-Est', 'C52-Saint-Dizier-Est', '1973-09-23', '1982-03-14'),
  ('Saint-Dizier', '7841',       'C52-Saint-Dizier-Est', '1973-09-23', '1982-03-14'),  -- Chamouilley
  ('Laval',        '18964#5328', '5328', '1973-09-23', '1982-03-14'),
  ('Laval',        '12663',      '5328', '1973-09-23', '1985-03-10'),                  -- Entrammes
  ('Laval',        '17385',      '5328', '1973-09-23', '1985-03-10'),                  -- L'Huisserie
  ('Compiègne',    '10039#6037', '6037', '1973-09-23', '1982-03-14'),
  ('Vandœuvre',    '38822',      'C54-Vandoeuvre-les-Nancy', '1973-09-23', '1998-03-15'),
  ('Cergy',        '7488',       '9539', '1976-03-07', '1985-03-10');

-- Appartenances existantes dont l'unité change (la ligne doit exister telle quelle)
CREATE TEMP TABLE t179_change (ville text, atom_id text, ancien text, nouveau text, du date, au date);
INSERT INTO t179_change VALUES
  -- Dreux, Sud-Ouest
  ('Dreux', '430',   '2813', '2828', '1973-09-23', '1982-03-14'),   -- Allainville
  ('Dreux', '1816',  '2813', '2828', '1973-09-23', '1982-03-14'),   -- Aunay-sous-Crécy
  ('Dreux', '4733',  '2813', '2828', '1973-09-23', '1982-03-14'),   -- Boissy-en-Drouais
  ('Dreux', '10970', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Crécy-Couvé
  ('Dreux', '15038', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Garancières-en-Drouais
  ('Dreux', '15103', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Garnay
  ('Dreux', '20204', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Louvilliers-en-Drouais
  ('Dreux', '20371', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Luray
  ('Dreux', '21483', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Marville-Moutiers-Brûlé
  ('Dreux', '35495', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Saulnières
  ('Dreux', '38144', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Tréon
  ('Dreux', '39514', '2813', '2828', '1973-09-23', '1982-03-14'),   -- Vernouillet
  -- Ajaccio
  ('Ajaccio', '350',   '2001', '2A65', '1973-09-23', '1982-03-14'), -- Alata
  ('Ajaccio', '40019', '2001', '2A65', '1973-09-23', '1982-03-14'), -- Villanova
  ('Ajaccio', '1005',  '2001', '2A66', '1973-09-23', '1982-03-14'), -- Appietto
  ('Ajaccio', '138',   '2001', '2A66', '1973-09-23', '1982-03-14'), -- Afa
  ('Ajaccio', '2847',  '2001', '2A66', '1973-09-23', '1982-03-14'), -- Bastelicaccia
  -- Bastia
  ('Bastia', '14939', '2003', '2B69', '1973-09-23', '1982-03-14'),  -- Furiani
  -- Saint-Dizier
  ('Saint-Dizier', '3995',  '5225', 'C52-Saint-Dizier-Est', '1973-09-23', '1982-03-14'),  -- Bettancourt
  ('Saint-Dizier', '8050',  '5225', 'C52-Saint-Dizier-Est', '1973-09-23', '1982-03-14'),  -- Chancenay
  ('Saint-Dizier', '29392', '5225', 'C52-Saint-Dizier-Est', '1973-09-23', '1982-03-14'),  -- Roches-sur-Marne
  -- Laval
  ('Laval', '10817', '5317', '5318', '1973-09-23', '1985-03-10'),   -- Courbeveille
  ('Laval', '23527', '5317', '5329', '1973-09-23', '1985-03-10'),   -- Montigné-le-Brillant
  ('Laval', '24771', '5317', '5329', '1973-09-23', '1985-03-10'),   -- Nuillé-sur-Vicoin
  -- Compiègne, Sud
  ('Compiègne', '17805', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Jaux
  ('Compiègne', '11176', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Lacroix-Saint-Ouen
  ('Compiègne', '32428', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Saint-Jean-aux-Bois
  ('Compiègne', '34567', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Saint-Sauveur
  ('Compiègne', '39291', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Venette
  ('Compiègne', '39803', '6009', '6037', '1973-09-23', '1982-03-14'),  -- Vieux-Moulin
  ('Compiègne', '1265',  '6014', '6037', '1973-09-23', '1982-03-14'),  -- Armancourt
  ('Compiègne', '17887', '6014', '6037', '1973-09-23', '1982-03-14'),  -- Jonquières
  ('Compiègne', '22383', '6014', '6037', '1973-09-23', '1982-03-14'),  -- Le Meux
  -- Vandœuvre
  ('Vandœuvre', '40405', '5420', 'C54-Vandoeuvre-les-Nancy', '1973-09-23', '1982-03-14'),  -- Villers-lès-Nancy
  -- Cergy
  ('Cergy', '4649',  '9519', '9539', '1976-03-07', '1985-03-10'),   -- Boisemont
  ('Cergy', '10680', '9519', '9539', '1976-03-07', '1985-03-10'),   -- Courdimanche
  ('Cergy', '17958', '9519', '9539', '1976-03-07', '1985-03-10'),   -- Jouy-le-Moutier
  ('Cergy', '22017', '9519', '9539', '1976-03-07', '1985-03-10'),   -- Menucourt
  ('Cergy', '24924', '9519', '9539', '1976-03-07', '1985-03-10'),   -- Neuville-sur-Oise
  ('Cergy', '39066', '9519', '9539', '1976-03-07', '1985-03-10');   -- Vauréal

CREATE TEMP TABLE t179_nom (unit_id text, nom text, du date, au date);
INSERT INTO t179_nom VALUES
  ('2813', 'Dreux-Nord-Est',  '1973-09-23', '1982-03-14'),
  ('2828', 'Dreux-Sud-Ouest', '1973-09-23', '1982-03-14'),
  ('2A01', 'Ajaccio-I',   '1973-09-23', '1982-03-14'),
  ('2A63', 'Ajaccio-II',  '1973-09-23', '1982-03-14'),
  ('2A64', 'Ajaccio-III', '1973-09-23', '1982-03-14'),
  ('2A65', 'Ajaccio-IV',  '1973-09-23', '1982-03-14'),
  ('2A66', 'Ajaccio-V',   '1973-09-23', '1982-03-14'),
  ('2B03', 'Bastia-I',    '1973-09-23', '1982-03-14'),
  ('2B04', 'Bastia-II',   '1973-09-23', '1982-03-14'),
  ('2B67', 'Bastia-III',  '1973-09-23', '1982-03-14'),
  ('2B68', 'Bastia-IV',   '1973-09-23', '1982-03-14'),
  ('2B69', 'Bastia-V',    '1973-09-23', '1982-03-14'),
  ('5328', 'Laval-Sud-Est', '1973-09-23', '1982-03-14'),
  ('6037', 'Compiègne-Sud', '1973-09-23', '1982-03-14'),
  ('9539', 'Cergy',         '1976-03-07', '1985-03-10');

\echo '=== 1. Ce qui sera fait ==='
SELECT 'appartenances posées' quoi, count(*) FROM t179_pose
UNION ALL SELECT 'appartenances changées', count(*) FROM t179_change
UNION ALL SELECT 'noms', count(*) FROM t179_nom;

\echo '=== Garde-fous : ce qui ne passe pas (attendu : rien) ==='
-- appartenances à changer introuvables telles quelles
SELECT 'change introuvable' AS defaut, c.* FROM t179_change c
WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                   AND m.unit_id = c.ancien AND m.valid_from = c.du AND m.valid_to = c.au);
-- poses qui tomberaient sur une appartenance existante (hors trace déjà posée)
SELECT 'pose sur du plein' AS defaut, p.* FROM t179_pose p
WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
               AND m.periode && daterange(p.du, p.au)
               AND NOT EXISTS (SELECT 1 FROM p179_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text));
-- atomes et unités absents (`181` pas joué ?)
SELECT 'atome absent' AS defaut, p.* FROM t179_pose p
WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
SELECT 'unité absente' AS defaut, u.* FROM t179_unit u
WHERE NOT EXISTS (SELECT 1 FROM unit x WHERE x.unit_id = u.unit_id AND x.niveau = 'canton');
-- l'atome entier rattaché pendant que ses fractions le sont
SELECT 'entier et fraction' AS defaut, p.* FROM t179_pose p
WHERE p.atom_id LIKE '%#%' AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = split_part(p.atom_id, '#', 1)
       AND m.niveau = 'canton' AND m.periode && daterange(p.du, p.au));
-- noms déjà posés sur la période
SELECT 'nom déjà là' AS defaut, n.*, v.nom AS present FROM t179_nom n
JOIN unit_version v ON v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au)
WHERE NOT EXISTS (SELECT 1 FROM p179_trace t WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text);

\if :{?appliquer}
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM t179_unit u WHERE NOT EXISTS (SELECT 1 FROM unit x WHERE x.unit_id = u.unit_id))
  OR EXISTS (SELECT 1 FROM t179_atom a WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = a.atom_id))
  THEN RAISE EXCEPTION 'Unités ou fraction absentes : jouer 181 d''abord.'; END IF;
END $$;

WITH ch AS (
    UPDATE membership m SET unit_id = c.nouveau
    FROM t179_change c
    WHERE m.atom_id = c.atom_id AND m.niveau = 'canton' AND m.unit_id = c.ancien
      AND m.valid_from = c.du AND m.valid_to = c.au
    RETURNING m.membership_id, c.ancien)
INSERT INTO p179_trace (quoi, cle, ancien) SELECT 'membership_change', membership_id::text, ancien FROM ch;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t179_pose RETURNING membership_id)
INSERT INTO p179_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT n.unit_id, n.nom, n.du, n.au FROM t179_nom n
    WHERE NOT EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au))
    RETURNING unit_version_id)
INSERT INTO p179_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
ANALYZE membership;
\echo '=== 2. Écrit ==='
SELECT quoi, count(*) FROM p179_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== 3. Recette : fractions et communes au 1980-01-01, par ville ==='
SELECT p.ville, count(*) FILTER (WHERE m.unit_id IS NOT NULL) AS posees, count(*) AS attendues
FROM (SELECT ville, atom_id, unit_id, du FROM t179_pose
      UNION ALL SELECT ville, atom_id, nouveau, du FROM t179_change) p
LEFT JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton' AND m.unit_id = p.unit_id
                      AND m.periode @> (p.du + 1)
GROUP BY 1 ORDER BY 1;
