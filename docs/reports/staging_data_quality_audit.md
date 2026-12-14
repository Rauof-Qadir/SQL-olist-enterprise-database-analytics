# Staging Data Quality Audit

## Project
**Enterprise E-Commerce Database & Business Analytics**

Dataset: Olist Brazilian E-Commerce Public Dataset

## 1. Staging Load Validation

All 9 source CSV datasets were successfully imported into PostgreSQL staging tables.

| Dataset | Rows Loaded |
|---|---:|
| Customers | 99,441 |
| Geolocation | 1,000,163 |
| Order Items | 112,650 |
| Payments | 103,886 |
| Reviews | 99,224 |
| Orders | 99,441 |
| Products | 32,951 |
| Sellers | 3,095 |
| Category Translation | 71 |
| **Total** | **1,550,922** |

## 2. Mandatory Key Validation

All 9 staging tables passed mandatory-key completeness checks. No missing or blank mandatory keys were detected.

## 3. Duplicate Key Validation

Seven production key candidates passed duplicate checks.

The reviews dataset contains 789 duplicate groups for the source `review_id` identifier. These records are preserved. The production reviews table uses a generated `review_record_id` as its primary key.

## 4. Numeric Validation

All 16 tested numeric columns passed format validation with zero invalid numeric values.

## 5. Timestamp Validation

All 8 tested timestamp columns passed format validation.

Missing timestamps in order records were preserved as legitimate nullable values:

| Column | Missing Rows |
|---|---:|
| order_approved_at | 160 |
| order_delivered_carrier_date | 1,783 |
| order_delivered_customer_date | 2,965 |

## 6. Date Consistency Findings

| Rule | Violations |
|---|---:|
| Approval before purchase | 0 |
| Carrier handoff before purchase | 166 |
| Delivery before purchase | 0 |
| Delivery before carrier handoff | 23 |
| Review answered before creation | 0 |

Total unique affected orders: **189**.

No overlap was detected between the two order-date anomaly groups.

## 7. Data Treatment Decisions

- Original source records are preserved.
- No suspicious order records were deleted.
- Missing timestamps remain NULL.
- Duplicate review source identifiers are retained.
- Date anomalies will be represented through quality flags in analytical queries.
- Root causes of timestamp anomalies remain unconfirmed.

## 8. Conclusion

The staging layer passed mandatory-key, duplicate-key, numeric-format, and timestamp-format validation, with documented exceptions in review identifiers and order-date consistency.

The data is ready for controlled production loading, subject to the documented data-quality decisions and subsequent production validation.
