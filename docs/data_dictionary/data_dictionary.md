# Database Data Dictionary

## Enterprise E-Commerce Database & Business Analytics

This document describes the structure of the PostgreSQL production database, including table purposes, column definitions, data types, nullability, and key relationships.

**Database:** `olist_enterprise_analytics`
**Schema:** `public`
**Production tables:** 8
**Total columns:** 52

---

## 1. Categories

**Purpose:** Stores product category classifications and their English translations.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| category_id | INTEGER | No | Unique category identifier; Primary Key. |
| category_name | VARCHAR(100) | No | Original product category name. |
| category_name_english | VARCHAR(100) | Yes | English translation of the category name. |

## 2. Customers

**Purpose:** Stores customer identifiers and geographic information.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| customer_id | VARCHAR(32) | No | Unique customer record identifier; Primary Key. |
| customer_unique_id | VARCHAR(32) | No | Identifier used to recognize the same customer across orders. |
| customer_zip_code_prefix | VARCHAR(5) | Yes | Customer ZIP code prefix. |
| customer_city | VARCHAR(100) | Yes | Customer city. |
| customer_state | CHAR(2) | Yes | Customer state abbreviation. |

## 3. Orders

**Purpose:** Stores order-level information, customer references, status, and order lifecycle timestamps.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | No | Unique order identifier; Primary Key. |
| customer_id | VARCHAR(32) | No | Customer reference; Foreign Key to customers. |
| order_status | VARCHAR(20) | No | Current recorded order status. |
| order_purchase_timestamp | TIMESTAMP | Yes | Timestamp when the order was placed. |
| order_approved_at | TIMESTAMP | Yes | Timestamp when payment/order approval was recorded. |
| order_delivered_carrier_date | TIMESTAMP | Yes | Timestamp when the order was handed to the carrier. |
| order_delivered_customer_date | TIMESTAMP | Yes | Timestamp when the customer delivery was recorded. |
| order_estimated_delivery_date | TIMESTAMP | Yes | Estimated customer delivery timestamp. |

## 4. Order Items

**Purpose:** Stores individual product line items belonging to orders.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | No | Order reference; part of composite Primary Key and Foreign Key to orders. |
| order_item_id | INTEGER | No | Item sequence within an order; part of composite Primary Key. |
| product_id | VARCHAR(32) | No | Product reference; Foreign Key to products. |
| seller_id | VARCHAR(32) | No | Seller reference; Foreign Key to sellers. |
| shipping_limit_date | TIMESTAMP | Yes | Seller shipping deadline. |
| price | NUMERIC(10,2) | No | Product item price. |
| freight_value | NUMERIC(10,2) | No | Freight amount for the item. |

## 5. Products

**Purpose:** Stores product attributes and category classification.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| product_id | VARCHAR(32) | No | Unique product identifier; Primary Key. |
| category_id | INTEGER | Yes | Category reference; Foreign Key to categories. |
| product_name_length | INTEGER | Yes | Product name character length. |
| product_description_length | INTEGER | Yes | Product description character length. |
| product_photos_qty | INTEGER | Yes | Number of product photos. |
| product_weight_g | NUMERIC(10,2) | Yes | Product weight in grams. |
| product_length_cm | NUMERIC(10,2) | Yes | Product length in centimeters. |
| product_height_cm | NUMERIC(10,2) | Yes | Product height in centimeters. |
| product_width_cm | NUMERIC(10,2) | Yes | Product width in centimeters. |

## 6. Sellers

**Purpose:** Stores seller identifiers and geographic information.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| seller_id | VARCHAR(32) | No | Unique seller identifier; Primary Key. |
| seller_zip_code_prefix | VARCHAR(5) | Yes | Seller ZIP code prefix. |
| seller_city | VARCHAR(100) | Yes | Seller city. |
| seller_state | CHAR(2) | Yes | Seller state abbreviation. |

## 7. Payments

**Purpose:** Stores payment transactions associated with orders.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | No | Order reference; part of composite Primary Key and Foreign Key to orders. |
| payment_sequential | INTEGER | No | Payment sequence within an order; part of composite Primary Key. |
| payment_type | VARCHAR(30) | No | Payment method/type. |
| payment_installments | INTEGER | No | Number of payment installments. |
| payment_value | NUMERIC(10,2) | No | Recorded payment amount. |

## 8. Reviews

**Purpose:** Stores customer review records associated with orders.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| review_record_id | BIGINT | No | Database-generated unique review record identifier; Primary Key. |
| review_id | VARCHAR(32) | Yes | Original source review identifier; not unique in the source data. |
| order_id | VARCHAR(32) | No | Order reference; Foreign Key to orders. |
| review_score | INTEGER | Yes | Customer review score, on a 1–5 scale. |
| review_comment_title | TEXT | Yes | Review comment title. |
| review_comment_message | TEXT | Yes | Review comment message. |
| review_creation_date | TIMESTAMP | Yes | Review creation timestamp. |
| review_answer_timestamp | TIMESTAMP | Yes | Review response timestamp. |

---

## Primary Key and Foreign Key Summary

| Table | Primary Key | Foreign Key |
|---|---|---|
| categories | category_id | — |
| customers | customer_id | — |
| sellers | seller_id | — |
| orders | order_id | customer_id |
| products | product_id | category_id |
| order_items | order_id, order_item_id | order_id, product_id, seller_id |
| payments | order_id, payment_sequential | order_id |
| reviews | review_record_id | order_id |

## Important Database Design Notes

1. `order_items` uses a composite primary key consisting of `order_id` and `order_item_id`.
2. `payments` uses a composite primary key consisting of `order_id` and `payment_sequential`.
3. `reviews` uses a generated `review_record_id` because source `review_id` values are not unique.
4. `products.category_id` is nullable to preserve products with missing source category information.
5. Customer and seller ZIP prefixes are stored as character data because they are identifiers, not numeric quantities.
6. Timestamp columns use PostgreSQL `TIMESTAMP WITHOUT TIME ZONE`.
7. Customer repeat-purchase analysis uses `customer_unique_id`, rather than `customer_id`.

---

**Documentation status:** Based on the actual PostgreSQL production schema retrieved from `information_schema.columns`.