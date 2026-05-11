-- ============================================================
-- 01 — KPIs básicos del e-commerce
-- ============================================================
-- Pregunta de negocio:
--   "¿Cómo va nuestro negocio? Dame los números esenciales."
--
-- Calculamos:
--   1. Revenue total y por mes
--   2. Average Order Value (AOV)
--   3. Top 10 productos por revenue
--   4. Mix de revenue por categoría
--   5. Crecimiento Month-over-Month (MoM)
-- ============================================================


-- ------------------------------------------------------------
-- 1. Revenue total y AOV global (solo órdenes completadas)
-- ------------------------------------------------------------
SELECT
    COUNT(*)                              AS total_orders,
    ROUND(SUM(total_amount)::numeric, 2)  AS total_revenue_eur,
    ROUND(AVG(total_amount)::numeric, 2)  AS avg_order_value_eur
FROM orders
WHERE status = 'completed';


-- ------------------------------------------------------------
-- 2. Revenue mensual + crecimiento MoM con LAG()
-- ------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date)::date  AS month,
        SUM(total_amount)                      AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    ROUND(revenue::numeric, 2)                                   AS revenue_eur,
    ROUND(LAG(revenue) OVER (ORDER BY month)::numeric, 2)        AS prev_month_revenue,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY month))
         / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100)::numeric,
        1
    )                                                            AS mom_growth_pct
FROM monthly
ORDER BY month;


-- ------------------------------------------------------------
-- 3. Top 10 productos por revenue (agregando descuentos)
-- ------------------------------------------------------------
SELECT
    p.product_id,
    p.name,
    p.category,
    SUM(oi.quantity)                                                AS units_sold,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount))::numeric,
        2
    )                                                               AS revenue_eur
FROM order_items oi
JOIN orders   o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY p.product_id, p.name, p.category
ORDER BY revenue_eur DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 4. Mix de revenue por categoría (% sobre total)
-- ------------------------------------------------------------
WITH cat_revenue AS (
    SELECT
        p.category,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY p.category
)
SELECT
    category,
    ROUND(revenue::numeric, 2)                                       AS revenue_eur,
    ROUND((revenue * 100.0 / SUM(revenue) OVER ())::numeric, 1)      AS pct_total
FROM cat_revenue
ORDER BY revenue DESC;


-- ------------------------------------------------------------
-- 5. Performance por país y segmento
-- ------------------------------------------------------------
SELECT
    c.country,
    c.segment,
    COUNT(DISTINCT o.order_id)                                       AS orders,
    COUNT(DISTINCT c.customer_id)                                    AS active_customers,
    ROUND(SUM(o.total_amount)::numeric, 2)                           AS revenue_eur,
    ROUND(AVG(o.total_amount)::numeric, 2)                           AS aov_eur
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'completed'
GROUP BY c.country, c.segment
ORDER BY revenue_eur DESC;
