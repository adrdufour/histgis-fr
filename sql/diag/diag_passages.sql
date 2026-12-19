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
-- base : `39_meurthe_1870.sql`, joué et déclaré clos le 15 août, avait été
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
  ( 11, '11_scission.sql',              'scission_trace',           'report arrière des communes nées 1871-1940'),
  ( 15, '15_creation_arriere.sql',      'creation_trace',           'communes nées après 1940'),
  ( 21, '21_atomes_modernes.sql',       'atome_moderne_trace',      'atomes 1943-2012'),
  ( 24, '24_canton_moderne.sql',        'canton_moderne_trace',     'cantons 1999-2012'),
  ( 25, '25_pseudo_canton.sql',         'pseudo_canton_trace',      'Marseille et Lyon'),
  ( 27, '27_circo_2012.sql',            'circo_moderne_trace',      'circonscriptions 2009'),
  ( 28, '28_circo_1986.sql',            'circo1986_trace',          'circonscriptions 1986'),
  ( 32, '32_marseille_geom.sql',        'marseille_trace',          'coupes internes de Marseille'),
  ( 37, '37_reparer_encodage.sql',      'encodage_trace',           'CP1252 lu en Latin-1'),
  ( 38, '38_decret_1982_ain.sql',       'p38_trace',                'décret 82-77, cantons de Bourg'),
  ( 39, '39_meurthe_1870.sql',          'p39_trace',                'la Meurthe reprend le numéro 54'),
  ( 40, '40_outremer.sql',              'om_trace',                 'outre-mer, espace séparé'),
  ( 40, '40_scission_circo.sql',        'scission_circo_trace',     'comblement de la couche circo'),
  ( 41, '41_retablissement.sql',        'retablissement_trace',     'communes rétablies après Marcellin'),
  ( 42, '42_rattachement_arriere.sql',  'rattachement_arriere_trace','Chisa et Butry-sur-Oise'),
  ( 43, '43_circo_fraction.sql',        'circo_fraction_trace',     'circos des atomes-fractions'),
  ( 44, '44_absorption_ancienne.sql',   'absorption_trace',         'Cherré'),
  ( 46, '46_creation_serie.sql',        'creation_serie_trace',     'communes nées pendant la série'),
  ( 47, '47_circo_mere.sql',            'circo_mere_trace',         'circos par la mère'),
  ( 49, '49_circo_1986_partage.sql',    'circo_partage_trace',      'cantons partagés de 1986'),
  ( 50, '50_noms_perdus_trfgis.sql',    'noms_perdus_trace',        'noms reconstitués'),
  ( 51, '51_circo_1986_correctif.sql',  'circo_correctif_trace',    'correctif 1986'),
  ( 52, '52_paris_circo_1986.sql',      'paris_circo_trace',        'Paris 1986'),
  ( 53, '53_paris_geom_iris.sql',       'paris_geom_trace',         'les 80 quartiers'),
  ( 54, '54_paris_circo_1815.sql',      'paris_1815_trace',         'Paris 1815'),
  ( 55, '55_paris_circo_serie.sql',     'paris_serie_trace',        'Paris, la série'),
  ( 56, '56_paris_circo_1876.sql',      'paris_1876_trace',         'Paris 1876'),
  ( 57, '57_paris_circo_1848.sql',      'paris_1848_trace',         'Paris 1848'),
  ( 59, '59_cog1968_membership.sql',    'c68_trace',                'JALON 1968'),
  ( 59, '59_cog1968_membership.sql',    'c68_qualite',              'qualité de lecture 1968'),
  ( 60, '60_canton_forbach2.sql',       'c60_trace',                'Forbach-2'),
  ( 67, '67_cantons_1949_1951.sql',     'c67_trace',                'créations 1949-1951'),
  ( 68, '68_cog1954_membership.sql',    'c54_trace',                'JALON 1954'),
  ( 68, '68_cog1954_membership.sql',    'c54_qualite',              'qualité de lecture 1954'),
  ( 74, '74_yvelines_1967.sql',         'y67_trace',                'Yvelines 1968'),
  ( 75, '75_composition_1973_1982.sql', 'p75_trace',                'salves 1973 et 1982'),
  ( 75, '75_composition_1973_1982.sql', 'p75_qualite',              'convention de date d''effet'),
  ( 76, '76_composition_salves_restantes.sql','p76_trace',          'salves restantes'),
  ( 76, '76_composition_salves_restantes.sql','p76_qualite',        'incertitude de série'),
  ( 77, '77_transferts_dates.sql',      'p77_trace',                'transferts datés INSEE'),
  ( 77, '77_transferts_dates.sql',      'p77_qualite',              ''),
  ( 79, '79_report_1999_arriere.sql',   'p79_trace',                'REPORT ARRIÈRE depuis 1999'),
  ( 79, '79_report_1999_arriere.sql',   'p79_qualite',              'profondeur et plafond'),
  ( 81, '81_report_1968_avant.sql',     'p81_trace',                'REPORT AVANT depuis 1968'),
  ( 81, '81_report_1968_avant.sql',     'p81_qualite',              'pct_jamais_nommes + dénominateur'),
  ( 82, '82_anr_geom.sql',              'a82_trace',                'trame ANR datée'),
  -- `92` complète `39` à l'étage circo : sans lui, une unité reste en `99` et
  -- la Meurthe de 1870 est coupée en deux, cantons dans le 54 et
  -- circonscription dans un 99 sans cantons. Déclaré ici le 6 septembre 2026,
  -- le jour où le fichier a été écrit — une trace qu'on ajoute à l'inventaire
  -- « plus tard » est une trace dont l'absence ne sera jamais remarquée.
  ( 92, '92_meurthe_circo.sql',         'p92_trace',                'la circo de la Meurthe rejoint le 54'),
  -- Les sept témoins que le § 1 ter dénonçait comme orphelins le 6 septembre
  -- 2026. Ils existaient en base et pas dans cet inventaire : le § 1 ne
  -- pouvait donc pas dire qu'ils MANQUAIENT, seulement le § 1 ter qu'ils
  -- étaient là. *Un inventaire qui ignore un fichier ne remarquera jamais son
  -- absence — c'est le § 1 ter qui rattrape le § 1, et il faut le lire.*
  ( 84, '84_carte_partition.sql',       'p84_trace',                'trame sans trou ni superposition'),
  ( 85, '85_conflit_38_79.sql',         'p85_trace',                'rend à 38 la fenêtre que 79 occupe'),
  ( 87, '87_seine_canton_1954.sql',     'seine_canton_trace',       'quatre communes rendues au jalon 1954'),
  ( 88, '88_seine_circo_1945_1967.sql', 'seine_circo_trace',        'la banlieue de la Seine 1945-1967'),
  ( 89, '89_seine_annexees_1860.sql',   'seine_annexees_trace',     'les onze annexées de 1860'),
  ( 90, '90_seine_1848_banlieue.sql',   'seine_1848_trace',         'la banlieue en 1848'),
  ( 91, '91_seine_1815_1870.sql',       'seine_1870_trace',         'la Seine de 1815 à 1870'),
  -- `93` est déclaré le jour où il est écrit, avant d'avoir jamais tourné :
  -- c'est la seule façon que son absence soit un jour remarquée.
  ( 93, '93_report_1940_1954.sql',      'p93_trace',                '1941-1953, entre deux bouts attestés'),
  ( 95, '95_report_deux_bouts_1969_1999.sql', 'p95_trace',       '1969-1998, entre deux bouts attestés'),
  ( 96, '96_jalons_lecture_absurde.sql', 'p96_trace',        'jalons 1954 et 1968 : lectures absurdes corrigées ou retirées'),
  ( 97, '97_report_deux_bouts_1941_1967.sql', 'p97_trace',  '1941-1967, entre deux bouts attestés'),
  ( 98, '98_coupe_ville.sql',           'p98_trace',    'villes multicantonales : lignes de coupe et ancres'),
  ( 99, '99_partition_coupes.sql',      'p99_trace',    'villes découpées dans la partition de 84 (à rejouer après 84)'),
  (101, '101_paris_fractions_quartier.sql', 'p101_trace', 'Paris : fractions de quartier coupé entre deux circonscriptions (avant 98)'),
  (108, '108_villes_aurillac_falaise_saintflour.sql', 'p108_trace', 'Aurillac 1973-1985, Falaise-Nord/Sud rétablis avant 1941, Saint-Flour en continu (avant 98)'),
  (109, '109_ville_angouleme.sql',     'p109_trace',   'Angoulême : deux fractions de 1941 à 1982, noms de 1973 et de 1982 (avant 98)'),
  (139, '139_toulon_yzeure_moulins_est.sql', 'p139_trace', 'Toulon-sur-Allier et Yzeure : Moulins-Est 1941-1973, Toulon à Moulins-Sud 1973-1985'),
  (140, '140_blois_1973_1992.sql', 'p140_trace', 'Blois 1973-1992 : fractions III, IV, V, noms Blois-I à V, Saint-Claude et Vineuil à Blois-II'),
  (144, '144_villes_lot_4.sql', 'p144_trace', 'villes, cinquième lot de a_inscrire_en_base.md : 122 entrées (après 143)'),
  (145, '145_correctifs_reste_a_faire.sql', 'p145_trace', 'correctifs sourcés de RESTE_A_FAIRE.md : Bourg 1985, Han-devant-Pierrepont, 29 trous de 137, Seine-et-Oise 1964-1968, banlieue de Caen 1973-1998 (après 144)'),
  (146, '146_toulon_1958_doublons.sql', 'p146_trace', 'Toulon-Est et Toulon-Ouest dans les circonscriptions de 1958 ; doublons 13413 et 20324 de 82 retirés (après 145)'),
  (147, '147_circo_1958_jura_haute_saone.sql', 'p147_trace', 'Jura et Haute-Saône : circonscriptions 1958-1986, 4 unités, 1 176 appartenances (après 146)'),
  (148, '148_nord_1982_1994.sql', 'p148_trace', 'Nord, décret 82-128 du 1982-03-14 au 1994-03-20 : six cantons, 1 unité neuve, 18 rattachements coupés (après 147)'),
  (149, '149_ordonnance_58_945.sql', 'p149_trace', 'circonscriptions de 1958 confrontées à l''ordonnance 58-945 : 17 cantons reclassés, 46 comblés (après 148)'),
  (150, '150_meyzieu_1968.sql', 'p150_trace', 'Décines-Charpieu, Genas, Jons au canton rhodanien de Meyzieu, 1968-1982 (après 149)'),
  (151, '151_circo_1958_unites_absentes.sql', 'p151_trace', 'treize circonscriptions de 1958 créées (Bordeaux, Tours, Lille 2e, Strasbourg, Lyon, Vendée 4e) ; 31 poses, 74 reclassements (après 150)'),
  (152, '152_lens_lievin_houdain_1941_1968.sql', 'p152_trace', 'Liévin et sept communes du bassin de Lens sans canton 1941/1955-1968 ; 20 poses (après 151)'),
  (153, '153_pas_de_calais_circo_1958.sql', 'p153_trace', 'Pas-de-Calais 1958 : 62-10, 12, 13@1958 créées ; 167 poses (après 152)'),
  (154, '154_seine_maritime_circo_1958.sql', 'p154_trace', 'Seine-Maritime 1958 : 76-03, 06, 07@1958 créées ; 55 poses (après 153)'),
  (155, '155_moselle_circo_1958.sql', 'p155_trace', 'Moselle 1958 : Metz-III en 2e (2 reclassements), Metz-Campagne par rive, Forbach 1955-1985 ; 60 poses (après 154)'),
  (156, '156_circo_1958_nantes_mulhouse_belfort_marseille.sql', 'p156_trace', '44, 68, 90, 13 en 1958 : 44-01, 44-02, 68-04, 90-01@1958 créées ; 63 poses, 32 reclassements (après 155)'),
  (157, '157_trous_c54_1955_1968.sql', 'p157_trace', 'trous de la passe c54 1955-1968 : 4 cantons sûrs, circonscription du canton de 1954 ; 71 poses (après 156)'),
  (158, '158_circo_1958_restes.sql', 'p158_trace', 'derniers restes lisibles de 58-945 (71, 81, 20, 69, 38, Brest, Aix-les-Bains, Annecy) ; 2 reclassements (après 157)'),
  (159, '159_circo_comble_par_commune.sql', 'p159_trace', 'comblement national par la circonscription unique de la commune ; 281 poses (après 158)'),
  (160, '160_circo_comble_par_canton_1958.sql', 'p160_trace', 'fractions de ville d avant 1973 par leur canton de 1958 ; 18 poses (après 159)'),
  (161, '161_circo_isere_rhone_1973_corse_1978.sql', 'p161_trace', 'Isère/Rhône 1973 (loi 72-522), Corse 1978 (loi de 1975) ; 8 unités créées, 448 poses, 3 reports (après 160)'),
  (162, '162_paris_quartiers_1958.sql', 'p162_trace', 'Paris : 5 cantons de quartier entier retirés (doublons des fractions), Épinettes en #24 (après 161)'),
  (163, '163_circo_fractions_par_recoupement.sql', 'p163_trace', 'fractions de ville post-1958 par recoupement avec la coupe de 1958, seuil 90 % (après 162)'),
  (164, '164_grenoble_1973_senneville.sql', 'p164_trace', 'Grenoble IV-VI hors de la 5e (voisinage, à confirmer), #3815 nettoyé ; Senneville-sur-Fécamp Valmont puis Fécamp (après 163)'),
  (168, '168_aveyron_sebrazac_sebazac_avant_1870.sql', 'p168_trace', 'Sébrazac 1815-1870 et Sébazac 1815-1820, muets avant 1870 ; 9 poses'),
  (169, '169_successeurs_avant_naissance.sql', 'p169_trace', 'Druelle et Combrimont avant leur naissance ANR, successeurs de communes sans atome ; 10 poses (après 168)'),
  (175, '175_val_de_marne_1976_1985.sql', 'p175_trace', 'Villejuif, Fontenay, Vincennes 1976-1985 (décret 76-77) ; C94-Vincennes-Fontenay-Sud et 5 fractions créées, 9 poses, 2 noms de 9430 (avant 98)'),
  (185, '185_coudoux_berre_1973_1992.sql', 'p185_trace', 'Coudoux dans Berre-l''Etang 1973-1992 et la 10e de 1958 jusqu''en 1986 ; 2 poses dans des trous'),
  (186, '186_marseille_circo_1831_1870.sql', 'p186_trace', 'circo des six cantons de Marseille 1831-1870 sur les plans de la ville ; 10 rattachements de 106 reclasses'),
  (189, '189_marseille_circo_1958_1986.sql', 'p189_trace', 'Marseille 1958-1986 : 8 fractions de circo 21387#58-*, 6 unites, 8 rattachements ; lignes de niveau circo dans coupes_ville_circo.csv'),
  (190, '190_marseille_circo_1986_2012.sql', 'p190_trace', 'Marseille 1986-2012 : 8 fractions de circo 21387#86-*, 8 rattachements ; 9 rattachements d''arrondissement de 28 retires (p190_retire)'),
  (191, '191_marseille_circo_2012.sql', 'p191_trace', 'Marseille 2012 : 7 fractions de circo 21387#12-*, 7 rattachements ; 11 rattachements d''arrondissement de 27 retires (p191_retire)'),
  (193, '193_aix_circo_2012.sql', 'p193_trace', 'Aix-en-Provence 2012 : 2 fractions de circo 320#12-11 et 320#12-14, 2 rattachements ; 2 rattachements de 320#1302 et 320#1347 de 27 retires (p193_retire)'),
  (194, '194_marseille_cantons_1973.sql', 'p194_trace', 'Marseille 1973-1982 (decret 73-812) : 20 unites C13-Marseille-I a XX, 20 fractions 21387#73-*, 20 rattachements ; Allauch et Plan-de-Cuques de 1324 a 1335 (1973-1992), nom de 1335 des 1973'),
  (195, '195_marseille_cantons_1982.sql', 'p195_trace', 'Marseille 1982-2004 (decret 82-119) : 18 unites de 194 reprises, 4 unites XIV-A, XIV-B, XX-A, XX-B et 4 fractions 21387#82-*, 22 rattachements ; 1399 et ses 16 arrondissements commencent en 2004'),
  (196, '196_marseille_cantons_2004.sql', 'p196_trace', 'Marseille 2004-2013 (decret 2003-156) : 25 unites C13-Marseille-<nom>, 25 fractions 21387#04-<code INSEE>, 25 rattachements ; 1399 retire (16 rattachements et son nom, gardes dans la trace)'),
  (197, '197_etang_de_berre.sql', 'p197_trace', 'etang de Berre dans plan_eau : la partition (84 § e) ne le comble plus a Berre-l''Etang de 1992 a 2012 ; 1 plan d''eau, aucune donnee de rattachement'),
  (198, '198_saint_pierre_marennes_1928.sql', 'p198_trace', 'canton de Saint-Pierre (d''Oleron) dans U1703@1928 (Marennes) et non U1702@1928 (La Rochelle), comme en 1815 ; 4 rattachements reclasses'),
  (199, '199_marseille_circo_1876_1885.sql', 'p199_trace', 'Marseille 1876-1885 : 4 fractions de circo 21387#76-*, unites U1304@1876 et U1306@1876, 4 rattachements ; rattachement de 21387 a U1380@1876 retire (p199_retire)'),
  (200, '200_marseille_circo_1889_1902.sql', 'p200_trace', 'Marseille 1889-1902 : 5 fractions de circo 21387#89-*, unites U1304@1889 a U1306@1889, 5 rattachements ; rattachement de 21387 a U1380@1889 retire (p200_retire)'),
  (201, '201_marseille_circo_1902_1919.sql', 'p201_trace', 'Marseille 1902-1919 : 6 fractions de circo 21387#02-*, unites U1304, U1305, U1306 et U1308@1902, 6 rattachements ; rattachement de 21387 a U1380@1902 retire ; Allauch et Plan-de-Cuques passes de U1381 a U1307@1902 (p201_retire)'),
  (202, '202_marseille_circo_1928_1940.sql', 'p202_trace', 'Marseille 1928-1940 : 8 fractions de circo 21387#28-*, unites U1304 a U1307 et U1310@1928, 8 rattachements ; rattachement de 21387 a U1380@1928 retire ; Allauch et Plan-de-Cuques passes de U1381 a U1308@1928 (p202_retire)'),
  (203, '203_lyon_circo_1852_1863.sql', 'p203_trace', 'Lyon 1852-1863 : 2 fractions de circo 20464#52-1 et 20464#52-2, 4 rattachements ; 18 rattachements de circo des fractions cantonales 20464#69.. retires (p203_retire)'),
  (204, '204_lyon_cantons_1815_1973.sql', 'p204_trace', 'Lyon 1815-1973 : Vaise (38585), La Guillotiere (16440), La Croix-Rousse (11174#6913, #6914) avant 1852 ; 4 unites (C69-La-Guillotiere, C69-Lyon-13, 69-02 et 69-03@1831), 6 atomes, 37 rattachements ; 28 modifies (p204_modif), 9 retires (p204_retire)'),
  (205, '205_lyon_cantons_1973_1999.sql', 'p205_trace', 'Lyon 1973-1999 : 13 fractions cantonales prolongees au 1999-01-01, circos 69-01 a 69-05@1973 au 1986-11-24 ; 26 rattachements, 1 nom (C69-Lyon-13)'),
  (206, '206_lyon_circo_1986_2012.sql', 'p206_trace', 'Lyon circos 1986-2012 : 4 fractions 20464#86-1 a #86-4, 4 rattachements ; 5 rattachements d''arrondissement retires (p206_retire)'),
  (207, '207_lyon_circo_1863_1870.sql', 'p207_trace', 'Lyon circos 1863-1870 : 8 rattachements de fractions cantonales changent d''unite (p207_modif), unite 69-02@1869 creee'),
  (208, '208_seine_circo_1945_1958_noms.sql', 'p208_trace', 'Seine 1945-1958 : V1945_1958#1 a #3 renommees de Paris en Seine (3 unit, 3 unit_version), ancien nom dans la trace'),
  (209, '209_liste_1945_fin_de_chaine.sql', 'p209_trace', 'liste departementale 1945-1958 sur les cantons poses apres 142 : 73 rattachements, 59 atomes, 29 departements (Indre 19)'),
  (210, '210_saint_lucien_1955_1973.sql', 'p210_trace', 'Saint-Lucien (76601, atome 33057) : canton 7601 1955-1973, circos L7601@1945 et 76-10@1958 ; 3 rattachements'),
  (211, '211_notes_1954_transferts.sql', 'p211_trace', 'trous de canton 1941-1968 combles par les decrets des notes du recensement de 1954 : 27 atomes, 51 cantons, 60 circos'),
  -- Déclarée après coup : elle existait en base sans figurer ici, et le § 1 ter
  -- la signalait comme orpheline à chaque passage.
  ( 95, '95_report_deux_bouts_1969_1999.sql', 'p95_qualite', 'fondement et profondeur de 95'),
  -- `p97_qualite` porte le `membership_id` de chaque ligne posée par `97`.
  -- C'est elle qui a permis de reconstruire `p97_trace` le 23 septembre 2026,
  -- après qu'un fichier écrit sous le même numéro l'eut vidée. Une table de
  -- qualité qui porte la clé de pose vaut sauvegarde de la trace : la déclarer
  -- ici, c'est s'assurer qu'on remarquera sa disparition à elle aussi.
  ( 97, '97_report_deux_bouts_1941_1967.sql', 'p97_qualite', 'fondement de 97, et filet de sa trace'),
  ( 93, '93_report_1940_1954.sql',      'p93_qualite',              'fondement, appariement, chrono_trouee');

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
\echo '-- 2 a. 39_meurthe_1870.sql : le département 99 doit avoir disparu'

