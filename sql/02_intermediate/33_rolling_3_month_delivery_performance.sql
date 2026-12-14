
-- =====================================================
-- QUERY 31: ROLLING 3-MONTH DELIVERY PERFORMANCE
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

rolling_analysis AS (

    SELECT
        purchase_month,

        total_delivered_orders,

        late_orders,

        late_delivery_rate,

        ROUND(
            AVG(late_delivery_rate) OVER (
                ORDER BY purchase_month
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ),
            2
        ) AS rolling_3_month_avg_late_rate,

        SUM(late_orders) OVER (
            ORDER BY purchase_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3_month_late_orders

    FROM monthly_delivery
)

SELECT *
FROM rolling_analysis
ORDER BY purchase_month;
