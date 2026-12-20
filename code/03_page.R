# 03_page.R ---------------------------------------------------------------------
# Inserta los datos y los resultados en code/plantilla.html y escribe la página
# interactiva en docs/index.html. La página no necesita conexión ni otras librerías.

a_json <- function(x, ...) as.character(jsonlite::toJSON(x, digits = NA, na = "null", ...))
leer <- function(a) read.csv(file.path("data", "analysis", a), fileEncoding = "UTF-8", na.strings = "")
filas <- function(d) a_json(unname(d), dataframe = "values")
r <- readRDS(file.path("output", "results.rds"))

# Pueblos de África. Los que comparten coordenada se separan un poco para que se vean.
af <- leer("tsetse_africa.csv")
orden <- ave(seq_len(nrow(af)), af$lon, af$lat, FUN = seq_along) - 1
dx <- c(0, .45, -.45, 0, 0)[orden %% 5 + 1]
dy <- c(0, 0, 0, .45, -.45)[orden %% 5 + 1]
si_no <- function(v) ifelse(is.na(v), -1L, as.integer(v))
pueblos <- data.frame(ifelse(af$coord_ok, round(af$lon + dx, 2), NA), round(af$lat + dy, 2),
                      af$tsi_group - 1L, si_no(af$animals), si_no(af$plow), af$iso2_map)

# Contorno de África
mundo <- jsonlite::fromJSON("data/raw/natural_earth/ne_110m_admin_0_countries.geojson",
                            simplifyVector = FALSE)$features
africa <- Filter(function(p) p$properties$CONTINENT == "Africa", mundo)
mapa <- unlist(lapply(africa, function(p) {
  g <- p$geometry
  partes <- if (g$type == "MultiPolygon") g$coordinates else list(g$coordinates)
  lapply(partes, function(q) do.call(rbind, lapply(q[[1]], function(v) round(c(v[[1]], v[[2]]), 1))))
}), recursive = FALSE)

ru <- leer("ruggedness.csv")
co <- haven::read_dta("data/raw/nunn_puga_2012/rugged_data.dta")
co <- co[match(ru$isocode, co$isocode), ]
# Personas esclavizadas por cada 100 km2 (la superficie viene en miles de hectáreas)
trata <- ifelse(ru$cont_africa == 1, round(ru$slave_exports / co$land_area * 10, 2), 0)
stopifnot(!anyNA(trata))
terreno <- data.frame(ru$country_es, round(ru$rugged, 3), round(ru$rgdppc_2000), ru$cont_africa,
                      ifelse(ru$cont_africa == 1, round(ru$slave_exports), 0), trata)
# Globos: países del mapa (coordenadas en décimas de grado) y datos de cada uno
anillos <- function(p) {
  g <- p$geometry
  partes <- if (g$type == "MultiPolygon") g$coordinates else list(g$coordinates)
  lapply(partes, function(q) as.integer(round(10 * unlist(lapply(q[[1]][-1], function(v) c(v[[1]], v[[2]]))))))
}
nombres <- c(TWN = "Taiwán", SOL = "Somalia", CYN = "Norte de Chipre")
paises <- lapply(mundo, function(p) {
  k <- p$properties$ADM0_A3
  list(k = k, n = if (k %in% names(nombres)) nombres[[k]] else p$properties$NAME_ES, g = anillos(p))
})
# Alto de cada país en el mapa, para colocar su nombre encima. Cero si es muy pequeño y va como punto
alto <- vapply(paises, function(p) {
  a <- p$g[[which.max(lengths(p$g))]]
  diff(range(a[seq(2, length(a), 2)])) / 10 * pi / 180
}, 0)
names(alto) <- vapply(paises, `[[`, "", "k")
globo <- data.frame(k = ru$isocode, n = ru$country_es, r = round(ru$rugged, 3), y = round(ru$rgdppc_2000),
                    la = round(as.numeric(co$lat), 1), lo = round(as.numeric(co$lon), 1),
                    alto = ifelse(ru$isocode %in% names(alto), round(alto[ru$isocode], 2), 0),
                    dot = as.integer(!ru$isocode %in% names(alto)))
stopifnot(!anyNA(globo))

ch <- leer("chagas.csv")
chagas <- data.frame(iso = ch$isocode, n = ch$country_es, inf = round(ch$pct_infected, 2),
                     risk = round(ch$pct_at_risk, 1))

tse <- r$res$tse
tse[c("estimate", "ci_low", "ci_high")] <- tse[c("estimate", "ci_low", "ci_high")] * 100
redondear <- function(d) { n <- vapply(d, is.numeric, NA); d[n] <- lapply(d[n], round, 2); d }

piezas <- list(RUG = filas(terreno), CHA = a_json(chagas), AFR = filas(pueblos), MAPA = a_json(mapa),
               GLO = a_json(globo), MUN = a_json(paises, auto_unbox = TRUE),
               RES = a_json(list(tse = redondear(tse), ter = redondear(r$res$ter))),
               NVERIF = as.character(nrow(r$verif)))
pagina <- paste(readLines("code/plantilla.html", encoding = "UTF-8"), collapse = "\n")
for (k in names(piezas)) {
  marca <- paste0("/*", k, "*/")
  stopifnot(lengths(regmatches(pagina, gregexpr(marca, pagina, fixed = TRUE))) == 1)
  partes <- strsplit(pagina, marca, fixed = TRUE)[[1]]
  pagina <- paste0(partes[1], piezas[[k]], partes[2])
}
con <- file("docs/index.html", open = "wb")
writeLines(enc2utf8(pagina), con, useBytes = TRUE)
close(con)
message("03: docs/index.html escrito (", round(file.size("docs/index.html") / 1024), " kB)")
