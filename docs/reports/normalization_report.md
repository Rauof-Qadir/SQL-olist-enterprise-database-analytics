# 🗄️ Database Normalization & Design Report

<p align="center">
  <strong>Relational Database Design | 1NF · 2NF · 3NF | PostgreSQL</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/1NF-Passed-success?style=flat-square" />
  <img src="https://img.shields.io/badge/2NF-Empirical_Audit-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/3NF-Implemented-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square" />
</p>

---

## 1. 🎯 Objective

The objective of this normalization exercise was to design a structured relational database for the **Brazilian Olist E-Commerce Public Dataset**.

The design aims to:

- Reduce unnecessary data duplication.
- Organize attributes according to their logical dependencies.
- Establish clear relationships between business entities.
- Improve data consistency and maintainability.
- Support reliable SQL analytics and reporting.
- Preserve important source-data anomalies without silently discarding records.

The resulting database was implemented in PostgreSQL using eight core production tables.

## 2. 🧱 First Normal Form (1NF)

### Objective

Ensure that each table contains atomic values, with no repeating groups, and that each record can be uniquely identified.

### Order Items Analysis

The `order_items` table represents individual product lines within customer orders.

| Audit Metric | Result |
|---|---:|
| Total records | 112,650 |
| Columns | 7 |
| Composite key | `(order_id, order_item_id)` |
| Duplicate composite keys | 0 |
| NULL values | 0 |

**Design decision:**

The combination of `order_id` and `order_item_id` uniquely identifies each order-item record.

### Result

<badge color="success">Structural audit passed</badge>

The order-items structure satisfies the tested 1NF requirements.

## 3. 🔗 Second Normal Form (2NF)

### Objective

Ensure that non-key attributes depend on the entire candidate key rather than only part of a composite key.

### Composite Key Analysis

Two production tables use composite primary keys:

| Table | Composite Primary Key |
|---|---|
| `order_items` | `(order_id, order_item_id)` |
| `payments` | `(order_id, payment_sequential)` |

The implemented audit examined the relevant attributes for partial dependencies.

### Findings

- No partial dependencies were detected in the tested attributes.
- Order-item attributes are associated with the complete order-item key.
- Payment attributes are associated with the complete payment key.

### Result

<badge color="success">Empirical dependency audit passed</badge>

**Note:** This is an empirical audit of the tested schema and attributes, not a formal mathematical proof of every possible functional dependency.

## 4. 🏗️ Third Normal Form (3NF)

### Objective

Reduce transitive dependencies by separating logically independent entities and storing their attributes in appropriate relational tables.

### Normalization Decisions

| Design Decision | Implementation |
|---|---|
| Customer information separated from orders | `customers` |
| Seller information separated from order items | `sellers` |
| Product information separated from order items | `products` |
| Category information separated from products | `categories` |
| Category translations stored with categories | `categories` |
| Payment information separated from orders | `payments` |
| Review records separated from orders | `reviews` |

### Example: Product and Category Separation

Instead of repeatedly storing category descriptions with product records, category information is maintained in a dedicated `categories` table.

The `products` table references the category through `category_id`.

This reduces repeated category information and establishes a clear relationship between products and categories.

### Result

<badge color="success">Normalized architecture implemented</badge>

The database design separates the major business entities and their attributes into dedicated relational tables.

## 5. 🔍 Data Quality & Design Decisions

Normalization was performed alongside source-data quality investigation.

The following decisions preserve source integrity:

| Data Quality Finding | Design Decision |
|---|---|
| Two untranslated source categories | Preserve category records; English translation can remain NULL |
| 610 products with missing categories | Preserve products with NULL `category_id` |
| Duplicate source review IDs | Use a surrogate identity key for review records |
| ZIP prefixes are not unique | Do not enforce ZIP-based foreign keys to geolocation |
| Incomplete geographic reference coverage | Preserve source records without forcing invalid relationships |

### Important Review Design Decision

The source `review_id` was not assumed to be unique.

The production `reviews` table therefore uses a surrogate identity primary key, `review_record_id`, while preserving the original source identifier.

This prevents the loss of valid review records during database loading.

## 6. 🗂️ Final Relational Database Design

The final production schema contains eight core tables.

| # | Production Table | Primary Key |
|---:|---|---|
| 1 | `customers` | `customer_id` |
| 2 | `orders` | `order_id` |
| 3 | `order_items` | `(order_id, order_item_id)` |
| 4 | `products` | `product_id` |
| 5 | `sellers` | `seller_id` |
| 6 | `payments` | `(order_id, payment_sequential)` |
| 7 | `reviews` | `review_record_id` |
| 8 | `categories` | `category_id` |

### Referential Integrity

Seven foreign-key relationships were audited:

- `orders` → `customers`
- `order_items` → `orders`
- `order_items` → `products`
- `order_items` → `sellers`
- `payments` → `orders`
- `reviews` → `orders`
- `products` → `categories`

<badge color="success">7 of 7 relationships passed</badge>

**Final audit result:** Zero orphan records across all seven audited relationships.

## 7. 📊 Normalization Summary

| Normal Form | Assessment | Result |
|---|---|---|
| 1NF | Atomic structure and tested key uniqueness | Passed |
| 2NF | Empirical partial-dependency investigation | Passed |
| 3NF | Entity separation and normalized architecture | Implemented |

## 8. 🏁 Final Status

<badge color="success">Completed</badge>

The logical database design and PostgreSQL physical implementation are complete.

Completed activities:

- [x] First Normal Form structural audit
- [x] Second Normal Form dependency investigation
- [x] Third Normal Form design
- [x] Production relational schema implementation
- [x] Primary and foreign key implementation
- [x] Data quality decisions documented
- [x] Referential integrity audits
- [x] Final eight-table production architecture

## 9. 📚 Related Documentation

- [Database Entity Relationship Diagram](../erd/olist_erd.md)
- [Production Data Dictionary](../data_dictionary/data_dictionary.md)
- [Foreign Key Audit Report](foreign_key_audit.md)
- [Staging Data Quality Report](staging_data_quality_audit.md)

---

<p align="center">
  <strong>Database Design & Normalization</strong>
  <br />
  Enterprise E-Commerce Database & Business Analytics
  <br />
  PostgreSQL · SQL · Data Quality · Relational Modeling
</p>