-- ============================================================================
-- histgis — 144_villes_lot_4.sql : cinquième lot de
--           `cartes/a_inscrire_en_base.md` (après `112`, `114`, `115`, `124`)
--
--   psql -d histgis -f sql/144_villes_lot_4.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/144_villes_lot_4.sql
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

CREATE TEMP TABLE t144_unite AS
SELECT u.par, m.membership_id, m.atom_id, m.unit_id AS avant, u.apres, m.valid_from, m.valid_to
FROM   t144_unite_v u
JOIN   membership m ON m.niveau = 'canton' AND m.atom_id = u.atom_id AND m.unit_id = u.avant
                   AND m.valid_from = u.du AND m.valid_to = u.au;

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
    IF n <> 51 THEN RAISE EXCEPTION 'BORNE : % ligne(s) trouvées, 51 attendues.', n; END IF;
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
    SELECT count(*) INTO n FROM t144_pose;
    IF n <> 479 THEN RAISE EXCEPTION 'POSE : % ligne(s), 479 attendues.', n; END IF;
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
\echo 'Ensuite : psql -d histgis -1 -v appliquer=1 -f sql/98_coupe_ville.sql'
\else
\echo ''
\echo '=== Tourné à blanc — relancer avec -1 -v appliquer=1 ==='
\endif
