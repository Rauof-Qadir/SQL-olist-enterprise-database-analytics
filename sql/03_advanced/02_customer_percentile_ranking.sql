
-- =====================================================
-- ADVANCED QUERY 02: CUSTOMER PERCENTILE RANKING
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        ROUND(
            SUM(oi.price),
            2
        ) AS total_revenue

    FROM public.customers c

    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id
),

customer_percentiles AS (

    SELECT
        customer_unique_id,
        total_orders,
        total_revenue,

        PERCENT_RANK() OVER (
            ORDER BY total_revenue
        ) AS revenue_percentile,

        CUME_DIST() OVER (
            ORDER BY total_revenue
        ) AS cumulative_distribution

    FROM customer_revenue
)

SELECT
    customer_unique_id,
    total_orders,
    total_revenue,

    ROUND(
        revenue_percentile::numeric * 100,
        2
    ) AS revenue_percentile_pct,

    ROUND(
        cumulative_distribution::numeric * 100,
        2
    ) AS cumulative_distribution_pct

FROM customer_percentiles

ORDER BY total_revenue DESC

LIMIT 50;
