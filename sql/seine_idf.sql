-- ============================================================================
-- histgis — seine_idf.sql : la Seine et sa banlieue de 1815 à 1967, puis les départements d'Île-de-France de 1968
--
-- 18 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=74 -f sql/seine_idf.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 74   le décret comble le fascicule manquant
--          (ancien 74_yvelines_1967.sql)
--   § 87   quatre communes de la Seine rendues au
--          (ancien 87_seine_canton_1954.sql)
--   § 88   la banlieue de la Seine entre dans
--          (ancien 88_seine_circo_1945_1967.sql)
--   § 89   les onze communes que Paris a mangées
--          (ancien 89_seine_annexees_1860.sql)
--   § 90   la limite déclarée par `57` est levée
--          (ancien 90_seine_1848_banlieue.sql)
--   § 91   la banlieue de la Seine avant 1870
--          (ancien 91_seine_1815_1870.sql)
--   § 100  le sol du Perreux rendu à Nogent
--          (ancien 100_nogent_perreux_avant_1860.sql)
--   § 101  l'anneau de 1859-1862
--          (ancien 101_seine_annexees_1859_1862.sql)
--   § 102  ce que Paris prend en 1860 aux
--          (ancien 102_seine_lambeaux_1860_1862.sql)
--   § 104  les cantons de banlieue de la
--          (ancien 104_seine_cantons_1955_1967.sql)
--   § 125  les circonscriptions de la
--          (ancien 125_circo_1967_petite_couronne.sql)
--   § 127  les cantons de la Seine-et-Oise
--          (ancien 127_seine_et_oise_1955_1967.sql)
--   § 128  les circonscriptions de la
--          (ancien 128_circo_1967_grande_couronne.sql)
--   § 130  les communes ENTIÈRES
--          (ancien 130_cantons_petite_couronne_1968_1998.sql)
--   § 131  les communes ENTIÈRES
--          (ancien 131_cantons_essonne_val_oise_1968_1998.sql)
--   § 132  les codes de canton 7801 à 7839,
--          (ancien 132_noms_cantons_yvelines.sql)
--   § 133  les communes ENTIÈRES des
--          (ancien 133_cantons_yvelines_1968_1994.sql)
--   § 208  « Paris 1e à 3e
--          (ancien 208_seine_circo_1945_1958_noms.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'seine_idf.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (74, 87, 88, 89, 90, 91, 100, 101, 102, 104, 125, 127, 128, 130, 131, 132, 133, 208).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '74' AS _e74,
       :'etape' = '87' AS _e87,
       :'etape' = '88' AS _e88,
       :'etape' = '89' AS _e89,
       :'etape' = '90' AS _e90,
       :'etape' = '91' AS _e91,
       :'etape' = '100' AS _e100,
       :'etape' = '101' AS _e101,
       :'etape' = '102' AS _e102,
       :'etape' = '104' AS _e104,
       :'etape' = '125' AS _e125,
       :'etape' = '127' AS _e127,
       :'etape' = '128' AS _e128,
       :'etape' = '130' AS _e130,
       :'etape' = '131' AS _e131,
       :'etape' = '132' AS _e132,
       :'etape' = '133' AS _e133,
       :'etape' = '208' AS _e208,
       :'etape' IN ('74', '87', '88', '89', '90', '91', '100', '101', '102', '104', '125', '127', '128', '130', '131', '132', '133', '208') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans seine_idf.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 74 — ancien 74_yvelines_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e74
-- ============================================================================
-- histgis — seine_idf.sql § 74 : le décret comble le fascicule manquant
--
--   psql -d histgis -1 -v etape=74 -f sql/seine_idf.sql
--
-- POURQUOI CE FICHIER EXISTE
-- ==========================
-- `RESTE_A_FAIRE.md` note que neuf fascicules du COG 1968 sont introuvables sur
-- BnSP — les départements 61 et 71 à 78, soit 3 593 communes hors du jalon.
--
-- La recette `73` l'a rendu visible sans le chercher : sur les 14 cantons
-- d'Yvelines créés par le décret n° 67-594, **aucun** n'a la moindre commune
-- retrouvée en 1968. Pas une lecture douteuse, pas un canton contesté : rien du
-- tout. Le 78 est l'un des neuf fascicules manquants.
--
-- Or le décret dit précisément ce que le fascicule aurait dit. Et il le dit
-- pour une date qui n'est pas une convention :
--
--   * les Yvelines naissent le 1er janvier 1968, par démembrement de la
--     Seine-et-Oise ;
--   * le décret n° 67-594 du 20 juillet 1967 crée leurs cantons, avec effet à
--     cette naissance.
--
-- `valid_from = 1968-01-01` est donc un FAIT JURIDIQUE, pas un choix. C'est ce
-- qui distingue ce fichier des compositions de 1973, 1982 et 1985, qui attendent
-- toujours qu'on tranche leur date d'effet (cf. `cantons/note_decrets.md` (partie « Ce qui peut entrer en base »)
-- § 4). Ici il n'y a rien à trancher.
--
-- LA BORNE HAUTE, ET LE CHOIX QU'ELLE ENGAGE
-- ==========================================
-- Par défaut `1969-01-01`, exactement comme le jalon de 1968 posé par `59`.
-- Le raisonnement de `59` s'applique tel quel : on pose un ÉTAT à une DATE.
--
-- Un décret n'est pourtant pas un recensement — c'est un acte, et un acte vaut
-- jusqu'au suivant. Le premier acte connu pour le 78 après 1968 est du
-- 15 janvier 1976. Étendre jusque-là serait défendable, MAIS suppose que la
-- liste des actes est complète sur l'intervalle, ce qui n'est pas démontré
-- (cf. `72` § 5). Le choix reste ouvert et explicite :
--
--     \set borne_haute '1969-01-01'   -- l'état à la date, homogène avec 59
--     \set borne_haute '1976-01-15'   -- l'acte vaut jusqu'au suivant
--
-- Changer cette ligne est une décision de méthode. Elle doit être prise en
-- connaissance, pas héritée d'un défaut.
--
-- L'IDENTITÉ DES CANTONS
-- ======================
-- Le décret nomme les cantons, il ne les code pas — et le fascicule qui les
-- aurait codés est justement celui qui manque. On passe donc par la
-- composition : le canton retenu est celui de 1999 (posé par `24`) qui partage
-- au moins 80 % des communes de la liste du décret, sur au moins trois
-- communes entières.
--
-- C'est cohérent avec la décision de `24` § 1 — un canton garde le même
-- `unit_id` de 1870 à 2012, la filiation de la nomenclature étant celle de
-- l'Insee. Ce qui est affirmé ici est l'IDENTITÉ du canton, pas la constance de
-- sa composition entre 1968 et 1999.
--
-- ON REFUSE PLUTÔT QUE DE DEVINER
-- ===============================
-- Un canton qui ne résout pas — trop court, accord partiel, désaccord — n'est
-- PAS posé. Il est listé au § 5 avec son motif. C'est la règle de `60` :
-- mieux vaut un canton absent qu'un canton faux, puisqu'aucune recette interne
-- ne saurait distinguer le second d'un vrai.
--
-- Attendu d'après la mesure hors base : 11 cantons posés, 3 écartés
-- (Chevreuse et Conflans-Sainte-Honorine en accord partiel, Trappes en
-- désaccord — une ville nouvelle, redécoupée depuis), 6 trop courts.
--
-- REJOUABLE
-- =========
-- Tout ce qui est écrit est tracé dans `y67_trace`, et la section 1 défait le
-- passage précédent AVANT de juger quoi que ce soit.
--
-- Prérequis : `cantons.sql § 72`, `cantons.sql § 24`, et le jalon de
--             1968 (`58` + `59`) pour que le § 3 puisse vérifier que la place
--             est libre.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set decret       '67-594'
\set dep          '78'
\set borne_basse  '1968-01-01'
\set borne_haute  '1969-01-01'
\set jalon_1999   '1999-06-01'
\set mini         3
\set seuil        0.8

\echo ''
\echo '============================================================'
\echo ' YVELINES 1967 — le décret à la place du fascicule manquant'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.acte_composition') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/cantons.sql § 72 d''abord.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM membership
                    WHERE niveau = 'canton' AND periode @> DATE '1999-06-01') THEN
        RAISE EXCEPTION 'PRÉREQUIS : les cantons de 1999 ne sont pas en base (sql/24).';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS y67_trace (
    quoi text NOT NULL,          -- 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 1. Défaire le passage précédent — AVANT tout jugement
-- ---------------------------------------------------------------------------
DELETE FROM membership m
 USING y67_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;

TRUNCATE y67_trace;

\echo ''
\echo '-- 1. passage précédent défait (s''il y en avait un)'

-- ---------------------------------------------------------------------------
-- 2. Le fascicule manquant, vérifié et non supposé
--
-- Si le 78 était présent dans le jalon de 1968, ce fichier n'aurait pas lieu
-- d'être — il écraserait une lecture directe par une déduction. On le vérifie
-- plutôt que de le croire.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 2. le département est-il vraiment absent du jalon de 1968 ?'
SELECT count(*) AS rattachements_1968_dans_le_dep
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
WHERE  m.niveau = 'canton'
  AND  u.dep = :'dep'
  AND  m.periode @> DATE '1968-06-01';

\echo '   (0 attendu : le fascicule 78 est l''un des neuf introuvables)'

-- ---------------------------------------------------------------------------
-- 3. Résolution : quel canton de 1999 porte chaque canton du décret ?
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS y67_dit;
CREATE TABLE y67_dit AS
SELECT c.canton, c.atome
FROM   acte_composition c
WHERE  c.decret = :'decret'
  AND  c.dep    = :'dep'
  AND  c.atome IS NOT NULL
GROUP  BY 1, 2;

DROP TABLE IF EXISTS y67_lien;
CREATE TABLE y67_lien AS
WITH taille AS (
    SELECT canton, count(*) AS communes FROM y67_dit GROUP BY canton
),
base99 AS (
    SELECT split_part(m.atom_id, '#', 1) AS atome, m.unit_id
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
    WHERE  m.niveau = 'canton'
      AND  u.dep = :'dep'
      AND  m.periode @> :'jalon_1999'::date
    GROUP  BY 1, 2
),
votes AS (
    SELECT d.canton, b.unit_id, count(*) AS n
    FROM   y67_dit d JOIN base99 b ON b.atome = d.atome
    GROUP  BY 1, 2
),
meilleur AS (
    SELECT DISTINCT ON (canton) canton, unit_id, n
    FROM   votes ORDER BY canton, n DESC, unit_id
)
SELECT t.canton, t.communes, m.unit_id, coalesce(m.n, 0) AS partagees,
       CASE WHEN t.communes > 0
            THEN round(100.0 * coalesce(m.n, 0) / t.communes, 0) END AS taux,
       CASE
         WHEN t.communes < :mini                            THEN 'trop court'
         WHEN m.unit_id IS NULL                             THEN 'aucun canton de 1999 en commun'
         WHEN m.n::numeric / t.communes >= :seuil           THEN 'resolu'
         WHEN m.n::numeric / t.communes >= 0.5              THEN 'accord partiel'
         ELSE                                                    'desaccord'
       END                                                       AS verdict
FROM   taille t LEFT JOIN meilleur m USING (canton);

\echo ''
\echo '-- 3. résolution des cantons du décret vers la nomenclature'
SELECT verdict, count(*) AS cantons, sum(communes) AS communes
FROM   y67_lien GROUP BY verdict ORDER BY cantons DESC;

\echo ''
SELECT canton, communes, unit_id, partagees, taux, verdict
FROM   y67_lien ORDER BY verdict, canton;

-- ---------------------------------------------------------------------------
-- 4. Ce qui va être posé — et la vérification que la place est libre
--
-- `membership_non_chevauchant` refuserait un atome déjà rattaché sur la
-- période. Plutôt que de laisser la contrainte lever une erreur au milieu de
-- l'écriture, on écarte ces atomes ici et on les compte.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS y67_pose;
CREATE TABLE y67_pose AS
SELECT d.canton, l.unit_id, d.atome
FROM   y67_dit d
JOIN   y67_lien l USING (canton)
WHERE  l.verdict = 'resolu'
  AND  NOT EXISTS (
         SELECT 1 FROM membership m
          WHERE m.atom_id = d.atome AND m.niveau = 'canton'
            AND m.periode && daterange(:'borne_basse'::date,
                                       :'borne_haute'::date, '[)'));

\echo ''
\echo '-- 4. à poser'
SELECT count(*)                    AS rattachements,
       count(DISTINCT unit_id)     AS cantons,
       count(DISTINCT atome)       AS atomes
FROM   y67_pose;

\echo ''
\echo '   atomes écartés parce que la place n''était pas libre :'
SELECT count(*) AS atomes_occupes
FROM   y67_dit d
JOIN   y67_lien l USING (canton)
WHERE  l.verdict = 'resolu'
  AND  EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = d.atome AND m.niveau = 'canton'
                  AND m.periode && daterange(:'borne_basse'::date,
                                             :'borne_haute'::date, '[)'));

-- un même atome ne peut pas être posé deux fois : ce serait une commune
-- revendiquée par deux cantons du même décret, donc une erreur de lecture
\echo ''
\echo '   atomes réclamés par deux cantons du décret (doit valoir 0) :'
SELECT count(*) AS atomes_en_double
FROM   (SELECT atome FROM y67_pose GROUP BY atome HAVING count(*) > 1) q;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n
      FROM (SELECT atome FROM y67_pose GROUP BY atome HAVING count(*) > 1) q;
    IF n > 0 THEN
        RAISE EXCEPTION
          'REFUS : % atome(s) réclamé(s) par deux cantons du même décret. '
          'Rien n''est posé — la lecture est à reprendre.', n;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5. La pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atome, unit_id, 'canton',
           :'borne_basse'::date, :'borne_haute'::date
    FROM   y67_pose
    RETURNING membership_id
)
INSERT INTO y67_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '-- 5. posé'
SELECT count(*) AS rattachements FROM y67_trace WHERE quoi = 'membership';

\echo ''
\echo '   ce qui n''a PAS été posé, et pourquoi'
SELECT verdict, canton, communes, taux
FROM   y67_lien WHERE verdict <> 'resolu' ORDER BY verdict, canton;

\echo ''
\echo '   Ces cantons-là restent absents du jalon. C''est la règle de `60` :'
\echo '   mieux vaut un canton absent qu''un canton faux, puisqu''aucune recette'
\echo '   interne ne saurait distinguer le second d''un vrai.'

-- ---------------------------------------------------------------------------
-- 6. Recette
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 6. recette : le département répond-il maintenant au 1er juin 1968 ?'
SELECT count(DISTINCT m.unit_id) AS cantons,
       count(*)                  AS rattachements
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
WHERE  m.niveau = 'canton' AND u.dep = :'dep'
  AND  m.periode @> DATE '1968-06-01';

\echo ''
\echo '   aucun chevauchement introduit (la contrainte l''aurait refusé, mais'
\echo '   on le redit ici pour que la recette soit lisible sans la connaître) :'
SELECT count(*) AS chevauchements
FROM   membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id
      AND a.periode && b.periode
WHERE  a.niveau = 'canton';

\echo ''
\echo '============================================================'
\echo ' Fait. Les Yvelines de 1968 viennent du décret de 1967,'
\echo ' faute de fascicule — et la date d''effet, elle, est un fait.'
\echo '============================================================'
-- fin du § 74
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 87 — ancien 87_seine_canton_1954.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e87
-- ============================================================================
-- histgis — seine_idf.sql § 87 : quatre communes de la Seine rendues au
-- jalon cantonal de 1954
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour le \copy
--   psql -d histgis -v etape=87 -f sql/seine_idf.sql              -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=87 -f sql/seine_idf.sql
--
-- CE QUE CE FICHIER RÉPARE
-- ========================
-- La planche cantonale de 1954 porte 22 cantons pour la Seine et 76 des
-- 80 communes de banlieue. Quatre manquent : **Choisy-le-Roi, Noisy-le-Sec,
-- Sceaux, Villejuif**. Ce n'est pas un trou de la source — les quatre sont sur
-- le fascicule, avec leur code d'arrondissement et de canton. C'est
-- l'extraction qui les a laissées tomber, sur des noms qu'elle n'a pas su
-- apparier : `Choisy-ic-Roi`, `Nolsy-ie-Sec`, `SCEAUX` (en capitales, seule
-- ligne du département dans ce style), `Vitejuit`.
--
-- Trois des quatre sont les CHEFS-LIEUX des cantons qui portent leur nom. La
-- quatrième, Choisy-le-Roi, se lit `3 08`, c'est-à-dire canton d'Ivry-sur-Seine.
--
-- POURQUOI CE N'EST PAS UN JUGEMENT
-- ==================================
-- La page 758 du fascicule porte DEUX écritures du même fait : la nomenclature
-- des 42 cantons du département en tête de page, et le tableau de population
-- commune par commune. Pour Noisy-le-Sec, Sceaux et Villejuif les deux
-- écritures donnent le même code. Pour Choisy-le-Roi seul le tableau le donne,
-- et la nomenclature confirme seulement que `08` est le canton d'Ivry.
--
-- Le détail des lectures est dans `cog1954/correctif_seine_1954.csv`, avec la
-- ligne OCR brute de chacune. *Un correctif dont on ne peut pas relire la
-- pièce n'est pas un correctif, c'est une opinion.*
--
-- CE QUE ÇA DÉBLOQUE
-- ==================
-- Les circonscriptions de la Seine de 1945 à 1958 se définissent PAR CANTON
-- (loi du 5 octobre 1946). Sans ces quatre-là, `88` poserait une division
-- trouée à 76 communes sur 80 — mesuré par `circo/banc_seine.py`.
--
-- BORNES
-- ======
-- Celles de `68` mot pour mot : [1954-01-01, 1955-01-01). Ce fichier ajoute des
-- rattachements au jalon existant, il n'en étend pas la portée.
--
-- Réversible : `seine_canton_trace`, section 4.
-- Prérequis : `recensements.sql § 68` joué.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit
                    WHERE niveau = 'canton' AND dep = '75'
                      AND nom = 'Sceaux') THEN
        RAISE EXCEPTION E'Le jalon cantonal de 1954 n''est pas en base.\n'
            '  psql -d histgis -1 -v etape=68 -f sql/recensements.sql';
    END IF;
END $$;

-- La trace se crée AVANT les recettes, et non dans la branche qui pose.
-- PostgreSQL résout les noms de tables au moment de l'analyse : un
-- `to_regclass(...) IS NULL OR NOT EXISTS (SELECT … FROM la_trace)` ne protège
-- rien du tout, il échoue à la planification. *Une garde qui suppose une
-- évaluation paresseuse d'un nom de relation n'est pas une garde.*
-- Une table de trace vide n'est pas une donnée : la créer à blanc ne pose rien.
CREATE TABLE IF NOT EXISTS seine_canton_trace (
    cle text PRIMARY KEY,
    pose_le timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS sc_src;
CREATE TEMP TABLE sc_src (
    insee               char(5),
    commune             text,
    arr                 smallint,
    canton              smallint,
    canton_nom          text,
    page                int,
    lecture_tableau     text,
    lecture_nomenclature text,
    ligne_brute         text
);
\copy sc_src FROM 'cog1954/correctif_seine_1954.csv' WITH (FORMAT csv, HEADER true)

-- ---------------------------------------------------------------------------
-- 1. Résolution : l'atome par le code INSEE, le canton par son nom en base
--
-- Le nom du canton n'est pas apparié de loin : les quatre noms cités sont
-- ceux que `68` a posés, à la lettre. Une ligne qui ne résout pas sort en
-- recette 2 et le garde-fou arrête tout.
--
-- `NOT a.fraction` — CORRIGÉ LE 6 SEPTEMBRE 2026, PREMIER JEU
-- ============================================================
-- Le premier écrit joignait sur le seul `insee_geofla`. Il a rendu SIX lignes
-- pour quatre communes : Villejuif possède trois atomes, `40231` et deux
-- fractions `40231#9427` et `40231#9448`, héritées d'un partage cantonal de
-- 1870-1940. *Un code INSEE ne désigne pas un atome, il désigne une commune.*
--
-- La convention à suivre n'est pas une invention : `68` pose UN atome par
-- commune, et ne fabrique une fraction `atome#canton` que si la commune est
-- multicantonale À 1954 — aucune ne l'est dans la Seine. Les deux fractions de
-- Villejuif ne sont d'ailleurs dessinées à aucune date : l'export du 75 ne
-- contient aucun atome à `#`, pas même en 1870.
--
-- Les fractions écartées sont listées en recette 1 bis, pour que le choix se
-- lise au lieu de se subir.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS sc_pose;
CREATE TEMP TABLE sc_pose AS
SELECT s.insee, s.commune, s.canton_nom, s.lecture_tableau,
       s.lecture_nomenclature, s.page,
       a.atom_id, u.unit_id
  FROM sc_src s
  LEFT JOIN atom a ON a.insee_geofla = s.insee AND NOT a.fraction
  LEFT JOIN unit u ON u.niveau = 'canton' AND u.dep = '75'
                  AND u.nom = s.canton_nom;

\echo ''
\echo '=== 1. Ce que le correctif propose ==='
SELECT commune, canton_nom, lecture_tableau AS tableau,
       coalesce(lecture_nomenclature, '') AS nomenclature,
       page, atom_id, unit_id
  FROM sc_pose ORDER BY commune;

\echo ''
\echo '=== 1 bis. Les fractions ecartees, et a qui elles appartiennent ==='
SELECT s.commune, a.atom_id, a.cassini, a.com_act
  FROM sc_src s JOIN atom a ON a.insee_geofla = s.insee AND a.fraction
 ORDER BY 1, 2;
-- Attendu au 6 septembre 2026 : les deux fractions de Villejuif, et rien
-- d'autre. Une fraction NEUVE qui apparaitrait ici serait a comprendre avant
-- de rejouer : elle voudrait dire qu'une commune de la Seine est devenue
-- multicantonale quelque part dans la base.

\echo ''
\echo '=== 2. Garde-fou : tout resout-il, et une seule fois ? ==='
SELECT count(*)                                   AS lignes,
       count(*) FILTER (WHERE atom_id IS NULL)    AS atomes_introuvables,
       count(*) FILTER (WHERE unit_id IS NULL)    AS cantons_introuvables,
       count(*) - count(DISTINCT insee)           AS insee_en_double
  FROM sc_pose;
-- Attendu : 4, 0, 0, 0.  Le dernier chiffre est celui qui manquait au premier
-- jeu : il valait 2, et le fichier a pose six rattachements pour quatre
-- communes sans que rien ne proteste.

\echo ''
\echo '=== 3. Garde-fou : ces atomes sont-ils bien SANS canton en 1954 ? ==='
-- Si une ligne sort, le correctif remplacerait un rattachement au lieu d'en
-- combler l'absence, et il faut comprendre lequel avant d'aller plus loin.
SELECT p.commune, u.nom AS canton_deja_pose, m.valid_from, m.valid_to
  FROM sc_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(DATE '1954-01-01',
                                              DATE '1955-01-01', '[)')
  JOIN unit u ON u.unit_id = m.unit_id
 WHERE NOT EXISTS (SELECT 1 FROM seine_canton_trace t
                    WHERE t.cle = m.membership_id::text)
 ORDER BY 1;
-- Attendu : aucune ligne.
--
-- Le `NOT EXISTS` est le pendant, du côté DIAGNOSTIC, du retrait de trace que
-- fait la pose. Sans lui, ce fichier relancé à blanc après un passage voit ses
-- PROPRES rattachements et annonce quatre conflits — ce qui est arrivé le
-- 6 septembre 2026 et n'a alarmé personne uniquement parce que la cause était
-- connue. *Un diagnostic qui compte l'ouvrage du fichier parmi les obstacles
-- du fichier ne prévient de rien, il crie au loup.*

\if :{?appliquer}

-- Retirer son propre passage AVANT de juger de ce qui reste — la leçon de `55`.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM seine_canton_trace t
                WHERE t.cle = m.membership_id::text);
TRUNCATE seine_canton_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM sc_pose
     WHERE atom_id IS NULL OR unit_id IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION '% ligne(s) du correctif ne resolvent pas. Voir la '
            'recette 2.', n;
    END IF;

    SELECT count(*) - count(DISTINCT insee) INTO n FROM sc_pose;
    IF n > 0 THEN
        RAISE EXCEPTION '% commune(s) du correctif resolvent vers plusieurs '
            'atomes. Un code INSEE ne designe pas un atome. Voir les recettes '
            '1 bis et 2.', n;
    END IF;

    SELECT count(*) INTO n
      FROM sc_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(DATE '1954-01-01',
                                                  DATE '1955-01-01', '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'Ces atomes ont deja un canton en 1954 : % '
            'rattachement(s). Ce fichier COMBLE, il ne remplace pas. Voir la '
            'recette 3.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', DATE '1954-01-01', DATE '1955-01-01'
      FROM sc_pose
    RETURNING membership_id
)
INSERT INTO seine_canton_trace (cle)
SELECT membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 4. Pose ==='
SELECT count(*) AS rattachements_poses FROM seine_canton_trace;

\echo ''
\echo '=== 5. Recette : la Seine est-elle entiere au canton en 1954 ? ==='
-- 80 communes de banlieue, 22 cantons, aucune absente. C'est la recette que
-- `circo/banc_seine.py` mesure hors base ; elle doit rendre le meme chiffre.
SELECT count(DISTINCT a.atom_id) AS communes_avec_canton,
       count(DISTINCT m.unit_id) AS cantons
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> DATE '1954-06-01'
  JOIN unit u ON u.unit_id = m.unit_id AND u.dep = '75'
 WHERE a.insee_geofla ~ '^(92|93|94)';
-- Attendu : 80 et 22.

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 87
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 88 — ancien 88_seine_circo_1945_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e88
-- ============================================================================
-- histgis — seine_idf.sql § 88 : la banlieue de la Seine entre dans
-- la couche circonscriptions
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour le \copy
--   python3 circo/banc_seine.py                                 -- le banc
--   psql -d histgis -v etape=88 -f sql/seine_idf.sql         -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=88 -f sql/seine_idf.sql
--
-- LE TROU, ET SA CAUSE
-- ====================
-- De 1870 à 1940 le département de la Seine est entier sur la carte : cent
-- atomes, Paris et ses quatre-vingts communes de banlieue. À partir de 1945 il
-- se réduit à Paris. La cause n'est pas la géométrie — les quatre-vingts
-- communes sont en base, dessinées, vivantes — c'est qu'elles n'ont plus AUCUN
-- rattachement circo. La seule source qui porte le 75 hors 1870-1940 est
-- `paris_decoupage.xlsx`, et elle est intra-muros par quartier.
--
-- CE QUE CE FICHIER POSE
-- ======================
--   1945-1958   3 circonscriptions   4e, 5e, 6e de la Seine
--   1958-1968  24 circonscriptions   32e à 55e de la Seine
--
-- Paris garde les siennes, posées par `55` : 1re à 3e en 1945-1958, 1re à 31e
-- en 1958-1986. Ce fichier ne touche à aucune.
--
-- LES DEUX TEXTES, ET CE QU'ILS ONT DE COMMUN
-- ============================================
-- Les deux découpages se définissent PAR CANTON — c'est exactement ce qui
-- bloquait nationalement le découpage de 1958 (`histgis-trou-cantonal`). Mais
-- le trou n'en est plus un depuis `66`-`69` : le jalon de 1954 donne les
-- 22 cantons de la Seine et leur composition communale.
--
--   * **1945-1958** — loi n° 46-2151 du 5 octobre 1946 (JORF du 8 octobre
--     1946), découpage déjà en vigueur aux constituantes du 21 octobre 1945 et
--     du 2 juin 1946. Trois circonscriptions de banlieue, 22 cantons en tout,
--     scrutin de LISTE à la proportionnelle.
--   * **1958-1968** — ordonnance n° 58-945 du 13 octobre 1958, tableau n° 1.
--     Vingt-quatre circonscriptions de banlieue, uninominal à deux tours ;
--     dix-sept sont énoncées en communes, sept en cantons.
--
-- LE CONTRÔLE QUI DÉCIDE, ET IL EST INDÉPENDANT
-- ==============================================
-- Les 22 cantons cités par la loi de 1946 sont, nom pour nom, les 22 cantons
-- que le fascicule du recensement de 1954 nomme pour la Seine. Ni un de plus,
-- ni un de moins. **Deux sources qui n'ont jamais été mises en contact** — un
-- texte électoral d'un côté, un dénombrement de l'autre, douze ans d'écart.
-- Et les 7 cantons de 1958 sont un sous-ensemble strict des 22.
--
-- Mesuré hors base par `circo/banc_seine.py` :
--
--     cantons cités par 1946 : 22 ; par 1958 : 7 ; en base à 1954 : 22
--       1946 == base 1954 ...... OUI
--       1958 inclus dans 1946 .. OUI
--     1945-1958    3 circos  80/80 communes  absentes 0  doubles 0
--     1958-1968   24 circos  80/80 communes  absentes 0  doubles 0
--
-- L'HYPOTHÈSE QUI PORTE TOUT, ET ELLE SE DIT
-- ===========================================
-- La composition communale des cantons n'est connue qu'à 1954. Ce fichier la
-- projette sur 1945-1958 et sur 1958-1968. **C'est une hypothèse de stabilité
-- cantonale, pas une lecture.** Ce qui la soutient : les 22 cantons de 1946 et
-- ceux de 1954 coïncident, et les 7 cantons de 1958 en font partie — la
-- NOMENCLATURE est donc stable de 1946 à 1958. Ce qui ne la soutient pas :
-- rien ne dit qu'une commune n'a pas changé de canton dans l'intervalle, et
-- l'annexe VII de Gaudillère compte trente créations cantonales entre 1954
-- et 1968 pour la France entière.
--
-- Les dix-sept circonscriptions de 1958 énoncées en communes ne dépendent PAS
-- de cette hypothèse : elles nomment leurs communes. Sur les 80 communes,
-- 57 sont posées par leur nom propre et 23 par un canton.
--
-- LES BORNES
-- ==========
--   [1945-01-01, 1958-01-01)   comme les circonscriptions parisiennes de `55`
--   [1958-01-01, 1968-01-01)   la Seine meurt le 1er janvier 1968
--
-- La seconde borne n'est pas celle de Paris. Les unités parisiennes de `55`
-- courent jusqu'au 24 novembre 1986 ; celles-ci s'arrêtent à la dissolution du
-- département par la loi du 10 juillet 1964, effective au 1er janvier 1968.
-- **Les législatives de mars 1967 se sont tenues dans ces circonscriptions-là**
-- — c'est pourquoi la borne est 1968 et non 1967.
--
-- CE QUI RESTE OUVERT APRÈS CE FICHIER
-- =====================================
--   * **1941-1945** — l'Occupation, rien de transcrit, ni pour Paris ni pour
--     la banlieue.
--   * **1968-1985** — la banlieue passe aux 92, 93 et 94, qui n'ont aucune
--     couche circo. Ce fichier ne la suit pas.
--   * **1815-1869** — les 80 communes n'ont ni rattachement ni géométrie sur
--     la carte. Autre chantier, autre source.
--
-- Réversible : `seine_circo_trace`, section 6.
-- Prérequis : `recensements.sql § 68` et `seine_idf.sql § 87` joués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
DECLARE n_atomes bigint; n_communes bigint;
BEGIN
    SELECT count(DISTINCT a.atom_id), count(DISTINCT a.insee_geofla)
      INTO n_atomes, n_communes
      FROM atom a
      JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                       AND m.periode @> DATE '1954-06-01'
      JOIN unit u ON u.unit_id = m.unit_id AND u.dep = '75'
     WHERE a.insee_geofla ~ '^(92|93|94)';
    IF n_communes < 80 THEN
        RAISE EXCEPTION E'Le jalon cantonal de 1954 ne couvre que % des '
            '80 communes de la Seine.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=87 -f sql/seine_idf.sql',
            n_communes;
    END IF;
    -- Le second garde-fou est celui qui manquait au premier jeu : la planche
    -- doit tenir UN atome par commune. Si elle en tient deux, `87` a ete joue
    -- dans sa version d'avant le 6 septembre et il faut le rejouer — il retire
    -- sa propre trace, donc le rejeu est propre.
    IF n_atomes <> n_communes THEN
        RAISE EXCEPTION E'La planche cantonale de 1954 tient % atomes pour % '
            'communes. Un code INSEE ne designe pas un atome.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=87 -f sql/seine_idf.sql',
            n_atomes, n_communes;
    END IF;
END $$;

