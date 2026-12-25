#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
tableau_villes.py — le tableau de suivi des 315 villes à découper

    python3 cartes/tableau_villes.py        # réécrit cartes/sorties/villes_decoupage_cantonal.xlsx

Trois feuilles :
  * Villes — une ligne par ville : fractions, partage en base, lignes tracées,
    périodes couvertes et non couvertes, ancres, verdict de la recette de `98`,
    entrées de `a_inscrire_en_base.md`, remarques, fractions et cantons ;
  * Fractions — une ligne par fraction, canton et nom de canton, avec ses dates ;
  * Lignes tracées — `cartes/coupes_ville.csv` et `coupes_ville_circo.csv`, note comprise.

Une ville est « Partielle » quand deux de ses fractions relèvent de deux unités
DIFFÉRENTES (cantons ou circonscriptions) sur une période sans ligne : deux
fractions du même canton n'ont rien à séparer (Lens avant 1904, Saint-Dié avant
1919). Paris : les lignes sont posées par quartier (PQ41 = 11e arrondissement) et
comptées à l'arrondissement (23 décembre 2026).

Tout est recalculé depuis la base, les deux CSV, la recette de `98` (passage à
blanc) et `a_inscrire_en_base.md` — SAUF la colonne « Remarques », écrite à la
main : elle est relue dans le fichier existant et recopiée telle quelle ; une
ville qui n'en a pas prend celle de REMARQUES ci-dessous.

Les dates de « Fractions » et « Lignes tracées » sont écrites en texte ISO
(1801-01-01) : Excel ne sait pas représenter une date d'avant 1900, et
Valenciennes commence en 1801.

