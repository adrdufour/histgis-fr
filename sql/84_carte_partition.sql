-- ============================================================================
-- histgis — 84_carte_partition.sql : une carte sans trou et sans superposition
--
--     psql -d histgis -f sql/84_carte_partition.sql
--     SELECT unit_id, nom, geom FROM carte_partition('1885-06-01', 'canton');
--
-- CE QUE CE FICHIER CORRIGE
-- -------------------------
-- Depuis `82`, la carte se dessine sur `coalesce(atom_geom_anr @ date,
-- atom_geom)` : ANR quand il parle, GEOFLA 2011 en repli (R5). C'est une trame
-- HYBRIDE, et une trame hybride a des coutures. Là où un atome retombe sur
-- GEOFLA pendant que ses voisins viennent d'ANR, les bords ne coïncident plus.
--
-- Mesuré le 2 septembre 2026 sur l'export web, à 1870, entre communes
-- ordinaires (fractions et villes partagées mises à part) :
--
--     ANR × ANR ...........  2 353 paires ......    1,0 km²
--     ANR × repli .......... 1 618 paires .... 4 542,8 km²   ← la couture
--     repli × repli ........     2 paires ......    0,0 km²
--
-- 72 départements. 393 paires sont des superpositions franches — 4 267 km²,
-- une fille reportée en arrière posée tout entière sur sa mère intacte — et
-- 1 225 des lisières : 275 km², le double trait que l'œil repère entre
-- Villieu-Loyes-Mollon et Meximieux dans l'Ain.
--
-- CE QUE LA RECETTE DE `82` NE POUVAIT PAS VOIR. `check_geom_anr` joint
-- `atom_geom_anr` à elle-même. Ses 101,0 km² mesurent le recouvrement DE LA
-- SOURCE ; la carte, elle, dessine le COMPOSITE, et personne ne l'avait mesuré.
-- *Une recette qui mesure la source ne mesure pas le composite qu'on en tire.*
--
-- CE QUE CE FICHIER NE TOUCHE PAS
-- -------------------------------
-- `atom_geom`, `atom_geom_anr` et `membership` restent intacts : `84` est une
-- couche DÉRIVÉE, lue à la demande, jamais une réécriture. `snapshot_geom_anr()`
-- continue de répondre exactement ce qu'elle répondait — la carte brute reste
-- consultable, et c'est elle qui fait foi pour dire d'où vient un polygone.
--
-- Les **333 fractions et les villes partagées** ne sont pas résolues ici. Elles
-- entrent dans le treillis comme UN propriétaire — la commune-mère — et en
-- ressortent dupliquées par canton avec leur drapeau `partagee`, comme
-- aujourd'hui. Leur superposition est connue, nommée, hachurée en légende ;
-- la lever demanderait de tracer une ligne qu'aucune source ne porte.
--
-- L'ALGORITHME, ET POURQUOI IL N'A AUCUN SEUIL
-- --------------------------------------------
-- 1. LA REPRISE (§ 4). Un atome que la base fait vivre à la date et qu'ANR ne
--    pourvoit pas alors reçoit la DIFFÉRENCE des deux polygones du voisin qui
--    s'en sépare l'année de sa prochaine apparition chez ANR :
--
--        territoire(fille, D) = (voisin(D) − voisin(Y′)) ∩ repli(fille)
--        Y′ = première année > D où ANR pourvoit la fille
--        voisin = celui dont la chronologie ANR porte une coupure en Y′
--        et le sol qu'aucun repli ne réclame va, ENTRE SŒURS, à celle qui
--        partage avec lui le plus long bord.
--
--    L'intersection par le repli date du 5 septembre 2026 et corrige le seul
--    défaut GRAVE que ce fichier ait porté : sans elle, six filles voisines se
--    disputaient un morceau connexe indivisible, une seule était dessinée, et
--    les cinq autres disparaissaient de la carte à somme conservée. Le § 4 bis
--    porte la mesure et le § 8-7 l'histoire.
--
--    DEPUIS LE 17 NOVEMBRE 2026 (§ 4 ter, décision d'Adrien), la reprise ne
--    sert plus que les communes RÉTABLIES. Une fille que ANR fait naître après
--    la date n'est plus dessinée : son sol reste à sa mère jusqu'à sa
--    naissance. `SET histgis.sol_avant_naissance = 'fille'` rend l'ancienne
--    règle.
--
--    C'est la lecture symétrique de R1 : ANR écrit la fin du polygone de la
--    mère et le début de celui de la fille sur le même millésime. Deux
--    polygones datés, une soustraction, et une frontière d'époque au lieu
--    d'une frontière de 2011.
--
--    DEUX RÈGLES FAUSSES ONT PRÉCÉDÉ CELLE-LÀ, et `sql/bancs/banc_84.py` garde le
--    détail des deux échecs. En bref :
--
--    — *Le repli n'est pas le territoire de la fille.* Lui faire garder son
--      polygone GEOFLA puis le retrancher de la mère réduisait Loyes de 10,08
--      à 0,48 km² et Rillieux-la-Pape à 0,08. `atom_geom` porte le polygone de
--      la commune TERMINALE de la lignée Cassini : pour l'atome 40689 c'est
--      Villieu-Loyes-Mollon, la fusionnée de 1973, qui contient sa propre mère.
--      *Un polygone de repli dit où une commune est aujourd'hui, pas quel sol
--      elle tenait alors.*
--
--    — *Un trou de chronologie n'est pas une lacune.* Une première version
--      comblait les trous d'ANR en reportant le dernier polygone antérieur.
--      Sur l'Aveyron, les dix plus grosses faces disputées portaient toutes ce
--      motif — Saint-Beaulize contre Fondamente, La Serre contre
--      Saint-Sernin-sur-Rance, Les Albres contre Aspriéres. Ces communes ont
--      été RÉUNIES à leur voisine puis rétablies (chantier `41`) : le trou
--      d'ANR est un fait. Reporter le polygone d'avant la réunion par-dessus
--      la voisine qui l'avait absorbée recréait le double comptage qu'on
--      venait d'ôter. *Un trou dans une source datée peut être ce qu'elle a de
--      plus exact.* La règle unique traite naissance et rétablissement sans
--      les distinguer : vus d'ANR, ce sont le même événement.
--
-- 2. LE TREILLIS (§ 5). Nouer toutes les frontières, polygoniser. Une face est
--    indivisible : elle a un propriétaire et un seul. Le recouvrement devient
--    IMPOSSIBLE par construction, au lieu d'être corrigé après coup.
--
-- 3. L'ARBITRAGE (§ 5), dans l'ordre, chaque face gardant son motif :
--      unique        un seul candidat ;
--      source_datee  un polygone ANR contre un repli : à l'ANR, la source
--                    datée garde son bord ;
--      departage     à égalité, au plus petit polygone puis au plus petit
--                    atom_id — déterministe, et mesuré à 0,4 km² sur 23 dép. ;
--      succession    aucun candidat, mais un témoin le couvre : la variante
--                    ANR écartée valide à la date (`170`), sinon le premier
--                    polygone ANR postérieur d'un atome présent — celui qui
--                    l'a reçu (communes réunies avant 1870, sans atome ;
--                    6 déc. 2026) ;
--      comblement    aucun candidat, donc un trou interne : au voisin
--                    partageant le plus long bord, itéré jusqu'à épuisement
--                    (un muet seulement s'il n'y a pas d'autre voisin).
--
-- 4. LA DISSOLUTION (§ 6). Les limites cantonales sont faites des mêmes arêtes
--    que les limites communales : elles coïncident sans qu'on l'ait demandé.
--
-- LE CADRE DOIT ÊTRE PLUS LARGE QUE LE DÉPARTEMENT. Un territoire enclavé —
-- la Seine dans la Seine-et-Oise de 1870, l'enclave des papes dans la Drôme —
-- ressemble à un trou du dessin si on ne regarde qu'un département, et le
-- comblement le donne au premier voisin venu. Le premier jet du banc offrait
-- ainsi les 478 km² du département de la Seine à ses voisines. D'où l'anneau
-- de contexte du § 3 bis : les atomes LIMITROPHES entrent dans le treillis et
-- n'en sortent jamais. *Un trou n'est un trou que dans un cadre assez large
-- pour contenir ce qui le remplit.*
--
-- Cet anneau a d'abord été une boîte englobante élargie de 20 km, et cela a
-- coûté deux passes nationales et un backend à 12,7 Go : une boîte n'épouse
-- rien, et sur le Val-de-Marne elle prenait toute l'Île-de-France. Le § 3 bis
-- raconte la correction.
--
-- CHIFFRES ATTENDUS, mesurés hors base par `sql/bancs/banc_84.py` sur l'export web
-- (WGS84, grille 25 m — les COMPTES sont exacts, les km² approchés à ±0,3 %).
--
-- TOUS AU 1ᵉʳ DÉCEMBRE, comme `export_web.py` (`MOIS_JOUR`). Les comparer à un
-- `check_partition` lancé au 1ᵉʳ janvier, c'est comparer deux cartes distantes
-- de onze mois — voir la note du § 7.
--
--     à 1870, sur 23 départements (01-23)
--       recouvrement ................. 6 923,6 km²  →  0,000 km²
--       trou non comblé .............................  0,000 km²
--       perte de polygonisation .....................  0,000 km²
--       atome sans aucune face ......................  0
--       faces : unique 10 813 · source_datee 1 473 (367,5 km²)
--               departage 975 (0,4 km²) · comblement 1 988 (33,0 km²)
--
--     à 1870, passe nationale sur les 89 départements servis
--       atomes dessinés ............................. 38 331
--       pourvus par ANR ............................. 37 497
--       repris par différence .......................    432  (25 fratries)
--       repli GEOFLA résiduel .......................    111
--       fractions et partagées, inchangées ..........    291
--
-- Les 111 orphelins sont une limite DU BANC, pas de l'algorithme : il cherche
-- la mère dans le seul département courant. `84` la cherche dans l'anneau de
-- contexte et doit en trouver davantage. C'est le premier chiffre à comparer.
--
-- JOUÉ LE 2 SEPTEMBRE 2026. Recouvrement hors fraction **0,000 km²** et zéro
-- géométrie invalide sur l'Ain comme sur l'Aveyron. Le fichier s'était chargé
-- sans une erreur AVANT d'être corrigé six fois : *un corps PL/pgSQL n'est
-- analysé qu'au premier appel*, si bien qu'un chargement propre ne prouve rien
-- d'une fonction procédurale — pour `82`, écrit en SQL pur, il valait contrôle.
-- Reste à jouer : les autres départements et la passe nationale.
--
-- CORRIGÉ LE 5 SEPTEMBRE 2026 — LA TRAPPE DU VIDE. `partition_reprise` pouvait
-- rendre un `MULTIPOLYGON EMPTY`, que `DELETE FROM t84_src WHERE geom IS NULL`
-- ne voyait pas : deux atomes (L'Étang-Bertrand, Courbiac) entraient dans le
-- treillis comme `source = 'reprise'`, ne dessinaient rien, et n'étaient
-- comptés ni parmi les replis résiduels ni parmi les filles muettes. Un
-- `HAVING NOT ST_IsEmpty(…)` et un `OR ST_IsEmpty(geom)` les font retomber sur
-- R5, le comportement déclaré. **Ce correctif n'arbitre rien** — c'est ce qui
-- le rendait applicable seul. À rejouer avant toute nouvelle passe : le fichier
-- ne pose que des fonctions, les rejouer suffit.
--
-- CE QUE LE 5 SEPTEMBRE A AUSSI ÉTABLI, ET QUI RESTE OUVERT : la reprise n'est
-- pas découpable par département, et une fratrie contiguë n'est pas dépliée.
-- Les deux sont aux points 6 et 7 du § 8, avec leur mesure. Ne pas les lire
-- comme des détails : le second dessine treize communes trop petites et autant
-- de sœurs trop grandes, à somme conservée, donc invisible à toute recette de
-- surface.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

-- ---------------------------------------------------------------------------
-- § 1. Garde-fous.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
    IF to_regclass('histgis.atom_geom_anr') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : jouer sql/82_anr_geom.sql avant celui-ci.';
    END IF;
    IF to_regclass('histgis.atom_geom') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : la base n''est pas chargée (atom_geom absente).';
    END IF;
    IF to_regclass('histgis.membership') IS NULL THEN
        RAISE EXCEPTION 'PRÉREQUIS : la base n''est pas chargée (membership absente).';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- § 2. Rejouabilité. Ce fichier ne pose que des fonctions et une table de
--      trace : les défaire suffit à défaire son passage.
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS carte_partition(date, text, text);
DROP FUNCTION IF EXISTS carte_partition_atome(date, text);
DROP FUNCTION IF EXISTS partition_un_dep(date, text);
DROP FUNCTION IF EXISTS partition_reprise(date, text);
DROP FUNCTION IF EXISTS partition_reprise_parmi(date, text, text[]);
DROP FUNCTION IF EXISTS partition_a_naitre(date, text);
DROP FUNCTION IF EXISTS partition_a_naitre_parmi(date, text, text[]);
DROP FUNCTION IF EXISTS partition_reprise_morceau(date, text);
DROP FUNCTION IF EXISTS partition_voisinage(date, text);
DROP FUNCTION IF EXISTS check_partition(date, text);
DROP PROCEDURE IF EXISTS partition_journalise(date, text);
DROP TABLE IF EXISTS p84_trace;

CREATE TABLE p84_trace (
    fait      timestamptz NOT NULL DEFAULT now(),
    p_date    date        NOT NULL,
    dep       text,
    quoi      text        NOT NULL,
    n         bigint,
    km2       numeric,
    note      text
);

COMMENT ON TABLE p84_trace IS
    'Ce que 84 a arbitré, date par date et département par département. Une carte propre qui ne dit pas où elle a tranché est une carte qui ment par omission.';

-- ---------------------------------------------------------------------------
-- § 3. L'anneau de contexte : les atomes à charger pour traiter `p_dep`.
--      NULL = la France entière, et alors l'anneau n'a pas lieu d'être.
--
--      Le voisinage est calculé par `partition_voisinage` (§ 3 bis) : les
--      atomes limitrophes, trouvés à l'index, et non une boîte englobante.
-- ---------------------------------------------------------------------------
-- ---------------------------------------------------------------------------
-- § 3 bis. LE VOISINAGE, ET POURQUOI CE N'EST PAS UNE BOÎTE.
--
--      La première version prenait `ST_Expand(ST_Extent(département), 20 km)`.
--      Une boîte englobante n'épouse rien : sur l'Aisne elle ratissait une
--      bonne part de la Picardie et de l'Île-de-France, et sur le Val-de-Marne
--      — soixante-et-onze communes serrées — elle prenait toute la région.
--
--      Le prix, mesuré le 3 septembre 2026 : un backend PostgreSQL à
--      **12,7 Go**, l'OOM killer du noyau qui abat le cluster, et deux passes
--      nationales perdues. Les dix départements restés en rade au bout de la
--      troisième passe — 67, 68, 69, 70, 91 à 95 — sont exactement les plus
--      denses, c'est-à-dire ceux où la boîte se trompait le plus.
--
--      Le voisinage réel se demande à l'index : les atomes dont le polygone
--      GEOFLA touche celui d'un atome du département, à cent mètres près.
--      GEOFLA sert ici de RÉFÉRENTIEL DE POSITION, jamais de géométrie
--      dessinée — c'est un pavage complet de la France, donc l'outil juste
--      pour dire qui est voisin de qui, même quand le polygone finalement
--      dessiné viendra d'ANR ou d'une reprise.
--
--      Les cent mètres ne sont pas un seuil d'arbitrage : deux communes
--      limitrophes partagent leur frontière et seraient trouvées à zéro. C'est
--      une marge contre les lisières de numérisation, et aucun résultat n'en
--      dépend.
--
--      *Une boîte englobante est une approximation du voisinage qui empire
--      avec la densité — c'est-à-dire là où l'on peut le moins se le permettre.*
--
--      CORRIGÉ LE 23 OCTOBRE 2026 : GEOFLA SEUL NE SUFFIT PAS. GEOFLA dit qui
--      est voisin EN 2011. Arconsat (63) porte Chabreloche jusqu'en 1876 et
--      touche alors Saint-Romain-d'Urfé (42) ; en 2011 elles sont à 1 634 m.
--      Saint-Romain manquait donc à l'anneau du 63, le bout de son sol qui
--      déborde dans le cadre y paraissait vide, et le comblement le donnait à
--      Arconsat : 18 667 m² dessinés deux fois, toute la « couture entre
--      départements » de 0,019 km² (JOURNAL, 23 octobre). Le voisinage se
--      cherche désormais aussi sur les polygones ANR À LA DATE, dans les deux
--      sens : le socle comme les candidats.
--
--      *Le voisinage d'aujourd'hui n'est pas celui de 1870 : un référentiel de
--      position ne vaut que là où les communes n'ont pas changé de forme.*
-- ---------------------------------------------------------------------------
CREATE FUNCTION partition_voisinage(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text)
LANGUAGE sql STABLE AS $$
    WITH dedans AS MATERIALIZED (
        SELECT DISTINCT m.atom_id
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  u.dep = p_dep AND m.periode @> p_date
    ),
    socle AS MATERIALIZED (
        SELECT ag.geom
        FROM   dedans d
        JOIN   atom_geom ag ON ag.atom_id = d.atom_id
        UNION ALL
        -- La forme d'époque : c'est elle que le treillis découpe.
        SELECT an.geom
        FROM   dedans d
        JOIN   atom_geom_anr an ON an.atom_id = d.atom_id
                               AND an.periode @> p_date
    ),
    -- L'anneau. La jointure part de `socle`, qui est petit, et sonde l'index
    -- gist par boîte : quelques centaines de recherches indexées au lieu d'un
    -- balayage des 38 000 polygones du pays.
    --
    -- 30 NOVEMBRE 2026 — LE TEST EXACT APRÈS L'EXCLUSION, ET PAS AVANT. Les
    -- candidats de la boîte sont presque tous des atomes du département, déjà
    -- rendus par `dedans`. Le planificateur évaluait pourtant `ST_DWithin` (sur
    -- les polygones ANR, très denses) AVANT l'anti-jointure : 1 500 sondes à
    -- 4,7 ms, 8,4 s pour la Seine-Maritime, et la fonction est appelée trois
    -- fois par partition. Les candidats sont donc MATÉRIALISÉS hors du
    -- département, et le test exact ne porte que sur eux : 0,8 s, même
    -- ensemble d'atomes (vérifié sur 76 en 1973).
    cand_geofla AS MATERIALIZED (
        SELECT v.atom_id, v.geom AS vg, s.geom AS sg
        FROM   socle s
        JOIN   atom_geom v ON v.geom && ST_Expand(s.geom, 100)
        WHERE  NOT EXISTS (SELECT 1 FROM dedans d WHERE d.atom_id = v.atom_id)
    ),
    -- Et les voisins d'époque, par l'index gist de `atom_geom_anr`.
    cand_anr AS MATERIALIZED (
        SELECT v.atom_id, v.geom AS vg, s.geom AS sg
        FROM   socle s
        JOIN   atom_geom_anr v ON v.geom && ST_Expand(s.geom, 100)
                              AND v.periode @> p_date
        WHERE  NOT EXISTS (SELECT 1 FROM dedans d WHERE d.atom_id = v.atom_id)
    )
    -- Le département lui-même, y compris les atomes sans polygone GEOFLA que
    -- le test de voisinage ne pourrait pas trouver.
    SELECT d.atom_id FROM dedans d
    UNION
    SELECT c.atom_id FROM cand_geofla c WHERE ST_DWithin(c.vg, c.sg, 100)
    UNION
    SELECT c.atom_id FROM cand_anr c WHERE ST_DWithin(c.vg, c.sg, 100);
$$;

COMMENT ON FUNCTION partition_voisinage(date, text) IS
    'Le département et son anneau de contexte réel — les atomes limitrophes en 2011 (GEOFLA) ou à la date (ANR), pas une boîte englobante. Rend tout quand p_dep est NULL n''a pas de sens : appeler avec un département.';


-- LA RÈGLE HISTORIQUE, CONSERVÉE COMME CODE VIVANT ET NON COMME COMMENTAIRE.
-- Elle n'est appelée par rien : `partition_un_dep` appelle `partition_reprise`,
-- définie plus bas, qui porte la règle en vigueur depuis le 5 septembre 2026.
-- On la garde pour que la comparaison des deux reste jouable à toute date —
-- c'est ce que fait `sql/diag/86_reprise_mosaique.sql`. *Une règle remplacée dont on
-- ne garde que la prose ne se compare plus à rien.*
--
-- SON DÉFAUT, EN UNE PHRASE : `ST_Dump` ne sépare que les composantes
-- DÉCONNECTÉES, donc six filles voisines ne font qu'un morceau, `DISTINCT ON`
-- le donne à une seule, et les cinq autres ne sont pas dessinées.
CREATE FUNCTION partition_reprise_morceau(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    WITH proches AS (SELECT atom_id FROM partition_voisinage(p_date, p_dep)),
    -- Les atomes vivants à la date, dans le cadre.
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction
        FROM   membership m
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL
                OR m.atom_id IN (SELECT atom_id FROM proches))
    ),
    -- Ceux qu'ANR ne pourvoit pas à cette date, et qui ont un repli pour dire
    -- où ils sont. Les fractions sont hors sujet : ANR ne les pourvoit jamais.
    manquant AS (
        SELECT v.atom_id, ag.geom AS g_repli
        FROM   vivant v
        JOIN   atom_geom ag ON ag.atom_id = v.atom_id
        WHERE  NOT v.fraction
          AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                           WHERE g.atom_id = v.atom_id AND g.periode @> p_date)
    ),
    -- Y′ : la première année > D où ANR reparle d'eux. Naissance ou
    -- rétablissement, ANR n'a qu'une manière de le dire.
    reprise AS (
        SELECT mq.atom_id, mq.g_repli,
               min(lower(g.periode)) AS d_reprise
        FROM   manquant mq
        JOIN   atom_geom_anr g ON g.atom_id = mq.atom_id
                              AND lower(g.periode) > p_date
        GROUP  BY mq.atom_id, mq.g_repli
    ),
    -- La mère : le voisin pourvu à la date, que le repli touche, et dont la
    -- chronologie ANR se coupe exactement en Y′. À plusieurs candidats, celui
    -- que le repli recouvre le plus — un départage, pas un critère.
    mere AS (
        SELECT DISTINCT ON (r.atom_id)
               r.atom_id, r.d_reprise, gb.atom_id AS mere_id,
               gb.geom AS g_avant, gm.geom AS g_apres
        FROM   reprise r
        JOIN   atom_geom_anr gb ON gb.periode @> p_date
                               AND gb.atom_id <> r.atom_id
                               AND ST_Intersects(gb.geom, r.g_repli)
        JOIN   atom_geom_anr gm ON gm.atom_id = gb.atom_id
                               AND lower(gm.periode) = r.d_reprise
        ORDER  BY r.atom_id,
                  ST_Area(ST_Intersection(gb.geom, r.g_repli)) DESC,
                  gb.atom_id
    ),
    -- La différence, et les fratries. `count(*)` est ici un agrégat ordinaire
    -- sur les filles d'un même couple (mère, Y′) — surtout pas une fonction de
    -- fenêtre posée après le GROUP BY, qui compterait les groupes et rendrait
    -- 1 partout.
    -- `(array_agg(…))[1]` et non `min(…)` : PostGIS ne fournit pas d'agrégat
    -- `min` sur une géométrie. Les deux polygones du couple (mère, Y′) sont
    -- identiques dans tout le groupe — n'importe lequel fait l'affaire, il
    -- faut juste pouvoir en désigner un sans invoquer un ordre qui n'existe pas.
    -- `ST_CollectionExtract(…, 3)` ne garde que le surfacique. Une différence
    -- entre deux polygones qui partagent un bout de frontière rend volontiers
    -- une GeometryCollection avec des lisières linéaires ; `ST_Multi` refuse
    -- une GeometryCollection, et l'erreur ne tomberait que sur le département
    -- où le cas se présente. On la retire ici plutôt que de l'apprendre là-bas.
    diff AS (
        SELECT m.mere_id, m.d_reprise, count(*)::int AS fratrie,
               ST_CollectionExtract(
                   ST_Difference((array_agg(m.g_avant))[1],
                                 (array_agg(m.g_apres))[1]), 3) AS reste
        FROM   mere m
        GROUP  BY m.mere_id, m.d_reprise
    ),
    -- Le dépliage AVANT la numérotation, en deux niveaux : `ST_Dump` est une
    -- fonction à retour multiple et `row_number()` une fonction de fenêtre, et
    -- les mettre dans la même liste de sélection fait dépendre le résultat de
    -- l'ordre d'évaluation choisi par le planificateur.
    --
    -- Chaque morceau porte ensuite un identifiant entier : `DISTINCT ON` sur
    -- une géométrie s'appuierait sur l'opérateur `=` de PostGIS, dont la
    -- sémantique a changé entre versions. Un entier ne change pas de sens.
    eclat AS (
        SELECT d.mere_id, d.d_reprise, d.fratrie,
               (ST_Dump(d.reste)).geom AS g
        FROM   diff d
    ),
    morceau AS (
        SELECT row_number() OVER () AS mid, e.*
        FROM   eclat e
    ),
    attribue AS (
        SELECT DISTINCT ON (mo.mid)
               me.atom_id, mo.mid, mo.g, mo.mere_id, mo.d_reprise, mo.fratrie
        FROM   morceau mo
        JOIN   mere me ON me.mere_id = mo.mere_id
                      AND me.d_reprise = mo.d_reprise
        JOIN   reprise r ON r.atom_id = me.atom_id
        ORDER  BY mo.mid,
                  ST_Area(ST_Intersection(r.g_repli, mo.g)) DESC,
                  me.atom_id
    )
    -- LE `HAVING` FERME UNE TRAPPE, ET N'ARBITRE RIEN. Quand tous les morceaux
    -- attribués à un atome sont vides — cas mesuré le 5 septembre 2026 sur
    -- L'Étang-Bertrand (13202) et Courbiac (10603) —, l'union rend un
    -- `MULTIPOLYGON EMPTY`, qui n'est PAS `NULL`. L'atome sortait donc d'ici
    -- comme servi, comptait `source = 'reprise'` au § (a), n'apparaissait ni
    -- dans les replis résiduels ni dans les muets, et ne dessinait rien : il
    -- était invisible aux deux comptes à la fois.
    --
    -- L'écarter ici le fait retomber sur le `coalesce` du § (a), donc sur son
    -- polygone GEOFLA — R5, le comportement DÉCLARÉ. Rien n'est inventé, une
    -- fille muette redevient comptable.
    --
    -- *Un test `IS NULL` sur une géométrie ne teste pas l'absence de géométrie :
    -- PostGIS distingue « pas de valeur » de « valeur vide », et seul le premier
    -- se voit.* Le `NOT ST_IsEmpty(NULL)` valant NULL, un `NULL` égaré serait
    -- écarté par la même ligne — c'est voulu.
    SELECT a.atom_id,
           ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(a.g)), 3)),
           max(a.mere_id),
           extract(year FROM max(a.d_reprise))::int,
           max(a.fratrie)::int
    FROM   attribue a
    GROUP  BY a.atom_id
    HAVING NOT ST_IsEmpty(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(a.g)), 3));
