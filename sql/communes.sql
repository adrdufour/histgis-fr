-- ============================================================================
-- histgis — communes.sql : la couche communale moderne, ses noms et ses rattachements
--
-- 11 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=19 -f sql/communes.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 19   la table des noms de communes, dans la chaîne
--          (ancien 19_noms_geofla.sql)
--   § 20   la chronologie communale 1943-2012
--          (ancien 20_commune_moderne.sql)
--   § 21   les atomes qui manquent à 1943-2012
--          (ancien 21_atomes_modernes.sql)
--   § 37   réparer les noms décodés en Latin-1
--          (ancien 37_reparer_encodage.sql)
--   § 41   les communes rétablies après 1999
--          (ancien 41_retablissement.sql)
--   § 42   rattacher le passé d'un atome qui existe déjà
--          (ancien 42_rattachement_arriere.sql)
--   § 44   communes absorbées puis rétablies AVANT 1943
--          (ancien 44_absorption_ancienne.sql)
--   § 46   les communes nées PENDANT la série que `11` ne peut
--          (ancien 46_creation_serie.sql)
--   § 50   quatre noms détruits DANS la source TRF-GIS
--          (ancien 50_noms_perdus_trfgis.sql)
--   § 143  une commune dessinée sans l'une de ses deux
--          (ancien 143_menton_tende.sql)
--   § 173  l'atome entier d'une ville retiré
--          (ancien 173_doublons_atome_entier.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'communes.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (19, 20, 21, 37, 41, 42, 44, 46, 50, 143, 173).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '19' AS _e19,
       :'etape' = '20' AS _e20,
       :'etape' = '21' AS _e21,
       :'etape' = '37' AS _e37,
       :'etape' = '41' AS _e41,
       :'etape' = '42' AS _e42,
       :'etape' = '44' AS _e44,
       :'etape' = '46' AS _e46,
       :'etape' = '50' AS _e50,
       :'etape' = '143' AS _e143,
       :'etape' = '173' AS _e173,
       :'etape' IN ('19', '20', '21', '37', '41', '42', '44', '46', '50', '143', '173') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans communes.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 19 — ancien 19_noms_geofla.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e19
-- ============================================================================
-- communes.sql § 19 — la table des noms de communes, dans la chaîne
--
--   psql -d histgis -v etape=19 -f sql/communes.sql
--
-- Pourquoi ce fichier existe
-- --------------------------
-- `noms_geofla` était créée par **`cartes/couverture_cantons_2025.py`**, un
-- script de cartographie extérieur à la chaîne SQL. Six fichiers en dépendent :
-- `39`, `41`, `42`, `43`, `44` et les recettes de `15`.
--
-- Conséquence, constatée le 20 août 2026 : une reconstruction complète échouait
-- systématiquement sur
--
--   ERROR: relation "noms_geofla" does not exist
--
-- et il fallait avoir lancé un script de cartes pour qu'une reconstruction de
-- base aboutisse. **Une dépendance de la chaîne ne peut pas vivre hors de la
-- chaîne.**
--
-- Ce que la table contient
-- ------------------------
-- Une projection de `geofla_commune` : code INSEE, nom, département. Rien de
-- plus. Le commentaire d'origine dit pourquoi elle existe plutôt que d'aller
-- chercher les noms dans `insee_mvt` : *« insee_mvt ne nomme que les communes
-- qui ont bougé : la moitié des villes sortaient sans nom. GEOFLA les nomme
-- toutes. »*
--
-- Sa limite, et elle explique les « ? » des recettes
-- --------------------------------------------------
-- GEOFLA est un millésime **2011**. Une commune rétablie après cette date —
-- 52033, 55138, 76601, les cinq de Haute-Marne — n'y figure pas et reste donc
-- sans nom. Ce n'est pas un défaut de cette table : c'est la date de la trame.
-- Les recettes affichent `?` et c'est honnête.
--
-- Idempotent : la table est reconstruite à chaque passage.
-- Prérequis : `geofla_commune`, chargée par l'étape GEOFLA de `rebuild.sh`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.geofla_commune') IS NULL THEN
        RAISE EXCEPTION 'geofla_commune absente : charger GEOFLA avant '
                        '(étape 2 de rebuild.sh).';
    END IF;
END $$;

DROP TABLE IF EXISTS noms_geofla;
CREATE TABLE noms_geofla (
    insee char(5) PRIMARY KEY,
    nom   text NOT NULL,
    dep   char(3)
);

INSERT INTO noms_geofla (insee, nom, dep)
SELECT g.insee_com, g.nom_comm, g.code_dept
  FROM geofla_commune g
 WHERE g.insee_com IS NOT NULL
ON CONFLICT (insee) DO NOTHING;

ANALYZE noms_geofla;

\echo ''
\echo '=== noms_geofla ==='
SELECT count(*) AS communes, count(DISTINCT dep) AS departements
  FROM noms_geofla;
-- Mesuré le 20 août 2026 : 36 610 communes, 96 départements.

\echo ''
\echo '--- contrôle : les communes que les correctifs vont nommer ---'
SELECT n.insee, n.nom
  FROM noms_geofla n
 WHERE n.insee IN ('14482', '72080', '2B366', '95120', '13075', '64439')
 ORDER BY n.insee;
-- Ouézy, Cherré, Chisa, Butry-sur-Oise, Plan-de-Cuques, Ousse. Six lignes
-- attendues : ce sont les communes que `41`, `42`, `44` et `46` affichent
-- dans leurs recettes.
-- fin du § 19
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 20 — ancien 20_commune_moderne.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e20
-- ============================================================================
-- histgis — communes.sql § 20 : la chronologie communale 1943-2012
--
-- Première brique de la période moderne. Elle ne touche NI `atom` NI
-- `membership` : elle reconstitue, à partir des seuls mouvements INSEE, quelles
-- communes existaient à quelle date, et dit lesquelles se raccordent à un atome
-- existant. Écrire dans le modèle viendra après, quand ces chiffres auront été
-- notés.
--
-- La conception, établie par note_1943_2012.md
-- --------------------------------------------
-- Un seul continuum d'atomes 1870-2012. 2 404 des 2 407 codes de communes
-- disparues entre 1943 et 2011 qui préexistaient à 1943 se raccordent à un
-- atome TRF-GIS — directement pour 1 501, par la fermeture transitive de `06`
-- pour 903 autres (les recodages de 1968 et 1976). Le pont Cassini → INSEE
-- n'a pas à être construit : il passe par le code INSEE.
--
-- La méthode : simuler, puis se faire contredire
-- ----------------------------------------------
-- On ne devine pas l'état de 1943. On part de l'ensemble des codes jamais
-- cités, on retire ceux qui ont un acte de naissance postérieur à 1943, et on
-- SIMULE la chronologie en avant, mouvement par mouvement.
--
-- La simulation est alors vérifiable : l'ensemble des communes vivantes au
-- 1er janvier 2011 doit être exactement celui de GEOFLA 2011. C'est la recette
-- de la section 5, et elle est la raison d'être de cette construction — une
-- chronologie qui ne retombe pas sur la trame est fausse quelque part.
--
-- Les modalités, lues dans le fichier et non supposées
-- ---------------------------------------------------
--   * Les lignes où `com_av = com_ap` sont des TÉMOINS : la commune qui
--     subsiste, restatée. 609 des 1 316 fusions simples en sont. Les traiter
--     comme des mouvements ferait mourir puis renaître la survivante.
--   * `typecom` distingue COM, ARM (arrondissement municipal), COMA (commune
--     associée) et COMD (commune déléguée). Seul COM est une commune. Les 16
--     mod 20 vers ARM sont les arrondissements de Marseille et Lyon : ce ne
--     sont pas des créations de communes.
--   * Disparition d'un code : mod 30, 31, 32, 33, 34.
--   * Recodage — le code change, le territoire non : mod 41 (changement de
--     département, 1968 et 1976 pour l'essentiel) et 50 (transfert de
--     chef-lieu). PIÈGE : les traiter comme une disparition suivie d'une
--     création doublerait le territoire. Ici le code meurt et un autre naît,
--     mais les deux pointent vers LE MÊME atome.
--   * Création : mod 20 et 21 (rétablissement, y compris depuis une COMA).
--   * Sans effet sur l'existence : 10 (nom), 35, 70, 71 (COMA/COMD).
--
-- Prérequis : base chargée, `insee_mvt` peuplée par socle.sql § 06,
-- `commune_successeur` idem, `geofla_commune` chargée.
-- Lecture seule sur le modèle. Crée ses propres tables `cm_*`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- bornes de la période moderne
\set debut_serie '1943-02-19'
\set fin_serie   '2013-01-01'
\set ancre       '2011-01-01'

DO $$
BEGIN
    IF to_regclass('histgis.insee_mvt') IS NULL THEN
        RAISE EXCEPTION 'insee_mvt absente : lancer socle.sql § 06 avant.';
    END IF;
    IF to_regclass('histgis.geofla_commune') IS NULL THEN
        RAISE EXCEPTION 'geofla_commune absente : charger GEOFLA avant.';
    END IF;
END $$;

\echo ''
\echo '============================================================'
\echo ' CHRONOLOGIE COMMUNALE 1943-2012'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Les mouvements qui comptent
--
-- On ne garde que ce qui touche l'existence d'un code de commune. Les témoins
-- (com_av = com_ap) sont écartés ici, une bonne fois.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_mvt;
CREATE TABLE cm_mvt AS
SELECT i.mod,
       i.date_eff,
       i.com_av,
       i.com_ap,
       i.libelle_av,
       i.libelle_ap,
       CASE WHEN i.mod IN ('41', '50') THEN 'recodage'
            WHEN i.mod IN ('20', '21') THEN 'creation'
            ELSE                            'disparition'
       END AS effet
FROM   insee_mvt i
WHERE  i.date_eff >= :'debut_serie'::date
  AND  i.date_eff <  :'fin_serie'::date
  AND  i.com_av IS DISTINCT FROM i.com_ap        -- témoins écartés
  AND  i.com_av IS NOT NULL AND i.com_av <> ''
  AND  i.com_ap IS NOT NULL AND i.com_ap <> ''
  AND  i.mod IN ('20', '21', '30', '31', '32', '33', '34', '41', '50')
  -- seule une COM est une commune ; ARM, COMA, COMD ne le sont pas.
  -- Exception assumée : mod 21 depuis une COMA est un rétablissement, le code
  -- d'arrivée est bien une commune.
  AND  i.typecom_ap = 'COM'
  AND  (i.typecom_av = 'COM' OR (i.mod = '21' AND i.typecom_av IN ('COMA', 'COMD')));

CREATE INDEX cm_mvt_av_idx ON cm_mvt (com_av, date_eff);
CREATE INDEX cm_mvt_ap_idx ON cm_mvt (com_ap, date_eff);

\echo ''
\echo '=== 1. Mouvements retenus ==='
SELECT effet, mod, count(*) AS n, min(date_eff) AS du, max(date_eff) AS au
FROM   cm_mvt GROUP BY effet, mod ORDER BY effet, mod;

-- ---------------------------------------------------------------------------
-- 2. Les actes de naissance et de décès
--
-- Un recodage tue le code de départ et fait naître celui d'arrivée : c'est
-- vrai des CODES. Le territoire, lui, ne bouge pas — la section 4 s'en charge
-- en les faisant pointer vers le même atome.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_evt;
CREATE TABLE cm_evt AS
SELECT DISTINCT com_ap AS code, date_eff AS d, 1 AS delta
FROM   cm_mvt WHERE effet IN ('creation', 'recodage')
UNION
SELECT DISTINCT com_av, date_eff, -1
FROM   cm_mvt WHERE effet IN ('disparition', 'recodage');

-- l'univers : tout code jamais cité comme commune, plus la trame 2011
DROP TABLE IF EXISTS cm_univers;
CREATE TABLE cm_univers AS
SELECT DISTINCT code FROM (
    SELECT com_av AS code FROM cm_mvt
    UNION SELECT com_ap FROM cm_mvt
    UNION SELECT insee_com FROM geofla_commune
) u;

ALTER TABLE cm_univers ADD PRIMARY KEY (code);

-- Présent au 19 février 1943 ?
--
-- Le critère n'est PAS « ce code n'a pas d'acte de naissance ». Une commune
-- qui existait en 1943, a fusionné en 1965 et a été rétablie en 1975 a bien un
-- acte de naissance — celui de 1975 —, et l'exclure lui ferait perdre sa
-- première vie. C'est l'erreur du premier jet : 246 communes de GEOFLA
-- disparaissaient de la simulation, soit à peu près les 248 rétablissements.
--
-- Le bon critère : **le premier événement du code est un décès**. On ne meurt
-- que si l'on était vivant. Un code sans aucun événement était là depuis 1943
-- et n'en est jamais parti.
INSERT INTO cm_evt (code, d, delta)
SELECT u.code, :'debut_serie'::date, 1
FROM   cm_univers u
WHERE  NOT EXISTS (SELECT 1 FROM cm_evt e WHERE e.code = u.code)
   OR  (SELECT e.delta FROM cm_evt e
         WHERE e.code = u.code
         ORDER BY e.d, e.delta          -- à date égale, le décès d'abord
         LIMIT 1) = -1;

CREATE INDEX cm_evt_idx ON cm_evt (code, d);

\echo ''
\echo '=== 2. Univers et événements ==='
SELECT (SELECT count(*) FROM cm_univers)                              AS codes_univers,
       (SELECT count(*) FROM cm_evt WHERE delta =  1)                 AS naissances,
       (SELECT count(*) FROM cm_evt WHERE delta = -1)                 AS deces,
       (SELECT count(*) FROM cm_evt
         WHERE delta = 1 AND d = :'debut_serie'::date)                AS presents_en_1943;

-- ---------------------------------------------------------------------------
-- 3. Recollage en intervalles d'existence
--
-- Somme courante des deltas : l'intervalle s'ouvre quand elle passe de 0 à 1,
-- se ferme quand elle retombe à 0. Un code peut vivre plusieurs fois — fusionné
-- puis rétabli — et le motif le gère sans cas particulier.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_commune;
CREATE TABLE cm_commune AS
WITH e AS (
    SELECT code, d, delta,
           sum(delta) OVER (PARTITION BY code ORDER BY d, delta DESC
                            ROWS UNBOUNDED PRECEDING) AS etat
    FROM   cm_evt
),
bornes AS (
    -- on ne garde que les bascules : ouverture (0 → 1) et fermeture (1 → 0)
    SELECT code, d, delta,
           row_number() OVER (PARTITION BY code ORDER BY d, delta DESC) AS rang
    FROM   e
    WHERE  (delta =  1 AND etat = 1)
       OR  (delta = -1 AND etat = 0)
),
paires AS (
    SELECT code, d AS valid_from, delta,
           lead(d) OVER (PARTITION BY code ORDER BY rang) AS valid_to
    FROM   bornes
)
SELECT code,
       valid_from,
       coalesce(valid_to, :'fin_serie'::date) AS valid_to
FROM   paires
WHERE  delta = 1
  AND  valid_from < coalesce(valid_to, :'fin_serie'::date);

ALTER TABLE cm_commune ADD PRIMARY KEY (code, valid_from);
CREATE INDEX cm_commune_periode_idx ON cm_commune
    USING gist (daterange(valid_from, valid_to, '[)'));

\echo ''
\echo '=== 3. Intervalles d''existence ==='
\echo '    `vies_multiples` doit être NON NUL : il y a 248 rétablissements dans'
\echo '    le fichier, donc autant de communes qui ont vécu deux fois. Une'
\echo '    valeur nulle signale que les premières vies ont été perdues.'
SELECT count(*)                                       AS intervalles,
       count(DISTINCT code)                           AS codes,
       count(*) FILTER (WHERE valid_from > :'debut_serie'::date) AS nes_apres_1943,
       count(*) FILTER (WHERE valid_to  < :'fin_serie'::date)    AS morts_avant_2013,
       count(*) - count(DISTINCT code)                AS vies_multiples
FROM   cm_commune;

\echo ''
\echo '--- effectif communal à quelques dates ---'
\echo '    Repères publiés : ~38 000 communes en 1943, 36 569 en 2011.'
SELECT d::date AS date, count(*) AS communes
FROM   (VALUES ('1943-03-01'), ('1962-01-01'), ('1968-04-01'),
               ('1975-01-01'), ('1990-01-01'), ('1999-03-08'),
               ('2011-01-01'), ('2012-12-31')) AS t(d)
JOIN   cm_commune c ON daterange(c.valid_from, c.valid_to, '[)') @> d::date
GROUP  BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 4. Le raccord : quel atome porte ce territoire ?
--
-- Deux voies, dans cet ordre. Directe : un atome dont `insee_geofla` est ce
-- code. Par succession : la fermeture transitive de `06` mène du code à un
-- code de 2011, dont un atome porte le polygone — c'est elle qui résout les
-- recodages de 1968 et 1976.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cm_atome;
CREATE TABLE cm_atome AS
WITH direct AS (
    SELECT DISTINCT c.code, a.atom_id, 'direct'::text AS voie
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   atom a ON a.insee_geofla = c.code
),
par_succession AS (
    SELECT DISTINCT c.code, a.atom_id, 'succession'::text
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   commune_successeur s ON s.insee_ancien = c.code
    JOIN   atom a ON a.insee_geofla = s.insee_2011
    WHERE  NOT EXISTS (SELECT 1 FROM atom a2 WHERE a2.insee_geofla = c.code)
)
SELECT * FROM direct UNION ALL SELECT * FROM par_succession;

CREATE INDEX cm_atome_idx ON cm_atome (code);

\echo ''
\echo '=== 4. Raccord au continuum d''atomes ==='
WITH r AS (
    SELECT c.code,
           (SELECT count(*)                    FROM cm_atome x WHERE x.code = c.code) AS n,
           (SELECT min(x.voie)                 FROM cm_atome x WHERE x.code = c.code) AS voie
    FROM   (SELECT DISTINCT code FROM cm_commune) c
)
SELECT CASE WHEN n = 0 THEN '0 - aucun atome : a creer'
            WHEN n = 1 THEN '1 - atome unique (' || voie || ')'
            ELSE            'n - plusieurs atomes sur ce code'
       END          AS situation,
       count(*)     AS codes
FROM   r GROUP BY 1 ORDER BY 1;

\echo ''
\echo '--- la voie croisée avec l''ancienneté du code ---'
\echo '    C''est ici que se cache la seule affirmation fragile. Pour un code'
\echo '    PRÉEXISTANT à 1943, la voie `succession` est solide : elle suit un'
\echo '    recodage ou une fusion, le territoire est le même ou l''englobe.'
\echo '    Pour un code NÉ après 1943 puis disparu, elle l''est beaucoup moins :'
\echo '    l''atome trouvé est celui de la commune qui l''a absorbé, donc TROP'
\echo '    GRAND — la fille n''était qu''une fraction de ce polygone. Même limite'
\echo '    de trame qu''au § 6.1 de METHODE.md, et même remède : ANR-COMMUNES.'
SELECT x.voie,
       count(*) FILTER (WHERE p.debut =  :'debut_serie'::date) AS code_de_1943,
       count(*) FILTER (WHERE p.debut <> :'debut_serie'::date) AS ne_apres_1943,
       count(*) FILTER (WHERE p.debut <> :'debut_serie'::date
                          AND p.fin  <   :'fin_serie'::date)   AS ne_puis_disparu
FROM   (SELECT code, min(valid_from) AS debut, max(valid_to) AS fin
        FROM   cm_commune GROUP BY code) p
JOIN   (SELECT code, min(voie) AS voie FROM cm_atome GROUP BY code) x USING (code)
GROUP  BY x.voie ORDER BY 1;

\echo ''
\echo '    `ne_puis_disparu` par la voie `succession` est le chiffre à retenir :'
\echo '    ce sont les seuls codes dont le rattachement géométrique est'
\echo '    surdimensionné. À déclarer comme limite, pas à corriger.'

\echo ''
\echo '--- les codes sans atome : préexistaient-ils à 1943 ? ---'
\echo '    Un code né après 1943 et sans atome est attendu (247 selon la note).'
\echo '    Un code présent dès 1943 et sans atome est une anomalie à expliquer.'
SELECT c.valid_from = :'debut_serie'::date AS present_des_1943,
       count(DISTINCT c.code)              AS codes
FROM   cm_commune c
WHERE  NOT EXISTS (SELECT 1 FROM cm_atome x WHERE x.code = c.code)
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '--- les 25 plus gros codes sans atome présents dès 1943 (anomalies) ---'
SELECT DISTINCT c.code, c.valid_from, c.valid_to,
       (SELECT m.libelle_av FROM cm_mvt m WHERE m.com_av = c.code
         ORDER BY m.date_eff LIMIT 1) AS libelle
FROM   cm_commune c
WHERE  c.valid_from = :'debut_serie'::date
  AND  NOT EXISTS (SELECT 1 FROM cm_atome x WHERE x.code = c.code)
ORDER  BY c.code LIMIT 25;

-- ---------------------------------------------------------------------------
-- 5. LA recette : la simulation retombe-t-elle sur GEOFLA 2011 ?
--
-- Si la chronologie est juste, l'ensemble des communes vivantes au 1er janvier
-- 2011 est exactement celui de la trame. Toute différence, dans un sens ou dans
-- l'autre, est une erreur de reconstitution — et elle se lit ici avant d'avoir
-- écrit quoi que ce soit dans le modèle.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. RECETTE — la simulation retombe-t-elle sur GEOFLA 2011 ? ==='
\echo '    GEOFLA 2011 ne couvre que la métropole : les communes d''outre-mer'
\echo '    (codes 97/98) sont vivantes chez nous et absentes de la trame sans'
\echo '    que ce soit une erreur. Elles sont comptées à part.'
WITH vivantes AS (
    SELECT code FROM cm_commune
    WHERE  daterange(valid_from, valid_to, '[)') @> :'ancre'::date
),
trame AS (SELECT insee_com AS code FROM geofla_commune)
SELECT (SELECT count(*) FROM vivantes)                          AS simulees_2011,
       (SELECT count(*) FROM trame)                             AS geofla_2011,
       (SELECT count(*) FROM (SELECT code FROM vivantes
                              EXCEPT SELECT code FROM trame) x
         WHERE  left(x.code, 2) NOT IN ('97', '98'))            AS nous_seuls_metropole,
       (SELECT count(*) FROM (SELECT code FROM vivantes
                              EXCEPT SELECT code FROM trame) x
         WHERE  left(x.code, 2) IN ('97', '98'))                AS nous_seuls_outre_mer,
       (SELECT count(*) FROM (SELECT code FROM trame
                              EXCEPT SELECT code FROM vivantes) x) AS chez_geofla_seulement;

