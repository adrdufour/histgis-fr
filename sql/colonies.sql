-- ============================================================================
-- histgis — colonies.sql § 302 : l'Algérie (1945-1962), le Cameroun et Madagascar (1945-1958)
--
--   psql -d histgis -v etape=302 -f sql/colonies.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=302 -f sql/colonies.sql
--   psql -d histgis -1 -v defaire=1 -v etape=302 -f sql/colonies.sql
--
-- POSÉ dans `histgis` le 25 décembre 2026, accord d'Adrien : 1 956 communes, 51 unités, 9 450 rattachements.
-- `-1 -v appliquer=1` retire d'abord la version en place, par sa trace. PAS dans
-- `rejouer_apres_rebuild.sh` : après un rebuild, le rejouer à la main.
-- `cartes/export_web.py` exporte tout territoire présent dans `om_atom` :
-- ces territoires entrent donc dans tout export sans liste.
--
-- SOURCES
-- * 1946-1955 : décret 46-2199 du 11 octobre 1946, JO du 12, p. 8641.
-- * 1958-1962 : ordonnances 58-964 et 58-965 du 16 octobre 1958, JO du 17,
--   p. 9503-9505 (image relue) ; Maison-Blanche ajoutée à Alger-Banlieue par le
--   rectificatif du JO du 19, p. 9567 (lu).
-- * Communes des arrondissements : décret 57-604 du 20 mai 1957, JO du 21.
-- * 1945 : décret du 17 août 1945, JO du 19, p. 5171-5172, art. 4 : les régions proprement sahariennes sont
--   hors de toute circonscription, `circo_1945` y est vide.
-- * Cameroun, 2e collège : décrets 46-2191 (JO 11 oct. 1946, p. 8622) et 51-597 (JO 25 mai 1951, p. 5451).
-- * Madagascar, 1946-1958 : décret 46-2191, même page ; numéros du 2e collège : JO 8 oct. 1946, p. 8498.
--   1945 : décret non trouvé. Limites du 1er collège de 1946 pour les deux collèges : d'après Wikipédia, celui-ci garde
--   les deux circonscriptions des Constituantes, « Centre et Est » et « Ouest et Sud ». SUPPOSÉ. Comores : absentes.
-- * Trame : communes d'aujourd'hui (OCHA), par `sql/charger_colonies.sh`.
--
-- DEUX COLLÈGES, 1945-1955 (Cameroun, Madagascar : 1958). Adrien veut les montrer tous les
-- deux (25 décembre 2026). Le 2e, le plus divisé, est au niveau `circo`, comme
-- le collège unique de 1958 ; le 1er est au niveau `circo_1er`, ajouté ici aux
-- deux CHECK. L'exclusion porte sur (commune, niveau, période) : ils coexistent.
-- L'export écrit le 1er collège sous la clé `x1`, l'autre sous `x`.
--
-- SIÈGES : colonne `om_unit.sieges`, ajoutée ici, vide pour les autres îles.
--
-- RATTACHEMENTS : `circo/colonies_rattachement.csv`, écrit par
-- `circo/rattacher_colonies.py`, qui dit d'où vient chacun (colonne `mode`).
--
-- Réversible, rejouable. Après `outremer.sql § 40`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;
SELECT coalesce(:'etape', '') = '302' AS _e302 \gset
\if :_e302
\else
DO $$ BEGIN RAISE EXCEPTION 'colonies.sql : étape attendue -v etape=302'; END $$;
\endif

\if :{?defaire}
\set retirer 1
\endif
\if :{?appliquer}
\set retirer 1
\endif
-- À blanc, la trace est TEMPORAIRE si la vraie n'existe pas : rien ne reste en base.
\if :{?retirer}
CREATE TABLE IF NOT EXISTS om_colonies_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose_le timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
\else
SELECT to_regclass('histgis.om_colonies_trace') IS NULL AS _sans_trace \gset
\if :_sans_trace
CREATE TEMP TABLE om_colonies_trace (quoi text, cle text);
\endif
\endif
\if :{?retirer}
DELETE FROM om_membership m USING om_colonies_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.om_membership_id::text
   AND m.unit_id ~ '^(DZA|CMR|MDG)-';      -- une trace périmée (§ 40 rejoué) ne vise personne d'autre
