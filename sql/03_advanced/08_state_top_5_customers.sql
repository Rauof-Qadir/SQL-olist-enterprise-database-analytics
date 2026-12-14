
-- =====================================================
-- ADVANCED QUERY 08: STATE-WISE TOP 5 CUSTOMERS
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(oi.price) AS total_revenue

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
        total_orders,
        total_revenue,

        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY total_revenue DESC,
                     customer_unique_id
        ) AS customer_rank

    FROM customer_revenue
)

SELECT
    customer_state,
    customer_rank,
    customer_unique_id,
    total_orders,

    ROUND(
        total_revenue::numeric,
        2
    ) AS total_revenue

FROM ranked_customers

WHERE customer_rank <= 5

ORDER BY
    customer_state,
    customer_rank;
