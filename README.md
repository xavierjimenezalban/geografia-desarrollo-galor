# Geografía y desarrollo: la mosca tsé-tsé, las montañas y el chinchorro

Datos, código, informe y página interactiva sobre el capítulo 10 de *El viaje de la humanidad*, de
Oded Galor (2022), «La sombra de la geografía».

**Autores:** Xavier Jiménez-Albán, Lincoln Flor Rojas y Susana Pilaguano Vega.
Teorías del Desarrollo, Maestría en Economía del Desarrollo, FLACSO Ecuador. Diciembre de 2026.

- **Página interactiva:** [`docs/index.html`](docs/index.html), con dos globos que comparan el terreno y el ingreso de
  170 países (`#mundo`) y una parte para cada tema: la mosca tsé-tsé (`#tsetse`), las montañas (`#montanas`) y el chinchorro (`#chagas`)
- **Informe:** [`docs/informe.pdf`](docs/informe.pdf)

## Resumen

Galor sostiene que la geografía influye en el desarrollo, y que su efecto cambia según la historia de
cada lugar. Aquí se comprueban con datos dos ejemplos de su capítulo y se añade uno de América Latina.

| Caso | Datos | Qué se hace | Resultado |
|---|---|---|---|
| La mosca tsé-tsé y el ganado en África | Alsan (2015), 522 pueblos | Réplica, con controles y comparación con otros continentes | Una desviación estándar más de aptitud para la mosca se asocia con 23 puntos porcentuales menos de pueblos con ganado. En zonas tropicales de otros continentes no hay relación |
| El terreno accidentado y el ingreso | Nunn y Puga (2012), 170 países | Réplica, con controles y sin Seychelles | Fuera de África, un punto más de terreno accidentado se asocia con un 21 % menos de ingreso. En África el efecto no se distingue de cero |
| El mal de Chagas en América Latina | OMS (2015), 18 países | Descripción | En 2010 Ecuador tenía la mayor proporción de población en riesgo, 29 %. En Chile y Uruguay era cero |

Los programas comparan 36 coeficientes, con sus errores estándar, con los que publicaron los autores.
Los 36 coinciden (`output/tables/tabA1_replication_check.csv`).

## Qué se replica y qué es propio

Galor no estima estos modelos; resume lo que encontraron otros autores. Aquí se repiten las regresiones
principales de dos de los estudios que cita, con los datos originales y mínimos cuadrados ordinarios.

- **Se replica:** la tabla 1 de Alsan (2015) con controles, su comparación con zonas tropicales de otros
  continentes (tabla 5) y las columnas 1 y 6 de la tabla 1 de Nunn y Puga (2012). No se replican los
  artículos completos.
- **Es propio:** los porcentajes por grupos, los modelos de la mosca sin controles, el efecto neto del
  terreno en África con su intervalo, el cálculo sin Seychelles, la descripción del mal de Chagas y la
  página interactiva.

## Por qué el mal de Chagas

No aparece en el capítulo. Se añade porque continúa una idea suya: el clima limita dónde viven los
insectos que transmiten enfermedades, esas enfermedades frenan el desarrollo y los avances médicos pueden
reducir el daño. El Chagas permite verlo en América Latina y en Ecuador. Muestra que una desventaja geográfica
se puede reducir, pero no mide cuánto afectó al desarrollo.

## ¿Los datos respaldan lo que dice Galor?

| Lo que dice el capítulo | Respaldo |
|---|---|
| La mosca tsé-tsé redujo la cría de ganado en África | Fuerte. Se mantiene con controles y no aparece en otros continentes |
| También frenó el uso del arado | Parcial. Desaparece al comparar solo zonas tropicales |
| El terreno accidentado tuvo un efecto beneficioso en África | Parcial. No perjudica como en el resto del mundo, pero la ventaja no se distingue de cero |

Nunn y Puga ya hicieron pruebas parecidas a la de Seychelles en su tabla 2. Sin los diez países más
pequeños o sin las observaciones más influyentes, sus coeficientes también dan un efecto cercano a cero en
África. La diferencia con el resto del mundo se mantiene positiva.

Estos resultados muestran que dos cosas van juntas. No bastan para demostrar que una cause la otra.

## Contenido

```
├── README.md
├── CITATION.cff               Cómo citar este trabajo
├── LICENSE                    Licencia del código
├── LICENSE-DATA.md            Condiciones de uso de los datos
├── code/
│   ├── run_all.R              Ejecuta todo, en orden
│   ├── 00_download_data.R     Descarga los datos originales y comprueba su suma SHA-256
│   ├── 01_build_datasets.R    Construye los archivos de análisis
│   ├── 02_analysis.R          Modelos, comparación con lo publicado, tablas y figuras
│   ├── 03_page.R              Genera la página interactiva
│   ├── plantilla.html         Textos y diseño de la página
│   ├── informe.Rmd            Fuente del informe
│   ├── preambulo.tex, references.bib
│   ├── published_values.csv   Coeficientes publicados con los que se compara
│   └── session-info.txt       Versiones de R y de los paquetes
├── data/
│   ├── raw/                   Datos originales (ver data/raw/README.md)
│   └── analysis/              Datos listos para el análisis (ver data/analysis/README.md)
├── output/
│   └── tables/                Tablas en CSV
└── docs/                      Página interactiva e informe en PDF
```

