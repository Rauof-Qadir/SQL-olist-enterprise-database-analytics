
import pandas as pd
from pathlib import Path

BASE = Path("data/raw")

def inspect_dependency(df, determinant, dependent):
    grouped = df.groupby(determinant, dropna=False)[dependent].nunique(
        dropna=False
    )

    max_values = grouped.max()

    print(f"\n{determinant} -> {dependent}")
    print("Maximum distinct dependent values:", max_values)

    if max_values <= 1:
        print("Observed dependency: YES")
    else:
        print("Observed dependency: NO")


# PRODUCT CATEGORY INVESTIGATION
products = pd.read_csv(
    BASE / "olist_products_dataset.csv"
)

translations = pd.read_csv(
    BASE / "product_category_name_translation.csv"
)

category_data = products.merge(
    translations,
    on="product_category_name",
    how="left"
)

print("========== PRODUCT CATEGORY AUDIT ==========")

inspect_dependency(
    category_data,
    "product_category_name",
    "product_category_name_english"
)

print("\nUnique product categories:",
      products["product_category_name"].nunique())

print("Unique translations:",
      translations["product_category_name"].nunique())


# SELLER INVESTIGATION
items = pd.read_csv(
    BASE / "olist_order_items_dataset.csv"
)

sellers = pd.read_csv(
    BASE / "olist_sellers_dataset.csv"
)

seller_data = items.merge(
    sellers,
    on="seller_id",
    how="left"
)

print("\n========== SELLER AUDIT ==========")

inspect_dependency(
    seller_data,
    "seller_id",
    "seller_city"
)

inspect_dependency(
    seller_data,
    "seller_id",
    "seller_state"
)

print("\nSeller master records:", len(sellers))
print("Unique seller IDs:", sellers["seller_id"].nunique())
