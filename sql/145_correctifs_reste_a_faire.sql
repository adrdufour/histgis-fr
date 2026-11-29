-- ============================================================================
-- histgis — 145_correctifs_reste_a_faire.sql : petits correctifs tirés de
--           `RESTE_A_FAIRE.md`, chacun sourcé, sur le modèle de `144`
--
--   psql -d histgis -f sql/145_correctifs_reste_a_faire.sql                 -- à blanc
--   psql -d histgis -1 -v appliquer=1 -f sql/145_correctifs_reste_a_faire.sql
--
-- Trois gestes : borner, poser, changer d'unité (cas F).
-- Écrit pendant l'absence d'Adrien (16-23 novembre 2026), à sa demande :
-- « avance sur le document reste à faire ». Seulement des cas où un acte
-- publié dit la date et l'unité ; rien n'est créé (ni unité, ni atome).
-- Deux gestes : BORNER une appartenance existante (nouvelles dates), POSER
-- une appartenance neuve. Tout se défait par la trace `p145_trace`, rejouée
-- en tête du fichier sous `appliquer` : le rejeu est idempotent.
--
-- Joué APRÈS `144` dans `rejouer_apres_rebuild.sh`.
--
-- LES CAS
-- -------
-- A. Bourg-en-Bresse, communes de la couronne, 1985-1999 (« Ce que `38`
--    laisse ouvert », RESTE_A_FAIRE § 0). `38` § 6 pose Montagnat et Saint-Just
--    à Bourg-Est (0105) et Saint-Denis-lès-Bourg à Bourg-Sud (0138) du
--    1982-01-26 au 1999-01-01. Or le décret n° 84-1222 du 24 décembre 1984
--    crée les cantons de Péronnas (Bourg-Couronne + Bourg-Est : 01211 01254
--    01264 01289 01336 01369 01385 01405) et de Viriat (Bourg-Couronne +
--    Bourg-Sud : 01065 01259 01301 01344 01451) — `cantons/mouvements_cantonaux.csv`
--    l. 8-9, `cantons/controle_composition_jo.csv` (7 et 5 communes, accord
--    100 %). La base pose déjà 0139 et 0143 dès le 1985-03-10 pour les autres
--    communes du décret ; seules ces trois-là restaient à Bourg jusqu'en 1999.
--    Geste : borner leur ligne de 1982 au 1985-03-10 (premier tour suivant le
--    décret), poser 0139 / 0143 du 1985-03-10 au 1999-01-01.
--
-- B. Han-devant-Pierrepont (55229, aujourd'hui 54602 ; atome 16629),
--    RESTE_A_FAIRE § 1. Canton de Spincourt (5519) jusqu'au 1973-09-23, puis
--    RIEN jusqu'au 1998-03-15 ; circonscription vide de 1973 à 1986, puis
--    54-07@1986 dès 1986 alors que la commune est meusienne jusqu'en 1997.
--    Le décret n° 96-709 du 7 août 1996 (`cantons/acte_departement.csv`) la
--    rattache à la Meurthe-et-Moselle, canton de Longuyon (5415), « effet au
--    1er janvier 1997, dit par le décret ». Les 22 autres communes de
--    Spincourt sont en 5519 de 1973 à 2013, en 55-02@1958 jusqu'au
--    1986-11-24 puis en 55-02@1986. Geste : canton 5519 du 1973-09-23 au
--    1997-01-01, 5415 du 1997-01-01 au 1998-03-15 (la ligne suivante existe) ;
--    circo 55-02@1958 du 1973-09-23 au 1986-11-24, 55-02@1986 du 1986-11-24 au
--    1997-01-01, et la ligne 54-07@1986 bornée au 1997-01-01.
--    RÉSERVE : la circonscription d'une commune qui change de département
--    entre deux redécoupages n'est dite par aucun texte ; on suit le
--    département (Longuyon est en 54-07@1986). Une ligne à relire si une
--    source dit que Han a voté dans la Meuse en mai 1997.
--
-- C. Trous laissés par `137` pour un nom de canton « introuvable »
--    (RESTE_A_FAIRE § 0 point 1 ; `p137_reste`, motif
--    `canton_nomme_introuvable`). La règle de `137` (§ 5) est appliquée telle
--    quelle — l'ancien canton jusqu'à l'effet de l'acte (premier tour
--    suivant), le canton nommé ensuite —, avec la seule différence que le nom
--    lu est apparié ici À LA MAIN, là où `137` ne trouvait pas d'unité unique :
--      « Bemay-Est » (85-145)            = 2741 Bernay-Est  (OCR rn → m)
--      « Lisieux-Il » (85-144)           = 1422 Lisieux 2e canton (OCR II → Il)
--      « Saint-Etienne - Nord-Ouest-I » (73-662) = 4221 : effet au 1973-09-23,
--                                          fin du trou de Villars (1941-1973),
--                                          qui reste donc à Saint-Héand
--    `p137_reste` date du 26 octobre : Saint-Memmie (Châlons 4e) et la suite
--    de Villars et de Montigny-en-Gohelle après 1973 ont été comblées depuis
--    (`144`). Les lignes ci-dessous sont celles des trous ENCORE ouverts le
--    16 novembre 2026, vérifiés un par un.
--      « Hénin-Liétard » (62-5)          = 6248 Hénin-Beaumont (la commune est
--                                          renommée en 1971, le canton la suit)
--      « Bruay-en-Artois » (62-5)        = 6247 Bruay-la-Buissière (renommée
--                                          en 1987)
--      « Champs-sur-Mame » (85-76)       = 7738 Champs-sur-Marne ; « Torcy »
--                                          (75-1033) = 7735, que `137` trouvait
--    Le décret n° 62-5 (effet au renouvellement de 1964-03-08) crée Bruay et
--    Hénin ; la base ne les fait naître qu'en 1968 et laisse leurs communes
--    sans canton de 1955 à 1968. Elles sont TOUTES ici : le canton naît en
--    entier, sans commune posée ailleurs.
--    Leurs circonscriptions, absentes de 1955 à 1986 (aucun canton, donc
--    rien pour la règle circo de `137` § 8) : la liste départementale de
--    1945-1958, puis la circonscription de 1958 de leur canton DE 1958 —
--    Carvin (62-14, comme ses quatre autres communes), Lagny (77-02, ses 27
--    communes), Lisieux 2e (14-02, à partir de 1973). Le canton de Houdain
--    n'a AUCUNE circonscription en base de 1958 à 1986 (`137` § 8, le reste
--    du Pas-de-Calais) : ses dix communes ne reçoivent que 1955-1958.
--    Laissés, faute d'unité ou d'appariement sûr : Angers-II à VIII,
--    Brest-I et VII, Rennes-IV, VI, VII-1, La Rochelle-VIII, Laval-Est et
--    Sud-Est, Saint-Dizier-Est, Limoges-XII, Cholet-Ouest, Albi-Nord,
--    Chalon-sur-Saône-périphérie, Liévin-Nord-Ouest (les sept communes vont à
--    6251 Bully-les-Mines en 1968 : même canton renommé ? à lire), Échirolles
--    (Eybens), Villers-lès-Nancy (Maxéville), Caluire (Neuville-sur-Saône en
--    1973 ?), Châtenois-les-Forges (Bué, Cher : appariement faux de la
--    lecture), et sept noms d'OCR isolés que la reconstruction des
--    événements de `137` hors de son fichier ne retrouve pas (Nunlron,
--    Cliinon, Puy-UEvéque, Sainl-Scine-l'Abbaye, Haumont, Pont-Château,
--    Trouville, Yvelot) — ceux-là demandent `137` lui-même.
--
-- D. Seine-et-Oise, 1964-1968 : Argenteuil, Sarcelles, Corbeil sans
--    circonscription (RESTE_A_FAIRE § 4 bis). Les décrets du 28 janvier 1964
--    redécoupent les CANTONS ; les circonscriptions de l'ordonnance 58-945,
--    tracées sur les cantons de 1958, ne changent qu'avec la loi n° 66-1022
--    (en base au 1968-01-01, convention de `128`). Chaque commune garde donc
--    la circonscription de 1958 qu'elle portait au 1964-03-08 : celle de son
--    canton de 1958, Argenteuil (78-01), Écouen pour Sarcelles (78-10),
--    Corbeil (78-13). Argenteuil et Sarcelles sont posées sur l'atome ENTIER,
--    qui n'a pas de canton de 1964 à 1968 (fractions à tracer) : la commune
--    entière était dans une seule circonscription, ce que l'atome dit.
--    Versailles, partagée en 1958 entre trois circonscriptions, est posée
--    par ses trois fractions d'avant 1964 (29 novembre 2026, planche de
--    Gaudillère p. 618 photographiée par Adrien : « 1958-1967 », les
--    cantons Ouest 4e, Nord 5e, Sud 6e, limites A-D et B-C en gras) :
--    #7839 (Ouest) 78-04, #7838 (Nord) 78-05, #7840 (Sud) 78-06.
--
-- E. Banlieue de Caen, 1973-1998 (RESTE_A_FAIRE § 1, « les 24 actes dont le
--    JO manque » : `sources/JORF/JORF_19820206_31.pdf` était sur le disque
--    depuis le 7 octobre, avec sa couche texte, et jamais lu). Deux décrets :
--      n° 73-763 du 2 août 1973 (`acte_composition`) — Caen-I : Bretteville-
--        sur-Odon, Louvigny, Carpiquet ; II : Saint-Germain-la-Blanche-Herbe,
--        Authie ; III : Saint-Contest, Épron ; IV : Hérouville, Mondeville ;
--        VI : Ifs, Fleury-sur-Orne, Cormelles-le-Royal ;
--      n° 82-132 du 5 février 1982 (JO du 6 février, p. 489-490), « en
--        remplacement des cantons de Caen-I à VI, il est créé dix cantons » —
--        I : Bretteville-sur-Odon ; II : Carpiquet, Saint-Germain-la-Blanche-
--        Herbe, Authie, Saint-Contest ; IV : Épron ; VII : Mondeville ;
--        VIII : Louvigny, Fleury-sur-Orne ; X : Cormelles-le-Royal, Ifs.
--    Le décret 85-144 ne touche que Lisieux : le régime de 1982 vaut jusqu'au
--    1998-03-15, où la base reprend. Les unités sont celles des fractions de
--    Caen, par leur rang : I 1408, II 1409, III 1439, IV 1440, VI 1442,
--    VII 1443, VIII 1444, X 1446 — et chaque commune porte en 1998 l'unité
--    que 82-132 lui donne (Authie 1409, Bretteville 1408, Cormelles et Ifs
--    1446, Épron 1440, Fleury et Louvigny 1444, Mondeville 1443,
--    Saint-Contest 1409) : le rang se vérifie sur dix communes.
--    CARPIQUET : la base la pose à 1409 (Caen-II) de 1973 à 1998 ; 73-763 la
--    met à Caen-I (1408) jusqu'en 1982. Le texte fait foi : bornée au
--    1982-03-14, et 1408 posé avant.
--    Circonscriptions : 14-01@1958, que toutes portaient jusqu'au 1973-09-23,
--    prolongée jusqu'à 1986. Ifs n'a ni canton de 1955 à 1973 ni
--    circonscription avant 1973 (aucun acte lu) : non touché avant 1973.
--
-- F. Orgerus (78465 ; atome 25692), RESTE_A_FAIRE § 1 quater : « la base la
--    met en 7815 ». La table analytique du JO de 1970 (p. 11591,
--    `cantons/transferts_tables_jo.csv` l. 81 ; `dates_par_tables_jo.csv`)
--    donne « Orgerus (Yvelines) au canton de Houdan, d. 9 déc. 1970 ». La
--    base la garde à Montfort-l'Amaury (7815) jusqu'au 1994-03-20, puis à
--    Houdan (7808) — elle a suivi le COG, en retard de 24 ans ; `133` l'a
--    laissée « non touchée en 1976 », ce qui s'accorde avec un départ en 1970.
--    Date d'effet : règle C de `110` (rattachement d'une commune : lendemain
--    de la publication ; JO daté par la page, 1970-12-16) → 1970-12-17.
--    Gestes : borner 7815 au 1970-12-17, poser 7808 jusqu'au 1976-03-07,
--    CHANGER D'UNITÉ la ligne 1976-1994 (7815 → 7808). La circonscription
--    (78-08@1967, tracée sur les cantons de 1966) ne bouge pas.
-- ============================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

