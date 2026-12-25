-- ===========================================================================
-- diag_passages.sql — QUELS FICHIERS SONT PASSÉS SUR CETTE BASE ?
--
-- LECTURE SEULE. Ne crée que des tables TEMP, ne touche à rien dans `histgis`.
--
--   psql -d histgis -f sql/diag/diag_passages.sql
--
-- ---------------------------------------------------------------------------
-- POURQUOI CE FICHIER EXISTE
--
-- Le 30 août 2026, `80` a découvert que le département `99` était encore en
-- base : `avant_1945.sql § 39`, joué et déclaré clos le 15 août, avait été
-- défait par un `rebuild.sh` quinze jours plus tôt. Rien ne l'avait signalé,
-- parce que `39` n'a pas de table de trace — RIEN DANS LA BASE NE DIT S'IL EST
-- PASSÉ.
--
-- La convention du dépôt est que tout fichier qui écrit porte une table de
-- trace, et retire son passage avant de recommencer. Ce fichier vérifie la
-- convention elle-même : il confronte l'inventaire des traces ATTENDUES à ce
-- que la base porte réellement.
--
-- ---------------------------------------------------------------------------
-- CE QU'IL PEUT DIRE, ET CE QU'IL NE PEUT PAS
--
-- Une trace présente et peuplée est une PREUVE que le fichier est passé, et
-- `pose` dit quand.
--
-- Une trace absente est une preuve qu'il n'est PAS passé — ou qu'un
-- `DROP SCHEMA` l'a emportée, ce qui revient au même.
--
-- Le § 2 ne prouve rien de tel. Il lit un ÉTAT observable, et un état peut
-- avoir été atteint autrement. Il répond à « la base est-elle dans le bon
-- état ? », jamais à « ce fichier est-il passé ? ». C'est toute la différence.
--
-- DEPUIS LE 2 SEPTEMBRE 2026, `38` ET `39` ONT UNE TRACE — `p38_trace` et
-- `p39_trace`, déclarées au § 1, éprouvées par `sql/bancs/banc_38_39.sh`. La dette
-- qui a fait naître ce fichier est soldée. Le § 2 reste, et pour deux raisons
-- qui ne sont pas de la nostalgie :
--
--   * sur une base où les deux fichiers sont passés AVANT que la trace existe,
--     le § 1 les dira absents et il aura raison — il n'y a pas de trace. Seul
--     le § 2 dit alors que l'état, lui, est bon. Rejouer les deux fichiers
--     suffit à réconcilier les deux lectures ;
--   * une trace peuplée sur un effet absent serait une anomalie — la trace
--     survivant à ce qu'elle trace. Deux lectures indépendantes valent mieux
--     qu'une, c'est la règle du dépôt et elle vaut aussi pour ce diagnostic.
--
-- Ni l'horodatage du fichier `.sql` sur le disque, ni l'historique du shell, ne
-- sont des preuves : ils disent qu'une commande a été TAPÉE, pas qu'elle a
-- été COMMITÉE. La base est le seul témoin.
-- ===========================================================================

\set ON_ERROR_STOP on
SET search_path TO histgis, public;

\echo ''
\echo '==========================================================='
\echo '-- 1. Les traces attendues, et ce que la base en porte'
\echo '==========================================================='

-- `hors_chaine` : un fichier que `rejouer_apres_rebuild.sh` n'appelle pas, ou
-- qui n'écrit sa trace que sous `-v appliquer=1`. Son absence est NORMALE et
-- ne doit pas se lire comme un défaut — sinon le diagnostic crie neuf fois et
-- on cesse de le lire. Ce qui le juge est son EFFET, au § 4.
CREATE TEMP TABLE attendu (rang int, fichier text, temoin text, role text,
                           hors_chaine boolean DEFAULT false);

