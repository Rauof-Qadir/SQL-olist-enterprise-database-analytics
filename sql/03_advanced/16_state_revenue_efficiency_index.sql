
-- =====================================================
-- ADVANCED QUERY 16: STATE REVENUE EFFICIENCY INDEX
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        SUM(oi.price) AS customer_revenue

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

        SUM(customer_revenue) AS total_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

national_metrics AS (

    SELECT
        SUM(total_customers) AS national_customers,

        SUM(total_revenue) AS national_revenue

    FROM state_metrics
),

state_shares AS (

    SELECT
        s.customer_state,
        s.total_customers,
        s.total_revenue,

        s.total_customers * 100.0 /
        n.national_customers AS customer_share_pct,

        s.total_revenue * 100.0 /
        n.national_revenue AS revenue_share_pct

    FROM state_metrics s

    CROSS JOIN national_metrics n
),

efficiency_metrics AS (

    SELECT
        *,

        revenue_share_pct /
        customer_share_pct * 100
            AS revenue_efficiency_index

    FROM state_shares
)

SELECT
    customer_state,
    total_customers,

    ROUND(total_revenue::numeric, 2)
        AS total_revenue,

    ROUND(customer_share_pct::numeric, 2)
        AS customer_share_pct,

    ROUND(revenue_share_pct::numeric, 2)
        AS revenue_share_pct,

    ROUND(revenue_efficiency_index::numeric, 2)
        AS revenue_efficiency_index,

    CASE
        WHEN revenue_efficiency_index >= 120
            THEN 'High Efficiency'

        WHEN revenue_efficiency_index >= 100
            THEN 'Above Average'

        WHEN revenue_efficiency_index >= 80
            THEN 'Below Average'

        ELSE 'Low Efficiency'
    END AS efficiency_category

FROM efficiency_metrics

ORDER BY revenue_efficiency_index DESC;
