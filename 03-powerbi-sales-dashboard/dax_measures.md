# Medidas DAX del Dashboard

12 medidas DAX agrupadas por área de negocio. Cópialas tal cual en Power BI Desktop (botón "Nueva medida" en cada tabla relevante).

---

## 1. Medidas básicas de revenue

### `Total Revenue`
```DAX
Total Revenue =
SUM ( fact_sales[revenue] )
```

### `Total Cost`
```DAX
Total Cost =
SUM ( fact_sales[cost_total] )
```

### `Gross Margin €`
```DAX
Gross Margin € =
[Total Revenue] - [Total Cost]
```

### `Gross Margin %`
```DAX
Gross Margin % =
DIVIDE ( [Gross Margin €], [Total Revenue], 0 )
```

---

## 2. Time intelligence

### `Revenue PY` (mismo periodo, año anterior)
```DAX
Revenue PY =
CALCULATE (
    [Total Revenue],
    SAMEPERIODLASTYEAR ( dim_date[date] )
)
```

### `Revenue YoY %`
```DAX
Revenue YoY % =
DIVIDE (
    [Total Revenue] - [Revenue PY],
    [Revenue PY],
    BLANK ()
)
```

### `Revenue MTD` (Month-to-Date)
```DAX
Revenue MTD =
TOTALMTD (
    [Total Revenue],
    dim_date[date]
)
```

---

## 3. Clientes

### `Active Customers`
Clientes únicos con al menos una compra en el período filtrado.
```DAX
Active Customers =
DISTINCTCOUNT ( fact_sales[customer_id] )
```

### `New Customers`
Clientes cuya primera compra cae dentro del período filtrado.
```DAX
New Customers =
VAR FirstPurchaseTable =
    ADDCOLUMNS (
        VALUES ( fact_sales[customer_id] ),
        "@FirstPurchase",
        CALCULATE (
            MIN ( fact_sales[date] ),
            ALLEXCEPT ( fact_sales, fact_sales[customer_id] )
        )
    )
RETURN
    COUNTROWS (
        FILTER (
            FirstPurchaseTable,
            [@FirstPurchase] >= MIN ( dim_date[date] )
                && [@FirstPurchase] <= MAX ( dim_date[date] )
        )
    )
```

### `Returning Customers`
```DAX
Returning Customers =
[Active Customers] - [New Customers]
```

---

## 4. Ticket medio y mix

### `AOV` (Average Order Value)
```DAX
AOV =
DIVIDE (
    [Total Revenue],
    DISTINCTCOUNT ( fact_sales[sale_id] ),
    0
)
```

### `Revenue Share by Category`
```DAX
Revenue Share by Category =
DIVIDE (
    [Total Revenue],
    CALCULATE (
        [Total Revenue],
        ALL ( dim_products[category] )
    )
)
```

---

## Notas de uso

- Todas las medidas viven en una tabla técnica llamada `_Measures` para mantener el panel "Campos" ordenado.
- `Revenue YoY %` debe formatearse como porcentaje con 1 decimal.
- `Revenue Share by Category` solo tiene sentido visualizada con `dim_products[category]` en el eje.
- Si añades una segmentación por país, todas estas medidas reaccionan automáticamente — no hace falta duplicarlas.
