
# Olist E-Commerce Database — ERD

## 1. Project Overview

This document describes the proposed relational database architecture
for the Olist Brazilian E-Commerce dataset.

## 2. Core Entities

1. Customers
2. Orders
3. Order Items
4. Products
5. Sellers
6. Payments
7. Reviews
8. Categories

## 3. Relationship Summary

| Parent | Child | Relationship |
|---|---|---|
| Customers | Orders | 1:1 |
| Orders | Order Items | 1:N |
| Products | Order Items | 1:N |
| Sellers | Order Items | 1:N |
| Orders | Payments | 1:N |
| Orders | Reviews | 1:N |
| Categories | Products | 1:N |

## 4. Design Decisions

- Order items use a composite primary key.
- Payments use a composite primary key.
- Reviews use a generated surrogate primary key.
- Review source identifiers are not assumed to be unique.
- Category translations are optional.
- Products may have a NULL category.
- Geolocation ZIP prefixes are not enforced as foreign keys.
- Customer repeat-purchase analysis uses customer_unique_id.

## 5. Data Integrity

All proposed foreign key relationships are based on
the source dataset audit.

Unmatched geographic and category references
will be handled without deleting original source records.

## 6. Status

Initial logical ERD proposed.
Physical PostgreSQL implementation pending.


![ERD](image.png)