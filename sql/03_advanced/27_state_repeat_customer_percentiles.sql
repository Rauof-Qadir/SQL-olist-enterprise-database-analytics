
-- =====================================================
-- ADVANCED QUERY 27: STATE REPEAT CUSTOMER PERCENTILES
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(oi.price) AS customer_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state,
        c.customer_unique_id
),

repeat_customers AS (

    SELECT
        customer_state,
        customer_unique_id,
        customer_revenue

    FROM customer_metrics

    WHERE total_orders > 1
),

percentile_analysis AS (

    SELECT
        customer_state,

        COUNT(*) AS repeat_customer_count,

        AVG(customer_revenue) AS avg_revenue,

        PERCENTILE_CONT(0.25)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS p25,

        PERCENTILE_CONT(0.50)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS p50,

        PERCENTILE_CONT(0.75)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS p75,

        PERCENTILE_CONT(0.90)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS p90

    FROM repeat_customers

    GROUP BY customer_state
)

SELECT
    customer_state,

    repeat_customer_count,

    ROUND(avg_revenue::numeric, 2)
        AS avg_revenue,

    ROUND(p25::numeric, 2)
        AS p25_revenue,

    ROUND(p50::numeric, 2)
        AS median_revenue,

    ROUND(p75::numeric, 2)
        AS p75_revenue,

    ROUND(p90::numeric, 2)
        AS p90_revenue

FROM percentile_analysis

ORDER BY
    p90 DESC;
