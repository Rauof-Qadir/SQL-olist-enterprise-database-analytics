
SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date
        AS order_month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders
FROM public.orders
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY order_month;
