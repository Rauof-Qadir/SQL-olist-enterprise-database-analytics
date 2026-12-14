SELECT
    SUM(total_payment_transactions) AS total_transactions,
    SUM(total_orders) AS payment_method_order_counts,
    SUM(total_installments) AS total_installments,
    ROUND(SUM(total_payment_value), 2) AS total_payment_value,
    ROUND(SUM(payment_value_percentage), 2) AS percentage_sum
FROM public.vw_payment_analytics;