# Modelo de Datos — Star Schema

El dashboard se apoya en un **star schema clásico**: 1 tabla de hechos (`fact_sales`) y 3 dimensiones (`dim_customers`, `dim_products`, `dim_date`).

```
                      ┌──────────────────┐
                      │   dim_customers  │
                      │──────────────────│
                      │ customer_id  PK  │
                      │ email            │
                      │ full_name        │
                      │ city             │
                      │ country          │
                      │ segment          │
                      │ signup_date      │
                      │ rfm_segment      │
                      └──────────┬───────┘
                                 │
                                 │ 1
                                 │
            ┌────────────────────┼────────────────────┐
            │                    │                    │
            │ *                  │ *                  │ *
            │                    │                    │
   ┌────────┴─────────┐  ┌───────┴────────┐  ┌────────┴─────────┐
   │  dim_products    │  │   fact_sales   │  │    dim_date      │
   │──────────────────│  │────────────────│  │──────────────────│
   │ product_id  PK   │◄─│ product_id  FK │  │ date         PK  │
   │ product_name     │* │ customer_id FK │─►│ year             │
   │ category         │  │ date        FK │  │ quarter          │
   │ brand            │  │ quantity       │  │ month            │
   │ cost             │  │ unit_price     │  │ month_name       │
   │ price            │  │ discount       │  │ day              │
   │ margin           │  │ revenue        │  │ day_name         │
   │                  │  │ cost_total     │  │ is_weekend       │
   └──────────────────┘  └────────────────┘  └──────────────────┘
```

## Tablas

### `fact_sales` (tabla de hechos)
Una fila por línea de pedido (granularidad: order_item).

| Columna | Tipo | Descripción |
|---|---|---|
| sale_id | INT (PK) | Identificador único de línea |
| customer_id | INT (FK) | → dim_customers |
| product_id | INT (FK) | → dim_products |
| date | DATE (FK) | → dim_date |
| quantity | INT | Unidades vendidas |
| unit_price | DECIMAL(8,2) | Precio unitario antes de descuento |
| discount | DECIMAL(4,2) | % de descuento (0,00 – 1,00) |
| revenue | DECIMAL(10,2) | `quantity × unit_price × (1 - discount)` |
| cost_total | DECIMAL(10,2) | `quantity × product.cost` |

### `dim_customers`
| Columna | Tipo | Descripción |
|---|---|---|
| customer_id | INT (PK) | |
| email | VARCHAR | Normalizado, lowercase |
| full_name | VARCHAR | |
| city | VARCHAR | |
| country | CHAR(2) | ES, IT |
| segment | VARCHAR | B2C / B2B |
| signup_date | DATE | Fecha de primer registro |
| rfm_segment | VARCHAR | Champions, Loyal, At Risk, etc. (calculado offline) |

### `dim_products`
| Columna | Tipo | Descripción |
|---|---|---|
| product_id | INT (PK) | |
| product_name | VARCHAR | |
| category | VARCHAR | Camisetas, Vestidos, Abrigos, etc. |
| brand | VARCHAR | |
| cost | DECIMAL(8,2) | Coste unitario |
| price | DECIMAL(8,2) | Precio unitario |
| margin | DECIMAL(8,2) | `price - cost` (columna calculada) |

### `dim_date`
Tabla generada con `CALENDAR()` cubriendo 2024-2026.

| Columna | Tipo | Descripción |
|---|---|---|
| date | DATE (PK) | |
| year | INT | |
| quarter | INT | 1-4 |
| month | INT | 1-12 |
| month_name | VARCHAR | "Enero", "Febrero"... |
| day | INT | 1-31 |
| day_name | VARCHAR | "Lunes", "Martes"... |
| is_weekend | BOOLEAN | |

## Relaciones (en Power BI)

| Origen | Destino | Cardinalidad | Filtro |
|---|---|---|---|
| `fact_sales[customer_id]` | `dim_customers[customer_id]` | * : 1 | Sentido único |
| `fact_sales[product_id]` | `dim_products[product_id]` | * : 1 | Sentido único |
| `fact_sales[date]` | `dim_date[date]` | * : 1 | Sentido único |

Las dimensiones nunca se relacionan entre sí — eso es lo que hace que sea un **star** y no un **snowflake**. Esta decisión optimiza el rendimiento de queries DAX.
