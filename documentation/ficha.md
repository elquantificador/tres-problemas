# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** Tres problemas para el análisis cuantitativo de los femicidios en Ecuador
- **Autoría:** Alejandra Marchán Cascante y Daniel Sánchez Pazmiño
- **Fecha de publicación:** 2023-03-07
- **Artículo publicado:** https://elquantificador.org/post/valores/2023-03-07-tres-problemas-para-el-analisis-cuantitativo-de-los-femicidios-en-ecuador/
- **Categoría:** Valores y comportamiento
- **Edición:** Febrero - Agosto 2023

## Estado

Publicado el 2023-03-07. El sitio enlaza a este análisis como un reporte
investigativo preliminar. El texto publicado está en `article/index.md` y el
PDF en `pdf/articulos/2023-03-07-femicidios.pdf`. El repositorio se adaptó a la
plantilla en noviembre de 2026: `Rscript MASTER.R` corre de punta a punta,
descarga del INEC las defunciones generales de 2011 a 2020 que faltaban y
reproduce las cifras de las cuatro figuras del artículo.

Diferencia conocida con las figuras publicadas: el pie de la figura 4
(`graf4-comparacion.png`) que genera el código tiene una redacción más larga
que el publicado; las barras y los valores son los mismos. Las figuras de
`outputs/graphs/` no se copian a `article/images/`.

## Pregunta y alcance

El artículo pregunta cómo se reconocen los femicidios en Ecuador y cómo eso
afecta la confiabilidad de las estadísticas oficiales. Compara cuatro fuentes
(Fiscalía General del Estado, Ministerio de Gobierno, defunciones generales del
INEC y la Fundación ALDEA) para el periodo posterior a la tipificación del
delito en el COIP en agosto de 2014 hasta 2022, con cobertura nacional. La
unidad de análisis es el conteo anual de muertes violentas de mujeres y de
femicidios según cada fuente, más las denuncias registradas en la Fiscalía.
Las muertes violentas del Registro Civil son los registros clasificados como
homicidio en la variable de mortalidad violenta de cada año.

## Requisitos

- R 4.5.2 (versión con la que se verificó la corrida).
- Paquetes de R: DataCombine (0.2.21), dplyr, haven (2.5.5), labelled
  (2.16.1), patchwork (1.3.2), purrr, readxl (1.5.0), stringr, survey (4.5),
  tidyverse (2.0.0), zip (2.3.3).
- DataCombine ya no está en CRAN. Instálalo desde su archivo:
  `install.packages("https://cran.r-project.org/src/contrib/Archive/DataCombine/DataCombine_0.2.21.tar.gz", repos = NULL, type = "source")`.
- Conexión a internet para la descarga del INEC (unos 30 MB comprimidos).

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Defunciones generales, mortalidad violenta por sexo (Registro Civil) | INEC | 2011 a 2021 | 2011 a 2020: descarga automática desde ecuadorencifras.gob.ec. 2021: versionado en el repositorio | `code/cleaning/00_download_inec_edg.R`, `code/cleaning/01_clean_registro_civil.R` |
| Homicidios intencionales, filtrados a femicidio | Ministerio de Gobierno | Registros de 2010 a 2022 en el archivo | Manual; versionado. El repositorio no documenta el enlace del archivo. El artículo cita su informe preliminar 2019 | `code/cleaning/02_clean_mingob.R` |
| Muertes de mujeres en contexto delictivo (femicidios y otras muertes) | Fiscalía General del Estado, reporte de la Comisión Especial de Estadística | 2014 a 2022 | Manual; copiado a mano desde https://www.fiscalia.gob.ec/analitica-muertes-de-mujeres-en-contexto-delictivo/. Versionado | `code/analysis/01_describe_femicidios.R`, `code/cleaning/02_clean_mingob.R` |
| Noticias del delito (denuncias) de homicidio, sicariato, violación, asesinato y femicidio | Fiscalía General del Estado, SIAF Analítica FGE | 2014-08-10 a 2022-09-30 | Manual; solicitud al correo de estadística de la Fiscalía, según el artículo. Versionado | `code/cleaning/03_clean_fiscalia_denuncias.R` |
| Femicidios (Alianza Feminista para el mapeo de femi(ni)cidios) | Fundación ALDEA | 2014 a 2022 | Manual; copiado a mano desde https://www.fundacionaldea.org/mapas. Versionado | `code/cleaning/02_clean_mingob.R`, `code/analysis/01_describe_femicidios.R` |

