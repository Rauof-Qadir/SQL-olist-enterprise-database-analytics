
import pandas as pd
from pathlib import Path

file_path = Path("data/raw/olist_order_items_dataset.csv")

df = pd.read_csv(file_path)

print("========== 1NF STRUCTURE AUDIT ==========")

print("Total rows:", len(df))
print("Total columns:", len(df.columns))

print("\nNull values:")
print(df.isnull().sum())

print("\nComposite key duplicates:")
duplicates = df.duplicated(
    subset=["order_id", "order_item_id"]
).sum()

print("Duplicate combinations:", duplicates)

print("\nSample records:")
print(df.head(10).to_string(index=False))

if duplicates == 0:
    print("\nPASS: Composite key combinations are unique.")
else:
    print("\nFAIL: Duplicate composite key combinations found.")
