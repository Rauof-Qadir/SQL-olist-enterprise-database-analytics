
-- =====================================================
-- ADVANCED QUERY 03: CUSTOMER REVENUE DISTRIBUTION
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(oi.price) AS total_revenue

    FROM public.customers c

    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id
),

customer_distribution AS (

    SELECT
        customer_unique_id,
        total_orders,
        total_revenue,

        CUME_DIST() OVER (
            ORDER BY total_revenue
        ) AS cumulative_distribution

    FROM customer_revenue
),

customer_groups AS (

    SELECT
        *,

        CASE
            WHEN cumulative_distribution <= 0.25
                THEN 'Bottom 25%'

            WHEN cumulative_distribution <= 0.50
                THEN '25% - 50%'

            WHEN cumulative_distribution <= 0.75
                THEN '50% - 75%'

            ELSE 'Top 25%'
        END AS revenue_group

    FROM customer_distribution
)

SELECT
    revenue_group,

    COUNT(*) AS total_customers,

    ROUND(
        AVG(total_revenue)::numeric,
        2
    ) AS average_customer_revenue,

    ROUND(
        SUM(total_revenue)::numeric,
        2
    ) AS total_revenue,

    ROUND(
        MIN(total_revenue)::numeric,
        2
    ) AS minimum_customer_revenue,

    ROUND(
        MAX(total_revenue)::numeric,
        2
    ) AS maximum_customer_revenue

FROM customer_groups

GROUP BY revenue_group

ORDER BY
    CASE revenue_group
        WHEN 'Bottom 25%' THEN 1
        WHEN '25% - 50%' THEN 2
        WHEN '50% - 75%' THEN 3
        WHEN 'Top 25%' THEN 4
    END;
