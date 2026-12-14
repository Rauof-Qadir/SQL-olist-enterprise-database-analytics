
-- =====================================================
-- ADVANCED QUERY 44:
-- STATE CUSTOMER SEGMENT BALANCE ANALYSIS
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
        *,

        low_customers::numeric /
            total_repeat_customers AS low_share,

        medium_customers::numeric /
            total_repeat_customers AS medium_share,

        high_customers::numeric /
            total_repeat_customers AS high_share

    FROM segment_counts
),

balance_metrics AS (

    SELECT
        *,

        POWER(low_share, 2) +
        POWER(medium_share, 2) +
        POWER(high_share, 2) AS segment_hhi

    FROM segment_shares
)

SELECT
    customer_state,

    total_repeat_customers,

    low_customers,
    medium_customers,
    high_customers,

    ROUND(
        segment_hhi::numeric,
        4
    ) AS segment_hhi,

    CASE
        WHEN segment_hhi < 0.40
            THEN 'More Balanced'

        WHEN segment_hhi < 0.60
            THEN 'Moderately Concentrated'

        ELSE 'Highly Concentrated'
    END AS segment_balance

FROM balance_metrics

ORDER BY
    segment_hhi ASC;
