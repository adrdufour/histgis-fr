-- ============================================================================
-- histgis — marseille.sql : Marseille (et Aix) : cantons et circonscriptions de 1831 à 2013
--
-- 13 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=32 -f sql/marseille.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 32   donner aux cantons de Marseille
--          (ancien 32_marseille_geom.sql)
--   § 186  la circonscription des six
--          (ancien 186_marseille_circo_1831_1870.sql)
--   § 189  les huit circonscriptions de
--          (ancien 189_marseille_circo_1958_1986.sql)
--   § 190  les huit circonscriptions de
--          (ancien 190_marseille_circo_1986_2012.sql)
--   § 191  les sept circonscriptions de
--          (ancien 191_marseille_circo_2012.sql)
--   § 193  Aix-en-Provence partagée entre les 11e
--          (ancien 193_aix_circo_2012.sql)
--   § 194  les vingt cantons de Marseille
--          (ancien 194_marseille_cantons_1973.sql)
--   § 195  les vingt-deux cantons de
--          (ancien 195_marseille_cantons_1982.sql)
--   § 196  les vingt-cinq cantons de
--          (ancien 196_marseille_cantons_2004.sql)
--   § 199  les quatre circonscriptions
--          (ancien 199_marseille_circo_1876_1885.sql)
--   § 200  les cinq circonscriptions
--          (ancien 200_marseille_circo_1889_1902.sql)
--   § 201  les six circonscriptions
--          (ancien 201_marseille_circo_1902_1919.sql)
--   § 202  les huit circonscriptions
--          (ancien 202_marseille_circo_1928_1940.sql)
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'marseille.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (32, 186, 189, 190, 191, 193, 194, 195, 196, 199, 200, 201, 202).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '32' AS _e32,
       :'etape' = '186' AS _e186,
       :'etape' = '189' AS _e189,
       :'etape' = '190' AS _e190,
       :'etape' = '191' AS _e191,
       :'etape' = '193' AS _e193,
       :'etape' = '194' AS _e194,
       :'etape' = '195' AS _e195,
       :'etape' = '196' AS _e196,
       :'etape' = '199' AS _e199,
       :'etape' = '200' AS _e200,
       :'etape' = '201' AS _e201,
       :'etape' = '202' AS _e202,
       :'etape' IN ('32', '186', '189', '190', '191', '193', '194', '195', '196', '199', '200', '201', '202') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans marseille.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 32 — ancien 32_marseille_geom.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e32
-- ============================================================================
-- histgis — marseille.sql § 32 : donner aux cantons de Marseille
--                                   leur vraie géométrie (1870-1940)
--
--   ogr2ogr -f PostgreSQL PG:dbname=histgis docs/gaudillere/marseille_cantons.gpkg \
--           -nln histgis.gaud_lignes      -nlt LINESTRING   lignes
--   ogr2ogr -f PostgreSQL PG:dbname=histgis docs/gaudillere/marseille_cantons.gpkg \
--           -nln histgis.gaud_etiquettes  -nlt POINT        etiquettes
--   psql -d histgis -1 -v etape=32 -f marseille.sql
--
-- Le problème
-- -----------
-- Les douze atomes-fractions `21387#1313` … `21387#1324` portent TOUS le même
-- polygone : la ville entière, 235,22 km². Le territoire est donc compté
-- autant de fois qu'il y a de cantons — 1 176 km² en trop en 1870, 2 587 en
-- 1940. Marseille est le premier poste du double comptage de `12`.
--
-- Pourquoi il n'y a pas besoin d'un atome par période
-- ---------------------------------------------------
-- Les cantons marseillais changent d'emprise deux fois : lois du 13 juillet
-- 1886 et du 19 juin 1901, que la base date au 1er janvier de leur année.
-- `atom_geom` n'a pas de dimension temporelle : on pourrait croire qu'il faut
-- un atome par canton ET par configuration.
--
-- C'est inutile, parce que l'architecture découple déjà géométrie et
-- attribution. Les divisions de 1886 et 1901 étant CUMULATIVES — elles
-- ajoutent des lignes sans en effacer —, leur superposition est la division la
-- plus fine, celle de 1901 : douze cellules. Chaque cellule a une géométrie
-- fixe pour toute la série, et un rattachement qui change en 1886 et en 1901.
-- C'est exactement ce que `membership` sait porter.
--
-- Les douze cellules sont donc les douze atomes existants. Ce qui change :
--   - leur géométrie, qui cesse d'être la ville entière ;
--   - leurs rattachements de 1870-1886 et 1886-1901, qui doivent être
--     RECALCULÉS. La cellule qui est le 1er canton en 1901 relevait d'un autre
--     canton en 1870, et la base dit aujourd'hui le contraire.
--
-- Ce dernier point réécrit des rattachements venus de TRF-GIS. C'est assumé :
-- ils sont un artefact de l'incapacité de la source à représenter des
-- fractions géométriquement, pas une information sur le terrain. Tout est
-- tracé dans `marseille_trace` et réversible.
--
-- Si la cumulativité ne tient pas — une ligne de 1901 qui ignore une ligne de
-- 1870 —, le découpage produit simplement plus de douze cellules et le § 3
-- l'arrête. La méthode reste juste, il faut alors créer les atomes manquants.
--
-- Prérequis : base chargée 1870-1940, couches `gaud_lignes` et
--             `gaud_etiquettes` importées (EPSG:2154).
-- ÉCRIT. À lancer avec `psql -1`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set commune   '21387'
\set d1870     '1870-01-01'
\set d1886     '1886-01-01'
\set d1901     '1901-01-01'
\set d1941     '1941-01-01'

\echo ''
\echo '============================================================'
\echo ' MARSEILLE — géométries cantonales 1870-1940'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Préflight : les couches livrées sont-elles exploitables ?
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 0. Préflight ==='

DO $$
DECLARE n int; s int;
BEGIN
  IF to_regclass('histgis.gaud_lignes') IS NULL
     OR to_regclass('histgis.gaud_etiquettes') IS NULL THEN
    RAISE EXCEPTION 'Couches absentes. Importer le GeoPackage avec ogr2ogr (voir en-tête).';
  END IF;

  SELECT count(*) INTO n FROM gaud_lignes;
  IF n = 0 THEN RAISE EXCEPTION 'gaud_lignes est vide.'; END IF;

  SELECT count(*) INTO n FROM gaud_etiquettes;
  IF n <> 12 THEN
    RAISE EXCEPTION 'gaud_etiquettes : % points, 12 attendus (un par cellule de 1901).', n;
  END IF;

  SELECT DISTINCT ST_SRID(geom) INTO s FROM gaud_lignes;
  IF s <> 2154 THEN RAISE EXCEPTION 'gaud_lignes en SRID %, 2154 attendu.', s; END IF;

  SELECT DISTINCT ST_SRID(geom) INTO s FROM gaud_etiquettes;
  IF s <> 2154 THEN RAISE EXCEPTION 'gaud_etiquettes en SRID %, 2154 attendu.', s; END IF;

  -- les trois colonnes d'étiquetage doivent être remplies partout
  SELECT count(*) INTO n FROM gaud_etiquettes
   WHERE u1870 IS NULL OR u1886 IS NULL OR u1901 IS NULL;
  IF n > 0 THEN
    RAISE EXCEPTION '% étiquettes incomplètes : chaque cellule relève d''un canton dans CHACUNE des trois configurations.', n;
  END IF;
END $$;

\echo '    couches présentes, 12 étiquettes complètes, EPSG:2154.'

-- ---------------------------------------------------------------------------
-- 1. Découper la commune par les lignes
-- ---------------------------------------------------------------------------
-- On ne dessine pas les cantons, on découpe la commune. Le contour extérieur
-- reste celui de GEOFLA, exact ; seules les lignes internes portent
-- l'imprécision de l'atlas. Et l'union des cellules vaut la commune par
-- construction : ni écharde, ni trou, rien à nettoyer.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 1. Découpage ==='

DROP TABLE IF EXISTS mars_cellule;
CREATE TABLE mars_cellule AS
WITH ville AS (
    SELECT geom FROM atom_geom WHERE atom_id = :'commune'
), blades AS (
    SELECT ST_Boundary(geom) AS g FROM ville
    UNION ALL
    SELECT ST_Collect(geom) FROM gaud_lignes
), morceaux AS (
    SELECT (ST_Dump(ST_Polygonize(ST_Node(ST_Collect(g))))).geom AS geom
    FROM   blades
)
SELECT row_number() OVER (ORDER BY ST_Area(m.geom) DESC) AS cellule_id,
       ST_Multi(ST_CollectionExtract(
           ST_Intersection(m.geom, v.geom), 3)) AS geom
FROM   morceaux m CROSS JOIN ville v
-- les lignes débordent volontairement du contour : on ne garde que l'intérieur
WHERE  ST_Contains(v.geom, ST_PointOnSurface(m.geom));

CREATE INDEX mars_cellule_gix ON mars_cellule USING gist (geom);

SELECT count(*) AS cellules,
       round((sum(ST_Area(geom)) / 1e6)::numeric, 2) AS km2_total,
       round((min(ST_Area(geom)) / 1e6)::numeric, 3) AS km2_min,
       round((max(ST_Area(geom)) / 1e6)::numeric, 2) AS km2_max
FROM   mars_cellule;

-- ---------------------------------------------------------------------------
-- 2. Attribuer chaque cellule à ses trois cantons
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 2. Étiquetage ==='

DROP TABLE IF EXISTS mars_rat;
CREATE TABLE mars_rat AS
SELECT c.cellule_id, c.geom,
       e.u1870, e.u1886, e.u1901,
       :'commune' || '#' || e.u1901 AS atom_id
FROM   mars_cellule c
JOIN   gaud_etiquettes e ON ST_Contains(c.geom, e.geom);

SELECT count(*) AS cellules_etiquetees,
       count(DISTINCT u1870) AS cantons_1870,
       count(DISTINCT u1886) AS cantons_1886,
       count(DISTINCT u1901) AS cantons_1901
FROM   mars_rat;

-- ---------------------------------------------------------------------------
-- 3. Les assertions qui arrêtent la transaction
-- ---------------------------------------------------------------------------
-- Chacune énonce une propriété que le dessin doit avoir, pas un motif qu'il
-- pourrait avoir. Si l'une casse, rien n'est écrit.
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 3. Assertions ==='

