WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,

        MIN(o.order_purchase_timestamp)
            AS first_purchase_date,

        MAX(o.order_purchase_timestamp)
            AS last_purchase_date,

        COUNT(DISTINCT o.order_id)
            AS total_orders,

        COUNT(oi.order_id)
            AS total_items,

        SUM(oi.price)
            AS lifetime_revenue

    FROM public.customers c

    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id
)

SELECT
    customer_unique_id,

    first_purchase_date,

    last_purchase_date,

    total_orders,

    total_items,

    ROUND(lifetime_revenue, 2)
        AS lifetime_revenue,

    ROUND(
        lifetime_revenue / total_orders,
        2
    ) AS average_revenue_per_order,

    ROUND(
        EXTRACT(
            EPOCH FROM (
                last_purchase_date - first_purchase_date
            )
        ) / 86400.0,
        2
    ) AS customer_lifespan_days

FROM customer_metrics

ORDER BY
    lifetime_revenue DESC

LIMIT 100;