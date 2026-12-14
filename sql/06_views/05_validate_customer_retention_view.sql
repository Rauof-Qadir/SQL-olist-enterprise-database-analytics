
-- Compare source customer populations
-- against the new analytical view

SELECT
    'Orders Dataset' AS source_name,
    COUNT(DISTINCT c.customer_unique_id)
        AS unique_customers
FROM public.customers c
JOIN public.orders o
    ON c.customer_id = o.customer_id

UNION ALL

SELECT
    'Orders With Items',
    COUNT(DISTINCT c.customer_unique_id)
FROM public.customers c
JOIN public.orders o
    ON c.customer_id = o.customer_id
JOIN public.order_items oi
    ON o.order_id = oi.order_id

UNION ALL

SELECT
    'New Customer View',
    COUNT(*)
FROM public.vw_customer_purchase_retention;