DO $$
DECLARE n int; a1 double precision; a2 double precision;
BEGIN
  -- 3a. une cellule, une étiquette, et pas de cellule orpheline
  SELECT count(*) INTO n FROM mars_cellule c
   WHERE NOT EXISTS (SELECT 1 FROM mars_rat r WHERE r.cellule_id = c.cellule_id);
  IF n > 0 THEN
    RAISE EXCEPTION '% cellule(s) sans étiquette : le découpage produit des morceaux non prévus, ou un point d''étiquette tombe hors de sa cellule.', n;
  END IF;

  SELECT count(*) INTO n FROM (
      SELECT cellule_id FROM mars_rat GROUP BY 1 HAVING count(*) > 1) t;
  IF n > 0 THEN
    RAISE EXCEPTION '% cellule(s) portent plusieurs étiquettes.', n;
  END IF;

  -- 3b. le compte de cantons par configuration, que l'atlas ET la base donnent
  SELECT count(DISTINCT u1870) INTO n FROM mars_rat;
  IF n <> 6  THEN RAISE EXCEPTION '1870 : % cantons distincts, 6 attendus.', n;  END IF;
  SELECT count(DISTINCT u1886) INTO n FROM mars_rat;
  IF n <> 8  THEN RAISE EXCEPTION '1886 : % cantons distincts, 8 attendus.', n;  END IF;
  SELECT count(DISTINCT u1901) INTO n FROM mars_rat;
  IF n <> 12 THEN RAISE EXCEPTION '1901 : % cantons distincts, 12 attendus.', n; END IF;

  -- 3c. cumulativité : une cellule de 1901 ne peut pas chevaucher deux cantons
  --     de 1886, sinon la division de 1901 n'est pas un raffinement et douze
  --     cellules ne suffisent pas.
  SELECT count(*) INTO n FROM (
      SELECT u1901 FROM mars_rat GROUP BY u1901
      HAVING count(DISTINCT u1886) > 1 OR count(DISTINCT u1870) > 1) t;
  IF n > 0 THEN
    RAISE EXCEPTION '% canton(s) de 1901 relèvent de plusieurs cantons antérieurs : les divisions ne sont pas cumulatives, il faut découper plus fin.', n;
  END IF;

  -- 3d. les unit_id étiquetés existent-ils bien dans la base ?
  SELECT count(*) INTO n FROM (
      SELECT u1870 AS u FROM mars_rat UNION
      SELECT u1886 FROM mars_rat UNION
      SELECT u1901 FROM mars_rat) t
   WHERE NOT EXISTS (SELECT 1 FROM unit u
                      WHERE u.unit_id = t.u AND u.niveau = 'canton');
  IF n > 0 THEN
    RAISE EXCEPTION '% unit_id étiqueté(s) inconnu(s) de la table unit.', n;
  END IF;

  -- 3e. les douze atomes visés existent
  SELECT count(*) INTO n FROM mars_rat r
   WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = r.atom_id);
  IF n > 0 THEN
    RAISE EXCEPTION '% atome(s) cible(s) absent(s) de la table atom.', n;
  END IF;

  -- 3f. l'union des cellules vaut la commune, au mètre carré près
  SELECT sum(ST_Area(geom)) INTO a1 FROM mars_cellule;
  SELECT ST_Area(geom)      INTO a2 FROM atom_geom WHERE atom_id = '21387';
  IF abs(a1 - a2) > 1.0 THEN
    RAISE EXCEPTION 'Union des cellules % m², commune % m² : écart de % m².',
                    round(a1::numeric), round(a2::numeric), round(abs(a1-a2)::numeric);
  END IF;
END $$;

\echo '    six assertions franchies.'

-- ---------------------------------------------------------------------------
-- 4. La trace, avant d'écrire
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Trace ==='

DROP TABLE IF EXISTS marseille_trace;
CREATE TABLE marseille_trace (
    quoi    text,
    cle     text,
    avant   text,
    apres   text,
    pose_le timestamptz DEFAULT now()
);

-- l'ancienne géométrie partagée, et les anciens rattachements
INSERT INTO marseille_trace (quoi, cle, avant, apres)
SELECT 'atom_geom', ag.atom_id,
       ag.source || ' ' || round((ST_Area(ag.geom)/1e6)::numeric, 2) || ' km2',
       'gaudillere ' || round((ST_Area(r.geom)/1e6)::numeric, 2) || ' km2'
FROM   atom_geom ag JOIN mars_rat r ON r.atom_id = ag.atom_id;

INSERT INTO marseille_trace (quoi, cle, avant, apres)
SELECT 'membership', m.membership_id::text,
       m.atom_id || ' -> ' || m.unit_id || ' [' || m.valid_from || ',' || m.valid_to || ')',
       'supprime'
FROM   membership m
WHERE  m.niveau = 'canton' AND m.atom_id LIKE :'commune' || '#%';

-- ---------------------------------------------------------------------------
-- 5. Écrire
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Application ==='

-- 5a. les géométries : la ville entière cède la place à la cellule
UPDATE atom_geom ag
SET    geom     = r.geom,
       source   = 'gaudillere',
       partagee = false
FROM   mars_rat r
WHERE  ag.atom_id = r.atom_id;

-- 5b. les rattachements : on efface les anciens, artefacts du polygone unique
DELETE FROM membership
WHERE  niveau = 'canton' AND atom_id LIKE :'commune' || '#%';

-- 5c. et on repose les trois configurations depuis les étiquettes
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, u1870, 'canton', :'d1870'::date, :'d1886'::date FROM mars_rat
    UNION ALL
    SELECT atom_id, u1886, 'canton', :'d1886'::date, :'d1901'::date FROM mars_rat
    UNION ALL
    SELECT atom_id, u1901, 'canton', :'d1901'::date, :'d1941'::date FROM mars_rat
    RETURNING membership_id
)
INSERT INTO marseille_trace (quoi, cle, apres)
SELECT 'membership', membership_id::text, 'pose' FROM ins;

ANALYZE atom_geom; ANALYZE membership;

SELECT quoi, apres, count(*) FROM marseille_trace GROUP BY 1, 2 ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 6. Recettes
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 6. Recette — le double comptage a-t-il disparu ? ==='
\echo '    Avant : 1 176 km² en trop en 1870, 1 647 en 1900, 2 587 en 1940.'
\echo '    Attendu maintenant : 0,00 aux trois dates.'

SELECT d::date AS date,
       count(DISTINCT m.atom_id) AS fractions,
       count(DISTINCT m.unit_id) AS cantons,
       round((sum(DISTINCT ST_Area(ag.geom)) / 1e6)::numeric, 2) AS km2_somme,
       round((ST_Area((SELECT geom FROM atom_geom WHERE atom_id = '21387'))
              / 1e6)::numeric, 2) AS km2_ville
FROM   (VALUES ('1870-06-01'), ('1900-06-01'), ('1940-06-01')) AS t(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d::date
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla = '13055'
JOIN   atom_geom ag ON ag.atom_id = a.atom_id
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '=== 7. Recette — les cantons dissous se recomposent-ils toujours ? ==='
\echo '    Chaque canton doit rester d''un seul tenant : un canton en deux'
\echo '    morceaux disjoints signale une étiquette posée dans la mauvaise'
\echo '    cellule.'
SELECT d::date AS date, m.unit_id,
       coalesce(uv.nom, u.nom) AS nom,
       count(*) AS cellules,
       ST_NumGeometries(ST_Multi(ST_UnaryUnion(ST_Collect(ag.geom)))) AS morceaux,
       round((ST_Area(ST_Union(ag.geom)) / 1e6)::numeric, 2) AS km2
FROM   (VALUES ('1870-06-01'), ('1900-06-01'), ('1940-06-01')) AS t(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d::date
JOIN   atom a ON a.atom_id = m.atom_id AND a.insee_geofla = '13055'
JOIN   atom_geom ag ON ag.atom_id = a.atom_id
JOIN   unit u ON u.unit_id = m.unit_id
LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> d::date
GROUP  BY 1, 2, 3 ORDER BY 1, 2;

\echo ''
\echo '=== À lancer ensuite ==='
\echo '    12_conflit_successeur.sql — le double comptage national doit'
\echo '        baisser de ~1 176 km² à 1870 et ~2 587 km² à 1940.'
\echo '    controle_gay.sh — le seul juge externe : ces cantons tombent-ils'
\echo '        où Gay les met ? Si l''IoU se dégrade, le dessin est en cause,'
\echo '        pas le contrôle.'
\echo ''
\echo 'Tables : mars_cellule, mars_rat, marseille_trace.'
\echo 'Rollback : marseille_trace porte l''état antérieur de chaque objet.'
-- fin du § 32
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 186 — ancien 186_marseille_circo_1831_1870.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e186
-- ============================================================================
-- histgis — marseille.sql § 186 : la circonscription des six
--           cantons de Marseille de 1831 à 1870, reprise sur les plans de la
--           ville
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=186 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=186 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=186 -f sql/marseille.sql
--
-- LA SOURCE. Gaudillère, pages de Marseille (photos d'Adrien du 12 décembre
-- 2026 ; transcription `docs/gaudillere/marseille_complet.md`). Ses plans de
-- 1831-1848, 1852-1863 et 1863-1870 nomment les cantons, ce que la carte
-- départementale ne fait pas. `106` avait posé Marseille sur celle-ci, « lecture
-- approchée, à reprendre à l'atome » (`circo/regles_1815_1870.py`,
-- `circo/verif_1815_1870.md`) :
--
--   1831-1848  « la 1ère circonscription est séparée en deux tronçons : le 1er
--              et le 4ème canton d'une part, le canton de Roquevaire d'autre
--              part. La 3ème circonscription est composée de trois tronçons
--              distincts : 3ème canton ; 6ème canton ; canton de La Ciotat. »
--              Le 2e canton va donc à la 2e, avec le 5e (flèche 2 depuis le 5e).
--   1852-1863  le 4e canton, cerné d'un trait épais, porte la flèche « 2 » ; les
--              cinq autres sont dans la 1re.
--   1863-1870  « de 1863 à 1869, la 1ère circonscription était séparée en deux
--              parties : les trois cantons intra-muros de Marseille d'une part,
--              le canton de La Ciotat d'autre part » ; le 4e porte le « 2 », les
--              5e et 6e le « 4 ».
--
-- Les six cantons sont ceux de 1801-1886 : `21387#1313` à `#1318` (Marseille-1
-- à -6, ancres de `coupes_ville_ancres.csv`).
--
-- POURQUOI PAS `106`. La règle est corrigée dans `regles_1815_1870.py` et dans
-- `composition_1815_1870.csv` (dix lignes du 13), mais `106` ne se rejoue plus
-- sur le 13 : son garde-fou « atomes sans naissance > 2 % » refuse le
-- département (dix fractions sur 124), ajouté après la première pose. Ce
-- fichier change donc l'unité des dix rattachements, sur place.
--
-- Réversible : `p186_trace` garde l'unité d'avant. Rejouable. Après `106`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p186_trace (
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
  FROM p186_trace t
 WHERE m.membership_id = t.membership_id AND m.unit_id = t.nouveau;
TRUNCATE p186_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT count(*) FROM p186_trace;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t186_regle;
CREATE TEMP TABLE t186_regle (atom_id text, canton text, debut date, ancien text, nouveau text);
INSERT INTO t186_regle VALUES
('21387#1314', 'Marseille-2', '1831-01-01', '13-03@1831', '13-02@1831'),
('21387#1316', 'Marseille-4', '1831-01-01', '13-03@1831', '13-01@1831'),
('21387#1318', 'Marseille-6', '1831-01-01', '13-02@1831', '13-03@1831'),
('21387#1316', 'Marseille-4', '1852-01-01', '13-01@1852', '13-02@1852'),
('21387#1314', 'Marseille-2', '1863-01-01', '13-04@1863', '13-01@1863'),
('21387#1315', 'Marseille-3', '1863-01-01', '13-04@1863', '13-01@1863'),
('21387#1316', 'Marseille-4', '1863-01-01', '13-04@1863', '13-02@1863'),
('21387#1314', 'Marseille-2', '1869-01-01', '13-04@1869', '13-01@1869'),
('21387#1315', 'Marseille-3', '1869-01-01', '13-04@1869', '13-01@1869'),
('21387#1316', 'Marseille-4', '1869-01-01', '13-04@1869', '13-02@1869');

DROP TABLE IF EXISTS t186_pose;
CREATE TEMP TABLE t186_pose AS
SELECT m.membership_id, r.*
FROM   t186_regle r
JOIN   membership m ON m.atom_id = r.atom_id AND m.niveau = 'circo'
                   AND m.valid_from = r.debut AND m.unit_id = r.ancien;

DO $$
DECLARE n int;
BEGIN
    -- les unités nouvelles existent, dans le 13, et sont déjà habitées à leur date
    SELECT count(*) INTO n FROM (SELECT DISTINCT nouveau, debut FROM t186_regle) r
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.nouveau AND u.niveau = 'circo' AND u.dep = '13')
        OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = r.nouveau AND m.niveau = 'circo'
                        AND m.periode @> r.debut AND m.atom_id NOT IN (SELECT atom_id FROM t186_regle));
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ ABSENTE OU VIDE : %', n; END IF;
    -- chaque règle trouve son rattachement, à l'ancienne unité ou déjà à la nouvelle
    SELECT count(*) INTO n FROM t186_regle r
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.niveau = 'circo'
                        AND m.valid_from = r.debut AND m.unit_id IN (r.ancien, r.nouveau));
    IF n > 0 THEN RAISE EXCEPTION 'RATTACHEMENT INTROUVABLE (ni ancien ni nouveau) : %', n; END IF;
    -- Dix à reclasser sur la base de travail (mesure du 12 décembre 2026).
    -- Après un rebuild, `106` pose le 13 d'après `composition_1815_1870.csv`,
    -- déjà corrigé : les dix sont à la nouvelle unité et il n'y a rien à
    -- reclasser (la chaîne s'arrêtait ici, 19 décembre 2026). On compte les
    -- deux.
    IF NOT EXISTS (SELECT 1 FROM p186_trace)
       AND (SELECT count(*) FROM t186_pose)
           + (SELECT count(*) FROM t186_regle r
               WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.niveau = 'circo'
                              AND m.valid_from = r.debut AND m.unit_id = r.nouveau)) <> 10 THEN
        RAISE EXCEPTION 'ATTENDU : 10 rattachements, à reclasser ou déjà reclassés (mesure du 12 décembre 2026), trouvé % à reclasser',
            (SELECT count(*) FROM t186_pose);
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT atom_id, canton, debut, ancien, nouveau FROM t186_pose ORDER BY debut, atom_id;