\echo ''
\echo '--- vivantes chez nous, absentes de GEOFLA (25 premières) ---'
\echo '    Une commune que nous croyons vivante en 2011 alors que la trame ne'
\echo '    la connaît pas : disparition manquée, ou modalité mal interprétée.'
SELECT c.code, c.valid_from, c.valid_to
FROM   cm_commune c
WHERE  daterange(c.valid_from, c.valid_to, '[)') @> :'ancre'::date
  AND  NOT EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = c.code)
ORDER  BY c.code LIMIT 25;

\echo ''
\echo '--- dans GEOFLA, mortes ou inconnues chez nous (25 premières) ---'
\echo '    L''inverse : création manquée, ou disparition à tort.'
SELECT g.insee_com, g.nom_comm,
       (SELECT max(c.valid_to) FROM cm_commune c WHERE c.code = g.insee_com) AS morte_le
FROM   geofla_commune g
WHERE  NOT EXISTS (
           SELECT 1 FROM cm_commune c
           WHERE  c.code = g.insee_com
             AND  daterange(c.valid_from, c.valid_to, '[)') @> :'ancre'::date)
ORDER  BY g.insee_com LIMIT 25;

\echo ''
\echo '--- répartition par département des divergences ---'
WITH div AS (
    SELECT left(code, 2) AS dep, 'nous seuls' AS cote FROM cm_commune
    WHERE  daterange(valid_from, valid_to, '[)') @> :'ancre'::date
      AND  NOT EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = code)
    UNION ALL
    SELECT left(g.insee_com, 2), 'geofla seul' FROM geofla_commune g
    WHERE  NOT EXISTS (SELECT 1 FROM cm_commune c WHERE c.code = g.insee_com
                        AND daterange(c.valid_from, c.valid_to, '[)') @> :'ancre'::date)
)
SELECT dep, count(*) FILTER (WHERE cote = 'nous seuls')  AS nous_seuls,
            count(*) FILTER (WHERE cote = 'geofla seul') AS geofla_seul
FROM   div GROUP BY dep ORDER BY 2 + 3 DESC LIMIT 15;

\echo ''
\echo '=== Grille de lecture ==='
\echo '    § 5 à zéro sur `nous_seuls_metropole` et `chez_geofla_seulement`'
\echo '        → la chronologie est bonne, on peut écrire dans le modèle.'
\echo '        `nous_seuls_outre_mer` non nul est normal : hors trame.'
\echo '    Divergences concentrées sur quelques départements → une modalité'
\echo '        est mal interprétée (regarder 20, 75, 78, 91-95 : recodages).'
\echo '    Divergences diffuses → le fichier des mouvements est incomplet, et'
\echo '        c''est une limite de source à documenter, pas un bogue.'
\echo ''
\echo '    Restent attendus en métropole, et ce ne sont pas des erreurs :'
\echo '    Lyon 69123 et Marseille 13055, que GEOFLA ne connaît que sous leurs'
\echo '    arrondissements. Le dispositif `union_prefixe` de 05 les réunit pour'
\echo '    1870-1940 ; la période moderne devra trancher, les arrondissements'
\echo '    étant des entités GEOFLA à part entière. Cf. § 4, codes sans atome.'
\echo ''
\echo 'Tables : cm_mvt, cm_evt, cm_univers, cm_commune, cm_atome.'
\echo 'Rien n''a été écrit dans atom ni membership.'
-- fin du § 20
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 21 — ancien 21_atomes_modernes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e21
-- ============================================================================
-- histgis — communes.sql § 21 : les atomes qui manquent à 1943-2012
--
-- Suite de `20`, qui a reconstitué la chronologie communale sans rien écrire.
-- Ce fichier écrit : il crée les atomes manquants et fixe la correspondance
-- code INSEE → atome, datée. Il ne pose AUCUN `membership` — il n'y a encore
-- ni canton ni circonscription moderne à quoi rattacher quoi que ce soit.
--
-- Trois populations, trois traitements
-- -----------------------------------
--
-- 1. LES ARRONDISSEMENTS DE MARSEILLE ET DE LYON. 25 codes que GEOFLA connaît
--    et que la base ignore : `socle.sql § 05` les réunit en un seul atome par
--    ville, via `union_prefixe`. Le dispositif tient pour 1870-1940, où
--    l'arrondissement municipal n'est pas une circonscription pertinente. Il ne
--    tient plus après 1946 et 1963, où les arrondissements sont créés, codés,
--    et suivis par les découpages législatifs urbains.
--
--    Ce qu'on NE fait pas, et pourquoi. L'idée d'éclater rétroactivement, avec
--    « le canton d'époque recevant l'union », est infaisable : TRF-GIS ne dit
--    jamais quel arrondissement relève de quel canton en 1870, et faire
--    appartenir l'atome du 3e arrondissement aux dix cantons lyonnais viole
--    `membership_non_chevauchant`. La contrainte qui fait la fiabilité de la
--    base est celle qui refuse cette écriture, et c'est heureux : l'alternative
--    serait d'attribuer au jugé.
--
--    Les atomes-fractions restent donc l'attribution de 1870-1940 — un
--    `20464#6911` dit « la part de Lyon dans le canton 6911 », soit exactement
--    ce que la source donne. Les atomes d'arrondissement prennent le relais à
--    partir de 1943. Les deux familles portent des géométries qui se
--    recouvrent, mais leurs `membership` ne se croisent jamais dans le temps :
--    `snapshot_geom()` à une date donnée n'en voit qu'une. La section 5 le
--    vérifie.
--
--    Conséquence assumée : les 430 km² de double comptage lyonnais de 1870
--    restent. Aucune source ne permet de les lever ; seule ANR-COMMUNES le
--    pourra.
--
-- 2. TENDE ET LA BRIGUE. Italiennes jusqu'au traité de Paris de 1947, donc
--    absentes à juste titre de 1870-1940. Françaises ensuite : elles ont
--    besoin d'un atome, et GEOFLA leur donne un polygone.
--
-- 3. LES COMMUNES NÉES PUIS DISPARUES ENTRE 1943 ET 2011. Aucun polygone dans
--    la trame 2011. On les crée SANS géométrie plutôt que de leur donner celle
--    de la commune qui les a absorbées — trop grande, et c'est la fragilité
--    signalée au § 5 bis de note_1943_2012.md. Elles feront tomber le compte
--    « atome sans geometrie » de 0 à n, et c'est voulu : le trou doit se voir.
--
-- Périmètre : MÉTROPOLE. GEOFLA 2011 est métropolitain, la base 1870-1940
-- aussi. Les communes d'outre-mer sont écartées, comptées, et le choix est
-- révocable — il tient dans une clause.
--
-- Prérequis : `communes.sql § 20` (table cm_commune), GEOFLA chargée.
-- Rejouable : retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;
\set fin_ancienne '1941-01-01'
\set debut_moderne '1943-02-19'

DO $$
BEGIN
    IF to_regclass('histgis.cm_commune') IS NULL THEN
        RAISE EXCEPTION 'cm_commune absente : lancer communes.sql § 20 avant.';
    END IF;
END $$;

-- Déclaration additive de la source posée ici. Voir l'explication en tête de
-- `socle.sql § 15` : une liste exhaustive écrite dans chaque fichier
-- invalide les sources des autres au moindre rejeu.
CREATE TABLE IF NOT EXISTS atom_geom_source (
    source   text PRIMARY KEY,
    pose_par text NOT NULL,
    note     text
);

INSERT INTO atom_geom_source (source, pose_par, note)
SELECT DISTINCT ag.source, 'préexistant',
       'trouvée en base lors de la conversion du CHECK en table'
FROM   atom_geom ag
WHERE  ag.source IS NOT NULL
ON     CONFLICT (source) DO NOTHING;

INSERT INTO atom_geom_source (source, pose_par, note) VALUES
    ('arrondissement', '21_atomes_modernes.sql',
     'arrondissement municipal de Paris, Lyon ou Marseille')
ON CONFLICT (source) DO NOTHING;

ALTER TABLE atom_geom DROP CONSTRAINT IF EXISTS atom_geom_source_check;
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint
                    WHERE conname = 'atom_geom_source_fk') THEN
        ALTER TABLE atom_geom
            ADD CONSTRAINT atom_geom_source_fk
            FOREIGN KEY (source) REFERENCES atom_geom_source (source);
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace et retrait d'un passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS atome_moderne_trace (
    atom_id  text PRIMARY KEY,
    code     char(5) NOT NULL,
    famille  text NOT NULL,      -- arrondissement | rattachee_1947 | ephemere
    avec_geom boolean NOT NULL,
    km2      numeric,
    pose_le  timestamptz NOT NULL DEFAULT now()
);

DELETE FROM atom a USING atome_moderne_trace t WHERE a.atom_id = t.atom_id;
TRUNCATE atome_moderne_trace;

\echo ''
\echo '============================================================'
\echo ' ATOMES MODERNES — ce qui manque à la période 1943-2012'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 1. Inventaire : quels codes n'ont pas d'atome ?
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS am_manquant;
CREATE TABLE am_manquant AS
SELECT DISTINCT c.code,
       left(c.code, 2) IN ('97', '98')                          AS outre_mer,
       EXISTS (SELECT 1 FROM geofla_commune g WHERE g.insee_com = c.code) AS dans_geofla,
       -- un arrondissement est un code capté par un préfixe `union_prefixe`
       EXISTS (SELECT 1 FROM diag_geom_correspondance d
                WHERE d.methode = 'union_prefixe' AND c.code LIKE d.cible || '%') AS arrondissement,
       min(c.valid_from) OVER (PARTITION BY c.code)              AS ne_le,
       max(c.valid_to)   OVER (PARTITION BY c.code)              AS mort_le
FROM   cm_commune c
-- Un code n'est « sans atome » que si AUCUNE des deux voies n'aboutit.
--
-- Le premier jet ne testait que la voie directe et créait donc 906 atomes de
-- trop — un par code résolu par succession. Conséquences en chaîne : ces
-- atomes n'avaient pas de géométrie, la correspondance pointait vers eux au
-- lieu de l'atome réel, et la voie `succession` devenait inatteignable
-- (0 intervalle au lieu de 901). Deux d'entre eux, Chisa 2B366 et
-- Butry-sur-Oise 95120 — des recodages de 1976 et 1968 —, recevaient même une
-- géométrie, donc un territoire compté deux fois.
WHERE  NOT EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = c.code)
  AND  NOT EXISTS (SELECT 1 FROM commune_successeur s
                   JOIN   atom a2 ON a2.insee_geofla = s.insee_2011
                   WHERE  s.insee_ancien = c.code)
  -- Troisième garde-fou, et c'est un test GÉOMÉTRIQUE.
  --
  -- Les deux précédents interrogent des codes. Or Pont-de-Buis-lès-Quimerch
  -- (29302) est une DESTINATION de fusion, pas une origine : `commune_
  -- successeur` ne la connaît pas comme `insee_ancien`, et aucun atome ne
  -- porte son code. Pourtant deux atomes `successeur` — les communes de 1870
  -- fusionnées en 1949 — portent déjà exactement son polygone. Lui créer un
  -- atome, c'est un troisième porteur du même territoire.
  --
  -- Le test qui vaut n'est donc pas « ce code a-t-il un atome ? » mais
  -- « ce POLYGONE est-il déjà porté ? ».
  AND  NOT EXISTS (SELECT 1
                   FROM   geofla_commune g
                   JOIN   atom_geom ag ON ag.geom && g.geom
                                      AND ST_Equals(ag.geom, ST_Multi(g.geom))
                   WHERE  g.insee_com = c.code);

-- ---------------------------------------------------------------------------
-- 1 bis. Les recodages internes à la population manquante
--
-- Chisa apparaît deux fois : `20366` de 1947 à 1976, `2B366` ensuite. Butry-
-- sur-Oise de même, `78692` puis `95120`. Ce sont des recodages — un seul
-- territoire, deux codes — et leur créer deux atomes serait les dédoubler.
-- Le premier code n'a d'ailleurs aucun polygone dans la trame 2011, ce qui
-- explique les deux « atomes sans géométrie » du passage précédent.
--
-- On replie donc chaque chaîne de recodage sur son code terminal, seul à
-- porter un polygone, et on garde les codes intermédiaires comme alias.
-- ---------------------------------------------------------------------------
ALTER TABLE am_manquant ADD COLUMN code_atome char(5);

WITH RECURSIVE arc AS (
    SELECT DISTINCT m.com_av, m.com_ap
    FROM   cm_mvt m
    WHERE  m.effet = 'recodage'
      AND  EXISTS (SELECT 1 FROM am_manquant x WHERE x.code = m.com_av)
      AND  EXISTS (SELECT 1 FROM am_manquant y WHERE y.code = m.com_ap)
),
chaine (depart, courant, n) AS (
    SELECT code, code, 0 FROM am_manquant
    UNION
    SELECT c.depart, a.com_ap, c.n + 1
    FROM   chaine c JOIN arc a ON a.com_av = c.courant
    WHERE  c.n < 5
)
UPDATE am_manquant m
   SET code_atome = t.terminal
  FROM (SELECT DISTINCT ON (depart) depart, courant AS terminal
        FROM   chaine
        ORDER  BY depart, n DESC) t
 WHERE m.code = t.depart;

\echo ''
\echo '--- recodages repliés (un territoire, un atome) ---'
SELECT code AS code_intermediaire, code_atome AS code_retenu
FROM   am_manquant WHERE code <> code_atome ORDER BY code;

-- ---------------------------------------------------------------------------
-- 1 ter. Les codes dont le successeur vit en même temps qu'eux
--
-- Un code sans atome propre se raccorde par succession à l'atome de la commune
-- qui l'a absorbé. C'est juste quand les deux se SUCCÈDENT — un recodage : le
-- 75001 d'Alfortville s'éteint en 1968 quand naît le 94002. Ce l'est beaucoup
-- moins quand ils COEXISTENT — une fusion : la commune absorbée vit de 1943 à
-- 1972, l'absorbante de 1943 à aujourd'hui, et les deux codes pointeraient sur
-- un seul atome pendant vingt-neuf ans.
--
-- Conséquence, si on laissait faire : cet atome devrait appartenir à deux
-- cantons à la fois dès que les `membership` seront posés. La contrainte
-- `membership_non_chevauchant` le refuserait — ou, pire, un rattachement
-- serait perdu en silence.
--
-- Ces codes-là ont donc besoin de LEUR atome, portant le polygone du
-- successeur : partagé, marqué comme tel, et c'est la limite de trame connue
-- du § 6.1 — la même que celle des 1 487 atomes `successeur` de `06`.
-- ---------------------------------------------------------------------------
-- On détecte le CONFLIT, pas le cas de figure qui le produit.
--
-- Un premier jet ne visait que le conflit d'un code avec SON successeur : il
-- en réglait 4 sur 13. Deux communes absorbées par une même troisième tombent
-- pourtant sur le même atome sans qu'aucune ne soit successeur de l'autre, et
-- deux codes peuvent aussi entrer en conflit alors que leur successeur commun
-- n'est pas vivant à cette date. Énumérer les motifs, c'est en oublier ; on
-- compare donc les rattachements résolus, deux à deux, sur les périodes qui se
-- chevauchent.
DROP TABLE IF EXISTS am_partage;
CREATE TABLE am_partage AS
WITH direct AS (
    SELECT DISTINCT ON (c.code) c.code, a.atom_id
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   atom a ON a.insee_geofla = c.code
    ORDER  BY c.code, a.fraction, a.atom_id
),
succ AS (
    SELECT DISTINCT ON (c.code) c.code, a.atom_id, s.insee_2011 AS code_geom
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   commune_successeur s ON s.insee_ancien = c.code
    JOIN   atom a ON a.insee_geofla = s.insee_2011
    WHERE  NOT EXISTS (SELECT 1 FROM direct d WHERE d.code = c.code)
    ORDER  BY c.code, a.fraction, a.atom_id
),
-- la voie `polygone` emprunte elle aussi un atome, et souffre donc du même
-- défaut : Pont-de-Buis (29302, née en 1949) et la commune 29138, vivante
-- jusqu'en 1965, se partageaient l'atome 19825 pendant seize ans.
poly AS (
    SELECT DISTINCT ON (c.code) c.code, ag.atom_id, c.code AS code_geom
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   geofla_commune g ON g.insee_com = c.code
    JOIN   atom_geom ag ON ag.geom && g.geom AND ST_Equals(ag.geom, ST_Multi(g.geom))
    JOIN   atom a2 ON a2.atom_id = ag.atom_id
    WHERE  NOT EXISTS (SELECT 1 FROM direct d WHERE d.code = c.code)
      AND  NOT EXISTS (SELECT 1 FROM succ  s WHERE s.code = c.code)
    ORDER  BY c.code, a2.fraction, ag.atom_id
),
-- toutes les voies qui EMPRUNTENT un atome, par opposition à `direct` qui le
-- possède. Ce sont elles, et elles seules, qui peuvent avoir à en recevoir un.
emprunt AS (
    SELECT code, atom_id, code_geom FROM succ
    UNION ALL
    SELECT code, atom_id, code_geom FROM poly
),
resolu AS (
    SELECT code, atom_id FROM direct
    UNION ALL
    SELECT code, atom_id FROM emprunt
)
-- celui qui possède l'atome par son propre code le garde ; l'emprunteur en
-- reçoit un, portant le même polygone — partagé, et déclaré comme tel.
SELECT DISTINCT e.code, e.code_geom
FROM   emprunt e
JOIN   cm_commune x ON x.code = e.code
JOIN   resolu r     ON r.atom_id = e.atom_id AND r.code <> e.code
JOIN   cm_commune y ON y.code = r.code
                   AND daterange(x.valid_from, x.valid_to, '[)')
                    && daterange(y.valid_from, y.valid_to, '[)');

\echo ''
\echo '--- codes en conflit sur un atome emprunté (atome propre requis) ---'
SELECT p.code, p.code_geom AS polygone_de,
       (SELECT min(valid_from) FROM cm_commune c WHERE c.code = p.code) AS ne_le,
       (SELECT max(valid_to)   FROM cm_commune c WHERE c.code = p.code) AS mort_le
FROM   am_partage p ORDER BY p.code;

\echo ''
\echo '--- rappel : combien de codes se raccordent, et par quelle voie ? ---'
\echo '    Un code résolu par SUCCESSION n''a pas besoin d''atome : c''est le'
\echo '    même territoire sous un autre code. Lui en créer un serait le'
\echo '    dupliquer — l''erreur du premier jet, 906 atomes de trop.'
SELECT CASE WHEN EXISTS (SELECT 1 FROM atom a WHERE a.insee_geofla = c.code)
              THEN 'directe'
            WHEN EXISTS (SELECT 1 FROM commune_successeur s
                         JOIN atom a2 ON a2.insee_geofla = s.insee_2011
                         WHERE s.insee_ancien = c.code)
              THEN 'succession'
            ELSE 'aucune - atome a creer' END AS voie,
       count(*) AS codes
FROM   (SELECT DISTINCT code FROM cm_commune) c
GROUP  BY 1 ORDER BY 2 DESC;

\echo ''
\echo '=== 1. Codes sans atome ==='
SELECT CASE WHEN outre_mer      THEN 'outre-mer (hors perimetre)'
            WHEN arrondissement THEN 'arrondissement Marseille/Lyon'
            WHEN dans_geofla    THEN 'metropole, presente en 2011'
            ELSE                     'metropole, disparue avant 2011'
       END        AS famille,
       count(*)   AS codes
FROM   am_manquant GROUP BY 1 ORDER BY 2 DESC;

\echo ''
\echo '--- métropole, présente en 2011 (attendu : Tende et La Brigue) ---'
SELECT m.code, g.nom_comm, m.ne_le, m.mort_le,
       round((ST_Area(g.geom) / 1e6)::numeric, 2) AS km2
FROM   am_manquant m JOIN geofla_commune g ON g.insee_com = m.code
WHERE  NOT m.outre_mer AND NOT m.arrondissement
ORDER  BY 5 DESC;

\echo ''
\echo '--- métropole, disparue avant 2011 (sans polygone possible) ---'
SELECT m.code, m.ne_le, m.mort_le,
       (SELECT v.libelle_ap FROM cm_mvt v WHERE v.com_ap = m.code ORDER BY v.date_eff LIMIT 1) AS nom
FROM   am_manquant m
WHERE  NOT m.outre_mer AND NOT m.arrondissement AND NOT m.dans_geofla
ORDER  BY m.code;

-- ---------------------------------------------------------------------------
-- 2. Les arrondissements
--
-- Découverts par le préfixe, jamais codés en dur : si `geom_correspondance.csv`
-- change, ce script suit. Chaque arrondissement reçoit SON polygone GEOFLA.
-- ---------------------------------------------------------------------------
-- L'atome et sa trace sont posés dans la MÊME instruction, via RETURNING —
-- l'idiome de `socle.sql § 11`. Sans cela, une erreur survenant entre les
-- deux laisse des atomes committés et non tracés, que le retrait en tête de
-- fichier ne retrouve plus. C'est arrivé : `NULL` non casté dans un
-- SELECT DISTINCT, 25 arrondissements orphelins.
--
-- `NULL::smallint` : dans un SELECT DISTINCT, Postgres résout le type d'un
-- NULL nu en `text` et refuse l'insertion dans `com_act`.
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT 'A' || m.code, 'A' || m.code, false, NULL::smallint, m.code
    FROM   am_manquant m
    WHERE  m.arrondissement AND m.dans_geofla AND NOT m.outre_mer
    RETURNING atom_id, insee_geofla
)
INSERT INTO atome_moderne_trace (atom_id, code, famille, avec_geom)
SELECT atom_id, insee_geofla, 'arrondissement', false FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT 'A' || m.code, ST_Multi(g.geom), 'arrondissement', false
FROM   am_manquant m
JOIN   geofla_commune g ON g.insee_com = m.code
WHERE  m.arrondissement AND m.dans_geofla AND NOT m.outre_mer;

-- ---------------------------------------------------------------------------
-- 3. Les rattachées de 1947 et les éphémères
-- ---------------------------------------------------------------------------
-- un atome par TERRITOIRE, donc par code terminal de chaîne de recodage
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT DISTINCT 'M' || m.code_atome, 'M' || m.code_atome,
           false, NULL::smallint, m.code_atome
    FROM   am_manquant m
    WHERE  NOT m.outre_mer AND NOT m.arrondissement
    RETURNING atom_id, insee_geofla
)
INSERT INTO atome_moderne_trace (atom_id, code, famille, avec_geom)
SELECT atom_id, insee_geofla, 'territoire_neuf', false FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT DISTINCT 'M' || m.code_atome, ST_Multi(g.geom), 'geofla', false
FROM   am_manquant m
JOIN   geofla_commune g ON g.insee_com = m.code_atome
WHERE  NOT m.outre_mer AND NOT m.arrondissement;
-- un terminal sans polygone resterait sans géométrie : le trou serait déclaré,
-- pas comblé par un polygone trop grand (cf. en-tête, § 3)

