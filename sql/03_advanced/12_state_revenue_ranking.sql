
-- =====================================================
-- ADVANCED QUERY 12: STATE REVENUE RANKING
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

ranked_states AS (

    SELECT
        customer_state,
        total_revenue,

        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank,

        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS dense_revenue_rank,

        PERCENT_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_percentile,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(total_revenue) OVER ()
            AS national_revenue

    FROM state_revenue
)

SELECT
    customer_state,
    revenue_rank,
    dense_revenue_rank,

    ROUND(
        total_revenue::numeric,
        2
    ) AS state_revenue,

    ROUND(
        revenue_percentile::numeric,
        4
    ) AS revenue_percentile,

    ROUND(
        cumulative_revenue::numeric,
        2
    ) AS cumulative_revenue,

    ROUND(
        cumulative_revenue * 100.0 /
        national_revenue,
        2
    ) AS cumulative_revenue_share_pct

FROM ranked_states

ORDER BY revenue_rank;
