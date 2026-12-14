
-- =====================================================
-- QUERY 27: SEVERE DELAY DELIVERY DATE CLUSTERS
-- =====================================================

WITH delayed_orders AS (

    SELECT
        order_id,

        order_delivered_customer_date::date
            AS actual_delivery_date,

        order_estimated_delivery_date::date
            AS estimated_delivery_date,

        (
            order_delivered_customer_date::date
            - order_estimated_delivery_date::date
        ) AS delay_days

    FROM public.orders

    WHERE
        order_status = 'delivered'
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL
),

severe_delays AS (

    SELECT *
    FROM delayed_orders
    WHERE delay_days >= 15
)

SELECT
    actual_delivery_date,

    COUNT(*) AS delayed_orders,

    ROUND(
        AVG(delay_days::numeric),
        2
    ) AS average_delay_days,

    MAX(delay_days) AS maximum_delay_days,

    MIN(estimated_delivery_date) AS earliest_estimated_date,

    MAX(estimated_delivery_date) AS latest_estimated_date

FROM severe_delays

GROUP BY actual_delivery_date

ORDER BY
    delayed_orders DESC,
    average_delay_days DESC

LIMIT 20;
