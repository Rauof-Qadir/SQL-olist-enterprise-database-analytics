
-- =====================================================
-- ADVANCED QUERY 23: STATE ONE-TIME CUSTOMER ANALYSIS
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

state_segments AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers,

        SUM(customer_revenue) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customer_revenue,

        SUM(customer_revenue) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customer_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

final_analysis AS (

    SELECT
        *,

        one_time_customers * 100.0 /
        total_customers AS one_time_customer_rate,

        one_time_customer_revenue * 100.0 /
        (
            one_time_customer_revenue +
            repeat_customer_revenue
        ) AS one_time_revenue_share

    FROM state_segments
)

SELECT
    customer_state,

    total_customers,

    one_time_customers,

    repeat_customers,

    ROUND(
        one_time_customer_rate::numeric,
        2
    ) AS one_time_customer_rate_pct,

    ROUND(
        one_time_customer_revenue::numeric,
        2
    ) AS one_time_customer_revenue,

    ROUND(
        one_time_revenue_share::numeric,
        2
    ) AS one_time_revenue_share_pct,

    DENSE_RANK() OVER (
        ORDER BY one_time_customers DESC
    ) AS one_time_customer_rank

FROM final_analysis

ORDER BY
    one_time_customer_rank;
