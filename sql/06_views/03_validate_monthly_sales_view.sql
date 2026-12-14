
SELECT
    SUM(total_orders) AS monthly_orders,
    SUM(total_order_items) AS monthly_items,

    ROUND(
        SUM(total_product_revenue)::numeric,
        2
    ) AS monthly_revenue,

    COUNT(*) AS months_covered

FROM public.vw_monthly_sales_performance;
