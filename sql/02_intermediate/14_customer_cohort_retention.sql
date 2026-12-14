
WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(
            DATE_TRUNC(
                'month',
                o.order_purchase_timestamp
            )::date
        ) AS cohort_month
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),
customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS activity_month
    FROM public.customers c
    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id
),
cohort_activity AS (
    SELECT
        f.cohort_month,
        a.activity_month,
        (
            EXTRACT(YEAR FROM a.activity_month) -
            EXTRACT(YEAR FROM f.cohort_month)
        ) * 12
        +
        (
            EXTRACT(MONTH FROM a.activity_month) -
            EXTRACT(MONTH FROM f.cohort_month)
        ) AS month_number,
        COUNT(DISTINCT a.customer_unique_id) AS active_customers
    FROM customer_first_purchase f
    INNER JOIN customer_activity a
        ON f.customer_unique_id = a.customer_unique_id
    GROUP BY
        f.cohort_month,
        a.activity_month
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_first_purchase
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    a.month_number,
    s.cohort_size,
    a.active_customers,
    ROUND(
        a.active_customers * 100.0 /
        s.cohort_size,
        2
    ) AS retention_percentage
FROM cohort_activity a
INNER JOIN cohort_sizes s
    ON a.cohort_month = s.cohort_month
ORDER BY
    a.cohort_month,
    a.month_number;