\if :{?appliquer}
WITH up AS (
    UPDATE membership m SET unit_id = p.nouveau
      FROM t186_pose p
     WHERE m.membership_id = p.membership_id
    RETURNING m.membership_id, m.atom_id, p.ancien, p.nouveau)
INSERT INTO p186_trace (membership_id, atom_id, ancien, nouveau)
SELECT membership_id, atom_id, ancien, nouveau FROM up;
\echo '=== Trace'
SELECT count(*) FROM p186_trace;
\endif

\echo ''
\echo '=== Recette : circonscription des six cantons par période (attendu : 1831 1,2,3,1,2,3 ; 1852 1,1,1,2,1,1 ; 1863 et 1869 1,1,1,2,4,4)'
SELECT j.jour,
       string_agg(split_part(m.unit_id, '@', 1), ', ' ORDER BY m.atom_id) AS m1_a_m6
FROM   (VALUES (DATE '1840-01-01'), (DATE '1855-01-01'), (DATE '1865-01-01'), (DATE '1869-06-01')) j(jour)
JOIN   membership m ON m.niveau = 'circo' AND m.periode @> j.jour
                   AND m.atom_id IN ('21387#1313', '21387#1314', '21387#1315', '21387#1316', '21387#1317', '21387#1318')
GROUP  BY j.jour ORDER BY j.jour;

