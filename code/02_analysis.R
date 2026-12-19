# 02_analysis.R -----------------------------------------------------------------
# Estima los modelos, los compara con los valores publicados y guarda las tablas
# (output/tables) y las figuras (output/figures).

suppressPackageStartupMessages({
  library(sandwich)
  library(ggplot2)
})
leer <- function(a) read.csv(file.path("data", "analysis", a), fileEncoding = "UTF-8")
tablas <- file.path("output", "tables")
figuras <- file.path("output", "figures")

# Contraste lineal L'b con intervalo de confianza del 95 %.
# Con conglomerados se usa la t con G - 1 grados de libertad, como Stata.
contraste <- function(m, L, grupo = NULL) {
  V <- if (is.null(grupo)) vcovHC(m, "HC1") else vcovCL(m, cluster = grupo, type = "HC1")
  b <- coef(m)
  l <- setNames(numeric(length(b)), names(b))
  l[names(L)] <- L
  est <- sum(l * b)
  se <- sqrt(drop(t(l) %*% V %*% l))
  gl <- if (is.null(grupo)) df.residual(m) else length(unique(grupo)) - 1
  data.frame(estimate = est, se = se, ci_low = est - qt(.975, gl) * se,
             ci_high = est + qt(.975, gl) * se, p_value = 2 * pt(-abs(est / se), gl),
             n = nobs(m), clusters = if (is.null(grupo)) NA else gl + 1)
}

# 1. Mosca tsé-tsé ----------------------------------------------------------------
af <- leer("tsetse_africa.csv")
resultados <- c(animals = "Ganado", plow = "Arado", intensive = "Agricultura intensiva",
                central = "Centralización política", female_ag = "Mujeres en la agricultura",
                slavery_indigenous = "Esclavitud indígena",
                ln_popd_murdock = "Densidad de población (log)")
clima <- c("prop_tropics", "meantemp", "meanrh", "itx")
todos <- c(clima, "malaria_index", "coast", "river", "lon", "abslat", "meanalt", "SI")
espec <- list("Sin controles" = NULL, "Clima" = clima, "Todos los controles" = todos)

africa <- do.call(rbind, lapply(names(resultados), function(y) {
  d <- af[!is.na(af[[y]]), ]
  do.call(rbind, lapply(names(espec), function(e) {
    m <- lm(reformulate(c("TSI", espec[[e]]), y), d)
    cbind(outcome = y, label = resultados[[y]], spec = e, contraste(m, c(TSI = 1), d$province))
  }))
}))

# Placebo: la misma ecuación en pueblos tropicales de África y de otros continentes
pl <- leer("tsetse_placebo.csv")
ctrl_pl <- c("meantemp", "meanrh", "itx", "abslat", "lon", "malaria_index", "coast", "river",
             "meanalt", "SI")
placebo <- do.call(rbind, lapply(setdiff(names(resultados), "ln_popd_murdock"), function(y) {
  d <- pl[!is.na(pl[[y]]), ]
  f <- as.formula(paste(y, "~ (TSI +", paste(ctrl_pl, collapse = " + "), ") * africa"))
  m <- lm(f, d)
  rbind(
    cbind(outcome = y, label = resultados[[y]], region = "África",
          contraste(m, c(TSI = 1, "TSI:africa" = 1), d$language)),
    cbind(outcome = y, label = resultados[[y]], region = "Otros continentes",
          contraste(m, c(TSI = 1), d$language)),
    cbind(outcome = y, label = resultados[[y]], region = "Diferencia",
          contraste(m, c("TSI:africa" = 1), d$language)))
}))

# Porcentajes por cuartos del índice
cuartos <- do.call(rbind, lapply(c("animals", "plow"), function(y) {
  data.frame(outcome = y, tsi_group = 1:4,
             n = as.vector(tapply(!is.na(af[[y]]), af$tsi_group, sum)),
             pct = as.vector(tapply(af[[y]], af$tsi_group, mean, na.rm = TRUE)) * 100)
}))

# 2. Terreno accidentado ------------------------------------------------------------
r <- leer("ruggedness.csv")
r$ln_y <- log(r$rgdppc_2000)
terreno_en <- function(d, muestra) {
  fs <- list("Sin controles" = ln_y ~ rugged * cont_africa,
             "Todos los controles" = ln_y ~ (rugged + diamonds + soil + tropical + dist_coast) *
               cont_africa)
  do.call(rbind, lapply(names(fs), function(e) {
    m <- lm(fs[[e]], d)
    k <- list("Resto del mundo" = c(rugged = 1), "África" = c(rugged = 1, "rugged:cont_africa" = 1),
              "Diferencia" = c("rugged:cont_africa" = 1))
    do.call(rbind, lapply(names(k), function(g)
      cbind(sample = muestra, region = g, spec = e, contraste(m, k[[g]]))))
  }))
}
terreno <- rbind(terreno_en(r, "Todos los países"),
                 terreno_en(r[r$country_es != "Seychelles", ], "Sin Seychelles"))
