
-- =====================================================
-- ADVANCED QUERY 14: STATE CUSTOMER CONCENTRATION
-- =====================================================

WITH customer_revenue AS (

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

ranked_customers AS (

    SELECT
        customer_state,
        customer_unique_id,
        customer_revenue,

        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY customer_revenue DESC
        ) AS customer_rank,

        SUM(customer_revenue) OVER (
            PARTITION BY customer_state
        ) AS state_revenue

    FROM customer_revenue
),

state_concentration AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        MAX(state_revenue) AS total_revenue,

        SUM(
            CASE
                WHEN customer_rank <= 10
                    THEN customer_revenue
                ELSE 0
            END
        ) AS top_10_revenue,

        SUM(
            CASE
                WHEN customer_rank <= 100
                    THEN customer_revenue
                ELSE 0
            END
        ) AS top_100_revenue

    FROM ranked_customers

    GROUP BY customer_state
),

concentration_metrics AS (

    SELECT
        *,

        top_10_revenue * 100.0 /
        total_revenue AS top_10_share_pct,

        top_100_revenue * 100.0 /
        total_revenue AS top_100_share_pct

    FROM state_concentration
)

SELECT
    customer_state,
    total_customers,

    ROUND(total_revenue::numeric, 2)
        AS total_revenue,

    ROUND(top_10_share_pct::numeric, 2)
        AS top_10_customer_share_pct,

    ROUND(top_100_share_pct::numeric, 2)
        AS top_100_customer_share_pct,

    CASE
        WHEN top_10_share_pct >= 30
            THEN 'Very High Concentration'

        WHEN top_10_share_pct >= 20
            THEN 'High Concentration'

        WHEN top_10_share_pct >= 10
            THEN 'Moderate Concentration'

        ELSE 'Low Concentration'
    END AS concentration_category

FROM concentration_metrics

ORDER BY top_10_share_pct DESC;
