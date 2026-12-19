# Datos de análisis y diccionario de variables

Los genera `code/01_build_datasets.R`. Codificación UTF-8, separador de coma y celdas vacías donde no hay
dato.

## `tsetse_africa.csv` (522 pueblos)

No se distribuye; se genera al ejecutar el programa.

| Variable | Descripción |
|---|---|
| `name` | Nombre del pueblo en la base original |
| `isocode` | País que asigna la base original |
| `iso2_map` | País usado en la página, con Sudán del Sur separado de Sudán |
| `province` | Provincia cultural de Murdock; agrupa los errores estándar |
| `lat`, `lon` | Coordenadas de la base original |
| `coord_ok` | `FALSE` si la coordenada cae a más de 2,2 grados del país asignado |
| `TSI` | Índice de aptitud para la mosca tsé-tsé, estandarizado |
| `tsi_group` | Cuarto del índice, de 1 (menos apto) a 4 (más apto) |
| `animals` | 1 si tenía animales domésticos grandes |
| `plow` | 1 si usaba el arado |
| `intensive` | 1 si practicaba agricultura intensiva |
| `central` | 1 si tenía centralización política |
| `female_ag` | Participación de las mujeres en la agricultura (0 o 1) |
| `slavery_indigenous` | 1 si había esclavitud indígena |
| `ln_popd_murdock` | Logaritmo de la densidad de población, según Murdock |
| `prop_tropics` | Proporción del territorio en el trópico |
| `meantemp`, `meanrh`, `itx` | Temperatura media, humedad relativa media y su producto |
| `malaria_index` | Índice de malaria |
| `coast`, `river` | Acceso a la costa y a un río |
| `abslat`, `meanalt`, `SI` | Latitud absoluta, altitud media y aptitud agrícola del suelo |

## `tsetse_placebo.csv` (743 pueblos)

No se distribuye; se genera al ejecutar el programa. Tiene las variables de arriba, salvo las que dependen
de la base africana, y además:

| Variable | Descripción |
|---|---|
| `africa` | 1 si el pueblo es africano |
| `language` | Familia lingüística; agrupa los errores estándar |

## `ruggedness.csv` (170 países)

| Variable | Descripción |
|---|---|
| `isocode`, `country_es` | Código y nombre del país |
| `cont_africa` | 1 si está en África |
| `rugged` | Índice de terreno accidentado, en cientos de metros |
| `rgdppc_2000` | PIB real por persona en 2000, en dólares de paridad de poder adquisitivo |
| `slave_exports` | Personas esclavizadas sacadas del país entre 1400 y 1900, estimación |
| `diamonds` | Diamantes de calidad gema extraídos entre 1958 y 2000, en miles de quilates, por cada 100 unidades de `land_area` de la base original |
| `soil` | Porcentaje de suelo fértil |
| `tropical` | Porcentaje de territorio con clima tropical |
| `dist_coast` | Distancia media a la costa, en miles de kilómetros |

## `chagas.csv` (18 países)

| Variable | Descripción |
|---|---|
| `isocode`, `country_es` | Código y nombre del país |
| `population` | Población en 2010 |
| `infected` | Personas infectadas, estimación |
| `at_risk` | Personas en riesgo de infección por el vector, estimación |
| `pct_infected`, `pct_at_risk` | Los dos recuentos anteriores como porcentaje de la población |