$$;

COMMENT ON FUNCTION partition_reprise_morceau(date, text) IS
    'RÈGLE HISTORIQUE, plus appelée : le morceau connexe entier va à la fille dont le repli le recouvre le plus. Conservée pour comparaison (sql/diag/86_reprise_mosaique.sql).';


-- ---------------------------------------------------------------------------
-- § 4 bis. LA RÈGLE EN VIGUEUR DEPUIS LE 5 SEPTEMBRE 2026 — la mosaïque.
--
--      Tout est identique à la précédente jusqu'à `diff` compris. Seule
--      l'attribution change, et elle se raccourcit : plus de dépliage, plus de
--      numérotation de morceaux, plus de `DISTINCT ON` sur un morceau.
--
--          AVANT   le morceau connexe entier à la fille dont le repli le
--                  recouvre le plus ;
--          APRÈS   chaque fille reçoit `reste ∩ son repli`, puis ce qu'aucun
--                  repli ne réclame va, ENTRE SŒURS, à celle qui partage le
--                  plus long bord avec lui.
--
--      CE QUI L'A AUTORISÉE, mesuré avant d'être écrit : la somme des replis
--      des sœurs reproduit le morceau à moins d'un pour cent (73,793 contre
--      73,518 pour Tournon-d'Agenais ; 18,942 contre 19,080 pour Bricquebec).
--      La mosaïque des replis PAVE le territoire à partager, elle ne le devine
--      pas. Le repli reste un indice de POSITION et jamais une mesure de
--      surface — ce que la règle précédente affirmait déjà de lui. Ni seuil, ni
--      proportion, ni ligne tracée à la main.
--
--      ET LE SECOND TEMPS N'EST PAS UNE RÈGLE DE PLUS. La mosaïque nue laisse
--      **559,28 km², 10,22 %** du sol sans propriétaire ; le treillis les
--      comblerait au § (e), mais au profit de voisins ÉTRANGERS à la fratrie,
--      et le comblement national vaut 33 km² sur 23 départements — le
--      quintupler pour réparer autre chose serait déplacer le problème. Le
--      comblement est donc joué d'abord entre sœurs, avec la règle du § (e)
--      mot pour mot. *Une règle existante rendue à la portée où elle a un sens
--      n'est pas une règle nouvelle.*
--
--      MESURÉ EN BASE LE 5 SEPTEMBRE 2026 (`sql/diag/86_reprise_mosaique.sql`) :
--
--        servies ................. 435  →  447   (+12, les muettes connues)
--        sol repris, en union .... 5 469,9  →  5 469,9 km²   INCHANGÉ
--        reliquat sans maître .... 559,280  →  0,000 km²
--        Tournon-d'Agenais ....... 1 fille dessinée  →  6, somme 73,518 exacte
--        Bricquebec .............. 1  →  2, somme 19,080 exacte
--
--      ET SUR LA CARTE, passe nationale de `check_partition` le même jour —
--      c'est la seule mesure qui fasse foi, la reprise n'étant que l'entrée du
--      treillis :
--
--        atomes dessinés ............. 38 129  →  38 142   (+13)
--        dont repris ..................   433  →     447
--        dont repli résiduel ..........    84  →      83
--        recouvrement hors fraction .. 0,000  →  0,000 km²   LE CONTRÔLE TIENT
--        couture entre départements .. 0,019  →  0,019 km²
--        emprise hors fraction ....... 548 576 → 548 576 km²
--        géométries invalides .........     0  →       0
--
--      **Les treize filles muettes sont sur la carte**, et les 5,3 km² de
--      prétentions concurrentes ont bien été absorbés par le `departage` : le
--      recouvrement reste nul, l'emprise ne bouge pas d'un km². Aucun sol n'a
--      été créé — treize communes ont cessé d'être dessinées sous le nom d'une
--      sœur.
--
--      LE SEUL PRIX, ET IL EST DÉCLARÉ : la somme des aires ligne à ligne vaut
--      5 475,2 contre 5 469,9 en union, soit **5,3 km² (0,097 %) où deux sœurs
--      réclament le même sol**. C'est le défaut connu des replis qui se
--      recouvrent, et il n'est pas tranché ici : le treillis du § (d) donne
--      chaque face à un seul propriétaire, par `departage`, qui est
--      déterministe et déjà déclaré. *Une règle qui produit des prétentions n'a
--      pas à les départager quand l'étape suivante est faite pour ça.*
-- ---------------------------------------------------------------------------
-- LE VOISINAGE EN ARGUMENT — 30 novembre 2026. `partition_voisinage` coûtait
-- autant que tout le reste, et la partition d'une date la calculait trois
-- fois (reprise, filles à naître, sources). Les variantes `…_parmi` reçoivent
-- la liste déjà calculée ; `partition_un_dep` la calcule une fois. Les
-- signatures `(date, text)` restent, enveloppes des variantes : l'export et
-- les diagnostics les testent par `to_regprocedure`.
CREATE FUNCTION partition_reprise_parmi(p_date date, p_dep text, p_proches text[])
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    WITH proches AS (SELECT unnest(p_proches) AS atom_id),
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction
        FROM   membership m
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL OR m.atom_id IN (SELECT atom_id FROM proches))
    ),
    manquant AS (
        SELECT v.atom_id, ag.geom AS g_repli
        FROM   vivant v
        JOIN   atom_geom ag ON ag.atom_id = v.atom_id
        WHERE  NOT v.fraction
          AND  NOT EXISTS (SELECT 1 FROM atom_geom_anr g
                           WHERE g.atom_id = v.atom_id AND g.periode @> p_date)
    ),
    reprise AS (
        SELECT mq.atom_id, mq.g_repli, min(lower(g.periode)) AS d_reprise
        FROM   manquant mq
        JOIN   atom_geom_anr g ON g.atom_id = mq.atom_id
                              AND lower(g.periode) > p_date
        GROUP  BY mq.atom_id, mq.g_repli
    ),
    mere AS (
        SELECT DISTINCT ON (r.atom_id)
               r.atom_id, r.d_reprise, gb.atom_id AS mere_id,
               gb.geom AS g_avant, gm.geom AS g_apres
        FROM   reprise r
        JOIN   atom_geom_anr gb ON gb.periode @> p_date
                               AND gb.atom_id <> r.atom_id
                               AND ST_Intersects(gb.geom, r.g_repli)
        JOIN   atom_geom_anr gm ON gm.atom_id = gb.atom_id
                               AND lower(gm.periode) = r.d_reprise
        ORDER  BY r.atom_id,
                  ST_Area(ST_Intersection(gb.geom, r.g_repli)) DESC,
                  gb.atom_id
    ),
    diff AS (
        SELECT m.mere_id, m.d_reprise, count(*)::int AS fratrie,
               ST_CollectionExtract(
                   ST_Difference((array_agg(m.g_avant))[1],
                                 (array_agg(m.g_apres))[1]), 3) AS reste
        FROM   mere m
        GROUP  BY m.mere_id, m.d_reprise
    ),
    -- Premier temps : chaque fille prend ce que SON repli couvre dans le reste.
    -- Une fratrie contiguë cesse d'être un cas particulier — on ne partage plus
    -- des morceaux, on partage du sol.
    part AS (
        SELECT me.atom_id, d.mere_id, d.d_reprise, d.fratrie, d.reste,
               ST_CollectionExtract(
                   ST_Intersection(d.reste, r.g_repli), 3) AS g
        FROM   diff d
        JOIN   mere me ON me.mere_id = d.mere_id AND me.d_reprise = d.d_reprise
        JOIN   reprise r ON r.atom_id = me.atom_id
    ),
    -- Second temps : le sol qu'aucun repli ne réclame, à la sœur qui partage
    -- avec lui le plus long bord. `ST_Distance` départage quand une composante
    -- ne touche aucune sœur ; `atom_id` en dernier pour que le résultat ne
    -- dépende pas de l'ordre du planificateur. Le `row_number` est là parce
    -- qu'un `DISTINCT ON` sur une géométrie s'appuierait sur l'opérateur `=` de
    -- PostGIS, dont la sémantique a changé entre versions — même précaution
    -- qu'au `mid` de la règle précédente.
    reliquat AS (
        SELECT p.mere_id, p.d_reprise,
               (ST_Dump(ST_CollectionExtract(
                   ST_Difference((array_agg(p.reste))[1],
                                 ST_UnaryUnion(ST_Collect(p.g))), 3))).geom AS g
        FROM   part p
        GROUP  BY p.mere_id, p.d_reprise
    ),
    rid AS (SELECT row_number() OVER () AS rid, r.* FROM reliquat r),
    comble AS (
        SELECT DISTINCT ON (x.rid) x.rid, x.g, p.atom_id
        FROM   rid x
        JOIN   part p ON p.mere_id = x.mere_id AND p.d_reprise = x.d_reprise
        WHERE  NOT ST_IsEmpty(p.g)
        ORDER  BY x.rid,
                  ST_Length(ST_Intersection(ST_Boundary(x.g),
                                            ST_Boundary(p.g))) DESC,
                  ST_Distance(x.g, p.g) ASC,
                  p.atom_id
    ),
    tout AS (
        SELECT p.atom_id, p.mere_id, p.d_reprise, p.fratrie, p.g
        FROM   part p WHERE NOT ST_IsEmpty(p.g)
        UNION ALL
        SELECT c.atom_id, p.mere_id, p.d_reprise, p.fratrie, c.g
        FROM   comble c JOIN part p ON p.atom_id = c.atom_id
    )
    -- Le `HAVING` reste, et il garde son rôle : une fille dont le repli ne
    -- touche pas le reste — le piège de Villieu-Loyes-Mollon — ne reçoit rien
    -- et retombe sur R5, le comportement déclaré, au lieu d'entrer dans le
    -- treillis avec un polygone qui ne borde rien.
    SELECT t.atom_id,
           ST_Multi(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(t.g)), 3)),
           max(t.mere_id),
           extract(year FROM max(t.d_reprise))::int,
           max(t.fratrie)::int
    FROM   tout t
    GROUP  BY t.atom_id
    HAVING NOT ST_IsEmpty(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(t.g)), 3));
