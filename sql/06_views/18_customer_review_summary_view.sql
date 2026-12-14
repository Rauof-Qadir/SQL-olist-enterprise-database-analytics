CREATE OR REPLACE VIEW public.vw_customer_review_summary AS
SELECT
    COUNT(*) AS total_review_records,

    COUNT(DISTINCT order_id) AS unique_reviewed_orders,

    ROUND(
        AVG(review_score)::numeric,
        2
    ) AS average_review_score,

    COUNT(*) FILTER (
        WHERE review_score >= 4
    ) AS positive_review_records,

    COUNT(*) FILTER (
        WHERE review_score <= 2
    ) AS negative_review_records,

    COUNT(*) FILTER (
        WHERE review_score = 3
    ) AS neutral_review_records,

    ROUND(
        COUNT(*) FILTER (
            WHERE review_score >= 4
        ) * 100.0 / COUNT(*),
        2
    ) AS positive_review_percentage,

    ROUND(
        COUNT(*) FILTER (
            WHERE review_score <= 2
        ) * 100.0 / COUNT(*),
        2
    ) AS negative_review_percentage

FROM public.reviews;