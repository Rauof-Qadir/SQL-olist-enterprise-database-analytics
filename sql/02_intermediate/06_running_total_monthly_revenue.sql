
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS revenue_month,
        SUM(oi.price) AS total_revenue
    FROM public.orders o
    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )
)
SELECT
    revenue_month,
    ROUND(total_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(total_revenue) OVER (
            ORDER BY revenue_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY revenue_month;
