
-- =====================================================
-- ADVANCED QUERY 28: STATE REPEAT SPENDING VARIABILITY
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
        customer_revenue

    FROM customer_metrics

    WHERE total_orders > 1
),

variability_metrics AS (

    SELECT
        customer_state,

        COUNT(*) AS repeat_customer_count,

        MIN(customer_revenue) AS min_revenue,

        MAX(customer_revenue) AS max_revenue,

        AVG(customer_revenue) AS avg_revenue,

        STDDEV_SAMP(customer_revenue)
            AS spending_stddev

    FROM repeat_customers

    GROUP BY customer_state
),

final_analysis AS (

    SELECT
        *,

        max_revenue - min_revenue
            AS spending_range,

        spending_stddev /
        NULLIF(avg_revenue, 0) * 100
            AS coefficient_of_variation_pct

    FROM variability_metrics
)

SELECT
    customer_state,

    repeat_customer_count,

    ROUND(min_revenue::numeric, 2)
        AS min_revenue,

    ROUND(max_revenue::numeric, 2)
        AS max_revenue,

    ROUND(spending_range::numeric, 2)
        AS spending_range,

    ROUND(avg_revenue::numeric, 2)
        AS avg_revenue,

    ROUND(spending_stddev::numeric, 2)
        AS spending_stddev,

    ROUND(
        coefficient_of_variation_pct::numeric,
        2
    ) AS coefficient_of_variation_pct

FROM final_analysis

ORDER BY
    coefficient_of_variation_pct DESC;
