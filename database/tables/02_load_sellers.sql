
BEGIN;

INSERT INTO public.sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    BTRIM(seller_id),
    BTRIM(seller_zip_code_prefix),
    BTRIM(seller_city),
    BTRIM(seller_state)
FROM staging.stg_sellers;

SELECT
    (SELECT COUNT(*) FROM staging.stg_sellers)
        AS staging_rows,
    (SELECT COUNT(*) FROM public.sellers)
        AS production_rows;
