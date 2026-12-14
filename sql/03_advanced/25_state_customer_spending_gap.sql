
-- =====================================================
-- ADVANCED QUERY 25: STATE CUSTOMER SPENDING GAP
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

state_segments AS (

    SELECT
        customer_state,

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers,

        AVG(customer_revenue) FILTER (
            WHERE total_orders = 1
        ) AS avg_one_time_revenue,

        AVG(customer_revenue) FILTER (
            WHERE total_orders > 1
        ) AS avg_repeat_revenue

    FROM customer_metrics

    GROUP BY customer_state
),

spending_comparison AS (

    SELECT
        *,

        avg_repeat_revenue -
        avg_one_time_revenue AS spending_difference,

        avg_repeat_revenue /
        NULLIF(avg_one_time_revenue, 0)
            AS repeat_to_one_time_ratio

    FROM state_segments

    WHERE repeat_customers > 0
      AND one_time_customers > 0
)

SELECT
    customer_state,

    one_time_customers,

    repeat_customers,

    ROUND(
        avg_one_time_revenue::numeric,
        2
    ) AS avg_one_time_revenue,

    ROUND(
        avg_repeat_revenue::numeric,
        2
    ) AS avg_repeat_revenue,

    ROUND(
        spending_difference::numeric,
        2
    ) AS spending_difference,

    ROUND(
        repeat_to_one_time_ratio::numeric,
        2
    ) AS repeat_to_one_time_ratio,

    DENSE_RANK() OVER (
        ORDER BY spending_difference DESC
    ) AS spending_gap_rank

FROM spending_comparison

ORDER BY spending_gap_rank;