$$;

CREATE FUNCTION partition_reprise(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry, mere_id text, an_reprise int,
               fratrie int)
LANGUAGE sql STABLE AS $$
    SELECT * FROM partition_reprise_parmi(p_date, p_dep,
        CASE WHEN p_dep IS NOT NULL
             THEN ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x) END);
$$;

COMMENT ON FUNCTION partition_reprise(date, text) IS
    'La reprise : territoire(fille, D) = (voisin(D) − voisin(Y′)) ∩ repli(fille), le reliquat allant à la sœur au plus long bord. Depuis le 17 novembre 2026, ne sert plus que les communes RÉTABLIES : les filles pas encore nées sont rendues à leur mère (partition_a_naitre).';

-- ---------------------------------------------------------------------------
-- § 4 ter. LE SOL RENDU À LA MÈRE — décision d'Adrien du 16 novembre 2026
--          (RETOUR_23_NOVEMBRE.md § 4, point 9 : « 9 oui »).
--
--      La reprise donnait à une fille reportée en arrière par `11_scission` le
--      sol qu'elle aurait plus tard, dès avant sa naissance : bonne
--      ATTRIBUTION (le pari de `11`, contrôlé par ANR, 357 dates sur 359),
--      mauvaise IDENTITÉ — le sol était dessiné sous le nom d'une commune qui
--      n'existait pas encore (JOURNAL, 6 septembre : 367 atomes, 4 572 km²).
--
--      DÉSORMAIS : un atome non-fraction que la base fait vivre à la date et
--      dont le PREMIER polygone ANR commence après elle n'est pas dessiné. Son
--      sol reste à celui que ANR dessine à la date — la mère — et suit le
--      canton de la mère. La fille garde ses appartenances : `membership`
--      n'est pas touchée, seul le dessin change.
--
--      CE QUI N'EST PAS RENDU : la commune RÉTABLIE (un polygone ANR avant la
--      date, un trou, un polygone après). Elle existait avant ; la reprise la
--      sert comme avant, et l'arbitrage d'Adrien du 13 octobre (les fusionnées
--      gardent leur appartenance et leur dessin) reste intact. Ni l'atome
--      qu'ANR ne pourvoit à aucune date : rien ne dit quand il naît, il reste
--      en repli.
--
--      RÉVERSIBLE SANS REJOUER : `SET histgis.sol_avant_naissance = 'fille'`
--      rend l'ensemble vide, donc la règle du 5 septembre mot pour mot. C'est
--      aussi ce qui permet de mesurer l'écart sur la même base.
--
--      Mesuré le 17 novembre 2026 : 381 atomes concernés à une date au moins,
--      379 vivants au 1870-12-01, 140 au 1900-12-01, 23 au 1930-12-01, aucun
--      après 1960 ; 74 départements.
-- ---------------------------------------------------------------------------
CREATE FUNCTION partition_a_naitre_parmi(p_date date, p_dep text, p_proches text[])
RETURNS TABLE (atom_id text, naissance date)
LANGUAGE sql STABLE AS $$
    SELECT v.atom_id, min(lower(g.periode))
    FROM  (SELECT DISTINCT m.atom_id
             FROM membership m
             JOIN atom a ON a.atom_id = m.atom_id
            WHERE m.periode @> p_date AND NOT a.fraction
              AND (p_dep IS NULL OR m.atom_id = ANY (p_proches))) v
    JOIN   atom_geom_anr g ON g.atom_id = v.atom_id
    WHERE  coalesce(current_setting('histgis.sol_avant_naissance', true), '') <> 'fille'
    GROUP  BY v.atom_id
    HAVING min(lower(g.periode)) > p_date;
