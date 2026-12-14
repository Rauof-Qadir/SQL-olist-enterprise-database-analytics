
-- =====================================================
-- ADVANCED QUERY 48:
-- SEGMENT REVENUE EFFICIENCY RANKING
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
        s.segment_revenue,

        s.segment_customers::numeric /
            NULLIF(t.total_customers, 0) * 100
            AS customer_share_pct,

        s.segment_revenue /
            NULLIF(t.total_revenue, 0) * 100
            AS revenue_share_pct

    FROM segment_metrics s

    JOIN state_totals t
        ON s.customer_state = t.customer_state
),

final_metrics AS (

    SELECT
        *,

        revenue_share_pct /
            NULLIF(customer_share_pct, 0) * 100
            AS revenue_efficiency_index

    FROM efficiency_analysis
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
        revenue_share_pct,
        2
    ) AS revenue_share_pct,

    ROUND(
        revenue_efficiency_index,
        2
    ) AS revenue_efficiency_index,

    DENSE_RANK() OVER (
        PARTITION BY spending_segment
        ORDER BY revenue_efficiency_index DESC
    ) AS segment_efficiency_rank

FROM final_metrics

ORDER BY
    spending_segment,
    segment_efficiency_rank,
    customer_state;
