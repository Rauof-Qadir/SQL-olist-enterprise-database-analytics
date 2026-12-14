
-- =====================================================
-- QUERY 33: MONTHLY DELIVERY PERFORMANCE RANKING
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
)

SELECT
    purchase_month,

    total_delivered_orders,

    late_orders,

    late_delivery_rate,

    RANK() OVER (
        ORDER BY late_delivery_rate DESC
    ) AS worst_performance_rank,

    DENSE_RANK() OVER (
        ORDER BY late_delivery_rate DESC
    ) AS dense_worst_rank,

    ROW_NUMBER() OVER (
        ORDER BY late_delivery_rate DESC, purchase_month
    ) AS unique_month_rank

FROM monthly_delivery

ORDER BY worst_performance_rank;