\endif
-- fin du § 186
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 189 — ancien 189_marseille_circo_1958_1986.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e189
-- ============================================================================
-- histgis — marseille.sql § 189 : les huit circonscriptions de
--           Marseille de 1958 à 1986, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=189 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=189 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=189 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Ordonnance n° 58-945 du 13 octobre 1958 (JO du 14,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 822-860) et Gaudillère, pages de
-- Marseille (`docs/gaudillere/marseille_complet.md`, § 1958-1986) :
--
--   1re  1er arrondissement, partie nord du VIe
--   2e   8e, 9e, partie sud du VIe
--   3e   2e, 7e
--   4e   14e, 15e, 16e
--   5e   5e, 10e
--   6e   11e (et Aubagne, La Ciotat, Allauch, déjà en base)
--   7e   3e, partie nord du IVe
--   8e   12e, 13e, partie sud du IVe (et Roquevaire, Plan-de-Cuques, en base)
--
-- Le 2e arrondissement avec le 7e : l'ordonnance, pas le plan (tranché le
-- 12 décembre 2026). Le partage du IVe (« avenue de Saint-Barnabé, boulevards
-- de la Blancarde, de la Libération ») et du VIe (« rues Fontange, de Lodi, …
-- rue Montée-Notre-Dame ») est celui de Gaudillère ; l'ordonnance le donne par
-- bureaux de vote. Quelle part va à quelle circonscription : le plan (la part
-- sud du IVe touche le XIIe par un trait fin) et la contiguïté (la part nord
-- du VIe touche le 1er).
--
-- LE MODÈLE — décision d'Adrien du 12 décembre 2026 : « découpe à deux
-- niveaux ». De 1958 à 1973, Marseille est déjà coupée en six CANTONS
-- (`21387#1313` à `#1318`, lignes `13055-…` de `98`). Ses circonscriptions
-- suivent d'autres limites. Ce fichier pose donc huit FRACTIONS de la commune
-- (`21387#58-1` à `#58-8`, même `cassini` 21387, même géométrie partagée que
-- les fractions cantonales), avec un rattachement de niveau `circo` chacune.
-- Les lignes qui les séparent sont de niveau `circo` (`cartes/coupes_ville_circo.csv`,
-- `13055-c58-…`) : les limites des arrondissements (IRIS) et les deux partages
-- du texte. `98` et `99` découpent chaque niveau avec ses propres lignes.
--
-- Il crée six unités : `13-01@1958` à `13-05@1958` et `13-07@1958`, toutes
-- marseillaises, absentes de la base. `13-06@1958` et `13-08@1958` existent
-- (communes rurales) : les fractions s'y ajoutent.
--
-- DEUX PASSAGES DANS LA CHAÎNE. Les ancres de `98` référencent les fractions
-- (clé étrangère vers `atom`) : elles doivent exister AVANT `98`. Mais
-- `13-06@1958` et `13-08@1958` ne naissent qu'avec `113`, qui passe après. Le
-- fichier est donc joué deux fois dans `rejouer_apres_rebuild.sh` :
--   * avant `98` : il crée les six unités marseillaises et les huit fractions,
--     et remet les rattachements à plus tard (les deux unités rurales manquent) ;
--   * en fin de chaîne : il pose les huit rattachements.
-- Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient avec,
-- ON DELETE CASCADE) : seulement leurs rattachements. `-v defaire=1` retire
-- tout, et demande de rejouer `98`.
--
-- Réversible, rejouable : `p189_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1958-01-01'
\set au '1986-11-24'

CREATE TABLE IF NOT EXISTS p189_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t189_frac;
CREATE TEMP TABLE t189_frac (atom_id text, unit_id text, rang text);
INSERT INTO t189_frac VALUES
  ('21387#58-1', '13-01@1958', '1re'), ('21387#58-2', '13-02@1958', '2e'),
  ('21387#58-3', '13-03@1958', '3e'),  ('21387#58-4', '13-04@1958', '4e'),
  ('21387#58-5', '13-05@1958', '5e'),  ('21387#58-6', '13-06@1958', '6e'),
  ('21387#58-7', '13-07@1958', '7e'),  ('21387#58-8', '13-08@1958', '8e');

\if :{?defaire}
DELETE FROM membership m USING p189_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p189_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p189_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p189_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DELETE FROM p189_trace;
\echo '=== Trace rembobinée.'
\elif :{?appliquer}
DELETE FROM membership m USING p189_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p189_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p189_trace GROUP BY 1;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    -- la mère et sa géométrie partagée
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1958-01-01', '1986-11-24')
       AND m.atom_id NOT IN (SELECT atom_id FROM t189_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1958-1986', n; END IF;
    -- les six unités marseillaises : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('13-01@1958', '13-02@1958', '13-03@1958',
                                                       '13-04@1958', '13-05@1958', '13-07@1958')
       AND unit_id NOT IN (SELECT cle FROM p189_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) marseillaise(s) de 1958 existent hors trace', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t189_frac)
       AND atom_id NOT IN (SELECT cle FROM p189_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#58-… existent hors trace', n; END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, u.unit_id IS NOT NULL AS unite_existe
  FROM t189_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', split_part(f.unit_id, '@', 1), 'uninominal', 1958,
           'Bouches-du-Rhône ' || f.rang || ' circonscription', false
        FROM t189_frac f
     WHERE f.unit_id NOT IN ('13-06@1958', '13-08@1958')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t189_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t189_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

-- Les rattachements, tout ou rien : seulement si `113` a créé les deux unités
-- rurales (second passage de la chaîne).
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t189_frac
     WHERE (SELECT count(*) FROM unit WHERE unit_id IN ('13-06@1958', '13-08@1958')) = 2
    RETURNING membership_id)
INSERT INTO p189_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p189_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1958 du 13 et leurs atomes au 1970-01-01 (attendu : 13-01 à 13-05 et 13-07 une fraction de Marseille chacune)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1970-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 189
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 190 — ancien 190_marseille_circo_1986_2012.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e190
-- ============================================================================
-- histgis — marseille.sql § 190 : les huit circonscriptions de
--           Marseille de 1986 à 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=190 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=190 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=190 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, pages de Marseille (`docs/gaudillere/marseille_complet.md`,
-- § 1986) : « Sept arrondissements sont divisés » — Ier, VIe, Xe, XIe, XIIe,
-- XIIIe, XVe —, avec la suite de rues de chaque partage. La loi n° 86-1197 du
-- 24 novembre 1986 (tableau annexé) dit de quel côté va chaque partie ; elle
-- est connue ici par la transcription de Wikipédia, à collationner sur le JO
-- du 25 novembre 1986 :
--
--   1re  IVe, Ier est, XIIe ouest
--   2e   VIIIe, VIe sud
--   3e   IIe, VIIe, Ier ouest
--   4e   IIIe, XVIe, XVe ouest
--   5e   Ve, VIe nord, Xe ouest
--   6e   IXe, Xe est, XIe ouest (deux morceaux)
--   7e   XIVe, XIIIe ouest, XVe est
--   8e   XIe est, XIIe est, XIIIe est
--
-- LE MODÈLE — celui de `189` (1958-1986), décidé par Adrien le 12 décembre
-- 2026 : huit FRACTIONS de la commune (`21387#86-1` à `#86-8`, même `cassini`
-- 21387, même géométrie partagée que les fractions cantonales), un
-- rattachement de niveau `circo` chacune, et des lignes de niveau `circo`
-- (`cartes/coupes_ville_circo.csv`, `13055-c86-…`) : les 33 limites
-- d'arrondissement (IRIS) et les huit lignes des sept partages.
--
-- CE QUI EST RETIRÉ. `28` rattachait les neuf arrondissements entiers
-- (atomes `A13202`… : contour à 6-32 sommets, jusqu'à 450 m des IRIS) à leurs
-- circonscriptions de 1986, et laissait sans circonscription les sept
-- arrondissements divisés. Garder les deux ferait recouvrir les fractions et
-- les arrondissements. Ces neuf rattachements sont retirés sur la période
-- 1986-11-24 – 2012-06-10, et gardés dans `p190_retire` pour `defaire`. Les
-- atomes `A132…` gardent leurs cantons (1999-2013) et leurs circonscriptions
-- de 2012.
--
-- UN SEUL PASSAGE, AVANT `98` : les unités `13-01@1986` à `13-08@1986`
-- naissent avec `28`, au début de la chaîne. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p190_trace`, `p190_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1986-11-24'
\set au '2012-06-10'

CREATE TABLE IF NOT EXISTS p190_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p190_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t190_frac;
CREATE TEMP TABLE t190_frac (atom_id text, unit_id text);
INSERT INTO t190_frac VALUES
  ('21387#86-1', '13-01@1986'), ('21387#86-2', '13-02@1986'),
  ('21387#86-3', '13-03@1986'), ('21387#86-4', '13-04@1986'),
  ('21387#86-5', '13-05@1986'), ('21387#86-6', '13-06@1986'),
  ('21387#86-7', '13-07@1986'), ('21387#86-8', '13-08@1986');

\if :{?defaire}
DELETE FROM membership m USING p190_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p190_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p190_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p190_retire;
DELETE FROM p190_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p190_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p190_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p190_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p190_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t190_frac);
    IF n <> 8 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-0k@1986 sur 8 (28 joué ?)', n; END IF;
    -- aucune autre fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1986-11-24', '2012-06-10')
       AND m.atom_id NOT IN (SELECT atom_id FROM t190_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 1986-2012', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t190_frac)
       AND atom_id NOT IN (SELECT cle FROM p190_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#86-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les neuf entiers de `28`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A132%' AND niveau = 'circo' AND periode && daterange('1986-11-24', '2012-06-10');
    IF n > 9 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement sur 1986-2012 (9 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 9 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p190_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t190_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p190_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t190_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t190_frac
    RETURNING membership_id)
INSERT INTO p190_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p190_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p190_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 1986 de Marseille au 2000-01-01 (attendu : une fraction 21387#86-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%' OR m.atom_id LIKE 'A132%') marseille
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t190_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2000-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 190
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 191 — ancien 191_marseille_circo_2012.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e191
-- ============================================================================
-- histgis — marseille.sql § 191 : les sept circonscriptions de
--           Marseille de 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=191 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=191 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=191 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Ordonnance n° 2009-935 du 29 juillet 2009 portant répartition
-- des sièges et délimitation des circonscriptions pour l'élection des
-- députés, tableau n° 1, Bouches-du-Rhône (ratifiée par la loi n° 2010-165
-- du 23 février 2010). Lue dans le texte que publie la Banque des Territoires
-- (PDF, p. 15-16), à collationner sur le JO du 30 juillet 2009 : Légifrance
-- oppose une vérification anti-robot. Cinq arrondissements sont divisés :
--
--   1re  XIe, Xe nord, XIIe sud
--   2e   VIIe, VIIIe
--   3e   XIIIe, XIIe nord, XIVe est (« Les Églantines » et « Les Rosiers » inclus)
--   4e   Ier, IIe, IIIe, Ve ouest, VIe est
--   5e   IVe, Ve est, VIe ouest et sud
--   6e   IXe, Xe sud
--   7e   XVe, XVIe, XIVe ouest
--   (8e : hors de Marseille)
--
-- LE MODÈLE — celui de `189` et `190` : sept FRACTIONS de la commune
-- (`21387#12-1` à `#12-7`, même `cassini` 21387, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et
-- des lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`,
-- `13055-c12-…`) : les 33 limites d'arrondissement (IRIS) et les cinq lignes
-- des partages, tracées dans la BD TOPO.
--
-- CE QUI EST RETIRÉ. `27` rattachait les onze arrondissements entiers (atomes
-- `A132…`, contour grossier) à leurs circonscriptions de 2012, et laissait
-- sans circonscription les cinq arrondissements divisés (Ve, VIe, Xe, XIIe,
-- XIVe). Ces onze rattachements sont retirés sur la période 2012-06-10 –
-- 2013-01-01, et gardés dans `p191_retire` pour `defaire`. Les atomes `A132…`
-- gardent leurs cantons (1999-2013).
--
-- UN SEUL PASSAGE, AVANT `98` : les unités `13-01@2009` à `13-07@2009`
-- naissent avec `27`, au début de la chaîne. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p191_trace`, `p191_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2012-06-10'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p191_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p191_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t191_frac;
CREATE TEMP TABLE t191_frac (atom_id text, unit_id text);
INSERT INTO t191_frac VALUES
  ('21387#12-1', '13-01@2009'), ('21387#12-2', '13-02@2009'),
  ('21387#12-3', '13-03@2009'), ('21387#12-4', '13-04@2009'),
  ('21387#12-5', '13-05@2009'), ('21387#12-6', '13-06@2009'),
  ('21387#12-7', '13-07@2009');

\if :{?defaire}
DELETE FROM membership m USING p191_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p191_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p191_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p191_retire;
DELETE FROM p191_trace;
\echo '=== Trace rembobinée, rattachements des arrondissements rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p191_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p191_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p191_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p191_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t191_frac);
    IF n <> 7 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-0k@2009 sur 7 (27 joué ?)', n; END IF;
    -- aucune autre fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('2012-06-10', '2013-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t191_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CIRCO 2012', n; END IF;
    -- les sept fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t191_frac)
       AND atom_id NOT IN (SELECT cle FROM p191_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#12-… existent hors trace', n; END IF;
    -- les arrondissements rattachés sur la fenêtre : au plus les onze entiers de `27`
    SELECT count(*) INTO n FROM membership
     WHERE atom_id LIKE 'A132%' AND niveau = 'circo' AND periode && daterange('2012-06-10', '2013-01-01');
    IF n > 11 THEN RAISE EXCEPTION '% rattachement(s) d''arrondissement en 2012 (11 attendus au plus)', n; END IF;
END $$;

\echo '=== Rattachements d''arrondissement à retirer (attendu : 11 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id LIKE 'A132%' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p191_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t191_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p191_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t191_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t191_frac
    RETURNING membership_id)
INSERT INTO p191_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p191_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p191_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les unités de 2012 de Marseille au 2012-07-01 (attendu : une fraction 21387#12-k chacune, aucun arrondissement)'
SELECT m.unit_id, count(*) atomes, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%' OR m.atom_id LIKE 'A132%') marseille
  FROM membership m
 WHERE m.unit_id IN (SELECT unit_id FROM t191_frac) AND m.niveau = 'circo' AND m.periode @> DATE '2012-07-01'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 191
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 193 — ancien 193_aix_circo_2012.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e193
-- ============================================================================
-- histgis — marseille.sql § 193 : Aix-en-Provence partagée entre les 11e
--           et 14e circonscriptions de 2012, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=193 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=193 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=193 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LE SIGNALEMENT. Adrien, 13 décembre 2026 : « Aix-en-Provence Nord-Est n'a
-- pas de circonscription en 2012 ». La fraction d'Aix du canton Nord-Est
-- (`320#1301`, 73 km²) n'a aucun rattachement de circo sur 2012-06-10 –
-- 2013-01-01 : la clé du ministère, que `27` a chargée, partage ce canton entre
-- 13-11 et 13-14, et `27` ne sait pas rattacher une partie de fraction.
--
-- LA SOURCE. Ordonnance n° 2009-935 du 29 juillet 2009, tableau n° 1,
-- Bouches-du-Rhône (ratifiée par la loi n° 2010-165), lue dans le PDF de la
-- Banque des Territoires (`cartes/sorties/decoupes/13055_marseille/`, hors dépôt), à
-- collationner sur le JO du 30 juillet 2009 :
--
--   11e  « Aix-en-Provence Nord-Est (partie comprenant la portion de
--        territoire de la commune d'Aix-en-Provence délimitée, au nord, par la
--        voie ferrée entre le passage à niveau de la Calade et la limite de la
--        commune de Venelles, à l'est, par la limite de la commune de Venelles,
--        l'autoroute A51, la route de Sisteron, l'ancienne route des Alpes
--        jusqu'à la limite du canton d'Aix-en-Provence Centre, au sud, par la
--        limite du canton d'Aix-en-Provence Centre, à l'ouest, par la limite du
--        canton d'Aix-en-Provence Sud-Ouest), Aix-en-Provence Sud-Ouest (moins
--        la commune de Meyreuil), Les Pennes-Mirabeau »
--   14e  « Aix-en-Provence Centre, Aix-en-Provence Nord-Est (partie non
--        comprise dans la 11ème circonscription), Peyrolles-en-Provence,
--        Trets »
--
-- LE MODÈLE — celui de `191` (Marseille 2012) : deux FRACTIONS de la commune,
-- `320#12-11` et `320#12-14` (même `cassini` 320, même géométrie partagée que
-- les fractions cantonales), un rattachement de niveau `circo` chacune, et des
-- lignes de niveau `circo` (`cartes/coupes_ville_circo.csv`, `13001-c12-…`) :
-- les deux limites cantonales de 1982 reprises, la voie ferrée et la ligne
-- A51 – route de Sisteron – artère des Alpes. La 11e reçoit le Sud-Ouest et le
-- secteur de Nord-Est que borne le texte ; la 14e le Centre et le reste de
-- Nord-Est (deux morceaux : au nord de la voie ferrée, à l'est de la route de
-- Sisteron).
--
-- CE QUI EST RETIRÉ. `27` rattachait `320#1302` (Sud-Ouest) à 13-11@2009 et
-- `320#1347` (Centre) à 13-14@2009 sur 2012-06-10 – 2013-01-01. Une ville coupée
-- à deux niveaux ne peut garder au niveau circo que ses fractions de circo
-- (`99` § a les grouperait avec elles). Ces deux rattachements sont retirés et
-- gardés dans `p193_retire` pour `defaire`. Les fractions cantonales gardent
-- leurs cantons.
--
-- UN SEUL PASSAGE, AVANT `98` : les unités 13-11@2009 et 13-14@2009 naissent
-- avec `27`. Un rejeu ne retire JAMAIS les fractions (leurs ancres partiraient
-- avec) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p193_trace`, `p193_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2012-06-10'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p193_trace (
    quoi text NOT NULL,           -- 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p193_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t193_frac;
CREATE TEMP TABLE t193_frac (atom_id text, unit_id text);
INSERT INTO t193_frac VALUES ('320#12-11', '13-11@2009'), ('320#12-14', '13-14@2009');

\if :{?defaire}
DELETE FROM membership m USING p193_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p193_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p193_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p193_retire;
DELETE FROM p193_trace;
\echo '=== Trace rembobinée, rattachements de 320#1302 et 320#1347 rendus.'
\elif :{?appliquer}
DELETE FROM membership m USING p193_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p193_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p193_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p193_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '320#1301' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 320#1301 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t193_frac);
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) 13-11@2009 / 13-14@2009 sur 2 (27 joué ?)', n; END IF;
    -- la fraction de Nord-Est n'a toujours pas de circonscription en 2012
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '320#1301' AND niveau = 'circo' AND periode && daterange('2012-06-10', '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '320#1301 A % RATTACHEMENT(S) DE CIRCO EN 2012 : relire 27', n; END IF;
    -- les deux fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t193_frac)
       AND atom_id NOT IN (SELECT cle FROM p193_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 320#12-… existent hors trace', n; END IF;
    -- Aix au niveau circo sur la fenêtre : au plus les deux rattachements de `27`
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '320' AND m.niveau = 'circo'
       AND m.periode && daterange('2012-06-10', '2013-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t193_frac)
       AND m.atom_id NOT IN ('320#1302', '320#1347');
    IF n > 0 THEN RAISE EXCEPTION 'AIX A % AUTRE(S) RATTACHEMENT(S) DE CIRCO EN 2012', n; END IF;
END $$;

\echo '=== Rattachements de circo à retirer (attendu : 2 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id IN ('320#1302', '320#1347') AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
 ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id IN ('320#1302', '320#1347') AND m.niveau = 'circo'
       AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p193_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '320', true, '13001' FROM t193_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p193_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t193_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '320#1301'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t193_frac
    RETURNING membership_id)
INSERT INTO p193_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p193_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p193_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : Aix au niveau circo au 2012-07-01 (attendu : 320#12-11 dans 13-11@2009, 320#12-14 dans 13-14@2009, rien d''autre)'
SELECT m.atom_id, m.unit_id FROM membership m JOIN atom a USING (atom_id)
 WHERE a.cassini = '320' AND m.niveau = 'circo' AND m.periode @> DATE '2012-07-01'
 ORDER BY 1;

\endif
-- fin du § 193
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 194 — ancien 194_marseille_cantons_1973.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e194
-- ============================================================================
-- histgis — marseille.sql § 194 : les vingt cantons de Marseille
--           de 1973 à 1982 (décret 73-812), et le canton d'Allauch
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=194 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=194 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=194 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Décret n° 73-812 du 16 août 1973, JO du 17 août 1973, p. 8917-8920
-- (`jorf_txt/JORF_19730817_190_col.txt`, l. 922-1290) : « En remplacement des
-- actuels cantons de Marseille-I […] Marseille-XII sont créées les nouvelles
-- circonscriptions cantonales » Marseille-I à Marseille-XX, chacune « portion
-- de territoire de la ville de Marseille délimitée par l'axe des voies
-- ci-après », et le « canton d'Allauch comprenant les communes d'Allauch et de
-- Plan-de-Cuques ».
--
-- CE QUE LA BASE AVAIT. Les douze fractions d'avant 1973 (`21387#1313` à
-- `#1324`) finissent le 1973-09-23 ; rien ne prenait la suite jusqu'au
-- canton unique `1399` de 1999 : Marseille était blanche de 1973 à 1999.
-- Allauch et Plan-de-Cuques restaient dans `1324` (Marseille-12, mort en 1973)
-- jusqu'au 1992-03-22, et l'unité `1335` (Allauch) n'avait de nom qu'à partir
-- de 1999.
--
-- CE QUI EST POSÉ.
--   * vingt unités provisoires `C13-Marseille-I` à `C13-Marseille-XX` (modèle
--     de `117` : code = unit_id, régime et segment vides), nommées du
--     1973-09-23 au 1982-03-14 ; `195` prolonge celles que le décret 82-119
--     garde ;
--   * vingt fractions `21387#73-I` à `#73-XX` (même `cassini` 21387, géométrie
--     partagée copiée de `21387#1313`), une par unité, rattachées du
--     1973-09-23 au 1982-03-14. La découpe vient des lignes `13055-73-*` de
--     `cartes/coupes_ville.csv` et des ancres datées ;
--   * Allauch (27027) et Plan-de-Cuques (447) passent de `1324` à `1335` sur
--     1973-09-23 – 1992-03-22 (l'ancienne unité est gardée dans la trace), et
--     `1335` est nommé Allauch du 1973-09-23 au 1999-01-01.
--
-- Les dates : 1973-09-23, premier tour des cantonales et date de bascule de
-- la base pour tout le département ; 1982-03-14, de même pour le décret 82-119.
--
-- AVANT `98` : ses ancres référencent les fractions. Réversible, rejouable :
-- `p194_trace` (quoi, cle, avant).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1973-09-23'
\set au '1982-03-14'

CREATE TABLE IF NOT EXISTS p194_trace (
    quoi  text NOT NULL,   -- unit | unit_version | atom | membership | membership_unite
    cle   text NOT NULL,
    avant text,
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t194_canton;
CREATE TEMP TABLE t194_canton (num text, unit_id text, atom_id text, nom text);
INSERT INTO t194_canton
SELECT n, 'C13-Marseille-' || n, '21387#73-' || n, 'Marseille-' || n
  FROM unnest(ARRAY['I','II','III','IV','V','VI','VII','VIII','IX','X',
                    'XI','XII','XIII','XIV','XV','XVI','XVII','XVIII','XIX','XX']) n;

-- 0. Défaire le passage précédent (sous appliquer comme sous defaire)
\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p194_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p194_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p194_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
\if :{?defaire}
-- les fractions ne partent qu'avec `defaire` : leurs ancres partent avec elles
DELETE FROM atom a USING p194_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p194_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p194_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p194_trace WHERE quoi IN ('membership', 'membership_unite', 'unit_version');
\echo '=== Rattachements et noms du passage précédent retirés ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p194_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '1335') THEN
        RAISE EXCEPTION 'PRÉREQUIS : unité 1335 (Allauch) absente.';
    END IF;
    -- aucune autre fraction de Marseille n'a de canton sur 1973-1982
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('1973-09-23', '1982-03-14')
       AND m.atom_id NOT IN (SELECT atom_id FROM t194_canton);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 1973-1982', n; END IF;
    -- unités et fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t194_canton)
       AND unit_id NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) C13-Marseille-… existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t194_canton)
       AND atom_id NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#73-… existent hors trace', n; END IF;
    -- Allauch et Plan-de-Cuques : sur 1324 (état fautif), rien d'autre
    SELECT count(*) INTO n FROM membership
     WHERE atom_id IN ('27027', '447') AND niveau = 'canton'
       AND periode && daterange('1973-09-23', '1992-03-22') AND unit_id NOT IN ('1324', '1335');
    IF n > 0 THEN RAISE EXCEPTION 'Allauch / Plan-de-Cuques : % rattachement(s) inattendu(s) sur 1973-1992', n; END IF;
    -- un nom de 1335 qui chevaucherait 1973-1999
    SELECT count(*) INTO n FROM unit_version WHERE unit_id = '1335'
       AND periode && daterange('1973-09-23', '1999-01-01')
       AND unit_version_id::text NOT IN (SELECT cle FROM p194_trace WHERE quoi = 'unit_version');
    IF n > 0 THEN RAISE EXCEPTION '1335 a déjà % nom(s) sur 1973-1999', n; END IF;
END $$;

\echo '=== Allauch et Plan-de-Cuques sur 1973-1992 (attendu : 1324 au premier passage)'
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id IN ('27027', '447') AND m.niveau = 'canton'
   AND m.periode && daterange('1973-09-23', '1992-03-22') ORDER BY 2, 4;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t194_canton c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t194_canton c
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t194_canton c CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t194_canton
    UNION ALL SELECT '1335', 'Allauch', DATE '1973-09-23', DATE '1999-01-01'
    RETURNING unit_version_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t194_canton
    RETURNING membership_id)
INSERT INTO p194_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH cible AS (
    SELECT membership_id, unit_id FROM membership
     WHERE atom_id IN ('27027', '447') AND niveau = 'canton' AND unit_id = '1324'
       AND periode && daterange('1973-09-23', '1992-03-22')),
     tr AS (INSERT INTO p194_trace (quoi, cle, avant)
            SELECT 'membership_unite', membership_id::text, unit_id FROM cible RETURNING cle)
UPDATE membership m SET unit_id = '1335' FROM tr WHERE m.membership_id::text = tr.cle;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p194_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 1980-01-01 (attendu : 20 unités, une fraction 21387#73-k chacune ; Allauch = 27027 et 447)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '1980-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '1980-01-01'
   AND (m.unit_id IN (SELECT unit_id FROM t194_canton) OR m.unit_id IN ('1324', '1335'))
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 194
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 195 — ancien 195_marseille_cantons_1982.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e195
-- ============================================================================
-- histgis — marseille.sql § 195 : les vingt-deux cantons de
--           Marseille de 1982 à 2004 (décret 82-119)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=195 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=195 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=195 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- LA SOURCE. Décret n° 82-119 du 2 février 1982, JO du 4 février 1982,
-- p. 455-457 (`jorf_txt/JORF_19820204_29_col.txt`, l. 360-610) : il remplace
-- Marseille-XI, XII, XIII, XVII, XVIII et XIX par de nouveaux cantons du même
-- nom, et divise Marseille-XIV (XIV A, XIV B) et Marseille-XX (XX A, XX B).
-- I à X, XV et XVI ne sont pas touchés.
--
-- CE QUE LA BASE AVAIT. Rien pour Marseille de 1982 à 1999 ; de 1999 à 2013,
-- le canton unique `1399` (« Marseille (cantons réunis) ») portant les seize
-- arrondissements `A13201` à `A13216`.
--
-- CE QUI EST POSÉ.
--   * les dix-huit unités de `194` qui passent 1982 (toutes sauf XIV et XX)
--     sont nommées et rattachées de nouveau, avec leur fraction `21387#73-k`,
--     du 1982-03-14 au 2004-03-21 : une unité qui garde son nom garde sa
--     fraction, même redéfinie ; ce sont les lignes `13055-82-*` et les ancres
--     datées qui disent son étendue ;
--   * quatre unités provisoires `C13-Marseille-XIV-A`, `-XIV-B`, `-XX-A`,
--     `-XX-B`, et leurs fractions `21387#82-XIVA`… (géométrie partagée de
--     `21387#1313`), sur la même période ;
--   * les seize rattachements d'arrondissement à `1399` commencent au
--     2004-03-21 au lieu du 1999-01-01 (l'ancien début est gardé dans la
--     trace), et le nom de `1399` aussi : de 1999 à 2004, Marseille est
--     découpée par les cantons de 1982, non réunie.
--
-- CE QUI RESTE. Le décret n° 2003-156 du 27 février 2003 (JORFTEXT000000418871) (vingt-cinq cantons à
-- partir des cantonales de mars 2004) n'est pas dans le dépôt : de 2004 à 2013
-- `1399` est gardé tel quel, en attendant le texte.
--
-- APRÈS `194`, AVANT `98`. Réversible, rejouable : `p195_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1982-03-14'
\set au '2004-03-21'

CREATE TABLE IF NOT EXISTS p195_trace (
    quoi  text NOT NULL,   -- unit | unit_version | atom | membership | membership_debut | unit_version_debut
    cle   text NOT NULL,
    avant text,
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t195_canton;
CREATE TEMP TABLE t195_canton (unit_id text, atom_id text, nom text, cree boolean);
INSERT INTO t195_canton
SELECT 'C13-Marseille-' || n, '21387#73-' || n, 'Marseille-' || n, false
  FROM unnest(ARRAY['I','II','III','IV','V','VI','VII','VIII','IX','X',
                    'XI','XII','XIII','XV','XVI','XVII','XVIII','XIX']) n
UNION ALL VALUES
  ('C13-Marseille-XIV-A', '21387#82-XIVA', 'Marseille-XIV A', true),
  ('C13-Marseille-XIV-B', '21387#82-XIVB', 'Marseille-XIV B', true),
  ('C13-Marseille-XX-A',  '21387#82-XXA',  'Marseille-XX A',  true),
  ('C13-Marseille-XX-B',  '21387#82-XXB',  'Marseille-XX B',  true);

\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p195_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = t.avant::date FROM p195_trace t
 WHERE t.quoi = 'membership_debut' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p195_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
UPDATE unit_version v SET valid_from = t.avant::date FROM p195_trace t
 WHERE t.quoi = 'unit_version_debut' AND t.cle = v.unit_version_id::text;
\if :{?defaire}
DELETE FROM atom a USING p195_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p195_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p195_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p195_trace WHERE quoi IN ('membership', 'membership_debut', 'unit_version', 'unit_version_debut');
\echo '=== Rattachements, noms et débuts du passage précédent rendus ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p195_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM t195_canton c
     WHERE NOT c.cree AND (NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
                           OR NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id));
    IF n > 0 THEN RAISE EXCEPTION 'PRÉREQUIS : % unité(s) ou fraction(s) de 194 absentes (194 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('1982-03-14', '2004-03-21')
       AND m.membership_id::text NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'membership');
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 1982-2004', n; END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t195_canton WHERE cree)
       AND unit_id NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) XIV-A… existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t195_canton WHERE cree)
       AND atom_id NOT IN (SELECT cle FROM p195_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#82-… existent hors trace', n; END IF;
    -- 1399 : seize arrondissements du 1999-01-01 au 2013-01-01, rien d'autre
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399'
       AND NOT (atom_id LIKE 'A132%' AND valid_from = DATE '1999-01-01' AND valid_to = DATE '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '1399 : % rattachement(s) inattendu(s)', n; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t195_canton c
     WHERE c.cree AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t195_canton c
     WHERE c.cree AND NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t195_canton c CROSS JOIN atom_geom g
 WHERE c.cree AND g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t195_canton
    RETURNING unit_version_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t195_canton
    RETURNING membership_id)
INSERT INTO p195_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- 1399 ne commence qu'en 2004
WITH c AS (SELECT membership_id, valid_from FROM membership WHERE unit_id = '1399' AND valid_from < :'au'),
     tr AS (INSERT INTO p195_trace (quoi, cle, avant)
            SELECT 'membership_debut', membership_id::text, valid_from::text FROM c RETURNING cle)
UPDATE membership m SET valid_from = :'au' FROM tr WHERE m.membership_id::text = tr.cle;
WITH c AS (SELECT unit_version_id, valid_from FROM unit_version WHERE unit_id = '1399' AND valid_from < :'au'),
     tr AS (INSERT INTO p195_trace (quoi, cle, avant)
            SELECT 'unit_version_debut', unit_version_id::text, valid_from::text FROM c RETURNING cle)
UPDATE unit_version v SET valid_from = :'au' FROM tr WHERE v.unit_version_id::text = tr.cle;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p195_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 2000-01-01 (attendu : 22 unités C13-Marseille-*, une fraction chacune ; 1399 vide)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '2000-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '2000-01-01'
   AND (m.unit_id LIKE 'C13-Marseille-%' OR m.unit_id = '1399')
 GROUP BY 1, 2 ORDER BY 1;
\echo '=== 1399 au 2010-01-01 (attendu : 16 arrondissements)'
SELECT count(*) FROM membership WHERE unit_id = '1399' AND periode @> DATE '2010-01-01';

\endif
-- fin du § 195
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 196 — ancien 196_marseille_cantons_2004.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e196
-- ============================================================================
-- histgis — marseille.sql § 196 : les vingt-cinq cantons de
--           Marseille de 2004 à 2015 (décret 2003-156)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=196 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=196 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=196 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- LA SOURCE. Décret n° 2003-156 du 27 février 2003 portant création et
-- modification de cantons dans le département des Bouches-du-Rhône, JO du
-- 28 février 2003 (JORFTEXT000000418871), texte transmis par Adrien le
-- 13 décembre 2026 (Légifrance oppose une vérification anti-robot). Il
-- supprime Marseille-I à XX B et crée vingt-cinq cantons « dénommés et
-- délimités » par des axes de voies, chefs-lieux à Marseille, à compter du
-- renouvellement de mars 2004. Ils durent jusqu'au redécoupage de 2015 ; la
-- base s'arrête au 2013-01-01, comme les autres cantons du département.
--
-- LES CODES OFFICIELS (populations légales 2011, INSEE, dep13, canton
-- « code ») ne peuvent pas servir d'identifiant : `1313` est déjà
-- Marseille-1 de 1815. Ils sont dans le nom de la fraction : `21387#04-13`
-- est Marseille-Belsunce, canton 13.
--
-- CE QUE LA BASE AVAIT. De 2004 à 2013, le canton unique `1399` (« Marseille
-- (cantons réunis) ») portant les seize arrondissements `A13201` à `A13216`
-- (son début a été reporté de 1999 au 2004-03-21 par `195`).
--
-- CE QUI EST POSÉ.
--   * vingt-cinq unités provisoires `C13-Marseille-<nom>`, et leurs fractions
--     `21387#04-<code>` (géométrie partagée de `21387#1313`), rattachées du
--     2004-03-21 au 2013-01-01 ; ce sont les lignes `13055-04-*` et les
--     ancres datées qui disent leur étendue ;
--   * les seize rattachements d'arrondissement à `1399` et sa version de nom
--     sont retirés sur la période (gardés dans la trace pour `defaire`) : de
--     2004 à 2013, Marseille est découpée par ses cantons, non réunie.
--
-- APRÈS `195`, AVANT `98`. Réversible, rejouable : `p196_trace`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '2004-03-21'
\set au '2013-01-01'

CREATE TABLE IF NOT EXISTS p196_trace (
    quoi  text NOT NULL,   -- unit | atom | unit_version | membership | membership_retire | unit_version_retire
    cle   text NOT NULL,
    avant text,            -- pour un retrait : les colonnes de la ligne retirée, séparées par |
    pose  timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t196_canton;
CREATE TEMP TABLE t196_canton (code text, unit_id text, atom_id text, nom text);
INSERT INTO t196_canton
SELECT c, 'C13-Marseille-' || replace(n, ' ', '-'), '21387#04-' || c, 'Marseille-' || n
  FROM (VALUES ('13', 'Belsunce'), ('14', 'Notre-Dame-du-Mont'),
               ('16', 'Les Grands-Carmes'), ('17', 'La Belle-de-Mai'),
               ('18', 'Les Cinq-Avenues'), ('19', 'Le Camas'),
               ('21', 'Saint-Just'), ('22', 'Montolivet'),
               ('23', 'La Capelette'), ('24', 'Saint-Giniez'),
               ('37', 'Saint-Lambert'), ('38', 'Saint-Mauront'),
               ('39', 'Verduron'), ('40', 'La Rose'),
               ('41', 'Les Olives'), ('42', 'Saint-Marcel'),
               ('43', 'La Pomme'), ('44', 'La Pointe-Rouge'),
               ('45', 'Saint-Barthélemy'), ('46', 'Mazargues'),
               ('55', 'La Blancarde'), ('56', 'Les Trois-Lucs'),
               ('57', 'Notre-Dame-Limite'), ('58', 'Sainte-Marguerite'),
               ('59', 'Vauban')) v(c, n);

\if :{?defaire}
\set rembobine 1
\elif :{?appliquer}
\set rembobine 1
\endif

\if :{?rembobine}
DELETE FROM membership m USING p196_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p196_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(avant, '|', 1), split_part(avant, '|', 2), split_part(avant, '|', 3),
       split_part(avant, '|', 4)::date, split_part(avant, '|', 5)::date
  FROM p196_trace WHERE quoi = 'membership_retire';
INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
SELECT split_part(avant, '|', 1), split_part(avant, '|', 2),
       split_part(avant, '|', 3)::date, split_part(avant, '|', 4)::date
  FROM p196_trace WHERE quoi = 'unit_version_retire';
\if :{?defaire}
DELETE FROM atom a USING p196_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit u USING p196_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.unit_id = u.unit_id);
DELETE FROM p196_trace;
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else
DELETE FROM p196_trace WHERE quoi IN ('membership', 'unit_version', 'membership_retire', 'unit_version_retire');
\echo '=== Rattachements et retraits du passage précédent rendus ; unités et fractions gardées.'
\endif
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p196_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND m.niveau = 'canton'
       AND m.periode && daterange('2004-03-21', '2013-01-01')
       AND m.membership_id::text NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'membership');
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE CANTON 2004-2013', n; END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN (SELECT unit_id FROM t196_canton)
       AND unit_id NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) C13-Marseille-<nom> existent hors trace', n; END IF;
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t196_canton)
       AND atom_id NOT IN (SELECT cle FROM p196_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#04-… existent hors trace', n; END IF;
    -- 1399 : seize arrondissements du 2004-03-21 au 2013-01-01 (après 195), rien d'autre
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399'
       AND NOT (atom_id LIKE 'A132%' AND valid_from = DATE '2004-03-21' AND valid_to = DATE '2013-01-01');
    IF n > 0 THEN RAISE EXCEPTION '1399 : % rattachement(s) inattendu(s) (195 joué ?)', n; END IF;
    SELECT count(*) INTO n FROM membership WHERE unit_id = '1399';
    IF n NOT IN (0, 16) THEN RAISE EXCEPTION '1399 : % rattachements au lieu de 16', n; END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT unit_id, 'canton', '13', unit_id, NULL, NULL, nom, true FROM t196_canton c
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = c.unit_id)
    RETURNING unit_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t196_canton c
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = c.atom_id)
    RETURNING atom_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT c.atom_id, g.geom, g.source, true
  FROM t196_canton c CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = c.atom_id);

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM t196_canton
    RETURNING unit_version_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', :'du', :'au' FROM t196_canton
    RETURNING membership_id)
