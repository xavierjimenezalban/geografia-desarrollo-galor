# 00_download_data.R ------------------------------------------------------------
# Descarga los archivos originales que falten en data/raw/ y comprueba, con su
# suma SHA-256, que todos son los mismos que se usaron en este trabajo.
# Los archivos que ya están en su sitio no se vuelven a bajar.

raw <- file.path("data", "raw")

extraer <- function(zip_url, archivos, destino) {
  zip <- tempfile(fileext = ".zip")
  dir <- tempfile("zip")
  on.exit(unlink(c(zip, dir), recursive = TRUE))
  download.file(zip_url, zip, mode = "wb", quiet = TRUE)
  unzip(zip, exdir = dir)
  todos <- list.files(dir, recursive = TRUE, full.names = TRUE)
  todos <- todos[!grepl("__MACOSX", todos)]
  dir.create(destino, recursive = TRUE, showWarnings = FALSE)
  for (a in archivos) file.copy(todos[basename(todos) == a][1], file.path(destino, a))
}

faltan <- function(dir, archivos) archivos[!file.exists(file.path(raw, dir, archivos))]

# Alsan (2015), material de réplica de la American Economic Review
f <- faltan("alsan_2015", c("precolonial.dta", "placebo.dta"))
if (length(f)) extraer(
  "https://assets.aeaweb.org/asset-server/articles-attachments/aer/data/10501/20130604_data.zip",
  f, file.path(raw, "alsan_2015"))

# Nunn y Puga (2012)
f <- faltan("nunn_puga_2012", "rugged_data.dta")
if (length(f)) extraer("https://diegopuga.org/data/rugged/rugged_data.zip",
                       f, file.path(raw, "nunn_puga_2012"))

# Natural Earth, contornos de los países (1:110 millones)
f <- faltan("natural_earth", "ne_110m_admin_0_countries.geojson")
if (length(f)) {
  dir.create(file.path(raw, "natural_earth"), showWarnings = FALSE)
  download.file(paste0("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/",
                       "master/geojson/ne_110m_admin_0_countries.geojson"),
                file.path(raw, "natural_earth", f), mode = "wb", quiet = TRUE)
}

# Comprobación ------------------------------------------------------------------
sumas <- read.csv(file.path(raw, "SHA256SUMS.csv"))
sumas$actual <- vapply(file.path(raw, sumas$file), digest::digest, "",
                       algo = "sha256", file = TRUE)
distintos <- sumas$file[sumas$actual != sumas$sha256]
if (length(distintos)) {
  stop("Estos archivos no coinciden con los que se usaron: ", paste(distintos, collapse = ", "))
}
message("00: ", nrow(sumas), " archivos originales comprobados")
