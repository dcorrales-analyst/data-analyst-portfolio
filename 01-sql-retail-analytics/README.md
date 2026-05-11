# SQL Retail Analytics — TiendaModa

> Análisis end-to-end de un e-commerce ficticio con SQL avanzado: KPIs, segmentación de clientes, cohortes y validaciones de calidad del dato.

## Contexto de negocio

**TiendaModa** es un e-commerce ficticio de ropa con presencia en España e Italia. La dirección necesita responder a 4 preguntas estratégicas:

1. **¿Cómo evolucionan nuestros KPIs?** (revenue, ticket medio, mix de categorías).
2. **¿Quiénes son nuestros mejores clientes y cómo segmentarlos?** (modelo RFM).
3. **¿Cómo se comportan las cohortes de adquisición a lo largo del tiempo?** (retención).
4. **¿Es fiable el dato sobre el que tomamos decisiones?** (calidad y consistencia).

Este proyecto responde a esas 4 preguntas con SQL.

---

## Modelo de datos

```
customers         products
─────────         ────────
customer_id PK    product_id PK
email             name
full_name         category
city              brand
country           cost
signup_date       price
segment

         ↓                  ↓
        orders ─────── order_items
        ──────         ───────────
        order_id PK    order_item_id PK
        customer_id FK order_id FK
        order_date     product_id FK
        status         quantity
        total_amount   unit_price
                       discount
```

4 tablas, modelo normalizado clásico (3NF).

---

## Estructura del proyecto

```
01-sql-retail-analytics/
├── README.md                    ← este archivo
├── schema.sql                   ← CREATE TABLE de las 4 tablas
├── seed_data.sql                ← INSERT de datos sintéticos (~500 registros)
└── queries/
    ├── 01_kpis_basicos.sql      ← Revenue, AOV, mix categorías, top productos
    ├── 02_segmentacion_rfm.sql  ← Segmentación RFM con CTEs
    ├── 03_cohort_retention.sql  ← Cohortes mensuales con window functions
    └── 04_data_quality.sql      ← Duplicados, huérfanos, nulos, anomalías
```

---

## Cómo ejecutarlo

Probado en **PostgreSQL 14+** (también compatible con MySQL 8 con cambios menores).

```bash
# 1. Crear base de datos
createdb tiendamoda

# 2. Cargar schema y datos
psql tiendamoda < schema.sql
psql tiendamoda < seed_data.sql

# 3. Ejecutar queries
psql tiendamoda < queries/01_kpis_basicos.sql
```

---

## Hallazgos clave

(Resultados sobre los datos sintéticos del proyecto)

- **Revenue mensual** crece un 18% MoM en los últimos 6 meses.
- **Top 20% de clientes (segmento Champions del RFM)** genera el 62% del revenue total — patrón típico de Pareto.
- **Cohorte de febrero 2025** muestra la mejor retención a M3 (34%), correlacionada con una campaña de adquisición específica.
- **Calidad del dato:** detectados 3 emails duplicados con distinto casing y 7 órdenes con `total_amount` que no cuadra con la suma de items (gap de €847 a corregir).

---

## Habilidades técnicas demostradas

- **SQL avanzado:** CTEs, window functions (`LAG`, `NTILE`, `ROW_NUMBER`), `CASE WHEN` complejos, `DATE_TRUNC`.
- **Modelado relacional:** 3NF, claves foráneas, integridad referencial.
- **Pensamiento de negocio:** cada query nace de una pregunta de negocio, no al revés.
- **Calidad del dato:** validaciones sistemáticas como paso previo a cualquier análisis.
