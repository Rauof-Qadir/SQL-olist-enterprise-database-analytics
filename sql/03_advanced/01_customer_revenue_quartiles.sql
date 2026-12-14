
-- =====================================================
-- ADVANCED QUERY 01: CUSTOMER REVENUE QUARTILES
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        ROUND(
            SUM(oi.price),
            2
        ) AS total_revenue

    FROM public.customers c

    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id
),

customer_quartiles AS (

    SELECT
        customer_unique_id,
        total_orders,
        total_revenue,

        NTILE(4) OVER (
            ORDER BY total_revenue
        ) AS revenue_quartile

    FROM customer_revenue
)

SELECT
    revenue_quartile,

    COUNT(*) AS total_customers,

    ROUND(
        MIN(total_revenue),
        2
    ) AS minimum_customer_revenue,

    ROUND(
        MAX(total_revenue),
        2
    ) AS maximum_customer_revenue,

    ROUND(
        AVG(total_revenue),
        2
    ) AS average_customer_revenue,

    ROUND(
        SUM(total_revenue),
        2
    ) AS total_quartile_revenue

FROM customer_quartiles

GROUP BY revenue_quartile

ORDER BY revenue_quartile;
