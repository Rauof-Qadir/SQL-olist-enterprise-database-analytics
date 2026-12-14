
WITH customer_last_purchase AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_spending
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
analysis_date AS (
    SELECT
        MAX(order_purchase_timestamp) AS reference_date
    FROM public.orders
)
SELECT
    cp.customer_unique_id,
    cp.last_purchase_date,
    ad.reference_date,
    (
        ad.reference_date::date -
        cp.last_purchase_date::date
    ) AS recency_days,
    cp.total_orders,
    ROUND(cp.total_spending, 2) AS total_spending
FROM customer_last_purchase cp
CROSS JOIN analysis_date ad
ORDER BY recency_days DESC
LIMIT 50;
