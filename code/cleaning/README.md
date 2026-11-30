# Cleaning

## Propósito

Descarga y limpieza de cada fuente. Un script por fuente y etapa.

## Contenido

- `00_download_inec_edg.R`: descarga del INEC las defunciones generales de 2011 a 2020 a `data/raw/`.
- `01_clean_registro_civil.R`: cuenta las muertes violentas por sexo y año del Registro Civil.
- `02_clean_mingob.R`: limpia los femicidios del Ministerio de Gobierno y arma las bases conjuntas con la Fiscalía, ALDEA y el Registro Civil.
- `03_clean_fiscalia_denuncias.R`: cuenta las denuncias de femicidio de la Fiscalía por año.

Los scripts de limpieza dejan objetos en memoria, no archivos; los llama `code/analysis/01_describe_femicidios.R`.

## Convención de nombres

`NN_download_<fuente>.R` y `NN_clean_<base>.R`.

## Dependencias

Lee `data/raw/`.
