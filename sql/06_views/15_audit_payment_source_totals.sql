SELECT
    COUNT(*) AS source_transactions,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(payment_installments) AS source_installments,
    ROUND(SUM(payment_value), 2) AS source_payment_value,
    COUNT(*) FILTER (
        WHERE payment_type = 'not_defined'
    ) AS undefined_payment_records
FROM public.payments;