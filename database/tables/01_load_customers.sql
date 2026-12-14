
BEGIN;

INSERT INTO public.customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    BTRIM(customer_id),
    BTRIM(customer_unique_id),
    BTRIM(customer_zip_code_prefix),
    BTRIM(customer_city),
    BTRIM(customer_state)
FROM staging.stg_customers;

-- Verify source and destination counts
SELECT
    (SELECT COUNT(*) FROM staging.stg_customers)
        AS staging_rows,
    (SELECT COUNT(*) FROM public.customers)
        AS production_rows;

-- If validation is correct, commit.
-- Otherwise, execute ROLLBACK instead.
COMMIT;
