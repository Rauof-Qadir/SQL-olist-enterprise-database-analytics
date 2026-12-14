
-- =====================================================
-- ADVANCED QUERY 31:
-- STATE REPEAT CUSTOMER REVENUE DISTRIBUTION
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
                THEN 'High Spending'

            WHEN customer_revenue >= 150
                THEN 'Medium Spending'

            ELSE 'Low Spending'
        END AS spending_segment

    FROM customer_metrics

    WHERE total_orders > 1
),

segment_summary AS (

    SELECT
        customer_state,
        spending_segment,

        COUNT(*) AS customer_count,

        SUM(customer_revenue) AS segment_revenue,

        AVG(customer_revenue) AS avg_customer_revenue

    FROM repeat_customers

    GROUP BY
        customer_state,
        spending_segment
),

state_totals AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        SUM(customer_revenue) AS total_repeat_revenue

    FROM repeat_customers

    GROUP BY customer_state
)

SELECT
    s.customer_state,

    s.spending_segment,

    s.customer_count,

    ROUND(
        s.customer_count * 100.0 /
        t.total_repeat_customers,
        2
    ) AS customer_percentage,

    ROUND(
        s.segment_revenue::numeric,
        2
    ) AS segment_revenue,

    ROUND(
        s.segment_revenue * 100.0 /
        t.total_repeat_revenue,
        2
    ) AS revenue_percentage,

    ROUND(
        s.avg_customer_revenue::numeric,
        2
    ) AS avg_customer_revenue

FROM segment_summary s

JOIN state_totals t
    ON s.customer_state = t.customer_state

ORDER BY
    s.customer_state,

    CASE s.spending_segment
        WHEN 'High Spending' THEN 1
        WHEN 'Medium Spending' THEN 2
        WHEN 'Low Spending' THEN 3
    END;
