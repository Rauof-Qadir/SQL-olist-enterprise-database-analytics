
-- =====================================================
-- QUERY 30: MONTH-OVER-MONTH DELIVERY PERFORMANCE CHANGE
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

monthly_comparison AS (

    SELECT
        *,

        LAG(late_delivery_rate) OVER (
            ORDER BY purchase_month
        ) AS previous_month_late_rate,

        LAG(total_delivered_orders) OVER (
            ORDER BY purchase_month
        ) AS previous_month_orders

    FROM monthly_delivery
)

SELECT
    purchase_month,

    total_delivered_orders,

    late_orders,

    late_delivery_rate,

    previous_month_late_rate,

    ROUND(
        late_delivery_rate - previous_month_late_rate,
        2
    ) AS rate_change_percentage_points,

    ROUND(
        (
            late_delivery_rate - previous_month_late_rate
        ) * 100.0 / NULLIF(previous_month_late_rate, 0),
        2
    ) AS rate_change_percentage

FROM monthly_comparison

ORDER BY purchase_month;
