# 🏗️ Olist E-Commerce Database — Entity Relationship Diagram (ERD)

<p align="center">
  <strong>Relational Database Architecture & Design Documentation</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/Production_Tables-8-2ea44f?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Relationships-7-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Integrity_Audit-Passed-success?style=for-the-badge" />
</p>

---

## 📌 1. Architecture Overview

This document describes the logical and physical relational database architecture developed for the **Brazilian Olist E-Commerce Public Dataset**.

The database was designed to organize raw e-commerce data into structured relational entities while maintaining referential integrity, reducing unnecessary duplication, and supporting analytical queries.

The architecture covers eight production entities representing customers, orders, products, sellers, payments, reviews, and product categories.

### Database Summary

| Architecture Metric | Value |
|---|---:|
| Production tables | 8 |
| Production records | 550,811 |
| Audited foreign-key relationships | 7 |
| Orphan records in audited relationships | 0 |
| Database platform | PostgreSQL |

## 🗺️ 2. Entity Relationship Diagram

The following diagram represents the implemented production database structure.

![Olist E-Commerce Database ERD](image.png)

*The ERD illustrates the primary entities, key relationships, and relational structure of the production database.*

## 📦 3. Core Database Entities

| Entity | Primary Key | Purpose |
|---|---|---|
| `customers` | `customer_id` | Stores customer records and geographic attributes |
| `orders` | `order_id` | Stores order information and lifecycle timestamps |
| `order_items` | `order_id`, `order_item_id` | Stores products included in each order |
| `products` | `product_id` | Stores product attributes and category references |
| `sellers` | `seller_id` | Stores seller information and location attributes |
| `payments` | `order_id`, `payment_sequential` | Stores payment transactions associated with orders |
| `reviews` | `review_record_id` | Stores customer review records and scores |
| `categories` | `category_id` | Stores product category names and optional translations |

## 🔗 4. Relationship Architecture

The production database contains the following seven enforced foreign-key relationships.

| Parent Entity | Child Entity | Relationship | Foreign Key |
|---|---|---|---|
| Customers | Orders | 1:1 | `orders.customer_id` |
| Orders | Order Items | 1:N | `order_items.order_id` |
| Products | Order Items | 1:N | `order_items.product_id` |
| Sellers | Order Items | 1:N | `order_items.seller_id` |
| Orders | Payments | 1:N | `payments.order_id` |
| Orders | Reviews | 1:N | `reviews.order_id` |
| Categories | Products | 1:N | `products.category_id` |

### Relationship Explanations

**Customers → Orders**

Each source customer record is associated with one order record through `customer_id`. The database enforces this source-specific relationship using a unique constraint on `orders.customer_id`.

**Orders → Order Items**

An order can contain multiple product line items. Each order item references its parent order.

**Products → Order Items**

A product can appear in multiple order items across different orders.

**Sellers → Order Items**

A seller can fulfill multiple order items across the marketplace.

**Orders → Payments**

An order may contain multiple payment records, identified using payment sequence numbers.

**Orders → Reviews**

An order may have multiple review records. Source review identifiers are not assumed to be unique.

**Categories → Products**

A category can be associated with multiple products. Category references may be NULL when the source product category is missing.

## 🔑 5. Primary Key & Constraint Strategy

The database uses different key strategies depending on the structure of each entity.

| Table | Key Strategy |
|---|---|
| `customers` | Single-column primary key |
| `sellers` | Single-column primary key |
| `categories` | Generated identity primary key |
| `orders` | Single-column primary key and unique customer reference |
| `products` | Single-column primary key |
| `order_items` | Composite primary key |
| `payments` | Composite primary key |
| `reviews` | Generated surrogate identity primary key |

### Composite Primary Keys

**Order Items**

```sql
PRIMARY KEY (order_id, order_item_id)
```

This combination uniquely identifies each item within an order.

**Payments**

```sql
PRIMARY KEY (order_id, payment_sequential)
```

This combination uniquely identifies each payment sequence within an order.

### Review Surrogate Key

The review table uses a generated `review_record_id` as its primary key.

The source `review_id` is retained as a non-unique attribute because duplicate source identifiers were discovered during data quality investigations.

This approach preserves all original review records without incorrectly assuming source identifier uniqueness.

## 🧩 6. Important Database Design Decisions

The following decisions were made after inspecting and auditing the source dataset.

