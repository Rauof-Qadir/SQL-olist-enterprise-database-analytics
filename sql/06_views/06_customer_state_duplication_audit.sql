
-- =====================================================
-- CUSTOMER STATE DUPLICATION AUDIT
-- =====================================================

WITH customer_state_counts AS (

    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT c.customer_state)
            AS distinct_states,

        COUNT(DISTINCT c.customer_id)
            AS customer_records

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS actual_unique_customers,

    SUM(
        CASE
            WHEN distinct_states > 1 THEN 1
            ELSE 0
        END
    ) AS customers_with_multiple_states,

    SUM(
        CASE
            WHEN customer_records > 1 THEN 1
            ELSE 0
        END
    ) AS customers_with_multiple_records,

    SUM(distinct_states) AS customer_state_combinations,

    SUM(distinct_states) - COUNT(*) AS extra_state_rows

FROM customer_state_counts;