-- La trace se crée AVANT les recettes : PostgreSQL résout les noms de tables
-- à l'analyse, donc une garde `to_regclass(...) IS NULL OR …` échoue à la
-- planification au lieu de court-circuiter. Une trace vide ne pose rien.
CREATE TABLE IF NOT EXISTS seine_circo_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS se_src;
CREATE TEMP TABLE se_src (
    division text, circo int, libelle text, type text, jeton text,
    insee text, source text
);
\copy se_src FROM 'circo/seine_circo.csv' WITH (FORMAT csv, HEADER true)

-- ---------------------------------------------------------------------------
-- 1. Les deux divisions et leurs bornes
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS se_periode;
CREATE TEMP TABLE se_periode (
    division text PRIMARY KEY, du date, au date, regime text, prefixe text
);
INSERT INTO se_periode VALUES
    ('1945-1958', DATE '1945-01-01', DATE '1958-01-01', 'liste',      'V1945_1958#'),
    ('1958-1968', DATE '1958-01-01', DATE '1968-01-01', 'uninominal', 'S1958_1968#');
-- Le préfixe de 1945 est celui de `55` : même division, mêmes bornes, les
-- circonscriptions 4 à 6 continuent la série 1 à 3 de Paris. Celui de 1958 est
-- neuf — `S` pour Seine — parce que les bornes DIFFÈRENT de celles de Paris.
-- *Deux unités qui ne vivent pas le même temps ne partagent pas une série.*

-- ---------------------------------------------------------------------------
-- 2. Le nom du canton dans le texte, et son nom en base
--
-- Deux écarts seulement, tous deux dus au texte de 1946 qui donne le nom long
-- du chef-lieu. Ils sont écrits ici, un par un, plutôt que rattrapés par une
-- ressemblance : *un appariement flou qui réussit ne se distingue pas d'un
-- appariement flou qui se trompe.*
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS se_alias;
CREATE TEMP TABLE se_alias (jeton text PRIMARY KEY, nom_base text);
INSERT INTO se_alias VALUES
    ('Charenton-le-Pont',   'Charenton'),
    ('Montreuil-sous-Bois', 'Montreuil');

-- ---------------------------------------------------------------------------
-- 3. Le référentiel : la planche cantonale de la Seine au 1er juin 1954
--
-- CORRIGÉ LE 6 SEPTEMBRE 2026, PREMIER JEU
-- =========================================
-- Le premier écrit résolvait les jetons « commune » sur le seul
-- `insee_geofla`. Il rendait **105 atomes pour 57 communes** en 1958 et 82 en
-- 1945 : les deux divisions ne couvraient pas le même territoire, et la
-- recette de couverture — qui déduisait elle aussi son lot de `insee_geofla` —
-- annonçait 82/82 sans rien voir.
--
-- *Un code INSEE ne désigne pas un atome, il désigne une commune.* Villejuif
-- en possède trois : `40231` et deux fractions héritées d'un partage cantonal
-- de 1870-1940, que l'export ne dessine à aucune date.
--
-- D'où un référentiel UNIQUE pour les deux divisions et pour la recette : les
-- atomes que la Seine rattache à l'un de ses cantons au 1er juin 1954. Il vaut
-- pour trois raisons :
--
--   * il vient de `68` et de `87`, donc du recensement de 1954 — jamais de la
--     transcription qu'il sert à éprouver ;
--   * `68` pose UN atome par commune, et ne fabrique une fraction que si la
--     commune est multicantonale à 1954, ce qu'aucune n'est ici ;
--   * il est le même pour les jetons « canton » et pour les jetons
--     « commune », donc les deux divisions couvrent le même sol par
--     construction.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS se_lot;
CREATE TEMP TABLE se_lot AS
SELECT DISTINCT a.atom_id, a.insee_geofla AS insee, m.unit_id AS canton_id
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> DATE '1954-06-01'
  JOIN unit u ON u.unit_id = m.unit_id AND u.dep = '75'
 WHERE a.insee_geofla ~ '^(92|93|94)';
CREATE INDEX se_lot_insee_idx ON se_lot (insee);

DROP TABLE IF EXISTS se_ligne;
CREATE TEMP TABLE se_ligne AS
-- 3a. les jetons « commune » : le code INSEE désigne la commune, le
--     référentiel désigne son atome
SELECT s.division, s.circo, s.type, s.jeton, l.atom_id
  FROM se_src s
  JOIN se_lot l ON l.insee = s.insee
 WHERE s.type = 'commune'
UNION ALL
-- 3b. les jetons « canton » : la composition communale au 1er juin 1954
SELECT s.division, s.circo, s.type, s.jeton, l.atom_id
  FROM se_src s
  JOIN unit u ON u.niveau = 'canton' AND u.dep = '75'
             AND u.nom = coalesce((SELECT nom_base FROM se_alias al
                                    WHERE al.jeton = s.jeton), s.jeton)
  JOIN se_lot l ON l.canton_id = u.unit_id
 WHERE s.type = 'canton';

DROP TABLE IF EXISTS se_pose;
CREATE TEMP TABLE se_pose AS
SELECT DISTINCT l.division, l.circo, l.atom_id,
       p.du, p.au, p.regime,
       p.prefixe || l.circo AS unit_id,
       extract(year FROM p.du)::int AS segment
  FROM se_ligne l JOIN se_periode p ON p.division = l.division;

\echo ''
\echo '=== 1. Ce que la source donne ==='
SELECT division, count(DISTINCT circo) AS circos,
       count(DISTINCT atom_id) AS communes,
       count(*) FILTER (WHERE type = 'canton') AS jetons_canton,
       count(*) FILTER (WHERE type = 'commune') AS jetons_commune
  FROM se_ligne GROUP BY division ORDER BY division;
-- Attendu : 1945-1958  3 circos  80 communes
--           1958-1968 24 circos  80 communes

\echo ''
\echo '=== 2. Garde-fou : tout jeton resout-il ? ==='
SELECT s.division, s.circo, s.type, s.jeton
  FROM se_src s
 WHERE NOT EXISTS (SELECT 1 FROM se_ligne l
                    WHERE l.division = s.division AND l.circo = s.circo
                      AND l.jeton = s.jeton)
 ORDER BY 1, 2, 4;
-- Attendu : aucune ligne.

\echo ''
\echo '=== 3. Recette de couverture : chaque division partitionne-t-elle ? ==='
-- Une commune absente est un trou sur la carte ; une commune double est une
-- superposition. Les deux se comptent, aucune ne se tolère.
-- Le lot attendu ne se déduit PAS de la transcription — il viendrait alors de
-- ce qu'on cherche à éprouver. C'est `se_lot`, la planche cantonale de 1954.
WITH vu AS (SELECT division, atom_id, count(DISTINCT circo) AS n
              FROM se_ligne WHERE atom_id IN (SELECT atom_id FROM se_lot)
             GROUP BY 1, 2)
SELECT p.division,
       (SELECT count(*) FROM se_lot)             AS attendues,
       count(*) FILTER (WHERE v.n >= 1)          AS couvertes,
       count(*) FILTER (WHERE v.n > 1)           AS doubles,
       (SELECT count(DISTINCT l.atom_id) FROM se_ligne l
         WHERE l.division = p.division
           AND l.atom_id NOT IN (SELECT atom_id FROM se_lot)) AS hors_lot
  FROM se_periode p LEFT JOIN vu v ON v.division = p.division
 GROUP BY p.division ORDER BY p.division;
-- Attendu : 80, 80, 0, 0 sur les deux lignes.
-- `hors_lot` est la colonne qui manquait : elle compte les atomes que la
-- transcription atteint SANS que la planche de 1954 les connaisse. Au premier
-- jeu elle aurait valu 48, et le defaut se serait vu tout de suite.

\echo ''
\echo '=== 4. Garde-fou : ces periodes sont-elles VIDES pour la banlieue ? ==='
-- Si une ligne sort, ce fichier remplacerait de la donnee existante au lieu de
-- combler, et il faut s'arreter pour comprendre laquelle.
SELECT p.division, count(*) AS rattachements_deja_presents
  FROM se_periode p
  JOIN membership m ON m.niveau = 'circo'
                   AND m.periode && daterange(p.du, p.au, '[)')
  JOIN atom a ON a.atom_id = m.atom_id
 WHERE a.atom_id IN (SELECT atom_id FROM se_ligne)
   AND NOT EXISTS (SELECT 1 FROM seine_circo_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle = m.membership_id::text)
 GROUP BY p.division ORDER BY p.division;
-- Attendu : aucune ligne.
--
-- Le `NOT EXISTS` est le pendant, du côté DIAGNOSTIC, du retrait de trace que
-- fait la pose : relancé à blanc après un passage, ce fichier verrait sinon
-- ses propres 160 rattachements et se dénoncerait lui-même.

\if :{?appliquer}

-- Retirer son propre passage AVANT de juger de ce qui reste — la leçon de `55`.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM seine_circo_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM seine_circo_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE seine_circo_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n
      FROM se_src s
     WHERE NOT EXISTS (SELECT 1 FROM se_ligne l
                        WHERE l.division = s.division AND l.circo = s.circo
                          AND l.jeton = s.jeton);
    IF n > 0 THEN
        RAISE EXCEPTION '% jeton(s) de la transcription ne resolvent pas. '
            'Voir la recette 2.', n;
    END IF;

    SELECT count(DISTINCT atom_id) INTO n
      FROM se_ligne WHERE atom_id NOT IN (SELECT atom_id FROM se_lot);
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) atteints par la transcription sont '
            'inconnus de la planche cantonale de 1954. Voir la recette 3, '
            'colonne hors_lot.', n;
    END IF;

    SELECT count(*) INTO n FROM (
        SELECT division FROM se_ligne GROUP BY division
         HAVING count(DISTINCT atom_id) <> 80) x;
    IF n > 0 THEN
        RAISE EXCEPTION 'Une division ne couvre pas les 80 communes de la '
            'Seine. Voir la recette 3.';
    END IF;

    SELECT count(*) INTO n FROM (
        SELECT division, atom_id FROM se_ligne GROUP BY 1, 2
         HAVING count(DISTINCT circo) > 1) x;
    IF n > 0 THEN
        RAISE EXCEPTION '% commune(s) dans deux circonscriptions a la meme '
            'date. Voir la recette 3.', n;
    END IF;

    SELECT count(*) INTO n
      FROM se_periode p
      JOIN membership m ON m.niveau = 'circo'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE m.atom_id IN (SELECT atom_id FROM se_ligne);
    IF n > 0 THEN
        RAISE EXCEPTION 'Ces periodes ne sont pas vides pour la banlieue : % '
            'rattachement(s) deja presents. Ce fichier COMBLE, il ne remplace '
            'pas. Voir la recette 4.', n;
    END IF;
END $$;

-- `provisoire = true` : la composition cantonale est projetée depuis 1954, pas
-- lue à la date. Le marqueur porte cette réserve, et il n'y a pas de raison de
-- le retirer tant qu'un second jalon cantonal ne l'aura pas confirmée.
WITH u AS (
    SELECT DISTINCT unit_id, circo, segment, division, regime FROM se_pose
), ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT u.unit_id, 'circo', '75', '75-' || u.circo,
           u.regime, u.segment,
           'Seine ' || u.circo || 'e circonscription (' || u.division || ')',
           true
      FROM u
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO seine_circo_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT p.unit_id, 'Seine ' || p.circo || 'e circonscription',
       p.du, p.au
  FROM se_pose p
 WHERE EXISTS (SELECT 1 FROM seine_circo_trace t
                WHERE t.quoi = 'unit' AND t.cle = p.unit_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT DISTINCT atom_id, unit_id, 'circo', du, au FROM se_pose
    RETURNING membership_id
)
INSERT INTO seine_circo_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM seine_circo_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 6. La Seine, de 1870 a 1967 : le departement est-il entier ? ==='
-- Cent atomes de 1870 a 1940 : vingt arrondissements et quatre-vingts
-- communes. A partir de 1945 Paris passe au quartier, donc 80 + 80 = 160.
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (
           WHERE a.insee_geofla ~ '^(92|93|94)') AS banlieue,
       count(DISTINCT m.atom_id) FILTER (
           WHERE a.insee_geofla !~ '^(92|93|94)') AS paris,
       count(DISTINCT m.unit_id) AS circos
  FROM (VALUES ('1875-06-01'::date), ('1900-06-01'), ('1935-06-01'),
               ('1943-06-01'), ('1950-06-01'), ('1956-06-01'),
               ('1960-06-01'), ('1967-06-01'), ('1970-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo'
                  AND u.dep = '75'
  LEFT JOIN atom a ON a.atom_id = m.atom_id
 WHERE u.unit_id IS NOT NULL
 GROUP BY d ORDER BY d;
-- Attendu : banlieue = 80 a 1875, 1900, 1935, 1950, 1956, 1960 et 1967.
-- 1943 ne rend AUCUNE ligne — l'Occupation, rien de transcrit. 1970 rend une
-- ligne a banlieue = 0 : la Seine n'existe plus, Paris garde ses quartiers.
-- Une banlieue entre 1 et 79 serait le defaut a chercher.

\echo ''
\echo '=== 7. Aucun atome dans deux circos a la meme date, France entiere ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 88
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 89 — ancien 89_seine_annexees_1860.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e89
-- ============================================================================
-- histgis — seine_idf.sql § 89 : les onze communes que Paris a mangées
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour le \copy
--   psql -d histgis -v etape=89 -f sql/seine_idf.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=89 -f sql/seine_idf.sql
--
-- POURQUOI CE FICHIER EXISTE
-- ==========================
-- Avant 1860 le département de la Seine compte onze communes de plus que la
-- base n'en connaît : Auteuil, Batignolles-Monceau, Belleville, Bercy,
-- Charonne, Grenelle, La Chapelle, La Villette, Montmartre, Passy et
-- Vaugirard. La loi du 16 juin 1859 les supprime au profit de Paris.
--
-- Elles forment une couronne continue entre le Paris de Vasserot et la
-- banlieue. **Sans elles, aucune date d'avant 1860 ne peut être complète** :
-- il resterait un anneau vide de quarante kilomètres carrés autour du centre.
--
-- CE QU'IL POSE, ET RIEN DE PLUS
-- ===============================
-- Onze atomes et leur géométrie ANR. **Aucun rattachement** : ce fichier ne
-- dit pas à quelle circonscription elles appartenaient, seulement qu'elles
-- existaient et où. L'attribution est le travail de `90` et de ses suites.
--
-- L'IDENTIFIANT N'EST PAS INVENTÉ
-- ================================
-- `82` a établi que **`id_com` d'ANR EST l'identifiant Cassini**, la clé que
-- `atom.cassini` porte depuis le premier chargement. Les onze atomes prennent
-- donc leur `atom_id` de leur Cassini, comme toute commune ordinaire de la
-- base. Aucun des onze n'existe déjà — TRF-GIS commence en 1870 et elles sont
-- mortes en 1860 — et la recette 2 le vérifie plutôt que de le supposer.
--
-- `insee_geofla` reste NULL : elles n'ont pas de code INSEE, n'ayant jamais
-- existé sous ce système. `com_act = 3`, la valeur que TRF-GIS réserve aux
-- communes anciennes d'avant 1943.
--
-- CE QUE LA SOURCE DONNE, MESURÉ HORS BASE
-- =========================================
-- Douze fenêtres pour onze communes, sans une variante et sans un
-- recouvrement (`circo/seine_annexees_1860.csv`) :
--
--     Auteuil, Belleville, Bercy, Charonne, La Chapelle, La Villette,
--     Montmartre, Passy .................... [1790, 1859)
--     Batignolles-Monceau, Grenelle ........ [1830, 1859)   créées en 1830
--     Vaugirard ............................ [1790, 1830) puis [1830, 1859)
--
-- Batignolles-Monceau naît de Clichy et Grenelle de Vaugirard, toutes deux en
-- 1830 — ce qui explique la double fenêtre de Vaugirard, et pourquoi la Seine
-- compte 79 communes en 1815 et 81 en 1830. *ANR est cohérent avec lui-même
-- sur ce point, et personne ne le lui avait demandé.*
--
-- L'ÉCART D'UN AN, DÉCLARÉ
-- =========================
-- ANR ferme les onze en **1859**. La loi est du 16 juin 1859 et prend effet le
-- **1er janvier 1860**. Une année les sépare, pendant laquelle ANR donne déjà
-- à Paris sa forme agrandie (`1860_0A/0B/0C`, fenêtre [1859, 1860)).
--
-- Ce fichier suit ANR, parce que la géométrie est ce qu'il pose : une vie qui
-- courrait jusqu'en 1860 aurait une année sans polygone, et
-- `carte_partition_atome` ne dessinerait rien. **Toute division posée plus
-- tard sur 1852-1859 devra donc se fermer au 1er janvier 1859**, et le dire.
--
-- Réversible : `seine_annexees_trace`, section 5.
-- Prérequis : la table de transit `anr_commune` chargée (voir `sql/JOUER_82.md`).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.anr_commune') IS NULL THEN
        RAISE EXCEPTION E'Table histgis.anr_commune absente.\n'
            '  Recharger la couche geometries_only_processed du GeoPackage ANR\n'
            '  avec ogr2ogr — la commande exacte est dans sql/JOUER_82.md.';
    END IF;
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION E'atom_geom_anr absente.\n'
            '  psql -d histgis -1 -v etape=82 -f sql/anr.sql';
    END IF;
END $$;

DROP TABLE IF EXISTS sa_src;
CREATE TEMP TABLE sa_src (
    cassini  integer PRIMARY KEY,
    nom      text,
    debut    int,
    fin      int,
    fenetres text
);
\copy sa_src FROM 'circo/seine_annexees_1860.csv' WITH (FORMAT csv, HEADER true)

-- ---------------------------------------------------------------------------
-- 1. Ce que la source donne, confronté à la table de transit
--
-- La colonne `fenetres` du CSV est une LECTURE, faite hors base sur le
-- GeoPackage. `anr_commune` est la même donnée passée par ogr2ogr. Les deux
-- doivent dire la même chose ; si elles divergent, c'est la lecture qui a
-- tort et il faut la refaire, pas la contourner.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS sa_poly;
CREATE TEMP TABLE sa_poly AS
WITH brut AS (
    SELECT an.id_com::text                              AS id_com,
           an.poly_id,
           (nullif(an.startdt::text, ''))::numeric::int AS an_debut,
           (nullif(an.enddt::text,   ''))::numeric::int AS an_fin,
           coalesce(an.pseudo_t::boolean, false)        AS pseudo_t,
           ST_Multi(an.geom)                            AS geom
    FROM   anr_commune an
    JOIN   sa_src s ON s.cassini::text = an.id_com::text
    WHERE  an.geom IS NOT NULL
), bornes AS (
    SELECT * FROM brut
    WHERE  an_debut IS NOT NULL AND an_fin IS NOT NULL AND an_fin > an_debut
), arbitre AS (
    SELECT b.* FROM bornes b
    LEFT   JOIN anr_variante v ON v.poly_id = b.poly_id
    WHERE  v.poly_id IS NULL OR v.verdict = 'retenu'
)
SELECT DISTINCT ON (poly_id, md5(ST_AsBinary(geom)), an_debut, an_fin) *
  FROM arbitre
 ORDER BY poly_id, md5(ST_AsBinary(geom)), an_debut, an_fin;
-- Les trois règles sont celles de `82` — R1 fenêtre semi-ouverte non vide,
-- R3 variantes arbitrées, R2 doublons exacts. Recopiées et non appelées :
-- `82` les écrit dans un `INSERT`, pas dans une fonction. *Une règle recopiée
-- est une dette ; elle est déclarée ici plutôt que dissimulée.*

\echo ''
\echo '=== 1. Les onze communes, et ce qu ANR en dit ==='
SELECT s.nom, s.cassini,
       count(p.poly_id)                       AS fenetres_en_base,
       min(p.an_debut)                        AS debut,
       max(p.an_fin)                          AS fin,
       round((sum(ST_Area(p.geom)) / 1e6)::numeric, 2) AS km2_cumules,
       bool_or(p.pseudo_t)                    AS pseudo
  FROM sa_src s LEFT JOIN sa_poly p ON p.id_com = s.cassini::text
 GROUP BY s.nom, s.cassini ORDER BY s.nom;
-- Attendu : 1 fenêtre chacune sauf Vaugirard qui en a 2 ; aucun pseudo.

\echo ''
\echo '=== 2. Garde-fou : aucun de ces atomes n existe deja ==='
SELECT s.nom, s.cassini, a.atom_id, a.insee_geofla
  FROM sa_src s JOIN atom a ON a.atom_id = s.cassini::text OR a.cassini = s.cassini::text
 ORDER BY 1;
-- Attendu : aucune ligne. Une ligne voudrait dire que la base connaît déjà la
-- commune sous un autre nom, et ce fichier la dédoublerait.

\echo ''
\echo '=== 3. Garde-fou : la lecture hors base et la table de transit ==='
SELECT s.nom, s.debut AS lu_debut, min(p.an_debut) AS base_debut,
       s.fin AS lu_fin, max(p.an_fin) AS base_fin
  FROM sa_src s LEFT JOIN sa_poly p ON p.id_com = s.cassini::text
 GROUP BY s.nom, s.debut, s.fin
HAVING s.debut IS DISTINCT FROM min(p.an_debut)
    OR s.fin   IS DISTINCT FROM max(p.an_fin)
 ORDER BY 1;
-- Attendu : aucune ligne.

\if :{?appliquer}

CREATE TABLE IF NOT EXISTS seine_annexees_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- Retirer sa trace AVANT de juger de ce qui reste — la leçon de `55`. L'ordre
-- compte : la géométrie référence l'atome, elle part la première.
DELETE FROM atom_geom_anr g
 WHERE EXISTS (SELECT 1 FROM seine_annexees_trace t
                WHERE t.quoi = 'geom' AND t.cle = g.atom_id || '|' || g.periode::text);
DELETE FROM atom a
 WHERE EXISTS (SELECT 1 FROM seine_annexees_trace t
                WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
TRUNCATE seine_annexees_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n
      FROM sa_src s JOIN atom a
        ON a.atom_id = s.cassini::text OR a.cassini = s.cassini::text;
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) existent deja pour ces communes. Ce '
            'fichier CREE, il ne remplace pas. Voir la recette 2.', n;
    END IF;

    SELECT count(*) INTO n FROM sa_src s
     WHERE NOT EXISTS (SELECT 1 FROM sa_poly p WHERE p.id_com = s.cassini::text);
    IF n > 0 THEN
        RAISE EXCEPTION '% commune(s) sans aucun polygone dans anr_commune. '
            'Un atome sans geometrie ne se dessine nulle part. Voir la '
            'recette 1.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT s.cassini::text, s.cassini::text, false, 3, NULL FROM sa_src s
    RETURNING atom_id
)
INSERT INTO seine_annexees_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

WITH ins AS (
    INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t)
    SELECT p.id_com,
           daterange(make_date(p.an_debut, 1, 1), make_date(p.an_fin, 1, 1), '[)'),
           p.geom, p.poly_id, p.pseudo_t
      FROM sa_poly p
    RETURNING atom_id, periode
)
INSERT INTO seine_annexees_trace (quoi, cle)
SELECT 'geom', atom_id || '|' || periode::text FROM ins;

ANALYZE atom;
ANALYZE atom_geom_anr;

\echo ''
\echo '=== 4. Pose ==='
SELECT quoi, count(*) FROM seine_annexees_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 11 atomes, 12 geometries.

\echo ''
\echo '=== 5. Recette : la couronne se referme-t-elle ? ==='
-- Le test qui décide. À 1848 la Seine doit être pavée par 81 communes —
-- 69 de la banlieue actuelle, les 11 d'ici, et Paris. Ici on ne mesure que
-- les 80 non parisiennes : leur union doit valoir 441,56 km², chiffre mesuré
-- hors base sur le GeoPackage, et leur recouvrement mutuel doit être nul.
-- Le lot des 80 ne se déduit pas d'un préfixe de code INSEE : `92|93|94`
-- ramasserait les communes venues de Seine-et-Oise en 1968, qui n'ont jamais
-- été dans la Seine. Il se lit dans la planche cantonale de 1954, comme dans
-- `88` — les atomes que la Seine rattache à l'un de ses cantons — augmentée
-- des onze d'ici.
WITH lot AS (
    SELECT cassini::text AS atom_id FROM sa_src
    UNION
    SELECT DISTINCT m.atom_id
      FROM membership m
      JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton' AND u.dep = '75'
     WHERE m.niveau = 'canton' AND m.periode @> DATE '1954-06-01'
), a1848 AS (
    SELECT g.atom_id, g.geom
      FROM atom_geom_anr g
      JOIN lot l ON l.atom_id = g.atom_id
     WHERE g.periode @> DATE '1848-06-01'
)
SELECT count(*)                                             AS communes,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 2)   AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                            AS recouvrement_km2
  FROM a1848;
-- Attendu : 80 communes, 441,56 km2, recouvrement 0,001 km2.
-- Un ecart sur le nombre voudrait dire qu'une commune de Seine-et-Oise s'est
-- glissee dans le filtre `92|93|94` ; sur l'union, que la variante retenue
-- n'est pas celle mesuree hors base.

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 89
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 90 — ancien 90_seine_1848_banlieue.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e90
-- ============================================================================
-- histgis — seine_idf.sql § 90 : la limite déclarée par `57` est levée
--
--   psql -d histgis -v etape=90 -f sql/seine_idf.sql            -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=90 -f sql/seine_idf.sql
--
-- CE QUE `57` AVAIT ÉCRIT, ET QU'IL FAUT RELIRE
-- =============================================
-- > « La circonscription est le département de la SEINE, qui déborde largement
-- >   Paris : elle comprend les communes de la banlieue. **Nous ne posons que
-- >   sa part parisienne, faute d'atomes pour le reste avant 1870.** L'unité
-- >   porte donc un nom qui le dit, et sa géométrie n'est pas celle de la
-- >   circonscription réelle mais de ce que nous en connaissons. »
--
-- Ce fichier lève exactement cette limite, et rien d'autre. `57` reste vrai :
-- de 1848 à 1852 le département forme UNE circonscription, scrutin majoritaire
-- plurinominal départemental. Ce n'est pas une interpolation, c'est l'énoncé
-- du découpage. Ce qui manquait n'était pas la source, c'étaient les atomes.
--
-- CE QU'IL POSE
-- =============
-- Les 80 communes non parisiennes de la Seine vivantes en 1848, rattachées à
-- l'unité `L7501@1848` que `57` a créée :
--
--     69 communes de la banlieue actuelle
--     11 communes annexées à Paris en 1860, créées par `89`
--
-- Avec les 48 quartiers de Vasserot déjà posés par `57`, l'unité compte
-- **128 atomes**.
--
-- L'EXISTENCE EST ATTESTÉE, PAS SUPPOSÉE
-- =======================================
-- Le critère de pose est unique : **l'atome a un polygone ANR couvrant le
-- 1er juin 1848**. Rien d'autre. Ce n'est pas une commodité technique, c'est
-- la règle de fond — nous ne rattachons que ce dont l'existence à la date est
-- attestée par la source géométrique.
--
-- Onze communes de la banlieue actuelle sont donc écartées, et c'est ce qu'il
-- faut : Alfortville (1885), Bois-Colombes (1896), Cachan (1922), La
-- Garenne-Colombes (1910), Le Kremlin-Bicêtre (1896), Levallois-Perret (1866),
-- Les Lilas (1867), Malakoff (1883), Les Pavillons-sous-Bois (1905), Le
-- Perreux-sur-Marne (1887), Villeneuve-la-Garenne (1929). Elles n'existaient
-- pas en 1848.
--
-- *Sans ce critère, `carte_partition_atome` les dessinerait quand même — avec
-- leur forme de 2011, par le repli sur `atom_geom`. Une commune de 1929
-- dessinée en 1848 n'est pas une approximation, c'est une invention.*
--
-- CE QUE LE CHIFFRE DE 1848 VAUT, MESURÉ HORS BASE
-- =================================================
-- Sur le GeoPackage ANR, centroïdes testés contre l'emprise de la Seine :
--
--     1815 :  79 communes    69 + 9 annexées + Paris
--     1830 :  81             Batignolles-Monceau et Grenelle naissent
--     1848 :  81             identique
--     1859 :  70             l'annexion a eu lieu
--     1866 :  71             Levallois-Perret naît
--
-- **Aucune commune inconnue de la base n'apparaît**, hors les onze annexées.
-- Le recensement du territoire est donc complet : la Seine de 1848 est faite
-- de ces 81 objets et d'aucun autre. L'union des 80 non parisiennes vaut
-- 441,56 km² pour une Seine de 479,64.
--
-- LE NOM DE L'UNITÉ CHANGE, ET C'EST UNE MODIFICATION
-- ====================================================
-- `57` a nommé l'unité « Seine — scrutin de liste départemental (part
-- parisienne) ». La parenthèse dit une limite qui n'existe plus. Ce fichier la
-- retire — **c'est la seule donnée existante qu'il touche**, l'ancien libellé
-- est conservé dans la trace, et le retrait se défait avec le reste.
--
-- CE QUI RESTE OUVERT
-- ===================
--   * **1815-1848** — suffrage censitaire, l'unité est le collège
--     d'arrondissement et non la circonscription. `54` pose la part
--     parisienne ; la banlieue relève des collèges de Saint-Denis et de
--     Sceaux, à chercher.
--   * **1852-1859 et 1859-1870** — les circonscriptions du Second Empire.
--     `55` en pose la part parisienne (7, 8 puis 9 divisions) ; la banlieue
--     manque. Attention à la borne : ANR ferme les annexées en 1859, pas en
--     1860 (voir `89`).
--
-- Réversible : `seine_1848_trace`, section 5.
-- Prérequis : `paris.sql § 57` et `seine_idf.sql § 89` joués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set debut '1848-01-01'
\set fin   '1852-01-01'
\set unite 'L7501@1848'
\set nom_neuf 'Seine — scrutin de liste départemental'

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'L7501@1848') THEN
        RAISE EXCEPTION E'L''unite L7501@1848 n''existe pas.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=57 -f sql/paris.sql';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = '23671') THEN
        RAISE EXCEPTION E'Les communes annexees a Paris en 1860 n''existent pas.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=89 -f sql/seine_idf.sql';
    END IF;
END $$;