conjunto <- contraste(lm(ln_y ~ rugged, r), c(rugged = 1))

# 3. Mal de Chagas --------------------------------------------------------------------
ch <- leer("chagas.csv")
ch <- ch[order(-ch$pct_at_risk), ]

# Verificación contra los valores publicados ---------------------------------------------
# Fuentes: analysis.txt (Alsan) y rugged_regr.log (Nunn y Puga), los registros de Stata
# que los autores distribuyen con sus datos.
pub <- read.csv(file.path("code", "published_values.csv"), fileEncoding = "UTF-8")
obtener <- function(estudio, clave, grupo) switch(estudio,
  "Alsan, tabla 1" = africa[africa$outcome == clave & africa$spec == grupo, ],
  "Alsan, tabla 5" = placebo[placebo$outcome == clave & placebo$region == grupo, ],
  "Nunn y Puga, tabla 1" = terreno[terreno$sample == "Todos los países" &
                                     terreno$region == clave & terreno$spec == grupo, ])
verif <- do.call(rbind, lapply(seq_len(nrow(pub)), function(i) {
  x <- obtener(pub$study[i], pub$key[i], pub$group[i])
  stopifnot(nrow(x) == 1)
  cbind(pub[i, ], replicated = x$estimate, replicated_se = x$se)
}))
verif$match <- abs(verif$replicated - verif$published) < 1e-5 &
  abs(verif$replicated_se - verif$published_se) < 1e-5
if (!all(verif$match)) {
  print(verif)
  stop("Hay resultados que no coinciden con los publicados")
}

# Tablas ------------------------------------------------------------------------------------
guardar <- function(d, a) {
  num <- vapply(d, is.numeric, NA)
  d[num] <- lapply(d[num], signif, 7)
  write.csv(d, file.path(tablas, a), row.names = FALSE, na = "", fileEncoding = "UTF-8")
}
guardar(cuartos, "tab1_tsetse_quartiles.csv")
guardar(africa, "tab2_tsetse_regressions.csv")
guardar(placebo, "tab3_tsetse_placebo.csv")
guardar(terreno, "tab4_ruggedness_regressions.csv")
guardar(ch, "tab5_chagas.csv")
guardar(verif, "tabA1_replication_check.csv")

# Figuras -----------------------------------------------------------------------------------
tema <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        strip.text = element_text(face = "bold", hjust = 0), legend.position = "bottom",
        legend.title = element_blank(), axis.title.x = element_text(hjust = 0, size = 10))
azul <- "#257de0"; naranja <- "#f47230"; gris <- "#8a8a86"
coma <- function(x) format(x, decimal.mark = ",", trim = TRUE)
figura <- function(p, nombre, ancho, alto) {
  ggsave(file.path(figuras, paste0(nombre, ".png")), p, width = ancho, height = alto, dpi = 300,
         bg = "white")
  ggsave(file.path(figuras, paste0(nombre, ".pdf")), p, width = ancho, height = alto,
         device = cairo_pdf)
}

# Figura 1. Porcentaje de pueblos con ganado y arado por cuartos del índice
d1 <- transform(cuartos, o = factor(resultados[outcome], c("Ganado", "Arado")),
                g = factor(tsi_group, 4:1, rev(c("Poco apto", "Algo apto", "Apto", "Muy apto"))))
figura(ggplot(d1, aes(pct, g)) + geom_col(fill = naranja, width = .6) +
         geom_text(aes(label = paste0(round(pct), " %")), hjust = -.15, size = 3.2) +
         facet_wrap(~o) + scale_x_continuous(limits = c(0, 100), labels = coma) +
         labs(x = "Porcentaje de pueblos", y = "Clima para la mosca") + tema,
       "fig1_tsetse_quartiles", 6.5, 2.6)

# Figura 2. Coeficientes del índice: con y sin controles, y placebo
bin <- names(resultados)[1:4]
d2 <- rbind(
  with(africa[africa$outcome %in% bin, ],
       data.frame(label, fila = spec, estimate, ci_low, ci_high, panel = "África")),
  with(placebo[placebo$outcome %in% bin & placebo$region == "Otros continentes", ],
       data.frame(label, fila = "Otros continentes, sin tsé-tsé", estimate, ci_low, ci_high,
                  panel = "Otros continentes")))
