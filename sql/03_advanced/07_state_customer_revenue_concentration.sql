
-- =====================================================
-- ADVANCED QUERY 07: STATE CUSTOMER REVENUE CONCENTRATION
-- =====================================================

WITH customer_state_revenue AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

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

ranked_customers AS (

    SELECT
        customer_state,
        customer_unique_id,
        customer_revenue,

        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY customer_revenue DESC, customer_unique_id
        ) AS state_customer_rank,

        SUM(customer_revenue) OVER (
            PARTITION BY customer_state
        ) AS state_total_revenue

    FROM customer_state_revenue
),

state_concentration AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        SUM(customer_revenue) AS total_state_revenue,

        SUM(customer_revenue) FILTER (
            WHERE state_customer_rank <= 10
        ) AS top_10_customer_revenue,

        SUM(customer_revenue) FILTER (
            WHERE state_customer_rank <= 100
        ) AS top_100_customer_revenue,

        MAX(state_total_revenue) AS verified_state_revenue

    FROM ranked_customers

    GROUP BY customer_state
)

SELECT
    customer_state,
    total_customers,

    ROUND(total_state_revenue::numeric, 2)
        AS total_state_revenue,

    ROUND(
        top_10_customer_revenue::numeric,
        2
    ) AS top_10_customer_revenue,

    ROUND(
        top_10_customer_revenue * 100.0 /
        total_state_revenue,
        2
    ) AS top_10_revenue_share_pct,

    ROUND(
        top_100_customer_revenue::numeric,
        2
    ) AS top_100_customer_revenue,

    ROUND(
        top_100_customer_revenue * 100.0 /
        total_state_revenue,
        2
    ) AS top_100_revenue_share_pct

FROM state_concentration

ORDER BY total_state_revenue DESC;
