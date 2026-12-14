
-- =====================================================
-- ADVANCED QUERY 40:
-- STATE OPPORTUNITY EXECUTIVE SUMMARY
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
        customer_unique_id,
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

        COUNT(*) AS total_repeat_customers,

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
        *,

        low_to_medium_opportunity +
        medium_to_high_opportunity AS combined_opportunity

    FROM opportunity_metrics
),

ranked_states AS (

    SELECT
        *,

        SUM(combined_opportunity) OVER ()
            AS total_opportunity,

        SUM(combined_opportunity) OVER (
            ORDER BY combined_opportunity DESC,
                     customer_state
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_opportunity,

        ROW_NUMBER() OVER (
            ORDER BY combined_opportunity DESC,
                     customer_state
        ) AS state_rank

    FROM state_opportunity
),

executive_metrics AS (

    SELECT
        COUNT(*) AS total_states,

        SUM(total_repeat_customers)
            AS total_repeat_customers,

        SUM(low_customers)
            AS total_low_customers,

        SUM(medium_customers)
            AS total_medium_customers,

        SUM(high_customers)
            AS total_high_customers,

        MAX(total_opportunity)
            AS total_opportunity,

        MAX(customer_state) FILTER (
            WHERE state_rank = 1
        ) AS top_opportunity_state,

        MAX(combined_opportunity) FILTER (
            WHERE state_rank = 1
        ) AS top_state_opportunity,

        MAX(total_opportunity) AS opportunity_denominator,

        MIN(state_rank) FILTER (
            WHERE cumulative_opportunity >=
                  total_opportunity * 0.80
        ) AS states_to_reach_80_percent

    FROM ranked_states
)

SELECT
    total_states,

    total_repeat_customers,

    total_low_customers,
    total_medium_customers,
    total_high_customers,

    ROUND(
        total_opportunity::numeric,
        2
    ) AS total_combined_opportunity,

    top_opportunity_state,

    ROUND(
        top_state_opportunity::numeric,
        2
    ) AS top_state_opportunity,

    ROUND(
        (
            top_state_opportunity /
            NULLIF(opportunity_denominator, 0) * 100
        )::numeric,
        2
    ) AS top_state_contribution_pct,

    states_to_reach_80_percent

FROM executive_metrics;
