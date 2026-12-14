
-- =====================================================
-- QUERY 26: TOP 20 MOST DELAYED ORDERS
-- =====================================================

SELECT
    o.order_id,

    c.customer_state,

    o.order_purchase_timestamp::date
        AS purchase_date,

    o.order_estimated_delivery_date::date
        AS estimated_delivery_date,

    o.order_delivered_customer_date::date
        AS actual_delivery_date,

    (
        o.order_delivered_customer_date::date
        - o.order_estimated_delivery_date::date
    ) AS delay_days,

    ROUND(
        EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_purchase_timestamp
            )
        ) / 86400,
        2
    ) AS total_delivery_days

FROM public.orders o

INNER JOIN public.customers c
    ON o.customer_id = c.customer_id

WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
    AND o.order_delivered_customer_date::date
        > o.order_estimated_delivery_date::date

ORDER BY
    delay_days DESC,
    total_delivery_days DESC

LIMIT 20;
