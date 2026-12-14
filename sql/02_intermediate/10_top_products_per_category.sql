
WITH product_revenue AS (
    SELECT
        COALESCE(
            c.category_name_english,
            'Unclassified'
        ) AS category,
        oi.product_id,
        COUNT(*) AS units_sold,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM public.order_items oi
    INNER JOIN public.products p
        ON oi.product_id = p.product_id
    LEFT JOIN public.categories c
        ON p.category_id = c.category_id
    GROUP BY
        COALESCE(
            c.category_name_english,
            'Unclassified'
        ),
        oi.product_id
),
product_ranking AS (
    SELECT
        category,
        product_id,
        units_sold,
        total_orders,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_revenue DESC, product_id
        ) AS product_rank
    FROM product_revenue
)
SELECT
    category,
    product_id,
    units_sold,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,
    product_rank
FROM product_ranking
WHERE product_rank <= 3
ORDER BY category, product_rank;
