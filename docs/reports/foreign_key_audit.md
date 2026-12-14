# 🔗 Foreign Key & Referential Integrity Audit

## 1. Executive Summary

This audit evaluates referential integrity across the Olist e-commerce relational database and investigates source-data gaps in category translations and geographic reference data.

The objective is to ensure that transactional records maintain valid relationships while preserving legitimate source records and documenting reference-data limitations.

### Audit Results

| Audit Metric | Result |
|---|---:|
| Production tables | 8 |
| Enforced FK relationships audited | 7 |
| Relationships passed | 7 |
| Orphan records | 0 |
| Untranslated source categories | 2 |
| Unmatched customer ZIP prefixes | 157 |
| Unmatched seller ZIP prefixes | 7 |

<details>
<summary><strong>Final Referential Integrity Status</strong></summary>

**PASS — All seven enforced transactional relationships returned zero orphan records.**

Category translation and geographic lookup gaps were investigated separately and do not invalidate the transactional foreign-key results.

</details>

---

## 2. Transactional Foreign-Key Validation

The following relationships were tested for missing parent references.

| Child Table | Parent Table | Validation Result |
|---|---|---|
| `orders` | `customers` | PASS |
| `order_items` | `orders` | PASS |
| `order_items` | `products` | PASS |
| `order_items` | `sellers` | PASS |
| `payments` | `orders` | PASS |
| `reviews` | `orders` | PASS |
| `products` | `categories` | PASS |

### Validation Outcome

| Metric | Result |
|---|---:|
| Total relationships tested | 7 |
| Passed relationships | 7 |
| Failed relationships | 0 |
| Missing parent references | 0 |

**Conclusion:** Every audited transactional foreign-key relationship passed validation with zero orphan records.

---

## 3. Reference-Data Coverage Investigation

Some source attributes could not be fully matched against their corresponding reference datasets. These cases were investigated independently rather than treated as transactional referential-integrity failures.

### 3.1 Product Category Translation

The original category translation dataset contains 71 translated category keys, while the source product data contains two additional category values.

**Untranslated categories:**

- `pc_gamer`
- `portateis_cozinha_e_preparadores_de_alimentos`

**Investigation finding:**

Two source category names do not have corresponding English translations in the supplied translation dataset.

**Design decision:**

- Preserve the original source category values.
- Maintain the complete source category master.
- Allow the English translation attribute to remain NULL when unavailable.
- Avoid deleting products because a translation is missing.

This approach separates category identity from optional translated labels.

### 3.2 Customer Geolocation Coverage

The customer reference-data audit identified:

| Metric | Result |
|---|---:|
| Distinct unmatched ZIP prefixes | 157 |
| Affected customer rows | 278 |

**Design decision:**

- Preserve original customer ZIP prefixes.
- Do not enforce a direct foreign key to raw geolocation records.
- Treat ZIP prefixes as geographic lookup attributes rather than unique customer identifiers.
- Investigate unmatched geographic references separately.

The geolocation dataset may contain multiple coordinates for a ZIP prefix, so ZIP prefixes cannot safely serve as unique parent keys.

### 3.3 Seller Geolocation Coverage

The seller reference-data audit identified:

| Metric | Result |
|---|---:|
| Distinct unmatched ZIP prefixes | 7 |

**Design decision:**

- Preserve original seller ZIP prefixes.
- Do not enforce a direct foreign key to raw geolocation records.
- Maintain geographic reference data separately from seller identity.
- Avoid dropping seller records because of incomplete geographic coverage.

---

## 4. Database Design Decisions

The audit established the following design principles:

| Design Principle | Implementation Decision |
|---|---|
| Source data preservation | Do not silently delete valid source records |
| Transactional integrity | Enforce validated primary and foreign keys |
| Optional translations | Allow missing English category labels |
| Geographic references | Keep ZIP prefixes as lookup attributes |
| Non-unique geographic keys | Avoid direct FK enforcement against non-unique ZIP prefixes |
| Data quality transparency | Document unmatched values and affected row counts |
| Referential integrity | Validate child-to-parent relationships independently |

### Why Geolocation Was Not Used as a Direct Foreign-Key Parent

The geolocation dataset contains multiple coordinate records for the same ZIP prefix.

A foreign key requires a referenced candidate key to be unique. Since ZIP prefixes are not unique in the raw geolocation data, a direct relationship would be inappropriate without a separate geographic reference model.

---

## 5. Final Audit Conclusion

The production database satisfies the tested transactional referential-integrity requirements.

- All seven enforced foreign-key relationships passed.
- No orphan records were identified in the audited relationships.
- Two category translation gaps were documented.
- Customer and seller geographic lookup gaps were preserved and investigated separately.
- No valid business records were removed to force artificial lookup completeness.

**Final decision:** The transactional database relationships are validated. Remaining category and geographic coverage limitations are documented as reference-data quality considerations rather than transactional integrity failures.

---

**Audit Scope:** Olist Brazilian E-Commerce Public Dataset
**Database:** `olist_enterprise_analytics`
**Database Platform:** PostgreSQL
**Project:** Enterprise E-Commerce Database & Business Analytics