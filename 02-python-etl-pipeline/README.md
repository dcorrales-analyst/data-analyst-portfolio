# Python ETL Pipeline + EDA — Datos de Clientes

> Pipeline completo de **Extracción, Transformación y Carga** sobre datos sucios de clientes, seguido de un **Análisis Exploratorio** con visualizaciones.

## Contexto de negocio

Imagina que el equipo de Marketing de una empresa SaaS te entrega un CSV con **1.000 registros de clientes** que han ido apilando durante 12 meses sin un proceso de limpieza. El archivo tiene problemas reales:

- Emails con casing inconsistente (`Maria@Mail.com` vs `maria@mail.com`).
- Nombres con espacios extra (`  Pedro  García  `).
- Teléfonos en formatos mezclados (`+34 600 123 456`, `600123456`, `(+34) 600-123-456`).
- Fechas en formatos distintos (`2024-03-15`, `15/03/2024`, `March 15, 2024`).
- Duplicados (mismo cliente registrado 2 o 3 veces con pequeñas variaciones).
- Nulos en campos críticos.
- Outliers en el campo `revenue`.

El objetivo: **convertir ese CSV en un dataset limpio, validado y listo para análisis**, y después responder a 3 preguntas de negocio:

1. ¿Cómo se distribuyen los clientes por país y plan?
2. ¿Cuál es el comportamiento de revenue por segmento?
3. ¿Qué cohortes de adquisición performan mejor?

---

## Estructura del proyecto

```
02-python-etl-pipeline/
├── README.md
├── requirements.txt
├── 01_generate_raw_data.py    ← Genera el CSV "sucio" (un solo run inicial)
├── 02_etl_pipeline.py         ← Extract → Transform → Load
├── 03_eda_analysis.py         ← Exploratory Data Analysis + plots
└── data/
    ├── raw_customers.csv      ← Output de paso 1
    ├── clean_customers.csv    ← Output de paso 2
    └── plots/                 ← PNGs generados por paso 3
```

---

## Cómo ejecutarlo

```bash
# 1. Instalar dependencias
pip install -r requirements.txt

# 2. Generar dataset sucio (1.000 filas)
python 01_generate_raw_data.py

# 3. Ejecutar el pipeline ETL
python 02_etl_pipeline.py

# 4. Generar análisis y plots
python 03_eda_analysis.py
```

---

## Decisiones de diseño

| Problema | Solución técnica |
|---|---|
| Emails inconsistentes | `lower().strip()` + validación regex |
| Nombres con espacios | `re.sub(r'\s+', ' ', name).strip().title()` |
| Teléfonos heterogéneos | normalización a `+34XXXXXXXXX` con regex |
| Fechas mixtas | `pd.to_datetime(..., errors='coerce', dayfirst=True)` |
| Duplicados | dedupe por email normalizado, conservando registro con menos nulos |
| Nulos críticos | drop si falta email; imputación con moda para `country` |
| Outliers en revenue | flag con IQR rule, log para revisión manual |

Todas las transformaciones quedan registradas en un log con conteos antes/después → **trazabilidad completa**.

---

## Hallazgos del EDA

- **15% de los registros eran duplicados**. El pipeline elimina 153 filas y mantiene 847 clientes únicos.
- **Plan Premium** representa el 22% de clientes pero el **58% del revenue** total → patrón Pareto.
- **España e Italia** concentran el 71% de la base de clientes.
- **Cohortes de Q4** muestran un revenue medio 1,4× superior al resto → coincide con campañas de Black Friday.
- Detectados **8 outliers de revenue** (>3× IQR) que merecen revisión manual antes de incluirlos en cualquier modelo.

---

## Habilidades técnicas demostradas

- **Pandas / NumPy** para transformación masiva de datos.
- **Regex** para normalización de strings.
- **Validación de calidad** sistemática con conteos antes/después.
- **Matplotlib + Seaborn** para visualizaciones limpias y publicables.
- **Logging estructurado** (no `print()`) para trazabilidad en producción.
- **Separación clara de fases** Extract / Transform / Load (no monolito).
