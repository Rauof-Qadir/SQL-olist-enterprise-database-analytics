
-- =====================================================
-- ADVANCED QUERY 22: STATE RETENTION PRIORITY RANKING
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

state_metrics AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers,

        SUM(customer_revenue) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customer_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

national_benchmark AS (

    SELECT
        SUM(repeat_customers) * 100.0 /
        SUM(total_customers) AS national_repeat_rate

    FROM state_metrics
),

opportunity_base AS (

    SELECT
        s.*,

        n.national_repeat_rate,

        CEIL(
            s.total_customers *
            n.national_repeat_rate / 100.0
        )::integer AS target_repeat_customers,

        CASE
            WHEN s.repeat_customers > 0
            THEN s.repeat_customer_revenue /
                 s.repeat_customers
            ELSE 0
        END AS avg_repeat_customer_revenue

    FROM state_metrics s

    CROSS JOIN national_benchmark n
),

opportunity AS (

    SELECT
        *,

        GREATEST(
            target_repeat_customers - repeat_customers,
            0
        ) AS additional_repeat_customers_needed

    FROM opportunity_base
),

final_metrics AS (

    SELECT
        *,

        additional_repeat_customers_needed *
        avg_repeat_customer_revenue
            AS estimated_revenue_opportunity

    FROM opportunity
)

SELECT
    customer_state,

    total_customers,

    repeat_customers,

    additional_repeat_customers_needed,

    ROUND(
        avg_repeat_customer_revenue::numeric,
        2
    ) AS avg_repeat_customer_revenue,

    ROUND(
        estimated_revenue_opportunity::numeric,
        2
    ) AS estimated_revenue_opportunity,

    DENSE_RANK() OVER (
        ORDER BY estimated_revenue_opportunity DESC
    ) AS opportunity_rank,

    CASE
        WHEN estimated_revenue_opportunity >= 4000
            THEN 'High Priority'

        WHEN estimated_revenue_opportunity >= 1500
            THEN 'Medium Priority'

        WHEN estimated_revenue_opportunity > 0
            THEN 'Low Priority'

        ELSE 'Benchmark Achieved'
    END AS retention_priority

FROM final_metrics

ORDER BY
    opportunity_rank;
