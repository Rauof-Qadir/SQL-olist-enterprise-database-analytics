
import pandas as pd
from pathlib import Path

DATA = Path("data/raw")

def load(filename):
    return pd.read_csv(DATA / filename, dtype=str)

customers = load("olist_customers_dataset.csv")
sellers = load("olist_sellers_dataset.csv")
products = load("olist_products_dataset.csv")
geo = load("olist_geolocation_dataset.csv")
translations = load("product_category_name_translation.csv")


def reference_impact(child, child_col, parent, parent_col, label):
    parent_values = set(parent[parent_col].dropna())
    child_values = child[child_col]

    non_null = child_values.dropna()
    unmatched_mask = ~non_null.isin(parent_values)

    unmatched_values = set(non_null[unmatched_mask])

    print(f"\n========== {label} ==========")
    print("Total child rows:", len(child))
    print("Missing child values:", child_values.isna().sum())
    print("Non-null child rows:", len(non_null))
    print("Unmatched child rows:", unmatched_mask.sum())
    print("Distinct unmatched values:", len(unmatched_values))
    print("Examples:", list(unmatched_values)[:10])


reference_impact(
    customers,
    "customer_zip_code_prefix",
    geo,
    "geolocation_zip_code_prefix",
    "CUSTOMER ZIP"
)

reference_impact(
    sellers,
    "seller_zip_code_prefix",
    geo,
    "geolocation_zip_code_prefix",
    "SELLER ZIP"
)

reference_impact(
    products,
    "product_category_name",
    translations,
    "product_category_name",
    "PRODUCT CATEGORY"
)

print("\n========== ADDITIONAL GEOLOCATION CHECK ==========")

print("Geolocation rows:", len(geo))
print(
    "Unique ZIP prefixes:",
    geo["geolocation_zip_code_prefix"].nunique()
)
print(
    "Rows with missing ZIP prefix:",
    geo["geolocation_zip_code_prefix"].isna().sum()
)

print("\n========== COMPLETED ==========")
