
-- =====================================================
-- VIEW 02: CUSTOMER PURCHASE & RETENTION ANALYTICS
-- CORRECTED: ONE ROW PER UNIQUE CUSTOMER
-- =====================================================

CREATE OR REPLACE VIEW public.vw_customer_purchase_retention AS

WITH customer_orders AS (

    SELECT
        c.customer_unique_id,
        c.customer_state,

        o.order_id,
        o.order_purchase_timestamp,

        SUM(oi.price) AS order_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id,
        c.customer_state,
        o.order_id,
        o.order_purchase_timestamp
),

customer_summary AS (

    SELECT
        customer_unique_id,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(order_revenue) AS lifetime_revenue,

        MIN(order_purchase_timestamp) AS first_purchase_date,

        MAX(order_purchase_timestamp) AS last_purchase_date

    FROM customer_orders

    GROUP BY customer_unique_id
),

latest_customer_state AS (

    SELECT DISTINCT ON (customer_unique_id)
        customer_unique_id,
        customer_state

    FROM customer_orders

    ORDER BY
        customer_unique_id,
        order_purchase_timestamp DESC,
        order_id DESC
)

SELECT
    cs.customer_unique_id,
    lcs.customer_state,

    cs.total_orders,

    ROUND(cs.lifetime_revenue::numeric, 2)
        AS lifetime_revenue,

    ROUND(
        (
            cs.lifetime_revenue /
            NULLIF(cs.total_orders, 0)
        )::numeric,
        2
    ) AS average_revenue_per_order,

    cs.first_purchase_date,
    cs.last_purchase_date,

    (
        cs.last_purchase_date::date -
        cs.first_purchase_date::date
    ) AS customer_lifetime_days,

    CASE
        WHEN cs.total_orders = 1
            THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type

FROM customer_summary cs

JOIN latest_customer_state lcs
    ON cs.customer_unique_id = lcs.customer_unique_id;
