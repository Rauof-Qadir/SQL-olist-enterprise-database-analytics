
-- =====================================================
-- QUERY 22: WORST PERFORMING SELLERS
-- =====================================================

WITH seller_order_performance AS (

    SELECT
        s.seller_id,
        s.seller_state,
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
        s.seller_state,
        o.order_id,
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
            AVG(is_late::numeric) * 100,
            2
        ) AS late_delivery_percentage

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
    late_delivery_percentage,

    CASE
        WHEN late_delivery_percentage > 20
            THEN 'Poor'
        ELSE 'Not Poor'
    END AS performance_status

FROM seller_summary

WHERE late_delivery_percentage > 20

ORDER BY
    late_delivery_percentage DESC,
    late_orders DESC;
