EXPLAIN (ANALYZE, BUFFERS, VERBOSE)

SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::date AS order_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(oi.order_id) AS total_items,

    ROUND(SUM(oi.price), 2) AS product_revenue

FROM public.orders o

INNER JOIN public.order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_purchase_timestamp >= '2018-01-01'
  AND o.order_purchase_timestamp < '2018-07-01'

GROUP BY 1

ORDER BY 1;