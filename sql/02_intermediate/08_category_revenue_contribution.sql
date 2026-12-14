
WITH category_revenue AS (
    SELECT
        c.category_name_english AS category,
        COUNT(*) AS units_sold,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM public.order_items oi
    INNER JOIN public.products p
        ON oi.product_id = p.product_id
    LEFT JOIN public.categories c
        ON p.category_id = c.category_id
    GROUP BY c.category_name_english
)
SELECT
    category,
    units_sold,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(
        total_revenue * 100.0 /
        SUM(total_revenue) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM category_revenue
ORDER BY total_revenue DESC;
