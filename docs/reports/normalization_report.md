
# Database Normalization Report

## 1. Objective

Normalize the Olist Brazilian E-Commerce dataset
for a relational PostgreSQL database.

## 2. First Normal Form (1NF)

- Order items contain one product line per row.
- Composite key: (order_id, order_item_id).
- Duplicate composite keys: 0.
- Null values in order items: 0.

Status: Structural audit passed.

## 3. Second Normal Form (2NF)

- Order items use a composite primary key.
- Payments use a composite primary key.
- No partial dependencies were detected
  in the tested attributes.

Status: Empirical dependency audit passed.

## 4. Third Normal Form (3NF)

- Categories separated from products.
- Sellers separated from order items.
- Category translations stored in categories.
- Seller attributes stored in sellers.

Status: Proposed normalized architecture.

## 5. Data Quality Decisions

- Untranslated categories are preserved.
- Missing product categories remain NULL.
- Review source IDs are not assumed unique.
- Geographic ZIP references are not enforced
  as foreign keys.

## 6. Final Design

Eight core relational tables:

1. customers
2. orders
3. order_items
4. products
5. sellers
6. payments
7. reviews
8. categories

## 7. Status

Logical normalization design completed.
PostgreSQL physical implementation in progress.
