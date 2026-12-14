
-- =====================================================
-- QUERY 28: MONTHLY SEVERE DELIVERY ANALYSIS
-- =====================================================

WITH delivery_analysis AS (

    SELECT
        order_id,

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
),

monthly_summary AS (

    SELECT
        purchase_month,

        COUNT(*) AS total_delivered_orders,

        COUNT(*) FILTER (
            WHERE delay_days >= 15
        ) AS severe_delayed_orders,

        COUNT(*) FILTER (
            WHERE delay_days > 0
        ) AS all_late_orders,

        ROUND(
            COUNT(*) FILTER (
                WHERE delay_days >= 15
            ) * 100.0 / COUNT(*),
            2
        ) AS severe_delay_percentage,

        ROUND(
            AVG(delay_days) FILTER (
                WHERE delay_days >= 15
            ),
            2
        ) AS average_severe_delay_days,

        MAX(delay_days) AS maximum_delay_days

    FROM delivery_analysis

    GROUP BY purchase_month
)

SELECT *
FROM monthly_summary

ORDER BY severe_delay_percentage DESC;
