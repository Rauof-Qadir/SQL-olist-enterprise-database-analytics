
SELECT
    oi.product_id,
    c.category_name_english AS category,
    COUNT(*) AS units_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM public.order_items oi
INNER JOIN public.products p
    ON oi.product_id = p.product_id
LEFT JOIN public.categories c
    ON p.category_id = c.category_id
GROUP BY
    oi.product_id,
    c.category_name_english
ORDER BY units_sold DESC, product_revenue DESC
LIMIT 10;