-- les codes qui coexistent avec leur successeur : un atome chacun, portant le
-- polygone du successeur. `partagee = true` dit qu'il n'est pas exclusif.
WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, com_act, insee_geofla)
    SELECT 'S' || p.code, 'S' || p.code, false, NULL::smallint, p.code
    FROM   am_partage p
    RETURNING atom_id, insee_geofla
)
INSERT INTO atome_moderne_trace (atom_id, code, famille, avec_geom)
SELECT atom_id, insee_geofla, 'territoire_partage', false FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT 'S' || p.code, ST_Multi(g.geom), 'successeur', true
FROM   am_partage p
JOIN   geofla_commune g ON g.insee_com = p.code_geom;

-- DÉCLARÉ LE 19 DÉCEMBRE 2026 : quatorze de ces quinze atomes `S…` ne
-- reçoivent jamais de rattachement, et c'est voulu. Ce sont S14612, les dix
-- codes corses S20044 à S20325, S57766, S69274, S91173 (Congerville). Leur
-- polygone est, à l'identique (`ST_Equals`), celui d'atomes qui ont des
-- rattachements : 33119 et 25907 pour S14612, 37478 et 10150 pour S91173,
-- etc. Ils ne servent qu'à la correspondance code → atome de
-- `commune_moderne`, et la chaîne a rattaché ces sols par leurs autres
-- atomes. Sans rattachement, ils ne sont jamais dessinés : ce n'est ni un
-- trou ni un doublon sur la carte. Seul S29302 (Pont-de-Buis) en reçoit
-- (canton 2914 et circonscription 29-06, de 1965 à 2012). Les retirer
-- obligerait à refaire `commune_moderne`, pour rien.
-- Les atomes qui portaient déjà ce polygone deviennent partagés eux aussi.
-- Le test est géométrique et non par code : le porteur peut avoir été trouvé
-- par la voie `polygone`, auquel cas aucun code ne le désigne.
UPDATE atom_geom ag SET partagee = true
FROM   atom_geom n
JOIN   atome_moderne_trace t ON t.atom_id = n.atom_id
                            AND t.famille = 'territoire_partage'
WHERE  ag.atom_id <> n.atom_id
  AND  ag.geom && n.geom AND ST_Equals(ag.geom, n.geom)
  AND  NOT ag.partagee;

-- la trace apprend a posteriori si l'atome a reçu un polygone, et lequel
UPDATE atome_moderne_trace t
   SET avec_geom = true,
       km2 = round((ST_Area(ag.geom) / 1e6)::numeric, 2)
  FROM atom_geom ag
 WHERE ag.atom_id = t.atom_id;

ANALYZE atom; ANALYZE atom_geom;

\echo ''
\echo '=== 2. Atomes créés ==='
SELECT famille, count(*) AS atomes,
       count(*) FILTER (WHERE avec_geom) AS avec_geometrie,
       round(sum(km2), 2)                AS km2
FROM   atome_moderne_trace GROUP BY famille ORDER BY 2 DESC;

-- ---------------------------------------------------------------------------
-- 4. La correspondance code → atome, datée
--
-- Pour 181 codes, plusieurs atomes portent le même code — la correspondance
-- plusieurs-vers-un du § 6.1. Comme ces atomes partagent AUSSI le même
-- polygone (ils le tiennent de la même jointure GEOFLA), le choix n'a aucune
-- conséquence géométrique : il est seulement nominal. On préfère donc l'atome
-- entier à une fraction, puis le plus petit identifiant, et on le signale.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS commune_moderne;
CREATE TABLE commune_moderne AS
WITH choix AS (
    SELECT DISTINCT ON (c.code)
           c.code, a.atom_id, a.fraction,
           count(*) OVER (PARTITION BY c.code) AS n_atomes
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   atom a ON a.insee_geofla = c.code
    ORDER  BY c.code, a.fraction, a.atom_id
),
succ AS (
    SELECT DISTINCT ON (c.code) c.code, a.atom_id, 1 AS n_atomes
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   commune_successeur s ON s.insee_ancien = c.code
    JOIN   atom a ON a.insee_geofla = s.insee_2011
    WHERE  NOT EXISTS (SELECT 1 FROM atom a2 WHERE a2.insee_geofla = c.code)
    ORDER  BY c.code, a.fraction, a.atom_id
),
-- les codes intermédiaires d'une chaîne de recodage : même territoire, donc
-- même atome que le code terminal
alias AS (
    SELECT m.code, a.atom_id
    FROM   am_manquant m
    JOIN   atom a ON a.insee_geofla = m.code_atome
    WHERE  m.code <> m.code_atome
),
-- un polygone déjà porté par un atome préexistant : la voie que le premier
-- jet ignorait, et qui a fait naître le doublon de Pont-de-Buis
par_polygone AS (
    SELECT DISTINCT ON (c.code) c.code, ag.atom_id
    FROM   (SELECT DISTINCT code FROM cm_commune) c
    JOIN   geofla_commune g ON g.insee_com = c.code
    JOIN   atom_geom ag ON ag.geom && g.geom AND ST_Equals(ag.geom, ST_Multi(g.geom))
    JOIN   atom a2 ON a2.atom_id = ag.atom_id
    WHERE  NOT EXISTS (SELECT 1 FROM atom a3 WHERE a3.insee_geofla = c.code)
    ORDER  BY c.code, a2.fraction, ag.atom_id
)
SELECT cm.code, cm.valid_from, cm.valid_to,
       coalesce(ch.atom_id, al.atom_id, s.atom_id, pp.atom_id)  AS atom_id,
       CASE WHEN ch.atom_id IS NOT NULL THEN 'direct'
            WHEN al.atom_id IS NOT NULL THEN 'recodage'
            WHEN s.atom_id  IS NOT NULL THEN 'succession'
            WHEN pp.atom_id IS NOT NULL THEN 'polygone'
            ELSE                             'aucun' END        AS voie,
       coalesce(ch.n_atomes, 1) > 1                             AS choix_ambigu,
       left(cm.code, 2) IN ('97', '98')                         AS outre_mer
FROM   cm_commune cm
LEFT   JOIN choix ch        ON ch.code = cm.code
LEFT   JOIN alias al        ON al.code = cm.code
LEFT   JOIN succ  s         ON s.code  = cm.code
LEFT   JOIN par_polygone pp ON pp.code = cm.code;

ALTER TABLE commune_moderne ADD PRIMARY KEY (code, valid_from);
CREATE INDEX commune_moderne_atome_idx ON commune_moderne (atom_id);
CREATE INDEX commune_moderne_periode_idx ON commune_moderne
    USING gist (daterange(valid_from, valid_to, '[)'));

\echo ''
\echo '=== 3. Correspondance code → atome ==='
SELECT voie,
       count(*)                                  AS intervalles,
       count(DISTINCT code)                      AS codes,
       count(*) FILTER (WHERE choix_ambigu)      AS dont_choix_ambigu,
       count(*) FILTER (WHERE outre_mer)         AS dont_outre_mer
FROM   commune_moderne GROUP BY voie ORDER BY 2 DESC;

\echo ''
\echo '--- un atome porte-t-il plusieurs codes à la même date ? (doit valoir 0) ---'
\echo '    Deux codes vivants simultanément et rattachés au même atome, ce'
\echo '    serait le même territoire compté deux fois. Un atome peut en'
\echo '    revanche porter plusieurs codes SUCCESSIFS — c''est même tout'
\echo '    l''objet du continuum, et des recodages.'
SELECT count(*) AS codes_simultanes_sur_un_atome
FROM   commune_moderne a
JOIN   commune_moderne b ON b.atom_id = a.atom_id
                        AND b.code <> a.code
                        AND daterange(a.valid_from, a.valid_to, '[)')
                         && daterange(b.valid_from, b.valid_to, '[)')
WHERE  a.atom_id IS NOT NULL AND a.code < b.code;

\echo ''
\echo '--- codes encore sans atome (doit être l''outre-mer, et rien d''autre) ---'
SELECT left(code, 3) AS prefixe, count(DISTINCT code) AS codes
FROM   commune_moderne WHERE voie = 'aucun'
GROUP  BY 1 ORDER BY 2 DESC LIMIT 10;

-- ---------------------------------------------------------------------------
-- 5. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recettes ==='
\echo '--- le relais est-il propre ? ---'
\echo '    Les atomes `union_prefixe` ne doivent avoir AUCUN membership après'
\echo '    le 1er janvier 1941, et les atomes d''arrondissement aucun avant'
\echo '    1943. C''est ce qui garantit que les deux familles, dont les'
\echo '    géométries se recouvrent, ne coexistent jamais à une même date.'
SELECT (SELECT count(*) FROM membership m JOIN atom_geom ag USING (atom_id)
         WHERE ag.source = 'union_prefixe' AND m.valid_to > :'fin_ancienne'::date)
                                                        AS union_prefixe_apres_1941,
       (SELECT count(*) FROM membership m JOIN atom_geom ag USING (atom_id)
         WHERE ag.source = 'arrondissement' AND m.valid_from < :'debut_moderne'::date)
                                                        AS arrondissement_avant_1943;

\echo ''
\echo '--- territoire déjà porté par un atome préexistant (doit valoir 0) ---'
\echo '    La recette porte sur TOUS les atomes créés par ce script, pas sur la'
\echo '    seule famille `arrondissement`. Le premier jet la restreignait aux'
\echo '    arrondissements et n''a donc pas vu Chisa et Butry-sur-Oise, deux'
\echo '    recodages qui recevaient une géométrie déjà portée ailleurs.'
\echo '    Le test est l''INCLUSION d''un point intérieur, pas l''égalité :'
\echo '    un polygone peut être contenu dans un autre sans lui être égal.'
-- Le partage se juge dans le TEMPS, pas sur le libellé de la source.
--
-- Le jet précédent excluait `union_prefixe` par son nom, et laissait donc
-- passer l'atome 28580 — un `hac` qui porte lui aussi tout Lyon — flaggant les
-- neuf arrondissements. Ce qui compte n'est pas d'où vient la géométrie du
-- porteur, mais s'il est encore rattaché à quelque chose après 1943 : si son
-- `membership` s'arrête en 1941, les deux atomes ne coexistent jamais à une
-- même date et le recouvrement est sans effet sur `snapshot_geom()`.
SELECT count(*) FILTER (WHERE actif_apres_1943)      AS conflit_reel,
       count(*) FILTER (WHERE NOT actif_apres_1943)  AS recouvrement_sans_effet
FROM (
    SELECT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = o.atom_id
                      AND m.valid_to > :'debut_moderne'::date) AS actif_apres_1943
    FROM   atome_moderne_trace t
    JOIN   atom_geom n ON n.atom_id = t.atom_id
    JOIN   atom_geom o ON o.atom_id <> n.atom_id
                      AND NOT EXISTS (SELECT 1 FROM atome_moderne_trace t2
                                       WHERE t2.atom_id = o.atom_id)
                      AND o.geom && n.geom
                      AND ST_Contains(o.geom, ST_PointOnSurface(n.geom))
) x;

\echo ''
\echo '    `conflit_reel` doit valoir 0 : un territoire porté deux fois à une'
\echo '    même date serait compté deux fois. `recouvrement_sans_effet`'
\echo '    dénombre les inclusions dans un atome de la période ancienne —'
\echo '    attendu : les 9 arrondissements de Lyon dans l''atome 28580, plus'
\echo '    les 16 de Marseille dans le leur.'

\echo ''
\echo '--- couverture de la trame par les atomes (métropole) ---'
\echo '    Chaque commune GEOFLA doit être portée par au moins un atome.'
\echo '    Marseille et Lyon comptent désormais deux fois : l''union pour la'
\echo '    période ancienne, les arrondissements pour la moderne. Attendu.'
\echo '    Le test porte sur le TERRITOIRE, pas sur le code : Pont-de-Buis n''a'
\echo '    aucun atome à son code, et son territoire est pourtant porté par les'
\echo '    deux communes de 1870 qui ont fusionné pour la former.'
SELECT count(*) AS communes_geofla,
       count(*) FILTER (WHERE EXISTS (
           SELECT 1 FROM atom_geom ag
           WHERE  ag.geom && g.geom
             AND  ST_Contains(ag.geom, ST_PointOnSurface(g.geom)))) AS territoire_porte,
       count(*) FILTER (WHERE EXISTS (
           SELECT 1 FROM atom a WHERE a.insee_geofla = g.insee_com)) AS dont_par_le_code
FROM   geofla_commune g;

\echo ''
\echo '--- état des géométries ---'
\echo '    `atome sans geometrie` passe de 0 à n : ce sont les communes nées'
\echo '    puis disparues entre 1943 et 2011, dont la trame 2011 ne sait rien.'
\echo '    Le trou est déclaré, pas comblé par un polygone trop grand.'
SELECT * FROM check_geom();

\echo ''
\echo '--- effectifs 1870-1940 : rigoureusement inchangés ---'
\echo '    Aucun membership n''a été posé : la base ancienne ne doit pas bouger'
\echo '    d''une unité ni d''un atome.'
SELECT d::date AS date, c.*
FROM   (VALUES ('1870-06-01'), ('1885-06-01'), ('1940-06-01')) AS t(d),
       LATERAL count_units(d::date) c
WHERE  c.niveau = 'canton' ORDER BY 1;

\echo ''
\echo 'Pour tout défaire :'
\echo '  DELETE FROM histgis.atom a USING histgis.atome_moderne_trace t'
\echo '   WHERE a.atom_id = t.atom_id;'
\echo '  TRUNCATE histgis.atome_moderne_trace; DROP TABLE histgis.commune_moderne;'
\echo ''
\echo 'Tables : am_manquant, atome_moderne_trace, commune_moderne.'
\echo 'Aucun membership posé — il n''y a pas encore d''unité moderne.'
-- fin du § 21
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 37 — ancien 37_reparer_encodage.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e37
-- ============================================================================
-- histgis — communes.sql § 37 : réparer les noms décodés en Latin-1
--                                     alors qu'ils étaient en Windows-1252
--
--   psql -d histgis -v etape=37 -f communes.sql          -- diagnostic seul
--   psql -d histgis -1 -v appliquer=1 -v etape=37 -f communes.sql
--
-- Le diagnostic
-- -------------
-- `36_recette_annexe_vi.sql` § 6 a sorti des noms contenant U+009C :
-- « Vanduvre-lès-Nancy », « Nux-les-Mines », « Marcq-en-Barul ».
--
-- U+009C est un caractère de contrôle C1, qui n'a rien à faire dans un nom de
-- lieu. C'est la signature exacte d'un octet 0x9C de **Windows-1252** — où il
-- code `œ` — décodé comme du **Latin-1**, où cette position est un caractère
-- de contrôle. Les deux jeux ne diffèrent que sur la plage 0x80-0x9F, et c'est
-- précisément là que vivent œ, Œ, les apostrophes typographiques et les tirets
-- cadratins.
--
-- Les fichiers du COG sont en Windows-1252 ; le chargement les a lus en
-- Latin-1. Le défaut est donc systématique, pas accidentel : il touche tout
-- nom contenant un de ces caractères, et lui seul.
--
-- Comment on le sait
-- ------------------
-- `unit.nom` porte « Morteaux-Couliboeuf » — la graphie `oe` de TRF-GIS, saine
-- — quand `unit_version.nom` porte la version cassée. Deux voies de
-- chargement, une seule fautive. Le COG est en cause, pas TRF-GIS.
--
-- La réparation
-- -------------
-- Bijective et sans perte : chaque caractère de contrôle C1 rencontré est
-- remplacé par le caractère que Windows-1252 place à cette position. Aucune
-- ambiguïté, aucun choix — un caractère de contrôle dans un toponyme n'a
-- jamais d'autre origine.
--
-- Sans `-v appliquer=1`, le script ne fait que mesurer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' ENCODAGE — Windows-1252 lu comme Latin-1'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- La table de correspondance, telle que Windows-1252 la définit
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cp1252_fix;
CREATE TEMP TABLE cp1252_fix (casse text, correct text, nom_du_caractere text);
INSERT INTO cp1252_fix VALUES
    (chr(128), '€', 'signe euro'),
    (chr(130), '‚', 'guillemet-virgule inferieur'),
    (chr(131), 'ƒ', 'f hameçon'),
    (chr(132), '„', 'guillemet-virgule double inferieur'),
    (chr(133), '…', 'points de suspension'),
    (chr(134), '†', 'obele'),
    (chr(136), 'ˆ', 'accent circonflexe'),
    (chr(138), 'Š', 'S caron'),
    (chr(139), '‹', 'guillemet simple gauche'),
    (chr(140), 'Œ', 'OE majuscule'),
    (chr(142), 'Ž', 'Z caron'),
    (chr(145), '‘', 'apostrophe gauche'),
    (chr(146), '’', 'apostrophe droite'),
    (chr(147), '“', 'guillemet gauche'),
    (chr(148), '”', 'guillemet droit'),
    (chr(150), '–', 'tiret demi-cadratin'),
    (chr(151), '—', 'tiret cadratin'),
    (chr(154), 'š', 's caron'),
    (chr(155), '›', 'guillemet simple droit'),
    (chr(156), 'œ', 'oe minuscule'),
    (chr(158), 'ž', 'z caron'),
    (chr(159), 'Ÿ', 'Y trema');

-- ---------------------------------------------------------------------------
-- 1. L'ampleur, table par table
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 1. Ampleur ==='

DROP TABLE IF EXISTS enc_diag;
CREATE TEMP TABLE enc_diag AS
SELECT 'unit.nom'          AS colonne, unit_id AS cle, nom AS valeur FROM unit
WHERE  nom ~ '[-]'
UNION ALL
SELECT 'unit_version.nom', unit_id, nom FROM unit_version
WHERE  nom ~ '[-]';

SELECT colonne, count(*) AS valeurs_atteintes FROM enc_diag
GROUP BY 1 ORDER BY 1;

\echo ''
\echo '=== 2. Quels caracteres, et combien de fois ==='
SELECT f.nom_du_caractere, f.correct AS devrait_etre,
       count(*) AS occurrences
FROM   enc_diag d JOIN cp1252_fix f ON d.valeur LIKE '%' || f.casse || '%'
GROUP  BY 1, 2 ORDER BY 3 DESC;

\echo ''
\echo '=== 3. Le detail ==='
SELECT colonne, cle, valeur AS avant,
       (SELECT string_agg(x.c, '' ORDER BY x.i)
        FROM (SELECT i, coalesce((SELECT f.correct FROM cp1252_fix f
                                  WHERE f.casse = substr(d.valeur, i, 1)),
                                 substr(d.valeur, i, 1)) AS c
              FROM generate_series(1, length(d.valeur)) AS i) x) AS apres
FROM   enc_diag d ORDER BY colonne, cle;

-- ---------------------------------------------------------------------------
-- 4. Appliquer
-- ---------------------------------------------------------------------------
\if :{?appliquer}
\echo ''
\echo '=== 4. Application ==='

DROP TABLE IF EXISTS encodage_trace;
CREATE TABLE encodage_trace AS SELECT colonne, cle, valeur AS avant,
       now() AS repare_le FROM enc_diag;

DO $$
DECLARE f record;
BEGIN
  FOR f IN SELECT casse, correct FROM cp1252_fix LOOP
    UPDATE unit         SET nom = replace(nom, f.casse, f.correct)
     WHERE nom LIKE '%' || f.casse || '%';
    UPDATE unit_version SET nom = replace(nom, f.casse, f.correct)
     WHERE nom LIKE '%' || f.casse || '%';
  END LOOP;
END $$;

SELECT count(*) AS restants_apres_reparation
FROM  (SELECT nom FROM unit UNION ALL SELECT nom FROM unit_version) t
WHERE  nom ~ '[-]';

\echo '    0 restant = repare. Table encodage_trace pour le rollback.'
\else
\echo ''
\echo '=== 4. Rien applique ==='
\echo '    Relancer avec : psql -d histgis -1 -v appliquer=1 -v etape=37 -f communes.sql'
\endif

