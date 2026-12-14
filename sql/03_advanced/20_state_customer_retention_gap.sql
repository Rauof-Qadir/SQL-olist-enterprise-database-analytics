
-- =====================================================
-- ADVANCED QUERY 20: STATE CUSTOMER RETENTION GAP
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders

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

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers

    FROM customer_metrics

    GROUP BY customer_state
),

national_benchmark AS (

    SELECT
        SUM(repeat_customers)::numeric /
        SUM(total_customers) AS national_repeat_rate

    FROM state_metrics
),

retention_gap AS (

    SELECT
        s.*,

        n.national_repeat_rate,

        s.repeat_customers::numeric /
        s.total_customers AS state_repeat_rate,

        CEIL(
            s.total_customers * n.national_repeat_rate
        ) AS target_repeat_customers

    FROM state_metrics s

    CROSS JOIN national_benchmark n
)

SELECT
    customer_state,

    total_customers,

    repeat_customers,

    one_time_customers,

    ROUND(
        state_repeat_rate * 100,
        2
    ) AS current_repeat_rate_pct,

    ROUND(
        national_repeat_rate * 100,
        2
    ) AS national_benchmark_pct,

    target_repeat_customers,

    GREATEST(
        target_repeat_customers - repeat_customers,
        0
    ) AS additional_repeat_customers_needed,

    CASE
        WHEN repeat_customers >= target_repeat_customers
            THEN 'Benchmark Achieved'

        WHEN target_repeat_customers - repeat_customers >= 50
            THEN 'High Improvement Opportunity'

        ELSE 'Moderate Improvement Opportunity'
    END AS opportunity_category

FROM retention_gap

ORDER BY
    additional_repeat_customers_needed DESC,
    total_customers DESC;
