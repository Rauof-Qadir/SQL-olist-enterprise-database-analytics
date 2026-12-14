# 🛒 Enterprise E-Commerce Database & Business Analytics

<p align="center">
  <strong>A Production-Style PostgreSQL Analytics Project Using the Brazilian Olist E-Commerce Dataset</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/Python-Data_Auditing-3776AB?style=for-the-badge&logo=python&logoColor=white" />
  <img src="https://img.shields.io/badge/SQL-Analytics-orange?style=for-the-badge&logo=databricks&logoColor=white" />
  <img src="https://img.shields.io/badge/Project-Completed-success?style=for-the-badge" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Tables-8-2ea44f?style=flat-square" />
  <img src="https://img.shields.io/badge/Production_Records-550K%2B-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/SQL_Queries-100%2B-purple?style=flat-square" />
  <img src="https://img.shields.io/badge/Analytics_Views-20%2B-orange?style=flat-square" />
  <img src="https://img.shields.io/badge/Foreign_Key_Audits-7_Passed-brightgreen?style=flat-square" />
</p>

---

## 📌 Project Overview

This project transforms raw Brazilian e-commerce data into a structured relational database and builds an analytical environment for exploring business performance.

Built with **PostgreSQL, SQL, Python, and pandas**, it covers the complete database analytics workflow:

- Relational database design and schema development.
- Raw data ingestion and staging.
- Data profiling, quality auditing, and normalization.
- Primary key, foreign key, and constraint implementation.
- Advanced SQL analytics and business intelligence.
- Reusable analytical views.
- Query execution plan analysis and optimization.
- Technical documentation and business insights.

The goal is to demonstrate how raw operational data can be transformed into reliable, structured, and decision-supporting business information.


## 📊 Project at a Glance

| Project Metric | Result |
|---|---:|
| Raw staging records processed | **1,550,922** |
| Production relational tables | **8** |
| Production records | **550,811** |
| SQL analytical queries | **100+** |
| Business analytics views | **20+** |
| Audited foreign-key relationships | **7** |
| Orphan records across audited relationships | **0** |
| Source dataset period | **2016–2018** |

## 🧰 Technology Stack

<p>
  <img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/SQL-4479A1?style=flat-square&logo=mysql&logoColor=white" />
  <img src="https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white" />
  <img src="https://img.shields.io/badge/Pandas-150458?style=flat-square&logo=pandas&logoColor=white" />
  <img src="https://img.shields.io/badge/pgAdmin-326690?style=flat-square" />
  <img src="https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white" />
  <img src="https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white" />
</p>

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database and analytical queries |
| SQL | Data transformation, analytics, views, and optimization |
| Python | Dataset inspection and automated quality audits |
| pandas | Data profiling and validation |
| pgAdmin 4 | Database administration and query execution |
| Git & GitHub | Version control and project documentation |

## 🏗️ Database Architecture

The production database contains eight relational tables:

| Production Table | Records |
|---|---:|
| `customers` | 99,441 |
| `sellers` | 3,095 |
| `categories` | 73 |
| `orders` | 99,441 |
| `products` | 32,951 |
| `order_items` | 112,650 |
| `payments` | 103,886 |
| `reviews` | 99,224 |
| **Total** | **550,811** |

### Entity Relationship Diagram

The database architecture models customer orders, products, sellers, categories, payments, and reviews through relational constraints.

![Olist Database Entity Relationship Diagram](docs/erd/image.png)

📄 [View ERD Documentation](docs/erd/olist_erd.md)

### Database Design Highlights

- Primary keys and foreign keys.
- Composite primary keys for order items and payments.
- Identity-based surrogate key for review records.
- Check constraints for data validation.
- Nullable category relationships where source data is incomplete.
- Normalized relational structure across business entities.

## 🔍 Data Engineering & Quality Assurance

The project follows a structured data ingestion and validation workflow.

**1. Raw Data Inspection**
- Examined all nine source CSV files.
- Profiled row counts, missing values, uniqueness, and candidate keys.
- Investigated duplicate records and inconsistent source references.

**2. Staging Layer**
- Created nine staging tables using text-based raw columns.
- Imported and validated 1,550,922 source records.
- Checked mandatory keys, numeric formats, timestamp formats, and uniqueness.

