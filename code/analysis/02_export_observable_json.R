# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Reunir los datos de los gráficos 1, 3 y 4 del artículo con la
#   misma limpieza de 01_describe_femicidios.R y escribirlos como JSON para
#   los gráficos de Observable Plot del sitio de El Quantificador. El
#   gráfico 2 (denuncias y su variación anual en dos paneles) se queda como
#   imagen en el sitio.
# Inputs:  data/raw/muertes_fem_fiscalia.csv, data/raw/femicidios_aldea.xlsx,
#   data/raw/EDG_*.sav (leídos por code/cleaning/01_clean_registro_civil.R y
#   code/cleaning/02_clean_mingob.R)
# Outputs: outputs/observable/grafico1.json, grafico3.json y grafico4.json
# ============================================================

# 0. Setup ----

library(tidyverse)
library(jsonlite)

article_slug <- "femicidios-2023"
source_script <- "code/analysis/02_export_observable_json.R"
output_dir <- "outputs/observable"

# Morados de theme_women en 01_describe_femicidios.R.

purple_women <- "#88398a"
purple_women2 <- "#52307c"
purple_women3 <- "#ca93d9"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# 02_clean_mingob.R llama a 01_clean_registro_civil.R y deja en el entorno
# las muertes violentas por sexo (Registro Civil) y la base conjunta de las
# tres fuentes (femicidios_conjunta2).

source("code/cleaning/02_clean_mingob.R")

muertes_fem <-
  read_csv("data/raw/muertes_fem_fiscalia.csv", show_col_types = FALSE) |>
  filter(tipo != "Total")

# 2. Prepare data ----

# Gráfico 1: femicidios y otras muertes de mujeres por año (FGE), apiladas.

deaths_by_type <-
  muertes_fem |>
  transmute(anio = as.character(año), tipo, cantidad)

# Gráfico 3: muertes violentas de mujeres como porcentaje del total.

women_share <-
  muertes_genero_perc |>
  filter(sexo == "mujer") |>
  transmute(
    anio = as.character(year),
    serie = "Mujeres",
    porcentaje = round(percent, 2)
  )

# Gráfico 4: las tres fuentes entre 2014 y 2021.

sources_compared <-
  femicidios_conjunta2 |>
  ungroup() |>
  transmute(anio = as.character(año), fuente, cantidad = as.integer(cantidad))

# 3. Write outputs ----

caption_grafico1 <- paste(
  "El gráfico representa las muertes de mujeres en contexto delictivo desde",
  "agosto de 2014, cuando se tipificó el delito de femicido en el COIP",
  "ecuatoriano, hasta finales de octubre del 2022, cuando los datos fueron",
  "extraídos del panel de visualización del Consejo Nacional para la Igualdad",
  "de Género, localizado en la página web de la Fiscalía General del Estado.",
  "Las etiquetas muestran los totales de femicidios y otras muertes, que",
  "incluyen asesinatos, homicidios intencionales, sicariatos, robos,",
  "ejecuciones extrajudiciales, entre otros."
)

caption_grafico3 <- paste(
  "Se muestra el porcentaje de muertes violentas de mujeres como porcentaje",
  "(%) del total entre hombres y mujeres reportadas por el Registro Civil",
  "(datos disponibles en el INEC)."
)

# Nota tal como aparece en la imagen publicada del gráfico 4.

caption_grafico4 <- paste(
  "Nota: se presentan datos de muertes violentas de mujeres de diversas",
  "fuentes del Ecuador en los períodos para los que existen disponibilidad de",
  "datos. Los datos del Registro Civil contienen todas las muertes",
  "categorizadas como muertes violentas y las muertes violentas de la FGE",
  "provienen de un reporte oficial del la Comisión Especial de Estadística de",
  "Seguridad, Justicia, Crimen y Transparencia. Los datos de la Fundación",
  "ALDEA constituyen un indicador alternativo de los femicidios y no son",
  "necesariamente comparables cada año por problemas metodológicos."
)

charts <- list(
  grafico1 = list(
    id = paste0(article_slug, "-grafico1"),
    kind = "facet-bar",
    config = list(
      heading = list(
        title = "Muertes de Mujeres en Contexto Delictivo 2014-2022",
        subtitle = "Fuente: Consejo Nacional para la Igualdad de Género"
      ),
      source_note = caption_grafico1,
      x = "anio",
      series = "tipo",
      series_order = c("Otras", "Femicidio"),
      stack = TRUE,
      y = "cantidad",
      value_axis_label = "Número de muertes",
      group_width = 0.7,
      palette = list("Femicidio" = purple_women, "Otras" = purple_women2),
      tip_fields = list(
        list(field = "anio", label = "Año"),
        list(field = "tipo", label = "Tipo de muerte"),
        list(field = "cantidad", label = "Muertes")
      )
    ),
    source_script = source_script,
    data = deaths_by_type
  ),
  grafico3 = list(
    id = paste0(article_slug, "-grafico3"),
    kind = "line",
    config = list(
      heading = list(
        title = "Muertes Violentas en Ecuador 2011-2020",
        subtitle = "Fuente: Registro Civil"
      ),
      source_note = caption_grafico3,
      x = "anio",
      y = "porcentaje",
      series = "serie",
      y_label = "Porcentaje (%) de muertes sobre el total",
      y_domain = c(8, 20),
      y_ticks = seq(8, 20, 2),
      value_format = "decimal2",
      show_points = TRUE,
      palette = list("Mujeres" = purple_women)
    ),
    source_script = source_script,
    data = women_share
  ),
  grafico4 = list(
    id = paste0(article_slug, "-grafico4"),
    kind = "facet-bar",
    config = list(
      heading = list(
        title = "Muertes Violentas de Mujeres/Femicidios en Ecuador 2014-2021",
        subtitle = "Comparación entre fuentes Fundación ALDEA, Fiscalía General (FGE) y Registro Civil"
      ),
      source_note = caption_grafico4,
      x = "anio",
      series = "fuente",
      series_order = c("ALDEA", "FGE", "Registro Civil"),
      y = "cantidad",
      show_labels = FALSE,
      value_axis_label = "Número de femicidios",
      palette = list(
        "ALDEA" = purple_women,
        "FGE" = purple_women2,
        "Registro Civil" = purple_women3
      ),
      tip_fields = list(
        list(field = "anio", label = "Año"),
        list(field = "fuente", label = "Fuente"),
        list(field = "cantidad", label = "Muertes")
      )
    ),
    source_script = source_script,
    data = sources_compared
  )
)

walk2(
  charts,
  names(charts),
  \(chart, chart_name) {
    write_json(
      chart,
      file.path(output_dir, paste0(chart_name, ".json")),
      auto_unbox = TRUE,
      pretty = TRUE,
      digits = NA
    )
  }
)
