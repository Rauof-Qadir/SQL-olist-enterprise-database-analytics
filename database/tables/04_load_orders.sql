
BEGIN;

INSERT INTO public.orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    BTRIM(order_id),
    BTRIM(customer_id),
    BTRIM(order_status),
    NULLIF(BTRIM(order_purchase_timestamp), '')::timestamp,
    NULLIF(BTRIM(order_approved_at), '')::timestamp,
    NULLIF(BTRIM(order_delivered_carrier_date), '')::timestamp,
    NULLIF(BTRIM(order_delivered_customer_date), '')::timestamp,
    NULLIF(BTRIM(order_estimated_delivery_date), '')::timestamp
FROM staging.stg_orders;

SELECT
    (SELECT COUNT(*) FROM staging.stg_orders) AS staging_rows,
    (SELECT COUNT(*) FROM public.orders) AS production_rows;
