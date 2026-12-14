# Enterprise E-Commerce Database & Business Analytics

A PostgreSQL-based e-commerce analytics project built using the Brazilian Olist E-Commerce Public Dataset. This project demonstrates relational database design, data quality auditing, SQL analytics, business intelligence, and query performance optimization.

## Project Overview

The objective of this project is to transform raw e-commerce data into a structured relational database and develop analytical insights that help understand sales performance, customer behavior, product performance, payments, sellers, and delivery operations.

**Key highlights**
- 1.55 million raw staging records processed.
- 550,811 records loaded into 8 production tables.
- 7 foreign-key relationships audited with zero orphan records.
- 20+ business analytics views.
- Data quality, normalization, and integrity checks.
- Query performance analysis using `EXPLAIN ANALYZE`.
- Selective date filtering optimized with a B-tree index.

## Technology Stack

- **Database:** PostgreSQL
- **Database Management:** pgAdmin 4
- **Languages:** SQL, Python
- **Data Processing:** Python, pandas
- **Version Control:** Git and GitHub

## Dataset

The project uses the Brazilian Olist E-Commerce Public Dataset, containing customer, order, product, seller, payment, review, and geolocation information.

The dataset contains approximately 100,000 orders from 2016–2018.

## Database Architecture

The production database contains 8 relational tables:

| Table | Records |
|---|---:|
| customers | 99,441 |
| sellers | 3,095 |
| categories | 73 |
| orders | 99,441 |
| products | 32,951 |
| order_items | 112,650 |
| payments | 103,886 |
| reviews | 99,224 |
| **Total** | **550,811** |

The database uses primary keys, foreign keys, composite keys, identity columns, and check constraints to maintain relational integrity.

## Data Quality & Integrity

The project includes:
- Raw staging data validation.
- Mandatory key and uniqueness checks.
- Numeric and timestamp format validation.
- Duplicate and anomaly investigations.
- Foreign-key relationship audits.
- Missing-value handling.
- Referential integrity validation.

**Final integrity audit:** All 7 audited relationships returned zero orphan records.

Source-data anomalies and missing values were preserved where appropriate rather than silently deleting records.

## SQL Analytics

Business analysis was developed through beginner, intermediate, advanced, and business analytics SQL.

Key analytical areas include:

- Monthly sales and revenue trends.
- Customer retention and repeat purchasing.
- Customer segmentation and RFM analysis.
- Product and category performance.
- Seller performance.
- Payment method analysis.
- Order status and cancellation analysis.
- Delivery performance.
- Customer review analysis.
- Geographic sales performance.
- Revenue and freight analysis.
- Customer acquisition and retention trends.

## Key Business Findings

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Delivered order rate | 97.02% |
| Canceled orders | 625 |
| Total order items | 112,650 |
| Product revenue | $13,591,643.70 |
| Freight value | $2,251,909.54 |
| Product revenue + freight | $15,843,553.24 |
| Unique customers | 96,096 |
| Review records | 99,224 |
| Average review score | 4.09 / 5 |

### Selected Insights

1. **Geographic concentration:** São Paulo generated approximately 38.28% of product revenue.
2. **Category performance:** Health & Beauty was the leading category, generating approximately $1.26 million.
3. **Payment behavior:** Credit cards represented approximately 78.34% of recorded payment value.
4. **Customer retention:** 2,997 unique customers placed multiple orders across the full order population.
5. **Delivery performance:** Average delivery time for delivered orders with both relevant timestamps was approximately 12.56 days.
6. **Customer reviews:** Approximately 77.07% of review records had scores of 4 or 5.

*Note: These are descriptive findings from the available dataset, not evidence of causal relationships.*

## Query Performance Optimization

Query performance was evaluated using PostgreSQL `EXPLAIN (ANALYZE, BUFFERS, VERBOSE)`.

An index was created on the order purchase timestamp:

```sql
CREATE INDEX idx_orders_purchase_timestamp
ON public.orders (order_purchase_timestamp);
```

A selective January 2018 query used a Bitmap Index Scan and Bitmap Heap Scan.

The six-month query continued to use sequential scans, demonstrating that index usefulness depends on query selectivity and the execution plan chosen by PostgreSQL.

## Important Analytical Notes

- Product revenue is calculated using `order_items.price`.
- Freight is reported separately.
- The dataset does not provide product cost of goods sold (COGS), so profit is not calculated.
- Repeat customer analysis uses `customer_unique_id`.
- Customer retention views may use the item-bearing-order population; their denominator differs from all-order customer KPIs.
- Delivery and review metrics use their respective available records and timestamps.

## Project Structure

```text
olist-enterprise-database-analytics/
│
├── data/
│   ├── raw/
│   ├── staging/
│   └── processed/
│
├── database/
│   ├── schema/
│   ├── tables/
│   └── constraints/
│
├── sql/
│   ├── 01_beginner/
│   ├── 02_intermediate/
│   ├── 03_advanced/
│   ├── 04_business_analytics/
│   ├── 05_optimization/
│   ├── 06_views/
│   └── 07_data_quality/
│
├── docs/
│   ├── erd/
│   ├── data_dictionary/
│   ├── reports/
│   └── screenshots/
│
├── tests/
└── business_insights/
```

## Project Status

**Core database development and SQL analytics completed.**

Final documentation, visual evidence, and repository presentation are being prepared.

## Dataset Attribution

Dataset: Brazilian E-Commerce Public Dataset by Olist, available on Kaggle.

Please refer to the original dataset source and its terms of use before redistribution.

---

**Author:** Rauof Qadir
**Project:** Enterprise E-Commerce Database & Business Analytics