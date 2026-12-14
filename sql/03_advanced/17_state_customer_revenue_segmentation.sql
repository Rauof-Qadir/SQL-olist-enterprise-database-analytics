
-- =====================================================
-- ADVANCED QUERY 17: STATE CUSTOMER SEGMENTATION
-- =====================================================

WITH customer_revenue AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        SUM(oi.price) AS total_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state,
        c.customer_unique_id
),

customer_segments AS (

    SELECT
        customer_state,
        customer_unique_id,
        total_revenue,

        CASE
            WHEN total_revenue >= 500
                THEN 'High Spending'

            WHEN total_revenue >= 150
                THEN 'Medium Spending'

            ELSE 'Low Spending'
        END AS customer_segment

    FROM customer_revenue
),

segment_summary AS (

    SELECT
        customer_state,
        customer_segment,

        COUNT(*) AS total_customers,

        SUM(total_revenue) AS segment_revenue,

        AVG(total_revenue) AS avg_customer_revenue

    FROM customer_segments

    GROUP BY
        customer_state,
        customer_segment
),

state_totals AS (

    SELECT
        customer_state,

        SUM(total_customers) AS state_customers,

        SUM(segment_revenue) AS state_revenue

    FROM segment_summary

    GROUP BY customer_state
)

SELECT
    s.customer_state,
    s.customer_segment,

    s.total_customers,

    ROUND(
        s.segment_revenue::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        s.avg_customer_revenue::numeric,
        2
    ) AS avg_customer_revenue,

    ROUND(
        s.total_customers * 100.0 /
        t.state_customers,
        2
    ) AS customer_share_pct,

    ROUND(
        s.segment_revenue * 100.0 /
        t.state_revenue,
        2
    ) AS state_revenue_share_pct

FROM segment_summary s

JOIN state_totals t
    ON s.customer_state = t.customer_state

ORDER BY
    s.customer_state,

    CASE s.customer_segment
        WHEN 'High Spending' THEN 1
        WHEN 'Medium Spending' THEN 2
        WHEN 'Low Spending' THEN 3
    END;
