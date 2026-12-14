
-- =====================================================
-- ADVANCED QUERY 42:
-- STATE CUSTOMER SEGMENT DOMINANCE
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

segment_counts AS (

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
),

segment_shares AS (

    SELECT
        customer_state,
        total_repeat_customers,

        ROUND(
            low_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100,
            2
        ) AS low_pct,

        ROUND(
            medium_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100,
            2
        ) AS medium_pct,

        ROUND(
            high_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100,
            2
        ) AS high_pct

    FROM segment_counts
)

SELECT
    customer_state,

    total_repeat_customers,

    low_pct,
    medium_pct,
    high_pct,

    CASE
        WHEN low_pct >= medium_pct
         AND low_pct >= high_pct
            THEN 'Low Spending Dominant'

        WHEN medium_pct >= low_pct
         AND medium_pct >= high_pct
            THEN 'Medium Spending Dominant'

        ELSE 'High Spending Dominant'
    END AS dominant_segment,

    GREATEST(
        low_pct,
        medium_pct,
        high_pct
    ) AS dominant_segment_share_pct

FROM segment_shares

ORDER BY
    dominant_segment_share_pct DESC,
    total_repeat_customers DESC;
