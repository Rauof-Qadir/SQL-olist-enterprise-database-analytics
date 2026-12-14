
-- =====================================================
-- ADVANCED QUERY 26: STATE REPEAT SPENDING DISTRIBUTION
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

customer_segments AS (

    SELECT
        customer_state,

        CASE
            WHEN total_orders = 1
                THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS customer_segment,

        customer_revenue

    FROM customer_metrics
),

distribution_metrics AS (

    SELECT
        customer_state,

        customer_segment,

        COUNT(*) AS customer_count,

        AVG(customer_revenue) AS avg_revenue,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS median_revenue

    FROM customer_segments

    GROUP BY
        customer_state,
        customer_segment
)

SELECT
    customer_state,

    customer_segment,

    customer_count,

    ROUND(
        avg_revenue::numeric,
        2
    ) AS avg_customer_revenue,

    ROUND(
        median_revenue::numeric,
        2
    ) AS median_customer_revenue,

    ROUND(
        (
            avg_revenue - median_revenue
        )::numeric,
        2
    ) AS average_median_gap

FROM distribution_metrics

ORDER BY
    customer_state,
    customer_segment;
