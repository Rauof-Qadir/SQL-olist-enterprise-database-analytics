
-- =====================================================
-- ADVANCED QUERY 36:
-- STATE OVERALL REPEAT SEGMENT OPPORTUNITY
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

segment_metrics AS (

    SELECT
        customer_state,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Low'
        ) AS avg_low_revenue,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS avg_medium_revenue,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'High'
        ) AS avg_high_revenue

    FROM repeat_customers

    GROUP BY customer_state
),

opportunity_metrics AS (

    SELECT
        *,

        CASE
            WHEN low_customers > 0
             AND medium_customers > 0
            THEN
                low_customers *
                (avg_medium_revenue - avg_low_revenue)
            ELSE 0
        END AS low_to_medium_opportunity,

        CASE
            WHEN medium_customers > 0
             AND high_customers > 0
            THEN
                medium_customers *
                (avg_high_revenue - avg_medium_revenue)
            ELSE 0
        END AS medium_to_high_opportunity

    FROM segment_metrics
)

SELECT
    customer_state,

    low_customers,
    medium_customers,
    high_customers,

    ROUND(
        low_to_medium_opportunity::numeric,
        2
    ) AS low_to_medium_opportunity,

    ROUND(
        medium_to_high_opportunity::numeric,
        2
    ) AS medium_to_high_opportunity,

    ROUND(
        (
            low_to_medium_opportunity +
            medium_to_high_opportunity
        )::numeric,
        2
    ) AS combined_segment_gap_proxy

FROM opportunity_metrics

ORDER BY
    combined_segment_gap_proxy DESC;
