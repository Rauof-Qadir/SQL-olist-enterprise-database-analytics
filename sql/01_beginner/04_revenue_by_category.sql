
SELECT
    c.category_name_english AS category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue
FROM public.order_items oi
INNER JOIN public.products p
    ON oi.product_id = p.product_id
LEFT JOIN public.categories c
    ON p.category_id = c.category_id
GROUP BY c.category_name_english
ORDER BY product_revenue DESC NULLS LAST
LIMIT 10;