Pas d'openpyxl sur ce poste : le classeur est écrit à la main (zipfile), comme
le premier tableau du 26 septembre 2026. Réécrit le 27 septembre 2026.
"""

from __future__ import annotations

import csv
import datetime as dt
import json
import re
import subprocess
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from xml.sax.saxutils import escape

ICI = Path(__file__).resolve().parent
RACINE = ICI.parent
SORTIE = ICI / "sorties" / "villes_decoupage_cantonal.xlsx"

# Remarques des villes tracées après le premier tableau. Une remarque déjà
# présente dans le fichier l'emporte toujours.
REMARQUES = {
    "75106": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1986-2012 : quartier 22 (plan de 1986 de Gaudillère).",
    "75107": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1902-1919 : quartier 27 (plan 1928-1940 de Gaudillère) ; 1928-1941 : quartier 27 (plan 1928-1940 de Gaudillère, numéros de la loi du 21 juillet 1927).",
    "75109": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 2012-2013 : quartier 36 (ordonnance 2009-935, tableau n° 1).",
    "75111": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1889-1919 : quartiers 42, 43, 44 (plan 1928-1940 de Gaudillère) ; 1928-1941 : quartiers 42, 43, 44 (plan 1928-1940 de Gaudillère, numéros de la loi du 21 juillet 1927) ; 2012-2013 : quartiers 41, 42, 43, 44 (ordonnance 2009-935, tableau n° 1).",
    "75112": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1958-1986 : quartier 46 (plan 1958-1986 de Gaudillère).",
    "75113": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1986-2012 : quartier 51 (plan de 1986 de Gaudillère).",
    "75114": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 2012-2013 : quartiers 54, 55, 56 (ordonnance 2009-935, tableau n° 1).",
    "75115": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1928-1941 : quartiers 59 et 60 (loi du 21 juillet 1927) ; 1958-1986 : quartier 59 (plan 1958-1986 de Gaudillère) ; 1986-2012 : quartier 60 (loi 86-1197) ; 2012-2013 : quartier 57 (ordonnance 2009-935, tableau n° 1).",
    "75116": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1958-1986 : quartier 62 (plan 1958-1986 de Gaudillère) ; 1986-2012 : quartier 62 (loi 86-1197) ; 2012-2013 : quartier 63 (ordonnance 2009-935, tableau n° 1).",
    "75117": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1958-1986 : quartiers 66, 67 (plan 1958-1986 de Gaudillère) ; 1986-2012 : quartier 67 (plan de 1986 de Gaudillère).",
    "75118": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1958-1986 : quartier 70 (plan 1958-1986 de Gaudillère) ; 1986-2012 : quartier 69 (loi 86-1197) ; 2012-2013 : quartier 69 (ordonnance 2009-935, tableau n° 1).",
    "75119": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1958-1986 : quartier 73 (plan 1958-1986 de Gaudillère) ; 2012-2013 : quartier 76 (ordonnance 2009-935, tableau n° 1).",
    "75120": "Quartiers coupés entre deux circonscriptions, aucun entre deux cantons. 1986-2012 : quartier 79 (plan de 1986 de Gaudillère) ; 2012-2013 : quartiers 77, 79, 80 (ordonnance 2009-935, tableau n° 1).",
    "69290": "Circonscriptions seulement (ordonnance 2009-935) : un seul canton, partagé en 2012 entre la 13e (1 572 ha) et la 14e (1 395 ha).",
    "69123": "Gaudillère p. 520-527 (photos du 16/12/2026). Huit régimes écrits les 16-17/12 : 1801 (six cantons sur Lyon 1790), 1852 (Guillotière à part, sans fraction), 1854 et 1862 (fortifications, part Villeurbanne 6933), 1867, 1914 (douze cantons), 1964 (13e Berliet-Santy-Beauvisage) et 1964-1999 (5/6 = V/IX). Limites d’arrondissement IRIS pour Saône, Rhône, 2/3, 3/4, Lafayette, Gambetta ; rues BD TOPO ailleurs. Circonscriptions 1852-1863 inscrites le 17/12 (sql/203 : 20464#52-1/#52-2, 2e canton coupé par Chenavard-Brest-Zola). Le 17/12 au soir (sql/204) : Vaise, La Croix-Rousse (3e/4e) et La Guillotière avant 1852, Lyon-7/8 depuis 1854/1862, canton de La Guillotière 1843-1854, Lyon-1/5/10 1941-1973, Lyon-13 (1964), circonscriptions 1831-1848. Le 17/12 au soir : treize cantons de 1964 prolongés jusqu’en 1999 (sql/205) ; circonscriptions 1986-2012 (sql/206 : 20464#86-1 à #86-4, lignes 69123-c86-*, partages du 1er par la voie ferrée, du 5e par Marietton-Observance, du 12e par Bastié-Santy-Comtois-Général-Frère, du 13e par Berthelot-Cazeneuve-Pressensé, Gaudillère p. 527). Le 18/12 (sql/207) : circonscriptions 1863-1869 (1re = 1er, 3e, 4e, 7e ; 2e = 2e, 5e, 6e ; 3e = 8e et Villeurbanne) et 1869-1870 (1re = 1er, 2e, 6e, 8e et Villeurbanne ; 2e = 3e, 4e, 5e, 7e), cantons entiers, sans ligne. Reste : tableau du Rhône de la loi 86-1197 à collationner sur le JO. Circonscriptions de 1986 prolongées à 2012 : l’ordonnance 2009-935 garde les quatre premières (§ 243).",
    "80001": "Arrêté du 17 brumaire an X (B. des lois 144 n° 1107 ; Rondonneau t. 8), lu avec Prarond, Topographie historique d'Abbeville (rue des Wets = rue des Saintes-Maries ; Marché au blé = place Saint-Georges, auj. place Max-Lejeune) : chaussée Saint-Gilles, rues de la Municipalité, Sainte-Catherine, des Saintes-Maries, quai de la Pointe jusqu'à la Somme ; au-delà, HYPOTHÈSES : Somme et bras de décharge au nord-ouest, plus court chemin jusqu'au point triple Vauchelles / Épagne au sud-est (2,45 km). 1801-1963 (décret du 21 oct. 1963). Nord 1 470 ha, Sud 1 163 ha (1900). Repris en décembre 2026. 1963-2013 : ligne reprise du décret de 2014 (13 229 et 11 007 habitants contre 13 332 et 10 772 en 2011).",
    "38544": "Arrêté du 9 brumaire an X (Isère, B. des lois 134 n° 1018 ; Rondonneau t. 8) : même limite que Gaudillère, ligne 38544-1 étendue à 1801-2013 le 16/12.",
    "89387": "Arrêté du 29 thermidor an XI : la route de Paris à Lyon (avenue Pompidou, rues Carnot, de la République, du Général-de-Gaulle, avenue de Sénigallia, D606), le Nord à l'est ; Rosoy, associée de 1973 à 2008, reste au Nord puis au Sud-Est ; décret 73-774 : Nord-Est / Sud-Est (boulevard du 14-Juillet … D46). Écrit le 1er décembre 2026. Base : Sud-Est seulement depuis 1992 (non tiré de 1973 à 1992). Logements contre population 2012 : Ouest 37 % pour 29 %, le centre ancien aux petits ménages.",
    "89024": "L'Yonne et l'axe de 1790 (porte de Paris, rues de Paris, de la Draperie, Paul-Bert, du Pont) ; le quartier de la Rivière à l'Est, les Fontaines à l'Ouest, côté DÉDUIT (inverse de la lettre de l'an XI ; décret de l'an XII non lu) des décrets de 1973 et 1991 et des populations 2012 (5 fractions à 4 % près). Décrets 73-774 (Vauban, Foch, Joffre, Gallieni, Saint-Georges) et 91-221 (Charles-de-Gaulle ; Temple, 24-Août, Lattre-de-Tassigny, route de Toucy). Écrit le 1er décembre 2026. Base : Sud-Ouest seulement depuis 1992.",
    "62765": "An X (arrêté du 9 brumaire an X, Rondonneau t. 8 p. 516) lu avec le dictionnaire des rues de J. de Pas (Antiquaires de la Morinie, t. 30) : rue de la Vertu = Henri-Dupuis, Petite-Place = place Victor-Hugo, Constitution = Grosse Rue (rue Carnot), Arbalète, Cabliau = rue de Cassel, quai des Salines, porte du Haut-Pont, chemin de Watten (quai du Haut-Pont, route de Saint-Momelin) jusqu'au pont de Saint-Momelin ; Nord à l'ouest (648 ha), Sud à l'est (1 009 ha), 1801-2013. Décret 84-1236 : Arques = à l'est de l'ancien bief de l'Aa (pas la dérivation à grand gabarit : 0,9 % des logements contre 19,6 % de population), 1985-2013. Logements : Nord 46,1 / 42,7 %, Sud 37,1 / 37,7 %, Arques 16,8 / 19,6 %. Cartes des cantons de 1846 (album de Monnecove) divergentes sur les marais de l'est. Base : Arques seulement depuis 1992.",
    "59183": "1801-1875 : arrêté du 15 vendémiaire an X (Rondonneau t. 8, p. 398), lu avec le plan des Archives de Dunkerque d'après le recensement de 1851 (porte du quai du Port, côté ouest de la place Jean-Bart, rues Nationale, de Beaumont, de Furnes) ; 1875-1982 : plan d'après le recensement de 1936 (source main ; rue du Sud, Alfred-Dumont, mi-îlots), prolongé en 1971 par l'ancienne limite de Rosendaël. Le décret 82-128 reprend la ligne de l'an X. 1982-2013 (quatre fractions, décret 82-128) non tracé. Repris en décembre 2026. 1982 (décret 82-128) et 2010 : quatre fractions, tracées.",
    "05061": "Décret 82-78 (1982, 5 cantons) ; régime 1973-1982 (décret 73-651, 4 cantons) tracé sans ancres, absent de la ville en base.",
    "05023": "Décret 73-651 ; ligne de l'ancienne limite de Puy-Saint-Pierre pour 1974-1988 (commune associée comptée deux fois en base).",
    "04112": "Décret 85-127 (1985) ; régime 1973-1985 (décret 73-714) tracé sans ancres ; ligne de Saint-Martin-les-Eaux pour 1974-1980.",
    "04070": "Décret 73-714 ; régime 1973-1985 tracé à part (ville absente de la base à ces dates).",
    "03095": "Décret 85-82 (1985) ; commune entière sans canton de 1973 à 1985.",
    "06004": "Décret 85-143 (1985) et régime 1973-1985 (décret 73-811) ; Antibes-Sud / Antibes-Centre à vérifier.",
    "06027": "Décret 85-143 (1985) et régime 1982-1985 (décret 82-79).",
    "06029": "Décret 85-143 (1985) et régime 1973-1985 (décret 73-811) ; îles de Lérins ancrées au Centre.",
    "06030": "Décret 82-79 (1982) : avenues du Général-de-Gaulle (« Charles-de-Gaulle »), chemin de l'Olivet, avenue Franklin-Roosevelt ; fractions en base seulement depuis 1998.",
    "06069": "Décret 85-143 (1985) ; ligne droite finale menée à la cote 290,4 (chemin du Piéchal) plutôt qu'au toponyme « fontaine de l'ormeau » (32,5 ha d'écart) : à confirmer.",
    "06083": "Décret du 21 février 1997 : avenue de Prades, D22, ligne 63 kV, corniche des Serres de la Madone, voie ferrée, D22 jusqu'à la mer ; « route de Sainte-Agnès » lue comme la D22 (5,3 ha en jeu), à confirmer.",
    "57227": "Décret 84-1235 : portion nord (CD 32 B, voie ferrée du puits Simon, chemin du château d'eau) à Stiring-Wendel ; repères disparus, ligne schématique par le puits Simon et les restes de la voie. Portion nord 103,9 ha sans logement, population légale nulle. À reprendre sur un plan de 1984.",
    "57606": "Décret 84-1235 : voie romaine en forêt de Zang, de L'Hôpital à Hombourg-Haut, absente de la BD TOPO ; approchée par la limite IRIS Cité Arcadia / ZAC Nord (mêmes bouts, 90 % sur des chemins forestiers). Population : I 14 992 / 14 867, II 1 357 / 1 411. À confirmer.",
    "59350": "Gaudillère : 1858-1889 (5 cantons) et 1889-1941 (8 cantons), ancres datées ; morceau sud du Sud-Est au Nord-Est puis à l'Est (correction d'Adrien). Fin du régime de 1889 et limites de 1994 à vérifier. Repris en décembre 2026. 1801-1858 et 1941-2013 (contrôle par les bureaux de vote). Question : limite Sud / Sud-Ouest par la rue du Faubourg-des-Postes, 68 ha, à reprendre aussi pour 1889-1941 ?",
    "59512": "1815-1892 sur le plan AM Roubaix 6Fi21/2 de 1886 (Est, Ouest) ; Gaudillère 1892-1982 (A-B, C-D) ; 1994-2013 sur le plan 6Fi82/15 (quatre cantons) ; 1982-1994 sans coupe. Repris en décembre 2026. 1982-1994 : lignes de Gaudillère.",
    "59599": "Gaudillère 1895 (A-B, B-C), supposé valable jusqu'en 2013 ; Nord-Est absent de la ville en base de 1968 à 1982. Repris en décembre 2026. 1801-1895 : DÉDUCTION, ligne B-C de 1895 ; la loi du 20 juillet 1895 tire le Nord et le Nord-Est du « canton nord actuel ».",
    "67482": "Décret du 22 janvier 1962 (cantons 1 à 8, rue par rue) et décret 73-670 (cantons 9 et 10). Fossé des Remparts, canal du Rhône au Rhin (bassins et quais), canal de la Marne au Rhin, Ill, Ziegelwasser et Rhin Tordu. Écrit pour 1992-2013 seulement (base vide de dix fractions avant 1992). Population : sept cantons à ±5 % ; 7e +26 %, 8e −38 %, 10e +14 % (Neudorf) : question pour Adrien. Repris en décembre 2026. 1801-1880 : index des rues par canton des recensements de 1836-1866 (Archives d'Alsace) ; 1880-1962 : Gaudillère p. 503 ; 1962-1973 : décret du 22 janvier 1962. Fractions sous les codes de Saverne et de Truchtersheim en 1968-1973, à retirer (§ 224). Circonscriptions de 2012 (ordonnance 2009-935) : canton 7 partagé entre la 1re et la 3e par la route d’Oberhausbergen et la voie ferrée (§ 243).",
    "71076": "Gaudillère 1876-1986 : la Saône ; Chalon-Ville / Chalon-Périphérie (décret 73-769) absents de la base, non tracés. Repris en décembre 2026. 1973 et 1985 : la Saône et les décrets. Chalon-Nord absent de la base de 1973 à 1985 (§ 224).",
    "59606": "Gaudillère : découpage de 1801, supposé valable jusqu'en 2013 ; Est absent de la ville en base de 1968 à 1982.",
    "59650": "Gaudillère 1892, prolonge A-B de Roubaix ; la base met aussi une fraction de Roubaix-Ouest de 1892 à 1941, que le texte ne connaît pas.",
    "72181": "Gaudillère 1801-1892 dans le Mans d'avant 1855 : la Sarthe et la Cité (Le Mans-2 ouest + Cité, Le Mans-1 est) ; 1855-1892 : terres annexées = Le Mans-3 (précision d'Adrien). 1892-1967 : Sarthe, détour de la Cité (rue Barbier, pont du Greffier) et voie ferrée de Paris : Le Mans-1 nord-est (confirmé par Adrien), Le Mans-3 sud. Base vide de 1941 à 1982. Décret 67-669 du 8 août 1967 : six cantons 1967-1982 (Nord, Centre, Est, Sud, Sud-Ouest, Nord-Ouest), 7 lignes 72181-1967-* (Sarthe et voie ferrée de 1892 reprises, détour de la Cité par Denfert-Rochereau et Wilbur-Wright, rue Poitevin … avenue Bollée, rue Gambetta … rue de Beaugé, Huisne … avenue du Docteur-Jean-Mac, D304) ; codes des fractions à valider. Repris en décembre 2026. 1982-2013 : dix lignes.",
    "63113": "Gaudillère 1801-1982 (A-B, C-D, E-F) : Est, Nord, Sud, Sud-Ouest ; ravin de Chanturgue, chemin de Haut-de-Chanturgue et rue de Coumon approchés par les chemins. 1982-2013 : décret 82-122 (JO du 4 février 1982), neuf cantons, seize lignes (cartes/sorties/decoupes/63113_clermont-ferrand/), lu avec le plan des Archives municipales 1930 W 7 « découpage cantonal » (1982) : limites de sections cadastrales des coteaux de Chanturgue (mêmes lettres au Parcellaire Express 2026), boulevard Edgar-Quinet jusqu'à la voie ferrée (la rue de la Charme actuelle est dans Montferrand). Est 2 038 ha, Nord-Ouest 500, Nord 488, Montferrand 334, Sud-Ouest 239, Centre 238, Sud-Est 214, Sud 141, Ouest 112. Pas de contrôle de population (IRIS sans rapport avec ces cantons).",
    "49328": "Gaudillère : la Loire, îles au Nord (rive sud de tous les bras), sauf l'île de l'est (16 ha) au Sud (correction d'Adrien), de 1963 (Nord-Est → Allonnes) à 2013. 1801-1963 (13 décembre 2026) : arrêté du 27 brumaire an X (Rondonneau t. 8, p. 584-585) : Sud = rive gauche ; Nord-Est / Nord-Ouest = rue de Rouen (route de Vernantes) depuis le pont de la Croix-Verte, puis le bras nord de la Loire, l'île Poumau au Nord-Ouest.",
    "73065": "Gaudillère 1860-1973 (Boisse … faubourg Montmélian) sur la commune d'avant 1961 ; 1961-1973 : ancienne limite, terres annexées (Bissy, Chambéry-le-Vieux) sans fraction en base (La Motte-Servolex). 1973-2013 (13 décembre 2026) : décrets du 2 août 1973 et du 23 janvier 1985 (JO au disque) ; rue du Cheminet et avenue du Bourget-du-Lac (1973) lues comme rue Fleming et avenue des Landiers ; Sud-Ouest absent de la base avant 1985.",
    "66136": "Gaudillère : enclave urbaine de Perpignan-Ouest (1870-1973) ; décret 73-819 : Perpignan-I à VI dans la ville (1973-1982), VI = l'ancienne enclave. Numéros de la base supposés = I à VI. Régime de 1982 (9 cantons) à tracer. Repris en décembre 2026. 1982 et 1985 : dix et onze lignes. Question : 655 ha à l'est de l'avenue de Boussiron laissés au III, 153 ha au nord de la Têt au IX. Cantons absents de la base de 1973 à 1998 (§ 224).",
    "65440": "Gaudillère 1801-1853 et 1853-1973 (Nord à l'ouest, arbitrage d'Adrien) ; décret 73-729 : Tarbes-I à V dès 1973 (la limite de 1853 reste l'axe). Numéros de la base supposés = I à V.",
    "19272": "Gaudillère : la Corrèze (Nord à l'ouest, Sud à l'est), 1808-1982 ; décret 82-120 : Tulle-Urbain-Nord / Sud dès 1982, chemin du Monteil approché de hameau en hameau.",
    "53147": "Gaudillère : la Mayenne (Est rive gauche, Ouest rive droite), de 1802 à 2013 ; les deux fractions inscrites de 1941 à 1992 par sql/112.",
    "79191": "Gaudillère (sans date) : Niort-1 / Niort-2 dans la commune d'avant 1964, tracée pour 1870-1964 ; décret 73-673 : Nord, Ouest, Est dès 1973. Rien entre 1964 et 1973. Repris en décembre 2026. 1964-1973 : par les anciennes limites communales.",
    "82112": "Décret 73-676 : boulevards Camille-Delthil et Delbrel, avenue Cayrou, de la voie ferrée au Tarn ; au-delà, rien dans le texte : variante D choisie par Adrien (droite plein nord jusqu'au bord, rive gauche du Tarn entière à I ; I 47 % de la population contre 46,3 % légal ; I touche Montesquieu sur 5,2 km). Fractions absentes de la base de 1973 à 1992.",
    "84087": "Arrêté de l'an X : ancienne RN 7 (route de Lyon), rues de l'Ange (Victor-Hugo), de la Poulasserie, grande place (République), Pillerie, Fusterie, place du Cirque (Frères-Mounet), Pourtoules, puis RN 7 vers Avignon ; Poulasserie et Pillerie non retrouvées. 1801-2013, aucun texte ultérieur.",
    "77288": "Décret du 28 octobre 1975 (limite dès 1976) ; Gaudillère concorde sauf à l'est (rue d'Estienne-d'Orves), où l'on suit le décret. De 1801 à 1976, la Seine (arrêté de l'an X), par le bras sud : l'île Saint-Étienne au Nord (choix d'Adrien, 4 décembre 2026).",
    "77284": "Décret du 28 octobre 1975 (JO 9 novembre 1975), même énumération que Gaudillère : canal de l'Ourcq par le sud de sa boucle, puis déversoir vers la Marne. Fractions en base à partir de 1994.",
    "62570": "Décret 84-1236 (1985), même énumération que Gaudillère : Rouvroy à l'est, Avion à l'ouest ; D50E2 (ex-C.D. 50 E) reprise hors réseau. Fractions en base à partir de 1992.",
    "62160": "Gaudillère 1958 (Nord / Sud, gardée jusqu'en 2013), décret 84-1236 (Nord-Ouest, 1985) et décret 91-217 (Le Portel, 1992). En base, le Nord de 1968-1973 est rangé sous « Calais-Nord-Ouest ». Repris en décembre 2026. 1869-1958 : HYPOTHÈSE, ligne de Gaudillère (59,7 % de la population contre 60,8 % en 1968). Avant la loi de 1869, un seul canton.",
    "62498": "Gaudillère 1902 (base : 1904) : route de La Bassée, avenues Bollaert et Maës, route d'Arras ; fin posée en 1949 (Lens-Ouest devient Liévin), à confirmer. Décrets 62-5 et 91-217 (AM de Lens, 44W10 et 30W230) : trois cantons 1964-1992 et 1992-2013 ; voie ferrée des Houillères relevée sur l'orthophoto 1950-1965 (10-25 m) ; rue du Canal (nouvelle) disparue, droite de 370 m. Nord-Ouest absent de la base de 1968 à 1992.",
    "60175": "Décret 73-668 : l'Oise, bras principal ; île Saint-Maurice à Creil-Sud (précision d'Adrien). Fractions en base seulement à partir de 1998.",
    "13055": "Gaudillère 1801-1886 (six cantons), 1886-1901 (huit) et 1901-1973 (douze) : quinze lignes. Limite par l'Huveaune vers l'amont et numéros 6/7, 8/9, 10/11 à confirmer sur le plan (variante aval prête). Traverse de Chaudelle introuvable. Fin de la limite est par les talwegs des vallons. Rien en base de 1941 à 1973. 1973-1982 (décret 73-812, vingt cantons) et 1982-2004 (82-119, vingt-deux) : 22 et 29 lignes, unités provisoires C13-Marseille-* (sql/194, 195) ; limites de 1982 souvent prises aux arrondissements IRIS (le texte les nomme). 2004-2013 (décret 2003-156, vingt-cinq cantons, sql/196) : 57 lignes, dont les 33 limites d'arrondissement IRIS ; jonction Micocouliers / Petit-Fontainieu (14e) en ligne droite ; contrôle par la population : 24 cantons sur 25 à ±6 %, Mazargues court de 2 850 habitants (quartier Sévigné-Trioulet ?).",
    "17306": "Gaudillère : limite Est / Ouest (rue des Chevreuils, boulevard de la Perche, boulevard Champlain, rue Font-de-Cherves, boulevard de la Grandière), posée 1985-2013. Place du Marché sans nom dans la BD TOPO ; allées Pastourelle et Raguideau longées par leur pied. Rien en base de 1973 à 1985.",
    "21231": "Gaudillère 1907-1973 : A-B (route de Langres, Godrans, Berbisey, cours du Parc) et C-D (rue de Corcelles, Liberté, Jeannin, boulevard de Strasbourg), qui partagent la rue Bossuet. Nord et Est sûrs par les contacts ; Sud (sud-est) et Ouest (sud-ouest) par les noms, à confirmer sur le plan. Décret 73-813 (huit cantons, 1973-2013) : sept lignes, dont quatre reprennent en partie A-B et C-D ; « rue de Courtrai » = rue de Bruges (décret de 2014) ; RD 107 = route de Chevigny par Mirande, chemins de Mande et des Cailloux relevés sur la carte IGN de 1950. VI, VII, VIII attribués par les seuls noms de 1999. Rien de tracé pour 1815-1907 (Est, Nord, Ouest). Repris en décembre 2026. 1801-1907 : lecture de l'an X, bande sud-est approchée.",
    "39300": "Décret 73-659 (1973) : rue des Salines … rue du Vignoble, boulevard de l'Europe suivi vers le nord-ouest jusqu'à la limite (sens non dit par le texte, à confirmer : tout l'est de la commune va au Sud).",
    "79329": "Décret 73-673 (1973) : remparts du parc Imbert, rues, voie ferrée jusqu'au passage à niveau de la route de Launay, puis boulevard Helensburgh lu comme le C.D. 63 jusqu'à la D63E, limite de Louzy (à confirmer).",
    "22278": "Gaudillère : le Gouédic vers l'aval (jusqu'au Gouët), puis les rues jusqu'au boulevard de l'Atlantique. L'arrêté du 5 brumaire an X (lu dans Rondonneau, Gallica à collationner) donne la même ligne (« fontaine à Loup » = passage de la Fontaine-à-Loups, « grande route de Brest » = Corderie – Ribot – Atlantique) : posée 1801-1982. Le morceau sud touche Ploufragan (canton 1) sur 5,9 km. Décret 82-54 : Nord / Ouest / Sud, trois lignes (Vieille Côte du Gouët – Trois-Frères-Le-Goff – rue Saint-Jacques ; Saint-Gilles … escalier de la Chalotais, Gouédic, avenue Corneille … chemin des Courses jusqu'à la mer ; Martray – Fardel – Parc – Brest – Quintin – Pierre-Sémard, voie ferrée, chemin des Eaux-Minérales). Populations (IRIS au prorata des logements) à 0,9 point au plus des fractions INSEE.",
    "33063": "Gaudillère 1801-1973 : cinq lignes A-B à I-J de la limite à la Garonne (axe du Jardin public en ligne droite, la Devèze couverte en ligne droite sur 423 m) et la Garonne ; rive droite au 5e de 1865 à 1888, puis 7e. Ancienne limite de Caudéran posée 1965-1973 (déduction : Caudéran au 2e). Numéros du nord au sud, à confirmer sur le plan. 2e et 6e absents de la base en 1968-1973. Décret 73-657 : huit cantons de 1973 à 2013 (aucun décret ensuite), rues prolongées en droite des quais à l'axe de la Garonne ; « rue d'Ornano » prise par le cours Maréchal-Juin (853 m). Bordeaux-VIII absent de la base avant 1982. Rive droite au canton de Cenon de 1815 à 1865 (fraction #3319, § 237).",
    "26362": "Décret du 28 janvier 1964 (Nord/Sud), 73-718 (I à III), 84-1224 (I à IV) : six lignes ; 1964 et 1973 absents de la base (ancres datées) ; population INSEE 2011 à 0,5 point en 1985 ; le sud du centre hospitalier de 1973 lu par 1984 (bd Maréchal-Juin, D261).",
    "27056": "Décret 85-145 (JO 1er février 1985 p. 1380), Est/Ouest de 1985 à 2013, une ligne : voie ferrée Paris-Caen, rue Lemoing au-dessus du tunnel, place de Verdun, bd Sylla-Lefèvre, bd de Normandie, rues de la Concorde, de Rouen, Louis-Gillain ; population à 0,7 point ; fractions en base seulement depuis 1992.",
    "27375": "Décret 82-56 (JO 22/01/1982 p. 337) : Eure en aval de la rue de Bigards puis rues jusqu'à Massacre ; prolongée sans texte par la route de la Haye-Malherbe jusqu'à Tostes ; population 48,4 % au Nord contre 48,8 %. Ville sans fraction en base de 1982 à 1992.",
    "27229": "Gaudillère 1863-1870 et décret 82-56, confirmés par le plan Quettier de 1889 annoté par Adrien (16 novembre 2026) : limite du Nord posée 1815-2013 ; les trois limites de 1982 (Est, Sud, Ouest) posées 1982-2013. Rue de la Résistance et pont Eiffel introuvables (205 m de raccord). La ligne ne passe pas par les points triples (Parville, Gravigny).",
    "28085": "Gaudillère 1928-1940, posé 1870-1973 (Nord / Sud). Décrets 73-719 (quatre cantons) et 82-27 (le Nord-Ouest devient Mainvilliers), mêmes limites dans la ville : trois lignes 1973-2013 autour de deux nœuds (Fbg-St-Jean, Croix-Thibault), la partie est reprise de 28085-1. Impasse Saint-Jean introuvable : couloir le long de la voie ferrée (autres lectures 0,7 à 10,9 ha). Rien en base pour la ville entre 1973 et 1998. 1801-1870 : même ligne, en hypothèse (l'an X ne donne que les communes rurales).",
    "30007": "Gaudillère 1958-1986 (Est / Ouest, posée 1858-1973) ; décret 73-721 : Ouest reprise avec l'axe du Grabieux et limite Nord-Est / Sud-Est (passage inférieur, avenue d'Alsace, chemin des Pins, voie ferrée, Mazoyer, Joliot-Curie, 311 A Gagarine, chemin rural 27 lu par les Pâquerettes et Marcel-Pagnol, chemin du Viget), 1973-2013. « Avenue Paul-Langevin » de 1973 lue sur l'avenue d'Alsace, à confirmer. Rien en base de 1973 à 1992.",
    "31555": "Gaudillère 1801-1973 : la Garonne (bras ouest, 203 ha d'îles au Sud), A-B et C-D, 4 cantons. Décret 73-815 : 15 cantons, 1973-2013, 15 lignes (G, A-B, C-D reprises + 12 du décret) ; rue Marengo, rue Lacépède, ESA de Purpan (lue comme la rocade) et usine d'épuration de Ginestous approchées. Rien en base de 1973 à 1998.",
    "34032": "Gaudillère 1801-1973 : une ligne, de la D28 (route de Bessan) à l'ex-RN 9 (D609) par le Pont-Vieux. Chemin de Marseillan et rue du Pont-Vieux identifiés par la géométrie. Béziers-1 au nord (confirmé par Adrien). Décret 73-722 (I à IV, 1973-1985) : I îlot central (ligne fermée), II/III/IV par le Bagnols, la voie ferrée et la D609 ; décret 85-146 (1985-2013) : poche Wilson-Castelbon de IV à I (46 ha). Noms lus par le décret de 2014 ; fin de la ligne II/IV (droite de 254 m) et carrefour Luch-Viargues approchés. Rien en base de 1973 à 1992.",
    "34172": "Gaudillère 1801-1973 : contour fermé du 1er canton (Écusson, 29 ha), A-B (route de Ganges) et C-D par l'ancienne voie ferrée de Paulhan (plan de Gaudillère), dont 283 m en ligne droite. Limite d'avant le chemin de fer non décrite. Décrets 73-722 (9 cantons, 12 lignes, 1973-1985 ; le I garde l'îlot de 1801) et 85-146 (10 cantons, 18 lignes, jusqu'en 2013 ; le 91-213 ne touche que le rural) ; IV en deux parts, X en deux parts. Voie ferrée de Béziers lue sur la ligne principale (198 ha), chemin de Moularès lu vers le nord (46,6 ha), I/VI 1985 par le texte contre les IRIS (9,5 ha). Rien en base de 1973 à 1992.",
    "35238": "Gaudillère 1801-1973 (texte titré Reims par erreur) : A-B et la Vilaine, quatre cantons, ancres par les noms (plan). Prolongement de la rue Tronjolly : 262 m en ligne droite. Communes rurales de 1870-1941 décalées en base. Décrets 73-723 (I à X, 1973-1982) et 82-80 (VII-1 / VII-2, VIII-2 urbain ; noms de 1985), 17 et 18 lignes reprenant la géométrie de 1801 là où les voies sont les mêmes. CHR de Pontchaillou (34 ha) à IV et bande de Vezin à III, à confirmer. Rien en base de 1973 à 1992.",
    "37261": "Gaudillère 1801-1956 : la Loire par l'axe du bras nord (îles au Centre) et A-B (rue de la Victoire, boulevards Béranger et Heurteloup), prolongée par le bras sud jusqu'à La Riche (île Simon au Centre, déduction, 16,5 ha). 1973 (D. 73-724, six cantons), 1982 (D. 82-58, Nord dédoublé), 1985 (D. 84-1227, Centre agrandi) au JO, 23 lignes ; Loire prolongée à l'est par l'ancienne limite de Saint-Symphorien (déduction), bras nord du Cher, ancienne ligne des Sables (axe du tram). 1956-1973 non tracé : décret du 4 août 1956 par quartiers, sans limite (plan des lieux). Val-du-Cher et Nord-Ouest absents de la base avant 1985. Repris en décembre 2026. 1958, 1964 et 1970 : textes des décrets, lus par quartiers.",
    "38053": "Décret 85-92 (JO 25 janvier 1985), que Gaudillère abrège. Canal du Mouturier absent de la BD TOPO : pris pour le cours aval du Bion (à confirmer). Route d'Italie = avenue Professeur-Tixier (C.D. 54). Stade Berliat, mur sud du CES Pré-Bénit.",
    "38169": "Décret 85-92 (JO 25 janvier 1985), que Gaudillère abrège. Rue Yves-Farge interrompue : 87 m franchis en ligne droite. Boulevard Paul-Langevin suivi par sa chaussée nord-est. La base n'a les fractions qu'à partir de 1998.",
    "42218": "Gaudillère : A-B (1857-1973, Grand'rue et D1082) et C-D (1860-1973 ; posée dès 1857 parce que la base a quatre fractions dès 1815, deux par canton, invisible avant 1860), quatre cantons. Anciennes limites de Terrenoire, Saint-Victor et Rochetaillée posées pour 1969-1973 : morceaux sans ancre (double compte de l'ANR). Décret 73-662 (1973-2013) : neuf cantons, A-B et C-D reprises, sept lignes nouvelles (Weygand = rue Jean-Rostand, Isly = rue André-Ruel, Claude-Martin = rue des Mineurs-de-la-Chana, anciennes limites de Terrenoire et Rochetaillée). Population IRIS à 0,5 point au plus des fractions légales. Base : quatre fractions seulement de 1973 à 1985 (a_inscrire n° 158) ; recette au 1857 sans ancre. Repris en décembre 2026. 1801-1857 : le Furan, pris par la Grand'Rue faute de l'ancien lit.",
    "43005": "Fusion avec Vabres (arrêté du 28 décembre 1965), limites cantonales inchangées : ancien contour de Vabres (ANR), 1965-2013, source main. Cayres 1 392 ha (ancienne Alleyras), Saugues 1 110 ha (ancienne Vabres). La ligne suit l'Allier à 31 m en moyenne. Base : la commune entière à Saugues 1968-1973 (a_inscrire n° 159).",
    "43040": "Décret 84-1230 (1985-2013) : Nord au nord de la D588 (ex-RN 588), av. Jean-Jaurès, bd Desaix, rues de Nozerines (« Nazarines »), de Geste, d'Allier, de l'Abattoir, puis D588 (av. de Lamothe). Nord 707 ha, Sud 642 ha. Ligne à 91 % sur la limite des IRIS Nord et Sud ; IRIS 45,7 % au Nord contre 45,8 % légal. Ville sans canton en base de 1973 à 1985 (a_inscrire n° 160).",
    "43157": "Gaudillère et décret du 2 août 1973 : limite Nord-Ouest / Sud-Est 1802-1973 (faubourg Saint-Jean, place du Pallet, rue Ronzon ; prolongement par le sentier et le chemin du 18-Août, à confirmer). Cinq cantons 1973-2013 : même ligne, plus rues Lafayette et Henri-Pourrat (Nord / Ouest), Portail-d'Avignon … avenue des Belges et D373 (Est / Sud-Est), Crozatier … Dolaizon, avenues Foch et Marcet, ancienne RN 88 = D188 (Sud-Est / Sud-Ouest). Population IRIS à moins de 85 habitants des légales. Est, Ouest, Sud-Ouest absents de la base de 1973 à 1985 (a_inscrire n° 61).",
    "44143": "Décret 73-725 (1973-2013) : la « RN 23 bis » est la route de Pont-Rousseau vers Bouguenais de la carte de 1950 (av. de la Libération, rues Victor-Fortun, de la Chesnaie, de l'Aérodrome). Rezé 486 ha au nord-ouest, Bouaye 1 078 ha. IRIS au prorata des logements : 34,0 % à Rezé contre 33,9 % légal. Ville sans canton en base de 1955 à 1985 (a_inscrire n° 161).",
    "44162": "Décret 82-59 (1982-2013) : avenue des Thébaudières depuis la route de Vannes (ex-RN 165) jusqu'au quai Émile-Cormerais (ex-CD 107) à la limite d'Indre. Les voies communales numérotées sont lues par le décret de 2014 et la carte de 1950 (Mérimée, Rabelais, Franklin, Porte d'Armor, Vasco-de-Gama, Vigneau, Souvenir-Français, Plessis-Bouchet). « À l'Ouest » du JO est une coquille : 54,5 % de la population à l'Est contre 54,2 % légal. Est 832 ha, Ouest-Indre 2 165 ha. Ville sans canton en base de 1973 à 1985 (a_inscrire n° 162).",
    "45234": "Décrets 73-726 (cinq cantons) et 82-81 (six). 1982 : Loire, Dhuy (107 m dans l'étranglement vers La Source), rues Royale et Bannier, bd de Verdun et rue Émile-Zola, Rocheplatte … Hauts-Champs, bd Victor-Hugo, Chaude-Tuile, voie ferrée, Bellebat, Saint-Marc ; population IRIS à 0,2 point des légales (sauf Carmes / Saint-Marceau, lit de la Loire). 1973 : Loire, mails (Jean-Jaurès, Rocheplatte, Verdun ; Motte-Sanguin … Alexandre-Martin), Émile-Zola, Victor-Hugo ; limite I / II prise à 1982. 1815-1973 : mêmes lignes, en hypothèse (décret de 1806 non lu). III, IV, V absents de la base 1973-1982, NE / NO / Sud de 1941 à 1973 ; La Source dans le contour d'avant 1959 (a_inscrire n° 164).",
    "46042": "Arrêté du 13 brumaire an X : « du port Saint-James au pont de Nolandre (Valentré), rue Saint-James et celle de Portal-Guarel » = pont Valentré, rue du Président-Wilson, Joffre, place Chapou, rue Saint-James ; hors de la ville, prolongements du décret de 2014 (route de Trespoux … route de Lacapelle ; pont de Cabessut … route de Villefranche, à 61 m du point triple Lamagdelaine / Arcambal), en hypothèse. Décret 84-1231 : rues Caviole, Émile-Zola, côte des Évêques, Lot. Population 1985 par logements : NE 30,5 / NO 35,2 / Sud 34,3 % contre 32,2 / 34,6 / 33,2 légal. Atome entier en double au Nord 1968-1985 (a_inscrire n° 165).",
    "46102": "Arrêté du 13 brumaire an X : Est = section de la Liberté, Ouest = section de l'Égalité, sans limite. Ligne sur les IRIS (décision d'Adrien) : l'Est est l'îlot Centre ancien + Zone urbaine Est (118 ha, 39,9 % de la population contre 41,9 % légal) ; il ne touche ni Lunan ni Viazac. Ligne de 2014 et raccords aux points triples écartés (45 à 52 %). Gaudillère à chercher (a_inscrire n° 166).",
    "47001": "Arrêté du 7 brumaire an X (Rondonneau t. 8) : nord « borné par le grand chemin de Villeneuve, les rues du Foy, des Cornières, de Garonne et du Pont-Long » ; ligne de 1973 reprise (rue du Foy et grand chemin non identifiés, C en hypothèse). Décrets 73-663 (Centre, Est, Nord, Ouest : passerelle, Lomet… boulevard de la République, place du 14-Juillet ; cours du 14-Juillet, Stalingrad, Gaillard ; Jean-Jaurès ; Gambetta… Leclerc) et 84-1232 (Henri-Barbusse et voie Bordeaux-Sète). IRIS 98-100 %, populations à 1 point. Base : Nord, Ouest, Sud-Est absents avant 1988.",
    "47157": "Décret 73-663 (Est / Ouest, 1973-2013) : Garonne depuis Saint-Pardoux, bd Richard-Cœur-de-Lion depuis l'embouchure du Trec … rue des Isserts, puis la « limite de la zone d'agglomération » lue avec 2014 (Anatole-France, Sigalas, Bouvreuils, Lagassat) et les chemins ruraux (Lagassat, VC 505, Juvelin, Belloc-Charrié, Saint-Avit) posés sur la limite IRIS qui les suit. Mauvezin associée 1972-2003 : route Lalimant jusqu'aux Escarreys. Population Est 50,6 % contre 50,3 %. Base : rien de 1973 à 1988.",
    "47323": "Décret 73-663 (1973-2013) : Nord = rive droite du Lot, Sud = rive gauche. Axe du bras principal (trace_eau), île de 2,1 ha au Nord. IRIS 100 %, populations IRIS 14 881 / 8 495 contre 14 693 / 8 539 légales. Base : rien de 1973 à 1988.",
    "48095": "Décret 82-30 (1982-2013) : Nord = rive droite du Lot + la bande entre le Lot et les arcs nord et ouest des boulevards (Père-Coudrin depuis le pont Paulin-Daudé, Britexte, Lucien-Arnault, Théophile-Roussel, Foch, Pont-Roupt jusqu'au pont Roupt) ; la vieille ville au Sud. Population Nord 57,4 % contre 59,6 % légal. Base : 4814 nommée « Mende » jusqu'en 1999 (a_inscrire n° 170).",
    "44184": "Décrets 73-725 (Est / Ouest), 82-59 (Ouest divisé en Centre et Ouest-Pornichet) et 85-130 (deux secteurs du Centre à l'Ouest). Ligne Est : prolongement de la rue Vasco-de-Gama, voie ferrée, rue Charles-Longuet (CV 205), route de Guindreff, parallèle à la rue Albert-Camus, bd Jean-de-Neyman (ex-bd de l'Hôpital), centre-ville, avenue du Pertuis, axe de la forme-écluse Joubert. Ligne Centre / Ouest : de la place Brichaux à la limite de Pornichet. 1985 : Est 859 ha, Centre 3 032 ha, Ouest 1 118 ha ; population 30,2 / 37,0 / 32,8 % contre 30,6 / 36,7 / 32,7 % légal. Ville sans canton en base de 1973 à 1985 (a_inscrire n° 163).",
    "44109": "Gaudillère 1801-1908 (cinq lignes, six cantons) et 1908-1973 (7e canton = ancien Chantenay au sud des boulevards Ingres et Chabas ; Doulon au 2e). Numéros d'après le plan de 1908-1973. Décret 73-725 (dix cantons, 18 lignes) et décret 85-130 (Nantes-XI, le Cens ; 19 lignes) tracés au routeur sur les voies des décrets ; boulevard de Mauves = Prairie-de-Mauves (hypothèse). Population IRIS : huit cantons sur onze à 1,5 % des légales, IV +3,3 %, VI -2,6 %. I, VIII, IX, X absents de la base de 1973 à 1985 (a_inscrire n° 58).",
    "49007": "Gaudillère 1801-1964 : la Maine (prolongée par la Mayenne, île Saint-Aubin au Nord-Est : déduction gardée par Adrien le 8 novembre 2026 ; elle passe à l'Ouest en 1964, par la Sarthe du texte de 1973) et C-D. 1964-1973 (Nord, Est, Ouest, Sud ; décret sur plan) déduit de 1973 : l'Est est le III. Décrets 73-727 et 75-955 (sept cantons, I/II revu en 1975, 20 ha), 82-61 (VIII), 85-84 (Sud, Centre, Trélazé) : Sarthe et Maine, Ayrault-Carnot, Joffre-Pasteur-Chalouère-Dunant-Victor-Châtenay, Jeanne-d'Arc et voie de Tours, Roë-Foch, Brissac-Ponts-de-Cé, Tardat-Strasbourg-Fulton, Dumesnil-Meignanne, Traquette-Barra-Épinard. Population 1985 à 0,5 point près. Base : 3 fractions de 1964 à 1985 (a_inscrire n° 171). Quatre cantons de 1964 à 1973 en base depuis le 22/12/2026 (Est = 4903, Sud = 4937, § 237).",
    "49099": "Décret du 10 août 1961 (Ouest / Est : D20, Lorraine, Sadi-Carnot, Nationale, Gustave-Richard, République, Hérault, V.O. n° 5), décrets 73-727 et 75-955 (I / II / III, point triple rue Nationale × Puits-de-l'Aire) : I/II par Nationale-Gustave-Richard-Hérault et le chemin de l'aérodrome (lu Pont-de-Pierre, Sophie-Germain, Charles-Lindbergh, Le Pontreau) ; II/III par Nationale-Sadi-Carnot-Lorraine-D20 ; I/III par Puits-de-l'Aire, Tête-Noire, Saint-Bonaventure, Travot, Maudet, la Moine, Vendée, Napoléon-Bonaparte, Sables et RN 160 (D160). Le Puy-Saint-Bonnet (1973) surtout à III. Population à 0,4 point près. Base : Cholet sans fraction avant 1985 (a_inscrire n° 172).",
    "51454": "Gaudillère 1889-1973 : A-B, C-D (voie ferrée de Laon), E-F. Numéros déduits des communes rurales ; droite vers le chemin de Beine et prolongement de l'avenue d'Épernay (1,7 km) à confirmer. 1870-1889 reste à tracer. Repris en décembre 2026. 1973 (73-665), 1982 (82-32) et 1985 : treize, quatorze puis seize lignes. Cantons 5 à 9 absents de la base avant 1985 (§ 224).",
    "54395": "Gaudillère 1801-1879 (A-B, C-D) et 1879-1973 (canton Sud en deux tronçons). Parallèles au sud de la rue des Fabriques et au nord de la rue de la Salle approchées à 30 m ; après le port de Bonsecours, canal jusqu'au bord (déduction). Nancy-Est absent de la base en 1968-1973. 1973-2013 : décret 73-768 (cinq lignes reprises de Gaudillère, corrigées au pont de Malzéville et au 108 boulevard Lobau) ; Nord 373, Ouest 386, Est 363, Sud 372 ha. Population : Nord 24 233 / 23 292, Ouest 31 027 / 31 194, mais Est 16 065 / 27 787 et Sud 33 495 / 23 109 (à vérifier sur le plan des lieux).",
    "57463": "Gaudillère (sans date) : bras mort de la Moselle ; C-D du pont Saint-Georges à la Seille, puis la Seille vers le sud. Posé 1801-1941 (C-D prolongé par la Seille après 1910) ; communes annexées dans leur canton de 1870. Période à confirmer. Repris en décembre 2026. 1961, 1968 et 1982 : Metz-1 et Metz-2 étaient intervertis de 1801 à 1941, corrigé. Metz-Ville 4 absent de la base de 1982 à 1992 (§ 224). Circonscriptions de 2012 (ordonnance 2009-935) : Metz-III partagé par la voie ferrée Nancy-Thionville (§ 243).",
    "59178":"Gaudillère 1922 : la Scarpe canalisée (moyenne Scarpe puis Scarpe) et C-D (Clocher-Saint-Pierre … rue de Sin-le-Noble) ; Ouest / Nord / Sud, 1922-1982. En base, Ouest absent de la ville en 1968-1982. Repris en décembre 2026. 1801-1922 (Scarpe) et 1994-2013 (décret 91-216).",
    "80021": "Décret 73-674 (sept cantons, rue par rue) et décret de janvier 1985 (Fossé-Mancel lu comme la Basse Selle, à confirmer ; CD 7, rues Saint-Fuscien et Paul-Sautai ; Amiens-VIII). 1973 sans ancre (base vide 1941-1985). Population 1985 : I, II, VI, VIII à ±2 % ; III +8 % et IV −12 % (La Vallée, que le texte laisse au III) ; V +13 %, VII −13 %. Repris en décembre 2026. 1801-1973 : quatre cantons ; limite sud approchée. Base de 1968-1973 sous un seul canton (§ 224).",
    "90010": "Décrets de 1967 et 82-85 : le « à l'Est » du Centre de 1982 lu comme la voie ferrée, limite ouest du Centre ; Est et Nord de 1967. Écrit pour 1985-2013 (base). Population : les cinq cantons à ±2 %. 1967-1982 écrit le 15/12 sur le décret 67-672 : le quartier Hatry (fort, à l'ouest de la voie) à l'Ouest, la voie ferrée coupée à la rue Michelet ; Nord et Ouest absents de la base avant 1982.",
    "95585":"Décret 85-153 du 31 janvier 1985 = Gaudillère : boulevard du Général-de-Gaulle … place Suzanne-Valadon (D125, D316 = ex-R.N. 16 déviation) ; Nord-Est / Sud-Ouest, 1985-2013 ; décret de janvier 1976 : Sarcelles-Saint-Brice (ouest) / Sarcelles-Est, 1976-1985, tracé sans ancre (absent de la base) ; décret du 28 janvier 1964 : déviation de la R.N. 16 et route de Groslay, Écouen-Lochères (sud-est) / Sarcelles-Centre (nord-ouest), 1964-1968, tracé sans ancre (absent de la base, a_inscrire n° 52). Ancres de 1964-1968 posées le 20 décembre 2026 (fractions créées par cantons.sql 216).",
    "94037":"Décret 84-1242 = Gaudillère : avenue Pasteur … rue Albert-Guilpin ; ouest à Arcueil, est au Kremlin-Bicêtre, 1984-2013. Entière à Arcueil 1976-1985 (absent de la base).",
    "92048": "Décret 67-590 du 20 juillet 1967 = Gaudillère (vers 1986) : Savignac … rue de Belgique ; la partie nord-est (98 ha) à Issy-les-Moulineaux-Ouest, 1967-2013. Base : fractions seulement depuis 1998.",
    "86194":"Gaudillère (sans date) : Santos-Dumont … avenue Jacques-Cœur, d'un bord à l'autre ; posé 1862-1973 (fixation des limites Nord/Sud → Poitiers-1 à 5). En base, l'atome entier dans le Sud en 1968-1973. 1982-2013 écrit le 15/12 sur le décret 82-94 (sept cantons, onze lignes, routeur de Marseille) ; 1973-1982 sans cantons en base. An X (arrêté du 27 brumaire an X, B. des lois 148 ; Rondonneau t. 8) écrit le 16/12 : rues des Carmélites, du Moulin-à-Vent, de la Regratterie, du Marché-Notre-Dame, Saint-Paul, place de la Cathédrale, rue Sainte-Radegonde ; hors du centre, la ligne de Gaudillère (1801-1862, ancres datées). Repris en décembre 2026. 1973-1982 : décret 73-676. Cantons 3 à 5 absents de la base à ces dates (§ 224).",
    "85191":"Décret 73-773 et Gaudillère (même limite, noms de 1995) : ancienne R.N. 160 (D760 en ville, D160 vers Les Essarts), rues des Sables, Poincaré, Clemenceau, du Président-de-Gaulle, Pompidou ; 1973-2013.",
    "83137":"Gaudillère 1901-1964 (plan de la loi du 8 juillet 1901, p. 647) : A-B et E-F suivent la voie ferrée vers l'est ; C-D monte au Faron (route du Faron, forts, caserne du Centre, Favières). 8327/8328 pris pour les 1er/2e cantons. Base : 1901-1941 seulement. 1973-2013 (13 décembre 2026) : décret 73-771, Toulon-I à IX, 12 lignes (A à K et la voie ferrée) ; V (ancien 2e) par élimination, avec l'Arsenal (enceinte BD TOPO) ; ligne idéale III/IV orientée par la population (30° à l'est du nord), IV/VII dans l'axe du passage Berthelé ; chemin de la Beaucaire prolongé en ligne droite jusqu'à la limite d'Évenos. Populations (IRIS au prorata des logements) à 0,2-5 % des légales 2011. Base : neuf fractions seulement depuis 1998. Repris en décembre 2026. 1801-1901 : HYPOTHÈSE FAIBLE (rue d'Alger, puis entre Saint-Roch et Sainte-Anne d'après deux planches de 1854) ; 1964-1973 : HYPOTHÈSE, plan non publié ; III et V pourraient être intervertis au Mourillon et au Cap-Brun.",
    "78646":"Gaudillère 1801-1964 : A-D (D10, route de Saint-Cyr, rue de l'Indépendance-Américaine, cour du palais en ligne droite, avenue de Paris) et B-C (rue des Réservoirs, boulevard du Roi). Base : 1870-1941 seulement. Décret 67-594 du 20 juillet 1967 : Nord, Sud, Nord-Ouest, Ouest, 5 lignes 78646-1968-* (avenue de Paris ; Montbauron … Jean-Jaurès ; Europe, Foch, Reine, Roi ; avenue du Général-de-Gaulle = ex-avenue Thiers, Royale, Bourdonnais, Édouard-Charton ; voie ferrée de Chartres), 1968-1992 ; 91-222 réunit l'Ouest au Nord-Ouest : 4 lignes 78646-1992-*, 1992-2013 (aucun décret postérieur trouvé). Repris en décembre 2026. 1964-1967 : mêmes limites que le décret de 1967, d'après Gaudillère.",
    "76540":"Gaudillère 1801-1982 (plan de la loi du 27 novembre 1887, numéros lus sur le plan) : boulevards, B-H, G-H, F-H, I-J, la Seine ; île Lacroix au 6e (bras du Pré au Loup). F-H de 1801-1887 approchée par celle de 1887. Base : 1870-1941 seulement. Repris en décembre 2026. 1982-2013 : onze lignes. Rouen 7e absent de la base de 1982 à 1992 (§ 224).",
    "76351":"Gaudillère 1888-1964 (plan de la loi du 7 juillet 1888, numéros lus sur le plan) ; Graville au 4e après 1919, Bléville (1953) et Sanvic (1955) au 6e (déduction). 7627-7629 pris pour les 1er-3e cantons. Base vide de 1941 à 1992. Repris en décembre 2026. 1801-1864 : remparts relevés sur la carte d'état-major (Nord = ancien canton d'Ingouville) ; 1864-1888 : HYPOTHÈSE d'après les lignes de 1888 ; 1982-2013 : décret 82-97, limite V/VI d'après le plan de Gaudillère de 1986 (corrigée le 24 décembre 2026), I/II de 1982-1991 non tracée. Circonscriptions 1928-1940 : 4e canton partagé, loi du 21 juillet 1927 et plan de Gaudillère (76351-c28-1, § 285).",
    "30189": "Gaudillère 1801-1880 (A-B, C-D), 3 cantons ; 1880-1973 HYPOTHÈSE déduite du décret 73-721 (loi du 13 mars 1880 non lue) ; décrets 73-721 (5 cantons) et 82-57 (7, dont La Vistrenque) tracés, 1973-2013 ; « avenue des Arts » lue Roberval + Thalès, CD 133 lu route de Générac. Rien en base de 1973 à 1992.",
    "16015": "Gaudillère 1876-1919 (Charente en aval du pont Saint-Cybard, av. de Cognac, rues L.-Jarraud, de la Corderie, de Montmoreau, av. de Navarre), posé jusqu'en 1982 (décret 73-654 : même limite) ; sens de la Charente et attribution 1er/2e déduits, à confirmer. Décret 82-25 (1982-2013, trois cantons) : bras sud de la Charente pris pour « l'Anguienne », av. de Cognac … place Perrot ; av. Gambetta, bd de la République, bd Chabasse, Liédot, Chanzy ; rues de Montmoreau, de la Quintinie, de Clérac à Sillac, Pierre-Grenet, voie de l'Europe, puis « prolongement de la rue Pierre-Grenet » lu par le décret 2014-195 (droite de 916 m jusqu'au carrefour bd de Bigorre / rue du Petit-Montbron ; 34 à 58 ha en jeu selon la lecture, populations INSEE à 2-3 %, à confirmer sur le plan). Fractions 1941-1982 inscrites par sql/109. 1815-1876 sans coupe, faute de texte.",
    "60057": "Gaudillère 1958 (horizon 1986 = fin de sa connaissance, prolongé à 2013) et décret 82-63 (Nord-Ouest ; ouest par les rivières de Saint-Quentin et de Saint-Just, puis l'Avelon). Aucune fraction en base de 1941 à 1998. Repris en décembre 2026. 1801-1958 : sections de l'an X, puis ligne de Gaudillère.",
    "24037": "Décret 73-656 : la Dordogne (Bergerac-I rive droite, Bergerac-II rive gauche), de 1973 à 2013.",
    "40192": "Décret 73-660 : la Midouze puis le Midou (« le Midour » de la BD TOPO) ; Nord entre Douze et Midou compris ; de 1973 à 2013.",
    "39198": "Décret 73-659 : voie ferrée de Dijon, rues du centre, canal, « avenue de Genève » (= avenue du Maréchal-Juin, ex-RN 5), Doubs jusqu'à son premier contact avec la limite sud ; boucle de rive gauche en aval laissée au Sud-Ouest, à confirmer.",
    "03185": "1858-1973 : le Cher (loi du 17 mars 1858, rive droite à l'Est, rive gauche à l'Ouest ; Gaudillère) ; la base ne fait commencer Est et Ouest qu'en 1863. Décret 73-713, quatre cantons : av. Jean-Nègre (« av. de Bien-Assis »), rues Miscailloux et Raquin, voie ferrée, av. de la République ; le Cher jusqu'au pont du chemin de fer ; rue des Aubéries, av. des Roches, rues du Soleil-Levant et Buffon ; voie ferrée, av. Marx-Dormoy, rues Barathon et de l'Hermitage, voie ferrée de l'est. Décret 82-22 : voie ferrée de Saint-Sulpice (Nord-Ouest). Fractions absentes de la base de 1941 à 1985.",
    "08409": "Décret 73-715, trois cantons de 1973 à 2013 : la Meuse et le boulevard Fabert ; quai de la Régente, rue de Metz, places, rues Pillas et Barré-Faillon, rue de la Garenne (« VC 3 de Sedan à Illy ») ; la Meuse en amont du pont Fabert. Limite Nord / Sud de 1870-1973 : texte à fournir. Repris en décembre 2026. 1801-1846 et 1846-1973 : déduction, à confirmer.",
    "41018": "1815-1973 : la grande rue de l'an X (arrêté du 5 vendémiaire an X : « coupées […] du nord au sud par la grande rue »), lue par la limite I / III de 1973 : avenue de Châteaudun, rues du Bourg-Neuf, Porte-Chartraine, du Commerce, des Orfèvres, Denis-Papin, pont Jacques-Gabriel, avenue du Président-Wilson. Décret 73-661 (1973-1982, --morceaux 4) : la même grande rue jusqu'à la Loire, la Loire, et III / IV par le bd de l'Industrie, l'av. de Vendôme, la voie ferrée, les rues Ronsard et Fénelon, l'Arrou, l'allée de Bégon et la lisière de la forêt (parcelles de 1973 renumérotées). Décret 82-60 (1982-2013, --morceaux 5) : mêmes lignes, et IV / V par l'av. de France, les rues Michel-Bégon, de Tourville, Vasco-de-Gama, Christophe-Colomb, Charcot et Duguay-Trouin, puis l'av. de l'Europe (« rue Nouvelle » ?) jusqu'à la rue Paul-Mahoudeau et l'Arrou ; la « route de Château-Renault » n'est pas identifiée. Fractions de 1973-1992 inscrites par sql/140 (IV de 1973 = unité 4127, qui devient V en 1982 ; IV de 1982 = 4126).",
    "41194": "Décret 84-1228 (1985-2013) : « au Nord du bras principal (Nord) de la rivière la Sauldre ». Axe BD TOPO de la Sauldre classé Principal (bras au nord de l'île des rues Neuve et de l'Enfer). Le bras sud, écarté, donnait 64,4 % de la population au Nord contre 60,9 % légal ; la ligne retenue donne 62,0 %. Ville sans canton en base de 1973 à 1992 (a_inscrire n° 154) : ancres datées.",
    "41269": "Décret 82-60 (1982-2013) : I « au Nord de la ligne de chemin de fer Tours—Brétigny », II au Sud. Axe BD TOPO de la voie ferrée principale (une seule voie en gare, lentille de 0,44 ha), 2,2 km, qui coupe la commune à son étranglement entre le Loir et Saint-Ouen ; la LGV (1990) est écartée. I 1 271,7 ha, II 1 113,0 ha. Logements 37,3 % au Nord contre 42,0 % de population légale (centre ancien au sud). Ville sans canton en base de 1973 à 1992 (a_inscrire n° 155).",
    "42187": "Décret 73-662 (1973-2013) : Nord borné par la rue Pierre-Semard, la voie ferrée du pont de la place du Phénix à la rue de Clermont, le Renaison jusqu'à la Loire, et toute la rive droite de la Loire. Axes BD TOPO ; en amont du confluent, axe du bras principal de la Loire. Nord 1 230,6 ha (dont une bande de rive droite de 10,8 ha sans logement, seconde ancre), Sud 379,4 ha. Logements 62,6 % au Nord contre 62,5 % de population légale. Roanne-Sud absent de la base de 1973 à 1985 (a_inscrire n° 156).",
    "42207": "Décret 84-1229 (1985-2013) : Nord au nord de la RN 498 (M1498), des rues des Tramways, Loubet, Sibert, de la « route de Saint-Étienne » (alias BD TOPO, aujourd'hui esplanade François-Mitterrand), Bonnevialle, Pétin-Gaudet, Thiers, des Côtes, du Général-de-Gaulle, du bd Ennemond-Richard, de l'av. Jules-Ferry, puis de la voie ferrée, avec le crochet Saint-Exupéry / Jules-Verne (poche de 14 ha au sud de la voie). trace_mixte sur les voies ferrées principales, rognée à 10 m (la voie longe la limite à l'est). Nord 2 444,4 ha, Sud 3 067,4 ha. Logements 51,4 % au Nord contre 48,4 % de population légale. Ville sans canton en base de 1973 à 1985 (a_inscrire n° 157).",
    "03190": "1815-1973 : Gaudillère (aucune modification de 1815 à 1985), éprouvée en 1850. Décret 73-713 de 1973 à 1985 (Sud / Ouest, rive gauche à l'Ouest). Après 1985 : Gaudillère reprise faute de texte.",
    "07010": "Décret 73-761, de 1973 à 2013 : chemin de la Croze, rue Saint-Prix-Barou, av. de l'Europe, montée du Savel, av. Daniel-Mercier ; prolongée à l'ouest par le chemin de Combe Lange jusqu'à la limite de Boulieu (déduction, à confirmer).",
     "09225": "Décret 84-1223 (1984), de 1985 à 2013 : l'Ariège depuis la limite de Bézac (bras principal), canal des usines (sans nom dans la BD TOPO, reconnu à sa géométrie), boulevards, rue de l'Hospice-de-Loumet (= rue de Loumet), D119 jusqu'à La Tour-du-Crieu ; ville sans canton en base de 1955 à 1985.",
     "10081": "Décret 85-71 (1985), de 1985 à 2013 : axe des avenues René-Coty et Roger-Salengro, d'un bord à l'autre ; ouest = canton de La Chapelle-Saint-Luc, est = Troyes-IV ; ligne sur une chaussée (0,4 ha d'écart avec la médiane) ; base sans canton de 1985 à 1988.",
     "11069": "Décrets 73-653, 85-72 et du 26 février 1997 (II-Sud), huit lignes sur quatre régimes ; l'Aude comme limite Est/Ouest de 1815 à 1973 est une déduction du décret de 1973, confirmée par Adrien (l'arrêté de 1802 ne donne que les communes) ; 1973-1998 tracé avec ancres datées (ville absente de la base) ; Ouest de 1968-1973 sous le faux code 6912#1109 ; île de 38,7 ha de l'Aude au canton I, à confirmer.",
     "11076": "Arrêté du 13 brumaire an X (Bulletin des lois, p. 443) : « une ligne tirée du sud-est au nord-ouest, et qui passera par le milieu de la grande rue » ; droite à 315° par le milieu de la Grand'Rue, de 1815 à 2013, qui aboutit à 14 m du point triple Souilhanels / Ricaud ; le Nord borde Saint-Martin-Lalande (canton Sud) sur 2,8 km au sud-est.",
     "11262": "Décret 73-653 (1973, Est / Ouest / Sud) et décret 85-72 (1985 : 91,6 ha de l'Ouest au Sud) ; fractions en base seulement depuis 1998, ancres datées ; boulevard de 1848 prolongé de 300 m jusqu'à la Robine, à confirmer sur le plan.",
     "10323": "Décret 73-652 (1973), de 1973 à 2013 : rues Pierre-Sémard (prolongée dans l'axe de la D619 jusqu'au bord), Aristide-Briand, av. Brossolette, voie ferrée, rues du Général-de-Gaulle, de la Boule-d'Or, av. du Château, rue des Boërs, av. Jules-Jacquemin, D440 (ex-RN 440) ; « limite Ouest de la Petite-Béchère » lue comme le côté ouest du parc de la Béchère, à confirmer ; fractions en base seulement depuis 1988.",
     "12145": "Décret 73-762 (1973), de 1973 à 2013 : six voies nommées (av. Martel, av. Jean-Jaurès, place du Mandarous, bd de l'Ayrolle, rue Louis-Blanc, av. du Pont-Lerouge), puis la RN 9 (D809) jusqu'à La Cavalerie, lecture du texte au sud du pont Lerouge (1 949 ha en jeu), à confirmer ; fractions en base depuis 1988 seulement.",
     "12202": "Décrets 73-762 (1973, Est / Ouest : avenue de Paris … avenue de Toulouse) et 82-24 (1982, trois cantons) ; le texte de 1982 ne nomme que RN 88, RN 140 et CD 994 : RN 88 = voies de 1973, RN 140 = avenues du Maréchal-Joffre et de la Gineste, CD 994 = route de Rignac (déduction, à confirmer sur le plan). Aucune fraction en base de 1973 à 1988, ancres datées.",
     "32013": "Arrêté du 9 brumaire an X (route de Toulouse jusqu'au Gers) et ordonnance du 19 novembre 1817 (place Royale, cathédrale, Jacobins, pont de la Treille, route de Toulouse) : une ligne Nord / Sud de 1801 à 1973, la ville de 1801-1817 reprise de 1817, l'ouest repris de 1973 (déduction). Décret 73-765, quatre cantons, 1973-2013 : enclave du Sud-Ouest (55,6 ha) jointe au Sud-Ouest par l'axe de la route du Garros ; route du Garros, chemin n° 10 et rue du Prieuré déduits ; bout ouest arrêté à la limite de Lasséran, à 1,09 km du point triple. Population IRIS / légale à 1,3 point. Base sans fractions de 1973 à 1985.",
     "33281": "Décret 82-29 (1982, Mérignac-I au Nord : avenue d'Arès … avenue du Président-Kennedy), repris mot pour mot par le décret 2014-192 ; de 1982 à 2013. Arès et avenue de Mérignac sont la limite avec Bordeaux ; poche Marne / Vigny / Eyquems / Belfort (47 ha) au Nord, à la lettre. Au-delà du bout de l'avenue Kennedy (aéroport, 2 km), prolongement HYPOTHÉTIQUE par la rue de Beaudésert et l'avenue Marcel-Dassault jusqu'à Martignas (lectures IRIS +496 ha, axe +758 ha au Nord) ; plan à demander. Population −1,5 point au Nord.",
     "33318": "Décret 82-29 (JO 16/01/1982), de 1982 à 2013 : rocade A630, av. Pasteur, rue des Poissonniers, av. Sainte-Marie, av. des Aciéries, rues de Camponac et du Luc, av. Bougnard, av. du Pontet ; au-delà de la rocade, ancien chemin du Pontet jusqu'à la voie romaine (orthophoto 1950-1965, déduction, 2,56 ha de zone d'activités en jeu). Population 53,9 % au I contre 52,5 % légale. Base : Pessac sans canton de 1973 à 1982.",
     "13047": "Décret 91-209 (1991), de 1992 à 2013 : chemin du Moutonnier dès la limite de Fos (route de Fanfarigoule non suivie, 2,95 ha), N569 (A 56), chemins de Capeau et de la Manne, centre-ville, rive de l'étang de l'Olivier, parcelle CB 1 (Parcellaire Express actuel), C.D. 53, chemin du Vieux-Sulauze, canal de Craponne ; « rond-point n° 1 » identifié par sa position.",
     "13005": "Décret 2003-156 (2003), de 2004 à 2013 (fractions en base depuis 2005) : chemin de la Font de Mai, route d'Eoures, A501, av. Roger-Salengro, av. du Garlaban, voie ferrée, chemin de Fenestrelle ; bout sud hors texte, raccord au plus court sur Carnoux (arbitrage du 7 octobre 2026, plateau de Carpiagne à l'Ouest).",
     "13004": "Arrêté du 17 frimaire an X (1801), de 1815 à 2013 : Rhône (déduit), rue du Pont, rue du Marché-Neuf (prise pour la rue Gambetta, 7,1 ha en jeu), canal de Craponne le long des Lices (hors texte, 56,7 ha en jeu), canal du Vigueirat jusqu'à la limite de Fos ; canal de la Vidange introuvable ; texte trouvé par la liste Wikipédia des cantons.",
     "13056": "Décret 91-209 (1991), de 1992 à 2013 : routes de Roseron et de Saint-Macaire (D50C), deux droites par le gymnase Jean-Lurçat, allée de la Garrigue, boulevard des Rayettes, avenue Francis-Turcan, bretelle de l'échangeur, avenue Clément-Escoffier (route de Port-de-Bouc), avenue du Commandant-l'Herminier, chemin de Paradis, A55, axe du chenal de Caronte (hors cible) ; chemin du Maroc non retrouvé (boulevard Marcel-Paul, 1,8 ha) et bretelle à confirmer (4,99 ha) ; tout le sud du chenal à l'Est.",
     "13001": "Décret 82-119 (1982, Sud-Ouest / Centre / Nord-Est), de 1982 à 2013 (cantons en base depuis 1992). Niveau circo en 2012 : ordonnance 2009-935, Nord-Est partagé entre 11e et 14e par la voie ferrée depuis le passage à niveau de la Calade, l'A51, la route de Sisteron et l'artère des Alpes (fractions 320#12-11 et 320#12-14, sql/193). 1801-1982 (13 décembre 2026) : arrêté du 17 frimaire an X (page fournie par Adrien) : route d'Antibes (avenue Henri-Malacrida, cours Gambetta), rues d'Orbitelle (d'Italie) … Grand-Horloge (Gaston-de-Saporta), boulevard, route d'Avignon (R.N. 7) ; bout est au point triple Le Tholonet / Meyreuil. Nord 7 398,8 ha, Sud 11 358,6 ha.",
     "14327": "Décret 82-132 (JO du 6 février 1982, p. 490), de 1982 à 2013 (fractions en base depuis 1998) : boulevards du Grand-Parc et des Belles-Portes, avenue de la Grande-Cavée, D515, avenue du Connétable, rue de l'Abbé-Lucas, boulevard de la Paix, rue de l'Embûche prolongée en droite (844 m, 1,8 ha d'incertitude) ; bande Belles-Portes / D515 (10,8 ha) au sud ; avant 1982 commune entière dans Caen-IV.",
     "14258": "À CONFIRMER, pas de texte de limite. Langevin (1814) et Galeron (Statistique de l'arrondissement de Falaise, 1826, p. 309-312, lus en OCR) donnent les paroisses : Sud = la Trinité et Guibray, Nord = Saint-Gervais et Saint-Laurent, plus le côté droit de la route de Caen et la Frenaye. Ligne (source main) : D658 (route de Caen, avenue d'Hastings), limite de paroisse dans les murs (rues du Camp-Ferme, de Nyon, des Halles ; 4,4 ha de plus au Nord que par l'axe de la route royale), est du parc de la Fresnaye (7 ha d'incertitude), l'Ante jusqu'au bord ; Nord 325 ha au nord-est, Sud 855 ha. INSEE 2012 : 987 habitants au Nord, 7 426 au Sud. Nord et Sud étaient intervertis en base de 1815 à 1941 : rétablis par sql/108, une seule ligne de 1815 à 2013.",
     "15014": "Arrêté du 27 vendémiaire an X (Nord / Sud, trois rues retrouvées sur huit dans la vieille ville) : limite du canton IV de 1973 posée de 1815 à 1973, par déduction des communes rurales. Décrets 73-716, 82-51 et 85-73 (JO) : neuf lignes sur trois régimes, ancres datées ; fractions de 1941 à 1985 et communes rurales de 1973-1985 inscrites par sql/108. Limite II / III de 1982 prolongée de 1,3 km dans l'axe de l'avenue de Tronquières (38 ha en jeu, à confirmer sur le plan) ; rue de Marmiesse prolongée par le chemin du Bousquet (993 m) ; « chemin du cimetière » et « route de Murat » pris sur la D453 et la D117.",
     "15187": "Arrêté du 27 vendémiaire an X : le Nord est « le Faubourg », le Sud « la Ville », sans limite. Tracé : limite des deux IRIS INSEE « Nord » et « Sud » (source iris ; 38,4 % de la population au Nord pour les IRIS comme pour les fractions cantonales), de 1815 à 2013 ; Nord = faubourg, est et sud de la commune, 1 664 ha ; Sud = ville haute et plateau de l'ouest, 1 041 ha. Le partage du territoire rural ne vient que des IRIS : hypothèse avant 1999.",
     "21166": "Décret 73-813 (JO du 17 août 1973), de 1973 à 2013 : bd du Maréchal-de-Lattre-de-Tassigny, rues Jean-Druet, Alfred-Changenet, Armand-Thibaut, Maxime-Guillot, Jean-Jaurès, bd Henri-Bazin ; Dijon-IV 65 ha au nord, Chenôve 680 ha ; « boulevard du Nord » introuvable, pris pour le nord du bd Henri-Bazin.",
     "19275": "Décret 85-129 (JO du 30 janvier 1985), de 1985 à 2013 : limite de Saint-Dézery (368 ha à l'Est, lecture à confirmer ; elle s'arrête à 1,3 km du D159), puis D159, rues du Pré-du-Theil … avenue Carnot, la Sarsonne, boulevards, avenues Thiers et Turgot, RN 89 (D1089) jusqu'à Saint-Angel ; chemin pédestre de Beauregard identifié par hypothèse (4 ha en jeu).",
     "21054": "HYPOTHÈSE à confirmer. Arrêté du 17 vendémiaire an X : Nord = sections de l'Unité et de la Liberté, Sud = Fraternité et Égalité, sans nom de voie. Ligne d'après le plan des sections de 1796 (Archives municipales, trois sections seulement) dans les murs, déduite au-delà jusqu'aux points triples Savigny / Chorey et Pommard / Bligny. Le Nord est à l'OUEST, le Sud à l'EST.",
     "10387": "Gaudillère, trois axes, avancés à 1815 (commune de 1 034 ha avant 1856, ancre de Troyes-2 déplacée) ; décret 73-652, sept cantons de 1973 à 2013 (le décret 85-71 ne change rien dans la ville). Aucune fraction en base de 1973 à 1988. Rue du Grand-Véon (bout nord retenu) et bassin du canal (2,1 ha au V) à vérifier sur le plan.",
     "14118": "Décrets de 1967 (4 cantons), 73-763 (6) et 82-132 (10), ancres datées ; Caen-Nord 1967-1973 et Caen-V 1973-1982 sans fraction en base, rien en base de 1973 à 1998. « Boulevard de Venoix » = boulevard Georges-Pompidou, confirmé par le plan 5 Fi 854 de 1973 ; calvaire Saint-Julien (1967) non localisé (11 ha en jeu). Lignes de 1967 à 1982 contrôlées le 18 décembre 2026 sur les plans 5 Fi 854 (1973) et 5 Fi 863 (1982) : chemin du Val (14118-6), chemin aux Bœufs (14118-4 et -9) et boulevard du Général-Weygand, aujourd'hui Jean-Moulin (14118-13, -14), repris sur les plans ; 5 Fi 863 s'écarte du décret de 1982 à Saint-Gilles, à Vaucelles et sur le boulevard Lyautey : les lignes suivent le texte ; sur le boulevard du Petit-Vallerent (14118-11), 9 ha restent à voir sous le cartouche du plan. Est / Ouest de 1815 à 1967 (ligne 14118-0, 18 décembre 2026) : tracée sur le cadastre 5 Fi 294 (« limite de Canton », plan d'entre 1934 et 1952), posée dès 1815 sur la foi du plan ancien 5 Fi 948 ; 470 m sous l'échangeur de la N814 repris du trait recalé (± 60 m).",
     "16102": "Décret 73-654 (JO du 17 juillet 1973), de 1973 à 2013 : bd de Javrezac, rue de Crouin, rue de la Croix-Montamette, ligne imaginaire jusqu'au pont de Crouin (pris pour le pont de la D941), la Charente (bras est : île de 21 ha au Nord), rues du Port, Gatebourse, « des Allées » (allée Bernard-Guionnet, d'après le décret 2014-195 ; 2,3 ha en jeu), du 14-Juillet, Henri-Fichon, de la République, de l'Échassier. Fractions en base depuis 1982 seulement ; 48,7 % des logements au Nord pour 47,0 % à l'INSEE.",
    "16106": "Arrêté du 9 pluviôse an X (Bulletin des lois, collationné) : rive gauche de la Vienne au Nord (1 192 ha), rive droite au Sud (708 ha) ; axe BD TOPO de la Vienne, 2 879 m, de 1815 à 2013 ; 50,2 % au Nord (INSEE 2010) pour 50,4 % des logements. Fractions absentes de la base en 1941-1968 et 1973-1982.",
    "17299": "Loi du 29 juin 1852 (Bulletin des lois, collationné), Nord / Sud de 1852 à 1985 : route de Saint-Malo (route de La Rochelle, av. d'Aunis, av. Diéras), grande rue du faubourg (av. Gambetta), remparts (rue du Docteur-Peltier), rue de la République de 1852 (av. Charles-de-Gaulle, à confirmer), arsenal traversé en droite ; l'au-delà de la route de Saint-Malo donné au Sud (« en deçà », environ 365 ha, à arbitrer). Décret 85-128 (JO du 30 janvier 1985), Nord / Centre / Sud de 1985 à 2013, deux lignes ; raccord Ponty / Broussailles par le quai de la Louisiane (3 ha en jeu) ; populations INSEE à 1,5 point près. Fractions en base trop tôt (1815) et absentes de 1941 à 1985.",
    "17415": "Arrêté du 27 brumaire an X (lu dans Rondonneau, Gallica à collationner), Nord / Sud de 1801 à 1985 : route de Rochefort, rue de la Commune (Alsace-Lorraine), rue de la Préfecture (G.-Clemenceau), port du Petit-Saint-Jean (place Blair), puis Charente vers l'amont par déduction (rive droite au Nord, 1 029 ha, à arbitrer). Décret 85-128 (JO du 30 janvier 1985), Nord / Est / Ouest de 1985 à 2013, deux lignes : Charente, pont Palissy, Gambetta, Dufaure, Nivelles ; place Blair, Berthonnière, Saint-Eutrope, cours Paul-Doumer, « chemin vicinal 17 » pris pour la rue de la Côte-de-Beauté (19 ha en jeu) ; populations INSEE à 3 points près. Fractions absentes de la base de 1941 à 1968 et de 1973 à 1985.",
    "18033": "Décrets 73-764 (JO du 4 août 1973, Bourges-I à IV, trois lignes) et 82-52 (JO du 22 janvier 1982, Bourges-V détaché du I, quatre lignes), cantons de la ville seule, ancres datées ; rien en base de 1973 à 1982. Ancienne voie Bourges-Gien déposée (392 m en droite), « raccordement prévu » de l'avenue de la Libération dans son axe (285 m), Yévrette et canal de Berry sans toponyme BD TOPO (chenal rectiligne retenu, 4,5 ha en jeu), « jonction en aval » et carrefour du Beugnon lus par le boulevard de l'Industrie : à confirmer sur le plan. Contacts conformes au texte ; logements à 2,5 points des populations INSEE.",
    "17300": "Arrêté du 27 brumaire an X (lu sur Rondonneau, à collationner sur Gallica) : Est / Ouest dans la ville close, Porte-Neuve, rues de l'Abreuvoir, Fromentin, Dupaty, de la Grille, de la Ferté, canal Maubec ; l'Ouest est le nord. Loi du 29 mai 1858 (OCR Duvergier) : la situation cantonale reste la même, ligne prolongée par l'ancien contour communal ; limite Saint-Maurice / Cognehors au nord reprise du décret de 1973 (hypothèse, plan de 1858 à voir). Décrets 73-655 (I à IV, trois lignes), 82-26 (I à VI, six lignes ; rocade / Poincaré par la voie non dénommée, 29 ha en jeu ; CR 7 et CV 16 non identifiés) et 85-128 (I à IX, huit lignes ; populations INSEE à 4,5 points près). Rien en base de 1941 à 1985 ; fractions de 1985 accrochées à l'atome de Laleu.",
    "06088": "Décrets 73-811 (cantons IV à XI ; 1, 2, 3 soudés), 82-79 et 85-143 (14 cantons), ancres datées ; rien en base de 1973 à 1998. Liserb (VI / VII, une trentaine d'hectares) et Nice-XIII (aucune limite dans le texte) déduits : à vérifier sur les plans. 1919-1941 écrit le 6 décembre 2026 (loi du 7 février 1919 lue au JO, identique à Wikipédia ; cinq lignes : Nice-1 56,7 ha, Nice-2 869,4, Nice-3 1 160,0, Nice-4 5 293,5) ; 1860 (le Paillon) tracé et éprouvé, non écrit (décret de 1860 non lu) ; 1955 : décret lu (six cantons par rues et numéros), à tracer, la base n'a pas les cantons 5 et 6. Repris en décembre 2026. 1860-1919 : le Paillon (déduction, décret 8364 non lu) ; ligne de 1919 prolongée à 1955 ; décret du 19 janvier 1955 pour 1955-1973, et limites 1/2 et 2/3 de 1973-1982. Cantons 5 et 6 absents de la base de 1955 à 1973 (§ 224).",
    "18279": "Décret 73-764 (JO du 4 août 1973, art. 2) : Vierzon-I (ville seule, au nord) / Vierzon-II, une ligne de 1973 à 2015 que le décret 2014-206 récite avec les noms d'aujourd'hui. RN 76 (route de Bourges, rues Étienne-Marcel et Pasteur), voie ferrée (place de la Résistance au droit du tunnel), rues de la Voûte, Célestin-Gérard, du Bas-de-Grange, petite rue du Chambon, ancien canal de Berry, rue des Ponts (ex-rue Romain-Rolland, concordance d'histoire locale), le Cher. Contacts conformes au texte ; logements à 2,4 points des populations INSEE ; rien en base de 1973 à 1982.",
    "22050": "Arrêté du 5 brumaire an X (lu dans Rondonneau, Gallica à collationner) : Est = le midi, Ouest = le nord, par le Vieux Pont, les rues du Petit-Fort, du Jerzual, de la Lainerie, la Grand Rue, la place Duclos (porte de Brest), les rues des Rouairies et de Brest, de 1801 à 2013 ; l'INSEE 2011 met tout l'intra-muros à l'Est (≈ 600 hab. d'écart). Fraction fantôme #2219 « Lannion » en 1968-1982 (COG 1968).",
    "23096": "Décret 73-717 (JO du 25 juillet 1973), Nord / Sud-Ouest / Sud-Est de 1973 à 2013, deux lignes : voie ferrée Bordeaux-Genève (Nord) ; D940 prise pour la « route de Limoges », avenues du Limousin, de la Sénatorerie, de Laure, rond-point Arfeuillère, ruisseau des Chers couvert jusqu'à la gare. 256 ha de bois au sud, à l'est de la D940, au Sud-Est à la lettre mais bordés de communes du Sud-Ouest (plan du décret non vu). Pas d'IRIS ; logements à 5,4 points des populations INSEE au Nord. Guéret-Nord sans nom en base de 1973 à 1999.",
    "24322": "Décret 73-656 (JO du 17 juillet 1973, art. 2), Centre / Nord-Est / Ouest de 1973 à 2013, deux lignes : le lit de l'Isle (Saint-Georges, rive gauche, au Nord-Est ; la BD TOPO donne le nom de l'Isle au canal) ; pont de Coutras, chemin sans nom pris pour le chemin de la Filature (3,1 ha en jeu), rue de l'Église-Charles, voie ferrée, cimetière de l'Ouest, rues Louis-Blanc à Trarieux, rue Jean-Secret prise pour son prolongement (7,5 ha en jeu). Pas d'IRIS ; logements et populations INSEE dans le même ordre. Périgueux-Centre sans nom en base de 1973 à 1999.",
    "25388": "Décret 73-814 (JO du 17 août 1973, art. 2), Est / Ouest de 1973 à 2013, une ligne : rue de la Seigneurie-d'Héricourt (ex-RN 438, route d'Héricourt) depuis Bethoncourt, rues du Docteur-Tuefferd, Frédéric-Thourot, Parmentier, du Bois-Bourgeois, Émile-Blazer, des Miches, Joseph-Rossel, Louis-Pardonnet (prise pour l'ancienne rue du Bois-d'Allondans), de Horbourg, de Cheneau-Prolongée (1,65 ha en jeu), des Vignes jusqu'à Sainte-Suzanne. Contacts conformes au texte ; logements à 1,5 point des populations INSEE ; rien en base de 1955 à 1982.",
    "25056": "Trois régimes, onze lignes. An X (27 vendémiaire, lu dans Rondonneau, Gallica à collationner) : « la rivière du Doubs leur servira de limite », axe BD TOPO, îles au Sud, Nord 6 027 ha, Sud 481 ha (1801-1973). Décret 73-814 : Doubs (île Saint-Pierre à l'Ouest, lecture du décret 2014-240), passerelle Denfert-Rochereau (pont Robert-Schwint) – Foch – Viotte – Chasnot (Est / Ouest), Chasnot – Henri-Baigue … Francis-Carco (Est / Nord ; « rue Schweitzer » lue rue du Vernois – Max-Jacob comme en 2014), voie ferrée – Jacquard – Papin – Tilleroyes – route de Gray (Ouest / Nord) ; régime absent de la base, ancres datées. Décret 82-55 : mêmes lignes plus rue de Vesoul – rue d'Épinal (Nord-Est / Nord-Ouest) et voie ferrée – bd Kennedy – bd Ouest (Ouest / Planoise). Populations IRIS à 0,7 point au plus des fractions INSEE.",
    "26108": "Arrêté du 9 frimaire an X (lu dans Rondonneau, Gallica à collationner) : la Drôme, rive droite au Nord (1 558 ha), rive gauche au Sud (810 ha) ; axe BD TOPO, 3 725 m, de 1801 à 2013 ; 28,1 % au Sud (INSEE 2011) pour 24,1 % des logements. Fractions absentes de la base en 1973-1985.",
    "26281": "Décret 73-718 (JO du 25 juillet 1973, art. 2), I (ouest) / II (est) de 1973 à 2013, une ligne : Isère dans l'axe de la rue des Remparts-Saint-Nicolas, droite jusqu'à la rue Nugues (place Jean-Jaurès, 167 m), rue François-Pouzin, voie ferrée en droite (29 m), avenue Émile-Zola, route de Génissieux = D52 (route des Chambarands) jusqu'à la limite de Mours, qu'elle longe ensuite. Contacts conformes au texte ; population INSEE 2011 et IRIS 2012 à 0,1 point (64,6 % au I) ; rien en base de 1973 à 1985, Montmiral sans canton à ces dates.",
    "26198": "Décret 73-718 (JO du 25 juillet 1973, art. 3), Montélimar-I (Nord) / II (Sud) de 1973 à 2013, une ligne : axe BD TOPO du Roubion, puis, à l'ouest du canal de dérivation de 1957 où la BD TOPO l'arrête, l'Ancien Lit Roubion jusqu'au bord (547 ha au I, 221 ha au II en jeu) ; le Canal du Roubion écarté ; décret 2014-191 identique. Pas d'IRIS ; logements à 3,3 points des populations INSEE au Nord. Rien en base de 1973 à 1985 (ville, Ancône, La Touche).",
    "27681": "Décret 82-56 (JO 22/01/1982 p. 337) : Virolet, Montigny, Albuféra, la Seine, Marché-aux-Chevaux, av. Thiers (Pierre-Mendès-France), Ardèche, Devignevielle, voie Bichelin, « rue Latérale » non identifiée (lue : Champsbourgs et Léo-Levasseur, le long de la voie ferrée) ; prolongée sans texte par la voie ferrée jusqu'à Port-Villez ; population 34,5 % au Nord contre 33,9 %. Ville sans fraction en base de 1982 à 1992.",
    "28134": "Décrets 73-719 (Nord-Est / Sud-Ouest : voie ferrée Chartres-Dreux-Paris puis RN 12) et 82-27 (Ouest / Est / Sud) : trois lignes. Chemin rural 66 et sente des Maillotières pris sur les emprises non parcellisées du cadastre, parcelles AK 132/AK 25/AI 11 du cadastre actuel ; lecture confirmée par le décret de 2014 (Dreux-1). Logements à 1,8 point des populations légales. Rien en base pour la ville de 1973 à 1998.",
    "19031": "Décret du 13 sept. 1951 (Brive-Nord / Sud, RN 89 - Pierre-Semard - tour de ville par le sud - Thiers - Pompidou, 1951-1982, ancres datées) ; décret 82-120 (5 cantons, 1982-1985, régime absent de la base) ; décret 85-129 (NO / SO déplacée, 1985-2013) ; chemin rural de Bassaler prolongé jusqu'à Noailles par déduction (±220 ha).",
    "2A004": "Décret 73-825 (I à V, listes de voies par canton ; IV / V déduite, 27 ha d'écart avec 1982 ; régime absent de la base, ancres datées prêtes) et décret 82-121 (I à VII), 1973-2013, huit lignes. Limites du maquis (I / IV, V / VI, VI / VII) en droites au large des lieux-dits (70, 25 et 60 ha en jeu) ; H.L.M. Saint-Jean et Algajola non localisés. Plans des décrets à demander.",
    "29232": "Décrets 73-720 (I nord / II sud, « à gauche » de la ligne lu au nord, à confirmer) et 85-74 (I / II / III), 1973-2013, trois lignes : Odet, voie ferrée de Pont-l'Abbé déposée suivie sur son emprise (ortho 1950-1965), rues du centre. Rien en base de 1955 à 1992.",
    "29019": "Décrets 73-720 (7 cantons), 85-74 (8) et 91-211 (10), 1973-2013, 26 lignes ; 1973-1992 absent de la base (IV, VI, VII, VIII sans unité). CD 105 « de Traon-Bihan à Pont-Cabioch » lu par le chemin de Kergoff (44 ha en jeu). An X et 1945-1973 sans texte de limite : non tracés. Repris en décembre 2026. 1801-1973 : la Penfeld ; la quatrième section de l'an X est laissée au 1er canton. Base de 1968-1973 sous un seul canton (§ 224).",
    "2B033": "Avant 1973 HYPOTHÈSE (Terravecchia / Terranova sur le Guadello, sans texte de limite). Décret 73-825 (I à V, listes de voies : lignes à mi-distance, bornées par 2014 et 1982 ; régime absent de la base) et décret 82-53 (V / VI : Lupino, droite de 434 m pour des parcelles renumérotées). Macchione (34 ha) au III / IV contre la liste de 1973.",
    "34301": "Décret 73-722 (1973-1985) : Sète-I à l'est, Sète-II à l'ouest, de l'étang (droite du point Frontignan / Balaruc à la Pointe Longue) par le canal (quai de la Daurade lu comme quai de Bosc prolongé), Montmorency, Caraussane, Grande rue Haute, chemin de Saint-Clair, rampe des Arabes. Décret 85-146 (1985-2013) : versant sud du mont Saint-Clair et corniche à I (Salette, Pierres-Blanches, Carrières, Joliot-Curie, Quilles) ; Biscam-Pas sauté, voie d'évitement des Quilles lue comme la corniche de Neuburg (0,8 ha), poche Carrières / Joliot-Curie à II (11 ha). Population 1985 : 45,5 % contre 46,9 % légal. Rien en base de 1973 à 1992.",
    "35288": "Décret de fusion du 26 octobre 1967 : Saint-Malo et Saint-Servan deviennent Saint-Malo-Nord et -Sud sans changer de limites ; ligne = ancienne limite communale de Saint-Servan (ANR), 1967-2013. Population 57,7 % au Nord contre 57,4 % légale. Atome entier au Nord de 1967 à 1973 et rien de 1973 à 1992 en base.",
    "35115": "HYPOTHÈSE : l'an X attribue sans borner. Ligne = bureaux de vote des cantonales 2008-2011 (Sud = bureaux 1-6) : décret 2014-177 plus contour INSEE du bureau 6, posée 1815-2013. Nord 60,1 % estimé contre 62,9 % légal. Texte (Gaudillère, plan) à chercher.",
    "35360": "HYPOTHÈSE (comme Fougères) : l'an X et la loi du 19 juillet 1845 attribuent sans borner ; Vitré-Ouest = partie NORD de la ville, Vitré-Est = partie SUD. Ligne = contour INSEE des bureaux 1+13+14 de 2024 (anciens bureaux 1-2 de l'Ouest), posée 1815-2013. Ouest 25,0 % estimé contre 23,3 % légal. Atome entier en Vitré-Ouest 1968-1973 en base.",
    "36088": "Arrêté du 26 floréal an X (grande route de Bourges à Châteauroux, rue par rue ; Nord-est = Nord), 1815-1985 ; décret 85-133 (VC 10 lue route de la Pomme, rocade Est, la Théols), 1985-2013. Nord 50,0 % estimé contre 50,0 % légal. Base 1815-1941 : communes rurales de 3612 / 3613 interverties.",
    "36044": "Décrets 73-658 (Centre, Est, Ouest, Sud) et 85-133 (Centre agrandi), dix lignes, deux passes ; 1973-1985 absent de la base (--morceaux 4, ancres datées). Indre lue au bras principal ; quai de l'Abattoir introuvable. Population 1985 : Centre +2,3 points, Sud −2,0 contre légal.",
    "37122": "Décret 84-1227 (JO 30/12/1984) : Nord au nord de l'axe CD 751 (D751C, bd des Bretonnières) / bd Jean-Jaurès / bd de Chinon ; une ligne 1985-2013 ; IRIS emboîtés, 49,27 % au Nord contre 49,24 % légal. Décret 82-66 : Joué-Ville (sud) / part de Ballan-Miré (nord) par C.D. 751, bd Jean-Jaurès, rue des Martyrs, voie ferrée jusqu'à la limite de Tours, ligne 37122-1982, 1982-1985.",
    "38151": "Décret 85-92 (JO 25 janvier 1985), une ligne 1985-2013 (ville entière en 1973). Voie expresse U-2 prise pour la N87 (chaussée sud) et rond-point Duclos pour l'échangeur 8-Mai / N87 (à confirmer). Jonction voie ferrée - Grugliasco par l'avenue d'Honhoue ; droite de 354 m du bout de la rue Guy-Môquet à Jarrie. Fractions en base à partir de 1998 seulement.",
    "38185": "Décret 73-766 (Grenoble-I à V, cinq lignes) et 85-92 (VI, sept lignes) au JO ; rempart de la Bastille par les murs BD TOPO ; ancienne ligne de Chambéry = Voie Est-Ouest ; « avenue du Général-de-Gaulle » de 1985 = avenue de l'Europe (lecture par 2014). Population 1985 : VI -2,3 points (Vigny-Musset coupé). 1891-1973 : liste des voies par canton des Archives municipales (« Population et octroi à Grenoble », 1972, 1 BIB 588), concordance par l'historique des dénominations de la Ville, Voronoi des voies, lignes Nord/Est (an X dans la vieille ville, place Paul-Mistral, avenue Jean-Perrot) et Nord/Sud ; confrontées le 7 décembre 2026 à la loi du 14 avril 1891 (lue) : Nord/Est conforme rue par rue, Nord/Sud réécrite sur l'axe du boulevard Gambetta jusqu'à la place Gustave-Rivet puis la rue de Stalingrad (2,8 ha du Sud au Nord ; source texte). Sud 971 ha, Nord 459, Est 410 ; la loi met le Nord jusqu'à la limite sud de la commune. Reste : Échirolles nommée parmi les voisines de l'Est (plan de la loi à voir). 1815-1891 non tracé (an X avec l'enceinte). Base : deux fractions seulement de 1973 à 1998. Repris en décembre 2026. 1801-1891 : lecture de l'an X.",
    "38421": "Décret 85-92 (JO 25 janvier 1985) : avenue Potié, crochet par la rue Edmond-Rostand, voie ferrée jusqu'à la rue Massenet, trois droites jusqu'au point triple Gières / Herbeys / Poisat ; une ligne 1985-2013. Population : 68,9 % au Nord contre 68,0 % légal. Base : canton d'Eybens au lieu de Saint-Martin-d'Hères en 1973-1985, fractions seulement depuis 1998.",
    "38567": "Commune créée en 1989 : la limite Domène / Vizille est l'ancienne limite ANR de Saint-Martin-d'Uriage (source main), 1989-2013. Logements 35,3 % à Domène contre 34,8 % de la population légale. Base : Vizille de 1815 à 1941 alors que la commune n'existait pas.",
    "40088": "Décret 73-660 (JO 17 juillet 1973) : Nord / Sud de l'Adour, axe fictif, traversée de 2,5 km ; une ligne 1973-2013. Nord 106 ha (Sablar) ; logements 10,0 % au Nord contre 8,4 % de la population légale.",
    "40313": "Arrêté du 27 vendémiaire an X (Rondonneau t. 8, p. 454-455) : Est / Ouest de la « rivière de Douze » (Midouze), axe fictif, traversée de 3 km ; une ligne 1801-2013. Ouest 250 ha (la ville) ; logements 45,3 % à l'Ouest contre 41,6 % de la population légale.",
    "50066": "Fusion-association de 1973 sans changement des cantons : la limite Granville / Sartilly est l'ancien contour ANR de Bouillon contre Saint-Michel-des-Loups (et Carolles jusqu'en 1999), source main ; deux lignes, 1973-1999 et 1999-2013. Surfaces = ANR des anciennes communes. Base : fractions seulement depuis 1982 ; Saint-Pair et Carolles comptés aussi à part pendant l'association.",
    "50129": "Décret 73-664 (Nord-Ouest / Sud-Est, 1973-2013) et décret de fusion du 23 février 2000 (Sud-Ouest = ancienne Octeville, ligne sur l'ancienne limite ANR, 2000-2013). Rue Hélain introuvable : Loubet franchit le bd Pierre-Mendès-France en droite (variante par Notre-Dame-du-Vœu : 1,44 ha). Base : fractions seulement depuis 1982, Sud-Ouest depuis 2001.",
    "50502": "Décret 82-31 (JO 16 janvier 1982), une ligne 1982-2013. Sections cadastrales de 1982 (AR, BM, A1, A2, H1) disparues : partie sud par les rues du décret de 2014 ; CD 88 = D88 actuelle (la D86 de 2014 : 15,1 ha). Population : Ouest 39,9 % estimé contre 40,8 % légal.",
    "50531": "Fusion-association de 1973 sans changement des cantons (La Boulouze reste à Ducey) : la limite Avranches / Ducey est l'ancien contour ANR de Saint-Osvin contre La Boulouze (et Le Mesnil-Ozenne jusqu'en 1984), source main ; deux lignes, 1973-1984 et 1984-2013. Base : fractions seulement depuis 1982.",
    "50629": "Fusion-association de 1973 sans changement des cantons (Gerville-la-Forêt reste à La Haye-du-Puits) : la limite Lessay / La Haye-du-Puits est l'ancien contour ANR de Vesly contre Gerville-la-Forêt, source main ; une ligne, 1973-2013. Base : fractions seulement depuis 1982.",
    "51108": "Décrets 73-665 (I, II, III, 1973-1985) et 85-147 (I, II, IV ; III inchangé, 1985-2013). Saint-Memmie entre en coin dans la ville : les voies du texte qui la bordent ne sont pas des limites internes. « Chemin de Saint-Martin-sur-le-Pré » lu rue du Faubourg-Saint-Antoine ; allées Voltaire prolongées de 235 m jusqu'au canal. Population 1985 : écart ≤ 1 point aux populations légales.",
    "51230": "Décret 73-665 (1973-2013) : périmètre d'Épernay-I côté par côté, ramené aux axes ; hôpital Auban-Moët à I (pourtour) ; avenue Margueritte prolongée par l'avenue du 8-Mai-1945. HYPOTHÈSE à l'ouest : droite de 1 224 m de l'allée de la Forêt à la limite de Mardeuil (vers Pierry : 1 039 ha de bois de plus à I, sans habitant). Population : I 51,9 % contre 52,9 % légal.",
    "51649": "Décret 73-665 (1973-2013) : périmètre fermé de Vitry-Est (Moll, Dominé, Bois-Bodé, voie ferrée, Pépinière, Fontaine-Ludot, Briquerie) ; Est en deux morceaux qui se touchent au nœud voie ferrée / avenue du Colonel-Moll : îlot nord-ouest (24,9 ha, ligne fermée) et bande sud (60,2 ha). Voie ferrée suivie au-delà du pont du Passage-Supérieur jusqu’à la rue de la Pépinière (lecture par le Passage-Supérieur : 2,47 ha, 11 logements de plus à Est). Population : Est 28,4 % contre 28,2 % légal.",
    "52121": "Décret 73-816 (1973-2013) : voie ferrée Paris-Bâle, avenue du Général-Leclerc (« pont de Langres » = son pont sur les voies), avenue de la République, rue du Chemin-de-Choignes, droite de 385 m à la limite de Choignes (chemin vicinal n° 2 disparu). Voie ferrée prolongée à l’ouest du viaduc jusqu’au bord (droite au point triple Villiers-le-Sec / Jonchery : 48,5 ha et 2 logements de plus à Sud). Population : Nord 42,0 % contre 41,1 % légal.",
    "52448": "Décrets 73-816 (Centre, Est, Ouest, 1973-1982, sans ancre) et 82-33 (Est divisé en Nord-Est et Sud-Est, 1982-2013). Ouest en deux portions : D157, rues Scierie-du-Grand-Chantier, Berthelot, Prince-d’Orange, Renan, Aune, Marne (HYPOTHÈSE : prolongée jusqu’au bord, méandre de 121 ha et ~90 hab. à Centre) ; rue de Vergy prolongée, Puits-Royau, Godard-Jeanson, chemin de la Marina, Belle-Maison. RN 4 de 1973 = avenues Benoît-Frachon et Edgard-Pisani ; Vert-Bois rénové : limite Nord-Est / Centre prise sur l’IRIS Vert-Bois Ouest (bd Henri-Dunant). Population : Centre 11 894 / 12 019, Nord-Est 3 460 / 3 066, Sud-Est 5 283 / 5 359, Ouest 4 643 / 4 381.",
    "53062": "Décret 84-1233 (1985-2013) : rive est de la Mayenne et rive ouest au sud du ruisseau le Guéret (lieu-dit sur la rive ouest : réunion, pas intersection) ; ruisseau = écoulement sans nom puis Moulinet busé. 1985-1989 : ancienne commune, sans ancre. 1989-2013 : Bazouges (fusion 1990) reste à l’Ouest, Est devient une enclave fermée par l’ancienne limite. Population : Est 3 442 contre 3 944 légal (l’IRIS met à Est 9,6 ha et 574 hab. de l’ancienne Bazouges).",
    "53130": "Décrets 73-666 (4 cantons), 82-34 (Est / Saint-Nicolas) et 84-1233 (Est traverse la Mayenne entre la rue Hydouze et la rue de Bretagne) : trois passes 1973-2013, Mayenne, rue de la Paix / rue de Paris / avenue de Mayenne, cours Clemenceau / rue du Général-de-Gaulle / rue de Bretagne, avenue Chanzy … route d’Angers. Population 1985 : SO 12 319 / 12 583, Est 10 494 / 10 061, St-Nicolas 8 051 / 8 055, NO 11 884 / 12 036, NE 7 909 / 8 108. An X (arrêté du 13 brumaire an X) et loi du 31 mai 1872, écrits le 16/12 : la Mayenne, Est rive gauche (1801-1863 et 1872-1973) ; 1863-1872 DÉDUIT : Avesnières (réunie en 1863) reste à l'Est, Grenoux à l'Ouest, contours ANR-COMMUNES.",
    "54547": "Décret du 21 février 1997 (1998-2013) : route de Mirecourt … rue de Houdemont, plus court chemin BD TOPO ; rue de Villiers absente (509 m par les rues). Population : Ouest 16 131 / 16 902, Est 14 438 / 13 744.",
    "55029": "Décret 73-728 (1973-2013) : axe de l’Ornain, de sa première entrée à sa sortie. Population : Nord 8 511 / 8 566, Sud 7 248 / 7 329.",
    "55545": "Décrets 73-728 (Meuse, 1973-1982, sans ancre) et du 26 janvier 1982 (trois cantons, 1982-2013) : Meuse, pont du Sud (boulevard de la Citadelle), ruisseau Saint-Vanne / canal des Augustins, Meuse canalisée, canal Saint-Airy, pont Lilette ; rues du Fort-de-Vaux, Chepfer, de Châtillon, contour de l’hôpital Desandrouins ; avenues des Éparges et de Metz, droite de 784 m au point triple Belleray / Haudainville. Population : Ouest 10 567 / 10 896, Centre 4 103 / 3 964, Est 3 658 / 3 431.",
    "56121": "Décret 82-62 (1982-2013, deux passes, Sud absent de la base avant 1985) : Laënnec, Chazelles, voie ferrée, Oradour, Blum ; Bouvet … Kerforn ; Le Coutaller … Toullec, Ter. Régime 1815-1982 non tracé. Population : Nord 21 676 / 22 156, Centre 15 123 / 15 105, Sud 20 907 / 20 147. Repris en décembre 2026. 1801-1982 : l'enceinte de la ville.",
    "56260": "Décret 82-62 (1982-2013, deux passes, Centre absent de la base avant 1985) : Ouest = voie ferrée puis rue du Bondon … rue de Cliscouët (« rocade Nord » non retrouvée, rue Lallemand et cité Joyeuse absentes) ; Est = route de Pontivy … rue Jean-Martin. Régime 1815-1982 non tracé. Population : Centre 24 316 / 24 892, Est 12 639 / 12 844, Ouest 15 693 / 15 048. Repris en décembre 2026. 1801-1982 : limite est-ouest.",
    "57672": "Décret 84-1235 (1985-2013) : rue des Horticulteurs … route de Manom (avenue du Comte-de-Berthier absente, 62 m). Exclave nord-est (776,8 ha) mise à l’Ouest d’après les populations légales. Population : Est 18 822 / 18 813, Ouest 22 503 / 22 138.",
    "58086": "Décret du 23 janvier 1985 (1985-2013) : rue du Général-de-Gaulle, rue du Commerce, rue de Donzy, voie ferrée, rue Émile-Combes. Population : Nord 4 908 / 4 744, Sud 5 643 / 5 740.",
    "58194": "Décret 73-817 (1973-2013, inchangé dans la ville en 1985) : limites Centre / Nord et Centre / Sud des IRIS, concordantes à 99,8 et 99,9 % avec les voies du texte ; Centre / Est par l’IRIS là où la levée de la Loire manque (62,5 % de texte) ; Nord / Sud par la voie ferrée du texte. Population : Centre 9 683 / 9 892, Nord 8 532 / 8 807, Est 6 693 / 6 820, Sud 10 420 / 10 691.",
    "59009": "Décret 91-216 du 27 février 1991 (1994-2013) : voie ferrée, boulevard du Breucq, rue Albert-Samain, avenue de Canteleu, rue du 8-Mai-1945, droites par la colline des Marchenelles, chemin du Grand-Marais, droite à Forest-sur-Marque. Population : Nord 29 268 / 29 549, Sud 33 041 / 33 132.",
    "59122": "Limite d’avant 2015 décrite par Wikipédia, sans source primaire (à collationner) : rivière Escaut depuis Proville, rues du centre, rue Saint-Ladre jusqu’à Niergnies / Awoingt ; tracée 1815-2013. Est = dedans du U (sud), d’après les populations. Population : Est 10 512 / 10 352, Ouest 22 337 / 22 418.",
    "59526": "Sans texte : Scarpe d’après les noms (Rive droite / Rive gauche), par l’ancien cours (Rivièrette) en ville et le canal ailleurs ; choisi par la population (canal seul : 6 251 / 8 861). Population : droite 8 998 / 8 861, gauche 7 837 / 7 873. Arrêté de l’an X à collationner.",
    "59560": "Décret 91-216 (1994-2013) : rue des Martyrs … chemin de l’Arbre-de-Guise ; route de Martinsart et Grande-Rue absentes (rues puis droite de 571 m vers Attiches). Population : Nord 4 904 / 4 630, Sud 7 576 / 7 703.",
    "60159": "Décrets 73-668 (Nord / Sud, 1973-1982, sans ancre) et 82-63 (Sud-Est / Sud-Ouest, 1982-2013) : D973 (ex-RN 373), avenue du 1er-Septembre, boulevards des États-Unis et Gambetta ; rue de Paris … avenue de Huy, D932A (ex-RN 32). Population : Nord 15 894 / 15 553, Sud-Est 8 723 / 9 175, Sud-Ouest 15 410 / 14 789.",
    "61001": "Décret 82-64 : I = ancien Ouest (limite rue de Bretagne, rue aux Sieurs, Grande-Rue, Sarthe), tracée 1815-2013 (hypothèse avant 1973) ; II / III (1982-2013) par la D26 … rue Cazault, voie ferrée, Sarthe jusqu’au département de la Sarthe. Population : I 3 659 / 3 585, II 13 755 / 13 802, III 8 892 / 8 913.",
    "61006": "Décret 82-64 (1982-2013) : bras principal de l’Orne, avenue de la Forêt-Normande … rue Mézerette, D926, rues des Petits-Fossés et des Maisons-Bruneaux, route de Sévigny. Est = nord, d’après les populations. Population : Est 6 289 / 6 260, Ouest 7 930 / 8 055.",
    "61169": "Décret 82-64 (1982-2013) : rues de la Planchette, du Moulin, Henri-Veniard, du 6-Juin, de Domfront, puis voie ferrée vers le sud-est (sens choisi par la population). Nord = ouest. Population : Nord 7 603 / 7 734, Sud 7 365 / 7 343.",
    "61214": "Décret 82-64 (1982-2013) : « RN 813 » lue RN 818 (D918), avenue du Perche, rue de la Croix-Saint-Jacques (ancienne route de Crulai), rues Porte-Rabel … Abreuvoir-Saint-Jean, Risle vers l’aval (sens choisi par la population). Population : Est 2 998 / 3 012, Ouest 4 942 / 4 958.",
    "62041": "Décret 82-35 (1982-2013) : voie ferrée (Sud) ; place Foch, rues Gambetta, Ernestale, des Jongleurs, Albert-Ier, Méaulens (Ouest / Nord). Ouest absent de la base avant 1992 : aire perdue 1982-1992. 1801-1982 (13 décembre 2026) : arrêté du 9 brumaire an X (Rondonneau t. 8, p. 577, rue des Jongleurs …) lu avec le décret 82-35 (Nord non modifié) : voie ferrée à l'est de la place Foch, puis Gambetta … Méaulens. Population : Ouest 21 491 / 21 780, Sud 11 620 / 11 511, Nord 8 129 / 8 031.",
    "62119": "Décrets 73-818 (1973-1992, régime absent de la base) et 91-216 (1992-2013). 1973 : voie ferrée, avenue de Lens, rues Michelet, du Couvent, de Lille, du Moulin-à-Tabac. 1992 : rues Conflans … Poincaré jusqu’à la gare ; voie ferrée ; avenue Mendès-France … rue Jean-Bart. Verquigneul et Beuvry associées tombent dans l’Est. Population : Est 10 246 / 9 908, Nord 10 613 / 10 180, Sud 4 830 / 5 342.",
    "62178": "Décret 91-216 (1992-2013) : rue Roger-Salengro puis ancienne voie ferrée Bruay – Bully, déposée, prise sur la voie de bus BD TOPO qui occupe l’emprise. Population : Bruay 18 404 / 18 351, Houdain 4 631 / 5 090.",
    "62193": "Décret 84-1236 (1985-2013) : port (gare maritime, bassin Carnot, Batellerie) et canal de Calais ; boulevard de l’Égalité, canal des Fortifications, rue Toumaniantz ; chemin des Régniers … rue d’Asfeld, canal d’Asfeld, « rocade Ouest » lue D940 (choix par la population). Est et Sud-Est absents de la base avant 1992 : aire perdue 1985-1992. Population : Est 13 936 / 13 943, Sud-Est 20 392 / 20 771, Centre 20 455 / 20 432, Nord-Ouest 17 805 / 17 769. Repris en décembre 2026. 1887-1941, 1968-1973 et 1973-1985 : l'Est par le décret 73-818 ; Nord-Ouest / Sud-Est puis Centre par la loi du 19 mars 1887 (limite des deux anciennes villes, Grande-Rue, rue des Fontinettes).",
    "62427": "Décret 91-216 (1992-2013) : rue de Dourges … boulevard Salvador-Allende, de la limite de Dourges à celle de Montigny-en-Gohelle (rues Léon-Pruvost et des Saucelles absentes de la BD TOPO). Population : Hénin 17 073 / 17 294, Montigny 9 409 / 9 574.",
    "62510": "Décret 82-35 (1982-2013) : rues du 8-Mai-1945, Danton, Florimond-Lemaire, chemin Vert, ligne droite jusqu’au carrefour Léonard / Allende, rue Lampin ; fossé Sigier absent, pris sur la limite IRIS de Saint-Albert (choix par la population). Sud absent de la base avant 1992. Population : Nord 13 515 / 14 348, Sud 18 023 / 17 442. 1964-1975 (décret 62-5) : Nord et Nord-Ouest tracés le 22/12/2026 (62510-1964-nord-no).",
    "64024": "Décret 82-95 (1982-2013) : boulevard du BAB, rue (Paul-)Courbin, rues des Cinq-Cantons, de Hirigogne, des Primevères, allée des Camélias, avenue des Cyprès, rue Sainte-Marguerite, avenue de Biarritz (D810). Population : Nord 15 689 / 15 931, Sud 23 523 / 22 650.",
    "64269": "Commune fusionnée Idron-Lée-Ousse-Sendets (1973-2001) : ancien contour de Sendets (Morlaàs) contre Idron, Lée, Ousse (Pau). Deux passes (Lée sortie en 1988 : Ousse et Idron en deux morceaux). Base, pas texte.",
    "64300": "Commune associée d’Audéjos (1972-2014) : ancien contour d’Audéjos (Arthez) contre Lacq (Lagor). Base, pas texte.",
    "64417": "Ancienne limite de Nay et de Clarac (réunies en 1863 : Clarac à Nay-Est, Nay à Nay-Ouest), d’après l’ANR ; Bourdettes associée (1973-1997) tombe à l’Ouest. Logements : Est 694, Ouest 1 215 ; population légale 1 349 / 1 819.",
    "64422": "Ancienne limite d’Oloron et de Sainte-Marie, réunies en 1858 (ANR) ; population : Est 4 104 / 4 097, Ouest 6 573 / 6 757.",
    "65286": "Décret 73-729 (1973-1976) : voie ferrée Tarbes-Lourdes, rues Philadelphe-de-Gerde et Capdevielle (raccord de 563 m) puis le tracé de 1974 ; décret 74-769 (1976-2013) : D95 depuis Julos, voie ferrée jusqu’à la gare, rues Philadelphe-de-Gerde … boulevard de Soum-de-Lanne ; l’enclave nord-ouest à l’Ouest. Population : Ouest 7 876 / 7 027, Est 6 589 / 7 255.",
    "68066": "Décret du 26 février 1958 : route de Neuf-Brisach, rues Vauban, des Clefs, Kléber, Stanislas, du Logelbach (deux côtés au Nord, ligne à l’axe). Population : Nord 24 713 / 26 720, Sud 42 542 / 40 689.",
    "68224": "Décret du 26 février 1958 : rue d’Illzach … avenue de la 1re-Division-Blindée (Est) ; rues de Pfastatt … boulevard Roosevelt (Nord|Ouest) ; canal du Rhône au Rhin, voie ferrée, rue de Belfort (Ouest|Sud). Ouest et Sud absents de la base avant 1988. Population : Nord 32 772 / 32 713, Est 29 398 / 29 137, Ouest 26 207 / 26 681, Sud 22 379 / 21 820. Repris en décembre 2026. 1861-1958 : HYPOTHÈSE d'après les lignes de 1958 (Nord et Est contre Ouest et Sud) ; la loi du 3 juillet 1861 renvoie à un plan non publié. Le recensement de 1866 (6 M 202) reste à dépouiller (4 vues ouvertes sur 944).",
    "69259": "Décret 82-66 (1985-2013) : rue Gabriel-Péri … rue Pierre-Timbaud, quinze voies, d’un bord à l’autre. Population : Nord 29 995 / 28 971, Sud 31 188 / 31 188.",
    "69266": "Décret 82-66 (1985-2013) : (grande-rue des Charpennes, absente) avenue Roger-Salengro, rues des Bienvenus, Commandant-L’Herminier, cours Émile-Zola, rue Léon-Blum ; rue de France, Koechlin, Persoz, cours Tolstoï. Population : Nord 45 545 / 47 903, Centre 52 266 / 48 870, Sud 48 472 / 48 261. Repris en décembre 2026. 1964-1985 : HYPOTHÈSE, cours Émile-Zola et avenue Léon-Blum (45,5 % de la population contre 45,7 % en 1968).",
    "70004": "Fusion de 1994 : ancien contour de Bithaine-et-le-Val (Saulx) contre Adelans (Lure-Nord), 1993-2013. Base, pas texte.",
    "70285": "Décret 85-150 (1985-2013) : route de Luze (ex-CD 316), avenue du Mont-Vaudois, rue du Général-de-Gaulle, faubourg de Montbéliard, route de Bussurel (ex-CD 438), limite nord de Bussurel. Bussurel à l’Ouest. Contrôle de population incomplet (un IRIS manque) : Ouest ≈ 26 % des logements contre 35 % légal.",
    "70310": "Décret 85-150 (1985-2013) : voie ferrée Paris-Bâle, rue Henri-Marsot et son prolongement droit jusqu’à Froideterre. Population : Nord 5 009 / 4 999, Sud 3 414 / 3 407.",
    "70550": "Décret 73-672 (1985-2013 en base) : RN 19 (route de Paris) jusqu’au carrefour de l’ex-RN 57, puis avenue Aristide-Briand … boulevard Charles-de-Gaulle. Population : Est 8 736 / 9 293, Ouest 6 901 / 6 330.",
    "71153": "Décret 73-769 (1985-2013 en base) : voie ferrée Nevers-Chagny ; rues des Abattoirs, Mouillelongue, Pas-de-Cible, puis segment droit vers Marmagne (chemins ruraux absents). Population : Ouest 12 454 / 12 918, Est 9 622 (+499) / 9 702.",
    "71270": "Décret 73-769 (1973-2013) : boulevards Henri-Dunant, des Perrières, rue de Flacé, Neuf-Clés, rue Beau-Site (Centre|Nord) ; rues Gambetta, Bigonnet, gare, voie ferrée, rue des Charmilles (Centre|Sud). Centre absent de la base avant 1985. 1815-1973 : témoignage des Archives municipales (F. Metrot, 30 novembre 2026 ; source main, pas d'acte) : pont Saint-Laurent, rues du Pont, Philibert-Laguiche, de la Barre, Rambuteau, d'un bord à l'autre ; l'an X ne dit que « la partie du nord de la ville ». IRIS 98 %. Population : Nord 12 893 / 13 160, Centre 9 884 / 9 716, Sud 10 141 / 10 854.",
    "71306": "Décret 73-769 (1985-2013 en base) : ex-RN 80, boulevard de Lattre, rues du Champ-du-Moulin, Jean-Longuet, de Saint-Vallier. Population : Nord 15 686 / 15 930, Sud 3 271 / 3 194.",
    "73008": "Décret 85-86 (1985-2013) : carrefour Lamartine … avenue Franklin-Roosevelt (Nord-Grésy|Centre) ; ligne droite de la Ramaude, montée des Carrières-Romaines … voie ferrée, rue Jacotot (Centre|Sud). Population : Nord-Grésy 7 651 / 7 662, Centre 16 233 / 16 920, Sud 4 845 / 4 003.",
    "73011": "Décret 73-770 (1985-2013 en base) : avenue du Général-de-Gaulle, voie ferrée, gare, avenue Jean-Jaurès, promenade Édouard-Herriot. Population : Nord 10 346 / 10 300, Sud 8 924 / 8 532.",
    "74010": "Décret 73-820 (1973-2013) : voie ferrée d’Annecy à La Roche (Nord-Est|Nord-Ouest) ; boulevard du Lycée, Saint-Bernard-de-Menthon, avenue d’Albigny (Nord-Est|Centre) ; boulevard Decouz, avenue Berthollet, gare (Nord-Ouest|Centre). Base sans fractions 1973-1998. Population : Centre 17 180 / 17 015, Nord-Est 18 534 / 18 594, Nord-Ouest 15 230 / 15 403. Repris en décembre 2026. 1860-1973 : le Thiou (notice des AD de Haute-Savoie, décret du 20 décembre 1860).",
    "74012": "Décret 73-820 (1973-2013) : route d’Étrembières, rues des Amoureux, Jules-Ferry, du Levant. Base sans fractions 1973-1998. Population : Nord 10 522 / 10 453, Sud 22 643 / 22 204.",
    "74281": "Décret du 26 février 1997 (1998-2013) : D902 depuis le pont de la Dranse, avenues de la Dranse et des Vallées … avenue du Général-Leclerc, segment vers le lac. Population : Ouest 20 549 / 20 314, Est 14 112 / 13 614.",
    "76217": "Décret 82-97 (1992-2013 en base) : axe de l’Arques canalisée à travers le chenal, l’avant-port et les bassins. Population : Ouest 19 302 / 19 499, Est 11 331 / 11 649.",
    "76322": "Décret 82-97 (1992-2013 en base) : avenues du Général-Leclerc, Franklin-Roosevelt et des Canadiens, entre deux points de la limite du Petit-Couronne. Population : Grand-Quevilly 19 369 / 19 177, Grand-Couronne 5 193 / 5 460.",
    "76575": "Décret 82-97 (1992-2013 en base) : prolongement de la rue du Champ-des-Bruyères jusqu’à la limite, rues Saint-Exupéry … des Coquelicots, voie ferrée jusqu’à Sotteville. Population : Saint-Étienne 12 097 / 12 665 ; Sotteville-Est sous-compté (IRIS recodés).",
    "76681": "Décret 82-97 (1992-2013 en base) : rues Jean-Richard-Bloch … de la Gare, voie ferrée de Paris, chemin de la Mi-Voie jusqu’à la Seine. Population : Ouest 19 708 / 19 740, Est 8 913 / 8 939.",
    "77108": "Décret 75-1033 (1994-2013 en base) : chemin du Sempin, rues du Tir, des Cités, avenue des Cheminots, rue de la Chapelle, avenue du Gendarme-Castermant. Population : Chelles 36 430 / 35 078, Vaires 16 818 / 17 739.",
    "78498": "Décret 67-594 (1994-2013 en base) : rues de Chambourcy, de la Tournelle, avenue Meissonier, allée Anne-de-Marquets, jusqu’à la Seine. Population : Nord 25 912 / 26 082, Sud 11 684 / 11 580.",
    "79014": "Commune associée de Bagneux (1973-2019) : ancien contour de Bagneux (Thouars-2) contre Argenton-l’Église (Argenton-Château). Base, pas texte.",
    "81060": "Décret 73-675 (1973-2013) : le Cérou depuis Rosières, puis la D988 (ex-RN 88) jusqu’à Blaye-les-Mines. Base sans fractions 1973-1998. Population : Nord 5 910 / 5 842, Sud 3 865 / 4 091.",
    "81163": "Décret 73-675 (1973-2013) : avenue du Maréchal-Foch, rue Édouard-Barbey, cours René-Reille, boulevard Soult, avenue Georges-Guynemer, d’Aussillon à Aussillon. Base sans fractions 1973-1998. Population : Nord-Est 7 587 / 7 556, Sud-Ouest 2 508 / 2 537.",
    "82121": "Décret 91-220 (1992-2013, six cantons) : le Tarn (IV), rue du Docteur-Labat, Tournié, Falguières, route de l’Aveyron, chemins Prax-Paris, des Gascous, de Bonnefond, de Fustié, de Bondillou, D69 (I) ; Égalité, Cladel, 11e-RI, promenade des Montalbanais, Libération, Blaise-Doumerc, Manet, Garrel, Lapeyre, Nègrepelisse, route de Saint-Antonin (V) ; Villenouvelle, Prax-Paris (II/VI) ; Garrisson … route de Léojac (II/III) ; Gambetta, Foch, Moustier, Beausoleil, Lebrats, D92 (III/VI). Population : I 9 490 / 9 975, II 9 156 / 8 902, III 9 993 / 9 815, IV 6 408 / 6 214, V 11 559 / 10 909, VI 10 279 / 10 721. Régime 1973 (I à IV) absent de la base et non tracé. Repris en décembre 2026. 1801-1973 (route et Tarn) et 1973-1992 (décret 73-676). Cantons 3 et 4 absents de la base de 1973 à 1992 (§ 224).",
    "83069": "Décret 73-771 (La Crau, 1973-2013) : le Gapeau, route de Nice (ex-RN 98), ruisseau de l’Icarde, retenue des Borrels (barrage BD TOPO), Vallon des Borrels. Décret 97-21 (1998-2013) : chemin de la Roquette, vieille ville, avenue Gambetta, Olbius-Riquier, Jean-Moulin, Roubaud, levée du Ceinturon, base du Palyvestre et aérogare (enveloppe), boulevard de la Marine, route de Giens, canal des Salins. Population : La Crau 644 / 772, Ouest 28 552 / 25 489 (+12 %, écart non résolu), Est 25 729 + îles 477 / 28 266. Régime 1973-1998 absent de la base.",
    "84007": "Gaudillère (plan 1869-1870) et affiche des cantonales de 1934 (AM Avignon 1K213) : Rhône, rues Ferruce … Guillaume-Puy, avenue Pierre-Sémard, route de Marseille jusqu'au pont de Bonpas. Posé 1801-1973 (la création d'Est et Ouest en 1933 n'a pas eu d'effet) ; décret 73-772 et 85-152 ensuite. 1973-2013 : décret 73-772 (1973), quatre lignes depuis la place de l’Horloge : rues Balance, Ferruce, le Rhône (N/O) ; rues des Marchands … Saint-Bernard, boulevard Limbert, voie ferrée, Stuart-Mill, Folie, Amandier, D28 (N/E) ; rues Rouge, Bonneterie, Teinturiers, Guillaume-Puy, RN 7, Amandier, Croix-Rouge (E/S) ; République, Jean-Jaurès, boulevard Saint-Roch, Arrousaire, Pierre-Loti, Guynemer, Capucines, avenue de Tarascon (S/O). Décret 85-152 : rue Philonarde, rue Thiers, boulevard Limbert (N/E) et boulevard Saint-Michel (O/S). Population 1985-2013 : Nord 19 599 / 18 092, Est 25 289 / 28 008, Sud 20 944 / 19 611, Ouest 23 548 / 24 483. Est et Ouest absents de la base 1973-1985.",
    "85191": "Décret 73-773 (1973-2013) : D160 (ex-RN 160 des Essarts), rue du Président-de-Gaulle, place Napoléon, rue Georges-Clemenceau, place de la Vendée, rue Raymond-Poincaré, rue des Sables, route des Sables, D760. Population : Nord 24 781 / 25 187, Sud 28 030 / 27 586.",
    "86066": "Décret 73-677 (1973-1982) : Envigne, Vienne, pont et place Camille-de-Hogues, rues Chanoine-Villeneuve et Jeanne-d’Arc, voie ferrée, avenue du Maréchal-Leclerc, D725. Décret de 1982 : la Vienne jusqu’au pont Lyautey ; quai du 11-Novembre … route de Targé, Belian, ancienne limite de Targé (N/S) ; avenue Jean-Moulin … avenue Honoré-de-Balzac (O/S). Population : Nord 13 610 / 13 692, Ouest 9 488 / 9 473, Sud 8 440 / 8 737. Régime 1973-1982 absent de la base.",
    "87154": "Décret 73-821 (1973-2013) : route du Dérot (= CD 32 A), avenue Henri-Barbusse, boulevard Victor-Hugo … avenue Victor-Roche, place Charles-Michels, route de Rochechouart. Population : Ouest 6 761 / 6 440, Est 4 611 / 5 066. Fractions en base seulement en 1988.",
    "88160": "Décret du 13 juillet 1973 (1973-2013) : axe de la Moselle. Population : Est 18 486 / 18 606, Ouest 13 901 / 14 128. Fractions en base seulement en 1982.",
    "88413": "Décret 82-37 (1982-2013) : limite des sections cadastrales B et C (Parcellaire Express), chemin du Dessus-de-l’Orme, avenue de Robache, place du Général-de-Gaulle, rue Thiers, place Saint-Martin, rue Gambetta, voie ferrée. Population : Ouest 12 332 / 11 950, Est 8 719 / 9 411.",
    "89263": "Base, pas texte : ancienne limite de Monéteau et de Sougères-sur-Sinotte (associée le 1er décembre 1972, restée au canton de Seignelay). 1 151 ha / 706 ha. Base incomplète de 1972 à 1992.",
    "91174": "Décret de janvier 1985 (1985-2013) : voie ferrée de Paris à Lyon, boulevard Jean-Jaurès, rue de Paris, boulevard de Fontainebleau, boulevard John-Kennedy. Population : Ouest 22 251 / 21 605, Est 23 766 / 22 618. Fractions en base seulement en 1998.",
    "91228": "Décret de janvier 1985 (1985-2013) : boulevards des Champs-Élysées, de l’Europe, de France, D91, N7, avenue de la Préfecture, boulevard du Maréchal-Leclerc, avenues du Maréchal-Juin et du Général-Patton prolongée. Population : Nord 26 469 / 26 444, Sud 25 881 / 25 740. Fractions en base seulement en 1998.",
    "91377": "Décret de janvier 1985 (1985-2013) : avenue de Paris (= rue de Paris), rue Gabriel-Péri. Population : Est 20 498 / 19 306, Ouest 23 027 / 23 700. Fractions en base seulement en 1998.",
    "91589": "Décret du 23 janvier 1985 (1985-2013) : rues Ampère, Jenner, avenues des Tilleuls, Robert-Leuthreau, de Longjumeau, rue des Palombes, boulevard Aristide-Briand, rue Mistral, avenue Carnot, rues des Vergers, de la Vanne, avenue des Belles-Fontaines, rue de la Montagne-Pavée, voie ferrée. Population : Savigny 28 240 / 28 341, Juvisy 8 893 / 8 791. Fractions en base seulement en 1998.",
    "92002": "Décret du 20 juillet 1967 (1968-2013) : D986 (route de Versailles), rue des Marguerites, rue Augusta, voie ferrée, rue Auguste-Mounié, rue Jean-Moulin (= rue de Fresnes). Population : Antony 47 079 / 46 656, Bourg-la-Reine 14 545 / 15 356.",
    "92004": "Décret du 20 juillet 1967 (1968-2013) : avenue de la Marne, avenue Henri-Barbusse, rue de Nanterre, rue du Bac, rue Albert-Ier, rue de l’Alma, rue Paul-Gillet. Population : Sud 38 504 / 38 748, Nord 45 340 / 44 628.",
    "92012": "Décret du 20 juillet 1967 (1968-2013) : allée de Longchamp, rues du Parchamp, de l’Église, d’Aguesseau, avenue André-Morizet (NE/NO) ; rue Paul-Bert, avenue du Général-Leclerc (NO/S) ; rue Gallieni (NE/S). Population : NE 29 435 / 29 164, NO 36 847 / 37 647, S 50 846 / 49 409.",
    "92019": "Décret 84-1241 (1985-2013) : extrémité de la rue de Chateaubriand, rue Eugène-Sinet, avenue Roger-Salengro. Population : Châtenay-Malabry 29 414 / 29 086, Sceaux 2 784 / 2 997. Fractions en base seulement en 1998.",
    "92023": "Décret du 20 juillet 1967 (1968-2013) : chemin du Parc, avenue Claude-Trébignaud, route de la Porte de Châtillon, segment final droit (route de Crouy et avenue du Cimetière non identifiées). Population : Clamart 33 930 / 32 949, Plessis-Robinson 18 480 / 19 782. Base fautive avant 1998.",
    "92024": "Décret du 20 juillet 1967 (1968-2013) : rues Médéric, de l’Ancienne-Mairie et de Paris. Population : Clichy 44 679 / 44 841, Levallois-Perret-Nord 14 560 / 14 617.",
    "92025": "Décret du 20 juillet 1967 : rues Colbert, d’Estienne-d’Orves, Gabriel-Péri, de Verdun, boulevards de Valmy, Gambetta, rue du Progrès, boulevard Marceau, avenue de Stalingrad (N/S). Décret 84-1241 : boulevard Edgar-Quinet, rues Saint-Denis, de l’Égalité, de Frankenthal prolongée jusqu’à la Seine (NE/NO). Population : NE 25 935 / 25 836, NO 26 202 / 27 466, S 33 222 / 31 800. Aucune appartenance en base avant 1998.",
    "92026": "Décret du 20 juillet 1967 (1968-2013) : avenue Marceau, voie ferrée, boulevard de Verdun jusqu’à la Seine. Population : Nord 33 257 / 32 772, Sud 53 598 / 55 758. Base fautive avant 1998.",
    "92036": "Décret 84-1241 (1985-2013) : rue Louis-Calmel, boulevard Camélinat, avenue du Pont-d’Épinay. Population : Nord 20 847 / 19 824, Sud 22 069 / 22 106. Fractions en base seulement en 1998.",
    "92040": "Décret du 20 juillet 1967 (1968-2013) : rue du Gouverneur-Général-Éboué, boulevard Gallieni, rues Telles-de-la-Poterie, Lasserre, Pierre-Brossolette, de la Défense, de l’Égalité (rues Charcot et du Plateau absentes). Population : Ouest 37 613 / 36 735, Est 27 708 / 28 591.",
    "92044": "Décret du 20 juillet 1967 (1968-2013) : escalier des rues Carnot, Louise-Michel, Anatole-France, Louis-Rouquier, du Président-Wilson, Aristide-Briand, Jules-Guesde, Paul-Vaillant-Couturier, du Président-Wilson (carrefours joints). Population : Sud 30 533 / 30 676, Nord 34 120 / 33 953. Aucune appartenance en base avant 1998.",
    "92050": "Décret du 20 juillet 1967 : rues Boileau et Thomas-Lemaître, avenues Lénine et Joliot-Curie, voie ferrée, avenue de la République, rue de Sartrouville (N/S). Décret 84-1241 : avenue Pablo-Picasso, rues Charles-Lorilleux et Jacques-Decour (SO/SE). Population : Nord 31 380 / 35 452, Sud-Est 26 899 / 22 617, Sud-Ouest 32 444 / 31 407 (écart Nord / Sud-Est non résolu). Base fautive avant 1998.",
    "92051": "Décret du 20 juillet 1967 (1968-2013) : N13 (avenue de Neuilly) depuis le pont de Neuilly, rue de l’Hôtel-de-Ville, avenue du Roule. Population : Nord 34 005 / 33 586, Sud 28 014 / 28 211.",
    "92063": "Décret du 20 juillet 1967 (1968-2013) : boulevard Franklin-Roosevelt, rue Maurice-Berteaux, avenue Paul-Doumer, rues Danielle-Casanova et Charles-Floquet, route de l’Empereur, boulevard Richelieu, D39. Population : Rueil 54 355 / 54 325, Garches 25 211 / 25 530. Base fautive avant 1998.",
    "93001": "Décret du 20 juillet 1967 (1968-2013) : boulevard Anatole-France, avenue de la République. Population : Ouest 33 553 / 32 908, Est 42 835 / 42 690. Aucune appartenance en base avant 1998.",
    "93005": "Décret 67-591 (1968-2013) : rue du Préfet-Chaleil, rue Jules-Princet, rue Aristide-Briand, avenue Anatole-France, voie ferrée. Population : Nord 55 175 / 54 707, Sud 26 724 / 27 173. Base fautive avant 1998.",
    "93010": "Décret 67-591 (1968-1976) : route de Villemomble, passerelle, avenue Cadéras, rues Édouard-Vaillant, François-Collet, du Moleret, de la Concorde, Blanqui, du Professeur-Vaillant, avenues de Verdun et Gallieni. Décret 76-76 (1976-2013) : avenue Gallieni, rue Polissard, place de la Division-Leclerc, rue Jules-Guesde, avenue Carnot, place de la Gare, voie ferrée, avenues de Nancy et de l’Est, rue Étienne-Dolet. Population : NO 27 237 / 27 490, SE 25 547 / 25 561.",
    "93029": "Décret 67-591 (1968-2013) : avenue Marceau, rue Sadi-Carnot, boulevard Paul-Vaillant-Couturier, avenue Jean-Jaurès. Population : Drancy 37 544 / 38 280, Le Bourget 29 635 / 28 355. Base fautive avant 1998.",
    "93048": "Décret 67-591 (1968-1976) : rues Hoche, Buffon, des Caillots, avenue Faidherbe ; boulevard Henri-Barbusse, rues Pépin, de Rosny, avenues du Président-Wilson et Gabriel-Péri, rue de Stalingrad ; boulevards Paul-Vaillant-Couturier et Aristide-Briand. Décret 76-76 (1976-2013) : chemin des Redoutes … boulevard de Chanzy (Nord) ; Paul-Vaillant-Couturier, Barbusse, Pépin, Rosny, Stalingrad (O/E). Population : Est 35 757 / 35 889, Nord 32 756 / 31 629, Ouest 35 006 / 35 550.",
    "93055": "Décret 67-591 (1968-1976) : avenue Jean-Lolive (rue de Paris), rues Jules-Auffret et Gutenberg. Décret 76-76 (1976-2013) : rues Méhul, Candale, Charles-Auray, place de l’Église, rue de l’Ancien-Canal, canal de l’Ourcq, rue Delizy, voie ferrée, rue du Débarcadère. Population : Est 30 129 / 30 659, Ouest 22 929 / 23 138.",
    "93066": "Décret 67-591 (1968-2013) : canal de Saint-Denis (S/N) ; avenue Roger-Sémat, rue Gabriel-Péri, avenue du Président-Wilson (NO/NE). Population : Sud 25 670 / 25 659, NE 51 372 / 50 994, NO 31 236 / 31 109.",
    "93070": "Décret 67-591 (1968-2013) : rues Adrien-Lesesne, du Docteur-Bauer, Albert-Dhalenne (rue du Général-Leclerc absente). Population : Saint-Ouen 29 444 / 30 014, Saint-Denis-Sud 18 055 / 17 769.",
    "94002": "Décret 84-1242 (1985-2013) : avenue du Général-Malleret-Joinville, avenue du Général-Leclerc prolongée jusqu’à la Seine. Population : Nord 26 819 / 26 510, Sud 17 577 / 18 040. Fractions en base seulement en 1994.",
    "94028": "Décret 76-77 (1976-1985) : avenue de la Pompadour, route de Choisy, rue des Mèches, rue de Mesly, rue Gabriel-Péri, rue du Général-Leclerc. Décret 84-1242 (1985-2013) : trois lignes réunies sur le métro 8 au droit de la rue Maurice-Deménitroux. Population : Nord 23 898 / 23 573, Sud 40 402 / 39 040, Ouest 25 546 / 27 915 (bordure du lac approchée). Fractions en base seulement en 1994.",
    "94033": "Limite de Fontenay-Est (décret 76-77), régime 1985-2013 : boulevard de Verdun, avenue de la République, rues André-Tessier, Saint-Germain, du Cheval-Rû, de Rosny, place du Général-Leclerc, rue de Neuilly, boulevard du 25-Août-1944. Population : Est 25 978 / 25 936, Ouest 27 018 / 26 787. Régime 1976-1985 (décret 76-77, art. 5-6) tracé le 8 décembre 2026 : la même ligne de Fontenay-Est, et Vincennes-Fontenay-Nord / -Sud par les rues du Berceau, de l’Ancienne-Mairie (« de la Mairie »), Mauconseil (« Monconseil »), Dalayrac ; Est 310 ha, V-F-Sud 128 ha, V-F-Nord 118 ha ; sans ancre, fractions absentes de la base.",
    "94041": "Décret 67-592 (1968-2013) : voie ferrée, rues Ledru-Rollin, Danielle-Casanova, Francisco-Ferrer, Gabriel-Péri, d’Estienne-d’Orves, avenue Maurice-Thorez, rues Berthelot, Jean-Le-Galleu, Marcel-Hartmann, Jean-Baptiste-Renoult. Population : Est 28 380 / 29 038, Ouest 30 200 / 29 147. Aucune appartenance en base avant 1994.",
    "94046": "Décret 67-592 (1968-2013) : allée des Arbres, rue Jean-Jaurès, rue Pierre-et-Marie-Curie, avenue du Général-Leclerc. Population : Nord 27 200 / 26 154, Sud 26 985 / 27 111.",
    "94068": "Décret 67-592 (1968-2013) : rue de Beaujeu, boulevard de Créteil, avenues Émile-Zola, Foch, Paul-Doumer, des Fusillés-de-Châteaubriant, place des Marronniers, avenues de Médicis, du Colisée, de l’Est, de la Terrasse, rue du Port (O/C) ; avenue de Verdun, voie ferrée, rue de Buffon, avenues Didier, du Bac, Louis-Blanc, boulevards de la Marne et de Bellechasse, rue du Docteur-Roux (C/SE). Population : Centre 30 433 / 30 178, Ouest 24 755 / 25 434, La Varenne 18 989 / 19 206.",
    "94076": "Décret 84-1242 (1985-2013) : boulevard Chastenet-de-Géry … avenue de Stalingrad (20 voies). Population : Ouest 30 965 / 31 564, Est 25 540 / 24 359. Régime 1976-1985 (décret 76-77, art. 2) tracé le 8 décembre 2026, trois lignes : Villejuif 355 ha, L’Haÿ 72 ha, Kremlin-Bicêtre 59 ha, Ivry-Ouest 42 ha ; voie des Postes et sentier des Onze-Arpents absents (raccord de 554 m au point triple Cachan / L’Haÿ) ; sans ancre, fractions absentes de la base.",
    "94078": "Décret 84-1242 (1985-2013) : avenue Anatole-France, rue Bernard-Palissy, rue de Paris prolongée jusqu’à la limite de Valenton. Population : Villeneuve-Saint-Georges 24 389 / 24 221, Valenton 8 606 / 8 546. Fractions en base seulement en 1994.",
    "94080": "Décret 67-592 (1968-2013) : avenue de Paris, avenue du Château, rues Lejemptel, Raymond-du-Temple, de Fontenay, de Montreuil. Population : Est 25 891 / 25 867, Ouest 23 942 / 22 782. Partage 1976-1985 (décret 76-77) tracé le 8 décembre 2026 : rues Diderot, de la Jarry, de la Liberté, avenue de Vorges, rue de Fontenay ; Ouest 91 ha, V-F-Sud 56 ha, V-F-Nord 43 ha ; ancre Ouest seule, fractions V-F absentes de la base.",
    "94081": "Trois régimes tracés : décret 67-592 (Cretté, Barbusse, Montebello, place de l'Église, rue Charpentier lue rue du 18-Juin-1940, Camille-Groult, Camille-Blanc, Albert-Thomas, Rouget-de-Lisle), décret 76-77 (Cretté, Barbusse, Montebello, Château, Audigeois, Robespierre, Gagarine, Rouget-de-Lisle), décret 84-1242 (Est, Ouest, Nord). Population 1985 : Est 27 713 / 27 249, Ouest 28 631 / 27 969, Nord 31 754 / 31 924. Nord absent de la base de 1985 à 1994.",
    "95018": "Trois régimes tracés : décret 67-593 (Nord, Centre, part de Bezons ; voie ferrée, Aubry-Vitet, Vercingétorix, Dolet, Pasteur, Kléber, Victor-Hugo, Vasseur ; route de Cormeilles, Prudhon, Barbusse, Verte), décret 76-78 (Est : Mans, Morinval, Marceau-Guillot, Verdun, Giot, Fief, Belin, Calais, Vaillant-Couturier, 8-Mai-1945 ; part d'Argenteuil-Bezons : voie ferrée, Troupeau, Jaurès, Jean-Moulin, Verte), décret 85-153 (Nord : voie ferrée jusqu'à la rue du Fief). Voie « Paris-Mantes » lue comme la branche vers Sartrouville. Population 1985 : Est 38 199 / 38 785, Nord 27 775 / 28 632, Ouest 38 989 / 38 556. Régime 1964-1968 non tracé (bouts non dits, plan annexé nécessaire). 1964-1985 absent de la base. Repris en décembre 2026. 1964-1967 : décret ; les deux bouts sont approchés.",
    "95127": "Décret 85-153 (1985-2013) : plate-forme de l'ancienne voie ferrée Pontoise-Poissy et chemin de Maudétour pris sur la limite nord de l'IRIS Port Ham-Village (absents de la BD TOPO), puis avenue du Nord, allées des Acacias et de Bellevue, rue du Tertre (« avenue du Tertre »), avenue du Nord, boulevard de la Viosne. Population : Nord 42 036 / 42 031, Sud 18 492 / 17 192.",
    "95268": "Décret 85-153 (1985-2013) : ligne prise sur la limite des IRIS Dame Blanche, La Lutèce et Centre Ville 1, qui suit le texte (chemin rural n° 16 lu rue le Noyer-des-Belles-Filles, parc du Fort, avenues du 8-Mai-1945, du Général-de-Gaulle et François-Mitterrand pour Thorez et Lénine, Le Nôtre, Viollet-le-Duc, Gabriel, Division-Leclerc, Bellevue, Vaillant-Couturier). Population : Ouest 18 397 / 18 441, Est 22 605 / 21 590.",
    "78551": "Décret 67-594 (1968-1976 : Alexandre-Bertrand, Félicien-David, Victor-Hugo, Fourqueux, Bergette, Gallieni, N13, Priolet, puis segment de 1 358 m vers la limite ouest) et décret 76-57 (1976-2013 : route de Poissy D190, N184, Priolet, Gallieni, Bergette, Fourqueux, Victor-Hugo, Diderot, Gréban, Paris, Lyautey, place Royale). Population 1976 : Nord 18 721 / 18 857, Sud 20 753 / 21 796. Aucune fraction en base de 1968 à 1994.",
    "64445": "Décret 82-95 (1982-2013) : limites prises sur les IRIS INSEE nommés d'après les cantons (Pau Centre, Est, Nord, Ouest, Sud, Jurançon), qui reproduisent les populations légales à 2-5 % près ; 48 à 100 % de chaque limite sur les voies du texte. Régime 1973-1982 : ligne Centre/Est du décret 73-669 (Mermoz, Beverly, Montardon, Fouchet, Léon-Bérard, Tourasse), autres limites inchangées. Repris en décembre 2026. 1801-1973 : HYPOTHÈSE d'après les cantons de 1973 (Ouest 16 % de la population contre 22 % en 1968) ; lois de 1847 et 1874 sur plan non publié.",
    "81004": "Décret 73-675 (Nord = rive droite du Tarn ; Centre / Sud : voie ferrée de Terssac, Berchère, Lapérouse, Savary, Colonel-Teyssier, D81), décret 84-1238 (Nord-Ouest / Nord-Est : Louis-Maillé, Gabriel-Soulages, Albert-Thomas) et décret de 1997 (Ouest, Centre, Est, Sud ; Rocade = N88 ; ligne de Castres = voie ferrée non exploitée). Base vide de 1955 à 1998 : 1973 et 1985 sans ancre. Population 1998 : Centre 11 851 / 12 518, Est 10 500 / 10 964, Sud 7 101 / 7 685, Ouest 6 561 / 6 916, Nord-Ouest 8 559 / 8 412, Nord-Est 4 660 / 4 946.",
    "81065": "Décret 73-675 (Nord/Est : Agout, pont Miredames pour le pont de Strasbourg, Miredames, Carnot, Aribat ; Est/Sud : place Soult, D612 = avenue Charles-de-Gaulle et route de Mazamet ; Nord/Sud : Pont-Biais, Alsace-Lorraine, Foch, Albert-Ier, N126 = RN 622) et décret de 1997 (Ouest : D47, D83, Petit-Travet, Lavaur, Léon-Bourgeois, Corbière, Foch, Agout). Esplanade du Mail, rues Durenque et Amiral-Galibert absentes. Population 1998 : Nord 10 567 / 10 622, Est 13 333 / 14 122, Sud 10 625 / 11 040, Ouest 7 003 / 8 100.",
    "83126": "Décret 73-771 : chemins du Couchant, de Selon, des Quatre-Moulins, des Restanques, de La Seyne à Bastian, Jean-Ghibaudo, D18, Louis-Rouvier, de l'Évescat, boulevard de la Corse-Résistante ; les limites de parcelles de 1973 sont remplacées par le plus court chemin (trous de 400 à 1 465 m). Population : Nord 36 075 / 38 604, Sud 27 825 / 24 036. À reprendre avec le cadastre de 1973.",
    "64122": "Décret 73-669 : Milady, Harispe, Espagne, Saint-Martin, Ségur, avenue Kennedy (ancien embranchement SNCF), Kléber, Verdun, Constantine, Marne, Saint-Charles, Reine-Victoria, Impératrice, Haïtzart ; ancienne voie du BAB absente. Population : Ouest 9 701 / 11 427, Est 15 610 / 14 476. À reprendre avec un plan de l'embranchement.",
    "71014": "Décret 73-769 : ancienne limite Autun / Saint-Pantaléon jusqu'à Pont-l'Évêque, puis avenue du 2e-Dragons, Théâtre-Romain, Mazagran, Marchaux, Eumène, Pernette, Docteur-Renaud, Morvan, Barre, D46 jusqu'à Brion. Population (parts) : Nord 58,8 % / 57,6 % légal, Sud 41,2 % / 42,4 %.",
    "94017": "Décrets 76-77 (1976 : part de Bry par De-Gaulle, Stalingrad, Briand, République, A4 ; Ouest/Est par République, Fourny, Égalité, Tunnel, Grévin, Glaisières, Coeuilly, Monument) et 84-1242 (1985 : Ouest par Stalingrad, Jaurès, Talamoni, Église ; Est par Nations, Union, Voltaire, Thorez). Population : Bry 8 591 / 9 447, Centre 26 580 / 26 204, Est 22 973 / 23 473, Ouest 17 723 / 17 391. Régime 1968-1976 (décret 67-592) : parts de Bry (Fourny, Pipée, Bernau, Égalité, République, Briand, Barbusse, voie ferrée, Stalingrad, De-Gaulle, Salengro) et de Joinville (Salengro, voie ferrée, Marne).",
    "87085": "Décrets 73-821 (12 cantons), 82-86 (14), 84-1239 (16) et 87-94 : quatre passes, 1973-2013, lignes reprises d'un régime à l'autre ; numéros de 1982 par la BAN, RN 20 = A20, Rhin-et-Danube par la branche directe. Population 1987 : tous les cantons à moins de 0,4 point sauf Grand-Treuil (-0,47). Base vide de 1941 à 1988 ; avant 1973 (Nord / Sud, quatre cantons de 1901) non tracé. Repris en décembre 2026. 1801, 1901 et 1962 : limite nord-sud, puis Gaudillère ; ruisseau d'Aigueperse et chemin de gauche à relire.",
    "59295": "Arrêté du 15 vendémiaire an X (Rondonneau t. 8, p. 396-397) : rue d'Aire, place, rue de Bailleul, route de Borre (ancienne route par Borre). Écrit le 7 décembre 2026, 1801-2013. Nord 1 832 ha, Sud 922 ha. Population : Sud 30,3 % contre 38,9 % légal ; l'IRIS 4, à cheval sur la rue d'Aire (environ 1 200 habitants à l'ouest), compté entier au Sud par l'INSEE. À vérifier.",
    "59043": "Arrêté du 15 vendémiaire an X (Rondonneau t. 8, p. 396-397) : route et rue de Lille, place, rue de Cassel, de bord à bord par la D933. Écrit le 7 décembre 2026, 1801-2013. Sud-Ouest 2 661 ha, Nord-Est 1 710 ha. Population : Nord-Est 33,2 % contre 33,7 % légal (la variante par la route de Steenvoorde : 28,6 %).",
    "84031": "Arrêté du 7 frimaire an X (Rondonneau t. 8, p. 612) : chemin et porte de Monteux, rue des Halles, porte de Mazan, ancien chemin et route de Mazan. Écrit le 7 décembre 2026, 1801-2013. Nord 2 035 ha, Sud 1 755 ha. Population : Nord 52,3 % contre 51,2 % légal. Grande rue, fontaine de l'Auge, rue de l'Eau-Pendante par le plus court chemin.",
    "54329": "Ordonnance du 28 décembre 1825, art. 4 (Bulletin des lois 1826, p. 32) : Vezouze depuis le confluent (point triple Vitrimont / Rehainviller), canal du château, place, grande rue (= rue de la République), rue Renaudon (= rue Banaudon), rue des Bosquets, chemin des Fours (= rue Villebois-Mareuil), cours de Verdun, D400 (route de Blâmont) jusqu'au bord. Écrit le 7 décembre 2026, 1825-2013, ancres 9914/9915 et 5417/5418. Nord 769 ha, Sud 887 ha. Population : Nord 32,7 % contre 32,8 % légal ; 80 % de la ligne sur des limites d'IRIS. 1815-1825 non tracé. Repris en décembre 2026. 1801-1825 : déduction.",
    "79270": "Arrêté du 5 brumaire an X (Rondonneau t. 8) : faubourg Chalon, rue Chalon, évêché, porte et faubourg Charrault ; 1er à droite en entrant par la route de Paris (ouest). Écrit le 7 décembre 2026, 1801-2013. 1er 379 ha, 2e 142 ha. Prolongements : au nord par la D611, la D24 et la D938 jusqu'au point triple Saivres / Exireuil (1er 68,5 % contre 67,9 % légal ; tout droit par les rues : 58,2 %) ; au sud par la rue de Piozay jusqu'au bord (le 1er touche Saint-Martin sur 900 m, aucune rue ne franchit la Sèvre vers le point triple).",
    "54528": "Arrêté du 17 frimaire an X (Rondonneau t. 8, p. 651) : rue du Temple (= rues Drouas, d'Inglemur, de Liouville, au sud de la cathédrale), montée du Murot, place Croix-de-Fue, rue du Collège jusqu'au rempart, faubourg de la Moselle (= rue Porte-Moselle) ; à l'ouest limites d'IRIS. Écrit le 7 décembre 2026, 1801-2013, ancres 9925/9926 et 5427/5428. Nord 2 192 ha, Sud 897 ha. Population : Nord 64,6 % contre 61,8 % légal (par la rue Michâtel 66,8 %). Place du Peuple non identifiée.",
    "91200": "Arrêté du 3 brumaire an X (Rondonneau t. 8, p. 478-479) : listes de rues et de hameaux, sans limite ; lecture à mi-distance (Voronoï des rues et lieux-dits retrouvés). Écrit le 7 décembre 2026, 1801-1968, ancres 7808/7809. Nord 1 069 ha, Sud 2 006 ha. Neuf noms introuvables (rues de la Halle, Neuve, Croix-Ferrat…) ; la ligne touche le bord à 1,4 et 2,0 km des points triples. Pas de contrôle de population.",
    "59036": "Arrêté du 15 vendémiaire an X (Rondonneau t. 8, p. 401) : listes de rues ; lecture à mi-distance (Voronoï des rues retrouvées et du bord étiqueté par les voisines), aboutit aux points triples. Écrit le 7 décembre 2026, 1801-2013, ancres 5903/5904. Nord 124 ha, Sud 108 ha. Population : Nord 50,0 % contre 40,8 % légal ; neuf rues du Sud introuvables (Béguinage, Pot-Vache, Tribunal…).",
    "59481": "Arrêté du 15 vendémiaire an X (Rondonneau t. 8, p. 402) : listes de rues ; l'Ouest est le nord (Valenciennes), l'Est le sud (Fauroeulx, ville basse). Voronoï des rues retrouvées (Lion-d'Or = George-V, Miroir = Gambetta) et du bord étiqueté par les voisines de 1801. Écrit le 7 décembre 2026, 1801-2013, ancres 5949/5950. Est 913 ha, Ouest 514 ha. Logements : Est 53,7 % contre 56,9 % légal (rue des Écoles actuelle écartée : avec elle 42,1 %). La base met les communes rurales de l'Ouest à l'Est avant 1954 (a_inscrire § 276).",
    "82033": "Décret 73-676 : rue de l'Usine, avenue de Moissac, boulevards du 4-Septembre et de la République, avenue de Toulouse (l'ancienne RN 113) ; le texte ne ferme pas de périmètre. II au nord-est (ses communes rurales) ; prolongée au nord par la route de Moissac, choisie par la population (II 51,3 % contre 52,5 % légal ; par le canal 46,1 %). Écrit le 7 décembre 2026. Base sans canton de 1955 à 1992 (a_inscrire § 278).",
    "63300": "Arrêté du 15 brumaire an X (Rondonneau t. 8) : faubourg de Clermont, rue des Taules (axe rue du Commerce / rue de l'Horloge), faubourg de Layat sur la route de Paris. Écrit le 7 décembre 2026, 1801-2013 ; au nord prolongé par l'avenue de Paris et la D2009. Est 2 064 ha, Ouest 1 192 ha. DOUTE : Est 45,3 % contre 39,9 % légal (vers le point Enval / Châtel-Guyon : 51,1 %) ; 1 000 habitants inexpliqués, rue des Taules ou texte postérieur à revoir.",
    "14366": "Repris en décembre 2026. 1801-1960 : déduction, l'îlot du 1er canton est l'ancienne première section ; les terres prises à Saint-Jacques en 1875 restent au 2e. Le décret 85-144 a été annulé par le Conseil d'État le 23 octobre 1985 (n° 66608, d'après Wikipédia).",
    "59392": "Repris en décembre 2026. 1910-2013 : la Sambre et la loi de 1910.",
    "64102": "Repris en décembre 2026. 1801-1973 : HYPOTHÈSE, la Nive et l'Adour ; 1973 et 1982 par les décrets. Fraction Bayonne-Nord (6452) absente de 1973 à 1982.",
}

# Remarques de REMARQUES révisées après coup (la ville a été reprise) : elles
# remplacent celle du fichier. N'y mettre que des remarques écrites par ce
# script, jamais une remarque d'Adrien.
REVISEES = {"75107", "75111", "75115", "75116", "75118", "78646", "37122", "90010", "86194", "53130", "38544", "83137", "13001", "73065", "62041", "33063", "06088", "77288", "54395", "89387", "89024", "62765", "63113", "71270", "38185", "59183", "27229", "65286", "49007", "44109", "43157", "42218", "41018", "03185", "03190", "37261", "30007", "31555", "30189", "22278", "21231", "53147", "60057", "62160", "79191", "19272", "65440", "66136", "49328", "72181", "10387", "14258", "15014", "16015", "28085", "34032", "35238", "34172", "08409", "29019", "51454", "54329", "56121", "56260", "57463", "59350", "59512", "59599", "62193", "64445", "67482", "68224", "69266", "71076", "74010", "80001", "80021", "82121", "87085", "95018", "59178", "76351", "76540"}

NS = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
NSR = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"


# ---------------------------------------------------------------------------
# lecture
# ---------------------------------------------------------------------------

def psql(sql: str) -> str:
    r = subprocess.run(["psql", "-d", "histgis", "-qAt", "-v", "ON_ERROR_STOP=1"],
                       input=sql, capture_output=True, text=True, cwd=RACINE)
    if r.returncode:
        sys.exit(r.stderr)
    return r.stdout


SQL_DONNEES = r"""
SET search_path TO histgis, public;
WITH a_couper AS (SELECT insee_geofla insee FROM atom JOIN atom_geom USING (atom_id)
                   WHERE insee_geofla IS NOT NULL AND fraction AND atom_id LIKE '%#%'
                   GROUP BY 1 HAVING count(*) > 1),
