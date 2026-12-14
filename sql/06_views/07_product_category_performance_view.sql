
-- =====================================================
-- VIEW 03: PRODUCT CATEGORY PERFORMANCE
-- =====================================================

CREATE OR REPLACE VIEW public.vw_product_category_performance AS

WITH category_sales AS (

    SELECT
        COALESCE(
            cat.category_name_english,
            cat.category_name,
            'Unclassified'
        ) AS category_name,

        COUNT(*) AS units_sold,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        COUNT(DISTINCT c.customer_unique_id)
            AS unique_customers,

        SUM(oi.price) AS total_revenue,

        AVG(oi.price) AS average_item_price

    FROM public.order_items oi

    JOIN public.orders o
        ON oi.order_id = o.order_id

    JOIN public.customers c
        ON o.customer_id = c.customer_id

    JOIN public.products p
        ON oi.product_id = p.product_id

    LEFT JOIN public.categories cat
        ON p.category_id = cat.category_id

    GROUP BY 1
),

revenue_totals AS (

    SELECT
        SUM(total_revenue) AS national_revenue
    FROM category_sales
)

SELECT
    cs.category_name,

    cs.units_sold,

    cs.total_orders,

    cs.unique_customers,

    ROUND(cs.total_revenue::numeric, 2)
        AS total_revenue,

    ROUND(cs.average_item_price::numeric, 2)
        AS average_item_price,

    ROUND(
        (
            cs.total_revenue /
            NULLIF(rt.national_revenue, 0) * 100
        )::numeric,
        2
    ) AS revenue_contribution_pct

FROM category_sales cs

CROSS JOIN revenue_totals rt;
