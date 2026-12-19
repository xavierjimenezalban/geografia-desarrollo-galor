# 01_build_datasets.R -----------------------------------------------------------
# Construye los archivos de data/analysis/ a partir de los originales de data/raw/.

raw <- file.path("data", "raw")
analysis <- file.path("data", "analysis")
dir.create(analysis, showWarnings = FALSE)
guardar <- function(d, archivo) {
  write.csv(d, file.path(analysis, archivo), row.names = FALSE, na = "", fileEncoding = "UTF-8")
}

# Contornos de los países -------------------------------------------------------
mundo <- jsonlite::fromJSON(
  file.path(raw, "natural_earth", "ne_110m_admin_0_countries.geojson"),
  simplifyVector = FALSE)$features

anillos <- function(pais) {
  g <- pais$geometry
  partes <- if (g$type == "MultiPolygon") g$coordinates else list(g$coordinates)
  lapply(partes, function(p) do.call(rbind, lapply(p[[1]], function(v) c(v[[1]], v[[2]]))))
}
contornos <- setNames(lapply(mundo, anillos), vapply(mundo, function(p) p$properties$ADM0_A3, ""))
iso2 <- setNames(vapply(mundo, function(p) p$properties$ISO_A2_EH, ""), names(contornos))
iso2 <- c(iso2, GNB = "GW", STP = "ST", CPV = "CV", COM = "KM", MUS = "MU")
iso2 <- iso2[!duplicated(names(iso2))]

dentro <- function(x, y, a) {
  b <- a[c(nrow(a), seq_len(nrow(a) - 1)), , drop = FALSE]
  cruza <- (a[, 2] > y) != (b[, 2] > y)
  sum(x < (b[cruza, 1] - a[cruza, 1]) * (y - a[cruza, 2]) /
        (b[cruza, 2] - a[cruza, 2]) + a[cruza, 1]) %% 2 == 1
}
# Distancia en grados de un punto a un país; 0 si está dentro
distancia <- function(x, y, pais) {
  if (any(vapply(pais, function(a) dentro(x, y, a), NA))) return(0)
  min(vapply(pais, function(a) min(sqrt((a[, 1] - x)^2 + (a[, 2] - y)^2)), 0))
}

# 1. Mosca tsé-tsé (Alsan, 2015) --------------------------------------------------
leer <- function(dir, a) as.data.frame(haven::zap_formats(haven::zap_labels(haven::zap_label(
  haven::read_dta(file.path(raw, dir, a))))))

af <- leer("alsan_2015", "precolonial.dta")
af$tsi_group <- cut(af$TSI, quantile(af$TSI, 0:4 / 4), labels = 1:4, include.lowest = TRUE)

# La base usa las fronteras anteriores a la independencia de Sudán del Sur
sur <- mapply(function(x, y, iso) iso == "SDN" && distancia(x, y, contornos$SDS) < 1 &&
                distancia(x, y, contornos$SDN) > 0, af$lon, af$lat, af$isocode)
pais_mapa <- ifelse(sur, "SDS", af$isocode)
af$iso2_map <- unname(iso2[pais_mapa])

# Coordenadas que caen a más de 2,2 grados del país que asigna la propia base: el
# pueblo no se dibuja en el mapa, pero se conserva en todos los cálculos
af$coord_ok <- mapply(function(x, y, p) is.null(contornos[[p]]) ||
                        distancia(x, y, contornos[[p]]) <= 2.2, af$lon, af$lat, pais_mapa)
guardar(af[c("name", "isocode", "iso2_map", "province", "lat", "lon", "coord_ok", "TSI",
             "tsi_group", "animals", "plow", "intensive", "central", "female_ag",
             "slavery_indigenous", "ln_popd_murdock", "prop_tropics", "meantemp", "meanrh",
             "itx", "malaria_index", "coast", "river", "abslat", "meanalt", "SI")],
        "tsetse_africa.csv")

pl <- leer("alsan_2015", "placebo.dta")
names(pl)[names(pl) == "plow2"] <- "plow"
guardar(pl[c("name", "africa", "language", "TSI", "animals", "plow", "intensive", "central",
             "female_ag", "slavery_indigenous", "meantemp", "meanrh", "itx", "abslat", "lon",
             "malaria_index", "coast", "river", "meanalt", "SI")], "tsetse_placebo.csv")

# 2. Terreno accidentado (Nunn y Puga, 2012) --------------------------------------
# Se usa el archivo de Stata porque el CSV de los autores está redondeado a tres decimales
r <- leer("nunn_puga_2012", "rugged_data.dta")
nombres <- read.csv(file.path(raw, "country_names_es.csv"), fileEncoding = "UTF-8")
r$diamonds <- r$gemstones / (r$land_area / 100)          # como en el código de los autores
r <- merge(nombres, r, by = "isocode", sort = FALSE)
r <- r[match(nombres$isocode, r$isocode), ]
stopifnot(!anyNA(r$rugged), !anyNA(r$rgdppc_2000))
guardar(r[c("isocode", "country_es", "cont_africa", "rugged", "rgdppc_2000", "slave_exports",
            "diamonds", "soil", "tropical", "dist_coast")], "ruggedness.csv")

# 3. Mal de Chagas (OMS, 2015) ----------------------------------------------------
# Los porcentajes se calculan con los recuentos: la tabla publicada trae erratas en
# la columna de prevalencia (Brasil figura con 0,03 en lugar de 0,61).
ch <- read.csv(file.path(raw, "who_2015", "table1_2010.csv"), fileEncoding = "UTF-8")
ch$pct_infected <- 100 * ch$infected / ch$population
ch$pct_at_risk <- 100 * ch$at_risk / ch$population
guardar(ch, "chagas.csv")

message("01: ", nrow(af), " pueblos africanos (", sum(!af$coord_ok), " sin ubicar), ",
        nrow(pl), " pueblos tropicales, ", nrow(r), " países, ", nrow(ch), " países con Chagas")