$$;

CREATE FUNCTION partition_a_naitre(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, naissance date)
LANGUAGE sql STABLE AS $$
    SELECT * FROM partition_a_naitre_parmi(p_date, p_dep,
        CASE WHEN p_dep IS NOT NULL
             THEN ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x) END);
$$;

COMMENT ON FUNCTION partition_a_naitre(date, text) IS
    'Les filles pas encore nées chez ANR à la date : non dessinées, leur sol reste à la mère (décision d''Adrien du 16 novembre 2026). Vide si histgis.sol_avant_naissance = ''fille''.';

-- ---------------------------------------------------------------------------
-- § 4-5. Le treillis, l'arbitrage, le comblement.
--
--      Écrit en PL/pgSQL et pas en SQL pur pour une seule raison : le
--      comblement est ITÉRATIF. Un trou peut ne toucher que d'autres trous, et
--      il faut recommencer jusqu'à ce qu'un tour n'attribue plus rien — après
--      quoi ce qui reste est DÉCLARÉ, jamais comblé au jugé.
-- ---------------------------------------------------------------------------
-- VOLATILE, et non STABLE : la fonction crée des tables temporaires. Le
-- déclarer STABLE serait un mensonge au planificateur, et interdirait l'appel
-- dans une transaction en lecture seule sans que l'erreur dise pourquoi.
--
-- UN DÉPARTEMENT À LA FOIS, TOUJOURS, ET C'EST STRUCTUREL.
-- Cette fonction-ci ne traite qu'un département ; `carte_partition_atome` la
-- boucle. La première version acceptait `NULL` et bâtissait UN SEUL treillis
-- national : `ST_Union` sur les frontières des 38 000 communes de France, puis
-- `ST_Polygonize` dessus. Lancée le 2 septembre, elle n'a jamais rendu la main.
--
-- Ce n'est pas une lenteur, c'est un changement de régime : nouer un graphe
-- planaire coûte en n log n dans le meilleur cas et bien davantage quand les
-- arêtes se croisent, et rien dans le résultat ne le justifie — un atome ne
-- dispute jamais une face à un autre situé à cent kilomètres. Le découpage par
-- département avec anneau de contexte rend EXACTEMENT le même TREILLIS, puisque
-- l'anneau contient tout ce qui peut toucher le département.
--
-- *Une opération globale qui n'a que des effets locaux doit être découpée ;
-- le seul travail est de choisir un cadre plus large que la portée des effets.*
--
-- ET CE PARAGRAPHE A DIT « LE MÊME DESSIN » JUSQU'AU 5 SEPTEMBRE 2026, CE QUI
-- EST FAUX. Le treillis est découpable ; LA REPRISE NE L'EST PAS. Dans
-- `partition_reprise`, le bloc `vivant` est filtré par le département et le
-- bloc `mere` interroge `atom_geom_anr` sans restriction : à l'échelle d'un
-- département, moins de filles concourent pour le même morceau, et une fille
-- qui perd au national gagne en local. Mesuré le 5 septembre : 13 filles
-- muettes au national, 1 seule vue par la carte, qui boucle par département.
--
-- *Une opération n'est découpable que si ses effets sont locaux. Le treillis
-- l'est, un arbitrage entre prétendants ne l'est pas, et les deux vivaient dans
-- ce fichier sous la même justification.*
--
-- Corollaire non résolu, et plus gênant que l'écart de comptage : une fratrie à
-- cheval sur deux départements peut se voir attribuer le même morceau deux
-- fois, une fois dans chaque passe. La ligne « couture entre départements » du
-- § 7 est exactement l'endroit où cela se lirait — elle a été écrite pour
-- surveiller le treillis, elle surveille aussi ceci.
-- Lue par le § (d bis) ; remplie par `170`. Vide, elle ne change rien.
CREATE TABLE IF NOT EXISTS anr_variante_geom (
    poly_id  text PRIMARY KEY,
    atom_id  text NOT NULL,
    periode  daterange NOT NULL,
    verdict  text,
    geom     geometry(MultiPolygon, 2154) NOT NULL
);
CREATE INDEX IF NOT EXISTS anr_variante_geom_geom_idx ON anr_variante_geom USING gist (geom);

-- Lue par le § (e) ; remplie par `197` (l'étang de Berre). Vide, elle ne
-- change rien. Un plan d'eau déclaré ici n'est le sol de personne : une face
-- orpheline dont le point intérieur y tombe reste BLANCHE au lieu d'être
-- comblée. Elle ne retire rien à une face qu'un polygone source réclame.
CREATE TABLE IF NOT EXISTS plan_eau (
    nom   text PRIMARY KEY,
    geom  geometry(MultiPolygon, 2154) NOT NULL,
    note  text
);
CREATE INDEX IF NOT EXISTS plan_eau_geom_idx ON plan_eau USING gist (geom);
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'histgis_carte') THEN
        GRANT SELECT ON plan_eau TO histgis_carte;
    END IF;
END $$;

CREATE FUNCTION partition_un_dep(p_date date, p_dep text)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE
-- 30 NOVEMBRE 2026 — LES PLANS GÉNÉRIQUES. PL/pgSQL garde le plan de chaque
-- requête de la fonction ; au sixième appel dans une même session, il peut
-- passer à un plan GÉNÉRIQUE, établi sans connaître la date ni le
-- département. Mesuré sur 76 en 1973 : 4,6 s aux cinq premiers appels, 38 s à
-- partir du sixième. Or l'export appelle la partition des centaines de fois
-- par session : il tournait presque tout entier sur les plans lents. Le
-- réglage vaut pour la durée de l'appel, fonctions appelées comprises.
SET plan_cache_mode = force_custom_plan
AS $$
-- `RETURNS TABLE` déclare `atom_id`, `geom`, `source`, `motif` et `dedans`
-- comme des VARIABLES PL/pgSQL, et les tables temporaires ci-dessous portent
-- des colonnes des mêmes noms. Sans cette directive, la moindre référence non
-- qualifiée — `DELETE FROM t84_src WHERE geom IS NULL OR …` — échoue à l'exécution
-- sur « column reference is ambiguous », et pas au chargement du fichier : le
-- corps d'une fonction PL/pgSQL n'est analysé qu'au premier appel.
--
-- `use_column` est sans danger ici : les seules vraies variables sont `n_pose`
-- et `tour`, qui ne portent le nom d'aucune colonne. *Une fonction qui rend une
-- table se donne un jeu de noms réservés, et il vaut mieux le déclarer une fois
-- que le contourner à chaque ligne.*
#variable_conflict use_column
DECLARE
    n_pose  bigint;
    tour    int := 0;
    fid_max int;
    proches_dep text[];
