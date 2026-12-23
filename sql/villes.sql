-- ============================================================================
-- histgis — villes.sql : les villes multicantonales : découpe par les lignes (98) et lots de villes
--
-- 23 étapes réunies dans un fichier. Chacune se joue SEULE,
-- avec les mêmes drapeaux qu'avant la fusion, en la nommant :
--
--   psql -d histgis [-1] [-v appliquer=1] -v etape=98 -f sql/villes.sql
--
-- Sans `-v etape`, ou avec une étape inconnue, le fichier refuse de partir.
-- L'ordre des sections est numérique ; l'ordre de JEU est celui de
-- `rejouer_apres_rebuild.sh`. Chaque section garde sa table de trace
-- (`pNNN_trace`…) : `diag/diag_passages.sql` les lit comme avant.
--
--   § 98   les villes multicantonales, découpées par
--          (ancien 98_coupe_ville.sql)
--   § 108  ce que la découpe de
--          (ancien 108_villes_aurillac_falaise_saintflour.sql)
--   § 109  Angoulême de 1941 à 1982, deux fractions
--          (ancien 109_ville_angouleme.sql)
--   § 112  premier lot de
--          (ancien 112_villes_date_du_decret.sql)
--   § 114  deuxième lot de
--          (ancien 114_villes_lot_2.sql)
--   § 115  troisième lot de
--          (ancien 115_villes_nomenclature.sql)
--   § 116  les fractions des villes de 1941
--          (ancien 116_villes_couverture_1941.sql)
--   § 117  ce que les
--          (ancien 117_creations_caen_rochefort_bourg_larochelle.sql)
--   § 124  quatrième lot de
--          (ancien 124_villes_lot_3.sql)
--   § 139  Toulon-sur-Allier et Yzeure
--          (ancien 139_toulon_yzeure_moulins_est.sql)
--   § 140  Blois (Loir-et-Cher), quatre puis cinq
--          (ancien 140_blois_1973_1992.sql)
--   § 144  cinquième lot de
--          (ancien 144_villes_lot_4.sql)
--   § 152  les communes du bassin de
--          (ancien 152_lens_lievin_houdain_1941_1968.sql)
--   § 164  Grenoble-IV, V, VI hors de la
--          (ancien 164_grenoble_1973_senneville.sql)
--   § 167  Dunkerque, Saint-Omer, Sens, Auxerre
--          (ancien 167_villes_lot_5.sql)
--   § 171  Bordeaux-VIII, Moissac, Lens-Nord-Ouest,
--          (ancien 171_villes_lot_6.sql)
--   § 175  Villejuif, Fontenay-sous-Bois et
--          (ancien 175_val_de_marne_1976_1985.sql)
--   § 179  les régimes de 1973 (1976 à Cergy)
--          (ancien 179_regimes_1973_unites.sql)
--   § 180  Saint-Maur-des-Fossés en trois
--          (ancien 180_saint_maur_1968_1985.sql)
--   § 181  les unités et fractions de `179` et
--          (ancien 181_creations_avant_98.sql)
--   § 182  Argenteuil en trois fractions de
--          (ancien 182_argenteuil_1968_1985.sql)
--   § 183  la circonscription des fractions
--          (ancien 183_circo_fractions_179_182.sql)
--   § 188  les cinq communes rurales que
--          (ancien 188_la_rochelle_1973_communes.sql)
--   § 219  Nantes 1968-1973 : le double compte 12140 / 24557
--          tranché pour 24557 (Adrien, 20 décembre 2026)
--   § 220  Vincennes, Fontenay-sous-Bois, Villejuif 1976-1985 :
--          la circonscription de 1967 de la ville entière
--   § 221  Quatorze villes coupées : la circonscription d'une fraction
--          commence avec son canton
--   § 222  Huit villes entières dans un canton : la circonscription
--          passe des fractions à l'atome entier
--   § 223  Toulon 1973-1998 : les cantons I, II et VI à IX du décret 73-771
--   § 224  Quatorze villes : les cantons qui manquent aux découpes de
--          décembre 2026 (avec le lot 2 de trous_reports.sql § 217)
--   § 225  Le Havre, Lille, Douai, Lyon, Montauban : rattachements qui
--          empêchent la découpe
--   § 231  Rennes, Brest, Chambéry, Belfort, Chartres, Caen, Idron : les
--          cantons de 1967-1992 que les lignes attendaient
--   § 237  Angers 1964-1973, Feytiat, Liévin, rive droite de Bordeaux
--   § 246  Montreuil en trois cantons, 1968-1976
-- ============================================================================
\set ON_ERROR_STOP on
\if :{?etape}
\else
\warn 'villes.sql regroupe plusieurs étapes : en choisir une avec -v etape=N (98, 108, 109, 112, 114, 115, 116, 117, 124, 139, 140, 144, 152, 164, 167, 171, 175, 179, 180, 181, 182, 183, 188, 219, 220, 221, 222, 223, 224, 225, 231, 237).'
DO $$ BEGIN RAISE EXCEPTION 'étape non choisie (-v etape=N)'; END $$;
\endif
SELECT :'etape' = '98' AS _e98,
       :'etape' = '108' AS _e108,
       :'etape' = '109' AS _e109,
       :'etape' = '112' AS _e112,
       :'etape' = '114' AS _e114,
       :'etape' = '115' AS _e115,
       :'etape' = '116' AS _e116,
       :'etape' = '117' AS _e117,
       :'etape' = '124' AS _e124,
       :'etape' = '139' AS _e139,
       :'etape' = '140' AS _e140,
       :'etape' = '144' AS _e144,
       :'etape' = '152' AS _e152,
       :'etape' = '164' AS _e164,
       :'etape' = '167' AS _e167,
       :'etape' = '171' AS _e171,
       :'etape' = '175' AS _e175,
       :'etape' = '179' AS _e179,
       :'etape' = '180' AS _e180,
       :'etape' = '181' AS _e181,
       :'etape' = '182' AS _e182,
       :'etape' = '183' AS _e183,
       :'etape' = '188' AS _e188,
       :'etape' = '219' AS _e219,
       :'etape' = '220' AS _e220,
       :'etape' = '221' AS _e221,
       :'etape' = '222' AS _e222,
       :'etape' = '223' AS _e223,
       :'etape' = '224' AS _e224,
       :'etape' = '225' AS _e225,
       :'etape' = '231' AS _e231,
       :'etape' = '237' AS _e237,
       :'etape' = '246' AS _e246,
       :'etape' IN ('98', '108', '109', '112', '114', '115', '116', '117', '124', '139', '140', '144', '152', '164', '167', '171', '175', '179', '180', '181', '182', '183', '188', '219', '220', '221', '222', '223', '224', '225', '231', '237', '246') AS _etape_connue \gset
\if :_etape_connue
\else
\warn 'étape inconnue dans villes.sql :' :etape
DO $$ BEGIN RAISE EXCEPTION 'étape inconnue'; END $$;
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 98 — ancien 98_coupe_ville.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e98
-- ============================================================================
-- histgis — villes.sql § 98 : les villes multicantonales, découpées par
--                                leurs lignes, pas par leurs polygones
--
--   psql -d histgis -v etape=98 -f sql/villes.sql                 (à blanc)
--   psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql
--
-- ÉCRIT `coupe_ville`, `coupe_ville_ancre` et deux fonctions. Tout est tracé
-- dans `p98_trace` ; le passage précédent est défait avant d'écrire.
--
-- LA VÉRITÉ EST DANS DEUX CSV VERSIONNÉS, PAS DANS LA BASE
-- ========================================================
--   cartes/coupes_ville.csv          les lignes de coupe, en WKT Lambert 93
--   cartes/coupes_ville_ancres.csv   un point par fraction, qui dit laquelle
--
-- C'est du travail À LA MAIN — le plus cher du projet, 214 coupes. Le mettre
-- dans la base seule serait le perdre au prochain `rebuild.sh`, comme
-- `iris_ville` l'a été sans que rien ne le signale. Les CSV restent auprès de
-- leur script et dans git ; ce fichier ne fait que les charger.
--
-- POURQUOI DES LIGNES, ET PAS DES POLYGONES — décidé le 23 septembre 2026
-- =======================================================================
-- La trame d'accrochage est CONTOURS-IRIS (`iris_ville`, 4 219 IRIS, les 119
-- villes servies). Son union ne coïncide pas avec le polygone communal, et
-- l'écart dépend entièrement de la trame à laquelle on la confronte :
--
--                          | GEOFLA 2011  | ANR (`atom_geom_anr`)
--   recouvrement moyen     |     95,7 %   |      99,9 %
--   pire ville             |     89,1 %   |      99,2 %
--   largeur de lisière     |     110 m    |       24 m
--   médiane / max (GEOFLA) |  80 m / 2 494 m
--
-- 24 m, c'est la maille de quantification de l'export web (`--grille 25`) :
-- à la résolution où le projet publie, IRIS et ANR sont confondus. L'écart à
-- GEOFLA, lui, va dans les deux sens — 175 km² d'atome hors IRIS, 208 km²
-- d'IRIS hors atome — et ANR couvre les 119 villes, en 223 polygones datés.
-- Depuis `82` la carte dessine `coalesce(anr @ date, geofla)` : pour ces
-- villes, elle dessine donc déjà ANR.
--
-- Découper sur GEOFLA aurait inscrit une décision arbitraire de 80 à 110 m sur
-- tout le pourtour de 119 villes, sur une trame que la carte n'utilise pas
-- pour elles. Remplacer la géométrie communale par les IRIS aurait déplacé le
-- référentiel de 119 communes pendant que leurs 36 500 voisines restent sur
-- GEOFLA : les 383 km² d'écart seraient devenus des trous francs le long de
-- chaque limite partagée. C'est le premier piège du `LISEZMOI.md` appliqué à
-- soi-même.
--
-- Ce fichier ne stocke donc AUCUN polygone. Il stocke la ligne, et
-- `carte_coupe_ville()` découpe au tirage le polygone courant, à la date
-- demandée — comme `84` recalcule la partition à chaque année géométrique au
-- lieu de la figer. *Une ligne survit à un changement de trame ; un polygone
-- de fraction en meurt.*
--
-- LE RACCORD, ET POURQUOI CE N'EST PAS UN PROLONGEMENT
-- ====================================================
-- Une ligne tirée des IRIS s'arrête là où les IRIS s'arrêtent : à quelques
-- dizaines de mètres du bord communal. Tant qu'elle n'atteint pas le bord aux
-- DEUX bouts, le découpage ne se ferme pas et `ST_Polygonize` rend la commune
-- entière — sans erreur, sans avertissement, un seul morceau.
--
-- Premier essai, le 23 septembre : prolonger chaque bout de 300 m dans l'axe
-- de son dernier segment. Sur Vienne, le bout nord est resté DEDANS — 48,8 m
-- du bord à vol d'oiseau, mais l'axe du dernier segment ne pointe pas vers le
-- bord le plus proche. Un prolongement plus long serait sorti par le mauvais
-- côté.
--
-- `raccorde_ligne()` joint donc chaque bout au POINT LE PLUS PROCHE du bord.
-- Sur Vienne : 48,8 m et 11,7 m, très en dessous des 110 m de lisière que les
-- deux trames se disputent de toute façon. Ce n'est pas du dessin, c'est un
-- raccord sous le bruit.
--
-- LA RECETTE, ET CE QU'ELLE INTERDIT
-- ==================================
-- Pour chaque ville, après découpe : autant de morceaux que de fractions,
-- chaque morceau contenant exactement UNE ancre, et la somme des aires égale
-- à l'aire de la cible. Une ligne qui ne ferme pas se voit là, et nulle part
-- ailleurs — le code de retour, lui, vaut zéro dans les deux cas.
--
-- CE QUE CE FICHIER NE FAIT PAS
-- =============================
--   * il ne décide pas QUEL morceau revient à QUEL canton : c'est l'ancre qui
--     le dit, et l'ancre est posée à la main, sur lecture du texte. La
--     géométrie ne sait pas lire un décret.
--   * il ne traite pas les trois villes sans ligne interne — Confolens
--     (16106), Tartas (40313), Le Quesnoy (59481), un seul IRIS chacune.
--   * il ne date pas encore les lignes par période géométrique. Une ville à
--     11 états ANR peut demander une ligne par état ; `coupe_ville.periode`
--     est là pour ça, la recette dira quand ça devient nécessaire.
--
-- DEPUIS LE 3 OCTOBRE 2026, LES QUARTIERS DE PARIS coupés entre deux
-- circonscriptions passent par ici : clé `PQnn`, niveau `circo`, fractions
-- posées par `paris.sql § 101` — voir `coupe_cle()` au § 4.
--
-- UNE VILLE COUPÉE À DEUX NIVEAUX — 12 décembre 2026, Marseille. De 1958 à
-- 1973, Marseille a six cantons (fractions `21387#1313`…) ET huit
-- circonscriptions tracées sur d'autres limites, les arrondissements. Une même
-- clé (13055) porte donc deux jeux de lignes. Chaque ligne a désormais son
-- NIVEAU (`coupe_ville.niveau`) :
--   * `cartes/coupes_ville.csv`        le niveau de la clé, `coupe_niveau()` :
--                                      canton pour une commune, circo pour un
--                                      quartier de Paris ou une annexée ;
--   * `cartes/coupes_ville_circo.csv`  mêmes colonnes, niveau `circo` quelle que
--                                      soit la clé : la coupe électorale d'une
--                                      ville déjà coupée en cantons.
-- Les fractions d'un niveau sont celles qui y ont une appartenance à la date ;
-- une ancre suit sa fraction. Les fonctions prennent le niveau en troisième
-- argument ; sans lui, c'est le niveau de la clé, comme avant.
--
-- ÉTAT AU 23 SEPTEMBRE 2026 : une seule ville chargée, Vienne (38544), et sa
-- ligne est un BANC D'ESSAI — la limite entre les grands quartiers INSEE 3-4
-- et 1-2. Elle sépare bien un nord d'un sud, ce que les noms des deux cantons
-- attestent, mais son tracé exact n'est établi par aucun texte. Elle est là
-- pour éprouver la mécanique, et `source = 'banc'` la désigne. **Ne pas la
-- prendre pour un résultat.**
--
-- Prérequis : `05` (atom_geom), `82` (atom_geom_anr), et `iris_ville` chargée
-- par `cartes/recupere_iris.py --charger`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '============================================================'
\echo ' 98 — les villes multicantonales, découpées par leurs lignes'
\echo '============================================================'

-- ---------------------------------------------------------------------------
-- 0. Prérequis
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/anr.sql § 82.';
    END IF;
    IF to_regclass('histgis.iris_ville') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : iris_ville absente — '
            'python3 cartes/recupere_iris.py --charger, '
            'ou recharger depuis cartes/sorties/iris_villes.geojson.';
    END IF;
END $$;

\if :{?appliquer}

-- ---------------------------------------------------------------------------
-- 1. Les tables AVANT le défaisage : au premier passage il n'y a rien à
--    défaire, mais le défaisage lirait quand même des tables absentes.
--    `IF NOT EXISTS` — leur contenu vient des CSV, leur existence ne doit pas
--    dépendre d'un rejeu réussi.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS coupe_ville (
    coupe_id   text PRIMARY KEY,
    insee      char(5) NOT NULL,
    valid_from date NOT NULL,
    valid_to   date NOT NULL,
    periode    daterange GENERATED ALWAYS AS
               (daterange(valid_from, valid_to, '[)')) STORED,
    source     text NOT NULL,     -- 'banc' | 'iris' | 'main' | 'texte'
    note       text,
    geom       geometry(LineString, 2154) NOT NULL
);
CREATE INDEX IF NOT EXISTS coupe_ville_insee_idx ON coupe_ville (insee);
-- LE NIVEAU DE LA LIGNE — 12 décembre 2026, voir l'en-tête.
ALTER TABLE coupe_ville ADD COLUMN IF NOT EXISTS niveau text;

-- Une ancre par fraction : le point qui dit à quel atome revient le morceau
-- qui le contient. Un point plutôt qu'un « côté gauche / côté droit », qui
-- dépendrait du sens de parcours de la ligne et se retournerait en silence.
CREATE TABLE IF NOT EXISTS coupe_ville_ancre (
    atom_id text NOT NULL REFERENCES atom(atom_id) ON DELETE CASCADE,
    note    text,
    geom    geometry(Point, 2154) NOT NULL
);
-- PLUSIEURS ANCRES PAR FRACTION — 25 septembre 2026, sur Lisieux. Le 1er
-- canton y tient deux morceaux disjoints de la ville (« partie nord », « partie
-- sud » chez Gaudillère) : une ancre dans chacun. L'unicité d'`atom_id` d'abord
-- posée l'interdisait ; `carte_coupe_ville()` réunit les morceaux d'une même
-- fraction.
ALTER TABLE coupe_ville_ancre DROP CONSTRAINT IF EXISTS coupe_ville_ancre_pkey;
CREATE INDEX IF NOT EXISTS coupe_ville_ancre_atom_idx ON coupe_ville_ancre (atom_id);
-- DES ANCRES DATÉES — Lille, 27 septembre 2026. Les cinq cantons de 1870 y
-- retrouvent leur numéro en 1889 avec d'autres limites : le Centre de 1858 est au
-- nord de la vieille ville, celui de 1889 est taillé dans l'ancien Sud-Ouest. Une
-- ancre sans date vaut toujours (toutes les villes d'avant) ; une ancre datée ne
-- joue que sur [valid_from, valid_to).
ALTER TABLE coupe_ville_ancre ADD COLUMN IF NOT EXISTS valid_from date;
ALTER TABLE coupe_ville_ancre ADD COLUMN IF NOT EXISTS valid_to date;

-- ---------------------------------------------------------------------------
-- 2. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS p98_trace (
    quoi text NOT NULL,           -- 'ligne' | 'ancre'
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DELETE FROM coupe_ville_ancre a USING p98_trace t
 WHERE t.quoi = 'ancre' AND t.cle = a.atom_id;
DELETE FROM coupe_ville c USING p98_trace t
 WHERE t.quoi = 'ligne' AND t.cle = c.coupe_id;

-- `quoi IN (…)` et non `DELETE FROM p98_trace` : on n'efface que ce qu'on a
-- posé soi-même. Écrit ce fichier d'abord sous le numéro 97, il a trouvé un
-- `p97_trace` déjà là — celui de `trous_reports.sql § 97`, qui
-- existait sur disque et avait tourné — et son `DELETE` sans clause a emporté
-- les 30 453 lignes de trace de l'autre, laissant ses rattachements dans
-- `membership` sans rien pour les défaire. Restaurées depuis `p97_qualite`,
-- qui porte le `membership_id` de chacune ; seul l'horodatage de pose est
-- perdu. `CREATE TABLE IF NOT EXISTS` ne protège de rien quand deux fichiers
-- suivent la même convention de nommage : c'est le NUMÉRO qu'il faut vérifier
-- libre, dans `sql/` ET dans l'inventaire de `diag_passages.sql`, où `97`
-- était réservé d'avance pour un fichier pas encore écrit.
DELETE FROM p98_trace WHERE quoi IN ('ligne', 'ancre');

-- ---------------------------------------------------------------------------
-- 3. Charger les CSV. Chemins relatifs à la RACINE du dépôt, comme `72`.
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE csv_coupe(insee text, coupe_id text, valid_from date,
                            valid_to date, source text, note text, wkt text)
    ON COMMIT DROP;
\copy csv_coupe FROM 'cartes/coupes_ville.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE csv_ancre(atom_id text, note text, wkt text, valid_from date, valid_to date) ON COMMIT DROP;
\copy csv_ancre FROM 'cartes/coupes_ville_ancres.csv' WITH (FORMAT csv, HEADER true)

CREATE TEMP TABLE csv_coupe_circo(insee text, coupe_id text, valid_from date,
                                  valid_to date, source text, note text, wkt text)
    ON COMMIT DROP;
\copy csv_coupe_circo FROM 'cartes/coupes_ville_circo.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO coupe_ville (coupe_id, insee, valid_from, valid_to, source, note, geom, niveau)
SELECT coupe_id, insee, valid_from, valid_to, source, note,
       ST_SetSRID(ST_GeomFromText(wkt), 2154),
       -- `coupe_niveau()` en clair : la fonction n'est posée qu'au § 4.
       CASE WHEN insee LIKE 'PQ%' OR insee LIKE 'A%' THEN 'circo' ELSE 'canton' END
  FROM csv_coupe
UNION ALL
SELECT coupe_id, insee, valid_from, valid_to, source, note,
       ST_SetSRID(ST_GeomFromText(wkt), 2154), 'circo'
  FROM csv_coupe_circo;
INSERT INTO p98_trace (quoi, cle)
SELECT 'ligne', coupe_id FROM csv_coupe
UNION ALL SELECT 'ligne', coupe_id FROM csv_coupe_circo;
ALTER TABLE coupe_ville ALTER COLUMN niveau SET NOT NULL;
ALTER TABLE coupe_ville DROP CONSTRAINT IF EXISTS coupe_ville_niveau_check;
ALTER TABLE coupe_ville ADD CONSTRAINT coupe_ville_niveau_check CHECK (niveau IN ('canton', 'circo'));

INSERT INTO coupe_ville_ancre (atom_id, note, geom, valid_from, valid_to)
SELECT atom_id, note, ST_SetSRID(ST_GeomFromText(wkt), 2154), valid_from, valid_to FROM csv_ancre;
INSERT INTO p98_trace (quoi, cle) SELECT 'ancre', atom_id FROM csv_ancre;

\endif

-- ---------------------------------------------------------------------------
-- 4. Les deux fonctions. Posées à blanc comme sous `appliquer` : ce sont du
--    code, pas de la donnée, et la section 5 en a besoin pour diagnostiquer.
-- ---------------------------------------------------------------------------

-- Joint chaque bout de `l` au point le plus proche de `bord`, et le DÉPASSE de
-- `d` mètres.
--
-- Les trois essais du 23 septembre, dans l'ordre, parce que les deux premiers
-- échouent en silence et qu'on les refera sinon :
--
--   1. prolonger de 300 m dans l'axe du dernier segment — le bout nord de
--      Vienne est resté dedans : 48,8 m du bord à vol d'oiseau, mais l'axe ne
--      pointait pas vers lui. Allonger aurait fait sortir par le mauvais côté.
--   2. joindre exactement au point le plus proche — la ligne touche le bord
--      sans le traverser. `ST_Node` ne node pas de façon fiable sur un contact
--      ponctuel en flottant : `ST_Polygonize` rendait encore un seul morceau.
--   3. dépasser de quelques mètres — une ligne qui TRAVERSE node toujours.
--
-- 5 m par défaut : très au-dessus du bruit de nodage, très en dessous des
-- 110 m de lisière que les deux trames se disputent. Le dépassement ressort du
-- polygone et `ST_Polygonize` l'ignore comme pendant.
--
-- UN BOUT DÉJÀ SUR LE BORD — corrigé le 24 septembre 2026, sur Montluçon.
-- La direction « du bout vers son point le plus proche » n'existe pas quand
-- les deux sont confondus : une distance de 1e-8 m donne une direction
-- arbitraire, et le dépassement de 5 m part n'importe où. C'est le cas de
-- toute ligne tirée d'un découpage fait sur le même contour — celle de
-- Montluçon est la frontière entre deux morceaux du polygone, ses bouts SONT
-- sur le bord. Sous 0,5 m, on prolonge donc dans l'axe du dernier segment de
-- la ligne elle-même : elle arrive au bord de l'intérieur, elle en ressort
-- par le même chemin.
DROP FUNCTION IF EXISTS raccorde_ligne(geometry, geometry);
-- PLUS DE `DROP` DE LA SIGNATURE COURANTE — 3 octobre 2026. Le DROP puis CREATE
-- donnait à `raccorde_ligne` un nouvel identifiant à chaque passage de `98` ;
-- une session qui découpait au même moment (`check_coupe_partition` de `99`,
-- pendant qu'un `pose_coupe.py --ecrire` rejouait `98`) tombait sur « cache
-- lookup failed for function ». `CREATE OR REPLACE` garde l'identifiant. Seule
-- l'ancienne signature à deux arguments, abandonnée, est encore retirée.
CREATE OR REPLACE FUNCTION raccorde_ligne(l geometry, bord geometry,
                                          d double precision DEFAULT 5)
RETURNS geometry AS $$
-- UNE LIGNE FERMÉE N'A PAS DE BOUT — 25 septembre 2026, Lisieux : la
-- « partie sud » du 1er canton est un îlot au milieu de la ville, bordé d'une
-- boucle de rues. Raccorder son « bout » au bord y tirerait une coupure qui
-- n'existe pas. On la rend telle quelle.
-- UN POINT RÉPÉTÉ AU BOUT — 27 septembre 2026, Chalon-sur-Saône : la traversée
-- de la Saône finissait par deux sommets identiques ; le dernier segment, de
-- longueur nulle, ne donnait plus de direction (division par zéro). On retire
-- les sommets répétés avant tout.
WITH z AS (SELECT ST_RemoveRepeatedPoints(l) zl),
     pts AS (SELECT (ST_DumpPoints(zl)).geom g, (ST_DumpPoints(zl)).path[1] i FROM z),
     a AS (SELECT zl, ST_StartPoint(zl) s, ST_PointN(zl, 2) s2,
                  ST_EndPoint(zl) e, ST_PointN(zl, ST_NPoints(zl) - 1) e2,
                  ST_ClosestPoint(bord, ST_StartPoint(zl)) cs,
                  ST_ClosestPoint(bord, ST_EndPoint(zl)) ce FROM z)
SELECT CASE WHEN ST_IsClosed(zl) THEN zl ELSE ST_SetSRID(ST_MakeLine(
    ARRAY[CASE WHEN ST_Distance(s, cs) < 0.5 THEN
               ST_Translate(s, (ST_X(s) - ST_X(s2)) * d / ST_Distance(s, s2),
                               (ST_Y(s) - ST_Y(s2)) * d / ST_Distance(s, s2))
          ELSE ST_Translate(cs, (ST_X(cs) - ST_X(s)) * d / ST_Distance(s, cs),
                                (ST_Y(cs) - ST_Y(s)) * d / ST_Distance(s, cs)) END]
 || (SELECT array_agg(g ORDER BY i) FROM pts)
 || ARRAY[CASE WHEN ST_Distance(e, ce) < 0.5 THEN
               ST_Translate(e, (ST_X(e) - ST_X(e2)) * d / ST_Distance(e, e2),
                               (ST_Y(e) - ST_Y(e2)) * d / ST_Distance(e, e2))
          ELSE ST_Translate(ce, (ST_X(ce) - ST_X(e)) * d / ST_Distance(e, ce),
                                (ST_Y(ce) - ST_Y(e)) * d / ST_Distance(e, ce)) END]),
    ST_SRID(zl)) END
FROM a;
$$ LANGUAGE sql IMMUTABLE;

-- LA CLÉ D'UNE COUPE N'EST PAS TOUJOURS UNE COMMUNE — 3 octobre 2026, Paris.
-- Un quartier parisien coupé entre deux circonscriptions (la Muette par le
-- boulevard de Beauséjour, le 11e par le boulevard Voltaire) se découpe comme
-- une ville : une ligne, deux fractions, deux ancres. Mais il n'a pas de code
-- INSEE à lui — ses fractions (`PQ62#58N`, posées par `101`) portent celui de
-- l'arrondissement — et son partage est de niveau `circo`, pas `canton`.
-- `coupe_ville.insee` porte alors l'atome du quartier (`PQ62`), et deux
-- fonctions disent, pour toute la mécanique qui suit :
--   * `coupe_cle()`    : à quelle clé de coupe un atome répond — son quartier
--                        (`cassini`) pour un atome `PQ…`, sa commune sinon ;
--   * `coupe_niveau()` : à quel niveau la clé se partage.
-- Rien ne change pour les villes : leur clé reste `insee_geofla`, leur niveau
-- `canton`.
--
-- UNE COMMUNE SANS INSEE — 29 octobre 2026, Belleville. Les onze communes
-- annexées à Paris en 1860 n'ont pas d'`insee_geofla` : elles sont mortes avant
-- tout code. Belleville est coupée entre deux circonscriptions en 1857-1863
-- (fractions `3564#5` et `3564#9`, posées par `91`). Sa clé est `A` + l'atome
-- de la commune (`A3564`), son niveau `circo` : le seul partage connu d'une
-- annexée est électoral. Une annexée coupée entre deux CANTONS demanderait
-- un autre préfixe ; un atome à cinq chiffres (Grenelle, 16141) ne tiendrait
-- pas dans `coupe_ville.insee`, `char(5)`.
CREATE OR REPLACE FUNCTION coupe_cle(p_cassini text, p_insee_geofla text)
RETURNS text AS $$
  SELECT CASE WHEN p_cassini LIKE 'PQ%' THEN p_cassini
              WHEN p_insee_geofla IS NULL AND p_cassini IS NOT NULL THEN 'A' || p_cassini
              ELSE p_insee_geofla END;
$$ LANGUAGE sql IMMUTABLE;

CREATE OR REPLACE FUNCTION coupe_niveau(p_cle text)
RETURNS text AS $$
  SELECT CASE WHEN p_cle LIKE 'PQ%' OR p_cle LIKE 'A%' THEN 'circo' ELSE 'canton' END;
$$ LANGUAGE sql IMMUTABLE;

-- Le polygone à découper, à la date demandée : ANR s'il parle, `atom_geom` en
-- repli. C'est exactement ce que la carte dessine depuis `82`.
-- UNE FRACTION PREND L'ANR DE SON ATOME-MÈRE — Lille, 27 septembre 2026. Les
-- fractions (`19581#5934`…) n'ont pas d'ANR à elles : chacune retombait sur
-- `atom_geom`, le contour GEOFLA d'aujourd'hui, et la cible devenait l'union du
-- Lille de 1880 (ANR, 2 184 ha) et du Lille de 2000, Lomme et Hellemmes compris
-- (3 633 ha). C'est aussi ce qui faussait Lisieux avant 1960, Gap et Briançon.
-- Une fraction prend donc l'ANR de l'atome dont elle est la fraction (`cassini`)
-- quand elle n'en a pas en propre ; `atom_geom` ne sert qu'en dernier repli.
-- UNE COMMUNE ABSORBÉE N'A PLUS DE REPLI — 2 octobre 2026, Le Havre. Graville
-- (atome 16104) a ses ANR jusqu'en 1919, date de son annexion ; ensuite elle
-- retombait sur `atom_geom`, le contour GEOFLA du Havre d'aujourd'hui (5 536 ha),
-- et la cible de 1930 faisait 5 829 ha au lieu de 3 666. Même défaut à Gap
-- (atome 8884, absorbé en 1895 : 1 450 ha de trop jusqu'en 1974). Un atome dont
-- TOUTES les ANR sont closes à la date n'existe plus : il est écarté. Celui dont
-- l'ANR ne commence que plus tard (Beauvais, ANR depuis 1943) garde son repli.
-- UNE COMMUNE ENCORE À PART N'EST PAS À DÉCOUPER — même jour. Avant 1919,
-- Graville est une commune entière, dans son propre canton (Le Havre-6) : sa
-- `membership` est celle de l'atome 16104 lui-même. Elle entrait pourtant dans
-- la cible du Havre (même `insee_geofla`), par l'atome et par ses fractions
-- modernes (16104#…, qui prennent son ANR) : 3 666 ha en 1900 au lieu de 2 012,
-- et une « aire perdue » à la recette. Un atome (ou ses fractions) dont l'atome-
-- mère a lui-même un canton à la date est écarté, quand d'AUTRES fractions de
-- la ville ont un canton à cette date. Saumur 1968-1973 (l'atome entier dans le
-- Sud, aucune fraction) n'est pas touché ; éprouvé sur toutes les villes
-- coupées : seul Le Havre change.
-- LE NIVEAU EN TROISIÈME ARGUMENT — 12 décembre 2026 (Marseille, voir
-- l'en-tête). La version à deux arguments prend le niveau de la clé.
CREATE OR REPLACE FUNCTION cible_ville(p_insee text, p_date date, p_niveau text)
RETURNS geometry AS $$
  SELECT ST_UnaryUnion(ST_Collect(COALESCE(n.geom, nm.geom, g.geom)))
    FROM atom a
    JOIN atom_geom g ON g.atom_id = a.atom_id
    LEFT JOIN atom_geom_anr n ON n.atom_id = a.atom_id AND n.periode @> p_date
    LEFT JOIN atom_geom_anr nm ON nm.atom_id = a.cassini AND a.cassini <> a.atom_id
                              AND nm.periode @> p_date
   WHERE coupe_cle(a.cassini, a.insee_geofla::text) = p_insee
     AND (n.geom IS NOT NULL OR nm.geom IS NOT NULL
          OR NOT EXISTS (SELECT 1 FROM atom_geom_anr x WHERE x.atom_id IN (a.atom_id, a.cassini))
          OR EXISTS (SELECT 1 FROM atom_geom_anr x
                      WHERE x.atom_id IN (a.atom_id, a.cassini) AND upper(x.periode) > p_date))
     AND NOT (EXISTS (SELECT 1 FROM membership m
                       WHERE m.atom_id = a.cassini AND m.niveau = p_niveau AND m.periode @> p_date)
              AND EXISTS (SELECT 1 FROM atom f
                            JOIN membership mf ON mf.atom_id = f.atom_id AND mf.niveau = p_niveau
                                              AND mf.periode @> p_date
                           WHERE coupe_cle(f.cassini, f.insee_geofla::text) = p_insee AND f.atom_id LIKE '%#%'
                             AND f.cassini <> a.cassini));
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION cible_ville(p_insee text, p_date date)
RETURNS geometry AS $$
  SELECT cible_ville(p_insee, p_date, coupe_niveau(p_insee));
$$ LANGUAGE sql STABLE;

-- Le découpage lui-même. Rend un morceau par ancre contenue ; une ville sans
-- ligne rend son polygone entier, une ligne qui ne ferme pas aussi — et c'est
-- la recette, pas cette fonction, qui fait la différence entre les deux.
--
-- LE CONTOUR EST UN PARAMÈTRE — 3 octobre 2026, pour `anr.sql § 99`.
-- La découpe ne vit plus que dans `carte_coupe_ville_sur(insee, date, contour)` ;
-- `carte_coupe_ville(insee, date)` l'appelle avec `cible_ville()` et rend
-- exactement ce qu'elle rendait (recette du § 5, `pose_coupe.py`,
-- `tableau_villes.py`). `99` l'appelle avec le polygone que le treillis de `84`
-- vient d'arbitrer pour la commune. C'est l'en-tête de ce fichier pris au mot :
-- une ligne se raccorde au polygone DU JOUR, quel qu'il soit. Une seule copie
-- de la découpe : une correction faite ici vaut pour la carte comme pour la
-- recette.
CREATE OR REPLACE FUNCTION carte_coupe_ville_sur(p_insee text, p_date date,
                                                 p_cible geometry, p_niveau text)
RETURNS TABLE(atom_id text, geom geometry(MultiPolygon, 2154)) AS $$
WITH cible AS (SELECT p_cible g),
     -- Le raccord se fait ICI, au tirage, et jamais au stockage. La ligne
     -- rangée dans le CSV est le CHOIX — une limite d'IRIS, ou un tracé à la
     -- main — et elle ne connaît aucune trame. C'est en la découpant qu'on la
     -- joint au bord du polygone du jour : ANR en 2010, `atom_geom` ailleurs,
     -- un autre référentiel demain. Raccorder au stockage reviendrait à figer
     -- la ligne sur une trame, c'est-à-dire à reperdre ce qu'on a gagné en ne
     -- stockant pas de polygones.
     --
     -- C'est aussi ce qui a mordu le 23 septembre : la ligne avait été
     -- raccordée AVANT d'être écrite, puis arrondie au centimètre par
     -- `ST_SnapToGrid`. Un centimètre suffit à décoller un bout du bord ;
     -- `ST_Polygonize` rend alors la commune entière, sans un mot, et les
     -- deux ancres tombent dans le même morceau. La recette l'a vu — deux
     -- morceaux d'aire identique, somme exactement double de la cible.
     -- UN BOUT SE RACCORDE AU BORD OU À UNE AUTRE LIGNE — 25 septembre 2026.
     -- À Charleville-Mézières, cinq cantons, trois limites se rejoignent au
     -- pont du faubourg du Theux, à 1 151 m du bord communal. Raccordées au
     -- seul bord, elles y tiraient un trait droit d'un kilomètre. Un bout de
     -- ligne rejoint donc le plus proche, du bord ou des autres lignes de la
     -- ville à la même date.
     -- ET ELLE Y EST CALÉE À 1 M PRÈS (`ST_Snap`) — même jour, même ville.
     -- Au pont ferroviaire sud, L3 arrive par le rail et repart vers l'ouest
     -- le long de la Meuse ; L4 part vers l'est le long de la même Meuse. Le
     -- départ de L4 tombait à une fraction de millimètre de L3, et son
     -- prolongement de 5 m partait DANS L'AXE de L3 : il la longeait sans la
     -- couper. Villers-Semeuse et Mézières-Est communiquaient par ce trou et
     -- sortaient en un seul morceau. Un raccord qui dépasse ne suffit pas
     -- quand il est colinéaire ; il faut que les sommets coïncident.
     reference AS (SELECT c.coupe_id, ST_Union(ST_Boundary((SELECT g FROM cible)),
                       coalesce((SELECT ST_Union(o.geom) FROM coupe_ville o
                                  WHERE o.insee = p_insee AND o.niveau = p_niveau AND o.coupe_id <> c.coupe_id
                                    AND o.periode @> p_date),
                                ST_GeomFromText('LINESTRING EMPTY', 2154))) r
                     FROM coupe_ville c WHERE c.insee = p_insee AND c.niveau = p_niveau AND c.periode @> p_date),
     lames AS (SELECT ST_UnaryUnion(ST_Collect(
                   ST_Snap(raccorde_ligne(c.geom, ref.r), ref.r, 1.0))) g
                 FROM coupe_ville c JOIN reference ref USING (coupe_id)
                WHERE c.insee = p_insee AND c.niveau = p_niveau AND c.periode @> p_date),
     trait AS (SELECT ST_Node(ST_Union(
                   ST_Boundary((SELECT g FROM cible)),
                   COALESCE((SELECT g FROM lames),
                            ST_Boundary((SELECT g FROM cible))))) g),
     morceaux AS (SELECT row_number() OVER () k, g FROM
                    (SELECT (ST_Dump(ST_Polygonize((SELECT g FROM trait)))).geom g) x),
     -- LES ANCRES DES SEULES FRACTIONS QUI ONT UN CANTON À LA DATE — Lisieux,
     -- 25 septembre 2026. Le 3e canton (1985/1991) a son ancre au sud ; en
     -- 1900, ce sud appartient au 2e, et le morceau sortait deux fois, une
     -- fois par ancre. Si AUCUNE fraction n'a de canton à la date (trou de
     -- `membership` : Aix 1973-1992, Lisieux 1973-1998), toutes les ancres
     -- jouent : la ligne, elle, est datée par son texte.
     actives AS (SELECT a.atom_id FROM atom a
                  WHERE coupe_cle(a.cassini, a.insee_geofla::text) = p_insee AND a.atom_id LIKE '%#%'
                    AND EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                                  AND m.niveau = p_niveau AND m.periode @> p_date)),
     -- … mais seulement les ancres de fractions qui ont un canton PENDANT la
     -- période des lignes du jour : Bourg-en-Bresse 1973-1982 (I, II, III)
     -- n'a aucune fraction en base, et les ancres de 1982 étiquetaient à tort
     -- les morceaux de 1973. Sans fraction, pas de morceau : c'est un trou de
     -- la base, la ligne reste rangée pour le jour où il sera comblé.
     portee AS (SELECT daterange(min(valid_from), max(valid_to), '[)') r
                  FROM coupe_ville WHERE insee = p_insee AND niveau = p_niveau AND periode @> p_date),
     ancres AS (SELECT an.*, (SELECT min(lower(m.periode)) FROM membership m
                                WHERE m.atom_id = an.atom_id AND m.niveau = p_niveau) premier
                  FROM coupe_ville_ancre an
                  JOIN atom a ON a.atom_id = an.atom_id AND coupe_cle(a.cassini, a.insee_geofla::text) = p_insee
                 WHERE (an.valid_from IS NULL OR an.valid_from <= p_date)
                   AND (an.valid_to IS NULL OR p_date < an.valid_to)
                   AND (an.atom_id IN (SELECT atom_id FROM actives)
                    OR (NOT EXISTS (SELECT 1 FROM actives)
                        -- UNE ANCRE DATÉE VAUT POUR SA PÉRIODE — 27 septembre 2026,
                        -- Boulogne 1958-1985 : le Nord n'a de canton en base qu'en
                        -- 1870-1941 et après 1992, hors de la portée des lignes.
                        -- Une ancre posée expressément pour la période joue quand
                        -- même dans un trou de la base.
                        AND (an.valid_from IS NOT NULL
                          OR EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = an.atom_id
                                      AND m.niveau = p_niveau
                                      AND m.periode && (SELECT r FROM portee)))))),
     -- Dans un trou, deux ancres peuvent tomber dans un même morceau (Lisieux
     -- 1960-1968 : les lignes du 3e canton ne sont pas encore posées) : la
     -- fraction la plus ancienne le garde.
     attribue AS (SELECT DISTINCT ON (m.k) m.k, an.atom_id, m.g
                    FROM morceaux m JOIN ancres an ON ST_Contains(m.g, an.geom)
                   WHERE ST_Contains((SELECT g FROM cible), ST_PointOnSurface(m.g))
                   ORDER BY m.k, an.premier NULLS LAST, an.atom_id),
     -- LES ÎLOTS — Antibes, 26 septembre 2026. La cible est un multipolygone :
     -- la commune et une dizaine d'îlots du cap (0,4 ha). Aucune ligne ne les
     -- touche ; sans ancre, ils étaient perdus et la recette criait « AIRE
     -- PERDUE ». Un morceau sans ancre QU'AUCUNE LIGNE NE TOUCHE est une partie
     -- entière de la cible : il va au morceau ancré le plus proche. Un morceau
     -- sans ancre bordé par une ligne reste perdu : c'est une ligne qui ne ferme
     -- pas, et la recette doit continuer de le voir.
     -- LES MIETTES DE RACCORD — Lille, 27 septembre 2026. Depuis que la cible
     -- suit l'ANR (voir `cible_ville`), les bouts de lignes tracées contre l'ancien
     -- contour laissent des éclats de moins d'un hectare le long du bord (Soissons,
     -- Briançon, Lisieux). Un morceau sans ancre DE MOINS D'UN HECTARE va lui
     -- aussi au morceau ancré voisin, celui avec qui il partage le plus de bord.
     -- Au-delà d'un hectare, un morceau sans ancre reste perdu et signalé.
     ilots AS (SELECT DISTINCT ON (m.k) m.k, at.atom_id, m.g
                 FROM morceaux m CROSS JOIN attribue at
                WHERE m.k NOT IN (SELECT k FROM attribue)
                  AND ST_Contains((SELECT g FROM cible), ST_PointOnSurface(m.g))
                  AND (NOT ST_Intersects(m.g, coalesce((SELECT g FROM lames),
                                                       ST_GeomFromText('LINESTRING EMPTY', 2154)))
                       OR ST_Area(m.g) < 1e4)
                  AND EXISTS (SELECT 1 FROM lames WHERE g IS NOT NULL)
                ORDER BY m.k, ST_Distance(m.g, at.g),
                         ST_Length(ST_Intersection(ST_Boundary(m.g), ST_Boundary(at.g))) DESC),
     -- L'ANCRE HORS DU CONTOUR DU JOUR — 3 octobre 2026, Saint-Quentin, vue par
     -- `99`. Une ancre posée sur une pointe que l'ANR donne à la ville (le Nord,
     -- POINT(723299 6972394)) tombe HORS du polygone que le treillis de `84` lui
     -- laisse (GEOFLA arbitré : 87 ha de moins). Elle n'est dans aucun morceau ;
     -- le reste de la pointe, 5,3 ha bordés par la ligne, sortait sans
     -- propriétaire, et `99` laissait la ville entière.
     -- Une ancre hors du contour va au morceau LE PLUS PROCHE d'elle, et
     -- seulement si ce morceau est PERDU (ni ancré, ni îlot, ni miette). Aucun
     -- seuil de distance : si le morceau le plus proche a déjà un propriétaire,
     -- l'ancre ne prend rien et la perte reste signalée. Une ville conforme n'a
     -- pas de morceau perdu : elle n'est pas touchée.
     dans AS (SELECT m.k, m.g FROM morceaux m
               WHERE ST_Contains((SELECT g FROM cible), ST_PointOnSurface(m.g))),
     dehors AS (SELECT row_number() OVER () n, an.atom_id, an.geom FROM ancres an
                 WHERE NOT ST_Contains((SELECT g FROM cible), an.geom)),
     rattrape AS (SELECT DISTINCT ON (pr.k) pr.k, pr.atom_id, pr.g
                    FROM (SELECT DISTINCT ON (d.n) d.atom_id, m.k, m.g,
                                 ST_Distance(m.g, d.geom) dist
                            FROM dehors d CROSS JOIN dans m
                           ORDER BY d.n, ST_Distance(m.g, d.geom), m.k) pr
                   WHERE pr.k NOT IN (SELECT k FROM attribue)
                     AND pr.k NOT IN (SELECT k FROM ilots)
                   ORDER BY pr.k, pr.dist)
-- SANS LIGNE À LA DATE, RIEN — Lille, 27 septembre 2026. Une ville ancrée pour
-- un régime (Troyes 1870-1973) rendait, à une date sans ligne (Troyes 2000), la
-- commune entière à la plus ancienne de ses fractions : une découpe fausse, et
-- muette. Une date sans ligne active n'est pas découpée.
SELECT atom_id, ST_Multi(ST_Union(g))
  FROM (SELECT atom_id, g FROM attribue UNION ALL SELECT atom_id, g FROM ilots
        UNION ALL SELECT atom_id, g FROM rattrape) x
 WHERE EXISTS (SELECT 1 FROM coupe_ville c WHERE c.insee = p_insee AND c.niveau = p_niveau AND c.periode @> p_date)
 GROUP BY atom_id;
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION carte_coupe_ville_sur(p_insee text, p_date date,
                                                 p_cible geometry)
RETURNS TABLE(atom_id text, geom geometry(MultiPolygon, 2154)) AS $$
SELECT * FROM carte_coupe_ville_sur(p_insee, p_date, p_cible, coupe_niveau(p_insee));
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION carte_coupe_ville(p_insee text, p_date date, p_niveau text)
RETURNS TABLE(atom_id text, geom geometry(MultiPolygon, 2154)) AS $$
SELECT * FROM carte_coupe_ville_sur(p_insee, p_date, cible_ville(p_insee, p_date, p_niveau), p_niveau);
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION carte_coupe_ville(p_insee text, p_date date)
RETURNS TABLE(atom_id text, geom geometry(MultiPolygon, 2154)) AS $$
SELECT * FROM carte_coupe_ville(p_insee, p_date, coupe_niveau(p_insee));
$$ LANGUAGE sql STABLE;

-- ---------------------------------------------------------------------------
-- 5. RECETTE — la seule lecture qui vaille. Le code de retour vaut zéro qu'une
--    ligne ferme ou non ; c'est ce tableau qui le dit.
-- ---------------------------------------------------------------------------
\echo ''
\echo '-- 5 a. Ville par ville, à la date de départ de ses lignes : morceaux,'
\echo '--      fractions ayant un canton à cette date, aire rendue vs aire cible'
-- UNE DATE PAR VILLE — corrigé le 24 septembre 2026. La première version
-- jugeait tout au 1er janvier 2010 et comptait TOUTES les fractions de la
-- commune. Montluçon a deux cantons de 1870 à 1985 (Est, Ouest : « séparation
-- le Cher ») et CINQ ensuite ; sa ligne ne vaut que pour le premier régime.
-- Jugée en 2010, elle aurait été déclarée « ne ferme pas » — deux morceaux
-- pour cinq fractions — alors qu'elle est juste. On juge donc chaque ville au
-- départ de ses lignes, et on n'y compte que les fractions qui ont un canton
-- à cette date.
--
-- Et si la base n'a AUCUN canton pour les fractions à cette date — Aix-en-
-- Provence : le décret du 2 février 1982 crée Centre, Nord-Est et Sud-Ouest,
-- la base ne les fait commencer qu'au 22 mars 1992 —, on juge au premier
-- jour, dans la période des lignes, où elle en a. La ligne garde la date du
-- texte ; le trou est celui de `membership`, pas celui de la ligne.
-- PAR CLÉ ET PAR NIVEAU — 12 décembre 2026, Marseille : la clé 13055 a des
-- lignes de canton (1801-1973) et des lignes de circonscription (1958-1986).
-- Chaque niveau est jugé à part, sur ses seules fractions. Quand une clé a des
-- lignes aux deux niveaux (`multi`), une ancre ne compte que pour le niveau où
-- sa fraction a une appartenance pendant la portée des lignes ; ailleurs rien
-- ne change (Beauvais, Boulogne : des ancres posées pour un trou de la base).
WITH villes0 AS (
    SELECT c.insee, c.niveau, count(DISTINCT c.coupe_id) lignes, min(c.valid_from) d0, max(c.valid_to) f0
      FROM coupe_ville c GROUP BY 1, 2),
     villes AS (
    SELECT v0.insee, v0.niveau, v0.lignes, v0.d0, v0.f0,
           EXISTS (SELECT 1 FROM coupe_ville c WHERE c.insee = v0.insee AND c.niveau <> v0.niveau) multi,
           CASE WHEN EXISTS (SELECT 1 FROM atom a
                  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = v0.niveau AND m.periode @> v0.d0
                 WHERE coupe_cle(a.cassini, a.insee_geofla::text) = v0.insee::text AND a.atom_id LIKE '%#%')
                THEN v0.d0
                ELSE coalesce((SELECT min(lower(m.periode)) FROM atom a
                  JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = v0.niveau
                 WHERE coupe_cle(a.cassini, a.insee_geofla::text) = v0.insee::text AND a.atom_id LIKE '%#%'
                   AND lower(m.periode) > v0.d0 AND lower(m.periode) < coalesce(v0.f0, 'infinity')), v0.d0)
           END d
      FROM villes0 v0),
     v AS (
    SELECT villes.*,
           (SELECT count(DISTINCT a.atom_id) FROM atom a
              JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = villes.niveau
                               AND m.periode @> villes.d
             WHERE coupe_cle(a.cassini, a.insee_geofla::text) = villes.insee::text AND a.atom_id LIKE '%#%') fractions,
           (SELECT count(*) FROM atom a JOIN coupe_ville_ancre an ON an.atom_id = a.atom_id
             WHERE coupe_cle(a.cassini, a.insee_geofla::text) = villes.insee::text
               AND (NOT villes.multi OR EXISTS (SELECT 1 FROM membership mx WHERE mx.atom_id = a.atom_id
                       AND mx.niveau = villes.niveau AND mx.periode && daterange(villes.d0, villes.f0)))) ancres,
           -- fractions qui ont un canton à la date SANS ancre valable à la date
           (SELECT count(DISTINCT a.atom_id) FROM atom a
              JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = villes.niveau
                               AND m.periode @> villes.d
             WHERE coupe_cle(a.cassini, a.insee_geofla::text) = villes.insee::text AND a.atom_id LIKE '%#%'
               AND NOT EXISTS (SELECT 1 FROM coupe_ville_ancre an WHERE an.atom_id = a.atom_id
                                  AND (an.valid_from IS NULL OR an.valid_from <= villes.d)
                                  AND (an.valid_to IS NULL OR villes.d < an.valid_to))) sans_ancre,
           -- fractions ANCRÉES pour la date (ancre valable) mais SANS canton en base à la date
           (SELECT count(DISTINCT an.atom_id) FROM coupe_ville_ancre an JOIN atom a ON a.atom_id = an.atom_id
             WHERE coupe_cle(a.cassini, a.insee_geofla::text) = villes.insee::text
               AND (an.valid_from IS NULL OR an.valid_from <= villes.d)
               AND (an.valid_to IS NULL OR villes.d < an.valid_to)
               AND (NOT villes.multi OR EXISTS (SELECT 1 FROM membership mx WHERE mx.atom_id = a.atom_id
                       AND mx.niveau = villes.niveau AND mx.periode && daterange(villes.d0, villes.f0)))
               AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = an.atom_id
                                  AND m.niveau = villes.niveau AND m.periode @> villes.d)) absentes,
           (SELECT count(*) FROM carte_coupe_ville(villes.insee, villes.d, villes.niveau)) morceaux,
           (SELECT sum(ST_Area(geom)) FROM carte_coupe_ville(villes.insee, villes.d, villes.niveau)) m2_rendu,
           ST_Area(cible_ville(villes.insee, villes.d, villes.niveau)) m2_cible
      FROM villes)
SELECT insee || CASE WHEN multi THEN ' ' || niveau ELSE '' END AS insee,
       d AS a_la_date, lignes, fractions, ancres, morceaux,
       round((m2_rendu / 1e4)::numeric, 1) ha_rendu,
       round((m2_cible / 1e4)::numeric, 1) ha_cible,
       -- UNE FRACTION QUE LE TEXTE NE CONNAÎT PAS — 27 septembre 2026, Wattrelos :
       -- la base y met une fraction de Roubaix-Ouest de 1892 à 1941, le texte de 1892
       -- n'a que Nord et Est. La ligne ferme, la ville est couverte : c'est la base
       -- qui a une fraction de trop (a_inscrire_en_base.md), pas la ligne qui fuit.
       -- UN RÉGIME QUE LA BASE N'A PAS — 27 septembre 2026, Beauvais 1958-1986 :
       -- aucune fraction n'a de canton pendant toute la période des lignes. Rien
       -- n'est tiré ; ce n'est pas une aire perdue, c'est une inscription à faire.
       -- UNE FRACTION QUE LA BASE N'A PAS À LA DATE — 27 septembre 2026, Boulogne :
       -- en 1968-1973 la base n'a que le Sud ; le morceau du Nord, ancré, n'est pas
       -- tiré. C'est une appartenance à inscrire, pas une ligne qui perd de l'aire.
       CASE WHEN fractions = 0 THEN 'RÉGIME ABSENT DE LA BASE'
            WHEN absentes > 0 AND morceaux = fractions - sans_ancre
                 AND abs(coalesce(m2_rendu, 0) - m2_cible) > 1.0
                 THEN CASE WHEN sans_ancre > 0 THEN 'FRACTION ABSENTE + FRACTION SANS ANCRE (base)'
                           ELSE 'FRACTION ABSENTE (base)' END
            WHEN morceaux = fractions - sans_ancre AND sans_ancre > 0
                 AND abs(coalesce(m2_rendu, 0) - m2_cible) <= 1.0 THEN 'FRACTION SANS ANCRE (base)'
            WHEN morceaux <> fractions THEN 'LIGNE QUI NE FERME PAS'
            WHEN abs(coalesce(m2_rendu, 0) - m2_cible) > 1.0 THEN 'AIRE PERDUE'
            ELSE 'conforme' END verdict
  FROM v ORDER BY v.insee, v.niveau;

\echo ''
\echo '-- 5 b. Les lignes de banc d''essai, à refaire sur texte'
SELECT coupe_id, insee, source, left(note, 60) note FROM coupe_ville
 WHERE source = 'banc' ORDER BY coupe_id;

\echo ''
\echo '-- 5 c. Avancement : 315 villes, 750 coupes (toutes origines, COG compris)'
WITH a_couper AS (SELECT coupe_cle(cassini, insee_geofla::text) insee FROM atom JOIN atom_geom USING (atom_id)
                   WHERE insee_geofla IS NOT NULL AND fraction AND atom_id LIKE '%#%'
                   GROUP BY 1 HAVING count(*) > 1)
SELECT (SELECT count(DISTINCT insee) FROM coupe_ville) villes_amorcees,
       (SELECT count(*) FROM coupe_ville) lignes_posees,
       (SELECT count(*) FROM coupe_ville WHERE source <> 'banc') lignes_etablies,
       (SELECT count(*) FROM a_couper
         WHERE insee NOT IN (SELECT insee::text FROM coupe_ville)) villes_restantes;

\if :{?appliquer}
\echo ''
\echo '=== 98 appliqué. Lire la recette ci-dessus, pas le code de retour. ==='
\else
\echo ''
\echo '=== Tourne à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 98
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 108 — ancien 108_villes_aurillac_falaise_saintflour.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e108
-- ============================================================================
-- histgis — villes.sql § 108 : ce que la découpe de
--           trois villes a montré de faux ou de manquant dans les cantons
--
--   psql -d histgis -v etape=108 -f sql/villes.sql       -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=108 -f sql/villes.sql
--
-- Inscrit les entrées n° 97, 103 et 104 de `cartes/a_inscrire_en_base.md`,
-- à la demande d'Adrien (10 octobre 2026). À jouer APRÈS `107` et AVANT `98` :
-- `98` juge les villes sur les appartenances de leurs fractions.
--
-- FALAISE (14258) — n° 97 : Nord et Sud intervertis de 1815 à 1941
-- ================================================================
-- Arrêté du 6 brumaire an X (Bulletin des lois, 3e série, t. 4, n° 129, acte
-- n° 986) : la 1re partie a Damblainville, Eraines, Fresné-la-Mère, La
-- Hoguette, Ners, Pertheville, Versainville, Villy ; la 2e Aubigny, Potigny,
-- Soulangy… Conseil général du 28 août 1856 et décret du 27 novembre 1859 :
-- la 1re prend le nom de Falaise-Sud, la 2e de Falaise-Nord.
--
-- La base donne les huit communes de la 1re partie à 1417 « Falaise-Nord » de
-- 1815 à 1941, et à 1418 « Falaise-Sud » à partir de 1954 — ce qui est juste.
-- Aucun acte entre les deux : c'est la nomenclature de 1940 qui croise les
-- deux codes, pas un transfert (`71` l'avait relevé comme « échange croisé »).
--
--   § F1  les communes entières de 1417 et 1418 échangent leur unité sur toute
--         appartenance close au plus tard le 1er janvier 1941 (66 lignes) ;
--   § F2  les deux FRACTIONS de la ville ne sont pas échangées : `13442#1417`
--         reste dans 1417, qui redevient le vrai Nord. C'est la ligne de coupe
--         qui change d'ancres (`14258-1`, une seule ligne de 1815 à 2013) ;
--   § F3  les fractions reçoivent les appartenances qui leur manquent,
--         1941 → 1968 et 1973-09-23 → 1998-03-15 : régime continu de l'an X à
--         2015, aucun acte dans `cantons/chronologie_cantonale.csv`.
--
-- Ce que ce fichier NE fait PAS pour Falaise : retirer les deux « transferts »
-- 1940-1999 de `cantons/mouvements_cantonaux.csv` (l. 211-212). Ce CSV est
-- produit par `33` à partir de la base ; il se corrigera en rejouant `33`, puis
-- `72` qui le charge. Ni combler 1941-1954 pour les 35 communes rurales : c'est
-- le trou général, suivi par `93` et `97`, qui s'arrêtaient sur ce désaccord
-- des deux bouts et le lèveront d'eux-mêmes au prochain passage.
--
-- SAINT-FLOUR (15187) — n° 104 : deux fractions en continu
-- ========================================================
-- Arrêté du 27 vendémiaire an X (Bulletin des lois, an X, n° 935) : « le
-- Faubourg » au Nord, « la Ville » au Sud. Aucun acte avant 2014.
--
--   § S1  l'atome entier 31781 quitte Saint-Flour-Nord sur 1968 → 1973-09-23
--         (artefact du COG de 1968 : une commune, un code de canton) ;
--   § S2  les fractions `31781#1519` et `#1520` reçoivent 1941 → 1985-03-10.
--
-- AURILLAC (15014) — n° 103 : quatre cantons de 1973 à 1985
-- =========================================================
-- Décrets n° 73-716 (JO du 25 juillet 1973), 82-51 (JO du 22 janvier 1982),
-- 85-73 (JO du 23 janvier 1985), tous trois dans `jorf_txt/`.
--   1973 : I (Crandelles, Jussac, Naucelles-Reilhac, Teissières-de-Cornet),
--          II (Saint-Paul-des-Landes, Sansac-de-Marmiesse, Ytrac),
--          III (Arpajon-sur-Cère, Labrousse, Prunet, Vézac, Vezels-Roussy),
--          IV (Giou-de-Mamou, Laroquevieille, Lascelle, Mandailles, Marmanhac,
--          Saint-Cirgues-de-Jordanne, Saint-Simon, Velzic, Yolet) ;
--   1982 : Arpajon-sur-Cère sort du III, qui n'a plus que sa part de ville ;
--   1985 : Jussac sort du I, qui n'a plus que sa part de ville.
-- Codes : 1502 = I, 1503 = II, 1524 = III, 1525 = IV (lu sur 1985 : 1503 porte
-- Saint-Paul, Sansac et Ytrac, 1502 la seule fraction, comme le décret).
--
--   § A1  l'atome entier 1915 quitte Aurillac-Nord sur 1968 → 1973-09-23 ;
--   § A2  fractions `1915#1502` (Nord) et `#1503` (Sud) sur 1941 → 1973-09-23 ;
--   § A3  quatre fractions sur 1973-09-23 → 1985-03-10 ;
--   § A4  Crandelles, Jussac, Naucelles, Teissières-de-Cornet : de 1527 (Jussac,
--         créé en 1985) à 1502, sur 1973-09-23 → 1985-03-10 ;
--   § A5  Arpajon, Labrousse, Prunet, Vézac, Vezels-Roussy : de 1526 (Arpajon,
--         créé en 1982) à 1524, sur 1973-09-23 → 1982-03-14 ;
--   § A6  Reilhac (atome 28822) : fondue dans Naucelles-Reilhac, sans canton en
--         base de 1973 à 1985 ; posée dans 1502 sur 1973-09-23 → 1985-03-10 ;
--   § A7  les noms : `unit_version` n'a rien entre 1941 et 1999. Aurillac-I à
--         IV (1973), I-Nord, II-Ouest, III-Sud (1982), I à III (1985-1999).
--
-- RÉVERSIBLE ET REJOUABLE : `p108_trace` porte ce qui a été posé, ce qui a
-- changé d'unité (avec l'ancienne) et ce qui a été retiré (avec son contenu).
-- Sous `appliquer`, le passage précédent est défait avant tout calcul.
--
-- Ensuite : `98` sous `appliquer` (recette des villes), puis l'export des
-- départements 14 et 15.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p108_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité, ou 'atome|unité|du|au' pour un retrait
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p108_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p108_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p108_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p108_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p108_trace;
\else
\echo ''
\echo '=== À blanc : si la trace ci-dessous n est pas vide, la base est DÉJÀ corrigée'
\echo '=== et les comptes qui suivent décrivent un second passage, pas le premier.'
SELECT quoi, count(*) FROM p108_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t108_unite, t108_retire, t108_pose, t108_nom;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t108_unite AS
-- § F1 — Falaise : les communes entières, tout ce qui se clôt avant 1941
SELECT 'F1' AS par, m.membership_id, m.atom_id, m.unit_id AS avant,
       CASE m.unit_id WHEN '1417' THEN '1418' ELSE '1417' END AS apres,
       m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id IN ('1417', '1418')
  AND  m.valid_to <= DATE '1941-01-01'
  AND  m.atom_id NOT LIKE '%#%'
UNION ALL
-- § A4 — Aurillac-I avant Jussac
SELECT 'A4', m.membership_id, m.atom_id, m.unit_id, '1502', m.valid_from, m.valid_to
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.niveau = 'canton' AND m.unit_id = '1527'
  AND  a.insee_geofla IN ('15056', '15083', '15140', '15233')
  AND  m.periode <@ daterange(DATE '1973-09-23', DATE '1985-03-10', '[)')
UNION ALL
-- § A5 — Aurillac-III avant Arpajon-sur-Cère
SELECT 'A5', m.membership_id, m.atom_id, m.unit_id, '1524', m.valid_from, m.valid_to
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.niveau = 'canton' AND m.unit_id = '1526'
  AND  a.insee_geofla IN ('15012', '15085', '15156', '15255', '15257')
  AND  m.periode <@ daterange(DATE '1973-09-23', DATE '1982-03-14', '[)');

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré : l'atome entier là où la ville a deux cantons
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t108_retire AS
SELECT CASE m.atom_id WHEN '1915' THEN 'A1' ELSE 'S1' END AS par,
       m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  ((m.atom_id = '1915'  AND m.unit_id = '1502')
     OR (m.atom_id = '31781' AND m.unit_id = '1519'))
  AND  m.periode <@ daterange(DATE '1941-01-01', DATE '1973-09-23', '[)');

-- ---------------------------------------------------------------------------
-- 3. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t108_pose (par text, atom_id text, unit_id text, du date, au date);
INSERT INTO t108_pose VALUES
  ('F3', '13442#1417', '1417', '1941-01-01', '1968-01-01'),
  ('F3', '13442#1418', '1418', '1941-01-01', '1968-01-01'),
  ('F3', '13442#1417', '1417', '1973-09-23', '1998-03-15'),
  ('F3', '13442#1418', '1418', '1973-09-23', '1998-03-15'),
  ('S2', '31781#1519', '1519', '1941-01-01', '1985-03-10'),
  ('S2', '31781#1520', '1520', '1941-01-01', '1985-03-10'),
  ('A2', '1915#1502',  '1502', '1941-01-01', '1973-09-23'),
  ('A2', '1915#1503',  '1503', '1941-01-01', '1973-09-23'),
  ('A3', '1915#1502',  '1502', '1973-09-23', '1985-03-10'),
  ('A3', '1915#1503',  '1503', '1973-09-23', '1985-03-10'),
  ('A3', '1915#1524',  '1524', '1973-09-23', '1985-03-10'),
  ('A3', '1915#1525',  '1525', '1973-09-23', '1985-03-10'),
  ('A6', '28822',      '1502', '1973-09-23', '1985-03-10');

CREATE TEMP TABLE t108_nom (unit_id text, nom text, du date, au date);
INSERT INTO t108_nom VALUES
  ('1502', 'Aurillac-I',        '1973-09-23', '1982-03-14'),
  ('1502', 'Aurillac-I-Nord',   '1982-03-14', '1985-03-10'),
  ('1502', 'Aurillac-I',        '1985-03-10', '1999-01-01'),
  ('1503', 'Aurillac-II',       '1973-09-23', '1982-03-14'),
  ('1503', 'Aurillac-II-Ouest', '1982-03-14', '1985-03-10'),
  ('1503', 'Aurillac-II',       '1985-03-10', '1999-01-01'),
  ('1524', 'Aurillac-III',      '1973-09-23', '1982-03-14'),
  ('1524', 'Aurillac-III-Sud',  '1982-03-14', '1985-03-10'),
  ('1524', 'Aurillac-III',      '1985-03-10', '1999-01-01'),
  ('1525', 'Aurillac-IV',       '1973-09-23', '1999-01-01');

\echo ''
\echo '=== 1. Ce qui sera fait, par paragraphe ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t108_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t108_retire GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t108_pose GROUP BY 1
ORDER BY 1;
-- Attendu au premier passage : F1 66, A4 8, A5 5 ; A1 2, S1 2 ; F3 4, S2 2,
-- A2 2, A3 4, A6 1.

\echo ''
\echo '=== 2. Falaise : qui change de canton (communes, 1815-1941) ==='
SELECT u.avant || ' → ' || u.apres AS echange, count(DISTINCT u.atom_id) AS communes,
       string_agg(DISTINCT n.nom, ', ' ORDER BY n.nom) AS noms
FROM   t108_unite u JOIN atom a USING (atom_id)
LEFT   JOIN noms_geofla n ON n.insee = a.insee_geofla
WHERE  u.par = 'F1' GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------------
-- 4. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint; deja boolean;
BEGIN
    SELECT EXISTS (SELECT 1 FROM p108_trace) INTO deja;
    IF deja THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    -- Falaise : l'état fautif doit être celui qu'on corrige. Si Damblainville
    -- (14216) est déjà dans 1418 en 1900, la source a été corrigée en amont et
    -- l'échange referait l'erreur dans l'autre sens.
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE m.niveau = 'canton' AND a.insee_geofla = '14216' AND m.atom_id NOT LIKE '%#%'
       AND m.periode @> DATE '1900-01-01' AND m.unit_id = '1417';
    IF n <> 1 THEN
        RAISE EXCEPTION 'FALAISE : Damblainville n''est pas dans 1417 en 1900 (% ligne). '
                        'L''inversion a peut-être été corrigée à la source : retirer le § F1.', n;
    END IF;
    -- … et l'état juste d'après 1968 doit être l'inverse.
    SELECT count(*) INTO n FROM membership m JOIN atom a USING (atom_id)
     WHERE m.niveau = 'canton' AND a.insee_geofla = '14216'
       AND m.periode @> DATE '1970-01-01' AND m.unit_id = '1418';
    IF n <> 1 THEN
        RAISE EXCEPTION 'FALAISE : Damblainville n''est pas dans 1418 en 1970 (% ligne) : '
                        'le témoin de l''inversion a disparu.', n;
    END IF;

    SELECT count(*) INTO n FROM t108_unite WHERE par = 'F1';
    IF n <> 66 THEN RAISE EXCEPTION 'F1 : % lignes à échanger, 66 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t108_unite WHERE par = 'A4';
    IF n <> 8 THEN RAISE EXCEPTION 'A4 : % lignes, 8 attendues (4 communes, 2 périodes).', n; END IF;
    SELECT count(*) INTO n FROM t108_unite WHERE par = 'A5';
    IF n <> 5 THEN RAISE EXCEPTION 'A5 : % lignes, 5 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t108_retire;
    IF n <> 4 THEN RAISE EXCEPTION 'A1 + S1 : % lignes à retirer, 4 attendues.', n; END IF;

    -- La période de chaque pose doit être libre pour son atome.
    SELECT count(*) INTO n FROM t108_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 3 ci-dessous).', n;
    END IF;
    SELECT count(*) INTO n FROM t108_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t108_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
END $$;

\echo ''
\echo '=== 3. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t108_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p108_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 5. Écrire
-- ---------------------------------------------------------------------------
-- 1417 et 1418 s'échangent : aucune contrainte ne porte sur l'unité (l'exclusion
-- est sur l'atome, le niveau et la période), l'échange se fait en un passage.
INSERT INTO p108_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t108_unite;
UPDATE membership m SET unit_id = u.apres FROM t108_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p108_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t108_retire;
DELETE FROM membership m USING t108_retire r WHERE r.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t108_pose
    RETURNING membership_id
)
INSERT INTO p108_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t108_nom
    RETURNING unit_version_id
)
INSERT INTO p108_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 4. Écrit ==='
SELECT quoi, count(*) FROM p108_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 6. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 5. Recette : communes et fractions par canton, à une date de chaque régime ==='
SELECT d.d AS a_la_date, m.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   (VALUES (DATE '1900-01-01'), (DATE '1960-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1983-01-01'), (DATE '1990-01-01')) d(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.d
                   AND m.unit_id IN ('1417', '1418', '1519', '1520',
                                     '1502', '1503', '1524', '1525', '1526', '1527')
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> d.d
GROUP  BY 1, 2, 3 ORDER BY 1, 2;
-- Attendu après application :
--   Falaise    1900 : 1417 = 27 communes + #1417 ; 1418 = 8 communes + #1418
--   Aurillac   1975 : 1502 = 4 (+ Reilhac = 5) ; 1503 = 3 ; 1524 = 5 ; 1525 = 9 ;
--                     1526 et 1527 vides
--              1983 : 1502 = 5 ; 1503 = 3 ; 1524 = fraction seule ; 1525 = 9 ; 1526 = 6
--              1990 : 1502 = fraction seule ; 1527 = 5
--   Saint-Flour      : les deux fractions à toutes les dates

\echo ''
\echo '=== 6. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT m.atom_id, m.unit_id, m.periode
FROM   membership m
WHERE  m.niveau = 'canton' AND m.atom_id IN ('1915', '31781', '13442');
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\echo '          python3 cartes/export_web.py 14 15 --partition --role histgis_carte'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 108
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 109 — ancien 109_ville_angouleme.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e109
-- ============================================================================
-- histgis — villes.sql § 109 : Angoulême de 1941 à 1982, deux fractions
--           en continu, et les noms de 1973 et de 1982
--
--   psql -d histgis -v etape=109 -f sql/villes.sql                      -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=109 -f sql/villes.sql
--
-- Inscrit l'entrée n° 77 de `cartes/a_inscrire_en_base.md`, à la demande
-- d'Adrien (10 octobre 2026). Même modèle que `108` ; à jouer AVANT `98`.
--
-- LES TEXTES
-- ==========
-- Deux cantons, Angoulême-1 et Angoulême-2, jusqu'en 1973 (limite fixée le
-- 16 mai 1863, `cantons/chronologie_cantonale.csv`).
-- Décret n° 73-654 du 13 juillet 1973 (JO du 17 juillet 1973,
-- `jorf_txt/JORF_19730717_164_col.txt`, l. 1209-1219) : Angoulême-Ville-I et
-- Angoulême-Ville-II sont « la portion de territoire de la ville d'Angoulême
-- comprise dans l'ancien premier (deuxième) canton » — la limite dans la ville
-- ne change pas ; les communes rurales vont à La Couronne, Ruelle et Soyaux.
-- Décret n° 82-25 du 15 janvier 1982 (JO du 16 janvier 1982,
-- `jorf_txt/JORF_19820116_13_col.txt`, l. 938-990) : Angoulême-Ouest, -Est et
-- -Nord remplacent les deux cantons. Codes du COG : 1602 = Est, 1603 = Nord,
-- 1634 = Ouest. Avant 1982, 1602 est le 1er canton (l'ouest et le sud de la
-- ville) et 1603 le 2e (l'est et le nord) : le code 1602 change de secteur en
-- 1982, les ancres des lignes de coupe sont donc datées.
--
-- CE QUE LA BASE AVAIT
-- ====================
--   1815-1941  `853#1602` et `853#1603`                       juste
--   1941-1968  rien pour la ville
--   1968-1973  l'atome entier 853 dans 1603 (Angoulême-2)     artefact du COG
--   1973-1982  rien
--   1982-2013  `853#1602`, `#1603`, `#1634`                   juste
--
--   § 1  l'atome entier 853 quitte 1603 sur 1968 → 1973-09-23 ;
--   § 2  les fractions `853#1602` et `853#1603` reçoivent 1941 → 1973-09-23 et
--        1973-09-23 → 1982-03-14 ;
--   § 3  les noms : Angoulême-Ville-I et -Ville-II (1973-09-23 → 1982-03-14),
--        Angoulême-Est, -Nord et -Ouest dès le 1982-03-14 (`unit_version` ne
--        les avait qu'à partir de 1999).
--
-- Réversible et rejouable : `p109_trace`. Ensuite `98` sous `appliquer`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p109_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_retire | unit_version_pose
    cle   text NOT NULL,
    avant text,            -- 'atome|unité|du|au' pour un retrait
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM unit_version v USING p109_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p109_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p109_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p109_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est déjà corrigée.'
SELECT quoi, count(*) FROM p109_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t109_retire, t109_pose, t109_nom;

CREATE TEMP TABLE t109_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.atom_id = '853' AND m.unit_id = '1603'
  AND  m.periode <@ daterange(DATE '1941-01-01', DATE '1982-03-14', '[)');

CREATE TEMP TABLE t109_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t109_pose VALUES
  -- coupé au 1973-09-23 : la limite ne change pas, mais le canton change de nom
  -- et perd ses communes rurales ; une ligne par régime, comme partout ailleurs
  ('853#1602', '1602', '1941-01-01', '1973-09-23'),
  ('853#1603', '1603', '1941-01-01', '1973-09-23'),
  ('853#1602', '1602', '1973-09-23', '1982-03-14'),
  ('853#1603', '1603', '1973-09-23', '1982-03-14');

CREATE TEMP TABLE t109_nom (unit_id text, nom text, du date, au date);
INSERT INTO t109_nom VALUES
  ('1602', 'Angoulême-Ville-I',  '1973-09-23', '1982-03-14'),
  ('1603', 'Angoulême-Ville-II', '1973-09-23', '1982-03-14'),
  ('1602', 'Angoulême-Est',      '1982-03-14', '1999-01-01'),
  ('1603', 'Angoulême-Nord',     '1982-03-14', '1999-01-01'),
  ('1634', 'Angoulême-Ouest',    '1982-03-14', '1999-01-01');

\echo ''
\echo '=== 1. Ce qui sera fait ==='
SELECT 'retiré' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au FROM t109_retire
UNION ALL SELECT 'posé', count(*), min(du), max(au) FROM t109_pose
UNION ALL SELECT 'nom', count(*), min(du), max(au) FROM t109_nom;
-- Attendu au premier passage : 2 retirés (1968 → 1973-09-23), 4 posés, 5 noms.

DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p109_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;
    SELECT count(*) INTO n FROM t109_retire;
    IF n <> 2 THEN RAISE EXCEPTION '§ 1 : % ligne(s) à retirer, 2 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t109_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION '§ 2 : % appartenance(s) occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t109_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION '§ 3 : % version(s) d''unité occupent déjà la période.', n; END IF;
    -- Le témoin des codes : en 1990, chacune des trois unités ne porte que sa fraction.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND m.unit_id IN ('1602', '1603', '1634')
       AND m.periode @> DATE '1990-01-01' AND m.atom_id LIKE '853#%';
    IF n <> 3 THEN RAISE EXCEPTION 'TÉMOIN : % fraction(s) d''Angoulême en 1990, 3 attendues.', n; END IF;
END $$;

\if :{?appliquer}
INSERT INTO p109_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t109_retire;
DELETE FROM membership m USING t109_retire r WHERE r.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t109_pose
    RETURNING membership_id
)
INSERT INTO p109_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t109_nom
    RETURNING unit_version_id
)
INSERT INTO p109_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 2. Écrit ==='
SELECT quoi, count(*) FROM p109_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. Recette : la ville à une date de chaque régime ==='
SELECT d.d AS a_la_date, m.atom_id, m.unit_id, coalesce(v.nom, u.nom) AS canton
FROM   (VALUES (DATE '1900-01-01'), (DATE '1960-01-01'), (DATE '1970-01-01'),
               (DATE '1975-01-01'), (DATE '1990-01-01')) d(d)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.d AND m.atom_id ~ '^853(#|$)'
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = m.unit_id AND v.periode @> d.d
ORDER  BY 1, 2;
-- Attendu après application : deux fractions jusqu'en 1982 (jamais l'atome
-- entier 853), trois ensuite ; Ville-I et Ville-II en 1975 ; Est, Nord et
-- Ouest en 1990.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\echo '          python3 cartes/export_web.py 16 --partition --role histgis_carte'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 109
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 112 — ancien 112_villes_date_du_decret.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e112
-- ============================================================================
-- histgis — villes.sql § 112 : premier lot de
--           `cartes/a_inscrire_en_base.md` — les villes que la base date du
--           COG et que le Journal officiel date du décret
--
--   psql -d histgis -v etape=112 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=112 -f sql/villes.sql
--
-- Inscrit, à la demande d'Adrien (11 octobre 2026), les entrées n° 3, 8, 9,
-- 11, 12, 13, 16, 18, 19, 30, 36, 48, 49, 80, 81, 83, 84, 85, 86, 88, 89, 90,
-- 91, 95 et 99 de `cartes/a_inscrire_en_base.md`. Même modèle que `108` et
-- `109` ; même place : après `107`, AVANT `98`.
--
-- CE QUE CE LOT A EN COMMUN
-- =========================
-- Les unités existent, les fractions existent. La base fait commencer les
-- fractions à la date où le COG les montre (1982, 1985, 1988, 1992, 1998) ;
-- le décret les crée plus tôt, et entre les deux la ville n'a aucun canton.
-- Rien n'est créé ici : ni unité, ni atome. Ce qui demande une unité nouvelle
-- (Bourg-I à III, Gap-Est, Manosque-Sud, Antibes-Nord, Cannes-Ouest,
-- Chalon-Ville, Montluçon-Nord…), un arbitrage ou un texte reste dans
-- `a_inscrire_en_base.md`.
--
-- DATES : celles de la base autour du trou. Une recomposition vaut au premier
-- tour du renouvellement qui suit (règle de `75`, reprise par `110`) :
-- 1973-09-23, 1982-03-14, 1985-03-10, 1992-03-22, 1998-03-15. Les trous
-- finissent à la date COG de la fraction (1988-09-25 dans l'Aube, l'Aveyron
-- et les Alpes-de-Haute-Provence).
--
-- PAR ENTRÉE (`par` = n° de l'entrée)
-- ===================================
--   3  OYONNAX — décret 82-77 (JO du 26 janvier 1982, art. 2). La ville
--      entière dans 0123 de 1973 à 1982, puis `25988#0123` (Nord) et `#0141`
--      (Sud) de 1982 à 1998 ; Bellignat, Groissiat, Martignat et Géovreisset
--      dans 0123 puis 0141. Le JO écrit « Géovreissiat » (01170, canton de
--      Nantua) : c'est Géovreisset (01171), limitrophe d'Oyonnax, que la base
--      et le COG mettent dans Oyonnax-Sud en 1998.
--   8  TROYES — décret 73-652 (JO du 17 juillet 1973, art. 1er à 3). Les sept
--      fractions de 1973 à 1988. Communes rurales lues au décret :
--      Saint-Parres-aux-Tertres (I, 1022) ; Villeloup (IV, 1029) ;
--      Laines-aux-Bois, Saint-André-les-Vergers, Saint-Germain (VI, 1031) ;
--      Bréviandes, Saint-Julien-les-Villas, Rosières (VII, 1032).
--  85  LA CHAPELLE-SAINT-LUC — décret 85-71 (JO du 23 janvier 1985) :
--      `8317#1033` et `8317#1029` de 1985 à 1988. Canton de Sainte-Savine
--      (1028, décret 73-652, art. 2) : Macey, Montgueux, La Rivière-de-Corps,
--      Sainte-Savine, Torvilliers de 1973 à 1988 ; Les Noës-près-Troyes dans
--      1028 jusqu'en 1985, puis dans 1033.
--  13  VICHY — décret 73-713 (JO du 25 juillet 1973) : `39750#0329` (Nord) et
--      `#0330` (Sud) de 1973 à 1985. Abrest, Saint-Yorre et Le Vernet passent
--      de 0335 (Cusset-Sud, créé en 1985) à 0330 (Vichy-Sud) sur 1973-1985.
--  19  CUSSET — décret 85-82 (JO du 24 janvier 1985) : avant lui le canton de
--      Cusset (0306) est entier. La ville, Busset, Mariol, Molles et La
--      Chapelle dans 0306 de 1973 à 1985.
--  16  BRIANÇON — décret 73-651 : `5879#0506` (Nord) et `#0525` (Sud) de 1973
--      à 1982.
--  18  DIGNE — décret 73-714 : `11835#0408` (Est) et `#0431` (Ouest) de 1973 à
--      1988 ; Entrages, La Robine-sur-Galabre et Marcoux dans 0408.
--  30  CREIL — décret 73-668 : `10978#6011` et `#6038` de 1973 à 1998 ;
--      Nogent-sur-Oise et Villers-Saint-Paul dans 6011.
--  36  MAYENNE — la Mayenne sépare Est et Ouest depuis 1802, aucun acte
--      ensuite : les deux fractions de 1941 à 1992 ; l'atome entier quitte
--      Mayenne-Ouest en 1968-1973 (artefact du COG de 1968).
--  49  POITIERS — limite fixée le 16 avril 1862, cinq cantons en 1973 : Nord
--      et Sud de 1941 à 1973 ; l'atome entier quitte Poitiers-Sud en
--      1968-1973. Le régime de 1973-1982 (cinq cantons) n'est PAS inscrit.
--  80  GRASSE — décret 85-143 : la ville entière dans 0610 de 1973 à 1985,
--      `16069#0610` (Sud) et `#0651` (Nord) de 1985 à 1998.
--  81  MENTON — décret du 21 février 1997, effet en mars 1998 : Menton,
--      Gorbio, Roquebrune-Cap-Martin et Sainte-Agnès dans 0613 de 1973 à 1998.
--  83  SEDAN — décret 73-715 : `35814#0826`, `#0827`, `#0836` de 1973 à 1982.
--  84  ROMILLY-SUR-SEINE — décret 73-652, art. 4 : `29547#1020` et `#1027` de
--      1973 à 1988.
--  86  PAMIERS — décret 84-1223 : la ville entière dans 0912 de 1955 à 1985.
--  88  NARBONNE — décret 73-653 : les trois fractions et Bages (1134) de 1973
--      à 1998.
--  89  MILLAU — décret 73-762 : `22497#1217` (Est) et `#1244` (Ouest) de 1973
--      à 1988.
--  90  RODEZ — décrets 73-762 et 82-24 : `29437#1245` (Ouest) et `#1228` (Est)
--      de 1973 à 1988, `#1246` (Nord) de 1982 à 1988 ; Le Monastère et
--      Sainte-Radegonde dans 1228 ; Onet-le-Château et Sébazac-Concourès dans
--      1228 puis 1246 ; Olemps dans 1245 de 1982 à 1988.
--  91  ISTRES — décret 91-209, effet en mars 1992 : Istres, Fos-sur-Mer et
--      Saint-Mitre-les-Remparts dans 1311 de 1973 à 1992. Miramas n'est PAS
--      posée : son passage de Salon à Istres reste à dater.
--  95  MARTIGUES — même décret : Martigues et Port-de-Bouc dans 1325 de 1973
--      à 1992.
--  99  USSEL — décret 85-129 : la ville entière dans 1927 de 1955 à 1985 ;
--      Chaveroche, Lignareix, Saint-Angel et Saint-Pardoux-le-Vieux dans 1927
--      de 1982 à 1985.
--
-- LES NOMS (`unit_version` n'a rien entre 1941 et 1999 pour ces unités)
--   9, 11, 12, 48 : Soissons-Nord, Laon-Nord, Saint-Quentin-Centre, La
--   Roche-sur-Yon-Nord dès 1973 ; et, pour les entrées ci-dessus qui le
--   demandent, le nom que le décret donne à sa date.
--
-- CE QUE CE FICHIER NE FAIT PAS
--   le trou général 1941-1968 des communes (`93`, `97`) ; les régimes que
--   seule une unité nouvelle porterait ; les ancres et les lignes de coupe,
--   qui sont dans `cartes/coupes_ville*.csv` et que `98` relit.
--
-- RÉVERSIBLE ET REJOUABLE : `p112_trace`, comme `p108_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p112_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité, ou 'atome|unité|du|au' pour un retrait
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p112_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p112_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p112_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p112_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p112_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p112_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t112_unite, t112_retire, t112_pose, t112_nom, t112_deja;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité — n° 13 : Vichy-Sud avant Cusset-Sud
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t112_unite AS
SELECT 13 AS par, m.membership_id, m.atom_id, m.unit_id AS avant, '0330'::text AS apres,
       m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id = '0335'
  AND  m.atom_id IN ('75', '35031', '39463')        -- Abrest, Saint-Yorre, Le Vernet
  AND  m.periode <@ daterange(DATE '1973-09-23', DATE '1985-03-10', '[)');

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré : l'atome entier là où la ville a deux cantons
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t112_retire AS
SELECT CASE m.atom_id WHEN '21721' THEN 36 ELSE 49 END AS par,
       m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  ((m.atom_id = '21721' AND m.unit_id = '5321')      -- Mayenne dans Mayenne-Ouest
     OR (m.atom_id = '27358' AND m.unit_id = '8622'))     -- Poitiers dans Poitiers-Sud
  AND  m.periode <@ daterange(DATE '1941-01-01', DATE '1973-09-23', '[)');

-- ---------------------------------------------------------------------------
-- 3. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t112_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t112_pose VALUES
  -- 3 — Oyonnax
  ( 3, '25988',      '0123', '1973-09-23', '1982-03-14'),
  ( 3, '25988#0123', '0123', '1982-03-14', '1998-03-15'),
  ( 3, '25988#0141', '0141', '1982-03-14', '1998-03-15'),
  ( 3, '3478',       '0123', '1973-09-23', '1982-03-14'),   -- Bellignat
  ( 3, '3478',       '0141', '1982-03-14', '1998-03-15'),
  ( 3, '15332',      '0123', '1973-09-23', '1982-03-14'),   -- Géovreisset
  ( 3, '15332',      '0141', '1982-03-14', '1998-03-15'),
  ( 3, '16248',      '0123', '1973-09-23', '1982-03-14'),   -- Groissiat
  ( 3, '16248',      '0141', '1982-03-14', '1998-03-15'),
  ( 3, '21425',      '0123', '1973-09-23', '1982-03-14'),   -- Martignat
  ( 3, '21425',      '0141', '1982-03-14', '1998-03-15'),
  -- 8 — Troyes
  ( 8, '38334#1022', '1022', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1023', '1023', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1024', '1024', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1029', '1029', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1030', '1030', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1031', '1031', '1973-09-23', '1988-09-25'),
  ( 8, '38334#1032', '1032', '1973-09-23', '1988-09-25'),
  ( 8, '34098',      '1022', '1973-09-23', '1988-09-25'),   -- Saint-Parres-aux-Tertres
  ( 8, '40243',      '1029', '1973-09-23', '1988-09-25'),   -- Villeloup
  ( 8, '18378',      '1031', '1973-09-23', '1988-09-25'),   -- Laines-aux-Bois
  ( 8, '30372',      '1031', '1973-09-23', '1988-09-25'),   -- Saint-André-les-Vergers
  ( 8, '32021',      '1031', '1973-09-23', '1988-09-25'),   -- Saint-Germain
  ( 8, '5859',       '1032', '1973-09-23', '1988-09-25'),   -- Bréviandes
  ( 8, '32638',      '1032', '1973-09-23', '1988-09-25'),   -- Saint-Julien-les-Villas
  ( 8, '29958',      '1032', '1973-09-23', '1988-09-25'),   -- Rosières-près-Troyes
  -- 85 — La Chapelle-Saint-Luc et le canton de Sainte-Savine
  (85, '8317#1029',  '1029', '1985-03-10', '1988-09-25'),
  (85, '8317#1033',  '1033', '1985-03-10', '1988-09-25'),
  (85, '25092',      '1028', '1973-09-23', '1985-03-10'),   -- Les Noës-près-Troyes
  (85, '25092',      '1033', '1985-03-10', '1988-09-25'),
  (85, '20478',      '1028', '1973-09-23', '1988-09-25'),   -- Macey
  (85, '23478',      '1028', '1973-09-23', '1988-09-25'),   -- Montgueux
  (85, '29268',      '1028', '1973-09-23', '1988-09-25'),   -- La Rivière-de-Corps
  (85, '31585',      '1028', '1973-09-23', '1988-09-25'),   -- Sainte-Savine
  (85, '37780',      '1028', '1973-09-23', '1988-09-25'),   -- Torvilliers
  -- 13 — Vichy
  (13, '39750#0329', '0329', '1973-09-23', '1985-03-10'),
  (13, '39750#0330', '0330', '1973-09-23', '1985-03-10'),
  -- 19 — Cusset
  (19, '11413',      '0306', '1973-09-23', '1985-03-10'),
  (19, '6363',       '0306', '1973-09-23', '1985-03-10'),   -- Busset
  (19, '21241',      '0306', '1973-09-23', '1985-03-10'),   -- Mariol
  (19, '22757',      '0306', '1973-09-23', '1985-03-10'),   -- Molles
  (19, '8160',       '0306', '1973-09-23', '1985-03-10'),   -- La Chapelle
  -- 16 — Briançon
  (16, '5879#0506',  '0506', '1973-09-23', '1982-03-14'),
  (16, '5879#0525',  '0525', '1973-09-23', '1982-03-14'),
  -- 18 — Digne
  (18, '11835#0408', '0408', '1973-09-23', '1988-09-25'),
  (18, '11835#0431', '0431', '1973-09-23', '1988-09-25'),
  (18, '12658',      '0408', '1973-09-23', '1988-09-25'),   -- Entrages
  (18, '29301',      '0408', '1973-09-23', '1988-09-25'),   -- La Robine-sur-Galabre
  (18, '21097',      '0408', '1973-09-23', '1988-09-25'),   -- Marcoux
  -- 30 — Creil
  (30, '10978#6011', '6011', '1973-09-23', '1998-03-15'),
  (30, '10978#6038', '6038', '1973-09-23', '1998-03-15'),
  (30, '25108',      '6011', '1973-09-23', '1998-03-15'),   -- Nogent-sur-Oise
  (30, '40522',      '6011', '1973-09-23', '1998-03-15'),   -- Villers-Saint-Paul
  -- 36 — Mayenne
  (36, '21721#5320', '5320', '1941-01-01', '1992-03-22'),
  (36, '21721#5321', '5321', '1941-01-01', '1992-03-22'),
  -- 49 — Poitiers
  (49, '27358#8621', '8621', '1941-01-01', '1973-09-23'),
  (49, '27358#8622', '8622', '1941-01-01', '1973-09-23'),
  -- 80 — Grasse
  (80, '16069',      '0610', '1973-09-23', '1985-03-10'),
  (80, '16069#0610', '0610', '1985-03-10', '1998-03-15'),
  (80, '16069#0651', '0651', '1985-03-10', '1998-03-15'),
  -- 81 — Menton
  (81, '22015',      '0613', '1973-09-23', '1998-03-15'),
  (81, '15734',      '0613', '1973-09-23', '1998-03-15'),   -- Gorbio
  (81, '29422',      '0613', '1973-09-23', '1998-03-15'),   -- Roquebrune-Cap-Martin
  (81, '31238',      '0613', '1973-09-23', '1998-03-15'),   -- Sainte-Agnès
  -- 83 — Sedan
  (83, '35814#0826', '0826', '1973-09-23', '1982-03-14'),
  (83, '35814#0827', '0827', '1973-09-23', '1982-03-14'),
  (83, '35814#0836', '0836', '1973-09-23', '1982-03-14'),
  -- 84 — Romilly-sur-Seine
  (84, '29547#1020', '1020', '1973-09-23', '1988-09-25'),
  (84, '29547#1027', '1027', '1973-09-23', '1988-09-25'),
  -- 86 — Pamiers
  (86, '26103',      '0912', '1955-01-01', '1985-03-10'),
  -- 88 — Narbonne
  (88, '24587#1124', '1124', '1973-09-23', '1998-03-15'),
  (88, '24587#1133', '1133', '1973-09-23', '1998-03-15'),
  (88, '24587#1134', '1134', '1973-09-23', '1998-03-15'),
  (88, '2358',       '1134', '1973-09-23', '1998-03-15'),   -- Bages
  -- 89 — Millau
  (89, '22497#1217', '1217', '1973-09-23', '1988-09-25'),
  (89, '22497#1244', '1244', '1973-09-23', '1988-09-25'),
  -- 90 — Rodez : une ligne par régime pour la ville, la limite change en 1982
  (90, '29437#1228', '1228', '1973-09-23', '1982-03-14'),
  (90, '29437#1245', '1245', '1973-09-23', '1982-03-14'),
  (90, '29437#1228', '1228', '1982-03-14', '1988-09-25'),
  (90, '29437#1245', '1245', '1982-03-14', '1988-09-25'),
  (90, '29437#1246', '1246', '1982-03-14', '1988-09-25'),
  (90, '22792',      '1228', '1973-09-23', '1988-09-25'),   -- Le Monastère
  (90, '31565',      '1228', '1973-09-23', '1988-09-25'),   -- Sainte-Radegonde
  (90, '25606',      '1228', '1973-09-23', '1982-03-14'),   -- Onet-le-Château
  (90, '25606',      '1246', '1982-03-14', '1988-09-25'),
  (90, '10075',      '1228', '1973-09-23', '1982-03-14'),   -- Sébazac-Concourès
  (90, '10075',      '1246', '1982-03-14', '1988-09-25'),
  (90, '25528',      '1245', '1982-03-14', '1988-09-25'),   -- Olemps
  -- 91 — Istres
  (91, '17661',      '1311', '1973-09-23', '1992-03-22'),
  (91, '14545',      '1311', '1973-09-23', '1992-03-22'),   -- Fos-sur-Mer
  (91, '33741',      '1311', '1973-09-23', '1992-03-22'),   -- Saint-Mitre-les-Remparts
  -- 95 — Martigues
  (95, '21437',      '1325', '1973-09-23', '1992-03-22'),
  (95, '27653',      '1325', '1973-09-23', '1992-03-22'),   -- Port-de-Bouc
  -- 99 — Ussel
  (99, '38492',      '1927', '1955-01-01', '1985-03-10'),
  (99, '9026',       '1927', '1982-03-14', '1985-03-10'),   -- Chaveroche
  (99, '19527',      '1927', '1982-03-14', '1985-03-10'),   -- Lignareix
  (99, '30432',      '1927', '1982-03-14', '1985-03-10'),   -- Saint-Angel
  (99, '33945',      '1927', '1982-03-14', '1985-03-10');   -- Saint-Pardoux-le-Vieux

CREATE TEMP TABLE t112_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t112_nom VALUES
  ( 9, '0231', 'Soissons-Nord',           '1973-09-23', '1999-01-01'),
  (11, '0218', 'Laon-Nord',               '1973-09-23', '1999-01-01'),
  (12, '0228', 'Saint-Quentin-Centre',    '1973-09-23', '1999-01-01'),
  (48, '8523', 'La Roche-sur-Yon-Nord',   '1973-09-23', '1999-01-01'),
  (30, '6011', 'Creil-Nogent-sur-Oise',   '1973-09-23', '1999-01-01'),
  (80, '0610', 'Grasse-Sud',              '1985-03-10', '1999-01-01'),
  (83, '0827', 'Sedan-Est',               '1973-09-23', '1999-01-01'),
  (84, '1020', 'Romilly-sur-Seine-I',     '1973-09-23', '1999-01-01'),
  (84, '1027', 'Romilly-sur-Seine-II',    '1973-09-23', '1999-01-01'),
  (86, '0912', 'Pamiers-Ouest',           '1985-03-10', '1999-01-01'),
  (88, '1124', 'Narbonne-Est',            '1973-09-23', '1999-01-01'),
  (88, '1133', 'Narbonne-Ouest',          '1973-09-23', '1999-01-01'),
  (88, '1134', 'Narbonne-Sud',            '1973-09-23', '1999-01-01'),
  (89, '1217', 'Millau-Est',              '1973-09-23', '1999-01-01'),
  (90, '1228', 'Rodez-Est',               '1973-09-23', '1999-01-01'),
  (91, '1311', 'Istres-Nord',             '1992-03-22', '1999-01-01'),
  (95, '1325', 'Martigues-Est',           '1992-03-22', '1999-01-01'),
  (99, '1927', 'Ussel-Est',               '1985-03-10', '1999-01-01');

-- Une pose que la base porte DÉJÀ, sur toute sa période et au MÊME canton,
-- n'est pas un conflit : c'est ce fichier qui arrive après une lecture qui
-- l'a rattrapé. Cas du 19 octobre 2026 : `composition_jo.py` lit désormais
-- les communes de Troyes-VI et VII (décret 73-652) qu'il perdait, `75` et
-- `95` y posent les six communes rurales du n° 8 à la même unité et aux mêmes
-- dates. On les retire de la pose, et on le dit ; tout autre recouvrement
-- reste refusé par le § 4.
CREATE TEMP TABLE t112_deja AS
SELECT p.* FROM t112_pose p
WHERE  NOT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.du, p.au, '[)') AND m.unit_id <> p.unit_id)
  AND  (SELECT sum(upper(m.periode * daterange(p.du, p.au, '[)')) - lower(m.periode * daterange(p.du, p.au, '[)')))
          FROM membership m
         WHERE m.atom_id = p.atom_id AND m.niveau = 'canton' AND m.unit_id = p.unit_id
           AND m.periode && daterange(p.du, p.au, '[)')
           AND NOT EXISTS (SELECT 1 FROM p112_trace t
                            WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text))
       = p.au - p.du;
DELETE FROM t112_pose p USING t112_deja d
 WHERE d.atom_id = p.atom_id AND d.du = p.du AND d.unit_id = p.unit_id;

-- Une pose dont un BOUT est déjà porté par la base, au MÊME canton et d'un
-- seul tenant, est raccourcie à ce qui manque (`rogne_poses`, socle.sql § 03,
-- 19 décembre 2026) : `79` remonte désormais certains rattachements de 1999
-- jusqu'en 1985 ou 1982, au même canton que la pose datée ici de la date COG.
DROP TABLE IF EXISTS t112_rogne;
CREATE TEMP TABLE t112_rogne AS SELECT * FROM rogne_poses('t112_pose', 'p112_trace');

\echo ''
\echo '=== 0. Poses déjà portées par la base, au même canton (retirées de la pose) ==='
SELECT par, atom_id, unit_id, du, au FROM t112_deja ORDER BY par, atom_id;

\echo ''
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT atom_id, unit_id, du, au, du_neuf, au_neuf FROM t112_rogne ORDER BY atom_id;

\echo ''
\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t112_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t112_retire GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t112_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t112_nom GROUP BY 1
ORDER BY 1, 2;
-- Attendu au premier passage : 6 changements d'unité (n° 13), 4 retraits
-- (n° 36 et 49, deux chacun), 98 poses, 18 noms.

-- ---------------------------------------------------------------------------
-- 4. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p112_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) INTO n FROM t112_unite;
    IF n <> 6 THEN RAISE EXCEPTION 'N° 13 : % ligne(s) à changer d''unité, 6 attendues '
                                   '(Abrest, Saint-Yorre, Le Vernet, deux périodes).', n; END IF;
    SELECT count(*) INTO n FROM t112_retire;
    IF n <> 4 THEN RAISE EXCEPTION 'N° 36 et 49 : % ligne(s) à retirer, 4 attendues.', n; END IF;

    SELECT count(*) INTO n FROM t112_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t112_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM t112_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) posées hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t112_pose a JOIN t112_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré.
    SELECT count(*) INTO n FROM t112_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, à gauche
    -- ou à droite : on comble un trou, on ne pose pas une période isolée.
    SELECT count(*) INTO n FROM t112_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au))
       AND NOT EXISTS (SELECT 1 FROM t112_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au));
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine.', n; END IF;

    SELECT count(*) INTO n FROM t112_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t112_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;

    -- Témoin du n° 13 : Vichy-Sud (0330) n'a aucune commune entière avant 1985.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND m.unit_id = '0330' AND m.atom_id NOT LIKE '%#%'
       AND m.periode && daterange(DATE '1973-09-23', DATE '1985-03-10', '[)');
    IF n <> 0 THEN RAISE EXCEPTION 'N° 13 : 0330 a déjà % commune(s) entre 1973 et 1985.', n; END IF;
END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t112_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p112_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 5. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p112_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t112_unite;
UPDATE membership m SET unit_id = u.apres FROM t112_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p112_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t112_retire;
DELETE FROM membership m USING t112_retire r WHERE r.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t112_pose
    RETURNING membership_id
)
INSERT INTO p112_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t112_nom
    RETURNING unit_version_id
)
INSERT INTO p112_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Écrit ==='
SELECT quoi, count(*) FROM p112_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 6. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t112_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t112_pose);
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 112
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 114 — ancien 114_villes_lot_2.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e114
-- ============================================================================
-- histgis — villes.sql § 114 : deuxième lot de
--           `cartes/a_inscrire_en_base.md` — ce qui s'inscrit sans créer
--           d'unité ni de fraction
--
--   psql -d histgis -v etape=114 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=114 -f sql/villes.sql
--
-- Inscrit, avec l'accord d'Adrien (13 octobre 2026), tout ou partie des
-- entrées n° 4, 21, 24, 25, 27, 28, 29, 31, 32, 33, 34, 35, 37, 41, 50, 51,
-- 53, 55, 59, 60, 64, 67, 71, 72, 73, 75, 79, 87, 92, 94, 96, 98, 102, 105,
-- 106, 107, 108 et 109. Même modèle que `112` ; même place : après `112`,
-- AVANT `98`.
--
-- QUATRE GESTES
-- =============
--   posé     une période sans canton reçoit le sien (fraction, ville entière
--            ou commune rurale nommée par l'entrée) ;
--   retiré   l'atome entier là où la ville a ses fractions (artefact du COG
--            de 1968), ou une fraction rangée sous le code d'un autre canton
--            (Douai sous Dunkerque-Est, Valenciennes sous Hautmont, Boulogne
--            sous Calais-Nord-Ouest, Carcassonne entière en 1968,
--            Cognac sous Confolens-Sud), ou une appartenance sans objet
--            (Wattrelos à Roubaix-Ouest après 1892, Lamécourt de l'Oise dans
--            Sedan-Est) ;
--   changé d'unité  Rennes 1815-1941 (les communes rurales étaient décalées
--            d'un canton : 3530 → 3531 → 3532 → 3530), Javrezac hors de
--            Confolens-Sud, Falicon, Saint-André et La Trinité dans Nice-VII
--            de 1973 à 1982 ;
--   borne déplacée  Aubagne : 2004-03-21 (cantonales) au lieu du 2005-01-01
--            (COG), pour la ville et les cinq communes d'Aubagne-Est.
--
-- DATES : règle de `75` et de `112`, le premier tour qui suit le décret
-- (1973-09-23, 1976-03-07, 1982-03-14, 1985-03-10, 1992-03-22, 1998-03-15,
-- 2004-03-21). Un régime sans acte connu est posé en continu depuis 1941.
--
-- CE QUE CE FICHIER NE FAIT PAS (reste dans `a_inscrire_en_base.md`)
--   toute unité ou fraction à créer (Bourg, Gap, Manosque, Antibes, Cannes,
--   Chalon, Montluçon-Nord, Caen-V, La Rochelle…) ; Rochefort avant 1852 ;
--   Melun de 1941 à 1976 ; Méricourt de 1973 à 1985 ; Le Cannet de 1955 à
--   1968 ; les communes rurales que l'entrée ne nomme pas ; les fractions de
--   1968 accrochées à un autre atome (Saint-Brieuc `30713#2244`, Tulle
--   `15794#1925` et `15506#1926`, Rennes `25690#3532`, Caen `29307#1409`,
--   Cognac `28814#1613`), qui restent en place.
--
-- RÉVERSIBLE ET REJOUABLE : `p114_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p114_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | membership_borne | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité ; 'atome|unité|du|au' pour un retrait ; 'du|au' pour une borne
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p114_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p114_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
-- Les bornes d'Aubagne se rendent en deux temps, à cause de l'exclusion
-- `membership_non_chevauchant` : d'abord les fins qui reculent… non : ici
-- toutes les lignes reculent ou avancent du même pas, on rend les débuts puis
-- les fins dans l'ordre qui n'empiète jamais.
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date
  FROM p114_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_from <> split_part(t.avant, '|', 1)::date;
UPDATE membership m SET valid_to = split_part(t.avant, '|', 2)::date
  FROM p114_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_to <> split_part(t.avant, '|', 2)::date;
-- Rennes est une permutation : l'exclusion ne porte pas sur l'unité, un seul
-- UPDATE suffit.
UPDATE membership m SET unit_id = t.avant FROM p114_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p114_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p114_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p114_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t114_unite, t114_retire, t114_pose, t114_nom, t114_borne, t114_retire_v, t114_deja, t114_fait_amont;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t114_unite AS
-- n° 64 — Rennes, 1815-1941 : Cesson, Chantepie, Acigné, Vern au Sud-Est ;
-- Saint-Jacques, Vezin, Bruz, Noyal… au Sud-Ouest ; Pacé, Parthenay au
-- Nord-Ouest. De 1954 à 1973 la base les range déjà ainsi.
SELECT 64 AS par, m.membership_id, m.atom_id, m.unit_id AS avant,
       CASE m.unit_id WHEN '3530' THEN '3531' WHEN '3531' THEN '3532' ELSE '3530' END AS apres,
       m.valid_from, m.valid_to
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.niveau = 'canton' AND m.unit_id IN ('3530', '3531', '3532') AND NOT a.fraction
  AND  m.periode <@ daterange(DATE '1815-01-01', DATE '1941-01-01', '[)')
UNION ALL
-- n° 106 — Javrezac (canton de Cognac) sous Confolens-Sud en 1968-1973
SELECT 106, m.membership_id, m.atom_id, m.unit_id, '1613', m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id = '1615' AND m.atom_id = '17815'
  AND  m.periode <@ daterange(DATE '1968-01-01', DATE '1973-09-23', '[)')
UNION ALL
-- n° 102 — Falicon, Saint-André, La Trinité : Nice-VII (décret 73-811), le
-- XIII n'est créé qu'en 1982
SELECT 102, m.membership_id, m.atom_id, m.unit_id, '0637', m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id = '0643' AND m.atom_id IN ('13451', '30364', '38247')
  AND  m.periode <@ daterange(DATE '1973-09-23', DATE '1982-03-14', '[)');

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t114_retire_v (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t114_retire_v VALUES
  ( 29, '3332',       '6004', '1968-01-01', '1973-09-23'),   -- Beauvais entière au Sud-Ouest
  ( 35, '25044',      '7920', '1968-01-01', '1973-09-23'),   -- Niort entière dans Niort-1
  ( 37, '38367',      '1926', '1968-01-01', '1982-03-14'),   -- Tulle entière dans Tulle-Sud
  ( 41, '35529',      '4929', '1968-01-01', '1973-09-23'),   -- Saumur entière au Sud
  (105, '9804',       '1615', '1968-01-01', '1973-09-23'),   -- Cognac sous Confolens-Sud
  (107, '29352',      '1721', '1968-01-01', '1973-09-23'),   -- Rochefort entière au Nord
  ( 27, '38657#5969', '5969', '1968-01-01', '1982-03-14'),   -- Valenciennes sous Hautmont
  ( 53, '12105#5925', '5925', '1968-01-01', '1982-03-14'),   -- Douai sous Dunkerque-Est
  ( 31, '5200#6215',  '6215', '1968-01-01', '1973-09-23'),   -- Boulogne sous Calais-Nord-Ouest
  -- Carcassonne : jusqu'au 21 octobre 2026, une ligne de Cenne-Monestiés lue sous le
  -- code de Carcassonne (Castelnaudary-Nord) la coupait en deux fractions, #1107 et
  -- #1109, et l'on retirait #1109. `58` retire désormais cette ligne
  -- (`cog1968/c68_codes_corriges.csv`) : Carcassonne arrive ENTIÈRE dans 1107, et
  -- c'est l'atome entier qu'on retire, ses fractions 1107 et 1108 étant posées au § 4.
  ( 87, '6912',       '1107', '1968-01-01', '1973-09-23'),   -- Carcassonne entière dans Carcassonne-I
  ( 28, '41221#5954', '5954', '1892-01-01', '1941-01-01'),   -- Wattrelos à Roubaix-Ouest après 1892
  ( 83, '18451',      '0827', '1973-09-23', '1982-03-14');   -- Lamécourt (Oise) dans Sedan-Est
CREATE TEMP TABLE t114_retire AS
SELECT r.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   t114_retire_v r
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                   AND m.periode <@ daterange(r.du, r.au, '[)');

-- ---------------------------------------------------------------------------
-- 3. Les bornes d'Aubagne — n° 92, décret 2003-156, cantonales du 21 mars 2004
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t114_borne AS
SELECT 92 AS par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_from END AS du,
       CASE WHEN m.valid_to   = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_to   END AS au
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  m.atom_id IN ('1600', '1600#1305', '1600#1354',
                     '11295', '15233', '29622', '7049', 'N13119')   -- Cuges, Gémenos, Roquefort, Cassis, Carnoux
  AND  (m.valid_from = DATE '2005-01-01' OR m.valid_to = DATE '2005-01-01');

-- ---------------------------------------------------------------------------
-- 4. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t114_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t114_pose VALUES
  -- 4 — Aix : Nord / Sud continu de 1801 à 1982, trois cantons en 1982 (82-119)
  (  4, '320#1301',   '1301', '1941-01-01', '1968-01-01'),
  (  4, '320#1302',   '1302', '1941-01-01', '1968-01-01'),
  (  4, '320#1301',   '1301', '1973-09-23', '1982-03-14'),
  (  4, '320#1302',   '1302', '1973-09-23', '1982-03-14'),
  (  4, '320#1301',   '1301', '1982-03-14', '1992-03-22'),
  (  4, '320#1302',   '1302', '1982-03-14', '1992-03-22'),
  (  4, '320#1347',   '1347', '1982-03-14', '1992-03-22'),
  (  4, '12545',      '1302', '1973-09-23', '1992-03-22'),   -- Éguilles
  (  4, '21864',      '1302', '1973-09-23', '1992-03-22'),   -- Meyreuil
  -- 21 — Cagnes : canton entier jusqu'en 1982, deux puis trois cantons
  ( 21, '6536',       '0605', '1973-09-23', '1982-03-14'),
  ( 21, '32881',      '0605', '1973-09-23', '1998-03-15'),   -- Saint-Laurent-du-Var
  ( 21, '33975',      '0605', '1973-09-23', '1982-03-14'),   -- Saint-Paul
  ( 21, '40307',      '0605', '1973-09-23', '1982-03-14'),   -- Villeneuve-Loubet
  ( 21, '9863',       '0605', '1973-09-23', '1982-03-14'),   -- La Colle-sur-Loup
  ( 21, '6536#0605',  '0605', '1982-03-14', '1985-03-10'),
  ( 21, '6536#0645',  '0645', '1982-03-14', '1985-03-10'),
  ( 21, '6536#0605',  '0605', '1985-03-10', '1998-03-15'),
  ( 21, '6536#0645',  '0645', '1985-03-10', '1998-03-15'),
  ( 21, '6536#0648',  '0648', '1985-03-10', '1998-03-15'),
  -- 24, 25 — Roubaix-Ouest et Tourcoing-Nord-Est dans leur ville
  ( 24, '29736#5954', '5954', '1968-01-01', '1982-03-14'),
  ( 25, '38378#5962', '5962', '1968-01-01', '1982-03-14'),
  -- 27, 53 — la fraction rangée sous un autre canton reprend le sien
  ( 27, '38657#5965', '5965', '1968-01-01', '1982-03-14'),
  ( 53, '12105#5923', '5923', '1968-01-01', '1982-03-14'),
  -- 29 — Beauvais
  ( 29, '3332#6003',  '6003', '1941-01-01', '1982-03-14'),
  ( 29, '3332#6004',  '6004', '1941-01-01', '1982-03-14'),
  ( 29, '3332#6003',  '6003', '1982-03-14', '1998-03-15'),
  ( 29, '3332#6004',  '6004', '1982-03-14', '1998-03-15'),
  ( 29, '3332#6040',  '6040', '1982-03-14', '1998-03-15'),
  -- 31 — Boulogne
  ( 31, '5200#6213',  '6213', '1968-01-01', '1973-09-23'),
  ( 31, '5200#6213',  '6213', '1973-09-23', '1985-03-10'),
  ( 31, '5200#6214',  '6214', '1973-09-23', '1985-03-10'),
  ( 31, '5200#6213',  '6213', '1985-03-10', '1992-03-22'),
  ( 31, '5200#6214',  '6214', '1985-03-10', '1992-03-22'),
  ( 31, '5200#6265',  '6265', '1985-03-10', '1992-03-22'),
  -- 32 — Méricourt
  ( 32, '22076#6252', '6252', '1985-03-10', '1992-03-22'),
  ( 32, '22076#6267', '6267', '1985-03-10', '1992-03-22'),
  -- 33 — Meaux
  ( 33, '21801',      '7717', '1955-01-01', '1976-03-07'),
  ( 33, '21801#7717', '7717', '1976-03-07', '1994-03-20'),
  ( 33, '21801#7731', '7731', '1976-03-07', '1994-03-20'),
  -- 34 — Melun
  ( 34, '21914#7718', '7718', '1976-03-07', '1994-03-20'),
  ( 34, '21914#7719', '7719', '1976-03-07', '1994-03-20'),
  -- 35 — Niort
  ( 35, '25044#7920', '7920', '1941-01-01', '1973-09-23'),
  ( 35, '25044#7921', '7921', '1941-01-01', '1973-09-23'),
  -- 37 — Tulle
  ( 37, '38367#1925', '1925', '1941-01-01', '1982-03-14'),
  ( 37, '38367#1926', '1926', '1941-01-01', '1982-03-14'),
  ( 37, '38367#1925', '1925', '1982-03-14', '1985-03-10'),
  ( 37, '38367#1926', '1926', '1982-03-14', '1985-03-10'),
  -- 41 — Saumur : le Nord-Est quitte la ville le 30 mai 1963
  ( 41, '35529#4927', '4927', '1941-01-01', '1963-05-30'),
  ( 41, '35529#4928', '4928', '1941-01-01', '1985-03-10'),
  ( 41, '35529#4929', '4929', '1941-01-01', '1985-03-10'),
  -- 50 — Meudon
  ( 50, '22356#9222', '9222', '1968-01-01', '1998-03-15'),
  ( 50, '22356#9226', '9226', '1968-01-01', '1998-03-15'),
  -- 51 — Gentilly, et Arcueil avec elle
  ( 51, '15323',      '9434', '1976-03-07', '1985-03-10'),
  ( 51, '15323#9434', '9434', '1985-03-10', '1994-03-20'),
  ( 51, '15323#9416', '9416', '1985-03-10', '1994-03-20'),
  ( 51, '1129',       '9434', '1976-03-07', '1994-03-20'),   -- Arcueil
  -- 55, 67, 72, 75, 64 — la fraction oubliée de 1968-1973
  ( 55, '24537#5419', '5419', '1968-01-01', '1973-09-23'),
  ( 67, '37818#3133', '3133', '1968-01-01', '1973-09-23'),
  ( 67, '37818#3135', '3135', '1968-01-01', '1973-09-23'),
  ( 72, '11845#2110', '2110', '1968-01-01', '1973-09-23'),
  ( 72, '11845#2112', '2112', '1968-01-01', '1973-09-23'),
  ( 75, '4923#3309',  '3309', '1968-01-01', '1973-09-23'),
  ( 75, '4923#3313',  '3313', '1968-01-01', '1973-09-23'),
  ( 64, '28930#3529', '3529', '1968-01-01', '1973-09-23'),
  -- 59 — Fontaine
  ( 59, '14156',      '3832', '1973-09-23', '1985-03-10'),
  ( 59, '14156#3832', '3832', '1985-03-10', '1998-03-15'),
  ( 59, '14156#3856', '3856', '1985-03-10', '1998-03-15'),
  ( 59, '26210',      '3832', '1973-09-23', '1985-03-10'),   -- Seyssinet-Pariset
  ( 59, '26210',      '3856', '1985-03-10', '1998-03-15'),
  ( 59, '36283',      '3832', '1973-09-23', '1985-03-10'),   -- Seyssins
  ( 59, '36283',      '3856', '1985-03-10', '1998-03-15'),
  ( 59, '12627',      '3832', '1973-09-23', '1985-03-10'),   -- Engins
  ( 59, '33817',      '3832', '1973-09-23', '1985-03-10'),   -- Saint-Nizier-du-Moucherotte
  -- 60 — Bourgoin-Jallieu
  ( 60, '5316',       '3804', '1973-09-23', '1985-03-10'),
  ( 60, '5316#3804',  '3804', '1985-03-10', '1998-03-15'),
  ( 60, '5316#3853',  '3853', '1985-03-10', '1998-03-15'),
  -- 71 — Évreux
  ( 71, '13353#2716', '2716', '1941-01-01', '1968-01-01'),
  ( 71, '13353#2717', '2717', '1941-01-01', '1968-01-01'),
  ( 71, '13353#2716', '2716', '1982-03-14', '1992-03-22'),
  ( 71, '13353#2717', '2717', '1982-03-14', '1992-03-22'),
  ( 71, '13353#2737', '2737', '1982-03-14', '1992-03-22'),
  ( 71, '13353#2738', '2738', '1982-03-14', '1992-03-22'),
  -- 73 — Saint-Brieuc
  ( 73, '30795#2244', '2244', '1941-01-01', '1982-03-14'),
  ( 73, '30795#2245', '2245', '1941-01-01', '1982-03-14'),
  -- 79 — Le Cannet
  ( 79, '6809',       '0634', '1973-09-23', '1982-03-14'),
  ( 79, '24140',      '0634', '1973-09-23', '1982-03-14'),   -- Mouans-Sartoux
  ( 79, '24163',      '0634', '1973-09-23', '1982-03-14'),   -- Mougins
  ( 79, '29658',      '0634', '1973-09-23', '1982-03-14'),   -- La Roquette-sur-Siagne
  ( 79, '6809#0634',  '0634', '1982-03-14', '1998-03-15'),
  ( 79, '6809#0646',  '0646', '1982-03-14', '1998-03-15'),
  -- 87 — Carcassonne : la limite II / III change en 1985
  ( 87, '6912#1107',  '1107', '1968-01-01', '1973-09-23'),   -- voir § 2 : depuis la correction de `58`
  ( 87, '6912#1108',  '1108', '1968-01-01', '1973-09-23'),
  ( 87, '6912#1107',  '1107', '1973-09-23', '1998-03-15'),
  ( 87, '6912#1108',  '1108', '1973-09-23', '1985-03-10'),
  ( 87, '6912#1132',  '1132', '1973-09-23', '1985-03-10'),
  ( 87, '6912#1108',  '1108', '1985-03-10', '1998-03-15'),
  ( 87, '6912#1132',  '1132', '1985-03-10', '1998-03-15'),
  ( 87, '26409',      '1108', '1973-09-23', '1998-03-15'),   -- Pennautier
  -- 94 — Arles
  ( 94, '1256#1303',  '1303', '1941-01-01', '1968-01-01'),
  ( 94, '1256#1304',  '1304', '1941-01-01', '1968-01-01'),
  ( 94, '1256#1303',  '1303', '1973-09-23', '1992-03-22'),
  ( 94, '1256#1304',  '1304', '1973-09-23', '1992-03-22'),
  -- 96 — Hérouville-Saint-Clair : entière dans Caen-IV, coupée en 1982
  ( 96, '17048',      '1440', '1973-09-23', '1982-03-14'),
  ( 96, '17048#1441', '1441', '1982-03-14', '1998-03-15'),
  ( 96, '17048#1442', '1442', '1982-03-14', '1998-03-15'),
  -- 102 — Nice : I à XI en 1973, I à XIV en 1982 (les limites de I, II, III
  -- changent encore en 1985, les fractions non)
  (102, '24984#0614', '0614', '1973-09-23', '1982-03-14'),
  (102, '24984#0615', '0615', '1973-09-23', '1982-03-14'),
  (102, '24984#0616', '0616', '1973-09-23', '1982-03-14'),
  (102, '24984#0617', '0617', '1973-09-23', '1982-03-14'),
  (102, '24984#0632', '0632', '1973-09-23', '1982-03-14'),
  (102, '24984#0633', '0633', '1973-09-23', '1982-03-14'),
  (102, '24984#0637', '0637', '1973-09-23', '1982-03-14'),
  (102, '24984#0638', '0638', '1973-09-23', '1982-03-14'),
  (102, '24984#0639', '0639', '1973-09-23', '1982-03-14'),
  (102, '24984#0640', '0640', '1973-09-23', '1982-03-14'),
  (102, '24984#0641', '0641', '1973-09-23', '1982-03-14'),
  (102, '24984#0614', '0614', '1982-03-14', '1998-03-15'),
  (102, '24984#0615', '0615', '1982-03-14', '1998-03-15'),
  (102, '24984#0616', '0616', '1982-03-14', '1998-03-15'),
  (102, '24984#0617', '0617', '1982-03-14', '1998-03-15'),
  (102, '24984#0632', '0632', '1982-03-14', '1998-03-15'),
  (102, '24984#0633', '0633', '1982-03-14', '1998-03-15'),
  (102, '24984#0637', '0637', '1982-03-14', '1998-03-15'),
  (102, '24984#0638', '0638', '1982-03-14', '1998-03-15'),
  (102, '24984#0639', '0639', '1982-03-14', '1998-03-15'),
  (102, '24984#0640', '0640', '1982-03-14', '1998-03-15'),
  (102, '24984#0641', '0641', '1982-03-14', '1998-03-15'),
  (102, '24984#0642', '0642', '1982-03-14', '1998-03-15'),
  (102, '24984#0643', '0643', '1982-03-14', '1998-03-15'),
  (102, '24984#0644', '0644', '1982-03-14', '1998-03-15'),
  -- 105 — Cognac
  (105, '9804',       '1613', '1955-01-01', '1973-09-23'),
  (105, '9804#1613',  '1613', '1973-09-23', '1982-03-14'),
  (105, '9804#1633',  '1633', '1973-09-23', '1982-03-14'),
  -- 106 — Confolens, Abzac, Javrezac
  (106, '10142#1614', '1614', '1941-01-01', '1968-01-01'),
  (106, '10142#1615', '1615', '1941-01-01', '1968-01-01'),
  (106, '10142#1614', '1614', '1973-09-23', '1982-03-14'),
  (106, '10142#1615', '1615', '1973-09-23', '1982-03-14'),
  (106, '55',         '1615', '1955-01-01', '1982-03-14'),   -- Abzac
  (106, '17815',      '1613', '1955-01-01', '1968-01-01'),   -- Javrezac
  -- 107 — Rochefort (loi de 1852, aucun acte avant 1985)
  (107, '29352#1721', '1721', '1941-01-01', '1985-03-10'),
  (107, '29352#1722', '1722', '1941-01-01', '1985-03-10'),
  (107, '14529',      '1722', '1973-09-23', '1985-03-10'),   -- Fouras
  (107, '32848',      '1722', '1973-09-23', '1985-03-10'),   -- Saint-Laurent-de-la-Prée
  (107, '39396',      '1722', '1973-09-23', '1985-03-10'),   -- Vergeroux
  (107, '17486',      '1722', '1941-01-01', '1985-03-10'),   -- Île-d'Aix
  -- 108 — Saintes (arrêté de l'an X, aucun acte avant 1985)
  (108, '31580#1734', '1734', '1941-01-01', '1968-01-01'),
  (108, '31580#1735', '1735', '1941-01-01', '1968-01-01'),
  (108, '31580#1734', '1734', '1973-09-23', '1985-03-10'),
  (108, '31580#1735', '1735', '1973-09-23', '1985-03-10'),
  (108, '8074',       '1734', '1973-09-23', '1985-03-10'),   -- Chaniers
  (108, '8225',       '1734', '1973-09-23', '1985-03-10'),   -- La Chapelle-des-Pots
  (108, '9940',       '1735', '1973-09-23', '1985-03-10'),   -- Colombiers
  (108, '10673',      '1735', '1973-09-23', '1985-03-10'),   -- Courcoury
  (108, '31710',      '1734', '1955-01-01', '1985-03-10'),   -- Saint-Vaize
  (108, '12502',      '1735', '1955-01-01', '1985-03-10'),   -- Écurat
  (108, '37348',      '1735', '1955-01-01', '1985-03-10'),   -- Thénac
  (108, '18388',      '1735', '1955-01-01', '1985-03-10'),   -- La Jard
  (108, '15709',      '1735', '1955-01-01', '1985-03-10'),   -- Les Gonds
  -- 109 — Bourges
  (109, '5289#1805',  '1805', '1973-09-23', '1982-03-14'),
  (109, '5289#1831',  '1831', '1973-09-23', '1982-03-14'),
  (109, '5289#1832',  '1832', '1973-09-23', '1982-03-14'),
  (109, '5289#1833',  '1833', '1973-09-23', '1982-03-14'),
  (109, '31231',      '1820', '1973-09-23', '1982-03-14'),   -- Saint-Doulchard
  (109, '8331',       '1820', '1973-09-23', '1982-03-14'),   -- La Chapelle-Saint-Ursin
  (109, '21269',      '1820', '1973-09-23', '1982-03-14'),   -- Marmagne
  (109, '14943',      '1823', '1955-01-01', '1982-03-14');   -- Fussy

CREATE TEMP TABLE t114_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t114_nom VALUES
  (  4, '1301', 'Aix-en-Provence-Nord-Est',                 '1982-03-14', '1999-01-01'),
  (  4, '1302', 'Aix-en-Provence-Sud-Ouest',                '1982-03-14', '1999-01-01'),
  (  4, '1347', 'Aix-en-Provence-Centre',                   '1982-03-14', '1999-01-01'),
  ( 21, '0605', 'Cagnes-Est',                               '1982-03-14', '1985-03-10'),
  ( 21, '0605', 'Saint-Laurent-du-Var-Cagnes-sur-Mer-Est',  '1985-03-10', '1999-01-01'),
  ( 21, '0645', 'Cagnes-Ouest',                             '1982-03-14', '1985-03-10'),
  ( 21, '0645', 'Cagnes-sur-Mer-Ouest',                     '1985-03-10', '1999-01-01'),
  ( 21, '0648', 'Cagnes-sur-Mer-Centre',                    '1985-03-10', '1999-01-01'),
  ( 31, '6213', 'Boulogne-sur-Mer-Nord-Est',                '1985-03-10', '1999-01-01'),
  ( 33, '7717', 'Meaux-Nord',                               '1976-03-07', '1999-01-01'),
  ( 35, '7920', 'Niort-Nord',                               '1973-09-23', '1999-01-01'),
  ( 35, '7921', 'Niort-Ouest',                              '1973-09-23', '1999-01-01'),
  ( 37, '1925', 'Tulle-Urbain-Nord',                        '1982-03-14', '1999-01-01'),
  ( 37, '1926', 'Tulle-Urbain-Sud',                         '1982-03-14', '1999-01-01'),
  ( 59, '3832', 'Fontaine-Sassenage',                       '1985-03-10', '1999-01-01'),
  ( 59, '3856', 'Fontaine-Seyssinet',                       '1985-03-10', '1999-01-01'),
  ( 60, '3804', 'Bourgoin-Jallieu-Sud',                     '1985-03-10', '1999-01-01'),
  ( 87, '1107', 'Carcassonne-I',                            '1973-09-23', '1999-01-01'),
  ( 87, '1108', 'Carcassonne-II',                           '1973-09-23', '1998-03-15'),
  ( 87, '1108', 'Carcassonne-II-Nord',                      '1998-03-15', '1999-01-01'),
  ( 87, '1132', 'Carcassonne-III',                          '1973-09-23', '1999-01-01'),
  ( 87, '1135', 'Carcassonne-II-Sud',                       '1998-03-15', '1999-01-01'),
  ( 96, '1441', 'Hérouville-Saint-Clair (Caen-V)',          '1982-03-14', '1999-01-01'),
  ( 96, '1442', 'Caen-Hérouville (Caen-VI)',                '1982-03-14', '1999-01-01'),
  ( 98, '2112', 'Dijon-IV',                                 '1973-09-23', '1999-01-01'),
  (105, '1613', 'Cognac-Nord',                              '1973-09-23', '1999-01-01'),
  (105, '1633', 'Cognac-Sud',                               '1973-09-23', '1999-01-01'),
  (108, '1735', 'Saintes-Ouest',                            '1985-03-10', '1999-01-01'),
  (109, '1805', 'Bourges-I',                                '1973-09-23', '1999-01-01'),
  (109, '1831', 'Bourges-II',                               '1973-09-23', '1999-01-01'),
  (109, '1832', 'Bourges-III',                              '1973-09-23', '1999-01-01'),
  (109, '1833', 'Bourges-IV',                               '1973-09-23', '1999-01-01'),
  (109, '1834', 'Bourges-V',                                '1982-03-14', '1999-01-01');

\echo ''
-- ---------------------------------------------------------------------------
-- Ce que `96` a déjà fait — 20 octobre 2026
--
-- `96` juge désormais aussi les lectures de 1968 qui se portaient garantes les
-- unes des autres, et corrige Cognac et Javrezac lues dans Confolens-Sud
-- (1615) : 1613, exactement les n° 105 et 106. Leurs poses sont alors déjà
-- portées par la base au même canton (`95`, `97` reportent le jalon corrigé),
-- et les lignes à changer ou à retirer n'existent plus. On retire de la pose
-- ce qui est déjà porté au MÊME canton, et les garde-fous comptent ce qui a
-- été fait en amont ; tout autre écart reste refusé.
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t114_deja AS
SELECT p.* FROM t114_pose p
WHERE  NOT EXISTS (SELECT 1 FROM membership m
                    WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND m.periode && daterange(p.du, p.au, '[)') AND m.unit_id <> p.unit_id)
  AND  (SELECT sum(upper(m.periode * daterange(p.du, p.au, '[)')) - lower(m.periode * daterange(p.du, p.au, '[)')))
          FROM membership m
         WHERE m.atom_id = p.atom_id AND m.niveau = 'canton' AND m.unit_id = p.unit_id
           AND m.periode && daterange(p.du, p.au, '[)')
           AND NOT EXISTS (SELECT 1 FROM p114_trace t
                            WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text))
       = p.au - p.du;
DELETE FROM t114_pose p USING t114_deja d
 WHERE d.atom_id = p.atom_id AND d.du = p.du AND d.unit_id = p.unit_id;

-- Une pose dont un BOUT est déjà porté au MÊME canton est raccourcie
-- (`rogne_poses`, socle.sql § 03, 19 décembre 2026 — même cause que dans `112`).
DROP TABLE IF EXISTS t114_rogne;
CREATE TEMP TABLE t114_rogne AS SELECT * FROM rogne_poses('t114_pose', 'p114_trace');

-- les changements d'unité et retraits du n° 105-106 que `96` a rendus sans objet
CREATE TEMP TABLE t114_fait_amont AS
SELECT 'unite'::text AS quoi, count(*)::int AS n FROM membership m
 WHERE m.niveau = 'canton' AND m.atom_id = '17815' AND m.unit_id = '1613'
   AND m.periode <@ daterange(DATE '1968-01-01', DATE '1973-09-23', '[)')
   AND EXISTS (SELECT 1 FROM p96_trace t WHERE t.atom_id = '17815' AND t.unit_pose = '1613')
UNION ALL
SELECT 'retrait', count(*)::int FROM membership m
 WHERE m.niveau = 'canton' AND m.atom_id = '9804' AND m.unit_id = '1613'
   AND m.periode <@ daterange(DATE '1968-01-01', DATE '1973-09-23', '[)')
   AND EXISTS (SELECT 1 FROM p96_trace t WHERE t.atom_id = '9804' AND t.unit_pose = '1613')
   AND NOT EXISTS (SELECT 1 FROM membership x WHERE x.niveau = 'canton'
                    AND x.atom_id = '9804' AND x.unit_id = '1615'
                    AND x.periode <@ daterange(DATE '1968-01-01', DATE '1973-09-23', '[)'))
-- n° 83 — Lamécourt (Oise) dans Sedan-Est : depuis le 20 décembre 2026,
-- `composition_jo.csv` lit « Rubecourt et Lamecourt » (décret 73-715) comme
-- une seule commune des Ardennes et ne donne plus Lamécourt à Sedan-Est ;
-- le retrait est fait en amont quand elle n'y est plus et que son canton de
-- l'Oise (6008) la porte sur toute la période.
UNION ALL
SELECT 'retrait', 1
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'canton' AND m.atom_id = '18451'
                    AND m.unit_id = '0827'
                    AND m.periode && daterange(DATE '1973-09-23', DATE '1982-03-14', '[)'))
   AND (SELECT sum(upper(m.periode * daterange(DATE '1973-09-23', DATE '1982-03-14', '[)'))
                 - lower(m.periode * daterange(DATE '1973-09-23', DATE '1982-03-14', '[)')))
          FROM membership m WHERE m.niveau = 'canton' AND m.atom_id = '18451' AND m.unit_id = '6008'
           AND m.periode && daterange(DATE '1973-09-23', DATE '1982-03-14', '[)'))
       = DATE '1982-03-14' - DATE '1973-09-23';

\echo ''
\echo '=== 0. Déjà fait en amont par `96` (retiré de ce passage) ==='
SELECT par, atom_id, unit_id, du, au FROM t114_deja ORDER BY par, atom_id;
SELECT * FROM t114_fait_amont;
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT * FROM t114_rogne;

\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t114_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t114_retire GROUP BY 1
UNION ALL SELECT par, 'borne', count(*), min(du), max(au) FROM t114_borne GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t114_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t114_nom GROUP BY 1
ORDER BY 1, 2;
-- Attendu au premier passage : 35 changements d'unité (30 à Rennes, 2 pour
-- Javrezac, 3 à Nice), 22 retraits, 13 bornes, 165 poses, 33 noms.

-- ---------------------------------------------------------------------------
-- 5. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p114_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) + (SELECT f.n FROM t114_fait_amont f WHERE f.quoi = 'unite') INTO n FROM t114_unite;
    IF n <> 35 THEN RAISE EXCEPTION 'UNITÉ : % ligne(s) à changer, 35 attendues '
                                    '(30 à Rennes, 2 pour Javrezac, 3 à Nice).', n; END IF;
    SELECT count(*) + (SELECT sum(f.n) FROM t114_fait_amont f WHERE f.quoi = 'retrait') INTO n FROM t114_retire;
    IF n <> 22 THEN RAISE EXCEPTION 'RETRAIT : % ligne(s), 22 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t114_borne;
    IF n <> 13 THEN RAISE EXCEPTION 'AUBAGNE : % borne(s) à déplacer, 13 attendues.', n; END IF;

    SELECT count(*) INTO n FROM t114_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t114_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM t114_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) posées hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t114_pose a JOIN t114_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré.
    SELECT count(*) INTO n FROM t114_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t114_retire r WHERE r.membership_id = m.membership_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, à gauche
    -- ou à droite : on comble un trou, on ne pose pas une période isolée.
    SELECT count(*) INTO n FROM t114_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au))
       AND NOT EXISTS (SELECT 1 FROM t114_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au))
       -- … sauf la fraction oubliée de 1968 : ses sœurs ont déjà la période.
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'canton'
                          AND m.atom_id <> p.atom_id AND m.atom_id LIKE '%#%'
                          AND split_part(m.atom_id, '#', 1) = split_part(p.atom_id, '#', 1)
                          AND m.valid_from = p.du);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine.', n; END IF;

    SELECT count(*) INTO n FROM t114_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t114_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;

END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t114_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p114_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text)
  AND  NOT EXISTS (SELECT 1 FROM t114_retire r WHERE r.membership_id = m.membership_id);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 6. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p114_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t114_unite;
UPDATE membership m SET unit_id = u.apres FROM t114_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p114_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t114_retire;
DELETE FROM membership m USING t114_retire r WHERE r.membership_id = m.membership_id;

-- Aubagne : les fins reculent d'abord, les débuts ensuite — jamais de
-- chevauchement entre l'atome entier et ses fractions.
INSERT INTO p114_trace (quoi, cle, avant)
SELECT 'membership_borne', membership_id::text, valid_from || '|' || valid_to FROM t114_borne;
UPDATE membership m SET valid_to = b.au FROM t114_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_to <> b.au;
UPDATE membership m SET valid_from = b.du FROM t114_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_from <> b.du;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t114_pose
    RETURNING membership_id
)
INSERT INTO p114_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t114_nom
    RETURNING unit_version_id
)
INSERT INTO p114_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Écrit ==='
SELECT quoi, count(*) FROM p114_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t114_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t114_pose);
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 114
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 115 — ancien 115_villes_nomenclature.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e115
-- ============================================================================
-- histgis — villes.sql § 115 : troisième lot de
--           `cartes/a_inscrire_en_base.md` — les régimes de 1973 (1961, 1967,
--           1976) que l'on croyait sans unité
--
--   psql -d histgis -v etape=115 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=115 -f sql/villes.sql
--
-- NOMENCLATURE — arbitrage d'Adrien, 13 octobre 2026, sur les cartes de
-- `cartes/sorties/nomenclature/` : un canton disparu ne reçoit pas d'unité
-- nouvelle, il est porté par l'unité du régime suivant qui hérite de la plus
-- grande part de son territoire dans la ville. Donné par Adrien pour Antibes,
-- Cannes, Chambéry et Manosque ; appliqué de même, à sa demande, à Bourg, Gap,
-- Sarcelles, Montluçon-Nord et Caen-Nord (hectares communs entre parenthèses) :
--   ANTIBES   Nord 1973 -> 0601 Antibes-Biot (767) ; Sud 1973 -> 0647 Centre (574)
--   CANNES    Ouest 1973 -> 0649 Cannes-Centre (606, contre 535 à 0636) ;
--             Est 1973, Lérins comprises -> 0606 Cannes-Est (657)
--   MANOSQUE  Nord -> 0413 ; Sud 1973 -> 0432 Manosque-Sud-Est (1 361)
--   CHAMBÉRY  les terres annexées en 1961 (Bissy, Chambéry-le-Vieux) -> 7309
--             Chambéry-Nord : c'est une ancre, pas une appartenance
--   BOURG     I -> 0137 Nord-Centre (266) ; II -> 0105 Est (1 137) ; III -> 0138 Sud (627)
--   GAP       Campagne -> 0509 ; Centre -> 0526 ; Est -> 0529 Sud-Est (1 929) ;
--             Ouest -> 0530 Sud-Ouest (1 526)
--   SARCELLES Est 1976 -> 9523 Nord-Est (404) ; Saint-Brice 1976 -> 9533 Sud-Ouest
--   MONTLUÇON Nord 1973 -> 0331 Nord-Est (495)
--   CAEN      Nord 1967 -> 1439, qui porte déjà ses communes en 1968-1973
-- Les communes rurales suivent leur canton sous le même code ; le nom du
-- décret est posé dans `unit_version` sur la période. Conséquence à savoir :
-- Mandelieu et Théoule sont sous 0649 de 1973 à 1985, puis sous 0636 ; Vallauris
-- sous 0647 puis 0635 ; Montfuron et Pierrevert sous 0432 puis 0433 — un
-- changement de code en 1985 sans changement de canton pour elles.
--
-- Les ancres datées qui vont avec sont dans `cartes/coupes_ville_ancres.csv`.
-- Même modèle que `114` ; après `114`, AVANT `98`. Rien n'est créé : ni unité,
-- ni atome.
--
-- CE QUE CE FICHIER NE FAIT PAS : Caen-V de 1973 (fraction `6530#1441` à
-- créer), La Rochelle (fractions accrochées à Laleu), Charleville 1973 et
-- Chalon Ville / Périphérie (lignes non tracées), Bourg-Couronne, Saint-Martin-
-- les-Eaux (double compte 1974-1980), Sarcelles avant 1976, Chambéry 1973-1985.
--
-- RÉVERSIBLE ET REJOUABLE : `p115_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p115_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | membership_borne | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité ; 'atome|unité|du|au' pour un retrait ; 'du|au' pour une borne
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p115_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p115_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
-- Les bornes d'Aubagne se rendent en deux temps, à cause de l'exclusion
-- `membership_non_chevauchant` : d'abord les fins qui reculent… non : ici
-- toutes les lignes reculent ou avancent du même pas, on rend les débuts puis
-- les fins dans l'ordre qui n'empiète jamais.
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date
  FROM p115_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_from <> split_part(t.avant, '|', 1)::date;
UPDATE membership m SET valid_to = split_part(t.avant, '|', 2)::date
  FROM p115_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_to <> split_part(t.avant, '|', 2)::date;
-- Rennes est une permutation : l'exclusion ne porte pas sur l'unité, un seul
-- UPDATE suffit.
UPDATE membership m SET unit_id = t.avant FROM p115_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p115_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p115_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p115_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t115_unite, t115_retire, t115_pose, t115_nom, t115_borne, t115_retire_v;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t115_unite AS
SELECT 0 AS par, m.membership_id, m.atom_id, m.unit_id AS avant, m.unit_id AS apres, m.valid_from, m.valid_to
FROM membership m WHERE false;

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t115_retire_v (par int, atom_id text, unit_id text, du date, au date);
CREATE TEMP TABLE t115_retire AS
SELECT r.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   t115_retire_v r
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                   AND m.periode <@ daterange(r.du, r.au, '[)');

-- ---------------------------------------------------------------------------
-- 3. Les bornes d'Aubagne — n° 92, décret 2003-156, cantonales du 21 mars 2004
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t115_borne AS
SELECT 92 AS par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_from END AS du,
       CASE WHEN m.valid_to   = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_to   END AS au
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  false;

-- ---------------------------------------------------------------------------
-- 4. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t115_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t115_pose VALUES
  -- 20 — Antibes
  ( 20, '951#0601',   '0601', '1973-09-23', '1985-03-10'),
  ( 20, '951#0647',   '0647', '1973-09-23', '1985-03-10'),
  ( 20, '951#0601',   '0601', '1985-03-10', '1998-03-15'),
  ( 20, '951#0647',   '0647', '1985-03-10', '1998-03-15'),
  ( 20, '951#0635',   '0635', '1985-03-10', '1998-03-15'),
  ( 20, '4314',       '0601', '1973-09-23', '1998-03-15'),   -- Biot
  ( 20, '38705',      '0647', '1973-09-23', '1985-03-10'),   -- Vallauris
  ( 20, '38705',      '0635', '1985-03-10', '1998-03-15'),
  -- 22 — Cannes
  ( 22, '6806#0649',  '0649', '1973-09-23', '1985-03-10'),
  ( 22, '6806#0606',  '0606', '1973-09-23', '1985-03-10'),
  ( 22, '6806#0649',  '0649', '1985-03-10', '1998-03-15'),
  ( 22, '6806#0606',  '0606', '1985-03-10', '1998-03-15'),
  ( 22, '6806#0636',  '0636', '1985-03-10', '1998-03-15'),
  ( 22, '20874',      '0649', '1973-09-23', '1985-03-10'),   -- Mandelieu-la-Napoule
  ( 22, '20874',      '0636', '1985-03-10', '1998-03-15'),
  ( 22, '37367',      '0649', '1973-09-23', '1985-03-10'),   -- Théoule-sur-Mer
  ( 22, '37367',      '0636', '1985-03-10', '1998-03-15'),
  -- 17 — Manosque
  ( 17, '20929#0413', '0413', '1973-09-23', '1985-03-10'),
  ( 17, '20929#0432', '0432', '1973-09-23', '1985-03-10'),
  ( 17, '20929#0413', '0413', '1985-03-10', '1988-09-25'),
  ( 17, '20929#0432', '0432', '1985-03-10', '1988-09-25'),
  ( 17, '20929#0433', '0433', '1985-03-10', '1988-09-25'),
  ( 17, '10263',      '0432', '1973-09-23', '1988-09-25'),   -- Corbières
  ( 17, '34856',      '0432', '1973-09-23', '1988-09-25'),   -- Sainte-Tulle
  ( 17, '23442',      '0432', '1973-09-23', '1985-03-10'),   -- Montfuron
  ( 17, '23442',      '0433', '1985-03-10', '1988-09-25'),
  ( 17, '26839',      '0432', '1973-09-23', '1985-03-10'),   -- Pierrevert
  ( 17, '26839',      '0433', '1985-03-10', '1988-09-25'),
  -- 40 — Chambéry
  ( 40, '7760#7309',  '7309', '1941-01-01', '1973-09-23'),
  ( 40, '7760#7310',  '7310', '1941-01-01', '1973-09-23'),
  -- 1 — Bourg-en-Bresse
  (  1, '5260#0137',  '0137', '1973-09-23', '1982-01-26'),
  (  1, '5260#0105',  '0105', '1973-09-23', '1982-01-26'),
  (  1, '5260#0138',  '0138', '1973-09-23', '1982-01-26'),
  (  1, '27386',      '0137', '1973-09-23', '1982-01-26'),   -- Polliat
  (  1, '31125',      '0137', '1973-09-23', '1982-01-26'),   -- Saint-Denis-lès-Bourg
  (  1, '40820',      '0105', '1973-09-23', '1982-01-26'),   -- Viriat
  (  1, '6212',       '0138', '1973-09-23', '1982-01-26'),   -- Buellas
  (  1, '19208',      '0138', '1973-09-23', '1982-01-26'),   -- Lent
  (  1, '23054',      '0138', '1973-09-23', '1982-01-26'),   -- Montagnat
  (  1, '23250',      '0138', '1973-09-23', '1982-01-26'),   -- Montcet
  (  1, '23767',      '0138', '1973-09-23', '1982-01-26'),   -- Montracol
  (  1, '26510',      '0138', '1973-09-23', '1982-01-26'),   -- Péronnas
  (  1, '30422',      '0138', '1973-09-23', '1982-01-26'),   -- Saint-André-sur-Vieux-Jonc
  (  1, '34391',      '0138', '1973-09-23', '1982-01-26'),   -- Saint-Rémy
  -- Ajoutées le 20 octobre 2026 : le décret 73-810 les nomme (« …Servas, »
  -- en III ; « Viriat et de Saint-Just » en II), mais `composition_jo.py`
  -- perdait le dernier nom d'une liste en « et de X » et ne les lisait pas.
  -- Même arbitrage que leurs voisines.
  (  1, '36195',      '0138', '1973-09-23', '1982-01-26'),   -- Servas
  (  1, '32737',      '0105', '1973-09-23', '1982-01-26'),   -- Saint-Just
  -- 15 — Gap
  ( 15, '15035#0509', '0509', '1973-09-23', '1982-03-14'),
  ( 15, '15035#0526', '0526', '1973-09-23', '1982-03-14'),
  ( 15, '15035#0529', '0529', '1973-09-23', '1982-03-14'),
  ( 15, '15035#0530', '0530', '1973-09-23', '1982-03-14'),
  -- 52 — Sarcelles
  ( 52, '35344#9523', '9523', '1976-03-07', '1985-03-10'),
  ( 52, '35344#9533', '9533', '1976-03-07', '1985-03-10'),
  -- 82 — Montluçon
  ( 82, '23649#0331', '0331', '1973-09-23', '1982-03-14'),
  ( 82, '23649#0320', '0320', '1973-09-23', '1985-03-10'),
  ( 82, '23649#0321', '0321', '1973-09-23', '1985-03-10'),
  ( 82, '23649#0332', '0332', '1973-09-23', '1985-03-10'),
  ( 82, '23649#0331', '0331', '1982-03-14', '1985-03-10'),
  ( 82, '23649#0334', '0334', '1982-03-14', '1985-03-10'),
  ( 82, '11945',      '0331', '1973-09-23', '1982-03-14'),   -- Domérat
  ( 82, '11945',      '0334', '1982-03-14', '1985-03-10'),
  ( 82, '34923',      '0331', '1973-09-23', '1985-03-10'),   -- Saint-Victor
  ( 82, '39103',      '0331', '1973-09-23', '1985-03-10'),   -- Vaux
  -- 101 — Caen-Nord de 1967
  (101, '6530#1439',  '1439', '1968-01-01', '1973-09-23');

CREATE TEMP TABLE t115_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t115_nom VALUES
  ( 20, '0601', 'Antibes-Nord',               '1973-09-23', '1985-03-10'),
  ( 20, '0601', 'Antibes-Biot',               '1985-03-10', '1999-01-01'),
  ( 20, '0647', 'Antibes-Sud',                '1973-09-23', '1985-03-10'),
  ( 20, '0647', 'Antibes-Centre',             '1985-03-10', '1999-01-01'),
  ( 20, '0635', 'Vallauris-Antibes-Ouest',    '1985-03-10', '1999-01-01'),
  ( 22, '0649', 'Cannes-Ouest',               '1973-09-23', '1985-03-10'),
  ( 22, '0649', 'Cannes-Centre',              '1985-03-10', '1999-01-01'),
  ( 22, '0606', 'Cannes-Est',                 '1973-09-23', '1999-01-01'),
  ( 22, '0636', 'Mandelieu-Cannes-Ouest',     '1985-03-10', '1999-01-01'),
  ( 17, '0413', 'Manosque-Nord',              '1973-09-23', '1999-01-01'),
  ( 17, '0432', 'Manosque-Sud',               '1973-09-23', '1985-03-10'),
  ( 17, '0432', 'Manosque-Sud-Est',           '1985-03-10', '1999-01-01'),
  ( 17, '0433', 'Manosque-Sud-Ouest',         '1985-03-10', '1999-01-01'),
  (  1, '0137', 'Bourg-en-Bresse-I',          '1973-09-23', '1982-01-26'),
  (  1, '0105', 'Bourg-en-Bresse-II',         '1973-09-23', '1982-01-26'),
  (  1, '0138', 'Bourg-en-Bresse-III',        '1973-09-23', '1982-01-26'),
  ( 15, '0509', 'Gap-Campagne',               '1973-09-23', '1999-01-01'),
  ( 15, '0529', 'Gap-Est',                    '1973-09-23', '1982-03-14'),
  ( 15, '0530', 'Gap-Ouest',                  '1973-09-23', '1982-03-14'),
  ( 52, '9523', 'Sarcelles-Est',              '1976-03-07', '1985-03-10'),
  ( 52, '9533', 'Sarcelles-Saint-Brice',      '1976-03-07', '1985-03-10'),
  ( 82, '0331', 'Montluçon-Nord',             '1973-09-23', '1982-03-14');

\echo ''
-- Une pose dont un BOUT est déjà porté au MÊME canton est raccourcie
-- (`rogne_poses`, socle.sql § 03, 19 décembre 2026 — même cause que dans `112`).
DROP TABLE IF EXISTS t115_rogne;
CREATE TEMP TABLE t115_rogne AS SELECT * FROM rogne_poses('t115_pose', 'p115_trace');
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT * FROM t115_rogne;
\echo ''
\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t115_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t115_retire GROUP BY 1
UNION ALL SELECT par, 'borne', count(*), min(du), max(au) FROM t115_borne GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t115_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t115_nom GROUP BY 1
ORDER BY 1, 2;
-- Attendu au premier passage : 61 poses, 22 noms, rien d'autre.

-- ---------------------------------------------------------------------------
-- 5. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p115_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) INTO n FROM t115_unite;
    IF n <> 0 THEN RAISE EXCEPTION 'UNITÉ : % ligne(s) à changer, 35 attendues '
                                    '(30 à Rennes, 2 pour Javrezac, 3 à Nice).', n; END IF;
    SELECT count(*) INTO n FROM t115_retire;
    IF n <> 0 THEN RAISE EXCEPTION 'RETRAIT : % ligne(s), 22 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t115_borne;
    IF n <> 0 THEN RAISE EXCEPTION 'AUBAGNE : % borne(s) à déplacer, 13 attendues.', n; END IF;

    SELECT count(*) INTO n FROM t115_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t115_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM t115_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) posées hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t115_pose a JOIN t115_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré.
    SELECT count(*) INTO n FROM t115_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t115_retire r WHERE r.membership_id = m.membership_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, à gauche
    -- ou à droite : on comble un trou, on ne pose pas une période isolée.
    SELECT count(*) INTO n FROM t115_pose p
     WHERE p.atom_id NOT IN ('40820', '6212')   -- Viriat, Buellas : trou avant, Bourg-Couronne (sans unité) après
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au))
       AND NOT EXISTS (SELECT 1 FROM t115_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au))
       -- … sauf la fraction oubliée de 1968 : ses sœurs ont déjà la période.
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'canton'
                          AND m.atom_id <> p.atom_id AND m.atom_id LIKE '%#%'
                          AND split_part(m.atom_id, '#', 1) = split_part(p.atom_id, '#', 1)
                          AND m.valid_from = p.du);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine.', n; END IF;

    SELECT count(*) INTO n FROM t115_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t115_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;

END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t115_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p115_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text)
  AND  NOT EXISTS (SELECT 1 FROM t115_retire r WHERE r.membership_id = m.membership_id);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 6. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p115_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t115_unite;
UPDATE membership m SET unit_id = u.apres FROM t115_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p115_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t115_retire;
DELETE FROM membership m USING t115_retire r WHERE r.membership_id = m.membership_id;

-- Aubagne : les fins reculent d'abord, les débuts ensuite — jamais de
-- chevauchement entre l'atome entier et ses fractions.
INSERT INTO p115_trace (quoi, cle, avant)
SELECT 'membership_borne', membership_id::text, valid_from || '|' || valid_to FROM t115_borne;
UPDATE membership m SET valid_to = b.au FROM t115_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_to <> b.au;
UPDATE membership m SET valid_from = b.du FROM t115_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_from <> b.du;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t115_pose
    RETURNING membership_id
)
INSERT INTO p115_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t115_nom
    RETURNING unit_version_id
)
INSERT INTO p115_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Écrit ==='
SELECT quoi, count(*) FROM p115_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t115_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t115_pose);
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 115
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 116 — ancien 116_villes_couverture_1941.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e116
-- ============================================================================
-- histgis — villes.sql § 116 : les fractions des villes de 1941
--           à la reprise de leur régime
--
--   psql -d histgis -v etape=116 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=116 -f sql/villes.sql
--
-- ARBITRAGE D'ADRIEN, 13 octobre 2026 : « la base doit couvrir le maximum
-- entre 1815 et 2025 ». Le trou général de 1941 touche toutes les fractions :
-- la base les arrête au 1941-01-01 et ne les reprend qu'au COG de 1968.
--
-- DEUX RÈGLES
--   A. GÉNÉRALE — la ville a exactement les mêmes fractions au 31 décembre
--      1940 et au 1er janvier 1968, et rien entre les deux : le régime est le
--      même, les fractions sont posées de 1941 à 1968 sous leur canton.
--   B. NOMMÉE — le régime de 1940 a pris fin à une date connue (chronologie
--      cantonale, Gaudillère ; c'est la fin des lignes de `coupes_ville.csv`) :
--      les fractions de 1940 sont posées de 1941 à cette date.
--        Tours 1956-08-04 ; Angers, Le Havre, Toulon, Versailles 1964-01-28 ;
--        Le Mans 1967-08-08 ; Caen 1967-09-24 ; Metz 1968 (le COG prend la suite) ;
--        Marseille, Nantes, Montpellier, Chalon-sur-Saône, Montluçon,
--        La Rochelle 1973-09-23 ; Rouen 1982-03-14.
--      La Rochelle : l'atome entier de Laleu (`18407`) quitte La Rochelle-Est
--      en 1968-1973, les deux fractions sont sur `29365`.
--   C. MOULINS — Est / Ouest de 1941 à 1973, Sud / Ouest (décret 73-713) de
--      1973 à 1985, à la place de l'atome entier de 1968-1973.
--
-- CE QUE CE FICHIER NE FAIT PAS : les régimes intermédiaires (Le Mans
-- 1967-1982, Le Havre 1964-1992, Tours 1956-1968, Angers 1964-1973…), qui
-- demandent leurs lignes ; les villes dont les fractions diffèrent en 1940 et
-- à la reprise sans date connue (Lille, Lyon, Strasbourg, Limoges, Orléans,
-- Brest, Amiens, Grenoble…) ; les communes rurales (`93`, `95`, `97`).
--
-- Même modèle que `114` ; après `115`, AVANT `98`. RÉVERSIBLE : `p116_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p116_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | membership_borne | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité ; 'atome|unité|du|au' pour un retrait ; 'du|au' pour une borne
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p116_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p116_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
-- Les bornes d'Aubagne se rendent en deux temps, à cause de l'exclusion
-- `membership_non_chevauchant` : d'abord les fins qui reculent… non : ici
-- toutes les lignes reculent ou avancent du même pas, on rend les débuts puis
-- les fins dans l'ordre qui n'empiète jamais.
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date
  FROM p116_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_from <> split_part(t.avant, '|', 1)::date;
UPDATE membership m SET valid_to = split_part(t.avant, '|', 2)::date
  FROM p116_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text
   AND m.valid_to <> split_part(t.avant, '|', 2)::date;
-- Rennes est une permutation : l'exclusion ne porte pas sur l'unité, un seul
-- UPDATE suffit.
UPDATE membership m SET unit_id = t.avant FROM p116_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p116_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p116_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p116_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t116_unite, t116_retire, t116_pose, t116_nom, t116_borne, t116_retire_v, t116_1940;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t116_unite AS
SELECT 0 AS par, m.membership_id, m.atom_id, m.unit_id AS avant, m.unit_id AS apres, m.valid_from, m.valid_to
FROM membership m WHERE false;

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t116_retire_v (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t116_retire_v VALUES
  (110, '18407', '1723', '1968-01-01', '1973-09-23'),   -- Laleu entière dans La Rochelle-Est
  ( 14, '24214', '0323', '1968-01-01', '1973-09-23');   -- Moulins entière dans Moulins-Est
CREATE TEMP TABLE t116_retire AS
SELECT r.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   t116_retire_v r
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                   AND m.periode <@ daterange(r.du, r.au, '[)');

-- ---------------------------------------------------------------------------
-- 3. Les bornes d'Aubagne — n° 92, décret 2003-156, cantonales du 21 mars 2004
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t116_borne AS
SELECT 92 AS par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_from END AS du,
       CASE WHEN m.valid_to   = DATE '2005-01-01' THEN DATE '2004-03-21' ELSE m.valid_to   END AS au
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  false;

-- ---------------------------------------------------------------------------
-- 4. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t116_pose (par int, atom_id text, unit_id text, du date, au date);
-- Les fractions vivantes au 31 décembre 1940, par ville.
CREATE TEMP TABLE t116_1940 AS
SELECT a.cassini AS ville, a.insee_geofla AS insee, m.atom_id, m.unit_id
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.niveau = 'canton' AND a.fraction AND m.atom_id LIKE '%#%' AND a.cassini !~ '^PQ'
  AND  m.valid_to = DATE '1941-01-01';
-- A. Mêmes fractions en 1968, rien entre les deux.
INSERT INTO t116_pose
SELECT 0, f.atom_id, f.unit_id, DATE '1941-01-01', DATE '1968-01-01'
FROM   t116_1940 f
WHERE  (SELECT array_agg(x.atom_id ORDER BY x.atom_id) FROM t116_1940 x WHERE x.ville = f.ville)
     = (SELECT array_agg(DISTINCT m.atom_id ORDER BY m.atom_id) FROM membership m JOIN atom a USING (atom_id)
         WHERE m.niveau = 'canton' AND a.cassini = f.ville AND a.fraction AND m.valid_from = DATE '1968-01-01')
  AND  NOT EXISTS (SELECT 1 FROM membership m JOIN atom a USING (atom_id)
                    WHERE m.niveau = 'canton' AND a.cassini = f.ville
                      AND m.periode && daterange(DATE '1941-01-01', DATE '1968-01-01', '[)'));
-- B. La fin connue du régime de 1940.
INSERT INTO t116_pose
SELECT 1, f.atom_id, f.unit_id, DATE '1941-01-01', v.au
FROM   (VALUES ('37911', DATE '1956-08-04'),   -- Tours
               ('804',   DATE '1964-01-28'),   -- Angers
               ('16833', DATE '1964-01-28'),   -- Le Havre
               ('37812', DATE '1964-01-28'),   -- Toulon
               ('39569', DATE '1964-01-28'),   -- Versailles
               ('20932', DATE '1967-08-08'),   -- Le Mans
               ('6530',  DATE '1967-09-24'),   -- Caen (les quatre cantons de 1967 prennent la suite, § C)
               ('22347', DATE '1968-01-01'),   -- Metz
               ('21387', DATE '1973-09-23'),   -- Marseille
               ('24557', DATE '1973-09-23'),   -- Nantes
               ('23741', DATE '1973-09-23'),   -- Montpellier
               ('7729',  DATE '1973-09-23'),   -- Chalon-sur-Saône
               ('23649', DATE '1973-09-23'),   -- Montluçon
               ('29365', DATE '1973-09-23'),   -- La Rochelle
               ('29752', DATE '1982-03-14'))   -- Rouen
       AS v(ville, au)
JOIN   t116_1940 f ON f.ville = v.ville;
-- C. Moulins (n° 14) : Est / Ouest de l'an X à 1973, Sud / Ouest du décret
-- 73-713 de 1973 à 1985 — mêmes unités, autre limite (ligne `03190-2`).
INSERT INTO t116_pose VALUES
  (14, '24214#0323', '0323', '1941-01-01', '1973-09-23'),
  (14, '24214#0324', '0324', '1941-01-01', '1973-09-23'),
  (14, '24214#0323', '0323', '1973-09-23', '1985-03-10'),
  (14, '24214#0324', '0324', '1973-09-23', '1985-03-10'),
  -- Caen (n° 101) : Ouest, Nord, Est, Sud du décret du 8 août 1967, des
  -- cantonales du 24 septembre 1967 au COG de 1968 (lignes `14118-1` à `-4`).
  (101, '6530#1408', '1408', '1967-09-24', '1968-01-01'),
  (101, '6530#1409', '1409', '1967-09-24', '1968-01-01'),
  (101, '6530#1439', '1439', '1967-09-24', '1968-01-01'),
  (101, '6530#1440', '1440', '1967-09-24', '1968-01-01');

CREATE TEMP TABLE t116_nom (par int, unit_id text, nom text, du date, au date);
\echo ''
-- Une pose dont un BOUT est déjà porté au MÊME canton est raccourcie
-- (`rogne_poses`, socle.sql § 03, 19 décembre 2026 — même cause que dans `112`).
DROP TABLE IF EXISTS t116_rogne;
CREATE TEMP TABLE t116_rogne AS SELECT * FROM rogne_poses('t116_pose', 'p116_trace');
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT * FROM t116_rogne;
\echo ''
\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t116_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t116_retire GROUP BY 1
UNION ALL SELECT par, 'borne', count(*), min(du), max(au) FROM t116_borne GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t116_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t116_nom GROUP BY 1
ORDER BY 1, 2;
-- Attendu au premier passage : 188 poses (119 par la règle A, 61 par la B, 4 pour Moulins, 4 pour Caen), 4 retraits.

-- ---------------------------------------------------------------------------
-- 5. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p116_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) INTO n FROM t116_unite;
    IF n <> 0 THEN RAISE EXCEPTION 'UNITÉ : % ligne(s) à changer, 35 attendues '
                                    '(30 à Rennes, 2 pour Javrezac, 3 à Nice).', n; END IF;
    SELECT count(*) INTO n FROM t116_retire;
    IF n <> 4 THEN RAISE EXCEPTION 'RETRAIT : % ligne(s), 22 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t116_borne;
    IF n <> 0 THEN RAISE EXCEPTION 'AUBAGNE : % borne(s) à déplacer, 13 attendues.', n; END IF;

    SELECT count(*) INTO n FROM t116_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t116_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM t116_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) posées hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t116_pose a JOIN t116_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré.
    SELECT count(*) INTO n FROM t116_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t116_retire r WHERE r.membership_id = m.membership_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, à gauche
    -- ou à droite : on comble un trou, on ne pose pas une période isolée.
    SELECT count(*) INTO n FROM t116_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au))
       AND NOT EXISTS (SELECT 1 FROM t116_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au))
       -- … sauf la fraction oubliée de 1968 : ses sœurs ont déjà la période.
       AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'canton'
                          AND m.atom_id <> p.atom_id AND m.atom_id LIKE '%#%'
                          AND split_part(m.atom_id, '#', 1) = split_part(p.atom_id, '#', 1)
                          AND m.valid_from = p.du);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine.', n; END IF;

    SELECT count(*) INTO n FROM t116_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t116_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;

END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t116_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p116_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text)
  AND  NOT EXISTS (SELECT 1 FROM t116_retire r WHERE r.membership_id = m.membership_id);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 6. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p116_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t116_unite;
UPDATE membership m SET unit_id = u.apres FROM t116_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p116_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t116_retire;
DELETE FROM membership m USING t116_retire r WHERE r.membership_id = m.membership_id;

-- Aubagne : les fins reculent d'abord, les débuts ensuite — jamais de
-- chevauchement entre l'atome entier et ses fractions.
INSERT INTO p116_trace (quoi, cle, avant)
SELECT 'membership_borne', membership_id::text, valid_from || '|' || valid_to FROM t116_borne;
UPDATE membership m SET valid_to = b.au FROM t116_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_to <> b.au;
UPDATE membership m SET valid_from = b.du FROM t116_borne b
 WHERE b.membership_id = m.membership_id AND m.valid_from <> b.du;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t116_pose
    RETURNING membership_id
)
INSERT INTO p116_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t116_nom
    RETURNING unit_version_id
)
INSERT INTO p116_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Écrit ==='
SELECT quoi, count(*) FROM p116_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t116_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t116_pose);
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 116
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 117 — ancien 117_creations_caen_rochefort_bourg_larochelle.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e117
-- ============================================================================
-- histgis — villes.sql § 117 : ce que les
--           lots 114 à 116 ne pouvaient pas faire sans créer
--
--   psql -d histgis -v etape=117 -f sql/villes.sql      -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=117 -f sql/villes.sql
--
-- ACCORD D'ADRIEN, 13 octobre 2026 : « tu peux créer pour Caen, Rochefort,
-- Bourg-Couronne […] pour La Rochelle on déplace ».
--
--   CAEN (n° 101) — décret 73-763 : Caen-V de 1973 est une part de la ville
--     seule (404 ha), que l'unité 1441 portera (elle devient Hérouville-Saint-
--     Clair (Caen-V) en 1982). Fraction `6530#1441` CRÉÉE, posée de 1973 à
--     1982. Avec elle : `#1408` (I), `#1409` (II), `#1439` (III), `#1442` (VI)
--     de 1973 à 1982, et les neuf fractions du décret 82-132 de 1982 à 1998.
--   ROCHEFORT (n° 107 a) — loi du 29 juin 1852 : avant elle un seul canton.
--     Unité `C17-Rochefort` CRÉÉE ; la ville entière et les communes des deux
--     cantons y sont de 1815 au 1852-06-29 ; les fractions et les communes ne
--     commencent dans Rochefort-Nord et -Sud qu'à cette date.
--   BOURG-COURONNE (n° 2) — décret 82-77, supprimé le 24 décembre 1984 :
--     unité `C01-Bourg-Couronne` CRÉÉE, onze communes du 1982-01-26 au
--     1985-03-10 ; Viriat dans son canton (0143) de 1985 à 1998.
--   LA ROCHELLE (n° 110 a, c) — les neuf fractions de 1985 étaient accrochées
--     à l'atome de Laleu (`18407`, commune réunie en 1880) : elles passent sur
--     `29365`, La Rochelle (sept fractions créées, les appartenances changent
--     d'atome). Puis les cantons I à IV de 1973 et I à VI de 1982, par numéro
--     (I = 1723, II = 1724, III = 1741, IV = 1742, V = 1744, VI = 1745).
--     Les ancres de `cartes/coupes_ville_ancres.csv` suivent (`29365#…`).
--
-- Après `116`, AVANT `98`. RÉVERSIBLE ET REJOUABLE : `p117_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p117_trace (
    quoi  text NOT NULL,   -- unit | atom | membership_atome | membership_borne | membership_pose | unit_version_pose
    cle   text NOT NULL,
    avant text,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- 0. Défaire le passage précédent
DELETE FROM unit_version v USING p117_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p117_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = t.avant::date FROM p117_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text;
UPDATE membership m SET atom_id = t.avant FROM p117_trace t
 WHERE t.quoi = 'membership_atome' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p117_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;   -- atom_geom suit (cascade)
DELETE FROM unit u USING p117_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p117_trace;
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p117_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t117_unit, t117_atom, t117_atome, t117_borne, t117_pose, t117_nom;

CREATE TEMP TABLE t117_unit (unit_id text, dep text, nom text);
INSERT INTO t117_unit VALUES ('C17-Rochefort', '17', 'Rochefort'), ('C01-Bourg-Couronne', '01', 'Bourg-Couronne');

-- Les fractions à créer : même forme et même source que leur sœur.
CREATE TEMP TABLE t117_atom (atom_id text, soeur text);
INSERT INTO t117_atom VALUES ('6530#1441', '6530#1440'),
  ('29365#1741', '29365#1723'), ('29365#1742', '29365#1723'), ('29365#1744', '29365#1723'),
  ('29365#1745', '29365#1723'), ('29365#1748', '29365#1723'), ('29365#1749', '29365#1723'),
  ('29365#1750', '29365#1723');

-- La Rochelle : toute appartenance d'une fraction de Laleu passe sur La Rochelle.
CREATE TEMP TABLE t117_atome AS
SELECT m.membership_id, m.atom_id AS avant, '29365#' || split_part(m.atom_id, '#', 2) AS apres,
       m.niveau, m.valid_from, m.valid_to
FROM   membership m WHERE m.atom_id LIKE '18407#17%';

-- Rochefort : ce qui commence trop tôt dans Rochefort-Nord et -Sud.
CREATE TEMP TABLE t117_borne AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id IN ('1721', '1722')
  AND  m.valid_from < DATE '1852-06-29' AND m.valid_to > DATE '1852-06-29';

CREATE TEMP TABLE t117_pose (par int, atom_id text, unit_id text, du date, au date);
-- Rochefort avant 1852 : la ville entière, et chaque commune à la place de ce qu'on raccourcit
INSERT INTO t117_pose
SELECT DISTINCT 107, split_part(b.atom_id, '#', 1), 'C17-Rochefort', b.valid_from, DATE '1852-06-29'
FROM   t117_borne b;
INSERT INTO t117_pose VALUES
  -- Bourg-Couronne
  (  2, '26510', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Péronnas
  (  2, '6212',  'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Buellas
  (  2, '19208', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Lent
  (  2, '23250', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Montcet
  (  2, '23767', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Montracol
  (  2, '27386', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Polliat
  (  2, '30422', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Saint-André-sur-Vieux-Jonc
  (  2, '34391', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Saint-Rémy
  (  2, '36195', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Servas
  (  2, '38807', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Vandeins
  (  2, '40820', 'C01-Bourg-Couronne', '1982-01-26', '1985-03-10'),   -- Viriat
  (  2, '40820', '0143',               '1985-03-10', '1998-03-15'),
  -- Caen 1973-1982
  (101, '6530#1408', '1408', '1973-09-23', '1982-03-14'),
  (101, '6530#1409', '1409', '1973-09-23', '1982-03-14'),
  (101, '6530#1439', '1439', '1973-09-23', '1982-03-14'),
  (101, '6530#1441', '1441', '1973-09-23', '1982-03-14'),
  (101, '6530#1442', '1442', '1973-09-23', '1982-03-14'),
  -- Caen 1982-1998
  (101, '6530#1408', '1408', '1982-03-14', '1998-03-15'),
  (101, '6530#1409', '1409', '1982-03-14', '1998-03-15'),
  (101, '6530#1439', '1439', '1982-03-14', '1998-03-15'),
  (101, '6530#1440', '1440', '1982-03-14', '1998-03-15'),
  (101, '6530#1442', '1442', '1982-03-14', '1998-03-15'),
  (101, '6530#1443', '1443', '1982-03-14', '1998-03-15'),
  (101, '6530#1444', '1444', '1982-03-14', '1998-03-15'),
  (101, '6530#1445', '1445', '1982-03-14', '1998-03-15'),
  (101, '6530#1446', '1446', '1982-03-14', '1998-03-15'),
  -- La Rochelle 1973-1982 et 1982-1985
  (110, '29365#1723', '1723', '1973-09-23', '1982-03-14'),
  (110, '29365#1724', '1724', '1973-09-23', '1982-03-14'),
  (110, '29365#1741', '1741', '1973-09-23', '1982-03-14'),
  (110, '29365#1742', '1742', '1973-09-23', '1982-03-14'),
  (110, '29365#1723', '1723', '1982-03-14', '1985-03-10'),
  (110, '29365#1724', '1724', '1982-03-14', '1985-03-10'),
  (110, '29365#1741', '1741', '1982-03-14', '1985-03-10'),
  (110, '29365#1742', '1742', '1982-03-14', '1985-03-10'),
  (110, '29365#1744', '1744', '1982-03-14', '1985-03-10'),
  (110, '29365#1745', '1745', '1982-03-14', '1985-03-10');

CREATE TEMP TABLE t117_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t117_nom VALUES (101, '1441', 'Caen-V', '1973-09-23', '1982-03-14');

\echo '=== 1. Ce qui sera fait ==='
SELECT 'unités créées' quoi, count(*) FROM t117_unit
UNION ALL SELECT 'fractions créées', count(*) FROM t117_atom
UNION ALL SELECT 'appartenances changées d''atome (La Rochelle)', count(*) FROM t117_atome
UNION ALL SELECT 'bornes (Rochefort 1852)', count(*) FROM t117_borne
UNION ALL SELECT 'poses', count(*) FROM t117_pose
UNION ALL SELECT 'noms', count(*) FROM t117_nom;
\echo '=== 2. Rochefort : ce qui est raccourci au 1852-06-29 ==='
SELECT atom_id, unit_id, valid_from, valid_to FROM t117_borne ORDER BY 2, 1;

DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p117_trace) THEN
        RAISE NOTICE 'Trace non vide : garde-fous sautés.'; RETURN;
    END IF;
    SELECT count(*) INTO n FROM t117_unit t JOIN unit u USING (unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t117_atom t JOIN atom a USING (atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t117_atom t WHERE NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = t.soeur);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % sœur(s) sans géométrie.', n; END IF;
    SELECT count(*) INTO n FROM t117_atome;
    IF n = 0 THEN RAISE EXCEPTION 'LA ROCHELLE : aucune appartenance sur 18407#17… — déjà déplacées ?'; END IF;
    SELECT count(*) INTO n FROM t117_borne WHERE atom_id IN ('29352#1721', '29352#1722');
    IF n <> 2 THEN RAISE EXCEPTION 'ROCHEFORT : % fraction(s) à raccourcir, 2 attendues.', n; END IF;
    -- Une pose ne recouvre rien, hors ce qui va être raccourci (Rochefort).
    SELECT count(*) INTO n FROM t117_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t117_borne b WHERE b.membership_id = m.membership_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) déjà occupée(s).', n; END IF;
    SELECT count(*) INTO n FROM t117_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) hors de leur canton.', n; END IF;
END $$;

\echo '=== 3. Périodes à poser déjà occupées (attendu : aucune ligne) ==='
SELECT p.par, p.atom_id, p.du, p.au, m.unit_id, m.periode
FROM   t117_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM t117_borne b WHERE b.membership_id = m.membership_id)
  AND  NOT EXISTS (SELECT 1 FROM p117_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'canton', dep, unit_id, NULL, NULL, nom, true FROM t117_unit;
INSERT INTO p117_trace (quoi, cle) SELECT 'unit', unit_id FROM t117_unit;

INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT t.atom_id, s.cassini, true, s.insee_geofla FROM t117_atom t JOIN atom s ON s.atom_id = t.soeur;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true FROM t117_atom t JOIN atom_geom g ON g.atom_id = t.soeur;
INSERT INTO p117_trace (quoi, cle) SELECT 'atom', atom_id FROM t117_atom;

INSERT INTO p117_trace (quoi, cle, avant) SELECT 'membership_atome', membership_id::text, avant FROM t117_atome;
UPDATE membership m SET atom_id = a.apres FROM t117_atome a WHERE a.membership_id = m.membership_id;

INSERT INTO p117_trace (quoi, cle, avant) SELECT 'membership_borne', membership_id::text, valid_from::text FROM t117_borne;
UPDATE membership m SET valid_from = DATE '1852-06-29' FROM t117_borne b WHERE b.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t117_pose RETURNING membership_id)
INSERT INTO p117_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t117_nom RETURNING unit_version_id)
INSERT INTO p117_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
ANALYZE membership;
\echo '=== 4. Écrit ==='
SELECT quoi, count(*) FROM p117_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== 5. Atome entier et fractions en même temps (attendu : aucune ligne) ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN ('6530', '29352', '29365', '18407');

\if :{?appliquer}
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 117
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 124 — ancien 124_villes_lot_3.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e124
-- ============================================================================
-- histgis — villes.sql § 124 : quatrième lot de
--           `cartes/a_inscrire_en_base.md` (après `112`, `114`, `115`) — les
--           entrées 111 à 128, écrites
--           du 14 au 21 octobre 2026 en découpant les villes
--
--   psql -d histgis -v etape=124 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=124 -f sql/villes.sql
--
-- Inscrit, à la demande d'Adrien (23 octobre 2026 : « met à jour la base avec
-- inscrire en base »), les entrées n° 111 (Vierzon), 112 (Dinan), 113 (Brive),
-- 114 (Guéret), 115 (Périgueux), 116 (Montbéliard), 117 (Montélimar),
-- 118 (Romans), 119 (Crest), 120 (Dijon), 121 (Besançon), 122 (Louviers),
-- 123 (Bernay), 125 (Valence), 126 (Vernon) et 128 (Toulouse). Même modèle
-- que `114` ; même place : après `117`, AVANT `98`.
--
-- La base a bougé depuis l'écriture des entrées : `120` (19 octobre) a comblé
-- par la règle A la plupart des trous de communes rurales qu'elles signalaient
-- (Bethoncourt, Ancône, La Touche, Montmiral, Aouste, Gigors, Saou, Cosnac et
-- Malemort de 1955 à 1968, Caouënnec), et `96` a rendu Bézu-la-Forêt entière
-- à Lyons (n° 124 : plus rien à faire). Ce fichier ne pose que ce qui manque
-- au 23 octobre 2026, et ses garde-fous refusent toute période déjà occupée.
--
-- QUATRE GESTES, comme `114`
-- ==========================
--   posé     les fractions des villes sur le régime du décret ; les communes
--            rurales encore sans canton (Brive-Sud 1951-1954, les communes du
--            sud de Valence 1941/1955-1968, Bourg-lès-Valence et
--            Saint-Marcel 1973-1985, Toulouse IX, XI, XII, XV 1973-1998,
--            Mondonville 1955-1973) ;
--   retiré   l'atome entier là où la ville a ses fractions (Brive 1968-1982,
--            Valence 1968-1973) ; les deux fractions fantômes du COG de 1968
--            rangées dans Lannion (2219) : `11851#2219` (Dinan, ligne de
--            Caouënnec lue sous le code 050) et `17035#2219` (L'Hermitage-Lorge,
--            dont l'atome entier est dans 2234 sur la même période — « à
--            vérifier » dans l'entrée 112, vérifié ici : même défaut), avec
--            sa sœur `17035#2234`, qui double l'atome entier dans son canton ;
--   changé d'unité  Beauzelle, Blagnac, Colomiers, Cornebarrieu, Mondonville
--            de 1973 à 1998 : Toulouse-XIII au décret 73-815 (3148), et non le
--            canton de Blagnac (3151), qui ne naît qu'au décret de 1997 ;
--   borne    la fin de l'atome entier ramenée au décret qui coupe la ville :
--            Brive au 1951-09-13, Valence au 1964-03-08.
--
-- VALENCE 1973 (n° 125 b) : l'entrée tenait la correspondance I / II / III =
-- 2629 / 2630 / 2631 pour SUPPOSÉE. Elle est retenue : le décret 84-1224 garde
-- la même géographie (I au nord contre Bourg, II au sud contre Portes, III à
-- l'est contre Saint-Marcel), et les codes de 1985 sont ceux de ses numéros
-- (2629 = 1er canton, 2630 = 2e, 2631 = 3e, 2636 = 4e créé en 1985).
--
-- DATES : règle de `75` et de `112`, le premier tour qui suit le décret
-- (1964-03-08, 1973-09-23, 1982-03-14, 1985-03-10, 1992-03-22, 1998-03-15) ;
-- Brive au décret du 13 septembre 1951 lui-même, comme ses communes rurales
-- dans la base (et la ligne `19031-51`).
--
-- CE QUE CE FICHIER NE FAIT PAS (reste dans `a_inscrire_en_base.md`)
--   Dreux (n° 127 : deux unités de 1973 à créer) ; Dijon VI à VIII (noms non
--   confirmés par la base) ; Portet, Cugnaux et Tournefeuille du 1998-03-15
--   au 1998-04-01 (leur canton de 1998 commence au COG) ; tout ce qui demande
--   une ligne, un texte ou un arbitrage.
--
-- RÉVERSIBLE ET REJOUABLE : `p124_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p124_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | membership_borne | unit_version_pose
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité ; 'atome|unité|du|au' pour un retrait ; 'du|au' pour une borne
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p124_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p124_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
-- Les bornes ne font que reculer des fins : on les rend avant de remettre les
-- lignes retirées, qui commencent à l'ancienne fin.
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date,
                        valid_to   = split_part(t.avant, '|', 2)::date
  FROM p124_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p124_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p124_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p124_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p124_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t124_unite, t124_retire_v, t124_retire, t124_borne_v, t124_borne, t124_pose, t124_nom;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t124_unite AS
-- n° 128 — Toulouse-XIII (décret 73-815) : Beauzelle, Blagnac, Colomiers,
-- Cornebarrieu, Mondonville et une part de la ville ; Blagnac (3151) est du
-- décret de 1997.
SELECT 128 AS par, m.membership_id, m.atom_id, m.unit_id AS avant, '3148'::text AS apres,
       m.valid_from, m.valid_to
FROM   membership m
WHERE  m.niveau = 'canton' AND m.unit_id = '3151'
  AND  m.atom_id IN ('2594', '4388', '9948', '10343', '22893')
  AND  m.periode <@ daterange(DATE '1973-09-23', DATE '1998-03-15', '[)');

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t124_retire_v (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t124_retire_v VALUES
  (112, '11851#2219', '2219', '1968-01-01', '1982-03-14'),   -- Dinan dans Lannion (Caouënnec lue 050)
  (112, '17035#2219', '2219', '1968-01-01', '1982-03-14'),   -- L'Hermitage-Lorge dans Lannion, même défaut
  (112, '17035#2234', '2234', '1968-01-01', '1982-03-14'),   -- … et sa sœur, doublon de l'atome entier (2234)
  (113, '6008',       '1906', '1968-01-01', '1982-03-14'),   -- Brive entière dans Brive-Nord
  (125, '38655',      '2629', '1968-01-01', '1973-09-23');   -- Valence entière dans Valence-Nord
CREATE TEMP TABLE t124_retire AS
SELECT r.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   t124_retire_v r
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                   AND m.periode <@ daterange(r.du, r.au, '[)');

-- ---------------------------------------------------------------------------
-- 3. Les bornes — l'atome entier s'arrête au décret qui coupe la ville
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t124_borne_v (par int, atom_id text, unit_id text, du_avant date, au_avant date, au date);
INSERT INTO t124_borne_v VALUES
  (113, '6008',  '1906', '1941-01-01', '1968-01-01', '1951-09-13'),   -- décret du 13 septembre 1951
  (125, '38655', '2629', '1955-01-01', '1968-01-01', '1964-03-08');   -- décret du 28 janvier 1964
CREATE TEMP TABLE t124_borne AS
SELECT b.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to,
       m.valid_from AS du, b.au
FROM   t124_borne_v b
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = b.atom_id AND m.unit_id = b.unit_id
                   AND m.valid_from = b.du_avant AND m.valid_to = b.au_avant;

-- ---------------------------------------------------------------------------
-- 4. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t124_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t124_pose VALUES
  -- 111 — Vierzon : décret 73-764, Vierzon-I et Vierzon-II
  (111, '39847#1829', '1829', '1973-09-23', '1982-03-14'),
  (111, '39847#1830', '1830', '1973-09-23', '1982-03-14'),
  -- 112 — Dinan : même régime de l'an X à 2015
  (112, '11851#2211', '2211', '1941-01-01', '1968-01-01'),
  (112, '11851#2212', '2212', '1941-01-01', '1968-01-01'),
  -- 113 — Brive : Nord / Sud en 1951, cinq cantons en 1982 (82-120)
  (113, '6008#1906',  '1906', '1951-09-13', '1982-03-14'),
  (113, '6008#1930',  '1930', '1951-09-13', '1982-03-14'),
  (113, '6008#1906',  '1906', '1982-03-14', '1985-03-10'),
  (113, '6008#1930',  '1930', '1982-03-14', '1985-03-10'),
  (113, '6008#1931',  '1931', '1982-03-14', '1985-03-10'),
  (113, '6008#1932',  '1932', '1982-03-14', '1985-03-10'),
  (113, '6008#1933',  '1933', '1982-03-14', '1985-03-10'),
  (113, '10415',      '1930', '1951-09-13', '1954-01-01'),   -- Cosnac
  (113, '17976',      '1930', '1951-09-13', '1954-01-01'),   -- Jugeals-Nazareth
  (113, '20803',      '1930', '1951-09-13', '1954-01-01'),   -- Malemort
  (113, '25069',      '1930', '1951-09-13', '1954-01-01'),   -- Noailles
  (113, '13138',      '1930', '1951-09-13', '1954-01-01'),   -- Estivals
  (113, '24721',      '1930', '1951-09-13', '1954-01-01'),   -- Nespouls
  (113, '28143',      '1930', '1951-09-13', '1954-01-01'),   -- La Chapelle-aux-Brocs
  (113, '20803',      '1934', '1982-03-14', '1985-03-10'),   -- Malemort, chef-lieu de 1934
  -- 116 — Montbéliard : un canton jusqu'en 1973 (73-814), Est / Ouest ensuite
  (116, '23194',      '2514', '1955-01-01', '1973-09-23'),
  (116, '23194#2514', '2514', '1973-09-23', '1982-03-14'),
  (116, '23194#2530', '2530', '1973-09-23', '1982-03-14'),
  -- 117 — Montélimar : au nord / au sud du Roubion (73-718)
  (117, '23337#2616', '2616', '1973-09-23', '1985-03-10'),
  (117, '23337#2633', '2633', '1973-09-23', '1985-03-10'),
  -- 118 — Romans (73-718)
  (118, '29521#2621', '2621', '1973-09-23', '1985-03-10'),
  (118, '29521#2635', '2635', '1973-09-23', '1985-03-10'),
  -- 119 — Crest : la Drôme, de l'an X à 2015
  (119, '11045#2607', '2607', '1973-09-23', '1985-03-10'),
  (119, '11045#2608', '2608', '1973-09-23', '1985-03-10'),
  -- 121 — Besançon : Nord divisé en Nord, Est, Ouest (73-814)
  (121, '3928#2505',  '2505', '1973-09-23', '1982-03-14'),
  (121, '3928#2506',  '2506', '1973-09-23', '1982-03-14'),
  (121, '3928#2528',  '2528', '1973-09-23', '1982-03-14'),
  (121, '3928#2529',  '2529', '1973-09-23', '1982-03-14'),
  (121, '7738',       '2528', '1973-09-23', '1982-03-14'),   -- Chalezeule
  (121, '7700',       '2528', '1973-09-23', '1982-03-14'),   -- Chalèze
  -- 122 — Louviers (82-56)
  (122, '20191#2721', '2721', '1982-03-14', '1992-03-22'),
  (122, '20191#2739', '2739', '1982-03-14', '1992-03-22'),
  -- 123 — Bernay : entière jusqu'au décret 85-145
  (123, '3797',       '2705', '1982-03-14', '1985-03-10'),
  (123, '3797#2705',  '2705', '1985-03-10', '1992-03-22'),
  (123, '3797#2741',  '2741', '1985-03-10', '1992-03-22'),
  -- 125 — Valence : Nord / Sud en 1964, I à III en 1973 (73-718)
  (125, '38655#2629', '2629', '1964-03-08', '1973-09-23'),
  (125, '38655#2630', '2630', '1964-03-08', '1973-09-23'),
  (125, '38655#2629', '2629', '1973-09-23', '1985-03-10'),
  (125, '38655#2630', '2630', '1973-09-23', '1985-03-10'),
  (125, '38655#2631', '2631', '1973-09-23', '1985-03-10'),
  (125, '13241',      '2629', '1941-01-01', '1964-03-08'),   -- Étoile-sur-Rhône
  (125, '13241',      '2630', '1964-03-08', '1968-01-01'),
  (125, '3238',       '2629', '1955-01-01', '1964-03-08'),   -- Beaumont-lès-Valence
  (125, '3238',       '2630', '1964-03-08', '1968-01-01'),
  (125, '38534',      '2629', '1955-01-01', '1964-03-08'),   -- Beauvallon
  (125, '38534',      '2630', '1964-03-08', '1968-01-01'),
  (125, '13841',      '2629', '1955-01-01', '1964-03-08'),   -- Portes-lès-Valence
  (125, '13841',      '2630', '1964-03-08', '1968-01-01'),
  (125, '23626',      '2629', '1955-01-01', '1964-03-08'),   -- Montéléger
  (125, '23626',      '2630', '1964-03-08', '1973-09-23'),
  (125, '5304',       '2632', '1973-09-23', '1985-03-10'),   -- Bourg-lès-Valence
  (125, '33151',      '2632', '1973-09-23', '1985-03-10'),   -- Saint-Marcel-lès-Valence
  -- 126 — Vernon (82-56)
  (126, '39507#2736', '2736', '1982-03-14', '1992-03-22'),
  (126, '39507#2740', '2740', '1982-03-14', '1992-03-22'),
  -- 128 — Toulouse : quinze cantons (73-815), jusqu'au décret de 1997
  (128, '37818#3133', '3133', '1973-09-23', '1998-03-15'),
  (128, '37818#3134', '3134', '1973-09-23', '1998-03-15'),
  (128, '37818#3135', '3135', '1973-09-23', '1998-03-15'),
  (128, '37818#3136', '3136', '1973-09-23', '1998-03-15'),
  (128, '37818#3140', '3140', '1973-09-23', '1998-03-15'),
  (128, '37818#3141', '3141', '1973-09-23', '1998-03-15'),
  (128, '37818#3142', '3142', '1973-09-23', '1998-03-15'),
  (128, '37818#3143', '3143', '1973-09-23', '1998-03-15'),
  (128, '37818#3144', '3144', '1973-09-23', '1998-03-15'),
  (128, '37818#3145', '3145', '1973-09-23', '1998-03-15'),
  (128, '37818#3146', '3146', '1973-09-23', '1998-03-15'),
  (128, '37818#3147', '3147', '1973-09-23', '1998-03-15'),
  (128, '37818#3148', '3148', '1973-09-23', '1998-03-15'),
  (128, '37818#3149', '3149', '1973-09-23', '1998-03-15'),
  (128, '37818#3150', '3150', '1973-09-23', '1998-03-15'),
  (128, '28599',      '3144', '1973-09-23', '1998-03-15'),   -- Ramonville (IX)
  (128, '27672',      '3146', '1973-09-23', '1998-03-15'),   -- Portet (XI)
  (128, '11297',      '3147', '1973-09-23', '1998-03-15'),   -- Cugnaux (XII)
  (128, '37878',      '3147', '1973-09-23', '1998-03-15'),   -- Tournefeuille (XII)
  (128, '33013',      '3150', '1973-09-23', '1998-03-15'),   -- Saint-Loup-Cammas (XV)
  (128, '22893',      '3135', '1955-01-01', '1973-09-23');   -- Mondonville, Toulouse-Ouest jusqu'au décret

CREATE TEMP TABLE t124_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t124_nom VALUES
  (111, '1829', 'Vierzon-I',                    '1973-09-23', '1999-01-01'),
  (111, '1830', 'Vierzon-II',                   '1973-09-23', '1999-01-01'),
  (113, '1906', 'Brive-Nord',                   '1951-09-13', '1982-03-14'),
  (113, '1906', 'Brive-la-Gaillarde-Nord-Est',  '1982-03-14', '1999-01-01'),
  (113, '1930', 'Brive-Sud',                    '1951-09-13', '1982-03-14'),
  (114, '2319', 'Guéret',                       '1941-01-01', '1973-09-23'),
  (114, '2319', 'Guéret-Nord',                  '1973-09-23', '1999-01-01'),
  (115, '2427', 'Périgueux',                    '1941-01-01', '1973-09-23'),
  (115, '2427', 'Périgueux-Centre',             '1973-09-23', '1999-01-01'),
  (116, '2514', 'Montbéliard-Est',              '1973-09-23', '1999-01-01'),
  (117, '2616', 'Montélimar-I',                 '1973-09-23', '1999-01-01'),
  (117, '2633', 'Montélimar-II',                '1973-09-23', '1999-01-01'),
  (118, '2621', 'Romans-sur-Isère',             '1941-01-01', '1973-09-23'),
  (118, '2621', 'Romans-sur-Isère-I',           '1973-09-23', '1999-01-01'),
  (118, '2635', 'Romans-sur-Isère-II',          '1973-09-23', '1999-01-01'),
  (120, '2109', 'Dijon-I',                      '1973-09-23', '1999-01-01'),
  (120, '2110', 'Dijon-II',                     '1973-09-23', '1999-01-01'),
  (120, '2111', 'Dijon-III',                    '1973-09-23', '1999-01-01'),
  (120, '2139', 'Dijon-V',                      '1973-09-23', '1999-01-01'),
  (121, '2505', 'Besançon-Nord-Est',            '1982-03-14', '1999-01-01'),
  (122, '2721', 'Louviers-Nord',                '1982-03-14', '1999-01-01'),
  (123, '2705', 'Bernay-Ouest',                 '1985-03-10', '1999-01-01'),
  (123, '2741', 'Bernay-Est',                   '1985-03-10', '1999-01-01'),
  (125, '2629', 'Valence-Nord',                 '1964-03-08', '1973-09-23'),
  (125, '2629', 'Valence-I',                    '1973-09-23', '1999-01-01'),
  (125, '2630', 'Valence-Sud',                  '1964-03-08', '1973-09-23'),
  (125, '2630', 'Valence-II',                   '1973-09-23', '1999-01-01'),
  (125, '2631', 'Valence-III',                  '1973-09-23', '1999-01-01'),
  (125, '2636', 'Valence-IV',                   '1985-03-10', '1999-01-01'),
  (126, '2736', 'Vernon-Nord',                  '1982-03-14', '1999-01-01'),
  (126, '2740', 'Vernon-Sud',                   '1982-03-14', '1999-01-01'),
  (128, '3133', 'Toulouse-I',                   '1973-09-23', '1999-01-01'),
  (128, '3134', 'Toulouse-II',                  '1973-09-23', '1999-01-01'),
  (128, '3135', 'Toulouse-III',                 '1973-09-23', '1999-01-01'),
  (128, '3136', 'Toulouse-IV',                  '1973-09-23', '1999-01-01'),
  (128, '3140', 'Toulouse-V',                   '1973-09-23', '1999-01-01'),
  (128, '3141', 'Toulouse-VI',                  '1973-09-23', '1999-01-01'),
  (128, '3142', 'Toulouse-VII',                 '1973-09-23', '1999-01-01'),
  (128, '3143', 'Toulouse-VIII',                '1973-09-23', '1999-01-01'),
  (128, '3144', 'Toulouse-IX',                  '1973-09-23', '1999-01-01'),
  (128, '3145', 'Toulouse-X',                   '1973-09-23', '1999-01-01'),
  (128, '3146', 'Toulouse-XI',                  '1973-09-23', '1999-01-01'),
  (128, '3147', 'Toulouse-XII',                 '1973-09-23', '1999-01-01'),
  (128, '3148', 'Toulouse-XIII',                '1973-09-23', '1999-01-01'),
  (128, '3149', 'Toulouse-XIV',                 '1973-09-23', '1999-01-01'),
  (128, '3150', 'Toulouse-XV',                  '1973-09-23', '1999-01-01');

\echo ''
-- Une pose dont un BOUT est déjà porté au MÊME canton est raccourcie
-- (`rogne_poses`, socle.sql § 03, 19 décembre 2026 — même cause que dans `112`).
DROP TABLE IF EXISTS t124_rogne;
CREATE TEMP TABLE t124_rogne AS SELECT * FROM rogne_poses('t124_pose', 'p124_trace');
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT * FROM t124_rogne;
\echo ''
\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t124_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t124_retire GROUP BY 1
UNION ALL SELECT par, 'borne', count(*), min(du), max(au) FROM t124_borne GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t124_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t124_nom GROUP BY 1
ORDER BY 1, 2;
-- Attendu au premier passage : 5 changements d'unité (Toulouse-XIII),
-- 10 retraits (Dinan 2, L'Hermitage-Lorge 4, Brive 2, Valence 2 : le COG de
-- 1968 coupe chaque période au 1969-01-01), 2 bornes, 79 poses, 46 noms.

-- ---------------------------------------------------------------------------
-- 5. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p124_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) INTO n FROM t124_unite;
    IF n <> 5 THEN RAISE EXCEPTION 'UNITÉ : % ligne(s) à changer, 5 attendues (Toulouse-XIII).', n; END IF;
    SELECT count(*) INTO n FROM t124_retire;
    IF n <> 10 THEN RAISE EXCEPTION 'RETRAIT : % ligne(s), 10 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t124_borne;
    IF n <> 2 THEN RAISE EXCEPTION 'BORNE : % ligne(s), 2 attendues (Brive, Valence).', n; END IF;

    SELECT count(*) INTO n FROM t124_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM t124_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM t124_pose p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) posées hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t124_pose a JOIN t124_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré
    -- ou raccourci.
    SELECT count(*) INTO n FROM t124_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t124_retire r WHERE r.membership_id = m.membership_id)
       AND NOT EXISTS (SELECT 1 FROM t124_borne b WHERE b.membership_id = m.membership_id
                          AND daterange(b.du, b.au, '[)') * daterange(p.du, p.au, '[)') = 'empty');
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, à gauche
    -- ou à droite (ou la borne qui la précède) : on comble un trou, on ne pose
    -- pas une période isolée.
    SELECT count(*) INTO n FROM t124_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au))
       AND NOT EXISTS (SELECT 1 FROM t124_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au))
       AND NOT EXISTS (SELECT 1 FROM t124_borne b WHERE b.atom_id = split_part(p.atom_id, '#', 1)
                          AND b.au = p.du);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine.', n; END IF;

    SELECT count(*) INTO n FROM t124_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t124_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;
    -- 79 poses écrites ici ; celles que la base portait déjà entièrement au
    -- même canton ont été retirées par `rogne_poses` (§ 0 bis).
    SELECT count(*) INTO n FROM t124_pose;
    IF n + (SELECT count(*) FROM t124_rogne WHERE du_neuf IS NULL) <> 79 THEN
        RAISE EXCEPTION 'POSE : % ligne(s) et % retirée(s), 79 attendues.',
                        n, (SELECT count(*) FROM t124_rogne WHERE du_neuf IS NULL);
    END IF;
    SELECT count(*) INTO n FROM t124_nom;
    IF n <> 46 THEN RAISE EXCEPTION 'NOMS : % ligne(s), 46 attendues.', n; END IF;
END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, m.unit_id, m.periode
FROM   t124_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p124_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text)
  AND  NOT EXISTS (SELECT 1 FROM t124_retire r WHERE r.membership_id = m.membership_id)
  AND  NOT EXISTS (SELECT 1 FROM t124_borne b WHERE b.membership_id = m.membership_id);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 6. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p124_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t124_unite;
UPDATE membership m SET unit_id = u.apres FROM t124_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p124_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t124_retire;
DELETE FROM membership m USING t124_retire r WHERE r.membership_id = m.membership_id;

INSERT INTO p124_trace (quoi, cle, avant)
SELECT 'membership_borne', membership_id::text, valid_from || '|' || valid_to FROM t124_borne;
UPDATE membership m SET valid_to = b.au FROM t124_borne b
 WHERE b.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t124_pose
    RETURNING membership_id
)
INSERT INTO p124_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t124_nom
    RETURNING unit_version_id
)
INSERT INTO p124_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3. Écrit ==='
SELECT quoi, count(*) FROM p124_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t124_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t124_pose
                                         UNION SELECT '17035');
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 124
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 139 — ancien 139_toulon_yzeure_moulins_est.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e139
-- ============================================================================
-- histgis — villes.sql § 139 : Toulon-sur-Allier et Yzeure
--           (Allier) rendues à Moulins-Est de 1941 à 1973
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=139 -f sql/villes.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=139 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=139 -f sql/villes.sql
--
-- Relevé le 31 octobre 2026, à la demande d'Adrien. Dans la base, les deux
-- communes étaient à Moulins-Est (0323) jusqu'en 1941, puis sans canton de
-- 1941 à 1968, puis à Neuilly-le-Réal (0325) de 1968 à 1973 ; Toulon était
-- encore sans canton de 1973 à 1985.
--
-- 1. 1941-1968. Le recensement de 1954 les lit au canton 23, Moulins-Est
--    (`cog1954/ocr_brut/p0114.txt`, l. 56, et `p0115.txt`, l. 38), mais le
--    dépouillement ne les a pas retenues : elles manquent dans
--    `cog1954/communes_1954.csv`, et le trou est resté.
--
-- 2. 1968-1973. Le jalon de 1968 (`59`, puis `81`) les mettait au canton
--    « 25 », Neuilly-le-Réal (`cog1968/communes_1968_fusion.csv`). C'est une
--    erreur d'OCR : le fascicule de l'Allier
--    (https://www.bnsp.insee.fr/ark:/12148/bd6t5358311n, f. 15 et 16, p. 11 et
--    12 imprimées) porte « 2 23 286 Toulon-sur-Allier » et « 2 23 321 Yzeure »,
--    soit le canton 23 comme Bressolles et Gennetines. L'annexe VII le confirme
--    (`cantons/annexe_vii.csv`, l. 36) : Moulins-Sud et Yzeure sont créés en
--    1973 par « division Moulins-E., qui disparaît ». Les quatre lignes 0325
--    de 1968-1973 sont RETIRÉES (gardées dans la trace).
--
-- 3. Toulon-sur-Allier, 1973-1985. Le décret n° 73-713 du 23 juillet 1973
--    (`jorf_txt/JORF_19730725_171_col.txt`, l. 729-731), art. 2 : « Canton de
--    Moulins-Sud, comprenant les communes de Bressoles et Toulon-sur-Allier,
--    ainsi que la portion de territoire de la ville de Moulins… ». Moulins-Sud
--    est l'unité 0323, où la base met déjà Bressolles de 1973 à 1985, et
--    Toulon dès 1985. Yzeure est déjà au canton d'Yzeure (0333) depuis 1973.
--    Toulon est donc posée à 0323 sans interruption de 1941 à 1985.
--
-- Circonscriptions : de 1945 à 1968 les deux atomes n'en avaient aucune
-- (l'ombre du trou cantonal). Celles de Bressolles, Gennetines et
-- Saint-Ennemond, de Moulins-Est comme elles : liste départementale
-- (L0301@1945) de 1945 à 1958, puis 1re circonscription (03-01@1958), qu'elles
-- ont déjà à partir de 1968. Rien n'est changé après 1968 : Neuilly-le-Réal
-- était aussi dans la 1re.
--
-- Non traité : 0323 n'a pas de nom (`unit_version`) de 1941 à 1999, et 0333
-- pas avant 1999. Les noms affichés retombent sur « Moulins-Est » et
-- « Yzeure ».
--
-- Réversible : `p139_trace`. Rejouable. Après `138` : il retire quatre lignes du
-- jalon de 1968 (`59`, `81`). Rejouer l'un de ceux-là demande de défaire
-- celui-ci d'abord.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p139_trace (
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
 WHERE EXISTS (SELECT 1 FROM p139_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p139_trace WHERE quoi = 'retire';
DELETE FROM p139_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- Lignes à retirer : Neuilly-le-Réal 1968-1973 (jalon de 1968 mal lu)
DROP TABLE IF EXISTS t139_retire;
CREATE TEMP TABLE t139_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM membership
 WHERE atom_id IN ('37813', '17696') AND niveau = 'canton' AND unit_id = '0325'
   AND valid_from >= '1968-01-01' AND valid_to <= '1973-09-23';

DROP TABLE IF EXISTS t139_lu;
CREATE TEMP TABLE t139_lu (atom_id text, niveau text, unit_id text, du date, au date, fonde text);
INSERT INTO t139_lu VALUES
('37813','canton','0323','1941-01-01','1985-03-10','Toulon-sur-Allier : Moulins-Est (1954 et 1968 : canton 23), puis Moulins-Sud (73-713)'),
('37813','circo','L0301@1945','1945-01-01','1958-01-01','liste départementale'),
('37813','circo','03-01@1958','1958-01-01','1968-01-01','1958 : canton de Moulins-Est'),
('17696','canton','0323','1941-01-01','1973-09-23','Yzeure : Moulins-Est (1954 et 1968 : canton 23) ; annexe VII'),
('17696','circo','L0301@1945','1945-01-01','1958-01-01','liste départementale'),
('17696','circo','03-01@1958','1958-01-01','1968-01-01','1958 : canton de Moulins-Est');

\echo ''
\echo '=== 1. Retirés (attendu : 4, Neuilly-le-Réal 1968-1973) ==='
SELECT * FROM t139_retire ORDER BY atom_id, valid_from;

\echo ''
\echo '=== 2. À poser (attendu : 6 lignes, aucune collision) ==='
SELECT l.atom_id, l.niveau, l.unit_id, l.du, l.au,
       (SELECT string_agg(m.unit_id||' '||m.valid_from||'→'||m.valid_to, ', ')
          FROM membership m WHERE m.atom_id = l.atom_id AND m.niveau = l.niveau
           AND m.periode && daterange(l.du, l.au, '[)')
           AND m.membership_id NOT IN (SELECT membership_id FROM t139_retire)) AS collision
  FROM t139_lu l ORDER BY 1, 2, 4;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t139_retire) <> 4 THEN
        RAISE EXCEPTION 'La base a bougé : les quatre lignes de Neuilly-le-Réal sont introuvables (recette 1).';
    END IF;
    IF EXISTS (SELECT 1 FROM t139_lu l JOIN membership m
                 ON m.atom_id = l.atom_id AND m.niveau = l.niveau
                AND m.periode && daterange(l.du, l.au, '[)')
              WHERE m.membership_id NOT IN (SELECT membership_id FROM t139_retire)) THEN
        RAISE EXCEPTION 'La base a bougé : un trou à combler est déjà occupé (recette 2).';
    END IF;
END $$;

INSERT INTO p139_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to
  FROM t139_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t139_retire);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, du, au FROM t139_lu
  RETURNING membership_id)
INSERT INTO p139_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p139_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 3. Moulins-Est / Moulins-Sud (0323) : composition à trois dates ==='
SELECT d, string_agg(a.insee_geofla, ' ' ORDER BY a.insee_geofla) AS communes
  FROM (VALUES ('1950-06-01'::date), ('1970-06-01'), ('1980-06-01')) v(d)
  JOIN membership m ON m.niveau = 'canton' AND m.unit_id = '0323' AND m.periode @> d
  JOIN atom a ON a.atom_id = m.atom_id
 GROUP BY d ORDER BY d;
\endif
-- fin du § 139
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 140 — ancien 140_blois_1973_1992.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e140
-- ============================================================================
-- histgis — villes.sql § 140 : Blois (Loir-et-Cher), quatre puis cinq
--           cantons de 1973 à 1992
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=140 -f sql/villes.sql                -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=140 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=140 -f sql/villes.sql
--
-- Relevé le 1er novembre 2026, à la demande d'Adrien, en découpant Blois
-- (`cartes/a_inscrire_en_base.md`, n° 153). Dans la base, la ville n'a que
-- deux fractions, 4549#4101 et #4102, de 1815 à 1992 ; #4125, #4126 et #4127
-- ne commencent qu'au COG de 1992.
--
-- 1. Décret n° 73-661 du 13 juillet 1973 (JO du 17 juillet 1973,
--    `jorf_txt/JORF_19730717_164_col.txt`, l. 1805 et suiv. ;
--    `cantons/composition_jo.csv`) : Blois-Est et Blois-Ouest remplacés par
--    Blois-I à IV. III est la ville seule, IV a Fossé, Marolles,
--    Saint-Bohaire, Saint-Lubin-en-Vergonnois et Saint-Sulpice. La base met
--    déjà ces cinq communes à 4127 dès 1973 : l'ancien IV y est l'unité 4127,
--    que `cantons/controle_composition_jo.csv` apparie à 41-27 par ses
--    communes. On garde cette convention : fraction de IV = #4127.
--
-- 2. Décret n° 82-60 du 20 janvier 1982 (JO du 22 janvier 1982, p. 339-340,
--    `jorf_txt/JORF_19820122_18_col.txt`, l. 1014-1039) : Blois-IV divisé en
--    IV, la ville seule, et V, qui garde les cinq communes. V reste 4127
--    (« Blois 5e canton » en 1999, avec les mêmes communes), le nouveau IV
--    est 4126.
--
-- 3. Saint-Claude-de-Diray (30975) et Vineuil (40761) : la base les laisse à
--    Blois-I (4101) de 1973 à 1985. Le décret 73-661 les met à Blois-II
--    (« Montlivault, Saint-Claude-de-Diray, Vineuil, Saint-Gervais-la-Forêt,
--    Chailles et Cellettes »), et le décret n° 84-1228 crée Vineuil « par
--    division de Blois-II » (annexe VII, l. 405) avec elles et Montlivault,
--    que la base met déjà à 4102. Les deux lignes 4101 sont RETIRÉES (gardées
--    dans la trace) et reposées à 4102.
--
-- Circonscriptions : toute la ville est dans la 1re (41-01@1958) jusqu'au
-- 1986-11-24, comme #4101 et #4102 ; les trois fractions la prennent de leur
-- début à cette date. Après, elles ont déjà 41-01@1986.
--
-- Noms (`unit_version`, vide de 1941 à 1999 pour ces cinq unités) : Blois-I,
-- II et III de 1973 à 1999, 4127 « Blois-IV » de 1973 à 1982 puis
-- « Blois-V », 4126 « Blois-IV » de 1982 à 1999.
--
-- Hors base, déjà posé : les lignes 41018-1973-* et 41018-1982-* de
-- `cartes/coupes_ville.csv`, avec des ancres datées pour chaque fraction. Après
-- application : `98` sous `appliquer`, le tableau, l'export du 41.
--
-- Réversible : `p140_trace`. Rejouable. Après `139`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p140_trace (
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
 WHERE EXISTS (SELECT 1 FROM p140_trace t
                WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text);
DELETE FROM unit_version v
 WHERE EXISTS (SELECT 1 FROM p140_trace t
                WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text);
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, ancien_from, ancien_to
  FROM p140_trace WHERE quoi = 'retire';
DELETE FROM p140_trace;
\endif

\if :{?defaire}
\echo ''
\echo '=== Trace retirée. ==='
\else

-- Lignes à retirer : Saint-Claude-de-Diray et Vineuil à Blois-I, 1973-1985
DROP TABLE IF EXISTS t140_retire;
CREATE TEMP TABLE t140_retire AS
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to
  FROM membership
 WHERE atom_id IN ('30975', '40761') AND niveau = 'canton' AND unit_id = '4101'
   AND valid_from = '1973-09-23' AND valid_to = '1985-03-10';

DROP TABLE IF EXISTS t140_lu;
CREATE TEMP TABLE t140_lu (atom_id text, niveau text, unit_id text, du date, au date, fonde text);
INSERT INTO t140_lu VALUES
('4549#4125','canton','4125','1973-09-23','1992-03-22','Blois-III, ville seule (73-661)'),
('4549#4127','canton','4127','1973-09-23','1992-03-22','Blois-IV (73-661) puis Blois-V (82-60), avec ses cinq communes'),
('4549#4126','canton','4126','1982-03-14','1992-03-22','Blois-IV, ville seule (82-60)'),
('4549#4125','circo','41-01@1958','1973-09-23','1986-11-24','1re circonscription, comme #4101 et #4102'),
('4549#4127','circo','41-01@1958','1973-09-23','1986-11-24','1re circonscription, comme #4101 et #4102'),
('4549#4126','circo','41-01@1958','1982-03-14','1986-11-24','1re circonscription, comme #4101 et #4102'),
('30975','canton','4102','1973-09-23','1985-03-10','Saint-Claude-de-Diray : Blois-II (73-661), puis Vineuil (84-1228)'),
('40761','canton','4102','1973-09-23','1985-03-10','Vineuil : Blois-II (73-661), puis Vineuil (84-1228)');

DROP TABLE IF EXISTS t140_nom;
CREATE TEMP TABLE t140_nom (unit_id text, nom text, du date, au date);
INSERT INTO t140_nom VALUES
('4101','Blois-I',  '1973-09-23','1999-01-01'),
('4102','Blois-II', '1973-09-23','1999-01-01'),
('4125','Blois-III','1973-09-23','1999-01-01'),
('4127','Blois-IV', '1973-09-23','1982-03-14'),
('4127','Blois-V',  '1982-03-14','1999-01-01'),
('4126','Blois-IV', '1982-03-14','1999-01-01');

\echo ''
\echo '=== 1. Retirés (attendu : 2, Saint-Claude-de-Diray et Vineuil à 4101, 1973-1985) ==='
SELECT * FROM t140_retire ORDER BY atom_id;

\echo ''
\echo '=== 2. À poser (attendu : 8 lignes, aucune collision) ==='
SELECT l.atom_id, l.niveau, l.unit_id, l.du, l.au,
       (SELECT string_agg(m.unit_id||' '||m.valid_from||'→'||m.valid_to, ', ')
          FROM membership m WHERE m.atom_id = l.atom_id AND m.niveau = l.niveau
           AND m.periode && daterange(l.du, l.au, '[)')
           AND m.membership_id NOT IN (SELECT membership_id FROM t140_retire)) AS collision
  FROM t140_lu l ORDER BY 2, 1, 4;

\echo ''
\echo '=== 3. Noms à poser (attendu : 6, aucune collision) ==='
SELECT n.*, (SELECT string_agg(v.nom||' '||v.valid_from||'→'||v.valid_to, ', ')
               FROM unit_version v WHERE v.unit_id = n.unit_id
                AND v.periode && daterange(n.du, n.au, '[)')) AS collision
  FROM t140_nom n ORDER BY 1, 3;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t140_retire) <> 2 THEN
        RAISE EXCEPTION 'La base a bougé : les deux lignes 4101 de Saint-Claude et Vineuil sont introuvables (recette 1).';
    END IF;
    IF EXISTS (SELECT 1 FROM t140_lu l JOIN membership m
                 ON m.atom_id = l.atom_id AND m.niveau = l.niveau
                AND m.periode && daterange(l.du, l.au, '[)')
              WHERE m.membership_id NOT IN (SELECT membership_id FROM t140_retire)) THEN
        RAISE EXCEPTION 'La base a bougé : une période à poser est déjà occupée (recette 2).';
    END IF;
    IF EXISTS (SELECT 1 FROM t140_nom n JOIN unit_version v
                 ON v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au, '[)')) THEN
        RAISE EXCEPTION 'La base a bougé : un nom à poser est déjà occupé (recette 3).';
    END IF;
END $$;

INSERT INTO p140_trace (quoi, cle, atom_id, unit_id, niveau, ancien_from, ancien_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to
  FROM t140_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t140_retire);

WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, niveau, du, au FROM t140_lu
  RETURNING membership_id)
INSERT INTO p140_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;

WITH ins AS (
  INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
  SELECT unit_id, nom, du, au FROM t140_nom
  RETURNING unit_version_id)
INSERT INTO p140_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;

\echo ''
\echo '=== Posé ==='
SELECT quoi, count(*) FROM p140_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== 4. Cantons de Blois à quatre dates : communes et fractions ==='
SELECT d, m.unit_id,
       string_agg(coalesce(a.insee_geofla, '')||CASE WHEN a.fraction THEN '#'||split_part(a.atom_id, '#', 2) ELSE '' END,
                  ' ' ORDER BY a.insee_geofla, a.atom_id) AS composition
  FROM (VALUES ('1970-06-01'::date), ('1980-06-01'), ('1984-06-01'), ('1990-06-01')) v(d)
  JOIN membership m ON m.niveau = 'canton' AND m.unit_id IN ('4101','4102','4125','4126','4127') AND m.periode @> d
  JOIN atom a ON a.atom_id = m.atom_id
 GROUP BY d, m.unit_id ORDER BY d, m.unit_id;
\endif
-- fin du § 140
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 144 — ancien 144_villes_lot_4.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e144
-- ============================================================================
-- histgis — villes.sql § 144 : cinquième lot de
--           `cartes/a_inscrire_en_base.md` (après `112`, `114`, `115`, `124`)
--
--   psql -d histgis -v etape=144 -f sql/villes.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=144 -f sql/villes.sql
--
-- Inscrit, à la demande d'Adrien (15 novembre 2026 : « fait les inscriptions
-- en base »), ce qui se fait SANS CRÉER dans les 173 entrées alors en attente :
-- 122 entrées inscrites en tout ou partie, 7 déjà faites par la base, 22 non
-- (unité ou fraction à créer, ligne manquante, arbitrage ouvert). Même modèle
-- que `124`, plus un sixième geste (le nom borné). Joué APRÈS `143`, comme
-- `140` : les ancres datées de `98` ne jouent qu'au tirage.
--
-- Les entrées, par classe (le détail, geste par geste, est dans le commentaire
-- de chaque ligne ci-dessous) :
--   ENTIÈRES  7 Charleville, 38 Tarbes, 61 Le Puy, 65 Béziers, 66 Montpellier,
--     70 Alès, 74 Royan, 76 Nîmes, 130 Quimper, 133 Pessac, 135 Auch, 136 Sète,
--     141 Châteauroux, 144 Tours, 145 Grenoble, 148 Dax, 149 Tartas,
--     150 Limoges, 151 Moulins, 154 Romorantin, 155 Vendôme, 156 Roanne,
--     157 Saint-Chamond, 158 Saint-Étienne, 159 Alleyras, 160 Brioude, 161 Rezé,
--     162 Saint-Herblain, 163 Saint-Nazaire, 165 Cahors, 167 Agen,
--     169 Villeneuve-sur-Lot, 170 Mende, 174 Cherbourg, 175 Saint-Lô,
--     176 Saint-Ovin, 177 Vesly, 179 Épernay, 180 Vitry-le-François,
--     181 Chaumont, 183 Château-Gontier, 186 Bar-le-Duc, 187 Verdun,
--     188 Lorient, 189 Vannes, 190 Thionville, 191 Cosne, 192 Nevers,
--     194 Cambrai, 195 Seclin, 197 Alençon, 198 Argentan, 199 Flers,
--     200 L'Aigle, 201 Arras, 203 Bruay, 205 Hénin-Beaumont, 208 Lacq,
--     211 Lourdes, 212 Colmar, 213 Mulhouse, 215 Adelans, 216 Vesoul, Héricourt,
--     Lure, 217 Autun, Le Creusot, Montceau, 218 Mâcon, 219 Albertville,
--     220 Annecy, 221 Annemasse, 222 Dieppe, Grand-Quevilly,
--     Saint-Étienne-du-Rouvray, Sotteville, 223 Chelles, 224 Poissy,
--     Saint-Germain, 225 Carmaux, Castres, Mazamet, Albi, 227 Hyères,
--     228 Avignon, 229 Châtellerault, 230 Saint-Junien, 231 Épinal,
--     232 Saint-Dié, 233 Corbeil, Évry, Massy, Savigny, 234 Clamart,
--     Châtenay-Malabry, 235 Colombes, 236 Courbevoie, 237 Gennevilliers,
--     238 Levallois, 239 Nanterre, 240 Rueil, 241 Aubervilliers, Aulnay,
--     242 Bondy, 243 Drancy, 245 Pantin, 246 Alfortville, 247 Créteil,
--     249 Ivry, 252 Villeneuve-Saint-Georges, 254 Vitry-sur-Seine,
--     257 Garges, 258 Pau, 259 Champigny, 260 La Seyne, 261 Biarritz,
--     266 Forbach.
--   EN PARTIE  5 Lisieux, 58 Nantes, 62 Saint-Étienne, 63 Tours, 69 Chartres,
--     93 Arles, 127 Dreux, 131 Brest, 132 Bastia, 134 Mérignac, 137 Saint-Malo,
--     139 Vitré, 140 Issoudun, 142 Joué, 143 Échirolles, 146 Saint-Martin-
--     d'Hères, 147 Chamrousse, 152 Montluçon, 164 Orléans, 168 Marmande,
--     171 Angers, 172 Cholet, 173 Jullouville, 178 Châlons, 182 Saint-Dizier,
--     184 Laval, 185 Vandœuvre, 196 Compiègne, 202 Béthune, 204 Calais,
--     206 Liévin, 207 Idron, 209 Nay, 214 Villeurbanne, 226 Montauban,
--     244 Montreuil, 248 Fontenay, 250 Saint-Maur, 251 Villejuif,
--     253 Vincennes, 262 Strasbourg, 263 Amiens, 264 Belfort, 265 Saint-Avold.
--   DÉJÀ FAITES  6, 14, 44, 45, 57, 166 (et Auch #3202/#3203).
--   NON  10, 23, 26, 39, 42, 43, 46, 47, 54, 56, 68, 100, 129 Ajaccio,
--     138 Fougères, 193 Villeneuve-d'Ascq, 210 Oloron, 255 Argenteuil,
--     256 Cergy, et les quatre entrées 2 à 5 de Paris (circonscriptions).
--
-- GESTES : poser des appartenances (fractions sur le régime du décret, ville
-- entière sur un trou, communes rurales encore sans canton), retirer des
-- fractions fantômes du COG de 1968 et des atomes entiers doublant leurs
-- fractions, borner, changer d'unité (communes rurales rangées contre le
-- décret), nommer (`unit_version`), et raccourcir deux versions de nom.
--
-- AU-DELÀ DE LA LETTRE DES ENTRÉES (commentaires « COMPLÉMENT » ou « en
-- sus ») : des communes rurales et des noms tirés des mêmes décrets, et la
-- ville entière sans canton de 1955 au décret suivant. À relire par Adrien :
-- Issoudun 1815-1985 (arrêté de l'an X lu sur les images Rondonneau, non
-- collationné sur Gallica) ; Montluçon 1858-1863 (Commentry, Hyds, Malicorne,
-- Colombier restent seules dans `C03-Montluçon`) ; Saint-Herblain 1973 (code
-- 4452 déduit) ; Seclin coupée au 1992-03-22 (décret 91-216) et non au 1994.
--
-- CE QUE CE FICHIER NE FAIT PAS : créer une unité ou une fraction (Saint-Dizier-
-- Est, Laval-Sud-Est, Vandœuvre, Compiègne-Sud de 1973, Villeneuve-d'Ascq
-- 1982, Cergy, Dreux 1973…), les circonscriptions des fractions posées, tout
-- ce qui demande une ligne, un texte ou un arbitrage.
--
-- RÉVERSIBLE ET REJOUABLE : `p144_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p144_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_unite | membership_retire | membership_borne | unit_version_pose | unit_version_borne
    cle   text NOT NULL,   -- membership_id ou unit_version_id
    avant text,            -- ancienne unité ; 'atome|unité|du|au' pour un retrait ; 'du|au' pour une borne
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
-- ---------------------------------------------------------------------------
DELETE FROM unit_version v USING p144_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
UPDATE unit_version v SET valid_from = split_part(t.avant, '|', 1)::date,
                          valid_to   = split_part(t.avant, '|', 2)::date
  FROM p144_trace t
 WHERE t.quoi = 'unit_version_borne' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p144_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date,
                        valid_to   = split_part(t.avant, '|', 2)::date
  FROM p144_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p144_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT split_part(t.avant, '|', 1), split_part(t.avant, '|', 2), 'canton',
       split_part(t.avant, '|', 3)::date, split_part(t.avant, '|', 4)::date
FROM   p144_trace t WHERE t.quoi = 'membership_retire';
TRUNCATE p144_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée,'
\echo '=== et les comptes qui suivent décrivent un second passage.'
SELECT quoi, count(*) FROM p144_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t144_unite_v, t144_unite, t144_retire_v, t144_retire, t144_borne_v, t144_borne,
                     t144_pose, t144_nom, t144_nomborne_v, t144_nomborne;

-- ---------------------------------------------------------------------------
-- 1. Ce qui change d'unité (la ligne en base, à ses bornes exactes)
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t144_unite_v (par int, atom_id text, avant text, apres text, du date, au date);
INSERT INTO t144_unite_v VALUES
  (7, '11531', '0805', '0832', '1973-09-23', '1982-03-14'),   -- Damouzy : Charleville-La Houillère, décret 73-715
  (7, '17320', '0805', '0832', '1973-09-23', '1982-03-14'),   -- Houldizy : Charleville-La Houillère, décret 73-715
  (7, '14597', '0815', '0833', '1973-09-23', '1982-03-14'),   -- La Francheville : Mézières-Est, décret 73-715
  (7, '15392', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Gernelle : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '17634', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Issancourt-et-Rumel : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '20338', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Lumes : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '32809', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Saint-Laurent : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '40466', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Villers-Semeuse : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '40579', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Ville-sur-Lumes : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (7, '40912', '0837', '0833', '1973-09-23', '1982-03-14'),   -- Vivier-au-Court : Mézières-Est, décret 73-715 (0837 Villers-Semeuse naît en 1982)
  (61, '12991', '4319', '4332', '1973-09-23', '1985-03-10'),   -- Espaly-Saint-Marcel : Le Puy-Ouest, décret du 2 août 1973
  (61, '7388', '4319', '4332', '1973-09-23', '1985-03-10'),   -- Ceyssac : Le Puy-Ouest, décret du 2 août 1973
  (61, '38782', '4320', '4333', '1973-09-23', '1985-03-10'),   -- Vals-près-le-Puy : Le Puy-Sud-Ouest, décret du 2 août 1973
  (158, '32430', '4219', '4220', '1973-09-23', '1985-03-10'),   -- Saint-Jean-Bonnefonds : Nord-Est-II, décret 73-662
  (158, '34289', '4228', '4220', '1973-09-23', '1985-03-10'),   -- Saint-Priest-en-Jarez : Nord-Est-II, décret 73-662
  (158, '31866', '4221', '4222', '1973-09-23', '1985-03-10'),   -- Saint-Genest-Lerpt : Nord-Ouest-II, décret 73-662
  (158, '29361', '4204', '4222', '1973-09-23', '1985-03-10'),   -- Roche-la-Molière : Nord-Ouest-II, décret 73-662
  (66, '7118', '3423', '3424', '1973-09-23', '1985-03-10'),   -- Castelnau-le-Lez : Montpellier-III, décret 73-722
  (66, '11010', '3423', '3424', '1973-09-23', '1985-03-10'),   -- Le Crès : Montpellier-III, décret 73-722
  (66, '18878', '3448', '3441', '1973-09-23', '1985-03-10'),   -- Lattes : Montpellier-V jusqu'en 1992 ; Lattes (3448) naît du décret 91-213
  (66, '18878', '3448', '3441', '1985-03-10', '1992-03-22'),   -- Lattes : idem
  (66, '26072', '3448', '3441', '1973-09-23', '1985-03-10'),   -- Palavas-les-Flots : Montpellier-V jusqu'en 1992 ; Lattes (3448) naît du décret 91-213
  (66, '26072', '3448', '3441', '1985-03-10', '1992-03-22'),   -- Palavas-les-Flots : idem
  (66, '26508', '3448', '3441', '1973-09-23', '1985-03-10'),   -- Pérols : Montpellier-V jusqu'en 1992 ; Lattes (3448) naît du décret 91-213
  (66, '26508', '3448', '3441', '1985-03-10', '1992-03-22'),   -- Pérols : idem
  (66, '15895', '3424', '3445', '1973-09-23', '1985-03-10'),   -- Grabels : Montpellier-IX, décret 73-722 (X de 1985 à 1992, déjà en base)
  (66, '18070', '3424', '3445', '1973-09-23', '1985-03-10'),   -- Juvignac : Montpellier-IX, décret 73-722 (X de 1985 à 1992, déjà en base)
  (66, '10723', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Cournonsec : Montpellier-VIII, décret 73-722
  (66, '10724', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Cournonterral : Montpellier-VIII, décret 73-722
  (66, '13410', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Fabrègues : Montpellier-VIII, décret 73-722
  (66, '19022', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Lavérune : Montpellier-VIII, décret 73-722
  (66, '24449', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Murviel-lès-Montpellier : Montpellier-VIII, décret 73-722
  (66, '26859', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Pignan : Montpellier-VIII, décret 73-722
  (66, '31931', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Saint-Georges-d'Orques : Montpellier-VIII, décret 73-722
  (66, '32537', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Saint-Jean-de-Védas : Montpellier-VIII, décret 73-722
  (66, '35542', '3424', '3444', '1973-09-23', '1992-03-22'),   -- Saussan : Montpellier-VIII, décret 73-722
  (76, '22498', '3017', '3043', '1973-09-23', '1982-03-14'),   -- Milhaud : Nîmes-V, décret 73-721
  (76, '15107', '3019', '3042', '1973-09-23', '1982-03-14'),   -- Garons : Nîmes-IV, décret 73-721
  (76, '6578', '3019', '3042', '1973-09-23', '1982-03-14'),   -- Caissargues : Nîmes-IV, décret 73-721
  (130, '12840', '2935', '2948', '1973-09-23', '1985-03-10'),   -- Ergué-Gabéric à Quimper-II (73-720 art. 1)
  (133, '40291', '3335', '3357', '1973-09-23', '1982-03-14'),   -- Villenave-d'Ornon au canton de Villenave-d Ornon (73-657 art. 4) ; 1 ligne
  (133, '15901', '3335', '3357', '1973-09-23', '1982-03-14'),   -- Gradignan au canton de Villenave-d Ornon (73-657 art. 4) ; 1 ligne
  (133, '6784', '3335', '3357', '1973-09-23', '1982-03-14'),   -- Canéjan au canton de Villenave-d Ornon (73-657 art. 4) ; 1 ligne
  (133, '7577', '3335', '3357', '1973-09-23', '1982-03-14'),   -- Cestas au canton de Villenave-d Ornon (73-657 art. 4) ; 1 ligne
  (140, '627', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Ambrault : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '627', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Ambrault : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '4772', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Bommiers : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '4772', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Bommiers : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '6007', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Brives : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '6007', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Brives : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '9438', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Chouday : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '9438', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Chouday : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '10092', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Condé : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '10092', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Condé : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '22364', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Meunet-Planches : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '22364', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Meunet-Planches : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '28167', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Pruniers : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '28167', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Pruniers : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '30500', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Saint-Aubin : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '30500', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Saint-Aubin : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '35838', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Ségry : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '35838', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Ségry : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '37494', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Thizay : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '37494', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Thizay : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '41039', '3612', '3613', '1815-01-01', '1870-01-01'),   -- Vouillon : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '41039', '3612', '3613', '1870-01-01', '1941-01-01'),   -- Vouillon : Sud-ouest de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '11866', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Diou : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '11866', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Diou : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '7923', '3613', '3612', '1815-01-01', '1870-01-01'),   -- La Champenoise : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '7923', '3613', '3612', '1870-01-01', '1941-01-01'),   -- La Champenoise : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '19752', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Lizeray : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '19752', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Lizeray : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '26301', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Paudy : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '26301', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Paudy : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '29005', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Reuilly : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '29005', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Reuilly : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '30459', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Saint-Aoustrille : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '30459', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Saint-Aoustrille : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '31449', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Sainte-Lizaigne : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '31449', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Sainte-Lizaigne : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '34886', '3613', '3612', '1815-01-01', '1870-01-01'),   -- Saint-Valentin : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (140, '34886', '3613', '3612', '1870-01-01', '1941-01-01'),   -- Saint-Valentin : Nord-est de l arrêté du 26 floréal an X (codes intervertis en base)
  (141, '11720', '3607', '3624', '1973-09-23', '1985-03-10'),   -- Déols à Châteauroux-Est (73-658) ; 1 ligne
  (141, '23507', '3607', '3624', '1973-09-23', '1985-03-10'),   -- Montierchaume à Châteauroux-Est (73-658) ; 1 ligne
  (141, '9833', '3614', '3624', '1973-09-23', '1985-03-10'),   -- Coings à Châteauroux-Est (73-658) ; 1 ligne
  (141, '11865', '3602', '3624', '1973-09-23', '1985-03-10'),   -- Diors à Châteauroux-Est (73-658) ; 1 ligne
  (141, '33528', '3607', '3625', '1973-09-23', '1985-03-10'),   -- Saint-Maur à Châteauroux-Ouest (73-658) ; 1 ligne
  (141, '40429', '3607', '3625', '1973-09-23', '1985-03-10'),   -- Villers-les-Ormes à Châteauroux-Ouest (73-658) ; 1 ligne
  (141, '25036', '3607', '3625', '1973-09-23', '1985-03-10'),   -- Niherne à Châteauroux-Ouest (73-658) ; 1 ligne
  (141, '20229', '3602', '3625', '1973-09-23', '1985-03-10'),   -- Luant à Châteauroux-Ouest (73-658) ; 1 ligne
  (141, '26516', '3602', '3625', '1973-09-23', '1985-03-10'),   -- La Pérouille à Châteauroux-Ouest (73-658) ; 1 ligne
  (150, '17616', '8713', '8731', '1973-09-23', '1982-03-14'),   -- HORS TEXTE DE L ENTRÉE : Isle au canton de Limoges-Isle (73-821, l. 2601) ; 1 ligne
  (150, '10885', '8713', '8733', '1973-09-23', '1988-09-25'),   -- HORS TEXTE DE L ENTRÉE : Couzeix au canton de Limoges-Couzeix (73-821, l. 2645) ; 1 ligne
  (150, '26062', '8711', '8735', '1973-09-23', '1988-09-25'),   -- HORS TEXTE DE L ENTRÉE : Le Palais-sur-Vienne au canton de Limoges-Le Palais (73-821, l. 2683) ; 1 ligne
  (156, '25886', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Ouches à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '27757', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Pouilly-les-Nonains à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '32571', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Saint-Jean-le-Puy (Saint-Jean-Saint-Maurice) à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '19119', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Saint-Léger-sur-Roanne à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '40271', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Villemontais à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '40416', '4216', '4234', '1973-09-23', '1985-03-10'),   -- Villerest à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (156, '33596', '4216', '4234', '1973-09-23', '1974-01-01'),   -- Saint-Maurice-sur-Loire à Roanne-Sud (73-662 art. 4) ; 1 ligne
  (161, '5214', '4404', '4451', '1973-09-23', '1985-03-10'),   -- Bouguenais au canton de Rezé dès 1973, décret 73-725 art. 3 (1 ligne en base)
  (162, '17552', '4426', '4452', '1973-09-23', '1982-03-14'),   -- Indre au canton de Saint-Herblain, 73-725 art. 2 (1 ligne en base)
  (163, '27643', '4439', '4453', '1973-09-23', '1982-03-14'),   -- Pornichet à Saint-Nazaire-Ouest dès 1973 (73-725 art. 5) (1 ligne en base)
  (167, '26263', '4701', '4737', '1973-09-23', '1988-09-25'),   -- Le Passage à Agen-Ouest, décret 73-663 (1 ligne en base)
  (168, '3289', '4719', '4738', '1973-09-23', '1988-09-25'),   -- Beaupuy à Marmande-Ouest (73-663, « Beanpuy » au JO) (1 ligne en base)
  (168, '31253', '4719', '4738', '1973-09-23', '1988-09-25'),   -- Sainte-Bazeille à Marmande-Ouest (73-663) (1 ligne en base)
  (168, '33477', '4719', '4738', '1973-09-23', '1988-09-25'),   -- Saint-Martin-Petit à Marmande-Ouest (73-663, vérifié : nommée au décret) (1 ligne en base)
  (172, '30923', '4935', '4940', '1973-09-23', '1976-03-07'),   -- Saint-Christophe-du-Bois à Cholet-III dès 1973 (73-727) (1 ligne en base)
  (172, '37282', '4912', '4940', '1973-09-23', '1985-03-10'),   -- La Tessoualle à Cholet-III dès 1973 (73-727) (1 ligne en base)
  (187, '3546', '5526', '5530', '1973-09-23', '1982-03-14'),   -- Belleray à Verdun-Ouest, décret 73-728 art. 2
  (187, '12278', '5526', '5530', '1973-09-23', '1982-03-14'),   -- Dugny-sur-Meuse à Verdun-Ouest, décret 73-728 art. 2
  (187, '36416', '5526', '5530', '1973-09-23', '1982-03-14'),   -- Sivry-la-Perche à Verdun-Ouest, décret 73-728 art. 2
  (188, '27085', '5618', '5642', '1982-03-14', '1985-03-10'),   -- Ploemeur au canton de Ploemeur, décret 82-62 art. 1er
  (188, '18769', '5618', '5642', '1982-03-14', '1985-03-10'),   -- Larmor-Plage au canton de Ploemeur, décret 82-62 art. 1er
  (192, '10522', '5816', '5828', '1973-09-23', '1985-03-10'),   -- Coulanges-lès-Nevers à Nevers-Nord, décret 73-817
  (192, '31455', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Saint-Éloi à Nevers-Rural (5832 Imphy ne naît qu'en 1985)
  (192, '35612', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Sauvigny-lès-Bois à Nevers-Rural
  (192, '17543', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Imphy à Nevers-Rural
  (192, '9274', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Chevenon à Nevers-Rural
  (192, '20584', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Magny-Cours à Nevers-Rural
  (192, '32406', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Saincaize-Meauce à Nevers-Rural
  (192, '15510', '5832', '5829', '1973-09-23', '1985-03-10'),   -- Gimouille à Nevers-Rural
  (202, '511', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Allouagne à Béthune-Sud, décret 73-818 art. 1er
  (202, '9432', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Chocques à Béthune-Sud, décret 73-818 art. 1er
  (202, '14480', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Fouquereuil à Béthune-Sud, décret 73-818 art. 1er
  (202, '14488', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Fouquières-lès-Béthune à Béthune-Sud, décret 73-818 art. 1er
  (202, '4087', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Labeuvrière à Béthune-Sud, décret 73-818 art. 1er
  (202, '28201', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Lapugnoy à Béthune-Sud, décret 73-818 art. 1er
  (202, '39532', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Verquigneul à Béthune-Sud, décret 73-818 art. 1er
  (202, '39533', '6212', '6253', '1973-09-23', '1992-03-22'),   -- Verquin à Béthune-Sud, décret 73-818 art. 1er
  (202, '39532', '6212', '6270', '1992-03-22', '1999-01-01'),   -- Verquigneul (associée à Béthune) à l'est de la ligne de 1991 : Béthune-Est (décret 91-216 art. 10 ; la base l'y met dès 2009)
  (202, '39532', '6212', '6270', '1999-01-01', '2008-01-01'),   -- Verquigneul à Béthune-Est, idem
  (202, '39532', '6212', '6270', '2008-01-01', '2009-01-01'),   -- Verquigneul à Béthune-Est, idem
  (204, '21083', '6216', '6254', '1973-09-23', '1985-03-10'),   -- Marck à Calais-Est, décret 73-818 art. 2
  (225, '7111', '8102', '8137', '1973-09-23', '1998-03-15'),   -- Castelnau-de-Lévis : Albi-Nord puis Nord-Ouest
  (225, '20627', '8102', '8137', '1973-09-23', '1998-03-15'),   -- Mailhoc : Albi-Nord puis Nord-Ouest
  (225, '40312', '8102', '8137', '1973-09-23', '1998-03-15'),   -- Villeneuve-sur-Vère : Albi-Nord puis Nord-Ouest
  (225, '22499', '8102', '8137', '1973-09-23', '1998-03-15'),   -- Milhavet : Albi-Nord puis Nord-Ouest
  (225, '19270', '8102', '8137', '1973-09-23', '1985-03-10'),   -- Lescure-d'Albigeois : Albi-Nord (déjà dans 8143 en 1985-1998)
  (225, '15115', '8102', '8137', '1973-09-23', '1985-03-10'),   -- Le Garric : Albi-Nord (déjà dans 8143 en 1985-1998)
  (225, '14675', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Fréjairolles : Albi-Sud
  (225, '28314', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Puygouzon : Albi-Sud
  (225, '35099', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Saliès : Albi-Sud
  (225, '6951', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Carlus : Albi-Sud
  (225, '36060', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Le Séquestre : Albi-Sud
  (225, '21675', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Rouffiac : Albi-Sud
  (225, '21358', '8102', '8138', '1973-09-23', '1998-03-15'),   -- Marssac-sur-Tarn : Albi-Sud
  (228, '23984', '8402', '8423', '1973-09-23', '1985-03-10'),   -- Morières-lès-Avignon : Avignon-Est, décret 73-772
  (229, '9926', '8603', '8632', '1973-09-23', '1982-03-14'),   -- Colombiers : Châtellerault-Sud, décret 73-677
  (229, '24506', '8603', '8632', '1973-09-23', '1982-03-14'),   -- Naintré : Châtellerault-Sud, décret 73-677
  (229, '34558', '8603', '8632', '1973-09-23', '1982-03-14'),   -- Saint-Sauveur : Châtellerault-Sud, décret 73-677
  (229, '36236', '8603', '8632', '1973-09-23', '1982-03-14'),   -- Senillé : Châtellerault-Sud, décret 73-677
  (230, '7638', '8724', '8738', '1973-09-23', '1988-09-25'),   -- Chaillac-sur-Vienne : Saint-Junien-Ouest, décret 73-821
  (230, '30184', '8724', '8738', '1973-09-23', '1988-09-25'),   -- Saillat-sur-Vienne : Saint-Junien-Ouest, décret 73-821
  (231, '8119', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Chantraine : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '8932', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Chaumousey : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '12324', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Darnieulles : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '11952', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Domèvre-sur-Avière : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '11981', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Dommartin-aux-Bois : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '14868', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Fomerey : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '15530', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Girancourt : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '15671', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Golbey : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '14382', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Les Forges : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '28911', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Renauvoid : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '35259', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Sanchey : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (231, '38508', '8812', '8830', '1973-09-23', '1982-03-14'),   -- Uxegney : Épinal-Ouest, décret du 13 juillet 1973 art. 1er
  (260, '36420', '8324', '8340', '1973-09-23', '1998-03-15'),   -- COMPLÉMENT hors entrée : Six-Fours forme son canton dès 73-771 art. 3 (base : La Seyne 8324 jusqu'au 1998-03-15)
  (263, '508', '8007', '8008', '1973-09-23', '1985-03-10'),   -- Allonville au canton II (73-674)
  (263, '27778', '8007', '8008', '1973-09-23', '1985-03-10'),   -- Poulainville au canton II (73-674)
  (263, '6539', '8009', '8042', '1973-09-23', '1985-03-10'),   -- Cagny au canton V (73-674)
  (263, '6687', '8009', '8010', '1973-09-23', '1985-03-10'),   -- Camon au canton IV (73-674)
  (263, '19956', '8009', '8010', '1973-09-23', '1985-03-10'),   -- Longueau au canton IV (73-674)
  (263, '27529', '8010', '8044', '1973-09-23', '1985-03-10');   -- Pont-de-Metz au canton VII (73-674)

-- La ligne visée commence à `du` et finit à `au`. Elle peut aussi finir plus
-- tôt quand la base porte déjà la suite, jusqu'à `au`, dans le canton
-- d'arrivée (19 décembre 2026). Depuis que `cantons/acte_sans_effet.csv` écarte
-- l'acte de l'Aube de 1987, `79` fait remonter 4737 et 4738 jusqu'au
-- 1985-03-10 au lieu du 1988-09-25 : quatre lignes de 4701 et 4719 finissent
-- alors au 1985-03-10, et la chaîne s'arrêtait ici (« 170 ligne(s) trouvées,
-- 174 attendues »). Le reclassement reste le même : la ligne passe au canton
-- d'arrivée, et la suite y est déjà.
CREATE TEMP TABLE t144_unite AS
SELECT u.par, m.membership_id, m.atom_id, m.unit_id AS avant, u.apres, m.valid_from, m.valid_to
FROM   t144_unite_v u
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = u.atom_id AND m.unit_id = u.avant
                   AND m.valid_from = u.du
                   AND (m.valid_to = u.au
                        OR (m.valid_to < u.au
                            AND EXISTS (SELECT 1 FROM membership s
                                         WHERE s.niveau = 'canton' AND s.atom_id = u.atom_id
                                           AND s.unit_id = u.apres
                                           AND s.periode @> daterange(m.valid_to, u.au, '[)'))));

-- ---------------------------------------------------------------------------
-- 2. Ce qui est retiré (toutes les lignes contenues dans la période)
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t144_retire_v (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t144_retire_v VALUES
  (93, '27686', '1304', '1870-01-01', '1904-01-01'),   -- Port-Saint-Louis-du-Rhône avant sa création (ANR dès 1904) ; 1 ligne membership
  (93, '33313', '1303', '1870-01-01', '1925-01-01'),   -- Saint-Martin-de-Crau avant sa création (ANR dès 1925) ; 1 ligne membership
  (137, '33086', '3537', '1968-01-01', '1973-09-23'),   -- atome entier remplacé par les fractions ; 2 lignes (1968-1969, 1969-1973-09-23)
  (139, '40875', '3543', '1968-01-01', '1973-09-23'),   -- Vitré entière en doublon des fractions #3542/#3543 (COG 1968) ; 2 lignes (1968-1969, 1969-1973-09-23)
  (145, '16147#3815', '3815', '1968-01-01', '1973-09-23'),   -- fraction fantôme de Grenoble dans Heyrieux (3815) au COG 1968, en lieu du Nord (3813) ; 2 lignes
  (149, '37107', '4026', '1968-01-01', '1973-09-23'),   -- Tartas entière en doublon des fractions #4026/#4027 (COG 1968) ; 2 lignes
  (159, '481', '4325', '1968-01-01', '1973-09-23'),   -- commune entière à Saugues (COG 1968, ligne « ! ») ; 2 lignes
  (164, '25733', '4524', '1968-01-01', '1973-09-23'),   -- atome entier d'Orléans dans Nord-Ouest, doublon des fractions : 2 lignes (1968-01-01→1969-01-01, 1969-01-01→1973-09-23)
  (165, '6548', '4602', '1968-01-01', '1985-03-10'),   -- atome entier de Cahors dans Nord, doublon des fractions : 2 lignes (1968-01-01→1969-01-01, 1969-01-01→1985-03-10)
  (172, '9424', '4935', '1968-01-01', '1973-09-23'),   -- atome entier de Cholet dans 4935 : 2 lignes (1968-01-01→1969-01-01, 1969-01-01→1973-09-23)
  (176, '33887', '5013', '1972-01-01', '1973-09-23'),   -- atome entier à Ducey alors que Saint-Osvin était à Avranches : 1 ligne
  (176, '22265', '5013', '1973-09-23', '1999-01-01'),   -- Le Mesnil-Ozenne pendant l'association : 2 lignes (1973-09-23→1982-03-14, 1982-03-14→1999-01-01) ; la seconde est reposée depuis 1984 (ligne suivante)
  (194, '6666', '5914', '1968-01-01', '1982-03-14'),   -- Cambrai entière doublant ses fractions 5913/5914 (2 lignes membership : 1968-1969, 1969-1982)
  (209, '24637', '6425', '1968-01-01', '1973-09-23'),   -- Nay entière à Nay-Est (2 lignes membership : 1968-1969, 1969-1973)
  (214, '40608#6953', '6953', '1968-01-01', '1973-09-23'),   -- 2 lignes (1968-1969, 1969-1973) : fraction fantôme du COG 1968 dans 6953 (Gleizé, unité de 2002), seul membre de 6953 sur la période ; c'est le Nord
  (216, '16993#7016', '7016', '1968-01-01', '1973-09-23'),   -- 2 lignes (1968-1969, 1969-1973) : fraction fantôme d'Héricourt dans Mélisey (COG 1968)
  (216, '16993#7011', '7011', '1968-01-01', '1985-03-10'),   -- 3 lignes (1968-1969, 1969-1973, 1973-1985) : fraction seule, Héricourt entière au canton d'Héricourt avant le décret 85-150
  (217, '2040', '7101', '1973-09-23', '1985-03-10'),   -- 1 ligne : Autun entière 1973-1985, remplacée par ses fractions
  (225, '1419', '8102', '1973-09-23', '1998-03-15'),   -- 1 ligne : Arthès, coupée en deux par les poses qui suivent
  (226, '23155#8218', '8218', '1968-01-01', '1973-09-23'),   -- 2 lignes (1968-1969, 1969-1973) : fraction fantôme de Montauban dans Montpezat-de-Quercy (COG 1968) ; c'est l'Ouest
  (234, '9588', '9232', '1968-01-01', '1985-03-10'),   -- 2 lignes (1968-1969, 1969-1985) : Clamart entière au Plessis-Robinson
  (236, '10602', '9216', '1968-01-01', '1985-03-10'),   -- 2 lignes (1968-1969, 1969-1985) : Courbevoie entière à Courbevoie-Nord
  (239, '24555', '9229', '1968-01-01', '1985-03-10'),   -- 2 lignes (1968-1969, 1969-1985) : Nanterre entière à Nanterre-Sud
  (240, '30003', '9218', '1968-01-01', '1985-03-10'),   -- 2 lignes (1968-1969, 1969-1985) : Rueil entière au canton de Garches
  (241, '1823', '9303', '1968-01-01', '1976-03-07'),   -- Aulnay entière à 9303 : 2 lignes membership ([1968-01-01,1969-01-01) et [1969-01-01,1976-03-07)) remplacées par les fractions
  (243, '15963', '9311', '1968-01-01', '1976-03-07');   -- Drancy entière à 9311 : 2 lignes membership ([1968-01-01,1969-01-01) et [1969-01-01,1976-03-07))

CREATE TEMP TABLE t144_retire AS
SELECT r.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to
FROM   t144_retire_v r
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = r.atom_id AND m.unit_id = r.unit_id
                   AND m.periode <@ daterange(r.du, r.au, '[)');

-- ---------------------------------------------------------------------------
-- 3. Les bornes : une appartenance raccourcie (ou rallongée) à ses nouvelles dates
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t144_borne_v (par int, atom_id text, unit_id text, du_avant date, au_avant date, du date, au date);
INSERT INTO t144_borne_v VALUES
  (62, '31635#4219', 'C42-Saint-Étienne-Est', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (62, '31635#4220', 'C42-Saint-Étienne-Est', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (62, '29398', 'C42-Saint-Étienne-Est', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (62, '32430', 'C42-Saint-Étienne-Est', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (62, '31635#4221', 'C42-Saint-Étienne-Ouest', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (62, '31635#4222', 'C42-Saint-Étienne-Ouest', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- fin des deux anciens cantons au 9 mai 1860 (chronologie p. 801)
  (152, '11673', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '11732', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '18996', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '23649#0320', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '24690', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '30430', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '34923', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '39461', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '7770', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '11945', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '18177', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '18434', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '19539', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '23649#0321', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '27974', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '28499', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (152, '39103', 'C03-Montluçon', '1815-01-01', '1863-01-01', '1815-01-01', '1858-03-17'),   -- loi du 17 mars 1858 : fin du canton unique pour la ville et les quinze communes de la loi
  (137, '33086', '3537', '1955-01-01', '1968-01-01', '1955-01-01', '1967-10-26'),   -- Saint-Malo entière jusqu au décret du 26 octobre 1967
  (156, '19200', '4216', '1955-01-01', '1985-03-10', '1955-01-01', '1973-09-23'),   -- Lentigny : Roanne jusqu au décret 73-662
  (156, '29220', '4216', '1955-01-01', '1985-03-10', '1955-01-01', '1973-09-23'),   -- Riorges : Roanne jusqu au décret 73-662
  (172, '9424', '4912', '1955-01-01', '1968-01-01', '1955-01-01', '1961-08-10'),   -- Cholet entière jusqu'au décret du 10 août 1961 (même règle que Brive dans 124 : date du décret, comme la ligne 49099-1961-OE)
  (172, '35839', '4912', '1955-01-01', '1968-01-01', '1955-01-01', '1961-08-10'),   -- La Séguinière quitte Cholet(-Est) au décret de 1961
  (172, '30923', '4912', '1955-01-01', '1968-01-01', '1955-01-01', '1961-08-10'),   -- Saint-Christophe-du-Bois quitte Cholet(-Est) au décret de 1961
  (173, '5135', '5015', '1969-01-01', '1973-09-23', '1969-01-01', '1973-01-01'),   -- Jullouville entière jusqu'à la fusion-association du 1973-01-01 (insee_mvt), début de la ligne 50066-1973-anciennes
  (173, '33719', '5042', '1969-01-01', '1973-09-23', '1969-01-01', '1973-01-01'),   -- Saint-Michel-des-Loups, associée au 1973-01-01 : son territoire est dans 5135#5042 (non écrit dans l'entrée, conséquence directe ; ANR de 33719 finie au 1972-01-01)
  (176, '22265', '5013', '1969-01-01', '1973-09-23', '1969-01-01', '1973-01-01'),   -- Le Mesnil-Ozenne : fin de l'appartenance propre à l'association
  (177, '39643', '5020', '1969-01-01', '1973-09-23', '1969-01-01', '1973-01-01'),   -- Vesly entière jusqu'à la fusion-association du 1973-01-01
  (177, '15405', '5016', '1969-01-01', '1973-09-23', '1969-01-01', '1973-01-01'),   -- Gerville-la-Forêt : fin de l'appartenance propre au 1973-01-01
  (207, '17449#6423', '6423', '1999-01-01', '2002-01-01', '1999-01-01', '2001-03-11'),   -- fin de la fraction Sendets à la défusion (insee_mvt 2001-03-11), comme les atomes Ousse et Sendets
  (207, '17449#6431', '6431', '1999-01-01', '2002-01-01', '1999-01-01', '2001-03-11'),   -- fin de la fraction Pau à la défusion
  (215, '125', '7031', '1985-03-10', '1999-01-01', '1985-03-10', '1993-01-01'),   -- Adelans entière à Lure-Nord jusqu'à la bascule ANR / fin de Bithaine (4357 dans 7023 jusqu'au 1993-01-01)
  (215, '125#7023', '7023', '1985-03-10', '1999-01-01', '1993-01-01', '1999-01-01'),   -- fraction Bithaine (Saulx) à partir du 1993-01-01, date de 70004-1993-bithaine et de la fin de 4357 (fusion COG 1994-01-01)
  (215, '125#7031', '7031', '1985-03-10', '1999-01-01', '1993-01-01', '1999-01-01'),   -- fraction Adelans (Lure-Nord) à partir du 1993-01-01
  (265, '7003', '5727', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Carling quitte 5727 au 1985-03-10 (84-1235 art. 3)
  (265, '17222', '5741', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Hombourg-Haut quitte 5741 au 1985-03-10 (84-1235 art. 3)
  (265, '17243', '5727', '1941-01-01', '1992-03-22', '1941-01-01', '1985-03-10'),   -- COMPLÉMENT hors entrée : L'Hôpital quitte 5727 au 1985-03-10 (84-1235 art. 3)
  (265, '7812', '5727', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Lachambre quitte 5727 au 1985-03-10 (84-1235 art. 3)
  (265, '20489', '5727', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Macheren quitte 5727 au 1985-03-10 (84-1235 art. 3)
  (266, '41461', '5740', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Alsting quitte 5740 au 1985-03-10 (84-1235 art. 2)
  (266, '13308', '5740', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Etzling quitte 5740 au 1985-03-10 (84-1235 art. 2)
  (266, '16960', '5740', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Kerbach quitte 5740 au 1985-03-10 (84-1235 art. 2)
  (266, '36802', '5740', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Spicheren quitte 5740 au 1985-03-10 (84-1235 art. 2)
  (266, '29709', '5712', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Petite-Rosselle quitte 5712 au 1985-03-10 (84-1235 art. 2)
  (266, '35763', '5712', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10'),   -- COMPLÉMENT hors entrée : Schoeneck quitte 5712 au 1985-03-10 (84-1235 art. 2)
  (266, '36835', '5712', '1973-09-23', '1992-03-22', '1973-09-23', '1985-03-10');   -- COMPLÉMENT hors entrée : Stiring-Wendel quitte 5712 au 1985-03-10 (84-1235 art. 2)

CREATE TEMP TABLE t144_borne AS
SELECT b.par, m.membership_id, m.atom_id, m.unit_id, m.valid_from, m.valid_to, b.du, b.au
FROM   t144_borne_v b
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = b.atom_id AND m.unit_id = b.unit_id
                   AND m.valid_from = b.du_avant AND m.valid_to = b.au_avant;

-- Les bornes que la base porte déjà : la ligne a déjà les bornes voulues
-- (19 décembre 2026). Douze lignes de Moselle (entrées 265 et 266), bornées au
-- 1985-03-10 par 84-1235, le sont déjà quand `79` fait remonter jusqu'à cette
-- date le canton de 1999 (l'acte de 1987 écarté par `acte_sans_effet.csv`).
DROP TABLE IF EXISTS t144_borne_deja;
CREATE TEMP TABLE t144_borne_deja AS
SELECT b.* FROM t144_borne_v b
 WHERE (b.du, b.au) IS DISTINCT FROM (b.du_avant, b.au_avant)
   AND EXISTS (SELECT 1 FROM membership m WHERE m.niveau = 'canton' AND m.atom_id = b.atom_id
                  AND m.unit_id = b.unit_id AND m.valid_from = b.du AND m.valid_to = b.au)
   AND NOT EXISTS (SELECT 1 FROM t144_borne t WHERE t.atom_id = b.atom_id AND t.unit_id = b.unit_id
                      AND t.valid_from = b.du_avant);

-- ---------------------------------------------------------------------------
-- 4. Ce qui est posé
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t144_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t144_pose VALUES
  (5, '19690#1449', '1449', '1992-03-22', '1998-03-15'),   -- Lisieux-III, décret 91-210 du 27 février 1991 (sûr quelle que soit la réponse sur 85-144) ; 1985-1992 laissé à l'arbitrage
  (7, '8443#0805', '0805', '1973-09-23', '1982-03-14'),   -- Charleville-Centre, décret 73-715 ; AUCUNE ligne 1973-1982
  (7, '8443#0815', '0815', '1973-09-23', '1982-03-14'),   -- Mézières-Centre-Ouest, décret 73-715 ; AUCUNE ligne 1973-1982
  (7, '8443#0832', '0832', '1973-09-23', '1982-03-14'),   -- Charleville-La Houillère, décret 73-715 ; AUCUNE ligne 1973-1982
  (7, '8443#0833', '0833', '1973-09-23', '1982-03-14'),   -- Mézières-Est, décret 73-715 ; AUCUNE ligne 1973-1982
  (7, '10185', '0833', '1973-09-23', '1982-03-14'),   -- La Grandville : Mézières-Est, décret 73-715 (sans canton en base)
  (38, '37084#6528', '6528', '1973-09-23', '1982-03-14'),   -- Tarbes-I, décret 73-729 ; lignes 65440-3 à -5 et ancres datées dès 1973
  (38, '37084#6529', '6529', '1973-09-23', '1982-03-14'),   -- Tarbes-II, décret 73-729 ; lignes 65440-3 à -5 et ancres datées dès 1973
  (38, '37084#6530', '6530', '1973-09-23', '1982-03-14'),   -- Tarbes-III, décret 73-729 ; lignes 65440-3 à -5 et ancres datées dès 1973
  (38, '37084#6531', '6531', '1973-09-23', '1982-03-14'),   -- Tarbes-IV, décret 73-729 ; lignes 65440-3 à -5 et ancres datées dès 1973
  (38, '37084#6532', '6532', '1973-09-23', '1982-03-14'),   -- Tarbes-V, décret 73-729 ; lignes 65440-3 à -5 et ancres datées dès 1973
  (70, '347#3041', '3041', '1973-09-23', '1992-03-22'),   -- Alès-Sud-Est, décret 73-721 ; lignes 30007-2/-3, ancre datée
  (70, '27041', '3041', '1973-09-23', '1992-03-22'),   -- Les Plans : Alès-Sud-Est, décret 73-721 (sans canton en base de 1955 à 1992)
  (63, '37911#3725', '3725', '1958-04-20', '1968-01-01'),   -- Tours-Ouest, décret du 4 août 1956 ; 1958-04-20 = date de ses communes rurales en base ; AUCUNE ligne 1956-1968
  (63, '37911#3726', '3726', '1958-04-20', '1968-01-01'),   -- Tours-Est, décret du 4 août 1956 ; idem
  (144, '37911#3727', '3727', '1973-09-23', '1985-03-10'),   -- Tours-Val-du-Cher-VI, décret 73-724 ; lignes 37261-1973-*, ancres datées
  (144, '37911#3733', '3733', '1982-03-14', '1985-03-10'),   -- Tours-Nord-Ouest, décret 82-58 ; lignes 37261-1982-*, ancres datées
  (69, '8537#2825', '2825', '1973-09-23', '1998-03-15'),   -- Chartres-Sud-Est, décret 73-719
  (69, '8537#2826', '2826', '1973-09-23', '1998-03-15'),   -- Chartres-Sud-Ouest, décret 73-719
  (69, '8537#2830', '2830', '1982-03-14', '1998-03-15'),   -- Mainvilliers, décret 82-27 ; 1973-1982 (Chartres-Nord-Ouest) non fait
  (58, '12140#4420', '4420', '1973-09-23', '1985-03-10'),   -- Nantes-I, décret 73-725 ; sur l'atome 12140 comme ses sœurs et ses ancres datées
  (58, '12140#4448', '4448', '1973-09-23', '1985-03-10'),   -- Nantes-VIII, décret 73-725 ; sur l'atome 12140 comme ses sœurs et ses ancres datées
  (58, '12140#4449', '4449', '1973-09-23', '1985-03-10'),   -- Nantes-IX, décret 73-725 ; sur l'atome 12140 comme ses sœurs et ses ancres datées
  (58, '12140#4450', '4450', '1973-09-23', '1985-03-10'),   -- Nantes-X, décret 73-725 ; sur l'atome 12140 comme ses sœurs et ses ancres datées
  (61, '28294#4331', '4331', '1973-09-23', '1985-03-10'),   -- Le Puy-Est, décret du 2 août 1973 ; lignes 43157-1973-*, ancres datées
  (61, '28294#4332', '4332', '1973-09-23', '1985-03-10'),   -- Le Puy-Ouest, décret du 2 août 1973 ; lignes 43157-1973-*, ancres datées
  (61, '28294#4333', '4333', '1973-09-23', '1985-03-10'),   -- Le Puy-Sud-Ouest, décret du 2 août 1973 ; lignes 43157-1973-*, ancres datées
  (62, '31635#4219', '4219', '1860-05-09', '1863-01-01'),   -- canton 4219 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (62, '31635#4220', '4220', '1860-05-09', '1863-01-01'),   -- canton 4220 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (62, '29398', '4220', '1860-05-09', '1863-01-01'),   -- canton 4220 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (62, '32430', '4219', '1860-05-09', '1863-01-01'),   -- canton 4219 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (62, '31635#4221', '4221', '1860-05-09', '1863-01-01'),   -- canton 4221 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (62, '31635#4222', '4222', '1860-05-09', '1863-01-01'),   -- canton 4222 dès le 9 mai 1860 ; touche sa ligne du 1863-01-01
  (158, '31635#4235', '4235', '1973-09-23', '1985-03-10'),   -- Saint-Étienne-Sud-Est-I, décret 73-662 ; lignes 42218-1973-*, ancres datées
  (158, '31635#4236', '4236', '1973-09-23', '1985-03-10'),   -- Saint-Étienne-Sud-Est-II, décret 73-662 ; lignes 42218-1973-*, ancres datées
  (158, '31635#4237', '4237', '1973-09-23', '1985-03-10'),   -- Saint-Étienne-Sud-Est-III, décret 73-662 ; lignes 42218-1973-*, ancres datées
  (158, '31635#4238', '4238', '1973-09-23', '1985-03-10'),   -- Saint-Étienne-Sud-Ouest-I, décret 73-662 ; lignes 42218-1973-*, ancres datées
  (158, '31635#4239', '4239', '1973-09-23', '1985-03-10'),   -- Saint-Étienne-Sud-Ouest-II, décret 73-662 ; lignes 42218-1973-*, ancres datées
  (158, '40057', '4221', '1973-09-23', '1985-03-10'),   -- Villars : Nord-Ouest-I, décret 73-662 (sans canton en base de 1941 à 1985)
  (65, '4149#3438', '3438', '1973-09-23', '1992-03-22'),   -- Béziers-III, décret 73-722 ; lignes 34032-1973-*/-1985-*, ancres datées
  (65, '4149#3439', '3439', '1973-09-23', '1992-03-22'),   -- Béziers-IV, décret 73-722 ; idem
  (65, '19296', '3438', '1985-03-10', '1992-03-22'),   -- Lespignan : de IV à III, décret 85-146, art. 2
  (66, '23741#3440', '3440', '1973-09-23', '1992-03-22'),   -- Montpellier-IV, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3441', '3441', '1973-09-23', '1992-03-22'),   -- Montpellier-V, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3442', '3442', '1973-09-23', '1992-03-22'),   -- Montpellier-VI, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3443', '3443', '1973-09-23', '1992-03-22'),   -- Montpellier-VII, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3444', '3444', '1973-09-23', '1992-03-22'),   -- Montpellier-VIII, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3445', '3445', '1973-09-23', '1992-03-22'),   -- Montpellier-IX, décret 73-722 ; lignes 34172-1973-*/-1985-*, ancres datées
  (66, '23741#3446', '3446', '1985-03-10', '1992-03-22'),   -- Montpellier-X, décret 85-146, art. 4
  (74, '29927#1725', '1725', '1973-09-23', '1985-03-10'),   -- Royan-Est, décret du 13 juillet 1973 (JO 17 juillet, jorf_txt l. 1285-1301) ; ligne 17306-1 à avancer au 1973-09-23
  (74, '29927#1743', '1743', '1973-09-23', '1985-03-10'),   -- Royan-Ouest, idem ; ses six communes y sont déjà depuis 1973
  (76, '25041#3042', '3042', '1973-09-23', '1992-03-22'),   -- Nîmes-IV, décret 73-721 ; lignes 30189-5 à -14, ancres datées
  (76, '25041#3043', '3043', '1973-09-23', '1992-03-22'),   -- Nîmes-V, décret 73-721 ; idem
  (76, '25041#3044', '3044', '1982-03-14', '1992-03-22'),   -- Nîmes-VI, décret 82-57 ; idem
  (76, '25041#3045', '3045', '1982-03-14', '1992-03-22'),   -- La Vistrenque (part de Nîmes au sud du CD 135), décret 82-57 ; idem
  (76, 'N30356', '3019', '1973-09-23', '1982-03-14'),   -- Rodilhan : Nîmes-III, décret 73-721 (sans canton en base)
  (152, '11673', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '11732', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '18996', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '23649#0320', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '24690', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '30430', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '34923', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '39461', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '7770', '0320', '1858-03-17', '1863-01-01'),   -- Montluçon-Est dès la loi du 17 mars 1858
  (152, '11945', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '18177', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '18434', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '19539', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '23649#0321', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '27974', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '28499', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (152, '39103', '0321', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest dès la loi du 17 mars 1858
  (127, '12219#2813', '2813', '1982-03-14', '1998-03-15'),   -- Dreux, décret 82-27 (Est/Ouest/Sud) ; touche #2813 1998-03-15
  (127, '12219#2827', '2827', '1982-03-14', '1998-03-15'),   -- Dreux, décret 82-27 (Est/Ouest/Sud) ; touche #2827 1998-03-15
  (127, '12219#2828', '2828', '1982-03-14', '1998-03-15'),   -- Dreux, décret 82-27 (Est/Ouest/Sud) ; touche #2828 1998-03-15
  (130, '28471', '2935', '1955-01-01', '1973-09-23'),   -- Quimper entière jusqu au décret 73-720 ; touche 2935 fin 1955-01-01
  (130, '28471#2935', '2935', '1973-09-23', '1985-03-10'),   -- Quimper-I (73-720) ; code de mouvements_cantonaux (annexe VII)
  (130, '28471#2948', '2948', '1973-09-23', '1985-03-10'),   -- Quimper-II (73-720) ; code de mouvements_cantonaux (annexe VII)
  (130, '28471#2935', '2935', '1985-03-10', '1992-03-22'),   -- Quimper, décret 85-74 ; touche #2935 1992-03-22
  (130, '28471#2948', '2948', '1985-03-10', '1992-03-22'),   -- Quimper, décret 85-74 ; touche #2948 1992-03-22
  (130, '28471#2952', '2952', '1985-03-10', '1992-03-22'),   -- Quimper, décret 85-74 ; touche #2952 1992-03-22
  (131, '5761#2903', '2903', '1973-09-23', '1992-03-22'),   -- Brest-I (73-720 puis 85-74, même code) ; touche #2903 1992-03-22 ; IV, VI, VII, VIII sans unité
  (131, '5761#2904', '2904', '1973-09-23', '1992-03-22'),   -- Brest-II (73-720 puis 85-74, même code) ; touche #2904 1992-03-22 ; IV, VI, VII, VIII sans unité
  (131, '5761#2905', '2905', '1973-09-23', '1992-03-22'),   -- Brest-III (73-720 puis 85-74, même code) ; touche #2905 1992-03-22 ; IV, VI, VII, VIII sans unité
  (131, '5761#2945', '2945', '1973-09-23', '1992-03-22'),   -- Brest-V (73-720 puis 85-74, même code) ; touche #2945 1992-03-22 ; IV, VI, VII, VIII sans unité
  (131, '27256', '2903', '1973-09-23', '1992-03-22'),   -- Plouzané à Brest-I (73-720, inchangé en 1985) ; touche 2903 1992-03-22
  (131, '16427', '2903', '1973-09-23', '1985-03-10'),   -- Guilers à Brest-I (73-720) ; touche 2904 fin 1973-09-23 ; 1985-1992 (Brest-VII) sans unité
  (132, '2849#2003', '2003', '1941-01-01', '1973-09-23'),   -- Bastia, même régime que 1815-1941 (ligne 2B033-1815-TV-TN, HYPOTHESE) ; touche #2003 fin 1941-01-01
  (132, '2849#2004', '2004', '1941-01-01', '1973-09-23'),   -- Bastia, même régime que 1815-1941 (ligne 2B033-1815-TV-TN, HYPOTHESE) ; touche #2004 fin 1941-01-01
  (133, '26588', '3335', '1973-09-23', '1982-03-14'),   -- Pessac seule (73-657 art. 5) ; touche 3335 fin 1973-09-23 et #3335 1982-03-14
  (134, '22085', '3351', '1973-09-23', '1982-03-14'),   -- Mérignac entière : 73-657 ne touche pas son canton (Mérignac citée seulement comme limite de Bordeaux-IV et VIII) ; touche 3351 fin 1973-09-23
  (135, '1709#3230', '3230', '1973-09-23', '1985-03-10'),   -- Auch, décret 73-765 ; #3202 et #3203 déjà posées ; touche #3230 1985-03-10
  (135, '1709#3231', '3231', '1973-09-23', '1985-03-10'),   -- Auch, décret 73-765 ; #3202 et #3203 déjà posées ; touche #3231 1985-03-10
  (136, '7580#3436', '3436', '1973-09-23', '1992-03-22'),   -- Sète-I/II, 73-722 puis 85-146 ; touche 7580 fin 1973-09-23 et #3436 1992-03-22
  (136, '7580#3437', '3437', '1973-09-23', '1992-03-22'),   -- Sète-I/II, 73-722 puis 85-146 ; touche 7580 fin 1973-09-23 et #3437 1992-03-22
  (137, '33086#3537', '3537', '1967-10-26', '1992-03-22'),   -- Saint-Malo-Nord/Sud (décret 26/10/1967) ; touche #3537 1992-03-22
  (137, '33086#3539', '3539', '1967-10-26', '1992-03-22'),   -- Saint-Malo-Nord/Sud (décret 26/10/1967) ; touche #3539 1992-03-22
  (140, '627', '3613', '1941-01-01', '1954-01-01'),   -- Ambrault, trou ; touche 3613 1954-01-01
  (140, '4772', '3613', '1941-01-01', '1954-01-01'),   -- Bommiers, trou ; touche 3613 1954-01-01
  (140, '28167', '3613', '1941-01-01', '1954-01-01'),   -- Pruniers, trou ; touche 3613 1954-01-01
  (140, '30500', '3613', '1941-01-01', '1954-01-01'),   -- Saint-Aubin, trou ; touche 3613 1954-01-01
  (140, '7923', '3612', '1941-01-01', '1954-01-01'),   -- La Champenoise, trou ; touche 3612 1954-01-01
  (140, '19752', '3612', '1941-01-01', '1954-01-01'),   -- Lizeray, trou ; touche 3612 1954-01-01
  (140, '26301', '3612', '1941-01-01', '1954-01-01'),   -- Paudy, trou ; touche 3612 1954-01-01
  (140, '30459', '3612', '1941-01-01', '1954-01-01'),   -- Saint-Aoustrille, trou ; touche 3612 1954-01-01
  (140, '31449', '3612', '1941-01-01', '1954-01-01'),   -- Sainte-Lizaigne, trou ; touche 3612 1954-01-01
  (140, '34886', '3612', '1941-01-01', '1954-01-01'),   -- Saint-Valentin, trou ; touche 3612 1954-01-01
  (140, '9438', '3613', '1941-01-01', '1968-01-01'),   -- Chouday, trou ; touche 3613 1968-01-01
  (140, '10092', '3613', '1941-01-01', '1968-01-01'),   -- Condé, trou ; touche 3613 1968-01-01
  (140, '22364', '3613', '1941-01-01', '1968-01-01'),   -- Meunet-Planches, trou ; touche 3613 1968-01-01
  (140, '35838', '3613', '1941-01-01', '1968-01-01'),   -- Ségry, trou ; touche 3613 1968-01-01
  (140, '41039', '3613', '1941-01-01', '1968-01-01'),   -- Vouillon, trou ; touche 3613 1968-01-01
  (140, '11866', '3612', '1941-01-01', '1968-01-01'),   -- Diou, trou ; touche 3612 1968-01-01
  (140, '29005', '3612', '1941-01-01', '1968-01-01'),   -- Reuilly, trou ; touche 3612 1968-01-01
  (140, '6007', '3613', '1941-01-01', '1985-03-10'),   -- Brives, trou ; touche 3613 1985-03-10
  (140, '37494', '3613', '1941-01-01', '1985-03-10'),   -- Thizay, trou ; touche 3613 1985-03-10
  (141, '8710#3607', '3607', '1973-09-23', '1985-03-10'),   -- Châteauroux, décret 73-658 ; touche 8710 fin 1973-09-23 et #3607 1985-03-10
  (141, '8710#3624', '3624', '1973-09-23', '1985-03-10'),   -- Châteauroux, décret 73-658 ; touche 8710 fin 1973-09-23 et #3624 1985-03-10
  (141, '8710#3625', '3625', '1973-09-23', '1985-03-10'),   -- Châteauroux, décret 73-658 ; touche 8710 fin 1973-09-23 et #3625 1985-03-10
  (141, '8710#3626', '3626', '1973-09-23', '1985-03-10'),   -- Châteauroux, décret 73-658 ; touche 8710 fin 1973-09-23 et #3626 1985-03-10
  (142, '17916', '3731', '1976-03-07', '1982-03-14'),   -- Joué entière au canton de Joué (3731), même composition que 1973-1976 ; touche 3731 fin 1976-03-07 ; 1982-1985 sans unité
  (143, '12421#3847', '3847', '1985-03-10', '1998-03-15'),   -- Échirolles, décret 85-92 art. 2 ; touche #3847 1998-03-15
  (143, '12421#3854', '3854', '1985-03-10', '1998-03-15'),   -- Échirolles, décret 85-92 art. 2 ; touche #3854 1998-03-15
  (145, '16147#3813', '3813', '1941-01-01', '1973-09-23'),   -- Grenoble-Nord ; touche #3813 fin 1941-01-01
  (145, '16147#3813', '3813', '1973-09-23', '1998-03-15'),   -- Grenoble 73-766 (codes annexe VII / mouvements_cantonaux) ; touche #3813 1998-03-15
  (145, '16147#3848', '3848', '1973-09-23', '1998-03-15'),   -- Grenoble 73-766 (codes annexe VII / mouvements_cantonaux) ; touche #3848 1998-03-15
  (145, '16147#3849', '3849', '1973-09-23', '1998-03-15'),   -- Grenoble 73-766 (codes annexe VII / mouvements_cantonaux) ; touche #3849 1998-03-15
  (145, '16147#3857', '3857', '1985-03-10', '1998-03-15'),   -- Grenoble-VI, décret 85-92 art. 3 ; touche #3857 1998-03-15
  (146, '21449#3852', '3852', '1985-03-10', '1998-03-15'),   -- Saint-Martin-d Hères Nord/Sud, décret 85-92 art. 2 ; touche 21449 fin 1985-03-10 et #3852 1998-03-15
  (146, '21449#3859', '3859', '1985-03-10', '1998-03-15'),   -- Saint-Martin-d Hères Nord/Sud, décret 85-92 art. 2 ; touche 21449 fin 1985-03-10 et #3859 1998-03-15
  (147, 'N38567#3809', '3809', '1989-02-15', '1998-03-15'),   -- Chamrousse, création 1989-02-15 (insee_mvt) ; touche #3809 1998-03-15
  (147, 'N38567#3844', '3844', '1989-02-15', '1998-03-15'),   -- Chamrousse, création 1989-02-15 (insee_mvt) ; touche #3844 1998-03-15
  (150, '19609#8711', '8711', '1941-01-01', '1973-09-23'),   -- quatre cantons de 1901 maintenus jusqu au décret 73-821 ; touche #8711 fin 1941-01-01
  (150, '19609#8712', '8712', '1941-01-01', '1973-09-23'),   -- quatre cantons de 1901 maintenus jusqu au décret 73-821 ; touche #8712 fin 1941-01-01
  (150, '19609#8713', '8713', '1941-01-01', '1973-09-23'),   -- quatre cantons de 1901 maintenus jusqu au décret 73-821 ; touche #8713 fin 1941-01-01
  (150, '19609#8714', '8714', '1941-01-01', '1973-09-23'),   -- quatre cantons de 1901 maintenus jusqu au décret 73-821 ; touche #8714 fin 1941-01-01
  (150, '19609#8711', '8711', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8711 1988-09-25
  (150, '19609#8712', '8712', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8712 1988-09-25
  (150, '19609#8713', '8713', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8713 1988-09-25
  (150, '19609#8714', '8714', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8714 1988-09-25
  (150, '19609#8730', '8730', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8730 1988-09-25
  (150, '19609#8731', '8731', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8731 1988-09-25
  (150, '19609#8732', '8732', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8732 1988-09-25
  (150, '19609#8733', '8733', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8733 1988-09-25
  (150, '19609#8734', '8734', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8734 1988-09-25
  (150, '19609#8735', '8735', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8735 1988-09-25
  (150, '19609#8736', '8736', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8736 1988-09-25
  (150, '19609#8737', '8737', '1973-09-23', '1988-09-25'),   -- Limoges, décret 73-821 ; touche #8737 1988-09-25
  (150, '19609#8739', '8739', '1982-03-14', '1988-09-25'),   -- Limoges, décret 82-86 ; touche #8739 1988-09-25
  (150, '19609#8740', '8740', '1982-03-14', '1988-09-25'),   -- Limoges, décret 82-86 ; touche #8740 1988-09-25
  (150, '19609#8741', '8741', '1985-03-10', '1988-09-25'),   -- Limoges, décret 84-1239 ; touche #8741 1988-09-25
  (150, '19609#8742', '8742', '1985-03-10', '1988-09-25'),   -- Limoges, décret 84-1239 ; touche #8742 1988-09-25
  (154, '29551', '4117', '1973-09-23', '1985-03-10'),   -- ville entière jusqu au décret 84-1228 ; touche 4117 fin 1973-09-23
  (154, '29551#4117', '4117', '1985-03-10', '1992-03-22'),   -- Romorantin Nord/Sud, décret 84-1228 art. 2 ; touche #4117 1992-03-22
  (154, '29551#4129', '4129', '1985-03-10', '1992-03-22'),   -- Romorantin Nord/Sud, décret 84-1228 art. 2 ; touche #4129 1992-03-22
  (155, '39274', '4124', '1973-09-23', '1982-03-14'),   -- ville entière jusqu au décret 82-60 ; touche 4124 fin 1973-09-23
  (155, '39274#4124', '4124', '1982-03-14', '1992-03-22'),   -- Vendôme I/II, décret 82-60 art. 2 ; touche #4124 1992-03-22
  (155, '39274#4128', '4128', '1982-03-14', '1992-03-22'),   -- Vendôme I/II, décret 82-60 art. 2 ; touche #4128 1992-03-22
  (156, '29290#4216', '4216', '1973-09-23', '1985-03-10'),   -- Roanne Nord/Sud, décret 73-662 art. 4 ; touche 29290 fin 1973-09-23 et #4216 1985-03-10
  (156, '29290#4234', '4234', '1973-09-23', '1985-03-10'),   -- Roanne Nord/Sud, décret 73-662 art. 4 ; touche 29290 fin 1973-09-23 et #4234 1985-03-10
  (156, '19200', '4234', '1973-09-23', '1985-03-10'),   -- Lentigny à Roanne-Sud (73-662 art. 4) ; touche sa borne et 4234 1985-03-10
  (156, '29220', '4234', '1973-09-23', '1985-03-10'),   -- Riorges à Roanne-Sud (73-662 art. 4) ; touche sa borne et 4234 1985-03-10
  (157, '30852', '4218', '1973-09-23', '1985-03-10'),   -- ville entière (73-662 art. 2) ; touche 4218 fin 1973-09-23
  (159, '481', '4306', '1941-01-01', '1965-01-01'),   -- Alleyras à Cayres jusqu à la réunion de Vabres ; touche 481 fin 1941-01-01
  (159, '481#4306', '4306', '1965-01-01', '1985-03-10'),   -- Alleyras ancienne (#4306) / ancienne Vabres (#4325), limites cantonales inchangées en 1966 ; date = fin ANR de Vabres et de la ligne 43005-1965-vabres ; touche #4306 1985-03-10
  (159, '481#4325', '4325', '1965-01-01', '1985-03-10'),   -- Alleyras ancienne (#4306) / ancienne Vabres (#4325), limites cantonales inchangées en 1966 ; date = fin ANR de Vabres et de la ligne 43005-1965-vabres ; touche #4325 1985-03-10
  (160, '5984', '4305', '1973-09-23', '1985-03-10'),   -- ville entière jusqu au décret 84-1230 ; touche 4305 fin 1973-09-23
  (161, '28966', '4404', '1955-01-01', '1973-09-23'),   -- Rezé entière à Bouaye ; chronologie_cantonale : rien pour Bouaye/Rezé entre 1955 et la création de Rezé (1973-07-23)
  (161, '28966#4404', '4404', '1973-09-23', '1985-03-10'),   -- part de Rezé au sud-est de la RN 23 bis, décret 73-725 art. 4 ; touche 1985-03-10
  (161, '28966#4451', '4451', '1973-09-23', '1985-03-10'),   -- part de Rezé au nord-ouest de la RN 23 bis, décret 73-725 art. 3 ; touche 1985-03-10
  (162, '32239', '4452', '1973-09-23', '1982-03-14'),   -- Saint-Herblain entière au canton de Saint-Herblain (73-725 art. 2) ; code 4452 déduit : canton de 1973 dont l'Est garde le code en 1982 (4454 Orvault, 4455, 4456 naissent en 1982)
  (162, '32239#4452', '4452', '1982-03-14', '1985-03-10'),   -- Saint-Herblain-Est, décret 82-59 art. 1 ; touche 1985-03-10
  (162, '32239#4455', '4455', '1982-03-14', '1985-03-10'),   -- Saint-Herblain-Ouest-Indre, décret 82-59 art. 1 ; touche 1985-03-10
  (163, '33769#4439', '4439', '1973-09-23', '1985-03-10'),   -- Saint-Nazaire-Est, décret 73-725 art. 5 ; touche 1985-03-10
  (163, '33769#4453', '4453', '1973-09-23', '1985-03-10'),   -- Saint-Nazaire-Ouest (1973) puis Ouest-Pornichet (1982) ; touche 1985-03-10
  (163, '33769#4456', '4456', '1982-03-14', '1985-03-10'),   -- Saint-Nazaire-Centre, décret 82-59 art. 3 ; touche 1985-03-10
  (164, '25733#4523', '4523', '1941-01-01', '1973-09-23'),   -- Orléans-Nord-Est ; touche 1941-01-01
  (164, '25733#4524', '4524', '1941-01-01', '1973-09-23'),   -- Orléans-Nord-Ouest ; touche 1941-01-01 ; libre une fois l'atome entier retiré
  (164, '25733#4525', '4525', '1941-01-01', '1973-09-23'),   -- Orléans-Sud ; touche 1941-01-01 (contour : La Source incluse avant 1959, non traité)
  (164, '25733#4523', '4523', '1973-09-23', '1982-03-14'),   -- Orléans-Saint-Marc (IV) sous 4523, règle du 13 octobre 2026 telle que l'entrée l'applique ; touche 1982-03-14
  (164, '25733#4524', '4524', '1973-09-23', '1982-03-14'),   -- Orléans-Bannier (III) sous 4524, idem ; touche 1982-03-14
  (164, '25733#4525', '4525', '1973-09-23', '1982-03-14'),   -- Orléans-Saint-Marceau-La Source (V) sous 4525 ; touche 1982-03-14
  (167, '148#4736', '4736', '1973-09-23', '1988-09-25'),   -- Agen-Nord, décret 73-663 ; touche 1988-09-25
  (167, '148#4737', '4737', '1973-09-23', '1988-09-25'),   -- Agen-Ouest, décret 73-663 ; touche 1988-09-25
  (167, '148#4740', '4740', '1985-03-10', '1988-09-25'),   -- Agen-Sud-Est, décret 84-1232 ; touche 1988-09-25
  (168, '21271#4719', '4719', '1973-09-23', '1988-09-25'),   -- Marmande-Est, décret 73-663 ; touche 1988-09-25
  (168, '21271#4738', '4738', '1973-09-23', '1988-09-25'),   -- Marmande-Ouest, décret 73-663 ; touche 1988-09-25
  (169, '40317#4734', '4734', '1973-09-23', '1988-09-25'),   -- Villeneuve-sur-Lot-Nord, décret 73-663 ; touche 1988-09-25
  (169, '40317#4739', '4739', '1973-09-23', '1988-09-25'),   -- Villeneuve-sur-Lot-Sud, décret 73-663 ; touche 1988-09-25
  (171, '804#4936', '4936', '1973-09-23', '1985-03-10'),   -- Angers-IV, décrets 73-727 / 75-955 ; touche 1985-03-10
  (171, '804#4937', '4937', '1973-09-23', '1985-03-10'),   -- Angers-V, idem ; touche 1985-03-10
  (171, '804#4938', '4938', '1973-09-23', '1985-03-10'),   -- Angers-VI, idem ; touche 1985-03-10
  (171, '804#4939', '4939', '1973-09-23', '1985-03-10'),   -- Angers-VII, idem ; touche 1985-03-10
  (171, '804#4941', '4941', '1982-03-14', '1985-03-10'),   -- Angers-VIII, décret 82-61 ; touche 1985-03-10
  (171, '27123', '4902', '1973-09-23', '1985-03-10'),   -- Le Plessis-Grammoire à Angers-II (73-727, 75-955) ; comble le trou entre 4901 et 4902
  (171, '30636', '4902', '1973-09-23', '1985-03-10'),   -- Saint-Barthélemy-d'Anjou à Angers-II (73-727, 75-955) ; comble le trou
  (171, '3142', '4938', '1973-09-23', '1985-03-10'),   -- Beaucouzé à Angers-VI (73-727, 75-955) ; comble le trou
  (171, '5052', '4938', '1973-09-23', '1985-03-10'),   -- Bouchemaine à Angers-VI (73-727, 75-955) ; comble le trou
  (171, '2230', '4939', '1976-03-07', '1982-03-14'),   -- Avrillé à Angers-VII (75-955) ; trou 1976-1985 en base (l'entrée le croyait en 4939 jusqu'en 1985)
  (171, '2230', '4941', '1982-03-14', '1985-03-10'),   -- Avrillé à Angers-VIII dès 1982 (82-61) ; touche 4941 au 1985-03-10
  (171, '6831', '4939', '1976-03-07', '1982-03-14'),   -- Cantenay-Épinard à Angers-VII (75-955) ; trou 1976-1982 en base, hors texte de l'entrée
  (171, '23808', '4939', '1976-03-07', '1982-03-14'),   -- Montreuil-Juigné à Angers-VII (75-955) ; trou 1976-1982 en base, hors texte de l'entrée
  (171, '32780', '4939', '1976-03-07', '1982-03-14'),   -- Saint-Lambert-la-Potherie à Angers-VII (75-955) ; trou 1976-1982 en base, hors texte de l'entrée
  (172, '9424#4935', '4935', '1961-08-10', '1973-09-23'),   -- Cholet-Ouest, décret du 10 août 1961 ; touche la borne de 9424
  (172, '9424#4912', '4912', '1961-08-10', '1973-09-23'),   -- Cholet-Est, décret du 10 août 1961 ; touche la borne de 9424
  (172, '9424#4935', '4935', '1973-09-23', '1985-03-10'),   -- Cholet-I, décrets 73-727 / 75-955 ; touche 1985-03-10
  (172, '9424#4912', '4912', '1973-09-23', '1985-03-10'),   -- Cholet-II, idem ; touche 1985-03-10
  (172, '9424#4940', '4940', '1973-09-23', '1985-03-10'),   -- Cholet-III, idem ; touche 1985-03-10
  (172, '35839', '4935', '1961-08-10', '1968-01-01'),   -- La Séguinière à Cholet-Ouest dès le décret de 1961 (au lieu de 1968)
  (172, '30923', '4935', '1961-08-10', '1968-01-01'),   -- Saint-Christophe-du-Bois à Cholet-Ouest dès le décret de 1961 (au lieu de 1968)
  (173, '5135#5015', '5015', '1973-01-01', '1982-03-14'),   -- Granville (Bouillon, Saint-Pair jusqu'en 1977) ; touche 1982-03-14 et la borne
  (173, '5135#5042', '5042', '1973-01-01', '1982-03-14'),   -- Sartilly (Saint-Michel-des-Loups, Carolles) ; touche 1982-03-14 et la borne
  (174, '9198#5011', '5011', '1973-09-23', '1982-03-14'),   -- Cherbourg-Nord-Ouest, décret 73-664 ; touche 1982-03-14
  (174, '9198#5049', '5049', '1973-09-23', '1982-03-14'),   -- Cherbourg-Sud-Est, décret 73-664 ; touche 1982-03-14
  (174, '9198#5025', '5025', '2000-01-01', '2001-01-01'),   -- part d'Octeville ; l'entrée dit 2000-02-28 (fusion), aligné sur la fin d'Octeville 25437 et la bascule ANR de 9198 et la ligne 50129-2000-octeville (2000-01-01) ; touche 2001-01-01
  (175, '32990', '5035', '1973-09-23', '1982-03-14'),   -- Saint-Lô entière au canton de Saint-Lô jusqu'au décret 82-31 ; touche des deux côtés
  (176, '33887', '5001', '1941-01-01', '1973-01-01'),   -- Saint-Osvin à Avranches jusqu'à la fusion-association (insee_mvt 1973-01-01) ; touche 1941-01-01
  (176, '33887#5001', '5001', '1973-01-01', '1982-03-14'),   -- Avranches (Saint-Osvin) ; touche 1982-03-14
  (176, '33887#5013', '5013', '1973-01-01', '1982-03-14'),   -- Ducey (La Boulouze, Le Mesnil-Ozenne jusqu'en 1984) ; touche 1982-03-14
  (176, '22265', '5013', '1984-01-01', '1999-01-01'),   -- Le Mesnil-Ozenne rétabli (COG 1985-01-01) : aligné sur sa géométrie ANR (reprend au 1984-01-01) et la ligne 50531-1984-anciennes ; touche 1999-01-01
  (177, '39643#5020', '5020', '1973-01-01', '1982-03-14'),   -- Lessay (ancienne Vesly) ; touche 1982-03-14
  (177, '39643#5016', '5016', '1973-01-01', '1982-03-14'),   -- La Haye-du-Puits (Gerville-la-Forêt) ; touche 1982-03-14
  (178, '7728#5106', '5106', '1973-09-23', '1985-03-10'),   -- Châlons-sur-Marne-I, décret 73-665 ; touche 1985-03-10
  (178, '7728#5135', '5135', '1973-09-23', '1985-03-10'),   -- Châlons-sur-Marne-II, décret 73-665 ; touche 1985-03-10
  (178, '7728#5136', '5136', '1973-09-23', '1985-03-10'),   -- Châlons-sur-Marne-III, décret 73-665 ; touche 1985-03-10
  (178, '33648', '5135', '1982-03-14', '1985-03-10'),   -- Saint-Memmie reste à Châlons-II jusqu'au décret 85-147 ; touche des deux côtés
  (179, '12717#5111', '5111', '1973-09-23', '1985-03-10'),   -- Épernay-I, décret 73-665 ; touche 1985-03-10
  (179, '12717#5137', '5137', '1973-09-23', '1985-03-10'),   -- Épernay-II, décret 73-665 ; touche 1985-03-10
  (180, '40895#5133', '5133', '1973-09-23', '1985-03-10'),   -- Vitry-le-François-Est, décret 73-665 art. 4
  (180, '40895#5134', '5134', '1973-09-23', '1985-03-10'),   -- Vitry-le-François-Ouest, décret 73-665 art. 4
  (181, '8922#5207', '5207', '1973-09-23', '1982-03-14'),   -- Chaumont-Nord, décret 73-816 art. 2
  (181, '8922#5229', '5229', '1973-09-23', '1982-03-14'),   -- Chaumont-Sud, décret 73-816 art. 2
  (182, '31223#5225', '5225', '1973-09-23', '1982-03-14'),   -- Saint-Dizier-Centre, décret 73-816 art. 1er (Est 1973-1982 sans unité : non posé)
  (182, '31223#5231', '5231', '1973-09-23', '1982-03-14'),   -- Saint-Dizier-Ouest, décret 73-816 art. 1er
  (183, '8652', '5306', '1973-09-23', '1985-03-10'),   -- Château-Gontier entière, canton unique jusqu'au décret 84-1233
  (183, '8652#5306', '5306', '1985-03-10', '1992-03-22'),   -- Château-Gontier-Ouest, décret 84-1233 art. 2
  (183, '8652#5331', '5331', '1985-03-10', '1992-03-22'),   -- Château-Gontier-Est, décret 84-1233 art. 2
  (184, '18964#5329', '5329', '1973-09-23', '1992-03-22'),   -- Laval-Sud-Ouest, décrets 73-666, 82-34, 84-1233 (Sud-Est 1973 sans unité : non posé)
  (184, '18964#5328', '5328', '1982-03-14', '1992-03-22'),   -- Laval-Est, décret 82-34
  (184, '18964#5330', '5330', '1982-03-14', '1992-03-22'),   -- Laval-Saint-Nicolas, décret 82-34
  (185, '38822', '5421', '1941-01-01', '1973-09-23'),   -- Vandœuvre entière à Nancy-Ouest jusqu'au décret du 2 août 1973 (aucun texte contraire connu)
  (186, '2763#5502', '5502', '1973-09-23', '1998-03-15'),   -- Bar-le-Duc-Nord, décret 73-728 art. 1er
  (186, '2763#5529', '5529', '1973-09-23', '1998-03-15'),   -- Bar-le-Duc-Sud, décret 73-728 art. 1er
  (187, '39383#5526', '5526', '1973-09-23', '1998-03-15'),   -- Verdun-Est, décret 73-728 art. 2
  (187, '39383#5530', '5530', '1973-09-23', '1998-03-15'),   -- Verdun-Ouest, décret 73-728 art. 2
  (187, '39383#5531', '5531', '1982-03-14', '1998-03-15'),   -- Verdun-Centre, décret du 26 janvier 1982
  (188, '20024#5641', '5641', '1982-03-14', '1985-03-10'),   -- Lorient-Sud, décret 82-62 art. 1er
  (189, '38837#5639', '5639', '1982-03-14', '1985-03-10'),   -- Vannes-Centre, décret 82-62 art. 3
  (190, '37479', '5732', '1973-09-23', '1985-03-10'),   -- Thionville entière (canton réduit à la ville depuis 1973)
  (190, '37479#5732', '5732', '1985-03-10', '1992-03-22'),   -- Thionville-Ouest, décret 84-1235 art. 4
  (190, '37479#5752', '5752', '1985-03-10', '1992-03-22'),   -- Thionville-Est, décret 84-1235 art. 4
  (191, '10418', '5807', '1973-09-23', '1985-03-10'),   -- Cosne-Cours-sur-Loire entière (fusion du 1973-01-01) jusqu'au décret du 23 janvier 1985
  (191, '10418', '5807', '1941-01-01', '1972-01-01'),   -- HORS ENTRÉE : même trou, Cosne seule (ANR 1790-1972) au canton de Cosne
  (192, '24962#5816', '5816', '1973-09-23', '1985-03-10'),   -- Nevers-Centre, décret 73-817 art. 1er
  (192, '24962#5828', '5828', '1973-09-23', '1985-03-10'),   -- Nevers-Nord, décret 73-817 art. 1er
  (192, '24962#5829', '5829', '1973-09-23', '1985-03-10'),   -- Nevers-Rural, décret 73-817 art. 1er
  (192, '24962#5830', '5830', '1973-09-23', '1985-03-10'),   -- Nevers-Sud, décret 73-817 art. 1er
  (195, '35807', '5957', '1982-03-14', '1992-03-22'),   -- Seclin entière jusqu'au décret 91-216 (effet au renouvellement de 1992)
  (195, '35807#5957', '5957', '1992-03-22', '1994-03-20'),   -- Seclin-Sud, décret 91-216 art. 2 ; ses communes de Seclin-Nord sont à 5978 dès le 1992-03-22
  (195, '35807#5978', '5978', '1992-03-22', '1994-03-20'),   -- Seclin-Nord, décret 91-216 art. 2
  (196, '10039#6009', '6009', '1973-09-23', '1998-03-15'),   -- Compiègne-Nord, décret 73-668 (Sud 1973-1982 sans unité : non posé)
  (196, '10039#6037', '6037', '1982-03-14', '1998-03-15'),   -- Compiègne-Sud-Est, décret 82-63
  (196, '10039#6041', '6041', '1982-03-14', '1998-03-15'),   -- Compiègne-Sud-Ouest, décret 82-63
  (197, '397#6101', '6101', '1941-01-01', '1982-03-14'),   -- Alençon-Est, trou entre 1941 et le décret 82-64
  (198, '1192', '6103', '1941-01-01', '1982-03-14'),   -- Argentan entière jusqu'au décret 82-64 art. 3
  (199, '13986', '6115', '1941-01-01', '1982-03-14'),   -- Flers entière jusqu'au décret 82-64 art. 5
  (200, '18354', '6118', '1941-01-01', '1982-03-14'),   -- L'Aigle entière jusqu'au décret 82-64 art. 4
  (201, '1348#6258', '6258', '1982-03-14', '1992-03-22'),   -- Arras-Ouest, décret 82-35 art. 1er (canton réduit à la ville)
  (202, '4023#6212', '6212', '1973-09-23', '1992-03-22'),   -- Béthune-Nord, décret 73-818 art. 1er
  (202, '4023#6253', '6253', '1973-09-23', '1992-03-22'),   -- Béthune-Sud, décret 73-818 art. 1er
  (203, '6106', '6247', '1973-09-23', '1992-03-22'),   -- Bruay entière au canton de Bruay jusqu'au décret 91-216 art. 4 (Labuissière, atome 6250, y est aussi de 1973 à 1987 : pas de coupe 1987-1992)
  (204, '34088#6254', '6254', '1973-09-23', '1992-03-22'),   -- Calais-Est, décret 73-818 art. 2 puis décret 84-1236 art. 7
  (204, '34088#6266', '6266', '1985-03-10', '1992-03-22'),   -- Calais-Sud-Est, décret 84-1236 art. 7
  (205, '16935', '6248', '1973-09-23', '1992-03-22'),   -- Hénin-Beaumont entière, décret 73-818 art. 4 (Hénin-Beaumont et Montigny-en-Gohelle)
  (205, '23546', '6248', '1973-09-23', '1992-03-22'),   -- Montigny-en-Gohelle au canton d'Hénin-Beaumont, décret 73-818 art. 4
  (206, '19510#6260', '6260', '1982-03-14', '1992-03-22'),   -- Liévin-Sud, décret 82-35 art. 2
  (206, '21779', '6232', '1982-03-14', '1992-03-22'),   -- Mazingarbe à Liévin-Nord, décret 82-35 art. 2
  (207, '17449', '6431', '2001-03-11', '2002-01-01'),   -- Idron seule à Pau-Est (6431) après la défusion
  (208, '18261#6403', '6403', '1973-09-23', '1982-03-14'),   -- Lacq : portion d'Audéjos (associée 1972-09-01) à Arthez
  (208, '18261#6415', '6415', '1973-09-23', '1982-03-14'),   -- Lacq à Lagor
  (209, '24637#6425', '6425', '1941-01-01', '1982-03-14'),   -- Nay-Est (ancienne Clarac, réunie en 1863)
  (209, '24637#6426', '6426', '1941-01-01', '1982-03-14'),   -- Nay-Ouest
  (211, '20141#6512', '6512', '1973-09-23', '1982-03-14'),   -- Lourdes-Est, décret 73-729 (ligne 74-769 seulement à partir de 1982)
  (211, '20141#6527', '6527', '1973-09-23', '1982-03-14'),   -- Lourdes-Ouest, décret 73-729
  (212, '9899', '6804', '1955-01-01', '1958-04-20'),   -- en sus : trou 1955 de la ville entière comblé jusqu'au décret du 26 février 1958 (borne 1958-04-20 de la base)
  (212, '9899#6804', '6804', '1958-04-20', '1968-01-01'),   -- Colmar-Nord, décret du 26 février 1958
  (212, '9899#6828', '6828', '1958-04-20', '1968-01-01'),   -- Colmar-Sud, décret du 26 février 1958 (Sainte-Croix-en-Plaine dans 6828 dès 1958-04-20)
  (213, '12088#6816', '6816', '1958-04-20', '1968-01-01'),   -- Mulhouse-Nord, décret du 26 février 1958
  (213, '12088#6817', '6817', '1958-04-20', '1988-09-25'),   -- Mulhouse-Sud, décret du 26 février 1958 ; comble aussi 1968-1988
  (213, '12088#6829', '6829', '1958-04-20', '1968-01-01'),   -- Mulhouse-Est, décret du 26 février 1958
  (213, '12088#6830', '6830', '1958-04-20', '1988-09-25'),   -- Mulhouse-Ouest, décret du 26 février 1958 ; comble aussi 1968-1988
  (214, '40608#6933', '6933', '1968-01-01', '1985-03-10'),   -- Villeurbanne-Nord ; aucune ligne avant 1985 (limite Nord/Sud d'avant 1982 sans texte)
  (214, '40608', '6933', '1941-01-01', '1964-03-08'),   -- en sus : ville entière au canton de Villeurbanne (6933, 4 communes rurales jusqu'au 1964-03-08) ; 1964-1968 reste vide
  (216, '39644#7026', '7026', '1973-09-23', '1985-03-10'),   -- Vesoul-Est, décret 73-672
  (216, '39644#7029', '7029', '1973-09-23', '1985-03-10'),   -- Vesoul-Ouest, décret 73-672
  (216, '16993', '7011', '1955-01-01', '1985-03-10'),   -- Héricourt entière (canton d'Héricourt) jusqu'au décret 85-150 ; comble aussi le trou 1955-1968
  (216, '20375', '7013', '1973-09-23', '1985-03-10'),   -- en sus : Lure entière au canton de Lure, trou 1973-1985 (Lure-Nord créé par 85-150)
  (217, '2040', '7101', '1955-01-01', '1973-01-01'),   -- en sus : trou 1955 de la ville entière (la base reprend au 1973-01-01)
  (217, '2040#7101', '7101', '1973-09-23', '1985-03-10'),   -- Autun-Nord, décret 73-769
  (217, '2040#7152', '7152', '1973-09-23', '1985-03-10'),   -- Autun-Sud, décret 73-769
  (217, '11066', '7114', '1955-01-01', '1973-09-23'),   -- en sus : trou 1955 du Creusot entier
  (217, '11066#7114', '7114', '1973-09-23', '1985-03-10'),   -- Creusot-Est, décret 73-769 art. 2
  (217, '11066#7154', '7154', '1973-09-23', '1985-03-10'),   -- Creusot-Ouest, décret 73-769 art. 2
  (217, '23240', '7131', '1955-01-01', '1973-09-23'),   -- en sus : trou 1955 de Montceau entière
  (217, '23240#7131', '7131', '1973-09-23', '1985-03-10'),   -- Montceau-les-Mines-Nord, décret 73-769 art. 3
  (217, '23240#7156', '7156', '1973-09-23', '1985-03-10'),   -- Montceau-les-Mines-Sud, décret 73-769 art. 3
  (218, '20502#7155', '7155', '1973-09-23', '1985-03-10'),   -- Mâcon-Centre, décret 73-769 art. 5
  (219, '10140', '7305', '1941-01-01', '1973-09-23'),   -- en sus : Albertville entière sans canton de 1941 à 1973
  (219, '10140#7305', '7305', '1973-09-23', '1985-03-10'),   -- Albertville-Nord, décret 73-770 art. 4
  (219, '10140#7330', '7330', '1973-09-23', '1985-03-10'),   -- Albertville-Sud, décret 73-770 art. 4
  (220, '891#7403', '7403', '1973-09-23', '1998-03-15'),   -- Annecy-Centre, décret 73-820 art. 4
  (220, '891#7404', '7404', '1973-09-23', '1998-03-15'),   -- Annecy-Nord-Est, décret 73-820 art. 4
  (220, '891#7429', '7429', '1973-09-23', '1998-03-15'),   -- Annecy-Nord-Ouest, décret 73-820 art. 4 (7429 a déjà ses 11 communes rurales)
  (221, '894', '7405', '1955-01-01', '1973-09-23'),   -- en sus : trou 1955 d'Annemasse entière
  (221, '894#7405', '7405', '1973-09-23', '1998-03-15'),   -- Annemasse-Nord, décret 73-820 art. 1er
  (221, '894#7431', '7431', '1973-09-23', '1998-03-15'),   -- Annemasse-Sud, décret 73-820 art. 1er
  (222, '11812', '7614', '1955-01-01', '1982-03-14'),   -- en sus : trou 1955 de la ville entière, jusqu'au décret 82-97
  (222, '11812#7614', '7614', '1982-03-14', '1992-03-22'),   -- décret 82-97 Dieppe-Est / -Ouest, art. 11 ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '11812#7662', '7662', '1982-03-14', '1992-03-22'),   -- décret 82-97 Dieppe-Est / -Ouest, art. 11 ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '15995', '7626', '1955-01-01', '1982-03-14'),   -- en sus : trou 1955 de la ville entière, jusqu'au décret 82-97
  (222, '15995#7626', '7626', '1982-03-14', '1992-03-22'),   -- décret 82-97 Grand-Couronne / Grand-Quevilly, art. 2 ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '15995#7664', '7664', '1982-03-14', '1992-03-22'),   -- décret 82-97 Grand-Couronne / Grand-Quevilly, art. 2 ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '31677', '7651', '1955-01-01', '1982-03-14'),   -- en sus : trou 1955 de la ville entière, jusqu'au décret 82-97
  (222, '31677#7651', '7651', '1982-03-14', '1992-03-22'),   -- décret 82-97 Sotteville-Est / Saint-Étienne-du-Rouvray, art. 1er ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '31677#7669', '7669', '1982-03-14', '1992-03-22'),   -- décret 82-97 Sotteville-Est / Saint-Étienne-du-Rouvray, art. 1er ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '36623', '7651', '1955-01-01', '1982-03-14'),   -- en sus : trou 1955 de la ville entière, jusqu'au décret 82-97
  (222, '36623#7651', '7651', '1982-03-14', '1992-03-22'),   -- décret 82-97 Sotteville-Est / -Ouest, art. 1er ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (222, '36623#7670', '7670', '1982-03-14', '1992-03-22'),   -- décret 82-97 Sotteville-Est / -Ouest, art. 1er ; 1982-03-14 = date de la base pour ce décret (Oissel dans 7669, Dieppe-Est réduit à 7 communes)
  (223, '9090', '7714', '1955-01-01', '1967-09-24'),   -- en sus : Chelles entière au canton de Lagny jusqu'au canton de Chelles (7730 commence au 1967-09-24)
  (223, '9090', '7730', '1967-09-24', '1976-03-07'),   -- en sus : Chelles entière au canton de Chelles (Brou et Vaires y sont)
  (223, '9090#7730', '7730', '1976-03-07', '1994-03-20'),   -- Chelles, décret 75-1033 art. 2
  (223, '9090#7736', '7736', '1976-03-07', '1994-03-20'),   -- Vaires-sur-Marne, décret 75-1033 art. 2
  (224, '27354#7816', '7816', '1968-01-01', '1994-03-20'),   -- Poissy-Nord, décret 67-594 (la ville entière s'arrête au 1968-01-01)
  (224, '27354#7817', '7817', '1968-01-01', '1994-03-20'),   -- Poissy-Sud, décret 67-594
  (224, '32095#7820', '7820', '1968-01-01', '1994-03-20'),   -- Saint-Germain-en-Laye-Nord, décrets 67-594 et 76-57
  (224, '32095#7821', '7821', '1968-01-01', '1994-03-20'),   -- Saint-Germain-en-Laye-Sud, décrets 67-594 et 76-57
  (225, '10913#8106', '8106', '1973-09-23', '1998-03-15'),   -- Carmaux (Nord), décret 73-675
  (225, '10913#8139', '8139', '1973-09-23', '1998-03-15'),   -- Carmaux-Sud, décret 73-675
  (225, '7188#8108', '8108', '1973-09-23', '1998-03-15'),   -- Castres-Est, décret 73-675
  (225, '7188#8140', '8140', '1973-09-23', '1998-03-15'),   -- Castres-Nord, décret 73-675
  (225, '7188#8141', '8141', '1973-09-23', '1998-03-15'),   -- Castres-Sud, décret 73-675
  (225, '21736#8119', '8119', '1973-09-23', '1998-03-15'),   -- Mazamet-Nord-Est, décret 73-675
  (225, '21736#8142', '8142', '1973-09-23', '1998-03-15'),   -- Mazamet-Sud-Ouest, décret 73-675
  (225, '390', '8102', '1955-01-01', '1973-09-23'),   -- Albi entière au canton d'Albi (trou 1955 ; 8102 a ses 16 communes rurales)
  (225, '390#8102', '8102', '1973-09-23', '1998-03-15'),   -- Albi-Centre (Albi seule), décret 73-675
  (225, '390#8137', '8137', '1973-09-23', '1998-03-15'),   -- Albi-Nord 1973, Albi-Nord-Ouest 1985 (décret 84-1238)
  (225, '390#8138', '8138', '1973-09-23', '1998-03-15'),   -- Albi-Sud, décret 73-675
  (225, '390#8143', '8143', '1985-03-10', '1998-03-15'),   -- Albi-Nord-Est, décret 84-1238
  (225, '1419', '8137', '1973-09-23', '1985-03-10'),   -- Arthès : Albi-Nord
  (225, '1419', '8143', '1985-03-10', '1998-03-15'),   -- Arthès : Albi-Nord-Est (décret 84-1238)
  (225, 'N81326', '8137', '1973-09-23', '1998-03-15'),   -- Sainte-Croix : Albi-Nord, trou 1973-1998
  (225, '34626', '8137', '1973-09-23', '1998-03-15'),   -- Cagnac-les-Mines : Albi-Nord, trou
  (225, '34626', '8102', '1941-01-01', '1973-09-23'),   -- en sus : Cagnac-les-Mines sans canton de 1941 à 1973 (8102 jusqu'en 1941)
  (225, '37267', '8138', '1973-09-23', '1998-03-15'),   -- Terssac : Albi-Sud, trou 1973-1998
  (225, '37267', '8145', '1998-03-15', '1998-04-01'),   -- en sus : Terssac à Albi-Ouest dès le 1998-03-15 (comme Marssac)
  (226, '23155#8216', '8216', '1941-01-01', '1992-03-22'),   -- Montauban-Ouest 1941-1973, Montauban-II 1973-1992 (Léojac dans 8216 sur toute la période = II du décret 73-676)
  (227, '17134#8315', '8315', '1973-09-23', '1998-03-15'),   -- Hyères (ville seule), décret 73-771 art. 4
  (227, '17134#8336', '8336', '1973-09-23', '1998-03-15'),   -- La Crau, décret 73-771 art. 4
  (228, '2184#8423', '8423', '1973-09-23', '1985-03-10'),   -- Avignon-Est, décret 73-772
  (228, '2184#8424', '8424', '1973-09-23', '1985-03-10'),   -- Avignon-Ouest, décret 73-772
  (229, '8760#8603', '8603', '1973-09-23', '1982-03-14'),   -- Châtellerault-Nord, décret 73-677
  (229, '8760#8632', '8632', '1973-09-23', '1982-03-14'),   -- Châtellerault-Sud, décret 73-677
  (230, '32730#8724', '8724', '1973-09-23', '1988-09-25'),   -- Saint-Junien-Est, décret 73-821 art. 2
  (230, '32730#8738', '8738', '1973-09-23', '1988-09-25'),   -- Saint-Junien-Ouest, décret 73-821 art. 2
  (231, '12739#8812', '8812', '1973-09-23', '1982-03-14'),   -- Épinal-Est, décret du 13 juillet 1973 art. 2
  (231, '12739#8830', '8830', '1973-09-23', '1982-03-14'),   -- Épinal-Ouest, décret du 13 juillet 1973
  (232, '31211', '8824', '1973-09-23', '1982-03-14'),   -- en sus : Saint-Dié entière au canton de Saint-Dié, trou 1973-1982
  (233, '10246', '9106', '1976-03-07', '1985-03-10'),   -- Corbeil-Essonnes entière au canton de Corbeil-Essonnes (cité par le décret de 1985)
  (233, '10246#9106', '9106', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '10246#9137', '9137', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '13359', '9110', '1976-03-07', '1985-03-10'),   -- Évry entière au canton de Évry (cité par le décret de 1985)
  (233, '13359#9110', '9110', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '13359#9139', '9139', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '21563', '9115', '1976-03-07', '1985-03-10'),   -- Massy entière au canton de Massy (cité par le décret de 1985)
  (233, '21563#9115', '9115', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '21563#9142', '9142', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '35703', '9126', '1976-03-07', '1985-03-10'),   -- Savigny-sur-Orge entière au canton de Savigny-sur-Orge (cité par le décret de 1985)
  (233, '35703#9126', '9126', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (233, '35703#9141', '9141', '1985-03-10', '1998-03-15'),   -- décret du 23 janvier 1985
  (234, '9588#9212', '9212', '1968-01-01', '1998-03-15'),   -- Clamart, décret du 20 juillet 1967 n° 38-40
  (234, '9588#9232', '9232', '1968-01-01', '1998-03-15'),   -- Plessis-Robinson, décret du 20 juillet 1967
  (234, '8777#9236', '9236', '1985-03-10', '1998-03-15'),   -- Sceaux (nord de Châtenay), décret 84-1241 art. 3
  (234, '8777#9241', '9241', '1985-03-10', '1998-03-15'),   -- Châtenay-Malabry (sud), décret 84-1241 art. 3
  (235, '9911#9214', '9214', '1968-01-01', '1998-03-15'),   -- Colombes-Nord 1968, Nord-Ouest 1985
  (235, '9911#9215', '9215', '1968-01-01', '1998-03-15'),   -- Colombes-Sud
  (235, '9911#9242', '9242', '1985-03-10', '1998-03-15'),   -- Colombes-Nord-Est, décret 84-1241 art. 5
  (236, '10602#9216', '9216', '1968-01-01', '1998-03-15'),   -- Courbevoie-Nord, décret du 20 juillet 1967
  (236, '10602#9217', '9217', '1968-01-01', '1998-03-15'),   -- Courbevoie-Sud, décret du 20 juillet 1967
  (237, '15302#9220', '9220', '1985-03-10', '1998-03-15'),   -- Gennevilliers-Nord, décret 84-1241 art. 1er
  (237, '15302#9244', '9244', '1985-03-10', '1998-03-15'),   -- Gennevilliers-Sud, décret 84-1241 art. 1er
  (238, '19362#9223', '9223', '1968-01-01', '1998-03-15'),   -- Levallois-Perret-Nord, décret du 20 juillet 1967
  (238, '19362#9224', '9224', '1968-01-01', '1998-03-15'),   -- Levallois-Perret-Sud, décret du 20 juillet 1967
  (239, '24555#9228', '9228', '1968-01-01', '1998-03-15'),   -- Nanterre-Nord
  (239, '24555#9229', '9229', '1968-01-01', '1998-03-15'),   -- Nanterre-Sud 1968, Sud-Est 1985
  (239, '24555#9245', '9245', '1985-03-10', '1998-03-15'),   -- Nanterre-Sud-Ouest, décret 84-1241 art. 2
  (240, '30003#9218', '9218', '1968-01-01', '1998-03-15'),   -- Garches, décret du 20 juillet 1967 n° 20-21
  (240, '30003#9234', '9234', '1968-01-01', '1998-03-15'),   -- Rueil-Malmaison, décret du 20 juillet 1967
  (241, '1642#9301', '9301', '1968-01-01', '1998-03-15'),   -- Aubervilliers-Est dès 1968 (décret 20/07/1967), ligne 93001-1968-est-ouest ; touche 1642#9301 au 1998-03-15
  (241, '1642#9302', '9302', '1968-01-01', '1998-03-15'),   -- Aubervilliers-Ouest dès 1968 ; touche 1642#9302 au 1998-03-15
  (241, '1823#9303', '9303', '1968-01-01', '1998-03-15'),   -- Aulnay-sous-Bois-Nord dès 1968, ligne 93005-1968-nord-sud ; touche au 1998-03-15
  (241, '1823#9304', '9304', '1968-01-01', '1998-03-15'),   -- Aulnay-sous-Bois-Sud dès 1968 ; touche au 1998-03-15
  (242, '4798#9335', '9335', '1976-03-07', '1998-03-15'),   -- Bondy-Nord-Ouest, décret 76-76 art. 6-7, ligne 93010-1976-no-se ; touche au 1998-03-15
  (243, '15963#9309', '9309', '1968-01-01', '1998-03-15'),   -- part du Bourget dès 1968 (décret 67-591 n° 22-23), ligne 93029-1968-drancy-bourget ; touche au 1998-03-15
  (243, '15963#9311', '9311', '1968-01-01', '1998-03-15'),   -- Drancy dès 1968 ; touche au 1998-03-15
  (244, '23806#9316', '9316', '1976-03-07', '1998-03-15'),   -- Montreuil-Est, décret 76-76 art. 4-5, lignes 93048-1976-* ; touche au 1998-03-15
  (244, '23806#9317', '9317', '1976-03-07', '1998-03-15'),   -- Montreuil-Ouest, décret 76-76 art. 4-5, lignes 93048-1976-* ; touche au 1998-03-15
  (244, '23806#9336', '9336', '1976-03-07', '1998-03-15'),   -- Montreuil-Nord, décret 76-76 art. 4-5, lignes 93048-1976-* ; touche au 1998-03-15
  (245, '26134#9338', '9338', '1976-03-07', '1998-03-15'),   -- Pantin-Ouest, décret 76-76 art. 2-3, ligne 93055-1976-ouest-est ; touche au 1998-03-15
  (246, '408', '9401', '1976-03-07', '1985-03-10'),   -- Alfortville entière (aucune coupe avant 84-1242) ; touche 408/9401 au 1976-03-07
  (246, '408#9401', '9401', '1985-03-10', '1994-03-20'),   -- Alfortville-Nord, décret 84-1242 art. 4, ligne 94002-1985-nord-sud ; touche au 1994-03-20
  (246, '408#9440', '9440', '1985-03-10', '1994-03-20'),   -- Alfortville-Sud ; touche au 1994-03-20
  (247, '11051#9410', '9410', '1976-03-07', '1994-03-20'),   -- Créteil-Nord 1976-1985 (76-77 art. 1er) puis 1985-1994 (84-1242 art. 5), lignes 94028-1976/1985 ; touche au 1994-03-20
  (247, '11051#9436', '9436', '1976-03-07', '1994-03-20'),   -- Créteil-Sud 1976-1994 ; touche au 1994-03-20
  (247, '11051#9443', '9443', '1985-03-10', '1994-03-20'),   -- Créteil-Ouest (84-1242 art. 5) ; touche au 1994-03-20
  (248, '14286#9411', '9411', '1985-03-10', '1994-03-20'),   -- Fontenay-sous-Bois-Est, ligne 94033-1985-est-ouest ; touche au 1994-03-20 (1976-1985 non inscrit)
  (248, '14286#9430', '9430', '1985-03-10', '1994-03-20'),   -- Fontenay-sous-Bois-Ouest (84-1242 art. 10) ; touche au 1994-03-20
  (249, '17684#9413', '9413', '1968-01-01', '1994-03-20'),   -- Ivry-sur-Seine-Est dès 1968 (67-592 n° 10-11), ligne 94041-1968-est-ouest ; touche au 1994-03-20
  (249, '17684#9414', '9414', '1968-01-01', '1994-03-20'),   -- Ivry-sur-Seine-Ouest dès 1968 ; touche au 1994-03-20
  (250, '33527#9423', '9423', '1985-03-10', '1994-03-20'),   -- Saint-Maur-des-Fossés-Centre, lignes 94068-1968-* ; touche au 1994-03-20 (1968-1985 non inscrit : 33527#9403 absente)
  (250, '33527#9424', '9424', '1985-03-10', '1994-03-20'),   -- Saint-Maur-des-Fossés-Ouest, lignes 94068-1968-* ; touche au 1994-03-20 (1968-1985 non inscrit : 33527#9403 absente)
  (250, '33527#9445', '9445', '1985-03-10', '1994-03-20'),   -- Saint-Maur-La Varenne (84-1242 art. 8), lignes 94068-1968-* ; touche au 1994-03-20 (1968-1985 non inscrit : 33527#9403 absente)
  (251, '40231#9427', '9427', '1985-03-10', '1994-03-20'),   -- Villejuif-Est (84-1242 art. 3), ligne 94076-1985-est-ouest ; touche au 1994-03-20 (1976-1985 non inscrit)
  (251, '40231#9448', '9448', '1985-03-10', '1994-03-20'),   -- Villejuif-Ouest ; touche au 1994-03-20
  (252, '40371', '9429', '1976-03-07', '1985-03-10'),   -- Villeneuve-Saint-Georges entière ; touche 40371/9429 au 1976-03-07
  (252, '40371#9429', '9429', '1985-03-10', '1994-03-20'),   -- Villeneuve-Saint-Georges (84-1242 art. 6), ligne 94078-1985-vsg-valenton ; touche au 1994-03-20
  (252, '40371#9447', '9447', '1985-03-10', '1994-03-20'),   -- part au canton de Valenton ; touche au 1994-03-20
  (253, '40749#9439', '9439', '1985-03-10', '1994-03-20'),   -- Vincennes-Est rétabli (84-1242 art. 10), ligne 94080-1976-est-ouest ; touche au 1994-03-20 (1976-1985 non inscrit)
  (254, '40890#9449', '9449', '1985-03-10', '1994-03-20'),   -- Vitry-sur-Seine-Nord (84-1242 art. 3), ligne 94081-1985-ouest-nord ; touche au 1994-03-20 ; ancre non datée déjà dans le CSV
  (257, '15089', '9512', '1976-03-07', '1985-03-10'),   -- Garges entière au canton de Garges-lès-Gonesse (76-78 art. 6) ; touche 15089/9512 au 1976-03-07
  (258, '26299#6430', '6430', '1973-09-23', '1982-03-14'),   -- Pau-I-Centre (73-669 art. 1er), lignes 64445-1973-* ; touche au 1982-03-14 ; code tiré des communes rurales de 1973 en base
  (258, '26299#6431', '6431', '1973-09-23', '1982-03-14'),   -- Pau-II-Est (73-669 art. 1er), lignes 64445-1973-* ; touche au 1982-03-14 ; code tiré des communes rurales de 1973 en base
  (258, '26299#6447', '6447', '1973-09-23', '1982-03-14'),   -- Pau-III-Sud (73-669 art. 1er), lignes 64445-1973-* ; touche au 1982-03-14 ; code tiré des communes rurales de 1973 en base
  (258, '26299#6448', '6448', '1973-09-23', '1982-03-14'),   -- Pau-IV-Ouest (73-669 art. 1er), lignes 64445-1973-* ; touche au 1982-03-14 ; code tiré des communes rurales de 1973 en base
  (258, '26299#6446', '6446', '1973-09-23', '1982-03-14'),   -- Jurançon (73-669 art. 1er), lignes 64445-1973-* ; touche au 1982-03-14 ; code tiré des communes rurales de 1973 en base
  (259, '7959#9404', '9404', '1976-03-07', '1994-03-20'),   -- part de Bry-sur-Marne, lignes 94017-1976/1985-* ; touche au 1994-03-20
  (259, '7959#9406', '9406', '1976-03-07', '1994-03-20'),   -- Champigny-sur-Marne-Ouest, lignes 94017-1976/1985-* ; touche au 1994-03-20
  (259, '7959#9435', '9435', '1976-03-07', '1994-03-20'),   -- Champigny-sur-Marne-Est, lignes 94017-1976/1985-* ; touche au 1994-03-20
  (259, '7959#9441', '9441', '1985-03-10', '1994-03-20'),   -- Champigny-sur-Marne-Centre (84-1242 art. 9), lignes 94017-1976/1985-* ; touche au 1994-03-20
  (260, '36275#8324', '8324', '1973-09-23', '1998-03-15'),   -- La Seyne-sur-Mer (partie nord), 73-771 art. 3, ligne 83126-1973-nord-sud ; touche au 1998-03-15
  (260, '36275#8338', '8338', '1973-09-23', '1998-03-15'),   -- part au canton de Saint-Mandrier ; touche au 1998-03-15
  (260, 'N83153', '8338', '1973-09-23', '1998-03-15'),   -- COMPLÉMENT hors entrée : commune de Saint-Mandrier sans canton 1973-1998, même article (73-771 art. 3 : canton de Saint-Mandrier = Saint-Mandrier + part de La Seyne) ; touche 8324 au 1973-09-23 et 8338 au 1998-03-15
  (261, '4174#6408', '6408', '1973-09-23', '1982-03-14'),   -- Biarritz-Est (73-669 art. 3), ligne 64122-1973-ouest-est ; touche au 1982-03-14
  (261, '4174#6444', '6444', '1973-09-23', '1982-03-14'),   -- Biarritz-Ouest ; touche au 1982-03-14
  (262, '36842#6727', '6727', '1973-09-23', '1992-03-22'),   -- Strasbourg 1er canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6728', '6728', '1973-09-23', '1992-03-22'),   -- Strasbourg 2e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6736', '6736', '1973-09-23', '1992-03-22'),   -- Strasbourg 5e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6737', '6737', '1973-09-23', '1992-03-22'),   -- Strasbourg 6e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6738', '6738', '1973-09-23', '1992-03-22'),   -- Strasbourg 7e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6740', '6740', '1973-09-23', '1992-03-22'),   -- Strasbourg 9e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (262, '36842#6741', '6741', '1973-09-23', '1992-03-22'),   -- Strasbourg 10e canton (décret 22/01/1962 ; 73-670 art. 5-6) ; touche au 1992-03-22 ; 6729, 6730, 6739 déjà en base sur 1973-1992
  (263, '659#8007', '8007', '1973-09-23', '1985-03-10'),   -- Amiens-I-Ouest (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8008', '8008', '1973-09-23', '1985-03-10'),   -- Amiens-II-Nord-Ouest (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8009', '8009', '1973-09-23', '1985-03-10'),   -- Amiens-III-Nord-Est (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8010', '8010', '1973-09-23', '1985-03-10'),   -- Amiens-IV-Est (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8042', '8042', '1973-09-23', '1985-03-10'),   -- Amiens-V-Sud-Est (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8043', '8043', '1973-09-23', '1985-03-10'),   -- Amiens-VI-Sud (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '659#8044', '8044', '1973-09-23', '1985-03-10'),   -- Amiens-VII-Sud-Ouest (73-674 art. 1er), lignes 80021-1973-* ; touche au 1985-03-10
  (263, '12215', '8007', '1973-09-23', '1985-03-10'),   -- Dreuil-lès-Amiens au canton I (73-674) ; touche 8008 au 1973-09-23 et 8007 au 1985-03-10
  (263, '35657', '8007', '1973-09-23', '1985-03-10'),   -- Saveuse au canton I (73-674) ; touche 8008 au 1973-09-23 et 8007 au 1985-03-10
  (264, '3469#9008', '9008', '1982-03-14', '1985-03-10'),   -- Belfort-Nord (82-85), lignes 90010-1985-* ; touche au 1985-03-10
  (264, '3469#9009', '9009', '1982-03-14', '1985-03-10'),   -- Belfort-Ouest-I (82-85), lignes 90010-1985-* ; touche au 1985-03-10
  (264, '3469#9014', '9014', '1982-03-14', '1985-03-10'),   -- Belfort-Ouest-II (82-85), lignes 90010-1985-* ; touche au 1985-03-10
  (265, '30616#5727', '5727', '1985-03-10', '1992-03-22'),   -- Saint-Avold-I (84-1235 art. 3), ligne 57606-1985-zang ; touche au 1992-03-22
  (265, '30616#5749', '5749', '1985-03-10', '1992-03-22'),   -- Saint-Avold-II ; touche au 1992-03-22
  (265, '7003', '5749', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Carling au canton de Saint-Avold-II dès 84-1235 art. 3 ; touche 5749 au 1992-03-22
  (265, '17222', '5749', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Hombourg-Haut au canton de Saint-Avold-II dès 84-1235 art. 3 ; touche 5749 au 1992-03-22
  (265, '17243', '5749', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : L'Hôpital au canton de Saint-Avold-II dès 84-1235 art. 3 ; touche 5749 au 1992-03-22
  (265, '7812', '5749', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Lachambre au canton de Saint-Avold-II dès 84-1235 art. 3 ; touche 5749 au 1992-03-22
  (265, '20489', '5749', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Macheren au canton de Saint-Avold-II dès 84-1235 art. 3 ; touche 5749 au 1992-03-22
  (266, '14339#5712', '5712', '1985-03-10', '1992-03-22'),   -- Forbach (84-1235 art. 2), ligne 57227-1985-nord ; touche au 1992-03-22
  (266, '14339#5751', '5751', '1985-03-10', '1992-03-22'),   -- portion nord au canton de Stiring-Wendel ; touche au 1992-03-22
  (266, '41461', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Alsting au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '13308', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Etzling au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '16960', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Kerbach au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '36802', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Spicheren au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '29709', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Petite-Rosselle au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '35763', '5751', '1985-03-10', '1992-03-22'),   -- COMPLÉMENT hors entrée : Schoeneck au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22
  (266, '36835', '5751', '1985-03-10', '1992-03-22');   -- COMPLÉMENT hors entrée : Stiring-Wendel au canton de Stiring-Wendel dès 84-1235 art. 2 ; touche 5751 au 1992-03-22

CREATE TEMP TABLE t144_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t144_nom VALUES
  (151, '0323', 'Moulins-Sud', '1973-09-23', '1999-01-01'),   -- Moulins-Sud -- décret 73-713, art. 1er
  (151, '0333', 'Yzeure', '1973-09-23', '1999-01-01'),   -- Yzeure -- décret 73-713 (canton créé)
  (70, '3002', 'Alès-Nord-Est', '1973-09-23', '1999-01-01'),   -- Alès-Nord-Est -- décret 73-721, art. 2
  (144, '3721', 'Tours-Centre-I', '1973-09-23', '1999-01-01'),   -- Tours-Centre-I -- décret 73-724 ; numéro repris par 84-1227 (Centre-I, Sud-V)
  (144, '3726', 'Tours-Est-II', '1973-09-23', '1999-01-01'),   -- Tours-Est-II -- décret 73-724 ; numéro repris par 84-1227 (Centre-I, Sud-V)
  (144, '3725', 'Tours-Ouest-IV', '1973-09-23', '1999-01-01'),   -- Tours-Ouest-IV -- décret 73-724 ; numéro repris par 84-1227 (Centre-I, Sud-V)
  (144, '3723', 'Tours-Sud-V', '1973-09-23', '1999-01-01'),   -- Tours-Sud-V -- décret 73-724 ; numéro repris par 84-1227 (Centre-I, Sud-V)
  (144, '3727', 'Tours-Val-du-Cher-VI', '1973-09-23', '1999-01-01'),   -- Tours-Val-du-Cher-VI -- décret 73-724 ; numéro repris par 84-1227 (Centre-I, Sud-V)
  (144, '3722', 'Tours-Nord-III', '1973-09-23', '1982-03-14'),   -- Tours-Nord-III -- décret 73-724
  (144, '3722', 'Tours-Nord-Est', '1982-03-14', '1999-01-01'),   -- Tours-Nord-Est -- décret 82-58, art. 1er
  (69, '2807', 'Chartres-Nord-Est', '1973-09-23', '1999-01-01'),   -- Chartres-Nord-Est -- décret 73-719
  (61, '4319', 'Le Puy-Nord', '1973-09-23', '1999-01-01'),   -- Le Puy-Nord -- décret du 2 août 1973, art. 1er
  (62, '4219', 'Saint-Étienne-Nord-Est', '1860-05-09', '1863-01-01'),   -- Saint-Étienne-Nord-Est -- création du 9 mai 1860
  (62, '4220', 'Saint-Étienne-Sud-Est', '1860-05-09', '1863-01-01'),   -- Saint-Étienne-Sud-Est -- création du 9 mai 1860
  (62, '4221', 'Saint-Étienne-Nord-Ouest', '1860-05-09', '1863-01-01'),   -- Saint-Étienne-Nord-Ouest -- création du 9 mai 1860
  (62, '4222', 'Saint-Étienne-Sud-Ouest', '1860-05-09', '1863-01-01'),   -- Saint-Étienne-Sud-Ouest -- création du 9 mai 1860
  (158, '4219', 'Saint-Étienne-Nord-Est-I', '1973-09-23', '1999-01-01'),   -- Saint-Étienne-Nord-Est-I -- décret 73-662, art. 1er
  (158, '4220', 'Saint-Étienne-Nord-Est-II', '1973-09-23', '1999-01-01'),   -- Saint-Étienne-Nord-Est-II -- décret 73-662, art. 1er
  (158, '4221', 'Saint-Étienne-Nord-Ouest-I', '1973-09-23', '1999-01-01'),   -- Saint-Étienne-Nord-Ouest-I -- décret 73-662, art. 1er
  (158, '4222', 'Saint-Étienne-Nord-Ouest-II', '1973-09-23', '1999-01-01'),   -- Saint-Étienne-Nord-Ouest-II -- décret 73-662, art. 1er
  (74, '1725', 'Royan-Est', '1973-09-23', '1999-01-01'),   -- Royan-Est -- décret du 13 juillet 1973, art. 1er
  (152, '0320', 'Montluçon-Est', '1858-03-17', '1863-01-01'),   -- Montluçon-Est -- loi du 17 mars 1858
  (152, '0321', 'Montluçon-Ouest', '1858-03-17', '1863-01-01'),   -- Montluçon-Ouest -- loi du 17 mars 1858
  (127, '2813', 'Dreux-Est', '1982-03-14', '1999-01-01'),   -- Dreux-Est -- décret 82-27
  (130, '2935', 'Quimper-I', '1973-09-23', '1999-01-01'),   -- Quimper-I -- décret 73-720 (complément : la base affiche « Quimper »)
  (130, '2948', 'Quimper-II', '1973-09-23', '1999-01-01'),   -- Quimper-II -- décret 73-720 (complément)
  (130, '2952', 'Quimper-III', '1985-03-10', '1999-01-01'),   -- Quimper-III -- décret 85-74 (complément)
  (131, '2903', 'Brest-Plouzané', '1992-03-22', '1999-01-01'),   -- Brest-Plouzané -- décret 91-211 art. 3
  (131, '2904', 'Brest-Recouvrance', '1992-03-22', '1999-01-01'),   -- Brest-Recouvrance -- décret 91-211 art. 3
  (131, '2905', 'Brest-Centre', '1992-03-22', '1999-01-01'),   -- Brest-Centre -- décret 91-211 art. 3
  (131, '2945', 'Brest-Bellevue', '1992-03-22', '1999-01-01'),   -- Brest-Bellevue -- décret 91-211 art. 3
  (131, '2903', 'Brest-I', '1973-09-23', '1992-03-22'),   -- Brest-I -- décret 73-720 (complément : sinon « Brest-Ville », « Brest-2 », « Brest-3 », « Brest-Bellevue »)
  (131, '2904', 'Brest-II', '1973-09-23', '1992-03-22'),   -- Brest-II -- décret 73-720 (complément : sinon « Brest-Ville », « Brest-2 », « Brest-3 », « Brest-Bellevue »)
  (131, '2905', 'Brest-III', '1973-09-23', '1992-03-22'),   -- Brest-III -- décret 73-720 (complément : sinon « Brest-Ville », « Brest-2 », « Brest-3 », « Brest-Bellevue »)
  (131, '2945', 'Brest-V', '1973-09-23', '1992-03-22'),   -- Brest-V -- décret 73-720 (complément : sinon « Brest-Ville », « Brest-2 », « Brest-3 », « Brest-Bellevue »)
  (135, '3202', 'Auch-Nord-Est', '1973-09-23', '1999-01-01'),   -- Auch-Nord-Est -- décret 73-765
  (135, '3203', 'Auch-Sud-Est', '1973-09-23', '1985-03-10'),   -- Auch-Sud-Est -- décret 73-765
  (135, '3203', 'Auch-Sud-Est-Seissan', '1985-03-10', '1999-01-01'),   -- Auch-Sud-Est-Seissan -- décret du 16 janvier 1985
  (135, '3230', 'Auch-Nord-Ouest', '1973-09-23', '1999-01-01'),   -- Auch-Nord-Ouest -- décret 73-765
  (135, '3231', 'Auch-Sud-Ouest', '1973-09-23', '1999-01-01'),   -- Auch-Sud-Ouest -- décret 73-765
  (136, '3436', 'Sète-I', '1973-09-23', '1999-01-01'),   -- Sète-I -- décret 73-722
  (137, '3537', 'Saint-Malo-Nord', '1967-10-26', '1999-01-01'),   -- Saint-Malo-Nord -- décret du 26 octobre 1967
  (137, '3539', 'Saint-Malo-Sud', '1967-10-26', '1999-01-01'),   -- Saint-Malo-Sud -- décret du 26 octobre 1967
  (141, '3607', 'Châteauroux-Centre', '1973-09-23', '1999-01-01'),   -- Châteauroux-Centre -- décret 73-658
  (142, '3731', 'Joué-lès-Tours', '1973-09-23', '1982-03-14'),   -- Joué-lès-Tours -- décret 73-724 (Ballan-Miré n est créé qu en 1982)
  (143, '3847', 'Échirolles-Est', '1985-03-10', '1999-01-01'),   -- Échirolles-Est -- décret 85-92
  (143, '3854', 'Échirolles-Ouest', '1985-03-10', '1999-01-01'),   -- Échirolles-Ouest -- décret 85-92
  (145, '3812', 'Grenoble-I', '1973-09-23', '1999-01-01'),   -- Grenoble-I -- décret 73-766
  (145, '3813', 'Grenoble-II', '1973-09-23', '1999-01-01'),   -- Grenoble-II -- décret 73-766
  (145, '3814', 'Grenoble-III', '1973-09-23', '1999-01-01'),   -- Grenoble-III -- décret 73-766
  (145, '3848', 'Grenoble-IV', '1973-09-23', '1999-01-01'),   -- Grenoble-IV -- décret 73-766
  (145, '3849', 'Grenoble-V', '1973-09-23', '1999-01-01'),   -- Grenoble-V -- décret 73-766
  (145, '3857', 'Grenoble-VI', '1985-03-10', '1999-01-01'),   -- Grenoble-VI -- décret 85-92
  (148, '4004', 'Dax-Nord', '1973-09-23', '1999-01-01'),   -- Dax-Nord -- décret 73-660 art. 2
  (150, '8711', 'Limoges-Beaupuy', '1973-09-23', '1999-01-01'),   -- Limoges-Beaupuy -- décret 73-821
  (150, '8712', 'Limoges-Carnot', '1973-09-23', '1999-01-01'),   -- Limoges-Carnot -- décret 73-821
  (150, '8713', 'Limoges-Centre', '1973-09-23', '1999-01-01'),   -- Limoges-Centre -- décret 73-821
  (150, '8714', 'Limoges-La Bastide', '1973-09-23', '1999-01-01'),   -- Limoges-La Bastide -- décret 73-821
  (154, '4117', 'Romorantin-Lanthenay', '1961-05-29', '1985-03-10'),   -- Romorantin-Lanthenay -- fusion avec Lanthenay du 29 mai 1961 (l entrée dit 1941-1985 ; avant 1961 le nom de l unité, Romorantin, reste juste)
  (154, '4117', 'Romorantin-Lanthenay-Nord', '1985-03-10', '1999-01-01'),   -- Romorantin-Lanthenay-Nord -- décret 84-1228
  (155, '4124', 'Vendôme-I', '1982-03-14', '1999-01-01'),   -- Vendôme-I -- décret 82-60
  (155, '4128', 'Vendôme-II', '1982-03-14', '1999-01-01'),   -- Vendôme-II -- décret 82-60
  (156, '4216', 'Roanne-Nord', '1973-09-23', '1999-01-01'),   -- Roanne-Nord -- décret 73-662 art. 4
  (157, '4218', 'Saint-Chamond-Sud', '1985-03-10', '1999-01-01'),   -- Saint-Chamond-Sud -- décret 84-1229
  (160, '4305', 'Brioude-Nord', '1985-03-10', '1999-01-01'),   -- Brioude-Nord -- décret 84-1230
  (162, '4452', 'Saint-Herblain', '1973-09-23', '1982-03-14'),   -- Saint-Herblain -- décret 73-725 art. 2 (non demandé explicitement par l'entrée ; sinon le repli affiche Saint-Herblain-Est)
  (163, '4439', 'Saint-Nazaire-Est', '1973-09-23', '1999-01-01'),   -- Saint-Nazaire-Est -- décret 73-725 art. 5 (« Saint-Nazaire - Est »)
  (164, '4521', 'Orléans-Bourgogne', '1973-09-23', '1999-01-01'),   -- Orléans-Bourgogne -- décret 73-726 (Est renommé Bourgogne, I) ; maintenu par 82-81
  (164, '4522', 'Orléans-Carmes', '1973-09-23', '1999-01-01'),   -- Orléans-Carmes -- décret 73-726 (Ouest renommé Carmes, II) ; maintenu par 82-81
  (167, '4701', 'Agen-Centre', '1973-09-23', '1999-01-01'),   -- Agen-Centre -- décret 73-663
  (167, '4702', 'Agen-Est', '1973-09-23', '1985-03-10'),   -- Agen-Est -- décret 73-663
  (167, '4702', 'Agen-Nord-Est', '1985-03-10', '1999-01-01'),   -- Agen-Nord-Est -- décret 84-1232
  (170, '4814', 'Mende', '1941-01-01', '1982-03-14'),   -- Mende -- continuité avant le décret 82-30
  (170, '4814', 'Mende-Nord', '1982-03-14', '1999-01-01'),   -- Mende-Nord -- décret 82-30
  (170, '4825', 'Mende-Sud', '1982-03-14', '1999-01-01'),   -- Mende-Sud -- décret 82-30
  (171, '4901', 'Angers-I', '1973-09-23', '1985-03-10'),   -- Angers-I -- décrets 73-727 et 75-955
  (171, '4902', 'Angers-II', '1973-09-23', '1985-03-10'),   -- Angers-II -- décrets 73-727 et 75-955
  (171, '4903', 'Angers-III', '1973-09-23', '1985-03-10'),   -- Angers-III -- décret 73-727 art. 2 (Est → III) et 75-955
  (171, '4936', 'Angers-IV', '1973-09-23', '1985-03-10'),   -- Angers-IV -- décrets 73-727 et 75-955
  (171, '4937', 'Angers-V', '1973-09-23', '1985-03-10'),   -- Angers-V -- décrets 73-727 et 75-955
  (171, '4938', 'Angers-VI', '1973-09-23', '1985-03-10'),   -- Angers-VI -- décrets 73-727 et 75-955
  (171, '4939', 'Angers-VII', '1973-09-23', '1985-03-10'),   -- Angers-VII -- décrets 73-727 et 75-955
  (171, '4941', 'Angers-VIII', '1982-03-14', '1985-03-10'),   -- Angers-VIII -- décret 82-61
  (172, '4935', 'Cholet-Ouest', '1961-08-10', '1973-09-23'),   -- Cholet-Ouest -- décret du 10 août 1961
  (172, '4912', 'Cholet-Est', '1961-08-10', '1973-09-23'),   -- Cholet-Est -- décret du 10 août 1961
  (172, '4935', 'Cholet-I', '1973-09-23', '1985-03-10'),   -- Cholet-I -- décret 73-727
  (172, '4912', 'Cholet-II', '1973-09-23', '1985-03-10'),   -- Cholet-II -- décret 73-727
  (172, '4940', 'Cholet-III', '1973-09-23', '1985-03-10'),   -- Cholet-III -- décret 73-727
  (172, '4935', 'Cholet  1er Canton', '1985-03-10', '1999-01-01'),   -- Cholet  1er Canton -- graphie des versions de 1999, comble 1985-1999
  (172, '4912', 'Cholet  2e  Canton', '1985-03-10', '1999-01-01'),   -- Cholet  2e  Canton -- graphie des versions de 1999, comble 1985-1999
  (172, '4940', 'Cholet  3e  Canton', '1985-03-10', '1999-01-01'),   -- Cholet  3e  Canton -- graphie des versions de 1999, comble 1985-1999
  (174, '5011', 'Cherbourg-Nord-Ouest', '1973-09-23', '1999-01-01'),   -- Cherbourg-Nord-Ouest -- décret 73-664
  (174, '5049', 'Cherbourg-Sud-Est', '1973-09-23', '1999-01-01'),   -- Cherbourg-Sud-Est -- décret 73-664
  (175, '5035', 'Saint-Lô-Est', '1982-03-14', '1999-01-01'),   -- Saint-Lô-Est -- décret 82-31
  (180, '5133', 'Vitry-le-François-Est', '1973-09-23', '1999-01-01'),   -- Vitry-le-François-Est -- décret 73-665 art. 4
  (180, '5134', 'Vitry-le-François-Ouest', '1973-09-23', '1999-01-01'),   -- Vitry-le-François-Ouest -- décret 73-665 art. 4
  (181, '5207', 'Chaumont-Nord', '1973-09-23', '1999-01-01'),   -- Chaumont-Nord -- décret 73-816 art. 2
  (181, '5229', 'Chaumont-Sud', '1973-09-23', '1999-01-01'),   -- Chaumont-Sud -- décret 73-816 art. 2
  (182, '5225', 'Saint-Dizier-Centre', '1973-09-23', '1999-01-01'),   -- Saint-Dizier-Centre -- décret 73-816 art. 1er
  (182, '5231', 'Saint-Dizier-Ouest', '1973-09-23', '1999-01-01'),   -- Saint-Dizier-Ouest -- décret 73-816 art. 1er
  (182, '5230', 'Saint-Dizier-Nord-Est', '1982-03-14', '1999-01-01'),   -- Saint-Dizier-Nord-Est -- décret 82-33
  (182, '5232', 'Saint-Dizier-Sud-Est', '1982-03-14', '1999-01-01'),   -- Saint-Dizier-Sud-Est -- décret 82-33
  (183, '5306', 'Château-Gontier-Ouest', '1985-03-10', '1999-01-01'),   -- Château-Gontier-Ouest -- décret 84-1233 art. 2
  (183, '5331', 'Château-Gontier-Est', '1985-03-10', '1999-01-01'),   -- Château-Gontier-Est -- décret 84-1233 art. 2
  (184, '5317', 'Laval-Nord-Est', '1973-09-23', '1999-01-01'),   -- Laval-Nord-Est -- décret 73-666
  (184, '5318', 'Laval-Nord-Ouest', '1973-09-23', '1999-01-01'),   -- Laval-Nord-Ouest -- décret 73-666
  (184, '5329', 'Laval-Sud-Ouest', '1973-09-23', '1999-01-01'),   -- Laval-Sud-Ouest -- décret 73-666
  (184, '5328', 'Laval-Est', '1982-03-14', '1999-01-01'),   -- Laval-Est -- décret 82-34
  (184, '5330', 'Laval-Saint-Nicolas', '1982-03-14', '1999-01-01'),   -- Laval-Saint-Nicolas -- décret 82-34
  (186, '5502', 'Bar-le-Duc-Nord', '1973-09-23', '1999-01-01'),   -- Bar-le-Duc-Nord -- décret 73-728 art. 1er
  (186, '5529', 'Bar-le-Duc-Sud', '1973-09-23', '1999-01-01'),   -- Bar-le-Duc-Sud -- décret 73-728 art. 1er
  (187, '5526', 'Verdun-Est', '1973-09-23', '1999-01-01'),   -- Verdun-Est -- décret 73-728 art. 2
  (187, '5530', 'Verdun-Ouest', '1973-09-23', '1999-01-01'),   -- Verdun-Ouest -- décret 73-728 art. 2
  (187, '5531', 'Verdun-Centre', '1982-03-14', '1999-01-01'),   -- Verdun-Centre -- décret du 26 janvier 1982
  (188, '5617', 'Lorient-Centre', '1982-03-14', '1999-01-01'),   -- Lorient-Centre -- décret 82-62 art. 1er
  (188, '5618', 'Lorient-Nord', '1982-03-14', '1999-01-01'),   -- Lorient-Nord -- décret 82-62 art. 1er
  (188, '5641', 'Lorient-Sud', '1982-03-14', '1999-01-01'),   -- Lorient-Sud -- décret 82-62 art. 1er
  (188, '5642', 'Ploemeur', '1982-03-14', '1999-01-01'),   -- Ploemeur -- décret 82-62 art. 1er
  (189, '5639', 'Vannes-Centre', '1982-03-14', '1999-01-01'),   -- Vannes-Centre -- décret 82-62 art. 3
  (190, '5732', 'Thionville-Ouest', '1985-03-10', '1999-01-01'),   -- Thionville-Ouest -- décret 84-1235 art. 4
  (190, '5752', 'Thionville-Est', '1985-03-10', '1999-01-01'),   -- Thionville-Est -- décret 84-1235 art. 4
  (191, '5807', 'Cosne-Cours-sur-Loire-Sud', '1985-03-10', '1999-01-01'),   -- Cosne-Cours-sur-Loire-Sud -- décret du 23 janvier 1985
  (191, '5831', 'Cosne-Cours-sur-Loire-Nord', '1985-03-10', '1999-01-01'),   -- Cosne-Cours-sur-Loire-Nord -- décret du 23 janvier 1985
  (192, '5816', 'Nevers-Centre', '1973-09-23', '1999-01-01'),   -- Nevers-Centre -- décret 73-817 art. 1er
  (192, '5828', 'Nevers-Nord', '1973-09-23', '1999-01-01'),   -- Nevers-Nord -- décret 73-817 art. 1er
  (192, '5829', 'Nevers-Rural', '1973-09-23', '1985-03-10'),   -- Nevers-Rural -- décret 73-817 art. 1er
  (192, '5829', 'Nevers-Est', '1985-03-10', '1999-01-01'),   -- Nevers-Est -- décret du 23 janvier 1985 (Nevers-Rural renommé)
  (192, '5830', 'Nevers-Sud', '1973-09-23', '1999-01-01'),   -- Nevers-Sud -- décret 73-817 art. 1er
  (195, '5957', 'Seclin-Sud', '1992-03-22', '1999-01-01'),   -- Seclin-Sud -- décret 91-216 art. 2
  (195, '5978', 'Seclin-Nord', '1992-03-22', '1999-01-01'),   -- Seclin-Nord -- décret 91-216 art. 2
  (196, '6009', 'Compiègne-Nord', '1973-09-23', '1999-01-01'),   -- Compiègne-Nord -- décret 73-668
  (196, '6037', 'Compiègne-Sud-Est', '1982-03-14', '1999-01-01'),   -- Compiègne-Sud-Est -- décret 82-63
  (196, '6041', 'Compiègne-Sud-Ouest', '1982-03-14', '1999-01-01'),   -- Compiègne-Sud-Ouest -- décret 82-63
  (201, '6258', 'Arras-Ouest', '1982-03-14', '1999-01-01'),   -- Arras-Ouest -- décret 82-35 art. 1er
  (202, '6212', 'Béthune-Nord', '1973-09-23', '1999-01-01'),   -- Béthune-Nord -- décret 73-818 art. 1er
  (202, '6253', 'Béthune-Sud', '1973-09-23', '1999-01-01'),   -- Béthune-Sud -- décret 73-818 art. 1er
  (202, '6270', 'Béthune-Est', '1992-03-22', '1999-01-01'),   -- Béthune-Est -- décret 91-216 art. 10
  (204, '6216', 'Calais-Centre', '1973-09-23', '1999-01-01'),   -- Calais-Centre -- décret 73-818 art. 2
  (204, '6254', 'Calais-Est', '1973-09-23', '1999-01-01'),   -- Calais-Est -- décret 73-818 art. 2
  (204, '6266', 'Calais-Sud-Est', '1985-03-10', '1999-01-01'),   -- Calais-Sud-Est -- décret 84-1236 art. 7
  (206, '6232', 'Liévin-Nord', '1982-03-14', '1999-01-01'),   -- Liévin-Nord -- décret 82-35 art. 2
  (206, '6260', 'Liévin-Sud', '1982-03-14', '1999-01-01'),   -- Liévin-Sud -- décret 82-35 art. 2
  (211, '6512', 'Lourdes-Est', '1973-09-23', '1999-01-01'),   -- Lourdes-Est -- décret 73-729 (en sus de l'entrée : 6512 porte « Lourdes » par unit.nom)
  (212, '6828', 'Colmar-Sud', '1958-04-20', '1999-01-01'),   -- Colmar-Sud -- décret du 26 février 1958 (unit.nom « Delle »)
  (212, '6804', 'Colmar-Nord', '1958-04-20', '1999-01-01'),   -- Colmar-Nord -- décret du 26 février 1958 (en sus de l'entrée)
  (213, '6829', 'Mulhouse-Est', '1958-04-20', '1999-01-01'),   -- Mulhouse-Est -- décret du 26 février 1958 (unit.nom « Fontaine »)
  (213, '6830', 'Mulhouse-Ouest', '1958-04-20', '1999-01-01'),   -- Mulhouse-Ouest -- décret du 26 février 1958 (unit.nom « Giromagny »)
  (216, '7026', 'Vesoul-Est', '1973-09-23', '1999-01-01'),   -- Vesoul-Est -- décret 73-672 (en sus)
  (216, '7011', 'Héricourt-Ouest', '1985-03-10', '1999-01-01'),   -- Héricourt-Ouest -- décret 85-150 art. 2 (en sus)
  (216, '7013', 'Lure-Sud', '1985-03-10', '1999-01-01'),   -- Lure-Sud -- décret 85-150 art. 3 (en sus)
  (217, '7101', 'Autun-Nord', '1973-09-23', '1999-01-01'),   -- Autun-Nord -- décret 73-769 (en sus)
  (217, '7114', 'Creusot-Est', '1973-09-23', '1999-01-01'),   -- Creusot-Est -- décret 73-769 (en sus)
  (217, '7131', 'Montceau-les-Mines-Nord', '1973-09-23', '1999-01-01'),   -- Montceau-les-Mines-Nord -- décret 73-769 (en sus)
  (219, '7305', 'Albertville-Nord', '1973-09-23', '1999-01-01'),   -- Albertville-Nord -- décret 73-770 (en sus)
  (220, '7403', 'Annecy-Centre', '1973-09-23', '1999-01-01'),   -- Annecy-Centre -- décret 73-820 (unit.nom « Annecy-Nord »)
  (220, '7404', 'Annecy-Nord-Est', '1973-09-23', '1999-01-01'),   -- Annecy-Nord-Est -- décret 73-820 (unit.nom « Annecy-Sud »)
  (221, '7405', 'Annemasse-Nord', '1973-09-23', '1999-01-01'),   -- Annemasse-Nord -- décret 73-820 (en sus)
  (222, '7614', 'Dieppe-Est', '1982-03-14', '1999-01-01'),   -- Dieppe-Est -- décret 82-97 art. 11 (en sus)
  (222, '7651', 'Sotteville-lès-Rouen-Est', '1982-03-14', '1999-01-01'),   -- Sotteville-lès-Rouen-Est -- décret 82-97 art. 1er (en sus)
  (225, '8108', 'Castres-Est', '1973-09-23', '1999-01-01'),   -- Castres-Est -- décret 73-675 (en sus)
  (225, '8119', 'Mazamet-Nord-Est', '1973-09-23', '1999-01-01'),   -- Mazamet-Nord-Est -- décret 73-675 (en sus)
  (225, '8137', 'Albi-Nord', '1973-09-23', '1985-03-10'),   -- Albi-Nord -- décret 73-675 (renommé Albi-Nord-Ouest par 84-1238)
  (225, '8102', 'Albi-Centre', '1973-09-23', '1999-01-01'),   -- Albi-Centre -- décret 73-675
  (226, '8215', 'Montauban-I', '1973-09-23', '1999-01-01'),   -- Montauban-I -- décret 73-676 (Lamothe-Capdeville, Villemade) ; 91-220
  (226, '8216', 'Montauban-II', '1973-09-23', '1999-01-01'),   -- Montauban-II -- décret 73-676 (Léojac) ; 91-220
  (227, '8315', 'Hyères-Est', '1998-03-15', '1999-01-01'),   -- Hyères-Est -- décret 97-21
  (229, '8603', 'Châtellerault-Nord', '1973-09-23', '1999-01-01'),   -- Châtellerault-Nord -- décret 73-677 (l'entrée dit 1982-1999 ; le nom vaut dès 1973)
  (230, '8724', 'Saint-Junien-Est', '1973-09-23', '1999-01-01'),   -- Saint-Junien-Est -- décret 73-821 (l'entrée dit 1988-1999 ; le nom vaut dès 1973)
  (231, '8812', 'Épinal-Est', '1973-09-23', '1999-01-01'),   -- Épinal-Est -- décret du 13 juillet 1973 art. 2 (l'entrée dit 1982-1999)
  (232, '8831', 'Saint-Dié-Ouest', '1982-03-14', '1999-01-01'),   -- Saint-Dié-Ouest -- décret 82-37 (unit.nom « Saales »)
  (232, '8824', 'Saint-Dié-Est', '1982-03-14', '1999-01-01'),   -- Saint-Dié-Est -- décret 82-37
  (233, '9106', 'Corbeil-Essonnes', '1976-03-07', '1985-03-10'),   -- Corbeil-Essonnes -- décret du 23 janvier 1985 (« canton de Corbeil-Essonnes » avant renommage ; en sus)
  (233, '9110', 'Évry', '1976-03-07', '1985-03-10'),   -- Évry -- décret du 23 janvier 1985 (« canton de Évry » avant renommage ; en sus)
  (233, '9115', 'Massy', '1976-03-07', '1985-03-10'),   -- Massy -- décret du 23 janvier 1985 (« canton de Massy » avant renommage ; en sus)
  (235, '9214', 'Colombes-Nord', '1968-01-01', '1985-03-10'),   -- Colombes-Nord -- décret du 20 juillet 1967 (renommé Nord-Ouest par 84-1241)
  (239, '9229', 'Nanterre-Sud', '1968-01-01', '1985-03-10'),   -- Nanterre-Sud -- décret du 20 juillet 1967 (renommé Sud-Est par 84-1241 ; en sus)
  (257, '9512', 'Garges-lès-Gonesse', '1968-01-01', '1985-03-10'),   -- Garges-lès-Gonesse -- nom du canton avant 85-153 (Est/Ouest) ; aucune unit_version de 9512 avant 1999
  (258, '6430', 'Pau-Centre', '1982-03-14', '1999-01-01'),   -- Pau-Centre -- décret 82-95 ; aucune unit_version de 6430 sur la période
  (258, '6431', 'Pau-Est', '1982-03-14', '1999-01-01'),   -- Pau-Est -- décret 82-95 ; aucune unit_version de 6431 sur la période
  (258, '6446', 'Jurançon', '1982-03-14', '1999-01-01'),   -- Jurançon -- décret 82-95 ; aucune unit_version de 6446 sur la période
  (258, '6447', 'Pau-Sud', '1982-03-14', '1999-01-01'),   -- Pau-Sud -- décret 82-95 ; aucune unit_version de 6447 sur la période
  (258, '6448', 'Pau-Ouest', '1982-03-14', '1999-01-01'),   -- Pau-Ouest -- décret 82-95 ; aucune unit_version de 6448 sur la période
  (258, '6449', 'Pau-Nord', '1982-03-14', '1999-01-01'),   -- Pau-Nord -- décret 82-95 ; aucune unit_version de 6449 sur la période
  (262, '6727', 'Strasbourg  1er Canton', '1973-09-23', '1999-01-01'),   -- Strasbourg  1er Canton -- décret du 22/01/1962 (cantons 1 à 8), graphie de la version 1999 ; 1964-1973 attend le régime de 1962
  (262, '6728', 'Strasbourg  2e  Canton', '1973-09-23', '1999-01-01'),   -- Strasbourg  2e  Canton -- décret du 22/01/1962 (cantons 1 à 8), graphie de la version 1999 ; 1964-1973 attend le régime de 1962
  (262, '6729', 'Strasbourg  3e  Canton', '1973-09-23', '1999-01-01'),   -- Strasbourg  3e  Canton -- décret du 22/01/1962 (cantons 1 à 8), graphie de la version 1999 ; 1964-1973 attend le régime de 1962
  (262, '6730', 'Strasbourg  4e  Canton', '1973-09-23', '1999-01-01'),   -- Strasbourg  4e  Canton -- décret du 22/01/1962 (cantons 1 à 8), graphie de la version 1999 ; 1964-1973 attend le régime de 1962
  (264, '9001', 'Belfort-Centre', '1967-09-24', '1999-01-01');   -- Belfort-Centre -- décret du 10/08/1967 puis 82-85 ; les communes rurales quittent 9001 le 1967-09-24 ; aucune unit_version de 9001 sur la période

CREATE TEMP TABLE t144_nomborne_v (par int, unit_id text, du_avant date, au_avant date, du date, au date);
INSERT INTO t144_nomborne_v VALUES
  (62, 'C42-Saint-Étienne-Est', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09'),   -- Saint-Étienne-Est -- unité vide après le 1860-05-09
  (62, 'C42-Saint-Étienne-Ouest', '1815-01-01', '1863-01-01', '1815-01-01', '1860-05-09');   -- Saint-Étienne-Ouest -- idem

CREATE TEMP TABLE t144_nomborne AS
SELECT b.par, v.unit_version_id, v.unit_id, v.nom, v.valid_from, v.valid_to, b.du, b.au
FROM   t144_nomborne_v b
JOIN   unit_version v ON v.unit_id = b.unit_id AND v.valid_from = b.du_avant AND v.valid_to = b.au_avant;

\echo ''
-- Une pose dont un BOUT est déjà porté au MÊME canton est raccourcie
-- (`rogne_poses`, socle.sql § 03, 19 décembre 2026 — même cause que dans `112`).
DROP TABLE IF EXISTS t144_rogne;
CREATE TEMP TABLE t144_rogne AS SELECT * FROM rogne_poses('t144_pose', 'p144_trace');
\echo '=== 0 bis. Poses dont un bout est déjà porté, au même canton (raccourcies) ==='
SELECT * FROM t144_rogne;
\echo ''
\echo '=== 1. Ce qui sera fait, par entrée ==='
SELECT par, 'change d unité' AS quoi, count(*) AS lignes, min(valid_from) AS du, max(valid_to) AS au
FROM t144_unite GROUP BY 1
UNION ALL SELECT par, 'retiré', count(*), min(valid_from), max(valid_to) FROM t144_retire GROUP BY 1
UNION ALL SELECT par, 'borne', count(*), min(du), max(au) FROM t144_borne GROUP BY 1
UNION ALL SELECT par, 'posé', count(*), min(du), max(au) FROM t144_pose GROUP BY 1
UNION ALL SELECT par, 'nom', count(*), min(du), max(au) FROM t144_nom GROUP BY 1
UNION ALL SELECT par, 'nom borné', count(*), min(du), max(au) FROM t144_nomborne GROUP BY 1
ORDER BY 1, 2;

-- ---------------------------------------------------------------------------
-- 5. Garde-fous — évalués à blanc comme sous `appliquer`
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p144_trace) THEN
        RAISE NOTICE 'Trace non vide : passage à blanc sur une base déjà corrigée, garde-fous sautés.';
        RETURN;
    END IF;

    SELECT count(*) INTO n FROM t144_unite;
    IF n <> 174 THEN RAISE EXCEPTION 'UNITÉ : % ligne(s) trouvées, 174 attendues.', n; END IF;
    SELECT count(*) INTO n FROM t144_retire_v r
     WHERE NOT EXISTS (SELECT 1 FROM t144_retire t WHERE t.atom_id = r.atom_id AND t.unit_id = r.unit_id
                          AND daterange(t.valid_from, t.valid_to, '[)') <@ daterange(r.du, r.au, '[)'));
    IF n > 0 THEN RAISE EXCEPTION 'RETRAIT : % retrait(s) sans ligne en base.', n; END IF;
    SELECT count(*) INTO n FROM t144_borne;
    IF n + (SELECT count(*) FROM t144_borne_deja) <> 51 THEN
        RAISE EXCEPTION 'BORNE : % ligne(s) trouvées et % déjà bornée(s), 51 attendues.',
                        n, (SELECT count(*) FROM t144_borne_deja);
    END IF;
    SELECT count(*) INTO n FROM t144_nomborne;
    IF n <> 2 THEN RAISE EXCEPTION 'NOM BORNÉ : % version(s) trouvées, 2 attendues.', n; END IF;

    SELECT count(*) INTO n FROM t144_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % atome(s) inconnus.', n; END IF;
    SELECT count(*) INTO n FROM (SELECT unit_id FROM t144_pose UNION ALL SELECT apres FROM t144_unite_v) p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % unité(s) inconnues.', n; END IF;
    -- Une fraction porte le code de son canton : `X#NNNN` ne va que dans NNNN.
    SELECT count(*) INTO n FROM (SELECT atom_id, unit_id FROM t144_pose
                                 UNION ALL SELECT atom_id, apres FROM t144_unite_v) p
     WHERE p.atom_id LIKE '%#%' AND split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) hors de leur canton.', n; END IF;
    -- Les poses ne se recouvrent pas entre elles…
    SELECT count(*) INTO n FROM t144_pose a JOIN t144_pose b
        ON a.atom_id = b.atom_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % paire(s) de poses se recouvrent.', n; END IF;
    -- … et la période de chacune doit être libre, hors ce qui va être retiré
    -- ou borné hors de la période.
    SELECT count(*) INTO n FROM t144_pose p
      JOIN membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                       AND m.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t144_retire r WHERE r.membership_id = m.membership_id)
       AND NOT EXISTS (SELECT 1 FROM t144_borne b WHERE b.membership_id = m.membership_id
                          AND daterange(b.du, b.au, '[)') * daterange(p.du, p.au, '[)') = 'empty');
    IF n > 0 THEN
        RAISE EXCEPTION 'POSE : % appartenance(s) occupent déjà une période à poser '
                        '(voir la requête 2 ci-dessous).', n;
    END IF;
    -- Chaque pose doit TOUCHER une période existante du même atome, ou une
    -- autre pose, ou une borne : on comble un trou, on ne pose pas une île.
    SELECT count(*) INTO n FROM t144_pose p
     WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND (m.valid_to = p.du OR m.valid_from = p.au)
                          AND NOT EXISTS (SELECT 1 FROM t144_retire r WHERE r.membership_id = m.membership_id))
       AND NOT EXISTS (SELECT 1 FROM t144_pose q WHERE q.atom_id = p.atom_id
                          AND (q.au = p.du OR q.du = p.au))
       AND NOT EXISTS (SELECT 1 FROM t144_borne b WHERE b.atom_id = split_part(p.atom_id, '#', 1)
                          AND (b.au = p.du OR b.du = p.au))
       AND NOT EXISTS (SELECT 1 FROM t144_borne b WHERE b.atom_id = p.atom_id
                          AND (b.au = p.du OR b.du = p.au));
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % période(s) isolées, sans voisine (requête 3).', n; END IF;

    SELECT count(*) INTO n FROM t144_nom p
      JOIN unit_version v ON v.unit_id = p.unit_id AND v.periode && daterange(p.du, p.au, '[)')
     WHERE NOT EXISTS (SELECT 1 FROM t144_nomborne b WHERE b.unit_version_id = v.unit_version_id
                          AND daterange(b.du, b.au, '[)') * daterange(p.du, p.au, '[)') = 'empty');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % version(s) d''unité occupent déjà la période.', n; END IF;
    SELECT count(*) INTO n FROM t144_nom a JOIN t144_nom b
        ON a.unit_id = b.unit_id AND a.ctid < b.ctid
       AND daterange(a.du, a.au, '[)') && daterange(b.du, b.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % paire(s) de noms se recouvrent.', n; END IF;
    SELECT count(*) INTO n FROM t144_nom p WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'NOMS : % unité(s) inconnues.', n; END IF;
    -- 479 poses écrites ici ; celles que la base portait déjà entièrement au
    -- même canton ont été retirées par `rogne_poses` (§ 0 bis).
    SELECT count(*) INTO n FROM t144_pose;
    IF n + (SELECT count(*) FROM t144_rogne WHERE du_neuf IS NULL) <> 479 THEN
        RAISE EXCEPTION 'POSE : % ligne(s) et % retirée(s), 479 attendues.',
                        n, (SELECT count(*) FROM t144_rogne WHERE du_neuf IS NULL);
    END IF;
    SELECT count(*) INTO n FROM t144_nom;
    IF n <> 188 THEN RAISE EXCEPTION 'NOMS : % ligne(s), 188 attendues.', n; END IF;
END $$;

\echo ''
\echo '=== 2. Périodes à poser déjà occupées (attendu : aucune ligne au premier passage) ==='
SELECT p.par, p.atom_id, p.unit_id AS pose, p.du, p.au, m.unit_id AS en_base, m.periode
FROM   t144_pose p
JOIN   membership m ON m.atom_id = p.atom_id AND m.niveau = 'canton'
                   AND m.periode && daterange(p.du, p.au, '[)')
WHERE  NOT EXISTS (SELECT 1 FROM p144_trace t
                    WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text)
  AND  NOT EXISTS (SELECT 1 FROM t144_retire r WHERE r.membership_id = m.membership_id)
  AND  NOT EXISTS (SELECT 1 FROM t144_borne b WHERE b.membership_id = m.membership_id
                      AND daterange(b.du, b.au, '[)') * daterange(p.du, p.au, '[)') = 'empty')
ORDER  BY 1, 2;

\echo ''
\echo '=== 3. Poses isolées (attendu : aucune ligne) ==='
SELECT p.* FROM t144_pose p
 WHERE NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                      AND (m.valid_to = p.du OR m.valid_from = p.au))
   AND NOT EXISTS (SELECT 1 FROM t144_pose q WHERE q.atom_id = p.atom_id AND (q.au = p.du OR q.du = p.au))
   AND NOT EXISTS (SELECT 1 FROM t144_borne b WHERE b.atom_id IN (p.atom_id, split_part(p.atom_id, '#', 1))
                      AND (b.au = p.du OR b.du = p.au))
 ORDER BY 1, 2;

\if :{?appliquer}
-- ---------------------------------------------------------------------------
-- 6. Écrire
-- ---------------------------------------------------------------------------
INSERT INTO p144_trace (quoi, cle, avant)
SELECT 'membership_unite', membership_id::text, avant FROM t144_unite;
UPDATE membership m SET unit_id = u.apres FROM t144_unite u
 WHERE u.membership_id = m.membership_id;

INSERT INTO p144_trace (quoi, cle, avant)
SELECT 'membership_retire', membership_id::text,
       atom_id || '|' || unit_id || '|' || valid_from || '|' || valid_to
FROM   t144_retire;
DELETE FROM membership m USING t144_retire r WHERE r.membership_id = m.membership_id;

INSERT INTO p144_trace (quoi, cle, avant)
SELECT 'membership_borne', membership_id::text, valid_from || '|' || valid_to FROM t144_borne;
UPDATE membership m SET valid_from = b.du, valid_to = b.au FROM t144_borne b
 WHERE b.membership_id = m.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t144_pose
    RETURNING membership_id
)
INSERT INTO p144_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;

INSERT INTO p144_trace (quoi, cle, avant)
SELECT 'unit_version_borne', unit_version_id::text, valid_from || '|' || valid_to FROM t144_nomborne;
UPDATE unit_version v SET valid_from = b.du, valid_to = b.au FROM t144_nomborne b
 WHERE b.unit_version_id = v.unit_version_id;

WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t144_nom
    RETURNING unit_version_id
)
INSERT INTO p144_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;

ANALYZE membership;

\echo ''
\echo '=== 3 bis. Écrit ==='
SELECT quoi, count(*) FROM p144_trace GROUP BY 1 ORDER BY 1;
\endif

-- ---------------------------------------------------------------------------
-- 7. Recette, lue depuis le modèle
-- ---------------------------------------------------------------------------
\echo ''
\echo '=== 4. Recette : chaque canton du lot au milieu de chaque période posée ==='
WITH dates AS (
    SELECT DISTINCT par, unit_id, (du + (au - du) / 2) AS d FROM t144_pose
)
SELECT d.par, d.d AS a_la_date, d.unit_id, coalesce(v.nom, u.nom) AS canton,
       count(m.*) FILTER (WHERE m.atom_id NOT LIKE '%#%') AS communes,
       string_agg(m.atom_id, ' ' ORDER BY m.atom_id) FILTER (WHERE m.atom_id LIKE '%#%') AS fractions
FROM   dates d
JOIN   unit u ON u.unit_id = d.unit_id AND u.niveau = 'canton'
LEFT   JOIN unit_version v ON v.unit_id = d.unit_id AND v.periode @> d.d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.unit_id = d.unit_id AND m.periode @> d.d
GROUP  BY 1, 2, 3, 4 ORDER BY 1, 3, 2;

\echo ''
\echo '=== 5. Une ville ne doit jamais avoir à la fois son atome entier et ses fractions ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = 'canton' AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN (SELECT DISTINCT split_part(atom_id, '#', 1) FROM t144_pose);
-- Attendu après application : aucune ligne.

\if :{?appliquer}
\echo ''
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 144
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 152 — ancien 152_lens_lievin_houdain_1941_1968.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e152
-- ============================================================================
-- histgis — villes.sql § 152 : les communes du bassin de
--           Lens restées sans canton de 1941 ou 1955 à 1968
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=152 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=152 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=152 -f sql/villes.sql
--
-- LES SOURCES, lues le 29 novembre 2026 :
--   décret du 28 juin 1949 (`cog1954/tableau_a_1954.csv`, `cantons/
--     chronologie_cantonale.csv` l. 531) : « TCL Lens-Ouest -> Liévin » —
--     l'unité 6232, nommée Lens-Ouest en base, est le canton de LIÉVIN ;
--   recensement de 1954 (`c54_src`, nomenclature `cog1954/
--     nomenclature_brute_1954.csv` : « Liévin (1) ... 2 32 ») : canton 32 =
--     Liévin, Aix-Noulette, Angres, Bully, Grenay, Loos, Mazingarbe ; canton 28
--     (Houdain) avec Gouy-Servins et Servins ;
--   ordonnance n° 58-945 (JO du 14 octobre 1958) : les cantons de « Lens » et
--     de « Liévin », et Bouvigny-Boyeffles, Hersin-Coupigny, Sains-en-Gohelle,
--     Servins, Gouy-Servins parmi les communes du canton de Houdain (10e) ;
--   décret n° 62-5 du 10 janvier 1962 (JO du 11, `jorf_txt/
--     JORF_19620111_8_col.txt` l. 598 sq.) : « Les communes qui forment
--     actuellement les cantons de Carvin, Houdain, Lens et Liévin [...] sont
--     réparties en neuf cantons » ; Liévin-Nord-Ouest = « la partie de la
--     commune de Liévin située au Nord-Ouest [...] Et les communes de
--     Bully-les-Mines, Aix-Noulette, Bouvigny-Boyeffles, Hersin-Coupigny,
--     Sains-en-Gohelle, Servins et Gouy-en-Gohelle » ; Liévin-Nord, la partie
--     Nord-Est de Liévin avec Angres, Mazingarbe, Grenay, Nœux ; Lens divisée
--     entre Lens-Est, Lens-Nord-Est et Lens-Nord-Ouest. Effet au renouvellement
--     de 1964-03-08 (convention de `145`) ;
--   chronologie, 29 septembre 1975 : « Liévin-N.O. devient Bully-les-Mines »
--     — l'unité 6251 (Bully-les-Mines, en base dès 1968) EST Liévin-Nord-Ouest.
--
-- LES TROUS (base du 29 novembre 2026) :
--   Liévin (19510) : aucun canton de 1941 à 1968 ;
--   Aix-Noulette, Bully-les-Mines : aucun de 1955 à 1968 (le recensement de
--     1954 les a, mais la passe `c54` ne les a pas rattachés) ;
--   Bouvigny-Boyeffles, Gouy-Servins, Hersin-Coupigny, Sains-en-Gohelle,
--     Servins : aucun de 1955 à 1968 ;
--   Lens, fraction ouest (19196#6232) : coupée de 1904 au 1949-06-28
--     (`cartes/coupes_ville.csv`, 62498-1), sans canton de 1941 à 1949 ;
--   Lens #6249 et #6250, Liévin #6232 et #6251 : sans canton de 1964 à 1968.
--
-- LE GESTE (on ne pose que là où l'atome n'a aucun canton) :
--   Liévin entier        6232 [1941-01-01, 1964-03-08)
--   Lens #6232           6232 [1941-01-01, 1949-06-28)
--   Aix, Bully           6232 [1955-01-01, 1964-03-08), puis 6251 jusqu'en 1968
--   Bouvigny, Gouy, Hersin, Sains, Servins
--                        6228 [1955-01-01, 1964-03-08), puis 6251 jusqu'en 1968
--   Liévin #6232 → 6232, #6251 → 6251, Lens #6249 → 6249, #6250 → 6250
--                        [1964-03-08, 1968-01-01)
-- Lens entre 1949 et 1964 reste porté par la fraction #6231 (les fractions
-- ont la géométrie de la commune entière ; la coupe de 1964 en trois, et
-- celle de Liévin en deux, restent à tracer : les rues sont dans 62-5).
-- Les circonscriptions de ces communes sont posées par `153`.
--
-- Réversible : `p152_trace`. Rejouable. Après `151`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p152_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p152_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p152_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p152_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t152_voulu;
CREATE TEMP TABLE t152_voulu (atom_id text, unit_id text, du date, au date, motif text);
INSERT INTO t152_voulu VALUES
('19510',      '6232', '1941-01-01', '1964-03-08', 'Liévin, chef-lieu (1949) du canton 6232'),
('19196#6232', '6232', '1941-01-01', '1949-06-28', 'Lens, partie ouest (coupe 62498-1)'),
('326',        '6232', '1955-01-01', '1964-03-08', 'Aix-Noulette, canton 32 en 1954'),
('6276',       '6232', '1955-01-01', '1964-03-08', 'Bully-les-Mines, canton 32 en 1954'),
('5521',       '6228', '1955-01-01', '1964-03-08', 'Bouvigny-Boyeffles, Houdain (58-945, 62-5)'),
('15876',      '6228', '1955-01-01', '1964-03-08', 'Gouy-Servins, Houdain (1954, 58-945)'),
('17062',      '6228', '1955-01-01', '1964-03-08', 'Hersin-Coupigny, Houdain (58-945, 62-5)'),
('30208',      '6228', '1955-01-01', '1964-03-08', 'Sains-en-Gohelle, Houdain (58-945, 62-5)'),
('36215',      '6228', '1955-01-01', '1964-03-08', 'Servins, Houdain (1954, 58-945)'),
('326',        '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('6276',       '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('5521',       '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('15876',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('17062',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('30208',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('36215',      '6251', '1964-03-08', '1968-01-01', 'Liévin-Nord-Ouest (62-5)'),
('19510#6251', '6251', '1964-03-08', '1968-01-01', 'Liévin, partie nord-ouest (62-5)'),
('19510#6232', '6232', '1964-03-08', '1968-01-01', 'Liévin, partie nord-est = Liévin-Nord (62-5)'),
('19196#6249', '6249', '1964-03-08', '1968-01-01', 'Lens, partie nord-est (62-5)'),
('19196#6250', '6250', '1964-03-08', '1968-01-01', 'Lens, partie nord-ouest (62-5)');

DROP TABLE IF EXISTS t152_pose;
CREATE TEMP TABLE t152_pose AS
SELECT v.atom_id, v.unit_id, v.motif, daterange(v.du, v.au) AS voulu, r AS periode
FROM   t152_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = 'canton'),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(v.atom_id) INTO n, ex FROM t152_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = v.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(v.unit_id) INTO n, ex FROM t152_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = v.unit_id AND u.niveau = 'canton');
    IF n > 0 THEN RAISE EXCEPTION 'CANTON INTROUVABLE : %', ex; END IF;
    -- avant correction, chaque intervalle voulu doit être un trou ENTIER
    IF NOT EXISTS (SELECT 1 FROM p152_trace) THEN
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t152_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t152_pose p WHERE p.atom_id = v.atom_id
                            AND p.unit_id = v.unit_id AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT atom_id, unit_id, lower(periode) AS du, upper(periode) AS au, motif
FROM   t152_pose WHERE NOT isempty(periode) ORDER BY unit_id, atom_id, du;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', lower(periode), upper(periode) FROM t152_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p152_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p152_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : communes des quatre cantons de 62-5 sans canton (attendu : rien)'
SELECT d.jour, a.atom_id, a.insee_geofla
FROM   (VALUES (DATE '1950-01-01'), (DATE '1960-01-01'), (DATE '1965-01-01')) d(jour)
CROSS  JOIN atom a
WHERE  a.atom_id IN ('19510', '326', '6276', '5521', '15876', '17062', '30208', '36215')
  AND  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id
                    AND m.niveau = 'canton' AND m.periode @> d.jour)
  AND  NOT (a.atom_id = '19510' AND d.jour = DATE '1965-01-01')
ORDER  BY 1, 2;
\echo '=== Recette : Liévin-Nord-Ouest (6251) au 1965-01-01 (attendu : 8 atomes)'
SELECT count(*) AS atomes, string_agg(a.insee_geofla, ' ' ORDER BY a.insee_geofla) AS insee
FROM   membership m JOIN atom a USING (atom_id)
WHERE  m.unit_id = '6251' AND m.niveau = 'canton' AND m.periode @> DATE '1965-01-01';

\endif
-- fin du § 152
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 164 — ancien 164_grenoble_1973_senneville.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e164
-- ============================================================================
-- histgis — villes.sql § 164 : Grenoble-IV, V, VI hors de la
--           5e circonscription de l'Isère (1973-1986) ; Senneville-sur-Fécamp
--           sans canton de 1941 à 1992
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=164 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=164 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=164 -f sql/villes.sql
--
-- GRENOBLE (constat du 30 novembre 2026). `159` (circonscription unique de la
-- commune par régime) a posé 38-05@1973 sur 16147#3848 (Grenoble-IV), #3849
-- (V) et #3857 (VI, 1985) : la seule circonscription de Grenoble qu'il ait
-- vue sous le régime de 1973 était celle de la fraction fantôme 16147#3815
-- (« Heyrieux », sans aucun canton : retirée par `144`, mais `137` lui avait
-- posé 38-05@1958 puis 38-05@1973 de 1968 au 1973-09-23). Or la ville n'est
-- dans la 5e à aucune date : l'ordonnance 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241.txt` l. 985-995) met Grenoble-Est en 1re,
-- Grenoble-Sud en 2e, Grenoble-Nord en 4e, et la loi 72-522 ne touche que
-- les 5e, 6e et 7e (`circo/loi_72_522_ocr.txt`).
--   Les trois circonscriptions fantômes de #3815 sont retirées.
--   Le décret 73-766 (« en remplacement des cantons de Grenoble-Est,
--   Grenoble-Nord et Grenoble-Sud ») ne dit pas d'où vient chaque nouveau
--   canton, et les limites de 1801-1973 ne sont pas tracées. Rattachement
--   GÉOGRAPHIQUE, À CONFIRMER (Gaudillère, planche Isère 1973) :
--     V  (#3849) : touche Saint-Martin-le-Vinoux (2 520 m) et Saint-Égrève,
--        communes de Grenoble-Nord, et aucune de l'Est ni du Sud → 4e ;
--     VI (#3857) : touche Échirolles (1 733 m), commune de Grenoble-Sud → 2e ;
--     IV (#3848) : enclavé, entre II (2 049 m, 4e par `161`), V (1 675 m)
--        et III (1 034 m, 2e) → 4e.
--
-- SENNEVILLE-SUR-FÉCAMP (76670, atome 35999). Valmont (7653) jusqu'en 1941,
-- Fécamp (7621) dès 1992, rien entre les deux, donc aucune circonscription de
-- 1958 à 1986. Le recensement de 1954 (`cog1954/ocr_brut/p0774.txt` l. 24 et
-- note l. 70) : « 2 21 | Senneville-sur-Fécamp (1) » et « Par décret du 24 août
-- 1953, la commune de Senneville-sur-Fécamp, qui était rattachée au canton de
-- Valmont, est désormais rattachée au canton de Fécamp ». Effet au jalon de la
-- passe `c54` (1955-01-01), avant les cantonales d'avril 1955, premier scrutin
-- après la signature :
--     Valmont 7653 [1941-01-01, 1955-01-01) ; Fécamp 7621 [1955-01-01, 1992-03-22) ;
--     L7601@1945 [1945-01-01, 1958-01-01) (liste départementale) ;
--     76-05@1958 [1958-01-01, 1986-11-24) (Fécamp, 5e de 58-945, règle de `113`).
--
-- Réversible : `p164_trace`. Rejouable. Après `163`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p164_trace (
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
DELETE FROM membership m USING p164_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p164_trace WHERE quoi = 'ancien';
TRUNCATE p164_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p164_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- ce qui est retiré : toute circonscription de la 5e sur une fraction de Grenoble
DROP TABLE IF EXISTS t164_retire;
CREATE TEMP TABLE t164_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  m.atom_id LIKE '16147#%' AND m.niveau = 'circo'
  AND  m.unit_id IN ('38-05@1958', '38-05@1973');

DROP TABLE IF EXISTS t164_voulu;
CREATE TEMP TABLE t164_voulu (atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t164_voulu VALUES
('16147#3848', '38-04@1973', 'circo',  '1973-09-23', '1986-11-24', 'Grenoble-IV, enclavé entre II et V (4e) — à confirmer'),
('16147#3849', '38-04@1973', 'circo',  '1973-09-23', '1986-11-24', 'Grenoble-V, voisin des communes de Grenoble-Nord — à confirmer'),
('16147#3857', '38-02@1973', 'circo',  '1985-03-10', '1986-11-24', 'Grenoble-VI, voisin d''Échirolles (Grenoble-Sud) — à confirmer'),
('35999',      '7653',       'canton', '1941-01-01', '1955-01-01', 'Senneville, Valmont jusqu''au décret du 24 août 1953'),
('35999',      '7621',       'canton', '1955-01-01', '1992-03-22', 'Senneville, Fécamp (décret du 24 août 1953, recensement de 1954)'),
('35999',      'L7601@1945', 'circo',  '1945-01-01', '1958-01-01', 'Senneville, liste départementale'),
('35999',      '76-05@1958', 'circo',  '1958-01-01', '1986-11-24', 'Senneville, canton de Fécamp (5e de 58-945)');

-- on ne pose que dans les trous (après retrait des lignes de t164_retire)
DROP TABLE IF EXISTS t164_pose;
CREATE TEMP TABLE t164_pose AS
SELECT v.atom_id, v.unit_id, v.niveau, v.motif, r AS periode
FROM   t164_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = v.niveau
                             AND m.membership_id NOT IN (SELECT membership_id FROM t164_retire)),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(v.unit_id) INTO n, ex FROM t164_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = v.unit_id AND u.niveau = v.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(v.atom_id) INTO n, ex FROM t164_voulu v
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = v.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p164_trace) THEN
        IF (SELECT count(*) FROM t164_retire) <> 6 THEN
            RAISE EXCEPTION 'ATTENDU : 6 lignes de la 5e sur Grenoble (3 de #3815, 3 de IV, V, VI), trouvé %',
                (SELECT count(*) FROM t164_retire);
        END IF;
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t164_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t164_pose p WHERE p.atom_id = v.atom_id AND p.unit_id = v.unit_id
                            AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, valid_from AS du, valid_to AS au, NULL AS motif FROM t164_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, lower(periode), upper(periode), motif FROM t164_pose WHERE NOT isempty(periode)
ORDER BY 1 DESC, 2, 4;

\if :{?appliquer}
INSERT INTO p164_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t164_retire;
DELETE FROM membership m USING t164_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t164_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p164_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p164_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : circonscriptions de Grenoble, 1958-1986 (attendu : 38-01, 02, 04 seulement)'
SELECT DISTINCT m.unit_id FROM membership m
WHERE  m.atom_id LIKE '16147%' AND m.niveau = 'circo' AND m.periode && daterange('1958-01-01', '1986-11-24')
ORDER  BY 1;
\echo '=== Recette : Senneville-sur-Fécamp, canton et circonscription aux jalons (attendu : 4 lignes pleines)'
SELECT d.jour,
       (SELECT unit_id FROM membership WHERE atom_id = '35999' AND niveau = 'canton' AND periode @> d.jour) AS canton,
       (SELECT unit_id FROM membership WHERE atom_id = '35999' AND niveau = 'circo'  AND periode @> d.jour) AS circo
FROM   (VALUES (DATE '1950-01-01'), (DATE '1960-01-01'), (DATE '1975-01-01'), (DATE '1990-01-01')) d(jour);

\endif
-- fin du § 164
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 167 — ancien 167_villes_lot_5.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e167
-- ============================================================================
-- histgis — villes.sql § 167 : Dunkerque, Saint-Omer, Sens, Auxerre
--           (a_inscrire n° 267, 268, 270)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=167 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=167 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=167 -f sql/villes.sql
--
-- Demande d'Adrien du 1er décembre 2026 : « traite les autres entrées de
-- a_inscrire en base qui ne sont pas déjà faites ». Des 33 entrées sans mention
-- d'inscription, ces trois-là se font sans créer d'unité ni de fraction et sans
-- arbitrage ; les autres sont des constats déjà réglés, des questions ou des
-- créations (voir le journal du 1er décembre).
--
-- 267 DUNKERQUE. L'atome entier `12297` est à Dunkerque-Est (5925) et en
--   59-11@1958 de 1968 au 1982-03-14, en même temps que ses fractions `#5925` et
--   `#5926` : doublon des fractions, retiré (même geste que Cahors ou Orléans
--   dans `144`). Petite-Synthe (36956) garde son appartenance (règle d'Adrien
--   du 13 octobre 2026 pour les communes fusionnées, entrée 78).
-- 268 SAINT-OMER. Décret 84-1236 du 24 décembre 1984, art. 5 : canton d'Arques
--   avec la part de Saint-Omer à l'est du canal. `33826#6262` posé du
--   1985-03-10 (premier tour) au 1992-03-22, en 6262 et en 62-08@1958 jusqu'au
--   1986-11-24 (Saint-Omer est entière dans la 8e de 58-945). La ligne
--   `62765-1985-arques` et son ancre existent déjà.
-- 270 SENS ET AUXERRE. Décret 73-774 du 2 août 1973 : Sens-Nord coupé en
--   Nord-Est / Sud-Est, Sens-Sud renommé Ouest ; Auxerre-Ouest coupé en
--   Nord-Ouest / Sud-Ouest. `36018#8940` (Sud-Est) et `2069#8938` (Sud-Ouest)
--   posés du 1973-09-23 au 1992-03-22, avec la circonscription de leur ville
--   (89-03@1958, 89-01@1958) jusqu'au 1986-11-24. L'atome entier `36018`
--   (Sens-Nord et 89-03@1958, 1968-1973) double les fractions : retiré. Noms
--   de 1973 à 1999 (aucune `unit_version` de 1941 à 1999) : Sens-Nord-Est,
--   Sens-Ouest, Sens-Sud-Est, Auxerre-Nord-Ouest, Auxerre-Sud-Ouest ; Arques
--   de 1985 à 1999.
--   Et les anciens noms de 1941 à 1973 (Sens-Nord, Sens-Sud, Auxerre-Ouest) :
--   sans eux, `tableau_villes.py`, qui borne chaque appartenance aux versions
--   de nom de son unité, perdait Sens de 1941 à 1973.
--
-- Réversible : `p167_trace`. Rejouable. Après `166` (Ardennes), avant `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p167_trace (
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
DELETE FROM membership m USING p167_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p167_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p167_trace WHERE quoi = 'ancien';
TRUNCATE p167_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p167_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- 1. retiré : les atomes entiers qui doublent leurs fractions
DROP TABLE IF EXISTS t167_retire;
CREATE TEMP TABLE t167_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  (m.atom_id = '12297' AND m.unit_id IN ('5925', '59-11@1958')
        AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1982-03-14')
   OR  (m.atom_id = '36018' AND m.unit_id IN ('8929', '89-03@1958')
        AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1973-09-23');

-- 2. posé : les fractions manquantes
DROP TABLE IF EXISTS t167_pose;
CREATE TEMP TABLE t167_pose (par int, atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t167_pose VALUES
(268, '33826#6262', '6262',       'canton', '1985-03-10', '1992-03-22', 'Arques, décret 84-1236 art. 5'),
(268, '33826#6262', '62-08@1958', 'circo',  '1985-03-10', '1986-11-24', 'Saint-Omer entière dans la 8e de 58-945'),
(270, '36018#8940', '8940',       'canton', '1973-09-23', '1992-03-22', 'Sens-Sud-Est, décret 73-774'),
(270, '36018#8940', '89-03@1958', 'circo',  '1973-09-23', '1986-11-24', 'Sens dans la 3e de 58-945'),
(270, '2069#8938',  '8938',       'canton', '1973-09-23', '1992-03-22', 'Auxerre-Sud-Ouest, décret 73-774'),
(270, '2069#8938',  '89-01@1958', 'circo',  '1973-09-23', '1986-11-24', 'Auxerre dans la 1re de 58-945');

-- 3. noms
DROP TABLE IF EXISTS t167_nom;
CREATE TEMP TABLE t167_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t167_nom VALUES
(268, '6262', 'Arques',             '1985-03-10', '1999-01-01'),
(270, '8929', 'Sens-Nord',          '1941-01-01', '1973-09-23'),
(270, '8930', 'Sens-Sud',           '1941-01-01', '1973-09-23'),
(270, '8904', 'Auxerre-Ouest',      '1941-01-01', '1973-09-23'),
(270, '8929', 'Sens-Nord-Est',      '1973-09-23', '1999-01-01'),
(270, '8930', 'Sens-Ouest',         '1973-09-23', '1999-01-01'),
(270, '8940', 'Sens-Sud-Est',       '1973-09-23', '1999-01-01'),
(270, '8904', 'Auxerre-Nord-Ouest', '1973-09-23', '1999-01-01'),
(270, '8938', 'Auxerre-Sud-Ouest',  '1973-09-23', '1999-01-01');

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(p.unit_id) INTO n, ex FROM t167_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t167_pose p
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p167_trace) THEN
        IF (SELECT count(*) FROM t167_retire) <> 7 THEN
            RAISE EXCEPTION 'ATTENDU : 7 périodes d''atome entier (4 Dunkerque, 3 Sens), trouvé %',
                (SELECT count(*) FROM t167_retire);
        END IF;
        SELECT count(*), min(p.atom_id) INTO n, ex FROM t167_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées (p. ex. %)', n, ex; END IF;
        SELECT count(*), min(x.unit_id) INTO n, ex FROM t167_nom x JOIN unit_version v
            ON v.unit_id = x.unit_id AND v.periode && daterange(x.du, x.au);
        IF n > 0 THEN RAISE EXCEPTION 'NOM DÉJÀ POSÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au, NULL AS motif FROM t167_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au, motif FROM t167_pose
UNION ALL
SELECT 'nomme', NULL, unit_id, nom, du, au, NULL FROM t167_nom
ORDER BY 1 DESC, 3, 5;

\if :{?appliquer}
INSERT INTO p167_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t167_retire;
DELETE FROM membership m USING t167_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t167_pose
    RETURNING membership_id)
INSERT INTO p167_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t167_nom
    RETURNING unit_version_id)
INSERT INTO p167_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p167_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : cantons des quatre villes aux jalons (attendu : 2, 3, 2+2 fractions ; jamais l''atome entier)'
SELECT d.jour, split_part(m.atom_id, '#', 1) AS atome, string_agg(m.atom_id || '→' || m.unit_id, ', ' ORDER BY m.atom_id) AS cantons
FROM   (VALUES (DATE '1970-01-01'), (DATE '1975-01-01'), (DATE '1988-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
                   AND split_part(m.atom_id, '#', 1) IN ('12297', '33826', '36018', '2069')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : atome entier et fractions en même temps (attendu : aucune ligne)'
SELECT e.atom_id, e.niveau, e.unit_id, e.periode, f.atom_id, f.periode
FROM   membership e
JOIN   membership f ON f.atom_id LIKE e.atom_id || '#%' AND f.niveau = e.niveau AND f.periode && e.periode
WHERE  e.atom_id IN ('12297', '33826', '36018', '2069');

\endif
-- fin du § 167
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 171 — ancien 171_villes_lot_6.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e171
-- ============================================================================
-- histgis — villes.sql § 171 : Bordeaux-VIII, Moissac, Lens-Nord-Ouest,
--           Rillieux (a_inscrire n° 271, 273, 274, 275)
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=171 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=171 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=171 -f sql/villes.sql
--
-- Demande d'Adrien du 7 décembre 2026 : « continue tout ce que tu peux faire
-- seul ». Les quatre entrées d'`a_inscrire_en_base.md` dont la source est lue,
-- dont les unités existent et qui ne demandent aucun arbitrage.
--
-- 271 BORDEAUX. Décret 73-657 du 13 juillet 1973, art. 1er : huit cantons dans
--   la ville, dont Bordeaux-VIII (Caudéran). `4923#3353` posé en 3353 du
--   1973-09-23 au 1982-03-14 (il n'y était qu'à partir de 1982). PAS de
--   circonscription : `#3353` n'en a pas non plus de 1982 à 1986, et la
--   décision d'Adrien du 30 novembre laisse en trou les fractions sans texte.
-- 273 MOISSAC. Décret 73-676 du 13 juillet 1973, art. 3 (JO p. 7717-7718) :
--   Moissac-I = Saint-Paul-d'Espis, Saint-Vincent-Lespinasse, Malause, Boudou
--   et une part de la ville ; Moissac-II = Montesquieu, Lizac et le reste.
--   `22691#8211` et `#8226` posés du 1973-09-23 au 1992-03-22 (la ville n'avait
--   AUCUN canton sur ces années), en 82-02@1958 jusqu'au 1986-11-24 comme la
--   commune entière avant 1973 (82-02@1986 est déjà posé ensuite). Lizac
--   (19750) et Montesquieu (23377) passent de 8211 à 8226 sur la même période :
--   la base les laissait au canton unique d'avant 1973, alors que 8226 n'avait
--   aucune commune (elle les y met elle-même dès 1992).
-- 274 LENS. Décret 62-5 du 10 janvier 1962 : Lens divisée entre Est,
--   Nord-Est et Nord-Ouest ; le décret 91-217 laisse le Nord-Ouest inchangé.
--   `19196#6250` posé en 6250 du 1968-01-01 au 1992-03-22, en 62-13@1958
--   jusqu'au 1986-11-24 (comme de 1964 à 1968).
--   ET la fraction `19196#6259` de 1968-1973 retirée : `c68` l'a créée sur la
--   ligne « LENS » du recensement de 1968, rangée au canton 59, qui n'a aucune
--   autre commune, alors que les communes rurales de Lens-Nord-Ouest
--   (Bénifontaine, Hulluch, Loos, Meurchin, Vendin, Wingles) sont au canton 50.
--   Lecture « 59 » pour « 50 » : c'est le Nord-Ouest. 6259 (Courrières) ne
--   commence qu'en 1982. Sans ancre, `#6259` ne tirait rien sur la carte.
-- 275 RILLIEUX. Décret du 12 avril 1969 (JO du 19 avril, p. 3861) : le canton
--   de Rillieux est créé avec Crépieux-la-Pape, Rillieux, Sathonay-Camp,
--   Sathonay-Village. La base les mettait en 6939 dès le 1967-12-31. Du
--   1967-12-31 au 1969-04-20, ils restent dans leur canton de l'Ain (Montluel
--   pour `29181` et Crépieux `11000`, réunie à Rillieux en 1972 ; Trévoux pour
--   `35431` et `35434`), comme la base le fait déjà
--   pour Genay et Montanay. Circonscriptions inchangées (01-03@1958 jusqu'en
--   1973).
--
-- Noms (aucune `unit_version` de 1941 à 1999 pour ces unités ;
-- `tableau_villes.py` borne chaque appartenance aux noms de son unité) :
-- Bordeaux-VIII, Moissac, Moissac-I, Moissac-II, Lens-Nord-Ouest.
--
-- Réversible : `p171_trace`. Rejouable. Après `170`, avant `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p171_trace (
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
DELETE FROM membership m USING p171_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
DELETE FROM unit_version v USING p171_trace t
 WHERE t.quoi = 'unit_version' AND t.cle = v.unit_version_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p171_trace WHERE quoi = 'ancien';
TRUNCATE p171_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p171_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- 1. retiré
DROP TABLE IF EXISTS t171_retire;
CREATE TEMP TABLE t171_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
FROM   membership m
WHERE  (m.atom_id = '19196#6259' AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1973-09-23')
   OR  (m.atom_id IN ('19750', '23377') AND m.niveau = 'canton' AND m.unit_id = '8211'
        AND m.valid_from = DATE '1973-09-23' AND m.valid_to = DATE '1992-03-22')
   OR  (m.atom_id IN ('11000', '29181', '35431', '35434') AND m.niveau = 'canton' AND m.unit_id = '6939'
        AND m.valid_from = DATE '1967-12-31');

-- 2. posé
DROP TABLE IF EXISTS t171_pose;
CREATE TEMP TABLE t171_pose (par int, atom_id text, unit_id text, niveau text, du date, au date, motif text);
INSERT INTO t171_pose VALUES
(271, '4923#3353',  '3353',       'canton', '1973-09-23', '1982-03-14', 'Bordeaux-VIII, décret 73-657 art. 1er'),
(273, '22691#8211', '8211',       'canton', '1973-09-23', '1992-03-22', 'Moissac-I, décret 73-676 art. 3'),
(273, '22691#8211', '82-02@1958', 'circo',  '1973-09-23', '1986-11-24', 'Moissac entière en 82-02 avant 1973'),
(273, '22691#8226', '8226',       'canton', '1973-09-23', '1992-03-22', 'Moissac-II, décret 73-676 art. 3'),
(273, '22691#8226', '82-02@1958', 'circo',  '1973-09-23', '1986-11-24', 'Moissac entière en 82-02 avant 1973'),
(273, '19750',      '8226',       'canton', '1973-09-23', '1992-03-22', 'Lizac à Moissac-II, décret 73-676 art. 3'),
(273, '23377',      '8226',       'canton', '1973-09-23', '1992-03-22', 'Montesquieu à Moissac-II, décret 73-676 art. 3'),
(274, '19196#6250', '6250',       'canton', '1968-01-01', '1992-03-22', 'Lens-Nord-Ouest, décrets 62-5 et 91-217'),
(274, '19196#6250', '62-13@1958', 'circo',  '1968-01-01', '1986-11-24', 'comme de 1964 à 1968'),
(275, '11000',      '0120',       'canton', '1967-12-31', '1969-04-20', 'Crépieux-la-Pape à Montluel jusqu''au décret du 12 avril 1969'),
(275, '11000',      '6939',       'canton', '1969-04-20', '1972-01-01', 'canton de Rillieux, décret du 12 avril 1969 ; réunie à Rillieux en 1972'),
(275, '29181',      '0120',       'canton', '1967-12-31', '1969-04-20', 'Rillieux à Montluel jusqu''au décret du 12 avril 1969'),
(275, '29181',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969'),
(275, '35431',      '0134',       'canton', '1967-12-31', '1969-04-20', 'Sathonay-Village à Trévoux jusqu''au décret du 12 avril 1969'),
(275, '35431',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969'),
(275, '35434',      '0134',       'canton', '1967-12-31', '1969-04-20', 'Sathonay-Camp à Trévoux jusqu''au décret du 12 avril 1969'),
(275, '35434',      '6939',       'canton', '1969-04-20', '1985-03-10', 'canton de Rillieux, décret du 12 avril 1969');

-- 3. noms
DROP TABLE IF EXISTS t171_nom;
CREATE TEMP TABLE t171_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t171_nom VALUES
(271, '3353', 'Bordeaux-VIII',   '1973-09-23', '1999-01-01'),
(273, '8211', 'Moissac',         '1941-01-01', '1973-09-23'),
(273, '8211', 'Moissac-I',       '1973-09-23', '1999-01-01'),
(273, '8226', 'Moissac-II',      '1973-09-23', '1999-01-01'),
(274, '6250', 'Lens-Nord-Ouest', '1964-03-08', '1999-01-01');

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(p.unit_id) INTO n, ex FROM t171_pose p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ INTROUVABLE : %', ex; END IF;
    SELECT count(*), min(p.atom_id) INTO n, ex FROM t171_pose p
     WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'ATOME INTROUVABLE : %', ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p171_trace) THEN
        IF (SELECT count(*) FROM t171_retire) <> 9 THEN
            RAISE EXCEPTION 'ATTENDU : 9 périodes à retirer (3 Lens #6259, 2 Moissac, 4 Rillieux), trouvé %',
                (SELECT count(*) FROM t171_retire);
        END IF;
        SELECT count(*), min(p.atom_id) INTO n, ex FROM t171_pose p JOIN membership m
            ON m.atom_id = p.atom_id AND m.niveau = p.niveau AND m.periode && daterange(p.du, p.au)
         WHERE m.membership_id NOT IN (SELECT membership_id FROM t171_retire);
        IF n > 0 THEN RAISE EXCEPTION 'CHEVAUCHEMENT : % périodes déjà occupées (p. ex. %)', n, ex; END IF;
        SELECT count(*), min(x.unit_id) INTO n, ex FROM t171_nom x JOIN unit_version v
            ON v.unit_id = x.unit_id AND v.periode && daterange(x.du, x.au);
        IF n > 0 THEN RAISE EXCEPTION 'NOM DÉJÀ POSÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera fait'
SELECT 'retire' AS geste, atom_id, unit_id, niveau, valid_from AS du, valid_to AS au, NULL AS motif FROM t171_retire
UNION ALL
SELECT 'pose', atom_id, unit_id, niveau, du, au, motif FROM t171_pose
UNION ALL
SELECT 'nomme', NULL, unit_id, nom, du, au, NULL FROM t171_nom
ORDER BY 1 DESC, 3, 5;

\if :{?appliquer}
INSERT INTO p171_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t171_retire;
DELETE FROM membership m USING t171_retire r WHERE m.membership_id = r.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t171_pose
    RETURNING membership_id)
INSERT INTO p171_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t171_nom
    RETURNING unit_version_id)
INSERT INTO p171_trace (quoi, cle) SELECT 'unit_version', unit_version_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p171_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : cantons des trois villes aux jalons (attendu 1975 et 1988 : Bordeaux 8 en 1975 ; Moissac 2 ; Lens 3)'
SELECT d.jour, split_part(m.atom_id, '#', 1) AS atome, count(*) AS n,
       string_agg(m.atom_id || '→' || m.unit_id, ', ' ORDER BY m.atom_id) AS cantons
FROM   (VALUES (DATE '1970-01-01'), (DATE '1975-01-01'), (DATE '1988-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour
                   AND split_part(m.atom_id, '#', 1) IN ('4923', '22691', '19196')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : Moissac-II et Rillieux aux jalons (attendu : Lizac, Montesquieu, #8226 en 1975 ; 6939 vide en 1968, 4 atomes en 1970)'
SELECT d.jour, m.unit_id, string_agg(m.atom_id, ', ' ORDER BY m.atom_id) AS atomes
FROM   (VALUES (DATE '1968-06-01'), (DATE '1970-01-01'), (DATE '1975-01-01')) d(jour)
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d.jour AND m.unit_id IN ('8226', '6939')
GROUP  BY 1, 2 ORDER BY 2, 1;
\echo '=== Recette : atome sans canton de 1967 à 1992 parmi ceux touchés (attendu : aucune ligne)'
SELECT a.atom_id, d.jour
FROM   (VALUES ('11000'), ('29181'), ('35431'), ('35434'), ('19750'), ('23377'), ('22691#8211'), ('22691#8226'), ('19196#6250')) a(atom_id)
CROSS  JOIN (VALUES (DATE '1968-06-01'), (DATE '1970-01-01'), (DATE '1980-01-01'), (DATE '1990-01-01')) d(jour)
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> d.jour)
  AND  NOT (a.atom_id LIKE '22691#%' AND d.jour < DATE '1973-09-23')
  AND  NOT (a.atom_id IN ('29181', '35431', '35434') AND d.jour >= DATE '1985-03-10')
  AND  NOT (a.atom_id = '11000' AND d.jour >= DATE '1972-01-01');

\endif
-- fin du § 171
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 175 — ancien 175_val_de_marne_1976_1985.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e175
-- ============================================================================
-- histgis — villes.sql § 175 : Villejuif, Fontenay-sous-Bois et
--           Vincennes sous le décret 76-77 (1976-1985)
--
--   psql -d histgis -v etape=175 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=175 -f sql/villes.sql
--
-- ACCORD D'ADRIEN, 8 décembre 2026 : « Oui, 9430 pour Nord », puis « Oui,
-- écris 175 ». Entrées 248, 251 et 253 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCE : décret 76-77 du 28 janvier 1976 (JO du 29 janvier 1976,
-- `jorf_txt/JORF_19760129_24_col.txt` l. 441-531), en vigueur au renouvellement
-- de mars 1976 (1976-03-07, date où la base fait déjà commencer 9416 et 9431).
--   Art. 2 — Villejuif en quatre parts : cantons de Villejuif (9427), du
--     Kremlin-Bicêtre (9416), de L'Haÿ-les-Roses (9412), d'Ivry-sur-Seine-
--     Ouest (9414).
--   Art. 5 — Vincennes-Est prend le nom de Vincennes-Fontenay-Nord : partie
--     est de Vincennes et partie de Fontenay ; Fontenay-sous-Bois prend le nom
--     de Fontenay-sous-Bois-Est (9411).
--   Art. 6 — nouveau canton de Vincennes-Fontenay-Sud : parties de Vincennes
--     et de Fontenay. Chef-lieu Vincennes.
--
-- LES UNITÉS. Vincennes-Fontenay-Nord = `9430` (décision d'Adrien) : c'est
-- l'unité que la base donne à Vincennes-Est de 1968 à 1976, et à Fontenay-
-- sous-Bois-Ouest à partir de 1985 ; nommée ici pour 1968-1976 et 1976-1985
-- (`unit.nom` garde « Fontenay-sous-Bois-Ouest », juste après 1985).
-- Vincennes-Fontenay-Sud : unité `C94-Vincennes-Fontenay-Sud` CRÉÉE
-- (provisoire, comme celles de `117`).
--
-- LES GESTES, tous du 1976-03-07 au 1985-03-10, où les trois communes n'ont
-- aujourd'hui AUCUNE appartenance de canton :
--   * cinq fractions CRÉÉES (même forme et même source que leur sœur) :
--     `40231#9412`, `40231#9414`, `40231#9416`, `14286#C94-…`, `40749#C94-…` ;
--   * neuf appartenances posées : Villejuif ×4, Fontenay ×3, Vincennes ×2
--     (Vincennes-Ouest, `40749#9431`, est déjà en base de 1976 à 1994) ;
--   * deux noms de `9430`.
-- Les communes entières (Le Kremlin-Bicêtre, L'Haÿ, Ivry) sont déjà dans
-- leur canton : rien à faire.
--
-- CE QUE CE FICHIER NE FAIT PAS : les circonscriptions (les communes entières
-- y sont déjà), les ancres (`cartes/coupes_ville_ancres.csv`, posées par `98` ;
-- celles des fractions créées ne peuvent y entrer qu'après ce fichier, la clé
-- étrangère de `coupe_ville_ancre` vers `atom` l'interdit avant).
--
-- Dans `rejouer_apres_rebuild.sh`, AVANT `98` (comme `117`) : il crée des
-- atomes que les ancres référencent. Il ne dépend ni de `144` (1985-1994) ni
-- de `173`-`174`. RÉVERSIBLE ET REJOUABLE : `p175_trace`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p175_trace (
    quoi  text NOT NULL,   -- unit | atom | membership_pose | unit_version_pose
    cle   text NOT NULL,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
-- 0. Défaire le passage précédent, dans l'ordre inverse de la pose
DELETE FROM unit_version v USING p175_trace t
 WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p175_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
DELETE FROM atom a USING p175_trace t WHERE t.quoi = 'atom' AND t.cle = a.atom_id;   -- atom_geom suit (cascade)
DELETE FROM unit u USING p175_trace t WHERE t.quoi = 'unit' AND t.cle = u.unit_id;
TRUNCATE p175_trace;
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p175_trace GROUP BY 1 ORDER BY 1;
\endif

DROP TABLE IF EXISTS t175_unit, t175_atom, t175_pose, t175_nom;

CREATE TEMP TABLE t175_unit (unit_id text, dep text, nom text);
INSERT INTO t175_unit VALUES ('C94-Vincennes-Fontenay-Sud', '94', 'Vincennes-Fontenay-Sud');

CREATE TEMP TABLE t175_atom (atom_id text, soeur text);
INSERT INTO t175_atom VALUES
  ('40231#9412', '40231#9427'),                       -- Villejuif, part de L'Haÿ-les-Roses
  ('40231#9414', '40231#9427'),                       -- Villejuif, part d'Ivry-sur-Seine-Ouest
  ('40231#9416', '40231#9427'),                       -- Villejuif, part du Kremlin-Bicêtre
  ('14286#C94-Vincennes-Fontenay-Sud', '14286#9411'), -- Fontenay, part de Vincennes-Fontenay-Sud
  ('40749#C94-Vincennes-Fontenay-Sud', '40749#9431'); -- Vincennes, part de Vincennes-Fontenay-Sud

CREATE TEMP TABLE t175_pose (par int, atom_id text, unit_id text, du date, au date);
INSERT INTO t175_pose VALUES
  -- Villejuif (art. 2) ; lignes 94076-1976-nord, -kb-ivry, -hay
  (251, '40231#9427', '9427', '1976-03-07', '1985-03-10'),   -- Villejuif, 354,9 ha
  (251, '40231#9412', '9412', '1976-03-07', '1985-03-10'),   -- L'Haÿ-les-Roses, 71,6 ha
  (251, '40231#9416', '9416', '1976-03-07', '1985-03-10'),   -- Le Kremlin-Bicêtre, 59,3 ha
  (251, '40231#9414', '9414', '1976-03-07', '1985-03-10'),   -- Ivry-sur-Seine-Ouest, 42,4 ha
  -- Fontenay-sous-Bois (art. 5-6) ; lignes 94033-1976-est, -vf
  (248, '14286#9411', '9411', '1976-03-07', '1985-03-10'),   -- Fontenay-sous-Bois-Est, 310,1 ha
  (248, '14286#9430', '9430', '1976-03-07', '1985-03-10'),   -- Vincennes-Fontenay-Nord, 117,9 ha
  (248, '14286#C94-Vincennes-Fontenay-Sud', 'C94-Vincennes-Fontenay-Sud', '1976-03-07', '1985-03-10'),   -- 128,4 ha
  -- Vincennes (art. 5-6) ; lignes 94080-1976-est-ouest, -vf ; Ouest (9431) déjà en base
  (253, '40749#9430', '9430', '1976-03-07', '1985-03-10'),   -- Vincennes-Fontenay-Nord, 43,0 ha
  (253, '40749#C94-Vincennes-Fontenay-Sud', 'C94-Vincennes-Fontenay-Sud', '1976-03-07', '1985-03-10');  -- 56,2 ha

CREATE TEMP TABLE t175_nom (par int, unit_id text, nom text, du date, au date);
INSERT INTO t175_nom VALUES
  (253, '9430', 'Vincennes-Est',           '1968-01-01', '1976-03-07'),   -- décret 67-592
  (253, '9430', 'Vincennes-Fontenay-Nord', '1976-03-07', '1985-03-10');  -- décret 76-77 art. 5

\echo '=== 1. Ce qui sera fait ==='
SELECT 'unités créées' quoi, count(*) FROM t175_unit
UNION ALL SELECT 'fractions créées', count(*) FROM t175_atom
UNION ALL SELECT 'appartenances posées', count(*) FROM t175_pose
UNION ALL SELECT 'noms', count(*) FROM t175_nom;

DO $$
DECLARE n bigint;
BEGIN
    IF EXISTS (SELECT 1 FROM p175_trace) THEN
        RAISE NOTICE 'Trace non vide : garde-fous sautés.'; RETURN;
    END IF;
    SELECT count(*) INTO n FROM t175_unit t JOIN unit u USING (unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t175_atom t JOIN atom a USING (atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % existe(nt) déjà.', n; END IF;
    SELECT count(*) INTO n FROM t175_atom t WHERE NOT EXISTS (SELECT 1 FROM atom_geom g WHERE g.atom_id = t.soeur);
    IF n > 0 THEN RAISE EXCEPTION 'FRACTION : % sœur(s) sans géométrie.', n; END IF;
    -- Les unités existantes, au niveau canton, dans le Val-de-Marne.
    SELECT count(*) INTO n FROM (SELECT DISTINCT unit_id FROM t175_pose) p
     WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton' AND u.dep = '94')
       AND NOT EXISTS (SELECT 1 FROM t175_unit c WHERE c.unit_id = p.unit_id);
    IF n > 0 THEN RAISE EXCEPTION 'UNITÉ : % unité(s) absente(s) ou hors du 94.', n; END IF;
    -- Les trois communes n'ont rien en 1976-1985, ni entières ni en fraction.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) IN ('14286', '40231', '40749')
       AND m.atom_id <> '40749#9431'
       AND m.periode && daterange('1976-03-07', '1985-03-10', '[)');
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % appartenance(s) déjà en 1976-1985 (hors Vincennes-Ouest).', n; END IF;
    -- Vincennes-Ouest n'est dans aucun AUTRE canton en 1976-1985. Il est dans
    -- 9431 sur la base de travail ; dans la chaîne, c'est `137`, joué après ce
    -- fichier, qui comble sa période 1976-1994 (19 décembre 2026) : exiger
    -- ici qu'elle soit déjà posée arrêtait la reconstruction.
    SELECT count(*) INTO n FROM membership m
     WHERE m.niveau = 'canton' AND m.atom_id = '40749#9431' AND m.unit_id <> '9431'
       AND m.periode && daterange('1976-03-07', '1985-03-10', '[)');
    IF n > 0 THEN RAISE EXCEPTION 'VINCENNES-OUEST : 40749#9431 dans un autre canton en 1976-1985.'; END IF;
    SELECT count(*) INTO n FROM t175_pose p
     WHERE split_part(p.atom_id, '#', 2) <> p.unit_id;
    IF n > 0 THEN RAISE EXCEPTION 'POSE : % fraction(s) hors de leur canton.', n; END IF;
    -- 9430 sans nom sur les périodes nommées ici.
    SELECT count(*) INTO n FROM t175_nom t JOIN unit_version v
        ON v.unit_id = t.unit_id AND v.periode && daterange(t.du, t.au, '[)');
    IF n > 0 THEN RAISE EXCEPTION 'NOM : % période(s) déjà nommée(s).', n; END IF;
END $$;

\if :{?appliquer}
INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
SELECT unit_id, 'canton', dep, unit_id, NULL, NULL, nom, true FROM t175_unit;
INSERT INTO p175_trace (quoi, cle) SELECT 'unit', unit_id FROM t175_unit;

INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT t.atom_id, s.cassini, true, s.insee_geofla FROM t175_atom t JOIN atom s ON s.atom_id = t.soeur;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true FROM t175_atom t JOIN atom_geom g ON g.atom_id = t.soeur;
INSERT INTO p175_trace (quoi, cle) SELECT 'atom', atom_id FROM t175_atom;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t175_pose RETURNING membership_id)
INSERT INTO p175_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t175_nom RETURNING unit_version_id)
INSERT INTO p175_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
ANALYZE membership;
\echo '=== 2. Écrit ==='
SELECT quoi, count(*) FROM p175_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== 3. Recette : les trois communes au 1980-01-01 (attendu : 4 + 3 + 3 lignes) ==='
SELECT split_part(m.atom_id, '#', 1) AS commune, m.atom_id, m.unit_id,
       coalesce(v.nom, u.nom) AS nom, m.valid_from, m.valid_to
FROM   membership m
JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
LEFT   JOIN unit_version v ON v.unit_id = u.unit_id AND v.periode @> DATE '1980-01-01'
WHERE  m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) IN ('14286', '40231', '40749')
  AND  m.periode @> DATE '1980-01-01'
ORDER  BY 1, 2;

\echo '=== 4. Atome entier et fractions en même temps (attendu : aucune ligne) ==='
SELECT e.atom_id AS entier, e.unit_id, e.periode, f.atom_id AS fraction, f.periode AS periode_fraction
FROM   membership f
JOIN   membership e ON e.niveau = f.niveau AND e.atom_id = split_part(f.atom_id, '#', 1)
                   AND e.periode && f.periode
WHERE  f.niveau = 'canton' AND f.atom_id LIKE '%#%'
  AND  split_part(f.atom_id, '#', 1) IN ('14286', '40231', '40749');

\if :{?appliquer}
\echo 'Ensuite : ancres des fractions créées dans cartes/coupes_ville_ancres.csv, puis'
\echo '          psql -d histgis -1 -v appliquer=1 -v etape=98 -f sql/villes.sql'
\else
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
-- fin du § 175
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 179 — ancien 179_regimes_1973_unites.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e179
-- ============================================================================
-- histgis — villes.sql § 179 : les régimes de 1973 (1976 à Cergy)
--           de huit villes, unités créées ou retrouvées par la règle du 13 octobre
--
--   psql -d histgis -v etape=179 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=179 -f sql/villes.sql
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

-- Une pose que la base porte déjà À L'IDENTIQUE, d'un autre fichier, est
-- faite (19 décembre 2026). Après un rebuild, `137` comble le trou 1955-1982
-- de Chamouilley (7841) et le met lui-même en C52-Saint-Dizier-Est de 1973 à
-- 1982 : la pose heurtait la contrainte d'exclusion et la chaîne s'arrêtait.
DROP TABLE IF EXISTS t179_deja;
CREATE TEMP TABLE t179_deja AS
SELECT p.* FROM t179_pose p
WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
               AND m.unit_id = p.unit_id AND m.valid_from = p.du AND m.valid_to = p.au
               AND NOT EXISTS (SELECT 1 FROM p179_trace t WHERE t.quoi = 'membership_pose'
                                  AND t.cle = m.membership_id::text));
DELETE FROM t179_pose p USING t179_deja d
 WHERE d.atom_id = p.atom_id AND d.unit_id = p.unit_id AND d.du = p.du AND d.au = p.au;
\echo '=== Poses déjà portées à l''identique par un autre fichier (comptées comme faites)'
SELECT * FROM t179_deja ORDER BY 1, 2;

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
-- fin du § 179
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 180 — ancien 180_saint_maur_1968_1985.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e180
-- ============================================================================
-- histgis — villes.sql § 180 : Saint-Maur-des-Fossés en trois
--           fractions de 1968 à 1985
--
--   psql -d histgis -v etape=180 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=180 -f sql/villes.sql
--
-- ACCORD D'ADRIEN, 9 décembre 2026 (point 5 : Saint-Maur, Argenteuil, Cergy).
-- Entrée 250 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCE : décret 67-592 (n° 19-21) : Saint-Maur-Ouest (9424), Saint-Maur-
-- Centre (9423) et la partie sud-est de la ville au canton de Bonneuil-sur-
-- Marne (9403) ; le décret 76-77 ne touche pas Saint-Maur ; 84-1242 (art. 8)
-- fait de la partie sud-est le canton de Saint-Maur-La Varenne (9445) en 1985,
-- déjà en base.
--
-- AVANT : l'atome 33527 entier à Bonneuil (9403) du 1968-01-01 au 1976-03-07,
-- puis rien jusqu'au 1985-03-10.
-- APRÈS : `#9403` (créée par `181`), `#9423`, `#9424` du
-- 1968-01-01 au 1985-03-10 ; l'appartenance de canton de l'atome entier
-- (1968-1976) retirée. Lignes `94068-1968-*` (1968-1994), déjà écrites ;
-- ancre de `#9403` ajoutée à `coupes_ville_ancres.csv` (1968-1985), au point
-- de La Varenne.
--
-- La fraction `33527#9403` est créée par `181`, AVANT `98` (son ancre la
-- référence). RÉVERSIBLE ET REJOUABLE : `p180_trace`. En fin de chaîne.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p180_trace (
    quoi text NOT NULL,                 -- atom | membership_pose | ancien
    cle  text NOT NULL,
    atom_id text, unit_id text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p180_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM p180_trace WHERE quoi = 'ancien';
TRUNCATE p180_trace;
\endif

DROP TABLE IF EXISTS t180_retire, t180_pose;
CREATE TEMP TABLE t180_retire AS
SELECT membership_id, atom_id, unit_id, valid_from, valid_to FROM membership
WHERE  atom_id = '33527' AND niveau = 'canton' AND unit_id = '9403'
  AND  valid_from >= '1968-01-01' AND valid_to <= '1976-03-07';

CREATE TEMP TABLE t180_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t180_pose VALUES
  ('33527#9403', '9403', '1968-01-01', '1985-03-10'),
  ('33527#9423', '9423', '1968-01-01', '1985-03-10'),
  ('33527#9424', '9424', '1968-01-01', '1985-03-10');

\echo '=== Retiré (attendu : 2, l''atome entier à Bonneuil 1968-1976)'
SELECT * FROM t180_retire ORDER BY valid_from;
\echo '=== Garde-fou : fractions déjà rattachées sur 1968-1985 (attendu : rien)'
SELECT m.* FROM membership m
WHERE  m.atom_id IN ('33527#9403', '33527#9423', '33527#9424') AND m.niveau = 'canton'
  AND  m.periode && daterange('1968-01-01', '1985-03-10')
  AND  NOT EXISTS (SELECT 1 FROM p180_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);

\if :{?appliquer}
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = '33527#9403')
  THEN RAISE EXCEPTION '33527#9403 absente : jouer 181 d''abord.'; END IF;
END $$;

INSERT INTO p180_trace (quoi, cle, atom_id, unit_id, valid_from, valid_to)
SELECT 'ancien', membership_id::text, atom_id, unit_id, valid_from, valid_to FROM t180_retire;
DELETE FROM membership m USING t180_retire r WHERE m.membership_id = r.membership_id;

WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t180_pose RETURNING membership_id)
INSERT INTO p180_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
\echo '=== Écrit'
SELECT quoi, count(*) FROM p180_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Recette : Saint-Maur au 1970 et au 1980 (attendu : 3 et 3)'
SELECT d::date, count(*) FROM unnest(ARRAY['1970-01-01','1980-01-01']::date[]) d
JOIN membership m ON m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) = '33527' AND m.periode @> d
GROUP BY 1 ORDER BY 1;
-- fin du § 180
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 181 — ancien 181_creations_avant_98.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e181
-- ============================================================================
-- histgis — villes.sql § 181 : les unités et fractions de `179` et
--           `180`, créées AVANT `98`
--
--   psql -d histgis -1 -v appliquer=1 -v etape=181 -f sql/villes.sql
--
-- `98` charge `cartes/coupes_ville_ancres.csv` avec une clé étrangère vers
-- `atom` : une ancre sur une fraction pas encore créée fait échouer tout `98`.
-- Or `179`, `180` et `182` modifient des appartenances que posent `137`, `144` et
-- d'autres passes jouées APRÈS `98`. Ils passent donc en fin de chaîne, et ce
-- qu'ils référencent naît ici, à la place de `175` :
--   * unités `C52-Saint-Dizier-Est` et `C54-Vandoeuvre-les-Nancy` (179) ;
--   * fractions `31223#C52-Saint-Dizier-Est` (sœur `31223#5225`, 179) et
--     `33527#9403` (sœur `33527#9423`, 180) ; `1196#9504` (sœur `1196#9501`,
--     182 : la part d'Argenteuil au canton de Bezons, 1968-1985) ;
--     `23806#9325` (sœur `23806#9317`, 246 : la part de Montreuil au canton de
--     Romainville, 1968-1976).
-- Sans appartenance : une fraction sans canton n'est pas dessinée à part.
--
-- RÉVERSIBLE ET REJOUABLE : `p181_trace` ; ne recrée pas ce qui existe.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p181_trace (
    quoi text NOT NULL,      -- unit | atom
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS t181_unit, t181_atom;
CREATE TEMP TABLE t181_unit (unit_id text, dep text, nom text);
INSERT INTO t181_unit VALUES
  ('C52-Saint-Dizier-Est',     '52', 'Saint-Dizier-Est'),
  ('C54-Vandoeuvre-les-Nancy', '54', 'Vandœuvre-lès-Nancy');
CREATE TEMP TABLE t181_atom (atom_id text, soeur text);
INSERT INTO t181_atom VALUES
  ('31223#C52-Saint-Dizier-Est', '31223#5225'),
  ('33527#9403',                 '33527#9423'),
  ('1196#9504',                  '1196#9501'),
  ('23806#9325',                 '23806#9317');

\echo '=== À créer (ce qui existe déjà est sauté)'
SELECT 'unit' quoi, unit_id cle, EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id) existe FROM t181_unit t
UNION ALL
SELECT 'atom', atom_id, EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id) FROM t181_atom t;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO unit (unit_id, niveau, dep, code, regime, segment_depuis, nom, provisoire)
  SELECT unit_id, 'canton', dep, unit_id, NULL, NULL, nom, true FROM t181_unit t
  WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id)
  RETURNING unit_id)
INSERT INTO p181_trace (quoi, cle) SELECT 'unit', unit_id FROM ins;

WITH ins AS (
  INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
  SELECT t.atom_id, s.cassini, true, s.insee_geofla FROM t181_atom t JOIN atom s ON s.atom_id = t.soeur
  WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = t.atom_id)
  RETURNING atom_id)
INSERT INTO p181_trace (quoi, cle) SELECT 'atom', atom_id FROM ins;

INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT t.atom_id, g.geom, g.source, true FROM t181_atom t JOIN atom_geom g ON g.atom_id = t.soeur
WHERE NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = t.atom_id);

\echo '=== Trace'
SELECT quoi, count(*) FROM p181_trace GROUP BY 1 ORDER BY 1;
\endif
-- fin du § 181
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 182 — ancien 182_argenteuil_1968_1985.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e182
-- ============================================================================
-- histgis — villes.sql § 182 : Argenteuil en trois fractions de
--           1968 à 1985
--
--   psql -d histgis -v etape=182 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=182 -f sql/villes.sql
--
-- ACCORD D'ADRIEN, 9 décembre 2026 (point 5) et règle du 13 octobre.
-- Entrée 255 de `cartes/a_inscrire_en_base.md`.
--
-- SOURCES : décret 67-593 (n° 14-16) : Argenteuil-Nord, Argenteuil-Centre et
-- une part de la ville au canton de Bezons ; décret 76-78 (art. 9) :
-- Argenteuil-Est (ex-Nord), Argenteuil-Centre, Argenteuil-Bezons ; 85-153 :
-- Nord (9501), Est (9502), Ouest (9536), Bezons seule (9504).
--
-- LES UNITÉS, par la règle du 13 octobre, mesurées le 9 décembre en découpant
-- la commune par les lignes `95018-1967-*`, `-1976-*` et `-1985-*` (essai
-- annulé) : Centre 1976 → 9501 Nord de 1985 (636,8 ha sur 815,9) ; Est 1976
-- → 9502 Est (640,0 sur 640,0) ; Nord 1968 = Est 1976 par le décret → 9502 ;
-- Centre 1968 → Centre 1976 → 9501 ; la part au canton de Bezons → 9504.
--
-- AVANT : l'atome 1196 sans canton du 1964-03-08 au 1985-03-10.
-- APRÈS : `1196#9502`, `#9501`, `#9504` (créée par `181`) du 1968-01-01 au
-- 1985-03-10, et leurs noms. 1964-1968 reste vide : le régime n'est pas tracé
-- (`cartes/sorties/decoupes/95018_argenteuil/ETAT.md`).
-- Ancres datées dans `coupes_ville_ancres.csv` ; celles de 1985 (9501, 9502,
-- 9536), sans date jusqu'ici, sont datées 1985-2013 pour ne pas tomber dans
-- les morceaux de 1968-1985.
--
-- RÉVERSIBLE ET REJOUABLE : `p182_trace`. En fin de chaîne.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p182_trace (
    quoi text NOT NULL,                 -- membership_pose | unit_version_pose
    cle  text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM unit_version v USING p182_trace t WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p182_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
TRUNCATE p182_trace;
\endif

DROP TABLE IF EXISTS t182_pose, t182_nom;
CREATE TEMP TABLE t182_pose (atom_id text, unit_id text, du date, au date);
INSERT INTO t182_pose VALUES
  ('1196#9502', '9502', '1968-01-01', '1985-03-10'),
  ('1196#9501', '9501', '1968-01-01', '1985-03-10'),
  ('1196#9504', '9504', '1968-01-01', '1985-03-10');
CREATE TEMP TABLE t182_nom (unit_id text, nom text, du date, au date);
INSERT INTO t182_nom VALUES
  ('9502', 'Argenteuil-Nord',   '1968-01-01', '1976-03-07'),
  ('9502', 'Argenteuil-Est',    '1976-03-07', '1985-03-10'),
  ('9501', 'Argenteuil-Centre', '1968-01-01', '1985-03-10'),
  ('9504', 'Bezons',            '1968-01-01', '1976-03-07'),
  ('9504', 'Argenteuil-Bezons', '1976-03-07', '1985-03-10');

\echo '=== Garde-fous (attendu : rien)'
SELECT 'atome absent' defaut, p.* FROM t182_pose p WHERE NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id);
SELECT 'déjà rattaché' defaut, m.atom_id, m.unit_id, m.valid_from, m.valid_to FROM membership m
WHERE  split_part(m.atom_id, '#', 1) = '1196' AND m.niveau = 'canton'
  AND  m.periode && daterange('1968-01-01', '1985-03-10')
  AND  NOT EXISTS (SELECT 1 FROM p182_trace t WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text);
SELECT 'nom déjà là' defaut, n.*, v.nom FROM t182_nom n JOIN unit_version v ON v.unit_id = n.unit_id AND v.periode && daterange(n.du, n.au)
WHERE  NOT EXISTS (SELECT 1 FROM p182_trace t WHERE t.quoi = 'unit_version_pose' AND t.cle = v.unit_version_id::text);

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', du, au FROM t182_pose RETURNING membership_id)
INSERT INTO p182_trace (quoi, cle) SELECT 'membership_pose', membership_id::text FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, du, au FROM t182_nom RETURNING unit_version_id)
INSERT INTO p182_trace (quoi, cle) SELECT 'unit_version_pose', unit_version_id::text FROM ins;
\echo '=== Écrit'
SELECT quoi, count(*) FROM p182_trace GROUP BY 1 ORDER BY 1;
\endif

\echo '=== Recette : Argenteuil en 1970 et 1980 (attendu : 3 et 3)'
SELECT d::date, count(*) FROM unnest(ARRAY['1970-01-01','1980-01-01']::date[]) d
JOIN membership m ON m.niveau = 'canton' AND split_part(m.atom_id, '#', 1) = '1196' AND m.periode @> d
GROUP BY 1 ORDER BY 1;
-- fin du § 182
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 183 — ancien 183_circo_fractions_179_182.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e183
-- ============================================================================
-- histgis — villes.sql § 183 : la circonscription des fractions
--           et communes que `179`, `180` et `182` rangent dans un canton
--
--   psql -d histgis -v etape=183 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=183 -f sql/villes.sql
--
-- Les circonscriptions de 1958 (et de 1967 en petite et grande couronne) ne
-- bougent pas avec les cantons de 1973 : une ville entière dans une seule
-- circonscription y reste quand on la coupe en cantons. Chaque ligne ci-dessous
-- n'a qu'un candidat, et tous les indices s'accordent (relevé du 9 décembre) :
-- circonscription de la commune entière juste avant, des fractions sœurs pendant,
-- de la fraction juste après, ou des communes du même canton.
--
-- Bastia, Ajaccio et Saint-Maur 1976-1985 ne sont pas ici : la commune entière y
-- porte déjà la circonscription sur la période.
--
-- RÉVERSIBLE ET REJOUABLE : `p183_trace`. Après `182`.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p183_trace (membership_id bigint NOT NULL, pose timestamptz NOT NULL DEFAULT now());

\if :{?appliquer}
DELETE FROM membership m USING p183_trace t WHERE m.membership_id = t.membership_id;
TRUNCATE p183_trace;
\endif

DROP TABLE IF EXISTS t183;
CREATE TEMP TABLE t183 (atom_id text, unit_id text, du date, au date, indice text);
INSERT INTO t183 VALUES
  ('10039#6037', '60-02@1958', '1973-09-23', '1982-03-14', 'Compiègne : entière avant, Nord pendant, Sud-Est après'),
  ('12219#2813', '28-02@1958', '1973-09-23', '1982-03-14', 'Dreux : entière avant, même fraction après'),
  ('12219#2828', '28-02@1958', '1973-09-23', '1982-03-14', 'Dreux : entière avant, même fraction après'),
  ('18964#5328', '53-01@1958', '1973-09-23', '1982-03-14', 'Laval : les trois sœurs pendant, même fraction après'),
  ('12663',      '53-01@1958', '1973-09-23', '1985-03-10', 'Entrammes : L''Huisserie, même canton'),
  ('31223#C52-Saint-Dizier-Est', '52-02@1958', '1973-09-23', '1982-03-14', 'Saint-Dizier : entière avant, Centre et Ouest pendant'),
  ('7841',       '52-02@1958', '1973-09-23', '1982-03-14', 'Chamouilley : même commune après'),
  ('38822',      '54-02@1958', '1973-09-23', '1986-11-24', 'Vandœuvre : entière avant'),
  ('38822',      '54-02@1986', '1986-11-24', '1998-03-15', 'Vandœuvre : ses deux fractions après (tableau de 1986)'),
  ('7488',       '95-01@1967', '1976-03-07', '1985-03-10', 'Cergy : entière avant, Nord et Sud après'),
  ('1196#9504',  '95-03@1967', '1968-01-01', '1985-03-10', 'Argenteuil : les sœurs pendant, Bezons'),
  ('33527#9403', '94-05@1967', '1976-03-07', '1985-03-10', 'Saint-Maur : sœurs et entière pendant');

-- Une ligne que la base porte déjà À L'IDENTIQUE, d'un autre fichier, est
-- faite (19 décembre 2026) : après un rebuild, `137` met lui-même Chamouilley
-- (7841) en 52-02@1958 de 1973 à 1982 (voir `179`).
\echo '=== Déjà portées à l''identique par un autre fichier (comptées comme faites)'
DELETE FROM t183 t
 WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = t.atom_id AND m.niveau = 'circo'
                AND m.unit_id = t.unit_id AND m.valid_from = t.du AND m.valid_to = t.au
                AND NOT EXISTS (SELECT 1 FROM p183_trace p WHERE p.membership_id = m.membership_id))
RETURNING *;

\echo '=== Garde-fous (attendu : rien)'
SELECT 'déjà une circo' defaut, t.*, m.unit_id present FROM t183 t
JOIN membership m ON m.atom_id = t.atom_id AND m.niveau = 'circo' AND m.periode && daterange(t.du, t.au)
WHERE NOT EXISTS (SELECT 1 FROM p183_trace p WHERE p.membership_id = m.membership_id);
SELECT 'unité absente' defaut, t.* FROM t183 t WHERE NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = t.unit_id AND u.niveau = 'circo');

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'circo', du, au FROM t183 RETURNING membership_id)
INSERT INTO p183_trace (membership_id) SELECT membership_id FROM ins;
\echo '=== Écrit'
SELECT count(*) FROM p183_trace;
\endif
-- fin du § 183
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 188 — ancien 188_la_rochelle_1973_communes.sql
-- ════════════════════════════════════════════════════════════════════════════
\if :_e188
-- ============================================================================
-- histgis — villes.sql § 188 : les cinq communes rurales que
--           la base laissait dans La Rochelle-I (1723) de 1973 à 1982,
--           replacées dans les cantons du décret 73-655
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=188 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=188 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=188 -f sql/villes.sql
--
-- Vu en faisant `187`, corrigé à la demande d'Adrien le 12 décembre 2026.
--
-- LE DÉFAUT. Sur [1973-09-23, 1982-03-14), la base porte pour les communes
-- autour de La Rochelle les cantons d'avant 1973 : La Rochelle-Est (1723) et
-- La Rochelle-Ouest (1724), reconduits par numéro. Or pour les fractions de
-- la ville, ces numéros désignent les cantons du régime de 1973
-- (`cartes/coupes_ville.csv`, 17300-1973-A à C : « #1723 (I), #1724 (II),
-- #1741 (III), #1742 (IV) »). Cinq communes de l'ancien canton Est restent
-- ainsi dans La Rochelle-I, qui n'en a aucune.
--
-- LE TEXTE. Décret n° 73-655 du 13 juillet 1973, art. 2 (JO du 17 juillet ;
-- `jorf_txt/JORF_19730717_164_col.txt`, l. 1303-1334) :
--   - La Rochelle-I : une portion de la ville, sans commune ;
--   - La Rochelle-II : « Dompierre-sur-Mer, Esnandes, Lagord, L'Houmeau,
--     Marsilly, Nieul-sur-Mer, Puilboreau et Saint-Xandre » ;
--   - La Rochelle-III : une portion de la ville, sans commune ;
--   - La Rochelle-IV : « Angoulins-sur-Mer, Aytre, Châtelaillon-Plage et
--     Périgny ».
-- D'où : Lagord (17200) et Puilboreau (17291) → 1724 ; Angoulins (17010),
-- Aytré (17028) et Châtelaillon-Plage (17094) → 1742. Les autres communes
-- nommées y sont déjà (Dompierre et Périgny depuis `187`).
--
-- LA CIRCONSCRIPTION. Rien à changer : les cinq communes sont dans la 1re de
-- 1958 (17-01@1958) sur toute la fenêtre, comme les cantons où elles vont.
--
-- On retire les cinq lignes 1723 (gardées dans la trace) et on pose les mêmes
-- périodes dans 1724 ou 1742. Garde : on refuse si les cinq lignes ne sont
-- plus exactement 1723 sur [1973-09-23, 1982-03-14), ou si, une fois posé,
-- un canton de 1973 ne porte pas exactement les communes du décret.
--
-- Réversible : `p188_trace`. Rejouable. Après `187`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p188_trace (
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
DELETE FROM membership m USING p188_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p188_trace WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = p188_trace.cle::bigint);
TRUNCATE p188_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p188_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- Le canton du décret pour chaque commune.
DROP TABLE IF EXISTS t188_cible;
CREATE TEMP TABLE t188_cible (code text, nom text, unit_id text);
INSERT INTO t188_cible VALUES
('17200', 'Lagord',             '1724'),
('17291', 'Puilboreau',         '1724'),
('17010', 'Angoulins',          '1742'),
('17028', 'Aytré',              '1742'),
('17094', 'Châtelaillon-Plage', '1742');

DROP TABLE IF EXISTS t188_retire;
CREATE TEMP TABLE t188_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to, t.unit_id AS cible
  FROM t188_cible t
  JOIN commune_moderne c ON c.code = t.code
       AND daterange(c.valid_from, c.valid_to) @> daterange('1973-09-23', '1982-03-14')
  JOIN membership m ON m.atom_id = c.atom_id AND m.niveau = 'canton' AND m.unit_id = '1723'
       AND m.periode && daterange('1973-09-23', '1982-03-14');

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p188_trace) THEN
        IF (SELECT count(*) FROM t188_retire) <> 5
           OR EXISTS (SELECT 1 FROM t188_retire
                       WHERE (valid_from, valid_to) <> (DATE '1973-09-23', DATE '1982-03-14')) THEN
            RAISE EXCEPTION 'ATTENDU : 5 lignes 1723 exactement sur [1973-09-23, 1982-03-14) (mesure du 12 décembre 2026), trouvé %',
                (SELECT count(*) FROM t188_retire);
        END IF;
    END IF;
END $$;

\echo '=== Ce qui sera déplacé'
SELECT r.membership_id, c.code, r.atom_id, r.unit_id AS de, r.cible AS vers, r.valid_from, r.valid_to
  FROM t188_retire r JOIN commune_moderne c ON c.atom_id = r.atom_id
       AND daterange(c.valid_from, c.valid_to) @> r.valid_from
 ORDER BY r.cible, c.code;

\if :{?appliquer}
INSERT INTO p188_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t188_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t188_retire);
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, cible, niveau, valid_from, valid_to FROM t188_retire
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p188_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, unit_id, count(*) FROM p188_trace GROUP BY 1, 2 ORDER BY 1, 2;

-- Recette bloquante : au 1er janvier 1975, chaque canton de 1973 porte
-- exactement les communes du décret (plus ses fractions de La Rochelle).
DO $$
DECLARE e record;
BEGIN
    FOR e IN
        WITH attendu(unit_id, codes) AS (VALUES
            ('1723', ''),
            ('1724', '17142 17153 17190 17200 17222 17264 17291 17414'),
            ('1741', ''),
            ('1742', '17010 17028 17094 17274')),
        reel AS (
            SELECT a.unit_id,
                   coalesce((SELECT string_agg(c.code, ' ' ORDER BY c.code)
                               FROM membership m JOIN commune_moderne c ON c.atom_id = m.atom_id
                                    AND daterange(c.valid_from, c.valid_to) @> DATE '1975-01-01'
                              WHERE m.niveau = 'canton' AND m.unit_id = a.unit_id
                                AND m.periode @> DATE '1975-01-01'), '') AS codes
              FROM attendu a)
        SELECT a.unit_id, a.codes AS attendu, x.codes AS trouve
          FROM attendu a JOIN reel x USING (unit_id) WHERE a.codes <> x.codes
    LOOP
        RAISE EXCEPTION 'CANTON % EN 1975 : attendu « % », trouvé « % »', e.unit_id, e.attendu, e.trouve;
    END LOOP;
END $$;
\endif

\echo ''
\echo '=== Recette : cantons de La Rochelle au 1er janvier 1975 (communes, puis fractions)'
SELECT m.unit_id,
       string_agg(coalesce(c.code, m.atom_id), ' ' ORDER BY coalesce(c.code, m.atom_id)) AS porteurs
  FROM membership m
  LEFT JOIN commune_moderne c ON c.atom_id = m.atom_id AND daterange(c.valid_from, c.valid_to) @> DATE '1975-01-01'
 WHERE m.niveau = 'canton' AND m.unit_id IN ('1723', '1724', '1741', '1742') AND m.periode @> DATE '1975-01-01'
 GROUP BY 1 ORDER BY 1;

\endif
-- fin du § 188
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 219 — Nantes 1968-1973 : le double compte tranché pour 24557
-- ════════════════════════════════════════════════════════════════════════════
\if :_e219
-- ============================================================================
-- histgis — villes.sql § 219 : Nantes de 1968 à 1973, une seule famille de
--           fractions
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -v etape=219 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=219 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=219 -f sql/villes.sql
--
-- LE DÉFAUT. Sur [1968-01-01, 1973-09-23), deux familles d'atomes portent
-- les mêmes cantons de Nantes : `24557#4420` à `#4426` (Nantes-1 à 7, depuis
-- 1941, avec leurs circonscriptions de 1958 et les ancres des lignes de 1801
-- et 1908), et `12140#4421` à `#4426` (Nantes-2 à 7, fractions COG posées
-- sur l'atome de Doulon, sans ancre avant 1973). L'export de la
-- Loire-Atlantique montrait Nantes superposée en 1968-1972 (somme des aires
-- 3,9 fois l'union au niveau canton, 1,36 au niveau circo).
-- `cartes/a_inscrire_en_base.md`, Nantes : « le choix 12140 / 24557 reste à
-- trancher (double compte 1968-1973) ».
--
-- LA DÉCISION. Adrien, 20 décembre 2026 : « garde 24557 pour Nantes ». On
-- retire les rattachements (canton et circo) de `12140#4421` à `#4426` sur la
-- fenêtre ; ceux d'après 1973 (régime de 1973, ancres sur 12140) restent.
--
-- Garde : on refuse si l'on ne trouve pas exactement les 24 lignes mesurées
-- le 20 décembre 2026 (6 fractions × 2 niveaux × 2 périodes, toutes dans la
-- fenêtre), ou si une ancre de ces fractions vaut avant 1973.
-- Recette bloquante : au 1er janvier 1970, Nantes n'a plus que les sept
-- fractions 24557, chacune avec un canton et une circonscription.
--
-- Réversible : `p219_trace`. Rejouable. En fin de chaîne (après `218`).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p219_trace (
    quoi text NOT NULL,              -- 'retire'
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
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p219_trace WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = p219_trace.cle::bigint);
TRUNCATE p219_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p219_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t219_retire;
CREATE TEMP TABLE t219_retire AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to
  FROM membership m
 WHERE m.atom_id IN ('12140#4421', '12140#4422', '12140#4423', '12140#4424', '12140#4425', '12140#4426')
   AND m.periode && daterange('1968-01-01', '1973-09-23');

DO $$
BEGIN
    IF (SELECT count(*) FROM t219_retire) <> 24
       OR EXISTS (SELECT 1 FROM t219_retire WHERE valid_from < DATE '1968-01-01' OR valid_to > DATE '1973-09-23') THEN
        RAISE EXCEPTION 'ATTENDU : 24 lignes de 12140#4421 à #4426 dans [1968-01-01, 1973-09-23) (mesure du 20 décembre 2026), trouvé %',
            (SELECT count(*) FROM t219_retire);
    END IF;
    IF EXISTS (SELECT 1 FROM coupe_ville_ancre WHERE atom_id ~ '^12140#442[1-6]$'
                  AND (valid_from IS NULL OR valid_from < DATE '1973-09-23')) THEN
        RAISE EXCEPTION 'une ancre de 12140#4421 à #4426 vaut avant 1973 : la décision 24557 est à revoir';
    END IF;
END $$;

\echo '=== Ce qui sera retiré (attendu : 24 lignes)'
SELECT niveau, unit_id, count(*), min(valid_from), max(valid_to) FROM t219_retire GROUP BY 1, 2 ORDER BY 1, 2;

\if :{?appliquer}
INSERT INTO p219_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t219_retire;
DELETE FROM membership WHERE membership_id IN (SELECT membership_id FROM t219_retire);
\echo '=== Trace'
SELECT quoi, niveau, count(*) FROM p219_trace GROUP BY 1, 2 ORDER BY 1, 2;

DO $$
DECLARE n_frac int; n_ko int;
BEGIN
    SELECT count(DISTINCT m.atom_id) INTO n_frac
      FROM membership m JOIN atom a USING (atom_id)
     WHERE a.insee_geofla = '44109' AND a.atom_id LIKE '%#%' AND m.niveau = 'canton'
       AND m.periode @> DATE '1970-01-01';
    SELECT count(*) INTO n_ko FROM (VALUES ('24557#4420'), ('24557#4421'), ('24557#4422'), ('24557#4423'),
                                           ('24557#4424'), ('24557#4425'), ('24557#4426')) v(atom_id)
     WHERE (SELECT count(DISTINCT niveau) FROM membership m
             WHERE m.atom_id = v.atom_id AND m.periode @> DATE '1970-01-01') <> 2;
    IF n_frac <> 7 OR n_ko <> 0 THEN
        RAISE EXCEPTION 'RECETTE : au 1970-01-01, % fractions de Nantes avec canton (attendu 7), % fractions 24557 sans canton ou sans circo', n_frac, n_ko;
    END IF;
    RAISE NOTICE 'recette : Nantes au 1970-01-01, 7 fractions 24557, chacune canton et circo';
END $$;
\endif

\endif
-- fin du § 219
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 220 — Val-de-Marne 1976-1985 : la circonscription de 1967 des villes
-- ════════════════════════════════════════════════════════════════════════════
\if :_e220
-- ============================================================================
-- histgis — villes.sql § 220 : Vincennes, Fontenay-sous-Bois et Villejuif de
--           1976 à 1985, fractions cantonales sans circonscription
--
--   psql -d histgis -v etape=220 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=220 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=220 -f sql/villes.sql
--
-- LE DÉFAUT. Le décret de 1976 (7 mars) redécoupe les cantons du Val-de-Marne ;
-- les fractions nouvelles de ces trois villes n'ont pas de circonscription de
-- 1967 sur [1976-03-07, 1985-03-10) (`sql/diag/circo_villes_coupees.sql`) :
-- Vincennes-Fontenay-Sud (sur Vincennes 40749 et Fontenay 14286), la part de
-- Vincennes dans Fontenay-sous-Bois-Ouest (40749#9430), et les parts de
-- Villejuif dans L'Haÿ-les-Roses, Ivry-sur-Seine-Ouest et Le Kremlin-Bicêtre
-- (40231#9412, #9414, #9416).
--
-- LA RÈGLE. Les circonscriptions de 1967 (loi 66-1022) sont faites des
-- cantons du décret du 20 juillet 1967 et ne changent pas avec les cantons de
-- 1976, jusqu'à la loi 86-825. Or de 1968 à 1976 chacune de ces villes est
-- ENTIÈRE dans une seule circonscription (base, atome et fractions de la ville
-- confondus : Vincennes et Fontenay en 7e,
-- Villejuif en 1re), et ses autres fractions de 1976 la gardent. Chaque
-- fraction prend donc la circonscription de sa ville : aucune ligne à tracer.
-- Garde : on refuse si la ville n'a pas exactement cette circonscription au
-- 1er janvier 1975, si la fraction a déjà une circonscription sur la période,
-- ou si elle n'y a pas de canton. RÈGLE appliquée le 21 décembre 2026 (trou
-- signalé dans RESTE_A_FAIRE), à valider par Adrien.
--
-- ET LES CIRCONSCRIPTIONS AVANT LE CANTON (même jour, vu à l'export : Villejuif
-- 1976 superposé, 2,19). Dix fractions créées par le décret de 1985 (10 mars)
-- ont une circonscription de 1967 dès le 1976-03-07 (Champigny 11051#9443,
-- Saint-Maur 33527#9445, Villejuif 40231#9448, Villeneuve-Saint-Georges
-- 40371#9429 et #9447, Vincennes 40749#9439, Vitry 40890#9449, Alfortville
-- 408#9401 et #9440, Créteil 7959#9441). Elles n'existent pas avant 1985 :
-- `99` les compte parmi les fractions de la ville sans leur trouver de morceau
-- et refuse toute la découpe (« fractions et morceaux ne se répondent pas »),
-- d'où Villejuif superposée à l'export en 1976-1984. Leur circonscription
-- commence désormais avec leur canton. Villeneuve-Saint-Georges et Alfortville,
-- entières dans un canton de 1976 à 1985, n'avaient de circonscription que par
-- ces fractions : l'atome entier reçoit celle de 1968-1976 sur cette période.
--
-- ET LA PART DE VINCENNES DANS FONTENAY-SOUS-BOIS-OUEST (40749#9430, 1968-1985)
-- n'a pas de géométrie (`atom_geom`), quand ses sœurs ont la commune du COG
-- (`fraction_cog`) : le treillis l'ignore, `99` refuse Vincennes. Elle reçoit
-- la géométrie de sa sœur 40749#9431, comme `175` l'a fait pour les fractions
-- de 1976.
--
-- Réversible : `p220_trace` (les lignes raccourcies y sont gardées entières).
-- Rejouable. Après `216` et `217`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p220_trace (
    quoi text NOT NULL,              -- 'membership' (posé)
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
DELETE FROM atom_geom g USING p220_trace t
 WHERE t.quoi = 'atom_geom' AND t.cle = g.atom_id;
DELETE FROM membership m USING p220_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p220_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
TRUNCATE p220_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p220_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t220_pose;
CREATE TEMP TABLE t220_pose (atom_id text, ville text, unit_id text, valid_from date, valid_to date);
INSERT INTO t220_pose VALUES
('14286#C94-Vincennes-Fontenay-Sud', '14286', '94-07@1967', '1976-03-07', '1985-03-10'),
('40749#C94-Vincennes-Fontenay-Sud', '40749', '94-07@1967', '1976-03-07', '1985-03-10'),
('40749#9430',                       '40749', '94-07@1967', '1976-03-07', '1985-03-10'),
('40231#9412',                       '40231', '94-01@1967', '1976-03-07', '1985-03-10'),
('40231#9414',                       '40231', '94-01@1967', '1976-03-07', '1985-03-10'),
('40231#9416',                       '40231', '94-01@1967', '1976-03-07', '1985-03-10'),
('40371',                            '40371', '94-08@1967', '1976-03-07', '1985-03-10'),
('408',                              '408',   '94-04@1967', '1976-03-07', '1985-03-10');

DROP TABLE IF EXISTS t220_avance;
CREATE TEMP TABLE t220_avance AS
SELECT m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to,
       (SELECT min(c.valid_from) FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'canton') AS debut_canton
  FROM membership m
 WHERE m.niveau = 'circo' AND m.atom_id LIKE '%#%' AND m.unit_id LIKE '94-%@1967'
   AND m.valid_from = DATE '1976-03-07'
   AND m.valid_from < (SELECT coalesce(min(c.valid_from), DATE '9999-01-01') FROM membership c
                        WHERE c.atom_id = m.atom_id AND c.niveau = 'canton');
\echo '=== Circonscriptions qui précèdent le canton de leur fraction (attendu : 10, toutes au 1985-03-10)'
SELECT atom_id, unit_id, valid_from, valid_to, debut_canton FROM t220_avance ORDER BY 1;

\echo '=== Circonscriptions à poser (attendu : 8, aucune « refus »)'
SELECT p.atom_id, p.unit_id, p.valid_from, p.valid_to,
       CASE WHEN (SELECT string_agg(DISTINCT m.unit_id, ',') FROM membership m JOIN atom a ON a.atom_id = m.atom_id WHERE a.cassini = p.ville AND m.niveau = 'circo' AND m.periode @> DATE '1975-01-01') IS DISTINCT FROM p.unit_id
                 THEN 'refus : la ville n''est pas entière dans cette circonscription en 1975'
            WHEN EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
                          AND m.periode && daterange(p.valid_from, p.valid_to))
                 THEN 'refus : circonscription déjà posée'
            WHEN NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                          AND m.periode @> daterange(p.valid_from, p.valid_to))
                 THEN 'refus : pas de canton sur toute la période'
            ELSE 'ok' END AS etat
  FROM t220_pose p ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t220_pose p
                WHERE (SELECT string_agg(DISTINCT m.unit_id, ',') FROM membership m
                        JOIN atom a ON a.atom_id = m.atom_id WHERE a.cassini = p.ville AND m.niveau = 'circo' AND m.periode @> DATE '1975-01-01') IS DISTINCT FROM p.unit_id
                   OR EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'circo'
                               AND m.periode && daterange(p.valid_from, p.valid_to))
                   OR NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                               AND m.periode @> daterange(p.valid_from, p.valid_to))) THEN
        RAISE EXCEPTION '220 : un refus (voir la table ci-dessus)';
    END IF;
    IF (SELECT count(*) FROM t220_avance) <> 10
       OR EXISTS (SELECT 1 FROM t220_avance WHERE debut_canton <> DATE '1985-03-10' OR valid_to <= DATE '1985-03-10') THEN
        RAISE EXCEPTION '220 : % circonscriptions avant canton, 10 attendues au 1985-03-10', (SELECT count(*) FROM t220_avance);
    END IF;
END $$;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT '40749#9430', geom, source, partagee FROM atom_geom
 WHERE atom_id = '40749#9431'
   AND NOT EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '40749#9430');
INSERT INTO p220_trace (quoi, cle, atom_id)
SELECT 'atom_geom', '40749#9430', '40749#9430'
 WHERE EXISTS (SELECT 1 FROM atom_geom WHERE atom_id = '40749#9430');
INSERT INTO p220_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t220_avance;
DELETE FROM membership m USING t220_avance t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, debut_canton, valid_to FROM t220_avance
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p220_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'circo', valid_from, valid_to FROM t220_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p220_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, unit_id, count(*) FROM p220_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

\endif
-- fin du § 220
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 221 — Douze villes coupées : la circonscription d'une fraction
--         commence avec son canton
-- ════════════════════════════════════════════════════════════════════════════
\if :_e221
-- ============================================================================
-- histgis — villes.sql § 221 (21 décembre 2026)
--
--   psql -d histgis -v etape=221 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=221 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=221 -f sql/villes.sql
--
-- LE DÉFAUT. Le motif trouvé au Val-de-Marne par `220`, cherché dans toute la
-- base : 85 circonscriptions de fractions commencent avant le premier canton
-- de la fraction (le plus souvent au 1986-11-24 pour une fraction cantonale
-- de 1992 ou 1998). Une fraction sans canton n'a pas de territoire à la date.
-- Dans une ville qui a des lignes de canton, `99` la compte parmi les fractions
-- sans lui trouver de morceau et refuse toute la découpe : les cantons de la
-- ville sortent superposés.
--
-- LE REMÈDE. Pour les douze villes où c'est le cas (lignes de canton dans
-- la fenêtre) et où la ville garde toutes ses circonscriptions, la circonscription de la fraction commence à son premier canton ;
-- celle qui finit avant est retirée. Essai du 21 décembre (partition `99`
-- dans une transaction annulée, avant / après) : Carcassonne, Cherbourg,
-- Béthune, Boulogne-sur-Mer, Albi, Castres, Hyères, Auxerre (1990), Colombes,
-- Argenteuil (1980) passent ; Lisieux et Brest passent de
-- « fractions et morceaux ne se répondent pas » à « aire perdue ou en trop »
-- (autre défaut, laissé). Garde : la ville garde une circonscription sur
-- chacun de ses atomes qui ont un canton dans la fenêtre, et toutes les
-- circonscriptions qu'elle avait. RENNES en est exclue : en 1986-1992 ses
-- circonscriptions 35-01 et 35-05 ne tiennent que par des fractions de 1992
-- sans canton (la base n'a que quatre morceaux cantonaux en 1990) ; les
-- retirer effacerait deux circonscriptions de la ville. TOULON en est sortie
-- le même jour : ses fractions VI à IX n'étaient pas sans canton à tort, c'est
-- leur canton de 1973 qui manquait (`223`, joué avant).
--
-- LAISSÉS : Rennes (ci-dessus), les 22 autres villes du motif, sans ligne de canton dans la fenêtre
-- (Perpignan 1986-1998 a des fractions en 66-01 et en 66-03 sans canton : une
-- découpe à deux niveaux qui manque, pas une date fausse), et Sarcelles
-- 1968-1976, dont l'atome entier perdrait sa circonscription. Liste par la
-- requête du paragraphe ci-dessous sans le filtre des villes.
--
-- Réversible : `p221_trace`. Rejouable. Après `220`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p221_trace (
    quoi text NOT NULL,              -- 'retire' (ligne d'origine), 'membership' (posé)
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
DELETE FROM membership m USING p221_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p221_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
TRUNCATE p221_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p221_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t221_av;
CREATE TEMP TABLE t221_av AS
SELECT m.membership_id, m.atom_id, a.cassini, a.insee_geofla::text AS insee, m.unit_id, m.niveau,
       m.valid_from, m.valid_to,
       (SELECT min(c.valid_from) FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'canton') AS c0
  FROM membership m JOIN atom a ON a.atom_id = m.atom_id
 WHERE m.niveau = 'circo' AND m.atom_id LIKE '%#%'
   AND a.insee_geofla::text IN ('11069', '14366', '29019', '50129', '62119', '62160',
                                '81004', '81065', '83069', '89024', '92025', '95018');
DELETE FROM t221_av WHERE c0 IS NULL OR c0 <= valid_from;

\echo '=== Circonscriptions avant canton, par ville (attendu : 12 villes, 19 lignes)'
SELECT insee, count(*), min(valid_from), max(least(c0, valid_to)) AS jusqu_a,
       string_agg(atom_id || ' ' || unit_id, ', ' ORDER BY atom_id) FROM t221_av GROUP BY 1 ORDER BY 1;

\echo '=== Garde : atomes de ces villes avec un canton et plus aucune circonscription (attendu : aucun)'
DROP TABLE IF EXISTS t221_trou;
CREATE TEMP TABLE t221_trou AS
SELECT DISTINCT v.insee, x.atom_id
  FROM (SELECT insee, cassini, min(valid_from) d, max(least(c0, valid_to)) f FROM t221_av GROUP BY 1, 2) v
  JOIN atom x ON x.cassini = v.cassini
  JOIN membership k ON k.atom_id = x.atom_id AND k.niveau = 'canton' AND k.periode && daterange(v.d, v.f)
 WHERE NOT EXISTS (SELECT 1 FROM membership q
                    WHERE q.atom_id = x.atom_id AND q.niveau = 'circo'
                      AND q.periode && (k.periode * daterange(v.d, v.f))
                      AND q.membership_id NOT IN (SELECT membership_id FROM t221_av));
SELECT * FROM t221_trou ORDER BY 1, 2;

\echo '=== Garde : circonscriptions qu''une ville perdrait (attendu : aucune)'
DROP TABLE IF EXISTS t221_perd;
CREATE TEMP TABLE t221_perd AS
SELECT DISTINCT t.insee, t.unit_id
  FROM t221_av t
 WHERE NOT EXISTS (SELECT 1 FROM membership q JOIN atom x ON x.atom_id = q.atom_id
                    WHERE x.cassini = t.cassini AND q.niveau = 'circo' AND q.unit_id = t.unit_id
                      AND q.periode && daterange(t.valid_from, t.c0)
                      AND q.membership_id NOT IN (SELECT membership_id FROM t221_av));
SELECT * FROM t221_perd ORDER BY 1, 2;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(DISTINCT insee) FROM t221_av) <> 12 OR EXISTS (SELECT 1 FROM t221_trou)
       OR EXISTS (SELECT 1 FROM t221_perd) THEN
        RAISE EXCEPTION '221 : % villes (12 attendues), % atomes laissés sans circonscription, ou une circonscription perdue',
            (SELECT count(DISTINCT insee) FROM t221_av), (SELECT count(*) FROM t221_trou);
    END IF;
END $$;
INSERT INTO p221_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t221_av;
DELETE FROM membership m USING t221_av t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, c0, valid_to FROM t221_av WHERE valid_to > c0
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p221_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p221_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 221
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 222 — Huit villes entières dans un canton : la circonscription passe des
--         fractions à l'atome entier
-- ════════════════════════════════════════════════════════════════════════════
\if :_e222
-- ============================================================================
-- histgis — villes.sql § 222 (21 décembre 2026)
--
--   psql -d histgis -v etape=222 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=222 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=222 -f sql/villes.sql
--
-- La suite de `221`, pour les villes qu'il laissait parce que l'atome entier y
-- aurait perdu sa circonscription. Dans chacune, l'atome entier a un canton sur
-- la fenêtre et AUCUNE circonscription ; deux fractions qui n'ont pas encore de
-- canton la portent à sa place (une seule circonscription pour les deux) :
-- Thonon-les-Bains 1986-1998 (74-05), Corbeil-Essonnes, Évry, Massy,
-- Savigny-sur-Orge, Garges-lès-Gonesse, Cergy 1976-1985, Sarcelles 1968-1976.
-- Comme Villeneuve-Saint-Georges et Alfortville par `220` : l'atome entier
-- reçoit la circonscription sur la fenêtre (Cergy l'a déjà), et celle des
-- fractions commence à leur premier canton. Garde : une seule circonscription
-- par ville, l'atome entier a un canton sur toute la fenêtre.
--
-- Réversible : `p222_trace`. Rejouable. Après `221`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p222_trace (
    quoi text NOT NULL,              -- 'retire' (ligne d'origine), 'membership' (posé)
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
DELETE FROM membership m USING p222_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p222_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
TRUNCATE p222_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p222_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t222_av;
CREATE TEMP TABLE t222_av AS
SELECT m.membership_id, m.atom_id, a.cassini, a.insee_geofla::text AS insee, m.unit_id, m.niveau,
       m.valid_from, m.valid_to,
       (SELECT min(c.valid_from) FROM membership c WHERE c.atom_id = m.atom_id AND c.niveau = 'canton') AS c0
  FROM membership m JOIN atom a ON a.atom_id = m.atom_id
 WHERE m.niveau = 'circo' AND m.atom_id LIKE '%#%'
   AND a.insee_geofla::text IN ('74281', '91174', '91228', '91377', '91589', '95127', '95268', '95585');
DELETE FROM t222_av WHERE c0 IS NULL OR c0 <= valid_from;

DROP TABLE IF EXISTS t222_entier;
CREATE TEMP TABLE t222_entier AS
SELECT cassini, insee, min(unit_id) AS unit_id, count(DISTINCT unit_id) AS n_circo,
       min(valid_from) AS du, max(c0) AS au,
       EXISTS (SELECT 1 FROM membership k WHERE k.atom_id = t.cassini AND k.niveau = 'canton'
                  AND k.periode @> daterange(min(t.valid_from), max(t.c0))) AS canton_entier,
       EXISTS (SELECT 1 FROM membership k WHERE k.atom_id = t.cassini AND k.niveau = 'circo'
                  AND k.periode && daterange(min(t.valid_from), max(t.c0))) AS circo_deja
  FROM t222_av t GROUP BY cassini, insee;

\echo '=== Fractions (attendu : 16) et atomes entiers (attendu : 8 villes, une circonscription, canton_entier)'
SELECT insee, atom_id, unit_id, valid_from, valid_to, c0 FROM t222_av ORDER BY 1, 2;
SELECT * FROM t222_entier ORDER BY insee;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t222_av) <> 16 OR (SELECT count(*) FROM t222_entier) <> 8
       OR EXISTS (SELECT 1 FROM t222_entier WHERE n_circo <> 1 OR NOT canton_entier) THEN
        RAISE EXCEPTION '222 : état inattendu (voir les tables ci-dessus)';
    END IF;
END $$;
INSERT INTO p222_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t222_av;
DELETE FROM membership m USING t222_av t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, c0, valid_to FROM t222_av WHERE valid_to > c0
    UNION ALL
    SELECT cassini, unit_id, 'circo', du, au FROM t222_entier WHERE NOT circo_deja
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p222_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p222_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 222
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 223 — Toulon 1973-1998 : les cantons I, II et VI à IX du décret 73-771
-- ════════════════════════════════════════════════════════════════════════════
\if :_e223
-- ============================================================================
-- histgis — villes.sql § 223 (21 décembre 2026)
--
--   psql -d histgis -v etape=223 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=223 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=223 -f sql/villes.sql
--
-- SOURCE. Décret n° 73-771 du 2 août 1973 (JO du 4 août 1973,
-- jorf_txt/JORF_19730804_180_col.txt l. 3395-3480) : neuf cantons Toulon-I à
-- IX, tous « portion de territoire de la ville de Toulon ». Les lignes
-- `83137-1973-A` à `-R` (coupes_ville.csv) et les ancres datées 1973-09-23 →
-- 2013-01-01 sont posées depuis décembre : I = 37812#8327, II #8328, III #8329,
-- IV #8330, V #8331, VI #8332, VII #8333, VIII #8334, IX #8335 (note de la
-- ligne A ; aucun changement des cantons de Toulon de 1973 à 2014).
--
-- LE DÉFAUT (a_inscrire n° 46, note de la ligne A). La base n'a III, IV et V
-- qu'en 1973-1998 ; I, II et VI à IX n'ont de canton qu'au 1998-03-15 (COG).
-- `99` refusait donc Toulon de 1973 à 1998 (cinq fractions, trois morceaux) et
-- la ville sortait superposée ; de 1986 à 1998, ses circonscriptions aussi
-- (2,000).
--
-- LE REMÈDE. Les six fractions reçoivent leur canton du 1973-09-23 (premières
-- cantonales sous le décret) au 1998-03-15. Les unités sont celles de la base
-- (8327 « Toulon-Est », 8328 « Toulon-Ouest » : noms de 1941, à revoir avec
-- l'entrée n° 46). Leurs circonscriptions de 1986 sont déjà en base ; de 1973
-- à 1986, Toulon est découpée à deux niveaux (`217`) et les fractions
-- cantonales n'ont pas de circonscription. Garde : aucune de ces six fractions
-- n'a de canton sur la période. Joué AVANT `221`.
--
-- Réversible : `p223_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p223_trace (
    quoi text NOT NULL,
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
DELETE FROM membership m USING p223_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p223_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p223_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t223_pose;
CREATE TEMP TABLE t223_pose (atom_id text, unit_id text, valid_from date, valid_to date);
INSERT INTO t223_pose VALUES
  ('37812#8327', '8327', '1973-09-23', '1998-03-15'),   -- Toulon-I
  ('37812#8328', '8328', '1973-09-23', '1998-03-15'),   -- Toulon-II
  ('37812#8332', '8332', '1973-09-23', '1998-03-15'),   -- Toulon-VI
  ('37812#8333', '8333', '1973-09-23', '1998-03-15'),   -- Toulon-VII
  ('37812#8334', '8334', '1973-09-23', '1998-03-15'),   -- Toulon-VIII
  ('37812#8335', '8335', '1973-09-23', '1998-03-15');   -- Toulon-IX

\echo '=== Cantons à poser (attendu : 6 « ok »)'
SELECT p.*, CASE WHEN EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = 'canton'
                                AND m.periode && daterange(p.valid_from, p.valid_to)) THEN 'refus : canton déjà posé'
                 WHEN NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = 'canton') THEN 'refus : unité absente'
                 WHEN NOT EXISTS (SELECT 1 FROM coupe_ville_ancre a WHERE a.atom_id = p.atom_id
                                    AND coalesce(a.valid_from, DATE '0001-01-01') <= p.valid_from
                                    AND coalesce(a.valid_to, DATE '9999-01-01') >= p.valid_to) THEN 'refus : pas d''ancre'
                 ELSE 'ok' END AS etat
  FROM t223_pose p ORDER BY 1;

\if :{?appliquer}
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t223_pose p WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id
                  AND m.niveau = 'canton' AND m.periode && daterange(p.valid_from, p.valid_to))) THEN
        RAISE EXCEPTION '223 : une fraction a déjà un canton sur 1973-1998';
    END IF;
END $$;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, 'canton', valid_from, valid_to FROM t223_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p223_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p223_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 223
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 224 — Quatorze villes découpées en décembre 2026 : les cantons qui manquent
-- ════════════════════════════════════════════════════════════════════════════
\if :_e224
-- NE PAS JOUER SEUL : il ouvre des trous de circonscription (1958-1986) dans
-- sept villes que referme le lot 2 de trous_reports.sql § 217 (a_inscrire n° 284).
-- ============================================================================
-- histgis — villes.sql § 224 (22 décembre 2026, validé par Adrien le même jour)
--
--   psql -d histgis -v etape=224 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=224 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=224 -f sql/villes.sql
--
-- LE DÉFAUT. Des lignes et des ancres datées sont posées (coupes_ville.csv),
-- mais les fractions n'ont pas de canton à ces dates : la ville reste entière
-- ou partielle sur la carte.
--
-- LE REMÈDE. 49 appartenances de fraction à poser ; et, de 1968 à 1973, douze
-- lignes au mauvais code à retirer : la commune entière sous un seul de ses
-- cantons (Brest 5761, Amiens 659, Pau 26299), et des fractions sous le code
-- d'un canton rural (Toulon sous Tavernes ; Strasbourg sous Saverne et sous
-- Truchtersheim). Les lignes retirées sont gardées dans la trace.
--
-- SOURCES
--   86194 27358#8633 : decret 73-676
--   86194 27358#8634 : decret 73-676
--   86194 27358#8635 : decret 73-676
--   82121 23155#8227 : decret 73-676
--   82121 23155#8228 : decret 73-676
--   66136 26522#6620 : decrets 73-819 / 82-84 / 85
--   66136 26522#6621 : decrets 73-819 / 82-84
--   66136 26522#6622 : decrets 73-819 / 82-84
--   66136 26522#6623 : decrets 73-819 / 82-84
--   66136 26522#6625 : decret 82-84
--   66136 26522#6626 : decret 82-84
--   66136 26522#6624 : decret du 31 janvier 1985
--   76540 29752#7668 : decret 1982 art. 6
--   76351 16104#7627 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7629 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7630 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7631 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7632 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7656 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7657 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7658 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   76351 16104#7659 : decret 82-97 (renumerote en 1991 ; II de 1982 = 16833#7628 reuni en 1991)
--   51454 28831#5138 : decret 73-665
--   51454 28831#5139 : decret 73-665
--   51454 28831#5140 : decret 73-665
--   51454 28831#5141 : decret 73-665
--   51454 28831#5142 : decret 82-32
--   57463 11767#5746 : decret du 25 janvier 1982
--   71076 7729#7153 : decret 73-769 (Peripherie)
--   67482 36842#6727 : Gaudillere p. 503 puis decret du 22 janvier 1962 (Est puis 1er)
--   67482 36842#6728 : Gaudillere p. 503 puis decret du 22 janvier 1962 (Nord puis 2e)
--   67482 36842#6736 : decret du 22 janvier 1962
--   67482 36842#6737 : decret du 22 janvier 1962
--   67482 36842#6738 : decret du 22 janvier 1962
--   67482 36842#6739 : decret du 22 janvier 1962
--   06088 24984#0632 : decret du 19 janvier 1955 (canton 5 ; avec Falicon La Trinite Saint-Andre)
--   06088 24984#0633 : decret du 19 janvier 1955 (canton 6)
--   29019 5761#2903 : trois cantons depuis l'an X (l'atome entier 5761 sous 2905 est a retirer)
--   29019 5761#2904 : idem
--   29019 5761#2905 : idem
--   80021 659#8007 : recensement de 1968 : quatre cantons Nord-Est Nord-Ouest Sud-Est Sud-Ouest
--   80021 659#8008 : idem
--   80021 659#8009 : idem
--   80021 659#8010 : idem
--   83137 37812#8327 : decret du 28 janvier 1964 ; recensement de 1968
--   83137 37812#8328 : idem (2e canton inchange)
--   83137 37812#8331 : idem (5e canton ; la base commence en 1968)
--   64445 26299#6430 : l'atome entier 26299 est a Pau-Ouest de 1968 a 1973 ; recensement de 1968 : Est 59 451 et Ouest 16 776 habitants dans la ville
--   64445 26299#6431 : idem (retirer 26299 -> 6431 sur la periode)
--
-- NON TRAITÉ : Bayonne-Nord 1973-1982 (6452), dont la fraction n'existe pas.
-- CIRCONSCRIPTIONS des mêmes fractions, sans quoi leur sol n'en a pas : la liste
-- du département pour Nice (1955-1958) et Strasbourg (1945-1958), comme les
-- autres fractions de la ville ; à Brest (1968-1973) les trois fractions
-- prennent la 29-02 de la commune entière, qui la perd.
-- MIS DE CÔTÉ (Adrien, 22 décembre 2026 : « les villes sans source, on laisse de
-- côté pour le moment ») : Toulon 1964-1973 et Pau 1968-1973, dont les limites
-- internes sont supposées (n° 283). `-v sans_source=1` les ajoute.
-- Jouer d'abord `98` (ancres), puis le § 217 avec son lot 2.
-- Réversible : `p224_trace`. Rejouable.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p224_trace (
    quoi text NOT NULL,
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p224_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM p224_trace WHERE quoi = 'retire';
TRUNCATE p224_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t224_pose;
CREATE TEMP TABLE t224_pose (insee text, atom_id text, unit_id text, valid_from date, valid_to date);
INSERT INTO t224_pose VALUES
  ('86194', '27358#8633', '8633', '1973-09-23', '1982-03-14'),
  ('86194', '27358#8634', '8634', '1973-09-23', '1982-03-14'),
  ('86194', '27358#8635', '8635', '1973-09-23', '1982-03-14'),
  ('82121', '23155#8227', '8227', '1973-09-23', '1992-03-22'),
  ('82121', '23155#8228', '8228', '1973-09-23', '1992-03-22'),
  ('66136', '26522#6620', '6620', '1973-09-23', '1998-03-15'),
  ('66136', '26522#6621', '6621', '1973-09-23', '1998-03-15'),
  ('66136', '26522#6622', '6622', '1973-09-23', '1998-03-15'),
  ('66136', '26522#6623', '6623', '1973-09-23', '1998-03-15'),
  ('66136', '26522#6625', '6625', '1982-03-14', '1998-03-15'),
  ('66136', '26522#6626', '6626', '1982-03-14', '1998-03-15'),
  ('66136', '26522#6624', '6624', '1985-03-10', '1998-03-15'),
  ('76540', '29752#7668', '7668', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7627', '7627', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7629', '7629', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7630', '7630', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7631', '7631', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7632', '7632', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7656', '7656', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7657', '7657', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7658', '7658', '1982-03-14', '1992-03-22'),
  ('76351', '16104#7659', '7659', '1982-03-14', '1992-03-22'),
  ('51454', '28831#5138', '5138', '1973-09-23', '1985-03-10'),
  ('51454', '28831#5139', '5139', '1973-09-23', '1985-03-10'),
  ('51454', '28831#5140', '5140', '1973-09-23', '1985-03-10'),
  ('51454', '28831#5141', '5141', '1973-09-23', '1985-03-10'),
  ('51454', '28831#5142', '5142', '1982-03-14', '1985-03-10'),
  ('57463', '11767#5746', '5746', '1982-03-14', '1992-03-22'),
  ('71076', '7729#7153', '7153', '1973-09-23', '1985-03-10'),
  ('67482', '36842#6727', '6727', '1941-01-01', '1973-09-23'),
  ('67482', '36842#6728', '6728', '1941-01-01', '1973-09-23'),
  ('67482', '36842#6736', '6736', '1962-01-27', '1973-09-23'),
  ('67482', '36842#6737', '6737', '1962-01-27', '1973-09-23'),
  ('67482', '36842#6738', '6738', '1962-01-27', '1973-09-23'),
  ('67482', '36842#6739', '6739', '1962-01-27', '1968-01-01'),
  ('06088', '24984#0632', '0632', '1955-01-21', '1973-09-23'),
  ('06088', '24984#0633', '0633', '1955-01-21', '1973-09-23'),
  ('29019', '5761#2903', '2903', '1968-01-01', '1973-09-23'),
  ('29019', '5761#2904', '2904', '1968-01-01', '1973-09-23'),
  ('29019', '5761#2905', '2905', '1968-01-01', '1973-09-23'),
  ('80021', '659#8007', '8007', '1968-01-01', '1973-09-23'),
  ('80021', '659#8008', '8008', '1968-01-01', '1973-09-23'),
  ('80021', '659#8009', '8009', '1968-01-01', '1973-09-23'),
  ('80021', '659#8010', '8010', '1968-01-01', '1973-09-23'),
  ('83137', '37812#8327', '8327', '1964-01-28', '1973-09-23'),
  ('83137', '37812#8328', '8328', '1964-01-28', '1973-09-23'),
  ('83137', '37812#8331', '8331', '1964-01-28', '1968-01-01'),
  ('64445', '26299#6430', '6430', '1968-01-01', '1973-09-23'),
  ('64445', '26299#6431', '6431', '1968-01-01', '1973-09-23');

ALTER TABLE t224_pose ADD COLUMN niveau text NOT NULL DEFAULT 'canton';
INSERT INTO t224_pose VALUES
  ('06088', '24984#0632', 'L0601@1945', '1955-01-21', '1958-01-01', 'circo'),
  ('06088', '24984#0633', 'L0601@1945', '1955-01-21', '1958-01-01', 'circo'),
  ('67482', '36842#6727', 'L6701@1945', '1945-01-01', '1958-01-01', 'circo'),
  ('67482', '36842#6728', 'L6701@1945', '1945-01-01', '1958-01-01', 'circo'),
  ('29019', '5761#2903', '29-02@1958', '1968-01-01', '1973-09-23', 'circo'),
  ('29019', '5761#2904', '29-02@1958', '1968-01-01', '1973-09-23', 'circo'),
  ('29019', '5761#2905', '29-02@1958', '1968-01-01', '1973-09-23', 'circo');

DROP TABLE IF EXISTS t224_retire;
CREATE TEMP TABLE t224_retire (atom_id text, unit_id text, valid_from date, valid_to date);
INSERT INTO t224_retire VALUES
  ('5761', '2905', '1968-01-01', '1973-09-23'),
  ('659', '8007', '1968-01-01', '1973-09-23'),
  ('26299', '6431', '1968-01-01', '1973-09-23'),
  ('37812#8326', '8326', '1968-01-01', '1973-09-23'),
  ('36842#6721', '6721', '1968-01-01', '1973-09-23'),
  ('36842#6731', '6731', '1968-01-01', '1973-09-23');

ALTER TABLE t224_retire ADD COLUMN niveau text NOT NULL DEFAULT 'canton';
INSERT INTO t224_retire VALUES ('5761', '29-02@1958', '1968-01-01', '1973-09-23', 'circo');

\if :{?sans_source}
\else
DELETE FROM t224_pose WHERE insee IN ('83137', '64445');
DELETE FROM t224_retire WHERE split_part(atom_id, '#', 1) IN ('37812', '26299');
\endif

DROP TABLE IF EXISTS t224_etat;
CREATE TEMP TABLE t224_etat AS
SELECT p.*, CASE WHEN EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                                AND m.periode && daterange(p.valid_from, p.valid_to)) THEN 'refus : déjà posé'
                 WHEN NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id) THEN 'refus : fraction absente'
                 WHEN NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau) THEN 'refus : unité absente'
                 WHEN EXISTS (SELECT 1 FROM unnest(ARRAY[p.valid_from, p.valid_to - 1]) j(d)
                               WHERE NOT EXISTS (SELECT 1 FROM coupe_ville_ancre a WHERE a.atom_id = p.atom_id
                                      AND coalesce(a.valid_from, DATE '0001-01-01') <= j.d
                                      AND coalesce(a.valid_to, DATE '9999-01-01') > j.d)) THEN 'refus : pas d''ancre'
                 ELSE 'ok' END AS etat
  FROM t224_pose p;
\echo '=== À poser (attendu : 44 cantons et 7 circonscriptions « ok » ; 49 et 7 avec sans_source)'
SELECT niveau, etat, count(*) FROM t224_etat GROUP BY 1, 2 ORDER BY 1, 2;
SELECT * FROM t224_etat WHERE etat <> 'ok' ORDER BY 1, 2;
\echo '=== Lignes à retirer (attendu : 9 ; 13 avec sans_source)'
SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to
  FROM membership m JOIN t224_retire r USING (atom_id, unit_id, niveau)
 WHERE m.valid_from >= r.valid_from AND m.valid_to <= r.valid_to ORDER BY 1, 3;

\if :{?appliquer}
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t224_etat WHERE etat <> 'ok') THEN
        RAISE EXCEPTION '224 : au moins une appartenance est refusée, voir la liste';
    END IF;
END $$;
WITH del AS (
    DELETE FROM membership m USING t224_retire r
     WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id AND m.niveau = r.niveau
       AND m.valid_from >= r.valid_from AND m.valid_to <= r.valid_to
    RETURNING m.membership_id, m.atom_id, m.unit_id, m.niveau, m.valid_from, m.valid_to)
INSERT INTO p224_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM del;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t224_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p224_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p224_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 224
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 225 — Le Havre, Lille, Douai, Lyon, Montauban : rattachements qui empêchent la découpe
-- ════════════════════════════════════════════════════════════════════════════
\if :_e225
-- ============================================================================
-- histgis — villes.sql § 225 (22 décembre 2026, validé par Adrien le même jour)
--
--   psql -d histgis -v etape=225 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=225 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=225 -f sql/villes.sql
--
-- LE DÉFAUT. `99` refuse toute la découpe d'une ville dès qu'une fraction n'a
-- pas de morceau, ou qu'elle est portée aussi par la commune entière : ses
-- cantons sortent superposés (a_inscrire_en_base.md n° 285 et 286).
--
-- LE REMÈDE, ligne par ligne :
--   Le Havre-Est (16833#7629) existe dès 1815 en base ; il naît de la loi du
--     21 mai 1864. Canton et circonscriptions commencent à cette date.
--   Lomme (19581#5974) a la circonscription 59-11 dans Lille dès 1986, et son
--     canton n'y entrait qu'au 1er janvier 2001. L'association date du 27 février
--     2000 (insee_mvt) ; l'ANR, les lignes et l'ancre commencent au 1er janvier
--     2000, jour où la commune de Lomme (19872) s'arrête : les deux y commencent.
--   Montauban (23155#8229, #8230) : cantons de 1992, circonscription dès 1986.
--   Douai-Nord-Est (12105#5977) a la circonscription 59-17 dès 1986 ; son
--     canton commence au 20 mars 1994. Même défaut que `221`.
--   Lyon (20464, commune entière) est rattaché en 1954 à 6999 « cantons réunis »
--     et à la liste de 1945, en plus de ses douze fractions : retiré.
--
-- Réversible : `p225_trace`. Rejouable. Après `221` et `222`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p225_trace (
    quoi text NOT NULL,              -- 'retire' (ligne d'origine), 'membership' (posé)
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
DELETE FROM membership m USING p225_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p225_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
TRUNCATE p225_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

-- `debut` : premier jour où la fraction existe dans la ville. Pour Lyon, la
-- commune entière n'a plus rien sur la fenêtre.
DROP TABLE IF EXISTS t225_av;
CREATE TEMP TABLE t225_av AS
SELECT m.membership_id, m.atom_id, a.cassini, m.unit_id, m.niveau, m.valid_from, m.valid_to, c.debut
  FROM (VALUES ('16833#7629', DATE '1815-01-01', DATE '1864-05-21'),
               ('19581#5974', DATE '1986-11-24', DATE '2000-01-01'),
               ('23155#8229', DATE '1986-11-24', DATE '1992-03-22'),
               ('23155#8230', DATE '1986-11-24', DATE '1992-03-22'),
               ('12105#5977', DATE '1986-11-24', DATE '1994-03-20'),
               ('20464',      DATE '1954-01-01', DATE '1955-01-01')) c(atom_id, du, debut)
  JOIN membership m ON m.atom_id = c.atom_id AND m.valid_from >= c.du AND m.valid_from < c.debut
  JOIN atom a ON a.atom_id = m.atom_id
UNION ALL
SELECT m.membership_id, m.atom_id, a.cassini, m.unit_id, m.niveau, m.valid_from, m.valid_to, DATE '2000-01-01'
  FROM membership m JOIN atom a USING (atom_id)
 WHERE m.atom_id = '19581#5974' AND m.niveau = 'canton' AND m.valid_from = '2001-01-01';

\echo '=== Rattachements à raccourcir ou à retirer (attendu : 13)'
SELECT atom_id, niveau, unit_id, valid_from, valid_to,
       CASE WHEN valid_to > debut THEN 'commence le ' || debut ELSE 'retiré' END AS devient
  FROM t225_av ORDER BY atom_id, niveau, valid_from;

\echo '=== Garde : unités que la ville perdrait, hors 6999 et Le Havre-Est (attendu : aucune)'
DROP TABLE IF EXISTS t225_perd;
CREATE TEMP TABLE t225_perd AS
SELECT DISTINCT t.atom_id, t.unit_id, t.valid_from
  FROM t225_av t
 WHERE t.unit_id NOT IN ('6999', '7629') AND t.debut > t.valid_from
   AND NOT EXISTS (SELECT 1 FROM membership q JOIN atom x ON x.atom_id = q.atom_id
                    WHERE (x.cassini = t.cassini OR t.unit_id LIKE '59-%') AND q.unit_id = t.unit_id
                      AND q.periode && daterange(t.valid_from, least(t.debut, t.valid_to))
                      AND q.membership_id NOT IN (SELECT membership_id FROM t225_av));
SELECT * FROM t225_perd ORDER BY 1, 3;

\if :{?appliquer}
DO $$
BEGIN
    IF (SELECT count(*) FROM t225_av) <> 13 OR EXISTS (SELECT 1 FROM t225_perd) THEN
        RAISE EXCEPTION '225 : % rattachements (13 attendus), ou une unité perdue', (SELECT count(*) FROM t225_av);
    END IF;
END $$;
INSERT INTO p225_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t225_av;
DELETE FROM membership m USING t225_av t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, debut, valid_to FROM t225_av WHERE valid_to > debut
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p225_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p225_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 225
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 231 — Rennes, Brest, Chambéry, Belfort, Chartres, Caen, Idron : les cantons
--         de 1967-1992 que les lignes attendaient
-- ════════════════════════════════════════════════════════════════════════════
\if :_e231
-- ============================================================================
-- histgis — villes.sql § 231 (22 décembre 2026, accord d'Adrien sur le n° 285)
--
--   psql -d histgis -v etape=231 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=231 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=231 -f sql/villes.sql
--
-- LE DÉFAUT. Les lignes de ces villes sont tracées sur les décrets, mais des
-- cantons du régime manquaient en base : la carte laissait la ville entière.
-- Règle de nomenclature d'Adrien (13 octobre 2026) : pas d'unité nouvelle, le
-- canton disparu est porté par l'unité du régime suivant qui en hérite le plus.
--
-- SOURCES
--   Rennes 1973-1992 : décret 73-723 (I à X), décret 82-80 (VII-1, VII-2, VIII-2),
--     noms du 16 janvier 1985 (JO du 18 janvier 1985) : V = Nord-Est 3544,
--     VI = Est 3545, VII puis VII-1 = Sud-Est 3546, VII-2 = Le Blosne 3550,
--     VIII puis VIII-2 = Bréquigny 3551, IX = Centre-Sud 3548, X = Sud-Ouest 3549.
--   Brest 1973-1992 : décrets 73-720 et 85-74. Part du canton de 1973 et de 1985
--     dans ceux de 1991 : IV = Saint-Marc 2953 (637 ha sur 672), VI = Lambézellec
--     2947 (347 sur 602, puis 420 sur 500), VII = Cavale-Blanche 2944 (601 sur
--     1 045 ; Bohars, Gouesnou et Guipavas y sont déjà), VIII = Kérichen 2950
--     (198 sur 253). Circonscriptions : 29-02@1958, puis 29-02@1986 comme en 1992.
--   Chambéry-Sud-Ouest 1973-1985 : décret du 2 août 1973.
--   Belfort-Nord et Belfort-Ouest 1968-1982 : décret 67-672 du 9 août 1967.
--   Chartres-Nord-Ouest 1973-1982 : décret 73-719 (la part de la ville et sept
--     communes, que la base rangeait à Chartres-Nord-Est) ; porté par 2830.
--   Caen 1973-1982 : Caen-IV (1440) n'a rien de la ville (décret 73-763).
--   Idron 1982-2001 : la circonscription de la commune entière double celle de
--     ses deux fractions ; et la fraction 17449#6423 (canton de Morlaàs) double
--     Sendets (atome 35788), qui garde son sol et son canton pendant la fusion :
--     Idron seul est servi (767 ha), les deux cantons s'y superposaient.
--
-- RESTE : Belfort de 1968 au 8 mars 1970 (Salbert, au canton de Valdoie, est dans
-- le contour de Belfort sans ligne) ; Angers 1964-1973 (Est sans unité).
-- Réversible : `p231_trace`. Rejouable. Après `98` et `trous_reports.sql § 217`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p231_trace (
    quoi text NOT NULL,              -- 'retire', 'membership', 'version'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
DELETE FROM unit_version v USING p231_trace t WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p231_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p231_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
TRUNCATE p231_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t231_retire;
CREATE TEMP TABLE t231_retire AS
SELECT m.*
  FROM (VALUES ('6530#1440', '1440',       DATE '1973-09-23'),
               ('6530#1440', '14-01@1958', '1967-09-24'),
               ('17449',     '64-02@1986', '1986-11-24'),
               ('17449#6423', '6423',       '1982-03-14'), ('17449#6423', '6423',       '1999-01-01'),
               ('17449#6423', '64-01@1958', '1982-03-14'),
               ('17449#6423', '64-02@1986', '1986-11-24'), ('17449#6423', '64-02@1986', '1999-01-01'),
               ('664',   '2807', '1973-09-23'), ('2404',  '2807', '1973-09-23'), ('9499',  '2807', '1973-09-23'),
               ('19372', '2807', '1973-09-23'), ('20258', '2807', '1973-09-23'), ('20673', '2807', '1973-09-23'),
               ('30545', '2807', '1973-09-23')) r(atom_id, unit_id, du)
  JOIN membership m ON m.atom_id = r.atom_id AND m.unit_id = r.unit_id AND m.valid_from = r.du;
\echo '=== Rattachements retirés ou recoupés (attendu : 15)'
SELECT atom_id, unit_id, valid_from, valid_to FROM t231_retire ORDER BY 1, 2;

DROP TABLE IF EXISTS t231_pose;
CREATE TEMP TABLE t231_pose (atom_id text, unit_id text, niveau text, valid_from date, valid_to date);
INSERT INTO t231_pose VALUES
  ('28930#3544', '3544', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3545', '3545', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3546', '3546', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3548', '3548', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3549', '3549', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3551', '3551', 'canton', '1973-09-23', '1992-03-22'),
  ('28930#3550', '3550', 'canton', '1982-03-14', '1992-03-22'),
  ('5761#2953', '2953', 'canton', '1973-09-23', '1992-03-22'),
  ('5761#2947', '2947', 'canton', '1973-09-23', '1992-03-22'),
  ('5761#2944', '2944', 'canton', '1973-09-23', '1992-03-22'),
  ('5761#2950', '2950', 'canton', '1985-03-10', '1992-03-22'),
  ('5761#2953', '29-02@1958', 'circo', '1973-09-23', '1986-11-24'),
  ('5761#2947', '29-02@1958', 'circo', '1973-09-23', '1986-11-24'),
  ('5761#2944', '29-02@1958', 'circo', '1973-09-23', '1986-11-24'),
  ('5761#2950', '29-02@1958', 'circo', '1985-03-10', '1986-11-24'),
  ('5761#2953', '29-02@1986', 'circo', '1986-11-24', '1992-03-22'),
  ('5761#2947', '29-02@1986', 'circo', '1986-11-24', '1992-03-22'),
  ('5761#2944', '29-02@1986', 'circo', '1986-11-24', '1992-03-22'),
  ('5761#2950', '29-02@1986', 'circo', '1986-11-24', '1992-03-22'),
  ('7760#7331', '7331', 'canton', '1973-09-23', '1985-03-10'),
  ('3469#9008', '9008', 'canton', '1968-01-01', '1982-03-14'),
  ('3469#9009', '9009', 'canton', '1968-01-01', '1982-03-14'),
  ('3469#9008', '90-01@1958', 'circo', '1968-01-01', '1982-03-14'),
  ('3469#9009', '90-01@1958', 'circo', '1968-01-01', '1982-03-14'),
  ('8537#2830', '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('8537#2830', '28-01@1958', 'circo', '1973-09-23', '1982-03-14'),
  ('664',   '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('2404',  '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('9499',  '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('19372', '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('20258', '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('20673', '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('30545', '2830', 'canton', '1973-09-23', '1982-03-14'),
  ('6530#1440', '14-01@1958', 'circo', '1967-09-24', '1973-09-23'),
  ('6530#1440', '14-01@1958', 'circo', '1982-03-14', '1986-11-24'),
  ('17449', '64-02@1986', 'circo', '2001-03-11', '2012-06-10');

DROP TABLE IF EXISTS t231_version;
CREATE TEMP TABLE t231_version (unit_id text, nom text, valid_from date, valid_to date);
INSERT INTO t231_version VALUES
  ('3529', 'Rennes-I',    '1973-09-23', '1985-03-10'), ('3529', 'Rennes-Centre',       '1985-03-10', '1999-01-01'),
  ('3530', 'Rennes-II',   '1973-09-23', '1985-03-10'), ('3530', 'Rennes-Centre-Ouest', '1985-03-10', '1999-01-01'),
  ('3531', 'Rennes-III',  '1973-09-23', '1985-03-10'), ('3531', 'Rennes-Nord-Ouest',   '1985-03-10', '1999-01-01'),
  ('3532', 'Rennes-IV',   '1973-09-23', '1985-03-10'), ('3532', 'Rennes-Nord',         '1985-03-10', '1999-01-01'),
  ('3544', 'Rennes-V',    '1973-09-23', '1985-03-10'), ('3544', 'Rennes-Nord-Est',     '1985-03-10', '1999-01-01'),
  ('3545', 'Rennes-VI',   '1973-09-23', '1985-03-10'), ('3545', 'Rennes-Est',          '1985-03-10', '1999-01-01'),
  ('3546', 'Rennes-VII',  '1973-09-23', '1982-03-14'), ('3546', 'Rennes-VII-1',        '1982-03-14', '1985-03-10'),
  ('3546', 'Rennes-Sud-Est', '1985-03-10', '1999-01-01'),
  ('3550', 'Rennes-VII-2', '1982-03-14', '1985-03-10'), ('3550', 'Rennes-le-Blosne',   '1985-03-10', '1999-01-01'),
  ('3551', 'Rennes-VIII', '1973-09-23', '1982-03-14'), ('3551', 'Rennes-VIII-2',       '1982-03-14', '1985-03-10'),
  ('3551', 'Rennes-Brequigny', '1985-03-10', '1999-01-01'),
  ('3548', 'Rennes-IX',   '1973-09-23', '1985-03-10'), ('3548', 'Rennes-Centre-Sud',   '1985-03-10', '1999-01-01'),
  ('3549', 'Rennes-X',    '1973-09-23', '1985-03-10'), ('3549', 'Rennes-Sud-Ouest',    '1985-03-10', '1999-01-01'),
  ('2953', 'Brest-IV',    '1973-09-23', '1992-03-22'),
  ('2947', 'Brest-VI',    '1973-09-23', '1992-03-22'),
  ('2944', 'Brest-VII',   '1973-09-23', '1992-03-22'),
  ('2950', 'Brest-VIII',  '1985-03-10', '1992-03-22'),
  ('2830', 'Chartres-Nord-Ouest', '1973-09-23', '1982-03-14');

DROP TABLE IF EXISTS t231_etat;
CREATE TEMP TABLE t231_etat AS
SELECT p.*, CASE WHEN NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id) THEN 'refus : atome absent'
                 WHEN NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau) THEN 'refus : unité absente'
                 WHEN EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                                 AND m.periode && daterange(p.valid_from, p.valid_to)
                                 AND m.membership_id NOT IN (SELECT membership_id FROM t231_retire)) THEN 'refus : déjà posé'
                 WHEN p.niveau = 'canton' AND p.atom_id LIKE '%#%'
                  AND EXISTS (SELECT 1 FROM unnest(ARRAY[p.valid_from, p.valid_to - 1]) j(d)
                               WHERE NOT EXISTS (SELECT 1 FROM coupe_ville_ancre a WHERE a.atom_id = p.atom_id
                                      AND coalesce(a.valid_from, DATE '0001-01-01') <= j.d
                                      AND coalesce(a.valid_to, DATE '9999-01-01') > j.d)) THEN 'refus : pas d''ancre'
                 ELSE 'ok' END AS etat
  FROM t231_pose p;
\echo '=== À poser (attendu : 36 « ok »)'
SELECT niveau, etat, count(*) FROM t231_etat GROUP BY 1, 2 ORDER BY 1, 2;
SELECT * FROM t231_etat WHERE etat <> 'ok' ORDER BY 1, 2;
\echo '=== Noms datés déjà pris sur la période (attendu : aucun)'
SELECT v.* FROM unit_version v JOIN t231_version t ON t.unit_id = v.unit_id AND v.periode && daterange(t.valid_from, t.valid_to);

\if :{?appliquer}
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t231_etat WHERE etat <> 'ok') OR (SELECT count(*) FROM t231_retire) <> 15
       OR EXISTS (SELECT 1 FROM unit_version v JOIN t231_version t ON t.unit_id = v.unit_id AND v.periode && daterange(t.valid_from, t.valid_to)) THEN
        RAISE EXCEPTION '231 : au moins une ligne est refusée, voir les listes';
    END IF;
END $$;
INSERT INTO p231_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t231_retire;
DELETE FROM membership m USING t231_retire t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t231_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p231_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, valid_from, valid_to FROM t231_version
    RETURNING unit_version_id, unit_id, valid_from, valid_to)
INSERT INTO p231_trace (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'version', unit_version_id::text, unit_id, valid_from, valid_to FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p231_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
-- fin du § 231
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 237 — Angers 1964-1973, Feytiat, Liévin, la rive droite de Bordeaux
-- ════════════════════════════════════════════════════════════════════════════
\if :_e237
-- ============================================================================
-- histgis — villes.sql § 237 (22 décembre 2026, accord d'Adrien)
--
--   psql -d histgis -v etape=237 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=237 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=237 -f sql/villes.sql
--
--   Angers 1964-1973 : décret du 28 janvier 1964 (JO du 30 janvier 1964). Nord-Est
--     est remplacé par Nord et Est ; Nord-Ouest et Sud-Est deviennent Ouest et
--     Sud. L'Est n'a pas d'unité. Règle du 13 octobre 2026 : Est = 4903 (le
--     décret 73-727, art. 2, en fait Angers-III, 517 ha sur 517) ; Sud = 4937
--     (Angers-V a 616 ha de ses 881, Angers-IV 265), avec Andard,
--     Brain-sur-l'Authion et Trélazé. Demande deux ancres nouvelles.
--   Feytiat 1968-1973 : une seule commune, à Limoges-Sud. La ligne « Canton Est,
--     22 157 habitants » du recensement de 1968 est la part de Limoges (087085),
--     lue 065 ; Feytiat a 1 590 habitants.
--   Liévin 1973-1975 : sa part de Liévin-Nord-Ouest (6251) dure jusqu'au décret du
--     29 septembre 1975 (JO du 8 octobre 1975), pas jusqu'en 1973.
--   Bordeaux 1815-1864 : la rive droite (La Bastide, 622 ha dans l'ANR de la
--     ville) était à Cenon jusqu'en 1865 (Gaudillère). Sans fraction, `99` laisse
--     la ville entière. Fraction nouvelle 4923#3319, au canton et aux
--     circonscriptions de Cenon (7457) de 1815 à 1865 ; pas d'unité nouvelle.
--     Elle porte une ancre de `98` : la créer AVANT, par `-v atomes=1`.
-- Réversible : `p237_trace`. Rejouable. Après `98`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\if :{?atomes}
INSERT INTO atom (atom_id, cassini, fraction, insee_geofla)
SELECT '4923#3319', cassini, true, insee_geofla FROM atom WHERE atom_id = '4923' ON CONFLICT DO NOTHING;
INSERT INTO atom_geom (atom_id, geom, source, partagee)
SELECT '4923#3319', geom, 'fraction_cog', true FROM atom_geom g WHERE atom_id = '4923'
   AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = '4923#3319');
\echo '=== Fraction 4923#3319 créée (avant 98).'
\else

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
CREATE TABLE IF NOT EXISTS p237_trace (
    quoi text NOT NULL,              -- 'retire', 'membership', 'version'
    cle  text NOT NULL,
    atom_id text, unit_id text, niveau text, valid_from date, valid_to date,
    pose timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (quoi, cle)
);
DELETE FROM unit_version v USING p237_trace t WHERE t.quoi = 'version' AND t.cle = v.unit_version_id::text;
DELETE FROM membership m USING p237_trace t WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT cle::bigint, atom_id, unit_id, niveau, valid_from, valid_to
  FROM p237_trace t WHERE quoi = 'retire'
   AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.membership_id = t.cle::bigint);
DELETE FROM atom_geom g USING p237_trace t WHERE t.quoi = 'geom' AND t.cle = g.atom_id;
TRUNCATE p237_trace;
\echo '=== Trace rembobinée.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t237_retire;
CREATE TEMP TABLE t237_retire AS
SELECT m.* FROM membership m JOIN atom a USING (atom_id)
 WHERE (a.atom_id IN ('13837#8711', '13837#8714') AND m.valid_from >= DATE '1968-01-01' AND m.valid_to <= DATE '1973-09-23')
    OR (a.insee_geofla::text IN ('49004', '49042', '49353') AND m.unit_id = '4903' AND m.niveau = 'canton'
        AND m.periode && daterange(DATE '1964-01-28', DATE '1973-09-23'));
\echo '=== Rattachements retirés ou recoupés'
SELECT atom_id, unit_id, valid_from, valid_to FROM t237_retire ORDER BY 1, 2, 3;

DROP TABLE IF EXISTS t237_pose;
CREATE TEMP TABLE t237_pose (atom_id text, unit_id text, niveau text, valid_from date, valid_to date);
INSERT INTO t237_pose VALUES
  ('13837', '8714', 'canton', '1968-01-01', '1973-09-23'),
  ('13837', '87-01@1958', 'circo', '1968-01-01', '1973-09-23'),
  ('19510#6251', '6251', 'canton', '1973-09-23', '1975-10-08'),
  ('19510#6251', '62-12@1958', 'circo', '1973-09-23', '1975-10-08'),
  ('804#4937', '4937', 'canton', '1964-01-28', '1973-09-23');
INSERT INTO t237_pose
SELECT DISTINCT atom_id, '4937', 'canton', DATE '1964-01-28', DATE '1973-09-23' FROM t237_retire WHERE unit_id = '4903';
INSERT INTO t237_pose
SELECT '4923#3319', unit_id, niveau, valid_from, least(valid_to, DATE '1865-01-01')
  FROM membership WHERE atom_id = '7457' AND valid_from < DATE '1865-01-01';
INSERT INTO t237_pose
SELECT atom_id, '4903', 'canton', valid_from, DATE '1964-01-28' FROM t237_retire
 WHERE unit_id = '4903' AND valid_from < DATE '1964-01-28';

DROP TABLE IF EXISTS t237_version;
CREATE TEMP TABLE t237_version (unit_id text, nom text, valid_from date, valid_to date);
INSERT INTO t237_version VALUES
  ('4901', 'Angers-Nord',  '1964-01-28', '1973-09-23'),
  ('4902', 'Angers-Ouest', '1964-01-28', '1973-09-23'),
  ('4903', 'Angers-Est',   '1964-01-28', '1973-09-23'),
  ('4937', 'Angers-Sud',   '1964-01-28', '1973-09-23');

DROP TABLE IF EXISTS t237_etat;
CREATE TEMP TABLE t237_etat AS
SELECT p.*, CASE WHEN NOT EXISTS (SELECT 1 FROM atom a WHERE a.atom_id = p.atom_id) THEN 'refus : atome absent'
                 WHEN NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = p.unit_id AND u.niveau = p.niveau) THEN 'refus : unité absente'
                 WHEN EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = p.atom_id AND m.niveau = p.niveau
                                 AND m.periode && daterange(p.valid_from, p.valid_to)
                                 AND m.membership_id NOT IN (SELECT membership_id FROM t237_retire)) THEN 'refus : déjà posé'
                 WHEN p.niveau = 'canton' AND p.atom_id LIKE '%#%'
                  AND EXISTS (SELECT 1 FROM unnest(ARRAY[p.valid_from, p.valid_to - 1]) j(d)
                               WHERE NOT EXISTS (SELECT 1 FROM coupe_ville_ancre a WHERE a.atom_id = p.atom_id
                                      AND coalesce(a.valid_from, DATE '0001-01-01') <= j.d
                                      AND coalesce(a.valid_to, DATE '9999-01-01') > j.d)) THEN 'refus : pas d''ancre'
                 ELSE 'ok' END AS etat
  FROM t237_pose p;
\echo '=== À poser '
SELECT niveau, etat, count(*) FROM t237_etat GROUP BY 1, 2 ORDER BY 1, 2;
SELECT * FROM t237_etat WHERE etat <> 'ok' ORDER BY 1, 2;
\echo '=== Noms datés déjà pris sur la période (attendu : aucun)'
SELECT v.* FROM unit_version v JOIN t237_version t ON t.unit_id = v.unit_id AND v.periode && daterange(t.valid_from, t.valid_to);

\if :{?appliquer}
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM t237_etat WHERE etat <> 'ok')
       OR EXISTS (SELECT 1 FROM unit_version v JOIN t237_version t ON t.unit_id = v.unit_id AND v.periode && daterange(t.valid_from, t.valid_to)) THEN
        RAISE EXCEPTION '237 : au moins une ligne est refusée, voir les listes';
    END IF;
END $$;
INSERT INTO p237_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'retire', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM t237_retire;
DELETE FROM membership m USING t237_retire t WHERE m.membership_id = t.membership_id;
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, valid_from, valid_to FROM t237_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p237_trace (quoi, cle, atom_id, unit_id, niveau, valid_from, valid_to)
SELECT 'membership', membership_id::text, atom_id, unit_id, niveau, valid_from, valid_to FROM ins;
WITH ins AS (
    INSERT INTO unit_version (unit_id, nom, valid_from, valid_to)
    SELECT unit_id, nom, valid_from, valid_to FROM t237_version
    RETURNING unit_version_id, unit_id, valid_from, valid_to)
INSERT INTO p237_trace (quoi, cle, unit_id, valid_from, valid_to)
SELECT 'version', unit_version_id::text, unit_id, valid_from, valid_to FROM ins;
-- Trois fractions ancrées n'avaient pas de contour partagé (`atom_geom`) : `99` ne
-- les voyait pas et refusait la ville (« fractions et morceaux ne se répondent
-- pas »), laissée entière sous l'autre canton. Liévin-Nord-Ouest 1964-1975, et,
-- de 1968 à 1976 (décret 67-591), la partie de Pantin au Pré-Saint-Gervais et celle
-- de Bondy aux Pavillons-sous-Bois. Six autres fractions sans contour ne sont pas
-- touchées : sans ligne ni ancre, un contour ferait refuser leur ville.
WITH ins AS (
    INSERT INTO atom_geom (atom_id, geom, source, partagee)
    SELECT f.atom_id, g.geom, 'fraction_cog', true
      FROM atom f JOIN atom_geom g ON g.atom_id = f.cassini
     WHERE f.atom_id IN ('19510#6251', '26134#9323', '4798#9322')
       AND NOT EXISTS (SELECT 1 FROM atom_geom x WHERE x.atom_id = f.atom_id)
    RETURNING atom_id)
INSERT INTO p237_trace (quoi, cle, atom_id) SELECT 'geom', atom_id, atom_id FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p237_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
\endif
-- fin du § 237
\endif

-- ════════════════════════════════════════════════════════════════════════════
-- § 246 — Montreuil en trois cantons, 1968-1976
-- ════════════════════════════════════════════════════════════════════════════
\if :_e246
-- ============================================================================
-- histgis — villes.sql § 246 (23 décembre 2026)
--
--   psql -d histgis -v etape=246 -f sql/villes.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -v etape=246 -f sql/villes.sql
--   psql -d histgis -1 -v defaire=1 -v etape=246 -f sql/villes.sql
--
-- Décret 67-591 (JO du 22 juillet 1967, JORF_19670722_169_col.txt, l. 1205-1243),
-- n° 14 à 16 : Montreuil-Ouest (9317), Montreuil-Est (9316), et le nord-ouest de
-- la commune au canton de Romainville (9325). Le décret 76-76 le remplace en 1976.
-- La base mettait toute la ville à Montreuil-Est du 1968-01-01 au 1976-03-07.
-- La circonscription ne change pas (93-07@1967) : les fractions la reçoivent.
-- Lignes `93048-1968-*` déjà écrites ; ancre de `#9325` au CSV. La fraction naît
-- au § 181, avant `98`. Entrée 244 de `cartes/a_inscrire_en_base.md`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p246_trace (
    membership_id bigint PRIMARY KEY, pose timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS p246_retire (
    membership_id bigint PRIMARY KEY, atom_id text NOT NULL, unit_id text NOT NULL,
    niveau text NOT NULL, valid_from date NOT NULL, valid_to date NOT NULL
);

\if :{?defaire}
\set rendre 1
\elif :{?appliquer}
\set rendre 1
\endif
\if :{?rendre}
DELETE FROM membership m USING p246_trace t WHERE t.membership_id = m.membership_id;
INSERT INTO membership (membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
OVERRIDING SYSTEM VALUE
SELECT membership_id, atom_id, unit_id, niveau, valid_from, valid_to FROM p246_retire;
DELETE FROM p246_trace;
DELETE FROM p246_retire;
\echo '=== Passage précédent rendu.'
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t246;
CREATE TEMP TABLE t246 (atom_id text, niveau text, unit_id text);
INSERT INTO t246 VALUES
 ('23806#9317', 'canton', '9317'), ('23806#9317', 'circo', '93-07@1967'),
 ('23806#9316', 'canton', '9316'), ('23806#9316', 'circo', '93-07@1967'),
 ('23806#9325', 'canton', '9325'), ('23806#9325', 'circo', '93-07@1967');

DO $$
DECLARE l text;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM atom WHERE atom_id = '23806#9325')
    THEN RAISE EXCEPTION 'REFUS : 23806#9325 absente, jouer le § 181 d''abord'; END IF;
    SELECT string_agg(m.unit_id || ' ' || m.periode, ', ') INTO l FROM membership m
     WHERE m.atom_id = '23806' AND m.periode && daterange('1968-01-01', '1976-03-07')
       AND (m.unit_id NOT IN ('9316', '93-07@1967') OR m.valid_from < '1968-01-01' OR m.valid_to > '1976-03-07');
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : ligne inattendue de la ville entière : %', l; END IF;
    SELECT string_agg(m.atom_id || ' ' || m.unit_id, ', ') INTO l FROM membership m
     WHERE m.atom_id LIKE '23806#%' AND m.periode && daterange('1968-01-01', '1976-03-07');
    IF l IS NOT NULL THEN RAISE EXCEPTION 'REFUS : fraction déjà rattachée : %', l; END IF;
END $$;

\echo '=== Ce qui est retiré (la ville entière) et ce qui est posé'
SELECT atom_id, niveau, unit_id, periode FROM membership
 WHERE atom_id = '23806' AND periode && daterange('1968-01-01', '1976-03-07') ORDER BY 2, 4;
SELECT * FROM t246 ORDER BY 2, 1;

\if :{?appliquer}
WITH d AS (DELETE FROM membership WHERE atom_id = '23806' AND periode && daterange('1968-01-01', '1976-03-07')
           RETURNING membership_id, atom_id, unit_id, niveau, valid_from, valid_to)
INSERT INTO p246_retire SELECT * FROM d;
WITH ins AS (INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, '1968-01-01', '1976-03-07' FROM t246 RETURNING membership_id)
INSERT INTO p246_trace (membership_id) SELECT membership_id FROM ins;
\echo '=== Trace (attendu : 6 posées)'
SELECT (SELECT count(*) FROM p246_trace) AS posees, (SELECT count(*) FROM p246_retire) AS retirees;
\echo '=== Recette : Montreuil en 1970 et 1980 (attendu : 3 à chaque fois et à chaque niveau)'
SELECT d::date, m.niveau, count(*) FROM unnest(ARRAY['1970-01-01','1980-01-01']::date[]) d
  JOIN membership m ON split_part(m.atom_id, '#', 1) = '23806' AND m.periode @> d
 GROUP BY 1, 2 ORDER BY 1, 2;
\endif
\endif
-- fin du § 246
\endif
