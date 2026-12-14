
BEGIN;

INSERT INTO public.reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    BTRIM(review_id),
    BTRIM(order_id),
    NULLIF(BTRIM(review_score), '')::integer,
    NULLIF(BTRIM(review_comment_title), ''),
    NULLIF(BTRIM(review_comment_message), ''),
    NULLIF(BTRIM(review_creation_date), '')::timestamp,
    NULLIF(BTRIM(review_answer_timestamp), '')::timestamp
FROM staging.stg_reviews;

SELECT
    (SELECT COUNT(*) FROM staging.stg_reviews)
        AS staging_rows,
    (SELECT COUNT(*) FROM public.reviews)
        AS production_rows,
    (SELECT COUNT(DISTINCT review_record_id)
     FROM public.reviews)
        AS unique_production_ids;
