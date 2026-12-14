
-- =====================================================
-- QUERY 17: CUSTOMER RFM ANALYSIS
-- R = Recency
-- F = Frequency
-- M = Monetary
-- =====================================================

WITH customer_rfm AS (

    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary

    FROM public.customers c

    INNER JOIN public.orders o
        ON c.customer_id = o.customer_id

    INNER JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_unique_id
),

reference_date AS (

    SELECT
        MAX(order_purchase_timestamp)::date AS max_date
    FROM public.orders
),

rfm_metrics AS (

    SELECT
        cr.customer_unique_id,

        (rd.max_date - cr.last_purchase_date::date)
            AS recency_days,

        cr.frequency,
        cr.monetary

    FROM customer_rfm cr

    CROSS JOIN reference_date rd
),

rfm_percentiles AS (

    SELECT
        *,

        PERCENT_RANK() OVER (
            ORDER BY recency_days ASC
        ) AS recency_percentile,

        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS monetary_percentile

    FROM rfm_metrics
),

rfm_scores AS (

    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,

        -- Recency: more recent = higher score
        CASE
            WHEN recency_percentile <= 0.20 THEN 5
            WHEN recency_percentile <= 0.40 THEN 4
            WHEN recency_percentile <= 0.60 THEN 3
            WHEN recency_percentile <= 0.80 THEN 2
            ELSE 1
        END AS recency_score,

        -- Frequency: business-defined thresholds
        CASE
            WHEN frequency = 1 THEN 1
            WHEN frequency = 2 THEN 2
            WHEN frequency BETWEEN 3 AND 4 THEN 3
            WHEN frequency BETWEEN 5 AND 6 THEN 4
            ELSE 5
        END AS frequency_score,

        -- Monetary: higher spending = higher score
        CASE
            WHEN monetary_percentile <= 0.20 THEN 1
            WHEN monetary_percentile <= 0.40 THEN 2
            WHEN monetary_percentile <= 0.60 THEN 3
            WHEN monetary_percentile <= 0.80 THEN 4
            ELSE 5
        END AS monetary_score

    FROM rfm_percentiles
)

SELECT
    customer_unique_id,
    recency_days,
    frequency,
    ROUND(monetary, 2) AS monetary,
    recency_score,
    frequency_score,
    monetary_score,

    (
        recency_score +
        frequency_score +
        monetary_score
    ) AS rfm_total_score

FROM rfm_scores

ORDER BY
    rfm_total_score DESC,
    monetary DESC

LIMIT 100;
