
-- =====================================================
-- ADVANCED QUERY 24: STATE ONE-TIME CUSTOMER REVENUE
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

state_revenue AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers,

        SUM(customer_revenue) AS total_revenue,

        SUM(customer_revenue) FILTER (
            WHERE total_orders = 1
        ) AS one_time_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

final_analysis AS (

    SELECT
        *,

        one_time_revenue * 100.0 /
        total_revenue AS one_time_revenue_share,

        one_time_revenue /
        NULLIF(one_time_customers, 0)
            AS avg_one_time_customer_revenue

    FROM state_revenue
)

SELECT
    customer_state,

    total_customers,

    one_time_customers,

    ROUND(
        total_revenue::numeric,
        2
    ) AS total_revenue,

    ROUND(
        one_time_revenue::numeric,
        2
    ) AS one_time_revenue,

    ROUND(
        one_time_revenue_share::numeric,
        2
    ) AS one_time_revenue_share_pct,

    ROUND(
        avg_one_time_customer_revenue::numeric,
        2
    ) AS avg_one_time_customer_revenue,

    DENSE_RANK() OVER (
        ORDER BY one_time_revenue DESC
    ) AS one_time_revenue_rank

FROM final_analysis

ORDER BY
    one_time_revenue_rank;
