# Vérifie la version CSV dans un dossier temporaire, sans toucher aux résultats du projet.
verifier <- function() {
  fichiers <- c("Seismes.R", "database.csv")
  stopifnot("Ouvrir le dossier du projet" = all(file.exists(fichiers)))
  attendu <- read.csv("resultats/seismes_par_an.csv")
  test <- tempfile("seismes-")
  dir.create(test)
  depart <- getwd()
  on.exit({
    setwd(depart)
    unlink(test, recursive = TRUE)
  }, add = TRUE)

  stopifnot(all(file.copy(fichiers, test)))
  setwd(test)
  analyse <- new.env(parent = globalenv())
  source("Seismes.R", local = analyse, encoding = "UTF-8")

  s <- analyse$seismes
  annuel <- read.csv("resultats/seismes_par_an.csv")
  images <- file.path("resultats", c("01_carte.png", "02_courbe.png",
                                    "03_histogramme.png", "04_nuage.png"))
  stopifnot(
    "Taille du catalogue" = nrow(analyse$donnees) == 23412L,
    "Filtre des séismes" = nrow(s) == 23229L && all(s$Depth >= 0),
    "Dates et mesures complètes" = !anyNA(s),
    "Période couverte" = identical(annuel$Annee, 1965:2016),
    "Totaux par année" = identical(annuel, attendu),
    "Maximum annuel" = max(annuel$Nombre) == 713L &&
                       annuel$Annee[which.max(annuel$Nombre)] == 2011L,
    "Magnitudes" = min(s$Magnitude) == 5.5 && sum(s$Magnitude <= 6) == 17492L,
    "Corrélation" = round(analyse$r, 3) == 0.023,
    "Quatre graphiques" = all(file.exists(images)) && all(file.size(images) > 0)
  )
  message("Vérification réussie pour les 52 années et les quatre graphiques.")
}

verifier()
