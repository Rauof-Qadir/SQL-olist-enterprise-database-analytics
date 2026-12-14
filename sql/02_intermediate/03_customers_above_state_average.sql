
WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_spending
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_unique_id,
        c.customer_state
),
state_averages AS (
    SELECT
        customer_state,
        AVG(total_spending) AS average_spending
    FROM customer_spending
    GROUP BY customer_state
)
SELECT
    cs.customer_unique_id,
    cs.customer_state,
    cs.total_orders,
    ROUND(cs.total_spending, 2) AS total_spending,
    ROUND(sa.average_spending, 2) AS state_average_spending
FROM customer_spending cs
INNER JOIN state_averages sa
    ON cs.customer_state = sa.customer_state
WHERE cs.total_spending > sa.average_spending
ORDER BY
    cs.customer_state,
    cs.total_spending DESC
LIMIT 30;