**3. Production ETL**
- Transformed staging data into eight production tables.
- Applied appropriate PostgreSQL data types.
- Preserved source records and documented data anomalies.

**4. Integrity Auditing**

| Relationship Audit | Orphan Records |
|---|---:|
| Products → Categories | 0 |
| Order Items → Sellers | 0 |
| Order Items → Products | 0 |
| Order Items → Orders | 0 |
| Payments → Orders | 0 |
| Reviews → Orders | 0 |
| Orders → Customers | 0 |
| **Total** | **0** |

**Final result:** All seven audited foreign-key relationships passed with zero orphan records.

📁 [Foreign Key Audit](docs/reports/foreign_key_audit.md) · [Staging Quality Report](docs/reports/staging_data_quality_audit.md) · [Normalization Report](docs/reports/normalization_report.md)

## 📈 SQL Analytics & Business Intelligence

More than 100 SQL queries were developed across beginner, intermediate, and advanced analytical levels.

### Analytical Areas

| Area | Key Techniques |
|---|---|
| Sales Analytics | Revenue aggregation, monthly trends, growth analysis |
| Customer Analytics | Repeat purchases, segmentation, RFM analysis |
| Customer Retention | Cohort analysis, retention trends, purchase frequency |
| Product Analytics | Product rankings, category performance |
| Seller Analytics | Seller performance and delivery-risk analysis |
| Payment Analytics | Payment method distribution and trends |
| Delivery Analytics | Delivery duration, delays, performance rankings |
| Review Analytics | Review scores, sentiment grouping, review summaries |
| Geographic Analytics | State-level revenue and customer analysis |
| Advanced Analytics | Window functions, ranking, percentiles, Pareto analysis |

### Reusable Analytical Views

More than 20 business-focused PostgreSQL views were developed and validated.

Examples include:

- `vw_monthly_sales_performance`
- `vw_customer_purchase_retention`
- `vw_product_category_performance`
- `vw_seller_performance`
- `vw_payment_analytics`
- `vw_order_delivery_analytics`
- `vw_customer_review_summary`
- `vw_customer_geographic_performance`
- `vw_monthly_customer_acquisition_retention`
- `vw_revenue_freight_analytics`
- `vw_executive_business_kpi_summary`

These views provide reusable datasets for business reporting and analytical applications.

## 💡 Key Business Findings

The analysis produced the following business-level findings:

### Executive KPI Summary

| Business Metric | Result |
|---|---:|
| Total Orders | 99,441 |
| Delivered Orders | 96,478 |
| Delivered Order Rate | 97.02% |
| Canceled Orders | 625 |
| Total Order Items | 112,650 |
| Product Revenue | $13,591,643.70 |
| Freight Value | $2,251,909.54 |
| Product Revenue + Freight | $15,843,553.24 |
| Unique Customers | 96,096 |
| Review Records | 99,224 |
| Average Review Score | 4.09 / 5 |

### Selected Business Insights

**1. Geographic Revenue Concentration**

São Paulo generated approximately **38.28%** of total product revenue, making it the largest state market in the dataset.

**2. Category Performance**

Health & Beauty was the leading product category, generating approximately **$1.26 million** in product revenue.

**3. Payment Preferences**

Credit cards represented approximately **78.34%** of recorded payment value.

**4. Customer Retention**

A total of **2,997 unique customers** placed multiple orders across the complete order population.

**5. Delivery Performance**

Average delivery time was approximately **12.56 days** for delivered orders with both purchase and customer delivery timestamps available.

**6. Customer Reviews**

Approximately **77.07%** of review records received scores of four or five.

📄 [Explore Detailed Business Insights](business_insights/key_business_insights.md)

*These are descriptive findings from historical dataset records. They should not be interpreted as evidence of causal relationships.*

## ⚡ Query Performance Optimization

PostgreSQL query performance was evaluated using:

```sql
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
```

An index was created on the order purchase timestamp:

```sql
CREATE INDEX idx_orders_purchase_timestamp
ON public.orders (order_purchase_timestamp);

ANALYZE public.orders;
```

### Optimization Finding

A selective January 2018 query used:

- Bitmap Index Scan.
- Bitmap Heap Scan.

The broader six-month query continued to use sequential scans.

This demonstrates an important database optimization principle:

**An index is not automatically faster for every query. Its usefulness depends on data selectivity, query structure, and PostgreSQL's execution plan.**

