SELECT
    'orders -> customers' AS relationship,
    COUNT(*) AS orphan_records
FROM public.orders o
LEFT JOIN public.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'products -> categories',
    COUNT(*)
FROM public.products p
LEFT JOIN public.categories c
    ON p.category_id = c.category_id
WHERE p.category_id IS NOT NULL
  AND c.category_id IS NULL

UNION ALL

SELECT
    'order_items -> orders',
    COUNT(*)
FROM public.order_items oi
LEFT JOIN public.orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'order_items -> products',
    COUNT(*)
FROM public.order_items oi
LEFT JOIN public.products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'order_items -> sellers',
    COUNT(*)
FROM public.order_items oi
LEFT JOIN public.sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'payments -> orders',
    COUNT(*)
FROM public.payments p
LEFT JOIN public.orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'reviews -> orders',
    COUNT(*)
FROM public.reviews r
LEFT JOIN public.orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;