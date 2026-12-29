# 1. Installer et charger les bibliothèques
packs <- c("ggplot2", "maps", "dplyr", "lubridate")
manque <- setdiff(packs, rownames(installed.packages()))
if (length(manque) > 0) {
  install.packages(manque, repos = "https://cloud.r-project.org")
}

library(ggplot2)
library(maps)
library(dplyr)
library(lubridate)

# 2. Charger les données
fichier <- "database.csv"
if (!file.exists(fichier)) {
  url <- "https://www.kaggle.com/api/v1/datasets/download/usgs/earthquake-database"
  archive <- tempfile(fileext = ".zip")
  download.file(url, archive, mode = "wb")
  fichier <- unzip(archive, files = "database.csv", exdir = tempdir())
}
donnees <- read.csv(fichier)

# 3. Nettoyer les données
seismes <- donnees %>%
  filter(Type == "Earthquake", Depth >= 0) %>%
  select(Date, Latitude, Longitude, Depth, Magnitude)

dates <- substr(seismes$Date, 1, 10)
seismes$Date <- as.Date(parse_date_time(dates, c("mdy", "ymd")))
seismes$Annee <- year(seismes$Date)
print(nrow(seismes))

# 4. Carte mondiale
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
       subtitle = paste(format(nrow(seismes), big.mark = " "),
                        "séismes enregistrés entre 1965 et 2016"),
       x = "Longitude", y = "Latitude", colour = "Profondeur (km)") +
  theme_minimal(base_size = 15)
print(carte)

# 5. Évolution annuelle
annuel <- seismes %>%
  group_by(Annee) %>%
  summarise(Nombre = n())

print(filter(annuel, Nombre == max(Nombre)))
print(filter(annuel, Annee == 2012))

courbe <- ggplot(annuel, aes(Annee, Nombre)) +
  geom_line(colour = "steelblue", linewidth = 1) +
  geom_point(colour = "steelblue", size = 2) +
  labs(x = "Année", y = "Nombre de séismes enregistrés") +
  theme_minimal(base_size = 15)
print(courbe)

# 6. Distribution des magnitudes
histogramme <- ggplot(seismes, aes(x = Magnitude)) +
  geom_histogram(binwidth = 0.2, fill = "steelblue", colour = "white") +
  labs(x = "Magnitude", y = "Nombre de séismes") +
  theme_minimal(base_size = 15)
print(histogramme)
print(round(mean(seismes$Magnitude <= 6) * 100, 1))

# 7. Profondeur et magnitude
nuage <- ggplot(seismes, aes(Depth, Magnitude)) +
  geom_point(colour = "steelblue", alpha = 0.3, size = 1.5) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "red", se = FALSE) +
  labs(x = "Profondeur (km)", y = "Magnitude") +
  theme_minimal(base_size = 15)
print(nuage)
print(round(cor(seismes$Depth, seismes$Magnitude), 3))
