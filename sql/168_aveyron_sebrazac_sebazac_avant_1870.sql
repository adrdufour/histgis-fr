-- ============================================================================
-- histgis — 168_aveyron_sebrazac_sebazac_avant_1870.sql : deux communes de
--           l'Aveyron que la carte laissait en blanc avant 1870
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/168_aveyron_sebrazac_sebazac_avant_1870.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/168_aveyron_sebrazac_sebazac_avant_1870.sql
--   psql -d histgis -1 -v defaire=1 -f sql/168_aveyron_sebrazac_sebazac_avant_1870.sql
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

-- Sébazac : ce que porte Concourès (35792) avant la réunion de 1820.
INSERT INTO t168_voulu
SELECT '10075', m.unit_id, m.niveau, m.valid_from, least(m.valid_to, DATE '1820-01-01'),
       'Sébazac, comme Concourès avant la réunion de 1820'
FROM   membership m
WHERE  m.atom_id = '35792' AND m.valid_from < DATE '1820-01-01';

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
        -- 1852, 1869) ; Sébazac : 1 canton + 1 circonscription.
        IF (SELECT count(*) FROM t168_voulu) <> 9 THEN
            RAISE EXCEPTION 'ATTENDU : 9 lignes voulues, trouvé %', (SELECT count(*) FROM t168_voulu);
        END IF;
        -- les circonscriptions de Sébrazac doivent se suivre sans trou ni chevauchement
        IF (SELECT range_agg(daterange(du, au)) FROM t168_voulu
             WHERE atom_id = '35797' AND niveau = 'circo')
           <> datemultirange(daterange('1815-01-01', '1870-01-01'))
           OR (SELECT sum(au - du) FROM t168_voulu WHERE atom_id = '35797' AND niveau = 'circo')
           <> DATE '1870-01-01' - DATE '1815-01-01' THEN
            RAISE EXCEPTION 'SÉBRAZAC : les circonscriptions ne couvrent pas 1815-1870 d''un tenant';
        END IF;
        SELECT count(*), min(v.atom_id) INTO n, ex FROM t168_voulu v
         WHERE NOT EXISTS (SELECT 1 FROM t168_pose p WHERE p.atom_id = v.atom_id AND p.unit_id = v.unit_id
                            AND p.periode = daterange(v.du, v.au));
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
