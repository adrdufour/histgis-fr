-- ============================================================================
-- histgis — 177_mezidon_1973_1998.sql : six communes de Mézidon-Canon sans
--           canton de 1973 à 1998
--
--   psql -d histgis -f sql/177_mezidon_1973_1998.sql                    -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/177_mezidon_1973_1998.sql
--
-- LES SIX : Crèvecœur-en-Auge (11072), Lécaude (12371), Monteille (23326),
-- Notre-Dame-de-Livaye (19718), Saint-Laurent-du-Mont (32875), Saint-Loup-de-
-- Fribois (33035). Dans Mézidon (1424) jusqu'au 1973-09-23 et dès le
-- 1998-03-15 ; rien entre les deux. `137` les classait « coexistent ».
--
-- LES TEXTES (lus le 9 décembre 2026) :
--   * décret 85-144 du 31 janvier 1985 (`acte_composition`, JO du 1er février
--     1985) : les six sont nommées dans Lisieux-III, avec douze autres
--     communes ; la base pose Lisieux-III (1449) aux douze dès le 1985-03-10 ;
--   * décret 91-210 du 27 février 1991 (`jorf_txt/JORF_19910228_51_col.txt`
--     l. 1455-1505) : « Il est CRÉÉ un canton de Lisieux-III » avec les douze
--     seulement et une portion de Lisieux ; Lisieux-II « modifié par voie de
--     conséquence ». Les six n'y sont pas. Effet au renouvellement de 1992.
--
-- CE QUI EST CERTAIN, quelle que soit la vie du décret de 1985 :
--   * 1973-09-23 → 1985-03-10 : aucun acte ne les déplace ; Mézidon avant et
--     après → 1424 ;
--   * 1992-03-22 → 1998-03-15 : 91-210 les laisse hors de Lisieux-III, et elles
--     sont dans Mézidon-Canon en 1998 → 1424.
-- CE QUI NE L'EST PAS, ET N'EST PAS POSÉ : 1985-03-10 → 1992-03-22. Si 85-144
-- a vécu, elles sont dans Lisieux-III (1449). Mais « il est créé un canton de
-- Lisieux-III » en 1991 suggère que le canton de 1985 n'existait plus
-- (annulation par le Conseil d'État ?) ; alors elles sont dans Mézidon et les
-- douze autres sont à tort dans 1449 de 1985 à 1992. Question à Adrien.
--
-- RÉVERSIBLE ET REJOUABLE : `p177_trace`. Département 14 seul.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p177_trace (
    membership_id bigint NOT NULL,
    pose          timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p177_trace t WHERE m.membership_id = t.membership_id;
DELETE FROM p177_trace;
\endif

DROP TABLE IF EXISTS t177_pose;
CREATE TEMP TABLE t177_pose AS
SELECT a.atom_id, '1424'::text AS unit_id, p.debut, p.fin
FROM   unnest(ARRAY['11072','12371','23326','19718','32875','33035']) a(atom_id)
CROSS  JOIN (VALUES ('1973-09-23'::date, '1985-03-10'::date),
                    ('1992-03-22'::date, '1998-03-15'::date)) p(debut, fin)
WHERE  NOT EXISTS (SELECT 1 FROM membership m WHERE m.atom_id = a.atom_id AND m.niveau = 'canton'
                     AND m.periode && daterange(p.debut, p.fin));

\echo '=== À poser (attendu : 12)'
SELECT * FROM t177_pose ORDER BY atom_id, debut;

\if :{?appliquer}
WITH ins AS (
  INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
  SELECT atom_id, unit_id, 'canton', debut, fin FROM t177_pose
  RETURNING membership_id)
INSERT INTO p177_trace (membership_id) SELECT membership_id FROM ins;
\endif

\echo '=== Recette : canton des six au 1er janvier 1980, 1988, 1995'
SELECT d::date, count(*) FILTER (WHERE m.unit_id = '1424') AS mezidon, count(m.atom_id) AS avec_canton
FROM   unnest(ARRAY['1980-01-01','1988-01-01','1995-01-01']::date[]) d
CROSS  JOIN unnest(ARRAY['11072','12371','23326','19718','32875','33035']) a(atom_id)
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton' AND m.periode @> d
GROUP  BY 1 ORDER BY 1;
