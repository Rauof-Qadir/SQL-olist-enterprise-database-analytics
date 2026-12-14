# 🔍 Review Dataset — Data Quality Investigation & Audit

<p align="center">
  <strong>Source Data Investigation | Duplicate Identifier Analysis | Database Design Decisions</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Audit-Completed-success?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Records_Investigated-99%2C224-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Exact_Duplicate_Rows-0-brightgreen?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Source_Records_Preserved-100%25-blueviolet?style=for-the-badge" />
</p>

---

## 1. Executive Summary

A detailed data quality investigation was conducted on the Olist order reviews dataset to evaluate identifier uniqueness, duplicate groups, payload consistency, and referential integrity.

The investigation identified repeated `review_id` and `order_id` values, demonstrating that neither column can independently serve as a reliable primary key for the source review records.

Rather than deleting records or assuming that repeated identifiers represent invalid duplicates, the investigation examined the underlying review payloads and source relationships.

**Final engineering decision:** Preserve all source records and introduce a generated `review_record_id` as the production database primary key.

## 2. Dataset Overview

| Metric | Result |
|---|---:|
| Source records | 99,224 |
| Unique review IDs | 98,410 |
| Unique order IDs | 98,673 |
| Missing review titles | 87,656 |
| Missing review messages | 58,247 |
| Exact duplicate rows | 0 |

**Source file:** `olist_order_reviews_dataset.csv`

The missing title and message fields were retained as source-data characteristics rather than treated as reasons to discard review records.

## 3. Duplicate Identifier Investigation

### 3.1 Review ID Analysis

The investigation identified repeated source review identifiers.

| Audit Metric | Result |
|---|---:|
| Duplicate `review_id` groups | 789 |
| Groups containing 2 records | 764 |
| Groups containing 3 records | 25 |
| Duplicate occurrences beyond first | 814 |
| Groups with conflicting review scores | 0 |

**Key observation:** The same `review_id` appears across multiple source records, so it cannot be assumed to uniquely identify every review record.

### 3.2 Order ID Analysis

The investigation also identified orders associated with multiple review records.

| Audit Metric | Result |
|---|---:|
| Duplicate `order_id` groups | 547 |
| Groups with multiple review IDs | 547 |
| Exact duplicate rows | 0 |

**Key observation:** `order_id` is also non-unique in the reviews dataset.

## 4. Review Payload Investigation

Repeated identifiers were investigated by comparing the underlying review attributes.

The payload comparison included:

- `review_score`
- `review_comment_title`
- `review_comment_message`
- `review_creation_date`
- `review_answer_timestamp`

### 4.1 Repeated Review IDs

For the 789 duplicate `review_id` groups:

| Payload Result | Groups |
|---|---:|
| Identical payload groups | 789 |
| Different payload groups | 0 |

All records sharing a repeated review identifier had identical values across the investigated payload fields.

### 4.2 Repeated Order IDs

For the 547 duplicate `order_id` groups:

| Payload Result | Groups |
|---|---:|
| Identical payload groups | 0 |
| Different payload groups | 547 |

All 547 groups contained multiple review identifiers with different payloads.

**Interpretation:** Repeated identifiers do not necessarily represent exact duplicate source records. Identifier duplication and payload duplication must be investigated separately.

The underlying cause of these relationships has not been established.

## 5. Referential Integrity Audit

Every review record was checked against the source orders dataset.

| Referential Integrity Metric | Result |
|---|---:|
| Review order IDs | 98,673 |
| Missing order references | 0 |
| Orphan review records | 0 |

<blockquote>
  <strong>Result:</strong> All review order references matched existing order records. The review-to-order relationship passed the referential integrity audit.
</blockquote>

## 6. Key Findings

1. `review_id` is not unique in the source dataset.
2. `order_id` is not unique in the reviews dataset.
3. The 789 repeated review ID groups contain identical investigated payloads.
4. The 547 repeated order ID groups contain different review payloads.
5. No exact duplicate source rows were detected.
6. All review order references matched existing orders.
7. Repeated identifiers alone do not provide sufficient evidence for source-record deletion.

## 7. Database Engineering Decisions

Based on the investigation, the following database design decisions were implemented:

| Source/Data Issue | Engineering Decision |
|---|---|
| Non-unique `review_id` | Retain as a non-unique source identifier |
| Non-unique `order_id` | Do not impose a unique constraint |
| Repeated review payloads | Preserve all original source records |
| Missing review text | Retain nullable values |
| Review record identification | Generate `review_record_id` |
| Order relationship | Reference `orders.order_id` through a foreign key |

### Implemented Primary-Key Strategy

A generated identity column is used to uniquely identify each production review record.

```sql
review_record_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
```

The original `review_id` remains available for source traceability.

The `order_id` column references the production orders table without imposing uniqueness on the reviews side.

**Result:** All 99,224 source review records were preserved in the production database.

## 8. Data Governance Principles

The investigation follows these data governance principles:

- Preserve original source records.
- Never assume repeated identifiers represent invalid duplicates.
- Investigate payload consistency before making deduplication decisions.
- Maintain traceability between source identifiers and production records.
- Apply documented business rules before any future consolidation.
- Avoid deleting records without sufficient evidence and an approved rule.

Any future review consolidation should be treated as a separate business transformation, with explicit rules and full source-record traceability.

## 9. Final Audit Status

<p align="center">
  <img src="https://img.shields.io/badge/Review_Audit-Passed-success?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Source_Record_Loss-None-brightgreen?style=for-the-badge" />
</p>

| Audit Area | Final Status |
|---|---|
| Dataset profiling | Completed |
| Review ID uniqueness investigation | Completed |
| Order ID duplication investigation | Completed |
| Payload consistency investigation | Completed |
| Exact duplicate detection | Passed |
| Referential integrity | Passed |
| Primary-key strategy | Implemented |
| Source record preservation | Confirmed |

**Overall conclusion:** The review dataset was successfully investigated, its identifier anomalies were documented, and a source-preserving primary-key strategy was implemented.

---

<p align="center">
  <strong>Data Quality • Referential Integrity • Database Engineering • Data Governance</strong>
</p>

<p align="center">
  Part of the <a href="https://github.com/Rauof-Qadir/SQL-olist-enterprise-database-analytics">Enterprise E-Commerce Database & Business Analytics</a> project.
</p>