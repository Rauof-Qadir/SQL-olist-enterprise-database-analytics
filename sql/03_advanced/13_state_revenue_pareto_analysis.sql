
-- =====================================================
-- ADVANCED QUERY 13: STATE REVENUE PARETO ANALYSIS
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

state_cumulative AS (

    SELECT
        customer_state,
        total_revenue,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(total_revenue) OVER ()
            AS national_revenue,

        ROW_NUMBER() OVER (
            ORDER BY total_revenue DESC
        ) AS state_rank

    FROM state_revenue
),

pareto_result AS (

    SELECT
        *,

        cumulative_revenue * 100.0 /
        national_revenue AS cumulative_revenue_pct

    FROM state_cumulative
)

SELECT
    state_rank,
    customer_state,

    ROUND(
        total_revenue::numeric,
        2
    ) AS state_revenue,

    ROUND(
        cumulative_revenue::numeric,
        2
    ) AS cumulative_revenue,

    ROUND(
        cumulative_revenue_pct::numeric,
        2
    ) AS cumulative_revenue_pct,

    CASE
        WHEN cumulative_revenue_pct <= 80
            THEN 'Within 80% Revenue'
        ELSE 'Beyond 80% Revenue'
    END AS pareto_segment

FROM pareto_result

ORDER BY state_rank;
