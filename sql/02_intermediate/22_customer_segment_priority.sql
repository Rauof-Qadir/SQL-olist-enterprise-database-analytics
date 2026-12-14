
-- =====================================================
-- QUERY 19: CUSTOMER SEGMENT PRIORITY ANALYSIS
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

    GROUP BY c.customer_unique_id
),

reference_date AS (

    SELECT MAX(order_purchase_timestamp)::date AS max_date
    FROM public.orders
),

rfm_metrics AS (

    SELECT
        cr.customer_unique_id,
        rd.max_date - cr.last_purchase_date::date AS recency_days,
        cr.frequency,
        cr.monetary

    FROM customer_rfm cr
    CROSS JOIN reference_date rd
),

rfm_percentiles AS (

    SELECT
        *,

        PERCENT_RANK() OVER (
            ORDER BY recency_days
        ) AS recency_percentile,

        PERCENT_RANK() OVER (
            ORDER BY monetary
        ) AS monetary_percentile

    FROM rfm_metrics
),

rfm_scores AS (

    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,

        CASE
            WHEN recency_percentile <= 0.20 THEN 5
            WHEN recency_percentile <= 0.40 THEN 4
            WHEN recency_percentile <= 0.60 THEN 3
            WHEN recency_percentile <= 0.80 THEN 2
            ELSE 1
        END AS recency_score,

        CASE
            WHEN frequency = 1 THEN 1
            WHEN frequency = 2 THEN 2
            WHEN frequency BETWEEN 3 AND 4 THEN 3
            WHEN frequency BETWEEN 5 AND 6 THEN 4
            ELSE 5
        END AS frequency_score,

        CASE
            WHEN monetary_percentile <= 0.20 THEN 1
            WHEN monetary_percentile <= 0.40 THEN 2
            WHEN monetary_percentile <= 0.60 THEN 3
            WHEN monetary_percentile <= 0.80 THEN 4
            ELSE 5
        END AS monetary_score

    FROM rfm_percentiles
),

customer_segments AS (

    SELECT
        *,

        CASE
            WHEN recency_score >= 4
                 AND frequency_score >= 4
                 AND monetary_score >= 4
                THEN 'Champions'

            WHEN recency_score >= 3
                 AND frequency_score >= 4
                THEN 'Loyal Customers'

            WHEN recency_score >= 4
                 AND frequency_score BETWEEN 2 AND 3
                THEN 'Potential Loyalists'

            WHEN monetary_score = 5
                 AND frequency_score <= 2
                THEN 'Big Spenders'

            WHEN recency_score >= 4
                 AND frequency_score = 1
                THEN 'Recent One-Time Buyers'

            WHEN recency_score <= 2
                 AND frequency_score >= 3
                THEN 'At Risk'

            WHEN recency_score = 3
                 AND frequency_score >= 2
                THEN 'Need Attention'

            WHEN recency_score <= 2
                 AND frequency_score <= 2
                THEN 'Hibernating'

            ELSE 'Other Customers'
        END AS customer_segment

    FROM rfm_scores
),

segment_summary AS (

    SELECT
        customer_segment,
        COUNT(*) AS total_customers,
        SUM(frequency) AS total_orders,
        ROUND(AVG(frequency), 2) AS avg_orders,
        ROUND(AVG(monetary), 2) AS avg_customer_revenue,
        ROUND(SUM(monetary), 2) AS total_revenue

    FROM customer_segments

    GROUP BY customer_segment
)

SELECT
    *,

    CASE
        WHEN customer_segment IN (
            'Champions',
            'Loyal Customers',
            'At Risk'
        )
            THEN 'High Priority'

        WHEN customer_segment IN (
            'Big Spenders',
            'Potential Loyalists'
        )
            THEN 'Medium Priority'

        WHEN customer_segment IN (
            'Recent One-Time Buyers',
            'Need Attention'
        )
            THEN 'Growth Opportunity'

        ELSE 'Reactivation'
    END AS marketing_priority

FROM segment_summary

ORDER BY total_revenue DESC;
