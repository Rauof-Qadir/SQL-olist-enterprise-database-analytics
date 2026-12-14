
-- =====================================================
-- ADVANCED QUERY 50:
-- STATE SEGMENT PERFORMANCE SCORECARD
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
            WHEN customer_revenue >= 500 THEN 'High'
            WHEN customer_revenue >= 150 THEN 'Medium'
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
),

benchmark_comparison AS (

    SELECT
        s.customer_state,
        s.spending_segment,

        s.segment_customers,

        s.efficiency_index,

        n.national_efficiency_index,

        s.efficiency_index -
            n.national_efficiency_index AS efficiency_gap

    FROM state_efficiency s

    JOIN national_benchmark n
        ON s.spending_segment = n.spending_segment
)

SELECT
    customer_state,

    COUNT(*) AS available_segments,

    COUNT(*) FILTER (
        WHERE efficiency_gap > 0
    ) AS above_benchmark_segments,

    COUNT(*) FILTER (
        WHERE efficiency_gap < 0
    ) AS below_benchmark_segments,

    ROUND(
        AVG(efficiency_gap)::numeric,
        2
    ) AS average_efficiency_gap,

    ROUND(
        SUM(segment_customers)::numeric,
        0
    ) AS repeat_customers,

    CASE
        WHEN COUNT(*) FILTER (
            WHERE efficiency_gap > 0
        ) = 3
            THEN 'Strong Across All Segments'

        WHEN COUNT(*) FILTER (
            WHERE efficiency_gap > 0
        ) = 2
            THEN 'Strong Across Two Segments'

        WHEN COUNT(*) FILTER (
            WHERE efficiency_gap > 0
        ) = 1
            THEN 'Strong In One Segment'

        ELSE 'Below Benchmark Across Segments'
    END AS overall_performance

FROM benchmark_comparison

GROUP BY customer_state

ORDER BY
    above_benchmark_segments DESC,
    average_efficiency_gap DESC;
