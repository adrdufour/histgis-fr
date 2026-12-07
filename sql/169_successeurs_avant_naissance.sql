-- ============================================================================
-- histgis — 169_successeurs_avant_naissance.sql : la commune qui a absorbé des
--           communes sans atome les représente avant sa « naissance » ANR
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/169_successeurs_avant_naissance.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/169_successeurs_avant_naissance.sql
--   psql -d histgis -1 -v defaire=1 -f sql/169_successeurs_avant_naissance.sql
--
-- Signalé par Adrien le 6 décembre 2026 (Onet-le-Château, Salles-Curan, 12).
--
-- `107` pose chaque atome de max(début, naissance) à 1870, la naissance étant
-- le premier polygone ANR de son `id_com`. Quand ANR change d'`id_com` à une
-- réunion — Druelle naît en 1837 de la réunion d'Ampiac, d'Is-Bonnecombe et de
-- leurs voisines —, la « naissance » est une réunion, et les communes réunies
-- n'ont pas d'atome chez nous (la trame est celle de 1870). Leur sol n'était
-- réclamé par personne avant la réunion : le comblement de `84` le donnait au
-- voisin de plus long bord (Druelle à Onet-le-Château, 35,6 km²), et depuis la
-- succession de `84` (§ d bis, même jour) il n'a de successeur que si celui-ci
-- est vivant.
--
-- La règle : un atome de la liste ci-dessous reçoit, de 1815 à sa naissance,
-- son canton de naissance, et les circonscriptions d'un autre atome de ce
-- canton qui couvre la période d'un tenant (le plus petit atom_id). C'est
-- l'hypothèse de `107` (le canton de 1870, ici celui de la naissance) appliquée
-- au territoire des communes qu'il a absorbées, et que la carte dessine sous
-- son nom (succession).
--
-- LA LISTE est celle que mesure `sql/diag/diag_succession.sql` (classe
-- `successeur_pas_ne`, plus de 1 km², 1815 et 1850, toute la France le
-- 6 décembre 2026), moins les cas connus et voulus : Savoie, Haute-Savoie et
-- comté de Nice avant 1860, Montbéliard avant 1820, est lyonnais avant 1852
-- (isérois), Flipou (signalé à ANR). Chaque ligne a été regardée dans ANR
-- (`id_com` et `Poly_ID` des polygones d'avant la naissance). Les fractions
-- dont le successeur est la commune entière (Arles, Avignon…) en sont aussi
-- exclues : le comblement les rend déjà à leur commune.
--
-- NE SONT PAS DES RÉUNIONS, et restent hors de la liste : La Couvertoirade
-- (1834), Castelnau-Pégayrols (1834), Saint-Salvadou (1842). La variante ANR
-- écartée de leur mère (Sauclières 0A, Montjaux 0B, Vabre-Tizac 0A) les
-- contient : ce sont des filles, leur sol reste à la mère avant leur création
-- (règle du 16 novembre), ce que `84` fait désormais par `170`.
--
-- Réversible : `p169_trace`. Rejouable. Après `168`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p169_trace (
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
DELETE FROM membership m USING p169_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p169_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p169_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t169_liste;
CREATE TEMP TABLE t169_liste (atom_id text PRIMARY KEY, nom text, absorbees text);
INSERT INTO t169_liste VALUES
('679',   'Druelle',    'Ampiac, Is-Bonnecombe et leurs voisines, réunies en 1837 (aucune n''a d''atome)'),
('10001', 'Combrimont', 'Bonnipaire, qui prend le nom de Combrimont en 1848')
;

-- la naissance : premier rattachement cantonal ; le canton de naissance
DROP TABLE IF EXISTS t169_ne;
CREATE TEMP TABLE t169_ne AS
SELECT l.atom_id, l.nom, m.valid_from AS ne_le, m.unit_id AS canton
FROM   t169_liste l
JOIN   LATERAL (SELECT * FROM membership m
                WHERE m.atom_id = l.atom_id AND m.niveau = 'canton'
                ORDER BY m.valid_from LIMIT 1) m ON true;

-- le témoin : un autre atome du canton, rattaché d'un tenant de 1815 à la
-- naissance, au canton comme à la circonscription
DROP TABLE IF EXISTS t169_temoin;
CREATE TEMP TABLE t169_temoin AS
SELECT n.*, (SELECT k.atom_id FROM membership k
             WHERE  k.niveau = 'canton' AND k.unit_id = n.canton
               AND  k.periode @> daterange('1815-01-01', n.ne_le) AND k.atom_id <> n.atom_id
               AND  (SELECT range_agg(c.periode) * datemultirange(daterange('1815-01-01', n.ne_le))
                     FROM membership c WHERE c.atom_id = k.atom_id AND c.niveau = 'circo')
                    = datemultirange(daterange('1815-01-01', n.ne_le))
             ORDER  BY k.atom_id LIMIT 1) AS temoin
FROM   t169_ne n;

DROP TABLE IF EXISTS t169_voulu;
CREATE TEMP TABLE t169_voulu AS
SELECT t.atom_id, t.canton AS unit_id, 'canton'::text AS niveau,
       DATE '1815-01-01' AS du, t.ne_le AS au,
       t.nom || ', canton de naissance avant ' || extract(year FROM t.ne_le) AS motif
FROM   t169_temoin t
UNION ALL
SELECT t.atom_id, c.unit_id, 'circo', greatest(c.valid_from, DATE '1815-01-01'),
       least(c.valid_to, t.ne_le),
       t.nom || ', circonscription comme ' || t.temoin
FROM   t169_temoin t
JOIN   membership c ON c.atom_id = t.temoin AND c.niveau = 'circo'
                   AND c.periode && daterange('1815-01-01', t.ne_le);

DROP TABLE IF EXISTS t169_pose;
CREATE TEMP TABLE t169_pose AS
SELECT v.atom_id, v.unit_id, v.niveau, v.motif, r AS periode
FROM   t169_voulu v,
       unnest(datemultirange(daterange(v.du, v.au))
              - coalesce((SELECT range_agg(m.periode) FROM membership m
                           WHERE m.atom_id = v.atom_id AND m.niveau = v.niveau),
                         '{}'::datemultirange)) r;

DO $$
DECLARE n int; ex text;
BEGIN
    SELECT count(*), min(atom_id) INTO n, ex FROM t169_temoin WHERE temoin IS NULL;
    IF n > 0 THEN RAISE EXCEPTION 'SANS TÉMOIN DANS SON CANTON : % (p. ex. %)', n, ex; END IF;
    SELECT count(*), min(atom_id) INTO n, ex FROM t169_liste l
     WHERE NOT EXISTS (SELECT 1 FROM t169_ne n WHERE n.atom_id = l.atom_id);
    IF n > 0 THEN RAISE EXCEPTION 'SANS CANTON : % (p. ex. %)', n, ex; END IF;
    IF NOT EXISTS (SELECT 1 FROM p169_trace) THEN
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t169_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t169_pose p WHERE p.atom_id = v.atom_id AND p.unit_id = v.unit_id
                            AND p.periode = daterange(v.du, v.au));
        IF n > 0 THEN RAISE EXCEPTION 'TROU DÉJÀ EN PARTIE COMBLÉ : % (p. ex. %)', n, ex; END IF;
    END IF;
END $$;

\echo '=== Ce qui sera posé'
SELECT atom_id, niveau, unit_id, lower(periode) AS du, upper(periode) AS au, motif
FROM   t169_pose WHERE NOT isempty(periode) ORDER BY 1, 2, 4;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, lower(periode), upper(periode) FROM t169_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p169_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
\echo '=== Trace'
SELECT quoi, count(*) FROM p169_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : canton et circonscription en 1816 (attendu : lignes pleines)'
SELECT l.atom_id, l.nom,
       (SELECT unit_id FROM membership WHERE atom_id = l.atom_id AND niveau = 'canton' AND periode @> DATE '1816-01-01') AS canton,
       (SELECT unit_id FROM membership WHERE atom_id = l.atom_id AND niveau = 'circo'  AND periode @> DATE '1816-01-01') AS circo
FROM   t169_liste l ORDER BY 1;

\endif
