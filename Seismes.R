# CARTOGRAPHIE MONDIALE DES SÉISMES | 1965 à 2016
# Ouvre Seismes.Rproj, puis Seismes.R. Clique sur Source pour tout lancer.
# Code reconstitué à partir des diapositives 3 à 8. Les lignes # expliquent le code.
# Source des données (CC0) : USGS, Significant Earthquakes, 1965-2016
# https://www.kaggle.com/datasets/usgs/earthquake-database

# 0. Préparer R -----------------------------------------------------------
# Awel merra, R kay-installer ghir les packages li na9sin.
excel <- "seismes_nettoyes.xlsx"
csv <- "database.csv"
paquets <- c("ggplot2", "maps", "dplyr", "lubridate")
if (file.exists(excel)) paquets <- c(paquets, "readxl")
manquants <- setdiff(paquets, rownames(installed.packages()))
if (length(manquants) > 0) {
  install.packages(manquants, repos = "https://cloud.r-project.org")
}

library(ggplot2)     # graphiques
library(maps)        # contours des pays
library(dplyr)       # filtrer, sélectionner et compter
library(lubridate)   # dates et années

# 1. Diapo 3 | Lire les données -------------------------------------------
# L'archive contient le CSV brut. Si tu ajoutes le classeur du projet,
# le script lit en priorité la feuille Seismes (déjà filtrée par type).
if (file.exists(excel)) {
  donnees <- readxl::read_excel(excel, sheet = "Seismes")
  message("Lecture du classeur Excel, feuille Seismes.")
} else {
  # Si tu as seulement le .R, on récupère le CSV public dans un dossier temporaire.
  if (!file.exists(csv)) {
    url <- "https://www.kaggle.com/api/v1/datasets/download/usgs/earthquake-database"
    archive <- tempfile(fileext = ".zip")
    dossier <- tempfile()
    dir.create(dossier)
    tryCatch({
      download.file(url, archive, mode = "wb")
      unzip(archive, files = "database.csv", exdir = dossier)
    }, error = function(e) message(conditionMessage(e)))
    csv <- file.path(dossier, "database.csv")
    if (!file.exists(csv)) stop("Ouvre le projet décompressé qui contient database.csv.")
  }
  donnees <- read.csv(csv, stringsAsFactors = FALSE)
  message("Lecture du catalogue CSV de l’USGS.")
}

# head() kaywerik les 6 premières lignes. nrow() kay7seb ch7al men ligne.
print(head(donnees))
cat("Lignes au départ :", nrow(donnees), "\n")

# 2. Diapo 3 | Nettoyer les données ---------------------------------------
# filter() kaykhelli ghir les lignes li kay7e99o le critère.
seismes <- donnees %>% filter(Type == "Earthquake")
cat("Séismes avant le filtre sur la profondeur :", nrow(seismes), "\n")
cat("Profondeurs négatives :", sum(seismes$Depth < 0), "\n")

# Le seuil de profondeur est celui du projet. select() garde les colonnes utiles.
seismes <- seismes %>%
  filter(Depth >= 0) %>%
  select(Date, Latitude, Longitude, Depth, Magnitude)

# Le CSV contient des dates mois/jour/année et trois dates ISO avec heure.
# On garde les dix premiers caractères puis on convertit en vraie date.
if (is.numeric(seismes$Date)) {
  seismes$Date <- as.Date(seismes$Date, origin = "1899-12-30")
} else if (inherits(seismes$Date, c("Date", "POSIXt"))) {
  seismes$Date <- as.Date(seismes$Date, tz = "UTC")
} else {
  dates <- substr(seismes$Date, 1, 10)
  formats <- if (file.exists(excel)) c("ymd", "dmy", "mdy") else c("mdy", "ymd")
  seismes$Date <- as.Date(parse_date_time(dates, orders = formats, tz = "UTC"))
}
if (anyNA(seismes)) stop("Vérifie les dates et les cellules vides dans les cinq colonnes.")
cat("Séismes retenus :", nrow(seismes), "\n")
cat("Magnitude minimale :", min(seismes$Magnitude), "\n")
print(head(seismes))