fr AS (SELECT a.insee_geofla insee, a.atom_id, g.source FROM atom a JOIN atom_geom g USING (atom_id)
        WHERE a.insee_geofla IN (SELECT insee FROM a_couper) AND a.fraction AND a.atom_id LIKE '%#%'),
mb AS (SELECT fr.insee, fr.atom_id, m.unit_id, lower(m.periode) d, upper(m.periode) f
         FROM fr JOIN membership m ON m.atom_id = fr.atom_id AND m.niveau = 'canton'),
nm AS (SELECT mb.*, coalesce(uv.nom, u.nom) nom,
              greatest(mb.d, lower(uv.periode)) d2, least(mb.f, upper(uv.periode)) f2
         FROM mb LEFT JOIN unit u ON u.unit_id = mb.unit_id AND u.niveau = 'canton'
         LEFT JOIN unit_version uv ON uv.unit_id = mb.unit_id AND uv.periode && daterange(mb.d, mb.f))
SELECT json_build_object(
 'circo', (SELECT json_agg(json_build_object('insee', fr.insee, 'atom', fr.atom_id, 'unit', m.unit_id,
                  'd', lower(m.periode), 'f', upper(m.periode)))
             FROM fr JOIN membership m ON m.atom_id = fr.atom_id AND m.niveau = 'circo'),
 'villes', (SELECT json_agg(json_build_object(
      'insee', c.insee,
      'nom', (SELECT n.nom FROM noms_geofla n WHERE n.insee = c.insee LIMIT 1),
      'nfr', (SELECT count(*) FROM fr WHERE fr.insee = c.insee),
      'geofla', (SELECT count(*) FROM fr WHERE fr.insee = c.insee AND fr.source <> 'fraction_cog'),
      'cog', (SELECT count(*) FROM fr WHERE fr.insee = c.insee AND fr.source = 'fraction_cog'),
      'iris', (SELECT count(*) FROM iris_ville i WHERE i.code_insee = c.insee
                 OR (c.insee = '75056' AND i.code_insee LIKE '751%')
                 OR (c.insee = '69123' AND i.code_insee LIKE '693%')
                 OR (c.insee = '13055' AND i.code_insee LIKE '132%'))) ORDER BY c.insee)
      FROM a_couper c),
 'memb', (SELECT json_agg(json_build_object('insee', insee, 'atom', atom_id, 'unit', unit_id, 'nom', nom,
                 'd', coalesce(d2, d), 'f', coalesce(f2, f)) ORDER BY insee, atom_id, coalesce(d2, d))
            FROM nm));