-- La trace se crée AVANT les recettes : PostgreSQL résout les noms de tables
-- à l'analyse, donc une garde `to_regclass(...) IS NULL OR …` échoue à la
-- planification au lieu de court-circuiter. Une trace vide ne pose rien.
CREATE TABLE IF NOT EXISTS seine_1848_trace (
    quoi text NOT NULL, cle text NOT NULL, valeur text,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- ---------------------------------------------------------------------------
-- 1. Le lot : les communes de la Seine hors Paris, et leur existence en 1848
--
-- Deux origines, aucune n'étant une liste écrite à la main :
--   * la planche cantonale de 1954 pour la banlieue actuelle, comme dans `88` ;
--   * les onze atomes que `89` a créés, reconnaissables à leur `com_act = 3`
--     et à leur absence de code INSEE.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS s48_lot;
CREATE TEMP TABLE s48_lot AS
SELECT a.atom_id, a.insee_geofla, 'banlieue actuelle'::text AS origine
  FROM atom a
 WHERE a.atom_id IN (
        SELECT DISTINCT m.atom_id FROM membership m
          JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton' AND u.dep = '75'
         WHERE m.niveau = 'canton' AND m.periode @> DATE '1954-06-01')
UNION ALL
SELECT a.atom_id, a.insee_geofla, 'annexee en 1860'
  FROM atom a
 WHERE a.atom_id IN ('1960','2924','3564','3719','8509','16141',
                     '8165','40600','23671','26284','39042');

DROP TABLE IF EXISTS s48_pose;
CREATE TEMP TABLE s48_pose AS
SELECT l.atom_id, l.origine, g.periode AS fenetre_anr
  FROM s48_lot l
  JOIN atom_geom_anr g ON g.atom_id = l.atom_id
                      AND g.periode @> DATE '1848-06-01';

\echo ''
\echo '=== 1. Qui est vivant en 1848, et qui ne l est pas ==='
SELECT l.origine,
       count(*)                                        AS dans_le_lot,
       count(p.atom_id)                                AS vivants_1848,
       count(*) - count(p.atom_id)                     AS pas_encore_nes
  FROM s48_lot l LEFT JOIN s48_pose p ON p.atom_id = l.atom_id
 GROUP BY l.origine ORDER BY 1;
-- Attendu : banlieue actuelle 80 -> 69 vivants, 11 pas encore nees
--           annexee en 1860    11 -> 11 vivants,  0

\echo ''
\echo '=== 2. Les ecartees, nommement ==='
SELECT l.atom_id, l.insee_geofla,
       (SELECT min(lower(g.periode)) FROM atom_geom_anr g WHERE g.atom_id = l.atom_id)
                                                       AS naissance_anr
  FROM s48_lot l
 WHERE NOT EXISTS (SELECT 1 FROM s48_pose p WHERE p.atom_id = l.atom_id)
 ORDER BY 3;
-- Attendu : onze lignes, toutes nees apres 1848. Une naissance ANTERIEURE a
-- 1848 dans cette liste serait un defaut : la commune existait et n'a pas de
-- polygone, ce qui est autre chose que ne pas exister.

\echo ''
\echo '=== 3. Garde-fou : ces atomes sont-ils libres de tout circo en 1848 ? ==='
SELECT count(*) AS rattachements_deja_presents
  FROM membership m
 WHERE m.niveau = 'circo'
   AND m.periode && daterange(:'debut', :'fin', '[)')
   AND m.atom_id IN (SELECT atom_id FROM s48_pose)
   AND NOT EXISTS (SELECT 1 FROM seine_1848_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle = m.membership_id::text);
-- Attendu : 0.

\echo ''
\echo '=== 4. Ce que l unite contient aujourd hui ==='
SELECT u.nom, count(m.atom_id) AS atomes
  FROM unit u LEFT JOIN membership m ON m.unit_id = u.unit_id AND m.niveau = 'circo'
 WHERE u.unit_id = :'unite' GROUP BY u.nom;
-- Avant la pose : 48 quartiers de Vasserot. Apres : 128.

\if :{?appliquer}

-- Retirer sa trace AVANT de juger — la leçon de `55`. Le nom de l'unité se
-- restitue à sa valeur d'avant, conservée dans la trace : *un correctif qui
-- ne sait pas ce qu'il a remplacé n'est pas réversible, il est seulement
-- effaçable.*
UPDATE unit u SET nom = t.valeur
  FROM seine_1848_trace t
 WHERE t.quoi = 'nom_unit' AND t.cle = u.unit_id;
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM seine_1848_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
TRUNCATE seine_1848_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM s48_pose;
    IF n <> 80 THEN
        RAISE EXCEPTION 'La Seine de 1848 devrait compter 80 communes hors '
            'Paris, ANR en atteste %. Voir les recettes 1 et 2.', n;
    END IF;

    SELECT count(*) INTO n
      FROM membership m
     WHERE m.niveau = 'circo'
       AND m.periode && daterange(DATE '1848-01-01', DATE '1852-01-01', '[)')
       AND m.atom_id IN (SELECT atom_id FROM s48_pose);
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) circo existent deja sur 1848-1852 '
            'pour ces atomes. Ce fichier COMBLE, il ne remplace pas.', n;
    END IF;
END $$;

INSERT INTO seine_1848_trace (quoi, cle, valeur)
SELECT 'nom_unit', unit_id, nom FROM unit WHERE unit_id = :'unite';
UPDATE unit SET nom = :'nom_neuf' WHERE unit_id = :'unite';

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT p.atom_id, :'unite', 'circo', :'debut'::date, :'fin'::date
      FROM s48_pose p
    RETURNING membership_id
)
INSERT INTO seine_1848_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM seine_1848_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 1 nom_unit, 80 membership.

\echo ''
\echo '=== 6. Recette : la Seine de 1848 est-elle pavee ? ==='
-- Le test qui decide. On demande la partition au moteur de `84` lui-meme, a
-- une date de la periode, et on pese ce qu'il rend.
-- `carte_partition_atome` est la fonction de `84`, qui passe APRES ce fichier
-- dans `rejouer_apres_rebuild.sh`. Sur une base reconstruite elle n'existe
-- pas encore, et ce fichier etant joue en `-1`, la recette aurait annule la
-- POSE entiere et arrete la chaine. Trouve le 22 septembre 2026 par l'audit
-- des lectures en avant, apres l'arret de `47` sur `scission_circo_trace`.
-- La recette se relit alors apres `84`, en rejouant le fichier AVEC
-- `appliquer` : elle est dans cette branche, et le rejeu retire la trace
-- avant de reposer. La commande est affichee.
SELECT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'carte_partition_atome')
       AS a_84 \gset
\if :a_84
SELECT count(*)                                              AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 2)    AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                             AS recouvrement_km2
  FROM carte_partition_atome(DATE '1849-06-01', '75');
\else
\echo '    84 pas encore joue : recette a relire apres lui, par'
\echo '    psql -d $PGDATABASE -1 -v appliquer=1 -v etape=90 -f sql/seine_idf.sql'
\echo '    (rejeu sans risque : le fichier retire sa trace avant de reposer.'
\echo '     Sans appliquer, il tourne a blanc et n atteint pas la recette.)'
\endif
-- Attendu : 128 atomes. L'union doit approcher 479,6 km2 — la Seine officielle
-- vaut 479,9. Les 80 communes hors Paris pesent 441,56 km2 mesures hors base,
-- donc Paris doit rendre environ 38.
--
-- LE CHIFFRE A SURVEILLER EST LE RECOUVREMENT. Les 48 quartiers viennent
-- d'ALPAGE-Vasserot et la couronne d'ANR : deux leves independants, aucune
-- raison qu'ils s'emboitent au metre pres. Un recouvrement de quelques
-- hectares serait la couture attendue ; quelques km2 diraient que les deux
-- trames ne parlent pas du meme Paris, et il faudrait le comprendre avant
-- d'aller plus loin.

\echo ''
\echo '=== 7. Paris de 1815 a 1863 : la chaine tient-elle toujours ? ==='
-- La recette 4 de `57`, elargie a la banlieue. Elle ne doit pas avoir bouge
-- pour Paris.
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (WHERE a.atom_id LIKE 'PV%')  AS quartiers,
       count(DISTINCT m.atom_id) FILTER (WHERE a.atom_id NOT LIKE 'PV%') AS communes,
       count(DISTINCT m.unit_id) AS circos,
       string_agg(DISTINCT u.regime, ', ') AS regime
  FROM (VALUES ('1816-06-01'::date),('1825-06-01'),('1840-06-01'),
               ('1849-06-01'),('1850-06-01'),('1855-06-01'),
               ('1860-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo' AND u.dep = '75'
  LEFT JOIN atom a ON a.atom_id = m.atom_id
 WHERE u.unit_id IS NOT NULL
 GROUP BY d ORDER BY d;
-- 1849 et 1850 : 48 quartiers ET 80 communes, 1 circonscription, regime liste.
-- Les autres dates gardent 48 quartiers et 0 commune — la banlieue n'est pas
-- encore attribuee hors 1848-1852, et ce fichier ne le pretend pas.

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 90
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 91 — ancien 91_seine_1815_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e91
-- ============================================================================
-- histgis — seine_idf.sql § 91 : la banlieue de la Seine avant 1870
--
--   cd ~/Téléchargements/projet_carte        <-- IMPÉRATIF pour les \copy
--   psql -d histgis -v etape=91 -f sql/seine_idf.sql              -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=91 -f sql/seine_idf.sql
--
-- CE QUE L'ATLAS DONNE, ET IL DONNE BEAUCOUP PLUS QUE PRÉVU
-- =========================================================
-- Les planches « SEINE » de l'atlas Gaudillère ne signalent pas que des
-- circonscriptions débordent de Paris : **elles cartographient la banlieue
-- commune par commune et numérotent ses circonscriptions.** La colonne
-- `remarque` de `paris_decoupage.xlsx` (`rattaché hors-paris`, neuf lignes)
-- n'en était que l'ombre textuelle.
--
--     1815        deux collèges : Saint-Denis (nord), Sceaux (sud)
--     1820-1831   UNE circonscription pour toute la banlieue — la 8e
--     1831-1848   comme 1815 : 13e = Sceaux, 14e = Saint-Denis
--     1852-1857   8 au nord, 9 au sud, hors Paris
--     1857-1863   9 au nord, 10 au sud, hors Paris
--     1863-1869   circos 8 et 9 DE PARIS, étendues à la banlieue nord et sud
--     1869-1870   idem
--
-- 1848-1852 manque à cette liste : c'est `90`, une seule circonscription
-- départementale, Paris compris. Lecture complète dans
-- `circo/note_seine.md` (partie 1815-1870).
--
-- LA BASCULE DE 1863 EST CELLE DE L'ANNEXION
-- ===========================================
-- Avant 1860, la **petite banlieue** — les onze communes que Paris absorbe —
-- est rattachée aux circonscriptions PARISIENNES limitrophes, et c'est cela
-- que marque `rattaché hors-paris`. La **grande banlieue** a ses propres
-- circonscriptions. Après 1860 il n'y a plus de petite banlieue, et la grande
-- rejoint les circos 8 et 9 de Paris.
--
-- Les onze annexées sont posées partout où les planches les nomment — voir la
-- section « les exceptions » plus bas. Belleville, que l'atlas déclare coupée
-- en 1857-1863, l'est en deux fractions sur une ligne par défaut (voir plus
-- bas). En 1820-1831 elles n'appellent aucun arbitrage :
-- toute la banlieue y forme une unique circonscription.
--
-- LA LIGNE NORD/SUD, ET POURQUOI ELLE N'EST PAS TRACÉE À LA MAIN
-- ==============================================================
-- La planche de 1815 porte la seule définition écrite : « les deux
-- arrondissements de Sceaux et de Saint-Denis étaient séparés, sur le
-- territoire actuel de Paris, par la Seine à l'Ouest et la rue de Lagny à
-- l'Est. »
--
-- Cette frontière est celle des ARRONDISSEMENTS du département, et le jalon
-- cantonal de 1954 la porte encore : la nomenclature de la page 758 du
-- recensement donne l'arrondissement de chacun des 22 cantons de banlieue.
-- C'est `circo/seine_arrondissements.csv`, et rien d'autre n'est utilisé ici.
--
-- Mesuré hors base, en déployant cette table sur les communes :
--
--     Saint-Denis   37 communes   174,22 km²   2 composantes connexes
--     Sceaux        43 communes   199,99 km²   1 composante
--
-- La seconde composante de Saint-Denis est **Boulogne-Billancourt seule**,
-- 6,16 km², coupée de son arrondissement par Paris. Boulogne est sur la rive
-- DROITE, dans la boucle, et la planche dit que la séparation suit la Seine à
-- l'ouest : deux sources séparées de cent trente-neuf ans décrivent la même
-- ligne.
--
-- **Mais cette anomalie disait AUSSI autre chose**, et il a fallu la relecture
-- des planches pour l'entendre : la circonscription de 1852 et de 1857 qui
-- prend Boulogne n'est pas celle de la banlieue nord, c'est la 1re de PARIS.
-- Voir la section « les exceptions ».
--
-- L'HYPOTHÈSE, ET ELLE SE DIT
-- ============================
-- La répartition Saint-Denis / Sceaux est **lue à 1954 et projetée sur
-- 1815-1870**. Ce qui la soutient : la planche de 1815 nomme les deux mêmes
-- arrondissements, et la ligne qu'elle décrit explique l'anomalie mesurée à
-- 1954. Ce qui ne la soutient pas : rien n'interdit qu'une commune ait changé
-- d'arrondissement en cent quarante ans. Les unités portent donc
-- `provisoire = true`, comme celles de `88`.
--
-- L'EXISTENCE EST ATTESTÉE, ET LA VIE NE COMMENCE PAS AVANT LA NAISSANCE
-- ======================================================================
-- Même règle que `90` : on ne rattache que ce dont l'existence à la date est
-- attestée par un polygone ANR. **Et le rattachement commence à la naissance,
-- pas au début de la division** — Levallois-Perret naît en 1866, elle entre
-- dans la 8e le 1er janvier 1866 et non en 1863.
--
-- C'est exactement ce que le report arrière de `11` ne fait pas, et c'est
-- délibéré : `11` comble un trou de couverture au prix de l'identité du
-- dessin (voir `sql/diag/diag_report_arriere.sql`, 367 atomes, 4 572,2 km²). Ici
-- il n'y a pas de trou à combler — la commune n'existait pas, et sa mère est
-- dessinée à sa place par la trame ANR.
--
-- LES EXCEPTIONS, LUES SUR LES PLANCHES LE 6 SEPTEMBRE AU SOIR
-- =============================================================
-- La première version de ce fichier laissait les onze annexées sans
-- rattachement de 1852 à 1863, faute d'un texte qui les nomme. Les planches
-- ont été relues, et elles les nomment. `circo/seine_annexees_circo.csv`
-- porte les 24 lignes, et elles priment sur le côté nord/sud :
--
--     circo 1 de Paris    Passy, Auteuil, BOULOGNE-BILLANCOURT
--     circo 2 de Paris    La Chapelle, Batignolles-Monceau, Montmartre
--     banlieue nord       Charonne, La Villette, Belleville (1852-1857 ;
--                         en 1857-1863 son haut seulement, `3564#9`)
--     circo 5 de Paris    le bas Belleville en 1857-1863, `3564#5`
--     banlieue sud        Bercy, Grenelle, Vaugirard
--
-- **BOULOGNE-BILLANCOURT EST LA CORRECTION QUI COMPTE.** Ce n'est pas une
-- annexée : c'est une commune de la banlieue actuelle, que la ligne nord/sud
-- de 1954 plaçait dans l'arrondissement de Saint-Denis, donc dans la
-- circonscription de banlieue nord. Les planches la donnent à la 1re
-- circonscription PARISIENNE, avec Passy et Auteuil. Le premier jeu l'a donc
-- rattachée au mauvais endroit pendant onze ans.
--
-- *L'indice était dans la mesure du matin et je ne l'ai pas lu.* Boulogne
-- formait la seconde composante connexe de l'arrondissement de Saint-Denis,
-- seule, coupée du reste par Paris. J'y ai vu une confirmation de la ligne —
-- la Seine sépare à l'ouest — et je me suis arrêté là. Une commune que Paris
-- sépare de son arrondissement est précisément celle que Paris capte
-- électoralement. **Une anomalie qui confirme une règle peut en annoncer une
-- autre, et on cesse de lire dès qu'elle donne raison.**
--
-- BELLEVILLE EN 1857-1863 : DEUX FRACTIONS, UNE LIGNE PAR DÉFAUT
-- ==============================================================
-- L'atlas se dénonce lui-même : « deux bureaux de vote (rue H. Chevreau et
-- rue du Combat, c'est-à-dire rue de Meaux actuelle) étaient inclus dans la
-- 5e circonscription, et le reste de la commune dans la 9e. Faute de
-- précisions supplémentaires, la ligne de séparation cartographiée ci-dessus
-- est purement arbitraire. » Belleville est d'abord restée **nommée et non
-- attribuée** (`(coupee)` dans le CSV).
--
-- Décision d'Adrien, 29 octobre 2026 : une ligne PAR DÉFAUT, faute de mieux
-- (aucune source en ligne ne situe les deux bureaux ; la planche n'est pas
-- photographiée). Le CSV porte deux fractions, `3564#5` (le bas Belleville,
-- à la 5e de Paris) et `3564#9` (le reste, à la 9e de la Seine). Ce fichier
-- les crée — atome, géométrie partagée prise à l'ANR de Belleville — comme
-- `101_paris_fractions_quartier` pour les quartiers ; la ligne est dans
-- `cartes/coupes_ville.csv` sous la clé `A3564`, et `98` la découpe.
-- Rejouer `98` après ce fichier.
--
-- CE QUI N'EST PAS POSÉ
-- =====================
--   * **1848-1852**, posé par `90`.
--
-- LE NOM DES UNITÉS DE 1863-1870 CHANGE
-- ======================================
-- `55` les a nommées « Paris 8e / 9e circonscription ». Elles débordent de
-- Paris — c'est tout l'objet de ce fichier — et deviennent « Seine ». Comme
-- dans `90`, l'ancien libellé est conservé dans la trace et revient avec elle.
--
-- Réversible : `seine_1870_trace`, section 6.
-- Prérequis : `paris.sql § 55`, `89` et `90` joués.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'V1863_1869#8') THEN
        RAISE EXCEPTION E'Les circonscriptions parisiennes de 1863 manquent.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=55 -f sql/paris.sql';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = '23671') THEN
        RAISE EXCEPTION E'Les communes annexees a Paris en 1860 n''existent pas.\n'
            '  psql -d histgis -1 -v appliquer=1 -v etape=89 -f sql/seine_idf.sql';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS seine_1870_trace (
    quoi text NOT NULL, cle text NOT NULL, valeur text,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

DROP TABLE IF EXISTS s70_div;
CREATE TEMP TABLE s70_div (
    division text, du date, au date, cote text, unit_id text,
    nom text, regime text, provenance text, planche text
);
\copy s70_div FROM 'circo/seine_1815_1870.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS s70_exc;
CREATE TEMP TABLE s70_exc (
    division text, commune text, atom_id text, unit_id text, note text
);
\copy s70_exc FROM 'circo/seine_annexees_circo.csv' WITH (FORMAT csv, HEADER true)

DROP TABLE IF EXISTS s70_arr;
CREATE TEMP TABLE s70_arr (
    canton text, code_1954 int, arrondissement text, cote text
);
\copy s70_arr FROM 'circo/seine_arrondissements.csv' WITH (FORMAT csv, HEADER true)

-- ---------------------------------------------------------------------------
-- 1. Le côté de chaque commune, par l'arrondissement de son canton en 1954
--
-- Le lot est celui de `88` et de `90` — la planche cantonale du 1er juin 1954 —
-- et il ne sert ici qu'à porter le côté. Les onze communes annexées n'y sont
-- évidemment pas : elles étaient mortes depuis un siècle. Elles sont ajoutées
-- sous un côté à elles, `annexee`, qui ne rejoint qu'une seule division.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS s70_cote;
CREATE TEMP TABLE s70_cote AS
SELECT m.atom_id, u.nom AS canton, a.arrondissement, a.cote
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton' AND u.dep = '75'
  JOIN s70_arr a ON a.canton = u.nom
 WHERE m.niveau = 'canton' AND m.periode @> DATE '1954-06-01'
UNION ALL
-- Les onze annexées portent le côté `annexee`, qui n'est ni `nord` ni `sud`.
-- Elles ne rejoignent donc QUE la division dont le côté vaut `tout` —
-- 1820-1831, où la banlieue entière ne fait qu'une circonscription et où leur
-- rattachement ne demande aucun arbitrage. Partout ailleurs elles restent sans
-- rattachement, faute d'un texte qui les nomme.
SELECT a.atom_id, NULL::text, NULL::text, 'annexee'::text
  FROM atom a
 WHERE a.atom_id IN ('1960','2924','3564','3719','8509','16141',
                     '8165','40600','23671','26284','39042');

\echo ''
\echo '=== 1. La ligne nord/sud, telle que 1954 la porte ==='
SELECT cote, arrondissement, count(DISTINCT canton) AS cantons,
       count(*) AS communes
  FROM s70_cote GROUP BY 1, 2 ORDER BY 1;
-- Attendu : nord    / Saint-Denis  13 cantons  37 communes
--           sud     / Sceaux        9 cantons  43 communes
--           annexee / (aucun)        0 cantons  11 communes

\echo ''
\echo '=== 1 bis. Garde-fou : tout canton de 1954 a-t-il un cote ? ==='
SELECT u.nom AS canton_sans_cote
  FROM unit u
 WHERE u.niveau = 'canton' AND u.dep = '75'
   AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                AND m.niveau = 'canton' AND m.periode @> DATE '1954-06-01')
   -- Les cantons de PARIS n'ont pas de côté et n'en demandent pas : depuis
   -- `103` (3 octobre 2026), Paris-01 à Paris-20 sont vivants en 1954, portés
   -- par les quartiers (`PQ…`). Le garde-fou ne vise que les cantons de
   -- banlieue, c'est-à-dire ceux qui portent au moins une COMMUNE. Il a
   -- arrêté le rejeu du 4 octobre sur ces vingt-là.
   AND EXISTS (SELECT 1 FROM membership m2 WHERE m2.unit_id = u.unit_id
                AND m2.niveau = 'canton' AND m2.periode @> DATE '1954-06-01'
                AND m2.atom_id NOT LIKE 'P%')
   AND NOT EXISTS (SELECT 1 FROM s70_arr a WHERE a.canton = u.nom)
 ORDER BY 1;
-- Attendu : aucune ligne. Une sortie voudrait dire que la nomenclature de la
-- page 758 a ete transcrite incompletement.

-- ---------------------------------------------------------------------------
-- 2. Ce qui va être posé : commune × division, borné par la naissance
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS s70_pose;
CREATE TEMP TABLE s70_pose AS
WITH naissance AS (
    SELECT atom_id, min(lower(periode)) AS ne_le, max(upper(periode)) AS mort_le
      FROM atom_geom_anr GROUP BY atom_id
)
SELECT d.division, d.unit_id, d.provenance, c.atom_id, c.cote,
       greatest(d.du, n.ne_le)     AS valid_from,
       least(d.au, n.mort_le)      AS valid_to,
       n.ne_le
  FROM s70_div d
  JOIN s70_cote c ON (d.cote = 'tout' OR d.cote = c.cote)
  JOIN naissance n ON n.atom_id = c.atom_id
 WHERE n.ne_le < d.au          -- née avant la fin de la division
   AND n.mort_le > d.du        -- encore vivante à son début
   -- Un atome nommé par les planches pour cette division ne prend pas son
   -- rattachement du côté nord/sud : le texte prime sur la règle.
   AND NOT EXISTS (SELECT 1 FROM s70_exc e
                    WHERE e.division = d.division
                      AND split_part(e.atom_id, '#', 1) = c.atom_id)
UNION ALL
-- Les exceptions, sauf celles dont l'unité vaut `(coupee)` : celles-là sont
-- nommées et non attribuées.
SELECT e.division, e.unit_id, 'exception', e.atom_id, 'planche',
       greatest(d.du, n.ne_le), least(d.au, n.mort_le), n.ne_le
  FROM s70_exc e
  -- Une division porte deux lignes dans `s70_div`, nord et sud ; on ne veut
  -- que ses bornes, une fois. Un `JOIN` direct dedoublerait chaque exception.
  JOIN (SELECT division, min(du) AS du, max(au) AS au
          FROM s70_div GROUP BY division) d ON d.division = e.division
  -- Une fraction (`3564#5`) n'a pas d'ANR à elle : elle vit et meurt avec sa
  -- commune.
  JOIN naissance n ON n.atom_id = split_part(e.atom_id, '#', 1)
 WHERE e.unit_id <> '(coupee)'
   AND n.ne_le < d.au AND n.mort_le > d.du;

\echo ''
\echo '=== 2. Ce que chaque division recevra ==='
-- On groupe sur `s70_pose` et non sur `s70_div` : les circonscriptions
-- PARISIENNES qui reçoivent une exception ne figurent pas dans `s70_div`, et
-- un groupement sur les divisions les rendrait invisibles.
SELECT p.division, p.unit_id, min(p.provenance) AS provenance,
       count(*)                                        AS communes,
       count(*) FILTER (WHERE p.valid_from > d.du)     AS entrees_en_cours
  FROM s70_pose p
  JOIN (SELECT division, min(du) AS du FROM s70_div GROUP BY division) d
       ON d.division = p.division
 GROUP BY p.division, p.unit_id
 ORDER BY p.division, p.unit_id;
-- Attendu :
--
--     1815-1820   S1815@nord   31   S1815@sud    38            total 69
--     1820-1831   S1820@8      80                              total 80
--     1831-1848   S1831@14     31   S1831@13     38            total 69
--     1852-1857   75-01@1852    3   75-02@1852    3
--                 S1852@8      33   S1852@9      41            total 80
--     1857-1863   75-01@1857    3   75-02@1857    3   75-05@1857 1
--                 S1857@9      33   S1857@10     41            total 81
--                 (80 communes, Belleville comptee deux fois : `3564#5`
--                 a la 5e, `3564#9` dans les 33 de la 9e)
--     1863-1869   V1863_1869#8 33   V1863_1869#9 38            total 71
--     1869-1870   V1869_1870#8 33   V1869_1870#9 38            total 71
--
-- 31 et 38 et non 37 et 43 : onze communes de la banlieue actuelle naissent
-- apres 1815 — six au nord, cinq au sud.
--
-- 1852-1857 et 1857-1863 sont les seules divisions ou les circonscriptions
-- PARISIENNES apparaissent : elles recoivent les six annexees de l'ouest et du
-- nord, plus Boulogne-Billancourt. La banlieue nord y perd donc Boulogne
-- (31 -> 30) et gagne Charonne, La Villette et Belleville (-> 33 ; en 1857
-- le haut Belleville seulement, le bas allant a la 5e de Paris). La banlieue
-- sud gagne Bercy, Grenelle et Vaugirard (38 -> 41).
--
-- **1852-1857 et 1857-1863 partitionnent les 80** — la seconde par 79
-- communes et les deux fractions de Belleville, que `98` decoupe.
--
-- `entrees_en_cours` doit valoir 2 en 1820-1831 (Batignolles-Monceau et
-- Grenelle, nees en 1830) et 2 en 1863-1869 (Levallois-Perret en 1866 et Les
-- Lilas en 1867, toutes deux au nord). Partout ailleurs, zero.

\echo ''
\echo '=== 3. Les exceptions des planches, et ce qu elles deviennent ==='
SELECT e.division, e.commune, e.atom_id, e.unit_id AS planche,
       coalesce(p.unit_id, '(non posee)') AS pose,
       p.valid_from, p.valid_to
  FROM s70_exc e
  LEFT JOIN s70_pose p ON p.division = e.division AND p.atom_id = e.atom_id
 ORDER BY e.division, e.unit_id, e.commune;
-- Attendu : 45 lignes, `planche` = `pose` partout. Belleville 1857-1863 y
-- figure deux fois, `3564#5` (75-05@1857) et `3564#9` (S1857@9). Une ligne
-- `(coupee)` / `(non posee)` serait une commune que l'atlas declare coupee
-- et qui n'a pas encore ses fractions.
--
-- Un ecart entre les deux colonnes ailleurs voudrait dire que la regle
-- nord/sud a repris le dessus sur le texte, ce qu'elle ne doit jamais faire.

\echo ''
\echo '=== 4. Garde-fou : ces periodes sont-elles libres pour ces atomes ? ==='
SELECT p.division, count(*) AS rattachements_deja_presents
  FROM s70_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
 WHERE NOT EXISTS (SELECT 1 FROM seine_1870_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle = m.membership_id::text)
 GROUP BY p.division ORDER BY 1;
-- Attendu : aucune ligne. `90` occupe 1848-1852, qui n'est pas dans ce fichier.

\if :{?appliquer}

-- Retirer sa trace AVANT de juger — la leçon de `55`. Les noms d'abord, pour
-- qu'un rejeu reparte du libellé d'origine.
UPDATE unit u SET nom = t.valeur
  FROM seine_1870_trace t
 WHERE t.quoi = 'nom_unit' AND t.cle = u.unit_id;
UPDATE unit_version v SET nom = t.valeur
  FROM seine_1870_trace t
 WHERE t.quoi = 'nom_version' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM seine_1870_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM seine_1870_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE seine_1870_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n
      FROM unit u
     WHERE u.niveau = 'canton' AND u.dep = '75'
       AND EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id
                    AND m.niveau = 'canton' AND m.periode @> DATE '1954-06-01')
       -- les cantons de Paris (portés par les quartiers) : voir la recette 1 bis
       AND EXISTS (SELECT 1 FROM membership m2 WHERE m2.unit_id = u.unit_id
                    AND m2.niveau = 'canton' AND m2.periode @> DATE '1954-06-01'
                    AND m2.atom_id NOT LIKE 'P%')
       AND NOT EXISTS (SELECT 1 FROM s70_arr a WHERE a.canton = u.nom);
    IF n > 0 THEN
        RAISE EXCEPTION '% canton(s) de 1954 sans cote. La nomenclature de la '
            'page 758 est incomplete. Voir la recette 1 bis.', n;
    END IF;

    -- Le lot de 1954 se compte SANS les onze annexees, qui n'en font pas
    -- partie et n'y ont jamais figure. Le premier ecrit comptait `s70_cote`
    -- entiere et trouvait 91 la ou il attendait 80 : *un garde-fou ecrit avant
    -- la table qu'il surveille compte ce qu'il croit, pas ce qui est.*
    SELECT count(*) INTO n FROM s70_cote WHERE cote IN ('nord', 'sud');
    IF n <> 80 THEN
        RAISE EXCEPTION 'Le lot de 1954 compte % communes au lieu de 80. '
            'Rejouer seine_idf.sql § 87.', n;
    END IF;

    SELECT count(*) INTO n FROM s70_cote WHERE cote = 'annexee';
    IF n <> 11 THEN
        RAISE EXCEPTION 'Les communes annexees sont % au lieu de 11. '
            'Rejouer seine_idf.sql § 89.', n;
    END IF;

    SELECT count(*) INTO n
      FROM s70_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) circo existent deja. Ce fichier '
            'COMBLE, il ne remplace pas. Voir la recette 4.', n;
    END IF;

    SELECT count(*) INTO n FROM s70_pose WHERE valid_from >= valid_to;
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) de duree nulle ou negative.', n;
    END IF;

    -- Toute exception nommee par les planches doit etre posee, sauf celles
    -- que l'atlas declare coupees. Une exception qui ne resout pas serait un
    -- atome mal identifie ou une unite qui n'existe pas.
    SELECT count(*) INTO n
      FROM s70_exc e
     WHERE e.unit_id <> '(coupee)'
       AND NOT EXISTS (SELECT 1 FROM s70_pose p
                        WHERE p.division = e.division AND p.atom_id = e.atom_id);
    IF n > 0 THEN
        RAISE EXCEPTION '% exception(s) des planches ne se posent pas. Voir la '
            'recette 3.', n;
    END IF;

    SELECT count(*) INTO n
      FROM s70_exc e
      JOIN s70_pose p ON p.division = e.division AND p.atom_id = e.atom_id
     WHERE e.unit_id <> '(coupee)' AND p.unit_id <> e.unit_id;
    IF n > 0 THEN
        RAISE EXCEPTION '% exception(s) posees ailleurs que ce que la planche '
            'dit. La regle nord/sud a repris le dessus sur le texte.', n;
    END IF;

    SELECT count(*) INTO n
      FROM s70_exc e
      JOIN s70_pose p ON p.division = e.division AND p.atom_id = e.atom_id
     WHERE e.unit_id = '(coupee)';
    IF n > 0 THEN
        RAISE EXCEPTION '% commune(s) declaree(s) coupee(s) par l''atlas sont '
            'posees quand meme.', n;
    END IF;

    -- Une unité citée par les planches doit exister EN BASE **ou** être créée
    -- par ce fichier. Le premier écrit ne testait que la base — et il tourne
    -- APRÈS le retrait de trace, qui vient de supprimer les neuf unités
    -- neuves. Il a donc dénoncé onze lignes citant `S1852@8`, `S1852@9`,
    -- `S1857@9` et `S1857@10`, c'est-à-dire quatre unités que le fichier
    -- s'apprêtait à recréer vingt lignes plus bas.
    --
    -- *C'est la faute du matin retournée : là un diagnostic comptait l'ouvrage
    -- du fichier parmi les obstacles, ici un garde-fou exigeait que l'ouvrage
    -- fût déjà fait. Dans les deux cas il lisait la base à un instant où elle
    -- ne pouvait pas encore lui répondre.*
    SELECT count(*) INTO n
      FROM s70_exc e
     WHERE e.unit_id <> '(coupee)'
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = e.unit_id)
       AND NOT EXISTS (SELECT 1 FROM s70_div d WHERE d.unit_id = e.unit_id);
    IF n > 0 THEN
        RAISE EXCEPTION '% unite(s) citee(s) par les planches n''existent ni '
            'en base ni dans seine_1815_1870.csv.', n;
    END IF;
END $$;

-- Les unités neuves.
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT d.unit_id, 'circo', '75', '75-' || d.cote, d.regime,
           extract(year FROM d.du)::int, d.nom, true
      FROM s70_div d WHERE d.provenance = 'neuve'
    ON CONFLICT (unit_id) DO NOTHING
    RETURNING unit_id
)
INSERT INTO seine_1870_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT d.unit_id, d.nom, d.du, d.au
  FROM s70_div d
 WHERE d.provenance = 'neuve'
   AND EXISTS (SELECT 1 FROM seine_1870_trace t
                WHERE t.quoi = 'unit' AND t.cle = d.unit_id);

