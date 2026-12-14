
import pandas as pd

products = pd.read_csv(
    "data/raw/olist_products_dataset.csv"
)

translation = pd.read_csv(
    "data/raw/product_category_name_translation.csv"
)

product_categories = set(
    products["product_category_name"].dropna().unique()
)

translated_categories = set(
    translation["product_category_name"].dropna().unique()
)

untranslated = product_categories - translated_categories

print("UNIQUE PRODUCT CATEGORIES:",
      len(product_categories))

print("TRANSLATED CATEGORIES:",
      len(translated_categories))

print("\nCATEGORIES WITHOUT TRANSLATION:")

for category in sorted(untranslated):
    print("-", category)

print("\nPRODUCTS WITH MISSING CATEGORY:")
print(products["product_category_name"].isna().sum())
