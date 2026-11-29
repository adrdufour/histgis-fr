-- ============================================================================
-- histgis — 163_circo_fractions_par_recoupement.sql : fractions de ville
--           postérieures à 1958 sans circonscription, rattachées par
--           recoupement géométrique avec la coupe de 1958
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/163_circo_fractions_par_recoupement.sql                    -- à blanc (~4 min)
--   psql -d histgis -1 -v appliquer=1 -f sql/163_circo_fractions_par_recoupement.sql
--   psql -d histgis -1 -v defaire=1 -f sql/163_circo_fractions_par_recoupement.sql
--
-- LE CONSTAT. Après `159`-`162`, il reste des fractions de ville créées par
-- les cantons de 1973, 1982 ou 1985 dans des communes partagées en 1958 entre
-- plusieurs circonscriptions (Nantes, Toulouse, Montpellier, Saint-Étienne...).
-- La règle de `113` (la circonscription de 1958 jusqu'en 1986) demande de
-- savoir dans quelle partie de la coupe de 1958 tombe chaque fraction.
--
-- LA RÈGLE. `carte_coupe_ville(insee, date)` (`98`) découpe la commune au
-- tirage d'après les lignes de `coupe_ville`. Pour chaque période sans
-- circonscription d'une fraction, on découpe la ville à la date du début de
-- la période (le morceau de la fraction) et au 1965-01-01 (les morceaux de
-- 1958, chacun avec sa circonscription au 1965-01-01) ; la fraction reçoit la
-- circonscription qui couvre AU MOINS 90 % de sa surface. En dessous, ou si
-- la ville n'a pas de coupe à l'une des deux dates (Nice, Strasbourg,
-- Limoges, Le Mans, Clermont-Ferrand, Reims, Charleville, Toulon, Chalon,
-- Bordeaux en 1982...), rien n'est posé : la coupe manquante est à tracer
-- (skill `decoupe-ville`).
--
-- Réversible : `p163_trace`. Rejouable. Après `162`.
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p163_trace (
    quoi text NOT NULL, cle text NOT NULL,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
DELETE FROM membership m USING p163_trace t
 WHERE t.quoi = 'membership' AND t.cle = m.membership_id::text;
TRUNCATE p163_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p163_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t163_trou;
CREATE TEMP TABLE t163_trou AS
SELECT m.atom_id, a.insee_geofla insee, r AS periode
FROM membership m JOIN atom a USING(atom_id) JOIN unit u ON u.unit_id=m.unit_id,
 unnest(datemultirange(m.periode) * datemultirange(daterange('1958-01-01','1986-11-24'))
   - coalesce((SELECT range_agg(c.periode) FROM membership c WHERE c.atom_id=m.atom_id AND c.niveau='circo'),'{}'::datemultirange)) r
WHERE m.niveau='canton' AND a.fraction AND a.insee_geofla NOT IN ('13055') AND a.insee_geofla NOT LIKE '75%';
DROP TABLE IF EXISTS t163_res;
CREATE TEMP TABLE t163_res (atom_id text, insee text, periode daterange, circo text, part numeric, detail text);
DO $$
DECLARE t record; best record;
BEGIN
  FOR t IN SELECT * FROM t163_trou LOOP
    BEGIN
    WITH now_p AS (SELECT geom FROM carte_coupe_ville(t.insee, lower(t.periode)) WHERE atom_id = t.atom_id),
         p58 AS (SELECT c.atom_id, c.geom, k.unit_id circo FROM carte_coupe_ville(t.insee, DATE '1965-01-01') c
                 JOIN membership k ON k.atom_id=c.atom_id AND k.niveau='circo' AND k.periode @> DATE '1965-01-01'),
         sh AS (SELECT p58.circo, (sum(ST_Area(ST_Intersection(n.geom, p58.geom))) / max(ST_Area(n.geom)))::numeric part
                FROM now_p n, p58 WHERE ST_Intersects(n.geom, p58.geom) GROUP BY 1)
    SELECT circo, part, (SELECT string_agg(circo||':'||round(part::numeric,2), ' ') FROM sh) d INTO best FROM sh ORDER BY part DESC LIMIT 1;
    INSERT INTO t163_res VALUES (t.atom_id, t.insee, t.periode, best.circo, best.part, best.d);
    EXCEPTION WHEN others THEN INSERT INTO t163_res VALUES (t.atom_id, t.insee, t.periode, NULL, NULL, SQLERRM);
    END;
  END LOOP;
END $$;

\echo '=== Recoupements (part de la circonscription majoritaire)'
SELECT insee, atom_id, lower(periode) AS du, upper(periode) AS au, circo, round(part, 3) AS part,
       CASE WHEN part >= 0.9 THEN 'pose' ELSE 'laissé' END AS geste
FROM   t163_res ORDER BY insee, atom_id, du;

DROP TABLE IF EXISTS t163_pose;
CREATE TEMP TABLE t163_pose AS
SELECT r.atom_id, r.circo, x AS periode
FROM   t163_res r
JOIN   (SELECT unit_id, range_agg(periode) AS v FROM unit_version GROUP BY 1) v ON v.unit_id = r.circo,
       unnest(datemultirange(r.periode) * v.v) x
WHERE  r.part >= 0.9;

\if :{?appliquer}
WITH ins AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, circo, 'circo', lower(periode), upper(periode) FROM t163_pose
    WHERE  NOT isempty(periode)
    RETURNING membership_id)
INSERT INTO p163_trace (quoi, cle) SELECT 'membership', membership_id::text FROM ins;
ANALYZE membership;
\echo '=== Trace'
SELECT quoi, count(*) FROM p163_trace GROUP BY 1 ORDER BY 1;
\endif

\endif