-- Les unités existantes de `55` cessent d'être « Paris » : elles débordent.
--
-- **Et `unit_version` doit suivre.** Le premier jeu n'a change que `unit.nom`,
-- alors que l'export lit le nom DANS `unit_version` : la carte a continue
-- d'afficher « Paris 8e circonscription » apres le renommage.
-- *Un nom denormalise qu'on corrige sans corriger sa source ne corrige rien.*
INSERT INTO seine_1870_trace (quoi, cle, valeur)
SELECT 'nom_unit', u.unit_id, u.nom
  FROM unit u JOIN s70_div d ON d.unit_id = u.unit_id
 WHERE d.provenance = 'existante';
UPDATE unit u SET nom = d.nom || ' (' || d.division || ')'
  FROM s70_div d
 WHERE d.unit_id = u.unit_id AND d.provenance = 'existante';

INSERT INTO seine_1870_trace (quoi, cle, valeur)
SELECT 'nom_version', v.unit_version_id::text, v.nom
  FROM unit_version v JOIN s70_div d ON d.unit_id = v.unit_id
 WHERE d.provenance = 'existante';
UPDATE unit_version v SET nom = d.nom
  FROM s70_div d
 WHERE d.unit_id = v.unit_id AND d.provenance = 'existante';

-- Les fractions des communes coupées (Belleville 1857-1863). Elles ne sont
-- PAS retirées au rejeu : les retirer emporterait leurs ancres (`98`, ON
-- DELETE CASCADE). Elles se posent une fois et se mettent à jour ; la trace
-- les nomme pour qui voudrait les défaire. Géométrie : l'ANR de la commune,
-- partagée — la ligne est dans `coupes_ville.csv`, `98` découpe au tirage.
INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT DISTINCT e.atom_id, m.atom_id, true, m.insee_geofla
  FROM s70_exc e JOIN atom m ON m.atom_id = split_part(e.atom_id, '#', 1)
 WHERE e.atom_id LIKE '%#%'
ON CONFLICT (atom_id) DO NOTHING;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT DISTINCT ON (e.atom_id) e.atom_id, n.geom, 'anr', true
  FROM s70_exc e
  JOIN atom_geom_anr n ON n.atom_id = split_part(e.atom_id, '#', 1)
 WHERE e.atom_id LIKE '%#%'
 ORDER BY e.atom_id, lower(n.periode)
ON CONFLICT (atom_id) DO UPDATE SET geom = EXCLUDED.geom, source = EXCLUDED.source,
                                    partagee = true;

INSERT INTO seine_1870_trace (quoi, cle)
SELECT DISTINCT 'atom', atom_id FROM s70_exc WHERE atom_id LIKE '%#%';

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM s70_pose
    RETURNING membership_id
)
INSERT INTO seine_1870_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM seine_1870_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 9 unites neuves, 4 noms d'unite et 4 noms de version changes,
-- 2 atomes (les fractions de Belleville), et **541 rattachements** au
-- 29 octobre 2026 — 539 la veille, Belleville 1857-1863 non posee. Le detail :
--
--     1815-1820   78      1852-1857   80
--     1820-1831   80      1857-1863   81   (Belleville en deux fractions)
--     1831-1848   80      1863-1869   71
--                         1869-1870   71
--
-- 78+80+80+80+81+71+71 = 541. 1815 et 1831 comptent les annexees depuis
-- que leurs exceptions sont lues sur les planches (69 au premier jeu).

\echo ''
\echo '=== 6. La Seine de 1815 a 1870, annee par annee ==='
SELECT d::date AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (WHERE a.atom_id LIKE 'PV%')     AS quartiers_1815,
       count(DISTINCT m.atom_id) FILTER (WHERE a.atom_id LIKE 'PQ%')     AS quartiers_1860,
       count(DISTINCT m.atom_id) FILTER (WHERE a.atom_id NOT LIKE 'P%')  AS communes,
       count(DISTINCT m.unit_id) AS circos
  FROM (VALUES ('1817-06-01'::date),('1825-06-01'),('1840-06-01'),
               ('1849-06-01'),('1855-06-01'),('1858-06-01'),
               ('1861-06-01'),('1866-06-01'),('1869-06-01'),
               ('1875-06-01')) v(d)
  LEFT JOIN membership m ON m.niveau = 'circo' AND m.periode @> d
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'circo' AND u.dep = '75'
  LEFT JOIN atom a ON a.atom_id = m.atom_id
 WHERE u.unit_id IS NOT NULL
 GROUP BY d ORDER BY d;
-- 1855 et 1858 : 48 + **80** et **81** desormais, et non 69 — les annexees
--   sont rattachees depuis la relecture des planches. 1858 en compte 81 :
--   79 communes et les deux fractions de Belleville (`3564#5`, `3564#9`).
-- 1817 et 1840 : 48 quartiers de Vasserot + 69 communes.
-- 1825 : 48 + **78**, et non 80. Les 80 sont l'effectif de la DIVISION
--   1820-1831 ; a la date de 1825, Batignolles-Monceau et Grenelle ne sont pas
--   encore nees. *Un effectif de periode et un effectif de date portent le meme
--   nom et ne comptent pas la meme chose.* C'est neanmoins la seule fenetre
--   d'avant 1848 ou les annexees sont rattachees.
-- 1861 : 48 + 69, et c'est un TROU HERITE, pas un defaut d'ici. Les onze
--   annexees meurent en 1859 selon ANR, mais la division parisienne de
--   1857-1863 porte sur les 48 quartiers de Vasserot et court jusqu'en 1863 :
--   de 1860 a 1863 un anneau vide separe Paris de la grande banlieue. Le
--   combler demanderait de basculer Paris sur la trame des 80 au 1er janvier
--   1860 en gardant la division de 1857 — un changement dans `55`, pas ici.
-- 1849 : 48 + 80, une seule circonscription — c'est `90`.
-- 1855, 1858 : 48 + 69. Les onze annexees manquent, et c'est declare.
-- 1861, 1866, 1869 : 80 quartiers de 1860 + 69, 70, 71 communes.
-- 1875 : la couche TRF-GIS reprend, 20 arrondissements + 80 communes.

\echo ''
\echo '=== 7. Aucun atome dans deux circos a la meme date, France entiere ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'circo'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;

\echo ''
\echo '=== 8. Ce que la carte rend a quatre dates ==='
-- `carte_partition_atome` est la fonction de `84`, qui passe APRES ce fichier
-- dans `rejouer_apres_rebuild.sh`. Sur une base reconstruite elle n'existe
-- pas encore, et ce fichier etant joue en `-1`, la recette aurait annule la
-- POSE entiere et arrete la chaine. Trouve le 22 septembre 2026 par l'audit
-- des lectures en avant, apres l'arret de `47` sur `scission_circo_trace`.
-- La recette se relit alors apres `84`, en rejouant le fichier AVEC
-- `appliquer` : elle est dans cette branche, et le rejeu retire la trace
-- avant de reposer. La commande est affichee.
SELECT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'carte_partition_atome')
       AS a_84 \gset
\if :a_84
-- UNE DATE PAR REQUETE, et la recette ne peut plus annuler la pose. Depuis
-- `99` (3 octobre 2026), `carte_partition_atome` est en plpgsql et cree puis
-- detruit des tables temporaires (`t84_*`, `t99_*`) a chaque appel : appelee
-- pour plusieurs dates dans UNE requete (`LATERAL` sur un `VALUES`), le
-- deuxieme appel detruit ce que le premier lit encore — « could not open
-- relation with OID ». Trouve le 4 octobre 2026 sur `105`, ou la recette a
-- emporte la pose entiere, le fichier etant joue en `-1`. `ON_ERROR_ROLLBACK`
-- fait de chaque requete un point de reprise : un echec s'affiche, et la
-- transaction va jusqu'au COMMIT.
\set ON_ERROR_STOP off
\set ON_ERROR_ROLLBACK on
SELECT DATE '1825-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 2) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1825-06-01', '75');
SELECT DATE '1855-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 2) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1855-06-01', '75');
SELECT DATE '1866-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 2) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1866-06-01', '75');
\set ON_ERROR_ROLLBACK off
\set ON_ERROR_STOP on
\else
\echo '    84 pas encore joue : recette a relire apres lui, par'
\echo '    psql -d $PGDATABASE -1 -v appliquer=1 -v etape=91 -f sql/seine_idf.sql'
\echo '    (rejeu sans risque : le fichier retire sa trace avant de reposer.'
\echo '     Sans appliquer, il tourne a blanc et n atteint pas la recette.)'
\endif
-- 1825 doit approcher les 475,83 km2 de `90` : meme lot, meme trame.
-- 1855 valait 455,25 avant la relecture des planches, soit 24,39 km2 de moins
-- que la Seine entiere. Les annexees etant desormais rattachees, il doit
-- REJOINDRE 1825 — autour de 475,8. L'ecart residuel est le bois de Boulogne
-- et le trou ANR de Nogent, pas un refus de notre part.
-- 1866 rend 479,64, la Seine entiere : Paris y est sur la trame des 80.

\else
\echo ''
\echo '=== Tourne a blanc — relancer avec -v appliquer=1 ==='
\endif
-- fin du § 91
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 100 — ancien 100_nogent_perreux_avant_1860.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e100
-- ============================================================================
-- histgis — seine_idf.sql § 100 : le sol du Perreux rendu à Nogent
--
--   psql -d histgis -v etape=100 -f sql/seine_idf.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=100 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- Trouvé le 6 septembre 2026 (JOURNAL, « Les 3,81 km² manquants ») et resté
-- ouvert depuis : de 1815 à 1859, la Seine a un trou à l'est, là où naîtra
-- Le Perreux. Dans ANR :
--
--     Nogent-sur-Marne  1860_0_…    [1790,1860)  4,19 km²
--                       1887_0_…    [1860,1887)  6,76 km²   (Le Perreux compris)
--     Le Perreux        COMMUNE_…   [1887,2020)  3,96 km²
--
-- Le Perreux est un écart de Nogent jusqu'à sa création le 23 mai 1887. ANR le
-- sait après 1860 et l'oublie avant : interrogé à 1848, le point rend
-- PERSONNE. Mesuré le 3 octobre 2026 sur l'export web du 24 septembre (grille
-- de 0,0005°) : ~3,9 km² sans propriétaire à TOUTES les dates 1815-1859, rien
-- à partir de 1860.
--
-- CE QUE CE FICHIER FAIT
-- ======================
-- Il agrandit le polygone ANR de Nogent sur [1790,1860) du sol que Nogent
-- possède en [1860,1887) et que PERSONNE ne revendique sur [1790,1860) :
--
--     comblement = Nogent[1860,1887) − Nogent[1790,1860)
--                  − ∪ polygones ANR de tout autre atome, de tout département,
--                      dont la fenêtre chevauche [1790,1860)
--
-- La soustraction porte sur la FENÊTRE et non sur une date : un sol qu'un
-- voisin revendique ne serait-ce qu'un an n'est pas pris. Ne sont gardés que
-- les morceaux d'au moins 1 ha qui touchent Nogent ; les éclats sont listés,
-- pas posés.
--
-- Aucune frontière n'est inventée : chaque arête du comblement est soit une
-- arête de Nogent 1860, soit une arête d'un voisin. Aucun rattachement n'est
-- touché — Nogent est déjà dans S1815@sud, S1820@8, S1831@13, S1852@9,
-- S1857@10 par `91` ; le sol suit l'atome.
--
-- CE QU'IL NE FAIT PAS
-- ====================
-- * Il ne touche pas Le Perreux, dont la vie en base avant 1887 (repli GEOFLA à
--   partir de 1870, superposé à Nogent : `sorties/anr/carte_couture_repli_1870.csv`)
--   est une autre question.
-- * Il ne règle pas le bois de Boulogne (1,86 km² sans propriétaire avant
--   1860) : ce n'est pas un trou d'ANR mais l'écart entre le Paris d'ANR et
--   celui de Vasserot.
-- * Le signalement à l'équipe ANR reste à faire (RESTE_A_FAIRE § 5).
--
-- Réversible : `nogent_perreux_trace` garde le polygone ANR d'origine ; le
-- fichier commence par le restaurer, il est donc rejouable. Pour défaire :
--   UPDATE histgis.atom_geom_anr g SET geom = t.geom_avant, source = t.source_avant
--     FROM histgis.nogent_perreux_trace t
--    WHERE t.atom_id = g.atom_id AND t.periode = g.periode;
--   TRUNCATE histgis.nogent_perreux_trace;
--
-- Place dans la chaîne : après `82` (et `89`), avant `84`/`99` et l'export.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION E'atom_geom_anr absente.\n  psql -d histgis -1 -v etape=82 -f sql/anr.sql';
    END IF;
END $$;

-- La trace existe dès le passage à blanc (vide) : c'est elle qui permet de
-- recalculer depuis l'ANR d'origine même après une application.
CREATE TABLE IF NOT EXISTS nogent_perreux_trace (
    atom_id      text        NOT NULL,
    periode      daterange   NOT NULL,
    geom_avant   geometry(MultiPolygon, 2154) NOT NULL,
    source_avant text        NOT NULL,
    ha_comble    numeric,
    pose_le      timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, periode)
);

-- ---------------------------------------------------------------------------
-- § 1. Nogent, avant et après 1860
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t100_nogent, t100_av, t100_ap, t100_autres, t100_trou, t100_neuf;

CREATE TEMP TABLE t100_nogent AS
SELECT a.atom_id FROM atom a WHERE a.cassini = '25098' AND NOT a.fraction;

CREATE TEMP TABLE t100_av AS
SELECT g.atom_id, g.periode,
       coalesce(t.geom_avant, g.geom)   AS geom,       -- l'ANR d'origine
       coalesce(t.source_avant, g.source) AS source
FROM   atom_geom_anr g
JOIN   t100_nogent n USING (atom_id)
LEFT   JOIN nogent_perreux_trace t ON t.atom_id = g.atom_id AND t.periode = g.periode
WHERE  g.periode @> DATE '1848-06-01';

CREATE TEMP TABLE t100_ap AS
SELECT g.atom_id, g.periode, g.geom
FROM   atom_geom_anr g
JOIN   t100_av av ON av.atom_id = g.atom_id
WHERE  lower(g.periode) = upper(av.periode);

DO $$
DECLARE n int; p daterange;
BEGIN
    SELECT count(*) INTO n FROM t100_nogent;
    IF n <> 1 THEN
        RAISE EXCEPTION '% atome(s) non-fraction de Cassini 25098 (Nogent-sur-Marne) ; 1 attendu.', n;
    END IF;
    SELECT count(*), (array_agg(periode))[1] INTO n, p FROM t100_av;
    IF n <> 1 OR p <> daterange('1790-01-01', '1860-01-01', '[)') THEN
        RAISE EXCEPTION 'Nogent à 1848 : % polygone(s), fenêtre % ; attendu 1, [1790-01-01,1860-01-01).', n, p;
    END IF;
    SELECT count(*), (array_agg(periode))[1] INTO n, p FROM t100_ap;
    IF n <> 1 OR p <> daterange('1860-01-01', '1887-01-01', '[)') THEN
        RAISE EXCEPTION 'Nogent après 1860 : % polygone(s), fenêtre % ; attendu 1, [1860-01-01,1887-01-01).', n, p;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 2. Le comblement : le sol de Nogent 1860 que personne ne tient avant
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t100_autres AS
SELECT ST_Union(g.geom) AS geom, count(*) AS n, string_agg(DISTINCT g.atom_id, ', ') AS qui
FROM   atom_geom_anr g, t100_av av, t100_ap ap
WHERE  g.atom_id <> av.atom_id
  AND  g.periode && av.periode
  AND  ST_Intersects(g.geom, ap.geom);

CREATE TEMP TABLE t100_trou AS
WITH d AS (
    SELECT (ST_Dump(ST_CollectionExtract(ST_MakeValid(
               ST_Difference(ST_Difference(ap.geom, av.geom),
                             coalesce(o.geom, ST_SetSRID('POLYGON EMPTY'::geometry, 2154)))), 3))).geom AS g,
           av.geom AS g_nogent
    FROM   t100_ap ap, t100_av av, t100_autres o
)
SELECT g, ST_Area(g) AS m2,
       ST_DWithin(g, g_nogent, 1)                      AS touche_nogent,
       ST_Area(g) >= 10000 AND ST_DWithin(g, g_nogent, 1) AS garde
FROM   d;

CREATE TEMP TABLE t100_neuf AS
SELECT av.atom_id, av.periode,
       ST_Multi(ST_CollectionExtract(ST_MakeValid(
           ST_Union(av.geom, (SELECT ST_Union(g) FROM t100_trou WHERE garde))), 3))::geometry(MultiPolygon, 2154) AS geom
FROM   t100_av av
WHERE  EXISTS (SELECT 1 FROM t100_trou WHERE garde);

\echo ''
\echo '=== 1. Les voisins soustraits (polygones ANR qui chevauchent [1790,1860) et touchent Nogent 1860) ==='
SELECT n AS polygones, qui FROM t100_autres;

\echo ''
\echo '=== 2. Les morceaux du comblement ==='
SELECT round((m2 / 1e4)::numeric, 2) AS ha, touche_nogent, garde,
       ST_AsText(ST_Transform(ST_PointOnSurface(g), 4326), 5) AS point
FROM   t100_trou ORDER BY m2 DESC LIMIT 20;
-- Attendu : UN grand morceau, ~390 ha, garde = t ; le reste en éclats < 1 ha.

\echo ''
\echo '=== 3. Nogent sur [1790,1860), avant et après ==='
SELECT round((ST_Area(av.geom) / 1e4)::numeric, 1)                           AS ha_anr,
       round(((SELECT sum(m2) FROM t100_trou WHERE garde) / 1e4)::numeric, 1) AS ha_comble,
       round((ST_Area(nf.geom) / 1e4)::numeric, 1)                           AS ha_apres,
       round((ST_Area(ap.geom) / 1e4)::numeric, 1)                           AS ha_nogent_1860,
       ST_NumGeometries(nf.geom)                                             AS parties
FROM   t100_av av, t100_ap ap, t100_neuf nf;
-- Attendu : ~419 + ~393 = ~812 ha, en UNE partie. Le neuf dépasse Nogent 1860
-- (676 ha) : avant 1860 ANR donne aussi à Nogent ~136 ha du bois de
-- Vincennes, rendus à Paris ensuite. Ce n'est pas l'objet de ce fichier.

\echo ''
\echo '=== 4. Recouvrement du neuf avec tout autre polygone ANR, à quatre dates ==='
SELECT d::date AS date, count(g.atom_id) AS voisins_touches,
       round((coalesce(sum(ST_Area(ST_Intersection(nf.geom, g.geom))), 0) / 1e4)::numeric, 3) AS ha_recouvert
FROM   unnest(ARRAY['1815-06-01','1830-06-01','1848-06-01','1859-06-01']::date[]) d
CROSS  JOIN t100_neuf nf
LEFT   JOIN atom_geom_anr g ON g.atom_id <> nf.atom_id AND g.periode @> d
                           AND ST_Intersects(g.geom, nf.geom)
GROUP  BY d ORDER BY d;
-- Attendu : ha_recouvert ≈ 0 (les contacts de bord comptent dans voisins_touches).

\echo ''
\echo '=== 5. Un atome vivant à 1848 sans ANR, dessiné par repli sur ce sol ? ==='
SELECT m.atom_id, m.unit_id,
       round((ST_Area(ST_Intersection(ag.geom, tr.g)) / 1e4)::numeric, 2) AS ha
FROM   membership m
JOIN   atom_geom ag ON ag.atom_id = m.atom_id
JOIN   t100_trou tr ON tr.garde AND ST_Intersects(ag.geom, tr.g)
WHERE  m.periode @> DATE '1848-06-01'
  AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                   WHERE g.atom_id = m.atom_id AND g.periode @> DATE '1848-06-01')
  AND  ST_Area(ST_Intersection(ag.geom, tr.g)) > 10000;
-- Attendu : aucune ligne. Une ligne voudrait dire que la carte dessinait déjà
-- quelqu'un là, et le comblement créerait un doublon.

\if :{?appliquer}

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM t100_neuf) THEN
        RAISE EXCEPTION 'Aucun morceau gardé : rien à poser. Voir la recette 2.';
    END IF;
END $$;

-- Restaurer avant de poser : le fichier est rejouable.
UPDATE atom_geom_anr g SET geom = t.geom_avant, source = t.source_avant
FROM   nogent_perreux_trace t
WHERE  t.atom_id = g.atom_id AND t.periode = g.periode;
TRUNCATE nogent_perreux_trace;

INSERT INTO nogent_perreux_trace (atom_id, periode, geom_avant, source_avant, ha_comble)
SELECT g.atom_id, g.periode, g.geom, g.source,
       round(((SELECT sum(m2) FROM t100_trou WHERE garde) / 1e4)::numeric, 2)
FROM   atom_geom_anr g
JOIN   t100_neuf n ON n.atom_id = g.atom_id AND n.periode = g.periode;

UPDATE atom_geom_anr g SET geom = n.geom, source = 'anr+comble_100'
FROM   t100_neuf n
WHERE  n.atom_id = g.atom_id AND n.periode = g.periode;

ANALYZE atom_geom_anr;

\echo ''
\echo '=== 6. Posé : le point du Perreux, à qui est-il ? ==='
SELECT d::date AS date, coalesce(string_agg(g.atom_id || ' (' || g.source || ')', ', '), 'PERSONNE') AS proprietaire
FROM   unnest(ARRAY['1815-06-01','1848-06-01','1859-06-01','1865-06-01']::date[]) d
LEFT   JOIN atom_geom_anr g
       ON g.periode @> d
      AND ST_Intersects(g.geom, ST_Transform(ST_SetSRID(ST_MakePoint(2.4934, 48.8436), 4326), 2154))
GROUP  BY d ORDER BY d;
-- Attendu : Nogent (anr+comble_100) de 1815 à 1859, Nogent (anr) en 1865.

\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte   (puis vérifier 1817, 1840, 1855 sur la carte)'

\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 100
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 101 — ancien 101_seine_annexees_1859_1862.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e101
-- ============================================================================
-- histgis — seine_idf.sql § 101 : l'anneau de 1859-1862
--
--   psql -d histgis -v etape=101 -f sql/seine_idf.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=101 -f sql/seine_idf.sql
--   puis REJOUER 91 (il borne les rattachements par la vie ANR de l'atome) :
--   psql -d histgis -1 -v appliquer=1 -v etape=91 -f sql/seine_idf.sql
--
-- LE PROBLÈME
-- ===========
-- Les onze annexées meurent dans ANR au 1er janvier 1859. La loi du 16 juin
-- 1859 prend effet le 1er janvier 1860, et surtout la DIVISION ÉLECTORALE de
-- 1857 court jusqu'en 1863 : Paris y reste les 48 quartiers de Vasserot, et la
-- planche 1857-1863 rattache les annexées aux circos 1, 2 (et 5) de Paris et
-- aux 9e et 10e de banlieue. Résultat mesuré sur l'export du 3 octobre 2026 :
--
--   1859        les annexées n'ont plus de sol ; le comblement de `84` donne
--               le trou à Clichy (26,1 km² au lieu de 4,8) et à Boulogne (28,6
--               au lieu de 6,1) ;
--   1860-1862   un anneau d'une quarantaine de km² entre le mur de Vasserot
--               et la banlieue, sans propriétaire.
--
-- CE QUE CE FICHIER FAIT
-- ======================
-- Il prolonge le sol de chaque annexée jusqu'au 1er janvier 1863 — fin de la
-- division 1857-1863 — par de NOUVELLES fenêtres dans `atom_geom_anr`, sans
-- toucher aux fenêtres d'ANR :
--
--   sol(annexée, F) = dernier polygone ANR de l'annexée
--                     − ∪ polygones ANR des atomes VIVANTS (membership) sur F
--
-- La soustraction rend aux voisins ce qu'ANR leur donne dès 1859-1860 : les
-- lambeaux d'annexées restés hors des fortifications (Clichy, Saint-Ouen,
-- Saint-Denis, Aubervilliers, Pantin, Bagnolet, Montreuil, Saint-Mandé,
-- Charenton, Ivry, Gentilly, Montrouge, Vanves, Issy, Boulogne…). Le Paris
-- agrandi d'ANR (atome 26207) n'est soustrait que s'il est vivant — il ne
-- l'est pas : Paris se dessine par les quartiers de Vasserot jusqu'en 1863.
-- Les fenêtres F se coupent à chaque date où un voisin change de polygone, et
-- seuls les morceaux d'au moins 1 ha sont gardés.
--
-- `91` fait le reste sans modification : il borne chaque rattachement par
-- `max(upper(periode))` de l'atome dans `atom_geom_anr`, qui passe de 1859 à
-- 1863. Rejouer `91` étend donc d'elles-mêmes les rattachements 1857-1863.
--
-- CE QUE C'EST, ET CE QUE CE N'EST PAS
-- ====================================
-- De 1860 à 1862 ces atomes ne sont plus des COMMUNES : ce sont des morceaux
-- de Paris qui votent encore dans la circonscription de 1857. L'atome porte un
-- territoire, pas un statut. Belleville, coupée selon l'atlas, l'est en deux
-- fractions sur une ligne par défaut (`91`, 29 octobre 2026). Les bois de Boulogne et de
-- Vincennes ne sont pas des annexées : s'ils restent sans propriétaire, le
-- comblement de `84` les donne au voisin de plus long bord, et c'est déclaré.
--
-- Réversible : `annexees_1859_trace`. Rejouable : retire ses fenêtres avant
-- de recalculer. Place dans la chaîne : après `89`, AVANT `91`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION E'atom_geom_anr absente.\n  psql -d histgis -1 -v etape=82 -f sql/anr.sql';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS annexees_1859_trace (
    atom_id text      NOT NULL,
    periode daterange NOT NULL,
    ha      numeric,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, periode)
);

DROP TABLE IF EXISTS t101_ann, t101_base, t101_vois, t101_fen, t101_neuf;

CREATE TEMP TABLE t101_ann (atom_id text PRIMARY KEY, nom text);
INSERT INTO t101_ann VALUES
    ('1960', 'Auteuil'), ('2924', 'Batignolles-Monceau'), ('3564', 'Belleville'),
    ('3719', 'Bercy'), ('8509', 'Charonne'), ('16141', 'Grenelle'),
    ('8165', 'La Chapelle'), ('40600', 'La Villette'), ('23671', 'Montmartre'),
    ('26284', 'Passy'), ('39042', 'Vaugirard');

-- Le dernier polygone ANR de chaque annexée — hors les fenêtres de ce fichier.
CREATE TEMP TABLE t101_base AS
SELECT DISTINCT ON (g.atom_id) g.atom_id, a.nom, g.periode, g.geom, g.poly_id
FROM   atom_geom_anr g
JOIN   t101_ann a USING (atom_id)
WHERE  NOT EXISTS (SELECT 1 FROM annexees_1859_trace t
                   WHERE t.atom_id = g.atom_id AND t.periode = g.periode)
ORDER  BY g.atom_id, upper(g.periode) DESC;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t101_base;
    IF n <> 11 THEN
        RAISE EXCEPTION '% annexée(s) pourvue(s) dans atom_geom_anr au lieu de 11. Rejouer 89.', n;
    END IF;
    SELECT count(*) INTO n FROM t101_base WHERE upper(periode) <> DATE '1859-01-01';
    IF n > 0 THEN
        RAISE EXCEPTION '% annexée(s) dont le dernier polygone ne finit pas au 1859-01-01.', n;
    END IF;
END $$;

-- Les voisins : polygones ANR d'atomes VIVANTS sur [1859,1863), qui touchent
-- une annexée. La fenêtre est rognée à [1859,1863).
CREATE TEMP TABLE t101_vois AS
SELECT g.atom_id,
       g.periode * daterange('1859-01-01', '1863-01-01', '[)') AS periode,
       g.geom
FROM   atom_geom_anr g
WHERE  g.periode && daterange('1859-01-01', '1863-01-01', '[)')
  AND  g.atom_id NOT IN (SELECT atom_id FROM t101_ann)
  AND  EXISTS (SELECT 1 FROM membership m
               WHERE m.atom_id = g.atom_id
                 AND m.periode && (g.periode * daterange('1859-01-01', '1863-01-01', '[)')))
  AND  EXISTS (SELECT 1 FROM t101_base b WHERE ST_Intersects(b.geom, g.geom));

-- Les fenêtres : coupées à chaque changement de polygone d'un voisin.
CREATE TEMP TABLE t101_fen AS
WITH b AS (
    SELECT DATE '1859-01-01' AS d UNION SELECT DATE '1863-01-01'
    UNION SELECT lower(periode) FROM t101_vois
    UNION SELECT upper(periode) FROM t101_vois
), o AS (
    SELECT d, lead(d) OVER (ORDER BY d) AS f
    FROM   (SELECT DISTINCT d FROM b
            WHERE d >= DATE '1859-01-01' AND d <= DATE '1863-01-01') x
)
SELECT daterange(d, f, '[)') AS fen FROM o WHERE f IS NOT NULL;

CREATE TEMP TABLE t101_neuf AS
WITH brut AS (
    SELECT b.atom_id, b.nom, f.fen AS periode, b.poly_id, ST_Area(b.geom) AS m2_base,
           ST_CollectionExtract(ST_MakeValid(ST_Difference(b.geom, coalesce(
               (SELECT ST_Union(v.geom) FROM t101_vois v
                WHERE v.periode && f.fen AND ST_Intersects(v.geom, b.geom)),
               ST_SetSRID('POLYGON EMPTY'::geometry, 2154)))), 3) AS g
    FROM   t101_base b CROSS JOIN t101_fen f
)
SELECT br.atom_id, br.nom, br.periode, br.poly_id, br.m2_base,
       (SELECT ST_Multi(ST_Union(d.geom)) FROM ST_Dump(br.g) d
         WHERE ST_Area(d.geom) >= 10000)::geometry(MultiPolygon, 2154) AS geom
FROM   brut br;

\echo ''
\echo '=== 1. Les fenêtres ==='
SELECT fen FROM t101_fen ORDER BY lower(fen);
-- Attendu : quelques fenêtres entre 1859 et 1863, coupées en 1860 au moins.

\echo ''
\echo '=== 2. Le sol prolongé de chaque annexée ==='
SELECT n.nom, lower(n.periode) AS du, upper(n.periode) AS au,
       round((n.m2_base / 1e4)::numeric, 1)                       AS ha_anr_1858,
       round((coalesce(ST_Area(n.geom), 0) / 1e4)::numeric, 1)    AS ha_prolonge,
       round((100 * coalesce(ST_Area(n.geom), 0) / n.m2_base)::numeric, 0) AS pct
FROM   t101_neuf n ORDER BY n.nom, lower(n.periode);
-- Attendu : de 60 à 100 % selon la part de la commune restée hors des
-- fortifications. Un 0 % voudrait dire qu'un voisin vivant (le Paris d'ANR ?)
-- couvre toute l'annexée : voir la recette 3.

\echo ''
\echo '=== 3. Les voisins soustraits, et le Paris d ANR ==='
SELECT v.atom_id, a.insee_geofla, v.periode,
       round((sum(ST_Area(ST_Intersection(v.geom, b.geom))) / 1e4)::numeric, 1) AS ha_pris
FROM   t101_vois v
JOIN   atom a ON a.atom_id = v.atom_id
JOIN   t101_base b ON ST_Intersects(v.geom, b.geom)
GROUP  BY v.atom_id, a.insee_geofla, v.periode
HAVING sum(ST_Area(ST_Intersection(v.geom, b.geom))) > 10000
ORDER  BY ha_pris DESC;
-- Attendu : les communes limitrophes, quelques dizaines d'ha chacune. PAS
-- l'atome 26207 (Paris), qui n'est pas vivant.
SELECT count(*) AS rattachements_de_26207_sur_1859_1863
FROM   membership WHERE atom_id = '26207'
  AND  periode && daterange('1859-01-01', '1863-01-01', '[)');
-- Attendu : 0.

\echo ''
\echo '=== 4. Recouvrement avec les voisins vivants, à trois dates ==='
SELECT d::date AS date,
       round((coalesce(sum(ST_Area(ST_Intersection(n.geom, v.geom))), 0) / 1e4)::numeric, 3) AS ha_recouvert
FROM   unnest(ARRAY['1859-06-01', '1860-06-01', '1862-06-01']::date[]) d
JOIN   t101_neuf n ON n.periode @> d AND n.geom IS NOT NULL
LEFT   JOIN t101_vois v ON v.periode @> d AND ST_Intersects(n.geom, v.geom)
GROUP  BY d ORDER BY d;
-- Attendu : ≈ 0.

