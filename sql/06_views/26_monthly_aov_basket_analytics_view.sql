CREATE OR REPLACE VIEW public.vw_monthly_aov_basket_analytics AS

SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date AS order_month,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS total_order_items,

    ROUND(
        SUM(oi.price) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0),
        2
    ) AS average_product_revenue_per_order,

    ROUND(
        SUM(oi.price + oi.freight_value) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0),
        2
    ) AS average_combined_value_per_order,

    ROUND(
        COUNT(*)::numeric /
        NULLIF(COUNT(DISTINCT oi.order_id), 0),
        2
    ) AS average_items_per_order,

    ROUND(
        AVG(oi.price),
        2
    ) AS average_item_price,

    ROUND(
        SUM(oi.freight_value) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0),
        2
    ) AS average_freight_per_order,

    ROUND(
        SUM(oi.freight_value) * 100.0 /
        NULLIF(SUM(oi.price), 0),
        2
    ) AS freight_to_product_revenue_percentage

FROM public.orders o

INNER JOIN public.order_items oi
    ON o.order_id = oi.order_id

GROUP BY 1;