BEGIN
    -- Le garde-fou qui manquait. Sans lui, un `NULL` égaré ici rebâtit le
    -- treillis national et la session semble bloquée sans un mot.
    IF p_dep IS NULL THEN
        RAISE EXCEPTION 'partition_un_dep : un département est obligatoire. '
                        'Pour la France entière, appeler '
                        'carte_partition_atome(date), qui boucle.';
    END IF;

    -- `partition_reprise` est appelée une fois et matérialisée : elle est
    -- coûteuse, et le § 4 en a besoin deux fois — pour donner à la fille, puis
    -- pour retrancher de la mère.
    DROP TABLE IF EXISTS t84_rep;
    -- Le voisinage, UNE fois (voir `partition_reprise_parmi`).
    proches_dep := ARRAY(SELECT x.atom_id FROM partition_voisinage(p_date, p_dep) x);

    CREATE TEMP TABLE t84_rep ON COMMIT DROP AS
    SELECT * FROM partition_reprise_parmi(p_date, p_dep, proches_dep);
    CREATE INDEX ON t84_rep (atom_id);
    CREATE INDEX ON t84_rep (mere_id);

    -- § 4 ter : les filles pas encore nées ne sont pas dessinées, et leur
    -- reprise est retirée AVANT que la mère soit réduite : la mère garde
    -- alors tout son polygone ANR de la date. Les rétablies restent servies.
    DROP TABLE IF EXISTS t84_nait;
    CREATE TEMP TABLE t84_nait ON COMMIT DROP AS
    SELECT * FROM partition_a_naitre_parmi(p_date, p_dep, proches_dep);
    DELETE FROM t84_rep r USING t84_nait n WHERE r.atom_id = n.atom_id;

    -- (a) La source : ANR, la reprise, le repli — un polygone par atome.
    DROP TABLE IF EXISTS t84_src;
    CREATE TEMP TABLE t84_src ON COMMIT DROP AS
    WITH proches AS (SELECT unnest(proches_dep) AS atom_id),
    -- `dedans` sépare le département demandé de son anneau de contexte : le
    -- contexte tient la topologie et ne sort jamais du résultat.
    vivant AS (
        SELECT DISTINCT m.atom_id, a.fraction,
               bool_or(p_dep IS NULL OR u.dep = p_dep) AS dedans
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        JOIN   atom a ON a.atom_id = m.atom_id
        WHERE  m.periode @> p_date
          AND  (p_dep IS NULL
                OR m.atom_id IN (SELECT atom_id FROM proches))
        GROUP  BY m.atom_id, a.fraction
    ),
    rep AS (SELECT * FROM t84_rep)
    SELECT v.atom_id,
           v.fraction,
           v.dedans,
           coalesce(r.geom, ga.geom, gc.geom, ag.geom)     AS geom,
           CASE WHEN r.atom_id IS NOT NULL THEN 'reprise'
                WHEN ga.atom_id IS NOT NULL THEN 'anr'
                WHEN gc.geom IS NOT NULL THEN 'anr'
                WHEN ag.atom_id IS NOT NULL THEN 'repli'
                ELSE 'sans_geom' END                       AS source
    FROM   vivant v
    LEFT   JOIN rep r ON r.atom_id = v.atom_id
    LEFT   JOIN atom_geom_anr ga
           ON ga.atom_id = v.atom_id AND ga.periode @> p_date
    -- LA COMMUNE FUSIONNÉE QUI GARDE SON APPARTENANCE — 13 octobre 2026, arbitrage
    -- d'Adrien : « les communes fusionnées on garde leur appartenance pour tracer
    -- leur chemin mais il faut modifier la carte en conséquence ». Goux, réunie à
    -- Dole en 1973, garde son canton jusqu'en 1999 ; son ANR est close, et son
    -- repli est le polygone du SUCCESSEUR — Dole entière. En 1980 la carte lui
    -- donnait 3 719 ha, superposés aux deux fractions de Dole. Un atome vivant
    -- dont l'ANR s'est tue avant la date, et qu'aucune reprise ne sert, est donc
    -- dessiné sur son DERNIER polygone ANR : source datée, plus petite que celle
    -- de la commune qui l'a absorbée, elle gagne ses faces au § (d) et la ville
    -- sort diminuée d'autant — le sol n'est compté qu'une fois.
    LEFT   JOIN LATERAL (
        SELECT x.geom FROM atom_geom_anr x
        WHERE  x.atom_id = v.atom_id AND NOT v.fraction
          AND  upper(x.periode) <= p_date
        ORDER  BY upper(x.periode) DESC LIMIT 1) gc ON ga.atom_id IS NULL AND r.atom_id IS NULL
    LEFT   JOIN atom_geom ag ON ag.atom_id = v.atom_id
    WHERE  NOT EXISTS (SELECT 1 FROM t84_nait n WHERE n.atom_id = v.atom_id);

    -- Le second verrou de la même trappe, et il ne fait pas double emploi : le
    -- `HAVING` de `partition_reprise` écarte les vides QU'ELLE produit, celui-ci
    -- écarte tous les autres, d'où qu'ils viennent. Un polygone vide entre dans
    -- le treillis, ne borde rien, ne gagne aucune face et disparaît sans un mot
    -- — il n'est même pas compté comme atome sans face.
    --
    -- CE QU'IL FAUT SAVOIR AVANT DE S'EN FÉLICITER : cette ligne SUPPRIME, elle
    -- ne fait pas retomber sur le repli. Le `coalesce` ci-dessus a déjà choisi
    -- sa source, et un `atom_geom_anr` vide serait pris par lui avant que le
    -- repli ait sa chance. Écarté ici, un tel atome deviendrait absent plutôt
    -- que fantôme — mieux, mais pas encore juste. Aucun cas n'est connu à ce
    -- jour ; s'il en paraît un, le remède est dans le `coalesce`, pas ici.
    DELETE FROM t84_src WHERE geom IS NULL OR ST_IsEmpty(geom);

    -- LES MUETS — 27 octobre 2026, signalé par Adrien (Missy-aux-Bois, 02).
    -- Une commune qu'ANR dessine à la date mais qui n'a AUCUN rattachement
    -- n'entrait pas dans `vivant` : son sol devenait un trou interne, et le
    -- comblement (§ e) le donnait au voisin. Missy, sans canton de 1941 à
    -- 1968, était dessinée par Saconin-et-Breuil (11,7 km² au lieu de 8,7) :
    -- l'erreur de la base devenait invisible sur la carte, de 177 à 655
    -- communes par année entre 1945 et 1985. *Le comblement est fait pour les
    -- interstices du dessin, pas pour les trous de la base.*
    -- Le muet entre dans le treillis pour y tenir son sol, et n'en sort pas
    -- (`dedans` faux) : sa place reste BLANCHE, et `check_partition` la compte.
    -- Garde : un polygone qu'un atome vivant recouvre à plus de 5 % n'est pas
    -- un muet mais un ancien contour (fusion, rétablissement) — il reste dehors.
    INSERT INTO t84_src (atom_id, fraction, dedans, geom, source)
    SELECT g.atom_id, false, false, g.geom, 'muet'
    FROM   atom_geom_anr g
    JOIN   atom a ON a.atom_id = g.atom_id
    WHERE  g.periode @> p_date
      AND  NOT a.fraction AND g.atom_id NOT LIKE '%#%'
      AND  NOT ST_IsEmpty(g.geom)
      AND  g.geom && (SELECT ST_Extent(s.geom) FROM t84_src s WHERE s.dedans)
      AND  NOT EXISTS (SELECT 1 FROM t84_src s WHERE s.atom_id = g.atom_id)
      -- Ni l'atome ni aucune de ses fractions n'a de rattachement. Par
      -- `atom.cassini` (l'entier et ses fractions `X#…` partagent la même
      -- valeur, X) et non par `m.atom_id LIKE g.atom_id || '#%'` : un motif qui
      -- change à chaque ligne ne se sert d'aucun index, et `membership` était
      -- relue pour chaque polygone candidat — 43 s sur 68 pour la
      -- Seine-Maritime en 1973, 0,3 s ainsi (30 novembre 2026 ; sortie
      -- identique sur 76, 02, 38, et les 74 muets de Belfort en 1900).
      AND  NOT EXISTS (SELECT 1 FROM atom f
                        JOIN   membership m ON m.atom_id = f.atom_id
                        WHERE  f.cassini = g.atom_id AND m.periode @> p_date)
      AND  NOT EXISTS (SELECT 1 FROM t84_src s
                        WHERE s.geom && g.geom AND ST_Intersects(s.geom, g.geom)
                          AND ST_Area(ST_Intersection(s.geom, g.geom)) > 0.05 * ST_Area(g.geom));

    -- La mère se réduit à ce qu'elle garde. Sans cela, le treillis verrait la
    -- fille ET sa mère revendiquer le même sol, et `source_datee` donnerait le
    -- sol à la mère — le contraire de ce que la reprise vient d'établir.
    UPDATE t84_src s
       SET geom = ST_Multi(ST_CollectionExtract(
                      ST_Difference(s.geom, x.pris), 3))
      FROM (SELECT r.mere_id, ST_UnaryUnion(ST_Collect(r.geom)) AS pris
              FROM t84_rep r
             GROUP BY r.mere_id) x
     WHERE s.atom_id = x.mere_id
       AND NOT ST_IsEmpty(ST_CollectionExtract(
                              ST_Difference(s.geom, x.pris), 3));

    -- (b) Un propriétaire par polygone DISTINCT. Les fractions d'une même
    --     commune partagent le leur : elles ne doivent pas se disputer le
    --     treillis, elles ressortiront dupliquées au § 6, drapeau compris.
    --
    --     Le regroupement porte sur l'EMPREINTE seule. Ajouter `geom` au
    --     GROUP BY reviendrait à grouper aussi par l'opérateur d'égalité de
    --     PostGIS, dont la sémantique a changé entre versions : deux polygones
    --     identiques pourraient former deux groupes, et le treillis les verrait
    --     se disputer leur propre sol.
    DROP TABLE IF EXISTS t84_prop;
    CREATE TEMP TABLE t84_prop ON COMMIT DROP AS
    --     `(array_agg(...))[1]` plutôt que `min(geom)` : l'agrégat `min` sur
    --     une géométrie dépend d'un opclass btree que toutes les versions de
    --     PostGIS n'exposent pas de la même façon. Un tableau, si.
    SELECT (row_number() OVER (ORDER BY min(atom_id)))::int   AS pid,
           md5(ST_AsBinary(geom))                             AS empreinte,
           (array_agg(geom ORDER BY atom_id))[1]              AS geom,
           ST_Area((array_agg(geom ORDER BY atom_id))[1])     AS aire,
           bool_and(source = 'repli')                         AS est_repli,
           bool_or(dedans)                                    AS dedans,
           min(source)                                        AS source
    FROM   t84_src
    GROUP  BY md5(ST_AsBinary(geom));

    CREATE INDEX ON t84_prop USING gist (geom);
    ANALYZE t84_prop;

    -- (c) Le treillis. L'AGRÉGAT `ST_Union` sur les frontières, et surtout pas
    --     `ST_Node(ST_Collect(...))` : `ST_Collect` empile sans nouer et rend
    --     une GeometryCollection que `ST_Node` refuse. `ST_Union` noue en
    --     rendant une MultiLineString — sans quoi deux frontières qui se
    --     croisent hors sommet ne polygonisent pas, et la face manquante
    --     devient un trou que le § (e) comblerait sans savoir pourquoi.
    DROP TABLE IF EXISTS t84_face;
    CREATE TEMP TABLE t84_face ON COMMIT DROP AS
    SELECT (row_number() OVER ())::int AS fid,
           g                           AS geom,
           ST_PointOnSurface(g)        AS pt,
           NULL::int                   AS pid,
           NULL::text                  AS motif
    --     Trois niveaux et pas deux : `ST_Polygonize` n'a pas de variante
    --     scalaire, c'est un AGRÉGAT. L'appeler dans la même liste de sélection
    --     que le `ST_Dump` qui le consomme mêle un agrégat et une fonction à
    --     retour multiple, ce que le planificateur traite mal selon la version.
    --     On agrège d'abord, on déplie ensuite.
    FROM  (SELECT (ST_Dump(p)).geom AS g
             FROM (SELECT ST_Polygonize(l) AS p
                     FROM (SELECT ST_Union(ST_Boundary(geom)) AS l
                             FROM t84_prop) n) q) d
    WHERE NOT ST_IsEmpty(g);

    CREATE INDEX ON t84_face USING gist (pt);
    CREATE INDEX ON t84_face USING gist (geom);
    CREATE INDEX ON t84_face (fid);
    ANALYZE t84_face;

    -- (d) L'arbitrage. Une face, un propriétaire.
    WITH cand AS (
        SELECT f.fid, p.pid, p.est_repli, p.aire
        FROM   t84_face f
        JOIN   t84_prop p ON ST_Contains(p.geom, f.pt)
    ),
    enr AS (
        SELECT c.*,
               count(*)      OVER (PARTITION BY fid) AS n_cand,
               count(*) FILTER (WHERE NOT est_repli)
                             OVER (PARTITION BY fid) AS n_date
        FROM   cand c
    ),
    pris AS (
        SELECT DISTINCT ON (fid) fid, pid,
               CASE WHEN n_cand = 1 THEN 'unique'
                    WHEN n_date = 1 THEN 'source_datee'
                    ELSE 'departage' END AS motif
        FROM   enr
        ORDER  BY fid, est_repli, aire, pid
    )
    UPDATE t84_face f SET pid = pris.pid, motif = pris.motif
      FROM pris WHERE pris.fid = f.fid;

    -- (d bis) LA SUCCESSION — 6 décembre 2026, signalé par Adrien (Onet-le-
    -- Château et Salles-Curan, 12). Une commune RÉUNIE AVANT 1870 n'a pas
    -- d'atome : ANR la dessine, personne ne la réclame, et son sol est un trou
    -- du treillis. Le comblement (§ e) le donnait d'un bloc au voisin de plus
    -- long bord : en 1815, 294 km² de vingt-six communes du Lévézou et du
    -- Ségala à Salles-Curan (66 km² chez ANR), et les sept communes réunies
    -- à Onet-le-Château en 1837 (24,7 km²) au muet Sébazac, donc en blanc.
    -- Mesuré sur toute la France : 8 711 km² en 1815, 980 en 1850
    -- (`sql/diag/diag_succession.sql`).
    --
    -- Le sol orphelin va à l'atome dont un TÉMOIN le couvre, dans cet ordre :
    --   1. un atome vivant avant un atome que la base rattache avant sa
    --      naissance ANR (Druelle, posée dès 1815 par `169`) ;
    --   2. la variante ANR écartée par `82` et valide à la date (`170`) —
    --      témoin contemporain : Montjaux 0B jusqu'en 1834 contient
    --      Castelnau-Pégayrols, Sauclières 0A La Couvertoirade ;
    --   3. le premier polygone ANR POSTÉRIEUR à la date — celui qui l'a reçu
    --      à la réunion ;
    --   4. un non-muet avant un muet, puis le plus petit témoin.
    -- Ce qu'aucun témoin ne couvre reste au comblement.
    --
    -- LES TROUS OUVERTS. Un trou qui touche le bord du treillis n'est pas une
    -- face : `ST_Polygonize` ne ferme que ce qui est fermé. La Couvertoirade
    -- (Larzac, 63 km² en bordure de l'Hérault) restait ainsi BLANCHE en 1815,
    -- invisible au comblement comme à toute recette sur les faces. Ce que les
    -- témoins couvrent hors du treillis y entre donc comme faces orphelines.
    --
    -- Les découpes se font sur une grille de 1 cm (`gridSize`, GEOS ≥ 3.9) :
    -- sans elle, GEOS lève une TopologyException sur les polygones ANR de
    -- l'Aveyron dès 1815.
    DROP TABLE IF EXISTS t84_porteur;
    CREATE TEMP TABLE t84_porteur ON COMMIT DROP AS
    SELECT DISTINCT ON (s.atom_id) s.atom_id, p.pid, p.source = 'muet' AS muet,
           s.dedans, false AS nait
    FROM   t84_src s
    JOIN   t84_prop p ON p.empreinte = md5(ST_AsBinary(s.geom))
    ORDER  BY s.atom_id, p.pid;

    INSERT INTO t84_porteur (atom_id, pid, muet, dedans, nait)
    SELECT n.atom_id,
           (SELECT max(p.pid) FROM t84_prop p) + row_number() OVER (ORDER BY n.atom_id),
           false,
           EXISTS (SELECT 1 FROM membership m
                   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                   WHERE m.atom_id = n.atom_id AND m.periode @> p_date AND u.dep = p_dep),
           true
    FROM   t84_nait n
    WHERE  NOT EXISTS (SELECT 1 FROM t84_porteur x WHERE x.atom_id = n.atom_id);

    DROP TABLE IF EXISTS t84_temoin;
    CREATE TEMP TABLE t84_temoin ON COMMIT DROP AS
    SELECT pt.atom_id, pt.pid, pt.muet, pt.nait, t.des, ST_Area(t.geom) AS aire, t.geom
    FROM   t84_porteur pt
    JOIN  (SELECT v.atom_id, DATE '-infinity' AS des, v.geom
           FROM   anr_variante_geom v WHERE v.periode @> p_date
           UNION  ALL
           SELECT g.atom_id, lower(g.periode), g.geom
           FROM   atom_geom_anr g WHERE lower(g.periode) > p_date) t
           ON t.atom_id = pt.atom_id
    WHERE  t.geom && (SELECT ST_Extent(s.geom) FROM t84_src s WHERE s.dedans);
    CREATE INDEX ON t84_temoin USING gist (geom);
    ANALYZE t84_temoin;

    -- les trous ouverts : ce que les témoins couvrent hors du treillis
    SELECT max(fid) INTO fid_max FROM t84_face;
    INSERT INTO t84_face (fid, geom, pt, pid, motif)
    SELECT fid_max + row_number() OVER (), d.geom, ST_PointOnSurface(d.geom), NULL, NULL
    FROM  (SELECT ST_Difference(
                      ST_UnaryUnion(ST_Collect(t.geom), 0.01),
                      (SELECT ST_UnaryUnion(ST_Collect(f.geom), 0.01) FROM t84_face f),
                      0.01) AS g
           FROM   t84_temoin t) x,
           LATERAL ST_Dump(ST_CollectionExtract(x.g, 3)) d
    WHERE  ST_Area(d.geom) > 100;

    SELECT max(fid) INTO fid_max FROM t84_face;
    DROP TABLE IF EXISTS t84_succ;
    CREATE TEMP TABLE t84_succ ON COMMIT DROP AS
    WITH orph AS (SELECT fid, geom FROM t84_face WHERE pid IS NULL),
    inter AS (
        SELECT o.fid, t.pid, t.atom_id, t.nait, t.des, t.muet, t.aire,
               ST_CollectionExtract(ST_Intersection(o.geom, t.geom, 0.01), 3) AS geom
        FROM   orph o
        JOIN   t84_temoin t ON t.geom && o.geom AND ST_Intersects(t.geom, o.geom)
    ),
    cand AS MATERIALIZED (
        SELECT i.fid, i.pid, i.geom,
               row_number() OVER (PARTITION BY i.fid
                                  ORDER BY i.nait, i.des, i.muet, i.aire, i.atom_id) AS rang
        FROM   inter i
        WHERE  ST_Area(i.geom) > 0
    )
    SELECT c.fid, c.pid,
           ST_CollectionExtract(
               CASE WHEN prev.g IS NULL THEN c.geom
                    ELSE ST_Difference(c.geom, prev.g, 0.01) END, 3) AS geom
    FROM   cand c
    LEFT   JOIN LATERAL (
           SELECT ST_UnaryUnion(ST_Collect(c2.geom), 0.01) AS g
           FROM   cand c2 WHERE c2.fid = c.fid AND c2.rang < c.rang) prev ON true;
    DELETE FROM t84_succ s WHERE ST_IsEmpty(s.geom);

    -- un atome rattaché avant sa naissance ANR n'a pas de polygone : il
    -- entre au treillis par ce qu'il reçoit, et nulle part ailleurs.
    INSERT INTO t84_src (atom_id, fraction, dedans, geom, source)
    SELECT pt.atom_id, false, pt.dedans, x.g, 'succession'
    FROM   t84_porteur pt
    JOIN  (SELECT s.pid, ST_Multi(ST_UnaryUnion(ST_Collect(s.geom), 0.01)) AS g
           FROM t84_succ s GROUP BY s.pid) x ON x.pid = pt.pid
    WHERE  pt.nait;
    INSERT INTO t84_prop (pid, empreinte, geom, aire, est_repli, dedans, source)
    SELECT pt.pid, md5(ST_AsBinary(s.geom)), s.geom, ST_Area(s.geom), false,
           s.dedans, 'succession'
    FROM   t84_porteur pt
    JOIN   t84_src s ON s.atom_id = pt.atom_id AND s.source = 'succession'
    WHERE  pt.nait;

    INSERT INTO t84_face (fid, geom, pt, pid, motif)
    SELECT fid_max + row_number() OVER (), d.geom, ST_PointOnSurface(d.geom),
           x.pid, x.motif
    FROM  (SELECT s.pid, 'succession' AS motif, s.geom
           FROM   t84_succ s
           UNION  ALL
           -- le reste de la face, que le comblement traitera
           SELECT NULL, NULL,
                  ST_CollectionExtract(ST_Difference(o.geom, u.g, 0.01), 3)
           FROM   t84_face o
           JOIN  (SELECT s.fid, ST_UnaryUnion(ST_Collect(s.geom), 0.01) AS g
                  FROM t84_succ s GROUP BY s.fid) u ON u.fid = o.fid
           WHERE  o.pid IS NULL) x,
           LATERAL ST_Dump(x.geom) d
    WHERE  ST_Area(d.geom) > 0;

    DELETE FROM t84_face f
     WHERE f.fid <= fid_max AND f.pid IS NULL
       AND f.fid IN (SELECT s.fid FROM t84_succ s);

    -- (e) Le comblement, itératif. Au voisin partageant le plus long bord —
    -- qui n'est pas un muet quand un autre voisin existe (6 décembre 2026) :
    -- le muet garde sa place blanche, il n'a pas à l'étendre au sol d'autrui.
    --
    -- L'EAU — 14 décembre 2026, signalé par Adrien (« enlever l'étang de Berre
    -- de 1992 à 2012 »). Aucun polygone source, ANR ou GEOFLA, d'aucune date,
    -- ne contient l'étang. Jusqu'en 1992 il touche la mer par le chenal de
    -- Caronte : trou ouvert, pas une face, il reste blanc. Du 22 mars 1992 à
    -- 2012, Martigues et Istres sont en fractions, dessinées sur leur repli
    -- GEOFLA, et le polygone GEOFLA de Martigues enjambe le chenal : l'étang
    -- devient une face fermée de 154,8 km², que ce comblement donnait d'un
    -- bloc à Berre-l'Étang (plus long bord). Une face orpheline couverte par
    -- `plan_eau` n'est pas un interstice : elle sort du comblement et reste
    -- blanche. *Un trou que rien n'a jamais couvert n'est pas un oubli du
    -- dessin.*
    UPDATE t84_face f SET motif = 'eau'
     WHERE f.pid IS NULL
       AND EXISTS (SELECT 1 FROM plan_eau e
                    WHERE e.geom && f.pt AND ST_Covers(e.geom, f.pt));

    LOOP
        tour := tour + 1;
        WITH orphelin AS (SELECT fid, geom FROM t84_face
                          WHERE pid IS NULL AND motif IS DISTINCT FROM 'eau'),
        voisin AS (
            SELECT DISTINCT ON (o.fid) o.fid, v.pid
            FROM   orphelin o
            JOIN   t84_face v ON v.pid IS NOT NULL
                             AND v.fid <> o.fid
                             AND ST_Intersects(o.geom, v.geom)
            JOIN   t84_prop vp ON vp.pid = v.pid
            ORDER  BY o.fid,
                      vp.source = 'muet',
                      ST_Length(ST_Intersection(ST_Boundary(o.geom),
                                                ST_Boundary(v.geom))) DESC,
                      v.pid
        )
        UPDATE t84_face f SET pid = voisin.pid, motif = 'comblement'
          FROM voisin WHERE voisin.fid = f.fid;
        GET DIAGNOSTICS n_pose = ROW_COUNT;
        EXIT WHEN n_pose = 0 OR tour > 20;
    END LOOP;

    -- (f) Recomposer, puis rendre à chaque atome ce que porte son polygone.
    --     Le motif rendu est le plus NOTABLE des faces qui composent l'atome,
    --     pas le premier venu : un polygone dont une seule face a été comblée
    --     doit le dire. L'ordre va du plus arbitraire au plus sûr.
    RETURN QUERY
    WITH net AS (
        SELECT f.pid,
               ST_Multi(ST_CollectionExtract(
                   ST_UnaryUnion(ST_Collect(f.geom)), 3)) AS g,
               CASE WHEN bool_or(f.motif = 'comblement')   THEN 'comblement'
                    WHEN bool_or(f.motif = 'succession')   THEN 'succession'
                    WHEN bool_or(f.motif = 'departage')    THEN 'departage'
                    WHEN bool_or(f.motif = 'source_datee') THEN 'source_datee'
                    ELSE 'unique' END AS motif
        FROM   t84_face f
        WHERE  f.pid IS NOT NULL
        GROUP  BY f.pid
    )
    SELECT s.atom_id, n.g, s.source, n.motif, s.dedans
    FROM   t84_src s
    JOIN   t84_prop p ON p.empreinte = md5(ST_AsBinary(s.geom))
    JOIN   net n ON n.pid = p.pid
    WHERE  s.dedans;
