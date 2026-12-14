
-- =====================================================
-- QUERY 32: WEIGHTED ROLLING 3-MONTH DELIVERY RATE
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
        ) AS late_orders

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

rolling_analysis AS (

    SELECT
        purchase_month,

        total_delivered_orders,

        late_orders,

        SUM(total_delivered_orders) OVER (
            ORDER BY purchase_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3_month_orders,

        SUM(late_orders) OVER (
            ORDER BY purchase_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3_month_late_orders

    FROM monthly_delivery
)

SELECT
    purchase_month,

    total_delivered_orders,

    late_orders,

    rolling_3_month_orders,

    rolling_3_month_late_orders,

    ROUND(
        rolling_3_month_late_orders * 100.0
        / NULLIF(rolling_3_month_orders, 0),
        2
    ) AS weighted_rolling_3_month_late_rate

FROM rolling_analysis

ORDER BY purchase_month;
