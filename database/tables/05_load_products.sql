
BEGIN;

INSERT INTO public.products (
    product_id,
    category_id,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    BTRIM(p.product_id),
    c.category_id,
    NULLIF(BTRIM(p.product_name_lenght), '')::integer,
    NULLIF(BTRIM(p.product_description_lenght), '')::integer,
    NULLIF(BTRIM(p.product_photos_qty), '')::integer,
    NULLIF(BTRIM(p.product_weight_g), '')::numeric,
    NULLIF(BTRIM(p.product_length_cm), '')::numeric,
    NULLIF(BTRIM(p.product_height_cm), '')::numeric,
    NULLIF(BTRIM(p.product_width_cm), '')::numeric
FROM staging.stg_products p
LEFT JOIN public.categories c
    ON BTRIM(p.product_category_name) = c.category_name;

SELECT
    (SELECT COUNT(*) FROM staging.stg_products) AS staging_rows,
    (SELECT COUNT(*) FROM public.products) AS production_rows,
    (SELECT COUNT(*) FROM public.products WHERE category_id IS NULL)
        AS products_without_category;
