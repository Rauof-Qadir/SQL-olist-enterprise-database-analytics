
WITH customer_frequency AS (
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
frequency_segments AS (
    SELECT
        customer_unique_id,
        total_orders,
        total_spending,
        CASE
            WHEN total_orders >= 5
                THEN 'Loyal'
            WHEN total_orders BETWEEN 3 AND 4
                THEN 'Regular'
            WHEN total_orders = 2
                THEN 'Repeat'
            ELSE 'One-Time'
        END AS frequency_segment
    FROM customer_frequency
)
SELECT
    frequency_segment,
    COUNT(*) AS total_customers,
    ROUND(
        AVG(total_orders),
        2
    ) AS average_orders,
    ROUND(
        AVG(total_spending),
        2
    ) AS average_customer_spending,
    ROUND(
        SUM(total_spending),
        2
    ) AS segment_revenue
FROM frequency_segments
GROUP BY frequency_segment
ORDER BY
    CASE frequency_segment
        WHEN 'Loyal' THEN 1
        WHEN 'Regular' THEN 2
        WHEN 'Repeat' THEN 3
        ELSE 4
    END;
