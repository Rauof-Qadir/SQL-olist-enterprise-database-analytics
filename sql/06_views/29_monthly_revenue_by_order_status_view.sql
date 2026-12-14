SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date AS order_month,

    o.order_status,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(oi.order_id) AS total_order_items,

    ROUND(
        COALESCE(SUM(oi.price), 0),
        2
    ) AS product_revenue,

    ROUND(
        COALESCE(SUM(oi.freight_value), 0),
        2
    ) AS freight_value,

    ROUND(
        COALESCE(SUM(oi.price + oi.freight_value), 0),
        2
    ) AS combined_value

FROM public.orders o

LEFT JOIN public.order_items oi
    ON o.order_id = oi.order_id

GROUP BY
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date,
    o.order_status

ORDER BY
    order_month,
    product_revenue DESC;