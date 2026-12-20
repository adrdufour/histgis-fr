-- ============================================================================
-- histgis — diag : fractions d'une ville coupée qui ont un canton à une date
-- et pas de circonscription (20 décembre 2026).
--
--   psql -d histgis -f sql/diag/circo_villes_coupees.sql
--
-- Une fois la ville coupée par ses lignes cantonales, une telle fraction est un
-- BLANC dans la carte des circonscriptions ; la mesure des trous par commune
-- mère ne le voit pas (la mère est couverte par ses autres fractions). Une
-- ville qui a des lignes de niveau circo à la date est hors champ (deux
-- niveaux) ; une mère qui porte elle-même la circonscription aussi.
-- Dates testées : les débuts de lignes et les bornes de rattachement.
-- ============================================================================
SET search_path = histgis, public;
WITH bornes AS (
  SELECT DISTINCT c.insee, z.d FROM coupe_ville c,
    LATERAL (SELECT x FROM membership m JOIN atom a USING (atom_id),
                    LATERAL (VALUES (m.valid_from), (m.valid_to)) v(x)
              WHERE coupe_cle(a.cassini, a.insee_geofla::text) = c.insee
                AND x >= greatest(lower(c.periode), '1945-01-01') AND x < upper(c.periode)
             UNION SELECT greatest(lower(c.periode), '1945-01-01')) z(d)
  WHERE c.niveau = 'canton' AND upper(c.periode) > '1945-01-01' AND c.periode @> z.d),
f AS (
  SELECT b.insee, b.d, a.atom_id
    FROM bornes b JOIN atom a ON coupe_cle(a.cassini, a.insee_geofla::text) = b.insee AND a.fraction
   WHERE EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> b.d)
     AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'circo' AND m.periode @> b.d)
     AND NOT EXISTS (SELECT 1 FROM coupe_ville c WHERE c.insee = b.insee AND c.niveau = 'circo' AND c.periode @> b.d)
     AND NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.cassini AND m.niveau = 'circo' AND m.periode @> b.d))
SELECT insee, min(d) AS premiere_date, max(d) AS derniere_date, string_agg(DISTINCT atom_id, ' ') AS fractions
  FROM f GROUP BY insee ORDER BY 1;
