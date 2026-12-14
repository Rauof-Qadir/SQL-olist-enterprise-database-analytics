# 🔍 Staging Data Quality Audit

<p align="center">
  <strong>Enterprise E-Commerce Database & Business Analytics</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Audit-Staging_Data_Quality-4169E1?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Datasets-9-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/Records_Validated-1.55M%2B-purple?style=flat-square" />
  <img src="https://img.shields.io/badge/Validation-Completed-success?style=flat-square" />
</p>

---

## 📌 1. Audit Overview

This report documents the data quality validation performed on the PostgreSQL staging layer before production database loading.

The audit evaluates:

- Source dataset ingestion completeness.
- Mandatory key availability.
- Duplicate key behavior.
- Numeric data format validity.
- Timestamp format validity.
- Date consistency across order lifecycle events.
- Data preservation and treatment decisions.

**Dataset:** Brazilian E-Commerce Public Dataset by Olist
**Database:** `olist_enterprise_analytics`
**Validation Layer:** PostgreSQL staging schema

## 📊 2. Staging Load Validation

All nine source CSV datasets were successfully imported into their corresponding PostgreSQL staging tables.

| Source Dataset | Rows Loaded |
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

<details>
<summary><strong>📈 Staging Load Summary</strong></summary>

- Source datasets imported: **9**
- Total records loaded: **1,550,922**
- Staging tables use text-based raw columns to support controlled validation and transformation.
- Source records were retained for downstream processing.

</details>

## 🔑 3. Mandatory Key Validation

<kbd>VALIDATION PASSED</kbd>

All nine staging tables passed mandatory-key completeness checks.

**Result:**
- No missing mandatory keys detected.
- No blank mandatory keys detected.
- Required source identifiers were available for downstream processing.

## 🔁 4. Duplicate Key Validation

Seven production key candidates passed duplicate checks.

The reviews dataset contains duplicate source identifiers:

| Review Identifier Audit | Result |
|---|---:|
| Duplicate `review_id` groups | 789 |
| Duplicate occurrences | 814 |
| Production review primary key | `review_record_id` |

### Design Decision

The source `review_id` is not treated as a unique production primary key.

Instead, the production reviews table uses a generated identity column:

```sql
review_record_id
```

This preserves all source review records without incorrectly discarding repeated identifiers.

<kbd>DOCUMENTED EXCEPTION</kbd>

## 🔢 5. Numeric Format Validation

<kbd>VALIDATION PASSED</kbd>

All 16 tested numeric columns passed format validation.

| Validation Metric | Result |
|---|---:|
| Numeric columns tested | 16 |
| Invalid numeric values | 0 |

No invalid numeric formats were detected in the tested columns.

## 🕒 6. Timestamp Format Validation

<kbd>VALIDATION PASSED</kbd>

All eight tested timestamp columns passed format validation.

However, missing timestamps were identified in selected order lifecycle fields.

| Timestamp Column | Missing Rows |
|---|---:|
| `order_approved_at` | 160 |
| `order_delivered_carrier_date` | 1,783 |
| `order_delivered_customer_date` | 2,965 |

### Data Treatment

These missing timestamps were preserved as SQL `NULL` values rather than replaced with fabricated dates.

Missing values are not automatically treated as invalid records because some order statuses may legitimately lack particular lifecycle timestamps.

## ⚠️ 7. Date Consistency Audit

The order lifecycle timestamps were examined for chronological consistency.

| Validation Rule | Violations |
|---|---:|
| Approval before purchase | 0 |
| Carrier handoff before purchase | 166 |
| Delivery before purchase | 0 |
| Delivery before carrier handoff | 23 |
| Review answered before creation | 0 |

<details>
<summary><strong>🔎 Detailed anomaly interpretation</strong></summary>

**Carrier handoff before purchase — 166 cases**

The recorded carrier handoff timestamp precedes the purchase timestamp.

**Delivery before carrier handoff — 23 cases**

The recorded customer delivery timestamp precedes the carrier handoff timestamp.

**Combined impact**

- Total unique affected orders: **189**
- Overlap between the two order-date anomaly groups: **0**
- Total violations across the two rules: **189**

The underlying causes could not be confirmed from the available source data.

</details>

<kbd>ANOMALIES DOCUMENTED</kbd>

## 🛡️ 8. Data Quality Treatment Decisions

The audit follows a source-preserving data quality strategy.

| Data Quality Issue | Treatment Decision |
|---|---|
| Missing mandatory keys | No missing or blank keys detected |
| Duplicate review identifiers | Preserve all source records |
| Missing timestamps | Retain as `NULL` |
| Invalid numeric formats | None detected in tested columns |
| Invalid timestamp formats | None detected in tested columns |
| Chronological anomalies | Preserve and document |
| Uncertain anomaly causes | Do not assume or fabricate explanations |

### Key Design Principles

1. Preserve original source records.
2. Avoid deleting records solely because they contain anomalies.
3. Use appropriate database constraints and surrogate identifiers.
4. Keep missing values distinct from invalid values.
5. Represent identified anomalies through quality flags in analytical workflows.
6. Document unresolved issues transparently.

## 📋 9. Final Audit Summary

| Audit Area | Outcome |
|---|---|
| CSV staging ingestion | Completed |
| Mandatory key validation | Passed |
| Duplicate key validation | Passed with documented review exception |
| Numeric format validation | Passed |
| Timestamp format validation | Passed |
| Missing timestamp investigation | Documented |
| Date consistency validation | Anomalies documented |
| Source record preservation | Maintained |

## ✅ 10. Conclusion

The PostgreSQL staging layer successfully loaded **1,550,922 records across nine source datasets**.

Mandatory-key, numeric-format, and timestamp-format validations passed. Duplicate review identifiers and chronological timestamp anomalies were investigated and documented.

No suspicious source records were silently deleted. Missing timestamps and unresolved anomalies were preserved according to the project's data quality strategy.

**Final assessment:** The staging layer was suitable for controlled production loading, with the documented exceptions carried forward for production validation and analytical interpretation.

---

<p align="center">
  <strong>Data Integrity • Source Preservation • Transparent Validation</strong>
</p>

<p align="center">
  <sub>Enterprise E-Commerce Database & Business Analytics | PostgreSQL | SQL | Python</sub>
</p>