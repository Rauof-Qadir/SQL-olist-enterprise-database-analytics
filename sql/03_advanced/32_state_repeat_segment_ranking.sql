
-- =====================================================
-- ADVANCED QUERY 32:
-- STATE REPEAT CUSTOMER SEGMENT RANKING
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
                THEN 'High Spending'

            WHEN customer_revenue >= 150
                THEN 'Medium Spending'

            ELSE 'Low Spending'
        END AS spending_segment

    FROM customer_metrics

    WHERE total_orders > 1
),

segment_summary AS (

    SELECT
        customer_state,
        spending_segment,

        COUNT(*) AS customer_count,

        SUM(customer_revenue) AS segment_revenue

    FROM repeat_customers

    GROUP BY
        customer_state,
        spending_segment
),

ranked_segments AS (

    SELECT
        *,

        SUM(segment_revenue) OVER (
            PARTITION BY customer_state
        ) AS total_state_revenue,

        RANK() OVER (
            PARTITION BY customer_state
            ORDER BY segment_revenue DESC
        ) AS revenue_rank,

        DENSE_RANK() OVER (
            PARTITION BY customer_state
            ORDER BY customer_count DESC
        ) AS customer_count_rank

    FROM segment_summary
)

SELECT
    customer_state,

    spending_segment,

    customer_count,

    ROUND(
        segment_revenue::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        (
            segment_revenue * 100.0 /
            total_state_revenue
        )::numeric,
        2
    ) AS revenue_percentage,

    revenue_rank,

    customer_count_rank

FROM ranked_segments

ORDER BY
    customer_state,
    revenue_rank;
