# ============================================================
# Descarga de las defunciones generales del INEC
# Author: Alejandra Marchán Cascante y Daniel Sánchez Pazmiño
# Purpose: Descargar del INEC las bases SPSS de defunciones generales de
#   2011 a 2020 y guardarlas en data/raw/ con los nombres que lee
#   01_clean_registro_civil.R. La base de 2021 ya está versionada.
# Inputs:  Archivos ZIP publicados en ecuadorencifras.gob.ec
# Outputs: data/raw/EDG_2011.sav a data/raw/EDG_2020.sav (con los nombres
#   BBD_EDG_2017_spss.sav y BDD_EDG_2019.sav para 2017 y 2019)
# ============================================================

# 0. Setup ----

library(dplyr)
library(purrr)
library(stringr)

options(timeout = 1200)

inec_spss <- paste0(
  "https://www.ecuadorencifras.gob.ec/documentos/datos/",
  "Poblacion_y_Demografia/nacimientos_defunciones/def_generales/spss/"
)
inec_web <- paste0(
  "https://www.ecuadorencifras.gob.ec/documentos/web-inec/",
  "Poblacion_y_Demografia/"
)

# Un archivo por año. Las URL de 2016 a 2020 cambian de carpeta en el sitio
# del INEC; las de 2011 a 2015 vienen de la página de bases 1990-2015.

edg_sources <- tibble(
  year = 2011:2020,
  url = c(
    paste0(inec_spss, "dbd_defunciones_generales_", 2011:2015, "_spss.zip"),
    paste0(inec_spss, "BASE_DE_DATOS_EDG_2016.zip"),
    paste0(inec_spss, "Base_datos_EDG_2017-2.zip"),
    paste0(
      inec_web,
      "Nacimientos_Defunciones/2018/BDD_spss_nac-def-2018.zip"
    ),
    paste0(
      inec_web,
      "Defunciones_Generales_2019/1.%20Base_de_datos_EDG_2019.zip"
    ),
    paste0(inec_web, "Defunciones_Generales_2020/BBD_EDG_2020_v1.zip")
  ),
  target_file = c(
    paste0("data/raw/EDG_", 2011:2016, ".sav"),
    "data/raw/BBD_EDG_2017_spss.sav",
    "data/raw/EDG_2018.sav",
    "data/raw/BDD_EDG_2019.sav",
    "data/raw/EDG_2020.sav"
  )
)

# 1. Download missing files ----

# Solo se descargan los años que aún no están en data/raw/, para no volver a
# pedir al INEC archivos ya guardados.

missing_sources <- edg_sources |>
  filter(!file.exists(target_file))

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

# Los ZIP de 2017 y 2018 traen otro ZIP adentro con la base de defunciones
# generales (EDG); el de 2018 también trae nacimientos (ENV) y defunciones
# fetales (EDF), que no se usan. Se toma el único .sav de defunciones
# generales y se copia con el nombre que espera el script de limpieza.
# zip::unzip() reemplaza a utils::unzip(), que falla con el nombre en latin1
# del archivo de 2011.

pwalk(
  missing_sources,
  \(year, url, target_file) {
    zip_file <- tempfile(fileext = ".zip")
    unzip_dir <- tempfile(pattern = paste0("edg_", year, "_"))

    download.file(url, zip_file, mode = "wb")
    zip::unzip(zip_file, exdir = unzip_dir)

    unzip_dir |>
      list.files(
        pattern = "EDG.*\\.zip$",
        recursive = TRUE,
        full.names = TRUE
      ) |>
      walk(\(inner_zip) zip::unzip(inner_zip, exdir = unzip_dir))

    sav_file <- unzip_dir |>
      list.files(pattern = "\\.sav$", recursive = TRUE, full.names = TRUE) |>
      keep(\(path) !str_detect(basename(path), "EDF|ENV"))

    file.copy(sav_file, target_file, overwrite = TRUE)
    file.remove(zip_file)
  }
)

message("Defunciones generales del INEC listas en data/raw/.")
