# Cartographie mondiale des séismes avec R

Où se concentrent les séismes les plus profonds ? Sur la carte, les points jaunes se regroupent notamment à l’ouest du Pacifique et le long des Andes. La couleur indique la profondeur en kilomètres et la taille du point représente la magnitude.

![Épicentres de 23 229 séismes de 1965 à 2016. Les points vont du violet pour les foyers superficiels au jaune pour les plus profonds.](resultats/01_carte.png)

[Guide en darija · شرح بالدارجة](Guide_R_Darija.pdf) · [Script R](Seismes.R) · [Totaux par année](resultats/seismes_par_an.csv)

## Ce que montre le catalogue

| Question | Résultat sur la période 1965–2016 |
| --- | --- |
| [Quelle année compte le plus de séismes ?](resultats/02_courbe.png) | Le catalogue en recense **713 en 2011**, puis 445 en 2012. |
| [Quelles magnitudes dominent ?](resultats/03_histogramme.png) | **75,3 %** des séismes retenus ont une magnitude comprise entre 5,5 et 6 inclus. |
| [Les séismes profonds sont-ils plus puissants ?](resultats/04_nuage.png) | La corrélation de Pearson entre profondeur et magnitude est très faible (**r = 0,023**). |

Le seuil de magnitude du catalogue est de 5,5. Les variations annuelles décrivent les événements enregistrés dans cet échantillon. Le pic de 2011 ne suffit pas à établir une hausse de l’activité sismique mondiale.

## Reproduire les graphiques

1. Télécharger et décompresser le dépôt, ou le cloner avec Git.
2. Ouvrir [Seismes.Rproj](Seismes.Rproj) dans RStudio.
3. Ouvrir [Seismes.R](Seismes.R) et cliquer sur **Source**.

Depuis un terminal, avec R installé, les commandes suivantes exécutent le projet puis vérifient ses résultats.

```sh
git clone https://github.com/omar-snikoo/seismes-r.git
cd seismes-r
Rscript Seismes.R
Rscript verifier.R
```

Le dépôt contient [database.csv](database.csv). À la première exécution, le script installe les bibliothèques manquantes depuis CRAN (`ggplot2`, `maps`, `dplyr`, `lubridate`). Il écrit quatre graphiques PNG et un tableau CSV dans [resultats](resultats/). La [version courte](Seismes_Direct.R) permet de parcourir les graphiques dans RStudio sans réécrire ces cinq fichiers.

## Données et contrôles

Le fichier [Significant Earthquakes, 1965–2016](https://www.kaggle.com/datasets/usgs/earthquake-database) de l’US Geological Survey (USGS) est diffusé sous CC0. Sur les 23 412 événements du fichier, 23 232 portent le type `Earthquake`. Le projet écarte les trois profondeurs négatives et conserve **23 229 séismes**. Il convertit les dates américaines et les trois horodatages ISO avant de compter les événements par année.

[verifier.R](verifier.R) relance l’analyse dans un répertoire temporaire. Il compare les 52 totaux annuels au tableau du dépôt et contrôle les principaux résultats ainsi que les quatre exports. Le test utilise toujours le CSV. Pour reproduire la même analyse avec le script principal, laisser le classeur facultatif `seismes_nettoyes.xlsx` hors du dossier, car le script lui donne la priorité.
