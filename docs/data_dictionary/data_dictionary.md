# 🗂️ Database Data Dictionary

<p align="center">
  <strong>Enterprise E-Commerce Database & Business Analytics</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/Schema-public-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Production_Tables-8-2ea44f?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Documented_Columns-52-purple?style=for-the-badge" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Primary_Keys-8-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Foreign_Key_Relationships-7-brightgreen?style=flat-square" />
  <img src="https://img.shields.io/badge/Documentation-Complete-blue?style=flat-square" />
</p>

---

## 📌 Document Overview

This document provides a comprehensive reference for the PostgreSQL production database.

It describes the purpose of each table, column definitions, PostgreSQL data types, nullability, primary keys, foreign keys, and important database design decisions.

**Database:** `olist_enterprise_analytics`
**Schema:** `public`
**Production Tables:** 8
**Total Columns:** 52
**Total Production Records:** 550,811

### 📑 Table of Contents

| # | Table | Purpose |
|---|---|---|
| 01 | [Categories](#1-categories) | Product category classification |
| 02 | [Customers](#2-customers) | Customer and geographic information |
| 03 | [Orders](#3-orders) | Order lifecycle and status |
| 04 | [Order Items](#4-order-items) | Individual order line items |
| 05 | [Products](#5-products) | Product attributes and categories |
| 06 | [Sellers](#6-sellers) | Seller and geographic information |
| 07 | [Payments](#7-payments) | Order payment transactions |
| 08 | [Reviews](#8-reviews) | Customer review records |

### 🔑 Database Notation

| Notation | Meaning |
|---|---|
| **PK** | Primary Key |
| **FK** | Foreign Key |
| **NN** | NOT NULL |
| **NULL** | Nullable column |
| **Composite PK** | Primary key formed by multiple columns |

---

## 🏗️ Production Database Tables

### 1. Categories

<kbd>REFERENCE TABLE</kbd>

**Purpose:** Stores product category classifications and their English translations.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `category_id` | INTEGER | NOT NULL | PK | Unique category identifier. |
| `category_name` | VARCHAR(100) | NOT NULL | — | Original product category name. |
| `category_name_english` | VARCHAR(100) | NULL | — | English translation of the category name. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- `category_id` uniquely identifies each category.
- English translations are nullable because not every source category has a translation.
- Referenced by `products.category_id`.

</details>

---

### 2. Customers

<kbd>MASTER TABLE</kbd>

**Purpose:** Stores customer identifiers and geographic information.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `customer_id` | VARCHAR(32) | NOT NULL | PK | Unique customer record identifier. |
| `customer_unique_id` | VARCHAR(32) | NOT NULL | — | Identifier used to recognize the same customer across orders. |
| `customer_zip_code_prefix` | VARCHAR(5) | NULL | — | Customer ZIP code prefix. |
| `customer_city` | VARCHAR(100) | NULL | — | Customer city. |
| `customer_state` | CHAR(2) | NULL | — | Customer state abbreviation. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- `customer_id` identifies an individual customer record.
- `customer_unique_id` identifies the same customer across multiple orders.
- Repeat-purchase analysis uses `customer_unique_id`.
- ZIP prefixes are stored as character data to preserve identifier formatting.

</details>

---

### 3. Orders

<kbd>TRANSACTION TABLE</kbd>

**Purpose:** Stores order-level information, customer references, order status, and order lifecycle timestamps.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `order_id` | VARCHAR(32) | NOT NULL | PK | Unique order identifier. |
| `customer_id` | VARCHAR(32) | NOT NULL | FK | Customer reference to `customers.customer_id`. |
| `order_status` | VARCHAR(20) | NOT NULL | — | Recorded order status. |
| `order_purchase_timestamp` | TIMESTAMP | NULL | — | Timestamp when the order was placed. |
| `order_approved_at` | TIMESTAMP | NULL | — | Timestamp when order/payment approval was recorded. |
| `order_delivered_carrier_date` | TIMESTAMP | NULL | — | Timestamp when the order was handed to the carrier. |
| `order_delivered_customer_date` | TIMESTAMP | NULL | — | Timestamp when customer delivery was recorded. |
| `order_estimated_delivery_date` | TIMESTAMP | NULL | — | Estimated customer delivery timestamp. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- Each order references a customer through `customer_id`.
- The customer relationship is enforced through a foreign key.
- Order lifecycle timestamps are nullable to preserve incomplete source records.
- The recorded timestamps support delivery duration and delay analysis.

</details>

---

### 4. Order Items

<kbd>TRANSACTION DETAIL TABLE</kbd>

**Purpose:** Stores individual product line items belonging to customer orders.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `order_id` | VARCHAR(32) | NOT NULL | PK, FK | Order reference; part of the composite primary key. |
| `order_item_id` | INTEGER | NOT NULL | PK | Item sequence within an order. |
| `product_id` | VARCHAR(32) | NOT NULL | FK | Product reference to `products.product_id`. |
| `seller_id` | VARCHAR(32) | NOT NULL | FK | Seller reference to `sellers.seller_id`. |
| `shipping_limit_date` | TIMESTAMP | NULL | — | Seller shipping deadline. |
| `price` | NUMERIC(10,2) | NOT NULL | — | Product item price. |
| `freight_value` | NUMERIC(10,2) | NOT NULL | — | Freight amount associated with the item. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- Composite primary key: (`order_id`, `order_item_id`).
- Each item belongs to an existing order.
- Each item references an existing product and seller.
- `price` and `freight_value` are stored separately to support revenue and freight analysis.
- This table resolves the many-to-many relationship between orders and products.

</details>

---

### 5. Products

<kbd>MASTER TABLE</kbd>

**Purpose:** Stores product attributes, physical dimensions, and category classification.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `product_id` | VARCHAR(32) | NOT NULL | PK | Unique product identifier. |
| `category_id` | INTEGER | NULL | FK | Category reference to `categories.category_id`. |
| `product_name_length` | INTEGER | NULL | — | Product name character length. |
| `product_description_length` | INTEGER | NULL | — | Product description character length. |
| `product_photos_qty` | INTEGER | NULL | — | Number of product photos. |
| `product_weight_g` | NUMERIC(10,2) | NULL | — | Product weight in grams. |
| `product_length_cm` | NUMERIC(10,2) | NULL | — | Product length in centimeters. |
| `product_height_cm` | NUMERIC(10,2) | NULL | — | Product height in centimeters. |
| `product_width_cm` | NUMERIC(10,2) | NULL | — | Product width in centimeters. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- Each product is identified by `product_id`.
- `category_id` is nullable to preserve products with missing source category information.
- Physical dimensions and weight support product-level analysis.
- Product category information is maintained separately in the categories table.

</details>

---

### 6. Sellers

<kbd>MASTER TABLE</kbd>

**Purpose:** Stores seller identifiers and geographic information.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `seller_id` | VARCHAR(32) | NOT NULL | PK | Unique seller identifier. |
| `seller_zip_code_prefix` | VARCHAR(5) | NULL | — | Seller ZIP code prefix. |
| `seller_city` | VARCHAR(100) | NULL | — | Seller city. |
| `seller_state` | CHAR(2) | NULL | — | Seller state abbreviation. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- `seller_id` uniquely identifies each seller.
- Seller geographic attributes support state and city-level performance analysis.
- ZIP prefixes are stored as character identifiers.

</details>

---

### 7. Payments

<kbd>TRANSACTION TABLE</kbd>

**Purpose:** Stores payment transactions associated with customer orders.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `order_id` | VARCHAR(32) | NOT NULL | PK, FK | Order reference; part of the composite primary key. |
| `payment_sequential` | INTEGER | NOT NULL | PK | Payment sequence within an order. |
| `payment_type` | VARCHAR(30) | NOT NULL | — | Payment method or type. |
| `payment_installments` | INTEGER | NOT NULL | — | Number of payment installments. |
| `payment_value` | NUMERIC(10,2) | NOT NULL | — | Recorded payment amount. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- Composite primary key: (`order_id`, `payment_sequential`).
- One order may have multiple payment records.
- Payment transactions reference the orders table.
- Payment methods and values support payment behavior and revenue analysis.

</details>

---

### 8. Reviews

<kbd>TRANSACTION DETAIL TABLE</kbd>

**Purpose:** Stores customer review records associated with orders.

| Column | Data Type | Nullability | Key | Description |
|---|---|---|---|---|
| `review_record_id` | BIGINT | NOT NULL | PK | Database-generated unique review record identifier. |
| `review_id` | VARCHAR(32) | NULL | — | Original source review identifier; not unique in source data. |
| `order_id` | VARCHAR(32) | NOT NULL | FK | Order reference to `orders.order_id`. |
| `review_score` | INTEGER | NULL | — | Customer review score on a 1–5 scale. |
| `review_comment_title` | TEXT | NULL | — | Review comment title. |
| `review_comment_message` | TEXT | NULL | — | Review comment message. |
| `review_creation_date` | TIMESTAMP | NULL | — | Review creation timestamp. |
| `review_answer_timestamp` | TIMESTAMP | NULL | — | Review response timestamp. |

<details>
<summary><strong>Table Design Notes</strong></summary>

- `review_record_id` is a database-generated surrogate primary key.
- Source `review_id` values are not unique, so they are not used as the primary key.
- Multiple review records can be associated with an order.
- Original source review identifiers are preserved for traceability.
- Review scores and timestamps support customer feedback analysis.

</details>

---

## 🔑 Primary Key & Foreign Key Reference

### Primary Key Summary

| Table | Primary Key | Key Type |
|---|---|---|
| `categories` | `category_id` | Single-column |
| `customers` | `customer_id` | Single-column |
| `sellers` | `seller_id` | Single-column |
| `orders` | `order_id` | Single-column |
| `products` | `product_id` | Single-column |
| `order_items` | `order_id`, `order_item_id` | Composite |
| `payments` | `order_id`, `payment_sequential` | Composite |
| `reviews` | `review_record_id` | Single-column |

### Foreign Key Relationships

| Child Table | Foreign Key | Parent Table | Referenced Column |
|---|---|---|---|
| `orders` | `customer_id` | `customers` | `customer_id` |
| `products` | `category_id` | `categories` | `category_id` |
| `order_items` | `order_id` | `orders` | `order_id` |
| `order_items` | `product_id` | `products` | `product_id` |
| `order_items` | `seller_id` | `sellers` | `seller_id` |
| `payments` | `order_id` | `orders` | `order_id` |
| `reviews` | `order_id` | `orders` | `order_id` |

<kbd>INTEGRITY RESULT</kbd>

**All 7 audited foreign-key relationships passed with zero orphan records.**

---

## 🧩 Database Design & Implementation Decisions

| Design Decision | Implementation | Reason |
|---|---|---|
| Customer identification | `customer_unique_id` | Supports repeat customer analysis across order records. |
| Order item identity | Composite primary key | Identifies individual items within each order. |
| Payment identity | Composite primary key | Allows multiple payment sequences per order. |
| Review identity | Surrogate `review_record_id` | Preserves source records despite duplicate source review IDs. |
| Missing categories | Nullable `products.category_id` | Preserves products with incomplete category information. |
| ZIP code storage | VARCHAR(5) | Preserves identifier formatting and leading zeros. |
| Timestamp storage | TIMESTAMP WITHOUT TIME ZONE | Matches the implemented PostgreSQL schema. |
| Referential integrity | Foreign key constraints | Maintains valid relationships between production tables. |

### Additional Data Integrity Rules

The production schema also uses check constraints for applicable business rules, including:

- Non-negative product prices and freight values.
- Positive order item and payment sequence numbers.
- Valid review scores between 1 and 5.
- Non-negative product dimensions and weight.
- Non-negative payment installment counts.

---

## 📐 Database Relationship Overview

The production schema represents these major relationships:

- Customers → Orders
- Categories → Products
- Orders → Order Items
- Products → Order Items
- Sellers → Order Items
- Orders → Payments
- Orders → Reviews

The `order_items` table acts as the bridge between orders and products, while preserving seller-level transaction details.

📄 **Related documentation:** [Entity Relationship Diagram](../erd/olist_erd.md)

---

## 📚 Related Project Resources

| Document | Description |
|---|---|
| [Project README](../../README.md) | Project overview and architecture |
| [ERD Documentation](../erd/olist_erd.md) | Database relationship model |
| [Normalization Report](../reports/normalization_report.md) | 1NF, 2NF, and 3NF analysis |
| [Foreign Key Audit](../reports/foreign_key_audit.md) | Referential integrity validation |
| [Staging Data Quality Audit](../reports/staging_data_quality_audit.md) | Raw staging validation |
| [Reference Data Quality Audit](../reports/reference_data_quality_audit.md) | Reference data investigation |
| [Review Data Quality Audit](../reports/review_data_quality_audit.md) | Review source anomaly investigation |
| [Business Insights](../../business_insights/key_business_insights.md) | Business analysis findings |

---

## ✅ Documentation Status

<p>
  <img src="https://img.shields.io/badge/Schema_Reference-Complete-success?style=flat-square" />
  <img src="https://img.shields.io/badge/Column_Definitions-52-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/Production_Tables-8-purple?style=flat-square" />
</p>

This data dictionary is based on the PostgreSQL production schema retrieved from `information_schema.columns`.

It documents the implemented production tables, column data types, nullability, primary keys, foreign keys, and database design decisions.

**Project:** Enterprise E-Commerce Database & Business Analytics
**Database:** `olist_enterprise_analytics`
**Schema:** `public`
**Author:** Rauof Qadir

---

<p align="center">
  <strong>Accurate database documentation is the foundation of reliable analytics.</strong>
</p>