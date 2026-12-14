CREATE OR REPLACE VIEW public.vw_monthly_order_status_trends AS

WITH monthly_status AS (

    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date AS order_month,

        order_status,

        COUNT(*) AS status_orders

    FROM public.orders

    GROUP BY
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::date,
        order_status
),

monthly_totals AS (

    SELECT
        order_month,
        SUM(status_orders) AS total_monthly_orders

    FROM monthly_status

    GROUP BY order_month
),

monthly_summary AS (

    SELECT
        ms.order_month,
        ms.order_status,
        ms.status_orders,
        mt.total_monthly_orders,

        ROUND(
            ms.status_orders * 100.0 /
            NULLIF(mt.total_monthly_orders, 0),
            2
        ) AS status_percentage

    FROM monthly_status ms

    INNER JOIN monthly_totals mt
        ON ms.order_month = mt.order_month
)

SELECT
    order_month,
    order_status,
    status_orders,
    total_monthly_orders,
    status_percentage,

    SUM(status_orders) FILTER (
        WHERE order_status = 'delivered'
    ) OVER (
        PARTITION BY order_month
    ) AS monthly_delivered_orders,

    SUM(status_orders) FILTER (
        WHERE order_status = 'canceled'
    ) OVER (
        PARTITION BY order_month
    ) AS monthly_canceled_orders,

    SUM(status_orders) FILTER (
        WHERE order_status = 'unavailable'
    ) OVER (
        PARTITION BY order_month
    ) AS monthly_unavailable_orders,

    ROUND(
        SUM(status_orders) FILTER (
            WHERE order_status = 'canceled'
        ) OVER (
            PARTITION BY order_month
        ) * 100.0 /
        NULLIF(total_monthly_orders, 0),
        2
    ) AS monthly_cancellation_percentage

FROM monthly_summary;