"""


def recette() -> dict[str, str]:
    """La recette §5a de `98`, jouée à blanc : insee -> verdict."""
    r = subprocess.run(["psql", "-q", "-d", "histgis", "-v", "etape=98",
                        "-f", "sql/villes.sql"],
                       capture_output=True, text=True, cwd=RACINE)
    out = {}
    for l in r.stdout.splitlines():
        # une ville coupée à deux niveaux a deux lignes : « 14366 canton », « 14366 circo »
        m = re.match(r"\s*(\d[\dAB]\d{3})( canton| circo)?\s*\|\s*\d{4}-\d\d-\d\d\s*\|(.*)", l)
        if m:
            v = m.group(3).split("|")[-1].strip()
            if m.group(2) and v != "conforme":
                v = f"{m.group(2).strip()} : {v}"
            a = out.get(m.group(1))
            out[m.group(1)] = v if a in (None, "conforme") else a if v == "conforme" else f"{a} ; {v}"
    return out


def a_inscrire() -> dict[str, list[str]]:
    """`a_inscrire_en_base.md` : insee -> numéros des entrées de la ville."""
    out, courant = {}, None
    for l in (ICI / "a_inscrire_en_base.md").read_text(encoding="utf-8").splitlines():
        m = re.match(r"## .*\((\d[\dAB]\d{3})\)\s*$", l)
        if m:
            courant = m.group(1)
            continue
        if l.startswith("## "):
            courant = None
        m = re.match(r"### (\d+)\.", l)
        if m and courant:
            out.setdefault(courant, []).append(m.group(1))
    return out


def lire_xlsx(path: Path) -> dict[str, list[dict]]:
    """Le classeur existant, feuille par feuille, en dictionnaires colonne -> valeur."""
    z = zipfile.ZipFile(path)
    n = {"m": NS}
    ss = []
    if "xl/sharedStrings.xml" in z.namelist():
        for si in ET.fromstring(z.read("xl/sharedStrings.xml")).findall("m:si", n):
            ss.append("".join(t.text or "" for t in si.iter(f"{{{NS}}}t")))
    wb = ET.fromstring(z.read("xl/workbook.xml"))
    rmap = {r.get("Id"): r.get("Target") for r in ET.fromstring(z.read("xl/_rels/workbook.xml.rels"))}
    out = {}
    for s in wb.find("m:sheets", n):
        t = rmap[s.get(f"{{{NSR}}}id")]
        t = t if t.startswith("xl/") else "xl/" + t.lstrip("/")
        rows = []
        for r in ET.fromstring(z.read(t)).iter(f"{{{NS}}}row"):
            row = {}
            for c in r.findall("m:c", n):
                col = re.match(r"[A-Z]+", c.get("r")).group()
                v = c.find("m:v", n)
                if c.get("t") == "s" and v is not None:
                    row[col] = ss[int(v.text)]
                elif c.get("t") == "inlineStr":
                    row[col] = "".join(x.text or "" for x in c.iter(f"{{{NS}}}t"))
                else:
                    row[col] = v.text if v is not None else None
            rows.append(row)
        out[s.get("name")] = rows
    return out


# ---------------------------------------------------------------------------
# périodes
# ---------------------------------------------------------------------------

def D(s):
    return dt.date.fromisoformat(s) if s else dt.date(9999, 1, 1)


def fusionne(iv):
    iv = sorted(iv)
    out = []
    for a, b in iv:
        if out and a <= out[-1][1]:
            out[-1] = (out[-1][0], max(out[-1][1], b))
        else:
            out.append((a, b))
    return out


def soustrait(a, b):
    """Les intervalles de `a` que `b` ne couvre pas."""
    out = []
    for x, y in a:
        cur = [(x, y)]
        for u, v in b:
            nxt = []
            for p, q in cur:
                if v <= p or u >= q:
                    nxt.append((p, q))
                    continue
                if p < u:
                    nxt.append((p, u))
                if v < q:
                    nxt.append((v, q))
            cur = nxt
        out += cur
    return fusionne(out)


def jour(d: dt.date) -> str:
    return str(d.year) if (d.month, d.day) == (1, 1) else d.strftime("%d/%m/%Y")


def periodes(iv) -> str | None:
    return ", ".join(f"{jour(a)}–{jour(b)}" for a, b in iv) or None


def partage(memb):
    """Les périodes où les fractions relèvent d'au moins deux unités, et le maximum simultané."""
    bornes = sorted({m[k] for m in memb for k in ("d", "f")})
    out, mx = [], 0
    for a, b in zip(bornes, bornes[1:]):
        n = len({m["unit"] for m in memb if m["d"] <= a < m["f"]})
        mx = max(mx, n)
        if n >= 2:
            out.append((a, b))
    return fusionne(out), mx


