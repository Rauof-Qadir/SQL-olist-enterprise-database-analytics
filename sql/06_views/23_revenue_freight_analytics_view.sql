CREATE OR REPLACE VIEW public.vw_revenue_freight_analytics AS

SELECT
    COUNT(*) AS total_order_items,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(price), 2) AS total_product_revenue,

    ROUND(SUM(freight_value), 2) AS total_freight_value,

    ROUND(
        SUM(price + freight_value),
        2
    ) AS total_customer_item_value,

    ROUND(AVG(price), 2) AS average_product_price,

    ROUND(AVG(freight_value), 2) AS average_freight_value,

    ROUND(
        SUM(freight_value) * 100.0 /
        NULLIF(SUM(price), 0),
        2
    ) AS freight_to_product_revenue_percentage,

    ROUND(
        SUM(freight_value) * 100.0 /
        NULLIF(SUM(price + freight_value), 0),
        2
    ) AS freight_share_of_combined_value

FROM public.order_items;