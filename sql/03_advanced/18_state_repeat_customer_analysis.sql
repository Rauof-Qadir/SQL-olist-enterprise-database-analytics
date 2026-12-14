
-- =====================================================
-- ADVANCED QUERY 18: STATE REPEAT CUSTOMER ANALYSIS
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id)
            AS total_orders,

        SUM(oi.price)
            AS customer_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state,
        c.customer_unique_id
),

state_metrics AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers,

        SUM(customer_revenue) AS total_revenue,

        SUM(customer_revenue) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customer_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

repeat_analysis AS (

    SELECT
        *,

        repeat_customers * 100.0 /
        total_customers AS repeat_customer_rate,

        repeat_customer_revenue * 100.0 /
        total_revenue AS repeat_revenue_share

    FROM state_metrics
)

SELECT
    customer_state,

    total_customers,

    one_time_customers,

    repeat_customers,

    ROUND(
        repeat_customer_rate::numeric,
        2
    ) AS repeat_customer_rate_pct,

    ROUND(
        total_revenue::numeric,
        2
    ) AS total_revenue,

    ROUND(
        repeat_customer_revenue::numeric,
        2
    ) AS repeat_customer_revenue,

    ROUND(
        repeat_revenue_share::numeric,
        2
    ) AS repeat_revenue_share_pct

FROM repeat_analysis

ORDER BY
    repeat_customer_rate DESC;
