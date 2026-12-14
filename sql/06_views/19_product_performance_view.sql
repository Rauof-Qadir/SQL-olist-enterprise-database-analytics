CREATE OR REPLACE VIEW public.vw_product_performance AS

WITH product_sales AS (
    SELECT
        oi.product_id,

        COUNT(*) AS units_sold,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        COUNT(DISTINCT o.customer_id)
            AS unique_customer_records,

        COUNT(DISTINCT c.customer_unique_id)
            AS unique_customers,

        SUM(oi.price) AS total_revenue,

        AVG(oi.price) AS average_selling_price,

        SUM(oi.freight_value) AS total_freight_value

    FROM public.order_items oi

    JOIN public.orders o
        ON oi.order_id = o.order_id

    JOIN public.customers c
        ON o.customer_id = c.customer_id

    GROUP BY oi.product_id
)

SELECT
    p.product_id,

    COALESCE(
        cat.category_name_english,
        cat.category_name,
        'Unclassified'
    ) AS category_name,

    COALESCE(ps.units_sold, 0) AS units_sold,

    COALESCE(ps.total_orders, 0) AS total_orders,

    COALESCE(
        ps.unique_customer_records, 0
    ) AS unique_customer_records,

    COALESCE(
        ps.unique_customers, 0
    ) AS unique_customers,

    ROUND(
        COALESCE(ps.total_revenue, 0)::numeric,
        2
    ) AS total_revenue,

    ROUND(
        COALESCE(ps.average_selling_price, 0)::numeric,
        2
    ) AS average_selling_price,

    ROUND(
        COALESCE(ps.total_freight_value, 0)::numeric,
        2
    ) AS total_freight_value,

    ROUND(
        COALESCE(ps.total_revenue, 0) * 100.0 /
        NULLIF(
            SUM(COALESCE(ps.total_revenue, 0))
                OVER (),
            0
        ),
        2
    ) AS revenue_contribution_percentage

FROM public.products p

LEFT JOIN product_sales ps
    ON p.product_id = ps.product_id

LEFT JOIN public.categories cat
    ON p.category_id = cat.category_id;