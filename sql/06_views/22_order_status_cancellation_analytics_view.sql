CREATE OR REPLACE VIEW public.vw_order_status_cancellation_analytics AS

SELECT
    order_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS order_percentage,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NOT NULL
    ) AS orders_with_delivery_date,

    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'unavailable'
    ) AS unavailable_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
          AND order_delivered_customer_date IS NOT NULL
    ) AS canceled_orders_with_delivery_date,

    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
          AND order_delivered_customer_date IS NULL
    ) AS delivered_orders_missing_delivery_date

FROM public.orders

GROUP BY order_status;