CREATE OR REPLACE VIEW public.vw_customer_review_analytics AS
SELECT
    review_score,

    COUNT(*) AS total_review_records,

    COUNT(DISTINCT order_id) AS unique_reviewed_orders,

    ROUND(
        AVG(review_score)::numeric,
        2
    ) AS average_review_score,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS review_percentage,

    COUNT(*) FILTER (
        WHERE review_score >= 4
    ) AS positive_review_records,

    COUNT(*) FILTER (
        WHERE review_score <= 2
    ) AS negative_review_records

FROM public.reviews
GROUP BY review_score;