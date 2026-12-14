
-- =====================================================
-- ADVANCED QUERY 11: STATE MARKET CLASSIFICATION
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

market_share AS (

    SELECT
        customer_state,
        total_revenue,

        SUM(total_revenue) OVER ()
            AS national_revenue

    FROM state_revenue
),

classified_states AS (

    SELECT
        customer_state,
        total_revenue,

        total_revenue * 100.0 /
        national_revenue AS revenue_share_pct,

        CASE
            WHEN total_revenue * 100.0 /
                 national_revenue >= 10
                THEN 'Major Market'

            WHEN total_revenue * 100.0 /
                 national_revenue >= 3
                THEN 'Medium Market'

            ELSE 'Small Market'
        END AS market_category

    FROM market_share
)

SELECT
    market_category,

    COUNT(*) AS total_states,

    ROUND(
        SUM(total_revenue)::numeric,
        2
    ) AS category_revenue,

    ROUND(
        SUM(revenue_share_pct)::numeric,
        2
    ) AS national_revenue_share_pct

FROM classified_states

GROUP BY market_category

ORDER BY category_revenue DESC;
