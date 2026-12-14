
-- =====================================================
-- ADVANCED QUERY 33:
-- STATE REPEAT CUSTOMER SEGMENT MIX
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

state_mix AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        SUM(customer_revenue) AS total_repeat_revenue,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_revenue,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_revenue,

        SUM(customer_revenue) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_revenue

    FROM repeat_customers

    GROUP BY customer_state
)

SELECT
    customer_state,

    total_repeat_customers,

    ROUND(
        high_customers * 100.0 /
        total_repeat_customers, 2
    ) AS high_customer_pct,

    ROUND(
        medium_customers * 100.0 /
        total_repeat_customers, 2
    ) AS medium_customer_pct,

    ROUND(
        low_customers * 100.0 /
        total_repeat_customers, 2
    ) AS low_customer_pct,

    ROUND(
        high_revenue * 100.0 /
        total_repeat_revenue, 2
    ) AS high_revenue_pct,

    ROUND(
        medium_revenue * 100.0 /
        total_repeat_revenue, 2
    ) AS medium_revenue_pct,

    ROUND(
        low_revenue * 100.0 /
        total_repeat_revenue, 2
    ) AS low_revenue_pct

FROM state_mix

ORDER BY
    total_repeat_customers DESC;