\echo ''
\echo '=== A verifier ensuite ==='
\echo '    Le meme defaut touche probablement les tables de chargement du COG'
\echo '    (cog_commune_src, cog_canton_src) et tout ce qui en derive. Le'
\echo '    corriger dans unit/unit_version ne suffira pas si un rebuild'
\echo '    recharge les fichiers de la meme facon : la vraie correction est'
\echo '    dans load_cog.sh, ou il faut declarer ENCODING ''WIN1252'' au \copy.'
-- fin du § 37
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 41 — ancien 41_retablissement.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e41
-- ============================================================================
-- communes.sql § 41 — les communes rétablies après 1999
--
--   psql -d histgis -v etape=41 -f sql/communes.sql
--
-- Le défaut, trouvé le 17 août 2026 par Ouézy
-- -------------------------------------------
-- Ouézy (14482), dans le Calvados, est absente de la base entre 1999 et 2006.
-- Ce n'est pas une erreur : **elle n'existait pas**. `insee_mvt` le dit sans
-- ambiguïté :
--
--   1972-01-01  mod 33  14482 Ouézy -> 14149 Cesny-aux-Vignes-Ouézy
--   2006-01-01  mod 21  14149 Cesny-aux-Vignes-Ouézy -> 14482 Ouézy
--
-- Fusionnée-associée en 1972 sous la loi Marcellin, rétablie en 2006. Le COG de
-- 1999 ne connaît que 14149, et la base le suit fidèlement.
--
-- **Mais son polygone, lui, existe.** GEOFLA 2011 porte 14482 séparément,
-- puisque le rétablissement est antérieur au millésime. Entre 1999 et 2006, ce
-- polygone n'a donc aucun rattachement : un trou de couverture de la taille de
-- la commune, dans la couche moderne.
--
-- C'est le MIROIR exact du défaut d'Arrien-en-Bethmale, corrigé par
-- `circo_1986_2012.sql § 40`. Là, une commune née après le début de la série
-- laissait un trou en amont ; ici, une commune disparue puis rétablie laisse un
-- trou en aval. `socle.sql § 11` prolonge vers l'arrière ; rien ne prolongeait
-- vers l'avant.
--
-- L'ampleur, mesurée avant d'écrire
-- ---------------------------------
--   66 communes de GEOFLA 2011 sont absentes du COG 1999
--   21 d'entre elles sont des RÉTABLISSEMENTS datés (mod 21), de 2000 à 2008
--
-- Bercenay-le-Hayer et Trancault (2000), Ousse, Sendets, Ruffiac, Plottes,
-- Draillant (2001), Mauvezin-sur-Gupie (2003), Brabant et Brocourt-en-Argonne
-- (2004), Trémilly (2005), Ouézy et Cuislès (2006), Bosselshausen (2007),
-- Liéoux, Saint-Symphorien, Verquigneul, Rosoy (2008) — la queue des fusions
-- Marcellin de 1971-72, défaites une à une.
--
-- Les 45 autres ne sont pas des rétablissements et ne sont pas traitées ici :
-- elles relèvent d'autres mécanismes, à examiner séparément.
--
-- La faute du premier jet, et sa réparation
-- -----------------------------------------
-- Le commentaire ci-dessus annonçait 21 cas ; **la requête en a sorti 38, parce
-- qu'elle ne croisait jamais la liste des communes absentes du COG 1999**. Elle
-- prenait tout `mod = '21'` postérieur à 1999, y compris des communes bien
-- vivantes en 1999, fusionnées bien plus tard et rétablies ensuite : Bihorel
-- (fusionnée en 2012), 14114 (2017), Sannerville, Villotran, L'Oie, les quatre
-- du Cantal. Pour celles-là la fenêtre `[1999, rétablissement)` couvre des
-- années où la commune existait de plein droit.
--
-- Le garde-fou 3 en a écarté douze sur quatorze — mais **parce que la période
-- était occupée, pas parce que la fenêtre était fausse**. Il a donc laissé
-- passer exactement les cas où la commune existait ET avait un trou : cinq
-- lignes, trois pour 14114 et deux pour Bihorel.
--
-- D'où le garde-fou 5 : la fenêtre ne commence pas au début de la couche
-- moderne, elle commence **à la date où la commune a réellement disparu**, lue
-- dans `insee_mvt` et plafonnée par ce début. Pour la queue Marcellin — les 21
-- cas visés — l'absorption date de 1972-74 et rien ne change. Pour les autres
-- la fenêtre se réduit à la vraie parenthèse de fusion, souvent vide.
--
-- Règle générale, portée dans `METHODE.md` : **un garde-fou qui rattrape une
-- règle fausse donne un résultat juste et une méthode fausse.** Il faut réparer
-- la règle, sans quoi le prochain cas qui échappe au garde-fou passe.
--
-- La règle, et pourquoi elle est plus sûre que celle de 40
-- -------------------------------------------------------
--   « Entre le début de la couche moderne et sa date de rétablissement, la
--     commune reçoit les rattachements de la commune qui l'absorbait. »
--
-- Ici **la filiation est donnée par la source**, elle n'est pas déduite.
-- `insee_mvt` nomme explicitement la commune absorbante (`com_av`) et la date
-- (`date_eff`). Là où `40` devait passer par les voisins de canton et se
-- contenter d'une unanimité, `41` lit un fait.
--
-- Ce qu'on suppose quand même : que le territoire de la commune associée
-- suivait le rattachement de la commune absorbante. C'est vrai par
-- construction — une commune associée n'a pas de rattachement propre, elle est
-- une fraction de l'absorbante — donc l'hypothèse est ici plus faible que
-- partout ailleurs dans la chaîne.
--
-- Cinq garde-fous
-- ---------------
--   1. Seuls les mouvements `mod = '21'` (rétablissement) postérieurs à 1999.
--   2. `com_av <> com_ap` : `insee_mvt` écrit aussi une ligne où la commune
--      rétablie figure des deux côtés, et la prendre ferait hériter la commune
--      d'elle-même.
--   3. On ne pose rien sur une période déjà occupée. La contrainte EXCLUDE le
--      refuserait, mais autant ne pas lui faire annuler la transaction.
--   4. On ne pose que si l'absorbante a effectivement un rattachement sur la
--      période. Sans quoi il n'y a rien à hériter, et on se tait.
--   5. La fenêtre commence à la date d'ABSORPTION, pas au début de la couche
--      moderne. Et si `insee_mvt` n'atteste aucune absorption de la commune par
--      cette mère avant le rétablissement, **le cas est abandonné** : la
--      filiation n'est alors pas établie dans le sens supposé, et tout le
--      fichier repose sur le fait qu'elle le soit.
--   6. Le polygone doit être ORPHELIN. Si l'empreinte géométrique de l'atome
--      est déjà portée par un autre atome rattaché sur la fenêtre, il n'y a pas
--      de trou : le remplir ferait compter le territoire deux fois.
--
-- Le garde-fou 6, et pourquoi la recette 5 ne suffisait pas
-- ---------------------------------------------------------
-- Sept communes rétablies en 2012 ou après — 52033, 52124, 52266, 52278, 52465,
-- 55138, 76601 — sont absentes de GEOFLA 2011, puisque le millésime précède
-- leur rétablissement. Leur atome existe quand même, par la route `successeur`,
-- **et il porte le polygone de la commune absorbante** : mesuré, leur aire est
-- exactement celle de la mère (93,1 km² contre 93,1 pour Val-de-Meuse, 23,2
-- contre 23,2 pour Terre-Natale, et ainsi des cinq autres).
--
-- Il n'y avait donc rien d'orphelin à raccrocher. Leur poser les rattachements
-- de la mère faisait réclamer le même polygone par deux atomes rattachés au même
-- canton — trois pour Val-de-Meuse, que 52033 et 52465 portent tous deux.
--
-- **La recette 5 ne pouvait pas le voir** : elle compare des unités, et il n'y a
-- aucun conflit d'unité — les atomes sont dans le MÊME canton. C'est un double
-- comptage de surface, pas une contradiction d'attribution. La limite n° 7 de
-- `METHODE.md` décrivait déjà ces atomes doublons comme du poids mort
-- inoffensif ; ce fichier les rendait nuisibles.
--
-- Le test se fait sur `md5(ST_AsEWKB(geom))`, l'empreinte du polygone — la même
-- clé que `14_cle_partage.sql`, et la seule qui ne suppose rien. Grouper par un
-- code aurait manqué le cas, puisque les codes diffèrent.
--
-- Deux voies ajoutées le 20 août 2026, après Ousse et Sendets
-- -----------------------------------------------------------
-- Adrien : « dans les Basses-Pyrénées, Ousse et Sendets disparaissent de 2000
-- à 2002 ». Les deux figuraient bien dans les cas retenus, et rien n'était
-- posé pour elles. Deux causes distinctes, mesurées avant d'écrire.
--
-- **A. La mère est coupée entre plusieurs cantons.** Idron, qui absorbait les
-- deux, est rangée par le COG de 1999 à 2001 dans DEUX cantons — Morlaàs et
-- Pau-Ouest — si bien que `24` lui a créé deux atomes-fractions. Toute son
-- attribution vit donc sur ces fractions, et la clause `NOT am.fraction`
-- ci-dessous ne voyait rien. **La réponse était là où le garde-fou refusait de
-- regarder.**
--
-- Or cette coupure n'est pas un obstacle : c'est l'INFORMATION. Le COG coupait
-- Idron parce qu'elle contenait deux anciennes communes de cantons différents.
-- Et le rapprochement est dicté par la source des deux côtés :
--
--   « La fille hérite de la fraction de sa mère dont l'unité est celle que la
--     fille porte elle-même une fois rétablie. »
--
-- Ousse porte Pau-Ouest en 2002, une fraction d'Idron porte Pau-Ouest en
-- 1999-2001 ; Sendets porte Morlaàs, l'autre fraction porte Morlaàs. Mesuré sur
-- les six cas concernés — Carolles, Ousse, Sendets, Mauvezin-sur-Gupie,
-- Verquigneul, Rosoy — **la correspondance est unique six fois sur six**, y
-- compris quand la mère est coupée en TROIS (Béthune, Sens). La règle ne
-- tranche donc aucun conflit : elle constate un accord, comme celle des voisins
-- de canton dans `40`. Sans correspondance unique, on s'abstient.
--
-- **B. L'acte ne tombe pas un 1er janvier.** La couche moderne est bâtie sur
-- les millésimes annuels du COG, mais `insee_mvt` date le rétablissement au
-- jour près. Entre les deux il reste un vide : Ousse est rétablie le 11 mars
-- 2001 et son canton ne commence qu'au 1er janvier 2002.
--
--   « Le premier rattachement moderne d'une commune rétablie commence à la
--     date de l'acte, non au 1er janvier du millésime qui l'enregistre. »
--
-- On n'invente aucune unité : on reporte en arrière celle que la commune porte
-- elle-même, jusqu'au jour où la source dit qu'elle a reparu. Sept communes de
-- plus — Liéoux, Draillant, Cuislès, Plottes, Ruffiac, Plévenon, et
-- Paroy-en-Othe dont le trou dure **un jour**, rétablie le 31 décembre 2003.
--
-- La colonne `provenance` de la trace dit par quelle voie chaque ligne est
-- venue : `mere`, `fraction` ou `raccord`.
--
-- Réversible : tout est tracé dans `retablissement_trace`, section 6.
-- Rejouable : le script retire ses propres lignes avant de recommencer.
-- Prérequis : la couche moderne chargée (`20`, `21`, `24`) et `insee_mvt` (06).
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.insee_mvt') IS NULL THEN
        RAISE EXCEPTION 'insee_mvt absente : jouer socle.sql § 06 avant.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS retablissement_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    niveau        text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    insee         char(5) NOT NULL,   -- la commune rétablie
    insee_mere    char(5) NOT NULL,   -- celle qui l'absorbait
    absorbee_le   date,               -- quand elle a disparu (garde-fou 5)
    retablie_le   date NOT NULL,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

-- Ajoutées après coup : les traces d'un passage antérieur ne les portent pas.
ALTER TABLE retablissement_trace ADD COLUMN IF NOT EXISTS absorbee_le date;
ALTER TABLE retablissement_trace ADD COLUMN IF NOT EXISTS provenance  text;

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM retablissement_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE retablissement_trace;

-- ---------------------------------------------------------------------------
-- 1. Les rétablissements, leur commune absorbante, et la DATE D'ABSORPTION
--
-- Une commune peut avoir été rétablie en plusieurs temps ; on retient le
-- PREMIER rétablissement postérieur au début de la couche moderne, celui qui
-- ferme la fenêtre à combler.
--
-- La fenêtre s'ouvre à l'absorption (garde-fou 5). `insee_mvt` la donne : le
-- dernier mouvement, antérieur au rétablissement, où la commune passe sous
-- cette mère-là. Le `greatest` la ramène au début de la couche moderne quand
-- l'absorption lui est antérieure — le cas Marcellin, qui est la cible.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS ret_cas;
CREATE TEMP TABLE ret_cas AS
WITH debut AS (
    -- le début de la couche moderne, lu et non supposé
    SELECT min(m.valid_from) AS d0
      FROM membership m
      JOIN atom a USING (atom_id)
     WHERE m.valid_from >= DATE '1990-01-01'
),
brut AS (
    SELECT v.com_ap                       AS insee,
           v.com_av                       AS insee_mere,
           v.date_eff                     AS retablie_le,
           row_number() OVER (PARTITION BY v.com_ap ORDER BY v.date_eff) AS rang
      FROM insee_mvt v, debut
     WHERE v.mod = '21'                          -- rétablissement
       AND v.com_av <> v.com_ap                  -- garde-fou 2
       AND v.date_eff > debut.d0
),
absorbee AS (
    SELECT b.insee, b.insee_mere, b.retablie_le,
           (SELECT max(v.date_eff)
              FROM insee_mvt v
             WHERE v.com_av = b.insee            -- la commune y disparaît…
               AND v.com_ap = b.insee_mere       -- …au profit de CETTE mère
               AND v.date_eff < b.retablie_le) AS absorbee_le
      FROM brut b
     WHERE b.rang = 1
)
SELECT a.insee, a.insee_mere, a.retablie_le, a.absorbee_le,
       greatest(d.d0, a.absorbee_le) AS depuis
  FROM absorbee a, debut d
 -- garde-fou 5 : pas d'absorption attestée, pas de filiation, pas de cas.
 WHERE a.absorbee_le IS NOT NULL
   -- et une fenêtre vide ne se comble pas : la commune existait déjà.
   AND greatest(d.d0, a.absorbee_le) < a.retablie_le;

\echo ''
\echo '=== 1. Les cas retenus ==='
SELECT c.insee, coalesce(n.nom, '?') AS commune,
       c.insee_mere, coalesce(nm.nom, '?') AS mere,
       c.absorbee_le, c.depuis, c.retablie_le
  FROM ret_cas c
  LEFT JOIN noms_geofla n  ON n.insee  = c.insee
  LEFT JOIN noms_geofla nm ON nm.insee = c.insee_mere
 ORDER BY c.retablie_le, c.insee;
-- `depuis` > `absorbee_le` signale une fusion POSTÉRIEURE à 1999 : la fenêtre
-- ne couvre alors que la parenthèse de fusion, et non toute la couche moderne.

-- ---------------------------------------------------------------------------
-- 2. Ce que l'absorbante portait sur la fenêtre, découpé à la fenêtre
--
-- `*` intersecte deux `daterange` : le rattachement de la mère et la fenêtre
-- [début de la couche moderne, rétablissement). On ne prend donc jamais plus
-- que ce que la mère avait, ni plus que la fenêtre.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS ret_periode;
CREATE TEMP TABLE ret_periode AS
SELECT af.atom_id                                   AS atom_id,
       mm.unit_id,
       mm.niveau,
       lower(mm.periode * daterange(c.depuis, c.retablie_le, '[)')) AS valid_from,
       upper(mm.periode * daterange(c.depuis, c.retablie_le, '[)')) AS valid_to,
       c.insee, c.insee_mere, c.absorbee_le, c.retablie_le,
       'mere'::text AS provenance
  FROM ret_cas c
  -- l'atome de la commune RÉTABLIE, celui qui porte le polygone orphelin
  JOIN atom af ON af.insee_geofla = c.insee AND NOT af.fraction
  -- l'atome de la commune ABSORBANTE, et ses rattachements sur la fenêtre
  JOIN atom am ON am.insee_geofla = c.insee_mere AND NOT am.fraction
  JOIN membership mm ON mm.atom_id = am.atom_id
                    AND mm.periode && daterange(c.depuis, c.retablie_le, '[)')
 WHERE NOT isempty(mm.periode * daterange(c.depuis, c.retablie_le, '[)'));

-- ---------------------------------------------------------------------------
-- 2 bis. Voie A : la mère n'a son unité que sur des atomes-FRACTIONS
--
-- On ne retient qu'une fraction, celle dont l'unité est exactement celle que la
-- fille porte elle-même une fois rétablie. Le rapprochement vient de la source
-- des deux côtés : la coupure est celle du COG, l'unité de la fille aussi.
--
-- La condition `NOT EXISTS (atome plein…)` réserve cette voie aux cas que la
-- section 2 n'a pas su traiter : là où la mère a un atome plein, il fait foi.
-- ---------------------------------------------------------------------------
INSERT INTO ret_periode
SELECT af.atom_id, mm.unit_id, mm.niveau,
       lower(mm.periode * daterange(c.depuis, c.retablie_le, '[)')),
       upper(mm.periode * daterange(c.depuis, c.retablie_le, '[)')),
       c.insee, c.insee_mere, c.absorbee_le, c.retablie_le,
       'fraction'
  FROM ret_cas c
  JOIN atom af ON af.insee_geofla = c.insee      AND NOT af.fraction
  JOIN atom am ON am.insee_geofla = c.insee_mere AND     am.fraction
  JOIN membership mm ON mm.atom_id = am.atom_id
                    AND mm.periode && daterange(c.depuis, c.retablie_le, '[)')
 WHERE NOT isempty(mm.periode * daterange(c.depuis, c.retablie_le, '[)'))
   -- l'unité que la fille porte elle-même après son rétablissement
   AND mm.unit_id = (SELECT m2.unit_id FROM membership m2
                      WHERE m2.atom_id = af.atom_id
                        AND m2.niveau  = mm.niveau
                        AND m2.valid_from >= c.retablie_le
                      ORDER BY m2.valid_from LIMIT 1)
   -- et seulement si l'atome plein de la mère ne dit rien à ce niveau
   AND NOT EXISTS (SELECT 1
                     FROM atom ap
                     JOIN membership mp ON mp.atom_id = ap.atom_id
                    WHERE ap.insee_geofla = c.insee_mere AND NOT ap.fraction
                      AND mp.niveau = mm.niveau
                      AND mp.periode && daterange(c.depuis, c.retablie_le, '[)'));

-- ---------------------------------------------------------------------------
-- 2 ter. Voie B : raccorder l'acte au premier millésime
--
-- La couche moderne commence au 1er janvier du millésime qui enregistre la
-- commune ; l'acte, lui, est daté au jour près. On reporte en arrière l'unité
-- que la commune porte ELLE-MÊME, jusqu'au jour de sa réapparition. Aucune
-- unité n'est inventée.
--
-- `DISTINCT ON (atome, niveau)` : le premier rattachement propre à chaque
-- niveau, et lui seul.
-- ---------------------------------------------------------------------------
INSERT INTO ret_periode
SELECT DISTINCT ON (af.atom_id, m.niveau)
       af.atom_id, m.unit_id, m.niveau,
       c.retablie_le, m.valid_from,
       c.insee, c.insee_mere, c.absorbee_le, c.retablie_le,
       'raccord'
  FROM ret_cas c
  JOIN atom af ON af.insee_geofla = c.insee AND NOT af.fraction
  JOIN membership m ON m.atom_id = af.atom_id
                   AND m.valid_from > c.retablie_le
                   -- Le raccord ne va QUE jusqu'au premier 1er janvier suivant
                   -- l'acte : c'est le millésime qui enregistre la commune, et
                   -- c'est tout ce que la règle prétend expliquer.
                   --
                   -- Sans cette borne, la voie `raccord` reporterait en arrière
                   -- n'importe quel rattachement ultérieur. Ouézy, rétablie en
                   -- 2006, aurait reçu la circonscription de 2009 dès 2006 —
                   -- une unité qui n'existait pas encore, sur une période libre
                   -- que le garde-fou 3 laisse passer.
                   --
                   -- Vérifié sur les sept cas : le premier millésime tombe
                   -- exactement au 1er janvier suivant, sans exception.
                   AND m.valid_from = date_trunc(
                           'year', c.retablie_le + interval '1 year')::date
 ORDER BY af.atom_id, m.niveau, m.valid_from;

-- Garde-fou 3 : ne rien poser sur une période déjà occupée.
DELETE FROM ret_periode p
 WHERE EXISTS (
    SELECT 1 FROM membership m
     WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
       AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

-- ---------------------------------------------------------------------------
-- Garde-fou 6 : le polygone doit être orphelin.
--
-- On calcule l'empreinte des atomes candidats, puis on cherche tout AUTRE atome
-- de même empreinte déjà rattaché sur la fenêtre. S'il en existe un, le
-- territoire est déjà couvert et il n'y a pas de trou.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS ret_empreinte;
CREATE TEMP TABLE ret_empreinte AS
SELECT DISTINCT p.atom_id, md5(ST_AsEWKB(g.geom)) AS empreinte
  FROM ret_periode p
  JOIN atom_geom g ON g.atom_id = p.atom_id;

DROP TABLE IF EXISTS ret_jumeau;
CREATE TEMP TABLE ret_jumeau AS
SELECT e.atom_id, g.atom_id AS jumeau
  FROM ret_empreinte e
  JOIN atom_geom g ON md5(ST_AsEWKB(g.geom)) = e.empreinte
                  AND g.atom_id <> e.atom_id;

\echo ''
\echo '=== 2 bis. Écartés par le garde-fou 6 : polygone déjà porté ==='
SELECT DISTINCT p.insee, coalesce(n.nom, '?') AS commune,
       p.insee_mere, j.jumeau AS atome_qui_porte_deja,
       round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2
  FROM ret_periode p
  JOIN ret_jumeau j ON j.atom_id = p.atom_id
  JOIN atom_geom g  ON g.atom_id = p.atom_id
  LEFT JOIN noms_geofla n ON n.insee = p.insee
 WHERE EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = j.jumeau AND m.niveau = p.niveau
                  AND m.periode && daterange(p.valid_from, p.valid_to, '[)'))
 ORDER BY 1;
-- Mesuré le 17 août 2026 : les sept communes de la route `successeur`.

DELETE FROM ret_periode p
 WHERE EXISTS (
    SELECT 1
      FROM ret_jumeau j
      JOIN membership m ON m.atom_id = j.jumeau
                       AND m.niveau  = p.niveau
                       AND m.periode && daterange(p.valid_from, p.valid_to, '[)')
     WHERE j.atom_id = p.atom_id);

-- Un atome rétabli peut correspondre à plusieurs atomes-mères (communes
-- absorbées puis refondues) : on ne garde qu'une ligne par (atome, niveau,
-- période), sans quoi la contrainte EXCLUDE ferait échouer la transaction.
DELETE FROM ret_periode a
 USING ret_periode b
 WHERE a.atom_id = b.atom_id AND a.niveau = b.niveau
   AND a.valid_from = b.valid_from
   AND a.unit_id > b.unit_id;

\echo ''
\echo '=== 2. Ce qui va être posé ==='
SELECT provenance, niveau, count(*) AS periodes,
       count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
  FROM ret_periode GROUP BY 1, 2 ORDER BY 1, 2;
-- `mere`     : l'atome plein de l'absorbante, le cas ordinaire.
-- `fraction` : la mère était coupée entre plusieurs unités — six communes.
-- `raccord`  : entre l'acte et le premier millésime — sept communes.

-- ---------------------------------------------------------------------------
-- 3. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to
      FROM ret_periode
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO retablissement_trace (membership_id, atom_id, unit_id, niveau,
                                  valid_from, valid_to, insee, insee_mere,
                                  absorbee_le, retablie_le, provenance)
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau,
       i.valid_from, i.valid_to, p.insee, p.insee_mere,
       p.absorbee_le, p.retablie_le, p.provenance
  FROM ins i
  JOIN ret_periode p ON p.atom_id = i.atom_id
                    AND p.niveau  = i.niveau
                    AND p.valid_from = i.valid_from
                    AND p.unit_id = i.unit_id;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Posé, par commune ==='
SELECT t.insee, coalesce(n.nom, '?') AS commune, t.insee_mere,
       t.retablie_le, count(*) AS lignes,
       string_agg(DISTINCT t.niveau, ', ')     AS niveaux,
       string_agg(DISTINCT t.provenance, ', ') AS voies
  FROM retablissement_trace t
  LEFT JOIN noms_geofla n ON n.insee = t.insee
 GROUP BY 1, 2, 3, 4 ORDER BY t.retablie_le, t.insee;

\echo ''
\echo '=== 4. Ouézy, le cas qui a révélé le défaut ==='
SELECT m.niveau, m.unit_id, u.nom, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 41' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN retablissement_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '14482' AND m.valid_from >= DATE '1990-01-01'
 ORDER BY m.niveau, m.valid_from;
-- Attendu : une chaîne continue de 1999 à 2013, sans trou entre 1999 et 2006.

\echo ''
\echo '=== 5. Aucun atome dans deux unités du même niveau à la même date ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT atom_id, niveau, periode
          FROM membership GROUP BY 1, 2, 3
        HAVING count(DISTINCT unit_id) > 1) x
 GROUP BY niveau;
-- Attendu : aucune ligne, ou seulement les villes coupées déjà connues.

