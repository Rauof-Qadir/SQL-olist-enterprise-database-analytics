
BEGIN;

INSERT INTO public.payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    BTRIM(order_id),
    BTRIM(payment_sequential)::integer,
    BTRIM(payment_type),
    BTRIM(payment_installments)::integer,
    BTRIM(payment_value)::numeric
FROM staging.stg_payments;

SELECT
    (SELECT COUNT(*) FROM staging.stg_payments)
        AS staging_rows,
    (SELECT COUNT(*) FROM public.payments)
        AS production_rows;
