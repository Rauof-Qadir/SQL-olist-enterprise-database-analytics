SELECT
    SUM(total_orders) AS seller_order_counts,
    SUM(total_items_sold) AS seller_units_sold,
    ROUND(SUM(total_product_revenue), 2) AS seller_revenue,
    SUM(delivered_orders) AS delivered_orders,
    SUM(late_delivered_orders) AS late_delivered_orders
FROM public.vw_seller_performance;