DELETE FROM om_unit_version v USING om_colonies_trace t WHERE t.quoi = 'unit' AND t.cle = v.unit_id;
DELETE FROM om_unit u USING om_colonies_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
DO $$
DECLARE n bigint;
BEGIN
    -- `om_atom` cascade : ne rien emporter qu'une autre étape aurait posé dessus
    SELECT count(*) INTO n FROM om_membership m
      JOIN om_colonies_trace t ON t.quoi = 'atom' AND t.cle = m.atom_id;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) d''une autre étape sur ces communes.', n; END IF;
END $$;
DELETE FROM om_atom_geom g USING om_colonies_trace t WHERE t.quoi = 'atom' AND t.cle = g.atom_id;
DELETE FROM om_atom a USING om_colonies_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;
DELETE FROM om_colonies_trace;
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM om_unit WHERE niveau = 'circo_1er') THEN
        RAISE EXCEPTION 'des unités circo_1er d''une autre étape existent : les retirer d''abord.';
    END IF;
END $$;
ALTER TABLE om_unit DROP CONSTRAINT om_unit_niveau_check;
ALTER TABLE om_unit ADD CONSTRAINT om_unit_niveau_check
    CHECK (niveau = ANY (ARRAY['canton'::text, 'circo'::text]));
ALTER TABLE om_membership DROP CONSTRAINT om_membership_niveau_check;
ALTER TABLE om_membership ADD CONSTRAINT om_membership_niveau_check
    CHECK (niveau = ANY (ARRAY['canton'::text, 'circo'::text]));
ALTER TABLE om_unit DROP COLUMN IF EXISTS sieges;
ALTER TABLE om_atom_geom DROP CONSTRAINT om_atom_geom_source_check;
ALTER TABLE om_atom_geom ADD CONSTRAINT om_atom_geom_source_check
    CHECK (source = ANY (ARRAY['geofla2015'::text, 'ispf2021'::text, 'gnc2024'::text]));
\endif

\if :{?defaire}
DROP TABLE om_colonies_trace;
\echo '=== Algérie, Cameroun et Madagascar : retirés. ==='
\else
DROP TABLE IF EXISTS t302_src, t302_nom, t302_pose;
CREATE TEMP TABLE t302_src (atom_id text PRIMARY KEY, dep text, pcode text UNIQUE, nom text,
    division_actuelle text, nom_1957 text, arrondissement_1957 text, mode text,
    departement text, circo_1945 text, circo_1946 text, circo_1951 text, circo_1958 text);
\copy t302_src FROM 'circo/colonies_rattachement.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE t302_nom (seg int, circo text, code text, nom text, sieges int,
                            niveau text DEFAULT 'circo');