Las fuentes manuales no se pueden volver a descargar con código, así que sus
archivos siguen versionados en `data/raw/` (el `.gitignore` los exceptúa):
`homicidios_intencionales_mingob.xls`, `muertes_fem_fiscalia.csv`,
`fiscalia_denuncias.xlsx` y `femicidios_aldea.xlsx`. `EDG_2021.sav` también
sigue versionado porque ya venía en el repositorio. La ALDEA no autorizó el
acceso a su base completa, según el artículo; el repositorio solo contiene la
serie anual.

`00_download_inec_edg.R` guarda las bases del INEC con los nombres que lee el
script de limpieza (`EDG_2011.sav` a `EDG_2020.sav`, con
`BBD_EDG_2017_spss.sav` y `BDD_EDG_2019.sav`) y solo descarga los años que
faltan. Para 2020 usa el archivo que el INEC publica como `EDG_2020_v1.sav`;
no se sabe qué versión usaron los autores, pero las cifras de las figuras
coinciden. Las URL de 2016 a 2018 no están enlazadas en la página actual de
defunciones del INEC; vienen de las páginas anuales de nacimientos y
defunciones y de copias archivadas del sitio.

## Salidas

- `outputs/graphs/graf1-femicidios-vs-otros.png`: femicidios frente a otras
  muertes violentas de mujeres en el reporte de la Fiscalía (figura 1 del
  artículo).
- `outputs/graphs/graf2-fge-comparacion.png`: denuncias de femicidio en la
  Fiscalía y su variación anual (figura 2).
- `outputs/graphs/graf3-inec-genero-comp.png`: muertes violentas de mujeres
  como porcentaje del total, según el INEC (figura 3).
- `outputs/graphs/graf4-comparacion.png`: comparación entre ALDEA, la Fiscalía
  y el Registro Civil (figura 4).
- `outputs/graphs/graf2-femicidios-fiscalia.png` y
  `outputs/graphs/graf3-femicidios-registro-civil.png`: figuras auxiliares
  que el artículo no usa.
- `outputs/tables/session_info.txt`: registro de la corrida.
- `documentation/archive/images/`: `graf3-comparacion.png`,
  `graf4-femicidios-aldea.png` y `graf5-femicidios-compar.png`, que estaban en
  el repositorio pero ningún script genera.

## Organización del código

`MASTER.R` corre `code/cleaning/00_download_inec_edg.R` y luego
`code/analysis/01_describe_femicidios.R`. Este último llama con `source()`, en
el orden original, a `01_clean_registro_civil.R`, `02_clean_mingob.R` (que
vuelve a llamar al primero) y `03_clean_fiscalia_denuncias.R`, por lo que esos
tres no se repiten en `MASTER.R`.

Cambios hechos a los scripts de los autores al adaptar el repositorio: rutas a
`data/raw/`, `outputs/graphs/` y `code/cleaning/`; `library()` en lugar de las
instalaciones automáticas; y `print()` en los tres gráficos que se guardan con
`png()`, porque al correr con `source()` el objeto no se dibuja y el PNG salía
en blanco. Los cálculos no cambiaron. `code/fiscalia_denuncias.R`, una copia
anterior de `03_clean_fiscalia_denuncias.R` que nada invocaba, está en
`documentation/archive/`. El `.Rmd` del reporte y sus versiones `.docx` y
`.html` están en `documentation/archive/report/`.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información.

### Tres problemas para el análisis cuantitativo de los femicidios en Ecuador

Repositorio de GitHub donde se incluyen los códigos para la replicación del artículo de El Quantificador: Tres problemas para el análisis cuantitativo de los femicidios en Ecuador.
