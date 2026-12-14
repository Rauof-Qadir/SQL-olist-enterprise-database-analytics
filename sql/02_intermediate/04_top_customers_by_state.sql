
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
customer_ranking AS (
    SELECT
        customer_unique_id,
        customer_state,
        total_orders,
        total_spending,
        DENSE_RANK() OVER (
            PARTITION BY customer_state
            ORDER BY total_spending DESC
        ) AS state_rank
    FROM customer_spending
)
SELECT
    customer_unique_id,
    customer_state,
    total_orders,
    ROUND(total_spending, 2) AS total_spending,
    state_rank
FROM customer_ranking
WHERE state_rank <= 3
ORDER BY customer_state, state_rank;
