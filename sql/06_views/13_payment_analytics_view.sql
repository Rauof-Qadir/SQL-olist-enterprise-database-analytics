CREATE OR REPLACE VIEW public.vw_payment_analytics AS

SELECT
    payment_type,

    COUNT(*) AS total_payment_transactions,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(payment_installments) AS total_installments,

    ROUND(
        SUM(payment_value)::numeric,
        2
    ) AS total_payment_value,

    ROUND(
        AVG(payment_value)::numeric,
        2
    ) AS average_payment_value,

    ROUND(
        AVG(payment_installments)::numeric,
        2
    ) AS average_installments,

    ROUND(
        100.0 * SUM(payment_value) /
        NULLIF(
            SUM(SUM(payment_value)) OVER (),
            0
        ),
        2
    ) AS payment_value_percentage

FROM public.payments

GROUP BY payment_type;