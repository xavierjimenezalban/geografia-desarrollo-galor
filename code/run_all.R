# run_all.R ---------------------------------------------------------------------
# Reproduce todo el trabajo, en orden. Se ejecuta desde la raíz del proyecto:
#   Rscript code/run_all.R

if (!file.exists("code/run_all.R")) stop("Ejecutar desde la raíz del proyecto")
for (d in c("data/analysis", "output/figures", "output/tables", "docs"))
  dir.create(d, recursive = TRUE, showWarnings = FALSE)

for (s in c("00_download_data.R", "01_build_datasets.R", "02_analysis.R", "03_page.R"))
  source(file.path("code", s), local = new.env(), encoding = "UTF-8")

# Fecha interna fija: si el contenido no cambia, el PDF sale idéntico
Sys.setenv(SOURCE_DATE_EPOCH = as.integer(as.POSIXct("2026-12-19 12:00", tz = "UTC")))
rmarkdown::render("code/informe.Rmd", output_file = "informe.pdf", output_dir = "output",
                  quiet = TRUE, envir = new.env())
invisible(file.copy("output/informe.pdf", "docs/informe.pdf", overwrite = TRUE))
message("04: output/informe.pdf escrito")

paquetes <- c("digest", "ggplot2", "haven", "jsonlite", "kableExtra", "knitr", "rmarkdown", "sandwich")
writeLines(c(R.version.string, paste("pandoc", rmarkdown::pandoc_version()), "",
             paste(paquetes, vapply(paquetes, function(p) as.character(packageVersion(p)), ""))),
           "code/session-info.txt")
