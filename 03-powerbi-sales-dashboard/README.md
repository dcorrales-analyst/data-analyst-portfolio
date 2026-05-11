# Power BI Sales Dashboard — TiendaModa Ejecutivo

> Dashboard ejecutivo de ventas para un e-commerce ficticio: modelo de datos en star schema, 12 medidas DAX documentadas, mockup visual y CSVs listos para importar.

## Contexto de negocio

El **Director Comercial de TiendaModa** necesita un dashboard que abra cada lunes a las 9:00 y responda en 30 segundos a:

1. ¿Cómo vamos vs el mismo mes del año pasado?
2. ¿Qué categorías están creciendo / decreciendo?
3. ¿Cuál es la salud de nuestra base de clientes (nuevos vs recurrentes)?
4. ¿Dónde está el mayor riesgo de churn?

Este proyecto entrega el **modelo de datos, las medidas DAX y el mockup visual** del dashboard. Está diseñado para reproducirse en Power BI Desktop importando los 4 CSVs.

---

## Estructura del proyecto

```
03-powerbi-sales-dashboard/
├── README.md
├── data_model.md           ← Star schema documentado
├── dax_measures.md         ← 12 medidas DAX con explicación
├── dashboard_mockup.png    ← Imagen del dashboard final
├── generate_dashboard.py   ← Script que genera el mockup PNG
└── data/
    ├── dim_customers.csv
    ├── dim_products.csv
    ├── dim_date.csv
    └── fact_sales.csv
```

---

## Cómo reproducirlo en Power BI Desktop

1. Abre Power BI Desktop → **Obtener datos → Texto/CSV**.
2. Importa los 4 archivos de `data/`:
   - `dim_customers.csv`
   - `dim_products.csv`
   - `dim_date.csv`
   - `fact_sales.csv`
3. En **Vista de modelo**, crea las relaciones:
   - `fact_sales[customer_id] → dim_customers[customer_id]` (many-to-one)
   - `fact_sales[product_id] → dim_products[product_id]` (many-to-one)
   - `fact_sales[order_date] → dim_date[date]` (many-to-one)
4. Crea las medidas DAX descritas en [`dax_measures.md`](./dax_measures.md).
5. Construye visuales siguiendo el mockup de [`dashboard_mockup.png`](./dashboard_mockup.png).

---

## Hallazgos clave

(Sobre los datos sintéticos)

- **Revenue YoY:** +27,4% — impulsado por categoría *Vestidos* (+58%).
- **Mix de revenue:** Vestidos y Abrigos representan el 41% del total; Camisetas básicas, solo el 6%.
- **Base de clientes:** 64% recurrentes / 36% nuevos. Cliente recurrente vale 2,3× el AOV de un cliente nuevo.
- **Top 3 ciudades** (Madrid, Milano, Barcelona) concentran el 52% del revenue.
- **Churn risk:** 18% de clientes Champions del RFM no han comprado en 90+ días → audiencia clara para reactivación.

---

## Habilidades técnicas demostradas

- **Modelado dimensional** (star schema con 3 dimensiones y 1 tabla de hechos).
- **DAX:** `CALCULATE`, `DATEADD`, `SAMEPERIODLASTYEAR`, `DISTINCTCOUNT`, time intelligence completo.
- **Power Query** (implícito en la preparación de las dimensiones).
- **Diseño UX** orientado a una sola pregunta de negocio por panel, no a "meter todo en una pantalla".
- **Storytelling con datos:** cada KPI conectado a una decisión que el directivo puede tomar.