CREATE TABLE IF NOT EXISTS p145_trace (
    quoi  text NOT NULL,   -- membership_pose | membership_borne | membership_unite
    cle   text NOT NULL,   -- membership_id
    avant text,            -- 'du|au' pour une borne ; l'ancienne unité pour un changement d'unité
    cas   text,
    pose  timestamptz NOT NULL DEFAULT now()
);

\if :{?appliquer}
DELETE FROM membership m USING p145_trace t
 WHERE t.quoi = 'membership_pose' AND t.cle = m.membership_id::text;
UPDATE membership m SET unit_id = t.avant FROM p145_trace t
 WHERE t.quoi = 'membership_unite' AND t.cle = m.membership_id::text;
UPDATE membership m SET valid_from = split_part(t.avant, '|', 1)::date,
                        valid_to   = split_part(t.avant, '|', 2)::date
  FROM p145_trace t
 WHERE t.quoi = 'membership_borne' AND t.cle = m.membership_id::text;
TRUNCATE p145_trace;
\else
\echo ''
\echo '=== À blanc : une trace non vide veut dire que la base est DÉJÀ corrigée.'
SELECT quoi, cas, count(*) FROM p145_trace GROUP BY 1, 2 ORDER BY 1, 2;
\endif

DROP TABLE IF EXISTS t145_borne, t145_pose, t145_unite;