# 3. Diapo 4 | Carte du monde ---------------------------------------------
# Kol no9ta = épicentre. L7ejm = magnitude. Loun = profondeur.
monde <- map_data("world")
carte <- ggplot() +
  geom_polygon(data = monde, aes(long, lat, group = group),
               fill = "grey90", colour = "grey60", linewidth = 0.2) +
  geom_point(data = seismes,
             aes(Longitude, Latitude, size = Magnitude, colour = Depth),
             alpha = 0.6) +
  scale_colour_viridis_c(option = "plasma") +
  scale_size(range = c(0.5, 4)) +
  coord_quickmap() +
  labs(title = "Cartographie mondiale des séismes",
       subtitle = paste(format(nrow(seismes), big.mark = " "), "séismes enregistrés entre",
                        min(year(seismes$Date)), "et", max(year(seismes$Date))),
       x = "Longitude", y = "Latitude", colour = "Profondeur (km)") +
  theme_minimal(base_size = 15)
if (interactive()) print(carte)

# 4. Diapo 5 | Nombre de séismes par année --------------------------------
# $ kaykhtar colonne. year() katjbed l3am men la date.
seismes$Annee <- year(seismes$Date)
seismes_annuels <- seismes %>%
  group_by(Annee) %>%
  summarise(Nombre = n())

# Chno howa l3am li tsjjel fih akbar 3adad dyal zzelazel ?
pic <- seismes_annuels %>% filter(Nombre == max(Nombre))
print(pic)
print(seismes_annuels %>% filter(Annee %in% c(2011, 2012)))

courbe <- ggplot(seismes_annuels, aes(Annee, Nombre)) +
  geom_line(colour = "steelblue", linewidth = 1) +
  geom_point(colour = "steelblue", size = 2) +
  labs(x = "Année", y = "Nombre de séismes enregistrés") +
  theme_minimal(base_size = 15)
if (interactive()) print(courbe)

# 5. Diapo 6 | Distribution des magnitudes --------------------------------
# Kol barre katjma3 les magnitudes f intervalle dyal 0.2.
histogramme <- ggplot(seismes, aes(x = Magnitude)) +
  geom_histogram(binwidth = 0.2, fill = "steelblue", colour = "white") +
  labs(x = "Magnitude", y = "Nombre de séismes") +
  theme_minimal(base_size = 15)
if (interactive()) print(histogramme)

# TRUE vaut 1 et FALSE vaut 0. Leur moyenne donne la proportion.
nombre_6 <- sum(seismes$Magnitude <= 6)
pourcentage <- mean(seismes$Magnitude <= 6) * 100

# 6. Diapo 7 | Profondeur et magnitude ------------------------------------
# Équivalent R du graphique Matplotlib montré dans la diapo.
# Kol no9ta = séisme. Lkhett l7mer = droite de régression linéaire.
nuage <- ggplot(seismes, aes(Depth, Magnitude)) +
  geom_point(colour = "steelblue", alpha = 0.3, size = 1.5) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "red", se = FALSE) +
  labs(x = "Profondeur (km)", y = "Magnitude") +
  theme_minimal(base_size = 15)
if (interactive()) print(nuage)

r <- cor(seismes$Depth, seismes$Magnitude)

# 7. Diapo 8 | Résultats et export ----------------------------------------
cat("\n--- Résultats du projet ---\n")
cat("Nombre de séismes :", nrow(seismes), "\n")
cat("Maximum annuel :", max(pic$Nombre), "en", pic$Annee, "\n")
cat("Magnitude <= 6 :", nombre_6, "sur", nrow(seismes),
    "soit", round(pourcentage, 1), "%\n")
cat("Corrélation de Pearson :", round(r, 3), "\n")

# Les fichiers du dossier resultats sont mis à jour à chaque exécution.
dir.create("resultats", showWarnings = FALSE)
ggsave("resultats/01_carte.png", carte, width = 11, height = 5.2, dpi = 190, bg = "white")
ggsave("resultats/02_courbe.png", courbe, width = 8, height = 4.8, dpi = 200, bg = "white")
ggsave("resultats/03_histogramme.png", histogramme, width = 8, height = 4.8, dpi = 200, bg = "white")
ggsave("resultats/04_nuage.png", nuage, width = 8, height = 4.8, dpi = 200, bg = "white")
write.csv(seismes_annuels, "resultats/seismes_par_an.csv", row.names = FALSE)
cat("Fichiers enregistrés dans", normalizePath("resultats"), "\n")
