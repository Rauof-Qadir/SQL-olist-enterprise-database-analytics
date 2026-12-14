
-- =====================================================
-- ADVANCED QUERY 29:
-- STATE REPEAT CUSTOMER REVENUE CONCENTRATION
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
        customer_revenue

    FROM customer_metrics

    WHERE total_orders > 1
),

ranked_customers AS (

    SELECT
        *,

        NTILE(10) OVER (
            PARTITION BY customer_state
            ORDER BY
                customer_revenue DESC,
                customer_unique_id
        ) AS spending_decile

    FROM repeat_customers
),

state_concentration AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        SUM(customer_revenue) AS total_repeat_revenue,

        COUNT(*) FILTER (
            WHERE spending_decile = 1
        ) AS top_10_pct_customers,

        SUM(customer_revenue) FILTER (
            WHERE spending_decile = 1
        ) AS top_10_pct_revenue

    FROM ranked_customers

    GROUP BY customer_state
)

SELECT
    customer_state,

    total_repeat_customers,

    top_10_pct_customers,

    ROUND(
        total_repeat_revenue::numeric,
        2
    ) AS total_repeat_revenue,

    ROUND(
        top_10_pct_revenue::numeric,
        2
    ) AS top_10_pct_revenue,

    ROUND(
        (
            top_10_pct_revenue * 100.0 /
            total_repeat_revenue
        )::numeric,
        2
    ) AS top_10_pct_revenue_share,

    DENSE_RANK() OVER (
        ORDER BY
            top_10_pct_revenue * 100.0 /
            total_repeat_revenue DESC
    ) AS concentration_rank

FROM state_concentration

ORDER BY concentration_rank;
