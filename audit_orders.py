
import pandas as pd

df = pd.read_csv(
    "data/raw/olist_orders_dataset.csv"
)

date_columns = [
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date"
]

print("ORDER STATUS DISTRIBUTION")
print(df["order_status"].value_counts(dropna=False))

print("\nMISSING DATES BY ORDER STATUS")

for column in date_columns:

    print("\nCOLUMN:", column)

    result = (
        df.groupby("order_status")[column]
        .agg(
            total="size",
            missing=lambda x: x.isna().sum()
        )
    )

    result["missing_percentage"] = (
        result["missing"] / result["total"] * 100
    ).round(2)

    print(result)