\if :{?appliquer}

DELETE FROM atom_geom_anr g
 WHERE EXISTS (SELECT 1 FROM annexees_1859_trace t
                WHERE t.atom_id = g.atom_id AND t.periode = g.periode);
TRUNCATE annexees_1859_trace;

WITH ins AS (
    INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
    SELECT atom_id, periode, geom, poly_id, false, 'anr+prolonge_101'
    FROM   t101_neuf WHERE geom IS NOT NULL
    RETURNING atom_id, periode, geom
)
INSERT INTO annexees_1859_trace (atom_id, periode, ha)
SELECT atom_id, periode, round((ST_Area(geom) / 1e4)::numeric, 2) FROM ins;

ANALYZE atom_geom_anr;

\echo ''
\echo '=== 5. Posé ==='
SELECT count(*) AS fenetres, count(DISTINCT atom_id) AS annexees,
       round(sum(ha) FILTER (WHERE periode @> DATE '1861-06-01'), 1) AS ha_a_1861
FROM   annexees_1859_trace;
-- Attendu : 11 annexées.

\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=91 -f sql/seine_idf.sql'
\echo '          python3 cartes/export_web.py 75 --partition --role histgis_carte'

\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 101
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 102 — ancien 102_seine_lambeaux_1860_1862.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e102
-- ============================================================================
-- histgis — seine_idf.sql § 102 : ce que Paris prend en 1860 aux
--                                               communes qui SURVIVENT
--
--   psql -d histgis -v etape=102 -f sql/seine_idf.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=102 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- `101` a prolongé les onze annexées jusqu'à la fin de la division 1857-1863.
-- Reste, mesuré sur l'export du 3 octobre 2026 à 17 h 09, un trou de 1860 à
-- 1862 qui n'est pas une annexée :
--
--     ~8,1 km²  le bois de Boulogne      Boulogne jusqu'en 1859, Paris ensuite
--     ~1,6 km²  les Ternes, Porte Maillot  Neuilly jusqu'en 1859, Paris ensuite
--
-- La loi de 1859 ne supprime pas seulement onze communes : elle prend aussi
-- un lambeau à treize voisines. ANR le retire de leur polygone en 1860 et le
-- donne au Paris agrandi (atome 26207), qui ne se dessine pas : Paris reste
-- les 48 quartiers de Vasserot jusqu'à la division de 1863.
--
-- CE QUE CE FICHIER FAIT
-- ======================
-- Même règle que `101` : de 1860 à 1862, le lambeau reste à la commune qui le
-- portait en 1859, donc dans SA circonscription de 1857.
--
--   lambeau(A) = polygone ANR de A au 1859-06-01
--                − ∪ polygones ANR de tous les atomes VIVANTS sur [1860,1863)
--                  (A compris, et les annexées prolongées par `101`)
--
-- Seuls comptent les atomes rattachés à une unité de la Seine sur
-- [1860,1863) — la règle ne doit rien combler hors du département — et les
-- morceaux d'au moins 1 ha. Chaque fenêtre ANR de A qui chevauche
-- [1860,1863) est COUPÉE : la part dans [1860,1863) reçoit le lambeau, le
-- reste garde le polygone d'ANR intact.
--
-- CE QUI EST UNE HYPOTHÈSE
-- ========================
-- La planche 1857-1863 nomme les annexées ; elle ne dit rien des lambeaux.
-- Les laisser voter avec leur ancienne commune jusqu'en 1863 est l'analogie
-- avec les annexées, pas une lecture. La source est marquée
-- `anr+lambeau_102` pour qu'on la retrouve.
--
-- Réversible et rejouable : `lambeaux_1860_trace` garde les fenêtres d'origine
-- et les fenêtres posées. Place dans la chaîne : après `101`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.annexees_1859_trace') IS NULL
       OR NOT EXISTS (SELECT 1 FROM histgis.annexees_1859_trace) THEN
        RAISE EXCEPTION E'Jouer 101 d''abord : les annexées doivent être prolongées\n'
            '  pour que leur sol ne soit pas pris pour un lambeau.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS lambeaux_1860_trace (
    quoi     text      NOT NULL CHECK (quoi IN ('origine', 'pose')),
    atom_id  text      NOT NULL,
    periode  daterange NOT NULL,
    geom     geometry(MultiPolygon, 2154),
    poly_id  text,
    pseudo_t boolean,
    source   text,
    pose_le  timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, atom_id, periode)
);

-- Le calcul part de l'état d'ANR : les fenêtres posées sont remplacées, pour
-- ce calcul, par leurs fenêtres d'origine.
DROP TABLE IF EXISTS t102_anr, t102_viv, t102_lamb, t102_coupe;
CREATE TEMP TABLE t102_anr AS
SELECT g.atom_id, g.periode, g.geom, g.poly_id, g.pseudo_t, g.source
FROM   atom_geom_anr g
WHERE  NOT EXISTS (SELECT 1 FROM lambeaux_1860_trace t
                   WHERE t.quoi = 'pose' AND t.atom_id = g.atom_id AND t.periode = g.periode)
UNION ALL
SELECT atom_id, periode, geom, poly_id, pseudo_t, source
FROM   lambeaux_1860_trace WHERE quoi = 'origine';
CREATE INDEX ON t102_anr USING gist (geom);
CREATE INDEX ON t102_anr (atom_id);

-- Les atomes vivants dans la Seine sur [1860,1863).
CREATE TEMP TABLE t102_viv AS
SELECT DISTINCT m.atom_id
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
WHERE  u.dep = '75'
  AND  m.periode && daterange('1860-01-01', '1863-01-01', '[)');

CREATE TEMP TABLE t102_lamb AS
WITH pre AS (
    SELECT a.atom_id, a.geom
    FROM   t102_anr a JOIN t102_viv v USING (atom_id)
    WHERE  a.periode @> DATE '1859-06-01'
), brut AS (
    SELECT p.atom_id,
           ST_CollectionExtract(ST_MakeValid(ST_Difference(p.geom, coalesce(
               (SELECT ST_Union(o.geom) FROM t102_anr o JOIN t102_viv v USING (atom_id)
                WHERE o.periode && daterange('1860-01-01', '1863-01-01', '[)')
                  AND ST_Intersects(o.geom, p.geom)),
               ST_SetSRID('POLYGON EMPTY'::geometry, 2154)))), 3) AS g
    FROM   pre p
)
SELECT b.atom_id,
       (SELECT ST_Multi(ST_Union(d.geom)) FROM ST_Dump(b.g) d
         WHERE ST_Area(d.geom) >= 10000) AS geom
FROM   brut b;
DELETE FROM t102_lamb WHERE geom IS NULL OR ST_IsEmpty(geom);

-- Les fenêtres coupées : avant 1860, [1860,1863) avec lambeau, après 1863.
CREATE TEMP TABLE t102_coupe AS
WITH r AS (
    SELECT a.*, l.geom AS g_lamb
    FROM   t102_anr a JOIN t102_lamb l USING (atom_id)
    WHERE  a.periode && daterange('1860-01-01', '1863-01-01', '[)')
)
SELECT atom_id, periode * daterange(NULL, '1860-01-01', '[)') AS periode,
       geom, poly_id, pseudo_t, source
FROM r WHERE lower(periode) < DATE '1860-01-01'
UNION ALL
SELECT atom_id, periode * daterange('1860-01-01', '1863-01-01', '[)'),
       ST_Multi(ST_CollectionExtract(ST_MakeValid(ST_Union(geom, g_lamb)), 3)),
       poly_id, pseudo_t, 'anr+lambeau_102'
FROM r
UNION ALL
SELECT atom_id, periode * daterange('1863-01-01', NULL, '[)'),
       geom, poly_id, pseudo_t, source
FROM r WHERE upper(periode) IS NULL OR upper(periode) > DATE '1863-01-01';

\echo ''
\echo '=== 1. Les lambeaux ==='
SELECT l.atom_id, a.insee_geofla, coalesce(n.nom, '?') AS nom,
       round((ST_Area(l.geom) / 1e4)::numeric, 1) AS ha,
       ST_NumGeometries(l.geom) AS morceaux,
       ST_AsText(ST_Transform(ST_PointOnSurface(l.geom), 4326), 4) AS point
FROM   t102_lamb l
JOIN   atom a ON a.atom_id = l.atom_id
LEFT   JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY ST_Area(l.geom) DESC;
-- Attendu : Boulogne-Billancourt ~800 ha (le bois), Neuilly-sur-Seine
-- ~150 ha (les Ternes), et au plus quelques petits lambeaux d'autres
-- communes limitrophes. Rien hors de la Seine.

\echo ''
\echo '=== 2. Les fenêtres ANR coupées ==='
SELECT atom_id, periode, source, round((ST_Area(geom) / 1e4)::numeric, 1) AS ha
FROM   t102_coupe ORDER BY atom_id, lower(periode);

\echo ''
\echo '=== 3. Recouvrement des fenêtres à lambeau avec les vivants, au 1861-06-01 ==='
SELECT c.atom_id,
       round((coalesce(sum(ST_Area(ST_Intersection(c.geom, o.geom))), 0) / 1e4)::numeric, 3) AS ha_recouvert
FROM   t102_coupe c
JOIN   t102_anr o ON o.atom_id <> c.atom_id AND o.periode @> DATE '1861-06-01'
                 AND o.atom_id IN (SELECT atom_id FROM t102_viv)
                 AND ST_Intersects(c.geom, o.geom)
WHERE  c.periode @> DATE '1861-06-01'
GROUP  BY c.atom_id;
-- Attendu : ≈ 0 partout.

\if :{?appliquer}

-- Défaire le passage précédent.
DELETE FROM atom_geom_anr g
 USING lambeaux_1860_trace t
 WHERE t.quoi = 'pose' AND t.atom_id = g.atom_id AND t.periode = g.periode;
INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT atom_id, periode, geom, poly_id, pseudo_t, source
FROM   lambeaux_1860_trace WHERE quoi = 'origine';
TRUNCATE lambeaux_1860_trace;

