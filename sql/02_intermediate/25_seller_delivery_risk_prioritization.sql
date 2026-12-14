
-- =====================================================
-- QUERY 23: SELLER DELIVERY RISK PRIORITIZATION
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
),

seller_risk AS (

    SELECT
        *,

        CASE
            WHEN late_delivery_percentage > 20
                 AND late_orders >= 50
                THEN 'Critical Risk'

            WHEN late_delivery_percentage > 20
                 AND late_orders >= 20
                THEN 'High Risk'

            WHEN late_delivery_percentage > 20
                THEN 'Moderate Risk'

            WHEN late_delivery_percentage > 10
                THEN 'Watchlist'

            ELSE 'Low Risk'
        END AS risk_category

    FROM seller_summary
)

SELECT
    seller_id,
    seller_state,
    delivered_orders,
    late_orders,
    late_delivery_percentage,
    risk_category

FROM seller_risk

ORDER BY
    late_orders DESC,
    late_delivery_percentage DESC

LIMIT 50;
