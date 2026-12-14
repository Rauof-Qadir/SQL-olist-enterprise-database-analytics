CREATE OR REPLACE VIEW public.vw_customer_geographic_performance AS

WITH state_customer_metrics AS (
    SELECT
        c.customer_state,

        COUNT(DISTINCT c.customer_unique_id)
            AS unique_customers,

        COUNT(DISTINCT CASE
            WHEN customer_order_counts.total_orders > 1
            THEN c.customer_unique_id
        END) AS repeat_customers,

        COUNT(DISTINCT o.order_id)
            AS total_orders,

        COUNT(oi.order_item_id)
            AS total_order_items,

        SUM(oi.price)
            AS product_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    LEFT JOIN public.order_items oi
        ON o.order_id = oi.order_id

    JOIN (
        SELECT
            c2.customer_unique_id,
            COUNT(DISTINCT o2.order_id) AS total_orders
        FROM public.customers c2
        JOIN public.orders o2
            ON c2.customer_id = o2.customer_id
        GROUP BY c2.customer_unique_id
    ) customer_order_counts
        ON c.customer_unique_id =
           customer_order_counts.customer_unique_id

    GROUP BY c.customer_state
)

SELECT
    customer_state,

    unique_customers,

    repeat_customers,

    total_orders,

    total_order_items,

    ROUND(product_revenue::numeric, 2)
        AS product_revenue,

    ROUND(
        product_revenue / NULLIF(total_orders, 0),
        2
    ) AS average_revenue_per_order,

    ROUND(
        repeat_customers * 100.0 /
        NULLIF(unique_customers, 0),
        2
    ) AS repeat_customer_percentage,

    ROUND(
        product_revenue * 100.0 /
        NULLIF(SUM(product_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percentage

FROM state_customer_metrics;