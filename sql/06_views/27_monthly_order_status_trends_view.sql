SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )::date AS order_month,

    order_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY DATE_TRUNC(
                'month',
                order_purchase_timestamp
            )::date
        ),
        2
    ) AS status_percentage

FROM public.orders

GROUP BY
    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )::date,
    order_status

ORDER BY
    order_month,
    total_orders DESC;