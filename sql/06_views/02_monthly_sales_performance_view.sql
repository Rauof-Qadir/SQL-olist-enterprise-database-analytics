
-- =====================================================
-- VIEW 01: MONTHLY SALES PERFORMANCE
-- =====================================================

CREATE OR REPLACE VIEW public.vw_monthly_sales_performance AS

WITH monthly_orders AS (
    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date AS sales_month,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id) AS unique_customers

    FROM public.orders

    GROUP BY 1
),

monthly_items AS (
    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS sales_month,

        COUNT(*) AS total_order_items,

        SUM(oi.price) AS total_product_revenue

    FROM public.orders o

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY 1
)

SELECT
    mo.sales_month,

    mo.total_orders,

    COALESCE(mi.total_order_items, 0)
        AS total_order_items,

    ROUND(
        COALESCE(mi.total_product_revenue, 0)::numeric,
        2
    ) AS total_product_revenue,

    ROUND(
        (
            COALESCE(mi.total_product_revenue, 0) /
            NULLIF(mi.total_order_items, 0)
        )::numeric,
        2
    ) AS average_item_value,

    ROUND(
        (
            COALESCE(mi.total_product_revenue, 0) /
            NULLIF(mo.total_orders, 0)
        )::numeric,
        2
    ) AS revenue_per_order,

    mo.unique_customers

FROM monthly_orders mo

LEFT JOIN monthly_items mi
    ON mo.sales_month = mi.sales_month;
