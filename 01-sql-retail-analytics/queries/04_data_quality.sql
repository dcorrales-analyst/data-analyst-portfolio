-- ============================================================
-- 04 — Validaciones de calidad del dato
-- ============================================================
-- Pregunta de negocio:
--   "Antes de tomar decisiones con estos datos, ¿son fiables?
--   ¿Hay duplicados, registros huérfanos, inconsistencias?"
--
-- Estas validaciones son las primeras que ejecuto en cualquier
-- análisis nuevo. Si fallan, el análisis posterior carece de
-- valor.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Emails duplicados (case-insensitive) en customers
-- ------------------------------------------------------------
SELECT
    LOWER(email) AS email_normalized,
    COUNT(*)     AS n_records,
    STRING_AGG(customer_id::text, ', ') AS customer_ids,
    STRING_AGG(full_name, ' | ')        AS names
FROM customers
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;


-- ------------------------------------------------------------
-- 2. Órdenes huérfanas (customer_id que no existe)
-- ------------------------------------------------------------
SELECT o.order_id, o.customer_id, o.order_date, o.total_amount
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;


-- ------------------------------------------------------------
-- 3. Inconsistencia: total_amount no cuadra con suma de items
--    (descuentos incluidos). Tolerancia: 1 céntimo.
-- ------------------------------------------------------------
WITH items_total AS (
    SELECT
        order_id,
        SUM(quantity * unit_price * (1 - discount)) AS calculated_total
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    ROUND(o.total_amount::numeric, 2)         AS recorded_total,
    ROUND(it.calculated_total::numeric, 2)    AS calculated_total,
    ROUND((o.total_amount - it.calculated_total)::numeric, 2) AS gap_eur
FROM orders o
JOIN items_total it ON it.order_id = o.order_id
WHERE ABS(o.total_amount - it.calculated_total) > 0.01
ORDER BY ABS(o.total_amount - it.calculated_total) DESC;


-- ------------------------------------------------------------
-- 4. Productos con margen negativo (precio < coste)
-- ------------------------------------------------------------
SELECT
    product_id,
    name,
    category,
    cost,
    price,
    (price - cost) AS margin_eur
FROM products
WHERE price < cost;


-- ------------------------------------------------------------
-- 5. Outliers en quantity (posible error de entrada de datos)
--    Definimos outlier como > p99
-- ------------------------------------------------------------
WITH q99 AS (
    SELECT PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY quantity) AS p99
    FROM order_items
)
SELECT
    oi.order_item_id,
    oi.order_id,
    oi.product_id,
    p.name,
    oi.quantity,
    q99.p99
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
CROSS JOIN q99
WHERE oi.quantity > q99.p99
ORDER BY oi.quantity DESC;


-- ------------------------------------------------------------
-- 6. Resumen ejecutivo de calidad: 1 fila con todas las métricas
-- ------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM customers)                                       AS total_customers,
    (SELECT COUNT(*) FROM orders)                                          AS total_orders,
    (SELECT COUNT(*) FROM order_items)                                     AS total_items,
    -- duplicados de email
    (SELECT COUNT(*) FROM (
        SELECT LOWER(email) FROM customers
        GROUP BY LOWER(email) HAVING COUNT(*) > 1) sub)                    AS duplicate_emails,
    -- órdenes huérfanas
    (SELECT COUNT(*) FROM orders o
        LEFT JOIN customers c ON c.customer_id = o.customer_id
        WHERE c.customer_id IS NULL)                                       AS orphan_orders,
    -- gaps de total
    (SELECT COUNT(*) FROM (
        SELECT o.order_id
        FROM orders o
        JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount)) calc
              FROM order_items GROUP BY order_id) it
        ON it.order_id = o.order_id
        WHERE ABS(o.total_amount - it.calc) > 0.01) sub)                   AS total_gaps,
    -- margen negativo
    (SELECT COUNT(*) FROM products WHERE price < cost)                     AS negative_margin_products;
