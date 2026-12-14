CREATE OR REPLACE VIEW public.vw_executive_business_kpi_summary AS

WITH order_metrics AS (

    SELECT
        COUNT(*) AS total_orders,

        COUNT(*) FILTER (
            WHERE order_status = 'delivered'
        ) AS delivered_orders,

        COUNT(*) FILTER (
            WHERE order_status = 'canceled'
        ) AS canceled_orders,

        COUNT(*) FILTER (
            WHERE order_status = 'unavailable'
        ) AS unavailable_orders

    FROM public.orders
),

customer_metrics AS (

    SELECT
        COUNT(DISTINCT c.customer_unique_id) AS total_customers,

        COUNT(DISTINCT c.customer_unique_id) FILTER (
            WHERE customer_order_count > 1
        ) AS repeat_customers

    FROM (
        SELECT
            c.customer_unique_id,
            COUNT(DISTINCT o.order_id) AS customer_order_count

        FROM public.customers c

        INNER JOIN public.orders o
            ON c.customer_id = o.customer_id

        GROUP BY c.customer_unique_id
    ) customer_summary

    INNER JOIN public.customers c
        ON customer_summary.customer_unique_id = c.customer_unique_id
),

sales_metrics AS (

    SELECT
        COUNT(*) AS total_order_items,

        COUNT(DISTINCT order_id) AS orders_with_items,

        ROUND(SUM(price), 2) AS product_revenue,

        ROUND(SUM(freight_value), 2) AS freight_value,

        ROUND(SUM(price + freight_value), 2) AS combined_value

    FROM public.order_items
),

review_metrics AS (

    SELECT
        COUNT(*) AS total_review_records,

        ROUND(AVG(review_score), 2) AS average_review_score

    FROM public.reviews
)

SELECT
    om.total_orders,
    om.delivered_orders,
    om.canceled_orders,
    om.unavailable_orders,

    cm.total_customers,
    cm.repeat_customers,

    sm.total_order_items,
    sm.orders_with_items,
    sm.product_revenue,
    sm.freight_value,
    sm.combined_value,

    ROUND(
        sm.product_revenue / NULLIF(sm.orders_with_items, 0),
        2
    ) AS average_product_revenue_per_item_bearing_order,

    rm.total_review_records,
    rm.average_review_score

FROM order_metrics om
CROSS JOIN customer_metrics cm
CROSS JOIN sales_metrics sm
CROSS JOIN review_metrics rm;