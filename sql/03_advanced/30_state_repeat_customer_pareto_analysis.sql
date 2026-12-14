
-- =====================================================
-- ADVANCED QUERY 30:
-- STATE REPEAT CUSTOMER PARETO ANALYSIS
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
        customer_revenue

    FROM customer_metrics

    WHERE total_orders > 1
),

ranked_customers AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY
                customer_revenue DESC,
                customer_unique_id
        ) AS customer_rank,

        COUNT(*) OVER (
            PARTITION BY customer_state
        ) AS total_repeat_customers,

        SUM(customer_revenue) OVER (
            PARTITION BY customer_state
        ) AS total_state_revenue

    FROM repeat_customers
),

cumulative_analysis AS (

    SELECT
        *,

        SUM(customer_revenue) OVER (
            PARTITION BY customer_state
            ORDER BY customer_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM ranked_customers
),

pareto_analysis AS (

    SELECT
        *,

        cumulative_revenue * 100.0 /
        NULLIF(total_state_revenue, 0)
            AS cumulative_revenue_pct

    FROM cumulative_analysis
),

state_summary AS (

    SELECT
        customer_state,

        MAX(total_repeat_customers)
            AS total_repeat_customers,

        MAX(total_state_revenue)
            AS total_repeat_revenue,

        MIN(customer_rank) FILTER (
            WHERE cumulative_revenue_pct >= 80
        ) AS customers_required_for_80_pct

    FROM pareto_analysis

    GROUP BY customer_state
)

SELECT
    customer_state,

    total_repeat_customers,

    customers_required_for_80_pct,

    ROUND(
        (
            customers_required_for_80_pct * 100.0 /
            total_repeat_customers
        )::numeric,
        2
    ) AS customer_population_pct,

    ROUND(
        total_repeat_revenue::numeric,
        2
    ) AS total_repeat_revenue,

    ROUND(
        (
            SELECT cumulative_revenue_pct
            FROM pareto_analysis p
            WHERE p.customer_state = s.customer_state
              AND p.customer_rank =
                  s.customers_required_for_80_pct
        )::numeric,
        2
    ) AS actual_revenue_contribution_pct

FROM state_summary s

ORDER BY
    customer_population_pct ASC;
