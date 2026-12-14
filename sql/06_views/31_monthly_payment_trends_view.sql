CREATE OR REPLACE VIEW public.vw_monthly_payment_trends AS

WITH payment_base AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS payment_month,

        p.payment_type,
        p.order_id,
        p.payment_installments,
        p.payment_value

    FROM public.payments p

    INNER JOIN public.orders o
        ON p.order_id = o.order_id
),

monthly_payment AS (

    SELECT
        payment_month,
        payment_type,

        COUNT(*) AS total_payment_transactions,

        COUNT(DISTINCT order_id) AS unique_orders,

        SUM(payment_installments) AS total_installments,

        ROUND(SUM(payment_value), 2)
            AS total_payment_value,

        ROUND(AVG(payment_value), 2)
            AS average_payment_value,

        ROUND(AVG(payment_installments), 2)
            AS average_installments

    FROM payment_base

    GROUP BY
        payment_month,
        payment_type
)

SELECT
    *,

    ROUND(
        total_payment_value * 100.0 /
        NULLIF(
            SUM(total_payment_value) OVER (
                PARTITION BY payment_month
            ),
            0
        ),
        2
    ) AS monthly_payment_contribution_percentage

FROM monthly_payment;