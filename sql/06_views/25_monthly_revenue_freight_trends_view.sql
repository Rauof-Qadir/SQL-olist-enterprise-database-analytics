CREATE OR REPLACE VIEW public.vw_monthly_revenue_freight_trends AS

WITH monthly_metrics AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS sales_month,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        COUNT(*) AS total_order_items,

        ROUND(SUM(oi.price), 2) AS product_revenue,

        ROUND(SUM(oi.freight_value), 2) AS freight_value,

        ROUND(
            SUM(oi.price + oi.freight_value),
            2
        ) AS combined_value,

        ROUND(AVG(oi.freight_value), 2)
            AS average_freight_per_item,

        ROUND(
            SUM(oi.freight_value) * 100.0 /
            NULLIF(SUM(oi.price), 0),
            2
        ) AS freight_to_product_revenue_percentage

    FROM public.orders o

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date
)

SELECT
    sales_month,
    total_orders,
    total_order_items,
    product_revenue,
    freight_value,
    combined_value,
    average_freight_per_item,
    freight_to_product_revenue_percentage,

    ROUND(
        product_revenue -
        LAG(product_revenue) OVER (
            ORDER BY sales_month
        ),
        2
    ) AS revenue_change_from_previous_month,

    ROUND(
        (
            product_revenue -
            LAG(product_revenue) OVER (
                ORDER BY sales_month
            )
        ) * 100.0 /
        NULLIF(
            LAG(product_revenue) OVER (
                ORDER BY sales_month
            ),
            0
        ),
        2
    ) AS revenue_growth_percentage

FROM monthly_metrics;