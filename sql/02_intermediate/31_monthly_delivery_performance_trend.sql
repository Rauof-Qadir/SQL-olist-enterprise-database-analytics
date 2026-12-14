
-- =====================================================
-- QUERY 29: MONTHLY DELIVERY PERFORMANCE TREND
-- =====================================================

WITH delivery_analysis AS (

    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date AS purchase_month,

        (
            order_delivered_customer_date::date
            - order_estimated_delivery_date::date
        ) AS delay_days

    FROM public.orders

    WHERE
        order_status = 'delivered'
        AND order_purchase_timestamp IS NOT NULL
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL
)

SELECT
    purchase_month,

    COUNT(*) AS total_delivered_orders,

    COUNT(*) FILTER (
        WHERE delay_days <= 0
    ) AS early_on_time_orders,

    COUNT(*) FILTER (
        WHERE delay_days > 0
    ) AS late_orders,

    ROUND(
        COUNT(*) FILTER (
            WHERE delay_days > 0
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage,

    ROUND(
        AVG(delay_days::numeric) FILTER (
            WHERE delay_days > 0
        ),
        2
    ) AS average_late_days,

    MAX(delay_days) FILTER (
        WHERE delay_days > 0
    ) AS maximum_delay_days

FROM delivery_analysis

GROUP BY purchase_month

ORDER BY purchase_month;
