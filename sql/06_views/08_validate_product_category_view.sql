
SELECT
    SUM(units_sold) AS category_units,

    ROUND(
        SUM(total_revenue)::numeric,
        2
    ) AS category_revenue,

    COUNT(*) AS total_categories,

    SUM(unique_customers) AS category_customer_counts

FROM public.vw_product_category_performance;
