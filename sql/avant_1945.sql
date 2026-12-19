-- ============================================================================
-- histgis — avant_1945.sql : cantons et circonscriptions avant 1945 : Meurthe, découpages 1815-1870, Yonne, Montluçon, Marennes
--
-- 10 étapes réunies dans un fichier. Chacune se joue SEULE,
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
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'avant_1945.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (39, 64, 92, 105, 106, 107, 165, 168, 192, 198).'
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
       :'etape' IN ('39', '64', '92', '105', '106', '107', '165', '168', '192', '198') AS _etape_connue \gset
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
--     les communes (Bordeaux 1831-1848, Prayssas et Lavardac 1820-1831) :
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
-- Bordeaux-1, 2, 4, 6 (33) 1820-1831, Orléans-Sud (45) 1857-1870, Thouarcé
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
--   57  la Moselle : la base n'a pas sa trame de 1870 (le code 57 porte déjà
--       le Bezirk Lothringen au 1er janvier 1870, et l'arrondissement de Briey
--       n'a aucun atome avant 1871). Les règles sont écrites, elles attendent.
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
    \echo 'REFUSÉ : 75 (voir 87-91), 89 (voir 105), 57 (pas de trame 1870 — voir l''en-tête).'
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
--     ses cantons commencent en 1863 comme ses circos. Trou connu.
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
    ('75', 'la Seine : à faire à part (Paris avant 1860, annexion)'),
    ('89', 'l''Yonne : cantons posés par 105'),
    ('57', 'la Moselle : pas de trame de 1870');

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
