
-- =====================================================
-- ADVANCED QUERY 10: STATE REVENUE CONTRIBUTION
-- =====================================================

WITH state_revenue AS (

    SELECT
        c.customer_state,

        SUM(oi.price) AS total_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state
),

revenue_metrics AS (

    SELECT
        customer_state,
        total_revenue,

        SUM(total_revenue) OVER ()
            AS national_revenue,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM state_revenue
)

SELECT
    customer_state,

    ROUND(
        total_revenue::numeric,
        2
    ) AS state_revenue,

    ROUND(
        total_revenue * 100.0 /
        national_revenue,
        2
    ) AS national_revenue_share_pct,

    ROUND(
        cumulative_revenue::numeric,
        2
    ) AS cumulative_revenue,

    ROUND(
        cumulative_revenue * 100.0 /
        national_revenue,
        2
    ) AS cumulative_revenue_share_pct

FROM revenue_metrics

ORDER BY total_revenue DESC;
