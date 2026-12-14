SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date AS payment_month,

    p.payment_type,

    COUNT(*) AS total_payment_transactions,

    COUNT(DISTINCT p.order_id) AS unique_orders,

    SUM(p.payment_installments) AS total_installments,

    ROUND(
        SUM(p.payment_value),
        2
    ) AS total_payment_value,

    ROUND(
        AVG(p.payment_value),
        2
    ) AS average_payment_value,

    ROUND(
        AVG(p.payment_installments),
        2
    ) AS average_installments,

    ROUND(
        SUM(p.payment_value) * 100.0 /
        SUM(SUM(p.payment_value)) OVER (
            PARTITION BY DATE_TRUNC(
                'month',
                o.order_purchase_timestamp
            )
        ),
        2
    ) AS monthly_payment_contribution_percentage

FROM public.payments p

INNER JOIN public.orders o
    ON p.order_id = o.order_id

GROUP BY
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date,

    p.payment_type

ORDER BY
    payment_month,
    total_payment_value DESC;