# ---------------------------------------------------------------------------
# écriture xlsx
# ---------------------------------------------------------------------------

# styles : 0 défaut, 1 en-tête, 2 faite, 3 partielle, 4 texte replié, 5 faite replié, 6 partielle replié
STYLES = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<fonts count="2"><font><sz val="10"/><name val="Arial"/></font><font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Arial"/></font></fonts>
<fills count="5"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FF2F5597"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFE2F0D9"/></patternFill></fill>
<fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/></patternFill></fill></fills>
<borders count="2"><border/><border><bottom style="thin"><color rgb="FFBFBFBF"/></bottom></border></borders>
<cellStyleXfs count="1"><xf/></cellStyleXfs>
<cellXfs count="7">
<xf fontId="0" fillId="0" borderId="0" applyAlignment="1"><alignment vertical="top"/></xf>
<xf fontId="1" fillId="2" borderId="1" applyFont="1" applyFill="1" applyAlignment="1"><alignment vertical="center" wrapText="1"/></xf>
<xf fontId="0" fillId="3" borderId="0" applyFill="1" applyAlignment="1"><alignment vertical="top"/></xf>
<xf fontId="0" fillId="4" borderId="0" applyFill="1" applyAlignment="1"><alignment vertical="top"/></xf>
<xf fontId="0" fillId="0" borderId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf fontId="0" fillId="3" borderId="0" applyFill="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
<xf fontId="0" fillId="4" borderId="0" applyFill="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>
</cellXfs></styleSheet>"""


def col(i: int) -> str:
    s = ""
    i += 1
    while i:
        i, r = divmod(i - 1, 26)
        s = chr(65 + r) + s
    return s


def feuille(entetes, lignes, largeurs, repli=(), teinte=None) -> str:
    """Une feuille : en-tête figée, filtre automatique, `teinte(ligne)` -> 'faite'|'partielle'|None."""
    x = [f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
         f'<worksheet xmlns="{NS}" xmlns:r="{NSR}">'
         '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
         '</sheetView></sheetViews><sheetFormatPr defaultRowHeight="12.8"/><cols>']
    for i, w in enumerate(largeurs):
        x.append(f'<col min="{i + 1}" max="{i + 1}" width="{w}" customWidth="1"/>')
    x.append("</cols><sheetData>")

    def cellule(ref, v, s):
        if v is None or v == "":
            return f'<c r="{ref}" s="{s}"/>'
        if isinstance(v, (int, float)) and not isinstance(v, bool):
            return f'<c r="{ref}" s="{s}"><v>{v}</v></c>'
        return f'<c r="{ref}" s="{s}" t="inlineStr"><is><t xml:space="preserve">{escape(str(v))}</t></is></c>'

    x.append('<row r="1" ht="30" customHeight="1">' +
             "".join(cellule(f"{col(i)}1", h, 1) for i, h in enumerate(entetes)) + "</row>")
    for n, l in enumerate(lignes, start=2):
        t = teinte(l) if teinte else None
        cs = []
        for i, v in enumerate(l):
            s = {"faite": 2, "partielle": 3}.get(t, 0)
            if i in repli:
                s = {0: 4, 2: 5, 3: 6}[s]
            cs.append(cellule(f"{col(i)}{n}", v, s))
        x.append(f'<row r="{n}">' + "".join(cs) + "</row>")
    x.append(f'</sheetData><autoFilter ref="A1:{col(len(entetes) - 1)}{len(lignes) + 1}"/></worksheet>')
    return "".join(x)


def classeur(path: Path, feuilles: list[tuple[str, str]]):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml",
                   '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                   '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                   '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
                   '<Default Extension="xml" ContentType="application/xml"/>'
                   '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
                   '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
                   + "".join(f'<Override PartName="/xl/worksheets/sheet{i + 1}.xml" '
                             'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
                             for i in range(len(feuilles)))
                   + "</Types>")
        z.writestr("_rels/.rels",
                   '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                   '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                   '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
                   "</Relationships>")
        z.writestr("xl/workbook.xml",
                   f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="{NS}" xmlns:r="{NSR}"><sheets>'
                   + "".join(f'<sheet name="{escape(nom)}" sheetId="{i + 1}" r:id="rId{i + 1}"/>' for i, (nom, _) in enumerate(feuilles))
                   + "</sheets></workbook>")
        z.writestr("xl/_rels/workbook.xml.rels",
                   '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                   '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                   + "".join(f'<Relationship Id="rId{i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i + 1}.xml"/>'
                             for i in range(len(feuilles)))
                   + f'<Relationship Id="rId{len(feuilles) + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
                   "</Relationships>")
        z.writestr("xl/styles.xml", STYLES)
        for i, (_, xml) in enumerate(feuilles):
            z.writestr(f"xl/worksheets/sheet{i + 1}.xml", xml)


# ---------------------------------------------------------------------------

def main():
    donnees = json.loads(psql(SQL_DONNEES))
    ancien = lire_xlsx(SORTIE) if SORTIE.exists() else {}
    anc_villes = {r.get("A"): r for r in ancien.get("Villes", [])[1:]}

    lignes_csv = list(csv.DictReader(open(ICI / "coupes_ville.csv", encoding="utf-8", newline="")))
    circo_csv = list(csv.DictReader(open(ICI / "coupes_ville_circo.csv", encoding="utf-8", newline="")))
    ancres_csv = list(csv.DictReader(open(ICI / "coupes_ville_ancres.csv", encoding="utf-8", newline="")))
    verdicts = recette()
    inscrire = a_inscrire()

    def ville_de(cle: str) -> str:
        """La ville d'une ligne ; un quartier de Paris (PQ41) compte pour son arrondissement (75111)."""
        return f"751{(int(cle[2:]) + 3) // 4:02d}" if cle.startswith("PQ") else cle

    mcirco = {}
    for m in donnees["circo"]:
        m["d"], m["f"] = D(m["d"]), D(m["f"])
        mcirco.setdefault(m["insee"], []).append(m)

    memb = {}
    for m in donnees["memb"]:
        m["d"], m["f"] = D(m["d"]), D(m["f"])
        memb.setdefault(m["insee"], []).append(m)
    atome_ville = {m["atom"]: m["insee"] for m in donnees["memb"] + donnees["circo"]}

    # fractions : on fusionne les tranches contiguës de même canton et même nom
    fractions = []
    for insee, ms in memb.items():
        for m in sorted(ms, key=lambda m: (m["atom"], m["unit"], m["d"])):
            p = fractions[-1] if fractions else None
            if p and (p["atom"], p["unit"], p["nom"]) == (m["atom"], m["unit"], m["nom"]) and p["f"] >= m["d"]:
                p["f"] = max(p["f"], m["f"])
            else:
                fractions.append(dict(m))

    villes, rangs_fr = [], []
    nb = {"faite": 0, "partielle": 0}
    for v in donnees["villes"]:
        insee = v["insee"]
        anc = anc_villes.get(insee, {})
        nom = v["nom"] or anc.get("B") or ""
        ms = memb.get(insee, [])
        part, mx = partage(ms)
        partx, _ = partage(mcirco.get(insee, []))
        lc = [l for l in lignes_csv if ville_de(l["insee"]) == insee]
        lx = [l for l in circo_csv if l["insee"] == insee]
        tracex = fusionne([(D(l["valid_from"]), D(l["valid_to"])) for l in lc + lx])
        ncx = soustrait(partx, tracex) if lc or lx else []
        traces = fusionne([(D(l["valid_from"]), D(l["valid_to"])) for l in lc])
        non_couvert = soustrait(part, traces) if lc else []
        etat = "À faire" if not (lc or lx) else ("Partielle" if non_couvert or ncx else "Faite")
        # ancres : celles des atomes de la ville
        ancres = sum(1 for a in ancres_csv if atome_ville.get(a["atom_id"]) == insee)
        fr_v = [f for f in fractions if f["insee"] == insee]
        cantons = {}
        for f in fr_v:
            cantons.setdefault((f["unit"], f["nom"]), []).append((f["d"], f["f"]))
        s_col = "\n".join(f"{u} {n} ({periodes(fusionne(iv))})"
                          for (u, n), iv in sorted(cantons.items(), key=lambda k: (k[0][0], min(k[1])[0])))
        origine = ("GEOFLA" if not v["cog"] else "COG" if not v["geofla"]
                   else f"mixte ({v['geofla']} GEOFLA, {v['cog']} COG)")
        rem = (REMARQUES[insee] if insee in REVISEES and (lc or lx)
               else anc.get("R") or (REMARQUES.get(insee) if lc or lx else None))
        if etat == "Faite":
            nb["faite"] += 1
        elif etat == "Partielle":
            nb["partielle"] += 1
        villes.append([insee, nom, insee[:2], v["nfr"], v["nfr"] - 1, mx, v["iris"], origine,
                       "non" if origine == "COG" else "oui", periodes(part), etat, len(lc),
                       periodes(traces), periodes(non_couvert), ancres,
                       verdicts.get(insee) if lc or lx else None, ", ".join(inscrire.get(insee, [])) or None,
                       rem, s_col, len(lx) or None, periodes(partx), periodes(ncx)])
        for f in fr_v:
            rangs_fr.append([insee, nom, f["atom"], f["unit"], f["nom"], f["d"].isoformat(),
                             f["f"].isoformat() if f["f"].year < 9999 else None])

    noms = {v[0]: v[1] for v in villes}
    rangs_l = [[l["insee"], noms.get(ville_de(l["insee"]), ""), l["coupe_id"], l["valid_from"], l["valid_to"] or None,
                l["source"], l["note"], n] for n, ls in (("canton", lignes_csv), ("circo", circo_csv)) for l in ls]

    f1 = feuille(["INSEE", "Commune", "Dép.", "Fractions en base", "Coupes à tracer", "Cantons max. simultanés",
                  "IRIS", "Origine des fractions", "Dans les 119 du skill",
                  "Partage en base (≥ 2 fractions avec canton)", "État", "Lignes tracées", "Périodes tracées",
                  "Partage en base non couvert", "Ancres", "Recette 98 §5a", "À inscrire en base (n°)",
                  "Remarques", "Fractions et cantons", "Lignes de circonscription",
                  "Partage entre circonscriptions", "Dont non couvert"],
                 villes, [8, 27, 5.7, 10, 10, 10, 7, 18, 10, 30, 11, 9, 25, 25, 8, 22, 11, 57, 45, 14, 30, 25],
                 repli=(9, 12, 13, 17, 18, 20, 21),
                 teinte=lambda l: {"Faite": "faite", "Partielle": "partielle"}.get(l[10]))
    f2 = feuille(["INSEE", "Commune", "Fraction", "Canton (unit_id)", "Nom du canton", "Du", "Au"],
                 rangs_fr, [8, 27, 14, 10, 32, 11, 11])
    f3 = feuille(["INSEE", "Commune", "Coupe", "Du", "Au", "Source", "Note", "Niveau"],
                 rangs_l, [8, 22, 10, 11, 11, 8, 120, 9], repli=(6,))
    tmp = SORTIE.with_suffix(".tmp.xlsx")
    classeur(tmp, [("Villes", f1), ("Fractions", f2), ("Lignes tracées", f3)])
    tmp.replace(SORTIE)
    print(f"{SORTIE.relative_to(RACINE)} : {len(villes)} villes ({nb['faite']} faites, {nb['partielle']} partielles), "
          f"{len(rangs_fr)} fractions, {len(rangs_l)} lignes")
    pas_tracees = [k for k in REMARQUES if not any(ville_de(l["insee"]) == k for l in lignes_csv + circo_csv)]
    if pas_tracees:
        print("remarques sans ligne :", pas_tracees)


if __name__ == "__main__":
    main()
