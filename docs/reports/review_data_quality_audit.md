# Review Dataset — Data Quality Investigation

## Dataset Overview

- Source: `olist_order_reviews_dataset.csv`
- Total records: 99,224
- Unique review IDs: 98,410
- Unique order IDs: 98,673
- Missing review titles: 87,656
- Missing review messages: 58,247

## Initial Findings

1. 814 duplicate `review_id` occurrences beyond the first occurrence.
2. 551 duplicate `order_id` occurrences beyond the first occurrence.
3. Some review identifiers are associated with multiple orders.
4. Some orders are associated with multiple review identifiers.
5. Review identifiers require further investigation before being considered primary keys.

## Engineering Decision

No records will be deleted during the initial audit.

The original source data will be preserved. A final primary-key strategy will be established after reviewing duplicate groups, conflicting scores and source relationships.

## Status

Investigation in progress.



# Review Data Quality Audit

## 1. Dataset Overview

- Source: Olist Brazilian E-Commerce Public Dataset
- Total source records: 99,224
- Unique review IDs: 98,410
- Unique order IDs: 98,673
- Exact duplicate rows: 0

## 2. Duplicate Identifier Analysis

### Review ID

- Duplicate review ID groups: 789
- Groups containing 2 rows: 764
- Groups containing 3 rows: 25
- Duplicate occurrences beyond first: 814
- Groups with conflicting scores: 0

### Order ID

- Duplicate order ID groups: 547
- Groups with multiple review IDs: 547
- Exact duplicate rows: 0

## 3. Payload Investigation

For the 789 review IDs associated with multiple orders:

- Identical payload groups: 789
- Different payload groups: 0

Payload comparison included:
- review_score
- review_comment_title
- review_comment_message
- review_creation_date
- review_answer_timestamp

For the 547 orders associated with multiple review IDs:

- Identical payload groups: 0
- Different payload groups: 547

## 4. Referential Integrity

- Review order IDs: 98,673
- Review order IDs missing from orders dataset: 0

## 5. Findings

1. review_id is not unique in the source dataset.
2. order_id is not unique in the reviews dataset.
3. Multiple orders associated with the same review_id have identical review payloads.
4. Multiple review IDs associated with the same order have different payloads.
5. No exact duplicate source rows were detected.

The underlying cause of these relationships has not been established.

## 6. Database Design Decision

- Preserve all original source records.
- Do not assume review_id is a primary key.
- Do not assume order_id is unique in reviews.
- Use a generated review_record_id as the database primary key.
- Keep review_id as a non-unique source identifier.
- Reference orders through order_id as a foreign key.

## 7. Data Governance

No source records will be deleted solely because of repeated identifiers.

Any future deduplication or business-level review consolidation must use documented rules and retain traceability to the original source records.