INSERT INTO p196_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- 1399 se retire de 2004-2013 (sa seule période depuis 195)
WITH r AS (DELETE FROM membership WHERE unit_id = '1399' AND valid_from >= :'du' AND valid_to <= :'au'
           RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p196_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       concat_ws('|', atom_id, unit_id, niveau, valid_from, valid_to) FROM r;
WITH r AS (DELETE FROM unit_version WHERE unit_id = '1399' AND valid_from >= :'du' AND valid_to <= :'au'
           RETURNING unit_version_id, unit_id, nom, valid_from, valid_to)
INSERT INTO p196_trace (quoi, cle, avant)
SELECT 'unit_version_retire', unit_version_id::text,
       concat_ws('|', unit_id, nom, valid_from, valid_to) FROM r;

ANALYZE unit; ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p196_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette au 2010-01-01 (attendu : 25 unités C13-Marseille-<nom>, une fraction chacune ; 1399 absent)'
SELECT m.unit_id, coalesce(v.nom, u.nom) nom, string_agg(m.atom_id, ' ' ORDER BY m.atom_id) atomes
  FROM membership m JOIN unit u USING (unit_id)
  LEFT JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> DATE '2010-01-01'
 WHERE m.niveau = 'canton' AND m.periode @> DATE '2010-01-01'
   AND (m.unit_id LIKE 'C13-Marseille-%' OR m.unit_id = '1399')
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 196
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 199 — ancien 199_marseille_circo_1876_1885.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e199
-- ============================================================================
-- histgis — marseille.sql § 199 : les quatre circonscriptions
--           de Marseille de 1876 à 1885, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=199 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=199 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=199 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--          (les ancres de ces fractions sont dans `coupes_ville_ancres.csv` ;
--           retirer un atome emporte ses ancres, ON DELETE CASCADE)
--
-- LA SOURCE. Gaudillère, pages de Marseille, plan « 1876-1885 » (photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « La loi de découpage plaçait la "partie rurale" du 5ème canton
-- dans la 4ème circonscription, et la "partie urbaine" dans la 3ème
-- circonscription, en précisant qu'il s'agissait des bureaux de vote du
-- boulevard Chave et de la rue d'Oran (J.O. 19/12/1875, p. 10.535). »
-- L'arrêté préfectoral du 12 février 1876 n'a pas été retrouvé ; Gaudillère
-- établit « approximativement la ligne de division du canton : boulevard
-- Sakakini, rues Saint-Pierre, A. Blanqui ». Les traits épais du plan :
--
--   Marseille-1  1er et 3e cantons
--   Marseille-2  4e et 6e cantons (et Allauch, Plan-de-Cuques, déjà en base)
--   Marseille-3  2e canton et partie urbaine du 5e
--   Marseille-4  partie rurale du 5e (et les cantons d'Aubagne, La Ciotat,
--                Roquevaire, déjà en base)
--
-- Les cantons sont ceux de 1801-1886 (`21387#1313` à `#1318`).
--
-- LE MODÈLE : celui de `189` (« découpe à deux niveaux », décision d'Adrien du
-- 12 décembre 2026). Quatre FRACTIONS de la commune (`21387#76-1` à `#76-4`,
-- même `cassini`, géométrie partagée copiée de `21387#1313`), un rattachement
-- de niveau `circo` chacune. Les lignes de niveau circo sont dans
-- `cartes/coupes_ville_circo.csv` (`13055-c76-…`) : les huit limites de
-- cantons de 1801-1886 reprises sous un identifiant du régime, plus la ligne
-- Sakakini / Saint-Pierre / Blanqui. Deux limites séparent deux morceaux
-- d'une même circonscription (1er / 3e, 4e / 6e) : une ancre par morceau.
--
-- La base mettait Marseille entière dans `U1380@1876` « Marseille (1-2-3-4) »
-- (rattachement de l'atome-mère, comme les villes partagées avant `123`). Ce
-- rattachement est retiré sur la fenêtre et gardé dans `p199_retire` pour
-- `defaire`. Deux unités manquent et sont créées : `U1304@1876` Marseille-1
-- et `U1306@1876` Marseille-3. `U1305@1876` et `U1307@1876` existent.
--
-- UN SEUL PASSAGE, avant `98` : les unités de 1876 et le rattachement de la
-- mère viennent de la construction de base. Un rejeu ne retire JAMAIS les
-- fractions (leurs ancres partiraient avec, ON DELETE CASCADE) : seulement
-- leurs rattachements. `-v defaire=1` retire tout, et demande de rejouer `98`.
--
-- Réversible, rejouable : `p199_trace`, `p199_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1876-01-01'
\set au '1885-01-01'

CREATE TABLE IF NOT EXISTS p199_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p199_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t199_frac;
CREATE TEMP TABLE t199_frac (atom_id text, unit_id text, nom text);
INSERT INTO t199_frac VALUES
  ('21387#76-1', 'U1304@1876', 'Marseille-1'), ('21387#76-2', 'U1305@1876', 'Marseille-2'),
  ('21387#76-3', 'U1306@1876', 'Marseille-3'), ('21387#76-4', 'U1307@1876', 'Marseille-4');

\if :{?defaire}
DELETE FROM membership m USING p199_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p199_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p199_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p199_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p199_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p199_retire;
DELETE FROM p199_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1876 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p199_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p199_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p199_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p199_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1305@1876', 'U1307@1876');
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : U1305@1876 et U1307@1876 (% sur 2)', n; END IF;
    -- Marseille-1 et -3 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1876', 'U1306@1876')
       AND unit_id NOT IN (SELECT cle FROM p199_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304/U1306@1876 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1876-01-01', '1885-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t199_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1876-1885', n; END IF;
    -- la mère : au plus son rattachement à U1380@1876
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1876-01-01', '1885-01-01')
       AND unit_id <> 'U1380@1876';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1876-1885', n; END IF;
    -- les quatre fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t199_frac)
       AND atom_id NOT IN (SELECT cle FROM p199_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#76-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t199_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p199_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1876,
           f.nom, false
      FROM t199_frac f
     WHERE f.unit_id IN ('U1304@1876', 'U1306@1876')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t199_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t199_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t199_frac
    RETURNING membership_id)
INSERT INTO p199_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p199_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p199_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1876 du 13 au 1880-07-01 (attendu : U1304 à U1307 une fraction de Marseille chacune, U1380 vide)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1880-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 199
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 200 — ancien 200_marseille_circo_1889_1902.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e200
-- ============================================================================
-- histgis — marseille.sql § 200 : les cinq circonscriptions
--           de Marseille de 1889 à 1902, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=200 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=200 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=200 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- LA SOURCE. Gaudillère, pages de Marseille, plan « 1889-1902 » (photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « Le 5ème canton était partagé selon la ligne : rue Bénédit,
-- boulevards C. Flammarion, Cassini, du Jardin Zoologique. La partie située au
-- Nord constituait avec le 4ème canton la 2ème circonscription ; celle située
-- au Sud était réunie avec le 2ème canton dans la 3ème circonscription. Cf. A.
-- Préf. du 2-9-1889 et carte A.D., dossier III M 31. » Les traits épais du plan
-- (cantons de 1886-1901, `21387#1313` à `#1320`) :
--
--   Marseille-1  1er et 3e cantons
--   Marseille-2  4e canton et partie nord du 5e
--   Marseille-3  2e canton et partie sud du 5e
--   Marseille-4  6e et 8e cantons (trait fin entre eux ; Allauch,
--                Plan-de-Cuques et les communes de l'est, déjà en base)
--   Marseille-5  7e canton (Aubagne, La Ciotat, Roquevaire, déjà en base)
--
-- LE MODÈLE : celui de `189` et `199`. Cinq FRACTIONS de la commune
-- (`21387#89-1` à `#89-5`, géométrie partagée copiée de `21387#1313`), un
-- rattachement de niveau `circo` chacune. Lignes de niveau circo dans
-- `cartes/coupes_ville_circo.csv` (`13055-c89-…`) : les dix limites
-- cantonales en vigueur de 1886 à 1901 (même WKT) et la ligne Bénédit /
-- Flammarion / Cassini / Jardin-Zoologique. Une ancre par morceau cantonal.
--
-- La base mettait Marseille entière dans `U1380@1889` « Marseille (1-2-3-4-5) ».
-- Ce rattachement est retiré sur la fenêtre et gardé dans `p200_retire`. Trois
-- unités manquent et sont créées : `U1304@1889` à `U1306@1889`.
-- `U1307@1889` et `U1308@1889` existent.
--
-- UN SEUL PASSAGE, avant `98`. Un rejeu ne retire JAMAIS les fractions
-- (ON DELETE CASCADE des ancres) : seulement leurs rattachements.
--
-- Réversible, rejouable : `p200_trace`, `p200_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1889-01-01'
\set au '1902-01-01'

CREATE TABLE IF NOT EXISTS p200_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p200_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t200_frac;
CREATE TEMP TABLE t200_frac (atom_id text, unit_id text, nom text);
INSERT INTO t200_frac VALUES
  ('21387#89-1', 'U1304@1889', 'Marseille-1'), ('21387#89-2', 'U1305@1889', 'Marseille-2'),
  ('21387#89-3', 'U1306@1889', 'Marseille-3'), ('21387#89-4', 'U1307@1889', 'Marseille-4'),
  ('21387#89-5', 'U1308@1889', 'Marseille-5');

\if :{?defaire}
DELETE FROM membership m USING p200_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p200_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p200_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p200_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p200_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p200_retire;
DELETE FROM p200_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1889 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p200_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p200_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p200_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p200_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1307@1889', 'U1308@1889');
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : U1307@1889 et U1308@1889 (% sur 2)', n; END IF;
    -- Marseille-1 et -3 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1889', 'U1305@1889', 'U1306@1889')
       AND unit_id NOT IN (SELECT cle FROM p200_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304 à U1306@1889 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1889-01-01', '1902-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t200_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1889-1902', n; END IF;
    -- la mère : au plus son rattachement à U1380@1889
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1889-01-01', '1902-01-01')
       AND unit_id <> 'U1380@1889';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1889-1902', n; END IF;
    -- les quatre fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t200_frac)
       AND atom_id NOT IN (SELECT cle FROM p200_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#89-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t200_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p200_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1889,
           f.nom, false
      FROM t200_frac f
     WHERE f.unit_id IN ('U1304@1889', 'U1305@1889', 'U1306@1889')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t200_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t200_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t200_frac
    RETURNING membership_id)
INSERT INTO p200_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p200_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p200_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1889 du 13 au 1895-07-01 (attendu : U1304 à U1308 une fraction de Marseille chacune, U1380 vide)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1895-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 200
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 201 — ancien 201_marseille_circo_1902_1919.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e201
-- ============================================================================
-- histgis — marseille.sql § 201 : les six circonscriptions
--           de Marseille de 1902 à 1919, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=201 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=201 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=201 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- LA SOURCE. Gaudillère, Marseille, plan « 1902-1919 » (p. 161 ; photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « Huit cantons sont divisés », avec la ligne et le côté de chaque
-- partie (arrêté préfectoral du 9 avril 1902 ; limites au Bulletin municipal
-- officiel du 27 avril 1902). Les cantons sont ceux de 1901-1941
-- (`21387#1313` à `#1324`). Lecture du texte et du plan :
--
--   Marseille-1  3e canton ; 1er à l'ouest du cours Belsunce ; 4e à l'ouest
--                de la rue d'Aix
--   Marseille-2  5e canton ; 7e à l'ouest de la ligne Ivaldi / Cas / canal /
--                Merlan / vallon de la Femme-Morte
--   Marseille-3  1er à l'est de Belsunce ; 4e à l'est de la rue d'Aix ; 2e
--                au nord-est ; 6e à l'ouest de Cassini / Jardin-Zoologique ;
--                8e à l'ouest de la ligne Dormoy … Ferrari
--   Marseille-4  6e, 7e et 8e à l'est ; 12e au nord des boulevards de la
--                Valbarelle … de la Millière (communes de l'est déjà en base)
--   Marseille-5  11e canton ; 2e au sud-ouest ; 10e au sud-ouest de la ligne
--                D559 / Lachamp / De-Lattre / Michelet / Prado
--   Marseille-6  9e canton ; 2e au sud-est ; 10e au nord-est ; 12e au sud
--                (communes de l'est déjà en base)
--
-- LE MODÈLE : celui de `189`, `199`, `200`. Six FRACTIONS de la commune
-- (`21387#02-1` à `#02-6`, géométrie partagée copiée de `21387#1313`), un
-- rattachement de niveau `circo` chacune. Lignes de niveau circo dans
-- `cartes/coupes_ville_circo.csv` (`13055-c02-…`) : les quatorze limites
-- cantonales en vigueur en 1901-1941 (même WKT, les bouts des partages
-- insérés comme sommets) et huit lignes de partage (`13055-c02-p…`). Une ancre
-- par morceau cantonal (21 ancres).
--
-- La base mettait Marseille entière dans `U1380@1902` « Marseille
-- (1-2-3-4-5-6) ». Ce rattachement est retiré sur la fenêtre et gardé dans
-- `p201_retire`. Quatre unités manquent et sont créées : `U1304@1902`,
-- `U1305@1902`, `U1306@1902`, `U1308@1902`. `U1307@1902` et `U1309@1902`
-- existent.
--
-- UN SEUL PASSAGE, avant `98`. Un rejeu ne retire JAMAIS les fractions
-- (ON DELETE CASCADE des ancres) : seulement leurs rattachements.
--
-- Allauch et Plan-de-Cuques, que la base mettait dans `U1381@1902` (unité
-- sans nom), passent dans Marseille-4 `U1307@1902` (16 décembre 2026).
--
-- Réversible, rejouable : `p201_trace`, `p201_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1902-01-01'
\set au '1919-01-01'

CREATE TABLE IF NOT EXISTS p201_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p201_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t201_frac;
CREATE TEMP TABLE t201_frac (atom_id text, unit_id text, nom text);
INSERT INTO t201_frac VALUES
  ('21387#02-1', 'U1304@1902', 'Marseille-1'), ('21387#02-2', 'U1305@1902', 'Marseille-2'),
  ('21387#02-3', 'U1306@1902', 'Marseille-3'), ('21387#02-4', 'U1307@1902', 'Marseille-4'),
  ('21387#02-5', 'U1308@1902', 'Marseille-5'), ('21387#02-6', 'U1309@1902', 'Marseille-6');

\if :{?defaire}
DELETE FROM membership m USING p201_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p201_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p201_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p201_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p201_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p201_retire;
DELETE FROM p201_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1902 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p201_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p201_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p201_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p201_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1307@1902', 'U1309@1902');
    IF n <> 2 THEN RAISE EXCEPTION 'PRÉREQUIS : U1307@1902 et U1309@1902 (% sur 2)', n; END IF;
    -- Marseille-1, -2, -3 et -5 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1902', 'U1305@1902', 'U1306@1902', 'U1308@1902')
       AND unit_id NOT IN (SELECT cle FROM p201_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304, U1305, U1306, U1308@1902 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1902-01-01', '1919-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t201_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1902-1919', n; END IF;
    -- la mère : au plus son rattachement à U1380@1902
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1902-01-01', '1919-01-01')
       AND unit_id <> 'U1380@1902';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1902-1919', n; END IF;
    -- les six fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t201_frac)
       AND atom_id NOT IN (SELECT cle FROM p201_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#02-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t201_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p201_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1902,
           f.nom, false
      FROM t201_frac f
     WHERE f.unit_id IN ('U1304@1902', 'U1305@1902', 'U1306@1902', 'U1308@1902')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p201_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t201_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p201_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t201_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t201_frac
    RETURNING membership_id)
INSERT INTO p201_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- Allauch (447) et Plan-de-Cuques (27027) : la base les mettait dans
-- `U1381@1902`, unité sans nom ; le plan de Gaudillère les met dans Marseille-4,
-- comme en 1889 (décision d'Adrien, 16 décembre 2026).
WITH del AS (
    DELETE FROM membership m
     WHERE m.unit_id = 'U1381@1902' AND m.niveau = 'circo' AND m.atom_id IN ('447', '27027')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p201_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT a, 'U1307@1902', 'circo', :'du', :'au' FROM (VALUES ('447'), ('27027')) v(a)
    RETURNING membership_id)
INSERT INTO p201_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p201_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p201_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1902 du 13 au 1910-07-01 (attendu : U1304 à U1309 une fraction de Marseille chacune, U1307 avec Allauch et Plan-de-Cuques, U1380 et U1381 vides)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1910-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 201
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 202 — ancien 202_marseille_circo_1928_1940.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e202
-- ============================================================================
-- histgis — marseille.sql § 202 : les huit circonscriptions
--           de Marseille de 1928 à 1940, par fractions de la commune
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=202 -f sql/marseille.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=202 -f sql/marseille.sql
--   psql -d histgis -1 -v defaire=1 -v etape=202 -f sql/marseille.sql
--   puis : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- LA SOURCE. Gaudillère, Marseille, plan « 1928-1940 » (p. 162 ; photo
-- d'Adrien du 14 décembre 2026 ; `docs/gaudillere/marseille_complet.md`) et sa
-- légende : « Onze cantons sont divisés », chaque ligne avec les deux
-- circonscriptions qu'elle sépare. Cantons de 1901-1941 (`21387#1313` à
-- `#1324`). De 1919 à 1927, scrutin de liste départemental : rien à couper.
-- Lecture du texte et du plan :
--
--   Marseille-1  3e ; 1er à l'ouest du cours Belsunce ; 2e au nord-ouest
--                (ouest de la rue Fort-Notre-Dame) ; 11e au nord (Pharo,
--                Catalans, au nord de la ligne Corse … Vallon-des-Auffes)
--   Marseille-2  5e au nord-est (bd National … ruisseau des Aygalades) ;
--                7e à l'ouest (chemin de fer, Commanderie, vallon des Peyrards)
--   Marseille-3  4e à l'ouest de la rue d'Aix ; 5e au sud-ouest
--   Marseille-4  1er et 4e à l'est ; 2e au nord-est (Aubagne, Estelle,
--                Grignan, Paradis, Dragon, Berlioz) ; 6e et 8e à l'ouest
--   Marseille-5  7e à l'est ; 12e au nord (communes du nord-est en base)
--   Marseille-6  6e et 8e à l'est ; 9e au nord (Sète, Lauze, Capelette,
--                Jean-Moulin) ; 12e au sud (communes de l'est en base)
--   Marseille-7  2e au centre ; 10e à l'ouest (Prado … Parangon) ; 11e au sud
--   Marseille-8  9e au sud ; 10e à l'est (communes de l'est en base)
--
-- LE MODÈLE : celui de `199` à `201`. Huit FRACTIONS de la commune
-- (`21387#28-1` à `#28-8`, géométrie partagée copiée de `21387#1313`), un
-- rattachement de niveau `circo` chacune. Lignes de niveau circo dans
-- `cartes/coupes_ville_circo.csv` (`13055-c28-…`) : les quatorze limites
-- cantonales de 1901-1941 (bouts des partages insérés comme sommets) et dix
-- lignes de partage (`13055-c28-p…`). Une ancre par morceau (24 ancres).
--
-- La base mettait Marseille entière dans `U1380@1928` « Marseille
-- (1-2-3-4-5-6-7-8) ». Ce rattachement est retiré sur la fenêtre et gardé dans
-- `p202_retire`. Cinq unités manquent et sont créées : `U1304@1928` à
-- `U1307@1928` et `U1310@1928`. `U1308`, `U1309` et `U1311@1928` existent.
--
-- UN SEUL PASSAGE, avant `98`. Un rejeu ne retire JAMAIS les fractions
-- (ON DELETE CASCADE des ancres) : seulement leurs rattachements.
--
-- Allauch et Plan-de-Cuques, que la base mettait dans `U1381@1928` (unité
-- sans nom), passent dans Marseille-5 `U1308@1928` (16 décembre 2026).
--
-- Réversible, rejouable : `p202_trace`, `p202_retire`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\set du '1928-01-01'
\set au '1941-01-01'

CREATE TABLE IF NOT EXISTS p202_trace (
    quoi text NOT NULL,           -- 'unit' | 'atom' | 'membership'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p202_retire (
    atom_id    text NOT NULL,
    unit_id    text NOT NULL,
    niveau     text NOT NULL,
    valid_from date NOT NULL,
    valid_to   date,
    retire     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (atom_id, unit_id, niveau, valid_from)
);

DROP TABLE IF EXISTS t202_frac;
CREATE TEMP TABLE t202_frac (atom_id text, unit_id text, nom text);
INSERT INTO t202_frac VALUES
  ('21387#28-1', 'U1304@1928', 'Marseille-1'), ('21387#28-2', 'U1305@1928', 'Marseille-2'),
  ('21387#28-3', 'U1306@1928', 'Marseille-3'), ('21387#28-4', 'U1307@1928', 'Marseille-4'),
  ('21387#28-5', 'U1308@1928', 'Marseille-5'), ('21387#28-6', 'U1309@1928', 'Marseille-6'),
  ('21387#28-7', 'U1310@1928', 'Marseille-7'), ('21387#28-8', 'U1311@1928', 'Marseille-8');

\if :{?defaire}
DELETE FROM membership m USING p202_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p202_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM unit_version v USING p202_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM unit u USING p202_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT r.atom_id, r.unit_id, r.niveau, r.valid_from, r.valid_to FROM p202_retire r
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                      AND m.niveau = r.niveau AND m.valid_from = r.valid_from);
DELETE FROM p202_retire;
DELETE FROM p202_trace;
\echo '=== Trace rembobinée, rattachement de Marseille entière à U1380@1928 rendu.'
\elif :{?appliquer}
DELETE FROM membership m USING p202_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM p202_trace WHERE quoi = 'membership';
\echo '=== Rattachements du passage précédent retirés ; unités et fractions gardées.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ posée.'
SELECT quoi, count(*) FROM p202_trace GROUP BY 1;
SELECT 'retirés' quoi, count(*) FROM p202_retire;
\endif

\if :{?defaire}
\echo '=== Défait. Rejouer 98 sous appliquer.'
\else

DO $$
DECLARE n int;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '21387#1313' AND partagee) THEN
        RAISE EXCEPTION 'PRÉREQUIS : 21387#1313 et sa géométrie partagée absents.';
    END IF;
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1308@1928', 'U1309@1928', 'U1311@1928');
    IF n <> 3 THEN RAISE EXCEPTION 'PRÉREQUIS : U1308, U1309 et U1311@1928 (% sur 3)', n; END IF;
    -- Marseille-1 à -4 et -7 : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM unit WHERE unit_id IN ('U1304@1928', 'U1305@1928', 'U1306@1928', 'U1307@1928', 'U1310@1928')
       AND unit_id NOT IN (SELECT cle FROM p202_trace WHERE quoi = 'unit');
    IF n > 0 THEN RAISE EXCEPTION '% unité(s) U1304 à U1307, U1310@1928 existent hors trace', n; END IF;
    -- aucune fraction de Marseille n'a de circonscription sur la fenêtre
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE a.cassini = '21387' AND a.atom_id <> '21387' AND m.niveau = 'circo'
       AND m.periode && daterange('1928-01-01', '1941-01-01')
       AND m.atom_id NOT IN (SELECT atom_id FROM t202_frac);
    IF n > 0 THEN RAISE EXCEPTION 'MARSEILLE A DÉJÀ % RATTACHEMENT(S) DE FRACTION EN CIRCO 1928-1940', n; END IF;
    -- la mère : au plus son rattachement à U1380@1928
    SELECT count(*) INTO n FROM membership
     WHERE atom_id = '21387' AND niveau = 'circo' AND periode && daterange('1928-01-01', '1941-01-01')
       AND unit_id <> 'U1380@1928';
    IF n > 0 THEN RAISE EXCEPTION 'Marseille entière a % autre(s) rattachement(s) de circo 1928-1940', n; END IF;
    -- les huit fractions : absentes, ou posées par ce fichier
    SELECT count(*) INTO n FROM atom WHERE atom_id IN (SELECT atom_id FROM t202_frac)
       AND atom_id NOT IN (SELECT cle FROM p202_trace WHERE quoi = 'atom');
    IF n > 0 THEN RAISE EXCEPTION '% fraction(s) 21387#28-… existent hors trace', n; END IF;
END $$;

\echo '=== Rattachement de Marseille entière à retirer (attendu : 1 au premier passage, 0 ensuite)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
 WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au');

\echo '=== Ce qui sera posé'
SELECT f.atom_id, f.unit_id, f.nom, u.unit_id IS NOT NULL AS unite_existe
  FROM t202_frac f LEFT JOIN unit u ON u.unit_id = f.unit_id ORDER BY 1;

\if :{?appliquer}
WITH del AS (
    DELETE FROM membership m
     WHERE m.atom_id = '21387' AND m.niveau = 'circo' AND m.periode && daterange(:'du', :'au')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p202_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
    SELECT f.unit_id, 'circo', '13', substr(split_part(f.unit_id, '@', 1), 2), 'uninominal', 1928,
           f.nom, false
      FROM t202_frac f
     WHERE f.unit_id IN ('U1304@1928', 'U1305@1928', 'U1306@1928', 'U1307@1928', 'U1310@1928')
       AND NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = f.unit_id)
    RETURNING unit_id, nom)
, v AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, :'du', :'au' FROM ins RETURNING unit_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'unit', unit_id FROM v;

WITH ins AS (
    INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
    SELECT atom_id, '21387', true, '13055' FROM t202_frac f
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT f.atom_id, g.geom, g.source, true
  FROM t202_frac f CROSS JOIN atom_geom g
 WHERE g.atom_id = '21387#1313'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id);

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', :'du', :'au' FROM t202_frac
    RETURNING membership_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

-- Allauch (447) et Plan-de-Cuques (27027) : la base les mettait dans
-- `U1381@1928`, unité sans nom ; elles touchent le 12e nord et le 7e est, qui
-- sont à Marseille-5, et passent à `U1308@1928` (décision d'Adrien, 16 décembre
-- 2026). Les périodes de la base sont gardées telles quelles (Plan-de-Cuques :
-- 1928-1937, puis 1937-1941).
WITH del AS (
    DELETE FROM membership m
     WHERE m.unit_id = 'U1381@1928' AND m.niveau = 'circo' AND m.atom_id IN ('447', '27027')
    RETURNING atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p202_retire (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM del
ON CONFLICT (atom_id, unit_id, niveau, valid_from) DO NOTHING;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT r.atom_id, 'U1308@1928', 'circo', r.valid_from, r.valid_to
      FROM p202_retire r
     WHERE r.unit_id = 'U1381@1928' AND r.atom_id IN ('447', '27027')
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = r.atom_id
                       AND m.unit_id = 'U1308@1928' AND m.niveau = 'circo' AND m.valid_from = r.valid_from)
    RETURNING membership_id)
INSERT INTO p202_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

ANALYZE atom; ANALYZE atom_geom; ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p202_trace GROUP BY 1 UNION ALL SELECT 'retirés', count(*) FROM p202_retire ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : les circonscriptions de 1928 du 13 au 1932-07-01 (attendu : U1304 à U1311 une fraction de Marseille chacune, U1308 avec Allauch et Plan-de-Cuques, U1380 et U1381 vides)'
SELECT m.unit_id, u.nom, count(*) atomes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '21387%') marseille
  FROM membership m JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
 WHERE u.dep = '13' AND m.niveau = 'circo' AND m.periode @> DATE '1932-07-01'
 GROUP BY 1, 2 ORDER BY 1;

\endif
-- fin du § 202
\endif
