-- ============================================================================
-- histgis — 197_etang_de_berre.sql : l'étang de Berre n'est le sol d'aucune
--           commune ; la partition ne le donne plus à Berre-l'Étang de 1992
--           à 2012
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/197_etang_de_berre.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/197_etang_de_berre.sql
--   psql -d histgis -1 -v defaire=1 -f sql/197_etang_de_berre.sql
--
-- Signalé par Adrien le 14 décembre 2026 (« enlever l'étang de Berre de 1992
-- à 2012 »). Le JOURNAL du 12 décembre l'avait noté : « blanc jusqu'en 1991
-- et couvert ensuite. Aucun polygone source, ANR ou GEOFLA, ne le contient :
-- sa présence tardive vient de la partition (`84`) ».
--
-- LE MÉCANISME, mesuré sur `partition_un_dep(…, '13')` :
--   * 1990 : l'étang touche la mer par le chenal de Caronte. Le treillis ne
--     ferme pas un trou ouvert : pas de face, la carte est blanche ;
--   * 1995 : Martigues (21437#1325, #1350) et Istres (17661#1311, #1349) sont
--     en fractions du 22 mars 1992 au 1er janvier 2013. Une fraction n'a pas
--     d'ANR à elle et tombe sur son repli GEOFLA ; celui de Martigues
--     (75,2 km², d'un seul tenant) enjambe le chenal. L'étang devient une face
--     fermée de 154,8 km², orpheline, que le comblement (§ e de `84`) donne
--     d'un bloc au voisin de plus long bord : Berre-l'Étang (3843), 43,8 km²
--     dessinés sur 198,6.
-- C'est la SEULE face comblée du département en 1995 qu'aucun polygone ANR
-- d'aucune date ni aucun polygone GEOFLA ne couvre ; les autres (≤ 0,45 km²)
-- sont des lisières entre sources.
--
-- LE REMÈDE. `84` lit désormais `plan_eau` : une face orpheline dont le point
-- intérieur y tombe reste blanche (motif `eau`). Ce fichier y pose l'étang,
-- pris tel que le treillis le ferme en 1995 — la face même qui était comblée.
-- Il n'écrit rien d'autre : `membership`, `atom_geom`, `atom_geom_anr`
-- intacts. Avant 1992 rien ne change (pas de face). Après, l'étang est blanc
-- aux deux niveaux, canton et circonscription.
--
-- Garde : on refuse si la face qui porte le point de l'étang n'a plus
-- 154,8 km² (± 1), ou si un polygone source la couvre.
--
-- Prérequis : `84` du 14 décembre 2026 ou après (table `plan_eau`, motif
-- `eau`). Réversible : `p197_trace`. Rejouable. À jouer AVANT tout export du
-- 13 ; l'export de 1992-2012 est à refaire après.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

DO $$
BEGIN
    IF to_regclass('histgis.plan_eau') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : plan_eau absente — rejouer sql/84_carte_partition.sql (14 décembre 2026 ou après) puis 99.';
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS p197_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM plan_eau e USING p197_trace t
 WHERE t.quoi = 'plan_eau' AND t.cle = e.nom;
TRUNCATE p197_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, cle, pose FROM p197_trace ORDER BY 1, 2;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Le treillis du 13 en 1995. Ses tables sont ON COMMIT DROP : on les lit dans
-- le même bloc que l'appel, qui tient en une transaction avec ou sans `-1`.
DROP TABLE IF EXISTS t197_etang;
DO $$
BEGIN
    PERFORM count(*) FROM partition_un_dep('1995-01-01', '13');
    CREATE TEMP TABLE t197_etang AS
    WITH centre AS (SELECT ST_Transform(ST_SetSRID(ST_Point(5.12, 43.47), 4326), 2154) AS g)
    SELECT f.fid, f.pid, f.motif, ST_Multi(f.geom)::geometry(MultiPolygon, 2154) AS geom,
           ST_Area(f.geom) / 1e6 AS km2,
           EXISTS (SELECT 1 FROM atom_geom_anr a WHERE a.geom && f.geom AND ST_Intersects(a.geom, f.pt)) AS anr,
           EXISTS (SELECT 1 FROM atom_geom a WHERE a.geom && f.geom AND ST_Intersects(a.geom, f.pt)) AS geofla
    FROM   t84_face f, centre c
    WHERE  ST_Intersects(f.geom, c.g);
END $$;

\echo '=== La face qui porte l''étang en 1995 (attendu : 1 face, ≈ 154,8 km², ni ANR ni GEOFLA)'
SELECT fid, pid, motif, round(km2::numeric, 3) AS km2, anr, geofla FROM t197_etang;

DO $$
DECLARE n int; a numeric;
BEGIN
    SELECT count(*), max(km2) INTO n, a FROM t197_etang;
    IF n <> 1 THEN RAISE EXCEPTION 'ATTENDU : une seule face au centre de l''étang, trouvé %', n; END IF;
    IF a NOT BETWEEN 153.8 AND 155.8 THEN
        RAISE EXCEPTION 'ATTENDU : 154,8 km² (mesure du 14 décembre 2026), trouvé %', round(a, 3);
    END IF;
    IF EXISTS (SELECT 1 FROM t197_etang WHERE anr OR geofla) THEN
        RAISE EXCEPTION 'UN POLYGONE SOURCE COUVRE LA FACE : ce n''est plus un trou, ne rien poser';
    END IF;
END $$;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO plan_eau (nom, geom, note)
    SELECT 'etang_de_berre', geom,
           'Face fermée du treillis de 84, 13, 1995-01-01 : couverte par aucun polygone ANR ni GEOFLA (197, 14 décembre 2026).'
    FROM   t197_etang
    ON CONFLICT (nom) DO NOTHING
    RETURNING nom)
INSERT INTO p197_trace (quoi, cle) SELECT 'plan_eau', nom FROM ins;
\echo '=== Trace'
SELECT quoi, cle FROM p197_trace;
\endif

\endif
