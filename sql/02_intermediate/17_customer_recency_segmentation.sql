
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
        MAX(order_purchase_timestamp)::date AS reference_date
    FROM public.orders
),
customer_recency AS (
    SELECT
        cp.customer_unique_id,
        (
            ad.reference_date -
            cp.last_purchase_date::date
        ) AS recency_days,
        cp.total_orders,
        cp.total_spending
    FROM customer_last_purchase cp
    CROSS JOIN analysis_date ad
),
customer_segments AS (
    SELECT
        customer_unique_id,
        recency_days,
        total_orders,
        total_spending,
        CASE
            WHEN recency_days <= 30
                THEN 'Active'
            WHEN recency_days <= 90
                THEN 'Recent'
            WHEN recency_days <= 180
                THEN 'At Risk'
            ELSE 'Inactive'
        END AS customer_segment
    FROM customer_recency
)
SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(
        AVG(recency_days),
        2
    ) AS average_recency_days,
    ROUND(
        AVG(total_spending),
        2
    ) AS average_customer_spending,
    ROUND(
        SUM(total_spending),
        2
    ) AS segment_revenue
FROM customer_segments
GROUP BY customer_segment
ORDER BY
    CASE customer_segment
        WHEN 'Active' THEN 1
        WHEN 'Recent' THEN 2
        WHEN 'At Risk' THEN 3
        ELSE 4
    END;