INSERT INTO t302_nom VALUES
(1945, 'Alger',       'DZA-1ER-ALG', 'Alger (1er collège)', 5, 'circo_1er'),
(1945, 'Oran',        'DZA-1ER-ORA', 'Oran (1er collège)', 5, 'circo_1er'),
(1945, 'Constantine', 'DZA-1ER-CON', 'Constantine (1er collège)', 3, 'circo_1er'),
(1945, 'Cameroun',    'CMR-1ER-T',   'Cameroun (1er collège)', 1, 'circo_1er'),
(1946, 'Alger',       'DZA-1ER-ALG', 'Alger (1er collège)', 6, 'circo_1er'),
(1946, 'Oran',        'DZA-1ER-ORA', 'Oran (1er collège)', 5, 'circo_1er'),
(1946, 'Constantine', 'DZA-1ER-CON', 'Constantine (1er collège)', 4, 'circo_1er'),
(1946, 'Cameroun',    'CMR-1ER-T',   'Cameroun (1er collège)', 1, 'circo_1er'),
(1945, 'Centre et Est', 'MDG-1ER-01', 'Madagascar, 1re circonscription, Centre et Est (1er collège)', 1, 'circo_1er'),
(1945, 'Ouest et Sud',  'MDG-1ER-02', 'Madagascar, 2e circonscription, Ouest et Sud (1er collège)', 1, 'circo_1er'),
(1946, 'Centre et Est', 'MDG-1ER-01', 'Madagascar, 1re circonscription (1er collège)', 1, 'circo_1er'),
(1946, 'Ouest et Sud',  'MDG-1ER-02', 'Madagascar, 2e circonscription (1er collège)', 1, 'circo_1er');
INSERT INTO t302_nom (seg, circo, code, nom, sieges) VALUES
(1945, 'Alger',         'DZA-ALG', 'Alger (2e collège)', 4),
(1945, 'Oran',          'DZA-ORA', 'Oran (2e collège)', 3),
(1945, 'Constantine',   'DZA-CON', 'Constantine (2e collège)', 6),
(1945, 'Cameroun',      'CMR-T',   'Cameroun (2e collège)', 1),
(1946, 'Nord',          'CMR-N',   'Cameroun Nord (2e collège)', 1),
(1946, 'Sud',           'CMR-S',   'Cameroun Sud (2e collège)', 1),
(1951, '1',             'CMR-01',  'Cameroun, 1re circonscription (2e collège)', 1),
(1951, '2',             'CMR-02',  'Cameroun, 2e circonscription (2e collège)', 1),
(1951, '3',             'CMR-03',  'Cameroun, 3e circonscription (2e collège)', 1),
(1945, 'Centre et Est', 'MDG-01',  'Madagascar, 1re circonscription, Centre et Est (2e collège)', 1),
(1945, 'Ouest et Sud',  'MDG-02',  'Madagascar, 2e circonscription, Ouest et Sud (2e collège)', 1),
(1946, 'Centre',        'MDG-01',  'Madagascar, 1re circonscription, Centre (2e collège)', 1),
(1946, 'Est',           'MDG-02',  'Madagascar, 2e circonscription, Est (2e collège)', 1),
(1946, 'Ouest',         'MDG-03',  'Madagascar, 3e circonscription, Ouest (2e collège)', 1),
(1946, 'Alger',         'DZA-ALG', 'Alger (2e collège)', 5),
(1946, 'Oran',          'DZA-ORA', 'Oran (2e collège)', 3),
(1946, 'Constantine-1', 'DZA-C01', 'Constantine, 1re circonscription (2e collège)', 2),
(1946, 'Constantine-2', 'DZA-C02', 'Constantine, 2e circonscription (2e collège)', 3),
(1946, 'Constantine-3', 'DZA-C03', 'Constantine, 3e circonscription (2e collège)', 2),
(1958, '1',  'DZA-01', 'Alger-Ville', 4),      (1958, '2',  'DZA-02', 'Alger-Banlieue', 4),
(1958, '3',  'DZA-03', 'Blida', 3),            (1958, '4',  'DZA-04', 'Médéa', 4),
(1958, '5',  'DZA-05', 'Orléansville', 4),     (1958, '6',  'DZA-06', 'Tizi-Ouzou', 5),
(1958, '7',  'DZA-07', 'Oran-Ville', 3),       (1958, '8',  'DZA-08', 'Oran-Campagne', 4),
(1958, '9',  'DZA-09', 'Tlemcen', 3),          (1958, '10', 'DZA-10', 'Mostaganem', 2),
(1958, '11', 'DZA-11', 'Mascara', 4),          (1958, '12', 'DZA-12', 'Tiaret', 3),
(1958, '13', 'DZA-13', 'Constantine', 4),      (1958, '14', 'DZA-14', 'Philippeville', 4),
(1958, '15', 'DZA-15', 'Batna', 4),            (1958, '16', 'DZA-16', 'Bône', 4),
(1958, '17', 'DZA-17', 'Sétif', 4),            (1958, '18', 'DZA-18', 'Bougie', 4),
(1958, 'OAS', 'DZA-OAS', 'Oasis', 3),          (1958, 'SAO', 'DZA-SAO', 'Saoura', 1);