| Design Decision | Reason |
|---|---|
| Separate customer and order entities | Maintain relational structure |
| Composite key for order items | Identify individual order line items |
| Composite key for payments | Support multiple payment sequences |
| Surrogate key for reviews | Preserve duplicate source review identifiers |
| Nullable product category | Retain products with missing category information |
| Optional category translation | Preserve categories without English translations |
| No ZIP-to-geolocation foreign key | ZIP prefixes are not unique and geographic coverage is incomplete |
| `customer_unique_id` for repeat buyers | Identify customers across multiple source customer records |

### Customer Identity Consideration

The source dataset distinguishes between:

- `customer_id`: Customer identifier associated with an individual order record.
- `customer_unique_id`: Identifier used to recognize the same customer across multiple orders.

Therefore, repeat-purchase and customer retention analytics use `customer_unique_id` rather than treating each `customer_id` as a distinct real-world buyer.

### Geolocation Design Consideration

The source geolocation dataset contains repeated ZIP prefixes and incomplete coverage.

Consequently, customer and seller ZIP prefixes are retained as descriptive attributes rather than enforced foreign-key relationships.

## 🛡️ 7. Referential Integrity Validation

All seven implemented foreign-key relationships were audited against the source and production records.

| Relationship | Orphan Records | Result |
|---|---:|---|
| Products → Categories | 0 | PASS |
| Order Items → Sellers | 0 | PASS |
| Order Items → Products | 0 | PASS |
| Order Items → Orders | 0 | PASS |
| Payments → Orders | 0 | PASS |
| Reviews → Orders | 0 | PASS |
| Orders → Customers | 0 | PASS |
| **Total** | **0** | **ALL PASSED** |

The database preserves source-data anomalies and missing values where appropriate rather than silently removing records.

Additional quality investigations cover:

- Duplicate review identifiers.
- Missing product categories.
- Unmatched geographic ZIP prefixes.
- Missing timestamps.
- Inconsistent delivery date sequences.
- Source-level reference anomalies.

## 📐 8. Normalization Strategy

The database design was evaluated against the first three normal forms.

| Normal Form | Design Focus | Outcome |
|---|---|---|
| 1NF | Atomic values and identifiable records | Evaluated |
| 2NF | No observed partial dependencies on composite keys | Evaluated |
| 3NF | Separation of independent entity attributes and reference data | Evaluated |

The normalization analysis supports the separation of customers, orders, products, sellers, payments, reviews, and categories into distinct relational entities.

*The normalization report documents the empirical checks and their limitations.*

📄 [View Normalization Report](../reports/normalization_report.md)

## 🗄️ 9. Physical Database Implementation

The logical design was implemented in PostgreSQL.

Implementation files:

```text
database/
│
├── schema/
│   ├── 01_create_tables.sql
│   └── 02_create_staging_tables.sql
│
└── tables/
    ├── 01_load_customers.sql
    ├── 02_load_sellers.sql
    ├── 03_load_categories.sql
    ├── 04_load_orders.sql
    ├── 05_load_products.sql
    ├── 06_load_order_items.sql
    ├── 07_load_payments.sql
    └── 08_load_reviews.sql
```

The production implementation includes:

- PostgreSQL primary-key constraints.
- Foreign-key constraints.
- Composite primary keys.
- Unique constraints.
- Check constraints.
- Identity columns.
- Appropriate numeric, timestamp, and text data types.

## 📚 10. Related Documentation

| Document | Description |
|---|---|
| [Data Dictionary](../data_dictionary/data_dictionary.md) | Production table and column definitions |
| [Normalization Report](../reports/normalization_report.md) | Normalization evaluation |
| [Foreign Key Audit](../reports/foreign_key_audit.md) | Referential integrity validation |
| [Reference Data Audit](../reports/reference_data_quality_audit.md) | Category and geographic reference investigation |
| [Review Data Audit](../reports/review_data_quality_audit.md) | Review identifier and record investigation |
| [Staging Quality Audit](../reports/staging_data_quality_audit.md) | Raw staging validation |

---

## ✅ 11. Implementation Status

<p align="center">
  <img src="https://img.shields.io/badge/Logical_Design-Completed-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Physical_Implementation-Completed-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Referential_Integrity-Validated-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Documentation-Completed-success?style=flat-square" />
</p>

**Status: Completed**

The logical ERD, PostgreSQL production schema, ETL implementation, and referential integrity audits have been completed.

---

<p align="center">
  <strong>Database Architecture & Documentation</strong><br/>
  Enterprise E-Commerce Database & Business Analytics
</p>