
-- =====================================================
-- QUERY 34: RELIABLE MONTHLY DELIVERY RANKING
-- Minimum sample size: 500 delivered orders
-- =====================================================

WITH monthly_delivery AS (

    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date AS purchase_month,

        COUNT(*) AS total_delivered_orders,

        COUNT(*) FILTER (
            WHERE order_delivered_customer_date::date
                  > order_estimated_delivery_date::date
        ) AS late_orders,

        ROUND(
            COUNT(*) FILTER (
                WHERE order_delivered_customer_date::date
                      > order_estimated_delivery_date::date
            ) * 100.0 / COUNT(*),
            2
        ) AS late_delivery_rate

    FROM public.orders

    WHERE
        order_status = 'delivered'
        AND order_purchase_timestamp IS NOT NULL
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL

    GROUP BY
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date
),

eligible_months AS (

    SELECT *
    FROM monthly_delivery
    WHERE total_delivered_orders >= 500

)

SELECT
    purchase_month,
    total_delivered_orders,
    late_orders,
    late_delivery_rate,

    RANK() OVER (
        ORDER BY late_delivery_rate DESC
    ) AS worst_performance_rank,

    CASE
        WHEN late_delivery_rate >= 10
            THEN 'Critical'

        WHEN late_delivery_rate >= 5
            THEN 'Needs Improvement'

        WHEN late_delivery_rate >= 2
            THEN 'Moderate'

        ELSE 'Good'
    END AS performance_category

FROM eligible_months

ORDER BY worst_performance_rank;
