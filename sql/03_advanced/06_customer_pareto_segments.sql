
-- =====================================================
-- ADVANCED QUERY 06: CUSTOMER PARETO SEGMENTS
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY c.customer_unique_id
),

ranked_customers AS (

    SELECT
        customer_unique_id,
        total_revenue,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC, customer_unique_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(total_revenue) OVER () AS overall_revenue

    FROM customer_revenue
),

segmented_customers AS (

    SELECT
        customer_unique_id,
        total_revenue,

        CASE
            WHEN cumulative_revenue / overall_revenue <= 0.80
                THEN 'First 80% Revenue'

            WHEN cumulative_revenue / overall_revenue <= 0.95
                THEN 'Next 15% Revenue'

            ELSE 'Final 5% Revenue'
        END AS revenue_segment

    FROM ranked_customers
)

SELECT
    revenue_segment,

    COUNT(*) AS total_customers,

    ROUND(
        SUM(total_revenue)::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        SUM(total_revenue) * 100.0 /
        SUM(SUM(total_revenue)) OVER (),
        2
    ) AS revenue_contribution_pct,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_population_pct

FROM segmented_customers

GROUP BY revenue_segment

ORDER BY
    CASE revenue_segment
        WHEN 'First 80% Revenue' THEN 1
        WHEN 'Next 15% Revenue' THEN 2
        ELSE 3
    END;
