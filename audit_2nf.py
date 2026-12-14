
import pandas as pd
from pathlib import Path

BASE = Path("data/raw")

def check_dependency(df, determinant, attribute):
    """
    Checks whether determinant -> attribute
    holds in the current dataset.
    """
    max_values = (
        df.groupby(determinant, dropna=False)[attribute]
        .nunique(dropna=False)
        .max()
    )

    return max_values <= 1


def audit_table(file_name, table_name, primary_key, attributes):
    df = pd.read_csv(BASE / file_name)

    print(f"\n========== {table_name} ==========")
    print("Rows:", len(df))
    print("Composite key:", primary_key)

    for key_part in primary_key:
        print(f"\nTesting partial dependency on: {key_part}")

        for attribute in attributes:
            result = check_dependency(df, key_part, attribute)

            status = (
                "DETERMINES"
                if result
                else "DOES NOT DETERMINE"
            )

            print(f"{key_part} -> {attribute}: {status}")


# ORDER ITEMS
audit_table(
    file_name="olist_order_items_dataset.csv",
    table_name="ORDER ITEMS",
    primary_key=["order_id", "order_item_id"],
    attributes=[
        "product_id",
        "seller_id",
        "shipping_limit_date",
        "price",
        "freight_value"
    ]
)

# PAYMENTS
audit_table(
    file_name="olist_order_payments_dataset.csv",
    table_name="PAYMENTS",
    primary_key=["order_id", "payment_sequential"],
    attributes=[
        "payment_type",
        "payment_installments",
        "payment_value"
    ]
)