END $$;

COMMENT ON FUNCTION partition_un_dep(date, text) IS
    'Le treillis d''UN département, anneau de contexte compris. Passer par carte_partition_atome() plutôt que l''appeler directement.';


-- Le dispatcheur. Un département, ou la France département par département —
-- jamais la France d'un seul tenant, pour la raison exposée plus haut.
--
-- `RAISE NOTICE` à chaque département : une passe nationale dure des minutes,
-- et une fonction muette qui dure des minutes est indiscernable d'une fonction
-- bloquée. C'est précisément ce qui s'est passé au premier essai.
CREATE FUNCTION carte_partition_atome(p_date date, p_dep text DEFAULT NULL)
RETURNS TABLE (atom_id text, geom geometry(MultiPolygon, 2154),
               source text, motif text, dedans boolean)
LANGUAGE plpgsql VOLATILE
-- 30 NOVEMBRE 2026 — LES PLANS GÉNÉRIQUES. PL/pgSQL garde le plan de chaque
-- requête de la fonction ; au sixième appel dans une même session, il peut
-- passer à un plan GÉNÉRIQUE, établi sans connaître la date ni le
-- département. Mesuré sur 76 en 1973 : 4,6 s aux cinq premiers appels, 38 s à
-- partir du sixième. Or l'export appelle la partition des centaines de fois
-- par session : il tournait presque tout entier sur les plans lents. Le
-- réglage vaut pour la durée de l'appel, fonctions appelées comprises.
SET plan_cache_mode = force_custom_plan
AS $$
#variable_conflict use_column
DECLARE
    d      text;
    n_dep  int := 0;
    i      int := 0;
