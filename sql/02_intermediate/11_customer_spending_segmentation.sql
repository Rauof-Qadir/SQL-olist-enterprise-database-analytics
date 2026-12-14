
WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_spending
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
customer_segments AS (
    SELECT
        customer_unique_id,
        total_orders,
        total_spending,
        CASE
            WHEN total_spending >= 1000
                THEN 'High Value'
            WHEN total_spending >= 300
                THEN 'Medium Value'
            ELSE 'Low Value'
        END AS customer_segment
    FROM customer_spending
)
SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(
        AVG(total_spending),
        2
    ) AS average_customer_spending,
    ROUND(
        SUM(total_spending),
        2
    ) AS segment_revenue,
    ROUND(
        SUM(total_spending) * 100.0 /
        SUM(SUM(total_spending)) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM customer_segments
GROUP BY customer_segment
ORDER BY segment_revenue DESC;
