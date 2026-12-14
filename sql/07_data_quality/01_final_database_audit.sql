SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows
FROM public.customers

UNION ALL

SELECT 'sellers', COUNT(*) FROM public.sellers
UNION ALL
SELECT 'categories', COUNT(*) FROM public.categories
UNION ALL
SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL
SELECT 'products', COUNT(*) FROM public.products
UNION ALL
SELECT 'order_items', COUNT(*) FROM public.order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM public.payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM public.reviews

ORDER BY table_name;