BEGIN
    IF p_dep IS NOT NULL THEN
        RETURN QUERY SELECT * FROM partition_un_dep(p_date, p_dep);
        RETURN;
    END IF;

    SELECT count(DISTINCT u.dep) INTO n_dep
    FROM   membership m
    JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
    WHERE  m.periode @> p_date;

    FOR d IN
        SELECT DISTINCT u.dep
        FROM   membership m
        JOIN   unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
        WHERE  m.periode @> p_date
        ORDER  BY 1
    LOOP
        i := i + 1;
        RAISE NOTICE 'carte_partition_atome %/% : département %', i, n_dep, d;
        RETURN QUERY SELECT * FROM partition_un_dep(p_date, d);
    END LOOP;
END $$;

COMMENT ON FUNCTION carte_partition_atome(date, text) IS
    'La trame communale nettoyée à une date : une face, un propriétaire. Un département, ou la France département par département. Ex : SELECT * FROM carte_partition_atome(''1870-12-01'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 6. La carte dissoute. Les limites cantonales sortent des mêmes arêtes que
--      les limites communales : elles coïncident sans qu'on l'ait demandé.
--
--      `n_repris`, `n_repli` et `n_partagees` restent exportés : une unité qui
--      doit sa forme à une reprise, ou qui contient une ville partagée, doit
--      pouvoir le dire à la légende. *Une carte propre qui ne dit pas où elle
--      a tranché est une carte qui ment par omission.*
-- ---------------------------------------------------------------------------
CREATE FUNCTION carte_partition(p_date date, p_niveau text DEFAULT 'canton',
                                p_dep text DEFAULT NULL)
RETURNS TABLE (unit_id text, niveau text, dep text, nom text,
               n_atomes bigint, n_anr bigint, n_repris bigint, n_repli bigint,
               n_partagees bigint,
               geom geometry(MultiPolygon, 2154))
-- VOLATILE par contagion : elle appelle `carte_partition_atome`, qui crée des
-- tables temporaires. Une fonction n'est pas plus stable que ce qu'elle appelle.
LANGUAGE sql VOLATILE AS $$
    WITH pris AS (
        SELECT m.unit_id, m.niveau, c.atom_id, c.geom, c.source, a.fraction
        FROM   carte_partition_atome(p_date, p_dep) c
        JOIN   membership m ON m.atom_id = c.atom_id AND m.periode @> p_date
        JOIN   atom a ON a.atom_id = c.atom_id
        WHERE  m.niveau = p_niveau
    )
    SELECT u.unit_id, u.niveau, u.dep,
           coalesce(uv.nom, u.nom),
           count(*),
           count(*) FILTER (WHERE p.source = 'anr'),
           count(*) FILTER (WHERE p.source = 'reprise'),
           count(*) FILTER (WHERE p.source = 'repli'),
           count(*) FILTER (WHERE p.fraction),
           ST_Multi(ST_CollectionExtract(
               ST_UnaryUnion(ST_Collect(p.geom)), 3))
    FROM   pris p
    JOIN   unit u ON u.unit_id = p.unit_id AND u.niveau = p.niveau
    LEFT   JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> p_date
    GROUP  BY u.unit_id, u.niveau, u.dep, coalesce(uv.nom, u.nom);
$$;

COMMENT ON FUNCTION carte_partition(date, text, text) IS
    'La carte dissoute, sans trou ni superposition hors fractions. Ex : SELECT unit_id, nom, geom FROM carte_partition(''1885-06-01'', ''canton'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 7. La recette. Elle mesure LE COMPOSITE — c'est tout l'objet du fichier.
--
--      Le recouvrement se mesure entre atomes NON-FRACTION : les fractions
--      partagent le polygone de leur mère par construction et se recouvrent
--      exactement, ce qui est déclaré, pas subi.
-- ---------------------------------------------------------------------------
-- LA DATE PAR DÉFAUT EST LE 1ᵉʳ DÉCEMBRE, ET CE N'EST PAS UN DÉTAIL.
-- `cartes/export_web.py` observe l'année au 1ᵉʳ décembre (`MOIS_JOUR`), et
-- `sql/bancs/banc_84.py` en hérite. Cette recette a d'abord porté `1870-01-01` : ses
-- chiffres attendus, tirés du banc, décrivaient donc une carte observée onze
-- mois plus tard que celle qu'elle mesurait. Sur l'Aveyron l'écart s'est vu —
-- 19 reprises contre 18, 3 replis résiduels contre 1 — et rien dans la sortie
-- ne disait que les deux colonnes ne parlaient pas de la même date.
-- *Une colonne « attendu » qui ne partage pas la convention de ce qu'elle
-- compare est pire qu'une colonne vide : elle a l'air de valider.*
-- ET LA RECETTE PASSE PAR UNE TABLE, PAS PAR UNE CTE. Le premier jet lisait
-- `WITH c AS MATERIALIZED (SELECT * FROM carte_partition_atome(…))` puis
-- joignait `c` à `c` par `ST_Intersects`. Sur un département, imperceptible ;
-- sur la France, la fonction a fini ses 90 départements — les NOTICE le
-- disaient — puis n'a plus rendu la main.
--
-- **C'est exactement le piège que `82_anr_geom.sql` documente en toutes lettres
-- au § 7**, sous le titre « deux pièges de coût, payés en direct » : une CTE
-- matérialisée n'a pas d'index, et `ST_Intersects` a beau porter son `&&` en
-- lui, il n'a plus rien à consulter — PostgreSQL part sur 38 000 × 38 000
-- paires en boucle imbriquée. Je l'ai réécrit six mois après l'avoir lu.
--
-- *Un piège consigné dans le dépôt n'est pas un piège évité : il faut encore
-- que la relecture se fasse à l'endroit où il reparaît.*
--
-- D'où la table temporaire indexée ci-dessous, et le `ST_Intersection` calculé
-- une seule fois par paire — l'autre moitié du même § 7 de `82`.
-- `SET search_path` porté par la fonction elle-même, ajouté le 22 septembre
-- 2026 : appelée par `psql -c "SELECT * FROM histgis.check_...()"`, elle
-- s'exécutait avec le search_path de la SESSION, et ses appels non qualifiés
-- ne résolvaient que sur `histgis`, où le chemin avait été posé à la main
-- une fois, hors de tout script. Sur `histgis_essai` : « function ... does
-- not exist ». Une recette ne doit pas dépendre du réglage de qui la lance.
CREATE FUNCTION check_partition(p_date date DEFAULT '1870-12-01',
                                p_dep text DEFAULT NULL)
RETURNS TABLE (controle text, valeur numeric, attendu text)
LANGUAGE plpgsql VOLATILE
SET search_path = histgis, public
AS $$
#variable_conflict use_column
BEGIN
    -- `DISTINCT ON` : un atome rattaché à des unités de deux départements
    -- (voir `35_atomes_hors_departement.sql`) serait rendu par les deux passes
    -- de la boucle, et se recouvrirait lui-même de toute sa surface. Le
    -- recouvrement afficherait alors un chiffre énorme et parfaitement faux.
    DROP TABLE IF EXISTS t84_chk;
    CREATE TEMP TABLE t84_chk ON COMMIT DROP AS
    SELECT DISTINCT ON (c.atom_id)
           c.atom_id, c.geom, c.source, a.fraction,
           (SELECT min(u.dep)
              FROM membership m
              JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
             WHERE m.atom_id = c.atom_id AND m.periode @> p_date) AS dep
    FROM   carte_partition_atome(p_date, p_dep) c
    JOIN   atom a ON a.atom_id = c.atom_id
    ORDER  BY c.atom_id, c.source;

    CREATE INDEX ON t84_chk USING gist (geom);
    CREATE INDEX ON t84_chk (atom_id);
    ANALYZE t84_chk;

    RETURN QUERY
    -- ATTENDUS REMESURÉS LE 5 SEPTEMBRE 2026, passe nationale, règle mosaïque.
    -- Les valeurs par département datent d'avant et sont signalées comme
    -- telles : elles n'ont pas été rejouées une à une.
    SELECT 'atomes dessinés', count(*)::numeric,
           'France 38 142 au 5 sept. 2026 (38 129 avant la mosaïque) ; av. mosaïque 01 : 458 · 12 : 306 · 78 : 692. Depuis le 17 nov. 2026 (§ 4 ter), moins les filles rendues : 01 : 451 au 1870-12-01'
    FROM   t84_chk
    UNION ALL
    SELECT 'dont repris par différence', count(*)::numeric,
           'France 447 au 5 sept. 2026, contre 433 avant la mosaïque ; av. mosaïque 01 : 7 · 12 : 19 · 78 : 7. Depuis le 17 nov. 2026, les rétablies seules : 01 : 0'
    FROM   t84_chk WHERE source = 'reprise'
    UNION ALL
    SELECT 'dont repli GEOFLA résiduel', count(*)::numeric,
           'France 83 au 5 sept. 2026, contre 84 avant la mosaïque. Les nommer : § 8'
    FROM   t84_chk WHERE source = 'repli'
    UNION ALL
    -- § 4 ter. Vivants en base, non dessinés : leur sol est à la mère.
    SELECT 'filles rendues à la mère (non dessinées)', count(*)::numeric,
           'France 379 au 1870-12-01, 140 au 1900-12-01, 23 au 1930-12-01 (17 nov. 2026) ; 0 si histgis.sol_avant_naissance = ''fille'''
    FROM   partition_a_naitre(p_date, p_dep) n
    WHERE  p_dep IS NULL
       OR  EXISTS (SELECT 1 FROM membership m
                   JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
                   WHERE m.atom_id = n.atom_id AND m.periode @> p_date AND u.dep = p_dep)
    UNION ALL
    SELECT 'filles rendues mais dessinées (attendu 0)', count(*)::numeric, '0'
    FROM   t84_chk c JOIN partition_a_naitre(p_date, p_dep) n ON n.atom_id = c.atom_id
    UNION ALL
    SELECT 'recouvrement hors fraction, km²',
           round((coalesce(sum(s.aire) FILTER (WHERE s.meme_dep), 0)
                  / 1e6)::numeric, 3),
           '0,000 — c''est le contrôle du fichier'
    FROM  (SELECT ST_Area(ST_Intersection(a.geom, b.geom)) AS aire,
                  (a.dep IS NOT DISTINCT FROM b.dep) AS meme_dep
             FROM t84_chk a
             JOIN t84_chk b ON a.atom_id < b.atom_id
                           AND a.geom && b.geom
                           AND ST_Intersects(a.geom, b.geom)
            WHERE NOT a.fraction AND NOT b.fraction) s
    UNION ALL
    -- LA COUTURE ENTRE DÉPARTEMENTS EST UNE LIGNE À PART, ET IL FAUT LA LIRE.
    -- Le treillis est construit département par département : deux communes
    -- séparées par une limite départementale sont donc arbitrées DEUX FOIS,
    -- une fois dans chaque cadre. Les frontières nouées sont les mêmes, mais
    -- rien ne garantit qu'une lisière disputée tombe du même côté dans les
    -- deux passes, parce que les tiers présents dans le cadre diffèrent.
    -- Attendu : nul ou négligeable. Un chiffre qui monte dirait que
    -- l'assemblage national demande une passe de raccord, et il vaut mieux le
    -- voir sur sa propre ligne que noyé dans le total.
    SELECT 'dont couture entre départements, km²',
           round((coalesce(sum(s.aire) FILTER (WHERE NOT s.meme_dep), 0)
                  / 1e6)::numeric, 3),
           '0,000 depuis le 23 oct. 2026 (anneau GEOFLA + ANR à la date) ; 0,019 du 3 sept. au 23 oct., Arconsat / Saint-Romain-d''Urfé. Sans objet sur un seul département'
    FROM  (SELECT ST_Area(ST_Intersection(a.geom, b.geom)) AS aire,
                  (a.dep IS NOT DISTINCT FROM b.dep) AS meme_dep
             FROM t84_chk a
             JOIN t84_chk b ON a.atom_id < b.atom_id
                           AND a.geom && b.geom
                           AND ST_Intersects(a.geom, b.geom)
            WHERE NOT a.fraction AND NOT b.fraction) s
    UNION ALL
    SELECT 'somme des aires hors fraction, km²',
           round((sum(ST_Area(geom)) / 1e6)::numeric, 0),
           'à comparer à l''emprise de snapshot_geom_anr à la même date'
    FROM   t84_chk WHERE NOT fraction
    UNION ALL
    SELECT 'géométries invalides', count(*)::numeric, '0'
    FROM   t84_chk WHERE NOT ST_IsValid(geom);
