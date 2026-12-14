
-- =====================================================
-- ADVANCED QUERY 41:
-- STATE CUSTOMER SEGMENT DISTRIBUTION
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

state_segment_counts AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers

    FROM repeat_customers

    GROUP BY customer_state
)

SELECT
    customer_state,

    total_repeat_customers,

    low_customers,

    ROUND(
        low_customers::numeric /
        NULLIF(total_repeat_customers, 0) * 100,
        2
    ) AS low_customer_pct,

    medium_customers,

    ROUND(
        medium_customers::numeric /
        NULLIF(total_repeat_customers, 0) * 100,
        2
    ) AS medium_customer_pct,

    high_customers,

    ROUND(
        high_customers::numeric /
        NULLIF(total_repeat_customers, 0) * 100,
        2
    ) AS high_customer_pct

FROM state_segment_counts

ORDER BY
    total_repeat_customers DESC;