## 🧠 Data Interpretation & Analytical Limitations

To maintain analytical accuracy, the project follows these rules:

- Product revenue is calculated using `SUM(order_items.price)`.
- Freight is calculated separately and is not included in product revenue.
- The dataset does not contain product cost of goods sold (COGS), so profit is not calculated.
- Repeat customer identification uses `customer_unique_id`, not `customer_id`.
- Customer retention views may use customers with item-bearing orders, while executive KPIs can use the full order population.
- Delivery performance uses available timestamps and explicitly defined denominators.
- Historical customer and geographic information represents source records, not verified current information.
- Descriptive business findings do not establish causation.

## 📂 Repository Structure

```text
olist-enterprise-database-analytics/
│
├── data/
│   ├── raw/                 # Source CSVs (excluded from Git)
│   ├── staging/
│   └── processed/
│
├── database/
│   ├── schema/              # Production and staging schemas
│   ├── tables/              # ETL and table loading scripts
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
├── business_insights/
│   └── key_business_insights.md
│
├── tests/
│
├── audit_*.py
├── inspect_dataset.py
├── profile_dataset.py
├── README.md
└── .gitignore
```

## 🚀 Getting Started

### Prerequisites

- PostgreSQL
- pgAdmin 4
- Python 3
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/Rauof-Qadir/SQL-olist-enterprise-database-analytics.git

cd SQL-olist-enterprise-database-analytics
```

### 2. Download the Dataset

Download the original Brazilian E-Commerce Public Dataset from Kaggle:

🔗 [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Place the nine source CSV files inside:

```text
data/raw/
```

The raw CSV files are intentionally excluded from this GitHub repository.

### 3. Create the Database

Create a PostgreSQL database named:

```text
olist_enterprise_analytics
```

### 4. Build the Database

Run the schema scripts from:

```text
database/schema/
```

Then follow the staging import, data validation, and production loading workflow documented in the SQL and Python scripts.

### 5. Explore the Analytics

Execute the SQL scripts in the numbered folders under:

```text
sql/
```

The project documentation contains the data dictionary, ERD, quality audits, and business findings.

## 📚 Project Documentation

| Resource | Description |
|---|---|
| [Database ERD](docs/erd/olist_erd.md) | Relational database architecture |
| [Data Dictionary](docs/data_dictionary/data_dictionary.md) | Production table and column definitions |
| [Normalization Report](docs/reports/normalization_report.md) | 1NF, 2NF, and 3NF analysis |
| [Foreign Key Audit](docs/reports/foreign_key_audit.md) | Referential integrity results |
| [Staging Quality Report](docs/reports/staging_data_quality_audit.md) | Raw staging validation |
| [Reference Data Audit](docs/reports/reference_data_quality_audit.md) | Reference data quality findings |
| [Review Data Audit](docs/reports/review_data_quality_audit.md) | Review anomalies and investigation |
| [Business Insights](business_insights/key_business_insights.md) | Key analytical findings |

## ✅ Project Status

**Core development completed.**

- [x] Dataset profiling and inspection
- [x] Staging database implementation
- [x] Production relational schema
- [x] ETL and production data loading
- [x] Data quality and integrity audits
- [x] Database normalization analysis
- [x] Beginner, intermediate, and advanced SQL analytics
- [x] Business analytics views
- [x] Query performance analysis and optimization
- [x] Technical documentation
- [x] GitHub repository publication




## 1. Production Database Tables
![1](docs/screenshots/database/tables.png)

## 2. Database Entity Relationship Diagram
![2](docs/screenshots/database/erd.png)

## 3. Foreign Key Integrity Audit
![3](docs/screenshots/data_quality/foreign_key_audit.png)

## 4. Executive Business Analytics
![4](docs/screenshots/analytics/business_analytics.png)


## 👨‍💻 Author

**Rauof Qadir**

Software Engineer | Data Science & Analytics Enthusiast

[![GitHub](https://img.shields.io/badge/GitHub-Rauof--Qadir-181717?style=for-the-badge&logo=github)](https://github.com/Rauof-Qadir)

---

<p align="center">
  <strong>Built with PostgreSQL, SQL, Python, and a focus on reliable data analytics.</strong>
</p>

<p align="center">
  ⭐ If you find this project interesting, feel free to explore the repository!
</p>