\echo ''
\echo '=== 6. Aucune ligne posée sur une année où la commune existait ==='
SELECT t.insee, t.niveau, t.valid_from, t.absorbee_le
  FROM retablissement_trace t
 WHERE t.valid_from < t.absorbee_le
 ORDER BY 1, 2, 3;
-- Attendu : aucune ligne. C'est la recette du garde-fou 5, et elle est la
-- seule qui distingue une règle juste d'un garde-fou chanceux.
--
-- Avant le garde-fou 5, mesuré le 17 août 2026 : cinq lignes fautives, trois
-- pour 14114 (absorbée en 2017, donc vivante de 1999 à 2017) et deux pour
-- Bihorel 76095 (absorbée en 2012). Les 36 autres étaient justes — absorptions
-- de 1972 à 1974, la queue Marcellin, entièrement sous la fenêtre.

\echo ''
\echo '=== 7. Aucun polygone réclamé deux fois — recette GÉOMÉTRIQUE ==='
SELECT t.insee, t.niveau, t.valid_from, t.atom_id, j.jumeau
  FROM retablissement_trace t
  JOIN ret_jumeau j ON j.atom_id = t.atom_id
 WHERE EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = j.jumeau AND m.niveau = t.niveau
                  AND m.periode && daterange(t.valid_from, t.valid_to, '[)'))
 ORDER BY 1, 2, 3;
-- Attendu : aucune ligne.
--
-- **Cette recette est indispensable et la recette 5 ne la remplace pas.** La 5
-- compare des unités : deux atomes portant le même polygone dans le MÊME canton
-- ne lui paraissent pas contradictoires, et pourtant le canton compte alors ce
-- territoire deux fois. Une recette d'attribution ne voit pas une erreur de
-- surface — il faut interroger la géométrie pour la voir.

\echo ''
\echo '=== 8. Ousse et Sendets, le cas qui a révélé les deux voies ==='
SELECT a.insee_geofla, coalesce(n.nom, '?') AS commune,
       m.unit_id, u.nom AS canton, m.valid_from, m.valid_to,
       coalesce(t.provenance, '') AS origine
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                   AND m.valid_to > DATE '1998-01-01'
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
  LEFT JOIN retablissement_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla IN ('64439', '64518') AND NOT a.fraction
 ORDER BY a.insee_geofla, m.valid_from;
-- Attendu : chaîne continue de 1999 à 2013 pour chacune. Ousse dans Pau-Ouest
-- (6431), Sendets dans Morlaàs (6423), les deux depuis 1999 — par la voie
-- `fraction` jusqu'au 11 mars 2001, par `raccord` jusqu'au 1er janvier 2002,
-- puis par la couche moderne.

\echo ''
\echo '=== 9. Trous restants entre 1999 et 2013 chez les communes traitées ==='
WITH lignes AS (
    SELECT DISTINCT t.insee, m.valid_from, m.valid_to
      FROM retablissement_trace t
      JOIN atom aa ON aa.insee_geofla = t.insee AND NOT aa.fraction
      JOIN membership m ON m.atom_id = aa.atom_id AND m.niveau = 'canton'
                       AND m.valid_to > DATE '1999-01-01'
),
trous AS (
    SELECT insee, valid_to AS de,
           lead(valid_from) OVER (PARTITION BY insee ORDER BY valid_from) AS a
      FROM lignes
    UNION ALL
    SELECT insee, DATE '1999-01-01', min(valid_from) FROM lignes GROUP BY insee
)
SELECT x.insee, coalesce(n.nom, '?') AS commune, x.de, x.a, x.a - x.de AS jours
  FROM trous x LEFT JOIN noms_geofla n ON n.insee = x.insee
 WHERE x.a IS NOT NULL AND x.a > x.de
 ORDER BY 5 DESC;
-- Attendu : aucune ligne.
--
-- Cette recette ne vaut QUE pour les communes que le fichier a traitées. Les
-- cinq de Haute-Marne écartées par le garde-fou 6 y montreraient un trou de
-- 1999 à 2012 qui n'en est pas un : leur atome porte le polygone de la mère,
-- déjà rattachée. C'est la règle de `METHODE.md` — interroger un atome ne
-- renseigne pas sur un territoire — et c'est pourquoi la jointure part de la
-- trace et non de la liste des communes.

-- ---------------------------------------------------------------------------
-- 5. Ce que ce fichier NE traite PAS
--
-- Les 45 autres communes de GEOFLA 2011 absentes du COG 1999 ne sont pas des
-- rétablissements. Elles peuvent être des créations postérieures, des
-- changements de code, ou des écarts de millésime entre GEOFLA et le COG. Les
-- traiter par la même règle serait leur appliquer une filiation que la source
-- ne donne pas.
--
-- Pour les lister :
--
--   SELECT n.insee, n.nom FROM noms_geofla n
--    WHERE NOT EXISTS (SELECT 1 FROM commune_moderne c
--                       WHERE c.code = n.insee AND c.valid_from <= '1999-06-01'
--                         AND c.valid_to > '1999-06-01')
--      AND NOT EXISTS (SELECT 1 FROM retablissement_trace t
--                       WHERE t.insee = n.insee);
--
-- ---------------------------------------------------------------------------
-- 6. Pour défaire
--
--   DELETE FROM membership m USING retablissement_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE retablissement_trace;
-- ---------------------------------------------------------------------------
-- fin du § 41
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 42 — ancien 42_rattachement_arriere.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e42
-- ============================================================================
-- communes.sql § 42 — rattacher le passé d'un atome qui existe déjà
--
--   psql -d histgis -v etape=42 -f sql/communes.sql
--
-- Le défaut, trouvé le 17 août 2026 par Chisa
-- -------------------------------------------
-- Adrien : « la commune de Chisa est absente de la Corse 1870-1940 ».
--
-- Elle n'est pas absente de la base : elle y est **depuis 1986**, portée par
-- l'atome `M2B366` que `communes.sql § 21` a créé. Ce qui manque, ce n'est
-- pas le polygone, c'est le rattachement d'avant sa naissance.
--
-- Chisa a été créée le 12 avril 1947 par détachement de **Ventiseri**
-- (`insee_mvt`, mod 20). Avant cette date, son territoire était corse, français,
-- et relevait du canton de Ventiseri. Il doit donc porter la chronologie de
-- Ventiseri jusqu'en 1947.
--
-- Butry-sur-Oise est le cas jumeau : créée le 1er août 1948 par détachement
-- d'Auvers-sur-Oise, portée par `M95120`.
--
-- Pourquoi `15` ne peut pas les traiter
-- -------------------------------------
-- `socle.sql § 15` fait exactement ce travail, mais seulement pour les
-- communes dont **aucun atome ne porte le polygone** : il en crée un, puis lui
-- recopie la chronologie de la mère. Son test de sélection demande « ce
-- territoire est-il porté par un atome ? ».
--
-- Chisa et Butry y répondent OUI depuis `21`. Et elles y répondent oui
-- **précisément parce que `15` avait échoué sur elles** : leur mouvement de
-- création nomme `20366` et `78692`, codes d'avant le recodage de la Corse
-- (1976) et le démembrement de la Seine-et-Oise (1968), que `15` comparait au
-- code GEOFLA moderne. N'ayant pas d'atome `N`, elles ont reçu un atome `M` de
-- `21`, qui les a crues neuves. Les deux fichiers se sont partagé le territoire
-- sans se voir.
--
-- `15` résout désormais les codes (garde-fou 6), mais cela ne suffit plus : le
-- test de la section 1 les écarte avant le raccord. Lui faire poser des
-- rattachements sur des atomes qu'il n'a pas créés romprait son contrat — « je
-- crée mes atomes, je les retire ». D'où ce fichier, additif et tracé.
--
-- La règle
-- --------
--   « Un atome dont le polygone est celui d'une commune à la création
--     DOCUMENTÉE, et qui n'a aucun rattachement avant cette création, reçoit la
--     chronologie de sa mère pour toute la période antérieure. »
--
-- C'est mot pour mot le pari de `11` et de `15`, appliqué à un atome existant
-- au lieu d'un atome créé. La filiation est **donnée par la source**, comme en
-- `41` : `insee_mvt` nomme `com_av` et `date_eff`.
--
-- Ce qui est DÉLIBÉRÉMENT laissé de côté
-- --------------------------------------
-- **Tende et La Brigue.** Elles figurent dans la même liste — créées le
-- 1947-09-17, aucun rattachement en 1870 — et elles doivent y rester. Leur
-- mouvement INSEE a un `com_av` **VIDE** : le territoire vient d'Italie, il n'y
-- a pas de commune mère, et la source le dit. Le garde-fou 1 les écarte sans
-- qu'on ait à les nommer. 271,1 km² qui ne sont pas un défaut de la base mais
-- un fait de l'histoire.
--
-- **Stuckange.** Sa mère est Kuntzig, qui est elle-même sans rattachement en
-- 1870. Le garde-fou 4 la laisse : une mère qui n'a rien ne transmet rien.
--
-- **Chamrousse.** Elle relève de `15`, pas d'ici — son polygone n'est porté que
-- par les débris d'un passage précédent de `15`, dont le nettoyage a été
-- corrigé le même jour. Rejouer `15` puis `24` la rétablit.
--
-- Cinq garde-fous
-- ---------------
--   1. `com_av` non vide : pas de filiation, pas de recopie. C'est Tende.
--   2. Les codes sont résolus à travers les recodages `mod 41`, aux deux bouts.
--      Sans cela, ni la fille ni la mère ne se retrouvent.
--   3. On ne pose rien sur une période déjà occupée.
--   4. On ne pose que ce que la mère porte réellement.
--   5. Rien après la date de création : le territoire cesse d'être à la mère le
--      jour où la fille naît. La borne est la date exacte, pas l'année.
--
-- Réversible : `rattachement_arriere_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- Prérequis : `15` joué (il construit `creation_recodage`), `21`, `24`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.creation_recodage') IS NULL THEN
        RAISE EXCEPTION 'socle.sql § 15 doit être joué avant : il '
                        'construit creation_recodage, la résolution des codes.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 0. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS rattachement_arriere_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    niveau        text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    insee         char(5) NOT NULL,   -- la commune née après la série
    insee_mere    char(5) NOT NULL,
    creee_le      date NOT NULL,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM rattachement_arriere_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE rattachement_arriere_trace;

-- ---------------------------------------------------------------------------
-- 1. Les cas : création documentée, atome existant, aucun rattachement au
--    début de la série
--
-- Le test porte sur le RATTACHEMENT à une date, pas sur l'existence d'un
-- atome. C'est la correction de fond : un atome sans rattachement couvre
-- géométriquement et ne couvre rien dans le temps.
-- ---------------------------------------------------------------------------
-- ---------------------------------------------------------------------------
-- `d0` — le début de la SÉRIE CANTONALE, et non le début de la base
-- ---------------------------------------------------------------------------
-- Ce fichier disait `SELECT min(valid_from) FROM membership`, tous niveaux
-- confondus. C'était juste le 17 août 2026, où la base commençait en 1870.
--
-- **Ça ne l'est plus depuis `54`**, qui a fait démarrer Paris en 1815, et
-- encore moins depuis `91` et la Seine. `d0` a glissé à 1815-01-01, et le
-- garde-fou « le territoire ne doit être rattaché par AUCUN atome à cette
-- date » a cessé de garder quoi que ce soit : à 1815, seuls les 48 quartiers
-- de Vasserot ont un rattachement, donc **toute commune de France y répond
-- oui**. La sélection est passée de 2 cas à 274 — c'est ce qu'a rendu le
-- premier passage de la chaîne complète, le 6 septembre 2026.
--
-- L'alarme du § suivant a fait son travail : elle a refusé d'écrire. Sans
-- elle, 272 communes auraient reçu la chronologie de leur mère sur un trou
-- qui n'existe pas.
--
-- La date qui a un sens ici est celle où commence la série que `11`, `15` et
-- ce fichier raisonnent — la série cantonale de TRF-GIS. Elle se demande au
-- niveau `canton`, que Paris avant 1870 ne peuple pas : les fichiers `54`,
-- `55`, `56`, `57`, `90` et `91` ne posent que du `circo`.
--
-- Et elle est ASSERTÉE, parce qu'une valeur dérivée qui glisse est
-- précisément ce qui vient de se produire : si un jour un fichier pose du
-- canton avant 1870, ce fichier doit s'arrêter et être relu, pas se dégrader
-- en silence.
--
-- *Un garde-fou calculé sur l'état de la base se relâche quand la base change,
-- et il ne le dit pas. Celui-ci ne protégeait plus rien depuis `54`, et rien
-- ne l'aurait montré tant que la chaîne s'arrêtait avant.*
-- ---------------------------------------------------------------------------
DO $$
DECLARE d date;
BEGIN
    SELECT min(valid_from) INTO d FROM membership WHERE niveau = 'canton';
    IF d IS NULL THEN
        RAISE EXCEPTION 'Aucun rattachement cantonal : la base n''est pas chargée.';
    END IF;
    IF d <> DATE '1870-01-01' THEN
        RAISE EXCEPTION E'La serie cantonale commence en %, et non 1870-01-01.\n'
            '  Ce fichier compare la date de creation d''une commune au debut de\n'
            '  la serie, et teste qu''aucun atome ne portait son territoire a\n'
            '  cette date. Si le canton remonte plus haut, le test change de\n'
            '  sens : relire le paragraphe d0 avant de continuer.', d;
    END IF;
END $$;

DROP TABLE IF EXISTS ra_cas;
CREATE TEMP TABLE ra_cas AS
WITH debut AS (
    SELECT min(valid_from) AS d0 FROM membership WHERE niveau = 'canton'
),
-- garde-fou 2 : les deux bouts résolus à travers les recodages
mvt AS (
    SELECT coalesce(rp.moderne, i.com_ap) AS insee,
           coalesce(rv.moderne, i.com_av) AS insee_mere,
           i.com_av                       AS insee_mere_source,
           i.date_eff                     AS creee_le,
           i.libelle_av                   AS nom_mere
      FROM insee_mvt i
      LEFT JOIN creation_recodage rp ON rp.ancien = i.com_ap
      LEFT JOIN creation_recodage rv ON rv.ancien = i.com_av
     WHERE i.mod IN ('20', '21')
       -- garde-fou 1 : une création ex nihilo n'a pas de mère. Tende et La
       -- Brigue, venues d'Italie en 1947, sont écartées ici et doivent l'être.
       AND i.com_av IS NOT NULL
       AND btrim(i.com_av) <> ''
       AND i.com_av IS DISTINCT FROM i.com_ap
),
-- la création la plus ancienne : celle qui détache le territoire
premier AS (
    SELECT DISTINCT ON (insee) insee, insee_mere, insee_mere_source,
           creee_le, nom_mere
      FROM mvt ORDER BY insee, creee_le
)
SELECT p.*, a.atom_id, d.d0 AS depuis
  FROM premier p
  CROSS JOIN debut d
  JOIN geofla_commune g ON g.insee_com = p.insee
  -- L'atome doit porter EXACTEMENT le polygone de la commune.
  --
  -- Premier jet, et il était grossièrement faux : le test était
  -- `ST_Contains(ag.geom, ST_PointOnSurface(g.geom))`, celui de la couverture.
  -- Il accroche n'importe quel atome CONTENANT le point — une fraction, un
  -- polygone englobant, l'atome d'une commune absorbante. 144 cas au lieu de 2,
  -- et la chronologie de Ventiseri posée sur `21387#1324`.
  --
  -- Le test de couverture répond « ce territoire est-il couvert » ; il ne
  -- répond pas « quel atome EST cette commune ». C'est `ST_Equals` qu'il faut,
  -- comme au garde-fou 1 de `15` pour les mères — et pour la même raison :
  -- `atom_geom.geom` est construit par ST_UnaryUnion, donc l'empreinte binaire
  -- ne convient pas davantage.
  JOIN atom_geom ag ON ag.geom && g.geom
                   AND ST_Equals(ag.geom, ST_Multi(g.geom))
  JOIN atom a ON a.atom_id = ag.atom_id AND NOT a.fraction
 WHERE p.creee_le > d.d0
   -- Le TERRITOIRE ne doit être rattaché par AUCUN atome à cette date.
   --
   -- Deuxième jet, et il était encore faux : le test ne portait que sur
   -- l'atome `a` retenu ci-dessus. Or un même polygone peut être porté par
   -- PLUSIEURS atomes — un atome historique rattaché depuis 1870 et un atome
   -- `M` créé par `21`, qui ne l'est pas. Le second suffisait à faire entrer
   -- la commune : 21 cas au lieu de 2, presque tous déjà couverts.
   --
   -- C'est la leçon de `41` prise par l'autre bout : là-bas un polygone porté
   -- deux fois faisait compter deux fois ; ici il fait croire à un trou. Dans
   -- les deux cas, **interroger un atome ne renseigne pas sur un territoire**.
   AND NOT EXISTS (
       SELECT 1
         FROM atom_geom ag2
         JOIN membership m ON m.atom_id = ag2.atom_id
                          AND m.niveau  = 'canton'
                          AND m.periode @> d.d0
        WHERE ag2.geom && g.geom
          AND ST_Contains(ag2.geom, ST_PointOnSurface(g.geom)))
   -- garde-fou 6 : une seule mère possible. Plusieurs atomes sous le code de
   -- la mère, ce sont plusieurs chronologies concurrentes ; on ne tranche pas,
   -- on s'abstient et on le dit en section 1 bis.
   AND (SELECT count(*) FROM atom am
         WHERE am.insee_geofla = p.insee_mere AND NOT am.fraction) = 1;

-- ---------------------------------------------------------------------------
-- Alarme, et non règle : la population mesurée le 17 août 2026 est de DEUX
-- communes — Chisa et Butry-sur-Oise. Un saut à plusieurs dizaines ne veut pas
-- dire que l'histoire a changé, il veut dire que la sélection a dérivé. Le
-- fichier s'arrête plutôt que de poser.
-- ---------------------------------------------------------------------------
DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM ra_cas;
    IF n > 20 THEN
        RAISE EXCEPTION 'ra_cas contient % cas, attendu de l''ordre de 2. '
                        'La sélection a dérivé : rien n''est posé.', n;
    END IF;
END $$;

\echo ''
\echo '=== 1. Les cas retenus ==='
SELECT c.insee, coalesce(n.nom, '?') AS commune, c.atom_id,
       c.insee_mere, c.insee_mere_source AS mere_dans_l_acte, c.nom_mere,
       c.creee_le
  FROM ra_cas c
  LEFT JOIN noms_geofla n ON n.insee = c.insee
 ORDER BY c.creee_le, c.insee;
-- Attendu le 17 août 2026 : Chisa 2B366 et Butry-sur-Oise 95120.
-- Tende et La Brigue NE doivent PAS y figurer — com_av vide, garde-fou 1.

\echo ''
\echo '=== 1 bis. Écartés, et pourquoi — rien n''est posé pour eux ==='
WITH debut AS (SELECT min(valid_from) AS d0 FROM membership
                WHERE niveau = 'canton'),   -- voir le paragraphe d0
