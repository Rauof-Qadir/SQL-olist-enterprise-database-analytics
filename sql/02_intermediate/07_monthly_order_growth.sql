
WITH monthly_orders AS (
    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date AS order_month,
        COUNT(*) AS total_orders
    FROM public.orders
    GROUP BY DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )
),
order_comparison AS (
    SELECT
        order_month,
        total_orders,
        LAG(total_orders) OVER (
            ORDER BY order_month
        ) AS previous_month_orders
    FROM monthly_orders
)
SELECT
    order_month,
    total_orders,
    previous_month_orders,
    total_orders - previous_month_orders AS order_difference,
    ROUND(
        (total_orders - previous_month_orders) * 100.0 /
        NULLIF(previous_month_orders, 0),
        2
    ) AS mom_order_growth_percentage
FROM order_comparison
ORDER BY order_month;
