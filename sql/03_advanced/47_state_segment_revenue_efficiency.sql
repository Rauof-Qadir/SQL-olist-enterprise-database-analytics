
-- =====================================================
-- ADVANCED QUERY 47:
-- STATE SEGMENT REVENUE EFFICIENCY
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

efficiency_analysis AS (

    SELECT
        s.customer_state,
        s.spending_segment,

        s.segment_customers,
        t.total_customers,

        s.segment_revenue,
        t.total_revenue,

        s.segment_customers::numeric /
            NULLIF(t.total_customers, 0) * 100
            AS customer_share_pct,

        s.segment_revenue /
            NULLIF(t.total_revenue, 0) * 100
            AS revenue_share_pct

    FROM segment_metrics s

    JOIN state_totals t
        ON s.customer_state = t.customer_state
)

SELECT
    customer_state,
    spending_segment,

    segment_customers,

    ROUND(
        customer_share_pct,
        2
    ) AS customer_share_pct,

    ROUND(
        segment_revenue::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        revenue_share_pct::numeric,
        2
    ) AS revenue_share_pct,

    ROUND(
        (
            revenue_share_pct /
            NULLIF(customer_share_pct, 0) * 100
        )::numeric,
        2
    ) AS revenue_efficiency_index,

    CASE
        WHEN revenue_share_pct /
             NULLIF(customer_share_pct, 0) * 100 >= 120
            THEN 'High Efficiency'

        WHEN revenue_share_pct /
             NULLIF(customer_share_pct, 0) * 100 >= 90
            THEN 'Average Efficiency'

        ELSE 'Low Efficiency'
    END AS efficiency_classification

FROM efficiency_analysis

ORDER BY
    customer_state,
    revenue_efficiency_index DESC;
