-- ============================================================================
-- histgis — trous_reports.sql : les reports entre deux bouts attestés et les trous comblés par la lecture des actes
--
-- 15 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=79 -f sql/trous_reports.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 79   la composition de 1999 remonte le temps
--          (ancien 79_report_1999_arriere.sql)
--   § 81   le jalon de 1968 descend le temps
--          (ancien 81_report_1968_avant.sql)
--   § 85   rendre à `38` la fenêtre que `79` occupe
--          (ancien 85_conflit_38_79.sql)
--   § 93   les treize ans que personne n'occupait
--          (ancien 93_report_1940_1954.sql)
--   § 95   l'intervalle noir entre
--          (ancien 95_report_deux_bouts_1969_1999.sql)
--   § 97   la carte vide de 1955 à
--          (ancien 97_report_deux_bouts_1941_1967.sql)
--   § 110  poser dans les TROUS ce que les JO
--          (ancien 110_pose_lecture_jo.sql)
--   § 111  corriger les périodes que les
--          (ancien 111_corrige_transferts.sql)
--   § 120  les deux familles de trous que
--          (ancien 120_trous_par_dela_1968.sql)
--   § 121  les communes de l'Ain que la carte
--          (ancien 121_ain_cessions_trous.sql)
--   § 136  trous signalés par Adrien le
--          (ancien 136_trous_aisne_alpes_aube_aude.sql)
--   § 137  les trous que `120` a laissés, suivis
--          (ancien 137_trous_par_l_acte.sql)
--   § 157  les communes que la passe du
--          (ancien 157_trous_c54_1955_1968.sql)
--   § 166  Charleville, Saint-Aignan et
--          (ancien 166_ardennes_trous_1941.sql)
--   § 215  les circonscriptions des trous : liste du
--          département, ou circonscription unanime du canton
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'trous_reports.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (79, 81, 85, 93, 95, 97, 110, 111, 120, 121, 136, 137, 157, 166, 215).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '79' AS _e79,
       :'etape' = '81' AS _e81,
       :'etape' = '85' AS _e85,
       :'etape' = '93' AS _e93,
       :'etape' = '95' AS _e95,
       :'etape' = '97' AS _e97,
       :'etape' = '110' AS _e110,
       :'etape' = '111' AS _e111,
       :'etape' = '120' AS _e120,
       :'etape' = '121' AS _e121,
       :'etape' = '136' AS _e136,
       :'etape' = '137' AS _e137,
       :'etape' = '157' AS _e157,
       :'etape' = '166' AS _e166,
       :'etape' = '215' AS _e215,
       :'etape' = '217' AS _e217,
       :'etape' IN ('79', '81', '85', '93', '95', '97', '110', '111', '120', '121', '136', '137', '157', '166', '215', '217') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans trous_reports.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 79 — ancien 79_report_1999_arriere.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e79
-- ============================================================================
-- histgis — trous_reports.sql § 79 : la composition de 1999 remonte le temps
--
--   psql -d histgis -1 -v etape=79 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`. Tout est tracé dans `p79_trace` et le § 2 défait le
-- passage précédent : le fichier est rejouable seul.
--
-- CE QU'IL POSE, ET SUR QUELLE AUTORITÉ
-- =====================================
-- Pour chaque département, le registre des actes (`72`) dit quel est le
-- DERNIER acte antérieur à 1999. Si le registre est complet, rien n'a bougé
-- entre cet acte et 1999, et la composition du COG de 1999 — exacte, non
-- océrisée, posée par `24` — vaut sur tout l'intervalle.
--
-- Ce n'est pas une convention comme celle de `75`, c'est une INFÉRENCE : elle
-- ne suppose rien sur une date, elle suppose une ABSENCE. Et une absence se
-- vérifie, ce qui est précisément l'objet de `72`.
--
-- Ce que `78` a mesuré avant d'autoriser ce fichier :
--   * 96 départements pourvus d'un plancher, profondeur médiane 10,3 ans ;
--   * 36 557 atomes de 1999 sur 37 266 à fenêtre entièrement libre ;
--   * borne haute du taux d'erreur, sur la population du report : **2,8 %**
--     (105 cantons résolus, 3 contredits, 25 communes).
--
-- **2,8 % n'est pas une preuve.** L'échantillon est de 108 cantons jugeables,
-- il hérite du cadre du vote de `75`/`76`, et il ne se compare pas terme à
-- terme aux 89,8 % de 1954 → 1968, qui portent sur des paires de communes dans
-- toute la France. C'est ce qui autorise à poser AVEC une colonne de qualité,
-- pas à déclarer le report acquis.
--
-- LE PLANCHER EST LA DATE D'EFFET, JAMAIS LA SIGNATURE
-- ====================================================
-- L'effet est postérieur à la signature de 183 jours en moyenne, sur 96
-- départements sur 96. Sur [signature, effet) c'est encore l'ANCIENNE
-- composition qui vaut — celle que le décret défait. Y reporter l'état de 1999
-- serait faux par construction. *Une borne plus large n'est pas plus prudente.*
--
-- LE PLAFOND, ET POURQUOI LA PÉRIODE EST COUPÉE EN DEUX
-- =====================================================
-- Les actes encore SANS DÉPARTEMENT (`72` § 3 bis) ont pu toucher n'importe
-- lequel : au-dessous de la date du plus tardif, aucun report n'est sûr. Plutôt
-- que de s'y arrêter ou de l'ignorer, le fichier **coupe la période au
-- plafond** :
--
--   [plafond, 1999)   `sous_plafond = false`  aucun acte inconnu au-dessus
--   [plancher, plafond) `sous_plafond = true`  un acte inconnu a pu y tomber
--
-- Les deux moitiés sont posées, la seconde est marquée, et elle se retire
-- seule :
--
--   DELETE FROM histgis.membership m USING histgis.p79_qualite q
--    WHERE q.membership_id = m.membership_id AND q.sous_plafond;
--
-- C'est le motif de `p76_qualite` et `c68_qualite` : *on signale, on ne
-- supprime pas* — mais on rend le retrait possible en une ligne.
--
-- CE QUI N'EST PAS POSÉ, ET C'EST VOULU
-- =====================================
--   * les atomes dont la fenêtre est même partiellement occupée. `59`, `74`,
--     `75`, `76` et `77` sont mieux renseignés que le report ; là où ils ont
--     écrit, ils gardent la main. Le § 6 les compte.
--   * les départements sans aucun acte au registre — il n'y a pas de plancher,
--     donc pas de borne basse, donc rien à poser.
--
-- CE QUE PERSONNE NE VERRA
-- ========================
-- Un transfert isolé de commune qui n'a pas laissé de décret au registre. Le
-- plancher l'ignore et le report passe par-dessus en silence. Le dépôt en
-- compte 274 non datés, et le seul ordre de grandeur mesuré vient du report
-- 1940 → 1954 : 0,29 % des communes en quatorze ans (`70`, `71`).
--
-- Prérequis : `24` (couche 1999), `72` (registre + `acte_departement`),
--             `75` (`acte_effet`). À jouer APRÈS `77`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set fin_serie '1999-01-01'
\set date_1999 '1999-06-01'

\echo ''
\echo '============================================================'
\echo ' REPORT DE LA COMPOSITION DE 1999 VERS L''ARRIÈRE'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_departement') IS NULL
       OR to_regclass('histgis.acte_sans_effet') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : rejouer sql/cantons.sql § 72 (acte_departement, acte_sans_effet).';
    END IF;
    IF to_regclass('histgis.acte_effet') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 75 (acte_effet).';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> '1999-06-01'::date) THEN
        RAISE EXCEPTION 'PRÉREQUIS : la couche 1999 est absente — jouer sql/cantons.sql § 24.';
    END IF;
    -- Ajouté le 22 septembre 2026 : le § 5 écarte les pseudo-cantons de `25`
    -- par sa trace. Sans elle, l'exclusion serait muette et la convention
    -- repasserait en report.
    IF to_regclass('histgis.pseudo_canton_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 25 (pseudo_canton_trace).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 2. DÉFAIRE LE PASSAGE PRÉCÉDENT
--
-- `p79_trace` ne porte que des `membership_id` posés par ce fichier. Rien
-- d'autre n'est touché, donc rien d'autre n'est à défaire.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p79_trace (
    quoi text NOT NULL,          -- 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p79_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p79_trace;
DROP TABLE IF EXISTS p79_qualite;

-- Le témoin de la recette 10 c, pris AVANT toute écriture. Le premier jet
-- comparait à 37 266, nombre recopié de `78` § 4 — où il désigne les atomes
-- des départements POURVUS D'UN PLANCHER, pas la couche de 1999. La recette
-- criait donc au faux, sur 20 atomes qui n'étaient jamais dans le périmètre.
-- *Une recette qui compare à un nombre venu d'ailleurs mesure la mémoire de
-- celui qui l'a écrite, pas la base.*
DROP TABLE IF EXISTS p79_temoin;
CREATE TABLE p79_temoin AS
SELECT (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1999-06-01'::date) AS couche_1999,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1968-06-01'::date) AS jalon_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'canton')    AS total_canton;

-- ---------------------------------------------------------------------------
-- 3. LE PLANCHER PAR DÉPARTEMENT — la date d'effet du dernier acte
--
-- Le département vient de `acte_departement`, jamais de `acte_cantonal.dep` :
-- un acte peut en toucher deux (décret n° 96-709, Meuse → Meurthe-et-Moselle).
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p79_plancher;
CREATE TABLE p79_plancher AS
SELECT d.dep,
       count(*)                                          AS actes,
       max(e.date_effet) FILTER (
           WHERE e.date_effet < :'fin_serie'::date)       AS plancher,
       count(*) FILTER (
           WHERE NOT EXISTS (SELECT 1 FROM acte_composition c
                              WHERE c.date_acte = a.date_signature
                                AND c.dep = d.dep))       AS actes_non_depouilles
FROM   acte_departement d
JOIN   acte_cantonal a  ON a.legifrance_id = d.legifrance_id
LEFT   JOIN acte_effet e ON e.legifrance_id = a.legifrance_id
WHERE  length(d.dep) = 2
  -- un acte lu et déclaré sans effet sur l'appartenance ne borne rien
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet x
                    WHERE x.legifrance_id = a.legifrance_id)
GROUP  BY d.dep;

DELETE FROM p79_plancher WHERE plancher IS NULL;
ALTER TABLE p79_plancher ADD PRIMARY KEY (dep);

-- l'acte qui FIXE le plancher, nommé : une ligne de qualité doit pouvoir dire
-- « ce report tient parce que cet acte-là est le dernier »
ALTER TABLE p79_plancher ADD COLUMN dernier_acte text;
UPDATE p79_plancher p
   SET dernier_acte = (
       SELECT min(d.legifrance_id)
       FROM   acte_departement d
       JOIN   acte_effet e ON e.legifrance_id = d.legifrance_id
       WHERE  d.dep = p.dep AND e.date_effet = p.plancher);

\echo ''
\echo '-- 3. le plancher'
SELECT count(*)                                   AS departements,
       round(avg((:'fin_serie'::date - plancher) / 365.25), 1) AS profondeur_moyenne,
       min(plancher)                              AS le_plus_bas,
       max(plancher)                              AS le_plus_haut,
       count(*) FILTER (WHERE dernier_acte IS NULL) AS sans_acte_nomme
FROM   p79_plancher;

-- ---------------------------------------------------------------------------
-- 4. LE PLAFOND — ce que les actes encore anonymes interdisent
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p79_plafond;
CREATE TABLE p79_plafond AS
SELECT max(a.date_signature) AS plafond,
       count(*)              AS actes_anonymes
FROM   acte_cantonal a
WHERE  a.date_signature < :'fin_serie'::date
  AND  NOT EXISTS (SELECT 1 FROM acte_departement d
                    WHERE d.legifrance_id = a.legifrance_id)
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet s
                    WHERE s.legifrance_id = a.legifrance_id);

\echo ''
\echo '-- 4. le plafond des actes anonymes'
SELECT plafond, actes_anonymes,
       CASE WHEN plafond IS NULL THEN 'aucun — le report descend jusqu''au plancher'
            ELSE 'au-dessous de cette date, sous_plafond = true' END AS effet
FROM   p79_plafond;

-- ---------------------------------------------------------------------------
-- 5. CE QUI SERA POSÉ — la fenêtre doit être ENTIÈREMENT libre
--
-- On ne pose pas dans les interstices. Un atome dont la fenêtre est même
-- partiellement occupée est laissé tel quel : ce qui l'occupe (`59`, `74`,
-- `75`, `76`, `77`) est mieux renseigné que le report, et découper autour
-- fabriquerait des périodes que personne ne saurait relire.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p79_cible;
CREATE TABLE p79_cible AS
SELECT m.atom_id,
       m.unit_id,
       u.dep,
       p.plancher                          AS depuis,
       :'fin_serie'::date                  AS jusqu_a,
       p.dernier_acte,
       p.actes_non_depouilles,
       (m.atom_id LIKE '%#%')              AS fraction
FROM   membership m
JOIN   unit u          ON u.unit_id = m.unit_id AND u.niveau = 'canton'
JOIN   p79_plancher p  ON p.dep = u.dep::text
WHERE  m.niveau = 'canton'
  AND  m.periode @> :'date_1999'::date
  -- PAS les pseudo-cantons de `25` — décidé le 22 septembre 2026.
  --
  -- « La ville est un canton » n'est pas une composition attestée : c'est
  -- une convention, prise parce que la trame communale ne sait pas couper
  -- Marseille et Lyon. `25` la pose sur 1999-2012 et affirme en recette que
  -- « le trou 1941-1998 reste vide ». Ce fichier, qui ne connaissait pas les
  -- pseudo-cantons, la reportait en arrière comme n'importe quelle
  -- composition : Lyon depuis le 1985-03-10, Marseille depuis le 1992-03-22,
  -- 25 lignes, marquées dans `p79_qualite` comme un report ordinaire.
  -- Invisible sur `histgis`, où `25` n'avait jamais tourné ; vu à la
  -- première chaîne complète, par +9 rattachements dans le Rhône en 1990.
  --
  -- *Un report transporte ce qu'il trouve, et ne sait pas distinguer une
  -- composition lue d'une convention posée. C'est à la sélection de le dire.*
  AND  NOT EXISTS (SELECT 1 FROM pseudo_canton_trace t
                    WHERE t.quoi = 'unit' AND t.cle = m.unit_id);

CREATE INDEX p79_cible_idx ON p79_cible (atom_id);

DROP TABLE IF EXISTS p79_libre;
CREATE TABLE p79_libre AS
SELECT c.* FROM p79_cible c
WHERE  c.depuis < c.jusqu_a
  AND  NOT EXISTS (
       SELECT 1 FROM membership m
       WHERE  m.atom_id = c.atom_id
         AND  m.niveau  = 'canton'
         AND  m.periode && daterange(c.depuis, c.jusqu_a, '[)'));

\echo ''
\echo '-- 5. le tamis'
SELECT (SELECT count(*) FROM p79_cible) AS atomes_de_1999,
       (SELECT count(*) FROM p79_libre) AS fenetre_libre,
       (SELECT count(*) FROM p79_cible) - (SELECT count(*) FROM p79_libre)
                                        AS fenetre_occupee;

\echo ''
\echo '   qui occupe déjà ces fenêtres — ce n''est pas une perte'
SELECT coalesce(u.nom, m.unit_id) AS occupant, count(DISTINCT c.atom_id) AS atomes
FROM   p79_cible c
JOIN   membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(c.depuis, c.jusqu_a, '[)')
LEFT   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
GROUP  BY 1 ORDER BY atomes DESC LIMIT 10;

-- ---------------------------------------------------------------------------
-- 6. LA COUPURE AU PLAFOND
--
-- Une ligne devient deux quand le plancher passe sous le plafond. La moitié
-- haute ne dépend d'aucun acte inconnu ; la moitié basse est marquée et se
-- retire seule.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p79_pose;
CREATE TABLE p79_pose AS
WITH pl AS (SELECT plafond FROM p79_plafond)
-- moitié haute (ou période entière quand le plafond ne mord pas)
SELECT l.atom_id, l.unit_id, l.dep,
       greatest(l.depuis, coalesce((SELECT plafond FROM pl), l.depuis)) AS valid_from,
       l.jusqu_a                                                       AS valid_to,
       false                                                           AS sous_plafond,
       l.dernier_acte, l.actes_non_depouilles, l.fraction
FROM   p79_libre l
UNION ALL
-- moitié basse, seulement si le plafond tombe DANS la fenêtre
SELECT l.atom_id, l.unit_id, l.dep,
       l.depuis                          AS valid_from,
       (SELECT plafond FROM pl)          AS valid_to,
       true                              AS sous_plafond,
       l.dernier_acte, l.actes_non_depouilles, l.fraction
FROM   p79_libre l
WHERE  (SELECT plafond FROM pl) IS NOT NULL
  AND  (SELECT plafond FROM pl) > l.depuis
  AND  (SELECT plafond FROM pl) < l.jusqu_a;

DELETE FROM p79_pose WHERE valid_from >= valid_to;

\echo ''
\echo '-- 6. ce qui va être posé, avant écriture'
SELECT sous_plafond, count(*) AS lignes,
       count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS du, max(valid_to) AS au
FROM   p79_pose GROUP BY sous_plafond ORDER BY sous_plafond;

-- ---------------------------------------------------------------------------
-- 7. GARDE-FOUS — avant d'écrire, pas après
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p79_pose GROUP BY atom_id, valid_from HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes à la même date (p. ex. %).', n, ex;
    END IF;

    SELECT count(*), min(atom_id) INTO n, ex FROM p79_pose a
     WHERE EXISTS (SELECT 1 FROM p79_pose b
                    WHERE b.atom_id = a.atom_id
                      AND (b.valid_from, b.valid_to) <> (a.valid_from, a.valid_to)
                      AND daterange(b.valid_from, b.valid_to, '[)')
                       && daterange(a.valid_from, a.valid_to, '[)'));
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) qui se chevauchent (p. ex. %).', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p79_pose WHERE valid_to > '1999-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) débordent la fin de série.', n;
    END IF;

    SELECT count(*), min(p.atom_id) INTO n, ex FROM p79_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u
                        WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une unité absente (p. ex. %).', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 8. L'ÉCRITURE
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p79_pose
    RETURNING membership_id, atom_id, valid_from
)
INSERT INTO p79_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 8. posé'
SELECT count(*) AS rattachements FROM p79_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 9. LA QUALITÉ, LIGNE À LIGNE
--
-- Ce n'est pas de la documentation, c'est une colonne : une lecture qui ne
-- joint pas cette table prend une inférence pour un relevé.
-- ---------------------------------------------------------------------------
CREATE TABLE p79_qualite AS
SELECT m.membership_id,
       p.atom_id,
       p.unit_id,
       p.dep,
       p.sous_plafond,
       p.fraction,
       p.dernier_acte,
       (SELECT a.date_signature FROM acte_cantonal a
         WHERE a.legifrance_id = p.dernier_acte)          AS dernier_acte_date,
       p.actes_non_depouilles,
       round((p.valid_to - p.valid_from) / 365.25, 2)     AS annees_reportees
FROM   p79_pose p
JOIN   membership m ON m.atom_id    = p.atom_id
                   AND m.valid_from = p.valid_from
                   AND m.niveau     = 'canton';

ALTER TABLE p79_qualite ADD PRIMARY KEY (membership_id);
CREATE INDEX p79_qualite_dep_idx ON p79_qualite (dep, sous_plafond);

\echo ''
\echo '-- 9. la qualité du report'
SELECT sous_plafond, fraction, count(*) AS lignes,
       round(sum(annees_reportees)) AS atome_annees,
       round(avg(annees_reportees), 1) AS annees_moyennes
FROM   p79_qualite GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '   départements dont le dernier acte n''a jamais été dépouillé'
\echo '   (le plancher est juste, la composition de l''acte est inconnue —'
\echo '    ce n''est pas un défaut du report, c''est une réserve à connaître)'
SELECT count(DISTINCT dep) AS departements,
       count(*)            AS lignes
FROM   p79_qualite WHERE actes_non_depouilles > 0;

-- ---------------------------------------------------------------------------
-- 10. RECETTES — elles doivent toutes valoir zéro, ou le nombre annoncé
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10 a. un atome à deux cantons à la même date (doit valoir 0)'
SELECT count(*) AS atomes_a_deux_cantons FROM (
    SELECT m.atom_id, m.valid_from
    FROM   membership m WHERE m.niveau = 'canton'
    GROUP  BY 1, 2 HAVING count(DISTINCT m.unit_id) > 1) q;

\echo ''
\echo '-- 10 b/c. les deux couches existantes sont-elles intactes ?'
\echo '   (les écarts doivent valoir 0 — témoin pris avant l''écriture, § 2)'
SELECT t.jalon_1968                                       AS jalon_1968_avant,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1968-06-01'::date)               AS jalon_1968_apres,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1968-06-01'::date) - t.jalon_1968 AS ecart_1968,
       t.couche_1999                                      AS couche_1999_avant,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> :'date_1999'::date)               AS couche_1999_apres,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> :'date_1999'::date) - t.couche_1999 AS ecart_1999
FROM   p79_temoin t;

\echo ''
\echo '   les atomes de 1999 HORS périmètre — département sans plancher.'
\echo '   Ils expliquent l''écart entre la couche de 1999 et `p79_cible`,'
\echo '   et ils méritent d''être regardés : un département sans aucun acte'
\echo '   au registre est soit un fait, soit un trou du moissonnage.'
SELECT u.dep, count(*) AS atomes, min(m.unit_id) AS un_canton,
       coalesce(min(u.nom), '?') AS un_nom
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
WHERE  m.niveau = 'canton'
  AND  m.periode @> :'date_1999'::date
  AND  NOT EXISTS (SELECT 1 FROM p79_plancher p WHERE p.dep = u.dep::text)
GROUP  BY u.dep ORDER BY atomes DESC;

\echo ''
\echo '-- 10 d. ce que snapshot répond désormais, avant et après'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements
FROM   (VALUES ('1988-06-01'), ('1990-06-01'), ('1993-06-01'),
               ('1995-06-01'), ('1997-06-01'), ('1998-06-01')) v(d);

\echo ''
\echo '-- 10 e. toute ligne posée a-t-elle sa qualité ? (doit valoir 0)'
SELECT count(*) AS sans_qualite
FROM   p79_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p79_qualite q
                    WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '-- 10 f. aucune ligne hors de la fenêtre de son département (doit valoir 0)'
SELECT count(*) AS hors_fenetre
FROM   p79_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
JOIN   p79_plancher p ON p.dep = q.dep
WHERE  m.valid_from < p.plancher OR m.valid_to > '1999-01-01'::date;

\echo ''
\echo '-- 10 g. aucune ligne sur un pseudo-canton de 25 (doit valoir 0)'
\echo '   (Lyon et Marseille restent sans canton avant 1999 : la ville-canton'
\echo '    est une convention de 25, pas une composition à reporter)'
SELECT count(*) AS sur_pseudo_canton
FROM   p79_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
JOIN   pseudo_canton_trace t ON t.quoi = 'unit' AND t.cle = m.unit_id;

ANALYZE membership; ANALYZE p79_qualite;

\echo ''
\echo '============================================================'
\echo ' Report posé. Pour retirer la seule part risquée :'
\echo ''
\echo '   DELETE FROM histgis.membership m USING histgis.p79_qualite q'
\echo '    WHERE q.membership_id = m.membership_id AND q.sous_plafond;'
\echo ''
\echo ' Pour tout défaire : rejouer ce fichier après avoir vidé'
\echo ' p79_trace, ou lancer le DELETE du § 2.'
\echo '============================================================'
-- fin du § 79
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 81 — ancien 81_report_1968_avant.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e81
-- ============================================================================
-- histgis — trous_reports.sql § 81 : le jalon de 1968 descend le temps
--
--   psql -d histgis -1 -v etape=81 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`. Tout est tracé dans `p81_trace` et le § 2 défait le
-- passage précédent : le fichier est rejouable seul.
--
-- CE QU'IL POSE, ET SUR QUELLE AUTORITÉ
-- =====================================
-- Le jumeau de `79`, pris par l'autre bout. Pour chaque département, le
-- registre des actes (`72`) dit quel est le PREMIER acte postérieur au jalon de
-- 1968. Si le registre est complet, rien n'a bougé entre le 1er janvier 1969 et
-- la date d'effet de cet acte, et la composition lue au recensement de 1968
-- (`59`) vaut sur tout l'intervalle.
--
-- Comme `79`, c'est une INFÉRENCE et non une convention : elle ne suppose rien
-- sur une date, elle suppose une ABSENCE — et une absence se vérifie.
--
-- L'HYPOTHÈSE A ÉTÉ ÉPROUVÉE, ET C'EST NEUF
-- =========================================
-- `79` a été écrit sur une borne haute de 2,8 %, tirée d'un échantillon de 108
-- cantons hérité du vote de `75`/`76` — son propre en-tête disait « ce n'est
-- pas une preuve ». Le § 6 quinquies de `80`, joué le 30 août 2026, a fait
-- mieux, sur toute la France et sans vote :
--
--   accord 1968/1999, atomes JAMAIS NOMMÉS par un décret   94,90 %  (30 306)
--   accord 1968/1999, atomes NOMMÉS par un décret          33,49 %  ( 2 536)
--
--   test de signe apparié : 49 départements sur 49 dans le même sens,
--   zéro contre, écart médian +62,1 points. Sous l'hypothèse nulle, 2⁻⁴⁹.
--   Sur les 54 départements intégralement dépouillés : 28 sur 28, +58,3.
--
-- L'affirmation testée n'était pas la tautologie « les communes que les décrets
-- nomment ont changé de canton », mais celle, forte et réfutable, que le
-- registre porte : **en dehors de ces 2 536 atomes, RIEN n'a bougé en trente et
-- un ans.** Si le registre était incomplet, les communes déplacées par des
-- actes qu'il ignore se trouveraient chez les jamais-nommés et feraient chuter
-- leur taux. Elles n'y sont pas.
--
-- **`79` est validé par la même mesure** : les deux fichiers reposent sur
-- l'hypothèse unique qui vient d'être éprouvée.
--
-- CE QUE 94,9 % NE DIT PAS
-- ========================
-- Ce n'est pas 100 %. Les 5,1 % résiduels mêlent trois choses qu'aucune requête
-- ne sépare : l'OCR de 1968 (`59` : 79,9 % `ferme`, 3,1 % `canton_conteste`),
-- les cantons **vidés sans être nommés** par un décret — biais connu, de sens
-- connu — et d'éventuels vrais trous du registre. Repère : 94,9 % se place
-- entre les 89,80 % de 1954 → 1968 et les 99,50 % de 1940 → 1954, sur un
-- intervalle de 31 ans contre 14.
--
-- D'où le § 10 : **chaque ligne posée porte le taux mesuré de son propre
-- département**. Une ligne du 95 (78,1 %, le plus bas) et une ligne du 03
-- (98,5 %) ne valent pas la même chose, et rien dans `membership` ne le dirait.
-- `p79_qualite` n'a pas cette colonne ; elle lui manque.
--
-- LA BORNE HAUTE EST LA DATE D'EFFET, JAMAIS LA SIGNATURE
-- =======================================================
-- Sur [signature, effet) c'est encore l'ANCIENNE composition qui vaut — celle
-- que le décret défait, donc celle de 1968. Reporter jusqu'à l'effet n'est pas
-- une hypothèse : le décret lui-même dit que rien n'a changé avant cette date.
-- Mesuré ici : l'effet suit la signature de 59 jours, sur 96 départements
-- sur 96. **La même convention raccourcit la fenêtre de `79` et allonge celle
-- de `81`** — elle est juste dans les deux cas, et c'est le même fait qui la
-- fonde.
--
-- LA BORNE DES ACTES INCONNUS, ET POURQUOI ELLE EST INVERSE DE CELLE DE `79`
-- ==========================================================================
-- Un acte encore SANS DÉPARTEMENT a pu toucher n'importe lequel. Pour `79`,
-- qui remonte, la part risquée est SOUS la date de l'acte ; pour `81`, qui
-- descend, elle est AU-DESSUS :
--
--   [1969-01-01, borne)  `sous_acte_inconnu = false`  aucun acte inconnu avant
--   [borne, premier acte) `sous_acte_inconnu = true`  un acte inconnu a pu y tomber
--
-- Au 30 août 2026 il n'y a **plus aucun acte sans département** (`72` § 3 ter,
-- les huit derniers lus le 29 août) : le mécanisme est inerte. Il est conservé
-- parce qu'un acte non attribué peut reparaître, et qu'alors rien d'autre ne le
-- signalerait. La part marquée se retire seule :
--
--   DELETE FROM histgis.membership m USING histgis.p81_qualite q
--    WHERE q.membership_id = m.membership_id AND q.sous_acte_inconnu;
--
-- CE QUI N'EST PAS POSÉ, ET C'EST VOULU
-- =====================================
--   * les atomes dont la fenêtre est même partiellement occupée. `74`, `75`,
--     `76`, `77` et `79` sont mieux renseignés que le report. Au diagnostic
--     `80`, aucun ne l'était : les 32 842 fenêtres sont libres, parce que `79`
--     s'arrête au DERNIER acte et `81` au PREMIER. Le tamis reste en place.
--   * `75` (Paris) : aucun atome dans le jalon de 1968, donc rien à reporter.
--     Ce n'est pas un trou du registre — Paris ne relève pas du régime des
--     décrets de délimitation (`79` § 10 b/c).
--
-- LA LIGNE POSÉE EST DISTINCTE DE CELLE DU JALON
-- ==============================================
-- `59` pose [1968-01-01, 1969-01-01) ; `81` pose [1969-01-01, premier acte).
-- Deux lignes jointives, même `unit_id`, deux fichiers, deux autorités : un
-- recensement d'un côté, une inférence de l'autre. Les fondre ferait perdre la
-- distinction, et c'est le choix qu'a fait `79` avant celui-ci.
--
-- Prérequis : `59` (jalon 1968), `24` (couche 1999), `72` (registre +
--             `acte_departement` + `acte_sans_effet`), `75` (`acte_effet`).
--             À jouer APRÈS `79`. Le diagnostic `80` n'est pas requis.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set jalon_debut  '1968-01-01'
\set jalon_fin    '1969-01-01'
\set jalon_temoin '1968-06-01'
\set fin_serie    '1999-01-01'
\set date_1999    '1999-06-01'

\echo ''
\echo '============================================================'
\echo ' REPORT DU JALON DE 1968 VERS L''AVANT'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_departement') IS NULL
       OR to_regclass('histgis.acte_sans_effet') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : rejouer sql/cantons.sql § 72 (acte_departement, acte_sans_effet).';
    END IF;
    IF to_regclass('histgis.acte_effet') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 75 (acte_effet).';
    END IF;
    -- psql n'interpole PAS ses variables dans une chaîne dollar-quotée :
    -- les dates sont écrites en clair ici, et nulle part ailleurs.
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> '1968-06-01'::date) THEN
        RAISE EXCEPTION 'PRÉREQUIS : le jalon 1968 est absent — jouer sql/recensements.sql § 59.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> '1999-06-01'::date) THEN
        RAISE EXCEPTION 'PRÉREQUIS : la couche 1999 est absente — jouer sql/cantons.sql § 24.';
    END IF;
    -- Les §§ 2 et 11 b prennent `79` pour témoin : si ses lignes bougent
    -- pendant ce passage, il faut le voir. Un témoin absent ne se remplace pas
    -- par un zéro — il rendrait la recette muette au lieu de fausse.
    IF to_regclass('histgis.p79_trace') IS NULL
       OR to_regclass('histgis.p79_qualite') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/trous_reports.sql § 79 AVANT celui-ci (p79_trace, p79_qualite).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 2. DÉFAIRE LE PASSAGE PRÉCÉDENT
--
-- `p81_trace` ne porte que des `membership_id` posés par ce fichier. Rien
-- d'autre n'est touché, donc rien d'autre n'est à défaire.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p81_trace (
    quoi text NOT NULL,          -- 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p81_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p81_trace;
DROP TABLE IF EXISTS p81_qualite;

-- Les témoins, pris AVANT toute écriture. `79` a payé de trois erreurs le fait
-- de comparer à des nombres venus d'ailleurs : *une recette qui compare à un
-- nombre recopié mesure la mémoire de celui qui l'a écrite, pas la base.*
DROP TABLE IF EXISTS p81_temoin;
CREATE TABLE p81_temoin AS
SELECT (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1968-06-01'::date) AS jalon_1968,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1999-06-01'::date) AS couche_1999,
       (SELECT count(*) FROM membership WHERE niveau = 'canton')    AS total_canton,
       coalesce((SELECT count(*) FROM p79_trace
                  WHERE quoi = 'membership'), 0)                    AS lignes_de_79;

-- ---------------------------------------------------------------------------
-- 3. LA BORNE HAUTE PAR DÉPARTEMENT — la date d'effet du PREMIER acte
--
-- Le département vient de `acte_departement`, jamais de `acte_cantonal.dep` :
-- un acte peut en toucher deux (décret n° 96-709, Meuse → Meurthe-et-Moselle).
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p81_borne;
CREATE TABLE p81_borne AS
SELECT d.dep,
       count(*)                                          AS actes,
       min(e.date_effet) FILTER (
           WHERE e.date_effet >= :'jalon_fin'::date
             AND e.date_effet <  :'fin_serie'::date)      AS borne,
       count(*) FILTER (
           WHERE e.date_effet >= :'jalon_fin'::date
             AND e.date_effet <  :'fin_serie'::date
             AND NOT EXISTS (SELECT 1 FROM acte_composition c
                              WHERE c.date_acte = a.date_signature
                                AND c.dep = d.dep))       AS actes_non_depouilles,
       -- un acte prenant effet DANS l'année du jalon défait la composition que
       -- `59` a posée, à l'intérieur même de sa fenêtre : le point de départ du
       -- report n'est alors pas sûr. Le § 7 refuse ces départements.
       count(*) FILTER (
           WHERE e.date_effet >= :'jalon_debut'::date
             AND e.date_effet <  :'jalon_fin'::date)      AS actes_dans_le_jalon,
       -- le DERNIER acte : c'est le plancher de `79`. Rangé ici pour que la
       -- recette 11 g mesure la jonction sans dépendre des tables de `79`.
       max(e.date_effet) FILTER (
           WHERE e.date_effet < :'fin_serie'::date)       AS plancher_de_79
FROM   acte_departement d
JOIN   acte_cantonal a  ON a.legifrance_id = d.legifrance_id
LEFT   JOIN acte_effet e ON e.legifrance_id = a.legifrance_id
WHERE  length(d.dep) = 2
  -- un acte lu et déclaré sans effet sur l'appartenance ne borne rien
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet x
                    WHERE x.legifrance_id = a.legifrance_id)
GROUP  BY d.dep;

-- Un département SANS acte postérieur au jalon a un report ouvert jusqu'à la
-- fin de série. Ce n'est pas une absence de borne, c'est la borne maximale.
UPDATE p81_borne SET borne = :'fin_serie'::date WHERE borne IS NULL;
ALTER TABLE p81_borne ADD PRIMARY KEY (dep);

-- l'acte qui FIXE la borne, nommé : une ligne de qualité doit pouvoir dire
-- « ce report tient parce que cet acte-là est le premier »
ALTER TABLE p81_borne ADD COLUMN premier_acte text;
UPDATE p81_borne p
   SET premier_acte = (
       SELECT min(d.legifrance_id)
       FROM   acte_departement d
       JOIN   acte_effet e ON e.legifrance_id = d.legifrance_id
       WHERE  d.dep = p.dep AND e.date_effet = p.borne);

\echo ''
\echo '-- 3. la borne haute'
SELECT count(*)                                            AS departements,
       round(avg((borne - :'jalon_fin'::date) / 365.25), 1) AS profondeur_moyenne,
       min(borne)                                          AS la_plus_basse,
       max(borne)                                          AS la_plus_haute,
       count(*) FILTER (WHERE premier_acte IS NULL)        AS sans_acte_nomme,
       count(*) FILTER (WHERE actes_dans_le_jalon > 0)     AS acte_dans_le_jalon
FROM   p81_borne;

-- ---------------------------------------------------------------------------
-- 4. LA BORNE DES ACTES INCONNUS — inverse de celle de `79`
--
-- On prend la date d'EFFET la plus BASSE, faute de quoi on affirmerait que
-- rien n'a bougé après qu'un acte inconnu a pu agir. `coalesce` sur la
-- signature quand l'effet manque : plus tôt, donc plus prudent pour une borne
-- de ce sens.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p81_inconnu;
CREATE TABLE p81_inconnu AS
SELECT min(coalesce(e.date_effet, a.date_signature)) FILTER (
         WHERE coalesce(e.date_effet, a.date_signature) >= :'jalon_fin'::date) AS borne,
       count(*)                                                               AS actes_anonymes
FROM   acte_cantonal a
LEFT   JOIN acte_effet e ON e.legifrance_id = a.legifrance_id
WHERE  NOT EXISTS (SELECT 1 FROM acte_departement d
                    WHERE d.legifrance_id = a.legifrance_id)
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet s
                    WHERE s.legifrance_id = a.legifrance_id);

\echo ''
\echo '-- 4. la borne des actes sans département'
SELECT borne, actes_anonymes,
       CASE WHEN borne IS NULL THEN 'aucun — le report monte jusqu''au premier acte'
            ELSE 'au-DESSUS de cette date, sous_acte_inconnu = true' END AS effet
FROM   p81_inconnu;

\echo ''
\echo '   Attendu depuis le 29 août 2026 : zéro acte, borne NULL. Le mécanisme'
\echo '   est inerte et conservé — un acte non attribué peut reparaître, et'
\echo '   alors rien d''autre ne le signalerait.'

-- ---------------------------------------------------------------------------
-- 5. LE TAUX MESURÉ PAR DÉPARTEMENT — ce que `p79_qualite` n'a pas
--
-- Reprise du § 6 quinquies de `80`, recalculée ici pour que le fichier ne
-- dépende pas de tables jetables. Elle nourrit la colonne de qualité : chaque
-- ligne posée porte le taux d'accord 1968/1999 des atomes de son département
-- QUE LE REGISTRE DIT INTACTS. C'est la mesure directe de ce que le report
-- affirme, département par département.
--
-- Le biais est connu et de sens connu : un décret nomme les cantons qu'il crée
-- ou modifie, jamais ceux qu'il vide, donc des atomes réellement déplacés sont
-- comptés « jamais nommés » et font BAISSER le taux. Un taux élevé est donc
-- acquis malgré le biais ; un taux bas peut n'être que lui.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p81_nomme;
CREATE TABLE p81_nomme AS
SELECT DISTINCT c.atome AS atom_id
FROM   acte_composition c
WHERE  c.atome IS NOT NULL
  AND  c.date_acte >= :'jalon_debut'::date
  AND  c.date_acte <  :'fin_serie'::date;

ALTER TABLE p81_nomme ADD PRIMARY KEY (atom_id);

DROP TABLE IF EXISTS p81_accord;
CREATE TABLE p81_accord AS
WITH j AS (
    SELECT m.atom_id,
           u.dep::text AS dep,
           m.unit_id   AS unit_1968,
           (SELECT n.unit_id FROM membership n
             WHERE n.atom_id = m.atom_id
               AND n.niveau  = 'canton'
               AND n.periode @> :'date_1999'::date
             LIMIT 1)  AS unit_1999
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
    WHERE  m.niveau = 'canton'
      AND  m.periode @> :'jalon_temoin'::date)
SELECT j.dep,
       count(*) FILTER (WHERE n.atom_id IS NULL)                  AS atomes_jamais_nommes,
       round(100.0 * count(*) FILTER (WHERE n.atom_id IS NULL
                                        AND j.unit_1999 = j.unit_1968)
             / nullif(count(*) FILTER (WHERE n.atom_id IS NULL
                                        AND j.unit_1999 IS NOT NULL), 0), 1)
                                                                  AS pct_jamais_nommes
FROM   j LEFT JOIN p81_nomme n ON n.atom_id = j.atom_id
GROUP  BY j.dep;

ALTER TABLE p81_accord ADD PRIMARY KEY (dep);

\echo ''
\echo '-- 5. le taux mesuré, répartition'
SELECT CASE WHEN pct_jamais_nommes IS NULL THEN 'non mesurable'
            WHEN pct_jamais_nommes >= 95   THEN '95 % et plus'
            WHEN pct_jamais_nommes >= 90   THEN '90 à 95 %'
            WHEN pct_jamais_nommes >= 85   THEN '85 à 90 %'
            ELSE                                'moins de 85 % — À REGARDER'
       END                                  AS tranche,
       count(*)                             AS departements,
       string_agg(dep, ' ' ORDER BY dep) FILTER (
           WHERE pct_jamais_nommes < 85)    AS lesquels
FROM   p81_accord GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 6. CE QUI SERA POSÉ — la fenêtre doit être ENTIÈREMENT libre
--
-- On ne pose pas dans les interstices : découper autour d'un occupant
-- fabriquerait des périodes que personne ne saurait relire. Au diagnostic `80`
-- les 32 842 fenêtres étaient libres — `79` s'arrête au dernier acte, `81`
-- monte au premier, les deux ne se rencontrent jamais à l'intérieur.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p81_cible;
CREATE TABLE p81_cible AS
SELECT m.atom_id,
       m.unit_id,
       u.dep::text                         AS dep,
       :'jalon_fin'::date                  AS depuis,
       b.borne                             AS jusqu_a,
       b.premier_acte,
       b.actes_non_depouilles,
       b.actes_dans_le_jalon,
       (m.atom_id LIKE '%#%')              AS fraction,
       (n.atom_id IS NOT NULL)             AS atome_nomme,
       a.pct_jamais_nommes,
       a.atomes_jamais_nommes
FROM   membership m
JOIN   unit u       ON u.unit_id = m.unit_id AND u.niveau = 'canton'
JOIN   p81_borne b  ON b.dep = u.dep::text
LEFT   JOIN p81_accord a ON a.dep = u.dep::text
LEFT   JOIN p81_nomme  n ON n.atom_id = m.atom_id
WHERE  m.niveau = 'canton'
  AND  m.periode @> :'jalon_temoin'::date;

CREATE INDEX p81_cible_idx ON p81_cible (atom_id);

DROP TABLE IF EXISTS p81_libre;
CREATE TABLE p81_libre AS
SELECT c.* FROM p81_cible c
WHERE  c.depuis < c.jusqu_a
  -- un acte a pris effet dans l'année même du jalon : le point de départ
  -- n'est pas sûr, on ne pose pas. Zéro cas au 30 août 2026.
  AND  c.actes_dans_le_jalon = 0
  AND  NOT EXISTS (
       SELECT 1 FROM membership m
       WHERE  m.atom_id = c.atom_id
         AND  m.niveau  = 'canton'
         AND  m.periode && daterange(c.depuis, c.jusqu_a, '[)'));

\echo ''
\echo '-- 6. le tamis'
SELECT (SELECT count(*) FROM p81_cible) AS atomes_de_1968,
       (SELECT count(*) FROM p81_libre) AS fenetre_libre,
       (SELECT count(*) FROM p81_cible) - (SELECT count(*) FROM p81_libre)
                                        AS ecartes;

\echo ''
\echo '   qui occupe déjà ces fenêtres — ce n''est pas une perte'
SELECT coalesce(u.nom, m.unit_id) AS occupant, count(DISTINCT c.atom_id) AS atomes
FROM   p81_cible c
JOIN   membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(c.depuis, c.jusqu_a, '[)')
LEFT   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
GROUP  BY 1 ORDER BY atomes DESC LIMIT 10;

-- ---------------------------------------------------------------------------
-- 7. LA COUPURE À LA BORNE DES ACTES INCONNUS
--
-- Une ligne devient deux quand la borne tombe DANS la fenêtre. La moitié
-- BASSE — la plus proche du jalon — ne dépend d'aucun acte inconnu ; la moitié
-- haute est marquée et se retire seule. C'est l'inverse exact de `79` § 6, et
-- pour la même raison exactement.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p81_pose;
CREATE TABLE p81_pose AS
-- moitié basse (ou période entière quand la borne ne mord pas)
SELECT l.atom_id, l.unit_id, l.dep,
       l.depuis                                                        AS valid_from,
       least(l.jusqu_a, coalesce((SELECT borne FROM p81_inconnu),
                                 l.jusqu_a))                           AS valid_to,
       false                                                           AS sous_acte_inconnu,
       l.premier_acte, l.actes_non_depouilles, l.fraction,
       l.atome_nomme, l.pct_jamais_nommes, l.atomes_jamais_nommes
FROM   p81_libre l
UNION ALL
-- moitié haute, seulement si la borne tombe DANS la fenêtre
SELECT l.atom_id, l.unit_id, l.dep,
       (SELECT borne FROM p81_inconnu)   AS valid_from,
       l.jusqu_a                         AS valid_to,
       true                              AS sous_acte_inconnu,
       l.premier_acte, l.actes_non_depouilles, l.fraction,
       l.atome_nomme, l.pct_jamais_nommes, l.atomes_jamais_nommes
FROM   p81_libre l
WHERE  (SELECT borne FROM p81_inconnu) IS NOT NULL
  AND  (SELECT borne FROM p81_inconnu) > l.depuis
  AND  (SELECT borne FROM p81_inconnu) < l.jusqu_a;

DELETE FROM p81_pose WHERE valid_from >= valid_to;

\echo ''
\echo '-- 7. ce qui va être posé, avant écriture'
SELECT sous_acte_inconnu, count(*) AS lignes,
       count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS du, max(valid_to) AS au
FROM   p81_pose GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 8. GARDE-FOUS — avant d'écrire, pas après
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p81_pose GROUP BY atom_id, valid_from HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes à la même date (p. ex. %).', n, ex;
    END IF;

    SELECT count(*), min(atom_id) INTO n, ex FROM p81_pose a
     WHERE EXISTS (SELECT 1 FROM p81_pose b
                    WHERE b.atom_id = a.atom_id
                      AND (b.valid_from, b.valid_to) <> (a.valid_from, a.valid_to)
                      AND daterange(b.valid_from, b.valid_to, '[)')
                       && daterange(a.valid_from, a.valid_to, '[)'));
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) qui se chevauchent (p. ex. %).', n, ex;
    END IF;

    -- ne jamais mordre sur le jalon : `59` tient [1968-01-01, 1969-01-01)
    SELECT count(*) INTO n FROM p81_pose WHERE valid_from < '1969-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) empiètent sur l''année du jalon.', n;
    END IF;

    SELECT count(*) INTO n FROM p81_pose WHERE valid_to > '1999-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) débordent la fin de série.', n;
    END IF;

    SELECT count(*), min(p.atom_id) INTO n, ex FROM p81_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u
                        WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une unité absente (p. ex. %).', n, ex;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 9. L'ÉCRITURE
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p81_pose
    RETURNING membership_id, atom_id, valid_from
)
INSERT INTO p81_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 9. posé'
SELECT count(*) AS rattachements FROM p81_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 10. LA QUALITÉ, LIGNE À LIGNE
--
-- Ce n'est pas de la documentation, c'est une colonne : une lecture qui ne
-- joint pas cette table prend une inférence pour un relevé.
--
-- `pct_jamais_nommes` est la nouveauté, et elle manque à `p79_qualite` :
-- **le taux mesuré du département où la ligne est posée**. Une ligne du 95
-- (78,1 %) et une ligne du 03 (98,5 %) ne valent pas la même chose.
--
-- ET SON DÉNOMINATEUR VOYAGE AVEC LUI — `atomes_jamais_nommes`. Le banc du
-- 30 août l'a imposé : un département où trois atomes seulement sont
-- jamais-nommés y affichait un taux de 66,7 %, aussi précis d'apparence que
-- les 94,9 % nationaux et sans aucune valeur. `80` § 6 sexies s'en gardait par
-- un seuil de 20 ; ici on ne seuille pas, on JOINT le compte, parce qu'un
-- seuil décide à la place du lecteur et qu'un dénominateur le laisse décider.
-- ***Un taux sans son dénominateur est une opinion présentée comme une
-- mesure*** — c'est la quatrième fois que ce dépôt le paie (villes à découper
-- 270/369/119, vote de `75` à 333 %, § 6 de `80`).
-- ---------------------------------------------------------------------------
CREATE TABLE p81_qualite AS
SELECT m.membership_id,
       p.atom_id,
       p.unit_id,
       p.dep,
       p.sous_acte_inconnu,
       p.fraction,
       p.atome_nomme,
       p.pct_jamais_nommes,
       p.atomes_jamais_nommes,
       p.premier_acte,
       (SELECT a.date_signature FROM acte_cantonal a
         WHERE a.legifrance_id = p.premier_acte)          AS premier_acte_date,
       p.actes_non_depouilles,
       round((p.valid_to - p.valid_from) / 365.25, 2)     AS annees_reportees
FROM   p81_pose p
JOIN   membership m ON m.atom_id    = p.atom_id
                   AND m.valid_from = p.valid_from
                   AND m.niveau     = 'canton';

ALTER TABLE p81_qualite ADD PRIMARY KEY (membership_id);
CREATE INDEX p81_qualite_dep_idx ON p81_qualite (dep, sous_acte_inconnu);
CREATE INDEX p81_qualite_pct_idx ON p81_qualite (pct_jamais_nommes);

\echo ''
\echo '-- 10. la qualité du report'
SELECT sous_acte_inconnu, fraction, count(*) AS lignes,
       round(sum(annees_reportees))    AS atome_annees,
       round(avg(annees_reportees), 1) AS annees_moyennes
FROM   p81_qualite GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '-- 10 bis. la couverture par tranche de fiabilité mesurée'
SELECT CASE WHEN pct_jamais_nommes IS NULL     THEN 'non mesurable'
            WHEN atomes_jamais_nommes < 20     THEN 'trop peu d''atomes pour un taux'
            WHEN pct_jamais_nommes >= 95       THEN '95 % et plus'
            WHEN pct_jamais_nommes >= 90       THEN '90 à 95 %'
            WHEN pct_jamais_nommes >= 85       THEN '85 à 90 %'
            ELSE                                    'moins de 85 % — À REGARDER'
       END                              AS fiabilite,
       count(*)                         AS lignes,
       round(sum(annees_reportees))     AS atome_annees
FROM   p81_qualite GROUP BY 1 ORDER BY 1;

\echo ''
\echo '   Pour ne garder que le report le mieux étayé :'
\echo '     ... JOIN p81_qualite q USING (membership_id)'
\echo '      WHERE q.pct_jamais_nommes >= 90 AND q.atomes_jamais_nommes >= 20'
\echo ''
\echo '   Le second terme n''est pas décoratif : sans lui on retient des'
\echo '   départements dont le taux se calcule sur trois communes.'

\echo ''
\echo '   départements dont le premier acte n''a jamais été dépouillé'
\echo '   (la borne est juste, la composition de l''acte est inconnue — ce'
\echo '    n''est pas un défaut du report, c''est une réserve à connaître)'
SELECT count(DISTINCT dep) AS departements, count(*) AS lignes
FROM   p81_qualite WHERE actes_non_depouilles > 0;

-- ---------------------------------------------------------------------------
-- 11. RECETTES — elles doivent toutes valoir zéro, ou le nombre annoncé
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 11 a. un atome à deux cantons à la même date (doit valoir 0)'
SELECT count(*) AS atomes_a_deux_cantons FROM (
    SELECT m.atom_id, m.valid_from
    FROM   membership m WHERE m.niveau = 'canton'
    GROUP  BY 1, 2 HAVING count(DISTINCT m.unit_id) > 1) q;

\echo ''
\echo '-- 11 b. les trois couches existantes sont-elles intactes ?'
\echo '   (les écarts doivent valoir 0 — témoins pris avant l''écriture, § 2)'
SELECT t.jalon_1968                                        AS jalon_1968_avant,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1968-06-01'::date) - t.jalon_1968 AS ecart_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1999-06-01'::date) - t.couche_1999 AS ecart_1999,
       coalesce((SELECT count(*) FROM p79_trace
                  WHERE quoi = 'membership'), 0) - t.lignes_de_79 AS ecart_79
FROM   p81_temoin t;

\echo ''
\echo '-- 11 c. aucune ligne ne mord sur le jalon ni ne le déborde (doit valoir 0)'
SELECT count(*) AS hors_bornes
FROM   p81_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
WHERE  m.valid_from < :'jalon_fin'::date
   OR  m.valid_to   > :'fin_serie'::date;

\echo ''
\echo '-- 11 d. aucune ligne au-delà de la borne de son département (doit valoir 0)'
SELECT count(*) AS au_dela_de_la_borne
FROM   p81_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
JOIN   p81_borne  b ON b.dep = q.dep
WHERE  m.valid_to > b.borne;

\echo ''
\echo '-- 11 e. toute ligne posée a-t-elle sa qualité ? (doit valoir 0)'
SELECT count(*) AS sans_qualite
FROM   p81_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p81_qualite q
                    WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '-- 11 f. ce que snapshot répond désormais'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements
FROM   (VALUES ('1969-06-01'), ('1970-06-01'), ('1972-06-01'), ('1974-06-01'),
               ('1976-06-01'), ('1980-06-01'), ('1985-06-01'),
               ('1990-06-01')) v(d);

\echo ''
\echo '   1969 doit passer de ZÉRO à plusieurs dizaines de milliers.'
\echo ''
\echo '   1974 DOIT BOUGER, ET C''EST NORMAL. Cette ligne portait jusqu''au'
\echo '   6 septembre 2026 l''attendu inverse — « 1974 et au-delà ne doit PAS'
\echo '   bouger : la borne de la plupart des départements est la salve du'
\echo '   23 septembre 1973 ». Le premier passage réel l''a démenti : le § 3'
\echo '   rend une profondeur MOYENNE de 6,3 ans depuis 1969, donc 1975, et une'
\echo '   borne la plus haute au 1985-03-10. « La plupart » était une supposition'
\echo '   écrite avant que la borne soit mesurée.'
\echo ''
\echo '   CE QUI PROTÈGE VRAIMENT N''EST PAS CETTE LIGNE, ce sont les § 6'
\echo '   (aucune fenêtre même partiellement occupée), 11 a, 11 b et 11 d. Un'
\echo '   report qui déborderait sur une couche existante y serait vu ; un'
\echo '   report qui couvre plus d''années que prévu ne se voit qu''ici, et ce'
\echo '   n''est pas un défaut.'
\echo ''
\echo '   *Une recette qui annonce un nombre supposé apprend à ignorer ses'
\echo '    propres alarmes.* Les dates ci-dessus ne servent qu''à LIRE la'
\echo '   couverture ; le refus est ailleurs.'

\echo ''
\echo '-- 11 g. la jonction avec `79` — départements couverts de 1969 à 1999'
\echo '   (la borne de `81` rejoint ou dépasse le plancher de `79` : entre les'
\echo '    deux, plus aucun intervalle sans composition)'
SELECT CASE WHEN b.plancher_de_79 IS NULL
              OR b.borne >= b.plancher_de_79
            THEN 'couvert de bout en bout'
            ELSE 'intervalle noir résiduel' END          AS situation,
       count(*)                                          AS departements,
       round(sum(CASE WHEN b.plancher_de_79 > b.borne
                      THEN (b.plancher_de_79 - b.borne) / 365.25
                      ELSE 0 END))                       AS dep_annees_noires
FROM   p81_borne b
WHERE  EXISTS (SELECT 1 FROM p81_qualite q WHERE q.dep = b.dep)
GROUP  BY 1 ORDER BY 2 DESC;

ANALYZE membership; ANALYZE p81_qualite;

\echo ''
\echo '============================================================'
\echo ' Report posé. Pour retirer la part dépendant d''un acte inconnu :'
\echo ''
\echo '   DELETE FROM histgis.membership m USING histgis.p81_qualite q'
\echo '    WHERE q.membership_id = m.membership_id AND q.sous_acte_inconnu;'
\echo ''
\echo ' Pour tout défaire : rejouer ce fichier, ou lancer le DELETE du § 2.'
\echo '============================================================'
-- fin du § 81
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 85 — ancien 85_conflit_38_79.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e85
-- ============================================================================
-- histgis — trous_reports.sql § 85 : rendre à `38` la fenêtre que `79` occupe
--
--     psql -d histgis -v etape=85 -f sql/trous_reports.sql                 # INSTRUIT
--     psql -d histgis -v appliquer=1 -v etape=85 -f sql/trous_reports.sql  # et corrige
--     psql -d histgis -v defaire=1   -v etape=85 -f sql/trous_reports.sql  # défait
--
-- SANS `-v appliquer=1`, CE FICHIER NE MODIFIE RIEN.
--
-- ============================================================================
-- CE QUE LE PREMIER PASSAGE A TROUVÉ, LE 5 SEPTEMBRE 2026
-- ============================================================================
-- La première version de ce fichier tenait le refus de `38` pour un conflit de
-- bornes unique, portant sur six atomes. **Elle a refusé au premier essai, et
-- elle avait raison de refuser : les six atomes ne sont pas un problème mais
-- deux, et ils n'appellent pas le même geste.** Mesuré :
--
--   atome                     occupant                          canton  accord
--   ------------------------  --------------------------------  ------  ------
--   5260#0105 fraction        79  [1998-03-15, 1999-01-01)       0105    OUI
--   5260#0137 fraction        79  [1998-03-15, 1999-01-01)       0137    OUI
--   5260#0138 fraction        79  [1998-03-15, 1999-01-01)       0138    OUI
--   23054 Montagnat           75  [1985-03-10, 1992-03-22)       0139    non
--                             79  [1998-03-15, 1999-01-01)       0139    non
--   32737 Saint-Just          75  [1985-03-10, 1992-03-22)       0139    non
--                             79  [1998-03-15, 1999-01-01)       0139    non
--   31125 Saint-Denis-l.-B.   75  [1985-03-10, 1992-03-22)       0143    non
--                             79  [1998-03-15, 1999-01-01)       0143    non
--
-- (Le décret veut 0105 Bourg-Est pour Montagnat et Saint-Just, 0138 Bourg-Sud
-- pour Saint-Denis. La base dit 0139 Péronnas et 0143 Viriat — c'est-à-dire
-- les deux successeurs de **Bourg-Couronne**, le quatrième canton du décret,
-- celui qui n'a pas d'`unit_id`.)
--
-- ---------------------------------------------------------------------------
-- LES TROIS FRACTIONS : conflit de bornes, et rien d'autre.
-- ---------------------------------------------------------------------------
-- Un seul occupant, `79`, sur dix mois, et il désigne le MÊME canton que le
-- décret. Les deux sources disent la même chose sans la faire commencer à la
-- même date. `38` lit le texte primaire — décret n° 82-77 du 25 janvier 1982,
-- publié au JO le 26, transcrit dans `circo/bourg_en_bresse_1986_delimitations.md`
-- depuis `sources/modif_canton/JORF_19820126_21.pdf` — et couvre seize ans là
-- où le report en couvre dix mois. **Le texte fait foi** (`METHODE.md`), et
-- c'est ce que ce fichier libère.
--
-- ---------------------------------------------------------------------------
-- LES TROIS COMMUNES ENTIÈRES : ce n'est pas à `85` de trancher, ET CE N'EST
-- PROBABLEMENT PAS UN DÉSACCORD.
-- ---------------------------------------------------------------------------
-- La transcription du décret est sans ambiguïté. Bourg-Est « comprenant les
-- communes de Montagnat et Saint-Just » ; Bourg-Sud « comprenant la commune de
-- Saint-Denis-lès-Bourg » ; et Bourg-Couronne « comprenant les communes de
-- Péronnas, Buellas, Lent, Montcet, Montracol, Polliat,
-- Saint-André-sur-Vieux-Jonc, Saint-Rémy, Servas, Vandeins et Viriat » — les
-- trois communes litigieuses n'y sont PAS. Sur 1982, `38` a raison.
--
-- **Mais l'occupant de `75` ne parle pas de 1982.** Sa fenêtre
-- `[1985-03-10, 1992-03-22)` est bornée par deux scrutins cantonaux : c'est la
-- convention de date d'effet de `75` (§ 1, `scrutin_cantonal`), et elle place
-- l'acte qu'il a lu entre le scrutin de mars 1982 et celui de mars 1985 —
-- **après** le décret 82-77, dont l'effet conventionnel serait mars 1982.
--
-- Autrement dit : le registre connaît vraisemblablement un acte de 1982-1985
-- qui a déplacé ces trois communes de Bourg-Est et Bourg-Sud vers
-- Bourg-Couronne. Si c'est vrai, il n'y a aucun désaccord — il y a **une
-- fenêtre de `38` trop large** : son § 6 pose `[1982-01-26, 1999-01-01)` alors
-- que le décret ne vaut que jusqu'à l'acte suivant.
--
-- **`38` se taira de lui-même sur ces trois communes**, son § 6 n'insérant que
-- `WHERE NOT EXISTS` un chevauchement, et son § 7 lèvera le WARNING prévu pour
-- exactement ce cas. C'est le comportement voulu : *un fichier qui ne pose pas
-- ce qu'une meilleure source occupe déjà n'échoue pas, il cède.* Le § 3 bis
-- ci-dessous nomme l'acte de `75` pour que la question soit instruite, et non
-- pour la trancher ici.
--
-- ============================================================================
-- CE QUE CE FICHIER FAIT, EXACTEMENT
-- ============================================================================
-- Il retire les TROIS lignes que `79` a posées sur les TROIS FRACTIONS, avec
-- leur trace et leur ligne de qualité. Il ne touche à rien d'autre — ni aux
-- lignes de `75`, ni aux lignes de `79` sur les communes entières, qui sont
-- hors de son mandat.
--
-- ISSUE 1 OU ISSUE 2 ? La question posée par `ETAT.md` § 6 se dissout : `79`
-- n'écrit que là où la fenêtre est ENTIÈREMENT libre (son § 5, `p79_libre`),
-- or `38` posera `[1982-01-26, 1999-01-01)`, qui contient
-- `[1998-03-15, 1999-01-01)`. Un `79` rejoué après `38` s'abstiendrait de
-- lui-même sur ces trois fractions. Le retrait chirurgical et le rejeu complet
-- aboutissent donc au même état, et l'issue 1 coûte 36 296 lignes pour cela.
-- Le § 6 le VÉRIFIE au lieu de le supposer.
--
-- **LE VRAI CORRECTIF N'EST NI L'UN NI L'AUTRE : C'EST L'ORDRE.** Le conflit
-- n'existe que parce que `79` a été joué à la main, hors chaîne, après `38`.
-- Dans `sql/rejouer_apres_rebuild.sh`, `38` est déjà à sa place (ligne 233) et
-- `79` n'y figure pas encore. Tant que le script n'est pas complété jusqu'à
-- `83` avec `38` AVANT `79`, le prochain `rebuild.sh` refabriquera ce conflit.
--
-- *Un correctif qui ne change pas l'ordre qui a produit le défaut n'est pas un
-- correctif, c'est un entretien.*
--
-- Il ne joue pas `38` : ce fichier libère la fenêtre et s'arrête. `38` porte sa
-- propre trace et sa propre recette, et le lancer d'ici masquerait laquelle des
-- deux opérations a échoué. L'ordre est dit au § 7.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- § 1. Garde-fous.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.p79_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : p79_trace absente — 79 n''a jamais été joué, et il n''y a donc rien à libérer.';
    END IF;
    IF to_regclass('histgis.p79_qualite') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : p79_qualite absente. 79 a écrit sans sa table de qualité : ne rien retirer avant de savoir pourquoi.';
    END IF;
    IF to_regclass('histgis.p79_plancher') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : p79_plancher absente — le § 2 ne pourrait pas nommer l''acte qui fixe le plancher de l''Ain.';
    END IF;
    -- Prérequis du § 3 bis, et de lui seul : il interroge les trois tables de
    -- qualité des salves. Le dire ici plutôt que de laisser tomber une erreur
    -- de relation inconnue au milieu du fichier.
    IF to_regclass('histgis.p75_qualite') IS NULL
       OR to_regclass('histgis.p76_qualite') IS NULL
       OR to_regclass('histgis.p77_qualite') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : une des tables p75/p76/p77_qualite est absente — le § 3 bis ne pourrait pas nommer l''occupant des trois communes entières.';
    END IF;
END $$;

-- Les six atomes du décret 82-77, RANGÉS PAR PÉRIMÈTRE. La colonne `perimetre`
-- est ce qui a manqué à la première version de ce fichier : elle traitait les
-- six ensemble et refusait donc en bloc, alors que la moitié était libérable
-- et l'autre hors de son mandat.
DROP TABLE IF EXISTS t85_cible;
CREATE TEMP TABLE t85_cible AS
WITH par_atome(atom_id, unit_id, quoi) AS (
    VALUES ('5260#0105', '0105', 'Bourg-Est — fraction'),
           ('5260#0137', '0137', 'Bourg-Nord-Centre — fraction'),
           ('5260#0138', '0138', 'Bourg-Sud — fraction')
),
par_insee(insee, unit_id, quoi) AS (
    VALUES ('01254', '0105', 'Montagnat — commune entière'),
           ('01369', '0105', 'Saint-Just — commune entière'),
           ('01344', '0138', 'Saint-Denis-lès-Bourg — commune entière')
)
SELECT p.atom_id, p.unit_id AS unit_38, p.quoi, 'fraction'::text AS perimetre
FROM   par_atome p
UNION ALL
SELECT a.atom_id, i.unit_id, i.quoi, 'commune'::text
FROM   par_insee i
JOIN   atom a ON a.insee_geofla = i.insee AND NOT a.fraction;

CREATE INDEX ON t85_cible (atom_id);

\echo ''
\echo '=== 1. Les six atomes du décret, et leurs deux périmètres =============='
\echo ''

SELECT perimetre, quoi, atom_id, unit_38 FROM t85_cible
ORDER BY perimetre, quoi;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t85_cible;
    IF n <> 6 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) trouvé(s) sur 6. Le décret 82-77 en vise six ; corriger la résolution avant de continuer.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 2. QUI OCCUPE LA FENÊTRE, ET QUI L'Y A MIS.
--
--      La preuve ne se lit PAS dans la date `1998-03-15`, qui n'est qu'un
--      indice de forme — c'est aussi un scrutin cantonal, donc une borne
--      possible de `75` et de `76`. Elle se lit dans les traces.
--      *Une date qui a la bonne forme n'est pas une signature.*
--
--      `38` se reconnaît, lui, à SA date : `1982-01-26`. Interroger
--      `p38_trace` obligerait à la nommer dans la requête, et PostgreSQL
--      résout les noms de table au moment du plan : la requête échouerait
--      quand la table n'existe pas, c'est-à-dire dans le cas normal, avant que
--      `38` n'ait jamais tourné.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t85_occupant;
CREATE TEMP TABLE t85_occupant AS
SELECT c.perimetre, c.atom_id, c.unit_38, c.quoi,
       m.membership_id, m.unit_id, m.valid_from, m.valid_to,
       (m.unit_id = c.unit_38)                                       AS meme_canton,
       CASE
         WHEN m.valid_from = DATE '1982-01-26'                        THEN '38'
         WHEN EXISTS (SELECT 1 FROM p79_trace t
                       WHERE t.quoi = 'membership'
                         AND t.cle = m.membership_id::text)          THEN '79'
         ELSE 'autre'
       END                                                           AS pose_par
FROM   t85_cible c
JOIN   membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(DATE '1982-01-26',
                                              DATE '1999-01-01', '[)');

CREATE INDEX ON t85_occupant (membership_id);

\echo ''
\echo '=== 2. Les occupants de la fenêtre 1982-1999 ==========================='
\echo ''

SELECT o.perimetre, o.quoi, o.unit_38 AS veut_38, o.unit_id AS occupe_par,
       daterange(o.valid_from, o.valid_to, '[)')                     AS sur,
       o.meme_canton, o.pose_par,
       q.sous_plafond, q.dernier_acte
FROM   t85_occupant o
LEFT   JOIN p79_qualite q ON q.membership_id = o.membership_id
ORDER  BY o.perimetre, o.quoi, o.valid_from;

\echo ''
\echo '    Le plancher de l''Ain, et l''acte qui le fixe :'
\echo ''

SELECT p.dep, p.plancher, p.dernier_acte, p.actes, p.actes_non_depouilles,
       (SELECT a.date_signature FROM acte_cantonal a
         WHERE a.legifrance_id = p.dernier_acte)          AS signe_le
FROM   p79_plancher p WHERE p.dep = '01';

-- ---------------------------------------------------------------------------
-- § 3. LE REFUS QUI PROTÈGE — et il ne porte QUE sur le périmètre à libérer.
--
--      La première version refusait dès qu'un occupant quelconque des six
--      atomes ne venait pas de `79`. Elle a donc refusé à cause des communes
--      entières, dont elle n'avait de toute façon rien à faire.
--      *Un contrôle dont le périmètre est plus large que l'action qu'il
--      protège transforme une information en blocage.*
--
--      Deux conditions, sur les trois fractions seulement :
--        (a) tout occupant vient de `79` — sinon `74`, `75`, `76` ou `77` sont
--            mieux renseignés que le report, et ce fichier n'a rien à leur
--            dire ;
--        (b) tout occupant désigne le MÊME canton que le décret — sinon ce
--            n'est plus un conflit de bornes mais un désaccord de fond, qui se
--            tranche sur pièces et jamais par un DELETE.
--
--      Les lignes déjà posées par `38` sont ignorées des deux contrôles : le
--      § 7 demande de relire ce fichier APRÈS `38`, et à ce moment-là c'est
--      `38` qui occupe. Un contrôle qui l'oublierait refuserait sa propre
--      relecture — et pire, un § 5 qui l'oublierait supprimerait le travail de
--      `38` en croyant libérer `79`.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Le tri des occupants, par périmètre ============================='
\echo ''

SELECT perimetre, pose_par, count(*) AS lignes,
       count(*) FILTER (WHERE meme_canton) AS dont_meme_canton
FROM   t85_occupant GROUP BY 1, 2 ORDER BY 1, 2;

DO $$
DECLARE etranger text; desaccord text; n79 int;
BEGIN
    SELECT string_agg(format('%s occupé par %s sur [%s,%s)',
                             atom_id, unit_id, valid_from, valid_to), ' ; ')
      INTO etranger FROM t85_occupant
     WHERE perimetre = 'fraction' AND pose_par = 'autre';
    IF etranger IS NOT NULL THEN
        RAISE EXCEPTION
          'REFUS : une fraction au moins est occupée par autre chose que 79 ou 38 : %', etranger
        USING HINT = 'Identifier le fichier qui l''a posée (diag_passages.sql) avant de rien retirer. Ce fichier ne sait libérer que 79.';
    END IF;

    SELECT string_agg(format('%s : le décret dit %s, l''occupant dit %s',
                             atom_id, unit_38, unit_id), ' ; ')
      INTO desaccord FROM t85_occupant
     WHERE perimetre = 'fraction' AND pose_par = '79' AND NOT meme_canton;
    IF desaccord IS NOT NULL THEN
        RAISE EXCEPTION
          'REFUS : DÉSACCORD DE FOND sur une fraction, pas de bornes : %', desaccord
        USING HINT = 'Le COG de 1999 et le décret de 1982 ne disent pas la même chose. Cela s''instruit sur pièces ; ce fichier n''en a pas le droit.';
    END IF;

    SELECT count(*) INTO n79 FROM t85_occupant
     WHERE perimetre = 'fraction' AND pose_par = '79';
    IF n79 = 0 THEN
        RAISE NOTICE 'Rien à libérer : aucune ligne de 79 sur les fractions. Si 38 est passé, lire le § 6.';
    ELSE
        RAISE NOTICE '% ligne(s) de 79 à libérer sur les fractions, toutes sur le canton du décret.', n79;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 3 bis. LES COMMUNES ENTIÈRES — instruites, jamais touchées.
--
--      Ce paragraphe n'agit pas. Il nomme l'acte que `75` invoque, pour que la
--      question « le décret de 1982 a-t-il été défait entre 1982 et 1985 ? »
--      se pose sur une pièce et non sur une intuition. Si `75` cite un acte
--      postérieur à janvier 1982, il n'y a pas de désaccord : il y a une
--      fenêtre de `38` trop large, et `38` cédera tout seul.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3 bis. Les communes entières — sur quelle pièce repose l''occupant ?'
\echo '    LE PREMIER PASSAGE N''A RENDU QUE DES COLONNES VIDES : les lignes de'
\echo '    [1985-03-10, 1992-03-22) ne viennent PAS de 75, malgré des bornes'
\echo '    qui sont deux scrutins cantonaux. Or 76 emploie la MÊME convention'
\echo '    (« la longue traîne, sur la convention de 75 »), et 77 pose aussi'
\echo '    des transferts de commune entière. Les trois sont donc interrogées.'
\echo '    *Une convention de dates partagée par trois fichiers ne désigne'
\echo '    aucun des trois : elle ne fait que les rendre indiscernables.*'
\echo ''
\echo '    Un acte postérieur à janvier 1982 dissout le désaccord apparent et'
\echo '    rend 38 simplement trop large. Zéro ligne partout = l''occupant'
\echo '    vient d''ailleurs encore, et il faut passer par diag_passages.sql.'
\echo ''

SELECT o.quoi,
       daterange(o.valid_from, o.valid_to, '[)')                     AS sur,
       o.unit_id                                                     AS occupe_par,
       o.unit_38                                                     AS veut_38,
       s.fichier, s.canton_decret, s.n_actes, s.provenance, s.detail
FROM   t85_occupant o
LEFT   JOIN LATERAL (
       SELECT '75'::text AS fichier, q.canton_decret, q.n_actes::text AS n_actes,
              q.provenance, q.convention AS detail
         FROM p75_qualite q WHERE q.membership_id = o.membership_id
       UNION ALL
       SELECT '76', q.canton_decret, q.n_actes::text, q.provenance, q.convention
         FROM p76_qualite q WHERE q.membership_id = o.membership_id
       UNION ALL
       SELECT '77', q.commune, NULL, q.origine,
              CASE WHEN q.date_conventionnelle
                   THEN 'date conventionnelle, incertitude jusqu''au '
                        || coalesce(q.incertitude_jusqu_au::text, '?')
                   ELSE 'date INSEE — un fait' END
         FROM p77_qualite q WHERE q.membership_id = o.membership_id) s ON true
WHERE  o.perimetre = 'commune'
ORDER  BY o.quoi, o.valid_from;

\echo ''
\echo '    Si les trois se taisent encore, l''occupant vient d''un fichier que'
\echo '    ce paragraphe ne connaît pas. Ne pas l''ajouter ici au jugé :'
\echo '    `diag_passages.sql` tient l''inventaire des traces attendues, et'
\echo '    c''est lui qui doit répondre. Les candidats restants, dans l''ordre'
\echo '    de vraisemblance, sont 74 (Yvelines 1967) et 68 (jalon 1954).'

\echo ''
\echo '    Et la fenêtre RÉELLEMENT libre pour 38 sur chacune — c''est-à-dire'
\echo '    jusqu''où le décret de 1982 peut descendre sans écraser personne :'
\echo ''

SELECT c.quoi,
       DATE '1982-01-26'                                             AS depuis,
       coalesce(min(m.valid_from) FILTER (WHERE m.valid_from > DATE '1982-01-26'),
                DATE '1999-01-01')                                   AS jusqu_a,
       count(m.membership_id)                                        AS occupants
FROM   t85_cible c
LEFT   JOIN membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton'
                        AND m.periode && daterange(DATE '1982-01-26',
                                                   DATE '1999-01-01', '[)')
WHERE  c.perimetre = 'commune'
GROUP  BY c.quoi
ORDER  BY c.quoi;

-- ---------------------------------------------------------------------------
-- § 4. Le retrait, sous `-v appliquer=1`.
--
--      TROIS TABLES, ET PAS UNE DE MOINS. `membership` porte l'état,
--      `p79_trace` porte le droit de le défaire, `p79_qualite` porte
--      l'inférence attachée à la ligne. Retirer la ligne sans sa trace
--      fabriquerait l'anomalie exacte que `diag_passages.sql` § 3 bis
--      cherche — une trace qui survit à ce qu'elle trace ; la retirer sans sa
--      qualité casserait la recette du § 10 c de `79`, qui exige une ligne de
--      qualité par ligne de trace.
-- ---------------------------------------------------------------------------
\if :{?appliquer}

BEGIN;

CREATE TABLE IF NOT EXISTS p85_trace (
    p85_id     bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    atom_id    text        NOT NULL,
    unit_id    text        NOT NULL,
    niveau     text        NOT NULL,
    valid_from date        NOT NULL,
    valid_to   date        NOT NULL,
    qualite    jsonb,                 -- la ligne p79_qualite, entière
    retire_le  timestamptz NOT NULL DEFAULT now(),
    remis_le   timestamptz            -- non NULL = déjà défait
);

COMMENT ON TABLE p85_trace IS
    'Ce que 85 a retiré à 79 pour rendre aux trois fractions de Bourg la fenêtre 1982-1999. Garde de quoi tout remettre : les champs du rattachement et la ligne de qualité en jsonb.';

-- Les lignes à retirer, figées avant toute écriture : la suite les lit trois
-- fois, et une sous-requête relue après un DELETE ne rend plus la même chose.
--
-- LES DEUX CLAUSES DU `WHERE` SONT CRITIQUES, ET POUR DEUX RAISONS DIFFÉRENTES.
-- `pose_par = '79'` empêche une relecture après `38` de supprimer le travail
-- de `38`. `perimetre = 'fraction'` empêche de retirer à `79` les trois
-- communes entières, sur lesquelles il n'est pas en conflit de bornes mais en
-- désaccord de contenu — et un désaccord de contenu ne se règle pas en
-- effaçant l'une des deux réponses.
CREATE TEMP TABLE t85_retrait ON COMMIT DROP AS
SELECT o.membership_id, o.atom_id, o.unit_id, 'canton'::text AS niveau,
       o.valid_from, o.valid_to,
       -- `to_jsonb(q.*)` sur une jointure externe SANS correspondance ne rend
       -- PAS NULL : il rend un objet dont tous les champs valent null, et la
       -- recette ci-dessous ne verrait jamais l'absence qu'elle cherche.
       CASE WHEN q.membership_id IS NULL THEN NULL
            ELSE to_jsonb(q.*) END AS qualite
FROM   t85_occupant o
LEFT   JOIN p79_qualite q ON q.membership_id = o.membership_id
WHERE  o.perimetre = 'fraction'
  AND  o.pose_par  = '79';

INSERT INTO p85_trace (atom_id, unit_id, niveau, valid_from, valid_to, qualite)
SELECT atom_id, unit_id, niveau, valid_from, valid_to, qualite FROM t85_retrait;

DELETE FROM p79_qualite q USING t85_retrait r
 WHERE q.membership_id = r.membership_id;

DELETE FROM p79_trace t USING t85_retrait r
 WHERE t.quoi = 'membership' AND t.cle = r.membership_id::text;

DELETE FROM membership m USING t85_retrait r
 WHERE m.membership_id = r.membership_id;

COMMIT;

\echo ''
\echo '=== 4. Retiré ==========================================================='

SELECT count(*) AS lignes_retirees,
       count(*) FILTER (WHERE qualite IS NULL) AS sans_ligne_de_qualite
FROM   p85_trace WHERE remis_le IS NULL;

\echo ''
\echo '    Attendu : 3 et 0. Une ligne de 79 sans qualité serait une anomalie'
\echo '    de 79, à instruire avant d''aller plus loin.'

\else
\echo ''
\echo '=== 4. RIEN N''A ÉTÉ MODIFIÉ ============================================'
\echo '    Ce passage n''a fait qu''instruire. Pour libérer les trois fractions :'
\echo '      psql -d histgis -v appliquer=1 -v etape=85 -f sql/trous_reports.sql'
\echo ''
\endif

-- ---------------------------------------------------------------------------
-- § 5. Contrôle collatéral — ce que le retrait ne devait PAS toucher.
--
--      Trois lignes retirées, et rien d'autre. Le compte des lignes de `79`
--      sur l'Ain le dit d'un chiffre : il doit baisser d'exactement 3.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Ce que 79 garde dans l''Ain ======================================'
\echo ''

SELECT count(*)                                       AS lignes_79_dans_le_01,
       count(*) FILTER (WHERE q.fraction)             AS dont_fractions
FROM   p79_qualite q WHERE q.dep = '01';

-- ---------------------------------------------------------------------------
-- § 6. LA RECETTE — l'équivalence avec un rejeu complet de `79`, VÉRIFIÉE.
--
--      `fenetre_79_libre` rejoue le prédicat de `p79_libre` (§ 5 de `79`) sur
--      les six atomes. `false` sur les trois fractions APRÈS `38` signifie
--      qu'un `79` rejoué ne poserait rien pour elles : le retrait chirurgical
--      et le rejeu complet aboutissent au même état, et ce n'est plus une
--      déduction de lecture mais une mesure.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 6. Recette — à relire APRÈS avoir joué 38 =========================='
\echo ''

SELECT c.perimetre, c.quoi, c.unit_38,
       (SELECT m.unit_id FROM membership m
         WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
           AND m.periode @> DATE '1986-06-01')             AS canton_au_1er_juin_1986,
       (SELECT min(m.valid_from) FROM membership m
         WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
           AND m.periode && daterange(DATE '1982-01-26', DATE '1999-01-01', '[)'))
                                                           AS debut_le_plus_ancien,
       NOT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = c.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(DATE '1998-03-15',
                                                 DATE '1999-01-01', '[)'))
                                                           AS fenetre_79_libre
FROM   t85_cible c
ORDER  BY c.perimetre, c.quoi;

\echo ''
\echo '    Sur les FRACTIONS :'
\echo '      après 85 seul  : canton_au_1er_juin_1986 vide, fenetre_79_libre = t'
\echo '      après 38       : canton = unit_38, début = 1982-01-26, libre = f'
\echo '    Sur les COMMUNES : inchangé aux deux passages. C''est voulu.'

-- ---------------------------------------------------------------------------
-- § 7. La suite, dans cet ordre.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 7. La suite ========================================================'
\echo ''
\echo '    psql -d histgis -v appliquer=1 -v etape=85 -f sql/trous_reports.sql'
\echo '    psql -d histgis                -v etape=38 -f sql/cantons.sql   # SANS -1'
\echo '    psql -d histgis                -v etape=85 -f sql/trous_reports.sql     # relire le § 6'
\echo ''
\echo '    ATTENDU DE 38, ET CE N''EST PAS 3/3/3 :'
\echo '      membership_remontee ... 3   les trois fractions'
\echo '      unit_version .......... 3   les trois noms de 1982'
\echo '      membership ............ 0   les trois communes restent occupées'
\echo '    et un WARNING « 0 rattachement(s) sur 3 pose(s) ». **C''est le bon'
\echo '    résultat**, pas un échec : 38 cède devant 75 sur les communes'
\echo '    entières, et le § 3 bis dit sur quelle pièce.'

-- ---------------------------------------------------------------------------
-- § 8. DÉFAIRE, sous `-v defaire=1`.
--
--      Remet les lignes de `79` telles qu'elles étaient. Le `membership_id`
--      change — il est `GENERATED ALWAYS AS IDENTITY` — donc la trace et la
--      qualité sont réécrites sur le NOUVEL identifiant, seule façon de les
--      garder cohérentes.
--
--      À NE FAIRE QUE SI `38` N'A PAS ÉTÉ JOUÉ DEPUIS : sa remontée occupe la
--      fenêtre, et la réinsertion heurterait la contrainte EXCLUDE.
-- ---------------------------------------------------------------------------
\if :{?defaire}

-- Hors transaction, et AVANT tout : psql planifie une instruction à la fois,
-- donc lever ici sous `ON_ERROR_STOP` arrête le script avant que les
-- instructions suivantes n'aient à résoudre le nom `p85_trace`.
DO $$
BEGIN
    IF to_regclass('histgis.p85_trace') IS NULL THEN
        RAISE EXCEPTION 'RIEN À DÉFAIRE : p85_trace n''existe pas — ce fichier n''a jamais été appliqué.';
    END IF;
END $$;

BEGIN;

DO $$
DECLARE bloquant text;
BEGIN
    SELECT string_agg(format('%s occupé par %s sur %s', m.atom_id, m.unit_id, m.periode), ' ; ')
      INTO bloquant
      FROM p85_trace p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
     WHERE p.remis_le IS NULL;
    IF bloquant IS NOT NULL THEN
        RAISE EXCEPTION 'REMISE IMPOSSIBLE — la fenêtre est reprise : %', bloquant
        USING HINT = 'Défaire 38 d''abord (son § 2), puis relancer avec -v defaire=1.';
    END IF;
END $$;

WITH remis AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atom_id, p.unit_id, p.niveau, p.valid_from, p.valid_to
      FROM p85_trace p WHERE p.remis_le IS NULL
    RETURNING membership_id, atom_id, valid_from
),
tr AS (
    INSERT INTO p79_trace (quoi, cle)
    SELECT 'membership', membership_id::text FROM remis
    RETURNING cle
)
-- `jsonb_populate_record`, et surtout pas `(jsonb).*` : un jsonb ne s'étale
-- pas en colonnes par un astérisque. Le premier argument `NULL::p79_qualite`
-- ne sert qu'à donner le TYPE de la ligne à fabriquer.
INSERT INTO p79_qualite
SELECT (jsonb_populate_record(
            NULL::p79_qualite,
            jsonb_set(p.qualite, '{membership_id}',
                      to_jsonb(r.membership_id)))).*
  FROM p85_trace p
  JOIN remis r ON r.atom_id = p.atom_id AND r.valid_from = p.valid_from
 WHERE p.remis_le IS NULL AND p.qualite IS NOT NULL;

UPDATE p85_trace SET remis_le = now() WHERE remis_le IS NULL;

COMMIT;

\echo ''
\echo '=== 8. Remis à 79 ======================================================'
SELECT count(*) AS lignes_remises FROM p85_trace WHERE remis_le IS NOT NULL;

\endif

-- ============================================================================
-- § 9. CE QUI RESTE OUVERT, ET QU'IL NE FAUT PAS CROIRE RÉGLÉ
--
--   1. **L'ORDRE DANS LA CHAÎNE — c'est le seul correctif durable.**
--      Quand `rejouer_apres_rebuild.sh` sera complété jusqu'à `83` (point 2 de
--      `RESTE_A_FAIRE.md`), **`38` doit venir AVANT `79`** — il y est déjà, à
--      sa ligne 233. Alors `79` cédera de lui-même et ce fichier deviendra
--      inutile, ce qui est la meilleure chose qui puisse lui arriver.
--
--   2. **LA FENÊTRE DE `38` § 6 EST TROP LARGE, ET CE FICHIER NE LA CORRIGE
--      PAS.** Le décret de 1982 y rattache trois communes entières jusqu'en
--      1999, alors que `75` porte une composition de 1985 qui les place
--      ailleurs. Si l'acte lu par `75` est bien postérieur à janvier 1982 — ce
--      que le § 3 bis affiche —, la bonne borne haute de `38` est la date
--      d'effet de cet acte, et non `1999-01-01`. Corriger `38` en passant,
--      pendant qu'on le débloque, mêlerait deux gestes dans un même commit.
--
--   3. **`38` RETIRE DE LA COUVERTURE AVANT D'EN RENDRE.** Entre le § 4 et le
--      passage de `38`, les trois fractions n'ont plus de canton sur
--      1998-1999. Ne pas s'arrêter au milieu, et ne pas exporter la carte
--      entre les deux.
--
--   4. **BOURG-COURONNE ET LE TROU 1941-1982 RESTENT ENTIERS.** Le quatrième
--      canton du décret n'a aucun `unit_id` ; la base ne connaît que ses deux
--      successeurs de 1999, `0139` Péronnas et `0143` Viriat — qui sont
--      précisément les occupants des trois communes entières. Les combler
--      suppose de créer des unités, donc une décision de nomenclature qui
--      n'est pas dans les données.
--
--   5. **LE PÉRIMÈTRE DU § 3 DE `38` RESTE ÉTROIT.** Il ne contrôle que les
--      trois fractions, alors que son § 6 écrit sur trois communes de plus.
--      C'est pour cela qu'il a REFUSÉ sur les unes et se serait TU sur les
--      autres. Lui faire couvrir les six ferait qu'un prochain refus dise
--      toute la vérité du premier coup.
-- ============================================================================

\echo ''
\echo 'trous_reports.sql § 85 — fin.'
\echo ''
-- fin du § 85
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 93 — ancien 93_report_1940_1954.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e93
-- ============================================================================
-- histgis — trous_reports.sql § 93 : les treize ans que personne n'occupait
--
--   psql -d histgis -1 -v etape=93 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`. Tout est tracé dans `p93_trace` et le § 2 défait le
-- passage précédent : le fichier est rejouable seul.
--
-- CE QU'IL COMBLE
-- ===============
-- [1941-01-01, 1954-01-01) — le dernier vide franc de la couche cantonale.
-- Après `81`, plus aucune date entre 1954 et 1999 ne renvoie le néant ; sous
-- 1954 il restait treize années où `snapshot` ne rend rien du tout.
--
-- POURQUOI CE N'EST PAS UN TROISIÈME `79`
-- =======================================
-- `79` et `81` infèrent depuis une ABSENCE : le registre des actes ne connaît
-- rien dans l'intervalle, donc rien n'a bougé. L'affirmation est réfutable et
-- elle a été éprouvée (94,9 % contre 33,5 %, 49 départements sur 49), mais elle
-- repose sur la complétude d'un registre.
--
-- **Ici les deux bouts sont attestés.** 1940 vient de TRF-GIS, 1954 d'un
-- recensement, et les deux lectures n'ont aucune source commune. Le fichier ne
-- pose donc pas « rien n'a bougé parce que je n'ai pas d'acte » mais **« les
-- deux relevés disent le même canton »**. Un atome dont les deux bouts
-- divergent n'est pas posé — il n'est pas arbitré, il est laissé vide.
--
-- Le registre ne sert qu'à EXPLIQUER les désaccords qu'il prédit (§ 5), jamais
-- à autoriser le report. C'est l'inverse du rôle qu'il joue dans `79` et `81`.
--
-- CE QUE LA MESURE DIT, ET CE QU'ELLE NE DIT PAS
-- ==============================================
-- `70`, lecture seule, a mesuré cet intervalle et lui seul :
--
--   accord par commune, brut                            98,78 %
--   purgé des lectures géographiquement absurdes (`71`)  99,50 %
--   paires de communes conservées                       97,87 %
--   *témoin* 1954 → 1968, même mesure                   89,80 %
--
-- Trois créations en quatorze ans ici, trente là. **La divergence est portée
-- par les créations datées**, presque proportionnellement — donc par les
-- décrets, donc par ce que le registre sait nommer.
--
-- Ce que l'accord des deux bouts NE VOIT PAS, et qu'aucune requête ne verra :
-- une commune partie au canton voisin puis revenue avant 1954. `70` en donne la
-- borne haute — **76 transferts non datés probables sur 26 544 communes en
-- quatorze ans, 0,29 %** — et c'est une borne haute au sens strict, une lecture
-- OCR fausse tombant sur un canton voisin y étant indiscernable d'un vrai
-- mouvement.
--
-- LA VALEUR POSÉE VIENT DE 1940 SEUL ; 1954 NE FAIT QUE FILTRER
-- =============================================================
-- Conséquence, et elle désamorce le piège de circularité de `70` § 2 : la
-- classe `ferme_canton` de `c54_qualite` a été appariée **parce que** son canton
-- de 1954 concordait avec celui de 1940. L'inclure dans une MESURE ferait
-- mesurer au banc sa propre entrée. Mais ici, l'accord ne fournit aucune
-- valeur : il autorise seulement à poser le canton de 1940. Une ligne de cette
-- classe n'est donc pas fausse, elle est **non filtrée** — elle vaut exactement
-- ce que vaudrait un report à la `79`, sans le contrôle par l'autre bout.
--
-- La distinction voyage dans `p93_qualite.appariement`. Pour ne garder que ce
-- qui est réellement contrôlé aux deux bouts :
--
--   ... JOIN p93_qualite q USING (membership_id) WHERE q.appariement = 'ferme'
--
-- CE QUI N'EST PAS POSÉ, ET C'EST VOULU
-- =====================================
--   * les DÉSACCORDS. `71` a montré que 191 des 323 pointent vers un canton à
--     plus de cinq kilomètres — des lectures fausses, pas des transferts. Les
--     trancher demanderait la géométrie et un arbitrage par cas ; le fichier
--     préfère un trou déclaré à un rattachement arbitré en silence.
--   * les atomes ABSENTS du relevé de 1954. Le fascicule est dépouillé à
--     95,9 %, et une commune fusionnée entre 1941 et 1953 n'y a plus de ligne
--     par construction. Sans second bout, il n'y a rien à confronter.
--   * les FRACTIONS. Leur identifiant porte le canton (`atome#canton`), donc
--     deux fractions d'une même commune ne se rapprochent jamais d'un bout à
--     l'autre. 1940 en compte 333, le relevé de 1954 huit : le contrôle n'est
--     pas disponible, et poser sans lui reviendrait à faire confiance à 1940
--     seul précisément là où la situation est la plus instable — une commune
--     partagée entre deux cantons.
--
-- LES TROIS DÉCRETS, ET POURQUOI LEUR MOITIÉ BASSE EST UN FAIT
-- ============================================================
-- Gaudillère (annexe VII), le tableau A du recensement de 1954 et la lecture
-- aveugle des tableaux de population s'accordent sur TROIS créations entre 1940
-- et 1954, et sur trois seulement. Leurs treize communes sont dans
-- `c67_attendu` (`recensements.sql § 67`) :
--
--   4630  Sousceyrac   D. 5.9.1949    4 communes  (Latronquière, Bretenoux, St-Céré)
--   0631  Tende        D. 10.9.1951   2 communes  (aucun atome avant 1947)
--   1930  Brive-Sud    D. 13.9.1951   7 communes  (dédoublement de Brive)
--
-- Ces treize-là DOIVENT être en désaccord entre les deux bouts, et le § 4 les
-- écarte comme les autres. Le § 5 leur rend leur moitié basse :
-- **[1941-01-01, signature)**, au canton de 1940.
--
-- Ce n'est pas une convention, c'est ce que le décret dit de lui-même : le
-- canton n'existait pas avant d'être créé. La convention serait la moitié
-- HAUTE — [signature, 1954-01-01) —, qui demanderait une date d'effet, donc le
-- premier tour du renouvellement des conseils généraux qui suit (règle de
-- `75`). **`scrutin_cantonal` ne commence qu'en 1961** : la règle du dépôt ne
-- s'applique pas ici faute de table. Cette moitié n'est donc pas posée. Elle
-- vaut, selon le décret, de deux à quatre ans sur onze communes — le trou le
-- mieux borné de la base, et une ligne à ajouter à `scrutin_cantonal` suffirait
-- à le fermer.
--
-- *Une convention ne s'applique pas là où un fait est disponible, et pas non
-- plus là où la table qui la porte ne va pas.*
--
-- Prérequis : `01`-`07` (couche 1870-1940), `68` (jalon 1954, `c54_qualite`),
--             `67` (`c67_attendu`). Indifférent à `79` et `81`, qui ne
--             descendent jamais sous 1968 ; le § 11 b le vérifie au lieu de le
--             supposer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set date_1940 '1940-06-01'
\set debut     '1941-01-01'
\set fin       '1954-01-01'
\set date_1954 '1954-06-01'

\echo ''
\echo '============================================================'
\echo ' 1941-1953 : LE REPORT ENTRE DEUX BOUTS ATTESTÉS'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.c54_qualite') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 68 (jalon 1954, c54_qualite).';
    END IF;
    IF to_regclass('histgis.c67_attendu') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/recensements.sql § 67 (c67_attendu).';
    END IF;
    -- psql n'interpole PAS ses variables dans une chaîne dollar-quotée :
    -- les dates sont écrites en clair ici, et nulle part ailleurs.
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> '1940-06-01'::date) THEN
        RAISE EXCEPTION 'PRÉREQUIS : la couche 1870-1940 est absente — jouer la chaîne 01-07.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> '1954-06-01'::date) THEN
        RAISE EXCEPTION 'PRÉREQUIS : le jalon 1954 est absent — jouer sql/recensements.sql § 68.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 2. DÉFAIRE LE PASSAGE PRÉCÉDENT, ET PRENDRE LES TÉMOINS AVANT D'ÉCRIRE
--
-- `p93_trace` ne porte que des `membership_id` posés par ce fichier.
--
-- Les témoins sont pris ICI, dans la base, jamais recopiés d'un document.
-- ***Une recette qui compare à un nombre venu d'ailleurs mesure la mémoire de
-- celui qui l'a écrite, pas la base*** — `79` l'a payé de trois erreurs.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p93_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p93_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p93_trace;
DROP TABLE IF EXISTS p93_qualite;

DROP TABLE IF EXISTS p93_temoin;
CREATE TABLE p93_temoin AS
SELECT (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1940-06-01'::date) AS couche_1940,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1954-06-01'::date) AS jalon_1954,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1968-06-01'::date) AS jalon_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'canton')    AS total_canton,
       (SELECT count(*) FROM membership WHERE niveau = 'circo')     AS total_circo;

\echo ''
\echo '-- 2. les témoins, pris avant toute écriture'
SELECT * FROM p93_temoin;

-- ---------------------------------------------------------------------------
-- 3. LES DEUX BOUTS, ATOME PAR ATOME
--
-- La clé est l'`atom_id` COMPLET, suffixe de fraction compris. Deux fractions
-- d'une même commune ne se rejoignent donc jamais, et c'est voulu : le § 4 les
-- compte à part plutôt que de les confondre avec la commune entière.
--
-- La contrainte `membership_non_chevauchant` garantit un canton au plus par
-- atome et par date : aucun `GROUP BY` n'est nécessaire, et un `count` le
-- vérifierait plutôt qu'il ne le corrigerait.
--
-- Le côté 1954 lit `membership`, pas `c54_qualite`, et joint la seconde en
-- LEFT : `87` a rendu au jalon quatre communes de la Seine qui n'ont pas de
-- ligne de qualité. *Lire la table de qualité au lieu de la donnée exclurait
-- en silence ce qu'un correctif ultérieur a ajouté.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p93_1940;
CREATE TABLE p93_1940 AS
SELECT m.atom_id,
       m.unit_id                AS canton_1940,
       m.valid_to               AS fin_1940,
       u.dep::text              AS dep,
       (m.atom_id LIKE '%#%')   AS fraction
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
WHERE  m.niveau = 'canton'
  AND  m.periode @> :'date_1940'::date;

ALTER TABLE p93_1940 ADD PRIMARY KEY (atom_id);

DROP TABLE IF EXISTS p93_1954;
CREATE TABLE p93_1954 AS
SELECT m.atom_id,
       m.unit_id                          AS canton_1954,
       coalesce(q.appariement, 'hors_c54') AS appariement,
       q.insee
FROM   membership m
LEFT   JOIN c54_qualite q ON q.membership_id = m.membership_id
WHERE  m.niveau = 'canton'
  AND  m.periode @> :'date_1954'::date;

ALTER TABLE p93_1954 ADD PRIMARY KEY (atom_id);

\echo ''
\echo '-- 3. les deux bouts'
SELECT (SELECT count(*) FROM p93_1940)                          AS atomes_1940,
       (SELECT count(*) FROM p93_1940 WHERE fraction)           AS dont_fractions,
       (SELECT count(*) FROM p93_1954)                          AS atomes_1954,
       (SELECT count(*) FROM p93_1940 a JOIN p93_1954 b USING (atom_id))
                                                                AS communs;

-- ---------------------------------------------------------------------------
-- 4. LE VERDICT, ATOME PAR ATOME — et le tamis est nommé, pas subi
--
-- Cinq classes, exhaustives et disjointes. Elles se comptent avant qu'une
-- seule ligne soit écrite, et le § 11 h vérifie que leur somme est bien
-- l'effectif de 1940 : *un tamis dont les classes ne se rebouclent pas laisse
-- passer ce qu'on ne sait pas nommer.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p93_verdict;
CREATE TABLE p93_verdict AS
SELECT a.atom_id,
       a.canton_1940,
       b.canton_1954,
       a.dep,
       a.fraction,
       a.fin_1940,
       coalesce(b.appariement, '')  AS appariement,
       CASE WHEN a.fraction                THEN 'fraction'
            WHEN b.atom_id IS NULL         THEN 'absent_de_1954'
            WHEN a.fin_1940 <> :'debut'::date THEN 'serie_1940_ecourtee'
            WHEN a.canton_1940 = b.canton_1954 THEN 'accord'
            ELSE                                'desaccord'
       END                          AS verdict
FROM   p93_1940 a
LEFT   JOIN p93_1954 b ON b.atom_id = a.atom_id;

CREATE INDEX p93_verdict_idx ON p93_verdict (verdict, dep);

\echo ''
\echo '-- 4. le tamis, classe par classe'
SELECT verdict, count(*) AS atomes,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct
FROM   p93_verdict GROUP BY verdict ORDER BY atomes DESC;

\echo ''
\echo '   `accord` est le seul poste posé par le § 6.'
\echo ''
\echo '   ATTENTION AU DÉNOMINATEUR : la colonne `pct` ci-dessus rapporte'
\echo '   chaque classe à TOUS les atomes de 1940, y compris les 8 000 que le'
\echo '   relevé de 1954 ne porte pas. Le taux d''accord, lui, ne se lit que'
\echo '   sur les COMPARABLES — accord + désaccord —, et c''est le § 4 bis qui'
\echo '   le donne. Les deux ne sont pas du même ordre : 0,87 % de désaccord'
\echo '   ici vaut 1,11 % des comparables, et 98,78 % sur la seule classe'
\echo '   indépendante. Cette ligne annonçait « de l''ordre de 1,2 % » sans'
\echo '   dire de quoi, jusqu''au 6 septembre 2026.'
\echo ''
\echo '   ***Un taux sans son dénominateur est une opinion présentée comme une'
\echo '   mesure*** — cinquième fois dans ce dépôt, et la première où c''est le'
\echo '   commentaire et non la requête qui l''a commise.'
\echo ''
\echo '   Ce qu''il faut comparer est le § 4 bis, classe `ferme`, à `70` :'
\echo '   98,78 % sur 26 544 comparables. Si ces DEUX nombres ne sont pas'
\echo '   retrouvés à l''identique, `93` ne sélectionne pas la population que'
\echo '   `70` a mesurée, et son fondement tombe. `71` a montré que 191 des'
\echo '   323 désaccords pointent vers un canton à plus de cinq kilomètres —'
\echo '   des lectures fausses, pas des mouvements.'

\echo ''
\echo '-- 4 bis. l''accord selon la classe d''appariement de 1954'
\echo '   (`ferme` est la seule indépendante de 1940 ; `ferme_canton` a été'
\echo '    appariée PARCE QUE son canton concordait — son accord est vrai par'
\echo '    construction et ne mesure rien. Il ne FAUSSE rien non plus : la'
\echo '    valeur posée vient de 1940 seul.)'
SELECT appariement,
       count(*)                                                    AS atomes,
       count(*) FILTER (WHERE verdict = 'accord')                  AS accord,
       round(100.0 * count(*) FILTER (WHERE verdict = 'accord')
             / nullif(count(*) FILTER (WHERE verdict IN ('accord', 'desaccord')), 0), 2)
                                                                   AS pct
FROM   p93_verdict
WHERE  verdict IN ('accord', 'desaccord')
GROUP  BY appariement ORDER BY atomes DESC;

\echo ''
\echo '-- 4 ter. les vingt départements où l''accord est le plus bas'
\echo '   (à confronter à la dispersion connue du jalon : Belfort, Corse,'
\echo '    Moselle, Isère sont bas pour des raisons de LECTURE, pas de report)'
SELECT dep,
       count(*)                                   AS comparables,
       count(*) FILTER (WHERE verdict = 'accord') AS accord,
       round(100.0 * count(*) FILTER (WHERE verdict = 'accord')
             / nullif(count(*), 0), 1)            AS pct
FROM   p93_verdict WHERE verdict IN ('accord', 'desaccord')
GROUP  BY dep HAVING count(*) >= 20
ORDER  BY pct LIMIT 20;

-- ---------------------------------------------------------------------------
-- 5. LES TROIS DÉCRETS — leur moitié basse, et elle seule
--
-- La table est un RECUEIL DE PREUVES, pas une liste d'identifiants : chaque
-- ligne porte le décret qui la fonde. Les dates sont celles de `67`, elles-mêmes
-- établies par trois voies indépendantes (annexe VII de Gaudillère, tableau A
-- du recensement de 1954, lecture aveugle des tableaux de population).
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p93_decret;
CREATE TABLE p93_decret (canton_id text, signature date, source text);
INSERT INTO p93_decret VALUES
  ('4630', DATE '1949-09-05', 'D. 5.9.1949 — création de Sousceyrac (46)'),
  ('0631', DATE '1951-09-10', 'D. 10.9.1951 — création de Tende (06)'),
  ('1930', DATE '1951-09-13', 'D. 13.9.1951 — dédoublement de Brive (19)');

DROP TABLE IF EXISTS p93_borne_decret;
CREATE TABLE p93_borne_decret AS
SELECT v.atom_id,
       v.canton_1940,
       v.dep,
       d.signature,
       d.source,
       x.insee
FROM   c67_attendu x
JOIN   p93_decret  d ON d.canton_id = x.canton_id
JOIN   atom a        ON a.insee_geofla = x.insee AND NOT a.fraction
JOIN   p93_verdict v ON v.atom_id = a.atom_id
WHERE  v.verdict = 'desaccord';

\echo ''
\echo '-- 5. les treize communes des trois décrets, une par une'
SELECT x.canton_id, x.nom_canton, x.insee, x.nom,
       CASE WHEN b.atom_id IS NOT NULL THEN 'moitié basse posable jusqu''au ' || b.signature
            WHEN v.verdict = 'accord'  THEN 'ACCORD INATTENDU — à regarder'
            WHEN v.atom_id IS NOT NULL THEN 'classée ' || v.verdict
            ELSE                            'aucun atome en 1940 (attendu pour Tende)'
       END AS situation
FROM   c67_attendu x
LEFT   JOIN atom a        ON a.insee_geofla = x.insee AND NOT a.fraction
LEFT   JOIN p93_verdict v ON v.atom_id = a.atom_id
LEFT   JOIN p93_borne_decret b ON b.atom_id = a.atom_id
ORDER  BY x.canton_id, x.insee;

\echo ''
\echo '   Attendu : 11 moitiés basses (Sousceyrac 4, Brive-Sud 7) et 2 lignes'
\echo '   « aucun atome en 1940 » — Tende et La Brigue ne sont françaises que'
\echo '   depuis 1947 et n''ont aucun atome dans une trame qui part de 1870.'
\echo '   Un « ACCORD INATTENDU » voudrait dire que le canton de 1940 est déjà'
\echo '   celui de 1954 : ce serait le décret ou la lecture qui aurait tort,'
\echo '   pas le report — à instruire avant d''aller plus loin.'

-- ---------------------------------------------------------------------------
-- 6. CE QUI SERA POSÉ — et la fenêtre doit être ENTIÈREMENT libre
--
-- On ne pose pas dans les interstices : découper autour d'un occupant
-- fabriquerait des périodes que personne ne saurait relire. Rien n'est censé
-- occuper [1941, 1954) — `79` et `81` ne descendent pas sous 1968 — mais le
-- tamis reste en place, parce qu'une couche future n'aura pas à se souvenir de
-- ce fichier pour ne pas être écrasée.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p93_pose;
CREATE TABLE p93_pose AS
SELECT v.atom_id,
       v.canton_1940                AS unit_id,
       v.dep,
       :'debut'::date               AS valid_from,
       :'fin'::date                 AS valid_to,
       'accord_deux_bouts'::text    AS fondement,
       v.appariement,
       NULL::date                   AS signature,
       NULL::text                   AS source
FROM   p93_verdict v
WHERE  v.verdict = 'accord'
UNION ALL
SELECT b.atom_id,
       b.canton_1940,
       b.dep,
       :'debut'::date,
       b.signature,
       'sous_decret',
       'ferme_hors_comparaison',
       b.signature,
       b.source
FROM   p93_borne_decret b;

DELETE FROM p93_pose WHERE valid_from >= valid_to;

DROP TABLE IF EXISTS p93_libre;
CREATE TABLE p93_libre AS
SELECT p.* FROM p93_pose p
WHERE  NOT EXISTS (
       SELECT 1 FROM membership m
       WHERE  m.atom_id = p.atom_id
         AND  m.niveau  = 'canton'
         AND  m.periode && daterange(p.valid_from, p.valid_to, '[)'));

\echo ''
\echo '-- 6. le tamis d''occupation'
SELECT (SELECT count(*) FROM p93_pose)  AS candidats,
       (SELECT count(*) FROM p93_libre) AS fenetre_libre,
       (SELECT count(*) FROM p93_pose) - (SELECT count(*) FROM p93_libre)
                                        AS ecartes_pour_occupation;

\echo ''
\echo '   qui occupe déjà ces fenêtres, s''il y a lieu'
SELECT coalesce(u.nom, m.unit_id) AS occupant,
       count(DISTINCT p.atom_id)  AS atomes,
       min(m.valid_from)          AS du,
       max(m.valid_to)            AS au
FROM   p93_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
LEFT   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
GROUP  BY 1 ORDER BY atomes DESC LIMIT 10;

-- ---------------------------------------------------------------------------
-- 7. GARDE-FOUS — avant d'écrire, pas après
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p93_libre GROUP BY atom_id HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes (p. ex. %). Un atome ne peut être à la fois en accord et sous décret.', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p93_libre WHERE valid_from < '1941-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) mordent sur la couche 1870-1940.', n;
    END IF;

    SELECT count(*) INTO n FROM p93_libre WHERE valid_to > '1954-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) mordent sur le jalon de 1954.', n;
    END IF;

    SELECT count(*), min(p.atom_id) INTO n, ex FROM p93_libre p
     WHERE NOT EXISTS (SELECT 1 FROM unit u
                        WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une unité absente (p. ex. %).', n, ex;
    END IF;

    -- une fraction ne doit jamais arriver jusqu'ici : le § 4 les a classées à
    -- part et le § 6 ne lit que `accord`. Le garde-fou dit si le classement a
    -- fui, pas si la règle est bonne.
    SELECT count(*) INTO n FROM p93_libre WHERE atom_id LIKE '%#%';
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % fraction(s) dans les lignes à poser.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 8. L'ÉCRITURE
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p93_libre
    RETURNING membership_id
)
INSERT INTO p93_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 8. posé'
SELECT count(*) AS rattachements FROM p93_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 9. LA QUALITÉ, LIGNE À LIGNE
--
-- Ce n'est pas de la documentation, c'est une colonne : une lecture qui ne
-- joint pas cette table prend un report pour un relevé.
--
--   fondement    'accord_deux_bouts' | 'sous_decret'
--   appariement  la classe de 1954 ; `ferme` seule est indépendante de 1940
--   chrono_trouee  la chronologie INSEE de la commune a un trou dans la
--                  fenêtre — signal, pas filtre : voir § 9 bis
-- ---------------------------------------------------------------------------
CREATE TABLE p93_qualite AS
SELECT m.membership_id,
       p.atom_id,
       p.unit_id,
       p.dep,
       p.fondement,
       p.appariement,
       (p.appariement = 'ferme')                         AS controle_independant,
       p.signature,
       p.source,
       round((p.valid_to - p.valid_from) / 365.25, 2)    AS annees_reportees,
       false                                             AS chrono_trouee
FROM   p93_libre p
JOIN   membership m ON m.atom_id    = p.atom_id
                   AND m.valid_from = p.valid_from
                   AND m.niveau     = 'canton';

ALTER TABLE p93_qualite ADD PRIMARY KEY (membership_id);
CREATE INDEX p93_qualite_dep_idx ON p93_qualite (dep, fondement);

-- La chronologie communale de l'INSEE ne commence qu'en 1943 : le drapeau ne
-- porte que sur [1943, 1954). Une commune absorbée puis rétablie dans la
-- fenêtre y laisse un trou, et la ligne posée l'ignore. C'est une RÉSERVE
-- déclarée, pas une correction : refermer un tel trou d'office est exactement
-- la faute commise sur Cherré.
-- `commune_moderne` est nommée dans une chaîne exécutée : une table absente
-- ferait échouer l'ANALYSE de la requête, garde ou pas — un `WHERE
-- to_regclass(...) IS NOT NULL` ne protège de rien, il est évalué trop tard.
DO $$
BEGIN
    IF to_regclass('histgis.commune_moderne') IS NULL THEN
        RAISE NOTICE 'commune_moderne absente (20/21 non joués) : chrono_trouee reste à false partout.';
        RETURN;
    END IF;
    EXECUTE $q$
        UPDATE p93_qualite q SET chrono_trouee = true
         WHERE EXISTS (
               SELECT 1 FROM commune_moderne c
               WHERE  c.atom_id = q.atom_id
                 AND  c.valid_to > '1943-01-01'::date
                 AND  c.valid_to < '1954-01-01'::date
                 AND  NOT EXISTS (SELECT 1 FROM commune_moderne d
                                   WHERE d.atom_id = q.atom_id
                                     AND d.valid_from <= c.valid_to
                                     AND d.valid_to   >  c.valid_to))
    $q$;
END $$;

\echo ''
\echo '-- 9. la qualité du report'
SELECT fondement,
       controle_independant,
       count(*)                        AS lignes,
       round(sum(annees_reportees))    AS atome_annees,
       round(avg(annees_reportees), 1) AS annees_moyennes
FROM   p93_qualite GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '-- 9 bis. les lignes dont la commune a un trou de chronologie INSEE'
\echo '   (réserve déclarée, aucune n''est retirée — la requête les nomme)'
SELECT count(*) AS lignes, count(DISTINCT dep) AS departements
FROM   p93_qualite WHERE chrono_trouee;

SELECT q.dep, q.atom_id, coalesce(u.nom, q.unit_id) AS canton
FROM   p93_qualite q
LEFT   JOIN unit u ON u.unit_id = q.unit_id AND u.niveau = 'canton'
WHERE  q.chrono_trouee ORDER BY q.dep, q.atom_id LIMIT 20;

\echo ''
\echo '   Pour ne garder que ce qui est contrôlé aux deux bouts et sans réserve :'
\echo '     ... JOIN p93_qualite q USING (membership_id)'
\echo '      WHERE q.controle_independant AND NOT q.chrono_trouee'

-- ---------------------------------------------------------------------------
-- 10. CE QUE LE TROU GARDE — la file d'attente, chiffrée par la base elle-même
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10. ce qui reste vide en 1941-1953, et ce que ça coûte'
SELECT v.verdict,
       count(*)                                     AS atomes,
       round(count(*) * 13.0)                       AS atome_annees_perdues
FROM   p93_verdict v
WHERE  v.verdict <> 'accord'
  AND  NOT EXISTS (SELECT 1 FROM p93_borne_decret b WHERE b.atom_id = v.atom_id)
GROUP  BY 1 ORDER BY 2 DESC;

\echo ''
\echo '   Le poste le plus gros commande la suite. `absent_de_1954` se réduit'
\echo '   en achevant le dépouillement du fascicule (95,9 % aujourd''hui) ;'
\echo '   `desaccord` demande l''arbitrage géométrique de `71`, cas par cas ;'
\echo '   `fraction` demande une convention qui n''existe pas encore.'

-- ---------------------------------------------------------------------------
-- 11. RECETTES — elles doivent toutes valoir zéro, ou le nombre annoncé
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 11 a. un atome à deux cantons à la même date (doit valoir 0)'
SELECT count(*) AS atomes_a_deux_cantons FROM (
    SELECT m.atom_id, m.valid_from
    FROM   membership m WHERE m.niveau = 'canton'
    GROUP  BY 1, 2 HAVING count(DISTINCT m.unit_id) > 1) q;

\echo ''
\echo '-- 11 b. les couches existantes sont-elles intactes ? (écarts à 0)'
SELECT (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1940-06-01'::date) - t.couche_1940 AS ecart_1940,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1954-06-01'::date) - t.jalon_1954  AS ecart_1954,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
         AND periode @> '1968-06-01'::date) - t.jalon_1968  AS ecart_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'circo')
         - t.total_circo                                    AS ecart_circo
FROM   p93_temoin t;

\echo ''
\echo '-- 11 c. aucune ligne hors de la fenêtre (doit valoir 0)'
SELECT count(*) AS hors_bornes
FROM   p93_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
WHERE  m.valid_from < :'debut'::date OR m.valid_to > :'fin'::date;

\echo ''
\echo '-- 11 d. toute ligne posée a-t-elle sa qualité ? (doit valoir 0)'
SELECT count(*) AS sans_qualite
FROM   p93_trace t
WHERE  t.quoi = 'membership'
  AND  NOT EXISTS (SELECT 1 FROM p93_qualite q
                    WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '-- 11 e. les lignes sous décret s''arrêtent-elles à la signature ? (0)'
SELECT count(*) AS mauvaise_borne
FROM   p93_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
WHERE  q.fondement = 'sous_decret' AND m.valid_to <> q.signature;

\echo ''
\echo '-- 11 f. la jointure avec les deux couches voisines'
\echo '   (une ligne de 1940 finit le 1941-01-01, une ligne d''ici commence ce'
\echo '    jour-là et finit le 1954-01-01, où le jalon prend le relais : trois'
\echo '    lignes jointives, trois autorités distinctes, aucune fondue)'
SELECT count(*) FILTER (WHERE av.atom_id IS NOT NULL) AS jointes_a_1940,
       count(*) FILTER (WHERE ap.atom_id IS NOT NULL) AS jointes_a_1954,
       count(*)                                       AS lignes_posees
FROM   p93_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
LEFT   JOIN membership av ON av.atom_id = q.atom_id AND av.niveau = 'canton'
                         AND av.valid_to = m.valid_from
LEFT   JOIN membership ap ON ap.atom_id = q.atom_id AND ap.niveau = 'canton'
                         AND ap.valid_from = m.valid_to;

\echo ''
\echo '   `jointes_a_1954` doit valoir le nombre de lignes `accord_deux_bouts`'
\echo '   et rien de plus : une ligne sous décret s''arrête à la signature et'
\echo '   laisse ouvert l''intervalle que le décret gouverne.'

\echo ''
\echo '-- 11 g. ce que snapshot répond désormais'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements
FROM   (VALUES ('1940-06-01'), ('1941-06-01'), ('1945-06-01'), ('1950-06-01'),
               ('1953-06-01'), ('1954-06-01'), ('1968-06-01')) v(d);

\echo ''
\echo '   1941 à 1953 doit passer de ZÉRO à l''effectif du § 8. 1940, 1954 et'
\echo '   1968 ne doivent PAS bouger : ce sont les témoins du § 11 b, relus ici'
\echo '   par un autre chemin.'

\echo ''
\echo '-- 11 h. le tamis se reboucle-t-il ? (l''écart doit valoir 0)'
SELECT (SELECT count(*) FROM p93_1940)                              AS atomes_1940,
       (SELECT count(*) FROM p93_verdict)                           AS classes,
       (SELECT count(*) FROM p93_1940) - (SELECT count(*) FROM p93_verdict)
                                                                    AS ecart;

ANALYZE membership; ANALYZE p93_qualite;

\echo ''
\echo '============================================================'
\echo ' Report posé. Pour ne garder que la part contrôlée aux deux'
\echo ' bouts par un appariement indépendant de 1940 :'
\echo ''
\echo '   DELETE FROM histgis.membership m USING histgis.p93_qualite q'
\echo '    WHERE q.membership_id = m.membership_id'
\echo '      AND NOT q.controle_independant;'
\echo ''
\echo ' Pour tout défaire : rejouer ce fichier, ou lancer le DELETE du § 2.'
\echo '============================================================'
-- fin du § 93
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 95 — ancien 95_report_deux_bouts_1969_1999.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e95
-- ============================================================================
-- histgis — trous_reports.sql § 95 : l'intervalle noir entre
--                                               `81` et `79`, par ses deux bouts
--
--   psql -d histgis -1 -v etape=95 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`. Tout est tracé dans `p95_trace` et le § 2 défait le
-- passage précédent : le fichier est rejouable seul, et il passe dans
-- `rejouer_apres_rebuild.sh` après `79`, `81` et `93`.
--
-- CE QU'IL COMBLE
-- ===============
-- Les trous de la couche cantonale ENTIÈREMENT compris dans [1969, 1999] :
-- 357 788 atome-années noires au 23 septembre 2026, 36,3 % de la période,
-- mesurées par `diag_intervalle_noir.sql`. Le trou s'ouvre au scrutin du
-- 23 septembre 1973, et non au « mur 1986-1989 » qu'on lui prêtait : `81`
-- arrête son report pour TOUT un département au premier acte, alors qu'un
-- décret de « création de cantons » ne déplace que les communes des cantons
-- qu'il crée ou modifie.
--
-- LA RÈGLE — celle de `93`, transposée
-- ====================================
-- Pour chaque atome, le trou a un bout gauche (la ligne qui le ferme : `81`,
-- ou `75`/`76`/`77`) et un bout droit (celle qui l'ouvre : `79`, ou
-- `75`/`76`/`77`). **Si les deux bouts portent le même canton, et qu'aucun
-- acte lu ne nomme la commune dans le trou, on pose ce canton sur le trou.**
-- Sinon, on laisse vide : un désaccord n'est pas arbitré.
--
-- Le registre n'AUTORISE rien : il sert à écarter les communes nommées (un
-- acte les a déplacées ; un accord des bouts y serait un aller-retour, à lire)
-- et à expliquer les désaccords. C'est le rôle qu'il joue dans `93`, l'inverse
-- de celui qu'il joue dans `79` et `81`.
--
-- POURQUOI PAS LE CHAÎNAGE ACTE PAR ACTE
-- ======================================
-- Franchir un acte pour toute commune qu'il ne nomme pas suppose l'acte lu EN
-- ENTIER. 62 cantons annoncés au titre d'un décret n'ont jamais été lus : une
-- commune d'un de ces cantons passerait pour « non nommée » et serait reportée
-- à tort. L'accord des deux bouts ne dépend d'aucune complétude de lecture.
--
-- CE QUE LA MESURE A DIT — `diag_deux_bouts_1969_1999.sql`, 23 sept. 2026
-- =======================================================================
--   trous à deux bouts, hors fractions        25 566
--   accord                                    91,68 %  (23 440)
--   accord, commune NON nommée               93,14 %  sur 24 997
--   accord, commune NOMMÉE par un acte       27,59 %  sur    569
--   aucun acte dans le trou                 100,00 %  sur    261
--   témoin 1954 → 1968 (`66`)                89,80 %
--
-- **La pente est là, et forte** : l'accord s'effondre exactement quand un
-- décret nomme la commune. C'est ce qui fait de l'accord une mesure des
-- décrets et non un artefact. Elle n'est PAS monotone en nombre d'actes ni en
-- longueur de trou (91 % à un acte, 94-96 % à trois et plus) : les désaccords
-- résiduels des communes non nommées ne sont donc pas des mouvements cachés
-- qui s'accumulent avec le temps, mais surtout des lectures — `59` mesurait
-- déjà 88,3 % d'accord 1968/1999 toutes populations — et des identités de
-- cantons qui glissent (§ 5 du diag : Corse, Sarreguemines-Campagne…). Ni
-- les unes ni les autres ne sont posées.
--
-- CE QUE L'ACCORD NE VOIT PAS
-- ===========================
-- Une commune partie puis revenue par un acte NON lu. Les aller-retours par
-- acte lu sont écartés (157 cas, 2 393 atome-années, § 4 : « accord mais
-- nommé »). La borne de l'autre est celle de `93` : 0,29 % de transferts non
-- datés en quatorze ans, au sens d'une borne haute.
--
-- CE QU'IL NE FAIT PAS
-- ====================
--   * les FRACTIONS (215 trous) : une fraction porte son canton dans son
--     identifiant, son accord ne mesure rien. Même réserve que `93` ;
--   * la CORSE de l'« autre numéro » (109 trous) — voir § 4 : fusions de
--     1973, créations de 1982 et lectures fausses de 1968 mêlées, dont la
--     date de changement est indécidable ;
--   * les désaccords EN BLOC (Sarreguemines → Sarreguemines-Campagne) : un
--     canton scindé dont on connaît la fille, mais pas la date d'effet pour
--     chaque commune. C'est le chaînage, sur ces seuls cantons.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- 1. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.p81_trace') IS NULL
       OR to_regclass('histgis.p79_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer `79` puis `81` — ce fichier comble ENTRE leurs deux reports.';
    END IF;
    IF to_regclass('histgis.acte_composition') IS NULL
       OR to_regclass('histgis.scrutin_cantonal') IS NULL
       OR to_regclass('histgis.acte_effet') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `72` et `75` (acte_composition, scrutin_cantonal, acte_effet).';
    END IF;
    IF to_regclass('histgis.pseudo_canton_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `25` (pseudo_canton_trace) — une convention ne se reporte pas.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 2. DÉFAIRE LE PASSAGE PRÉCÉDENT, ET PRENDRE LES TÉMOINS AVANT D'ÉCRIRE
-- ---------------------------------------------------------------------------
-- Défaire d'abord : les trous se recalculent sur une base où ce fichier n'a
-- rien posé, faute de quoi un rejeu ne trouverait plus rien à combler et
-- rendrait « zéro » comme un succès.
CREATE TABLE IF NOT EXISTS p95_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p95_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p95_trace;
DROP TABLE IF EXISTS p95_qualite;

DROP TABLE IF EXISTS p95_temoin;
CREATE TABLE p95_temoin AS
SELECT (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1968-06-01'::date) AS jalon_1968,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1980-06-01'::date) AS canton_1980,
       (SELECT count(*) FROM membership
         WHERE niveau = 'canton' AND periode @> '1999-06-01'::date) AS couche_1999,
       (SELECT count(*) FROM membership WHERE niveau = 'canton')    AS total_canton,
       (SELECT count(*) FROM membership WHERE niveau = 'circo')     AS total_circo;

\echo ''
\echo '============================================================'
\echo ' 1969-1998 : LE REPORT ENTRE DEUX BOUTS ATTESTÉS'
\echo '============================================================'
\echo ''
\echo '-- 2. les témoins, pris avant toute écriture'
SELECT * FROM p95_temoin;

-- ---------------------------------------------------------------------------
-- 3. L'origine de chaque ligne, et les trous
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p95_origine;
CREATE TABLE p95_origine (membership_id bigint PRIMARY KEY, fichier text NOT NULL);
INSERT INTO p95_origine
SELECT DISTINCT ON (cle::bigint) cle::bigint, f
FROM (
          SELECT cle, '81' AS f, 1 AS rang FROM p81_trace WHERE quoi = 'membership'
UNION ALL SELECT cle, '79', 2 FROM p79_trace WHERE quoi = 'membership'
UNION ALL SELECT cle, '75', 3 FROM p75_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '76', 4 FROM p76_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '77', 5 FROM p77_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '74', 6 FROM y67_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '59', 7 FROM c68_trace WHERE quoi LIKE 'membership%'
-- `24` : la couche de 1999 elle-même, bout droit de 262 trous qui finissent
-- au 1999-01-01. Oubliée au premier passage (23 septembre 2026), où ces
-- lignes sortaient en « ? » et donc hors de `bouts_releves` — alors que le
-- COG 1999 est un relevé, pas un report.
UNION ALL SELECT cle, '24', 8 FROM canton_moderne_trace WHERE quoi = 'membership'
) t
WHERE cle ~ '^[0-9]+$'
ORDER BY cle::bigint, rang;

-- Un trou : entre la fin d'une ligne cantonale et le début de la suivante,
-- pour le même atome, ENTIÈREMENT dans [1969-01-01, 1999-01-01].
DROP TABLE IF EXISTS p95_trou;
CREATE TABLE p95_trou AS
WITH l AS (
    SELECT m.atom_id, m.membership_id, m.unit_id, m.valid_to,
           lead(m.membership_id) OVER w AS id_d,
           lead(m.unit_id)       OVER w AS unit_d,
           lead(m.valid_from)    OVER w AS from_d
    FROM   membership m
    WHERE  m.niveau = 'canton'
    WINDOW w AS (PARTITION BY m.atom_id ORDER BY m.valid_from)
)
SELECT l.atom_id,
       a.insee_geofla                          AS insee,
       (a.fraction OR l.atom_id LIKE '%#%')    AS fraction,
       trim(u.dep::text)                       AS dep,
       l.valid_to                              AS valid_from,
       l.from_d                                AS valid_to,
       l.unit_id                               AS unit_g,
       l.unit_d,
       coalesce(og.fichier, '?')               AS source_g,
       coalesce(od.fichier, '?')               AS source_d
FROM   l
JOIN   atom a ON a.atom_id = l.atom_id
JOIN   unit u ON u.unit_id = l.unit_id AND u.niveau = 'canton'
LEFT   JOIN p95_origine og ON og.membership_id = l.membership_id
LEFT   JOIN p95_origine od ON od.membership_id = l.id_d
WHERE  l.from_d > l.valid_to
  AND  l.valid_to >= DATE '1969-01-01'
  AND  l.from_d   <= DATE '1999-01-01';
CREATE INDEX ON p95_trou (atom_id);

-- Les communes nommées par un acte lu, à la date d'effet de `75` (premier
-- tour du renouvellement qui suit la signature).
DROP TABLE IF EXISTS pg_temp.p95_nom;
CREATE TEMP TABLE p95_nom AS
SELECT DISTINCT c.insee,
       (SELECT min(s.tour1) FROM scrutin_cantonal s
         WHERE s.tour1 >= c.date_acte) AS effet
FROM   acte_composition c
WHERE  c.insee IS NOT NULL;
CREATE INDEX ON p95_nom (insee, effet);

ALTER TABLE p95_trou ADD COLUMN actes int, ADD COLUMN nomme boolean,
                     ADD COLUMN verdict text;
UPDATE p95_trou t SET
    actes = (SELECT count(DISTINCT e.legifrance_id)
             FROM   acte_departement d
             JOIN   acte_effet e ON e.legifrance_id = d.legifrance_id
             WHERE  d.dep = t.dep
               AND  e.date_effet >= t.valid_from AND e.date_effet < t.valid_to
               AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet x
                                 WHERE x.legifrance_id = e.legifrance_id)),
    nomme = EXISTS (SELECT 1 FROM p95_nom n
                    WHERE  n.insee = t.insee
                      AND  n.effet >= t.valid_from AND n.effet < t.valid_to);

-- ---------------------------------------------------------------------------
-- 4. LE VERDICT, TROU PAR TROU — le tamis est nommé, pas subi
-- ---------------------------------------------------------------------------
UPDATE p95_trou SET verdict = CASE
    WHEN fraction                   THEN 'fraction'
    WHEN EXISTS (SELECT 1 FROM pseudo_canton_trace p
                  WHERE p.quoi = 'unit'
                    AND p.cle IN (unit_g, unit_d))
                                    THEN 'pseudo_canton'
    -- LA CORSE, ajoutée le 23 septembre 2026 (`diag_corse_1976.sql`). Ses
    -- cantons changent de code au 1er janvier 1976, 20NN → 2ANN / 2BNN : les
    -- deux bouts ne portent jamais le même identifiant, et `95` n'en posait
    -- aucun. Même NUMÉRO aux deux bouts = même canton, recodé : c'est l'accord
    -- des deux bouts à une table de correspondance déclarée près.
    --
    -- Ce que la règle couvre : 78 trous où le nom aussi est le même (canton
    -- que 1973 n'a pas touché) et 85 où il diffère (canton renommé et agrandi
    -- par le décret n° 73-825, qui garde son numéro : La Porta devenu
    -- Fiumalto-d'Ampugnani). RÉSERVE pour ces derniers : de 1973 à 1976, la
    -- ligne porte l'unité 20NN, dont le nom connu est l'ANCIEN. L'identité est
    -- juste, le libellé retarde de trois ans.
    --
    -- Ce qu'elle ne couvre pas : l'« autre numéro » (109 trous), où se mêlent
    -- les fusions de 1973, les créations de 1982 (Ajaccio 7e) et des lectures
    -- de 1968 qui traversent la frontière 2A / 2B (San-Nicolao → Santa-Maria-
    -- Siché). La date du changement y est indécidable ; ils restent vides.
    --
    -- Le décret n° 73-825 n'a été lu qu'à 15 lignes, et le test « nommé » est
    -- sain en Corse (`diag_corse_1976.sql` § 2 et § 5) : les communes qu'il
    -- nomme ont une ligne de `75` et ne sont dans aucun trou.
    WHEN unit_g ~ '^20[0-9]{2}$' AND unit_d ~ '^2[AB][0-9]{2}$'
     AND substr(unit_g, 3) = substr(unit_d, 3)
     AND NOT nomme
     AND valid_from < DATE '1976-01-01' AND valid_to > DATE '1976-01-01'
                                    THEN 'accord_corse_1976'
    WHEN unit_g <> unit_d           THEN 'desaccord'
    WHEN nomme                      THEN 'accord_nomme'
    ELSE                                 'accord' END;

\echo ''
\echo '-- 4. le tamis, classe par classe'
\echo '   `accord` et `accord_corse_1976` sont les seuls postes posés — le'
\echo '   second en deux lignes, coupées au 1er janvier 1976. `accord_nomme` : les deux bouts'
\echo '   disent le même canton, mais un acte lu a nommé la commune entre les'
\echo '   deux — un aller-retour possible, à lire, pas à supposer.'
SELECT verdict,
       count(*)                                        AS trous,
       count(DISTINCT atom_id)                         AS atomes,
       round(sum((valid_to - valid_from) / 365.25))    AS atome_annees
FROM   p95_trou GROUP BY 1 ORDER BY 4 DESC;

\echo ''
\echo '-- 4 bis. la pente, relue ici (hors fractions et pseudo-cantons)'
\echo '   Attendu du diag : non nommé 93,14 %, nommé 27,59 %. Si ces deux'
\echo '   nombres ne sont pas retrouvés, ce fichier ne sélectionne pas la'
\echo '   population que le diag a mesurée, et son fondement tombe.'
SELECT nomme, count(*) AS trous,
       round(100.0 * count(*) FILTER (WHERE unit_g = unit_d) / count(*), 2) AS pct_accord
FROM   p95_trou
WHERE  verdict NOT IN ('fraction', 'pseudo_canton')
GROUP  BY 1 ORDER BY 1;
-- La Corse y reste, à 0 % d'accord par identifiant, comme dans le diag : la
-- relecture doit porter sur la MÊME population, sans quoi elle ne prouve rien.
-- Ses trous posés par la règle du recodage ne changent pas ce calcul.

-- ---------------------------------------------------------------------------
-- 5. CE QUI SERA POSÉ
-- ---------------------------------------------------------------------------
-- Le trou est libre PAR CONSTRUCTION — il est l'intervalle entre deux lignes
-- consécutives du même atome. Le tamis d'occupation de `79` et `93` est donc
-- sans objet ; c'est le garde-fou 7 c qui le vérifie au lieu de le supposer.
DROP TABLE IF EXISTS p95_pose;
CREATE TABLE p95_pose AS
SELECT atom_id, unit_g AS unit_id, dep, valid_from, valid_to,
       source_g, source_d, actes, verdict AS regle
FROM   p95_trou
WHERE  verdict = 'accord'
UNION ALL
-- la Corse : l'ancien code jusqu'au recodage, le nouveau ensuite
SELECT atom_id, unit_g, dep, valid_from, DATE '1976-01-01',
       source_g, source_d, actes, verdict
FROM   p95_trou WHERE verdict = 'accord_corse_1976'
UNION ALL
SELECT atom_id, unit_d, dep, DATE '1976-01-01', valid_to,
       source_g, source_d, actes, verdict
FROM   p95_trou WHERE verdict = 'accord_corse_1976';

\echo ''
\echo '-- 5. ce qui va être posé, avant écriture'
SELECT regle, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS du, max(valid_to) AS au,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p95_pose GROUP BY regle ORDER BY regle;

-- ---------------------------------------------------------------------------
-- 6. GARDE-FOUS — avant d'écrire, pas après
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p95_pose GROUP BY atom_id, valid_from HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes à la même date (p. ex. %).', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p95_pose
     WHERE valid_from < '1969-01-01'::date OR valid_to > '1999-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) hors de [1969, 1999].', n;
    END IF;

    -- le trou est libre par construction : on le VÉRIFIE
    SELECT count(*), min(p.atom_id) INTO n, ex FROM p95_pose p
     WHERE EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une période déjà occupée (p. ex. %). Le calcul des trous est faux.', n, ex;
    END IF;

    SELECT count(*), min(p.atom_id) INTO n, ex FROM p95_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u
                        WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une unité absente (p. ex. %).', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p95_pose WHERE atom_id LIKE '%#%';
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % fraction(s) dans les lignes à poser.', n;
    END IF;

    -- Le seuil : la sélection a dérivé si elle s'écarte beaucoup de la mesure
    -- du 23 septembre 2026 (23 283 trous). C'est l'alarme de `42` : un saut
    -- ne veut pas dire que l'histoire a changé, il veut dire que la sélection
    -- a dérivé. Seuil large, parce que les fichiers voisins bougent.
    SELECT count(*) INTO n FROM p95_pose;
    IF n > 30000 OR n < 15000 THEN
        RAISE EXCEPTION 'REFUS : % lignes à poser, attendu de l''ordre de 23 000. La sélection a dérivé : rien n''est posé.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. L'ÉCRITURE
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p95_pose
    RETURNING membership_id
)
INSERT INTO p95_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 7. posé'
SELECT count(*) AS rattachements FROM p95_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 8. LA QUALITÉ, LIGNE À LIGNE
--
-- Une colonne, pas une note : une lecture qui ne joint pas cette table prend
-- un report pour un relevé.
--
--   source_g, source_d   les fichiers qui ont posé les deux bouts
--   actes                les actes du département qui prennent effet dans le
--                        trou — autant d'occasions qu'avait la commune de
--                        bouger sans que rien ne le dise
--   bouts_releves        vrai si AUCUN des deux bouts n'est un report : ni
--                        `81` ni `79`, mais une composition lue (`75`-`77`).
--                        C'est le seul cas où les deux bouts sont des faits.
-- ---------------------------------------------------------------------------
CREATE TABLE p95_qualite AS
SELECT m.membership_id,
       p.atom_id, p.unit_id, p.dep,
       p.source_g, p.source_d, p.actes, p.regle,
       (p.source_g NOT IN ('81', '79', '?') AND p.source_d NOT IN ('81', '79', '?'))
                                                        AS bouts_releves,
       round((p.valid_to - p.valid_from) / 365.25, 2)  AS annees_reportees
FROM   p95_pose p
JOIN   membership m ON m.atom_id    = p.atom_id
                   AND m.valid_from = p.valid_from
                   AND m.niveau     = 'canton';
ALTER TABLE p95_qualite ADD PRIMARY KEY (membership_id);
CREATE INDEX p95_qualite_dep_idx ON p95_qualite (dep);

\echo ''
\echo '-- 8. la qualité du report'
SELECT source_g || ' → ' || source_d  AS bouts,
       count(*)                       AS lignes,
       round(sum(annees_reportees))   AS atome_annees,
       round(avg(actes), 1)           AS actes_moyens
FROM   p95_qualite GROUP BY 1 ORDER BY 2 DESC;

-- ---------------------------------------------------------------------------
-- 9. CE QUE LE TROU GARDE — la file d'attente, chiffrée par la base
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 9. ce qui reste vide, par classe'
SELECT verdict, count(*) AS trous,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p95_trou WHERE verdict NOT IN ('accord', 'accord_corse_1976')
GROUP  BY 1 ORDER BY 3 DESC;

-- ---------------------------------------------------------------------------
-- 10. RECETTES — elles doivent toutes valoir zéro, ou le nombre annoncé
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10 a. un atome à deux cantons à la même date (doit valoir 0)'
SELECT count(*) AS atomes_a_deux_cantons
FROM   (SELECT atom_id, periode FROM membership WHERE niveau = 'canton'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\echo ''
\echo '-- 10 b. les couches existantes sont-elles intactes ? (écarts à 0)'
SELECT (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> '1968-06-01'::date) - t.jalon_1968   AS ecart_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> '1999-06-01'::date) - t.couche_1999  AS ecart_1999,
       (SELECT count(*) FROM membership WHERE niveau = 'circo') - t.total_circo AS ecart_circo,
       (SELECT count(*) FROM membership WHERE niveau = 'canton') - t.total_canton
         - (SELECT count(*) FROM p95_trace)                   AS ecart_total
FROM   p95_temoin t;

\echo ''
\echo '-- 10 c. toute ligne posée a-t-elle sa qualité ? (doit valoir 0)'
SELECT count(*) AS sans_qualite
FROM   p95_trace t
WHERE  NOT EXISTS (SELECT 1 FROM p95_qualite q WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '-- 10 d. aucune ligne sur un pseudo-canton de `25` (doit valoir 0)'
SELECT count(*) AS sur_pseudo_canton
FROM   p95_qualite q
JOIN   pseudo_canton_trace p ON p.quoi = 'unit' AND p.cle = q.unit_id;

\echo ''
\echo '-- 10 e. chaque ligne posée est jointive des deux côtés (doit valoir 0)'
\echo '   (une ligne d''ici finit où la suivante commence, et commence où la'
\echo '    précédente finit — trois lignes, deux sources, aucune fondue)'
SELECT count(*) AS non_jointives
FROM   p95_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
WHERE  NOT EXISTS (SELECT 1 FROM membership g WHERE g.atom_id = m.atom_id
                     AND g.niveau = 'canton' AND g.valid_to = m.valid_from
                     AND (g.unit_id = m.unit_id
                          OR (q.regle = 'accord_corse_1976'
                              AND m.valid_from = DATE '1976-01-01')))
   OR  NOT EXISTS (SELECT 1 FROM membership d WHERE d.atom_id = m.atom_id
                     AND d.niveau = 'canton' AND d.valid_from = m.valid_to
                     AND (d.unit_id = m.unit_id
                          OR (q.regle = 'accord_corse_1976'
                              AND m.valid_to = DATE '1976-01-01')));
\echo '   (en Corse, la jonction du 1er janvier 1976 relie deux identifiants'
\echo '    du même numéro : c''est le recodage, et c''est la seule exception)'

\echo ''
\echo '-- 10 e bis. la Corse : deux lignes par trou, même numéro (doit valoir 0)'
SELECT count(*) AS corse_mal_coupee
FROM   (SELECT atom_id, count(*) AS n,
               count(DISTINCT substr(unit_id, 3)) AS numeros
        FROM   p95_qualite WHERE regle = 'accord_corse_1976'
        GROUP  BY atom_id) x
WHERE  n <> 2 OR numeros <> 1;

\echo ''
\echo '-- 10 f. ce que snapshot répond désormais'
SELECT d::date AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements
FROM   (VALUES ('1968-06-01'), ('1974-06-01'), ('1980-06-01'), ('1986-06-01'),
               ('1990-06-01'), ('1995-06-01'), ('1999-06-01')) v(d);
\echo '   1968 et 1999 ne doivent PAS bouger (§ 10 b). 1974 à 1995 doivent'
\echo '   monter vers l''effectif de 1968 et de 1999, sans l''atteindre : ce'
\echo '   qui reste est le § 9.'

ANALYZE membership; ANALYZE p95_qualite;

\echo ''
\echo '============================================================'
\echo ' Report posé. Pour ne garder que les lignes dont les deux bouts'
\echo ' sont des compositions lues et non des reports :'
\echo ''
\echo '   DELETE FROM histgis.membership m USING histgis.p95_qualite q'
\echo '    WHERE q.membership_id = m.membership_id AND NOT q.bouts_releves;'
\echo ''
\echo ' Pour tout défaire : rejouer ce fichier, ou lancer le DELETE du § 2.'
\echo '============================================================'
-- fin du § 95
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 97 — ancien 97_report_deux_bouts_1941_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e97
-- ============================================================================
-- histgis — trous_reports.sql § 97 : la carte vide de 1955 à
--          1967, et les absents de 1954, par leurs deux bouts
--
--   cd ~/Téléchargements/projet_carte     (le \copy de l'annexe VII est relatif)
--   psql -d histgis -1 -v etape=97 -f sql/trous_reports.sql
--
-- ÉCRIT DANS `membership`. Tout est tracé dans `p97_trace` et le § 2 défait le
-- passage précédent : le fichier est rejouable seul. Il passe dans
-- `rejouer_apres_rebuild.sh` après `93` et `95` — il ne dépend que de `93`
-- (qui borne les trous par la gauche) et des jalons jugés par `96`.
--
-- CE QU'IL COMBLE
-- ===============
--   A. [1955-01-01, 1968-01-01) — entre le jalon de 1954 et celui de 1968.
--      Sur l'export servi, 160 communes étaient dessinées de 1955 à 1967.
--   B. [1941-01-01, 1968-01-01) — les atomes ABSENTS du relevé de 1954, que
--      `93` ne pouvait pas poser faute de second bout : de la couche 1940 au
--      jalon de 1968.
--
-- LA RÈGLE — celle de `93` et de `95`
-- ===================================
-- **Si les deux bouts portent le même canton, et qu'aucun acte du registre ne
-- nomme la commune dans le trou, on pose ce canton sur le trou.** Sinon on
-- laisse vide. Les textes n'autorisent rien ; ils écartent et ils expliquent.
--
-- CE QUE LA MESURE A DIT — `diag_deux_bouts_1955_1967.sql`, 23 sept. 2026
-- ======================================================================
--                                           trous     accord
--   A, comparables                          24 514    98,49 %
--   B, comparables                           6 473    97,73 %
--   A, canton nommé par l'annexe VII           389    57,84 %
--   A, département sans événement           17 407    99,20 %
--   A, commune nommée par un acte               45     8,89 %
--   A, non nommée                           24 469    98,66 %
--   A, bout corrigé par `96`                   566    99,65 %
--   B, bout corrigé par `96`                   130   100,00 %
--
-- **La pente est là, et plus franche qu'en 1969-1999** : l'accord tombe de
-- 99 % à 58 % dans les cantons que l'annexe VII divise, à 9 % pour les
-- communes qu'un acte nomme. L'accord mesure donc bien les textes. Et les
-- bouts corrigés par `96` s'accordent MIEUX que les autres : la correction a
-- levé l'erreur, elle ne l'a pas déplacée.
--
-- CE QUI EST POSÉ, CE QUI NE L'EST PAS
-- ====================================
-- Posé :
--   * `accord`                — les deux bouts d'accord, rien ne nomme la
--                               commune ni son canton ;
--   * `accord_canton_annexe`  — les deux bouts d'accord dans un canton que
--                               l'annexe VII divise. La commune n'est PAS
--                               nommée — c'est la règle de `95`, qui pose les
--                               communes non nommées d'un canton qu'un acte
--                               modifie. Une commune restée dans Tours-Sud
--                               de 1954 à 1968 n'a pas quitté Tours-Sud
--                               pendant la division de 1956. Marqué, pour
--                               être retiré d'un DELETE si on en juge
--                               autrement (§ 11).
-- Laissé vide et compté (§ 9) :
--   * les DÉSACCORDS — 370 en A, 147 en B ; l'annexe en explique la moitié
--     (Metz-Campagne → Rombas, Woippy ; Belfort ; Houdain → Bruay) ;
--   * les communes NOMMÉES par un acte, même d'accord (aller-retour ?) ;
--   * les IDENTITÉS INCOMPARABLES — Seine, Seine-et-Oise, changement de
--     département : 1954 et 1968 n'y numérotent pas les cantons de la même
--     façon, un « accord » 78nn = 78nn serait une coïncidence ;
--   * les FRACTIONS ;
--   * les bouts d'origine inconnue (`?`) : seuls des RELEVÉS bornent — la
--     couche 1940, `68`, `87` à gauche ; `59`, `60`, `74` à droite.
--
-- CE QUE L'ACCORD NE VOIT PAS
-- ===========================
-- Une commune partie puis revenue entre les deux bouts. En B, les bouts sont
-- à vingt-sept ans l'un de l'autre et la fenêtre enjambe les deux vagues
-- (1940-1954, 1954-1968) : c'est le report le plus long du dépôt, et la
-- qualité le dit ligne à ligne (`fenetre`).
--
-- Prérequis : `59`, `60`, `68`, `74`, `87` (les bouts), `93` (qui borne A par
--             la gauche : sans lui, A et B se confondent), `96` (les jalons
--             jugés), `72` (acte_composition).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- 1. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.c54_trace') IS NULL OR to_regclass('histgis.c68_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `59` et `68` (les jalons).';
    END IF;
    IF to_regclass('histgis.p93_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `93` — sans lui, les trous A et B se confondent.';
    END IF;
    IF to_regclass('histgis.p96_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `96` — reporter des jalons non jugés reporterait l''OCR.';
    END IF;
    IF to_regclass('histgis.acte_composition') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `72` (acte_composition).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 2. DÉFAIRE LE PASSAGE PRÉCÉDENT, ET PRENDRE LES TÉMOINS AVANT D'ÉCRIRE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p97_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 USING p97_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE p97_trace;
DROP TABLE IF EXISTS p97_qualite;

DROP TABLE IF EXISTS p97_temoin;
CREATE TABLE p97_temoin AS
SELECT (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1940-06-01')                     AS couche_1940,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1950-06-01')                     AS report_1950,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1954-06-01')                     AS jalon_1954,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1968-06-01')                     AS jalon_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'canton') AS total_canton,
       (SELECT count(*) FROM membership WHERE niveau = 'circo')  AS total_circo;

\echo ''
\echo '============================================================'
\echo ' 1941-1967 : LE REPORT ENTRE DEUX BOUTS ATTESTÉS'
\echo '============================================================'
\echo ''
\echo '-- 2. les témoins, pris avant toute écriture'
SELECT * FROM p97_temoin;

-- ---------------------------------------------------------------------------
-- 3. Les textes : l'annexe VII (fenêtre 1954-1968) et le registre
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION pg_temp.norme(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT regexp_replace(
             btrim(regexp_replace(
               translate(upper(coalesce(t, '')),
                         'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-.,()',
                         'AAAAACEEEEIIIINOOOOOUUUUY       '),
               '\s+', ' ', 'g')),
             '\mSAINTE?\M', 'ST', 'g')
$f$;

CREATE OR REPLACE FUNCTION pg_temp.base_canton(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT btrim(regexp_replace(pg_temp.norme(t),
       '( (NORD|SUD|EST|OUEST|CENTRE|CAMPAGNE|VILLE|RIVE|N|S|E|O|NE|NO|SE|SO|CANTON|[0-9]+(ER|E)?|[IVX]+(ER|E)?))+( .*)?$',
       ''))
$f$;

DROP TABLE IF EXISTS pg_temp.p97_annexe;
CREATE TEMP TABLE p97_annexe (dep text, dep_nom text, date_texte text,
                              date_iso date, type text, texte text, page text);
\copy pg_temp.p97_annexe FROM 'cantons/annexe_vii.csv' WITH (FORMAT csv, HEADER true)
DELETE FROM p97_annexe
 WHERE date_iso <  DATE '1940-06-01' OR date_iso >= DATE '1968-01-01'
    OR type IN ('renommage_departement', 'transfert_arr', 'creation_arr',
                'transfert_sp', 'suppression_departement');
UPDATE p97_annexe SET dep = '78' WHERE dep = '78O';
ALTER TABLE p97_annexe ADD COLUMN texte_n text;
UPDATE p97_annexe SET texte_n = ' ' || pg_temp.norme(texte) || ' ';

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM p97_annexe WHERE date_iso >= DATE '1954-06-01';
    IF n < 40 THEN
        RAISE EXCEPTION 'REFUS : % événements de l''annexe VII en 1954-1968, '
            'attendu 47. Le \copy a-t-il lu le bon fichier ? (lancer depuis la racine)', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 4. Les trous, et leur verdict
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS pg_temp.p97_origine;
CREATE TEMP TABLE p97_origine (membership_id bigint PRIMARY KEY, fichier text);
INSERT INTO p97_origine
SELECT DISTINCT ON (cle::bigint) cle::bigint, f
FROM (
          SELECT cle, '68' AS f, 1 AS rang FROM c54_trace WHERE quoi = 'membership'
UNION ALL SELECT cle, '87', 2 FROM seine_canton_trace
UNION ALL SELECT cle, '93', 3 FROM p93_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '59', 4 FROM c68_trace WHERE quoi = 'membership'
UNION ALL SELECT cle, '60', 5 FROM c60_trace WHERE quoi LIKE 'membership%'
UNION ALL SELECT cle, '74', 6 FROM y67_trace WHERE quoi LIKE 'membership%'
) t
WHERE cle ~ '^[0-9]+$'
ORDER BY cle::bigint, rang;

DROP TABLE IF EXISTS p97_trou;
CREATE TABLE p97_trou AS
WITH l AS (
    SELECT m.atom_id, m.membership_id, m.unit_id, m.valid_from, m.valid_to,
           lead(m.membership_id) OVER w AS id_d,
           lead(m.unit_id)       OVER w AS unit_d,
           lead(m.valid_from)    OVER w AS from_d
    FROM   membership m
    WHERE  m.niveau = 'canton'
    WINDOW w AS (PARTITION BY m.atom_id ORDER BY m.valid_from)
)
SELECT l.atom_id,
       a.insee_geofla                         AS insee,
       a.fraction,
       trim(u.dep::text)                      AS dep,
       l.valid_to                             AS valid_from,
       l.from_d                               AS valid_to,
       l.membership_id                        AS id_g,
       l.id_d,
       l.unit_id                              AS unit_g,
       l.unit_d,
       coalesce(og.fichier,
                CASE WHEN l.valid_to = DATE '1941-01-01' THEN '1940'
                     ELSE '?' END)            AS source_g,
       coalesce(od.fichier, '?')              AS source_d,
       CASE WHEN l.valid_to = DATE '1955-01-01' THEN 'A'
            ELSE 'B' END                      AS fenetre
FROM   l
JOIN   atom a ON a.atom_id = l.atom_id
JOIN   unit u ON u.unit_id = l.unit_id AND u.niveau = 'canton'
LEFT   JOIN p97_origine og ON og.membership_id = l.membership_id
LEFT   JOIN p97_origine od ON od.membership_id = l.id_d
WHERE  l.from_d = DATE '1968-01-01'
  AND  l.valid_to IN (DATE '1955-01-01', DATE '1941-01-01');
CREATE INDEX ON p97_trou (atom_id);

ALTER TABLE p97_trou
    ADD COLUMN nomme_acte boolean,
    ADD COLUMN annexe     boolean,
    ADD COLUMN verdict    text;

UPDATE p97_trou t SET nomme_acte = EXISTS (
    SELECT 1 FROM acte_composition c
     WHERE (c.atome = t.atom_id OR c.insee = t.insee)
       AND c.date_acte >= t.valid_from AND c.date_acte < t.valid_to);

UPDATE p97_trou t SET annexe = EXISTS (
    SELECT 1 FROM p97_annexe x
     WHERE x.dep = t.dep AND x.date_iso >= t.valid_from AND x.date_iso < t.valid_to
       AND (   x.texte_n LIKE '% ' || pg_temp.base_canton(
                 (SELECT v.nom FROM unit_version v WHERE v.unit_id = t.unit_g
                   ORDER BY abs(v.valid_from - t.valid_from) LIMIT 1)) || ' %'
            OR x.texte_n LIKE '% ' || pg_temp.base_canton(
                 (SELECT v.nom FROM unit_version v WHERE v.unit_id = t.unit_d
                   ORDER BY abs(v.valid_from - t.valid_to) LIMIT 1)) || ' %'));

UPDATE p97_trou SET verdict = CASE
    WHEN fraction OR atom_id LIKE '%#%'                         THEN 'fraction'
    WHEN source_g NOT IN ('1940', '68', '87')
      OR source_d NOT IN ('59', '60', '74')                     THEN 'bout_inconnu'
    WHEN left(unit_g, 2) IN ('75', '78')
      OR left(unit_d, 2) IN ('75', '78', '91', '92', '93', '94', '95')
      OR left(unit_g, 2) <> left(unit_d, 2)                     THEN 'identites_incomparables'
    WHEN unit_g <> unit_d                                       THEN 'desaccord'
    WHEN nomme_acte                                             THEN 'accord_nomme'
    WHEN annexe                                                 THEN 'accord_canton_annexe'
    ELSE                                                             'accord'
END;

\echo ''
\echo '-- 4. le tamis, trou par trou'
SELECT fenetre, verdict, count(*) AS trous,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p97_trou GROUP BY 1, 2 ORDER BY 1, 4 DESC;

\echo ''
\echo '-- 4 bis. la pente, relue ici (comparables hors fractions)'
\echo '   Attendu (diag du 23 sept.) : A 98,49 %, B 97,73 % ; canton nommé par'
\echo '   l''annexe ~57 % ; commune nommée par un acte ~9 % (A).'
SELECT fenetre,
       CASE WHEN nomme_acte THEN 'commune nommée par un acte'
            WHEN annexe     THEN 'canton nommé par l''annexe VII'
            ELSE                 'aucun texte' END            AS texte,
       count(*)                                               AS trous,
       round(100.0 * count(*) FILTER (WHERE unit_g = unit_d) / count(*), 2) AS pct_accord
FROM   p97_trou
WHERE  verdict IN ('accord', 'accord_nomme', 'accord_canton_annexe', 'desaccord')
GROUP  BY 1, 2 ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 5. CE QUI SERA POSÉ
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS p97_pose;
CREATE TABLE p97_pose AS
SELECT atom_id, unit_g AS unit_id, dep, valid_from, valid_to,
       fenetre, verdict, source_g, source_d, id_g, id_d
FROM   p97_trou
WHERE  verdict IN ('accord', 'accord_canton_annexe');

\echo ''
\echo '-- 5. ce qui va être posé, avant écriture'
SELECT fenetre, verdict, count(*) AS lignes, min(valid_from) AS du,
       max(valid_to) AS au,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p97_pose GROUP BY 1, 2 ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 6. GARDE-FOUS — avant d'écrire, pas après
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p97_pose GROUP BY atom_id HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes (p. ex. %).', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p97_pose
     WHERE valid_from < DATE '1941-01-01' OR valid_to > DATE '1968-01-01';
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) hors de [1941, 1968).', n;
    END IF;

    SELECT count(*), min(p.atom_id) INTO n, ex FROM p97_pose p
     WHERE EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une période déjà occupée (p. ex. %). Le calcul des trous est faux.', n, ex;
    END IF;

    SELECT count(*) INTO n FROM p97_pose WHERE atom_id LIKE '%#%';
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % fraction(s) dans les lignes à poser.', n;
    END IF;

    -- L'alarme de `42` : la mesure du 23 septembre 2026 annonçait
    -- 23 919 + 221 (A) et 6 282 + 40 (B), soit 30 462. Seuil large, parce que
    -- les fichiers voisins bougent ; un saut veut dire que la sélection a
    -- dérivé, pas que l'histoire a changé.
    SELECT count(*) INTO n FROM p97_pose;
    IF n > 36000 OR n < 24000 THEN
        RAISE EXCEPTION 'REFUS : % lignes à poser, attendu de l''ordre de 30 500. La sélection a dérivé : rien n''est posé.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. L'ÉCRITURE
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p97_pose
    RETURNING membership_id
)
INSERT INTO p97_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '-- 7. posé'
SELECT count(*) AS rattachements FROM p97_trace WHERE quoi = 'membership';

-- ---------------------------------------------------------------------------
-- 8. LA QUALITÉ, LIGNE À LIGNE
--
--   fenetre      A (1954 ↔ 1968, treize ans) | B (1940 ↔ 1968, vingt-sept)
--   verdict      accord | accord_canton_annexe
--   q54, q68     la qualité de lecture des deux jalons (`c54_qualite`,
--                `c68_qualite`) ; NULL pour la couche 1940 et `60`/`74`/`87`
--   corrige_96   un des deux bouts a été corrigé par `96`
-- ---------------------------------------------------------------------------
CREATE TABLE p97_qualite AS
SELECT m.membership_id,
       p.atom_id, p.unit_id, p.dep, p.fenetre, p.verdict,
       p.source_g, p.source_d,
       (SELECT q.appariement FROM c54_qualite q WHERE q.membership_id = p.id_g) AS q54,
       (SELECT q.qualite     FROM c68_qualite q WHERE q.membership_id = p.id_d) AS q68,
       EXISTS (SELECT 1 FROM p96_trace x WHERE x.action = 'corrige'
                  AND x.membership_id IN (p.id_g, p.id_d))                  AS corrige_96,
       round((p.valid_to - p.valid_from) / 365.25, 2)                       AS annees_reportees
FROM   p97_pose p
JOIN   membership m ON m.atom_id    = p.atom_id
                   AND m.valid_from = p.valid_from
                   AND m.niveau     = 'canton';
ALTER TABLE p97_qualite ADD PRIMARY KEY (membership_id);
CREATE INDEX p97_qualite_dep_idx ON p97_qualite (dep);

\echo ''
\echo '-- 8. la qualité du report'
SELECT fenetre, verdict, source_g || ' → ' || source_d AS bouts,
       count(*) AS lignes, round(sum(annees_reportees)) AS atome_annees,
       count(*) FILTER (WHERE corrige_96) AS dont_bout_corrige_96
FROM   p97_qualite GROUP BY 1, 2, 3 ORDER BY 1, 4 DESC;

-- ---------------------------------------------------------------------------
-- 9. CE QUE LE TROU GARDE
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 9. ce qui reste vide, par classe'
SELECT fenetre, verdict, count(*) AS trous,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p97_trou WHERE verdict NOT IN ('accord', 'accord_canton_annexe')
GROUP  BY 1, 2 ORDER BY 1, 4 DESC;

-- ---------------------------------------------------------------------------
-- 10. RECETTES — elles doivent toutes valoir zéro, ou le nombre annoncé
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 10 a. un atome à deux cantons à la même date (doit valoir 0)'
SELECT count(*) AS atomes_a_deux_cantons
FROM   membership a JOIN p97_qualite q ON q.membership_id = a.membership_id
JOIN   membership b ON b.atom_id = a.atom_id AND b.niveau = 'canton'
                   AND b.membership_id <> a.membership_id
                   AND b.periode && a.periode;

\echo ''
\echo '-- 10 b. les couches existantes sont-elles intactes ? (écarts à 0)'
SELECT (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1940-06-01') - t.couche_1940            AS ecart_1940,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1954-06-01') - t.jalon_1954             AS ecart_1954,
       (SELECT count(*) FROM membership WHERE niveau = 'canton'
          AND periode @> DATE '1968-06-01') - t.jalon_1968             AS ecart_1968,
       (SELECT count(*) FROM membership WHERE niveau = 'circo') - t.total_circo AS ecart_circo,
       (SELECT count(*) FROM membership WHERE niveau = 'canton') - t.total_canton
         - (SELECT count(*) FROM p97_trace)                            AS ecart_total
FROM   p97_temoin t;

\echo ''
\echo '-- 10 c. toute ligne posée a-t-elle sa qualité ? (doit valoir 0)'
SELECT count(*) AS sans_qualite
FROM   p97_trace t
WHERE  NOT EXISTS (SELECT 1 FROM p97_qualite q WHERE q.membership_id = t.cle::bigint);

\echo ''
\echo '-- 10 d. chaque ligne posée est jointive des deux côtés, au même canton'
\echo '   (doit valoir 0)'
SELECT count(*) AS non_jointives
FROM   p97_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
WHERE  NOT EXISTS (SELECT 1 FROM membership g WHERE g.atom_id = m.atom_id
                     AND g.niveau = 'canton' AND g.valid_to = m.valid_from
                     AND g.unit_id = m.unit_id)
   OR  NOT EXISTS (SELECT 1 FROM membership d WHERE d.atom_id = m.atom_id
                     AND d.niveau = 'canton' AND d.valid_from = m.valid_to
                     AND d.unit_id = m.unit_id);

\echo ''
\echo '-- 10 e. contrôle nommé : Lamastre (07129), 1955-1967 à 0710'
SELECT q.fenetre, q.verdict, q.unit_id, m.valid_from, m.valid_to, q.corrige_96
FROM   p97_qualite q
JOIN   membership m ON m.membership_id = q.membership_id
JOIN   atom a ON a.atom_id = q.atom_id
WHERE  a.insee_geofla = '07129';

\echo ''
\echo '-- 10 f. ce que snapshot répond désormais'
SELECT d AS a_la_date,
       (SELECT count(*) FROM membership m
         WHERE m.niveau = 'canton' AND m.periode @> d::date) AS rattachements
FROM   (VALUES ('1940-06-01'), ('1945-06-01'), ('1950-06-01'), ('1954-06-01'),
               ('1955-06-01'), ('1960-06-01'), ('1965-06-01'), ('1967-06-01'),
               ('1968-06-01')) v(d);
\echo '   1940, 1954 et 1968 ne doivent PAS bouger (§ 10 b). 1945-1950 montent'
\echo '   des atomes de B ; 1955-1967 passent de ZÉRO à l''effectif de A + B.'

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 11. POUR DÉFAIRE, EN TOUT OU EN PARTIE
-- ---------------------------------------------------------------------------
\echo ''
\echo '============================================================'
\echo ' Report posé. Pour retirer les accords dans un canton divisé :'
\echo '   DELETE FROM histgis.membership m USING histgis.p97_qualite q'
\echo '    WHERE q.membership_id = m.membership_id'
\echo '      AND q.verdict = ''accord_canton_annexe'';'
\echo ' Pour ne garder que la fenêtre A (treize ans) : même DELETE sur'
\echo '      q.fenetre = ''B''.'
\echo ' Pour tout défaire : rejouer ce fichier, ou lancer le DELETE du § 2.'
\echo '============================================================'
-- fin du § 97
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 110 — ancien 110_pose_lecture_jo.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e110
-- ============================================================================
-- histgis — trous_reports.sql § 110 : poser dans les TROUS ce que les JO
-- lus le 11 octobre 2026 disent, et rien d'autre
--
--   ESSAI (défaut) :  psql -d histgis -v etape=110 -f sql/trous_reports.sql
--   POSE          :  psql -d histgis -v poser=on -v etape=110 -f sql/trous_reports.sql
--   (depuis la RACINE du dépôt : les \copy sont relatifs au répertoire de lancement)
--
-- Le fichier tourne dans UNE transaction. Sans `-v poser=on`, il calcule tout,
-- affiche tout, et finit par ROLLBACK : la base n'a pas bougé. Avec, COMMIT.
--
-- ÉCRIT DANS `membership`, et seulement dans des TROUS : un intervalle libre
-- entre deux périodes déjà posées du même atome. Rien n'est écrasé ; la
-- contrainte d'exclusion de `membership` le garantirait de toute façon, et la
-- transaction entière tomberait au premier chevauchement.
--
-- Tout ce qui est écrit est tracé dans `p110_trace` ; le § 1 défait le passage
-- précédent avant de juger : le fichier est rejouable seul.
--
-- LES SOURCES
-- ===========
--   cantons/transferts_complement.csv   15 communes changées de canton, 1946-1978
--       (13 lues au JO ; Fressinières 1949 et Champcella 1978 lues dans les
--       tables analytiques, que cantons/transferts_tables.py avait perdues)
--   cantons/composition_complement.csv  73 cantons créés ou recomposés, 1949-1968
--   cantons/corse_1975.csv              la Corse entière au 15 mai 1975 (loi 75-356)
--   cantons/transferts_tables_jo.csv    93 communes changées de canton, 1941-1990,
--       datées par les tables analytiques annuelles du JO (cantons/transferts_tables.py).
--       La table nomme la commune, le canton d'ARRIVÉE, l'année, la page, le plus
--       souvent la date du décret ; la date de PARUTION est estimée par la page
--       (contrôle sur 236 actes connus : écart médian 1 jour, 229 à 7 jours au plus).
--       Elle ne nomme pas le canton de départ : la moitié gauche est posée au
--       canton du bord gauche, sur la foi de la table, qui ne signale aucun autre
--       acte pour cette commune entre les deux bords. Nature : `transfert_table`.
-- Lues au JO : cantons/wikipedia/lecture_jo.md. Confrontées à la base, en
-- lecture seule, par sql/diag/diag_lecture_jo.sql.
--
-- LA DATE D'EFFET — règle C, décidée par Adrien le 11 octobre 2026
-- ================================================================
-- Aucun de ces textes ne fixe sa date d'effet. Deux règles, selon la nature de
-- l'acte, comme la note de `77` les distingue déjà :
--   * RATTACHEMENT d'une commune à un autre canton : aucune élection n'est en
--     jeu ; l'acte vaut le lendemain de sa publication au JO (ce que l'INSEE
--     enregistre pour les cas de 1995, et ce que `77` fait pour Laprade) ;
--   * CRÉATION ou RECOMPOSITION de cantons : la carte doit exister au scrutin
--     qui élit ; l'acte vaut au premier tour du renouvellement qui suit
--     (règle de `75`). `scrutin_cantonal` commence en 1961 : les cinq
--     renouvellements de 1945 à 1958 sont ajoutés ICI, dans une table locale,
--     sans toucher à celle de `75`.
-- Les deux sont des CONVENTIONS, marquées comme telles dans `p110_qualite`.
--
-- CE QUI EST POSÉ, PAR LES BORDS DU TROU
-- ======================================
-- Un trou a un bord gauche (le canton de la période qui le précède) et un bord
-- droit (celui de la période qui le suit). L'acte, à sa date d'effet, coupe le
-- trou en deux moitiés. Chaque moitié n'est posée que si un FAIT la porte :
--   * TRANSFERT : moitié gauche au canton du bord gauche si son nom est celui
--     que le JO donne au canton de DÉPART ; moitié droite au canton du bord
--     droit si son nom est celui du canton d'ARRIVÉE ;
--   * COMPOSITION : moitié droite au canton du bord droit si son nom est celui
--     du canton que le JO compose ; moitié gauche au canton du bord gauche si
--     AUCUN autre acte connu (registre ou complément) ne tombe entre le bord
--     gauche et la date d'effet, dans le département ;
--   * CORSE : la loi donne le canton au 15 mai 1975 ; le trou est posé de bord à
--     bord si les deux bords portent le même NUMÉRO que ce canton (la règle du
--     recodage de 1976, celle de `95`), sinon du bord qui s'accorde jusqu'à
--     l'acte cantonal corse le plus proche de 1975 de ce côté. L'identifiant
--     change au 1er janvier 1976 : 20NN avant, 2ANN / 2BNN après.
-- Un atome qui a DEUX actes dans le même trou n'est pas posé : les moitiés se
-- recouvriraient, et l'ordre des deux changements ne se lit pas dans les bords.
--
-- CE QUI N'EST PAS POSÉ, ET POURQUOI C'EST LISTÉ
-- ==============================================
-- Tout le reste — effet hors du trou, nom qui ne s'accorde pas, place occupée,
-- canton corse sans unité connue (Ajaccio, Bastia, Bonifacio) — est compté au
-- § 6. Toussus-le-Noble et Châteaufort y tomberont : la base les garde à
-- Bièvres en 1971, contre le décret du 21 novembre 1969. C'est une période à
-- défaire, pas un trou à remplir, et ce fichier ne défait que ce qu'il a posé.
-- C'est `trous_reports.sql § 111` qui le fait (11 octobre 2026), pour elles
-- et pour les autres transferts que la base dément ; il passe APRÈS celui-ci.
--
-- Prérequis : `72` (acte_departement), `75` (scrutin_cantonal, acte_effet),
--             et les reports `93`, `95`, `97` joués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?poser}
\else
\set poser off
\endif

BEGIN;

DO $$
BEGIN
    IF to_regclass('histgis.acte_effet') IS NULL OR to_regclass('histgis.scrutin_cantonal') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/72 puis sql/75 d''abord (acte_effet, scrutin_cantonal).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p110_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m
 USING p110_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p110_trace;

-- ---------------------------------------------------------------------------
-- 2. Les lectures, et la normalisation des noms de cantons
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE lj_transfert (
    decret text, date date, dep text, commune text, insee text, nom_ref text, appariement text,
    canton_source text, canton_destination text, legifrance_url text, jo text, date_jo date, source text);
\copy lj_transfert FROM 'cantons/transferts_complement.csv' WITH (FORMAT csv, HEADER true)
\copy lj_transfert FROM 'cantons/transferts_tables_jo.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE lj_compo (
    jo text, decret text, date date, dep text, canton text, nom_texte text, insee text, nom_ref text,
    dep_insee text, appariement text, attribution text, legifrance_url text);
\copy lj_compo FROM 'cantons/composition_complement.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE lj_corse (
    dep text, canton_1975 text, nom_texte text, insee text, nom_ref text, appariement text, jo text, acte text);
\copy lj_corse FROM 'cantons/corse_1975.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE lj_acte (
    cle text, date_signature date, date_publication_jo date, decret text, deps text, objet text,
    categorie text, jo text, page_jo text, legifrance_id text, url text, communes_insee text,
    resume text, source text, a_lire text);
\copy lj_acte FROM 'cantons/decrets_complement.csv' WITH (FORMAT csv, HEADER true)

-- Nom de canton -> suite de mots comparables : majuscules sans accents,
-- chiffres romains et ordinaux ramenés au chiffre, mots vides retirés.
-- « Le Havre-III » et « Le Havre 3e canton » donnent tous deux « HAVRE 3 ».
CREATE FUNCTION pg_temp.k(t text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    s text := upper(coalesce(t, ''));
    r text[] := ARRAY['XIII','13', 'XII','12', 'XI','11', 'IX','9', 'VIII','8', 'VII','7',
                      'VI','6', 'IV','4', 'V','5', 'III','3', 'II','2', 'X','10', 'I','1'];
    i int;
BEGIN
    s := replace(s, 'Œ', 'OE');
    s := translate(s, 'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-.,()',
                      'AAAAACEEEEIIIINOOOOOUUUUY       ');
    s := regexp_replace(s, '\m(LE|LA|LES|L|D|DE|DU|DES|CANTON|SUR|EN|ET)\M', ' ', 'g');
    s := regexp_replace(s, '\mSAINTE?\M', 'ST', 'g');
    FOR i IN 1 .. array_length(r, 1) BY 2 LOOP
        s := regexp_replace(s, '\m' || r[i] || '\M', r[i + 1], 'g');
    END LOOP;
    s := regexp_replace(s, '\m([0-9]+)(ER|EME|E)\M', '\1', 'g');
    RETURN array_remove(string_to_array(btrim(regexp_replace(s, '\s+', ' ', 'g')), ' '), '');
END $f$;

-- Même canton ? Mêmes mots ; ou les mots de l'un sont tous dans l'autre, et
-- ce que l'autre a en plus n'est PAS un qualificatif : « Avesnes-Sud » est
-- bien « Avesnes-sur-Helpe-Sud », mais « Lens » n'est pas « Lens-Est ».
CREATE FUNCTION pg_temp.meme(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text[] := pg_temp.k(a);
    y text[] := pg_temp.k(b);
    q text[] := ARRAY['NORD','SUD','EST','OUEST','CENTRE','NE','NO','SE','SO','CAMPAGNE','VILLE',
                      '1','2','3','4','5','6','7','8','9','10','11','12','13'];
    reste text[];
BEGIN
    IF cardinality(x) = 0 OR cardinality(y) = 0 THEN RETURN false; END IF;
    IF x <@ y AND y <@ x THEN RETURN true; END IF;
    IF x <@ y THEN
        reste := ARRAY(SELECT e FROM unnest(y) e WHERE e <> ALL (x));
    ELSIF y <@ x THEN
        reste := ARRAY(SELECT e FROM unnest(x) e WHERE e <> ALL (y));
    ELSE
        RETURN false;
    END IF;
    RETURN NOT (reste && q);
END $f$;

-- tous les noms qu'une unité a portés
CREATE TEMP VIEW lj_noms AS
SELECT unit_id, nom FROM unit WHERE niveau = 'canton' AND nom IS NOT NULL
UNION
SELECT unit_id, nom FROM unit_version WHERE nom IS NOT NULL;

-- ---------------------------------------------------------------------------
-- 3. La date d'effet (règle C)
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE lj_scrutin (tour1 date PRIMARY KEY);
INSERT INTO lj_scrutin SELECT tour1 FROM scrutin_cantonal;
INSERT INTO lj_scrutin VALUES   -- renouvellements des conseils généraux, premiers tours
    ('1945-09-23'), ('1949-03-20'), ('1951-10-07'), ('1955-04-17'), ('1958-04-20')
ON CONFLICT DO NOTHING;

-- les événements : une commune, un acte, une date d'effet, un canton nommé
CREATE TEMP TABLE lj_evt AS
SELECT CASE WHEN t.source LIKE 'table analytique%' THEN 'transfert_table' ELSE 'transfert' END::text AS nature,
       t.jo, t.date AS date_acte, t.dep, t.insee, t.commune AS nom,
       t.canton_source AS canton_avant, t.canton_destination AS canton_apres,
       (t.date_jo + 1) AS effet, 'lendemain de la publication'::text AS regle_effet
FROM   lj_transfert t
UNION ALL
SELECT 'composition', c.jo, c.date, c.dep, c.insee, c.nom_texte, NULL, c.canton,
       (SELECT min(s.tour1) FROM lj_scrutin s WHERE s.tour1 >= c.date),
       'premier tour du renouvellement suivant'
FROM   lj_compo c
WHERE  c.insee <> '' AND c.appariement <> 'fraction seule'
  AND  NOT EXISTS (SELECT 1 FROM lj_transfert t WHERE t.insee = c.insee AND t.date = c.date);

ALTER TABLE lj_evt ADD COLUMN atom_id text;
UPDATE lj_evt e SET atom_id = (SELECT a.atom_id FROM atom a
                                WHERE a.insee_geofla = e.insee AND NOT a.fraction
                                ORDER BY a.atom_id LIMIT 1);

\echo ''
\echo '-- 3. événements lus'
SELECT nature, count(*) AS communes, count(atom_id) AS avec_atome,
       min(effet) AS premier_effet, max(effet) AS dernier_effet
FROM   lj_evt GROUP BY nature;

-- ---------------------------------------------------------------------------
-- 4. Les trous intérieurs, et ceux qui contiennent une date d'effet
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE lj_trou AS
WITH l AS (
    SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to,
           lag(m.unit_id)  OVER w AS unit_g,
           lag(m.valid_to) OVER w AS g
    FROM   membership m
    WHERE  m.niveau = 'canton'
      AND  m.atom_id IN (SELECT atom_id FROM lj_evt
                         UNION SELECT a.atom_id FROM atom a JOIN lj_corse k ON k.insee = a.insee_geofla
                                WHERE NOT a.fraction)
    WINDOW w AS (PARTITION BY m.atom_id ORDER BY m.valid_from)
)
SELECT atom_id, g AS valid_from, valid_from AS valid_to, unit_g, unit_id AS unit_d
FROM   l WHERE g IS NOT NULL AND g < valid_from;

CREATE TEMP TABLE lj_evt_trou AS
SELECT e.*, h.valid_from AS g, h.valid_to AS d, h.unit_g, h.unit_d
FROM   lj_evt e
LEFT   JOIN lj_trou h ON h.atom_id = e.atom_id AND h.valid_from < e.effet AND e.effet < h.valid_to;

-- deux actes dans le même trou : on n'y touche pas
ALTER TABLE lj_evt_trou ADD COLUMN plusieurs boolean;
UPDATE lj_evt_trou x SET plusieurs = (
    SELECT count(*) > 1 FROM lj_evt_trou y
     WHERE y.atom_id = x.atom_id AND y.g = x.g AND y.d = x.d);

-- les noms aux bords
ALTER TABLE lj_evt_trou ADD COLUMN accord_g boolean, ADD COLUMN accord_d boolean,
                        ADD COLUMN autre_acte_g boolean;
-- Le nom comparé est celui que l'unité porte PENDANT la moitié à poser.
-- Un même code a servi à deux cantons sans rapport (7803 : Aulnay-sous-Bois
-- en Seine-et-Oise, puis La Celle-Saint-Cloud dans les Yvelines) ; comparer à
-- tous ses noms avait fait poser le canton de 1967 sur 1964.
--   * si des versions de l'unité couvrent la moitié, TOUTES doivent porter le
--     nom du JO — une seule qui le contredit, et on ne pose pas ;
--   * si aucune ne la couvre (les versions s'arrêtent souvent en 1940 et
--     reprennent en 1999), on prend la version la plus proche du BORD, celle
--     que la base montre de l'autre côté du trou ;
--   * une unité sans aucune version retombe sur `unit.nom`.
CREATE FUNCTION pg_temp.nomme(u text, de date, a date, bord date, jo text) RETURNS boolean
LANGUAGE plpgsql STABLE AS $f$
DECLARE
    n_couvre int;
    n_accord int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = u) THEN
        RETURN EXISTS (SELECT 1 FROM unit n WHERE n.unit_id = u AND n.niveau = 'canton'
                          AND pg_temp.meme(n.nom, jo));
    END IF;
    SELECT count(*), count(*) FILTER (WHERE pg_temp.meme(v.nom, jo))
      INTO n_couvre, n_accord
      FROM unit_version v WHERE v.unit_id = u AND v.periode && daterange(de, a);
    IF n_couvre > 0 THEN
        RETURN n_accord = n_couvre;
    END IF;
    -- Le code a-t-il porté un AUTRE nom juste avant la moitié, depuis 1941 ?
    -- C'est le cas des codes de Seine-et-Oise repris par les Yvelines : 7803
    -- est Aulnay-sous-Bois jusqu'en 1940 et La Celle-Saint-Cloud après 1967 ;
    -- le poser en 1964 sous le second nom serait le confondre avec le premier.
    -- Les versions closes avant 1941 (Belfort sous un code du Haut-Rhin
    -- avant 1871) ne comptent pas.
    IF EXISTS (SELECT 1 FROM unit_version v
                WHERE v.unit_id = u AND v.valid_to <= de AND v.valid_to >= DATE '1941-01-01'
                  AND v.valid_to = (SELECT max(w.valid_to) FROM unit_version w
                                     WHERE w.unit_id = u AND w.valid_to <= de)
                  AND NOT pg_temp.meme(v.nom, jo)) THEN
        RETURN false;
    END IF;
    RETURN EXISTS (
        SELECT 1 FROM (
            SELECT v.nom,
                   rank() OVER (ORDER BY CASE WHEN v.periode @> bord THEN 0
                                              WHEN bord < v.valid_from THEN v.valid_from - bord
                                              ELSE bord - v.valid_to + 1 END) AS r
            FROM unit_version v WHERE v.unit_id = u) z
        WHERE z.r = 1 AND pg_temp.meme(z.nom, jo));
END $f$;

UPDATE lj_evt_trou x SET
    accord_g = x.canton_avant IS NOT NULL AND x.g IS NOT NULL
               AND pg_temp.nomme(x.unit_g, x.g, x.effet, x.g - 1, x.canton_avant),
    accord_d = x.g IS NOT NULL AND pg_temp.nomme(x.unit_d, x.effet, x.d, x.d, x.canton_apres);

-- Les actes connus, par département : le registre (date d'effet de `75`) et
-- le complément (date de signature, faute de mieux — plus tôt que l'effet,
-- donc plus prudent pour borner).
CREATE TEMP TABLE lj_acte_dep AS
SELECT d.dep, f.date_effet AS quand, f.legifrance_id AS acte
FROM   acte_effet f JOIN acte_departement d ON d.legifrance_id = f.legifrance_id
WHERE  f.date_effet IS NOT NULL
UNION
SELECT unnest(string_to_array(a.deps, ' ')), a.date_signature, a.cle
FROM   lj_acte a
WHERE  a.categorie IN ('composition', 'departement');

-- Moitié gauche : un autre acte entre le bord gauche et l'effet ?
-- Moitié droite : combien d'actes entre l'effet et le bord droit, et le premier ?
-- Un seul acte ne peut pas faire sortir puis rentrer une commune : avec zéro
-- ou un, la moitié droite va jusqu'au bord. Avec deux ou plus, elle s'arrête
-- au premier — la continuité jusque-là est la règle du registre (`79`, `81`).
ALTER TABLE lj_evt_trou ADD COLUMN n_apres int, ADD COLUMN acte_suivant date;
UPDATE lj_evt_trou x SET
    autre_acte_g = x.g IS NOT NULL AND EXISTS (
        SELECT 1 FROM lj_acte_dep a WHERE a.dep = x.dep AND a.quand > x.g AND a.quand < x.date_acte),
    n_apres = (SELECT count(*) FROM lj_acte_dep a
                WHERE a.dep = x.dep AND a.quand > x.effet AND a.quand < x.d),
    acte_suivant = (SELECT min(a.quand) FROM lj_acte_dep a
                     WHERE a.dep = x.dep AND a.quand > x.effet AND a.quand < x.d);

-- ---------------------------------------------------------------------------
-- 5. Ce qui sera posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p110_pose (
    atom_id text, unit_id text, valid_from date, valid_to date,
    source text, fondement text, insee text, nom text, date_acte date, effet date, regle_effet text);

-- 5 a. transferts et compositions, moitié par moitié
INSERT INTO p110_pose
SELECT x.atom_id, x.unit_g, x.g, x.effet, x.nature,
       CASE x.nature WHEN 'transfert' THEN 'bord gauche = canton de départ du JO'
                     WHEN 'transfert_table' THEN 'bord gauche = canton de la base avant l''acte (la table ne nomme que l''arrivée)'
                     ELSE 'bord gauche, aucun autre acte avant l''effet' END,
       x.insee, x.nom, x.date_acte, x.effet, x.regle_effet
FROM   lj_evt_trou x
WHERE  x.g IS NOT NULL AND NOT x.plusieurs
  AND  (   (x.nature IN ('transfert', 'transfert_table') AND x.accord_g)
        OR (x.nature = 'composition' AND NOT x.autre_acte_g AND (x.accord_d OR x.unit_g = x.unit_d)))
UNION ALL
SELECT x.atom_id, x.unit_d, x.effet,
       CASE WHEN x.n_apres <= 1 THEN x.d ELSE x.acte_suivant END, x.nature,
       CASE WHEN x.n_apres <= 1 THEN 'bord droit = canton nommé par le JO, jusqu''au bord'
            ELSE 'bord droit = canton nommé par le JO, jusqu''à l''acte suivant' END,
       x.insee, x.nom, x.date_acte, x.effet, x.regle_effet
FROM   lj_evt_trou x
WHERE  x.g IS NOT NULL AND NOT x.plusieurs AND x.accord_d;

-- 5 b. la Corse
CREATE TEMP TABLE lj_corse_unite AS          -- canton de la loi -> unité, par ses communes placées
SELECT k.canton_1975, mode() WITHIN GROUP (ORDER BY m.unit_id) AS unite,
       count(DISTINCT m.unit_id) AS unites
FROM   lj_corse k
JOIN   atom a       ON a.insee_geofla = k.insee AND NOT a.fraction
JOIN   membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> DATE '1975-05-15'
GROUP  BY k.canton_1975;

CREATE TEMP TABLE lj_corse_trou AS
SELECT k.canton_1975, k.insee, k.nom_texte, a.atom_id, h.valid_from AS g, h.valid_to AS d,
       h.unit_g, h.unit_d, u.unite, u.unites, substr(u.unite, 3) AS num,
       CASE WHEN k.insee LIKE '2A%' THEN '2A' ELSE '2B' END AS dep_1976
FROM   lj_corse k
JOIN   atom a          ON a.insee_geofla = k.insee AND NOT a.fraction
JOIN   lj_trou h       ON h.atom_id = a.atom_id AND h.valid_from <= DATE '1975-05-15' AND DATE '1975-05-15' < h.valid_to
LEFT   JOIN lj_corse_unite u ON u.canton_1975 = k.canton_1975;

-- bornes : l'acte cantonal corse le plus proche de 1975, de chaque côté
CREATE TEMP TABLE lj_corse_acte AS
SELECT f.date_effet
FROM   acte_effet f JOIN acte_departement d ON d.legifrance_id = f.legifrance_id
WHERE  d.dep IN ('20', '2A', '2B') AND f.date_effet IS NOT NULL;

CREATE TEMP TABLE lj_corse_intervalle AS
SELECT t.*,
       (substr(t.unit_g, 3) = t.num AND t.unit_g ~ '^(20|2A|2B)') AS accord_g,
       (substr(t.unit_d, 3) = t.num AND t.unit_d ~ '^(20|2A|2B)') AS accord_d,
       (SELECT max(date_effet) FROM lj_corse_acte WHERE date_effet <= DATE '1975-05-15') AS acte_avant,
       (SELECT min(date_effet) FROM lj_corse_acte WHERE date_effet >  DATE '1975-05-15') AS acte_apres,
       -- un seul acte entre un bord et la loi ne peut pas faire sortir puis
       -- rentrer la commune ; deux le pourraient : on ne pose alors pas ce côté.
       (SELECT count(*) FROM lj_corse_acte WHERE date_effet > t.g AND date_effet <= DATE '1975-05-15') AS n_avant,
       (SELECT count(*) FROM lj_corse_acte WHERE date_effet > DATE '1975-05-15' AND date_effet < t.d) AS n_apres
FROM   lj_corse_trou t
WHERE  t.unites = 1;

UPDATE lj_corse_intervalle SET accord_g = false WHERE accord_g AND n_avant > 1;
UPDATE lj_corse_intervalle SET accord_d = false WHERE accord_d AND n_apres > 1;

CREATE TEMP TABLE lj_corse_pose AS
SELECT i.*,
       CASE WHEN i.accord_g AND i.accord_d THEN i.g
            WHEN i.accord_g                 THEN i.g
            WHEN i.accord_d                 THEN greatest(i.g, i.acte_avant) END AS de,
       CASE WHEN i.accord_g AND i.accord_d THEN i.d
            WHEN i.accord_g                 THEN least(i.d, coalesce(i.acte_apres, i.d))
            WHEN i.accord_d                 THEN i.d END AS a,
       CASE WHEN i.accord_g AND i.accord_d THEN 'les deux bords portent le numéro du canton de la loi'
            WHEN i.accord_g                 THEN 'bord gauche = canton de la loi, jusqu''à l''acte suivant'
            WHEN i.accord_d                 THEN 'bord droit = canton de la loi, depuis l''acte précédent' END AS fondement
FROM   lj_corse_intervalle i
WHERE  i.accord_g OR i.accord_d;

-- coupure au recodage du 1er janvier 1976
INSERT INTO p110_pose
SELECT p.atom_id, '20' || p.num, p.de, least(p.a, DATE '1976-01-01'), 'corse_1975', p.fondement,
       p.insee, p.nom_texte, DATE '1975-05-15', NULL::date, NULL::text
FROM   lj_corse_pose p
WHERE  p.de < least(p.a, DATE '1976-01-01')
  AND  EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = '20' || p.num AND u.niveau = 'canton')
UNION ALL
SELECT p.atom_id, p.dep_1976 || p.num, greatest(p.de, DATE '1976-01-01'), p.a, 'corse_1975', p.fondement,
       p.insee, p.nom_texte, DATE '1975-05-15', NULL::date, NULL::text
FROM   lj_corse_pose p
WHERE  greatest(p.de, DATE '1976-01-01') < p.a
  AND  EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.dep_1976 || p.num AND u.niveau = 'canton');

-- 5 c. on ne pose ni intervalle vide, ni unité absente
DELETE FROM p110_pose WHERE valid_from IS NULL OR valid_to IS NULL OR valid_from >= valid_to OR unit_id IS NULL;

-- Les deux moitiés d'un même trou restent deux lignes, même au même canton :
-- elles ne portent pas le même fondement. Seuls les doublons exacts tombent.
CREATE TEMP TABLE p110_pose_f AS
SELECT DISTINCT ON (atom_id, unit_id, valid_from, valid_to)
       row_number() OVER () AS n, *
FROM   p110_pose
ORDER  BY atom_id, unit_id, valid_from, valid_to;

DO $$
DECLARE n bigint;
BEGIN
    -- Deux lignes d'un même atome qui se recouvrent : la construction par
    -- trous ne doit jamais en produire. On s'arrête plutôt que de laisser la
    -- contrainte d'exclusion le dire à mi-chemin.
    SELECT count(*) INTO n FROM p110_pose_f a JOIN p110_pose_f b
      ON a.atom_id = b.atom_id AND a.n < b.n
     AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);
    IF n > 0 THEN RAISE EXCEPTION '% paires de périodes posées se recouvrent : rien n''est écrit.', n; END IF;
END $$;

\echo ''
\echo '-- 5. à poser'
SELECT source, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       sum(valid_to - valid_from) / 365 AS atome_annees, min(valid_from) AS du, max(valid_to) AS au
FROM   p110_pose_f GROUP BY source ORDER BY source;

INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p110_pose_f;
-- la trace, par la clé naturelle (une période par atome et par canton)
INSERT INTO p110_trace (quoi, cle)
SELECT 'membership', m.membership_id::text
FROM   membership m JOIN p110_pose_f p
  ON   p.atom_id = m.atom_id AND p.unit_id = m.unit_id AND m.niveau = 'canton'
 AND   p.valid_from = m.valid_from AND p.valid_to = m.valid_to;

DROP TABLE IF EXISTS p110_qualite;
CREATE TABLE p110_qualite AS
SELECT m.membership_id, p.atom_id, p.insee, p.nom, p.unit_id, p.valid_from, p.valid_to,
       p.source, p.fondement, p.date_acte, p.effet, p.regle_effet,
       (p.regle_effet IS NOT NULL) AS date_conventionnelle
FROM   p110_pose_f p
JOIN   membership m ON m.atom_id = p.atom_id AND m.unit_id = p.unit_id AND m.niveau = 'canton'
                   AND m.valid_from = p.valid_from AND m.valid_to = p.valid_to;

-- ---------------------------------------------------------------------------
-- 6. Ce qui n'est pas posé, et pourquoi
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. transferts et compositions : la raison, commune par commune'
SELECT x.nature,
       CASE WHEN x.atom_id IS NULL                       THEN 'pas d''atome entier pour ce code'
            WHEN x.g IS NULL AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = x.atom_id
                                           AND m.niveau = 'canton' AND m.periode @> x.effet)
                                                          THEN 'place occupée à la date d''effet'
            WHEN x.g IS NULL                              THEN 'pas de trou intérieur à la date d''effet'
            WHEN x.plusieurs                              THEN 'deux actes dans le même trou'
            WHEN NOT x.accord_d AND NOT coalesce(x.accord_g, false)
                                                          THEN 'aucun bord ne porte le nom du JO'
            ELSE 'posé (au moins une moitié)' END        AS issue,
       count(*) AS communes
FROM   lj_evt_trou x
GROUP  BY 1, 2 ORDER BY 1, 3 DESC;

\echo ''
\echo '   le détail, événement par événement : sorties/p110_evenements.csv'
\copy (SELECT x.nature, x.dep, x.insee, x.nom, x.date_acte, x.effet, x.canton_avant, x.canton_apres, x.g, x.d, x.unit_g, (SELECT string_agg(DISTINCT n.nom, ' / ') FROM lj_noms n WHERE n.unit_id = x.unit_g) AS noms_g, x.unit_d, (SELECT string_agg(DISTINCT n.nom, ' / ') FROM lj_noms n WHERE n.unit_id = x.unit_d) AS noms_d, x.accord_g, x.accord_d, x.autre_acte_g, x.n_apres, x.acte_suivant, x.plusieurs, (SELECT m.unit_id FROM membership m WHERE m.atom_id = x.atom_id AND m.niveau = 'canton' AND m.periode @> x.effet LIMIT 1) AS unite_a_l_effet, (SELECT string_agg(DISTINCT n.nom, ' / ') FROM lj_noms n JOIN membership m ON m.unit_id = n.unit_id WHERE m.atom_id = x.atom_id AND m.niveau = 'canton' AND m.periode @> x.effet) AS noms_a_l_effet, EXISTS (SELECT 1 FROM p110_pose_f p WHERE p.atom_id = x.atom_id AND p.source = x.nature) AS pose FROM lj_evt_trou x ORDER BY x.nature, x.dep, x.date_acte, x.nom) TO 'sorties/p110_evenements.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT atom_id, unit_id, (SELECT string_agg(DISTINCT n.nom, ' / ') FROM lj_noms n WHERE n.unit_id = p.unit_id) AS noms, valid_from, valid_to, source, fondement, insee, nom, date_acte, effet, regle_effet FROM p110_pose_f p ORDER BY source, insee, valid_from) TO 'sorties/p110_pose.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 6 bis. Corse : communes sans canton au 15 mai 1975, et leur sort'
SELECT CASE WHEN t.unite IS NULL   THEN 'canton de la loi sans unité connue (Ajaccio, Bastia, Bonifacio)'
            WHEN t.unites > 1      THEN 'canton de la loi éclaté en base'
            WHEN p.atom_id IS NULL THEN 'aucun bord ne porte le numéro du canton'
            ELSE 'posé' END AS issue,
       count(*) AS communes
FROM   lj_corse_trou t
LEFT   JOIN lj_corse_pose p ON p.atom_id = t.atom_id
GROUP  BY 1 ORDER BY 2 DESC;

-- ---------------------------------------------------------------------------
-- 7. Fin : COMMIT seulement si on l'a demandé
-- ---------------------------------------------------------------------------
\if :poser
\echo ''
\echo '== POSÉ (COMMIT). Défaire : rejouer ce fichier, puis supprimer les lignes de p110_trace.'
COMMIT;
\else
\echo ''
\echo '== ESSAI : rien n''est écrit (ROLLBACK). Pour poser : -v poser=on'
ROLLBACK;
\endif
-- fin du § 110
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 111 — ancien 111_corrige_transferts.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e111
-- ============================================================================
-- histgis — trous_reports.sql § 111 : corriger les périodes que les
-- transferts lus au JO et dans ses tables DÉMENTENT
--
--   ESSAI (défaut) :  psql -d histgis -v etape=111 -f sql/trous_reports.sql
--   CORRECTION     :  psql -d histgis -v poser=on -v etape=111 -f sql/trous_reports.sql
--   DÉFAIRE SEUL   :  psql -d histgis -v defaire=on -v etape=111 -f sql/trous_reports.sql
--   (depuis la RACINE du dépôt : les \copy sont relatifs au répertoire de lancement)
--
-- À jouer APRÈS 110. Une seule transaction : sans `-v poser=on`, tout est
-- calculé, affiché, puis ROLLBACK ; avec, COMMIT.
--
-- POURQUOI
-- ========
-- 110 ne remplit que des trous. Quand la base a déjà une période à la date
-- d'effet d'un transfert (« place occupée »), 110 s'abstient. Ce fichier
-- regarde ces cas-là, et deux seulement :
--
--   A. la base garde la commune dans son canton de DÉPART après l'acte
--      (Toussus-le-Noble et Châteaufort à Bièvres après le décret du
--      21 novembre 1969 ; Milizac à Plabennec après 1971…). La période est
--      COUPÉE à la date d'effet ; la suite est posée au canton d'ARRIVÉE ;
--   B. la base met la commune dans son canton d'ARRIVÉE avant l'acte
--      (Prémontré, Arrans…). La période est RACCOURCIE : elle commence à la
--      date d'effet ; ce qui précède est posé au canton de DÉPART.
--
-- Tout le reste est listé et laissé : période posée par 110 (rien à
-- corriger), base d'accord à la date près, canton de la base qui n'est ni le
-- départ ni l'arrivée (Orgerus, 7815), commune à plusieurs transferts.
--
-- LES BORNES DE CE QUI EST POSÉ
-- =============================
-- Comme 110, la continuité ne se suppose que là où aucun autre acte connu du
-- département (registre `acte_effet`, complément) ne tombe :
--   A. la suite au canton d'arrivée va jusqu'à la fin de l'ancienne période si
--      aucun acte n'y tombe, ou un seul et que la période suivante est déjà au
--      canton d'arrivée ; sinon jusqu'au premier acte. Au-delà : un trou.
--      Un trou est plus juste qu'une période que le JO dément.
--   B. ce qui précède, au canton de départ, part du début de l'ancienne
--      période si aucun acte n'y tombe, ou un seul et que la période
--      précédente est déjà au canton de départ ; sinon du dernier acte avant
--      le transfert. En deçà : un trou.
-- Le canton d'arrivée (A) ou de départ (B) est l'unité voisine si son nom
-- s'accorde, sinon la seule unité du département qui porte ce nom à la date ;
-- s'il n'y en a pas une et une seule, on ne corrige pas.
--
-- Date d'effet : règle C, celle de 110 — le lendemain de la parution. Pour
-- les transferts des tables, la parution est estimée par la page (écart
-- médian d'un jour) : une période qui commence moins de 15 jours avant
-- l'effet estimé est tenue pour d'accord, et laissée.
--
-- TRACE ET RETOUR ARRIÈRE
-- =======================
-- `p111_trace` garde, pour chaque période modifiée, ses bornes d'avant, et
-- l'identifiant de chaque période insérée. Le § 1 rend à la base son état
-- d'avant le passage précédent : le fichier est rejouable seul.
-- ATTENTION : une période modifiée ici peut venir d'un report (79, 81, 93,
-- 95, 97 ; la colonne `provenance` le dit). Rejouer ce report ensuite la
-- remettrait en cause : après un rebuild, 110 puis 111 viennent en dernier.
-- Pour rejouer 110 : défaire 111 d'abord (`-v defaire=on`), jouer 110, puis
-- 111. Sinon 110 peut remplir les trous que 111 a laissés, et le retour
-- arrière de 111 buterait sur eux (la transaction tomberait, sans dommage).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?poser}
\else
\set poser off
\endif
\if :{?defaire}
\else
\set defaire off
\endif

BEGIN;

DO $$
BEGIN
    IF to_regclass('histgis.acte_effet') IS NULL OR to_regclass('histgis.p110_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/75 puis sql/110 d''abord.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p111_trace (
    quoi          text   NOT NULL CHECK (quoi IN ('modifie', 'insere')),
    membership_id bigint NOT NULL,
    ancien_from   date,
    ancien_to     date,
    pose          timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p111_trace t
 WHERE t.quoi = 'insere' AND t.membership_id = m.membership_id;
UPDATE membership m SET valid_from = t.ancien_from, valid_to = t.ancien_to
  FROM p111_trace t
 WHERE t.quoi = 'modifie' AND t.membership_id = m.membership_id;
TRUNCATE p111_trace;
DROP TABLE IF EXISTS p111_qualite;

\if :defaire
\echo '== 111 DÉFAIT (COMMIT) : périodes rendues à leurs bornes d''avant, insertions retirées.'
COMMIT;
\q
\endif

-- ---------------------------------------------------------------------------
-- 2. Les transferts (les deux lectures de 110), les noms
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE c_transfert (
    decret text, date date, dep text, commune text, insee text, nom_ref text, appariement text,
    canton_source text, canton_destination text, legifrance_url text, jo text, date_jo date, source text);
\copy c_transfert FROM 'cantons/transferts_complement.csv' WITH (FORMAT csv, HEADER true)
\copy c_transfert FROM 'cantons/transferts_tables_jo.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE c_acte (
    cle text, date_signature date, date_publication_jo date, decret text, deps text, objet text,
    categorie text, jo text, page_jo text, legifrance_id text, url text, communes_insee text,
    resume text, source text, a_lire text);
\copy c_acte FROM 'cantons/decrets_complement.csv' WITH (FORMAT csv, HEADER true)

-- mêmes fonctions de nom que 110
CREATE FUNCTION pg_temp.k(t text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    s text := upper(coalesce(t, ''));
    r text[] := ARRAY['XIII','13', 'XII','12', 'XI','11', 'IX','9', 'VIII','8', 'VII','7',
                      'VI','6', 'IV','4', 'V','5', 'III','3', 'II','2', 'X','10', 'I','1'];
    i int;
BEGIN
    s := replace(s, 'Œ', 'OE');
    s := translate(s, 'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-.,()',
                      'AAAAACEEEEIIIINOOOOOUUUUY       ');
    s := regexp_replace(s, '\m(LE|LA|LES|L|D|DE|DU|DES|CANTON|SUR|EN|ET)\M', ' ', 'g');
    s := regexp_replace(s, '\mSAINTE?\M', 'ST', 'g');
    FOR i IN 1 .. array_length(r, 1) BY 2 LOOP
        s := regexp_replace(s, '\m' || r[i] || '\M', r[i + 1], 'g');
    END LOOP;
    s := regexp_replace(s, '\m([0-9]+)(ER|EME|E)\M', '\1', 'g');
    RETURN array_remove(string_to_array(btrim(regexp_replace(s, '\s+', ' ', 'g')), ' '), '');
END $f$;

CREATE FUNCTION pg_temp.meme(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text[] := pg_temp.k(a);
    y text[] := pg_temp.k(b);
    q text[] := ARRAY['NORD','SUD','EST','OUEST','CENTRE','NE','NO','SE','SO','CAMPAGNE','VILLE',
                      '1','2','3','4','5','6','7','8','9','10','11','12','13'];
    reste text[];
BEGIN
    IF cardinality(x) = 0 OR cardinality(y) = 0 THEN RETURN false; END IF;
    IF x <@ y AND y <@ x THEN RETURN true; END IF;
    IF x <@ y THEN
        reste := ARRAY(SELECT e FROM unnest(y) e WHERE e <> ALL (x));
    ELSIF y <@ x THEN
        reste := ARRAY(SELECT e FROM unnest(x) e WHERE e <> ALL (y));
    ELSE
        RETURN false;
    END IF;
    RETURN NOT (reste && q);
END $f$;

-- le nom que porte l'unité PENDANT [de, a) — règle de 110, voir son § 4
CREATE FUNCTION pg_temp.nomme(u text, de date, a date, bord date, jo text) RETURNS boolean
LANGUAGE plpgsql STABLE AS $f$
DECLARE
    n_couvre int;
    n_accord int;
BEGIN
    IF u IS NULL OR jo IS NULL THEN RETURN false; END IF;
    IF NOT EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = u) THEN
        RETURN EXISTS (SELECT 1 FROM unit n WHERE n.unit_id = u AND n.niveau = 'canton'
                          AND pg_temp.meme(n.nom, jo));
    END IF;
    SELECT count(*), count(*) FILTER (WHERE pg_temp.meme(v.nom, jo))
      INTO n_couvre, n_accord
      FROM unit_version v WHERE v.unit_id = u AND v.periode && daterange(de, a);
    IF n_couvre > 0 THEN
        RETURN n_accord = n_couvre;
    END IF;
    IF EXISTS (SELECT 1 FROM unit_version v
                WHERE v.unit_id = u AND v.valid_to <= de AND v.valid_to >= DATE '1941-01-01'
                  AND v.valid_to = (SELECT max(w.valid_to) FROM unit_version w
                                     WHERE w.unit_id = u AND w.valid_to <= de)
                  AND NOT pg_temp.meme(v.nom, jo)) THEN
        RETURN false;
    END IF;
    RETURN EXISTS (
        SELECT 1 FROM (
            SELECT v.nom,
                   rank() OVER (ORDER BY CASE WHEN v.periode @> bord THEN 0
                                              WHEN bord < v.valid_from THEN v.valid_from - bord
                                              ELSE bord - v.valid_to + 1 END) AS r
            FROM unit_version v WHERE v.unit_id = u) z
        WHERE z.r = 1 AND pg_temp.meme(z.nom, jo));
END $f$;

-- la seule unité du département qui porte ce nom à cette date, ou NULL
CREATE FUNCTION pg_temp.unite_nommee(d text, jo text, quand date) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT CASE WHEN count(*) = 1 THEN min(u.unit_id) END
    FROM   unit u
    WHERE  u.niveau = 'canton' AND u.dep = d
      AND  pg_temp.nomme(u.unit_id, quand, quand + 1, quand, jo);
$f$;

-- d'où vient une période : les tables de qualité des reports et de 110
CREATE FUNCTION pg_temp.provenance(id bigint) RETURNS text
LANGUAGE plpgsql STABLE AS $f$
DECLARE
    t text;
    ok boolean;
    r text := '';
BEGIN
    FOR t IN SELECT c.table_name FROM information_schema.columns c
              WHERE c.table_schema = 'histgis' AND c.column_name = 'membership_id'
                AND c.table_name ~ '^p[0-9]+_qualite$' ORDER BY c.table_name LOOP
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM histgis.%I WHERE membership_id = $1)', t)
           INTO ok USING id;
        IF ok THEN r := r || ' ' || split_part(t, '_', 1); END IF;
    END LOOP;
    RETURN coalesce(nullif(btrim(r), ''), 'base');
END $f$;

-- les actes connus, par département (comme 110)
CREATE TEMP TABLE c_acte_dep AS
SELECT d.dep, f.date_effet AS quand
FROM   acte_effet f JOIN acte_departement d ON d.legifrance_id = f.legifrance_id
WHERE  f.date_effet IS NOT NULL
UNION
SELECT unnest(string_to_array(a.deps, ' ')), a.date_signature
FROM   c_acte a
WHERE  a.categorie IN ('composition', 'departement');

-- ---------------------------------------------------------------------------
-- 3. Les transferts, et la période de la base à leur date d'effet
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE c_evt AS
SELECT CASE WHEN t.source LIKE 'table analytique%' THEN 'transfert_table' ELSE 'transfert' END AS nature,
       t.dep, t.insee, t.commune AS nom, t.date AS date_acte, t.date_jo + 1 AS effet,
       t.canton_source AS canton_avant, t.canton_destination AS canton_apres, t.jo,
       (SELECT a.atom_id FROM atom a WHERE a.insee_geofla = t.insee AND NOT a.fraction
         ORDER BY a.atom_id LIMIT 1) AS atom_id
FROM   c_transfert t;

CREATE TEMP TABLE c_cas AS
SELECT e.*,
       (SELECT count(*) FROM c_evt f WHERE f.atom_id = e.atom_id) > 1 AS plusieurs,
       m.membership_id AS p_id, m.unit_id AS p_unit, m.valid_from AS p_from, m.valid_to AS p_to,
       pg_temp.provenance(m.membership_id) AS provenance
FROM   c_evt e
JOIN   membership m ON m.atom_id = e.atom_id AND m.niveau = 'canton' AND m.periode @> e.effet;

ALTER TABLE c_cas ADD COLUMN cas text;
UPDATE c_cas x SET cas = CASE
    WHEN x.provenance ~ '\mp110\M'  THEN 'posé par 110'
    WHEN x.plusieurs                 THEN 'plusieurs transferts : à la main'
    WHEN pg_temp.nomme(x.p_unit, x.effet, x.p_to, x.effet, x.canton_apres) THEN
         CASE WHEN x.p_from >= x.effet - CASE x.nature WHEN 'transfert_table' THEN 15 ELSE 0 END
              THEN 'base d''accord, à la date près'
              ELSE 'B' END
    WHEN x.p_from < x.effet
     AND pg_temp.nomme(x.p_unit, x.p_from, x.effet, x.effet - 1, x.canton_avant) THEN 'A'
    ELSE 'canton de la base ni départ ni arrivée : à la main' END;

-- ---------------------------------------------------------------------------
-- 4. Les corrections
-- ---------------------------------------------------------------------------
-- A : couper à l'effet ; la suite au canton d'arrivée
CREATE TEMP TABLE c_a AS
SELECT x.*,
       r.unit_id AS r_unit,
       pg_temp.nomme(r.unit_id, x.effet, x.p_to, x.p_to, x.canton_apres) AS r_accord,
       (SELECT count(*) FROM c_acte_dep a WHERE a.dep = x.dep AND a.quand > x.effet AND a.quand < x.p_to) AS n_actes,
       (SELECT min(a.quand) FROM c_acte_dep a WHERE a.dep = x.dep AND a.quand > x.effet AND a.quand < x.p_to) AS acte_suivant
FROM   c_cas x
LEFT   JOIN membership r ON r.atom_id = x.atom_id AND r.niveau = 'canton' AND r.valid_from = x.p_to
WHERE  x.cas = 'A';

-- B : commencer à l'effet ; ce qui précède au canton de départ
CREATE TEMP TABLE c_b AS
SELECT x.*,
       l.unit_id AS l_unit,
       pg_temp.nomme(l.unit_id, x.p_from, x.effet, x.p_from - 1, x.canton_avant) AS l_accord,
       (SELECT count(*) FROM c_acte_dep a WHERE a.dep = x.dep AND a.quand > x.p_from AND a.quand < x.date_acte) AS n_actes,
       (SELECT max(a.quand) FROM c_acte_dep a WHERE a.dep = x.dep AND a.quand > x.p_from AND a.quand < x.date_acte) AS acte_precedent
FROM   c_cas x
LEFT   JOIN membership l ON l.atom_id = x.atom_id AND l.niveau = 'canton' AND l.valid_to = x.p_from
WHERE  x.cas = 'B';

CREATE TEMP TABLE c_action (
    cas text, nature text, dep text, insee text, nom text, date_acte date, effet date, jo text,
    atom_id text, p_id bigint, provenance text, p_unit text, p_from date, p_to date,
    nouveau_from date, nouveau_to date,
    ins_unit text, ins_from date, ins_to date, fondement text, canton_avant text, canton_apres text);

INSERT INTO c_action
SELECT 'A', z.nature, z.dep, z.insee, z.nom, z.date_acte, z.effet, z.jo, z.atom_id, z.p_id, z.provenance,
       z.p_unit, z.p_from, z.p_to,
       z.p_from, z.effet,
       z.u, z.effet,
       CASE WHEN z.n_actes = 0 OR (z.n_actes = 1 AND z.r_accord) THEN z.p_to ELSE z.acte_suivant END,
       CASE WHEN z.n_actes = 0 THEN 'arrivée jusqu''à la fin de l''ancienne période (aucun acte)'
            WHEN z.n_actes = 1 AND z.r_accord THEN 'arrivée jusqu''à la fin de l''ancienne période (un acte, période suivante à l''arrivée)'
            ELSE 'arrivée jusqu''au premier acte du département' END,
       z.canton_avant, z.canton_apres
FROM  (SELECT a.*, CASE WHEN a.r_accord THEN a.r_unit
                        ELSE pg_temp.unite_nommee(a.dep, a.canton_apres, a.effet) END AS u
       FROM c_a a) z
WHERE z.u IS NOT NULL;

INSERT INTO c_action
SELECT 'B', z.nature, z.dep, z.insee, z.nom, z.date_acte, z.effet, z.jo, z.atom_id, z.p_id, z.provenance,
       z.p_unit, z.p_from, z.p_to,
       z.effet, z.p_to,
       z.u,
       CASE WHEN z.n_actes = 0 OR (z.n_actes = 1 AND z.l_accord) THEN z.p_from ELSE z.acte_precedent END,
       z.effet,
       CASE WHEN z.n_actes = 0 THEN 'départ depuis le début de l''ancienne période (aucun acte)'
            WHEN z.n_actes = 1 AND z.l_accord THEN 'départ depuis le début de l''ancienne période (un acte, période précédente au départ)'
            ELSE 'départ depuis le dernier acte du département' END,
       z.canton_avant, z.canton_apres
FROM  (SELECT b.*, CASE WHEN b.l_accord THEN b.l_unit
                        ELSE pg_temp.unite_nommee(b.dep, b.canton_avant, b.effet - 1) END AS u
       FROM c_b b) z
WHERE z.u IS NOT NULL;

-- une insertion vide ne se fait pas, mais la coupe, elle, se fait : la
-- période démentie ne doit pas survivre faute de savoir quoi mettre
UPDATE c_action SET ins_unit = NULL WHERE ins_from IS NULL OR ins_to IS NULL OR ins_from >= ins_to;

\echo ''
\echo '-- 3. les transferts dont la date d''effet tombe dans une période de la base'
SELECT nature, cas, count(*) AS communes FROM c_cas GROUP BY 1, 2 ORDER BY 1, 3 DESC;

\echo ''
\echo '-- 4. corrections, commune par commune'
SELECT a.cas, a.dep, a.nom, a.effet,
       a.p_unit || ' ' || a.p_from || '→' || a.p_to                       AS periode_base,
       a.provenance,
       a.nouveau_from || '→' || a.nouveau_to                              AS devient,
       coalesce(a.ins_unit || ' ' || a.ins_from || '→' || a.ins_to, '—')   AS insere,
       (SELECT u.nom FROM unit u WHERE u.unit_id = a.ins_unit AND u.niveau = 'canton') AS nom_insere
FROM   c_action a ORDER BY a.cas, a.dep, a.nom;

\echo ''
\echo '-- 4 bis. laissés'
SELECT x.cas, x.nature, x.dep, x.nom, x.effet, x.p_unit, x.p_from, x.p_to, x.provenance,
       x.canton_avant, x.canton_apres
FROM   c_cas x
WHERE  x.cas NOT IN ('posé par 110')
  AND  NOT EXISTS (SELECT 1 FROM c_action a WHERE a.p_id = x.p_id)
ORDER  BY x.cas, x.dep, x.nom;
\echo '   cas A ou B dans cette liste : canton d''arrivée (A) ou de départ (B) sans unité unique.'

-- ---------------------------------------------------------------------------
-- 5. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p111_trace (quoi, membership_id, ancien_from, ancien_to)
SELECT 'modifie', p_id, p_from, p_to FROM c_action;

-- d'abord rétrécir (la place se libère), puis insérer
UPDATE membership m SET valid_from = a.nouveau_from, valid_to = a.nouveau_to
  FROM c_action a WHERE m.membership_id = a.p_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, ins_unit, 'canton', ins_from, ins_to FROM c_action WHERE ins_unit IS NOT NULL
    RETURNING membership_id
)
INSERT INTO p111_trace (quoi, membership_id) SELECT 'insere', membership_id FROM ins;

DROP TABLE IF EXISTS p111_qualite;
CREATE TABLE p111_qualite AS
SELECT m.membership_id, a.cas, a.nature, a.insee, a.nom, a.atom_id, m.unit_id, m.valid_from, m.valid_to,
       a.date_acte, a.effet, a.jo, a.fondement,
       'règle C : lendemain de la parution' ||
       CASE a.nature WHEN 'transfert_table' THEN ', parution estimée par la page de la table' ELSE '' END AS regle_effet,
       a.p_id AS periode_corrigee, a.provenance AS provenance_periode_corrigee
FROM   c_action a
JOIN   membership m ON m.atom_id = a.atom_id AND m.unit_id = a.ins_unit AND m.niveau = 'canton'
                   AND m.valid_from = a.ins_from AND m.valid_to = a.ins_to;

\copy (SELECT * FROM c_action ORDER BY cas, dep, nom) TO 'sorties/p111_corrections.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 5. écrit'
SELECT quoi, count(*) FROM p111_trace GROUP BY quoi;

\if :poser
\echo ''
\echo '== CORRIGÉ (COMMIT). Défaire : psql -d histgis -v defaire=on -v etape=111 -f sql/trous_reports.sql'
COMMIT;
\else
\echo ''
\echo '== ESSAI : rien n''est écrit (ROLLBACK). Pour corriger : -v poser=on'
ROLLBACK;
\endif
-- fin du § 111
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 120 — ancien 120_trous_par_dela_1968.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e120
-- ============================================================================
-- histgis — trous_reports.sql § 120 : les deux familles de trous que
--           `93`, `95` et `97` ne pouvaient pas voir
--
--   ESSAI (défaut) :  psql -d histgis -v etape=120 -f sql/trous_reports.sql
--   POSE          :  psql -d histgis -v poser=on -v etape=120 -f sql/trous_reports.sql
--   + chaînage large (voir C) : ajouter -v chainage_large=on
--   (depuis la RACINE du dépôt : les \copy sont relatifs au répertoire de lancement)
--
-- Une transaction. Sans `-v poser=on` : tout est calculé, affiché, ROLLBACK.
-- ÉCRIT DANS `membership`, seulement dans des TROUS ; tracé dans `p120_trace` ;
-- le § 1 défait le passage précédent : rejouable seul.
--
-- Écrit le 19 octobre 2026, sur deux exemples d'Adrien : BELLEY (01034), qui
-- n'a aucun canton du 1er janvier 1955 au 15 mars 1998, et CIVRIEUX (01105),
-- qui n'en a aucun du 23 septembre 1973 au 10 mars 1985.
--
-- CE QUE LA BASE DISAIT LE 19 OCTOBRE 2026, AVANT CE FICHIER
-- ==========================================================
-- 8 500 trous cantonaux intérieurs à [1941, 1999], 240 764 atome-années,
-- 8 043 atomes. Trois familles, et deux tiennent à une seule cause :
--
--   A  même canton aux deux bouts, aucun acte lu ne nomme la commune
--        4 844 trous, 171 968 atome-années, 91 départements, QUI TRAVERSENT 1968
--   B  désaccord, un seul acte lu nomme la commune
--        1 363 trous, ~23 600 atome-années
--   C  désaccord, aucun acte lu — la lecture (OCR des jalons, identités)
--        1 426 trous, ~26 000 atome-années — non traités ici
--
-- A — BELLEY. `95` comble [1969, 1999] et `97` [1941, 1967], chacun avec le
-- JALON DE 1968 pour bout. Une commune absente du jalon (ligne non lue, ou
-- jugée absurde par `96`) n'a pas ce bout : son trou va de 1941 ou 1955 jusqu'à
-- 1973-1998, et n'est ENTIÈREMENT dans aucune des deux fenêtres. Aucun des
-- deux fichiers ne le voit. Sept départements manquent presque entiers au
-- jalon de 1968 (76, 77, 71, 61, 74, 72, 73) ; ailleurs ce sont des communes
-- isolées, souvent des chefs-lieux — Belley.
--
-- LA RÈGLE A est celle de `93`, `95` et `97`, sans la fenêtre : mêmes deux
-- bouts, même canton, aucun acte lu ne nomme la commune dans le trou →
-- on pose ce canton. Elle s'applique à TOUT trou intérieur restant, qu'il
-- traverse 1968 ou non (les 159 qui ne le traversent pas sont des bouts posés
-- par `110`/`111`, après `95`).
--
-- `accord_confirme` : même canton aux deux bouts, et les actes lus qui
-- nomment la commune dans le trou la placent TOUS dans ce même canton (un
-- canton recomposé autour d'elle). `95` les rangeait en `accord_nomme`, par
-- crainte d'un aller-retour ; un acte qui la nomme là où elle était déjà n'en
-- est pas un. Restent `accord_nomme` ceux qu'un acte place AILLEURS.
--
-- Garde ajoutée : un même code a servi à deux cantons (7803 : Aulnay-sous-Bois
-- en Seine-et-Oise, puis La Celle-Saint-Cloud dans les Yvelines). « Même
-- unit_id » n'est donc « même canton » que si l'unité porte le même nom aux
-- deux bords — verdict `identite_glissante` sinon.
--
-- B — CIVRIEUX. Bout gauche Trévoux (`81`, arrêté au premier acte de l'Ain,
-- 23 septembre 1973), bout droit Reyrieux à partir du 10 mars 1985, posé par
-- le décret n° 84-1222 qui NOMME Civrieux dans le canton qu'il crée. Le
-- désaccord est expliqué : la commune a quitté Trévoux à cette date. Mais
-- `95` n'arbitre pas un désaccord, et la règle de composition de `110` ne
-- porte que sur ses propres lectures (1949-1968), pas sur le registre.
--
-- LA RÈGLE B (chaînage par l'acte qui ouvre le bout droit) : on pose le canton
-- GAUCHE sur tout le trou si
--   * un seul acte lu nomme la commune dans le trou, et son effet (règle de
--     `75` : premier tour qui suit la signature) EST le début du bout droit ;
--   * le canton que l'acte nomme est celui du bout droit (nom comparé à la
--     date, comme `110`) ;
--   * aucun AUTRE acte du département ne prend effet dans le trou (`110`,
--     moitié gauche) — verdict `chainage_acte`.
-- Pour Civrieux, cette dernière condition ÉCHOUE : le décret n° 82-77 (Bourg,
-- Oyonnax, Montluel, Miribel) prend effet le 14 mars 1982. D'où :
--
-- LA RÈGLE B LARGE, posée SEULEMENT avec `-v chainage_large=on` — c'est un
-- changement de règle, il se décide en le disant. Un acte intermédiaire ne
-- bloque pas si (1) son titre Légifrance nomme ses cantons, (2) TOUS ces
-- cantons ont une composition lue, et (3) aucune ne nomme la commune. La
-- réserve est celle de `diag_titre_composition.sql` : un titre ne nomme pas
-- toujours tous les cantons touchés. Verdict `chainage_acte_large`.
--
-- CE QU'IL NE FAIT PAS
-- ====================
--   * les FRACTIONS et les PSEUDO-CANTONS (comme `95`) ;
--   * la CORSE quand le trou traverse le recodage de 1976 (règle de `95`) ;
--   * les désaccords sans acte (famille C) : de la lecture, département par
--     département ;
--   * les trous où l'acte nomme la commune AU MILIEU (effet < bout droit) :
--     la moitié droite franchirait d'autres actes. Comptés au § 4, `nomme_milieu`.
--
-- Prérequis : `72`, `75` (acte_effet, acte_composition, scrutin_cantonal),
--             `25` (pseudo_canton_trace), et tout ce qui pose des cantons
--             avant lui — `93`, `95`, `97`, `110`, `111`. Il passe APRÈS `111`
--             et AVANT `113`, qui lit les cantons de 1958.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?poser}
\else
\set poser off
\endif
\if :{?chainage_large}
\else
\set chainage_large off
\endif

BEGIN;

DO $$
BEGIN
    IF to_regclass('histgis.acte_effet') IS NULL OR to_regclass('histgis.acte_composition') IS NULL
       OR to_regclass('histgis.scrutin_cantonal') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `72` et `75` (acte_effet, acte_composition, scrutin_cantonal).';
    END IF;
    IF to_regclass('histgis.pseudo_canton_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `25` (pseudo_canton_trace).';
    END IF;
    IF to_regclass('histgis.p95_trace') IS NULL OR to_regclass('histgis.p97_trace') IS NULL
       OR to_regclass('histgis.p110_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `95`, `97` et `110` d''abord — ce fichier comble ce qu''ils laissent.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p120_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m
 USING p120_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p120_trace;

\echo ''
\echo '============================================================'
\echo ' 120 — LES TROUS PAR-DELÀ 1968, ET LE CHAÎNAGE PAR L''ACTE'
\echo '============================================================'
\echo ''
\echo '-- 1. témoins, avant écriture'
SELECT d AS date,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'canton' AND m.periode @> d) AS rattachements
FROM   unnest(ARRAY['1960-06-01','1968-06-01','1975-06-01','1980-06-01','1990-06-01']::date[]) d;

-- ---------------------------------------------------------------------------
-- 2. Les noms : normalisation et comparaison — celles de `110`, à l'identique
-- ---------------------------------------------------------------------------
CREATE FUNCTION pg_temp.k(t text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    s text := upper(coalesce(t, ''));
    r text[] := ARRAY['XIII','13', 'XII','12', 'XI','11', 'IX','9', 'VIII','8', 'VII','7',
                      'VI','6', 'IV','4', 'V','5', 'III','3', 'II','2', 'X','10', 'I','1'];
    i int;
BEGIN
    s := replace(s, 'Œ', 'OE');
    s := translate(s, 'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-.,()',
                      'AAAAACEEEEIIIINOOOOOUUUUY       ');
    s := regexp_replace(s, '\m(LE|LA|LES|L|D|DE|DU|DES|CANTON|SUR|EN|ET)\M', ' ', 'g');
    s := regexp_replace(s, '\mSAINTE?\M', 'ST', 'g');
    FOR i IN 1 .. array_length(r, 1) BY 2 LOOP
        s := regexp_replace(s, '\m' || r[i] || '\M', r[i + 1], 'g');
    END LOOP;
    s := regexp_replace(s, '\m([0-9]+)(ER|EME|E)\M', '\1', 'g');
    RETURN array_remove(string_to_array(btrim(regexp_replace(s, '\s+', ' ', 'g')), ' '), '');
END $f$;

CREATE FUNCTION pg_temp.meme(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text[] := pg_temp.k(a);
    y text[] := pg_temp.k(b);
    q text[] := ARRAY['NORD','SUD','EST','OUEST','CENTRE','NE','NO','SE','SO','CAMPAGNE','VILLE',
                      '1','2','3','4','5','6','7','8','9','10','11','12','13'];
    reste text[];
BEGIN
    IF cardinality(x) = 0 OR cardinality(y) = 0 THEN RETURN false; END IF;
    IF x <@ y AND y <@ x THEN RETURN true; END IF;
    IF x <@ y THEN
        reste := ARRAY(SELECT e FROM unnest(y) e WHERE e <> ALL (x));
    ELSIF y <@ x THEN
        reste := ARRAY(SELECT e FROM unnest(x) e WHERE e <> ALL (y));
    ELSE
        RETURN false;
    END IF;
    RETURN NOT (reste && q);
END $f$;

-- Le nom qu'une unité porte au plus près d'une date : la version qui la
-- couvre, sinon la plus proche ; `unit.nom` faute de version.
CREATE FUNCTION pg_temp.nom_a(u text, d date) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT coalesce(
        (SELECT v.nom FROM unit_version v WHERE v.unit_id = u
          ORDER BY CASE WHEN v.periode @> d THEN 0
                        WHEN d < v.valid_from THEN v.valid_from - d
                        ELSE d - v.valid_to + 1 END, v.valid_from
          LIMIT 1),
        (SELECT n.nom FROM unit n WHERE n.unit_id = u AND n.niveau = 'canton'));
$f$;

-- ---------------------------------------------------------------------------
-- 3. Les événements lus : qui nomme quelle commune, à quelle date d'effet
-- ---------------------------------------------------------------------------
-- Le registre (`acte_composition`), à la date d'effet de `75` ; et les
-- lectures de `110`, à SA date d'effet (règle C) — une commune nommée par
-- l'une ou l'autre est « nommée ».
CREATE TEMP TABLE p120_lj_transfert (
    decret text, date date, dep text, commune text, insee text, nom_ref text, appariement text,
    canton_source text, canton_destination text, legifrance_url text, jo text, date_jo date, source text);
\copy p120_lj_transfert FROM 'cantons/transferts_complement.csv' WITH (FORMAT csv, HEADER true)
\copy p120_lj_transfert FROM 'cantons/transferts_tables_jo.csv' WITH (FORMAT csv, HEADER true)
CREATE TEMP TABLE p120_lj_compo (
    jo text, decret text, date date, dep text, canton text, nom_texte text, insee text, nom_ref text,
    dep_insee text, appariement text, attribution text, legifrance_url text);
\copy p120_lj_compo FROM 'cantons/composition_complement.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE p120_scrutin (tour1 date PRIMARY KEY);
INSERT INTO p120_scrutin SELECT tour1 FROM scrutin_cantonal;
INSERT INTO p120_scrutin VALUES ('1945-09-23'), ('1949-03-20'), ('1951-10-07'), ('1955-04-17'), ('1958-04-20')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE p120_nom AS
SELECT 'registre'::text AS origine, c.dep, c.decret, c.date_acte, c.insee, c.canton,
       (SELECT min(s.tour1) FROM p120_scrutin s WHERE s.tour1 >= c.date_acte) AS effet
FROM   acte_composition c
WHERE  c.insee IS NOT NULL AND c.insee <> ''
UNION ALL
SELECT 'compo_110', c.dep, c.decret, c.date, c.insee, c.canton,
       (SELECT min(s.tour1) FROM p120_scrutin s WHERE s.tour1 >= c.date)
FROM   p120_lj_compo c WHERE c.insee <> ''
UNION ALL
SELECT 'transfert_110', t.dep, t.decret, t.date, t.insee, t.canton_destination, t.date_jo + 1
FROM   p120_lj_transfert t WHERE t.insee <> '';
CREATE INDEX ON p120_nom (insee, effet);

-- Les actes du département, comme `95` les compte (hors actes sans effet),
-- plus les actes du complément de `110` à leur signature.
CREATE TEMP TABLE p120_acte_dep AS
SELECT DISTINCT d.dep, e.date_effet AS quand, e.legifrance_id AS acte
FROM   acte_departement d
JOIN   acte_effet e ON e.legifrance_id = d.legifrance_id
WHERE  e.date_effet IS NOT NULL
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet x WHERE x.legifrance_id = e.legifrance_id)
UNION
SELECT DISTINCT c.dep, c.date, 'compo_110:' || coalesce(c.decret, c.jo)
FROM   p120_lj_compo c;

-- Un acte du registre est LU EN ENTIER, au sens de la règle B large, si son
-- titre nomme des cantons et que chacun a une composition lue sous le même
-- décret. Le complément de `110` n'a pas de titre : jamais « entier ».
--
-- Le nom lu vient de l'OCR du JO, le titre de l'index Légifrance : une lettre
-- de travers (« Oycnnax-Sud » pour OYONNAX-SUD, décret n° 82-77) ne fait pas
-- un canton non lu. Tolérance : même longueur normalisée, UNE lettre
-- différente au plus — une substitution d'OCR, pas un nom voisin.
CREATE FUNCTION pg_temp.proche(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text := array_to_string(pg_temp.k(a), ' ');
    y text := array_to_string(pg_temp.k(b), ' ');
    n int := 0;
    i int;
BEGIN
    IF pg_temp.meme(a, b) THEN RETURN true; END IF;
    IF length(x) <> length(y) OR length(x) < 5 THEN RETURN false; END IF;
    FOR i IN 1 .. length(x) LOOP
        IF substr(x, i, 1) <> substr(y, i, 1) THEN n := n + 1; END IF;
    END LOOP;
    RETURN n <= 1;
END $f$;

CREATE TEMP TABLE p120_acte_entier AS
SELECT k.legifrance_id AS acte
FROM   acte_cantonal k
WHERE  coalesce(btrim(k.cantons_titre), '') <> ''
  AND  NOT EXISTS (
        SELECT 1 FROM unnest(string_to_array(k.cantons_titre, ',')) t(nom)
        WHERE NOT EXISTS (
            SELECT 1 FROM acte_composition c
            WHERE c.date_acte = k.date_signature
              AND c.decret = replace(k.decret, 'n° ', '')
              AND pg_temp.proche(c.canton, btrim(t.nom))));

-- ---------------------------------------------------------------------------
-- 4. Les trous, et le verdict de chacun
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p120_trou AS
WITH l AS (
    SELECT m.atom_id, m.unit_id, m.valid_to,
           lead(m.unit_id)    OVER w AS unit_d,
           lead(m.valid_from) OVER w AS from_d
    FROM   membership m
    WHERE  m.niveau = 'canton'
    WINDOW w AS (PARTITION BY m.atom_id ORDER BY m.valid_from)
)
SELECT l.atom_id, a.insee_geofla AS insee,
       (a.fraction OR l.atom_id LIKE '%#%') AS fraction,
       trim(u.dep::text) AS dep,
       l.valid_to AS valid_from, l.from_d AS valid_to,
       l.unit_id AS unit_g, l.unit_d
FROM   l
JOIN   atom a ON a.atom_id = l.atom_id
JOIN   unit u ON u.unit_id = l.unit_id AND u.niveau = 'canton'
WHERE  l.from_d > l.valid_to
  AND  l.valid_to >= DATE '1941-01-01'
  AND  l.from_d   <= DATE '1999-01-01';
CREATE INDEX ON p120_trou (atom_id);

ALTER TABLE p120_trou
    ADD COLUMN n_nomme int, ADD COLUMN effet_nomme date, ADD COLUMN canton_nomme text,
    ADD COLUMN n_actes int, ADD COLUMN n_actes_bloquants int,
    ADD COLUMN nom_g text, ADD COLUMN nom_d text, ADD COLUMN verdict text;

UPDATE p120_trou t SET
    n_nomme = (SELECT count(DISTINCT (n.effet, n.canton)) FROM p120_nom n
                WHERE n.insee = t.insee AND n.effet > t.valid_from AND (n.effet <= t.valid_to OR n.date_acte < t.valid_to)),
    nom_g = pg_temp.nom_a(t.unit_g, t.valid_from - 1),
    nom_d = pg_temp.nom_a(t.unit_d, t.valid_to);
UPDATE p120_trou t SET
    effet_nomme  = n.effet,
    canton_nomme = n.canton
FROM (SELECT DISTINCT ON (x.atom_id, x.valid_from) x.atom_id, x.valid_from, n.effet, n.canton
        FROM p120_trou x JOIN p120_nom n
          ON n.insee = x.insee AND n.effet > x.valid_from AND (n.effet <= x.valid_to OR n.date_acte < x.valid_to)
       WHERE x.n_nomme = 1
       ORDER BY x.atom_id, x.valid_from, n.origine) n
WHERE n.atom_id = t.atom_id AND n.valid_from = t.valid_from;

-- « Nommé dans le trou » : l'effet tombe dans le trou, OU l'acte est signé
-- avant la fin du trou et prend effet après — le bout droit a alors été posé
-- à la date du décret ou de sa parution, et non au scrutin qui suit (`117` :
-- Bourg-Couronne au 1982-01-26 ; `75` dirait 1982-03-14). Vandeins, nommé
-- par le n° 82-77, restait sinon `desaccord_sans_acte` (20 octobre 2026).

-- les actes du département qui prennent effet DANS le trou, hors celui qui
-- ouvre le bout droit ; et ceux d'entre eux qui ne sont pas « lus en entier »
-- ou qui nomment la commune
UPDATE p120_trou t SET
    n_actes = (SELECT count(DISTINCT a.acte) FROM p120_acte_dep a
                WHERE a.dep = t.dep AND a.quand > t.valid_from AND a.quand < t.valid_to),
    n_actes_bloquants = (SELECT count(DISTINCT a.acte) FROM p120_acte_dep a
                WHERE a.dep = t.dep AND a.quand > t.valid_from AND a.quand < t.valid_to
                  AND NOT EXISTS (SELECT 1 FROM p120_acte_entier e WHERE e.acte = a.acte));

UPDATE p120_trou t SET verdict = CASE
    WHEN fraction THEN 'fraction'
    WHEN EXISTS (SELECT 1 FROM pseudo_canton_trace p
                  WHERE p.quoi = 'unit' AND p.cle IN (t.unit_g, t.unit_d)) THEN 'pseudo_canton'
    WHEN (t.unit_g ~ '^20[0-9]{2}$' OR t.unit_d ~ '^2[AB0][0-9]{2}$')
     AND t.valid_from < DATE '1976-01-01' AND t.valid_to > DATE '1976-01-01' THEN 'corse_1976'
    -- A
    WHEN t.unit_g = t.unit_d AND t.n_nomme = 0 AND NOT pg_temp.meme(t.nom_g, t.nom_d)
                                                    THEN 'identite_glissante'
    WHEN t.unit_g = t.unit_d AND t.n_nomme = 0      THEN 'accord'
    WHEN t.unit_g = t.unit_d AND NOT EXISTS (
            SELECT 1 FROM p120_nom n
             WHERE n.insee = t.insee AND n.effet > t.valid_from AND (n.effet <= t.valid_to OR n.date_acte < t.valid_to)
               AND NOT pg_temp.meme(n.canton, t.nom_d))
     AND pg_temp.meme(t.nom_g, t.nom_d)             THEN 'accord_confirme'
    WHEN t.unit_g = t.unit_d                        THEN 'accord_nomme'
    -- B
    WHEN t.n_nomme = 0                              THEN 'desaccord_sans_acte'
    WHEN t.n_nomme > 1                              THEN 'plusieurs_actes'
    WHEN t.effet_nomme < t.valid_to                 THEN 'nomme_milieu'
    WHEN NOT pg_temp.meme(t.canton_nomme, t.nom_d)  THEN 'acte_autre_canton'
    WHEN t.n_actes = 0                              THEN 'chainage_acte'
    WHEN t.n_actes_bloquants = 0                    THEN 'chainage_acte_large'
    ELSE                                                 'chainage_bloque'
END;

\echo ''
\echo '-- 4. le tamis. Posés : `accord`, `accord_confirme`, `chainage_acte`, et `chainage_acte_large`'
\echo '   avec -v chainage_large=on seulement.'
SELECT verdict, count(*) AS trous, count(DISTINCT atom_id) AS atomes,
       count(DISTINCT dep) AS deps,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees,
       count(*) FILTER (WHERE valid_from <= DATE '1968-06-01' AND valid_to > DATE '1968-06-01')
                                                     AS traversent_1968
FROM   p120_trou GROUP BY 1 ORDER BY 5 DESC;

-- ---------------------------------------------------------------------------
-- 5. Ce qui sera posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p120_pose AS
SELECT atom_id, unit_g AS unit_id, dep, valid_from, valid_to, verdict AS regle, n_actes
FROM   p120_trou
WHERE  verdict IN ('accord', 'accord_confirme', 'chainage_acte')
   OR (verdict = 'chainage_acte_large' AND :'chainage_large'::boolean);

\echo ''
\echo '-- 5. à poser'
SELECT regle, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS du, max(valid_to) AS au,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p120_pose GROUP BY 1 ORDER BY 1;

\echo ''
\echo '-- 5 bis. les deux exemples'
SELECT t.atom_id, t.insee, t.nom_g, t.nom_d, t.valid_from, t.valid_to, t.verdict,
       t.canton_nomme, t.effet_nomme, t.n_actes, t.n_actes_bloquants
FROM   p120_trou t WHERE t.insee IN ('01034', '01105');

-- ---------------------------------------------------------------------------
-- 6. Garde-fous — avant d'écrire
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (
        SELECT atom_id FROM p120_pose GROUP BY atom_id, valid_from HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % atome(s) avec deux lignes à la même date (p. ex. %).', n, ex;
    END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM p120_pose p
     WHERE EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) sur une période occupée (p. ex. %).', n, ex;
    END IF;
    SELECT count(*) INTO n FROM p120_pose WHERE valid_from < '1941-01-01'::date OR valid_to > '1999-01-01'::date;
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % ligne(s) hors de [1941, 1999].', n;
    END IF;
    -- Seuil : 4 844 accords et quelques centaines de chaînages le 19 octobre
    -- 2026. Un saut veut dire que la sélection a dérivé, pas l'histoire.
    SELECT count(*) INTO n FROM p120_pose;
    IF n > 8000 OR n < 3000 THEN
        RAISE EXCEPTION 'REFUS : % lignes à poser, attendu de l''ordre de 5 000. La sélection a dérivé.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. L'écriture, et la qualité ligne à ligne
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p120_pose
    RETURNING membership_id
)
INSERT INTO p120_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

DROP TABLE IF EXISTS p120_qualite;
CREATE TABLE p120_qualite AS
SELECT m.membership_id, p.atom_id, p.unit_id, p.dep, p.regle, p.n_actes,
       round((p.valid_to - p.valid_from) / 365.25, 2) AS annees_reportees
FROM   p120_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.valid_from = p.valid_from AND m.niveau = 'canton';

-- la file qui reste, pour la lecture département par département
DROP TABLE IF EXISTS p120_reste;
CREATE TABLE p120_reste AS
SELECT t.*, n.nom AS commune
FROM   p120_trou t LEFT JOIN noms_geofla n ON n.insee = t.insee
WHERE  NOT EXISTS (SELECT 1 FROM p120_pose p WHERE p.atom_id = t.atom_id AND p.valid_from = t.valid_from);

\echo ''
\echo '-- 7. témoins après'
SELECT d AS date,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'canton' AND m.periode @> d) AS rattachements
FROM   unnest(ARRAY['1960-06-01','1968-06-01','1975-06-01','1980-06-01','1990-06-01']::date[]) d;

\echo ''
\echo '-- 7 bis. ce qui reste, par département (p120_reste)'
SELECT dep, count(*) AS trous, round(sum((valid_to - valid_from) / 365.25)) AS atome_annees,
       string_agg(DISTINCT verdict, ', ') AS verdicts
FROM   p120_reste GROUP BY 1 ORDER BY 3 DESC LIMIT 30;

\if :poser
\echo '== POSÉ (COMMIT). Défaire : rejouer ce fichier sans poser=on ne défait PAS ; supprimer les lignes de p120_trace.'
COMMIT;
\else
\echo '== ESSAI : rien n''est écrit (ROLLBACK). Pour poser : -v poser=on'
ROLLBACK;
\endif
-- fin du § 120
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 121 — ancien 121_ain_cessions_trous.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e121
-- ============================================================================
-- histgis — trous_reports.sql § 121 : les communes de l'Ain que la carte
-- perdait entre 1955 et 1998
--
--   ESSAI (défaut) :  psql -d histgis -v etape=121 -f sql/trous_reports.sql
--   CORRECTION     :  psql -d histgis -v poser=on -v etape=121 -f sql/trous_reports.sql
--   DÉFAIRE SEUL   :  psql -d histgis -v defaire=on -v etape=121 -f sql/trous_reports.sql
--
-- À jouer EN DERNIER, après 120. Une seule transaction : sans `-v poser=on`,
-- tout est calculé, affiché, puis ROLLBACK ; avec, COMMIT.
--
-- POURQUOI
-- ========
-- La carte ne dessine une commune que si elle a, à la date, un canton OU une
-- circonscription du département. Signalé par Adrien le 21 octobre 2026
-- (Belmont-Luthézieu sans canton en 1990) : dans l'Ain, une vingtaine d'atomes sortaient
-- de la carte en 1955 ou en 1973 et n'y revenaient qu'en 1968, 1985, 1986 ou
-- 1998. Trois causes.
--
--   A. LA CESSION AU RHÔNE. Loi n° 67-1205 du 29 décembre 1967 (JO du 30,
--      p. 12980), effet au 1967-12-31 (COG, mouvement 41 ; règle C).
--      Rillieux, Crépieux-la-Pape, Sathonay-Camp et Sathonay-Village
--      n'avaient plus de canton de 1955 à 1985 : le jalon de 1954 les met à
--      Montluel et Trévoux, le jalon de 1968 du Rhône ne les porte pas, et
--      le canton de Rillieux (6939) ne remontait que jusqu'au plancher de
--      `79` (1985-03-10). Posé : l'ancien canton de l'Ain jusqu'à la
--      cession, le canton de Rillieux ensuite (Crépieux jusqu'à sa fusion
--      dans Rillieux-la-Pape, 1972-12-15, COG). Le DÉCRET qui crée le canton
--      de Rillieux n'est pas lu : la date de 1967 est celle de Wikipédia
--      (« Liste des cantons du Rhône »), qui range ces communes « au nouveau
--      canton de Rillieux » sous la loi de 1967.
--      Genay et Montanay ne sont PAS touchées : le décret du 12 avril 1969
--      (table analytique 1969, p. 3861, posé par `110`) les rattache au
--      canton de Neuville-sur-Saône, et la loi (art. 3) maintient les
--      conseillers généraux des « anciens cantons de Trévoux et de
--      Montluel ». Elles restent à Trévoux jusqu'en 1969.
--      NB : la loi ne cède au Rhône qu'une PORTION de Montanay (le reste va à
--      Mionnay) et des portions de Neyron et Miribel (à Rillieux). La trame
--      n'en dessine rien ; ce fichier non plus.
--
--   B. LE JALON DE 1968 MAL APPARIÉ. Trois lignes de l'Ain y portent un code
--      INSEE qui n'est pas le leur (`c68_src`, appariement psm4/psm6) :
--        01045 lu « Beynost » (Montluel)        → Birieux mise à Montluel
--        01138 lu « Cressin-Rochefort » (Belley) → Culoz mise à Belley
--        01451 lu « … Saint-Maurice-de-Rémens » (Chalamont) → Viriat
--              coupée en deux fractions, Bourg et Chalamont
--      1954 et 1999 s'accordant contre 1968, `97` laissait 1955-1967 vide.
--      Aucun acte cantonal dans l'Ain de 1955 à 1967 (registre `acte_effet`,
--      annexe VII) : le canton de 1954 vaut jusqu'à 1968, et au-delà tant
--      qu'aucun acte ne touche le canton.
--      Par la même absence d'acte, les communes absorbées entre 1955 et 1974
--      gardent leur canton de 1954 jusqu'à leur fusion (dates du COG) :
--      Forens, Lacoux, Longecombe, Proulieu, Vésenex-Crassy, Coupy,
--      Volognat, Charancin ; et Massieux, Parcieux, Sainte-Euphémie (absentes
--      du jalon de 1968, lignes hors borne) restent à Trévoux jusqu'à la
--      création de Reyrieux (n° 84-1222, effet 1985-03-10).
--
--   C. LE PLANCHER DE `79` EN 1998. Les actes de l'Ain après 1973 sont :
--      Bourg (1973, 1982, 1985), Oyonnax, Montluel, Miribel, Trévoux,
--      Péronnas, Viriat (1982, 1985), et quatre décrets de LIMITES lus sur
--      Légifrance le 21 octobre 2026, qui n'échangent que des parcelles :
--        12 juin 1990    Crozet → Sergy (Gex / Ferney-Voltaire)
--        9 sept. 1996    Viriat → Attignat (Viriat / Montrevel)
--        7 oct. 1996     Bellegarde ↔ Lancrans (Bellegarde / Collonges)
--        17 déc. 1996    Oyonnax ↔ Arbent (Oyonnax-Nord / Sud)
--      Aucun ne touche Villars, Seyssel, Nantua, Virieu-le-Grand ni
--      Champagne. Birieux (Villars), Culoz (Seyssel) et Béard-Géovreissiat
--      (Nantua) gardent donc leur canton de 1968 jusqu'au plancher de 1998.
--      BELMONT-LUTHÉZIEU : Belmont (Virieu-le-Grand) et Luthézieu (Champagne)
--      fusionnent le 1974-11-01 (fusion-association, COG), puis en fusion
--      simple le 1997-12-01. Le COG de 1999 met la commune à Champagne, et
--      aucun acte ne l'y a portée depuis : c'est donc la fusion de 1974 qui
--      l'a rattachée à Champagne. C'est une INFÉRENCE par absence d'acte (la
--      même que `79`), pas une lecture : l'arrêté de fusion n'est pas lu.
--      Même coupure au 1973-09-23 pour trois communes que la trame dessine
--      encore fin 1973 : Amareins et Cesseins (Saint-Trivier-sur-Moignans,
--      fusion au 1974-01-01) et Moëns (Ferney-Voltaire, 1975-01-01).
--
-- LES CIRCONSCRIPTIONS DE 1958
-- ============================
-- `113` pose la circonscription de 1958 d'après le canton : un atome sans
-- canton n'en recevait pas. Chaque canton de l'Ain est entier dans une seule
-- circonscription de 1958 (vérifié en 1962) ; ce fichier pose donc la
-- circonscription du canton sur les périodes qu'il remplit, de 1958 jusqu'à
-- la fin de la vie de l'atome dans l'Ain ou 1986-11-24. Rien n'est posé au
-- Rhône entre 1968 et 1986 : `113` n'y en pose pas non plus. (Depuis `141`,
-- 1er novembre 2026 : la 7e du Rhône de 1973 à 1986, d'après l'atlas.)
--
-- MÉCANIQUE
-- =========
-- `c121_cible` donne, par atome et par niveau, la suite exacte des périodes
-- voulues sur une FENÊTRE (de la première borne à la dernière, sans trou).
-- Une ligne sans unité vide la fenêtre (les deux fractions de Viriat). Les
-- périodes existantes entièrement dans la fenêtre sont retirées, celles qui
-- la chevauchent sont raccourcies ; une période qui la déborde des deux côtés
-- est coupée en deux.
--
-- TRACE ET RETOUR ARRIÈRE
-- =======================
-- `p121_trace` garde chaque période retirée (ligne entière, même
-- identifiant), chaque période raccourcie (bornes d'avant) et l'identifiant de
-- chaque insertion. Le § 1 rend à la base son état d'avant le passage
-- précédent : le fichier est rejouable seul.
-- ATTENTION : les périodes retirées viennent de `58`/`59` (jalon de 1968) et
-- de `113`. Pour rejouer l'un d'eux, ou `79`, `97`, `110`, `120` : défaire 121
-- d'abord (`-v defaire=on`), rejouer, puis 121.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?poser}
\else
\set poser off
\endif
\if :{?defaire}
\else
\set defaire off
\endif

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p121_trace (
    quoi          text   NOT NULL CHECK (quoi IN ('insere', 'modifie', 'retire')),
    membership_id bigint NOT NULL,
    atom_id       text,
    unit_id       text,
    niveau        text,
    ancien_from   date,
    ancien_to     date,
    pose          timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p121_trace t
 WHERE t.quoi = 'insere' AND t.membership_id = m.membership_id;
UPDATE membership m SET valid_from = t.ancien_from, valid_to = t.ancien_to
  FROM p121_trace t
 WHERE t.quoi = 'modifie' AND t.membership_id = m.membership_id;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p121_trace WHERE quoi = 'retire';
TRUNCATE p121_trace;

\if :defaire
\echo '== 121 DÉFAIT (COMMIT) : périodes rendues, insertions retirées.'
COMMIT;
\q
\endif

-- ---------------------------------------------------------------------------
-- 2. Ce qui doit être
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE c121_cible (
    atom_id    text NOT NULL,
    niveau     text NOT NULL,
    unit_id    text,               -- NULL : la fenêtre est vidée
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    motif      text NOT NULL
);

INSERT INTO c121_cible VALUES
-- A. cession au Rhône (loi du 29 décembre 1967, effet 1967-12-31)
('29181', 'canton', '0120',       '1955-01-01', '1967-12-31', 'A Rillieux : Montluel jusqu''à la cession'),
('29181', 'canton', '6939',       '1967-12-31', '1985-03-10', 'A Rillieux : canton de Rillieux (date Wikipédia)'),
('29181', 'circo',  '01-03@1958', '1958-01-01', '1967-12-31', 'A Rillieux : circo de Montluel'),
('11000', 'canton', '0120',       '1955-01-01', '1967-12-31', 'A Crépieux-la-Pape : Montluel jusqu''à la cession'),
('11000', 'canton', '6939',       '1967-12-31', '1972-12-15', 'A Crépieux-la-Pape : Rillieux jusqu''à la fusion'),
('11000', 'circo',  '01-03@1958', '1958-01-01', '1967-12-31', 'A Crépieux-la-Pape : circo de Montluel'),
('35434', 'canton', '0134',       '1955-01-01', '1967-12-31', 'A Sathonay-Camp : Trévoux jusqu''à la cession'),
('35434', 'canton', '6939',       '1967-12-31', '1985-03-10', 'A Sathonay-Camp : canton de Rillieux (date Wikipédia)'),
('35434', 'circo',  '01-03@1958', '1958-01-01', '1967-12-31', 'A Sathonay-Camp : circo de Trévoux'),
('35431', 'canton', '0134',       '1955-01-01', '1967-12-31', 'A Sathonay-Village : Trévoux jusqu''à la cession'),
('35431', 'canton', '6939',       '1967-12-31', '1985-03-10', 'A Sathonay-Village : canton de Rillieux (date Wikipédia)'),
('35431', 'circo',  '01-03@1958', '1958-01-01', '1967-12-31', 'A Sathonay-Village : circo de Trévoux'),
-- B. jalon de 1968 mal apparié, et communes absorbées
('4325',  'canton', '0135',       '1955-01-01', '1998-03-15', 'B Birieux : Villars (1968 lisait Beynost)'),
('4325',  'circo',  '01-03@1958', '1958-01-01', '1986-11-24', 'B Birieux : circo de Villars'),
('11340', 'canton', '0131',       '1955-01-01', '1998-03-15', 'B Culoz : Seyssel (1968 lisait Cressin-Rochefort)'),
('11340', 'circo',  '01-02@1958', '1958-01-01', '1986-11-24', 'B Culoz : circo de Seyssel'),
('40820', 'canton', '0105',       '1955-01-01', '1973-09-23', 'B Viriat : Bourg, entière'),
('40820', 'circo',  '01-01@1958', '1958-01-01', '1986-11-24', 'B Viriat : circo de Bourg'),
('40820#0105', 'canton', NULL,    '1968-01-01', '1973-09-23', 'B Viriat : fraction de 1968 retirée'),
('40820#0105', 'circo',  NULL,    '1968-01-01', '1973-09-23', 'B Viriat : fraction de 1968 retirée'),
('40820#0108', 'canton', NULL,    '1968-01-01', '1973-09-23', 'B Viriat : fraction lue sur Saint-Maurice-de-Rémens'),
('40820#0108', 'circo',  NULL,    '1968-01-01', '1973-09-23', 'B Viriat : fraction lue sur Saint-Maurice-de-Rémens'),
('21545', 'canton', '0134',       '1955-01-01', '1985-03-10', 'B Massieux : Trévoux jusqu''à Reyrieux'),
('21545', 'circo',  '01-03@1958', '1958-01-01', '1986-11-24', 'B Massieux : circo de Trévoux'),
('26161', 'canton', '0134',       '1955-01-01', '1985-03-10', 'B Parcieux : Trévoux jusqu''à Reyrieux'),
('26161', 'circo',  '01-03@1958', '1958-01-01', '1986-11-24', 'B Parcieux : circo de Trévoux'),
('31363', 'canton', '0134',       '1955-01-01', '1985-03-10', 'B Sainte-Euphémie : Trévoux jusqu''à Reyrieux'),
('31363', 'circo',  '01-03@1958', '1958-01-01', '1986-11-24', 'B Sainte-Euphémie : circo de Trévoux'),
('14351', 'canton', '0103',       '1955-01-01', '1962-08-27', 'B Forens : Bellegarde jusqu''à Chézery-Forens'),
('14351', 'circo',  '01-02@1958', '1958-01-01', '1962-08-27', 'B Forens : circo de Bellegarde'),
('10884', 'canton', '0115',       '1955-01-01', '1964-09-01', 'B Lacoux : Hauteville jusqu''à Hauteville-Lompnes'),
('10884', 'circo',  '01-02@1958', '1958-01-01', '1964-09-01', 'B Lacoux : circo de Hauteville'),
('19915', 'canton', '0115',       '1955-01-01', '1964-09-01', 'B Longecombe : Hauteville jusqu''à Hauteville-Lompnes'),
('19915', 'circo',  '01-02@1958', '1958-01-01', '1964-09-01', 'B Longecombe : circo de Hauteville'),
('28114', 'canton', '0117',       '1955-01-01', '1965-01-10', 'B Proulieu : Lagnieu jusqu''à la fusion'),
('28114', 'circo',  '01-03@1958', '1958-01-01', '1965-01-10', 'B Proulieu : circo de Lagnieu'),
('39634', 'canton', '0114',       '1955-01-01', '1965-02-15', 'B Vésenex-Crassy : Gex jusqu''à Divonne'),
('39634', 'circo',  '01-02@1958', '1958-01-01', '1965-02-15', 'B Vésenex-Crassy : circo de Gex'),
('38806', 'canton', '0112',       '1955-01-01', '1966-03-23', 'B Coupy : Collonges jusqu''à Bellegarde'),
('38806', 'circo',  '01-02@1958', '1958-01-01', '1966-03-23', 'B Coupy : circo de Collonges'),
('40987', 'canton', '0116',       '1955-01-01', '1973-03-01', 'B Volognat : Izernore jusqu''à Nurieux-Volognat'),
('40987', 'circo',  '01-02@1958', '1958-01-01', '1973-03-01', 'B Volognat : circo d''Izernore'),
('8382',  'canton', '0109',       '1955-01-01', '1974-01-01', 'B Charancin : Champagne jusqu''à Sutrieu'),
('8382',  'circo',  '01-02@1958', '1958-01-01', '1974-01-01', 'B Charancin : circo de Champagne'),
-- C. 1973-1998, aucun acte
('15331', 'canton', '0122',       '1973-09-23', '1998-03-15', 'C Béard-Géovreissiat : Nantua'),
('15331', 'circo',  '01-02@1958', '1958-01-01', '1986-11-24', 'C Béard-Géovreissiat : circo de Nantua'),
('3535',  'canton', '0136',       '1973-09-23', '1974-11-01', 'C Belmont : Virieu-le-Grand jusqu''à la fusion'),
('3535',  'canton', '0109',       '1974-11-01', '1998-03-15', 'C Belmont-Luthézieu : Champagne (inférence)'),
('3535',  'circo',  '01-02@1958', '1958-01-01', '1986-11-24', 'C Belmont-Luthézieu : circo de Virieu et Champagne'),
('20419', 'canton', '0109',       '1973-09-23', '1974-11-01', 'C Luthézieu : Champagne jusqu''à la fusion'),
('20419', 'circo',  '01-02@1958', '1958-01-01', '1974-11-01', 'C Luthézieu : circo de Champagne'),
-- C bis. coupées au 1973-09-23 (acte de Bourg), fusionnées après
('575',   'canton', '0130',       '1973-09-23', '1974-01-01', 'C Amareins : Saint-Trivier-sur-Moignans jusqu''à la fusion'),
('575',   'circo',  '01-03@1958', '1958-01-01', '1974-01-01', 'C Amareins : circo de Saint-Trivier'),
('7560',  'canton', '0130',       '1973-09-23', '1974-01-01', 'C Cesseins : Saint-Trivier-sur-Moignans jusqu''à la fusion'),
('7560',  'circo',  '01-03@1958', '1958-01-01', '1974-01-01', 'C Cesseins : circo de Saint-Trivier'),
('22656', 'canton', '0113',       '1973-09-23', '1975-01-01', 'C Moëns : Ferney-Voltaire jusqu''à Prévessin-Moëns'),
('22656', 'circo',  '01-02@1958', '1958-01-01', '1975-01-01', 'C Moëns : circo de Ferney-Voltaire');

-- Une fenêtre à vider sur un atome qui n'existe pas n'a rien à vider : depuis
-- la correction des codes de 1968 dans `58` (21 octobre 2026), `59` ne crée
-- plus les fractions de Viriat.
DELETE FROM c121_cible c
 WHERE c.unit_id IS NULL
   AND NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id);

-- La fenêtre de chaque (atome, niveau), et le contrôle qu'elle est sans trou.
CREATE TEMP TABLE c121_fenetre AS
SELECT atom_id, niveau, min(valid_from) AS f_from, max(valid_to) AS f_to,
       sum(valid_to - valid_from) AS jours
  FROM c121_cible GROUP BY atom_id, niveau;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM c121_fenetre WHERE jours <> f_to - f_from;
    IF n > 0 THEN RAISE EXCEPTION '121 : % fenêtre(s) à trou ou à chevauchement', n; END IF;
    SELECT count(*) INTO n FROM c121_cible c
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id);
    IF n > 0 THEN RAISE EXCEPTION '121 : % atome(s) inconnu(s)', n; END IF;
    SELECT count(*) INTO n FROM c121_cible c
     WHERE c.unit_id IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id AND u.niveau = c.niveau);
    IF n > 0 THEN RAISE EXCEPTION '121 : % unité(s) inconnue(s)', n; END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 3. Ce que la base porte dans les fenêtres, avant
-- ---------------------------------------------------------------------------
\echo '== Périodes existantes touchées (avant) :'
SELECT m.atom_id, m.niveau, m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from >= f.f_from AND m.valid_to <= f.f_to THEN 'retirée'
            ELSE 'raccourcie' END AS sort
  FROM membership m JOIN c121_fenetre f USING (atom_id, niveau)
 WHERE m.periode && daterange(f.f_from, f.f_to)
 ORDER BY 1, 2, 4;

-- ---------------------------------------------------------------------------
-- 4. Retirer, raccourcir, insérer
-- ---------------------------------------------------------------------------
WITH r AS (
    DELETE FROM membership m USING c121_fenetre f
     WHERE m.atom_id = f.atom_id AND m.niveau = f.niveau
       AND m.valid_from >= f.f_from AND m.valid_to <= f.f_to
    RETURNING m.*)
INSERT INTO p121_trace (quoi, membership_id, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM r;

INSERT INTO p121_trace (quoi, membership_id, ancien_from, ancien_to)
SELECT 'modifie', m.membership_id, m.valid_from, m.valid_to
  FROM membership m JOIN c121_fenetre f USING (atom_id, niveau)
 WHERE m.periode && daterange(f.f_from, f.f_to);

-- Une période qui déborde des deux côtés est coupée : sa partie gauche est
-- raccourcie avec les autres, sa partie droite insérée ensuite (tracée
-- « insere »). Mémorisée d'abord : le raccourci la fait sortir du filtre.
CREATE TEMP TABLE c121_coupe AS
SELECT m.atom_id, m.unit_id, m.niveau, f.f_to AS valid_from, m.valid_to
  FROM membership m JOIN c121_fenetre f USING (atom_id, niveau)
 WHERE m.valid_from < f.f_from AND m.valid_to > f.f_to;

UPDATE membership m SET valid_to = f.f_from
  FROM c121_fenetre f
 WHERE m.atom_id = f.atom_id AND m.niveau = f.niveau
   AND m.valid_from < f.f_from AND m.valid_to > f.f_from;
UPDATE membership m SET valid_from = f.f_to
  FROM c121_fenetre f
 WHERE m.atom_id = f.atom_id AND m.niveau = f.niveau
   AND m.valid_from < f.f_to AND m.valid_to > f.f_to;

WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM c121_coupe
    RETURNING membership_id)
INSERT INTO p121_trace (quoi, membership_id) SELECT 'insere', membership_id FROM i;

WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to
      FROM c121_cible WHERE unit_id IS NOT NULL
    RETURNING membership_id)
INSERT INTO p121_trace (quoi, membership_id) SELECT 'insere', membership_id FROM i;

-- ---------------------------------------------------------------------------
-- 5. Bilan
-- ---------------------------------------------------------------------------
\echo '== Bilan de la trace :'
SELECT quoi, count(*) FROM p121_trace GROUP BY quoi ORDER BY quoi;

\echo '== Ce qui est posé :'
SELECT c.atom_id, c.niveau, coalesce(c.unit_id, '(vidé)') AS unit_id, u.nom,
       c.valid_from, c.valid_to, c.motif
  FROM c121_cible c LEFT JOIN unit u ON u.unit_id = c.unit_id AND u.niveau = c.niveau
 ORDER BY c.motif, c.niveau, c.valid_from;

-- Contrôle : plus aucun atome passé par l'Ain sans canton ni circonscription
-- entre 1941 et 1998, hors morts et naissances (fusions, créations) que la
-- trame ANR date d'elle-même.
\echo '== Atomes de l''Ain absents des deux couches une année où ANR les dessine (1941-1998) :'
WITH ain AS (
    SELECT DISTINCT m.atom_id FROM membership m JOIN unit u USING (unit_id, niveau)
     WHERE u.dep = '01'),
an AS (SELECT make_date(y, 12, 1) AS d FROM generate_series(1941, 1998) y)
SELECT a.atom_id, at.insee_geofla, min(an.d) AS de, max(an.d) AS a, count(*) AS annees
  FROM ain a JOIN atom at USING (atom_id) CROSS JOIN an
 WHERE EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = a.atom_id AND g.periode @> an.d)
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.periode @> an.d)
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.valid_to <= an.d
                     AND NOT EXISTS (SELECT 1 FROM membership m2 WHERE m2.atom_id = a.atom_id
                                       AND m2.valid_from > an.d))
 GROUP BY 1, 2 ORDER BY 3, 2;

\if :poser
\echo '== 121 POSÉ (COMMIT).'
COMMIT;
\else
\echo '== 121 ESSAI : ROLLBACK. Relancer avec -v poser=on pour écrire.'
ROLLBACK;
\endif
-- fin du § 121
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 136 — ancien 136_trous_aisne_alpes_aube_aude.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e136
-- ============================================================================
-- histgis — trous_reports.sql § 136 : trous signalés par Adrien le
--           26 octobre 2026
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=136 -f sql/trous_reports.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=136 -f sql/trous_reports.sql
--   psql -d histgis -1 -v defaire=1 -v etape=136 -f sql/trous_reports.sql
--
-- Signalés sur la carte : sans circonscription Harly (1976-1987), Lettret
-- (1971, 1985), Torvilliers et les cantons de Troyes (1975-1987) ; sans
-- canton Fontaine-les-Grès (1987), Mas-des-Cours (1953), Castelnaudary,
-- Portel-des-Corbières et Laprade (1988). Tous figurent dans `p120_reste` :
-- ce sont des trous que `120` a vus et laissés, faute de règle. Ici chacun est
-- relu dans sa source. La circonscription suit, comme dans `134`, celle du
-- canton de 1958 jusqu'au 1986-11-24 (règle de `113`) ; le trou de
-- circonscription n'était que l'ombre du trou cantonal.
--
-- 1. AISNE, Harly (02371), 1955-1973. Saint-Quentin au jalon de 1954,
--    Saint-Quentin-Sud dès 1973 : décrets n° 73-712 et 73-826, qui la nomment
--    TOUS DEUX dans Saint-Quentin-Sud (`jorf_txt/JORF_19730819_192_raw.txt`,
--    l. 1600). Verdict `plusieurs_actes` : la règle B de `120` n'admet qu'un
--    acte. Aucun autre acte de l'Aisne entre 1955 et 1973. Bout gauche.
--    Circonscription : liste départementale, puis la 2e (Saint-Quentin, 1958).
--
-- 2. HAUTES-ALPES, Lettret (05074), 1941-1982. Tallard en 1870 et dès 1982 ;
--    entre les deux, le jalon de 1968 la lisait au canton « 28 », hors bornes
--    du département, avec Tallard (23) pour autre lecture
--    (`cog1968/communes_1968_fusion.csv` : `canton_conteste`, `hors_borne`).
--    La base en avait fait Gap-Nord-Ouest (0528), canton de 1982. Le décret
--    de 1973 qui divise Gap (`jorf_txt/JORF_19730717_164_col.txt`, l. 875 et
--    suiv.) ne nomme pas Lettret, celui de 1982 non plus (Gap seul). Les deux
--    rattachements à 0528 de 1968-1973 sont RETIRÉS (gardés dans la trace) et
--    Tallard posé de 1941 à 1982. Circonscription : liste, puis la 1re.
--
-- 3. AUBE.
--    Torvilliers (10381), 1955-1973 : Troyes-2 au jalon de 1954, Sainte-Savine
--      par le décret n° 73-652, qui la nomme (`JORF_19730717_164_raw.txt`,
--      l. 796-798) — la lecture l'avait perdue en fin de ligne (« et de
--      Torvilliers »). Bout gauche ; circonscription : liste, puis la 3e
--      (Troyes-2, 1958).
--    Fontaine-les-Grès (10151), 1985-1988 : décret n° 85-71 du 22 janvier
--      1985, art. 2 (`JORF_19850123_19_raw.txt`, l. 2989) : « détachée du
--      canton de Romilly-sur-Seine-I et rattachée au canton de Méry-sur-Seine »,
--      effet aux cantonales du 1985-03-10. La base ne la mettait à Méry qu'en
--      1988. Circonscription : la 3e jusqu'en 1986.
--    Les cantons de Troyes créés en 1973 (4e à 7e, fractions #1029 à #1032)
--      n'avaient aucune circonscription jusqu'en 1986 : `113` donne à un atome
--      celle de son canton de 1958, et ils n'en avaient pas. Ils sont rangés
--      par leur SOL : chaque fraction de 1973 tombe à 100 % dans un seul
--      canton d'avant 1973 (`carte_coupe_ville('10387', …)` en 1960 et 1980,
--      lignes de `cartes/coupes_ville.csv`) :
--         1973      → avant 1973 → circonscription de 1958
--         Troyes-1  → Troyes-1   → 1re          Troyes-4 → Troyes-2 → 3e
--         Troyes-2  → Troyes-1   → 1re          Troyes-5, -6, -7 → Troyes-3 → 2e
--         Troyes-3  → Troyes-2   → 3e
--      C'est exactement le rangement de 1986 (`circo/partition_ville.csv`).
--      Or la même règle de `113` gardait aux fractions #1023 et #1024 la
--      circonscription de leur canton de 1958 jusqu'en 1986, alors que leur
--      sol change en 1973 : Troyes-2 passait de la 3e à la 1re, Troyes-3 de
--      la 2e à la 3e. Ces deux rattachements de `113` sont COUPÉS au
--      1973-09-23 (ancienne borne dans la trace) et prolongés par le bon.
--
-- 4. AUDE. Aucun acte de 1973 à 1998 ne touche Castelnaudary, Sigean ni
--    Mas-Cabardès : 1973 (Carcassonne, Narbonne), décret du 22 janvier 1985
--    (Narbonne, Carcassonne), 26 février 1997 (Carcassonne-II-Sud), relus
--    dans `JORF_19730717_164_col.txt`, `JORF_19850123_19_raw.txt` (l. 3007),
--    `JORF_19970227_49_col.txt` (l. 2284).
--    Castelnaudary-Nord et -Sud (fractions #1109, #1110), 1973-1998 : même
--      canton aux deux bouts ; `120` ne traite pas les fractions.
--    Portel-des-Corbières (11295), 1973-1998 : Sigean aux deux bouts.
--      Verdict `accord_nomme` de `120` par ERREUR D'APPARIEMENT : les décrets
--      n° 82-35 (Outreau) et 91-217 (canton de Portel), qui nomment « Portel »
--      — Le Portel, Pas-de-Calais (62667) —, ont été rapportés à la commune
--      de l'Aude par le repli « autre departement » de
--      `cantons/composition_jo.py` (GEOFLA écrit « LE PORTEL »).
--    Laprade (11189), 1973-1993 : décret du 25 janvier 1993
--      (`JORF_19930127_22_col.txt`, l. 976) : « rattachée au canton de
--      Saissac », depuis Mas-Cabardès ; la base pose Saissac dès le
--      1993-01-26. Mas-Cabardès jusque-là.
--    Mas-des-Cours (11223), 1953 : table analytique du JO de 1953, p. 1749,
--      « Commune de Mas-des-Cours au canton de Carcassonne-Est »
--      (`cantons/transferts_tables_jo.csv`) ; la base arrêtait Capendu au
--      1953-02-22 et ne reprenait Carcassonne-Est qu'au jalon de 1954.
--    Circonscriptions de 1958 jusqu'en 1986 : Castelnaudary 3e, Sigean 2e,
--      Mas-Cabardès 1re — celles que ces atomes avaient jusqu'en 1973.
--
-- Réversible : `p136_trace`. Rejouable. Après `134` (même nature).
-- Il retire deux lignes du jalon de 1968 (`59`/`81`) et coupe deux lignes de
-- `113` : rejouer l'un de ceux-là demande de défaire celui-ci d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p136_trace (
    quoi text NOT NULL, cle text NOT NULL,
    atom_id text, unit_id text, niveau text,
    ancien_from date, ancien_to date,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM p136_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
-- bornes rendues, lignes retirées remises
UPDATE membership m SET valid_to = t.ancien_to
  FROM p136_trace t WHERE t.quoi = 'coupe' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p136_trace WHERE quoi = 'retire';
DELETE FROM p136_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- Lignes à retirer (jalon de 1968 mal lu) et à couper (`113`, Troyes)
DROP TABLE IF EXISTS t136_retire;
CREATE TEMP TABLE t136_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM membership
 WHERE atom_id = '19331' AND niveau = 'canton' AND unit_id = '0528'
   AND valid_to <= '1973-09-23';

DROP TABLE IF EXISTS t136_coupe;
CREATE TEMP TABLE t136_coupe AS
SELECT membership_id, atom_id, unit_id, valid_to
  FROM membership
 WHERE niveau = 'circo' AND valid_from = '1958-01-01' AND valid_to = '1986-11-24'
   AND (atom_id, unit_id) IN (('38334#1023', '10-03@1958'), ('38334#1024', '10-02@1958'));

DROP TABLE IF EXISTS t136_lu;
CREATE TEMP TABLE t136_lu (atom_id text, niveau text, unit_id text, du date, au date, fonde text);
INSERT INTO t136_lu VALUES
-- 1. Aisne
('16690','canton','0228','1955-01-01','1973-09-23','Harly : Saint-Quentin (bout gauche) ; 73-712, 73-826'),
('16690','circo','L0201@1945','1955-01-01','1958-01-01','liste départementale'),
('16690','circo','02-02@1958','1958-01-01','1986-11-24','1958 : canton de Saint-Quentin'),
-- 2. Hautes-Alpes
('19331','canton','0523','1941-01-01','1982-03-14','Lettret : Tallard ; jalon de 1968 contesté, hors bornes'),
('19331','circo','L0501@1945','1945-01-01','1958-01-01','liste départementale'),
('19331','circo','05-01@1958','1958-01-01','1986-11-24','1958 : canton de Tallard'),
-- 3. Aube
('37780','canton','1023','1955-01-01','1973-09-23','Torvilliers : Troyes-2 (bout gauche) ; 73-652'),
('37780','circo','L1001@1945','1955-01-01','1958-01-01','liste départementale'),
('37780','circo','10-03@1958','1958-01-01','1986-11-24','1958 : canton de Troyes-2'),
('14213','canton','1014','1985-03-10','1988-09-25','Fontaine-les-Grès : 85-71 art. 2, Méry-sur-Seine'),
('14213','circo','10-03@1958','1985-03-10','1986-11-24','1958 : canton de Romilly-sur-Seine'),
('38334#1023','circo','10-01@1958','1973-09-23','1986-11-24','Troyes-2 de 1973, sol de Troyes-1 d''avant'),
('38334#1024','circo','10-03@1958','1973-09-23','1986-11-24','Troyes-3 de 1973, sol de Troyes-2 d''avant'),
('38334#1029','circo','10-03@1958','1973-09-23','1986-11-24','Troyes-4 de 1973, sol de Troyes-2 d''avant'),
('38334#1030','circo','10-02@1958','1973-09-23','1986-11-24','Troyes-5 de 1973, sol de Troyes-3 d''avant'),
('38334#1031','circo','10-02@1958','1973-09-23','1986-11-24','Troyes-6 de 1973, sol de Troyes-3 d''avant'),
('38334#1032','circo','10-02@1958','1973-09-23','1986-11-24','Troyes-7 de 1973, sol de Troyes-3 d''avant'),
-- 4. Aude
('7123#1109','canton','1109','1973-09-23','1998-03-15','Castelnaudary-Nord aux deux bouts'),
('7123#1110','canton','1110','1973-09-23','1998-03-15','Castelnaudary-Sud aux deux bouts'),
('7123#1109','circo','11-03@1958','1973-09-23','1986-11-24','1958 : Castelnaudary-Nord'),
('7123#1110','circo','11-03@1958','1973-09-23','1986-11-24','1958 : Castelnaudary-Sud'),
('27661','canton','1130','1973-09-23','1998-03-15','Portel-des-Corbières : Sigean aux deux bouts'),
('27661','circo','11-02@1958','1973-09-23','1986-11-24','1958 : canton de Sigean'),
('27852','canton','1121','1973-09-23','1993-01-26','Laprade : Mas-Cabardès jusqu''au décret du 25 janvier 1993'),
('27852','circo','11-01@1958','1973-09-23','1986-11-24','1958 : canton de Mas-Cabardès'),
('21505','canton','1107','1953-02-22','1954-01-01','Mas-des-Cours : table analytique 1953, p. 1749');

\echo ''
\echo '=== 1. Retirés (attendu : 2, Lettret à Gap-Nord-Ouest 1968-1973) ==='
SELECT * FROM t136_retire ORDER BY valid_from;

\echo ''
\echo '=== 2. Coupés au 1973-09-23 (attendu : 2, Troyes-2 et -3) ==='
SELECT * FROM t136_coupe ORDER BY atom_id;

\echo ''
\echo '=== 3. À poser (attendu : 26 lignes, aucune collision) ==='
SELECT l.atom_id, l.niveau, l.unit_id, l.du, l.au,
       (SELECT string_agg(m.unit_id||' '||m.valid_from||'→'||m.valid_to, ', ')
          FROM membership m WHERE m.atom_id = l.atom_id AND m.niveau = l.niveau
           AND m.periode && daterange(l.du, l.au, '[)')
           AND m.membership_id NOT IN (SELECT membership_id FROM t136_retire)
           AND NOT (m.membership_id IN (SELECT membership_id FROM t136_coupe)
                    AND l.du >= '1973-09-23')) AS collision
  FROM t136_lu l ORDER BY 1, 2, 4;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t136_retire) <> 2 OR (SELECT count(*) FROM t136_coupe) <> 2 THEN
        RAISE EXCEPTION 'La base a bougé : lignes à retirer ou à couper introuvables (recettes 1-2).';
    END IF;
END $$;

INSERT INTO p136_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to
  FROM t136_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t136_retire);

INSERT INTO p136_trace (quoi, cle, atom_id, unit_id, niveau, ancien_to)
SELECT 'coupe', membership_id::text, atom_id, unit_id, 'circo', valid_to FROM t136_coupe;
UPDATE membership SET valid_to = '1973-09-23'
 WHERE membership_id IN (SELECT membership_id FROM t136_coupe);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, du, au FROM t136_lu l
  -- au rejeu, `123` a déjà posé les 4e à 7e cantons de Troyes
  -- (`circo/partition_ville.csv`, état « 136 ») : même unité, rien à faire
   WHERE NOT EXISTS (SELECT 1 FROM membership m
                      WHERE m.atom_id = l.atom_id AND m.niveau = l.niveau
                        AND m.unit_id = l.unit_id
                        AND m.periode @> daterange(l.du, l.au, '[)'))
  RETURNING membership_id)
INSERT INTO p136_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p136_trace GROUP BY 1 ORDER BY 1;
\endif
\endif
-- fin du § 136
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 137 — ancien 137_trous_par_l_acte.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e137
-- ============================================================================
-- histgis — trous_reports.sql § 137 : les trous que `120` a laissés, suivis
--           acte par acte d'un bout à l'autre ; puis les circonscriptions
--
--   ESSAI (défaut) :  psql -d histgis -v etape=137 -f sql/trous_reports.sql
--   POSE          :  psql -d histgis -v poser=on -v etape=137 -f sql/trous_reports.sql
--   (depuis la RACINE du dépôt : les \copy sont relatifs au répertoire de lancement)
--
-- Une transaction. Sans `-v poser=on` : tout est calculé, affiché, ROLLBACK.
-- ÉCRIT DANS `membership`, seulement dans des TROUS ; tracé dans `p137_trace`,
-- règle par règle dans `p137_qualite` ; le § 1 défait le passage précédent :
-- rejouable seul. Ce qui reste est dans `p137_reste`, avec son motif.
--
-- Écrit le 26 octobre 2026, à la demande d'Adrien (« corriger les 2 600 trous
-- restants »), après `136` qui en avait relu dix à la main. Mesuré ce jour-là
-- sur la base : 1 976 trous cantonaux intérieurs à [1941, 1999] (les autres de
-- `p120_reste` avaient été comblés depuis par `127`-`136`).
--
-- POURQUOI `120` LES LAISSAIT
-- ===========================
-- `120` pose un trou quand il n'a qu'UNE lecture : même canton aux deux bouts
-- sans acte (règle A), ou un seul acte qui ouvre le bout droit (règle B). Tout
-- le reste allait dans `p120_reste`. Or les dix cas relus pour `136` avaient
-- tous une lecture simple, que `120` ne savait pas faire :
--   * Harly : DEUX actes la nomment, au même canton, au même effet ;
--   * Torvilliers : aucun acte lu ne la nomme, mais le canton d'arrivée
--     (Sainte-Savine) NAÎT au bout droit — elle ne pouvait pas y être avant ;
--   * Portel : un acte la nommait ailleurs… par erreur d'appariement.
--
-- LA RÈGLE : SUIVRE LA COMMUNE D'UN BOUT À L'AUTRE
-- ================================================
-- On part du canton du bout gauche. Chaque acte lu qui NOMME la commune
-- (`acte_composition`, compléments de `110`, rattachements des tables du JO
-- de `cantons/transferts_tables_trous.csv` ; même date d'effet que `120`)
-- la fait passer, à son effet, dans le canton qu'il nomme — reconnu par son
-- nom dans le département (celui du bout droit, du bout gauche, ou une unité
-- unique qui porte ce nom). Arrivé au bout droit, trois cas :
--   * on est dans le canton du bout droit : la chaîne est fermée ;
--   * le canton du bout droit n'a AUCUN autre atome pendant le reste du
--     trou : il naît (ou renaît) au bout droit, la commune y entre à ce
--     moment — `naissance` ;
--   * le canton où l'on est n'a plus aucun autre atome à partir d'une date D
--     du trou : il disparaît en D, la commune passe au bout droit en D —
--     `disparition`.
-- Sinon les deux cantons coexistent et rien de lu ne dit QUAND la commune a
-- changé : non posé, motif `coexistent` (lecture du jalon, transfert non lu).
--
-- Garde d'identité (celle de `120`) : un même code a servi à deux cantons.
-- Quand le canton suivi garde son code mais change de nom d'un bout à l'autre
-- (Crécy-en-Brie → Crécy-la-Chapelle, Soissons → Soissons-Nord), on exige
-- qu'un autre atome au moins y soit aux deux bouts ; sinon `identite_rompue`.
--
-- Ce que la règle accepte, et que `120` refusait : franchir un acte du
-- département dont la composition n'est pas lue. Un décret nomme les
-- communes qu'il déplace ; une commune qu'aucun acte lu ne nomme est
-- présumée rester. La présomption tombe si un acte NON LU l'a déplacée :
-- c'est le risque accepté, et il est compté au § 5 (`actes_non_lus`).
--
-- FRACTIONS : seulement le cas « même canton aux deux bouts » (Castelnaudary).
-- Un acte nomme la ville, pas la fraction : la chaîne n'a pas de sens.
--
-- LES CIRCONSCRIPTIONS (§ 8)
-- ==========================
-- Un trou de canton était aussi un trou de circonscription : `113` et `122`
-- lisent les cantons. Après la pose, pour CHAQUE atome qui a un canton et
-- pas de circonscription dans [1945-01-01, 1986-11-24) — pas seulement ceux
-- de ce fichier —, la circonscription est celle :
--   * 1958-1986 : du canton qu'il avait au 1er décembre 1958 (règle de
--     `113`), si ses autres atomes n'en ont qu'une à cette date ;
--   * sinon, et pour 1945-1958 : celle qu'ont les autres atomes de son
--     canton pendant le trou, si elle est unique.
-- Un canton partagé entre deux circonscriptions ne donne rien.
-- AVANT ces deux règles, dans les départements que `113` n'a pas posés
-- (cantons divisés, ou un canton absent de la lecture), l'atlas lui-même :
-- chaque canton qu'il range dans une seule circonscription — `circo_atlas_partiel`.
-- Les unités de ces circonscriptions sont créées ici et tracées.
-- Les trois règles ne prennent QUE dans le département du canton du trou
-- (la Corse ramenée à 20) — la garde de `113` du 20 octobre 2026. Sans elle,
-- le canton de 1958 d'une commune passée dans un autre département lui
-- rendait la circonscription de l'ancien : Rillieux, les Sathonay, Genay,
-- Montanay dans la 3e de l'Ain jusqu'en 1986, cinq communes cédées par
-- l'Isère dans la 5e de l'Isère, Ytres dans la 5e de la Somme (corrigé le
-- 1er novembre 2026 ; la base l'a été par `141`).
--
-- Prérequis : ceux de `120`, et `120` lui-même. Passe après `136`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?poser}
\else
\set poser off
\endif

BEGIN;

DO $$
BEGIN
    IF to_regclass('histgis.acte_effet') IS NULL OR to_regclass('histgis.acte_composition') IS NULL
       OR to_regclass('histgis.scrutin_cantonal') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `72` et `75` (acte_effet, acte_composition, scrutin_cantonal).';
    END IF;
    IF to_regclass('histgis.p120_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : `120` d''abord — ce fichier comble ce qu''il laisse.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p137_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m
 USING p137_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v
 USING p137_trace t
 WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM unit u
 USING p137_trace t
 WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p137_trace;

\echo ''
\echo '============================================================'
\echo ' 137 — LES TROUS SUIVIS ACTE PAR ACTE, PUIS LES CIRCONSCRIPTIONS'
\echo '============================================================'
\echo ''
\echo '-- 1. témoins, avant écriture'
SELECT d AS date,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'canton' AND m.periode @> d) AS cantons,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'circo'  AND m.periode @> d) AS circos
FROM   unnest(ARRAY['1950-06-01','1960-06-01','1968-06-01','1975-06-01','1980-06-01','1990-06-01']::date[]) d;

-- ===========================================================================
-- § 2 à 4 : REPRIS DE `120` À L'IDENTIQUE (noms, événements lus, trous et
-- verdicts de `120`). Le verdict de `120` n'est gardé que pour le compte
-- rendu : la règle de ce fichier ne s'en sert pas.
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- 2. Les noms : normalisation et comparaison — celles de `110`, à l'identique
-- ---------------------------------------------------------------------------
CREATE FUNCTION pg_temp.k(t text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    s text := upper(coalesce(t, ''));
    r text[] := ARRAY['XIII','13', 'XII','12', 'XI','11', 'IX','9', 'VIII','8', 'VII','7',
                      'VI','6', 'IV','4', 'V','5', 'III','3', 'II','2', 'X','10', 'I','1'];
    i int;
BEGIN
    s := replace(s, 'Œ', 'OE');
    s := translate(s, 'ÀÂÄÁÃÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜŸ''’-.,()',
                      'AAAAACEEEEIIIINOOOOOUUUUY       ');
    s := regexp_replace(s, '\m(LE|LA|LES|L|D|DE|DU|DES|CANTON|SUR|EN|ET)\M', ' ', 'g');
    s := regexp_replace(s, '\mSAINTE?\M', 'ST', 'g');
    FOR i IN 1 .. array_length(r, 1) BY 2 LOOP
        s := regexp_replace(s, '\m' || r[i] || '\M', r[i + 1], 'g');
    END LOOP;
    s := regexp_replace(s, '\m([0-9]+)(ER|EME|E)\M', '\1', 'g');
    RETURN array_remove(string_to_array(btrim(regexp_replace(s, '\s+', ' ', 'g')), ' '), '');
END $f$;

CREATE FUNCTION pg_temp.meme(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text[] := pg_temp.k(a);
    y text[] := pg_temp.k(b);
    q text[] := ARRAY['NORD','SUD','EST','OUEST','CENTRE','NE','NO','SE','SO','CAMPAGNE','VILLE',
                      '1','2','3','4','5','6','7','8','9','10','11','12','13'];
    reste text[];
BEGIN
    IF cardinality(x) = 0 OR cardinality(y) = 0 THEN RETURN false; END IF;
    IF x <@ y AND y <@ x THEN RETURN true; END IF;
    IF x <@ y THEN
        reste := ARRAY(SELECT e FROM unnest(y) e WHERE e <> ALL (x));
    ELSIF y <@ x THEN
        reste := ARRAY(SELECT e FROM unnest(x) e WHERE e <> ALL (y));
    ELSE
        RETURN false;
    END IF;
    RETURN NOT (reste && q);
END $f$;

-- Le nom qu'une unité porte au plus près d'une date : la version qui la
-- couvre, sinon la plus proche ; `unit.nom` faute de version.
CREATE FUNCTION pg_temp.nom_a(u text, d date) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT coalesce(
        (SELECT v.nom FROM unit_version v WHERE v.unit_id = u
          ORDER BY CASE WHEN v.periode @> d THEN 0
                        WHEN d < v.valid_from THEN v.valid_from - d
                        ELSE d - v.valid_to + 1 END, v.valid_from
          LIMIT 1),
        (SELECT n.nom FROM unit n WHERE n.unit_id = u AND n.niveau = 'canton'));
$f$;

-- ---------------------------------------------------------------------------
-- 3. Les événements lus : qui nomme quelle commune, à quelle date d'effet
-- ---------------------------------------------------------------------------
-- Le registre (`acte_composition`), à la date d'effet de `75` ; et les
-- lectures de `110`, à SA date d'effet (règle C) — une commune nommée par
-- l'une ou l'autre est « nommée ».
CREATE TEMP TABLE p120_lj_transfert (
    decret text, date date, dep text, commune text, insee text, nom_ref text, appariement text,
    canton_source text, canton_destination text, legifrance_url text, jo text, date_jo date, source text);
\copy p120_lj_transfert FROM 'cantons/transferts_complement.csv' WITH (FORMAT csv, HEADER true)
\copy p120_lj_transfert FROM 'cantons/transferts_tables_jo.csv' WITH (FORMAT csv, HEADER true)
CREATE TEMP TABLE p120_lj_compo (
    jo text, decret text, date date, dep text, canton text, nom_texte text, insee text, nom_ref text,
    dep_insee text, appariement text, attribution text, legifrance_url text);
\copy p120_lj_compo FROM 'cantons/composition_complement.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE p120_scrutin (tour1 date PRIMARY KEY);
INSERT INTO p120_scrutin SELECT tour1 FROM scrutin_cantonal;
INSERT INTO p120_scrutin VALUES ('1945-09-23'), ('1949-03-20'), ('1951-10-07'), ('1955-04-17'), ('1958-04-20')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE p120_nom AS
SELECT 'registre'::text AS origine, c.dep, c.decret, c.date_acte, c.insee, c.canton,
       (SELECT min(s.tour1) FROM p120_scrutin s WHERE s.tour1 >= c.date_acte) AS effet
FROM   acte_composition c
WHERE  c.insee IS NOT NULL AND c.insee <> ''
UNION ALL
SELECT 'compo_110', c.dep, c.decret, c.date, c.insee, c.canton,
       (SELECT min(s.tour1) FROM p120_scrutin s WHERE s.tour1 >= c.date)
FROM   p120_lj_compo c WHERE c.insee <> ''
UNION ALL
SELECT 'transfert_110', t.dep, t.decret, t.date, t.insee, t.canton_destination, t.date_jo + 1
FROM   p120_lj_transfert t WHERE t.insee <> '';
CREATE INDEX ON p120_nom (insee, effet);

-- Les actes du département, comme `95` les compte (hors actes sans effet),
-- plus les actes du complément de `110` à leur signature.
CREATE TEMP TABLE p120_acte_dep AS
SELECT DISTINCT d.dep, e.date_effet AS quand, e.legifrance_id AS acte
FROM   acte_departement d
JOIN   acte_effet e ON e.legifrance_id = d.legifrance_id
WHERE  e.date_effet IS NOT NULL
  AND  NOT EXISTS (SELECT 1 FROM acte_sans_effet x WHERE x.legifrance_id = e.legifrance_id)
UNION
SELECT DISTINCT c.dep, c.date, 'compo_110:' || coalesce(c.decret, c.jo)
FROM   p120_lj_compo c;

-- Un acte du registre est LU EN ENTIER, au sens de la règle B large, si son
-- titre nomme des cantons et que chacun a une composition lue sous le même
-- décret. Le complément de `110` n'a pas de titre : jamais « entier ».
--
-- Le nom lu vient de l'OCR du JO, le titre de l'index Légifrance : une lettre
-- de travers (« Oycnnax-Sud » pour OYONNAX-SUD, décret n° 82-77) ne fait pas
-- un canton non lu. Tolérance : même longueur normalisée, UNE lettre
-- différente au plus — une substitution d'OCR, pas un nom voisin.
CREATE FUNCTION pg_temp.proche(a text, b text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE AS $f$
DECLARE
    x text := array_to_string(pg_temp.k(a), ' ');
    y text := array_to_string(pg_temp.k(b), ' ');
    n int := 0;
    i int;
BEGIN
    IF pg_temp.meme(a, b) THEN RETURN true; END IF;
    IF length(x) <> length(y) OR length(x) < 5 THEN RETURN false; END IF;
    FOR i IN 1 .. length(x) LOOP
        IF substr(x, i, 1) <> substr(y, i, 1) THEN n := n + 1; END IF;
    END LOOP;
    RETURN n <= 1;
END $f$;

CREATE TEMP TABLE p120_acte_entier AS
SELECT k.legifrance_id AS acte
FROM   acte_cantonal k
WHERE  coalesce(btrim(k.cantons_titre), '') <> ''
  AND  NOT EXISTS (
        SELECT 1 FROM unnest(string_to_array(k.cantons_titre, ',')) t(nom)
        WHERE NOT EXISTS (
            SELECT 1 FROM acte_composition c
            WHERE c.date_acte = k.date_signature
              AND c.decret = replace(k.decret, 'n° ', '')
              AND pg_temp.proche(c.canton, btrim(t.nom))));

-- ---------------------------------------------------------------------------
-- 4. Les trous, et le verdict de chacun
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p120_trou AS
WITH l AS (
    SELECT m.atom_id, m.unit_id, m.valid_to,
           lead(m.unit_id)    OVER w AS unit_d,
           lead(m.valid_from) OVER w AS from_d
    FROM   membership m
    WHERE  m.niveau = 'canton'
    WINDOW w AS (PARTITION BY m.atom_id ORDER BY m.valid_from)
)
SELECT l.atom_id, a.insee_geofla AS insee,
       (a.fraction OR l.atom_id LIKE '%#%') AS fraction,
       trim(u.dep::text) AS dep,
       l.valid_to AS valid_from, l.from_d AS valid_to,
       l.unit_id AS unit_g, l.unit_d
FROM   l
JOIN   atom a ON a.atom_id = l.atom_id
JOIN   unit u ON u.unit_id = l.unit_id AND u.niveau = 'canton'
WHERE  l.from_d > l.valid_to
  AND  l.valid_to >= DATE '1941-01-01'
  AND  l.from_d   <= DATE '1999-01-01';
CREATE INDEX ON p120_trou (atom_id);

ALTER TABLE p120_trou
    ADD COLUMN n_nomme int, ADD COLUMN effet_nomme date, ADD COLUMN canton_nomme text,
    ADD COLUMN n_actes int, ADD COLUMN n_actes_bloquants int,
    ADD COLUMN nom_g text, ADD COLUMN nom_d text, ADD COLUMN verdict text;

UPDATE p120_trou t SET
    n_nomme = (SELECT count(DISTINCT (n.effet, n.canton)) FROM p120_nom n
                WHERE n.insee = t.insee AND n.effet > t.valid_from AND (n.effet <= t.valid_to OR n.date_acte < t.valid_to)),
    nom_g = pg_temp.nom_a(t.unit_g, t.valid_from - 1),
    nom_d = pg_temp.nom_a(t.unit_d, t.valid_to);
UPDATE p120_trou t SET
    effet_nomme  = n.effet,
    canton_nomme = n.canton
FROM (SELECT DISTINCT ON (x.atom_id, x.valid_from) x.atom_id, x.valid_from, n.effet, n.canton
        FROM p120_trou x JOIN p120_nom n
          ON n.insee = x.insee AND n.effet > x.valid_from AND (n.effet <= x.valid_to OR n.date_acte < x.valid_to)
       WHERE x.n_nomme = 1
       ORDER BY x.atom_id, x.valid_from, n.origine) n
WHERE n.atom_id = t.atom_id AND n.valid_from = t.valid_from;

-- « Nommé dans le trou » : l'effet tombe dans le trou, OU l'acte est signé
-- avant la fin du trou et prend effet après — le bout droit a alors été posé
-- à la date du décret ou de sa parution, et non au scrutin qui suit (`117` :
-- Bourg-Couronne au 1982-01-26 ; `75` dirait 1982-03-14). Vandeins, nommé
-- par le n° 82-77, restait sinon `desaccord_sans_acte` (20 octobre 2026).

-- les actes du département qui prennent effet DANS le trou, hors celui qui
-- ouvre le bout droit ; et ceux d'entre eux qui ne sont pas « lus en entier »
-- ou qui nomment la commune
UPDATE p120_trou t SET
    n_actes = (SELECT count(DISTINCT a.acte) FROM p120_acte_dep a
                WHERE a.dep = t.dep AND a.quand > t.valid_from AND a.quand < t.valid_to),
    n_actes_bloquants = (SELECT count(DISTINCT a.acte) FROM p120_acte_dep a
                WHERE a.dep = t.dep AND a.quand > t.valid_from AND a.quand < t.valid_to
                  AND NOT EXISTS (SELECT 1 FROM p120_acte_entier e WHERE e.acte = a.acte));

UPDATE p120_trou t SET verdict = CASE
    WHEN fraction THEN 'fraction'
    WHEN EXISTS (SELECT 1 FROM pseudo_canton_trace p
                  WHERE p.quoi = 'unit' AND p.cle IN (t.unit_g, t.unit_d)) THEN 'pseudo_canton'
    WHEN (t.unit_g ~ '^20[0-9]{2}$' OR t.unit_d ~ '^2[AB0][0-9]{2}$')
     AND t.valid_from < DATE '1976-01-01' AND t.valid_to > DATE '1976-01-01' THEN 'corse_1976'
    -- A
    WHEN t.unit_g = t.unit_d AND t.n_nomme = 0 AND NOT pg_temp.meme(t.nom_g, t.nom_d)
                                                    THEN 'identite_glissante'
    WHEN t.unit_g = t.unit_d AND t.n_nomme = 0      THEN 'accord'
    WHEN t.unit_g = t.unit_d AND NOT EXISTS (
            SELECT 1 FROM p120_nom n
             WHERE n.insee = t.insee AND n.effet > t.valid_from AND (n.effet <= t.valid_to OR n.date_acte < t.valid_to)
               AND NOT pg_temp.meme(n.canton, t.nom_d))
     AND pg_temp.meme(t.nom_g, t.nom_d)             THEN 'accord_confirme'
    WHEN t.unit_g = t.unit_d                        THEN 'accord_nomme'
    -- B
    WHEN t.n_nomme = 0                              THEN 'desaccord_sans_acte'
    WHEN t.n_nomme > 1                              THEN 'plusieurs_actes'
    WHEN t.effet_nomme < t.valid_to                 THEN 'nomme_milieu'
    WHEN NOT pg_temp.meme(t.canton_nomme, t.nom_d)  THEN 'acte_autre_canton'
    WHEN t.n_actes = 0                              THEN 'chainage_acte'
    WHEN t.n_actes_bloquants = 0                    THEN 'chainage_acte_large'
    ELSE                                                 'chainage_bloque'
END;


-- ===========================================================================
-- FIN DE LA REPRISE DE `120`
-- ===========================================================================

-- Les rattachements des tables du JO dont la commune n'avait pas de canton en
-- base à la date : `transferts_tables.py` ne les convertissait pas, faute de
-- bord gauche (Missy-aux-Bois au canton de Soissons, table de 1950, signalé le
-- 27 octobre 2026). `cantons/transferts_tables_trous.py` les date par la page.
CREATE TEMP TABLE p137_table_trou (LIKE p120_lj_transfert);
\copy p137_table_trou FROM 'cantons/transferts_tables_trous.csv' WITH (FORMAT csv, HEADER true)
INSERT INTO p120_nom
SELECT 'table_trou', t.dep, t.decret, t.date, t.insee, t.canton_destination, t.date_jo + 1
FROM   p137_table_trou t WHERE t.insee <> '';

-- Les noms de canton que l'OCR a défigurés au-delà de ce que `resout`
-- (§ 5) tolère — une lettre doublée ou perdue (« Cliinon », « Haumont »),
-- un trait d'union de trop (« Pont-Château »), la ligne suivante collée au
-- nom (« Yvelot Schaffhouse-sur-Zorn à la commune de ») : relus à la main
-- dans `cantons/alias_ocr_137.csv` (20 décembre 2026), clé (département,
-- nom lu, commune). La colonne `effet` remplace la date d'effet quand la
-- lecture l'a faussée aussi (Marçay : page d'une autre entrée ; Sainte-Anne-
-- sur-Brivet : page du numéro complémentaire). Seules les lignes
-- `applique` jouent ; les lignes `laisse` disent pourquoi un nom résolu ne
-- doit pas l'être ici (cinq trous comblés par `211` à la date du décret, que
-- `137` daterait autrement — `211` refuserait alors un segment vide ;
-- Hautmont, canton sans autre commune avant 1968).
CREATE TEMP TABLE p137_alias (
    dep text, nom_lu text, insee text, canton text, effet date, statut text, note text);
\copy p137_alias FROM 'cantons/alias_ocr_137.csv' WITH (FORMAT csv, HEADER true)
DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM p137_alias a
     WHERE a.statut = 'applique'
       AND NOT EXISTS (SELECT 1 FROM p120_nom x
                        WHERE x.dep = a.dep AND x.insee = a.insee AND x.canton = a.nom_lu);
    IF n > 0 THEN
        RAISE EXCEPTION 'REFUS : % alias `applique` de cantons/alias_ocr_137.csv ne trouvent plus leur lecture.', n;
    END IF;
END $$;
UPDATE p120_nom x SET canton = a.canton, effet = coalesce(a.effet, x.effet)
  FROM p137_alias a
 WHERE a.statut = 'applique' AND x.dep = a.dep AND x.insee = a.insee AND x.canton = a.nom_lu;

\echo ''
\echo '-- 4. les trous restants, au tamis de `120`'
SELECT verdict, count(*) AS trous, count(DISTINCT atom_id) AS atomes, count(DISTINCT dep) AS deps,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p120_trou GROUP BY 1 ORDER BY 2 DESC;

-- ---------------------------------------------------------------------------
-- 5. Suivre la commune d'un bout à l'autre
-- ---------------------------------------------------------------------------
-- Le canton qu'un acte nomme : celui du bout droit ou du bout gauche, sinon
-- l'UNIQUE unité du département (des deux, pour la Corse) qui en porte le nom,
-- à n'importe quelle date — les noms datés sont rares en base (1870, 1999),
-- une fenêtre de dates ne trouvait pas « Lisieux-III » sous « Lisieux 3e
-- canton ». Trois essais, du plus sûr au moins sûr, chacun exigeant l'unicité :
-- même nom (`meme`) ; une lettre d'OCR (`proche` : « Fiers-Sud », « Bemay ») ;
-- nom tronqué, au moins huit lettres (« Marange-Silvang »). La fin de phrase
-- que la lecture a parfois collée au nom (« Montbazon il est créé un
-- canton… ») est coupée d'abord.
CREATE TEMP TABLE p137_unom AS
SELECT DISTINCT u.unit_id, trim(u.dep::text) AS dep, x.nom
FROM   unit u
CROSS JOIN LATERAL (SELECT v.nom FROM unit_version v WHERE v.unit_id = u.unit_id
                    UNION SELECT u.nom) x
WHERE  u.niveau = 'canton' AND x.nom IS NOT NULL;
CREATE INDEX ON p137_unom (dep);

CREATE FUNCTION pg_temp.resout(p_nom text, p_date date, p_g text, p_d text,
                               p_nom_g text, p_nom_d text, p_deps text[]) RETURNS text
LANGUAGE plpgsql STABLE AS $f$
DECLARE r text[]; n text; kn text;
BEGIN
    n := regexp_replace(p_nom, '\s+(il|est|qui|et|comprenant|prend|sont|dénommés?)\s.*$', '');
    IF pg_temp.meme(n, p_nom_d) OR pg_temp.meme(n, pg_temp.nom_a(p_d, p_date)) THEN
        RETURN p_d;
    END IF;
    IF pg_temp.meme(n, p_nom_g) OR pg_temp.meme(n, pg_temp.nom_a(p_g, p_date)) THEN
        RETURN p_g;
    END IF;
    SELECT array_agg(DISTINCT x.unit_id) INTO r FROM p137_unom x
     WHERE x.dep = ANY (p_deps) AND pg_temp.meme(x.nom, n);
    IF cardinality(r) = 1 THEN RETURN r[1]; END IF;
    IF cardinality(r) > 1 THEN RETURN NULL; END IF;
    SELECT array_agg(DISTINCT x.unit_id) INTO r FROM p137_unom x
     WHERE x.dep = ANY (p_deps) AND pg_temp.proche(x.nom, n);
    IF cardinality(r) = 1 THEN RETURN r[1]; END IF;
    IF cardinality(r) > 1 THEN RETURN NULL; END IF;
    kn := array_to_string(pg_temp.k(n), ' ');
    IF length(kn) >= 8 THEN
        SELECT array_agg(DISTINCT x.unit_id) INTO r FROM p137_unom x
         WHERE x.dep = ANY (p_deps)
           AND array_to_string(pg_temp.k(x.nom), ' ') LIKE kn || '%';
        IF cardinality(r) = 1 THEN RETURN r[1]; END IF;
    END IF;
    RETURN NULL;
END $f$;

CREATE TEMP TABLE p137_pose (
    atom_id text, unit_id text, dep text, valid_from date, valid_to date,
    regle text, verdict120 text, n_actes int);
CREATE TEMP TABLE p137_juge (
    atom_id text, insee text, dep text, valid_from date, valid_to date,
    unit_g text, unit_d text, nom_g text, nom_d text, verdict120 text,
    pose boolean, regle text, motif text);

DO $$
DECLARE
    t record; e record;
    cur text; d0 date; u text; dd date;
    us text[]; fs date[]; ts date[];
    ok boolean; motif text; regle text; deps text[];
    i int;
BEGIN
    FOR t IN SELECT * FROM p120_trou ORDER BY atom_id, valid_from LOOP
        us := '{}'; fs := '{}'; ts := '{}';
        ok := true; motif := NULL; regle := NULL;
        cur := t.unit_g; d0 := t.valid_from;
        deps := ARRAY[t.dep, (SELECT trim(dep::text) FROM unit WHERE unit_id = t.unit_d AND niveau = 'canton')];

        IF t.verdict = 'pseudo_canton' THEN
            ok := false; motif := 'pseudo_canton';
        ELSIF t.fraction THEN
            IF t.unit_g <> t.unit_d THEN
                ok := false; motif := 'fraction_desaccord';
            ELSE
                regle := 'fraction_meme_canton';
            END IF;
        ELSE
            -- les actes lus qui nomment la commune dans le trou, dans l'ordre
            FOR e IN
                SELECT DISTINCT least(n.effet, t.valid_to) AS eff, n.canton
                  FROM p120_nom n
                 WHERE n.insee = t.insee AND n.effet > t.valid_from
                   AND (n.effet <= t.valid_to OR n.date_acte < t.valid_to)
                 ORDER BY 1, 2
            LOOP
                u := pg_temp.resout(e.canton, e.eff, t.unit_g, t.unit_d, t.nom_g, t.nom_d, deps);
                IF u IS NULL THEN
                    ok := false; motif := 'canton_nomme_introuvable : ' || e.canton; EXIT;
                END IF;
                IF u <> cur THEN
                    IF e.eff > d0 THEN
                        us := us || cur; fs := fs || d0; ts := ts || e.eff;
                    END IF;
                    d0 := e.eff; cur := u;
                END IF;
                regle := 'acte';
            END LOOP;
        END IF;

        IF ok AND cur <> t.unit_d THEN
            IF NOT EXISTS (SELECT 1 FROM membership m
                            WHERE m.unit_id = t.unit_d AND m.niveau = 'canton' AND m.atom_id <> t.atom_id
                              AND m.periode && daterange(d0, t.valid_to, '[)')) THEN
                regle := coalesce(regle || '+', '') || 'naissance';
            ELSE
                SELECT max(least(m.valid_to, t.valid_to)) INTO dd
                  FROM membership m
                 WHERE m.unit_id = cur AND m.niveau = 'canton' AND m.atom_id <> t.atom_id
                   AND m.periode && daterange(d0, t.valid_to, '[)');
                dd := coalesce(dd, d0);
                IF dd < t.valid_to THEN
                    IF dd > d0 THEN
                        us := us || cur; fs := fs || d0; ts := ts || dd;
                    END IF;
                    d0 := dd; cur := t.unit_d;
                    regle := coalesce(regle || '+', '') || 'disparition';
                ELSE
                    ok := false; motif := 'coexistent';
                END IF;
            END IF;
        END IF;

        -- garde d'identité : même code, autre nom, et personne aux deux bouts
        IF ok AND t.unit_g = t.unit_d AND NOT pg_temp.meme(t.nom_g, t.nom_d)
           AND NOT EXISTS (SELECT 1 FROM membership a JOIN membership b
                              ON b.atom_id = a.atom_id AND b.unit_id = a.unit_id AND b.niveau = 'canton'
                           WHERE a.unit_id = t.unit_g AND a.niveau = 'canton' AND a.atom_id <> t.atom_id
                             AND a.periode @> (t.valid_from - 1) AND b.periode @> t.valid_to) THEN
            ok := false; motif := 'identite_rompue';
        END IF;

        IF ok THEN
            IF t.valid_to > d0 THEN
                us := us || cur; fs := fs || d0; ts := ts || t.valid_to;
            END IF;
            regle := coalesce(regle, 'meme_canton');
            FOR i IN 1 .. coalesce(array_length(us, 1), 0) LOOP
                INSERT INTO p137_pose VALUES (t.atom_id, us[i], t.dep, fs[i], ts[i], regle, t.verdict,
                                              t.n_actes_bloquants);
            END LOOP;
        END IF;

        INSERT INTO p137_juge VALUES (t.atom_id, t.insee, t.dep, t.valid_from, t.valid_to,
                                      t.unit_g, t.unit_d, t.nom_g, t.nom_d, t.verdict, ok, regle, motif);
    END LOOP;
END $$;

\echo ''
\echo '-- 5. ce qui sera posé, par règle ; `actes_non_lus` : trous qui franchissent un acte'
\echo '   du département dont la composition n''est pas lue (le risque accepté)'
SELECT regle, count(DISTINCT (atom_id, valid_from)) AS lignes, count(DISTINCT atom_id) AS atomes,
       count(DISTINCT dep) AS deps,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees,
       count(*) FILTER (WHERE n_actes > 0) AS actes_non_lus
FROM   p137_pose GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\echo '-- 5 bis. ce qui reste, par motif (p137_reste)'
SELECT split_part(motif, ' :', 1) AS motif, count(*) AS trous, count(DISTINCT dep) AS deps,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p137_juge WHERE NOT pose GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\echo '-- 5 ter. témoins : Harly, Torvilliers, Portel (déjà posés par 136 : absents) ;'
\echo '   Marnaz, Montois-la-Montagne, Grabels, Bernin, Penchard, Crécy-la-Chapelle, Sainte-Jalle ;'
\echo '   Marçay, Sainte-Anne-sur-Brivet (alias d''OCR)'
SELECT j.insee, n.nom, j.valid_from, j.valid_to, j.nom_g, j.nom_d, j.verdict120, j.regle, j.motif,
       (SELECT string_agg(p.unit_id || ' ' || p.valid_from || '→' || p.valid_to, ', ' ORDER BY p.valid_from)
          FROM p137_pose p WHERE p.atom_id = j.atom_id AND p.valid_from >= j.valid_from
           AND p.valid_to <= j.valid_to) AS pose
FROM   p137_juge j LEFT JOIN noms_geofla n ON n.insee = j.insee
WHERE  j.insee IN ('02371', '10381', '11295', '74169', '57481', '34116', '38039', '77358', '77125', '26306',
                   '37144', '44152')
ORDER  BY 1, 3;

-- ---------------------------------------------------------------------------
-- 6. Garde-fous — avant d'écrire
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM p137_pose WHERE valid_from >= valid_to;
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % segment(s) vide(s) (p. ex. %).', n, ex; END IF;
    SELECT count(*), min(a.atom_id) INTO n, ex FROM p137_pose a JOIN p137_pose b
        ON b.atom_id = a.atom_id AND (b.valid_from, b.unit_id) <> (a.valid_from, a.unit_id)
       AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % segment(s) qui se chevauchent (p. ex. %).', n, ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM p137_pose p
     WHERE EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % ligne(s) sur une période occupée (p. ex. %).', n, ex; END IF;
    SELECT count(*) INTO n FROM p137_pose WHERE valid_from < '1941-01-01'::date OR valid_to > '1999-01-01'::date;
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % ligne(s) hors de [1941, 1999].', n; END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 7. L'écriture des cantons
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p137_ins (membership_id bigint, atom_id text, unit_id text, niveau text,
                            valid_from date, regle text, verdict120 text, n_actes int);
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p137_pose
    RETURNING membership_id, atom_id, unit_id, valid_from
)
INSERT INTO p137_ins
SELECT i.membership_id, i.atom_id, i.unit_id, 'canton', i.valid_from, p.regle, p.verdict120, p.n_actes
FROM   ins i JOIN p137_pose p ON p.atom_id = i.atom_id AND p.valid_from = i.valid_from;

-- ---------------------------------------------------------------------------
-- 7 bis. Les MUETS : communes qu'ANR dessine et que la base ne rattache à rien
-- ---------------------------------------------------------------------------
-- Ajouté le 27 octobre 2026, après Missy-aux-Bois. Depuis le bloc « LES
-- MUETS » de `84`, une telle commune reste blanche sur la carte au lieu d'être
-- donnée au voisin ; `sql/diag/diag_communes_muettes.sql` en fait la liste.
-- Deux familles s'y corrigent par règle, sans lecture :
--   * `muet_meme_commune` — DEUX ATOMES POUR UNE COMMUNE. La base rattache le
--     code INSEE à l'un (Vauclerc, absorbé en 1923 par Bouconville) et laisse
--     l'autre (Bouconville même) sans rien depuis 1941. Le muet reçoit, sur
--     son trou, les rattachements de l'UNIQUE autre atome du même code qui en a ;
--   * `muet_jusqu_a_fusion` — LA COMMUNE ABSORBÉE. Son canton s'arrête au jalon
--     (1955) ou au premier acte (1973-09-23) alors qu'ANR la dessine jusqu'à sa
--     fusion (Castillon, noyée en 1948 ; les fusions de 1973-1974) : elle garde
--     son dernier canton jusqu'à la fin de son polygone, si rien ne la rattache
--     ensuite. Sa circonscription suit au § 8.
-- Le reste est fait de vrais trous, déjà comptés plus haut (`p137_reste`).
CREATE TEMP TABLE p137_mgap AS
WITH vie AS (SELECT atom_id,
                    range_agg(periode) * datemultirange(daterange('1941-01-01', '2013-01-01')) AS mr,
                    least(max(upper(periode)), DATE '2013-01-01') AS fin
               FROM atom_geom_anr GROUP BY 1),
rat AS (SELECT split_part(atom_id, '#', 1) AS mere, range_agg(periode) AS mr FROM membership GROUP BY 1)
SELECT v.atom_id, a.insee_geofla, v.fin, unnest(v.mr - coalesce(r.mr, '{}'::datemultirange)) AS p
FROM   vie v JOIN atom a USING (atom_id) LEFT JOIN rat r ON r.mere = v.atom_id
WHERE  NOT a.fraction AND v.atom_id NOT LIKE '%#%';

CREATE TEMP TABLE p137_mpose (atom_id text, unit_id text, niveau text, valid_from date, valid_to date, regle text);

INSERT INTO p137_mpose
SELECT g.atom_id, m.unit_id, m.niveau,
       greatest(lower(g.p), m.valid_from), least(upper(g.p), m.valid_to), 'muet_meme_commune'
FROM   p137_mgap g
JOIN   LATERAL (
        SELECT min(o.atom_id) AS autre FROM atom o
         WHERE o.insee_geofla = g.insee_geofla AND o.atom_id <> g.atom_id
           AND NOT o.fraction AND o.atom_id NOT LIKE '%#%'
           AND EXISTS (SELECT 1 FROM membership x WHERE x.atom_id = o.atom_id AND x.periode && g.p)
        HAVING count(*) = 1) y ON true
JOIN   membership m ON m.atom_id = y.autre AND m.periode && g.p;

INSERT INTO p137_mpose
SELECT g.atom_id, m.unit_id, 'canton', lower(g.p), upper(g.p), 'muet_jusqu_a_fusion'
FROM   p137_mgap g
JOIN   membership m ON m.atom_id = g.atom_id AND m.niveau = 'canton' AND m.valid_to = lower(g.p)
WHERE  upper(g.p) = g.fin
  AND  NOT EXISTS (SELECT 1 FROM p137_mpose x WHERE x.atom_id = g.atom_id);

-- Ajouté le 28 octobre 2026, après Bouconville-Vauclair (02), sans canton de
-- 1941 à 1968 et à Craonne des deux côtés :
--   * `muet_meme_canton_autour` — même canton juste avant et juste après le
--     trou, trou ouvert avant les actes de 1973 (les jalons de 1941, 1954,
--     1968 ne la lisaient pas) : elle n'a pas bougé. Les trous qu'un acte
--     relu contredit (`p137_juge` non posé, le futur `p137_reste`) n'y
--     entrent pas ;
--   * `muet_absorbe` — avant 1941 : une commune absorbée dont le canton
--     s'arrête à la fusion et qu'ANR dessine encore au plus trois ans (Vauclerc,
--     fusionnée en 1921 avec Bouconville, dessinée jusqu'en 1923) reçoit les
--     rattachements de la commune qui la recouvre ensuite. Les trous plus longs
--     d'avant 1941 sont l'Alsace-Moselle allemande et la banlieue de Paris
--     d'avant 1860 : ils ne sont pas des oublis.
WITH can AS (SELECT atom_id, unit_id, valid_from, valid_to FROM membership WHERE niveau = 'canton'
             UNION ALL
             SELECT atom_id, unit_id, valid_from, valid_to FROM p137_mpose WHERE niveau = 'canton'),
reste AS (SELECT g.atom_id,
                 unnest(datemultirange(g.p) - coalesce((SELECT range_agg(daterange(x.valid_from, x.valid_to))
                                                         FROM p137_mpose x WHERE x.atom_id = g.atom_id),
                                                        '{}'::datemultirange)) AS p
            FROM p137_mgap g)
INSERT INTO p137_mpose
SELECT g.atom_id, av.unit_id, 'canton', lower(g.p), upper(g.p), 'muet_meme_canton_autour'
FROM   reste g
JOIN   can av ON av.atom_id = g.atom_id AND av.valid_to = lower(g.p)
JOIN   can ap ON ap.atom_id = g.atom_id AND ap.valid_from = upper(g.p)
WHERE  ap.unit_id = av.unit_id AND lower(g.p) < DATE '1973-09-23'
  AND  NOT EXISTS (SELECT 1 FROM p137_juge r WHERE r.atom_id = g.atom_id AND NOT r.pose
                     AND daterange(r.valid_from, r.valid_to) && g.p);

WITH vie AS (SELECT atom_id, range_agg(periode) * datemultirange(daterange('1815-01-01', '1941-01-01')) AS mr,
                    max(upper(periode)) AS fin
               FROM atom_geom_anr GROUP BY 1),
rat AS (SELECT split_part(atom_id, '#', 1) AS mere, range_agg(periode) AS mr FROM membership GROUP BY 1),
trou AS (SELECT v.atom_id, v.fin, unnest(v.mr - coalesce(r.mr, '{}'::datemultirange)) AS p
           FROM vie v JOIN atom a USING (atom_id) LEFT JOIN rat r ON r.mere = v.atom_id
          WHERE NOT a.fraction AND v.atom_id NOT LIKE '%#%'),
absorbe AS (
    SELECT t.atom_id, t.p,
           (SELECT o.atom_id FROM atom_geom_anr s, atom_geom_anr o
             WHERE s.atom_id = t.atom_id AND upper(s.periode) = t.fin
               AND o.atom_id <> t.atom_id AND o.atom_id NOT LIKE '%#%' AND o.periode @> t.fin
               AND o.geom && s.geom
             ORDER BY ST_Area(ST_Intersection(o.geom, s.geom)) DESC LIMIT 1) AS hote
    FROM trou t
    WHERE upper(t.p) = t.fin AND upper(t.p) - lower(t.p) <= 3 * 366
      AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = 'canton'
                     AND m.valid_to = lower(t.p)))
INSERT INTO p137_mpose
SELECT b.atom_id, m.unit_id, m.niveau,
       greatest(lower(b.p), m.valid_from), least(upper(b.p), m.valid_to), 'muet_absorbe'
FROM   absorbe b JOIN membership m ON m.atom_id = b.hote AND m.periode && b.p;

\echo ''
\echo '-- 7 bis. les muets réglés par règle'
SELECT regle, niveau, count(*) AS lignes, count(DISTINCT atom_id) AS atomes,
       round(sum((valid_to - valid_from) / 365.25)) AS atome_annees
FROM   p137_mpose GROUP BY 1, 2 ORDER BY 1, 2;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p137_mpose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from
)
INSERT INTO p137_ins
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau, i.valid_from, p.regle, NULL, NULL
FROM   ins i JOIN p137_mpose p ON p.atom_id = i.atom_id AND p.niveau = i.niveau
                             AND p.valid_from = i.valid_from;

-- ---------------------------------------------------------------------------
-- 8. Les circonscriptions : tout atome à canton sans circonscription,
--    [1945-01-01, 1958-01-01) et [1958-01-01, 1986-11-24)
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE p137_cgap AS
WITH w(wn, w) AS (VALUES ('1945', daterange('1945-01-01', '1958-01-01')),
                         ('1958', daterange('1958-01-01', '1986-11-24'))),
circ AS (SELECT atom_id, range_agg(periode) AS mr FROM membership WHERE niveau = 'circo' GROUP BY 1),
can AS (SELECT m.atom_id, m.unit_id, m.periode * w.w AS p, w.wn
          FROM membership m JOIN w ON m.periode && w.w WHERE m.niveau = 'canton')
SELECT c.atom_id, c.unit_id AS canton, c.wn,
       unnest(datemultirange(c.p) - coalesce(ci.mr, '{}'::datemultirange)) AS p
FROM   can c LEFT JOIN circ ci USING (atom_id);
DELETE FROM p137_cgap WHERE isempty(p);
CREATE INDEX ON p137_cgap (atom_id);

-- Les paires (canton, circonscription) atome par atome, une fois : la
-- jointure latérale directe sur `membership` prenait plus de dix minutes.
CREATE TEMP TABLE p137_cc AS
SELECT o.unit_id AS canton, o.atom_id, c.unit_id AS circo, o.periode * c.periode AS r
FROM   membership o
JOIN   membership c ON c.atom_id = o.atom_id AND c.niveau = 'circo' AND c.periode && o.periode
WHERE  o.niveau = 'canton' AND o.periode && daterange('1945-01-01', '1986-11-24');
CREATE INDEX ON p137_cc (canton);

-- 1958-1986, D'ABORD L'ATLAS, DANS LES DÉPARTEMENTS QUE `113` N'A PAS POSÉS.
-- `113` ne pose un département que si TOUS ses cantons sont lus et qu'aucun
-- n'est divisé (`circo/composition_1958_etat.csv`, `posable`) : un seul canton
-- coupé (Vimy, Houdain) ou manquant (Douai-Nord) laissait le Nord, le
-- Pas-de-Calais, la Gironde… entièrement blancs de 1958 à 1986. Ici, dans
-- ces divisions-là seulement, chaque canton que l'atlas range dans UNE
-- circonscription la donne à ses atomes (règle de `113` : le canton du jour
-- de référence, sinon celui du trou). Les cantons divisés et les cantons
-- absents de la lecture restent blancs. Les unités `<dep>-NN@<depuis>` sont
-- créées ici, tracées (`unit`, `version`).
CREATE TEMP TABLE p137_comp (
    dep text, departement text, depuis int, jusqu int, reference date,
    circonscription text, canton_atlas text, canton_id text, canton_base text, note text);
\copy p137_comp FROM 'circo/composition_1958_1986.csv' WITH (FORMAT csv, HEADER true)
CREATE TEMP TABLE p137_etat (
    dep text, departement text, depuis int, jusqu int, circos int,
    cantons_base int, posable text, raison text, atlas_sans_unite text);
\copy p137_etat FROM 'circo/composition_1958_etat.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE p137_div AS
SELECT DISTINCT c.dep, c.departement, c.depuis, c.reference, c.canton_id,
       daterange(make_date(c.depuis, 1, 1),
                 CASE WHEN c.jusqu = 1986 THEN DATE '1986-11-24' ELSE make_date(c.jusqu, 1, 1) END) AS fen,
       c.dep || '-' || lpad(c.circonscription, 2, '0') || '@' || c.depuis AS circo,
       c.departement || ' ' || c.circonscription
           || CASE WHEN c.circonscription = '1' THEN 're' ELSE 'e' END || ' circonscription' AS nom
FROM   p137_comp c
JOIN   p137_etat e ON e.dep = c.dep AND e.depuis = c.depuis AND e.posable = 'non'
WHERE  c.canton_id <> ''
  AND  NOT EXISTS (SELECT 1 FROM p137_comp x
                    WHERE x.dep = c.dep AND x.depuis = c.depuis AND x.canton_id = c.canton_id
                      AND x.circonscription <> c.circonscription);

CREATE TEMP TABLE p137_cpose (atom_id text, p daterange, wn text, circo text, regle text);

-- Le département de chaque unité, la Corse ramenée à 20 : les trois règles
-- ne prennent que dans celui du canton du trou (garde de `113`).
CREATE TEMP TABLE p137_udep AS
SELECT unit_id, CASE WHEN dep::text IN ('2A', '2B') THEN '20' ELSE dep::text END AS dep
FROM   unit;
CREATE INDEX ON p137_udep (unit_id);

INSERT INTO p137_cpose
SELECT DISTINCT ON (g.atom_id, g.p, d.fen) g.atom_id, g.p * d.fen, g.wn, d.circo, 'circo_atlas_partiel'
FROM   p137_cgap g
JOIN   p137_udep ug ON ug.unit_id = g.canton
LEFT JOIN membership r0 ON r0.atom_id = g.atom_id AND r0.niveau = 'canton'
                       AND r0.periode @> DATE '1958-12-01'
                       AND EXISTS (SELECT 1 FROM p137_udep ur WHERE ur.unit_id = r0.unit_id AND ur.dep = ug.dep)
JOIN   p137_div d ON d.canton_id = coalesce(r0.unit_id, g.canton) AND d.fen && g.p
                 AND CASE WHEN d.dep IN ('2A', '2B') THEN '20' ELSE d.dep END = ug.dep
WHERE  g.wn = '1958'
ORDER  BY g.atom_id, g.p, d.fen;
DELETE FROM p137_cpose WHERE isempty(p);

CREATE TEMP TABLE p137_unit_neuve AS
SELECT DISTINCT d.circo AS unit_id, d.dep, d.depuis, d.nom, d.fen
FROM   p137_div d
WHERE  d.circo IN (SELECT circo FROM p137_cpose)
  AND  NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = d.circo);

INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', depuis, nom, false
FROM   p137_unit_neuve;
INSERT INTO p137_trace (quoi, cle) SELECT 'unit', unit_id FROM p137_unit_neuve;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, lower(fen), upper(fen) FROM p137_unit_neuve
    RETURNING unit_version_id)
INSERT INTO p137_trace (quoi, cle) SELECT 'version', unit_version_id::text FROM ins;

-- 1958-1986, règle de `113` : le canton du 1er décembre 1958, s'il n'a
-- qu'une circonscription à cette date
CREATE TEMP TABLE p137_ref AS
SELECT canton, min(circo) AS circo
FROM   p137_cc WHERE r @> DATE '1958-12-01'
GROUP  BY 1 HAVING count(DISTINCT circo) = 1;

INSERT INTO p137_cpose
SELECT g.atom_id, g.p, g.wn, f.circo, 'circo_canton_1958'
FROM   p137_cgap g
JOIN   membership r0 ON r0.atom_id = g.atom_id AND r0.niveau = 'canton' AND r0.periode @> DATE '1958-12-01'
JOIN   p137_ref f ON f.canton = r0.unit_id
JOIN   p137_udep ug ON ug.unit_id = g.canton
JOIN   p137_udep ur ON ur.unit_id = r0.unit_id AND ur.dep = ug.dep
WHERE  g.wn = '1958'
  AND  NOT EXISTS (SELECT 1 FROM p137_cpose x WHERE x.atom_id = g.atom_id AND x.p && g.p);

-- sinon : les autres atomes du canton, pendant le trou
INSERT INTO p137_cpose
SELECT g.atom_id, g.p, g.wn, r.circo, 'circo_meme_canton'
FROM   p137_cgap g
CROSS JOIN LATERAL (
    SELECT min(c.circo) AS circo FROM p137_cc c
      JOIN p137_udep ux ON ux.unit_id = c.circo
      JOIN p137_udep ug ON ug.unit_id = g.canton AND ug.dep = ux.dep
     WHERE c.canton = g.canton AND c.atom_id <> g.atom_id AND c.r && g.p
    HAVING count(DISTINCT c.circo) = 1) r
WHERE  NOT EXISTS (SELECT 1 FROM p137_cpose x WHERE x.atom_id = g.atom_id AND x.p && g.p);

-- bornée à la vie de l'unité (la Corse de 1958 s'arrête en 1978)
UPDATE p137_cpose x SET p = x.p * v.vie
FROM  (SELECT unit_id, daterange(min(valid_from), max(valid_to)) AS vie
         FROM membership WHERE niveau = 'circo' GROUP BY 1) v
WHERE v.unit_id = x.circo AND x.regle <> 'circo_atlas_partiel';
DELETE FROM p137_cpose WHERE isempty(p);

\echo ''
\echo '-- 8. circonscriptions : trous trouvés, posés par règle, restants'
SELECT g.wn AS fenetre, count(*) AS trous,
       count(*) FILTER (WHERE x.regle = 'circo_atlas_partiel') AS atlas_partiel,
       count(*) FILTER (WHERE x.regle = 'circo_canton_1958') AS canton_1958,
       count(*) FILTER (WHERE x.regle = 'circo_meme_canton') AS meme_canton,
       count(*) FILTER (WHERE x.atom_id IS NULL) AS restent,
       round(sum(upper(g.p) - lower(g.p)) FILTER (WHERE x.atom_id IS NULL) / 365.25) AS atome_annees_restantes
FROM   p137_cgap g LEFT JOIN p137_cpose x ON x.atom_id = g.atom_id AND lower(x.p) >= lower(g.p)
                                         AND upper(x.p) <= upper(g.p)
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '-- 8 bis. circonscriptions restantes, par département (cantons partagés, départements sans 1958)'
SELECT u.dep, count(*) AS trous, round(sum(upper(g.p) - lower(g.p)) / 365.25) AS atome_annees
FROM   p137_cgap g JOIN unit u ON u.unit_id = g.canton
WHERE  NOT EXISTS (SELECT 1 FROM p137_cpose x WHERE x.atom_id = g.atom_id AND x.p && g.p)
GROUP  BY 1 ORDER BY 3 DESC LIMIT 25;

DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(x.atom_id) INTO n, ex FROM p137_cpose x
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = x.atom_id AND m.niveau = 'circo'
                      AND m.periode && x.p);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % circonscription(s) sur une période occupée (p. ex. %).', n, ex; END IF;
END $$;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(p), upper(p) FROM p137_cpose
    RETURNING membership_id, atom_id, unit_id, valid_from
)
INSERT INTO p137_ins
SELECT i.membership_id, i.atom_id, i.unit_id, 'circo', i.valid_from, x.regle, NULL, NULL
FROM   ins i JOIN p137_cpose x ON x.atom_id = i.atom_id AND lower(x.p) = i.valid_from;

INSERT INTO p137_trace (quoi, cle) SELECT 'membership', membership_id::text FROM p137_ins;

DROP TABLE IF EXISTS p137_qualite;
CREATE TABLE p137_qualite AS SELECT * FROM p137_ins;

DROP TABLE IF EXISTS p137_reste;
CREATE TABLE p137_reste AS
SELECT j.*, n.nom AS commune
FROM   p137_juge j LEFT JOIN noms_geofla n ON n.insee = j.insee
WHERE  NOT j.pose;

\echo ''
\echo '-- 9. témoins après'
SELECT d AS date,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'canton' AND m.periode @> d) AS cantons,
       (SELECT count(*) FROM membership m WHERE m.niveau = 'circo'  AND m.periode @> d) AS circos
FROM   unnest(ARRAY['1950-06-01','1960-06-01','1968-06-01','1975-06-01','1980-06-01','1990-06-01']::date[]) d;

\if :poser
\echo '== POSÉ (COMMIT). Défaire : supprimer les lignes de p137_trace (le § 1 le fait au rejeu).'
COMMIT;
\else
\echo '== ESSAI : rien n''est écrit (ROLLBACK). Pour poser : -v poser=on'
ROLLBACK;
\endif
-- fin du § 137
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 157 — ancien 157_trous_c54_1955_1968.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e157
-- ============================================================================
-- histgis — trous_reports.sql § 157 : les communes que la passe du
--           recensement de 1954 a laissées sans canton (1955-1968), et leur
--           circonscription de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=157 -f sql/trous_reports.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=157 -f sql/trous_reports.sql
--   psql -d histgis -1 -v defaire=1 -v etape=157 -f sql/trous_reports.sql
--
-- LE CONSTAT (29 novembre 2026). Liévin, Forbach (corrigés par `152`, `155`)
-- n'étaient pas seuls : environ 75 atomes ont un canton jusqu'au 1955-01-01
-- (version du recensement de 1954) et plus rien jusqu'au premier canton
-- suivant de leur commune (1968 ou 1973) — Belfort, Dole, Trélazé, Jeumont,
-- Villeneuve-d'Ascq, la banlieue de Caen et de Chalon-sur-Saône, des
-- villages corses... La passe `c54` ne les avait pas rattachés.
--
-- DEUX GESTES.
-- 1. Le CANTON, seulement quand il est sûr : l'atome reprend le canton qu'il
--    avait au 1954-12-31 jusqu'au premier canton de sa commune, si ce canton
--    est encore celui de la commune (ou l'un des siens) à cette date : Belfort,
--    Dole, Feytiat, la commune 55138. Les autres ont changé de canton entre
--    1955 et 1973 à une date que la base ne dit pas : leur canton reste vide.
-- 2. La CIRCONSCRIPTION de 1958 (règle de `113` : celle du canton du
--    1958-12-01), posée sur l'atome sur [1958-01-01, premier canton de la
--    commune), là où il n'en a pas : celle du canton de 1954, si les atomes
--    de ce canton au 1958-12-01 n'en portent qu'une (un canton divisé par
--    l'ordonnance ne donne rien). Hypothèse : aucun de ces atomes n'a changé
--    de canton entre le 1955-01-01 et le 1958-12-01. Belfort-ville, dans un
--    canton divisé, est nommée à part (1re). (Saint-Genest-Lerpt, sorti
--    de 4204 le 1960-07-23, est dans ce cas sûr).
-- La suite (après le premier canton) est laissée à `159`.
--
-- Réversible : `p157_trace`. Rejouable. Après `156`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p157_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p157_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p157_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p157_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- les trous : fin de canton entre 1955 et 1968 sans suite sur l'atome ni
-- sur aucun atome de la commune, jusqu'au premier canton de la commune
DROP TABLE IF EXISTS t157_trou;
CREATE TEMP TABLE t157_trou AS
WITH fin AS (
    SELECT m.atom_id, a.insee_geofla AS insee, m.unit_id, m.valid_to AS e
    FROM   membership m JOIN atom a USING (atom_id)
    WHERE  m.niveau = 'canton' AND m.valid_to >= DATE '1955-01-01' AND m.valid_to < DATE '1968-01-01'
      AND  NOT EXISTS (SELECT 1 FROM membership s JOIN atom b USING (atom_id)
                        WHERE b.insee_geofla = a.insee_geofla AND s.niveau = 'canton'
                          AND s.periode @> m.valid_to)
)
SELECT f.*, s.f2,
       (SELECT array_agg(DISTINCT x.unit_id) FROM membership x JOIN atom b USING (atom_id)
         WHERE b.insee_geofla = f.insee AND x.niveau = 'canton' AND x.periode @> s.f2) AS apres
FROM   fin f
CROSS  JOIN LATERAL (SELECT min(s.valid_from) AS f2 FROM membership s JOIN atom b USING (atom_id)
                      WHERE b.insee_geofla = f.insee AND s.niveau = 'canton' AND s.valid_from > f.e) s
WHERE  s.f2 IS NOT NULL AND s.f2 <= DATE '1975-01-01';

-- 1. canton sûr
DROP TABLE IF EXISTS t157_canton;
CREATE TEMP TABLE t157_canton AS
SELECT atom_id, insee, unit_id, daterange(e, f2) AS periode FROM t157_trou
WHERE  unit_id = ANY (apres)
  AND  insee <> '69266';   -- Villeurbanne : coupée en 1964 (6933, 6934), l'atome entier ne suit pas

-- circonscription de 1958 du canton de 1954 (unique au 1958-12-01)
DROP TABLE IF EXISTS t157_circo_canton;
CREATE TEMP TABLE t157_circo_canton AS
SELECT m.unit_id AS canton, (array_agg(DISTINCT c.unit_id))[1] AS circo, count(DISTINCT c.unit_id) AS n
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> DATE '1960-01-01'
JOIN   unit u ON u.unit_id = c.unit_id AND u.segment_depuis BETWEEN 1958 AND 1985
WHERE  m.niveau = 'canton' AND m.periode @> DATE '1958-12-01'
  AND  m.unit_id IN (SELECT unit_id FROM t157_trou)
GROUP  BY 1;

-- canton divisé par l'ordonnance, commune nommée : Belfort-ville en 1re
-- (« Belfort, moins les communes de Bavilliers, Cravanche, Essert, Salbert »)
DROP TABLE IF EXISTS t157_force;
CREATE TEMP TABLE t157_force (insee text, circo text);
INSERT INTO t157_force VALUES ('90010', '90-01@1958');

-- 2. circonscription hors vie cantonale
DROP TABLE IF EXISTS t157_circo;
CREATE TEMP TABLE t157_circo AS
SELECT t.atom_id, t.insee, coalesce(f.circo, k.circo) AS circo, r AS periode
FROM   t157_trou t
LEFT   JOIN t157_force f ON f.insee = t.insee
JOIN   t157_circo_canton k ON k.canton = t.unit_id AND (k.n = 1 OR f.circo IS NOT NULL)
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = coalesce(f.circo, k.circo),
       unnest( datemultirange(daterange(greatest(t.e, DATE '1958-01-01'), t.f2)) * v.v
             - coalesce((SELECT range_agg(c.periode) FROM membership c
                          WHERE c.atom_id = t.atom_id AND c.niveau = 'circo'), '{}'::datemultirange) ) r;

\echo '=== Trous trouvés, et ce qui en sera fait'
SELECT t.insee, n.nom, t.atom_id, t.unit_id AS canton_1954, t.e, t.f2, t.apres,
       (SELECT 'canton' FROM t157_canton c WHERE c.atom_id = t.atom_id) AS canton_pose,
       (SELECT string_agg(DISTINCT c.circo, ',') FROM t157_circo c WHERE c.atom_id = t.atom_id) AS circo_posee
FROM   t157_trou t LEFT JOIN noms_geofla n ON n.insee = t.insee ORDER BY 1;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM (SELECT atom_id FROM t157_canton GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION 'DEUX CANTONS POUR UN ATOME : %', ex; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t157_canton
    RETURNING membership_id)
INSERT INTO p157_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t157_circo
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p157_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p157_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 157
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 166 — ancien 166_ardennes_trous_1941.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e166
-- ============================================================================
-- histgis — trous_reports.sql § 166 : Charleville, Saint-Aignan et
--           Bosseval sans canton après 1941 (Ardennes)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=166 -f sql/trous_reports.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=166 -f sql/trous_reports.sql
--   psql -d histgis -1 -v defaire=1 -v etape=166 -f sql/trous_reports.sql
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
-- fin du § 166
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 215 — les circonscriptions des trous
-- ════════════════════════════════════════════════════════════════════════════
\if :_e215
-- ============================================================================
-- histgis — trous_reports.sql § 215 : les circonscriptions des trous —
--           liste du département, ou circonscription unanime du canton
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=215 -f sql/trous_reports.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=215 -f sql/trous_reports.sql
--   psql -d histgis -1 -v defaire=1 -v etape=215 -f sql/trous_reports.sql
--   DERNIÈRE ÉTAPE MÉTROPOLITAINE, après `212` : elle lit les circonscriptions
--   que toutes les autres ont posées.
--
-- Écrit le 20 décembre 2026. LA CIBLE : les trous INTÉRIEURS de circonscription
-- d'une commune-mère vivante (polygone ANR) — ni elle ni aucune de ses
-- fractions n'a de circonscription, entre deux périodes qui en ont. Sont hors
-- cible : 1941-1944 (aucune circonscription n'existe, `ABSENCES_CIRCO` de
-- `export_web.py`), l'Alsace-Moselle de 1871 à 1918, et les communes dont une
-- fraction porte un rattachement pendant le trou (villes partagées : leur
-- circonscription se décide par la découpe, décision d'Adrien du 30 novembre).
-- Mesure du 20 décembre, avant `214` : 198 trous sur 177 communes, dont 189
-- sans canton non plus — ce sont les mêmes communes muettes que `214` et les
-- passes de canton comblent ; ce passage leur donne ensuite leur député.
--
-- LES QUATRE RÈGLES, dans cet ordre, morceau par morceau (le trou est coupé à chaque date où
-- un rattachement de la base, canton ou circonscription, commence ou finit) :
--   1. AVANT le 1986-11-24, la commune a un canton : les AUTRES communes de
--      ce canton portent, au premier jour ET au dernier jour du morceau, une
--      seule et même circonscription → on la pose. C'est la composition par
--      cantons des lois électorales, pas un voisinage ; ce que `211` et `213`
--      font déjà. Pas après 1986 : la loi 86-1197 et l'ordonnance 2009-935
--      partagent des cantons entre circonscriptions, et l'unanimité des
--      voisines ne dit plus rien de la commune qui manque (Cappelle-la-Grande,
--      canton 5926 avec une fraction de Dunkerque : RESTE § 0 bis, Gaudillère) ;
--   2. la commune n'a pas de canton et le morceau tombe dans un scrutin de
--      liste départementale (1848-1852, 1870-1876, 1885-1889, 1919-1928,
--      1945-1958) : si toutes les communes du département portent la même
--      liste (département non divisé), on la pose. Le département est celui
--      du canton le plus proche de la commune, avant ou après le trou ;
--   3. (ajoutée le 20 décembre au soir) même cas dans un département DIVISÉ
--      (1945-1958 : Nord en trois, Pas-de-Calais, Seine-Inférieure…, `212`) :
--      le canton d'avant le trou et celui d'après ont, au premier et au
--      dernier jour du morceau, toutes leurs autres communes sur une seule et
--      même liste → on la pose. Le Quesnoy-Est et -Ouest, Maubeuge-Nord et
--      -Sud, tous de la 3e liste du Nord : Bry, Eth, Villereau, Villers-Pol,
--      Wargnies-le-Grand et -le-Petit, Jeumont, 1945-1954 (que `216` a
--      depuis posées dans leur canton : la règle 1 les prend ; la 3 reste
--      pour les cas sans canton) ;
--   4. (ajoutée le 20 décembre, matin) la circonscription que la commune
--      garde : (a) celle des deux bords du trou quand c'est la même ; (b)
--      dans le régime de 1958, celle du bord gauche, si c'est une
--      circonscription de 1958 : le tableau de l'ordonnance 58-945 définit les
--      circonscriptions par les cantons de 1958, et la base garde la leur aux
--      communes que les décrets de 1973 à 1985 changent de canton
--      (Cesson-Sévigné, Thorigné, Guipavas, Le Relecq). Rennes, Brest,
--      Maxéville, Kolbsheim 1973-1974, et des villes sans canton aux deux
--      bords égaux (Anglet, Vaivre) ; (c) dans le régime de 1958, quand rien
--      n'est à gauche, celle que toute la commune porte au bord droit, si
--      c'est une circonscription de 1958 (Pau, Amiens 1958-1968). La règle 4
--      prime la règle 1 dans le régime de 1958 (Bohars, Gouesnou : 29-02).
-- LES FRACTIONS (§ 4 quater) : la part de leur canton qu'aucune
-- circonscription ne couvre, ni la leur ni celle de la commune entière,
-- coupée aux régimes (1945, 1958, 1986-11-24) ; mêmes règles, la 4 sur
-- leurs propres bords, puis la 2, puis la 1 (cantons de la fraction).
-- LES TEXTES (§ 4 quinquies) : ce qu'une loi place là où aucune règle ne
-- décide. Cappelle-la-Grande et Saint-Pol-sur-Mer, 1986, 12e du Nord.
-- Sinon rien. Ne pose que dans le vide.
--
-- Réversible, rejouable : `p215_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p215_trace (
    quoi text NOT NULL,            -- membership
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p215_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p215_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

SET work_mem = '512MB';

-- § 1. Les trous --------------------------------------------------------------
DROP TABLE IF EXISTS t215_cov;
CREATE TEMP TABLE t215_cov AS
SELECT split_part(atom_id, '#', 1) AS mere, niveau, range_agg(periode) AS mr
  FROM membership GROUP BY 1, 2;
CREATE INDEX ON t215_cov (mere, niveau);

DROP TABLE IF EXISTS t215_vie;
CREATE TEMP TABLE t215_vie AS
SELECT split_part(atom_id, '#', 1) AS mere, range_agg(periode) AS mr
  FROM atom_geom_anr GROUP BY 1;
CREATE INDEX ON t215_vie (mere);

DROP TABLE IF EXISTS t215_am;
CREATE TEMP TABLE t215_am AS
SELECT DISTINCT split_part(m.atom_id, '#', 1) AS mere
  FROM membership m JOIN unit u USING (unit_id, niveau)
 WHERE trim(u.dep::text) IN ('57', '67', '68');
CREATE INDEX ON t215_am (mere);

DROP TABLE IF EXISTS t215_trou;
CREATE TEMP TABLE t215_trou AS
SELECT c.mere, g AS p
  FROM t215_cov c
  JOIN t215_vie v ON v.mere = c.mere
  JOIN atom a ON a.atom_id = c.mere AND NOT a.fraction
  LEFT JOIN t215_am am ON am.mere = c.mere,
       unnest((datemultirange(daterange(lower(c.mr), upper(c.mr))) - c.mr) * v.mr
              - '{[1941-01-01,1945-01-01)}'::datemultirange
              - CASE WHEN am.mere IS NOT NULL THEN '{[1871-01-01,1919-01-01)}'::datemultirange
                     ELSE '{}'::datemultirange END) g
 WHERE c.niveau = 'circo';

-- villes partagées : une fraction a un rattachement pendant le trou
-- (20 décembre, matin) on ne retire que la PÉRIODE où une fraction a un
-- rattachement, pas le trou entier : Castelsarrasin, sans circonscription de
-- 1958 à 1986, n'a de fractions qu'à partir de 1973 ; 1958-1973 est un trou
-- de commune entière. Les fractions sont prises au § 4 quater.
CREATE TEMP TABLE t215_trou2 AS
SELECT t.mere, g AS p
  FROM t215_trou t
  LEFT JOIN LATERAL (SELECT range_agg(m.periode) AS fr FROM membership m
                      WHERE m.atom_id LIKE t.mere || '#%' AND m.periode && t.p) f ON true,
       unnest(datemultirange(t.p) - coalesce(f.fr, '{}'::datemultirange)) g;
DROP TABLE t215_trou;
ALTER TABLE t215_trou2 RENAME TO t215_trou;

\echo '=== Trous de circonscription visés'
SELECT count(*) AS trous, count(DISTINCT mere) AS communes,
       round(sum(upper(p) - lower(p)) / 365.25) AS annees_commune
  FROM t215_trou;

-- § 2. Les morceaux -----------------------------------------------------------
DROP TABLE IF EXISTS t215_dates;
CREATE TEMP TABLE t215_dates AS
SELECT DISTINCT d FROM (
    SELECT valid_from AS d FROM membership
    UNION SELECT valid_to FROM membership) x;
CREATE INDEX ON t215_dates (d);

DROP TABLE IF EXISTS t215_morceau;
CREATE TEMP TABLE t215_morceau AS
WITH bornes AS (
    SELECT t.mere, t.p, lower(t.p) AS d FROM t215_trou t
    UNION SELECT t.mere, t.p, upper(t.p) FROM t215_trou t
    UNION SELECT t.mere, t.p, x.d FROM t215_trou t JOIN t215_dates x ON t.p @> x.d
    UNION SELECT t.mere, t.p, b.d
            FROM t215_trou t
            JOIN membership m ON m.atom_id = t.mere AND m.niveau = 'canton' AND m.periode && t.p
           CROSS JOIN LATERAL (VALUES (lower(m.periode)), (upper(m.periode))) b(d)
           WHERE t.p @> b.d)
SELECT mere, p, daterange(d, lead(d) OVER (PARTITION BY mere, p ORDER BY d)) AS q
  FROM bornes;
DELETE FROM t215_morceau WHERE upper(q) IS NULL OR isempty(q);

-- § 3. Règle 1 : la circonscription unanime du canton -------------------------
DROP TABLE IF EXISTS t215_cand;
CREATE TEMP TABLE t215_cand AS
SELECT k.mere, k.q, 1 AS regle, min(s.c) AS circo
  FROM t215_morceau k
 CROSS JOIN LATERAL (
        SELECT j.jour, min(m2.unit_id) AS c, count(DISTINCT m2.unit_id) AS n
          FROM (SELECT DISTINCT unnest(ARRAY[lower(k.q), upper(k.q) - 1]) AS jour) j
          JOIN membership m0 ON m0.atom_id = k.mere AND m0.niveau = 'canton' AND m0.periode @> j.jour
          JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = m0.unit_id
                            AND m1.periode @> j.jour AND split_part(m1.atom_id, '#', 1) <> k.mere
          JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id AND m2.periode @> j.jour
         GROUP BY j.jour) s
 WHERE upper(k.q) <= DATE '1986-11-24'
 GROUP BY k.mere, k.q
HAVING count(*) = least(upper(k.q) - lower(k.q), 2) AND bool_and(s.n = 1) AND count(DISTINCT s.c) = 1;

-- § 4. Règle 2 : la liste du département, sans canton --------------------------
DROP TABLE IF EXISTS t215_dep;
CREATE TEMP TABLE t215_dep AS
SELECT DISTINCT ON (k.mere, k.q) k.mere, k.q, trim(u.dep::text) AS dep
  FROM t215_morceau k
  JOIN membership m ON split_part(m.atom_id, '#', 1) = k.mere AND m.niveau = 'canton'
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
 WHERE NOT EXISTS (SELECT 1 FROM t215_cand c WHERE c.mere = k.mere AND c.q = k.q)
   AND NOT EXISTS (SELECT 1 FROM membership m0 WHERE m0.atom_id = k.mere
                     AND m0.niveau = 'canton' AND m0.periode && k.q)
   AND '{[1848-01-01,1852-01-01),[1870-01-01,1876-01-01),[1885-01-01,1889-01-01),[1919-01-01,1928-01-01),[1945-01-01,1958-01-01)}'::datemultirange @> k.q
 ORDER BY k.mere, k.q,
          least(abs(lower(m.periode) - upper(k.q)), abs(upper(m.periode) - lower(k.q)));

-- le département ne doit pas être ambigu (bords dans deux départements)
DELETE FROM t215_dep d
 WHERE (SELECT count(DISTINCT trim(u.dep::text))
          FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
         WHERE split_part(m.atom_id, '#', 1) = d.mere AND m.niveau = 'canton'
           AND (upper(m.periode) = lower(d.q) OR lower(m.periode) = upper(d.q)
                OR upper(m.periode) BETWEEN lower(d.q) - 3700 AND lower(d.q)
                OR lower(m.periode) BETWEEN upper(d.q) AND upper(d.q) + 3700)) > 1;

INSERT INTO t215_cand
SELECT d.mere, d.q, 2, min(s.c)
  FROM t215_dep d
 CROSS JOIN LATERAL (
        -- toutes les circonscriptions du département qui ont un rattachement
        -- ce jour-là : en scrutin de liste, une seule si le département
        -- n'est pas divisé
        SELECT j.jour, min(u.unit_id) AS c, count(*) AS n
          FROM (SELECT DISTINCT unnest(ARRAY[lower(d.q), upper(d.q) - 1]) AS jour) j
          JOIN unit u ON u.niveau = 'circo' AND u.dep = d.dep
         WHERE EXISTS (SELECT 1 FROM membership m2
                        WHERE m2.niveau = 'circo' AND m2.unit_id = u.unit_id
                          AND m2.valid_from <= j.jour AND m2.valid_to > j.jour)
         GROUP BY j.jour) s
 GROUP BY d.mere, d.q
HAVING count(*) = least(upper(d.q) - lower(d.q), 2) AND bool_and(s.n = 1) AND count(DISTINCT s.c) = 1;

-- § 4 bis. Règle 3 : département divisé, scrutin de liste, pas de canton ------
INSERT INTO t215_cand
SELECT k.mere, k.q, 3, min(s.c)
  FROM t215_morceau k
 CROSS JOIN LATERAL (
        SELECT (SELECT m.unit_id FROM membership m
                 WHERE m.atom_id = k.mere AND m.niveau = 'canton' AND upper(m.periode) <= lower(k.q)
                 ORDER BY upper(m.periode) DESC LIMIT 1) AS g,
               (SELECT m.unit_id FROM membership m
                 WHERE m.atom_id = k.mere AND m.niveau = 'canton' AND lower(m.periode) >= upper(k.q)
                 ORDER BY lower(m.periode) LIMIT 1) AS d) b
 CROSS JOIN LATERAL (
        SELECT j.jour, x.u, min(m2.unit_id) AS c, count(DISTINCT m2.unit_id) AS n
          FROM (SELECT DISTINCT unnest(ARRAY[lower(k.q), upper(k.q) - 1]) AS jour) j
         CROSS JOIN (SELECT DISTINCT u FROM (VALUES (b.g), (b.d)) v(u)) x
          JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = x.u
                            AND m1.periode @> j.jour AND split_part(m1.atom_id, '#', 1) <> k.mere
          JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id AND m2.periode @> j.jour
         GROUP BY j.jour, x.u) s
 WHERE b.g IS NOT NULL AND b.d IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM t215_cand c WHERE c.mere = k.mere AND c.q = k.q)
   AND NOT EXISTS (SELECT 1 FROM membership m0 WHERE m0.atom_id = k.mere
                     AND m0.niveau = 'canton' AND m0.periode && k.q)
   AND '{[1848-01-01,1852-01-01),[1870-01-01,1876-01-01),[1885-01-01,1889-01-01),[1919-01-01,1928-01-01),[1945-01-01,1958-01-01)}'::datemultirange @> k.q
 GROUP BY k.mere, k.q, b.g, b.d
HAVING count(*) = least(upper(k.q) - lower(k.q), 2) * (CASE WHEN b.g = b.d THEN 1 ELSE 2 END)
   AND bool_and(s.n = 1) AND count(DISTINCT s.c) = 1;

-- § 5. Morceaux contigus de même circonscription réunis -----------------------
-- § 4 ter. Règle 4 : la circonscription que la commune garde. (a) Les deux
-- bords du trou portent la même circonscription : c'est elle. (b) Le trou
-- est dans le régime de 1958 (avant le 24 novembre 1986) et le bord gauche
-- porte une circonscription de 1958 : le tableau de l'ordonnance 58-945
-- définit les circonscriptions par les cantons de 1958, et la base garde la
-- circonscription des communes que les décrets de 1973 à 1985 changent de
-- canton (Cesson-Sévigné, Thorigné, Guipavas, Le Relecq-Kerhuon). Seulement
-- là où les règles 1 à 3 ne décident pas.
-- Les bords sont lus sur la commune ET ses fractions, qui doivent tous porter
-- la même circonscription (Vénissieux : 69-11 avant 1973 sur la commune, après
-- 1985 sur ses deux fractions). (c) Le morceau est dans le régime de 1958
-- et toute la commune porte au bord droit une même circonscription de 1958 :
-- elle vaut depuis 1958 (Pau, Amiens 1958-1968, entières en 64-01 et 80-01
-- jusqu'en 1986 ; aucune loi ne déplace une commune dans le régime).
DROP TABLE IF EXISTS t215_circo_mere;
CREATE TEMP TABLE t215_circo_mere AS
SELECT split_part(atom_id, '#', 1) AS mere, unit_id, valid_from, valid_to
  FROM membership WHERE niveau = 'circo';
CREATE INDEX ON t215_circo_mere (mere, valid_to);
CREATE INDEX ON t215_circo_mere (mere, valid_from);
ANALYZE t215_circo_mere;
INSERT INTO t215_cand
SELECT k.mere, k.q, 4, CASE WHEN b.cg = b.cd THEN b.cg ELSE b.cd END
  FROM t215_morceau k
 CROSS JOIN LATERAL (
        SELECT (SELECT CASE WHEN count(DISTINCT m.unit_id) = 1 THEN min(m.unit_id) END
                  FROM t215_circo_mere m
                 WHERE m.mere = k.mere AND m.valid_to = lower(k.p)) AS cg,
               (SELECT CASE WHEN count(DISTINCT m.unit_id) = 1 THEN min(m.unit_id) END
                  FROM t215_circo_mere m
                 WHERE m.mere = k.mere AND m.valid_from = upper(k.p)) AS cd) b
 WHERE NOT EXISTS (SELECT 1 FROM t215_cand c WHERE c.mere = k.mere AND c.q = k.q)
   AND ((b.cg IS NOT NULL AND b.cg = b.cd)
        OR (lower(k.q) >= DATE '1958-01-01' AND b.cd LIKE '%@1958'
            AND upper(k.p) <= DATE '1986-11-24'));
-- (b) de proche en proche : le bord gauche du morceau est la ligne de la
-- base qui finit à son premier jour, ou le morceau précédent déjà décidé.
DO $$
DECLARE n int;
BEGIN
  LOOP
    INSERT INTO t215_cand
    SELECT k.mere, k.q, 4, g.c
      FROM t215_morceau k
     CROSS JOIN LATERAL (
            SELECT coalesce(
                     (SELECT c.circo FROM t215_cand c
                       WHERE c.mere = k.mere AND upper(c.q) = lower(k.q) LIMIT 1),
                     (SELECT m.unit_id FROM membership m
                       WHERE m.atom_id = k.mere AND m.niveau = 'circo' AND upper(m.periode) = lower(k.q)
                       ORDER BY m.unit_id LIMIT 1)) AS c) g
     WHERE NOT EXISTS (SELECT 1 FROM t215_cand c WHERE c.mere = k.mere AND c.q = k.q)
       AND g.c LIKE '%@1958'
       AND lower(k.q) >= DATE '1958-01-01' AND upper(k.q) <= DATE '1986-11-24';
    GET DIAGNOSTICS n = ROW_COUNT;
    EXIT WHEN n = 0;
  END LOOP;
END $$;

-- (b) l'emporte, dans le régime de 1958, sur l'unanimité d'un canton
-- redécoupé après 1958 (règle 1) : Brest-VII de 1973 mêle Bohars et Gouesnou
-- (Brest-2 en 1958, 2e circonscription) à Guipavas et au Relecq (Landerneau,
-- 3e) ; chacune garde la sienne.
DO $$
DECLARE n int;
BEGIN
  LOOP
    UPDATE t215_cand k SET circo = g.c, regle = 4
      FROM (SELECT k2.mere, k2.q,
                   coalesce(
                     (SELECT c.circo FROM t215_cand c
                       WHERE c.mere = k2.mere AND upper(c.q) = lower(k2.q) LIMIT 1),
                     (SELECT m.unit_id FROM membership m
                       WHERE m.atom_id = k2.mere AND m.niveau = 'circo' AND upper(m.periode) = lower(k2.q)
                       ORDER BY m.unit_id LIMIT 1)) AS c
              FROM t215_cand k2) g
     WHERE g.mere = k.mere AND g.q = k.q
       AND g.c LIKE '%@1958' AND k.circo <> g.c
       AND lower(k.q) >= DATE '1958-01-01' AND upper(k.q) <= DATE '1986-11-24';
    GET DIAGNOSTICS n = ROW_COUNT;
    EXIT WHEN n = 0;
  END LOOP;
END $$;

DROP TABLE IF EXISTS t215_pose;
CREATE TEMP TABLE t215_pose AS
SELECT mere AS atom_id, circo AS unit_id, min(regle) AS regle,
       lower(g) AS du, upper(g) AS au
  FROM (SELECT mere, circo, regle, q FROM t215_cand) c,
       LATERAL (SELECT unnest(range_agg(c2.q)) AS g FROM t215_cand c2
                 WHERE c2.mere = c.mere AND c2.circo = c.circo) r
 WHERE r.g @> c.q
 GROUP BY mere, circo, g;

-- § 4 quater. Les FRACTIONS d'une ville dont aucune partie n'a de
-- circonscription pendant que la fraction a un canton (Castelsarrasin
-- 1973-1986 ; Agon-Coutainville et Saint-Pair 1973-1982, chaque fraction de la
-- même circonscription aux deux bords). Mêmes règles, dans l'ordre 4a, 4b, 1 :
-- le bord gauche de 4b peut être la circonscription de la commune-mère, ou
-- celle que ce passage vient de lui donner.
DROP TABLE IF EXISTS t215_ftrou;
CREATE TEMP TABLE t215_ftrou AS
WITH c AS (
    SELECT atom_id, split_part(atom_id, '#', 1) AS mere,
           range_agg(periode) FILTER (WHERE niveau = 'canton') AS can,
           range_agg(periode) FILTER (WHERE niveau = 'circo')  AS cir
      FROM membership WHERE atom_id LIKE '%#%' GROUP BY 1, 2),
mc AS (
    SELECT split_part(atom_id, '#', 1) AS mere, range_agg(periode) AS cir
      FROM membership WHERE niveau = 'circo' GROUP BY 1)
SELECT c.atom_id, c.mere, g AS p
  FROM c LEFT JOIN mc USING (mere),
       unnest(c.can - coalesce(c.cir, '{}'::datemultirange) - coalesce(mc.cir, '{}'::datemultirange)
              - '{[1941-01-01,1945-01-01)}'::datemultirange) g
 WHERE c.can IS NOT NULL;

-- Coupés aux changements de régime (1945, 1958, 1986-11-24).
DROP TABLE IF EXISTS t215_fmorceau;
CREATE TEMP TABLE t215_fmorceau AS
-- (un tableau de bornes, pas un multirange : celui-ci fusionnerait les
-- tranches contiguës et ne couperait rien)
SELECT f.atom_id, f.mere, f.p, f.p * r AS q
  FROM t215_ftrou f,
       unnest(ARRAY[daterange('1800-01-01','1945-01-01'), daterange('1945-01-01','1958-01-01'),
                    daterange('1958-01-01','1986-11-24'), daterange('1986-11-24','2100-01-01')]) r
 WHERE f.p && r;

DROP TABLE IF EXISTS t215_fpose;
CREATE TEMP TABLE t215_fpose (atom_id text, unit_id text, regle int, du date, au date);
DO $$
DECLARE n int;
BEGIN
  LOOP
    INSERT INTO t215_fpose
    SELECT f.atom_id, x.c, x.regle, lower(f.q), upper(f.q)
      FROM t215_fmorceau f
     CROSS JOIN LATERAL (
            SELECT (SELECT m.unit_id FROM membership m WHERE m.atom_id = f.atom_id AND m.niveau = 'circo'
                     AND upper(m.periode) = lower(f.q) LIMIT 1) AS fg,
                   (SELECT m.unit_id FROM membership m WHERE m.atom_id = f.atom_id AND m.niveau = 'circo'
                     AND lower(m.periode) = upper(f.q) LIMIT 1) AS fd,
                   coalesce(
                     (SELECT t.unit_id FROM t215_fpose t WHERE t.atom_id = f.atom_id AND t.au = lower(f.q) LIMIT 1),
                     (SELECT m.unit_id FROM membership m WHERE m.atom_id = f.atom_id AND m.niveau = 'circo'
                       AND upper(m.periode) = lower(f.q) LIMIT 1),
                     (SELECT m.unit_id FROM membership m WHERE m.atom_id = f.mere AND m.niveau = 'circo'
                       AND upper(m.periode) = lower(f.q) LIMIT 1),
                     (SELECT t.unit_id FROM t215_pose t WHERE t.atom_id = f.mere AND t.au = lower(f.q) LIMIT 1)) AS g4b,
                   (SELECT CASE WHEN count(DISTINCT m.unit_id) = 1 THEN min(m.unit_id) END
                      FROM t215_circo_mere m WHERE m.mere = f.mere AND m.valid_from = upper(f.q)) AS d4c,
                   (SELECT min(m2.unit_id) FROM membership m0
                      JOIN membership m1 ON m1.niveau = 'canton' AND m1.unit_id = m0.unit_id
                                        AND m1.periode @> lower(f.q) AND m1.periode @> (upper(f.q) - 1)
                                        AND split_part(m1.atom_id, '#', 1) <> f.mere
                      JOIN membership m2 ON m2.niveau = 'circo' AND m2.atom_id = m1.atom_id
                                        AND m2.periode @> lower(f.q) AND m2.periode @> (upper(f.q) - 1)
                     WHERE m0.atom_id = f.atom_id AND m0.niveau = 'canton' AND m0.periode @> lower(f.q)
                       AND m0.periode @> (upper(f.q) - 1)
                    HAVING count(DISTINCT m2.unit_id) = 1) AS s1,
                   -- règle 2 : liste départementale unique, aux deux bouts du morceau
                   (SELECT min(u.unit_id) FROM membership m0
                      JOIN unit uc ON uc.unit_id = m0.unit_id AND uc.niveau = 'canton'
                      JOIN unit u ON u.niveau = 'circo' AND u.dep = uc.dep
                     WHERE m0.atom_id = f.atom_id AND m0.niveau = 'canton' AND m0.periode @> lower(f.q)
                       AND '{[1945-01-01,1958-01-01),[1919-01-01,1928-01-01),[1885-01-01,1889-01-01),[1870-01-01,1876-01-01),[1848-01-01,1852-01-01)}'::datemultirange @> f.q
                       AND EXISTS (SELECT 1 FROM membership m2 WHERE m2.niveau = 'circo' AND m2.unit_id = u.unit_id
                                     AND m2.periode @> lower(f.q))
                    HAVING count(DISTINCT u.unit_id) = 1) AS s2) b
     CROSS JOIN LATERAL (
            SELECT CASE WHEN b.fg IS NOT NULL AND b.fg = b.fd THEN b.fg
                        WHEN b.g4b LIKE '%@1958' AND lower(f.q) >= DATE '1958-01-01'
                             AND upper(f.q) <= DATE '1986-11-24' THEN b.g4b
                        WHEN b.s2 IS NOT NULL THEN b.s2
                        WHEN upper(f.q) <= DATE '1986-11-24' AND b.s1 IS NOT NULL THEN b.s1
                        WHEN b.d4c LIKE '%@1958' AND lower(f.q) >= DATE '1958-01-01'
                             AND upper(f.q) <= DATE '1986-11-24' THEN b.d4c END AS c,
                   CASE WHEN b.fg IS NOT NULL AND b.fg = b.fd THEN 4
                        WHEN b.g4b LIKE '%@1958' AND lower(f.q) >= DATE '1958-01-01'
                             AND upper(f.q) <= DATE '1986-11-24' THEN 4
                        WHEN b.s2 IS NOT NULL THEN 2
                        WHEN upper(f.q) <= DATE '1986-11-24' AND b.s1 IS NOT NULL THEN 1
                        ELSE 4 END AS regle) x
     WHERE x.c IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM t215_fpose t WHERE t.atom_id = f.atom_id AND t.du = lower(f.q));
    GET DIAGNOSTICS n = ROW_COUNT;
    EXIT WHEN n = 0;
  END LOOP;
END $$;

\echo '=== Fractions : trous visés, et à poser'
SELECT (SELECT count(*) FROM t215_fmorceau) AS morceaux_de_fraction, count(*) AS a_poser FROM t215_fpose;
SELECT * FROM t215_fpose ORDER BY 1, 4;

-- § 4 quinquies. Des communes qu'un texte place, là où aucune règle ne
-- décide (canton partagé entre deux circonscriptions après 1986). Posées
-- seulement dans le vide.
--   Loi 86-1197, tableau, Nord : la 12e circonscription a « canton de
--   Dunkerque-Ouest (moins la partie de la commune de Dunkerque située à
--   l'est d'une ligne [...]) », Grande-Synthe et Gravelines ; la 13e « la
--   partie non comprise dans la douzième ». Cappelle-la-Grande et
--   Saint-Pol-sur-Mer, communes entières du canton (5926), sont donc à la
--   12e (texte cité par Wikipédia, « Douzième circonscription du Nord de 1958
--   à 2012 », d'après le JORF du 25 novembre 1986). La fraction de Dunkerque
--   du canton reste à découper (RESTE_A_FAIRE).
DROP TABLE IF EXISTS t215_texte;
CREATE TEMP TABLE t215_texte (atom_id text, unit_id text, du date, au date, source text);
INSERT INTO t215_texte VALUES
  ('1160',  '59-12@1986', '1986-11-24', '2012-06-10', 'loi 86-1197, Nord 12e : canton de Dunkerque-Ouest moins l''est de Dunkerque'),
  ('34255', '59-12@1986', '1986-11-24', '2010-01-01', 'idem ; Saint-Pol-sur-Mer, associée à Dunkerque en 2010');
DELETE FROM t215_texte t
 WHERE EXISTS (SELECT 1 FROM membership m WHERE split_part(m.atom_id, '#', 1) = t.atom_id
                  AND m.niveau = 'circo' AND m.periode && daterange(t.du, t.au));
\echo '=== Textes à poser'
SELECT * FROM t215_texte;

\echo '=== À poser'
SELECT regle, count(*) AS rattachements, count(DISTINCT atom_id) AS communes,
       round(sum(au - du) / 365.25) AS annees_commune
  FROM t215_pose GROUP BY ROLLUP (1) ORDER BY 1;
\echo '=== Détail'
SELECT p.regle, a.insee_geofla AS insee, p.atom_id, p.unit_id, p.du, p.au
  FROM t215_pose p JOIN atom a USING (atom_id) ORDER BY 2, 5;
\echo '=== Morceaux laissés vides (aucune règle ne décide)'
SELECT count(*) AS morceaux, count(DISTINCT mere) AS communes,
       round(sum(upper(q) - lower(q)) / 365.25) AS annees_commune
  FROM t215_morceau k
 WHERE NOT EXISTS (SELECT 1 FROM t215_cand c WHERE c.mere = k.mere AND c.q = k.q);

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', du, au FROM t215_pose
    UNION ALL
    SELECT atom_id, unit_id, 'circo', du, au FROM t215_fpose
    UNION ALL
    SELECT atom_id, unit_id, 'circo', du, au FROM t215_texte
    RETURNING membership_id)
INSERT INTO p215_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p215_trace GROUP BY 1;
\endif

\endif
-- fin du § 215
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 217 — les circonscriptions des villes coupées : la carte de la veille
-- ════════════════════════════════════════════════════════════════════════════
\if :_e217
-- ============================================================================
-- histgis — trous_reports.sql § 217 : circonscriptions des villes coupées,
--           reportées de la veille d'un découpage cantonal
--
--   psql -d histgis -v etape=217 -f sql/trous_reports.sql                    -- à blanc
--   psql -d histgis -1 -v atomes=1 -v etape=217 -f sql/trous_reports.sql    -- § 0 seul, AVANT 98
--   psql -d histgis -1 -v appliquer=1 -v etape=217 -f sql/trous_reports.sql  -- après 215
--   psql -d histgis -1 -v defaire=1 -v etape=217 -f sql/trous_reports.sql
--
-- LE TROU (20 décembre 2026, nuit). Les circonscriptions de 1958 sont faites
-- de cantons et ne bougent pas quand une ville est redécoupée en 1973 ou 1982.
-- La base les portait sur les fractions cantonales : celles de la veille
-- gardaient leur circonscription avec leur NOUVELLE forme, les cantons créés
-- n'en avaient pas. Une fois la ville coupée par ses lignes, la carte des
-- circonscriptions avait des blancs : Bordeaux 1975, 737 ha ; Montpellier
-- 1980, 538 ha ; Clermont-Ferrand 1982, 1 357 ha. La mesure des trous par
-- commune mère ne les voyait pas (la mère est couverte par ses fractions).
--
-- LA RÈGLE. Du changement à la loi 86-825 (24 novembre 1986), la ville a ses
-- circonscriptions de la veille, à la ligne près : une fraction de
-- circonscription par fraction cantonale de la veille (`<mère>#c58-<code>`,
-- même circonscription qu'elle la veille), les lignes cantonales de la veille
-- reprises au niveau circo (`cartes/coupes_ville_circo.csv`, `<insee>-c58-*`,
-- générées par `cartes/sorties/decoupes/lot_circo_veille/genere.py`), leurs
-- ancres aux points de la veille. Les fractions cantonales perdent leur
-- circonscription sur la fenêtre (gardée dans `p217_retire`). Modèle de
-- Marseille 1958-1986 (`189`) et du Mans (`216`).
--
-- SEULES LES VILLES DONT LA VEILLE EST COUPÉE (`99` l'accepte) : Bordeaux,
-- Montpellier, Clermont-Ferrand ; et Saint-Étienne, par le texte (ci-dessous :
-- la veille y perd les communes annexées, mais le décret de 1973 DIVISE les
-- anciens cantons). Nantes (treize fractions pour sept morceaux), Strasbourg, Limoges,
-- Nice (pas de ligne la veille) restent à faire. Toulon : veille de 1964.
--
-- Plus trois rattachements de 2012 oubliés : la fraction de la commune dans
-- un canton dont toutes les communes sont dans une seule circonscription de
-- 2009 (`circo/circo_2012.csv`), comme l'autre fraction de la commune.
-- ============================================================================
SET search_path = histgis, public;

DROP TABLE IF EXISTS t217_ville;
CREATE TEMP TABLE t217_ville (insee text, cassini text, nom text, chg date, fin date);
INSERT INTO t217_ville VALUES
  ('33063', '4923',  'Bordeaux',         '1973-09-23', '1986-11-24'),
  ('34172', '23741', 'Montpellier',      '1973-09-23', '1986-11-24'),
  ('63113', '9705',  'Clermont-Ferrand', '1982-03-14', '1986-11-24'),
  ('42218', '31635', 'Saint-Étienne',    '1973-09-23', '1986-11-24'),
  -- Toulon (ajouté le 20 décembre au soir, Gaudillère p. 502 « 1958-1986 » :
  -- le 1er canton en 4e, les 2e, 3e et 4e en 3e ; ordonnance 58-945) : la
  -- veille est celle du décret du 28 janvier 1964, lignes 83137-1 à -3 de 1901.
  ('83137', '37812', 'Toulon',           '1964-01-28', '1986-11-24'),
  -- Limoges (Gaudillère p. 669, carte 1958-1986 sur les cantons de 1901 :
  -- Ouest en 3e, Nord, Est, Sud en 1re) : aucune ligne cantonale d'avant 1973,
  -- la limite de circonscription est tracée (87085-c58-ouest), plus l'ancienne
  -- limite de Beaune-les-Mines (annexée en 1962, canton d'Ambazac, 3e).
  ('87085', '19609', 'Limoges',          '1958-01-01', '1986-11-24'),
  -- Nice (Gaudillère p. 113, carte 1958-1986 sur les cantons de 1955 : 6e en
  -- 3e, 4e et 5e en 2e, 1er à 3e en 1re) : la base n'a aucune fraction en 3e
  -- (Nice-5 et Nice-6 sans unité) ; « n6 » en tient lieu (atome d'origine 0617).
  ('06088', '24984', 'Nice',             '1958-01-01', '1986-11-24'),
  -- Strasbourg (Gaudillère p. 503) : Nord et Sud (en deux parties) en 1re, Ouest et Est
  -- en 2e ; la base n'a ni Nord ni Est avant 1973.
  ('67482', '36842', 'Strasbourg',       '1958-01-01', '1986-11-24'),
  -- Après 1986 (fractions `<mère>#c86-<code>`, puis `#c12-` pour l'ordonnance
  -- 2009-935), un canton partagé par la loi 86-1197 (Gaudillère, 1986) :
  -- Roubaix-Centre entre 7e et 8e (p. 449), Boulogne-Billancourt-Sud entre 9e et
  -- 10e, la même limite en 2012 (Wikipédia, ordonnance 2009-935).
  ('59512', '29736', 'Roubaix',          '1986-11-24', '2012-06-10'),
  ('92012', '5199',  'Boulogne-Billancourt', '1986-11-24', '2012-06-10'),
  ('92012', '5199',  'Boulogne-Billancourt 2012', '2012-06-10', '2013-01-01'),
  -- 2012 (ordonnance 2009-935, tableau n° 1) : Toulouse IX partagé par le canal du
  -- Midi (3e / 9e), Courbevoie-Sud par la rue de Bezons et la voie de Versailles
  -- (3e / 6e). Une fraction par circonscription, sur la géométrie d'un canton.
  ('31555', '37818', 'Toulouse 2012',    '2012-06-10', '2013-01-01'),
  ('92026', '10602', 'Courbevoie 2012',  '2012-06-10', '2013-01-01');

-- LOT 2, 22 décembre 2026 (validé par Adrien le même jour) :
-- dix villes dont les lignes cantonales sont neuves (ou refermées)
-- et dont la carte de la veille est coupée : même règle que Bordeaux. Lignes et
-- ancres `<insee>-c58-*` et `#c58-*`, versées dans `cartes/coupes_ville_circo.csv`
-- et `coupes_ville_ancres.csv` (`lot_circo_veille/genere_lot2.py`) : le § 0 AVANT
-- 98 (clé étrangère des ancres). Va avec villes.sql § 224 (a_inscrire n° 284).
-- Versailles s'arrête à 1968 : après, les lignes `78646-c67-*` servent déjà.
INSERT INTO t217_ville VALUES
  ('51454', '28831', 'Reims', '1973-09-23', '1986-11-24'),
  ('71076', '7729', 'Chalon-sur-Saône', '1973-09-23', '1986-11-24'),
  ('78646', '39569', 'Versailles', '1964-01-28', '1968-01-01'),
  ('57463', '11767', 'Metz', '1982-03-14', '1986-11-24'),
  ('66136', '26522', 'Perpignan', '1973-09-23', '1986-11-24'),
  ('76540', '29752', 'Rouen', '1982-03-14', '1986-11-24'),
  ('82121', '23155', 'Montauban', '1973-09-23', '1986-11-24'),
  ('86194', '27358', 'Poitiers', '1973-09-23', '1986-11-24'),
  ('14366', '19690', 'Lisieux', '1985-03-10', '1986-11-24'),
  ('76351', '16833', 'Le Havre', '1964-01-28', '1986-11-24'),
  -- Rennes et Chambéry, le même jour, avec villes.sql § 231 : veille du décret
  -- de 1973 (Gaudillère), Rennes Nord-Est et Nord-Ouest en 1re, Sud-Est et
  -- Sud-Ouest en 2e ; Chambéry-Nord en 1re, Sud en 3e.
  ('35238', '28930', 'Rennes', '1973-09-23', '1986-11-24'),
  ('73065', '7760', 'Chambéry', '1973-09-23', '1986-11-24'),
  -- Angers, le même jour, avec villes.sql § 237 : veille du décret du 28 janvier
  -- 1964 ; Nord-Est en 1re, Nord-Ouest en 6e, Sud-Est en 2e.
  ('49007', '804', 'Angers', '1964-01-28', '1986-11-24');

-- `force` : la circonscription donnée par le texte, quand ce n'est pas celle
-- de la fraction la veille. SAINT-ÉTIENNE (décret 73-662 : les quatre cantons
-- de 1860 « divisés » en neuf) : chaque canton de 1973 garde la circonscription
-- de son canton d'origine (ordonnance 58-945 : Nord-Est et Nord-Ouest en 1re,
-- Sud-Est et Sud-Ouest en 2e) ; l'ancienne commune de Saint-Victor-sur-Loire
-- (annexée en 1969, Nord-Ouest-II en 1973) reste dans la 4e, celle du canton de
-- Firminy. La base donnait la 2e à 4220 et 4222, codes de Sud-Est et Sud-Ouest
-- avant 1973, de Nord-Est-II et Nord-Ouest-II après, et rien à Sud-Est-I.
DROP TABLE IF EXISTS t217_frac;
CREATE TEMP TABLE t217_frac AS
SELECT v.insee, v.chg, v.fin, v.cassini || '#c58-' || c AS atom_id,
       v.cassini || '#' || CASE WHEN c = 'sv' THEN '4222' WHEN c = 'n6' THEN '0617' ELSE c END AS ancien, f.force
  FROM t217_ville v
  JOIN (VALUES ('4923', '3308', NULL), ('4923', '3309', NULL), ('4923', '3310', NULL), ('4923', '3311', NULL),
               ('4923', '3312', NULL), ('4923', '3313', NULL), ('4923', '3314', NULL),
               ('23741', '3422', NULL), ('23741', '3423', NULL), ('23741', '3424', NULL),
               ('9705', '6310', NULL), ('9705', '6311', NULL), ('9705', '6312', NULL), ('9705', '6313', NULL),
               ('31635', '4219', '42-01@1958'), ('31635', '4220', '42-01@1958'),
               ('31635', '4221', '42-01@1958'), ('31635', '4222', '42-01@1958'),
               ('31635', '4235', '42-02@1958'), ('31635', '4236', '42-02@1958'), ('31635', '4237', '42-02@1958'),
               ('31635', '4238', '42-02@1958'), ('31635', '4239', '42-02@1958'),
               ('31635', 'sv',   '42-04@1958'),
               ('37812', '8327', NULL), ('37812', '8328', NULL), ('37812', '8329', NULL), ('37812', '8330', NULL),
               ('19609', '8711', '87-01@1958'), ('19609', '8713', '87-03@1958'),
               ('24984', '0614', '06-01@1958'), ('24984', '0617', '06-02@1958'), ('24984', 'n6', '06-03@1958'),
               ('36842', '6730', '67-01@1958'), ('36842', '6729', '67-02@1958')) f(cas, c, force)
    ON f.cas = v.cassini AND v.chg < '1986-11-24'
UNION ALL
-- fractions datées : une fenêtre de la ville par rangée (`du` = son début)
SELECT v.insee, v.chg, v.fin,
       v.cassini || CASE WHEN v.chg >= '2012-06-10' THEN '#c12-' ELSE '#c86-' END || d.c AS atom_id,
       v.cassini || '#' || d.c AS ancien, d.force
  FROM t217_ville v
  JOIN (VALUES ('29736', '5953', '59-08@1986', DATE '1986-11-24'), ('29736', '5952', '59-07@1986', DATE '1986-11-24'),
               ('5199',  '9207', '92-09@1986', DATE '1986-11-24'), ('5199',  '9208', '92-10@1986', DATE '1986-11-24'),
               ('5199',  '9207', '92-09@2009', DATE '2012-06-10'), ('5199',  '9208', '92-10@2009', DATE '2012-06-10'),
               ('37818', '3136', '31-01@2009', DATE '2012-06-10'), ('37818', '3141', '31-02@2009', DATE '2012-06-10'),
               ('37818', '3134', '31-03@2009', DATE '2012-06-10'), ('37818', '3133', '31-04@2009', DATE '2012-06-10'),
               ('37818', '3145', '31-09@2009', DATE '2012-06-10'),
               ('10602', '9216', '92-03@2009', DATE '2012-06-10'), ('10602', '9217', '92-06@2009', DATE '2012-06-10')) d(cas, c, force, du)
    ON d.cas = v.cassini AND d.du = v.chg;

INSERT INTO t217_frac (insee, chg, fin, atom_id, ancien, force)
SELECT v.insee, v.chg, v.fin, v.cassini || '#c58-' || f.c, v.cassini || '#' || f.c, NULL
  FROM t217_ville v
  JOIN (VALUES ('28831', '5119'), ('28831', '5120'), ('28831', '5121'), ('28831', '5122'),
               ('7729', '7106'), ('7729', '7107'),
               ('39569', '7838'), ('39569', '7839'), ('39569', '7840'),
               ('11767', '5717'), ('11767', '5718'), ('11767', '5719'),
               ('26522', '6608'), ('26522', '6609'),
               ('29752', '7642'), ('29752', '7643'), ('29752', '7644'), ('29752', '7645'), ('29752', '7646'), ('29752', '7647'),
               ('23155', '8215'), ('23155', '8216'),
               ('27358', '8621'), ('27358', '8622'),
               ('19690', '1421'), ('19690', '1422'),
               ('16833', '7627'), ('16833', '7628'), ('16833', '7629'), ('16833', '7630'), ('16833', '7631'), ('16833', '7632'),
               ('28930', '3529'), ('28930', '3530'), ('28930', '3531'), ('28930', '3532'),
               ('7760', '7309'), ('7760', '7310'),
               ('804', '4901'), ('804', '4902'), ('804', '4903')) f(cas, c)
    ON f.cas = v.cassini;

DROP TABLE IF EXISTS t217_pose;
CREATE TEMP TABLE t217_pose (atom_id text, unit_id text, du date, au date, source text);
INSERT INTO t217_pose VALUES
  ('481#4325',   '43-02@2009', '2012-06-10', '2013-01-01', 'circo_2012.csv : canton 4325 et Alleyras (4306) en 43-02'),
  ('14339#5751', '57-06@2009', '2012-06-10', '2013-01-01', 'circo_2012.csv : canton 5751 et Forbach (5712) en 57-06'),
  ('125#7023',   '70-02@2009', '2012-06-10', '2013-01-01', 'circo_2012.csv : canton 7023 et Adelans (7031) en 70-02');

CREATE TABLE IF NOT EXISTS p217_trace (quoi text NOT NULL, cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p217_coupe (membership_id bigint PRIMARY KEY, du_avant date NOT NULL, au_avant date NOT NULL,
                                       pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p217_retire (membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
                                        niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
                                        pose timestamptz NOT NULL DEFAULT now());

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p217_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p217_trace WHERE quoi = 'membership';
UPDATE membership m SET valid_from = c.du_avant, valid_to = c.au_avant
  FROM p217_coupe c WHERE c.membership_id = m.membership_id;
DELETE FROM p217_coupe;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p217_retire;
DELETE FROM p217_retire;
\if :{?defaire}
DELETE FROM atom a USING p217_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p217_trace;
\endif
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- § 0. Les fractions de circonscription (géométrie de la commune partagée,
--      comme toutes les fractions). `-v atomes=1` ne joue que ceci, AVANT 98.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla
      FROM t217_frac f JOIN atom a ON a.atom_id = f.ancien
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p217_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, 'fraction_cog', true
  FROM t217_frac f JOIN atom_geom g ON g.atom_id = split_part(f.atom_id, '#', 1)
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\else
\echo '=== À blanc : fractions à créer'
SELECT f.atom_id FROM t217_frac f WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id) ORDER BY 1;
\endif

\if :{?atomes}
\echo '=== Fractions seules (avant 98) : le reste de 217 joue après 215.'
\else

-- § 1. Ce qui sera posé, retiré, coupé
DROP TABLE IF EXISTS t217_circo;
CREATE TEMP TABLE t217_circo AS
SELECT f.*, coalesce(f.force, (SELECT string_agg(m.unit_id, '+') FROM membership m
              WHERE m.atom_id = f.ancien AND m.niveau = 'circo' AND m.periode @> (f.chg - 1))) AS unit_id
  FROM t217_frac f;

\echo '=== Fractions de circonscription (attendu : une circonscription chacune)'
SELECT insee, atom_id, ancien, unit_id, chg, fin FROM t217_circo ORDER BY 1, 2;

DROP TABLE IF EXISTS t217_touche;
CREATE TEMP TABLE t217_touche AS
SELECT v.insee, v.chg, v.fin, m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from >= v.chg AND m.valid_to <= v.fin THEN 'retire'
            WHEN m.valid_from < v.chg AND m.valid_to <= v.fin THEN 'fin'
            WHEN m.valid_from >= v.chg AND m.valid_to > v.fin THEN 'debut'
            ELSE 'scinde' END AS quoi
  FROM t217_ville v
  JOIN atom a ON a.cassini = v.cassini AND a.fraction
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'circo' AND m.periode && daterange(v.chg, v.fin)
 WHERE a.atom_id NOT IN (SELECT atom_id FROM t217_frac)
   AND NOT EXISTS (SELECT 1 FROM p217_trace t WHERE t.cle = m.membership_id::text);

\echo '=== Circonscriptions des fractions cantonales sur la fenêtre (attendu : aucune « scinde »)'
SELECT insee, quoi, count(*), string_agg(DISTINCT atom_id, ' ') FROM t217_touche GROUP BY 1, 2 ORDER BY 1, 2;

\echo '=== Rattachements de 2012 à poser (attendu : 3, déjà = 0)'
SELECT p.*, (SELECT count(*) FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
              AND m.periode && daterange(p.du, p.au)
              AND NOT EXISTS (SELECT 1 FROM p217_trace t WHERE t.cle = m.membership_id::text)) AS deja,
       EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id) AS unite
  FROM t217_pose p;

\if :{?appliquer}
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM t217_touche WHERE quoi = 'scinde') THEN RAISE EXCEPTION '217 : un rattachement à scinder'; END IF;
  IF EXISTS (SELECT 1 FROM t217_circo WHERE unit_id IS NULL OR unit_id LIKE '%+%') THEN RAISE EXCEPTION '217 : une fraction de la veille sans circonscription unique'; END IF;
END $$;
INSERT INTO p217_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM t217_touche WHERE quoi = 'retire';
DELETE FROM membership m USING t217_touche t WHERE t.quoi = 'retire' AND t.membership_id = m.membership_id;
INSERT INTO p217_coupe (membership_id, du_avant, au_avant)
SELECT membership_id, valid_from, valid_to FROM t217_touche WHERE quoi IN ('fin', 'debut');
UPDATE membership m SET valid_to = t.chg FROM t217_touche t WHERE t.quoi = 'fin' AND t.membership_id = m.membership_id;
UPDATE membership m SET valid_from = t.fin FROM t217_touche t WHERE t.quoi = 'debut' AND t.membership_id = m.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', chg, fin FROM t217_circo
    UNION ALL
    SELECT p.atom_id, p.unit_id, 'circo', p.du, p.au FROM t217_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
                        AND m.periode && daterange(p.du, p.au))
    RETURNING membership_id)
INSERT INTO p217_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT 'trace ' || quoi, count(*) FROM p217_trace GROUP BY 1
UNION ALL SELECT 'coupés', count(*) FROM p217_coupe
UNION ALL SELECT 'retirés', count(*) FROM p217_retire;
\endif

\echo ''
\echo '=== Recette : fractions de circonscription sans circonscription au changement (attendu : 0 partout)'
SELECT v.insee, count(*) FILTER (WHERE m.atom_id IS NULL) AS fractions_c58_sans_circo
  FROM t217_ville v JOIN t217_frac f ON f.insee = v.insee AND f.chg = v.chg
  LEFT JOIN membership m ON m.atom_id = f.atom_id AND m.niveau = 'circo' AND m.periode @> v.chg
 GROUP BY 1 ORDER BY 1;

\endif
\endif
-- fin du § 217
\endif
