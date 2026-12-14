CREATE OR REPLACE VIEW public.vw_monthly_order_customer_trends AS

WITH first_purchase AS (

    SELECT
        c.customer_unique_id,

        MIN(
            DATE_TRUNC(
                'month',
                o.order_purchase_timestamp
            )::date
        ) AS first_purchase_month

    FROM public.orders o

    INNER JOIN public.customers c
        ON o.customer_id = c.customer_id

    GROUP BY c.customer_unique_id
),

monthly_metrics AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS order_month,

        COUNT(DISTINCT o.order_id) AS total_orders,

        COUNT(DISTINCT c.customer_unique_id)
            AS unique_customers,

        COUNT(DISTINCT c.customer_unique_id) FILTER (
            WHERE fp.first_purchase_month =
                DATE_TRUNC(
                    'month',
                    o.order_purchase_timestamp
                )::date
        ) AS new_customers,

        COUNT(DISTINCT c.customer_unique_id) FILTER (
            WHERE fp.first_purchase_month <
                DATE_TRUNC(
                    'month',
                    o.order_purchase_timestamp
                )::date
        ) AS returning_customers

    FROM public.orders o

    INNER JOIN public.customers c
        ON o.customer_id = c.customer_id

    INNER JOIN first_purchase fp
        ON c.customer_unique_id = fp.customer_unique_id

    GROUP BY 1
)

SELECT
    order_month,
    total_orders,
    unique_customers,
    new_customers,
    returning_customers,

    ROUND(
        total_orders::numeric /
        NULLIF(unique_customers, 0),
        2
    ) AS orders_per_customer,

    ROUND(
        returning_customers * 100.0 /
        NULLIF(unique_customers, 0),
        2
    ) AS returning_customer_percentage,

    total_orders - LAG(total_orders) OVER (
        ORDER BY order_month
    ) AS order_change_from_previous_month,

    ROUND(
        (
            total_orders - LAG(total_orders) OVER (
                ORDER BY order_month
            )
        ) * 100.0 /
        NULLIF(
            LAG(total_orders) OVER (
                ORDER BY order_month
            ),
            0
        ),
        2
    ) AS order_growth_percentage

FROM monthly_metrics;