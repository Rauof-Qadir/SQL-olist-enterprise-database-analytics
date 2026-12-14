
import pandas as pd
from pathlib import Path

DATA_DIR = Path("data/raw")

# Candidate keys to investigate.
# These are candidates, not confirmed constraints.
KEY_CANDIDATES = {
    "olist_customers_dataset.csv": ["customer_id"],
    "olist_orders_dataset.csv": ["order_id"],
    "olist_order_items_dataset.csv": [
        ["order_id", "order_item_id"]
    ],
    "olist_order_payments_dataset.csv": [
        ["order_id", "payment_sequential"]
    ],
    "olist_order_reviews_dataset.csv": ["review_id"],
    "olist_products_dataset.csv": ["product_id"],
    "olist_sellers_dataset.csv": ["seller_id"],
    "product_category_name_translation.csv": [
        "product_category_name"
    ]
}

for file in sorted(DATA_DIR.glob("*.csv")):

    print("\n" + "=" * 80)
    print("FILE:", file.name)

    df = pd.read_csv(file, low_memory=False)

    print("TOTAL ROWS:", len(df))
    print("TOTAL COLUMNS:", len(df.columns))
    print("DUPLICATE FULL ROWS:", df.duplicated().sum())

    print("\nDATA TYPES:")
    print(df.dtypes.to_string())

    print("\nMISSING VALUES:")
    missing = df.isnull().sum()
    missing = missing[missing > 0]

    if missing.empty:
        print("No missing values")
    else:
        print(missing.to_string())

    print("\nUNIQUE VALUES:")
    print(df.nunique(dropna=True).to_string())

    print("\nKEY CANDIDATE CHECK:")

    candidates = KEY_CANDIDATES.get(file.name, [])

    for candidate in candidates:

        if isinstance(candidate, str):
            columns = [candidate]
        else:
            columns = candidate

        duplicates = df.duplicated(
            subset=columns
        ).sum()

        nulls = df[columns].isnull().any(axis=1).sum()

        print(
            f"{columns} | "
            f"Duplicate combinations: {duplicates} | "
            f"Rows with NULL key: {nulls}"
        )
