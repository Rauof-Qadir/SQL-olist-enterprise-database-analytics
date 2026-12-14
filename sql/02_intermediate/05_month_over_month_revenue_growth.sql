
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
),
revenue_comparison AS (
    SELECT
        revenue_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY revenue_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    revenue_month,
    ROUND(total_revenue, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue) * 100.0 /
        NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage
FROM revenue_comparison
ORDER BY revenue_month;
