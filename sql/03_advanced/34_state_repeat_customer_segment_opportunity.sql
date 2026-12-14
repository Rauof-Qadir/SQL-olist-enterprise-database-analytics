
-- =====================================================
-- ADVANCED QUERY 34:
-- STATE REPEAT CUSTOMER SEGMENT OPPORTUNITY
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

segment_metrics AS (

    SELECT
        customer_state,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Low'
        ) AS avg_low_revenue,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS avg_medium_revenue

    FROM repeat_customers

    GROUP BY customer_state
),

opportunity_analysis AS (

    SELECT
        *,

        avg_medium_revenue - avg_low_revenue
            AS average_revenue_gap

    FROM segment_metrics

    WHERE low_customers > 0
      AND medium_customers > 0
)

SELECT
    customer_state,

    low_customers,

    medium_customers,

    ROUND(
        avg_low_revenue::numeric,
        2
    ) AS avg_low_revenue,

    ROUND(
        avg_medium_revenue::numeric,
        2
    ) AS avg_medium_revenue,

    ROUND(
        average_revenue_gap::numeric,
        2
    ) AS average_revenue_gap,

    ROUND(
        (
            low_customers * average_revenue_gap
        )::numeric,
        2
    ) AS estimated_revenue_opportunity

FROM opportunity_analysis

ORDER BY
    estimated_revenue_opportunity DESC;
