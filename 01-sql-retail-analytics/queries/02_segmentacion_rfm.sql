-- ============================================================
-- 02 — Segmentación RFM de clientes
-- ============================================================
-- Pregunta de negocio:
--   "¿Quiénes son nuestros mejores clientes y a quién deberíamos
--   reactivar antes de que se vayan?"
--
-- Modelo RFM clásico:
--   R (Recency)   = días desde la última compra (menos = mejor)
--   F (Frequency) = nº de órdenes completadas
--   M (Monetary)  = revenue total generado
--
-- Cada dimensión se puntúa de 1 a 4 con NTILE() y se combina
-- en un segmento accionable.
-- ============================================================

WITH customer_stats AS (
    -- Calculamos R, F, M base por cliente
    SELECT
        c.customer_id,
        c.full_name,
        c.country,
        c.segment,
        MAX(o.order_date)                          AS last_order_date,
        CURRENT_DATE - MAX(o.order_date)           AS recency_days,
        COUNT(o.order_id)                          AS frequency,
        SUM(o.total_amount)                        AS monetary
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
    GROUP BY c.customer_id, c.full_name, c.country, c.segment
),
rfm_scored AS (
    -- Convertimos cada métrica en cuartil (1 = peor, 4 = mejor)
    -- Para Recency invertimos (menos días = mejor score)
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days DESC)  AS r_score,
        NTILE(4) OVER (ORDER BY frequency)          AS f_score,
        NTILE(4) OVER (ORDER BY monetary)           AS m_score
    FROM customer_stats
)
SELECT
    customer_id,
    full_name,
    country,
    segment,
    last_order_date,
    recency_days,
    frequency,
    ROUND(monetary::numeric, 2)         AS monetary_eur,
    r_score,
    f_score,
    m_score,
    -- Segmentación cualitativa basada en combinaciones RFM
    CASE
        WHEN r_score = 4 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3                 THEN 'Loyal'
        WHEN r_score = 4 AND f_score <= 2                  THEN 'New / Promising'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk (high value)'
        WHEN r_score <= 2 AND f_score <= 2                 THEN 'Hibernating'
        WHEN r_score = 1 AND m_score = 4                   THEN 'Cannot Lose'
        ELSE 'Needs Attention'
    END                                  AS rfm_segment
FROM rfm_scored
ORDER BY monetary DESC;


-- ------------------------------------------------------------
-- Resumen agregado por segmento (lo más útil para el negocio)
-- ------------------------------------------------------------
WITH customer_stats AS (
    SELECT
        c.customer_id,
        MAX(o.order_date)                AS last_order_date,
        CURRENT_DATE - MAX(o.order_date) AS recency_days,
        COUNT(o.order_id)                AS frequency,
        SUM(o.total_amount)              AS monetary
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
    GROUP BY c.customer_id
),
rfm_scored AS (
    SELECT *,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency)         AS f_score,
        NTILE(4) OVER (ORDER BY monetary)          AS m_score
    FROM customer_stats
),
segmented AS (
    SELECT *,
        CASE
            WHEN r_score = 4 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3                 THEN 'Loyal'
            WHEN r_score = 4 AND f_score <= 2                  THEN 'New / Promising'
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk (high value)'
            WHEN r_score <= 2 AND f_score <= 2                 THEN 'Hibernating'
            WHEN r_score = 1 AND m_score = 4                   THEN 'Cannot Lose'
            ELSE 'Needs Attention'
        END AS rfm_segment
    FROM rfm_scored
)
SELECT
    rfm_segment,
    COUNT(*)                                                            AS customers,
    ROUND(AVG(recency_days)::numeric, 0)                                AS avg_recency_days,
    ROUND(AVG(frequency)::numeric, 1)                                   AS avg_frequency,
    ROUND(SUM(monetary)::numeric, 2)                                    AS total_monetary_eur,
    ROUND((SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER ())::numeric, 1) AS pct_of_revenue
FROM segmented
GROUP BY rfm_segment
ORDER BY total_monetary_eur DESC;
