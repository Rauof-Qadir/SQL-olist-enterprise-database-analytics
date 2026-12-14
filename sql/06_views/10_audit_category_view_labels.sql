SELECT
    category_name,
    COUNT(*) AS rows_in_view,
    SUM(units_sold) AS units_sold,
    ROUND(SUM(total_revenue), 2) AS revenue
FROM public.vw_product_category_performance
GROUP BY category_name
ORDER BY category_name;