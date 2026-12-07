-- ============================================================================
-- histgis — 172_montceau_circo_1958.sql : le canton de Montceau-les-Mines est
--           dans la 4e circonscription de Saône-et-Loire (1958-1986), pas la 5e
--
--   cd ~/Téléchargements/projet_carte
--   psql -d histgis -f sql/172_montceau_circo_1958.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/172_montceau_circo_1958.sql
--   psql -d histgis -1 -v defaire=1 -f sql/172_montceau_circo_1958.sql
--
-- Trouvé le 7 décembre 2026 en régénérant `circo/composition_1958.py`.
--
-- LA SOURCE. Ordonnance n° 58-945 (JO du 14 octobre 1958,
-- `jorf_txt/JORF_19581014_241_col.txt`, l. 2876-2911). L'OCR en colonnes pose
-- les titres « 4e » et « 5* » l'un sous l'autre, AVANT les deux listes :
--   4e « Buxy, Chagny, Chalon-sur-Saône-Sud, Givry, Montceau-les-Mines,
--        Montchanin-les-Mines, Mont-Saint-Vincent, Sennecey-le-Grand » ;
--   5e « Beaurepaire-en-Bresse, Chalon-sur-Saône-Nord, Louhans, Montret,
--        Pierre, Saint-Germain-du-Bois, Saint-Germain-du-Plain,
--        Saint-Martin-en-Bresse, Verdun-sur-le-Doubs ».
-- L'atlas (`circo/regles_1958_1986.py`, Saône-et-Loire) range aussi Montceau
-- dans la 4e, avec un doute sur le tracé que le JO lève. La base range déjà
-- Buxy, Chagny, Chalon-Sud, Givry, Montchanin, Mont-Saint-Vincent et Sennecey
-- en 71-04@1958.
--
-- L'ERREUR. `158` a lu Montceau-les-Mines dans la 5e (« 5e : Buxy, Chagny,
-- [...] Montceau-les-Mines ») et a posé 71-05@1958 sur Montceau (23240,
-- 1958-1973) et Saint-Vallier (34898, 1958-1986) ; `159` l'a recopié sur les
-- deux fractions de la ville de 1973 à 1986 (23240#7131, 23240#7156).
-- Champforgeuil (7932, canton de Chalon-Nord), que `158` pose aussi en 5e, est
-- juste.
--
-- LE GESTE. Les quatre appartenances passent de 71-05@1958 à 71-04@1958, mêmes
-- dates. Aucune unité créée.
--
-- Réversible : `p172_trace`. Rejouable. Après `159` (et `171`).
-- ============================================================================
\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p172_trace (
    quoi text NOT NULL, cle text NOT NULL, ancien text,
    pose timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
\set rembobiner 1
\elif :{?defaire}
\set rembobiner 1
\endif

\if :{?rembobiner}
UPDATE membership m SET unit_id = t.ancien FROM p172_trace t
 WHERE t.quoi = 'reclasse' AND t.cle = m.membership_id::text;
TRUNCATE p172_trace;
\echo '=== Trace rembobinée.'
\else
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, count(*) FROM p172_trace GROUP BY 1 ORDER BY 1;
\endif

\if :{?defaire}
\echo '=== Défait.'
\else

DROP TABLE IF EXISTS t172_reclasse;
CREATE TEMP TABLE t172_reclasse AS
SELECT membership_id, atom_id, unit_id AS ancien, '71-04@1958'::text AS neuf, valid_from, valid_to
FROM   membership
WHERE  niveau = 'circo' AND unit_id = '71-05@1958'
  AND  atom_id IN ('23240', '34898', '23240#7131', '23240#7156');

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM p172_trace) AND (SELECT count(*) FROM t172_reclasse) <> 4 THEN
        RAISE EXCEPTION 'ATTENDU : 4 appartenances en 71-05@1958 (Montceau, Saint-Vallier, deux fractions), trouvé %',
            (SELECT count(*) FROM t172_reclasse);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM unit WHERE unit_id = '71-04@1958' AND niveau = 'circo') THEN
        RAISE EXCEPTION 'UNITÉ INTROUVABLE : 71-04@1958';
    END IF;
END $$;

\echo '=== Ce qui sera reclassé'
SELECT * FROM t172_reclasse ORDER BY atom_id, valid_from;

\if :{?appliquer}
INSERT INTO p172_trace (quoi, cle, ancien)
SELECT 'reclasse', membership_id::text, ancien FROM t172_reclasse;
UPDATE membership m SET unit_id = r.neuf FROM t172_reclasse r WHERE m.membership_id = r.membership_id;
\echo '=== Trace'
SELECT quoi, count(*) FROM p172_trace GROUP BY 1 ORDER BY 1;
\endif

\echo ''
\echo '=== Recette : circonscriptions des cantons du groupe de Montceau (attendu : tout en 71-04@1958 sauf Chalon-Nord en 71-05)'
SELECT d, u.nom, c.unit_id AS circo, count(*) AS atomes
FROM   unnest(ARRAY['1960-06-01', '1980-06-01']::date[]) d
JOIN   membership m ON m.niveau = 'canton' AND m.periode @> d
JOIN   unit u ON u.unit_id = m.unit_id AND u.dep = '71'
           AND u.unit_id IN ('7104', '7105', '7106', '7107', '7119', '7131', '7133', '7136', '7147', '7156')
LEFT   JOIN membership c ON c.atom_id = m.atom_id AND c.niveau = 'circo' AND c.periode @> d
GROUP  BY 1, 2, 3 ORDER BY 1, 2;

\endif
