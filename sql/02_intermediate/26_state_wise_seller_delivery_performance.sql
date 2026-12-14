
-- =====================================================
-- QUERY 24: STATE-WISE SELLER DELIVERY PERFORMANCE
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

state_order_summary AS (

    SELECT
        seller_state,

        COUNT(*) AS total_delivered_orders,

        SUM(is_late) AS total_late_orders,

        ROUND(
            AVG(is_late::numeric) * 100,
            2
        ) AS overall_late_delivery_rate

    FROM seller_order_performance

    GROUP BY seller_state
),

state_seller_summary AS (

    SELECT
        seller_state,

        COUNT(*) AS eligible_sellers,

        COUNT(*) FILTER (
            WHERE late_delivery_percentage > 20
        ) AS poor_sellers,

        COUNT(*) FILTER (
            WHERE late_delivery_percentage > 10
              AND late_delivery_percentage <= 20
        ) AS watchlist_sellers,

        COUNT(*) FILTER (
            WHERE late_delivery_percentage <= 10
        ) AS low_risk_sellers,

        ROUND(
            AVG(late_delivery_percentage),
            2
        ) AS average_seller_late_rate

    FROM seller_summary

    GROUP BY seller_state
)

SELECT
    o.seller_state,

    s.eligible_sellers,

    o.total_delivered_orders,

    o.total_late_orders,

    o.overall_late_delivery_rate,

    s.average_seller_late_rate,

    s.poor_sellers,

    s.watchlist_sellers,

    s.low_risk_sellers

FROM state_order_summary o

INNER JOIN state_seller_summary s
    ON o.seller_state = s.seller_state

ORDER BY
    o.overall_late_delivery_rate DESC;