INSERT INTO attendu (rang, fichier, temoin, role) VALUES
  ( 11, 'socle.sql § 11',              'scission_trace',           'report arrière des communes nées 1871-1940'),
  ( 15, 'socle.sql § 15',      'creation_trace',           'communes nées après 1940'),
  ( 21, 'communes.sql § 21',       'atome_moderne_trace',      'atomes 1943-2012'),
  ( 24, 'cantons.sql § 24',        'canton_moderne_trace',     'cantons 1999-2012'),
  ( 25, 'cantons.sql § 25',         'pseudo_canton_trace',      'Marseille et Lyon'),
  ( 27, 'circo_1986_2012.sql § 27',            'circo_moderne_trace',      'circonscriptions 2009'),
  ( 28, 'circo_1986_2012.sql § 28',            'circo1986_trace',          'circonscriptions 1986'),
  ( 32, 'marseille.sql § 32',        'marseille_trace',          'coupes internes de Marseille'),
  ( 37, 'communes.sql § 37',      'encodage_trace',           'CP1252 lu en Latin-1'),
  ( 38, 'cantons.sql § 38',       'p38_trace',                'décret 82-77, cantons de Bourg'),
  ( 39, 'avant_1945.sql § 39',          'p39_trace',                'la Meurthe reprend le numéro 54'),
  ( 40, 'outremer.sql § 40',              'om_trace',                 'outre-mer, espace séparé'),
  (290, 'outremer.sql § 290', 'om_mayotte_trace', 'Mayotte : 16 cantons, Mamoudzou réunie, une puis deux circonscriptions, 2011-2012'),
  (291, 'outremer.sql § 291', 'om_mayotte_1977_trace', 'Mayotte de 1977 à 2011 : circonscription unique, 17 cantons, Mamoudzou divisée en 1994'),
  (299, 'outremer.sql § 299', 'om_antilles_1881_trace', 'Guadeloupe et Martinique (1881-1946) : deux circonscriptions, ou scrutin de liste'),
  (300, 'outremer.sql § 300', 'om_reunion_1881_trace', 'La Réunion (1881-1946) : deux circonscriptions, ou scrutin de liste ; Sainte-Rose passe de la 2e à la 1re en 1928'),
  (301, 'outremer.sql § 301', 'om_coupe_trace', 'Fort-de-France coupée entre les 2e et 3e circonscriptions (1986-2012), sur le texte de l''atlas'),
  ( 40, 'circo_1986_2012.sql § 40',        'scission_circo_trace',     'comblement de la couche circo'),
  ( 41, 'communes.sql § 41',        'retablissement_trace',     'communes rétablies après Marcellin'),
  ( 42, 'communes.sql § 42',  'rattachement_arriere_trace','Chisa et Butry-sur-Oise'),
  ( 43, 'circo_1986_2012.sql § 43',        'circo_fraction_trace',     'circos des atomes-fractions'),
  ( 44, 'communes.sql § 44',   'absorption_trace',         'Cherré'),
  ( 46, 'communes.sql § 46',        'creation_serie_trace',     'communes nées pendant la série'),
  ( 47, 'circo_1986_2012.sql § 47',            'circo_mere_trace',         'circos par la mère'),
  ( 49, 'circo_1986_2012.sql § 49',    'circo_partage_trace',      'cantons partagés de 1986'),
  ( 50, 'communes.sql § 50',    'noms_perdus_trace',        'noms reconstitués'),
  ( 51, 'circo_1986_2012.sql § 51',  'circo_correctif_trace',    'correctif 1986'),
  ( 52, 'paris.sql § 52',      'paris_circo_trace',        'Paris 1986'),
  ( 53, 'paris.sql § 53',       'paris_geom_trace',         'les 80 quartiers'),
  ( 54, 'paris.sql § 54',      'paris_1815_trace',         'Paris 1815'),
  ( 55, 'paris.sql § 55',     'paris_serie_trace',        'Paris, la série'),
  ( 56, 'paris.sql § 56',      'paris_1876_trace',         'Paris 1876'),
  ( 57, 'paris.sql § 57',      'paris_1848_trace',         'Paris 1848'),
  ( 59, 'recensements.sql § 59',    'c68_trace',                'JALON 1968'),
  ( 59, 'recensements.sql § 59',    'c68_qualite',              'qualité de lecture 1968'),
  ( 60, 'recensements.sql § 60',       'c60_trace',                'Forbach-2'),
  ( 67, 'recensements.sql § 67',     'c67_trace',                'créations 1949-1951'),
  ( 68, 'recensements.sql § 68',    'c54_trace',                'JALON 1954'),
  ( 68, 'recensements.sql § 68',    'c54_qualite',              'qualité de lecture 1954'),
  ( 74, 'seine_idf.sql § 74',         'y67_trace',                'Yvelines 1968'),
  ( 75, 'cantons.sql § 75', 'p75_trace',                'salves 1973 et 1982'),
  ( 75, 'cantons.sql § 75', 'p75_qualite',              'convention de date d''effet'),
  ( 76, 'cantons.sql § 76','p76_trace',          'salves restantes'),
  ( 76, 'cantons.sql § 76','p76_qualite',        'incertitude de série'),
  ( 77, 'cantons.sql § 77',      'p77_trace',                'transferts datés INSEE'),
  ( 77, 'cantons.sql § 77',      'p77_qualite',              ''),
  ( 79, 'trous_reports.sql § 79',   'p79_trace',                'REPORT ARRIÈRE depuis 1999'),
  ( 79, 'trous_reports.sql § 79',   'p79_qualite',              'profondeur et plafond'),
  ( 81, 'trous_reports.sql § 81',     'p81_trace',                'REPORT AVANT depuis 1968'),
  ( 81, 'trous_reports.sql § 81',     'p81_qualite',              'pct_jamais_nommes + dénominateur'),
  ( 82, 'anr.sql § 82',              'a82_trace',                'trame ANR datée'),
  -- `92` complète `39` à l'étage circo : sans lui, une unité reste en `99` et
  -- la Meurthe de 1870 est coupée en deux, cantons dans le 54 et
  -- circonscription dans un 99 sans cantons. Déclaré ici le 6 septembre 2026,
  -- le jour où le fichier a été écrit — une trace qu'on ajoute à l'inventaire
  -- « plus tard » est une trace dont l'absence ne sera jamais remarquée.
  ( 92, 'avant_1945.sql § 92',         'p92_trace',                'la circo de la Meurthe rejoint le 54'),
  -- Les sept témoins que le § 1 ter dénonçait comme orphelins le 6 septembre
  -- 2026. Ils existaient en base et pas dans cet inventaire : le § 1 ne
  -- pouvait donc pas dire qu'ils MANQUAIENT, seulement le § 1 ter qu'ils
  -- étaient là. *Un inventaire qui ignore un fichier ne remarquera jamais son
  -- absence — c'est le § 1 ter qui rattrape le § 1, et il faut le lire.*
  ( 84, 'anr.sql § 84',       'p84_trace',                'trame sans trou ni superposition'),
  ( 85, 'trous_reports.sql § 85',         'p85_trace',                'rend à 38 la fenêtre que 79 occupe'),
  ( 87, 'seine_idf.sql § 87',     'seine_canton_trace',       'quatre communes rendues au jalon 1954'),
  ( 88, 'seine_idf.sql § 88', 'seine_circo_trace',        'la banlieue de la Seine 1945-1967'),
  ( 89, 'seine_idf.sql § 89',   'seine_annexees_trace',     'les onze annexées de 1860'),
  ( 90, 'seine_idf.sql § 90',   'seine_1848_trace',         'la banlieue en 1848'),
  ( 91, 'seine_idf.sql § 91',       'seine_1870_trace',         'la Seine de 1815 à 1870'),
  -- `93` est déclaré le jour où il est écrit, avant d'avoir jamais tourné :
  -- c'est la seule façon que son absence soit un jour remarquée.
  ( 93, 'trous_reports.sql § 93',      'p93_trace',                '1941-1953, entre deux bouts attestés'),
  ( 95, 'trous_reports.sql § 95', 'p95_trace',       '1969-1998, entre deux bouts attestés'),
  ( 96, 'recensements.sql § 96', 'p96_trace',        'jalons 1954 et 1968 : lectures absurdes corrigées ou retirées'),
  ( 97, 'trous_reports.sql § 97', 'p97_trace',  '1941-1967, entre deux bouts attestés'),
  ( 98, 'villes.sql § 98',           'p98_trace',    'villes multicantonales : lignes de coupe et ancres'),
  ( 99, 'anr.sql § 99',      'p99_trace',    'villes découpées dans la partition de 84 (à rejouer après 84)'),
  (101, 'paris.sql § 101', 'p101_trace', 'Paris : fractions de quartier coupé entre deux circonscriptions (avant 98)'),
  (108, 'villes.sql § 108', 'p108_trace', 'Aurillac 1973-1985, Falaise-Nord/Sud rétablis avant 1941, Saint-Flour en continu (avant 98)'),
  (109, 'villes.sql § 109',     'p109_trace',   'Angoulême : deux fractions de 1941 à 1982, noms de 1973 et de 1982 (avant 98)'),
  (139, 'villes.sql § 139', 'p139_trace', 'Toulon-sur-Allier et Yzeure : Moulins-Est 1941-1973, Toulon à Moulins-Sud 1973-1985'),
  (140, 'villes.sql § 140', 'p140_trace', 'Blois 1973-1992 : fractions III, IV, V, noms Blois-I à V, Saint-Claude et Vineuil à Blois-II'),
  (144, 'villes.sql § 144', 'p144_trace', 'villes, cinquième lot de a_inscrire_en_base.md : 122 entrées (après 143)'),
  (145, 'cantons.sql § 145', 'p145_trace', 'correctifs sourcés de RESTE_A_FAIRE.md : Bourg 1985, Han-devant-Pierrepont, 29 trous de 137, Seine-et-Oise 1964-1968, banlieue de Caen 1973-1998 (après 144)'),
  (146, 'circo_1945_1986.sql § 146', 'p146_trace', 'Toulon-Est et Toulon-Ouest dans les circonscriptions de 1958 ; doublons 13413 et 20324 de 82 retirés (après 145)'),
  (147, 'circo_1945_1986.sql § 147', 'p147_trace', 'Jura et Haute-Saône : circonscriptions 1958-1986, 4 unités, 1 176 appartenances (après 146)'),
  (148, 'cantons.sql § 148', 'p148_trace', 'Nord, décret 82-128 du 1982-03-14 au 1994-03-20 : six cantons, 1 unité neuve, 18 rattachements coupés (après 147)'),
  (149, 'circo_1945_1986.sql § 149', 'p149_trace', 'circonscriptions de 1958 confrontées à l''ordonnance 58-945 : 16 cantons reclassés, 46 comblés (après 148)'),
  (150, 'cantons.sql § 150', 'p150_trace', 'Décines-Charpieu, Genas, Jons au canton rhodanien de Meyzieu, 1968-1982 (après 149)'),
  (151, 'circo_1945_1986.sql § 151', 'p151_trace', 'treize circonscriptions de 1958 créées (Bordeaux, Tours, Lille 2e, Strasbourg, Lyon, Vendée 4e) ; 31 poses, 74 reclassements (après 150)'),
  (152, 'villes.sql § 152', 'p152_trace', 'Liévin et sept communes du bassin de Lens sans canton 1941/1955-1968 ; 20 poses (après 151)'),
  (153, 'circo_1945_1986.sql § 153', 'p153_trace', 'Pas-de-Calais 1958 : 62-10, 12, 13@1958 créées ; 167 poses (après 152)'),
  (154, 'circo_1945_1986.sql § 154', 'p154_trace', 'Seine-Maritime 1958 : 76-03, 06, 07@1958 créées ; 55 poses (après 153)'),
  (155, 'circo_1945_1986.sql § 155', 'p155_trace', 'Moselle 1958 : Metz-III en 2e (2 reclassements), Metz-Campagne par rive, Forbach 1955-1985 ; 60 poses (après 154)'),
  (156, 'circo_1945_1986.sql § 156', 'p156_trace', '44, 68, 90, 13 en 1958 : 44-01, 44-02, 68-04, 90-01@1958 créées ; 63 poses, 32 reclassements (après 155)'),
  (157, 'trous_reports.sql § 157', 'p157_trace', 'trous de la passe c54 1955-1968 : 4 cantons sûrs, circonscription du canton de 1954 ; 71 poses (après 156)'),
  (158, 'circo_1945_1986.sql § 158', 'p158_trace', 'derniers restes lisibles de 58-945 (71, 81, 20, 69, 38, Brest, Aix-les-Bains, Annecy) ; 2 reclassements (après 157)'),
  (159, 'circo_1945_1986.sql § 159', 'p159_trace', 'comblement national par la circonscription unique de la commune ; 281 poses (après 158)'),
  (160, 'circo_1945_1986.sql § 160', 'p160_trace', 'fractions de ville d avant 1973 par leur canton de 1958 ; 18 poses (après 159)'),
  (161, 'circo_1945_1986.sql § 161', 'p161_trace', 'Isère/Rhône 1973 (loi 72-522), Corse 1978 (loi de 1975) ; 8 unités créées, 448 poses, 3 reports (après 160)'),
  (162, 'paris.sql § 162', 'p162_trace', 'Paris : 5 cantons de quartier entier retirés (doublons des fractions), Épinettes en #24 (après 161)'),
  (163, 'circo_1945_1986.sql § 163', 'p163_trace', 'fractions de ville post-1958 par recoupement avec la coupe de 1958, seuil 90 % (après 162)'),
  (164, 'villes.sql § 164', 'p164_trace', 'Grenoble IV-VI hors de la 5e (voisinage, à confirmer), #3815 nettoyé ; Senneville-sur-Fécamp Valmont puis Fécamp (après 163)'),
  (168, 'avant_1945.sql § 168', 'p168_trace', 'Sébrazac 1815-1870 et Sébazac 1815-1820, muets avant 1870 ; 9 poses'),
  (169, 'anr.sql § 169', 'p169_trace', 'Druelle et Combrimont avant leur naissance ANR, successeurs de communes sans atome ; 10 poses (après 168)'),
  (175, 'villes.sql § 175', 'p175_trace', 'Villejuif, Fontenay, Vincennes 1976-1985 (décret 76-77) ; C94-Vincennes-Fontenay-Sud et 5 fractions créées, 9 poses, 2 noms de 9430 (avant 98)'),
  (185, 'cantons.sql § 185', 'p185_trace', 'Coudoux dans Berre-l''Etang 1973-1992 et la 10e de 1958 jusqu''en 1986 ; 2 poses dans des trous'),
  (186, 'marseille.sql § 186', 'p186_trace', 'circo des six cantons de Marseille 1831-1870 sur les plans de la ville ; 10 rattachements de 106 reclasses'),
  (189, 'marseille.sql § 189', 'p189_trace', 'Marseille 1958-1986 : 8 fractions de circo 21387#58-*, 6 unites, 8 rattachements ; lignes de niveau circo dans coupes_ville_circo.csv'),
  (190, 'marseille.sql § 190', 'p190_trace', 'Marseille 1986-2012 : 8 fractions de circo 21387#86-*, 8 rattachements ; 9 rattachements d''arrondissement de 28 retires (p190_retire)'),
  (191, 'marseille.sql § 191', 'p191_trace', 'Marseille 2012 : 7 fractions de circo 21387#12-*, 7 rattachements ; 11 rattachements d''arrondissement de 27 retires (p191_retire)'),
  (193, 'marseille.sql § 193', 'p193_trace', 'Aix-en-Provence 2012 : 2 fractions de circo 320#12-11 et 320#12-14, 2 rattachements ; 2 rattachements de 320#1302 et 320#1347 de 27 retires (p193_retire)'),
  (194, 'marseille.sql § 194', 'p194_trace', 'Marseille 1973-1982 (decret 73-812) : 20 unites C13-Marseille-I a XX, 20 fractions 21387#73-*, 20 rattachements ; Allauch et Plan-de-Cuques de 1324 a 1335 (1973-1992), nom de 1335 des 1973'),
  (195, 'marseille.sql § 195', 'p195_trace', 'Marseille 1982-2004 (decret 82-119) : 18 unites de 194 reprises, 4 unites XIV-A, XIV-B, XX-A, XX-B et 4 fractions 21387#82-*, 22 rattachements ; 1399 et ses 16 arrondissements commencent en 2004'),
  (196, 'marseille.sql § 196', 'p196_trace', 'Marseille 2004-2013 (decret 2003-156) : 25 unites C13-Marseille-<nom>, 25 fractions 21387#04-<code INSEE>, 25 rattachements ; 1399 retire (16 rattachements et son nom, gardes dans la trace)'),
  (197, 'cantons.sql § 197', 'p197_trace', 'etang de Berre dans plan_eau : la partition (84 § e) ne le comble plus a Berre-l''Etang de 1992 a 2012 ; 1 plan d''eau, aucune donnee de rattachement'),
  (198, 'avant_1945.sql § 198', 'p198_trace', 'canton de Saint-Pierre (d''Oleron) dans U1703@1928 (Marennes) et non U1702@1928 (La Rochelle), comme en 1815 ; 4 rattachements reclasses'),
  (199, 'marseille.sql § 199', 'p199_trace', 'Marseille 1876-1885 : 4 fractions de circo 21387#76-*, unites U1304@1876 et U1306@1876, 4 rattachements ; rattachement de 21387 a U1380@1876 retire (p199_retire)'),
  (200, 'marseille.sql § 200', 'p200_trace', 'Marseille 1889-1902 : 5 fractions de circo 21387#89-*, unites U1304@1889 a U1306@1889, 5 rattachements ; rattachement de 21387 a U1380@1889 retire (p200_retire)'),
  (201, 'marseille.sql § 201', 'p201_trace', 'Marseille 1902-1919 : 6 fractions de circo 21387#02-*, unites U1304, U1305, U1306 et U1308@1902, 6 rattachements ; rattachement de 21387 a U1380@1902 retire ; Allauch et Plan-de-Cuques passes de U1381 a U1307@1902 (p201_retire)'),
  (202, 'marseille.sql § 202', 'p202_trace', 'Marseille 1928-1940 : 8 fractions de circo 21387#28-*, unites U1304 a U1307 et U1310@1928, 8 rattachements ; rattachement de 21387 a U1380@1928 retire ; Allauch et Plan-de-Cuques passes de U1381 a U1308@1928 (p202_retire)'),
  (203, 'lyon.sql § 203', 'p203_trace', 'Lyon 1852-1863 : 2 fractions de circo 20464#52-1 et 20464#52-2, 4 rattachements ; 18 rattachements de circo des fractions cantonales 20464#69.. retires (p203_retire)'),
  (204, 'lyon.sql § 204', 'p204_trace', 'Lyon 1815-1973 : Vaise (38585), La Guillotiere (16440), La Croix-Rousse (11174#6913, #6914) avant 1852 ; 4 unites (C69-La-Guillotiere, C69-Lyon-13, 69-02 et 69-03@1831), 6 atomes, 37 rattachements ; 28 modifies (p204_modif), 9 retires (p204_retire)'),
  (205, 'lyon.sql § 205', 'p205_trace', 'Lyon 1973-1999 : 13 fractions cantonales prolongees au 1999-01-01, circos 69-01 a 69-05@1973 au 1986-11-24 ; 26 rattachements, 1 nom (C69-Lyon-13)'),
  (206, 'lyon.sql § 206', 'p206_trace', 'Lyon circos 1986-2012 : 4 fractions 20464#86-1 a #86-4, 4 rattachements ; 5 rattachements d''arrondissement retires (p206_retire)'),
  (207, 'lyon.sql § 207', 'p207_trace', 'Lyon circos 1863-1870 : 8 rattachements de fractions cantonales changent d''unite (p207_modif), unite 69-02@1869 creee'),
  (208, 'seine_idf.sql § 208', 'p208_trace', 'Seine 1945-1958 : V1945_1958#1 a #3 renommees de Paris en Seine (3 unit, 3 unit_version), ancien nom dans la trace'),
  (209, 'circo_1945_1986.sql § 209', 'p209_trace', 'liste departementale 1945-1958 sur les cantons poses apres 142 : 73 rattachements, 59 atomes, 29 departements (Indre 19)'),
  (210, 'cantons.sql § 210', 'p210_trace', 'Saint-Lucien (76601, atome 33057) : canton 7601 1955-1973, circos L7601@1945 et 76-10@1958 ; 3 rattachements'),
  (211, 'cantons.sql § 211', 'p211_trace', 'trous de canton 1941-1968 combles par les decrets des notes du recensement de 1954 : 27 atomes, 51 cantons, 60 circos'),
  (212, 'circo_1945_1986.sql § 212', 'p212_trace', 'departements divises 1945-1958, loi 46-2151 tableau 1 (circo/liste_1945_divisions.csv) : 13 et 62, 69, 76, 78 en 2, 59 en 3 ; 7 unites creees, 2310 rattachements changes d''unite'),
  (213, 'cantons.sql § 213', 'p213_trace', 'Bue (6209) et Essey-les-Ponts (13094) 1941-1968, Sebrazac (35797) 1870-1882 : 3 cantons, 6 circos'),
  (214, 'cantons.sql § 214', 'p214_trace', 'trous de canton 1941-1998 fermes par les decrets du disque : 95 rattachements, 75 communes'),
  (216, 'cantons.sql § 216', 'p216_trace', 'trous de canton 1941-1998 : recensements de 1954 et 1968 relus a l''image, tables du JO, decrets, communes retablies, Hautmont 1958, Le Quesnoy-Ouest an X, Rennes et Brest, Mezidon 85-144, villes coupees (Pau, Amiens, Brest, Annecy 1941-1973 ; Seine-et-Oise et Villeurbanne 1964 ; Versailles 1964-1994 ; Le Mans 1967-1982 ; Joue 1982) : 231 rattachements, 148 communes, 7 fractions creees (par le seul paragraphe 0, -v atomes=1, joue avant 98 : ancres de Sarcelles 1964), 55 jalons et 9 circos corriges, 30 lignes coupees ; Le Mans a deux niveaux 1967-1986 (3 fractions de circonscription c58), Versailles-Ouest en 1re circonscription 1986-1992, Vierzon 1886 (39852 : canton et liste du Cher), Saint-Victor-sur-Loire dans Saint-Etienne 1969-1973 (31635#4208, Firminy, 4e)'),
  (217, 'trous_reports.sql § 217', 'p217_trace', 'circonscriptions des villes coupees reportees de la veille jusqu''en 1986 : Bordeaux et Montpellier 1973, Clermont-Ferrand 1982, Saint-Etienne 1973 avec Saint-Victor-sur-Loire en 4e (24 fractions de circonscription c58, creees par le paragraphe 0 avant 98 ; lignes 33063-c58, 34172-c58, 42218-c58, 63113-c58) ; Alleyras, Forbach, Adelans en 2012 ; Toulon, Limoges (et Beaune-les-Mines), Nice 1958-1986, Roubaix 1986-2012, Boulogne-Billancourt 1986-2013 sur les plans de Gaudillere, Strasbourg 1958-1986 ; Toulouse IX (canal du Midi) et Courbevoie-Sud en 2012, ordonnance 2009-935 (21 decembre) ; lot 2 du 22 decembre : Reims, Chalon, Versailles 1964-1968, Metz, Perpignan, Rouen, Montauban, Poitiers, Lisieux 1985, Le Havre 1964, Rennes et Chambery 1973, Angers 1964'),
  (218, 'cantons.sql § 218', 'p218_trace', 'la Corse de 1973 a 1976 sous le code 20 : les douze cantons du decret 73-825 (Ajaccio-I a V, Bastia-I a V, Tallano-Scopamene, Figari) en 20NN jusqu''au partage, 2063 a 2070 crees ; Bonifacio 2007 > 2A07 en 1976 et 20-03@1958 > 2A-02@1978 en 1978 ; Chisa dans Prunelli-di-Fiumorbo 1973-1982 ; noms de 1973 sur seize cantons renommes (p218_avant garde les valeurs d''origine)'),
  (219, 'villes.sql § 219', 'p219_trace', 'Nantes 1968-1973 : double compte 12140 / 24557 tranche pour 24557 (Adrien, 20 decembre 2026) ; rattachements canton et circo de 12140#4421 a #4426 retires sur la fenetre'),
  (220, 'villes.sql § 220', 'p220_trace', 'Val-de-Marne 1976-1985 : circonscription de 1967 de la ville entiere sur six fractions de 1976 (Vincennes, Fontenay, Villejuif ; regle, a valider par Adrien) et sur Villeneuve-Saint-Georges et Alfortville entieres ; dix circonscriptions de fractions de 1985 ramenees au debut de leur canton ; geometrie de 40749#9430'),
  (221, 'villes.sql § 221', 'p221_trace', 'douze villes coupees (Carcassonne, Lisieux, Brest, Cherbourg, Bethune, Boulogne-sur-Mer, Albi, Castres, Hyeres, Auxerre, Colombes, Argenteuil) : circonscription d''une fraction ramenee a son premier canton, 19 lignes ; Rennes exclue, Toulon par 223'),
  (222, 'villes.sql § 222', 'p222_trace', 'Thonon-les-Bains 1986-1998, Corbeil-Essonnes, Evry, Massy, Savigny-sur-Orge, Garges-les-Gonesse, Cergy 1976-1985, Sarcelles 1968-1976 : circonscription passee des fractions sans canton a l''atome entier'),
  (223, 'villes.sql § 223', 'p223_trace', 'Toulon 1973-1998 : cantons I, II, VI a IX (37812#8327, #8328, #8332 a #8335) selon le decret 73-771, lignes et ancres deja posees'),
  (224, 'villes.sql § 224', 'p224_trace', 'cantons manquants des fractions decoupees en decembre 2026 : 44 cantons et 7 circonscriptions (Poitiers, Montauban, Perpignan, Rouen, Le Havre, Reims, Metz, Chalon, Strasbourg, Nice, Brest, Amiens), 9 lignes retirees ; Toulon 1964 et Pau 1968 de cote, faute de source'),
  (225, 'villes.sql § 225', 'p225_trace', 'Le Havre-Est au 21 mai 1864, Lomme dans Lille au 2000-01-01, Douai-Nord-Est au 1994-03-20, Lyon entier de 1954 retire, Montauban 1992 : 13 rattachements'),
  (226, 'cantons.sql § 226', 'p226_trace', 'erreurs de canton d''avant 1955 : Quesnoy-Ouest rural 1815-1941, Jeumont et Marpent 1910, Blonville et Tourgeville 1941-1949, cinq dates de 1948-1953, Yves, Camon, Congerville, Maincourt ; circonscriptions de Laval et Mayenne 1815-1870, Saint-Fons 1881 : 30 lignes creees, 39 modifiees (p226_avant)'),
  (227, 'cantons.sql § 227', 'p227_trace', 'cantons de la Seine 1815-1870, arrete du 24 fructidor an IX : huit cantons de banlieue avec les onze annexees, douze cantons de Paris jusqu''en 1863 (C75-NN@1815), vingt ensuite ; 212 rattachements, 12 unites, 41 noms'),
  (228, 'cantons.sql § 228', 'p228_trace', 'la Moselle francaise 1815-1870 : 27 cantons et 21 circonscriptions, 4350 rattachements ; les noms de 1870 sont dans unit_version, pas dans unit'),
  (229, 'cantons.sql § 229', 'p229_trace', 'derniers trous de canton d''avant 1870 : Villeurbanne, Bron, Vaulx-en-Velin et Venissieux en Isere jusqu''en 1852 (liste de l''Isere en 1848, et non du Rhone), Montbeliard et Audincourt 1816-1820, L''Aubepin et Belmontet 1815-1870, Les Roches-Premarie 1815-1819 ; 78 lignes creees, 4 modifiees (p229_avant)'),
  (231, 'villes.sql § 231', 'p231_trace', 'Rennes 1973-1992, Brest IV VI VII VIII 1973-1992, Chambery-Sud-Ouest 1973-1985, Belfort-Nord et -Ouest 1968-1982, Chartres-Nord-Ouest 1973-1982 (porte par 2830, sept communes), Caen-IV sans la ville, Idron et la fraction de Sendets : 36 rattachements, 29 noms dates'),
  (237, 'villes.sql § 237', 'p237_trace', 'Angers 1964-1973 (Est = 4903, Sud = 4937, trois communes), Feytiat 1968-1973 a Limoges-Sud, Lievin-Nord-Ouest jusqu en 1975, rive droite de Bordeaux a Cenon 1815-1864 (fraction 4923#3319, creee par -v atomes=1 avant 98)'),
  (235, 'cantons.sql § 235', 'p235_trace', 'Saint-Hubert (Moselle, atome 40447) : canton de Vigy et circonscriptions, 1815-1870'),
  (236, 'cantons.sql § 236', 'p236_trace', 'Noms de canton donnés par un décret avant 1999 (Wittenheim, Oyonnax-Nord…)'),
  (238, 'cantons.sql § 238', 'p238_trace', 'Montaïn, Torcy-en-Valois, Houat, Hœdic, L''Horme, Les Quatre-Routes : canton et circonscriptions de la commune qui les contient, avant leur création'),
  (241, 'cantons.sql § 241', 'p241_trace', 'Vendée avant la loi du 21 juillet 1824 : seize communes dans leur ancien canton, collèges de 1815 sur les arrondissements d''alors'),
  (234, 'cantons.sql § 234', 'p234_trace', 'communes sans canton sur la carte, 1968-1992 : Pont-Péan, Les Ulis, sept de Haute-Marne, Rosoy, Aschbach, Desseling, Le Mesnil-Ozenne ; Sérézin au Rhône dès 1968'),
  (232, 'cantons.sql § 232', 'p232_trace', 'communes rattachées en double de leurs fractions : 32 lignes retirées (fausses fractions de 1954 et 1968, Lens 1954), 11 circonscriptions de fraction raccourcies (1986)'),
  (233, 'avant_1945.sql § 233', 'p233_trace', 'Rennes 1928-1940 : quatre communes de Rennes-Sud-Est dans Rennes-2, deux de Rennes-Nord-Ouest dans Rennes-1 (circonscriptions posees avant que 114 corrige les cantons)'),
  (239, 'avant_1945.sql § 239', 'p239_trace', 'Lens 1902-1910 : ville coupee entre Bethune-2 et Bethune-3 des 1902, Loos-en-Gohelle en Bethune-2'),
  (240, 'avant_1945.sql § 240', 'p240_trace', 'arrondissement de Grasse dans le Var, 1815-1863 : cantons et circonscriptions'),
  (254, 'avant_1945.sql § 254', 'p254_trace', 'Savoie et Haute-Savoie en 1860 : les dix-huit collèges sardes de mars 1860 ; les circonscriptions françaises partent de 1861'),
  (258, 'avant_1945.sql § 258', 'p258_trace', 'canton de Montbazon (3714) dans la 2e d''Indre-et-Loire, 1852-1869, au lieu de la 3e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (261, 'avant_1945.sql § 261', 'p261_trace', 'canton de Castelmoron-sur-Lot (4708) dans la 3e du Lot-et-Garonne, 1831-1848, au lieu de la 5e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (264, 'avant_1945.sql § 264', 'p264_trace', 'canton de Grand-Champ (5610) dans la 2e du Morbihan, 1831-1848, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (271, 'avant_1945.sql § 271', 'p271_trace', 'canton d''Albert (8006) dans la 5e de la Somme, 1852-1857, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (272, 'avant_1945.sql § 272', 'p272_trace', 'cantons cédés en 1815 (08 57 59 67) commune par commune : 420 atomes au lieu de 23'),
  (273, 'avant_1945.sql § 273', 'p273_trace', 'canton de Blanquefort (3306) dans la 2e de la Gironde, 1852-1857, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (274, 'avant_1945.sql § 274', 'p274_trace', 'canton de Noailles (6028) dans la 1re de l''Oise, 1863-1869, au lieu de la 2e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (275, 'avant_1945.sql § 275', 'p275_trace', 'canton de Noailles (6028) dans la 1re de l''Oise, 1869-1870, au lieu de la 2e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (276, 'avant_1945.sql § 276', 'p276_trace', 'canton de Dannemarie (6805) dans la 3e du Haut-Rhin, 1863-1869, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (277, 'avant_1945.sql § 277', 'p277_trace', 'canton de Tarare (6929) dans la 4e du Rhône, 1852-1857, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (278, 'avant_1945.sql § 278', 'p278_trace', 'canton de Tarare (6929) dans la 4e du Rhône, 1857-1863, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (279, 'avant_1945.sql § 279', 'p279_trace', 'Villeurbanne, Bron, Vaulx-en-Velin et Vénissieux dans la 4e de l''Isère, 1852-1857, au lieu de la 3e du Rhône'),
  (280, 'avant_1945.sql § 280', 'p280_trace', 'canton d''Issy-l''Évêque (7122) dans la 3e de Saône-et-Loire, 1863-1870, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (281, 'avant_1945.sql § 281', 'p281_trace', 'canton de Marolles-les-Braults (7222) dans la 7e de la Sarthe, 1831-1848, au lieu de la 6e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (282, 'avant_1945.sql § 282', 'p282_trace', 'canton de Le Mans-2 (7220) dans la 2e de la Sarthe, 1831-1848, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (283, 'avant_1945.sql § 283', 'p283_trace', 'cantons de La Suze-sur-Sarthe et Écommoy (7231, 7209) dans la 3e de la Sarthe, 1831-1848, au lieu de la 2e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (284, 'avant_1945.sql § 284', 'p284_trace', 'cantons de Ballon et Marolles-les-Braults (7201, 7222) dans la 1re de la Sarthe, 1852-1870, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (266, 'avant_1945.sql § 266', 'p266_trace', 'cantons cédés en 1815 (08 57 59 67) : anciennes communes des cadastres belge et allemands au lieu du croquis de l''atlas ; Solre-le-Château ajouté'),
  (267, 'avant_1945.sql § 267', 'p267_trace', 'cantons de Montbéliard et d''Audincourt dans le Haut-Rhin, collège de Belfort, 1815 ; au Doubs depuis la loi du 9 janvier 1816'),
  (268, 'avant_1945.sql § 268', 'p268_trace', '1er canton de Lyon (6911, La Guillotière comprise) dans la 2e du Rhône, 1820-1831, au lieu de la 1re ; vide après un rebuild, 106 et 204 étant corrigés'),
  (269, 'avant_1945.sql § 269', 'p269_trace', 'canton de Louhans (7123) dans la 1re de Saône-et-Loire, 1820-1831, au lieu de la 2e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (270, 'avant_1945.sql § 270', 'p270_trace', 'Seine-et-Marne 1820-1831 : 1re au nord, 2e à l''est, 3e à l''ouest avec Tournan et Brie-Comte-Robert ; vide après un rebuild, 106 lisant la composition corrigée'),
  (265, 'anr.sql § 265', 'p265_trace', 'Beauvais avant 1943 : contour de l''ancienne commune (variante ANR 1943_0B), Notre-Dame-du-Thil réduite d''autant'),
  (259, 'avant_1945.sql § 259', 'p259_trace', 'Loire : canton de Saint-Héand (4228) dans la 1re, 1869-1870 ; Rochetaillée et Terrenoire dans Saint-Étienne-2, 1876-1885 et 1889-1893, la ville seule en Saint-Étienne-1'),
  (252, 'avant_1945.sql § 252', 'p252_trace', 'canton de Briec (2906) dans la 4e du Finistère, 1820-1831, au lieu de la 3e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (253, 'avant_1945.sql § 253', 'p253_trace', 'canton de Saujon (1736) dans Saintes (U1706@1928) et non Marennes, 1928-1940 : loi du 21 juillet 1927, 14 rattachements'),
  (257, 'avant_1945.sql § 257', 'p257_trace', 'Bordeaux 1928-1940 : le 5e canton partagé par la rue Sainte-Catherine entre Bordeaux-2 et Bordeaux-3 ; quatre fractions 4923#c28-*'),
  (260, 'avant_1945.sql § 260', 'p260_trace', 'Saint-Étienne 1928-1940 : le 1er bureau du canton Sud-Ouest en Saint-Étienne-3 ; trois fractions 31635#c28-*'),
  (286, 'avant_1945.sql § 286', 'p286_trace', 'canton de Cologne (3205) dans la 4e du Gers, 1831-1848, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (287, 'avant_1945.sql § 287', 'p287_trace', 'cantons de Brie-Comte-Robert et Tournan-en-Brie (7702, 7728) dans la 1re de Seine-et-Marne, 1852-1863, au lieu de la 3e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (288, 'avant_1945.sql § 288', 'p288_trace', 'canton de Marly-le-Roi (7824) dans le collège de Versailles, 1815-1820, au lieu d''un « Versailles-3 » qui n''existait pas ; vide après un rebuild, 106 lisant la composition corrigée'),
  (289, 'avant_1945.sql § 289', 'p289_trace', 'canton de Marly-le-Roi (7824) dans la 4e de Seine-et-Oise, 1820-1831, et la 2e, 1831-1848, au lieu d''un « Versailles-3 » qui n''existait pas ; vide après un rebuild, 106 lisant la composition corrigée'),
  (292, 'avant_1945.sql § 292', 'p292_trace', 'Somme, 1857-1863 : Gamaches, Hallencourt et Moyenneville dans la 1re, Albert dans la 5e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (293, 'avant_1945.sql § 293', 'p293_trace', 'Somme, 1863-1870 : Gamaches, Hallencourt et Moyenneville dans la 1re ; en 1863-1869, Albert dans la 5e et Conty dans la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (294, 'avant_1945.sql § 294', 'p294_trace', 'Toulon 1928-1940 en trois circonscriptions, le 1er canton partagé entre la 1re et la 2e ; fractions créées avant 98'),
  (295, 'avant_1945.sql § 295', 'p295_trace', 'Vaucluse, 1820-1831 : la 1re au sud, la 2e au nord ; vide après un rebuild, 106 lisant la composition corrigée'),
  (296, 'avant_1945.sql § 296', 'p296_trace', 'Vendée, 1815-1820 : Rocheservière et Le Poiré-sur-Vie dans le collège de Napoléon ; vide après un rebuild, 106 lisant la composition corrigée'),
  (297, 'avant_1945.sql § 297', 'p297_trace', '1831-1848 : 23 circonscriptions nommées passent aux numéros de l''atlas (77, 79, 84, 86, 89) ; vide après un rebuild, 106 lisant la composition corrigée'),
  (303, 'circo_1945_1986.sql § 303', 'p303_trace', 'Gironde en deux circonscriptions, 1951-1958 (circo/liste_1951_divisions.csv)'),
  (298, 'avant_1945.sql § 298', 'p298_trace', 'Yonne, 1820-1831 : la 1re au nord, la 2e au milieu ; vide après un rebuild, 106 lisant la composition corrigée'),
  (304, 'avant_1945.sql § 304', 'p304_trace', 'canton du Grand-Lemps (3811) dans la 3e de l''Isère, 1869-1870, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (305, 'avant_1945.sql § 305', 'p305_trace', 'canton de Metz-2 (5718) dans la 1re de la Moselle, 1831-1848, au lieu de la 2e ; vide après un rebuild, 228 lisant la composition corrigée'),
  (306, 'avant_1945.sql § 306', 'p306_trace', 'canton de Schiltigheim (6722) dans la 3e du Bas-Rhin, 1820-1831, au lieu de la 4e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (309, 'avant_1945.sql § 309', 'p309_trace', 'Savoie et Haute-Savoie en 1860 : les 51 mandements sardes ; les cantons français partent de 1861'),
  (307, 'avant_1945.sql § 307', 'p307_trace', 'Mont-Blanc en 1815 (département « MB », 3 collèges, 20 cantons) et Savoie sarde 1848-1860 (22 collèges, 51 mandements) ; circo/savoie_avant_1860.csv'),
  (308, 'avant_1945.sql § 308', 'p308_trace', 'canton de Vaugneray (6931) dans la 3e du Rhône, 1869-1870, au lieu de la 1re ; vide après un rebuild, 106 lisant la composition corrigée'),
  (285, 'avant_1945.sql § 285', 'p285_trace', 'Le Havre 1928-1940 : la commune coupée entre Le Havre-1 (unité créée) et Le Havre-2, le 4e canton partagé ; deux fractions 16833#c28-*'),
  (251, 'avant_1945.sql § 251', 'p251_trace', 'île d''Oléron (cantons 1706 et 1731) à La Rochelle puis dans la 1re, 1815-1831, au lieu de Marennes et de la 2e ; vide après un rebuild, 106 lisant la composition corrigée'),
  (249, 'avant_1945.sql § 249', 'p249_trace', 'Lisieux 1919-1924 : Lisieux-1 en Calvados-1, Lisieux-2 en Calvados-2, au lieu de l''unité fictive L1480@1919'),
  (247, 'avant_1945.sql § 247', 'p247_trace', 'comté de Nice en 1860 : les quatre collèges sardes de mars 1860 (Utelle, Sospel, Nice-2, Nice 1-2) ; Grasse et la circonscription unique partent de 1861'),
  (246, 'villes.sql § 246', 'p246_trace', 'Montreuil en trois cantons, 1968-1976 (décret 67-591) : 9317, 9316 et la part du canton de Romainville (23806#9325)'),
  (262, 'cantons.sql § 262', 'p262_trace', 'Lisieux-III né en 1992 et non en 1985 (loi 86-1197) ; Le Muy et Saint-Raphaël dès 1973 ; Allauch dans la 3e de 1831 ; Allauch 1973-1992 et Le Mesnil-Ozenne 1984-1999 rendus à la chaîne'),
  (263, 'cantons.sql § 263', 'p263_trace', 'Mareuil-le-Port (51) : canton de Châtillon jusqu''en 1824, collège de Reims en 1815, 3e circonscription de 1820 à 1831'),
  (256, 'cantons.sql § 256', 'p256_trace', 'Rivière à Chinon et Brouennes à Stenay, 1969-1973 ; Brindas à Vaugneray, 1968-1973 ; La Vaivre (70512) à Saint-Loup, 1973-1985 ; Notre-Dame-du-Pé à Sablé, 1982-1999 ; les deux Saint-Rémy des Yvelines, 1976-1994 : sept lignes de canton, une coupée (p256_coupe)'),
  (245, 'cantons.sql § 245', 'p245_trace', 'cantons d''Échirolles (3854) et de Saint-Martin-d''Hères (3852), 1973-1985 : huit communes, décret 73-766'),
  (244, 'cantons.sql § 244', 'p244_retire', 'cinq fractions fantômes du recensement de 1968 (Fougères, Lille, Arras, Montauban, Belfort) : numéro de canton mal lu, quinze lignes retirées'),
  (243, 'circo_1986_2012.sql § 243', 'p243_trace', 'circonscriptions partagees de 2012 : Metz, Strasbourg, Lyon, Saint-Priest, Paris (quartiers prolonges jusqu en 2012, quinze coupes)'),
  (242, 'avant_1945.sql § 242', 'p242_trace', 'Saint-Dié divisée par la Meurthe, 1881-1885 et 1889-1919 : circonscriptions'),
  (230, 'cantons.sql § 230', 'p230_trace', 'Mulhouse-Nord et -Sud 1941-1958 (24395#6816, #6817), Calais-Nord-Ouest et -Sud-Est 1941-1968 (34088#6215, #6216), listes de 1945 : 10 rattachements'),
  (215, 'trous_reports.sql § 215', 'p215_trace', 'circonscriptions des trous : circo unanime du canton, liste du departement, liste unanime des cantons voisins du trou (departement divise), ou circonscription gardee (memes bords, ou regime de 1958), aussi pour les fractions ; Cappelle-la-Grande et Saint-Pol-sur-Mer 1986 (loi 86-1197, 12e du Nord)'),
  -- Déclarée après coup : elle existait en base sans figurer ici, et le § 1 ter
  -- la signalait comme orpheline à chaque passage.
  ( 95, 'trous_reports.sql § 95', 'p95_qualite', 'fondement et profondeur de 95'),
  -- `p97_qualite` porte le `membership_id` de chaque ligne posée par `97`.
  -- C'est elle qui a permis de reconstruire `p97_trace` le 23 septembre 2026,
  -- après qu'un fichier écrit sous le même numéro l'eut vidée. Une table de
  -- qualité qui porte la clé de pose vaut sauvegarde de la trace : la déclarer
  -- ici, c'est s'assurer qu'on remarquera sa disparition à elle aussi.
  ( 97, 'trous_reports.sql § 97', 'p97_qualite', 'fondement de 97, et filet de sa trace'),
  ( 93, 'trous_reports.sql § 93',      'p93_qualite',              'fondement, appariement, chrono_trouee');

UPDATE attendu SET hors_chaine = true WHERE temoin IN (
    'p85_trace',              -- 85 : n'existe que parce que 79 a été joué hors ordre
    'circo_fraction_trace',   -- 43 : exclu de la chaîne EXPRÈS (voir son en-tête)
    'marseille_trace',        -- 32 : attend le géoréférencement, chantier ouvert
    'encodage_trace',         -- 37 : n'écrit sa trace que sous -v appliquer=1
    'noms_perdus_trace');     -- 50 : idem

CREATE TEMP TABLE constate (temoin text PRIMARY KEY, lignes bigint, dernier timestamptz);

-- Le compte se fait en SQL dynamique, et ce n'est pas un raffinement :
-- PostgreSQL résout les relations à l'ANALYSE de la requête. Un
-- `CASE WHEN to_regclass(...) IS NULL THEN 0 ELSE (SELECT count(*) FROM t) END`
-- échoue à la compilation si `t` n'existe pas — c'est exactement le défaut que
-- le banc de `83` a trouvé le 1er septembre 2026. Un garde-fou évalué à
-- l'exécution ne protège pas d'une erreur d'analyse.
DO $$
DECLARE r record; n bigint; d timestamptz;
BEGIN
  FOR r IN SELECT DISTINCT a.temoin FROM attendu a
           WHERE to_regclass('histgis.' || quote_ident(a.temoin)) IS NOT NULL
  LOOP
    EXECUTE format('SELECT count(*) FROM histgis.%I', r.temoin) INTO n;
    d := NULL;
    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'histgis'
                  AND table_name   = r.temoin
                  AND column_name  = 'pose') THEN
      EXECUTE format('SELECT max(pose) FROM histgis.%I', r.temoin) INTO d;
    END IF;
    INSERT INTO constate VALUES (r.temoin, n, d);
  END LOOP;
END $$;

SELECT a.rang AS "#",
       a.fichier,
       a.temoin,
       CASE WHEN c.temoin IS NULL AND a.hors_chaine THEN 'absente — NORMAL, voir § 4'
            WHEN c.temoin IS NULL                    THEN 'ABSENTE — jamais joué'
            WHEN c.lignes = 0 AND a.hors_chaine      THEN 'vide — rien à corriger ?, voir § 4'
            WHEN c.lignes = 0                        THEN 'vide — joué puis défait ?'
            ELSE                                          'présente'
       END                              AS verdict,
       c.lignes,
       c.dernier                        AS dernier_passage,
       a.role
FROM   attendu a
LEFT   JOIN constate c ON c.temoin = a.temoin
ORDER  BY a.rang, a.temoin;

\echo ''
\echo '-- 1 bis. Le résumé : combien de fichiers manquent à l''appel'

SELECT count(*) FILTER (WHERE c.temoin IS NOT NULL AND c.lignes > 0)     AS passes,
       count(*) FILTER (WHERE c.temoin IS NOT NULL AND c.lignes = 0
                          AND NOT a.hors_chaine)                        AS vides,
       count(*) FILTER (WHERE c.temoin IS NULL AND NOT a.hors_chaine)   AS absentes,
       count(*) FILTER (WHERE a.hors_chaine AND (c.temoin IS NULL
                                              OR c.lignes = 0))         AS hors_chaine,
       count(*)                                                         AS attendues
FROM   attendu a LEFT JOIN constate c ON c.temoin = a.temoin;

\echo ''
\echo '-- 1 ter. Les traces présentes en base et ABSENTES de l''inventaire'
\echo '--        (un fichier ajouté depuis, dont ce diagnostic ignore l''existence)'

SELECT c.relname AS temoin_orphelin
FROM   pg_class c JOIN pg_namespace ns ON ns.oid = c.relnamespace
WHERE  ns.nspname = 'histgis' AND c.relkind = 'r'
  AND (c.relname LIKE '%\_trace' OR c.relname LIKE '%\_qualite')
  AND  c.relname NOT IN (SELECT temoin FROM attendu)
ORDER  BY 1;

\echo ''
\echo '==========================================================='
\echo '-- 2. 38 et 39 lus par leur EFFET — seconde lecture, indépendante'
\echo '--    de leur trace. Ceci n''est pas une preuve de passage : voir'
\echo '--    l''en-tête. Un état conforme sans trace = joués avant le'
\echo '--    2 septembre 2026 ; les rejouer réconcilie les deux lectures.'
\echo '==========================================================='

\echo ''
\echo '-- 2 a. avant_1945.sql § 39 : le département 99 doit avoir disparu'

SELECT count(*) FILTER (WHERE dep = '99')            AS cantons_en_99,
       count(*) FILTER (WHERE dep = '54')            AS cantons_en_54,
       CASE WHEN count(*) FILTER (WHERE dep = '99') = 0
              AND count(*) FILTER (WHERE dep = '54') >= 73
            THEN 'état conforme — 39 a probablement été joué'
            WHEN count(*) FILTER (WHERE dep = '99') > 0
            THEN 'NON APPLIQUÉ — psql -d histgis -v etape=39 -f sql/avant_1945.sql'
            ELSE 'état inattendu, à regarder à la main'
       END                                           AS verdict
FROM   unit WHERE niveau = 'canton';

\echo ''
\echo '-- 2 b. 39 : la recette qui compte vraiment — aucun atome dans deux'
\echo '--       cantons du 54 à la même date (le risque du renumérotage)'

SELECT count(*) AS atomes_en_double_dans_le_54
FROM  (SELECT m.atom_id, m.periode
       FROM   membership m JOIN unit u USING (unit_id, niveau)
       WHERE  m.niveau = 'canton' AND u.dep = '54'
       GROUP  BY 1, 2 HAVING count(DISTINCT m.unit_id) > 1) x;

\echo ''
\echo '-- 2 c. cantons.sql § 38 — décret n° 82-77, cantons de Bourg'
\echo '--      Il fait TROIS choses ; les trois sont lues séparément, parce'
\echo '--      qu''un rejeu partiel en laisse passer une et pas les autres.'
\echo ''
\echo '--   c1. les trois fractions de Bourg-en-Bresse doivent démarrer au'
\echo '--       26 janvier 1982, et non au 1er janvier 1999'

SELECT m.atom_id, m.unit_id, m.valid_from, m.valid_to,
       CASE WHEN m.valid_from = DATE '1982-01-26' THEN 'remontée — 38 passé'
            WHEN m.valid_from = DATE '1999-01-01' THEN 'NON REMONTÉE — 38 non joué'
            ELSE                                       'valeur inattendue'
       END AS verdict
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  m.atom_id IN ('5260#0105', '5260#0137', '5260#0138')
  AND  m.unit_id IN ('0105', '0137', '0138')
ORDER  BY m.atom_id, m.valid_from;

\echo ''
\echo '--   c2. les trois communes entières que le décret rattache'
\echo '--       01254 Montagnat et 01369 Saint-Just -> 0105 Bourg-Est'
\echo '--       01344 Saint-Denis-les-Bourg         -> 0138 Bourg-Sud'

WITH attendu(insee, unit_id, nom) AS (
  VALUES ('01254','0105','Montagnat'),
         ('01369','0105','Saint-Just'),
         ('01344','0138','Saint-Denis-les-Bourg'))
SELECT x.insee, x.nom, x.unit_id AS attendu,
       m.unit_id                 AS en_base,
       m.periode,
       CASE WHEN m.membership_id IS NULL       THEN 'ABSENTE — 38 non joué'
            WHEN m.unit_id = x.unit_id         THEN 'conforme'
            ELSE 'OCCUPÉE PAR UN AUTRE CANTON — 38 se taira au rejeu'
       END AS verdict
FROM   attendu x
LEFT   JOIN atom a       ON a.insee_geofla = x.insee AND NOT a.fraction
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'canton'
                        AND m.periode && daterange(DATE '1982-01-26',
                                                   DATE '1999-01-01', '[)')
ORDER  BY x.insee;

\echo ''
\echo '--   c3. la recette propre de 38 : les trois cantons de Bourg doivent'
\echo '--       exister au 1er juin 1986, date où la requête rendait zéro'

SELECT count(DISTINCT m.unit_id) AS cantons_de_bourg_en_1986,
       CASE WHEN count(DISTINCT m.unit_id) = 3 THEN 'conforme'
            ELSE 'incomplet — voir c1' END AS verdict
FROM   membership m
WHERE  m.niveau = 'canton'
  AND  m.unit_id IN ('0105', '0137', '0138')
  AND  m.periode @> DATE '1986-06-01';

\echo ''
\echo '--   AVERTISSEMENT si c2 dit ABSENTE : `38` n''insère que si la période'
\echo '--   est LIBRE. Depuis que 75, 76 et 79 écrivent sur 1982-1999, un rejeu'
\echo '--   peut ne rien poser SANS RIEN DIRE. Lire c2 après le rejeu, pas'
\echo '--   seulement le code de retour.'

\echo ''
\echo '==========================================================='
\echo '-- 3. 81 : l''effet attendu, si sa trace est présente'
\echo '--    1969 doit passer à des dizaines de milliers,'
\echo '--    et 1974 ne doit PAS avoir bougé.'
\echo '==========================================================='

-- LEFT JOIN délibéré : une date sans aucun rattachement doit s'afficher à
-- ZÉRO, pas disparaître du tableau. Une ligne absente se lit comme une ligne
-- non demandée, et c'est le mécanisme qui a caché le trou de la couche circo.
SELECT d::date                                        AS a_la_date,
       count(m.membership_id)                         AS rattachements,
       count(DISTINCT m.unit_id)                      AS cantons
FROM   generate_series(DATE '1969-06-01', DATE '1998-06-01', INTERVAL '5 years') d
LEFT   JOIN membership m ON m.niveau = 'canton' AND m.periode @> d::date
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '-- 3 bis. Les lignes de 81 sont-elles bien DANS membership ?'
\echo '--        (une trace peuplée sur un membership vide = un ROLLBACK partiel)'

DO $$
DECLARE n bigint; orphelines bigint;
BEGIN
  IF to_regclass('histgis.p81_qualite') IS NULL THEN
    RAISE NOTICE 'p81_qualite absente : 81 n''est pas passé, rien à contrôler.';
    RETURN;
  END IF;
  EXECUTE 'SELECT count(*) FROM histgis.p81_qualite' INTO n;
  EXECUTE 'SELECT count(*) FROM histgis.p81_qualite q
            WHERE NOT EXISTS (SELECT 1 FROM histgis.membership m
                               WHERE m.membership_id = q.membership_id)'
     INTO orphelines;
  RAISE NOTICE 'p81_qualite : % lignes, dont % sans membership correspondant.',
               n, orphelines;
  IF orphelines > 0 THEN
    RAISE NOTICE 'ANOMALIE : la trace survit à ce qu''elle trace.';
  END IF;
END $$;

\echo ''
\echo '==========================================================='
\echo '-- 4. Les traces manquantes, lues par leur EFFET'
\echo '--    Une trace absente ne dit pas toujours la même chose :'
\echo '--    certains fichiers n''écrivent leur trace que sous'
\echo '--    `-v appliquer=1`, un est exclu de la chaîne exprès, et'
\echo '--    une trace VIDE peut être l''état sain d''un correctif'
\echo '--    qui n''a plus rien à corriger. Seul l''effet tranche.'
\echo '==========================================================='

\echo ''
\echo '-- 4 a. cantons.sql § 25 — Marseille et Lyon, 1999-2012'
\echo '--      attendu : 2 unités, 25 rattachements d''arrondissement'

SELECT count(DISTINCT m.unit_id)  AS pseudo_cantons,
       count(*)                   AS rattachements,
       CASE WHEN count(*) >= 25 THEN 'posé'
            WHEN count(*) = 0   THEN 'ABSENT — 25 n''a jamais tourné'
            ELSE                     'partiel' END AS verdict
FROM   membership m
JOIN   atom_geom g ON g.atom_id = m.atom_id AND g.source = 'arrondissement'
WHERE  m.niveau = 'canton' AND m.periode @> DATE '2012-06-01';

\echo ''
\echo '-- 4 b. communes.sql § 37 — CP1252 lu en Latin-1'
\echo '--      `37` n''écrit sa trace que sous `-v appliquer=1`. Le témoin'
\echo '--      qui compte est la présence d''octets de contrôle C1 dans les'
\echo '--      noms : c''est la signature du « œ » non converti.'

-- La classe est écrite avec chr() plutôt qu'en clair : des octets de contrôle
-- invisibles dans un fichier source se perdent au premier copier-coller, et un
-- diagnostic qui se dégrade en silence est pire que pas de diagnostic.
WITH c1(motif) AS (SELECT '[' || chr(128) || '-' || chr(159) || ']')
SELECT (SELECT count(*) FROM unit         u, c1 WHERE u.nom ~ c1.motif) AS unit_atteints,
       (SELECT count(*) FROM unit_version v, c1 WHERE v.nom ~ c1.motif) AS versions_atteintes,
       CASE WHEN (SELECT count(*) FROM unit u, c1 WHERE u.nom ~ c1.motif)
                 + (SELECT count(*) FROM unit_version v, c1 WHERE v.nom ~ c1.motif) = 0
            THEN 'sain — rien à réparer'
            ELSE 'MOJIBAKE EN BASE — jouer 37 avec -v appliquer=1' END AS verdict
FROM   c1;

\echo ''
\echo '-- 4 c. communes.sql § 50 — les 4 noms détruits DANS la source'
\echo '--      La trace n''existe que si `appliquer=1` a été passé ; vide, elle'
\echo '--      signifie « rien à réparer ». Le témoin est le U+FFFD lui-même.'

SELECT (SELECT count(*) FROM unit         WHERE nom LIKE '%' || U&'\FFFD' || '%') AS unit_atteints,
       (SELECT count(*) FROM unit_version WHERE nom LIKE '%' || U&'\FFFD' || '%') AS versions_atteintes,
       CASE WHEN (SELECT count(*) FROM unit         WHERE nom LIKE '%' || U&'\FFFD' || '%')
                 + (SELECT count(*) FROM unit_version WHERE nom LIKE '%' || U&'\FFFD' || '%') = 0
            THEN 'sain — les noms sont réparés'
            ELSE 'Orl<?><?>ans est de retour — jouer 50 avec -v appliquer=1' END AS verdict;

\echo ''
\echo '-- 4 d. outremer.sql § 40 — l''espace séparé om_*'

SELECT count(*) AS tables_om,
       CASE WHEN count(*) >= 8 THEN 'espace outre-mer présent'
            WHEN count(*) = 0  THEN 'ABSENT — 40_outremer n''a jamais tourné'
            ELSE                    'partiel' END AS verdict
FROM   pg_class c JOIN pg_namespace ns ON ns.oid = c.relnamespace
WHERE  ns.nspname = 'histgis' AND c.relkind = 'r' AND c.relname LIKE 'om\_%';

\echo ''
\echo '-- 4 e. communes.sql § 42 — Chisa et Butry-sur-Oise'
\echo '--      Trace vide = état sain SI les deux communes ont bien leur passé.'
\echo '--      Chisa (2B366) doit être rattachée dès 1870, comme Ventiseri.'

SELECT a.insee_geofla AS insee,
       count(*) FILTER (WHERE m.niveau = 'canton') AS canton,
       count(*) FILTER (WHERE m.niveau = 'circo')  AS circo,
       min(m.valid_from)                           AS depuis,
       CASE WHEN min(m.valid_from) <= DATE '1870-06-01' THEN 'passé rattaché'
            ELSE 'TROU — 42 n''a pas fait effet' END AS verdict
FROM   atom a
LEFT   JOIN membership m ON m.atom_id = a.atom_id
WHERE  a.insee_geofla IN ('2B366', '95120')
GROUP  BY 1 ORDER BY 1;

\echo ''
\echo '-- 4 f. circo_1986_2012.sql § 43 — EXCLU de rejouer_apres_rebuild.sh exprès'
\echo '--      Il ne répare qu''après un rejeu ISOLÉ de 24 ; dans une chaîne'
\echo '--      complète, 27 et 28 passent après 24 et posent eux-mêmes.'
\echo '--      Une trace absente est donc NORMALE. Ce qui compte est le'
\echo '--      résultat : les atomes-fractions ont-ils une circonscription ?'

SELECT count(*) FILTER (WHERE m.membership_id IS NOT NULL) AS fractions_pourvues,
       count(*) FILTER (WHERE m.membership_id IS NULL)     AS fractions_sans_circo,
       CASE WHEN count(*) FILTER (WHERE m.membership_id IS NULL) = 0
            THEN 'complet'
            ELSE 'des fractions sont muettes — voir 43' END AS verdict
FROM   atom a
JOIN   atom_geom g ON g.atom_id = a.atom_id AND g.source = 'fraction_cog'
LEFT   JOIN membership m ON m.atom_id = a.atom_id AND m.niveau = 'circo'
                        AND m.periode @> DATE '1990-06-01';

\echo ''
\echo '-- fin de diag_passages.sql'