-- Garder les fenêtres d'origine, les retirer, poser les coupées.
INSERT INTO lambeaux_1860_trace (quoi, atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT DISTINCT 'origine', g.atom_id, g.periode, g.geom, g.poly_id, g.pseudo_t, g.source
FROM   atom_geom_anr g
JOIN   t102_lamb l USING (atom_id)
WHERE  g.periode && daterange('1860-01-01', '1863-01-01', '[)');

DELETE FROM atom_geom_anr g
 USING lambeaux_1860_trace t
 WHERE t.quoi = 'origine' AND t.atom_id = g.atom_id AND t.periode = g.periode;

INSERT INTO atom_geom_anr (atom_id, periode, geom, poly_id, pseudo_t, source)
SELECT atom_id, periode, geom::geometry(MultiPolygon, 2154), poly_id, pseudo_t, source
FROM   t102_coupe;
INSERT INTO lambeaux_1860_trace (quoi, atom_id, periode)
SELECT 'pose', atom_id, periode FROM t102_coupe;

ANALYZE atom_geom_anr;

\echo ''
\echo '=== 4. Posé ==='
SELECT quoi, count(*) FROM lambeaux_1860_trace GROUP BY quoi;

\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte'

\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 102
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 104 — ancien 104_seine_cantons_1955_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e104
-- ============================================================================
-- histgis — seine_idf.sql § 104 : les cantons de banlieue de la
--                                              Seine prolongés jusqu'en 1968
--
--   psql -d histgis -v etape=104 -f sql/seine_idf.sql              -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=104 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- Les 80 communes de banlieue ont leur canton par le jalon de 1954 (`87`, sur
-- [1954, 1955)) et par le report arrière 1941-1953, puis plus rien jusqu'aux
-- cantons des Hauts-de-Seine, de la Seine-Saint-Denis et du Val-de-Marne.
-- `97` (deux bouts 1941-1967) laisse la Seine de côté : les cantons d'après
-- sont ceux de départements neufs, l'accord des deux bouts est impossible.
--
-- Tant que Paris n'avait pas de canton non plus, la page passait d'elle-même
-- en coloration par circonscription et le trou ne se voyait pas. `103` a donné
-- leurs cantons aux arrondissements : la couche cantonale existe désormais
-- de 1955 à 1967, avec Paris seul, et la banlieue y paraît sans canton.
--
-- CE QUE CE FICHIER FAIT — ET C'EST UNE HYPOTHÈSE
-- ===============================================
-- Il prolonge le canton de 1954 de chaque commune jusqu'au 1er janvier 1968
-- — début du jalon cantonal des Hauts-de-Seine, de la Seine-Saint-Denis et du
-- Val-de-Marne (`59`) — ou jusqu'à son rattachement cantonal suivant s'il
-- commence avant.
--
-- Première version (3 octobre 2026) : « jusqu'au rattachement suivant, s'il
-- commence entre 1955 et 1969 ». 25 communes sur 80 restaient sans canton —
-- Puteaux, Boulogne, Saint-Denis… — parce que leur rattachement suivant
-- n'arrive qu'en 1994-1998, ou jamais : les communes multicantonales de 1968
-- passent en fractions, et l'atome-commune n'a plus de canton à lui. C'est l'hypothèse que `88` fait déjà pour les
-- circonscriptions — « la composition n'est lue qu'à 1954 et projetée » — et
-- que `RESTE_A_FAIRE.md` § 4 bis inscrit comme « Confirmer la stabilité
-- cantonale 1945-1968 ». Elle tombe si un canton de banlieue a été remanié
-- entre 1955 et 1967 : la recette 2 donne de quoi le vérifier.
--
-- Réversible et rejouable : `seine_cantons_1955_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS seine_cantons_1955_trace (
    membership_id bigint PRIMARY KEY,
    pose_le timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t104_m, t104_pose;

-- Le canton de 1954 de chaque commune de banlieue (unité de la Seine), hors
-- Paris, hors ce que ce fichier a posé.
CREATE TEMP TABLE t104_m AS
SELECT m.membership_id, m.atom_id, m.unit_id, u.nom AS canton, m.valid_to
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
JOIN   atom a ON a.atom_id = m.atom_id
WHERE  m.niveau = 'canton' AND u.dep = '75'
  AND  m.periode @> DATE '1954-06-01'
  AND  coalesce(a.insee_geofla, '') !~ '^751'
  AND  NOT EXISTS (SELECT 1 FROM seine_cantons_1955_trace t
                   WHERE t.membership_id = m.membership_id);

CREATE TEMP TABLE t104_pose AS
SELECT b.atom_id, b.unit_id, b.canton, b.valid_to AS du,
       (SELECT min(m2.valid_from) FROM membership m2
         WHERE m2.atom_id = b.atom_id AND m2.niveau = 'canton'
           AND m2.valid_from >= b.valid_to
           AND NOT EXISTS (SELECT 1 FROM seine_cantons_1955_trace t
                           WHERE t.membership_id = m2.membership_id)) AS suivant
FROM   t104_m b;
ALTER TABLE t104_pose ADD COLUMN au date;
UPDATE t104_pose SET au = least(coalesce(suivant, DATE '1968-01-01'), DATE '1968-01-01');

\echo ''
\echo '=== 1. Ce qui sera posé ==='
SELECT count(*) FILTER (WHERE au > du)                         AS prolonges,
       count(*) FILTER (WHERE suivant IS NULL)                    AS sans_canton_ensuite,
       count(*) FILTER (WHERE suivant > DATE '1968-01-01')        AS reprise_apres_1968,
       min(du) AS depuis, min(au) AS jusqu_au_plus_tot, max(au) AS jusqu_au_plus_tard
FROM   t104_pose;
-- Attendu : 80 prolongés, depuis 1955-01-01, jusqu'au 1968-01-01.

\echo ''
\echo '=== 2. Pour juger l hypothèse : canton de 1954 → canton suivant ==='
SELECT p.canton AS canton_1954, u2.dep, u2.nom AS canton_suivant, count(*) AS communes
FROM   t104_pose p
JOIN   membership m2 ON m2.atom_id = p.atom_id AND m2.niveau = 'canton' AND m2.valid_from = p.suivant
JOIN   unit u2 ON u2.unit_id = m2.unit_id AND u2.niveau = m2.niveau
GROUP  BY 1, 2, 3 ORDER BY 1, 3;
-- Les cantons de 1967 découpent ceux de 1954 : cette table montre comment.
-- Elle ne prouve pas la stabilité 1955-1967, elle permet de la discuter.

\echo ''
\echo '=== 3. Garde-fou : la période est-elle libre ? ==='
SELECT p.atom_id, m.unit_id, m.periode
FROM   t104_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  p.au > p.du
  AND  NOT EXISTS (SELECT 1 FROM seine_cantons_1955_trace t
                   WHERE t.membership_id = m.membership_id);
-- Attendu : aucune ligne (ce que ce fichier a déjà posé n'y compte pas).

\if :{?appliquer}

DELETE FROM membership m USING seine_cantons_1955_trace t
 WHERE t.membership_id = m.membership_id;
TRUNCATE seine_cantons_1955_trace;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au
    FROM   t104_pose
    WHERE  au > du
    RETURNING membership_id
)
INSERT INTO seine_cantons_1955_trace (membership_id) SELECT membership_id FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 4. Posé ==='
SELECT count(*) AS rattachements_poses FROM seine_cantons_1955_trace;

\echo ''
\echo 'Ensuite : python3 cartes/export_web.py 75 --partition --role histgis_carte'
\echo '          (et 92 93 94 si leurs cartes doivent montrer la Seine d avant 1968)'

\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 104
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 125 — ancien 125_circo_1967_petite_couronne.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e125
-- ============================================================================
-- histgis — seine_idf.sql § 125 : les circonscriptions de la
--           loi du 12 juillet 1966 dans les Hauts-de-Seine, la
--           Seine-Saint-Denis et le Val-de-Marne
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=125 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=125 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=125 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- De 1968 au 24 novembre 1986, les 123 communes des 92, 93 et 94 n'avaient
-- aucune circonscription : `88` arrête la Seine au 1er janvier 1968, la
-- Seine-et-Oise de 1958 n'est pas transcrite, et `28` ne commence qu'en 1986.
-- C'est la ligne « 1968-1985 — la banlieue passe aux 92, 93, 94 » du § 4 bis
-- de RESTE_A_FAIRE.
--
-- LA SOURCE
-- =========
-- Gaudillère, cartes « 1967-1986 (1) — 1 : Loi du 12 juillet 1966 » des
-- trois départements (photos 130 à 132 de `photos/1940_1995/`, p. 683 sq.).
-- Le fond est COMMUNAL (« N.B. : le fond de carte représente les communes, et
-- non les cantons ») et aucune commune n'y est divisée : la règle est donc une
-- liste de communes par circonscription, lue le 24 octobre 2026. Contrôle de
-- lecture : chaque département est couvert exactement, 36 + 40 + 47 communes,
-- ni absente ni double (recette 1).
--
-- Lectures qui ont demandé un agrandissement : Vaucresson est séparée de
-- Rueil et de Garches par le trait fort, pas de Marnes (9e et non 8e) ; le
-- trait Stains / La Courneuve est fin (Stains en 3e avec La Courneuve et
-- Aubervilliers) ; Joinville est séparée de Nogent et de Saint-Maurice, pas de
-- Saint-Maur (5e), et Champigny n'est séparée de Nogent que par un trait fin
-- (6e).
--
-- LA DATE
-- =======
-- La loi a joué aux législatives de mars 1967. La base fait pourtant commencer
-- ces unités au 1er janvier 1968, date à laquelle les départements naissent :
-- `88` a posé les circonscriptions de la Seine de 1958 jusqu'à cette date, et
-- une unité `dep = 92` portée par des atomes encore rangés dans la Seine
-- referait le « 99 fantôme » de la Meurthe (RESTE_A_FAIRE § 0 bis a). Les dix
-- mois de 1967 restent donc dans la Seine de 1958 : un écart CONNU, écrit ici,
-- à reprendre avec `88` le jour où l'on bougera la naissance des départements.
--
-- QUELS ATOMES
-- ============
-- Une commune entière va dans une circonscription : il suffit de choisir les
-- atomes qui la DESSINENT à chaque date. Règle, intervalle par intervalle
-- (les bornes sont celles des rattachements cantonaux des atomes de la
-- commune dans la fenêtre) :
--   * les atomes qui ont un canton à cette date ;
--   * à défaut — trou cantonal, Colombes de 1968 à 1998 par exemple —, les
--     atomes qui portent la circonscription de 1986 au 24 novembre 1986 :
--     ce sont eux que la carte dessine juste après, et c'est la continuité
--     que la page montrera ;
--   * à défaut encore, l'atome non fractionnaire de la commune.
-- Le défaut est compté en recette 3 : ce sont des communes dont la carte
-- cantonale est vide et la carte des circonscriptions pleine.
--
-- Réversible : `circo_1967_trace`. Rejouable : retire sa trace avant de poser.
-- Il LIT les cantons : il passe après ce qui en pose, à côté de `122`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set du '1968-01-01'
\set au '1986-11-24'

CREATE TABLE IF NOT EXISTS circo_1967_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM circo_1967_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_1967_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_1967_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM circo_1967_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- ---------------------------------------------------------------------------
-- La lecture de l'atlas : département, circonscription, INSEE, nom lu
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t125_lu;
CREATE TEMP TABLE t125_lu (dep text, circo int, insee text, nom text);
INSERT INTO t125_lu VALUES
('92', 1,'92036','Gennevilliers'), ('92', 1,'92078','Villeneuve-la-Garenne'),
('92', 2,'92004','Asnières-sur-Seine'),
('92', 3,'92025','Colombes'), ('92', 3,'92009','Bois-Colombes'),
('92', 4,'92024','Clichy'), ('92', 4,'92044','Levallois-Perret'),
('92', 5,'92026','Courbevoie'), ('92', 5,'92035','La Garenne-Colombes'),
('92', 6,'92051','Neuilly-sur-Seine'), ('92', 6,'92062','Puteaux'),
('92', 7,'92050','Nanterre'), ('92', 7,'92073','Suresnes'),
('92', 8,'92063','Rueil-Malmaison'), ('92', 8,'92033','Garches'),
('92', 8,'92064','Saint-Cloud'),
('92', 9,'92076','Vaucresson'), ('92', 9,'92047','Marnes-la-Coquette'),
('92', 9,'92077','Ville-d''Avray'), ('92', 9,'92072','Sèvres'),
('92', 9,'92022','Chaville'), ('92', 9,'92048','Meudon'),
('92',10,'92012','Boulogne-Billancourt'),
('92',11,'92040','Issy-les-Moulineaux'), ('92',11,'92075','Vanves'),
('92',11,'92046','Malakoff'),
('92',12,'92023','Clamart'), ('92',12,'92020','Châtillon'),
('92',12,'92032','Fontenay-aux-Roses'), ('92',12,'92060','Le Plessis-Robinson'),
('92',12,'92071','Sceaux'), ('92',12,'92019','Châtenay-Malabry'),
('92',13,'92049','Montrouge'), ('92',13,'92007','Bagneux'),
('92',13,'92014','Bourg-la-Reine'), ('92',13,'92002','Antony'),

('93', 1,'93031','Épinay-sur-Seine'), ('93', 1,'93079','Villetaneuse'),
('93', 1,'93059','Pierrefitte-sur-Seine'), ('93', 1,'93039','L''Île-Saint-Denis'),
('93', 1,'93070','Saint-Ouen'),
('93', 2,'93066','Saint-Denis'),
('93', 3,'93072','Stains'), ('93', 3,'93027','La Courneuve'),
('93', 3,'93001','Aubervilliers'),
('93', 4,'93030','Dugny'), ('93', 4,'93013','Le Bourget'),
('93', 4,'93029','Drancy'), ('93', 4,'93008','Bobigny'),
('93', 5,'93010','Bondy'), ('93', 5,'93057','Les Pavillons-sous-Bois'),
('93', 5,'93077','Villemomble'), ('93', 5,'93053','Noisy-le-Sec'),
('93', 5,'93063','Romainville'),
('93', 6,'93055','Pantin'), ('93', 6,'93061','Le Pré-Saint-Gervais'),
('93', 6,'93045','Les Lilas'), ('93', 6,'93006','Bagnolet'),
('93', 7,'93048','Montreuil'), ('93', 7,'93064','Rosny-sous-Bois'),
('93', 8,'93007','Le Blanc-Mesnil'), ('93', 8,'93005','Aulnay-sous-Bois'),
('93', 8,'93071','Sevran'), ('93', 8,'93078','Villepinte'),
('93', 8,'93073','Tremblay-lès-Gonesse'),
('93', 9,'93046','Livry-Gargan'), ('93', 9,'93062','Le Raincy'),
('93', 9,'93014','Clichy-sous-Bois'), ('93', 9,'93015','Coubron'),
('93', 9,'93074','Vaujours'), ('93', 9,'93047','Montfermeil'),
('93', 9,'93032','Gagny'), ('93', 9,'93049','Neuilly-Plaisance'),
('93', 9,'93050','Neuilly-sur-Marne'), ('93', 9,'93033','Gournay-sur-Marne'),
('93', 9,'93051','Noisy-le-Grand'),

('94', 1,'94037','Gentilly'), ('94', 1,'94003','Arcueil'),
('94', 1,'94043','Le Kremlin-Bicêtre'), ('94', 1,'94016','Cachan'),
('94', 1,'94076','Villejuif'),
('94', 2,'94038','L''Haÿ-les-Roses'), ('94', 2,'94021','Chevilly-Larue'),
('94', 2,'94034','Fresnes'), ('94', 2,'94065','Rungis'),
('94', 2,'94073','Thiais'), ('94', 2,'94022','Choisy-le-Roi'),
('94', 2,'94054','Orly'),
('94', 3,'94041','Ivry-sur-Seine'), ('94', 3,'94081','Vitry-sur-Seine'),
('94', 4,'94018','Charenton-le-Pont'), ('94', 4,'94069','Saint-Maurice'),
('94', 4,'94002','Alfortville'), ('94', 4,'94046','Maisons-Alfort'),
('94', 5,'94068','Saint-Maur-des-Fossés'), ('94', 5,'94028','Créteil'),
('94', 5,'94011','Bonneuil-sur-Marne'), ('94', 5,'94042','Joinville-le-Pont'),
('94', 6,'94052','Nogent-sur-Marne'), ('94', 6,'94058','Le Perreux-sur-Marne'),
('94', 6,'94015','Bry-sur-Marne'), ('94', 6,'94017','Champigny-sur-Marne'),
('94', 7,'94080','Vincennes'), ('94', 7,'94067','Saint-Mandé'),
('94', 7,'94033','Fontenay-sous-Bois'),
('94', 8,'94077','Villeneuve-le-Roi'), ('94', 8,'94001','Ablon-sur-Seine'),
('94', 8,'94078','Villeneuve-Saint-Georges'), ('94', 8,'94074','Valenton'),
('94', 8,'94044','Limeil-Brévannes'), ('94', 8,'94004','Boissy-Saint-Léger'),
('94', 8,'94071','Sucy-en-Brie'), ('94', 8,'94048','Marolles-en-Brie'),
('94', 8,'94070','Santeny'), ('94', 8,'94075','Villecresnes'),
('94', 8,'94047','Mandres-les-Roses'), ('94', 8,'94056','Périgny'),
('94', 8,'94053','Noiseau'), ('94', 8,'94055','Ormesson-sur-Marne'),
('94', 8,'94060','La Queue-en-Brie'), ('94', 8,'94019','Chennevières-sur-Marne'),
('94', 8,'94059','Le Plessis-Trévise'), ('94', 8,'94079','Villiers-sur-Marne');

DROP TABLE IF EXISTS t125_nom;
CREATE TEMP TABLE t125_nom (dep text, nom text);
INSERT INTO t125_nom VALUES ('92','Hauts-de-Seine'), ('93','Seine-Saint-Denis'),
                            ('94','Val-de-Marne');

\echo ''
\echo '=== 1. Lecture : chaque commune une fois, chaque département entier ==='
\echo '    (attendu : 36 / 40 / 47, doubles 0, absentes 0, inconnues 0)'
SELECT l.dep, count(*) AS lues, count(DISTINCT l.insee) AS distinctes,
       count(DISTINCT l.circo) AS circos,
       (SELECT count(DISTINCT a.insee_geofla) FROM atom a
         WHERE left(a.insee_geofla, 2) = l.dep) AS communes_base,
       (SELECT count(DISTINCT a.insee_geofla) FROM atom a
         WHERE left(a.insee_geofla, 2) = l.dep
           AND a.insee_geofla NOT IN (SELECT insee FROM t125_lu)) AS absentes,
       count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM atom a
                                           WHERE a.insee_geofla = l.insee)) AS inconnues
  FROM t125_lu l GROUP BY l.dep ORDER BY 1;

-- ---------------------------------------------------------------------------
-- Les intervalles : bornes cantonales des atomes de la commune dans la fenêtre
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t125_borne;
CREATE TEMP TABLE t125_borne AS
SELECT DISTINCT l.insee, b AS d
  FROM t125_lu l
  JOIN LATERAL (
        SELECT :'du'::date AS b UNION SELECT :'au'::date
        UNION
        SELECT x FROM membership m JOIN atom a USING (atom_id),
               LATERAL (VALUES (m.valid_from), (m.valid_to)) v(x)
         WHERE a.insee_geofla = l.insee AND m.niveau = 'canton'
           AND x > :'du'::date AND x < :'au'::date) z ON true;

DROP TABLE IF EXISTS t125_inter;
CREATE TEMP TABLE t125_inter AS
SELECT insee, d AS du, lead(d) OVER (PARTITION BY insee ORDER BY d) AS au
  FROM t125_borne;
DELETE FROM t125_inter WHERE au IS NULL;

DROP TABLE IF EXISTS t125_brut;
CREATE TEMP TABLE t125_brut AS
WITH actifs AS (
    SELECT i.insee, i.du, i.au, a.atom_id, 'canton'::text AS voie
      FROM t125_inter i
      JOIN atom a ON a.insee_geofla = i.insee
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'canton' AND m.periode @> i.du)
), repli86 AS (
    SELECT i.insee, i.du, i.au, a.atom_id, 'circo_1986'::text AS voie
      FROM t125_inter i
      JOIN atom a ON a.insee_geofla = i.insee
     WHERE NOT EXISTS (SELECT 1 FROM actifs x WHERE x.insee = i.insee AND x.du = i.du)
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'circo' AND m.periode @> :'au'::date)
), entier AS (
    SELECT i.insee, i.du, i.au, a.atom_id, 'entier'::text AS voie
      FROM t125_inter i
      JOIN atom a ON a.insee_geofla = i.insee AND NOT a.fraction
     WHERE NOT EXISTS (SELECT 1 FROM actifs x WHERE x.insee = i.insee AND x.du = i.du)
       AND NOT EXISTS (SELECT 1 FROM repli86 x WHERE x.insee = i.insee AND x.du = i.du)
)
SELECT * FROM actifs UNION ALL SELECT * FROM repli86 UNION ALL SELECT * FROM entier;

-- Fusion des intervalles contigus d'un même atome (îlots)
DROP TABLE IF EXISTS t125_pose;
CREATE TEMP TABLE t125_pose AS
WITH o AS (
    SELECT b.*, l.dep, l.dep || '-' || lpad(l.circo::text, 2, '0') || '@1967' AS unit_id,
           CASE WHEN b.du = lag(b.au) OVER (PARTITION BY b.atom_id ORDER BY b.du)
                THEN 0 ELSE 1 END AS neuf
      FROM t125_brut b JOIN t125_lu l USING (insee)
), g AS (
    SELECT o.*, sum(neuf) OVER (PARTITION BY atom_id ORDER BY du) AS ilot FROM o
)
SELECT atom_id, insee, dep, unit_id, min(du) AS valid_from, max(au) AS valid_to,
       string_agg(DISTINCT voie, '+') AS voie
  FROM g GROUP BY atom_id, insee, dep, unit_id, ilot;

\echo ''
\echo '=== 2. Ce qui sera posé ==='
SELECT dep, count(DISTINCT unit_id) AS circos, count(DISTINCT insee) AS communes,
       count(DISTINCT atom_id) AS atomes, count(*) AS rattachements
  FROM t125_pose GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 3. Communes portées hors canton (trou cantonal dans la fenêtre) ==='
SELECT p.dep, p.insee, l.nom, p.voie, min(p.valid_from) AS du, max(p.valid_to) AS au,
       count(DISTINCT p.atom_id) AS atomes
  FROM t125_pose p JOIN t125_lu l USING (insee)
 WHERE p.voie <> 'canton'
 GROUP BY 1, 2, 3, 4 ORDER BY 1, 2;

\echo ''
\echo '=== 4. Garde-fou : couverture sans trou de [1968, 1986-11-24) par commune (attendu : zéro) ==='
SELECT l.insee, l.nom
  FROM t125_lu l
 WHERE NOT EXISTS (
       SELECT 1 FROM (SELECT range_agg(daterange(valid_from, valid_to)) r
                        FROM t125_pose p WHERE p.insee = l.insee) z
        WHERE z.r = datemultirange(daterange(:'du', :'au')));

\echo ''
\echo '=== 5. Garde-fou : périodes déjà prises au niveau circo (attendu : zéro) ==='
DROP TABLE IF EXISTS t125_pris;
CREATE TEMP TABLE t125_pris AS
SELECT p.atom_id, p.insee, m.unit_id, m.valid_from, m.valid_to
  FROM t125_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
SELECT * FROM t125_pris ORDER BY 1 LIMIT 30;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t125_lu l
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = l.insee);
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) lue(s) sans atome. Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t125_lu GROUP BY 1 HAVING count(*) > 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) lue(s) deux fois. Recette 1.', n; END IF;
    SELECT count(*) INTO n FROM t125_pris;
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) existent déjà. Ce fichier COMBLE. Recette 5.', n;
    END IF;
    SELECT count(*) INTO n FROM (SELECT DISTINCT unit_id FROM t125_pose) d JOIN unit u USING (unit_id);
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) déjà en base hors trace.', n; END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT DISTINCT p.unit_id, 'circo', p.dep, split_part(p.unit_id, '@', 1),
           'uninominal', 1967,
           n.nom || ' ' || ltrim(substr(p.unit_id, 4, 2), '0')
             || CASE WHEN substr(p.unit_id, 4, 2) = '01' THEN 're' ELSE 'e' END
             || ' circonscription (1967-1986)', false
      FROM t125_pose p JOIN t125_nom n USING (dep)
    RETURNING unit_id
)
INSERT INTO circo_1967_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT p.unit_id,
       n.nom || ' ' || ltrim(substr(p.unit_id, 4, 2), '0')
         || CASE WHEN substr(p.unit_id, 4, 2) = '01' THEN 're' ELSE 'e' END
         || ' circonscription', :'du'::date, :'au'::date
  FROM t125_pose p JOIN t125_nom n USING (dep);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t125_pose
    RETURNING membership_id
)
INSERT INTO circo_1967_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 6. Posé ==='
SELECT quoi, count(*) FROM circo_1967_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 7. Communes des 92, 93, 94 sans aucune circonscription, au 1er juillet (attendu : 0 partout) ==='
SELECT y AS annee,
       count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership m JOIN atom a USING (atom_id)
            WHERE a.insee_geofla = l.insee AND m.niveau = 'circo'
              AND m.periode @> make_date(y, 7, 1))) AS sans_circo
  FROM t125_lu l, generate_series(1968, 1986) y
 GROUP BY y ORDER BY y;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 125
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 127 — ancien 127_seine_et_oise_1955_1967.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e127
-- ============================================================================
-- histgis — seine_idf.sql § 127 : les cantons de la Seine-et-Oise
-- entre le jalon de 1954 et la naissance des nouveaux départements
--
--   ESSAI (défaut) :  psql -d histgis -v etape=127 -f sql/seine_idf.sql
--   POSE          :  psql -d histgis -v poser=on -v etape=127 -f sql/seine_idf.sql
--   DÉFAIRE SEUL  :  psql -d histgis -v defaire=on -v etape=127 -f sql/seine_idf.sql
--   (depuis la RACINE du dépôt : le \copy est relatif au répertoire de lancement)
--
-- Une transaction : sans `-v poser=on`, tout est calculé, affiché, ROLLBACK.
-- Mécanique et trace de `121` : `p127_trace` garde ce qui est inséré, et
-- chaque période d'un autre fichier retirée (ligne entière, même identifiant).
--
-- POURQUOI
-- ========
-- Mesuré le 24 octobre 2026 (`build/diag/petite_couronne_trous.sql`) : la
-- Seine-et-Oise n'avait presque aucun canton de 1955 à 1967. Le jalon de 1954
-- s'arrête au 1er janvier 1955 ; celui de 1968 porte les cantons des nouveaux
-- départements, sous d'autres codes et d'autres noms ; `97`, `120` et `110` ne
-- comblent un trou que si ses deux bords s'accordent. Ici ils ne s'accordent
-- presque jamais : la S&O a été redécoupée en 1964, puis démembrée. Chaville,
-- Garches, Meudon : Sèvres en 1954, Chaville en 1968, rien entre. Et 123
-- communes de l'actuel 78/91/95 ne sont pas même au jalon de 1954 (pages du
-- recensement que l'OCR n'a pas rendues : `cog1954/communes_1954_redecoupe.csv`
-- ne les a pas).
--
-- LES SOURCES — tous les actes cantonaux de S&O de 1941 à 1967
-- =============================================================
-- Les tables analytiques du JO sont lues pour chaque année de 1941 à 1967
-- (`cantons/tables_jo_couverture.csv`). Elles ne donnent en S&O que :
--   * Livilliers au canton de Pontoise — table 1951, p. 5233 ;
--   * Hérouville au canton de Pontoise — table 1959, p. 6086. Date de parution
--     estimée par la page : celle de Vatteville, même page (1959-06-18,
--     `cantons/transferts_tables_jo.csv`) ; effet le lendemain (règle C de `110`).
--     `cantons/transferts_tables.py` l'avait perdue, comme Fressinières ;
--   * Hargeville au canton de Mantes-la-Jolie — D. du 24 août 1962, table 1962,
--     p. 8477. Parution non lue ; effet posé au lendemain de la SIGNATURE
--     (1962-08-25) : quelques jours d'avance au plus ;
--   * les décrets du 28 janvier 1964 (JO du 30, p. 1090-1092) : seize articles,
--     41 cantons → 67. Art. 1er : Méry-sur-Oise à Pontoise, Butry-sur-Oise à
--     L'Isle-Adam (rattachements, effet 1964-01-31, posés par `110`) ; art. 2 à
--     16 : vingt cantons remplacés par quarante-six, effet au premier tour des
--     cantonales, 1964-03-08 (règle C de `110`). Transcrits dans
--     `cantons/composition_complement.csv` (jo = JORF_19640130_25), à trois
--     exceptions près, rendues ici (§ 2) d'après `jorf_txt/JORF_19640130_25_col.txt` :
--     le canton de MONTGERON (art. 9 : Crosne, Draveil, Montgeron,
--     Vigneux-sur-Seine) et SOISY-SUR-SEINE (art. 8, Corbeil-Essonnes-Nord)
--     manquent au CSV ;
--   * le décret n° 66-338 du 2 juin 1966 (JO du 3, p. 4421) crée le canton de
--     Saint-Arnoult-en-Yvelines « en vue de la constitution du conseil général
--     des Yvelines » : il n'a d'effet qu'avec ce conseil, au 1er janvier 1968.
--     Rien à poser en S&O. Les décrets n° 66-339 et 66-340 ne touchent que les
--     arrondissements ; les n° 67-589 à 67-594 sont le jalon de 1968.
-- Le registre `acte_effet` et l'annexe VII n'ajoutent rien en S&O sur la période.
--
-- CE QUI EST POSÉ, ATOME PAR ATOME, DANS LA FENÊTRE [1955-01-01, 1968-01-01)
-- ==========================================================================
-- 1. Le canton de 1955 (« C55 ») :
--      * celui du jalon de 1954 pour l'atome (1954-07-01) ;
--      * sinon, pour une commune absente du jalon, le canton de 1940 (TRF-GIS),
--        corrigé des actes 1941-1954 ci-dessus (Livilliers). Aucun acte ne
--        touche les autres : c'est la règle d'absence d'acte de `110` et `121`,
--        étendue à 1941-1954 et marquée `trf1940` dans la recette.
-- 2. Les rattachements datés (Hérouville, Hargeville, Méry, Butry, Achères).
-- 3. Au 1964-03-08, le canton du décret si la commune y est NOMMÉE ; si elle
--    ne l'est pas et que son canton n'est pas remplacé, il continue jusqu'en
--    1968 ; si son canton est remplacé et qu'elle n'est nommée nulle part, rien
--    (recette 4, attendu : vide).
-- 4. Garde-fou : une commune nommée en 1964 dans un canton créé « en
--    remplacement du canton X » doit avoir X pour C55. Sinon rien n'est posé
--    avant 1964 pour elle (recette 4).
--
-- LES QUATRE VILLES DIVISÉES EN 1964 NE REÇOIVENT RIEN DE 1964 À 1968
-- ===================================================================
-- Argenteuil (Nord / Sud, par une liste de rues), Sarcelles (Écouen-Lochères /
-- Sarcelles-Centre, par l'axe de la déviation de la RN 16), Corbeil-Essonnes
-- (Nord / Sud, « tracé vert / tracé rouge » d'un plan annexé non publié) et
-- Versailles (quatre cantons, même chose). La trame n'a pas les fractions qui
-- suivent ces lignes. L'atome d'Essonnes (fusionnée dans Corbeil en 1951) suit
-- Corbeil. Elles gardent leur canton jusqu'au 1964-03-08.
--
-- LES UNITÉS DE 1964-1967 SONT DU DÉPARTEMENT 78
-- ==============================================
-- `110` avait posé 59 rattachements au 1964-03-08 sous les unités de 1968 du
-- même nom (9237 Sèvres, 9324 Le Raincy, 9525 Taverny…), qui sont des 92, 93,
-- 94, 91, 95. L'export range un atome par le `dep` de l'unité : la S&O de 1965
-- serait coupée en deux, ses cantons dans le 92, sa circonscription dans le
-- 78 — le défaut du « 99 fantôme » (JOURNAL, 6 septembre 2026). Et `113` borne
-- la vie d'un atome par ses cantons DU DÉPARTEMENT : la circonscription de 1958
-- s'y arrêterait au 1964-03-08. Ce fichier retire donc ces 59 périodes (trace,
-- restaurées par `-v defaire=on`) et pose :
--   * le canton qui GARDE son nom sous l'unité d'avant 1964 (7836 Sèvres,
--     7804 Boissy-Saint-Léger, 7810 Écouen, renommé Écouen-Lochères par une
--     version…) ;
--   * les 25 cantons nouveaux (Argenteuil-Nord n'a que sa fraction de ville)
--     sous une unité créée ici, `C78-<nom>`, comme `117` (`C17-Rochefort`).
-- Trois périodes de `110` en furent la preuve par l'erreur : Andilly, Margency
-- et Soisy-sous-Montmorency, au canton de MONTMORENCY en 1964 (art. 3),
-- étaient posées à l'unité de Soisy-sous-Montmorency, canton créé en 1967.
--
-- APRÈS CE FICHIER : `113` (par la séquence du README, § 4, point 3), `122`.
-- AVANT de rejouer `110` : défaire celui-ci (`-v defaire=on`), rejouer, reposer.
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
CREATE TABLE IF NOT EXISTS p127_trace (
    quoi          text   NOT NULL CHECK (quoi IN ('insere', 'retire', 'unit', 'version')),
    membership_id bigint,
    atom_id       text,
    unit_id       text,
    niveau        text,
    ancien_from   date,
    ancien_to     date,
    pose          timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p127_trace t
 WHERE t.quoi = 'insere' AND t.membership_id = m.membership_id;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p127_trace WHERE quoi = 'retire';
DELETE FROM unit_version v USING p127_trace t
 WHERE t.quoi = 'version' AND t.unit_id = v.unit_id
   AND v.valid_from = t.ancien_from AND v.valid_to = t.ancien_to;
DELETE FROM unit u USING p127_trace t
 WHERE t.quoi = 'unit' AND t.unit_id = u.unit_id;
TRUNCATE p127_trace;

\if :defaire
\echo '== 127 DÉFAIT (COMMIT) : insertions et unités retirées, périodes de 110 rendues.'
COMMIT;
\q
\endif

-- ---------------------------------------------------------------------------
-- 2. Les lectures
-- ---------------------------------------------------------------------------
\set debut '1955-01-01'
\set refonte '1964-03-08'
\set fin '1968-01-01'

-- Le décret du 28 janvier 1964, tel que `composition_complement.csv` le porte
CREATE TEMP TABLE t127_csv (
    jo text, decret text, date date, dep text, canton text, nom_texte text,
    insee text, nom_ref text, dep_insee text, appariement text, attribution text,
    legifrance_url text);
\copy t127_csv FROM 'cantons/composition_complement.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE t127_compo AS
SELECT canton, insee, nom_texte, 'composition_complement.csv'::text AS source
  FROM t127_csv
 WHERE jo = 'JORF_19640130_25' AND dep IN ('78', '91', '92', '93', '94', '95')
   AND insee <> '';
-- ce que le CSV n'a pas transcrit (JO du 30 janvier 1964, p. 1090-1091)
INSERT INTO t127_compo VALUES
    ('Montgeron', '91191', 'Crosne', 'JO art. 9'),
    ('Montgeron', '91201', 'Draveil', 'JO art. 9'),
    ('Montgeron', '91421', 'Montgeron', 'JO art. 9'),
    ('Montgeron', '91657', 'Vigneux-sur-Seine', 'JO art. 9'),
    ('Corbeil-Essonnes-Nord', '91600', 'Soisy-sur-Seine', 'JO art. 8');

-- Canton de 1964 → unité (dep 78) et canton remplacé
CREATE TEMP TABLE t127_unite (
    canton text PRIMARY KEY, unit_id text NOT NULL, remplace text[] NOT NULL,
    cree boolean NOT NULL, nom text NOT NULL);
INSERT INTO t127_unite VALUES
-- art. 2
('Boissy-Saint-Léger',       '7804',                       '{7804}', false, 'Boissy-Saint-Léger'),
('Chennevières-sur-Marne',   'C78-Chennevières-sur-Marne', '{7804}', true,  'Chennevières-sur-Marne'),
-- art. 3
('Montmorency',              '7829',                       '{7829}', false, 'Montmorency'),
('Enghien-les-Bains',        'C78-Enghien-les-Bains',      '{7829}', true,  'Enghien-les-Bains'),
-- art. 4
('Taverny',                  '7837',                       '{7837}', false, 'Taverny'),
('Saint-Leu-la-Forêt',       'C78-Saint-Leu-la-Forêt',     '{7837}', true,  'Saint-Leu-la-Forêt'),
-- art. 5
('Poissy',                   '7831',                       '{7831}', false, 'Poissy'),
('Conflans-Sainte-Honorine', 'C78-Conflans-Sainte-Honorine','{7831}', true, 'Conflans-Sainte-Honorine'),
-- art. 6 (Achères vient de Maisons-Laffitte : rattachement, § 3)
('Saint-Germain-en-Laye',    '7835',                       '{7835}', false, 'Saint-Germain-en-Laye'),
('Chatou',                   'C78-Chatou',                 '{7835}', true,  'Chatou'),
-- art. 7
('Ecouen-Lochères',          '7810',                       '{7810}', false, 'Écouen-Lochères'),
('Sarcelles-Centre',         'C78-Sarcelles-Centre',       '{7810}', true,  'Sarcelles-Centre'),
-- art. 8
('Corbeil-Essonnes-Nord',    'C78-Corbeil-Essonnes-Nord',  '{7807}', true,  'Corbeil-Essonnes-Nord'),
('Corbeil-Essonnes-Sud',     'C78-Corbeil-Essonnes-Sud',   '{7807}', true,  'Corbeil-Essonnes-Sud'),
-- art. 9
('Villeneuve-Saint-Georges', '7841',                       '{7841}', false, 'Villeneuve-Saint-Georges'),
('Montgeron',                'C78-Montgeron',              '{7841}', true,  'Montgeron'),
('Brunoy',                   'C78-Brunoy',                 '{7841}', true,  'Brunoy'),
-- art. 10
('Aulnay-sous-Bois',         '7803',                       '{7803}', false, 'Aulnay-sous-Bois'),
('Blanc-Mesnil',             'C78-Le-Blanc-Mesnil',        '{7803}', true,  'Le Blanc-Mesnil'),
('Sevran',                   'C78-Sevran',                 '{7803}', true,  'Sevran'),
-- art. 11
('Raincy',                   '7833',                       '{7833}', false, 'Le Raincy'),
('Livry-Gargan',             'C78-Livry-Gargan',           '{7833}', true,  'Livry-Gargan'),
('Neuilly-Plaisance',        'C78-Neuilly-Plaisance',      '{7833}', true,  'Neuilly-Plaisance'),
-- art. 12
('Marly-le-Roi',             '7824',                       '{7824}', false, 'Marly-le-Roi'),
('Rueil-Malmaison',          'C78-Rueil-Malmaison',        '{7824}', true,  'Rueil-Malmaison'),
('Celle-Saint-Cloud',        'C78-La-Celle-Saint-Cloud',   '{7824}', true,  'La Celle-Saint-Cloud'),
-- art. 13
('Sèvres',                   '7836',                       '{7836}', false, 'Sèvres'),
('Meudon',                   'C78-Meudon',                 '{7836}', true,  'Meudon'),
('Saint-Cloud',              'C78-Saint-Cloud',            '{7836}', true,  'Saint-Cloud'),
-- art. 14 (Argenteuil-Nord : la seule fraction de ville, rien à porter)
('Argenteuil-Sud',           'C78-Argenteuil-Sud',         '{7801}', true,  'Argenteuil-Sud'),
('Cormeilles-en-Parisis',    'C78-Cormeilles-en-Parisis',  '{7801}', true,  'Cormeilles-en-Parisis'),
('Houilles',                 'C78-Houilles',               '{7801}', true,  'Houilles'),
-- art. 15
('Longjumeau',               '7818',                       '{7818}', false, 'Longjumeau'),
('Massy',                    'C78-Massy',                  '{7818}', true,  'Massy'),
('Villeneuve-le-Roi',        'C78-Villeneuve-le-Roi',      '{7818}', true,  'Villeneuve-le-Roi'),
('Athis-Mons',               'C78-Athis-Mons',             '{7818}', true,  'Athis-Mons'),
('Savigny-sur-Orge',         'C78-Savigny-sur-Orge',       '{7818}', true,  'Savigny-sur-Orge'),
('Juvisy-sur-Orge',          'C78-Juvisy-sur-Orge',        '{7818}', true,  'Juvisy-sur-Orge'),
-- art. 16
('Versailles-Nord',          '7838',                       '{7838,7839,7840}', false, 'Versailles-Nord'),
('Versailles-Nord-Ouest',    'C78-Versailles-Nord-Ouest',  '{7838,7839,7840}', true,  'Versailles-Nord-Ouest'),
('Versailles-Ouest',         '7839',                       '{7838,7839,7840}', false, 'Versailles-Ouest'),
('Versailles-Sud',           '7840',                       '{7838,7839,7840}', false, 'Versailles-Sud');

-- Les villes divisées par le décret : aucun canton de 1964 à 1968
CREATE TEMP TABLE t127_divisee (insee text PRIMARY KEY, nom text);
INSERT INTO t127_divisee VALUES
    ('95018', 'Argenteuil'), ('95585', 'Sarcelles'), ('91174', 'Corbeil-Essonnes'),
    ('78221', 'Essonnes (dans Corbeil-Essonnes depuis 1951)'), ('78646', 'Versailles');

-- Les rattachements datés. `c55` : l'acte d'avant 1955 qui fixe le canton de
-- 1955 d'une commune absente du jalon.
CREATE TEMP TABLE t127_acte (
    insee text, effet date, unit_id text, c55 boolean, source text);
INSERT INTO t127_acte VALUES
    ('95341', '1955-01-01', '7832', true,  'Livilliers à Pontoise, table 1951 p. 5233'),
    ('95308', '1959-06-19', '7832', false, 'Hérouville à Pontoise, table 1959 p. 6086 (parution estimée 1959-06-18)'),
    ('78300', '1962-08-25', '7822', false, 'Hargeville à Mantes-la-Jolie, D. 24 août 1962, table 1962 p. 8477'),
    ('95394', '1964-01-31', '7832', false, 'Méry-sur-Oise à Pontoise, D. 28 janv. 1964 art. 1er'),
    ('95120', '1964-01-31', '7815', false, 'Butry-sur-Oise à L''Isle-Adam, D. 28 janv. 1964 art. 1er'),
    ('78005', '1964-01-31', '7835', false, 'Achères à Saint-Germain-en-Laye, D. 28 janv. 1964 art. 6');

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t127_compo c
     WHERE NOT EXISTS (SELECT 1 FROM t127_unite u WHERE u.canton = c.canton);
    IF n > 0 THEN RAISE EXCEPTION '% ligne(s) du décret sans unité dans t127_unite', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t127_compo GROUP BY 1 HAVING count(*) > 1) x;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) nommée(s) dans deux cantons de 1964', n; END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 3. Les porteurs, leur canton de 1955, et la suite voulue
-- ---------------------------------------------------------------------------
-- Porteur : un atome au jalon de 1954 dans une unité de S&O (78xx), ou, pour
-- une commune absente du jalon, un atome qui portait un canton de S&O en 1940.
CREATE TEMP TABLE t127_porteur AS
SELECT DISTINCT ON (m.atom_id) m.atom_id, a.cassini, a.insee_geofla AS insee,
       m.unit_id AS c55, 'jalon1954'::text AS origine
  FROM membership m JOIN atom a USING (atom_id)
 WHERE m.niveau = 'canton' AND m.unit_id ~ '^78[0-9]{2}$'
   AND m.periode @> date '1954-07-01'
 ORDER BY m.atom_id;
INSERT INTO t127_porteur
SELECT DISTINCT ON (m.atom_id) m.atom_id, a.cassini, a.insee_geofla, m.unit_id, 'trf1940'
  FROM membership m JOIN atom a USING (atom_id)
 WHERE m.niveau = 'canton' AND m.unit_id ~ '^78[0-9]{2}$'
   AND m.valid_to = '1941-01-01'
   AND NOT EXISTS (SELECT 1 FROM membership k JOIN atom b USING (atom_id)
                    WHERE b.cassini = a.cassini AND k.niveau = 'canton'
                      AND k.periode @> date '1954-07-01')
   AND NOT EXISTS (SELECT 1 FROM t127_porteur p WHERE p.atom_id = m.atom_id)
 ORDER BY m.atom_id;
UPDATE t127_porteur p SET c55 = t.unit_id, origine = origine || '+acte'
  FROM t127_acte t WHERE t.c55 AND t.insee = p.insee AND p.origine = 'trf1940';

-- Le canton de 1964 de chaque porteur
CREATE TEMP TABLE t127_porteur64 AS
SELECT p.*, c.canton AS canton64, u.unit_id AS u64, u.remplace,
       (d.insee IS NOT NULL) AS divisee,
       (SELECT t.unit_id FROM t127_acte t
         WHERE NOT t.c55 AND t.insee = p.insee AND t.effet <= :'refonte'
         ORDER BY t.effet DESC LIMIT 1) AS dernier_acte
  FROM t127_porteur p
  LEFT JOIN t127_compo c ON c.insee = p.insee
  LEFT JOIN t127_unite u ON u.canton = c.canton
  LEFT JOIN t127_divisee d ON d.insee = p.insee;

-- verdict : 'ok', 'contredit' (C55 n'est pas un canton remplacé par celui qui
-- la nomme), 'non_nommee' (canton remplacé, commune nommée nulle part)
ALTER TABLE t127_porteur64 ADD COLUMN verdict text;
UPDATE t127_porteur64 SET verdict = CASE
    WHEN divisee THEN 'divisee'
    WHEN u64 IS NOT NULL AND NOT (coalesce(dernier_acte, c55) = ANY (remplace)) THEN 'contredit'
    WHEN u64 IS NULL AND coalesce(dernier_acte, c55) IN
         (SELECT DISTINCT unnest(remplace) FROM t127_unite) THEN 'non_nommee'
    ELSE 'ok' END;

-- La suite voulue sur la fenêtre (unit_id NULL : rien)
CREATE TEMP TABLE t127_cible (atom_id text, unit_id text, valid_from date, valid_to date, motif text);
-- avant 1964 : C55, coupé par les actes datés
INSERT INTO t127_cible
SELECT p.atom_id, s.unit_id, s.du, s.au, s.motif
  FROM t127_porteur64 p
  CROSS JOIN LATERAL (
      WITH b AS (
          SELECT :'debut'::date AS du, p.c55 AS unit_id, 'C55 ' || p.origine AS motif
          UNION ALL
          SELECT t.effet, t.unit_id, t.source FROM t127_acte t
           WHERE NOT t.c55 AND t.insee = p.insee AND t.effet < :'refonte')
      SELECT unit_id, du, coalesce(lead(du) OVER (ORDER BY du), :'refonte'::date) AS au, motif FROM b
  ) s
 WHERE p.verdict <> 'contredit';
-- de 1964 à 1968
INSERT INTO t127_cible
SELECT p.atom_id,
       CASE p.verdict WHEN 'ok' THEN coalesce(p.u64, p.dernier_acte, p.c55) END,
       :'refonte', :'fin',
       CASE WHEN p.verdict <> 'ok' THEN 'rien : ' || p.verdict
            WHEN p.u64 IS NOT NULL THEN 'décret du 28 janvier 1964 : ' || p.canton64
            ELSE 'canton non remplacé en 1964' END
  FROM t127_porteur64 p;
-- les porteurs « contredits » reçoivent le décret de 1964, rien avant
UPDATE t127_cible c SET unit_id = p.u64
  FROM t127_porteur64 p
 WHERE p.atom_id = c.atom_id AND p.verdict = 'contredit' AND c.valid_from = :'refonte';

-- ---------------------------------------------------------------------------
-- 4. Recettes avant pose
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Porteurs par origine et par verdict ==='
SELECT origine, verdict, count(*) AS atomes, count(DISTINCT insee) AS communes
  FROM t127_porteur64 GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 4 bis. Hors « ok » : ce qui n''est pas posé, nommé (divisée : rien de 1964 à 1968) ==='
SELECT p.verdict, p.insee,
       (SELECT nccenr FROM cog_commune_src s WHERE s.dep || s.com = p.insee ORDER BY annee DESC LIMIT 1) AS nom,
       p.atom_id, p.c55, unit_nom(p.c55, '1960-01-01') AS canton_1955, p.canton64
  FROM t127_porteur64 p WHERE p.verdict <> 'ok' ORDER BY 1, 2, 4;

\echo ''
\echo '=== 4 ter. Communes nommées en 1964 sans porteur (attendu : rien) ==='
SELECT c.* FROM t127_compo c
 WHERE NOT EXISTS (SELECT 1 FROM t127_porteur p WHERE p.insee = c.insee);

-- ---------------------------------------------------------------------------
-- 5. Ce qui est retiré à `110` : ses périodes de S&O sous des unités hors 78
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t127_retrait AS
SELECT m.* FROM membership m
  JOIN p110_trace t ON t.quoi = 'membership' AND t.cle = m.membership_id::text
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE m.niveau = 'canton' AND u.dep <> '78'
   AND m.atom_id IN (SELECT atom_id FROM t127_porteur)
   AND m.valid_from >= :'refonte' AND m.valid_to <= :'fin';

\echo ''
\echo '=== 5. Périodes de 110 retirées, par unité ==='
SELECT r.unit_id, unit_nom(r.unit_id, r.valid_from) AS nom, count(*) AS periodes,
       string_agg(DISTINCT a.insee_geofla, ' ') AS communes
  FROM t127_retrait r JOIN atom a USING (atom_id) GROUP BY 1, 2 ORDER BY 1;

-- les trous : la fenêtre moins ce qui reste en base une fois `t127_retrait` ôté
CREATE TEMP TABLE t127_pose AS
WITH occ AS (
    SELECT m.atom_id, m.periode FROM membership m
     WHERE m.niveau = 'canton' AND m.atom_id IN (SELECT atom_id FROM t127_porteur)
       AND m.periode && daterange(:'debut', :'fin', '[)')
       AND m.membership_id NOT IN (SELECT membership_id FROM t127_retrait)
), libre AS (
    SELECT c.atom_id, c.unit_id, c.motif,
           unnest(datemultirange(daterange(c.valid_from, c.valid_to, '[)'))
                  - coalesce((SELECT range_agg(o.periode) FROM occ o WHERE o.atom_id = c.atom_id),
                             '{}'::datemultirange)) AS r
      FROM t127_cible c WHERE c.unit_id IS NOT NULL AND c.valid_from < c.valid_to
)
SELECT atom_id, unit_id, lower(r) AS valid_from, upper(r) AS valid_to, motif FROM libre;

\echo ''
-- Les cantons du jalon de 1968 qui commencent au 1967-09-24 (cantonales des
-- nouveaux départements) sont le bord droit, pas une contradiction.
\echo '=== 6. Ce qui reste en base dans la fenêtre et contredit la cible (attendu : rien) ==='
SELECT m.atom_id, a.insee_geofla, m.unit_id, m.valid_from, m.valid_to, c.unit_id AS cible, c.motif
  FROM membership m JOIN atom a USING (atom_id)
  JOIN t127_cible c ON c.atom_id = m.atom_id
   AND daterange(c.valid_from, c.valid_to, '[)') && m.periode
 WHERE m.niveau = 'canton' AND c.unit_id IS NOT NULL AND c.unit_id <> m.unit_id
   AND m.membership_id NOT IN (SELECT membership_id FROM t127_retrait)
   AND m.valid_from <> '1967-09-24'
 ORDER BY 2, 4;

\echo ''
\echo '=== 7. À poser, par motif ==='
SELECT split_part(motif, ' :', 1) AS motif, count(*) AS periodes, count(DISTINCT atom_id) AS atomes
  FROM t127_pose GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 8. Pose
-- ---------------------------------------------------------------------------
\if :poser
INSERT INTO p127_trace (quoi, membership_id, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM t127_retrait;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t127_retrait);

INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'canton', '78', unit_id, NULL, NULL, nom, true
  FROM t127_unite WHERE cree AND unit_id IN (SELECT unit_id FROM t127_pose);
INSERT INTO p127_trace (quoi, unit_id)
SELECT 'unit', unit_id FROM t127_unite WHERE cree AND unit_id IN (SELECT unit_id FROM t127_pose);

-- un canton qui garde son unité mais change de nom
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT u.unit_id, u.nom, :'refonte', :'fin' FROM t127_unite u
 WHERE NOT u.cree AND u.nom <> (SELECT n.nom FROM unit n WHERE n.unit_id = u.unit_id);
INSERT INTO p127_trace (quoi, unit_id, ancien_from, ancien_to)
SELECT 'version', u.unit_id, :'refonte', :'fin' FROM t127_unite u
 WHERE NOT u.cree AND u.nom <> (SELECT n.nom FROM unit n WHERE n.unit_id = u.unit_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM t127_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO p127_trace (quoi, membership_id, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'insere', membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 9. Trace ==='
SELECT quoi, count(*) FROM p127_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 10. Communes de l''ex-S&O sans canton au 1er juillet, 1955-1967 ==='
WITH c AS (SELECT DISTINCT cassini, left(insee, 2) AS dep FROM t127_porteur)
SELECT c.dep, d.an,
       count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership m JOIN atom a USING (atom_id)
            WHERE a.cassini = c.cassini AND m.niveau = 'canton'
              AND m.periode @> make_date(d.an, 7, 1))) AS sans_canton
  FROM c CROSS JOIN generate_series(1955, 1967) d(an)
 GROUP BY 1, 2 HAVING count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership m JOIN atom a USING (atom_id)
            WHERE a.cassini = c.cassini AND m.niveau = 'canton'
              AND m.periode @> make_date(d.an, 7, 1))) > 0
 ORDER BY 1, 2;

\echo '== 127 POSÉ (COMMIT).'
COMMIT;
\else
\echo '== 127 À BLANC (ROLLBACK) : relancer avec -v poser=on.'
ROLLBACK;
\endif
-- fin du § 127
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 128 — ancien 128_circo_1967_grande_couronne.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e128
-- ============================================================================
-- histgis — seine_idf.sql § 128 : les circonscriptions de la
--           loi du 12 juillet 1966 dans les Yvelines, l'Essonne et le
--           Val-d'Oise
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=128 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=128 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=128 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- Le pendant de `125` pour l'autre moitié de la Seine-et-Oise : de 1968 au
-- 24 novembre 1986, les 269 communes des Yvelines, 197 de l'Essonne et 185 du
-- Val-d'Oise n'avaient aucune circonscription.
--
-- LA SOURCE
-- =========
-- Gaudillère, cartes « 1967-1986 » (photos 108, 128 et 133 de
-- `photos/1940_1995/`, lues le 24 octobre 2026). Contrairement à celles de la
-- petite couronne, elles sont dessinées AU CANTON (les cantons de 1967), avec
-- les cantons divisés en notes :
--   Yvelines — « trois cantons étaient divisés : 1) Versailles-Nord-Ouest :
--     Le Chesnay 4e ; Rocquencourt, Saint-Cyr et la partie Nord-Ouest de
--     Versailles 5e. 2) Versailles-Nord : Viroflay 6e ; la partie Nord de
--     Versailles 5e. 3) Versailles-Ouest : Les Clayes 4e ; Bois-d'Arcy et
--     Fontenay 5e ; Montigny, Guyancourt et la partie Ouest de Versailles 6e ;
--     Plaisir, Thiverval et Trappes 8e. » « Les communes de Château-Fort et
--     Toussus-le-Noble, rattachées aux Yvelines (6e) par décret du 21 novembre
--     1969, appartenaient auparavant à l'Essonne (4e). »
--   Essonne — « 1) Corbeil-Nord : Bondoufle, Courcouronnes, Écharcon, Évry,
--     Lisses et Ris-Orangis 2e ; le reste 1re. 2) Corbeil-Sud : Corbeil,
--     Morsang, Saint-Pierre et Saintry 1re ; le reste 2e. »
-- Le groupe Corbeil, Étiolles, Morsang, Saint-Germain, Saint-Pierre, Saintry,
-- Soisy, Tigery est celui que la note de 1958 donnait déjà à la 13e de
-- Seine-et-Oise : les deux lectures se recoupent.
--
-- LA RÈGLE
-- ========
-- Le canton de la commune au 31 décembre 1967 (posé par `127`) donne la
-- circonscription ; les communes nommées par les notes passent avant. Les
-- noms de canton de la base ne sont pas toujours ceux de l'atlas : « Dourdan-
-- Nord » et « Dourdan-Sud » côté Yvelines sont le canton de Saint-Arnoult de
-- la carte, « Sarcelles-Centre » et « Écouen-Lochères » ses Sarcelles et
-- Écouen. Trois communes n'ont pas de canton à cette date et sont nommées :
-- Corbeil-Essonnes (1re), Argenteuil (3e), Sarcelles (5e).
--
-- VERSAILLES n'a aucun canton de 1964 à 1994 (la ville découpée en quatre
-- cantons en 1964 n'est pas tracée). Elle est posée par ses trois fractions
-- d'avant 1964 : Nord et Ouest en 5e, Sud en 6e. Gaudillère p. 618
-- (planche « 1967-1986 », photographiée par Adrien le 29 novembre 2026) :
-- « Limite : route de Saint-Cyr, rue de l'Indépendance américaine, avenue de
-- Paris », c'est-à-dire la ligne A-D de 1801-1964, que la base a déjà
-- (`coupes_ville.csv`, 78646-1). Au nord, Nord-Ouest et Nord (5e) ; au sud,
-- Ouest (de 1964) et Sud (6e). L'ancien canton Ouest est au NORD d'A-D : il
-- est en 5e. Jusqu'au 29 novembre 2026, ce fichier le mettait en 6e, sur la
-- foi du nom (le Versailles-Ouest de 1964 n'est pas celui de 1941). La limite
-- des deux circonscriptions est donc exacte ; seuls les cantons de 1964
-- restent à tracer.
--
-- Bornes et choix des atomes : ceux de `125` — [1968-01-01, 1986-11-24),
-- atomes qui ont un canton à la date, sinon ceux de la circonscription de
-- 1986, sinon l'atome entier.
--
-- Réversible : `circo_1967gc_trace`. Rejouable. Passe après `127` et `125`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set du '1968-01-01'
\set au '1986-11-24'
\set ref '1967-12-31'
\set bascule_69 '1969-11-21'

CREATE TABLE IF NOT EXISTS circo_1967gc_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM circo_1967gc_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_1967gc_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_1967gc_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM circo_1967gc_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- Canton de la carte (nom de la base au 31 décembre 1967) -> circonscription.
-- `dep` est celui de la commune aujourd'hui (préfixe INSEE).
DROP TABLE IF EXISTS t128_canton;
CREATE TEMP TABLE t128_canton (dep text, canton text, circo int);
INSERT INTO t128_canton VALUES
('78','Maisons-Laffitte',1), ('78','Houilles',1),
('78','Saint-Germain-en-Laye',2), ('78','Chatou',2),
('78','Conflans-Sainte-Honorine',3), ('78','Poissy',3), ('78','Meulan',3),
('78','Marly-le-Roi',4), ('78','La Celle-Saint-Cloud',4),
('78','Versailles-Sud',6),
('78','Bonnières-sur-Seine',7), ('78','Limay',7), ('78','Mantes-Gassicourt',7),
('78','Houdan',7),
('78','Montfort-l''Amaury',8), ('78','Rambouillet',8), ('78','Chevreuse',8),
('78','Dourdan-Nord',8), ('78','Dourdan-Sud',8),
('91','Montgeron',1), ('91','Brunoy',1),
('91','Arpajon',2), ('91','Étampes',2), ('91','La Ferté-Alais',2),
('91','Méréville',2), ('91','Milly',2),
('91','Massy',3), ('91','Athis-Mons',3), ('91','Longjumeau',3),
('91','Savigny-sur-Orge',3), ('91','Juvisy-sur-Orge',3),
('91','Palaiseau',4), ('91','Limours',4), ('91','Dourdan-Nord',4),
('91','Dourdan-Sud',4),
('95','Magny-en-Vexin',1), ('95','Marines',1), ('95','Pontoise',1),
('95','L''Isle-Adam',1),
('95','Cormeilles-en-Parisis',2), ('95','Taverny',2),
('95','Argenteuil-Sud',3),
('95','Saint-Leu-la-Forêt',4), ('95','Montmorency',4),
('95','Enghien-les-Bains',4), ('95','Soisy-sous-Montmorency',4),
('95','Luzarches',5), ('95','Sarcelles-Centre',5), ('95','Écouen-Lochères',5),
('95','Gonesse',5),
-- communes d'un département rangées en 1967 dans un canton de l'autre
('78','Magny-en-Vexin',-951),   -- Arthieul, Blamécourt : Magny, 1re du 95
('78','Méréville',-912);        -- Congerville : Méréville, 2e du 91

-- Communes nommées par les notes (et les trois sans canton au 31/12/1967).
-- `unite` explicite ; `du`/`au` pour Château-Fort et Toussus-le-Noble.
DROP TABLE IF EXISTS t128_nomme;
CREATE TEMP TABLE t128_nomme (insee text, nom text, unite text, du date, au date);
INSERT INTO t128_nomme VALUES
('78158','Le Chesnay','78-04', :'du', :'au'),
('78524','Rocquencourt','78-05', :'du', :'au'),
('78545','Saint-Cyr-l''École','78-05', :'du', :'au'),
('78686','Viroflay','78-06', :'du', :'au'),
('78165','Les Clayes-sous-Bois','78-04', :'du', :'au'),
('78073','Bois-d''Arcy','78-05', :'du', :'au'),
('78242','Fontenay-le-Fleury','78-05', :'du', :'au'),
('78423','Montigny-le-Bretonneux','78-06', :'du', :'au'),
('78297','Guyancourt','78-06', :'du', :'au'),
('78490','Plaisir','78-08', :'du', :'au'),
('78615','Thiverval-Grignon','78-08', :'du', :'au'),
('78621','Trappes','78-08', :'du', :'au'),
('78143','Châteaufort','91-04', :'du', :'bascule_69'),
('78143','Châteaufort','78-06', :'bascule_69', :'au'),
('78620','Toussus-le-Noble','91-04', :'du', :'bascule_69'),
('78620','Toussus-le-Noble','78-06', :'bascule_69', :'au'),
('91086','Bondoufle','91-02', :'du', :'au'),
('91182','Courcouronnes','91-02', :'du', :'au'),
('91204','Écharcon','91-02', :'du', :'au'),
('91228','Évry','91-02', :'du', :'au'),
('91340','Lisses','91-02', :'du', :'au'),
('91521','Ris-Orangis','91-02', :'du', :'au'),
('91225','Étiolles','91-01', :'du', :'au'),
('91553','Saint-Germain-lès-Corbeil','91-01', :'du', :'au'),
('91600','Soisy-sur-Seine','91-01', :'du', :'au'),
('91617','Tigery','91-01', :'du', :'au'),
('91174','Corbeil-Essonnes','91-01', :'du', :'au'),
('91435','Morsang-sur-Seine','91-01', :'du', :'au'),
('91573','Saint-Pierre-du-Perray','91-01', :'du', :'au'),
('91577','Saintry-sur-Seine','91-01', :'du', :'au'),
('91037','Auvernaux','91-02', :'du', :'au'),
('91045','Ballancourt-sur-Essonne','91-02', :'du', :'au'),
('91135','Champcueil','91-02', :'du', :'au'),
('91159','Chevannes','91-02', :'du', :'au'),
('91179','Le Coudray-Montceaux','91-02', :'du', :'au'),
('91244','Fontenay-le-Vicomte','91-02', :'du', :'au'),
('91386','Mennecy','91-02', :'du', :'au'),
('91441','Nainville-les-Roches','91-02', :'du', :'au'),
('91468','Ormoy','91-02', :'du', :'au'),
('91649','Vert-le-Petit','91-02', :'du', :'au'),
('91659','Villabé','91-02', :'du', :'au'),
('95018','Argenteuil','95-03', :'du', :'au'),
('95585','Sarcelles','95-05', :'du', :'au');

-- Versailles : par atome
DROP TABLE IF EXISTS t128_versailles;
CREATE TEMP TABLE t128_versailles (atom_id text, unite text);
INSERT INTO t128_versailles VALUES
('39569#7838','78-05'), ('39569#7839','78-05'), ('39569#7840','78-06');

-- La composition : commune -> unité, sur sa fenêtre
DROP TABLE IF EXISTS t128_lu;
CREATE TEMP TABLE t128_lu AS
WITH canton_ref AS (
    SELECT DISTINCT a.insee_geofla AS insee, left(a.insee_geofla, 2) AS dep,
           coalesce(v.nom, u.nom) AS canton
      FROM membership m
      JOIN atom a USING (atom_id)
      JOIN unit u ON u.unit_id = m.unit_id
      LEFT JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> :'ref'::date
     WHERE m.niveau = 'canton' AND m.periode @> :'ref'::date
       AND left(a.insee_geofla, 2) IN ('78','91','95')
)
SELECT r.insee, r.canton,
       CASE WHEN c.circo = -951 THEN '95-01'
            WHEN c.circo = -912 THEN '91-02'
            ELSE r.dep || '-' || lpad(c.circo::text, 2, '0') END AS unite,
       :'du'::date AS du, :'au'::date AS au, 'canton'::text AS par
  FROM canton_ref r
  JOIN t128_canton c ON c.dep = r.dep AND c.canton = r.canton
 WHERE r.insee NOT IN (SELECT insee FROM t128_nomme)
   AND r.insee <> '78646'
UNION ALL
SELECT insee, NULL, unite, du, au, 'nommee' FROM t128_nomme;

\echo ''
\echo '=== 1. Cantons au 31/12/1967 sans correspondance (attendu : aucun, hors Versailles) ==='
SELECT left(a.insee_geofla, 2) AS dep, coalesce(v.nom, u.nom) AS canton,
       count(DISTINCT a.insee_geofla) AS communes
  FROM membership m JOIN atom a USING (atom_id) JOIN unit u ON u.unit_id = m.unit_id
  LEFT JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> :'ref'::date
 WHERE m.niveau = 'canton' AND m.periode @> :'ref'::date
   AND left(a.insee_geofla, 2) IN ('78','91','95')
   AND NOT EXISTS (SELECT 1 FROM t128_canton c
                    WHERE c.dep = left(a.insee_geofla, 2) AND c.canton = coalesce(v.nom, u.nom))
 GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 2. Communes : dans deux unités à la fois, ou dans aucune (attendu : Versailles et les mortes seules) ==='
SELECT l.insee, count(*) AS lignes FROM t128_lu l
 GROUP BY 1 HAVING count(*) > 1 AND l.insee NOT IN ('78143','78620');
SELECT DISTINCT a.insee_geofla AS sans_unite
  FROM atom a
 WHERE left(a.insee_geofla, 2) IN ('78','91','95')
   AND a.insee_geofla NOT IN (SELECT insee FROM t128_lu)
 ORDER BY 1;

\echo ''
\echo '=== 2 bis. Notes contre cantons : la commune nommée est-elle bien dans le canton annoncé ? ==='
SELECT n.insee, n.nom, coalesce(v.nom, u.nom) AS canton_base
  FROM t128_nomme n
  JOIN atom a ON a.insee_geofla = n.insee
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.periode @> :'ref'::date
  JOIN unit u ON u.unit_id = m.unit_id
  LEFT JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> :'ref'::date
 ORDER BY 3, 1;

-- Les intervalles, par (commune, ligne) : bornes cantonales dans la fenêtre
DROP TABLE IF EXISTS t128_borne;
CREATE TEMP TABLE t128_borne AS
SELECT DISTINCT l.insee, l.unite, l.du AS fdu, l.au AS fau, b AS d
  FROM t128_lu l
  JOIN LATERAL (
        SELECT l.du AS b UNION SELECT l.au
        UNION
        SELECT x FROM membership m JOIN atom a USING (atom_id),
               LATERAL (VALUES (m.valid_from), (m.valid_to)) v(x)
         WHERE a.insee_geofla = l.insee AND m.niveau = 'canton'
           AND x > l.du AND x < l.au) z ON true;

DROP TABLE IF EXISTS t128_inter;
CREATE TEMP TABLE t128_inter AS
SELECT insee, unite, d AS du, lead(d) OVER (PARTITION BY insee, unite, fdu ORDER BY d) AS au
  FROM t128_borne;
DELETE FROM t128_inter WHERE au IS NULL;

DROP TABLE IF EXISTS t128_brut;
CREATE TEMP TABLE t128_brut AS
WITH actifs AS (
    SELECT i.insee, i.unite, i.du, i.au, a.atom_id, 'canton'::text AS voie
      FROM t128_inter i JOIN atom a ON a.insee_geofla = i.insee
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'canton' AND m.periode @> i.du)
), repli86 AS (
    SELECT i.insee, i.unite, i.du, i.au, a.atom_id, 'circo_1986'::text AS voie
      FROM t128_inter i JOIN atom a ON a.insee_geofla = i.insee
     WHERE NOT EXISTS (SELECT 1 FROM actifs x WHERE x.insee = i.insee AND x.du = i.du)
       AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'circo' AND m.periode @> :'au'::date)
), entier AS (
    SELECT i.insee, i.unite, i.du, i.au, a.atom_id, 'entier'::text AS voie
      FROM t128_inter i JOIN atom a ON a.insee_geofla = i.insee AND NOT a.fraction
     WHERE NOT EXISTS (SELECT 1 FROM actifs x WHERE x.insee = i.insee AND x.du = i.du)
       AND NOT EXISTS (SELECT 1 FROM repli86 x WHERE x.insee = i.insee AND x.du = i.du)
)
SELECT * FROM actifs UNION ALL SELECT * FROM repli86 UNION ALL SELECT * FROM entier
UNION ALL
SELECT '78646', unite, :'du'::date, :'au'::date, atom_id, 'versailles' FROM t128_versailles;

-- Une commune morte avant 1968 n'a aucun atome actif : son « entier » ne doit
-- pas être dessiné. On ne garde l'entier que si l'atome a vécu dans la fenêtre
-- (un rattachement quelconque après 1968).
DELETE FROM t128_brut b
 WHERE b.voie = 'entier'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = b.atom_id
                    AND m.valid_to > :'du'::date);

DROP TABLE IF EXISTS t128_pose;
CREATE TEMP TABLE t128_pose AS
WITH o AS (
    SELECT b.*, b.unite || '@1967' AS unit_id,
           CASE WHEN b.du = lag(b.au) OVER (PARTITION BY b.atom_id, b.unite ORDER BY b.du)
                THEN 0 ELSE 1 END AS neuf
      FROM t128_brut b
), g AS (
    SELECT o.*, sum(neuf) OVER (PARTITION BY atom_id, unite ORDER BY du) AS ilot FROM o
)
SELECT atom_id, insee, left(unite, 2) AS dep, unit_id, min(du) AS valid_from,
       max(au) AS valid_to, string_agg(DISTINCT voie, '+') AS voie
  FROM g GROUP BY atom_id, insee, unite, unit_id, ilot;

\echo ''
\echo '=== 3. Ce qui sera posé ==='
SELECT dep, count(DISTINCT unit_id) AS circos, count(DISTINCT insee) AS communes,
       count(DISTINCT atom_id) AS atomes, count(*) AS rattachements
  FROM t128_pose GROUP BY 1 ORDER BY 1;
SELECT voie, count(DISTINCT insee) AS communes FROM t128_pose GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 4. Garde-fou : un atome dans deux unités à la fois (attendu : zéro) ==='
SELECT a.atom_id, a.unit_id, b.unit_id
  FROM t128_pose a JOIN t128_pose b
    ON a.atom_id = b.atom_id AND a.unit_id < b.unit_id
   AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);

\echo ''
\echo '=== 5. Garde-fou : périodes déjà prises au niveau circo (attendu : zéro) ==='
DROP TABLE IF EXISTS t128_pris;
CREATE TEMP TABLE t128_pris AS
SELECT p.atom_id, p.insee, m.unit_id, m.valid_from, m.valid_to
  FROM t128_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'circo'
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
SELECT * FROM t128_pris ORDER BY 1 LIMIT 30;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t128_pris;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) existent déjà. Recette 5.', n; END IF;
    SELECT count(*) INTO n FROM t128_pose a JOIN t128_pose b
        ON a.atom_id = b.atom_id AND a.unit_id < b.unit_id
       AND daterange(a.valid_from, a.valid_to) && daterange(b.valid_from, b.valid_to);
    IF n > 0 THEN RAISE EXCEPTION '% atome(s) dans deux unités. Recette 4.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT DISTINCT unit_id FROM t128_pose) d JOIN unit u USING (unit_id);
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) déjà en base hors trace.', n; END IF;
END $$;

DROP TABLE IF EXISTS t128_nom;
CREATE TEMP TABLE t128_nom (dep text, nom text);
INSERT INTO t128_nom VALUES ('78','Yvelines'), ('91','Essonne'), ('95','Val-d''Oise');

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT DISTINCT p.unit_id, 'circo', p.dep, split_part(p.unit_id, '@', 1),
           'uninominal', 1967,
           n.nom || ' ' || ltrim(substr(p.unit_id, 4, 2), '0')
             || CASE WHEN substr(p.unit_id, 4, 2) = '01' THEN 're' ELSE 'e' END
             || ' circonscription (1967-1986)', false
      FROM t128_pose p JOIN t128_nom n USING (dep)
    RETURNING unit_id
)
INSERT INTO circo_1967gc_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT p.unit_id,
       n.nom || ' ' || ltrim(substr(p.unit_id, 4, 2), '0')
         || CASE WHEN substr(p.unit_id, 4, 2) = '01' THEN 're' ELSE 'e' END
         || ' circonscription', :'du'::date, :'au'::date
  FROM t128_pose p JOIN t128_nom n USING (dep);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t128_pose
    RETURNING membership_id
)
INSERT INTO circo_1967gc_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 6. Posé ==='
SELECT quoi, count(*) FROM circo_1967gc_trace GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 7. Communes des 78, 91, 95 à canton et sans circonscription, au 1er juillet (attendu : 0) ==='
SELECT y AS annee, left(a.insee_geofla, 2) AS dep,
       count(DISTINCT a.insee_geofla) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership k JOIN atom b USING (atom_id)
            WHERE b.insee_geofla = a.insee_geofla AND k.niveau = 'circo'
              AND k.periode @> make_date(y, 7, 1))) AS sans_circo
  FROM atom a JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
   , generate_series(1968, 1986) y
 WHERE left(a.insee_geofla, 2) IN ('78','91','95') AND m.periode @> make_date(y, 7, 1)
 GROUP BY 1, 2 HAVING count(DISTINCT a.insee_geofla) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM membership k JOIN atom b USING (atom_id)
            WHERE b.insee_geofla = a.insee_geofla AND k.niveau = 'circo'
              AND k.periode @> make_date(y, 7, 1))) > 0
 ORDER BY 1, 2;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 128
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 130 — ancien 130_cantons_petite_couronne_1968_1998.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e130
-- ============================================================================
-- histgis — seine_idf.sql § 130 : les communes ENTIÈRES
--           des 92, 93 et 94 restées sans canton entre les décrets de 1967 et
--           les cantons de 1994-1998
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=130 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=130 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=130 -f sql/seine_idf.sql
--
-- LE TROU
-- =======
-- Les décrets n° 76-76 et 76-77 (Seine-Saint-Denis, Val-de-Marne, effet au
-- 7 mars 1976) et n° 84-1241 et 84-1242 (Hauts-de-Seine, Val-de-Marne, effet
-- au 10 mars 1985) sont lus dans `acte_composition`, mais leurs articles qui
-- créent un canton à partir de communes entières ont échappé à la lecture
-- (« Les communes de Pierrefitte et de Villetaneuse forment un nouveau
-- canton… »). Les communes restaient sans canton jusqu'au bout droit — les
-- cantons de 1994 (94) ou de 1998 (92, 93) — et `120` ne comble que deux bouts
-- identiques.
--
-- LA SOURCE
-- =========
-- Le texte des décrets, relu le 24 octobre 2026 dans l'OCR des numéros du JO
-- (`jorf_txt/JORF_19760129_24_col.txt`, p. 722-725 ;
-- `jorf_txt/JORF_19841230_305_col.txt`, p. 4153-4165), et les compositions de
-- 1967 (n° 67-590 à 67-592, `acte_composition`). Chaque ligne ci-dessous cite
-- l'article qui la fonde. L'unité posée est celle que la base porte au bout
-- droit (même code, même chef-lieu) ou au bout gauche.
--
-- HYPOTHÈSE, une seule : les décrets de « modification de limites
-- cantonales » de 1986 à 1996 (`acte_cantonal`, textes non lus) ne déplacent
-- aucune de ces communes entières. Ils sont postérieurs aux créations qu'on
-- pose ici, et chacune de ces communes retrouve au bout droit le canton que
-- le dernier décret lu lui donne : l'hypothèse est contrôlée par les deux bouts.
--
-- CE QU'IL NE FAIT PAS : les villes coupées par des rues (Pantin, Montreuil,
-- Bondy, Saint-Denis, Créteil, Villejuif, Vitry, Champigny, Colombes,
-- Nanterre…). Ce sont des coupes (`decoupe-ville`), décret par décret.
--
-- Réversible : `p130_trace`. Rejouable. Après `120` et `127`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p130_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p130_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM p130_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t130_lu;
CREATE TEMP TABLE t130_lu (insee text, nom text, unit_id text, du date, au date, fonde text);
INSERT INTO t130_lu VALUES
-- Hauts-de-Seine (bout droit : 1998-03-15)
('92032','Fontenay-aux-Roses','9210','1968-01-01','1985-03-10','67-590 : canton de Châtillon'),
('92032','Fontenay-aux-Roses','9243','1985-03-10','1998-03-15','84-1241 art. 4 : canton de Fontenay-aux-Roses'),
('92046','Malakoff','9225','1968-01-01','1998-03-15','67-590 : canton de Malakoff ; non touché en 1985'),
('92047','Marnes-la-Coquette','9211','1968-01-01','1998-03-15','67-590 : canton de Chaville ; non touché en 1985'),
('92060','Le Plessis-Robinson','9232','1968-01-01','1998-03-15','canton de Clamart (9232, bout gauche de Clamart) ; non touché en 1985'),
('92062','Puteaux','9233','1968-01-01','1998-03-15','67-590 : canton de Puteaux ; non touché en 1985'),
-- Seine-Saint-Denis (bout droit : 1998-03-15)
('93027','La Courneuve','9310','1968-01-01','1998-03-15','67-591 : canton de La Courneuve ; non touché en 1976'),
('93050','Neuilly-sur-Marne','9337','1976-03-07','1998-03-15','76-76 art. 8 : nouveau canton de Neuilly-sur-Marne'),
('93059','Pierrefitte-sur-Seine','9339','1976-03-07','1998-03-15','76-76 art. 1er : Pierrefitte et Villetaneuse'),
('93079','Villetaneuse','9339','1976-03-07','1998-03-15','76-76 art. 1er : Pierrefitte et Villetaneuse'),
('93078','Villepinte','9340','1976-03-07','1998-03-15','76-76 art. 8 : nouveau canton de Villepinte'),
-- Val-de-Marne (bout droit : 1994-03-20)
('94038','L''Haÿ-les-Roses','9412','1968-01-01','1994-03-20','67-592, 76-77 art. 2, 84-1242 art. 1er : canton de L''Haÿ-les-Roses'),
('94034','Fresnes','9437','1976-03-07','1994-03-20','76-77 art. 3 : nouveau canton de Fresnes'),
('94021','Chevilly-Larue','9425','1976-03-07','1985-03-10','76-77 art. 4 : canton de Thiais'),
('94021','Chevilly-Larue','9442','1985-03-10','1994-03-20','84-1242 art. 2 : canton de Chevilly-Larue'),
('94065','Rungis','9425','1976-03-07','1985-03-10','76-77 art. 4 : canton de Thiais'),
('94065','Rungis','9442','1985-03-10','1994-03-20','84-1242 art. 2 : canton de Chevilly-Larue'),
('94044','Limeil-Brévannes','9426','1976-03-07','1985-03-10','canton de Villecresnes (bout gauche), non touché en 1976'),
('94044','Limeil-Brévannes','9402','1985-03-10','1994-03-20','84-1242 art. 7 : canton de Boissy-Saint-Léger'),
('94071','Sucy-en-Brie','9402','1976-03-07','1985-03-10','canton de Boissy-Saint-Léger (bout gauche), non touché en 1976'),
('94071','Sucy-en-Brie','9446','1985-03-10','1994-03-20','84-1242 art. 7 : canton de Sucy-en-Brie'),
('94074','Valenton','9429','1976-03-07','1985-03-10','canton de Villeneuve-Saint-Georges (bout gauche), non touché en 1976'),
('94074','Valenton','9447','1985-03-10','1994-03-20','84-1242 art. 6 : canton de Valenton'),
('94053','Noiseau','9408','1976-03-07','1985-03-10','76-77 art. 9 : canton de Chennevières-sur-Marne'),
('94053','Noiseau','9444','1985-03-10','1994-03-20','84-1242 art. 9 : canton d''Ormesson-sur-Marne'),
('94055','Ormesson-sur-Marne','9408','1976-03-07','1985-03-10','76-77 art. 9 : canton de Chennevières-sur-Marne'),
('94055','Ormesson-sur-Marne','9444','1985-03-10','1994-03-20','84-1242 art. 9 : canton d''Ormesson-sur-Marne'),
('94060','La Queue-en-Brie','9408','1976-03-07','1985-03-10','76-77 art. 9 : canton de Chennevières-sur-Marne'),
('94060','La Queue-en-Brie','9444','1985-03-10','1994-03-20','84-1242 art. 9 : canton d''Ormesson-sur-Marne'),
('94059','Le Plessis-Trévise','9438','1976-03-07','1994-03-20','76-77 art. 9 : canton de Villiers-sur-Marne'),
('94079','Villiers-sur-Marne','9438','1976-03-07','1994-03-20','76-77 art. 9 : canton de Villiers-sur-Marne');

DROP TABLE IF EXISTS t130_pose;
CREATE TEMP TABLE t130_pose AS
SELECT a.atom_id, l.*
  FROM t130_lu l JOIN atom a ON a.insee_geofla = l.insee;

\echo ''
\echo '=== 1. Garde-fous : une commune = un atome, unités en base (attendu : rien) ==='
SELECT insee, count(DISTINCT atom_id) AS atomes FROM t130_pose GROUP BY 1 HAVING count(DISTINCT atom_id) <> 1;
SELECT DISTINCT unit_id AS unite_absente FROM t130_lu
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t130_lu.unit_id AND u.niveau = 'canton');

\echo ''
\echo '=== 2. Les bouts : la ligne raccorde-t-elle les rattachements voisins ? ==='
SELECT p.insee, p.nom, p.unit_id, p.du, p.au,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_to = p.du) AS gauche,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_from = p.au) AS droite
  FROM t130_pose p ORDER BY 1, 4;

\echo ''
\echo '=== 3. Garde-fou : périodes déjà prises (attendu : zéro) ==='
DROP TABLE IF EXISTS t130_pris;
CREATE TEMP TABLE t130_pris AS
SELECT p.insee, m.unit_id, m.valid_from, m.valid_to
  FROM t130_pose p JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
   AND m.periode && daterange(p.du, p.au, '[)');
SELECT * FROM t130_pris;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t130_pris;
    IF n > 0 THEN RAISE EXCEPTION '% période(s) déjà prise(s). Recette 3.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t130_pose GROUP BY 1
                                  HAVING count(DISTINCT atom_id) <> 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) à plusieurs atomes. Recette 1.', n; END IF;
END $$;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t130_pose
    RETURNING membership_id
)
INSERT INTO p130_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;

\echo ''
\echo '=== 4. Posé ==='
SELECT count(*) AS rattachements FROM p130_trace;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 130
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 131 — ancien 131_cantons_essonne_val_oise_1968_1998.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e131
-- ============================================================================
-- histgis — seine_idf.sql § 131 : les communes ENTIÈRES
--           de l'Essonne et du Val-d'Oise sans canton entre les décrets de
--           1967 et ceux de 1985 (95) ou 1998 (91)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=131 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=131 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=131 -f sql/seine_idf.sql
--
-- Le pendant de `130` pour la grande couronne. Même trou, même cause : les
-- articles qui forment un canton de communes entières n'ont pas été lus, et
-- `120` ne comble que deux bouts identiques.
--
-- LA SOURCE : l'OCR des numéros du JO, relus le 25 octobre 2026 —
--   n° 75-1116 du 25 novembre 1975 (Essonne), JO du 7 décembre 1975,
--     `jorf_txt/JORF_19751207_284_col.txt` (effet « au 1er janvier 1976 »,
--     posé au 7 mars 1976 comme toute la base : premier tour qui suit) ;
--   n° 76-78 du 22 janvier 1976 (Val-d'Oise), JO du 29 janvier 1976,
--     `jorf_txt/JORF_19760129_24_col.txt` ;
--   n° 85-83 du 23 janvier 1985 (Essonne), JO du 24 janvier 1985,
--     `jorf_txt/JORF_19850124_20_col.txt` ;
-- et les compositions de 1967 (n° 67-589, 67-593, `acte_composition`).
-- Chaque ligne raccorde ses deux bouts (recette 2) ; l'unité posée est
-- celle du bout droit ou du bout gauche, même chef-lieu.
--
-- HYPOTHÈSE : les décrets de « modification de limites » de 1986-1997 ne
-- déplacent pas ces communes entières — contrôlée par le bout droit.
--
-- Les Ulis, commune née en 1977, ne reçoit que [1985, 1998), le canton créé
-- pour elle (85-83 art. 6) ; de 1977 à 1985 elle était au canton d'Orsay,
-- mais l'atome porte une vie antérieure à sa naissance qu'on n'étend pas.
--
-- Réversible : `p131_trace`. Rejouable. Après `130`, avant `128`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p131_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p131_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM p131_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t131_lu;
CREATE TEMP TABLE t131_lu (insee text, nom text, unit_id text, du date, au date, fonde text);
INSERT INTO t131_lu VALUES
-- Essonne
('91201','Draveil','9141','1968-01-01','1976-03-07','67-589 : canton de Juvisy-sur-Orge'),
('91201','Draveil','9129','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Draveil'),
('91022','Arrancourt','9117','1968-01-01','1998-03-15','67-589 : canton de Méréville, jamais touché'),
('91546','Saint-Cyr-sous-Dourdan','9124','1968-01-01','1998-03-15','67-589 : canton de Saint-Chéron, jamais touché'),
('91272','Gif-sur-Yvette','9130','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Gif-sur-Yvette'),
('91661','Villebon-sur-Yvette','9135','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Villebon'),
('91666','Villejust','9135','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Villebon'),
('91044','Ballainvilliers','9135','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Villebon'),
('91136','Champlan','9135','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Villebon'),
('91587','Saulx-les-Chartreux','9135','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Villebon'),
('91161','Chilly-Mazarin','9128','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Chilly-Mazarin'),
('91432','Morangis','9128','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Chilly-Mazarin'),
('91689','Wissous','9128','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Chilly-Mazarin'),
('91235','Fleury-Mérogis','9131','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Morsang-sur-Orge'),
('91434','Morsang-sur-Orge','9131','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Morsang-sur-Orge'),
('91286','Grigny','9131','1976-03-07','1985-03-10','75-1116 art. 1er : canton de Morsang-sur-Orge'),
('91286','Grigny','9140','1985-03-10','1998-03-15','85-83 art. 5 : canton de Grigny'),
('91570','Saint-Michel-sur-Orge','9133','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Michel-sur-Orge'),
('91657','Vigneux-sur-Seine','9134','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Vigneux-sur-Seine'),
('91191','Crosne','9136','1976-03-07','1998-03-15','75-1116 art. 1er : canton d''Yerres'),
('91691','Yerres','9136','1976-03-07','1998-03-15','75-1116 art. 1er : canton d''Yerres'),
('91225','Étiolles','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91600','Soisy-sur-Seine','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91435','Morsang-sur-Seine','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91577','Saintry-sur-Seine','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91553','Saint-Germain-lès-Corbeil','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91573','Saint-Pierre-du-Perray','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91617','Tigery','9132','1976-03-07','1998-03-15','75-1116 art. 1er : canton de Saint-Germain-lès-Corbeil'),
('91216','Épinay-sur-Orge','9114','1976-03-07','1998-03-15','75-1116 art. 2 : rattachée au canton de Longjumeau'),
('91667','Villemoisson-sur-Orge','9114','1976-03-07','1998-03-15','75-1116 art. 2 : rattachée au canton de Longjumeau'),
('91685','Villiers-sur-Orge','9114','1976-03-07','1998-03-15','75-1116 art. 2 : rattachée au canton de Longjumeau'),
('91333','Leuville-sur-Orge','9101','1976-03-07','1998-03-15','75-1116 art. 2 : rattachée au canton d''Arpajon'),
('91086','Bondoufle','9110','1976-03-07','1998-03-15','75-1116 art. 2 : canton d''Évry, Évry-Sud en 1985'),
('91182','Courcouronnes','9110','1976-03-07','1985-03-10','canton d''Évry (bout gauche), non touché en 1976'),
('91182','Courcouronnes','9139','1985-03-10','1998-03-15','85-83 art. 3 : canton d''Évry-Nord'),
('91692','Les Ulis','9143','1985-03-10','1998-03-15','85-83 art. 6 : canton des Ulis'),
-- Val-d'Oise
('95392','Mériel','9514','1968-01-01','1976-03-07','67-593 : canton de L''Isle-Adam'),
('95141','Charmont','9516','1968-01-01','1985-03-10','67-593 : canton de Magny-en-Vexin, non touché en 1976'),
('95690','Wy-dit-Joli-Village','9516','1968-01-01','1985-03-10','67-593 : canton de Magny-en-Vexin, non touché en 1976'),
('95633','Vaudherland','9513','1968-01-01','1985-03-10','67-593 puis 76-78 art. 5 : canton de Gonesse'),
('95094','Bouqueval','9513','1976-03-07','1985-03-10','76-78 art. 5 : canton de Gonesse'),
('95019','Arnouville','9535','1976-03-07','1985-03-10','76-78 art. 4 : canton de Villiers-le-Bel'),
('95680','Villiers-le-Bel','9535','1976-03-07','1985-03-10','76-78 art. 4 : canton de Villiers-le-Bel'),
('95280','Goussainville','9530','1976-03-07','1985-03-10','76-78 art. 4 : canton de Goussainville'),
('95351','Louvres','9530','1976-03-07','1985-03-10','76-78 art. 4 : canton de Goussainville'),
('95039','Auvers-sur-Oise','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95120','Butry-sur-Oise','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95211','Ennery','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95258','Frouville','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95271','Génicourt','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95304','Hédouville','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95308','Hérouville','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95328','Labbeville','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95341','Livilliers','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95446','Nesles-la-Vallée','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95627','Vallangoujard','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95628','Valmondois','9534','1976-03-07','1985-03-10','76-78 art. 1er : La Vallée du Sausseron'),
('95051','Beauchamp','9528','1976-03-07','1985-03-10','76-78 art. 1er : canton de Beauchamp'),
('95488','Pierrelaye','9528','1976-03-07','1985-03-10','76-78 art. 1er : canton de Beauchamp'),
('95491','Le Plessis-Bouchard','9528','1976-03-07','1985-03-10','76-78 art. 1er : canton de Beauchamp'),
('95257','La Frette-sur-Seine','9531','1976-03-07','1985-03-10','76-78 art. 3 : canton d''Herblay'),
('95306','Herblay','9531','1976-03-07','1985-03-10','76-78 art. 3 : canton d''Herblay'),
('95424','Montigny-lès-Cormeilles','9505','1976-03-07','1985-03-10','76-78 art. 3 : canton de Cormeilles-en-Parisis'),
('95394','Méry-sur-Oise','9525','1976-03-07','1985-03-10','76-78 art. 2 : canton de Taverny'),
('95572','Saint-Ouen-l''Aumône','9521','1976-03-07','1985-03-10','76-78 art. 2 : canton de Saint-Ouen-l''Aumône');

DROP TABLE IF EXISTS t131_pose;
CREATE TEMP TABLE t131_pose AS
SELECT a.atom_id, l.*
  FROM t131_lu l JOIN atom a ON a.insee_geofla = l.insee;

\echo ''
\echo '=== 1. Garde-fous : une commune = un atome, unités en base (attendu : rien) ==='
SELECT insee, count(DISTINCT atom_id) AS atomes FROM t131_pose GROUP BY 1 HAVING count(DISTINCT atom_id) <> 1;
SELECT DISTINCT unit_id AS unite_absente FROM t131_lu
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t131_lu.unit_id AND u.niveau = 'canton');

\echo ''
\echo '=== 2. Les bouts : la ligne raccorde-t-elle les rattachements voisins ? ==='
SELECT p.insee, p.nom, p.unit_id, p.du, p.au,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_to = p.du) AS gauche,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_from = p.au) AS droite
  FROM t131_pose p ORDER BY 1, 4;

\echo ''
\echo '=== 3. Garde-fou : périodes déjà prises (attendu : zéro) ==='
DROP TABLE IF EXISTS t131_pris;
CREATE TEMP TABLE t131_pris AS
SELECT p.insee, m.unit_id, m.valid_from, m.valid_to
  FROM t131_pose p JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
   AND m.periode && daterange(p.du, p.au, '[)');
SELECT * FROM t131_pris;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t131_pris;
    IF n > 0 THEN RAISE EXCEPTION '% période(s) déjà prise(s). Recette 3.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t131_pose GROUP BY 1
                                  HAVING count(DISTINCT atom_id) <> 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) à plusieurs atomes. Recette 1.', n; END IF;
END $$;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t131_pose
    RETURNING membership_id
)
INSERT INTO p131_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;

\echo ''
\echo '=== 4. Posé ==='
SELECT count(*) AS rattachements FROM p131_trace;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 131
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 132 — ancien 132_noms_cantons_yvelines.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e132
-- ============================================================================
-- histgis — seine_idf.sql § 132 : les codes de canton 7801 à 7839,
--           Seine-et-Oise jusqu'en 1968, Yvelines ensuite — et leur nom
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=132 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=132 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=132 -f sql/seine_idf.sql
--
-- LE DÉFAUT
-- =========
-- Le COG a réutilisé les codes de la Seine-et-Oise pour les Yvelines : `7808`
-- est Dourdan-Nord jusqu'en 1968 et Houdan ensuite, `7801` Argenteuil puis
-- Aubergenville. La base porte les deux vies sous la même unité, et ne
-- nomme que les deux bouts : versions jusqu'en 1941 (Seine-et-Oise), puis à
-- partir de 1999 (Yvelines). Entre les deux, le nom retombe sur `unit.nom`,
-- celui de la Seine-et-Oise : la carte des Yvelines de 1968 à 1998 nomme
-- « Dourdan-Nord » le canton de Houdan, « Argenteuil » celui d'Aubergenville,
-- « Magny-en-Vexin » celui de Saint-Germain-en-Laye-Nord. Vu le 25 octobre
-- 2026 dans l'export de 1980.
--
-- LA CORRECTION — des versions, aucune appartenance touchée :
--   * [fin de la dernière version, 1968-01-01) : le nom de Seine-et-Oise
--     (`unit.nom`), là où aucune version ne couvre déjà ;
--   * [1968-01-01, 1999-01-01) : le nom des Yvelines de 1999.
-- Mesuré avant d'écrire : aucune de ces unités ne porte de rattachement de
-- Seine-et-Oise après le 1er janvier 1968, ni des Yvelines avant.
-- RÉSERVE : le nom de 1999 vaut pour toute la période ; un canton renommé
-- entre 1968 et 1999 (Mantes-Gassicourt / Mantes-la-Jolie…) garde le nom de
-- 1999. C'est le nom que la base prête déjà à ces unités en 1999-2013.
--
-- Réversible : `p132_trace`. Rejouable.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p132_trace (
    cle text PRIMARY KEY, pose_le timestamptz NOT NULL DEFAULT now()
);

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif

\if :{?retirer}
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM p132_trace t WHERE t.cle = v.unit_version_id::text);
DELETE FROM p132_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t132_unite;
CREATE TEMP TABLE t132_unite AS
SELECT u.unit_id, u.nom AS nom_seo, v.nom AS nom_yv,
       (SELECT max(w.valid_to) FROM unit_version w
         WHERE w.unit_id = u.unit_id AND w.valid_to <= '1968-01-01') AS fin_versions,
       (SELECT max(m.valid_to) FROM membership m
         WHERE m.unit_id = u.unit_id AND m.valid_from < '1968-01-01') AS fin_seo,
       (SELECT min(m.valid_from) FROM membership m
         WHERE m.unit_id = u.unit_id AND m.valid_from >= '1968-01-01') AS debut_yv
  FROM unit u
  JOIN unit_version v ON v.unit_id = u.unit_id AND v.valid_from = '1999-01-01'
 WHERE u.niveau = 'canton' AND u.dep = '78' AND u.unit_id ~ '^78[0-9]{2}$';

\echo ''
\echo '=== 1. Garde-fou : une unité qui servirait aux deux de part et d''autre de 1968 (attendu : zéro) ==='
SELECT * FROM t132_unite WHERE fin_seo > '1968-01-01' OR debut_yv < '1968-01-01';

DROP TABLE IF EXISTS t132_pose;
CREATE TEMP TABLE t132_pose AS
SELECT unit_id, nom_seo AS nom, fin_versions AS du, '1968-01-01'::date AS au
  FROM t132_unite
 WHERE fin_versions IS NOT NULL AND fin_versions < '1968-01-01'
UNION ALL
SELECT unit_id, nom_yv, '1968-01-01', '1999-01-01' FROM t132_unite;

-- les trous laissés par une version déjà présente (Écouen-Lochères, 1964-1968)
DELETE FROM t132_pose p
 WHERE EXISTS (SELECT 1 FROM unit_version v WHERE v.unit_id = p.unit_id
                  AND v.periode && daterange(p.du, p.au, '[)')
                  AND NOT EXISTS (SELECT 1 FROM p132_trace t WHERE t.cle = v.unit_version_id::text));
INSERT INTO t132_pose
SELECT u.unit_id, u.nom_seo, u.fin_versions, v.valid_from
  FROM t132_unite u JOIN unit_version v ON v.unit_id = u.unit_id
 WHERE v.valid_from > u.fin_versions AND v.valid_to <= '1968-01-01';

\echo ''
\echo '=== 2. Ce qui sera posé ==='
SELECT unit_id, nom, du, au FROM t132_pose ORDER BY 1, 3;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t132_pose
    RETURNING unit_version_id
)
INSERT INTO p132_trace (cle) SELECT unit_version_id::text FROM ins;

\echo ''
\echo '=== 3. Posé ==='
SELECT count(*) AS versions FROM p132_trace;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 132
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 133 — ancien 133_cantons_yvelines_1968_1994.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e133
-- ============================================================================
-- histgis — seine_idf.sql § 133 : les communes ENTIÈRES des
--           Yvelines sans canton entre le décret de 1967 et les cantons de 1994
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=133 -f sql/seine_idf.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=133 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=133 -f sql/seine_idf.sql
--
-- Le pendant de `130` et `131` pour le 78. Le bout gauche y est souvent un
-- canton de Seine-et-Oise (1964-1967), le bout droit un canton de 1994 : la
-- chaîne des actes entre les deux n'avait été posée nulle part.
--
-- LA SOURCE : l'OCR des numéros du JO, relus le 25 octobre 2026 —
--   n° 67-594 du 20 juillet 1967, JO du 22 juillet 1967, p. 7362-7363
--     (`jorf_txt/JORF_19670722_169_col.txt`) : les 31 cantons des Yvelines,
--     dont Saint-Germain-en-Laye-Nord et -Sud, Poissy-Nord et -Sud, que la
--     lecture automatique avait manqués ;
--   n° 76-57 du 15 janvier 1976, JO du 22 janvier 1976
--     (`jorf_txt/JORF_19760122_18_col.txt`) : Le Chesnay, Saint-Cyr-l'École,
--     Vélizy-Villacoublay, Mantes-la-Ville, Maurepas, Le Pecq ; Jouars-
--     Pontchartrain et Saint-Rémy-lès-Chevreuse à Montfort-l'Amaury ;
--   n° 82-38 (Plaisir, `acte_composition`), n° 85-151 du 31 janvier 1985
--     (Andrésy, `jorf_txt/JORF_19850201_27_col.txt`), et l'acte du
--     27 février 1991 (Montigny-le-Bretonneux, `acte_composition`, posé au
--     22 mars 1992 comme les 6 497 autres rattachements de cet acte-là).
--
-- LES UNITÉS : celles des Yvelines portent les codes 7801-7839 de la
-- Seine-et-Oise (`132`) ; on prend celle dont le nom de 1999 est le canton du
-- décret. Une seule n'a pas d'unité : Versailles-Ouest de 1967 (Guyancourt,
-- Montigny-le-Bretonneux, Saint-Cyr-l'École et l'ouest de Versailles), son
-- code `7839` étant pris par Andrésy dès 1985. Elle est créée ici,
-- `Y78-Versailles-Ouest`, sur [1968-01-01, 1992-03-22).
--
-- Châteaufort et Toussus-le-Noble, rattachés aux Yvelines au 21 novembre
-- 1969, sont posés à Versailles-Sud de 1976 à 1994, le canton que la base
-- leur donne aux deux bouts.
--
-- CE QU'IL NE FAIT PAS : Versailles, Saint-Germain-en-Laye, Poissy (villes
-- coupées), et les communes mortes avant 1968 (Arthieul, Blamécourt,
-- Congerville, Craches, Maincourt, Thionville-sur-Opton).
--
-- Réversible : `p133_trace`. Rejouable. Après `132`, avant `128`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p133_trace (
    quoi text NOT NULL, cle text NOT NULL,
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
 WHERE EXISTS (SELECT 1 FROM p133_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM p133_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM p133_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM p133_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

DROP TABLE IF EXISTS t133_lu;
CREATE TEMP TABLE t133_lu (insee text, nom text, unit_id text, du date, au date, fonde text);
INSERT INTO t133_lu VALUES
('78005','Achères','7820','1968-01-01','1994-03-20','67-594 §7 : Saint-Germain-en-Laye-Nord'),
('78007','Aigremont','7821','1968-01-01','1994-03-20','67-594 §8 : Saint-Germain-en-Laye-Sud'),
('78133','Chambourcy','7821','1968-01-01','1994-03-20','67-594 §8 : Saint-Germain-en-Laye-Sud'),
('78251','Fourqueux','7821','1968-01-01','1976-03-07','67-594 §8 : Saint-Germain-en-Laye-Sud'),
('78251','Fourqueux','7835','1976-03-07','1994-03-20','76-57 art. 1er : canton du Pecq'),
('78367','Mareil-Marly','7821','1968-01-01','1976-03-07','67-594 §8 : Saint-Germain-en-Laye-Sud'),
('78367','Mareil-Marly','7835','1976-03-07','1994-03-20','76-57 art. 1er : canton du Pecq'),
('78481','Le Pecq','7821','1968-01-01','1976-03-07','67-594 §8 : Saint-Germain-en-Laye-Sud'),
('78481','Le Pecq','7835','1976-03-07','1994-03-20','76-57 art. 1er : canton du Pecq'),
('78010','Les Alluets-le-Roi','7817','1968-01-01','1994-03-20','67-594 §10 : Poissy-Sud'),
('78189','Crespières','7817','1968-01-01','1994-03-20','67-594 §10 : Poissy-Sud'),
('78196','Davron','7817','1968-01-01','1994-03-20','67-594 §10 : Poissy-Sud'),
('78431','Morainvilliers','7817','1968-01-01','1994-03-20','67-594 §10 : Poissy-Sud'),
('78466','Orgeval','7817','1968-01-01','1994-03-20','67-594 §10 : Poissy-Sud'),
('78123','Carrières-sous-Poissy','7816','1968-01-01','1994-03-20','67-594 §9 : Poissy-Nord'),
('78384','Médan','7816','1968-01-01','1994-03-20','67-594 §9 : Poissy-Nord'),
('78672','Villennes-sur-Seine','7816','1968-01-01','1994-03-20','67-594 §9 : Poissy-Nord'),
('78015','Andrésy','7806','1968-01-01','1985-03-10','67-594 §14 : Conflans-Sainte-Honorine'),
('78138','Chanteloup-les-Vignes','7806','1968-01-01','1985-03-10','67-594 §14 : Conflans-Sainte-Honorine'),
('78382','Maurecourt','7806','1968-01-01','1985-03-10','67-594 §14 : Conflans-Sainte-Honorine'),
('78172','Conflans-Sainte-Honorine','7806','1968-01-01','1994-03-20','67-594 §14 : Conflans-Sainte-Honorine'),
('78092','Bougival','7803','1968-01-01','1994-03-20','67-594 §11 : La Celle-Saint-Cloud'),
('78126','La Celle-Saint-Cloud','7803','1968-01-01','1994-03-20','67-594 §11 : La Celle-Saint-Cloud'),
('78146','Chatou','7804','1968-01-01','1994-03-20','67-594 §12 : Chatou'),
('78190','Croissy-sur-Seine','7804','1968-01-01','1994-03-20','67-594 §12 : Chatou'),
('78418','Montesson','7830','1968-01-01','1994-03-20','67-594 §13 : Le Vésinet'),
('78650','Le Vésinet','7830','1968-01-01','1994-03-20','67-594 §13 : Le Vésinet'),
('78311','Houilles','7809','1968-01-01','1994-03-20','67-594 : Houilles'),
('78124','Carrières-sur-Seine','7809','1968-01-01','1994-03-20','67-594 : Houilles'),
('78358','Maisons-Laffitte','7811','1968-01-01','1994-03-20','67-594 : Maisons-Laffitte'),
('78396','Le Mesnil-le-Roi','7811','1968-01-01','1994-03-20','67-594 : Maisons-Laffitte'),
('78586','Sartrouville','7823','1968-01-01','1994-03-20','67-594 §18 : Sartrouville'),
('78224','L''Étang-la-Ville','7822','1968-01-01','1994-03-20','67-594 §20 : Saint-Nom-la-Bretèche'),
('78686','Viroflay','7831','1968-01-01','1994-03-20','67-594 §5 : Viroflay'),
('78640','Vélizy-Villacoublay','7831','1968-01-01','1976-03-07','67-594 §5 : Viroflay'),
('78640','Vélizy-Villacoublay','7837','1976-03-07','1994-03-20','76-57 art. 1er : canton de Vélizy-Villacoublay'),
('78158','Le Chesnay','7827','1968-01-01','1976-03-07','67-594 §3 : Versailles-Nord-Ouest'),
('78158','Le Chesnay','7832','1976-03-07','1994-03-20','76-57 art. 1er : canton du Chesnay'),
('78524','Rocquencourt','7827','1968-01-01','1976-03-07','67-594 §3 : Versailles-Nord-Ouest'),
('78524','Rocquencourt','7832','1976-03-07','1994-03-20','76-57 art. 1er : canton du Chesnay'),
('78545','Saint-Cyr-l''École','Y78-Versailles-Ouest','1968-01-01','1976-03-07','67-594 §4 : Versailles-Ouest'),
('78545','Saint-Cyr-l''École','7836','1976-03-07','1994-03-20','76-57 art. 1er : canton de Saint-Cyr-l''École'),
('78073','Bois-d''Arcy','7824','1968-01-01','1976-03-07','67-594 §6 : Trappes'),
('78073','Bois-d''Arcy','7836','1976-03-07','1994-03-20','76-57 art. 1er : canton de Saint-Cyr-l''École'),
('78242','Fontenay-le-Fleury','7824','1968-01-01','1976-03-07','67-594 §6 : Trappes'),
('78242','Fontenay-le-Fleury','7836','1976-03-07','1994-03-20','76-57 art. 1er : canton de Saint-Cyr-l''École'),
('78117','Buc','7829','1968-01-01','1994-03-20','67-594 §2 : Versailles-Sud'),
('78322','Jouy-en-Josas','7829','1968-01-01','1994-03-20','67-594 §2 : Versailles-Sud'),
('78343','Les Loges-en-Josas','7829','1968-01-01','1994-03-20','67-594 §2 : Versailles-Sud'),
('78143','Châteaufort','7829','1976-03-07','1994-03-20','Versailles-Sud aux deux bouts (Yvelines au 21 novembre 1969)'),
('78620','Toussus-le-Noble','7829','1976-03-07','1994-03-20','Versailles-Sud aux deux bouts (Yvelines au 21 novembre 1969)'),
('78297','Guyancourt','Y78-Versailles-Ouest','1968-01-01','1992-03-22','67-594 §4 : Versailles-Ouest'),
('78297','Guyancourt','7828','1992-03-22','1994-03-20','acte du 27 février 1991 : canton de Montigny-le-Bretonneux'),
('78423','Montigny-le-Bretonneux','Y78-Versailles-Ouest','1968-01-01','1992-03-22','67-594 §4 : Versailles-Ouest'),
('78423','Montigny-le-Bretonneux','7828','1992-03-22','1994-03-20','acte du 27 février 1991 : canton de Montigny-le-Bretonneux'),
('78490','Plaisir','7824','1968-01-01','1982-03-14','67-594 §6 : Trappes'),
('78165','Les Clayes-sous-Bois','7824','1968-01-01','1982-03-14','67-594 §6 : Trappes'),
('78615','Thiverval-Grignon','7824','1968-01-01','1982-03-14','67-594 §6 : Trappes'),
('78621','Trappes','7824','1968-01-01','1994-03-20','67-594 §6 : Trappes'),
('78128','Cernay-la-Ville','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78160','Chevreuse','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78162','Choisel','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78193','Dampierre-en-Yvelines','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78334','Lévis-Saint-Nom','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78356','Magny-les-Hameaux','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78397','Le Mesnil-Saint-Denis','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78406','Milon-la-Chapelle','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78548','Saint-Forget','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78561','Saint-Lambert','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78590','Senlisse','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78688','Voisins-le-Bretonneux','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse'),
('78576','Saint-Rémy-l''Honoré','7805','1968-01-01','1994-03-20','67-594 §23 : Chevreuse, non touchée en 1976'),
('78321','Jouars-Pontchartrain','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
('78321','Jouars-Pontchartrain','7815','1976-03-07','1994-03-20','76-57 art. 2 : rattachée au canton de Montfort-l''Amaury'),
('78575','Saint-Rémy-lès-Chevreuse','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
-- FAUX, corrigé par `cantons.sql § 256` : un rectificatif (JO du 29 janvier 1976) met
-- Saint-Rémy-l'Honoré à Montfort, pas Saint-Rémy-lès-Chevreuse.
('78575','Saint-Rémy-lès-Chevreuse','7815','1976-03-07','1994-03-20','76-57 art. 2 : rattachée au canton de Montfort-l''Amaury'),
('78168','Coignières','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
('78168','Coignières','7834','1976-03-07','1994-03-20','76-57 art. 1er : canton de Maurepas'),
('78208','Élancourt','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
('78208','Élancourt','7834','1976-03-07','1994-03-20','76-57 art. 1er : canton de Maurepas'),
('78383','Maurepas','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
('78383','Maurepas','7834','1976-03-07','1994-03-20','76-57 art. 1er : canton de Maurepas'),
('78644','La Verrière','7805','1968-01-01','1976-03-07','67-594 §23 : Chevreuse'),
('78644','La Verrière','7834','1976-03-07','1994-03-20','76-57 art. 1er : canton de Maurepas'),
('78465','Orgerus','7815','1976-03-07','1994-03-20','67-594 : Montfort-l''Amaury, non touchée en 1976'),
('78605','Tacoignières','7815','1976-03-07','1994-03-20','67-594 : Montfort-l''Amaury, non touchée en 1976'),
('78140','Chapet','7801','1976-03-07','1994-03-20','67-594 : Aubergenville, non touchée en 1976');

-- L'unité Versailles-Ouest de 1967
INSERT INTO unit (unit_id, niveau, dep, code, nom, provisoire)
SELECT 'Y78-Versailles-Ouest', 'canton', '78', NULL, 'Versailles-Ouest', false
 WHERE NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'Y78-Versailles-Ouest');
\if :{?appliquer}
INSERT INTO p133_trace (quoi, cle)
SELECT 'unit', 'Y78-Versailles-Ouest'
 WHERE NOT EXISTS (SELECT 1 FROM p133_trace WHERE cle = 'Y78-Versailles-Ouest');
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT 'Y78-Versailles-Ouest', 'Versailles-Ouest', '1968-01-01', '1992-03-22'
 WHERE NOT EXISTS (SELECT 1 FROM unit_version WHERE unit_id = 'Y78-Versailles-Ouest');
\endif

DROP TABLE IF EXISTS t133_pose;
CREATE TEMP TABLE t133_pose AS
SELECT a.atom_id, l.*
  FROM t133_lu l JOIN atom a ON a.insee_geofla = l.insee;

\echo ''
\echo '=== 1. Garde-fous : une commune = un atome, unités en base (attendu : rien) ==='
SELECT insee, count(DISTINCT atom_id) AS atomes FROM t133_pose GROUP BY 1 HAVING count(DISTINCT atom_id) <> 1;
SELECT DISTINCT unit_id AS unite_absente FROM t133_lu
 WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t133_lu.unit_id AND u.niveau = 'canton');

\echo ''
\echo '=== 2. Les bouts : la ligne raccorde-t-elle les rattachements voisins ? ==='
SELECT p.insee, p.nom, p.unit_id, p.du, p.au,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_to = p.du) AS gauche,
       (SELECT m.unit_id FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
           AND m.valid_from = p.au) AS droite
  FROM t133_pose p ORDER BY 1, 4;

\echo ''
\echo '=== 3. Garde-fou : périodes déjà prises (attendu : zéro) ==='
DROP TABLE IF EXISTS t133_pris;
CREATE TEMP TABLE t133_pris AS
SELECT p.insee, m.unit_id, m.valid_from, m.valid_to
  FROM t133_pose p JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
   AND m.periode && daterange(p.du, p.au, '[)');
SELECT * FROM t133_pris;

\if :{?appliquer}
DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t133_pris;
    IF n > 0 THEN RAISE EXCEPTION '% période(s) déjà prise(s). Recette 3.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT insee FROM t133_pose GROUP BY 1
                                  HAVING count(DISTINCT atom_id) <> 1) d;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) à plusieurs atomes. Recette 1.', n; END IF;
END $$;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t133_pose
    RETURNING membership_id
)
INSERT INTO p133_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;

\echo ''
\echo '=== 4. Posé ==='
SELECT quoi, count(*) FROM p133_trace GROUP BY 1;
\else
\echo ''
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
-- fin du § 133
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 208 — ancien 208_seine_circo_1945_1958_noms.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e208
-- ============================================================================
-- histgis — seine_idf.sql § 208 : « Paris 1e à 3e
--           circonscription (1945-1958) » renommées « Seine 1e à 3e »
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=208 -f sql/seine_idf.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=208 -f sql/seine_idf.sql
--   psql -d histgis -1 -v defaire=1 -v etape=208 -f sql/seine_idf.sql
--   APRÈS `55` (qui crée `V1945_1958#1` à `#3`) et `88` (`#4` à `#6`).
--
-- POURQUOI. De 1945 à 1958, la Seine élit ses députés au scrutin de liste dans
-- six circonscriptions départementales : trois dans Paris, trois en banlieue.
-- C'est une seule série, numérotée de 1 à 6 dans le département de la Seine
-- (`88` le dit : « les circonscriptions 4 à 6 continuent la série 1 à 3 de
-- Paris »). `55` nomme les trois premières comme toutes ses circonscriptions
-- parisiennes, « Paris Ne circonscription », et `88` les trois suivantes
-- « Seine Ne circonscription ». La carte de 1950 montrait donc « Paris 1e » à
-- côté de « Seine 4e », comme si c'étaient deux séries. Paris n'est pas un
-- département avant 1968.
--
-- CE QUI EST FAIT. Les trois `unit.nom` et les trois `unit_version.nom` de
-- `V1945_1958#1` à `#3` : « Paris » devient « Seine ». Rien d'autre ne bouge,
-- ni rattachement ni code (`75-1` à `75-3`, comme `75-4` à `75-6`).
--
-- CE QUI N'EST PAS FAIT. Les autres séries parisiennes gardent « Paris » : sous
-- la IIIᵉ République et de 1958 à 1967, les circonscriptions de Paris sont
-- numérotées dans Paris (arrondissements), et celles de la banlieue à part ;
-- les nommer « Seine » serait faux.
--
-- Réversible, rejouable : `p208_trace` garde l'ancien nom de chaque ligne.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p208_trace (
    quoi       text NOT NULL,          -- unit | unit_version
    cle        text NOT NULL,          -- unit_id | unit_version_id
    ancien_nom text NOT NULL,
    pose       timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
UPDATE unit u SET nom = t.ancien_nom
  FROM p208_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
UPDATE unit_version v SET nom = t.ancien_nom
  FROM p208_trace t WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
DELETE FROM p208_trace;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE n int; m int;
BEGIN
    SELECT count(*) INTO n FROM unit
     WHERE unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND nom ~ '^Paris [123]e circonscription';
    SELECT count(*) INTO m FROM unit_version
     WHERE unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND nom ~ '^Paris [123]e circonscription';
    IF n <> 3 OR m <> 3 THEN
        RAISE EXCEPTION 'PRÉREQUIS : % unité(s) et % version(s) « Paris » trouvées sur 3 et 3 (55 non joué, ou déjà renommées hors trace ?)', n, m;
    END IF;
END $$;

\echo '=== À renommer'
SELECT 'unit' AS quoi, unit_id AS cle, nom FROM unit
 WHERE unit_id LIKE 'V1945\_1958#%' AND nom ~ '^Paris '
UNION ALL
SELECT 'unit_version', unit_version_id::text, nom FROM unit_version
 WHERE unit_id LIKE 'V1945\_1958#%' AND nom ~ '^Paris '
ORDER BY 1, 2;

\if :{?appliquer}
WITH up AS (
    UPDATE unit u SET nom = regexp_replace(u.nom, '^Paris ', 'Seine ')
     WHERE u.unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND u.nom ~ '^Paris '
    RETURNING u.unit_id, regexp_replace(u.nom, '^Seine ', 'Paris ') AS ancien)
INSERT INTO p208_trace (quoi, cle, ancien_nom) SELECT 'unit', unit_id, ancien FROM up;
WITH up AS (
    UPDATE unit_version v SET nom = regexp_replace(v.nom, '^Paris ', 'Seine ')
     WHERE v.unit_id IN ('V1945_1958#1', 'V1945_1958#2', 'V1945_1958#3')
       AND v.nom ~ '^Paris '
    RETURNING v.unit_version_id, regexp_replace(v.nom, '^Seine ', 'Paris ') AS ancien)
INSERT INTO p208_trace (quoi, cle, ancien_nom)
SELECT 'unit_version', unit_version_id::text, ancien FROM up;
\echo '=== Trace'
SELECT quoi, count(*) FROM p208_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : la série de la Seine en 1950 (attendu : Seine 1e à 6e)'
SELECT u.unit_id, u.nom, v.nom AS nom_1950
  FROM unit u
  LEFT JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> DATE '1950-06-01'
 WHERE u.unit_id LIKE 'V1945\_1958#%'
 ORDER BY u.unit_id;

\endif
-- fin du § 208
\endif
