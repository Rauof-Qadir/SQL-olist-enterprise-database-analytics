CREATE OR REPLACE VIEW public.vw_seller_performance AS

WITH seller_sales AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(*) AS total_items_sold,
        SUM(oi.price) AS total_product_revenue,
        AVG(oi.price) AS average_item_price
    FROM public.order_items oi
    GROUP BY oi.seller_id
),

seller_order_delivery AS (
    SELECT
        oi.seller_id,
        o.order_id,
        o.order_status,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,

        CASE
            WHEN o.order_status = 'delivered'
             AND o.order_delivered_customer_date IS NOT NULL
             AND o.order_estimated_delivery_date IS NOT NULL
             AND o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END AS is_late_delivery,

        CASE
            WHEN o.order_status = 'delivered'
             AND o.order_purchase_timestamp IS NOT NULL
             AND o.order_delivered_customer_date IS NOT NULL
            THEN EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400.0
        END AS delivery_days

    FROM public.order_items oi
    INNER JOIN public.orders o
        ON oi.order_id = o.order_id
    GROUP BY
        oi.seller_id,
        o.order_id,
        o.order_status,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
),

seller_delivery AS (
    SELECT
        seller_id,
        COUNT(*) AS seller_orders,
        COUNT(*) FILTER (
            WHERE order_status = 'delivered'
        ) AS delivered_orders,
        COUNT(*) FILTER (
            WHERE is_late_delivery = 1
        ) AS late_delivered_orders,
        ROUND(
            AVG(delivery_days)::numeric,
            2
        ) AS average_delivery_days
    FROM seller_order_delivery
    GROUP BY seller_id
)

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,

    COALESCE(ss.total_orders, 0) AS total_orders,
    COALESCE(ss.total_items_sold, 0) AS total_items_sold,

    ROUND(
        COALESCE(ss.total_product_revenue, 0)::numeric,
        2
    ) AS total_product_revenue,

    ROUND(
        ss.average_item_price::numeric,
        2
    ) AS average_item_price,

    COALESCE(sd.delivered_orders, 0) AS delivered_orders,
    COALESCE(sd.late_delivered_orders, 0) AS late_delivered_orders,

    ROUND(
        100.0 * sd.late_delivered_orders /
        NULLIF(sd.delivered_orders, 0),
        2
    ) AS late_delivery_percentage,

    sd.average_delivery_days

FROM public.sellers s
LEFT JOIN seller_sales ss
    ON s.seller_id = ss.seller_id
LEFT JOIN seller_delivery sd
    ON s.seller_id = sd.seller_id;