
WITH category_revenue AS (
    SELECT
        COALESCE(
            c.category_name_english,
            'Unclassified'
        ) AS category,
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
        )
),
category_rankings AS (
    SELECT
        category,
        total_revenue,

        ROW_NUMBER() OVER (
            ORDER BY total_revenue DESC
        ) AS row_number_rank,

        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS rank_position,

        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS dense_rank_position

    FROM category_revenue
)
SELECT
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    row_number_rank,
    rank_position,
    dense_rank_position
FROM category_rankings
ORDER BY total_revenue DESC;