SELECT count(*) FILTER (WHERE dep = '99')            AS cantons_en_99,
       count(*) FILTER (WHERE dep = '54')            AS cantons_en_54,
       CASE WHEN count(*) FILTER (WHERE dep = '99') = 0
              AND count(*) FILTER (WHERE dep = '54') >= 73
            THEN 'état conforme — 39 a probablement été joué'
            WHEN count(*) FILTER (WHERE dep = '99') > 0
            THEN 'NON APPLIQUÉ — psql -d histgis -f sql/39_meurthe_1870.sql'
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
\echo '-- 2 c. 38_decret_1982_ain.sql — décret n° 82-77, cantons de Bourg'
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
\echo '-- 4 a. 25_pseudo_canton.sql — Marseille et Lyon, 1999-2012'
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
\echo '-- 4 b. 37_reparer_encodage.sql — CP1252 lu en Latin-1'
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
\echo '-- 4 c. 50_noms_perdus_trfgis.sql — les 4 noms détruits DANS la source'
\echo '--      La trace n''existe que si `appliquer=1` a été passé ; vide, elle'
\echo '--      signifie « rien à réparer ». Le témoin est le U+FFFD lui-même.'

SELECT (SELECT count(*) FROM unit         WHERE nom LIKE '%' || U&'\FFFD' || '%') AS unit_atteints,
       (SELECT count(*) FROM unit_version WHERE nom LIKE '%' || U&'\FFFD' || '%') AS versions_atteintes,
       CASE WHEN (SELECT count(*) FROM unit         WHERE nom LIKE '%' || U&'\FFFD' || '%')
                 + (SELECT count(*) FROM unit_version WHERE nom LIKE '%' || U&'\FFFD' || '%') = 0
            THEN 'sain — les noms sont réparés'
            ELSE 'Orl<?><?>ans est de retour — jouer 50 avec -v appliquer=1' END AS verdict;

\echo ''
\echo '-- 4 d. 40_outremer.sql — l''espace séparé om_*'

SELECT count(*) AS tables_om,
       CASE WHEN count(*) >= 8 THEN 'espace outre-mer présent'
            WHEN count(*) = 0  THEN 'ABSENT — 40_outremer n''a jamais tourné'
            ELSE                    'partiel' END AS verdict
FROM   pg_class c JOIN pg_namespace ns ON ns.oid = c.relnamespace
WHERE  ns.nspname = 'histgis' AND c.relkind = 'r' AND c.relname LIKE 'om\_%';

\echo ''
\echo '-- 4 e. 42_rattachement_arriere.sql — Chisa et Butry-sur-Oise'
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
\echo '-- 4 f. 43_circo_fraction.sql — EXCLU de rejouer_apres_rebuild.sh exprès'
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