-- Une ligne à borner est désignée par ce qu'elle porte AVANT (atome, unité,
-- niveau, dates) ; elle doit exister exactement une fois.
CREATE TEMP TABLE t145_borne (cas text, atom_id text, unit_id text, niveau text,
                              du_avant date, au_avant date, du date, au date);
INSERT INTO t145_borne VALUES
  ('A', '23054', '0105', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Montagnat
  ('A', '32737', '0105', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Saint-Just
  ('A', '31125', '0138', 'canton', '1982-01-26', '1999-01-01', '1982-01-26', '1985-03-10'),  -- Saint-Denis-lès-Bourg
  ('B', '16629', '54-07@1986', 'circo', '1986-11-24', '2012-06-10', '1997-01-01', '2012-06-10'),  -- Han-devant-Pierrepont
  ('E', '6975', '1409', 'canton', '1973-09-23', '1998-03-15', '1982-03-14', '1998-03-15'),  -- Carpiquet : Caen-II dès 1982 seulement
  ('F', '25692', '7815', 'canton', '1969-01-01', '1976-03-07', '1969-01-01', '1970-12-17');  -- Orgerus : Montfort-l'Amaury jusqu'au transfert

-- Un changement d'unité garde les dates de la ligne : désignée comme une borne.
CREATE TEMP TABLE t145_unite (cas text, atom_id text, avant text, apres text, niveau text, du date, au date);
INSERT INTO t145_unite VALUES
  ('F', '25692', '7815', '7808', 'canton', '1976-03-07', '1994-03-20');  -- Orgerus : Houdan depuis le décret du 9 décembre 1970

CREATE TEMP TABLE t145_pose (cas text, atom_id text, unit_id text, niveau text, du date, au date);
INSERT INTO t145_pose VALUES
  ('A', '23054', '0139', 'canton', '1985-03-10', '1999-01-01'),  -- Montagnat → Péronnas, décret 84-1222
  ('A', '32737', '0139', 'canton', '1985-03-10', '1999-01-01'),  -- Saint-Just → Péronnas
  ('A', '31125', '0143', 'canton', '1985-03-10', '1999-01-01'),  -- Saint-Denis-lès-Bourg → Viriat
  ('B', '16629', '5519', 'canton', '1973-09-23', '1997-01-01'),  -- Han : Spincourt jusqu'au décret 96-709
  ('B', '16629', '5415', 'canton', '1997-01-01', '1998-03-15'),  -- Han : Longuyon dès le 1er janvier 1997
  ('B', '16629', '55-02@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Han : 2e de la Meuse (1958), comme les 22 autres communes de Spincourt
  ('B', '16629', '55-02@1986', 'circo', '1986-11-24', '1997-01-01'),  -- Han : 2e de la Meuse (1986), jusqu'au changement de département
  ('C', '10354', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '14181', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '20912', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '30569', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '30967', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '32940', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '36100', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '6991', '2705', 'canton', '1982-03-14', '1985-03-10'),  -- Bernay : l'acte 85-145 prend effet à la fin du trou
  ('C', '33327', '1422', 'canton', '1973-09-23', '1998-03-15'),  -- Saint-Martin-de-la-Lieue : Lisieux 2e, aux deux bouts et dans 85-144
  ('C', '40057', '4228', 'canton', '1941-01-01', '1973-09-23'),  -- Villars : Saint-Héand
  ('C', '10634', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '10634', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '12148', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '12148', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '13343', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '13343', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '14356', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '14356', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '16935', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '16935', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '25327', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Carvin
  ('C', '25327', '6248', 'canton', '1964-03-08', '1968-01-01'),  -- Hénin-Liétard, décret 62-5
  ('C', '23546', '6219', 'canton', '1955-01-01', '1964-03-08'),  -- Montigny-en-Gohelle : Carvin
  ('C', '23546', '6248', 'canton', '1964-03-08', '1973-09-23'),  -- Montigny : Hénin-Liétard (62-5) ; la suite est déjà en base
  ('C', '12246', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '12246', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '15750', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '15750', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '16567', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '16567', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '17077', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '17077', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '17293', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '17293', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '2697', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '2697', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '30035', '6228', 'canton', '1941-01-01', '1964-03-08'),  -- Houdain
  ('C', '30035', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '39032', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '39032', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '6106', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '6106', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '6250', '6228', 'canton', '1955-01-01', '1964-03-08'),  -- Houdain
  ('C', '6250', '6247', 'canton', '1964-03-08', '1968-01-01'),  -- Bruay-en-Artois, décret 62-5
  ('C', '12599', '7714', 'canton', '1955-01-01', '1976-03-07'),  -- Émerainville : Lagny
  ('C', '12599', '7735', 'canton', '1976-03-07', '1985-03-10'),  -- Émerainville : Torcy, décret 75-1033
  ('C', '12599', '7738', 'canton', '1985-03-10', '1994-03-20'),  -- Émerainville : Champs-sur-Marne, décret 85-76
  ('C', '8004', '7714', 'canton', '1955-01-01', '1976-03-07'),  -- Champs-sur-Marne : Lagny
  ('C', '8004', '7735', 'canton', '1976-03-07', '1985-03-10'),  -- Champs-sur-Marne : Torcy, décret 75-1033
  ('C', '8004', '7738', 'canton', '1985-03-10', '1994-03-20'),  -- Champs-sur-Marne : Champs-sur-Marne, décret 85-76
  ('C', '33327', '14-02@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Saint-Martin-de-la-Lieue : celle du canton de Lisieux 2e en 1958
  ('C', '10634', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '10634', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '12148', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '12148', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '13343', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '13343', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '14356', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '14356', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '16935', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '16935', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '23546', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '23546', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '25327', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Carvin : liste départementale
  ('C', '25327', '62-14@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Carvin en 1958 : 14e (ses 4 autres communes)
  ('C', '12246', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '15750', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '16567', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '17077', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '17293', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '2697', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '30035', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '39032', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '6106', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '6250', 'L6201@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Houdain : liste départementale
  ('C', '12599', 'L7701@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Lagny : liste départementale
  ('C', '12599', '77-02@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Lagny en 1958 : 2e (ses 27 communes)
  ('C', '8004', 'L7701@1945', 'circo', '1955-01-01', '1958-01-01'),  -- canton de Lagny : liste départementale
  ('C', '8004', '77-02@1958', 'circo', '1958-01-01', '1986-11-24'),  -- canton de Lagny en 1958 : 2e (ses 27 communes)
  ('D', '1196', '78-01@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Argenteuil, commune entière
  ('D', '35344', '78-10@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Sarcelles, commune entière
  ('D', '10246', '78-13@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Corbeil (canton 7807 inchangé)
  ('D', '39569#7839', '78-04@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Ouest (Gaudillère p. 618)
  ('D', '39569#7838', '78-05@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Nord (Gaudillère p. 618)
  ('D', '39569#7840', '78-06@1958', 'circo', '1964-03-08', '1968-01-01'),  -- Versailles, ancien canton Sud (Gaudillère p. 618)
  ('E', '5806', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Bretteville-sur-Odon : décret 73-763
  ('E', '5806', '1408', 'canton', '1982-03-14', '1998-03-15'),  -- Bretteville-sur-Odon : décret 82-132
  ('E', '5806', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Bretteville-sur-Odon : la circonscription qu'elle porte jusqu'en 1973
  ('E', '20199', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Louvigny : décret 73-763
  ('E', '20199', '1444', 'canton', '1982-03-14', '1998-03-15'),  -- Louvigny : décret 82-132
  ('E', '20199', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Louvigny : la circonscription qu'elle porte jusqu'en 1973
  ('E', '6975', '1408', 'canton', '1973-09-23', '1982-03-14'),  -- Carpiquet : décret 73-763
  ('E', '1973', '1409', 'canton', '1973-09-23', '1982-03-14'),  -- Authie : décret 73-763
  ('E', '1973', '1409', 'canton', '1982-03-14', '1998-03-15'),  -- Authie : décret 82-132
  ('E', '1973', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Authie : la circonscription qu'elle porte jusqu'en 1973
  ('E', '31025', '1439', 'canton', '1973-09-23', '1982-03-14'),  -- Saint-Contest : décret 73-763
  ('E', '31025', '1409', 'canton', '1982-03-14', '1998-03-15'),  -- Saint-Contest : décret 82-132
  ('E', '31025', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Saint-Contest : la circonscription qu'elle porte jusqu'en 1973
  ('E', '12792', '1439', 'canton', '1973-09-23', '1982-03-14'),  -- Épron : décret 73-763
  ('E', '12792', '1440', 'canton', '1982-03-14', '1998-03-15'),  -- Épron : décret 82-132
  ('E', '12792', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Épron : la circonscription qu'elle porte jusqu'en 1973
  ('E', '22884', '1440', 'canton', '1973-09-23', '1982-03-14'),  -- Mondeville : décret 73-763
  ('E', '22884', '1443', 'canton', '1982-03-14', '1998-03-15'),  -- Mondeville : décret 82-132
  ('E', '22884', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Mondeville : la circonscription qu'elle porte jusqu'en 1973
  ('E', '17454', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Ifs : décret 73-763
  ('E', '17454', '1446', 'canton', '1982-03-14', '1998-03-15'),  -- Ifs : décret 82-132
  ('E', '17454', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Ifs : la circonscription qu'elle porte jusqu'en 1973
  ('E', '453', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Fleury-sur-Orne : décret 73-763
  ('E', '453', '1444', 'canton', '1982-03-14', '1998-03-15'),  -- Fleury-sur-Orne : décret 82-132
  ('E', '453', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Fleury-sur-Orne : la circonscription qu'elle porte jusqu'en 1973
  ('E', '10377', '1442', 'canton', '1973-09-23', '1982-03-14'),  -- Cormelles-le-Royal : décret 73-763
  ('E', '10377', '1446', 'canton', '1982-03-14', '1998-03-15'),  -- Cormelles-le-Royal : décret 82-132
  ('E', '10377', '14-01@1958', 'circo', '1973-09-23', '1986-11-24'),  -- Cormelles-le-Royal : la circonscription qu'elle porte jusqu'en 1973
  ('F', '25692', '7808', 'canton', '1970-12-17', '1976-03-07');  -- Orgerus : Houdan, lendemain du JO (règle C de `110`)

-- GARDE-FOUS --------------------------------------------------------------
DO $$
DECLARE r record; n int;
BEGIN
    FOR r IN SELECT * FROM t145_borne LOOP
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.unit_id = r.unit_id AND m.niveau = r.niveau
           AND m.valid_from = r.du_avant AND m.valid_to = r.au_avant;
        IF n <> 1 AND NOT EXISTS (SELECT 1 FROM p145_trace) THEN
            RAISE EXCEPTION 'BORNE IMPOSSIBLE (cas %) : % lignes pour % % % [%, %)',
                r.cas, n, r.atom_id, r.unit_id, r.niveau, r.du_avant, r.au_avant;
        END IF;
    END LOOP;
    FOR r IN SELECT * FROM t145_unite LOOP
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.unit_id = r.avant AND m.niveau = r.niveau
           AND m.valid_from = r.du AND m.valid_to = r.au;
        IF n <> 1 AND NOT EXISTS (SELECT 1 FROM p145_trace) THEN
            RAISE EXCEPTION 'CHANGEMENT D''UNITÉ IMPOSSIBLE (cas %) : % lignes pour % % [%, %)',
                r.cas, n, r.atom_id, r.avant, r.du, r.au;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.apres AND u.niveau = r.niveau) THEN
            RAISE EXCEPTION 'UNITÉ ABSENTE (cas %) : %', r.cas, r.apres;
        END IF;
    END LOOP;
    FOR r IN SELECT * FROM t145_pose LOOP
        IF NOT EXISTS (SELECT 1 FROM unit u WHERE u.unit_id = r.unit_id AND u.niveau = r.niveau) THEN
            RAISE EXCEPTION 'UNITÉ ABSENTE (cas %) : % %', r.cas, r.unit_id, r.niveau;
        END IF;
        -- la place doit être libre, une fois les bornes appliquées
        SELECT count(*) INTO n FROM membership m
         WHERE m.atom_id = r.atom_id AND m.niveau = r.niveau
           AND m.periode && daterange(r.du, r.au, '[)')
           AND NOT EXISTS (SELECT 1 FROM t145_borne b
                            WHERE b.atom_id = m.atom_id AND b.unit_id = m.unit_id
                              AND b.niveau = m.niveau AND b.du_avant = m.valid_from
                              AND b.au_avant = m.valid_to
                              AND NOT daterange(b.du, b.au, '[)') && daterange(r.du, r.au, '[)'))
           AND NOT EXISTS (SELECT 1 FROM p145_trace t WHERE t.cle = m.membership_id::text
                            AND t.quoi = 'membership_pose');
        IF n > 0 THEN
            RAISE EXCEPTION 'PLACE PRISE (cas %) : % % [%, %) chevauche % ligne(s)',
                r.cas, r.atom_id, r.niveau, r.du, r.au, n;
        END IF;
    END LOOP;
END $$;

\if :{?appliquer}
WITH b AS (
    UPDATE membership m SET valid_from = t.du, valid_to = t.au
      FROM t145_borne t
     WHERE m.atom_id = t.atom_id AND m.unit_id = t.unit_id AND m.niveau = t.niveau
       AND m.valid_from = t.du_avant AND m.valid_to = t.au_avant
    RETURNING m.membership_id, t.du_avant, t.au_avant, t.cas)
INSERT INTO p145_trace (quoi, cle, avant, cas)
SELECT 'membership_borne', membership_id::text, du_avant || '|' || au_avant, cas FROM b;

WITH u AS (
    UPDATE membership m SET unit_id = t.apres
      FROM t145_unite t
     WHERE m.atom_id = t.atom_id AND m.unit_id = t.avant AND m.niveau = t.niveau
       AND m.valid_from = t.du AND m.valid_to = t.au
    RETURNING m.membership_id, t.avant, t.cas)
INSERT INTO p145_trace (quoi, cle, avant, cas)
SELECT 'membership_unite', membership_id::text, avant, cas FROM u;

WITH p AS (
    INSERT INTO membership (atom_id, unit_id, niveau, valid_from, valid_to)
    SELECT atom_id, unit_id, niveau, du, au FROM t145_pose
    RETURNING membership_id, atom_id, unit_id, niveau, valid_from)
INSERT INTO p145_trace (quoi, cle, cas)
SELECT 'membership_pose', p.membership_id::text, t.cas
  FROM p JOIN t145_pose t USING (atom_id, unit_id, niveau)
 WHERE t.du = p.valid_from;

\echo ''
\echo '=== Écrit :'
SELECT quoi, cas, count(*) FROM p145_trace GROUP BY 1, 2 ORDER BY 1, 2;
\else
\echo ''
\echo '=== À blanc : bornes et poses prévues (garde-fous passés).'
SELECT 'borne' AS geste, * FROM t145_borne;
SELECT 'pose'  AS geste, * FROM t145_pose;
SELECT 'unité' AS geste, * FROM t145_unite;
\endif

-- RECETTE ------------------------------------------------------------------
\echo ''
\echo '=== Recette : chronologie des atomes touchés depuis 1941 (lue en base)'
SELECT m.atom_id, m.niveau, m.unit_id, coalesce(uv.nom, u.nom) AS nom,
       m.valid_from, m.valid_to
  FROM membership m
  JOIN unit u ON u.unit_id = m.unit_id AND u.niveau = m.niveau
  LEFT JOIN unit_version uv ON uv.unit_id = u.unit_id AND uv.periode @> m.valid_from
 WHERE m.atom_id IN (SELECT atom_id FROM t145_pose UNION SELECT atom_id FROM t145_unite)
   AND m.valid_to > DATE '1941-01-01'
 ORDER BY m.atom_id, m.niveau, m.valid_from;

\echo ''
\echo '=== Recette : trous restants pour ces atomes entre 1941 et 2013, hors 1941-1945 en circo (attendu : 20 lignes — les 8 communes du canton de Houdain en circo 1958-1986, voir C ; 6 communes de la banlieue de Caen avant 1968-1973, canton et circo, voir E)'
WITH s AS (
    SELECT atom_id, niveau, valid_from, valid_to,
           lag(valid_to) OVER (PARTITION BY atom_id, niveau ORDER BY valid_from) AS prec
      FROM membership
     WHERE atom_id IN (SELECT atom_id FROM t145_pose) AND valid_to > DATE '1941-01-01')
SELECT atom_id, niveau, prec AS trou_du, valid_from AS trou_au
  FROM s WHERE prec IS NOT NULL AND prec < valid_from
   AND NOT (niveau = 'circo' AND prec >= DATE '1941-01-01' AND valid_from <= DATE '1945-01-01')
 ORDER BY 1, 2, 3;
