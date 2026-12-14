
-- =====================================================
-- ADVANCED QUERY 49:
-- SEGMENT NATIONAL BENCHMARK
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
        spending_segment,

        COUNT(*) AS segment_customers,

        SUM(customer_revenue) AS segment_revenue

    FROM repeat_customers

    GROUP BY
        customer_state,
        spending_segment
),

state_totals AS (

    SELECT
        customer_state,

        SUM(segment_customers) AS total_customers,

        SUM(segment_revenue) AS total_revenue

    FROM segment_metrics

    GROUP BY customer_state
),

state_efficiency AS (

    SELECT
        s.customer_state,
        s.spending_segment,

        s.segment_customers,

        s.segment_revenue,

        s.segment_customers::numeric /
            NULLIF(t.total_customers, 0) * 100
            AS customer_share_pct,

        s.segment_revenue /
            NULLIF(t.total_revenue, 0) * 100
            AS revenue_share_pct,

        (
            s.segment_revenue /
            NULLIF(t.total_revenue, 0)
        ) /
        NULLIF(
            s.segment_customers::numeric /
            NULLIF(t.total_customers, 0),
            0
        ) * 100 AS efficiency_index

    FROM segment_metrics s

    JOIN state_totals t
        ON s.customer_state = t.customer_state
),

national_segment_totals AS (

    SELECT
        spending_segment,

        SUM(segment_customers) AS national_customers,

        SUM(segment_revenue) AS national_revenue

    FROM segment_metrics

    GROUP BY spending_segment
),

national_totals AS (

    SELECT
        SUM(segment_customers) AS total_customers,
        SUM(segment_revenue) AS total_revenue

    FROM segment_metrics
),

national_benchmark AS (

    SELECT
        n.spending_segment,

        n.national_customers,

        n.national_revenue,

        (
            n.national_customers::numeric /
            NULLIF(t.total_customers, 0) * 100
        ) AS national_customer_share,

        (
            n.national_revenue /
            NULLIF(t.total_revenue, 0) * 100
        ) AS national_revenue_share,

        (
            n.national_revenue /
            NULLIF(t.total_revenue, 0)
        ) /
        NULLIF(
            n.national_customers::numeric /
            NULLIF(t.total_customers, 0),
            0
        ) * 100 AS national_efficiency_index

    FROM national_segment_totals n

    CROSS JOIN national_totals t
)

SELECT
    s.customer_state,
    s.spending_segment,

    s.segment_customers,

    ROUND(
        s.efficiency_index::numeric,
        2
    ) AS state_efficiency_index,

    ROUND(
        n.national_efficiency_index::numeric,
        2
    ) AS national_efficiency_index,

    ROUND(
        (
            s.efficiency_index -
            n.national_efficiency_index
        )::numeric,
        2
    ) AS efficiency_gap,

    CASE
        WHEN s.efficiency_index >
             n.national_efficiency_index
            THEN 'Above National Benchmark'

        WHEN s.efficiency_index <
             n.national_efficiency_index
            THEN 'Below National Benchmark'

        ELSE 'At National Benchmark'
    END AS benchmark_status

FROM state_efficiency s

JOIN national_benchmark n
    ON s.spending_segment = n.spending_segment

ORDER BY
    s.spending_segment,
    efficiency_gap DESC;
