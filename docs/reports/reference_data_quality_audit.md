# 🔎 Reference Data Quality Audit

<p align="center">
  <strong>Reference Integrity • Data Completeness • Database Design Decisions</strong>
</p>

<p align="center">
  ![Audit](https://img.shields.io/badge/Audit-Completed-success?style=for-the-badge)
  ![Data Quality](https://img.shields.io/badge/Data_Quality-Reference_Audit-blue?style=for-the-badge)
  ![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
</p>

---

## 📌 1. Audit Overview

This audit evaluates reference-data consistency across customer ZIP prefixes, seller ZIP prefixes, and product categories.

The objective is to identify unmatched reference values, understand source-data limitations, and make appropriate relational database design decisions without unnecessarily deleting or modifying original records.

### Audit Scope

| Reference Entity | Records Audited |
|---|---:|
| Customer ZIP Prefixes | 99,441 |
| Seller ZIP Prefixes | 3,095 |
| Product Categories | 32,951 products |

## 📍 2. Customer ZIP Prefix Audit

Customer ZIP prefixes were compared against the available geolocation reference data.

| Metric | Result |
|---|---:|
| Total customer records | 99,441 |
| Unmatched records | 278 |
| Distinct unmatched prefixes | 157 |
| Matched records | 99,163 |

**Sample unmatched ZIP prefixes:**

`72300`, `11547`, `64605`, `72465`, `07729`, `72904`, `35408`, `78554`, `73369`, `08980`

**Finding:** Some customer ZIP prefixes do not have a matching reference entry in the available geolocation dataset.

## 🏪 3. Seller ZIP Prefix Audit

Seller ZIP prefixes were also checked against the geolocation reference data.

| Metric | Result |
|---|---:|
| Total seller records | 3,095 |
| Unmatched records | 7 |
| Distinct unmatched prefixes | 7 |
| Matched records | 3,088 |

**Sample unmatched ZIP prefixes:**

`82040`, `91901`, `72580`, `02285`, `07412`, `71551`, `37708`

**Finding:** A small number of seller ZIP prefixes are absent from the available geolocation reference data.

## 🛍️ 4. Product Category Reference Audit

Product category values were compared against the category translation reference.

| Metric | Result |
|---|---:|
| Total products | 32,951 |
| Products with missing category | 610 |
| Unmatched category rows | 13 |
| Distinct untranslated categories | 2 |

**Untranslated category examples:**

- `pc_gamer`
- `portateis_cozinha_e_preparadores_de_alimentos`

**Finding:** The source category reference does not provide English translations for every category, and some products have no category assigned.

These conditions were preserved rather than silently removing affected products.

## 🏗️ 5. Database Design Decisions

The audit findings informed the following database design decisions:

| Data Quality Issue | Design Decision | Reason |
|---|---|---|
| Unmatched customer ZIP prefixes | No direct FK to geolocation | ZIP prefixes are not reliable unique reference keys |
| Unmatched seller ZIP prefixes | No direct FK to geolocation | Reference coverage is incomplete |
| Missing product categories | Allow `NULL` category references | Preserve products with incomplete source data |
| Untranslated categories | English translation remains optional | Translation is not required for category identity |
| Unmatched category values | Maintain a category master | Centralized category reference management |
| Original source values | Preserve source values | Maintain traceability and auditability |

### Key Architectural Decision

Customer and seller ZIP prefixes were not directly linked to the geolocation dataset through enforced foreign keys.

This avoids imposing referential constraints on a reference dataset that does not provide complete coverage or a guaranteed unique ZIP-prefix key.

A centralized category master table was implemented to manage category identity independently of optional English translations.

## 🛡️ 6. Data Governance Principles

The project follows these data governance principles:

- **Data preservation:** Original source records are retained.
- **No artificial integrity:** Unmatched records are not deleted just to force foreign-key compliance.
- **Traceability:** Transformations and design decisions are documented.
- **Controlled nullability:** Missing category references remain `NULL` where source information is unavailable.
- **Reference consistency:** Category identities are maintained centrally.
- **Transparent limitations:** Incomplete reference coverage is explicitly documented.

## 📊 7. Final Audit Summary

| Audit Area | Result |
|---|---|
| Customer ZIP reference | 278 unmatched rows |
| Seller ZIP reference | 7 unmatched rows |
| Product category reference | 13 unmatched category rows |
| Missing product categories | 610 |
| Untranslated category values | 2 |
| Customer/Seller ZIP foreign keys | Not enforced by design |
| Category master table | Implemented |
| Original source values | Preserved |

## ✅ Conclusion

The reference-data audit identified incomplete ZIP-prefix coverage, missing product categories, and untranslated category values.

Rather than forcing artificial referential integrity, the database design preserves original records and applies appropriate constraints only where the source data supports them.

This approach improves data reliability, maintains traceability, and makes the limitations of the underlying dataset explicit.

---

<p align="center">
  <strong>Data Quality • Referential Integrity • Responsible Database Design</strong>
</p>