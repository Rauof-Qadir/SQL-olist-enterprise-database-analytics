
-- =====================================================
-- ADVANCED QUERY 04: TOP CUSTOMER PERCENTILE ANALYSIS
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

customer_percentiles AS (

    SELECT
        customer_unique_id,
        total_orders,
        total_revenue,

        NTILE(100) OVER (
            ORDER BY total_revenue DESC
        ) AS spending_percentile

    FROM customer_revenue
),

percentile_summary AS (

    SELECT
        CASE
            WHEN spending_percentile = 1
                THEN 'Top 1%'

            WHEN spending_percentile <= 5
                THEN 'Top 5%'

            WHEN spending_percentile <= 10
                THEN 'Top 10%'

            WHEN spending_percentile <= 20
                THEN 'Top 20%'

            ELSE 'Remaining 80%'
        END AS customer_segment,

        COUNT(*) AS total_customers,

        SUM(total_revenue) AS segment_revenue

    FROM customer_percentiles

    GROUP BY
        CASE
            WHEN spending_percentile = 1
                THEN 'Top 1%'

            WHEN spending_percentile <= 5
                THEN 'Top 5%'

            WHEN spending_percentile <= 10
                THEN 'Top 10%'

            WHEN spending_percentile <= 20
                THEN 'Top 20%'

            ELSE 'Remaining 80%'
        END
)

SELECT
    customer_segment,

    total_customers,

    ROUND(
        segment_revenue::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        segment_revenue * 100.0 /
        SUM(segment_revenue) OVER (),
        2
    ) AS revenue_contribution_pct

FROM percentile_summary

ORDER BY
    CASE customer_segment
        WHEN 'Top 1%' THEN 1
        WHEN 'Top 5%' THEN 2
        WHEN 'Top 10%' THEN 3
        WHEN 'Top 20%' THEN 4
        ELSE 5
    END;
