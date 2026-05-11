-- ============================================================
-- 03 — Análisis de cohortes con window functions
-- ============================================================
-- Pregunta de negocio:
--   "Los clientes que conseguimos en cada mes, ¿siguen comprando
--   3, 6, 12 meses después? ¿Hay cohortes que se comportan mejor
--   que otras?"
--
-- Definición:
--   cohort_month = mes de la PRIMERA compra del cliente
--   period       = nº de meses transcurridos desde la cohorte
-- ============================================================

WITH first_purchase AS (
    -- Para cada cliente, mes de su primera orden completada
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date))::date AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
order_periods AS (
    -- Asignamos a cada orden el mes de cohorte y el período relativo
    SELECT
        o.customer_id,
        fp.cohort_month,
        DATE_TRUNC('month', o.order_date)::date AS order_month,
        -- Diferencia en meses entre cohorte y orden
        (EXTRACT(YEAR  FROM o.order_date) - EXTRACT(YEAR  FROM fp.cohort_month)) * 12
      + (EXTRACT(MONTH FROM o.order_date) - EXTRACT(MONTH FROM fp.cohort_month))
        AS period_number
    FROM orders o
    JOIN first_purchase fp ON fp.customer_id = o.customer_id
    WHERE o.status = 'completed'
),
cohort_size AS (
    -- Tamaño inicial de cada cohorte
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) AS cohort_customers
    FROM first_purchase
    GROUP BY cohort_month
),
cohort_activity AS (
    -- Clientes activos por (cohorte, período)
    SELECT
        cohort_month,
        period_number,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM order_periods
    GROUP BY cohort_month, period_number
)
SELECT
    ca.cohort_month,
    cs.cohort_customers                AS cohort_size,
    ca.period_number,
    ca.active_customers,
    ROUND(
        ca.active_customers * 100.0 / cs.cohort_customers,
        1
    )                                  AS retention_pct
FROM cohort_activity ca
JOIN cohort_size cs USING (cohort_month)
WHERE ca.period_number BETWEEN 0 AND 12  -- limitamos a 12 meses
ORDER BY ca.cohort_month, ca.period_number;


-- ------------------------------------------------------------
-- Bonus: matriz pivotada (cohorte × mes 0..6) lista para Excel
-- ------------------------------------------------------------
WITH first_purchase AS (
    SELECT customer_id, DATE_TRUNC('month', MIN(order_date))::date AS cohort_month
    FROM orders WHERE status = 'completed' GROUP BY customer_id
),
order_periods AS (
    SELECT
        o.customer_id,
        fp.cohort_month,
        (EXTRACT(YEAR  FROM o.order_date) - EXTRACT(YEAR  FROM fp.cohort_month)) * 12
      + (EXTRACT(MONTH FROM o.order_date) - EXTRACT(MONTH FROM fp.cohort_month))
        AS period_number
    FROM orders o JOIN first_purchase fp ON fp.customer_id = o.customer_id
    WHERE o.status = 'completed'
),
cohort_size AS (
    SELECT cohort_month, COUNT(DISTINCT customer_id) AS sz
    FROM first_purchase GROUP BY cohort_month
)
SELECT
    op.cohort_month,
    cs.sz                                                                    AS m0_size,
    ROUND(COUNT(DISTINCT CASE WHEN period_number = 1 THEN customer_id END) * 100.0 / cs.sz, 1) AS m1_pct,
    ROUND(COUNT(DISTINCT CASE WHEN period_number = 2 THEN customer_id END) * 100.0 / cs.sz, 1) AS m2_pct,
    ROUND(COUNT(DISTINCT CASE WHEN period_number = 3 THEN customer_id END) * 100.0 / cs.sz, 1) AS m3_pct,
    ROUND(COUNT(DISTINCT CASE WHEN period_number = 6 THEN customer_id END) * 100.0 / cs.sz, 1) AS m6_pct
FROM order_periods op
JOIN cohort_size cs USING (cohort_month)
GROUP BY op.cohort_month, cs.sz
ORDER BY op.cohort_month;
