-- ============================================================================
-- histgis — avant_1945.sql : cantons et circonscriptions avant 1945 : Meurthe, découpages 1815-1870, Yonne, Montluçon, Marennes
--
-- 11 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=39 -f sql/avant_1945.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 39   la Meurthe reprend son numéro : 99 -> 54
--          (ancien 39_meurthe_1870.sql)
--   § 64   les découpages de 1815-1870
--          (ancien 64_composition_1815_stage.sql)
--   § 92   la Meurthe rend son numéro à l'étage circo aussi
--          (ancien 92_meurthe_circo.sql)
--   § 105  l'Yonne avant 1870, cantons et circos
--          (ancien 105_yonne_1815_1870.sql)
--   § 106  les circonscriptions de 1815 à 1870,
--          (ancien 106_circo_1815_1870.sql)
--   § 107  les CANTONS de 1815 à 1870,
--          (ancien 107_cantons_1815_1870.sql)
--   § 165  Montluçon entière avant la loi du
--          (ancien 165_montlucon_avant_1858.sql)
--   § 168  deux communes de
--          (ancien 168_aveyron_sebrazac_sebazac_avant_1870.sql)
--   § 192  le canton de Saujon dans le collège
--          (ancien 192_saujon_marennes_1815.sql)
--   § 198  le canton de Saint-Pierre
--          (ancien 198_saint_pierre_marennes_1928.sql)
--   § 233  Rennes 1928-1940 : les communes rurales des cantons
--          Sud-Est et Nord-Ouest dans la circonscription de leur canton
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'avant_1945.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (39, 64, 92, 105, 106, 107, 165, 168, 192, 198, 233).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '39' AS _e39,
       :'etape' = '64' AS _e64,
       :'etape' = '92' AS _e92,
       :'etape' = '105' AS _e105,
       :'etape' = '106' AS _e106,
       :'etape' = '107' AS _e107,
       :'etape' = '165' AS _e165,
       :'etape' = '168' AS _e168,
       :'etape' = '192' AS _e192,
       :'etape' = '198' AS _e198,
       :'etape' = '233' AS _e233,
       :'etape' = '239' AS _e239,
       :'etape' = '240' AS _e240,
       :'etape' = '242' AS _e242,
       :'etape' = '247' AS _e247,
       :'etape' = '248' AS _e248,
       :'etape' = '249' AS _e249,
       :'etape' = '250' AS _e250,
       :'etape' = '251' AS _e251,
       :'etape' = '252' AS _e252,
       :'etape' = '253' AS _e253,
       :'etape' = '257' AS _e257,
       :'etape' = '254' AS _e254,
       :'etape' = '255' AS _e255,
       :'etape' = '258' AS _e258,
       :'etape' = '259' AS _e259,
       :'etape' = '260' AS _e260,
       :'etape' = '261' AS _e261,
       :'etape' = '264' AS _e264,
       :'etape' = '266' AS _e266,
       :'etape' = '267' AS _e267,
       :'etape' = '268' AS _e268,
       :'etape' = '269' AS _e269,
       :'etape' = '270' AS _e270,
       :'etape' = '271' AS _e271,
       :'etape' = '272' AS _e272,
       :'etape' = '273' AS _e273,
       :'etape' = '274' AS _e274,
       :'etape' = '275' AS _e275,
       :'etape' = '276' AS _e276,
       :'etape' = '277' AS _e277,
       :'etape' = '278' AS _e278,
       :'etape' = '279' AS _e279,
       :'etape' = '280' AS _e280,
       :'etape' = '281' AS _e281,
       :'etape' = '282' AS _e282,
       :'etape' = '283' AS _e283,
       :'etape' = '284' AS _e284,
       :'etape' = '285' AS _e285,
       :'etape' = '286' AS _e286,
       :'etape' = '287' AS _e287,
       :'etape' = '288' AS _e288,
       :'etape' = '289' AS _e289,
       :'etape' = '292' AS _e292,
       :'etape' = '293' AS _e293,
       :'etape' = '294' AS _e294,
       :'etape' = '295' AS _e295,
       :'etape' = '296' AS _e296,
       :'etape' = '297' AS _e297,
       :'etape' = '298' AS _e298,
       :'etape' = '304' AS _e304,
       :'etape' = '305' AS _e305,
       :'etape' = '306' AS _e306,
       :'etape' = '307' AS _e307,
       :'etape' = '308' AS _e308,
       :'etape' = '309' AS _e309,
       :'etape' = '310' AS _e310,
       :'etape' IN ('39', '64', '92', '105', '106', '107', '165', '168', '192', '198', '233', '239', '240', '242', '247', '248', '249', '250', '251', '252', '253', '254', '258', '259', '255', '257', '261', '260', '264', '266', '267', '268', '269', '270', '271', '272', '273', '274', '275', '276', '277', '278', '279', '280', '281', '282', '283', '284', '285', '286', '287', '288', '289', '292', '293', '294', '295', '296', '297', '298', '304', '305', '306', '307', '308', '309', '310') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans avant_1945.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 39 — ancien 39_meurthe_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e39
-- ============================================================================
-- avant_1945.sql § 39 — la Meurthe reprend son numéro : 99 -> 54
--
--   psql -d histgis -v etape=39 -f sql/avant_1945.sql
--
-- SANS `-1` : ce fichier ouvre et ferme sa propre transaction (voir la même
-- note en tête de `38`).
--
-- Ce que fait ce fichier
-- ---------------------
-- TRF-GIS range les 29 cantons de l'ancienne Meurthe sous un département « 99 »
-- qui n'a jamais existé. Ce fichier leur rend le numéro qu'ils portaient :
-- **54**.
--
-- La Meurthe était bien le département n° 54 avant 1871. Le code 99 est un
-- artefact de la source, commode pour isoler un département dont le territoire
-- ne se superpose à aucun département actuel — mais c'est une commodité de
-- traitement, pas un fait administratif. La base doit porter le fait.
--
-- TRACE — ajoutée le 2 septembre 2026
-- -----------------------------------
-- Ce fichier a été joué le 15 août, déclaré clos, puis **défait par un
-- `rebuild.sh` sans que rien ne le signale**. Personne ne l'a su avant le
-- 30 août, et encore par hasard, en lisant la recette d'un autre fichier.
-- C'est la dette la plus coûteuse du dépôt, et elle se solde ici.
--
-- **L'idempotence protège du rejeu, pas de l'oubli.** Un fichier idempotent
-- qu'un `DROP SCHEMA` a emporté se tait exactement comme un fichier qui vient
-- de réussir : dans les deux cas, zéro ligne modifiée et code de retour nul.
-- Seule une table dans la base peut faire la différence, parce qu'elle
-- disparaît avec le schéma qu'elle atteste.
--
-- LA CIBLE EST L'IDENTIFIANT, PAS LE DÉPARTEMENT — et ce n'est pas un détail.
-- Les 29 cantons gardent leur `unit_id` en `99xx` (§ « Ce que ce fichier NE
-- fait PAS »). Cet identifiant, lui, ne bouge jamais : il désigne les mêmes
-- unités que le fichier soit déjà passé ou non. Viser `dep = '99'` aurait
-- donné une trace VIDE sur une base déjà conforme — donc le verdict « joué
-- puis défait ? » de `diag_passages.sql`, c'est-à-dire précisément la fausse
-- alarme qu'on cherche à supprimer. `avant` garde le département d'origine,
-- et dit lequel des deux cas on était.
--
-- Ce que cela implique, et qu'il faut savoir
-- ------------------------------------------
-- **Le département 54 change de territoire au 1er janvier 1871, sans changer
-- de numéro.** C'est un fait, pas un défaut :
--
--   1870-1871   dep 54 = Meurthe            29 cantons, 708 communes
--   1871-1941   dep 54 = Meurthe-et-Moselle 32 cantons
--
-- Les deux périodes ne se recouvrent pas — `99` s'arrête au 1871-01-01, `54`
-- commence au 1871-01-01 — donc aucune ambiguïté à une date donnée. Mais une
-- carte qui empile « le département 54 » sur toute la série montrera deux
-- emprises différentes, et c'est ce qui s'est passé.
--
-- Deux mouvements se croisent en 1871, et aucun n'est symétrique :
--
--   * la Meurthe PERD sa partie est, annexée par l'Empire allemand — les
--     cantons d'Albestroff, Château-Salins, Dieuze, Fénétrange, Lorquin,
--     Phalsbourg, Sarrebourg, Vic-sur-Seille et Delme. Mesuré dans la base :
--     **242 des 708 communes de la Meurthe portent aujourd'hui un code INSEE
--     57**, parce qu'elles sont revenues dans la Moselle en 1919 et non dans
--     la Meurthe-et-Moselle ;
--   * la Meurthe GAGNE l'arrondissement de Briey, qui venait de la Moselle.
--     Mesuré aussi : les cantons 5711 Fontoy et 5715 Hayange de 1870-1871
--     portent respectivement 25 et 21 communes dont l'INSEE moderne commence
--     par 54.
--
-- Meurthe-et-Moselle n'est donc PAS la Meurthe amputée : c'est la Meurthe
-- amputée plus Briey. Le numéro 54 survit, le territoire non.
--
-- Ce que ce fichier NE fait PAS
-- ----------------------------
-- **L'identifiant ne change pas.** Les 29 cantons gardent leur `unit_id` en
-- `99xx`. Un identifiant est opaque ; le renuméroter en `54xx` entrerait en
-- collision avec les 32 cantons de Meurthe-et-Moselle, qui occupent déjà
-- 5401 à 5432. Le département est un attribut, pas un préfixe.
--
-- Un seul endroit du dépôt déduisait le département du préfixe de l'identifiant
-- — `cog1968/extrait_1968.py`, fonction `bornes_cantonales()` — et il ne traite
-- que 1968, où les cantons de 1870 n'apparaissent pas. Vérifié avant écriture.
--
-- Reste ouvert, et signalé sans être tranché
-- ------------------------------------------
-- Neuf noms de cantons existent à la fois sous `99xx` et sous `57xx` pour la
-- même période 1870-1871 : Albestroff, Château-Salins, Delme, Dieuze,
-- Fénétrange, Lorquin, Phalsbourg, Sarrebourg, Vic-sur-Seille. Ce sont
-- exactement les cantons annexés. Ils portent des communes DISTINCTES — le
-- contrôle des doubles rattachements n'en signale aucun — mais je ne sais pas
-- dire lequel des deux jeux fait foi pour 1870. Question sur la source, pas
-- sur la base : à porter à Victor Gay.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. DÉFAIRE LE PASSAGE PRÉCÉDENT
--
-- Une MISE À JOUR ne se défait pas par un DELETE : `avant` garde le
-- département d'origine, et c'est lui qu'on restaure. Sur une base où ce
-- fichier était déjà passé avant que la trace existe, `avant` vaudra `54` et
-- la restauration sera un geste nul — c'est le comportement voulu, pas un
-- raté : on ne rend `99` qu'à ce qui le portait.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p39_trace (
    quoi  text NOT NULL,          -- 'unit_dep'
    cle   text NOT NULL,          -- unit_id, stable : jamais renuméroté
    avant text,                   -- le département d'avant le passage
    pose  timestamptz NOT NULL DEFAULT now()
);

UPDATE unit u
   SET dep = t.avant::char(2)
  FROM p39_trace t
 WHERE t.quoi = 'unit_dep' AND t.cle = u.unit_id;

TRUNCATE p39_trace;

-- État avant, pour que la recette ait un point de comparaison.
\echo ''
\echo '-- 1 bis. état avant écriture'
SELECT count(*) FILTER (WHERE dep = '99')      AS cantons_en_99_avant,
       count(*) FILTER (WHERE dep = '54')      AS cantons_en_54_avant
  FROM unit WHERE niveau = 'canton';

-- ---------------------------------------------------------------------------
-- 2. LE DÉPARTEMENT RENDU, ET SA TRACE DANS LA MÊME INSTRUCTION
--
-- La cible est l'identifiant `99xx`, pas le département `99` : voir l'en-tête.
--
-- `avant` n'est PAS lu par `RETURNING` : celui-ci rend la ligne d'APRÈS la
-- mise à jour, donc `54` dans tous les cas. La valeur est posée en dur à `99`,
-- et la note qui suit dit pourquoi c'est la bonne.
-- ---------------------------------------------------------------------------
WITH maj AS (
    UPDATE unit u
       SET dep = '54'
     WHERE u.niveau = 'canton'
       AND (u.dep = '99' OR u.unit_id LIKE '99%')
    RETURNING u.unit_id
)
INSERT INTO p39_trace (quoi, cle, avant)
SELECT 'unit_dep', unit_id, '99' FROM maj;

COMMIT;

-- ---------------------------------------------------------------------------
-- Note sur `avant` : il vaut `99` par construction, et non le département lu
-- avant la mise à jour. C'est volontaire et il faut le dire, sinon la colonne
-- ment. Deux cas seulement se présentent :
--   * base fraîche — les 29 unités portent `99`, `avant` est exact ;
--   * base où `39` était déjà passé sans trace — elles portent `54`, et
--     `avant` dit `99`, c'est-à-dire ce que la source TRF-GIS avait posé et ce
--     à quoi un retrait doit revenir. Défaire `39` sur une telle base rend le
--     `99` de la source, pas l'état de la veille.
-- Dans les deux cas la trace est peuplée, et c'est ce qu'on lui demande : dire
-- que ce fichier est passé, et sur quelles unités.
-- ---------------------------------------------------------------------------

-- ===========================================================================
-- RECETTE
-- ===========================================================================
\echo ''
\echo '-- 3 a. la trace : 29 unités attendues'
SELECT count(*) AS unites_tracees, min(pose) AS pose
  FROM p39_trace WHERE quoi = 'unit_dep';

\echo ''
\echo '-- 3 b. plus aucun canton en 99, et 54 les a repris'
SELECT dep, count(*) AS cantons
  FROM unit
 WHERE niveau = 'canton' AND dep IN ('54', '55', '57', '99')
 GROUP BY dep
 ORDER BY dep;
-- Mesuré le 15 août 2026 : 54 -> 73, 55 -> 31, 57 -> 51, et 99 absent.
--
-- REJOUÉ LE 30 AOÛT 2026 : 54 -> 73, 55 -> 31, **57 -> 52**, 99 absent.
-- Le 57 a gagné un canton, et ce n'est pas ce fichier : `recensements.sql § 60`
-- a créé `5740` Forbach-II le 22 août, un canton que ni TRF-GIS ni le COG 1999
-- ne connaissent et que seul le recensement de 1968 révèle. **Vérifié en base
-- le 30 août 2026** (`5740` = Forbach-II), et non pas seulement déduit. L'attendu écrit
-- ici datait d'avant. *Un attendu inscrit en dur vieillit dès qu'un autre
-- fichier touche la même table* — il faut le dater, ce qui est fait ci-dessus.
--
-- ET IL A FALLU LE REJOUER : `99` était de retour en base. `39` figure pourtant
-- dans `rejouer_apres_rebuild.sh`, mais il n'avait **aucune table de trace**, donc
-- rien ne disait s'il était passé — c'est cette recette-ci, lue par hasard
-- depuis `80`, qui l'a montré. **Dette soldée le 2 septembre 2026** :
-- `p39_trace` existe (§ 3 a), et `diag_passages.sql` la déclare.
--
-- J'avais annoncé 61, 28 et 36 : c'était faux, et l'erreur mérite d'être
-- gardée. Ces chiffres viennent de `build/unit_canton.csv`, qui ne porte que
-- la part TRF-GIS, 1870-1940. La base, elle, contient EN PLUS les cantons
-- modernes chargés par `communes.sql § 21` et `cantons.sql § 24`
-- pour 1999-2012. Un compte tiré du fichier de chargement n'est pas un compte
-- de la base — c'est la même confusion que le dénominateur des villes à
-- découper, 270 puis 369 puis 119.

-- ---------------------------------------------------------------------------
-- 3 c. Aucun ATOME ne relève de deux cantons à la même date.
--
-- Premier jet, et il était faux : je groupais par `insee_geofla`. Il a sorti
-- une ligne — Moyenvic (57490), rattachée à la fois à Château-Salins (9905) et
-- à Vic-sur-Seille (9929) en 1870-1871 — et j'ai cru à un recouvrement créé
-- par la fusion des deux emprises du 54.
--
-- Ce n'en était pas un. Moyenvic porte DEUX ATOMES, 24365 et 35117, deux
-- identifiants Cassini distincts : ce sont deux communes de 1870, fondues
-- depuis en une seule, qui partagent le même code INSEE de 2011. Chacune était
-- dans son canton, et les deux rattachements sont justes.
--
-- C'est le piège que `METHODE.md` documente et que ce projet a déjà payé trois
-- fois : **grouper par un code, jamais par la géométrie ni par l'atome**. Le
-- même geste avait donné 369 villes à découper au lieu de 119. Sept autres
-- communes du même secteur sont dans ce cas — Malzéville, Ars-Laquenexy,
-- Azoudange, Fonteny, Maizières-lès-Vic, Richeval, Sérémange-Erzange — et
-- aucune n'est un défaut.
--
-- La bonne unité est l'ATOME. C'est d'ailleurs ce que la contrainte
-- `EXCLUDE USING gist` garantit déjà, et elle tient.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3 c. atomes rattachés à deux cantons du 54 à la même date (attendu : 0)'
SELECT count(*) AS atomes_a_double_dans_le_54
  FROM (SELECT m.atom_id, m.periode
          FROM membership m
          JOIN unit u ON u.unit_id = m.unit_id
         WHERE m.niveau = 'canton' AND u.dep = '54'
         GROUP BY 1, 2
        HAVING count(DISTINCT m.unit_id) > 1) x;

-- ---------------------------------------------------------------------------
-- 3 d. La Meurthe au 1er juin 1870, telle qu'on pourra désormais
--      l'interroger. 29 cantons attendus.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3 d. la Meurthe au 1er juin 1870 (29 cantons attendus)'
SELECT u.unit_id, u.nom, count(*) AS communes
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id
 WHERE m.niveau = 'canton'
   AND u.dep = '54'
   AND m.periode @> DATE '1870-06-01'
 GROUP BY 1, 2
 ORDER BY u.unit_id;


-- ---------------------------------------------------------------------------
-- Diagnostic, conservé : il montre les communes MODERNES qui recouvrent
-- plusieurs communes de 1870. Ce n'est pas une anomalie, c'est le mécanisme
-- des absorptions — utile à connaître avant de cartographier le 54 ancien.
-- ---------------------------------------------------------------------------
SELECT a.insee_geofla,
       n.nom                                   AS commune,
       string_agg(m.unit_id || ' ' || u.nom || ' [' ||
                  m.valid_from || ' → ' || m.valid_to || ']',
                  '   |   ' ORDER BY m.unit_id) AS rattachements
  FROM membership m
  JOIN atom a USING (atom_id)
  JOIN unit u ON u.unit_id = m.unit_id
  LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
 WHERE m.niveau = 'canton' AND u.dep = '54' AND NOT a.fraction
 GROUP BY a.insee_geofla, n.nom, m.periode
HAVING count(DISTINCT m.unit_id) > 1;
-- fin du § 39
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 64 — ancien 64_composition_1815_stage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e64
-- ============================================================================
-- histgis — avant_1945.sql § 64 : les découpages de 1815-1870
--
--   cd ~/Téléchargements/projet_carte        <-- le \copy résout depuis ICI
--   psql -d histgis -v etape=64 -f sql/avant_1945.sql
--
-- CE FICHIER N'ÉCRIT NI DANS `atom` NI DANS `membership`. Décision du 22 août
-- 2026, et c'est le point principal.
--
-- POURQUOI ON NE POSE PAS DE RATTACHEMENTS
-- ========================================
-- **La base ne contient aucun atome avant 1870.** Mesuré : le plus ancien
-- `membership` s'ouvre au 1er janvier 1870, pour les cantons comme pour les
-- circonscriptions.
--
-- Gaudillère garantit qu'aucun CANTON n'a bougé entre 1815 et 1870 dans ces
-- trois départements. Mais les COMMUNES, elles, ont bougé — créations, fusions,
-- scissions — et nous n'avons aucune source pour ces mouvements-là : le fichier
-- INSEE commence en 1943, TRF-GIS en 1870.
--
-- Poser les rattachements de 1815 sur les atomes de 1870 reviendrait donc à
-- **affirmer que la carte communale de 1815 est celle de 1870**. C'est faux
-- d'un nombre inconnu de communes, et — c'est le pire — parfaitement invisible à
-- toute recette : la couverture bouclerait, aucun atome ne serait orphelin.
-- Exactement le profil de l'Ain, et celui des villes divisées trouvé le même
-- jour.
--
-- On dépose donc la composition CANTONALE, qui est ce que la source dit, et
-- l'on s'arrête là. `snapshot(1830)` ne renverra rien plutôt qu'une géométrie
-- inventée.
--
-- CE QUE LA TABLE CONTIENT
-- ========================
-- Une ligne par (département, période, circonscription, canton) — 434 lignes
-- pour trois départements et quatorze périodes, reconstruites par
-- `circo/remonte_1815.py` à partir de la composition de 1876 déjà en base.
--
-- L'atlas décrit chaque découpage PAR DIFFÉRENCE avec un autre : 1852 par
-- rapport à 1876, 1820 par rapport à 1852, 1831 par rapport à 1815, 1815 par
-- rapport à 1876. La colonne `base` garde la trace de cette chaîne.
--
-- LA RECETTE, DÉJÀ PASSÉE
-- =======================
-- Les quatorze périodes forment chacune une PARTITION des cantons vivants du
-- département : chacun dans une circonscription et une seule, aucun oublié.
-- C'est un filet contre les fautes de saisie, pas une preuve d'exactitude —
-- une permutation de deux circonscriptions y passerait au travers.
--
-- CE QUI EST INTERPRÉTÉ, ET SIGNALÉ COMME TEL
-- ===========================================
-- `interprete = oui` sur **5 lignes** : les Vosges en 1824-1828. L'atlas dit ce
-- que deviennent les 1re, 2e, 4e et 5e circonscriptions de 1831 et ne dit RIEN
-- de la 3e (Bulgnéville, Châtenois, Coussey, Lamarche, Neufchâteau). Lecture
-- retenue : ce qui n'est pas mentionné ne change pas.
--
-- Deux autres réserves, hors table :
--   * le « canton de Bains » des Vosges — la nomenclature porte Bains-les-Bains
--     ET Plombières-les-Bains ; on a retenu le premier, et la partition est
--     valide dans les deux cas, donc la recette ne peut pas trancher ;
--   * Saales et Schirmeck sont cités par l'atlas pour 1852-1870 mais n'ont plus
--     d'atome français en 1876 — l'annexion de 1871 les a retirés.
--
-- LES PÉRIODES ABSENTES LE SONT EXPRÈS
-- ====================================
-- 1848-1852 partout (la Deuxième République vote au scrutin de liste
-- départemental) et 1820-1831 / 1828-1831 pour les Vosges (« pas de découpage,
-- collège de département »). Rien n'y est posé.
--
-- Prérequis : aucun sur le modèle. Crée sa propre table `c15_composition`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' DÉCOUPAGES 1815-1870 — dépôt de la composition cantonale'
\echo '============================================================'

DROP TABLE IF EXISTS c15_composition;
CREATE TABLE c15_composition (
    dep             char(2),
    departement     text,
    depuis          smallint,
    jusqu           smallint,
    base            text,      -- le découpage de référence de la règle
    circonscription text,      -- numéro ou nom, selon ce que dit l'atlas
    canton          text,      -- nom de la NOMENCLATURE, pas celui de l'atlas
    interprete      text       -- 'oui' : non mentionné par l'atlas, reconduit
);

\copy c15_composition FROM 'circo/composition_1815_1870.csv' WITH (FORMAT csv, HEADER true)

\echo ''
\echo '-- 1. ce qui est déposé'
SELECT count(*)                                   AS lignes,
       count(DISTINCT dep)                        AS departements,
       count(DISTINCT (dep, depuis))              AS periodes,
       count(*) FILTER (WHERE interprete = 'oui') AS lignes_interpretees
FROM   c15_composition;

\echo ''
\echo '-- 2. par département et par période'
SELECT dep, departement, depuis, jusqu, base,
       count(DISTINCT circonscription) AS circos,
       count(*)                        AS cantons
FROM   c15_composition
GROUP  BY dep, departement, depuis, jusqu, base
ORDER  BY dep, depuis DESC;

-- ---------------------------------------------------------------------------
-- 3. La recette, rejouée depuis la BASE et non depuis le script
--
-- `remonte_1815.py` vérifie déjà la partition. La refaire ici n'est pas une
-- redite : elle porte sur ce qui a été CHARGÉ, pas sur ce qui a été calculé.
-- Un \copy tronqué ou un encodage fautif passerait inaperçu autrement.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 3. recette : aucun canton dans deux circonscriptions à la même période'
SELECT dep, depuis, canton, count(*) AS n_circos
FROM   c15_composition
GROUP  BY dep, depuis, canton
HAVING count(*) > 1;

\echo ''
\echo '   (aucune ligne ci-dessus = partition disjointe)'

\echo ''
\echo '-- 4. les cantons cités existent-ils dans la nomenclature ?'
SELECT c.dep, count(DISTINCT c.canton) AS cantons_inconnus,
       string_agg(DISTINCT c.canton, ', ') AS lesquels
FROM   c15_composition c
WHERE  NOT EXISTS (SELECT 1 FROM unit u
                    WHERE u.niveau = 'canton' AND u.dep = c.dep
                      AND u.nom = c.canton)
GROUP  BY c.dep;

\echo ''
\echo '   (aucune ligne = tous les noms concordent avec `unit`)'

\echo ''
\echo '-- 5. les lignes interprétées, nommées'
SELECT dep, depuis, jusqu, circonscription, canton
FROM   c15_composition WHERE interprete = 'oui'
ORDER  BY dep, depuis, canton;

\echo ''
\echo '============================================================'
\echo ' Rien dans atom ni membership. La composition cantonale est'
\echo ' ce que la source dit ; la géométrie communale de 1815 n''est'
\echo ' pas connue, et ne sera pas inventée.'
\echo '============================================================'
-- fin du § 64
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 92 — ancien 92_meurthe_circo.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e92
-- ============================================================================
-- avant_1945.sql § 92 — la Meurthe rend son numéro à l'étage circo aussi
--
--   psql -d histgis -v etape=92 -f sql/avant_1945.sql
--
-- SANS `-1` : ce fichier ouvre et ferme sa propre transaction, comme `38` et
-- `39`.
--
-- CE QUE FAIT CE FICHIER, ET POURQUOI IL EXISTE
-- ---------------------------------------------
-- `avant_1945.sql § 39` a rendu le numéro 54 aux 29 cantons de la Meurthe,
-- que TRF-GIS range sous un département « 99 » qui n'a jamais existé. Il a été
-- joué, tracé, déclaré clos le 2 septembre 2026 — et il l'est.
--
-- Mais sa clause `WHERE` porte `u.niveau = 'canton'`. Il reste donc **une
-- unité** en `99`, à l'étage des circonscriptions : `L9901@1870`, la Meurthe
-- au scrutin de liste, 714 rattachements sur [1870-01-01, 1871-01-01).
--
-- Cette unité seule suffisait à faire vivre un 99ᵉ département dans tout ce
-- qui énumère `SELECT DISTINCT dep FROM unit` — l'export web en premier, qui
-- lui fabriquait un dossier `donnees/dep/99/`.
--
-- **Et la conséquence n'était pas seulement un département de trop.** Elle se
-- lit dans les deux index de l'export du 6 septembre 2026 :
--
--     dep/99/index.json : {"annees": {"1870": {"c": "", "x": "eaf16c2a…"}}}
--     dep/54/index.json : {"annees": {"1870": {"c": "ed54effb…", "x": ""}}}
--
-- La Meurthe de 1870 était **coupée en deux** : ses cantons dans le 54, sa
-- circonscription dans un 99 sans cantons. Aucune des deux planches n'était
-- fausse ; c'est leur séparation qui l'était, et elle était invisible tant
-- qu'on ne les regardait pas ensemble.
--
-- *Un correctif qui vise un niveau laisse l'autre niveau derrière lui, et rien
-- ne le signale : la recette de `39` comptait les cantons, elle ne pouvait pas
-- voir ce qu'elle n'avait pas demandé.*
--
-- LA CIBLE EST L'IDENTIFIANT, PAS LE DÉPARTEMENT
-- -----------------------------------------------
-- Même raison qu'au § du même nom dans `39`, et elle vaut d'être répétée parce
-- qu'elle décide de ce que la trace dit. `unit_id` ne bouge jamais : viser
-- `dep = '99'` donnerait une trace VIDE sur une base où le travail est déjà
-- fait, c'est-à-dire exactement la fausse alarme « joué puis défait ? » que
-- `diag_passages.sql` cherche à supprimer. On vise donc le motif d'identifiant
-- `^[LU]99[0-9]{2}@`, et `avant` dit lequel des deux cas on était.
--
-- CE QUE CE FICHIER NE FAIT PAS
-- ------------------------------
-- **`unit_id` et `code` ne changent pas.** L'unité reste `L9901@1870`, de code
-- `9901`. La renuméroter en `5401` entrerait en collision avec `L5401@1871`,
-- la Meurthe-et-Moselle du même étage — et un identifiant est opaque. Le
-- département est un attribut, pas un préfixe : c'est la règle que `39` a
-- posée, ce fichier ne fait que l'appliquer une fois de plus.
--
-- **Il ne fusionne rien.** Les deux unités restent deux, et c'est le fait
-- historique : la Meurthe (1870-1871) et la Meurthe-et-Moselle (1871-1876) ne
-- couvrent ni le même territoire ni la même période. Leurs périodes sont
-- disjointes — `[1870-01-01, 1871-01-01)` et `[1871-01-01, 1876-01-01)` —,
-- donc une requête à date donnée reste sans ambiguïté, et la contrainte
-- `EXCLUDE` sur `membership` n'est pas sollicitée : on ne touche pas à
-- `membership`.
--
-- CE QU'IL FAUT SAVOIR AVANT DE LIRE LA CARTE
-- --------------------------------------------
-- Le département 54 change de territoire au 1er janvier 1871 sans changer de
-- numéro (voir `39`, § « Ce que cela implique »). Après ce fichier, ce fait
-- devient visible **aux deux étages au lieu d'un** : une planche du 54 en 1870
-- montrera 29 cantons et 1 circonscription sur l'emprise de la Meurthe, une
-- planche de 1871 montrera 32 cantons et 1 circonscription sur celle de la
-- Meurthe-et-Moselle. Deux emprises sous un même numéro, et c'est l'histoire,
-- pas un défaut.
--
-- CE QUI RESTE OUVERT
-- --------------------
-- Rien de neuf ici : le doublon `99`/`57` sur neuf noms de cantons annexés
-- (Albestroff, Château-Salins, Delme, Dieuze, Fénétrange, Lorquin, Phalsbourg,
-- Sarrebourg, Vic-sur-Seille) est signalé par `39` et n'est pas touché. Il
-- porte sur les cantons, pas sur la circonscription unique de cet étage.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. DÉFAIRE LE PASSAGE PRÉCÉDENT
--
-- Une mise à jour ne se défait pas par un DELETE : `avant` garde le
-- département d'origine, et c'est lui qu'on restaure. Sur une base où ce
-- fichier n'est jamais passé, la table est vide et le geste est nul.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p92_trace (
    quoi  text NOT NULL,          -- 'unit_dep'
    cle   text NOT NULL,          -- unit_id, stable : jamais renuméroté
    avant text,                   -- le département d'avant le passage
    pose  timestamptz NOT NULL DEFAULT now()
);

UPDATE unit u
   SET dep = t.avant::char(2)
  FROM p92_trace t
 WHERE t.quoi = 'unit_dep' AND t.cle = u.unit_id;

TRUNCATE p92_trace;

\echo ''
\echo '-- 1 bis. état avant écriture (circo en 99 / en 54, toutes dates)'
SELECT count(*) FILTER (WHERE dep = '99') AS circos_en_99_avant,
       count(*) FILTER (WHERE dep = '54') AS circos_en_54_avant
  FROM unit WHERE niveau = 'circo';

-- ---------------------------------------------------------------------------
-- 2. LE DÉPARTEMENT RENDU, ET SA TRACE DANS LA MÊME INSTRUCTION
--
-- `avant` vaut `99` en dur, et non le département lu avant la mise à jour :
-- c'est ce que la source TRF-GIS avait posé, et donc ce à quoi un retrait doit
-- revenir. Même convention qu'en `39`, où elle est justifiée en toutes lettres.
-- ---------------------------------------------------------------------------
WITH maj AS (
    UPDATE unit u
       SET dep = '54'
     WHERE u.niveau = 'circo'
       AND (u.dep = '99' OR u.unit_id ~ '^[LU]99[0-9]{2}@')
    RETURNING u.unit_id
)
INSERT INTO p92_trace (quoi, cle, avant)
SELECT 'unit_dep', unit_id, '99' FROM maj;

COMMIT;

-- ===========================================================================
-- RECETTE
--
-- Les attendus ci-dessous sont datés du 6 septembre 2026 et tirés de
-- `build/unit_circo.csv` et `build/membership_circo.csv`, c'est-à-dire de ce
-- que le chargement pose. Un fichier joué depuis sur la couche circo les
-- déplacerait : c'est la leçon de la recette de `39`, dont l'attendu « 57 -> 51 »
-- a vieilli le jour où `recensements.sql § 60` a créé un canton.
-- ===========================================================================
\echo ''
\echo '-- 3 a. la trace : 1 unité attendue (L9901@1870)'
SELECT count(*) AS unites_tracees, string_agg(cle, ', ') AS unites, min(pose) AS pose
  FROM p92_trace WHERE quoi = 'unit_dep';

\echo ''
\echo '-- 3 b. plus AUCUNE unité en 99, tous niveaux confondus (attendu : 0)'
SELECT niveau, count(*) AS unites
  FROM unit
 WHERE dep = '99'
 GROUP BY niveau
 ORDER BY niveau;
-- Attendu : zéro ligne. C'est ce contrôle-là qui décide de la disparition du
-- département 99 de l'export web, dont la liste vient de
-- `SELECT DISTINCT dep FROM unit`.

\echo ''
\echo '-- 3 c. la Meurthe au 1er juin 1870 : ses deux étages, dans le même 54'
SELECT u.niveau,
       count(DISTINCT u.unit_id) AS unites,
       count(*)                  AS rattachements
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '54'
   AND m.periode @> DATE '1870-06-01'
 GROUP BY u.niveau
 ORDER BY u.niveau;
-- Attendu, mesuré sur `build/` le 6 septembre 2026 :
--   canton -> 29 unités ;
--   circo  ->  1 unité, 714 rattachements.
-- Avant ce fichier, la ligne `circo` était absente : c'est le trou que la
-- planche de 1870 montrait sans le dire.

\echo ''
\echo '-- 3 d. la bascule de 1871 : deux unités, deux périodes disjointes'
SELECT u.unit_id, u.nom, u.regime,
       min(m.valid_from) AS depuis, max(m.valid_to) AS jusqua,
       count(*)          AS rattachements
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '54' AND u.niveau = 'circo'
   AND m.valid_from < DATE '1876-01-01'
 GROUP BY u.unit_id, u.nom, u.regime
 ORDER BY depuis;
-- Attendu : L9901@1870 « Meurthe » sur [1870-01-01, 1871-01-01), puis
-- L5401@1871 « Meurthe-et-Moselle » sur [1871-01-01, 1876-01-01). Les deux
-- bornes se touchent sans se recouvrir — c'est ce qui rend la date sans
-- ambiguïté malgré le numéro partagé.

\echo ''
\echo '-- 3 e. aucun atome dans deux circos du 54 à la même date (attendu : 0)'
SELECT count(*) AS atomes_a_double_dans_le_54
  FROM (SELECT m.atom_id, m.periode
          FROM membership m
          JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
         WHERE m.niveau = 'circo' AND u.dep = '54'
         GROUP BY 1, 2
        HAVING count(DISTINCT m.unit_id) > 1) x;
-- Ce contrôle est en principe garanti par la contrainte `EXCLUDE USING gist`
-- de `membership`, qui ne regarde pas le département : on ne touche pas à
-- `membership`, donc il ne peut pas régresser. Il est ici parce qu'une
-- garantie qu'on ne mesure jamais finit par n'être qu'une croyance — et parce
-- qu'il coûte une seconde.

\echo ''
\echo '-- 3 f. le fait que la carte doit montrer : deux emprises sous le n° 54'
SELECT extract(year FROM d)::int AS annee,
       count(DISTINCT m.atom_id) AS atomes_du_54
  FROM (VALUES (DATE '1870-06-01'), (DATE '1871-06-01')) v(d)
  CROSS JOIN LATERAL (
       SELECT m.atom_id
         FROM membership m
         JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE u.dep = '54' AND m.niveau = 'canton' AND m.periode @> v.d
  ) m
 GROUP BY 1
 ORDER BY 1;
-- Ce n'est pas une alarme : le nombre DOIT changer. La Meurthe perd sa partie
-- est et gagne l'arrondissement de Briey au 1er janvier 1871. Un chiffre
-- identique d'une année à l'autre serait, lui, le signe que quelque chose
-- n'est pas passé.
-- fin du § 92
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 105 — ancien 105_yonne_1815_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e105
-- ============================================================================
-- histgis — avant_1945.sql § 105 : l'Yonne avant 1870, cantons et circos
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=105 -f sql/avant_1945.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=105 -f sql/avant_1945.sql
--
-- Prérequis : `82` (atom_geom_anr, anr_commune) et `64` (c15_composition).
-- `64` n'est PAS dans `rejouer_apres_rebuild.sh` : après un rebuild, le jouer
-- à la main avant celui-ci.
--
-- POURQUOI ON PEUT ÉCRIRE, ALORS QUE `64` S'Y REFUSAIT
-- ====================================================
-- `64` (22 août) : « les communes ont bougé de 1815 à 1870, et nous n'avons
-- aucune source ». ANR en est une depuis `82`. `sql/diag/diag_yonne_1815.sql`,
-- joué le 4 octobre 2026, a mesuré ce qu'elle dit pour le 89 :
--
--   * 481 communes ANR en 1815, AUCUNE disparue avant 1870 ; 473 au polygone
--     identique en 1870, 8 retouchées (35,16 km² d'écart cumulé) ;
--   * couverture complète : 0,00 km² de 1870 sans commune en 1815 ;
--   * 477 communes entièrement dans un canton de 1870, et c'est le canton de
--     leur atome ;
--   * 4 « à cheval », toutes expliquées :
--       - Sens et Auxerre : les 4 fractions, dont la géométrie de repli est la
--         commune entière — la limite connue des fractions, pas un désaccord.
--         Sens-Nord/Sud sont dans la même circo à toutes les périodes, et
--         Auxerre-Est/Ouest aussi : AUCUNE VILLE À COUPER avant 1870 ;
--       - Nailly (Sens-Sud) et Brannay (Chéroy) : Saint-Sérotin naît en 1861
--         de leurs morceaux, et de Lixy, Villeperrot, Pont-sur-Yonne, et va au
--         canton de Pont-sur-Yonne. Une parcelle change donc de canton en 1861 —
--         mais le modèle est par commune, et les polygones ANR datés suivent :
--         avant 1861 Nailly est entière dans Sens-Sud. Les quatre cantons sont
--         dans la même circonscription à toutes les périodes.
--
-- Le rattachement de 1815 n'est donc pas deviné : **chaque atome garde son
-- canton de 1870**, ce que Gaudillère (aucun canton modifié 1815-1870) et ANR
-- (aucune commune à cheval hors fractions et Saint-Sérotin) disent ensemble.
--
-- LA VIE NE COMMENCE PAS AVANT LA NAISSANCE — la règle de `90` et `91`
-- =====================================================================
-- Un atome n'est rattaché qu'à partir de son premier polygone ANR :
--     Foissy-lès-Vézelay   1837   (prise sur Saint-Père, canton de Vézelay)
--     Saint-Sérotin        1861   (Pont-sur-Yonne)
--     Thory                1869   (prise sur Lucy-le-Bois, Avallon)
--     Sougères-sur-Sinotte 1870   (prise sur Gurgy, Seignelay) -> rien avant 1870
--     Les Clérimois        1888 chez ANR : son rattachement de 1870 est une
--                          inférence de `11` ; rien n'est posé avant.
-- Les 4 fractions (Sens, Auxerre) n'ont pas de polygone ANR (`82`) : leur
-- naissance est lue sur la commune-mère dans `anr_commune`.
--
-- CE QUI EST POSÉ
-- ===============
--   * CANTON : chaque atome, de max(1815, naissance) au 1er janvier 1870, dans
--     son canton de 1870. Premiers rattachements cantonaux d'avant 1870 de la
--     base — la Seine (`91`) n'a posé que des circos.
--   * CIRCO, d'après `c15_composition` (lue par `circo/remonte_1815.py`) :
--         1815-1820   5 collèges d'arrondissement   89-Auxerre@1815 …
--         1820-1831   3 circonscriptions            89-01@1820 …
--         1831-1848   5, « même découpage qu'en 1815 »  89-Auxerre@1831 …
--         1852-1870   3 circonscriptions            89-01@1852 …
--   * 1848-1852 : l'unité départementale `L8901@1848`, scrutin de liste —
--     comme `57`/`90` pour la Seine. `64` et `remonte_1815.py` laissent cette
--     période vide parce qu'il n'y a pas de DÉCOUPAGE à transcrire ; il y a
--     pourtant une circonscription, le département, et `L8901@1870` en est
--     la sœur. Mettre `-v sans1848=1` pour ne pas la poser.
--
-- LE RÉGIME, ET CE QU'IL N'AFFIRME PAS — la règle de `54`
-- ========================================================
-- `unit` impose 'liste' ou 'uninominal'. Les collèges de la Restauration et de
-- la monarchie de Juillet n'entrent dans aucune des deux cases : `uninominal`
-- y est inscrit faute de mieux, avec `provisoire = true`. Le Second Empire
-- (1852-1870) est réellement uninominal, et 1848-1852 réellement de liste :
-- `provisoire = false`.
--
-- CONVENTION D'IDENTIFIANT — celle de `54` : département, circonscription,
-- millésime d'ouverture de la division. Les collèges sont nommés par leur
-- arrondissement, comme l'atlas les nomme.
--
-- Réversible : `yonne_1815_trace`. Le fichier retire sa trace avant de
-- reposer, et se rejoue sans risque.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set dep '89'
\set d70 '1870-01-01'

DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL
       OR to_regclass('histgis.anr_commune') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 82 (et charger anr_commune).';
    END IF;
    IF to_regclass('histgis.c15_composition') IS NULL THEN
        RAISE EXCEPTION E'PRÉREQUIS : c15_composition absente.\n'
            '  psql -d histgis -v etape=64 -f sql/avant_1945.sql';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS yonne_1815_trace (
    quoi text NOT NULL, cle text NOT NULL, valeur text,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- ---------------------------------------------------------------------------
-- 1. Les atomes de l'Yonne à 1870, leur canton, leur naissance
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS y15_atome;
CREATE TEMP TABLE y15_atome AS
WITH a70 AS (
    SELECT m.atom_id, a.cassini, a.fraction, m.unit_id AS canton_id,
           u.nom AS canton
      FROM membership m
      JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
      JOIN atom a ON a.atom_id = m.atom_id
     WHERE m.niveau = 'canton' AND m.periode @> :'d70'::date
       AND u.dep = :'dep'
), ne_anr AS (                 -- les atomes non-fractions : leur propre polygone
    SELECT atom_id, min(lower(periode)) AS ne_le
      FROM atom_geom_anr GROUP BY atom_id
), ne_mere AS (                -- les fractions : la commune-mère, dans ANR brut
    SELECT an.id_com::text AS cassini,
           make_date(min((nullif(an.startdt::text, ''))::numeric::int), 1, 1) AS ne_le
      FROM anr_commune an
     WHERE an.id_com::text IN (SELECT cassini FROM a70 WHERE fraction)
     GROUP BY 1
)
SELECT a70.*,
       CASE WHEN a70.fraction THEN nm.ne_le ELSE na.ne_le END AS ne_le
  FROM a70
  LEFT JOIN ne_anr  na ON na.atom_id = a70.atom_id
  LEFT JOIN ne_mere nm ON nm.cassini = a70.cassini;

\echo ''
\echo '=== 1. Les atomes de l''Yonne à 1870, et quand ils naissent ==='
SELECT count(*)                                              AS atomes,
       count(*) FILTER (WHERE fraction)                      AS fractions,
       count(*) FILTER (WHERE ne_le <= DATE '1815-01-01')    AS vivants_en_1815,
       count(*) FILTER (WHERE ne_le >  DATE '1815-01-01'
                          AND ne_le <  :'d70'::date)         AS nes_1815_1870,
       count(*) FILTER (WHERE ne_le >= :'d70'::date)         AS nes_en_1870_ou_apres,
       count(*) FILTER (WHERE ne_le IS NULL)                 AS sans_naissance
  FROM y15_atome;
-- Attendu : 488 atomes, 4 fractions, 483 vivants en 1815, 3 nés entre-temps,
-- 2 nés en 1870 ou après (Sougères, Les Clérimois), 0 sans naissance.

SELECT atom_id, cassini, canton, ne_le
  FROM y15_atome
 WHERE ne_le > DATE '1815-01-01' OR ne_le IS NULL
 ORDER BY ne_le NULLS FIRST;
-- Attendu : Foissy 1837, Saint-Sérotin 1861, Thory 1869, Sougères 1870,
-- Les Clérimois 1888.

-- ---------------------------------------------------------------------------
-- 2. Les divisions et leurs unités
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS y15_div;
CREATE TEMP TABLE y15_div AS
SELECT DISTINCT
       c.depuis, c.jusqu, c.circonscription, c.canton,
       make_date(c.depuis, 1, 1) AS du,
       make_date(c.jusqu,  1, 1) AS au,
       CASE WHEN c.circonscription ~ '^[0-9]+$'
            THEN :'dep' || '-' || lpad(c.circonscription, 2, '0')
            ELSE :'dep' || '-' || c.circonscription END
         || '@' || c.depuis                                  AS unit_id,
       CASE WHEN c.circonscription ~ '^[0-9]+$'
            THEN 'Yonne ' || c.circonscription
                 || CASE WHEN c.circonscription = '1' THEN 're' ELSE 'e' END
                 || ' circonscription'
            ELSE 'Yonne — collège '
                 || CASE WHEN c.circonscription ~* '^[aeiouyéèêâîôû]'
                         THEN 'd''' ELSE 'de ' END
                 || c.circonscription END                    AS nom,
       (c.depuis < 1848)                                     AS provisoire
  FROM c15_composition c
 WHERE c.dep = :'dep';

\if :{?sans1848}
\else
-- 1848-1852 : le département entier, une seule unité, de liste. Elle n'a pas
-- de canton dans `c15_composition` : chaque canton vivant y est ajouté.
INSERT INTO y15_div
SELECT DISTINCT 1848, 1852, 'département', canton,
       DATE '1848-01-01', DATE '1852-01-01',
       'L' || :'dep' || '01@1848',
       'Yonne — scrutin de liste départemental', false
  FROM y15_atome;
\endif

\echo ''
\echo '=== 2. Les divisions ==='
SELECT depuis, jusqu, count(DISTINCT unit_id) AS circos,
       count(*) AS cantons,
       string_agg(DISTINCT unit_id, ', ') AS unites
  FROM y15_div GROUP BY 1, 2 ORDER BY 1;
-- Attendu : 1815 5/37, 1820 3/37, 1831 5/37, 1848 1/37, 1852 3/37.

\echo ''
\echo '=== 2 bis. Garde-fou : tout canton de 1870 trouve-t-il sa circo à chaque division ? ==='
SELECT d.depuis, k.canton AS canton_sans_circo
  FROM (SELECT DISTINCT depuis FROM y15_div) d
 CROSS JOIN (SELECT DISTINCT canton FROM y15_atome) k
 WHERE NOT EXISTS (SELECT 1 FROM y15_div x
                    WHERE x.depuis = d.depuis AND x.canton = k.canton)
 ORDER BY 1, 2;
-- Attendu : aucune ligne.

-- ---------------------------------------------------------------------------
-- 3. Ce qui va être posé
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS y15_pose;
CREATE TEMP TABLE y15_pose AS
SELECT 'canton'::text AS niveau, 'cantons 1815-1870'::text AS division,
       a.atom_id, a.canton_id AS unit_id,
       greatest(DATE '1815-01-01', a.ne_le) AS valid_from,
       :'d70'::date                          AS valid_to,
       a.ne_le
  FROM y15_atome a
 WHERE a.ne_le < :'d70'::date
UNION ALL
SELECT 'circo', d.depuis || '-' || d.jusqu,
       a.atom_id, d.unit_id,
       greatest(d.du, a.ne_le), d.au, a.ne_le
  FROM y15_atome a
  JOIN y15_div d ON d.canton = a.canton
 WHERE a.ne_le < d.au;

\echo ''
\echo '=== 3. Ce que chaque division recevra ==='
SELECT niveau, division,
       count(DISTINCT unit_id)                                   AS unites,
       count(*)                                                  AS rattachements,
       count(*) FILTER (WHERE valid_from > (SELECT min(p2.valid_from)
                                              FROM y15_pose p2
                                             WHERE p2.division = p.division)) AS entrees_en_cours
  FROM y15_pose p
 GROUP BY 1, 2 ORDER BY 1, 2;
-- Attendu :
--     canton   cantons 1815-1870   37 unités   486   (3 entrées en cours)
--     circo    1815-1820            5          483   0
--     circo    1820-1831            3          483   0
--     circo    1831-1848            5          484   1  (Foissy, 1837)
--     circo    1848-1852            1          484   0
--     circo    1852-1870            3          486   2  (Saint-Sérotin, Thory)
--     total circo 2 420, et 2 906 rattachements en tout.

\echo ''
\echo '=== 4. Garde-fou : ces périodes sont-elles libres pour ces atomes ? ==='
SELECT p.niveau, p.division, count(*) AS rattachements_deja_presents
  FROM y15_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
 WHERE NOT EXISTS (SELECT 1 FROM yonne_1815_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle = m.membership_id::text)
 GROUP BY 1, 2 ORDER BY 1, 2;
-- Attendu : aucune ligne.

\if :{?appliquer}

-- Retirer sa trace AVANT de juger — la leçon de `55`.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM yonne_1815_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM yonne_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM yonne_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE yonne_1815_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM y15_atome WHERE ne_le IS NULL;
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) sans naissance ANR. Voir la recette 1.', n;
    END IF;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT depuis FROM y15_div) d
     CROSS JOIN (SELECT DISTINCT canton FROM y15_atome) k
     WHERE NOT EXISTS (SELECT 1 FROM y15_div x
                        WHERE x.depuis = d.depuis AND x.canton = k.canton);
    IF n > 0 THEN
        RAISE EXCEPTION '% (division, canton) sans circonscription. Voir la '
            'recette 2 bis.', n;
    END IF;

    SELECT count(*) INTO n
      FROM y15_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) existent déjà. Ce fichier COMBLE, '
            'il ne remplace pas. Voir la recette 4.', n;
    END IF;

    SELECT count(*) INTO n FROM y15_pose WHERE valid_from >= valid_to;
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) de durée nulle ou négative.', n;
    END IF;

    -- Une unité neuve ne doit pas déjà exister : ce fichier ne s'approprie
    -- pas l'unité d'un autre.
    SELECT count(*) INTO n
      FROM (SELECT DISTINCT unit_id FROM y15_div) d
      JOIN unit u ON u.unit_id = d.unit_id;
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) de ce fichier existent déjà en base, hors '
            'de sa trace.', n;
    END IF;
END $$;

-- Les unités.
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT DISTINCT d.unit_id, 'circo', :'dep',
           split_part(d.unit_id, '@', 1),
           CASE WHEN d.depuis = 1848 THEN 'liste' ELSE 'uninominal' END,
           d.depuis, d.nom, d.provisoire
      FROM y15_div d
    RETURNING unit_id
)
INSERT INTO yonne_1815_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT d.unit_id, d.nom, d.du, d.au FROM y15_div d;

-- Les rattachements.
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM y15_pose
    RETURNING membership_id
)
INSERT INTO yonne_1815_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM yonne_1815_trace GROUP BY quoi ORDER BY quoi;
-- Attendu : 17 unités, 2 906 rattachements (486 canton + 2 420 circo) ;
-- 16 unités et 2 422 avec -v sans1848=1.

\echo ''
\echo '=== 6. L''Yonne année par année ==='
SELECT v.d AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'canton') AS atomes_canton,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'canton') AS cantons,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'circo')  AS atomes_circo,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'circo')  AS circos
  FROM (VALUES ('1817-06-01'::date), ('1825-06-01'), ('1840-06-01'),
               ('1850-06-01'), ('1855-06-01'), ('1865-06-01'),
               ('1869-06-01'), ('1870-06-01')) v(d)
  JOIN membership m ON m.periode @> v.d
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau AND u.dep = :'dep'
 GROUP BY v.d ORDER BY v.d;
-- Attendu :
--     1817  483 / 37   483 / 5
--     1825  483 / 37   483 / 3
--     1840  484 / 37   484 / 5
--     1850  484 / 37   484 / 1
--     1855  484 / 37   484 / 3
--     1865  485 / 37   485 / 3
--     1869  486 / 37   486 / 3
--     1870  ce que la base avait déjà : 488 atomes au canton.

\echo ''
\echo '=== 7. Aucun atome dans deux unités à la même date, France entière ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT atom_id, niveau, periode FROM membership
         GROUP BY 1, 2, 3 HAVING count(DISTINCT unit_id) > 1) x
 GROUP BY 1;
-- Attendu : aucune ligne (la contrainte EXCLUDE l'interdit déjà).

\echo ''
\echo '=== 8. Ce que la carte rend ==='
SELECT EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'carte_partition_atome')
       AS a_84 \gset
\if :a_84
-- UNE DATE PAR REQUÊTE. Depuis `99` (3 octobre 2026), `carte_partition_atome`
-- est en plpgsql et passe par des tables temporaires (`t84_*`, `t99_*`) qu'elle
-- crée et détruit à chaque appel. Appelée pour plusieurs dates dans UNE requête
-- (`LATERAL` sur un `VALUES`), le deuxième appel détruit les tables que le
-- premier lit encore : « could not open relation with OID ». Premier jeu du
-- 4 octobre, et la recette a emporté la pose entière, le fichier étant joué
-- en `-1`.
--
-- D'où aussi les deux réglages : une RECETTE ne doit jamais annuler une POSE.
-- `ON_ERROR_ROLLBACK` fait de chaque requête un point de reprise ; un échec
-- ici s'affiche, et la transaction continue jusqu'au COMMIT.
\set ON_ERROR_STOP off
\set ON_ERROR_ROLLBACK on
SELECT DATE '1817-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 1) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1817-06-01', :'dep');
SELECT DATE '1840-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 1) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1840-06-01', :'dep');
SELECT DATE '1855-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 1) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1855-06-01', :'dep');
SELECT DATE '1870-06-01' AS a_la_date, count(*) AS atomes_dessines,
       round((ST_Area(ST_Union(geom)) / 1e6)::numeric, 1) AS union_km2,
       round(((sum(ST_Area(geom)) - ST_Area(ST_Union(geom))) / 1e6)::numeric, 3)
                                                          AS recouvrement_km2
  FROM carte_partition_atome(DATE '1870-06-01', :'dep');
\set ON_ERROR_ROLLBACK off
\set ON_ERROR_STOP on
-- Attendu : autour de 7 450 km² à chaque date (`diag_yonne_1815` : 7 450,0
-- à 1870, 7 451,9 pour la trame de 1815), 483 / 484 / 484 / 488 atomes.
\else
\echo '    84 pas encore joué : recette à relire après lui, en rejouant'
\echo '    ce fichier avec -v appliquer=1 (il retire sa trace avant de reposer).'
\endif

\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 105
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 106 — ancien 106_circo_1815_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e106
-- ============================================================================
-- histgis — avant_1945.sql § 106 : les circonscriptions de 1815 à 1870,
--                                     un département à la fois
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=64 -f sql/avant_1945.sql            -- recharger
--   psql -d histgis -v dep=21 -v etape=106 -f sql/avant_1945.sql         -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v dep=21 -v etape=106 -f sql/avant_1945.sql
--
--   # les 43 départements lus le 4 octobre 2026 (21 à 63, la Meurthe en 99,
--   # sans la Moselle), d'un coup ; la boucle s'arrête au premier refus :
--   for d in 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 \
--            42 43 44 45 46 47 48 49 50 51 52 53 55 56 58 59 60 61 62 63 99; do
--   # seconde série (4 octobre 2026, `circo/regles_1815_1870.py`) :
--   #   01 à 20, 64 à 73, 83 — l'Aveyron (12) depuis le 26 octobre 2026.
--     psql -d histgis -P pager=off -1 -v appliquer=1 -v dep=$d \
--          -v etape=106 -f sql/avant_1945.sql > build/p106_$d.log || break
--   done
--
-- Prérequis : `82` (atom_geom_anr, anr_commune) et `64` (c15_composition),
-- RECHARGÉE : `circo/composition_1815_1870.csv` est passé de 14 à 57
-- départements le 4 octobre 2026. `64` n'est pas dans
-- `rejouer_apres_rebuild.sh`.
--
-- CE QUE CE FICHIER EST
-- =====================
-- `105` généralisé. `105` a été écrit pour l'Yonne, après un diagnostic
-- (`diag_yonne_1815`) qui montrait que la carte communale de 1815 y est celle
-- de 1870. Celui-ci pose, pour un département `dep`, les CIRCONSCRIPTIONS de
-- `c15_composition` sur les atomes de 1870, par leur canton de 1870.
--
-- CE QU'IL AFFIRME, ET CE QU'IL N'AFFIRME PAS
-- ===========================================
-- Il affirme ce que dit l'atlas : tel canton était dans telle circonscription.
-- Il en déduit qu'un atome y était aussi, par le canton qu'il a en 1870. C'est
-- exact tant que la commune n'a pas changé de canton entre-temps. Pour l'Yonne
-- on l'a mesuré ; ailleurs ON NE L'A PAS MESURÉ. Avant de poser un
-- département, jouer `diag_yonne_1815.sql -v dep=XX` est la prudence.
--
-- Les cas connus où l'hypothèse est fausse, à l'échelle du canton :
--   * cantons créés entre 1815 et 1870, que l'atlas ne dessine pas encore :
--     le Gard (Bessèges, La Grand-Combe, Alès-Est/-Ouest avant 1863),
--     Saint-Étienne (deux cantons avant 1857, quatre après), Saint-Paul-
--     Trois-Châteaux (Drôme, avant 1852), Étables (Côtes-du-Nord, avant 1831),
--     Calais-Sud-Est (Pas-de-Calais). Ils sont rangés dans la circonscription
--     du canton dont ils sont issus — c'est une approximation, notée dans
--     `circo/regles_1815_1870.py` ;
--   * cantons PARTAGÉS entre deux circonscriptions dont l'atlas ne dit pas
--     les communes (Bordeaux 1831-1848) :
--     posés entiers d'un seul côté. Ceux qu'il nomme sont lus commune par
--     commune (ci-dessous).
-- Voir `circo/verif_1815_1870.md`.
--
-- LES CANTONS PARTAGÉS, LUS COMMUNE PAR COMMUNE
-- =============================================
-- `circo/communes_partagees_1815_1870.csv` : pour une division (depuis,
-- jusqu) et un canton, les communes (cassini) qui ne suivent PAS la
-- circonscription du canton dans `c15_composition`, et celle où elles vont.
-- 26 octobre 2026 : La Fère (02) 1820-1831, Tulle-Sud (19) 1820-1831,
-- Bordeaux-1, 2, 4, 6 (33) 1820-1831, Orléans-Sud (45) 1857-1870, Prayssas
-- et Lavardac (47) 1820-1831 depuis le 22 décembre 2026, Thouarcé
-- (49) 1820-1831, Tarbes-Sud (65) 1834-1848, Draguignan (83) 1820-1831 et
-- Fréjus (83) 1820-1821.
--
-- LES COMMUNES QUI ONT CHANGÉ DE CANTON, LUES COMMUNE PAR COMMUNE
-- ===============================================================
-- `cantons/changements_communes_1815_1870.csv` (le même que `107`) : avant
-- la date de l'acte, l'atome suit pour la circo le canton qu'il avait ALORS,
-- pas son canton de 1870. Premier cas, 10 octobre 2026 : le canton de
-- Villars (01), créé par la loi du 18 juillet 1868 sur Saint-Trivier-sur-
-- Moignans, Chalamont, Meximieux et Châtillon-sur-Chalaronne. Effet réel en
-- 1820-1821 seulement : Birieux (Meximieux) et Marlieux, Saint-Germain-sur-
-- Renon, Saint-Paul-de-Varax (Chalamont) passent de la 1re à la 2e ; aux
-- autres divisions, les quatre cantons sont dans la même circo que Villars.
-- Un acte qui tombe au milieu d'une division coupe le rattachement à sa date
-- quand l'ancien et le nouveau canton ne sont pas dans la même circo.
--
-- LES CANTONS NE SONT PAS POSÉS PAR DÉFAUT
-- ========================================
-- `105` posait aussi les CANTONS avant 1870, parce que Gaudillère garantit
-- qu'aucun canton de l'Yonne n'a bougé. Ce n'est pas vrai partout (ci-dessus).
-- Comme `91` pour la Seine, ce fichier ne pose donc que des circonscriptions.
-- `-v cantons=1` pose aussi les cantons, pour un département dont on sait les
-- cantons stables.
-- 6 octobre 2026 : les cantons 1815-1870 sont désormais posés par `107`,
-- France entière, avec les exceptions de l'atlas. NE PLUS utiliser
-- `-v cantons=1` : ses rattachements chevaucheraient ceux de `107`.
--
-- CE QUI EST POSÉ
-- ===============
--   * CIRCO, chaque division de `c15_composition` pour `dep` :
--         collèges 1815-1820  dep-<nom>@1815      (nommés par l'atlas)
--         numérotées          dep-NN@<millésime>
--   * 1848-1852 : `L<dep>01@1848`, scrutin de liste départemental — si le
--     département a une division antérieure à 1848 (pas la Haute-Savoie).
--     `-v sans1848=1` pour ne pas la poser.
--   * collèges de département (« pas de découpage ») : la Lozère 1820-1831 et
--     1852-1870, les Vosges 1820-1824 et 1828-1831 : `<dep>-D@<millésime>`,
--     une unité, provisoire. Table `t106_college` ci-dessous ; `-v
--     sans_college=1` pour ne pas les poser.
--   * la Mayenne 1852-1870 depuis le 29 novembre 2026 (planche photographiée
--     par Adrien ; elle manquait jusque-là).
--
-- REFUSÉS
-- =======
--   75  la Seine : `87` à `91`.
--   89  l'Yonne : `105`.
--   57  la Moselle : `cantons.sql § 228`. (Ce qui était écrit ici — « pas de
--       trame de 1870 » — était faux : `unit.nom` donne le nom tardif des codes
--       57xx, `unit_version` celui de 1870.)
--
-- TROUS VOULUS — « absents » de `remonte_1815.py`
-- ==============================================
-- Montbéliard et Audincourt ne sont pas au Doubs en 1815 (rattachés en 1816) :
-- ils n'ont pas de circonscription du Doubs en 1815-1820. Table `t106_absent`.
--
-- NOMS ABÎMÉS
-- ===========
-- Quatre noms de `unit` (Saint-Étienne-Nord-/Sud-Ouest, Orléans-Est/-Ouest)
-- portent deux U+FFFD à la place d'une lettre accentuée. La jointure se fait
-- sur le nom RÉPARÉ, comme `remonte_1815.py` : « É » en tête de mot, « é »
-- ailleurs. La source reste à corriger.
--
-- RÉGIME — la règle de `54` et `105` : avant 1848, `uninominal` faute de case
-- (`provisoire = true`) ; 1848-1852 `liste` ; 1852-1870 `uninominal`.
--
-- Réversible : `circo_1815_trace`, par département. Le fichier retire la
-- trace de `dep` avant de reposer, et se rejoue sans risque.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?dep}
\else
    \echo 'Il faut -v dep=XX.'
    \quit
\endif
\set d70 '1870-01-01'

-- LA MEURTHE : `c15_composition` la range sous 99 (le code de TRF-GIS), mais
-- `avant_1945.sql § 39` a rendu ses 29 cantons au 54, et ses unités vivent
-- sous dep = '54' (identifiants 99xx inchangés). On lit donc les atomes et on
-- pose les unités dans le 54 — sans collision : le 54 n'a rien avant 1870, et
-- la Meurthe-et-Moselle commence en 1871. La trace reste tenue sous '99'.
SELECT CASE WHEN :'dep' = '99' THEN '54' ELSE :'dep' END AS dep_u \gset

DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL
       OR to_regclass('histgis.anr_commune') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 82 (et charger anr_commune).';
    END IF;
    IF to_regclass('histgis.creation_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : creation_trace absente (sql/socle.sql § 15).';
    END IF;
    IF to_regclass('histgis.c15_composition') IS NULL THEN
        RAISE EXCEPTION E'PRÉREQUIS : c15_composition absente.\n'
            '  psql -d histgis -v etape=64 -f sql/avant_1945.sql';
    END IF;
END $$;

SELECT :'dep' IN ('75', '89', '57') AS refuse \gset
\if :refuse
    \echo ''
    \echo 'REFUSÉ : 75 (voir 87-91), 89 (voir 105), 57 (voir cantons.sql 228).'
    \quit
\endif

SELECT count(*) AS n_c15 FROM c15_composition WHERE dep = :'dep' \gset
SELECT :n_c15 = 0 AS vide \gset
\if :vide
    \echo ''
    \echo 'Aucune ligne pour ce département dans c15_composition. Recharger :'
    \echo '  psql -d histgis -v etape=64 -f sql/avant_1945.sql'
    \quit
\endif

CREATE TABLE IF NOT EXISTS circo_1815_trace (
    dep  text NOT NULL, quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

-- Les trous voulus, et les collèges de département.
DROP TABLE IF EXISTS t106_absent;
CREATE TEMP TABLE t106_absent (dep text, depuis int, canton text);
INSERT INTO t106_absent VALUES
    ('25', 1815, 'Montbéliard'), ('25', 1815, 'Audincourt'),
    -- seconde série (6 octobre 2026) : les `absents` de regles_1815_1870,
    -- que cette table n'avait pas reçus — le 06 était refusé en 2 bis et la
    -- boucle s'arrêtait là, sans poser 07 à 20, 64 à 73 ni 83.
    -- L'arrondissement de Grasse, varois jusqu'en 1860 et représenté par la
    -- 1re du Var jusqu'en 1863 :
    ('06', 1860, 'Antibes'), ('06', 1860, 'Cannes'),
    ('06', 1860, 'Coursegoules'), ('06', 1860, 'Grasse'),
    ('06', 1860, 'Le Bar'), ('06', 1860, 'Saint-Auban'),
    ('06', 1860, 'Saint-Vallier'), ('06', 1860, 'Vence'),
    -- Villeurbanne, isérois jusqu'en 1852 :
    ('69', 1815, 'Villeurbanne'), ('69', 1820, 'Villeurbanne'),
    ('69', 1831, 'Villeurbanne');

DROP TABLE IF EXISTS t106_college;
CREATE TEMP TABLE t106_college (dep text, depuis int, jusqu int);
\if :{?sans_college}
\else
INSERT INTO t106_college VALUES
    ('48', 1820, 1831), ('48', 1852, 1870),
    ('88', 1820, 1824), ('88', 1828, 1831),
    -- seconde série de photos (4 octobre 2026) :
    ('04', 1820, 1831), ('04', 1852, 1870),
    ('05', 1820, 1831), ('05', 1852, 1870),
    ('20', 1820, 1831), ('20', 1852, 1857),
    ('65', 1820, 1831),
    ('66', 1820, 1831), ('66', 1852, 1869);
\endif

-- Les communes qui ont changé de canton, à la date de l'acte (en-tête).
DROP TABLE IF EXISTS t106_ancien;
CREATE TEMP TABLE t106_ancien (
    dep text, insee text, cassini text, commune text, canton_avant text,
    canton_apres text, cree text, date_acte date, acte text, source text);
\copy t106_ancien FROM 'cantons/changements_communes_1815_1870.csv' WITH (FORMAT csv, HEADER true)
DELETE FROM t106_ancien WHERE dep <> :'dep_u';

-- Les communes des cantons partagés (en-tête).
DROP TABLE IF EXISTS t106_partage;
CREATE TEMP TABLE t106_partage (
    dep text, depuis int, jusqu int, canton text, cassini text, commune text,
    circonscription text, source text);
\copy t106_partage FROM 'circo/communes_partagees_1815_1870.csv' WITH (FORMAT csv, HEADER true)
DELETE FROM t106_partage WHERE dep <> :'dep';
ALTER TABLE t106_partage ADD COLUMN unit_id text;
UPDATE t106_partage
   SET unit_id = :'dep_u' || '-'
                 || CASE WHEN circonscription ~ '^[0-9]+$'
                         THEN lpad(circonscription, 2, '0')
                         ELSE circonscription END
                 || '@' || depuis;

-- La réparation des noms, une seule fois.
CREATE OR REPLACE FUNCTION pg_temp.repare(nom text) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT replace(regexp_replace(nom, '(^|[- ])' || chr(65533) || chr(65533),
                                  '\1É', 'g'),
                   chr(65533) || chr(65533), 'é')
$f$;

-- ---------------------------------------------------------------------------
-- 1. Les atomes du département à 1870, leur canton, leur naissance
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t106_atome;
CREATE TEMP TABLE t106_atome AS
WITH a70 AS (
    SELECT m.atom_id, a.cassini, a.fraction, m.unit_id AS canton_id,
           pg_temp.repare(u.nom) AS canton
      FROM membership m
      JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
      JOIN atom a ON a.atom_id = m.atom_id
     WHERE m.niveau = 'canton' AND m.periode @> :'d70'::date
       AND u.dep = :'dep_u'
), ne_anr AS (
    SELECT atom_id, min(lower(periode)) AS ne_le
      FROM atom_geom_anr GROUP BY atom_id
), ne_mere AS (
    SELECT an.id_com::text AS cassini,
           make_date(min((nullif(an.startdt::text, ''))::numeric::int), 1, 1) AS ne_le
      FROM anr_commune an
     WHERE an.id_com::text IN (SELECT cassini FROM a70)
     GROUP BY 1
), ne_n AS (
    -- Les atomes « N » de `15` (creation_arriere) : un territoire détaché de
    -- sa mère APRÈS la série, qui lui appartenait avant. Ni polygone ANR ni
    -- commune ANR à son nom : il naît avec sa (ses) mère(s), lue(s) dans
    -- `creation_trace`. Mère non-fraction : son polygone ANR ; mère fraction :
    -- sa commune dans `anr_commune`.
    SELECT t.atom_id,
           min(coalesce(na.ne_le,
                        (SELECT make_date(min((nullif(an.startdt::text, ''))
                                              ::numeric::int), 1, 1)
                           FROM anr_commune an
                          WHERE an.id_com::text = am.cassini))) AS ne_le
      FROM creation_trace t
     CROSS JOIN LATERAL unnest(string_to_array(t.meres, ';')) AS m(id)
      JOIN atom am ON am.atom_id = m.id
      LEFT JOIN ne_anr na ON na.atom_id = m.id
     WHERE t.atom_id IN (SELECT atom_id FROM a70)
     GROUP BY t.atom_id
)
SELECT a70.*,
       CASE WHEN a70.atom_id LIKE 'N%' THEN nn.ne_le
            WHEN a70.fraction          THEN nm.ne_le
            -- sans polygone ANR (« ANR ignore cet id_com », `83`) : on tente
            -- la commune brute dans `anr_commune` avant de renoncer.
            ELSE coalesce(na.ne_le, nm.ne_le) END AS ne_le
  FROM a70
  LEFT JOIN ne_anr  na ON na.atom_id = a70.atom_id
  LEFT JOIN ne_mere nm ON nm.cassini = a70.cassini
  LEFT JOIN ne_n    nn ON nn.atom_id = a70.atom_id;

\echo ''
\echo '=== 1. Les atomes du département à 1870, et quand ils naissent ==='
SELECT count(*)                                              AS atomes,
       count(DISTINCT canton)                                AS cantons,
       count(*) FILTER (WHERE fraction)                      AS fractions,
       count(*) FILTER (WHERE ne_le <= DATE '1815-01-01')    AS vivants_en_1815,
       count(*) FILTER (WHERE ne_le >  DATE '1815-01-01'
                          AND ne_le <  :'d70'::date)         AS nes_1815_1870,
       count(*) FILTER (WHERE ne_le >= :'d70'::date)         AS nes_en_1870_ou_apres,
       count(*) FILTER (WHERE ne_le IS NULL)                 AS sans_naissance
  FROM t106_atome;

SELECT atom_id, cassini, canton, ne_le
  FROM t106_atome
 WHERE ne_le > DATE '1815-01-01' OR ne_le IS NULL
 ORDER BY ne_le NULLS FIRST, canton;
-- « sans_naissance » : ces atomes ne seront PAS posés (date d'entrée inconnue),
-- ils resteront un trou de 1815 à 1870. La pose refuse au-delà de 2 %.

-- ---------------------------------------------------------------------------
-- 2. Les divisions et leurs unités
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t106_div;
CREATE TEMP TABLE t106_div AS
SELECT DISTINCT
       c.depuis::int AS depuis, c.jusqu::int AS jusqu, c.circonscription,
       c.canton,
       make_date(c.depuis, 1, 1) AS du,
       make_date(c.jusqu,  1, 1) AS au,
       CASE WHEN c.circonscription ~ '^[0-9]+$'
            THEN :'dep_u' || '-' || lpad(c.circonscription, 2, '0')
            ELSE :'dep_u' || '-' || c.circonscription END
         || '@' || c.depuis                                  AS unit_id,
       CASE WHEN c.circonscription ~ '^[0-9]+$'
            THEN c.departement || ' ' || c.circonscription
                 || CASE WHEN c.circonscription = '1' THEN 're' ELSE 'e' END
                 || ' circonscription'
            ELSE c.departement || ' — collège '
                 || CASE WHEN c.circonscription ~* '^[aeiouyéèêâîôûh]'
                         THEN 'd''' ELSE 'de ' END
                 || c.circonscription END                    AS nom,
       (c.depuis < 1848)                                     AS provisoire,
       'uninominal'::text                                    AS regime
  FROM c15_composition c
 WHERE c.dep = :'dep';

SELECT min(departement) AS nom_dep FROM c15_composition WHERE dep = :'dep' \gset
SELECT EXISTS (SELECT 1 FROM t106_div WHERE depuis < 1848) AS avant_1848 \gset

\if :{?sans1848}
\else
\if :avant_1848
INSERT INTO t106_div
SELECT DISTINCT 1848, 1852, 'département', canton,
       DATE '1848-01-01', DATE '1852-01-01',
       'L' || :'dep_u' || '01@1848',
       :'nom_dep' || ' — scrutin de liste départemental', false, 'liste'
  FROM t106_atome;
\endif
\endif

-- Les collèges de département : une unité, tout le département.
INSERT INTO t106_div
SELECT DISTINCT k.depuis, k.jusqu, 'département', a.canton,
       make_date(k.depuis, 1, 1), make_date(k.jusqu, 1, 1),
       :'dep_u' || '-D@' || k.depuis,
       :'nom_dep' || ' — collège de département', true, 'uninominal'
  FROM t106_college k CROSS JOIN t106_atome a
 WHERE k.dep = :'dep';

\echo ''
\echo '=== 2. Les divisions ==='
SELECT depuis, jusqu, count(DISTINCT unit_id) AS circos,
       count(*) AS cantons,
       left(string_agg(DISTINCT unit_id, ', '), 100) AS unites
  FROM t106_div GROUP BY 1, 2 ORDER BY 1;

\echo ''
\echo '=== 2 bis. Garde-fou : tout canton de 1870 trouve-t-il sa circo à chaque division ? ==='
DROP TABLE IF EXISTS t106_trou;
CREATE TEMP TABLE t106_trou AS
SELECT d.depuis, k.canton,
       EXISTS (SELECT 1 FROM t106_absent x
                WHERE x.dep = :'dep' AND x.depuis = d.depuis
                  AND x.canton = k.canton) AS voulu
  FROM (SELECT DISTINCT depuis FROM t106_div) d
 CROSS JOIN (SELECT DISTINCT canton FROM t106_atome) k
 WHERE NOT EXISTS (SELECT 1 FROM t106_div x
                    WHERE x.depuis = d.depuis AND x.canton = k.canton);
SELECT * FROM t106_trou ORDER BY voulu, depuis, canton;
-- Attendu : aucune ligne, ou seulement des trous « voulu = t » (Doubs 1815).
-- Un trou non voulu est presque toujours un NOM : le canton de l'atlas ne
-- s'écrit pas comme celui de `unit`. Voir aussi la recette 2 ter.

\echo ''
\echo '=== 2 ter. Cantons de c15_composition sans atome à 1870 ==='
SELECT DISTINCT d.depuis, d.canton
  FROM t106_div d
 WHERE d.circonscription <> 'département'
   AND NOT EXISTS (SELECT 1 FROM t106_atome a WHERE a.canton = d.canton)
 ORDER BY 1, 2;
-- Attendu : aucune ligne. Une ligne ici et une en 2 bis = un nom à accorder.

\echo ''
\echo '=== 2 quater. Le CSV des communes qui ont changé de canton ==='
DROP TABLE IF EXISTS t106_ancien_ko;
CREATE TEMP TABLE t106_ancien_ko AS
SELECT x.commune, x.cassini, x.canton_avant, x.canton_apres,
       'commune introuvable dans son canton de 1870' AS probleme
  FROM t106_ancien x
 WHERE NOT EXISTS (SELECT 1 FROM t106_atome a
                    WHERE a.cassini = x.cassini AND a.canton = x.canton_apres)
UNION ALL
SELECT x.commune, x.cassini, x.canton_avant, x.canton_apres,
       'canton d''avant absent d''une division antérieure à l''acte'
  FROM t106_ancien x
  JOIN (SELECT DISTINCT depuis, du FROM t106_div
         WHERE circonscription <> 'département') d ON d.du < x.date_acte
 WHERE NOT EXISTS (SELECT 1 FROM t106_div y
                    WHERE y.depuis = d.depuis AND y.canton = x.canton_avant)
   AND NOT EXISTS (SELECT 1 FROM t106_absent z
                    WHERE z.dep = :'dep' AND z.depuis = d.depuis
                      AND z.canton = x.canton_avant);
SELECT x.commune, x.canton_avant, x.canton_apres, x.date_acte,
       (SELECT count(*) FROM t106_atome a
         WHERE a.cassini = x.cassini AND a.canton = x.canton_apres) AS atomes
  FROM t106_ancien x ORDER BY x.canton_apres, x.canton_avant, x.commune;
SELECT * FROM t106_ancien_ko ORDER BY 1;
-- Attendu : atomes >= 1 sur chaque ligne, et la seconde requête vide.

\echo ''
\echo '=== 2 quinquies. Le CSV des cantons partagés ==='
DROP TABLE IF EXISTS t106_partage_ko;
CREATE TEMP TABLE t106_partage_ko AS
SELECT x.commune, x.cassini, x.canton, x.depuis,
       'commune introuvable dans son canton de 1870' AS probleme
  FROM t106_partage x
 WHERE NOT EXISTS (SELECT 1 FROM t106_atome a
                    WHERE a.cassini = x.cassini AND a.canton = x.canton)
UNION ALL
SELECT x.commune, x.cassini, x.canton, x.depuis,
       'division ou circonscription absente de c15_composition'
  FROM t106_partage x
 WHERE NOT EXISTS (SELECT 1 FROM t106_div d
                    WHERE d.depuis = x.depuis AND d.jusqu = x.jusqu
                      AND d.unit_id = x.unit_id)
UNION ALL
SELECT x.commune, x.cassini, x.canton, x.depuis,
       'la commune suit déjà cette circonscription par son canton'
  FROM t106_partage x
 WHERE EXISTS (SELECT 1 FROM t106_div d
                WHERE d.depuis = x.depuis AND d.canton = x.canton
                  AND d.unit_id = x.unit_id);
SELECT x.depuis, x.jusqu, x.canton, x.commune, x.unit_id,
       (SELECT string_agg(d.unit_id, ', ') FROM t106_div d
         WHERE d.depuis = x.depuis AND d.canton = x.canton) AS canton_dans
  FROM t106_partage x ORDER BY 1, 3, 4;
SELECT * FROM t106_partage_ko ORDER BY 1;
-- Attendu : la seconde requête vide.

-- ---------------------------------------------------------------------------
-- 3. Ce qui va être posé
-- ---------------------------------------------------------------------------
-- Chaque atome en morceaux de canton : un seul (son canton de 1870), ou deux
-- pour une commune du CSV (l'ancien canton avant l'acte, celui de 1870
-- après). Deux morceaux qui tombent dans la même circo d'une division se
-- recollent (min/max) ; sinon le rattachement est coupé à la date de l'acte.
-- Une commune d'un canton partagé prend, pour la division, l'unité du CSV.
DROP TABLE IF EXISTS t106_pose;
CREATE TEMP TABLE t106_pose AS
WITH morceau AS (
    SELECT a.atom_id, a.cassini, a.ne_le, a.canton, a.ne_le AS des,
           :'d70'::date AS jusqua
      FROM t106_atome a
     WHERE NOT EXISTS (SELECT 1 FROM t106_ancien x
                        WHERE x.cassini = a.cassini AND x.canton_apres = a.canton)
    UNION ALL
    SELECT a.atom_id, a.cassini, a.ne_le, x.canton_avant, a.ne_le, x.date_acte
      FROM t106_atome a
      JOIN t106_ancien x ON x.cassini = a.cassini AND x.canton_apres = a.canton
    UNION ALL
    SELECT a.atom_id, a.cassini, a.ne_le, a.canton,
           greatest(a.ne_le, x.date_acte),
           :'d70'::date
      FROM t106_atome a
      JOIN t106_ancien x ON x.cassini = a.cassini AND x.canton_apres = a.canton
)
SELECT 'circo'::text AS niveau, d.depuis || '-' || d.jusqu AS division,
       m.atom_id, coalesce(p.unit_id, d.unit_id) AS unit_id,
       min(greatest(d.du, m.des)) AS valid_from,
       max(least(d.au, m.jusqua)) AS valid_to, m.ne_le
  FROM morceau m
  JOIN t106_div d ON d.canton = m.canton
  LEFT JOIN t106_partage p ON p.depuis = d.depuis AND p.jusqu = d.jusqu
                          AND p.canton = m.canton AND p.cassini = m.cassini
 WHERE m.ne_le IS NOT NULL                       -- greatest() ignore les NULL
   AND greatest(d.du, m.des) < least(d.au, m.jusqua)
 GROUP BY 1, 2, 3, 4, 7;

\if :{?cantons}
-- Les cantons, sur option : de la première division où le canton figure, ou
-- de la naissance de l'atome, jusqu'en 1870.
INSERT INTO t106_pose
SELECT 'canton', 'cantons avant 1870', a.atom_id, a.canton_id,
       greatest(f.du, a.ne_le), :'d70'::date, a.ne_le
  FROM t106_atome a
  JOIN (SELECT canton, min(du) AS du FROM t106_div GROUP BY canton) f
    ON f.canton = a.canton
 WHERE a.ne_le < :'d70'::date;
\endif

\echo ''
\echo '=== 3. Ce que chaque division recevra ==='
SELECT niveau, division,
       count(DISTINCT unit_id)                                   AS unites,
       count(*)                                                  AS rattachements,
       count(*) FILTER (WHERE valid_from > (SELECT min(p2.valid_from)
                                              FROM t106_pose p2
                                             WHERE p2.division = p.division)) AS entrees_en_cours
  FROM t106_pose p
 GROUP BY 1, 2 ORDER BY 1, 2;

\echo ''
\echo '=== 4. Garde-fou : ces périodes sont-elles libres pour ces atomes ? ==='
SELECT p.niveau, p.division, count(*) AS rattachements_deja_presents
  FROM t106_pose p
  JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                   AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
 WHERE NOT EXISTS (SELECT 1 FROM circo_1815_trace t
                    WHERE t.quoi = 'membership'
                      AND t.cle = m.membership_id::text)
 GROUP BY 1, 2 ORDER BY 1, 2;
-- Attendu : aucune ligne.

\if :{?appliquer}

-- Retirer la trace de CE département avant de juger — la leçon de `55`.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM circo_1815_trace t
                WHERE t.dep = :'dep' AND t.quoi = 'membership'
                  AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM circo_1815_trace t
                WHERE t.dep = :'dep' AND t.quoi = 'unit' AND t.cle = v.unit_id);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM circo_1815_trace t
                WHERE t.dep = :'dep' AND t.quoi = 'unit' AND t.cle = u.unit_id);
DELETE FROM circo_1815_trace WHERE dep = :'dep';

DO $$
DECLARE n bigint;
BEGIN
    -- Un atome sans naissance connue n'est PAS posé : sa date d'entrée est
    -- inconnue, et l'on n'en invente pas. Il reste un trou, listé en
    -- recette 1. Au-delà de 2 % des atomes, c'est un défaut systématique
    -- (prérequis manquant, jointure fausse) : on refuse.
    SELECT count(*) INTO n FROM t106_atome;
    IF n = 0 THEN
        RAISE EXCEPTION 'Aucun atome du département à 1870 : rien à poser '
            '(le code de département des cantons n''est pas celui attendu ?).';
    END IF;

    SELECT count(*) INTO n FROM t106_atome WHERE ne_le IS NULL;
    IF n > 0.02 * (SELECT count(*) FROM t106_atome) THEN
        RAISE EXCEPTION '% atome(s) sans naissance, plus de 2 %% du département. '
            'Voir la recette 1.', n;
    ELSIF n > 0 THEN
        RAISE NOTICE '% atome(s) sans naissance connue : non posés (recette 1).', n;
    END IF;

    SELECT count(*) INTO n FROM t106_trou WHERE NOT voulu;
    IF n > 0 THEN
        RAISE EXCEPTION '% (division, canton) sans circonscription. Voir la '
            'recette 2 bis.', n;
    END IF;

    SELECT count(*) INTO n FROM t106_ancien_ko;
    IF n > 0 THEN
        RAISE EXCEPTION '% problème(s) dans le CSV des communes qui ont changé '
            'de canton. Voir la recette 2 quater.', n;
    END IF;

    SELECT count(*) INTO n FROM t106_partage_ko;
    IF n > 0 THEN
        RAISE EXCEPTION '% problème(s) dans le CSV des cantons partagés. '
            'Voir la recette 2 quinquies.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t106_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = p.niveau
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) existent déjà. Ce fichier COMBLE, '
            'il ne remplace pas. Voir la recette 4.', n;
    END IF;

    SELECT count(*) INTO n FROM t106_pose WHERE valid_from >= valid_to;
    IF n > 0 THEN
        RAISE EXCEPTION '% rattachement(s) de durée nulle ou négative.', n;
    END IF;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT unit_id FROM t106_div) d
      JOIN unit u ON u.unit_id = d.unit_id;
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) de ce fichier existent déjà en base, hors '
            'de sa trace.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT DISTINCT d.unit_id, 'circo', :'dep_u',
           split_part(d.unit_id, '@', 1), d.regime, d.depuis, d.nom,
           d.provisoire
      FROM t106_div d
    RETURNING unit_id
)
INSERT INTO circo_1815_trace (dep, quoi, cle)
SELECT :'dep', 'unit', unit_id FROM ins;

INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT d.unit_id, d.nom, d.du, d.au FROM t106_div d;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t106_pose
    RETURNING membership_id
)
INSERT INTO circo_1815_trace (dep, quoi, cle)
SELECT :'dep', 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 5. Pose ==='
SELECT quoi, count(*) FROM circo_1815_trace WHERE dep = :'dep'
 GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 6. Le département, date par date ==='
SELECT v.d AS a_la_date,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'canton') AS atomes_canton,
       count(DISTINCT m.atom_id) FILTER (WHERE m.niveau = 'circo')  AS atomes_circo,
       count(DISTINCT m.unit_id) FILTER (WHERE m.niveau = 'circo')  AS circos
  FROM (VALUES ('1817-06-01'::date), ('1822-06-01'), ('1826-06-01'),
               ('1840-06-01'), ('1850-06-01'), ('1855-06-01'), ('1860-06-01'),
               ('1865-06-01'), ('1869-06-01')) v(d)
  JOIN membership m ON m.periode @> v.d
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau AND u.dep = :'dep_u'
 GROUP BY v.d ORDER BY v.d;
-- Attendu : à chaque date, atomes_circo = les atomes nés à cette date
-- (recette 1), et le nombre de circonscriptions de la recette 2.

\echo ''
\echo '=== 7. Aucun atome dans deux unités à la même date, France entière ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT atom_id, niveau, periode FROM membership
         GROUP BY 1, 2, 3 HAVING count(DISTINCT unit_id) > 1) x
 GROUP BY 1;
-- Attendu : aucune ligne (la contrainte EXCLUDE l'interdit déjà).

\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 -v dep=' :dep
\endif
-- fin du § 106
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 107 — ancien 107_cantons_1815_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e107
-- ============================================================================
-- histgis — avant_1945.sql § 107 : les CANTONS de 1815 à 1870,
--                                       France entière, en une passe
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -P pager=off -v etape=107 -f sql/avant_1945.sql          -- à blanc
--   psql -d histgis -P pager=off -1 -v appliquer=1 \
--        -v etape=107 -f sql/avant_1945.sql > build/p107.log
--   psql -d histgis -1 -v retirer=1 -v etape=107 -f sql/avant_1945.sql      -- tout retirer
--
-- Prérequis : ceux de `106` — `82` (atom_geom_anr, anr_commune), `15`
-- (creation_trace), `64` (c15_composition), `39` (la Meurthe rendue au 54),
-- `05` (atom_geom, repli géométrique). Indépendant des circos : peut passer
-- avant ou après `106`.
--
-- POURQUOI CE FICHIER
-- ===================
-- `106` a posé les CIRCONSCRIPTIONS 1815-1870 dans 86 départements, mais pas
-- les cantons : son option `-v cantons=1` remontait le canton de 1870 tel
-- quel jusqu'en 1815, et l'atlas montre que c'est faux à quelques endroits.
-- Résultat : de 1815 à 1869, la carte avait des circos et AUCUN canton (sauf
-- l'Yonne, `105`). Ce fichier comble ce trou (remarque d'Adrien, 6 octobre
-- 2026).
--
-- CE QU'IL AFFIRME
-- ================
-- L'hypothèse est celle de `106` : un atome était, avant 1870, dans son
-- canton de 1870. Elle est vraie partout où ni l'atlas ni ANR ne disent le
-- contraire ; elle a été MESURÉE dans l'Yonne seulement (`diag_yonne_1815`).
-- Chaque atome est posé de max(début, naissance) au 1er janvier 1870 :
--   * début = la première division de `c15_composition` où figure son canton
--     (1815 presque partout ; 1860 pour la Savoie, la Haute-Savoie et le comté
--     de Nice ; 1820 pour Montbéliard et Audincourt, doubistes en 1816) ; à
--     défaut, la première division du département ; à défaut, 1815 ;
--   * naissance = celle de `106` (premier polygone ANR, commune-mère pour les
--     fractions, mères de `creation_trace` pour les atomes N). Un atome sans
--     naissance connue n'est pas posé.
--
-- LES EXCEPTIONS DE L'ATLAS — les tables t107_suit et t107_avant ci-dessous
-- ==========================================================================
-- Les cartes de Gaudillère datent un changement à la carte près (1815, 1820,
-- 1831, 1848, 1852, 1857, 1863, 1869) : la date posée est celle de la
-- PREMIÈRE carte qui montre le nouvel état, comme pour les circos.
--
--   « suit » — canton de 1870 qui n'existe pas encore : avant la date, ses
--   atomes vont au canton dont il est issu.
--     22  Étables                < 1831  le canton voisin le plus proche  DOUTE
--     26  Saint-Paul-Trois-Ch.   < 1852  Pierrelatte
--     30  Bessèges               < 1863  Saint-Ambroix
--     69  Amplepuis              < 1870  Thizy
--     70  Marnay                 < 1870  Gy ou Pesmes, au plus proche     DOUTE
--     71  Le Creusot             < 1870  Montcenis   (canton de 1874 : 1870-1874
--                                                     reste faux dans la base)
--     83  Le Luc                 < 1831  Besse
--     83  Solliès-Pont           < 1831  Cuers
--     83  La Seyne-sur-Mer       < 1870  Ollioules
--   Trouville-sur-Mer (14) et Montceau-les-Mines (71), que l'atlas ne dessine
--   pas non plus, n'existent pas dans la trame de 1870 : leurs communes y sont
--   déjà dans Pont-l'Évêque et Mont-Saint-Vincent. Rien à faire (recette 2 du
--   premier passage, 6 octobre 2026).
--   Quand l'atlas donne deux mères, ou n'en donne pas, chaque atome va au
--   candidat le plus proche (distance, puis longueur de frontière commune) :
--   la carte de 1870 n'a pas de quoi mieux faire.
--
--   « avant » — cantons de 1870 issus d'une scission : avant la date, leurs
--   atomes forment une unité NOUVELLE, provisoire, sans numéro INSEE.
--     03  C03-Montluçon            < 1863  Montluçon-Est + -Ouest + Commentry
--     30  C30-Alès                 < 1863  Alès-Est + Alès-Ouest
--     42  C42-Saint-Étienne-Est    < 1863  Saint-Étienne-Nord-Est + -Sud-Est
--     42  C42-Saint-Étienne-Ouest  < 1863  Saint-Étienne-Nord-Ouest + -Sud-Ouest
--     68  C68-Mulhouse             < 1863  Mulhouse-Nord + Mulhouse-Sud
--   Saint-Étienne : SEE = NE + SE, SEO = NO + SO est l'approximation de
--   `regles_1815_1870.py`, pas une lecture.
--
-- LES COMMUNES QUI ONT CHANGÉ DE CANTON, LUES COMMUNE PAR COMMUNE
-- ================================================================
-- `cantons/changements_communes_1815_1870.csv` (chargé aussi par `106`) :
-- une ligne par commune, son canton avant la DATE EXACTE de l'acte, son
-- canton de 1870 après ; `cree` = oui quand l'acte crée ce canton (tous ses
-- atomes doivent alors avoir une ligne : garde-fou 3 ter). Plus fin que « suit » : la mère est dite commune par
-- commune, et la date est celle de l'acte, pas celle d'une carte.
--     01  Villars  < 18.7.1868  L. 18.7.1868 (annexe VII p.787) :
--         Villars, Bouligneux, Lapeyrouse, Monthieux  <- Saint-Trivier-sur-M.
--         Marlieux, St-Germain-sur-Renon, St-Paul-de-Varax  <- Chalamont
--         Birieux  <- Meximieux ;  La Chapelle-du-Châtelard  <- Châtillon-
--         sur-Chalaronne (« Chatillon » de l'annexe : pas Châtillon-de-
--         Michaille, sans contact avec la Dombes).
--   L'atlas ne dessine Villars sur aucune carte 1815-1870 : la création de
--   1868 tombe entre ses cartes de 1863 et 1869 (remarque d'Adrien, 10
--   octobre 2026).
--
-- CE QUI N'EST PAS TRAITÉ, VOLONTAIREMENT
-- =======================================
--   * Les « fusions » de `regles_*` qui ne sont que des pastilles non
--     détaillées (Valence, Morlaix, Rochefort, Roubaix, Strasbourg, Lyon,
--     Lille, Marseille, Le Mans) : la carte ne dessine pas la limite, cela ne
--     veut pas dire qu'il n'y avait qu'un canton. Posés comme en 1870.
--   * Vitré-Nord/-Sud (avant 1857) = Vitré-Est/-Ouest : partage différent
--     probable, non lu. Posés comme en 1870.
--   * Ghisoni (20), que l'atlas ne nomme pas : absence de nom sur une petite
--     carte, pas preuve d'inexistence. Posé comme en 1870. (Villars (01),
--     longtemps rangé ici, est créé en 1868 : voir le CSV ci-dessus.)
--   * Caen-Nord/-Sud (1815) = Caen-Est/-Ouest : idem.
--   * L'arrondissement de Grasse (varois jusqu'en 1860, au 06 dans la base) :
--     ses cantons commencent ici en 1863 comme ses circos ; `§ 240` pose avant.
--   * Les communes qui ont changé de canton SANS que l'atlas le montre : non
--     mesuré hors de l'Yonne.
--   * 75 (la Seine : arrondissements de Paris avant 1860, annexion — à faire à
--     part), 89 (posé par `105`), 57 (pas de trame de 1870).
--
-- LES NOMS
-- ========
-- Chaque canton reçoit une `unit_version` de son premier rattachement au
-- 1er janvier 1870, au nom qu'il porte en 1870 — ou, avant la date de la
-- table t107_nom, au nom que lui donne l'atlas (chef-lieu transféré :
-- Saint-Martin-de-Valgalgues pour La Grand-Combe avant 1863, etc.). Une
-- version n'est posée que si l'unité n'en a aucune qui chevauche (recette 6).
--
-- CE QUI EXISTE DÉJÀ N'EST PAS REMPLACÉ
-- =====================================
-- Si un atome a déjà un rattachement cantonal avant 1870 (l'Yonne, une
-- pose locale), la période posée par ce fichier s'ARRÊTE au début du premier
-- rattachement existant, ou n'est pas posée s'il couvre déjà son début.
-- Recette 4 : ce qui est rogné, par département.
--
-- Réversible : `canton_1815_trace`. Le fichier retire sa trace avant de
-- reposer, et se rejoue sans risque. `-v retirer=1` retire et s'arrête.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set d70 '1870-01-01'

CREATE TABLE IF NOT EXISTS canton_1815_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);

\if :{?retirer}
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE canton_1815_trace;
\echo 'Trace de 107 retirée.'
\quit
\endif

DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL
       OR to_regclass('histgis.anr_commune') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 82 (et charger anr_commune).';
    END IF;
    IF to_regclass('histgis.creation_trace') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : creation_trace absente (sql/socle.sql § 15).';
    END IF;
    IF to_regclass('histgis.c15_composition') IS NULL THEN
        RAISE EXCEPTION E'PRÉREQUIS : c15_composition absente.\n'
            '  psql -d histgis -v etape=64 -f sql/avant_1945.sql';
    END IF;
    IF to_regclass('histgis.atom_geom') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : atom_geom absente (sql/socle.sql § 05).';
    END IF;
END $$;

-- La réparation des noms de `106` (deux U+FFFD pour une lettre accentuée).
CREATE OR REPLACE FUNCTION pg_temp.repare(nom text) RETURNS text
LANGUAGE sql IMMUTABLE AS $f$
    SELECT replace(regexp_replace(nom, '(^|[- ])' || chr(65533) || chr(65533),
                                  '\1É', 'g'),
                   chr(65533) || chr(65533), 'é')
$f$;

-- ---------------------------------------------------------------------------
-- 0. Les règles
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t107_exclu;
CREATE TEMP TABLE t107_exclu (dep text PRIMARY KEY, raison text);
INSERT INTO t107_exclu VALUES
    ('75', 'la Seine : cantons posés par cantons.sql § 227'),
    ('89', 'l''Yonne : cantons posés par 105'),
    ('57', 'la Moselle : cantons posés par cantons.sql § 228');

DROP TABLE IF EXISTS t107_suit;
CREATE TEMP TABLE t107_suit (
    dep text, canton text, jusqu int, meres text[], doute boolean, note text);
INSERT INTO t107_suit VALUES
    ('22', 'Étables', 1831, NULL, true,
     'n''apparaît qu''à la carte 1831-1848 ; mère non dite : canton voisin le plus proche'),
    ('26', 'Saint-Paul-Trois-Châteaux', 1852, ARRAY['Pierrelatte'], false,
     'dessiné à partir de 1852 ; avant, compris dans Pierrelatte'),
    ('30', 'Bessèges', 1863, ARRAY['Saint-Ambroix'], false,
     'n''apparaît qu''en 1863 ; suit Saint-Ambroix'),
    ('69', 'Amplepuis', 1870, ARRAY['Thizy'], false,
     'non dessiné ; issu de Thizy'),
    ('70', 'Marnay', 1870, ARRAY['Gy', 'Pesmes'], true,
     'non dessiné ; suit Gy et Pesmes : chaque atome au plus proche'),
    ('71', 'Le Creusot', 1870, ARRAY['Montcenis'], false,
     'canton de 1874 ; issu de Montcenis'),
    ('83', 'Le Luc', 1831, ARRAY['Besse'], false,
     'dessiné à partir de 1831 ; avant, suit Besse'),
    ('83', 'Solliès-Pont', 1831, ARRAY['Cuers'], false,
     'dessiné à partir de 1831 ; avant, suit Cuers'),
    ('83', 'La Seyne-sur-Mer', 1870, ARRAY['Ollioules'], false,
     'canton postérieur ; suit Ollioules');

DROP TABLE IF EXISTS t107_avant;
CREATE TEMP TABLE t107_avant (
    dep text, unit_id text, nom text, jusqu int, cantons text[], note text);
INSERT INTO t107_avant VALUES
    ('03', 'C03-Montluçon', 'Montluçon', 1863,
     ARRAY['Montluçon-Est', 'Montluçon-Ouest', 'Commentry'],
     '« Montluçon » avant 1863 ; Commentry dessiné à partir de 1863'),
    ('30', 'C30-Alès', 'Alès', 1863,
     ARRAY['Alès-Est', 'Alès-Ouest'],
     'un seul canton d''Alès jusqu''à la carte de 1863'),
    ('42', 'C42-Saint-Étienne-Est', 'Saint-Étienne-Est', 1863,
     ARRAY['Saint-Étienne-Nord-Est', 'Saint-Étienne-Sud-Est'],
     'deux cantons jusqu''à la carte de 1857 ; SEE = NE + SE, approximation'),
    ('42', 'C42-Saint-Étienne-Ouest', 'Saint-Étienne-Ouest', 1863,
     ARRAY['Saint-Étienne-Nord-Ouest', 'Saint-Étienne-Sud-Ouest'],
     'deux cantons jusqu''à la carte de 1857 ; SEO = NO + SO, approximation'),
    ('68', 'C68-Mulhouse', 'Mulhouse', 1863,
     ARRAY['Mulhouse-Nord', 'Mulhouse-Sud'],
     '« Mulhouse » avant 1863');

-- Les noms de l'atlas, quand le chef-lieu a changé (même territoire).
-- « (1815) » dans `regles_*` = la seule carte de 1815, d'où 1820.
DROP TABLE IF EXISTS t107_nom;
CREATE TEMP TABLE t107_nom (dep text, canton text, ancien text, jusqu int);
INSERT INTO t107_nom VALUES
    ('18', 'Saint-Martin-d''Auxigny',  'Menetou-Salon',              1820),
    ('24', 'Sigoulès',                 'Cunèges',                    1820),
    ('24', 'Saint-Astier',             'Grignols',                   1831),
    ('27', 'Amfreville-la-Campagne',   'Tourville',                  1831),
    ('27', 'Fleury-sur-Andelle',       'Grainville',                 1848),
    ('29', 'Plouigneau',               'Le Ponthou',                 1831),
    ('30', 'La Grand-Combe',           'Saint-Martin-de-Valgalgues', 1863),
    ('39', 'Beaufort',                 'Cousance',                   1820),
    ('39', 'Saint-Laurent',            'Les Petites-Chiettes',       1869),
    ('42', 'Saint-Galmier',            'Chazelles-sur-Lyon',         1820),
    ('46', 'Latronquière',             'Gorses',                     1820),
    ('52', 'Châteauvillain',           'Ville-sur-Aujon',            1820),
    ('56', 'La Gacilly',               'Carentoir',                  1852),
    ('59', 'Cysoing',                  'Templeuve',                  1820),
    ('61', 'Messei',                   'Saint-Gervais-de-Messei',    1820),
    ('62', 'Calais-Nord-Ouest',        'Calais',                     1852),
    ('69', 'Lamure-sur-Azergues',      'Saint-Nizier-d''Azergues',   1852),
    ('83', 'Rians',                    'Ginasservis',                1831);

-- Les communes qui ont changé de canton, à la date de l'acte (en-tête).
DROP TABLE IF EXISTS t107_ancien;
CREATE TEMP TABLE t107_ancien (
    dep text, insee text, cassini text, commune text, canton_avant text,
    canton_apres text, cree text, date_acte date, acte text, source text);
\copy t107_ancien FROM 'cantons/changements_communes_1815_1870.csv' WITH (FORMAT csv, HEADER true)
DELETE FROM t107_ancien WHERE dep IN (SELECT dep FROM t107_exclu);

-- ---------------------------------------------------------------------------
-- 1. Les atomes de 1870, leur canton, leur naissance, leur début
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t107_atome;
CREATE TEMP TABLE t107_atome AS
WITH a70 AS (
    SELECT m.atom_id, a.cassini, a.fraction, u.dep::text AS dep,
           m.unit_id AS canton_id, pg_temp.repare(u.nom) AS canton
      FROM membership m
      JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
      JOIN atom a ON a.atom_id = m.atom_id
     WHERE m.niveau = 'canton' AND m.periode @> :'d70'::date
       AND u.dep::text NOT IN (SELECT dep FROM t107_exclu)
), ne_anr AS (
    SELECT atom_id, min(lower(periode)) AS ne_le
      FROM atom_geom_anr WHERE atom_id IN (SELECT atom_id FROM a70)
     GROUP BY atom_id
), ne_mere AS (
    SELECT an.id_com::text AS cassini,
           make_date(min((nullif(an.startdt::text, ''))::numeric::int), 1, 1) AS ne_le
      FROM anr_commune an
     WHERE an.id_com::text IN (SELECT cassini FROM a70)
     GROUP BY 1
), ne_n AS (
    SELECT t.atom_id,
           min(coalesce(na.ne_le,
                        (SELECT make_date(min((nullif(an.startdt::text, ''))
                                              ::numeric::int), 1, 1)
                           FROM anr_commune an
                          WHERE an.id_com::text = am.cassini))) AS ne_le
      FROM creation_trace t
     CROSS JOIN LATERAL unnest(string_to_array(t.meres, ';')) AS m(id)
      JOIN atom am ON am.atom_id = m.id
      LEFT JOIN ne_anr na ON na.atom_id = m.id
     WHERE t.atom_id IN (SELECT atom_id FROM a70)
     GROUP BY t.atom_id
), c15 AS (
    -- La Meurthe : 99 dans c15_composition, 54 dans `unit` (`39`).
    SELECT CASE WHEN dep = '99' THEN '54' ELSE dep END AS dep,
           canton, make_date(depuis::int, 1, 1) AS du
      FROM c15_composition
), debut_canton AS (
    SELECT dep, canton, min(du) AS du FROM c15 GROUP BY 1, 2
), debut_dep AS (
    SELECT dep, min(du) AS du FROM c15 GROUP BY 1
)
SELECT a70.*,
       CASE WHEN a70.atom_id LIKE 'N%' THEN nn.ne_le
            WHEN a70.fraction          THEN nm.ne_le
            ELSE coalesce(na.ne_le, nm.ne_le) END AS ne_le,
       coalesce(dc.du, dd.du, DATE '1815-01-01')  AS debut,
       CASE WHEN dc.du IS NOT NULL THEN 'canton dans c15'
            WHEN dd.du IS NOT NULL THEN 'département dans c15'
            ELSE '1815 par défaut' END            AS debut_lu
  FROM a70
  LEFT JOIN ne_anr  na ON na.atom_id = a70.atom_id
  LEFT JOIN ne_mere nm ON nm.cassini = a70.cassini
  LEFT JOIN ne_n    nn ON nn.atom_id = a70.atom_id
  LEFT JOIN debut_canton dc ON dc.dep = a70.dep AND dc.canton = a70.canton
  LEFT JOIN debut_dep    dd ON dd.dep = a70.dep;
CREATE INDEX ON t107_atome (atom_id);
CREATE INDEX ON t107_atome (dep, canton);
ANALYZE t107_atome;

\echo ''
\echo '=== 1. Les atomes de 1870, par département ==='
SELECT dep, count(*) AS atomes, count(DISTINCT canton_id) AS cantons,
       count(*) FILTER (WHERE ne_le IS NULL)                       AS sans_naissance,
       count(*) FILTER (WHERE ne_le >= :'d70'::date)              AS nes_en_1870_ou_apres,
       min(debut) AS debut_min, max(debut) AS debut_max,
       string_agg(DISTINCT debut_lu, ', ')                         AS debut_lu
  FROM t107_atome GROUP BY dep ORDER BY dep;
-- debut_max > debut_min : des cantons commencent plus tard (Savoie, Nice,
-- Grasse 1863, Montbéliard 1820). « 1815 par défaut » : tout
-- département que c15 ne connaît pas — à regarder.

\echo ''
\echo '=== 1 bis. Cantons de 1870 que c15 ne nomme pas, dans un département qu''il connaît ==='
SELECT dep, canton, count(*) AS atomes, min(debut) AS debut
  FROM t107_atome WHERE debut_lu = 'département dans c15'
 GROUP BY 1, 2 ORDER BY 1, 2;
-- Attendu : aucune ligne, ou des cas expliqués (fractions sans circo).

-- ---------------------------------------------------------------------------
-- 2. Les règles retrouvent-elles leurs cantons ?
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t107_nom_absent;
CREATE TEMP TABLE t107_nom_absent AS
SELECT 'suit' AS table_, s.dep, s.canton AS nom
  FROM t107_suit s
 WHERE NOT EXISTS (SELECT 1 FROM t107_atome a WHERE a.dep = s.dep AND a.canton = s.canton)
UNION ALL
SELECT 'suit (mère)', s.dep, m
  FROM t107_suit s CROSS JOIN LATERAL unnest(s.meres) m
 WHERE NOT EXISTS (SELECT 1 FROM t107_atome a WHERE a.dep = s.dep AND a.canton = m)
UNION ALL
SELECT 'avant', v.dep, c
  FROM t107_avant v CROSS JOIN LATERAL unnest(v.cantons) c
 WHERE NOT EXISTS (SELECT 1 FROM t107_atome a WHERE a.dep = v.dep AND a.canton = c)
UNION ALL
SELECT 'deux règles', s.dep, s.canton
  FROM t107_suit s JOIN t107_avant v ON v.dep = s.dep AND s.canton = ANY (v.cantons)
UNION ALL
SELECT 'mère sous règle', s.dep, m
  FROM t107_suit s CROSS JOIN LATERAL unnest(s.meres) m
 WHERE EXISTS (SELECT 1 FROM t107_suit s2 WHERE s2.dep = s.dep AND s2.canton = m)
    OR EXISTS (SELECT 1 FROM t107_avant v WHERE v.dep = s.dep AND m = ANY (v.cantons))
UNION ALL
-- le CSV des communes : commune absente, ou pas dans son canton de 1870
SELECT 'ancien (commune)', x.dep, x.commune || ' (' || x.cassini || ' -> '
       || x.canton_apres || ')'
  FROM t107_ancien x
 WHERE NOT EXISTS (SELECT 1 FROM t107_atome a
                    WHERE a.dep = x.dep AND a.cassini = x.cassini
                      AND a.canton = x.canton_apres)
UNION ALL
SELECT 'ancien (canton avant)', x.dep, x.canton_avant
  FROM t107_ancien x
 WHERE NOT EXISTS (SELECT 1 FROM t107_atome a
                    WHERE a.dep = x.dep AND a.canton = x.canton_avant)
UNION ALL
SELECT 'ancien et suit', x.dep, x.canton_apres
  FROM t107_ancien x
 WHERE EXISTS (SELECT 1 FROM t107_suit s
                WHERE s.dep = x.dep AND s.canton IN (x.canton_apres, x.canton_avant))
    OR EXISTS (SELECT 1 FROM t107_avant v
                WHERE v.dep = x.dep
                  AND (x.canton_apres = ANY (v.cantons)
                       OR x.canton_avant = ANY (v.cantons)));

\echo ''
\echo '=== 2. Garde-fou : noms des règles introuvables ou règles qui se croisent ==='
SELECT * FROM t107_nom_absent ORDER BY 2, 1, 3;
-- Attendu : aucune ligne. Le plus souvent une graphie : comparer à `unit.nom`.

-- ---------------------------------------------------------------------------
-- 3. Les règles, atome par atome
-- ---------------------------------------------------------------------------
-- La géométrie de 1870 des atomes des départements où l'on doit choisir.
DROP TABLE IF EXISTS t107_geom;
CREATE TEMP TABLE t107_geom AS
SELECT a.atom_id, a.dep, a.canton,
       coalesce((SELECT g.geom FROM atom_geom_anr g
                  WHERE g.atom_id = a.atom_id AND g.periode @> :'d70'::date
                  LIMIT 1),
                (SELECT ag.geom FROM atom_geom ag WHERE ag.atom_id = a.atom_id)) AS geom
  FROM t107_atome a
 WHERE a.dep IN (SELECT dep FROM t107_suit
                  WHERE meres IS NULL OR cardinality(meres) > 1);
CREATE INDEX ON t107_geom USING gist (geom);

DROP TABLE IF EXISTS t107_regle_atome;
CREATE TEMP TABLE t107_regle_atome (
    atom_id text PRIMARY KEY, cible text NOT NULL, jusqu date NOT NULL,
    regle text NOT NULL, detail text);

-- « suit », une seule mère.
INSERT INTO t107_regle_atome
SELECT a.atom_id, m.canton_id, make_date(s.jusqu, 1, 1),
       'suit', s.canton || ' -> ' || s.meres[1]
  FROM t107_atome a
  JOIN t107_suit s ON s.dep = a.dep AND s.canton = a.canton
  JOIN LATERAL (SELECT DISTINCT b.canton_id FROM t107_atome b
                 WHERE b.dep = s.dep AND b.canton = s.meres[1]) m ON true
 WHERE cardinality(s.meres) = 1;

-- « suit », plusieurs mères ou aucune : le candidat le plus proche.
INSERT INTO t107_regle_atome
SELECT DISTINCT ON (e.atom_id)
       e.atom_id, c.canton_id, make_date(s.jusqu, 1, 1), 'suit (au plus proche)',
       s.canton || ' -> ' || c.canton || ' (' || round(c.d) || ' m, frontière '
       || round(c.f) || ' m)'
  FROM t107_geom e
  JOIN t107_suit s ON s.dep = e.dep AND s.canton = e.canton
                  AND (s.meres IS NULL OR cardinality(s.meres) > 1)
  JOIN LATERAL (
        SELECT b.canton_id, b.canton,
               min(ST_Distance(e.geom, gb.geom)) AS d,
               sum(CASE WHEN ST_Intersects(e.geom, gb.geom)
                        THEN ST_Length(ST_Intersection(ST_Boundary(e.geom),
                                                       ST_Boundary(gb.geom)))
                        ELSE 0 END) AS f
          FROM t107_geom gb
          JOIN t107_atome b ON b.atom_id = gb.atom_id
         WHERE gb.dep = e.dep AND gb.canton <> e.canton
           AND (s.meres IS NULL OR gb.canton = ANY (s.meres))
           AND NOT EXISTS (SELECT 1 FROM t107_suit s2
                            WHERE s2.dep = gb.dep AND s2.canton = gb.canton)
           AND ST_DWithin(e.geom, gb.geom, 30000)
         GROUP BY 1, 2) c ON true
 WHERE e.geom IS NOT NULL
 ORDER BY e.atom_id, c.d, c.f DESC;

-- « avant ».
INSERT INTO t107_regle_atome
SELECT a.atom_id, v.unit_id, make_date(v.jusqu, 1, 1), 'avant', v.nom
  FROM t107_atome a
  JOIN t107_avant v ON v.dep = a.dep AND a.canton = ANY (v.cantons);

-- « ancien canton » : le CSV, commune par commune, à la date de l'acte.
-- Tous les atomes de la commune (fractions comprises) suivent sa ligne.
INSERT INTO t107_regle_atome
SELECT a.atom_id, m.canton_id, x.date_acte, 'ancien canton',
       x.commune || ' : ' || x.canton_avant || ' -> ' || x.canton_apres
       || ' (' || x.acte || ')'
  FROM t107_atome a
  JOIN t107_ancien x ON x.dep = a.dep AND x.cassini = a.cassini
                    AND x.canton_apres = a.canton
  JOIN LATERAL (SELECT DISTINCT b.canton_id FROM t107_atome b
                 WHERE b.dep = x.dep AND b.canton = x.canton_avant) m ON true
 WHERE NOT EXISTS (SELECT 1 FROM t107_regle_atome r WHERE r.atom_id = a.atom_id);

\echo ''
\echo '=== 3. Les règles, appliquées ==='
SELECT a.dep, a.canton, r.regle, r.jusqu,
       string_agg(DISTINCT r.detail, ' ; ') AS vers, count(*) AS atomes
  FROM t107_regle_atome r JOIN t107_atome a USING (atom_id)
 GROUP BY 1, 2, 3, 4 ORDER BY 1, 2;

\echo ''
\echo '=== 3 bis. Atomes d''un canton « suit » restés sans mère (pas de géométrie) ==='
SELECT a.dep, a.canton, a.atom_id
  FROM t107_atome a JOIN t107_suit s ON s.dep = a.dep AND s.canton = a.canton
 WHERE NOT EXISTS (SELECT 1 FROM t107_regle_atome r WHERE r.atom_id = a.atom_id);
-- Attendu : aucune ligne. Sinon l'atome resterait dans son canton de 1870
-- dès 1815 — le refus est dans la pose.

\echo ''
\echo '=== 3 ter. Le CSV des communes : chaque ligne et sa règle ==='
SELECT x.dep, x.commune, x.canton_avant, x.canton_apres, x.date_acte,
       count(r.atom_id) AS atomes, string_agg(DISTINCT r.regle, ', ') AS regle
  FROM t107_ancien x
  LEFT JOIN t107_atome a ON a.dep = x.dep AND a.cassini = x.cassini
                        AND a.canton = x.canton_apres
  LEFT JOIN t107_regle_atome r ON r.atom_id = a.atom_id
 GROUP BY 1, 2, 3, 4, 5 ORDER BY 1, 4, 3, 2;
-- Attendu : atomes >= 1 et regle = « ancien canton » sur chaque ligne.
-- Villars (01) : 9 communes, aucun atome de Villars hors du CSV (ci-dessous).
DROP TABLE IF EXISTS t107_ancien_orphelin;
CREATE TEMP TABLE t107_ancien_orphelin AS
SELECT a.dep, a.canton, a.atom_id, a.cassini
  FROM t107_atome a
 WHERE EXISTS (SELECT 1 FROM t107_ancien x
                WHERE x.dep = a.dep AND x.canton_apres = a.canton
                  AND x.cree = 'oui')
   AND NOT EXISTS (SELECT 1 FROM t107_regle_atome r WHERE r.atom_id = a.atom_id);
SELECT * FROM t107_ancien_orphelin ORDER BY 1, 2, 3;
-- Attendu : aucune ligne. Un atome d'un canton CRÉÉ (cree = oui) sans ligne
-- dans le CSV serait posé dans ce canton dès 1815.

-- ---------------------------------------------------------------------------
-- 4. Les périodes, et ce qui existe déjà
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t107_pose;
CREATE TEMP TABLE t107_pose (
    id serial PRIMARY KEY, dep text, atom_id text, unit_id text,
    valid_from date, valid_to date, quoi text, rogne boolean DEFAULT false);

INSERT INTO t107_pose (dep, atom_id, unit_id, valid_from, valid_to, quoi)
SELECT a.dep, a.atom_id, r.cible, greatest(a.debut, a.ne_le),
       least(r.jusqu, :'d70'::date), r.regle
  FROM t107_atome a JOIN t107_regle_atome r USING (atom_id)
 WHERE a.ne_le IS NOT NULL
UNION ALL
SELECT a.dep, a.atom_id, a.canton_id,
       greatest(a.debut, a.ne_le, coalesce(r.jusqu, a.debut)),
       :'d70'::date, 'canton de 1870'
  FROM t107_atome a LEFT JOIN t107_regle_atome r USING (atom_id)
 WHERE a.ne_le IS NOT NULL;
DELETE FROM t107_pose WHERE valid_from >= valid_to;

-- Rogner sur les rattachements cantonaux qui existent déjà (hors trace).
WITH x AS (
    SELECT p.id, min(lower(m.periode)) AS premier
      FROM t107_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM canton_1815_trace t
                        WHERE t.quoi = 'membership'
                          AND t.cle = m.membership_id::text)
     GROUP BY p.id
)
UPDATE t107_pose p SET valid_to = least(p.valid_to, x.premier), rogne = true
  FROM x WHERE x.id = p.id;

\echo ''
\echo '=== 4. Rogné sur l''existant, par département ==='
SELECT dep, count(*) FILTER (WHERE valid_from <  valid_to) AS raccourcis,
            count(*) FILTER (WHERE valid_from >= valid_to) AS supprimes
  FROM t107_pose WHERE rogne GROUP BY dep ORDER BY dep;
-- Attendu : peu de lignes. Un département entier en « supprimés » a déjà ses
-- cantons d'avant 1870 par un autre fichier : l'ajouter à t107_exclu.
DELETE FROM t107_pose WHERE valid_from >= valid_to;

\echo ''
\echo '=== 5. Ce qui sera posé ==='
SELECT quoi, count(DISTINCT dep) AS deps, count(DISTINCT unit_id) AS unites,
       count(*) AS rattachements, min(valid_from) AS du, max(valid_to) AS au
  FROM t107_pose GROUP BY quoi ORDER BY quoi;

-- Les versions de nom : du premier rattachement à 1870, coupées par t107_nom.
DROP TABLE IF EXISTS t107_version;
CREATE TEMP TABLE t107_version AS
WITH vie AS (
    SELECT unit_id, min(valid_from) AS du, max(valid_to) AS au
      FROM t107_pose GROUP BY unit_id
), nom70 AS (
    SELECT v.unit_id, coalesce(uv.nom, u.nom) AS nom, u.dep::text AS dep,
           pg_temp.repare(u.nom) AS canton
      FROM vie v JOIN unit u ON u.unit_id = v.unit_id
      LEFT JOIN unit_version uv ON uv.unit_id = v.unit_id
                               AND uv.periode @> :'d70'::date
     -- au rejeu, les unités nouvelles existent déjà : elles ont leur branche
     WHERE v.unit_id NOT IN (SELECT unit_id FROM t107_avant)
)
-- les unités de 1870 : nom de l'atlas avant la date, nom de 1870 après
SELECT v.unit_id, n.ancien AS nom, v.du AS valid_from,
       least(make_date(n.jusqu, 1, 1), v.au) AS valid_to
  FROM vie v JOIN nom70 c ON c.unit_id = v.unit_id
  JOIN t107_nom n ON n.dep = c.dep AND n.canton = c.canton
UNION ALL
SELECT v.unit_id, c.nom,
       greatest(v.du, coalesce((SELECT make_date(n.jusqu, 1, 1) FROM t107_nom n
                                 WHERE n.dep = c.dep AND n.canton = c.canton),
                               v.du)),
       v.au
  FROM vie v JOIN nom70 c ON c.unit_id = v.unit_id
UNION ALL
-- les unités nouvelles
SELECT a.unit_id, a.nom, v.du, v.au
  FROM vie v JOIN t107_avant a ON a.unit_id = v.unit_id;
DELETE FROM t107_version WHERE valid_from >= valid_to;

-- Ne pas poser une version qui chevauche une version existante (hors trace).
ALTER TABLE t107_version ADD COLUMN chevauche boolean;
UPDATE t107_version t SET chevauche = EXISTS (
    SELECT 1 FROM unit_version uv
     WHERE uv.unit_id = t.unit_id
       AND uv.periode && daterange(t.valid_from, t.valid_to, '[)')
       AND NOT EXISTS (SELECT 1 FROM canton_1815_trace x
                        WHERE x.quoi = 'unit_version'
                          AND x.cle = uv.unit_version_id::text));

\echo ''
\echo '=== 6. Les noms d''avant 1870 ==='
SELECT count(*) FILTER (WHERE NOT chevauche) AS versions_posees,
       count(*) FILTER (WHERE chevauche)     AS versions_ecartees
  FROM t107_version;
SELECT t.unit_id, t.nom, t.valid_from, t.valid_to, t.chevauche
  FROM t107_version t
 WHERE t.chevauche OR t.unit_id LIKE 'C%'
    OR EXISTS (SELECT 1 FROM t107_nom n WHERE n.ancien = t.nom)
 ORDER BY 1, 3;
-- « chevauche » : l'unité a déjà un nom daté sur cette période ; il est
-- gardé, et la carte s'en servira.

\if :{?appliquer}

-- Retirer la trace avant de juger — la leçon de `55`.
DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
DELETE FROM unit u
 WHERE EXISTS (SELECT 1 FROM canton_1815_trace t
                WHERE t.quoi = 'unit' AND t.cle = u.unit_id);
TRUNCATE canton_1815_trace;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t107_nom_absent;
    IF n > 0 THEN
        RAISE EXCEPTION '% nom(s) de règle introuvable(s) ou règles croisées. '
            'Voir la recette 2.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t107_atome a JOIN t107_suit s ON s.dep = a.dep AND s.canton = a.canton
     WHERE NOT EXISTS (SELECT 1 FROM t107_regle_atome r WHERE r.atom_id = a.atom_id);
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) d''un canton « suit » sans mère. Recette 3 bis.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t107_ancien x
     WHERE NOT EXISTS (SELECT 1 FROM t107_atome a
                         JOIN t107_regle_atome r USING (atom_id)
                        WHERE a.dep = x.dep AND a.cassini = x.cassini
                          AND r.regle = 'ancien canton');
    IF n > 0 THEN
        RAISE EXCEPTION '% ligne(s) du CSV des communes sans règle posée. '
            'Recettes 2 et 3 ter.', n;
    END IF;

    SELECT count(*) INTO n FROM t107_ancien_orphelin;
    IF n > 0 THEN
        RAISE EXCEPTION '% atome(s) d''un canton créé par le CSV sans ligne '
            'dans le CSV. Recette 3 ter.', n;
    END IF;

    SELECT count(*) INTO n FROM t107_atome WHERE ne_le IS NULL;
    IF n > 0.02 * (SELECT count(*) FROM t107_atome) THEN
        RAISE EXCEPTION '% atome(s) sans naissance, plus de 2 %%. Recette 1.', n;
    ELSIF n > 0 THEN
        RAISE NOTICE '% atome(s) sans naissance connue : non posés (recette 1).', n;
    END IF;

    SELECT count(*) INTO n
      FROM (SELECT DISTINCT unit_id FROM t107_avant) d
      JOIN unit u ON u.unit_id = d.unit_id;
    IF n > 0 THEN
        RAISE EXCEPTION '% unité(s) nouvelle(s) existent déjà hors trace.', n;
    END IF;

    SELECT count(*) INTO n
      FROM t107_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION '% chevauchement(s) après rognage — ne devrait pas arriver.', n;
    END IF;
END $$;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis,
                      nom, provisoire)
    SELECT DISTINCT a.unit_id, 'canton', a.dep, a.unit_id,
           NULL::text, NULL::smallint, a.nom, true
      FROM t107_avant a
     WHERE EXISTS (SELECT 1 FROM t107_pose p WHERE p.unit_id = a.unit_id)
    RETURNING unit_id
)
INSERT INTO canton_1815_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, valid_from, valid_to FROM t107_version
     WHERE NOT chevauche
    RETURNING unit_version_id
)
INSERT INTO canton_1815_trace (quoi, cle)
SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM t107_pose
    RETURNING membership_id
)
INSERT INTO canton_1815_trace (quoi, cle)
SELECT 'membership', membership_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 7. Pose ==='
SELECT quoi, count(*) FROM canton_1815_trace GROUP BY quoi ORDER BY quoi;

\echo ''
\echo '=== 8. Cantons et circos, date par date : départements où ils ne couvrent pas les mêmes atomes ==='
WITH d(d) AS (VALUES ('1817-06-01'::date), ('1825-06-01'), ('1840-06-01'),
                     ('1850-06-01'), ('1855-06-01'), ('1860-06-01'),
                     ('1866-06-01'), ('1869-06-01')),
c AS (
    SELECT d.d, u.dep::text AS dep, m.niveau, count(DISTINCT m.atom_id) AS n
      FROM d JOIN membership m ON m.periode @> d.d
      JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
     GROUP BY 1, 2, 3
)
SELECT d, dep,
       coalesce(max(n) FILTER (WHERE niveau = 'canton'), 0) AS atomes_canton,
       coalesce(max(n) FILTER (WHERE niveau = 'circo'), 0)  AS atomes_circo
  FROM c GROUP BY 1, 2
HAVING coalesce(max(n) FILTER (WHERE niveau = 'canton'), 0)
    <> coalesce(max(n) FILTER (WHERE niveau = 'circo'), 0)
 ORDER BY 2, 1;
-- Attendu : la Seine (circos sans cantons),
-- les départements rognés en recette 4, Grasse avant 1863 (ni l'un ni
-- l'autre) — et rien d'autre. Un écart ailleurs = un atome que 106 a posé et
-- pas 107, ou l'inverse : le chercher.

\echo ''
\echo '=== 9. Aucun atome dans deux cantons à la même date ==='
SELECT count(*) AS atomes_a_double
  FROM (SELECT atom_id, periode FROM membership WHERE niveau = 'canton'
         GROUP BY 1, 2 HAVING count(DISTINCT unit_id) > 1) x;
-- Attendu : 0 (la contrainte EXCLUDE l'interdit déjà).

\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 107
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 165 — ancien 165_montlucon_avant_1858.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e165
-- ============================================================================
-- histgis — avant_1945.sql § 165 : Montluçon entière avant la loi du
--           17 mars 1858 (a_inscrire n° 152, reste)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=165 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=165 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=165 -f sql/avant_1945.sql
--
-- La loi du 17 mars 1858 (Bulletin des lois, XIe série, B. n° 586, p. 394-395)
-- coupe le canton de Montluçon en deux, la ville par le Cher. Avant, la ville
-- n'est pas partagée. La base y mettait pourtant ses deux fractions
-- `23649#0320` et `#0321` dès 1815, toutes deux dans `C03-Montluçon` et dans les
-- mêmes circonscriptions : le tableau de suivi des villes (`tableau_villes.py`)
-- comptait donc 1815-1858 comme une période de partage non couverte par une
-- ligne. `144` a ramené la fin du canton unique au 1858-03-17 et laissé ce
-- point de côté.
--
-- Ici, avant le 1858-03-17, l'atome entier `23649` remplace les deux fractions,
-- au canton comme aux circonscriptions (même règle que Brive et Valence dans
-- `124`, Cholet dans `144`) :
--   retiré  toutes les périodes des deux fractions qui commencent avant le
--           1858-03-17 (2 de canton, 12 de circonscription) ;
--   posé    23649 aux mêmes unités, bornées au 1858-03-17 ; les fractions
--           gardent 03-03@1857 du 1858-03-17 au 1863-01-01.
--
-- Réversible : `p165_trace`. Rejouable. Après `164`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p165_trace (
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
DELETE FROM membership m USING p165_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p165_trace WHERE quoi = 'ancien';
TRUNCATE p165_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p165_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ce qui est retiré : les périodes des deux fractions commencées avant la loi
DROP TABLE IF EXISTS t165_retire;
CREATE TEMP TABLE t165_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id IN ('23649#0320', '23649#0321')
  AND  m.niveau IN ('canton', 'circo')
  AND  m.valid_from < DATE '1858-03-17';

-- ce qui est posé : l'atome entier jusqu'à la loi (une ligne par unité, les
-- deux fractions ayant les mêmes) ; les fractions pour le reste de la période
DROP TABLE IF EXISTS t165_pose;
CREATE TEMP TABLE t165_pose AS
SELECT DISTINCT '23649'::text AS atom_id, unit_id, niveau,
       valid_from AS du, least(valid_to, DATE '1858-03-17') AS au
FROM   t165_retire
UNION ALL
SELECT atom_id, unit_id, niveau, DATE '1858-03-17', valid_to
FROM   t165_retire
WHERE  valid_to > DATE '1858-03-17';

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p165_trace) THEN
        IF (SELECT count(*) FROM t165_retire) <> 14 THEN
            RAISE EXCEPTION 'ATTENDU : 14 périodes des fractions avant 1858 (2 canton, 12 circo), trouvé %',
                (SELECT count(*) FROM t165_retire);
        END IF;
        -- les deux fractions doivent avoir exactement les mêmes unités aux mêmes dates
        SELECT count(*) INTO n FROM (
            SELECT unit_id, niveau, valid_from, valid_to FROM t165_retire WHERE atom_id = '23649#0320'
            EXCEPT
            SELECT unit_id, niveau, valid_from, valid_to FROM t165_retire WHERE atom_id = '23649#0321') x;
        IF n > 0 THEN RAISE EXCEPTION 'LES DEUX FRACTIONS DIFFÈRENT AVANT 1858 : % périodes', n; END IF;
        IF (SELECT count(*) FROM t165_pose WHERE atom_id = '23649') <> 7 THEN
            RAISE EXCEPTION 'ATTENDU : 7 périodes de l''atome entier, trouvé %',
                (SELECT count(*) FROM t165_pose WHERE atom_id = '23649');
        END IF;
        -- l'atome entier doit être libre sur ce qu'on lui pose
        SELECT count(*) INTO n FROM t165_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau
           AND m.periode && daterange(p.du, p.au)
           AND m.membership_id NOT IN (SELECT membership_id FROM t165_retire);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées', n; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au FROM t165_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au FROM t165_pose
ORDER BY 1 DESC, 4, 2, 5;

\if :{?appliquer}
INSERT INTO p165_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t165_retire;
DELETE FROM membership m USING t165_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t165_pose
    RETURNING membership_id)
INSERT INTO p165_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p165_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Montluçon aux jalons (attendu : entier jusqu''en 1858, fractions ensuite, jamais les deux)'
SELECT d.jour, m.atom_id, m.niveau, m.unit_id
FROM   (VALUES (DATE '1816-01-01'), (DATE '1857-06-01'), (DATE '1858-06-01'), (DATE '1865-01-01')) d(jour)
JOIN   membership m ON m.atom_id LIKE '23649%' AND m.niveau IN ('canton', 'circo') AND m.periode @> d.jour
ORDER  BY 1, 3, 2;
\echo '=== Recette : atome entier et fractions en même temps (attendu : aucune ligne)'
SELECT e.niveau, e.unit_id, e.periode, f.atom_id, f.periode
FROM   membership e
JOIN   membership f ON f.atom_id LIKE '23649#%' AND f.niveau = e.niveau AND f.periode && e.periode
WHERE  e.atom_id = '23649';

\endif
-- fin du § 165
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 168 — ancien 168_aveyron_sebrazac_sebazac_avant_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e168
-- ============================================================================
-- histgis — avant_1945.sql § 168 : deux communes de
--           l'Aveyron que la carte laissait en blanc avant 1870
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=168 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=168 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=168 -f sql/avant_1945.sql
--
-- Signalé par Adrien le 6 décembre 2026 (« Sébrazac ne s'affiche pas »).
--
-- SÉBRAZAC (12265). Deux atomes : 39194 (Vérières, canton d'Estaing de 1870 à
-- 1882, sans polygone ANR) et 35797 (Sébrazac, dès 1882 ; ANR le dessine de
-- 1790 à 2020). `107` ne remonte que les atomes vivants en 1870 et dont il
-- connaît la naissance ANR : 39194 n'en a pas, 35797 n'est pas vivant en 1870.
-- Personne ne portait donc la commune de 1815 à 1869 ; son polygone entrait au
-- treillis de `84` comme MUET, et sa place restait blanche (25,2 km²).
--   35797 reçoit le canton d'Estaing (1213) de 1815 à 1870, et la chaîne de
--   circonscriptions d'un autre atome du canton (10458), période par période.
--
-- SÉBAZAC-CONCOURÈS (12264). ANR dessine Sébazac (atome 10075) ET Concourès
-- (35792) de 1790 à 1820, réunies en 1820 avec Gajac et Onet-l'Église. La base
-- portait Concourès seule (Bozouls, collège de Rodez) jusqu'en 1820 et Sébazac
-- seulement après : Sébazac était muet de 1815 à 1819 (8,6 km²).
--   10075 reçoit, de 1815 à 1820, le canton et la circonscription de 35792.
--
-- Mesuré avant (`diag` du 6 décembre 2026) : ce sont les deux seuls muets
-- d'avant 1870 hors des cas connus et voulus (Montbéliard avant 1820,
-- arrondissement de Briey mosellan, est lyonnais isérois avant 1852, Savoie et
-- Nice avant 1860 ; L'Aubépin, La Salvetat-Belmontet et Roches-Prémarie-Andillé
-- sont dans la liste de `ETAT.md` § 2.1).
--
-- Réversible : `p168_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p168_trace (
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
DELETE FROM membership m USING p168_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p168_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p168_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t168_voulu;
CREATE TEMP TABLE t168_voulu (atom_id text, unit_id text, niveau text, du date, au date, motif text);

-- Sébrazac : le canton d'Estaing, et la chaîne de circonscriptions d'un
-- autre atome du canton qui couvre 1815-1870 d'un tenant (le plus petit
-- atom_id ; un atome du canton n'entre qu'en 1853, il est écarté).
INSERT INTO t168_voulu VALUES
('35797', '1213', 'canton', '1815-01-01', '1870-01-01', 'Sébrazac, canton d''Estaing avant 1870');
INSERT INTO t168_voulu
SELECT '35797', c.unit_id, 'circo', c.valid_from, c.valid_to,
       'Sébrazac, circonscription du canton d''Estaing (comme ' || c.atom_id || ')'
FROM   membership c
WHERE  c.niveau = 'circo' AND c.valid_to <= DATE '1870-01-01'
  AND  c.atom_id = (
         SELECT k.atom_id FROM membership k
         WHERE  k.niveau = 'canton' AND k.unit_id = '1213'
           AND  k.periode @> daterange('1815-01-01', '1870-01-01') AND k.atom_id <> '35797'
           AND  (SELECT range_agg(c2.periode) * datemultirange(daterange('1815-01-01', '1870-01-01'))
                 FROM membership c2 WHERE c2.atom_id = k.atom_id AND c2.niveau = 'circo')
                = datemultirange(daterange('1815-01-01', '1870-01-01'))
         ORDER  BY k.atom_id LIMIT 1);

-- Sébazac et Concourès avant la réunion de 1820 : chacune reçoit ce que
-- porte l'autre (19 décembre 2026). La base de travail donnait canton et
-- circonscription à Concourès (35792) seule ; après un rebuild, `106` met la
-- circonscription de 1815 sur Sébazac (10075, l'atome de 1870) et laisse
-- Concourès sans : la chaîne s'arrêtait ici (« 9 lignes voulues, trouvé 8 »).
-- Les deux communes sont dans le même canton et le même collège : chacune
-- comble ses trous sur l'autre, et le garde-fou vérifie le résultat.
INSERT INTO t168_voulu
SELECT d.vers, m.unit_id, m.niveau, greatest(m.valid_from, DATE '1815-01-01'),
       least(m.valid_to, DATE '1820-01-01'),
       d.motif
FROM   (VALUES ('35792', '10075', 'Sébazac, comme Concourès avant la réunion de 1820'),
               ('10075', '35792', 'Concourès, comme Sébazac avant la réunion de 1820')) d(de, vers, motif)
JOIN   membership m ON m.atom_id = d.de AND m.valid_from < DATE '1820-01-01'
                   AND m.valid_to > DATE '1815-01-01';

-- on ne pose que dans les trous
DROP TABLE IF EXISTS t168_pose;
CREATE TEMP TABLE t168_pose AS
SELECT v.atom_id, v.unit_id, v.niveau, v.motif, r AS periode
FROM   t168_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = v.niveau),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(v.unit_id) INTO n, ex FROM t168_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = v.unit_id AND u.niveau = v.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p168_trace) THEN
        -- Sébrazac : 1 canton + 6 circonscriptions (1815, 1820, 1831, 1848,
        -- 1852, 1869).
        IF (SELECT count(*) FROM t168_voulu WHERE atom_id = '35797') <> 7 THEN
            RAISE EXCEPTION 'ATTENDU : 7 lignes voulues pour Sébrazac, trouvé %',
                (SELECT count(*) FROM t168_voulu WHERE atom_id = '35797');
        END IF;
        -- Sébazac et Concourès : après la pose, chacune a un canton et une
        -- circonscription sur tout 1815-1820, et une seule unité par niveau.
        SELECT count(*) INTO n FROM (VALUES ('10075'), ('35792')) a(atom_id)
             CROSS JOIN (VALUES ('canton'), ('circo')) v(niveau)
         WHERE coalesce((SELECT range_agg(m.periode) FROM membership m
                          WHERE m.atom_id = a.atom_id AND m.niveau = v.niveau), '{}'::datemultirange)
               + coalesce((SELECT range_agg(p.periode) FROM t168_pose p
                            WHERE p.atom_id = a.atom_id AND p.niveau = v.niveau), '{}'::datemultirange)
               @> daterange('1815-01-01', '1820-01-01') IS NOT TRUE
            OR (SELECT count(DISTINCT x.unit_id) FROM t168_voulu x
                 WHERE x.atom_id = a.atom_id AND x.niveau = v.niveau) > 1;
        IF n > 0 THEN
            RAISE EXCEPTION 'SÉBAZAC / CONCOURÈS : % couple(s) atome-niveau mal couverts en 1815-1820', n;
        END IF;
        -- les circonscriptions de Sébrazac doivent se suivre sans trou ni chevauchement
        IF (SELECT range_agg(daterange(du, au)) FROM t168_voulu
             WHERE atom_id = '35797' AND niveau = 'circo')
           <> datemultirange(daterange('1815-01-01', '1870-01-01'))
           OR (SELECT sum(au - du) FROM t168_voulu WHERE atom_id = '35797' AND niveau = 'circo')
           <> DATE '1870-01-01' - DATE '1815-01-01' THEN
            RAISE EXCEPTION 'SÉBRAZAC : les circonscriptions ne couvrent pas 1815-1870 d''un tenant';
        END IF;
        -- Un trou ne se comble que dans la même unité : une ligne voulue que la
        -- base couvre, même en partie, dans une AUTRE unité est refusée.
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t168_voulu v
          JOIN membership m ON m.atom_id = v.atom_id AND m.niveau = v.niveau
                           AND m.periode && daterange(v.du, v.au) AND m.unit_id <> v.unit_id;
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au, motif
FROM   t168_pose WHERE NOT isempty(periode) ORDER BY 1, 2, 4;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t168_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p168_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p168_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : canton et circonscription aux jalons (attendu : lignes pleines avant 1870 ; 35797 vide en 1875, 39194 le porte)'
SELECT a.atom_id, d.jour,
       (SELECT unit_id FROM membership WHERE atom_id = a.atom_id AND niveau = 'canton' AND periode @> d.jour) AS canton,
       (SELECT unit_id FROM membership WHERE atom_id = a.atom_id AND niveau = 'circo'  AND periode @> d.jour) AS circo
FROM   (VALUES ('35797'), ('10075')) a(atom_id),
       (VALUES (DATE '1816-01-01'), (DATE '1825-01-01'), (DATE '1840-01-01'), (DATE '1850-01-01'),
               (DATE '1860-01-01'), (DATE '1869-06-01'), (DATE '1875-01-01')) d(jour)
ORDER  BY 1, 2;

\endif
-- fin du § 168
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 192 — ancien 192_saujon_marennes_1815.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e192
-- ============================================================================
-- histgis — avant_1945.sql § 192 : le canton de Saujon dans le collège
--           (arrondissement électoral) de Marennes de 1815 à 1820
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=192 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=192 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=192 -f sql/avant_1945.sql
--
-- Signalé par Adrien le 13 décembre 2026 : « Saujon n'est pas dans la bonne
-- circonscription en 1815, il devrait être dans celle de Marennes. »
--
-- POURQUOI. La règle 1815-1820 du 17 (`circo/regles_1815_1870.py`) reprenait
-- les circonscriptions de 1876 en fusionnant Saintes-1 et Saintes-2 : Saujon,
-- saintais en 1876, suivait donc Saintes. Elle porte maintenant
-- `"deplacer": [(["Saujon"], "Marennes")]`, et `composition_1815_1870.csv` la
-- ligne `1815,1820,…,Marennes,Saujon`.
--
-- POURQUOI PAS `106`. Rejouer `106` sur le 17 efface et recrée toutes ses
-- appartenances de 1815-1870 ; `117` en a retouché depuis (Rochefort avant
-- 1852, La Rochelle sur l'atome de Laleu). Ce fichier change donc l'unité des
-- quatorze rattachements, sur place.
--
-- Réversible : `p192_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p192_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien
  FROM p192_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p192_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p192_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les atomes du canton de Saujon (1736) au milieu de la période, rangés dans
-- le collège de Saintes à partir du 1er janvier 1815.
DROP TABLE IF EXISTS t192_pose;
CREATE TEMP TABLE t192_pose AS
SELECT m.membership_id, m.atom_id,
       '17-Saintes@1815'::text AS ancien, '17-Marennes@1815'::text AS nouveau
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
WHERE  m.niveau = 'circo' AND m.unit_id = '17-Saintes@1815'
  AND  m.valid_from = DATE '1815-01-01';

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '17-Marennes@1815' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ ABSENTE : 17-Marennes@1815';
    END IF;
    -- aucun atome du canton ne doit rester ailleurs que dans Saintes ou Marennes
    SELECT count(*) INTO n
    FROM   membership m
    JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                       AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
    WHERE  m.niveau = 'circo' AND m.periode @> DATE '1817-01-01'
      AND  m.unit_id NOT IN ('17-Saintes@1815', '17-Marennes@1815');
    IF n > 0 THEN RAISE EXCEPTION 'SAUJON HORS DE SAINTES ET DE MARENNES : % rattachements', n; END IF;
    -- Quatorze à reclasser sur la base de travail (mesure du 13 décembre 2026).
    -- Après un rebuild, `106` pose le 17 d'après `composition_1815_1870.csv`,
    -- déjà corrigé : les quatorze sont dans Marennes et il n'y a rien à
    -- reclasser (la chaîne s'arrêtait ici, 19 décembre 2026). On compte les
    -- deux.
    IF NOT EXISTS (SELECT 1 FROM p192_trace)
       AND (SELECT count(*) FROM t192_pose)
           + (SELECT count(*) FROM membership m
               JOIN membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                                AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
               WHERE m.niveau = 'circo' AND m.unit_id = '17-Marennes@1815'
                 AND m.valid_from = DATE '1815-01-01') <> 14 THEN
        RAISE EXCEPTION 'ATTENDU : 14 rattachements, à reclasser ou déjà dans Marennes (mesure du 13 décembre 2026), trouvé % à reclasser',
            (SELECT count(*) FROM t192_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT atom_id, ancien, nouveau FROM t192_pose ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t192_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p192_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p192_trace;
\endif

\echo ''
\echo '=== Recette : collèges du canton de Saujon en 1817 (attendu : 17-Marennes@1815, 14)'
SELECT m.unit_id, count(*)
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1736' AND c.periode @> DATE '1817-01-01'
WHERE  m.niveau = 'circo' AND m.periode @> DATE '1817-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 192
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 198 — ancien 198_saint_pierre_marennes_1928.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e198
-- ============================================================================
-- histgis — avant_1945.sql § 198 : le canton de Saint-Pierre
--           (d'Oléron) dans la circonscription de Marennes de 1928 à 1940
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=198 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=198 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=198 -f sql/avant_1945.sql
--
-- Signalé par Adrien le 14 décembre 2026 : « pour les circo 1928-1940 [le
-- découpage] doit correspondre à 1815, le canton de Saint-Pierre va dans la
-- circo de Marennes. »
--
-- CONSTAT (14 décembre 2026). Canton par canton, les six circonscriptions
-- U1701@1928 à U1706@1928 reprennent exactement les collèges de 1815
-- (17-*@1815, Saujon dans Marennes depuis `192`), à UNE exception près : les
-- quatre atomes du canton 1731 (Saint-Pierre) étaient dans U1702@1928 (La
-- Rochelle), alors qu'ils sont dans le collège de Marennes en 1815 et dans
-- U1703@1876 (Marennes) en 1876. Ce fichier les passe dans U1703@1928.
--
-- Atomes : 31135 Saint-Denis-d'Oléron, 31925 Saint-Georges-d'Oléron,
-- 34086 Saint-Pierre-d'Oléron, N17486 La Brée-les-Bains.
--
-- Réversible : `p198_trace` garde l'unité d'avant. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p198_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien
  FROM p198_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p198_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p198_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les atomes du canton de Saint-Pierre (1731) au milieu de la période,
-- rangés dans la circonscription de La Rochelle de 1928.
DROP TABLE IF EXISTS t198_pose;
CREATE TEMP TABLE t198_pose AS
SELECT m.membership_id, m.atom_id,
       'U1702@1928'::text AS ancien, 'U1703@1928'::text AS nouveau
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
WHERE  m.niveau = 'circo' AND m.unit_id = 'U1702@1928'
  AND  m.periode && daterange('1928-01-01', '1941-01-01');

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'U1703@1928' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ ABSENTE : U1703@1928';
    END IF;
    -- aucun atome du canton ne doit être ailleurs que dans La Rochelle ou Marennes
    SELECT count(*) INTO n
    FROM   membership m
    JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                       AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
    WHERE  m.niveau = 'circo' AND m.periode @> DATE '1934-01-01'
      AND  m.unit_id NOT IN ('U1702@1928', 'U1703@1928');
    IF n > 0 THEN RAISE EXCEPTION 'SAINT-PIERRE HORS DE LA ROCHELLE ET DE MARENNES : % rattachements', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM p198_trace) AND (SELECT count(*) FROM t198_pose) <> 4 THEN
        RAISE EXCEPTION 'ATTENDU : 4 rattachements à reclasser (mesure du 14 décembre 2026), trouvé %',
            (SELECT count(*) FROM t198_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT p.atom_id, a.insee_geofla, p.ancien, p.nouveau
FROM   t198_pose p JOIN atom a USING (atom_id) ORDER BY p.atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t198_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p198_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p198_trace;
\endif

\echo ''
\echo '=== Recette : circonscriptions du canton de Saint-Pierre en 1934 (attendu : U1703@1928, 4)'
SELECT m.unit_id, count(*)
FROM   membership m
JOIN   membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                   AND c.unit_id = '1731' AND c.periode @> DATE '1934-01-01'
WHERE  m.niveau = 'circo' AND m.periode @> DATE '1934-01-01'
GROUP  BY 1 ORDER BY 1;

\endif
-- fin du § 198
\endif

-- ═══════════════════════════════════════════════════════════
-- § 233 — Rennes 1928-1940 : Sud-Est dans la 2e, Nord-Ouest dans la 1re
-- ═══════════════════════════════════════════════════════════
\if :_e233
-- ============================================================================
-- histgis — avant_1945.sql § 233 (22 décembre 2026)
--
--   psql -d histgis -v etape=233 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=233 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=233 -f sql/avant_1945.sql
--
-- Signalé par Adrien : « Rennes-Sud-Est dans Rennes 2 en 1928-1940 ».
--
-- LE DÉFAUT. Jusqu'à `villes.sql § 114` (n° 64), la base permutait les cantons
-- Nord-Ouest, Sud-Est et Sud-Ouest pour les communes rurales. `114` a corrigé
-- les cantons, pas les circonscriptions de 1928, posées sur les anciens
-- numéros. `123` n'a rangé que les fractions de la ville. D'où quatre communes
-- de Rennes-Sud-Est dans Rennes-1 et deux de Rennes-Nord-Ouest dans Rennes-2.
--
-- LA SOURCE. `circo/partition_ville.csv` (Adrien) : Nord-Est et Nord-Ouest à
-- la 1re, Sud-Est et Sud-Ouest à la 2e. Même liste de cantons sur Wikipédia
-- (« Première / Deuxième circonscription de Rennes », découpage de 1927).
--
-- Réversible : `p233_trace` garde l'unité d'avant. Rejouable. Après `114` et `123`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p233_trace (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p233_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p233_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t233_pose;
CREATE TEMP TABLE t233_pose AS
SELECT m.membership_id, m.atom_id, c.unit_id AS canton, m.unit_id AS ancien, v.nouveau
FROM   (VALUES ('3529', 'U3504@1876'), ('3530', 'U3504@1876'),
               ('3531', 'U3505@1876'), ('3532', 'U3505@1876')) v(canton, nouveau)
JOIN   membership c ON c.niveau = 'canton' AND c.unit_id = v.canton
                   AND c.periode @> DATE '1934-01-01'
JOIN   membership m ON m.atom_id = c.atom_id AND m.niveau = 'circo'
                   AND m.periode <@ daterange('1928-01-01', '1941-01-01')
WHERE  m.unit_id <> v.nouveau;

\echo '=== Ce qui sera reclassé (attendu : 6 ; 0 à blanc si c''est déjà fait)'
SELECT p.atom_id, a.insee_geofla, p.canton, p.ancien, p.nouveau
FROM   t233_pose p JOIN atom a USING (atom_id) ORDER BY p.canton, p.atom_id;

\if :{?appliquer}
DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t233_pose;
    IF n <> 6 OR EXISTS (SELECT 1 FROM t233_pose
                          WHERE ancien NOT IN ('U3504@1876', 'U3505@1876')) THEN
        RAISE EXCEPTION '233 : % rattachements (6 attendus), ou hors de Rennes-1 et Rennes-2', n;
    END IF;
END $$;
INSERT INTO p233_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM t233_pose;
UPDATE membership m SET unit_id = p.nouveau
  FROM t233_pose p WHERE m.membership_id = p.membership_id;
\echo '=== Trace'
SELECT ancien, nouveau, count(*) FROM p233_trace GROUP BY 1, 2 ORDER BY 1;
\endif

\endif
-- fin du § 233
\endif

-- ═══════════════════════════════════════════════════════════
-- § 239 — Lens 1902-1910 : le canton et la ville divisés
-- ═══════════════════════════════════════════════════════════
\if :_e239
-- ============================================================================
-- histgis — avant_1945.sql § 239 (22 décembre 2026)
--
--   psql -d histgis -v etape=239 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=239 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=239 -f sql/avant_1945.sql
--
-- LA SOURCE. Gaudillère, note donnée par Adrien, 1902-1910 : « le canton de
-- Lens était divisé : la partie du canton située à l'ouest de la limite
-- occidentale d'Hulluch et Loos et la partie de la ville de Lens à l'ouest de
-- la route d'Arras à la Bassée appartenaient à la circonscription de Béthune-3 ;
-- les parties à l'est à la circonscription de Béthune-2 ».
--
-- LES DÉFAUTS.
--   1. La ville entière était en 1902-1904 dans « Lens () » (U6280@1902), que
--      `123` laisse : ses deux fractions n'ont un canton qu'en 1904. Elles
--      reçoivent ici leur circonscription dès 1902 (ligne `62498-c02-1` de
--      `cartes/coupes_ville_circo.csv`, le tracé de `62498-1`). Elles portent
--      aussi le canton 6231, seul canton de Lens, à la place de la commune :
--      si la mère garde un canton, `anr.sql § 99` ne sort pas ses fractions et
--      la ville disparaît des circonscriptions (vu le 22 décembre, en 1903).
--   2. Loos-en-Gohelle passait en Béthune-3 en 1904 avec le canton de
--      Lens-Ouest. La note vaut pour 1902-1910 et le met à l'est : Béthune-2.
-- L'inversion de la ville (Lens-Est en 3, Lens-Ouest en 2) est corrigée à sa
-- source, `circo/partition_ville.csv`, que lit `123`.
--
-- Réversible : `p239_trace`. Rejouable. Après `123`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p239_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'retire', 'change', 'borne')),
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    niveau text NOT NULL, ancien text, nouveau text,
    valid_from date NOT NULL, valid_to date NOT NULL,   -- pour « borne », la fin d'avant
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p239_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.membership_id;
UPDATE membership m SET unit_id = t.ancien FROM p239_trace t
 WHERE t.quoi = 'change' AND m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
UPDATE membership m SET valid_to = t.valid_to FROM p239_trace t
 WHERE t.quoi = 'borne' AND m.membership_id = t.membership_id
   AND m.valid_to = DATE '1902-01-01';
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, ancien, niveau, valid_from, valid_to
  FROM p239_trace WHERE quoi = 'retire';
DELETE FROM p239_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t239;
CREATE TEMP TABLE t239 AS
SELECT 'retire'::text AS quoi, membership_id, atom_id, niveau, unit_id AS ancien,
       NULL::text AS nouveau, valid_from, valid_to
  FROM membership
 WHERE atom_id = '19196' AND unit_id = 'U6280@1902'
UNION ALL
SELECT 'change', membership_id, atom_id, niveau, unit_id, 'U6204@1902', valid_from, valid_to
  FROM membership
 WHERE atom_id = '20002' AND unit_id = 'U6205@1902'
UNION ALL
SELECT 'borne', membership_id, atom_id, niveau, unit_id, unit_id, valid_from, valid_to
  FROM membership
 WHERE atom_id = '19196' AND niveau = 'canton' AND unit_id = '6231'
   AND valid_from < DATE '1902-01-01' AND valid_to = DATE '1904-01-01'
UNION ALL
SELECT 'pose', NULL, v.atom_id, v.niveau, NULL, v.unit_id, DATE '1902-01-01', DATE '1904-01-01'
  FROM (VALUES ('19196#6231', 'circo', 'U6204@1902'), ('19196#6232', 'circo', 'U6205@1902'),
               ('19196#6231', 'canton', '6231'), ('19196#6232', 'canton', '6231'))
       v(atom_id, niveau, unit_id)
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = v.atom_id
                      AND m.niveau = v.niveau AND m.periode @> DATE '1902-01-01');

\echo '=== Ce qui change (attendu : 7 lignes ; 0 à blanc si c''est déjà fait)'
SELECT quoi, atom_id, niveau, ancien, nouveau, valid_from, valid_to FROM t239 ORDER BY 1, 2, 3;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t239) <> 7 THEN
        RAISE EXCEPTION '239 : % lignes, 7 attendues', (SELECT count(*) FROM t239);
    END IF;
    IF EXISTS (SELECT 1 FROM t239 WHERE quoi = 'retire'
                  AND (valid_from, valid_to) <> (DATE '1902-01-01', DATE '1904-01-01')) THEN
        RAISE EXCEPTION '239 : « Lens () » ne va pas de 1902 à 1904 — `123` a-t-il été joué ?';
    END IF;
END $$;
DELETE FROM membership m USING t239 t
 WHERE t.quoi = 'retire' AND m.membership_id = t.membership_id;
UPDATE membership m SET unit_id = t.nouveau FROM t239 t
 WHERE t.quoi = 'change' AND m.membership_id = t.membership_id;
UPDATE membership m SET valid_to = DATE '1902-01-01' FROM t239 t
 WHERE t.quoi = 'borne' AND m.membership_id = t.membership_id;
INSERT INTO p239_trace (quoi, membership_id, atom_id, niveau, ancien, nouveau, valid_from, valid_to)
SELECT quoi, membership_id, atom_id, niveau, ancien, nouveau, valid_from, valid_to
  FROM t239 WHERE quoi <> 'pose';
WITH n AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, nouveau, niveau, valid_from, valid_to FROM t239 WHERE quoi = 'pose'
    RETURNING membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
INSERT INTO p239_trace (quoi, membership_id, atom_id, niveau, nouveau, valid_from, valid_to)
SELECT 'pose', membership_id, atom_id, niveau, unit_id, valid_from, valid_to FROM n;
\echo '=== Trace'
SELECT quoi, atom_id, niveau, ancien, nouveau, valid_from, valid_to FROM p239_trace ORDER BY 1, 2, 3;
\endif

\endif
-- fin du § 239
\endif

-- ═══════════════════════════════════════════════════════════
-- § 240 — l'arrondissement de Grasse dans le Var, 1815-1863
-- ═══════════════════════════════════════════════════════════
\if :_e240
-- ============================================================================
-- histgis — avant_1945.sql § 240 (22 décembre 2026)
--
--   psql -d histgis -v etape=240 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=240 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=240 -f sql/avant_1945.sql
--
-- Signalé par Adrien : « il manque les communes du Var cédées aux Alpes-
-- Maritimes sur la carte du Var avant 1863 ».
--
-- LE DÉFAUT. Les huit cantons de l'arrondissement de Grasse sont au 06 dans la
-- base et ne commençaient qu'en 1863. `106` et `107` les laissaient de côté :
-- 59 communes n'avaient ni canton ni circonscription de 1815 à 1863.
--
-- CE QUI EST POSÉ.
--   * CANTONS. Huit unités du Var, `C83-…`, de 1815 à 1860, comme Belfort est
--     au 68 et Villeurbanne au 38 avant leur transfert. De 1860 à 1863, les
--     cantons du 06 (le département naît en juin 1860 ; la base compte en
--     années pleines, comme pour le comté de Nice).
--     Hypothèse de `107` : une commune était dans son canton de 1870.
--   * CIRCONSCRIPTIONS, lues sur l'atlas (`regles_1815_1870.py`, « 83 ») :
--     collège de Grasse 1815-1820 ; 2e du Var 1820-1831 ; 4e 1831-1848 ; liste
--     1848-1852 ; 1re 1852-1863 — jusqu'en 1863, et non 1860 : le député de la
--     1re du Var représente Grasse jusqu'au bout de la législature.
--     Le collège de Grasse et la 4e de 1831 sont des unités nouvelles : elles
--     ne contiennent que l'arrondissement de Grasse.
-- Peymeinade, née en 1868 de Cabris, n'est pas concernée.
--
-- Réversible : `p240_trace`. Rejouable. Après `106` (83 et 06) et `107`. Pour
-- rejouer `106` (83) ou `107` seuls, défaire `240` d'abord : `106` supprime et
-- recrée les unités du Var, et `107` s'arrête au premier canton déjà posé.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p240_trace (
    quoi text NOT NULL CHECK (quoi IN ('membership', 'unit', 'unit_version')),
    cle text NOT NULL, atom_id text,
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p240_trace t
 WHERE t.quoi = 'membership' AND m.membership_id = t.cle::bigint;
DELETE FROM unit_version v USING p240_trace t
 WHERE t.quoi = 'unit_version' AND v.unit_version_id = t.cle::bigint;
DELETE FROM unit u USING p240_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
DELETE FROM p240_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Les communes : celles des huit cantons à leur premier jour en base (1863).
DROP TABLE IF EXISTS t240_com;
CREATE TEMP TABLE t240_com AS
SELECT m.atom_id, m.unit_id AS canton06, v.nom AS canton,
       'C83-' || replace(v.nom, ' ', '-') AS canton83,
       (SELECT min(lower(g.periode)) FROM atom_geom_anr g WHERE g.atom_id = m.atom_id) AS ne_le
  FROM membership m
  JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '1863-01-01'
 WHERE m.niveau = 'canton' AND m.valid_from = DATE '1863-01-01'
   AND m.unit_id IN ('0601', '0602', '0606', '0608', '0610', '0621', '0625', '0628');

DROP TABLE IF EXISTS t240_unit;
CREATE TEMP TABLE t240_unit AS
SELECT DISTINCT canton83 AS unit_id, 'canton' AS niveau, canton83 AS code,
       NULL::text AS regime, NULL::smallint AS segment_depuis, canton AS nom,
       DATE '1815-01-01' AS du, DATE '1860-01-01' AS au
  FROM t240_com
UNION ALL VALUES
    ('83-Grasse@1815', 'circo', '83-Grasse', 'uninominal', 1815::smallint,
     'Var — collège de Grasse', DATE '1815-01-01', DATE '1820-01-01'),
    ('83-04@1831', 'circo', '83-04', 'uninominal', 1831::smallint,
     'Var 4e circonscription', DATE '1831-01-01', DATE '1848-01-01');

DROP TABLE IF EXISTS t240_pose;
CREATE TEMP TABLE t240_pose AS
SELECT atom_id, 'canton' AS niveau, canton83 AS unit_id, DATE '1815-01-01' AS du, DATE '1860-01-01' AS au
  FROM t240_com
UNION ALL
SELECT atom_id, 'canton', canton06, DATE '1860-01-01', DATE '1863-01-01' FROM t240_com
UNION ALL
SELECT c.atom_id, 'circo', d.unit_id, d.du, d.au
  FROM t240_com c
 CROSS JOIN (VALUES ('83-Grasse@1815', DATE '1815-01-01', DATE '1820-01-01'),
                    ('83-02@1820',     DATE '1820-01-01', DATE '1821-01-01'),
                    ('83-02@1821',     DATE '1821-01-01', DATE '1831-01-01'),
                    ('83-04@1831',     DATE '1831-01-01', DATE '1848-01-01'),
                    ('L8301@1848',     DATE '1848-01-01', DATE '1852-01-01'),
                    ('83-01@1852',     DATE '1852-01-01', DATE '1863-01-01')) d(unit_id, du, au);

\echo '=== 1. Les communes (attendu : 59, en 8 cantons, toutes nées avant 1815)'
SELECT count(*) AS communes, count(DISTINCT canton06) AS cantons,
       count(*) FILTER (WHERE ne_le <= DATE '1815-01-01') AS nees_avant_1815 FROM t240_com;
\echo '=== 2. Ce qui sera posé'
SELECT niveau, unit_id, du, au, count(*) FROM t240_pose GROUP BY 1, 2, 3, 4 ORDER BY 1, 3, 2;
\echo '=== 3. Périodes déjà prises (attendu : 0 ; 472 à blanc si c''est déjà fait)'
SELECT count(*) FROM t240_pose p JOIN membership m ON m.atom_id = p.atom_id
   AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au);

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t240_com WHERE ne_le <= DATE '1815-01-01') <> 59
       OR (SELECT count(*) FROM t240_com) <> 59 THEN
        RAISE EXCEPTION '240 : 59 communes nées avant 1815 attendues.';
    END IF;
    IF EXISTS (SELECT 1 FROM t240_pose p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id)
                  AND NOT EXISTS (SELECT 1 FROM t240_unit n WHERE n.unit_id = p.unit_id)) THEN
        RAISE EXCEPTION '240 : une unité du Var manque — `106` a-t-il été joué pour le 83 ?';
    END IF;
END $$;
WITH i AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, niveau, '83', code, regime, segment_depuis, nom, true FROM t240_unit
    RETURNING unit_id)
INSERT INTO p240_trace (quoi, cle) SELECT 'unit', unit_id FROM i;
WITH i AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t240_unit
    UNION ALL
    SELECT DISTINCT canton06, canton, DATE '1860-01-01', DATE '1863-01-01' FROM t240_com
    RETURNING unit_version_id)
INSERT INTO p240_trace (quoi, cle) SELECT 'unit_version', unit_version_id FROM i;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t240_pose
    RETURNING membership_id, atom_id)
INSERT INTO p240_trace (quoi, cle, atom_id) SELECT 'membership', membership_id, atom_id FROM i;
\echo '=== Trace (attendu : 472 rattachements, 10 unités, 18 versions)'
SELECT quoi, count(*) FROM p240_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 240
\endif

-- ═══════════════════════════════════════════════════════════
-- § 242 — Saint-Dié divisée par la Meurthe, 1881-1885 et 1889-1919
-- ═══════════════════════════════════════════════════════════
\if :_e242
-- ============================================================================
-- histgis — avant_1945.sql § 242 (22 décembre 2026)
--
--   psql -d histgis -v etape=242 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=242 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=242 -f sql/avant_1945.sql
--
-- LA SOURCE. Adrien, d'après l'atlas (Gaudillère) : de 1881 à 1885 et de 1889 à
-- 1919, Saint-Dié est divisée par la Meurthe entre deux circonscriptions.
-- L'annexe VI du même atlas la compte parmi les villes divisées (1881, 1889).
--
-- LE DÉFAUT. La commune entière était dans une circonscription sans nom
-- (U8880@1881), ni Saint-Dié-1 ni Saint-Dié-2.
--
-- CE QUI EST POSÉ. La ligne `88413-c81-meurthe` / `88413-c89-meurthe` de
-- `cartes/coupes_ville_circo.csv`, et deux fractions de la commune :
--   31211#8824  rive droite (nord-est)  -> Saint-Dié-1 (U8806@1881)
--   31211#8831  rive gauche (sud-ouest) -> Saint-Dié-2 (U8807@1881)
-- Le côté se DÉDUIT des communes rurales voisines : Hurbache, La Voivre et
-- Nayemont sont en Saint-Dié-1, Taintrux et Saint-Michel en Saint-Dié-2.
-- Ce sont les fractions des cantons de 1982, reprises avec d'autres limites
-- (ancres datées) : la ville n'a qu'un canton, 8824, avant 1982. Elles portent
-- donc toutes deux ce canton, à la place de la commune (même modèle que `239`).
-- De 1885 à 1889 (scrutin de liste) et dès 1919, la commune est entière.
--
-- Réversible : `p242_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p242_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'retire')),
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    niveau text NOT NULL, unit_id text NOT NULL,
    valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p242_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.membership_id;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p242_trace WHERE quoi = 'retire';
DELETE FROM p242_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t242;
CREATE TEMP TABLE t242 AS
SELECT 'retire'::text AS quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to
  FROM membership
 WHERE atom_id = '31211'
   AND (unit_id = 'U8880@1881'
        OR (unit_id = '8824' AND valid_from = DATE '1870-01-01' AND valid_to = DATE '1941-01-01'));
INSERT INTO t242
SELECT 'pose', NULL, v.atom_id, v.niveau, v.unit_id, v.du::date, v.au::date
  FROM (VALUES
    ('31211',      'canton', '8824',       '1870-01-01', '1881-01-01'),
    ('31211',      'canton', '8824',       '1885-01-01', '1889-01-01'),
    ('31211',      'canton', '8824',       '1919-01-01', '1941-01-01'),
    ('31211#8824', 'canton', '8824',       '1881-01-01', '1885-01-01'),
    ('31211#8831', 'canton', '8824',       '1881-01-01', '1885-01-01'),
    ('31211#8824', 'canton', '8824',       '1889-01-01', '1919-01-01'),
    ('31211#8831', 'canton', '8824',       '1889-01-01', '1919-01-01'),
    ('31211#8824', 'circo',  'U8806@1881', '1881-01-01', '1885-01-01'),
    ('31211#8831', 'circo',  'U8807@1881', '1881-01-01', '1885-01-01'),
    ('31211#8824', 'circo',  'U8806@1881', '1889-01-01', '1919-01-01'),
    ('31211#8831', 'circo',  'U8807@1881', '1889-01-01', '1919-01-01')
  ) v(atom_id, niveau, unit_id, du, au)
 WHERE EXISTS (SELECT 1 FROM t242);

\echo '=== Ce qui change (attendu : 3 retraits, 11 poses ; rien à blanc si c''est déjà fait)'
SELECT quoi, atom_id, niveau, unit_id, valid_from, valid_to FROM t242 ORDER BY 1 DESC, 3, 5, 2;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t242 WHERE quoi = 'retire') <> 3
       OR (SELECT count(*) FROM t242 WHERE quoi = 'pose') <> 11 THEN
        RAISE EXCEPTION '242 : 3 retraits et 11 poses attendus';
    END IF;
END $$;
DELETE FROM membership m USING t242 t
 WHERE t.quoi = 'retire' AND m.membership_id = t.membership_id;
INSERT INTO p242_trace (quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
SELECT quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to
  FROM t242 WHERE quoi = 'retire';
WITH n AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t242 WHERE quoi = 'pose'
    RETURNING membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
INSERT INTO p242_trace (quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
SELECT 'pose', membership_id, atom_id, niveau, unit_id, valid_from, valid_to FROM n;
\echo '=== Trace'
SELECT quoi, count(*) FROM p242_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 242
\endif

-- ═══════════════════════════════════════════════════════════
-- § 247 — le comté de Nice en 1860 : les quatre collèges sardes
-- ═══════════════════════════════════════════════════════════
\if :_e247
-- ============================================================================
-- histgis — avant_1945.sql § 247 (23 décembre 2026)
--
--   psql -d histgis -v etape=247 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=247 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=247 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : en 1860, la carte des Alpes-Maritimes ne doit montrer
-- que le comté de Nice, et ses quatre circonscriptions.
--
-- LA SOURCE. Gaudillère, p. 105 et 106 (photos 46 et 45), carte « mars 1860 » :
-- la loi sarde du 20 novembre 1859 donne quatre députés à la province de Nice,
-- élus en mars 1860. Le comté est remis à la France le 14 juin 1860 et réuni à
-- l'arrondissement de Grasse ; le décret du 14 novembre 1860 en fait UNE
-- circonscription, dont le député est élu le 9 décembre (p. 107).
--
-- LE CHOIX. La base compte en années pleines. 1860 montre désormais l'état
-- sarde de mars ; l'état français (Grasse, circonscription unique) part de
-- 1861. Grasse reste donc dans le Var en 1860.
--
-- LES COLLÈGES suivent les mandements sardes, pas les cantons français : le
-- trait de l'atlas a été superposé à la trame communale.
--   * Utelle : cantons de Guillaumes, Puget-Théniers, Saint-Étienne,
--     Saint-Sauveur, Saint-Martin-Lantosque, Utelle, Villars.
--   * Sospel : cantons de Breil, Sospel, L'Escarène, Contes, plus Castellar,
--     Gorbio, Sainte-Agnès, Falicon et Saint-André. (Tende et La Brigue en
--     étaient aussi : italiennes jusqu'en 1947, absentes de la trame.)
--   * Nice-2 : cantons de Levens, Roquesteron, Villefranche, plus Menton,
--     Roquebrune et La Trinité — et une partie de la ville de Nice.
--   * Nice-1 : l'autre partie de la ville. Le partage « n'a pas laissé de
--     traces » (note de l'atlas, qui le dessine arbitrairement) : la ville
--     entière va dans « Nice (1-2) », comme les autres villes partagées
--     dont la limite est inconnue.
-- LIMITE : les CANTONS dessinés en 1860 restent les cantons français.
--
-- Réversible : `p247_trace`. Rejouable. Après `240` ; pour rejouer `106` (06)
-- ou `240`, défaire `247` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
-- `borne_*` garde les anciennes dates d'une ligne déplacée.
CREATE TABLE IF NOT EXISTS p247_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'unit', 'borne_membership', 'borne_version')),
    cle text NOT NULL, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p247_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.cle::bigint;
DELETE FROM unit u USING p247_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
-- Les lignes qui avaient reculé (06) d'abord raccourcissent côté Var.
UPDATE membership m SET valid_from = t.valid_from, valid_to = t.valid_to FROM p247_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle::bigint AND t.valid_to = DATE '1860-01-01';
UPDATE membership m SET valid_from = t.valid_from, valid_to = t.valid_to FROM p247_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle::bigint AND t.valid_to <> DATE '1860-01-01';
UPDATE unit_version v SET valid_from = t.valid_from, valid_to = t.valid_to FROM p247_trace t
 WHERE t.quoi = 'borne_version' AND v.unit_version_id = t.cle::bigint;
DELETE FROM p247_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t247_unit;
CREATE TEMP TABLE t247_unit (unit_id text, code text, nom text);
INSERT INTO t247_unit VALUES
    ('06-Utelle@1860', '06-Utelle', 'Province de Nice — collège d''Utelle'),
    ('06-Sospel@1860', '06-Sospel', 'Province de Nice — collège de Sospel'),
    ('06-Nice-2@1860', '06-Nice-2', 'Province de Nice — collège de Nice-2'),
    ('06-Nice@1860',   '06-Nice',   'Province de Nice — Nice (1-2)');

-- Les communes du comté : celles de la circonscription unique de 1860-1863.
DROP TABLE IF EXISTS t247_com;
CREATE TEMP TABLE t247_com AS
SELECT m.membership_id, m.atom_id, a.insee_geofla AS insee, k.unit_id AS canton,
       CASE
         WHEN a.insee_geofla = '06088' THEN '06-Nice@1860'
         WHEN a.insee_geofla IN ('06035', '06067', '06113', '06060', '06114') THEN '06-Sospel@1860'
         WHEN a.insee_geofla IN ('06083', '06104', '06149') THEN '06-Nice-2@1860'
         WHEN k.unit_id IN ('0611', '0618', '0622', '0623', '0624', '0627', '0629') THEN '06-Utelle@1860'
         WHEN k.unit_id IN ('0604', '0607', '0609', '0626') THEN '06-Sospel@1860'
         WHEN k.unit_id IN ('0612', '0620', '0630') THEN '06-Nice-2@1860'
       END AS college
  FROM membership m
  JOIN atom a ON a.atom_id = m.atom_id
  LEFT JOIN membership k ON k.atom_id = m.atom_id AND k.niveau = 'canton'
                        AND k.periode @> DATE '1860-06-01'
 WHERE m.unit_id = '06-01@1860' AND m.valid_from = DATE '1860-01-01';

-- Les bornes qui passent de 1860 à 1861. Les cantons de Grasse : `240`.
DROP TABLE IF EXISTS t247_borne;
CREATE TEMP TABLE t247_borne AS
SELECT 'borne_membership'::text AS quoi, membership_id AS id, valid_from, valid_to
  FROM membership
 WHERE (unit_id = '06-01@1860' AND valid_from = DATE '1860-01-01')
    OR (unit_id LIKE 'C83-%' AND valid_to = DATE '1860-01-01')
    OR (niveau = 'canton' AND valid_from = DATE '1860-01-01' AND valid_to = DATE '1863-01-01'
        AND unit_id IN ('0601', '0602', '0606', '0608', '0610', '0621', '0625', '0628'))
UNION ALL
SELECT 'borne_version', unit_version_id, valid_from, valid_to
  FROM unit_version
 WHERE (unit_id = '06-01@1860' AND valid_from = DATE '1860-01-01')
    OR (unit_id LIKE 'C83-%' AND valid_to = DATE '1860-01-01')
    OR (valid_from = DATE '1860-01-01' AND valid_to = DATE '1863-01-01'
        AND unit_id IN ('0601', '0602', '0606', '0608', '0610', '0621', '0625', '0628'));

\echo '=== 1. Les collèges (attendu : 88 lignes, aucune sans collège ; vide à blanc si c''est déjà fait)'
SELECT college, count(*) FROM t247_com GROUP BY 1 ORDER BY 1;
\echo '=== 2. Bornes déplacées de 1860 à 1861 (attendu : 206 rattachements, 17 versions)'
SELECT quoi, valid_from, valid_to, count(*) FROM t247_borne GROUP BY 1, 2, 3 ORDER BY 1, 2;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t247_com) <> 88 OR EXISTS (SELECT 1 FROM t247_com WHERE college IS NULL) THEN
        RAISE EXCEPTION '247 : 88 communes et fractions attendues, toutes dans un collège.';
    END IF;
    IF (SELECT count(*) FROM t247_borne WHERE quoi = 'borne_membership') <> 206
       OR (SELECT count(*) FROM t247_borne WHERE quoi = 'borne_version') <> 17 THEN
        RAISE EXCEPTION '247 : 206 rattachements et 17 versions attendus — `240` a-t-il été joué ?';
    END IF;
END $$;
INSERT INTO p247_trace (quoi, cle, valid_from, valid_to)
SELECT quoi, id::text, valid_from, valid_to FROM t247_borne;
-- Le 06 recule d'abord, le Var s'allonge ensuite : jamais de chevauchement.
UPDATE membership m SET valid_from = DATE '1861-01-01' FROM t247_borne b
 WHERE b.quoi = 'borne_membership' AND m.membership_id = b.id AND b.valid_from = DATE '1860-01-01';
UPDATE membership m SET valid_to = DATE '1861-01-01' FROM t247_borne b
 WHERE b.quoi = 'borne_membership' AND m.membership_id = b.id AND b.valid_to = DATE '1860-01-01';
UPDATE unit_version v SET valid_from = DATE '1861-01-01' FROM t247_borne b
 WHERE b.quoi = 'borne_version' AND v.unit_version_id = b.id AND b.valid_from = DATE '1860-01-01';
UPDATE unit_version v SET valid_to = DATE '1861-01-01' FROM t247_borne b
 WHERE b.quoi = 'borne_version' AND v.unit_version_id = b.id AND b.valid_to = DATE '1860-01-01';
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', '06', code, 'uninominal', 1860, nom, false FROM t247_unit;
INSERT INTO p247_trace (quoi, cle) SELECT 'unit', unit_id FROM t247_unit;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT unit_id, nom, DATE '1860-01-01', DATE '1861-01-01' FROM t247_unit;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, college, 'circo', DATE '1860-01-01', DATE '1861-01-01' FROM t247_com
    RETURNING membership_id)
INSERT INTO p247_trace (quoi, cle) SELECT 'pose', membership_id::text FROM i;
\echo '=== Trace (attendu : 88 poses, 4 unités, 206 et 17 bornes)'
SELECT quoi, count(*) FROM p247_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 247
\endif

-- ═══════════════════════════════════════════════════════════
-- § 248 — les cantons des Ardennes cédés en novembre 1815
-- ═══════════════════════════════════════════════════════════
\if :_e248
-- ============================================================================
-- histgis — avant_1945.sql § 248 (23 décembre 2026)
--
--   psql -d histgis -v etape=248 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=248 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=248 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : la carte des Ardennes de 1815 n'est pas celle des
-- autres années.
--
-- LA SOURCE. Gaudillère, p. 120 (photo 37), carte « 1815 » : le département
-- compte huit cantons de plus, perdus au traité du 20 novembre 1815. Walcourt,
-- Florennes, Philippeville, Chimay, Couvin, Beauraing et Gédinne votent au
-- collège de Rocroi, Bouillon à celui de Sedan. Les cantons de Givet et de
-- Fumay débordaient aussi à l'ouest de la frontière actuelle.
--
-- LE CHOIX. La base compte en années pleines : 1815 montre l'état des
-- élections de mai et d'août, 1816 et la suite ne changent pas.
--
-- LES FORMES sont numérisées sur la photo : le dépôt n'a aucune géométrie
-- belge. Une homographie cale la carte sur les limites des cantons français
-- (écart médian 123 m, 9 sur 10 sous 323 m) ; les huit chefs-lieux tombent
-- chacun dans leur canton. Mais l'atlas dessine ces cantons à grands traits :
-- c'est un croquis, à remplacer si l'on obtient les communes belges. Les
-- polygones ci-dessous débordent exprès sur la France : la vraie frontière
-- les recoupe à la pose.
--
-- LES ATOMES. Un par canton, non par commune : `C1815-…`, sans code INSEE.
--
-- MÊME CAS dans l'atlas : Bas-Rhin (`§ 250`). Pas traités, faute de photos :
-- Nord (Dour, Merbes-le-Château, Beaumont), Moselle (Rellingen, Sarrelouis,
-- Sarrebrück, Saint-Jean).
--
-- Réversible : `p248_trace`. Rejouable. Après `106` et `107` ; pour rejouer
-- l'un d'eux sur le 08, défaire `248` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p248_trace (
    quoi text NOT NULL CHECK (quoi IN ('atome', 'unit', 'source')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
-- Rattachements et formes partent avec l'atome, les versions avec l'unité.
DELETE FROM atom a USING p248_trace t WHERE t.quoi = 'atome' AND a.atom_id = t.cle;
DELETE FROM unit u USING p248_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
DELETE FROM atom_geom_source s USING p248_trace t WHERE t.quoi = 'source' AND s.source = t.cle
   AND NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.source = s.source);     -- partagée avec `250`
DELETE FROM p248_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t248;
CREATE TEMP TABLE t248 (atom_id text, nom text, canton text, college text, wkt text);
INSERT INTO t248 VALUES
    ('C1815-Walcourt', 'Walcourt', 'C08-Walcourt', '08-Rocroi@1815',
     'POLYGON((812012 7028231,812057 7027909,812597 7027074,812780 7026655,812822 7025346,812455 7022614,811280 7016878,810938 7016876,810222 7017086,808122 7017143,805277 7016566,805028 7016455,803648 7016215,801963 7015801,801715 7015690,800336 7015450,800088 7015339,798116 7015154,796822 7015341,794501 7015472,794221 7015537,792896 7016131,792439 7016083,791898 7016200,791214 7016089,791099 7016396,790882 7017642,790532 7018553,790597 7018827,790702 7018960,790997 7019143,791590 7019328,792513 7019959,793720 7021258,794444 7021848,797103 7023023,799720 7024539,800843 7025510,800899 7026167,800978 7026387,801128 7026536,801512 7026633,802275 7026492,803616 7026578,803852 7026642,804124 7026616,806986 7027536,808576 7028343,808772 7028337,809265 7028501,809715 7028533,810023 7028646,811117 7028680,811420 7028576,812012 7028231))'),
    ('C1815-Florennes', 'Florennes', 'C08-Florennes', '08-Rocroi@1815',
     'POLYGON((812012 7028231,812242 7028480,812947 7028797,813349 7028877,815327 7029010,817488 7029857,818243 7029750,818761 7029571,820122 7028763,820724 7028181,821256 7027523,822535 7025207,823637 7024303,827021 7022483,827713 7021630,828000 7021201,828100 7020939,828268 7019581,828961 7017437,829303 7016576,829249 7016390,829276 7015931,829811 7014419,830527 7012733,830661 7012018,830334 7011865,829156 7010945,828147 7010514,827585 7010356,827300 7010395,825946 7010011,825379 7009917,823608 7009169,822881 7008996,819724 7008014,819441 7007997,819056 7008748,817772 7010678,816132 7012778,815679 7013456,815177 7013958,814458 7014841,812733 7016174,811616 7016626,811280 7016878,812455 7022614,812822 7025346,812780 7026655,812597 7027074,812057 7027909,812012 7028231))'),
    ('C1815-Philippeville', 'Philippeville', 'C08-Philippeville', '08-Rocroi@1815',
     'POLYGON((811280 7016878,811616 7016626,812733 7016174,814458 7014841,815177 7013958,815679 7013456,816132 7012778,817772 7010678,819056 7008748,819441 7007997,819269 7007811,816494 7006159,815172 7006158,812509 7004814,810447 7003591,808889 7002760,806238 7001825,805542 7001624,804861 7001526,803193 7001043,800553 6999805,800110 6999710,799954 7000646,799101 7002486,797899 7004441,796903 7005759,797111 7006618,797160 7007084,796884 7007770,796523 7009040,795698 7009929,793650 7011769,793526 7012004,792784 7012861,791705 7014278,791261 7014906,791198 7015083,791163 7015725,791214 7016089,791898 7016200,792439 7016083,792896 7016131,794221 7015537,794501 7015472,796822 7015341,798116 7015154,800088 7015339,800336 7015450,801715 7015690,801963 7015801,803648 7016215,805028 7016455,805277 7016566,808122 7017143,810222 7017086,810938 7016876,811280 7016878))'),
    ('C1815-Chimay', 'Chimay', 'C08-Chimay', '08-Rocroi@1815',
     'POLYGON((795479 6984024,794965 6984018,793897 6984330,793615 6984330,792804 6984130,791354 6984129,790553 6983995,790046 6983847,789528 6983536,789143 6983386,788642 6983293,788006 6983330,786267 6983163,785752 6983217,785358 6983341,785028 6983534,784613 6983941,784410 6984272,784191 6984892,783487 6985231,782454 6985213,782008 6985341,781301 6985739,780945 6986088,780723 6986459,780566 6986903,780543 6987670,780724 6988313,780981 6988764,781012 6988925,780809 6989251,780426 6989634,780102 6990141,779838 6990958,779755 6991785,779928 6992670,780447 6993569,780596 6993950,781006 6994546,781515 6995513,782195 6996313,782516 6996526,782905 6996673,784212 6996685,784433 6996817,784845 6997352,785167 6997565,786259 6998003,785723 6998711,785459 6999530,785441 7000354,785587 7000799,786053 7000853,786482 7000525,787344 7000597,787742 7000521,787906 7000579,788120 7000780,788810 7001220,789515 7001587,789729 7001789,792035 7002761,792354 7002801,793455 7003133,794018 7003464,794765 7003791,795187 7004083,795882 7005465,796134 7005749,796492 7005865,796903 7005759,797899 7004441,799101 7002486,799954 7000646,800110 6999710,800061 6999287,800151 6994541,800050 6993463,799957 6993143,799743 6991292,799573 6990400,798683 6988394,798234 6987601,797146 6985967,796649 6985046,796150 6984715,795479 6984024))'),
    ('C1815-Couvin', 'Couvin', 'C08-Couvin', '08-Rocroi@1815',
     'POLYGON((816494 7006159,816895 7005364,817162 7004179,817989 7000225,818145 6998432,817446 6997523,815202 6995004,814956 6994833,812924 6992760,811920 6991801,811666 6991638,811519 6991429,809083 6989524,808057 6988353,807671 6986731,806931 6984340,806936 6984058,807306 6982502,806623 6982392,805321 6981750,804412 6981410,803963 6981339,803557 6981386,802341 6981844,801693 6982183,801021 6982435,800680 6982490,800455 6982438,799701 6982475,798807 6982791,798236 6982786,797649 6982885,797190 6982816,796334 6982991,795889 6983243,795474 6983651,795384 6983841,795479 6984024,796150 6984715,796649 6985046,797146 6985967,798234 6987601,798683 6988394,799573 6990400,799743 6991292,799957 6993143,800050 6993463,800151 6994541,800061 6999287,800110 6999710,800553 6999805,803193 7001043,804861 7001526,805542 7001624,806238 7001825,808889 7002760,810447 7003591,812509 7004814,815172 7006158,816494 7006159))'),
    ('C1815-Beauraing', 'Beauraing', 'C08-Beauraing', '08-Rocroi@1815',
     'POLYGON((830661 7012018,830527 7012733,829811 7014419,829276 7015931,829249 7016390,829303 7016576,831494 7017391,832699 7017989,834842 7018794,835893 7019068,836462 7019103,836881 7019226,837346 7019240,839512 7018996,842958 7017920,843693 7017790,845077 7017377,846034 7017181,847507 7016617,848016 7016306,848254 7016071,849002 7014544,849507 7012816,849474 7010774,848673 7008165,844217 6997203,843288 6997306,841746 6997605,838174 6998043,837248 6997965,836543 6998063,836137 6997993,835558 6998025,834104 6997684,832681 6997131,832143 6997009,831544 6996592,831119 6996122,830424 6995740,830154 6995710,829726 6996106,829399 6996794,829190 6997850,829258 6998373,829371 6998736,829563 6999080,830257 6999700,830317 7000111,830142 7000945,830317 7001777,830623 7002306,830880 7002587,831521 7003142,832166 7003515,832255 7004853,832368 7005217,832803 7005857,833172 7005969,833462 7006278,834541 7006877,835420 7007794,835440 7008088,835332 7008217,834829 7008183,834570 7008255,834469 7008513,834379 7009460,834243 7009682,834041 7009691,833625 7009567,832630 7009598,831870 7009515,831428 7009651,831062 7010177,830940 7010476,830773 7011831,830661 7012018))'),
    ('C1815-Gédinne', 'Gédinne', 'C08-Gédinne', '08-Rocroi@1815',
     'POLYGON((830154 6995710,830424 6995740,831119 6996122,831544 6996592,832143 6997009,832681 6997131,834104 6997684,835558 6998025,836137 6997993,836543 6998063,837248 6997965,838174 6998043,841746 6997605,843288 6997306,844217 6997203,845207 6995945,845399 6995068,845386 6994548,845934 6993000,846557 6991837,847042 6991503,847534 6991298,848206 6991287,848757 6991024,849256 6990521,849566 6989757,850388 6988869,850807 6988099,851290 6986910,851443 6985556,851167 6983752,851018 6983365,848630 6980744,847850 6980152,847781 6979983,847778 6979454,847629 6979068,846904 6978363,845927 6977729,845500 6976789,844956 6976203,844091 6975460,843782 6975115,843705 6974895,843647 6974893,843648 6974833,843589 6974832,843590 6974772,843532 6974770,843533 6974710,843360 6974586,843361 6974466,843246 6974403,843247 6974283,843189 6974281,843191 6974162,842984 6973775,842967 6973497,842968 6973377,842858 6973072,842929 6971999,842933 6971700,842710 6970975,842652 6970974,842654 6970854,842595 6970852,842597 6970733,842539 6970731,842540 6970671,842424 6970608,842369 6970367,842178 6970143,842087 6969702,841900 6969060,841502 6968750,841925 6968800,841834 6967004,841508 6966971,840981 6966429,840583 6966173,839501 6965766,838470 6965608,838250 6965640,837897 6965584,837603 6965633,837320 6965577,836622 6965675,835676 6965937,835099 6965921,834337 6965734,833840 6965791,833316 6965958,832986 6966151,832455 6966674,832252 6967004,832108 6967457,832104 6968163,832396 6969053,832579 6969402,832726 6970140,832975 6970820,832800 6971721,832839 6972249,832454 6972748,832154 6973278,831958 6973858,831875 6975043,831933 6975517,832111 6976108,832791 6977207,832888 6977820,833177 6978774,833812 6980096,833884 6980616,833867 6981324,833651 6981580,832505 6982422,831941 6982974,831687 6983372,831474 6983875,829656 6984116,828953 6984336,827626 6984984,827330 6985276,827084 6985682,826930 6986127,826858 6986598,826908 6987490,827114 6988114,827179 6988759,827304 6989168,827496 6989511,827840 6989882,828164 6990095,828640 6990276,828828 6990505,828941 6991044,828918 6992665,828967 6992968,828909 6993325,828978 6993849,829091 6994211,829374 6994703,830154 6995710),(833173 6985335,833168 6985635,832911 6985846,831943 6985838,831693 6985752,832679 6985779,832920 6985673,833173 6985335),(833173 6985335,833177 6985095,833235 6985096,833232 6985336,833173 6985335),(835435 6982338,835269 6982586,833532 6983891,833295 6984124,833150 6984390,833153 6984216,833280 6983986,835435 6982338),(835435 6982338,835435 6982278,835494 6982279,835493 6982339,835435 6982338),(835494 6982279,835495 6982159,835554 6982161,835552 6982281,835494 6982279),(835554 6982161,835577 6982003,835654 6981848,835651 6982022,835554 6982161),(834966 6978546,835025 6978548,835024 6978608,834965 6978606,834966 6978546),(834797 6978182,834855 6978183,834853 6978303,834912 6978305,834966 6978546,834851 6978483,834852 6978363,834794 6978361,834797 6978182),(834740 6978060,834799 6978062,834797 6978182,834739 6978180,834740 6978060),(834685 6977879,834743 6977880,834740 6978060,834682 6978059,834685 6977879),(834629 6977697,834688 6977699,834685 6977879,834627 6977877,834629 6977697),(834629 6977697,834554 6977595,834541 6977495,834608 6977541,834629 6977697),(834300 6976370,834450 6976576,834503 6976931,834473 6976903,834300 6976370),(834242 6976309,834301 6976310,834300 6976370,834241 6976368,834242 6976309),(834186 6976187,834244 6976189,834242 6976309,834184 6976307,834186 6976187),(834186 6976187,834059 6976077,834046 6975977,834128 6976008,834186 6976187),(833787 6975577,833845 6975579,833845 6975639,833786 6975637,833787 6975577),(833787 6975577,833637 6975489,833638 6975257,833669 6975286,833787 6975577),(834669 6971172,834666 6971352,834608 6971350,834611 6971171,834669 6971172),(834669 6971172,834671 6971053,834729 6971054,834727 6971174,834669 6971172),(840646 6968645,840796 6968673,840839 6968744,840742 6968727,840646 6968645),(840473 6968521,840589 6968524,840646 6968645,840529 6968642,840473 6968521),(840473 6968521,840414 6968519,840415 6968460,840474 6968461,840473 6968521),(835884 6967737,835884 6967797,835651 6967791,835652 6967731,835884 6967737),(835884 6967737,836375 6967474,836706 6967403,836894 6967428,836096 6967721,835884 6967737),(834548 6967581,834723 6967586,834722 6967646,834547 6967641,834548 6967581),(834375 6967517,834549 6967522,834548 6967581,834374 6967577,834375 6967517),(834375 6967517,834047 6967591,833814 6967761,834044 6967242,834375 6967517),(828666 6986408,828693 6986210,828999 6986155,829394 6985970,830552 6985689,830909 6985713,830708 6985796,830037 6985868,828666 6986408),(833119 6985033,833125 6984796,833161 6984718,833177 6984912,833119 6985033),(835623 6981443,835485 6981064,835528 6980993,835676 6981213,835623 6981443),(835077 6978969,835078 6978849,835137 6978850,835135 6978970,835077 6978969),(835021 6978787,835023 6978667,835081 6978669,835079 6978789,835021 6978787),(834521 6977155,834522 6977095,834580 6977097,834579 6977157,834521 6977155),(833572 6974433,833548 6974208,833837 6973684,834487 6972922,834631 6972292,834702 6972549,834603 6972985,833834 6973864,833572 6974433),(840186 6968214,840142 6968080,839827 6967748,840086 6967841,840235 6968102,840186 6968214),(839263 6967591,839264 6967531,839439 6967536,839438 6967596,839263 6967591),(838682 6967515,838551 6967414,838792 6967407,838933 6967482,838682 6967515),(839089 6967526,839090 6967467,839207 6967470,839206 6967530,839089 6967526),(837112 6967412,837112 6967353,837229 6967356,837228 6967416,837112 6967412),(837403 6967420,837330 6967321,837943 6967337,837685 6967420,837403 6967420),(838159 6967441,838160 6967381,838276 6967385,838275 6967444,838159 6967441))'),
    ('C1815-Bouillon', 'Bouillon', 'C08-Bouillon', '08-Sedan@1815',
     'POLYGON((842540 6970671,842598 6970673,842597 6970733,842655 6970734,842654 6970854,842712 6970856,842710 6970975,842874 6971168,842933 6971700,842929 6971999,842985 6972180,842933 6972957,842968 6973377,842967 6973497,843191 6974162,843249 6974163,843247 6974283,843363 6974346,843361 6974466,843534 6974590,843533 6974710,843591 6974712,843590 6974772,843649 6974773,843648 6974833,843706 6974835,843705 6974895,845418 6976516,845696 6976952,845851 6977390,846161 6977793,846964 6978244,847988 6979187,848428 6979281,849580 6978994,850566 6978467,853335 6977477,853984 6977078,854549 6976589,854702 6976327,856353 6974326,857207 6972992,857902 6971550,858038 6971150,858302 6969309,858310 6968414,858209 6968042,858198 6967520,857868 6966545,856478 6963840,855121 6962403,854458 6961169,854279 6960697,854013 6960428,853817 6960370,853652 6960419,853473 6960591,853153 6961158,853177 6960941,853323 6960678,853230 6960315,853237 6959796,853443 6959415,853421 6959084,853582 6958773,853526 6958614,852957 6958771,852620 6958956,852114 6959445,851316 6960833,851148 6961319,850614 6962202,850117 6962818,849360 6962698,849006 6962726,848433 6962903,847081 6963701,844778 6964634,844178 6965023,843320 6965864,842722 6966862,841834 6967004,841925 6968800,842031 6968931,842087 6969702,842369 6970367,842485 6970431,842540 6970671),(848797 6964684,848796 6964743,848738 6964742,848738 6964682,848797 6964684),(848797 6964684,848865 6964575,849106 6964535,848972 6964629,848797 6964684),(852915 6961569,852914 6961629,852856 6961627,852857 6961568,852915 6961569),(852915 6961569,852917 6961450,853034 6961393,853032 6961513,852915 6961569),(853034 6961393,853035 6961334,853093 6961335,853092 6961395,853034 6961393),(853153 6961158,853152 6961277,853094 6961276,853095 6961156,853153 6961158))'),
    ('C1815-Givet', 'Givet', NULL, '08-Rocroi@1815',
     'POLYGON((819441 7007997,819724 7008014,822881 7008996,823608 7009169,825379 7009917,825946 7010011,827300 7010395,827585 7010356,828147 7010514,829156 7010945,830334 7011865,830661 7012018,830773 7011831,830940 7010476,831062 7010177,831428 7009651,831870 7009515,832630 7009598,833625 7009567,834041 7009691,834243 7009682,834379 7009460,834469 7008513,834570 7008255,834829 7008183,835332 7008217,835440 7008088,835420 7007794,834541 7006877,833462 7006278,833172 7005969,832803 7005857,832518 7005799,831748 7005944,831291 7005882,830881 7005930,830291 7006134,828528 7004908,827701 7004477,827381 7003546,827196 7003195,827171 7002863,826991 7002270,826798 7001926,826339 7001430,826016 7001214,824126 7000233,823760 6999883,823191 6999556,822656 6998602,822585 6998079,821637 6997712,821368 6997685,820286 6997864,820105 6998465,820001 6998537,818726 6998569,818145 6998432,817989 7000225,817162 7004179,816895 7005364,816494 7006159,819269 7007811,819441 7007997))'),
    ('C1815-Fumay', 'Fumay', NULL, '08-Rocroi@1815',
     'POLYGON((807306 6982502,806936 6984058,806931 6984340,807671 6986731,808057 6988353,809083 6989524,811519 6991429,811666 6991638,811920 6991801,812924 6992760,814956 6994833,815202 6995004,817446 6997523,818145 6998432,818726 6998569,820001 6998537,820105 6998465,820286 6997864,821368 6997685,821637 6997712,822585 6998079,822954 6997742,823337 6997114,823475 6996712,823545 6996241,823274 6994737,822911 6993794,822681 6992838,822683 6992307,822804 6991647,822713 6991037,822827 6990384,822772 6989852,822593 6989319,822399 6988978,822143 6988699,821789 6988457,821270 6988260,820251 6988138,819557 6987940,817689 6987184,816534 6986964,815547 6986874,814913 6986905,814523 6986763,814229 6986521,814058 6986218,813460 6985570,813107 6985328,812543 6985117,811496 6984851,811125 6984275,810415 6983384,809338 6982679,808868 6982495,808464 6982425,807827 6982514,807306 6982502))');
-- Givet et Fumay existent déjà : leur part cédée rejoint le canton de la base.
UPDATE t248 t SET canton = u.unit_id FROM unit u
 WHERE t.canton IS NULL AND u.niveau = 'canton' AND u.dep = '08' AND u.nom = t.nom;

DROP TABLE IF EXISTS t248_geom;
CREATE TEMP TABLE t248_geom AS
WITH france AS (
    SELECT ST_Union(geom) AS g FROM snapshot_geom_anr('1815-06-01', 'canton')
     WHERE dep IN ('02', '08', '55', '59') AND unit_id NOT LIKE 'C08-%'),
morceau AS (
    SELECT t.atom_id, (ST_Dump(ST_Difference(ST_GeomFromText(t.wkt, 2154), f.g))).geom AS g
      FROM t248 t, france f)
SELECT atom_id, ST_Multi(ST_Union(g)) AS geom FROM morceau
 WHERE ST_Area(g) > 200000 GROUP BY atom_id;     -- sous 20 ha : miettes de lisière

\echo '=== Les parts cédées (attendu : 10 lignes, 2 367 km² en tout ; 9 à Rocroi, 1 à Sedan)'
SELECT t.nom, t.canton, t.college, round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2
  FROM t248 t LEFT JOIN t248_geom g USING (atom_id) ORDER BY t.college, t.nom;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t248_geom) <> 10 OR EXISTS (SELECT 1 FROM t248 WHERE canton IS NULL)
       OR (SELECT sum(ST_Area(geom)) / 1e6 FROM t248_geom) NOT BETWEEN 2340 AND 2390 THEN
        RAISE EXCEPTION '248 : 10 parts et 2 367 km² attendus.';
    END IF;
    IF (SELECT count(*) FROM unit WHERE unit_id IN ('08-Rocroi@1815', '08-Sedan@1815')) <> 2 THEN
        RAISE EXCEPTION '248 : collèges de 1815 absents — `106` a-t-il été joué ?';
    END IF;
END $$;
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('atlas_1815', 'avant_1945.sql § 248', 'croquis de l''atlas Gaudillère (p. 120) numérisé : cantons cédés en 1815')
ON CONFLICT (source) DO NOTHING;
-- Tracée même déjà posée : le dernier retiré de `248` et `250` l'enlève.
INSERT INTO p248_trace (quoi, cle) VALUES ('source', 'atlas_1815');
WITH i AS (
    INSERT INTO atom (atom_id, cassini, fraction) SELECT atom_id, atom_id, false FROM t248 RETURNING atom_id)
INSERT INTO p248_trace (quoi, cle) SELECT 'atome', atom_id FROM i;
INSERT INTO atom_geom (atom_id, geom, source) SELECT atom_id, geom, 'atlas_1815' FROM t248_geom;
WITH i AS (
    INSERT INTO unit (unit_id, niveau, dep, nom)
    SELECT canton, 'canton', '08', nom FROM t248 WHERE canton LIKE 'C08-%' RETURNING unit_id)
INSERT INTO p248_trace (quoi, cle) SELECT 'unit', unit_id FROM i;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT canton, nom, DATE '1815-01-01', DATE '1816-01-01' FROM t248 WHERE canton LIKE 'C08-%';
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, canton, 'canton', DATE '1815-01-01', DATE '1816-01-01' FROM t248
UNION ALL
SELECT atom_id, college, 'circo', DATE '1815-01-01', DATE '1816-01-01' FROM t248;
\echo '=== Trace (attendu : 10 atomes, 8 unités, 1 source)'
SELECT quoi, count(*) FROM p248_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 248
\endif

-- ═══════════════════════════════════════════════════════════
-- § 249 — Lisieux partagée entre les deux circonscriptions de 1919-1924
-- ═══════════════════════════════════════════════════════════
\if :_e249
-- ============================================================================
-- histgis — avant_1945.sql § 249 (23 décembre 2026)
--
--   psql -d histgis -v etape=249 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=249 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=249 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : de 1919 à 1924, Lisieux-1 est dans la 1re
-- circonscription du Calvados et Lisieux-2 dans la 2e.
--
-- LE DÉFAUT. La ville entière était dans « Lisieux () » (L1480@1919), unité
-- fictive qui ne contient qu'elle. Les communes rurales confirment le partage :
-- celles du canton 1421 sont en Calvados-1, celles du 1422 en Calvados-2.
--
-- CE QUI EST POSÉ. Les fractions des deux cantons, déjà en base et déjà
-- coupées à ces dates (ligne `14366-1875-ilot`, une hypothèse), reçoivent la
-- circonscription à la place de la commune. L'unité L1480@1919 reste, vide.
-- Dès 1924, la liste est départementale : la commune redevient entière.
--
-- Réversible : `p249_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p249_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'retire')),
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    niveau text NOT NULL, unit_id text NOT NULL,
    valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
DELETE FROM membership m USING p249_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.membership_id;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p249_trace WHERE quoi = 'retire';
DELETE FROM p249_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t249;
CREATE TEMP TABLE t249 AS
SELECT 'retire'::text AS quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to
  FROM membership
 WHERE atom_id = '19690' AND niveau = 'circo' AND unit_id = 'L1480@1919';
INSERT INTO t249
SELECT 'pose', NULL, v.atom_id, 'circo', v.unit_id, DATE '1919-01-01', DATE '1924-01-01'
  FROM (VALUES
    ('19690#1421', 'L1401@1919'),
    ('19690#1422', 'L1402@1919')
  ) v(atom_id, unit_id)
 WHERE EXISTS (SELECT 1 FROM t249);

\echo '=== Ce qui change (attendu : 1 retrait, 2 poses ; rien à blanc si c''est déjà fait)'
SELECT quoi, atom_id, niveau, unit_id, valid_from, valid_to FROM t249 ORDER BY 1 DESC, 2;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t249 WHERE quoi = 'retire'
           AND valid_from = DATE '1919-01-01' AND valid_to = DATE '1924-01-01') <> 1
       OR (SELECT count(*) FROM t249) <> 3 THEN
        RAISE EXCEPTION '249 : 1 retrait (1919-1924) et 2 poses attendus';
    END IF;
END $$;
DELETE FROM membership m USING t249 t
 WHERE t.quoi = 'retire' AND m.membership_id = t.membership_id;
INSERT INTO p249_trace (quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
SELECT quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to
  FROM t249 WHERE quoi = 'retire';
WITH n AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t249 WHERE quoi = 'pose'
    RETURNING membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
INSERT INTO p249_trace (quoi, membership_id, atom_id, niveau, unit_id, valid_from, valid_to)
SELECT 'pose', membership_id, atom_id, niveau, unit_id, valid_from, valid_to FROM n;
\echo '=== Trace'
SELECT quoi, count(*) FROM p249_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 249
\endif

-- ═══════════════════════════════════════════════════════════
-- § 250 — les cantons du Bas-Rhin cédés en novembre 1815
-- ═══════════════════════════════════════════════════════════
\if :_e250
-- ============================================================================
-- histgis — avant_1945.sql § 250 (23 décembre 2026)
--
--   psql -d histgis -v etape=250 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=250 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=250 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : même correction que pour les Ardennes (`§ 248`).
--
-- LA SOURCE. Gaudillère, p. 498 (photo 62), carte « 1815 » : Landau, Candel et
-- Bergzabern, cédés par le traité du 20 novembre 1815, votent au collège de
-- Wissembourg. Les cantons de Lauterbourg et de Wissembourg débordaient aussi
-- au nord de la Lauter.
--
-- LE CHOIX, LES FORMES, LES ATOMES : voir `§ 248`. Écart médian du calage sur
-- les cantons français : 181 m, 9 sur 10 sous 582 m ; les chefs-lieux tombent
-- dans leur canton. Croquis à remplacer si l'on obtient les communes.
--
-- Nord et Moselle : même cas, voir `§ 255`.
--
-- Réversible : `p250_trace`. Rejouable. Après `106` et `107` ; pour rejouer
-- l'un d'eux sur le 67, défaire `250` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p250_trace (
    quoi text NOT NULL CHECK (quoi IN ('atome', 'unit', 'source')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
-- Rattachements et formes partent avec l'atome, les versions avec l'unité.
DELETE FROM atom a USING p250_trace t WHERE t.quoi = 'atome' AND a.atom_id = t.cle;
DELETE FROM unit u USING p250_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
DELETE FROM atom_geom_source s USING p250_trace t WHERE t.quoi = 'source' AND s.source = t.cle
   AND NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.source = s.source);     -- partagée avec `248`
DELETE FROM p250_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t250;
CREATE TEMP TABLE t250 (atom_id text, nom text, canton text, college text, wkt text);
INSERT INTO t250 VALUES
    ('C1815-Landau', 'Landau', 'C67-Landau', '67-Wissembourg@1815',
     'POLYGON((1067162 6911091,1067297 6911589,1067504 6911832,1067810 6911984,1068010 6912546,1068355 6912974,1069369 6913338,1069608 6913347,1070003 6913250,1070267 6913293,1069925 6914337,1069892 6914661,1069974 6915023,1070236 6915340,1071425 6915976,1072126 6915767,1072615 6915931,1073295 6916045,1073610 6916005,1073915 6916087,1074919 6915794,1075159 6915578,1075266 6915343,1075303 6915041,1075208 6914442,1074859 6913893,1074806 6913711,1075138 6912525,1075277 6912257,1075353 6912204,1075838 6912223,1076134 6912151,1076541 6911851,1077166 6911235,1077941 6911027,1078738 6911070,1079498 6910992,1080425 6910998,1080862 6911396,1081210 6911569,1081701 6911565,1082371 6911668,1082986 6912028,1083781 6912015,1084208 6911962,1084663 6911798,1084817 6911623,1085019 6911143,1085288 6910820,1085392 6910584,1083393 6906592,1082134 6905092,1081391 6904542,1081052 6904504,1080587 6904654,1079456 6904777,1076083 6904956,1074814 6904710,1073786 6903990,1073590 6904186,1072897 6906105,1072719 6908484,1072524 6909103,1072459 6909537,1071978 6910556,1071822 6910656,1071135 6910754,1069716 6910457,1068979 6910413,1068360 6910523,1067162 6911091))'),
    ('C1815-Candel', 'Candel', 'C67-Candel', '67-Wissembourg@1815',
     'POLYGON((1073786 6903990,1074814 6904710,1076083 6904956,1079456 6904777,1080587 6904654,1081052 6904504,1081391 6904542,1082134 6905092,1083393 6906592,1085392 6910584,1085808 6910518,1086446 6910144,1087088 6910067,1087355 6909816,1087441 6909579,1087350 6909058,1087012 6908457,1087414 6907113,1087841 6906698,1088611 6906345,1088938 6906024,1089084 6905701,1088995 6905206,1088751 6904750,1088752 6903753,1088868 6903315,1089201 6902567,1089400 6901652,1089327 6900975,1089354 6900453,1089202 6899788,1088858 6899364,1088450 6899187,1088112 6898201,1087679 6897798,1087462 6897258,1087325 6897076,1086791 6896768,1086561 6895992,1086091 6895441,1086143 6895273,1086538 6895113,1086772 6894898,1086926 6894582,1086923 6893927,1087106 6893068,1087161 6892218,1087081 6891922,1086783 6891582,1086373 6891795,1085821 6891904,1085346 6891870,1085119 6891759,1084391 6892585,1083743 6892575,1083361 6892679,1082438 6893051,1082125 6893242,1081492 6893397,1080824 6893436,1080361 6893584,1078931 6893836,1076453 6894451,1075864 6894318,1071250 6890637,1069667 6889700,1069790 6890385,1069814 6891102,1069898 6891394,1069874 6892093,1070299 6893241,1070452 6893839,1070583 6896248,1070450 6897033,1070241 6897430,1071262 6898525,1072084 6899557,1072384 6901136,1072757 6901782,1073645 6903065,1073786 6903990))'),
    ('C1815-Bergzabern', 'Bergzabern', 'C67-Bergzabern', '67-Wissembourg@1815',
     'POLYGON((1060271 6896396,1060380 6896480,1060574 6897165,1060545 6897328,1060365 6897544,1060242 6897825,1060272 6898184,1060368 6898467,1060815 6898919,1061161 6900330,1061388 6900615,1062403 6901280,1062379 6901396,1061882 6901953,1061744 6902390,1061882 6903006,1062059 6903461,1062802 6904199,1062993 6905076,1063198 6905321,1063486 6905488,1063676 6905933,1063882 6906176,1064107 6906274,1064356 6906238,1064606 6906308,1065216 6906305,1065295 6906356,1065431 6906664,1065701 6906911,1065984 6907020,1066414 6906995,1066919 6907333,1067836 6907657,1067505 6908321,1065867 6907564,1065644 6907506,1065462 6907551,1065122 6907790,1064717 6908243,1064505 6908569,1064328 6909013,1064392 6909495,1064563 6909710,1064779 6909821,1065812 6909914,1066236 6909839,1066721 6910505,1066884 6910852,1067162 6911091,1068360 6910523,1068979 6910413,1069716 6910457,1071135 6910754,1071822 6910656,1071978 6910556,1072459 6909537,1072524 6909103,1072719 6908484,1072897 6906105,1073590 6904186,1073786 6903990,1073645 6903065,1072757 6901782,1072384 6901136,1072084 6899557,1071262 6898525,1070241 6897430,1068916 6897603,1067865 6897530,1064483 6896828,1062816 6896639,1061890 6896444,1061578 6896468,1061239 6896305,1060889 6895888,1060755 6895831,1060662 6895856,1060521 6896120,1060271 6896396))'),
    ('C1815-Lauterbourg', 'Lauterbourg', NULL, '67-Wissembourg@1815',
     'POLYGON((1086783 6891582,1086714 6891337,1086442 6890973,1086415 6890831,1086803 6890018,1087569 6889815,1087768 6889629,1087864 6889337,1087760 6888884,1087626 6888701,1087192 6888553,1085779 6888687,1085500 6888150,1084821 6887795,1084635 6887106,1084444 6886853,1083465 6886531,1083226 6886260,1082965 6886133,1082749 6886132,1082407 6886263,1081255 6886057,1081028 6885960,1080703 6885708,1080080 6884890,1079871 6885078,1079368 6885319,1078774 6885877,1078173 6885732,1077368 6885722,1077064 6885638,1075824 6885754,1075144 6885921,1074570 6886293,1074136 6886478,1073401 6886578,1072876 6886721,1072586 6886655,1072151 6886688,1071720 6886805,1071087 6887178,1070496 6887386,1069806 6887762,1069471 6888071,1069232 6888428,1069039 6888988,1069667 6889700,1071250 6890637,1075864 6894318,1076453 6894451,1078931 6893836,1080361 6893584,1080824 6893436,1081492 6893397,1082125 6893242,1082438 6893051,1083361 6892679,1083743 6892575,1084391 6892585,1085119 6891759,1085346 6891870,1085821 6891904,1086373 6891795,1086783 6891582))'),
    ('C1815-Wissembourg', 'Wissembourg', NULL, '67-Wissembourg@1815',
     'POLYGON((1070241 6897430,1070450 6897033,1070583 6896248,1070452 6893839,1070299 6893241,1069874 6892093,1069898 6891394,1069814 6891102,1069790 6890385,1069667 6889700,1069039 6888988,1068239 6889374,1066578 6889707,1065479 6890377,1065162 6890488,1064269 6890253,1063774 6890292,1063344 6890412,1062977 6890612,1062168 6891357,1061662 6892188,1061044 6892583,1060944 6892568,1060630 6892185,1060225 6891881,1059775 6891680,1059401 6891611,1058986 6891624,1058554 6891744,1058187 6891945,1057781 6892296,1057303 6891924,1056896 6891744,1056522 6891675,1056106 6891688,1055674 6891808,1055306 6892009,1054493 6892756,1054251 6893115,1054073 6893555,1053997 6893994,1054032 6894233,1054181 6894132,1054629 6893368,1055252 6893119,1055404 6893115,1055872 6894223,1056310 6894682,1056948 6894878,1058908 6894526,1059179 6894937,1059626 6896065,1059863 6896340,1060142 6896449,1060271 6896396,1060521 6896120,1060662 6895856,1060755 6895831,1060889 6895888,1061239 6896305,1061578 6896468,1061890 6896444,1062816 6896639,1064483 6896828,1067865 6897530,1068916 6897603,1070241 6897430))');
-- Lauterbourg et Wissembourg existent déjà : leur part cédée rejoint le canton de la base.
UPDATE t250 t SET canton = u.unit_id FROM unit u
 WHERE t.canton IS NULL AND u.niveau = 'canton' AND u.dep = '67' AND u.nom = t.nom;

DROP TABLE IF EXISTS t250_geom;
CREATE TEMP TABLE t250_geom AS
WITH france AS (
    SELECT ST_Union(geom) AS g FROM snapshot_geom_anr('1815-06-01', 'canton')
     WHERE dep IN ('57', '67') AND unit_id NOT LIKE 'C67-%'),
morceau AS (
    SELECT t.atom_id, (ST_Dump(ST_Difference(ST_GeomFromText(t.wkt, 2154), f.g))).geom AS g
      FROM t250 t, france f)
SELECT atom_id, ST_Multi(ST_Union(g)) AS geom FROM morceau
 WHERE ST_Area(g) > 200000 GROUP BY atom_id;     -- sous 20 ha : miettes de lisière

\echo '=== Les parts cédées (attendu : 5 lignes, 589 km² en tout, toutes à Wissembourg)'
SELECT t.nom, t.canton, t.college, round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2
  FROM t250 t LEFT JOIN t250_geom g USING (atom_id) ORDER BY t.college, t.nom;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t250_geom) <> 5 OR EXISTS (SELECT 1 FROM t250 WHERE canton IS NULL)
       OR (SELECT sum(ST_Area(geom)) / 1e6 FROM t250_geom) NOT BETWEEN 589 - 15 AND 589 + 15 THEN
        RAISE EXCEPTION '250 : 5 parts et 589 km² attendus.';
    END IF;
    IF (SELECT count(*) FROM unit WHERE unit_id = '67-Wissembourg@1815') <> 1 THEN
        RAISE EXCEPTION '250 : collège de 1815 absent — `106` a-t-il été joué ?';
    END IF;
END $$;
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('atlas_1815', 'avant_1945.sql § 250', 'croquis de l''atlas Gaudillère (p. 498) numérisé : cantons cédés en 1815')
ON CONFLICT (source) DO NOTHING;
-- Tracée même déjà posée : le dernier retiré de `248` et `250` l'enlève.
INSERT INTO p250_trace (quoi, cle) VALUES ('source', 'atlas_1815');
WITH i AS (
    INSERT INTO atom (atom_id, cassini, fraction) SELECT atom_id, atom_id, false FROM t250 RETURNING atom_id)
INSERT INTO p250_trace (quoi, cle) SELECT 'atome', atom_id FROM i;
INSERT INTO atom_geom (atom_id, geom, source) SELECT atom_id, geom, 'atlas_1815' FROM t250_geom;
WITH i AS (
    INSERT INTO unit (unit_id, niveau, dep, nom)
    SELECT canton, 'canton', '67', nom FROM t250 WHERE canton LIKE 'C67-%' RETURNING unit_id)
INSERT INTO p250_trace (quoi, cle) SELECT 'unit', unit_id FROM i;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT canton, nom, DATE '1815-01-01', DATE '1816-01-01' FROM t250 WHERE canton LIKE 'C67-%';
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, canton, 'canton', DATE '1815-01-01', DATE '1816-01-01' FROM t250
UNION ALL
SELECT atom_id, college, 'circo', DATE '1815-01-01', DATE '1816-01-01' FROM t250;
\echo '=== Trace (attendu : 5 atomes, 3 unités , 1 source)'
SELECT quoi, count(*) FROM p250_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 250
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 251 — l'île d'Oléron dans la circonscription de La Rochelle, 1815-1831
-- ════════════════════════════════════════════════════════════════════════════
\if :_e251
-- ============================================================================
-- histgis — avant_1945.sql § 251 (23 décembre 2026)
--
--   psql -d histgis -v etape=251 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=251 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=251 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : l'île d'Oléron est rattachée à la circonscription de
-- La Rochelle (1815-1820), puis à la 1re (1820-1831).
--
-- LE DÉFAUT. La règle du 17 reprenait l'arrondissement de Marennes de 1876,
-- île comprise. Atlas p. 181-182 : sur les cartes de 1815, 1820-1821 et
-- 1821-1831, la flèche d'Oléron mène à La Rochelle ; elle ne va à Marennes
-- qu'à partir de 1831.
--
-- CE QUI EST POSÉ. Cantons du Château (1706) et de Saint-Pierre (1731), huit
-- atomes, trois périodes : 24 rattachements changent d'unité, sur place (pas
-- `106`, voir § 192). Après un rebuild, `106` lit la composition corrigée et
-- il n'y a rien à reclasser.
--
-- Réversible : `p251_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p251_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p251_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p251_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t251;
CREATE TEMP TABLE t251 AS
SELECT m.membership_id, m.atom_id, v.ancien, v.nouveau, m.unit_id AS actuel,
       m.valid_from, m.valid_to
FROM  (VALUES
    ('17-Marennes@1815', '17-La Rochelle@1815'),
    ('17-02@1820',       '17-01@1820'),
    ('17-02@1821',       '17-01@1821')
  ) v(ancien, nouveau)
JOIN   membership m ON m.niveau = 'circo' AND m.unit_id IN (v.ancien, v.nouveau)
WHERE  EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id IN ('1706', '1731') AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t251) <> 24
       OR (SELECT count(DISTINCT atom_id) FROM t251) <> 8 THEN
        RAISE EXCEPTION '251 : 24 rattachements sur 8 atomes attendus (à reclasser ou déjà à La Rochelle), trouvé %',
            (SELECT count(*) FROM t251);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (24, ou 0 si c''est déjà fait)'
SELECT atom_id, ancien, nouveau, valid_from, valid_to
  FROM t251 WHERE actuel = ancien ORDER BY valid_from, atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t251 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p251_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p251_trace;
\endif

\echo '=== Recette : circonscriptions de l''île, 1815-1848 (8 par période ; 17-05@1831 dès 1831)'
SELECT m.valid_from, m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.valid_from < DATE '1848-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t251)
 GROUP BY 1, 2 ORDER BY 1, 2;

\endif
-- fin du § 251
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 252 — le canton de Briec dans la 4e circonscription du Finistère, 1820-1831
-- ════════════════════════════════════════════════════════════════════════════
\if :_e252
-- ============================================================================
-- histgis — avant_1945.sql § 252 (23 décembre 2026)
--
--   psql -d histgis -v etape=252 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=252 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=252 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : en 1820-1831, Briec est dans la 4e.
--
-- LE DÉFAUT. La règle du 29 mettait le canton de Briec dans la 3e
-- (Châteaulin), avec Douarnenez et Pont-Croix.
--
-- CE QUI EST POSÉ. Canton 2906, deux atomes (Briec 5909, Langolen 18613) :
-- deux rattachements changent d'unité, sur place (pas `106`, voir § 192).
-- Edern est alors du canton de Pleyben et reste dans la 3e. Après un rebuild,
-- `106` lit la composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p252_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p252_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p252_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p252_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t252;
CREATE TEMP TABLE t252 AS
SELECT m.membership_id, m.atom_id, '29-03@1820'::text AS ancien,
       '29-04@1820'::text AS nouveau, m.unit_id AS actuel,
       m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'circo' AND m.unit_id IN ('29-03@1820', '29-04@1820')
  AND  EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '2906' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t252) <> 2
       OR (SELECT count(DISTINCT atom_id) FROM t252) <> 2 THEN
        RAISE EXCEPTION '252 : 2 rattachements sur 2 atomes attendus (à reclasser ou déjà dans la 4e), trouvé %',
            (SELECT count(*) FROM t252);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (2, ou 0 si c''est déjà fait)'
SELECT atom_id, ancien, nouveau, valid_from, valid_to
  FROM t252 WHERE actuel = ancien ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t252 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p252_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p252_trace;
\endif

\echo '=== Recette : atomes par circonscription en 1825 (68, 58, 93, 65 une fois posé)'
SELECT unit_id, count(*) FROM membership
 WHERE niveau = 'circo' AND unit_id LIKE '29-0_@1820' GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 252
\endif

-- ═══════════════════════════════════════════════════════════
-- § 254 — la Savoie en 1860 : les dix-huit collèges sardes
-- ═══════════════════════════════════════════════════════════
\if :_e254
-- ============================================================================
-- histgis — avant_1945.sql § 254 (23 décembre 2026)
--
--   psql -d histgis -v etape=254 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=254 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=254 -f sql/avant_1945.sql
--
-- La même correction que `247` (comté de Nice), demandée par Adrien pour la
-- Savoie et la Haute-Savoie.
--
-- LA SOURCE. Gaudillère, p. 545 et 546, carte « mars 1860 » : la loi sarde de
-- 1859 donne dix-huit députés au territoire des deux départements ; elle ne
-- sert qu'aux élections de mars 1860. (La p. 545 la date du 20 avril, la p. 105
-- du 20 novembre 1859.) Les circonscriptions françaises viennent du décret du
-- 14 novembre 1860, élections en décembre : elles partent maintenant de 1861.
--
-- LA LECTURE. La photo a été calée sur la trame communale (écart moyen de
-- 1,6 pixel) ; chaque commune prend le collège que le trait épais enferme. Les
-- collèges suivent les mandements sardes : `t254_exc` liste les communes qui
-- ne suivent pas leur canton français.
--
-- DEUX COLLÈGES À CHEVAL sur les deux départements : Ugine (Faverges est en
-- Haute-Savoie) et Aix (cinq communes d'Alby). La base range une unité par
-- département : deux unités chacun, « (partie) ».
-- Les cantons français dessinés en 1860 cèdent la place aux mandements sardes : `309`.
--
-- Réversible : `p254_trace`. Rejouable. Après `106` (73 et 74) ; pour rejouer
-- `106` sur eux, défaire `254` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p254_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'unit', 'borne_membership', 'borne_version')),
    cle text NOT NULL, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p254_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.cle::bigint;
DELETE FROM unit u USING p254_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
UPDATE membership m SET valid_from = t.valid_from, valid_to = t.valid_to FROM p254_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle::bigint;
UPDATE unit_version v SET valid_from = t.valid_from, valid_to = t.valid_to FROM p254_trace t
 WHERE t.quoi = 'borne_version' AND v.unit_version_id = t.cle::bigint;
DELETE FROM p254_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t254_unit, t254_canton, t254_exc, t254_com;
CREATE TEMP TABLE t254_unit (unit_id text, dep text, college text, nom text);
INSERT INTO t254_unit VALUES
    ('73-Aiguebelle@1860', '73', 'Aiguebelle', 'Savoie sarde — collège d''Aiguebelle'),
    ('73-Aix@1860', '73', 'Aix', 'Savoie sarde — collège d''Aix (partie)'),
    ('73-Albertville@1860', '73', 'Albertville', 'Savoie sarde — collège d''Albertville'),
    ('73-Chambery@1860', '73', 'Chambery', 'Savoie sarde — collège de Chambéry'),
    ('73-Moutiers@1860', '73', 'Moutiers', 'Savoie sarde — collège de Moûtiers'),
    ('73-Pont-de-Beauvoisin@1860', '73', 'Pont-de-Beauvoisin', 'Savoie sarde — collège du Pont-de-Beauvoisin'),
    ('73-Saint-Jean-de-Maurienne@1860', '73', 'Saint-Jean-de-Maurienne', 'Savoie sarde — collège de Saint-Jean-de-Maurienne'),
    ('73-Saint-Pierre-d''Albigny@1860', '73', 'Saint-Pierre-d''Albigny', 'Savoie sarde — collège de Saint-Pierre-d''Albigny'),
    ('73-Ugine@1860', '73', 'Ugine', 'Savoie sarde — collège d''Ugine (partie)'),
    ('73-Yenne@1860', '73', 'Yenne', 'Savoie sarde — collège de Yenne'),
    ('74-Aix@1860', '74', 'Aix', 'Savoie sarde — collège d''Aix (partie)'),
    ('74-Annecy@1860', '74', 'Annecy', 'Savoie sarde — collège d''Annecy'),
    ('74-Bonneville@1860', '74', 'Bonneville', 'Savoie sarde — collège de Bonneville'),
    ('74-Cluses@1860', '74', 'Cluses', 'Savoie sarde — collège de Cluses'),
    ('74-Evian@1860', '74', 'Evian', 'Savoie sarde — collège d''Évian'),
    ('74-Rumilly@1860', '74', 'Rumilly', 'Savoie sarde — collège de Rumilly'),
    ('74-Saint-Jeoire@1860', '74', 'Saint-Jeoire', 'Savoie sarde — collège de Saint-Jeoire'),
    ('74-Saint-Julien@1860', '74', 'Saint-Julien', 'Savoie sarde — collège de Saint-Julien'),
    ('74-Thonon@1860', '74', 'Thonon', 'Savoie sarde — collège de Thonon'),
    ('74-Ugine@1860', '74', 'Ugine', 'Savoie sarde — collège d''Ugine (partie)');
-- Le collège de chaque canton français…
CREATE TEMP TABLE t254_canton (canton text, college text);
INSERT INTO t254_canton VALUES
    ('7301', 'Aiguebelle'), ('7302', 'Moutiers'), ('7303', 'Aix'),
    ('7304', 'Aix'), ('7305', 'Albertville'), ('7306', 'Ugine'),
    ('7307', 'Moutiers'), ('7308', 'Moutiers'), ('7309', 'Chambery'),
    ('7310', 'Chambery'), ('7311', 'Aiguebelle'), ('7312', 'Aiguebelle'),
    ('7313', 'Saint-Pierre-d''Albigny'), ('7314', 'Pont-de-Beauvoisin'), ('7315', 'Albertville'),
    ('7316', 'Saint-Jean-de-Maurienne'), ('7317', 'Saint-Jean-de-Maurienne'), ('7318', 'Saint-Pierre-d''Albigny'),
    ('7319', 'Yenne'), ('7320', 'Moutiers'), ('7321', 'Pont-de-Beauvoisin'),
    ('7322', 'Saint-Pierre-d''Albigny'), ('7323', 'Yenne'), ('7324', 'Pont-de-Beauvoisin'),
    ('7325', 'Saint-Jean-de-Maurienne'), ('7326', 'Saint-Jean-de-Maurienne'), ('7327', 'Saint-Pierre-d''Albigny'),
    ('7328', 'Ugine'), ('7329', 'Yenne'), ('7401', 'Evian'),
    ('7402', 'Rumilly'), ('7403', 'Annecy'), ('7404', 'Rumilly'),
    ('7405', 'Saint-Jeoire'), ('7406', 'Evian'), ('7407', 'Saint-Jeoire'),
    ('7408', 'Bonneville'), ('7409', 'Cluses'), ('7410', 'Cluses'),
    ('7411', 'Saint-Julien'), ('7412', 'Thonon'), ('7413', 'Evian'),
    ('7414', 'Ugine'), ('7415', 'Saint-Julien'), ('7416', 'Bonneville'),
    ('7417', 'Bonneville'), ('7418', 'Rumilly'), ('7419', 'Cluses'),
    ('7420', 'Saint-Jeoire'), ('7421', 'Saint-Julien'), ('7422', 'Cluses'),
    ('7423', 'Cluses'), ('7424', 'Rumilly'), ('7425', 'Saint-Jeoire'),
    ('7426', 'Annecy'), ('7427', 'Thonon'), ('7428', 'Saint-Julien');
-- … et les communes qui ne le suivent pas.
CREATE TEMP TABLE t254_exc (insee text, college text);
INSERT INTO t254_exc VALUES
    ('74002', 'Aix'),
    ('74006', 'Annecy'),
    ('74010', 'Annecy'),
    ('74017', 'Rumilly'),
    ('74051', 'Annecy'),
    ('74054', 'Aix'),
    ('74071', 'Rumilly'),
    ('74075', 'Rumilly'),
    ('74077', 'Rumilly'),
    ('74097', 'Aix'),
    ('74109', 'Rumilly'),
    ('74139', 'Thonon'),
    ('74140', 'Thonon'),
    ('74142', 'Aix'),
    ('74233', 'Aix'),
    ('74259', 'Bonneville'),
    ('74261', 'Thonon'),
    ('74291', 'Rumilly'),
    ('74293', 'Saint-Jeoire');

CREATE TEMP TABLE t254_com AS
SELECT m.membership_id, m.atom_id, left(m.unit_id, 2) AS dep, m.valid_from, m.valid_to,
       (SELECT u.unit_id FROM t254_unit u
         WHERE u.dep = left(m.unit_id, 2) AND u.college = coalesce(x.college, c.college)) AS unit_id
  FROM membership m
  JOIN atom a ON a.atom_id = m.atom_id
  LEFT JOIN membership k ON k.atom_id = m.atom_id AND k.niveau = 'canton'
                        AND k.periode @> DATE '1860-06-01'
  LEFT JOIN t254_canton c ON c.canton = k.unit_id
  LEFT JOIN t254_exc x ON x.insee = a.insee_geofla
 WHERE m.unit_id IN ('73-01@1860', '73-02@1860', '74-01@1860', '74-02@1860')
   AND m.valid_from = DATE '1860-01-01';

\echo '=== Les collèges (attendu : 20 unités, 635 lignes, aucune sans collège ; vide à blanc si c''est déjà fait)'
SELECT unit_id, count(*) FROM t254_com GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t254_com) <> 635 OR EXISTS (SELECT 1 FROM t254_com WHERE unit_id IS NULL)
       OR (SELECT count(DISTINCT unit_id) FROM t254_com) <> 20 THEN
        RAISE EXCEPTION '254 : 635 lignes attendues, toutes dans un des 20 morceaux de collège.';
    END IF;
END $$;
INSERT INTO p254_trace (quoi, cle, valid_from, valid_to)
SELECT 'borne_membership', membership_id::text, valid_from, valid_to FROM t254_com;
INSERT INTO p254_trace (quoi, cle, valid_from, valid_to)
SELECT 'borne_version', unit_version_id::text, valid_from, valid_to FROM unit_version
 WHERE unit_id IN ('73-01@1860', '73-02@1860', '74-01@1860', '74-02@1860')
   AND valid_from = DATE '1860-01-01';
UPDATE membership m SET valid_from = DATE '1861-01-01' FROM p254_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle::bigint;
UPDATE unit_version v SET valid_from = DATE '1861-01-01' FROM p254_trace t
 WHERE t.quoi = 'borne_version' AND v.unit_version_id = t.cle::bigint;
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'circo', dep, split_part(unit_id, '@', 1), 'uninominal', 1860, nom, false FROM t254_unit;
INSERT INTO p254_trace (quoi, cle) SELECT 'unit', unit_id FROM t254_unit;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT unit_id, nom, DATE '1860-01-01', DATE '1861-01-01' FROM t254_unit;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', DATE '1860-01-01', DATE '1861-01-01' FROM t254_com
    RETURNING membership_id)
INSERT INTO p254_trace (quoi, cle) SELECT 'pose', membership_id::text FROM i;
\echo '=== Trace (attendu : 635 poses, 20 unités, 635 et 4 bornes)'
SELECT quoi, count(*) FROM p254_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 254
\endif

-- ═══════════════════════════════════════════════════════════
-- § 255 — les cantons du Nord et de la Moselle cédés en novembre 1815
-- ═══════════════════════════════════════════════════════════
\if :_e255
-- ============================================================================
-- histgis — avant_1945.sql § 255 (23 décembre 2026)
--
--   psql -d histgis -v etape=255 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=255 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=255 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : même correction que `§ 248` et `§ 250`.
--
-- LA SOURCE. Gaudillère, cartes « 1815 » photographiées par Adrien
-- (photos/1815_1870/nord_1815_p430.jpg et moselle_1815.jpg).
--   Nord : Dour au collège de Douai ; Merbes-le-Château et Beaumont à Avesnes.
--   Moselle : Rellingen et Sarrelouis à Thionville ; Sarrebrück et Saint-Jean à
--   Sarreguemines. Sarrelouis a une enclave entre ces deux derniers (flèche).
-- Le nom « Rellingen » est celui de l'atlas.
--
-- LE CHOIX, LES FORMES, LES ATOMES : voir `§ 248`. Écart médian du calage sur
-- les cantons français : 162 m (Nord), 167 m (Moselle) ; 9 sur 10 sous 421 et
-- 653 m. La limite entre Beaumont et le Walcourt de `248` est commune : jouer
-- `248` avant. Croquis à remplacer si l'on obtient les communes.
--
-- Aucun canton resté français n'est étendu : l'atlas ne les fait déborder que de
-- l'épaisseur de son lissage (9 km² au plus, à Longwy et à Sierck).
--
-- Réversible : `p255_trace`. Rejouable. Après `106`, `107` et `248` ; pour
-- rejouer `106` ou `107` sur le 57 ou le 59, défaire `255` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p255_trace (
    quoi text NOT NULL CHECK (quoi IN ('atome', 'unit', 'source')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
-- Rattachements et formes partent avec l'atome, les versions avec l'unité.
DELETE FROM atom a USING p255_trace t WHERE t.quoi = 'atome' AND a.atom_id = t.cle;
DELETE FROM unit u USING p255_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
DELETE FROM atom_geom_source s USING p255_trace t WHERE t.quoi = 'source' AND s.source = t.cle
   AND NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.source = s.source);     -- partagée avec `248` et `250`
DELETE FROM p255_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t255;
CREATE TEMP TABLE t255 (atom_id text, dep text, nom text, canton text, college text, wkt text);
INSERT INTO t255 VALUES
    ('C1815-Dour', '59', 'Dour', 'C59-Dour', '59-Douai@1815',
     'POLYGON((747016 7038662,747142 7038621,747568 7038204,747676 7037988,747611 7037541,747684 7037174,747822 7036973,748143 7036734,748519 7036668,748854 7036727,749314 7036638,750479 7036596,751832 7036349,754836 7035653,755763 7035536,757039 7034982,757636 7034232,757828 7033573,757985 7032649,758275 7032037,758599 7031575,759217 7030277,759404 7029733,759378 7029570,759480 7029179,759822 7028851,760475 7028680,760813 7028521,760984 7028357,761075 7028084,760583 7027567,760313 7027384,759719 7027125,759260 7027013,758831 7026763,758398 7026626,757909 7026558,756958 7026642,756386 7026785,755775 7026715,755099 7026803,753772 7026365,753607 7026082,753663 7025641,753609 7025085,753389 7024191,753095 7023643,752513 7023040,751013 7022266,750412 7022067,749972 7022006,749530 7022042,748964 7022192,748379 7022494,747921 7022932,747389 7023866,746824 7024477,746066 7025577,745914 7026050,745879 7026415,745513 7027066,745380 7027501,745305 7028055,745343 7028556,744850 7029361,744654 7030244,744746 7031192,744863 7031635,745134 7032150,745444 7032518,745694 7033110,745749 7033430,745705 7033709,745749 7034162,745694 7034389,745732 7034610,745570 7035185,745455 7036373,745546 7037078,745742 7037555,745947 7037858,746336 7038262,747016 7038662))'),
    ('C1815-Merbes-le-Château', '59', 'Merbes-le-Château', 'C59-Merbes-le-Château', '59-Avesnes@1815',
     'POLYGON((782430 7016233,781929 7016328,780943 7016364,780511 7016474,779977 7016760,779584 7017139,779205 7017874,779050 7018958,778640 7019489,778354 7020095,778213 7020855,778155 7021702,777672 7022101,776546 7022334,775898 7022675,775310 7023306,775139 7023637,774927 7024324,774032 7024860,773517 7025341,772908 7025668,772258 7026293,771749 7027238,771587 7027865,771341 7028404,771347 7028520,771595 7028505,772003 7028608,772326 7028904,772553 7029292,772770 7029358,772992 7029527,773526 7029622,773986 7030061,774701 7030309,775765 7030881,776246 7031245,777660 7031920,780313 7031929,781119 7031698,782441 7030931,783298 7030527,783611 7030475,784714 7030548,785268 7030672,786316 7030699,786574 7030630,787056 7030175,787483 7029547,788742 7028097,789664 7026918,790136 7025548,790131 7024848,789782 7023264,788924 7021894,788766 7021331,788511 7021303,788150 7021102,786838 7019566,785052 7018597,784902 7018137,783867 7017102,782430 7016233),(776137 7025996,775771 7025854,775521 7025599,775433 7025408,775379 7024913,775597 7024233,775891 7023974,776280 7023889,776592 7023959,776818 7024126,777049 7024399,777138 7024793,777027 7025342,776933 7025527,776563 7025876,776137 7025996))'),
    ('C1815-Beaumont', '59', 'Beaumont', 'C59-Beaumont', '59-Avesnes@1815',
     'POLYGON((782430 7016233,783867 7017102,784902 7018137,785052 7018597,786838 7019566,788150 7021102,788511 7021303,788766 7021331,788881 7021000,789519 7019978,789730 7019353,790030 7019048,790409 7018956,790664 7018999,791855 7019489,792045 7018690,792244 7017320,792658 7016122,793824 7014704,796550 7012121,796905 7011709,797808 7009684,798235 7007499,798182 7007006,798027 7006445,797638 7005670,796430 7003935,794914 7002333,794175 7001841,793123 7001487,791286 7000136,789854 6999325,789179 6998825,788504 6998489,787753 6998334,786601 6998350,785847 6998453,785237 6998709,784424 6999426,784118 6999948,783752 7001534,783713 7002153,783014 7001898,782471 7001816,781596 7001850,781126 7001975,780631 7002242,779705 7003127,779200 7004062,779087 7004750,779313 7006821,779590 7007597,780201 7008327,780072 7009204,780101 7009631,780269 7010293,780553 7010843,780822 7011668,780557 7012503,780489 7012997,780593 7013771,780975 7014557,781386 7014987,782176 7015544,782430 7016233))'),
    ('C1815-Rellingen', '57', 'Rellingen', 'C57-Rellingen', '57-Thionville@1815',
     'POLYGON((972775 6924367,972622 6924065,972059 6923480,971065 6922629,970770 6922017,970658 6921289,970720 6920840,970682 6920606,970917 6919068,971102 6918487,971012 6918130,970673 6917725,970357 6917520,967422 6916100,965967 6915521,965648 6915321,964463 6914103,964305 6914029,963698 6914409,963065 6914997,962475 6915334,962027 6915758,961685 6916291,961245 6916427,960755 6916687,959949 6917270,959500 6917689,959099 6918334,958756 6919215,958249 6919750,957898 6919974,957303 6920533,956913 6921186,956708 6921795,956631 6922297,956764 6923713,956897 6924140,957175 6924650,957566 6925056,957916 6925279,957948 6925371,957506 6925905,956663 6926319,955538 6927317,955149 6927965,955008 6928403,954959 6928803,954983 6929236,955097 6929679,955568 6930503,955867 6931377,956145 6931886,956321 6931981,956770 6931809,957020 6931485,957766 6930799,958824 6930610,959458 6929980,959686 6929865,959968 6929823,960634 6930012,961317 6930368,961810 6930790,962130 6930874,962482 6930771,962919 6930460,963253 6930400,963707 6930455,964021 6930369,965153 6929543,965488 6929483,965769 6929533,966239 6929448,966564 6929517,966936 6929833,967106 6930283,967508 6930848,967597 6931797,967538 6932072,967288 6932402,966998 6932571,966662 6932619,965906 6932386,965580 6932455,964768 6933140,964673 6933378,964833 6933929,965160 6934562,965322 6934742,966463 6935283,966711 6935550,966911 6936080,967101 6936290,967801 6936579,968240 6937000,968540 6937105,969197 6936850,969704 6936847,969925 6936781,970358 6936288,970755 6935992,971144 6935928,971432 6935986,972129 6935883,972387 6935796,972877 6935418,973162 6935376,973477 6935433,973874 6935785,974154 6936740,975145 6938146,975371 6938380,975578 6938466,975946 6938417,976374 6937974,976557 6937336,976882 6936848,976810 6936567,976189 6935979,975795 6935457,975089 6935167,974819 6934918,974512 6934317,973993 6933636,973631 6932920,973453 6932753,973035 6932586,972518 6932068,972175 6931887,971843 6931531,971653 6930934,971475 6930767,971025 6930576,970799 6930342,970710 6930148,970670 6929870,970729 6929595,971002 6929227,971074 6929023,970837 6928212,970959 6927705,970890 6927235,970951 6926927,971068 6926751,971692 6926212,972133 6924891,972582 6924465,972775 6924367))'),
    ('C1815-Sarrelouis', '57', 'Sarrelouis', 'C57-Sarrelouis', '57-Thionville@1815',
     'MULTIPOLYGON(((981587 6915908,981437 6916354,981361 6916691,981445 6916999,981889 6917535,982742 6917694,983030 6917690,983437 6917568,984388 6917104,985724 6916793,986108 6916646,986766 6916178,987160 6915619,987125 6914757,986959 6914016,986739 6913605,986495 6913328,986068 6912437,985679 6912298,985279 6912426,984935 6912736,984779 6913057,984609 6913665,984466 6913880,983592 6914425,983316 6914683,982843 6915338,982519 6915486,981814 6915542,981587 6915908)),((964463 6914103,965648 6915321,965967 6915521,967422 6916100,970357 6917520,970673 6917725,971012 6918130,971102 6918487,970917 6919068,970682 6920606,970720 6920840,970658 6921289,970770 6922017,971065 6922629,972059 6923480,972622 6924065,972775 6924367,973888 6924151,974298 6923980,974553 6923649,974747 6922779,975133 6922403,975606 6922301,976592 6922479,977387 6922107,978539 6922041,978895 6921931,979025 6921826,979254 6921405,979478 6921158,978690 6920441,977739 6919710,976998 6919229,976854 6918918,976812 6918235,976887 6917720,976768 6917163,976580 6916892,976258 6916635,975283 6916151,975146 6916000,975034 6915732,975283 6915468,975688 6915289,976143 6915279,976934 6915076,978101 6914961,978506 6914838,979054 6914564,979292 6914330,979505 6913949,979268 6913389,979075 6913122,977560 6911410,977223 6911110,976668 6910792,976427 6910514,975782 6909108,975368 6908546,974451 6908177,973755 6908163,973332 6908262,972937 6908146,971929 6907586,970954 6907274,970285 6907179,969499 6906580,968367 6906029,967757 6906357,967122 6906953,966592 6907778,966429 6908264,966347 6908774,966366 6909627,966132 6910158,966022 6910757,965080 6911271,964696 6911646,964324 6912330,964171 6913103,964305 6914029,964463 6914103)))'),
    ('C1815-Sarrebrück', '57', 'Sarrebrück', 'C57-Sarrebrück', '57-Sarreguemines@1815',
     'POLYGON((979505 6913949,979967 6914022,980245 6914154,981259 6914885,981814 6915542,982519 6915486,982843 6915338,983316 6914683,983592 6914425,984466 6913880,984609 6913665,984779 6913057,984935 6912736,985279 6912426,985679 6912298,986068 6912437,986495 6913328,986739 6913605,986959 6914016,987125 6914757,987160 6915619,988528 6915697,989533 6915625,990073 6915669,991030 6915890,991307 6915830,991493 6915718,992057 6915088,992147 6914821,992122 6914732,991733 6914419,991694 6914288,992100 6912833,992097 6912572,991212 6911544,991296 6911224,991623 6910529,991929 6910358,993130 6910010,993897 6909962,994502 6910073,995341 6910085,995514 6910018,995594 6909736,995641 6908629,995539 6908217,995572 6907404,996323 6905127,996326 6904903,996136 6904347,995817 6903911,995165 6903445,993755 6902951,992451 6902699,991939 6904182,991486 6904326,990530 6904806,989494 6905683,988860 6905603,988389 6905648,987593 6905924,986961 6906427,986551 6906913,986426 6906949,985814 6906626,984473 6906193,984007 6906139,983383 6906200,983665 6905529,983818 6904781,983773 6904210,983658 6903756,983357 6903196,982795 6902600,982834 6902222,982743 6901525,982378 6900745,981885 6900252,980858 6899700,980321 6899531,979796 6899463,979088 6899402,978561 6899462,977690 6899775,977018 6899929,976248 6900345,975547 6900585,974379 6900357,973798 6900401,972964 6900240,972447 6900293,971688 6900474,970875 6900898,969268 6902538,968707 6903515,968310 6904480,968226 6905046,968367 6906029,969499 6906580,970285 6907179,970954 6907274,971929 6907586,972937 6908146,973332 6908262,973755 6908163,974451 6908177,975368 6908546,975782 6909108,976427 6910514,976668 6910792,977223 6911110,977560 6911410,979075 6913122,979268 6913389,979505 6913949))'),
    ('C1815-Saint-Jean', '57', 'Saint-Jean', 'C57-Saint-Jean', '57-Sarreguemines@1815',
     'POLYGON((979505 6913949,979292 6914330,979054 6914564,978506 6914838,978101 6914961,976934 6915076,976143 6915279,975688 6915289,975283 6915468,975034 6915732,975146 6916000,975283 6916151,976258 6916635,976580 6916892,976768 6917163,976887 6917720,976812 6918235,976854 6918918,976998 6919229,977739 6919710,978690 6920441,979478 6921158,980015 6921011,980300 6921065,980611 6921222,981020 6921623,981283 6921697,981506 6921631,981665 6921496,981964 6920727,982332 6920387,982655 6920241,982931 6920208,983217 6920263,983799 6920617,984248 6920760,984599 6920993,984927 6921077,985205 6921003,985741 6920594,986064 6920550,986720 6920639,987538 6920278,987876 6920221,988328 6920347,988679 6920637,989102 6921419,989353 6921747,989718 6921897,990125 6921835,990530 6921949,990817 6922244,990963 6922723,991157 6922936,992176 6923174,992853 6923893,993109 6923993,994417 6924249,995475 6924327,995863 6924181,996304 6923728,996542 6923610,996822 6923578,998089 6923800,998370 6923730,998562 6923624,999119 6923105,999242 6922825,999230 6922669,999357 6922258,1000029 6921674,1000150 6921439,1000101 6921189,999975 6920968,999936 6920652,1000000 6920371,1000228 6919894,1000115 6919609,999933 6919440,999756 6919377,999051 6919457,998537 6919315,998248 6919019,998153 6918619,998237 6918264,998616 6917742,998700 6917526,998654 6917248,998501 6916940,998474 6916669,998538 6916387,998879 6915825,999105 6915206,999041 6914764,998684 6914306,998644 6914023,998693 6913753,998800 6913558,999051 6913328,999472 6913150,999634 6913010,999881 6912294,999789 6911665,999618 6911091,999027 6910399,998912 6909942,999412 6907441,999181 6906561,999325 6906115,999720 6905785,1000169 6905693,1001121 6905729,1001357 6905681,1002157 6905395,1002413 6905228,1002676 6904945,1002733 6904776,1002653 6904528,1002034 6904139,1001818 6903887,1001669 6903404,1001378 6903108,1000937 6902895,1000704 6902659,1000614 6902460,1000574 6902175,1000653 6901845,1001180 6901158,1001571 6900317,1001208 6900104,1000759 6899955,1000598 6899200,1000317 6898669,999711 6898044,999214 6897714,998931 6897015,998329 6896332,997269 6895791,996763 6895641,996303 6895601,995631 6895694,995111 6895899,994776 6896108,994308 6896548,993959 6897108,993337 6898792,993245 6899425,993322 6900239,992771 6901260,992548 6902006,992451 6902699,993755 6902951,995165 6903445,995817 6903911,996136 6904347,996326 6904903,996323 6905127,995572 6907404,995539 6908217,995641 6908629,995594 6909736,995514 6910018,995341 6910085,994502 6910073,993897 6909962,993130 6910010,991929 6910358,991623 6910529,991296 6911224,991212 6911544,992097 6912572,992100 6912833,991694 6914288,991733 6914419,992122 6914732,992147 6914821,992057 6915088,991493 6915718,991307 6915830,991030 6915890,990073 6915669,989533 6915625,988528 6915697,987160 6915619,986766 6916178,986108 6916646,985724 6916793,984388 6917104,983437 6917568,983030 6917690,982742 6917694,981889 6917535,981445 6916999,981361 6916691,981437 6916354,981587 6915908,981814 6915542,981259 6914885,980245 6914154,979967 6914022,979505 6913949))');

DROP TABLE IF EXISTS t255_geom;
CREATE TEMP TABLE t255_geom AS
WITH france AS (
    SELECT ST_Union(geom) AS g FROM snapshot_geom_anr('1815-06-01', 'canton')
     WHERE dep IN ('02', '08', '54', '55', '57', '59', '62', '67')
       AND unit_id <> ALL (SELECT canton FROM t255)),
morceau AS (
    SELECT t.atom_id, (ST_Dump(ST_Difference(ST_GeomFromText(t.wkt, 2154), f.g))).geom AS g
      FROM t255 t, france f)
SELECT atom_id, ST_Multi(ST_Union(g)) AS geom FROM morceau
 WHERE ST_Area(g) > 500000 GROUP BY atom_id;     -- sous 50 ha : miettes de lisière

\echo '=== Les parts cédées (attendu : 7 lignes, 1 148 km² en tout)'
SELECT t.nom, t.canton, t.college, round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2
  FROM t255 t LEFT JOIN t255_geom g USING (atom_id) ORDER BY t.college, t.nom;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t255_geom) <> 7
       OR (SELECT sum(ST_Area(geom)) / 1e6 FROM t255_geom) NOT BETWEEN 1148 - 25 AND 1148 + 25 THEN
        RAISE EXCEPTION '255 : 7 parts et 1 148 km² attendus.';
    END IF;
    IF (SELECT count(*) FROM unit WHERE unit_id IN (SELECT college FROM t255)) <> 4 THEN
        RAISE EXCEPTION '255 : collèges de 1815 absents — `106` a-t-il été joué ?';
    END IF;
END $$;
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('atlas_1815', 'avant_1945.sql § 255', 'croquis de l''atlas Gaudillère numérisé : cantons cédés en 1815')
ON CONFLICT (source) DO NOTHING;
-- Tracée même déjà posée : le dernier retiré de `248`, `250` et `255` l'enlève.
INSERT INTO p255_trace (quoi, cle) VALUES ('source', 'atlas_1815');
WITH i AS (
    INSERT INTO atom (atom_id, cassini, fraction) SELECT atom_id, atom_id, false FROM t255 RETURNING atom_id)
INSERT INTO p255_trace (quoi, cle) SELECT 'atome', atom_id FROM i;
INSERT INTO atom_geom (atom_id, geom, source) SELECT atom_id, geom, 'atlas_1815' FROM t255_geom;
WITH i AS (
    INSERT INTO unit (unit_id, niveau, dep, nom)
    SELECT canton, 'canton', dep, nom FROM t255 RETURNING unit_id)
INSERT INTO p255_trace (quoi, cle) SELECT 'unit', unit_id FROM i;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT canton, nom, DATE '1815-01-01', DATE '1816-01-01' FROM t255;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, canton, 'canton', DATE '1815-01-01', DATE '1816-01-01' FROM t255
UNION ALL
SELECT atom_id, college, 'circo', DATE '1815-01-01', DATE '1816-01-01' FROM t255;
\echo '=== Trace (attendu : 7 atomes, 7 unités, 1 source)'
SELECT quoi, count(*) FROM p255_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 255
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 258 — le canton de Montbazon dans la 2e d'Indre-et-Loire, 1852-1869
-- ════════════════════════════════════════════════════════════════════════════
\if :_e258
-- ============================================================================
-- histgis — avant_1945.sql § 258 (23 décembre 2026)
--
--   psql -d histgis -v etape=258 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=258 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=258 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 23 décembre 2026) : de 1852 à 1869, Tours-Sud dans la 3e
-- circonscription, Montbazon dans la 2e.
--
-- LE DÉFAUT. Tours-Sud (3723) était déjà dans la 3e (saisie d'Adrien du
-- 25 octobre 2026). Montbazon (3714) y était aussi, par le « reste » de la règle
-- du 37. La page de l'atlas n'est plus dans `photos/` : non relue. Avec Montbazon
-- dans la 2e, les trois circonscriptions sont chacune d'un seul tenant.
--
-- CE QUI EST POSÉ. Quatorze rattachements changent d'unité, sur place (pas
-- `106`) : 37-03@1852 → 37-02@1852. Après un rebuild, `106` lit la composition
-- corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p258_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p258_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p258_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p258_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t258;
CREATE TEMP TABLE t258 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('37-03@1852', '37-02@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '3714' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t258) <> 14
       OR EXISTS (SELECT 1 FROM t258 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1869-01-01') THEN
        RAISE EXCEPTION '258 : 14 rattachements de 1852 à 1869 attendus, trouvé %',
            (SELECT count(*) FROM t258);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 2e (14, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t258 WHERE actuel = '37-03@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '37-02@1852'
      FROM t258 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '37-03@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p258_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '37-03@1852', '37-02@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p258_trace;
\endif

\echo '=== Recette : circonscription de Montbazon en 1860 (37-02@1852, 14 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1860-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t258)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 258
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 259 — la Loire : Saint-Héand en 1869, Saint-Étienne-1 et -2 de 1876 à 1893
-- ════════════════════════════════════════════════════════════════════════════
\if :_e259
-- ============================================================================
-- histgis — avant_1945.sql § 259 (23 décembre 2026)
--
--   psql -d histgis -v etape=259 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=259 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=259 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 23 décembre 2026) :
--   * 1869-1870 : le canton de Saint-Héand est dans la 1re, non dans la 2e ;
--   * 1876-1885 et 1889-1893 : la ville de Saint-Étienne (ses quatre cantons)
--     forme à elle seule Saint-Étienne-1 ; les autres communes de ces cantons
--     sont dans Saint-Étienne-2. Confirmé par Adrien : « la ville seule ».
--
-- LE DÉFAUT. Rochetaillée (29398) et Terrenoire (37261), absorbées par la ville
-- vers 1970, la suivaient dans la 1re dès 1876. Saint-Jean-Bonnefonds et La
-- Talaudière étaient déjà dans la 2e. L'unité s'appelait « Saint-Étienne (1-2) ».
--
-- CE QUI EST POSÉ. 9 + 4 rattachements changent d'unité, sur place ; un nom dans
-- `unit` et `unit_version`. Après un rebuild, `106` lit la composition corrigée :
-- il ne reste que les 4 et le nom.
--
-- Réversible : `p259_trace`, `p259_nom`. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p259_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p259_nom (unit_id text NOT NULL, ancien text NOT NULL, nouveau text NOT NULL);
UPDATE membership m SET unit_id = t.ancien
  FROM p259_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
UPDATE unit u SET nom = t.ancien FROM p259_nom t WHERE u.unit_id = t.unit_id AND u.nom = t.nouveau;
UPDATE unit_version u SET nom = t.ancien FROM p259_nom t WHERE u.unit_id = t.unit_id AND u.nom = t.nouveau;
DELETE FROM p259_trace;
DELETE FROM p259_nom;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t259;
CREATE TEMP TABLE t259 AS
SELECT m.membership_id, m.atom_id, '42-02@1869' AS ancien, '42-01@1869' AS nouveau,
       m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('42-02@1869', '42-01@1869')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '4228' AND c.periode && m.periode)
UNION ALL
SELECT m.membership_id, m.atom_id, 'U4205@1876', 'U4206@1876',
       m.unit_id, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('U4205@1876', 'U4206@1876')
   AND m.atom_id IN ('29398', '37261');

DO $$
BEGIN
    IF (SELECT count(*) FROM t259 WHERE ancien = '42-02@1869') <> 9
       OR (SELECT count(*) FROM t259 WHERE ancien = 'U4205@1876') <> 4 THEN
        RAISE EXCEPTION '259 : 9 et 4 rattachements attendus, trouvé % et %',
            (SELECT count(*) FROM t259 WHERE ancien = '42-02@1869'),
            (SELECT count(*) FROM t259 WHERE ancien = 'U4205@1876');
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (13, ou moins si c''est déjà fait)'
SELECT atom_id, ancien, nouveau, valid_from, valid_to
  FROM t259 WHERE actuel = ancien ORDER BY valid_from, atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t259 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p259_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;

INSERT INTO p259_nom
SELECT unit_id, nom, 'Saint-Étienne-1' FROM unit
 WHERE unit_id = 'U4205@1876' AND nom = 'Saint-Étienne (1-2)';
UPDATE unit u SET nom = t.nouveau FROM p259_nom t WHERE u.unit_id = t.unit_id AND u.nom = t.ancien;
UPDATE unit_version u SET nom = t.nouveau FROM p259_nom t WHERE u.unit_id = t.unit_id AND u.nom = t.ancien;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p259_trace) AS rattachements, (SELECT count(*) FROM p259_nom) AS noms;
\endif

\echo '=== Recette, une fois posé : 1869, 9 en 42-01 ; 1880 et 1890, un seul atome (la ville) en Saint-Étienne-1'
SELECT 1869 AS an, m.unit_id, u.nom, count(*) FROM membership m JOIN unit u USING (unit_id)
 WHERE m.membership_id IN (SELECT membership_id FROM t259 WHERE ancien = '42-02@1869') GROUP BY 2, 3
UNION ALL
SELECT d.an, m.unit_id, u.nom, count(*)
  FROM (VALUES (1880), (1890)) d(an)
  JOIN membership m ON m.unit_id = 'U4205@1876' AND m.periode @> make_date(d.an, 6, 1)
  JOIN unit u USING (unit_id) GROUP BY 1, 2, 3
 ORDER BY 1, 2;

\endif
-- fin du § 259
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 253 — le canton de Saujon dans la circonscription de Saintes, 1928-1940
-- ════════════════════════════════════════════════════════════════════════════
\if :_e253
-- ============================================================================
-- histgis — avant_1945.sql § 253 (23 décembre 2026)
--
--   psql -d histgis -v etape=253 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=253 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=253 -f sql/avant_1945.sql
--
-- LE DÉFAUT. Le canton de Saujon (1736) était dans Marennes (U1703@1928) de
-- 1928 à 1940. La loi du 21 juillet 1927 (JO du 22, p. 7552-7553) le met dans
-- Saintes. Les 39 autres cantons du département concordent avec elle, dont
-- Le Château et Saint-Pierre dans Marennes (§ 198).
--
-- D'OÙ IL VIENT. Des données d'origine, build/membership_circo.csv : chaque
-- reconstruction le ramène, et ce passage le corrige.
--
-- CE QUI EST POSÉ. Quatorze rattachements changent d'unité, sur place :
-- U1703@1928 → U1706@1928. Accord d'Adrien, 23 décembre 2026.
--
-- Réversible : `p253_trace` garde l'unité d'avant. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p253_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p253_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p253_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t253;
CREATE TEMP TABLE t253 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('U1703@1928', 'U1706@1928')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '1736' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t253) <> 14
       OR EXISTS (SELECT 1 FROM t253 WHERE valid_from <> DATE '1928-01-01'
                                        OR valid_to <> DATE '1941-01-01') THEN
        RAISE EXCEPTION '253 : 14 rattachements de 1928 à 1941 attendus, trouvé %',
            (SELECT count(*) FROM t253);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans Saintes (14, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t253 WHERE actuel = 'U1703@1928' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = 'U1706@1928'
      FROM t253 p
     WHERE m.membership_id = p.membership_id AND p.actuel = 'U1703@1928'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p253_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, 'U1703@1928', 'U1706@1928' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p253_trace;
\endif

\echo '=== Recette : circonscription de Saujon en 1934 (U1706@1928, 14 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1934-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t253)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 253
\endif

-- ═══════════════════════════════════════════════════════════
-- § 257 — Bordeaux 1928-1940 : le 5e canton partagé par la rue Sainte-Catherine
-- ═══════════════════════════════════════════════════════════
\if :_e257
-- ============================================================================
-- histgis — avant_1945.sql § 257 (23 décembre 2026)
--
--   psql -d histgis -v etape=257 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v atomes=1 -v etape=257 -f sql/avant_1945.sql    -- fractions seules, AVANT 98
--   psql -d histgis -1 -v appliquer=1 -v etape=257 -f sql/avant_1945.sql  -- après 123
--   psql -d histgis -1 -v defaire=1 -v etape=257 -f sql/avant_1945.sql    -- puis rejouer 98
--
-- LA SOURCE. Loi du 21 juillet 1927 (JO du 22), tableau, Gironde :
--   Bordeaux-1 : 1er canton (et Caudéran, partie rurale du 2e) ;
--   Bordeaux-2 : 4e canton et partie du 5e (16 508 habitants) ;
--   Bordeaux-3 : partie du 5e (19 275 habitants), 6e et 7e cantons ;
--   Bordeaux-4 : partie urbaine du 2e, et 3e canton.
-- La limite dans le 5e canton est la rue Sainte-Catherine : l'ouest en 2e,
-- l'est en 3e (note d'Adrien, `circo/partition_ville.csv`).
--
-- LE DÉFAUT. `123` ne coupe pas une fraction : le 5e canton entier était dans
-- « Bordeaux (1-2-3-4) » (U3380@1928), unité fictive.
--
-- CE QUI EST POSÉ. Le modèle d'Aix 2012 (`marseille.sql § 193`) : une fraction
-- par circonscription (`4923#c28-1` à `-4`), au seul niveau circo, et sept
-- lignes de circo (`33063-c28-*`, `cartes/coupes_ville_circo.csv`) : les six
-- limites de canton reprises, plus la rue Sainte-Catherine. Les sept fractions
-- cantonales perdent leur circonscription de 1928-1941 (gardée dans
-- `p257_retire`) et gardent leur canton.
--
-- REJOUER `123` SEUL : défaire `257` d'abord, le rejouer ensuite.
-- Réversible, rejouable : `p257_trace`, `p257_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p257_trace (
    quoi text NOT NULL CHECK (quoi IN ('atom', 'membership')),
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p257_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t257;
CREATE TEMP TABLE t257 (atom_id text, unit_id text, nom text);
INSERT INTO t257 VALUES
    ('4923#c28-1', 'U3303@1928', 'Bordeaux-1'),
    ('4923#c28-2', 'U3304@1928', 'Bordeaux-2'),
    ('4923#c28-3', 'U3305@1928', 'Bordeaux-3'),
    ('4923#c28-4', 'U33V4@1928', 'Bordeaux-4');

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p257_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p257_trace WHERE quoi = 'membership';
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p257_retire;
DELETE FROM p257_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
DELETE FROM atom a USING p257_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p257_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

-- Les fractions, avant `98` : leurs ancres ont une clé étrangère. Un rejeu ne
-- les retire pas, leurs ancres partiraient avec.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla
      FROM t257 f JOIN atom a ON a.atom_id = '4923#3312'
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p257_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t257 f JOIN atom_geom g ON g.atom_id = '4923#3312'
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\endif

\if :{?atomes}
\echo '=== Fractions seules (attendu : 4)'
SELECT count(*) FROM atom WHERE atom_id IN (SELECT atom_id FROM t257);
\else

\echo '=== Circonscriptions à retirer aux fractions cantonales (attendu : 7 ; 0 à blanc si c''est déjà fait)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m JOIN atom a USING (atom_id)
 WHERE a.cassini = '4923' AND a.fraction AND m.niveau = 'circo'
   AND m.periode && daterange('1928-01-01', '1941-01-01')
   AND m.atom_id NOT IN (SELECT atom_id FROM t257)
 ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t257 f JOIN unit u USING (unit_id) WHERE u.nom = f.nom) <> 4 THEN
        RAISE EXCEPTION '257 : Bordeaux-1 à -4 de 1928 attendues — `123` a-t-il été joué ?';
    END IF;
    IF (SELECT count(*) FROM membership m JOIN atom a USING (atom_id)
         WHERE a.cassini = '4923' AND a.fraction AND m.niveau = 'circo'
           AND m.valid_from = DATE '1928-01-01' AND m.valid_to = DATE '1941-01-01') <> 7
       OR (SELECT count(*) FROM membership m JOIN atom a USING (atom_id)
            WHERE a.cassini = '4923' AND m.niveau = 'circo'
              AND m.periode && daterange('1928-01-01', '1941-01-01')) <> 7 THEN
        RAISE EXCEPTION '257 : sept rattachements de 1928-1941 attendus, et eux seuls';
    END IF;
END $$;
WITH del AS (
    DELETE FROM membership m USING atom a
     WHERE a.atom_id = m.atom_id AND a.cassini = '4923' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
    RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p257_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT * FROM del;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', DATE '1928-01-01', DATE '1941-01-01' FROM t257
    RETURNING membership_id)
INSERT INTO p257_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace (attendu : 4 atom, 4 membership)'
SELECT quoi, count(*) FROM p257_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Bordeaux en 1935, niveau circo'
SELECT m.atom_id, m.unit_id, u.nom FROM membership m JOIN atom a USING (atom_id) JOIN unit u USING (unit_id)
 WHERE a.cassini = '4923' AND m.niveau = 'circo' AND m.periode @> DATE '1935-01-01' ORDER BY 1;
\endif
\endif
-- fin du § 257
\endif

-- ═══════════════════════════════════════════════════════════
-- § 260 — Saint-Étienne 1928-1940 : le canton Sud-Ouest partagé entre la 2e et la 3e
-- ═══════════════════════════════════════════════════════════
\if :_e260
-- ============================================================================
-- histgis — avant_1945.sql § 260 (23 décembre 2026)
--
--   psql -d histgis -v etape=260 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v atomes=1 -v etape=260 -f sql/avant_1945.sql    -- fractions seules, AVANT 98
--   psql -d histgis -1 -v appliquer=1 -v etape=260 -f sql/avant_1945.sql  -- après 123
--   psql -d histgis -1 -v defaire=1 -v etape=260 -f sql/avant_1945.sql    -- puis rejouer 98
--
-- LA SOURCE. Loi du 21 juillet 1927 (JO du 22), tableau, Loire :
--   p. 7561 (`sources/circo_1927/JO_1927-07-22_lois_et_decrets.djvu`, vue 17) :
--   Saint-Étienne-1 : Nord-Est, Saint-Chamond ;
--   Saint-Étienne-2 : Sud-Est, et Sud-Ouest moins le 1er bureau (37 360 habitants) ;
--   Saint-Étienne-3 : Nord-Ouest, Sud-Ouest 1er bureau (7 265 habitants),
--   Rive-de-Gier, Saint-Héand.
-- La limite, voie par voie, est la note d'Adrien (`circo/partition_ville.csv`,
-- ligne de Saint-Étienne-Nord-Ouest) : rues Tarentaize et de la Barre, place
-- Sainte-Barbe, montée de l'Abbé-de-l'Épée, rue Franklin, montée Larousse,
-- cours Jovin-Bouchard ; le nord en 3e, le sud en 2e.
--
-- LE DÉFAUT. `123` ne coupe pas une fraction : le canton Sud-Ouest entier était
-- en Saint-Étienne-2.
--
-- CE QUI EST POSÉ. Le modèle de Bordeaux (`§ 257`) : une fraction par
-- circonscription (`31635#c28-1` à `-3`), au seul niveau circo, et trois lignes
-- de circo (`42218-c28-*`, `cartes/coupes_ville_circo.csv`) : les deux limites
-- de canton reprises, plus la ligne de partage. Les quatre fractions cantonales
-- perdent leur circonscription de 1928-1941 (gardée dans `p260_retire`) et
-- gardent leur canton.
--
-- REJOUER `123` SEUL : défaire `260` d'abord, le rejouer ensuite.
-- Réversible, rejouable : `p260_trace`, `p260_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p260_trace (
    quoi text NOT NULL CHECK (quoi IN ('atom', 'membership')),
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p260_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t260;
CREATE TEMP TABLE t260 (atom_id text, unit_id text, nom text);
INSERT INTO t260 VALUES
    ('31635#c28-1', 'U4205@1893', 'Saint-Étienne-1'),
    ('31635#c28-2', 'U4206@1893', 'Saint-Étienne-2'),
    ('31635#c28-3', 'U4207@1893', 'Saint-Étienne-3');

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p260_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p260_trace WHERE quoi = 'membership';
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p260_retire;
DELETE FROM p260_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
DELETE FROM atom a USING p260_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p260_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

-- Les fractions, avant `98` : leurs ancres ont une clé étrangère. Un rejeu ne
-- les retire pas, leurs ancres partiraient avec.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla
      FROM t260 f JOIN atom a ON a.atom_id = '31635#4222'
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p260_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t260 f JOIN atom_geom g ON g.atom_id = '31635#4222'
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\endif

\if :{?atomes}
\echo '=== Fractions seules (attendu : 3)'
SELECT count(*) FROM atom WHERE atom_id IN (SELECT atom_id FROM t260);
\else

\echo '=== Circonscriptions à retirer aux fractions cantonales (attendu : 4 ; 0 à blanc si c''est déjà fait)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m JOIN atom a USING (atom_id)
 WHERE a.cassini = '31635' AND a.fraction AND m.niveau = 'circo'
   AND m.periode && daterange('1928-01-01', '1941-01-01')
   AND m.atom_id NOT IN (SELECT atom_id FROM t260)
 ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t260 f JOIN unit u USING (unit_id) WHERE u.nom = f.nom) <> 3 THEN
        RAISE EXCEPTION '260 : Saint-Étienne-1 à -3 attendues — `123` a-t-il été joué ?';
    END IF;
    IF (SELECT count(*) FROM membership m JOIN atom a USING (atom_id)
         WHERE a.cassini = '31635' AND a.fraction AND m.niveau = 'circo'
           AND m.valid_from = DATE '1928-01-01' AND m.valid_to = DATE '1941-01-01') <> 4
       OR (SELECT count(*) FROM membership m JOIN atom a USING (atom_id)
            WHERE a.cassini = '31635' AND m.niveau = 'circo'
              AND m.periode && daterange('1928-01-01', '1941-01-01')) <> 4 THEN
        RAISE EXCEPTION '260 : quatre rattachements de 1928-1941 attendus, et eux seuls';
    END IF;
END $$;
WITH del AS (
    DELETE FROM membership m USING atom a
     WHERE a.atom_id = m.atom_id AND a.cassini = '31635' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
    RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p260_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT * FROM del;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', DATE '1928-01-01', DATE '1941-01-01' FROM t260
    RETURNING membership_id)
INSERT INTO p260_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace (attendu : 3 atom, 3 membership)'
SELECT quoi, count(*) FROM p260_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Saint-Étienne en 1935, niveau circo'
SELECT m.atom_id, m.unit_id, u.nom FROM membership m JOIN atom a USING (atom_id) JOIN unit u USING (unit_id)
 WHERE a.cassini = '31635' AND m.niveau = 'circo' AND m.periode @> DATE '1935-01-01' ORDER BY 1;
\endif
\endif
-- fin du § 260
\endif

-- ═══════════════════════════════════════════════════════════
-- § 261 — Castelmoron-sur-Lot dans la 3e du Lot-et-Garonne, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e261
-- ============================================================================
-- histgis — avant_1945.sql § 261 (23 décembre 2026)
--
--   psql -d histgis -v etape=261 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=261 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=261 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 23 décembre 2026) : de 1831 à 1848, Castelmoron dans la
-- 3e circonscription.
--
-- LE DÉFAUT. Le canton de Castelmoron-sur-Lot (4708) avait été retiré de la 3e
-- (l'arrondissement de Marmande) et mis dans la 5e (Villeneuve-sur-Lot), comme
-- de 1820 à 1831. Avec lui, la 3e est l'arrondissement de Marmande entier. La
-- photo de l'atlas n'est plus dans `photos/` : non relue.
--
-- CE QUI EST POSÉ. Huit rattachements changent d'unité, sur place (pas `106`) :
-- 47-05@1831 → 47-03@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p261_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p261_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p261_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p261_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t261;
CREATE TEMP TABLE t261 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('47-05@1831', '47-03@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '4708' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t261) <> 8
       OR EXISTS (SELECT 1 FROM t261 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '261 : 8 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t261);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 3e (8, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t261 WHERE actuel = '47-05@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '47-03@1831'
      FROM t261 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '47-05@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p261_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '47-05@1831', '47-03@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p261_trace;
\endif

\echo '=== Recette : circonscription de Castelmoron en 1840 (47-03@1831, 8 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t261)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 261
\endif

-- ═══════════════════════════════════════════════════════════
-- § 264 — Grand-Champ dans la 2e du Morbihan, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e264
-- ============================================================================
-- histgis — avant_1945.sql § 264 (24 décembre 2026)
--
--   psql -d histgis -v etape=264 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=264 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=264 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : de 1831 à 1848, Grand-Champ dans la
-- 2e circonscription.
--
-- LE DÉFAUT. La lecture de l'atlas, marquée DOUTE, mettait le canton de
-- Grand-Champ (5610) dans la 1re avec Vannes-Est et Vannes-Ouest. Il touche la
-- 2e par le canton d'Elven (Plaudren). La photo n'est plus dans `photos/` : non
-- relue.
--
-- CE QUI EST POSÉ. Quatre rattachements changent d'unité, sur place (pas `106`) :
-- 56-01@1831 → 56-02@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p264_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p264_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p264_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p264_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t264;
CREATE TEMP TABLE t264 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('56-01@1831', '56-02@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '5610' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t264) <> 4
       OR EXISTS (SELECT 1 FROM t264 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '264 : 4 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t264);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 2e (4, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t264 WHERE actuel = '56-01@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '56-02@1831'
      FROM t264 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '56-01@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p264_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '56-01@1831', '56-02@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p264_trace;
\endif

\echo '=== Recette : circonscription de Grand-Champ en 1840 (56-02@1831, 4 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t264)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 264
\endif

-- ═══════════════════════════════════════════════════════════
-- § 266 — les cantons cédés en 1815 : anciennes communes au lieu du croquis
-- ═══════════════════════════════════════════════════════════
\if :_e266
-- ============================================================================
-- histgis — avant_1945.sql § 266 (24 décembre 2026)
--
--   cd ~/Téléchargements/projet_carte        <-- le \copy résout depuis ICI
--   psql -d histgis -v etape=266 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=266 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=266 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : de meilleurs contours que les croquis de l'atlas posés
-- par `248`, `250` et `255`, dans les bases des pays voisins ; les textes
-- d'abord, l'atlas à défaut.
--
-- LES SOURCES. Divisions cadastrales belges (SPF Finances, 1er janvier 2026),
-- Gemarkungen de Rhénanie-Palatinat (LVermGeo, 2018) et de Sarre (LVGL) : elles
-- suivent en général les anciennes communes. Limites d'aujourd'hui, non de 1815.
--
-- LE CANTON DE CHAQUE COMMUNE (`cantons/cedes_1815/communes.csv`) vient d'une
-- liste d'époque quand il y en a une : Dour, Merbes-le-Château, Beaumont,
-- Chimay, Solre-le-Château (Archives de l'État à Mons), Landau, Candel,
-- Lauterbourg (annuaire de Fargès-Méricourt, 1816), Rellingen et Sarrelouis
-- (Chastellux, 1860, listes de 1802). Ailleurs, du croquis : la commune suit le
-- canton qui la recouvre le plus.
--
-- SOLRE-LE-CHÂTEAU, canton du Nord, comptait jusqu'en 1815 Barbençon,
-- Boussu-lez-Walcourt, Erpion, Renlies et Vergnies : un atome de plus. L'atlas
-- les donnait à Beaumont et à Philippeville.
--
-- 1815 seulement. Les 22 atomes existants gardent leurs rattachements, seule
-- leur forme change. Les contours débordent exprès sur la France : la frontière
-- de la base les recoupe à la pose.
--
-- Réversible : `p266_avant` (formes) et `p266_trace`. Rejouable. Après `248`,
-- `250` et `255` ; pour rejouer l'un des trois, défaire `266` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p266_trace (
    quoi text NOT NULL CHECK (quoi IN ('atome', 'source')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
CREATE TABLE IF NOT EXISTS p266_avant (
    atom_id text PRIMARY KEY, geom geometry(MultiPolygon, 2154) NOT NULL, source text NOT NULL
);
UPDATE atom_geom g SET geom = a.geom, source = a.source FROM p266_avant a WHERE a.atom_id = g.atom_id;
DELETE FROM p266_avant;
DELETE FROM atom a USING p266_trace t WHERE t.quoi = 'atome' AND a.atom_id = t.cle;
DELETE FROM atom_geom_source s USING p266_trace t WHERE t.quoi = 'source' AND s.source = t.cle;
DELETE FROM p266_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t266;
CREATE TEMP TABLE t266 (atom_id text, nom text, dep text, college text, communes int, wkt text);
\copy t266 FROM 'cantons/cedes_1815/contours.csv' WITH (FORMAT csv, HEADER true)

-- Les cantons français de 1815 que touche un contour, sans leur part cédée.
DROP TABLE IF EXISTS t266_forme, t266_france, t266_geom;
CREATE TEMP TABLE t266_forme AS
SELECT atom_id, ST_MakeValid(ST_GeomFromText(wkt, 2154)) AS g FROM t266;
CREATE TEMP TABLE t266_france AS
WITH cede AS MATERIALIZED (
    SELECT ST_Union(geom) AS g FROM atom_geom WHERE atom_id LIKE 'C1815-%'),
canton AS MATERIALIZED (
    SELECT unit_id, geom FROM snapshot_geom_anr('1815-06-01', 'canton')
     WHERE dep IN ('02', '08', '54', '55', '57', '59', '67')
       AND unit_id !~ '^C(08|57|59|67)-[A-Z]')
SELECT s.unit_id, CASE WHEN ST_Intersects(s.geom, c.g) THEN ST_Difference(s.geom, c.g) ELSE s.geom END AS g
  FROM canton s, cede c
 WHERE EXISTS (SELECT 1 FROM t266_forme f WHERE ST_Intersects(f.g, s.geom));
CREATE TEMP TABLE t266_geom AS
WITH morceau AS (
    SELECT f.atom_id, (ST_Dump(COALESCE(ST_Difference(f.g, x.g), f.g))).geom AS g
      FROM t266_forme f
      LEFT JOIN LATERAL (SELECT ST_Union(c.g) AS g FROM t266_france c
                          WHERE ST_Intersects(c.g, f.g)) x ON true)
SELECT atom_id, ST_Multi(ST_CollectionExtract(ST_Union(g), 3)) AS geom FROM morceau
 WHERE ST_Area(g) > 200000 GROUP BY atom_id;     -- sous 20 ha : miettes de lisière

\echo '=== Avant et après, en km² (23 lignes)'
SELECT t.nom, t.dep, t.communes, round((ST_Area(a.geom) / 1e6)::numeric, 1) AS avant,
       round((ST_Area(g.geom) / 1e6)::numeric, 1) AS apres
  FROM t266 t LEFT JOIN t266_geom g USING (atom_id) LEFT JOIN atom_geom a USING (atom_id)
 ORDER BY t.dep, t.nom;
SELECT round((sum(ST_Area(geom)) / 1e6)::numeric, 1) AS total_km2 FROM t266_geom;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t266_geom) <> 23
       OR (SELECT count(*) FROM t266 JOIN atom USING (atom_id)) <> 22
       OR (SELECT count(*) FROM atom_geom WHERE atom_id LIKE 'C1815-%' AND source = 'atlas_1815') <> 22 THEN
        RAISE EXCEPTION '266 : 23 contours et 22 croquis attendus — `248`, `250` et `255` ont-ils été joués ?';
    END IF;
    IF (SELECT sum(ST_Area(geom)) / 1e6 FROM t266_geom) NOT BETWEEN 3970 AND 4030 THEN
        RAISE EXCEPTION '266 : environ 4 000 km² attendus, trouvé %', (SELECT sum(ST_Area(geom)) / 1e6 FROM t266_geom);
    END IF;
    IF EXISTS (SELECT 1 FROM t266_geom a JOIN t266_geom b ON a.atom_id < b.atom_id AND ST_Intersects(a.geom, b.geom)
                WHERE ST_Area(ST_Intersection(a.geom, b.geom)) > 10000) THEN
        RAISE EXCEPTION '266 : deux contours se recouvrent de plus d''un hectare.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '5959' AND nom = 'Solre-le-Château')
       OR NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '59-Avesnes@1815') THEN
        RAISE EXCEPTION '266 : canton de Solre-le-Château ou collège d''Avesnes absent.';
    END IF;
END $$;
INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('cadastre_1815', 'avant_1945.sql § 266', 'anciennes communes des cadastres belge (SPF Finances), palatin (© GeoBasis-DE / LVermGeoRP) et sarrois (© GeoBasis DE/LVGL-SL), regroupées par canton : cantons cédés en 1815');
INSERT INTO p266_trace (quoi, cle) VALUES ('source', 'cadastre_1815');
INSERT INTO p266_avant (atom_id, geom, source)
SELECT g.atom_id, g.geom, g.source FROM atom_geom g JOIN t266 USING (atom_id);
UPDATE atom_geom g SET geom = n.geom, source = 'cadastre_1815' FROM t266_geom n WHERE n.atom_id = g.atom_id;
WITH i AS (
    INSERT INTO atom (atom_id, cassini, fraction)
    VALUES ('C1815-Solre-le-Château', 'C1815-Solre-le-Château', false) RETURNING atom_id)
INSERT INTO p266_trace (quoi, cle) SELECT 'atome', atom_id FROM i;
INSERT INTO atom_geom (atom_id, geom, source)
SELECT atom_id, geom, 'cadastre_1815' FROM t266_geom WHERE atom_id = 'C1815-Solre-le-Château';
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to) VALUES
    ('C1815-Solre-le-Château', '5959', 'canton', DATE '1815-01-01', DATE '1816-01-01'),
    ('C1815-Solre-le-Château', '59-Avesnes@1815', 'circo', DATE '1815-01-01', DATE '1816-01-01');
\echo '=== Trace (attendu : 1 atome, 1 source, 22 formes gardées)'
SELECT quoi, count(*) FROM p266_trace GROUP BY 1
UNION ALL SELECT 'forme gardée', count(*) FROM p266_avant ORDER BY 1;
\endif

\endif
-- fin du § 266
\endif

-- ═══════════════════════════════════════════════════════════
-- § 267 — Montbéliard et Audincourt dans le Haut-Rhin, 1815
-- ═══════════════════════════════════════════════════════════
\if :_e267
-- ============================================================================
-- histgis — avant_1945.sql § 267 (24 décembre 2026)
--
--   psql -d histgis -v etape=267 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=267 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=267 -f sql/avant_1945.sql
--
-- Signalé par Adrien : il manque les deux cantons cédés au Doubs par le
-- Haut-Rhin.
--
-- LE DÉFAUT. Le Doubs les reçoit par la loi du 9 janvier 1816
-- (`cantons/annexe_vii.csv`). `106` et `229` les laissaient sans canton ni
-- circonscription avant cette date : 43 communes, 223 km².
--
-- LA SOURCE. Gaudillère, p. 505 (photo 65), carte « 1815 » : les deux cantons
-- sont dans le Haut-Rhin, collège de Belfort.
--
-- CE QUI EST POSÉ. Deux cantons du 68, `C68-…`, et le collège de Belfort, du
-- 1er janvier 1815 au 10 janvier 1816, où `229` prend la suite au Doubs.
-- Hypothèse de `107` : une commune était dans son canton de 1870.
--
-- NON POSÉ. Leur circonscription de 1816 à 1820 : l'atlas ne la dit pas.
--
-- Réversible : `p267_trace`. Rejouable. Après `106`, `107` et `229` ; pour
-- rejouer `106` sur le 68, défaire `267` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p267_trace (
    quoi text NOT NULL CHECK (quoi IN ('membership', 'unit')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p267_trace t
 WHERE t.quoi = 'membership' AND m.membership_id = t.cle::bigint;
DELETE FROM unit u USING p267_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;     -- et ses versions
DELETE FROM p267_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t267;
CREATE TEMP TABLE t267 AS
SELECT m.atom_id, u.nom AS canton, 'C68-' || u.nom AS canton68
  FROM membership m JOIN unit u USING (unit_id)
 WHERE m.unit_id IN ('2503', '2514') AND m.valid_from = DATE '1816-01-10';

\echo '=== Les communes (attendu : Audincourt 23, Montbéliard 20 ; 0 déjà prise, ou toutes si c''est déjà fait)'
SELECT t.canton, count(*) AS communes,
       count(*) FILTER (WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id
                          AND m.periode && daterange('1815-01-01', '1816-01-10'))) AS deja_prises,
       count(*) FILTER (WHERE EXISTS (SELECT 1 FROM atom_geom_anr g WHERE g.atom_id = t.atom_id
                          AND g.periode @> daterange('1815-01-01', '1816-01-10'))) AS avec_contour
  FROM t267 t GROUP BY 1 ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t267) <> 43 THEN
        RAISE EXCEPTION '267 : 43 communes attendues, trouvé % — `229` a-t-il été joué ?', (SELECT count(*) FROM t267);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '68-Belfort@1815') THEN
        RAISE EXCEPTION '267 : collège de Belfort absent — `106` a-t-il été joué pour le 68 ?';
    END IF;
END $$;
WITH i AS (
    INSERT INTO unit (unit_id, niveau, dep, code, nom, provisoire)
    SELECT DISTINCT canton68, 'canton', '68', canton68, canton, true FROM t267 RETURNING unit_id)
INSERT INTO p267_trace (quoi, cle) SELECT 'unit', unit_id FROM i;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT DISTINCT canton68, canton, DATE '1815-01-01', DATE '1816-01-10' FROM t267;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, canton68, 'canton', DATE '1815-01-01', DATE '1816-01-10' FROM t267
    UNION ALL
    SELECT atom_id, '68-Belfort@1815', 'circo', DATE '1815-01-01', DATE '1816-01-10' FROM t267
    RETURNING membership_id)
INSERT INTO p267_trace (quoi, cle) SELECT 'membership', membership_id FROM i;
\echo '=== Trace (attendu : 86 rattachements, 2 unités)'
SELECT quoi, count(*) FROM p267_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 267
\endif

-- ═══════════════════════════════════════════════════════════
-- § 268 — le 1er canton de Lyon dans la 2e du Rhône, 1820-1831
-- ═══════════════════════════════════════════════════════════
\if :_e268
-- ============================================================================
-- histgis — avant_1945.sql § 268 (24 décembre 2026)
--
--   psql -d histgis -v etape=268 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=268 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=268 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : de 1820 à 1831, le 1er canton de Lyon
-- dans la 2e circonscription.
--
-- LE DÉFAUT. Faute de lire le partage de la ville sur l'atlas, la règle posait
-- tous les cantons de Lyon dans la 1re (« LIMITE — VILLE DE LYON »).
--
-- CE QUI EST POSÉ. Deux rattachements changent d'unité, sur place (pas `106`) :
-- 69-01@1820 → 69-02@1820, pour la fraction de Lyon (`20464#6911`) et pour La
-- Guillotière (`16440`), qui est du 1er canton jusqu'en 1843. Après un rebuild,
-- `106` lit la composition corrigée, `204` pose La Guillotière dans la 2e, et il
-- n'y a rien à reclasser.
--
-- Réversible : `p268_trace` garde l'unité d'avant. Rejouable. Après `106` et `204`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p268_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p268_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p268_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t268;
CREATE TEMP TABLE t268 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('69-01@1820', '69-02@1820')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6911' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t268) <> 2
       OR EXISTS (SELECT 1 FROM t268 WHERE valid_from <> DATE '1820-01-01'
                                        OR valid_to <> DATE '1831-01-01') THEN
        RAISE EXCEPTION '268 : 2 rattachements de 1820 à 1831 attendus, trouvé %',
            (SELECT count(*) FROM t268);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 2e (2, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t268 WHERE actuel = '69-01@1820' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '69-02@1820'
      FROM t268 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '69-01@1820'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p268_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '69-01@1820', '69-02@1820' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p268_trace;
\endif

\echo '=== Recette : circonscription de Lyon-1 en 1825 (69-02@1820, 2 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1825-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t268)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 268
\endif

-- ═══════════════════════════════════════════════════════════
-- § 269 — Louhans dans la 1re de Saône-et-Loire, 1820-1831
-- ═══════════════════════════════════════════════════════════
\if :_e269
-- ============================================================================
-- histgis — avant_1945.sql § 269 (24 décembre 2026)
--
--   psql -d histgis -v etape=269 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=269 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=269 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : de 1820 à 1831, Louhans dans la 1re
-- circonscription.
--
-- LE DÉFAUT. La règle mettait le canton de Louhans (7123) dans la 2e avec Chalon ;
-- ses voisins Cuisery, Montpont et Cuiseaux sont dans la 1re.
--
-- CE QUI EST POSÉ. Dix rattachements changent d'unité, sur place (pas `106`) :
-- 71-02@1820 → 71-01@1820. Le reste de l'arrondissement (Beaurepaire, Montret,
-- Pierre, Saint-Germain-du-Bois) ne bouge pas. Après un rebuild, `106` lit la
-- composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p269_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p269_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p269_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p269_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t269;
CREATE TEMP TABLE t269 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('71-02@1820', '71-01@1820')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7123' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t269) <> 10
       OR EXISTS (SELECT 1 FROM t269 WHERE valid_from <> DATE '1820-01-01'
                                        OR valid_to <> DATE '1831-01-01') THEN
        RAISE EXCEPTION '269 : 10 rattachements de 1820 à 1831 attendus, trouvé %',
            (SELECT count(*) FROM t269);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 1re (10, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t269 WHERE actuel = '71-02@1820' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '71-01@1820'
      FROM t269 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '71-02@1820'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p269_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '71-02@1820', '71-01@1820' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p269_trace;
\endif

\echo '=== Recette : circonscription de Louhans en 1825 (71-01@1820, 10 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1825-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t269)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 269
\endif

-- ═══════════════════════════════════════════════════════════
-- § 270 — Seine-et-Marne 1820-1831 : 1re au nord, 2e à l'est, 3e à l'ouest
-- ═══════════════════════════════════════════════════════════
\if :_e270
-- ============================================================================
-- histgis — avant_1945.sql § 270 (24 décembre 2026)
--
--   psql -d histgis -v etape=270 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=270 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=270 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : de 1820 à 1831, la 1re au nord, la 2e
-- à l'est, la 3e à l'ouest ; Tournan-en-Brie et Brie-Comte-Robert dans la 3e.
--
-- LE DÉFAUT. La règle partait des numéros de 1863 (1re Melun, 2e Meaux, 3e
-- Provins) et mettait Tournan et Brie avec Provins et Coulommiers.
--
-- CE QUI EST POSÉ. Chaque rattachement prend l'unité de son canton, sur place
-- (pas `106`) : arrondissement de Meaux → 77-01@1820 ; Provins et Coulommiers →
-- 77-02@1820 ; Melun (Brie et Tournan compris) et Fontainebleau → 77-03@1820.
-- 1852-1863, qui était une copie de 1820 dans la règle, n'est PAS modifié.
-- Après un rebuild, `106` lit la composition corrigée : rien à reclasser.
--
-- Réversible : `p270_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p270_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p270_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p270_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t270;
CREATE TEMP TABLE t270 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to,
       CASE WHEN c.unit_id IN ('7706','7708','7709','7712','7714','7715','7717')
                 THEN '77-01@1820'
            WHEN c.unit_id IN ('7701','7707','7710','7711','7723','7725','7726','7727','7729')
                 THEN '77-02@1820'
            WHEN c.unit_id IN ('7702','7703','7704','7705','7713','7716','7718','7719',
                               '7720','7721','7722','7724','7728')
                 THEN '77-03@1820' END AS cible
  FROM membership m
  LEFT JOIN membership c ON c.atom_id = m.atom_id AND c.niveau = 'canton'
                        AND c.periode @> m.valid_from
 WHERE m.niveau = 'circo' AND m.unit_id IN ('77-01@1820', '77-02@1820', '77-03@1820');

DO $$
BEGIN
    IF (SELECT count(*) FROM t270) <> 529
       OR EXISTS (SELECT 1 FROM t270 WHERE cible IS NULL OR valid_from <> DATE '1820-01-01'
                                        OR valid_to <> DATE '1831-01-01') THEN
        RAISE EXCEPTION '270 : 529 rattachements de 1820 à 1831 attendus, chacun avec son canton, trouvé %',
            (SELECT count(*) FROM t270);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (499 ; Brie et Tournan gardent leur numéro ; aucune ligne si c''est déjà fait)'
SELECT actuel, cible, count(*) FROM t270 WHERE actuel <> cible GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.cible
      FROM t270 p
     WHERE m.membership_id = p.membership_id AND p.actuel <> p.cible
    RETURNING m.membership_id, m.atom_id, p.actuel, p.cible)
INSERT INTO p270_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, actuel, cible FROM up;
\echo '=== Trace'
SELECT count(*) FROM p270_trace;
\endif

\echo '=== Recette, 1825 (une fois posé : 154, 176 et 199)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1825-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t270)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 270
\endif

-- ═══════════════════════════════════════════════════════════
-- § 271 — Albert dans la 5e de la Somme, 1852-1857
-- ═══════════════════════════════════════════════════════════
\if :_e271
-- ============================================================================
-- histgis — avant_1945.sql § 271 (24 décembre 2026)
--
--   psql -d histgis -v etape=271 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=271 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=271 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Albert dans la 5e en 1852-1857.
--
-- LE DÉFAUT. La règle de 1852 partait de celle de 1857, où Albert est dans la
-- 4e, sans déplacer le canton (8006). Il touche la 5e par le canton d'Acheux.
-- Rien ne change en 1857-1863. Photo de l'atlas non relue.
--
-- CE QUI EST POSÉ. 26 rattachements changent d'unité, sur place (pas `106`) :
-- 80-04@1852 → 80-05@1852. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p271_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p271_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p271_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p271_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t271;
CREATE TEMP TABLE t271 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('80-04@1852', '80-05@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '8006' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t271) <> 26
       OR EXISTS (SELECT 1 FROM t271 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1857-01-01') THEN
        RAISE EXCEPTION '271 : 26 rattachements de 1852 à 1857 attendus, trouvé %',
            (SELECT count(*) FROM t271);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 5e (26, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t271 WHERE actuel = '80-04@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '80-05@1852'
      FROM t271 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '80-04@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p271_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '80-04@1852', '80-05@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p271_trace;
\endif

\echo '=== Recette : circonscription d''Albert en 1855 (80-05@1852, 26 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1855-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t271)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 271
\endif

-- ═══════════════════════════════════════════════════════════
-- § 272 — les cantons cédés en 1815, commune par commune
-- ═══════════════════════════════════════════════════════════
\if :_e272
-- ============================================================================
-- histgis — avant_1945.sql § 272 (24 décembre 2026)
--
--   cd ~/Téléchargements/projet_carte        <-- le \copy résout depuis ICI
--   psql -d histgis -v etape=272 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=272 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=272 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien) : le détail des communes dans les cantons cédés en 1815.
--
-- LE DÉFAUT. `248`, `250`, `255` et `266` tiennent chaque canton cédé en un
-- seul atome : la carte le montre sans ses communes.
--
-- CE QUI EST POSÉ. Un atome par ancienne commune, `C1815-<canton>/<commune>`,
-- fabriqué par `cantons/cedes_1815/par_commune.py`. Il prend les rattachements
-- (canton et collège) de l'atome du canton, retirés à celui-ci. Les contours
-- des cantons ne changent pas.
--
-- LES COMMUNES. Limites du cadastre d'aujourd'hui, non de 1815. Une commune
-- née après 1815 est rendue à sa commune mère, une réunion postérieure garde
-- les deux noms (`noms_1815.csv`). Les petites communes supprimées depuis
-- (Mogimont, Botassart…) n'ont plus de limite : elles manquent.
--
-- Réversible : `p272_trace` et `p272_retire`. Rejouable. Après `266` ; pour
-- rejouer `248`, `250`, `255` ou `266`, défaire `272` d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p272_trace (atom_id text PRIMARY KEY, pose timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS p272_retire (
    atom_id text NOT NULL, unit_id text NOT NULL, niveau text NOT NULL,
    valid_from date NOT NULL, valid_to date NOT NULL, PRIMARY KEY (atom_id, niveau)
);
DELETE FROM atom a USING p272_trace t WHERE a.atom_id = t.atom_id;     -- et ses formes et rattachements
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p272_retire;
DELETE FROM p272_retire;
DELETE FROM p272_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t272, t272_geom;
CREATE TEMP TABLE t272 (atom_id text PRIMARY KEY, canton_atom text, nom text, wkt text);
\copy t272 FROM 'cantons/cedes_1815/contours_communes.csv' WITH (FORMAT csv, HEADER true)
CREATE TEMP TABLE t272_geom AS
SELECT atom_id, canton_atom,
       ST_Multi(ST_CollectionExtract(ST_MakeValid(ST_GeomFromText(wkt, 2154)), 3)) AS geom FROM t272;

\echo '=== Par canton : communes, et écart avec le contour actuel en hectares (attendu : 23 lignes, 0 partout)'
SELECT g.canton_atom, count(*) AS communes,
       round((ST_Area(ST_SymDifference(a.geom, ST_Union(g.geom))) / 1e4)::numeric, 1) AS ecart_ha,
       round(((sum(ST_Area(g.geom)) - ST_Area(ST_Union(g.geom))) / 1e4)::numeric, 1) AS recouvrement_ha
  FROM t272_geom g LEFT JOIN atom_geom a ON a.atom_id = g.canton_atom
 GROUP BY g.canton_atom, a.geom ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t272) <> 420 OR (SELECT count(DISTINCT canton_atom) FROM t272) <> 23
       OR (SELECT count(*) FROM membership m WHERE m.atom_id IN (SELECT canton_atom FROM t272)) <> 46 THEN
        RAISE EXCEPTION '272 : 420 communes, 23 cantons et 46 rattachements attendus — `266` a-t-il été joué ?';
    END IF;
    IF EXISTS (SELECT 1 FROM (SELECT canton_atom, ST_Union(geom) AS g, sum(ST_Area(geom)) AS s FROM t272_geom GROUP BY 1) c
                 JOIN atom_geom a ON a.atom_id = c.canton_atom
                WHERE ST_Area(ST_SymDifference(a.geom, c.g)) > 10000 OR c.s - ST_Area(c.g) > 10000) THEN
        RAISE EXCEPTION '272 : un canton ne se retrouve pas dans ses communes à un hectare près. Refaire contours_communes.csv.';
    END IF;
END $$;
WITH i AS (
    INSERT INTO atom (atom_id, cassini, fraction) SELECT atom_id, atom_id, false FROM t272 RETURNING atom_id)
INSERT INTO p272_trace (atom_id) SELECT atom_id FROM i;
INSERT INTO atom_geom (atom_id, geom, source) SELECT atom_id, geom, 'cadastre_1815' FROM t272_geom;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT t.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
  FROM t272 t JOIN membership m ON m.atom_id = t.canton_atom;
WITH d AS (
    DELETE FROM membership m WHERE m.atom_id IN (SELECT canton_atom FROM t272)
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p272_retire SELECT * FROM d;
\echo '=== Trace'
SELECT (SELECT count(*) FROM p272_trace) AS communes, (SELECT count(*) FROM p272_retire) AS rattachements_retires;
\endif

\endif
-- fin du § 272
\endif

-- ═══════════════════════════════════════════════════════════
-- § 273 — Blanquefort dans la 2e de la Gironde, 1852-1857
-- ═══════════════════════════════════════════════════════════
\if :_e273
-- ============================================================================
-- histgis — avant_1945.sql § 273 (24 décembre 2026)
--
--   psql -d histgis -v etape=273 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=273 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=273 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Blanquefort dans la 2e en 1852-1857.
--
-- LE DÉFAUT. La règle de 1852 rangeait le canton (3306) dans la 4e, avec le
-- Médoc et Blaye. Rien ne change en 1857-1870, où il est dans la 1re.
-- Photo de l'atlas non relue.
--
-- CE QUI EST POSÉ. 9 rattachements changent d'unité, sur place (pas `106`) :
-- 33-04@1852 → 33-02@1852. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p273_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p273_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p273_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p273_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t273;
CREATE TEMP TABLE t273 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('33-04@1852', '33-02@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '3306' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t273) <> 9
       OR EXISTS (SELECT 1 FROM t273 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1857-01-01') THEN
        RAISE EXCEPTION '273 : 9 rattachements de 1852 à 1857 attendus, trouvé %',
            (SELECT count(*) FROM t273);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 2e (9, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t273 WHERE actuel = '33-04@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '33-02@1852'
      FROM t273 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '33-04@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p273_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '33-04@1852', '33-02@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p273_trace;
\endif

\echo '=== Recette : circonscription de Blanquefort en 1855 (33-02@1852, 9 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1855-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t273)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 273
\endif

-- ═══════════════════════════════════════════════════════════
-- § 274 — Noailles dans la 1re de l'Oise, 1863-1869
-- ═══════════════════════════════════════════════════════════
\if :_e274
-- ============================================================================
-- histgis — avant_1945.sql § 274 (24 décembre 2026)
--
--   psql -d histgis -v etape=274 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=274 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=274 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Noailles dans la 1re en 1863-1869.
--
-- LE DÉFAUT. La règle de 1863 rangeait le canton (6028) dans la 2e, avec Méru.
-- 1852-1863 y était déjà ; 1869-1870 : voir `§ 275`. Photo de l'atlas
-- non relue : elle n'est plus sur le disque.
--
-- CE QUI EST POSÉ. 22 rattachements changent d'unité, sur place (pas `106`) :
-- 60-02@1863 → 60-01@1863. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p274_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p274_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p274_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p274_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t274;
CREATE TEMP TABLE t274 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('60-02@1863', '60-01@1863')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6028' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t274) <> 22
       OR EXISTS (SELECT 1 FROM t274 WHERE valid_from <> DATE '1863-01-01'
                                        OR valid_to <> DATE '1869-01-01') THEN
        RAISE EXCEPTION '274 : 22 rattachements de 1863 à 1869 attendus, trouvé %',
            (SELECT count(*) FROM t274);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 1re (22, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t274 WHERE actuel = '60-02@1863' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '60-01@1863'
      FROM t274 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '60-02@1863'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p274_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '60-02@1863', '60-01@1863' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p274_trace;
\endif

\echo '=== Recette : circonscription de Noailles en 1865 (60-01@1863, 22 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1865-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t274)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 274
\endif

-- ═══════════════════════════════════════════════════════════
-- § 275 — Noailles dans la 1re de l'Oise, 1869-1870
-- ═══════════════════════════════════════════════════════════
\if :_e275
-- ============================================================================
-- histgis — avant_1945.sql § 275 (24 décembre 2026)
--
--   psql -d histgis -v etape=275 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=275 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=275 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Noailles dans la 1re en 1869-1870.
--
-- LE DÉFAUT. La règle de 1869 rangeait le canton (6028) dans la 2e, avec Méru,
-- comme celle de 1863 (`§ 274`). Photo de l'atlas
-- non relue : elle n'est plus sur le disque.
--
-- CE QUI EST POSÉ. 22 rattachements changent d'unité, sur place (pas `106`) :
-- 60-02@1869 → 60-01@1869. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p275_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p275_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p275_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p275_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t275;
CREATE TEMP TABLE t275 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('60-02@1869', '60-01@1869')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6028' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t275) <> 22
       OR EXISTS (SELECT 1 FROM t275 WHERE valid_from <> DATE '1869-01-01'
                                        OR valid_to <> DATE '1870-01-01') THEN
        RAISE EXCEPTION '275 : 22 rattachements de 1869 à 1870 attendus, trouvé %',
            (SELECT count(*) FROM t275);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 1re (22, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t275 WHERE actuel = '60-02@1869' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '60-01@1869'
      FROM t275 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '60-02@1869'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p275_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '60-02@1869', '60-01@1869' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p275_trace;
\endif

\echo '=== Recette : circonscription de Noailles en 1869 (60-01@1869, 22 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1869-06-01'
   AND m.atom_id IN (SELECT atom_id FROM t275)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 275
\endif

-- ═══════════════════════════════════════════════════════════
-- § 276 — Dannemarie dans la 3e du Haut-Rhin, 1863-1869
-- ═══════════════════════════════════════════════════════════
\if :_e276
-- ============================================================================
-- histgis — avant_1945.sql § 276 (24 décembre 2026)
--
--   psql -d histgis -v etape=276 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=276 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=276 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Dannemarie dans la 3e en 1863-1869.
--
-- LE DÉFAUT. La règle de 1863 rangeait le canton (6805) dans la 4e. L'atlas
-- (p. 507, photo 67, relue) trace la limite entre Dannemarie d'un côté,
-- Fontaine, Delle et Cernay de l'autre. 1852-1863 et 1869-1870 : déjà la 3e.
--
-- CE QUI EST POSÉ. 27 rattachements changent d'unité, sur place (pas `106`) :
-- 68-04@1863 → 68-03@1863. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p276_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p276_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p276_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p276_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t276;
CREATE TEMP TABLE t276 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('68-04@1863', '68-03@1863')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6805' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t276) <> 27
       OR EXISTS (SELECT 1 FROM t276 WHERE valid_from <> DATE '1863-01-01'
                                        OR valid_to <> DATE '1869-01-01') THEN
        RAISE EXCEPTION '276 : 27 rattachements de 1863 à 1869 attendus, trouvé %',
            (SELECT count(*) FROM t276);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 3e (27, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t276 WHERE actuel = '68-04@1863' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '68-03@1863'
      FROM t276 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '68-04@1863'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p276_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '68-04@1863', '68-03@1863' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p276_trace;
\endif

\echo '=== Recette : circonscription de Dannemarie en 1865 (68-03@1863, 27 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1865-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t276)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 276
\endif

-- ═══════════════════════════════════════════════════════════
-- § 277 — Tarare dans la 4e du Rhône, 1852-1857
-- ═══════════════════════════════════════════════════════════
\if :_e277
-- ============================================================================
-- histgis — avant_1945.sql § 277 (24 décembre 2026)
--
--   psql -d histgis -v etape=277 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=277 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=277 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Tarare dans la 4e en 1852-1857.
--
-- LE DÉFAUT. La règle de 1852, reprise en 1857, rangeait le canton (6929) dans
-- la 1re. L'atlas (p. 512, relue) trace un trait épais entre Tarare et Le
-- Bois-d'Oingt, et un trait fin entre Tarare et Thizy, dans la 4e.
--
-- CE QUI EST POSÉ. 16 rattachements changent d'unité, sur place (pas `106`) :
-- 69-01@1852 → 69-04@1852. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p277_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p277_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p277_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p277_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t277;
CREATE TEMP TABLE t277 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('69-01@1852', '69-04@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6929' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t277) <> 16
       OR EXISTS (SELECT 1 FROM t277 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1857-01-01') THEN
        RAISE EXCEPTION '277 : 16 rattachements de 1852 à 1857 attendus, trouvé %',
            (SELECT count(*) FROM t277);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 4e (16, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t277 WHERE actuel = '69-01@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '69-04@1852'
      FROM t277 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '69-01@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p277_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '69-01@1852', '69-04@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p277_trace;
\endif

\echo '=== Recette : circonscription de Tarare en 1855 (69-04@1852, 16 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1855-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t277)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 277
\endif

-- ═══════════════════════════════════════════════════════════
-- § 278 — Tarare dans la 4e du Rhône, 1857-1863
-- ═══════════════════════════════════════════════════════════
\if :_e278
-- ============================================================================
-- histgis — avant_1945.sql § 278 (24 décembre 2026)
--
--   psql -d histgis -v etape=278 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=278 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=278 -f sql/avant_1945.sql
--
-- SUITE DU `§ 277` (24 décembre 2026) : Tarare dans la 4e en 1857-1863.
--
-- LE DÉFAUT. La règle de 1852, reprise en 1857, rangeait le canton (6929) dans
-- la 1re. L'atlas (p. 513, relue) trace un trait épais entre Tarare et Le
-- Bois-d'Oingt, et un trait fin entre Tarare et Thizy, dans la 4e.
--
-- CE QUI EST POSÉ. 16 rattachements changent d'unité, sur place (pas `106`) :
-- 69-01@1857 → 69-04@1857. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p278_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p278_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p278_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p278_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t278;
CREATE TEMP TABLE t278 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('69-01@1857', '69-04@1857')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '6929' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t278) <> 16
       OR EXISTS (SELECT 1 FROM t278 WHERE valid_from <> DATE '1857-01-01'
                                        OR valid_to <> DATE '1863-01-01') THEN
        RAISE EXCEPTION '278 : 16 rattachements de 1857 à 1863 attendus, trouvé %',
            (SELECT count(*) FROM t278);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 4e (16, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t278 WHERE actuel = '69-01@1857' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '69-04@1857'
      FROM t278 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '69-01@1857'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p278_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '69-01@1857', '69-04@1857' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p278_trace;
\endif

\echo '=== Recette : circonscription de Tarare en 1860 (69-04@1857, 16 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1860-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t278)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 278
\endif

-- ═══════════════════════════════════════════════════════════
-- § 279 — Villeurbanne et ses voisines dans la 4e de l'Isère, 1852-1857
-- ═══════════════════════════════════════════════════════════
\if :_e279
-- ============================================================================
-- histgis — avant_1945.sql § 279 (24 décembre 2026)
--
--   psql -d histgis -v etape=279 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=279 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=279 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : dans la 4e de l'Isère en 1852-1857.
--
-- Les quatre communes : Villeurbanne (40608), Bron (6036), Vaulx-en-Velin
-- (39055), Vénissieux (39301).
--
-- LE DÉFAUT. La règle du Rhône prenait La Guillotière de l'atlas (p. 512) pour
-- le canton de Villeurbanne et le mettait dans la 3e. L'atlas ne dessine ces
-- communes dans le Rhône qu'à partir de 1857. Elles y passent par le décret du
-- 24 mars 1852 (`cantons/annexe_vii.csv`), après la fixation des
-- circonscriptions : elles restent dans celle de Meyzieu et de
-- Saint-Symphorien-d'Ozon, la 4e de l'Isère. Leur canton ne change pas.
--
-- CE QUI EST POSÉ. 4 rattachements changent d'unité, sur place (pas `106`) :
-- 69-03@1852 → 38-04@1852. Après un rebuild, `106` les remet dans le Rhône
-- (la composition donne un canton entier) et cette étape reste nécessaire.
--
-- Réversible : `p279_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p279_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p279_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p279_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t279;
CREATE TEMP TABLE t279 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('69-03@1852', '38-04@1852')
   AND m.atom_id IN ('40608', '6036', '39055', '39301');

DO $$
BEGIN
    IF (SELECT count(*) FROM t279) <> 4
       OR EXISTS (SELECT 1 FROM t279 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1857-01-01') THEN
        RAISE EXCEPTION '279 : 4 rattachements de 1852 à 1857 attendus, trouvé %',
            (SELECT count(*) FROM t279);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 4e de l''Isère (4, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t279 WHERE actuel = '69-03@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '38-04@1852'
      FROM t279 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '69-03@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p279_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '69-03@1852', '38-04@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p279_trace;
\endif

\echo '=== Recette : circonscription des quatre communes en 1855 (38-04@1852, 4 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1855-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t279)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 279
\endif

-- ═══════════════════════════════════════════════════════════
-- § 280 — Issy-l'Évêque dans la 3e de Saône-et-Loire, 1863-1870
-- ═══════════════════════════════════════════════════════════
\if :_e280
-- ============================================================================
-- histgis — avant_1945.sql § 280 (24 décembre 2026)
--
--   psql -d histgis -v etape=280 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=280 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=280 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Issy-l'Évêque dans la 3e en 1863-1870.
--
-- LE DÉFAUT. La règle de 1863 prenait tout l'arrondissement d'Autun pour la 1re,
-- canton (7122) compris. L'atlas (p. 533, photo 76, relue) trace un trait épais
-- entre Issy-l'Évêque et Mesvres, et un trait fin avec Bourbon-Lancy,
-- Gueugnon et Toulon-sur-Arroux, dans la 3e.
--
-- CE QUI EST POSÉ. 7 rattachements changent d'unité, sur place (pas `106`) :
-- 71-01@1863 → 71-03@1863. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p280_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p280_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p280_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p280_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t280;
CREATE TEMP TABLE t280 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('71-01@1863', '71-03@1863')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7122' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t280) <> 7
       OR EXISTS (SELECT 1 FROM t280 WHERE valid_from <> DATE '1863-01-01'
                                        OR valid_to <> DATE '1870-01-01') THEN
        RAISE EXCEPTION '280 : 7 rattachements de 1863 à 1870 attendus, trouvé %',
            (SELECT count(*) FROM t280);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 3e (7, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t280 WHERE actuel = '71-01@1863' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '71-03@1863'
      FROM t280 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '71-01@1863'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p280_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '71-01@1863', '71-03@1863' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p280_trace;
\endif

\echo '=== Recette : circonscription d''Issy-l''Évêque en 1865 (71-03@1863, 7 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1865-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t280)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 280
\endif

-- ═══════════════════════════════════════════════════════════
-- § 281 — Marolles-les-Braults dans la 7e de la Sarthe, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e281
-- ============================================================================
-- histgis — avant_1945.sql § 281 (24 décembre 2026)
--
--   psql -d histgis -v etape=281 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=281 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=281 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Marolles-les-Braults dans la 7e en 1831-1848.
--
-- LE DÉFAUT. La règle rangeait le canton (7222) dans la 6e. L'atlas (p. 538,
-- photo 78, relue agrandie) ferme Marolles de traits épais vers Mamers,
-- Bonnétable et Ballon, et d'un trait fin vers Beaumont, dans la 7e.
--
-- CE QUI EST POSÉ. 18 rattachements changent d'unité, sur place (pas `106`) :
-- 72-06@1831 → 72-07@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p281_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p281_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p281_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p281_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t281;
CREATE TEMP TABLE t281 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('72-06@1831', '72-07@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7222' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t281) <> 18
       OR EXISTS (SELECT 1 FROM t281 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '281 : 18 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t281);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 7e (18, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t281 WHERE actuel = '72-06@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '72-07@1831'
      FROM t281 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '72-06@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p281_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '72-06@1831', '72-07@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p281_trace;
\endif

\echo '=== Recette : circonscription de Marolles-les-Braults en 1840 (72-07@1831, 18 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t281)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 281
\endif

-- ═══════════════════════════════════════════════════════════
-- § 282 — Le Mans-2 dans la 2e de la Sarthe, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e282
-- ============================================================================
-- histgis — avant_1945.sql § 282 (24 décembre 2026)
--
--   psql -d histgis -v etape=282 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=282 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=282 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : vérifier les cantons du Mans en
-- 1831-1848. Résultat de la relecture : Le Mans-2 dans la 2e.
--
-- LE DÉFAUT. La règle rangeait le canton (7220) dans la 1re. L'atlas (p. 538,
-- photo 78, relue agrandie) donne à la 1re la seule bande de Le Mans I, fermée
-- de traits épais, et marque « 2 » Le Mans II et III, séparés d'un trait fin.
--
-- CE QUI EST POSÉ. 7 rattachements changent d'unité, sur place (pas `106`) :
-- 72-01@1831 → 72-02@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p282_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p282_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p282_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p282_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t282;
CREATE TEMP TABLE t282 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('72-01@1831', '72-02@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7220' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t282) <> 7
       OR EXISTS (SELECT 1 FROM t282 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '282 : 7 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t282);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 2e (7, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t282 WHERE actuel = '72-01@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '72-02@1831'
      FROM t282 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '72-01@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p282_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '72-01@1831', '72-02@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p282_trace;
\endif

\echo '=== Recette : circonscription de Le Mans-2 en 1840 (72-02@1831, 7 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t282)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 282
\endif

-- ═══════════════════════════════════════════════════════════
-- § 283 — La Suze-sur-Sarthe et Écommoy dans la 3e de la Sarthe, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e283
-- ============================================================================
-- histgis — avant_1945.sql § 283 (24 décembre 2026)
--
--   psql -d histgis -v etape=283 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=283 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=283 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : La Suze-sur-Sarthe et Écommoy dans la 3e en 1831-1848.
--
-- LE DÉFAUT. La règle rangeait les cantons (7231, 7209) dans la 2e. L'atlas
-- (p. 538, photo 78, relue agrandie) les ferme de traits épais vers Le Mans et
-- les relie entre eux, puis à Loué, par des traits fins, dans la 3e.
--
-- CE QUI EST POSÉ. 21 rattachements changent d'unité, sur place (pas `106`) :
-- 72-02@1831 → 72-03@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p283_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p283_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p283_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p283_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t283;
CREATE TEMP TABLE t283 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('72-02@1831', '72-03@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id IN ('7231', '7209') AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t283) <> 21
       OR EXISTS (SELECT 1 FROM t283 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '283 : 21 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t283);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 3e (21, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t283 WHERE actuel = '72-02@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '72-03@1831'
      FROM t283 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '72-02@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p283_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '72-02@1831', '72-03@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p283_trace;
\endif

\echo '=== Recette : circonscription de La Suze-sur-Sarthe et Écommoy en 1840 (72-03@1831, 21 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t283)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 283
\endif

-- ═══════════════════════════════════════════════════════════
-- § 284 — Ballon et Marolles-les-Braults dans la 1re de la Sarthe, 1852-1870
-- ═══════════════════════════════════════════════════════════
\if :_e284
-- ============================================================================
-- histgis — avant_1945.sql § 284 (24 décembre 2026)
--
--   psql -d histgis -v etape=284 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=284 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=284 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 24 décembre 2026) : Ballon et Marolles-les-Braults dans la 1re en 1852-1870.
--
-- LE DÉFAUT. La règle rangeait les cantons (7201, 7222) dans la 4e. L'atlas
-- (p. 538, photo 78, relue agrandie) relie Marolles à Ballon, et Ballon à
-- Le Mans I et à Montfort, par des traits fins, dans la 1re.
--
-- CE QUI EST POSÉ. 31 rattachements changent d'unité, sur place (pas `106`) :
-- 72-04@1852 → 72-01@1852. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p284_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p284_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p284_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p284_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t284;
CREATE TEMP TABLE t284 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('72-04@1852', '72-01@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id IN ('7201', '7222') AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t284) <> 31
       OR EXISTS (SELECT 1 FROM t284 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1870-01-01') THEN
        RAISE EXCEPTION '284 : 31 rattachements de 1852 à 1870 attendus, trouvé %',
            (SELECT count(*) FROM t284);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 1re (31, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t284 WHERE actuel = '72-04@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '72-01@1852'
      FROM t284 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '72-04@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p284_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '72-04@1852', '72-01@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p284_trace;
\endif

\echo '=== Recette : circonscription de Ballon et Marolles-les-Braults en 1860 (72-01@1852, 31 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1860-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t284)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 284
\endif

-- ═══════════════════════════════════════════════════════════
-- § 285 — Le Havre 1928-1940 : le 4e canton partagé entre la 1re et la 2e
-- ═══════════════════════════════════════════════════════════
\if :_e285
-- ============================================================================
-- histgis — avant_1945.sql § 285 (24 décembre 2026)
--
--   psql -d histgis -v etape=285 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v atomes=1 -v etape=285 -f sql/avant_1945.sql    -- fractions seules, AVANT 98
--   psql -d histgis -1 -v appliquer=1 -v etape=285 -f sql/avant_1945.sql  -- pose
--   psql -d histgis -1 -v defaire=1 -v etape=285 -f sql/avant_1945.sql    -- puis rejouer 98
--
-- LA SOURCE. Loi du 21 juillet 1927 (JO du 22), tableau, p. 7574
-- (`sources/circo_1927/JO_1927-07-22_lois_et_decrets.djvu`, vue 30) :
--   Le Havre-1 : 1er, 2e et 3e cantons ; 4e canton, partie urbaine et sections
--   81, 82, 83, 91 et 93 ;
--   Le Havre-2 : 4e canton, partie rurale moins ces sections ; 5e et 6e cantons ;
--   sept communes du canton de Montivilliers (déjà en base).
-- La limite, voie par voie, est chez Gaudillère, plan « Le Havre 1928-1940 »
-- (photo d'Adrien, 24 décembre 2026) : rue Salvador-Allende, escalier et rue de
-- Montmorency, boulevard de Graville, voie ferrée, rue des Chantiers, quai du
-- Rhin ; l'ouest en 1re, l'est en 2e.
--
-- LE DÉFAUT. La ville entière était dans une unité fictive, « Le Havre (1-2) ».
-- Non coupée, elle prenait aussi le contour nu de l'ANR (les quais), quand ses
-- cantons, coupés, prenaient le contour rempli : d'où deux tracés du port.
--
-- CE QUI EST POSÉ. Le modèle de Saint-Étienne (`§ 260`) : l'unité Le Havre-1,
-- qui manquait ; une fraction par circonscription (`16833#c28-1`, `-2`), au seul
-- niveau circo ; une ligne (`76351-c28-1`, `cartes/coupes_ville_circo.csv`). La
-- commune perd « Le Havre (1-2) » en 1928-1941 (gardé dans `p285_retire`) ;
-- 1889-1919 ne change pas. Les cantons ne changent pas.
--
-- Réversible, rejouable : `p285_trace`, `p285_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p285_trace (
    quoi text NOT NULL CHECK (quoi IN ('atom', 'membership', 'unit')),
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p285_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t285;
CREATE TEMP TABLE t285 (atom_id text, unit_id text, nom text);
INSERT INTO t285 VALUES
    ('16833#c28-1', 'U76V3@1928', 'Le Havre-1'),
    ('16833#c28-2', 'U7604@1902', 'Le Havre-2');

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p285_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p285_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p285_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p285_trace WHERE quoi IN ('membership', 'unit');
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p285_retire;
DELETE FROM p285_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
DELETE FROM atom a USING p285_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p285_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

-- Les fractions, avant `98` : leurs ancres ont une clé étrangère. Un rejeu ne
-- les retire pas, leurs ancres partiraient avec.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla
      FROM t285 f JOIN atom a ON a.atom_id = '16833#7630'
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p285_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t285 f JOIN atom_geom g ON g.atom_id = '16833#7630'
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\endif

\if :{?atomes}
\echo '=== Fractions seules (attendu : 2)'
SELECT count(*) FROM atom WHERE atom_id IN (SELECT atom_id FROM t285);
\else

\echo '=== Circonscription à retirer à la commune (attendu : 1 ; 0 à blanc si c''est déjà fait)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.atom_id = '16833' AND m.niveau = 'circo'
   AND m.periode && daterange('1928-01-01', '1941-01-01');

\if :{?appliquer}
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = 'U7604@1902' AND nom = 'Le Havre-2') THEN
        RAISE EXCEPTION '285 : Le Havre-2 attendue sous U7604@1902';
    END IF;
    IF (SELECT array_agg(m.atom_id || ' ' || m.unit_id || ' ' || m.valid_from || ' ' || m.valid_to)
          FROM membership m JOIN atom a USING (atom_id)
         WHERE a.cassini = '16833' AND m.niveau = 'circo'
           AND m.periode && daterange('1928-01-01', '1941-01-01'))
       IS DISTINCT FROM ARRAY['16833 U7680@1902 1928-01-01 1941-01-01'] THEN
        RAISE EXCEPTION '285 : Le Havre (1-2) attendue seule sur la commune en 1928-1941';
    END IF;
END $$;
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    VALUES ('U76V3@1928', 'circo', '76', '7603', 'uninominal', 1928, 'Le Havre-1')
    RETURNING unit_id)
INSERT INTO p285_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
VALUES ('U76V3@1928', 'Le Havre-1', DATE '1928-01-01', DATE '1941-01-01');
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '16833' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
    RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p285_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT * FROM del;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', DATE '1928-01-01', DATE '1941-01-01' FROM t285
    RETURNING membership_id)
INSERT INTO p285_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace (attendu : 2 atom, 2 membership, 1 unit)'
SELECT quoi, count(*) FROM p285_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Le Havre en 1935, niveau circo'
SELECT m.atom_id, m.unit_id, u.nom FROM membership m JOIN atom a USING (atom_id) JOIN unit u USING (unit_id)
 WHERE a.cassini = '16833' AND m.niveau = 'circo' AND m.periode @> DATE '1935-01-01' ORDER BY 1;
\endif
\endif
-- fin du § 285
\endif

-- ═══════════════════════════════════════════════════════════
-- § 286 — Cologne dans la 4e du Gers, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e286
-- ============================================================================
-- histgis — avant_1945.sql § 286 (25 décembre 2026)
--
--   psql -d histgis -v etape=286 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=286 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=286 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 25 décembre 2026) : Cologne dans la 4e en 1831-1848.
--
-- LE DÉFAUT. Le canton (3205) était dans la 1re, celle d'Auch, par héritage de
-- la lecture « Auch » de 1815, corrigée le 21 décembre 2026 ; la règle portait
-- un doute écrit. Le découpage de 1831 est celui de 1815 (Wikipédia, liste des
-- circonscriptions du Gers), où Cologne suit Lombez, devenu la 4e. La page de
-- l'atlas n'est plus dans photos/ : non relue.
--
-- CE QUI EST POSÉ. 13 rattachements changent d'unité, sur place (pas `106`) :
-- 32-01@1831 → 32-04@1831. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p286_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p286_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p286_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p286_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t286;
CREATE TEMP TABLE t286 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('32-01@1831', '32-04@1831')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '3205' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t286) <> 13
       OR EXISTS (SELECT 1 FROM t286 WHERE valid_from <> DATE '1831-01-01'
                                        OR valid_to <> DATE '1848-01-01') THEN
        RAISE EXCEPTION '286 : 13 rattachements de 1831 à 1848 attendus, trouvé %',
            (SELECT count(*) FROM t286);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 4e (13, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t286 WHERE actuel = '32-01@1831' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '32-04@1831'
      FROM t286 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '32-01@1831'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p286_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '32-01@1831', '32-04@1831' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p286_trace;
\endif

\echo '=== Recette : circonscription de Cologne en 1840 (32-04@1831, 13 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1840-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t286)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 286
\endif

-- ═══════════════════════════════════════════════════════════
-- § 287 — Brie-Comte-Robert et Tournan-en-Brie dans la 1re de Seine-et-Marne, 1852-1863
-- ═══════════════════════════════════════════════════════════
\if :_e287
-- ============================================================================
-- histgis — avant_1945.sql § 287 (25 décembre 2026)
--
--   psql -d histgis -v etape=287 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=287 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=287 -f sql/avant_1945.sql
--
-- LA DÉCISION (Adrien, 25 décembre 2026) : ces deux cantons dans la 1re en 1852-1863.
--
-- LE DÉFAUT. Les deux cantons (7702, 7728) étaient dans la 3e. L'atlas (page qui
-- suit la p. 598, relue) : « Même découpage que de 1820 à 1831 », et la 1re de
-- 1852 est la 3e de 1820, où ils sont avec Melun et Fontainebleau. Le `§ 270`
-- avait laissé 1852 tel quel ; cette décision-ci la remplace.
--
-- CE QUI EST POSÉ. 30 rattachements changent d'unité, sur place (pas `106`) :
-- 77-03@1852 → 77-01@1852. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- Réversible : `p287_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p287_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p287_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p287_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t287;
CREATE TEMP TABLE t287 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('77-03@1852', '77-01@1852')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id IN ('7702', '7728') AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t287) <> 30
       OR EXISTS (SELECT 1 FROM t287 WHERE valid_from <> DATE '1852-01-01'
                                        OR valid_to <> DATE '1863-01-01') THEN
        RAISE EXCEPTION '287 : 30 rattachements de 1852 à 1863 attendus, trouvé %',
            (SELECT count(*) FROM t287);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans la 1re (30, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t287 WHERE actuel = '77-03@1852' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '77-01@1852'
      FROM t287 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '77-03@1852'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p287_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '77-03@1852', '77-01@1852' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p287_trace;
\endif

\echo '=== Recette : circonscription des deux cantons en 1857 (77-01@1852, 30 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1857-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t287)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 287
\endif

-- ═══════════════════════════════════════════════════════════
-- § 288 — Marly-le-Roi dans le collège unique de Versailles, 1815-1820
-- ═══════════════════════════════════════════════════════════
\if :_e288
-- ============================================================================
-- histgis — avant_1945.sql § 288 (25 décembre 2026)
--
--   psql -d histgis -v etape=288 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=288 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=288 -f sql/avant_1945.sql
--
-- LA DEMANDE (Adrien, 25 décembre 2026) : une seule circonscription de Versailles en 1815.
--
-- LE DÉFAUT. Le canton de Marly-le-Roi (7824) formait seul un « collège de
-- Versailles-3 » qui n'a pas existé : la règle reprend Versailles-1 de 1876, sans
-- Marly, alors dans Versailles-3, et le canton oublié gardait ce nom. L'atlas
-- (planche de 1815, relue) n'a qu'un collège de Versailles, Marly compris, par
-- des traits fins.
--
-- CE QUI EST POSÉ. 16 rattachements changent d'unité, sur place (pas `106`) :
-- 78-Versailles-3@1815 → 78-Versailles@1815. Après un rebuild, `106` lit la composition corrigée
-- et il n'y a rien à reclasser.
--
-- L'unité 78-Versailles-3@1815 reste, vide : `defaire` en a besoin.
--
-- Réversible : `p288_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p288_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p288_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p288_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t288;
CREATE TEMP TABLE t288 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id IN ('78-Versailles-3@1815', '78-Versailles@1815')
   AND EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7824' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t288) <> 16
       OR EXISTS (SELECT 1 FROM t288 WHERE valid_from <> DATE '1815-01-01'
                                        OR valid_to <> DATE '1820-01-01') THEN
        RAISE EXCEPTION '288 : 16 rattachements de 1815 à 1820 attendus, trouvé %',
            (SELECT count(*) FROM t288);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé dans Versailles (16, ou 0 si c''est déjà fait)'
SELECT atom_id, actuel, valid_from, valid_to
  FROM t288 WHERE actuel = '78-Versailles-3@1815' ORDER BY atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = '78-Versailles@1815'
      FROM t288 p
     WHERE m.membership_id = p.membership_id AND p.actuel = '78-Versailles-3@1815'
    RETURNING m.membership_id, m.atom_id)
INSERT INTO p288_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, '78-Versailles-3@1815', '78-Versailles@1815' FROM up;
\echo '=== Trace'
SELECT count(*) FROM p288_trace;
\endif

\echo '=== Recette : circonscription de Marly-le-Roi en 1817 (78-Versailles@1815, 16 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m
 WHERE m.niveau = 'circo' AND m.periode @> DATE '1817-01-01'
   AND m.atom_id IN (SELECT atom_id FROM t288)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 288
\endif

-- ═══════════════════════════════════════════════════════════
-- § 289 — Marly-le-Roi dans la 4e de Seine-et-Oise, 1820-1831, et dans la 2e, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e289
-- ============================================================================
-- histgis — avant_1945.sql § 289 (25 décembre 2026)
--
--   psql -d histgis -v etape=289 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=289 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=289 -f sql/avant_1945.sql
--
-- LE DÉFAUT. Le même qu'au § 288 : le canton de Marly-le-Roi (7824) formait seul
-- une circonscription « Versailles-3 » qui n'a pas existé. Atlas (planches de
-- 1820-1831 et 1831-1848, relues) : traits fins avec Poissy, Saint-Germain et
-- Sèvres, dans la 4e puis dans la 2e. Décision d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 32 rattachements changent d'unité, sur place (pas `106`) :
-- 78-Versailles-3@1820 → 78-04@1820 (16), 78-Versailles-3@1831 → 78-02@1831 (16).
-- Après un rebuild, `106` lit la composition corrigée et il n'y a rien à
-- reclasser. Les deux unités Versailles-3 restent, vides : `defaire` en a besoin.
--
-- Réversible : `p289_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p289_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p289_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p289_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t289;
CREATE TEMP TABLE t289 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('78-Versailles-3@1820', '78-04@1820', DATE '1820-01-01', DATE '1831-01-01'),
        ('78-Versailles-3@1831', '78-02@1831', DATE '1831-01-01', DATE '1848-01-01')
       ) AS r(ancien, nouveau, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = '7824' AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t289 WHERE nouveau = '78-04@1820') <> 16
       OR (SELECT count(*) FROM t289 WHERE nouveau = '78-02@1831') <> 16
       OR EXISTS (SELECT 1 FROM t289 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '289 : 16 rattachements par période attendus, trouvé % en tout',
            (SELECT count(*) FROM t289);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (16 et 16, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t289 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t289 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p289_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p289_trace;
\endif

\echo '=== Recette : circonscriptions de Marly-le-Roi (78-02@1831 et 78-04@1820, 16 et 16 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t289 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 289
\endif

-- ═══════════════════════════════════════════════════════════
-- § 292 — Somme, 1857-1863 : Gamaches, Hallencourt et Moyenneville dans la 1re, Albert dans la 5e
-- ═══════════════════════════════════════════════════════════
\if :_e292
-- ============================================================================
-- histgis — avant_1945.sql § 292 (25 décembre 2026)
--
--   psql -d histgis -v etape=292 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=292 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=292 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1857 partait de celle de 1863 et n'y déplaçait que
-- Corbie. Gamaches (8022), Hallencourt (8023) et Moyenneville (8029) restaient
-- dans la 2e, Albert (8006) dans la 4e. Atlas (planche de 1857-1863, relue) :
-- les trois premiers dans la 1re, Albert dans la 5e. Demande d'Adrien, 25
-- décembre 2026.
--
-- CE QUI EST POSÉ. 78 rattachements changent d'unité, sur place (pas `106`) :
-- 80-02@1857 → 80-01@1857 (52), 80-04@1857 → 80-05@1857 (26). Après un rebuild,
-- `106` lit la composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p292_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p292_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p292_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p292_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t292;
CREATE TEMP TABLE t292 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('80-02@1857', '80-01@1857', ARRAY['8022', '8023', '8029'], DATE '1857-01-01', DATE '1863-01-01'),
        ('80-04@1857', '80-05@1857', ARRAY['8006'], DATE '1857-01-01', DATE '1863-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t292 WHERE nouveau = '80-01@1857') <> 52
       OR (SELECT count(*) FROM t292 WHERE nouveau = '80-05@1857') <> 26
       OR EXISTS (SELECT 1 FROM t292 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '292 : 52 et 26 rattachements attendus, trouvé % en tout',
            (SELECT count(*) FROM t292);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (52 et 26, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t292 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t292 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p292_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p292_trace;
\endif

\echo '=== Recette : circonscriptions des quatre cantons (80-01@1857 et 80-05@1857, 52 et 26 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t292 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 292
\endif

-- ═══════════════════════════════════════════════════════════
-- § 293 — Somme, 1863-1870 : Gamaches, Hallencourt et Moyenneville dans la 1re ; Albert (5e) et Conty (4e), 1863-1869
-- ═══════════════════════════════════════════════════════════
\if :_e293
-- ============================================================================
-- histgis — avant_1945.sql § 293 (25 décembre 2026)
--
--   psql -d histgis -v etape=293 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=293 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=293 -f sql/avant_1945.sql
--
-- LE DÉFAUT. Le même qu'au § 292, à sa source : la règle de 1869 laissait à la 2e
-- Gamaches (8022), Hallencourt (8023) et Moyenneville (8029), pris avec
-- l'Abbeville-2 de 1876, et celle de 1863 en héritait, avec Albert (8006) dans
-- la 4e et Conty (8017) dans la 1re. Atlas (planches de 1863-1869 et de
-- 1869-1870, relues) : les trois premiers dans la 1re aux deux périodes ; en
-- 1863-1869, Albert dans la 5e et Conty dans la 4e. Décision d'Adrien, 25
-- décembre 2026.
--
-- CE QUI EST POSÉ. 157 rattachements changent d'unité, sur place (pas `106`) :
-- 80-02@1863 → 80-01@1863 (52), 80-04@1863 → 80-05@1863 (26),
-- 80-01@1863 → 80-04@1863 (27), 80-02@1869 → 80-01@1869 (52). Après un rebuild,
-- `106` lit la composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p293_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p293_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p293_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p293_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t293;
CREATE TEMP TABLE t293 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('80-02@1863', '80-01@1863', ARRAY['8022', '8023', '8029'], DATE '1863-01-01', DATE '1869-01-01'),
        ('80-04@1863', '80-05@1863', ARRAY['8006'], DATE '1863-01-01', DATE '1869-01-01'),
        ('80-01@1863', '80-04@1863', ARRAY['8017'], DATE '1863-01-01', DATE '1869-01-01'),
        ('80-02@1869', '80-01@1869', ARRAY['8022', '8023', '8029'], DATE '1869-01-01', DATE '1870-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t293 WHERE nouveau = '80-01@1863') <> 52
       OR (SELECT count(*) FROM t293 WHERE nouveau = '80-04@1863') <> 27
       OR (SELECT count(*) FROM t293 WHERE nouveau = '80-01@1869') <> 52
       OR (SELECT count(*) FROM t293 WHERE nouveau = '80-05@1863') <> 26
       OR EXISTS (SELECT 1 FROM t293 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '293 : 52, 26, 27 et 52 rattachements attendus, trouvé % en tout',
            (SELECT count(*) FROM t293);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (157 en tout, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t293 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t293 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p293_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p293_trace;
\endif

\echo '=== Recette : circonscriptions des cinq cantons (une fois posé : 80-01@1863 52, 80-04@1863 27, 80-05@1863 26, 80-01@1869 52)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t293 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 293
\endif

-- ═══════════════════════════════════════════════════════════
-- § 294 — Toulon 1928-1940 : le 1er canton partagé entre la 1re et la 2e
-- ═══════════════════════════════════════════════════════════
\if :_e294
-- ============================================================================
-- histgis — avant_1945.sql § 294 (25 décembre 2026)
--
--   psql -d histgis -v etape=294 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v atomes=1 -v etape=294 -f sql/avant_1945.sql    -- fractions seules, AVANT 98
--   psql -d histgis -1 -v appliquer=1 -v etape=294 -f sql/avant_1945.sql  -- pose
--   psql -d histgis -1 -v defaire=1 -v etape=294 -f sql/avant_1945.sql    -- puis rejouer 98
--
-- LA SOURCE. Gaudillère, plan « 1928-1940 » de Toulon (photo d'Adrien, 25 décembre
-- 2026), qui renvoie à l'arrêté préfectoral du 2 avril 1928 :
--   Toulon-1 : 2e et 3e cantons, et l'est du 1er ;
--   Toulon-2 : l'ouest du 1er canton ; Toulon-3 : le 4e canton.
-- Le 1er canton est coupé par : avenue du Maréchal-Lyautey, rue du Roi-René,
-- avenue de l'Élysée, rue Thiers, boulevard L.-Picon, rue Janvier, route de
-- Plaisance, voie ferrée, rues A.-Mabily, Tourville, Antoine, boulevard du Faron.
-- 1er et 2e cantons : unités 8327 et 8328, nommées « Toulon-Est » et « -Ouest ».
--
-- LE DÉFAUT. La ville entière était dans une unité fictive, « Toulon (1-2-3) ».
--
-- CE QUI EST POSÉ. Le modèle du Havre (`§ 285`) : l'unité Toulon-1, qui manquait ;
-- une fraction par circonscription (`37812#c28-1` à `-3`), au seul niveau circo ;
-- deux lignes (`83137-c28-1`, `-2`, `cartes/coupes_ville_circo.csv`). La commune
-- perd « Toulon (1-2-3) » (gardé dans `p294_retire`). Les cantons ne changent
-- pas. 1914-1919, par cantons entiers, est dans `circo_1945_1986.sql § 123`.
--
-- Réversible, rejouable : `p294_trace`, `p294_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p294_trace (
    quoi text NOT NULL CHECK (quoi IN ('atom', 'membership', 'unit')),
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p294_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t294;
CREATE TEMP TABLE t294 (atom_id text, unit_id text, nom text);
INSERT INTO t294 VALUES
    ('37812#c28-1', 'U83V1@1928', 'Toulon-1'),
    ('37812#c28-2', 'U8304@1928', 'Toulon-2'),
    ('37812#c28-3', 'U8305@1928', 'Toulon-3');

\if :{?defaire}
\set rendre 1
\elif :{?atomes}
\elif :{?appliquer}
\set rendre 1
\endif

\if :{?rendre}
DELETE FROM membership m USING p294_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p294_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p294_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p294_trace WHERE quoi IN ('membership', 'unit');
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p294_retire;
DELETE FROM p294_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
DELETE FROM atom a USING p294_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM p294_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

-- Les fractions, avant `98` : leurs ancres ont une clé étrangère. Un rejeu ne
-- les retire pas, leurs ancres partiraient avec.
\if :{?appliquer}
\set creer 1
\elif :{?atomes}
\set creer 1
\endif
\if :{?creer}
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT f.atom_id, a.cassini, true, a.insee_geofla
      FROM t294 f JOIN atom a ON a.atom_id = '37812#8329'
     WHERE NOT EXISTS (SELECT 1 FROM atom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p294_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t294 f JOIN atom_geom g ON g.atom_id = '37812#8329'
 WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);
\endif

\if :{?atomes}
\echo '=== Fractions seules (attendu : 3)'
SELECT count(*) FROM atom WHERE atom_id IN (SELECT atom_id FROM t294);
\else

\echo '=== Circonscription à retirer à la commune (attendu : 1 ; 0 à blanc si c''est déjà fait)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.atom_id = '37812' AND m.niveau = 'circo'
   AND m.periode && daterange('1928-01-01', '1941-01-01');

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM unit WHERE (unit_id, nom) IN (('U8304@1928', 'Toulon-2'), ('U8305@1928', 'Toulon-3'))) <> 2 THEN
        RAISE EXCEPTION '294 : Toulon-2 et Toulon-3 attendues sous U8304@1928 et U8305@1928';
    END IF;
    IF (SELECT array_agg(m.atom_id || ' ' || m.unit_id || ' ' || m.valid_from || ' ' || m.valid_to)
          FROM membership m JOIN atom a USING (atom_id)
         WHERE a.cassini = '37812' AND m.niveau = 'circo'
           AND m.periode && daterange('1928-01-01', '1941-01-01'))
       IS DISTINCT FROM ARRAY['37812 U8380@1928 1928-01-01 1941-01-01'] THEN
        RAISE EXCEPTION '294 : Toulon (1-2-3) attendue seule sur la commune en 1928-1941';
    END IF;
END $$;
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom)
    VALUES ('U83V1@1928', 'circo', '83', '8303', 'uninominal', 1928, 'Toulon-1')
    RETURNING unit_id)
INSERT INTO p294_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
VALUES ('U83V1@1928', 'Toulon-1', DATE '1928-01-01', DATE '1941-01-01');
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '37812' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
    RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p294_retire (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT * FROM del;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', DATE '1928-01-01', DATE '1941-01-01' FROM t294
    RETURNING membership_id)
INSERT INTO p294_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace (attendu : 3 atom, 3 membership, 1 unit)'
SELECT quoi, count(*) FROM p294_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Toulon en 1935, niveau circo'
SELECT m.atom_id, m.unit_id, u.nom FROM membership m JOIN atom a USING (atom_id) JOIN unit u USING (unit_id)
 WHERE a.cassini = '37812' AND m.niveau = 'circo' AND m.periode @> DATE '1935-01-01' ORDER BY 1;
\endif
\endif
-- fin du § 294
\endif

-- ═══════════════════════════════════════════════════════════
-- § 295 — Vaucluse, 1820-1831 : la 1re au sud, la 2e au nord
-- ═══════════════════════════════════════════════════════════
\if :_e295
-- ============================================================================
-- histgis — avant_1945.sql § 295 (25 décembre 2026)
--
--   psql -d histgis -v etape=295 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=295 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=295 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1820 copiait celle de 1869 : la 1re au nord et la 2e au
-- sud. Atlas (planche de 1820-1831, relue) : la 1re au sud, arrondissements
-- d'Avignon et d'Apt ; la 2e au nord, ceux d'Orange et de Carpentras, Pernes,
-- Mormoiron et Sault compris. Demande d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 125 rattachements changent d'unité, sur place (pas `106`) :
-- 84-01@1820 → 84-02@1820 (59), 84-02@1820 → 84-01@1820 (66). Avignon-Nord,
-- Bédarrides, Pernes, Mormoiron et Sault gardent leur numéro. Après un rebuild,
-- `106` lit la composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p295_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p295_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p295_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p295_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t295;
CREATE TEMP TABLE t295 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('84-01@1820', '84-02@1820', ARRAY['8404', '8406', '8409', '8410', '8414', '8416', '8417', '8421', '8422'], DATE '1820-01-01', DATE '1831-01-01'),
        ('84-02@1820', '84-01@1820', ARRAY['8401', '8403', '8407', '8408', '8411', '8412', '8413', '8419'], DATE '1820-01-01', DATE '1831-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t295 WHERE nouveau = '84-02@1820') <> 59
       OR (SELECT count(*) FROM t295 WHERE nouveau = '84-01@1820') <> 66
       OR EXISTS (SELECT 1 FROM t295 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '295 : 59 et 66 rattachements attendus, trouvé % en tout',
            (SELECT count(*) FROM t295);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (59 et 66, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t295 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t295 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p295_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p295_trace;
\endif

\echo '=== Recette : circonscriptions des dix-sept cantons (84-01@1820 66 et 84-02@1820 59 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t295 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 295
\endif

-- ═══════════════════════════════════════════════════════════
-- § 296 — Vendée, 1815-1820 : Rocheservière et Le Poiré-sur-Vie dans Napoléon
-- ═══════════════════════════════════════════════════════════
\if :_e296
-- ============================================================================
-- histgis — avant_1945.sql § 296 (25 décembre 2026)
--
--   psql -d histgis -v etape=296 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=296 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=296 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1815 reprenait pour Les Sables-d'Olonne la 3e de 1869, avec
-- Rocheservière (8522) et Le Poiré-sur-Vie (8520). Atlas (planche de 1815, relue) :
-- les deux cantons dans Napoléon. Demande d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 14 rattachements changent d'unité, sur place (pas `106`) :
-- 85-Les Sables-d'Olonne@1815 → 85-Napoléon@1815. Après un rebuild, `106` lit la
-- composition corrigée et il n'y a rien à reclasser. `cantons.sql § 241`, qui
-- corrige aussi 1815, ne touche pas ces communes.
--
-- Réversible : `p296_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p296_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p296_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p296_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t296;
CREATE TEMP TABLE t296 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('85-Les Sables-d''Olonne@1815', '85-Napoléon@1815', ARRAY['8520', '8522'], DATE '1815-01-01', DATE '1820-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t296 WHERE nouveau = '85-Napoléon@1815') <> 14
       OR EXISTS (SELECT 1 FROM t296 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '296 : 14 rattachements attendus, trouvé % en tout',
            (SELECT count(*) FROM t296);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (14, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t296 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t296 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p296_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p296_trace;
\endif

\echo '=== Recette : collège des deux cantons (85-Napoléon@1815, 14 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t296 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 296
\endif

-- ═══════════════════════════════════════════════════════════
-- § 297 — 1831-1848 : les numéros de l'atlas dans cinq départements
-- ═══════════════════════════════════════════════════════════
\if :_e297
-- ============================================================================
-- histgis — avant_1945.sql § 297 (25 décembre 2026)
--
--   psql -d histgis -v etape=297 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=297 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=297 -f sql/avant_1945.sql
--
-- LE DÉFAUT. En Seine-et-Marne, Deux-Sèvres, Vaucluse, Vienne et Yonne, les
-- circonscriptions de 1831-1848 gardaient le nom du collège de 1815, « même
-- découpage qu'en 1815 ». L'atlas les numérote, comme les 81 autres départements.
-- Pour Montmorillon il imprime « 2ème » : coquille pour la 5e, la 2e étant
-- Châtellerault. Décision d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 23 unités numérotées, et tous les rattachements des 23 unités
-- nommées passent à elles ; aucun territoire ne change. Les unités nommées restent,
-- vides : `defaire` en a besoin. Après un rebuild, `106` lit la composition
-- corrigée, crée lui-même les unités numérotées, et il n'y a rien à faire.
--
-- Réversible : `p297_trace`. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DROP TABLE IF EXISTS t297;
CREATE TEMP TABLE t297 (ancien text, nouveau text, dep text, nom text);
INSERT INTO t297 VALUES
        ('77-Melun@1831', '77-01@1831', '77', 'Seine-et-Marne 1re circonscription'),
        ('77-Meaux@1831', '77-02@1831', '77', 'Seine-et-Marne 2e circonscription'),
        ('77-Fontainebleau@1831', '77-03@1831', '77', 'Seine-et-Marne 3e circonscription'),
        ('77-Provins@1831', '77-04@1831', '77', 'Seine-et-Marne 4e circonscription'),
        ('77-Coulommiers@1831', '77-05@1831', '77', 'Seine-et-Marne 5e circonscription'),
        ('79-Niort@1831', '79-01@1831', '79', 'Deux-Sèvres 1re circonscription'),
        ('79-Melle@1831', '79-02@1831', '79', 'Deux-Sèvres 2e circonscription'),
        ('79-Parthenay@1831', '79-03@1831', '79', 'Deux-Sèvres 3e circonscription'),
        ('79-Bressuire@1831', '79-04@1831', '79', 'Deux-Sèvres 4e circonscription'),
        ('84-Avignon@1831', '84-01@1831', '84', 'Vaucluse 1re circonscription'),
        ('84-Orange@1831', '84-02@1831', '84', 'Vaucluse 2e circonscription'),
        ('84-Carpentras@1831', '84-03@1831', '84', 'Vaucluse 3e circonscription'),
        ('84-Apt@1831', '84-04@1831', '84', 'Vaucluse 4e circonscription'),
        ('86-Poitiers@1831', '86-01@1831', '86', 'Vienne 1re circonscription'),
        ('86-Châtellerault@1831', '86-02@1831', '86', 'Vienne 2e circonscription'),
        ('86-Civray@1831', '86-03@1831', '86', 'Vienne 3e circonscription'),
        ('86-Loudun@1831', '86-04@1831', '86', 'Vienne 4e circonscription'),
        ('86-Montmorillon@1831', '86-05@1831', '86', 'Vienne 5e circonscription'),
        ('89-Auxerre@1831', '89-01@1831', '89', 'Yonne 1re circonscription'),
        ('89-Avallon@1831', '89-02@1831', '89', 'Yonne 2e circonscription'),
        ('89-Joigny@1831', '89-03@1831', '89', 'Yonne 3e circonscription'),
        ('89-Sens@1831', '89-04@1831', '89', 'Yonne 4e circonscription'),
        ('89-Tonnerre@1831', '89-05@1831', '89', 'Yonne 5e circonscription');

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p297_trace (
    quoi text NOT NULL CHECK (quoi IN ('unit', 'membership')),
    cle text NOT NULL, ancien text, nouveau text,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p297_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text AND m.unit_id = t.nouveau;
DELETE FROM unit_version v USING p297_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p297_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p297_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DO $$
DECLARE l text;
BEGIN
    SELECT string_agg(t.nouveau, ', ') INTO l FROM t297 t
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'circo' AND m.unit_id IN (t.ancien, t.nouveau));
    IF l IS NOT NULL THEN RAISE EXCEPTION '297 : ni nom ni numéro pour %', l; END IF;
    IF EXISTS (SELECT 1 FROM t297 t JOIN membership m ON m.unit_id IN (t.ancien, t.nouveau)
                WHERE m.valid_from < DATE '1831-01-01' OR m.valid_to > DATE '1848-01-01') THEN
        RAISE EXCEPTION '297 : rattachement hors de 1831-1848';
    END IF;
END $$;

\echo '=== Ce qui sera renuméroté (23 lignes, ou rien si c''est déjà fait)'
SELECT t.ancien, t.nouveau, count(*) FROM t297 t JOIN membership m ON m.unit_id = t.ancien GROUP BY 1, 2 ORDER BY 2;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT t.nouveau, 'circo', t.dep, split_part(t.nouveau, '@', 1), 'uninominal', 1831, t.nom, true
      FROM t297 t WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.nouveau)
    RETURNING unit_id)
INSERT INTO p297_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT t.nouveau, t.nom, DATE '1831-01-01', DATE '1848-01-01'
  FROM t297 t JOIN p297_trace p ON p.quoi = 'unit' AND p.cle = t.nouveau;
WITH up AS (
    UPDATE membership m SET unit_id = t.nouveau
      FROM t297 t WHERE m.niveau = 'circo' AND m.unit_id = t.ancien
    RETURNING m.membership_id, t.ancien, t.nouveau)
INSERT INTO p297_trace (quoi, cle, ancien, nouveau)
SELECT 'membership', membership_id::text, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT quoi, count(*) FROM p297_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Recette : circonscriptions encore nommées en 1831-1848 (attendu : aucune une fois posé)'
SELECT m.unit_id, count(*) FROM membership m
 WHERE m.niveau = 'circo' AND m.unit_id ~ '@1831$' AND m.unit_id !~ '^..-[0-9]+@'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 297
\endif

-- ═══════════════════════════════════════════════════════════
-- § 298 — Yonne, 1820-1831 : la 1re au nord, la 2e au milieu, la 3e à l'est
-- ═══════════════════════════════════════════════════════════
\if :_e298
-- ============================================================================
-- histgis — avant_1945.sql § 298 (25 décembre 2026)
--
--   psql -d histgis -v etape=298 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=298 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=298 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1820 gardait les numéros de 1852. Atlas (planche de
-- 1820-1831, p. 675, relue) : la 1re au nord (Sens, Joigny, avec Aillant, Charny,
-- Bléneau et Saint-Fargeau), la 2e au milieu (Auxerre, avec Chablis, Vermenton et
-- Coulanges-sur-Yonne), la 3e à l'est. Demande d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 240 rattachements changent d'unité, sur place (pas `106`) :
-- 89-01@1820 → 89-02@1820 (94), 89-02@1820 → 89-01@1820 (146). Les sept cantons
-- nommés ci-dessus et toute la 3e gardent leur numéro. Après un rebuild, `106` lit
-- la composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p298_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p298_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p298_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p298_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t298;
CREATE TEMP TABLE t298 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('89-01@1820', '89-02@1820', ARRAY['8903', '8904', '8912', '8914', '8920', '8925', '8927', '8928', '8933'], DATE '1820-01-01', DATE '1831-01-01'),
        ('89-02@1820', '89-01@1820', ARRAY['8907', '8908', '8911', '8919', '8922', '8926', '8929', '8930', '8931', '8936', '8937'], DATE '1820-01-01', DATE '1831-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t298 WHERE nouveau = '89-02@1820') <> 94
       OR (SELECT count(*) FROM t298 WHERE nouveau = '89-01@1820') <> 146
       OR EXISTS (SELECT 1 FROM t298 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '298 : 94 et 146 rattachements attendus, trouvé % en tout',
            (SELECT count(*) FROM t298);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (94 et 146, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t298 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t298 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p298_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p298_trace;
\endif

\echo '=== Recette : circonscriptions des vingt cantons (89-01@1820 146 et 89-02@1820 94 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t298 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 298
\endif

-- ═══════════════════════════════════════════════════════════
-- § 304 — Le Grand-Lemps dans la 3e de l'Isère, 1869-1870
-- ═══════════════════════════════════════════════════════════
\if :_e304
-- ============================================================================
-- histgis — avant_1945.sql § 304 (25 décembre 2026)
--
--   psql -d histgis -v etape=304 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=304 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=304 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1869 prenait pour la 4e tout l'arrondissement de La
-- Tour-du-Pin, moins La Verpillière : Le Grand-Lemps (3811) y restait. Il est dans
-- la 3e, avec Rives, Voiron et Saint-Étienne-de-Saint-Geoirs. Demande d'Adrien,
-- 25 décembre 2026. Page de l'atlas (photos 64-67) absente du disque, non relue.
--
-- CE QUI EST POSÉ. 13 rattachements passent de 38-04@1869 à 38-03@1869, sur place
-- (pas `106`). Avant 1869, rien ne change. Après un rebuild, `106` lit la
-- composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p304_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p304_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p304_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p304_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t304;
CREATE TEMP TABLE t304 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('38-04@1869', '38-03@1869', ARRAY['3811'], DATE '1869-01-01', DATE '1870-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t304) <> 13
       OR EXISTS (SELECT 1 FROM t304 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '304 : 13 rattachements attendus, trouvé %',
            (SELECT count(*) FROM t304);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (13, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t304 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t304 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p304_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p304_trace;
\endif

\echo '=== Recette : circonscription du canton du Grand-Lemps (38-03@1869, 13 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t304 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 304
\endif

-- ═══════════════════════════════════════════════════════════
-- § 305 — Metz-2 dans la 1re de la Moselle, 1831-1848
-- ═══════════════════════════════════════════════════════════
\if :_e305
-- ============================================================================
-- histgis — avant_1945.sql § 305 (25 décembre 2026)
--
--   psql -d histgis -v etape=305 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=305 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=305 -f sql/avant_1945.sql
--
-- LE DÉFAUT. Doute de lecture de la carte de 1831-1848 : Metz II, sans chiffre
-- propre, avait été rangé dans la 2e avec Metz III et Vigy. Tranché par Adrien,
-- 25 décembre 2026 : Metz-2 (5718) est dans la 1re, avec Metz-1. Page de l'atlas
-- (photos 20-22) absente du disque, non relue.
--
-- CE QUI EST POSÉ. 9 rattachements passent de 57-02@1831 à 57-01@1831, sur place.
-- Après un rebuild, `cantons.sql § 228` lit la composition corrigée et il n'y a
-- rien à reclasser.
--
-- Réversible : `p305_trace` garde l'unité d'avant. Rejouable. Après `228`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p305_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p305_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p305_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t305;
CREATE TEMP TABLE t305 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('57-02@1831', '57-01@1831', ARRAY['5718'], DATE '1831-01-01', DATE '1848-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t305) <> 9
       OR EXISTS (SELECT 1 FROM t305 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '305 : 9 rattachements attendus, trouvé %',
            (SELECT count(*) FROM t305);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (9, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t305 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t305 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p305_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p305_trace;
\endif

\echo '=== Recette : circonscription du canton de Metz-2 (57-01@1831, 9 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t305 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 305
\endif

-- ═══════════════════════════════════════════════════════════
-- § 306 — Schiltigheim dans la 3e du Bas-Rhin, 1820-1831
-- ═══════════════════════════════════════════════════════════
\if :_e306
-- ============================================================================
-- histgis — avant_1945.sql § 306 (25 décembre 2026)
--
--   psql -d histgis -v etape=306 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=306 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=306 -f sql/avant_1945.sql
--
-- LE DÉFAUT. Schiltigheim (6722), « Oberhausbergen » sur l'atlas, avait été rangé
-- dans la 4e avec Strasbourg. Demande d'Adrien, 25 décembre 2026, conforme à la
-- planche de 1820-1831 (p. 498, photo 62, relue) : trait fin avec Brumath seul,
-- trait épais avec Strasbourg, Truchtersheim, Molsheim et Geispolsheim. Il est
-- dans la 3e ; la 4e est la ville de Strasbourg seule.
--
-- CE QUI EST POSÉ. 18 rattachements passent de 67-04@1820 à 67-03@1820, sur place
-- (pas `106`). Après un rebuild, `106` lit la composition corrigée et il n'y a
-- rien à reclasser.
--
-- Réversible : `p306_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p306_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p306_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p306_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t306;
CREATE TEMP TABLE t306 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('67-04@1820', '67-03@1820', ARRAY['6722'], DATE '1820-01-01', DATE '1831-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t306) <> 18
       OR EXISTS (SELECT 1 FROM t306 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '306 : 18 rattachements attendus, trouvé %',
            (SELECT count(*) FROM t306);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (18, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t306 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t306 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p306_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p306_trace;
\endif

\echo '=== Recette : circonscription du canton de Schiltigheim (67-03@1820, 18 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t306 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 306
\endif

-- ═══════════════════════════════════════════════════════════
-- § 307 — le Mont-Blanc en 1815, la Savoie sarde de 1848 à 1860
-- ═══════════════════════════════════════════════════════════
\if :_e307
-- ============================================================================
-- histgis — avant_1945.sql § 307 (25 décembre 2026)
--
--   psql -d histgis -v etape=307 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=307 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=307 -f sql/avant_1945.sql
--   (depuis la racine du projet : lit circo/savoie_avant_1860.csv)
--
-- Demande d'Adrien, 25 décembre 2026 : « le département du Mont-Blanc en 1815,
-- précurseur de la Savoie, et le découpage de la Savoie en 1848-1860 comme dans
-- Gaudillère ».
--
-- LA SOURCE. Gaudillère, p. 544 (1815 : 3 collèges, 20 cantons) et p. 545
-- (1848-1860 : 22 collèges). Photos calées sur la trame communale ; chaque commune
-- prend le collège et le canton que le trait enferme. Le tableau relu est dans
-- `circo/savoie_avant_1860.csv`, une ligne par atome.
--
-- 1815. Département à part, code « MB », pour la seule année 1815 : 73 et 74 n'y
-- ont rien. Le reste de la Savoie est au roi de Sardaigne (cases vides du
-- tableau). L'atlas place Ugine, Marthod, Pers-Jussy, Cornier… dans le
-- département, quand le traité du 30 mai 1814 les laisse dehors : l'atlas est
-- suivi. La Roche-sur-Foron est coupée par son trait ; la ville est au-dehors, la
-- commune aussi.
--
-- 1848-1860. Bornes 1848 et 1860 : `254` tient déjà 1860 (loi de 1859). Les
-- mandements sardes sont posés comme cantons (51). Deux collèges, Aix et Ugine,
-- et un mandement, Albens, sont à cheval sur 73 et 74 : une unité par
-- département, « (partie) ». Les mandements de Chambéry et de
-- Saint-Jean-de-Maurienne sont partagés entre deux collèges : l'atlas donne cette
-- ligne pour arbitraire. Annecy et Chambéry : les deux fractions vont ensemble.
--
-- Réversible : `p307_trace`. Rejouable. Après `254`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p307_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'unit')),
    cle text NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p307_trace t
 WHERE t.quoi = 'pose' AND m.membership_id = t.cle::bigint;
DELETE FROM unit u USING p307_trace t WHERE t.quoi = 'unit' AND u.unit_id = t.cle;
DELETE FROM p307_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t307_csv, t307_com, t307_unit;
CREATE TEMP TABLE t307_csv (atom_id text PRIMARY KEY, insee text, nom text,
    canton_1815 text, college_1815 text, mandement_1848 text NOT NULL, college_1848 text NOT NULL);
\copy t307_csv FROM 'circo/savoie_avant_1860.csv' WITH (FORMAT csv, HEADER true)

-- Quatre rattachements possibles par atome : canton et collège, 1815 et 1848.
CREATE TEMP TABLE t307_com AS
SELECT c.atom_id, c.insee, v.niveau, v.dep, v.lieu, v.debut, v.fin,
       CASE v.niveau WHEN 'canton' THEN 'C' ELSE '' END || v.dep || '-'
         || replace(translate(v.lieu, 'ÉÈÂâéèû', 'EEAaeeu'), ' ', '-') || '@' || extract(year FROM v.debut) AS unit_id
  FROM t307_csv c
 CROSS JOIN LATERAL (VALUES
        ('canton', 'MB', c.canton_1815, DATE '1815-01-01', DATE '1816-01-01'),
        ('circo',  'MB', c.college_1815, DATE '1815-01-01', DATE '1816-01-01'),
        ('canton', left(c.insee, 2), c.mandement_1848, DATE '1848-01-01', DATE '1860-01-01'),
        ('circo',  left(c.insee, 2), c.college_1848, DATE '1848-01-01', DATE '1860-01-01')
       ) AS v(niveau, dep, lieu, debut, fin)
 WHERE v.lieu IS NOT NULL;

CREATE TEMP TABLE t307_unit AS
SELECT u.*,
       CASE WHEN niveau = 'canton' THEN lieu
            ELSE CASE dep WHEN 'MB' THEN 'Mont-Blanc' ELSE 'Savoie sarde' END || ' — collège '
              || CASE WHEN lieu ~ '^[AÉU]' THEN 'd''' || lieu
                      WHEN lieu ~ '^Le ' THEN 'du ' || substr(lieu, 4)
                      WHEN lieu = 'Pont-de-Beauvoisin' THEN 'du ' || lieu
                      ELSE 'de ' || lieu END END
       || CASE WHEN n_dep > 1 THEN ' (partie)' ELSE '' END AS nom
  FROM (SELECT unit_id, niveau, dep, lieu, debut, fin, count(*) AS atomes,
               (SELECT count(DISTINCT y.dep) FROM t307_com y
                 WHERE y.niveau = x.niveau AND y.lieu = x.lieu AND y.debut = x.debut) AS n_dep
          FROM t307_com x GROUP BY 1, 2, 3, 4, 5, 6) u;

\echo '=== Les collèges'
SELECT unit_id, nom, atomes FROM t307_unit WHERE niveau = 'circo' ORDER BY debut, unit_id;
\echo '=== Le compte (attendu : 1815, 20 cantons et 3 collèges ; 1848, 51 et 22)'
SELECT debut, niveau, count(DISTINCT lieu) AS lieux, count(*) AS unites, sum(atomes) AS atomes
  FROM t307_unit GROUP BY 1, 2 ORDER BY 1, 2;

DO $$
BEGIN
    IF (SELECT count(*) FROM t307_csv) <> 635
       OR EXISTS (SELECT 1 FROM t307_csv c LEFT JOIN atom a USING (atom_id) WHERE a.atom_id IS NULL)
       OR EXISTS (SELECT 1 FROM t307_csv WHERE (canton_1815 IS NULL) <> (college_1815 IS NULL)) THEN
        RAISE EXCEPTION '307 : 635 atomes connus attendus, canton et collège de 1815 ensemble.';
    END IF;
    -- Mêmes atomes que `254` : la Savoie de 1848 est celle de 1860.
    IF EXISTS (SELECT atom_id FROM t307_csv
               EXCEPT SELECT m.atom_id FROM membership m JOIN unit u USING (unit_id)
                       WHERE u.dep IN ('73', '74') AND m.niveau = 'circo' AND m.periode @> DATE '1860-06-01')
       OR EXISTS (SELECT m.atom_id FROM membership m JOIN unit u USING (unit_id)
                   WHERE u.dep IN ('73', '74') AND m.niveau = 'circo' AND m.periode @> DATE '1860-06-01'
                  EXCEPT SELECT atom_id FROM t307_csv) THEN
        RAISE EXCEPTION '307 : le tableau ne couvre pas les atomes de 1860 (254).';
    END IF;
    IF (SELECT array_agg(n ORDER BY debut, niveau) FROM
          (SELECT debut, niveau, count(DISTINCT lieu) AS n FROM t307_unit GROUP BY 1, 2) q)
       <> ARRAY[20, 3, 51, 22]::bigint[] THEN
        RAISE EXCEPTION '307 : 20 cantons et 3 collèges en 1815, 51 et 22 en 1848 attendus.';
    END IF;
END $$;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, niveau, dep,
       CASE niveau WHEN 'circo' THEN split_part(unit_id, '@', 1) END,
       CASE niveau WHEN 'circo' THEN 'uninominal' END,
       CASE niveau WHEN 'circo' THEN extract(year FROM debut)::smallint END, nom, false
  FROM t307_unit;
INSERT INTO p307_trace (quoi, cle) SELECT 'unit', unit_id FROM t307_unit;
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT unit_id, nom, debut, fin FROM t307_unit;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, debut, fin FROM t307_com
    RETURNING membership_id)
INSERT INTO p307_trace (quoi, cle) SELECT 'pose', membership_id::text FROM i;
\echo '=== Trace'
SELECT quoi, count(*) FROM p307_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 307
\endif

-- ═══════════════════════════════════════════════════════════
-- § 308 — Vaugneray dans la 3e du Rhône, 1869-1870
-- ═══════════════════════════════════════════════════════════
\if :_e308
-- ============================================================================
-- histgis — avant_1945.sql § 308 (25 décembre 2026)
--
--   psql -d histgis -v etape=308 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=308 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=308 -f sql/avant_1945.sql
--
-- LE DÉFAUT. La règle de 1869 rangeait Vaugneray (6931) dans la 1re avec Lyon et
-- Villeurbanne, qu'il ne touche pas. Atlas (p. 514, relu) : trait fin avec
-- L'Arbresle et Limonest, trait épais avec Lyon, Saint-Genis-Laval et Mornant,
-- donc 3e. Demande d'Adrien, 25 décembre 2026.
--
-- CE QUI EST POSÉ. 16 rattachements passent de 69-01@1869 à 69-03@1869, sur place
-- (pas `106`). Avant 1869, rien ne change. Après un rebuild, `106` lit la
-- composition corrigée et il n'y a rien à reclasser.
--
-- Réversible : `p308_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p308_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p308_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p308_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t308;
CREATE TEMP TABLE t308 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('69-01@1869', '69-03@1869', ARRAY['6931'], DATE '1869-01-01', DATE '1870-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t308) <> 16
       OR EXISTS (SELECT 1 FROM t308 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '308 : 16 rattachements attendus, trouvé %',
            (SELECT count(*) FROM t308);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (16, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t308 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t308 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p308_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p308_trace;
\endif

\echo '=== Recette : circonscription du canton de Vaugneray (69-03@1869, 16 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t308 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 308
\endif

-- ═══════════════════════════════════════════════════════════
-- § 309 — la Savoie en 1860 : les mandements sardes au lieu des cantons
-- ═══════════════════════════════════════════════════════════
\if :_e309
-- ============================================================================
-- histgis — avant_1945.sql § 309 (25 décembre 2026)
--
--   psql -d histgis -v etape=309 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=309 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=309 -f sql/avant_1945.sql
--
-- Demande d'Adrien, 25 décembre 2026 : la planche de mars 1860 (Gaudillère,
-- p. 546) dessine encore les mandements sardes. `254` laissait les cantons
-- français sous les collèges sardes ; ils partent maintenant de 1861, comme les
-- circonscriptions françaises.
--
-- CE QUI EST POSÉ. Les 51 mandements de `307` (52 unités, Albens à cheval) valent
-- aussi pour 1860. Chaque mandement tient dans un seul collège de 1860.
--
-- Réversible : `p309_trace`. Rejouable. Après `254` et `307`, en fin de chaîne ;
-- pour rejouer l'un des deux, défaire `309` d'abord (`254` lit les cantons
-- français de 1860, `307` ne peut retirer un mandement encore servi).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p309_trace (
    quoi text NOT NULL CHECK (quoi IN ('pose', 'version', 'borne_membership', 'borne_version')),
    cle bigint NOT NULL, pose timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p309_trace t WHERE t.quoi = 'pose' AND m.membership_id = t.cle;
DELETE FROM unit_version v USING p309_trace t WHERE t.quoi = 'version' AND v.unit_version_id = t.cle;
UPDATE membership m SET valid_from = DATE '1860-01-01' FROM p309_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle;
UPDATE unit_version v SET valid_from = DATE '1860-01-01' FROM p309_trace t
 WHERE t.quoi = 'borne_version' AND v.unit_version_id = t.cle;
DELETE FROM p309_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t309_fr, t309_sa;
CREATE TEMP TABLE t309_fr AS
SELECT m.membership_id, m.atom_id, m.unit_id
  FROM membership m JOIN unit u USING (unit_id, niveau)
 WHERE u.dep IN ('73', '74') AND m.niveau = 'canton' AND m.valid_from = DATE '1860-01-01'
   AND m.unit_id !~ '@1848$';
CREATE TEMP TABLE t309_sa AS
SELECT m.atom_id, m.unit_id
  FROM membership m JOIN unit u USING (unit_id, niveau)
 WHERE u.dep IN ('73', '74') AND m.niveau = 'canton' AND m.unit_id ~ '@1848$'
   AND m.valid_from = DATE '1848-01-01' AND m.valid_to = DATE '1860-01-01';

\echo '=== Attendu : 635 et 635 lignes, 57 cantons français, 52 unités de mandement (0 français à blanc si déjà fait)'
SELECT (SELECT count(*) FROM t309_fr) AS francais, (SELECT count(*) FROM t309_sa) AS sardes,
       (SELECT count(DISTINCT unit_id) FROM t309_fr) AS cantons, (SELECT count(DISTINCT unit_id) FROM t309_sa) AS mandements;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t309_fr) <> 635 OR (SELECT count(*) FROM t309_sa) <> 635
       OR (SELECT count(DISTINCT unit_id) FROM t309_fr) <> 57
       OR (SELECT count(DISTINCT unit_id) FROM t309_sa) <> 52
       OR EXISTS (SELECT 1 FROM t309_fr f FULL JOIN t309_sa s USING (atom_id)
                   WHERE f.unit_id IS NULL OR s.unit_id IS NULL) THEN
        RAISE EXCEPTION '309 : 635 communes attendues, chacune avec un canton français et un mandement.';
    END IF;
END $$;
INSERT INTO p309_trace (quoi, cle) SELECT 'borne_membership', membership_id FROM t309_fr;
INSERT INTO p309_trace (quoi, cle)
SELECT 'borne_version', unit_version_id FROM unit_version
 WHERE valid_from = DATE '1860-01-01' AND unit_id IN (SELECT unit_id FROM t309_fr);
UPDATE membership m SET valid_from = DATE '1861-01-01' FROM p309_trace t
 WHERE t.quoi = 'borne_membership' AND m.membership_id = t.cle;
UPDATE unit_version v SET valid_from = DATE '1861-01-01' FROM p309_trace t
 WHERE t.quoi = 'borne_version' AND v.unit_version_id = t.cle;
WITH i AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT u.unit_id, u.nom, DATE '1860-01-01', DATE '1861-01-01'
      FROM unit u WHERE u.unit_id IN (SELECT unit_id FROM t309_sa)
    RETURNING unit_version_id)
INSERT INTO p309_trace (quoi, cle) SELECT 'version', unit_version_id FROM i;
WITH i AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', DATE '1860-01-01', DATE '1861-01-01' FROM t309_sa
    RETURNING membership_id)
INSERT INTO p309_trace (quoi, cle) SELECT 'pose', membership_id FROM i;
\echo '=== Trace (attendu : 635 poses, 52 versions, 635 et 57 bornes)'
SELECT quoi, count(*) FROM p309_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 309
\endif

-- ═══════════════════════════════════════════════════════════
-- § 310 — Saint-Symphorien-sur-Coise dans la 8e de Lyon, 1902-1919
-- ═══════════════════════════════════════════════════════════
\if :_e310
-- ============================================================================
-- histgis — avant_1945.sql § 310 (25 décembre 2026)
--
--   psql -d histgis -v etape=310 -f sql/avant_1945.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=310 -f sql/avant_1945.sql
--   psql -d histgis -1 -v defaire=1 -v etape=310 -f sql/avant_1945.sql
--
-- LE DÉFAUT. TRF-GIS laisse le canton (6928) dans la 9e de Lyon après 1902, comme
-- en 1889-1902. Demande d'Adrien, 25 décembre 2026 : il est dans la 8e de 1902 à
-- 1919. Aucune pièce du dépôt ne couvre le Rhône de 1902 : la correction repose
-- sur cette demande.
--
-- CE QUI EST POSÉ. 20 rattachements (10 communes, 2 segments) passent de U6910 à
-- U6909, @1902 et @1914. 1889-1902 (Lyon-9) et 1928-1940 (Lyon-10) inchangés.
--
-- Réversible : `p310_trace` garde l'unité d'avant. Rejouable. En fin de chaîne.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p310_trace (
    membership_id bigint NOT NULL, atom_id text NOT NULL,
    ancien text NOT NULL, nouveau text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
UPDATE membership m SET unit_id = t.ancien
  FROM p310_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
DELETE FROM p310_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t310;
CREATE TEMP TABLE t310 AS
SELECT m.membership_id, m.atom_id, m.unit_id AS actuel, r.ancien, r.nouveau,
       m.valid_from = r.debut AND m.valid_to = r.fin AS dates_justes
  FROM (VALUES
        ('U6910@1902', 'U6909@1902', ARRAY['6928'], DATE '1902-01-01', DATE '1914-01-01'),
        ('U6910@1914', 'U6909@1914', ARRAY['6928'], DATE '1914-01-01', DATE '1919-01-01')
       ) AS r(ancien, nouveau, cantons, debut, fin)
  JOIN membership m ON m.niveau = 'circo' AND m.unit_id IN (r.ancien, r.nouveau)
 WHERE EXISTS (SELECT 1 FROM membership c
                WHERE c.atom_id = m.atom_id AND c.niveau = 'canton'
                  AND c.unit_id = ANY (r.cantons) AND c.periode && m.periode);

DO $$
BEGIN
    IF (SELECT count(*) FROM t310) <> 20
       OR EXISTS (SELECT 1 FROM t310 WHERE NOT dates_justes) THEN
        RAISE EXCEPTION '310 : 20 rattachements attendus, trouvé %',
            (SELECT count(*) FROM t310);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé (20, ou rien si c''est déjà fait)'
SELECT ancien, nouveau, count(*) FROM t310 WHERE actuel = ancien GROUP BY 1, 2 ORDER BY 1;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t310 p
     WHERE m.membership_id = p.membership_id AND p.actuel = p.ancien
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p310_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p310_trace;
\endif

\echo '=== Recette : circonscription du canton (U6909@1902 et U6909@1914, 10 et 10 une fois posé)'
SELECT m.unit_id, count(*)
  FROM membership m JOIN t310 p USING (membership_id)
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 310
\endif
