
-- =====================================================
-- ADVANCED QUERY 15: STATE CUSTOMER VALUE ANALYSIS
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

        SUM(total_orders) AS total_orders,

        SUM(customer_revenue) AS total_revenue,

        AVG(customer_revenue) AS avg_revenue_per_customer,

        AVG(total_orders) AS avg_orders_per_customer,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY customer_revenue
            ) AS median_customer_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

ranked_states AS (

    SELECT
        *,

        DENSE_RANK() OVER (
            ORDER BY avg_revenue_per_customer DESC
        ) AS customer_value_rank

    FROM state_metrics
)

SELECT
    customer_state,
    customer_value_rank,
    total_customers,
    total_orders,

    ROUND(total_revenue::numeric, 2)
        AS total_revenue,

    ROUND(avg_revenue_per_customer::numeric, 2)
        AS avg_revenue_per_customer,

    ROUND(avg_orders_per_customer::numeric, 2)
        AS avg_orders_per_customer,

    ROUND(median_customer_revenue::numeric, 2)
        AS median_customer_revenue

FROM ranked_states

ORDER BY customer_value_rank;
