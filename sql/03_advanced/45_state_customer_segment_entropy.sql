
-- =====================================================
-- ADVANCED QUERY 45:
-- STATE CUSTOMER SEGMENT ENTROPY
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS customer_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state,
        c.customer_unique_id
),

repeat_customers AS (

    SELECT
        customer_state,

        CASE
            WHEN customer_revenue >= 500
                THEN 'High'
            WHEN customer_revenue >= 150
                THEN 'Medium'
            ELSE 'Low'
        END AS spending_segment

    FROM customer_metrics

    WHERE total_orders > 1
),

segment_counts AS (

    SELECT
        customer_state,

        COUNT(*) AS total_repeat_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Low'
        ) AS low_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'Medium'
        ) AS medium_customers,

        COUNT(*) FILTER (
            WHERE spending_segment = 'High'
        ) AS high_customers

    FROM repeat_customers

    GROUP BY customer_state
),

segment_probabilities AS (

    SELECT
        *,

        low_customers::numeric /
            total_repeat_customers AS low_probability,

        medium_customers::numeric /
            total_repeat_customers AS medium_probability,

        high_customers::numeric /
            total_repeat_customers AS high_probability

    FROM segment_counts
),

entropy_metrics AS (

    SELECT
        *,

        -(
            CASE
                WHEN low_probability > 0
                THEN low_probability *
                    LN(low_probability)
                ELSE 0
            END

            +

            CASE
                WHEN medium_probability > 0
                THEN medium_probability *
                    LN(medium_probability)
                ELSE 0
            END

            +

            CASE
                WHEN high_probability > 0
                THEN high_probability *
                    LN(high_probability)
                ELSE 0
            END
        ) AS segment_entropy

    FROM segment_probabilities
)

SELECT
    customer_state,

    total_repeat_customers,

    ROUND(
        segment_entropy::numeric,
        4
    ) AS segment_entropy,

    ROUND(
        (
            segment_entropy /
            LN(3)
        )::numeric,
        4
    ) AS normalized_entropy,

    CASE
        WHEN segment_entropy >= 0.90
            THEN 'High Diversity'

        WHEN segment_entropy >= 0.60
            THEN 'Moderate Diversity'

        ELSE 'Low Diversity'
    END AS diversity_classification

FROM entropy_metrics

ORDER BY
    segment_entropy DESC;