-- Le 1er collège vote par département entier (ou territoire) ; en 1945, `circo_1945`, vide au Sahara.
CREATE TEMP TABLE t302_pose AS
SELECT s.atom_id, s.dep, p.niveau, p.seg, p.du, p.au, x.circo, n.code, n.nom, n.sieges,
       n.code || '@' || p.seg AS unit_id,
       CASE WHEN n.sieges > 1 OR p.seg = 1958 THEN 'liste' ELSE 'uninominal' END AS regime
  FROM t302_src s
  JOIN (VALUES ('DZA', 'circo',     1945, date '1945-10-21', date '1946-11-10'),
               ('DZA', 'circo',     1946, date '1946-11-10', date '1955-12-02'),
               ('DZA', 'circo',     1958, date '1958-11-30', date '1962-07-03'),
               ('DZA', 'circo_1er', 1945, date '1945-10-21', date '1946-11-10'),
               ('DZA', 'circo_1er', 1946, date '1946-11-10', date '1955-12-02'),
               ('CMR', 'circo',     1945, date '1945-10-21', date '1946-11-10'),
               ('CMR', 'circo',     1946, date '1946-11-10', date '1951-06-17'),
               ('CMR', 'circo',     1951, date '1951-06-17', date '1958-12-08'),
               ('CMR', 'circo_1er', 1945, date '1945-10-21', date '1946-11-10'),
               ('CMR', 'circo_1er', 1946, date '1946-11-10', date '1958-12-08'),
               ('MDG', 'circo',     1945, date '1945-10-21', date '1946-11-10'),
               ('MDG', 'circo',     1946, date '1946-11-10', date '1958-12-08'),
               ('MDG', 'circo_1er', 1945, date '1945-10-21', date '1946-11-10'),
               ('MDG', 'circo_1er', 1946, date '1946-11-10', date '1958-12-08')
       ) p(dep, niveau, seg, du, au) ON p.dep = s.dep
  CROSS JOIN LATERAL (SELECT CASE WHEN p.seg = 1945 THEN s.circo_1945
                                  WHEN p.niveau = 'circo_1er' THEN s.departement
                                  WHEN p.seg = 1946 THEN s.circo_1946
                                  WHEN p.seg = 1951 THEN s.circo_1951
                                  ELSE s.circo_1958 END AS circo) x
  LEFT JOIN t302_nom n ON n.seg = p.seg AND n.circo = x.circo AND n.niveau = p.niveau
 WHERE NOT (p.seg = 1945 AND s.dep = 'DZA' AND x.circo IS NULL);

\echo '=== 1. Ce qui sera posé ==='
SELECT dep, niveau, seg, du, au, count(DISTINCT atom_id) AS communes, count(*) AS rattachements,
       count(DISTINCT unit_id) AS unites
  FROM t302_pose GROUP BY 1, 2, 3, 4, 5 ORDER BY 1, 2, 3;

