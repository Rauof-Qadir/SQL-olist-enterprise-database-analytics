CREATE OR REPLACE VIEW public.vw_payment_method_performance AS

SELECT
    payment_type,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT order_id) AS unique_orders,

    SUM(payment_installments) AS total_installments,

    ROUND(SUM(payment_value), 2) AS total_payment_value,

    ROUND(AVG(payment_value), 2) AS average_transaction_value,

    ROUND(AVG(payment_installments), 2) AS average_installments,

    ROUND(
        SUM(payment_value) * 100.0 /
        SUM(SUM(payment_value)) OVER (),
        2
    ) AS overall_payment_percentage

FROM public.payments

GROUP BY payment_type;