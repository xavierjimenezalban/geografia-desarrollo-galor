# Datos originales

Estos archivos no se modifican. `code/00_download_data.R` baja los que falten y comprueba que sean los
mismos que se usaron, con las sumas de `SHA256SUMS.csv`. Última descarga: 19 de diciembre de 2026.

| Archivo | Contenido | Origen |
|---|---|---|
| `alsan_2015/precolonial.dta` | 522 pueblos africanos | [Material de réplica de Alsan (2015)](https://assets.aeaweb.org/asset-server/articles-attachments/aer/data/10501/20130604_data.zip) |
| `alsan_2015/placebo.dta` | Pueblos tropicales de África y de otros continentes | El mismo |
| `nunn_puga_2012/rugged_data.dta` | Terreno, ingreso y otras variables por país | [Página de Diego Puga](https://diegopuga.org/data/rugged/rugged_data.zip) |
| `who_2015/table1_2010.csv` | Población, infectados y población en riesgo de Chagas, 2010 | Transcripción de la tabla 1 de [OMS (2015)](https://web.archive.org/web/2015id_/http://www.who.int/wer/2015/wer9006.pdf) |
| `natural_earth/ne_110m_admin_0_countries.geojson` | Contornos de los países | [Natural Earth](https://github.com/nvkelso/natural-earth-vector) |
| `country_names_es.csv` | Nombres de los países en español | Elaboración propia |

Los archivos de `alsan_2015/` no se distribuyen aquí; se descargan al ejecutar el programa.

Del terreno se usa el archivo de Stata y no el CSV, porque el CSV de los autores está redondeado a tres
decimales y con él los coeficientes cambian a partir del quinto decimal.
