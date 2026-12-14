
WITH cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM tmp_customer_cohort_activity
    WHERE activity_month = cohort_month
    GROUP BY cohort_month
),
max_month AS (
    SELECT MAX(activity_month) AS last_month
    FROM tmp_customer_cohort_activity
),
cohort_month_series AS (
    SELECT
        cs.cohort_month,
        cs.cohort_size,
        gs.month_number,
        (
            cs.cohort_month +
            gs.month_number * INTERVAL '1 month'
        )::date AS activity_month
    FROM cohort_sizes cs
    CROSS JOIN max_month mm
    CROSS JOIN LATERAL GENERATE_SERIES(
        0,
        (
            EXTRACT(YEAR FROM mm.last_month) -
            EXTRACT(YEAR FROM cs.cohort_month)
        )::integer * 12
        +
        (
            EXTRACT(MONTH FROM mm.last_month) -
            EXTRACT(MONTH FROM cs.cohort_month)
        )::integer
    ) AS gs(month_number)
)
SELECT
    s.cohort_month,
    s.month_number,
    s.cohort_size,
    COUNT(a.customer_unique_id) AS active_customers,
    ROUND(
        COUNT(a.customer_unique_id) * 100.0 /
        s.cohort_size,
        2
    ) AS retention_percentage
FROM cohort_month_series s
LEFT JOIN tmp_customer_cohort_activity a
    ON a.cohort_month = s.cohort_month
    AND a.activity_month = s.activity_month
GROUP BY
    s.cohort_month,
    s.month_number,
    s.cohort_size
ORDER BY
    s.cohort_month,
    s.month_number;
