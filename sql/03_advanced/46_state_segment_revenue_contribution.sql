
-- =====================================================
-- ADVANCED QUERY 46:
-- STATE SEGMENT REVENUE CONTRIBUTION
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
        customer_revenue,

        CASE
            WHEN customer_revenue >= 500
                THEN 'High'
            WHEN customer_revenue >= 150
                THEN 'Medium'
            ELSE 'Low'
        END AS spending_segment

    FROM customer_metrics

    WHERE total_orders > 1
),

segment_revenue AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        SUM(customer_revenue) AS total_repeat_revenue,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_revenue,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_revenue,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_revenue

    FROM repeat_customers

    GROUP BY customer_state
)

SELECT
    customer_state,

    total_repeat_customers,

    ROUND(total_repeat_revenue::numeric, 2)
        AS total_repeat_revenue,

    low_customers,

    ROUND(
        low_revenue::numeric,
        2
    ) AS low_revenue,

    ROUND(
        (
            low_revenue /
            NULLIF(total_repeat_revenue, 0) * 100
        )::numeric,
        2
    ) AS low_revenue_pct,

    medium_customers,

    ROUND(
        medium_revenue::numeric,
        2
    ) AS medium_revenue,

    ROUND(
        (
            medium_revenue /
            NULLIF(total_repeat_revenue, 0) * 100
        )::numeric,
        2
    ) AS medium_revenue_pct,

    high_customers,

    ROUND(
        high_revenue::numeric,
        2
    ) AS high_revenue,

    ROUND(
        (
            high_revenue /
            NULLIF(total_repeat_revenue, 0) * 100
        )::numeric,
        2
    ) AS high_revenue_pct

FROM segment_revenue

ORDER BY
    total_repeat_revenue DESC;
