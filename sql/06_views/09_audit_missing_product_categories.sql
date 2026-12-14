SELECT
    c.category_id,
    COALESCE(
        c.category_name_english,
        c.category_name
    ) AS category_name,
    COUNT(p.product_id) AS total_products
FROM public.categories c
LEFT JOIN public.products p
    ON c.category_id = p.category_id
GROUP BY
    c.category_id,
    c.category_name_english,
    c.category_name
ORDER BY
    total_products,
    category_name;