
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(
        SUM(oi.price) * 100.0 /
        SUM(SUM(oi.price)) OVER (),
        2
    ) AS revenue_percentage
FROM public.orders o
INNER JOIN public.customers c
    ON o.customer_id = c.customer_id
INNER JOIN public.order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY product_revenue DESC
LIMIT 10;
