CREATE OR REPLACE VIEW public.vw_monthly_customer_acquisition_retention AS

WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id
),

monthly_customer_activity AS (
    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS sales_month,

        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS customer_orders,

        SUM(oi.price) AS product_revenue

    FROM public.orders o

    JOIN public.customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date,

        c.customer_unique_id
),

monthly_metrics AS (
    SELECT
        m.sales_month,

        COUNT(*) AS active_customers,

        COUNT(*) FILTER (
            WHERE DATE_TRUNC(
                'month',
                f.first_purchase_date
            )::date = m.sales_month
        ) AS new_customers,

        COUNT(*) FILTER (
            WHERE DATE_TRUNC(
                'month',
                f.first_purchase_date
            )::date < m.sales_month
        ) AS returning_customers,

        SUM(m.customer_orders) AS total_orders,

        SUM(m.product_revenue) AS product_revenue,

        SUM(m.product_revenue) FILTER (
            WHERE DATE_TRUNC(
                'month',
                f.first_purchase_date
            )::date = m.sales_month
        ) AS new_customer_revenue,

        SUM(m.product_revenue) FILTER (
            WHERE DATE_TRUNC(
                'month',
                f.first_purchase_date
            )::date < m.sales_month
        ) AS returning_customer_revenue

    FROM monthly_customer_activity m

    JOIN customer_first_purchase f
        ON m.customer_unique_id = f.customer_unique_id

    GROUP BY m.sales_month
)

SELECT
    sales_month,

    active_customers,

    new_customers,

    returning_customers,

    total_orders,

    ROUND(COALESCE(product_revenue, 0)::numeric, 2)
        AS product_revenue,

    ROUND(COALESCE(new_customer_revenue, 0)::numeric, 2)
        AS new_customer_revenue,

    ROUND(COALESCE(returning_customer_revenue, 0)::numeric, 2)
        AS returning_customer_revenue,

    ROUND(
        returning_customers * 100.0 /
        NULLIF(active_customers, 0),
        2
    ) AS returning_customer_percentage,

    ROUND(
        returning_customer_revenue * 100.0 /
        NULLIF(product_revenue, 0),
        2
    ) AS returning_customer_revenue_percentage

FROM monthly_metrics;