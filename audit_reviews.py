
import pandas as pd
from pathlib import Path

file = Path("data/raw/olist_order_reviews_dataset.csv")
df = pd.read_csv(file)

print("TOTAL ROWS:", len(df))
print("UNIQUE REVIEW IDs:", df["review_id"].nunique())
print("UNIQUE ORDER IDs:", df["order_id"].nunique())

print("\nDUPLICATE REVIEW ID GROUPS:")
duplicates = df[
    df.duplicated("review_id", keep=False)
].sort_values("review_id")

print(duplicates[
    ["review_id", "order_id", "review_score"]
].to_string(index=False))

print("\nDUPLICATE ORDER ID GROUPS:")
duplicate_orders = df[
    df.duplicated("order_id", keep=False)
].sort_values("order_id")

print(duplicate_orders[
    ["review_id", "order_id", "review_score"]
].to_string(index=False))

print("\nDUPLICATE REVIEW ID COUNT:")
print(df["review_id"].duplicated().sum())

print("\nDUPLICATE ORDER ID COUNT:")
print(df["order_id"].duplicated().sum())
