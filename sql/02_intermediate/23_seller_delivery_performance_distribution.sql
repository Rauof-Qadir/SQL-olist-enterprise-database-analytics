
-- =====================================================
-- QUERY 21: SELLER DELIVERY PERFORMANCE DISTRIBUTION
-- =====================================================

WITH seller_order_performance AS (

    SELECT
        s.seller_id,
        o.order_id,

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
        o.order_id,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
),

seller_summary AS (

    SELECT
        seller_id,
        COUNT(*) AS delivered_orders,

        SUM(is_late) AS late_orders,

        ROUND(
            AVG(is_late::numeric) * 100,
            2
        ) AS late_delivery_percentage

    FROM seller_order_performance

    GROUP BY seller_id

    HAVING COUNT(*) >= 20
),

classified_sellers AS (

    SELECT
        seller_id,
        delivered_orders,
        late_orders,
        late_delivery_percentage,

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
)

SELECT
    delivery_performance,

    COUNT(*) AS total_sellers,

    SUM(delivered_orders) AS total_delivered_orders,

    SUM(late_orders) AS total_late_orders,

    ROUND(
        AVG(late_delivery_percentage),
        2
    ) AS avg_seller_late_rate

FROM classified_sellers

GROUP BY delivery_performance

ORDER BY
    avg_seller_late_rate;
