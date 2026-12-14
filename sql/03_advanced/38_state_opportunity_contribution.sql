
-- =====================================================
-- ADVANCED QUERY 38:
-- STATE OPPORTUNITY CONTRIBUTION ANALYSIS
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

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

repeat_customers AS (

    SELECT
        customer_state,
        customer_revenue,

        CASE
            WHEN customer_revenue >= 500
                THEN 'High'
            WHEN customer_revenue >= 150
                THEN 'Medium'
            ELSE 'Low'
        END AS spending_segment

    FROM customer_metrics

    WHERE total_orders > 1
),

segment_metrics AS (

    SELECT
        customer_state,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Low'
        ) AS avg_low_revenue,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS avg_medium_revenue,

        AVG(customer_revenue) FILTER (
            WHERE spending_segment = 'High'
        ) AS avg_high_revenue

    FROM repeat_customers

    GROUP BY customer_state
),

opportunity_metrics AS (

    SELECT
        *,

        CASE
            WHEN low_customers > 0
             AND medium_customers > 0
            THEN low_customers *
                (avg_medium_revenue - avg_low_revenue)
            ELSE 0
        END AS low_to_medium_opportunity,

        CASE
            WHEN medium_customers > 0
             AND high_customers > 0
            THEN medium_customers *
                (avg_high_revenue - avg_medium_revenue)
            ELSE 0
        END AS medium_to_high_opportunity

    FROM segment_metrics
),

state_opportunity AS (

    SELECT
        customer_state,

        low_customers,
        medium_customers,
        high_customers,

        low_to_medium_opportunity +
        medium_to_high_opportunity AS combined_opportunity

    FROM opportunity_metrics
),

contribution_analysis AS (

    SELECT
        *,

        SUM(combined_opportunity) OVER ()
            AS total_opportunity,

        SUM(combined_opportunity) OVER (
            ORDER BY combined_opportunity DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_opportunity

    FROM state_opportunity
)

SELECT
    customer_state,

    low_customers,
    medium_customers,
    high_customers,

    ROUND(
        combined_opportunity::numeric,
        2
    ) AS combined_opportunity,

    ROUND(
        (
            combined_opportunity /
            NULLIF(total_opportunity, 0) * 100
        )::numeric,
        2
    ) AS opportunity_contribution_pct,

    ROUND(
        (
            cumulative_opportunity /
            NULLIF(total_opportunity, 0) * 100
        )::numeric,
        2
    ) AS cumulative_contribution_pct

FROM contribution_analysis

ORDER BY
    combined_opportunity DESC;
