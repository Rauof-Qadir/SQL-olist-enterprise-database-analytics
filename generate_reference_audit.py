
import pandas as pd
from pathlib import Path

DATA = Path("data/raw")
REPORT = Path("docs/reports")

REPORT.mkdir(parents=True, exist_ok=True)

customers = pd.read_csv(
    DATA / "olist_customers_dataset.csv",
    dtype=str
)

sellers = pd.read_csv(
    DATA / "olist_sellers_dataset.csv",
    dtype=str
)

geo = pd.read_csv(
    DATA / "olist_geolocation_dataset.csv",
    dtype=str
)

products = pd.read_csv(
    DATA / "olist_products_dataset.csv",
    dtype=str
)

translations = pd.read_csv(
    DATA / "product_category_name_translation.csv",
    dtype=str
)

geo_zips = set(geo["geolocation_zip_code_prefix"].dropna())
translated_categories = set(
    translations["product_category_name"].dropna()
)


def unmatched_report(df, column, valid_values):
    unmatched = df[
        df[column].notna()
        & ~df[column].isin(valid_values)
    ]

    return {
        "total_rows": len(df),
        "unmatched_rows": len(unmatched),
        "distinct_unmatched_values": unmatched[column].nunique(),
        "examples": ", ".join(
            unmatched[column].drop_duplicates().head(10)
        )
    }


customer_result = unmatched_report(
    customers,
    "customer_zip_code_prefix",
    geo_zips
)

seller_result = unmatched_report(
    sellers,
    "seller_zip_code_prefix",
    geo_zips
)

category_result = unmatched_report(
    products,
    "product_category_name",
    translated_categories
)

missing_product_categories = (
    products["product_category_name"].isna().sum()
)

report = f"""# Reference Data Quality Audit

## 1. Customer ZIP Prefix

- Total rows: {customer_result['total_rows']}
- Unmatched rows: {customer_result['unmatched_rows']}
- Distinct unmatched prefixes: {customer_result['distinct_unmatched_values']}
- Examples: {customer_result['examples']}

## 2. Seller ZIP Prefix

- Total rows: {seller_result['total_rows']}
- Unmatched rows: {seller_result['unmatched_rows']}
- Distinct unmatched prefixes: {seller_result['distinct_unmatched_values']}
- Examples: {seller_result['examples']}

## 3. Product Categories

- Total products: {category_result['total_rows']}
- Products with missing category: {missing_product_categories}
- Unmatched category rows: {category_result['unmatched_rows']}
- Distinct untranslated categories: {category_result['distinct_unmatched_values']}
- Examples: {category_result['examples']}

## 4. Design Decisions

1. Customer ZIP prefix will not have a direct FK to geolocation.
2. Seller ZIP prefix will not have a direct FK to geolocation.
3. A category master table will be created.
4. English translations will be optional.
5. Products with missing category will retain NULL category references.
6. Original source values will be preserved.

## 5. Data Governance

Unmatched values will not be deleted merely to force referential integrity.
All transformations will be documented and traceable.
"""

output = REPORT / "reference_data_quality_audit.md"
output.write_text(report, encoding="utf-8")

print("Report generated:", output)
