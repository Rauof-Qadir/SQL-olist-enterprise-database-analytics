
-- =====================================================
-- ADVANCED QUERY 43:
-- STATE SEGMENT DOMINANCE RANKING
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

        low_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100
            AS low_pct,

        medium_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100
            AS medium_pct,

        high_customers::numeric /
            NULLIF(total_repeat_customers, 0) * 100
            AS high_pct

    FROM segment_counts
),

dominance AS (

    SELECT
        *,

        GREATEST(
            low_pct,
            medium_pct,
            high_pct
        ) AS dominant_share_pct,

        CASE
            WHEN low_pct = GREATEST(
                low_pct, medium_pct, high_pct
            )
            THEN 'Low'

            WHEN medium_pct = GREATEST(
                low_pct, medium_pct, high_pct
            )
            THEN 'Medium'

            ELSE 'High'
        END AS dominant_segment

    FROM segment_shares
)

SELECT
    customer_state,

    total_repeat_customers,

    dominant_segment,

    ROUND(
        dominant_share_pct,
        2
    ) AS dominant_share_pct,

    RANK() OVER (
        ORDER BY dominant_share_pct DESC
    ) AS dominance_rank,

    RANK() OVER (
        PARTITION BY dominant_segment
        ORDER BY dominant_share_pct DESC
    ) AS segment_rank

FROM dominance

ORDER BY
    dominance_rank,
    customer_state;