## Cómo reproducirlo

Hace falta R 4.1 o posterior, pandoc, una distribución de LaTeX con `xelatex` y conexión a internet la
primera vez. Los paquetes de R se instalan con:

```r
install.packages(c("digest", "ggplot2", "haven", "jsonlite", "kableExtra",
                   "knitr", "rmarkdown", "sandwich"))
```

Después, desde la carpeta principal:

```bash
Rscript code/run_all.R
```

Tarda menos de un minuto. Las figuras se guardan en `output/figures/`; no se incluyen en el repositorio porque
se generan con el código. Si algún coeficiente no coincide con el publicado, el programa se detiene y
muestra cuál es.

Si aparece el aviso «pandoc version 1.12.3 or higher is required», hay que indicar dónde está pandoc.
RStudio y Quarto traen uno propio:

```bash
RSTUDIO_PANDOC=/ruta/a/la/carpeta/de/pandoc Rscript code/run_all.R
```

## Disponibilidad de los datos

Todos los datos son públicos y gratuitos.

| Datos | Fuente | ¿Se incluyen? |
|---|---|---|
| Pueblos de África y de otros continentes | Material de réplica de Alsan (2015), [American Economic Review](https://doi.org/10.1257/aer.20130604) | No. Los descarga `00_download_data.R` |
| Terreno accidentado | [Nunn y Puga (2012)](https://diegopuga.org/data/rugged/) | Sí |
| Mal de Chagas | OMS (2015), *Weekly Epidemiological Record*, 90(6), tabla 1 | Sí, la tabla transcrita |
| Contornos de los países | [Natural Earth](https://www.naturalearthdata.com/), 1:110 millones | Sí |

Los datos de Alsan no se redistribuyen porque no encontramos una licencia que lo permita de forma
expresa. Los archivos que salen de ellos (`tsetse_africa.csv` y `tsetse_placebo.csv`) se generan al
ejecutar el programa. La página incluye solo lo necesario para dibujar el mapa.

## Métodos

**Mosca tsé-tsé.** Mínimos cuadrados ordinarios con errores estándar agrupados por provincia cultural,
como en la tabla 1 de Alsan. Los controles son la proporción de territorio en el trópico, la temperatura,
la humedad y su producto, la malaria, la costa, los ríos, la longitud, la latitud, la altitud y la calidad del
suelo. Después se repite el modelo en zonas tropicales de África y de otros continentes, con errores
agrupados por familia lingüística.

**Terreno accidentado.** Regresión del logaritmo del PIB por persona de 2000 sobre el índice de terreno,
con una interacción para África y errores robustos a la heterocedasticidad (HC1), como en la tabla 1 de
Nunn y Puga. Los controles son los diamantes, la calidad del suelo, el clima tropical y la distancia a
la costa, también con interacción.

**Mal de Chagas.** Porcentajes calculados con los recuentos de la OMS. No se estima ningún modelo.

## Limitaciones

- Los controles descartan algunas explicaciones, pero no todas.
- El índice de la mosca mide si el clima era apto para ella, no cuántas moscas había.
- El resultado del arado es menos firme que el del ganado, porque desaparece al comparar solo zonas
  tropicales.
- En África, el efecto del terreno depende mucho de Seychelles. Sin ese país, con controles, queda cerca
  de cero.
- Los datos por país esconden diferencias internas.
- Doce pueblos de la base de Alsan tienen coordenadas que caen lejos de su país. No se dibujan en el
  mapa, pero se usan en los cálculos.

## Referencias

Alsan, M. (2015). The Effect of the TseTse Fly on African Development. *American Economic Review*, 105(1),
382-410. https://doi.org/10.1257/aer.20130604

Galor, O. (2022). *El viaje de la humanidad*. Ediciones Destino.

Nieto-Sanchez, C., Baus, E. G., Guerrero, D. y Grijalva, M. J. (2015). Positive deviance study to inform a
Chagas disease control program in southern Ecuador. *Memórias do Instituto Oswaldo Cruz*, 110(3), 299-309.
https://doi.org/10.1590/0074-02760140472

Nunn, N. y Puga, D. (2012). Ruggedness: The Blessing of Bad Geography in Africa. *Review of Economics and
Statistics*, 94(1), 20-36. https://doi.org/10.1162/REST_a_00161

Organización Mundial de la Salud (2015). Chagas disease in Latin America: an epidemiological update based
on 2010 estimates. *Weekly Epidemiological Record*, 90(6), 33-43.

## Cómo citar

Jiménez-Albán, X., Flor Rojas, L. y Pilaguano Vega, S. (2026). *Geografía y desarrollo: la mosca tsé-tsé, las
montañas y el chinchorro* [trabajo de la materia Teorías del Desarrollo, FLACSO Ecuador].

Si usa los datos, cite también a sus autores originales.

## Licencia

El código se publica con licencia MIT (`LICENSE`). Los datos conservan las condiciones de sus autores
(`LICENSE-DATA.md`).