mvt AS (
    SELECT DISTINCT ON (coalesce(rp.moderne, i.com_ap))
           coalesce(rp.moderne, i.com_ap) AS insee,
           coalesce(rv.moderne, i.com_av) AS insee_mere,
           i.com_av                       AS com_av_brut,
           i.date_eff                     AS creee_le
      FROM insee_mvt i
      LEFT JOIN creation_recodage rp ON rp.ancien = i.com_ap
      LEFT JOIN creation_recodage rv ON rv.ancien = i.com_av
     WHERE i.mod IN ('20', '21') AND i.com_av IS DISTINCT FROM i.com_ap
     ORDER BY 1, i.date_eff
)
SELECT g.insee_com, g.nom_comm,
       round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2,
       m.creee_le,
       CASE
         -- Deux absences très différentes, que le premier jet confondait :
         -- une commune ABSENTE du fichier des mouvements (créée avant 1943,
         -- hors de portée — les mosellanes, Philippsbourg, Mittlach) et une
         -- commune PRÉSENTE mais sans mère (Tende et La Brigue, venues
         -- d'Italie). La première est une lacune de la source, la seconde un
         -- fait qu'elle énonce.
         WHEN m.insee IS NULL
              THEN 'absente du fichier INSEE : créée avant 1943'
         WHEN m.com_av_brut IS NULL OR btrim(m.com_av_brut) = ''
              THEN 'création ex nihilo : la source dit qu''il n''y a pas de mère'
         WHEN NOT EXISTS (SELECT 1 FROM atom am
                           WHERE am.insee_geofla = m.insee_mere
                             AND NOT am.fraction)
              THEN 'aucun atome sous le code de la mère'
         WHEN (SELECT count(*) FROM atom am
                WHERE am.insee_geofla = m.insee_mere AND NOT am.fraction) > 1
              THEN 'plusieurs mères possibles : on s''abstient'
         WHEN NOT EXISTS (SELECT 1 FROM atom_geom ag
                           WHERE ag.geom && g.geom
                             AND ST_Equals(ag.geom, ST_Multi(g.geom)))
              THEN 'aucun atome ne porte exactement ce polygone'
         ELSE 'la mère elle-même n''est pas rattachée au début de la série'
       END AS motif
  FROM geofla_commune g
  LEFT JOIN mvt m ON m.insee = g.insee_com
  CROSS JOIN debut d
 WHERE NOT EXISTS (
       SELECT 1 FROM atom_geom ag
         JOIN membership mb ON mb.atom_id = ag.atom_id
                           AND mb.niveau  = 'canton'
                           AND mb.periode @> d.d0
        WHERE ag.geom && g.geom
          AND ST_Contains(ag.geom, ST_PointOnSurface(g.geom)))
   AND NOT EXISTS (SELECT 1 FROM ra_cas c WHERE c.insee = g.insee_com)
 ORDER BY km2 DESC LIMIT 20;
-- Mesuré le 17 août 2026 : Tende et La Brigue en « création ex nihilo », et
-- une vingtaine de mosellanes en « absente du fichier INSEE ». Ces dernières
-- sont la piste HAC de `METHODE.md` § 6.2 quater, pas un défaut de ce fichier.

-- ---------------------------------------------------------------------------
-- 2. Ce que la mère portait avant la création
--
-- L'intersection avec `[début, création)` fait tout le travail du garde-fou 5 :
-- on ne prend jamais plus que ce que la mère avait, ni plus que la fenêtre.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS ra_periode;
CREATE TEMP TABLE ra_periode AS
SELECT c.atom_id,
       mm.unit_id,
       mm.niveau,
       lower(mm.periode * daterange(c.depuis, c.creee_le, '[)')) AS valid_from,
       upper(mm.periode * daterange(c.depuis, c.creee_le, '[)')) AS valid_to,
       c.insee, c.insee_mere, c.creee_le
  FROM ra_cas c
  -- l'atome de la MÈRE : par le code GEOFLA, résolu
  JOIN atom am ON am.insee_geofla = c.insee_mere AND NOT am.fraction
  JOIN membership mm ON mm.atom_id = am.atom_id
                    AND mm.periode && daterange(c.depuis, c.creee_le, '[)')
 WHERE NOT isempty(mm.periode * daterange(c.depuis, c.creee_le, '[)'));

-- Garde-fou 3 : ne rien poser sur une période déjà occupée.
DELETE FROM ra_periode p
 WHERE EXISTS (
    SELECT 1 FROM membership m
     WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
       AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

-- Une seule ligne par (atome, niveau, période).
--
-- Premier jet : `AND a.unit_id > b.unit_id`. Il ne retire QUE les doublons de
-- valeurs différentes et laisse passer deux lignes strictement identiques —
-- que l'EXCLUDE refuse tout autant :
--
--   conflicting key value violates exclusion constraint
--   Key (atom_id, niveau, periode)=(21387#1324, circo, [1870-01-01,1876-01-01))
--   conflicts with existing key (… même valeur …)
--
-- Le `ctid` tranche sans supposer que les lignes diffèrent.
DELETE FROM ra_periode a
 USING ra_periode b
 WHERE a.atom_id = b.atom_id AND a.niveau = b.niveau
   AND a.valid_from = b.valid_from
   AND a.ctid > b.ctid;

\echo ''
\echo '=== 2. Ce qui va être posé ==='
SELECT niveau, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
  FROM ra_periode GROUP BY niveau ORDER BY niveau;

-- ---------------------------------------------------------------------------
-- 3. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to
      FROM ra_periode
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO rattachement_arriere_trace (membership_id, atom_id, unit_id, niveau,
                                        valid_from, valid_to, insee, insee_mere,
                                        creee_le)
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau,
       i.valid_from, i.valid_to, p.insee, p.insee_mere, p.creee_le
  FROM ins i
  JOIN ra_periode p ON p.atom_id = i.atom_id
                   AND p.niveau  = i.niveau
                   AND p.valid_from = i.valid_from
                   AND p.unit_id = i.unit_id;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Posé, par commune ==='
SELECT t.insee, coalesce(n.nom, '?') AS commune, t.atom_id, t.insee_mere,
       t.creee_le, count(*) AS lignes,
       string_agg(DISTINCT t.niveau, ', ') AS niveaux,
       min(t.valid_from) AS depuis, max(t.valid_to) AS jusqu_a
  FROM rattachement_arriere_trace t
  LEFT JOIN noms_geofla n ON n.insee = t.insee
 GROUP BY 1, 2, 3, 4, 5 ORDER BY t.creee_le, t.insee;

\echo ''
\echo '=== 4. Chisa, le cas qui a révélé le défaut ==='
SELECT m.niveau, m.unit_id, u.nom, m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 42' END AS origine
  FROM membership m
  JOIN atom a USING (atom_id)
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN rattachement_arriere_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '2B366'
 ORDER BY m.niveau, m.valid_from;
-- Attendu : le canton de Ventiseri — Prunelli-di-Fiumorbo — depuis 1870, et
-- l'alternance liste/uninominal pour la circonscription.

\echo ''
\echo '=== 5. Aucun atome dans deux unités du même niveau à la même date ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT atom_id, niveau, periode
          FROM membership GROUP BY 1, 2, 3
        HAVING count(DISTINCT unit_id) > 1) x
 GROUP BY niveau;
-- Attendu : aucune ligne.

\echo ''
\echo '=== 6. Aucun polygone réclamé deux fois — recette GÉOMÉTRIQUE ==='
\echo '    Ce fichier ne crée AUCUN atome ni AUCUNE géométrie : il ne peut pas'
\echo '    doubler une surface. La recette est là parce que la leçon de 41 est'
\echo '    récente et que l''affirmation doit être vérifiée, pas crue.'
SELECT count(*) AS polygones_reclames_deux_fois
  FROM rattachement_arriere_trace t
  JOIN atom_geom gt ON gt.atom_id = t.atom_id
  JOIN atom_geom gj ON gj.atom_id <> t.atom_id
                   AND md5(ST_AsEWKB(gj.geom)) = md5(ST_AsEWKB(gt.geom))
  JOIN membership m ON m.atom_id = gj.atom_id
                   AND m.niveau  = t.niveau
                   AND m.periode && daterange(t.valid_from, t.valid_to, '[)');

\echo ''
\echo '=== 7. Ce qui reste NON COUVERT au début de la série ==='
\echo '    Tende et La Brigue doivent y rester : italiennes jusqu''en 1947,'
\echo '    sans commune mère dans la source. Ce n''est pas un défaut.'
SELECT g.code_dept AS dep, g.insee_com, g.nom_comm,
       round((ST_Area(g.geom) / 1e6)::numeric, 1) AS km2
  FROM geofla_commune g
 WHERE NOT EXISTS (
       SELECT 1 FROM atom_geom ag
         JOIN membership m ON m.atom_id = ag.atom_id
                          AND m.niveau  = 'canton'
                          AND m.periode @> (SELECT min(valid_from) FROM membership
                                             WHERE niveau = 'canton')
        WHERE ag.geom && g.geom
          AND ST_Contains(ag.geom, ST_PointOnSurface(g.geom)))
 ORDER BY km2 DESC LIMIT 15;

-- ---------------------------------------------------------------------------
-- 5. Pour défaire
--
--   DELETE FROM membership m USING rattachement_arriere_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE rattachement_arriere_trace;
-- ---------------------------------------------------------------------------
-- fin du § 42
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 44 — ancien 44_absorption_ancienne.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e44
-- ============================================================================
-- communes.sql § 44 — communes absorbées puis rétablies AVANT 1943
--
--   psql -d histgis -v etape=44 -f sql/communes.sql
--
-- Le cas, et l'erreur qui a précédé
-- ---------------------------------
-- Adrien, sur la carte : « Cherré, dans la Sarthe, est absente de 1886 à 1888 ».
--
-- **Premier diagnostic, et il était faux.** La nomenclature TRF-GIS donne un
-- fichier par année ; la ligne de Cherré figure en 1885, manque en 1886 et 1887,
-- revient en 1888 à l'identique — même canton, même arrondissement, même
-- département. J'en ai conclu à une omission de la source, et écrit un fichier
-- pour refermer les trous courts bornés par la même unité. Son en-tête
-- affirmait : « aucune commune n'a jamais cessé d'exister deux ans pour renaître
-- à l'identique ».
--
-- C'était une affirmation sur le monde que rien ne fondait, et elle est fausse.
-- Adrien a produit la source : **La Ferté-Bernard absorbe Cherré et
-- Saint-Antoine-de-Rochefort en 1886 ; Cherré reprend son indépendance en
-- 1888.** (Cassini/EHESS, via l'article Wikipédia « Cherré (Sarthe) ».)
--
-- Et la nomenclature le disait déjà, dans une colonne que je n'avais pas lue :
--
--   1885  30448,72132,3,SAINT-ANTOINE-DE-ROCHEFORT,…,7210,LA FERTE-BERNARD
--                  ↑↑↑↑↑ ↑
--                  code INSEE de LA FERTÉ-BERNARD, et le drapeau `com_act` = 3
--
-- Saint-Antoine, absorbée le même jour et jamais rétablie, porte déjà le code
-- de l'absorbante. Les deux disparaissent en 1886 ; seule Cherré revient.
--
-- **La disparition n'était pas un trou dans la source : elle ÉTAIT l'événement.**
--
-- Ce que cela change, et pourquoi le fichier fautif méritait d'être jeté
-- ---------------------------------------------------------------------
-- Les valeurs qu'il aurait posées sont pourtant les bonnes : La Ferté-Bernard
-- relève du canton 7210 — dont elle est le chef-lieu — et de la même
-- circonscription que Cherré. Refermer le trou « parce que c'est la même unité
-- de part et d'autre » donne ici exactement le même résultat que recopier
-- l'absorbante.
--
-- **C'est précisément pour cela qu'il fallait le récrire.** Un résultat juste
-- tiré d'une règle fausse est le pire cas : rien ne le signale, et la règle
-- resservira ailleurs, où elle ne tombera pas juste. Une commune absorbée par
-- une voisine d'un AUTRE canton produirait le même trou, et l'ancien fichier
-- l'aurait refermé avec le mauvais canton — sans qu'aucune recette bronche.
--
-- La règle, et d'où vient la filiation
-- ------------------------------------
--   « Pendant son absorption, le territoire d'une commune reçoit le
--     rattachement de la commune qui l'absorbe. »
--
-- C'est mot pour mot la règle de `communes.sql § 41`, voie `mere`, appliquée
-- à la série ancienne au lieu de la couche moderne. Ce qui change est la
-- SOURCE de la filiation : `insee_mvt` ne commence qu'en 1943 et ne dit rien de
-- 1886. Elle est donc portée ici par une table explicite, avec sa référence.
--
-- L'ampleur : une seule commune dans toute la série
-- -------------------------------------------------
-- Le signe d'une absorption suivie d'un rétablissement est un **trou intérieur**
-- dans la chronologie d'un atome. Mesuré sur les deux couches :
--
--   couche canton : 1 690 trous — 1 de 2 ans, 1 689 de 48 ans
--   couche circo  : 1 684 trous — 1 de 2 ans, 1 683 de 48 ans
--
-- Les trous de 48 ans sont l'Alsace-Moselle de 1871 à 1919, qui doivent rester
-- ouverts. Le seul autre est Cherré. **La table ci-dessous n'a donc qu'une
-- ligne**, et c'est un fait mesuré, pas une limite de l'écriture : toute autre
-- absorption ancienne suivie d'un rétablissement se signalerait de la même
-- façon, et la requête de la section 4 la retrouvera.
--
-- Trois garde-fous
-- ----------------
--   1. La filiation vient de la table, jamais d'une déduction. Pas de ligne,
--      pas de correctif.
--   2. Les atomes-mères doivent être UNANIMES sur la fenêtre. Deux atomes
--      portent le code 72132 — La Ferté-Bernard et Saint-Antoine absorbée — et
--      seul le premier a des rattachements après 1886 ; mais si deux mères
--      donnaient deux unités, on s'abstiendrait.
--   3. Rien n'est posé sur une période déjà occupée.
--
-- Réversible : `absorption_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- 0. La filiation, portée par la source et non déduite
--
-- Table permanente : elle documente autant qu'elle sert. Toute ligne ajoutée
-- doit citer une source publiquement vérifiable — c'est la contrainte du
-- projet, et elle vaut ici plus qu'ailleurs puisque rien dans la base ne
-- permet de contrôler la filiation.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS absorption_ancienne (
    insee       char(5) NOT NULL,     -- la commune absorbée puis rétablie
    insee_mere  char(5) NOT NULL,     -- celle qui l'absorbe
    absorbee_le date    NOT NULL,
    retablie_le date    NOT NULL,
    source      text    NOT NULL,
    PRIMARY KEY (insee, absorbee_le)
);

INSERT INTO absorption_ancienne (insee, insee_mere, absorbee_le, retablie_le, source)
VALUES ('72080', '72132', DATE '1886-01-01', DATE '1888-01-01',
        'Cassini/EHESS, via fr.wikipedia.org/wiki/Cherré_(Sarthe) — '
        'La Ferté-Bernard absorbe Cherré et Saint-Antoine-de-Rochefort en 1886 ; '
        'Cherré reprend son indépendance en 1888. Corroboré par la nomenclature '
        'TRF-GIS : Saint-Antoine y porte le code INSEE 72132 dès 1885.')
ON CONFLICT (insee, absorbee_le) DO NOTHING;

\echo ''
\echo '=== 0. La filiation retenue ==='
SELECT a.insee, coalesce(nf.nom, '?') AS commune,
       a.insee_mere, coalesce(nm.nom, '?') AS mere,
       a.absorbee_le, a.retablie_le
  FROM absorption_ancienne a
  LEFT JOIN noms_geofla nf ON nf.insee = a.insee
  LEFT JOIN noms_geofla nm ON nm.insee = a.insee_mere
 ORDER BY a.absorbee_le;

-- ---------------------------------------------------------------------------
-- 1. Trace, et retrait d'un éventuel passage précédent
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS absorption_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    niveau        text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    insee         char(5) NOT NULL,
    insee_mere    char(5) NOT NULL,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM absorption_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE absorption_trace;

-- ---------------------------------------------------------------------------
-- 2. Ce que l'absorbante portait pendant l'absorption
--
-- Garde-fou 2 : on ne retient une (fenêtre, niveau) que si TOUTES les mères
-- s'accordent. `count(DISTINCT unit_id) = 1` — la même clause que `40`.
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS abs_periode;
CREATE TEMP TABLE abs_periode AS
WITH brut AS (
    SELECT af.atom_id, mm.unit_id, mm.niveau,
           lower(mm.periode * daterange(c.absorbee_le, c.retablie_le, '[)')) AS valid_from,
           upper(mm.periode * daterange(c.absorbee_le, c.retablie_le, '[)')) AS valid_to,
           c.insee, c.insee_mere
      FROM absorption_ancienne c
      JOIN atom af ON af.insee_geofla = c.insee      AND NOT af.fraction
      JOIN atom am ON am.insee_geofla = c.insee_mere AND NOT am.fraction
      JOIN membership mm ON mm.atom_id = am.atom_id
                        AND mm.periode && daterange(c.absorbee_le, c.retablie_le, '[)')
     WHERE NOT isempty(mm.periode * daterange(c.absorbee_le, c.retablie_le, '[)'))
)
SELECT atom_id, min(unit_id) AS unit_id, niveau, valid_from, valid_to,
       insee, insee_mere
  FROM brut
 GROUP BY atom_id, niveau, valid_from, valid_to, insee, insee_mere
HAVING count(DISTINCT unit_id) = 1;

-- Garde-fou 3 : rien sur une période déjà occupée.
DELETE FROM abs_periode p
 WHERE EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                  AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

\echo ''
\echo '=== 1. Ce qui va être posé ==='
SELECT p.niveau, p.unit_id, coalesce(u.nom, '?') AS unite,
       p.valid_from, p.valid_to, p.insee, p.insee_mere
  FROM abs_periode p
  LEFT JOIN unit u ON u.unit_id = p.unit_id AND u.niveau = p.niveau
 ORDER BY p.insee, p.niveau, p.valid_from;

-- ---------------------------------------------------------------------------
-- 3. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM abs_periode
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO absorption_trace (membership_id, atom_id, unit_id, niveau,
                              valid_from, valid_to, insee, insee_mere)
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau,
       i.valid_from, i.valid_to, p.insee, p.insee_mere
  FROM ins i
  JOIN abs_periode p ON p.atom_id = i.atom_id AND p.niveau = i.niveau
                    AND p.valid_from = i.valid_from;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Cherré, le cas qui a révélé le défaut ==='
SELECT m.niveau, m.unit_id, coalesce(u.nom, '?') AS unite,
       m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 44' END AS origine
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN absorption_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '72080' AND m.valid_from < DATE '1941-01-01'
 ORDER BY m.niveau, m.valid_from;
-- Attendu : canton de La Ferté-Bernard continu de 1870 à 1941, et la chaîne des
-- circonscriptions sans trou entre 1885 et 1889.
--
-- Note, et elle est importante : les unités posées ici sont les MÊMES que
-- celles qui bordent le trou, parce que La Ferté-Bernard est le chef-lieu du
-- canton de Cherré. **Cette coïncidence ne valide pas la règle** — elle rendait
-- au contraire l'erreur précédente indétectable. Voir l'en-tête.

\echo ''
\echo '=== 3. Saint-Antoine-de-Rochefort, absorbée sans retour ==='
\echo '    Contrôle par le témoin : elle ne doit RIEN recevoir. Son atome'
\echo '    s''arrête en 1886, et son territoire est porté depuis par celui de'
\echo '    La Ferté-Bernard, dont elle partage le code INSEE 72132.'
SELECT a.atom_id, a.insee_geofla, m.niveau, m.unit_id,
       m.valid_from, m.valid_to
  FROM atom a
  LEFT JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
 WHERE a.insee_geofla = '72132'
 ORDER BY a.atom_id, m.valid_from;

\echo ''
\echo '=== 4. Trous intérieurs restants — la table est-elle complète ? ==='
WITH suite AS (
    SELECT m.atom_id, m.niveau, m.unit_id, m.valid_to,
           lead(m.valid_from) OVER (PARTITION BY m.atom_id, m.niveau
                                    ORDER BY m.valid_from) AS suivant
      FROM membership m
)
SELECT extract(year FROM suivant)::int - extract(year FROM valid_to)::int AS annees,
       count(*) AS trous, count(DISTINCT atom_id) AS atomes
  FROM suite WHERE suivant IS NOT NULL AND suivant > valid_to
 GROUP BY 1 ORDER BY 1;
-- Attendu : plus aucun trou court, et 48 ans pour l'Alsace-Moselle.
--
-- **C'est la requête à relancer pour trouver d'autres absorptions anciennes.**
-- Tout trou intérieur de quelques années signale une commune absorbée puis
-- rétablie. Il ne faut PAS le refermer d'office : il faut chercher l'acte,
-- nommer l'absorbante, et ajouter une ligne à `absorption_ancienne`.

\echo ''
\echo '=== 5. Aucun chevauchement ==='
SELECT count(*) AS chevauchements
  FROM membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

-- ---------------------------------------------------------------------------
-- 5. Pour défaire
--
--   DELETE FROM membership m USING absorption_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE absorption_trace;
-- ---------------------------------------------------------------------------
-- fin du § 44
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 46 — ancien 46_creation_serie.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e46
-- ============================================================================
-- communes.sql § 46 — les communes nées PENDANT la série que `11` ne peut
--                          pas prolonger, rattachées par la filiation HAC
--
--   python3 extraction/hac/hac_filiation.py
--   psql -d histgis -v etape=46 -f sql/communes.sql      # depuis la RACINE
--
-- Le trou, et pourquoi il résiste à tout le reste
-- -----------------------------------------------
-- Après `11` et `15`, il reste **205 km² non couverts en 1870**, sur 39
-- communes (`10_couverture.sql`). Elles ont toutes un atome ; ce qui leur
-- manque est un rattachement à cette date. Deux familles, mesurées :
--
-- **A. Alsace-Moselle — une trentaine.** Philippsbourg, Amnéville, Mittlach,
-- Halstroff, Veckring, Ritzing, Mexy, Piennes… Leur atome commence au
-- **1ᵉʳ janvier 1919** : TRF-GIS ne couvre pas la Moselle annexée, et ces
-- communes sont nées SOUS administration allemande — Philippsbourg en 1874,
-- Amnéville en 1894, Mittlach en 1908. `11` refuse de remonter avant 1919, et
-- il a raison : son garde-fou 4 interdit de franchir l'interruption de 1871,
-- parce que les codes de canton sont réutilisés de part et d'autre.
--
-- Mais leur territoire était **français en 1870-1871**, et il appartenait à
-- leur mère : Baerenthal, Gandrange, Metzeral. Il y a donc une année à combler,
-- celle d'avant l'annexion, et une seule.
--
-- **B. Les autres — Plan-de-Cuques, et quelques communes de la Seine.**
-- Plan-de-Cuques commence en 1937 dans le canton 1324, qui n'existe pas en
-- 1870 : `11` n'a donc rien pu prolonger, faute de canton d'accueil vivant.
-- Son territoire relevait d'Allauch.
--
-- Pourquoi HAC répond ICI à la bonne question
-- -------------------------------------------
-- Un essai du 20 août 2026 avait remplacé le pari de `11` par la filiation
-- HAC, et **le contrôle Gay l'a rejeté** : 11 paris perdus contre 4. La cause
-- est que HAC ne nomme qu'une mère quand il y en a plusieurs, et surtout que la
-- question de `11` porte sur le CANTON D'ATTRIBUTION à la création, que la
-- filiation ne donne pas. Voir l'en-tête de `socle.sql § 11`.
--
-- **Ici la situation est inverse.** Ces communes n'ont aucun rattachement à
-- prolonger : il n'existe pas de réponse concurrente, meilleure ou pire. La
-- seule question possible est « à qui ce territoire appartenait-il ? », et
-- c'est exactement ce que HAC énonce. Une source ne vaut pas par son prestige
-- mais par l'adéquation de sa réponse à la question posée.
--
-- Contrôlé sur pièce : Wikipédia, pour Plan-de-Cuques, écrit « la commune fut
-- fondée en 1937, date à laquelle elle s'est dissociée de la commune
-- d'Allauch », et son blason porte le millésime 1937 avec les armes d'Allauch.
-- Voie publique, vérifiable, CC BY-SA, indépendante de HAC.
--
-- La règle
-- --------
--   « Une commune née pendant la série, dont l'atome n'a aucun rattachement au
--     début de celle-ci, reçoit la chronologie de la mère que HAC nomme, du
--     début de la série jusqu'à sa création — ou jusqu'à son premier
--     rattachement propre si celui-ci vient plus tôt. »
--
-- Cinq garde-fous
-- ---------------
--   1. La filiation vient de HAC, résolue de façon UNIQUE (`voie = 'unique'`).
--      Une mère homonyme ou introuvable écarte le cas.
--   2. La mère est retrouvée par son `cassini`, jamais par son nom : c'est la
--      clé que `hac_filiation.py` a déjà résolue, et la seule sûre.
--   3. Les atomes-mères doivent être UNANIMES sur la période. Sinon on
--      s'abstient — on ne tranche pas entre deux cantons.
--   4. Rien n'est posé sur une période déjà occupée.
--   5. Le polygone doit être ORPHELIN à cette date : si un autre atome le
--      porte déjà et se trouve rattaché, il n'y a pas de trou, et le combler
--      compterait le territoire deux fois. C'est la leçon du garde-fou 6 de
--      `communes.sql § 41`.
--
-- Réversible : `creation_serie_trace`, section 5.
-- Rejouable : retire son propre passage avant de recommencer.
-- Prérequis : `11` et `15` joués, `extraction/hac/hac_filiation.csv` engendré.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?hac}
\else
  \set hac 'extraction/hac/hac_filiation.csv'
\endif

-- ---------------------------------------------------------------------------
-- 0. La filiation, et la trace
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS hac_filiation;
CREATE TABLE hac_filiation (
    cassini_fille text, nom_fille text, dep text, annee int,
    nom_mere_hac text, cassini_mere text, voie text
);
\set cmd '\\copy hac_filiation FROM ' :'hac' ' WITH (FORMAT csv, HEADER true)'
:cmd
CREATE INDEX hac_filiation_idx ON hac_filiation (cassini_fille);

CREATE TABLE IF NOT EXISTS creation_serie_trace (
    membership_id bigint PRIMARY KEY,
    atom_id       text NOT NULL,
    unit_id       text NOT NULL,
    niveau        text NOT NULL,
    valid_from    date NOT NULL,
    valid_to      date NOT NULL,
    cassini_fille text NOT NULL,
    cassini_mere  text NOT NULL,
    nom_mere_hac  text,
    creee_en      int,
    pose_le       timestamptz NOT NULL DEFAULT now()
);

DELETE FROM membership m
 WHERE EXISTS (SELECT 1 FROM creation_serie_trace t
                WHERE t.membership_id = m.membership_id);
TRUNCATE creation_serie_trace;

-- ---------------------------------------------------------------------------
-- 1. Les cas : un atome, aucun rattachement au début de la série, une mère
-- ---------------------------------------------------------------------------
-- `d0` au niveau CANTON, et non tous niveaux confondus — corrigé le
-- 6 septembre 2026, en même temps que `42`, qui portait le même défaut et
-- l'a fait voir en s'arrêtant.
--
-- Ce fichier sélectionne « un atome sans aucun rattachement au début de la
-- série », et compare l'année de création HAC à ce début. Depuis `54`, qui
-- fait commencer Paris en 1815, `min(valid_from)` sur tout `membership` vaut
-- **1815-01-01** : `f.annee > 1815` est vrai pour presque tout, et le
-- garde-fou 5 — « le territoire n'est rattaché par aucun atome à cette
-- date » — devient vide de sens, seuls les 48 quartiers de Vasserot ayant un
-- rattachement à cette date.
--
-- La série que ce fichier raisonne est la série CANTONALE, que rien ne
-- peuple avant 1870 : `54`, `55`, `56`, `57`, `90` et `91` ne posent que du
-- `circo`. L'assertion ci-dessous arrête le fichier si cela cesse d'être
-- vrai, plutôt que de le laisser se dégrader sans le dire.
--
-- *Contrairement à `42`, ce fichier n'a pas d'alarme sur l'effectif : il
-- aurait POSÉ. C'est l'arrêt de `42`, trois marches plus haut, qui a fait
-- regarder ici.*
DO $$
DECLARE d date;
BEGIN
    SELECT min(valid_from) INTO d FROM membership WHERE niveau = 'canton';
    IF d IS NULL THEN
        RAISE EXCEPTION 'Aucun rattachement cantonal : la base n''est pas chargée.';
    END IF;
    IF d <> DATE '1870-01-01' THEN
        RAISE EXCEPTION E'La serie cantonale commence en %, et non 1870-01-01.\n'
            '  Ce fichier compare l''annee de creation HAC au debut de la serie\n'
            '  et teste qu''aucun atome ne portait le territoire a cette date.\n'
            '  Si le canton remonte plus haut, les deux tests changent de sens.', d;
    END IF;
END $$;

DROP TABLE IF EXISTS cs_cas;
CREATE TEMP TABLE cs_cas AS
WITH debut AS (SELECT min(valid_from) AS d0 FROM membership
                WHERE niveau = 'canton')
SELECT a.atom_id, a.cassini, a.insee_geofla, d.d0 AS depuis,
       f.cassini_mere, f.nom_mere_hac, f.annee AS creee_en,
       -- la fenêtre s'arrête à la création, ou au premier rattachement propre
       -- si celui-ci vient plus tôt : on ne recouvre jamais ce qui existe.
       least(make_date(f.annee, 1, 1),
             coalesce((SELECT min(m.valid_from) FROM membership m
                        WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'),
                      make_date(f.annee, 1, 1))) AS jusqu_a
  FROM atom a
  CROSS JOIN debut d
  JOIN hac_filiation f ON f.cassini_fille = a.cassini AND f.voie = 'unique'
 WHERE NOT a.fraction
   AND a.insee_geofla IS NOT NULL
   AND f.annee > extract(year FROM d.d0)::int
   -- garde-fou 5 : le TERRITOIRE ne doit être rattaché par AUCUN atome au
   -- début de la série. On interroge le polygone, pas l'atome.
   AND NOT EXISTS (
       SELECT 1 FROM atom_geom ag
         JOIN membership m ON m.atom_id = ag.atom_id AND m.niveau = 'canton'
                          AND m.periode @> d.d0
        JOIN atom_geom ai ON ai.atom_id = a.atom_id
       WHERE ag.geom && ai.geom
         AND ST_Contains(ag.geom, ST_PointOnSurface(ai.geom)));

DELETE FROM cs_cas WHERE jusqu_a <= depuis;

\echo ''
\echo '=== 1. Les cas retenus ==='
SELECT c.insee_geofla, c.cassini, c.nom_mere_hac, c.cassini_mere,
       c.creee_en, c.depuis, c.jusqu_a
  FROM cs_cas c ORDER BY c.insee_geofla;
-- Attendu : une trentaine de communes d'Alsace-Moselle, dont la fenêtre se
-- ferme en 1871 (leur atome commence en 1919, donc `jusqu_a` vaut 1919 pour
-- les créations postérieures — l'intersection avec la mère fera le reste),
-- plus Plan-de-Cuques et quelques communes de la Seine.

-- ---------------------------------------------------------------------------
-- 2. Ce que la mère portait, découpé à la fenêtre
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS cs_periode;
CREATE TEMP TABLE cs_periode AS
WITH brut AS (
    SELECT c.atom_id, mm.unit_id, mm.niveau,
           lower(mm.periode * daterange(c.depuis, c.jusqu_a, '[)')) AS valid_from,
           upper(mm.periode * daterange(c.depuis, c.jusqu_a, '[)')) AS valid_to,
           c.cassini AS cassini_fille, c.cassini_mere, c.nom_mere_hac, c.creee_en
      FROM cs_cas c
      JOIN atom am ON am.cassini = c.cassini_mere AND NOT am.fraction
      JOIN membership mm ON mm.atom_id = am.atom_id
                        AND mm.periode && daterange(c.depuis, c.jusqu_a, '[)')
     WHERE NOT isempty(mm.periode * daterange(c.depuis, c.jusqu_a, '[)'))
)
-- garde-fou 3 : unanimité des mères
SELECT atom_id, min(unit_id) AS unit_id, niveau, valid_from, valid_to,
       cassini_fille, cassini_mere, nom_mere_hac, creee_en
  FROM brut
 GROUP BY atom_id, niveau, valid_from, valid_to,
          cassini_fille, cassini_mere, nom_mere_hac, creee_en
HAVING count(DISTINCT unit_id) = 1;

-- garde-fou 4 : rien sur une période déjà occupée
DELETE FROM cs_periode p
 WHERE EXISTS (SELECT 1 FROM membership m
                WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                  AND m.periode && daterange(p.valid_from, p.valid_to, '[)'));

\echo ''
\echo '=== 2. Ce qui va être posé ==='
SELECT niveau, count(*) AS periodes, count(DISTINCT atom_id) AS atomes,
       min(valid_from) AS depuis, max(valid_to) AS jusqu_a
  FROM cs_periode GROUP BY niveau ORDER BY niveau;

-- ---------------------------------------------------------------------------
-- 3. Pose
-- ---------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM cs_periode
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to
)
INSERT INTO creation_serie_trace (membership_id, atom_id, unit_id, niveau,
                                  valid_from, valid_to, cassini_fille,
                                  cassini_mere, nom_mere_hac, creee_en)
SELECT i.membership_id, i.atom_id, i.unit_id, i.niveau,
       i.valid_from, i.valid_to, p.cassini_fille, p.cassini_mere,
       p.nom_mere_hac, p.creee_en
  FROM ins i
  JOIN cs_periode p ON p.atom_id = i.atom_id AND p.niveau = i.niveau
                   AND p.valid_from = i.valid_from;

ANALYZE membership;

-- ---------------------------------------------------------------------------
-- 4. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Posé, par commune ==='
SELECT a.insee_geofla, t.nom_mere_hac, t.creee_en,
       string_agg(DISTINCT t.niveau, ', ') AS niveaux,
       count(*) AS lignes, min(t.valid_from) AS depuis, max(t.valid_to) AS jusqu_a
  FROM creation_serie_trace t
  JOIN atom a ON a.atom_id = t.atom_id
 GROUP BY 1, 2, 3 ORDER BY 1;

\echo ''
\echo '=== 4. Plan-de-Cuques, contrôlé sur pièce ==='
\echo '    Wikipédia : « fondée en 1937, date à laquelle elle s''est dissociée'
\echo '    de la commune d''Allauch ». Elle doit donc relever du canton'
\echo '    d''Allauch de 1870 à 1937.'
SELECT m.niveau, m.unit_id, coalesce(u.nom, '?') AS unite,
       m.valid_from, m.valid_to,
       CASE WHEN t.membership_id IS NULL THEN '' ELSE 'posé par 46' END AS origine
  FROM atom a
  JOIN membership m ON m.atom_id = a.atom_id
  LEFT JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN creation_serie_trace t ON t.membership_id = m.membership_id
 WHERE a.insee_geofla = '13075' AND m.valid_from < DATE '1941-01-01'
 ORDER BY m.niveau, m.valid_from;

\echo ''
\echo '=== 5. Aucun atome dans deux unités du même niveau à la même date ==='
SELECT niveau, count(*) AS atomes_a_double
  FROM (SELECT atom_id, niveau, periode FROM membership
         GROUP BY 1, 2, 3 HAVING count(DISTINCT unit_id) > 1) x
 GROUP BY niveau;

\echo ''
\echo '=== 6. Aucun chevauchement ==='
SELECT count(*) AS chevauchements
  FROM membership a JOIN membership b
       ON a.atom_id = b.atom_id AND a.niveau = b.niveau
      AND a.membership_id < b.membership_id AND a.periode && b.periode;

-- ---------------------------------------------------------------------------
-- 5. Ce qui reste, et pour défaire
--
-- La mesure qui fait foi est extérieure :  cd sql && ./controle_gay.sh
--
-- Attendu : le territoire non couvert en 1870 BAISSE depuis 205 km², et le
-- nombre d'atomes mal placés ne monte pas. S'il monte, HAC nomme une mère dont
-- le territoire ne vient pas — comme lors de l'essai sur `11` — et il faut
-- défaire plutôt qu'expliquer :
--
--   DELETE FROM membership m USING creation_serie_trace t
--    WHERE t.membership_id = m.membership_id;
--   TRUNCATE creation_serie_trace;
-- ---------------------------------------------------------------------------
-- fin du § 46
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 50 — ancien 50_noms_perdus_trfgis.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e50
-- ============================================================================
-- communes.sql § 50 — quatre noms détruits DANS la source TRF-GIS
--
--   psql -d histgis -v etape=50 -f sql/communes.sql        -- diagnostic
--   psql -d histgis -1 -v appliquer=1 -v etape=50 -f sql/communes.sql
--
-- Le constat
-- ----------
-- La carte affiche « Orl<?><?>ans-Est » dans le Loiret. En remontant :
--
--   carte  <- export  <- base  <- build/unit_canton.csv  <- TRF-GIS
--
-- ...la corruption est présente **à chaque étage, y compris le premier**. Les
-- fichiers `sources/trfgis/cantons/Nomenclatures/COG_CANTONS_*_MAPPING.tab`
-- portent déjà les octets `EF BF BD EF BF BD` — deux caractères de
-- remplacement U+FFFD — là où il n'y avait qu'un « é ».
--
-- **Notre chaîne n'y est pour rien.** Deux U+FFFD pour une seule lettre est la
-- signature d'un fichier UTF-8 relu avec un encodage qui ne le comprend pas :
-- les deux octets de « é » (C3 A9) sont devenus deux points d'interrogation,
-- chacun irrécupérable. L'accident a eu lieu avant que la donnée nous parvienne.
--
-- Pourquoi ce n'est pas l'affaire de `communes.sql § 37`
-- ------------------------------------------------------------
-- `37` répare du Windows-1252 lu en Latin-1 : la table y est **bijective**, et
-- son en-tête le revendique — « aucune ambiguïté, aucun choix ». Ici la lettre
-- est perdue, pas déplacée. Aucune règle ne la reconstitue ; il faut la nommer.
-- Mêler les deux ôterait à `37` ce qui fait sa force.
--
-- Ce qui rend la correction sûre malgré tout
-- ------------------------------------------
-- Elle n'est pas devinée : elle est **contrainte par ce qui reste**. « Orl__ans »
-- et « Saint-__tienne » n'admettent qu'une lecture en toponymie française, et
-- le canton, le département et le millésime concordent. Ce n'est pas le même
-- régime de preuve qu'une attribution de canton — c'est de l'orthographe.
--
-- Les quatre, et rien de plus. Aucun autre nom de `build/` ne porte U+FFFD :
--
--   4221  42  Saint-Étienne-Nord-Ouest
--   4222  42  Saint-Étienne-Sud-Ouest
--   4521  45  Orléans-Est
--   4522  45  Orléans-Ouest
--
-- Sans `-v appliquer=1`, ce fichier ne fait que mesurer.
-- Réversible : `noms_perdus_trace`, section 4.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' NOMS DETRUITS DANS LA SOURCE TRF-GIS (U+FFFD)'
\echo '============================================================'

DROP TABLE IF EXISTS trfgis_nom_perdu;
CREATE TEMP TABLE trfgis_nom_perdu (unit_id text PRIMARY KEY, correct text);
INSERT INTO trfgis_nom_perdu VALUES
    ('4221', 'Saint-Étienne-Nord-Ouest'),
    ('4222', 'Saint-Étienne-Sud-Ouest'),
    ('4521', 'Orléans-Est'),
    ('4522', 'Orléans-Ouest');

\echo ''
\echo '=== 1. Etat actuel de ces quatre unites ==='
SELECT u.unit_id, u.dep, u.nom AS nom_unit,
       (SELECT count(*) FROM unit_version v
         WHERE v.unit_id = u.unit_id AND v.nom LIKE '%' || U&'\FFFD' || '%')
           AS versions_cassees,
       f.correct AS nom_attendu
  FROM trfgis_nom_perdu f
  LEFT JOIN unit u ON u.unit_id = f.unit_id AND u.niveau = 'canton'
 ORDER BY u.unit_id;

\echo ''
\echo '=== 2. Y a-t-il D''AUTRES noms porteurs de U+FFFD ? ==='
-- Si cette requete rend des lignes hors des quatre ci-dessus, la liste est
-- incomplete et il faut la completer AVANT d'appliquer — ne jamais reparer
-- une partie d'un defaut en laissant croire qu'il est traite.
-- `unit_version` ne porte PAS de colonne `niveau` : elle la tient de `unit`
-- par sa clé étrangère. La jointure se fait donc sur `unit_id` seul.
SELECT 'unit' AS table_, u.unit_id AS cle, u.niveau, u.nom
  FROM unit u WHERE u.nom LIKE '%' || U&'\FFFD' || '%'
UNION ALL
SELECT 'unit_version', v.unit_id, u.niveau, v.nom
  FROM unit_version v
  JOIN unit u ON u.unit_id = v.unit_id
 WHERE v.nom LIKE '%' || U&'\FFFD' || '%'
 ORDER BY 2, 1;

\if :{?appliquer}

DROP TABLE IF EXISTS noms_perdus_trace;
CREATE TABLE noms_perdus_trace AS
SELECT 'unit' AS table_, u.unit_id, u.niveau, u.nom AS avant, f.correct AS apres,
       now() AS pose_le
  FROM unit u JOIN trfgis_nom_perdu f ON f.unit_id = u.unit_id
 WHERE u.niveau = 'canton' AND u.nom <> f.correct
UNION ALL
SELECT 'unit_version', v.unit_id, u.niveau, v.nom, f.correct, now()
  FROM unit_version v
  JOIN unit u ON u.unit_id = v.unit_id AND u.niveau = 'canton'
  JOIN trfgis_nom_perdu f ON f.unit_id = v.unit_id
 WHERE v.nom <> f.correct;

UPDATE unit u SET nom = f.correct
  FROM trfgis_nom_perdu f
 WHERE u.unit_id = f.unit_id AND u.niveau = 'canton';

UPDATE unit_version v SET nom = f.correct
  FROM trfgis_nom_perdu f, unit u
 WHERE v.unit_id = f.unit_id
   AND u.unit_id = v.unit_id AND u.niveau = 'canton';

\echo ''
\echo '=== 3. Apres reparation ==='
SELECT u.unit_id, u.dep, u.nom FROM unit u
  JOIN trfgis_nom_perdu f ON f.unit_id = u.unit_id
 WHERE u.niveau = 'canton' ORDER BY u.unit_id;

SELECT count(*) AS lignes_modifiees FROM noms_perdus_trace;

\echo ''
\echo '=== 4. Pour tout defaire ==='
\echo '    UPDATE unit u SET nom = t.avant FROM noms_perdus_trace t'
\echo '     WHERE t.table_ = ''unit'' AND t.unit_id = u.unit_id'
\echo '       AND t.niveau = u.niveau;'
\echo '    (idem unit_version)'

\else
\echo ''
\echo '=== Tourne a blanc ==='
\echo '    Relancer avec :'
\echo '    psql -d histgis -1 -v appliquer=1 -v etape=50 -f sql/communes.sql'
\endif
-- fin du § 50
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 143 — ancien 143_menton_tende.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e143
-- ============================================================================
-- histgis — communes.sql § 143 : une commune dessinée sans l'une de ses deux
--           couches — la ville dont la mère et les fractions se partagent
--           canton et circonscription (Menton), et la commune neuve qui n'a
--           aucun rattachement avant la couche moderne (Tende, La Brigue)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=143 -f sql/communes.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=143 -f sql/communes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=143 -f sql/communes.sql
--
-- Relevé le 1er novembre 2026, à la demande d'Adrien : « Menton n'a pas de
-- circonscription et Tende pas de canton ; ils ne sont ni l'un ni l'autre
-- dans la liste ». Planche des Alpes-Maritimes, 1987-1997.
--
-- 1. MENTON : LA MÈRE TIENT UNE COUCHE, SES FRACTIONS L'AUTRE
-- ==========================================================
-- De 1986-11-24 à 1998-03-15, la commune entière (`22015`) porte le canton
-- de Menton (`95`, report 1969-1998), et ses deux fractions (`22015#0613`,
-- `22015#0652`) la circonscription 06-04@1986 (`28`, qui lit les communes
-- de 1999, où Menton est déjà coupée — décret du 21 février 1997, effet en
-- mars 1998, voir `112`). Les deux couches ne tiennent pas le même atome.
-- La page sait déplier une mère sur ses fractions (`deplieMeres()`), mais
-- seulement quand les fractions COUVRENT la mère : avant 1998 elles n'ont
-- que leur polygone de repli, 4 % de la commune. Le dépliage est refusé, la
-- commune entière se dessine avec son canton et sans circonscription, et
-- les fractions sont masquées dans la couche cantonale.
--
-- LA RÈGLE : sur la fenêtre où la mère tient la couche L1 et AUCUNE de ses
-- fractions ne la tient, les rattachements L2 des fractions reviennent à la
-- mère, à condition que les fractions soient toutes dans la même unité L2 à
-- chaque instant. C'est vrai par construction : toutes les parties de la
-- ville sont dans une seule circonscription, donc la ville aussi. Deux cas :
--   * `transfert` : la mère n'a pas L2 sur le morceau, elle le reçoit ;
--   * `doublon` : la mère a déjà L2, et la même unité ; rien à lui donner.
-- Dans les deux cas les fractions perdent L2 sur le morceau : une commune,
-- un atome par date et par couche.
-- Des fractions dans DEUX circonscriptions, quand la ville entière est dans
-- un canton : la circonscription est celle des autres communes de ce canton,
-- si elle est unique (règle de `137` § 8). Monéteau (89) : la ville est au
-- canton d'Auxerre-Nord jusqu'en 1992 ; `28`, qui lit la commune de 1999,
-- met sa fraction du canton de Seignelay dans la 2e circonscription. Les
-- autres communes d'Auxerre-Nord sont dans la 1re : Monéteau aussi.
-- Une mère qui a L2 dans une AUTRE unité que ses fractions ne reçoit rien :
-- le conflit est listé au § 1 quater.
--
-- La règle écarte d'elle-même le schéma de 1870-1940 (cantons sur les
-- fractions, circonscription sur la mère, 120 villes) : là les fractions
-- tiennent L1, et la page les déplie, puisqu'elles sont découpées.
--
-- Mesuré au 1er novembre 2026 : 6 villes —
--   Menton (06), 1986-1998 ; Aubagne (13), 1986-2004 ; Istres et
--   Martigues (13), 1986-1992 ; Monéteau (89), 1986-1992 ; Rochefort (17),
--   1815-1852 (la ville est coupée en deux cantons en 1852 ; `106` a posé
--   les circonscriptions de 1815-1852 sur les deux fractions de 1870).
-- Reste en conflit : Orléans, 1968-1973 (la mère au canton d'Orléans-Nord-
-- Ouest pendant que ses fractions sont à Orléans-Est et Orléans-Ouest :
-- un doublon dans la couche cantonale, pas un trou).
--
-- 2. TENDE ET LA BRIGUE : FRANÇAISES DEPUIS 1947, SANS RATTACHEMENT AVANT 1986
-- ===========================================================================
-- Les deux communes n'ont d'atome que moderne (`M06162`, `M06163`, posés
-- par `21` sur la trame GEOFLA) : la trame de 1870 ne les a pas, ANR non
-- plus. `24` leur donne le canton de Tende à partir de 1998-03-15, `28` la
-- 06-04@1986 à partir de 1986-11-24 ; rien avant. JOURNAL du 28 août : « le
-- canton existe et il est vide » au jalon de 1954 — exact pour le jalon,
-- faux pour la carte, qui les dessine à partir de 1986 sans canton.
-- Ce qui est posé, et d'où :
--   * 1947-09-17 : rattachement à la France (traité de Paris du 10 février
--     1947 ; `insee_mvt`, mod 20, même date pour les deux) ;
--   * canton de Breil-sur-Roya (`0604`) jusqu'au 11 septembre 1951 : le
--     canton de Tende est créé « par division de Breil » (Gaudillère,
--     annexe VII, p. 789, `cantons/chronologie_cantonale.csv`) ;
--   * canton de Tende (`0631`) du 11 septembre 1951 au 15 mars 1998, où
--     `24` prend le relais. Date du décret selon la table analytique du JO
--     de 1951 (« Erection en canton (chef-lieu Tende). — D. 11 sept. 1951,
--     p. 9502 ») ; Gaudillère écrit le 10. Un jour d'écart, sans effet sur
--     une planche annuelle ; le JO l'emporte ;
--   * liste départementale `L0601@1945` jusqu'au 1er janvier 1958 ;
--   * 4e circonscription de 1958 (`06-04@1958`) jusqu'au 24 novembre 1986 :
--     l'atlas range le canton de Tende dans la 4e (`circo/composition_1958_1986.csv`,
--     « sans unité en base » parce que le canton n'avait pas d'atome), où
--     sont aussi les trois communes de Breil.
-- LE MÊME DÉFAUT AILLEURS : PONT-DE-BUIS-LÈS-QUIMERCH (29). Cherché sur tous
-- les mouvements INSEE depuis 1943 (§ 3) : une commune d'après mouvement
-- qu'aucun atome ne porte un an après l'effet, et qu'un atome porte plus
-- tard. Hors arrondissements de Marseille et de Lyon (portés avant 1999 par
-- les fractions de la ville : voulu), il n'en sort qu'une autre. Quimerch
-- (`28470`) et Logonna-Quimerch (`19825`) s'arrêtent au 1er janvier 1965,
-- à leur fusion dans Pont-de-Buis (1er février 1965, mod 31) ; l'atome
-- `S29302` (posé par `21`) ne commence qu'en 1986 (circonscription) et
-- 1992 (canton). Vingt ans sans territoire, puis six ans sans canton.
-- Posé : canton du Faou (`2914`) du 1er janvier 1965 au 22 mars 1992,
-- 6e circonscription de 1958 (`29-06@1958`) jusqu'au 24 novembre 1986 —
-- ceux des deux communes absorbées jusqu'en 1965, et ceux de Pont-de-Buis
-- en 1986-1992 (la 6e de 1986, le canton du Faou) : même unité aux deux
-- bouts, règle de `120`. La borne du 1er janvier 1965 est celle où les
-- deux atomes absorbés s'arrêtent : pas de mois sans rien.
--
-- CE QUE CE FICHIER NE FAIT PAS. Les trous cantonaux des villes coupées
-- entre 1968 et 1998 (Brest, Aubervilliers… environ 230 communes où une
-- fraction a sa circonscription et aucun atome de la ville son canton) ne
-- sont pas du même ordre : la mère perd son canton à la division, les
-- fractions ne le reçoivent qu'au relais de `24` ou de `95`, et le tracé
-- entre les deux reste à faire (`coupes_ville.csv`, `p137_reste`). Ni les
-- lacunes de 1958-1986 que l'atlas n'a pas lues (Jura, Haute-Saône, les
-- cantons divisés de `circo/composition_1958_etat.csv`).
--
-- Réversible : `p143_trace`. Rejouable (la trace est retirée avant le
-- calcul). Après `142`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p143_trace (
    quoi text NOT NULL,              -- 'membership', 'retire'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text,
    ancien_from date, ancien_to date,
    regle text,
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
 WHERE EXISTS (SELECT 1 FROM p143_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p143_trace WHERE quoi = 'retire';
DELETE FROM p143_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- ---------------------------------------------------------------------------
-- 1. Mère et fractions
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t143_mere;
CREATE TEMP TABLE t143_mere AS
SELECT a.atom_id AS mere
  FROM atom a
 WHERE NOT a.fraction
   AND EXISTS (SELECT 1 FROM atom f WHERE f.fraction AND f.cassini = a.atom_id);

DROP TABLE IF EXISTS t143_agg;
CREATE TEMP TABLE t143_agg AS
SELECT x.mere, n.niveau,
       coalesce((SELECT range_agg(m.periode) FROM membership m
                  WHERE m.atom_id = x.mere AND m.niveau = n.niveau), '{}') AS m_mr,
       coalesce((SELECT range_agg(m.periode) FROM membership m JOIN atom f USING (atom_id)
                  WHERE f.fraction AND f.cassini = x.mere AND m.niveau = n.niveau), '{}') AS f_mr
  FROM t143_mere x CROSS JOIN (VALUES ('canton'), ('circo')) n(niveau);

-- la fenêtre : la mère tient L1, aucune fraction ne le tient
DROP TABLE IF EXISTS t143_piece;
CREATE TEMP TABLE t143_piece AS
WITH fen AS (
    SELECT a1.mere, a2.niveau AS l2, a1.m_mr - a1.f_mr AS w
      FROM t143_agg a1 JOIN t143_agg a2 ON a2.mere = a1.mere AND a2.niveau <> a1.niveau
)
SELECT fe.mere, fe.l2, m.membership_id, m.atom_id, m.unit_id,
       unnest(datemultirange(m.periode) * fe.w) AS p
  FROM fen fe
  JOIN atom f ON f.fraction AND f.cassini = fe.mere
  JOIN membership m ON m.atom_id = f.atom_id AND m.niveau = fe.l2;
DELETE FROM t143_piece WHERE isempty(p);

-- conflits : deux fractions dans deux unités, ou la mère dans une autre unité
DROP TABLE IF EXISTS t143_conflit;
CREATE TEMP TABLE t143_conflit AS
SELECT x.mere, x.l2, x.p * y.p AS p, x.unit_id AS u1, y.unit_id AS u2, 'fractions' AS quoi
  FROM t143_piece x JOIN t143_piece y
    ON y.mere = x.mere AND y.l2 = x.l2 AND y.unit_id > x.unit_id AND y.p && x.p
UNION ALL
SELECT x.mere, x.l2, x.p * m.periode, x.unit_id, m.unit_id, 'mere'
  FROM t143_piece x JOIN membership m
    ON m.atom_id = x.mere AND m.niveau = x.l2 AND m.periode && x.p AND m.unit_id <> x.unit_id;

-- Arbitrage (règle de `137` § 8) : deux fractions dans deux circonscriptions
-- alors que la ville entière est dans UN canton — la circonscription est celle
-- des autres communes de ce canton, si elle est unique. La mère la reçoit ;
-- les fractions perdent les leurs. Monéteau, 1986-1992.
DROP TABLE IF EXISTS t143_arb;
CREATE TEMP TABLE t143_arb AS
WITH c AS (
    SELECT mere, l2, unnest(range_agg(p)) AS p FROM t143_conflit
     WHERE quoi = 'fractions' AND l2 = 'circo' GROUP BY 1, 2
), w AS (
    SELECT c.mere, c.l2, mc.unit_id AS canton, c.p * mc.periode AS p
      FROM c JOIN membership mc ON mc.atom_id = c.mere AND mc.niveau = 'canton' AND mc.periode && c.p
)
SELECT w.mere, w.l2, w.canton, w.p, min(x.unit_id) AS unit_id, count(DISTINCT x.unit_id) AS n
  FROM w
  JOIN membership oc ON oc.unit_id = w.canton AND oc.niveau = 'canton' AND oc.periode && w.p
  JOIN atom b ON b.atom_id = oc.atom_id AND b.cassini <> w.mere
  JOIN membership x ON x.atom_id = oc.atom_id AND x.niveau = 'circo' AND x.periode && (w.p * oc.periode)
 WHERE NOT EXISTS (SELECT 1 FROM membership mm WHERE mm.atom_id = w.mere AND mm.niveau = 'circo'
                      AND mm.periode && w.p)
 GROUP BY 1, 2, 3, 4;
DELETE FROM t143_arb WHERE n <> 1 OR isempty(p)
   OR unit_id NOT IN (SELECT x.unit_id FROM t143_piece x WHERE x.mere = t143_arb.mere AND x.p && t143_arb.p);

DROP TABLE IF EXISTS t143_ok;
CREATE TEMP TABLE t143_ok AS
SELECT x.*, unnest(datemultirange(x.p)
                   - (coalesce((SELECT range_agg(c.p) FROM t143_conflit c WHERE c.mere = x.mere AND c.l2 = x.l2), '{}')
                      - coalesce((SELECT range_agg(r.p) FROM t143_arb r WHERE r.mere = x.mere AND r.l2 = x.l2), '{}'))) AS q
  FROM t143_piece x;
DELETE FROM t143_ok WHERE isempty(q);

-- ce que la mère n'a pas encore : transfert ; ce qu'elle a déjà : doublon
DROP TABLE IF EXISTS t143_pose_mere;
CREATE TEMP TABLE t143_pose_mere AS
WITH u0 AS (
    SELECT o.mere, o.l2, o.unit_id,
           datemultirange(o.q) - coalesce((SELECT range_agg(r.p) FROM t143_arb r
                                            WHERE r.mere = o.mere AND r.l2 = o.l2), '{}') AS mr
      FROM t143_ok o
    UNION ALL
    SELECT mere, l2, unit_id, datemultirange(p) FROM t143_arb
), u AS (
    SELECT mere, l2, unit_id, range_agg(r) AS mr
      FROM u0 CROSS JOIN LATERAL unnest(u0.mr) AS r GROUP BY 1, 2, 3
)
SELECT u.mere AS atom_id, u.l2 AS niveau, u.unit_id,
       unnest(u.mr - coalesce((SELECT range_agg(m.periode) FROM membership m
                                WHERE m.atom_id = u.mere AND m.niveau = u.l2), '{}')) AS p
  FROM u;
DELETE FROM t143_pose_mere WHERE isempty(p);

-- les rattachements des fractions, amputés des morceaux rendus à la mère
DROP TABLE IF EXISTS t143_retire;
CREATE TEMP TABLE t143_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       datemultirange(m.periode) - r.mr AS reste
  FROM membership m
  JOIN (SELECT membership_id, range_agg(q) AS mr FROM t143_ok GROUP BY 1) r USING (membership_id);

DROP TABLE IF EXISTS t143_reste;
CREATE TEMP TABLE t143_reste AS
SELECT atom_id, unit_id, niveau, unnest(reste) AS p FROM t143_retire;
DELETE FROM t143_reste WHERE isempty(p);

\echo ''
\echo '=== 1. Villes dont la mère tient une couche et les fractions l''autre (attendu : 5 villes) ==='
SELECT o.mere, a.insee_geofla, o.l2 AS couche_rendue,
       string_agg(DISTINCT o.unit_id, ' ') AS unites,
       min(lower(o.q)) AS du, max(upper(o.q)) AS au,
       string_agg(DISTINCT o.atom_id, ' ') AS fractions,
       (SELECT count(*) FROM t143_pose_mere p WHERE p.atom_id = o.mere AND p.niveau = o.l2) AS transferts
  FROM t143_ok o JOIN atom a ON a.atom_id = o.mere
 GROUP BY o.mere, a.insee_geofla, o.l2 ORDER BY 5;

\echo ''
\echo '=== 1 bis. Posé sur la mère (transfert) ==='
SELECT * FROM t143_pose_mere ORDER BY atom_id, p;

\echo ''
\echo '=== 1 ter. Conflits tranchés par le canton de la mère (attendu : Monéteau, 89263, 89-01@1986) ==='
SELECT r.mere, a.insee_geofla, r.canton, r.unit_id, r.p FROM t143_arb r JOIN atom a ON a.atom_id = r.mere;

\echo ''
\echo '=== 1 quater. Conflits non posés (attendu : Orléans, 45234, 1968-1973 : la mère est'
\echo '           à Orléans-Nord-Ouest quand ses fractions sont à Orléans-Est et Orléans-Ouest) ==='
SELECT c.mere, a.insee_geofla, c.l2, c.quoi, c.u1, c.u2, min(lower(c.p)) AS du, max(upper(c.p)) AS au
  FROM t143_conflit c JOIN atom a ON a.atom_id = c.mere
 WHERE NOT (c.l2 = 'canton' AND c.quoi = 'fractions')
   AND NOT EXISTS (SELECT 1 FROM t143_arb r WHERE r.mere = c.mere AND r.l2 = c.l2 AND r.p @> c.p)
 GROUP BY 1, 2, 3, 4, 5, 6 ORDER BY 1;
\echo '    … et le schéma de 1870-1940 (fractions dans des cantons différents, circonscription sur la mère) :'
SELECT count(DISTINCT mere) AS villes, min(lower(p)) AS du, max(upper(p)) AS au
  FROM t143_conflit WHERE l2 = 'canton' AND quoi = 'fractions';

-- ---------------------------------------------------------------------------
-- 2. Tende et La Brigue, 1947-1998
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS t143_tende;
CREATE TEMP TABLE t143_tende (atom_id text, niveau text, unit_id text, valid_from date, valid_to date);
INSERT INTO t143_tende
SELECT a, n, u, f::date, t::date
  FROM (VALUES ('M06162'), ('M06163')) x(a)
 CROSS JOIN (VALUES
    ('canton', '0604',       '1947-09-17', '1951-09-11'),
    ('canton', '0631',       '1951-09-11', '1998-03-15'),
    ('circo',  'L0601@1945', '1947-09-17', '1958-01-01'),
    ('circo',  '06-04@1958', '1958-01-01', '1986-11-24')) y(n, u, f, t);
INSERT INTO t143_tende VALUES
    ('S29302', 'canton', '2914',       '1965-01-01', '1992-03-22'),
    ('S29302', 'circo',  '29-06@1958', '1965-01-01', '1986-11-24');

\echo ''
\echo '=== 2. Tende, La Brigue, Pont-de-Buis : ce qui sera posé ==='
SELECT * FROM t143_tende ORDER BY atom_id, niveau, valid_from;

\echo ''
\echo '=== 2 bis. Contrôles : Breil-sur-Roya en 1950 et dans la 4e en 1960 ; vie des unités ==='
SELECT 'canton 0604 au 1950-06-01' AS quoi, count(*) AS atomes FROM membership
 WHERE unit_id = '0604' AND periode @> DATE '1950-06-01'
UNION ALL
SELECT 'Breil (0604) dans 06-04@1958 au 1960-06-01', count(*) FROM membership c
  JOIN membership x ON x.atom_id = c.atom_id AND x.niveau = 'circo' AND x.unit_id = '06-04@1958'
                   AND x.periode @> DATE '1960-06-01'
 WHERE c.unit_id = '0604' AND c.periode @> DATE '1960-06-01'
UNION ALL
SELECT 'L0601@1945 au 1950-06-01', count(*) FROM membership
 WHERE unit_id = 'L0601@1945' AND periode @> DATE '1950-06-01'
UNION ALL
SELECT 'Quimerch, Logonna-Quimerch : 2914 et 29-06@1958 jusqu''au 1965-01-01', count(*) FROM membership
 WHERE atom_id IN ('28470', '19825') AND unit_id IN ('2914', '29-06@1958') AND valid_to = '1965-01-01'
UNION ALL
SELECT 'canton 2914 au 1975-06-01', count(*) FROM membership
 WHERE unit_id = '2914' AND periode @> DATE '1975-06-01';

\if :{?appliquer}
DO $$
DECLARE n bigint; ex text;
BEGIN
    SELECT count(*), min(t.atom_id) INTO n, ex FROM t143_tende t
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = t.niveau
                      AND m.periode && daterange(t.valid_from, t.valid_to));
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : Tende/La Brigue déjà rattachées sur % période(s) (p. ex. %).', n, ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t143_pose_mere p
     WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                      AND m.periode && p.p);
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % période(s) de mère déjà occupée(s) (p. ex. %).', n, ex; END IF;
END $$;