DO $$
DECLARE n bigint;
BEGIN
    SELECT count(*) INTO n FROM t302_pose WHERE unit_id IS NULL;
    IF n > 0 THEN RAISE EXCEPTION '% rattachement(s) à une circonscription inconnue.', n; END IF;
    SELECT count(*) INTO n FROM t302_nom x WHERE NOT EXISTS (SELECT 1 FROM t302_pose p WHERE p.unit_id = x.code || '@' || x.seg);
    IF n > 0 THEN RAISE EXCEPTION '% circonscription(s) sans commune.', n; END IF;
    SELECT count(*) INTO n FROM t302_src s
      FULL JOIN (SELECT adm2_pcode AS pcode FROM om_dza_src
                 UNION ALL SELECT adm3_pcode FROM om_cmr_src WHERE NOT sous_mandat_britannique
                 UNION ALL SELECT adm2_pcode FROM om_mdg_src) o USING (pcode)
     WHERE s.atom_id IS NULL OR o.pcode IS NULL;
    IF n > 0 THEN RAISE EXCEPTION '% commune(s) absente(s) du CSV ou de la trame.', n; END IF;
    SELECT count(*) INTO n FROM t302_src WHERE dep = 'DZA' AND circo_1945 IS NULL;
    IF n <> 105 THEN RAISE EXCEPTION '% communes hors circonscription en 1945, 105 attendues.', n; END IF;
    IF (SELECT array_agg(s ORDER BY niveau, seg) FROM (SELECT niveau, seg, sum(sieges) s FROM t302_nom
         WHERE code LIKE 'DZA%' GROUP BY 1, 2) q) <> ARRAY[13, 15, 71, 13, 15]::bigint[]
    THEN RAISE EXCEPTION 'sièges : 13, 15 et 67 + 4, puis 13 et 15 au 1er collège, attendus.'; END IF;
    -- une circonscription du 2e collège tient dans un seul département (Madagascar : l'Est est sur les deux du 1er)
    SELECT count(*) INTO n FROM (SELECT 1 FROM t302_pose a JOIN t302_pose b
        ON b.atom_id = a.atom_id AND b.seg = a.seg AND b.niveau = 'circo_1er'
     WHERE a.niveau = 'circo' AND a.dep <> 'MDG' GROUP BY a.unit_id HAVING count(DISTINCT b.unit_id) <> 1) q;
    IF n > 0 THEN RAISE EXCEPTION '% circonscription(s) du 2e collège à cheval sur deux du 1er.', n; END IF;
    SELECT count(*) INTO n FROM t302_src s JOIN om_atom a USING (atom_id)
     WHERE NOT EXISTS (SELECT 1 FROM om_colonies_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id);
    IF n > 0 THEN RAISE EXCEPTION '% identifiant(s) déjà pris.', n; END IF;
END $$;

\if :{?appliquer}
ALTER TABLE om_atom_geom DROP CONSTRAINT om_atom_geom_source_check;
ALTER TABLE om_atom_geom ADD CONSTRAINT om_atom_geom_source_check
    CHECK (source = ANY (ARRAY['geofla2015'::text, 'ispf2021'::text, 'gnc2024'::text, 'ocha'::text]));
ALTER TABLE om_unit DROP CONSTRAINT om_unit_niveau_check;
ALTER TABLE om_unit ADD CONSTRAINT om_unit_niveau_check
    CHECK (niveau = ANY (ARRAY['canton'::text, 'circo'::text, 'circo_1er'::text]));
ALTER TABLE om_membership DROP CONSTRAINT om_membership_niveau_check;
ALTER TABLE om_membership ADD CONSTRAINT om_membership_niveau_check
    CHECK (niveau = ANY (ARRAY['canton'::text, 'circo'::text, 'circo_1er'::text]));
ALTER TABLE om_unit ADD COLUMN sieges smallint;
WITH i AS (INSERT INTO om_atom (atom_id, dep, nom, multi)
           SELECT atom_id, dep, nom, false FROM t302_src RETURNING atom_id)
INSERT INTO om_colonies_trace (quoi, cle) SELECT 'atom', atom_id FROM i;
INSERT INTO om_atom_geom (atom_id, geom, source)
SELECT s.atom_id, ST_Multi(o.geom), 'ocha' FROM t302_src s
  JOIN (SELECT adm2_pcode AS pcode, geom FROM om_dza_src
        UNION ALL SELECT adm3_pcode, geom FROM om_cmr_src
        UNION ALL SELECT adm2_pcode, geom FROM om_mdg_src) o USING (pcode);
WITH iu AS (
    INSERT INTO om_unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, sieges)
    SELECT DISTINCT unit_id, niveau, dep, code, regime, seg, nom, sieges FROM t302_pose
    RETURNING unit_id, nom
), iv AS (
    INSERT INTO om_unit_version (unit_id, nom, valid_from, valid_to)
    SELECT DISTINCT iu.unit_id, iu.nom, p.du, p.au FROM iu JOIN t302_pose p USING (unit_id)
    RETURNING unit_id
)
INSERT INTO om_colonies_trace (quoi, cle) SELECT 'unit', unit_id FROM iu;
WITH ins AS (
    INSERT INTO om_membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t302_pose RETURNING om_membership_id
)
INSERT INTO om_colonies_trace (quoi, cle) SELECT 'membership', om_membership_id::text FROM ins;
\echo '=== 2. Posé (attendu : 1956 communes, 9450 rattachements, 51 unités) ==='
SELECT quoi, count(*) FROM om_colonies_trace GROUP BY 1 ORDER BY 1;
\else
\echo '=== À blanc — relancer avec -1 -v appliquer=1 ==='
\endif
\endif
