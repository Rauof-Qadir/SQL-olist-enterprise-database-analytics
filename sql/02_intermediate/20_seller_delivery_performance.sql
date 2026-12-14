
-- =====================================================
-- QUERY 20: SELLER DELIVERY PERFORMANCE
-- =====================================================

WITH seller_order_performance AS (

    SELECT
        s.seller_id,
        s.seller_state,

        o.order_id,

        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,

        SUM(oi.price) AS order_product_revenue,

        EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_purchase_timestamp
            )
        ) / 86400.0 AS delivery_days,

        CASE
            WHEN o.order_delivered_customer_date
                 > o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END AS is_late

    FROM public.sellers s

    INNER JOIN public.order_items oi
        ON s.seller_id = oi.seller_id

    INNER JOIN public.orders o
        ON oi.order_id = o.order_id

    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL

    GROUP BY
        s.seller_id,
        s.seller_state,
        o.order_id,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
),

seller_summary AS (

    SELECT
        seller_id,
        seller_state,

        COUNT(*) AS delivered_orders,

        SUM(is_late) AS late_orders,

        COUNT(*) - SUM(is_late) AS on_time_orders,

        ROUND(
            AVG(delivery_days)::numeric,
            2
        ) AS avg_delivery_days,

        ROUND(
            AVG(is_late::numeric) * 100,
            2
        ) AS late_delivery_percentage,

        ROUND(
            SUM(order_product_revenue)::numeric,
            2
        ) AS total_product_revenue

    FROM seller_order_performance

    GROUP BY
        seller_id,
        seller_state

    HAVING COUNT(*) >= 20
)

SELECT
    seller_id,
    seller_state,
    delivered_orders,
    on_time_orders,
    late_orders,
    avg_delivery_days,
    late_delivery_percentage,
    total_product_revenue,

    CASE
        WHEN late_delivery_percentage <= 5
            THEN 'Excellent'

        WHEN late_delivery_percentage <= 10
            THEN 'Good'

        WHEN late_delivery_percentage <= 20
            THEN 'Needs Improvement'

        ELSE 'Poor'
    END AS delivery_performance

FROM seller_summary

ORDER BY
    late_delivery_percentage ASC,
    delivered_orders DESC

LIMIT 50;
