
-- =====================================================
-- QUERY 25: DELIVERY DELAY SEVERITY ANALYSIS
-- =====================================================

WITH delivery_analysis AS (

    SELECT
        order_id,

        (
            order_delivered_customer_date::date
            - order_estimated_delivery_date::date
        ) AS delay_days

    FROM public.orders

    WHERE
        order_status = 'delivered'
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL
),

delay_classification AS (

    SELECT
        order_id,
        delay_days,

        CASE
            WHEN delay_days <= 0
                THEN 'Early / On Time'

            WHEN delay_days BETWEEN 1 AND 3
                THEN '1-3 Days Late'

            WHEN delay_days BETWEEN 4 AND 7
                THEN '4-7 Days Late'

            WHEN delay_days BETWEEN 8 AND 14
                THEN '8-14 Days Late'

            ELSE '15+ Days Late'
        END AS delay_category

    FROM delivery_analysis
)

SELECT
    delay_category,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_orders,

    ROUND(
        AVG(delay_days::numeric),
        2
    ) AS average_delay_days,

    MAX(delay_days) AS maximum_delay_days

FROM delay_classification

GROUP BY delay_category

ORDER BY
    CASE delay_category
        WHEN 'Early / On Time' THEN 1
        WHEN '1-3 Days Late' THEN 2
        WHEN '4-7 Days Late' THEN 3
        WHEN '8-14 Days Late' THEN 4
        WHEN '15+ Days Late' THEN 5
    END;
