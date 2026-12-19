# Correspondance des anciens fichiers `sql/NNN_*.sql`

Le 19 décembre 2026, les 189 fichiers numérotés de `sql/` ont été réunis en
15 fichiers par chantier. Chaque ancien fichier est devenu une
**section** de son chantier, jouée seule par `-v etape=NNN` — même texte,
mêmes drapeaux, même table de trace. Les numéros cités dans `JOURNAL.md`,
dans les commentaires et dans les traces en base restent donc valables :
`195` est la section `§ 195` de `marseille.sql`.

    psql -d histgis -1 -v appliquer=1 -v etape=195 -f sql/marseille.sql

Les six fichiers de lecture seule hors chaîne sont passés dans `diag/`.

| ancien fichier | devient |
|---|---|
| `01_schema.sql` | `socle.sql` § 01 |
| `02_load.sql` | `socle.sql` § 02 |
| `03_functions.sql` | `socle.sql` § 03 |
| `04_checks.sql` | `socle.sql` § 04 |
| `05_geom.sql` | `socle.sql` § 05 |
| `06_insee_mvt.sql` | `socle.sql` § 06 |
| `07_reliquat.sql` | `socle.sql` § 07 |
| `08_controle_gay.sql` | `diag/08_controle_gay.sql` |
| `09_ecart_detail.sql` | `diag/09_ecart_detail.sql` |
| `10_couverture.sql` | `diag/10_couverture.sql` |
| `11_scission.sql` | `socle.sql` § 11 |
| `15_creation_arriere.sql` | `socle.sql` § 15 |
| `19_noms_geofla.sql` | `communes.sql` § 19 |
| `20_commune_moderne.sql` | `communes.sql` § 20 |
| `21_atomes_modernes.sql` | `communes.sql` § 21 |
| `22_cog_stage.sql` | `recensements.sql` § 22 |
| `23_cog_diag.sql` | `recensements.sql` § 23 |
| `24_canton_moderne.sql` | `cantons.sql` § 24 |
| `25_pseudo_canton.sql` | `cantons.sql` § 25 |
| `27_circo_2012.sql` | `circo_1986_2012.sql` § 27 |
| `28_circo_1986.sql` | `circo_1986_2012.sql` § 28 |
| `32_marseille_geom.sql` | `marseille.sql` § 32 |
| `36_recette_annexe_vi.sql` | `diag/36_recette_annexe_vi.sql` |
| `37_reparer_encodage.sql` | `communes.sql` § 37 |
| `38_decret_1982_ain.sql` | `cantons.sql` § 38 |
| `39_meurthe_1870.sql` | `avant_1945.sql` § 39 |
| `40_outremer.sql` | `outremer.sql` § 40 |
| `40_scission_circo.sql` | `circo_1986_2012.sql` § 40 |
| `41_retablissement.sql` | `communes.sql` § 41 |
| `42_rattachement_arriere.sql` | `communes.sql` § 42 |
| `43_circo_fraction.sql` | `circo_1986_2012.sql` § 43 |
| `44_absorption_ancienne.sql` | `communes.sql` § 44 |
| `46_creation_serie.sql` | `communes.sql` § 46 |
| `47_circo_mere.sql` | `circo_1986_2012.sql` § 47 |
| `49_circo_1986_partage.sql` | `circo_1986_2012.sql` § 49 |
| `50_noms_perdus_trfgis.sql` | `communes.sql` § 50 |
| `51_circo_1986_correctif.sql` | `circo_1986_2012.sql` § 51 |
| `52_paris_circo_1986.sql` | `paris.sql` § 52 |
| `53_paris_geom_iris.sql` | `paris.sql` § 53 |
| `54_paris_circo_1815.sql` | `paris.sql` § 54 |
| `55_paris_circo_serie.sql` | `paris.sql` § 55 |
| `56_paris_circo_1876.sql` | `paris.sql` § 56 |
| `57_paris_circo_1848.sql` | `paris.sql` § 57 |
| `58_cog1968_stage.sql` | `recensements.sql` § 58 |
| `59_cog1968_membership.sql` | `recensements.sql` § 59 |
| `60_canton_forbach2.sql` | `recensements.sql` § 60 |
| `64_composition_1815_stage.sql` | `avant_1945.sql` § 64 |
| `65_noms_1954.sql` | `recensements.sql` § 65 |
| `66_cog1954_stage.sql` | `recensements.sql` § 66 |
| `67_cantons_1949_1951.sql` | `recensements.sql` § 67 |
| `68_cog1954_membership.sql` | `recensements.sql` § 68 |
| `69_pont_seine_et_oise.sql` | `recensements.sql` § 69 |
| `72_registre_actes.sql` | `cantons.sql` § 72 |
| `74_yvelines_1967.sql` | `seine_idf.sql` § 74 |
| `75_composition_1973_1982.sql` | `cantons.sql` § 75 |
| `76_composition_salves_restantes.sql` | `cantons.sql` § 76 |
| `77_transferts_dates.sql` | `cantons.sql` § 77 |
| `79_report_1999_arriere.sql` | `trous_reports.sql` § 79 |
| `81_report_1968_avant.sql` | `trous_reports.sql` § 81 |
| `82_anr_geom.sql` | `anr.sql` § 82 |
| `83_anr_ecart_couverture.sql` | `diag/83_anr_ecart_couverture.sql` |
| `84_carte_partition.sql` | `anr.sql` § 84 |
| `85_conflit_38_79.sql` | `trous_reports.sql` § 85 |
| `87_seine_canton_1954.sql` | `seine_idf.sql` § 87 |
| `88_seine_circo_1945_1967.sql` | `seine_idf.sql` § 88 |
| `89_seine_annexees_1860.sql` | `seine_idf.sql` § 89 |
| `90_seine_1848_banlieue.sql` | `seine_idf.sql` § 90 |
| `91_seine_1815_1870.sql` | `seine_idf.sql` § 91 |
| `92_meurthe_circo.sql` | `avant_1945.sql` § 92 |
| `93_report_1940_1954.sql` | `trous_reports.sql` § 93 |
| `94_absents_1954_diag.sql` | `diag/94_absents_1954_diag.sql` |
| `95_report_deux_bouts_1969_1999.sql` | `trous_reports.sql` § 95 |
| `96_jalons_lecture_absurde.sql` | `recensements.sql` § 96 |
| `97_report_deux_bouts_1941_1967.sql` | `trous_reports.sql` § 97 |
| `98_coupe_ville.sql` | `villes.sql` § 98 |
| `99_partition_coupes.sql` | `anr.sql` § 99 |
| `100_nogent_perreux_avant_1860.sql` | `seine_idf.sql` § 100 |
| `101_paris_fractions_quartier.sql` | `paris.sql` § 101 |
| `101_seine_annexees_1859_1862.sql` | `seine_idf.sql` § 101 |
| `102_seine_lambeaux_1860_1862.sql` | `seine_idf.sql` § 102 |
| `103_paris_cantons_1941_1998.sql` | `paris.sql` § 103 |
| `104_seine_cantons_1955_1967.sql` | `seine_idf.sql` § 104 |
| `105_yonne_1815_1870.sql` | `avant_1945.sql` § 105 |
| `106_circo_1815_1870.sql` | `avant_1945.sql` § 106 |
| `107_cantons_1815_1870.sql` | `avant_1945.sql` § 107 |
| `108_villes_aurillac_falaise_saintflour.sql` | `villes.sql` § 108 |
| `109_ville_angouleme.sql` | `villes.sql` § 109 |
| `110_pose_lecture_jo.sql` | `trous_reports.sql` § 110 |
| `111_corrige_transferts.sql` | `trous_reports.sql` § 111 |
| `112_villes_date_du_decret.sql` | `villes.sql` § 112 |
| `113_circo_1958.sql` | `circo_1945_1986.sql` § 113 |
| `114_villes_lot_2.sql` | `villes.sql` § 114 |
| `115_villes_nomenclature.sql` | `villes.sql` § 115 |
| `116_villes_couverture_1941.sql` | `villes.sql` § 116 |
| `117_creations_caen_rochefort_bourg_larochelle.sql` | `villes.sql` § 117 |
| `118_paris_bois_1925_1929.sql` | `paris.sql` § 118 |
| `119_paris_cantons_1870_1940.sql` | `paris.sql` § 119 |
| `120_trous_par_dela_1968.sql` | `trous_reports.sql` § 120 |
| `121_ain_cessions_trous.sql` | `trous_reports.sql` § 121 |
| `122_circo_1945_1958.sql` | `circo_1945_1986.sql` § 122 |
| `123_circo_villes_partagees.sql` | `circo_1945_1986.sql` § 123 |
| `124_villes_lot_3.sql` | `villes.sql` § 124 |
| `125_circo_1967_petite_couronne.sql` | `seine_idf.sql` § 125 |
| `126_outremer_circo_1946_1986.sql` | `outremer.sql` § 126 |
| `127_seine_et_oise_1955_1967.sql` | `seine_idf.sql` § 127 |
| `128_circo_1967_grande_couronne.sql` | `seine_idf.sql` § 128 |
| `129_outremer_villes_partagees.sql` | `outremer.sql` § 129 |
| `130_cantons_petite_couronne_1968_1998.sql` | `seine_idf.sql` § 130 |
| `131_cantons_essonne_val_oise_1968_1998.sql` | `seine_idf.sql` § 131 |
| `132_noms_cantons_yvelines.sql` | `seine_idf.sql` § 132 |
| `133_cantons_yvelines_1968_1994.sql` | `seine_idf.sql` § 133 |
| `134_correctifs_04_07_1967.sql` | `cantons.sql` § 134 |
| `135_pacifique.sql` | `outremer.sql` § 135 |
| `136_trous_aisne_alpes_aube_aude.sql` | `trous_reports.sql` § 136 |
| `137_trous_par_l_acte.sql` | `trous_reports.sql` § 137 |
| `138_fantomes_apres_fusion.sql` | `anr.sql` § 138 |
| `139_toulon_yzeure_moulins_est.sql` | `villes.sql` § 139 |
| `140_blois_1973_1992.sql` | `villes.sql` § 140 |
| `141_circo_hors_departement.sql` | `circo_1945_1986.sql` § 141 |
| `142_liste_1945_apres_trous.sql` | `circo_1945_1986.sql` § 142 |
| `143_menton_tende.sql` | `communes.sql` § 143 |
| `144_villes_lot_4.sql` | `villes.sql` § 144 |
| `145_correctifs_reste_a_faire.sql` | `cantons.sql` § 145 |
| `146_toulon_1958_doublons.sql` | `circo_1945_1986.sql` § 146 |
| `147_circo_1958_jura_haute_saone.sql` | `circo_1945_1986.sql` § 147 |
| `148_nord_1982_1994.sql` | `cantons.sql` § 148 |
| `149_ordonnance_58_945.sql` | `circo_1945_1986.sql` § 149 |
| `150_meyzieu_1968.sql` | `cantons.sql` § 150 |
| `151_circo_1958_unites_absentes.sql` | `circo_1945_1986.sql` § 151 |
| `152_lens_lievin_houdain_1941_1968.sql` | `villes.sql` § 152 |
| `153_pas_de_calais_circo_1958.sql` | `circo_1945_1986.sql` § 153 |
| `154_seine_maritime_circo_1958.sql` | `circo_1945_1986.sql` § 154 |
| `155_moselle_circo_1958.sql` | `circo_1945_1986.sql` § 155 |
| `156_circo_1958_nantes_mulhouse_belfort_marseille.sql` | `circo_1945_1986.sql` § 156 |
| `157_trous_c54_1955_1968.sql` | `trous_reports.sql` § 157 |
| `158_circo_1958_restes.sql` | `circo_1945_1986.sql` § 158 |
| `159_circo_comble_par_commune.sql` | `circo_1945_1986.sql` § 159 |
| `160_circo_comble_par_canton_1958.sql` | `circo_1945_1986.sql` § 160 |
| `161_circo_isere_rhone_1973_corse_1978.sql` | `circo_1945_1986.sql` § 161 |
| `162_paris_quartiers_1958.sql` | `paris.sql` § 162 |
| `163_circo_fractions_par_recoupement.sql` | `circo_1945_1986.sql` § 163 |
| `164_grenoble_1973_senneville.sql` | `villes.sql` § 164 |
| `165_montlucon_avant_1858.sql` | `avant_1945.sql` § 165 |
| `166_ardennes_trous_1941.sql` | `trous_reports.sql` § 166 |
| `167_villes_lot_5.sql` | `villes.sql` § 167 |
| `168_aveyron_sebrazac_sebazac_avant_1870.sql` | `avant_1945.sql` § 168 |
| `169_successeurs_avant_naissance.sql` | `anr.sql` § 169 |
| `170_anr_variantes_ecartees.sql` | `anr.sql` § 170 |
| `171_villes_lot_6.sql` | `villes.sql` § 171 |
| `172_montceau_circo_1958.sql` | `circo_1945_1986.sql` § 172 |
| `173_doublons_atome_entier.sql` | `communes.sql` § 173 |
| `174_fausses_fractions_c68.sql` | `recensements.sql` § 174 |
| `175_val_de_marne_1976_1985.sql` | `villes.sql` § 175 |
| `176_circo_1986_trous.sql` | `circo_1986_2012.sql` § 176 |
| `177_mezidon_1973_1998.sql` | `cantons.sql` § 177 |
| `178_fractions_c68_seules.sql` | `recensements.sql` § 178 |
| `179_regimes_1973_unites.sql` | `villes.sql` § 179 |
| `180_saint_maur_1968_1985.sql` | `villes.sql` § 180 |
| `181_creations_avant_98.sql` | `villes.sql` § 181 |
| `182_argenteuil_1968_1985.sql` | `villes.sql` § 182 |
| `183_circo_fractions_179_182.sql` | `villes.sql` § 183 |
| `184_aveyron_1973_articles_3_4.sql` | `cantons.sql` § 184 |
| `185_coudoux_berre_1973_1992.sql` | `cantons.sql` § 185 |
| `186_marseille_circo_1831_1870.sql` | `marseille.sql` § 186 |
| `187_romegoux_dompierre_perigny.sql` | `cantons.sql` § 187 |
| `188_la_rochelle_1973_communes.sql` | `villes.sql` § 188 |
| `189_marseille_circo_1958_1986.sql` | `marseille.sql` § 189 |
| `190_marseille_circo_1986_2012.sql` | `marseille.sql` § 190 |
| `191_marseille_circo_2012.sql` | `marseille.sql` § 191 |
| `192_saujon_marennes_1815.sql` | `avant_1945.sql` § 192 |
| `193_aix_circo_2012.sql` | `marseille.sql` § 193 |
| `194_marseille_cantons_1973.sql` | `marseille.sql` § 194 |
| `195_marseille_cantons_1982.sql` | `marseille.sql` § 195 |
| `196_marseille_cantons_2004.sql` | `marseille.sql` § 196 |
| `197_etang_de_berre.sql` | `cantons.sql` § 197 |
| `198_saint_pierre_marennes_1928.sql` | `avant_1945.sql` § 198 |
| `199_marseille_circo_1876_1885.sql` | `marseille.sql` § 199 |
| `200_marseille_circo_1889_1902.sql` | `marseille.sql` § 200 |
| `201_marseille_circo_1902_1919.sql` | `marseille.sql` § 201 |
| `202_marseille_circo_1928_1940.sql` | `marseille.sql` § 202 |
| `203_lyon_circo_1852_1863.sql` | `lyon.sql` § 203 |
| `204_lyon_cantons_1815_1973.sql` | `lyon.sql` § 204 |
| `205_lyon_cantons_1973_1999.sql` | `lyon.sql` § 205 |
| `206_lyon_circo_1986_2012.sql` | `lyon.sql` § 206 |
| `207_lyon_circo_1863_1870.sql` | `lyon.sql` § 207 |
| `208_seine_circo_1945_1958_noms.sql` | `seine_idf.sql` § 208 |
| `209_liste_1945_fin_de_chaine.sql` | `circo_1945_1986.sql` § 209 |
| `210_saint_lucien_1955_1973.sql` | `cantons.sql` § 210 |
| `211_notes_1954_transferts.sql` | `cantons.sql` § 211 |
