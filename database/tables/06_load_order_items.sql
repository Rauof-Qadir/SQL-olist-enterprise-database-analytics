
BEGIN;

INSERT INTO public.order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    BTRIM(order_id),
    BTRIM(order_item_id)::integer,
    BTRIM(product_id),
    BTRIM(seller_id),
    NULLIF(BTRIM(shipping_limit_date), '')::timestamp,
    NULLIF(BTRIM(price), '')::numeric,
    NULLIF(BTRIM(freight_value), '')::numeric
FROM staging.stg_order_items;

SELECT
    (SELECT COUNT(*) FROM staging.stg_order_items)
        AS staging_rows,
    (SELECT COUNT(*) FROM public.order_items)
        AS production_rows;