INSERT INTO p143_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to, regle)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to, 'fraction_vers_mere'
  FROM t143_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t143_retire);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, lower(p), upper(p) FROM t143_reste
  RETURNING membership_id)
INSERT INTO p143_trace (quoi, cle, regle) SELECT 'membership', membership_id::text, 'fraction_reste' FROM ins;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, lower(p), upper(p) FROM t143_pose_mere
  RETURNING membership_id)
INSERT INTO p143_trace (quoi, cle, regle) SELECT 'membership', membership_id::text, 'mere_transfert' FROM ins;

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t143_tende
  RETURNING membership_id)
INSERT INTO p143_trace (quoi, cle, regle) SELECT 'membership', membership_id::text, 'tende_1947' FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, regle, count(*) FROM p143_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

-- ---------------------------------------------------------------------------
-- 3. Contrôles
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Communes nées après 1943 sans rattachement à leur création (attendu après pose : arrondissements'
\echo '        de Marseille et de Lyon, et Pont-de-Buis 1949-1965, porté par Quimerch et Saint-Ségal) ==='
WITH prem AS (
    SELECT a.atom_id, a.insee_geofla, min(m.valid_from) AS d0
      FROM atom a JOIN membership m USING (atom_id) WHERE NOT a.fraction GROUP BY 1, 2
), cre AS (
    SELECT com_ap, min(date_eff) AS d FROM insee_mvt WHERE mod IN ('20', '21', '30') GROUP BY 1
)
SELECT p.atom_id, p.insee_geofla, cre.d AS creation, p.d0 AS premier_rattachement
  FROM prem p JOIN cre ON cre.com_ap = p.insee_geofla
 WHERE cre.d > '1943-01-01' AND p.d0 > cre.d + 400
   AND NOT EXISTS (SELECT 1 FROM atom b JOIN membership m USING (atom_id)
                    WHERE b.insee_geofla = p.insee_geofla AND b.atom_id <> p.atom_id
                      AND m.periode @> (cre.d + 30))
 ORDER BY 3, 1;

\echo ''
\echo '=== 3 bis. Menton, Tende, La Brigue au 1990-06-01 ==='
SELECT a.atom_id, m.niveau, m.unit_id, m.valid_from, m.valid_to
  FROM atom a JOIN membership m USING (atom_id)
 WHERE a.atom_id IN ('22015', '22015#0613', '22015#0652', 'M06162', 'M06163')
   AND m.periode @> DATE '1990-06-01'
 ORDER BY 1, 2;
\endif
-- fin du § 143
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 173 — ancien 173_doublons_atome_entier.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e173
-- ============================================================================
-- histgis — communes.sql § 173 : l'atome entier d'une ville retiré
--           là où ses fractions sont déjà rattachées, au même niveau
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=173 -f sql/communes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=173 -f sql/communes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=173 -f sql/communes.sql
--
-- Trouvé le 7 décembre 2026 par `sql/diag/diag_series_closes.sql` § 3. Le
-- défaut que `144` (Cahors, Orléans…) et `167` (Dunkerque, Sens) ont retiré
-- ville par ville est général : 68 atomes au niveau canton, 96 au niveau
-- circo, sont rattachés EN ENTIER pendant que leurs fractions le sont aussi.
-- La plupart viennent des jalons de 1954 et 1968 (`c54`, `c68`), qui posent la
-- commune entière, et des circonscriptions de 1958 posées commune par commune
-- avant que les fractions ne reçoivent la leur. Une ville est alors comptée
-- deux fois, et la carte la tire tantôt entière, tantôt coupée.
--
-- LA RÈGLE. Pour chaque appartenance d'un atome entier, on retire les jours où
-- AU MOINS DEUX de ses fractions sont rattachées au même niveau (la ville est
-- coupée et ses morceaux sont posés). Le reste de la période est gardé : avant
-- et après les fractions, l'atome entier porte la ville. Là où une SEULE
-- fraction est posée, rien n'est retiré (la ville n'est pas couverte : retirer
-- l'atome entier y ouvrirait un trou) ; ces cas restent dans le diagnostic.
-- On ne regarde PAS l'unité : que l'atome entier soit au même canton que l'une
-- de ses fractions ou à un autre, il double la ville.
--
-- SEULES COMPTENT LES FRACTIONS QUI ONT UNE ANCRE de coupe
-- (`coupe_ville_ancre`), c'est-à-dire un morceau dessiné d'une ville
-- découpée. La première version à blanc comptait toutes les fractions, et
-- retirait la commune entière de petites communes rurales (Aurimont,
-- Bénouville, Bouligneux…) au profit de « fractions » de 1968-1973 que `c68` a
-- créées sur des lignes du recensement mal rangées (Aurimont : une ligne
-- « Canton Nord » sous son code). Ces fausses fractions sont un autre défaut,
-- listé au § 4 de `sql/diag/diag_series_closes.sql`.
--
-- Réversible : `p173_trace`. Rejouable. Après `172`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p173_trace (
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
DELETE FROM membership m USING p173_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p173_trace WHERE quoi = 'ancien';
TRUNCATE p173_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p173_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- les fractions, indexées par leur atome mère
DROP TABLE IF EXISTS t173_fr;
CREATE TEMP TABLE t173_fr AS
SELECT split_part(m.atom_id, '#', 1) AS mere, m.atom_id, m.niveau, m.periode
FROM   membership m
WHERE  m.atom_id LIKE '%#%'
  AND  EXISTS (SELECT 1 FROM coupe_ville_ancre k WHERE k.atom_id = m.atom_id);
CREATE INDEX ON t173_fr (mere, niveau);
ANALYZE t173_fr;

-- les jours où au moins deux fractions d'une mère sont posées, par niveau
DROP TABLE IF EXISTS t173_couvert;
CREATE TEMP TABLE t173_couvert AS
SELECT a.mere, a.niveau, range_agg(a.periode * b.periode) AS mr
FROM   t173_fr a JOIN t173_fr b
       ON b.mere = a.mere AND b.niveau = a.niveau AND b.atom_id > a.atom_id AND b.periode && a.periode
GROUP  BY 1, 2;

-- les appartenances d'atome entier touchées, et ce qui en reste
DROP TABLE IF EXISTS t173_retire;
CREATE TEMP TABLE t173_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       datemultirange(m.periode) - c.mr AS reste
FROM   membership m
JOIN   t173_couvert c ON c.mere = m.atom_id AND c.niveau = m.niveau AND c.mr && m.periode
WHERE  m.atom_id NOT LIKE '%#%';

DROP TABLE IF EXISTS t173_pose;
CREATE TEMP TABLE t173_pose AS
SELECT r.atom_id, r.unit_id, r.niveau, lower(p) AS du, upper(p) AS au
FROM   t173_retire r, unnest(r.reste) p;

DO $$
DECLARE n int;
BEGIN
    SELECT count(*) INTO n FROM t173_pose WHERE du >= au OR du IS NULL OR au IS NULL;
    IF n > 0 THEN RAISE EXCEPTION 'REFUS : % morceau(x) vide(s) ou ouvert(s)', n; END IF;
END $$;

\echo '=== Ce qui sera fait, par niveau'
SELECT r.niveau, count(DISTINCT r.atom_id) AS atomes, count(*) AS retirees,
       (SELECT count(*) FROM t173_pose p WHERE p.niveau = r.niveau) AS morceaux_gardes,
       round(sum((r.valid_to - r.valid_from)
                 - coalesce((SELECT sum(p.au - p.du) FROM t173_pose p
                              WHERE p.atom_id = r.atom_id AND p.niveau = r.niveau
                                AND p.unit_id = r.unit_id AND p.du >= r.valid_from AND p.au <= r.valid_to), 0))
             / 365.25) AS atome_annees_retirees
FROM   t173_retire r GROUP BY 1 ORDER BY 1;

\echo '=== Détail'
SELECT r.atom_id, n.nom, r.niveau, r.unit_id, r.valid_from, r.valid_to, r.reste
FROM   t173_retire r JOIN atom a USING (atom_id) LEFT JOIN noms_geofla n ON n.insee = a.insee_geofla
ORDER  BY 2, 3, 5;

\if :{?appliquer}
INSERT INTO p173_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t173_retire;
DELETE FROM membership m USING t173_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t173_pose
    RETURNING membership_id)
INSERT INTO p173_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p173_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : atome entier et deux fractions ou plus en même temps (attendu : aucune ligne)'
SELECT m.atom_id, m.niveau, m.unit_id, m.periode
FROM   membership m
JOIN   t173_couvert c ON c.mere = m.atom_id AND c.niveau = m.niveau AND c.mr && m.periode
WHERE  m.atom_id NOT LIKE '%#%';

\endif
-- fin du § 173
\endif