d2$label <- factor(d2$label, resultados[bin])
d2$fila <- factor(d2$fila, rev(c(names(espec), "Otros continentes, sin tsé-tsé")))
figura(ggplot(d2, aes(estimate * 100, fila, colour = panel)) +
         geom_vline(xintercept = 0, colour = "grey60") +
         geom_linerange(aes(xmin = ci_low * 100, xmax = ci_high * 100), linewidth = .8) +
         geom_point(size = 2.4) + facet_wrap(~label) +
         scale_colour_manual(values = c("África" = naranja, "Otros continentes" = azul)) +
         scale_x_continuous(labels = coma) +
         labs(x = "Puntos porcentuales por una desviación estándar del índice (IC del 95 %)",
              y = NULL) + tema + theme(axis.title.x = element_text(hjust = 1)), "fig2_tsetse_coefficients", 7, 4)

# Figura 3. Terreno e ingreso
r$region <- ifelse(r$cont_africa == 1, "África", "Resto del mundo")
figura(ggplot(r, aes(rugged, rgdppc_2000, colour = region)) + geom_point(size = 1.5, alpha = .85) +
         geom_smooth(method = "lm", formula = y ~ x, se = TRUE, linewidth = .8, alpha = .15) +
         facet_wrap(~region) +
         scale_y_log10(labels = function(x) format(x, big.mark = " ", scientific = FALSE, trim = TRUE)) +
         scale_colour_manual(values = c("África" = naranja, "Resto del mundo" = azul)) +
         labs(x = "Índice de terreno accidentado",
              y = "PIB real por persona, 2000 (escala log.)") +
         tema + theme(legend.position = "none"), "fig3_ruggedness_scatter", 6.5, 3.2)

# Figura 4. Efecto del terreno, en porcentaje de ingreso
d4 <- terreno[terreno$region != "Diferencia" & !(terreno$region != "África" &
                                                   terreno$sample == "Sin Seychelles"), ]
d4$g <- ifelse(d4$sample == "Sin Seychelles", "África, sin Seychelles", d4$region)
d4$g <- factor(d4$g, c("Resto del mundo", "África", "África, sin Seychelles"))
d4$spec <- factor(d4$spec, c("Todos los controles", "Sin controles"))
pc <- function(b) (exp(b) - 1) * 100
figura(ggplot(d4, aes(pc(estimate), spec, colour = g == "Resto del mundo")) +
         geom_vline(xintercept = 0, colour = "grey60") +
         geom_linerange(aes(xmin = pc(ci_low), xmax = pc(ci_high)), linewidth = .8) +
         geom_point(size = 2.4) + facet_wrap(~g, ncol = 1) +
         scale_colour_manual(values = c("TRUE" = azul, "FALSE" = naranja), guide = "none") +
         scale_x_continuous(labels = coma) +
         labs(x = "Diferencia de ingreso (%) por un punto más de terreno accidentado (IC del 95 %)",
              y = NULL) + tema, "fig4_ruggedness_coefficients", 6.5, 3.2)

# Figura 5. Población en riesgo de Chagas
ch$country_es <- factor(ch$country_es, rev(ch$country_es))
figura(ggplot(ch, aes(pct_at_risk, country_es, fill = isocode == "ECU")) + geom_col(width = .65) +
         geom_text(aes(label = format(round(pct_at_risk, 1), decimal.mark = ",", nsmall = 1,
                                      trim = TRUE)), hjust = -.2, size = 3) +
         scale_fill_manual(values = c("TRUE" = azul, "FALSE" = "#b4b4b0"), guide = "none") +
         scale_x_continuous(expand = expansion(c(0, .1))) +
         labs(x = "Porcentaje de la población en riesgo, 2010", y = NULL) + tema,
       "fig5_chagas_at_risk", 6.5, 4)

# Resultados que usa la página interactiva ------------------------------------------------------
res <- list(
  tse = rbind(
    with(africa[africa$outcome %in% c("animals", "plow"), ],
         data.frame(outcome, fila = spec, grupo = "africa", estimate, ci_low, ci_high)),
    with(placebo[placebo$outcome %in% c("animals", "plow") & placebo$region == "Otros continentes", ],
         data.frame(outcome, fila = "Otros continentes", grupo = "resto", estimate, ci_low, ci_high))),
  ter = with(terreno[terreno$sample == "Todos los países" & terreno$region != "Diferencia", ],
             data.frame(region, fila = spec, grupo = ifelse(region == "África", "africa", "resto"),
                        estimate = pc(estimate), ci_low = pc(ci_low), ci_high = pc(ci_high))))
saveRDS(list(res = res, africa = africa, placebo = placebo, terreno = terreno, cuartos = cuartos,
             conjunto = conjunto, chagas = ch, verif = verif), file.path("output", "results.rds"))

message("02: ", nrow(verif), " coeficientes publicados reproducidos; ",
        length(list.files(tablas)), " tablas y ", length(list.files(figuras, "png$")), " figuras")
