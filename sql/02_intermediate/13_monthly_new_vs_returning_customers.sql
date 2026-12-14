
WITH customer_monthly_orders AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS order_month,
        COUNT(DISTINCT o.order_id) AS monthly_orders
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date
),
customer_first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS first_purchase_month
    FROM customer_monthly_orders
    GROUP BY customer_unique_id
),
monthly_customer_type AS (
    SELECT
        m.order_month,
        m.customer_unique_id,
        CASE
            WHEN m.order_month = f.first_purchase_month
                THEN 'New'
            ELSE 'Returning'
        END AS customer_type
    FROM customer_monthly_orders m
    INNER JOIN customer_first_purchase f
        ON m.customer_unique_id = f.customer_unique_id
)
SELECT
    order_month,
    COUNT(DISTINCT CASE
        WHEN customer_type = 'New'
        THEN customer_unique_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN customer_type = 'Returning'
        THEN customer_unique_id
    END) AS returning_customers,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM monthly_customer_type
GROUP BY order_month
ORDER BY order_month;