END $$;

COMMENT ON FUNCTION check_partition(date, text) IS
    'Recettes de 84_carte_partition.sql. Ex : SELECT * FROM check_partition(''1870-01-01'', ''01'');';

-- Une procédure, et pas une fonction : `check_partition` est en lecture seule
-- par construction, donc c'est ici — et seulement ici — que la mesure se pose
-- dans `p84_trace`. Un même couple (date, département) peut être journalisé
-- plusieurs fois : la table garde l'historique, elle ne le remplace pas.
CREATE PROCEDURE partition_journalise(p_date date DEFAULT '1870-01-01',
                                      p_dep text DEFAULT NULL)
LANGUAGE sql
SET search_path = histgis, public      -- même motif que check_partition
AS $$
    INSERT INTO p84_trace (p_date, dep, quoi, n, km2, note)
    SELECT p_date, p_dep, c.controle,
           CASE WHEN c.controle LIKE '%km²' THEN NULL ELSE c.valeur::bigint END,
           CASE WHEN c.controle LIKE '%km²' THEN c.valeur END,
           c.attendu
    FROM   check_partition(p_date, p_dep) c;
$$;

COMMENT ON PROCEDURE partition_journalise(date, text) IS
    'Pose les recettes de 84 dans p84_trace. Ex : CALL partition_journalise(''1870-01-01'', ''01'');';

-- ---------------------------------------------------------------------------
-- § 8. Ce qui reste ouvert, et qu'il ne faut pas croire réglé.
--
--   1. LES FRACTIONS. 333 atomes-fraction et les villes partagées gardent le
--      polygone de la commune entière. Le § 6 les compte dans `n_partagees` ;
--      la page les hachure. Rien ici ne prétend les découper.
--      DEPUIS LE 3 OCTOBRE 2026, `99_partition_coupes.sql` les découpe par
--      les lignes de `98`, en REMPLAÇANT `carte_partition_atome` et
--      `carte_partition` de ce fichier. Rejouer `84` seul défait ce
--      branchement sans erreur : rejouer `99` juste après.
--
--   2. LE REPLI RÉSIDUEL. Les atomes qu'ANR ne pourvoit à AUCUNE date — les
--      six doublons nommés au § 8 de `82` en tête — n'ont pas de reprise
--      possible et gardent leur polygone de 2011. Ils sont peu nombreux et
--      identifiés : `check_partition` les compte, et ils méritent d'être
--      nommés un par un plutôt que corrigés en bloc. Pour les nommer :
--
--        SELECT c.atom_id, a.insee_geofla, coalesce(n.nom, g.nom_comm) AS nom
--        FROM   carte_partition_atome('1870-12-01', '12') c
--        JOIN   atom a ON a.atom_id = c.atom_id
--        LEFT   JOIN noms_geofla n ON n.insee = a.insee_geofla
--        LEFT   JOIN geofla_commune g ON g.insee_com = a.insee_geofla
--        WHERE  c.source = 'repli';
--
--   2 bis. LE COÛT. Le treillis se paie par département, jamais en bloc : voir
--      l'en-tête de `partition_un_dep`. Un appel national boucle sur les
--      départements et annonce chacun par un NOTICE ; c'est long, mais ça
--      finit. Pour suivre un chantier, préférer département par département —
--      `check_partition` accepte un `dep` en second argument.
--
--   3. LE COMBLEMENT EST UN ARBITRAGE, pas une mesure. 33 km² sur 23
--      départements à 1870, en 1 988 faces — 1,7 ha en moyenne, donc des
--      lisières et non du territoire. Mais si une exécution future voit ce
--      chiffre grossir, c'est le signe que le cadre est trop étroit (§ 3) ou
--      qu'une source manque, pas que la carte s'améliore.
--
--   4. CE FICHIER NE VALIDE PAS LE REPORT ARRIÈRE DE `11`. Il rend dessinable
--      ce que la base affirme ; il ne dit pas si elle a raison de faire vivre
--      Villieu en 1870. Cette question-là est celle de
--      `83_anr_ecart_couverture.sql`, et elle reste à jouer.
--
--   5. `export_web.py` NE LIT PAS ENCORE `84`. Tant qu'il tire
--      `coalesce(ga.geom, ag.geom)`, la carte web garde ses coutures. Le
--      branchement est une étape à part, pour que la trame nettoyée puisse
--      être comparée à l'ancienne avant de la remplacer.
--
--   6. LA REPRISE N'EST PAS DÉCOUPABLE PAR DÉPARTEMENT, et le fichier l'a
--      affirmé pendant trois jours — voir l'en-tête de `partition_un_dep`.
--      Le treillis l'est, l'arbitrage entre prétendants ne l'est pas. Tant que
--      le bloc `mere` de `partition_reprise` ignore `p_dep`, la carte voit
--      moins de filles muettes que la France entière (1 contre 13 à 1870), et
--      une fratrie à cheval sur deux départements peut recevoir deux fois le
--      même morceau. À mesurer sur la ligne « couture entre départements »
--      AVANT de toucher à quoi que ce soit : c'est peut-être nul.
--
--   7. UNE FRATRIE CONTIGUË N'ÉTAIT PAS DÉPLIÉE — **CORRIGÉ LE 5 SEPTEMBRE
--      2026**, la règle en vigueur étant désormais celle du § 4 bis. Ce qui
--      suit décrit le défaut tel qu'il a été trouvé, et reste la seule raison
--      pour laquelle `partition_reprise_morceau` existe encore.
--      L'angle mort de la règle d'alors : `ST_Dump` ne sépare que les composantes DÉCONNECTÉES : deux
--      filles voisines nées du même millésime — La Guérinière et L'Épine sur
--      Noirmoutier, les six de Tournon-d'Agenais — se disputent un seul
--      morceau, `DISTINCT ON (mid)` le donne à une seule, et **la sœur servie
--      est dessinée trop grande** (L'Épine reçoit 16,4 km² pour un repli de
--      8,7 ; Bourlens 73,5 pour 15,6). Mesuré le 5 septembre : 13 muettes,
--      ~158 km². Aucune recette ne l'attrapait, LA SOMME ÉTANT CONSERVÉE.
--      Partager un morceau connexe au prorata serait un SEUIL dans un
--      algorithme qui revendique de n'en avoir aucun : à décider en le disant,
--      jamais en silence. Le § 7 g de `sql/diag/diag_sans_geometrie.sql` porte la
--      mesure et la liste nominative.
--
--      MESURÉ DE BOUT EN BOUT LE MÊME JOUR, SUR LA CARTE ET NON SUR LA RÈGLE
--      (`sql/diag/diag_fratrie_carte2.sql`) : des six filles de Tournon-d'Agenais,
--      **une seule est dessinée**. Bourlens garde 73,518 km² pour un repli de
--      15,578 ; Anthé, Cazideroque, Thézac, Masquières et Courbiac ne gagnent
--      aucune face et SORTENT DU RÉSULTAT — elles rejoignent les 318 du § 8 de
--      `diag_partition.sql`. Idem pour L'Étang-Bertrand face à Rocheville.
--      66,74 km², six communes, et 94,956 − 73,518 = 21,438 chez la mère : la
--      somme est conservée au km² près. *Un défaut qui conserve la somme ne se
--      trouve pas en pesant ; il faut compter les objets, pas mesurer le tas.*
--
--      ET LE CORRECTIF EST DÉCIDABLE, ce qui n'était pas acquis. La somme des
--      replis des sœurs reproduit le morceau à moins d'un pour cent — 73,793
--      contre 73,518, 18,942 contre 19,080. **La mosaïque des replis pave le
--      territoire à partager.** Donner chaque face à la sœur dont le repli la
--      recouvre n'invente donc aucune ligne : c'est la règle déjà écrite plus
--      haut — « le repli redevient ce qu'il sait faire, un indice de position,
--      jamais une mesure de surface » — appliquée à la FACE au lieu du MORCEAU.
--      Ce n'en est pas moins un changement de règle : il se décide en le
--      disant, et s'éprouve à `sql/bancs/banc_84.py` avant la base.
--
--      Les mesures : `diag_reprise_nulle.sql` donne la distribution — 4
--      reprises sous 1 m², 540 au-dessus de 1 km², RIEN entre les deux, six
--      ordres de grandeur vides ; `diag_fratrie_carte.sql` et son second
--      volet donnent la sortie, fratrie par fratrie.
-- ---------------------------------------------------------------------------

\echo ''
\echo '84_carte_partition.sql posé. Rien n''a été modifié : atom_geom,'
\echo 'atom_geom_anr et membership sont intacts. Éprouver dans cet ordre —'
\echo ''
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'', ''01'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'', ''78'');"'
\echo '  psql -d histgis -c "SELECT * FROM histgis.check_partition(''1870-12-01'');"'
\echo ''
\echo 'La ligne « recouvrement hors fraction » doit valoir 0,000.'
\echo ''
\echo 'La passe nationale boucle sur les départements et annonce chacun par un'
\echo 'NOTICE. Elle dure des minutes ; si elle se taisait, ce serait un blocage.'
\echo ''
\echo 'Comparer ensuite à ce que la carte dessine aujourd''hui :'
\echo '  SELECT unit_id, nom, n_repli FROM histgis.snapshot_geom_anr(''1870-01-01'');'
\echo '  SELECT unit_id, nom, n_repris, n_repli FROM histgis.carte_partition(''1870-01-01'', ''canton'', ''01'');'
\echo ''
