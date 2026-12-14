
-- =====================================================
-- ADVANCED QUERY 19: STATE CUSTOMER RETENTION RANKING
-- =====================================================

WITH customer_metrics AS (

    SELECT
        c.customer_state,
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id)
            AS total_orders

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_state,
        c.customer_unique_id
),

state_retention AS (

    SELECT
        customer_state,

        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers,

        COUNT(*) FILTER (
            WHERE total_orders = 1
        ) AS one_time_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) * 100.0 /
        COUNT(*) AS repeat_rate

    FROM customer_metrics

    GROUP BY customer_state
),

national_retention AS (

    SELECT
        SUM(repeat_customers) * 100.0 /
        SUM(total_customers) AS national_repeat_rate

    FROM state_retention
),

retention_comparison AS (

    SELECT
        s.*,

        n.national_repeat_rate,

        s.repeat_rate -
        n.national_repeat_rate
            AS difference_from_national

    FROM state_retention s

    CROSS JOIN national_retention n
),

ranked_states AS (

    SELECT
        *,

        DENSE_RANK() OVER (
            ORDER BY repeat_rate DESC
        ) AS retention_rank

    FROM retention_comparison
)

SELECT
    customer_state,
    retention_rank,

    total_customers,
    repeat_customers,

    ROUND(
        repeat_rate::numeric,
        2
    ) AS state_repeat_rate_pct,

    ROUND(
        national_repeat_rate::numeric,
        2
    ) AS national_repeat_rate_pct,

    ROUND(
        difference_from_national::numeric,
        2
    ) AS difference_percentage_points,

    CASE
        WHEN difference_from_national >= 1
            THEN 'Strong Retention'

        WHEN difference_from_national >= 0
            THEN 'Above Average'

        WHEN difference_from_national >= -1
            THEN 'Below Average'

        ELSE 'Weak Retention'
    END AS retention_category

FROM ranked_states

ORDER BY retention_rank;
