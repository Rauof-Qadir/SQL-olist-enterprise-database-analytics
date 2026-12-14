
BEGIN;

INSERT INTO public.categories (
    category_name,
    category_name_english
)
SELECT
    source.category_name,
    translation.product_category_name_english
FROM (
    SELECT DISTINCT
        BTRIM(product_category_name) AS category_name
    FROM staging.stg_products
    WHERE NULLIF(BTRIM(product_category_name), '') IS NOT NULL
) AS source

LEFT JOIN staging.stg_category_translation AS translation
    ON source.category_name =
       BTRIM(translation.product_category_name);

SELECT
    (
        SELECT COUNT(DISTINCT BTRIM(product_category_name))
        FROM staging.stg_products
        WHERE NULLIF(BTRIM(product_category_name), '') IS NOT NULL
    ) AS source_categories,

    (
        SELECT COUNT(*)
        FROM public.categories
    ) AS production_categories,

    (
        SELECT COUNT(*)
        FROM public.categories
        WHERE category_name_english IS NULL
    ) AS untranslated_categories;
